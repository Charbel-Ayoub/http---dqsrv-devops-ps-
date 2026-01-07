/* =======================================================================
      FILE: lib\GetUVar.p
   PURPOSE: Create/Update User Variable
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER cSegment     AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER cVariable    AS CHAR  NO-UNDO.
DEF OUTPUT PARAMETER cValue       AS CHAR  NO-UNDO.

DEF SHARED VAR GI_UserNo  AS INT  NO-UNDO.
DEF VAR        cRecord    AS CHAR NO-UNDO.
DEF VAR        iPos       AS INT  NO-UNDO.

cRecord = STRING(GI_UserNo,"999") + "." + TRIM(cSegment).
FIND CODES WHERE CODES.Tbl_Name = "_USERS"
             AND CODES.Code     = cRecord NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN RETURN "*".
ASSIGN iPos = LOOKUP(cVariable, CODES.Eng_Full,"|").
IF iPos = 0 THEN RETURN "*".
ASSIGN cValue = ENTRY(iPos, CODES.Frn_Full, "|").
RETURN "".

/* EOF lib\GetUVar.p */
