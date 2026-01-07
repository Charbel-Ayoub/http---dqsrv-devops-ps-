
/*  File: incl\PrintEditor.i
 Purpose: Print the Contents of any EDITOR Widget
 Parameters : {1} Editor Widget
*/
DEF VAR cFileName AS CHAR NO-UNDO.

DO:
  ASSIGN cFileName = GC_Dir + "TextFile.prn".
   {1}:SAVE-FILE(cFileName).
   RUN util\ViewFilD.w (cFileName).
END.

/* eof incl\PrintEditor.i */
