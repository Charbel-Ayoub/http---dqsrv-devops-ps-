DEF INPUT PARAMETER PI_STNO         AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_AGCNO        AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_OLDAGCNO     AS INT   NO-UNDO.

DEF VAR lc_dir          as char             no-undo.
DEF VAR lc_dirname      as char             no-undo.
DEF VAR LC_FILE         AS CHAR             NO-UNDO.
DEF VAR LC_FULLNAME     AS CHAR             NO-UNDO.
DEF VAR lc_oldfname     AS CHAR             NO-UNDO.
DEF VAR lc_nwfname      AS CHAR             NO-UNDO.
DEF VAR lc_work         AS CHAR             NO-UNDO.
DEF VAR lr_work         AS raw              NO-UNDO.
def temp-table stationraw 
    field stationc as char
    field stationr as raw.

 /**********SEARCH IF DIR ALREADY EXIST*********/
ASSIGN LC_DIR = "..\Bas2Stno".
os-create-dir value(lc_dir).
 /***********************************************/

IF  PI_OLDAGCNO >= 0 THEN DO:
    ASSIGN lc_oldfname = "BasSt" + STRING(PI_StNo,"9999") + "." + STRING(PI_OLDAGCNO,"999").
    assign lc_fullname = LC_DIR + "\" + lc_oldfname.
           lc_file = search(lc_fullname).
    IF LC_FILE <> ? then do:
        os-delete value(lc_fullname).
    end.
END.
ASSIGN lc_nwfname = LC_DIR + "\" + "BasSt" + STRING(PI_StNo,"9999") + "." + STRING(PI_AgcNo,"999")
       lc_work    = "STATION=" + STRING(PI_AGCNO,"999") + "-" + STRING(PI_STNO,"9999").

create stationraw.
assign stationc = lc_work.
raw-transfer stationraw to lr_work.       
create stationraw.
assign stationr = lr_work
       stationc = encode(string(lr_work)).
OUTPUT TO VALUE (lc_nwfname).
export stationraw.
OUTPUT CLOSE. 
return "".
