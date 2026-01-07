/*   File: insur\group\UpInsurd.p
  Purpose: Update Group INSURED Records */

DEF INPUT PARAMETER PI_GrpSerNo AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_CertNo   AS INT   NO-UNDO.

FIND GROUPS WHERE GROUPS.Grp_SerNo = PI_GrpSerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE GROUPS THEN RETURN "".

/* Calling Process Passed 0 means it wants to Update the WHOLE Group Members */
IF PI_CertNo = 0 THEN DO:
   FOR EACH GRPMBR WHERE GRPMBR.Grp_SerNo = PI_GrpSerNo NO-LOCK:
       IF GRPMBR.PIN = 0 THEN NEXT.
       IF GRPMBR.RecType < "D" THEN DO:
          RUN AddInsured (PI_GrpSerNo, GRPMBR.PIN, GRPMBR.Grp_CertNo, 0, 
                          GRPMBR.Cancelled).
          RUN insur\group\RelatPIN.p (GRPMBR.PIN, GROUPS.PIN, "5",
                                      GRPMBR.Grp_CertNo, 0).
          FOR EACH MSMADEP WHERE MSMADEP.Product   = "_GR"
                             AND MSMADEP.Policy_No = PI_GrpSerNo
                             AND MSMADEP.CertNo    = GRPMBR.Grp_CertNo
                             AND MSMADEP.Dep_no    > 0 NO-LOCK:
              IF MSMADEP.RecType > "3" OR
                 MSMADEP.PIN = 0 THEN NEXT.
              RUN AddInsured (PI_GrpSerNo, MSMADEP.PIN, GRPMBR.Grp_CertNo, MSMADEP.Dep_No, 
                              MSMADEP.Cancelled).
              RUN insur\group\RelatPIN.p (MSMADEP.PIN, GRPMBR.PIN, MSMADEP.DepRelation,
                                          GRPMBR.Grp_CertNo, MSMADEP.Dep_No).
          END.
       END.
   END.
   RETURN "".
END.

/* Calling Process Passed One Certificate# Only */
FIND FIRST GRPMBR WHERE GRPMBR.Grp_SerNo  = PI_GrpSerNo 
                    AND GRPMBR.Grp_CertNo = PI_CertNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE GRPMBR THEN RETURN "".
/* IF GRPMBR.RecType = "0" THEN RETURN "". */
IF GRPMBR.PIN     =  0  THEN RETURN "".
RUN AddInsured (PI_GrpSerNo, GRPMBR.PIN, GRPMBR.Grp_CertNo, 0, 
                GRPMBR.Cancelled).
RUN insur\group\RelatPIN.p (GRPMBR.PIN, GROUPS.PIN, "5",
                            GRPMBR.Grp_CertNo, 0).
FOR EACH MSMADEP WHERE MSMADEP.Product   = "_GR"
                   AND MSMADEP.Policy_No = PI_GrpSerNo
                   AND MSMADEP.CertNo    = GRPMBR.Grp_CertNo
                   AND MSMADEP.Dep_no    > 0 NO-LOCK:
    IF MSMADEP.RecType > "3" OR
       MSMADEP.PIN = 0 THEN NEXT.
    RUN AddInsured (PI_GrpSerNo, MSMADEP.PIN, GRPMBR.Grp_CertNo, MSMADEP.Dep_No, 
                    MSMADEP.Cancelled).
    RUN insur\group\RelatPIN.p (MSMADEP.PIN, GRPMBR.PIN, MSMADEP.DepRelation,
                                GRPMBR.Grp_CertNo, MSMADEP.Dep_No).
END.
RETURN "".

PROCEDURE AddInsured:
DEF INPUT PARAMETER PI_SerNo        AS INT NO-UNDO.
DEF INPUT PARAMETER PI_PIN          AS INT NO-UNDO.
DEF INPUT PARAMETER PI_CertNo       AS INT NO-UNDO.
DEF INPUT PARAMETER PI_DepNo        AS INT NO-UNDO.
DEF INPUT PARAMETER PL_Cancelled    AS LOG NO-UNDO.
ADD-LOOP:
DO ON ERROR UNDO ADD-LOOP, LEAVE:
   FIND INSURED WHERE INSURED.Product   = "_GR"
                  AND INSURED.Policy_No = PI_SerNo
                  AND INSURED.PIN       = PI_PIN 
        EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE INSURED THEN DO:
      IF LOCKED INSURED THEN UNDO ADD-LOOP, RETRY.
      CREATE INSURED.
      ASSIGN INSURED.Product   = "_GR"
             INSURED.Policy_No = PI_SerNo
             INSURED.PIN       = PI_PIN
             INSURED.Dep_no    = PI_DepNo
             INSURED.InsStatus = "1".                /* Covered */
   END.
   ASSIGN INSURED.InsStatus = (IF PL_Cancelled THEN "2" ELSE "1")
          INSURED.CertNo    = PI_CertNo
          INSURED.Dep_No    = PI_DepNo.
   LEAVE ADD-LOOP.
END.
RETURN "".
END PROCEDURE.
/* eof insur\group\UpInsurd.p */
