/* File: insur\prod\WordPrn.i */
   ASSIGN LC_Work        = POLCOM.Product + STRING(POLCOM.Str_No,"9999")
          LC_WordHeader  = LC_Directory + LC_Work + ".hdr"
          LC_WordHeader  = GetProgram (LC_WordHeader, GL_Develop).
   IF SEARCH(LC_WordHeader) = ? THEN DO:
      MESSAGE "File:" LC_WordHeader "Was Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   INPUT STREAM DataStream FROM VALUE(LC_WordHeader) NO-ECHO.
   IMPORT STREAM DataStream UNFORMATTED cHeaderFields.
   INPUT STREAM DataStream CLOSE.
   
   ASSIGN LC_WordHeader  = LC_Directory + LC_Work + LC_Lang + ".doc"
          cOrgDocument   = GetProgram (LC_WordHeader, GL_Develop)
          cDocument      = GC_Dir + LC_Work + ".doc"
          cDataFile      = GC_Dir + LC_Work + ".dat"
          cMailMergeFile = GC_Dir + LC_Work + "W.doc"
          cHeaderFile    = GC_Dir + LC_Work + ".hdr".
      
   OS-COPY VALUE(cOrgDocument) VALUE(cDocument).

   OUTPUT STREAM DataStream TO VALUE(cDataFile).  /* create data file */
   
   IF XLL_Proposal THEN
      ASSIGN LC_WordCaption = "Printing Offer no: " + POLCOM.Product + "/" + 
                              TRIM(STRING(POLCOM.Proposal,">>>>>>>9")).
   ELSE DO:
      IF XLL_Amendment THEN
         ASSIGN LC_WordCaption = "Printing Amendment: " + POLCOM.Product + "/" +
                                 TRIM(STRING(POLCOM.Endors_No,">>>>>>>9")) + 
                                 " Policy no: " + POLCOM.Product + "/" +
                                 TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")).
      ELSE 
         ASSIGN LC_WordCaption = "Printing Policy no: " + POLCOM.Product + "/" + 
                              TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")).
   END.
   
   /* export the data */
   PUT STREAM DataStream UNFORMATTED 
          XLC_WordPol
          LC_ProductWord SKIP.

   /* Create Trailer Record */
   ASSIGN LI_Work = NUM-ENTRIES(cHeaderFields).
   DO i = 1 TO (NUM-ENTRIES(cHeaderFields) - 1).
      LC_EmptyRecord = LC_EmptyRecord + cQ + cQma.
   END.
   LC_EmptyRecord = LC_EmptyRecord + cQ + cQ.
   PUT STREAM DataStream UNFORMATTED 
          LC_EmptyRecord SKIP.

   OUTPUT STREAM DataStream CLOSE. /* close data file */

   VIEW FRAME WORD-FRAME.
   ASSIGN  MAIN-WIN:SENSITIVE = no.

   RUN MSWord(cDocument,         /* Main Document */
              cHeaderFile,       /* File to use for Header Document */
              cHeaderFields,     /* Fields In this Header Document */
              cDataFile,         /* File that holds all the data */
              cMailMergeFile,    /* File to hold new mail merge document */
              LC_WordCaption,
              LC_PrnDest).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Error:" RETURN-VALUE "Occured while Running MS-Word!"
         VIEW-AS ALERT-BOX ERROR.
   END.

   HIDE FRAME WORD-FRAME.
   ASSIGN  MAIN-WIN:SENSITIVE = yes.

/* eof: insur\prod\WordPrn.i */
