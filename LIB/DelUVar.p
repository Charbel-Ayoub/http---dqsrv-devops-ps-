/* =======================================================================
      FILE: lib\DelUVar.p
   PURPOSE: Delete User Variable
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER cSegment     AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER cVariable    AS CHAR  NO-UNDO.

DEF SHARED VAR GI_UserNo  AS INT  NO-UNDO.
DEF VAR        cRecord    AS CHAR NO-UNDO.
DEF VAR        iPos       AS INT  NO-UNDO.

cRecord = STRING(GI_UserNo,"999") + "." + TRIM(cSegment).
FIND CODES WHERE CODES.Tbl_Name = "_USERS"
             AND CODES.Code     = cRecord EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF AVAILABLE CODES THEN DO:
   ASSIGN iPos = LOOKUP(cVariable, CODES.Eng_Full,"|").
   IF iPos > 0 THEN DO:
      ASSIGN ENTRY(iPos, CODES.Eng_Full, "|") = "**VAR**"
             ENTRY(iPos, CODES.Frn_Full, "|") = "**VAL**"
             CODES.Eng_Full = REPLACE(CODES.Eng_Full, "|**VAR**", "")
             CODES.Frn_Full = REPLACE(CODES.Frn_Full, "|**VAL**", "").
   END.
END.
RETURN "".

/* EOF lib\DelUVar.p */
