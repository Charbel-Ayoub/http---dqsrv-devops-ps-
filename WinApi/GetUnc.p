/*    File: GetUNC.p 
   Purpose: Convert Local name to UNC name
     Notes: Procedure WNetGetConnectionA retrieves the name of the network 
            resource associated with a local device. In other words, it can 
            be used to get the UNC name for a mapped network drive or printer. 
            If K: is the drive letter of a mapped network drive, the following 
            example finds the UNC name for this network drive. 

*/
DEF INPUT  PARAMETER DriveName AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER UNCName   AS CHAR NO-UNDO.

DEF VAR NameLen    AS INT   NO-UNDO INIT 100.
DEF VAR RetBool    AS INT   NO-UNDO.

UNCName = FILL("x",namelen).
RUN WNetGetConnectionA ( DriveName,
                         OUTPUT UNCName,
                         INPUT-OUTPUT NameLen,
                         OUTPUT RetBool).

IF RetBool = 0 THEN
   UNCName = SUBSTR(UNCName, 1, NameLen).
ELSE
   UNCName = "".

RETURN "".

/* API definitions used in this example, not listed in windows.p : */

PROCEDURE WNetGetConnectionA EXTERNAL "mpr.dll" :
  DEFINE INPUT        PARAMETER lpDrive    AS CHAR.
  DEFINE OUTPUT       PARAMETER lpUNCName  AS CHAR.
  DEFINE INPUT-OUTPUT PARAMETER lpnLength  AS LONG.
  DEFINE RETURN       PARAMETER RetBool    AS LONG.
END PROCEDURE.
