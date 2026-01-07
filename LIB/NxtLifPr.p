/*   File: lib\NxtLifPr.p
  Purpose: Compute Next Life Premium Renewal Date
*/
DEF INPUT  PARAMETER PD_Inception   AS DATE NO-UNDO.
DEF INPUT  PARAMETER PD_Expiry      AS DATE NO-UNDO.
DEF INPUT  PARAMETER PC_Frequency   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PD_NextRenewal AS DATE NO-UNDO.
DEF OUTPUT PARAMETER PL_Fraction    AS LOG  NO-UNDO.

DEF VAR LC_FrqList   AS CHAR INIT "YHQM"     NO-UNDO.
DEF VAR LC_FrqMonth  AS CHAR INIT "12,6,3,1" NO-UNDO.
DEF VAR LD_Date      AS DATE                 NO-UNDO.
DEF VAR LD_FirstFrq  AS DATE                 NO-UNDO.
DEF VAR LD_NextFrq   AS DATE                 NO-UNDO.
DEF VAR LI_NbrMonths AS INT                  NO-UNDO.

IF PC_Frequency = "S" THEN DO:
   ASSIGN PD_NextRenewal = PD_Expiry
          PL_Fraction    = no.
   RETURN "".
END.
ASSIGN LD_Date = PD_Inception.
RUN lib\AddMth.p (INPUT-OUTPUT LD_Date, 12).
ASSIGN LI_NbrMonths = INTEGER(ENTRY(INDEX(LC_FrqList, PC_Frequency),
                                    LC_FrqMonth))
       LD_FirstFrq  = PD_Inception.
RUN lib\AddMth.p (INPUT-OUTPUT LD_FirstFrq, LI_NbrMonths).

/*
IF PC_Frequency = "Y" THEN DO: 
   ASSIGN PD_NextRenewal = PD_Expiry.
          PL_Fraction    = (LD_FirstFrq <> PD_Expiry).
   RETURN "".
END.
*/
IF LD_Date = PD_Expiry THEN DO:    /* Exact Year */
   ASSIGN PD_NextRenewal = LD_FirstFrq
          PL_Fraction    = no.
   RETURN "".
END.
ASSIGN LD_NextFrq = PD_Expiry
       PD_NextRenewal = LD_NextFrq
       PL_Fraction    = no.
DO WHILE LD_NextFrq > LD_FirstFrq:
   RUN lib\SubMth.p (INPUT-OUTPUT LD_NextFrq, LI_NbrMonths).
   PD_NextRenewal = LD_NextFrq.
   IF LD_NextFrq = LD_FirstFrq THEN LEAVE.
   IF LD_NextFrq < LD_FirstFrq THEN DO:
      RUN lib\AddMth.p (INPUT-OUTPUT PD_NextRenewal, LI_NbrMonths).
      PL_Fraction = yes.
   END.
END.

RETURN "".
/* EOF lib\NxtRenew.p */
