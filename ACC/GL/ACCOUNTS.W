&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  acc\gl\accounts.w
      PURPOSE:  Person's Accounts
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ACCOUNTS
&SCOPED-DEFINE MAIN-TABLE       ACCOUNTS
&SCOPED-DEFINE MAIN-KEY         ACCOUNTS.PIN
&SCOPED-DEFINE MAIN-KEY1        
&SCOPED-DEFINE MAIN-LOG         String(ACCOUNTS.PIN,">>>>>>>9") + "-" + String(ACCOUNTS.PIN_Seq,"99")
&SCOPED-DEFINE MAIN-WHERE       WHERE ACCOUNTS.PIN = PERSONS.PIN

&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     Acc_SDate ACCOUNTS.Cur_Code EDITOR-2 Last_Trans lc_CurDesc Lc_GLDESC Li_UPIN Open_Date LC_FullName
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              
&SCOPED-DEFINE M-DEL-MSG        "A/c no: " + String(ACCOUNTS.PIN,">>>>>>>9") + "-" ~
                + String(ACCOUNTS.PIN_Seq,"99") SKIP(1) ~
                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF       
&SCOPED-DEFINE M-NXT-P           ACCOUNTS.Acc_Name
&SCOPED-DEFINE MAIN-VALIDATE     acc\gl\Accounts.VLD
/* &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST       LC_SOAFRQ, ACCOUNTS.Acc_Status

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID NO-UNDO.
      FIND FIRST PERSONS /* WHERE PERSONS.PIN = 12 */ NO-LOCK NO-ERROR.
      IF AVAILABLE PERSONS THEN ENTITY-RECID = RECID(PERSONS).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_PIN  LIKE PERSONS.PIN.
DEF VAR LC_ADDRESS AS CHAR NO-UNDO.
DEF VAR LC_CC_Short LIKE CURRENCY.Cur_Short.

{incl\GetCur.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACCOUNTS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ACCOUNTS.PIN_Seq ACCOUNTS.Acc_Name ~
ACCOUNTS.GL_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ACCOUNTS ~
      WHERE ACCOUNTS.PIN = PERSONS.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ACCOUNTS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ACCOUNTS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS ACCOUNTS.Acc_Status 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Acc_Status ~{&FP2}Acc_Status ~{&FP3}
&Scoped-define ENABLED-TABLES ACCOUNTS
&Scoped-define FIRST-ENABLED-TABLE ACCOUNTS
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW Bn_Balances Bn_Statement 
&Scoped-Define DISPLAYED-FIELDS ACCOUNTS.Open_Date ACCOUNTS.Last_Trans ~
ACCOUNTS.Acc_SDate ACCOUNTS.Acc_Status ACCOUNTS.Cur_Code 
&Scoped-Define DISPLAYED-OBJECTS Li_MPIN Lc_MName ld_FC-Bal ld_LC-Bal ~
ld_Rate ld_CC-Bal ld_CC_Rate lc_ChartDesc lc_Cur-Desc ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-15 ld_FC-Bal ld_LC-Bal ld_Rate ld_CC-Bal ~
ld_CC_Rate ACCOUNTS.Open_Date ACCOUNTS.Last_Trans ACCOUNTS.Acc_SDate ~
ACCOUNTS.Acc_Status lc_ChartDesc ACCOUNTS.Cur_Code lc_Cur-Desc 
&Scoped-define List-2 ACCOUNTS.Acc_Name ACCOUNTS.GL_No LC_SOAFRQ ~
ACCOUNTS.Adr_Seq ACCOUNTS.Acc_Status 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Balances 
     LABEL "Balances &Details":L 
     SIZE 44.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Statement 
     LABEL "&Statement of Account":L 
     SIZE 44.6 BY 1.14
     FONT 4.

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

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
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

DEFINE VARIABLE lc_ChartDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "G/Ledger" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 93.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_Cur-Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 45 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_MName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 107.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_CC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DB":U INITIAL 0 
     LABEL "CC" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ld_CC_Rate AS DECIMAL FORMAT ">>>,>>9.99<<<<<":U INITIAL 0 
     LABEL "Book Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE ld_FC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DB":U INITIAL 0 
     LABEL "FC" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE ld_LC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DB":U INITIAL 0 
     LABEL "LBP" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE ld_Rate AS DECIMAL FORMAT ">>>,>>9.99<<<<<":U INITIAL 0 
     LABEL "Book Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE Li_MPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Accounts of PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 5 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.2 BY 8.76.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 108 BY 1.86.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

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

DEFINE VARIABLE EDITOR-2 AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 72.8 BY 5.43 TOOLTIP "Related Address"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_CurDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 42 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FullName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLDESC AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_UPIN AS CHARACTER FORMAT "X(11)":U INITIAL "0" 
     LABEL "Account No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_SOAFRQ AS CHARACTER INITIAL "M" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Monthly", "M",
"&Quarterly", "Q",
"&Half-Yearly", "H",
"&Yearly", "Y",
"&No Statement", "N"
     SIZE 17 BY 4.29 TOOLTIP "Statement of Account Frequency"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.2 BY 1.86.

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
      ACCOUNTS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ACCOUNTS.PIN_Seq COLUMN-LABEL "Seq" COLUMN-FGCOLOR 4
      ACCOUNTS.Acc_Name FORMAT "X(36)" COLUMN-FONT 4
      ACCOUNTS.GL_No COLUMN-LABEL "Ledger  A/c"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 59.4 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LI_UPIN AT ROW 1.14 COL 15 COLON-ALIGNED
     LC_FullName AT ROW 1.14 COL 34.4 COLON-ALIGNED NO-LABEL
     ACCOUNTS.Acc_Name AT ROW 2.24 COL 15 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Description"
          VIEW-AS FILL-IN 
          SIZE 91.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ACCOUNTS.GL_No AT ROW 3.33 COL 15 COLON-ALIGNED AUTO-RETURN 
          LABEL "&Ledger A/c"
          VIEW-AS FILL-IN 
          SIZE 18.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_GLDESC AT ROW 3.33 COL 34.8 COLON-ALIGNED NO-LABEL
     ACCOUNTS.Cur_Code AT ROW 4.43 COL 15 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     lc_CurDesc AT ROW 4.43 COL 22.6 COLON-ALIGNED NO-LABEL
     LC_SOAFRQ AT ROW 5.62 COL 17 HELP
          "Statement of Account Frequency" NO-LABEL
     ACCOUNTS.Adr_Seq AT ROW 9 COL 43.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "&Address" FORMAT "99"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ACCOUNTS.Open_Date AT ROW 9 COL 91.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     ACCOUNTS.SOA_Period AT ROW 10.1 COL 15 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05 TOOLTIP "Statement Period"
          BGCOLOR 7 FGCOLOR 14 
     EDITOR-2 AT ROW 10.1 COL 34.8 NO-LABEL
     ACCOUNTS.Acc_Status AT ROW 11.19 COL 17
          VIEW-AS TOGGLE-BOX
          SIZE 12.4 BY .95
          FGCOLOR 1 FONT 4
     ACCOUNTS.Acc_SDate AT ROW 12.29 COL 15 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 9 
     ACCOUNTS.Last_Trans AT ROW 14.48 COL 15 COLON-ALIGNED
          LABEL "Last Trans."
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 9 
     ACCOUNTS.User_No AT ROW 15.67 COL 94.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     B_OK_MAIN AT ROW 16.76 COL 4.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.76 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 16.76 COL 54
     BN_Prev_Main AT ROW 16.76 COL 59.6
     BN_Next_Main AT ROW 16.76 COL 65.2
     BN_Last_Main AT ROW 16.76 COL 70.8
     B_HELP_MAIN AT ROW 16.76 COL 77.8 HELP
          "Help"
     "SOA Frq:" VIEW-AS TEXT
          SIZE 10 BY .81 AT ROW 5.62 COL 6.6
     RECT-8 AT ROW 16.52 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 111 BY 18.48
         FONT 8
         TITLE "Entity's Account":L.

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
         AT COL 23.2 ROW 4.31
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.48 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.48 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.48 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.48 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.48 COL 86.2 HELP
          "Change Order"
     B_Reports AT ROW 1.48 COL 91.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.48 COL 97.4 HELP
          "Help"
     Btn_Done AT ROW 1.48 COL 103 HELP
          "Exit this Process"
     Li_MPIN AT ROW 1.62 COL 57.6 COLON-ALIGNED
     Lc_MName AT ROW 3.33 COL 3 NO-LABEL
     MAIN-BRW AT ROW 4.57 COL 3 HELP
          "Select an Account"
     Bn_Balances AT ROW 4.81 COL 65.2 HELP
          "Get Account's Balance Details"
     Bn_Statement AT ROW 6.05 COL 65.2 HELP
          "Show Account's Statement"
     ld_FC-Bal AT ROW 7.43 COL 79.8 COLON-ALIGNED
     ld_LC-Bal AT ROW 8.52 COL 79.8 COLON-ALIGNED
     ld_Rate AT ROW 9.62 COL 79.8 COLON-ALIGNED
     ld_CC-Bal AT ROW 10.95 COL 79.8 COLON-ALIGNED
     ld_CC_Rate AT ROW 12.05 COL 79.8 COLON-ALIGNED
     ACCOUNTS.Open_Date AT ROW 13.43 COL 93.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     ACCOUNTS.Last_Trans AT ROW 14.52 COL 93.6 COLON-ALIGNED
          LABEL "Last Transaction"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     ACCOUNTS.Acc_SDate AT ROW 15.62 COL 93.6 COLON-ALIGNED
          LABEL "at"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     ACCOUNTS.Acc_Status AT ROW 15.71 COL 79.2
          VIEW-AS TOGGLE-BOX
          SIZE 12.4 BY .91
          FGCOLOR 1 FONT 4
     lc_ChartDesc AT ROW 16.81 COL 14 COLON-ALIGNED
     ACCOUNTS.Cur_Code AT ROW 17.91 COL 13.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     lc_Cur-Desc AT ROW 17.91 COL 20.4 COLON-ALIGNED NO-LABEL
     ORDER-FILL AT ROW 13.81 COL 62 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.24 COL 2.6
     RECT-15 AT ROW 4.57 COL 64.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 111 BY 18.48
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
         TITLE              = "Person's Accounts"
         COLUMN             = 15.2
         ROW                = 2.67
         HEIGHT             = 18.48
         WIDTH              = 111
         MAX-HEIGHT         = 19.33
         MAX-WIDTH          = 111
         VIRTUAL-HEIGHT     = 19.33
         VIRTUAL-WIDTH      = 111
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
/* BROWSE-TAB MAIN-BRW Lc_MName MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_SDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX ACCOUNTS.Acc_Status IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ACCOUNTS-MAIN".

/* SETTINGS FOR FILL-IN ACCOUNTS.Cur_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ACCOUNTS.Last_Trans IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN lc_ChartDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN lc_Cur-Desc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Lc_MName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN ld_CC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_CC_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_FC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_LC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Li_MPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.Open_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_Name IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_SDate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX ACCOUNTS.Acc_Status IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ACCOUNTS.Adr_Seq IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       ACCOUNTS.Adr_Seq:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ACCOUNTS-FORM".

/* SETTINGS FOR FILL-IN ACCOUNTS.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR EDITOR-2 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       EDITOR-2:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN ACCOUNTS.GL_No IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       ACCOUNTS.GL_No:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN ACCOUNTS.Last_Trans IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN lc_CurDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FullName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLDESC IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_SOAFRQ IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_UPIN IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.Open_Date IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.SOA_Period IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.User_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ACCOUNTS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ACCOUNTS.PIN = PERSONS.PIN"
     _FldNameList[1]   > ims.ACCOUNTS.PIN_Seq
"ACCOUNTS.PIN_Seq" "Seq" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.ACCOUNTS.Acc_Name
"ACCOUNTS.Acc_Name" ? "X(36)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.ACCOUNTS.GL_No
"ACCOUNTS.GL_No" "Ledger  A/c" ? "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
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


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Entity's Account */
DO:
  DEF VAR i            AS INT  NO-UNDO.
  DEF VAR LC_Code      AS CHAR NO-UNDO.
  DEF VAR LC_Rel_Table AS INT  NO-UNDO.
  
  IF LC_Action <> "Add" THEN DO:
     ASSIGN LC_SOAFRQ:SCREEN-VALUE = ACCOUNTS.SOA_FRQ.
     IF LC_ACTION = "Edit" THEN DO:
        ASSIGN LL_WORK = True
               LI_WORK = INTEGER(GC_Fiscal) - 4.
        CHECK-DETAILS:
           REPEAT i = LI_WORK TO INTEGER(GC_Fiscal):
              LC_WORK = String(i, "9999").
              FIND FIRST GLDOCDET WHERE GLDOCDET.Fiscal = LC_WORK
                                    AND GLDOCDET.PIN    = LI_PIN
                                    AND GLDOCDET.PIN_Seq = ACCOUNTS.PIN_Seq 
                                        NO-LOCK NO-ERROR.
              IF AVAILABLE GLDOCDET THEN DO:
                 LL_WORK = False.
                 LEAVE CHECK-DETAILS.
              END.
           END.  /* REPEAT */
           ACCOUNTS.GL_No:SENSITIVE = LL_WORK.
     END.
  END.
 
  ASSIGN LI_UPIN = Trim(STRING(LI_PIN, ">>>>>>9")) + "-" +
                   STRING(ACCOUNTS.PIN_Seq, "99").
  DISPLAY  LI_UPIN
           ACCOUNTS.Acc_Name    
           ACCOUNTS.Acc_SDate   
           ACCOUNTS.Acc_Status  
           ACCOUNTS.Adr_Seq     
           ACCOUNTS.Last_Trans  
           ACCOUNTS.Open_Date   
           ACCOUNTS.SOA_Period  
           ACCOUNTS.User_No
           LC_GLDESC
           LC_CURDESC
      WITH FRAME MAIN-UPDATE-FRAME.

  FIND ADDRESS WHERE ADDRESS.PIN = LI_PIN
                 AND ADDRESS.Adr_Seq = ACCOUNTS.Adr_Seq NO-LOCK NO-ERROR.
  RUN Fill_Address.
  EDITOR-2:SCREEN-VALUE = lc_Address.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Entity's Account */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ACCOUNTS.Acc_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Acc_Name MAIN-WIN
ON LEAVE OF ACCOUNTS.Acc_Name IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
  {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME ACCOUNTS.Acc_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Acc_Status MAIN-WIN
ON VALUE-CHANGED OF ACCOUNTS.Acc_Status IN FRAME MAIN-FRAME /* Stopped */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ACCOUNTS.Acc_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Acc_Status MAIN-WIN
ON RETURN OF ACCOUNTS.Acc_Status IN FRAME MAIN-UPDATE-FRAME /* Stopped */
DO:
   {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Acc_Status MAIN-WIN
ON VALUE-CHANGED OF ACCOUNTS.Acc_Status IN FRAME MAIN-UPDATE-FRAME /* Stopped */
DO:
  Assign ACCOUNTS.Acc_SDate = TODAY
         ACCOUNTS.Acc_SDate:SCREEN-VALUE = string(TODAY, "99/99/9999").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ACCOUNTS.Adr_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Adr_Seq MAIN-WIN
ON HELP OF ACCOUNTS.Adr_Seq IN FRAME MAIN-UPDATE-FRAME /* Address */
DO:
  {incl\FldHelp.i "help\adr_no.w(LI_PIN,True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Adr_Seq MAIN-WIN
ON LEAVE OF ACCOUNTS.Adr_Seq IN FRAME MAIN-UPDATE-FRAME /* Address */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      LC_Address = CRLF + CRLF + " NOT RELATED TO AN ADDRESS! ".
   END.
   ELSE DO:
      FIND ADDRESS WHERE ADDRESS.PIN     = LI_PIN
                     AND ADDRESS.Adr_Seq = {&SELF-NAME} NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ADDRESS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      RUN Fill_Address.
   END.
   EDITOR-2:SCREEN-VALUE = LC_Address.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Balances
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Balances MAIN-WIN
ON CHOOSE OF Bn_Balances IN FRAME MAIN-FRAME /* Balances Details */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\AcBal.w (BUFFER ACCOUNTS).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Statement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Statement MAIN-WIN
ON CHOOSE OF Bn_Statement IN FRAME MAIN-FRAME /* Statement of Account */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\AcSOA.w (BUFFER ACCOUNTS, ?).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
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
      MESSAGE "PIN Status Must Be NORMAL."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   {incl\TM-Add.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME /* Help */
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ACCOUNTS.GL_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.GL_No MAIN-WIN
ON HELP OF ACCOUNTS.GL_No IN FRAME MAIN-UPDATE-FRAME /* Ledger A/c */
DO:
  &SCOPED-DEFINE DESC-FIELD         LC_GLDESC
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl\GLSHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.GL_No MAIN-WIN
ON LEAVE OF ACCOUNTS.GL_No IN FRAME MAIN-UPDATE-FRAME /* Ledger A/c */
DO:
  ASSIGN {&SELF-NAME}.
  {incl\IFHelpGo.i}
  FIND CHART WHERE CHART.GL_NO = ACCOUNTS.GL_NO NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CHART OR
     NOT CHART.GL_3RDParty THEN DO:
     {incl\Message.i "GL0002"}
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ELSE DO WITH FRAME MAIN-UPDATE-FRAME:
     ASSIGN  LC_GLDESC         = CHART.GL_DESC
             ACCOUNTS.CUR_CODE = CHART.CUR_CODE.
     DISPLAY LC_GLDESC
             ACCOUNTS.CUR_CODE.
     RUN lib\GetCyDes.p (CHART.Cur_Code, yes, OUTPUT LC_WORK).
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
     ASSIGN LC_CurDesc              = ENTRY(1, LC_WORK)
            LC_CurDesc:SCREEN-VALUE = LC_CurDesc.
     
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_SOAFRQ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SOAFRQ MAIN-WIN
ON VALUE-CHANGED OF LC_SOAFRQ IN FRAME MAIN-UPDATE-FRAME
DO:
  Assign ACCOUNTS.SOA_Frq = self:SCREEN-VALUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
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
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE ACCOUNTS THEN DO:
      ASSIGN Bn_Balances:SENSITIVE  = (ENTRY(1,Bn_Balances:PRIVATE-DATA) = "1")
             Bn_Statement:SENSITIVE = (ENTRY(1,Bn_Statement:PRIVATE-DATA) = "1").
      IF ACCOUNTS.Cur_Code = CY_LC_Code
         THEN Assign LD_FC-Bal:VISIBLE IN FRAME MAIN-FRAME  = no
                     LD_Rate:VISIBLE IN FRAME MAIN-FRAME    = no.
         ELSE Assign LD_FC-Bal:VISIBLE IN FRAME MAIN-FRAME  = yes
                     LD_Rate:VISIBLE IN FRAME MAIN-FRAME    = yes.
   END.
   ELSE DO:
      ASSIGN Bn_Balances:SENSITIVE  = no
             Bn_Statement:SENSITIVE = no.
      HIDE {&LIST-1} 
        IN FRAME {&FRAME-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND PERSONS WHERE RECID(PERSONS) = ENTITY-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.
ASSIGN LI_PIN       = PERSONS.PIN
       LI_MPIN      = LI_PIN
       LC_FullName  = {incl\FullName.i}
       LD_LC-Bal:LABEL = CY_LC_Short
       LC_MName     = LC_FullName.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\NoWindow.i}
&ELSE
{incl\UIB_Now.i}                         /* DO NOT REMOVE */
&ENDIF
ASSIGN CURRENT-WINDOW:TITLE = "Person Accounts".
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{acc\gl\accounts.msc}               /* MAIN  Table SPECIAL Code - Void file */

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
  HIDE FRAME MAIN-UPDATE-FRAME.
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
  DISPLAY Li_MPIN Lc_MName ld_FC-Bal ld_LC-Bal ld_Rate ld_CC-Bal ld_CC_Rate 
          lc_ChartDesc lc_Cur-Desc ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE ACCOUNTS THEN 
    DISPLAY ACCOUNTS.Open_Date ACCOUNTS.Last_Trans ACCOUNTS.Acc_SDate 
          ACCOUNTS.Acc_Status ACCOUNTS.Cur_Code 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW Bn_Balances Bn_Statement ACCOUNTS.Acc_Status 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LI_UPIN LC_FullName LC_GLDESC lc_CurDesc LC_SOAFRQ EDITOR-2 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE ACCOUNTS THEN 
    DISPLAY ACCOUNTS.Acc_Name ACCOUNTS.GL_No ACCOUNTS.Cur_Code ACCOUNTS.Adr_Seq 
          ACCOUNTS.Open_Date ACCOUNTS.SOA_Period ACCOUNTS.Acc_Status 
          ACCOUNTS.Acc_SDate ACCOUNTS.Last_Trans ACCOUNTS.User_No 
      WITH FRAME MAIN-UPDATE-FRAME.
  ENABLE ACCOUNTS.Acc_Name ACCOUNTS.GL_No LC_SOAFRQ ACCOUNTS.Adr_Seq 
         ACCOUNTS.Acc_Status B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Address MAIN-WIN 
PROCEDURE Fill_Address :
/* -----------------------------------------------------------
  Purpose:     Fill Address Editor
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   DEF VAR CRLF AS CHAR NO-UNDO.
   CRLF = chr(13) + chr(10).
   IF AVAILABLE ADDRESS THEN
      Assign lc_Address = (IF ADDRESS.CoName <> "" 
                              THEN ADDRESS.CoName + CRLF ELSE "") +
                          ADDRESS.Adr_Line1 + CRLF + 
                          ADDRESS.Adr_Line2 + CRLF + 
                          ADDRESS.Adr_Line3 + CRLF + 
                          "Postal Code: " + ADDRESS.Adr_Key + CRLF + 
                          (IF ADDRESS.Adr_POBOX <> ""
                              THEN "POBox: " + ADDRESS.Adr_Pobox + CRLF 
                              ELSE "") + 
                          (IF ADDRESS.Adr_Telex <> ""
                              THEN "Telex: " + ADDRESS.Adr_Telex + CRLF 
                              ELSE "") + 
                          "Phones: " + ADDRESS.Adr_Phone[1] +
                                 " " + ADDRESS.Adr_Phone[2] +
                                 " " + ADDRESS.Adr_Phone[3] + CRLF + 
                          "Faxes: " + ADDRESS.Adr_Fax[1] +
                                " " + ADDRESS.Adr_Fax[2] + 
                                " " + ADDRESS.Adr_Fax[3].
   ELSE
      IF INTEGER(ACCOUNTS.Adr_Seq) = 0
         THEN Assign lc_Address = CRLF + CRLF + " NOT RELATED TO AN ADDRESS! ".
         ELSE Assign lc_Address = CRLF + CRLF + " ERROR - ADDRESS NOT FOUND ON FILE! ".
  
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
  {incl\TM-IPUBt.i}
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


