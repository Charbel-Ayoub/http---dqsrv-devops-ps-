&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\GenCond.w
  Description:  Help on General COnditions
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    GENCOND
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\GenCond.w
&SCOPED-DEFINE MAIN-TABLE       GENCOND
&SCOPED-DEFINE MAIN-KEY         GENCOND.GCondRef
&SCOPED-DEFINE MAIN-DESC        REPLACE(GENCOND.EngName,",", " ")
&SCOPED-DEFINE WHERE-CLAUSE     WHERE GENCOND.RecType >= LC_FromType AND GENCOND.RecType <= LC_ToType
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT True  NO-UNDO.            /* DNC */
    DEF VAR P_TYPE   AS CHAR INIT  "A"  NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR INIT  "M"  NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW          AS LOG  NO-UNDO.    /* DNC */
    DEF INPUT  PARAMETER P_Type         AS CHAR NO-UNDO.    /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_FromType AS CHAR NO-UNDO.
DEF VAR LC_ToType   AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GENCOND

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW GENCOND.GCondRef GENCOND.EngName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH GENCOND ~
      WHERE GENCOND.RecType >= LC_FromType ~
 AND GENCOND.RecType <= LC_ToType NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH GENCOND ~
      WHERE GENCOND.RecType >= LC_FromType ~
 AND GENCOND.RecType <= LC_ToType NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW GENCOND
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW GENCOND


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_RecType ~
HELP-BRW LC_Choice LC_Details 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-2 LC_RecType LC_Choice LC_Details 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 FILL-IN-2 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Component"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Details AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 97.2 BY 3.67
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE FILL-IN-2 AS CHARACTER FORMAT "X(256)":U INITIAL "         Policy   Components" 
     VIEW-AS FILL-IN 
     SIZE 43.2 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Choice AS CHARACTER INITIAL "E" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "English", "E",
"French", "F",
"Arabic", "A",
"Notes", "N"
     SIZE 10.8 BY 3.52 TOOLTIP "Select"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RecType AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "General Condition", "0",
"Special Condition", "1",
"Special Clause", "2",
"Exclusion", "3",
"All", "A"
     SIZE 107.6 BY 1.05 TOOLTIP "Select Component type"
     FGCOLOR 4 FONT 4.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      GENCOND SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      GENCOND.GCondRef FORMAT "X(25)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      GENCOND.EngName COLUMN-LABEL "English Description" FORMAT "X(78)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 108.6 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Component".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.19 COL 1.4 HELP
          "Add a New User"
     B_OK AT ROW 1.19 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 12.6
     B_Help AT ROW 1.19 COL 104.6 HELP
          "Help"
     FILL-IN-2 AT ROW 1.29 COL 33.4 COLON-ALIGNED NO-LABEL
     LC_RecType AT ROW 2.67 COL 2 NO-LABEL
     HELP-BRW AT ROW 3.86 COL 1.6
     GENCOND.FrnName AT ROW 13.52 COL 11 COLON-ALIGNED
          LABEL "in French" FORMAT "X(100)"
          VIEW-AS FILL-IN 
          SIZE 97.2 BY 1.05
          FGCOLOR 1 FONT 4
     GENCOND.ArbName AT ROW 14.62 COL 11 COLON-ALIGNED
          LABEL "in Arabic" FORMAT "X(100)"
          VIEW-AS FILL-IN 
          SIZE 97.2 BY 1.05
          FGCOLOR 1 FONT 4
     LC_Choice AT ROW 15.86 COL 1.8 HELP
          "Select Option" NO-LABEL
     LC_Details AT ROW 15.86 COL 13 NO-LABEL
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
         TITLE              = "Help on Policy Components"
         HEIGHT             = 18.76
         WIDTH              = 110
         MAX-HEIGHT         = 19.43
         MAX-WIDTH          = 110
         VIRTUAL-HEIGHT     = 19.43
         VIRTUAL-WIDTH      = 110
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW LC_RecType HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN GENCOND.ArbName IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       GENCOND.ArbName:HIDDEN IN FRAME HELP-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN FILL-IN-2 IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GENCOND.FrnName IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       GENCOND.FrnName:HIDDEN IN FRAME HELP-FRAME           = TRUE.

ASSIGN 
       LC_Details:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.GENCOND"
     _Options          = "NO-LOCK"
     _Where[1]         = "GENCOND.RecType >= LC_FromType
 AND GENCOND.RecType <= LC_ToType"
     _FldNameList[1]   > ims.GENCOND.GCondRef
"GENCOND.GCondRef" ? "X(25)" "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.GENCOND.EngName
"GENCOND.EngName" "English Description" "X(78)" "character" ? ? 4 ? ? ? no "" no no ? yes no no "U" "" ""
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
  LC_Rectype:SENSITIVE = (P_Type = "A").
  {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE GENCOND THEN DO:
      CASE LC_Choice:
           WHEN "E" THEN ASSIGN LC_Details = GENCOND.EngDetails
                                LC_Details:TOOLTIP = "English Details".
           WHEN "F" THEN ASSIGN LC_Details = GENCOND.FrnDetails
                                LC_Details:TOOLTIP = "French Details".
           WHEN "A" THEN ASSIGN LC_Details = GENCOND.ArbDetails
                                LC_Details:TOOLTIP = "Arabic Details".
           WHEN "N" THEN ASSIGN LC_Details = GENCOND.GCondNotes
                                LC_Details:TOOLTIP = "U/Writer Notes".
      END.
      DISPLAY LC_Details GENCOND.ArbName GENCOND.FrnName
         WITH FRAME HELP-FRAME.
   END.
   ELSE DO:
      HIDE LC_Choice LC_Details GENCOND.ArbName GENCOND.FrnName IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Choice HELP-WIN
ON VALUE-CHANGED OF LC_Choice IN FRAME HELP-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_RecType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_RecType HELP-WIN
ON VALUE-CHANGED OF LC_RecType IN FRAME HELP-FRAME
DO:
   ASSIGN LC_RecType.
   IF LC_RecType = "A" 
      THEN ASSIGN LC_FromType = "0"
                  LC_ToType   = "9".
      ELSE ASSIGN LC_FromType = LC_RecType
                  LC_ToType   = LC_RecType.
   OPEN QUERY HELP-BRW 
          FOR EACH {&MAIN-TABLE}
              {&WHERE-CLAUSE}
                NO-LOCK.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
IF P_Type = "A" 
   THEN ASSIGN LC_FromType = "0"
               LC_ToType   = "9"
               LC_RecType  = "A".
   ELSE ASSIGN LC_FromType = P_Type
               LC_ToType   = P_Type
               LC_RecType  = P_Type.

{help\FH-MainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN  _DEFAULT-ENABLE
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
  DISPLAY FILL-IN-2 LC_RecType LC_Choice LC_Details 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_RecType HELP-BRW LC_Choice LC_Details 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

