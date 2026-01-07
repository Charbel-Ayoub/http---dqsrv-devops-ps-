/*  File: insur\ComputeBrkr.p
 Purpose: Compute Breakeven Ratio on a Given Limit and Tructure
*/

DEF INPUT  PARAMETER pLimit     AS int    NO-UNDO.
DEF INPUT  PARAMETER cStructure AS CHAR NO-UNDO.

DEF OUTPUT PARAMETER dRatio   AS int  NO-UNDO.


DEF VAR cLimits  AS CHAR NO-UNDO.
DEF VAR nLimits  AS INT  NO-UNDO.
DEF VAR cEntry   AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.

DEF TEMP-TABLE T-PCT NO-UNDO
    FIELD SubPct     AS DEC FORMAT ">>9 %"
    FIELD RatioPct   AS DEC FORMAT ">>9 %"
    INDEX T-PAYMENT SubPct.

ASSIGN dRatio  = 0.

IF cStructure = "" THEN RETURN "VOID-STRUCTURE".
IF NUM-ENTRIES(cStructure, "|") < 2 THEN RETURN "BAD-STRUCTURE".
ASSIGN cLimits = ENTRY(1, cStructure, "|")
       nLimits = NUM-ENTRIES(cLimits).
DO i = 1 TO nLimits:
    cEntry = ENTRY(i, cLimits).
    CREATE T-PCT.
    ASSIGN T-PCT.SubPct   = INT(ENTRY(1,cEntry,":"))
           T-PCT.RatioPct = int(ENTRY(2,cEntry,":")).
END.
/***************/
    FIND FIRST T-PCT WHERE T-PCT.SubPct >= pLimit NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-PCT THEN DO:
       FIND FIRST T-PCT NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-PCT THEN RETURN "NO-LIMITS".
    END.

    ASSIGN dRatio = T-PCT.RatioPct.
/****************/
RETURN "".

