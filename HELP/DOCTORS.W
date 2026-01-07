&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Doctors.w
  Description:  Help on Contracted Doctors
   Parameters:  P_FILTER/INPUT    
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    DOCTORS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\misc\Doctors.w
&SCOPED-DEFINE MAIN-TABLE       DOCTORS
&SCOPED-DEFINE MAIN-KEY         STRING(DOCTORS.PIN,">>>>>>>9")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE MAIN-DESC        {incl\FullName.i}
&SCOPED-DEFINE WHERE-CLAUSE     NO-LOCK, EACH PERSONS OF DOCTORS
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
&Scoped-define INTERNAL-TABLES DOCTORS PERSONS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
(PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) ~
DOCTORS.PIN PERSONS.Prof_Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH DOCTORS NO-LOCK, ~
      EACH PERSONS OF DOCTORS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW DOCTORS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW DOCTORS


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS DOCTORS.Cur_Code DOCTORS.Consulting ~
DOCTORS.Consult_Fee DOCTORS.Consult_Per DOCTORS.Controlling ~
DOCTORS.Control_Fee DOCTORS.Control_Per 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LC_Profession LC_CurCode 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header LC_Profession DOCTORS.Cur_Code LC_CurCode ~
DOCTORS.Consulting DOCTORS.Consult_Fee DOCTORS.Consult_Per ~
DOCTORS.Controlling DOCTORS.Control_Fee DOCTORS.Control_Per 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Doctor"
     BGCOLOR 8 .

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "  Contracted Doctors" 
     VIEW-AS FILL-IN 
     SIZE 31 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Profession AS CHARACTER FORMAT "X(40)":U 
     LABEL "Speciality" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.2 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      DOCTORS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      (PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) COLUMN-LABEL "Doctor Name" FORMAT "x(45)"
            COLUMN-FONT 4
      DOCTORS.PIN COLUMN-LABEL "Doctor PIN" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      PERSONS.Prof_Code COLUMN-LABEL "Proff." COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 68.8 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Doctor".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 12.8
     B_Help AT ROW 1.19 COL 65.8 HELP
          "Help"
     LC_Header AT ROW 1.24 COL 19.4 COLON-ALIGNED NO-LABEL
     HELP-BRW AT ROW 2.62 COL 1.8
     LC_Profession AT ROW 11.52 COL 11.4 COLON-ALIGNED
     DOCTORS.Cur_Code AT ROW 12.62 COL 11.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 12.62 COL 22 COLON-ALIGNED NO-LABEL
     DOCTORS.Consulting AT ROW 13.71 COL 1.8
          LABEL "Consulting Physician"
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY 1.05
          FGCOLOR 9 FONT 4
     DOCTORS.Consult_Fee AT ROW 13.71 COL 22 COLON-ALIGNED
          LABEL "Fee"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     DOCTORS.Consult_Per AT ROW 13.71 COL 38.2 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "/Case", "C":U,
"/Month", "M":U,
"/Hour", "H":U
          SIZE 33 BY 1.05
          FGCOLOR 9 FONT 4
     DOCTORS.Controlling AT ROW 14.81 COL 1.8
          LABEL "Controlling Physician"
          VIEW-AS TOGGLE-BOX
          SIZE 13.8 BY 1.05
          FGCOLOR 9 FONT 4
     DOCTORS.Control_Fee AT ROW 14.81 COL 22 COLON-ALIGNED
          LABEL "Fee"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     DOCTORS.Control_Per AT ROW 14.81 COL 38.2 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "/Case", "C":U,
"Flat/Month", "M":U
          SIZE 26.8 BY 1.05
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
         TITLE              = "Help on Contracted Doctors"
         COLUMN             = 40.4
         ROW                = 2.48
         HEIGHT             = 15.24
         WIDTH              = 71.4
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
/* BROWSE-TAB HELP-BRW LC_Header HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR TOGGLE-BOX DOCTORS.Consulting IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN DOCTORS.Consult_Fee IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RADIO-SET DOCTORS.Consult_Per IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX DOCTORS.Controlling IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN DOCTORS.Control_Fee IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RADIO-SET DOCTORS.Control_Per IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN DOCTORS.Cur_Code IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Profession IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.DOCTORS,ims.PERSONS OF ims.DOCTORS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" ""  + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + PERSONS.Maiden + "")""))" "Doctor Name" "x(45)" ? ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.DOCTORS.PIN
"DOCTORS.PIN" "Doctor PIN" ? "integer" ? 4 4 ? ? ? no ?
     _FldNameList[3]   > ims.PERSONS.Prof_Code
"PERSONS.Prof_Code" "Proff." ? "integer" ? ? 4 ? ? ? no ?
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
   IF AVAILABLE DOCTORS THEN DO:
      RUN lib\GetCYDes.p(DOCTORS.Cur_Code, no, OUTPUT LC_WORK).
      ASSIGN LC_CurCode = ENTRY(1,LC_WORK).
      RUN lib\GetProf.p(PERSONS.Prof_Code, no, OUTPUT LC_WORK).
      ASSIGN LC_Profession = ENTRY(1,LC_WORK).
      DISPLAY DOCTORS.Consulting 
              DOCTORS.Consult_Fee 
              DOCTORS.Consult_Per 
              DOCTORS.Controlling 
              DOCTORS.Control_Fee 
              DOCTORS.Control_Per 
              DOCTORS.Cur_Code
              LC_CurCode
              LC_Profession
         WITH FRAME HELP-FRAME.
   END.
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
  DISPLAY LC_Header LC_Profession LC_CurCode 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE DOCTORS THEN 
    DISPLAY DOCTORS.Cur_Code DOCTORS.Consulting DOCTORS.Consult_Fee 
          DOCTORS.Consult_Per DOCTORS.Controlling DOCTORS.Control_Fee 
          DOCTORS.Control_Per 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


