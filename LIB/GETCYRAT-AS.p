/* =======================================================================
      FILE: lib\GetCYRat-AS.p
   PURPOSE: Get C/Y Central Bank Rate given the Date and the C/Y Code.
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Date       AS DATE NO-UNDO.
DEF INPUT  PARAMETER P_Cur_Code   LIKE CURRENCY.Cur_Code NO-UNDO.
DEF OUTPUT PARAMETER P_Rate       AS DECIMAL NO-UNDO.

IF P_Cur_Code = "01" THEN DO:
   P_Rate = 1.
   RETURN "".
END.
   
FIND CURRENCY WHERE CURRENCY.Cur_Code = P_Cur_Code NO-LOCK NO-ERROR.
IF AVAIL CURRENCY THEN DO:
    FIND CYRATES WHERE CYRATES.Fiscal_Year = STRING(YEAR(P_Date),"9999")
                   AND CYRATES.Cur_Code    = P_Cur_Code 
                   AND CYRATES.Cur_Month   = MONTH(P_Date) NO-LOCK NO-ERROR.
    IF AVAIL CYRATES THEN 
        P_Rate = CYRATES.Cur_Rate[DAY(P_Date)].
END.
RETURN "".

/* EOF lib\GetCYRat-AS.p */
