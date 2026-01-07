&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\reports.w
  Description:  Select Report from REPORTS Table
   Parameters:  none
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    REPORTS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    util\reports.w
&SCOPED-DEFINE MAIN-TABLE       REPORTS
&SCOPED-DEFINE MAIN-KEY         REPORTS.Rep_Name + "|" + REPORTS.Path_Name + REPORTS.Prog_Name ~
 + "|" + REPORTS.Rep_Scope + "|" + REPORTS.Rep_Type
&SCOPED-DEFINE WHERE-CLAUSE     WHERE REPORTS.Rep_Table = P_Table NO-LOCK, EACH ACCESS WHERE ~
 ACCESS.Module = "Reports-SA" AND ACCESS.Button = REPORTS.Rep_Name AND ACCESS.Level <= GI_UserLevel ~
 AND CAN-DO(ACCESS.Users, GC_USERID) AND (CAN-DO(Access.Units, GC_UserDept) OR GC_UserUnits = "*")
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_Table  AS CHAR INIT "ACCOUNTS"  NO-UNDO.            /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_Table  AS CHAR.                  /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LL_OKRun     AS LOG     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES REPORTS ACCESS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW (REPORTS.Rep_Desc[1]) ~
REPORTS.Rep_Type 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH REPORTS ~
      WHERE REPORTS.Rep_Table = P_Table NO-LOCK, ~
      EACH ACCESS WHERE TRUE /* Join to REPORTS incomplete */ ~
      AND ACCESS.Module = "Reports-SA" ~
 AND ACCESS.Button = REPORTS.Rep_Name ~
 AND ACCESS.Level <= GI_UserLevel ~
 AND CAN-DO(ACCESS.Users, GC_USERID)  ~
 AND (CAN-DO(ACCESS.Units, GC_UserDept) OR ~
      GC_UserUnits = "*") NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW REPORTS ACCESS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW REPORTS


/* Definitions for FRAME HELP-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help RECT-2 HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS REPORTS.Rep_Temp REPORTS.Page_Width ~
REPORTS.Page_Length REPORTS.Min_Copies REPORTS.Default_Font REPORTS.Prn_ID ~
REPORTS.Nbr_Reports REPORTS.Rep_Desc[2] REPORTS.Rep_Desc[3] ~
REPORTS.Rep_Scope REPORTS.Force_Font REPORTS.Allow_Stop REPORTS.Laser_Only ~
REPORTS.Must_Print REPORTS.Log_Event 
&Scoped-Define DISPLAYED-OBJECTS LC_Header 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header REPORTS.Rep_Temp REPORTS.Page_Width ~
REPORTS.Page_Length REPORTS.Min_Copies REPORTS.Default_Font REPORTS.Prn_ID ~
REPORTS.Nbr_Reports REPORTS.Rep_Desc[2] REPORTS.Rep_Desc[3] ~
REPORTS.Rep_Scope REPORTS.Force_Font REPORTS.Allow_Stop REPORTS.Laser_Only ~
REPORTS.Must_Print REPORTS.Log_Event 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Report"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "  Available Reports" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 29.2 BY 1.24
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 49.4 BY 13.95.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      REPORTS, 
      ACCESS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      (REPORTS.Rep_Desc[1]) COLUMN-LABEL "Report Name" FORMAT "x(48)"
            COLUMN-FONT 4
      REPORTS.Rep_Type FORMAT " X(1)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 59 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Report".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.1 COL 1.4 HELP
          "Add a New User"
     B_OK AT ROW 1.1 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.1 COL 12.6
     LC_Header AT ROW 1.1 COL 19.2 COLON-ALIGNED NO-LABEL
     B_Help AT ROW 1.1 COL 54.4 HELP
          "Help"
     REPORTS.Rep_Temp AT ROW 1.38 COL 80.4 COLON-ALIGNED
          LABEL "Temporary File"
          VIEW-AS FILL-IN NATIVE 
          SIZE 26.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     REPORTS.Page_Width AT ROW 2.48 COL 80.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     REPORTS.Page_Length AT ROW 2.48 COL 99.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     HELP-BRW AT ROW 2.95 COL 1.4
     REPORTS.Min_Copies AT ROW 3.57 COL 80.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     REPORTS.Default_Font AT ROW 3.57 COL 99.6 COLON-ALIGNED
          LABEL "Def. Font"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     REPORTS.Prn_ID AT ROW 4.67 COL 80.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 26.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     REPORTS.Nbr_Reports AT ROW 5.76 COL 80.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     REPORTS.Rep_Desc[2] AT ROW 6.86 COL 66.4 COLON-ALIGNED
          LABEL "#2"
          VIEW-AS FILL-IN NATIVE 
          SIZE 40.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     REPORTS.Rep_Desc[3] AT ROW 7.95 COL 66.4 COLON-ALIGNED
          LABEL "#3"
          VIEW-AS FILL-IN NATIVE 
          SIZE 40.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     REPORTS.Rep_Scope AT ROW 9.14 COL 68.4 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Table", "T":U,
"Record", "R":U
          SIZE 26 BY .95
          BGCOLOR 8 FGCOLOR 9 FONT 4
     REPORTS.Force_Font AT ROW 10.24 COL 68.4
          VIEW-AS TOGGLE-BOX
          SIZE 22.4 BY .95
          FGCOLOR 9 FONT 4
     REPORTS.Allow_Stop AT ROW 11.19 COL 68.4
          VIEW-AS TOGGLE-BOX
          SIZE 23.8 BY .95
          FGCOLOR 9 FONT 4
     REPORTS.Laser_Only AT ROW 12.19 COL 68.4
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .95
          FGCOLOR 9 FONT 4
     REPORTS.Must_Print AT ROW 13.1 COL 68.4
          VIEW-AS TOGGLE-BOX
          SIZE 13.8 BY .95
          FGCOLOR 9 FONT 4
     REPORTS.Log_Event AT ROW 14 COL 68.4
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .95
          FGCOLOR 9 FONT 4
     RECT-2 AT ROW 1.19 COL 61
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
         TITLE              = "Selecting Report"
         COLUMN             = 29
         ROW                = 2.52
         HEIGHT             = 14.52
         WIDTH              = 110.4
         MAX-HEIGHT         = 17.95
         MAX-WIDTH          = 114.6
         VIRTUAL-HEIGHT     = 17.95
         VIRTUAL-WIDTH      = 114.6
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
/* BROWSE-TAB HELP-BRW Page_Length HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR TOGGLE-BOX REPORTS.Allow_Stop IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN REPORTS.Default_Font IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Force_Font IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Laser_Only IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Log_Event IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN REPORTS.Min_Copies IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Must_Print IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN REPORTS.Nbr_Reports IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN REPORTS.Page_Length IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN REPORTS.Page_Width IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN REPORTS.Prn_ID IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN REPORTS.Rep_Desc[2] IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN REPORTS.Rep_Desc[3] IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RADIO-SET REPORTS.Rep_Scope IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN REPORTS.Rep_Temp IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.REPORTS,ims.ACCESS WHERE ims.REPORTS ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "REPORTS.Rep_Table = P_Table"
     _Where[2]         = "ACCESS.Module = ""Reports-SA""
 AND ACCESS.Button = REPORTS.Rep_Name
 AND ACCESS.Level <= GI_UserLevel
 AND CAN-DO(ACCESS.Users, GC_USERID) 
 AND (CAN-DO(ACCESS.Units, GC_UserDept) OR
      GC_UserUnits = ""*"")"
     _FldNameList[1]   > "_<CALC>"
"(REPORTS.Rep_Desc[1])" "Report Name" "x(48)" ? ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.REPORTS.Rep_Type
"REPORTS.Rep_Type" ? " X(1)" "character" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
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
   RUN SetSecurity.
   IF NOT LL_OKRun THEN RETURN NO-APPLY.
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
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      DISPLAY {&LIST-1}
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
  IF AVAILABLE REPORTS THEN 
    DISPLAY REPORTS.Rep_Temp REPORTS.Page_Width REPORTS.Page_Length 
          REPORTS.Min_Copies REPORTS.Default_Font REPORTS.Prn_ID 
          REPORTS.Nbr_Reports REPORTS.Rep_Desc[2] REPORTS.Rep_Desc[3] 
          REPORTS.Rep_Scope REPORTS.Force_Font REPORTS.Allow_Stop 
          REPORTS.Laser_Only REPORTS.Must_Print REPORTS.Log_Event 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help RECT-2 HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSecurity HELP-WIN 
PROCEDURE SetSecurity :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_UsrPwd    AS CHAR    NO-UNDO.
DEF VAR LL_Cancel    AS LOG     NO-UNDO.
ASSIGN LL_OKRun = yes.

/* IF GL_DEVELOP THEN RETURN. */

DO WITH FRAME HELP-FRAME:
   IF ACCESS.Password <> "" THEN DO:
      ASSIGN LL_OKRun = no.                        
      RUN util\InpChar.w("Enter Password",
                         "Report Password Validation",
                         "X(16)",
                         "This Report has a Password Security that you need to Submit in order to Carry on " +
                         "Should you fail to do so, a Log record will be made and you'll be denied access. " +
                         "If you do not know the Password, Press Cancel now.",
                         INPUT-OUTPUT LC_UsrPwd, 
                         INPUT-OUTPUT LL_Cancel).
      IF LL_Cancel THEN RETURN.
      IF ACCESS.Password <> ENCODE(TRIM(LC_UsrPwd)) THEN DO:
         LC_UsrPwd = "*** Report: " + REPORTS.Rep_Name + 
                     " - Password Failed ***".
         RUN SysLog IN DQ-LIB1(LC_UsrPwd).
      END.
      ELSE DO:
         LL_OKRun = yes.
      END.
   END.
   IF ACCESS.Log_Event THEN DO:
      ASSIGN LC_UsrPwd = "Report: " + REPORTS.Rep_Name + " - Generated" +
                         (IF ACCESS.Password = "" THEN "." ELSE " (w/Pwd).").
      RUN SysLog IN DQ-LIB1(LC_UsrPwd).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


