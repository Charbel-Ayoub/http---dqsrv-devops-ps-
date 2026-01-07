/* =======================================================================
      FILE: lib\GetFDDes.p
   PURPOSE: Get Fund Long, Short Description & Nbr.Decimals
            in a List (Short, Long, #Dec) given the Fund Code.
    AUTHOR: J.Roukoz
==========================================================================*/
DEF INPUT  PARAMETER P_Fund_Code   LIKE FUNDS.FUNDCode NO-UNDO.
DEF INPUT  PARAMETER P_Message     AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER P_Fund_List   AS CHAR NO-UNDO.

{incl\sysvar.i}
DEF        VAR LC_WORK    AS CHAR   NO-UNDO.

FIND FUNDS WHERE FUNDS.FUNDCode = P_Fund_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDS THEN DO:
    P_Fund_List = "*** ERROR ***,NO,,,".
    IF P_Message THEN 
       {incl\Message.i "FD0001"}  /* FUND Not Found */
    RETURN "ERROR".
END.

ASSIGN P_Fund_List = Funds.FundDesc + "," + String(Funds.LocalFund) + "," + Funds.FundType +  "," + Funds.Cur_Code +  "," + Funds.CalCode. 

RETURN "".

/* EOF lib\GetFDDes.p */
