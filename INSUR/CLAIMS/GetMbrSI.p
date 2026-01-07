/* ----------------------------------------------------------
     File: insur\claims\GrpMbrSI.p
  Purpose: Create Group Member Sum Insureds as per TEMP-TABLE T_POLATM
  Used in: Claims System
  -----------------------------------------------------------*/
DEF INPUT  PARAMETER PC_Action      AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER PI_PolSerNo    AS INT   NO-UNDO.
DEF INPUT  PARAMETER PD_ClaimDate   AS DATE  NO-UNDO.
DEF INPUT  PARAMETER PI_CertNo      AS INT   NO-UNDO.
DEF INPUT  PARAMETER PI_DepNo       AS INT   NO-UNDO.
DEF OUTPUT PARAMETER PC_IPCLass     AS INT   NO-UNDO.
DEF OUTPUT PARAMETER PC_OPCode      AS INT   NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

DEF VAR    i                        AS INT   NO-UNDO.
DEF VAR    LL_XGracia               AS LOG   NO-UNDO.
DEF VAR    LL_Covered               AS LOG   NO-UNDO.
DEF VAR    LC_Program               AS CHAR  NO-UNDO.
DEF VAR    LC_Work                  AS CHAR  NO-UNDO.
DEF VAR    LC_Class                 AS CHAR  NO-UNDO.

DEF SHARED TEMP-TABLE T_POLATM   NO-UNDO LIKE POLATM.

FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".

FIND FIRST GRPBNF WHERE GRPBNF.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPBNF THEN RETURN "NO-GRPBNF".

FIND FIRST GRPPOL WHERE GRPPOL.Grp_Serial = GRPBNF.Grp_Serial 
                    AND GRPPOL.Inception  <= PD_ClaimDate
                    AND GRPPOL.Expiry     >= PD_ClaimDate NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPPOL THEN RETURN "NO-GRPPOL".

ASSIGN LL_XGracia = no
       LL_Covered = yes.
FOR EACH T_POLATM:
    ASSIGN T_POLATM.SI_Amt      = 0
           T_POLATM.Deduct_Mode = "0" /* none */
           T_POLATM.Deduct_Pct  = 0
           T_POLATM.Deduct_Min  = 0
           T_POLATM.DeductData  = "".
END.

IF SUBSTR(GRPBNF.Major_Benefit,1,1) <> "6" THEN DO: /* Non-Medical */
   FIND LAST GRPMBR WHERE GRPMBR.Grp_SerNo  = GRPPOL.Grp_SerNo
                      AND GRPMBR.Grp_CertNo = PI_CertNo
                      AND GRPMBR.RecType    < "D"
                      AND GRPMBR.Entry_Date <= PD_ClaimDate NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GRPMBR THEN DO:
      FIND FIRST GRPMBR WHERE GRPMBR.Grp_SerNo  = GRPPOL.Grp_SerNo
                          AND GRPMBR.Grp_CertNo = PI_CertNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GRPMBR THEN DO:
         LL_Covered = no.
         IF PC_Action <> "View" THEN DO:
            MESSAGE "Could not Find Group Member Record!" skip(1)
               VIEW-AS ALERT-BOX ERROR.
         END.
         RETURN "NO-GRPMBR".
      END.
   END.
   CASE GRPMBR.RecType:
        WHEN "0" THEN DO:              /* Only Record on File - Previous Bordereau */
             IF GRPMBR.Cancelled AND 
                GRPMBR.Status_Date <= PD_ClaimDate THEN DO:
                LL_Covered = no.
                IF PC_Action <> "View" THEN DO:
                   MESSAGE "Group Member was Cancelled Effective:" STRING(GRPMBR.Status_Date,"99/99/9999") SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                END.
                RETURN "NOT-COVERED".
             END.
         END.
        WHEN "1" THEN DO:              /* Only Record on File - New Insured */
             IF GRPMBR.Entry_Date > PD_ClaimDate THEN DO:
                LL_Covered = no.
                IF PC_Action <> "View" THEN DO:
                   MESSAGE "Member Entry Date:" STRING(GRPMBR.Entry_Date,"99/99/9999") ">" STRING(PD_ClaimDate,"99/99/9999") SKIP(1)
                           "Not Covered at Claim Date!" SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                END.
                RETURN "NOT-COVERED".
             END.
         END.
        WHEN "2" OR WHEN "3" THEN DO: /* Modified OR Cancelled */
             IF GRPMBR.Status_Date > PD_ClaimDate THEN DO:
                FIND GRPMBR WHERE GRPMBR.Grp_SerNo  = GRPPOL.Grp_SerNo
                              AND GRPMBR.Grp_CertNo = PI_CertNo
                              AND GRPMBR.RecType    = "0" NO-LOCK NO-ERROR.
                IF NOT AVAILABLE GRPMBR THEN DO:
                   LL_Covered = no.
                   IF PC_Action <> "View" THEN DO:
                      MESSAGE "Could not Find Group Member Record!" SKIP(1)
                         VIEW-AS ALERT-BOX ERROR.
                   END.
                   RETURN "NO-GRPMBR".
                END.
                IF GRPMBR.Entry_Date > PD_ClaimDate THEN DO:
                   LL_Covered = no.
                   IF PC_Action <> "View" THEN DO:
                      MESSAGE "Member Entry Date:" STRING(GRPMBR.Entry_Date,"99/99/9999") ">" STRING(PD_ClaimDate,"99/99/9999") SKIP(1)
                              "Not Covered at Claim Date!" SKIP(1)
                         VIEW-AS ALERT-BOX ERROR.
                   END.
                   RETURN "NOT-COVERED".
                END.
             END.
             ELSE DO:
                IF GRPMBR.RecType = "3" THEN DO:
                   LL_Covered = no.
                   IF PC_Action <> "View" THEN DO:
                      MESSAGE "Group Member was Cancelled Effective:" STRING(GRPMBR.Status_Date,"99/99/9999") SKIP(1)
                         VIEW-AS ALERT-BOX ERROR.
                   END.
                   RETURN "NOT-COVERED".
                END.
             END.
         END.
   END CASE.
   FOR EACH T_POLATM:
       ASSIGN i = LOOKUP(T_POLATM.SMAData, GRPMBR.BnfList).
       IF i > 0 THEN
          ASSIGN T_POLATM.SI_Amt = DECIMAL(ENTRY(i, GRPMBR.BnfSIList)).
   END.
END.
ELSE DO:
   FIND LAST MSMADEP WHERE MSMADEP.Product = "_GR"
                       AND MSMADEP.Policy_No = GRPPOL.Grp_SerNo
                       AND MSMADEP.CertNo = PI_CertNo
                       AND MSMADEP.Dep_no = PI_DepNo
                       AND MSMADEP.RecType < "D"
                       AND MSMADEP.EntryDate <= PD_ClaimDate NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MSMADEP THEN DO:
      FIND FIRST MSMADEP WHERE MSMADEP.Product = "_GR"
                           AND MSMADEP.Policy_No = GRPPOL.Grp_SerNo
                           AND MSMADEP.CertNo = PI_CertNo
                           AND MSMADEP.Dep_no = PI_DepNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MSMADEP THEN DO:
         LL_Covered = no.
         IF PC_Action <> "View" THEN DO:
            MESSAGE "Could not Find Group Insured Record!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
         END.
         RETURN "NO-GRPMBR".
      END.
   END.
   CASE MSMADEP.RecType:
        WHEN "0" THEN DO:              /* Only Record on File - Previous Bordereau */
             IF MSMADEP.Cancelled AND 
                MSMADEP.StatusDate <= PD_ClaimDate THEN DO:
                LL_Covered = no.
                IF PC_Action <> "View" THEN DO:
                   MESSAGE "Insured was Cancelled Effective:" STRING(MSMADEP.StatusDate,"99/99/9999") SKIP(1)
                      VIEW-AS ALERT-BOX WARNING.
                END.
                RETURN "NOT-COVERED".
             END.
             IF MSMADEP.EntryDate > PD_ClaimDate THEN DO:
                LL_Covered = no.
                IF PC_Action <> "View" THEN DO:
                   MESSAGE "Insured Entry Date:" STRING(MSMADEP.EntryDate,"99/99/9999") ">" STRING(PD_ClaimDate,"99/99/9999") SKIP(1)
                           "Not Covered at Claim Date!" SKIP(1)
                      VIEW-AS ALERT-BOX WARNING.
                END.
                RETURN "NOT-COVERED".
             END.
         END.
        WHEN "1" THEN DO:              /* Only Record on File - New Insured */
             IF MSMADEP.EntryDate > PD_ClaimDate THEN DO:
                LL_Covered = no.
                IF PC_Action <> "View" THEN DO:
                   MESSAGE "Insured Entry Date:" STRING(MSMADEP.EntryDate,"99/99/9999") ">" STRING(PD_ClaimDate,"99/99/9999") SKIP(1)
                           "Not Covered at Claim Date!" SKIP(1)
                      VIEW-AS ALERT-BOX WARNING.
                END.
                RETURN "NOT-COVERED".
             END.
         END.
        WHEN "2" OR WHEN "3" THEN DO: /* Modified OR Cancelled */
             IF MSMADEP.StatusDate > PD_ClaimDate THEN DO:
                FIND MSMADEP WHERE MSMADEP.Product    = "_GR"
                               AND MSMADEP.Policy_No  = GRPPOL.Grp_SerNo
                               AND MSMADEP.CertNo     = PI_CertNo
                               AND MSMADEP.Dep_no     = PI_DepNo
                               AND MSMADEP.RecType    = "0" NO-LOCK NO-ERROR.
                IF NOT AVAILABLE MSMADEP THEN DO:
                   LL_Covered = no.
                   IF PC_Action <> "View" THEN DO:
                      MESSAGE "Could not Find Dependent Record!" SKIP(1)
                         VIEW-AS ALERT-BOX ERROR.
                   END.
                   RETURN "NO-GRPMBR".
                END.
                IF MSMADEP.EntryDate > PD_ClaimDate THEN DO:
                   LL_Covered = no.
                   IF PC_Action <> "View" THEN DO:
                      MESSAGE "Dependent Entry Date:" STRING(MSMADEP.EntryDate,"99/99/9999") ">" STRING(PD_ClaimDate,"99/99/9999") SKIP(1)
                              "Not Covered at Claim Date!" SKIP(1)
                         VIEW-AS ALERT-BOX WARNING.
                   END.
                   RETURN "NOT-COVERED".
                END.
             END.
             ELSE DO:
                IF MSMADEP.RecType = "3" THEN DO:
                   LL_Covered = no.
                   IF PC_Action <> "View" THEN DO:
                      MESSAGE "Dependent was Cancelled Effective:" STRING(MSMADEP.StatusDate,"99/99/9999") SKIP(1)
                         VIEW-AS ALERT-BOX WARNING.
                   END.
                   RETURN "NOT-COVERED".
                END.
             END.
         END.
   END CASE.
   ASSIGN LC_Program = GetProgram("insur\group\GrpMedL.p", GL_Develop)
          PC_IPClass = INTEGER(SUBSTR(MSMADEP.IP_Class,1,1)) + 1 + (IF MSMADEP.IP_CNSS THEN 0 ELSE 4)
          PC_OPCode  = INTEGER(SUBSTR(MSMADEP.OPCode,1,1)).
   RUN VALUE(LC_Program) (POLCOM.Product, GRPPOL.Grp_Serial, 
                          MSMADEP.IP_Class, MSMADEP.OPCode, MSMADEP.IP_CNSS, 
                          OUTPUT LC_Work).
   /* LC_Work Structure: (IPLimit,IPDed%,OPLimit,OPDed%,#Dr.Visits,Visit Limit) */

   FIND FIRST T_POLATM WHERE T_POLATM.Cover = "MEDIP" NO-ERROR.
   IF AVAILABLE T_POLATM THEN DO:
      ASSIGN T_POLATM.SI_Amt      = DECIMAL(ENTRY(1, LC_Work))
             T_POLATM.Deduct_Pct  = DECIMAL(ENTRY(2, LC_Work))
             T_POLATM.Deduct_Mode = "1"  /* EEL */
             LC_Class = STRING(INTEGER(MSMADEP.IP_Class) + 1, "9")
             T_POLATM.DeductData  = "IP" + LC_Class + "," + ENTRY(1, LC_Work) + "," + STRING(MSMADEP.IP_CNSS,"YES/NO") + "," +
                      (IF MSMADEP.Exclusions = "" THEN "None" ELSE REPLACE(MSMADEP.Exclusions,",","|")).
   END.
   FIND FIRST T_POLATM WHERE T_POLATM.Cover = "MEDOP" NO-ERROR.
   IF AVAILABLE T_POLATM THEN 
      ASSIGN T_POLATM.SI_Amt      = DECIMAL(ENTRY(3, LC_Work))
             T_POLATM.Deduct_Pct  = DECIMAL(ENTRY(4, LC_Work))
             T_POLATM.Deduct_Mode = "1"  /* EEL */
             T_POLATM.DeductData  = "OP," + ENTRY(5, LC_Work) + "," + ENTRY(6, LC_Work).
END.

/* eof insur\claims\GetMbrSI.p */
