&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Events.w
  Description:  Help on Claim Events
   Parameters:  
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    EVENTS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\re\Events.w
&SCOPED-DEFINE MAIN-TABLE       EVENTS
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(EVENTS.EventNo))
&SCOPED-DEFINE MAIN-DESC        REPLACE(SUBSTR(EVENTS.EvtDesc,1,50), ",", " ")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE EVENTS.EvtDesc CONTAINS LC_LookFor
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        True

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_LookFor AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES EVENTS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW SUBSTR(EVENTS.EvtDesc,1,50) ~
EVENTS.EventNo EVENTS.EvtDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH EVENTS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW EVENTS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW EVENTS


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_Search ~
Bn_Search HELP-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LC_Search LC_Editor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header 
&Scoped-define List-2 LC_Search Bn_Search 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Search 
     LABEL "&Search":L 
     SIZE 13 BY 1.1 TOOLTIP "Start Searching"
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 84.8 BY 5 TOOLTIP "Event Description"
     BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL " Claim Events / Catastrophies" 
     VIEW-AS FILL-IN 
     SIZE 42 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Search AS CHARACTER FORMAT "X(256)":U 
     LABEL "Search &For" 
     VIEW-AS FILL-IN 
     SIZE 57 BY 1.14
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      EVENTS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      SUBSTR(EVENTS.EvtDesc,1,50) COLUMN-LABEL " Description" FORMAT " X(50)"
            COLUMN-FONT 4
      EVENTS.EventNo COLUMN-LABEL "Event Serial#"
      EVENTS.EvtDate COLUMN-LABEL " Occured on"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 84.8 BY 7.91
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Coverage".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.19 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.19 COL 7.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 12.8
     B_Help AT ROW 1.19 COL 81 HELP
          "Help"
     LC_Header AT ROW 1.29 COL 27 COLON-ALIGNED NO-LABEL
     LC_Search AT ROW 2.71 COL 13.2 COLON-ALIGNED HELP
          "Enter Tokens of Claim Events to search for and press <Enter>" DEBLANK 
     Bn_Search AT ROW 2.76 COL 73.6 HELP
          "Search for entered tokens"
     HELP-BRW AT ROW 4 COL 1.8
     LC_Editor AT ROW 12.05 COL 1.8 HELP
          "Notes about Risk (Press Mouse Right-Click for Options)" NO-LABEL
     EVENTS.StatusCode AT ROW 17.14 COL 63.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Pending", "1":U,
"Ready to Process", "2":U,
"Processed", "3":U
          SIZE 23 BY 2.43 TOOLTIP "Events Status"
          FGCOLOR 4 FONT 4
     EVENTS.EvtCatastrophy AT ROW 17.19 COL 3.4
          VIEW-AS TOGGLE-BOX
          SIZE 20.8 BY .86
          FGCOLOR 12 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on Defined Claims Events / Catastrophies"
         COLUMN             = 24.2
         ROW                = 4.14
         HEIGHT             = 18.95
         WIDTH              = 117
         MAX-HEIGHT         = 18.95
         MAX-WIDTH          = 117
         VIRTUAL-HEIGHT     = 18.95
         VIRTUAL-WIDTH      = 117
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = no.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW Bn_Search HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Search IN FRAME HELP-FRAME
   2                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR TOGGLE-BOX EVENTS.EvtCatastrophy IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       EVENTS.EvtCatastrophy:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR EDITOR LC_Editor IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Editor:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Search IN FRAME HELP-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET EVENTS.StatusCode IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       EVENTS.StatusCode:HIDDEN IN FRAME HELP-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.EVENTS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"SUBSTR(EVENTS.EvtDesc,1,50)" " Description" " X(50)" ? ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.EVENTS.EventNo
"EventNo" "Event Serial#" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.EVENTS.EvtDate
"EvtDate" " Occured on" ? "date" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON ALT-S OF FRAME HELP-FRAME
DO:
   RUN EXE_QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Search HELP-WIN
ON CHOOSE OF Bn_Search IN FRAME HELP-FRAME /* Search */
DO:
   RUN EXE_QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  {help\FH-Cancl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_NEW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NEW HELP-WIN
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* New Unit */
DO:
  {help\FH-New.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
  APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME EVENTS.EvtCatastrophy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.EvtCatastrophy HELP-WIN
ON VALUE-CHANGED OF EVENTS.EvtCatastrophy IN FRAME HELP-FRAME /* Catastrophy */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
   {help\FH-Deflt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE EVENTS THEN DO:
      LC_Editor = EVENTS.EvtDesc.
      DISPLAY LC_Editor  EVENTS.StatusCode EVENTS.EvtCatastrophy
         WITH FRAME HELP-FRAME.
      ENABLE LC_Editor EVENTS.StatusCode EVENTS.EvtCatastrophy
        WITH FRAME HELP-FRAME.
   END.
   ELSE DO:
      HIDE LC_Editor EVENTS.StatusCode EVENTS.EvtCatastrophy
       IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Search HELP-WIN
ON END-ERROR OF LC_Search IN FRAME HELP-FRAME /* Search For */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Search HELP-WIN
ON LEAVE OF LC_Search IN FRAME HELP-FRAME /* Search For */
DO:
  Assign {&SELF-NAME}.
  IF {&SELF-NAME} = ? THEN {&SELF-NAME} = "".
  LC_LookFor = TRIM(LC_Search).
  RUN EXE_QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Search HELP-WIN
ON RETURN OF LC_Search IN FRAME HELP-FRAME /* Search For */
DO:
  APPLY "LEAVE" TO SELF.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME EVENTS.StatusCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.StatusCode HELP-WIN
ON VALUE-CHANGED OF EVENTS.StatusCode IN FRAME HELP-FRAME /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
Assign HELP-WIN:STATUS-AREA-FONT = 4
       LC_LookFor = ""
       LC_Search  = "".

{help\FH-MainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
  THEN DELETE WIDGET HELP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN _DEFAULT-ENABLE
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
  DISPLAY LC_Header LC_Search LC_Editor 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_Search Bn_Search HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EXE_QUERY HELP-WIN 
PROCEDURE EXE_QUERY :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_INDEX AS CHAR NO-UNDO.
DEF VAR LC_LIST  AS CHAR NO-UNDO.
DEF VAR I AS INT NO-UNDO.
DEF VAR J AS INT NO-UNDO.
DEF VAR LC_SOUND AS CHAR NO-UNDO.

DO WITH FRAME HELP-FRAME:
   ASSIGN LC_LookFor = LC_SEARCH
          LC_LookFor = REPLACE(LC_LookFor, " or ", " ^ ")
          LC_LookFor = REPLACE(LC_LookFor, " ou ", " ^ ")
          LC_LookFor = REPLACE(LC_LookFor, " and ", " & ")
          LC_LookFor = REPLACE(LC_LookFor, " et ", " & ").
   IF LC_LookFor <> "" THEN DO:
      OPEN QUERY HELP-BRW FOR EACH EVENTS
           WHERE EVENTS.EvtDesc CONTAINS LC_LookFor NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY HELP-BRW FOR EACH EVENTS NO-LOCK.
   END.
   IF AVAILABLE EVENTS THEN DO WITH FRAME HELP-FRAME:
      GET FIRST HELP-BRW.
      ASSIGN LR_RECID = RECID({&MAIN-TABLE}).
      REPOSITION HELP-BRW TO RECID LR_RECID.
   END.
   APPLY "ENTRY" TO HELP-BRW.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


