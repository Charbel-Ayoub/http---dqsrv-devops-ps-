DEF INPUT PARAM  PC_TblName   AS CHAR NO-UNDO.
DEF INPUT PARAM  PC_FieldName AS CHAR NO-UNDO.
DEF INPUT PARAM  PI_VehNo     AS INT  NO-UNDO.
DEF INPUT PARAM  PI_SerNo     AS INT  NO-UNDO.
DEF OUTPUT PARAM PC_Value     AS CHAR NO-UNDO.

DEF VAR hField                 AS HANDLE        NO-UNDO.
DEF VAR hBuffer                AS HANDLE        NO-UNDO.
DEF VAR q1                     AS WIDGET-HANDLE NO-UNDO.
DEF VAR hb                     AS HANDLE        NO-UNDO.
DEF VAR cRowID                 AS CHAR          NO-UNDO.

CREATE BUFFER hBuffer FOR TABLE PC_TBLNAME.
CREATE BUFFER hb FOR TABLE PC_TBLNAME.
CREATE QUERY q1.
          
q1:SET-BUFFERS(HB).
CASE Pc_TblName:
    WHEN "ClmDetails" THEN DO:
        q1:QUERY-PREPARE('FOR EACH ' +  PC_TBLNAME +  ' WHERE ClaimSerno =  ' + STRING(PI_SERNO) +
                     ' AND ClaimantType = "V" AND ClaimantNo  = ' + STRING(PI_VehNo)).
    END.
    OTHERWISE DO :
        RETURN "Error".
    END.
END CASE.
q1:QUERY-OPEN().
q1:GET-NEXT.
cRowid = STRING(HB:ROWID) .

hBuffer:FIND-BY-ROWID(TO-ROWID(cRowid)).

ASSIGN hField = hBuffer:BUFFER-FIELD(PC_FieldName) NO-ERROR.
ASSIGN PC_Value = hField:BUFFER-VALUE . /*MESSAGE  hField:NAME.*/

RETURN "".
