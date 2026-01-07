&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-CODES NO-UNDO LIKE CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  TABLES.W
  Description:  System Tables & Codes Maintenance
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           FUNDMR
/*&SCOPED-DEFINE SUB-MODULE       FUNDMR_DET*/
&SCOPED-DEFINE MAIN-TABLE       FUNDMR
&SCOPED-DEFINE MAIN-KEY         FUNDMR.MR_DATE
&SCOPED-DEFINE MAIN-LOG         STRING(FUNDMR.MR_DATE)
&SCOPED-DEFINE MAIN-WHERE       WHERE FUNDMR.MR_TYPE = RD_TYPE
&SCOPED-DEFINE MAIN-BY-1        BY FUNDMR.MR_DATE DESCENDING
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              FUNDMR.MR_Actg_Fiscal_Year
&SCOPED-DEFINE M-NXT-P          FUNDMR.MR_STATUS /*{&MAIN-KEY}*/
&SCOPED-DEFINE M-DESC           FUNDMR.MR_status
&SCOPED-DEFINE M-DEL-MSG        "Fund Mathematical Reserve As of: " + STRING({&MAIN-KEY},"99/99/9999") SKIP(1) ~
                                "Note: All of its {&CHILD-TABLE} will be Deleted too!" SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      YES
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no


&SCOPED-DEFINE CHILD-TABLE      FUNDMR_DET
&SCOPED-DEFINE CHILD-RELKEY     FUNDMR_det.MR_DATE
&SCOPED-DEFINE CHILD-KEY        FUNDMR_det.MR_DATE
&SCOPED-DEFINE CHILD-WHERE-DEL  WHERE FUNDMR_DET.MR_TYPE = FUNDMR.MR_TYPE 
&SCOPED-DEFINE CHILD-LOG        STRING(FUNDMR_det.MR_DATE)

&SCOPED-DEFINE CHILD-WHERE      WHERE FUNDMR_DET.MR_TYPE = FUNDMR.MR_TYPE  AND fundmr_det.mr_date = FUNDMR.MR_DATE NO-LOCK,~
                                EACH FUNDS    WHERE FUNDS.FUNDCODE    = FUNDMR_DET.FUNDCODE    NO-LOCK,~
                                EACH PRODUCT  WHERE PRODUCT.PRODUCT   = FUNDMR_DET.PRODUCT OUTER-JOIN NO-LOCK,~
                                EACH CURRENCY WHERE CURRENCY.CUR_CODE = FUNDMR_DET.CUR_CODE
/*&SCOPED-DEFINE CHILD-WHERE      WHERE FUNDMR_DET.MR_DATE = FUNDMR.MR_DATE NO-LOCK, ~
                                EACH FUNDS    WHERE FUNDS.FundCode    = FUNDMR_DET.FundCode NO-LOCK, ~
                                EACH PRODUCT  WHERE PRODUCT.Product   = FUNDMR_DET.Product  NO-LOCK, ~
                                EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDMR_DET.Cur_Code */
&SCOPED-DEFINE CHILD-BY-1       BY FUNDMR_DET.FundCode
&SCOPED-DEFINE CHILD-BY-2       BY FUNDMR_DET.Product
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE CKL              FUNDMR_DET.FundCode
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "Fund Mathematical Reserve As of: " + STRING({&MAIN-KEY},"99/99/9999")  SKIP(1)~
                                 "Detail " + STRING({&CHILD-KEY},"99/99/9999") SKIP(1)~
                                    "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          FUNDMR_DET.Product
&SCOPED-DEFINE CHILD-DISPLAY    string(FUNDMR.MR_DATE)

      
&SCOPED-DEFINE MANDATORY-LIST   FUNDMR.MR_STATUS
&SCOPED-DEFINE RETURN-LIST      FUNDMR.MR_STATUS


/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define & Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = "Execution Date,1".
                                /*
       LI_ORD_CHILD          = 2                       /* 2 Indexes for CHILD */
       LC_ORDLST_CHILD       = "Fund Code,1,Product,2"
       LL_CHILD_ORDER        = True                    /* Primary Index */
       LL_CHILD_ORDER        = False                   /* User-Selected Index */*/
       .
{incl\DQ-LOOKUP.I}
/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_TblList  AS CHAR     NO-UNDO.
DEF VAR LL_CanDoIt  AS LOG      NO-UNDO.
DEF VAR LC_CUR      AS CHAR     NO-UNDO.
DEF VAR LC_LC       AS CHAR     NO-UNDO.
DEF VAR LD_BAL      AS DEC      NO-UNDO.
DEF VAR LD_BAL_LOC  AS DEC      NO-UNDO.
DEF VAR LD_RATE     AS DEC      NO-UNDO.
DEF VAR LC_RATE     AS CHAR     NO-UNDO.
DEF VAR LC_rtlist   AS CHAR     NO-UNDO.
DEF VAR LC_msg      AS CHAR     NO-UNDO.

DEF BUFFER b-currency FOR currency.
DEF NEW SHARED TEMP-TABLE t-fundmr_DET NO-UNDO LIKE fundmr_DET.
DEF NEW SHARED TEMP-TABLE t-fundmr NO-UNDO LIKE fundmr.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FUNDMR_DET FUNDS PRODUCT CURRENCY FUNDMR

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW ~
FUNDMR_DET.FundCode + " / " + FUNDS.FundDesc ~
IF AVAILABLE PRODUCT THEN (FUNDMR_DET.Product + " / " + PRODUCT.Prod_Desc) ELSE "" ~
CURRENCY.Cur_Short FUNDMR_DET.FD_Unit_Bal FUNDMR_DET.MR_Value ~
FUNDMR_DET.MR_Rate FUNDMR_DET.FD_Value_Bal 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH FUNDMR_DET ~
      WHERE FUNDMR_DET.MR_TYPE = FUNDMR.MR_TYPE  ~
AND FUNDMR_DET.MR_DATE = FUNDMR.MR_DATE  NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = FUNDMR_DET.FundCode NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = FUNDMR_DET.Product OUTER-JOIN NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDMR_DET.Cur_Code NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH FUNDMR_DET ~
      WHERE FUNDMR_DET.MR_TYPE = FUNDMR.MR_TYPE  ~
AND FUNDMR_DET.MR_DATE = FUNDMR.MR_DATE  NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = FUNDMR_DET.FundCode NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = FUNDMR_DET.Product OUTER-JOIN NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDMR_DET.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW FUNDMR_DET FUNDS PRODUCT CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW FUNDMR_DET
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW FUNDS
&Scoped-define THIRD-TABLE-IN-QUERY-CHILD-BRW PRODUCT
&Scoped-define FOURTH-TABLE-IN-QUERY-CHILD-BRW CURRENCY


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW FUNDMR.MR_DATE 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH FUNDMR ~
      WHERE FUNDMR.MR_TYPE = rd_type NO-LOCK ~
    BY FUNDMR.MR_DATE DESCENDING
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FUNDMR ~
      WHERE FUNDMR.MR_TYPE = rd_type NO-LOCK ~
    BY FUNDMR.MR_DATE DESCENDING.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FUNDMR
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FUNDMR


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-CHILD-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS FUNDMR.MR_DATE FUNDMR_DET.Product ~
FUNDMR_DET.MR_DATE FUNDMR_DET.FundCode FUNDMR_DET.FD_Unit_Bal ~
FUNDMR_DET.Cur_Code 
&Scoped-define ENABLED-TABLES FUNDMR FUNDMR_DET
&Scoped-define FIRST-ENABLED-TABLE FUNDMR
&Scoped-define SECOND-ENABLED-TABLE FUNDMR_DET
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child 
&Scoped-Define DISPLAYED-FIELDS FUNDMR.MR_DATE FUNDMR_DET.Product ~
FUNDMR_DET.MR_DATE FUNDMR_DET.FundCode FUNDMR_DET.FD_Unit_Bal ~
FUNDMR_DET.Cur_Code 
&Scoped-define DISPLAYED-TABLES FUNDMR FUNDMR_DET
&Scoped-define FIRST-DISPLAYED-TABLE FUNDMR
&Scoped-define SECOND-DISPLAYED-TABLE FUNDMR_DET


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_DES ORDER-FILL FUNDMR.MR_RUNDATE FUNDMR.MR_RUNTIME 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_First_Child 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83 BY 1.86.

DEFINE BUTTON Bn_COMPUTE 
     LABEL "Show &Totals" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_CpMr 
     LABEL "&Mathematical Reserve..." 
     SIZE 27.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_doc 
     LABEL "View &Accounting..." 
     SIZE 19.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_FairValue 
     LABEL "&Fair Value Change..." 
     SIZE 24.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_PRDET 
     LABEL "Print &Detail" 
     SIZE 17 BY 1
     FONT 4.

DEFINE BUTTON Bn_print 
     LABEL "&Print Summary" 
     SIZE 17 BY 1
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE f_bal AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.9<<<<<<<<<":U INITIAL 0 
     LABEL "Amount In" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE f_bal_loc AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.9<<<<<<<<<":U INITIAL 0 
     LABEL "Amount/XXXX" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE f_code AS CHARACTER FORMAT "X(256)":U 
     LABEL "Fund Code" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_DES AS CHARACTER FORMAT "X(25)":U 
     VIEW-AS FILL-IN 
     SIZE 51.6 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 1 BY .24
     FGCOLOR 8  NO-UNDO.

DEFINE VARIABLE Rd_sort AS CHARACTER INITIAL "F" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Fund", "F",
"Product", "P"
     SIZE 12.6 BY 2.05 TOOLTIP "Query by..."
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE RD_TYPE AS CHARACTER INITIAL "M" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Mathematical Reserve", "M",
"Fair Value Change", "F"
     SIZE 25.4 BY 2.19 TOOLTIP "Select Process"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116 BY 2.62.

DEFINE RECTANGLE RECT-155
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 57.6 BY 2.05.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65 BY 2.05.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.4 BY 2.62.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.2 BY 3.19.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 143.2 BY 1.86
     BGCOLOR 8 .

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

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 72 BY 1.81.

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
DEFINE QUERY CHILD-BRW FOR 
      FUNDMR_DET, 
      FUNDS, 
      PRODUCT, 
      CURRENCY SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      FUNDMR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      FUNDMR_DET.FundCode + " / " + FUNDS.FundDesc COLUMN-LABEL "Fund" FORMAT "X(40)":U
            WIDTH 30.2
      IF AVAILABLE PRODUCT THEN (FUNDMR_DET.Product + " / " + PRODUCT.Prod_Desc) ELSE "" COLUMN-LABEL "Product" FORMAT "X(40)":U
            WIDTH 29.2
      CURRENCY.Cur_Short COLUMN-LABEL "C~\Y" FORMAT "X(5)":U WIDTH 7.2
      FUNDMR_DET.FD_Unit_Bal COLUMN-LABEL "To Date Units" FORMAT "->>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 16.2
      FUNDMR_DET.MR_Value COLUMN-LABEL "To Date Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
      FUNDMR_DET.MR_Rate COLUMN-LABEL "To Date Rate" FORMAT "->>>,>>>,>>9.9<<<<<<":U
      FUNDMR_DET.FD_Value_Bal COLUMN-LABEL "Cost  Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 125.6 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      FUNDMR.MR_DATE COLUMN-LABEL "Date of Run" FORMAT "99/99/9999":U
            WIDTH 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 16.6 BY 12.14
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
         AT COL 29.2 ROW 3.27
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     FUNDMR.MR_DATE AT ROW 2 COL 22 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1.1
     FUNDMR.MR_Status AT ROW 3.86 COL 22 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.1
     B_OK_MAIN AT ROW 6 COL 5.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 6 COL 21.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 6 COL 45
     BN_Prev_Main AT ROW 6 COL 50.6
     BN_Next_Main AT ROW 6 COL 56.2
     BN_Last_Main AT ROW 6 COL 61.8
     B_HELP_MAIN AT ROW 6 COL 68.4 HELP
          "Help"
     RECT-1 AT ROW 5.76 COL 3
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 5.2 ROW 1.67
         SIZE 75.4 BY 8.38
         FONT 8
         TITLE "Fund Mathematical Reserve / Fair Value Changes":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     FUNDMR.MR_DATE AT ROW 1.48 COL 26 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     FUNDMR_DET.Product AT ROW 2.91 COL 26 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 5 BY 1.1
     FUNDMR_DET.MR_DATE AT ROW 3.86 COL 64 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     FUNDMR_DET.FundCode AT ROW 4.1 COL 26 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     FUNDMR_DET.FD_Unit_Bal AT ROW 5.48 COL 26 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 15 BY 1.1
     FUNDMR_DET.Cur_Code AT ROW 6.91 COL 26 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 4 BY 1.1
     B_OK_CHILD AT ROW 8.86 COL 4.4 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 8.86 COL 21.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 8.95 COL 55
     BN_Prev_Child AT ROW 8.95 COL 60.6
     BN_Next_Child AT ROW 8.95 COL 66.2
     BN_Last_Child AT ROW 8.95 COL 71.8
     B_HELP_CHILD AT ROW 8.95 COL 78.8 HELP
          "Help"
     RECT-2 AT ROW 8.62 COL 3
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 40.8 ROW 1.71
         SIZE 87 BY 10.91
         FONT 8
         TITLE "Detail":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.43 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.43 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.43 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.43 COL 121.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.43 COL 127 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 132.6 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 138.2 HELP
          "Exit this Process"
     Bn_print AT ROW 3.33 COL 127 HELP
          "Print Summary"
     RD_TYPE AT ROW 3.43 COL 3 NO-LABEL
     Rd_sort AT ROW 3.52 COL 30.2 NO-LABEL
     f_code AT ROW 4 COL 54.8 COLON-ALIGNED
     F_DES AT ROW 4 COL 72.4 COLON-ALIGNED NO-LABEL
     Bn_PRDET AT ROW 4.67 COL 127 HELP
          "Print Detail"
     MAIN-BRW AT ROW 6 COL 2 HELP
          "Date Process was Run"
     CHILD-BRW AT ROW 6 COL 19.4 HELP
          "Mathematical Reserves"
     Bn_CpMr AT ROW 19.1 COL 24 HELP
          "Compute Math. Reserve"
     Bn_FairValue AT ROW 19.1 COL 52.8 HELP
          "Compute Fair Value Change..."
     Bn_COMPUTE AT ROW 19.1 COL 88.4 HELP
          "Compute total"
     Bn_doc AT ROW 20.52 COL 2.8 HELP
          "Fund Statement of Account"
     ORDER-FILL AT ROW 1.95 COL 105 COLON-ALIGNED NO-LABEL
     f_bal_loc AT ROW 18.95 COL 119 COLON-ALIGNED
     FUNDMR.MR_RUNDATE AT ROW 19.05 COL 3.6
          LABEL "Date"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 7 FGCOLOR 14 
     f_bal AT ROW 19.71 COL 119 COLON-ALIGNED
     FUNDMR.MR_RUNTIME AT ROW 19.76 COL 2.8
          LABEL "Time"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RECT-157 AT ROW 3.19 COL 2
     RECT-156 AT ROW 18.62 COL 22.8
     TOOLBAR-RECT AT ROW 1.14 COL 2
     RECT-155 AT ROW 18.62 COL 87.4
     RECT-23 AT ROW 18.62 COL 2
     RECT-154 AT ROW 3.19 COL 29
     " Run" VIEW-AS TEXT
          SIZE 6 BY .67 AT ROW 18.29 COL 3.4
          FONT 4
     " Compute" VIEW-AS TEXT
          SIZE 9.6 BY .67 AT ROW 18.29 COL 23.6
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 145.6 BY 21.05
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-CODES T "?" NO-UNDO ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Fund Mathematical Reserve / Fair Value Changes"
         COLUMN             = 8.6
         ROW                = 4.24
         HEIGHT             = 21.19
         WIDTH              = 146
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR BUTTON B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CODES-FORM".

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_PRDET MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "FUND-MATHRES".

ASSIGN 
       CHILD-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 4
       CHILD-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE
       CHILD-BRW:COLUMN-MOVABLE IN FRAME MAIN-FRAME         = TRUE.

/* SETTINGS FOR FILL-IN f_bal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN f_bal_loc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_DES IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN FUNDMR.MR_RUNDATE IN FRAME MAIN-FRAME
   ALIGN-L 1 EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN FUNDMR.MR_RUNTIME IN FRAME MAIN-FRAME
   ALIGN-L 1 EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-154 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-155 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-156 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-157 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.FUNDMR_DET,ims.FUNDS WHERE ims.FUNDMR_DET ...,ims.PRODUCT WHERE ims.FUNDMR_DET ...,ims.CURRENCY WHERE ims.FUNDMR_DET ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",, OUTER,"
     _Where[1]         = "FUNDMR_DET.MR_TYPE = FUNDMR.MR_TYPE 
AND FUNDMR_DET.MR_DATE = FUNDMR.MR_DATE "
     _JoinCode[2]      = "ims.FUNDS.FundCode = ims.FUNDMR_DET.FundCode"
     _JoinCode[3]      = "ims.PRODUCT.Product = FUNDMR_DET.Product"
     _JoinCode[4]      = "ims.CURRENCY.Cur_Code = FUNDMR_DET.Cur_Code"
     _FldNameList[1]   > "_<CALC>"
"FUNDMR_DET.FundCode + "" / "" + FUNDS.FundDesc" "Fund" "X(40)" ? ? ? ? ? ? ? no "Fund Name or Description" no no "30.2" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF AVAILABLE PRODUCT THEN (FUNDMR_DET.Product + "" / "" + PRODUCT.Prod_Desc) ELSE """"" "Product" "X(40)" ? ? ? ? ? ? ? no "Product Description" no no "29.2" yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C\Y" "X(5)" "character" ? ? ? ? ? ? no ? no no "7.2" yes no no "U" "" ""
     _FldNameList[4]   > ims.FUNDMR_DET.FD_Unit_Bal
"FUNDMR_DET.FD_Unit_Bal" "To Date Units" ? "decimal" ? ? ? ? ? ? no ? no no "16.2" yes no no "U" "" ""
     _FldNameList[5]   > ims.FUNDMR_DET.MR_Value
"FUNDMR_DET.MR_Value" "To Date Value" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.FUNDMR_DET.MR_Rate
"FUNDMR_DET.MR_Rate" "To Date Rate" "->>>,>>>,>>9.9<<<<<<" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.FUNDMR_DET.FD_Value_Bal
"FUNDMR_DET.FD_Value_Bal" "Cost  Value" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FUNDMR"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.FUNDMR.MR_DATE|no"
     _Where[1]         = "FUNDMR.MR_TYPE = rd_type"
     _FldNameList[1]   > ims.FUNDMR.MR_DATE
"FUNDMR.MR_DATE" "Date of Run" ? "date" ? ? ? ? ? ? no ? no no "12" yes no no "U" "" ""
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

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Detail */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Fund Mathematical Reserve / Fair Value Changes */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ORDER-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON END-ERROR OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Cancel_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON GO OF FRAME ORDER-FRAME /* Set Order To */
DO:
  FRAME MAIN-FRAME:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON HELP OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Help_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_COMPUTE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_COMPUTE MAIN-WIN
ON CHOOSE OF Bn_COMPUTE IN FRAME MAIN-FRAME /* Show Totals */
DO:
    RUN calc_bal.
    GET FIRST CHILD-BRW.
    IF Rd_sort = "F" AND f_code <> "" AND  F_CODE <> "*" THEN ASSIGN f_bal:VISIBLE = YES.
                                                         ELSE ASSIGN f_bal:VISIBLE = NO
                                                                     f_bal:SCREEN-VALUE = "".
    IF f_bal:VISIBLE THEN 
        ASSIGN F_BAL:LABEL         = ("Amount/" + currency.cur_short)
               F_BAL:SCREEN-VALUE  =  STRING(LD_BAL,"->>>,>>>,>>>,>>9.9<<<<<<<<<") .
                                     
    ASSIGN F_BAL_LOC:SCREEN-VALUE = STRING(LD_BAL_LOC,"->>>,>>>,>>>,>>9.9<<<<<<<<<")
           F_BAL
           F_BAL_LOC.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CpMr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CpMr MAIN-WIN
ON CHOOSE OF Bn_CpMr IN FRAME MAIN-FRAME /* Mathematical Reserve... */
DO:
   DEF VAR LC_MSG       AS CHAR    INIT "" NO-UNDO.
   DEF VAR ll_cancel    AS LOG     INIT NO NO-UNDO.
/*    RUN INSUR\FUNDS\COMPUTMR.P(FUNDMR.MR_DATE,"M",OUTPUT LC_MSG).                                   */
/*    IF LC_MSG <> "" THEN DO:                                                                        */
/*         RUN UTIL\INPEDIT.W("Error Message", "Computing Mathematical Reserve", INPUT-OUTPUT LC_msg, */
/*                             INPUT-OUTPUT ll_cancel).                                               */
/*         RETURN "".                                                                                 */
/*    END.                                                                                            */
   MAIN-WIN:VISIBLE = NO.
   RUN insur\funds\comp_fdmr.w("M").
   CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   MAIN-WIN:VISIBLE = YES.
   APPLY "ENTRY" TO MAIN-BRW.
  RUN OPEN_QUERY.
  run update_buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_doc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_doc MAIN-WIN
ON CHOOSE OF Bn_doc IN FRAME MAIN-FRAME /* View Accounting... */
DO:
   DEF VAR PR_GLHDREC AS RECID NO-UNDO.
   MAIN-WIN:VISIBLE = NO.
   FIND CURRENT FUNDMR NO-LOCK NO-ERROR.
   IF AVAILABLE FUNDMR THEN DO:
       FIND FIRST  GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = FUNDMR.MR_Actg_Fiscal_Year  
                              AND GLDOCHDR.Station_No  = FUNDMR.MR_Actg_Station_No
                              AND GLDOCHDR.Doc_No      = FUNDMR.MR_Actg_Doc_No
                            NO-LOCK NO-ERROR.
       IF NOT AVAILABLE GLDOCHDR THEN RETURN "ERROR".
       ASSIGN PR_GLHDREC  = RECID(GLDOCHDR).
    END.   
   RUN acc\gl\GLDoc-DB.w (PR_GLHDREC, no).
   CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   MAIN-WIN:VISIBLE = YES.
   APPLY "ENTRY" TO MAIN-BRW.
  RUN OPEN_QUERY.
  run update_buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FairValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FairValue MAIN-WIN
ON CHOOSE OF Bn_FairValue IN FRAME MAIN-FRAME /* Fair Value Change... */
DO:
   DEF VAR LC_MSG       AS CHAR    INIT "" NO-UNDO.
   DEF VAR ll_cancel    AS LOG     INIT NO NO-UNDO.
/*    RUN INSUR\FUNDS\COMPUTMR.P(FUNDMR.MR_DATE,"M",OUTPUT LC_MSG).                                   */
/*    IF LC_MSG <> "" THEN DO:                                                                        */
/*         RUN UTIL\INPEDIT.W("Error Message", "Computing Mathematical Reserve", INPUT-OUTPUT LC_msg, */
/*                             INPUT-OUTPUT ll_cancel).                                               */
/*         RETURN "".                                                                                 */
/*    END.                                                                                            */
   MAIN-WIN:VISIBLE = NO.
   RUN insur\funds\comp_fdmr.w("F").
   CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   MAIN-WIN:VISIBLE = YES.
   APPLY "ENTRY" TO MAIN-BRW.
  RUN OPEN_QUERY.
  run update_buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Child MAIN-WIN
ON CHOOSE OF BN_First_Child IN FRAME CHILD-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Child MAIN-WIN
ON CHOOSE OF BN_Last_Child IN FRAME CHILD-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Child MAIN-WIN
ON CHOOSE OF BN_Next_Child IN FRAME CHILD-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_PRDET
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PRDET MAIN-WIN
ON CHOOSE OF Bn_PRDET IN FRAME MAIN-FRAME /* Print Detail */
DO:
    DEF VAR LC_REPNAME AS CHAR NO-UNDO.
    DEF VAR LC_filedoc  AS CHAR NO-UNDO.
    RUN LIB\GETPARAM.P("_SYSTEM.INI","_documents-dir",OUTPUT LC_filedoc).
    IF RETURN-VALUE <> "" OR LC_filedoc = "" THEN RETURN "".
    lc_filedoc = lc_filedoc + "\FUNDMR\".
    ASSIGN LC_RepName  = lc_filedoc + "MR" + STRING(YEAR(FUNDMR.MR_DATE),"9999") + 
           STRING(MONTH(FUNDMR.MR_DATE),"99") + STRING(DAY(FUNDMR.MR_DATE),"99") + ".PRN".
    RUN util\ViewFilD.w (LC_RepName).
    RUN UPDATE_BUTTONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Child MAIN-WIN
ON CHOOSE OF BN_Prev_Child IN FRAME CHILD-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_print MAIN-WIN
ON CHOOSE OF Bn_print IN FRAME MAIN-FRAME /* Print Summary */
DO:
    RUN Create_temp.  
    RUN insur\funds\prt_fndmr.p(RD_TYPE,fundmr.mr_date,Rd_sort,f_code).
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


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF LC_FOCUS = "C" 
      THEN APPLY "ENTRY" TO CHILD-BRW IN FRAME MAIN-FRAME.
   {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclM.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_CHILD MAIN-WIN
ON CHOOSE OF B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME /* Help */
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkM.i}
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
   IF LC_FOCUS = "M" THEN DO:
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      {incl\TM-DEL.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  {incl/tm-chent.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN DO:
      {incl\TM-Add.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f_bal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_bal MAIN-WIN
ON LEAVE OF f_bal IN FRAME MAIN-FRAME /* Amount In */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f_bal_loc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_bal_loc MAIN-WIN
ON LEAVE OF f_bal_loc IN FRAME MAIN-FRAME /* Amount/XXXX */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f_code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_code MAIN-WIN
ON HELP OF f_code IN FRAME MAIN-FRAME /* Fund Code */
DO:
  DEF VAR P_type AS CHAR  NO-UNDO.
  ASSIGN P_type = "*".
  IF Rd_sort = "F" THEN DO:  
      &SCOPED-DEFINE DESC-FIELD   F_DES
      &SCOPED-DEFINE DISPLAY-MSG  YES
      {incl\FldHelp.i "HELP\FundType.w( FALSE, P_type, INPUT-OUTPUT LC_RETURN)"}
      &UNDEFINE DESC-FIELD
      &UNDEFINE DISPLAY-MSG
  END.
  ELSE DO:
      RUN HLP_PROD.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_code MAIN-WIN
ON LEAVE OF f_code IN FRAME MAIN-FRAME /* Fund Code */
DO:
  ASSIGN {&self-name}:SCREEN-VALUE = CAPS({&self-name}:SCREEN-VALUE)
         {&self-name}.
  IF f_code = "" THEN ASSIGN f_code = "*"
                             F_DES:SCREEN-VALUE = ""
                             F_DES.
  IF f_code <> "*" THEN DO:
      RUN DES_VALUE.
      IF RETURN-VALUE <> "" THEN DO:
        MESSAGE "Wrong Code".
        ASSIGN F_DES:SCREEN-VALUE = ""
               f_des.
      END.
  END.
  ASSIGN   F_BAL:SCREEN-VALUE  = ""
           F_BAL
           F_BAL_LOC:SCREEN-VALUE = ""
           F_BAL_LOC.
  RUN QUERY_vc.
/*   ASSIGN Bn_COMPUTE:SENSITIVE = (RD_SORT = "F" AND F_CODE <> "*"). */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_DES
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_DES MAIN-WIN
ON LEAVE OF F_DES IN FRAME MAIN-FRAME
DO:
  ASSIGN {&self-name}.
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
     {incl\TM-DEL.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
       IF F_CODE = "*" THEN ASSIGN F_CODE:SCREEN-VALUE = "".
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
  ASSIGN F_BAL_LOC:SCREEN-VALUE = ""
         F_BAL:SCREEN-VALUE     = ""
         F_BAL
         F_BAL_LOC.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rd_sort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rd_sort MAIN-WIN
ON VALUE-CHANGED OF Rd_sort IN FRAME MAIN-FRAME
DO:
  ASSIGN {&self-name}
         f_code:LABEL = (IF Rd_sort = "F" THEN "Fund Code" ELSE "Product").
  RUN clear_screen.
  RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RD_TYPE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD_TYPE MAIN-WIN
ON VALUE-CHANGED OF RD_TYPE IN FRAME MAIN-FRAME
DO:
    DEF VAR LL_WORK     AS LOG      NO-UNDO.
    ASSIGN {&SELF-NAME}
           CHILD-BRW:HELP = (IF RD_Type = "M" THEN "Mathematical Reserves" ELSE "Fair Value Change").
    APPLY "ENTRY" TO MAIN-BRW.
    RUN clear_screen.
    RUN DISABLE_vc.
    RUN Open_Query.
    RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN CHILD-BRW:NUM-LOCKED-COLUMNS = 1
       LL_CanDoIt = GL_Develop.
RUN local_cur.
ASSIGN F_CODE = "*"
       RD_TYPE = "M".
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{incl\Void.msc}                     /* MAIN  Table SPECIAL Code - Void file */
{insur\funds\FundMrQrty.csc}            /* CHILD Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE calc_bal MAIN-WIN 
PROCEDURE calc_bal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN ld_bal     = 0
       ld_bal_loc = 0.

GET FIRST CHILD-BRW.

DO WHILE AVAILABLE(FUNDMR_DET):
    ASSIGN LD_BAL     = FUNDMR_DET.MR_Value + LD_BAL
          LC_RATE    = DQ-LOOKUP(FUNDMR_DET.Cur_Code,  FUNDMR.MR_CURLIST, "", "=#") 
          LD_RATE    = DEC(LC_RATE)
          LD_BAL_LOC = LD_BAL_LOC + ROUND(FUNDMR_DET.MR_Value * LD_RATE,2).
    GET NEXT CHILD-BRW.
END.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE clear_screen MAIN-WIN 
PROCEDURE clear_screen :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN f_code:SCREEN-VALUE = ""
           f_code = "*"
           f_des:SCREEN-VALUE  = ""
           f_des
           F_BAL:SCREEN-VALUE  = ""
           F_BAL
           F_BAL_LOC:SCREEN-VALUE = ""
           F_BAL_LOC.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_temp MAIN-WIN 
PROCEDURE Create_temp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-FUNDMR:
    DELETE T-FUNDMR.
END.
FOR EACH T-FUNDMR_DET:
    DELETE T-FUNDMR_DET.
END.
CREATE T-FUNDMR.
BUFFER-COPY FUNDMR TO T-FUNDMR NO-ERROR.

GET FIRST CHILD-BRW.
DO WHILE AVAILABLE(FUNDMR_DET):
    CREATE T-FUNDMR_DET.
    BUFFER-COPY FUNDMR_DET TO T-FUNDMR_DET NO-ERROR.
    GET NEXT CHILD-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DES_VALUE MAIN-WIN 
PROCEDURE DES_VALUE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-FUNDS FOR FUNDS.
    DEF BUFFER B-PRODUCT FOR PRODUCT.
DO WITH FRAME MAIN-FRAME:
    CASE RD_SORT:
        WHEN "F" THEN DO:
            FIND B-FUNDS WHERE B-FUNDS.FUNDCODE = F_CODE NO-LOCK NO-ERROR.
            IF NOT AVAILABLE B-FUNDS THEN RETURN "ERROR".
            ASSIGN F_DES:SCREEN-VALUE = B-FUNDS.FundDesc
                   F_DES.
        END.
        WHEN "P" THEN DO:
            FIND B-PRODUCT WHERE B-PRODUCT.PRODUCT = F_CODE NO-LOCK NO-ERROR.
            IF NOT AVAILABLE B-PRODUCT THEN RETURN "ERROR".
            ASSIGN F_DES:SCREEN-VALUE = B-PRODUCT.Prod_Desc
                   F_DES.
        END.
    END CASE.
END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DISABLE_vc MAIN-WIN 
PROCEDURE DISABLE_vc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
CASE rd_type:
    WHEN "F" THEN DO:
        ASSIGN RD_SORT:SCREEN-VALUE = "F"
               RD_SORT.
        ASSIGN LL_WORK = Rd_sort:DISABLE("Product").
    END.
    WHEN "M" THEN DO:
        ASSIGN LL_WORK = Rd_sort:ENABLE("Product").
    END.
END CASE.
ASSIGN F_CODE:SCREEN-VALUE = ""
       F_CODE = "*"
       F_DES:SCREEN-VALUE = ""
       F_DES
       F_BAL:SCREEN-VALUE = ""
       F_BAL
       F_BAL_LOC:SCREEN-VALUE = ""
       F_BAL_LOC.
END.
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
  DISPLAY RD_TYPE Rd_sort f_code F_DES ORDER-FILL f_bal_loc f_bal 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FUNDMR THEN 
    DISPLAY FUNDMR.MR_RUNDATE FUNDMR.MR_RUNTIME 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         Bn_print RD_TYPE Rd_sort f_code Bn_PRDET MAIN-BRW CHILD-BRW Bn_CpMr 
         Bn_FairValue Bn_COMPUTE Bn_doc FUNDMR.MR_RUNDATE FUNDMR.MR_RUNTIME 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE FUNDMR THEN 
    DISPLAY FUNDMR.MR_DATE FUNDMR.MR_Status 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE FUNDMR.MR_DATE FUNDMR.MR_Status B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN RECT-1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  IF AVAILABLE FUNDMR THEN 
    DISPLAY FUNDMR.MR_DATE 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FUNDMR_DET THEN 
    DISPLAY FUNDMR_DET.Product FUNDMR_DET.MR_DATE FUNDMR_DET.FundCode 
          FUNDMR_DET.FD_Unit_Bal FUNDMR_DET.Cur_Code 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE FUNDMR.MR_DATE FUNDMR_DET.Product FUNDMR_DET.MR_DATE 
         FUNDMR_DET.FundCode FUNDMR_DET.FD_Unit_Bal FUNDMR_DET.Cur_Code 
         B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE HLP_PROD MAIN-WIN 
PROCEDURE HLP_PROD :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    &SCOPED-DEFINE DESC-FIELD   F_DES
    &SCOPED-DEFINE DISPLAY-MSG  YES
    {incl\FldHelp.i "HELP\ulpProd.W( TRUE, INPUT-OUTPUT LC_RETURN)"}
    &UNDEFINE DESC-FIELD
    &UNDEFINE DISPLAY-MSG
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local_cur MAIN-WIN 
PROCEDURE local_cur :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND SYSENV WHERE   SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN DO:
    IF LOCKED SYSENV THEN DO:
        MESSAGE "Please Try Again Later".
        RETURN "error".
    END.
    ELSE DO:
        MESSAGE "Please Contact Your Data Administration".
        RETURN "error".
    END.
END.
ASSIGN LC_lc =   SYSENV.Base_Cur.
DO WITH FRAME MAIN-FRAME:
    FIND b-CURRENCY WHERE b-CURRENCY.CUR_CODE = LC_LC NO-LOCK NO-ERROR.
    IF NOT AVAILABLE b-CURRENCY THEN DO:
        IF LOCKED b-CURRENCY THEN MESSAGE "CURRENCY Record Is Locked Please Try Again Later".
                             ELSE MESSAGE "CURRENCY Record Not Available".
        RETURN "error".
    END.
    ASSIGN F_BAL_LOC:LABEL = "Amount/" +  b-CURRENCY.Cur_Short.
END.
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
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i  /*insur\funds\OQ-fndmr.i*/

  {incl\TM-IPOQr.i}
  RUN QUERY_vc.
 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE QUERY_vc MAIN-WIN 
PROCEDURE QUERY_vc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
CASE Rd_sort:
    WHEN "F" THEN DO:
        OPEN QUERY CHILD-BRW FOR EACH FUNDMR_DET WHERE FUNDMR_DET.MR_TYPE = FUNDMR.MR_TYPE 
                                                   AND fundmr_det.mr_date = FUNDMR.MR_DATE        
                                                   AND CAN-DO(F_CODE,FUNDMR_DET.FUNDCODE)
                                                 NO-LOCK,
                                 EACH FUNDS    WHERE FUNDS.FUNDCODE       = FUNDMR_DET.FUNDCODE   NO-LOCK,
                                 EACH PRODUCT  WHERE PRODUCT.PRODUCT      = FUNDMR_DET.PRODUCT OUTER-JOIN NO-LOCK,
                                 EACH CURRENCY WHERE CURRENCY.CUR_CODE    = FUNDMR_DET.CUR_CODE NO-LOCK.
    END.
    WHEN "P" THEN DO:
        OPEN QUERY CHILD-BRW FOR EACH FUNDMR_DET WHERE FUNDMR_DET.MR_TYPE = FUNDMR.MR_TYPE   
                                                   AND fundmr_det.mr_date = FUNDMR.MR_DATE
                                                   AND CAN-DO(F_CODE,FUNDMR_DET.PRODUCT)
                                                 NO-LOCK,
                                 EACH FUNDS    WHERE FUNDS.FUNDCODE       = FUNDMR_DET.FUNDCODE   NO-LOCK,
                                 EACH PRODUCT  WHERE PRODUCT.PRODUCT      = FUNDMR_DET.PRODUCT OUTER-JOIN NO-LOCK,
                                 EACH CURRENCY WHERE CURRENCY.CUR_CODE    = FUNDMR_DET.CUR_CODE NO-LOCK.
    END.
END CASE.
ASSIGN CHILD-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 4.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) OR
     (LC_FOCUS = "C" AND CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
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
ASSIGN  B_ADD:SENSITIVE        = NO
        B_EDIT:SENSITIVE       = NO
        B_DELETE:SENSITIVE     = NO
        B_Open:SENSITIVE       = NO
        Bn_doc:SENSITIVE       = ((GL_Develop OR (ENTRY(1,Bn_DOC:PRIVATE-DATA) = "1")) AND  AVAILABLE FUNDMR)
        Bn_COMPUTE:SENSITIVE   = (ENTRY(1,Bn_COMPUTE:PRIVATE-DATA)   = "1" AND AVAILABLE FUNDMR_DET)
        Bn_FairValue:SENSITIVE = (ENTRY(1,Bn_FairValue:PRIVATE-DATA) = "1" )
        Bn_print:SENSITIVE     = (ENTRY(1,Bn_print:PRIVATE-DATA)     = "1" AND AVAILABLE FUNDMR_DET)
        Bn_CpMr:SENSITIVE      = (ENTRY(1,Bn_CpMr:PRIVATE-DATA)      = "1" )
        Bn_PRDET:SENSITIVE     = (ENTRY(1,Bn_PRDET:PRIVATE-DATA) = "1" AND RD_TYPE = "M" AND AVAILABLE FUNDMR).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

