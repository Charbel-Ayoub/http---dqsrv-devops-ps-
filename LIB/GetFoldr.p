/*   File: lib\GetFoldr.p
  Purpose: Select Folder by User
*/
DEF INPUT  PARAMETER cTitle  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER cFolder AS CHAR NO-UNDO.
DEF VAR lCancelled  AS LOG   NO-UNDO.
    RUN winapi\BrFolder.p (cTitle,
                           output cFolder, 
                           output lCancelled).
    IF lCancelled THEN
       RETURN "ERROR".
RETURN "".
/* eof lib\GetFoldr.p */
