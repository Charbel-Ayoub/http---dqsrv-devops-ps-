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
&SCOPED-DEFINE WHERE-CLAUSE     WHERE REPORTS.Rep_Table = P_Table AND REPORTS.HideInHelp = no NO-LOCK, EACH ACCESS WHERE ~
 ACCESS.Module = "Reports-SA" AND ACCESS.Button = REPORTS.Rep_Name AND (GL_Develop OR (ACCESS.Level <= GI_UserLevel ~
 AND CAN-DO(ACCESS.Users, GC_USERID) AND (CAN-DO(Access.Units, GC_UserDept) OR GC_UserUnits = "*")))
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i}                                               /* DNC */
    {incl\UIBisRUN.i}
    DEF VAR P_Table  AS CHAR INIT "USERS"  NO-UNDO.            /* DNC */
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
DEF VAR LC_UsrPwd    AS CHAR    NO-UNDO.
DEF VAR LL_Cancel    AS LOG     NO-UNDO.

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
&Scoped-define INTERNAL-TABLES REPORTS ACCESS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW (REPORTS.Rep_Desc[1]) ~
ACCESS.Log_Event IF (ACCESS.Password <>  "" ) THEN ("yes") ELSE ("") ~
REPORTS.Laser_Only REPORTS.Page_Width ~
IF (REPORTS.Rep_Scope = "R") THEN ("1 Rec.") ELSE ("") REPORTS.Rep_Type 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH REPORTS NO-LOCK, ~
      EACH ACCESS WHERE TRUE /* Join to REPORTS incomplete */ NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH REPORTS NO-LOCK, ~
      EACH ACCESS WHERE TRUE /* Join to REPORTS incomplete */ NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW REPORTS ACCESS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW REPORTS
&Scoped-define SECOND-TABLE-IN-QUERY-HELP-BRW ACCESS


/* Definitions for FRAME HELP-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Header 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Run Selected Report"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "  Available Reports" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 29.2 BY 1.24
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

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
      (REPORTS.Rep_Desc[1]) COLUMN-LABEL "Report Name" FORMAT "x(66)":U
            COLUMN-FONT 4
      ACCESS.Log_Event COLUMN-LABEL "Log" FORMAT "yes/":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      IF (ACCESS.Password <>  "" ) THEN ("yes") ELSE ("") COLUMN-LABEL "Pwd" FORMAT "X(3)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      REPORTS.Laser_Only COLUMN-LABEL "Laser" FORMAT "yes/":U COLUMN-FONT 4
      REPORTS.Page_Width FORMAT ">>9":U COLUMN-FONT 4
      IF (REPORTS.Rep_Scope = "R") THEN ("1 Rec.") ELSE ("") COLUMN-LABEL "Scope" FORMAT "X(8)":U
            COLUMN-FONT 4
      REPORTS.Rep_Type COLUMN-LABEL "T" FORMAT "X(1)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 107.6 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Report to Run".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.1 COL 1.4 HELP
          "Add a New User"
     B_OK AT ROW 1.1 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.1 COL 12.6
     LC_Header AT ROW 1.1 COL 39 COLON-ALIGNED NO-LABEL
     B_Help AT ROW 1.1 COL 104 HELP
          "Help"
     HELP-BRW AT ROW 2.57 COL 1.6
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
         COLUMN             = 25.2
         ROW                = 4.24
         HEIGHT             = 11.67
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW B_Help HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.REPORTS,ims.ACCESS WHERE ims.REPORTS ..."
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"(REPORTS.Rep_Desc[1])" "Report Name" "x(66)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.ACCESS.Log_Event
"ACCESS.Log_Event" "Log" "yes/" "logical" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"IF (ACCESS.Password <>  """" ) THEN (""yes"") ELSE ("""")" "Pwd" "X(3)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.REPORTS.Laser_Only
"REPORTS.Laser_Only" "Laser" "yes/" "logical" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.REPORTS.Page_Width
"REPORTS.Page_Width" ? ? "integer" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"IF (REPORTS.Rep_Scope = ""R"") THEN (""1 Rec."") ELSE ("""")" "Scope" "X(8)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.REPORTS.Rep_Type
"REPORTS.Rep_Type" "T" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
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
  DISPLAY LC_Header 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW 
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
ASSIGN LL_OKRun = yes.
DO WITH FRAME HELP-FRAME:
   IF ACCESS.Password <> "" THEN DO:
      ASSIGN LC_UsrPwd = "" LL_OKRun = no.                        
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
         LC_UsrPwd = "Printing Report: " + REPLACE(REPORTS.Rep_Desc[1],","," ") + 
                     " *** Password Failed ***".
         RUN DBSysLog IN DQ-LIB1 ("REP","Reporting",81,LC_UsrPwd).
         RUN SysLog IN DQ-LIB1(LC_UsrPwd).
         RETURN.
      END.
      ELSE DO:
         LL_OKRun = yes.
      END.
   END.
   IF ACCESS.Log_Event THEN DO:
      ASSIGN LC_UsrPwd = "Report: " + REPLACE(REPORTS.Rep_Desc[1],","," ") + " - Generated" +
                         (IF ACCESS.Password = "" THEN "." ELSE " (w/Pwd).").
      RUN DBSysLog IN DQ-LIB1 ("REP","Reporting",11,LC_UsrPwd).
      RUN SysLog IN DQ-LIB1(LC_UsrPwd).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

