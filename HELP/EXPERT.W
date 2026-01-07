&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Expert.w
  Description:  Help on Insurance Experts
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    EXPERT
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\misc\Expert.w
&SCOPED-DEFINE MAIN-TABLE       EXPERT
&SCOPED-DEFINE MAIN-KEY         Trim(STRING(EXPERT.PIN,">>>>>>>9"))
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE MAIN-DESC        {incl\FullName.i}
&SCOPED-DEFINE WHERE-CLAUSE     WHERE EXPERT.Br_Code = P_Branch NO-LOCK, EACH PERSONS OF EXPERT 
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_Branch AS CHAR INIT "M"   NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG  NO-UNDO.                   /* DNC */
    DEF INPUT  PARAMETER P_Branch AS CHAR NO-UNDO.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES EXPERT PERSONS BRANCH

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW EXPERT.PIN ~
(PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  IF (PERSONS.Maiden <>  "" ) THEN (" (" + PERSONS.Maiden + ")") ELSE ("")) ~
(IF (EXPERT.StatusCode =  "S" ) THEN ("Stopped") ELSE ("")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH EXPERT ~
      WHERE EXPERT.Br_Code = P_Branch ~
 NO-LOCK, ~
      EACH PERSONS OF EXPERT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW EXPERT PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW EXPERT


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-HELP-FRAME BRANCH.Eng_Desc 
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}
&Scoped-define OPEN-QUERY-HELP-FRAME OPEN QUERY HELP-FRAME FOR EACH BRANCH SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-FRAME BRANCH
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-FRAME BRANCH


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS EXPERT.ExpNotes 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES EXPERT
&Scoped-define FIRST-ENABLED-TABLE EXPERT
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS BRANCH.Eng_Desc EXPERT.ExpNotes ~
EXPERT.StartingDate EXPERT.StatusDate 
&Scoped-Define DISPLAYED-OBJECTS LC_Header 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header BRANCH.Eng_Desc 
&Scoped-define List-6 EXPERT.ExpNotes EXPERT.StartingDate EXPERT.StatusDate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Insurance Expert"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT " X(256)":U INITIAL "  Insurance Experts" 
     VIEW-AS FILL-IN 
     SIZE 28.8 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      EXPERT, 
      PERSONS SCROLLING.

DEFINE QUERY HELP-FRAME FOR 
      BRANCH SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      EXPERT.PIN COLUMN-LABEL "Expert PIN" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      (PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  IF (PERSONS.Maiden <>  "" ) THEN (" (" + PERSONS.Maiden + ")") ELSE ("")) COLUMN-LABEL "Expert Name" FORMAT "X(65)"
            COLUMN-FONT 4
      (IF (EXPERT.StatusCode =  "S" ) THEN ("Stopped") ELSE ("")) COLUMN-LABEL "Status" FORMAT "X(9)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 91.6 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Insurance Expert".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.1 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.1 COL 7.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.1 COL 12.8
     LC_Header AT ROW 1.14 COL 31.6 COLON-ALIGNED NO-LABEL
     B_Help AT ROW 1.14 COL 87.8 HELP
          "Help"
     BRANCH.Eng_Desc AT ROW 2.52 COL 13.2 COLON-ALIGNED
          LABEL "For Branch" FORMAT " X(70)"
          VIEW-AS FILL-IN 
          SIZE 78.2 BY 1 TOOLTIP "Insurance Branch"
          BGCOLOR 1 FGCOLOR 14 FONT 4
     HELP-BRW AT ROW 3.67 COL 1.8 HELP
          "Available Experts"
     EXPERT.ExpNotes AT ROW 10.76 COL 8.8 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 84.6 BY 3.57 TOOLTIP "Notes about Selected Expert"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     EXPERT.StartingDate AT ROW 14.43 COL 6.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     EXPERT.StatusDate AT ROW 14.43 COL 77.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     "Notes:" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 10.76 COL 1.8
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
         TITLE              = "Help on Insurance Experts"
         COLUMN             = 25.4
         ROW                = 2.71
         HEIGHT             = 15
         WIDTH              = 93.8
         MAX-HEIGHT         = 18.24
         MAX-WIDTH          = 103.6
         VIRTUAL-HEIGHT     = 18.24
         VIRTUAL-WIDTH      = 103.6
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
/* BROWSE-TAB HELP-BRW Eng_Desc HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN BRANCH.Eng_Desc IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR EDITOR EXPERT.ExpNotes IN FRAME HELP-FRAME
   6                                                                    */
ASSIGN 
       EXPERT.ExpNotes:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN EXPERT.StartingDate IN FRAME HELP-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN EXPERT.StatusDate IN FRAME HELP-FRAME
   NO-ENABLE 6                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.EXPERT,ims.PERSONS OF ims.EXPERT"
     _Options          = "NO-LOCK"
     _Where[1]         = "EXPERT.Br_Code = P_Branch
"
     _FldNameList[1]   > ims.EXPERT.PIN
"EXPERT.PIN" "Expert PIN" ? "integer" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" ""  + PERSONS.Family +  IF (PERSONS.Maiden <>  """" ) THEN ("" ("" + PERSONS.Maiden + "")"") ELSE (""""))" "Expert Name" "X(65)" ? ? ? 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"(IF (EXPERT.StatusCode =  ""S"" ) THEN (""Stopped"") ELSE (""""))" "Status" "X(9)" ? ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME HELP-FRAME
/* Query rebuild information for FRAME HELP-FRAME
     _TblList          = "ims.BRANCH"
     _Query            is OPENED
*/  /* FRAME HELP-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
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
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
   {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE EXPERT THEN DO:
      HELP-BRW:TOOLTIP = "Defined Experts for " + BRANCH.Eng_Desc.
      DISPLAY {&LIST-6}
         WITH FRAME {&FRAME-NAME}.
   END.
   ELSE DO:
      HELP-BRW:TOOLTIP = "No Experts Defined for " + BRANCH.Eng_Desc.
      HIDE {&LIST-6}
         IN FRAME {&FRAME-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
FIND BRANCH WHERE BRANCH.Br_Code = P_Branch NO-LOCK NO-ERROR.
IF NOT AVAILABLE BRANCH THEN RETURN "ERROR".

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

  {&OPEN-QUERY-HELP-FRAME}
  GET FIRST HELP-FRAME.
  DISPLAY LC_Header 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE BRANCH THEN 
    DISPLAY BRANCH.Eng_Desc 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE EXPERT THEN 
    DISPLAY EXPERT.ExpNotes EXPERT.StartingDate EXPERT.StatusDate 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW EXPERT.ExpNotes 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


