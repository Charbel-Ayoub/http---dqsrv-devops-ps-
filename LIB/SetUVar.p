/* =======================================================================
      FILE: lib\SetUVar.p
   PURPOSE: Create/Update User Variable
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER cSegment     AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER cVariable    AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER cValue       AS CHAR  NO-UNDO.

DEF SHARED VAR GI_UserNo  AS INT  NO-UNDO.
DEF VAR        cRecord    AS CHAR NO-UNDO.
DEF VAR        iPos       AS INT  NO-UNDO.

cRecord = STRING(GI_UserNo,"999") + "." + TRIM(cSegment).
FIND CODES WHERE CODES.Tbl_Name = "_USERS"
             AND CODES.Code     = cRecord EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF NOT AVAILABLE CODES THEN DO:
   IF LOCKED CODES THEN RETURN "LOCKED".
   CREATE CODES.
   ASSIGN CODES.Tbl_Name = "_USERS"
          CODES.Code     = cRecord.
END.
ASSIGN iPos = LOOKUP(cVariable, CODES.Eng_Full,"|").
IF iPos = 0 THEN DO:
   ASSIGN CODES.Eng_Full = CODES.Eng_Full + "|" + cVariable
          CODES.Frn_Full = CODES.Frn_Full + "|" + cValue.
END.
ELSE DO:
   ASSIGN ENTRY(iPos, CODES.Frn_Full, "|") = cValue.
END.
RETURN "".

/* EOF lib\SetUVar.p */
