define output parameter lc_string as char no-undo.

def stream i-stream.
DEF VAR sBuffer AS CHAR NO-UNDO.
DEF VAR sFlags  AS CHAR NO-UNDO.
DEF VAR sFile   AS CHAR NO-UNDO.
def var lc_file as char no-undo.
define var lc_filname as char no-undo.
def var lr_raw as raw no-undo.
def temp-table stationraw 
    field stationc as char
    field stationr as raw.

assign lc_file = "".
input stream i-stream from os-dir("c:\") no-echo.
repeat:
    IMPORT STREAM i-STREAM sFile sBuffer sFlags.
/*    message sfile.*/
    IF sFlags = "F" and substr(sFile,1,5) = "basst" and num-entries(sFile,".") > 1  THEN DO:
       lc_file = sBuffer.
       leave.
    END.
end.
/*message lc_file.*/
if lc_file = "" then do:
   lc_string = "".
   return "error".
end.
input stream i-stream close.
assign lc_filname = lc_file.
create stationraw.
input from VALUE (lc_filname).
import stationraw.
if stationc <> encode(string(stationr)) then do:
   lc_string = "".
   return "error".
end.
OUTPUT CLOSE. 
assign lr_raw = stationr.
create stationraw.
raw-transfer lr_raw to stationraw.
lc_string = stationc.
return "".
