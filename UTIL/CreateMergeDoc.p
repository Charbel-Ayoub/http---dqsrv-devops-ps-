

  /*Word variables */
DEF VAR Li_Work         AS INT  NO-UNDO.
DEF VAR LC_DataFileName AS CHAR NO-UNDO.
DEF VAR LC_DocName      AS CHAR NO-UNDO.
DEF VAR LC_Header       AS CHAR NO-UNDO.
DEF VAR Lc_WordCaption  AS CHAR NO-UNDO.
/*Header fields are taken from the .txt " .*/

  {incl\SysVar.i}
  {incl\WordDef3.i}
  {incl\WordMail2.i}


  ASSIGN LC_DataFileName = "C:\ims\Test.txt" .

  ASSIGN    cDocument      =  "c:\ims\UpdateformM.doc"
            cDataFile      =  lc_DataFileName  /*that holds the info */
            cMailMergeFile =  "c:\ims\X.DOC"
            cHeaderFile    = ""
            cHeaderFields  = "" /*can be empty */ 
            CMAILSUBJECT   = ""
            cMailDestination = 2. /*(IF send_by = "Mail" OR send_by = "Only Mail" THEN 0 else  2).*/

  RUN MSWORd(cDocument,          /* Main DOcument */
             cHeaderFile,       /* File to use foR Header DOcument */
             cHeaderFields,     /* Fields In this Header DOcument */
             cDataFile,         /* File that holds all the data */
             cMailMergeFile,    /* File to hold new mail merge Document */
             LC_WORdCaption ,
             cmailsubject,
             cMailDestination).

