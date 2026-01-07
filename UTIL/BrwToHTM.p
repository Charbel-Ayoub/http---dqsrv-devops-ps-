/*-------------------------------------------------------------------------- 
    File: util\BrwToHTM.p
 Purpose: Save a browse content, as HTML 
  Syntax: 
----------------------------------------------------------------------------*/ 
DEF INPUT PARAMETER hBrwHndl    AS WIDGET-HANDLE NO-UNDO.
DEF INPUT PARAMETER cTitle      AS CHAR          NO-UNDO.
DEF INPUT PARAMETER cRequest    AS CHAR          NO-UNDO.
DEF INPUT PARAMETER cRequestor  AS CHAR          NO-UNDO.
DEF INPUT PARAMETER cSource     AS CHAR          NO-UNDO.
DEF INPUT PARAMETER cClearedBy  AS CHAR          NO-UNDO.
DEF INPUT PARAMETER cNotes      AS CHAR          NO-UNDO.
DEF INPUT PARAMETER lCopyright  AS LOG NO-UNDO.
DEF INPUT PARAMETER lDisclaimer AS LOG NO-UNDO.
DEF INPUT PARAMETER lMailDQ     AS LOG NO-UNDO.
DEF INPUT PARAMETER cHTMLFile   AS CHAR          NO-UNDO.

{incl\sysvar.i}

&SCOPED-DEFINE BROWSE-NAME    hBrwHndl
&SCOPED-DEFINE LGREEN-COLOR   "#00AF00"
&SCOPED-DEFINE DGREEN-COLOR   "#800040"
&SCOPED-DEFINE MAGENTA-COLOR  "#800080"
&SCOPED-DEFINE RED-COLOR      "#FF0000"
&SCOPED-DEFINE DRED-COLOR     "#AF0000"
&SCOPED-DEFINE LBLUE-COLOR    "#0000FF"
&SCOPED-DEFINE DBLUE-COLOR    "#000099"
&SCOPED-DEFINE LORANGE-COLOR  "#FFCC99"
&SCOPED-DEFINE WHITE-COLOR    "#FFFFFF"
&SCOPED-DEFINE LGRAY-COLOR    "#DDDDDD"

DEF VAR cColumns     AS CHAR          NO-UNDO.
DEF VAR cLabels      AS CHAR          NO-UNDO.
DEF VAR iMaxRows     AS INT           NO-UNDO.
DEF VAR lCurrent     AS LOG           NO-UNDO.
DEF VAR cBrwTitle    AS CHAR          NO-UNDO.
DEF VAR LC_Work   AS CHAR NO-UNDO. 
DEF VAR cFileName AS CHAR NO-UNDO. 
DEF VAR cLabel    AS CHAR NO-UNDO.
DEF VAR li_ok     AS INT  NO-UNDO. 
DEF VAR ll_ok     AS LOG  NO-UNDO. 
DEF VAR iColumn   AS INT  NO-UNDO. 
DEF VAR iNbrRows  AS INT  NO-UNDO. 
DEF VAR cValue    AS CHAR NO-UNDO.
DEF VAR iLines AS INT NO-UNDO.
DEF VAR iLno   AS INT NO-UNDO.
DEF VAR cPart  AS CHAR NO-UNDO.


DEF STREAM HTMLStream. 
LC_Work = {&BROWSE-NAME}:PRIVATE-DATA.
IF LC_Work <> "" THEN DO:
   ASSIGN cColumns  = ENTRY(1,LC_Work,"|")
          iMaxRows  = INTEGER(ENTRY(2,LC_Work,"|"))
          lCurrent  = (ENTRY(3,LC_Work,"|") = "yes")
          cBrwTitle = ENTRY(4,LC_Work,"|")
          cLabels   = ENTRY(5,LC_Work,"|").
END.
ELSE DO:
   ASSIGN cColumns  = ""
          iMaxRows  = 0
          lCurrent  = no
          cBrwTitle = "".
END.
cBrwTitle = (IF cBrwTitle = "" THEN "Browse Contents" ELSE cBrwTitle).

IF iMaxRows > 10000 THEN DO:
   MESSAGE "You're exceeding the Maximum #Records!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "NBR-ROWS".
END.
ASSIGN cFileName = cHTMLFile
       iNbrRows  = 0
       iMaxRows  = (IF iMaxRows = 0 THEN 1000 ELSE iMaxRows).
IF INDEX (cFileName,".html") = 0 THEN 
   cFileName = cFileName + ".html". 
RUN CreateHTM (cFileName, OUTPUT li_ok). 
RETURN RETURN-VALUE.



PROCEDURE CreateHTM :
DEF INPUT  PARAMETER ic_file  AS CHAR   NO-UNDO. 
DEF OUTPUT PARAMETER oi_max   AS INT    NO-UNDO. 
  
DEF VAR                 lh_browse       AS HANDLE                   NO-UNDO. 
DEF VAR                 lh_widg         AS HANDLE                   NO-UNDO. 
DEF VAR                 lc_file         AS CHAR                     NO-UNDO. 
DEF VAR                 cLine        AS CHAR FORMAT  "x(256)"    NO-UNDO. 
DEF VAR                 lc_nom_soc      AS CHAR                     NO-UNDO. 
DEF VAR                 lc_nom_unit     AS CHAR                     NO-UNDO. 
DEF VAR                 lc_nom_gest     AS CHAR                     NO-UNDO. 
DEF VAR                 lc_nom_per      AS CHAR                     NO-UNDO. 
DEF VAR                 li_max          AS INTE                     NO-UNDO. 
DEF VAR                 li_max_col      AS INTE EXTENT 20           NO-UNDO. 
  
ASSIGN lc_file = ic_file . 
OUTPUT STREAM HTMLStream TO VALUE(lc_file) . 
cLine = '<!DOCTYPE HTML PUBLIC "-//IETF//DTD HTML//EN">'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
  PUT STREAM HTMLStream UNFORMATTED '<html>' SKIP. 
  PUT STREAM HTMLStream UNFORMATTED '<head>' SKIP. 
cLine = '<meta http-equiv="Content-Type" content="text/html; charset=iso-8859-1">'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
cLine = '<meta name="GENERATOR" content="IMS.2 (c) Data Quest sal.">'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
cLine = '<title>' +  CAPS(GC_CoName) + '</title>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
cLine = '<body BGCOLOR={&LORANGE-COLOR}>'. 
cLine = '<body BGCOLOR={&WHITE-COLOR}>'. 
cLine = '<body BGCOLOR={&LGRAY-COLOR}>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
cLine =  '<p><font color={&RED-COLOR} face="Arial"><strong>' + CAPS(GC_CoName) + '</strong></font></p>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
/*** Comany.gif ***
cLine =  '<p><img SRC="f:\ims28\gui\sna.gif" WIDTH="136" HEIGHT="117" X-SAS-UseImageWidth X-SAS-UseImageHeight ALIGN="bottom"></p>'.
    PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
    ***/
/* PUT STREAM HTMLStream UNFORMATTED '<hr WIDTH="100%"></h1></center>' SKIP. */
PUT STREAM HTMLStream UNFORMATTED '<HR align=left SIZE=2 width="50%">' SKIP.

/*** Title ***/
  IF cTitle <> "" THEN DO:
     iLines = NUM-ENTRIES(cTitle,chr(10)).
     IF iLines = 1 THEN DO:
        cLine =  '<p><font color={&MAGENTA-COLOR} face="Arial"><strong>' + cTitle  + '</strong></font></p>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
     END.
     ELSE DO:
        RUN HTMOpenText ("Arial",3, {&MAGENTA-COLOR}).
        PUT STREAM HTMLStream UNFORMATTED 
            cTitle
            SKIP.
        RUN HTMCloseText.
     END.
  END.
/*** START BORDER TABLE ***/
cLine = '<TABLE border=1 borderColor=#c0c0f0 borderColorDark=#7070f0 borderColorLight=#c0c0f0 cellPadding=5 cellSpacing=0> <tr>' . 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
/*** Request ***/
   IF cRequest <> "" THEN DO:
      cLine = '<td><font color={&DRED-COLOR} size="1" face="Arial"><strong>' + ENTRY(1,cRequest,"|") + '</strong></font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
      cLine = '<td><font color={&DBLUE-COLOR} size="1" face="Arial">' + ENTRY(2,cRequest,"|") + '</font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
   END.
   ELSE DO:
      cLine = '<td><font color={&DRED-COLOR} size="1" face="Arial"><strong>Request</strong></font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
      cLine = '<td><font color={&DBLUE-COLOR} size="1" face="Arial">Not Applicable</font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
   END.
/*** Date ***/
cLine = '<td><font color={&DRED-COLOR} size="1" face="Arial"><strong>Date</strong></font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
cLine = '<td><font color={&DBLUE-COLOR} size="1" face="Arial">' + STRING(TODAY,"99/99/9999") + '</font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
cLine = '</tr> <tr>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
/*** Requestor ***/
   IF cRequestor <> "" THEN DO:
      cLine = '<td><font color={&DRED-COLOR} size="1" face="Arial"><strong>' + ENTRY(1,cRequestor,"|") + '</strong></font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
      cLine = '<td><font color={&DBLUE-COLOR} size="1" face="Arial">' + ENTRY(2,cRequestor,"|") + '</font></td>'. 
      PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
   END.
   ELSE DO:
      cLine = '<td><font color={&DRED-COLOR} size="1" face="Arial"><strong>Requestor</strong></font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
      cLine = '<td><font color={&DBLUE-COLOR} size="1" face="Arial">Not Applicable</font></td>'. 
      PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
   END.
/*** Time ***/
cLine = '<td><font color={&DRED-COLOR} size="1" face="Arial"><strong>Time</strong></font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
cLine = '<td><font color={&DBLUE-COLOR} size="1" face="Arial">' + STRING(TIME,"HH:MM") + '</font></td>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
cLine = '</tr> <tr>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
/*** Source ***/
   IF cSource <> "" AND
      NUM-ENTRIES(cSource,"|") = 2 THEN DO:
      cLine = '<td><font color={&DRED-COLOR} size="1" face="Arial"><strong>' + ENTRY(1,cSource,"|") + '</strong></font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
      cLine = '<td><font color={&DBLUE-COLOR} size="1" face="Arial">' + ENTRY(2,cSource,"|") + '</font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
   END.
/*** Cleared by ***/
   IF cClearedBy <> "" AND
      NUM-ENTRIES(cClearedBy,"|") = 2 THEN DO:
      cLine = '<td><font color={&DRED-COLOR} size="1" face="Arial"><strong>' + ENTRY(1,cClearedby,"|") + '</strong></font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
      cLine = '<td><font color={&DBLUE-COLOR} size="1" face="Arial">' + ENTRY(2,cClearedby,"|") + '</font></td>'. 
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
   END.
cLine = '</table frame="BOX" rules="ALL">'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 

/*** Browse Title ***/
  IF cBrwTitle <> "" THEN DO:
     iLines = NUM-ENTRIES(cBrwTitle,chr(10)).
     IF iLines = 1 THEN DO:
        cLine =  '<p><li><font color={&LGREEN-COLOR} face="Arial"><strong>' + cBrwTitle + '</strong></font></p>'.
        PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
     END.
     ELSE DO:
        RUN HTMOpenText ("Arial",2, {&DBLUE-COLOR}).
        PUT STREAM HTMLStream UNFORMATTED 
            cBrwTitle
            SKIP.
        RUN HTMCloseText.
     END.
  END.

/*** START BROWSE PROCESSING ***/
  ASSIGN ll_ok = (IF lCurrent THEN {&BROWSE-NAME}:SELECT-FOCUSED-ROW()
                              ELSE {&BROWSE-NAME}:SELECT-ROW(1))
         cLine  = ""
         lh_browse = {&BROWSE-NAME}. 
  IF NOT ll_ok THEN RETURN "NO-DATA".
     /* MESSAGE "Browse Handle:" lh_Browse. */
  IF NOT VALID-HANDLE( lh_browse ) THEN RETURN "NO-BROWSE". 
     /* MESSAGE "Browse Handle:" lh_Browse "IS VALID". */
  lh_widg = lh_browse:FIRST-COLUMN. 
  /* MESSAGE "Browse Handle:FIRST-COLUMN IS VALID". */
  IF NOT VALID-HANDLE( lh_widg )   THEN RETURN "NO-COLUMNS". 

     /* DO WHILE ll_ok: */
        ASSIGN lh_widg  = lh_browse :FIRST-COLUMN
               cLine = ""
               li_ok    = 1
               iColumn  = 1.
        DO WHILE VALID-HANDLE( lh_widg ):
           IF cColumns <> "" AND
              LOOKUP(TRIM(STRING(iColumn)), cColumns) = 0 THEN DO:
              ASSIGN lh_widg = lh_widg :NEXT-COLUMN
                     iColumn = iColumn + 1.
              NEXT.
           END.
           /*IF li_max_col[li_ok] <  LENGTH(lh_widg:SCREEN-VALUE) THEN 
              ASSIGN li_max_col[li_ok] = LENGTH(lh_widg:SCREEN-VALUE). */
           IF li_max_col[li_ok] <  lh_widg:WIDTH-CHARS THEN 
              li_max_col[li_ok] = lh_widg:WIDTH-CHARS.
           ASSIGN lh_widg = lh_widg :NEXT-COLUMN
                  li_ok   = li_ok + 1
                  iColumn = iColumn + 1.
           IF li_ok > 20 THEN LEAVE. 
        END. /*do column*/ 
        /* ll_ok    = {&BROWSE-NAME}:SELECT-NEXT-ROW(). */
        PROCESS EVENTS.
     /* END. */

     ASSIGN lh_widg  = lh_browse:FIRST-COLUMN
            ll_ok    = (IF lCurrent THEN {&BROWSE-NAME}:SELECT-FOCUSED-ROW()
                                    ELSE {&BROWSE-NAME}:SELECT-ROW(1))
            cLine = ""
            li_ok    = 1
            iColumn  = 1. 
     PUT STREAM HTMLStream UNFORMATTED '<BLOCKQUOTE>' SKIP.
     cLine = '<table border=1 cellPadding=5 cellSpacing=0 rules="All"> <tr>' . 
       PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 

     REPEAT : 
       IF NOT VALID-HANDLE( lh_widg ) THEN LEAVE. 
       IF cColumns <> "" AND
          LOOKUP(TRIM(STRING(iColumn)), cColumns) = 0 THEN DO:
          ASSIGN lh_widg = lh_widg :NEXT-COLUMN
                 iColumn = iColumn + 1.
          NEXT.
       END.
       cLabel = ENTRY(iColumn,cLabels).
       /* IF lh_widg:LABEL <> ? THEN DO: */
       IF cLabel <> ? THEN DO:
          cLine = '<td><font  size="1" face="Arial"><strong>' + 
                     cLabel  + FILL( " " , li_max_col[li_ok] - LENGTH(cLabel)) +
                     '</strong></font></td>'. 
            PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
          lh_widg  = lh_widg :NEXT-COLUMN. 
       END. 
       ASSIGN li_ok = li_ok + 1
              iColumn = iColumn + 1.
       IF li_ok > 20 THEN LEAVE. 
     END. /*do column*/ 

     DO li_ok = 1 TO 20: 
        li_max = li_max + li_max_col[li_ok] + 1 . 
     END. 
     oi_max = li_max. 
     cLine = '</tr>' . 
       PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
     DO WHILE ll_ok AND 
              (iNbrRows < iMaxRows):
        ASSIGN lh_widg  = lh_browse :FIRST-COLUMN
               cLine = ""
               li_ok    = 1
               iColumn  = 1.
        cLine = '<tr>' . 
          PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
        DO WHILE VALID-HANDLE( lh_widg ):
           IF cColumns <> "" AND
              LOOKUP(TRIM(STRING(iColumn)), cColumns) = 0 THEN DO:
              ASSIGN lh_widg = lh_widg :NEXT-COLUMN
                     iColumn = iColumn + 1.
              NEXT.
           END.
           IF lh_widg:DATA-TYPE BEGINS "INT" OR 
              lh_widg:DATA-TYPE BEGINS "DEC" THEN DO: 
              cValue = (IF lh_widg:SCREEN-VALUE = "" THEN "_" ELSE lh_widg:SCREEN-VALUE).
              cLine = '<td align="Right"> <font color="#000000" size="1" face="Arial"> ' + 
                         FILL( " " , li_max_col[li_ok] - LENGTH(cValue)) +
                         cValue  + '</font> </td>'. 
                PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
           END. 
           ELSE DO:
              cValue = (IF lh_widg:SCREEN-VALUE = "" THEN "_" ELSE lh_widg:SCREEN-VALUE).
              cLine = '<td><font color="#000000" size="1" face="Arial"> ' + 
                         cValue + FILL( " " , li_max_col[li_ok] - LENGTH(cValue)) + 
                         '</font></td>'.
                PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
           END. 
           ASSIGN lh_widg  = lh_widg :NEXT-COLUMN
                  li_ok    = li_ok + 1
                  iColumn  = iColumn + 1.
           IF li_ok > 20 THEN LEAVE. 
        END. /*do column*/ 
        cLine = '</tr>' . 
          PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
        ASSIGN iNbrRows = iNbrRows + 1
               ll_ok = {&BROWSE-NAME}:SELECT-NEXT-ROW(). 
        PROCESS EVENTS. 
     END. 
     
     PUT STREAM HTMLStream UNFORMATTED '</table></BLOCKQUOTE>' SKIP. 
     PUT STREAM HTMLStream UNFORMATTED '</body>' SKIP. 
     PUT STREAM HTMLStream UNFORMATTED '</html>' SKIP. 
   IF iNbrRows = iMaxRows THEN DO:
      RUN HTMOpenText ("Arial",1, {&DRED-COLOR}).
      PUT STREAM HTMLStream UNFORMATTED 
          "      Note: Only " + TRIM(STRING(iMaxRows,">>>,>>>,>>9")) + " Records were listed."
          SKIP.
      RUN HTMCloseText.
   END.
   IF lCopyright THEN DO:
     RUN HTMCopyright.
   END.
     
/*** Just Text ***/
   IF cNotes <> "" THEN DO:
      RUN HTMOpenText ("Arial",1, {&DRED-COLOR}).
      PUT STREAM HTMLStream UNFORMATTED 
          cNotes 
          SKIP.
      RUN HTMCloseText.
   END.
   IF lDisclaimer THEN DO:
      RUN HTMDisclaimer.
   END.
   IF lMailDQ THEN DO:
      RUN HTMeMailDataQuest.
   END.

OUTPUT STREAM HTMLStream CLOSE . 
RETURN "". 
END PROCEDURE. 

{util\HTMLib.i}
