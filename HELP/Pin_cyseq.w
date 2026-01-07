&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\PIN_Seq.w
  Description:  Help on PIN Accounts (Single Selection)
   Parameters:  P_PIN/INPUT    INT - Person's PIN
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    ACCOUNTS
&SCOPED-DEFINE CALLED-BUTTON    ADD  
&SCOPED-DEFINE CALL-SEQUENCE    acc\accounts.w
&SCOPED-DEFINE CALL-PARAM       (PARENT-RECID)
&SCOPED-DEFINE MAIN-TABLE       ACCOUNTS
&SCOPED-DEFINE MAIN-KEY         string(ACCOUNTS.PIN_Seq, "99")
&SCOPED-DEFINE MAIN-DESC        ACCOUNTS.Acc_Name
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE ACCOUNTS.PIN = P_PIN AND CAN-DO(P_CUR,ACCOUNTS.CUR_CODE) AND (NOT LL_ActiveOnly OR ACCOUNTS.Acc_Status = no ) NO-LOCK, ~
                                EACH CURRENCY OF ACCOUNTS
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_PIN    AS INT  INIT 392        NO-UNDO.        
    DEF VAR P_cur    AS char INIT "01"       NO-UNDO.        
    DEF VAR P_NEW    AS LOG  INIT True       NO-UNDO.       /* DNC */
    DEF VAR P_RETURN AS CHAR                 NO-UNDO.       /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_PIN    AS INT.
    DEF INPUT  PARAMETER P_CUR    AS CHAR.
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
&Scoped-define INTERNAL-TABLES ACCOUNTS CURRENCY

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ACCOUNTS.PIN_Seq ACCOUNTS.Acc_Name ~
CURRENCY.Cur_Short ACCOUNTS.GL_No ACCOUNTS.Acc_Status 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH ACCOUNTS ~
      WHERE ACCOUNTS.PIN = P_PIN AND CAN-DO(P_CUR,ACCOUNTS.CUR_CODE) NO-LOCK, ~
      EACH CURRENCY OF ACCOUNTS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW ACCOUNTS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW ACCOUNTS


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LL_ActiveOnly ~
HELP-BRW 
&Scoped-Define DISPLAYED-OBJECTS LL_ActiveOnly lc_Name 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 lc_Name 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected A/c"
     BGCOLOR 8 .

DEFINE VARIABLE lc_Name AS CHARACTER FORMAT "X(256)":U 
     LABEL "A/c of" 
     VIEW-AS FILL-IN 
     SIZE 67.2 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ActiveOnly AS LOGICAL INITIAL no 
     LABEL "Show Active Accounts Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 32 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      ACCOUNTS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      ACCOUNTS.PIN_Seq COLUMN-LABEL "Seq" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      ACCOUNTS.Acc_Name FORMAT "X(38)" COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL " C / Y" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      ACCOUNTS.GL_No COLUMN-FONT 4
      ACCOUNTS.Acc_Status COLUMN-LABEL "Active" FORMAT "no/" COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 75.2 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Account No".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.4 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 12.6
     B_Help AT ROW 1.14 COL 71 HELP
          "Help"
     LL_ActiveOnly AT ROW 1.43 COL 28.4
     lc_Name AT ROW 2.62 COL 2
     HELP-BRW AT ROW 3.81 COL 1.4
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
         TITLE              = "Help on a PIN Accounts"
         COLUMN             = 42.8
         ROW                = 4.1
         HEIGHT             = 12.67
         WIDTH              = 76.4
         MAX-HEIGHT         = 22.62
         MAX-WIDTH          = 113.4
         VIRTUAL-HEIGHT     = 22.62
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
/* BROWSE-TAB HELP-BRW lc_Name HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN lc_Name IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.ACCOUNTS,ims.CURRENCY OF ims.ACCOUNTS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ACCOUNTS.PIN = P_PIN AND CAN-DO(P_CUR,ACCOUNTS.CUR_CODE)"
     _FldNameList[1]   > ims.ACCOUNTS.PIN_Seq
"ACCOUNTS.PIN_Seq" "Seq" ? "integer" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.ACCOUNTS.Acc_Name
"ACCOUNTS.Acc_Name" ? "X(38)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / Y" ? "character" ? 4 4 ? ? ? no ?
     _FldNameList[4]   > ims.ACCOUNTS.GL_No
"ACCOUNTS.GL_No" ? ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[5]   > ims.ACCOUNTS.Acc_Status
"ACCOUNTS.Acc_Status" "Active" "no/" "logical" ? 12 ? ? ? ? no ?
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


&Scoped-define SELF-NAME LL_ActiveOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ActiveOnly HELP-WIN
ON VALUE-CHANGED OF LL_ActiveOnly IN FRAME HELP-FRAME /* Show Active Accounts Only */
DO:
   ASSIGN LL_ActiveOnly.
   OPEN QUERY HELP-BRW
          FOR EACH ACCOUNTS {&WHERE-CLAUSE}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */

FIND PERSONS WHERE PERSONS.PIN = P_PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
        
ASSIGN PARENT-RECID = RECID(PERSONS)
       lc_Name = "PIN: " + Trim(string(P_PIN, ">>>>>>>9")) + " - " + 
                           {incl\FullName.i}
       LL_NEW       = True.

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
  DISPLAY LL_ActiveOnly lc_Name 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LL_ActiveOnly HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


