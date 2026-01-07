&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\ripath.w
  Description:  Help on R/I Header Path Code (Class + Seq)
        Notes:  Path_Type   = "2" (Header) AND
                Path_Status = "0" (Pending) since Only at Creation of R/I Path
                                  we're allowed to Link Header with Child.
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    RIPATH
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\re\ripath.w
&SCOPED-DEFINE MAIN-TABLE       RIPATH
&SCOPED-DEFINE MAIN-KEY         LC_RIPath
&SCOPED-DEFINE MAIN-DESC        RIPATH.HeaderName
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE RIPATH.PathType = "2" AND RIPATH.Path_Status <= "4" NO-LOCK, EACH CLOFBUS OF RIPATH NO-LOCK,~
    EACH CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT True  NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */
DEF VAR LC_RIPath     AS CHAR   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES RIPATH CLOFBUS CURRENCY

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
RIPATH.Class_Code +  "-"  +  STRING (RIPATH.Path_Seq, "999" ) ~
RIPATH.HeaderName CURRENCY.Cur_Short RIPATH.Path_Date RIPATH.Und_Year 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH RIPATH ~
      WHERE RIPATH.PathType = "2" ~
 AND RIPATH.Path_Status <= "4" NO-LOCK, ~
      EACH CLOFBUS OF RIPATH NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW RIPATH CLOFBUS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW RIPATH


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS RIPATH.RIPathName RIPATH.Quota_Share ~
RIPATH.Surplus[1] RIPATH.Facob_Mode[1] RIPATH.Surplus[2] ~
RIPATH.Facob_Mode[2] RIPATH.Surplus[3] RIPATH.Facob_Mode[3] 
&Scoped-Define DISPLAYED-OBJECTS LC_Header 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header RIPATH.Quota_Share RIPATH.Surplus[1] ~
RIPATH.Facob_Mode[1] RIPATH.Surplus[2] RIPATH.Facob_Mode[2] ~
RIPATH.Surplus[3] RIPATH.Facob_Mode[3] 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Path"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL " Reinsurance Header Paths" 
     VIEW-AS FILL-IN 
     SIZE 38.6 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      RIPATH, 
      CLOFBUS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      RIPATH.Class_Code +  "-"  +  STRING (RIPATH.Path_Seq, "999" ) COLUMN-LABEL "R/I Path" FORMAT "X(10)"
            COLUMN-FGCOLOR 4
      RIPATH.HeaderName COLUMN-LABEL "R/I Path Header Name" COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL "C /  Y" FORMAT "X(7)" COLUMN-FONT 4
      RIPATH.Path_Date COLUMN-LABEL "  Effective"
      RIPATH.Und_Year
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 93.4 BY 8.67
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select R/I Path".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.4 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 12.8
     B_Help AT ROW 1.14 COL 89.4 HELP
          "Help"
     LC_Header AT ROW 1.19 COL 25.4 COLON-ALIGNED NO-LABEL
     HELP-BRW AT ROW 2.62 COL 1.4
     RIPATH.RIPathName AT ROW 11.43 COL 13.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 79.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     RIPATH.Quota_Share AT ROW 12.52 COL 2.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .81
          FGCOLOR 4 FONT 4
     RIPATH.Surplus[1] AT ROW 12.52 COL 32.4 COLON-ALIGNED
          LABEL "Surplus 1"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Facob_Mode[1] AT ROW 12.57 COL 44.4
          LABEL "FACOB 1"
          VIEW-AS TOGGLE-BOX
          SIZE 13.8 BY .81
          FGCOLOR 4 FONT 4
     RIPATH.Surplus[2] AT ROW 13.62 COL 32.4 COLON-ALIGNED
          LABEL "Surplus 2"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Facob_Mode[2] AT ROW 13.62 COL 44.4
          LABEL "FACOB 2"
          VIEW-AS TOGGLE-BOX
          SIZE 13.2 BY .81
          FGCOLOR 4 FONT 4
     RIPATH.Surplus[3] AT ROW 14.71 COL 32.4 COLON-ALIGNED
          LABEL "Surplus 3"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Facob_Mode[3] AT ROW 14.81 COL 44.4
          LABEL "FACOB 3"
          VIEW-AS TOGGLE-BOX
          SIZE 13.4 BY .81
          FGCOLOR 4 FONT 4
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
         TITLE              = "Help on Reinsurance Path"
         COLUMN             = 36.6
         ROW                = 2
         HEIGHT             = 14.91
         WIDTH              = 109.2
         MAX-HEIGHT         = 17.95
         MAX-WIDTH          = 113.4
         VIRTUAL-HEIGHT     = 17.95
         VIRTUAL-WIDTH      = 113.4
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

/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[1] IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[2] IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[3] IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Quota_Share IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN RIPATH.RIPathName IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[1] IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[2] IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[3] IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.RIPATH,ims.CLOFBUS OF ims.RIPATH,ims.CURRENCY WHERE ims.RIPATH ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "RIPATH.PathType = ""2""
 AND RIPATH.Path_Status <= ""4"""
     _JoinCode[3]      = "CURRENCY.Cur_Code = RIPATH.Path_Cur"
     _FldNameList[1]   > "_<CALC>"
"RIPATH.Class_Code +  ""-""  +  STRING (RIPATH.Path_Seq, ""999"" )" "R/I Path" "X(10)" ? ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.RIPATH.HeaderName
"RIPATH.HeaderName" "R/I Path Header Name" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C /  Y" "X(7)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.RIPATH.Path_Date
"RIPATH.Path_Date" "  Effective" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[5]   = ims.RIPATH.Und_Year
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
  ASSIGN Facob_Mode[1]:SENSITIVE = no
         Facob_Mode[2]:SENSITIVE = no
         Facob_Mode[3]:SENSITIVE = no
         Quota_Share:SENSITIVE   = no
         RIPATH.Surplus[1]:SENSITIVE = no
         RIPATH.Surplus[2]:SENSITIVE = no
         RIPATH.Surplus[3]:SENSITIVE = no.
  {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
  IF AVAILABLE RIPATH THEN DO:
     IF LENGTH(RIPATH.Class_Code) < 3 THEN
        ASSIGN LI_Work   = 3 - LENGTH(RIPATH.Class_Code)
               LC_RIPath = RIPATH.Class_Code + 
                           FILL(" ", LI_Work) +
                           string(RIPATH.Path_Seq,"999").
     ELSE
        ASSIGN LC_RIPath = RIPATH.Class_Code + 
                            string(RIPATH.Path_Seq,"999").
     
     DISPLAY {&LIST-1} RIPATH.RIPathName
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
  DISPLAY LC_Header 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.RIPathName RIPATH.Quota_Share RIPATH.Surplus[1] 
          RIPATH.Facob_Mode[1] RIPATH.Surplus[2] RIPATH.Facob_Mode[2] 
          RIPATH.Surplus[3] RIPATH.Facob_Mode[3] 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


