&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\RIPRisk.w
  Description:  Help on R/I Path Risks
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    CLOFBUS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\clofbus.w
&SCOPED-DEFINE MAIN-TABLE       RIPTHRSK
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(RIPTHRSK.Risk_ID,"99"))
&SCOPED-DEFINE MAIN-DESC        REPLACE(RIPTHRSK.Descr, ",", " ")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE RIPTHRSK.Class_Code = P_Class AND RIPTHRSK.Path_Seq = P_PathSeq
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        True

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_Class   AS CHAR            NO-UNDO.            /* DNC */
    DEF VAR P_PathSeq AS INT             NO-UNDO.
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.            /* DNC */
    ASSIGN P_Class = "FG"
           P_PathSeq = 3.
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT  PARAMETER P_Class   AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_PathSeq AS INT  NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_LookFor AS CHAR INIT "C$" NO-UNDO.
DEF VAR LI_PathSeq AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES RIPTHRSK

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW RIPTHRSK.Risk_ID RIPTHRSK.Descr ~
RIPTHRSK.QS_Limit 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH RIPTHRSK ~
      WHERE RIPTHRSK.Class_Code = P_Class ~
 AND RIPTHRSK.Path_Seq = P_PathSeq NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW RIPTHRSK
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW RIPTHRSK


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS RIPTHRSK.Details RIPTHRSK.Exclusions 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES RIPTHRSK
&Scoped-define FIRST-ENABLED-TABLE RIPTHRSK
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS RIPTHRSK.Details RIPTHRSK.Exclusions 
&Scoped-Define DISPLAYED-OBJECTS LC_Scope Lc_ScopeName FILL-IN-4 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Scope Lc_ScopeName FILL-IN-4 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Add New Risk".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE FILL-IN-4 AS CHARACTER FORMAT "X(256)":U INITIAL " Risk Categories of" 
      VIEW-AS TEXT 
     SIZE 33.2 BY .81
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Scope AS CHARACTER FORMAT "X(9)":U 
     LABEL "R/I Path" 
     VIEW-AS FILL-IN 
     SIZE 13.2 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE Lc_ScopeName AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 74.4 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      RIPTHRSK SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      RIPTHRSK.Risk_ID COLUMN-LABEL "Risk" FORMAT " 99"
      RIPTHRSK.Descr FORMAT "X(66)"
      RIPTHRSK.QS_Limit COLUMN-LABEL "Quota-Share Limit"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 97.4 BY 10.43
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Risk".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.19 COL 1.8 HELP
          "Add a New User"
     B_OK AT ROW 1.19 COL 7.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 13
     B_Help AT ROW 1.19 COL 94.4 HELP
          "Help"
     LC_Scope AT ROW 2.76 COL 9.2 COLON-ALIGNED
     Lc_ScopeName AT ROW 2.76 COL 23 COLON-ALIGNED NO-LABEL
     HELP-BRW AT ROW 4 COL 2
     RIPTHRSK.Details AT ROW 14.62 COL 2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 49 BY 5.86 TOOLTIP "Treaty Risk Details"
          BGCOLOR 15 FGCOLOR 9 FONT 4
     RIPTHRSK.Exclusions AT ROW 14.62 COL 51.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 48.2 BY 5.86 TOOLTIP "Treaty Exclusions"
          BGCOLOR 15 FGCOLOR 12 FONT 4
     FILL-IN-4 AT ROW 1.38 COL 25 NO-LABEL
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
         TITLE              = "Help on R/I Path Risks"
         COLUMN             = 25.8
         ROW                = 2.52
         HEIGHT             = 19.67
         WIDTH              = 100.2
         MAX-HEIGHT         = 19.67
         MAX-WIDTH          = 112.2
         VIRTUAL-HEIGHT     = 19.67
         VIRTUAL-WIDTH      = 112.2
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
/* BROWSE-TAB HELP-BRW Lc_ScopeName HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

ASSIGN 
       RIPTHRSK.Details:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

ASSIGN 
       RIPTHRSK.Exclusions:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN FILL-IN-4 IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Scope IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Lc_ScopeName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.RIPTHRSK"
     _Options          = "NO-LOCK"
     _Where[1]         = "RIPTHRSK.Class_Code = P_Class
 AND RIPTHRSK.Path_Seq = P_PathSeq"
     _FldNameList[1]   > ims.RIPTHRSK.Risk_ID
"RIPTHRSK.Risk_ID" "Risk" " 99" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.RIPTHRSK.Descr
"RIPTHRSK.Descr" ? "X(66)" "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.RIPTHRSK.QS_Limit
"RIPTHRSK.QS_Limit" "Quota-Share Limit" ? "decimal" ? ? ? ? ? ? no ?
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
   IF AVAILABLE RIPTHRSK THEN DO:
      DISPLAY RIPTHRSK.Details RIPTHRSK.Exclusions
         WITH FRAME HELP-FRAME.
   END.
   ELSE DO:
      HIDE RIPTHRSK.Details RIPTHRSK.Exclusions
        IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
FIND RIPATH WHERE RIPATH.Class_Code = P_Class
              AND RIPATH.Path_Seq = P_PathSeq NO-LOCK NO-ERROR.
IF NOT AVAILABLE RIPATH THEN DO:
   MESSAGE "Could Not Find R/I Path:" P_Class "-" P_PathSeq
      VIEW-AS ALERT-BOX ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.
ASSIGN LC_ScopeName = RIPATH.RIPathName
       LC_Scope = P_Class + "-" + STRING(P_PathSeq,"999").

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
  DISPLAY LC_Scope Lc_ScopeName FILL-IN-4 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE RIPTHRSK THEN 
    DISPLAY RIPTHRSK.Details RIPTHRSK.Exclusions 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW RIPTHRSK.Details 
         RIPTHRSK.Exclusions 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


