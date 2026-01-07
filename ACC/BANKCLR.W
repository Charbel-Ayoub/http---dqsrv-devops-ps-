&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  acc\bankbr.w
      PURPOSE:  Banks Branches Table
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           BANKCLR
&SCOPED-DEFINE MAIN-TABLE       BANKCLR
&SCOPED-DEFINE MAIN-KEY         BANKCLR.CUR_CODE
/*&SCOPED-DEFINE MAIN-KEY1        BANKCLR.PIN_SEQ */
&SCOPED-DEFINE MAIN-LOG         String(BANKCLR.BankNo,"999") + "-" + BANKCLR.CUR_CODE + "/" + String(BANKCLR.PIN_SEQ,"999")
&SCOPED-DEFINE MAIN-WHERE       WHERE BANKCLR.BankNo = LI_BANK NO-LOCK, ~
      EACH ACCOUNTS WHERE ACCOUNTS.PIN = BANKS.PIN AND ACCOUNTS.PIN_Seq = BANKCLR.PIN_Seq NO-LOCK, ~
      EACH CURRENCY OF BANKCLR
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     TRUE
&SCOPED-DEFINE MAIN-DISPLAY     LC_ACCNAME LC_CURNAME
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Clearing destination:" SKIP ~
                                LC_ACCNAME + " in " + CURRENCY.CUR_SHORT SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          BANKCLR.STOPPED
&SCOPED-DEFINE MANDATORY-LIST   CUR_CODE PIN_SEQ
&SCOPED-DEFINE RETURN-LIST      BANKCLR.STOPPED
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE MAIN-VALIDATE    acc\bankclr.vld
/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID         NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID        NO-UNDO.
      FIND BANKS WHERE BANKS.BankNo = 14 NO-LOCK NO-ERROR.
      IF AVAILABLE BANKS THEN ENTITY-RECID = RECID(BANKS).
                         ELSE ENTITY-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_BANK   LIKE BANKS.BANKNO   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES BANKCLR ACCOUNTS CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CURRENCY.Cur_Short BANKCLR.PIN_Seq ~
ACCOUNTS.Acc_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH BANKCLR ~
      WHERE BANKCLR.BankNo = LI_BANK NO-LOCK, ~
      EACH ACCOUNTS WHERE ACCOUNTS.PIN = BANKS.PIN AND ACCOUNTS.PIN_Seq = BANKCLR.PIN_Seq NO-LOCK, ~
      EACH CURRENCY OF BANKCLR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW BANKCLR ACCOUNTS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW BANKCLR


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Delete B_ORDER B_Reports ~
B_HELP Btn_Done MAIN-BRW ORDER-FILL 
&Scoped-Define DISPLAYED-FIELDS BANKS.PIN BANKCLR.Cur_Code BANKCLR.PIN_Seq ~
BANKCLR.Stopped BANKCLR.NbrDays BANKCLR.ClearSession 
&Scoped-Define DISPLAYED-OBJECTS Li_MBANK LC_MName lc_curname lc_accname ~
ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 BANKCLR.Cur_Code lc_curname BANKCLR.PIN_Seq ~
lc_accname BANKCLR.Stopped BANKCLR.ClearSession 
&Scoped-define List-2 BANKCLR.PIN_Seq BANKCLR.Stopped BANKCLR.NbrDays 
&Scoped-define List-3 BANKCLR.ClearSession 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE lc_accname AS CHARACTER FORMAT "X(40)" 
     LABEL "Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_curname AS CHARACTER FORMAT "X(40)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 35.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_MBANK AS INTEGER FORMAT "999":U INITIAL 0 
     LABEL "Bank" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3.4 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.2 BY 1.76.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.2 BY 7.29.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.6 BY 1.86.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      BANKCLR, 
      ACCOUNTS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)" COLUMN-FGCOLOR 4
      BANKCLR.PIN_Seq COLUMN-LABEL "A/c#" COLUMN-FGCOLOR 4
      ACCOUNTS.Acc_Name COLUMN-LABEL "Account Name" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 47.4 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 21.01 ROW 3.17
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.6 HELP
          "View  Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 83.8 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 89.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 95 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 101 HELP
          "Exit this Process"
     Li_MBANK AT ROW 3.29 COL 7 COLON-ALIGNED
     LC_MName AT ROW 3.29 COL 14.8 COLON-ALIGNED NO-LABEL
     BANKS.PIN AT ROW 3.29 COL 92.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     MAIN-BRW AT ROW 4.52 COL 2.4 HELP
          "Select Clearing destination"
     BANKCLR.Cur_Code AT ROW 4.86 COL 62.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     lc_curname AT ROW 4.86 COL 69.2 COLON-ALIGNED HELP
          "Branch Name" NO-LABEL DEBLANK  AUTO-RETURN 
     BANKCLR.PIN_Seq AT ROW 6 COL 62.8 COLON-ALIGNED HELP
          "Bank Account Sequence No." AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     lc_accname AT ROW 7.1 COL 62.8 COLON-ALIGNED HELP
          "Branch Name" DEBLANK  AUTO-RETURN 
     BANKCLR.Stopped AT ROW 8.24 COL 64.8 HELP
          "Clearing destination status"
          VIEW-AS TOGGLE-BOX
          SIZE 12.8 BY .95
          FGCOLOR 4 FONT 4
     BANKCLR.NbrDays AT ROW 9.29 COL 62.8 COLON-ALIGNED AUTO-RETURN  FORMAT ">>>"
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     BANKCLR.ClearSession AT ROW 10.52 COL 62.8 COLON-ALIGNED FORMAT ">>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     B_OK_MAIN AT ROW 12.48 COL 54.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 12.48 COL 70.6 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 12.48 COL 101.8 HELP
          "Help"
     ORDER-FILL AT ROW 1.81 COL 78 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.29 COL 2.2
     RECT-9 AT ROW 4.52 COL 51.6
     "to Clear Uncleared Checks" VIEW-AS TEXT
          SIZE 30.4 BY 1.05 AT ROW 9.29 COL 72.6
     Btn-RECT AT ROW 12.24 COL 51.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 107.8 BY 13.91
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Bank Branches Table"
         COLUMN             = 30.2
         ROW                = 6.67
         HEIGHT             = 13.91
         WIDTH              = 107.8
         MAX-HEIGHT         = 13.91
         MAX-WIDTH          = 107.8
         VIRTUAL-HEIGHT     = 13.91
         VIRTUAL-WIDTH      = 107.8
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.



/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW PIN MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:MOVABLE          = TRUE.

/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ADDRESS-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ADDRESS-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN BANKCLR.ClearSession IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-FORMAT                                             */
/* SETTINGS FOR FILL-IN BANKCLR.Cur_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       BANKCLR.Cur_Code:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN lc_accname IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN lc_curname IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Li_MBANK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN BANKCLR.NbrDays IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN BANKS.PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN BANKCLR.PIN_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-HELP                                               */
ASSIGN 
       BANKCLR.PIN_Seq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX BANKCLR.Stopped IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-HELP                                               */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.BANKCLR,ims.ACCOUNTS WHERE ims.BANKCLR ...,ims.CURRENCY OF ims.BANKCLR"
     _Options          = "NO-LOCK"
     _Where[1]         = "BANKCLR.BankNo = LI_BANK"
     _JoinCode[2]      = "ACCOUNTS.PIN = BANKS.PIN AND ACCOUNTS.PIN_Seq = BANKCLR.PIN_Seq"
     _FldNameList[1]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.BANKCLR.PIN_Seq
"BANKCLR.PIN_Seq" "A/c#" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.ACCOUNTS.Acc_Name
"ACCOUNTS.Acc_Name" "Account Name" ? "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "Bank Status Must Be NORMAL."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   {incl\TM-Add.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   {incl\TM-Edit.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
  {incl\TM-OKORD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
   {incl\TM-Order.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BANKCLR.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKCLR.Cur_Code MAIN-WIN
ON HELP OF BANKCLR.Cur_Code IN FRAME MAIN-FRAME /* C/Y */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_CurName
   &SCOPED-DEFINE DISPLAY-MSG       yes
   {incl/fldhelp.i "help\cur_code.w(False, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKCLR.Cur_Code MAIN-WIN
ON LEAVE OF BANKCLR.Cur_Code IN FRAME MAIN-FRAME /* C/Y */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_CurName
   &SCOPED-DEFINE DISPLAY-MSG       yes
   {incl\ifhelpgo.i}
   ASSIGN {&SELF-NAME}.
   RUN lib\GetCYDes.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1, LC_WORK).
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     {incl\TM-Add.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LC_AccName:SCREEN-VALUE = ACCOUNTS.Acc_Name
             LC_AccName              = ACCOUNTS.Acc_Name
             LC_CurName:SCREEN-VALUE = CURRENCY.Cur_Desc
             LC_CurName              = CURRENCY.Cur_Desc.   
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BANKCLR.PIN_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKCLR.PIN_Seq MAIN-WIN
ON HELP OF BANKCLR.PIN_Seq IN FRAME MAIN-FRAME /* Account# */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_AccName
   &SCOPED-DEFINE DISPLAY-MSG       yes
   {incl/fldhelp.i "help\pin_seq.w(BANKS.PIN, False, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKCLR.PIN_Seq MAIN-WIN
ON LEAVE OF BANKCLR.PIN_Seq IN FRAME MAIN-FRAME /* Account# */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.BankNo = li_MBANK AND MAIN-BUFFER.CUR_CODE = BANKCLR.CUR_CODE:SCREEN-VALUE AND MAIN-BUFFER.PIN_SEQ = INTEGER(BANKCLR.PIN_Seq:SCREEN-VALUE)
  &SCOPED-DEFINE DESC-FIELD        LC_accName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\tm-muniq.i}

  {incl\ifhelpgo.i}
  ASSIGN {&SELF-NAME}.
  FIND ACCOUNTS WHERE ACCOUNTS.PIN = BANKS.PIN 
                  AND ACCOUNTS.PIN_Seq = BANKCLR.PIN_SEQ NO-LOCK NO-ERROR.
  IF AVAILABLE ACCOUNTS THEN DO:
     ASSIGN LC_ACCNAME              = ACCOUNTS.Acc_Name
            LC_ACCNAME:SCREEN-VALUE = ACCOUNTS.Acc_Name.
     IF ACCOUNTS.Cur_Code <> BANKCLR.CUR_CODE THEN DO:
        {incl\message.i "BK1005"}
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
  END.
  ELSE DO:
     {incl\message.i "AC0001"}
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND BANKS WHERE RECID(BANKS) = ENTITY-RECID NO-LOCK NO-ERROR.
     IF NOT AVAILABLE BANKS THEN RETURN "ERROR".
FIND PERSONS WHERE PERSONS.PIN = BANKS.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LI_BANK   = BANKS.BANKNO
       LI_MBANK  = LI_BANK
       LC_MNAME  = PERSONS.FIRSTNAME.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
ASSIGN MAIN-WIN = WIN-HANDLE.            /* DO NOT REMOVE */
&ELSE
{incl\UIB_NOW.i}                         /* DO NOT REMOVE */
&ENDIF
ASSIGN CURRENT-WINDOW:TITLE = "Bank Clearing Destinations".
{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library #1        */

{acc\bankclr.msc}                       /*  */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
  HIDE FRAME ORDER-FRAME.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
  DISPLAY Li_MBANK LC_MName lc_curname lc_accname ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE BANKCLR THEN 
    DISPLAY BANKCLR.Cur_Code BANKCLR.PIN_Seq BANKCLR.Stopped BANKCLR.NbrDays 
          BANKCLR.ClearSession 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE BANKS THEN 
    DISPLAY BANKS.PIN 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
         ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUB1.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


