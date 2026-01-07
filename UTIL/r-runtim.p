/* Print RUNTIME Table on doc\RUNTIME.LST */

OUTPUT TO "doc\runtime.lst" PAGED PAGE-SIZE 80.
/* OUTPUT TO PRINTER PAGED. */
DEF VAR LC_LINE1 AS CHAR FORMAT "X(70)" NO-UNDO.
DEF VAR LC_LINE2 AS CHAR FORMAT "X(70)" NO-UNDO.
DEF VAR LI_BLANK AS INT NO-UNDO.
DEF VAR LC_MSG   AS CHAR NO-UNDO.

FOR EACH RUNTIME NO-LOCK:
   ASSIGN LC_MSG = REPLACE(RUNTIME.Eng_Msg, chr(13), " ")
          LC_MSG = REPLACE(LC_MSG, chr(10), "").
   IF LENGTH(LC_MSG) > 65 THEN DO:
      Assign LC_LINE1 = substr(LC_MSG, 1, 65)
             LI_BLANK = R-INDEX(LC_LINE1, " ")
             LC_LINE1 = substr(LC_MSG, 1, LI_BLANK) 
             LC_LINE2 = substr(LC_MSG,LI_BLANK + 1).
   END.
   ELSE
      Assign LC_LINE1 = LC_MSG
             LC_LINE2 = "".
   
   display RUNTIME.Msg_Code  FORMAT "XX-XXXX"
           LC_LINE1 COLUMN-LABEL "English Message"
      with frame xxx down width 80 stream-io.
   PAUSE 0.
   IF LC_LINE2 <> "" THEN DO:
      LC_LINE1 = LC_LINE2.
      DOWN 1 WITH FRAME xxx.
      DISPLAY LC_LINE1
         with frame xxx down width 80 stream-io.
   END.
   PAUSE 0.
END.
OUTPUT CLOSE.