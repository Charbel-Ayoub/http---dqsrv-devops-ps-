/*   File: util\PrnToHtm.p
  Purpose: Convert a *.PRN file to *.HTM format.
*/
DEF INPUT PARAMETER cInpFile   AS CHAR   NO-UNDO.
DEF INPUT PARAMETER cHtmFile   AS CHAR   NO-UNDO.

{incl\sysvar.i}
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

DEF VAR cLine    AS CHAR   NO-UNDO.
DEF VAR cTitle   AS CHAR   NO-UNDO.

DEF STREAM HTMLStream.

OUTPUT STREAM HTMLStream TO VALUE(cHTMFile).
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
cLine = '<body BGCOLOR={&LGRAY-COLOR}>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
cLine =  '<p><font color={&RED-COLOR} face="Arial"><strong>' + CAPS(GC_CoName) + '</strong></font></p>'. 
  PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
/*** Comany.gif ***
cLine =  '<p><img SRC="f:\ims28\gui\sna.gif" WIDTH="136" HEIGHT="117" X-SAS-UseImageWidth X-SAS-UseImageHeight ALIGN="bottom"></p>'.
    PUT STREAM HTMLStream UNFORMATTED cLine SKIP. 
    ***/
PUT STREAM HTMLStream UNFORMATTED '<hr>' SKIP.
/*** Title ***/
  IF cTitle <> "" THEN DO:
     cLine =  '<p><font color={&MAGENTA-COLOR} face="Arial"><strong>' + cTitle  + '</strong></font></p>'. 
       PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
  END.
RUN HTMOpenText ("",0, {&LBLUE-COLOR}).
/* OUTPUT STREAM HTMLStream CLOSE.
   OS-APPEND VALUE(cInpFile) VALUE(cHTMFile). */
RUN AppendFile.

/* OUTPUT STREAM HTMLStream TO VALUE(cHTMFile) APPEND. */

RUN HTMCloseText.   
RUN HTMCoCopyright.
RUN HTMeMailDataQuest.

PUT STREAM HTMLStream UNFORMATTED '</body>' SKIP.
PUT STREAM HTMLStream UNFORMATTED '</html>' SKIP.
OUTPUT STREAM HTMLStream CLOSE.

PROCEDURE AppendFile:
DEF VAR LL_Work         AS LOG  NO-UNDO.

INPUT FROM VALUE(cInpFile) BINARY NO-ECHO NO-CONVERT.
ASSIGN LL_WORK = SESSION:SET-WAIT-STATE("GENERAL").
READ-LOOP:
REPEAT:
   IMPORT UNFORMATTED cLine NO-ERROR.
   IF cLine = "" THEN DO:
      PUT STREAM HTMLStream UNFORMATTED '<br>' SKIP.
      NEXT.
   END.
   IF INDEX(cLine, chr(12)) > 0 THEN DO:
      PUT STREAM HTMLStream UNFORMATTED '<hr>' SKIP.
      cLine = REPLACE(cLine, chr(12), "").
   END.
   cLine = REPLACE(cLine, "&", "&amp;").
   cLine = REPLACE(cLine, "<", "&lt;").
   cLine = REPLACE(cLine, ">", "&gt;").
   cLine = REPLACE(cLine, '"', "&quot;").
   PUT STREAM HTMLStream UNFORMATTED cLine SKIP.
END.
ASSIGN LL_WORK = SESSION:SET-WAIT-STATE("").
RETURN "".
END PROCEDURE.

{util\HTMLib.i}
