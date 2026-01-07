&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B_CURRENCY FOR CURRENCY.
DEFINE BUFFER B_FUNDS FOR FUNDS.
DEFINE TEMP-TABLE T-FUNDBAL NO-UNDO LIKE FUNDBAL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\FundQuery.w
      PURPOSE:  Orders Processing
   PARAMETERS:  Input        None
                Output       None
       AUTHOR:  J.Roukoz
      CREATED:  December 08, 2001
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           FundQuery
&SCOPED-DEFINE MAIN-TABLE       fundbal
&SCOPED-DEFINE MAIN-KEY         fundbal.FISCAL_YEAR  
&SCOPED-DEFINE MAIN-BY-1        

&SCOPED-DEFINE MAIN-LOG         fundbal.Fiscal_Year
&SCOPED-DEFINE MAIN-WHERE       where fundbal.fiscal_year = string(LI_Fiscal) ~
                                  and fundbal.pin >= li_1pin AND FUNDBAL.PIN <= LI_2PIN ~
                                  AND (IF index("41",RS-pin) > 0 THEN FUNDBAL.ACC_KEY = "" ELSE ~
                                       (IF RS-pin = "2" THEN FUNDBAL.ACC_KEY <> "" AND SUBSTR(FUNDBAL.ACC_KEY,1,1) <> "#" ~
                                        ELSE FUNDBAL.ACC_KEY BEGINS LC_ACC)) ~
                                  AND CAN-DO(LC_FUND,FUNDBAL.FUNDCODE) NO-LOCK,~
                                EACH  CURRENCY WHERE CURRENCY.Cur_Code =  fundbal.Acc_CurCode NO-LOCK,~
                                EACH  funds WHERE funds.fundcode  = fundbal.fundcode and can-do(RS-fund, FUNDS.FundType)

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          fundbal.Fiscal_Year
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL            */
&SCOPED-DEFINE M-DEL-MSG         "Proceed with DELETE"
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */


/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = "By ,1".

DEF VAR LI_1PIN AS INT INIT 1 NO-UNDO.
DEF VAR LI_2PIN AS INT INIT 99999999 NO-UNDO.
DEF VAR LC_ACC  AS CHAR INIT ""  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FUNDBAL CURRENCY FUNDS T-FUNDBAL B_CURRENCY ~
B_FUNDS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW FUNDBAL.PIN FUNDBAL.Acc_Key ~
FUNDBAL.FundCode FUNDS.FundDesc CURRENCY.Cur_Short ~
FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14] ~
FUNDBAL.FD_PurValue[14] - FUNDBAL.FD_SalValue[14] FUNDBAL.FD_HoldUnit[14] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH FUNDBAL NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDBAL.Acc_CurCode NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = FUNDBAL.FundCode NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FUNDBAL NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDBAL.Acc_CurCode NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = FUNDBAL.FundCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FUNDBAL CURRENCY FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FUNDBAL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW FUNDS


/* Definitions for BROWSE TOT-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-TOT-BRW ~
IF AVAILABLE B_FUNDS THEN B_FUNDS.Fundcode ELSE "" ~
IF AVAILABLE B_FUNDS THEN B_FUNDS.FundDesc ELSE "" B_CURRENCY.Cur_Short ~
T-FUNDBAL.FD_PurUnit[14] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TOT-BRW 
&Scoped-define QUERY-STRING-TOT-BRW FOR EACH T-FUNDBAL NO-LOCK, ~
      EACH B_CURRENCY WHERE B_CURRENCY.Cur_Code = T-FUNDBAL.Acc_CurCode NO-LOCK, ~
      EACH B_FUNDS WHERE B_FUNDS.FundCode = T-FUNDBAL.FundCode OUTER-JOIN NO-LOCK ~
    BY T-FUNDBAL.Acc_CurCode ~
       BY T-FUNDBAL.FundCode
&Scoped-define OPEN-QUERY-TOT-BRW OPEN QUERY TOT-BRW FOR EACH T-FUNDBAL NO-LOCK, ~
      EACH B_CURRENCY WHERE B_CURRENCY.Cur_Code = T-FUNDBAL.Acc_CurCode NO-LOCK, ~
      EACH B_FUNDS WHERE B_FUNDS.FundCode = T-FUNDBAL.FundCode OUTER-JOIN NO-LOCK ~
    BY T-FUNDBAL.Acc_CurCode ~
       BY T-FUNDBAL.FundCode.
&Scoped-define TABLES-IN-QUERY-TOT-BRW T-FUNDBAL B_CURRENCY B_FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-TOT-BRW T-FUNDBAL
&Scoped-define SECOND-TABLE-IN-QUERY-TOT-BRW B_CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-TOT-BRW B_FUNDS


/* Definitions for FRAME MAIN-FRAME                                     */

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define FIELDS-IN-QUERY-MAIN-UPDATE-FRAME FUNDBAL.Fiscal_Year 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ~
FUNDBAL.Fiscal_Year 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-UPDATE-FRAME FUNDBAL
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-UPDATE-FRAME FUNDBAL
&Scoped-define QUERY-STRING-MAIN-UPDATE-FRAME FOR EACH FUNDBAL SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-UPDATE-FRAME OPEN QUERY MAIN-UPDATE-FRAME FOR EACH FUNDBAL SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-UPDATE-FRAME FUNDBAL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-UPDATE-FRAME FUNDBAL


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done LI_Fiscal Bn_PRINT RS-fund RS-pin Bn_Refresh ~
li_Pin MAIN-BRW Bn_qrytot Bn_FundBalance Bn_FundStatement 
&Scoped-Define DISPLAYED-OBJECTS LI_Fiscal RS-fund RS-pin li_Pin Desc_Pin ~
lc_pDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 lc_Fund Desc_fund 
&Scoped-define List-6 li_Pin Desc_Pin 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_FundBalance 
     LABEL "Account Balance..." 
     SIZE 26.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_FundStatement 
     LABEL "Account Statement..." 
     SIZE 26.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_PRINT 
     LABEL "Print Stock Position" 
     SIZE 24.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_qry 
     LABEL "Query ..." 
     SIZE 22 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_qrytot 
     LABEL "Query Totals" 
     SIZE 22 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Refresh 
     LABEL "Refresh" 
     SIZE 13.4 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE Desc_fund AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Desc_Pin AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_Fund AS CHARACTER FORMAT "X(10)":U INITIAL "*" 
     LABEL "F/I" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_pDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Fiscal AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Fiscal" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.2 BY 1 TOOLTIP "Fiscal Year"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE li_Pin AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "Pin" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE RS-fund AS CHARACTER INITIAL "*" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", "*",
"General", "1",
"Investment", "2",
"Internal", "3"
     SIZE 15.8 BY 4
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE RS-pin AS CHARACTER INITIAL "2" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", "0",
"Company", "1",
"Company Fees", "3",
"Customer", "2",
"Fund Manager", "4"
     SIZE 19 BY 4.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.2 BY 4.62.

DEFINE RECTANGLE RECT-155
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.2 BY 4.62.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 138 BY 2.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 75.6 BY 1.81.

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
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      FUNDBAL, 
      CURRENCY, 
      FUNDS SCROLLING.

DEFINE QUERY TOT-BRW FOR 
      T-FUNDBAL, 
      B_CURRENCY, 
      B_FUNDS SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      FUNDBAL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      FUNDBAL.PIN COLUMN-LABEL "Pin" FORMAT ">>>>>>>>":U COLUMN-FONT 4
            LABEL-FGCOLOR 1
      FUNDBAL.Acc_Key FORMAT "X(20)":U WIDTH 18 COLUMN-FONT 4 LABEL-FGCOLOR 1
      FUNDBAL.FundCode COLUMN-LABEL "F/I" FORMAT "X(10)":U
      FUNDS.FundDesc COLUMN-LABEL "F/I Name" FORMAT "X(31)":U WIDTH 29.6
            COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL " C / Y" FORMAT "X(7)":U
      FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14] COLUMN-LABEL "Units" FORMAT "(>>>,>>>,>>9.9<<<<<<<<<)":U
            WIDTH 20.6 COLUMN-FGCOLOR 5 LABEL-FGCOLOR 5
      FUNDBAL.FD_PurValue[14] - FUNDBAL.FD_SalValue[14] COLUMN-LABEL "Value" FORMAT "(>>>,>>>,>>>,>>9.99<)":U
            WIDTH 17.8 COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2
      FUNDBAL.FD_HoldUnit[14] COLUMN-LABEL "Hold  Units" FORMAT "(>>>,>>>,>>9.9<<<<<<<<<)":U
            COLUMN-FGCOLOR 3 LABEL-FGCOLOR 3 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 138 BY 12.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.

DEFINE BROWSE TOT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TOT-BRW MAIN-WIN _STRUCTURED
  QUERY TOT-BRW NO-LOCK DISPLAY
      IF AVAILABLE B_FUNDS THEN B_FUNDS.Fundcode ELSE "" COLUMN-LABEL "F/I" FORMAT "X(12)":U
            COLUMN-FONT 8
      IF AVAILABLE B_FUNDS THEN B_FUNDS.FundDesc ELSE "" COLUMN-LABEL "Description" FORMAT "x(40)":U
            WIDTH 34.4
      B_CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(7)":U COLUMN-FONT 8
      T-FUNDBAL.FD_PurUnit[14] COLUMN-LABEL "Units" FORMAT "(>>>,>>>,>>9.9<<<<<<<<<)":U
            WIDTH 22.6 COLUMN-FGCOLOR 5 COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 82.8 BY 12.29
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.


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
         AT COL 47 ROW 4.19
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     FUNDBAL.Fiscal_Year AT ROW 2 COL 19 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
     B_OK_MAIN AT ROW 7.29 COL 3.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 7.29 COL 18.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 7.29 COL 46.8
     BN_Prev_Main AT ROW 7.29 COL 52.4
     BN_Next_Main AT ROW 7.29 COL 58
     BN_Last_Main AT ROW 7.29 COL 63.6
     B_HELP_MAIN AT ROW 7.29 COL 70.6 HELP
          "Help"
     RECT-8 AT ROW 7 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 23.6 ROW 3.71
         SIZE 78 BY 9.19
         TITLE "Process Detail".

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 4.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.52 COL 15.4 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.52 COL 21 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 117 HELP
          "Change Order"
     B_Reports AT ROW 1.52 COL 122.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 128.2 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 133.8 HELP
          "Exit this Process"
     LI_Fiscal AT ROW 1.67 COL 57.4
     Bn_PRINT AT ROW 3.62 COL 115.6 HELP
          "Print Stock Position"
     RS-fund AT ROW 4 COL 4.4 NO-LABEL
     RS-pin AT ROW 4 COL 24 NO-LABEL
     lc_Fund AT ROW 5.95 COL 53.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Desc_fund AT ROW 5.95 COL 70.6 COLON-ALIGNED NO-LABEL
     Bn_Refresh AT ROW 7.19 COL 127 HELP
          "Fund Refresh"
     li_Pin AT ROW 7.24 COL 53.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Desc_Pin AT ROW 7.24 COL 70.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 8.43 COL 2.8 HELP
          "Select Waiting Orders"
     TOT-BRW AT ROW 8.43 COL 58
     Bn_qrytot AT ROW 21 COL 57.8 HELP
          "Query Totals"
     Bn_qry AT ROW 21 COL 57.8 HELP
          "Return to Query"
     Bn_FundBalance AT ROW 21 COL 84.2 HELP
          "Fund Balance"
     Bn_FundStatement AT ROW 21 COL 114 HELP
          "Fund Statement of Account"
     lc_pDesc AT ROW 21.1 COL 1.6 COLON-ALIGNED NO-LABEL
     ORDER-FILL AT ROW 1.67 COL 83.4 COLON-ALIGNED NO-LABEL
     RECT-154 AT ROW 3.62 COL 22
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-155 AT ROW 3.62 COL 2.8
     " F/ I" VIEW-AS TEXT
          SIZE 5.2 BY .67 AT ROW 3.33 COL 4
          FGCOLOR 1 FONT 4
     " PIN" VIEW-AS TEXT
          SIZE 6 BY .67 AT ROW 3.33 COL 23.6
          FGCOLOR 1 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.4 BY 21.38
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B_CURRENCY B "?" ? ims CURRENCY
      TABLE: B_FUNDS B "?" ? ims FUNDS
      TABLE: T-FUNDBAL T "?" NO-UNDO ims FUNDBAL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "F/I Query"
         COLUMN             = 12.4
         ROW                = 2.24
         HEIGHT             = 21.38
         WIDTH              = 141.4
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Desc_Pin MAIN-FRAME */
/* BROWSE-TAB TOT-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR BUTTON Bn_qry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_qry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR FILL-IN Desc_fund IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       Desc_fund:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN Desc_Pin IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN lc_Fund IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       lc_Fund:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN lc_pDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Fiscal IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN li_Pin IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-154 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-155 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE TOT-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOT-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
       TOT-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODFUND-FORM".

/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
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
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FUNDBAL,ims.CURRENCY WHERE ims.FUNDBAL ...,ims.FUNDS WHERE ims.FUNDBAL ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,"
     _JoinCode[2]      = "CURRENCY.Cur_Code = FUNDBAL.Acc_CurCode"
     _JoinCode[3]      = "FUNDS.FundCode = FUNDBAL.FundCode"
     _FldNameList[1]   > ims.FUNDBAL.PIN
"FUNDBAL.PIN" "Pin" ">>>>>>>>" "integer" ? ? 4 ? 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.FUNDBAL.Acc_Key
"FUNDBAL.Acc_Key" ? ? "character" ? ? 4 ? 1 ? no ? no no "18" yes no no "U" "" ""
     _FldNameList[3]   > ims.FUNDBAL.FundCode
"FUNDBAL.FundCode" "F/I" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.FUNDS.FundDesc
"FUNDS.FundDesc" "F/I Name" "X(31)" "character" ? ? 4 ? ? ? no ? no no "29.6" yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14]" "Units" "(>>>,>>>,>>9.9<<<<<<<<<)" ? ? 5 ? ? 5 ? no ? no no "20.6" yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"FUNDBAL.FD_PurValue[14] - FUNDBAL.FD_SalValue[14]" "Value" "(>>>,>>>,>>>,>>9.99<)" ? ? 2 ? ? 2 ? no ? no no "17.8" yes no no "U" "" ""
     _FldNameList[8]   > ims.FUNDBAL.FD_HoldUnit[14]
"FUNDBAL.FD_HoldUnit[14]" "Hold  Units" "(>>>,>>>,>>9.9<<<<<<<<<)" "decimal" ? 3 ? 15 3 ? no "" no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _TblList          = "ims.FUNDBAL"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TOT-BRW
/* Query rebuild information for BROWSE TOT-BRW
     _TblList          = "Temp-Tables.T-FUNDBAL,ims.B_CURRENCY WHERE Temp-Tables.T-FUNDBAL ...,ims.B_FUNDS WHERE Temp-Tables.T-FUNDBAL ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",, OUTER"
     _OrdList          = "Temp-Tables.T-FUNDBAL.Acc_CurCode|yes,Temp-Tables.T-FUNDBAL.FundCode|yes"
     _JoinCode[2]      = "B_CURRENCY.Cur_Code = T-FUNDBAL.Acc_CurCode"
     _JoinCode[3]      = "B_FUNDS.FundCode = T-FUNDBAL.FundCode"
     _FldNameList[1]   > "_<CALC>"
"IF AVAILABLE B_FUNDS THEN B_FUNDS.Fundcode ELSE """"" "F/I" "X(12)" ? ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF AVAILABLE B_FUNDS THEN B_FUNDS.FundDesc ELSE """"" "Description" "x(40)" ? ? ? ? ? ? ? no ? no no "34.4" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"B_CURRENCY.Cur_Short" "C/Y" "X(7)" ? ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"T-FUNDBAL.FD_PurUnit[14]" "Units" "(>>>,>>>,>>9.9<<<<<<<<<)" ? ? 5 8 ? ? ? no ? no no "22.6" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE TOT-BRW */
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_FundBalance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FundBalance MAIN-WIN
ON CHOOSE OF Bn_FundBalance IN FRAME MAIN-FRAME /* Account Balance... */
DO:
   RUN AccountBalance.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FundStatement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FundStatement MAIN-WIN
ON CHOOSE OF Bn_FundStatement IN FRAME MAIN-FRAME /* Account Statement... */
DO:
   RUN AccountStatement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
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
&Scoped-define SELF-NAME Bn_PRINT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PRINT MAIN-WIN
ON CHOOSE OF Bn_PRINT IN FRAME MAIN-FRAME /* Print Stock Position */
DO:
    RUN INSUR\FUNDS\PRT_STKPOS.P.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_qry
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_qry MAIN-WIN
ON CHOOSE OF Bn_qry IN FRAME MAIN-FRAME /* Query ... */
DO:
   RUN QueryView.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_qrytot
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_qrytot MAIN-WIN
ON CHOOSE OF Bn_qrytot IN FRAME MAIN-FRAME /* Query Totals */
DO:
   RUN QueryTotals.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Refresh
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Refresh MAIN-WIN
ON CHOOSE OF Bn_Refresh IN FRAME MAIN-FRAME /* Refresh */
DO:
  /* if RS-pin = "2" and li_pin = 0 then li_pin = ?.  */
   RUN open_query.
   apply "entry" to main-brw.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN DO:
      IF FUNDS.FundType = "3" THEN
         DISABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
      ELSE
         ENABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
   END.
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


&Scoped-define SELF-NAME lc_Fund
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lc_Fund MAIN-WIN
ON HELP OF lc_Fund IN FRAME MAIN-FRAME /* F/I */
DO:
  &SCOPED-DEFINE DESC-FIELD   Desc_fund
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\FundType.w( FALSE, RS-FUND, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lc_Fund MAIN-WIN
ON LEAVE OF lc_Fund IN FRAME MAIN-FRAME /* F/I */
DO:
  ASSIGN LC_FUND.
  IF LC_FUND = "" THEN LC_FUND = "*".
  if lc_fund = "*" then Desc_fund:screen-value = "All F/I".
  else do:
     RUN LIB\GetFdDes.p(LC_FUND, YES,OUTPUT Desc_fund).
     IF RETURN-VALUE = "ERROR" THEN DO:
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
     ASSIGN Desc_fund:SCREEN-VALUE = ENTRY(1,Desc_fund).
  end.
  apply "choose" to bn_Refresh.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Fiscal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Fiscal MAIN-WIN
ON LEAVE OF LI_Fiscal IN FRAME MAIN-FRAME /* Fiscal */
DO:
   assign {&self-name}.
   if {&self-name} = 0 then assign {&self-name}:screen-value = gc_fiscal
                                   {&self-name}.
   apply "choose" to bn_Refresh.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME li_Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL li_Pin MAIN-WIN
ON HELP OF li_Pin IN FRAME MAIN-FRAME /* Pin */
DO:
  &SCOPED-DEFINE DESC-FIELD         Desc_Pin
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl\PINhelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL li_Pin MAIN-WIN
ON LEAVE OF li_Pin IN FRAME MAIN-FRAME /* Pin */
DO:
  IF LI_PIN:SCREEN-VALUE <> "0" THEN DO:
     &SCOPED-DEFINE DESC-FIELD         Desc_Pin
     &SCOPED-DEFINE DISPLAY-MSG        yes
     RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
     {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
     IF RETURN-VALUE = "ERROR" THEN DO:
       APPLY "HELP" TO SELF.
       RETURN NO-APPLY.
     END.
     &UNDEFINE DESC-FIELD
     &UNDEFINE DISPLAY-MSG
     assign li_pin
            li_1Pin = li_pin
            li_2Pin = li_pin.
  END.
  ELSE DO:
     assign li_pin
            Desc_Pin:SCREEN-VALUE = "All " + (if RS-pin = "4" then "Fund Managers" else "Customers")
            li_1Pin = 1
            li_2Pin = 99999999.
  END.
  apply "choose" to bn_Refresh.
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-fund
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-fund MAIN-WIN
ON VALUE-CHANGED OF RS-fund IN FRAME MAIN-FRAME
DO:
   assign {&self-name}.
   case RS-FUND:
      WHEN "*" THEN DO:
           LC_FUND = "*".
           HIDE {&LIST-5}.
           apply "choose" to bn_Refresh.
      END.
      OTHERWISE DO:
           VIEW {&LIST-5}.
           LC_FUND:SENSITIVE = YES.
           apply "leave" to lC_FUND.

      END.            
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-pin MAIN-WIN
ON VALUE-CHANGED OF RS-pin IN FRAME MAIN-FRAME
DO:
   assign {&self-name}.
   case RS-PIN:
     when "0" THEN DO:
          ASSIGN li_Pin = 0 li_1Pin = 0 li_2Pin = 99999999
                 LC_ACC = "".
          HIDE {&LIST-6}.
          apply "choose" to bn_Refresh.
     END.
     when "1" THEN DO:
          ASSIGN li_Pin = 0 li_1Pin = 0 li_2Pin = 0
                 LC_ACC = "".
          HIDE {&LIST-6}.
          apply "choose" to bn_Refresh.
     END.
     when "3" THEN DO:
          ASSIGN li_Pin = 0 li_1Pin = 0 li_2Pin = 99999999
                 LC_ACC = "#".
          HIDE {&LIST-6}.
          apply "choose" to bn_Refresh.
     END.
     when "4" THEN DO:
          LC_ACC = " ".
          VIEW {&LIST-6}.
          apply "leave" to li_pin.
     END.
     OTHERWISE DO:
          LC_ACC = "".
          VIEW {&LIST-6}.
         apply "leave" to li_pin.
     END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TOT-BRW
&Scoped-define SELF-NAME TOT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TOT-BRW MAIN-WIN
ON ROW-DISPLAY OF TOT-BRW IN FRAME MAIN-FRAME
DO:
  IF NOT AVAILABLE B_Funds THEN DO:
     ASSIGN B_CURRENCY.CUR_SHORT:BGCOLOR IN BROWSE TOT-BRW = 14
            T-FUNDBAL.FD_PURUNIT[14]:BGCOLOR IN BROWSE TOT-BRW = 14.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{INSUR\FUNDS\fundquery.msc}                   /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AccountBalance MAIN-WIN 
PROCEDURE AccountBalance :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE fundbal THEN RETURN "".
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDbal.w (fundbal.pin,fundbal.Acc_key,Fundbal.FundCode).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AccountStatement MAIN-WIN 
PROCEDURE AccountStatement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

def var ld_sdate as date no-undo.
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE fundbal THEN RETURN "".
   ld_sdate = DATE(MONTH(TODAY),1, YEAR(TODAY)).
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (fundbal.PIN,fundbal.Acc_Key,fundbal.Fundcode, LD_sDate).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY LI_Fiscal RS-fund RS-pin li_Pin Desc_Pin lc_pDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         LI_Fiscal Bn_PRINT RS-fund RS-pin Bn_Refresh li_Pin MAIN-BRW Bn_qrytot 
         Bn_FundBalance Bn_FundStatement 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE FUNDBAL THEN 
    DISPLAY FUNDBAL.Fiscal_Year 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE FUNDBAL.Fiscal_Year B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\Funds\Process_orders.oqr

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE QueryTotals MAIN-WIN 
PROCEDURE QueryTotals :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_C_UNIT AS DEC    NO-UNDO.
DEF VAR LD_F_UNIT AS DEC    NO-UNDO.
FOR EACH T-FUNDBAL:
    DELETE T-FUNDBAL.
END.
DO WITH FRAME MAIN-FRAME:
   FOR EACH fundbal {&MAIN-WHERE} NO-LOCK
       BREAK BY FUNDBAL.Acc_CurCode
             BY FUNDBAL.FUNDCODE:
       IF FIRST-OF(FUNDBAL.Acc_CurCode) THEN LD_C_UNIT = 0.
       IF FIRST-OF(FUNDBAL.FUNDCODE)    THEN LD_F_UNIT = 0.
       LD_C_UNIT = LD_C_UNIT + (FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14]).
       LD_F_UNIT = LD_F_UNIT + (FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14]).
       IF LAST-OF(FUNDBAL.FUNDCODE)    THEN DO:
           CREATE T-FUNDBAL.
           ASSIGN T-FUNDBAL.FUNDCODE       = FUNDBAL.FUNDCODE
                  T-FUNDBAL.Acc_CurCode    = FUNDBAL.Acc_CurCode
                  T-FUNDBAL.FD_PurUnit[14] = LD_F_UNIT.
       END.
       IF LAST-OF(FUNDBAL.Acc_CurCode) THEN DO:
           CREATE T-FUNDBAL.
           ASSIGN T-FUNDBAL.FUNDCODE       = "__"
                  T-FUNDBAL.Acc_CurCode    = FUNDBAL.Acc_CurCode
                  T-FUNDBAL.FD_PurUnit[14] = LD_C_UNIT.
       END.
   END.
   {&OPEN-QUERY-TOT-BRW}
   HIDE MAIN-BRW.
   VIEW TOT-BRW.
   assign Bn_qrytot:visible = no
          Bn_FundBalance:sensitive = no
          Bn_FundStatement:sensitive = no
          Bn_Refresh:sensitive = no
          li_Pin:sensitive = no
          lc_Fund:sensitive = no
          RS-pin:sensitive = no
          RS-fund:sensitive = no
          tot-brw:sensitive = yes
          Bn_qry:visible = yes
          Bn_qry:sensitive = yes
          lc_pDesc:visible = no
          .
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE QueryView MAIN-WIN 
PROCEDURE QueryView :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   HIDE TOT-BRW.
   VIEW MAIN-BRW.
   assign Bn_qry:visible = no
          Bn_qrytot:visible = yes
          Bn_FundBalance:sensitive = yes
          Bn_FundStatement:sensitive = yes
          Bn_Refresh:sensitive = yes
          li_Pin:sensitive = yes
          lc_Fund:sensitive = yes
          RS-pin:sensitive = yes
          RS-fund:sensitive = yes
          lc_pDesc:visible = yes
          .
END.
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
  ASSIGN B_ADD:SENSITIVE    = NO
         B_EDIT:SENSITIVE   = NO
         B_DELETE:SENSITIVE = NO
         B_OPEN:SENSITIVE   = NO
         Bn_FundStatement:SENSITIVE = (ENTRY(1,Bn_FundStatement:PRIVATE-DATA) = "1" AND AVAILABLE fundbal)
         Bn_FundBalance:SENSITIVE   = (ENTRY(1,Bn_FundBalance:PRIVATE-DATA) = "1"   AND AVAILABLE fundbal)
         BN_PRINT:SENSITIVE         = (ENTRY(1,Bn_FundBalance:PRIVATE-DATA) = "1"   AND AVAILABLE fundbal).
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

