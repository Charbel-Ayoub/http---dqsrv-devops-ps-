/*   File: lib\ProdExt.p
  Purpose: Get Product Extension Status
*/
DEF INPUT  PARAMETER cExtension    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER cProduct      AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER lExtension    AS LOG  NO-UNDO.

FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
             AND CODES.Code = cExtension NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN RETURN "".
ASSIGN lExtension = (LOOKUP(cProduct, CODES.Frn_Full) > 0).
RETURN "".
