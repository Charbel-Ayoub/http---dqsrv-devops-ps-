/*  File: insur\ComputeRate.p
 Purpose: Compute Rate on a Given YEAR and Fees Tructure
*/

DEF INPUT  PARAMETER pYear      AS int    NO-UNDO.
DEF INPUT  PARAMETER pAmount    AS DEC    NO-UNDO.
DEF INPUT  PARAMETER cStructure AS CHAR NO-UNDO.
DEF INPUT  PARAMETER nDecimals  AS INT  NO-UNDO.

DEF OUTPUT PARAMETER dFeesAmt   AS DEC  NO-UNDO.


DEF VAR cOption  AS CHAR NO-UNDO.
DEF VAR cLimits  AS CHAR NO-UNDO.
DEF VAR nLimits  AS INT  NO-UNDO.
DEF VAR cEntry   AS CHAR NO-UNDO.
DEF VAR dFlatPct AS DEC  NO-UNDO.
DEF VAR dMinFee  AS DEC  NO-UNDO.
DEF VAR dMaxFee  AS DEC  NO-UNDO.
DEF VAR dAmount  AS DEC  NO-UNDO.
DEF VAR i AS INT NO-UNDO.

DEF TEMP-TABLE T-PCT NO-UNDO
    FIELD Limit AS INT FORMAT ">>9"
    FIELD Pct   AS DEC FORMAT ">9.99"
    FIELD AMNT  AS DEC FORMAT ">>>,>>>,>>9.99"
    INDEX T-PAYMENT Limit.

ASSIGN dFeesAmt = 0
       dAmount  = ABSOLUTE(pAmount).
IF dAmount = 0 THEN RETURN "".
IF cStructure = "" THEN RETURN "". /*"VOID-STRUCTURE"*/
IF NUM-ENTRIES(cStructure, "|") < 6 THEN RETURN "BAD-STRUCTURE".
ASSIGN cOption = ENTRY(1, cStructure, "|")
       i = LOOKUP(cOption, "FA,FP,SP,SA,CP").
IF i = 0 THEN RETURN ("BAD-OPTION-" + cOption).
IF i > 2 THEN DO:
   ASSIGN cLimits = ENTRY(6, cStructure, "|")
          nLimits = NUM-ENTRIES(cLimits).
   DO i = 1 TO nLimits:
      cEntry = ENTRY(i, cLimits).
      CREATE T-PCT.
      ASSIGN T-PCT.Limit = INTEGER(ENTRY(1, cEntry, ":")).
      IF cOption = "SA" THEN
         T-PCT.AMNT   = DECIMAL(ENTRY(2, cEntry, ":")).
      ELSE
         T-PCT.Pct   = DECIMAL(ENTRY(2, cEntry, ":")).
   END.
END.
CASE cOption:
     WHEN "FA" THEN DO:
          dFeesAmt = DECIMAL(ENTRY(2, cStructure, "|")) NO-ERROR.
          IF ERROR-STATUS:ERROR THEN RETURN "BAD-FLAT-AMT".
      END.
     WHEN "FP" THEN DO:
          ASSIGN dFlatPct = DECIMAL(ENTRY(3, cStructure, "|"))
                 dMinFee  = DECIMAL(ENTRY(4, cStructure, "|"))
                 dMaxFee  = DECIMAL(ENTRY(5, cStructure, "|")) NO-ERROR.
          IF ERROR-STATUS:ERROR THEN RETURN "BAD-FLAT-PCT".
          dFeesAmt = MAX(dMinFee, ROUND(dAmount * dFlatPct / 100, nDecimals)).
          IF dMaxFee > 0 THEN
             dFeesAmt = MIN(dMaxFee, dFeesAmt).
      END.
     WHEN "SA" THEN DO:
          FIND FIRST T-PCT WHERE T-PCT.Limit >= pYear NO-LOCK NO-ERROR.
          IF NOT AVAILABLE T-PCT THEN DO:
             FIND FIRST T-PCT NO-LOCK NO-ERROR.
             IF NOT AVAILABLE T-PCT THEN RETURN "NO-LIMITS".
          END.
          dFeesAmt = T-PCT.AMNT.
     END.
     WHEN "SP" THEN DO:
          ASSIGN dMinFee  = DECIMAL(ENTRY(4, cStructure, "|"))
                 dMaxFee  = DECIMAL(ENTRY(5, cStructure, "|")) NO-ERROR.
          IF ERROR-STATUS:ERROR THEN RETURN "BAD-SP-STR".
          FIND FIRST T-PCT WHERE T-PCT.Limit >= pYear NO-LOCK NO-ERROR.
          IF NOT AVAILABLE T-PCT THEN DO:
             FIND LAST T-PCT NO-LOCK NO-ERROR.
             IF NOT AVAILABLE T-PCT THEN RETURN "NO-LIMITS".
          END.
          dFeesAmt = MAX(dMinFee, ROUND(dAmount * T-PCT.Pct / 100, nDecimals)).
          IF dMaxFee > 0 THEN
             dFeesAmt = MIN(dMaxFee, dFeesAmt).
      END.
     WHEN "CP" THEN DO:
          ASSIGN dMinFee  = DECIMAL(ENTRY(4, cStructure, "|"))
                 dMaxFee  = DECIMAL(ENTRY(5, cStructure, "|")) NO-ERROR.
          IF ERROR-STATUS:ERROR THEN RETURN "BAD-CP-STR".
          FOR EACH T-PCT NO-LOCK:
              IF T-PCT.Limit <= pYear THEN DO:
                 ASSIGN dFeesAmt = dFeesAmt + (dAmount * T-PCT.Pct / 100).
              END.
              ELSE DO:
                 ASSIGN dFeesAmt = dFeesAmt + (dAmount * T-PCT.Pct / 100).
                 LEAVE.
              END.
          END.
          dFeesAmt = MAX(dMinFee, ROUND(dFeesAmt, nDecimals)).
          IF dMaxFee > 0 THEN
             dFeesAmt = MIN(dMaxFee, dFeesAmt).
      END.
END CASE.
IF pAmount < 0 THEN
   dFeesAmt = - dFeesAmt.
RETURN "".

