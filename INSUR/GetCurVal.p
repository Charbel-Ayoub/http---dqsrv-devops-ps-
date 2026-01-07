/* File: insur\GetCurVal.p
   Note: used to get a Given Currency Value from the _SYSTEM.INI Table
*/

DEF INPUT  PARAMETER cParamCode AS CHAR NO-UNDO.
DEF INPUT  PARAMETER cCurCode   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER dDefault   AS DEC NO-UNDO.
DEF OUTPUT PARAMETER dRoundUp   AS DEC  NO-UNDO.
DEF VAR cCurList AS CHAR NO-UNDO.
DEF VAR cValList AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.

dRoundUp = dDefault.
FIND CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI"
             AND CODES.Code = cParamCode NO-LOCK NO-ERROR.

IF NOT AVAILABLE CODES THEN RETURN "".

ASSIGN cCurList = ENTRY(1, ENTRY(2, CODES.Eng_Full, "="), "|")
       cValList = ENTRY(2, ENTRY(2, CODES.Eng_Full, "="), "|")
       i = LOOKUP(STRING(INTEGER(cCurCode),"99"), cCurList).
IF i > 0 THEN
   dRoundUp = DECIMAL(ENTRY(i, cValList)).
/* MESSAGE cParamCode cCurCode dDefault dRoundUp. */
RETURN "".
