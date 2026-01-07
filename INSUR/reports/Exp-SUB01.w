&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME REPORT-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-JOURNAL NO-UNDO LIKE JOURNAL
       FIELD Selected AS LOG FORMAT "X/".


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS REPORT-FRAME 
/*------------------------------------------------------------------------
         File: insur\reports\adir\Exp-SUB01.w
  Description: Subscriptions Analysis
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}
/* ***************************  Definitions  ************************** */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Done         AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR cFileName       AS CHAR NO-UNDO.
DEF VAR cFromJournal    AS CHAR NO-UNDO.
DEF VAR cToJournal      AS CHAR NO-UNDO.
DEF VAR cQueryDesc      AS CHAR NO-UNDO.
DEF VAR cQueryNotes     AS CHAR NO-UNDO.

DEF STREAM X-STREAM.

DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME REPORT-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-JOURNAL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-JOURNAL.Sub_Journal + " - " + T-JOURNAL.Descr T-JOURNAL.Selected   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-JOURNAL SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-JOURNAL SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-JOURNAL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-JOURNAL


/* Definitions for DIALOG-BOX REPORT-FRAME                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-REPORT-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW dFromDate dToDate RB_Option ~
Bn_SelectAll Bn_UnSelectAll Bn_Reverse B_Start Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS dFromDate dToDate RB_Option 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 dFromDate dToDate RB_Option 
&Scoped-define List-3 MAIN-BRW Bn_SelectAll Bn_UnSelectAll Bn_Reverse 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Reverse 
     LABEL "Reverse Selections" 
     SIZE 23.6 BY 1.14 TOOLTIP "Reverse Journals Selections".

DEFINE BUTTON Bn_SelectAll 
     LABEL "Select All" 
     SIZE 17 BY 1.14 TOOLTIP "Select All Journals".

DEFINE BUTTON Bn_UnSelectAll 
     LABEL "Un-Select All" 
     SIZE 17 BY 1.14 TOOLTIP "Un-Select All Journals".

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_Start 
     LABEL "Start" 
     SIZE 14 BY 1.14.

DEFINE VARIABLE cAgent AS CHARACTER FORMAT "XXXX":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cCode AS CHARACTER FORMAT "XX":U 
     LABEL "A/c Destination" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 50 BY .81
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dFromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Issued From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "P/Holder PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 78.4 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 61 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE RB_Option AS CHARACTER INITIAL "ALL" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Records", "ALL",
"P/Holder", "P/H",
"Insured", "INS",
"Agent", "AGT",
"Introducer", "INT",
"Agent Type", "ATY",
"Agent Area", "AAR",
"A/c Destination", "ACD"
     SIZE 19.8 BY 6.52
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 51.8 BY 1.57.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 51.8 BY 8.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-JOURNAL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW REPORT-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-JOURNAL.Sub_Journal + " - " +
        T-JOURNAL.Descr COLUMN-LABEL "Subscription Journal" FORMAT "X(47)"
      T-JOURNAL.Selected COLUMN-LABEL "Selected" FORMAT "   X/"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 61 BY 10.62
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME REPORT-FRAME
     MAIN-BRW AT ROW 1.43 COL 1.8
     dFromDate AT ROW 1.67 COL 77.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     dToDate AT ROW 1.67 COL 98.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RB_Option AT ROW 3.76 COL 65.8 NO-LABEL
     iPIN AT ROW 4.91 COL 98.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cAgent AT ROW 6.62 COL 101.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cCode AT ROW 9.33 COL 101.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Bn_SelectAll AT ROW 12.19 COL 1.8
     Bn_UnSelectAll AT ROW 12.19 COL 20.4
     Bn_Reverse AT ROW 12.19 COL 39.2
     B_Start AT ROW 12.52 COL 101.2
     Btn_Cancel AT ROW 13.81 COL 101.2
     cDesc AT ROW 10.91 COL 62.2 COLON-ALIGNED NO-LABEL
     REP-MSG1 AT ROW 13.62 COL 11.4 COLON-ALIGNED
     REP-MSG2 AT ROW 14.29 COL 11.4 COLON-ALIGNED
     RECT-150 AT ROW 1.43 COL 63.4
     RECT-151 AT ROW 3.33 COL 63.4
     " Period" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 1.1 COL 65
     " Options" VIEW-AS TEXT
          SIZE 8.8 BY .62 AT ROW 3.05 COL 65
     SPACE(41.79) SKIP(11.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Subscriptions Query...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-JOURNAL T "?" NO-UNDO ims JOURNAL
      ADDITIONAL-FIELDS:
          FIELD Selected AS LOG FORMAT "X/"
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX REPORT-FRAME
   EXP-POSITION                                                         */
/* BROWSE-TAB MAIN-BRW RECT-151 REPORT-FRAME */
ASSIGN 
       FRAME REPORT-FRAME:SCROLLABLE       = FALSE
       FRAME REPORT-FRAME:ROW              = 10
       FRAME REPORT-FRAME:COLUMN           = 35
       FRAME REPORT-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reverse IN FRAME REPORT-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Bn_SelectAll IN FRAME REPORT-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Bn_UnSelectAll IN FRAME REPORT-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN cAgent IN FRAME REPORT-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cAgent:HIDDEN IN FRAME REPORT-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cCode IN FRAME REPORT-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cCode:HIDDEN IN FRAME REPORT-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cDesc IN FRAME REPORT-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN dFromDate IN FRAME REPORT-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN dToDate IN FRAME REPORT-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN iPIN IN FRAME REPORT-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iPIN:HIDDEN IN FRAME REPORT-FRAME           = TRUE.

/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME REPORT-FRAME
   3                                                                    */
/* SETTINGS FOR RADIO-SET RB_Option IN FRAME REPORT-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-150 IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-151 IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME REPORT-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME REPORT-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME REPORT-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME REPORT-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-JOURNAL SHARE-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME REPORT-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORT-FRAME REPORT-FRAME
ON END-ERROR OF FRAME REPORT-FRAME /* Subscriptions Query... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORT-FRAME REPORT-FRAME
ON WINDOW-CLOSE OF FRAME REPORT-FRAME /* Subscriptions Query... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reverse
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reverse REPORT-FRAME
ON CHOOSE OF Bn_Reverse IN FRAME REPORT-FRAME /* Reverse Selections */
DO:
   RUN SetJournals (?).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SelectAll REPORT-FRAME
ON CHOOSE OF Bn_SelectAll IN FRAME REPORT-FRAME /* Select All */
DO:
   RUN SetJournals (yes).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_UnSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UnSelectAll REPORT-FRAME
ON CHOOSE OF Bn_UnSelectAll IN FRAME REPORT-FRAME /* Un-Select All */
DO:
   RUN SetJournals (no).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel REPORT-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME REPORT-FRAME /* Cancel */
DO:
   IF Btn_Cancel:LABEL = "Stop" THEN DO:
      LL_Work = no.
      MESSAGE "Sure you want to Stop Printing?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      LL_Stopped = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Start
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Start REPORT-FRAME
ON CHOOSE OF B_Start IN FRAME REPORT-FRAME /* Start */
DO:
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN.
   DISABLE {&LIST-2} {&LIST-3} B_Start WITH FRAME REPORT-FRAME.
   ASSIGN LL_Stopped = no
          Btn_Cancel:LABEL = "Stop".
   IF iPIN:VISIBLE THEN 
      DISABLE iPIN WITH FRAME REPORT-FRAME.
   ELSE IF cAgent:VISIBLE THEN
      DISABLE cAgent WITH FRAME REPORT-FRAME.
   ELSE IF cCode:VISIBLE THEN
      DISABLE cCode WITH FRAME REPORT-FRAME.
   RUN ExportRecords.
   ENABLE {&LIST-2} {&LIST-3} B_Start WITH FRAME REPORT-FRAME.
   IF iPIN:VISIBLE THEN 
      ENABLE iPIN WITH FRAME REPORT-FRAME.
   ELSE IF cAgent:VISIBLE THEN
      ENABLE cAgent WITH FRAME REPORT-FRAME.
   ELSE IF cCode:VISIBLE THEN
      ENABLE cCode WITH FRAME REPORT-FRAME.
   IF LL_Stopped THEN DO:
      ASSIGN Btn_Cancel:LABEL = "Cancel"
             LL_Done = no.
      RETURN NO-APPLY.
   END.
   ASSIGN Btn_Cancel:LABEL = "Done"
          LL_Done = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cAgent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAgent REPORT-FRAME
ON HELP OF cAgent IN FRAME REPORT-FRAME /* Agent */
DO:
   LC_Work = cAgent.
   RUN help\Agents.w (no, INPUT-OUTPUT LC_Work).
   IF NUM-ENTRIES(LC_Work) > 1 THEN DO:
      ASSIGN cAgent = ENTRY(1, LC_Work)
             cDesc  = ENTRY(2, LC_Work).
   END.
   DISPLAY cAgent cDesc WITH FRAME REPORT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAgent REPORT-FRAME
ON LEAVE OF cAgent IN FRAME REPORT-FRAME /* Agent */
DO:
   ASSIGN cAgent = CAPS(cAgent:SCREEN-VALUE)
          cAgent:SCREEN-VALUE = cAgent
          cDesc = "".
   RUN lib\GetAName.p (cAgent, no, OUTPUT cDesc).
   DISPLAY cDesc WITH FRAME REPORT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cCode REPORT-FRAME
ON HELP OF cCode IN FRAME REPORT-FRAME /* A/c Destination */
DO:
   LC_Work = cCode.
   IF RB_Option = "ATY" OR
      RB_Option = "AAR" THEN DO:
      RUN help\Codes.w (cCode:PRIVATE-DATA, no, INPUT-OUTPUT LC_Work).
   END.
   ELSE DO:
      RUN help\AccDest.w (no, INPUT-OUTPUT LC_Work).
   END.
   IF NUM-ENTRIES(LC_Work) > 1 THEN DO:
      ASSIGN cCode = ENTRY(1, LC_Work)
             cDesc = ENTRY(2, LC_Work).
   END.
   DISPLAY cCode cDesc WITH FRAME REPORT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cCode REPORT-FRAME
ON LEAVE OF cCode IN FRAME REPORT-FRAME /* A/c Destination */
DO:
   ASSIGN cCode = CAPS(cCode:SCREEN-VALUE)
          cCode:SCREEN-VALUE = cCode
          cDesc = "".
   IF RB_Option = "ATY" OR
      RB_Option = "AAR" THEN DO:
      FIND CODES WHERE CODES.Tbl_Name = cCode:PRIVATE-DATA
                   AND CODES.Code = cCode NO-LOCK NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         cDesc = CODES.Eng_Full.
      END.
   END.
   ELSE DO:
      FIND ACCDEST WHERE ACCDEST.Acc_Dest = cCode NO-LOCK NO-ERROR.
      IF AVAILABLE ACCDEST THEN DO:
         cDesc = ACCDEST.Dest_Name.
      END.
   END.
   DISPLAY cDesc WITH FRAME REPORT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN REPORT-FRAME
ON HELP OF iPIN IN FRAME REPORT-FRAME /* P/Holder PIN */
DO:
   LC_Work = "".
   RUN help\Persons.w (no, "", INPUT-OUTPUT LC_Work).
   IF NUM-ENTRIES(LC_Work) > 1 THEN DO:
      ASSIGN iPIN = INTEGER(ENTRY(1, LC_Work))
             cDesc = ENTRY(2, LC_Work).
   END.
   DISPLAY iPIN cDesc WITH FRAME REPORT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN REPORT-FRAME
ON LEAVE OF iPIN IN FRAME REPORT-FRAME /* P/Holder PIN */
DO:
   ASSIGN iPIN
          cDesc = "".
   RUN lib\GetPName.p (iPIN, no, OUTPUT cDesc).
   DISPLAY cDesc WITH FRAME REPORT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW REPORT-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME REPORT-FRAME
DO:
  RUN SelectJournal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW REPORT-FRAME
ON RETURN OF MAIN-BRW IN FRAME REPORT-FRAME
DO:
   RUN SelectJournal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Option REPORT-FRAME
ON VALUE-CHANGED OF RB_Option IN FRAME REPORT-FRAME
DO:
   ASSIGN RB_Option.
   RUN SetOption.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK REPORT-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
PAUSE 0 BEFORE-HIDE.
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CanDoIt.p ("Journal", "Details", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "Sorry, but you cannot run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   ASSIGN REP-MSG2   = ""
          LL_Done    = yes
          LL_Stopped = no.
   RUN SetFrame.
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Btn_Cancel.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel REPORT-FRAME 
PROCEDURE CallExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME REPORT-FRAME:
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\reports\SubFile01.xls", GL_Develop)
          cXLSFile    = GC_Dir + "SubFile01.xls"
          cXLSCaption = "Subscriptions ... " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME REPORT-FRAME:PARENT.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckSelection REPORT-FRAME 
PROCEDURE CheckSelection :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DO WITH FRAME REPORT-FRAME:
   CASE RB_Option:
        WHEN "P/H" THEN DO:
             IF SUBFYL.PIN <> iPIN THEN RETURN "ERROR".
         END.
        WHEN "INS" THEN DO:
             IF POLCOM.InsPIN <> iPIN THEN RETURN "ERROR".
         END.
        WHEN "AGT" THEN DO:
             IF SUBFYL.Agt_Code <> cAgent THEN RETURN "ERROR".
         END.
        WHEN "INT" THEN DO:
             IF SUBFYL.IntrodAgt <> cAgent THEN RETURN "ERROR".
         END.
        WHEN "ATY" THEN DO:
             IF POLCOM.Agt_Type <> cCode THEN RETURN "ERROR".
         END.
        WHEN "AAR" THEN DO:
             IF POLCOM.Agt_Area <> cCode THEN RETURN "ERROR".
         END.
        WHEN "ACD" THEN DO:
             IF SUBFYL.Acc_Dest <> cCode THEN RETURN "ERROR".
         END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI REPORT-FRAME  _DEFAULT-DISABLE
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
  HIDE FRAME REPORT-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI REPORT-FRAME  _DEFAULT-ENABLE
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
  DISPLAY dFromDate dToDate RB_Option 
      WITH FRAME REPORT-FRAME.
  ENABLE MAIN-BRW dFromDate dToDate RB_Option Bn_SelectAll Bn_UnSelectAll 
         Bn_Reverse B_Start Btn_Cancel 
      WITH FRAME REPORT-FRAME.
  VIEW FRAME REPORT-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-REPORT-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportRecords REPORT-FRAME 
PROCEDURE ExportRecords :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Profess    AS CHAR  NO-UNDO.
DEF VAR dBasisAmt     AS DEC   NO-UNDO.
DEF VAR dBasisAmtLC   AS DEC   NO-UNDO.
DEF VAR cGender       AS CHAR  NO-UNDO.
DEF VAR cAgtName      AS CHAR  NO-UNDO.
DEF VAR cIntName      AS CHAR  NO-UNDO.
DEF VAR cPHName       AS CHAR  NO-UNDO.
DEF VAR cSubType      AS CHAR  NO-UNDO.
DEF VAR dLCComAmt     AS DEC   NO-UNDO.
DEF VAR dFCComAmt     AS DEC   NO-UNDO.
DEF VAR dLCIntCom     AS DEC   NO-UNDO.
DEF VAR dFCIntCom     AS DEC   NO-UNDO.
DEF VAR i             AS INT   NO-UNDO.
DEF VAR cAgtType      AS CHAR  NO-UNDO.
DEF VAR cAgtArea      AS CHAR  NO-UNDO.
DEF VAR cPayFrq       AS CHAR  NO-UNDO.
DEF VAR cPayMode      AS CHAR  NO-UNDO.
DEF VAR cWhoPays      AS CHAR  NO-UNDO.
DEF VAR cCancelReason AS CHAR  NO-UNDO.
DEF VAR cUnderwriter  AS CHAR  NO-UNDO.
DEF VAR cHaveClaims   AS CHAR  NO-UNDO.
DEF VAR cIssuingUnit  AS CHAR  NO-UNDO.
DEF VAR LI_CurDec     AS INT   NO-UNDO.
DEF VAR LC_CYDes      AS CHAR  NO-UNDO.

DO WITH FRAME REPORT-FRAME:
   ASSIGN cFileName = GC_Dir + "SubFile.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   FOR EACH T-JOURNAL WHERE T-JOURNAL.Selected = yes NO-LOCK,
       EACH SUBFYL  WHERE SUBFYL.Sub_Journal = T-JOURNAL.Sub_Journal
                      AND SUBFYL.Issued >= dFromDate
                      AND SUBFYL.Issued <= dToDate USE-INDEX SUBJRNAL NO-LOCK,
       EACH ACCDEST WHERE ACCDEST.Acc_Dest = SUBFYL.Acc_Dest NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product  = SUBFYL.Product NO-LOCK,
       EACH PERSONS WHERE PERSONS.PIN = SUBFYL.PIN NO-LOCK,
       EACH POLCOM  WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK,
       EACH CURRENCY   OF SUBFYL NO-LOCK:
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       ASSIGN REP-MSG1 = "Journal: " + SUBFYL.Sub_Journal + " Date: " +
                         STRING(SUBFYL.Issued,"99/99/9999") + " - Policy: " + SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No)) +
                         " - #Selected: " + TRIM(STRING(iXnRec,">>>,>>9")).
              REP-MSG2 = (IF LENGTH(REP-MSG2) < 45 THEN (REP-MSG2 + ">") ELSE ">").
       DISPLAY REP-MSG1 REP-MSG2 WITH FRAME REPORT-FRAME.
       IF RB_Option <> "ALL" THEN DO:
          RUN CheckSelection.
          IF RETURN-VALUE <> "" THEN NEXT.
       END.
       i = INDEX("MFJIBOG", PERSONS.Gender).
       IF i < 3 THEN DO:
          RUN lib\GetProf.p (PERSONS.Prof_Code, no, OUTPUT LC_Profess).
          ASSIGN LC_Profess = "P-" + TRIM(STRING(PERSONS.Prof_Code)) + " - " + ENTRY(1,LC_Profess)
                 cGender = ENTRY(i + 1, ",Male,Female").
       END.
       ELSE DO:
          RUN lib\GetFFull.p ("Activity", PERSONS.BA_Code, "0", no, OUTPUT LC_Profess).
          ASSIGN LC_Profess = "A-" + PERSONS.BA_Code + " - " + ENTRY(2,LC_Profess)
                 cGender = ENTRY(i, "Male,Female,Joint,Insurance,Bank,Company,Holding").
       END.
          
       ASSIGN cAgtName = ""   dFCComAmt = 0 dLCComAmt = 0
              cIntName = ""   dFCIntCom = 0 dLCIntCom = 0.
              
       RUN lib\GetAName.p (SUBFYL.Agt_Code, no, OUTPUT cAgtName).
       RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_CYDes).
       RUN lib\GetComBasic.p (BUFFER POLCOM , BUFFER SUBFYL , "" , OUTPUT dBasisAmt , OUTPUT dBasisAmtLc ).
       ASSIGN cAgtName  = SUBFYL.Agt_Code + " - " + cAgtName
              LI_CurDec = INTEGER(ENTRY(3,LC_CYDes))
              dLCComAmt = ROUND(dBasisAmtLc * SUBFYL.Com_Rate / 100, LI_CurDec)
              dFCComAmt = ROUND(dBasisAmt * SUBFYL.Com_Rate / 100, LI_CurDec).
       IF SUBFYL.IntrodAgt <> "" THEN DO:
          RUN lib\GetAName.p (SUBFYL.IntrodAgt, no, OUTPUT cIntName).
          ASSIGN cIntName  = SUBFYL.IntrodAgt + " - " + cIntName
                 dLCIntCom = ROUND(dLCComAmt * SUBFYL.IntrodComRate / 100, LI_CurDec)
                 dFCIntCom = ROUND(dFCComAmt * SUBFYL.IntrodComRate / 100, LI_CurDec).
       END.
       CASE SUBFYL.Sub_Type:
            WHEN "0" THEN cSubType = "New Business".
            WHEN "1" THEN DO:
                 cSubType = (IF (POLCOM.Policy_Seq MODULO 100) = 0 
                                THEN "Renewal"
                                ELSE "Amendment").
             END.
            WHEN "3" THEN cSubType = "Renewal".
            WHEN "6" THEN cSubType = "Born Dead".
            WHEN "7" THEN cSubType = "Cancellation".
            WHEN "8" THEN cSubType = "(-) Born Dead".
       END CASE.
       IF SUBFYL.PIN <> POLCOM.PIN THEN DO:
          RUN lib\GetPName.p (SUBFYL.PIN, no, OUTPUT cPHName).
       END.
       ElSE DO:
          cPHName = POLCOM.PolicyName.
       END.
       RUN lib\GetFFull.p ("Agent Type", POLCOM.Agt_Type, "0", no, OUTPUT cAgtType).
       cAgtType = ENTRY(2,cAgtType).
       RUN lib\GetFFull.p ("Agent Area", POLCOM.Agt_Area, "0", no, OUTPUT cAgtArea).
       ASSIGN cAgtArea = ENTRY(2,cAgtArea)
              cCancelReason = "".
       IF SUBFYL.Sub_Type = "7" THEN DO:
          RUN lib\GetFFull.p ("_CANCEL-REASONS", POLCOM.CancelReason, "0", no, OUTPUT cCancelReason).
          cCancelReason = ENTRY(2, cCancelReason).
       END.
       CASE SUBFYL.Pay_Frq: 
            WHEN "Y" THEN cPayFrq = "Yearly".
            WHEN "H" THEN cPayFrq = "Half-Yearly".
            WHEN "Q" THEN cPayFrq = "Quarterly".
            WHEN "M" THEN cPayFrq = "Monthly".
            WHEN "Y" THEN cPayFrq = "S/Premium".
       END CASE.
       CASE SUBFYL.Pay_Mode:
           WHEN "A" THEN cPayMode = "In Account".
           WHEN "B" THEN cPayMode = "Bank Order".
           WHEN "C" THEN cPayMode = "Cash/Check".
           WHEN "K" THEN cPayMode = "Credit Card".
       END CASE.
       CASE SUBFYL.Who_Pays:
           WHEN "A" THEN cWhoPays = "Agent".
           WHEN "C" THEN cWhoPays = "Client".
           WHEN "3" THEN cWhoPays = "3rd-Party".
           
       END CASE.
       FIND USERS WHERE USERS.User_No = POLCOM.User_No NO-LOCK NO-ERROR.
       IF AVAILABLE USERS THEN
          cUnderwriter = USERS.User_Id.
       ELSE
          cUnderwriter = "Unknown U/W# " + TRIM(STRING(POLCOM.User_No)).
       IF CAN-FIND (FIRST CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                                   AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK) THEN DO:
          cHaveClaims = "Yes".
       END.
       ELSE DO:
          cHaveClaims = "No".
       END.                            
       FIND UNITS WHERE UNITS.Unit_ID = PRODUCT.Issue_Unit NO-LOCK NO-ERROR.
       IF AVAILABLE UNITS THEN DO:
          cIssuingUnit = PRODUCT.Issue_Unit + "-" + UNITS.Unit_Name.
       END.
       ELSE DO:
          cIssuingUnit = PRODUCT.Issue_Unit + "-" + "Unknown".
       END.
       EXPORT STREAM X-STREAM DELIMITER ","
              SUBFYL.Sub_Journal + " - " + T-JOURNAL.Descr
              cSubType
              POLCOM.Product
              POLCOM.Policy_No
              SUBFYL.Endors_No
              (IF SUBFYL.Src_of_Bus = "0" THEN "Direct" ELSE "Accepted")
              POLCOM.InsPIN
              SUBFYL.PIN
              cGender
              cPHName
              " " + STRING(SUBFYL.Issued,"99/99/9999")
              " " + STRING(YEAR(SUBFYL.Issued),"9999") + "-" + STRING(MONTH(SUBFYL.Issued),"99")
              " " + STRING(SUBFYL.Inception,"99/99/9999")
              " " + STRING(SUBFYL.Expiry,"99/99/9999")
              cPayFrq
              cPayMode
              cWhoPays
              CURRENCY.Cur_Short
              SUBFYL.FC_Net
              SUBFYL.FC_Charges
              SUBFYL.FC_Cost
              /* SUBFYL.FC_Fixed + */ SUBFYL.FC_Stamps 
              SUBFYL.FC_Tax
              SUBFYL.FC_Total
              SUBFYL.LC_Net
              SUBFYL.LC_Charges
              SUBFYL.LC_Cost
              /* SUBFYL.LC_Fixed + */ SUBFYL.LC_Stamps 
              SUBFYL.LC_Tax
              SUBFYL.LC_Total
              cAgtName
              dFCComAmt
              dLCComAmt
              POLCOM.Agt_Area + " - " + cAgtArea
              POLCOM.Agt_Type + " - " + cAgtType
              cIntName
              dFCIntCom
              dLCIntCom
              LC_Profess
              cCancelReason
              cIssuingUnit
              cUnderwriter
              cHaveClaims
              (IF SUBFYL.LC_Fixed + SUBFYL.LC_Stamps + SUBFYL.LC_Tax <> 0 THEN "yes" ELSE "no")
              (IF SUBFYL.LC_Tax <> 0 THEN "yes" ELSE "no")
              SUBFYL.Acc_Dest + " - " + ACCDEST.Dest_Name
              .
      iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   HIDE REP-MSG1 REP-MSG2 IN FRAME REPORT-FRAME.
   IF LL_Stopped THEN DO:
      MESSAGE "Process was Stopped." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   ASSIGN cFileName = GC_Dir + "SubFileHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM")
          ""
          "LBP".
   EXPORT STREAM X-STREAM DELIMITER ","
          cQueryDesc
          "d" + STRING(dFromDate, "99/99/9999")
          "d" + STRING(dToDate, "99/99/9999")
          cQueryNotes
          .
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "SubFileHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "W,AU" /* Destination Sheet Column */
          cXLSNRec       = "2," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME REPORT-FRAME:Handle.   
   IF iXnRec = 0 THEN DO:
      MESSAGE "No Subscription Satifying your Query was Found!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectJournal REPORT-FRAME 
PROCEDURE SelectJournal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME REPORT-FRAME:
   IF AVAILABLE T-JOURNAL THEN DO:
      ASSIGN T-JOURNAL.Selected = NOT T-JOURNAL.Selected.
      MAIN-BRW:REFRESH().
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame REPORT-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME REPORT-FRAME:
   FOR EACH JOURNAL NO-LOCK:
       CREATE T-JOURNAL.
       BUFFER-COPY JOURNAL
                TO T-JOURNAL.
   END.
   ASSIGN dToDate = DATE(MONTH(TODAY), 1, YEAR(TODAY)) - 1
          dFromDate = DATE(MONTH(dToDate), 1, YEAR(dToDate)).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetJournals REPORT-FRAME 
PROCEDURE SetJournals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER lOption  AS LOG NO-UNDO.
DO WITH FRAME REPORT-FRAME:
   FOR EACH T-JOURNAL:
       IF lOption = ? THEN
          T-JOURNAL.Selected = NOT T-Journal.Selected.
       ELSE
          T-JOURNAL.Selected = lOption.
   END.
   MAIN-BRW:REFRESH().
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetOption REPORT-FRAME 
PROCEDURE SetOption :
/*------------------------------------------------------------------------------
  Purpose:  
"All Records", "ALL",
"P/Holder", "P/H",
"Insured", "INS",
"Agent", "AGT",
"Introducer", "INT",
"Agent Type", "ATY",
"Agent Area", "AAR",
"A/c Destination", "ACD"  
------------------------------------------------------------------------------*/
DO WITH FRAME REPORT-FRAME:
   CASE RB_Option:
        WHEN "ALL" THEN DO:
             HIDE cCode cAgent iPIN IN FRAME REPORT-FRAME.
             cDesc = "All Subscriptions.".
         END.
        WHEN "P/H" OR
        WHEN "INS" THEN DO:
             HIDE cCode cAgent IN FRAME REPORT-FRAME.
             iPIN:LABEL = (IF RB_Option = "P/H" 
                              THEN "P/Holder PIN"
                              ELSE "Insured PIN").
             DISPLAY iPIN WITH FRAME REPORT-FRAME.
             ENABLE  iPIN WITH FRAME REPORT-FRAME.
             APPLY "ENTRY" TO iPIN.
             cDesc = "".
         END.
        WHEN "AGT" OR
        WHEN "INT" THEN DO:
             HIDE cCode iPIN IN FRAME REPORT-FRAME.
             cAgent:LABEL = (IF RB_Option = "AGT" 
                                THEN "Agent Code"
                                ELSE "Introducer").
             DISPLAY cAgent WITH FRAME REPORT-FRAME.
             ENABLE  cAgent WITH FRAME REPORT-FRAME.
             APPLY "ENTRY" TO cAgent.
             cDesc = "".
         END.
        WHEN "ATY" OR
        WHEN "AAR" OR
        WHEN "ACD" THEN DO:
             HIDE cAgent iPIN IN FRAME REPORT-FRAME.
             IF RB_Option = "ATY" THEN DO:
                ASSIGN cCode:LABEL = "Agent Type"
                       cCode:PRIVATE-DATA = "Agent Type".
             END.
             ELSE DO:
                IF RB_Option = "AAR" THEN DO:
                   ASSIGN cCode:LABEL = "Agent Area"
                          cCode:PRIVATE-DATA = "Agent Area".
                END.
                ELSE DO:
                   ASSIGN cCode:LABEL = "A/c Destination"
                          cCode:PRIVATE-DATA = "ACD".
                END.
             END.
             DISPLAY cCode WITH FRAME REPORT-FRAME.
             ENABLE  cCode WITH FRAME REPORT-FRAME.
             APPLY "ENTRY" TO cCode.
             cDesc = "".
         END.
   END CASE.
   DISPLAY cDesc WITH FRAME REPORT-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate REPORT-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME REPORT-FRAME:
   ASSIGN {&LIST-2} NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      dFromDate = ? OR
      dToDate = ? OR
      dFromDate > dToDate OR
      dFromDate > TODAY THEN DO:
      MESSAGE "Invalid Dates!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO dFromDate.
      RETURN "ERROR".
   END.

   CASE RB_Option:
        WHEN "ALL" THEN DO:
             cQueryDesc = "ALL Subscriptions".
         END.
        WHEN "P/H" OR
        WHEN "INS" THEN DO:
             FIND PERSONS WHERE PERSONS.PIN = iPIN NO-LOCK NO-ERROR.
             IF NOT AVAILABLE PERSONS THEN DO:
                MESSAGE "PIN:" TRIM(STRING(iPIN)) "Not Found!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                APPLY "ENTRY" TO iPIN.
                RETURN "ERROR".
             END.
             cQueryDesc = "Subscription of " +
                          (IF RB_Option = "P/H"
                              THEN "P/Holder: "
                              ELSE "Insured: ") +
                          TRIM(STRING(iPIN)) + " - " + cDesc.
         END.
        WHEN "AGT" OR
        WHEN "INT" THEN DO:
             FIND AGENTS WHERE AGENTS.Agt_Code = cAgent NO-LOCK NO-ERROR.
             IF NOT AVAILABLE AGENTS THEN DO:
                MESSAGE "Agent Code:" cAgent "Not Found!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                APPLY "ENTRY" TO cAgent.
                RETURN "ERROR".
             END.
             cQueryDesc = "Subscription of " +
                          (IF RB_Option = "AGT"
                              THEN "Agent: "
                              ELSE "Introducer: ") +
                          cAgent + " - " + cDesc.
         END.
        WHEN "ATY" OR
        WHEN "AAR" THEN DO:
             FIND CODES WHERE CODES.Tbl_Name = cCode:PRIVATE-DATA
                          AND CODES.Code = cCode NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CODES THEN DO:
                MESSAGE cCode:PRIVATE-DATA + ":" cCode "Not Found!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                APPLY "ENTRY" TO cCode.
                RETURN "ERROR".
             END.
             cQueryDesc = "Subscription of " +
                          (IF RB_Option = "ATY"
                              THEN "Agent Type: "
                              ELSE "Agent Area: ") +
                          cCode + " - " + cDesc.
         END.
        WHEN "ACD" THEN DO:
             FIND ACCDEST WHERE ACCDEST.Acc_Dest = cCode NO-LOCK NO-ERROR.
             IF NOT AVAILABLE ACCDEST THEN DO:
                MESSAGE "A/c Destination:" cCode "Not Found!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                APPLY "ENTRY" TO cCode.
                RETURN "ERROR".
             END.
             cQueryDesc = "Subscription of A/C Destination: " +
                          cCode + " - " + cDesc.
         END.
   END CASE.
   IF NOT CAN-FIND (FIRST T-JOURNAL WHERE T-JOURNAL.Selected NO-LOCK) THEN DO:
      MESSAGE "No Journal is Selected!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO cCode.
      RETURN "ERROR".
   END.
   IF CAN-FIND (FIRST T-JOURNAL WHERE T-JOURNAL.Selected = no NO-LOCK) THEN
      cQueryNotes = "Note: NOT ALL Journals were Selected".
   ELSE
      cQueryNotes = "Note: ALL Journals were Selected".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

