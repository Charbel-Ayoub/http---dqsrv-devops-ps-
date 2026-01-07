/* ----------------------------------------------------------
     File: insur\group\GrpAtm.p
  Purpose: Create Group Benefit Atoms in TEMP-TABLE T_POLATM
  Used in: Claims System
  -----------------------------------------------------------*/

DEF INPUT  PARAMETER PI_PolSerNo    AS INT   NO-UNDO.
DEF INPUT  PARAMETER PD_ClaimDate   AS DATE  NO-UNDO.
DEF OUTPUT PARAMETER PI_GrpSerNo    AS DEC   NO-UNDO.
DEF VAR    i                        AS INT   NO-UNDO.

DEF SHARED TEMP-TABLE T_POLATM   NO-UNDO LIKE POLATM.

FIND FIRST GRPBNF WHERE GRPBNF.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPBNF THEN RETURN "ERROR".
FIND FIRST GRPPOL WHERE GRPPOL.Grp_Serial = GRPBNF.Grp_Serial 
                    AND GRPPOL.Inception  <= PD_ClaimDate
                    AND GRPPOL.Expiry     >= PD_ClaimDate NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPPOL THEN RETURN "ERROR".
ASSIGN PI_GrpSerNo = GRPPOL.Grp_SerNo.
/*
FOR EACH T_POLATM:
    DELETE T_POLATM.
END.
*/
FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = GRPPOL.Grp_Serial
                  AND GRPCVR.GCV_BnfID  BEGINS GRPBNF.Major_Benefit NO-LOCK,
    EACH GBOPTION WHERE GBOPTION.GB_Minor = GRPCVR.GCV_BnfID
                    AND GBOPTION.GB_OptID = GRPCVR.GCV_OptID NO-LOCK:
    DO i = 1 TO NUM-ENTRIES(GBOPTION.CoverList):
       FIND T_POLATM WHERE T_POLATM.Pol_SerNo = PI_PolSerNo
                       AND T_POLATM.SMA_No    = 1
                       AND T_POLATM.Cover     = ENTRY(i, GBOPTION.CoverList)
                        NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T_POLATM THEN DO:
          CREATE T_POLATM.
          ASSIGN T_POLATM.Pol_SerNo = PI_PolSerNo
                 T_POLATM.SMA_No    = 1
                 T_POLATM.Cover     = ENTRY(i, GBOPTION.CoverList).
       END.
       ASSIGN T_POLATM.SI_Amt    = 0
              T_POLATM.SMAData   = GRPCVR.GCV_BnfID + GRPCVR.GCV_OptID.
    END.
END.
RETURN "".

/* eof insur\group\GrpAtm.p */
