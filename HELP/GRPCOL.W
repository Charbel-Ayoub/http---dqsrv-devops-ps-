&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Grpcol.w
  Description:  Help on Column Headers descriptions
   Parameters:  
       Author:  Rana Saliba
      Created:  06/01/97 

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    GRPCOL
&SCOPED-DEFINE CALLED-BUTTON    Add
&SCOPED-DEFINE CALL-SEQUENCE    insur\group\Grpcol.w
&SCOPED-DEFINE MAIN-TABLE       GRPCOL
&SCOPED-DEFINE MAIN-KEY         STRING(GRPCOL.Col_No,">9")
&SCOPED-DEFINE MAIN-DESC        REPLACE(Col_Desc[1] + "\" + Col_Desc[2] + "\" + Col_Desc[3], ",", " ")
&SCOPED-DEFINE WHERE-CLAUSE     WHERE GRPCOL.Grp_SerNo = P_SerNo AND GRPCOL.Col_No > 0 AND GRPCOL.Col_Type = "1"
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_SerNo  AS INT INIT 1      NO-UNDO.
    DEF VAR P_NEW    AS LOG  INIT True  NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_SerNo  AS INT  NO-UNDO.
    DEF INPUT  PARAMETER P_NEW    AS LOG  NO-UNDO.          /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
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
&Scoped-define INTERNAL-TABLES GRPCOL

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW GRPCOL.Col_No GRPCOL.Col_Desc[1] ~
GRPCOL.Col_Desc[2] GRPCOL.Col_Desc[3] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH GRPCOL ~
      WHERE GRPCOL.Grp_SerNo = P_SerNo AND ~
GRPCOL.Col_No > 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW GRPCOL
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW GRPCOL


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-1 B_NEW B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS GRPCOL.Col_Desc[1] GRPCOL.Col_Desc[2] ~
GRPCOL.Col_Desc[3] 
&Scoped-Define DISPLAYED-OBJECTS LC_Group 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 GRPCOL.Col_Desc[1] GRPCOL.Col_Desc[2] ~
GRPCOL.Col_Desc[3] 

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
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Group AS CHARACTER FORMAT " X(256)":U 
     LABEL "Group" 
     VIEW-AS FILL-IN 
     SIZE 45 BY 1.05 TOOLTIP "Policy Holder"
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 18.4 BY 2.38
     BGCOLOR 7 FGCOLOR 0 .

DEFINE RECTANGLE RECT-91
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 18.4 BY 3.14
     BGCOLOR 15 FGCOLOR 0 .

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      GRPCOL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      GRPCOL.Col_No COLUMN-LABEL "Col#" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      GRPCOL.Col_Desc[1] COLUMN-LABEL "Line 1" COLUMN-FONT 4
      GRPCOL.Col_Desc[2] COLUMN-LABEL "Line 2" COLUMN-FONT 4
      GRPCOL.Col_Desc[3] COLUMN-LABEL "Line 3" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 57.4 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.24 COL 1.8 HELP
          "Add a New User"
     B_OK AT ROW 1.24 COL 7.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.24 COL 13
     B_Help AT ROW 1.24 COL 72.6 HELP
          "Help"
     LC_Group AT ROW 1.38 COL 25.4 COLON-ALIGNED
     HELP-BRW AT ROW 2.76 COL 1.8 HELP
          "Select One Column header and press Return"
     GRPCOL.Col_Desc[1] AT ROW 5.38 COL 58.6 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 16.8 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GRPCOL.Col_Desc[2] AT ROW 6.05 COL 58.6 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 16.8 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GRPCOL.Col_Desc[3] AT ROW 6.81 COL 58.6 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 16.8 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     " Bordereau" VIEW-AS TEXT
          SIZE 13.2 BY .67 AT ROW 3 COL 61.8
     RECT-91 AT ROW 7.48 COL 59.8
     " Data ..." VIEW-AS TEXT
          SIZE 12.4 BY .71 AT ROW 9.57 COL 60.8
          BGCOLOR 15 FONT 4
     " Data ..." VIEW-AS TEXT
          SIZE 12.4 BY .67 AT ROW 8.71 COL 60.8
          BGCOLOR 15 FONT 4
     " Data ..." VIEW-AS TEXT
          SIZE 12.4 BY .67 AT ROW 7.91 COL 60.8
          BGCOLOR 15 FONT 4
     RECT-1 AT ROW 5.14 COL 59.8
     "Description" VIEW-AS TEXT
          SIZE 12.4 BY .71 AT ROW 4.33 COL 62.6
          FGCOLOR 0 FONT 8
     "Column Header" VIEW-AS TEXT
          SIZE 17 BY .71 AT ROW 3.62 COL 60.4
          FGCOLOR 0 FONT 8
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
         TITLE              = "Help on Premiums Column Header"
         HEIGHT             = 12.57
         WIDTH              = 90.4
         MAX-HEIGHT         = 17.95
         MAX-WIDTH          = 103.6
         VIRTUAL-HEIGHT     = 17.95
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
/* BROWSE-TAB HELP-BRW LC_Group HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[1] IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[2] IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[3] IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Group IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-91 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.GRPCOL"
     _Options          = "NO-LOCK"
     _Where[1]         = "GRPCOL.Grp_SerNo = P_SerNo AND
GRPCOL.Col_No > 0"
     _FldNameList[1]   > ims.GRPCOL.Col_No
"GRPCOL.Col_No" "Col#" ? "integer" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.GRPCOL.Col_Desc[1]
"GRPCOL.Col_Desc[1]" "Line 1" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.GRPCOL.Col_Desc[2]
"GRPCOL.Col_Desc[2]" "Line 2" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.GRPCOL.Col_Desc[3]
"GRPCOL.Col_Desc[3]" "Line 3" ? "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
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
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
    IF AVAILABLE {&MAIN-TABLE} THEN
       DISPLAY Col_Desc[1] Col_Desc[2] Col_Desc[3]
          WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
FIND GROUPS WHERE GROUPS.Grp_SerNo = P_SerNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GROUPS THEN RETURN "ERROR".
FIND PERSONS OF GROUPS NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LC_Group = PERSONS.FirstName.

{help\DFHMainB.i}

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
  DISPLAY LC_Group 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE GRPCOL THEN 
    DISPLAY GRPCOL.Col_Desc[1] GRPCOL.Col_Desc[2] GRPCOL.Col_Desc[3] 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE RECT-1 B_NEW B_OK B_Cancel B_Help HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


