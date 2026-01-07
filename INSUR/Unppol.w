&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-UNPAID FOR UNPAID.
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\UnpPol.w
 Description: Payment Frequency and Mode of POLCOM
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           UNPPOL
&SCOPED-DEFINE MAIN-TABLE       UNPAID
&SCOPED-DEFINE WHERE-CLAUSE     WHERE UNPAID.Prm_Status = LC_Status AND UNPAID.Product = LC_Product ~
 AND UNPAID.Policy_No = LI_PolicyNo NO-LOCK, EACH CURRENCY OF UNPAID NO-LOCK
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          OpenQuery 
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PC_Product  AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  PI_PolicyNo AS INT           NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR PC_Product   AS CHAR NO-UNDO.
 DEF VAR PI_PolicyNo  AS INT  NO-UNDO.
 FIND LAST POLCOM where polcom.rec_type = "1" 
             USE-INDEX POLSERNO NO-LOCK NO-ERROR.
 IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".
 ASSIGN PC_Product  = "MFA"
        PI_PolicyNo = 449306.
&ENDIF

DEF VAR P_Action     AS CHAR INIT "View" NO-UNDO.
DEF VAR LC_LocalCY   AS CHAR             NO-UNDO.
DEF VAR LC_CurShort  AS CHAR             NO-UNDO.

DEF VAR LC_FileName AS CHAR  NO-UNDO.
DEF VAR LC_Program  AS CHAR  NO-UNDO.
DEF VAR LR_RecID    AS RECID NO-UNDO.
DEF VAR LL_CanChangeCom  AS LOG  NO-UNDO.
DEF VAR LL_CanChangeCol  AS LOG  NO-UNDO.
DEF VAR LC_NewColCode    AS CHAR NO-UNDO.

DEF VAR LC_EndNo     AS CHAR NO-UNDO.
DEF VAR LC_ClaimNo   AS CHAR NO-UNDO.
DEF VAR LC_InvoiceNo AS CHAR NO-UNDO.
DEF VAR cNotes       AS CHAR NO-UNDO.
DEF VAR cStatus      AS CHAR NO-UNDO.
DEF VAR cPHolder     AS CHAR NO-UNDO.
DEF VAR LD_Discount  AS DEC  NO-UNDO.
DEF VAR LD_TotOutst  AS DEC  NO-UNDO.
DEF VAR LR_SavedRecID AS RECID NO-UNDO.
DEF VAR LL_RSPLicensed AS LOG NO-UNDO.

DEF VAR cFileName    AS CHAR NO-UNDO.
DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.
DEF VAR LC_UNITLNK    AS CHAR NO-UNDO.
DEF STREAM X-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME UNPAID-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES UNPAID CURRENCY

/* Definitions for BROWSE UNPAID-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-UNPAID-BRW UNPAID.ReferCode ~
CURRENCY.Cur_Short UNPAID.TotalFC ~
(UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) ~
UNPAID.UnclearedFC 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNPAID-BRW 
&Scoped-define QUERY-STRING-UNPAID-BRW FOR EACH UNPAID ~
      WHERE UNPAID.Prm_Status = LC_Status ~
 AND UNPAID.Product = LC_Product ~
 AND UNPAID.Policy_No = LI_PolicyNo NO-LOCK, ~
      EACH CURRENCY OF UNPAID NO-LOCK ~
    BY UNPAID.DueDate
&Scoped-define OPEN-QUERY-UNPAID-BRW OPEN QUERY UNPAID-BRW FOR EACH UNPAID ~
      WHERE UNPAID.Prm_Status = LC_Status ~
 AND UNPAID.Product = LC_Product ~
 AND UNPAID.Policy_No = LI_PolicyNo NO-LOCK, ~
      EACH CURRENCY OF UNPAID NO-LOCK ~
    BY UNPAID.DueDate.
&Scoped-define TABLES-IN-QUERY-UNPAID-BRW UNPAID CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-UNPAID-BRW UNPAID
&Scoped-define SECOND-TABLE-IN-QUERY-UNPAID-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-UNPAID-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Reports B_Done LC_Status UNPAID-BRW ~
Bn_Receipt Bn_Discount Bn_Subscription Bn_Payments Bn_Collector Bn_TotOuts 
&Scoped-Define DISPLAYED-FIELDS UNPAID.SerialNo CURRENCY.Cur_Short ~
UNPAID.TotalFC UNPAID.Discount UNPAID.PaidFC UNPAID.UnclearedFC ~
UNPAID.PaidDate UNPAID.DueDate UNPAID.PIN UNPAID.Agt_Code ~
UNPAID.CollectorCode UNPAID.Col_Code 
&Scoped-define DISPLAYED-TABLES UNPAID CURRENCY
&Scoped-define FIRST-DISPLAYED-TABLE UNPAID
&Scoped-define SECOND-DISPLAYED-TABLE CURRENCY
&Scoped-Define DISPLAYED-OBJECTS LC_Status LC_RecordType LC_Product ~
LI_PolicyNo LC_PolicyStatus LI_PIN LC_PINName LI_InsPIN LC_InsName ~
LD_Outstanding LI_DaysLate LC_PayerName LC_AgtName LC_CollectorName ~
LC_ColName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,LinkFields,List-6                        */
&Scoped-define List-1 RECT-2 Bn_Receipt LC_RecordType Bn_Discount ~
Bn_Subscription Bn_ChangeCom Bn_Payments Bn_Collector Bn_TotOuts ~
UNPAID.SerialNo CURRENCY.Cur_Short UNPAID.TotalFC UNPAID.Discount ~
UNPAID.PaidFC UNPAID.UnclearedFC LD_Outstanding UNPAID.PaidDate ~
UNPAID.DueDate LI_DaysLate UNPAID.PIN LC_PayerName UNPAID.Agt_Code ~
LC_AgtName UNPAID.CollectorCode LC_CollectorName UNPAID.Col_Code LC_ColName 
&Scoped-define LinkFields Bn_LinkDetails cLinkDesc 
&Scoped-define List-6 SUBFYL.Inception SUBFYL.Expiry LD_ComRate LD_ComAmt ~
LD_IntComRate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_CancelBst 
     LABEL "Cancel Booster Receipt":L 
     SIZE 38 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ChangeCom 
     LABEL "Commission":L 
     SIZE 21 BY 1.14 TOOLTIP "Change Commission"
     FONT 4.

DEFINE BUTTON Bn_Collector 
     LABEL "Collector":L 
     SIZE 21 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Discount 
     LABEL "Apply &Discount":L 
     SIZE 21 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_LinkDetails 
     LABEL "View Details ..." 
     SIZE 17.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Payments 
     LABEL "Show &Payments":L 
     SIZE 21 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Receipt 
     LABEL "Print Receipt":L 
     SIZE 19.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reschedule 
     LABEL "Reschedule Payment..." 
     SIZE 43.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reset 
     LABEL "Reset Query" 
     SIZE 14.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Subscription 
     LABEL "&Subscriptions":L 
     SIZE 21 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_TotOuts 
     LABEL "&Total Outstanding" 
     SIZE 21 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE cLinkDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Note" 
      VIEW-AS TEXT 
     SIZE 33.8 BY .76
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 52.4 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CollectorName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 52.4 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ColName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 52.4 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64.8 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PayerName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 52.4 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64.8 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolicyStatus AS CHARACTER FORMAT " X(256)":U 
     LABEL "Current Status" 
      VIEW-AS TEXT 
     SIZE 34.4 BY .76 TOOLTIP "Current Policy Status"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy No" 
      VIEW-AS TEXT 
     SIZE 8.2 BY .76
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_RecordType AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 43 BY 1.14
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_ComAmt AS DECIMAL FORMAT " ->>>,>>>,>>9.99<":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19.8 BY .76
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Com" 
      VIEW-AS TEXT 
     SIZE 13.4 BY .76
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_IntComRate AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Introd" 
      VIEW-AS TEXT 
     SIZE 11.8 BY .76 TOOLTIP "Introducer % (Com.Amount)"
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Outstanding AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "O/standing" 
      VIEW-AS TEXT 
     SIZE 23 BY .76
     BGCOLOR 0 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_DaysLate AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "Late" 
      VIEW-AS TEXT 
     SIZE 15 BY .62 TOOLTIP "#Days late"
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .76
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .76
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PolicyNo AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 14 BY .76
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER INITIAL "U" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Unpaid", "U",
"&Waiting", "W",
"&Paid", "P",
"&Cancelled", "C"
     SIZE 13.4 BY 3.86 TOOLTIP "Select Option"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21 BY 1.57.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44.6 BY 12.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.2 BY 4.57.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY UNPAID-BRW FOR 
      UNPAID, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNPAID-BRW MAIN-WIN _STRUCTURED
  QUERY UNPAID-BRW NO-LOCK DISPLAY
      UNPAID.ReferCode COLUMN-LABEL "Refer" FORMAT "X(8)":U COLUMN-FGCOLOR 4
      CURRENCY.Cur_Short COLUMN-LABEL " C / y" FORMAT "X(7)":U
      UNPAID.TotalFC COLUMN-LABEL "Total Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
      (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) COLUMN-LABEL "Unpaid Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
      UNPAID.UnclearedFC COLUMN-LABEL "Uncleared Amt" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 80.6 BY 12.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Reports AT ROW 1.38 COL 116.2 HELP
          "Reports"
     B_Done AT ROW 1.38 COL 121.8 HELP
          "Done"
     LC_Status AT ROW 1.71 COL 93.2 HELP
          "Select Status" NO-LABEL
     UNPAID-BRW AT ROW 4 COL 2 HELP
          "Available Records"
     Bn_Receipt AT ROW 4.52 COL 107.8 HELP
          "Print Premium Receipt"
     LC_RecordType AT ROW 5.91 COL 82.4 COLON-ALIGNED NO-LABEL
     Bn_CancelBst AT ROW 16.33 COL 86.6 HELP
          "Cancel Booster Receipt"
     Bn_Discount AT ROW 17.76 COL 84.2 HELP
          "Apply / Show Discount"
     Bn_Subscription AT ROW 17.76 COL 106.4 HELP
          "Show Policy Subscriptions"
     Bn_ChangeCom AT ROW 19 COL 84.2 HELP
          "Change Commissions"
     Bn_Payments AT ROW 19 COL 106.4 HELP
          "Show Payments Details"
     Bn_Collector AT ROW 20.24 COL 84.2 HELP
          "Change Collector Code"
     Bn_TotOuts AT ROW 20.24 COL 106.4 HELP
          "Outstanding By Policy"
     Bn_LinkDetails AT ROW 21.48 COL 50.6 HELP
          "Show Details"
     Bn_Reset AT ROW 21.48 COL 68.2 HELP
          "Reset Query"
     Bn_Reschedule AT ROW 21.48 COL 84.2 HELP
          "Reschedule Payment"
     LC_Product AT ROW 1.19 COL 10.8 COLON-ALIGNED
     LI_PolicyNo AT ROW 1.19 COL 19.8 COLON-ALIGNED NO-LABEL
     LC_PolicyStatus AT ROW 1.19 COL 55 COLON-ALIGNED
     LI_PIN AT ROW 2.05 COL 10.8 COLON-ALIGNED
     LC_PINName AT ROW 2.05 COL 26.4 NO-LABEL
     LI_InsPIN AT ROW 2.91 COL 10.8 COLON-ALIGNED
     LC_InsName AT ROW 2.91 COL 26.4 NO-LABEL
     UNPAID.SerialNo AT ROW 7.14 COL 101.8 COLON-ALIGNED
          LABEL "s/n" FORMAT "->>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 16 BY .62
          FGCOLOR 7 
     CURRENCY.Cur_Short AT ROW 7.95 COL 101.8 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 23 BY .76
          BGCOLOR 0 FGCOLOR 15 
     UNPAID.TotalFC AT ROW 8.71 COL 101.8 COLON-ALIGNED
          LABEL "Total due" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .76
          BGCOLOR 0 FGCOLOR 14 
     UNPAID.Discount AT ROW 9.48 COL 101.8 COLON-ALIGNED
          LABEL "Discount" FORMAT " ->>>,>>>,>>9.99"
           VIEW-AS TEXT 
          SIZE 23 BY .76
          BGCOLOR 0 FGCOLOR 14 
     UNPAID.PaidFC AT ROW 10.24 COL 101.8 COLON-ALIGNED
          LABEL "Paid" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .76
          BGCOLOR 0 FGCOLOR 14 
     UNPAID.UnclearedFC AT ROW 11 COL 101.8 COLON-ALIGNED
          LABEL "Uncleared" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .76
          BGCOLOR 0 FGCOLOR 14 
     LD_Outstanding AT ROW 11.76 COL 101.8 COLON-ALIGNED
     UNPAID.PaidDate AT ROW 12.57 COL 101.8 COLON-ALIGNED
          LABEL "Paid on"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 1 
     UNPAID.DueDate AT ROW 13.29 COL 101.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 1 
     LI_DaysLate AT ROW 14.05 COL 101.8 COLON-ALIGNED
     SUBFYL.Inception AT ROW 14.71 COL 101.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 4 
     SUBFYL.Expiry AT ROW 15.33 COL 101.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 4 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127.4 BY 21.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     UNPAID.PIN AT ROW 17.14 COL 14.2 COLON-ALIGNED
          LABEL "Payer" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13.4 BY .76
          BGCOLOR 7 FGCOLOR 14 
     LC_PayerName AT ROW 17.14 COL 30.2 NO-LABEL
     UNPAID.Agt_Code AT ROW 18 COL 14.2 COLON-ALIGNED FORMAT " x(4)"
           VIEW-AS TEXT 
          SIZE 13.4 BY .76
          BGCOLOR 7 FGCOLOR 14 
     LC_AgtName AT ROW 18 COL 30.2 NO-LABEL
     LD_ComRate AT ROW 18.86 COL 14.2 COLON-ALIGNED
     LD_ComAmt AT ROW 18.86 COL 28.2 COLON-ALIGNED NO-LABEL
     LD_IntComRate AT ROW 18.86 COL 68.8 COLON-ALIGNED
     UNPAID.CollectorCode AT ROW 19.76 COL 14.2 COLON-ALIGNED FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 13.4 BY .76
          BGCOLOR 7 FGCOLOR 14 
     LC_CollectorName AT ROW 19.76 COL 30.2 NO-LABEL
     UNPAID.Col_Code AT ROW 20.57 COL 14.2 COLON-ALIGNED
          LABEL "Dispatcher" FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 13.4 BY .76
          BGCOLOR 7 FGCOLOR 14 
     LC_ColName AT ROW 20.57 COL 30.2 NO-LABEL
     cLinkDesc AT ROW 21.67 COL 14.2 COLON-ALIGNED
     RECT-1 AT ROW 1.24 COL 107
     RECT-74 AT ROW 1.24 COL 92.2
     RECT-2 AT ROW 5.71 COL 83.4
     " Show" VIEW-AS TEXT
          SIZE 7 BY .67 AT ROW 1 COL 93.2
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127.4 BY 21.86
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-UNPAID B "?" ? ims UNPAID
      TABLE: T-SUBFYL T "NEW SHARED" NO-UNDO ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Unpaid by Policy"
         COLUMN             = 25.4
         ROW                = 4.38
         HEIGHT             = 21.86
         WIDTH              = 127.4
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
/* BROWSE-TAB UNPAID-BRW LC_Status MAIN-FRAME */
/* SETTINGS FOR FILL-IN UNPAID.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR BUTTON Bn_CancelBst IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_CancelBst:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_ChangeCom IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON Bn_Collector IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_Discount IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_LinkDetails IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_LinkDetails:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Payments IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_Receipt IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_Reschedule IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Reschedule:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reset IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Reset:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Subscription IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_TotOuts IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN cLinkDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cLinkDesc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.CollectorCode IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPAID.Col_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN UNPAID.Discount IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.DueDate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       SUBFYL.Expiry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       SUBFYL.Inception:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_CollectorName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_ColName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_InsName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PayerName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PolicyStatus IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RecordType IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ComAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_ComAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_ComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_IntComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_IntComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Outstanding IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_DaysLate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PolicyNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNPAID.PaidDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN UNPAID.PaidFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNPAID.SerialNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.TotalFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.UnclearedFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNPAID-BRW
/* Query rebuild information for BROWSE UNPAID-BRW
     _TblList          = "ims.UNPAID,ims.CURRENCY OF ims.UNPAID"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.UNPAID.DueDate|yes"
     _Where[1]         = "UNPAID.Prm_Status = LC_Status
 AND UNPAID.Product = LC_Product
 AND UNPAID.Policy_No = LI_PolicyNo"
     _FldNameList[1]   > ims.UNPAID.ReferCode
"UNPAID.ReferCode" "Refer" "X(8)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.UNPAID.TotalFC
"UNPAID.TotalFC" "Total Amount" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC)" "Unpaid Amount" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.UNPAID.UnclearedFC
"UNPAID.UnclearedFC" "Uncleared Amt" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE UNPAID-BRW */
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


&Scoped-define SELF-NAME Bn_CancelBst
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CancelBst MAIN-WIN
ON CHOOSE OF Bn_CancelBst IN FRAME MAIN-FRAME /* Cancel Booster Receipt */
DO:
   IF AVAILABLE unpaid THEN DO:
       /*
      IF unpaid.prm_status <> "U" OR
           UNPAID.UnclearedFC <> 0 OR UNPAID.PaidFC <> 0 THEN DO:
           MESSAGE "To cancel Booster receipt it should be totally unpaid !".
           RETURN NO-APPLY.
      END.
      
      */
       IF LOOKUP(Unpaid.Prm_Status,"U,W") = 0 THEN DO:
          MESSAGE "You can only cancel a fully unpaid booster record".
          RETURN NO-APPLY.
      END.
      

      /*IF UNPAID.UnclearedFC <> 0 
          OR (unpaid.prm_status = "U" AND UNPAID.PaidFC <> 0) THEN DO:
           MESSAGE "To cancel Booster receipt it should be totally unpaid or totally paid!".
           RETURN NO-APPLY.
      END.*/
      
     /* FIND alpsubs WHERE alpsubs.refercode = unpaid.refercode 
                     AND alpsubs.serialno  = unpaid.serialno NO-LOCK NO-ERROR.
      IF NOT AVAILABLE alpsubs OR alpsubs.Issu_Type <> "I" THEN DO:
          MESSAGE "You can only Cancel a Booster receipt!".
          RETURN NO-APPLY.
      END. */
      
       IF (Unpaid.Prm_Status = "U" AND Unpaid.PaidFC <> 0) OR 
          (Unpaid.Prm_Status = "W" AND Unpaid.Sent <> "") THEN DO:
         
           /* -FBA- on 22.08.2007 */
           IF (Unpaid.Prm_Status = "U" AND Unpaid.PaidFC <> 0) THEN
                MESSAGE "To cancel Booster receipt it should be totally unpaid !"
                        VIEW-AS ALERT-BOX ERROR.
           ELSE MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
                        "Booster receipt Still waiting for collection feedback" SKIP
                        "Cancellation is Not Possible!" SKIP(1)
                        VIEW-AS ALERT-BOX ERROR.

           RETURN NO-APPLY.
       END.

      RUN insur\prod\alpgetstr.p(polcom.product,polcom.Str_No,"UnitLnkPlan",polcom.cur_code,OUTPUT LC_UNITLNK).  
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      
      IF LC_UNITLNK = "NO" OR (LC_UNITLNK = "YES" AND  lookup(unpaid.prm_status,"U,W") > 0)  THEN DO:
            LL_Work = no.
            MESSAGE "Are you sure you want to Cancel this booster Receipt ?" 
                     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                     TITLE "Cancel Booster Receipt ..."
            UPDATE LL_Work.
            IF LL_Work THEN DO: 
               RUN cancelreceipt(BUFFER unpaid).
            END.
      END.
      ELSE DO: /* UNIT LINKED PRODUCT + BOOSTER PAID */
          MESSAGE "Paid Booster Cancellation of Unit Linked Product Not Yet Implemented!"
              VIEW-AS ALERT-BOX INFORMATION.
      END.
      
   END.
   APPLY "VALUE-CHANGED" TO LC_STATUS.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
   APPLY "ENTRY" TO UNPAID-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ChangeCom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ChangeCom MAIN-WIN
ON CHOOSE OF Bn_ChangeCom IN FRAME MAIN-FRAME /* Commission */
DO:
   RUN ChangeCommission.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Collector
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Collector MAIN-WIN
ON CHOOSE OF Bn_Collector IN FRAME MAIN-FRAME /* Collector */
DO:
   RUN SelectCollector.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO UNPAID-BRW.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Discount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Discount MAIN-WIN
ON CHOOSE OF Bn_Discount IN FRAME MAIN-FRAME /* Apply Discount */
DO:
   ASSIGN LC_Work = (IF UNPAID.Prm_Status = "U" 
                        THEN "U" 
                        ELSE "D").
   RUN acc\PrmDisc.w (UNPAID.SerialNo, LC_Work, OUTPUT LL_Work).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LL_Work = UNPAID-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
   APPLY "ENTRY" TO UNPAID-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LinkDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LinkDetails MAIN-WIN
ON CHOOSE OF Bn_LinkDetails IN FRAME MAIN-FRAME /* View Details ... */
DO:
   RUN ShowLinks.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Payments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Payments MAIN-WIN
ON CHOOSE OF Bn_Payments IN FRAME MAIN-FRAME /* Show Payments */
DO:
   RUN acc\settlDet.w (BUFFER UNPAID).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Receipt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Receipt MAIN-WIN
ON CHOOSE OF Bn_Receipt IN FRAME MAIN-FRAME /* Print Receipt */
DO:
   RUN PrintReceipt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reschedule
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reschedule MAIN-WIN
ON CHOOSE OF Bn_Reschedule IN FRAME MAIN-FRAME /* Reschedule Payment... */
DO:
   RUN ReschedulePayment.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reset MAIN-WIN
ON CHOOSE OF Bn_Reset IN FRAME MAIN-FRAME /* Reset Query */
DO:
   RUN ResetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Subscription
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Subscription MAIN-WIN
ON CHOOSE OF Bn_Subscription IN FRAME MAIN-FRAME /* Subscriptions */
DO:
   RUN acc\subfyl.w (RECID(POLCOM), MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_TotOuts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TotOuts MAIN-WIN
ON CHOOSE OF Bn_TotOuts IN FRAME MAIN-FRAME /* Total Outstanding */
DO:
  run TotalOutsByPOlicy.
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


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN ExportToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Status MAIN-WIN
ON VALUE-CHANGED OF LC_Status IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNPAID-BRW
&Scoped-define SELF-NAME UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPAID-BRW MAIN-WIN
ON END OF UNPAID-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPAID-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF UNPAID-BRW IN FRAME MAIN-FRAME
DO:
   IF GL_Develop AND
      AVAILABLE UNPAID THEN DO:
      RUN insur\U-Unpaid.w (BUFFER UNPAID).
      UNPAID-BRW:REFRESH().
      APPLY "VALUE-CHANGED" TO UNPAID-BRW.
      APPLY "ENTRY" TO UNPAID-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPAID-BRW MAIN-WIN
ON VALUE-CHANGED OF UNPAID-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE UNPAID THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LD_Outstanding = UNPAID.TotalFC - UNPAID.PaidFC - 
                              (UNPAID.Discount + UNPAID.AddDiscountFC)
             Bn_Payments:SENSITIVE = (UNPAID.PaidFC <> 0)
             Bn_Receipt:SENSITIVE  = (ENTRY(1,Bn_Discount:PRIVATE-DATA) = "1")
                                     AND (UNPAID.Prm_Status = "P")
                                     AND (UNPAID.ReferCode = "POL#" OR
                                          UNPAID.ReferCode = "REF#")
             Bn_Discount:SENSITIVE = UNPAID.ReferCode = "POL#" AND
                                     (ENTRY(1,Bn_Discount:PRIVATE-DATA) = "1")
             LI_DaysLate                = (IF UNPAID.Prm_Status = "U"
                                              THEN TODAY - UNPAID.DueDate
                                              ELSE UNPAID.PaidDate - UNPAID.DueDate)
             LI_DaysLate = (IF LI_DaysLate < 0 THEN 0 ELSE LI_DaysLate).

      IF UNPAID.LinkReferCode <> "" THEN DO:
         IF UNPAID.ReferCode = UNPAID.LinkReferCode AND
            UNPAID.ReferCode <> "OPF#" AND
            UNPAID.SerialNo  = UNPAID.LinkSerialNo THEN
            ASSIGN cLinkDesc = "Rescheduled Payment..."
                   Bn_LinkDetails:LABEL = "View Details...".
         ELSE
            ASSIGN cLinkDesc = "Linked to: " + UNPAID.LinkReferCode + "/" + TRIM(STRING(UNPAID.LinkSerialNo,">>>,>>>,>>9"))
                   Bn_LinkDetails:LABEL = "View Link...".
         DISPLAY {&LinkFields}.
         ENABLE Bn_LinkDetails.
      END.
      ELSE DO:
         IF UNPAID.ReferCode = "OPF#" THEN DO:
            DISPLAY Bn_LinkDetails.
            HIDE cLinkDesc.
            ENABLE Bn_LinkDetails.
         END.
         ELSE DO:
            HIDE {&LinkFields}.
         END.
      END.
      IF LL_RSPLicensed THEN DO:
         Bn_Reschedule:SENSITIVE = (UNPAID.Prm_Status = "U") AND
                                   (UNPAID.UnclearedFC = 0) AND
                                   (LD_Outstanding <> 0).
      END.
      RUN lib\GetPName.p (UNPAID.PIN, no, OUTPUT LC_PayerName).
      RUN lib\GetAName.p (UNPAID.Agt_Code, ?, OUTPUT LC_AgtName).
      RUN lib\GetColct.p (UNPAID.Col_Code, ?, OUTPUT LC_ColName).
      RUN lib\GetColct.p (UNPAID.CollectorCode, ?, OUTPUT LC_CollectorName).
      RUN lib\GetFull.p  ("_UNPAID-REFER-CODE", UNPAID.ReferCode, "0", no,
                          OUTPUT LC_RecordType).
      DISPLAY {&LIST-1}.
      IF SUBSTR(UNPAID.CollectorCode,1,1) = "%" AND
         SUBSTR(UNPAID.CollectorCode,2)   = UNPAID.Agt_Code THEN
         ASSIGN UNPAID.CollectorCode:SCREEN-VALUE = "Agent" /* UNPAID.Agt_Code */
                LC_CollectorName:SCREEN-VALUE      = LC_AgtName.
      IF SUBSTR(UNPAID.Col_Code,1,1) = "%" AND
         SUBSTR(UNPAID.Col_Code,2)   = UNPAID.Agt_Code THEN
         ASSIGN UNPAID.Col_Code:SCREEN-VALUE = "Agent" /* UNPAID.Agt_Code */
                LC_ColName:SCREEN-VALUE      = LC_AgtName.
      IF UNPAID.Col_Code = "" THEN 
         ASSIGN UNPAID.Col_Code:SCREEN-VALUE = "" /* UNPAID.Agt_Code */
                LC_ColName:SCREEN-VALUE      = LC_AgtName.
      IF LOOKUP(UNPAID.ReferCode,"POL#,REF#") > 0 THEN DO:
         FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
         IF AVAILABLE SUBFYL THEN DO:
            ASSIGN LD_ComRate    = SUBFYL.Com_Rate 
                   LD_IntComRate = SUBFYL.IntrodComRate
/*                    LD_ComAmt     = ROUND(SUBFYL.FC_Net * LD_ComRate / 100, 2)  */
                   Bn_Collector:SENSITIVE = INDEX("UW",UNPAID.Prm_Status) > 0 AND
                                            LL_CanChangeCol
                   Bn_ChangeCom:SENSITIVE = SUBFYL.FC_Net <> 0 AND 
                                            INDEX("UW",UNPAID.Prm_Status) > 0 AND
                                            LL_CanChangeCom.
            CASE POLCOM.Com_Type:
                WHEN "" THEN  
                    LD_ComAmt = ROUND(SUBFYL.FC_Net * LD_ComRate / 100, 2).
                WHEN "1" THEN
                    LD_ComAmt = ROUND((SUBFYL.FC_Net + SUBFYL.FC_Charges) * LD_ComRate / 100, 2).
                WHEN "2" THEN
                    LD_ComAmt = ROUND((SUBFYL.FC_Net + SUBFYL.FC_Charges + SUBFYL.FC_Cost) * LD_ComRate / 100, 2).
                WHEN "3" THEN
                    LD_ComAmt = ROUND(SUBFYL.FC_Total * LD_ComRate / 100, 2).
            END CASE.

            /* Added by A.J. on 31/10/2003 */
            FIND PRODUCT WHERE PRODUCT.PRODUCT = SUBFYL.PRODUCT NO-LOCK NO-ERROR. 
            ASSIGN Bn_ChangeCom:SENSITIVE = Bn_ChangeCom:SENSITIVE AND NOT product.alproduct.
            IF PRODUCT.ALPRODUCT THEN DO:
                RUN insur\cmpcom.p(BUFFER subfyl, OUTPUT LD_ComRate, OUTPUT LD_ComAmt).
            END.
            
            /**/
            
            /* raffi jan 26 06 */
            IF LC_Status= "U" AND product.alproduct THEN  ASSIGN  LD_ComRate      = 0
                                                                  LD_IntComRate   = 0
                                                                  LD_ComAmt       = 0. 
            /* end Raffi */
            
            DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
            IF SUBFYL.Endors_No = 0 THEN
               LC_RecordType:SCREEN-VALUE = "First " + LC_RecordType.
            ELSE
               LC_RecordType:SCREEN-VALUE = LC_RecordType + " E# " + TRIM(STRING(SUBFYL.Endors_No)).
         END.
      END.
      ELSE DO:
         HIDE {&LIST-6} IN FRAME MAIN-FRAME.
         DISABLE Bn_ChangeCom Bn_Collector WITH FRAME MAIN-FRAME.
      END.
      /* REQUEST#10176*/
      ASSIGN Bn_CancelBst:VISIBLE   = NO
             Bn_CancelBst:SENSITIVE = NO.
      FIND alpsubs WHERE alpsubs.refercode = unpaid.refercode 
                     AND alpsubs.serialno  = unpaid.serialno NO-LOCK NO-ERROR.
      IF NOT AVAILABLE alpsubs OR alpsubs.Issu_Type <> "I" OR LOOKUP(Unpaid.Prm_Status,"U,W") = 0 THEN DO:
         ASSIGN Bn_CancelBst:VISIBLE = NO.
      END.
      ELSE ASSIGN Bn_CancelBst:VISIBLE   = GL_DEVELOP
                  Bn_CancelBst:SENSITIVE = GL_DEVELOP.


      RUN UpdMedBtn.
   END.
   ELSE DO:
      HIDE {&LIST-1} {&LIST-6} Bn_Reschedule cLinkDesc Bn_LinkDetails.
      ASSIGN Bn_Discount:SENSITIVE = no
             Bn_Receipt:SENSITIVE  = no
             Bn_ChangeCom:SENSITIVE  = no
             Bn_Collector:SENSITIVE  = no
             Bn_CancelBst:VISIBLE    = NO
             Bn_CancelBst:SENSITIVE  = NO.
   END.
   

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-WIN 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("acc\reports\UnpPOL.xls", GL_Develop)
          cXLSFile    = GC_Dir + "UnpPOL.xls"
          cXLSCaption = "Policy Unpaid List as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE cancelreceipt MAIN-WIN 
PROCEDURE cancelreceipt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE PARAMETER BUFFER UNPAID FOR UNPAID.
DEFINE VARIABLE LC_Program AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LC_PRDSTR AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LI_PRD_NO AS INTEGER    NO-UNDO.
DEFINE VARIABLE LL_Work AS LOGICAL    NO-UNDO.

cancel-UNPAID:
DO TRANSACTION 
   ON ERROR  UNDO cancel-UNPAID, RETURN "ERROR"
   ON ENDKEY UNDO cancel-UNPAID, RETURN "ERROR"
   ON QUIT   UNDO cancel-UNPAID, RETURN "ERROR"
   ON STOP   UNDO cancel-UNPAID, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
      FIND b-unpaid WHERE RECID(b-unpaid) = RECID(unpaid) EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAIL b-unpaid THEN DO:
          MESSAGE "Unpaid record locked by another user! please try later".
          UNDO cancel-UNPAID, RETURN "ERROR".
      END.
      IF (b-UNPAID.Prm_Status = "U" OR
         (POLCOM.AgencyNo > 100 AND B-UNPAID.Prm_Status = "W")) THEN DO:
          IF POLCOM.AgencyNo > 100 AND 
             b-UNPAID.Prm_Status = "W" THEN DO:
             ASSIGN b-UNPAID.UnclearedFC = 0
                    b-UNPAID.UnclearedLC = 0
                    b-UNPAID.PaidFC = 0
                    b-UNPAID.PaidLC = 0.
          END.
      END.
      ASSIGN B-UNPAID.PRM_STATUS = "C"
             B-UNPAID.PaidDate   = TODAY.



      /*FIND subfyl WHERE subfyl.sub_serno = b-unpaid.serialno EXCLUSIVE NO-WAIT NO-ERROR.
      IF AVAIL subfyl THEN DO:
          ASSIGN SUBFYL.Sub_Status = "C".
      END.*/

      FIND ALPSUBS WHERE ALPSUBS.REFERCODE = B-UNPAID.REFERCODE
                     AND ALPSUBS.SERIALNO  = B-UNPAID.SERIALNO EXCLUSIVE NO-WAIT NO-ERROR.
      IF AVAIL ALPSUBS THEN ASSIGN ALPSUBS.Sub_Status = "C"
                                   ALPSUBS.Cr_acc_done  = YES.

      /*RUN CancelOrder.*/
      FIND PRODUCT WHERE PRODUCT.Product = SUBFYL.Product NO-LOCK NO-ERROR.
      IF NOT AVAIL Product THEN DO: 
          MESSAGE " product " Subfyl.Product " NOT FOUND".
          UNDO cancel-UNPAID, RETURN "Error".
      END.

      RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, OUTPUT LI_PRD_NO).
                     FIND PRODSTR WHERE PRODSTR.Product = LC_PRDSTR
                                    AND PRODSTR.Str_No  = LI_PRD_NO NO-LOCK NO-ERROR.
                     IF NOT AVAILABLE PRODSTR THEN DO:
                        MESSAGE " - PRODUCT STRATEGY: " + POLCOM.Product + "-" + STRING(LI_PRD_NO,"9999") 
                                           + " NOT FOUND".
                        UNDO cancel-UNPAID, RETURN "ERROR".
                     END.
      
      ASSIGN LC_Program = GetProgram("insur\PROD\ALP\Transactions\CancelBst.p", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM,
                             BUFFER PRODUCT,
                             BUFFER PRODSTR,
                             BUFFER SUBFYL,
                             BUFFER UNPAID,
                             OUTPUT LL_Work).

      IF NOT LL_Work THEN DO:
            MESSAGE "Order " TRIM(STRING(SUBFYL.Endors_No)) " could not be Cancelled!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.

         UNDO cancel-UNPAID, RETURN "ERROR".
      END.
      
      RUN insur\funds\PreReverseOrder.p(BUFFER UNPAID).
      IF RETURN-VALUE <> ""  THEN DO:
          MESSAGE "Order " TRIM(STRING(SUBFYL.Endors_No)) " could not be Cancelled!" SKIP RETURN-VALUE.
          UNDO cancel-UNPAID, RETURN "ERROR".
      END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeCollector MAIN-WIN 
PROCEDURE ChangeCollector :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
UPDATE-UNPAID:
DO TRANSACTION 
   ON ERROR  UNDO UPDATE-UNPAID, RETURN "ERROR"
   ON ENDKEY UNDO UPDATE-UNPAID, RETURN "ERROR"
   ON QUIT   UNDO UPDATE-UNPAID, RETURN "ERROR"
   ON STOP   UNDO UPDATE-UNPAID, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND B-UNPAID WHERE RECID(B-UNPAID) = RECID(UNPAID) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-UNPAID THEN DO:
       MESSAGE "Premium Unpaid Record for: " 
                UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No)) + "/" +
                TRIM(STRING(SUBFYL.Endors_no)) SKIP(1)
               "is Currently Locked by another User!" SKIP(1)
               "Please try sometimes Later." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       UNDO UPDATE-UNPAID, RETURN "ERROR".
    END.
   ASSIGN B-UNPAID.Col_Code = LC_NewColCode.
   IF LOOKUP(B-UNPAID.ReferCode, "POL#,REF#") = 0 THEN DO:
      ASSIGN B-UNPAID.CollectorCode = LC_NewColCode.
   END.
   ELSE DO:
      IF AVAILABLE SUBFYL THEN DO:
         IF INDEX("KB", SUBFYL.Pay_Mode) = 0 THEN
            ASSIGN B-UNPAID.CollectorCode = LC_NewColCode.
      END.
   END.
   FIND B-UNPAID WHERE RECID(B-UNPAID) = RECID(UNPAID) NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeCommission MAIN-WIN 
PROCEDURE ChangeCommission :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\ChangCom.i}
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
  DISPLAY LC_Status LC_RecordType LC_Product LI_PolicyNo LC_PolicyStatus LI_PIN 
          LC_PINName LI_InsPIN LC_InsName LD_Outstanding LI_DaysLate 
          LC_PayerName LC_AgtName LC_CollectorName LC_ColName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE UNPAID THEN 
    DISPLAY UNPAID.SerialNo UNPAID.TotalFC UNPAID.Discount UNPAID.PaidFC 
          UNPAID.UnclearedFC UNPAID.PaidDate UNPAID.DueDate UNPAID.PIN 
          UNPAID.Agt_Code UNPAID.CollectorCode UNPAID.Col_Code 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Reports B_Done LC_Status UNPAID-BRW Bn_Receipt Bn_Discount 
         Bn_Subscription Bn_Payments Bn_Collector Bn_TotOuts 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-WIN 
PROCEDURE ExportToExcel :
DEF VAR cRefer   AS CHAR  NO-UNDO.
DEF VAR cPayer   AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = GC_Dir + "UnpPOL.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   GET FIRST UNPAID-BRW NO-LOCK.
   DO WHILE AVAILABLE UNPAID:
      RUN SetRecord.
      cRefer = TRIM(UNPAID.ReferCode) + TRIM(STRING(UNPAID.SerialNo)).
      CASE UNPAID.ReferCode:
           WHEN "POL#" THEN cRefer = (IF TRIM(LC_EndNo) <> "" THEN "End# " + LC_EndNo ELSE "").
           WHEN "REF#" THEN cRefer = (IF TRIM(LC_EndNo) <> "" THEN "Refund End# " + LC_EndNo ELSE "").
           WHEN "PAR#" THEN cRefer = "Down Payment".
           WHEN "APS#" THEN cRefer = "A.P.S.".
           WHEN "LOP#" THEN cRefer = "Loan on Policy".
           WHEN "SRV#" THEN cRefer = "Surrender Value".
           WHEN "CPA#" THEN cRefer = "Claim# " + LC_ClaimNo.
           WHEN "CPD#" THEN cRefer = "Claim# " + LC_ClaimNo.
           WHEN "CRA#" THEN cRefer = "Recovery/Claim# " + LC_ClaimNo.
           WHEN "CRD#" THEN cRefer = "Recovery/Claim# " + LC_ClaimNo.
           WHEN "PCF#" THEN cRefer = "Fees/Claim# " + LC_ClaimNo.
           WHEN "XPF#" THEN cRefer = "Fees/Claim# " + LC_ClaimNo.
           WHEN "COM#" THEN cRefer = "Comission Bord. ".
           WHEN "ADV#" THEN cRefer = "Adv/Commission".
           WHEN "OPF#" THEN cRefer = "Collection Fee".
           WHEN "RSP#" THEN cRefer = "Rescheduled " + 
                                     (IF TRIM(LC_EndNo) <> "" 
                                         THEN ("End# " + LC_EndNo)
                                         ELSE "").
           WHEN "RSA#" THEN cRefer = "Rescheduled Amount".
           WHEN "RSL#" THEN cRefer = "Loan Payment".
           WHEN "LON#" THEN cRefer = "Initial Loan".
           WHEN "MCR#" THEN cRefer = "Pay.Inv# " + LC_InvoiceNo.
           WHEN "MDR#" THEN cRefer = "Rec.Inv# " + LC_InvoiceNo.
      END CASE.
      RUN lib\GetPName.p (UNPAID.PIN, no, OUTPUT cPayer).
      cPayer = TRIM(STRING(UNPAID.PIN)) + " - " + REPLACE(cPayer, ",", " ").
      EXPORT STREAM X-STREAM DELIMITER ","
             cPayer
             UNPAID.Agt_Code
             UNPAID.Col_Code
             cRefer
             (IF UNPAID.DueDate <> ? THEN " " + STRING(UNPAID.DueDate,"99/99/9999") ELSE "")
             CURRENCY.Cur_Short
             UNPAID.TotalFC 
             UNPAID.PaidFC
             (IF LD_Outstanding = 0 AND
                 UNPAID.PaidDate <> ? THEN " " + STRING(UNPAID.PaidDate,"99/99/9999") ELSE "")
             UNPAID.UnclearedFC
             LD_Discount
             (IF UNPAID.Prm_Status <> "C" THEN LD_Outstanding ELSE 0)
             LI_DaysLate
             cNotes
              .
       iXnRec = iXnRec + 1.
      GET NEXT UNPAID-BRW NO-LOCK.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "UnpPOLHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   EXPORT STREAM X-STREAM DELIMITER ","
          "Policy no: " + TRIM(LC_Product) + "/" + TRIM(STRING(LI_PolicyNo)) + " - " + LC_PINName.
   CASE LC_Status:
        WHEN "U" THEN LC_Work = "UNPAID".
        WHEN "W" THEN LC_Work = "WAITING".
        WHEN "P" THEN LC_Work = "PAID".
        WHEN "C" THEN LC_Work = "PAID".
   END CASE.
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work.
   IF LI_InsPIN > 0 THEN DO:
      EXPORT STREAM X-STREAM DELIMITER ","
             "Insured: " + TRIM(STRING(LI_InsPIN)) + " - " + LC_InsName.
   END.
   ELSE DO:
      EXPORT STREAM X-STREAM DELIMITER ","
             "P/Holder: " + TRIM(STRING(LI_PIN)) + " - " + LC_PINName.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "UnpPOLHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "D,W" /* Destination Sheet Column */
          cXLSNRec       = "4," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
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
   IF LL_RSPLicensed AND
      Bn_Reschedule:HIDDEN THEN DO:
      Bn_Reschedule:VISIBLE = yes.
   END.
   OPEN QUERY UNPAID-BRW
        FOR EACH UNPAID 
                 {&WHERE-CLAUSE}
              BY UNPAID.DueDate.
   IF AVAILABLE UNPAID THEN DO:
      GET FIRST UNPAID-BRW.
      REPOSITION UNPAID-BRW TO RECID RECID(UNPAID) NO-ERROR.
   END.
   
   APPLY "ENTRY" TO UNPAID-BRW.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReceipt MAIN-WIN 
PROCEDURE PrintReceipt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SUBFYL THEN RETURN "ERROR".

   IF SUBFYL.FC_Total = 0 THEN DO:
      MESSAGE "Total Premium is NIL - No Receipt is Required!" SKIP(1)
        VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   FOR EACH T-SUBFYL:
       DELETE T-SUBFYL.
   END.
   CREATE T-SUBFYL.
   BUFFER-COPY   SUBFYL
            TO T-SUBFYL.
   ASSIGN LR_RecID    = RECID(T-SUBFYL)
          LC_FileName = GC_Dir + "SubRecpt.prn".
          LC_Program = GetProgram("insur\reports\D-Rceipt.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_FileName, LR_RecID).
   RUN util\ViewFilD.w (LC_FileName).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReschedulePayment MAIN-WIN 
PROCEDURE ReschedulePayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cRefer  AS CHAR NO-UNDO.
DEF VAR iSerial AS INT  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN acc\RSPDet.w ("New", UNPAID.ReferCode, UNPAID.SerialNo,
                     OUTPUT cRefer, OUTPUT iSerial).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Error: [" RETURN-VALUE "] Occured when Rescheduling Amount!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   APPLY "ENTRY" TO UNPAID-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetQuery MAIN-WIN 
PROCEDURE ResetQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ENABLE LC_Status.
   HIDE Bn_Reset.
   RUN OpenQuery.
   REPOSITION UNPAID-BRW TO RECID LR_SavedRecID NO-ERROR.
   LR_SavedRecID = ?.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
   APPLY "ENTRY" TO UNPAID-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectCollector MAIN-WIN 
PROCEDURE SelectCollector :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\SelCol.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRecord MAIN-WIN 
PROCEDURE SetRecord :
DEF VAR LI_ClaimSerNo  AS INT  NO-UNDO.
DEF VAR LI_InvSerial   AS INT  NO-UNDO.
DEF VAR LC_InvRef      AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_EndNo = ""
          LC_ClaimNo = ""
          LC_InvoiceNo = ""
          cStatus = ""
          cNotes  = ""
          cPHolder = ""
          LD_Outstanding = UNPAID.TotalFC - UNPAID.PaidFC - 
                           (UNPAID.Discount + UNPAID.AddDiscountFC)
          LD_Discount    = UNPAID.Discount + UNPAID.AddDiscountFC
          LI_DaysLate = 0.
   IF UNPAID.Prm_Status = "U" THEN
      LI_DaysLate = TODAY - UNPAID.DueDate.
   ELSE
      IF UNPAID.Prm_Status <> "C" THEN
         LI_DaysLate = UNPAID.PaidDate - UNPAID.DueDate.
      ELSE
         ASSIGN LD_Outstanding = 0.
      
   IF LOOKUP(UNPAID.ReferCode,"POL#,REF#") > 0 OR
      (UNPAID.ReferCode = "RSP#" AND 
       LOOKUP(UNPAID.LinkReferCode, "POL#,REF#") > 0) THEN DO:
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = (IF UNPAID.ReferCode = "RSP#"
                                               THEN UNPAID.LinkSerialNo
                                               ELSE UNPAID.SerialNo) NO-LOCK NO-ERROR.
      IF AVAILABLE SUBFYL THEN DO:
         LC_EndNo = TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>>")).
         IF UNPAID.Prm_Status = "U" AND
            UNPAID.ReferCode <> "RSP#" THEN
            LI_DaysLate = TODAY - SUBFYL.Issued.
         ELSE
            LI_DaysLate = TODAY - UNPAID.DueDate.
      END.
   END.
            
   IF LOOKUP(UNPAID.ReferCode,"CPA#,CPD#,CRA#,CRD#,PCF#,XPF#") > 0 THEN DO:
      FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = UNPAID.SerialNo NO-LOCK NO-ERROR.
      IF AVAILABLE CLAIMDET THEN DO:
         FIND CLAIMS WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo NO-LOCK NO-ERROR.
         IF AVAILABLE CLAIMS THEN DO:
            ASSIGN LI_ClaimSerNo = CLAIMS.ClaimSerNo
                   LC_ClaimNo = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo))
                   cNotes = (IF CLAIMDET.ClaimantName <> "" 
                                THEN CLAIMDET.ClaimantName + "; "
                                ELSE "") +
                            CLAIMS.ClaimDesc
                   cNotes = REPLACE(cNotes, chr(10), " ")
                   cNotes = REPLACE(cNotes, chr(13), " ")
                   cNotes = REPLACE(cNotes, ",", " ")
                   .
         END.
      END.
   END.
   IF UNPAID.ReferCode = UNPAID.LinkReferCode AND
      UNPAID.ReferCode <> "OPF#" AND
      UNPAID.SerialNo  = UNPAID.LinkSerialNo THEN DO:
      cNotes = (IF cNotes <> "" THEN (cNotes + " ") ELSE "") +
               "(Rescheduled)" .
   END.
   IF LI_DaysLate < 0 OR
      LI_DaysLate = ? THEN LI_DaysLate = 0.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    FIND FIRST SYSENV NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
    ASSIGN LL_RSPLicensed = (LOOKUP("RSP", SYSENV.CRCField, "-") > 0)
           LR_SavedRecID = ?.
    FIND FIRST POLCOM WHERE POLCOM.Rec_Type  = "1"        /* Get Active Policy Record */
                        AND POLCOM.Product   = PC_Product 
                        AND POLCOM.Policy_No = PI_PolicyNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         FIND PRODUCT WHERE PRODUCT.Product = PC_Product NO-LOCK NO-ERROR.
         IF AVAILABLE PRODUCT AND PRODUCT.Group_Pol THEN DO:
            FIND FIRST POLCOM WHERE POLCOM.Rec_Type  = "0" /* Get Proposal Policy Record */
                                AND POLCOM.Product   = PC_Product 
                                AND POLCOM.Policy_No = PI_PolicyNo NO-LOCK NO-ERROR.
            IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".
         END.
         ELSE DO:
            RETURN "ERROR".
         END.
      END.
    
    ASSIGN MAIN-WIN:TITLE = "Unpaid Records by Policy No"
           LI_PIN         = POLCOM.PIN
           LI_InsPIN      = POLCOM.InsPIN
           LC_Product     = POLCOM.Product
           LI_PolicyNo    = POLCOM.Policy_No.
    
    RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
        ASSIGN LC_LocalCY = ENTRY(2,LC_Work).
    RUN lib\GetFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no,
                       OUTPUT LC_PolicyStatus).
    RUN lib\GetPName.p (POLCOM.PIN,    no, OUTPUT LC_PINName).
    RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_InsName).
    RUN lib\CanDoIt.p ("UnpPol", "ChangeCom", OUTPUT LL_CanChangeCom).
    RUN lib\CanDoIt.p ("UnpPol", "ChangeCol", OUTPUT LL_CanChangeCol).
    BROWSE UNPAID-BRW:SET-REPOSITIONED-ROW(3,"CONDITIONAL").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowLinks MAIN-WIN 
PROCEDURE ShowLinks :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cRefer  AS CHAR NO-UNDO.
DEF VAR iSerial AS INT  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cRefer = ""
          iSerial = 0.
   IF UNPAID.LinkReferCode = "" AND
      UNPAID.ReferCode = "OPF#" THEN DO:
      RUN acc\cards\OPCDet.w (UNPAID.ReferCode, UNPAID.SerialNo,
                              OUTPUT cRefer, OUTPUT iSerial).
   END.
   ELSE DO:
      CASE UNPAID.LinkReferCode:
           WHEN "OPF#" OR
           WHEN "RSP#" THEN DO:
                ASSIGN cRefer  = UNPAID.LinkReferCode
                       iSerial = UNPAID.LinkSerialNo.
            END.
           OTHERWISE DO:
                IF UNPAID.ReferCode = "RSP#" THEN DO:
                   ASSIGN cRefer  = UNPAID.LinkReferCode
                          iSerial = UNPAID.LinkSerialNo.
                END.
                ELSE DO:
                   IF UNPAID.ReferCode = UNPAID.LinkReferCode THEN DO:
                      RUN acc\RSPDet.w ("View", UNPAID.LinkReferCode, UNPAID.LinkSerialNo,
                                        OUTPUT cRefer, OUTPUT iSerial).
                   END.
                   ELSE DO:
                      RUN acc\cards\UnpDet.w (UNPAID.LinkReferCode, UNPAID.LinkSerialNo,
                                              OUTPUT cRefer, OUTPUT iSerial).
                   END.
                END.
            END.
      END CASE.
   END.
   IF cRefer <> "" THEN DO:
      IF LR_SavedRecID = ? THEN LR_SavedRecID = RECID(UNPAID).
      FIND B-UNPAID WHERE B-UNPAID.ReferCode = cRefer
                      AND B-UNPAID.SerialNo = iSerial NO-LOCK NO-ERROR.
      IF AVAILABLE B-UNPAID THEN DO:
         IF UNPAID.LinkReferCode <> "OPF#" AND
            (B-UNPAID.Product <> LC_Product OR
             B-UNPAID.Policy_No <> LI_PolicyNo) THEN DO:
            MESSAGE "Selected Record Must belong to Policy:" LC_Product + "/" + TRIM(STRING(LI_PolicyNo)) SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
            RETURN "ERROR".
         END.
         OPEN QUERY UNPAID-BRW
              FOR EACH UNPAID WHERE UNPAID.ReferCode = cRefer
                                AND UNPAID.SerialNo = iSerial NO-LOCK,
                     EACH CURRENCY OF UNPAID NO-LOCK.
         DISABLE LC_Status.
         DISPLAY Bn_Reset.
         ENABLE Bn_Reset.
         APPLY "VALUE-CHANGED" TO UNPAID-BRW.
         APPLY "ENTRY" TO UNPAID-BRW.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE TotalOutsByPolicy MAIN-WIN 
PROCEDURE TotalOutsByPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
ASSIGN LD_TotOutst = 0.
  FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_Status
       AND UNPAID.Product = LC_Product
       AND UNPAID.Policy_No = LI_PolicyNo NO-LOCK,
      EACH CURRENCY OF UNPAID NO-LOCK:
      ASSIGN LD_TotOutst = LD_TotOutst + UNPAID.TotalFC - UNPAID.PaidFC - 
                            (UNPAID.Discount + UNPAID.AddDiscountFC).
             LC_CurShort = CURRENCY.Cur_Short.
  END.
  Message "Total Outstanding = " TRIM(STRING(LD_TotOutst, "->>,>>>,>>9.99")) LC_CurShort
           view-as alert-box title "Information".                            
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdMedBtn MAIN-WIN 
PROCEDURE UpdMedBtn :
/*------------------------------------------------------------------------------
  Purpose:     Added By Toufic Jabbour Since SNA Will Not handle anymore Medical Policies 
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

    DO WITH FRAME MAIN-FRAME:

        IF NOT AVAIL PRODUCT THEN RETURN "".
        RUN lib\SysParam.p ("_SYSTEM.INI", "TPA", OUTPUT LC_Work).
        IF LC_Work <> "Yes" THEN RETURN "".

        IF PRODUCT.Category = "H" THEN DO:
            DISABLE
                Bn_ChangeCom 
                Bn_Collector
                Bn_Discount
                Bn_Reschedule.
        END.
    END.
    RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

