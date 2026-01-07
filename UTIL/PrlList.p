/*   File: util\PrlList.p
  Purpose: Returns the Reports List of a *.PRL Library using the "|" character.
*/  
DEF INPUT  PARAMETER report-library AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER reports-list   AS CHAR NO-UNDO.

DEF VAR  report-list   AS CHARACTER INITIAL ""  NO-UNDO.
DEF VAR  report-count  AS INTEGER INITIAL 0   NO-UNDO.
DEF VAR  report-number AS INTEGER INITIAL  0   NO-UNDO.
DEF VAR  current-report-name AS CHARACTER INITIAL ""   NO-UNDO.
DEF VAR  report-txt    AS CHARACTER NO-UNDO.

/* Run _getname.p to generate a list of reports in the specified library */

RUN util/compiled\_getname.r (report-library, OUTPUT report-list, 
                               OUTPUT report-count).
assign reports-list = "".
do report-number = 1 TO report-count:
   assign current-report-name = ENTRY(report-number, report-list)
          reports-list = reports-list + "|" + current-report-name.
end.
if reports-list <> "" THEN
   reports-list = substr(reports-list,2).
return "".
