def stream i-stream.
DEF VAR sBuffer AS CHAR NO-UNDO.
DEF VAR sFlags  AS CHAR NO-UNDO.
DEF VAR sFile   AS CHAR NO-UNDO.

def var lc_file as char no-undo.
input stream i-stream from os-dir("c:") no-echo.
repeat:
    IMPORT STREAM i-STREAM sFile sBuffer sFlags.
    IF sFlags = "F" and substr(sFile,1,4) = "bas_" and 
       num-entries(sFile,".") > 1 and entry(2,sFile,".") = "fyl"  THEN DO:
       lc_file = sBuffer.
       leave.
    END.
end.
input stream i-stream close.
message lc_file.
return "".
