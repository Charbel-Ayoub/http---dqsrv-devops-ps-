&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\SettlOpr.w
Description: Settlement Operation Details
 Parameters: Input BUFFER UNPAID
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\GetProg.i}

DEF NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE ims.SUBFYL.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER  PI_Fiscal   AS INT    NO-UNDO.
DEF INPUT PARAMETER  PI_DocNo    AS INT    NO-UNDO.
&ELSE
DEF VAR  PI_Fiscal   AS INT    NO-UNDO.
DEF VAR  PI_DocNo    AS INT    NO-UNDO.
FIND LAST CFLOWTRN /* WHERE CFLOWTRN.CFYear  = 1998
                AND CFLOWTRN.CFDocNo = 990000040  */ NO-LOCK NO-ERROR.
ASSIGN PI_Fiscal = CFLOWTRN.CFYear
       PI_DocNo  = CFLOWTRN.CFDocNo.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work      AS CHAR NO-UNDO.
DEF VAR LI_Work      AS INT  NO-UNDO.
DEF VAR LL_Work      AS LOG  NO-UNDO.
DEF VAR LC_ReferCode AS CHAR NO-UNDO.
DEF VAR LI_Serial    AS INT  NO-UNDO.
DEF VAR LC_CurLC     AS CHAR NO-UNDO.
DEF VAR LC_CurCC     AS CHAR NO-UNDO.
DEF VAR LI_Fiscal    AS INT  NO-UNDO.
DEF VAR LI_DocNo     AS INT  NO-UNDO.
DEF VAR LC_Table     AS CHAR NO-UNDO.
DEF VAR LC_Document  AS CHAR NO-UNDO.
DEF VAR LI_PrvYear   AS INT  NO-UNDO.
DEF VAR LI_PrvDocNo  AS INT  NO-UNDO.
DEF VAR LC_UnpaidCur AS CHAR NO-UNDO.
DEF VAR LC_SelRefer  AS CHAR NO-UNDO.
DEF VAR LI_SelSerial AS INT  NO-UNDO.
DEF VAR LC_Program   AS CHAR NO-UNDO.
DEF VAR LC_FileName  AS CHAR NO-UNDO.
DEF VAR LC_OrderDesc AS CHAR NO-UNDO.
DEF VAR LC_ReportType AS CHAR NO-UNDO.

DEF VAR LH_Cancel     AS HANDLE NO-UNDO.  /*Patricia Request# 2641 02/02/2006*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CFLOWSTL CURRENCY CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(CFLOWSTL.ReferCode +  STRING (CFLOWSTL.SerialNo,"999999999")) ~
CODES.Eng_Full CURRENCY.Cur_Short CFLOWSTL.OCPaid ~
IF (CFLOWSTL.ReferCode <>  "STP#" ) THEN (CFLOWSTL.FCPaid) ELSE (CFLOWSTL.OCPaid) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CFLOWSTL ~
      WHERE CFLOWSTL.CFYear = CFLOWTRN.CFYear ~
 AND CFLOWSTL.CFDocNo = CFLOWTRN.CFDocNo NO-LOCK, ~
      EACH CURRENCY OF CFLOWSTL   NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = LC_Table AND CODES.Code = CFLOWSTL.ReferCode NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CFLOWSTL ~
      WHERE CFLOWSTL.CFYear = CFLOWTRN.CFYear ~
 AND CFLOWSTL.CFDocNo = CFLOWTRN.CFDocNo NO-LOCK, ~
      EACH CURRENCY OF CFLOWSTL   NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = LC_Table AND CODES.Code = CFLOWSTL.ReferCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CFLOWSTL CURRENCY CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CFLOWSTL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CFLOWTRN.CFType CFLOWTRN.CFMode 
&Scoped-define ENABLED-TABLES CFLOWTRN
&Scoped-define FIRST-ENABLED-TABLE CFLOWTRN
&Scoped-Define ENABLED-OBJECTS LI_Year LI_Station LI_Folio B_Previous ~
Bn_Print Btn_OK B_Next MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS CFLOWTRN.CFType CFLOWTRN.CFMode ~
CFLOWTRN.OCAmount CFLOWTRN.CFDate 
&Scoped-define DISPLAYED-TABLES CFLOWTRN
&Scoped-define FIRST-DISPLAYED-TABLE CFLOWTRN
&Scoped-Define DISPLAYED-OBJECTS LI_Year LI_Station LI_Folio LC_CurDesc ~
LC_Cancel LL_PrintAll LC_Order 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-1 CFLOWDET.CFStatus CFLOWDET.ChkNo ~
LC_CheckStatus CFLOWDET.ChkDate CFLOWDET.Drawee LC_Drawee ~
CURRENCY.Cur_Short CFLOWDET.Drawer LD_OC_Amt CFLOWDET.ValueDate ~
CFLOWDET.CC_Amt CFLOWDET.LC_Amt 
&Scoped-define List-3 CFLOWDET.BankNo LC_Clearing CFLOWDET.ClearSession 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Setllement Details".

DEFINE BUTTON Bn_PrintReceipts 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Individual Receipts".

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Done"
     BGCOLOR 8 .

DEFINE BUTTON B_Next 
     IMAGE-UP FILE "icons/nextsmlu":U
     IMAGE-DOWN FILE "icons/nextsmld":U
     IMAGE-INSENSITIVE FILE "icons/nextsmlh":U
     LABEL "Next":L 
     SIZE 4.4 BY .81 TOOLTIP "Next Settlement".

DEFINE BUTTON B_Previous 
     IMAGE-UP FILE "icons/prevsmlu":U
     IMAGE-DOWN FILE "icons/prevsmld":U
     IMAGE-INSENSITIVE FILE "icons/prevsmlh":U
     LABEL "Previous":L 
     SIZE 4.4 BY .81 TOOLTIP "Previous Settlement".

DEFINE VARIABLE LC_AccName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 59.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cancel AS CHARACTER FORMAT "X(256)":U INITIAL "CANCELLED" 
     VIEW-AS FILL-IN 
     SIZE 21.4 BY 1.1
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_CheckStatus AS CHARACTER FORMAT "X(256)":U INITIAL " CANCELLED" 
     VIEW-AS FILL-IN 
     SIZE 23.2 BY 1.19 TOOLTIP "Check Status"
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_ClaimNo AS CHARACTER FORMAT " X(256)":U 
     LABEL "Claim" 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "Claim official no"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_Clearing AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05 TOOLTIP "Operation Currency"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Drawee AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINAcName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 65.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_CashAmt AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Cash Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LD_Discount AS DECIMAL FORMAT " ->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_OC_Amt AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Check Amt" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.2 BY 1.05 TOOLTIP "Check Amount"
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LD_Outstanding AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Outstanding" 
      VIEW-AS TEXT 
     SIZE 25.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Folio AS INTEGER FORMAT "9999999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 11.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "PIN A/c" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PINSeq AS INTEGER FORMAT " 99":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Station AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 6.6 BY 1.05 TOOLTIP "Station#"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Document" 
     VIEW-AS FILL-IN 
     SIZE 6.6 BY 1.05 TOOLTIP "Fiscal year"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Order AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Policy No", "1",
"Policyholder", "2",
"Agent /Policyholder", "3",
"Collector /Policyholder", "4"
     SIZE 25 BY 3.05 TOOLTIP "Order by"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.6 BY 8.33.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.6 BY 3.71.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.8 BY 5.62.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.8 BY 3.62.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 3.62.

DEFINE VARIABLE LL_PrintAll AS LOGICAL INITIAL no 
     LABEL "Print All Receipts" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .81 TOOLTIP "All Premium Receipts Only"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      CFLOWSTL, 
      CURRENCY, 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (CFLOWSTL.ReferCode +  STRING (CFLOWSTL.SerialNo,"999999999")) COLUMN-LABEL "Reference" FORMAT "X(20)":U
            COLUMN-FGCOLOR 4
      CODES.Eng_Full COLUMN-LABEL "Description" FORMAT "X(20)":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)":U COLUMN-FGCOLOR 3
      CFLOWSTL.OCPaid COLUMN-LABEL "Settled amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
      IF (CFLOWSTL.ReferCode <>  "STP#" ) THEN (CFLOWSTL.FCPaid) ELSE (CFLOWSTL.OCPaid) COLUMN-LABEL "Settled amt. in FC" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 93 BY 6.14
         BGCOLOR 15 FGCOLOR 9 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LI_Year AT ROW 1.43 COL 13 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Station AT ROW 1.43 COL 19.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Folio AT ROW 1.43 COL 26.8 COLON-ALIGNED HELP
          "Enter Folio No." NO-LABEL DEBLANK  AUTO-RETURN 
     CFLOWTRN.CFType AT ROW 1.43 COL 43.8 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Collection", "I":U,
"Payment", "O":U,
"Clearing", "L":U
          SIZE 55.2 BY 1.05 TOOLTIP "Transaction type"
          FGCOLOR 1 FONT 23
     B_Previous AT ROW 2.38 COL 2.6 HELP
          "Previous Settlement"
     Bn_Print AT ROW 2.48 COL 109.8 HELP
          "Print Settlement Details"
     Btn_OK AT ROW 2.48 COL 115.8 HELP
          "Close Settlement Details window"
     CFLOWTRN.CFMode AT ROW 2.67 COL 15 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Cash", "C":U,
"Check", "K":U,
"Transfer", "T":U,
"In Account", "A":U,
"Clearing", "L":U
          SIZE 83.4 BY 1.05 TOOLTIP "Mode of Settlement"
          FGCOLOR 4 FONT 23
     LC_CurDesc AT ROW 2.67 COL 97 COLON-ALIGNED NO-LABEL
     B_Next AT ROW 3.24 COL 2.6 HELP
          "Next Settlement"
     CFLOWTRN.PIN AT ROW 3.76 COL 17 COLON-ALIGNED
          LABEL "A/c" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05 TOOLTIP "Account PIN"
          BGCOLOR 7 FGCOLOR 14 
     CFLOWTRN.BankPIN AT ROW 3.76 COL 17 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05 TOOLTIP "Bank a/c"
          BGCOLOR 7 FGCOLOR 14 
     CFLOWTRN.PIN_Seq AT ROW 3.76 COL 30.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CFLOWTRN.BankPINSeq AT ROW 3.76 COL 30.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_AccName AT ROW 3.76 COL 36.6 COLON-ALIGNED NO-LABEL
     CFLOWTRN.OCAmount AT ROW 3.76 COL 97 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 22.4 BY 1.05 TOOLTIP "Operation Amount"
          BGCOLOR 15 FGCOLOR 1 
     CFLOWDET.CFStatus AT ROW 5.05 COL 101.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "on Hand", "1":U,
"in Bank a/c", "2":U,
"for Collection", "3":U,
"Cleared", "4":U,
"Returned", "5":U,
"Pending", "P":U,
"Issued", "I":U,
"Void", "V":U,
"Cancelled", "C":U,
"N/A", ""
          SIZE 18.8 BY 8 TOOLTIP "Check Status"
          FGCOLOR 1 FONT 4
     CFLOWDET.ChkNo AT ROW 5.19 COL 12.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 31.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_CheckStatus AT ROW 5.19 COL 50.2 COLON-ALIGNED NO-LABEL
     CFLOWDET.ChkDate AT ROW 5.19 COL 83.8 COLON-ALIGNED
          LABEL "Dated"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CFLOWDET.Drawee AT ROW 6.76 COL 12.8 COLON-ALIGNED
          LABEL "Drawn on"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Drawee AT ROW 6.76 COL 27 COLON-ALIGNED NO-LABEL
     CURRENCY.Cur_Short AT ROW 6.76 COL 74.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05 TOOLTIP "Check c/y"
          BGCOLOR 7 FGCOLOR 15 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Dlg
     CFLOWDET.Drawer AT ROW 7.95 COL 12.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 47.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LD_OC_Amt AT ROW 7.95 COL 74.8 COLON-ALIGNED HELP
          "Amount in C/y"
     CFLOWDET.BankNo AT ROW 9.19 COL 12.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Clearing AT ROW 9.19 COL 21.2 COLON-ALIGNED NO-LABEL
     CFLOWDET.ValueDate AT ROW 9.19 COL 83.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CFLOWDET.ClearSession AT ROW 10.57 COL 12.8 COLON-ALIGNED
          LABEL "Session#"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05 TOOLTIP "Clearing/Printing Session"
          BGCOLOR 15 FGCOLOR 1 
     CFLOWDET.CC_Amt AT ROW 10.57 COL 39.4 COLON-ALIGNED
          LABEL "Amount"
          VIEW-AS FILL-IN NATIVE 
          SIZE 23.2 BY 1.05 TOOLTIP "Check Amount in Control c/y"
          BGCOLOR 15 FGCOLOR 4 
     CFLOWDET.LC_Amt AT ROW 10.57 COL 74.8 COLON-ALIGNED
          LABEL "Amount"
          VIEW-AS FILL-IN NATIVE 
          SIZE 23.2 BY 1.05 TOOLTIP "Check Amount in Local c/y"
          BGCOLOR 15 FGCOLOR 4 
     CFLOWDET.SignedBy AT ROW 11.76 COL 12.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 44.8 BY 1.05
          BGCOLOR 7 FGCOLOR 11 FONT 4
     LD_CashAmt AT ROW 11.76 COL 74.8 COLON-ALIGNED HELP
          "Check Amount in C/y"
     MAIN-BRW AT ROW 13.29 COL 1.6 HELP
          "Settlements"
     LC_Cancel AT ROW 17.33 COL 95 COLON-ALIGNED NO-LABEL
     Bn_PrintReceipts AT ROW 19.57 COL 95.8 HELP
          "Print Settlement Details"
     LL_PrintAll AT ROW 19.86 COL 101.6
     UNPAID.Prm_Status AT ROW 21.52 COL 3.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Unpaid", "U":U,
"Waiting", "W":U,
"Paid", "P":U,
"Cancelled", "C":U
          SIZE 13.6 BY 3.05 TOOLTIP "Premium Status"
          FGCOLOR 4 FONT 4
     LC_Order AT ROW 21.57 COL 96.4 NO-LABEL
     CFLOWTRN.CFDate AT ROW 1.38 COL 105.6 COLON-ALIGNED
          LABEL "Dated"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.Product AT ROW 13.29 COL 98 COLON-ALIGNED
          LABEL "Pol" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.2 BY .62
          BGCOLOR 7 FGCOLOR 15 
     UNPAID.Policy_No AT ROW 13.29 COL 106.6 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 15 
     UNPAID.DueDate AT ROW 14 COL 106.6 COLON-ALIGNED
          LABEL "Due"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 15 
     UNPAID.Agt_Code AT ROW 14.71 COL 106.6 COLON-ALIGNED
          LABEL "Agent" FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 15 
     UNPAID.Col_Code AT ROW 15.43 COL 106.6 COLON-ALIGNED
          LABEL "Collector" FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 15 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Dlg
     UNPAID.CollectorCode AT ROW 16.14 COL 106.6 COLON-ALIGNED
          LABEL "Dispatcher" FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 15 
     LI_PIN AT ROW 19.57 COL 8 COLON-ALIGNED
     LI_PINSeq AT ROW 19.57 COL 21.2 COLON-ALIGNED NO-LABEL
     LC_PINAcName AT ROW 19.57 COL 27 COLON-ALIGNED NO-LABEL
     LD_Discount AT ROW 20.29 COL 21.2 COLON-ALIGNED
     LD_Outstanding AT ROW 20.29 COL 67.2 COLON-ALIGNED
     UNPAID.AddDiscountFC AT ROW 20.29 COL 73.4 COLON-ALIGNED
          LABEL "Settlement Discount" FORMAT " ->>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_ClaimNo AT ROW 24.19 COL 69.4 COLON-ALIGNED
     RECT-3 AT ROW 19.19 COL 94.8
     RECT-5 AT ROW 21.19 COL 1.6
     RECT-1 AT ROW 4.86 COL 1.6
     RECT-2 AT ROW 1.24 COL 1.6
     RECT-4 AT ROW 21.19 COL 94.8
     " Order by" VIEW-AS TEXT
          SIZE 10.2 BY .67 AT ROW 20.86 COL 96.4
          FONT 4
     " Individual Receipts" VIEW-AS TEXT
          SIZE 19.6 BY .67 AT ROW 18.86 COL 96.6
          FONT 4
     "Mode:" VIEW-AS TEXT
          SIZE 6.8 BY 1.05 AT ROW 2.67 COL 7.6
     " Status" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 20.91 COL 2.8
          FONT 4
     SPACE(112.99) SKIP(3.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Settlement Details":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW LD_CashAmt Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN UNPAID.AddDiscountFC IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       UNPAID.AddDiscountFC:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.Agt_Code IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       UNPAID.Agt_Code:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.BankNo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       CFLOWDET.BankNo:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWTRN.BankPIN IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CFLOWTRN.BankPIN:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWTRN.BankPINSeq IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CFLOWTRN.BankPINSeq:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR BUTTON Bn_PrintReceipts IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CFLOWDET.CC_Amt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.CC_Amt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWTRN.CFDate IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RADIO-SET CFLOWDET.CFStatus IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CFLOWDET.CFStatus:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.ChkDate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.ChkDate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.ChkNo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CFLOWDET.ChkNo:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.ClearSession IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.ClearSession:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.CollectorCode IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       UNPAID.CollectorCode:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.Col_Code IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       UNPAID.Col_Code:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CURRENCY.Cur_Short:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.Drawee IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.Drawee:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.Drawer IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CFLOWDET.Drawer:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.DueDate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       UNPAID.DueDate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_AccName IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_AccName:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.LC_Amt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.LC_Amt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_Cancel IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       LC_Cancel:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_CheckStatus IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_CheckStatus:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_ClaimNo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ClaimNo:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_Clearing IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LC_Clearing:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Drawee IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_Drawee:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RADIO-SET LC_Order IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PINAcName IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_PINAcName:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_CashAmt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CashAmt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Discount IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Discount:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_OC_Amt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LD_OC_Amt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Outstanding IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Outstanding:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_PIN:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LI_PINSeq IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_PINSeq:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_PrintAll IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CFLOWTRN.OCAmount IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CFLOWTRN.PIN IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       CFLOWTRN.PIN:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWTRN.PIN_Seq IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CFLOWTRN.PIN_Seq:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.Policy_No IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       UNPAID.Policy_No:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RADIO-SET UNPAID.Prm_Status IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       UNPAID.Prm_Status:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.Product IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       UNPAID.Product:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
ASSIGN 
       RECT-1:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CFLOWDET.SignedBy IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CFLOWDET.SignedBy:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.ValueDate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CFLOWDET.ValueDate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CFLOWSTL,ims.CURRENCY OF ims.CFLOWSTL  ,ims.CODES WHERE ims.CFLOWSTL ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,"
     _Where[1]         = "CFLOWSTL.CFYear = CFLOWTRN.CFYear
 AND CFLOWSTL.CFDocNo = CFLOWTRN.CFDocNo"
     _JoinCode[3]      = "CODES.Tbl_Name = LC_Table AND CODES.Code = CFLOWSTL.ReferCode"
     _FldNameList[1]   > "_<CALC>"
"(CFLOWSTL.ReferCode +  STRING (CFLOWSTL.SerialNo,""999999999""))" "Reference" "X(20)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Description" "X(20)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CFLOWSTL.OCPaid
"CFLOWSTL.OCPaid" "Settled amount" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"IF (CFLOWSTL.ReferCode <>  ""STP#"" ) THEN (CFLOWSTL.FCPaid) ELSE (CFLOWSTL.OCPaid)" "Settled amt. in FC" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ALT-ENTER OF FRAME Main-Dlg /* Settlement Details */
DO:
   APPLY "CHOOSE" TO Btn_OK.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Settlement Details */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print Main-Dlg
ON CHOOSE OF Bn_Print IN FRAME Main-Dlg /* Print */
DO:
   IF AVAILABLE CFLOWTRN THEN
      RUN PrintStlDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintReceipts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintReceipts Main-Dlg
ON CHOOSE OF Bn_PrintReceipts IN FRAME Main-Dlg /* Print */
DO:
   IF CFLOWTRN.CFMode = "K" AND
      CFLOWDET.CFStatus <> "4" THEN DO:
      MESSAGE "You may Print Receipts for" SKIP(1)
              "a CLEARED Check ONLY." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   IF NOT LL_PrintAll AND
      LC_SelRefer <> "POL#" AND
      LC_SelRefer <> "REF#" THEN DO:
      MESSAGE "Receipt is Applicable for Premiums Only!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      APPLY "ENTRY" TO MAIN-BRW.
      RETURN.
   END.
   RUN PrintReceipts (LL_PrintAll).
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Next Main-Dlg
ON CHOOSE OF B_Next IN FRAME Main-Dlg /* Next */
DO:
   ASSIGN LI_Work = LI_DocNo + 1.
   FIND CFLOWTRN WHERE CFLOWTRN.CFYear  = LI_Fiscal
                   AND CFLOWTRN.CFDocNo = LI_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CFLOWTRN THEN DO:
      FIND FIRST CFLOWTRN WHERE CFLOWTRN.CFYear  = LI_Fiscal
                            AND CFLOWTRN.CFDocNo > LI_DocNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CFLOWTRN THEN DO:
         MESSAGE "No Next Settlement to " + LC_Document
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
   END.
   ASSIGN LI_Fiscal = CFLOWTRN.CFYear
          LI_DocNo  = CFLOWTRN.CFDocNo.
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Previous
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Previous Main-Dlg
ON CHOOSE OF B_Previous IN FRAME Main-Dlg /* Previous */
DO:
   ASSIGN LI_Work = LI_DocNo - 1.
   FIND CFLOWTRN WHERE CFLOWTRN.CFYear  = LI_Fiscal
                   AND CFLOWTRN.CFDocNo = LI_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CFLOWTRN THEN DO:
      FIND FIRST CFLOWTRN WHERE CFLOWTRN.CFYear  = LI_Fiscal
                            AND CFLOWTRN.CFDocNo < LI_DocNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CFLOWTRN THEN DO:
         MESSAGE "No Previous Settlement to " + LC_Document
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
   END.
   ASSIGN LI_Fiscal = CFLOWTRN.CFYear
          LI_DocNo  = CFLOWTRN.CFDocNo.
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CFLOWTRN.CFMode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CFLOWTRN.CFMode Main-Dlg
ON VALUE-CHANGED OF CFLOWTRN.CFMode IN FRAME Main-Dlg /* Mode */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CFLOWDET.CFStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CFLOWDET.CFStatus Main-Dlg
ON VALUE-CHANGED OF CFLOWDET.CFStatus IN FRAME Main-Dlg /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CFLOWTRN.CFType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CFLOWTRN.CFType Main-Dlg
ON VALUE-CHANGED OF CFLOWTRN.CFType IN FRAME Main-Dlg /* Flow */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Order
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Order Main-Dlg
ON VALUE-CHANGED OF LC_Order IN FRAME Main-Dlg
DO:
   ASSIGN LC_Order
          LC_OrderDesc = ENTRY(INTEGER(LC_Order),"Policy No,Policyholder,Agent /Policyholder,Collector /Policyholder").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Folio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Folio Main-Dlg
ON LEAVE OF LI_Folio IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}
          LI_PrvYear  = LI_Fiscal
          LI_PrvDocNo = LI_DocNo
          LI_Fiscal   = LI_Year
          LI_DocNo    = (LI_Station * 10000000) + LI_Folio.
   RUN SetFrame.
   IF RETURN-VALUE = "ERROR" THEN DO:
      ASSIGN LI_Fiscal  = LI_PrvYear
             LI_DocNo   = LI_PrvDocNo.
      RUN SetFrame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Station
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Station Main-Dlg
ON LEAVE OF LI_Station IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year Main-Dlg
ON LEAVE OF LI_Year IN FRAME Main-Dlg /* Document */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintAll Main-Dlg
ON VALUE-CHANGED OF LL_PrintAll IN FRAME Main-Dlg /* Print All Receipts */
DO:
   ASSIGN LL_PrintAll.
   IF LL_PrintAll THEN
      ENABLE  LC_Order WITH FRAME Main-Dlg.
   ELSE
      DISABLE LC_Order WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ROW-DISPLAY OF MAIN-BRW IN FRAME Main-Dlg
DO:
    /*Patricia Request# 2641 02/02/2006*/
    IF AVAILABLE CFLOWSTL THEN DO WITH FRAME Main-Dlg:
        IF INDEX("5C", CFLOWDET.CFStatus) > 0 THEN DO:
            ASSIGN LH_Cancel:BGCOLOR  = 12.
                   LC_Cancel:VISIBLE = TRUE.
        END.
        ELSE DO:
            LC_Cancel:VISIBLE = FALSE.
        END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE CFLOWSTL THEN DO WITH FRAME Main-Dlg:
      ASSIGN LC_SelRefer  = CFLOWSTL.ReferCode
             LI_SelSerial = CFLOWSTL.SerialNo.
      ENABLE Bn_PrintReceipts LL_PrintAll WITH FRAME Main-Dlg.
       
      CASE CFLOWSTL.ReferCode:
       WHEN "#ACC" THEN DO:
         ASSIGN LC_WORK = STRING(CFLOWSTL.SerialNo,"999999999")
                LI_Work = INTEGER(SUBSTR(LC_Work,1,7)).
         RUN lib\CKCif.p (INPUT-OUTPUT LI_Work).
         ASSIGN LI_PIN = LI_Work
                LI_PINSeq = INTEGER(SUBSTR(LC_Work,8))
                LI_PIN:LABEL = "PIN A/c".
         FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_PIN
                         AND ACCOUNTS.PIN_Seq = LI_PINSeq NO-LOCK NO-ERROR.
         IF NOT AVAILABLE ACCOUNTS THEN
            ASSIGN LC_PINAcName = "** ERROR - PIN A/C Not Found **".
         ELSE
            ASSIGN LC_PINAcName = ACCOUNTS.Acc_Name.
         HIDE    UNPAID.Product UNPAID.Policy_No UNPAID.DueDate UNPAID.Prm_Status
                 UNPAID.Agt_Code UNPAID.CollectorCode UNPAID.Col_Code
                 UNPAID.AddDiscountFC LD_Discount LD_Outstanding LC_ClaimNo.
         DISPLAY LI_PIN LI_PINSeq LC_PINAcName.
        END.
       WHEN "STP#" THEN DO:
         HIDE    UNPAID.Product UNPAID.Policy_No UNPAID.DueDate UNPAID.Prm_Status
                 UNPAID.Agt_Code UNPAID.CollectorCode UNPAID.Col_Code
                 UNPAID.AddDiscountFC LD_Discount LD_Outstanding LC_ClaimNo
                 LI_PIN LI_PINSeq LC_PINAcName.
        END.
       OTHERWISE DO:
         FIND UNPAID WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode
                       AND UNPAID.SerialNo  = CFLOWSTL.SerialNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE UNPAID THEN DO:
            ASSIGN LC_PINAcName = "** ERROR - UNPAID Record Not Found **".
            HIDE LI_PIN LI_PINSeq LC_ClaimNo
                 UNPAID.Product UNPAID.Policy_No UNPAID.DueDate UNPAID.Prm_Status
                 UNPAID.Agt_Code UNPAID.CollectorCode UNPAID.Col_Code
                 UNPAID.AddDiscountFC LD_Discount LD_Outstanding.
            DISPLAY LC_PINAcName.
            RETURN.
         END.
         RUN lib\GetCYDes.p (UNPAID.Cur_Code, no, OUTPUT LC_UnpaidCur).
         ASSIGN LC_UnpaidCur = ENTRY(2, LC_UnpaidCur).
         IF CODES.Frn_Short = "S" THEN DO:
            ASSIGN LD_Discount:LABEL = "Discount/" + LC_UnpaidCur
                   UNPAID.AddDiscountFC:LABEL = "Settlement Discount/" + LC_UnpaidCur.
            FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
            IF NOT AVAILABLE SUBFYL THEN DO:
               ASSIGN LD_Discount = SUBFYL.Discount.
            END.
            ELSE DO:
               ASSIGN LD_Discount = 0.
            END.
         END.
         ASSIGN LI_PIN = UNPAID.PIN
                LI_PIN:LABEL = "PIN"
                LD_OutStanding:LABEL = "Outstanding/" + LC_UnpaidCur
                LD_Outstanding = UNPAID.TotalFC - UNPAID.PaidFC - 
                                 (LD_Discount + UNPAID.AddDiscountFC)
                LD_Outstanding:FGCOLOR = (IF LD_Outstanding < 0 THEN 14 ELSE 7)
                LD_Outstanding:BGCOLOR = (IF LD_Outstanding < 0 THEN 7 ELSE 14)
                LC_ClaimNo = "".
         RUN lib\GetPName.p (UNPAID.PIN, no, OUTPUT LC_PINAcName).
         HIDE LI_PINSeq UNPAID.Product UNPAID.Policy_No
              UNPAID.CollectorCode UNPAID.Col_Code
              UNPAID.AddDiscountFC LD_Discount LD_Outstanding.
         IF LOOKUP(UNPAID.ReferCode, "CPD#,CPA#,CRD#,CRA#,PCF#") > 0 THEN DO:
            LC_ClaimNo = "Not Found!".
            FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = UNPAID.SerialNo NO-LOCK NO-ERROR.
            IF AVAILABLE CLAIMDET THEN DO:
               FIND CLAIMS WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo NO-LOCK NO-ERROR.
               IF AVAILABLE CLAIMS THEN
                  LC_CLaimNo = CLAIMS.Sub_Journal + "/" + 
                               STRING(CLAIMS.ClaimYear,"9999") + "/" +
                               TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")).
            END.
         END.
         DISPLAY LI_PIN LC_PINAcName
                 UNPAID.Product         WHEN UNPAID.Product <> ""
                 UNPAID.Policy_No       WHEN UNPAID.Product <> ""
                 UNPAID.DueDate 
                 UNPAID.Prm_Status
                 UNPAID.Agt_Code        WHEN UNPAID.Agt_Code <> ""
                 UNPAID.CollectorCode   WHEN UNPAID.Product <> ""
                 UNPAID.Col_Code        WHEN UNPAID.Product <> ""
                 LD_Discount            WHEN CODES.Frn_Short = "S"
                 UNPAID.AddDiscountFC   WHEN CODES.Frn_Short = "S" AND
                                             LD_OutStanding  = 0
                 LD_Outstanding         WHEN LD_OutStanding <> 0
                 LC_ClaimNo             WHEN LC_CLaimNo <> "".
         ENABLE  UNPAID.Prm_Status.
       END.
     END CASE.
   END.
   ELSE DO:
      ASSIGN LC_SelRefer  = ""
             LI_SelSerial = 0.
      DISABLE Bn_PrintReceipts LL_PrintAll WITH FRAME Main-Dlg.   
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UNPAID.Prm_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPAID.Prm_Status Main-Dlg
ON VALUE-CHANGED OF UNPAID.Prm_Status IN FRAME Main-Dlg /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
   ASSIGN LC_CurCC   = ENTRY(2, LC_Work).
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   ASSIGN LC_CurLC   = ENTRY(2, LC_Work).

ASSIGN LC_Table   = "_UNPAID-REFER-CODE"
       LI_Fiscal  = PI_Fiscal
       LI_DocNo   = PI_DocNo
       LC_ReportType = "4GL".       /* Fixed for Now */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO WITH FRAME Main-Dlg
   ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LL_Work = LI_Year:MOVE-AFTER-TAB(MAIN-BRW:Handle)
          LL_Work = LI_Station:MOVE-AFTER-TAB(LI_Year:Handle)
          LL_Work = LI_Folio:MOVE-AFTER-TAB(LI_Station:Handle)
          LL_Work = CFLOWTRN.CFType:MOVE-AFTER-TAB(Btn_OK:Handle)
          LL_Work = CFLOWTRN.CFMode:MOVE-AFTER-TAB(CFLOWTRN.CFType:Handle)
          LL_Work = CFLOWDET.CFStatus:MOVE-AFTER-TAB(CFLOWTRN.CFMode:Handle)
          LL_Work = B_Previous:MOVE-AFTER-TAB(CFLOWDET.CFStatus:Handle)
          LL_Work = B_Next:MOVE-AFTER-TAB(B_Previous:Handle)
          LH_Cancel = MAIN-BRW:GET-BROWSE-COLUMN(5)
          LC_Cancel:VISIBLE = FALSE . /*Patricia Request# 2641 02/02/2006*/
   RUN SetFrame.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY LI_Year LI_Station LI_Folio LC_CurDesc LC_Cancel LL_PrintAll LC_Order 
      WITH FRAME Main-Dlg.
  IF AVAILABLE CFLOWTRN THEN 
    DISPLAY CFLOWTRN.CFType CFLOWTRN.CFMode CFLOWTRN.OCAmount CFLOWTRN.CFDate 
      WITH FRAME Main-Dlg.
  ENABLE LI_Year LI_Station LI_Folio CFLOWTRN.CFType B_Previous Bn_Print Btn_OK 
         CFLOWTRN.CFMode B_Next MAIN-BRW 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintEngine Main-Dlg 
PROCEDURE PrintEngine :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    /* Set the report parameters: */
    ASSIGN
        LC_Program = GetProgram("acc\reports\AccRep.prl", GL_Develop)
        LC_RepLib = LC_Program
        LC_RepName = "CFReceipts"
        LC_Title = "Receipts..."
        LC_OtherParameters = "SubTitle = "  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
        LI_Copies = 0  /* Set to 0 to enable the user to choose */
        LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
        LC_Filter = 'CFLOWSTL.CFYear = '  + TRIM(STRING(CFLOWTRN.CFYear,">>>>")) + ' AND ' +
                    'CFLOWSTL.CFDocNo = ' + TRIM(STRING(CFLOWTRN.CFDocNo,">>>>>>>>>")) +
                    (IF NOT LL_PrintAll 
                        THEN (
                    ' AND CFLOWSTL.ReferCode = "' + LC_SelRefer + '" AND ' +
                    ' CFLOWSTL.SerialNo = ' + TRIM(STRING(LI_SelSerial,">>>>>>>>>"))
                    )
                        ELSE "").
    IF GL_Develop THEN DO:
       MESSAGE "Library:" LC_RepLib  SKIP
               " Report:" LC_RepName SKIP
               " Filter:" LC_Filter.
    END.       

    /* Call the report engine routine: */
    IF GL_Network THEN DO:
       RUN util\r-print.w (LC_RepLib, 
                           LC_RepName, 
                           LC_Title, 
                           LC_FilterType, 
                           LC_Filter, 
                           LC_OtherParameters, 
                           LI_Copies).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReceipts Main-Dlg 
PROCEDURE PrintReceipts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PL_PrintAll AS LOG NO-UNDO.
DEF VAR LI_Printed              AS INT NO-UNDO.
DEF VAR LI_NotPrinted           AS INT NO-UNDO.

DO WITH FRAME Main-Dlg:
   IF LC_ReportType <> "RB" THEN DO:
      FOR EACH T-SUBFYL:
          DELETE T-SUBFYL.
      END.
   END.
   ASSIGN LC_FileName = GC_Dir + "AReceipt.prn"
          LC_Program  = GetProgram("insur\reports\D-Rceipt.w", GL_Develop)
          LI_Printed  = 0
          LI_NotPrinted = 0.
   IF PL_PrintAll THEN DO:
      /* LL_Work = no.
      MESSAGE "Sure you want to Print ALL Receipts?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR". */
      IF LC_ReportType = "RB" THEN DO:
         FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear = CFLOWTRN.CFYear
                             AND CFLOWSTL.CFDocNo = CFLOWTRN.CFDocNo NO-LOCK,
             EACH CURRENCY OF CFLOWSTL   NO-LOCK,
             EACH CODES WHERE CODES.Tbl_Name = LC_Table 
                          AND CODES.Code = CFLOWSTL.ReferCode NO-LOCK:
             /***** Receipt Logic *****/
         END.
         RUN PrintEngine.
      END.
      ELSE DO:
         FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear = CFLOWTRN.CFYear
                             AND CFLOWSTL.CFDocNo = CFLOWTRN.CFDocNo 
                             AND (CFLOWSTL.ReferCode = "POL#" OR
                                  CFLOWSTL.ReferCode = "REF#") NO-LOCK,
             EACH SUBFYL   WHERE SUBFYL.Sub_SerNo  = CFLOWSTL.SerialNo NO-LOCK:
             FIND UNPAID   WHERE UNPAID.ReferCode  = CFLOWSTL.ReferCode
                             AND UNPAID.SerialNo   = CFLOWSTL.SerialNo NO-LOCK NO-ERROR.
             IF NOT AVAILABLE UNPAID THEN DO:
                LI_NotPrinted = LI_Printed + 1.
                NEXT.
             END.
             IF UNPAID.Prm_Status <> "P" THEN DO:
                LI_NotPrinted = LI_Printed + 1.
                NEXT.
             END.
             LI_Printed = LI_Printed + 1.
             CREATE T-SUBFYL.
             BUFFER-COPY   SUBFYL
                      TO T-SUBFYL.
         END.
         IF LI_Printed > 0 THEN DO:
            ASSIGN LC_Work = (IF LI_NotPrinted > 0 
                                 THEN ("Note: " + TRIM(STRING(LI_NotPrinted,">>>,>>9")) + " Receipts will Not be Printed.") 
                                 ELSE "")
                   LL_Work = no.
            MESSAGE TRIM(STRING(LI_Printed,">>>,>>9")) "Receipts" SKIP
                    "will be Printed by:" LC_OrderDesc SKIP
                    LC_Work SKIP(1)
                    "Would you like to Proceed?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Printing All Receipts..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN RETURN "".
            RUN VALUE(LC_Program) (LC_FileName + "," + LC_Order, ?).
            RUN util\ViewFilD.w (LC_FileName).
         END.
         ELSE DO:
            MESSAGE "No Receipt will be Printed." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
      END.
   END.
   ELSE DO:
      IF LC_ReportType = "RB" THEN DO:
         FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear = CFLOWTRN.CFYear
                             AND CFLOWSTL.CFDocNo = CFLOWTRN.CFDocNo 
                             AND CFLOWSTL.ReferCode = LC_SelRefer
                             AND CFLOWSTL.SerialNo  = LI_SelSerial NO-LOCK,
             EACH CURRENCY OF CFLOWSTL   NO-LOCK,
             EACH CODES WHERE CODES.Tbl_Name = LC_Table 
                          AND CODES.Code = CFLOWSTL.ReferCode NO-LOCK:
             /***** Receipt Logic *****/
         END.
         RUN PrintEngine.
      END.
      ELSE DO:
         FIND UNPAID WHERE UNPAID.ReferCode = LC_SelRefer
                       AND UNPAID.SerialNo   = LI_SelSerial NO-LOCK NO-ERROR.
         IF NOT AVAILABLE UNPAID THEN DO:
            MESSAGE "Could Not Find UNPAID Record!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "".
         END.
         IF UNPAID.Prm_Status <> "P" THEN DO:
            MESSAGE "Receipt is Printed ONLY when the" SKIP
                    "Total Due of:" TRIM(STRING(UNPAID.TotalFC,"->>>,>>>,>>>,>>9.99<")) CURRENCY.Cur_Short SKIP
                    "is Settled and Collected (in case of a Check)." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN "".
         END.
         FIND SUBFYL WHERE SUBFYL.Sub_SerNo = LI_SelSerial NO-LOCK NO-ERROR.
         IF NOT AVAILABLE SUBFYL THEN DO:
            MESSAGE "Could Not Find Subscription Record!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "".
         END.
         CREATE T-SUBFYL.
         BUFFER-COPY   SUBFYL
                  TO T-SUBFYL.
         RUN VALUE(LC_Program) (LC_FileName, RECID(T-SUBFYL)).
         RUN util\ViewFilD.w (LC_FileName).
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintStlDetails Main-Dlg 
PROCEDURE PrintStlDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Filter    AS CHAR  NO-UNDO.
DEF VAR LC_Report    AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Program = GetProgram("acc\reports\accrep.prl", GL_Develop)
           LC_Filter  = "CFLOWDET.CFYEAR = " + STRING(CFLOWDET.CFYEAR,"9999") + 
                        " AND CFLOWDET.CFDocNo = " + STRING(CFLOWDET.CFDocNo,"999999999").
    IF CFLOWTRN.CFType = "O" AND
       CFLOWTRN.CFMode = "K" THEN DO:
       LC_Report = "Check_Details".
    END.
    ELSE DO:
       LC_Report = "Settllement_Details".
    END.
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_Program SKIP
               " - Report:"  LC_Report SKIP
               " - Filter:"  LC_Filter.
    END.
    /* Call Report Engine Here */
    IF GL_NetWork THEN DO: 
       RUN util\R-Print.w (LC_Program,      /* Library Name */
                           LC_Report,       /* Report Name */
                           "Settlement Details...",
                           "O",           /* Override Filter */
                           LC_Filter,     /* Filter */
                           "",            /* Parameters */
                           0).            /* #Copies */
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Dlg 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN LC_WORK     = String(LI_DocNo, "999999999")
          LC_CheckStatus = ""
          LC_CheckStatus:BGCOLOR = 8
          LC_CheckStatus:TOOLTIP = ""
          LC_Document = STRING(LI_Fiscal,"9999") + "/" +
                        SUBSTR(LC_Work,1,2) + "-" + SUBSTR(LC_Work,3)
          LI_Year    = LI_Fiscal
          LI_Station = INTEGER(SUBSTR(LC_Work,1,2))
          LI_Folio   = INTEGER(SUBSTR(LC_Work,3)).
   FIND CFLOWTRN WHERE CFLOWTRN.CFYear  = LI_Fiscal
                   AND CFLOWTRN.CFDocNo = LI_DocNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CFLOWTRN THEN DO:
      MESSAGE "Settlement# " + LC_Document + " Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   FIND CFLOWDET WHERE CFLOWDET.CFYear  = CFLOWTRN.CFYear
                   AND CFLOWDET.CFDocNo = CFLOWTRN.CFDocNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN RETURN "ERROR".
   RUN lib\GetCYDes.p (CFLOWTRN.Cur_Code, no, OUTPUT LC_Work).
   ASSIGN LC_CurDesc = ENTRY(2, LC_Work).

   RUN enable_UI.

   IF CFLOWTRN.CFMode = "A" THEN DO:
      RUN lib\GetAcNam.p (CFLOWTRN.PIN, CFLOWTRN.PIN_Seq, no, OUTPUT LC_AccName).
      HIDE    {&LIST-1} {&LIST-2} CFLOWDET.SignedBy
              CFLOWTRN.BankPIN CFLOWTRN.BankPINSeq.
      DISPLAY CFLOWTRN.PIN CFLOWTRN.PIN_Seq LC_AccName.
   END.
   ELSE DO:
      HIDE    CFLOWTRN.PIN CFLOWTRN.PIN_Seq LC_AccName CFLOWDET.SignedBy.
   END.
      
   IF CFLOWTRN.CFMode = "K" THEN DO:
      LI_Work = INDEX("12345PIVC", CFLOWDET.CFStatus).
      IF LI_Work > 0 THEN
         ASSIGN LC_CheckStatus = 
          ENTRY(LI_Work," ON HAND, UNCLEARED, UNCLEARED, CLEARED, RETURNED, PENDING, ISSUED, V O I D, CANCELLED")
                LC_CheckStatus:BGCOLOR = INTEGER(ENTRY(LI_Work,"3,4,4,1,12,2,9,2,12"))
                LC_CheckStatus:TOOLTIP = (IF CFLOWTRN.CFType = "I" 
                                             THEN "Collected Check Status" 
                                             ELSE "Our Check Status"). 
      ELSE
         ASSIGN LC_CheckStatus = ""
                LC_CheckStatus:BGCOLOR = 8
                LC_CheckStatus:TOOLTIP = "".
      
      DISPLAY LC_CheckStatus
              CFLOWDET.CFStatus.
      ENABLE  CFLOWDET.CFStatus.
      IF CFLOWTRN.CFType = "O" THEN DO:
         ASSIGN CURRENCY.Cur_Short:FGCOLOR = 14
                CURRENCY.Cur_Short:BGCOLOR = 7
                LD_OC_Amt                  = CFLOWDET.OC_Amt
                LD_OC_Amt:FGCOLOR          = 14
                LD_OC_Amt:BGCOLOR          = 7
                CFLOWDET.SignedBy:LABEL    = "Signed by".
         RUN lib\GetAcNam.p (CFLOWTRN.BankPIN, CFLOWTRN.BankPINSeq, no, 
                              OUTPUT LC_AccName).
         HIDE LD_CashAmt.
         DISPLAY CFLOWTRN.BankPIN CFLOWTRN.BankPINSeq LC_AccName
                 CFLOWDET.SignedBy.
      END.
      ELSE DO:
         ASSIGN CURRENCY.Cur_Short:BGCOLOR = 14
                LD_OC_Amt                  = CFLOWDET.CheckAmt
                LD_OC_Amt:BGCOLOR          = 14
                LD_CashAmt                 = CFLOWDET.OC_Amt - CFLOWDET.CheckAmt
                LD_CashAmt:FGCOLOR         = (IF LD_CashAmt < 0 THEN 4 ELSE 11).
         HIDE CFLOWTRN.BankPIN CFLOWTRN.BankPINSeq LC_AccName.
         DISPLAY LD_CashAmt.
      END.
      ASSIGN CFLOWDET.LC_Amt:LABEL = LC_CurLC
             CFLOWDET.CC_Amt:LABEL = LC_CurCC.
      RUN lib\GetPName.p (CFLOWDET.Drawee, no, OUTPUT LC_Drawee).
         
      IF CFLOWTRN.CFType = "I" THEN DO:
         ASSIGN CFLOWDET.Drawer:LABEL = "Drawer"
                CFLOWDET.Drawee:LABEL = "Drawee".
         FIND BANKS WHERE BANKS.BankNo = CFLOWDET.BankNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE BANKS THEN
            ASSIGN LC_Clearing = "** Error - Not Found **".
         ELSE
            RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_Clearing).
         DISPLAY {&LIST-1}
                 {&LIST-2}
                 {&LIST-3}.
      END.
      ELSE DO:
         ASSIGN CFLOWDET.Drawer:LABEL = "Order of"
                CFLOWDET.Drawee:LABEL = "Drawn on".
         DISPLAY {&LIST-1}.
         HIDE {&LIST-2}
              {&LIST-3}.
      END.
   END.
   ELSE DO:
      HIDE {&LIST-1} {&LIST-2} {&LIST-3}
           CFLOWDET.CFStatus LD_CashAmt
           CFLOWTRN.BankPIN  CFLOWTRN.BankPINSeq.
   END.
   IF CFLOWTRN.CFType = "O" THEN DO:
      ASSIGN LC_CurDesc:FGCOLOR = 12
             CFLOWTRN.OCAmount:FGCOLOR = 12.
   END.
   ELSE DO:
      ASSIGN LC_CurDesc:FGCOLOR = 1
             CFLOWTRN.OCAmount:FGCOLOR = 1.
   END.
   IF CFLOWTRN.CFMode = "C" THEN DO:
      ASSIGN CFLOWDET.Drawer:LABEL = "Name"
             CFLOWDET.SignedBy:LABEL = "Bills".
      DISPLAY CFLOWDET.Drawer CFLOWDET.SignedBy.
   END.
   GET FIRST MAIN-BRW.
   IF AVAILABLE CFLOWSTL THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(CFLOWSTL) NO-ERROR.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

