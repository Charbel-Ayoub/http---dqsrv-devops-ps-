&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-UNPAID FOR UNPAID.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: insur\AgtRepl.w
 Description: Replace Agent Code on Polcom
      Author: N. Salloum
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   260
&SCOPED-DEFINE PAGE_LENGTH  80
&SCOPED-DEFINE HEADER_SIZE  8

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LL_IsRunning    AS LOG  NO-UNDO.
DEF VAR LC_AgtTypes     AS CHAR NO-UNDO.
DEF VAR iFromPIN        LIKE AGENTS.PIN  NO-UNDO.
DEF VAR iToPIN          LIKE AGENTS.PIN  NO-UNDO.
DEF VAR cToArea         LIKE AGENTS.Agt_Area NO-UNDO.
DEF VAR cToType         LIKE AGENTS.Agt_Type NO-UNDO.
DEF VAR cfromType       LIKE POLCOM.Agt_Type NO-UNDO.
DEF VAR cfromLevel      LIKE POLCOM.Level NO-UNDO.
DEF VAR LC_AGENTLEVEL   AS CHAR NO-UNDO.
DEF VAR lc_change       AS CHAR  NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEF VAR cPrmStatus      AS CHAR NO-UNDO.
DEF VAR cIntro          AS CHAR NO-UNDO.
DEF VAR cFileName       AS CHAR NO-UNDO.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RB_Option LL_ReportOnly cFromAgt cToAgt ~
cIntroduction B_Close 
&Scoped-Define DISPLAYED-OBJECTS RB_Option LL_ReportOnly LL_GenReport ~
cFromAgt cToAgt cIntroduction cFAgtName cTAgtName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 RB_Option LL_ReportOnly LL_GenReport cFromAgt cToAgt 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Close DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print-u":U
     IMAGE-DOWN FILE "icons\print-d":U
     IMAGE-INSENSITIVE FILE "icons\print-i":U
     LABEL "Print":L 
     SIZE 7.2 BY 1.62.

DEFINE BUTTON B_Run 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Run":L 
     SIZE 7.2 BY 1.62.

DEFINE VARIABLE cIntroduction AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 96.4 BY 6.95
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE cResult AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 87.4 BY 2.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cFAgtName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 76 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cFromAgt AS CHARACTER FORMAT "XXXX":U 
     LABEL "of Agent" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cTAgtName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 76 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cToAgt AS CHARACTER FORMAT "XXXX":U 
     LABEL "To Agent" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iDone AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Policies Changed" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE iRead AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Policies Processed" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iUnpaidDone AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#O/S Records Changed" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE iUnpaidRead AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#O/S Records Processed" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE RB_Option AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Change In Force Only", 1,
"Change All", 2
     SIZE 25 BY 2.19
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 129.6 BY 9.71.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.4 BY 4.95.

DEFINE VARIABLE LL_GenReport AS LOGICAL INITIAL yes 
     LABEL "Generate Report" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .62 TOOLTIP "Check to Print a Report of Changes"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ReportOnly AS LOGICAL INITIAL yes 
     LABEL "Report Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.4 BY .62 TOOLTIP "Check to Generate a Report w/o Update"
     FGCOLOR 4 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     RB_Option AT ROW 3.86 COL 2.2 NO-LABEL
     LL_ReportOnly AT ROW 6.14 COL 5.8
     LL_GenReport AT ROW 7.33 COL 5.8
     cFromAgt AT ROW 8.43 COL 15.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cToAgt AT ROW 9.62 COL 15.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cIntroduction AT ROW 1.29 COL 28 NO-LABEL
     B_Run AT ROW 9.05 COL 123.2 HELP
          "Print Report"
     B_Close AT ROW 1.24 COL 124.8
     B_Print AT ROW 9.05 COL 115.8 HELP
          "Print Report"
     cFAgtName AT ROW 8.43 COL 26.4 COLON-ALIGNED NO-LABEL
     cTAgtName AT ROW 9.62 COL 26.4 COLON-ALIGNED NO-LABEL
     cResult AT ROW 12.48 COL 1.4 NO-LABEL
     REP-MSG1 AT ROW 10.95 COL 15.4 COLON-ALIGNED
     iRead AT ROW 10.95 COL 117 COLON-ALIGNED
     REP-MSG2 AT ROW 11.67 COL 15.4 COLON-ALIGNED
     iDone AT ROW 11.67 COL 117 COLON-ALIGNED
     iUnpaidRead AT ROW 13.24 COL 117 COLON-ALIGNED
     iUnpaidDone AT ROW 13.91 COL 117 COLON-ALIGNED
     RECT-8 AT ROW 1.1 COL 1.4
     RECT-9 AT ROW 3.29 COL 1.4
     "Move Portfolio..." VIEW-AS TEXT
          SIZE 22.8 BY 1 AT ROW 1.57 COL 2.2
          FONT 23
     " Options" VIEW-AS TEXT
          SIZE 8.8 BY .67 AT ROW 3 COL 2.4
          FONT 4
     SPACE(120.19) SKIP(11.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Replace Agent Code with Another Agent Code":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: B-UNPAID B "?" ? ims UNPAID
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Run IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cFAgtName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cFromAgt IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       cIntroduction:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR EDITOR cResult IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cResult:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cResult:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cTAgtName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cToAgt IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN iDone IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iDone:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iRead IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iRead:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iUnpaidDone IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iUnpaidDone:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iUnpaidRead IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iUnpaidRead:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_GenReport IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_ReportOnly IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET RB_Option IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Replace Agent Code with Another Agent Code */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Close MAIN-FRAME
ON CHOOSE OF B_Close IN FRAME MAIN-FRAME /* Close */
DO:
   IF LL_IsRunning THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN util\ViewFilD.w (cFileName).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Run MAIN-FRAME
ON CHOOSE OF B_Run IN FRAME MAIN-FRAME /* Run */
DO:
   RUN ChangeAgent.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cFromAgt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFromAgt MAIN-FRAME
ON ENTRY OF cFromAgt IN FRAME MAIN-FRAME /* of Agent */
DO:
   DISABLE B_Run WITH FRAME MAIN-FRAME.
   HIDE cResult IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFromAgt MAIN-FRAME
ON HELP OF cFromAgt IN FRAME MAIN-FRAME /* of Agent */
DO:
   RUN help\Agents.w (no, input-output LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1,LC_Work)
             cFAgtName:SCREEN-VALUE    = ENTRY(2,LC_Work).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFromAgt MAIN-FRAME
ON LEAVE OF cFromAgt IN FRAME MAIN-FRAME /* of Agent */
DO:
   ASSIGN cFromAgt = CAPS(cFromAgt:SCREEN-VALUE)
          cFromAgt:SCREEN-VALUE = cFromAgt.
   RUN lib\GetAName.p (cFromAgt, no, OUTPUT cFAgtName).
   IF RETURN-VALUE = "ERROR" THEN 
      cFAgtName = "*** Agent Not Found! ***".
   DISPLAY cFAgtName WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFromAgt MAIN-FRAME
ON RETURN OF cFromAgt IN FRAME MAIN-FRAME /* of Agent */
DO:
    ASSIGN cFromAgt = CAPS(cFromAgt:SCREEN-VALUE)
         cFromAgt:SCREEN-VALUE = cFromAgt.
  RUN lib\GetAName.p (cFromAgt, no, OUTPUT cFAgtName).
  IF RETURN-VALUE = "ERROR" THEN 
     cFAgtName = "*** Agent Not Found! ***".
  DISPLAY cFAgtName WITH FRAME MAIN-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cToAgt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cToAgt MAIN-FRAME
ON ENTRY OF cToAgt IN FRAME MAIN-FRAME /* To Agent */
DO:
   DISABLE B_Run WITH FRAME MAIN-FRAME.
   HIDE cResult IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cToAgt MAIN-FRAME
ON HELP OF cToAgt IN FRAME MAIN-FRAME /* To Agent */
DO:
   RUN help\Agents.w (no, input-output LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1,LC_Work)
             cTAgtName:SCREEN-VALUE    = ENTRY(2,LC_Work).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cToAgt MAIN-FRAME
ON LEAVE OF cToAgt IN FRAME MAIN-FRAME /* To Agent */
DO:
   ASSIGN cToAgt = CAPS(cToAgt:SCREEN-VALUE)
          cToAgt:SCREEN-VALUE = cToAgt.
   RUN lib\GetAName.p (cToAgt, no, OUTPUT cTAgtName).
   IF RETURN-VALUE = "ERROR" THEN DO:
      cTAgtName = "*** Agent Not Found! ***".
      DISPLAY cTAgtName WITH FRAME MAIN-FRAME.
      RETURN.
   END.
   /*DISPLAY cTAgtName WITH FRAME MAIN-FRAME.
   IF cFromAgt = cToAgt THEN DO:
      MESSAGE "Why Bother?" SKIP(1)
              "Agent Codes are Identical!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.*/
   RUN ValidateData.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cToAgt MAIN-FRAME
ON RETURN OF cToAgt IN FRAME MAIN-FRAME /* To Agent */
DO:
    ASSIGN cToAgt = CAPS(cToAgt:SCREEN-VALUE)
         cToAgt:SCREEN-VALUE = cToAgt.
  RUN lib\GetAName.p (cToAgt, no, OUTPUT cTAgtName).
  IF RETURN-VALUE = "ERROR" THEN DO:
     cTAgtName = "*** Agent Not Found! ***".
     DISPLAY cTAgtName WITH FRAME MAIN-FRAME.
     RETURN.
  END.
  DISPLAY cTAgtName WITH FRAME MAIN-FRAME.
  /*IF cFromAgt = cToAgt THEN DO:
     MESSAGE "Why Bother?" SKIP(1)
             "Agent Codes are Identical!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN.
  END.*/
  RUN ValidateData.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_GenReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_GenReport MAIN-FRAME
ON VALUE-CHANGED OF LL_GenReport IN FRAME MAIN-FRAME /* Generate Report */
DO:
   ASSIGN LL_GenReport.
   HIDE cResult IN FRAME MAIN-FRAME.
   RUN SetIntroduction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ReportOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ReportOnly MAIN-FRAME
ON VALUE-CHANGED OF LL_ReportOnly IN FRAME MAIN-FRAME /* Report Only */
DO:
   ASSIGN LL_ReportOnly.
   HIDE cResult IN FRAME MAIN-FRAME.
   RUN SetIntroduction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Option MAIN-FRAME
ON VALUE-CHANGED OF RB_Option IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Option.
   HIDE cResult IN FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO LL_ReportOnly.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN lib\CanDoIt.p ("AGTRepl", "RUN", OUTPUT LL_Work).
IF NOT LL_Work THEN DO:
   MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "ERROR".
END.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = VOID-WIN.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO RB_Option.
   WAIT-FOR CHOOSE OF B_Close.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeAgent MAIN-FRAME 
PROCEDURE ChangeAgent :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iOSRead   AS INT   NO-UNDO.
DEF VAR iOSDone   AS INT   NO-UNDO.
DEF VAR cChange   AS CHAR  NO-UNDO.
DEF VAR cHeader   AS CHAR  NO-UNDO.
DEF VAR LI_Page   AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          iDone   = 0 iRead = 0 iUnpaidDone = 0 iUnpaidRead = 0
          LC_Work = (IF LL_GenReport THEN "" ELSE "NO ") +
                    "REPORT WILL BE GENERATED".
   IF NOT LL_ReportOnly THEN DO:
      MESSAGE "WARNING! Changes done during this Process" SKIP
              "            are Irrevocable." SKIP(1)
              LC_Work SKIP(1)
              "Sure you want to Run this Process?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   ELSE DO:
      MESSAGE "WARNING! Changes WILL NOT BE Committed!" SKIP(1)
              LC_Work SKIP(1)
              "Sure you want to Run this Process?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.

   IF NOT LL_Work THEN RETURN "".
           
   DISABLE B_Run cFromAgt cToAgt cIntroduction RB_Option LL_GenReport LL_ReportOnly
      WITH FRAME MAIN-FRAME.
   ASSIGN LL_IsRunning = yes
          REP-MSG1 = ""
          REP-MSG2 = ""
          LC_Work = "Started Changing Portfolio of Agent: " + cFromAgt + " - " +
                    REPLACE(cFAgtName, ",", " ") + " To Agent: " + cToAgt + " - " +
                    REPLACE(cTAgtName, ",", " ") +
                    (IF LL_ReportOnly 
                        THEN " (REPORT ONLY)"
                        ELSE (IF LL_GenReport 
                                 THEN " (REPORT GENERATED)"
                                 ELSE " (NO REPORT GENERATED")).
   RUN DBSysLog IN DQ-LIB1 ("U/W", "AgtMove", 77, LC_Work).
   li_PAGE = 1.
   IF LL_GenReport THEN DO:
      cFileName = GC_Dir + TRIM(cFromAgt) + "-" + TRIM(cToAgt) + ".Prn".
  /*    OUTPUT STREAM R-STREAM TO VALUE(cFileName).*/
      OUTPUT STREAM R-STREAM TO VALUE(cFileName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
      VIEW STREAM R-STREAM FRAME REP-Header.

   END.
/* FORMS DEFINITION:    *********************************************/
   ASSIGN cHeader = "Replace Agent " + cFromAgt + " By " + cToAgt.

   FORM HEADER
        CAPS(GC_CoName)                AT 1     FORMAT "X(40)" SKIP(1)
        cHeader                        AT 40    FORMAT "X(30)"
        "Running at:" AT 70 
          STRING(Today,"99/99/9999") FORMAT "X(10)"
          "Page:"                      AT  100
          STRING(LI_Page,">>,>>9") AT 110 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FOR EACH POLCOM WHERE POLCOM.Agt_Code = cFromAgt
                      AND POLCOM.Rec_Type < "2" NO-LOCK:
       ASSIGN REP-Msg1 = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) +
                         " " + POLCOM.PolicyName
              REP-MSG2 = (IF LENGTH(REP-MSG2) > 60 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
       IF RB_Option = 1 THEN DO:
          IF POLCOM.Rec_Type = "1" AND
             INDEX("IA", POLCOM.Status_Code) = 0 THEN NEXT.
       END.
       ASSIGN iRead    = iRead + 1
              cChange = "Failed"
              LC_change = "N".
       DISPLAY iRead WITH FRAME MAIN-FRAME.
       RUN ChangePolicy (POLCOM.Pol_SerNo, OUTPUT iOSRead, OUTPUT iOSDone).
       IF RETURN-VALUE = "" THEN DO:
          ASSIGN iDone = iDone + 1
                 iUnpaidRead = iUnpaidRead + iOSRead
                 iUnpaidDone = iUnpaidDone + iOSDone
                 cChange = "".
          DISPLAY iDone iUnpaidRead iUnpaidDone WITH FRAME MAIN-FRAME.
       END.
       IF LL_GenReport THEN DO:
           IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
              LI_Page = LI_Page + 1.
              PAGE STREAM R-STREAM.
           END.
          DISPLAY STREAM R-STREAM
                  TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) + "-" + STRING(POLCOM.Policy_Seq,"9999") +
                         " (R" + POLCOM.Rec_Type + ")"  COLUMN-LABEL "Policy No" FORMAT "X(23)"
                  POLCOM.Status_Code                    COLUMN-LABEL "St" FORMAT " X"
                  POLCOM.PolicyName                     COLUMN-LABEL "Policy Name" FORMAT "X(38)"
                  iOSRead                               COLUMN-LABEL "O/S R" FORMAT ">,>>>"
                  iOSDone                               COLUMN-LABEL "O/S D" FORMAT ">,>>>"
                  cFromType                             COLUMN-LABEL "Old Type" FORMAT "X(4)"
                  cToType                               COLUMN-LABEL "New Type" FORMAT "X(4)"
                  cFromLevel                            COLUMN-LABEL "Old LVL" FORMAT "X"
                  LC_AGENTLEVEL                         COLUMN-LABEL "New LVL" FORMAT "X"
                  lc_Change                             COLUMN-LABEL "Chg" FORMAT "X"
 /*            WITH FRAME R-REPORT DOWN STREAM-IO WIDTH 240.*/
              WITH FRAME R-REPORT DOWN 
                      WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.    /* DO NOT CHANGE */

        END.

   END.
   PAGE STREAM R-STREAM.
   DO i = 1 TO 2:
      cPrmStatus = ENTRY(i, "U,W").
      ONE-UNPAID:
      FOR EACH UNPAID WHERE UNPAID.Prm_Status = cPrmStatus
                        AND UNPAID.Agt_Code   = cFromAgt NO-LOCK:
          ASSIGN REP-Msg1 = cPrmStatus + " - " + TRIM(UNPAID.ReferCode) +
                            " " + TRIM(STRING(UNPAID.SerialNo))
                 REP-MSG2 = (IF LENGTH(REP-MSG2) > 60 THEN "" ELSE REP-MSG2) + ">"
                 iUnpaidRead = iUnpaidRead + 1.
          DISPLAY REP-MSG1 REP-MSG2 iUnpaidRead WITH FRAME MAIN-FRAME.
          FIND B-UNPAID WHERE RECID(B-UNPAID) = RECID(UNPAID) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-UNPAID THEN UNDO ONE-UNPAID, NEXT ONE-UNPAID.
          IF NOT LL_ReportOnly THEN DO:
             ASSIGN B-UNPAID.Agt_Code = cToAgt.
             IF B-UNPAID.PIN = iFromPIN THEN 
                B-UNPAID.PIN = iToPIN.
             IF INDEX(B-UNPAID.Col_Code, cFromAgt) > 0 THEN DO:
                B-UNPAID.Col_Code = REPLACE(B-UNPAID.Col_Code, cFromAgt, cToAgt).
             END.
             IF INDEX(B-UNPAID.CollectorCode, cFromAgt) > 0 THEN DO:
                B-UNPAID.CollectorCode = REPLACE(B-UNPAID.CollectorCode, cFromAgt, cToAgt).
             END.
          END.
          IF LL_GenReport THEN DO:
              IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
                 LI_Page = LI_Page + 1.
                 PAGE STREAM R-STREAM.
              END.
             DISPLAY STREAM R-STREAM
                     TRIM(UNPAID.ReferCode) + TRIM(STRING(UNPAID.SerialNo)) COLUMN-LABEL "Reference" FORMAT "X(23)"
                     UNPAID.Prm_Status                    COLUMN-LABEL "Status" FORMAT "  X"
                     TRIM(UNPAID.Product) + "/" + TRIM(STRING(UNPAID.Policy_No)) +
                          " Due Date: " + STRING(UNPAID.DueDate, "99/99/9999") COLUMN-LABEL "Description" FORMAT "X(40)"
            /*    WITH FRAME R-UNPAID DOWN STREAM-IO WIDTH 240.*/
                 WITH FRAME R-UNPAID DOWN 
                         WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.    /* DO NOT CHANGE */

          END.
          FIND B-UNPAID WHERE RECID(B-UNPAID) = RECID(UNPAID) NO-LOCK NO-ERROR.
          iUnpaidDone = iUnpaidDone + 1.
          DISPLAY iUnpaidDone WITH FRAME MAIN-FRAME.
      END.
   END.
   IF LL_GenReport THEN DO:
      LC_Work = (IF LL_ReportOnly AND iUnpaidRead > 0
                     THEN "NOTE: Since UPDATES WERE NOT COMMITTED, #O/S Records Processed and Done are NOT Accurate."
                     ELSE "").
      DISPLAY STREAM R-STREAM
              SKIP(1)
              "Moving Portfolio of Agent:" AT 5 cFromAgt FORMAT "X(4)" "-" FORMAT "X" cFAgtName FORMAT "X(50)"
              "                 to Agent:" AT 5 cToAgt   FORMAT "X(4)" "-" FORMAT "X" cTAgtName FORMAT "X(50)" SKIP(1)
              "       Process Mode:" AT 5 (IF LL_ReportOnly THEN "REPORT ONLY" ELSE "UPDATE DONE") FORMAT "X(20)"
              "#Policies Processed:" AT 5 iRead FORMAT ">,>>>,>>9" SKIP
              "#Policies   Updated:" AT 5 iDone FORMAT ">,>>>,>>9" SKIP
              "#O/S Rec. Processed:" AT 5 iUnpaidRead FORMAT ">,>>>,>>9" SKIP
              "#O/S Rec.   Updated:" AT 5 iUnpaidDone FORMAT ">,>>>,>>9" SKIP(1)
              LC_Work AT 5 FORMAT "X(100)"
         WITH FRAME R-RESULT NO-LABELS DOWN STREAM-IO WIDTH 240.
      OUTPUT STREAM R-STREAM CLOSE.
      B_Print:SENSITIVE = yes.
   END.
   HIDE REP-MSG1 REP-MSG2 IN FRAME MAIN-FRAME.
   LL_IsRunning = no.
   IF iRead > 0 THEN DO:
      IF iRead = iDone THEN
         cResult = "- ALL Policies Processed were Changed.".
      ELSE
         ASSIGN LI_Work = iRead - iDone
                cResult = "- " + TRIM(STRING(LI_Work,">>,>>>,>>9")) + " Policies were Not Updated!".
   END.
   IF iUnpaidRead > 0 THEN DO:
      IF iUnpaidRead = iUnpaidDone THEN
         cResult = cResult + chr(10) +
                   "- ALL Outstanding Records Processed were Changed.".
      ELSE
         ASSIGN LI_Work = iUnpaidRead - iUnpaidDone
                cResult = cResult + chr(10) +
                          "- " + TRIM(STRING(LI_Work,">>,>>>,>>9")) + " Outstanding Records were Not Updated!".
   END.
   LC_Work = "Normal End of Changing Portfolio of Agent: " + cFromAgt + " - " +
                    REPLACE(cFAgtName, ",", " ") + " To Agent: " + cToAgt + " - " +
                    REPLACE(cTAgtName, ",", " ") + 
                    (IF LL_ReportOnly 
                        THEN " (REPORT ONLY)"
                        ELSE (IF LL_GenReport 
                                 THEN " (REPORT GENERATED)"
                                 ELSE " (NO REPORT GENERATED")) + chr(10) +
             cResult.
   RUN DBSysLog IN DQ-LIB1 ("U/W", "AgtMove", 77, LC_Work).
   DISPLAY cResult WITH FRAME MAIN-FRAME.
   IF LL_ReportOnly THEN DO:
      ENABLE cFromAgt cToAgt cIntroduction RB_Option LL_GenReport LL_ReportOnly
         WITH FRAME MAIN-FRAME.
      IF LL_ReportOnly THEN 
         DISABLE LL_GenReport WITH FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangePolicy MAIN-FRAME 
PROCEDURE ChangePolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER iPolSerNo   AS INT  NO-UNDO.
DEF OUTPUT PARAMETER iOSRRead    AS INT  NO-UNDO.
DEF OUTPUT PARAMETER iOSRDone    AS INT  NO-UNDO.
ASSIGN iOSRRead = 0
       iOSRDone = 0.
ONE-POLICY:
DO TRANSACTION
   ON ERROR  UNDO ONE-POLICY, RETURN "ERROR"
   ON ENDKEY UNDO ONE-POLICY, RETURN "ERROR"
   ON STOP   UNDO ONE-POLICY, RETURN "ERROR"
   ON QUIT   UNDO ONE-POLICY, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = iPolSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN UNDO ONE-POLICY, RETURN "ERROR".
   FIND FIRST PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
   IF NOT AVAIL PRODUCT THEN UNDO ONE-POLICY, RETURN "ERROR".
   FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                  AND PRODSTR.Str_No  = ims.POLCOM.Str_No NO-LOCK NO-ERROR.
   IF NOT AVAIL PRODSTR THEN UNDO ONE-POLICY, RETURN "ERROR".
   ASSIGN cFromLevel = B-Polcom.Level.
   ASSIGN cFromType  = B-POLCOM.Agt_Type.
   ASSIGN LC_AGENTLEVEL = "1".
   FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = cToAgt
                       AND AGTPYR.Pyr_ID   = PRODSTR.Pyr_ID
                       AND AGTPYR.Is_Active NO-LOCK NO-ERROR.
/* CANCEL BY CK ON 16/11/2004  IF NOT AVAILABLE AGTPYR THEN UNDO ONE-POLICY, RETURN "ERROR".*/
   IF AVAILABLE AGTPYR THEN ASSIGN LC_AGENTLEVEL = AGTPYR.Level.
   IF B-POLCOM.Agt_Code = cToAgt 
                AND B-POLCOM.Agt_Area = cToArea
                AND B-POLCOM.Agt_Type = cToType
                AND B-POLCOM.Level    = LC_AGENTLEVEL THEN NEXT.
   DO i = 1 TO 2:
      cPrmStatus = ENTRY(i, "U,W").
      FOR EACH UNPAID WHERE UNPAID.Prm_Status = cPrmStatus
                        AND UNPAID.Product    = B-POLCOM.Product
                        AND UNPAID.Policy_No  = B-POLCOM.Policy_No NO-LOCK:
          IF UNPAID.Agt_Code <> cFromAgt THEN NEXT.
          iOSRRead = iOSRRead + 1.
          FIND B-UNPAID WHERE RECID(B-UNPAID) = RECID(UNPAID) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-UNPAID THEN UNDO ONE-POLICY, RETURN "ERROR".
          IF NOT LL_ReportOnly THEN DO:
             ASSIGN B-UNPAID.Agt_Code = cToAgt.
           /*  IF B-UNPAID.PIN = iFromPIN THEN 
                B-UNPAID.PIN = iToPIN.   Stopped by E.Bitar on 19/01/2006  */
             IF INDEX(B-UNPAID.Col_Code, cFromAgt) > 0 THEN DO:
                B-UNPAID.Col_Code = REPLACE(B-UNPAID.Col_Code, cFromAgt, cToAgt).
             END.
             IF INDEX(B-UNPAID.CollectorCode, cFromAgt) > 0 THEN DO:
                B-UNPAID.CollectorCode = REPLACE(B-UNPAID.CollectorCode, cFromAgt, cToAgt).
             END.
          END.
          IF B-UNPAID.ReferCode = "POL#" OR
             B-UNPAID.ReferCode = "REF#" THEN DO:
             FIND SUBFYL WHERE SUBFYL.Sub_SerNo = B-UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE SUBFYL THEN UNDO ONE-POLICY, RETURN "ERROR".
             IF NOT LL_ReportOnly THEN DO:
                ASSIGN SUBFYL.Agt_Code = cToAgt.
                IF SUBFYL.Who_Pays = "A" AND
                   SUBFYL.PIN <> SUBFYL.Acc_PIN AND /*TO MAKE SURE THAT PolicyHolder is not the Agent on 19/01/2006*/ 
                   SUBFYL.Acc_PIN = iFromPIN THEN
                   ASSIGN SUBFYL.Acc_PIN = iToPIN
                          B-UNPAID.PIN   = iToPIN. /*Added by E.Bitar on 19/01/2006*/
             END.
             FIND SUBFYL WHERE SUBFYL.Sub_SerNo = B-UNPAID.SerialNo NO-LOCK NO-ERROR.
          END.
          FIND B-UNPAID WHERE RECID(B-UNPAID) = RECID(UNPAID) NO-LOCK NO-ERROR.
          iOSRDone = iOSRDone + 1.
      END.
      LC_change = "Y".
      IF NOT LL_ReportOnly THEN DO:
         ASSIGN B-POLCOM.Agt_Code = cToAgt
                B-POLCOM.Agt_Area = cToArea
                B-POLCOM.Agt_Type = cToType
                B-POLCOM.Level    = LC_AGENTLEVEL.
         IF INDEX(B-POLCOM.Col_Code, cFromAgt) > 0 THEN DO:
            B-POLCOM.Col_Code = REPLACE(B-POLCOM.Col_Code, cFromAgt, cToAgt).
         END.
         IF B-POLCOM.Who_Pays = "A" AND B-POLCOM.Acc_PIN <> B-POLCOM.PIN THEN DO:  /*TO MAKE SURE THAT PolicyHolder is not the Agent on 19/01/2006*/ 
            IF B-POLCOM.Acc_PIN = iFromPIN THEN
               B-POLCOM.Acc_PIN = iToPIN.
            IF B-POLCOM.Pay_Mode <> "C" THEN
               ASSIGN B-POLCOM.Pay_Mode = "C"
                      B-POLCOM.CC_Seq = 0
                      B-POLCOM.Acc_PIN_Seq = 0.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY RB_Option LL_ReportOnly LL_GenReport cFromAgt cToAgt cIntroduction 
          cFAgtName cTAgtName 
      WITH FRAME MAIN-FRAME.
  ENABLE RB_Option LL_ReportOnly cFromAgt cToAgt cIntroduction B_Close 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_IsRunning = no
          cIntro = 
              "- This process will not change the Old Agent Code on the " +
              "Subscription History Records, or the             Already Paid Outstanding," + chr(10) + 
              "- Outstanding (Paid/Waiting) Subscription Records will be changed " + 
              "to reflect to New Agent," + chr(10) +
              "- The Old Agent Code will still Exist in the Agents Table " +
    /*MODIFY BY CK ON 16/11/2004          "- The Old Agent Code will still Exist in the Agents Table, but " +
              "it will be Flagged as Stopped," + */ chr(10) +
              "- Commission Rates will Not be Affected," + chr(10) +
              "- Policies with In A/c Payment will be Made Cash/Check."
          cIntroduction = "ATTENTION!   USE WITH CARE" + chr(10) + cIntro.
   CASE GC_CoDir:
 /*MODIFY BY CK ON 16/11/2004       WHEN "SNA"   THEN LC_AgtTypes = "M,D".*/
        WHEN "SNA"   THEN LC_AgtTypes = "M,D,B,K,M,O,P,R".
        WHEN "NISR"  THEN LC_AgtTypes = "M,D,S".
        WHEN "AROPE" THEN LC_AgtTypes = "M,D".
        WHEN "ADIR"  THEN LC_AgtTypes = "M,D".
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetIntroduction MAIN-FRAME 
PROCEDURE SetIntroduction :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_ReportOnly THEN DO:
      ASSIGN LL_GenReport = yes
             LL_GenReport:SCREEN-VALUE = "yes"
             LL_GenReport:SENSITIVE = no
             cIntroduction = "WARNING! ONLY A REPORT WILL BE GENERATED" + chr(10) + chr(10) + 
                             (IF RB_Option = 1 
                                 THEN "- ONLY IN FORCE Policies will be Changed,"
                                 ELSE "- A L L  POLICIES will be Changed,") + chr(10) +
                             cIntro
             cIntroduction:BGCOLOR = 1
             cIntroduction:FGCOLOR = 14.
   END.
   ELSE DO:
      ASSIGN LL_GenReport:SENSITIVE = yes
             cIntroduction = "WARNING! CHANGES WILL BE COMMITTED" + chr(10) + chr(10) + 
                             (IF RB_Option = 1 
                                 THEN "- ONLY IN FORCE Policies will be Changed,"
                                 ELSE "- A L L  POLICIES will be Changed,") + chr(10) +
                             (IF LL_GenReport 
                                 THEN "- A Report will be Printed,"
                                 ELSE "- A Report WILL NOT BE Printed,") + chr(10) +
                             cIntro
             cIntroduction:BGCOLOR = 12
             cIntroduction:FGCOLOR = 15.
   END.
   DISPLAY cIntroduction WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}.
   FIND AGENTS WHERE AGENTS.Agt_Code = cFromAgt NO-LOCK NO-ERROR.
   IF NOT AVAILABLE AGENTS THEN RETURN "ERROR".
   iFromPIN = AGENTS.PIN.
   FIND AGENTS WHERE AGENTS.Agt_Code = cToAgt   NO-LOCK NO-ERROR.
   IF NOT AVAILABLE AGENTS THEN RETURN "ERROR".
   ASSIGN iToPIN  = AGENTS.PIN
          cToArea = AGENTS.Agt_Area 
          cToType = AGENTS.Agt_Type.
   IF LOOKUP(AGENTS.Agt_Type, LC_AgtTypes) = 0 THEN DO:
      MESSAGE "Agent:" cToAgt "has an Invalid Type!" SKIP(1)
              "Valid Types [" LC_AgtTypes "]" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ENABLE B_Run WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

