/* File: lib\CleanString.p
 Purpose: Clean a Given String by eliminating a set a Characters to Delete
*/

DEF INPUT PARAMETER MessyString   AS CHARACTER NO-UNDO.
DEF INPUT PARAMETER DelChars      AS CHARACTER NO-UNDO.
DEF OUTPUT PARAMETER CleanString  AS CHARACTER NO-UNDO.

DEF VAR i AS INTEGER NO-UNDO.
DEF VAR l AS INTEGER NO-UNDO.
DEF VAR c AS CHARACTER NO-UNDO.

ASSIGN l = LENGTH(DelChars)
       CleanString = MessyString.

DO i = 1 TO l:

  CleanString = REPLACE(CleanString, SUBSTRING(DelChars, i, 1), "").
  
END. 
RETURN "".
