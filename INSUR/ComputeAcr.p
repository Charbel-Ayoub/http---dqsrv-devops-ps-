/*  File: insur\ComputeAcr.p
 Purpose: Compute Acquisition/Commission on a Given YEAR and Tructure
*/

DEF INPUT  PARAMETER pYear      AS int    NO-UNDO.
DEF INPUT  PARAMETER pPremium   AS DEC    NO-UNDO.
DEF INPUT  PARAMETER pAlloc     AS DEC    NO-UNDO.
DEF INPUT  PARAMETER cStructure AS CHAR NO-UNDO.
DEF INPUT  PARAMETER nDecimals  AS INT  NO-UNDO.

DEF OUTPUT PARAMETER dAqsAmt   AS DEC  NO-UNDO.


DEF VAR cLimits  AS CHAR NO-UNDO.
DEF VAR nLimits  AS INT  NO-UNDO.
DEF VAR cEntry   AS CHAR NO-UNDO.
DEF VAR dMinFee  AS DEC  NO-UNDO.
DEF VAR dMaxFee  AS DEC  NO-UNDO.
DEF VAR dPremium AS DEC  NO-UNDO.
DEF VAR dAlloc   AS DEC  NO-UNDO.
DEF VAR ll_as_sna AS LOG NO-UNDO.

DEF VAR i AS INT NO-UNDO.

DEF TEMP-TABLE T-PCT NO-UNDO
    FIELD Limit AS INT FORMAT ">>9"
    FIELD RemPct   AS DEC FORMAT ">>9.99 %"
    FIELD MaxPct   AS DEC FORMAT ">>9.99 %"
    FIELD OnPrm    AS log 
    INDEX T-PAYMENT Limit.

ASSIGN dAqsAmt  = 0
       dPremium = ABSOLUTE(pPremium)
       dAlloc   = ABSOLUTE(pAlloc)
       ll_as_sna = (nDecimals = 99)
       nDecimals = (IF nDecimals = 99 THEN 0 ELSE nDecimals).
/* IF dPremium = 0 or dAlloc = 0 THEN RETURN "". */

IF cStructure = "" THEN RETURN "VOID-STRUCTURE".
/*IF NUM-ENTRIES(cStructure, "|") < 2 THEN RETURN "BAD-STRUCTURE".*/
ASSIGN cLimits = cStructure /*ENTRY(1, cStructure, "|")*/
       nLimits = NUM-ENTRIES(cLimits).
DO i = 1 TO nLimits:
    cEntry = ENTRY(i, cLimits).
    CREATE T-PCT.
    ASSIGN T-PCT.Limit = INTEGER(ENTRY(1,cEntry,":"))
           T-PCT.remPct   = DECIMAL(ENTRY(2,cEntry,":")).
    if num-entries(cEntry,":") > 2 then T-PCT.onPrm   = (ENTRY(3,cEntry,":") = "Y").
    else assign T-PCT.onPrm   = False
                dAlloc        = dPremium.
END.
/***************/
    FIND FIRST T-PCT WHERE T-PCT.Limit >= pYear NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-PCT THEN DO:
       FIND last T-PCT NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-PCT THEN RETURN "NO-LIMITS".
    END.

    ASSIGN  T-PCT.remPct = (IF ll_as_sna THEN TRUNCATE(T-PCT.remPct,0) ELSE T-PCT.remPct)
            dAqsAmt = (pAlloc * T-PCT.remPct / 100).
    IF T-PCT.OnPrm THEN ASSIGN dAqsAmt = (dAqsAmt * dPremium / dAlloc).
    ASSIGN dAqsAmt = ROUND(dAqsAmt, nDecimals).
    
/****************/
IF pPremium < 0 THEN dAqsAmt = - dAqsAmt.
RETURN "".

