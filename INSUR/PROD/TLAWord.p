/* Program: insur\prod\TLAPrint.p 
   Purpose: Term Life Assurance Product Word Printing String 
*/

DEF PARAMETER BUFFER POLCOM         FOR POLCOM.
DEF INPUT  PARAMETER  PC_Lang       AS CHAR    NO-UNDO.
DEF OUTPUT PARAMETER  PC_ProdWord   AS CHAR    NO-UNDO.

DEF VAR i               AS INT      NO-UNDO.
DEF VAR cQ              AS CHAR     NO-UNDO.
DEF VAR cQma            AS CHAR     NO-UNDO.
DEF VAR cSQ             AS CHAR     NO-UNDO.
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LD_Work         AS DEC      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.

/* PRODUCT SPECIFIC CODE STARTS HERE */
DEF VAR LI_Lang         AS INT      NO-UNDO.
DEF VAR LC_WarSI        AS CHAR     NO-UNDO.
DEF VAR LC_AccSI        AS CHAR     NO-UNDO.
DEF VAR LC_PTDSI        AS CHAR     NO-UNDO.
DEF VAR LC_DeathCover   AS CHAR     NO-UNDO.
DEF VAR LC_Occup        AS CHAR     NO-UNDO.
DEF VAR LC_Payable      AS CHAR     NO-UNDO.
DEF VAR LI_PayFrq       AS INT      NO-UNDO.
DEF VAR LI_NbrMth       AS INT      NO-UNDO.
DEF VAR LD_LastPay      AS DATE     NO-UNDO.

FIND SMALIFE WHERE SMALIFE.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SMALIFE THEN RETURN "ERROR".

ASSIGN cQ        = '"'
       cQma      = '",'
       cQma      = '"~t'
       cSQ       = "'"
       CRLF      = CHR(13) + CHR(10)
       LI_Lang   = INTEGER(POLCOM.Lang) + 1.

/* PRODUCT SPECIFIC DATA - Build Policy Data 
   InsDOB,PayTerm,PolTerm,Profession,DeathCover,DeathSI,PTDSI,AccCover,AccSI,AccPTDSI,
   WarCover,WarSI,WarPTDSI,WoPCover,Substandard */

RUN lib\GetProf.p  (SMALIFE.Prof_Code, no, OUTPUT LC_Occup).
IF RETURN-VALUE = "ERROR" 
   THEN LC_Occup = "".
   ELSE LC_Occup = REPLACE(ENTRY(1, LC_Occup), cQ, cSQ).
ASSIGN LC_PTDSI   = TRIM(STRING(ROUND(SMALIFE.DeathSI * SMALIFE.PTDPctSI / 100,0),">>>,>>>,>>>,>>>"))
       LC_AccSI   = TRIM(STRING(SMALIFE.AccSI, ">>>,>>>,>>>,>>>"))
       LC_WarSI   = TRIM(STRING(SMALIFE.WarSI, ">>>,>>>,>>>,>>>")).
       LC_Payable = "".
IF POLCOM.Pay_Frq <> "S" THEN DO:
   ASSIGN LI_PayFrq  = INDEX("YHQM", POLCOM.Pay_Frq)
          LI_PayFrq  = INTEGER(ENTRY(LI_PayFrq,"12,6,3,1"))
          LI_NbrMth  = (SMALIFE.PayTerm * LI_PayFrq) - LI_PayFrq
          LD_LastPay = SMALIFE.Inception.
   RUN lib\AddMth.p (INPUT-OUTPUT LD_LastPay, LI_NbrMth).
   LC_Payable = " during " + TRIM(STRING(SMALIFE.PayTerm,">>9")) + 
                " Years, with the Last Payment due on " +
                STRING(LD_LastPay, "99/99/9999").
END.
ASSIGN 
  PC_ProdWord = cQ + STRING(SMALIFE.InsDOB, "99/99/9999")  + cQma +
                cQ + LC_Payable                            + cQma +
                cQ + STRING(SMALIFE.PolTerm, ">>>")        + cQma +
                cQ + LC_Occup                              + cQma +
                cQ + SMALIFE.DeathCover                    + cQma +
                cQ + TRIM(STRING(SMALIFE.DeathSI, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + (IF SMALIFE.DeathCover > "1" THEN LC_PTDSI ELSE "------") + cQma +
                cQ + SMALIFE.AccCover                      + cQma +
                cQ + (IF SMALIFE.AccCover > "0" THEN LC_AccSI ELSE "------") + cQma +
                cQ + (IF SMALIFE.AccCover > "1" THEN LC_AccSI ELSE "------") + cQma +
                cQ + SMALIFE.WarCover                      + cQma +
                cQ + (IF SMALIFE.WarCover > "0" THEN LC_WarSI ELSE "------") + cQma +
                cQ + (IF SMALIFE.WarCover > "1" THEN LC_WarSI ELSE "------") + cQma +
                cQ + (IF SMALIFE.WoPCover    THEN "YES" ELSE "")        + cQma +
                cQ + (IF SMALIFE.Substandard THEN "YES" ELSE "") + cQ.
RETURN "".

/* eof insur\prod\TLAPrint.p */
