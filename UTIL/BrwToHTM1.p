/*-------------------------------------------------------------------------- 
    File: util\BrwToHTM.p
 Purpose: Save a browse content, as HTML 
  Syntax: 
----------------------------------------------------------------------------*/ 
DEF INPUT PARAMETER hBrwHndl  AS WIDGET-HANDLE NO-UNDO.
DEF INPUT PARAMETER cTitle    AS CHAR          NO-UNDO.
DEF INPUT PARAMETER cColumns  AS CHAR          NO-UNDO.
DEF INPUT PARAMETER cHTMLFile AS CHAR          NO-UNDO.

{incl\sysvar.i}

&SCOPED-DEFINE BROWSE-NAME    hBrwHndl
DEF VAR cFileName AS CHAR NO-UNDO. 
DEF VAR li_ok     AS INT  NO-UNDO. 
DEF VAR ll_ok     AS LOG  NO-UNDO. 

DEF STREAM HTMLStream. 

cFileName = cHTMLFile.
IF INDEX (cFileName,".html") = 0 THEN 
   cFileName = cFileName + ".html". 
RUN CreateHTM (cFileName, OUTPUT li_ok). 

PROCEDURE CreateHTM :
DEF INPUT  PARAMETER ic_file  AS CHAR   NO-UNDO. 
DEF OUTPUT PARAMETER oi_max   AS INT    NO-UNDO. 
  
DEF VAR                 lh_browse       AS HANDLE                   NO-UNDO. 
DEF VAR                 lh_widg         AS HANDLE                   NO-UNDO. 
DEF VAR                 lc_file         AS CHAR                     NO-UNDO. 
DEF VAR                 lc_ligne        AS CHAR FORMAT  "x(256)"    NO-UNDO. 
DEF VAR                 lc_nom_soc      AS CHAR                     NO-UNDO. 
DEF VAR                 lc_nom_unit     AS CHAR                     NO-UNDO. 
DEF VAR                 lc_nom_gest     AS CHAR                     NO-UNDO. 
DEF VAR                 lc_nom_per      AS CHAR                     NO-UNDO. 
DEF VAR                 li_max          AS INTE                     NO-UNDO. 
DEF VAR                 li_max_col      AS INTE EXTENT 20           NO-UNDO. 

  

  
ASSIGN lc_file = ic_file . 
OUTPUT STREAM HTMLStream TO VALUE(lc_file) . 
lc_ligne = '<!DOCTYPE HTML PUBLIC "-//IETF//DTD HTML//EN">'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<html>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<head>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<meta http-equiv="Content-Type" content="text/html; charset=iso-8859-1">'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<meta name="GENERATOR" content="IMS.2 (c) Data Quest sal.">'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<title>' +  CAPS(GC_CoName) + '</title>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<body>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne =  '<p><font color="#FF0000" face="Arial"><strong>' + CAPS(GC_CoName) + '</strong></font></p>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
/* Title */
lc_ligne =  '<p><font color="#800080" face="Arial"><strong>' + cTitle  + '</strong></font></p>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP.
lc_ligne = '<table border="1"> <tr>' . 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP.
lc_ligne = '<td><font color="#800080" size="1" face="Arial"><strong>Request</strong></font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<td><font size="1" face="Arial">' + "DEMO" + '</font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<td><font color="#800080" size="1" face="Arial"><strong>Date</strong></font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<td><font size="1" face="Arial">' + STRING(TODAY,"99/99/9999") + '</font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '</tr> <tr>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP.
lc_ligne = '<td><font color="#800080" size="1" face="Arial"><strong>Requestor</strong></font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<td><font size="1" face="Arial">' + "DemoRequestor" + '</font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<td><font color="#800080" size="1" face="Arial"><strong>Time</strong></font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<td><font size="1" face="Arial">' + STRING(TIME,"HH:MM") + '</font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP.
lc_ligne = '</tr> <tr>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP.
lc_ligne = '<td><font color="#800080" size="1" face="Arial"><strong>Source</strong></font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<td><font size="1" face="Arial">' + "IMS.2" + '</font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '<td><font color="#800080" size="1" face="Arial"><strong>Cleared by</strong></font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP.
lc_ligne = '<td><font size="1" face="Arial">' + "ClearedByName" + '</font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
lc_ligne = '</table>'. 
  PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 

  ASSIGN ll_ok     = {&BROWSE-NAME}:SELECT-ROW(1)
         lc_ligne  = ""
         lh_browse = {&BROWSE-NAME}. 
  IF NOT ll_ok THEN RETURN "".
     /* MESSAGE "Browse Handle:" lh_Browse. */
  IF NOT VALID-HANDLE( lh_browse ) THEN RETURN "". 
     /* MESSAGE "Browse Handle:" lh_Browse "IS VALID". */
  lh_widg = lh_browse:FIRST-COLUMN. 
  MESSAGE "Browse Handle:FIRST-COLUMN IS VALID".
  IF NOT VALID-HANDLE( lh_widg )   THEN RETURN "". 

     /* DO WHILE ll_ok: */
        ASSIGN lh_widg  = lh_browse :FIRST-COLUMN
               lc_ligne = ""
               li_ok    = 1. 
        DO WHILE VALID-HANDLE( lh_widg ):
           /*IF li_max_col[li_ok] <  LENGTH(lh_widg:SCREEN-VALUE) THEN 
              ASSIGN li_max_col[li_ok] = LENGTH(lh_widg:SCREEN-VALUE). */
           IF li_max_col[li_ok] <  lh_widg:WIDTH-CHARS THEN 
              li_max_col[li_ok] = lh_widg:WIDTH-CHARS.
           ASSIGN lh_widg = lh_widg :NEXT-COLUMN
                  li_ok   = li_ok + 1.
           IF li_ok > 20 THEN LEAVE. 
        END. /*do column*/ 
        /* ll_ok    = {&BROWSE-NAME}:SELECT-NEXT-ROW(). */
        PROCESS EVENTS.
     /* END. */
     MESSAGE li_OK.     
     ASSIGN lh_widg  = lh_browse :FIRST-COLUMN
            ll_ok    = {&BROWSE-NAME}:SELECT-ROW(1)
            lc_ligne    = ""
            li_ok = 1. 

     lc_ligne = '<table border="1"> <tr>' . 
       PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 

     REPEAT : 
       IF NOT VALID-HANDLE( lh_widg ) THEN LEAVE. 
       IF lh_widg:LABEL <> ? THEN DO:
          lc_ligne = '<td><font color="#800080" size="1" face="Arial"><strong>' + 
                     lh_widg:LABEL  + FILL( " " , li_max_col[li_ok] - LENGTH(lh_widg:LABEL)) +
                     '</strong></font></td>'. 
            PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP.
          lh_widg  = lh_widg :NEXT-COLUMN. 
       END. 
       li_ok = li_ok + 1. 
       IF li_ok > 20 THEN LEAVE. 
     END. /*do column*/ 
  
     DO li_ok = 1 TO 20: 
        li_max = li_max + li_max_col[li_ok] + 1 . 
     END. 
     oi_max = li_max. 
     lc_ligne = '</tr>' . 
       PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 

     ll_ok = {&BROWSE-NAME}:SELECT-ROW(1).
     DO WHILE ll_ok:
        ASSIGN lh_widg  = lh_browse :FIRST-COLUMN
               lc_ligne = ""
               li_ok    = 1.
        lc_ligne = '<tr>' . 
          PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
        DO WHILE VALID-HANDLE( lh_widg ):
           IF lh_widg:DATA-TYPE BEGINS "INT" OR 
              lh_widg:DATA-TYPE BEGINS "DEC" THEN DO: 
              lc_ligne = '<td> <font color="#000000" size="1" face="Arial"> ' + 
                         FILL( " " , li_max_col[li_ok] - LENGTH(lh_widg:SCREEN-VALUE)) +
                         lh_widg:SCREEN-VALUE  + '</font> </td>'. 
                PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
           END. 
           ELSE DO:
              lc_ligne = '<td><font color="#000000" size="1" face="Arial"> ' + 
                         lh_widg:SCREEN-VALUE + FILL( " " , li_max_col[li_ok] - LENGTH(lh_widg:SCREEN-VALUE)) + 
                         '</font></td>'.
                PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP.
           END. 
           ASSIGN lh_widg = lh_widg :NEXT-COLUMN
                  li_ok   = li_ok + 1. 
           IF li_ok > 20 THEN LEAVE. 
        END. /*do column*/ 
        lc_ligne = '</tr>' . 
          PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
        ll_ok = {&BROWSE-NAME}:SELECT-NEXT-ROW(). 
        PROCESS EVENTS. 
     END. 
     lc_ligne = '</table>'. 
       PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
     lc_ligne = '</body>'. 
       PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
     lc_ligne = '</html>'. 
       PUT STREAM HTMLStream UNFORMATTED lc_ligne SKIP. 
OUTPUT STREAM HTMLStream CLOSE . 
RETURN "". 
END PROCEDURE. 
