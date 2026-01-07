/* =======================================================================
      FILE: lib\GetxMedAct.p
   PURPOSE: Get Medical Act
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER pMedAct AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER pDesc AS CHAR NO-UNDO.

DEF VAR LC_Table AS CHAR   NO-UNDO.
DEF VAR cCode AS CHAR NO-UNDO.
DEF VAR cType AS CHAR NO-UNDO.
DEF VAR c1st AS CHAR NO-UNDO.
DEF VAR LL_Surgical AS LOG NO-UNDO.

IF NUM-ENTRIES(pMedAct,":") < 2 THEN DO: 
   FIND CODES WHERE CODES.Tbl_Name = "MED-NSP"
                AND CODES.CODE = pMedAct NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      pDesc = "*** ERROR ***".
      RETURN "ERROR".
   END.
   pDesc = CODES.Eng_Full.
   RETURN "".
END.
ASSIGN cType = ENTRY(1,pMedAct, ":")
       cCode = ENTRY(2,pMedAct, ":").
   
CASE cType:
    WHEN "1" THEN ASSIGN LL_Surgical = yes
                          c1st = "S"
                          LC_Table ="MED-NSP".
    WHEN "2" THEN ASSIGN LL_Surgical = NO
                         c1st = "D"
                         LC_Table ="MED-NSP".
    WHEN "3" THEN ASSIGN LL_Surgical = YES
                         c1st = ""
                         LC_Table ="MED-NSP-IMG".
    WHEN "4" THEN ASSIGN LL_Surgical = YES
                         c1st = ""
                         LC_Table ="MED-NSP-LAB".
    WHEN "5" THEN ASSIGN LL_Surgical = YES
                         c1st = ""
                         LC_Table ="MED-NSP-PAT".
    WHEN "6" THEN ASSIGN LL_Surgical = YES
                         c1st = ""
                         LC_Table ="MED-NSP-NUC".
    WHEN "9" THEN ASSIGN LL_Surgical = ?
                         c1st = "X"
                         LC_Table ="MED-NSP".
END CASE.

FIND CODES WHERE CODES.Tbl_Name = LC_Table
             AND CODES.CODE = cCode
             AND CODES.Code_Status = LL_Surgical NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN DO:
   pDesc = "*** ERROR ***".
   RETURN "ERROR".
END.
pDesc = CODES.Eng_Full.
RETURN "".

/* EOF lib\GetxMedAct.p */
