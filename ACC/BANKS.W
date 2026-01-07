&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\banks.w
      PURPOSE:  Banks Table
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           BANKS

&SCOPED-DEFINE MAIN-TABLE       BANKS
&SCOPED-DEFINE MAIN-KEY         BANKS.BankNo
&SCOPED-DEFINE MAIN-LOG         STRING(BANKS.BankNo,"999")
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, EACH PERSONS OF BANKS
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_BnkName 
&SCOPED-DEFINE MAIN-VALIDATE    acc\banks.vld
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY} BANKS.PIN
&SCOPED-DEFINE M-DEL-MSG        "Bank: " + {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no BANKS.PIN:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         BANKS.BankNo
&SCOPED-DEFINE M-NXT-P          B_OK_MAIN
/* SCOPED-DEFINE NO_EDIT_CODE     YES*/

/* DQ-CHANGE -  DELETE THE NEXT LINE IF YOUR PROGRAM MAINTAINS ONE TABLE ONLY */
/* &SCOPED-DEFINE CHILD-TABLE       */

&IF DEFINED(CHILD-TABLE) &THEN
    &SCOPED-DEFINE SUB-MODULE       
    &SCOPED-DEFINE CHILD-RELKEY     
    &SCOPED-DEFINE CHILD-KEY        
    &SCOPED-DEFINE CHILD-WHERE      
    &SCOPED-DEFINE CHILD-BY-1       
    &SCOPED-DEFINE CHILD-BY-2       
    &SCOPED-DEFINE CHILD-ADD-ONE    
    /* &SCOPED-DEFINE CHILD-DISPLAY    */
&ENDIF

/* &SCOPED-DEFINE MAIN-VALIDATE        */
&SCOPED-DEFINE MANDATORY-LIST          BANKNO PIN
/* &SCOPED-DEFINE CALCULATOR-LIST      */
/* &SCOPED-DEFINE CALENDAR-LIST        */
/* &SCOPED-DEFINE CAPS-LIST            */   
/* &SCOPED-DEFINE RETURN-LIST          */


/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */
{incl\GetProg.i}
/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "Code,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME BANKCLR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES BANKCLR CURRENCY BANKBR BANKS PERSONS

/* Definitions for BROWSE BANKCLR-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-BANKCLR-BRW CURRENCY.Cur_Short ~
(IF (BANKCLR.Stopped) THEN ("Stop") ELSE (STRING(BANKCLR.PIN_Seq,"99"))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BANKCLR-BRW 
&Scoped-define QUERY-STRING-BANKCLR-BRW FOR EACH BANKCLR ~
      WHERE BANKCLR.BankNo = BANKS.BANKNO NO-LOCK, ~
      EACH CURRENCY OF BANKCLR NO-LOCK
&Scoped-define OPEN-QUERY-BANKCLR-BRW OPEN QUERY BANKCLR-BRW FOR EACH BANKCLR ~
      WHERE BANKCLR.BankNo = BANKS.BANKNO NO-LOCK, ~
      EACH CURRENCY OF BANKCLR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BANKCLR-BRW BANKCLR CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-BANKCLR-BRW BANKCLR
&Scoped-define SECOND-TABLE-IN-QUERY-BANKCLR-BRW CURRENCY


/* Definitions for BROWSE BRANCH-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-BRANCH-BRW BANKBR.BranchNo BANKBR.BranchName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRANCH-BRW 
&Scoped-define QUERY-STRING-BRANCH-BRW FOR EACH BANKBR ~
      WHERE BANKBR.BankNo = BANKS.BANKNO NO-LOCK
&Scoped-define OPEN-QUERY-BRANCH-BRW OPEN QUERY BRANCH-BRW FOR EACH BANKBR ~
      WHERE BANKBR.BankNo = BANKS.BANKNO NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRANCH-BRW BANKBR
&Scoped-define FIRST-TABLE-IN-QUERY-BRANCH-BRW BANKBR


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW BANKS.BankNo PERSONS.FirstName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH BANKS NO-LOCK, ~
      EACH PERSONS OF BANKS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH BANKS NO-LOCK, ~
      EACH PERSONS OF BANKS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW BANKS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW BANKS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Delete B_ORDER B_Reports B_HELP ~
Btn_Done B_Accounts B_Checking B_BANKBR B_BANKCLR MAIN-BRW BRANCH-BRW ~
BANKCLR-BRW 
&Scoped-Define DISPLAYED-FIELDS BANKS.PIN 
&Scoped-define DISPLAYED-TABLES BANKS
&Scoped-define FIRST-DISPLAYED-TABLE BANKS


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 BANKS.PIN 
&Scoped-define List-2 BANKS.PIN 
&Scoped-define List-3 BANKS.BankNo LC_BnkName 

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
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Accounts 
     LABEL "&Accounts":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_BANKBR 
     LABEL "Branches":L 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON B_BANKCLR 
     LABEL "Clearing destinations":L 
     SIZE 23.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Checking 
     LABEL "Checking A/cs":L 
     SIZE 18.4 BY 1.14
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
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
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_BnkName AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PHONES AS CHARACTER FORMAT "X(256)":U 
     LABEL "Phones" 
     VIEW-AS FILL-IN 
     SIZE 54.4 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3 BY 1
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 52.2 BY 1.76.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 1.86
     BGCOLOR 8 .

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
DEFINE QUERY BANKCLR-BRW FOR 
      BANKCLR, 
      CURRENCY SCROLLING.

DEFINE QUERY BRANCH-BRW FOR 
      BANKBR SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      BANKS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BANKCLR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BANKCLR-BRW MAIN-WIN _STRUCTURED
  QUERY BANKCLR-BRW NO-LOCK DISPLAY
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(5)":U COLUMN-FGCOLOR 4
      (IF (BANKCLR.Stopped) THEN ("Stop") ELSE (STRING(BANKCLR.PIN_Seq,"99"))) COLUMN-LABEL "A/c #" FORMAT "x(6)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 16.6 BY 11.19
         BGCOLOR 15 FGCOLOR 3 FONT 8.

DEFINE BROWSE BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRANCH-BRW MAIN-WIN _STRUCTURED
  QUERY BRANCH-BRW NO-LOCK DISPLAY
      BANKBR.BranchNo COLUMN-LABEL "Br#" FORMAT ">>9":U COLUMN-FGCOLOR 4
      BANKBR.BranchName FORMAT "X(40)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 49.2 BY 11.19
         BGCOLOR 15 FGCOLOR 9 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      BANKS.BankNo COLUMN-LABEL "Bank#" FORMAT ">>9":U COLUMN-FGCOLOR 4
      PERSONS.FirstName COLUMN-LABEL "Bank Name" FORMAT "X(60)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 52 BY 12.1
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
         AT COL 28 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.57 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.57 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.57 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.57 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.57 COL 97.6 HELP
          "Set Display Order"
     B_Reports AT ROW 1.57 COL 103.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 108.8 HELP
          "Help"
     Btn_Done AT ROW 1.57 COL 114.4 HELP
          "Exit this Process"
     B_Accounts AT ROW 1.67 COL 27.4 HELP
          "Bank A/c in Our Books"
     B_Checking AT ROW 1.67 COL 41.8 HELP
          "Bank Checking Accounts"
     B_BANKBR AT ROW 1.67 COL 61 HELP
          "Zoom to bank branches"
     B_BANKCLR AT ROW 1.67 COL 73.6 HELP
          "Zoom to Clearing destinations"
     MAIN-BRW AT ROW 3.38 COL 2.4 HELP
          "Select Bank"
     BRANCH-BRW AT ROW 4.19 COL 55.4 HELP
          "Banks Branches"
     BANKCLR-BRW AT ROW 4.19 COL 104.8 HELP
          "Bank clearing destinations"
     BANKS.BankNo AT ROW 15.62 COL 10.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     BANKS.PIN AT ROW 15.62 COL 39.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     BANKBR.ContactName AT ROW 15.62 COL 64.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 54.4 BY 1.05
          BGCOLOR 15 FGCOLOR 9 FONT 4
     LC_PHONES AT ROW 16.71 COL 64.6 COLON-ALIGNED
     LC_BnkName AT ROW 16.81 COL 2.4 NO-LABEL
     B_OK_MAIN AT ROW 18.29 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.29 COL 19.8 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 18.29 COL 47 HELP
          "Help"
     ORDER-FILL AT ROW 18.14 COL 117.2 NO-LABEL
     TOOLBAR-RECT AT ROW 1.33 COL 2.4
     Btn-RECT AT ROW 18.1 COL 2.4
     "Branches" VIEW-AS TEXT
          SIZE 11.2 BY .71 AT ROW 3.29 COL 55.4
          FGCOLOR 4 
     "Clearing Dest." VIEW-AS TEXT
          SIZE 15.2 BY .71 AT ROW 3.29 COL 105.2
          FGCOLOR 3 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.4 BY 19.52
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
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Banks Table"
         COLUMN             = 16.6
         ROW                = 4.43
         HEIGHT             = 19.52
         WIDTH              = 122.4
         MAX-HEIGHT         = 19.52
         MAX-WIDTH          = 122.4
         VIRTUAL-HEIGHT     = 19.52
         VIRTUAL-WIDTH      = 122.4
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = 8
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_BANKCLR MAIN-FRAME */
/* BROWSE-TAB BRANCH-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB BANKCLR-BRW BRANCH-BRW MAIN-FRAME */
/* SETTINGS FOR FILL-IN BANKS.BankNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       BANKS.BankNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BANKS-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BANKS-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN BANKBR.ContactName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_BnkName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 3                                       */
ASSIGN 
       LC_BnkName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PHONES IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR FILL-IN BANKS.PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
ASSIGN 
       BANKS.PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BANKCLR-BRW
/* Query rebuild information for BROWSE BANKCLR-BRW
     _TblList          = "ims.BANKCLR,ims.CURRENCY OF ims.BANKCLR"
     _Options          = "NO-LOCK"
     _Where[1]         = "BANKCLR.BankNo = BANKS.BANKNO"
     _FldNameList[1]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(5)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF (BANKCLR.Stopped) THEN (""Stop"") ELSE (STRING(BANKCLR.PIN_Seq,""99"")))" "A/c #" "x(6)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE BANKCLR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRANCH-BRW
/* Query rebuild information for BROWSE BRANCH-BRW
     _TblList          = "ims.BANKBR"
     _Options          = "NO-LOCK"
     _Where[1]         = "BANKBR.BankNo = BANKS.BANKNO"
     _FldNameList[1]   > ims.BANKBR.BranchNo
"BANKBR.BranchNo" "Br#" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.BANKBR.BranchName
"BANKBR.BranchName" ? ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE BRANCH-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.BANKS,ims.PERSONS OF ims.BANKS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.BANKS.BankNo
"BANKS.BankNo" "Bank#" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "Bank Name" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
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


&Scoped-define BROWSE-NAME BANKCLR-BRW
&Scoped-define SELF-NAME BANKCLR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKCLR-BRW MAIN-WIN
ON ENTRY OF BANKCLR-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN B_Add:SENSITIVE = NO
         B_Delete:SENSITIVE = NO
         B_Edit:SENSITIVE = NO
         B_ORDER:SENSITIVE = NO
         BANKBR.ContactName:VISIBLE = NO
         LC_PHONES:VISIBLE = NO
         B_BANKBR:SENSITIVE = no
         B_BANKCLR:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BANKS.BankNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKS.BankNo MAIN-WIN
ON LEAVE OF BANKS.BankNo IN FRAME MAIN-FRAME /* Bank no */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.BANKNO = INTEGER({&SELF-NAME}:SCREEN-VALUE)
  {incl\TM-MUNIQ.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRANCH-BRW
&Scoped-define SELF-NAME BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-WIN
ON ENTRY OF BRANCH-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN B_Add:SENSITIVE = NO
         B_Delete:SENSITIVE = NO
         B_Edit:SENSITIVE = NO
         B_ORDER:SENSITIVE = NO
         B_BANKBR:SENSITIVE = no
         B_BANKCLR:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-WIN
ON VALUE-CHANGED OF BRANCH-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE BANKBR THEN DO:
     IF BANKBR.Adr_Seq = 0 THEN 
        LC_PHONES = "".
     ELSE DO:
        FIND ADDRESS WHERE ADDRESS.PIN = BANKS.PIN 
                       AND ADDRESS.ADR_SEQ = BANKBR.ADR_SEQ NO-LOCK NO-ERROR.
        IF AVAILABLE ADDRESS THEN
           LC_PHONES = ADDRESS.Adr_Phone[1] + 
                       ( IF ADDRESS.Adr_Phone[2] <> "" 
                         THEN "," + ADDRESS.Adr_Phone[2] ELSE "") +
                       ( IF ADDRESS.Adr_Phone[3] <> "" 
                         THEN "," + ADDRESS.Adr_Phone[3] ELSE "").
        ELSE
           LC_PHONES = "Error Address not found !!!".
     END.
     DISPLAY BANKBR.ContactName
             LC_PHONES
        WITH FRAME MAIN-FRAME.
             
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Accounts MAIN-WIN
ON CHOOSE OF B_Accounts IN FRAME MAIN-FRAME /* Accounts */
DO:
  RUN Hide_Frames.
  RUN acc\gl\Accounts.w (RECID(PERSONS), MAIN-WIN).
  RUN Show_MAIN_FRAME.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_BANKBR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_BANKBR MAIN-WIN
ON CHOOSE OF B_BANKBR IN FRAME MAIN-FRAME /* Branches */
DO:
  RUN Hide_Frames.
  RUN acc\bankbr.w (MAIN-REC, MAIN-WIN).
  RUN Show_MAIN_FRAME.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_BANKCLR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_BANKCLR MAIN-WIN
ON CHOOSE OF B_BANKCLR IN FRAME MAIN-FRAME /* Clearing destinations */
DO:
  RUN Hide_Frames.
  RUN acc\bankclr.w (MAIN-REC, MAIN-WIN).
  RUN Show_MAIN_FRAME.  
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
   {incl/tm-kclm.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Checking
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Checking MAIN-WIN
ON CHOOSE OF B_Checking IN FRAME MAIN-FRAME /* Checking A/cs */
DO:
  DEF VAR LC_Program AS CHAR NO-UNDO.
  ASSIGN MAIN-WIN:VISIBLE = no
         LC_Program       = GetProgram("Acc\BankAc.w",Gl_Develop).
  
  RUN VALUE(LC_Program) (PERSONS.PIN, MAIN-WIN).

  /*
  RUN acc\BankAc.w (PERSONS.PIN, MAIN-WIN).*/
  
  ASSIGN MAIN-WIN:VISIBLE = yes.
  APPLY "ENTRY" TO MAIN-BRW.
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
   {incl/tm-okm.i}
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
   {incl\TM-Open.i}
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


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     RUN DELETE_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   ASSIGN BANKBR.ContactName:VISIBLE = NO
          LC_PHONES:VISIBLE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     RUN ADD_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LC_BnkName = PERSONS.FirstName
             B_Edit:SENSITIVE = GL_Develop.
      OPEN QUERY BRANCH-BRW
             FOR EACH BANKBR WHERE BANKBR.BANKNO = BANKS.BANKNO NO-LOCK.
      IF AVAILABLE BANKBR THEN
         ASSIGN B_Delete:SENSITIVE = no.
      ELSE
         ASSIGN B_Delete:SENSITIVE = (ENTRY(1,B_Delete:PRIVATE-DATA) = "1").
      OPEN QUERY BANKCLR-BRW
             FOR EACH BANKCLR WHERE BANKCLR.BANKNO = BANKS.BANKNO NO-LOCK,
                 EACH CURRENCY OF BANKCLR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BANKS.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKS.PIN MAIN-WIN
ON HELP OF BANKS.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_BnkName
  &SCOPED-DEFINE DISPLAY-MSG       no
  &SCOPED-DEFINE DEF-FILTER        "B"
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
  &UNDEFINE DEF-FILTER  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKS.PIN MAIN-WIN
ON LEAVE OF BANKS.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_BnkName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\PINLeave.i}
  FIND PERSONS WHERE PERSONS.PIN = INTEGER({&SELF-NAME}:SCREEN-VALUE)
                  NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN NO-APPLY.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "PIN Status Must Be NORMAL."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  
  FIND MAIN-BUFFER
             WHERE MAIN-BUFFER.PIN = INTEGER({&SELF-NAME}:SCREEN-VALUE)
             NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER THEN DO:
     IF RECID({&MAIN-TABLE}) <> RECID(MAIN-BUFFER) THEN DO:
        RUN AppMsg IN DQ-LIB1 ("BK0201", "E", OUTPUT LC_WORK).
        RETURN NO-APPLY.
     END.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BANKCLR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library           */

{acc\banks.msc}                     /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  IF AVAILABLE BANKS THEN 
    DISPLAY BANKS.PIN 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Delete B_ORDER B_Reports B_HELP Btn_Done B_Accounts B_Checking 
         B_BANKBR B_BANKCLR MAIN-BRW BRANCH-BRW BANKCLR-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   
&ENDIF

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &UNDEFINE CHILD-OTHER-INDEXES
&ENDIF

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
       Notes: In case you wish to add a new Button then insert the
              following lines:

              IF (LC_FOCUS = "M" AND
                  MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0) OR
                 (LC_FOCUS = "C" AND 
                  CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
                 ASSIGN B_xxxx:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
                        B_yyyy:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
                        etc... .
              ELSE
                 ASSIGN B_xxxx:SENSITIVE = no
                        B_yyyy:SENSITIVE = no
                        etc... .

              where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
              if the relative Browse contains any record, otherwise it will not.
--------------------------------------------------------------------------------*/

  {incl\TM-IPUB1.i}
  IF (LC_FOCUS = "M" AND
      MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0) THEN
      ASSIGN B_BANKBR:SENSITIVE   = (ENTRY(1,B_BANKBR:PRIVATE-DATA) = "1")
             B_BANKCLR:SENSITIVE  = (ENTRY(1,B_BANKCLR:PRIVATE-DATA) = "1")
             B_Accounts:SENSITIVE = (ENTRY(1,B_Accounts:PRIVATE-DATA) = "1")
             B_Checking:SENSITIVE = (ENTRY(1,B_Checking:PRIVATE-DATA) = "1").
  ELSE
      ASSIGN B_BANKBR:SENSITIVE   = no
             B_BANKCLR:SENSITIVE  = no
             B_Accounts:SENSITIVE = no
             B_Checking:SENSITIVE = no.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

