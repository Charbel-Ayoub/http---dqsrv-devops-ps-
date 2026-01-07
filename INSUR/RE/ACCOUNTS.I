 DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
 DEF VAR LC_TREATY AS CHAR NO-UNDO.
 DEF VAR LC_TTY    AS CHAR NO-UNDO.
 
 DO WITH FRAME MAIN-FRAME:  
  ASSIGN LC_Treaty    = SEL_Treaties:SCREEN-VALUE
         FRAME MAIN-UPDATE-FRAME:Visible = no
         FRAME CHILD-UPDATE-FRAME:Visible = no
         FRAME ORDER-FRAME:Visible = no
         FRAME MAIN-FRAME:Sensitive = no
         FRAME MAIN-FRAME:Visible = no
         GH_MENU-ITEM = ?
         GI_RUNNING   = GI_RUNNING + 1.

  CASE LC_Treaty:
       WHEN "Quota Share" THEN LC_TTY = "QS".
       WHEN "Surplus 1"   THEN LC_TTY = "S1".
       WHEN "Surplus 2"   THEN LC_TTY = "S2".
       WHEN "Surplus 3"   THEN LC_TTY = "S3".
       WHEN "Facob 1"     THEN LC_TTY = "F1".
       WHEN "Facob 2"     THEN LC_TTY = "F2".
       WHEN "Facob 3"     THEN LC_TTY = "F3".
  END CASE.

  RUN insur\re\treaty.w (MAIN-REC, LC_TTY).
 END.
   
