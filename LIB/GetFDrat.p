/* =======================================================================
      FILE: lib\GetFDRat.p
   PURPOSE: Get FUND Rate given the Date and the FUND Code.
    AUTHOR: J.Roukoz
==========================================================================*/
DEF INPUT  PARAMETER P_Date       AS DATE NO-UNDO.
DEF INPUT  PARAMETER P_FUND_Code  LIKE FUNDS.FUNDCode NO-UNDO.
DEF OUTPUT PARAMETER P_BIDRate    AS DEC NO-UNDO.
DEF OUTPUT PARAMETER P_ASKRate    AS DEC NO-UNDO.

DEF SHARED VAR DQ-LIB1    AS HANDLE NO-UNDO.
DEF SHARED VAR GL_Develop AS LOG    NO-UNDO.
DEF        VAR LC_WORK    AS CHAR   NO-UNDO.

   
FIND FUNDS WHERE FUNDS.FUNDCode = P_FUND_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDS THEN
   {incl\MsgErr.i "FD0001"}     /* FUND Not Found */
IF FUNDS.FundType       = "3"  THEN DO:
    ASSIGN P_BIDRate = 1
           P_ASKRate = 1.
    RETURN "".
END.
FIND FUNDRATE WHERE FUNDRATE.RATEYear = string(YEAR(P_Date),"9999")
                AND FUNDRATE.FUNDCode    = P_FUND_Code 
                AND FUNDRATE.FUNDMonth   = Month(P_Date) NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDRATE THEN DO:
   MESSAGE "No FUND Rates found for:" P_FUND_Code "at:" P_Date
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
ASSIGN P_BIDRate = FUNDRATE.SBIDVALUE[Day(P_Date)]
       P_ASKRate = FUNDRATE.SASKVALUE[Day(P_Date)].
IF P_BIDRate < 0 OR P_ASKRate < 0 THEN DO:
   MESSAGE "Invalid FUND Rate for:" P_FUND_Code "at:" P_Date
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
/*
IF FUNDS.Last_Update < P_Date THEN DO:
   IF NOT GL_Develop THEN 
      {incl\MsgErr.i "FD0002"}    /* FUND Rate needs update */
END.
*/
RETURN "".

/* EOF lib\GetFDRat.p */
