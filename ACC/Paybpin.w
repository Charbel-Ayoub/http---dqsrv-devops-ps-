&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-SUBFYL FOR SUBFYL.
DEFINE BUFFER B-UNPAID FOR UNPAID.
DEFINE TEMP-TABLE T-UNPSOA NO-UNDO LIKE UNPSOA.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PayBPIN.w
 Description: Payment by PIN
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE GL-CHECKS        "_GL-CASH"
&SCOPED-DEFINE GL-CHECKS-PAYM   "CHK-PAYM-TRN"
&SCOPED-DEFINE GL-DISC-HDR      "_GL-PREM-ISSUED"
&SCOPED-DEFINE GL-DISCOUNT      "DISCOUNT"
&SCOPED-DEFINE GL-AGENTS        "_GL-AGENTS"
&SCOPED-DEFINE GL-AGTDISC       "DISCOUNTS"
&SCOPED-DEFINE GL-BANKS         "_GL-BANKS"
&SCOPED-DEFINE GL-BANKACC       "CUR-ACC-RES"
&SCOPED-DEFINE BANK-CHARGES     "BANK-CHARGES"
&SCOPED-DEFINE GL-DIFXCHG       "_GL-END-MONTH"
&SCOPED-DEFINE GL-POSDIF        "DIFF-EXCHANGE-POS"
&SCOPED-DEFINE GL-NEGDIF        "DIFF-EXCHANGE-NEG"

&SCOPED-DEFINE MAX-STL-DISC     "MAX-STL-DISC"
&SCOPED-DEFINE MAX-STL-DIFF     "CASH-MAX-DIFF"
&SCOPED-DEFINE BACK-DATED-LIMIT "CK-BACK-DATED"
&SCOPED-DEFINE POST-DATED-LIMIT "CK-POST-DATED"
&SCOPED-DEFINE CHECK-CASH-DIFF  "CK-CASH-DIFF"
&SCOPED-DEFINE CLAIM-STAMPS     "CLAIM-STAMPS"

&SCOPED-DEFINE MODULE           PAYBPIN
&SCOPED-DEFINE MAIN-TABLE       UNPSOA
&SCOPED-DEFINE WHERE-CLAUSE     WHERE (UNPSOA.OCAmount <> 0 OR (UNPSOA.OCAmount = 0 AND UNPSOA.Discount <> 0)) ~
 AND UNPSOA.DueDate < dDueDate
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE RETURN-LIST      LC_Settle, LC_Mode, LC_SortBy
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes
&SCOPED-DEFINE B-CANCEL         yes

&SCOPED-DEFINE CHECK-DISPLAY    Check-Rect LC_ChkNo    LC_DraweeName LC_Drawer LD_ChkDate  LI_Drawee LC_Proceed LD_CheckAmt LD_CashAmt
&SCOPED-DEFINE CHECK-INPUT      LC_ChkNo   LD_ChkDate  LI_Drawee     LC_Drawer LD_CheckAmt LD_CashAmt

&SCOPED-DEFINE ACC-DISPLAY      LI_AccPIN LI_AccSeq LC_AccountName LC_Proceed
&SCOPED-DEFINE ACC-INPUT        LI_AccPIN LI_AccSeq

&SCOPED-DEFINE CKPAYM-DISPLAY   LC_ClearingName LI_BankNo LI_ClearSession
&SCOPED-DEFINE CKPAYM-INPUT     LI_BankNo

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PI_PIN      AS INT           NO-UNDO.
 DEF INPUT PARAMETER  PC_PAYER    AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 
 DEF VAR PI_PIN       AS INT  INIT 4451   NO-UNDO.
 DEF VAR PC_PAYER     AS CHAR INIT ""                   NO-UNDO.
 PI_PIN = 46353.  /* We Pay */
 PI_PIN = 534895. /* We Pay */
 PI_PIN = 369334.  /* We Collect */
 PI_PIN = 559231. /* We Pay */
 PI_PIN = 493431. /* We Pay */
 PI_PIN = 97851.   
 PI_PIN = 2208.
 PI_PIN = 3289.
 PI_PIN = 4411.
 FIND FIRST PERSONS  WHERE PERSONS.PIN = PI_PIN  NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 PI_PIN = PERSONS.PIN.
&ENDIF

DEF NEW SHARED TEMP-TABLE UNPSOA NO-UNDO LIKE UNPSOA.
DEF BUFFER B-PERSONS FOR PERSONS.

DEF VAR P_Action         AS CHAR INIT "View" NO-UNDO.
DEF VAR LC_StatusEnd     AS CHAR INIT "U"    NO-UNDO.
DEF VAR LC_LocalCurrency AS CHAR             NO-UNDO.
DEF VAR LC_CYCodesList   AS CHAR             NO-UNDO.
DEF VAR LC_CYDescList    AS CHAR             NO-UNDO.
DEF VAR LC_CYCodes       AS CHAR EXTENT 99   NO-UNDO.
DEF VAR LD_CYRates       AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LI_RoundTo       AS INT  EXTENT 99   NO-UNDO.
DEF VAR LD_OPCYRate      AS DEC              NO-UNDO.
DEF VAR LI_OPRound       AS INT              NO-UNDO.
DEF VAR LC_URefCodes     AS CHAR             NO-UNDO.
DEF VAR LC_URefDesc      AS CHAR             NO-UNDO.
DEF VAR LC_URefTables    AS CHAR             NO-UNDO.
DEF VAR LC_URefTypes     AS CHAR             NO-UNDO.
DEF VAR LC_URefRun       AS CHAR             NO-UNDO.
DEF VAR MAIN-REC         AS RECID            NO-UNDO.
DEF VAR LC_OPCurCode     AS CHAR             NO-UNDO.
DEF VAR LI_Cur           AS INT              NO-UNDO.
DEF VAR LD_MaxStlDisc    AS DEC              NO-UNDO.
DEF VAR LI_Doc_No        AS INT              NO-UNDO.
DEF VAR LL_Proceed       AS LOG              NO-UNDO.
DEF VAR LL_WePay         AS LOG              NO-UNDO.
DEF VAR LD_OTotDueFrom   AS DEC              NO-UNDO.
DEF VAR LD_OTotDueTo     AS DEC              NO-UNDO.

DEF VAR LC_CashGLNo      AS CHAR             NO-UNDO.
DEF VAR LC_ChecksGLNo    AS CHAR             NO-UNDO.
DEF VAR LC_ChkTrnGLNo    AS CHAR             NO-UNDO.
DEF VAR LC_DifXchGLNo    AS CHAR             NO-UNDO.
DEF VAR LC_ChargesAcc    AS CHAR             NO-UNDO.

DEF VAR LC_OPCode        AS CHAR             NO-UNDO.
DEF VAR LI_BackDays      AS INT              NO-UNDO.
DEF VAR LI_PostDays      AS INT              NO-UNDO.
DEF VAR LC_CCurCode      AS CHAR             NO-UNDO.
DEF VAR LI_CCur          AS INT              NO-UNDO.
DEF VAR LI_DocDetail     AS INT              NO-UNDO.
DEF VAR LD_TotDBLC       AS DEC              NO-UNDO.
DEF VAR LD_TotCRLC       AS DEC              NO-UNDO.
DEF VAR LC_AccDest       AS CHAR             NO-UNDO.
DEF VAR LD_LCMaxDisc     AS DEC              NO-UNDO.
DEF VAR LD_OCMaxDisc     AS DEC              NO-UNDO.
DEF VAR LD_CkCashDiff    AS DEC              NO-UNDO.
DEF VAR LD_CkCashDiffLC  AS DEC              NO-UNDO.
DEF VAR LD_CkCashDiffOC  AS DEC              NO-UNDO.
DEF VAR LC_BankStart     AS CHAR             NO-UNDO.
DEF VAR LD_LCMaxDiff     AS DEC              NO-UNDO.
DEF VAR LL_UserRates     AS LOG              NO-UNDO.
DEF VAR LD_UserDiff      AS DEC              NO-UNDO.

DEF VAR i                AS INT              NO-UNDO.
DEF VAR LC_PINName       AS CHAR             NO-UNDO.
DEF VAR LC_PINList       AS CHAR             NO-UNDO.
DEF VAR LI_NbrPINs       AS INT              NO-UNDO.
DEF VAR LC_PayerCode     AS CHAR             NO-UNDO.
DEF VAR LI_PayerPIN      AS INT              NO-UNDO.
DEF VAR LC_PayerName     AS CHAR             NO-UNDO.
DEF VAR LI_ClaimNoPIN    AS INT              NO-UNDO.
DEF VAR LI_FeesNoPIN     AS INT              NO-UNDO.
DEF VAR LI_RecoveryNoPIN AS INT              NO-UNDO.
DEF VAR LL_NoPIN         AS LOG              NO-UNDO.
DEF VAR LI_DraweeNo      AS INT              NO-UNDO.
DEF VAR LI_NbrSubrogat   AS INT              NO-UNDO.
DEF VAR LD_ClmStampsLC   AS DEC              NO-UNDO.
DEF VAR LL_EnableStamps  AS LOG              NO-UNDO.
DEF VAR LD_StampsFC      AS DEC              NO-UNDO.
DEF VAR LD_StampsLC      AS DEC              NO-UNDO.
DEF VAR LL_ParallelRun   AS LOG              NO-UNDO.
DEF VAR LC_Bills         AS CHAR             NO-UNDO.

DEF VAR dDueDate AS DATE NO-UNDO.
DEF VAR LC_ClaimType     AS CHAR             NO-UNDO.
DEF VAR LC_ColNoPay      AS CHAR             NO-UNDO.

DEF TEMP-TABLE T-LINKED NO-UNDO
    FIELD ReferCode LIKE UNPAID.ReferCode 
    FIELD SerialNo  LIKE UNPAID.SerialNo
    FIELD Details   AS CHAR FORMAT "X(400)"
    INDEX T-LINKED IS UNIQUE PRIMARY ReferCode SerialNo.

{incl\RollBack.i}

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
&Scoped-define INTERNAL-TABLES UNPSOA

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW UNPSOA.FullRefer UNPSOA.DueDate ~
(LC_CYCodes[Integer(UNPSOA.Cur_Code)]  +  " "  + trim(String(UNPSOA.OSAmountFC,"->>>>>>,>>>,>>9.99<"))) ~
(IF (UNPSOA.PayIt) THEN (IF UNPSOA.OCBalance = 0 THEN "A" ELSE "P") ELSE ("")) ~
(IF UNPSOA.OCAmount > 0 THEN trim(string(UNPSOA.OCAmount,">>>,>>>,>>>,>>9.99<")) ELSE "") ~
(IF UNPSOA.OCAmount < 0 THEN trim(string(- UNPSOA.OCAmount,">>>,>>>,>>>,>>9.99<")) ELSE "") ~
UNPSOA.OCPaid 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW UNPSOA.FullRefer 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW UNPSOA
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW UNPSOA
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH UNPSOA ~
      WHERE UNPSOA.OCAmount <> 0 NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH UNPSOA ~
      WHERE UNPSOA.OCAmount <> 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW UNPSOA
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW UNPSOA


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_AddPIN B_Reports B_Done LC_SortBy ~
LC_Settle SEL-Clients LL_Collecting LL_Paying LL_AllEntries CB_CashList ~
LL_Manual MAIN-BRW LC_TrnLibelle Bn_Proceed 
&Scoped-Define DISPLAYED-FIELDS UNPSOA.TotalFC UNPSOA.Discount ~
UNPSOA.PaidFC UNPSOA.OCAmount UNPSOA.OCBalance 
&Scoped-define DISPLAYED-TABLES UNPSOA
&Scoped-define FIRST-DISPLAYED-TABLE UNPSOA
&Scoped-Define DISPLAYED-OBJECTS LC_Payer LI_PIN LC_SortBy LC_Settle ~
SEL-Clients LL_Collecting LL_Paying LL_AllEntries CB_CashList LL_Manual ~
LC_TrnLibelle LC_OPCYDes-3 LD_Settlement LC_Mode LD_EntrySettlement ~
LD_TotDueFrom LD_TotDueTo LD_Balance LC_OPCYDes LC_OPCYDes-2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-4 B_Discount UNPSOA.TotalFC UNPSOA.Discount ~
UNPSOA.PaidFC UNPSOA.OCAmount 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Detail 
     LABEL "View Record" 
     SIZE 15 BY 1.14 TOOLTIP "View Selected Record Source"
     FONT 4.

DEFINE BUTTON Bn_Payments 
     LABEL "Show Payments":L 
     SIZE 22.4 BY 1
     FONT 4.

DEFINE BUTTON Bn_Proceed 
     LABEL "Press here to   Collect":L 
     SIZE 28.8 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_SettleDiscount 
     LABEL "Settlement Discount":L 
     SIZE 22.4 BY 1
     FONT 4.

DEFINE BUTTON Bn_Stamps 
     LABEL "Deduce Stamps" 
     SIZE 19.6 BY 1.14 TOOLTIP "Deduce Stamps"
     FONT 4.

DEFINE BUTTON B_AddPIN 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Include another PIN":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Bills 
     LABEL "Bills Details...":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Enter Bill(s) Details"
     FONT 4.

DEFINE BUTTON B_Cancel 
     LABEL "Cancel":L 
     SIZE 10.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_DelPIN 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete PIN Records":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Discount 
     LABEL "Apply Discount":L 
     SIZE 19.6 BY 1
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Receipt 
     LABEL "Print Receipt":L 
     SIZE 16.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Save 
     LABEL "Save":L 
     SIZE 10.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_StlSave 
     LABEL "Confirm Settlement":L 
     SIZE 22.2 BY 1.14
     FONT 4.

DEFINE VARIABLE CB_CashList AS CHARACTER FORMAT "X(256)":U 
     LABEL "&C/Y" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 28.4 BY 1 TOOLTIP "Select Settlement Currency"
     BGCOLOR 14 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_Warning AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 72.2 BY 3.24
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AccountName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_ChkNo AS CHARACTER FORMAT "X(20)" 
     LABEL "Check No" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_ClearingName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 36.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DocNo AS CHARACTER FORMAT "X(256)":U 
     LABEL "Doc.Folio" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.2 BY 1.05 TOOLTIP "Document folio"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_DraweeName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 47.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Drawer AS CHARACTER FORMAT "X(60)" 
     LABEL "Order of" 
     VIEW-AS FILL-IN 
     SIZE 60 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_OPCYDes AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 9.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_OPCYDes-2 AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 9.8 BY .76
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_OPCYDes-3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 13.8 BY 1.24
     BGCOLOR 15 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Payer AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 37.8 BY 1.05
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Proceed AS CHARACTER FORMAT "X(256)":U INITIAL "           PAY" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.38
     FONT 23 NO-UNDO.

DEFINE VARIABLE LC_RefType AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY .76
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_StatusHdr AS CHARACTER FORMAT "X(256)":U INITIAL " * Status" 
      VIEW-AS TEXT 
     SIZE 9 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_TrnLibelle AS CHARACTER FORMAT "X(100)" 
     LABEL "Ref" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.6 BY 1.05 TOOLTIP "Enter field and use cursors to scroll text"
     BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE VARIABLE LD_Balance AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .76 TOOLTIP "Settlement Balance"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_CashAmt AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Cash Amt" 
     VIEW-AS FILL-IN 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CheckAmt AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Chk.Amt" 
     VIEW-AS FILL-IN 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ChkDate AS DATE FORMAT "99/99/9999" 
     LABEL "Check date" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_EntrySettlement AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Settlement" 
     VIEW-AS FILL-IN 
     SIZE 22.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Settlement AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.24
     BGCOLOR 15 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_TotDueFrom AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .76 TOOLTIP "Total Due From Amount"
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_TotDueTo AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .76 TOOLTIP "Total Due To  Amount"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LI_AccPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Bank A/c" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_AccSeq AS INTEGER FORMAT "99" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_BankNo AS INTEGER FORMAT ">>9" INITIAL 0 
     LABEL "Clearing" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_ClearSession AS INTEGER FORMAT ">>>,>>9" INITIAL 0 
     LABEL "Ss#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_Drawee AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "Drawn on" 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_OrderPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Order of" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Mode AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "&Cash", "1",
"Chec&k", "2",
"in &A/c", "3"
     SIZE 39.8 BY 1.05
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Settle AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All &Entries", "1",
"Selected &Only", "2"
     SIZE 17.2 BY 1.86
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SortBy AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Due Date", "1",
"&Reference", "2"
     SIZE 14 BY 1.86 TOOLTIP "Sort List by..."
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Unpaid", "U",
"All Paid", "P",
"Partially", "L"
     SIZE 11.8 BY 3
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE Check-Rect
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74 BY 6.91.

DEFINE RECTANGLE RECT-100
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 2.52.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.2 BY 1.52.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74 BY 10.29.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.6 BY 10.29.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.2 BY 1.43.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 2.52.

DEFINE RECTANGLE RECT-99
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.4 BY 4.29.

DEFINE RECTANGLE Status-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.4 BY 3.76.

DEFINE VARIABLE SEL-Clients AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 68.8 BY 3.95 TOOLTIP "List of Involved Clients"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_AllEntries AS LOGICAL INITIAL yes 
     LABEL "Include ALL Entries" 
     VIEW-AS TOGGLE-BOX
     SIZE 30.4 BY .62
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LL_Collecting AS LOGICAL INITIAL yes 
     LABEL "You're Collecting":L 
     VIEW-AS TOGGLE-BOX
     SIZE 27.4 BY 1
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Manual AS LOGICAL INITIAL no 
     LABEL "&Manual Settlement":L 
     VIEW-AS TOGGLE-BOX
     SIZE 24.8 BY .62 TOOLTIP "Active to Settle Entries one by one"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_Paying AS LOGICAL INITIAL yes 
     LABEL "You're Paying":L 
     VIEW-AS TOGGLE-BOX
     SIZE 23.4 BY 1
     FGCOLOR 12 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      UNPSOA SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      UNPSOA.FullRefer FORMAT "X(30)":U COLUMN-FONT 4
      UNPSOA.DueDate COLUMN-LABEL "  Due date" FORMAT "99/99/9999":U
      (LC_CYCodes[Integer(UNPSOA.Cur_Code)]  +  " "  + trim(String(UNPSOA.OSAmountFC,"->>>>>>,>>>,>>9.99<"))) COLUMN-LABEL "O/standing in C/y" FORMAT "X(23)":U
            COLUMN-FGCOLOR 3
      (IF (UNPSOA.PayIt) THEN (IF UNPSOA.OCBalance = 0 THEN "A" ELSE "P") ELSE ("")) COLUMN-LABEL " *" FORMAT "X(1)":U
      (IF UNPSOA.OCAmount > 0 THEN trim(string(UNPSOA.OCAmount,">>>,>>>,>>>,>>9.99<")) ELSE "") COLUMN-LABEL "Due from amount" FORMAT "X(22)":U
            COLUMN-FGCOLOR 9
      (IF UNPSOA.OCAmount < 0 THEN trim(string(- UNPSOA.OCAmount,">>>,>>>,>>>,>>9.99<")) ELSE "") COLUMN-LABEL "Due to amount" FORMAT "X(22)":U
            COLUMN-FGCOLOR 4
      UNPSOA.OCPaid COLUMN-LABEL "Settlement" FORMAT "->>>>>>,>>>,>>9.99<":U
  ENABLE
      UNPSOA.FullRefer
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 137.8 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_AddPIN AT ROW 1.1 COL 40.2 HELP
          "Add PIN Settlement Records"
     B_DelPIN AT ROW 1.1 COL 45.8 HELP
          "Delete PIN Settlement Records"
     LC_Payer AT ROW 1.19 COL 1.6 NO-LABEL
     LI_PIN AT ROW 1.19 COL 54.6 COLON-ALIGNED
     B_Reports AT ROW 1.57 COL 127 HELP
          "Reports"
     B_Done AT ROW 1.57 COL 132.8 HELP
          "Done"
     Bn_Stamps AT ROW 1.62 COL 105.8 HELP
          "Deduce Stamps?"
     LC_SortBy AT ROW 1.81 COL 72 HELP
          "Select Order" NO-LABEL
     LC_Settle AT ROW 1.81 COL 87.2 HELP
          "Select What to Settle" NO-LABEL
     SEL-Clients AT ROW 2.62 COL 1 HELP
          "Clients involved ( Press [Ins] to add a New Client )" NO-LABEL
     LL_Collecting AT ROW 3.05 COL 105.8
     LL_Paying AT ROW 3.05 COL 106
     LL_AllEntries AT ROW 4.05 COL 71.6 HELP
          "Set Due Date Scope"
     CB_CashList AT ROW 4.38 COL 108.4 COLON-ALIGNED HELP
          "Settlement Currency"
     LL_Manual AT ROW 4.95 COL 71.6 HELP
          "Define Settlement Amounts Manually / Entry"
     MAIN-BRW AT ROW 6.62 COL 1
     LC_TrnLibelle AT ROW 13.95 COL 5 COLON-ALIGNED HELP
          "Reference (Cannot be Changed, use Cursor to scroll)"
     LC_OPCYDes-3 AT ROW 14.1 COL 94 COLON-ALIGNED NO-LABEL
     LD_Settlement AT ROW 14.1 COL 108 COLON-ALIGNED HELP
          "Settlement Amount" NO-LABEL DEBLANK  AUTO-RETURN 
     Bn_Proceed AT ROW 14.14 COL 66.4 HELP
          "Accept settlement amount and define settlement mode"
     Bn_SettleDiscount AT ROW 15.05 COL 41 HELP
          "Apply Settlement Discount"
     LC_Proceed AT ROW 15.57 COL 45.4 COLON-ALIGNED NO-LABEL
     LC_Mode AT ROW 15.81 COL 66.4 HELP
          "Enter Settlement mode" NO-LABEL
     LC_DocNo AT ROW 15.81 COL 115 COLON-ALIGNED
     LI_AccPIN AT ROW 16.91 COL 76.2 COLON-ALIGNED HELP
          "Enter Settlement Account PIN" AUTO-RETURN 
     LC_ChkNo AT ROW 16.91 COL 76.2 COLON-ALIGNED HELP
          "Enter Check No." DEBLANK  AUTO-RETURN 
     LI_AccSeq AT ROW 16.91 COL 89.6 COLON-ALIGNED HELP
          "A/c Sequence no." NO-LABEL DEBLANK  AUTO-RETURN 
     LD_ChkDate AT ROW 16.91 COL 122.2 COLON-ALIGNED HELP
          "Date of Check" DEBLANK  AUTO-RETURN 
     Bn_Payments AT ROW 16.95 COL 41 HELP
          "Show Partial Payments"
     B_Discount AT ROW 16.95 COL 66.8 HELP
          "Apply / Update Premium Discount"
     LC_Warning AT ROW 18 COL 66.4 NO-LABEL
     LC_AccountName AT ROW 18 COL 64.6 COLON-ALIGNED NO-LABEL
     LI_Drawee AT ROW 18 COL 76.2 COLON-ALIGNED HELP
          "Enter Drawee Bank PIN" DEBLANK  AUTO-RETURN 
     LC_DraweeName AT ROW 18 COL 88.6 COLON-ALIGNED NO-LABEL
     LD_EntrySettlement AT ROW 18.91 COL 16 COLON-ALIGNED HELP
          "Settlement Amount of Selected Entry" DEBLANK  AUTO-RETURN 
     LD_CheckAmt AT ROW 19.1 COL 76.2 COLON-ALIGNED HELP
          "Enter Check Amount" DEBLANK  AUTO-RETURN 
     LD_CashAmt AT ROW 19.1 COL 113.8 COLON-ALIGNED HELP
          "Enter Cash Amount if Applicable" DEBLANK  AUTO-RETURN 
     LI_OrderPIN AT ROW 19.1 COL 123.2 COLON-ALIGNED HELP
          "Enter Check Beneficiary PIN (0 if Unkown to System)" AUTO-RETURN 
     UNPSOA.TrnLibelle AT ROW 20.19 COL 76.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Libelle" FORMAT "X(50)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 60 BY 1.05 TOOLTIP "Change A/c Libelle"
          BGCOLOR 15 FGCOLOR 1 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 140.2 BY 23.43
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_Drawer AT ROW 20.19 COL 76.2 COLON-ALIGNED HELP
          "Enter Drawer Name" DEBLANK  AUTO-RETURN 
     LC_Status AT ROW 20.81 COL 51.8 HELP
          "Entry Status" NO-LABEL
     LI_BankNo AT ROW 21.29 COL 76.2 COLON-ALIGNED HELP
          "Clearing Bank (Central Bank#)" DEBLANK  AUTO-RETURN 
     LC_ClearingName AT ROW 21.29 COL 84.4 COLON-ALIGNED NO-LABEL
     LI_ClearSession AT ROW 21.29 COL 126.4 COLON-ALIGNED
     Bn_Detail AT ROW 22.67 COL 2 HELP
          "View Selected Record Source"
     B_Save AT ROW 22.67 COL 18 HELP
          "Save record"
     B_Cancel AT ROW 22.67 COL 29.8 HELP
          "Cancel"
     B_Receipt AT ROW 22.67 COL 66.6 HELP
          "Print Settlement Receipt"
     B_Bills AT ROW 22.67 COL 83.4 HELP
          "Print Settlement Receipt"
     B_StlSave AT ROW 22.67 COL 116 HELP
          "Confirm Settlement"
     LD_TotDueFrom AT ROW 5.81 COL 68.8 COLON-ALIGNED NO-LABEL
     LD_TotDueTo AT ROW 5.81 COL 91.6 COLON-ALIGNED NO-LABEL
     LD_Balance AT ROW 5.81 COL 114.4 COLON-ALIGNED NO-LABEL
     UNPSOA.TotalFC AT ROW 15.29 COL 16 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.4 BY .76
          BGCOLOR 7 FGCOLOR 15 
     UNPSOA.Discount AT ROW 16.1 COL 16 COLON-ALIGNED FORMAT " ->>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.4 BY .76
          BGCOLOR 7 FGCOLOR 15 
     UNPSOA.AddDiscount AT ROW 16.1 COL 39 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT " >>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.4 BY .76
          BGCOLOR 4 FGCOLOR 14 
     UNPSOA.PaidFC AT ROW 17.05 COL 16 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.4 BY .76
          BGCOLOR 7 FGCOLOR 15 
     UNPSOA.OCAmount AT ROW 18 COL 16 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.4 BY .76
          BGCOLOR 14 FGCOLOR 1 
     LC_RefType AT ROW 18 COL 39 COLON-ALIGNED NO-LABEL
     LC_OPCYDes AT ROW 18.91 COL 39 COLON-ALIGNED NO-LABEL
     UNPSOA.OCBalance AT ROW 20 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Balance after" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.4 BY .76
          BGCOLOR 14 FGCOLOR 1 
     LC_OPCYDes-2 AT ROW 20 COL 39 COLON-ALIGNED NO-LABEL
     LC_StatusHdr AT ROW 20 COL 50.4 COLON-ALIGNED NO-LABEL
     UNPSOA.CollectorCode AT ROW 21.62 COL 16 COLON-ALIGNED FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 9.8 BY .76
          BGCOLOR 1 FGCOLOR 14 FONT 4
     UNPSOA.Col_Code AT ROW 21.62 COL 39 COLON-ALIGNED
          LABEL "Dispatch" FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 9.8 BY .76
          BGCOLOR 1 FGCOLOR 15 FONT 4
     RECT-98 AT ROW 1.43 COL 70.8
     Status-RECT AT ROW 20.29 COL 51.4
     RECT-4 AT ROW 13.76 COL 1.2
     RECT-100 AT ROW 1.43 COL 86.4
     RECT-2 AT ROW 1.43 COL 104.8
     RECT-99 AT ROW 1.43 COL 70.8
     Check-Rect AT ROW 15.62 COL 65.6
     RECT-5 AT ROW 2.86 COL 104.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 140.2 BY 23.43
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-3 AT ROW 13.76 COL 65.6
     " Order" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 1.1 COL 71.6
          FONT 4
     " Settle" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 1.1 COL 87.2
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 140.2 BY 23.43
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-SUBFYL B "?" ? ims SUBFYL
      TABLE: B-UNPAID B "?" ? ims UNPAID
      TABLE: T-UNPSOA T "?" NO-UNDO ims UNPSOA
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Unpaid by Client"
         COLUMN             = 55.6
         ROW                = 7.86
         HEIGHT             = 23.43
         WIDTH              = 140.2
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
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_Manual MAIN-FRAME */
/* SETTINGS FOR FILL-IN UNPSOA.AddDiscount IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
/* SETTINGS FOR BUTTON Bn_Detail IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Detail:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Payments IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Payments:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_SettleDiscount IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SettleDiscount:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Bills IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Bills:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_DelPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Discount IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_Discount:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Receipt IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Receipt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_StlSave IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_StlSave:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE Check-Rect IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Check-Rect:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPSOA.CollectorCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-FORMAT                                      */
ASSIGN 
       UNPSOA.CollectorCode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPSOA.Col_Code IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       UNPSOA.Col_Code:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPSOA.Discount IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN LC_AccountName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_AccountName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ChkNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ChkNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ClearingName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ClearingName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_DocNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_DocNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_DraweeName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_DraweeName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Drawer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Drawer:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LC_Mode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OPCYDes IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OPCYDes-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OPCYDes-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Payer IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Proceed IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Proceed:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_RefType IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_RefType:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LC_Status IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Status:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_StatusHdr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR EDITOR LC_Warning IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Warning:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_Warning:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LD_Balance IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CashAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CashAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_CheckAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CheckAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ChkDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ChkDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_EntrySettlement IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Settlement IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotDueFrom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotDueTo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_AccPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_AccPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_AccPIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_AccSeq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_AccSeq:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_AccSeq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_BankNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_BankNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_BankNo:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_ClearSession IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_ClearSession:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Drawee IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_Drawee:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_Drawee:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_OrderPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_OrderPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_OrderPIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LL_Collecting:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LL_Paying:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPSOA.OCAmount IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPSOA.OCBalance IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN UNPSOA.PaidFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE RECT-100 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-99 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE Status-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNPSOA.TotalFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPSOA.TrnLibelle IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       UNPSOA.TrnLibelle:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.UNPSOA"
     _Options          = "NO-LOCK"
     _Where[1]         = "UNPSOA.OCAmount <> 0"
     _FldNameList[1]   > ims.UNPSOA.FullRefer
"UNPSOA.FullRefer" ? "X(30)" "character" ? ? 4 ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.UNPSOA.DueDate
"UNPSOA.DueDate" "  Due date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(LC_CYCodes[Integer(UNPSOA.Cur_Code)]  +  "" ""  + trim(String(UNPSOA.OSAmountFC,""->>>>>>,>>>,>>9.99<"")))" "O/standing in C/y" "X(23)" ? ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF (UNPSOA.PayIt) THEN (IF UNPSOA.OCBalance = 0 THEN ""A"" ELSE ""P"") ELSE (""""))" " *" "X(1)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(IF UNPSOA.OCAmount > 0 THEN trim(string(UNPSOA.OCAmount,"">>>,>>>,>>>,>>9.99<"")) ELSE """")" "Due from amount" "X(22)" ? ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"(IF UNPSOA.OCAmount < 0 THEN trim(string(- UNPSOA.OCAmount,"">>>,>>>,>>>,>>9.99<"")) ELSE """")" "Due to amount" "X(22)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.UNPSOA.OCPaid
"UNPSOA.OCPaid" "Settlement" "->>>>>>,>>>,>>9.99<" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON CTRL-C OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Detail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Detail MAIN-WIN
ON CHOOSE OF Bn_Detail IN FRAME MAIN-FRAME /* View Record */
DO:
   RUN ViewRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Payments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Payments MAIN-WIN
ON CHOOSE OF Bn_Payments IN FRAME MAIN-FRAME /* Show Payments */
DO:
   FIND UNPAID WHERE UNPAID.ReferCode = UNPSOA.ReferCode 
                 AND UNPAID.SerialNo  = UNPSOA.SerialNo NO-LOCK NO-ERROR.
   IF AVAILABLE UNPAID THEN 
      RUN acc\settlDet.w (BUFFER UNPAID).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Proceed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Proceed MAIN-WIN
ON CHOOSE OF Bn_Proceed IN FRAME MAIN-FRAME /* Press here to   Collect */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .

   IF Bn_Proceed:LABEL = "Reset Settlement" THEN DO:
      RUN EnableBrowse.
      RETURN.
   END.
   RUN CheckPayments.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN SetMode.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LC_Mode:SENSITIVE = yes.
   APPLY "VALUE-CHANGED" TO LC_Mode.
   APPLY "ENTRY" TO LC_Mode.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SettleDiscount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SettleDiscount MAIN-WIN
ON CHOOSE OF Bn_SettleDiscount IN FRAME MAIN-FRAME /* Settlement Discount */
DO:
   ASSIGN LL_Work = no.
   MESSAGE "You have asked to Settle the Balance" SKIP
           "of " + LC_OPCYDes + " " + trim(string(UNPSOA.OCBalance,">>>,>>>,>>>,>>9.99<")) +
                   " as a Settlement Discount" SKIP(1)
           "Would you like to Proceed?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm your Action"
    UPDATE LL_WORK.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   DO TRANSACTION
      ON ERROR   UNDO, RETURN "ERROR"
      ON STOP    UNDO, RETURN "ERROR"
      ON QUIT    UNDO, RETURN "ERROR"
      WITH FRAME MAIN-FRAME:
      FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.  
      IF AVAILABLE UNPSOA THEN DO:
         ASSIGN UNPSOA.AddDiscount   = UNPSOA.OCBalance
                UNPSOA.AddDiscountLC = ROUND(UNPSOA.AddDiscount * 
                                             LD_CYRates[INTEGER(LC_OPCurCOde)], LI_RoundTo[LI_Cur])
                UNPSOA.OCBalance     = UNPSOA.OCAmount - (UNPSOA.OCPaid + 
                                                          UNPSOA.AddDiscount).
         DISPLAY UNPSOA.AddDiscount
                 UNPSOA.OCBalance.
         RUN ComputeOSAmt (no).
         FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC NO-LOCK NO-ERROR.
         ASSIGN LL_WORK = MAIN-BRW:REFRESH().
         APPLY "VALUE-CHANGED" TO MAIN-BRW.
         APPLY "ENTRY" TO MAIN-BRW.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Stamps
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Stamps MAIN-WIN
ON CHOOSE OF Bn_Stamps IN FRAME MAIN-FRAME /* Deduce Stamps */
DO:
   RUN DeduceStamps.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_AddPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_AddPIN MAIN-WIN
ON CHOOSE OF B_AddPIN IN FRAME MAIN-FRAME /* Include another PIN */
DO:
   DO WITH FRAME MAIN-FRAME:
      IF LI_PIN = LI_ClaimNoPIN OR
         LI_PIN = LI_FeesNoPIN  OR
         LI_PIN = LI_RecoveryNoPIN THEN DO:
         MESSAGE "Option Not Available for this PIN!"
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.

      HIDE B_Done B_Reports LC_Settle LC_SortBy 
           LL_Manual  Status-RECT LC_StatusHdr LC_Status LC_RefType
           Bn_SettleDiscount Bn_Payments B_AddPIN B_DelPIN
           {&LIST-1}
           UNPSOA.AddDiscount LD_EntrySettlement LC_OPCYDes LC_OPCYDes-2 
           UNPSOA.OCBalance.
      DISABLE CB_CashList MAIN-BRW Bn_Proceed.
      HIDE {&CHECK-DISPLAY}
           {&ACC-DISPLAY} LI_OrderPIN
           {&CKPAYM-DISPLAY}
           LC_DocNo B_StlSave.
      IF LL_Paying:VISIBLE         THEN LL_Paying:SENSITIVE         = no.
      IF LL_Collecting:VISIBLE     THEN LL_Collecting:SENSITIVE     = no.
      ASSIGN LI_PIN:SENSITIVE = yes.
      APPLY "ENTRY" TO LI_PIN.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Bills
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Bills MAIN-WIN
ON CHOOSE OF B_Bills IN FRAME MAIN-FRAME /* Bills Details... */
DO:
   DO WITH FRAME MAIN-FRAME:
      RUN util\InpChar.w ("Foreign Bill(s) nos",
                          "Enter Foreign Bill(s) Numbers",
                          "X(100)",
                          "Enter Foreign Bill(s) Nos you're Cashing",
                          INPUT-OUTPUT LC_Bills,
                          INPUT-OUTPUT LL_Work).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   DO WITH FRAME MAIN-FRAME:
      ASSIGN LD_EntrySettlement:SENSITIVE = no.
      HIDE   B_Save B_Cancel.
      VIEW   B_Done B_Reports LC_Settle LC_SortBy LD_Settlement LL_Manual
             Bn_Payments.
      ENABLE CB_CashList  MAIN-BRW.
      /* IF LD_Settlement <> 0        THEN VIEW Bn_Proceed. */
      IF LL_Paying:VISIBLE         THEN LL_Paying:SENSITIVE         = yes.
      IF LL_Collecting:VISIBLE     THEN LL_Collecting:SENSITIVE     = yes.
      IF Bn_SettleDiscount:VISIBLE THEN Bn_SettleDiscount:SENSITIVE = yes.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DelPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DelPIN MAIN-WIN
ON CHOOSE OF B_DelPIN IN FRAME MAIN-FRAME /* Delete PIN Records */
DO:
   DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_Work = Trim(String(LI_PIN,">>>>>>>9"))
             LI_Work = LOOKUP(LC_Work, LC_PINList).
      IF LI_Work > 0 THEN DO:
         /* MESSAGE "Before:" LC_PINList. */
         ASSIGN LL_Work = SEL-Clients:DELETE(LI_Work)
                ENTRY(LI_Work, LC_PINList) = ""
                LC_Work     = LC_PINList
                LC_PINList  = "".
         DO i = 1 TO NUM-ENTRIES(LC_Work):
            IF ENTRY(i, LC_Work) <> "" THEN
               ASSIGN LC_PINList = LC_PINList + "," + ENTRY(i,LC_Work).
         END.
         ASSIGN LC_PINList = SUBSTR(LC_PINList,2)
                LI_NbrPINs = NUM-ENTRIES(LC_PINList).
         IF LI_NbrPINS > 0 THEN
            ASSIGN SEL-Clients = SEL-Clients:ENTRY(LI_NbrPINS).
         ELSE 
            ASSIGN SEL-Clients = ?.
         /* MESSAGE "After:" LC_PINList. */
         FOR EACH UNPSOA WHERE UNPSOA.PIN = LI_PIN:
             DELETE UNPSOA.
         END.
         /*
         FOR EACH UNPSOA:
             ASSIGN UNPSOA.PayIt = no.
         END. */
         DISPLAY SEL-Clients.
         APPLY "VALUE-CHANGED" TO SEL-Clients.
         RUN ComputeOSAmt (no).
         RUN OpenQuery.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Discount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Discount MAIN-WIN
ON CHOOSE OF B_Discount IN FRAME MAIN-FRAME /* Apply Discount */
DO:
DEF VAR LD_PremCYRate    AS DEC        NO-UNDO.
DEF VAR LD_DiscountLC    AS DEC        NO-UNDO.

   DO TRANSACTION
      ON ERROR   UNDO, RETURN NO-APPLY
      ON STOP    UNDO, RETURN NO-APPLY
      ON QUIT    UNDO, RETURN NO-APPLY
      WITH FRAME MAIN-FRAME:

      IF LOOKUP (UNPSOA.CollectorCode,"VIE,/21,/LA") > 0 THEN DO: /* Request# 8283 */
         MESSAGE "Applying Discount is not allowed " SKIP
                 "Unless you Change the Collector ." 
             VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.

      FIND UNPAID WHERE UNPAID.ReferCode = UNPSOA.ReferCode
                    AND UNPAID.SerialNo  = UNPSOA.SerialNo 
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE UNPAID THEN DO:
         MESSAGE "UNPAID Record Locked by Another User" SKIP
                 "Please, Try sometimes later"
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
      ASSIGN LL_Work = no
             MAIN-WIN:SENSITIVE = no.
      /* Serge: Request # 4101  02/11/2006 */
      IF LOOKUP(UNPSOA.ReferCode, "POL#,REF#") > 0 THEN DO:
          RUN acc\PrmDisc.w (UNPSOA.SerialNo, "U", OUTPUT LL_Work).
      END.
      ELSE DO:
          MESSAGE "Available Only for Premium(s)" skip
                  "With no Payment Schedule"
              VIEW-AS ALERT-BOX INFORMATION.
          MAIN-WIN:SENSITIVE = YES.
          APPLY "ENTRY" TO SELF.
          RETURN NO-APPLY.
      END.  
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
             MAIN-WIN:SENSITIVE = yes.
      IF LL_WORK THEN DO:
         APPLY "ENTRY" TO SELF.
         RETURN NO-APPLY.
      END.
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPSOA.SerialNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SUBFYL THEN UNDO, RETURN NO-APPLY.
      RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PremCYRate).
      ASSIGN UNPAID.Discount   = SUBFYL.Discount
             LD_DiscountLC     = ROUND(SUBFYL.Discount * LD_PremCYRate, LI_RoundTo[INTEGER(SUBFYL.Cur_Code)])
             UNPSOA.Discount   = SUBFYL.Discount
             UNPSOA.DiscountLC = LD_DiscountLC.
      RUN ComputeOCBalance.
      ASSIGN LL_Work = MAIN-BRW:REFRESH().
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      APPLY "ENTRY" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Receipt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Receipt MAIN-WIN
ON CHOOSE OF B_Receipt IN FRAME MAIN-FRAME /* Print Receipt */
DO:
   DO WITH FRAME MAIN-FRAME:

   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN PrintBrowse.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   DO WITH FRAME MAIN-FRAME:
      RUN UpdateEntry.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      ASSIGN LD_EntrySettlement:SENSITIVE = no.
      HIDE   B_Save B_Cancel.
      VIEW   B_Done B_Reports LC_Settle LC_SortBy LD_Settlement LL_Manual
             Bn_Payments.
      ENABLE CB_CashList  MAIN-BRW.
      IF LL_Paying:VISIBLE         THEN LL_Paying:SENSITIVE         = yes.
      IF LL_Collecting:VISIBLE     THEN LL_Collecting:SENSITIVE     = yes.
      IF Bn_SettleDiscount:VISIBLE THEN Bn_SettleDiscount:SENSITIVE = yes.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_StlSave
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_StlSave MAIN-WIN
ON CHOOSE OF B_StlSave IN FRAME MAIN-FRAME /* Confirm Settlement */
DO:
   DO WITH FRAME MAIN-FRAME:
      RUN lib\CheckTrn.p.
      IF RETURN-VALUE <> "" THEN RETURN .

      RUN SaveSettlement.
      ASSIGN LC_Work = RETURN-VALUE.
      IF LC_Work <> "" THEN DO:
         IF LC_Work <> "INVALID" THEN DO:
            MESSAGE "Settlement Operation was Aborted" SKIP(1)
                    "due to Returned Error [" + LC_Work + "]"
               VIEW-AS ALERT-BOX ERROR.
         END.
         RETURN NO-APPLY.
      END.
      LL_Work = yes.
      MESSAGE "Do you want to print Receipt/Payment Document?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please select Action" 
       UPDATE LL_WORK.
      IF LL_WORK AND AVAILABLE GLDOCHDR THEN DO:
         RUN ACC\REPORTS\R-DOC.P (RECID(GLDOCHDR)).
      END.
      RUN RecreateUNPSOA.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_CashList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_CashList MAIN-WIN
ON VALUE-CHANGED OF CB_CashList IN FRAME MAIN-FRAME /* C/Y */
DO:
   ASSIGN CB_CashList
          LI_Work = CB_CashList:LOOKUP(CB_CashList)
          LC_OPCurCode = ENTRY(LI_Work, LC_CYCodesList).
   IF LL_Manual THEN DO: 
      IF NOT LL_Manual:SENSITIVE THEN DO:
         ASSIGN LL_Manual:SENSITIVE = yes.
         APPLY "VALUE-CHANGED" TO LL_Manual.
         ASSIGN LL_Manual:SENSITIVE = no.
      END.
      ELSE DO:
         APPLY "VALUE-CHANGED" TO LL_Manual.
      END.
   END.
   RUN ComputeOSAmt (yes).
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ChkNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ChkNo MAIN-WIN
ON LEAVE OF LC_ChkNo IN FRAME MAIN-FRAME /* Check No */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Drawer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Drawer MAIN-WIN
ON LEAVE OF LC_Drawer IN FRAME MAIN-FRAME /* Order of */
DO:
   ASSIGN {&SELF-NAME}.
   RUN UpdateDrawer.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Mode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Mode MAIN-WIN
ON VALUE-CHANGED OF LC_Mode IN FRAME MAIN-FRAME
DO:
   DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_Mode
             B_Bills:VISIBLE = no
             LC_Bills = ""
             LC_Proceed = (IF Bn_Proceed:PRIVATE-DATA = "PAY"
                              THEN Fill(" ",11) ELSE "") +
                          Bn_Proceed:PRIVATE-DATA.
      IF LC_Mode = "2" THEN DO:        /* Check */
         IF Bn_Proceed:PRIVATE-DATA = "PAY" THEN DO:
            ASSIGN LI_AccPIN:LABEL = "Bank A/c"
                   LI_AccPIN:HELP  = "Enter Drawee Bank PIN"
                   LC_Drawer:LABEL = "Order of"
                   LC_Drawer:HELP  = "Enter Check Beneficiary Name"
                   LC_Drawer       = (IF LL_NoPIN THEN "" ELSE LC_PayerName)
                   LI_OrderPIN     = (IF LL_NoPIN THEN 0  ELSE LI_PayerPIN).
            HIDE    {&CHECK-DISPLAY} {&CKPAYM-DISPLAY}.
            DISPLAY {&ACC-DISPLAY} LC_DocNo LC_Drawer LI_OrderPIN.
                    
            DISABLE LC_Drawer.
            ENABLE  {&ACC-INPUT} LI_OrderPIN
                    B_StlSave.
            /* DISABLE LI_AccSeq. */
            APPLY "ENTRY" TO LI_AccPIN.
         END.
         ELSE DO:
            ASSIGN LC_Drawer:LABEL   = "Drawer"
                   LC_Drawer:HELP    = "Enter Drawer Name"
                   LC_Drawer         = LC_PayerName
                   LD_CheckAmt:LABEL = "Chk/" + LC_OPCYDes
                   LD_CashAmt:LABEL  = "Cash/" + LC_OPCYDes.
            HIDE    {&ACC-DISPLAY} LI_OrderPIN.
            DISPLAY {&CHECK-DISPLAY} LC_DocNo {&CKPAYM-DISPLAY}.
            ENABLE  {&CHECK-INPUT}
                    {&CKPAYM-INPUT}
                    B_StlSave.
            DISABLE LD_CashAmt.
            APPLY "ENTRY" TO LC_ChkNo.
         END.
         /*marie*/
         ASSIGN LI_BankNo                = 0 
                LD_CheckAmt              = 0
                LC_ChkNo                 = ""
                Li_BankNo:SCREEN-VALUE   = ""
                LD_CheckAmt:SCREEN-VALUE = ""
                LC_ChkNo:SCREEN-VALUE    = "" . /*marie*/
      END.
      ELSE DO:
         IF LC_Mode = "3" THEN DO:     /* in A/c */
            ASSIGN LI_AccPIN:LABEL = "A/c PIN"
                   LI_AccPIN:HELP  = "Enter 3rd-Party Account PIN".
            HIDE    {&CHECK-DISPLAY} LI_OrderPIN {&CKPAYM-DISPLAY}.
            DISPLAY {&ACC-DISPLAY} LC_DocNo.
            ENABLE  {&ACC-INPUT}
                    B_StlSave.
            APPLY "ENTRY" TO LI_AccPIN.
         END.
         ELSE DO:                      /* Cash */
            HIDE    {&CHECK-DISPLAY}
                    {&ACC-DISPLAY}   LI_OrderPIN
                    {&CKPAYM-DISPLAY}.
            ASSIGN LC_Drawer:LABEL = "Name"
                   LC_Drawer       = (IF LL_NoPIN THEN "" ELSE LC_PayerName).
            IF Bn_Proceed:PRIVATE-DATA <> "PAY" AND
               (LC_OpCurCode <> "01") AND
               (LD_Settlement <> 0) THEN 
               ASSIGN B_Bills:SENSITIVE = yes
                      B_Bills:VISIBLE   = yes.
            DISPLAY LC_Proceed LC_Drawer LC_DocNo.
            ENABLE  LC_Drawer B_StlSave.
            APPLY "ENTRY" TO LC_Drawer.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Settle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Settle MAIN-WIN
ON VALUE-CHANGED OF LC_Settle IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF LC_Settle = "1" THEN DO:
      CLOSE QUERY MAIN-BRW.
      FOR EACH UNPSOA WHERE UNPSOA.DueDate < dDueDate
                        AND UNPSOA.PayIt = no:
          ASSIGN UNPSOA.PayIt = yes.
      END.
   END.
   RUN ComputeOSAmt (no).
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_SortBy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SortBy MAIN-WIN
ON VALUE-CHANGED OF LC_SortBy IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Status MAIN-WIN
ON VALUE-CHANGED OF LC_Status IN FRAME MAIN-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_TrnLibelle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_TrnLibelle MAIN-WIN
ON HELP OF LC_TrnLibelle IN FRAME MAIN-FRAME /* Ref */
DO:
   RUN ReferHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_TrnLibelle MAIN-WIN
ON LEAVE OF LC_TrnLibelle IN FRAME MAIN-FRAME /* Ref */
DO:
   IF AVAILABLE UNPSOA THEN DO:
      RUN UpdateLibelle.
      DISPLAY LC_TrnLibelle WITH FRAME MAIN-FRAME.
   END.
   ELSE
      HIDE LC_TrnLibelle IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CashAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CashAmt MAIN-WIN
ON LEAVE OF LD_CashAmt IN FRAME MAIN-FRAME /* Cash Amt */
DO:
   ASSIGN {&SELF-NAME}.
   RUN UpdateCashAmt.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CheckAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CheckAmt MAIN-WIN
ON LEAVE OF LD_CheckAmt IN FRAME MAIN-FRAME /* Chk.Amt */
DO:
   ASSIGN {&SELF-NAME}
          LD_CashAmt:SENSITIVE = no.
   IF LD_CheckAmt > LD_Settlement THEN DO:
      ASSIGN LD_CkCashDiff = LD_CheckAmt - LD_Settlement.
      /* MESSAGE "CK:" LD_CheckAmt SKIP
              "SA:" LD_Settlement SKIP
              "DF:" LD_CkCashDiff SKIP
              "MX:" LD_CkCashDiffOC SKIP. */
      IF LD_CkCashDiff > LD_CkCashDiffOC THEN DO:
         MESSAGE "Maximum Cash Payment v/s Check is:" 
                 LC_OPCYDes-3 TRIM(STRING(LD_CkCashDiffOC, ">>>,>>>,>>9.99<"))
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LD_CashAmt:SENSITIVE = yes.
      APPLY "ENTRY" TO LD_CashAmt.
   END.
   ELSE DO:
      IF LD_CheckAmt < LD_Settlement THEN DO:
         MESSAGE "Invalid Check Amount!" 
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      ELSE DO:
         ASSIGN LD_CashAmt = 0.
         DISPLAY LD_CashAmt
            WITH FRAME MAIN-FRAME.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ChkDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ChkDate MAIN-WIN
ON LEAVE OF LD_ChkDate IN FRAME MAIN-FRAME /* Check date */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <> ? THEN DO:
      IF {&SELF-NAME} < TODAY THEN DO:
         ASSIGN LI_WORK = TODAY - {&SELF-NAME}.
         IF LI_WORK > LI_BackDays THEN DO:
            RUN SetError ("Back Dated Check Prior to Acceptable Limit").
            RETURN NO-APPLY.
         END.
      END.
      ELSE DO:
         ASSIGN LI_WORK = {&SELF-NAME} - TODAY.
         IF LI_WORK > LI_PostDays THEN DO:
            RUN SetError ("Post-Dated Check Beyond Acceptable Limit").
            RETURN NO-APPLY.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_EntrySettlement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_EntrySettlement MAIN-WIN
ON LEAVE OF LD_EntrySettlement IN FRAME MAIN-FRAME /* Settlement */
DO:
   RUN CheckDecimal.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   RUN CheckSettlement.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Settlement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Settlement MAIN-WIN
ON END-ERROR OF LD_Settlement IN FRAME MAIN-FRAME
DO:
   ASSIGN LD_Settlement = 0.
   DISPLAY LD_Settlement
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY"         TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Settlement MAIN-WIN
ON ENTRY OF LD_Settlement IN FRAME MAIN-FRAME
DO:
    IF UNPSOA.CollectorCode BEGINS "_" THEN DO: /* Viviane: Request# 3808 */
      MESSAGE " To settle this record manually you have to change the collector." SKIP(1)
              "Otherwise, settlement should be done thru Electronic Collection!!"
          VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
    END.

    IF LOOKUP (UNPSOA.CollectorCode,"VIE,/21,/LA") > 0 AND LOOKUP (UNPSOA.ReferCode,"POL#,REF#") > 0 THEN DO: /* Request# 8283 */
        MESSAGE " To settle this record manually you have to change the collector." 
            VIEW-AS ALERT-BOX INFORMATION.
        RETURN NO-APPLY.
    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Settlement MAIN-WIN
ON LEAVE OF LD_Settlement IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= 0 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN {&SELF-NAME} = 0
             {&SELF-NAME}:SENSITIVE = no.
      DISPLAY LD_Settlement.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      IF {&SELF-NAME} > 0 THEN DO:
         ASSIGN LC_SortBy = "1".
         DISPLAY LC_SortBy.
         APPLY "VALUE-CHANGED" TO LC_SortBy. 
         RUN AllocateAmount.
         IF RETURN-VALUE <> "" THEN DO:
            ASSIGN LL_Work = MAIN-BRW:REFRESH().
            RETURN NO-APPLY.
         END.
         ASSIGN {&SELF-NAME}:SENSITIVE = no.
         RUN ComputeOSAmt (no).
         RUN OpenQuery.
      END.
      ELSE DO:
         MESSAGE "You may not Pay Partial Settlement!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_AccPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccPIN MAIN-WIN
ON ENTRY OF LI_AccPIN IN FRAME MAIN-FRAME /* Bank A/c */
DO:
   IF LI_AccPIN = 0 THEN DO:
     ASSIGN LC_AccountName = (IF LC_Mode = "2"
                                 THEN "*** Missing Bank Account No ***"
                                 ELSE "*** Missing Settlement Account No ***").
     DISPLAY LC_AccountName
        WITH FRAME MAIN-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccPIN MAIN-WIN
ON HELP OF LI_AccPIN IN FRAME MAIN-FRAME /* Bank A/c */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_AccountName
   &SCOPED-DEFINE DISPLAY-MSG       no
   &SCOPED-DEFINE DEF-FILTER        LC_Filter
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = SELF:SCREEN-VALUE
          LH_PARENT:SENSITIVE = no.
   IF LL_WePay AND LC_Mode = "2" THEN
      RUN help\BkCurAc.w(LC_OPCurCode, no, INPUT-OUTPUT LC_RETURN).
   ELSE
      RUN help\Persons.w(no, "", INPUT-OUTPUT LC_RETURN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" AND
      NUM-ENTRIES(LC_RETURN) > 1 THEN DO:
      IF LL_WePay AND LC_Mode = "2" THEN DO:
         ASSIGN LC_Work = ENTRY(1,LC_RETURN)
                SELF:SCREEN-VALUE = ENTRY(1,LC_WORK,"-")
                LI_AccSeq = INTEGER(ENTRY(2,LC_WORK,"-"))
                LI_AccSeq:SCREEN-VALUE = ENTRY(2,LC_WORK,"-").
      END.
      ELSE DO:
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
                {&SELF-NAME}.
      END.
      RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), 
                          {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
      ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   END.
   APPLY "ENTRY" TO SELF.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG  
   &UNDEFINE DEF-FILTER
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccPIN MAIN-WIN
ON LEAVE OF LI_AccPIN IN FRAME MAIN-FRAME /* Bank A/c */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AccountName
  &SCOPED-DEFINE DISPLAY-MSG       no
  ASSIGN LI_AccPIN.
  IF LI_AccPIN = 0 THEN DO:
     ASSIGN LC_AccountName = (IF LC_Mode = "2"
                                 THEN "*** Missing Bank Account No ***"
                                 ELSE "*** Missing Settlement Account No ***").
     DISPLAY LC_AccountName
        WITH FRAME MAIN-FRAME.
     RETURN.
  END.

  {incl\PINLeave.i}
  RUN ValidatePIN.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_AccSeq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccSeq MAIN-WIN
ON HELP OF LI_AccSeq IN FRAME MAIN-FRAME
DO:
   IF Bn_Proceed:PRIVATE-DATA = "PAY" THEN RETURN NO-APPLY.
   {incl\FldHelp.i "help\PIN_Seq.w (LI_AccPIN, no, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccSeq MAIN-WIN
ON LEAVE OF LI_AccSeq IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_AccPIN
          {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      ASSIGN LC_AccountName = LC_AccountName + " ** Missing A/c# **".
      DISPLAY LC_AccountName
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      RUN lib\GetAcNam.p (LI_AccPIN, LI_AccSeq, no, OUTPUT LC_AccountName).
      DISPLAY LC_AccountName
         WITH FRAME MAIN-FRAME.
      IF RETURN-VALUE = "" THEN DO:
         FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_AccPIN
                         AND ACCOUNTS.PIN_Seq = LI_AccSeq NO-LOCK NO-ERROR.
         IF ACCOUNTS.Acc_Status    OR
            ACCOUNTS.Cur_Code <> LC_OPCurCode THEN DO:
            MESSAGE "Invalid Account!" SKIP
                    IF ACCOUNTS.Acc_Status THEN "- Account is Stopped" ELSE "" SKIP
                    IF ACCOUNTS.Cur_Code <> LC_OPCurCode
                       THEN "- A/c Currency must be " + LC_OPCYDes
                       ELSE ""
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
         IF LC_MODE = "2" THEN DO:
            IF Bn_Proceed:PRIVATE-DATA = "PAY" THEN DO:
               FIND BANKAC WHERE BANKAC.PIN = LI_AccPIN
                             AND BANKAC.PIN_Seq = LI_AccSeq NO-LOCK NO-ERROR.
               IF NOT AVAILABLE BANKAC THEN DO:
                  MESSAGE "You should Enter a Bank Checking Account!" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  RETURN NO-APPLY.
               END.
               IF BANKAC.CheckBooks < "1" THEN DO:
                  MESSAGE "Bank A/c DOES NOT SUPPORT CHECKS!" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  RETURN NO-APPLY.
               END.
            END.
         END.
      END.
      ELSE DO:
         IF LC_MODE = "2" THEN 
            MESSAGE "Bank A/c Not Found!" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
         ELSE
            MESSAGE "3rd Party A/c Not Found!" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.                     
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_BankNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_BankNo MAIN-WIN
ON HELP OF LI_BankNo IN FRAME MAIN-FRAME /* Clearing */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LH_PARENT:SENSITIVE = no.
  
  RUN help\ClrBanks.w (LC_OPCurCode, no, INPUT-OUTPUT LC_RETURN).
  
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" AND
      LC_RETURN <> ? THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_WORK   = ENTRY(1,LC_RETURN)
             LI_BankNo = INTEGER(ENTRY(1,LC_WORK, "-")).
      DISPLAY LI_BankNo.
      APPLY "ENTRY" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_BankNo MAIN-WIN
ON LEAVE OF LI_BankNo IN FRAME MAIN-FRAME /* Clearing */
DO:
   ASSIGN LI_BankNo.
   IF LI_BankNo = 0 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_ClearingName = "** Missing Clearing **".
      DISPLAY LC_ClearingName.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      FIND BANKS WHERE BANKS.BankNo = LI_BankNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE BANKS THEN DO:
         ASSIGN LC_ClearingName = "** Invalid Clearing **".
         DISPLAY LC_ClearingName.
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_ClearingName).
      DISPLAY LC_ClearingName.
      FIND FIRST BANKCLR WHERE BANKCLR.BankNo   = LI_BankNo
                           AND BANKCLR.Cur_Code = LC_OPCurCode
                           AND NOT BANKCLR.Stopped NO-LOCK NO-ERROR.
      IF NOT AVAILABLE BANKCLR OR
         AMBIGUOUS BANKCLR THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_ClearSession = BANKCLR.ClearSession.
      DISPLAY LI_ClearSession.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Drawee
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Drawee MAIN-WIN
ON HELP OF LI_Drawee IN FRAME MAIN-FRAME /* Drawn on */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_DraweeName
   &SCOPED-DEFINE DISPLAY-MSG       no
   {incl\FldHelp.i "help\CBanks.w (no, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Drawee MAIN-WIN
ON LEAVE OF LI_Drawee IN FRAME MAIN-FRAME /* Drawn on */
DO:
   ASSIGN LI_Drawee.
   IF LI_Drawee = 0 THEN DO:
      ASSIGN LC_DraweeName = "*** Missing Drawee Bank ***".
      DISPLAY LC_DraweeName
         WITH FRAME MAIN-FRAME.
      RETURN.
   END.
   FIND BANKS WHERE BANKS.BankNo = LI_Drawee NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKS THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN LI_DraweeNo = BANKS.PIN.     /* Save Bank PIN */
   FIND B-PERSONS WHERE B-PERSONS.PIN = LI_DraweeNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PERSONS THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   IF LENGTH(TRIM(B-PERSONS.FirstName)) > 34 THEN
      ASSIGN LC_DraweeName = B-PERSONS.Maiden.
   ELSE
      ASSIGN LC_DraweeName = B-PERSONS.FirstName.
   ASSIGN LC_DraweeName:SCREEN-VALUE = LC_DraweeName.
   IF B-PERSONS.Gender <> "B" THEN DO:
      MESSAGE "You must Enter a Bank PIN No." SKIP(1)
              "        Press F1 for Help"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_OrderPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_OrderPIN MAIN-WIN
ON HELP OF LI_OrderPIN IN FRAME MAIN-FRAME /* Order of */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_Drawer
   &SCOPED-DEFINE DISPLAY-MSG       no
   {incl\PINHelp.i}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_OrderPIN MAIN-WIN
ON LEAVE OF LI_OrderPIN IN FRAME MAIN-FRAME /* Order of */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Drawer
  &SCOPED-DEFINE DISPLAY-MSG       no
  ASSIGN {&SELF-NAME}.
  IF LI_OrderPIN = 0 THEN DO:
     IF NOT LL_WePay OR 
        LL_WePay AND LL_NoPIN THEN DO:
        ASSIGN LC_Drawer:SENSITIVE = yes.
        RETURN.
     END.
  END.
  ASSIGN LC_Drawer:SENSITIVE = no
         LC_Work = "".
  {\dqprog\incl\IFHelpGo.i}
  RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  IF RETURN-VALUE <> "" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  FIND B-PERSONS WHERE B-PERSONS.PIN = LI_OrderPIN NO-LOCK NO-ERROR.
  IF AVAILABLE B-PERSONS THEN DO:
     RUN lib\GetShort.p ("TITLE", B-PERSONS.Per_Title, "0", no, OUTPUT LC_Work).
     IF LC_Work = "*** ERROR ***" THEN LC_WORK = B-PERSONS.Per_Title.
  END.
  ASSIGN {&DESC-FIELD} = (IF LC_Work <> "" 
                             THEN (LC_Work + " ") 
                             ELSE "") + {&DESC-FIELD}
         {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON END-ERROR OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
   ASSIGN LI_PIN:SENSITIVE = no.
   DO WITH FRAME MAIN-FRAME:
      VIEW B_Done B_Reports LC_Settle LC_SortBy LL_Manual
           B_AddPIN B_DelPIN.
      IF AVAILABLE UNPSOA THEN 
         VIEW
           {&LIST-1}
           Status-RECT LC_StatusHdr LC_Status LC_RefType
           Bn_SettleDiscount Bn_Payments 
           UNPSOA.AddDiscount LD_EntrySettlement LC_OPCYDes LC_OPCYDes-2 
           UNPSOA.OCBalance.
      ENABLE CB_CashList MAIN-BRW 
             Bn_Proceed WHEN LD_Settlement <> 0.
      APPLY "VALUE-CHANGED" TO SEL-Clients.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LH_PARENT:SENSITIVE = no.
   CASE LC_PayerCode:
      WHEN ""  THEN RUN help\Persons.w (LL_WORK, "", INPUT-OUTPUT LC_RETURN).
      WHEN "A" THEN RUN help\Persons.w (LL_WORK, "", INPUT-OUTPUT LC_RETURN).
      WHEN "C" THEN RUN help\Persons.w (LL_WORK, "", INPUT-OUTPUT LC_RETURN).
   END.
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO:
     SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN).
  END.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
 DEF VAR LC_PIN        AS CHAR NO-UNDO.
 DEF VAR LD_AccBal     AS DEC  NO-UNDO.
 
 DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_PIN
          LC_PIN  = Trim(String(LI_PIN,">>>>>>>9"))
          LI_Work = LOOKUP(LC_PIN, LC_PINList).
   IF LI_Work > 0 THEN DO:
      MESSAGE "PIN Records Already Included"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   IF LI_PIN = LI_ClaimNoPIN OR
      LI_PIN = LI_FeesNoPIN  OR
      LI_PIN = LI_RecoveryNoPIN THEN DO:
      MESSAGE "PIN for Claims Payment/Recovery from 3rd-Party" SKIP (1)
              "w/o PIN, Cannot be Used Here!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   
   RUN lib\GetPName.p (LI_PIN, yes, OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LL_Work = no.
   FIND FIRST UNPAID WHERE UNPAID.PIN        = LI_PIN
                       AND UNPAID.Prm_Status = "U" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN DO:
      FOR EACH ACCOUNTS WHERE ACCOUNTS.PIN = LI_PIN NO-LOCK,
          EACH TPACCTF  WHERE TPACCTF.Fiscal_Year = GC_Fiscal 
                          AND TPACCTF.PIN  = ACCOUNTS.PIN NO-LOCK:
          RUN acc\GetAcBal.p (GC_Fiscal, TPACCTF.PIN, TPACCTF.PIN_Seq, "FC",
                              OUTPUT LD_AccBal).
          IF LD_AccBal <> 0 THEN DO:
             LL_Work = yes.
             LEAVE.
          END.
      END.
   END.
   ELSE DO:
      ASSIGN LL_Work = yes.
   END.
   IF NOT LL_Work THEN DO:
      MESSAGE "PIN: " + LC_PIN + " has No Unsettled Amounts"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Work          = LC_Work + " (" + LC_PIN + ")".
   RUN CreateUNPSOA (LI_PIN).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Unable to Include PIN's Records" SKIP
              "Due to ERROR [" + RETURN-VALUE + "]"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_Work).
   ASSIGN LC_Work          = LC_Work + " " + LC_PIN + " "
          LL_WORK          = SEL-Clients:ADD-LAST(LC_Work)
          LC_PINList       = LC_PINList + "," + LC_PIN
          SEL-Clients      = LC_Work
          LI_PIN:SENSITIVE = no
          LI_NbrPINs       = NUM-ENTRIES(LC_PINList).
   VIEW B_Done B_Reports LC_Settle LC_SortBy 
        LL_Manual  Status-RECT LC_StatusHdr LC_Status LC_RefType
        Bn_SettleDiscount Bn_Payments B_AddPIN B_DelPIN
        {&LIST-1}
        UNPSOA.AddDiscount LD_EntrySettlement LC_OPCYDes LC_OPCYDes-2 
        UNPSOA.OCBalance.
   DISPLAY SEL-Clients.
   ENABLE CB_CashList MAIN-BRW Bn_Proceed.
   RUN ComputeOSAmt (no).
   RUN OpenQuery.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AllEntries
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllEntries MAIN-WIN
ON VALUE-CHANGED OF LL_AllEntries IN FRAME MAIN-FRAME /* Include ALL Entries */
DO:
   RUN SetDueDate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Collecting
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Collecting MAIN-WIN
ON VALUE-CHANGED OF LL_Collecting IN FRAME MAIN-FRAME /* You're Collecting */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Manual
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Manual MAIN-WIN
ON VALUE-CHANGED OF LL_Manual IN FRAME MAIN-FRAME /* Manual Settlement */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN LC_Settle = "2"
             LC_Settle:SCREEN-VALUE = LC_Settle
             LC_Settle:SENSITIVE    = no.
      FOR EACH UNPSOA WHERE UNPSOA.DueDate < dDueDate: 
          IF UNPSOA.ReferCode = "STP#" THEN DO:
             IF LL_ParallelRun THEN
                ASSIGN LD_StampsLC = (IF LC_OPCurCode = "02" THEN 4524 ELSE LD_ClmStampsLC) * LI_NbrSubrogat
                       LD_StampsFC = LD_StampsLC.
             ELSE
                ASSIGN LD_StampsLC = LD_ClmStampsLC * LI_NbrSubrogat
                       LD_StampsFC = LD_StampsLC.
             ASSIGN UNPSOA.TotalFC     = LD_StampsFC
                    UNPSOA.TotalLC     = LD_StampsLC
                    UNPSOA.OSAmountFC  = UNPSOA.TotalFC 
                    UNPSOA.OSAmountLC  = UNPSOA.TotalLC
                    UNPSOA.OCAmount    = ROUND(UNPSOA.OSAmountFC * LD_CYRates[1]
                                           / LD_OPCYRate, LI_RoundTo[1])
                    UNPSOA.OCBalance   = 0
                    UNPSOA.OCPaid      = UNPSOA.OCAmount.
          END.
          ELSE DO:
             ASSIGN UNPSOA.PayIt = no.
          END.
      END.
      RUN ComputeOSAmt (no).
      RUN OpenQuery.
      IF LD_TotDueTo = 0 THEN
         ASSIGN LD_Settlement = 0
                LD_Settlement:SENSITIVE = yes.
      DISPLAY LD_Settlement WITH FRAME MAIN-FRAME.
      IF LD_TotDueTo = 0 THEN DO:
         APPLY "ENTRY" TO LD_Settlement.
         RETURN NO-APPLY.
      END.
      ELSE DO:
         APPLY "VALUE-CHANGED" TO MAIN-BRW.
         APPLY "ENTRY" TO MAIN-BRW.
      END.
      IF LC_SortBy = "2" THEN DO:
         LC_SortBy = "1".
         DISPLAY LC_SortBy WITH FRAME MAIN-FRAME.
         APPLY "VALUE-CHANGED" TO LC_SortBy.
      END.
   END.
   ELSE DO:
      ASSIGN LC_Settle:SENSITIVE     = yes
             LD_Settlement:SENSITIVE = no.
      DISPLAY LD_Settlement
         WITH FRAME MAIN-FRAME.
      RUN OpenQuery.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Paying
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Paying MAIN-WIN
ON VALUE-CHANGED OF LL_Paying IN FRAME MAIN-FRAME /* You're Paying */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF NOT LL_Proceed THEN
      DISPLAY LL_Manual WHEN AVAILABLE UNPSOA
         WITH FRAME MAIN-FRAME.
   IF NOT AVAILABLE UNPSOA THEN DO:
      HIDE {&LIST-1}
           LC_StatusHdr Status-RECT UNPSOA.AddDiscount UNPSOA.OCBalance
           LD_EntrySettlement LC_OPCYDes LC_OPCYDes-2 Bn_SettleDiscount
           Bn_Payments UNPSOA.TrnLibelle Bn_Detail LC_Status LC_RefType
         IN FRAME MAIN-FRAME.
      ASSIGN MAIN-REC = ?.
   END.
   /*{\dqprog\incl\tm-fixavc.i}.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_Proceed OR 
      UNPSOA.ReferCode = "STP#" THEN RETURN.
   IF NOT LL_Manual THEN DO:
      RUN FlipRecord.
      RETURN.
   END.
   ELSE DO:
      /*
      IF UNPSOA.OCAmount < 0 AND 
         UNPSOA.ReferCode <> "#ACC" THEN 
         RUN FlipRecord.
      ELSE */
         RUN ManualEntry.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_Proceed OR
      UNPSOA.ReferCode = "STP#" THEN RETURN.
   IF NOT LL_Manual THEN DO:
      RUN FlipRecord.
      RETURN.
   END.
   ELSE DO:
      IF UNPSOA.OCAmount < 0 AND 
         UNPSOA.ReferCode <> "#ACC" THEN DO:
         RUN FlipRecord.
      END.
      ELSE DO:
         RUN ManualEntry.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ROW-DISPLAY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  DO WITH FRAME main-frame :
     IF LOOKUP (UNPSOA.CollectorCode,"VIE,/21,/LA") > 0 AND LOOKUP (UNPSOA.ReferCode,"POL#,REF#") > 0 THEN
        ASSIGN UNPSOA.FullRefer:BGCOLOR IN BROWSE Main-Brw = 10 
               UNPSOA.DueDate:BGCOLOR IN BROWSE Main-Brw   = 10 .
     ELSE
        ASSIGN UNPSOA.FullRefer:BGCOLOR IN BROWSE Main-Brw = ? 
               UNPSOA.DueDate:BGCOLOR IN BROWSE Main-Brw   = ? .               
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Clients
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Clients MAIN-WIN
ON DELETE-CHARACTER OF SEL-Clients IN FRAME MAIN-FRAME
DO:
   IF B_DelPIN:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DelPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Clients MAIN-WIN
ON INSERT-MODE OF SEL-Clients IN FRAME MAIN-FRAME
DO:
   IF PI_PIN = LI_ClaimNoPIN THEN RETURN NO-APPLY.
   APPLY "CHOOSE" TO B_AddPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Clients MAIN-WIN
ON VALUE-CHANGED OF SEL-Clients IN FRAME MAIN-FRAME
DO:
   ASSIGN SEL-Clients
          LI_Work = SEL-Clients:LOOKUP(SEL-Clients:SCREEN-VALUE)
          LI_PIN  = INTEGER(ENTRY(LI_Work, LC_PINList))
          B_DelPIN:SENSITIVE = (LC_PayerCode <> "") OR
                               (LC_PayerCode = "" AND (LI_Work > 1)).
   DISPLAY LI_PIN
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UNPSOA.TrnLibelle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPSOA.TrnLibelle MAIN-WIN
ON LEAVE OF UNPSOA.TrnLibelle IN FRAME MAIN-FRAME /* Libelle */
DO:
   IF UNPSOA.TrnLibelle:SCREEN-VALUE <> UNPSOA.TrnLibelle THEN DO:
      FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE UNPSOA THEN DO:
         ASSIGN UNPSOA.TrnLibelle.
         FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC NO-LOCK NO-ERROR.
      END.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AllocateAmount MAIN-WIN 
PROCEDURE AllocateAmount :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LD_Remaining    AS DEC NO-UNDO.
DO TRANSACTION
   ON ERROR   UNDO, RETURN "ERROR"
   ON STOP    UNDO, RETURN "ERROR"
   ON QUIT    UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   ASSIGN LD_Remaining = LD_Settlement.
   FOR EACH UNPSOA WHERE UNPSOA.DueDate < dDueDate USE-INDEX UNPSOADUE:
       IF UNPSOA.OCBalance <= 0 THEN NEXT.
       IF LD_Remaining >= UNPSOA.OCBalance THEN
          ASSIGN UNPSOA.OCPaid    = UNPSOA.OCBalance
                 UNPSOA.PayIt     = yes
                 LD_Remaining     = LD_Remaining - UNPSOA.OCBalance
                 UNPSOA.OCBalance = 0.
       ELSE DO:
          ASSIGN UNPSOA.OCPaid    = LD_Remaining
                 UNPSOA.OCBalance = UNPSOA.OCBalance - LD_Remaining
                 UNPSOA.PayIt     = yes
                 LD_Remaining     = 0.
       END.
       ASSIGN LL_Work = MAIN-BRW:REFRESH().
       IF LD_Remaining = 0 THEN LEAVE.
   END.
   IF LD_Remaining <> 0 AND 
      MAIN-BRW:NUM-ITERATIONS > 0 THEN DO:
      MESSAGE "Remaining: " 
              trim(string(LD_Remaining,">>>,>>>,>>>,>>9.99<")) LC_OPCYDes.
      UNDO, RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckDecimal MAIN-WIN 
PROCEDURE CheckDecimal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-Currency FOR Currency.
DEF VAR Li_NbrDec AS INT NO-UNDO.

DO WITH FRAME Main-Frame:
    ASSIGN LD_EntrySettlement.
    IF NUM-ENTRIES(STRING(LD_EntrySettlement),".") <> 2 THEN RETURN "".

    ASSIGN Li_NbrDec    = LENGTH(ENTRY(2,STRING(LD_EntrySettlement),".")) .
    FIND B-Currency WHERE B-Currency.Cur_Code = LC_OPCurCode NO-LOCK NO-ERROR.
    IF NOT AVAIL B-Currency THEN RETURN "NO-CURRENCY".
    IF Li_NbrDec > B-Currency.Nbr_Dec THEN DO:
        MESSAGE "Number of decimals cannot be greater than " B-Currency.Nbr_Dec " !"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckDifXchg MAIN-WIN 
PROCEDURE CheckDifXchg :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PD_Amount   AS DEC  NO-UNDO.
DEF INPUT PARAMETER PC_Cur      AS CHAR NO-UNDO.
DEF INPUT PARAMETER PL_Error    AS LOG  NO-UNDO.
DEF VAR   LD_MaxDif             AS DEC  NO-UNDO.
DEF VAR   iCur                  AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN iCur = INTEGER(PC_Cur).
   IF PC_Cur = "01" THEN 
      LD_MaxDif= LD_LCMaxDiff.
   ELSE DO:
      LD_MaxDif= ROUND(LD_LCMaxDiff / LD_CYRates[iCur],0).
   END.
   IF ABSOLUTE(PD_Amount) > LD_MaxDif THEN DO:
      IF PL_Error THEN DO:
         MESSAGE "Maximum Allowed Difference:" LC_CYCodes[iCur] LD_MaxDif SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      LD_UserDiff = 0.
   END.
   ELSE 
      LL_UserRates = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPayments MAIN-WIN 
PROCEDURE CheckPayments :
/*------------------------------------------------------------------------------
  Purpose: Check that Premiums are Settled in Order of Issue Date.
------------------------------------------------------------------------------*/
DEF VAR LL_Error    AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   /* Check Premiums Related to OPC# where the OPF# must be Paid with the
      First Related Premium */
   FOR EACH T-LINKED:
       DELETE T-LINKED.
   END.
   
   FOR EACH UNPSOA WHERE UNPSOA.OCPaid <> 0
                     AND (UNPSOA.ReferCode = "POL#" OR
                          UNPSOA.ReferCode = "REF#") 
                     AND UNPSOA.LinkReferCode = "OPF#" NO-LOCK:
       FIND T-LINKED WHERE T-LINKED.ReferCode = "OPF#"
                       AND T-LINKED.SerialNo  = UNPSOA.LinkSerialNo NO-ERROR.
       IF NOT AVAILABLE T-LINKED THEN DO:
          CREATE T-LINKED.
          ASSIGN T-LINKED.ReferCode = UNPSOA.LinkReferCode
                 T-LINKED.SerialNo  = UNPSOA.LinkSerialNo
                 T-LINKED.Details   = "".
       END.
       ASSIGN T-LINKED.Details = T-LINKED.Details + 
                                 (IF T-LINKED.Details <> "" THEN chr(10) ELSE "") +
                                 TRIM(UNPSOA.Product) + "/" + TRIM(STRING(UNPSOA.Policy_No)) +
                                 " Ref# " + UNPSOA.ReferCode + "/" + TRIM(UNPSOA.ReferCode)  +
                                 " Due on: " + STRING(UNPSOA.DueDate,"99/99/9999") +
                                 " Payment: " + TRIM(STRING(UNPSOA.OCPaid,"->>>,>>>,>>>,>>9.99<")).
   END.

   ASSIGN LL_Error = no.
   FOR EACH T-LINKED NO-LOCK:
       FIND UNPSOA WHERE UNPSOA.ReferCode = T-LINKED.ReferCode
                     AND UNPSOA.SerialNo  = T-LINKED.SerialNo NO-LOCK NO-ERROR.
       IF AVAILABLE UNPSOA THEN DO:
          IF UNPSOA.OCAmount <> UNPSOA.OCPaid THEN DO:
             MESSAGE "O/P Fees Ref:" T-LINKED.ReferCode T-LINKED.SerialNo SKIP(1)
                     "Linked to:" SKIP(1)
                     T-LINKED.Details SKIP(1)
                     "MUST BE TOTALLY SETTLED FIRST!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             LL_Error = yes.
          END.
       END.
       ELSE DO:
          FIND UNPAID WHERE UNPAID.ReferCode = T-LINKED.ReferCode
                        AND UNPAID.SerialNo  = T-LINKED.SerialNo NO-LOCK NO-ERROR.
          IF NOT AVAILABLE UNPAID THEN DO:
             MESSAGE "Could Not Find O/P Fees Record:" T-LINKED.ReferCode T-LINKED.SerialNo SKIP(1)
                     "Linked to:" SKIP(1)
                     T-LINKED.Details SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             LL_Error = yes.
          END.
          IF UNPAID.Prm_Status <> "P" THEN DO:
             MESSAGE "O/P Fees Ref:" T-LINKED.ReferCode T-LINKED.SerialNo SKIP(1)
                     "Linked to:" SKIP(1)
                     T-LINKED.Details SKIP(1)
                     "MUST BE SETTLED FIRST!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             LL_Error = yes.
          END.
       END.
   END.
   IF LL_Error THEN RETURN "ERROR".

   IF GC_CoDir <> "SNA" THEN RETURN "".

   /* Viviane: Request# 3808 */
   FOR EACH UNPSOA WHERE UNPSOA.OCPaid <> 0 
                  AND (UNPSOA.ReferCode = "POL#" OR
                       UNPSOA.ReferCode = "REF#") NO-LOCK: 
       IF UNPSOA.CollectorCode BEGINS "_" THEN DO:
          MESSAGE "   At least one of the settled records " SKIP(1)
                  "has a collector that needs to be changed." SKIP(1)
                  "  Transaction could not be completed!!!"  
           VIEW-AS ALERT-BOX INFORMATION.
          RETURN "ELECCOLL".
       END. /* End Request#: 3808 */
       IF LOOKUP (UNPSOA.CollectorCode,"VIE,/21,/LA") > 0 THEN DO: /*req#8283*/
           MESSAGE "   At least one of the settled records " SKIP(1)
                    "has a collector that needs to be changed." SKIP(1)
                    "  Transaction could not be completed!!! "
                VIEW-AS ALERT-BOX INFORMATION.
            RETURN "ERROR".
       END.
   END.
   
   FOR EACH UNPSOA WHERE UNPSOA.OCPaid <> 0
                     AND (UNPSOA.ReferCode = "POL#" OR
                          UNPSOA.ReferCode = "REF#") NO-LOCK:
       RUN acc\ChkPaym.p (UNPSOA.Product,  UNPSOA.Policy_No, 
                          UNPSOA.SerialNo, UNPSOA.FullRefer).
       IF RETURN-VALUE <> "" THEN DO:
          IF RETURN-VALUE = "OVERRIDE" THEN LEAVE.
          RETURN "ERROR".
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckSettlement MAIN-WIN 
PROCEDURE CheckSettlement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF UNPSOA.ReferCode <> "OPF#" THEN RETURN "".
   ASSIGN LD_EntrySettlement.
   IF LD_EntrySettlement <> 0 AND
      LD_EntrySettlement <> UNPSOA.OCAmount THEN DO:
      MESSAGE "O/P Fees Amount Cannot be Partially Settled!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeOCBalance MAIN-WIN 
PROCEDURE ComputeOCBalance :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Cur             = INTEGER(UNPSOA.Cur_Code)
          UNPSOA.OSAmountFC  = (UNPSOA.TotalFC - UNPSOA.PaidFC) - 
                               (UNPSOA.Discount)
          UNPSOA.OSAmountLC  = (UNPSOA.TotalLC - UNPSOA.PaidLC) - 
                               (UNPSOA.DiscountLC)
          UNPSOA.OCAmount    = ROUND(UNPSOA.OSAmountFC * LD_CYRates[LI_Cur]
                                            / LD_OPCYRate, LI_RoundTo[LI_Cur])
          UNPSOA.OCBalance   = UNPSOA.OCAmount - (UNPSOA.OCPaid + 
                                                  UNPSOA.AddDiscount).
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeOSAmt MAIN-WIN 
PROCEDURE ComputeOSAmt :
/* -----------------------------------------------------------
  Purpose: Compute Outstanding Amounts in Operation C/Y
-------------------------------------------------------------*/
DEF INPUT PARAMETER PL_All AS LOG NO-UNDO.

DEF VAR LI_NbrSettled      AS INT NO-UNDO.
DEF VAR LI_NbrEntries      AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\GetCYDes.p (LC_OPCurCode, no, OUTPUT LC_Work).
   ASSIGN LC_OPCYDes               = ENTRY(2,LC_Work)
          LI_OPRound               = INTEGER(ENTRY(3,LC_Work))
          LC_OPCYDes-2             = LC_OPCYDes
          LC_OPCYDes-3             = LC_OPCYDes
          LD_TotDueFrom            = 0
          LD_TotDueTo              = 0
          LD_Balance               = 0
          LI_NbrEntries            = 0
          LI_NbrSettled            = 0
          LC_Mode:SENSITIVE        = no.
   RUN lib\GetCYRat.p (TODAY, LC_OPCurCode, OUTPUT LD_OPCYRate).
   ASSIGN LD_OCMaxDisc    = ROUND(LD_LCMaxDisc    / LD_OPCYRate, LI_OPRound)
          LD_CkCashDiffOC = ROUND(LD_CkCashDiffLC / LD_OPCYRate, LI_OPRound).

   FOR EACH UNPSOA:
       ASSIGN LI_NbrEntries = LI_NbrEntries + 1.
       /* IF UNPSOA.ReferCode = "STP#" THEN
          MESSAGE UNPSOA.PayIt SKIP
                  "Paid:" UNPSOA.OCPaid skip
                  "Balance:" UNPSOA.OCBalance SKIP
                  "Amt/OC:" UNPSOA.OCAmount SKIP
                  "Amt/FC:" UNPSOA.OSAmountFC SKIP
                  "Amt/LC:" UNPSOA.OSAmountLC SKIP. */

       IF NOT PL_All AND 
          NOT UNPSOA.PayIt  THEN
          ASSIGN UNPSOA.OCPaid      = 0
                 UNPSOA.OCBalance   = UNPSOA.OCAmount
                 UNPSOA.AddDiscount = 0.
       ELSE DO:
          ASSIGN LI_Work          = INTEGER(UNPSOA.Cur_Code)
                 UNPSOA.OCAmount  = ROUND(UNPSOA.OSAmountFC * LD_CYRates[LI_Work]
                                                            / LD_OPCYRate, 
                                          (IF UNPSOA.ReferCode = "STP#" THEN 0 ELSE LI_RoundTo[LI_Work]))
                 UNPSOA.OrgAmtOC  = ROUND(UNPSOA.OrgAmtFC * LD_CYRates[LI_Work]
                                                            / LD_OPCYRate, LI_RoundTo[LI_Work])
                 UNPSOA.InterestOC = ROUND(UNPSOA.InterestFC * LD_CYRates[LI_Work]
                                                               / LD_OPCYRate, LI_RoundTo[LI_Work])
                 UNPSOA.OPCostOC = ROUND(UNPSOA.OPCostFC * LD_CYRates[LI_Work]
                                                               / LD_OPCYRate, LI_RoundTo[LI_Work])
                 UNPSOA.StampsOC = ROUND(UNPSOA.StampsFC * LD_CYRates[LI_Work]
                                                               / LD_OPCYRate, LI_RoundTo[LI_Work]).
          IF NOT LL_Manual OR
             UNPSOA.ReferCode = "STP#" THEN
             ASSIGN UNPSOA.OCBalance = UNPSOA.OCAmount
                    UNPSOA.OCPaid    = (IF NOT UNPSOA.PayIt THEN 0 ELSE UNPSOA.OCAmount).
          ASSIGN UNPSOA.OCBalance = UNPSOA.OCAmount - (UNPSOA.OCPaid +
                                                       UNPSOA.AddDiscount) +
                                    LD_UserDiff.
       END.
       IF UNPSOA.OCAmount < 0 THEN
          ASSIGN LD_TotDueTo = LD_TotDueTo   - UNPSOA.OCAmount.
       ELSE
          ASSIGN LD_TotDueFrom = LD_TotDueFrom + UNPSOA.OCAmount.
       ASSIGN LD_Balance       = LD_Balance    + UNPSOA.OCPaid
              LI_NbrSettled    = LI_NbrSettled + (IF UNPSOA.PayIt THEN 1 ELSE 0).
   END.
   IF LD_Balance < 0 THEN
      ASSIGN LL_Paying:VISIBLE       = yes
             LL_Collecting:VISIBLE   = no
             LD_Balance:BGCOLOR      = 12
             LD_Balance              = - LD_Balance
             Bn_Proceed:LABEL        = "Press here to   Pay"
             BN_Proceed:PRIVATE-DATA = "PAY"
             LC_OPCYDes-3:FGCOLOR    = 4
             LD_Settlement:FGCOLOR   = 4.
   ELSE
      ASSIGN LL_Paying:VISIBLE       = no
             LL_Collecting:VISIBLE   = yes
             LD_Balance:BGCOLOR      = 1
             Bn_Proceed:LABEL        = "Press here to   Collect"
             BN_Proceed:PRIVATE-DATA = "COLLECT"
             LC_OPCYDes-3:FGCOLOR    = 1
             LD_Settlement:FGCOLOR   = 1.

   ASSIGN LD_Settlement = LD_Balance
          LC_Settle = (IF LI_NbrEntries = LI_NbrSettled THEN "1" ELSE "2").   
   DISPLAY LC_OPCYDes-3
           LC_Settle
           LD_TotDueFrom
           LD_TotDueTo
           LD_Balance
           LL_Collecting  WHEN LL_Collecting:VISIBLE
           LL_Paying      WHEN LL_Paying:VISIBLE
           LD_Settlement.
   IF LD_Balance = 0 AND 
      LI_NbrSettled = 0 THEN
      HIDE Bn_Proceed LC_Mode.
   ELSE
      DISPLAY Bn_Proceed LC_Mode.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDetail MAIN-WIN 
PROCEDURE CreateDocDetail :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF INPUT PARAMETER    XL_Third_Party    AS LOG    NO-UNDO.
DEF INPUT PARAMETER    XI_PIN            AS INT    NO-UNDO.
DEF INPUT PARAMETER    XI_PIN_Seq        AS INT    NO-UNDO.
DEF INPUT PARAMETER    XC_GL_No          AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XC_Libelle        AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XC_Cur_Code       AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XFC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XLC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XOC_Amount        AS DEC    NO-UNDO.

DEF VAR LD_CCAmount    AS DEC     NO-UNDO.

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":

   /* Compute Control C/Y Amount */
   IF LC_CCurCode = LC_OPCurCode THEN
      ASSIGN LD_CCAmount = (IF XFC_Amount < 0 THEN - XOC_Amount ELSE XOC_Amount).
   ELSE
      IF LC_CCurCode = XC_Cur_Code THEN 
         ASSIGN LD_CCAmount = XFC_Amount.
      ELSE
         ASSIGN LD_CCAmount = ROUND(XLC_Amount / LD_CYRates[LI_CCur],
                                    LI_RoundTo[LI_Ccur]).

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GC_Fiscal
          GLDOCDET.Station_No  = INTEGER(GC_Station)
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Doc_Date    = TODAY
          GLDOCDET.Third_Party = XL_Third_Party
          GLDOCDET.PIN         = XI_PIN
          GLDOCDET.PIN_Seq     = XI_PIN_Seq
          GLDOCDET.GL_No       = XC_GL_No
          GLDOCDET.Cur_Code    = XC_Cur_Code
          GLDOCDET.Doc_Libelle = XC_Libelle
          GLDOCDET.Org_Cur     = LC_OPCurCode
          GLDOCDET.OC_Amount   = XOC_Amount
          GLDOCDET.FC_Amount   = XFC_Amount
          GLDOCDET.LC_Amount   = XLC_Amount
          GLDOCDET.CC_Amount   = LD_CCAmount
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".
   IF XLC_Amount < 0 THEN
      ASSIGN LD_TotDBLC = LD_TotDBLC - XLC_Amount.
   ELSE
      ASSIGN LD_TotCRLC = LD_TotCRLC + XLC_Amount.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateUNPSOA MAIN-WIN 
PROCEDURE CreateUNPSOA :
/* -----------------------------------------------------------
   Purpose: Create PIN's UNPAID Records on TEMP-TABLE UNPSOA.
            Calles from all Programs w/ Settlement Capacity.
-------------------------------------------------------------*/
DEF INPUT PARAMETER PP_PIN  AS INT     NO-UNDO.

DEF VAR LD_Rate          AS DEC        NO-UNDO.
DEF VAR LC_Work          AS CHAR       NO-UNDO.
DEF VAR LC_Code          AS CHAR       NO-UNDO.
DEF VAR LC_Table         AS CHAR       NO-UNDO.
DEF VAR i                AS INT        NO-UNDO.
DEF VAR LC_Refer         AS CHAR       NO-UNDO.
DEF VAR LC_ReferExt      AS CHAR       NO-UNDO.
DEF VAR LL_Discount      AS LOG        NO-UNDO.
DEF VAR LD_Discount      AS DEC        NO-UNDO.
DEF VAR LD_AddDiscount   AS DEC        NO-UNDO.
DEF VAR LD_PremCYRate    AS DEC        NO-UNDO.
DEF VAR LD_DiscountLC    AS DEC        NO-UNDO.
DEF VAR LD_AddDiscountLC AS DEC        NO-UNDO.
DEF VAR LD_AccBalFC      AS DEC        NO-UNDO.
DEF VAR LD_AccBalLC      AS DEC        NO-UNDO.
DEF VAR LL_FlagAsPaid    AS LOG        NO-UNDO.
DEF VAR LC_AgtName       AS CHAR       NO-UNDO.
DEF VAR LI_UnpSerial     AS INT        NO-UNDO.
DEF VAR iSubSerialNo     AS INT        NO-UNDO.

ASSIGN LL_FlagAsPaid = NOT LL_Manual AND LC_Settle = "1"
       LL_EnableStamps = no.

DO TRANSACTION
   ON ERROR   UNDO, RETURN "ERROR"
   ON STOP    UNDO, RETURN "ERROR"
   ON QUIT    UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   ASSIGN LC_ReferExt = (IF LI_NbrPINS = 1 THEN "" 
                            ELSE " (P:" + Trim(String(PP_PIN,">>>>>>>9")) + ")").
   IF STATIONS.AccountSettle THEN DO:
      FOR EACH ACCOUNTS WHERE ACCOUNTS.PIN = PP_PIN NO-LOCK:
          IF ACCOUNTS.GL_NO BEGINS LC_BankStart THEN NEXT.
          FIND TPACCTF  WHERE TPACCTF.Fiscal_Year = GC_Fiscal 
                          AND TPACCTF.PIN         = ACCOUNTS.PIN
                          AND TPACCTF.PIN_Seq     = ACCOUNTS.PIN_Seq 
                           NO-LOCK NO-ERROR.
          IF NOT AVAILABLE TPACCTF THEN NEXT. /* UNDO, RETURN "TPACCTF-ERROR". */
          ASSIGN LI_Cur = INTEGER(ACCOUNTS.Cur_Code).
          IF LC_CYCodes[LI_Cur] = "" THEN DO:
             RUN lib\GetCYDes.p (ACCOUNTS.Cur_Code, no, OUTPUT LC_WORK).
             ASSIGN LC_CYCodes[LI_Cur] = ENTRY(2,LC_Work)
                    LI_RoundTo[LI_Cur] = INTEGER(ENTRY(3,LC_Work)).
             RUN lib\GetCYRat.p (TODAY, ACCOUNTS.Cur_Code, OUTPUT LD_Rate).
             LD_CYRates[LI_Cur] = LD_Rate.
          END.
          ASSIGN LD_AccBalFC = TPACCTF.FC_Credit[14] - TPACCTF.FC_Debit[14]
                 LD_AccBalLC = TPACCTF.LC_Credit[14] - TPACCTF.LC_Debit[14].
          IF LD_AccBalFC <> 0 THEN DO:
             CREATE UNPSOA.
             ASSIGN UNPSOA.ReferCode         = "#ACC"
                    UNPSOA.SerialNo          = (ACCOUNTS.PIN * 100) + ACCOUNTS.PIN_Seq
                    UNPSOA.ReferNo           = ACCOUNTS.PIN_Seq
                    UNPSOA.Prm_Status        = "U"
                    UNPSOA.PIN               = ACCOUNTS.PIN
                    UNPSOA.PINSeq            = ACCOUNTS.PIN_Seq
                    UNPSOA.Product           = ""
                    UNPSOA.Policy_No         = 0
                    UNPSOA.Agt_Code          = ""
                    UNPSOA.CollectorCode     = ""
                    UNPSOA.Col_Code          = ""
                    UNPSOA.DueDate           = TODAY
                    UNPSOA.Cur_Code          = ACCOUNTS.Cur_Code
                    UNPSOA.TotalFC           = - LD_AccBalFC
                    UNPSOA.TotalLC           = - LD_AccBalLC
                    UNPSOA.PaidFC            = 0
                    UNPSOA.PaidLC            = 0
                    UNPSOA.UnclearedFC       = 0
                    UNPSOA.UnclearedLC       = 0
                    UNPSOA.DiffXchng         = 0
                    UNPSOA.ApplyDisc     = no
                    UNPSOA.AddDiscount   = 0
                    UNPSOA.AddDiscountLC = 0
                    UNPSOA.Discount      = 0
                    UNPSOA.DiscountLC    = 0
                    UNPSOA.OSAmountFC  = UNPSOA.TotalFC 
                    UNPSOA.OSAmountLC  = UNPSOA.TotalLC
                    UNPSOA.OCAmount    = ROUND(UNPSOA.OSAmountFC * LD_CYRates[LI_Cur]
                                                           / LD_OPCYRate, LI_RoundTo[LI_Cur])
                    UNPSOA.OCBalance   = 0
                    UNPSOA.OCPaid      = UNPSOA.OCAmount
                    UNPSOA.FullRefer   = "A/c " + Trim(String(ACCOUNTS.PIN,">>>>>>>>9")) + "-" +
                                                  String(ACCOUNTS.PIN_Seq, "99") +
                                                  "(GL:" + String(ACCOUNTS.GL_NO, "99.999.99.9") + ")"
                    UNPSOA.TrnLibelle  = "Payment on A/c."
                    UNPSOA.PayIt       = yes
                    UNPSOA.Acc_Dest    = ""
                    UNPSOA.LinkReferCode = "" 
                    UNPSOA.LinkSerialNo = 0.
             IF NOT LL_FlagAsPaid THEN DO:
                ASSIGN UNPSOA.OCBalance = UNPSOA.OCAmount
                       UNPSOA.OCPaid    = 0
                       UNPSOA.PayIt     = no.
             END.
             IF LOOKUP (UNPSOA.CollectorCode,"VIE,/21,/LA") > 0 AND LOOKUP (UNPSOA.ReferCode,"POL#,REF#") > 0 THEN
                UNPSOA.PayIt     = no. /*Req#8283*/
          END.
      END.
   END.
   FOR EACH UNPAID WHERE UNPAID.PIN        = PP_PIN
                     AND UNPAID.Prm_Status = "U" NO-LOCK:
       
       /* Must not collect lapsed policies*/
       FIND PRODUCT WHERE PRODUCT.PRODUCT = UNPAID.PRODUCT NO-LOCK NO-ERROR.
       IF AVAIL PRODUCT AND PRODUCT.ALPRODUCT THEN DO:
           FIND FIRST POLCOM WHERE POLCOM.REC_TYPE  = "1"
                               AND POLCOM.PRODUCT   = UNPAID.PRODUCT
                               AND POLCOM.POLICY_NO = UNPAID.POLICY_NO
                               AND POLCOM.STATUS_CODE = "L" NO-LOCK NO-ERROR.
           IF AVAIL POLCOM THEN NEXT.
       END.
       
       /* Disregard Listed Collector? */
       IF INDEX(LC_ColNoPay, UNPAID.CollectorCode) > 0 THEN NEXT. 
       ASSIGN i = LOOKUP(UNPAID.ReferCode, LC_URefCodes)
              LD_Discount = 0
              LD_DiscountLC = 0
              LD_AddDiscount = 0
              LL_Discount = no.
       /* MESSAGE "U-Ref:" UNPAID.ReferCode SKIP 
                  "ARefs:" LC_URefCodes SKIP
                  "Entry:" i SKIP
                  "Types:" LC_URefTypes SKIP
                  "Code:" ENTRY(i, LC_URefTypes).   */
       IF i = 0 THEN 
          ASSIGN LC_Refer = "** ERROR **".
       ELSE DO:
          ASSIGN LC_Code  = ENTRY(i, LC_URefTypes)
                 LC_Table = ENTRY(i, LC_URefTables) 
                 LC_AccDest = "".

          IF INDEX("SP",LC_Code) > 0 THEN DO:     /* Policy or Arrhes */
             IF LC_Code = "S" THEN DO:
                ASSIGN LC_Refer = UNPAID.Product + "/" + 
                                  TRIM(STRING(UNPAID.Policy_No,">>>>>>>9"))
                       iSubSerialNo = (IF UNPAID.ReferCode = "RSP#"
                                          THEN UNPAID.LinkSerialNo
                                          ELSE UNPAID.SerialNo).
                FIND SUBFYL WHERE SUBFYL.Sub_SerNo = iSubSerialNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE SUBFYL THEN UNDO, RETURN "SUBFYL-ERROR".
                RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PremCYRate).
                FIND PRODUCT WHERE PRODUCT.Product = SUBFYL.Product NO-LOCK NO-ERROR.
                IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "PRODUCT-ERROR".
                ASSIGN LD_Discount      = UNPAID.Discount
                       LD_DiscountLC    = ROUND(LD_Discount * LD_PremCYRate, LI_RoundTo[INTEGER(SUBFYL.Cur_Code)])
                       LD_AddDiscount   = 0
                       LD_AddDiscountLC = 0
                       LC_AccDest       = PRODUCT.Br_Code + SUBFYL.Acc_Dest.
                IF UNPAID.ReferCode <> "POL#" AND
                   UNPAID.ReferCode <> "REF#" THEN DO:
                   ASSIGN LC_Refer = LC_Refer + "-" + 
                                     UNPAID.ReferCode + TRIM(STRING(UNPAID.SerialNo,">>>>>>>>9"))
                          LL_Discount = no.
                   IF UNPAID.ReferCode = "RSP#" THEN
                      LC_Refer = LC_Refer + 
                                 (IF SUBFYL.Endors_No = 0 THEN ""
                                     ELSE ("-End#" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>9")))).
                END.
                ELSE DO:
                   ASSIGN LC_Refer = LC_Refer + 
                                     (IF SUBFYL.Endors_No = 0 THEN ""
                                         ELSE ("-End#" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>9"))))
                          LL_Discount = yes.
                END.
                ASSIGN LC_Refer = LC_Refer + LC_ReferExt.
             END.
             ELSE DO:
                IF LC_Table = "CLAIMDET" THEN DO:
                   FIND PRODUCT WHERE PRODUCT.Product = UNPAID.Product NO-LOCK NO-ERROR.
                   IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "PRODUCT-ERROR".
                   ASSIGN LC_AccDest = PRODUCT.Br_Code + PRODUCT.Acc_Dest
                          LC_Refer   = UNPAID.Product + "/" + trim(string(UNPAID.Policy_No,">>>>>>>9")) +
                                       "-" + UNPAID.ReferCode + trim(string(UNPAID.SerialNo,">>>>>>>>9")).
                   FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = UNPAID.SerialNo NO-LOCK NO-ERROR.
                   IF NOT AVAILABLE CLAIMDET THEN DO:
                      ASSIGN LC_Refer = LC_Refer + "-(Unknown)".
                   END.
                   ELSE DO:
                      ASSIGN LL_EnableStamps = LL_EnableStamps OR (CLAIMDET.RecType = "4" OR CLAIMDET.RecType = "2").
                      IF UNPAID.PIN = LI_ClaimNoPIN OR
                         UNPAID.PIN = LI_FeesNoPIN  OR
                         UNPAID.PIN = LI_RecoveryNoPIN THEN
                         LC_Work = CLAIMDET.ClaimantName + " - ".
                      ELSE
                         LC_Work = "".
                      FIND CLAIMS WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo NO-LOCK NO-ERROR.
                      IF NOT AVAILABLE CLAIMS THEN
                         ASSIGN LC_Refer = LC_Work + LC_Refer.
                      ELSE
                         ASSIGN LC_Refer = LC_Work + LC_Refer + " Claim:" +
                                STRING(CLAIMS.Sub_Journal,"XX/") + 
                                STRING(CLAIMS.ClaimYear,"9999") + "/" +
                                TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")).
                      
                   END.
                END.
                ELSE DO:
                   /* message UNPAID.SERIAL. */
                   LI_UnpSerial = (IF UNPAID.Serial > 900000000 THEN 0 ELSE UNPAID.Serial).
                   LI_UnpSerial = (IF LOOKUP(UNPAID.ReferCode,"SRV#,LOP#,APS#,RAP#,LNR#") > 0 THEN UNPAID.ReferNo ELSE LI_UNPSERIAL).

                   FIND POLCOM WHERE POLCOM.Pol_SerNo = LI_UnpSerial NO-LOCK NO-ERROR.
                   /* IF NOT AVAILABLE POLCOM THEN UNDO, RETURN "POLCOM-ERROR". */
                   IF NOT AVAILABLE POLCOM THEN DO:
                      ASSIGN LC_AccDest = "".
                      FIND FIRST ARRHES WHERE ARRHES.Pol_SerNo = UNPAID.Serial /*
                                          AND ARRHES.Status_Code = "U" */ NO-LOCK NO-ERROR.
                      IF AVAILABLE ARRHES THEN
                         LC_Refer = UNPAID.Product + "/Prop/" + 
                                              trim(string(ARRHES.Proposal,">>>>>>>>>9")).
                      ELSE
                         LC_Refer = UNPAID.Product + "/Prop/" + 
                                    trim(string(UNPAID.Policy_No,">>>>>>>>9")).
                   END.
                   ELSE DO:
                      ASSIGN LC_AccDest = "".
                      IF POLCOM.Rec_Type = "0" THEN     /* Proposal */
                         ASSIGN LC_Refer = (IF UNPAID.Product <> ""
                                               THEN (UNPAID.Product + "/Prop/" + 
                                                     trim(string(POLCOM.Proposal,">>>>>>>>>9")))
                                               ELSE "D/Payment").
                      ELSE
                         ASSIGN LC_Refer = UNPAID.Product + "/" + 
                                           trim(string(POLCOM.Policy_No,">>>>>>>>9")) +
                                           (IF POLCOM.Endors_No = 0 
                                               THEN ""
                                               ELSE ("-" + 
                                                     trim(string(POLCOM.Endors_No,">>>>>>>9")))).
                   END.
                   ASSIGN LC_Refer = LC_Refer + LC_ReferExt.
                   IF UNPAID.ReferCode = "PAR#" THEN DO:
                      FIND FIRST ARRHES WHERE ARRHES.Pol_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
                      IF AVAILABLE ARRHES AND
                         NUM-ENTRIES(ARRHES.FromName,"|") > 1 THEN 
                         LC_Refer = LC_Refer + " Note: " + ENTRY(2,ARRHES.FromName,"|").
                      LC_AccDest = Unpaid.Cur_code. /*added by e.bitar on 26/01/2005 for accounting purposes */ 
                   END.
                END.
             END.
          END.
          ELSE DO:
             ASSIGN LC_Refer = UNPAID.ReferCode + trim(string(UNPAID.SerialNo,">>>>>>>>9")) +
                               LC_ReferExt.
             CASE LC_Code:
                  WHEN "A" THEN DO:        /* Adv/Commission */
                  END.
                  WHEN "C" THEN DO:        /* Com. Bordereau */
                       IF UNPAID.Col_Code <> "" THEN DO:
                          RUN lib\GetAName.p (SUBSTR(UNPAID.Col_Code,2), no, OUTPUT LC_AgtName).
                          ASSIGN LC_Refer = LC_Refer + UNPAID.Col_Code + "-" + LC_AgtName.
                       END.
                   END.
                  WHEN "M" THEN DO:        /* Miscellaneous */
                       ASSIGN LC_AccDest = "*I*" + UNPAID.Cur_Code.
                       FIND INVOICES WHERE INVOICES.ReferCode = SUBSTR(UNPAID.Col_Code,2)
                                       AND INVOICES.SerialNo  = UNPAID.SerialNo NO-LOCK NO-ERROR.
                       IF NOT AVAILABLE INVOICES THEN
                          ASSIGN LC_Refer = UNPAID.Col_Code + TRIM(STRING(UNPAID.SerialNo,">>>>>>>>9")) +
                                            " " + LC_ReferExt.
                       ELSE
                          ASSIGN LC_Refer = INVOICES.Reference +
                                            " " + LC_ReferExt.
                   END.
             END CASE.
          END.
       END.

       ASSIGN LI_Cur = INTEGER(UNPAID.Cur_Code).
       IF LC_CYCodes[LI_Cur] = "" THEN DO:
          RUN lib\GetCYDes.p (UNPAID.Cur_Code, no, OUTPUT LC_WORK).
          ASSIGN LC_CYCodes[LI_Cur] = ENTRY(2,LC_Work)
                 LI_RoundTo[LI_Cur] = INTEGER(ENTRY(3,LC_Work)).
          RUN lib\GetCYRat.p (TODAY, UNPAID.Cur_Code, OUTPUT LD_Rate).
          LD_CYRates[LI_Cur] = LD_Rate.
       END.

       CREATE UNPSOA.
       ASSIGN UNPSOA.ReferCode         = UNPAID.ReferCode 
              UNPSOA.SerialNo          = UNPAID.SerialNo 
              UNPSOA.ReferNo           = UNPAID.ReferNo 
              UNPSOA.Prm_Status        = UNPAID.Prm_Status 
              UNPSOA.PIN               = UNPAID.PIN 
              UNPSOA.PINSeq            = UNPAID.PINSeq 
              UNPSOA.Product           = UNPAID.Product 
              UNPSOA.Policy_No         = UNPAID.Policy_No 
              UNPSOA.Agt_Code          = UNPAID.Agt_Code 
              UNPSOA.CollectorCode     = UNPAID.CollectorCode 
              UNPSOA.Col_Code          = UNPAID.Col_Code 
              UNPSOA.DueDate           = UNPAID.DueDate 
              UNPSOA.Cur_Code          = UNPAID.Cur_Code 
              UNPSOA.TotalFC           = UNPAID.TotalFC 
              UNPSOA.TotalLC           = UNPAID.TotalLC 
              UNPSOA.PaidFC            = UNPAID.PaidFC 
              UNPSOA.PaidLC            = UNPAID.PaidLC 
              UNPSOA.UnclearedFC       = UNPAID.UnclearedFC 
              UNPSOA.UnclearedLC       = UNPAID.UnclearedLC
              UNPSOA.DiffXchng         = UNPAID.DiffXchng 
              UNPSOA.ApplyDisc     = LL_Discount
              UNPSOA.AddDiscount   = 0
              UNPSOA.AddDiscountLC = 0
              UNPSOA.Discount      = LD_Discount
              UNPSOA.DiscountLC    = LD_DiscountLC
              UNPSOA.OSAmountFC  = (UNPAID.TotalFC - UNPAID.PaidFC) - 
                                   (LD_Discount    + LD_AddDiscount)
              UNPSOA.OSAmountLC  = (UNPAID.TotalLC - UNPAID.PaidLC) - 
                                   (LD_DiscountLC  + LD_AddDiscountLC)
              UNPSOA.OCAmount    = ROUND(UNPSOA.OSAmountFC * LD_CYRates[LI_Cur]
                                                           / LD_OPCYRate, LI_RoundTo[LI_Cur])
              UNPSOA.OCBalance   = 0
              UNPSOA.OCPaid      = UNPSOA.OCAmount
              UNPSOA.FullRefer   = LC_Refer
              UNPSOA.TrnLibelle  = ""
              UNPSOA.PayIt       = yes
              UNPSOA.Acc_Dest    = LC_AccDest
              UNPSOA.LinkReferCode = UNPAID.LinkReferCode 
              UNPSOA.LinkSerialNo = UNPAID.LinkSerialNo.
       IF UNPSOA.ReferCode BEGINS "RS" THEN DO:
          FIND UNPDET WHERE UNPDET.ReferCode = UNPAID.LinkReferCode
                        AND UNPDET.SerialNo  = UNPAID.LinkSerialNo
                        AND UNPDET.DetReferCode = UNPAID.ReferCode
                        AND UNPDET.DetSerialNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
          IF NOT AVAILABLE UNPDET THEN DO:
             MESSAGE "Could Not Find UNPAID Detail:" UNPAID.ReferCode + "/" + TRIM(STRING(UNPAID.SerialNo)) SKIP
                     "of Original UNPAID:" UNPAID.LinkReferCode + "/" + TRIM(STRING(UNPAID.LinkSerialNo)) SKIP(1)
                     "DO NOT CONTINUE!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
          END.
          ELSE DO:
             ASSIGN UNPSOA.InterestFC = UNPDET.InterestFC
                    UNPSOA.InterestLC = UNPDET.InterestLC
                    UNPSOA.OpCostFC   = UNPDET.OpCostFC
                    UNPSOA.OpCostLC   = UNPDET.OpCostLC
                    UNPSOA.StampsFC   = UNPDET.StampsFC
                    UNPSOA.StampsLC   = UNPDET.StampsLC
                    UNPSOA.OrgAmtFC   = UNPDET.OrgAmtFC
                    UNPSOA.OrgAmtLC   = UNPDET.OrgAmtLC.
          END.
       END.
       IF UNPSOA.Agt_Code <> "" AND
          LOOKUP(UNPSOA.ReferCode, "POL#,REF#") > 0 THEN DO:
          FIND AGENTS WHERE AGENTS.Agt_Code = UNPSOA.Agt_Code NO-LOCK NO-ERROR.
          IF AVAILABLE AGENTS AND
             UNPSOA.PIN = AGENTS.PIN THEN DO:
             UNPSOA.DueDate = UNPSOA.DueDate + AGENTS.PaymentDays.
          END.
       END.
       
       IF NOT LL_FlagAsPaid THEN DO:
          ASSIGN UNPSOA.OCBalance = UNPSOA.OCAmount
                 UNPSOA.OCPaid    = 0
                 UNPSOA.PayIt     = no.
       END.
       IF LOOKUP (UNPSOA.CollectorCode,"VIE,/21,/LA") > 0  AND LOOKUP (UNPSOA.ReferCode,"POL#,REF#") > 0 THEN
                UNPSOA.PayIt     = no. /*Req#8283*/
   END.  
   ASSIGN Bn_Stamps:SENSITIVE = LL_EnableStamps OR
          CAN-FIND(FIRST UNPSOA WHERE UNPSOA.ReferCode = "STP#" NO-LOCK).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeduceStamps MAIN-WIN 
PROCEDURE DeduceStamps :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Cur = INTEGER(LC_OPCurCode).
   RUN util\InpDec.w ("Number of Subrogations",
                      "Deduce Stamps on Claim Subrogation(s)",
                      "9",
                      "Enter the Number of Subrogations involved in this Settlement.",
                      INPUT-OUTPUT LI_NbrSubrogat).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".

   IF LL_ParallelRun THEN
      ASSIGN LD_StampsLC = (IF LC_OPCurCode = "02" THEN 4524 ELSE LD_ClmStampsLC) * LI_NbrSubrogat
             LD_StampsFC = LD_StampsLC.
  ELSE
      ASSIGN LD_StampsLC = LD_ClmStampsLC * LI_NbrSubrogat
             LD_StampsFC = LD_StampsLC.
   
   FIND UNPSOA WHERE UNPSOA.ReferCode = "STP#"
                 AND UNPSOA.SerialNo  = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE UNPSOA THEN
      CREATE UNPSOA.
      
   ASSIGN UNPSOA.ReferCode         = "STP#"
          UNPSOA.SerialNo          = 0
          UNPSOA.ReferNo           = 0
          UNPSOA.Prm_Status        = "U"
          UNPSOA.PIN               = PI_PIN
          UNPSOA.PINSeq            = 0
          UNPSOA.Product           = ""
          UNPSOA.Policy_No         = 0
          UNPSOA.Agt_Code          = ""
          UNPSOA.CollectorCode     = ""
          UNPSOA.Col_Code          = ""
          UNPSOA.DueDate           = TODAY
          UNPSOA.Cur_Code          = "01"
          UNPSOA.TotalFC           = LD_StampsFC
          UNPSOA.TotalLC           = LD_StampsLC
          UNPSOA.PaidFC            = 0
          UNPSOA.PaidLC            = 0
          UNPSOA.UnclearedFC       = 0
          UNPSOA.UnclearedLC       = 0
          UNPSOA.DiffXchng         = 0
          UNPSOA.ApplyDisc     = no
          UNPSOA.AddDiscount   = 0
          UNPSOA.AddDiscountLC = 0
          UNPSOA.Discount      = 0
          UNPSOA.DiscountLC    = 0
          UNPSOA.OSAmountFC  = UNPSOA.TotalFC 
          UNPSOA.OSAmountLC  = UNPSOA.TotalLC
          UNPSOA.OCAmount    = ROUND(UNPSOA.OSAmountFC * LD_CYRates[1]
                               / LD_OPCYRate, 0 /*LI_RoundTo[1] */)
          UNPSOA.OCBalance   = 0
          UNPSOA.OCPaid      = UNPSOA.OCAmount
          UNPSOA.FullRefer   = " Stamps for " + STRING(LI_NbrSubrogat, "9") + " Subrogation(s)"
          UNPSOA.PayIt       = yes
          UNPSOA.Acc_Dest    = "".
   RUN ComputeOSAmt (yes).
   RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisableBrowse MAIN-WIN 
PROCEDURE DisableBrowse :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_OTotDueFrom = LD_TotDueFrom
          LD_OTotDueTo   = LD_TotDueTo
          LD_TotDueFrom  = 0
          LD_TotDueTo    = 0.
   FOR EACH {&MAIN-TABLE} WHERE UNPSOA.OCPaid <> 0 NO-LOCK:
       IF UNPSOA.OCAmount < 0 THEN
          ASSIGN LD_TotDueTo   = LD_TotDueTo   - UNPSOA.OCAmount.
       ELSE
          ASSIGN LD_TotDueFrom = LD_TotDueFrom + UNPSOA.OCAmount.
   END.
   OPEN QUERY MAIN-BRW
        FOR EACH {&MAIN-TABLE}
                 WHERE UNPSOA.OCPaid <> 0 OR
                       (UNPSOA.OCPaid = 0 AND
                        UNPSOA.Discount <> 0) NO-LOCK
             USE-INDEX UNPSOADUE.
   DISPLAY LD_TotDueFrom
           LD_TotDueTo
           MAIN-BRW.
   ASSIGN Bn_Proceed:LABEL = "Reset Settlement"
          LL_Proceed       = yes.
   HIDE   B_Done B_Reports LC_Settle LC_SortBy 
          LL_Manual  Status-RECT LC_StatusHdr LC_Status LC_RefType
          Bn_SettleDiscount Bn_Payments B_AddPIN B_DelPIN
          {&LIST-1} LC_Warning UNPSOA.TrnLibelle
          UNPSOA.AddDiscount LD_EntrySettlement LC_OPCYDes LC_OPCYDes-2 
          UNPSOA.OCBalance.
   DISABLE CB_CashList SEL-Clients LL_AllEntries Bn_Stamps.
   IF LL_Paying:VISIBLE         THEN LL_Paying:SENSITIVE         = no.
   IF LL_Collecting:VISIBLE     THEN LL_Collecting:SENSITIVE     = no.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableBrowse MAIN-WIN 
PROCEDURE EnableBrowse :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   HIDE   {&CHECK-DISPLAY} B_Bills
          {&ACC-DISPLAY} LI_OrderPIN
          {&CKPAYM-DISPLAY}
          LC_DocNo B_StlSave.
   ASSIGN LL_Proceed        = no
          Bn_Proceed:LABEL  = (IF Bn_Proceed:PRIVATE-DATA = "PAY"
                                  THEN "Press here to   Pay"
                                  ELSE "Press here to   Collect")
          LC_Mode:SENSITIVE = no
          LD_TotDueFrom     = LD_OTotDueFrom
          LD_TotDueTo       = LD_OTotDueTo.

   VIEW   Bn_Proceed B_Done B_Reports LC_Settle LC_SortBy 
          LL_Manual  LC_Status Bn_Payments Bn_Stamps
          Bn_SettleDiscount B_AddPIN B_DelPIN
          {&LIST-1}.
   DISPLAY LD_TotDueFrom LD_TotDueTo.
   
   ENABLE CB_CashList SEL-Clients LL_AllEntries
          Bn_Stamps WHEN LL_EnableStamps.
   IF LL_Paying:VISIBLE         THEN LL_Paying:SENSITIVE         = yes.
   IF LL_Collecting:VISIBLE     THEN LL_Collecting:SENSITIVE     = yes.
   RUN OpenQuery.
   IF NOT CAN-FIND(FIRST UNPSOA NO-LOCK) THEN RETURN "".
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY"         TO MAIN-BRW.
END.
RETURN "".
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
  DISPLAY LC_Payer LI_PIN LC_SortBy LC_Settle SEL-Clients LL_Collecting 
          LL_Paying LL_AllEntries CB_CashList LL_Manual LC_TrnLibelle 
          LC_OPCYDes-3 LD_Settlement LC_Mode LD_EntrySettlement LD_TotDueFrom 
          LD_TotDueTo LD_Balance LC_OPCYDes LC_OPCYDes-2 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE UNPSOA THEN 
    DISPLAY UNPSOA.TotalFC UNPSOA.Discount UNPSOA.PaidFC UNPSOA.OCAmount 
          UNPSOA.OCBalance 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_AddPIN B_Reports B_Done LC_SortBy LC_Settle SEL-Clients 
         LL_Collecting LL_Paying LL_AllEntries CB_CashList LL_Manual MAIN-BRW 
         LC_TrnLibelle Bn_Proceed 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlipRecord MAIN-WIN 
PROCEDURE FlipRecord :
/* -----------------------------------------------------------
  Purpose:     

-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE UNPSOA THEN DO:
      IF UNPSOA.CollectorCode BEGINS "_" THEN DO: /* Viviane: Request# 3808 */
         IF NOT UNPSOA.PayIt THEN DO: 
            MESSAGE " To settle this record manually you have to change the collector." SKIP(1)
                    "Otherwise, settlement should be done thru Electronic Collection!!"
                 VIEW-AS ALERT-BOX INFORMATION.
            RETURN.
         END.
      END.
      IF LOOKUP (UNPSOA.CollectorCode,"VIE,/21,/LA") > 0 AND LOOKUP (UNPSOA.ReferCode,"POL#,REF#") > 0 THEN DO: /* Request# 8283 */
         MESSAGE " To settle this record manually you have to change the collector." 
         VIEW-AS ALERT-BOX INFORMATION.
         RETURN.
      END.
        
      ASSIGN UNPSOA.PayIt           = NOT UNPSOA.PayIt
             LC_Settle              = "2"
             LC_Settle:SCREEN-VALUE = "2".
      IF NOT UNPSOA.PayIt THEN DO:
         ASSIGN UNPSOA.OCPaid        = 0
                UNPSOA.AddDiscount   = 0
                UNPSOA.AddDiscountLC = 0.
         RUN ComputeOCBalance.
      END.
      ELSE DO:
         IF LL_Manual THEN
            ASSIGN UNPSOA.OCPaid        = UNPSOA.OCAmount
                   UNPSOA.AddDiscount   = 0
                   UNPSOA.AddDiscountLC = 0.
            RUN ComputeOCBalance.
      END.

      RUN ComputeOSAmt (no).
      FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC NO-LOCK NO-ERROR.
      ASSIGN LL_WORK = MAIN-BRW:REFRESH().
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ManualEntry MAIN-WIN 
PROCEDURE ManualEntry :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF UNPSOA.CollectorCode BEGINS "_" THEN DO: /* Viviane: Request# 3808 */
        MESSAGE " To settle this record manually you have to change the collector." SKIP(1)
                "Otherwise, settlement should be done thru Electronic Collection!!"
            VIEW-AS ALERT-BOX INFORMATION.
        RETURN.
    END.
    IF LOOKUP (UNPSOA.CollectorCode,"VIE,/21,/LA") > 0 AND LOOKUP (UNPSOA.ReferCode,"POL#,REF#") > 0 THEN  DO: /* Request# 8283 */
        MESSAGE " To settle this record manually you have to change the collector." 
            VIEW-AS ALERT-BOX INFORMATION.
        RETURN.
    END.

   ASSIGN LD_EntrySettlement = UNPSOA.OCPaid
          LD_EntrySettlement:SENSITIVE = yes
          B_Save:SENSITIVE = yes
          B_Cancel:SENSITIVE = yes.
   HIDE   Bn_Proceed B_Done B_Reports LC_Settle LC_SortBy LD_Settlement 
          LL_Manual  LC_Status Bn_Payments Bn_Detail.
   DISABLE CB_CashList  MAIN-BRW.
   IF LL_Paying:VISIBLE         THEN LL_Paying:SENSITIVE         = no.
   IF LL_Collecting:VISIBLE     THEN LL_Collecting:SENSITIVE     = no.
   IF Bn_SettleDiscount:VISIBLE THEN Bn_SettleDiscount:SENSITIVE = no.
   IF UNPSOA.TrnLibelle:VISIBLE THEN UNPSOA.TrnLibelle:SENSITIVE = no.
   IF UNPSOA.OCPaid = 0 THEN
      ASSIGN LD_EntrySettlement = UNPSOA.OCAmount.
   DISPLAY LD_EntrySettlement
           LC_OPCYDes
           B_Save
           B_Cancel.
   APPLY "ENTRY" TO LD_EntrySettlement.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT CAN-FIND(FIRST UNPSOA NO-LOCK) THEN RETURN "".
   IF LC_SortBy = "1" THEN DO:
      OPEN QUERY MAIN-BRW
           FOR EACH {&MAIN-TABLE}
                    {&WHERE-CLAUSE} NO-LOCK
                USE-INDEX UNPSOADUE.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
           FOR EACH {&MAIN-TABLE}
                    {&WHERE-CLAUSE} NO-LOCK
                USE-INDEX UNPSOAREF.
   END.

   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE {&MAIN-TABLE} THEN
         ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
      ELSE
         RETURN "".
   END.
   
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE {&MAIN-TABLE} THEN DO:
         ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
         REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
      END.
   END.
   IF NOT AVAILABLE UNPSOA THEN RETURN "".
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-WIN 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE UNPSOA THEN DO WITH FRAME MAIN-FRAME:
      MAIN-REC = RECID(UNPSOA).
      IF UNPSOA.ReferCode = "#ACC" THEN
         ASSIGN LC_TrnLibelle = UNPSOA.TrnLibelle 
                LC_TrnLibelle:TOOLTIP = "Enter Libelle to Show on this A/c"
                LC_TrnLibelle:HELP = "Enter Libelle for this A/c".
      ELSE 
         ASSIGN LC_TrnLibelle = UNPSOA.FullRefer
                LC_TrnLibelle:TOOLTIP = "Enter field and use cursors to scroll text"
                LC_TrnLibelle:HELP = "Reference (Cannot be Changed, use Cursor to scroll)".
      IF LL_Proceed THEN DO:
         ASSIGN MAIN-REC = RECID(UNPSOA).
         DISPLAY LC_TrnLibelle.
         RETURN.
      END.
      ASSIGN LC_Mode:VISIBLE = no
             LC_Work  = LC_CYCodes[Integer(UNPSOA.Cur_Code)]
             Bn_Payments:SENSITIVE = (UNPSOA.PaidFC <> 0)
             B_Discount:SENSITIVE  = (UNPSOA.ApplyDisc AND 
                                      /*UNPSOA.OCBalance > 0 AND*//*Req#11686*/
                                      UNPSOA.OCPaid = 0)
             B_Discount:VISIBLE    = (UNPSOA.ApplyDisc)
             UNPSOA.TotalFC:LABEL  = "Total/" + LC_Work
             UNPSOA.PaidFC:LABEL   = "Paid/"  + LC_Work
             UNPSOA.OCAmount:LABEL = "Balance/"  + LC_OPCYDes
             i = LOOKUP(UNPSOA.ReferCode, LC_URefCodes)
             LC_Work = ENTRY(i, LC_URefRun)
             Bn_Detail:SENSITIVE   = (LC_Work <> "")
             Bn_Detail:VISIBLE     = (LC_Work <> "")
             LI_Work    = LOOKUP(UNPSOA.ReferCode, LC_UrefCodes)
             LC_RefType = (IF LI_Work = 0 THEN "** Unknown **"
                              ELSE ENTRY(LI_Work, LC_UrefDesc))
             LC_Status  = (IF (LL_Manual AND 
                               UNPSOA.OCBalance <> 0) OR
                              (NOT LL_Manual AND NOT UNPSOA.PayIt)
                               THEN (IF UNPSOA.OCPaid = 0 
                                        THEN (IF UNPSOA.PaidFC = 0 THEN "U" ELSE "L")
                                        ELSE "L")
                               ELSE "P").
            
      DISPLAY Status-RECT LC_StatusHdr LC_Status Bn_Payments LC_RefType.
      ENABLE  LC_Status.
      IF UNPSOA.ReferCode = "#ACC" AND
         UNPSOA.OCPaid <> 0 THEN DO:
         DISPLAY LC_TrnLibelle.
         ENABLE  LC_TrnLibelle.
      END.
      ELSE DO:
         HIDE LC_TrnLibelle.
      END.
      IF UNPSOA.ReferCode = "POL#" OR
         UNPSOA.Refercode = "REF#" THEN
         DISPLAY UNPSOA.Col_Code UNPSOA.Collector.
      ELSE
         HIDE UNPSOA.Col_Code UNPSOA.Collector.
      ASSIGN LC_Warning = "".
      IF UNPSOA.ApplyDisc THEN DO:
         DISPLAY {&LIST-1} LC_TrnLibelle.
      END.
      ELSE DO:
         HIDE UNPSOA.Discount UNPSOA.AddDiscount Bn_SettleDiscount.
         DISPLAY LC_TrnLibelle UNPSOA.TotalFC UNPSOA.PaidFC UNPSOA.OCAmount.
      END.
      IF LC_PayerCode = "A"    AND
         UNPSOA.Agt_Code <> "" AND
         UNPSOA.Agt_Code <> PC_Payer THEN DO:
         ASSIGN LC_Warning = "*** DIFFERENT AGENT: " + UNPSOA.Agt_Code + " ***".
      END.
      ELSE DO:
         IF LC_PayerCode = "C" THEN DO:
            IF UNPSOA.ApplyDisc AND
               UNPSOA.CollectorCode <> PC_Payer THEN
               IF UNPSOA.CollectorCode = ""
                  THEN ASSIGN LC_Warning = "*** COLLECTOR = AGENT ***".
                  ELSE ASSIGN LC_Warning = "*** DIFFERENT COLLECTOR: " + 
                                           UNPSOA.CollectorCode + " ***".
         END.
      END.
      IF UNPSOA.DueDate > TODAY THEN DO:
         LC_Warning = (IF LC_Warning = "" THEN "" ELSE (LC_Warning + chr(10))) +
                      "Amount is NOT Due TODAY!".
                          
      END.
      IF LC_Warning <> "" THEN DO:
         DISPLAY LC_Warning.
         ENABLE  LC_Warning.
      END.
      ELSE
 DO:
         HIDE LC_Warning.
      END.

      IF LL_Manual THEN DO:
         ASSIGN LD_EntrySettlement = UNPSOA.OCPaid.
         DISPLAY LD_EntrySettlement
                 LC_OPCYDes.
         IF UNPSOA.ApplyDisc THEN DO:
            DISPLAY UNPSOA.AddDiscount
                    Bn_SettleDiscount.
            ASSIGN Bn_SettleDiscount:SENSITIVE = (UNPSOA.OCBalance > 0 AND
                                                  UNPSOA.OCBalance <= LD_OCMaxDisc).
         END.
         ELSE 
            HIDE Bn_SettleDiscount.

         IF LD_EntrySettlement <> 0 THEN
            DISPLAY UNPSOA.OCBalance LC_OPCYDes-2.
         ELSE
            HIDE UNPSOA.OCBalance LC_OPCYDes-2.
      END.
      ELSE DO:
         HIDE LD_EntrySettlement LC_OPCYDes
              UNPSOA.OCBalance   LC_OPCYDes-2
              UNPSOA.AddDiscount Bn_SettleDiscount.
      END.
   END.
   ELSE DO:
      HIDE {&LIST-1} UNPSOA.Col_Code UNPSOA.Collector
           LC_StatusHdr Status-RECT UNPSOA.AddDiscount UNPSOA.OCBalance
           LD_EntrySettlement LC_OPCYDes LC_OPCYDes-2 Bn_SettleDiscount
           Bn_Payments LC_Status LC_RefType LC_TrnLibelle
        IN FRAME MAIN-FRAME.
      ASSIGN MAIN-REC = ?.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintBrowse MAIN-WIN 
PROCEDURE PrintBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_Recid AS RECID NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LR_Recid = RECID(UNPSOA)
          MAIN-BRW:PRIVATE-DATA = "You're " + (IF LL_Paying:VISIBLE THEN "PAYING TO:" ELSE "COLLECTING FROM:") + chr(10) +
                                  REPLACE(SEL-Clients:LIST-ITEMS,",",chr(10)) + chr(10) +
                                  "Settings: (" + LL_AllEntries:LABEL + ") " + (IF LL_Manual THEN "[X] Manual Settlement" ELSE "") + chr(10) +
                                  "Ordered by: " + (IF LC_SortBy = "1" THEN "Due Date" ELSE "Reference") + chr(10) +
                                  "Amount: " + LC_OPCYDes-3:SCREEN-VALUE + " " + LD_Settlement:SCREEN-VALUE +
                                  " as Detailed Below:".
   RUN util\BrwSend.w (MAIN-BRW:Handle).
   REPOSITION MAIN-BRW TO RECID LR_Recid NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RecreateUNPSOA MAIN-WIN 
PROCEDURE RecreateUNPSOA :
/* -----------------------------------------------------------
  Purpose: Re-Create UNPSOA
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CLOSE QUERY MAIN-BRW.
   FOR EACH UNPSOA:
       DELETE UNPSOA.
   END.
   DO i = 1 TO NUM-ENTRIES(LC_PINList):
      ASSIGN LI_PIN = INTEGER(ENTRY(i,LC_PINList)).
      RUN CreateUNPSOA (LI_PIN).
   END.
   ASSIGN LI_Doc_No = LI_Doc_No  + 1
          LC_DocNo  = GC_Station + "/" + String(LI_Doc_No,"9999999").
   RUN EnableBrowse.
   DISPLAY LC_DocNo.
   RUN ComputeOSAmt (yes).
   MAIN-REC = ?.
   RUN OpenQuery.
   IF AVAILABLE UNPSOA THEN DO:
      APPLY "VALUE-CHANGED" TO LL_Manual.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReferHelp MAIN-WIN 
PROCEDURE ReferHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE UNPSOA AND
      UNPSOA.ReferCode = "PAR#" THEN DO:
      RUN help\ArrBySer.w (no, UNPSOA.SerialNo, INPUT-OUTPUT LC_Work).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveSettlement MAIN-WIN 
PROCEDURE SaveSettlement :
/* -----------------------------------------------------------
  Purpose: Save Settlement
-------------------------------------------------------------*/
{acc\PayBPIN.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetBrowse MAIN-WIN 
PROCEDURE SetBrowse :
/*------------------------------------------------------------------------------
  Purpose: Delete/Create Interest "INT#" , Charges "CHG#" and Stamps "FST#" 
           Records from UNPSOA.
           
           I N C O M P L E T E   C O D E
           It's much Better to do the Adjustment of Interest, Charges and 
           Stamps Collected as One Document at the End of the Month, which
           plays agains the Respective Receivable Premium G/L Account.
------------------------------------------------------------------------------*/
/*
DEF INPUT PARAMETER cOption AS CHAR NO-UNDO.
DEF VAR cCodes AS CHAR NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:    ASSIGN cCodes = "CHG#,FST#,INT#".
   IF cOption = "Delete" THEN DO:
      DO i = 1 TO 3:
         cEntry = ENTRY(i, cCodes).
         FOR EACH UNPSOA WHERE UNPSOA.ReferCode = cEntry:
             DELETE UNPSOA.
         END.
         FOR EACH UNPSOA WHERE UNPSOA.ReferCode BEGINS "RS"
                           AND UNPSOA.OCPaid <> 0:
             ASSIGN UNPSOA.OCPaid = UNPSOA.OCPaidEntered.
         END.
      END.
   END.
   ELSE DO:
      FOR EACH UNPSOA WHERE UNPSOA.ReferCode BEGINS "RS"
                        AND UNPSOA.OCPaid <> 0
                        AND UNPSOA.OCBalance = 0
                        AND UNPSOA.TotalFC <> UNPSOA.OrgAmtFC:
          ASSIGN UNPSOA.OCPaidEntered = UNPSOA.OCPaid
                 UNPSOA.OCPaid = UNPSOA.OrgAmtOC.
          IF UNPSOA.InterestOC <> 0 THEN DO:
             CREATE T-UNPSOA.
             BUFFER-COPY   UNPSOA
                      TO T-UNPSOA
                  ASSIGN T-UNPSOA.ReferCode = "INT#"
                         T-UNPSOA.TotalFC   = UNPSOA.InterestFC 
                         T-UNPSOA.TotalLC   = UNPSOA.InterestLC
                         T-UNPSOA.PaidFC    = 0
              UNPSOA.PaidLC            = UNPAID.PaidLC 
              UNPSOA.UnclearedFC       = UNPAID.UnclearedFC 
              UNPSOA.UnclearedLC       = UNPAID.UnclearedLC
              UNPSOA.DiffXchng         = UNPAID.DiffXchng 
              UNPSOA.ApplyDisc     = LL_Discount
              UNPSOA.AddDiscount   = 0
              UNPSOA.AddDiscountLC = 0
              UNPSOA.Discount      = LD_Discount
              UNPSOA.DiscountLC    = LD_DiscountLC
              UNPSOA.OSAmountFC  = (UNPAID.TotalFC - UNPAID.PaidFC) - 
                                   (LD_Discount    + LD_AddDiscount)
              UNPSOA.OSAmountLC  = (UNPAID.TotalLC - UNPAID.PaidLC) - 
                                   (LD_DiscountLC  + LD_AddDiscountLC)
              UNPSOA.OCAmount    = ROUND(UNPSOA.OSAmountFC * LD_CYRates[LI_Cur]
                                                           / LD_OPCYRate, LI_RoundTo[LI_Cur])
              UNPSOA.OCBalance   = 0
              UNPSOA.OCPaid      = UNPSOA.OCAmount
          END.
      END.
   END.
END.
*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDueDate MAIN-WIN 
PROCEDURE SetDueDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_AllEntries.
   IF LL_AllEntries THEN DO:
      ASSIGN LL_AllEntries:LABEL = "Include ALL Entries"
             dDueDate = DATE(12,31,2999).
   END.
   ELSE DO:
      ASSIGN dDueDate = TODAY + 1
             LL_AllEntries:LABEL = "Due Date < " + STRING(dDueDate,"99/99/9999").
      FOR EACH UNPSOA WHERE UNPSOA.DueDate >= dDueDate:
          ASSIGN UNPSOA.PayIt         = no
                 UNPSOA.OCPaid        = 0
                 UNPSOA.AddDiscount   = 0
                 UNPSOA.AddDiscountLC = 0
                 UNPSOA.OCBalance     = UNPSOA.OCAmount - (UNPSOA.OCPaid + 
                                                          UNPSOA.AddDiscount).
      END.
   END.
   RUN ComputeOSAmt (no).
   RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetError MAIN-WIN 
PROCEDURE SetError :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Msg     AS CHAR NO-UNDO.
MESSAGE PC_Msg
   VIEW-AS ALERT-BOX ERROR.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work  = MAIN-BRW:MOVE-AFTER-TAB(LD_Settlement:handle)
          LL_Work  = LC_Status:MOVE-AFTER-TAB(B_Cancel:handle)
          LL_Work  = LI_AccSeq:MOVE-AFTER-TAB(LI_AccPIN:handle)
          LL_NoPIN = no
          dDueDate = DATE(12,31,2999)
          UNPSOA.FullRefer:READ-ONLY IN BROWSE MAIN-BRW = yes
          MAIN-WIN:TITLE = "Settlement Cash Station: " + GC_Station + " - " + 
                           STATIONS.CashName + " (" + GC_UserID + ")".
   RUN ComputeOSAmt (yes).
   RUN OpenQuery.
   IF LI_PIN = LI_ClaimNoPIN OR
      LI_PIN = LI_FeesNoPIN  OR
      LI_PIN = LI_RecoveryNoPIN THEN DO:
      ASSIGN LL_Manual = yes
             LL_NoPIN  = yes.
      DISPLAY LL_Manual WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LL_Manual.
      ASSIGN LL_Manual:SENSITIVE = no.
   END.
   APPLY "ENTRY" TO CB_CashList.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMode MAIN-WIN 
PROCEDURE SetMode :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LD_TotalBalance   AS DEC     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN DisableBrowse.
   ASSIGN LC_Mode         = ""
          LC_Mode:VISIBLE = yes.
          LL_WePay        = yes.
   IF Bn_Proceed:PRIVATE-DATA = "COLLECT" THEN DO:
      ASSIGN LL_WePay = no.
      IF LD_Balance = 0 THEN DO:
         ASSIGN LL_Work = LC_Mode:ENABLE("Cash")
                LL_Work = LC_Mode:DISABLE("Check")
                LL_Work = LC_Mode:DISABLE("in A/c").
                LC_Mode = "1".
         RETURN "".
      END.
      IF STATIONS.AcceptCash THEN
         ASSIGN LL_Work = LC_Mode:ENABLE("Cash")
                LC_Mode = "1".
      ELSE
         ASSIGN LL_Work = LC_Mode:DISABLE("Cash").
      ASSIGN LL_Work = LC_Mode:ENABLE("Check")
             LC_Mode = (IF LC_Mode = "" THEN "2" ELSE LC_Mode).
      IF STATIONS.AccountSettle THEN
         ASSIGN LL_Work = LC_Mode:ENABLE("in A/c")
                LC_Mode = (IF LC_Mode = "" THEN "3" ELSE LC_Mode).
      ELSE
         ASSIGN LL_Work = LC_Mode:DISABLE("in A/c").
   END.
   ELSE DO:                                  /* PAYING */
      IF NOT LL_NoPIN AND
         (LD_OTotDueFrom > LD_OTotDueTo) AND
         (LI_NbrPINS = 1) THEN DO:
         ASSIGN LD_TotalBalance = LD_OTotDueFrom - LD_OTotDueTo.
         MESSAGE "Although the Client owes you " + LC_OPCYDes + " " + TRIM(String(LD_TotalBalance,">>>,>>>,>>>,>>9.99<")) SKIP(1)
                 "You are Paying " + LC_OPCYDes + " " + TRIM(String(LD_Balance,">>>,>>>,>>>,>>9.99<"))
            VIEW-AS ALERT-BOX WARNING
           TITLE "A T T E N T I O N".
      END.
      IF STATIONS.PayCash THEN
         ASSIGN LL_Work = LC_Mode:ENABLE("Cash")
                LC_Mode = "1".
      ELSE
         ASSIGN LL_Work = LC_Mode:DISABLE("Cash").
      IF STATIONS.CheckPayment THEN 
         ASSIGN LL_Work = LC_Mode:ENABLE("Check")
                LC_Mode = (IF LC_Mode = "" THEN "2" ELSE LC_Mode).
      ELSE
         ASSIGN LL_Work = LC_Mode:DISABLE("Check").
      IF STATIONS.AccountSettle THEN
         ASSIGN LL_Work = LC_Mode:ENABLE("in A/c")
                LC_Mode = (IF LC_Mode = "" THEN "3" ELSE LC_Mode).
      ELSE
         ASSIGN LL_Work = LC_Mode:DISABLE("in A/c").
   END.
   IF LC_Mode = "" THEN DO:
      MESSAGE "You may not Proceed with this Settlement"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
RUN lib\CheckTrn.p.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
ASSIGN LC_CCurCode = SYSENV.Budget_Cur
       LI_CCur     = INTEGER(SYSENV.Budget_Cur).
FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
RUN lib\GetParam.p ("_SYSTEM.INI", "_CLAIM-NO-PIN", OUTPUT LC_Work).
 IF RETURN-VALUE <> "" THEN RETURN "ERROR".
ASSIGN LI_ClaimNoPIN = INTEGER(LC_Work).
RUN lib\GetParam.p ("_SYSTEM.INI", "_CLMFEES-NO-PIN", OUTPUT LI_FeesNoPIN).
 IF RETURN-VALUE <> "" THEN RETURN "ERROR".
RUN lib\GetParam.p ("_SYSTEM.INI", "_CLMRCV-NO-PIN",  OUTPUT LI_RecoveryNoPIN).
 IF RETURN-VALUE <> "" THEN RETURN "ERROR".

RUN lib\GetParam.p ("_SYSTEM.INI", {&CLAIM-STAMPS},  OUTPUT LD_ClmStampsLC).
 IF RETURN-VALUE <> "" THEN RETURN "ERROR".

RUN lib\GetParam.p ("_SYSTEM.INI", "_PARALLEL-RUN", OUTPUT LC_Work).
 LL_ParallelRun = (LC_Work = "yes").

RUN lib\GetGLAcc.p ({&GL-BANKS} , {&GL-BANKACC}, "",
                    OUTPUT LC_BankStart).
IF RETURN-VALUE <> "" THEN RETURN "BANK-ACC-MISSING".
ASSIGN LC_BankStart = SUBSTR(LC_BankStart,1,2).

&IF DEFINED(UIB_is_Running) NE 0 &THEN
ASSIGN GC_Station = "0099"
       GC_UserID  = "Nabil".
&ENDIF

FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
IF NOT AVAILABLE STATIONS OR
   NOT STATIONS.CashStation OR
   (STATIONS.CashStation AND
    NOT CAN-DO(STATIONS.CashUsers, GC_UserID) AND
    STATIONS.CashCurList <> "") THEN DO:
   IF NOT GL_Develop THEN DO:
      MESSAGE "Operation Allowed Only from a Cash Station" SKIP
              "    Operated by an Authorized Cashier!" SKIP
              GC_Station GC_UserID SKIP
              STATIONS.CashStation SKIP
              STATIONS.CashUsers
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
/* Load Collectors List to Disregard from Settlement */
FIND CODES WHERE CODES.TBL_NAME = "_COLLECTORS" 
                 AND CODES.CODE = GC_Station NO-LOCK NO-ERROR.
IF AVAILABLE CODES THEN DO:
   LC_ColNoPay = TRIM(CODES.ENG_FULL).
END.                 

ASSIGN LC_CYCodes = ""
       LD_CYRates = 0
       LI_RoundTo = 2
       LC_CashGLNo    = STATIONS.CashGL_No
       LC_ChecksGLNo  = STATIONS.ChecksGL_No
       LC_CYCodesList = ""
       LC_CYDescList  = ""
       LI_NbrSubrogat = 0
       LL_EnableStamps = no.

IF STATIONS.CashCurList = "*" THEN DO:
   FOR EACH CURRENCY:
       ASSIGN LC_CYCodesList = LC_CYCodesList + "," + CURRENCY.Cur_Code
              LC_CYDescList  = LC_CYDescList  + "," + 
                               REPLACE(CURRENCY.Cur_Desc, ",", "")
              i              = INTEGER(CURRENCY.Cur_Code)
              LC_CYCodes[i]  = CURRENCY.Cur_Short
              LI_RoundTo[i]  = CURRENCY.Nbr_Dec.
       RUN lib\GetCYRat.p (TODAY, CURRENCY.Cur_Code, OUTPUT LD_CYRates[i]).
   END.
END.
ELSE DO:
   DO LI_WORK = 1 TO NUM-ENTRIES(STATIONS.CashCurList):
      LC_Work = ENTRY(LI_Work,STATIONS.CashCurList).
      IF INDEX("*!", SUBSTR(LC_Work,1,1)) > 0 THEN NEXT.
      RUN lib\GetCYDes.p (LC_Work, no, OUTPUT LC_URefDesc).
      IF RETURN-VALUE = "" THEN
         ASSIGN LC_CYCodesList = LC_CYCodesList + "," + LC_Work
                LC_CYDescList  = LC_CYDescList  + "," + 
                                 ENTRY(1, LC_URefDesc)
                i              = INTEGER(LC_Work)
                LC_CYCodes[i]  = ENTRY(2, LC_URefDesc)
                LI_RoundTo[i]  = INTEGER(ENTRY(3, LC_URefDesc)).
       RUN lib\GetCYRat.p (TODAY, LC_Work, OUTPUT LD_CYRates[i]).
   END.
END.
ASSIGN LC_CYCodesList = SUBSTR(LC_CYCodesList, 2)
       LC_CYDescList  = SUBSTR(LC_CYDescList,  2)
       CB_CashList:LIST-ITEMS = LC_CYDescList
       CB_CashList    = ENTRY(1, LC_CYDescList)
       LC_OPCurCode   = ENTRY(1, LC_CYCodesList)
       LC_URefCodes   = ""
       LC_URefDesc    = ""
       LC_URefTables  = ""
       LC_URefTypes   = ""
       LC_URefRun     = "".
FOR EACH CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE" NO-LOCK:
    ASSIGN LC_URefCodes  = LC_URefCodes  + "," + CODES.Code
           LC_URefDesc   = LC_URefDesc   + "," + CODES.Eng_Full
           LC_URefTables = LC_URefTables + "," + CODES.Eng_Short
           LC_URefTypes  = LC_URefTypes  + "," + CODES.Frn_Short
           LC_URefRun    = LC_URefRun    + "," + CODES.Arb_Full.
END.
ASSIGN LC_URefCodes  = SUBSTR(LC_URefCodes,  2)
       LC_URefDesc   = SUBSTR(LC_URefDesc,   2)
       LC_URefTables = SUBSTR(LC_URefTables, 2)
       LC_URefTypes  = SUBSTR(LC_URefTypes,  2)
       LC_URefRun    = SUBSTR(LC_URefRun,    2).

ASSIGN MAIN-WIN:TITLE = "Settlement Cash Station: " + GC_Station + " - " + 
                        STATIONS.CashName + " (" + GC_UserID + ")"
       LI_PIN         = PERSONS.PIN
       LC_PINName     = {incl\FullName.i}
       LC_PINList     = Trim(String(PI_PIN,">>>>>>>9"))
       LC_PayerCode   = ""
       SEL-Clients:LIST-ITEMS = LC_PINName + " " + LC_PINList + " "
       SEL-Clients    = LC_PINName + " " + LC_PINList + " "
       LC_OPCurCode   = "01"
       LL_Proceed     = no.

FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                     AND GLDOCHDR.Station_No  = INTEGER(GC_Station) 
                      NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
   ELSE LI_Doc_No = 1.
ASSIGN LC_DocNo = GC_Station + "/" + String(LI_Doc_No,"9999999").

RUN lib\GetParam.p ("_SYSTEM.INI", {&BACK-DATED-LIMIT}, OUTPUT LC_WORK).
    ASSIGN LI_BackDays = INTEGER(LC_WORK).
RUN lib\GetParam.p ("_SYSTEM.INI", {&POST-DATED-LIMIT}, OUTPUT LC_WORK).
    ASSIGN LI_PostDays = INTEGER(LC_WORK).
RUN lib\GetParam.p ("_SYSTEM.INI", {&MAX-STL-DISC}, OUTPUT LC_WORK).
    ASSIGN LD_LCMaxDisc = DECIMAL(LC_WORK).
RUN lib\GetParam.p ("_SYSTEM.INI", {&CHECK-CASH-DIFF}, OUTPUT LC_WORK).
    ASSIGN LD_CkCashDiffLC = DECIMAL(LC_WORK).
RUN lib\GetParam.p ("_SYSTEM.INI", {&MAX-STL-DIFF}, OUTPUT LC_WORK).
    ASSIGN LD_LCMaxDiff = DECIMAL(LC_WORK).

IF PC_Payer = "" THEN DO:
   ASSIGN LC_Payer     = "PIN (" + Trim(String(PI_PIN,">>>>>>>9")) + ")"
          LI_PayerPIN  = LI_PIN
          LC_PayerName = LC_PINName.
END.
ELSE DO:
   FIND AGENTS WHERE AGENTS.Agt_Code = PC_Payer NO-LOCK NO-ERROR.
   IF AVAILABLE AGENTS THEN DO:
      ASSIGN LC_Payer     = "Agent " + PC_Payer
             LC_PayerCode = "A"
             LI_PayerPIN  = AGENTS.PIN.
      RUN lib\GetPName.p (LI_PayerPIN, yes, OUTPUT LC_PayerName).
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   END.
   ELSE DO:
      FIND COLLECTOR WHERE COLLECTOR.Col_Code = PC_Payer NO-LOCK NO-ERROR.
      IF AVAILABLE COLLECTOR THEN DO:
         ASSIGN LC_Payer     = "Collector " + PC_Payer
                LC_PayerCode = "C"
                LI_PayerPIN  = COLLECTOR.PIN.
      RUN lib\GetPName.p (LI_PayerPIN, yes, OUTPUT LC_PayerName).
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      END.
   END.
END.
ASSIGN LC_Payer = LC_Payer + " Settling for:".
 RUN CreateUNPSOA (PI_PIN).
IF RETURN-VALUE <> "" THEN DO:
   MESSAGE "ERROR [" + RETURN-VALUE + "] occured"
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateCashAmt MAIN-WIN 
PROCEDURE UpdateCashAmt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Mode = "2" THEN DO:
      LD_CkCashDiff = LD_Settlement - LD_CheckAmt.
      IF LD_CkCashDiff <> LD_CashAmt THEN DO:
         MESSAGE "Invalid Cash Amount!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   ELSE DO:
      IF LD_CashAmt >= LD_Settlement OR
         LD_CashAmt < 0 THEN DO:
         MESSAGE "Invalid Bank Charges Amount!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateCOMFYL MAIN-WIN 
PROCEDURE UpdateCOMFYL :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":
   FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo  
               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SUBFYL  THEN UNDO, RETURN "SUBFYL-ERROR".
   ASSIGN SUBFYL.Sub_Status  = "P"
          SUBFYL.AddDiscount = UNPAID.AddDiscountFC.
/*   IF SUBFYL.Com_Rate = 0 OR   /* force crsubcom to run A.J.*/
      SUBFYL.FC_Net   = 0 THEN DO:
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo  NO-LOCK NO-ERROR.
      RETURN "".
   END.*/
   ASSIGN UNPSOA.Prm_Status = "A".  /* Means Agent will bare Discount, if any */
   FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM  THEN UNDO, RETURN "POLCOM-ERROR".
   IF POLCOM.DiscPayer = "C"
      THEN UNPSOA.Prm_Status = "".  /* Means Company will bare Discount, if any */
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product   NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "PRODUCT-ERROR".
   {insur\SeekProdStr.i}
   /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                  AND PRODSTR.Str_No  = POLCOM.Str_No    NO-LOCK NO-ERROR. */
   IF NOT AVAILABLE PRODSTR THEN UNDO, RETURN "PRODSTR-ERROR".

   RUN insur\CrSubCom.p (BUFFER POLCOM, 
                         BUFFER SUBFYL,
                         BUFFER PRODUCT,
                         BUFFER PRODSTR).
   IF RETURN-VALUE <> "" THEN DO:
      LC_WORK = RETURN-VALUE.
      UNDO, RETURN LC_WORK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateCOMFYL-RSP MAIN-WIN 
PROCEDURE UpdateCOMFYL-RSP :
/* -----------------------------------------------------------
  Purpose: Special for RSP# Records
-------------------------------------------------------------*/
DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":
   FIND SUBFYL WHERE SUBFYL.Sub_SerNo = B-UNPAID.SerialNo  
               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SUBFYL  THEN UNDO, RETURN "SUBFYL-ERROR".
   ASSIGN SUBFYL.Sub_Status  = "P"
          SUBFYL.AddDiscount = B-UNPAID.AddDiscountFC.
   IF SUBFYL.Com_Rate = 0 OR
      SUBFYL.FC_Net   = 0 THEN DO:
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = B-UNPAID.SerialNo  NO-LOCK NO-ERROR.
      RETURN "".
   END.
   ASSIGN UNPSOA.Prm_Status = "A".  /* Means Agent will bare Discount, if any */
   FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM  THEN UNDO, RETURN "POLCOM-ERROR".
   IF POLCOM.DiscPayer = "C"
      THEN UNPSOA.Prm_Status = "".  /* Means Company will bare Discount, if any */
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product   NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "PRODUCT-ERROR".
   {insur\SeekProdStr.i}
   /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                  AND PRODSTR.Str_No  = POLCOM.Str_No    NO-LOCK NO-ERROR. */
   IF NOT AVAILABLE PRODSTR THEN UNDO, RETURN "PRODSTR-ERROR".

   RUN insur\CrSubCom.p (BUFFER POLCOM, 
                         BUFFER SUBFYL,
                         BUFFER PRODUCT,
                         BUFFER PRODSTR).
   IF RETURN-VALUE <> "" THEN DO:
      LC_WORK = RETURN-VALUE.
      UNDO, RETURN LC_WORK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDrawer MAIN-WIN 
PROCEDURE UpdateDrawer :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Mode = "3" THEN DO:
      IF LC_Drawer = "" THEN DO:
         IF B-PERSONS.Gender = "B" THEN DO: 
            MESSAGE "Settlement Reference is Mandatory!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         /*
         ELSE DO:
            MESSAGE "Libelle is Empty!" SKIP(1) 
                    "System will Generate Individual Libelle(s)!" SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
         END. */
      END.
      ELSE DO:
         IF B-PERSONS.Gender <> "B" THEN DO: 
            MESSAGE "Libelle:" LC_Drawer SKIP(1) 
                    "will Replace ALL Standard Generated Libelle(s)!" SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateEntry MAIN-WIN 
PROCEDURE UpdateEntry :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO TRANSACTION
   ON ERROR   UNDO, RETURN "ERROR"
   ON STOP    UNDO, RETURN "ERROR"
   ON QUIT    UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   ASSIGN LD_UserDiff  = 0
          LL_UserRates = no.
   FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.  
   IF AVAILABLE UNPSOA THEN DO:
      ASSIGN LD_EntrySettlement.
      IF UNPSOA.OCAmount > 0 THEN DO:         /* Collecting */
         IF LD_EntrySettlement < 0 THEN DO:
            MESSAGE "Invalid Settlement Amount" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO LD_EntrySettlement.
            UNDO, RETURN "ERROR".
         END.
         IF UNPSOA.Cur_Code <> LC_OPCurCode THEN DO:
            IF LD_EntrySettlement > UNPSOA.OCAmount THEN DO:
               LD_UserDiff = LD_EntrySettlement - UNPSOA.OCAmount.
               RUN CheckDifXchg(LD_UserDiff, LC_OPCurCode, yes).
               IF RETURN-VALUE <> "" THEN DO:
                  APPLY "ENTRY" TO LD_EntrySettlement.
                  UNDO, RETURN "ERROR".
               END.
            END.
            ELSE DO:
               IF LD_EntrySettlement < UNPSOA.OCAmount THEN DO:
                  LD_UserDiff = LD_EntrySettlement - UNPSOA.OCAmount.
                  RUN CheckDifXchg(LD_UserDiff, LC_OPCurCode, no).
                  IF RETURN-VALUE <> "" THEN DO:
                     APPLY "ENTRY" TO LD_EntrySettlement.
                     UNDO, RETURN "ERROR".
                  END.
               END.
            END.
         END.
         ELSE DO:
            IF LD_EntrySettlement > UNPSOA.OCAmount THEN DO:
               MESSAGE "Invalid Settlement Amount!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               APPLY "ENTRY" TO LD_EntrySettlement.
               UNDO, RETURN "ERROR".
            END.
         END.
      END.
      ELSE DO:                                  /* Paying */
         IF LD_EntrySettlement > 0 THEN DO:
            MESSAGE "Invalid Settlement Amount!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO LD_EntrySettlement.
            UNDO, RETURN "ERROR".
         END.
         IF UNPSOA.Cur_Code <> LC_OPCurCode THEN DO:
            IF UNPSOA.ReferCode <> "#ACC" THEN DO:
               IF LD_EntrySettlement < UNPSOA.OCAmount THEN DO:
                  LD_UserDiff = LD_EntrySettlement - UNPSOA.OCAmount.
                  RUN CheckDifXchg(LD_UserDiff, LC_OPCurCode, yes).
                  IF RETURN-VALUE <> "" THEN DO:
                     APPLY "ENTRY" TO LD_EntrySettlement.
                     UNDO, RETURN "ERROR".
                  END.
               END.
               ELSE DO:
                  IF LD_EntrySettlement > UNPSOA.OCAmount THEN DO:
                     LD_UserDiff = LD_EntrySettlement - UNPSOA.OCAmount.
                     RUN CheckDifXchg(LD_UserDiff, LC_OPCurCode, NO).
                     IF RETURN-VALUE <> "" THEN DO:
                        APPLY "ENTRY" TO LD_EntrySettlement.
                        UNDO, RETURN "ERROR".
                     END.
                  END.
               END.
            END.
          END.
          ELSE DO:
             IF LD_EntrySettlement < UNPSOA.OCAmount THEN DO:
                MESSAGE "Invalid Settlement Amount!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                APPLY "ENTRY" TO LD_EntrySettlement.
                UNDO, RETURN "ERROR".
             END.
          END.
      END.
      
      IF LD_EntrySettlement = 0 THEN DO:
         ASSIGN UNPSOA.PayIt         = no
                UNPSOA.OCPaid        = 0
                UNPSOA.AddDiscount   = 0
                UNPSOA.AddDiscountLC = 0
                UNPSOA.OCBalance     = UNPSOA.OCAmount - (UNPSOA.OCPaid + 
                                                          UNPSOA.AddDiscount).
      END.
      ELSE DO:
         ASSIGN LI_Cur               = INTEGER(UNPSOA.Cur_Code)
                UNPSOA.PayIt         = yes
                UNPSOA.OCPaid        = LD_EntrySettlement
                UNPSOA.AddDiscount   = 0
                UNPSOA.AddDiscountLC = 0
                UNPSOA.OCBalance     = UNPSOA.OCAmount - (UNPSOA.OCPaid + 
                                                          UNPSOA.AddDiscount).
      END.
      
      RUN ComputeOSAmt (no).
      FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC NO-LOCK NO-ERROR.
      ASSIGN LL_WORK = MAIN-BRW:REFRESH()
             LD_UserDiff  = 0
             LL_UserRates = no.
      ENABLE MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateLibelle MAIN-WIN 
PROCEDURE UpdateLibelle :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF UNPSOA.ReferCode <> "#ACC" THEN RETURN "".
   ASSIGN LC_TrnLibelle.
   IF LC_TrnLibelle = "" THEN
      LC_TrnLibelle = "Payment on A/c.".
   FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE UNPSOA THEN DO:
      ASSIGN UNPSOA.TrnLibelle = LC_TrnLibelle.
      FIND UNPSOA WHERE RECID(UNPSOA) = MAIN-REC NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-WIN 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LI_Error    AS INT    NO-UNDO.
DEF VAR LC_Error    AS CHAR   NO-UNDO.
DEF VAR LD_CashBal  AS DEC    NO-UNDO.

ASSIGN LI_Error = 0
       LC_Error = "".
DO WITH FRAME MAIN-FRAME:
   CASE LC_Mode:
        WHEN "1" THEN DO:        /* CASH */
             IF LI_AccPIN:VISIBLE OR
                LD_CheckAmt:VISIBLE THEN DO:
                RUN SetError ("Please Reset Settlement and Retry!").
                RETURN "ERROR".
             END.
             ASSIGN LC_Drawer.
             IF LC_Drawer = "" THEN DO:
                RUN SetError ("Missing Name!").
                RETURN "ERROR".
             END.
             ASSIGN LI_WORK = INTEGER(SUBSTR(STATIONS.CashGL_No,1,5) + LC_OPCurCode).
             RUN lib\CKGLD.p (INPUT-OUTPUT LI_WORK).
             ASSIGN LC_CashGLNo = STRING(LI_WORK,"99999999")
                    LC_OPCode   = (IF LL_WePay THEN "PC" ELSE "CC").
             FIND CHART WHERE CHART.GL_No = LC_CashGLNo NO-LOCK NO-ERROR.
             IF LD_Settlement <> 0 AND
                NOT AVAILABLE CHART THEN DO:
                RUN SetError ("Missing Cash G/L a/c: " + String(LC_CashGLNo,"99-999-99.9")).
                RETURN "ERROR".
             END.
             IF LL_WePay THEN DO:        /* Check for Funds Availablity */
                FIND LEDGER WHERE LEDGER.Fiscal_Year = GC_Fiscal
                              AND LEDGER.GL_No       = LC_CashGLNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE LEDGER THEN DO:
                   RUN SetError ("Missing Cash Ledger of a/c: " + String(LC_CashGLNo,"99-999-99.9")).
                   RETURN "ERROR".
                END.
                ASSIGN LD_CashBal = - (LEDGER.FC_Credit[14] - LEDGER.FC_Debit[14]).
                IF LD_CashBal < LD_Balance THEN DO:
                   MESSAGE "Insufficient Funds!" SKIP(1)
                           "on Hand: " + LC_OPCYDes-3 + " " +
                            Trim(String(LD_CashBal, ">>>,>>>,>>>,>>9.99<")) SKIP
                           "Paying: " + LC_OPCYDes-3 + " " +
                            Trim(String(LD_Balance, ">>>,>>>,>>>,>>9.99<")) SKIP(1)
                           "Short of: " + LC_OPCYDes-3 + " " +
                            Trim(String(LD_Balance - LD_CashBal, ">>>,>>>,>>>,>>9.99<")) SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                   RETURN "ERROR".                   
                END.
             END.
         END.
        WHEN "2" THEN DO:        /* CHECK */
             IF LL_WePay THEN DO:    /* We PAY */
                ASSIGN LI_AccPIN LI_AccSeq LI_OrderPIN LC_Drawer.
                IF LI_AccPIN = 0 OR
                   LI_AccSeq = 0 OR
                   (LI_OrderPIN = 0 AND LC_Drawer = "") THEN DO:
                   RUN SetError ("Missing Check Payment Data").
                   RETURN "ERROR".
                END.
                RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-PAYM}, LC_OPCurCode,
                                    OUTPUT LC_ChecksGLNo).
                IF RETURN-VALUE <> "" THEN RETURN "ERROR".
                /* Added in Amman */
                FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE CHART THEN DO:
                   RUN SetError ("Missing Check Payment G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9")).
                   RETURN "ERROR".
                END.
                FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_AccPIN
                                AND ACCOUNTS.PIN_Seq = LI_AccSeq NO-LOCK NO-ERROR.
                IF NOT AVAILABLE ACCOUNTS THEN DO:
                   MESSAGE "Account# Not Found!" SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                   RETURN "ERROR".
                END.
                IF ACCOUNTS.Acc_Status    OR
                   ACCOUNTS.Cur_Code <> LC_OPCurCode THEN DO:
                   MESSAGE "Invalid Account!" SKIP
                           IF ACCOUNTS.Acc_Status THEN "- Account is Stopped" ELSE "" SKIP
                           IF ACCOUNTS.Cur_Code <> LC_OPCurCode
                              THEN "- A/c Currency must be " + LC_OPCYDes
                              ELSE ""
                      VIEW-AS ALERT-BOX ERROR.
                   RETURN "ERROR".
                END.
             END.
             ELSE DO:               /* We COLLECT */
                ASSIGN LC_ChkNo    LC_Drawer  LD_ChkDate LI_BankNo 
                       LD_CheckAmt LD_CashAmt
                       LI_Drawee = LI_DraweeNo.
                       
                IF LC_ChkNo    = "" OR
                   LC_Drawer   = "" OR
                   LD_ChkDate  = ?  OR
                   LI_BankNo   = 0  OR
                   LI_Drawee   = 0  OR
                   LD_CheckAmt = 0  THEN DO:
                   RUN SetError ("Missing Collected Check Data").
                   RETURN "ERROR".
                END.
                IF LD_CheckAmt + LD_CashAmt <> LD_Balance THEN DO:
                   RUN SetError ("Invalid Check / Cash Amounts").
                   RETURN "ERROR".
                END.
                ASSIGN LI_WORK = INTEGER(SUBSTR(STATIONS.ChecksGL_No,1,5) + LC_OPCurCode).
                RUN lib\CKGLD.p (INPUT-OUTPUT LI_WORK).
                ASSIGN LC_ChecksGLNo = STRING(LI_WORK,"99999999").
                FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE CHART THEN DO:
                   RUN SetError ("Missing Checks on Hand G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9")).
                   RETURN "ERROR".
                END.
                IF LD_CashAmt <> 0 THEN DO:
                   ASSIGN LI_WORK = INTEGER(SUBSTR(STATIONS.CashGL_No,1,5) + LC_OPCurCode).
                   RUN lib\CKGLD.p (INPUT-OUTPUT LI_WORK).
                   ASSIGN LC_CashGLNo = STRING(LI_WORK,"99999999").
                   FIND CHART WHERE CHART.GL_No = LC_CashGLNo NO-LOCK NO-ERROR.
                   IF NOT AVAILABLE CHART THEN DO:
                      RUN SetError ("Missing Cash G/L a/c: " + String(LC_CashGLNo,"99-999-99.9")).
                      RETURN "ERROR".
                   END.
                END.
             END.
             ASSIGN LC_OPCode   = (IF LL_WePay THEN "PK" ELSE "CK").
         END.
        WHEN "3" THEN DO:        /* In Account */
             ASSIGN LI_AccPIN LI_AccSeq.
             IF LI_AccPIN = 0 OR
                LI_AccSeq = 0 THEN DO:
                RUN SetError ("Missing In A/c Settlement Data").
                RETURN "ERROR".
             END.
             /* Added in Amman */
             FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_AccPIN
                             AND ACCOUNTS.PIN_Seq = LI_AccSeq NO-LOCK NO-ERROR.
             IF NOT AVAILABLE ACCOUNTS THEN DO:
                MESSAGE "Account# Not Found!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF ACCOUNTS.Acc_Status    OR
                ACCOUNTS.Cur_Code <> LC_OPCurCode THEN DO:
                MESSAGE "Invalid Account!" SKIP
                        IF ACCOUNTS.Acc_Status THEN "- Account is Stopped" ELSE "" SKIP
                        IF ACCOUNTS.Cur_Code <> LC_OPCurCode
                           THEN "- A/c Currency must be " + LC_OPCYDes
                           ELSE ""
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF LC_Drawer:VISIBLE AND B-PERSONS.Gender = "B" AND LC_Drawer = "" THEN DO:
                RUN SetError ("Settlement Reference is Mandatory").
                RETURN "ERROR".
             END.
             ASSIGN LC_OPCode   = (IF LL_WePay THEN "PA" ELSE "CA").
         END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidatePIN MAIN-WIN 
PROCEDURE ValidatePIN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  FIND B-PERSONS WHERE B-PERSONS.PIN = LI_AccPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE B-PERSONS THEN DO:
     MESSAGE "Invalid Account PIN" SKIP(1)
             "Press F1 for Help"
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  
  IF LL_WePay THEN DO:
     IF LC_Mode = "2" THEN DO:
        ASSIGN LC_Drawer:LABEL = "Order of".
        IF B-PERSONS.Gender <> "B" THEN DO:
           MESSAGE "You must Enter a Bank PIN No." SKIP(1)
                   "        Press F1 for Help"
              VIEW-AS ALERT-BOX ERROR.
           RETURN "ERROR".
        END.
     END.
     ELSE DO:
        IF B-PERSONS.Gender = "B" THEN DO:
           ASSIGN LC_Drawer:LABEL = "Refer"
                  LC_Drawer:HELP = "Enter Bank Reference"
                  LD_CashAmt = 0
                  LD_CashAmt:LABEL = "Charges/" + LC_OPCYDes
                  LD_CashAmt:HELP = "Enter any Bank Charges in " + LC_OPCYDes.
           DISPLAY LD_CashAmt WITH FRAME MAIN-FRAME.
           ENABLE  LD_CashAmt WITH FRAME MAIN-FRAME.
        END.
        ELSE DO:
           ASSIGN LC_Drawer:LABEL = "Libelle"
                  LC_Drawer:HELP = "Leave Empty for Standard Libelle, Enter Libelle to change Standard".
           HIDE LD_CashAmt IN FRAME MAIN-FRAME.
        END.
        ASSIGN LC_Drawer = ""
               LC_Drawer:SENSITIVE = yes.
        DISPLAY LC_Drawer WITH FRAME MAIN-FRAME.
     END.
  END.
  ELSE DO:
     IF LC_Mode = "3" THEN DO:
        IF B-PERSONS.Gender = "B" THEN DO:
           ASSIGN LC_Drawer:LABEL = "Refer"
                  LC_Drawer:HELP = "Enter Bank Reference"
                  LD_CashAmt = 0
                  LD_CashAmt:LABEL = "Charges/" + LC_OPCYDes
                  LD_CashAmt:HELP = "Enter any Bank Charges in " + LC_OPCYDes.
           DISPLAY LD_CashAmt WITH FRAME MAIN-FRAME.
           ENABLE  LD_CashAmt WITH FRAME MAIN-FRAME.
        END.
        ELSE DO:
           ASSIGN LC_Drawer:LABEL = "Libelle"
                  LC_Drawer:HELP = "Leave Empty for Standard Libelle, Enter Libelle to change Standard".
           HIDE LD_CashAmt IN FRAME MAIN-FRAME.
        END.
        ASSIGN LC_Drawer = ""
               LC_Drawer:SENSITIVE = yes.
        DISPLAY LC_Drawer WITH FRAME MAIN-FRAME.
     END.
  END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewRecord MAIN-WIN 
PROCEDURE ViewRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE UNPSOA THEN RETURN "".
   ASSIGN i = LOOKUP(UNPSOA.ReferCode, LC_URefCodes)
          LC_Work = ENTRY(i, LC_URefRun).
   IF LC_Work <> "" THEN DO:
      RUN VALUE(LC_Work) (SUBSTR(UNPSOA.Col_Code,2), UNPSOA.SerialNo).
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

