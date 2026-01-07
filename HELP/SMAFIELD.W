&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\SMAFIELD.w
  Description:  Help on SMA Fields
   Parameters:  P_FILTER/INPUT    
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    SMAFIELD
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\smafield.w
&SCOPED-DEFINE MAIN-TABLE       SMAFIELD
&SCOPED-DEFINE MAIN-KEY         SMAFIELD.FieldID
&SCOPED-DEFINE MAIN-DESC        REPLACE(SMAFIELD.EngLabel, ",", " ")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE SMAFIELD.FieldID BEGINS LC_Lookup
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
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
&Scoped-define INTERNAL-TABLES SMAFIELD

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
(STRING (SMAFIELD.FieldID,"XXX-XXXX")) SMAFIELD.EngLabel 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH SMAFIELD ~
      WHERE SMAFIELD.FieldID BEGINS LC_LookUp NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW SMAFIELD
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW SMAFIELD


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_Lookup ~
HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS SMAFIELD.FieldType SMAFIELD.FieldFormat ~
SMAFIELD.Tbl_Name SMAFIELD.FieldLength SMAFIELD.GetSI 
&Scoped-Define DISPLAYED-OBJECTS LC_Lookup 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 SMAFIELD.FieldType SMAFIELD.FieldFormat ~
SMAFIELD.Tbl_Name SMAFIELD.FieldLength SMAFIELD.GetSI 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Field"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Lookup AS CHARACTER FORMAT "X(8)":U 
     LABEL "Show Fields &Starting with" 
     VIEW-AS FILL-IN 
     SIZE 13.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      SMAFIELD SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      (STRING (SMAFIELD.FieldID,"XXX-XXXX")) COLUMN-LABEL "Field ID" FORMAT "X(11)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      SMAFIELD.EngLabel COLUMN-LABEL "English Label" FORMAT "X(50)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 66.6 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Field".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.1 COL 1.4 HELP
          "Add a New User"
     B_OK AT ROW 1.1 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.1 COL 12.6
     B_Help AT ROW 1.1 COL 62.8 HELP
          "Help"
     LC_Lookup AT ROW 1.19 COL 46.8 COLON-ALIGNED HELP
          "Enter Starting of SMA Field ID, Leave Empty for ALL." DEBLANK  AUTO-RETURN 
     HELP-BRW AT ROW 2.52 COL 1.6
     SMAFIELD.FieldType AT ROW 11.33 COL 53.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Text", "T":U,
"Numeric", "N":U,
"Date", "D":U,
"Logical", "L":U,
"Code", "C":U,
"Long Text", "E":U,
"Header", "H":U,
"None", "V":U
          SIZE 13.8 BY 5.81
          FGCOLOR 9 FONT 4
     SMAFIELD.FieldFormat AT ROW 11.38 COL 9 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 40.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SMAFIELD.Tbl_Name AT ROW 12.48 COL 9 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 35.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SMAFIELD.FieldLength AT ROW 13.62 COL 9 COLON-ALIGNED
          LABEL "Len" FORMAT ">>>,>>>"
          VIEW-AS FILL-IN 
          SIZE 13.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SMAFIELD.GetSI AT ROW 14.76 COL 11.2
          VIEW-AS TOGGLE-BOX
          SIZE 20.8 BY .95
          FGCOLOR 9 FONT 4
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
         TITLE              = "Help on Subject Matter Assured Fields"
         COLUMN             = 80.8
         ROW                = 1.76
         HEIGHT             = 16.38
         WIDTH              = 68.8
         MAX-HEIGHT         = 30.95
         MAX-WIDTH          = 159.8
         VIRTUAL-HEIGHT     = 30.95
         VIRTUAL-WIDTH      = 159.8
         RESIZE             = no
         SCROLL-BARS        = no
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
/* BROWSE-TAB HELP-BRW LC_Lookup HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN SMAFIELD.FieldFormat IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldLength IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RADIO-SET SMAFIELD.FieldType IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX SMAFIELD.GetSI IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SMAFIELD.Tbl_Name IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.SMAFIELD"
     _Options          = "NO-LOCK"
     _Where[1]         = "SMAFIELD.FieldID BEGINS LC_LookUp"
     _FldNameList[1]   > "_<CALC>"
"(STRING (SMAFIELD.FieldID,""XXX-XXXX""))" "Field ID" "X(11)" ? ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.SMAFIELD.EngLabel
"SMAFIELD.EngLabel" "English Label" "X(50)" "character" ? ? 4 ? ? ? no ?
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
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE SMAFIELD THEN DO:
      DISPLAY {&LIST-1}
         WITH FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Lookup
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Lookup HELP-WIN
ON LEAVE OF LC_Lookup IN FRAME HELP-FRAME /* Show Fields Starting with */
DO:
   ASSIGN LC_Lookup = CAPS(LC_Lookup:SCREEN-VALUE)
          LC_Lookup:SCREEN-VALUE = LC_Lookup.
   OPEN QUERY HELP-BRW 
          FOR EACH SMAFIELD {&WHERE-CLAUSE} NO-LOCK.
   IF AVAILABLE SMAFIELD THEN DO:
      GET FIRST HELP-BRW.
      REPOSITION HELP-BRW TO RECID RECID(SMAFIELD).
      APPLY "ENTRY" TO HELP-BRW.
   END.
   ELSE DO:
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Lookup HELP-WIN
ON RETURN OF LC_Lookup IN FRAME HELP-FRAME /* Show Fields Starting with */
DO:
   APPLY "LEAVE" TO SELF.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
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
  DISPLAY LC_Lookup 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE SMAFIELD THEN 
    DISPLAY SMAFIELD.FieldType SMAFIELD.FieldFormat SMAFIELD.Tbl_Name 
          SMAFIELD.FieldLength SMAFIELD.GetSI 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_Lookup HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


