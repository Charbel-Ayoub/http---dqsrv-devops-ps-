&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: 
  Description: 
       Author: 
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&SCOPED-DEFINE DOCUMENTS-DIR        "_DOCUMENTS-DIR"

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF
{incl\ExcelDef.i}

/* Local Variable Definitions ---                                       */
DEF VAR LL-RecFound         AS LOG   NO-UNDO.
DEF VAR cFileName           AS CHAR  NO-UNDO.
DEF VAR iXNRec              AS INT   NO-UNDO.
DEF VAR LC_Work             AS CHAR  NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR LC_FileLoc          AS CHAR  NO-UNDO.
DEF VAR LC_FileAdd          AS CHAR  NO-UNDO.
DEF VAR iRecID AS RECID NO-UNDO.
DEF VAR ixPIN AS INT NO-UNDO.

DEF VAR iUpToPIN AS INT NO-UNDO.

DEFINE STREAM X-STREAM.
DEFINE TEMP-TABLE T-PERSONS LIKE PERSONS.
DEFINE TEMP-TABLE T-ADDRESS LIKE ADDRESS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-PERSONS.PIN T-PERSONS.Gender T-PERSONS.Per_Title IF INDEX("MF", T-PERSONS.Gender) = 0 THEN (T-PERSONS.FirstName) ELSE (T-PERSONS.FirstName + " " + MAXIMUM("", T-PERSONS.Father + " ") + T-PERSONS.Family) T-PERSONS.DOB_Day T-PERSONS.DOB_Month T-PERSONS.DOB_Year   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-PERSONS WHERE T-PERSONS.PIN > 0 NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-PERSONS WHERE T-PERSONS.PIN > 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-PERSONS


/* Definitions for DIALOG-BOX Main-Dlg                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW Btn_ListNUCIF B_Done 
&Scoped-Define DISPLAYED-OBJECTS REP-MSG1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_DelNUCIF 
     LABEL "Delete/Export  Non Used CIFs" 
     SIZE 37.8 BY 1.1.

DEFINE BUTTON Btn_ListDelCIF 
     LABEL "List Deleted Non Used CIFs" 
     SIZE 37.8 BY 1.1.

DEFINE BUTTON Btn_ListNUCIF 
     LABEL "Extract Non Used Persons..." 
     SIZE 37.8 BY 1.1.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u.bmp":U
     IMAGE-DOWN FILE "icons/del_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/del_h.bmp":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Selected Record"
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 88.6 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 100.2 BY 3.38.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _FREEFORM
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-PERSONS.PIN FORMAT ">>>>>>>9":U WIDTH 10.4
      T-PERSONS.Gender COLUMN-LABEL "G" FORMAT "X(1)":U WIDTH 2.4
      T-PERSONS.Per_Title FORMAT "X(5)":U WIDTH 6
      IF INDEX("MF", T-PERSONS.Gender) = 0 THEN (T-PERSONS.FirstName) ELSE (T-PERSONS.FirstName + " " + MAXIMUM("", T-PERSONS.Father + " ") + T-PERSONS.Family) COLUMN-LABEL "Full Name" FORMAT "X(50)":U
            WIDTH 58.2
      T-PERSONS.DOB_Day COLUMN-LABEL "DD" FORMAT "99":U WIDTH 4.4
      T-PERSONS.DOB_Month COLUMN-LABEL "MM" FORMAT "99":U WIDTH 4.2
      T-PERSONS.DOB_Year FORMAT "9999":U WIDTH 5.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 100.4 BY 12.33
         FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     MAIN-BRW AT ROW 4.71 COL 2
     Btn_DelNUCIF AT ROW 1.43 COL 63.4
     Btn_ListDelCIF AT ROW 2.62 COL 32.8
     Btn_ListNUCIF AT ROW 1.43 COL 3
     REP-MSG1 AT ROW 17.1 COL 12 COLON-ALIGNED
     B_Print AT ROW 3.19 COL 89.6
     B_Done AT ROW 3.19 COL 95.8
     B_Delete AT ROW 3.19 COL 3
     RECT-2 AT ROW 1.24 COL 1.8
     SPACE(1.19) SKIP(13.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Manage Non Used CIFs".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW 1 Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_DelNUCIF IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_ListDelCIF IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       Btn_ListDelCIF:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-PERSONS WHERE T-PERSONS.PIN > 0 NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "PERSONS.PIN > 0
 AND PERSONS.Status_Code <> ""7"""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Manage Non Used CIFs */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Manage Non Used CIFs */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Manage Non Used CIFs */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_DelNUCIF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_DelNUCIF Main-Dlg
ON CHOOSE OF Btn_DelNUCIF IN FRAME Main-Dlg /* Delete/Export  Non Used CIFs */
DO:
    ASSIGN REP-MSG1 = "Deleting/Exporting Non Used CIFs...".
    DISPLAY REP-MSG1 WITH FRAME Main-Dlg.
    RUN DelExpNonUsedCIFs.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ListDelCIF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ListDelCIF Main-Dlg
ON CHOOSE OF Btn_ListDelCIF IN FRAME Main-Dlg /* List Deleted Non Used CIFs */
DO:
    ASSIGN REP-MSG1 = "Listing Deleted Non Used CIFs...".
    DISPLAY REP-MSG1 WITH FRAME Main-Dlg.
    RUN ListDelNonUsedCIFs.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ListNUCIF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ListNUCIF Main-Dlg
ON CHOOSE OF Btn_ListNUCIF IN FRAME Main-Dlg /* Extract Non Used Persons... */
DO:
  ASSIGN REP-MSG1 = "Extracting Non Used Persons...".
  DISPLAY REP-MSG1 WITH FRAME Main-Dlg.
  RUN ListNonUsedCIFs.
  IF GL_Develop THEN DO:
     Btn_DelNUCIF:SENSITIVE = YES.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete Main-Dlg
ON CHOOSE OF B_Delete IN FRAME Main-Dlg /* Delete */
DO:
   ASSIGN iRecID = 0
          ixPIN = T-PERSONS.PIN.
   DELETE T-PERSONS.
   FIND FIRST T-PERSONS WHERE T-PERSONS.PIN > ixPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-PERSONS THEN DO:
      FIND FIRST T-PERSONS WHERE T-PERSONS.PIN < ixPIN NO-LOCK NO-ERROR.
      IF AVAILABLE T-PERSONS THEN
         iRecID = RECID(T-PERSONS).
   END.
   ELSE DO:
      iRecID = RECID(T-PERSONS).
   END.
   IF iRecID > 0 THEN DO:
      OPEN QUERY MAIN-BRW FOR EACH T-PERSONS.
      REPOSITION MAIN-BRW TO RECID iRecID NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done Main-Dlg
ON CHOOSE OF B_Done IN FRAME Main-Dlg /* Done */
DO:
   IF CAN-FIND(FIRST T-PERSONS NO-LOCK) THEN DO:

       OUTPUT TO VALUE(cFileName).
       FOR EACH T-PERSONS:
           EXPORT T-PERSONS.
       END.
       OUTPUT CLOSE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print Main-Dlg
ON CHOOSE OF B_Print IN FRAME Main-Dlg /* Print */
DO:
   RUN ExportToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
  IF AVAILABLE T-PERSONS THEN DO:
     ASSIGN B_Delete:SENSITIVE = YES
            B_Print:SENSITIVE = YES.
  END.
  ELSE DO:
     ASSIGN B_Delete:SENSITIVE = NO
            B_Print:SENSITIVE = NO.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FileLoc).
   ASSIGN LC_FileLoc = LC_FileLoc + "\Doubles\".
   RUN enable_UI.
   WAIT-FOR CHOOSE OF B_Done IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF
{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel Main-Dlg 
PROCEDURE CallExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN cOrgXLS         = GetProgram ("UTIL\Excel\NonUsedCIF.xls", GL_Develop)
       cXLSFile        = GC_Dir + "NonUsedCIF.xls"
       cXLSCaption     = "Non Used CIFs : " + STRING(TODAY, "99/99/9999")
       iXLSSetupSheet  = 3
       iHideSheetsFrom = 2
       lXLSDelFiles    = NO.

RUN CreateExcel.
ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-Dlg:PARENT.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteTempTable Main-Dlg 
PROCEDURE DeleteTempTable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-PERSONS:
    DELETE T-PERSONS.
END.
FOR EACH T-ADDRESS:
    DELETE T-ADDRESS.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelExpNonUsedCIFs Main-Dlg 
PROCEDURE DelExpNonUsedCIFs :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE BUFFER BUF-RELATIONS FOR RELATIONS.


cFileName = LC_FileLoc + "NonUsed-PERSONS-" + 
            REPLACE(STRING(TODAY,"9999/99/99"), "/", "") + ".txt".

SESSION:SET-WAIT-STATE ("GENERAL").
OUTPUT TO VALUE(cFileName).
FOR EACH T-PERSONS NO-LOCK,
    EACH PERSONS WHERE PERSONS.PIN = T-PERSONS.PIN EXCLUSIVE-LOCK:
    EXPORT PERSONS.
    /* Delete Address , More Info & Relations*/
    FOR EACH ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN EXCLUSIVE-LOCK:
        CREATE T-ADDRESS.
        BUFFER-COPY ADDRESS TO T-ADDRESS.
        DELETE ADDRESS.
    END.
    FOR EACH PERFORID WHERE PERFORID.PIN = PERSONS.PIN EXCLUSIVE-LOCK:
        DELETE PERFORID.
    END.
    FOR EACH PERDATA WHERE PERDATA.PIN = PERSONS.PIN EXCLUSIVE-LOCK:
        DELETE PERDATA.
    END.
    FOR EACH RELATIONS WHERE RELATIONS.PIN = PERSONS.PIN:
      FIND BUF-RELATIONS WHERE BUF-RELATIONS.PIN      = RELATIONS.TO_PIN
                           AND BUF-RELATIONS.TO_PIN   = RELATIONS.PIN EXCLUSIVE-LOCK NO-ERROR.
      IF AVAILABLE BUF-RELATIONS THEN
          DELETE BUF-RELATIONS.
      DELETE RELATIONS.
    END.
    DELETE PERSONS.
END.
OUTPUT CLOSE.
cFileName = LC_FileLoc + "NonUsed-ADDRESS-" + 
            REPLACE(STRING(TODAY,"9999/99/99"), "/", "") + ".txt".
OUTPUT TO VALUE(cFileName).
FOR EACH T-ADDRESS NO-LOCK:
    EXPORT T-ADDRESS.
END.
OUTPUT CLOSE.

SESSION:SET-WAIT-STATE ("").

REP-MSG1 = "Done.".

DISPLAY REP-MSG1 WITH FRAME Main-Dlg.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  DISPLAY REP-MSG1 
      WITH FRAME Main-Dlg.
  ENABLE MAIN-BRW Btn_ListNUCIF B_Done 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel Main-Dlg 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Entity AS CHAR NO-UNDO.
DEF VAR LC_DOB    AS CHAR NO-UNDO.
ASSIGN cFileName   = GC_Dir + CAPS(GC_CoDir) + "-NonUsedCIF.txt".
OUTPUT TO VALUE(cFileName).
FOR EACH T-PERSONS WHERE T-PERSONS.PIN > 0 NO-LOCK:
    EXPORT T-PERSONS.
END.
OUTPUT CLOSE.
ASSIGN cFileName   = GC_Dir + "NonUsedCIF.txt"
       cSheetsList = cFileName
       iXNRec      = 0.
OUTPUT STREAM X-STREAM TO VALUE(cFileName).

FOR EACH T-PERSONS WHERE T-PERSONS.PIN > iUpToPIN NO-LOCK:
    IF T-PERSONS.PIN = 0 THEN NEXT.
    ASSIGN LC_Entity = ""
           LC_DOB = (IF T-PERSONS.DOB_Day > 0 THEN STRING(T-PERSONS.DOB_Day, "99") + "/" ELSE "") +
                    (IF T-PERSONS.DOB_Month > 0 THEN STRING(T-PERSONS.DOB_Month, "99") + "/" ELSE "") +
                    (IF T-PERSONS.DOB_Year > 0 THEN STRING(T-PERSONS.DOB_Year, "9999") ELSE "").

    FIND CODES WHERE CODES.Tbl_Name = "Entity Type"
                 AND CODES.CODE     = T-PERSONS.Gender NO-LOCK NO-ERROR.
    IF AVAIL CODES THEN
        LC_Entity = CODES.Eng_Full.

    EXPORT STREAM X-STREAM DELIMITER ","
        T-PERSONS.PIN
        T-PERSONS.Gender
        T-PERSONS.Per_Title
        T-PERSONS.FirstName
        T-PERSONS.Father
        T-PERSONS.Family
        T-PERSONS.Maiden
        LC_Entity
        LC_DOB.
    ASSIGN iUpToPIN = 0
        iXnRec = iXnRec + 1.
END.

OUTPUT STREAM X-STREAM CLOSE.
cFileName = GC_Dir + "NonUsedCIFHdr.txt".
OUTPUT STREAM X-STREAM TO VALUE(cFileName).
EXPORT STREAM X-STREAM DELIMITER ","
     CAPS(GC_CoName)
     GC_UserID
     " " + STRING(TODAY,"99/99/9999")
     " " + STRING(TIME, "HH:MM")
     iXnRec.
OUTPUT STREAM X-STREAM CLOSE.
ASSIGN cSheetsList    = GC_Dir + "NonUsedCIFHdr.txt" + "," + cSheetsList
       cDestSheetCol  = ","
       cXLSNRec       = "1," + TRIM(STRING(iXnRec, ">>>>>9"))
       hXLSParentHndl = FRAME MAIN-Dlg:HANDLE.
SESSION:SET-WAIT-STATE ("").

IF iXnRec > 0 THEN DO:
    RUN CallExcel.
    REP-MSG1 = "Listing Of Non Used CIFs Is Done...".
END.
ELSE
    REP-MSG1 = "No Records Found...".

DISPLAY REP-MSG1 WITH FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ListDelNonUsedCIFs Main-Dlg 
PROCEDURE ListDelNonUsedCIFs :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
SESSION:SET-WAIT-STATE ("GENERAL").

IF SEARCH(LC_FileLoc) = ? THEN DO:
    MESSAGE "Filename:"  LC_FileLoc  "Not Found." SKIP(1)
            "   Make Sure That The File Exists In The" SKIP (1)
            "    Correct Location And Then Try Again".
END.
ELSE DO:
    RUN DeleteTempTable.
    INPUT FROM VALUE(LC_FileLoc).
    REPEAT:
        CREATE T-PERSONS.
        IMPORT T-PERSONS. 
    END.
    INPUT CLOSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ListNonUsedCIFs Main-Dlg 
PROCEDURE ListNonUsedCIFs :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iNbr AS INT NO-UNDO.
DO WITH FRAME Main-Dlg:
    SESSION:SET-WAIT-STATE ("GENERAL").
    RUN DeleteTempTable.
    ASSIGN cFileName   = LC_FileLoc + CAPS(GC_CoDir) + "-NonUsedCIF.txt"
        LL_Work = NO.
    IF SEARCH(cFileName) <> ? THEN DO:
       LL_Work = ?.
       MESSAGE "File:" cFileName "was Found!" SKIP(1)
               "Would you like to Load it?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
          TITLE "Please Confirm..."
         UPDATE LL_Work.
       IF LL_Work = ? THEN RETURN "ERROR".
    END.
    IF LL_Work THEN DO:
       INPUT FROM VALUE(cFileName).
       REPEAT:
           CREATE T-PERSONS.
           IMPORT T-PERSONS.
       END.
       INPUT CLOSE.
       FOR EACH T-PERSONS WHERE T-PERSONS.PIN = 0:
           DELETE T-PERSONS.
       END.
    END.
    ELSE DO:
        FOR EACH PERSONS WHERE PERSONS.PIN > 0 NO-LOCK:
            iNbr = iNbr + 1.
            IF PERSONS.Status_Code = "7" THEN NEXT.
            RUN util\IsPINUsed.p (PERSONS.PIN, PERSONS.Gender).
            IF RETURN-VALUE = "NO" THEN DO:
                CREATE T-PERSONS.
                BUFFER-COPY PERSONS TO T-PERSONS.
            END.
            IF (iNbr MODULO 1000) = 0 THEN DO:
               REP-MSG1:SCREEN-VALUE = "Processing PIN: " + STRING(PERSONS.PIN) +
                                       "  #Read: " + STRING(iNbr).
            END.
           /* IF iNbr > 3000 THEN LEAVE.  */
        END.
        OUTPUT TO VALUE(cFileName).
        FOR EACH T-PERSONS:
            EXPORT T-PERSONS.
        END.
        OUTPUT CLOSE.
    END.
    REP-MSG1:VISIBLE = NO.
    SESSION:SET-WAIT-STATE ("").
    OPEN QUERY MAIN-BRW FOR EACH T-PERSONS.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

