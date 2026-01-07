&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-ALPINSCVR NO-UNDO LIKE alpinscvr
       Field cvrDesc as char
       FIELD CvrOrder as char
       FIELD GENDER AS CHAR
       FIELD DOBIRTH AS DATE
       FIELD INSAGE    AS INT
       FIELD PROF_CODE AS INT
       FIELD FqSar AS DEC
       FIELD YrSar AS DEC.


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

&SCOPED-DEFINE MODULE           RiskStl
&SCOPED-DEFINE MAIN-TABLE       ORDRisk
&SCOPED-DEFINE MAIN-KEY         ORDRisk.RskDate
&SCOPED-DEFINE MAIN-BY-1        

&SCOPED-DEFINE MAIN-LOG         STRING(ORDRisk.RskDate)
&SCOPED-DEFINE MAIN-WHERE       where ORDRisk.RskDate  = F_DATE NO-LOCK, ~
                                EACH  ORDTRN WHERE ORDTRN.Fiscal_year  = ORDRisk.Ord_Fiscal ~
                                               AND ORDTRN.Station_no   = ORDRisk.Ord_Station ~
                                               AND ORDTRN.order_No     = ORDRisk.Ord_No ~
                                               AND ORDTRN.OrdTrn_Seq   = 1   NO-LOCK, ~
                                EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode ~
                                             AND FUNDS.FundType       <> "3"  NO-LOCK, ~
                                EACH PERSONS OF ORDTRN NO-LOCK, ~
                                EACH CURRENCY OF FUNDS

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          ORDRisk.ORD_FISCAL
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL            */
&SCOPED-DEFINE M-DEL-MSG         "Proceed with DELETE"
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */


/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.             
&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = "By ,1".

DEF VAR PD_DATE AS DATE NO-UNDO.

DEF VAR cAccountNo  AS CHAR NO-UNDO.
DEF VAR Lc_FRQ      AS CHAR NO-UNDO.
DEF VAR Lc_FeeStr   AS CHAR NO-UNDO.
DEF VAR Lc_RiStr    AS CHAR NO-UNDO.
DEF VAR dBalUnits   AS DEC  NO-UNDO.
DEF VAR dBalValue   AS DEC  NO-UNDO.
DEF VAR dUnitsHeld  AS DEC  NO-UNDO.
DEF VAR Ld_Dsc      AS dec  NO-UNDO.
def var li_eom      as int  no-undo.
DEF VAR LC_FISCAL   AS CHAR NO-UNDO.
DEF VAR LD_LstPcss  as date no-undo.
DEF VAR LI_SEQ      AS INT  NO-UNDO.
DEF VAR LD_FEES     AS DEC  NO-UNDO.
DEF VAR LD_com      AS DEC  NO-UNDO.
DEF VAR LD_RFEES    AS DEC  NO-UNDO.
DEF VAR LI_yr_nod   AS INT  NO-UNDO.
DEF BUFFER SEMA-CODE FOR CODES.

DEF VAR LC_PROD     AS CHAR NO-UNDO.
DEF VAR LC_PRDSTR   AS CHAR NO-UNDO.
DEF VAR LI_STRNO    AS INT  NO-UNDO.
DEF VAR LI_SERNO    AS INT  NO-UNDO.
DEF VAR LI_POLNO    AS INT  NO-UNDO.
DEF VAR LI_ACCPIN   AS INT  NO-UNDO.
DEF VAR LL_prepare  AS LOG  NO-UNDO.
DEF VAR LL_alert    AS LOG  NO-UNDO.

DEF BUFFER B-ORDTRN FOR ORDTRN.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CVR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ALPINSCVR ORDRisk ORDTRN FUNDS PERSONS ~
CURRENCY

/* Definitions for BROWSE CVR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-CVR-BRW T-ALPINSCVR.PIN T-ALPINSCVR.cvrDesc T-ALPINSCVR.SI_AMT T-ALPINSCVR.CVRRATE T-ALPINSCVR.FqSAR   
&Scoped-define ENABLED-FIELDS-IN-QUERY-CVR-BRW   
&Scoped-define SELF-NAME CVR-BRW
&Scoped-define QUERY-STRING-CVR-BRW FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = INT(ENTRY(2, ~
      ORDTRN.ACC_KEY, ~
      "/")) NO-LOCK BY T-ALPINSCVR.PIN BY T-ALPINSCVR.CVRORDER
&Scoped-define OPEN-QUERY-CVR-BRW OPEN QUERY CVR-BRW FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = INT(ENTRY(2, ~
      ORDTRN.ACC_KEY, ~
      "/")) NO-LOCK BY T-ALPINSCVR.PIN BY T-ALPINSCVR.CVRORDER.
&Scoped-define TABLES-IN-QUERY-CVR-BRW T-ALPINSCVR
&Scoped-define FIRST-TABLE-IN-QUERY-CVR-BRW T-ALPINSCVR


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ORDTRN.PIN ORDTRN.Acc_Key ~
ORDTRN.FundCode CURRENCY.Cur_Short ORDTRN.OrdTrn_Unit ORDTRN.OrdTrn_Value 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ORDRisk NO-LOCK, ~
      EACH ORDTRN WHERE ORDTRN.OrdTrn_Fiscal = ORDrisk.Ord_Fiscal ~
AND ORDTRN.OrdTrn_Station = ORDrisk.Ord_Station ~
AND ORDTRN.OrdTrn_No = ORDrisk.Ord_No NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK, ~
      EACH PERSONS OF ORDTRN NO-LOCK, ~
      EACH CURRENCY OF FUNDS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ORDRisk NO-LOCK, ~
      EACH ORDTRN WHERE ORDTRN.OrdTrn_Fiscal = ORDrisk.Ord_Fiscal ~
AND ORDTRN.OrdTrn_Station = ORDrisk.Ord_Station ~
AND ORDTRN.OrdTrn_No = ORDrisk.Ord_No NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK, ~
      EACH PERSONS OF ORDTRN NO-LOCK, ~
      EACH CURRENCY OF FUNDS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ORDRisk ORDTRN FUNDS PERSONS ~
CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ORDRisk
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW ORDTRN
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW FUNDS
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW PERSONS
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done F_DATE MAIN-BRW CVR-BRW Bn_MgtPrint ~
Bn_FundBalance Bn_FundStatement 
&Scoped-Define DISPLAYED-OBJECTS F_DATE F_DISPL F_name F_fund 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_FundBalance 
     LABEL "Account Balance..." 
     SIZE 23 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_FundStatement 
     LABEL "Account Statement..." 
     SIZE 23 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_MgtPrint 
     LABEL "Print ..." 
     SIZE 14.4 BY 1.14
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

DEFINE VARIABLE F_DATE AS DATE FORMAT "99/99/9999":U 
     LABEL "Process Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_DISPL AS CHARACTER FORMAT "X(60)":U 
     VIEW-AS FILL-IN 
     SIZE 51.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_fund AS CHARACTER FORMAT "X(50)":U 
     LABEL "F/I" 
      VIEW-AS TEXT 
     SIZE 56.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_name AS CHARACTER FORMAT "X(50)":U 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 56.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 92.6 BY 2.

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
DEFINE QUERY CVR-BRW FOR 
      T-ALPINSCVR SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ORDRisk, 
      ORDTRN, 
      FUNDS, 
      PERSONS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CVR-BRW MAIN-WIN _FREEFORM
  QUERY CVR-BRW DISPLAY
      T-ALPINSCVR.PIN
      T-ALPINSCVR.cvrDesc COLUMN-LABEL "Cover" FORMAT "X(30)"
      T-ALPINSCVR.SI_AMT COLUMN-LABEL "Sum Insured" FORMAT ">>>,>>>,>>>,>>9"
      T-ALPINSCVR.CVRRATE
      T-ALPINSCVR.FqSAR COLUMN-LABEL "Risk" FORMAT ">>>,>>>,>>9.99"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 92 BY 4.33
         FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ORDTRN.PIN COLUMN-LABEL "Pin" FORMAT ">>>>>>>9":U
      ORDTRN.Acc_Key FORMAT "X(20)":U
      ORDTRN.FundCode COLUMN-LABEL "F/I" FORMAT "X(12)":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)":U
      ORDTRN.OrdTrn_Unit COLUMN-LABEL "Units" FORMAT "->>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 15 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      ORDTRN.OrdTrn_Value COLUMN-LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 21 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 92 BY 12.33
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
         AT COL 16 ROW 14.86
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     ORDRisk.Ord_Fiscal AT ROW 2 COL 31 COLON-ALIGNED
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
         AT COL 6.6 ROW 3.76
         SIZE 78 BY 9.19
         TITLE "Process Detail".

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.57 COL 4.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.57 COL 9.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.57 COL 15.4 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.57 COL 21 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.57 COL 71 HELP
          "Change Order"
     B_Reports AT ROW 1.57 COL 76.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 82.2 HELP
          "Help"
     Btn_Done AT ROW 1.57 COL 87.8 HELP
          "Exit this Process"
     F_DATE AT ROW 1.67 COL 44 COLON-ALIGNED
     MAIN-BRW AT ROW 3.38 COL 3
     CVR-BRW AT ROW 15.91 COL 3
     Bn_MgtPrint AT ROW 20.48 COL 3 HELP
          "Print Mgt Fees Reports"
     Bn_FundBalance AT ROW 20.48 COL 72 HELP
          "Fund Balance"
     F_DISPL AT ROW 20.57 COL 17 COLON-ALIGNED NO-LABEL
     Bn_FundStatement AT ROW 22 COL 72 HELP
          "Fund Statement of Account"
     ORDER-FILL AT ROW 4.24 COL 60.2 COLON-ALIGNED NO-LABEL
     F_name AT ROW 21.86 COL 11.8 COLON-ALIGNED
     F_fund AT ROW 22.57 COL 11.8 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.19 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 95.8 BY 22.91
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-ALPINSCVR T "?" NO-UNDO ims alpinscvr
      ADDITIONAL-FIELDS:
          Field cvrDesc as char
          FIELD CvrOrder as char
          FIELD GENDER AS CHAR
          FIELD DOBIRTH AS DATE
          FIELD INSAGE    AS INT
          FIELD PROF_CODE AS INT
          FIELD FqSar AS DEC
          FIELD YrSar AS DEC
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Risk Premium Settlement"
         COLUMN             = 31.6
         ROW                = 1.86
         HEIGHT             = 22.91
         WIDTH              = 96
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
   NOT-VISIBLE                                                          */
/* BROWSE-TAB MAIN-BRW F_DATE MAIN-FRAME */
/* BROWSE-TAB CVR-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR FILL-IN F_DISPL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_fund IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_name IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CVR-BRW
/* Query rebuild information for BROWSE CVR-BRW
     _START_FREEFORM
OPEN QUERY CVR-BRW FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = INT(ENTRY(2,ORDTRN.ACC_KEY,"/")) NO-LOCK BY T-ALPINSCVR.PIN BY T-ALPINSCVR.CVRORDER.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE CVR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ORDRisk,ims.ORDTRN WHERE ims.ORDRisk ...,ims.FUNDS WHERE ims.ORDTRN ...,ims.PERSONS OF ims.ORDTRN,ims.CURRENCY OF ims.FUNDS"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,,"
     _JoinCode[2]      = "ORDTRN.OrdTrn_Fiscal = ORDrisk.Ord_Fiscal
AND ORDTRN.OrdTrn_Station = ORDrisk.Ord_Station
AND ORDTRN.OrdTrn_No = ORDrisk.Ord_No"
     _JoinCode[3]      = "FUNDS.FundCode = ORDTRN.FundCode"
     _FldNameList[1]   > ims.ORDTRN.PIN
"ORDTRN.PIN" "Pin" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.ORDTRN.Acc_Key
     _FldNameList[3]   > ims.ORDTRN.FundCode
"ORDTRN.FundCode" "F/I" "X(12)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? ? ? ? ? ? no "Currency" no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.ORDTRN.OrdTrn_Unit
"ORDTRN.OrdTrn_Unit" "Units" ? "decimal" ? 4 ? 15 1 ? no ? no no "15" yes no no "U" "" ""
     _FldNameList[6]   > ims.ORDTRN.OrdTrn_Value
"ORDTRN.OrdTrn_Value" "Value" ? "decimal" ? 4 ? 15 1 ? no ? no no "21" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_MgtPrint
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MgtPrint MAIN-WIN
ON CHOOSE OF Bn_MgtPrint IN FRAME MAIN-FRAME /* Print ... */
DO:
   RUN MgtPrint.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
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


&Scoped-define BROWSE-NAME CVR-BRW
&Scoped-define SELF-NAME CVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVR-BRW MAIN-WIN
ON ENTRY OF CVR-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_DATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_DATE MAIN-WIN
ON LEAVE OF F_DATE IN FRAME MAIN-FRAME /* Process Date */
DO:
  ASSIGN F_DATE NO-ERROR.
  RUN OPEN_QUERY.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   RUN FILL_TEMP.
   {&OPEN-QUERY-CVR-BRW}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CVR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{INSUR\FUNDS\Stl_Risk.msc}                   /* MAIN  Table SPECIAL Code - Void file */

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
   IF NOT AVAILABLE ordtrn THEN RETURN "".
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDbal.w (ordtrn.pin,ordtrn.Acc_key,ordtrn.FundCode).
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
   IF NOT AVAILABLE ordtrn THEN RETURN "".
   ld_sdate = DATE(MONTH(F_DATE),1, YEAR(F_DATE)).
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (ordtrn.PIN,ordtrn.Acc_Key,ordtrn.Fundcode, LD_sDate).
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
  DISPLAY F_DATE F_DISPL F_name F_fund 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done F_DATE 
         MAIN-BRW CVR-BRW Bn_MgtPrint Bn_FundBalance Bn_FundStatement 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE ORDRisk THEN 
    DISPLAY ORDRisk.Ord_Fiscal 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDRisk.Ord_Fiscal B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_TEMP MAIN-WIN 
PROCEDURE FILL_TEMP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_PIN      AS INT      NO-UNDO.
DEF VAR LI_I        AS INT      NO-UNDO.
DEF VAR LC_COVER    AS CHAR     NO-UNDO.
DO TRANSACTION:
   IF AVAILABLE ORDRISK AND ORDRISK.RISK_AMT <> "" AND 
      NOT CAN-FIND(FIRST T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = INT(ENTRY(2,ORDTRN.ACC_KEY,"/")) NO-LOCK ) THEN DO:
   
      DO LI_WORK = 1 TO NUM-ENTRIES(ORDRISK.RISK_AMT,"|"):
         ASSIGN LC_WORK = ENTRY(LI_WORK,ORDRISK.RISK_AMT,"|")
                LI_PIN = INT(ENTRY(1,LC_WORK,":"))
                LC_WORK = ENTRY(2,LC_WORK,":").
         DO LI_I = 1 TO NUM-ENTRIES(LC_WORK,";"):
            LC_COVER = ENTRY(LI_I,LC_WORK,";").
            CREATE T-ALPINSCVR.
            ASSIGN T-ALPINSCVR.POL_SERNO = INT(ENTRY(2,ORDTRN.ACC_KEY,"/"))
                   T-ALPINSCVR.PIN       = LI_PIN
                   T-ALPINSCVR.COVER     = ENTRY(1,LC_COVER,"=")
                   T-ALPINSCVR.cvrDesc   = T-ALPINSCVR.COVER
                   LC_COVER              = ENTRY(2,LC_COVER,"=")
                   T-ALPINSCVR.SI_AMT    = DEC(ENTRY(1,LC_COVER))
                   T-ALPINSCVR.CVRRATE   = DEC(ENTRY(2,LC_COVER))
                   T-ALPINSCVR.FqSar     = DEC(ENTRY(3,LC_COVER))
                   .
         END.
      END.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockSema MAIN-WIN 
PROCEDURE LockSema :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
       FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                        AND SEMA-CODE.CODE     = "RISKPREMIUM"
                      EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SEMA-CODE THEN DO:
          IF LOCKED SEMA-CODE THEN RETURN "Another Station is Doing this Process".
          ELSE RETURN "Semaphore Record Not Created".
       END.
    END.
    FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "RISKPREMIUM"
                   NO-WAIT NO-ERROR.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MgtPrint MAIN-WIN 
PROCEDURE MgtPrint :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR NO-UNDO.
DEF VAR lc_work      AS CHAR NO-UNDO.
DEF VAR DESC_PIN     AS CHAR NO-UNDO.
DEF VAR lc_rep       AS CHAR NO-UNDO.
DEF VAR ld_brate     AS DEC  NO-UNDO.
DEF VAR ld_arate     AS DEC  NO-UNDO.

    /*
    LC_WORK    = "Mangement Fees Report,Mangement Fees List|1,2".
    RUN UTIL\INPRADIO.W ("2","Select Report",LC_WORK,
                               "You can select between ....",
                               INPUT-OUTPUT lc_rep, INPUT-OUTPUT ll_WORK).
    IF RETURN-VALUE = "ERROR" OR LL_WORK THEN RETURN "ERROR".
    */    
    FOR EACH DOCDET where DOCDET.DocType     = "STLRSK-" + GC_STATION    :
        DELETE DOCDET.
    END.
    
          FOR EACH {&MAIN-TABLE} 
              {&MAIN-WHERE} NO-LOCK:
              assign DESC_PIN = {incl\fullname.i}.
              CREATE DOCDET.
              ASSIGN DOCDET.DocType     = "STLRSK-" + GC_STATION
                     DOCDET.Det_Section = ""
                     DOCDET.Det_Seq     = ORDTRN.PIN 
                     DOCDET.Det_Fld1    = ORDTRN.Acc_Key
                     DOCDET.Det_Fld4    = ORDTRN.FundCode + "/" + FUNDS.FundDesc
                     DOCDET.Det_Fld2    = STRING(ORDTRN.ORDTRN_Unit  ,"->>>,>>>,>>9.9<<<<<<<<<")
                     DOCDET.Det_Fld3    = STRING(ORDTRN.ORDTRN_VALUE,"->>>,>>>,>>9.9<<<<<")
                     DOCDET.Det_Fld7    = DESC_PIN + " " + string(ORDTRN.PIN,">>>>>>>>9")
                     DOCDET.Det_Fld8    = currency.cur_short.
              
          END.
    find first DOCDET where DOCDET.DocType     = "STLRSK-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "ERROR".
    end.

      ASSIGN LC_DocType = "STLRSK-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = "STL-RiSK"
             lc_work    = "insur\reports\Reports.prl"
             LC_Program = LC_WORK .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "RISK PREMIUM...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
FOR EACH T-ALPINSCVR:
    DELETE T-ALPINSCVR.
END.
OPEN QUERY MAIN-BRW 
                  FOR EACH {&MAIN-TABLE} 
                      {&MAIN-WHERE} NO-LOCK
                      {&MAIN-By-1}.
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
         Bn_MgtPrint:sensitive = (ENTRY(1,Bn_MgtPrint:PRIVATE-DATA) = "1" AND AVAILABLE ORDRISK)
         .
  /*
  IF Bn_MgtPrint:sensitive AND AVAILABLE ORDHDR AND ORDHDR.ACC_KEY = "#FA_MGT#" AND ORDHDR.OrdHdr_Status <> "P" THEN
     Bn_MgtPrint:sensitive = NO.
  */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

