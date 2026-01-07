
/* incl\PrintNote.i */
DEF INPUT PARAMETER hEditor AS WIDGET-HANDLE NO-UNDO.
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR lWork AS LOG  NO-UNDO.
DO:
   ASSIGN cWork = hEditor:SCREEN-VALUE
          hEditor:SCREEN-VALUE = "IMS - " + GC_CoName + "  User: " + GC_UserID + 
                                 "   Date: " + STRING(TODAY,"99/99/9999") + 
                                 " @ " + STRING(TIME, "HH:MM:SS") + chr(10) + chr(10) +
                                 "-- Contents --" + chr(10) +
                                 cWork + chr(10) +
                                 "-- End --".
          lWork = hEditor:SAVE-FILE(GC_Dir + "UserNote.prn").
   RUN util\ViewFilD.w (GC_Dir + "UserNote.prn").
   ASSIGN hEditor:SCREEN-VALUE = cWork
          cWork = "".
END.
RETURN "".
