/*    File: util\ReadDirectory.p
   Purpose: Given a directory, list the files in the directory   
 */

DEF INPUT PARAMETER cDirectoryName   AS CHARACTER NO-UNDO.
DEF OUTPUT PARAMETER cDirectoryList  AS CHARACTER NO-UNDO.
DEF OUTPUT PARAMETER cFileList       AS CHARACTER NO-UNDO.

DEF VAR cDelimiter AS CHARACTER NO-UNDO.
DEF VAR cRawList   AS CHARACTER NO-UNDO.
DEF VAR cLine      AS CHARACTER FORMAT "x(10000)" NO-UNDO.

DEF VAR cCurrentFileName  AS CHARACTER NO-UNDO.
DEF VAR iCurrentFile      AS INTEGER NO-UNDO.
DEF VAR iMaxFile          AS INTEGER NO-UNDO.

ASSIGN cDelimiter = CHR(250).  /* Something unlikely in a file name */

/* Pull in the list of files for the given directory */

IF OPSYS = "WIN32" THEN
  INPUT THRU "dir /b" VALUE(cDirectoryName).
ELSE 
  INPUT THRU ls VALUE(cDirectoryName).

  REPEAT:

    IMPORT UNFORMATTED cLine.

    ASSIGN cRawList = cRawList + cLine + cDelimiter.

  END.

INPUT CLOSE.

/* Figure out what the files are and put into the appropriate list */

ASSIGN iMaxFile = NUM-ENTRIES(cRawList, cDelimiter).
ASSIGN iMaxFile = iMaxFile - 1.  /* Drop the final delimiter */

DO iCurrentFile = 1 TO iMaxFile:

  ASSIGN cCurrentFileName = ENTRY (iCurrentFile, cRawList, cDelimiter).

  FILE-INFO:FILE-NAME = cDirectoryName + "/" + cCurrentFileName.

  IF FILE-INFO:FILE-TYPE BEGINS "D" OR FILE-INFO:FILE-TYPE BEGINS "L" THEN 
    ASSIGN cDirectoryList = cDirectoryList + cCurrentFileName + cDelimiter.
  ELSE
    ASSIGN cFileList = cFileList + cCurrentFileName + cDelimiter.

END. /* DO iCurrentFile = 1 TO iMaxFile: */

/* Knock off the final delimiters */

IF LENGTH (cFileList) > 0 THEN 
  ASSIGN cFileList = SUBSTRING(cFileList, 1, LENGTH(cFileList) - 1).

IF LENGTH (cDirectoryList) > 0 THEN 
  ASSIGN cDirectoryList = SUBSTRING(cDirectoryList, 1, LENGTH(cDirectoryList) -  1).


RETURN "".
