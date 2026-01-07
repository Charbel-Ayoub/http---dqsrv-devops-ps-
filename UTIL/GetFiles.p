/*     File: util\GetFiles.p
    Purpose: GET Multiple Files 
 Parameters: INPUT  pTitle  Dialog Box title
             INPUT  pFilter as  "All Files (*.*)|*.*"
             OUTPUT pFiles  as  Path in ENTRY(1,pFiles) followed by Files List
                                if NUM-ENTRIES(pFiles) = 1 the File Pathname is 
                                returned */

DEF INPUT  PARAMETER pHeader  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER pFilter  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER pFiles   AS CHAR NO-UNDO.

&SCOPED-DEFINE OFN_OVERWRITEPROMPT  2
&SCOPED-DEFINE OFN_HIDEREADONLY     4
&SCOPED-DEFINE OFN_NOCHANGEDIR      8
&SCOPED-DEFINE OFN_ALLOWMULTISELECT 512
&SCOPED-DEFINE OFN_PATHMUSTEXIST    2048
&SCOPED-DEFINE OFN_FILEMUSTEXIST    4096
&SCOPED-DEFINE OFN_NOREADONLYRETURN 32768
&SCOPED-DEFINE OFN_EXPLORER         524288

DEF VAR cFiles  AS CHAR NO-UNDO.
DEF VAR cFilter AS CHAR NO-UNDO.
DEF VAR cHeader AS CHAR NO-UNDO.
DEF VAR i       AS INT  NO-UNDO.
DEF VAR OK      AS LOG  NO-UNDO.

cFilter = (IF pFilter = "" THEN "All Files (*.*)|*.*" ELSE pFilter).
cHeader = (IF pHeader = "" THEN "Select files" ELSE pHeader).
RUN SystemDialogGetFile ({&OFN_ALLOWMULTISELECT} + {&OFN_FILEMUSTEXIST},
                         cFilter,
                         cHeader,
                         output cFiles,
                         output ok).
IF NOT OK THEN RETURN "ERROR".
IF NUM-ENTRIES(cFiles," ") > 0 THEN
   ASSIGN cFiles = REPLACE(cFiles, " ", ",")
          pFiles = ENTRY(1,cFiles).
   DO i = 2 to NUM-ENTRIES(cFiles):
      IF ENTRY(i,cFiles) <> "" THEN
         pFiles = pFiles + "," + TRIM(ENTRY(i,cFiles)).
   END.
RETURN "".

PROCEDURE GetOpenFileNameA EXTERNAL "comdlg32.dll" :
  DEFINE INPUT  PARAMETER pStruct AS LONG.
  DEFINE RETURN PARAMETER pReturn AS LONG.
END PROCEDURE.


PROCEDURE SystemDialogGetFile :
/*------------------------------------------------------------------------------
  Purpose:     To replace the SYSTEM-DIALOG-GET-FILE common dialog.
------------------------------------------------------------------------------*/

  DEFINE INPUT  PARAMETER Flags       AS INTEGER   NO-UNDO.
  DEFINE INPUT  PARAMETER Filter      AS CHARACTER NO-UNDO.
  DEFINE INPUT  PARAMETER DialogTitle AS CHARACTER NO-UNDO.
  DEFINE OUTPUT PARAMETER FileNames   AS CHARACTER NO-UNDO.
  DEFINE OUTPUT PARAMETER OK          AS INTEGER   NO-UNDO.

  DEFINE VARIABLE lpOfn       AS MEMPTR  NO-UNDO.
  DEFINE VARIABLE lpstrFilter AS MEMPTR  NO-UNDO.
  DEFINE VARIABLE lpstrTitle  AS MEMPTR  NO-UNDO.
  DEFINE VARIABLE lpstrFile   AS MEMPTR  NO-UNDO.
  DEFINE VARIABLE numfilters  AS INTEGER NO-UNDO.
  DEFINE VARIABLE offset      AS INTEGER NO-UNDO.
 
  numfilters = 0.
  offset     = 1.
  offset = offset + LENGTH(TRIM(Filter)) + 2.
  SET-SIZE(lpstrFilter) = offset.
  offset     = 1.
  numfilters = numfilters + 1.
  PUT-STRING(lpstrFilter, offset) = TRIM(ENTRY(1, Filter, "|")).
  offset = offset + LENGTH(TRIM(ENTRY(1, Filter, "|"))) + 1.
  PUT-STRING(lpstrFilter, offset) = TRIM(ENTRY(2, Filter, "|")).
  offset = offset + LENGTH(TRIM(ENTRY(2, Filter, "|"))) + 1.
  PUT-STRING(lpstrFilter, offset) = "".

  SET-SIZE(lpstrFile)   = 1024. /* room for a couple of files...     */
  PUT-BYTE(lpstrFile,1) = 0.    /* don't initialize dialog to a file */

  SET-SIZE(lpstrTitle) = LENGTH(DialogTitle) + 1.
  PUT-STRING(lpstrTitle,1) = DialogTitle.
  SET-SIZE(lpOfn) = 76.

/* size */              PUT-LONG (lpOfn, 1) = GET-SIZE(lpOfn).
/* hwndOwner */         PUT-LONG (lpOfn, 5) = 0.
/* hInstance */         PUT-LONG (lpOfn, 9) = 0.
/* lpstrFilter */       PUT-LONG (lpOfn,13) = GET-POINTER-VALUE(lpstrFilter).
/* lpstrCustomFilter */ PUT-LONG (lpOfn,17) = 0.
/* nMaxCustFilter */    PUT-LONG (lpOfn,21) = 0.
/* nFilterIndex */      PUT-LONG (lpOfn,25) = 0.
/* lpstrFile */         PUT-LONG (lpOfn,29) = GET-POINTER-VALUE(lpstrFile).
/* nMaxFile */          PUT-LONG (lpOfn,33) = GET-SIZE(lpstrFile).
/* lpstrFileTitle */    PUT-LONG (lpOfn,37) = 0.
/* nMaxFileTitle */     PUT-LONG (lpOfn,41) = 0.
/* lpstrInitialDir */   PUT-LONG (lpOfn,45) = 0.
/* lpstrTitle */        PUT-LONG (lpOfn,49) = GET-POINTER-VALUE(lpstrTitle).
/* flags */             PUT-LONG (lpOfn,53) = Flags.
/*
/* nFileOffset */       PUT-SHORT(lpOfn,57)
/* nFileExtension */    PUT-SHORT(lpOfn,59)
/* lpstrDefExt */       PUT-LONG (lpOfn,61)
/* lCustData */         PUT-LONG (lpOfn,65)
*/

/* lpfnHook */          PUT-LONG (lpOfn,69) = 0.
/* lpTemplateName */    PUT-LONG (lpOfn,73) = 0.

  RUN GetOpenFileNameA (GET-POINTER-VALUE(lpOfn), OUTPUT Ok).
  SET-SIZE(lpstrFilter) = 0.
  SET-SIZE(lpOfn)       = 0.
  SET-SIZE(lpstrTitle)  = 0.

  IF Ok <> 0 THEN
  DO:
    DEFINE VARIABLE cPath AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cList AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cFile AS CHARACTER NO-UNDO.

    cPath  = GET-STRING(lpstrFile,1).
    cPath  = TRIM(cPath).
    offset = LENGTH(cPath) + 2.
    cFile  = 'x'.

    REPEAT:
      cFile = GET-STRING(lpstrFile, offset).
      IF yes or cFile = "" THEN LEAVE.
      ASSIGN cList  = cList + ',' + cPath +  '\' + cFile
             offset = offset + LENGTH(cFile) + 1.
    END.
    ASSIGN cList     = TRIM(cList, ",")
           FileNames = IF cList <> "" THEN cList ELSE cPath.
  END.
  FileNames = CAPS(FileNames).
  SET-SIZE(lpstrFile) = 0.

END PROCEDURE.
