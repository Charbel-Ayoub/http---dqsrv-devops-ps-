/*   File: winapi\DOSName.p
  Purpose: Retrieves the 8.3 pathname for an existing long pathname. 
*/ 
DEF VAR longname AS CHAR NO-UNDO.
DEF VAR shortname AS CHAR NO-UNDO.
DEF VAR returnvalue AS INTEGER NO-UNDO.
 
&GLOB shortsize 68
 
longname = "d:\ims3\winapi\OpenDocument.p".
shortname = FILL("-", {&shortsize}).
 
RUN GetShortPathNameA (longname,
                       OUTPUT shortname,
                       LENGTH(shortname),
                       OUTPUT ReturnValue).
 
IF ReturnValue > {&shortsize} THEN 
   MESSAGE "buffer too short, specify at least " ReturnValue
      VIEW-AS ALERT-BOX ERROR.
ELSE 
IF ReturnValue = 0 THEN 
   MESSAGE "file does not exist" 
      VIEW-AS ALERT-BOX ERROR.
ELSE DO:
   shortname = ENTRY(1, shortname, CHR(0)).
   MESSAGE "File:" longname SKIP(1)
           "DOS Name:" shortname SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
END.
PROCEDURE GetShortPathNameA EXTERNAL "kernel32.dll" :
  DEFINE INPUT  PARAMETER  lpszLongPath  AS CHAR.
  DEFINE OUTPUT PARAMETER  lpszShortPath AS CHAR.
  DEFINE INPUT  PARAMETER  cchBuffer     AS LONG.
  DEFINE RETURN PARAMETER  ReturnValue   AS LONG.
END PROCEDURE.
 

