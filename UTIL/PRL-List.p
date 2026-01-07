/*   File: util\Prl-List.p
  Purpose: Display *.PRL Library Contents
*/  
/* DEF INPUT PARAMETER report-library AS CHARACTER. */
DEF VAR report-library AS CHARACTER NO-UNDO.

DEF VAR  report-list   AS CHARACTER INITIAL ""  NO-UNDO.
DEF VAR  report-count  AS INTEGER INITIAL 0   NO-UNDO.
DEF VAR  report-number AS INTEGER INITIAL  0   NO-UNDO.
DEF VAR  current-report-name AS CHARACTER INITIAL ""   NO-UNDO.
DEF VAR  report-txt    AS CHARACTER NO-UNDO.

report-library = "F:\IMS28\reports\reports.prl".

/* Run _getname.p to generate a list of reports in the specified library */

RUN aderb/_getname.p(report-library, OUTPUT report-list, 
                     OUTPUT report-count).
assign report-txt = replace(report-library,".prl", ".txt").
output to value(report-txt).
display "Contents of Library:" AT 5 report-library "as at:" string(today,"99/99/9999") SKIP(1)
   with frame hdr-frame no-box no-labels stream-io.
do report-number = 1 TO report-count:
   current-report-name = ENTRY(report-number, report-list).
   display report-number       AT 5 FORMAT ">>>9" LABEL "Rep#"  
           current-report-name      FORMAT "X(40)" LABEL "Report Name"
      with frame xxx down stream-io.
   down 1 with frame xxx.
end.
output close.
return "".
