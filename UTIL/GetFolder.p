/*     File: util\GetFolder.p
    Purpose: GET Folder Name 
 Parameters: INPUT  pTitle  Dialog Box title
             OUTPUT pFolder Returned Folder Name
             OUTPUT pOK     True if Folder was Selected 
      Notes: A BETTER INTERFACE is ACHEIVED USING THE 
             Procedure:  lib\GetFoldr.p */

DEF INPUT  PARAMETER pTitle  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER pFolder AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER pOK     AS LOG  NO-UNDO.

DEF VAR cFolder AS CHAR  INIT "^" NO-UNDO.

SYSTEM-DIALOG GET-FILE cFolder
        TITLE      pTitle
        FILTERS    "Folder"   "^"
        USE-FILENAME
        UPDATE pOK.
IF pOK THEN pFolder = TRIM(cFolder, "^").

