/*   File: winapi\ProgSer.p
  Purpose: Get The Current Progress Executable Name, Version & s/n
           This procedure is convenient for tech support: it shows some 
           information about the currently running Progress process like path 
           and name of the Progress executable ("D:\DLC\BIN\PROWIN32.EXE"), the 
           Progress version ("8.2C") and the serial number. 
*/

DEF VAR hModule  AS INTEGER   NO-UNDO.
DEF VAR FileName AS CHARACTER NO-UNDO.
DEF VAR RetVal   AS INTEGER   NO-UNDO.

ASSIGN hModule  = ?
       FileName = FILL(" ",256).

RUN GetModuleFileNameA(hModule, OUTPUT FileName, 256, OUTPUT RetVal).

MESSAGE "Progress exe :" SUBSTRING(FileName, 1, RetVal) SKIP
        "version:"       PROVERSION SKIP
        "Serial number:" _SERIAL 
   VIEW-AS ALERT-BOX.     

PROCEDURE GetModuleFileNameA EXTERNAL "kernel32.dll" :
  DEFINE INPUT  PARAMETER hModule    AS LONG.
  DEFINE OUTPUT PARAMETER lpFilename AS CHAR.
  DEFINE INPUT  PARAMETER nSize      AS LONG.
  DEFINE RETURN PARAMETER ReturnSize AS LONG.
END PROCEDURE.



