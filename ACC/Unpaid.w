&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-UNPAID FOR UNPAID.
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: acc\Unpaid.w
 Description: Unpaid by Product
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           UNPPROD
&SCOPED-DEFINE MAIN-TABLE       UNPAID
&SCOPED-DEFINE WHERE-CLAUSE     
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE RUN-FROM-MENU    yes
&SCOPED-DEFINE PRE-RUN          SetFrame 
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */

DEF VAR WIN-HANDLE       AS WIDGET-HANDLE    NO-UNDO.
DEF VAR P_Action         AS CHAR INIT "View" NO-UNDO.
DEF VAR LC_LocalCY       AS CHAR             NO-UNDO.
DEF VAR LC_Status        AS CHAR INIT "U"    NO-UNDO.

DEF VAR LC_EndNo         AS CHAR NO-UNDO.
DEF VAR LC_FileName      AS CHAR  NO-UNDO.
DEF VAR LC_Program       AS CHAR  NO-UNDO.
DEF VAR LR_RecID         AS RECID NO-UNDO.

DEF VAR cRefList         AS CHAR  NO-UNDO.
DEF VAR cListRef         AS CHAR  NO-UNDO.
DEF VAR iOption          AS INT   NO-UNDO.
DEF VAR cSaveProd        AS CHAR  NO-UNDO.

DEF VAR LI_ClaimSerNo    AS INT   NO-UNDO.
DEF VAR LC_WorkType      AS CHAR  NO-UNDO.
DEF VAR LC_SaveInvType   AS CHAR  NO-UNDO.
DEF VAR LC_InvRef        AS CHAR  NO-UNDO.
DEF VAR LI_InvSerial     AS INT   NO-UNDO.
DEF VAR LR_SavedRecID    AS RECID NO-UNDO.
DEF VAR LL_RSPLicensed   AS LOG NO-UNDO.
DEF VAR LC_Type          AS CHAR NO-UNDO.
DEF VAR C_ProductList    AS CHAR NO-UNDO.
DEF VAR LL_WorkMP          AS LOG NO-UNDO.

DEF VAR cFileName        AS CHAR  NO-UNDO.
DEF VAR iXLSNRec         AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files         AS CHAR NO-UNDO.
DEF VAR iXNRec           AS INT  NO-UNDO.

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
&Scoped-define INTERNAL-TABLES UNPAID CURRENCY PERSONS

/* Definitions for BROWSE UNPAID-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-UNPAID-BRW UNPAID.PIN ~
PERSONS.FirstName +  (IF (PERSONS.Father <>  "" ) THEN (" " + PERSONS.Father) ELSE ("")) + " " + PERSONS.Family ~
(IF UNPAID.Product <> "" THEN TRIM(UNPAID.Product) + "/" + TRIM(STRING(UNPAID.Policy_No)) ELSE "") ~
UNPAID.DueDate CURRENCY.Cur_Short UNPAID.TotalFC UNPAID.UnclearedFC ~
(IF UNPAID.Prm_Status <> "C" THEN (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) ELSE 0) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNPAID-BRW 
&Scoped-define QUERY-STRING-UNPAID-BRW FOR EACH UNPAID ~
      WHERE UNPAID.Prm_Status = LC_Status ~
 AND UNPAID.Product = LC_Product NO-LOCK, ~
      FIRST CURRENCY OF UNPAID NO-LOCK, ~
      EACH PERSONS OF UNPAID NO-LOCK
&Scoped-define OPEN-QUERY-UNPAID-BRW OPEN QUERY UNPAID-BRW FOR EACH UNPAID ~
      WHERE UNPAID.Prm_Status = LC_Status ~
 AND UNPAID.Product = LC_Product NO-LOCK, ~
      FIRST CURRENCY OF UNPAID NO-LOCK, ~
      EACH PERSONS OF UNPAID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNPAID-BRW UNPAID CURRENCY PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-UNPAID-BRW UNPAID
&Scoped-define SECOND-TABLE-IN-QUERY-UNPAID-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-UNPAID-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_Option CB_Status B_Done LC_Product ~
CB_Type ld_AsAtDate UNPAID-BRW 
&Scoped-Define DISPLAYED-FIELDS UNPAID.SerialNo CURRENCY.Cur_Short ~
UNPAID.TotalFC UNPAID.Agt_Code UNPAID.PaidFC UNPAID.CollectorCode ~
UNPAID.UnclearedFC UNPAID.Col_Code 
&Scoped-define DISPLAYED-TABLES UNPAID CURRENCY
&Scoped-define FIRST-DISPLAYED-TABLE UNPAID
&Scoped-define SECOND-DISPLAYED-TABLE CURRENCY
&Scoped-Define DISPLAYED-OBJECTS CB_Option CB_Status RD_Product LC_Product ~
CB_Type LC_ProdName LC_RecordType LC_PHolder LD_TotDiscount LC_InsName ~
LC_AgtName LC_CollectorName LC_ColName LD_Outstanding LI_DaysLate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,LinkFields                        */
&Scoped-define List-1 RECT-4 Bn_OpenPolicy Bn_Subscription Bn_Discount ~
Bn_Claim Bn_Invoice Bn_Payments LC_RecordType UNPAID.SerialNo ~
CURRENCY.Cur_Short UNPAID.TotalFC LD_TotDiscount UNPAID.Agt_Code LC_AgtName ~
UNPAID.PaidFC UNPAID.PaidDate UNPAID.CollectorCode LC_CollectorName ~
UNPAID.UnclearedFC UNPAID.Col_Code LC_ColName LD_Outstanding LI_DaysLate 
&Scoped-define LinkFields Bn_LinkDetails cLinkDesc 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AgtCom 
     LABEL "Agent Commisions..." 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_AgtUnpaid 
     LABEL "Agent Unpaid..." 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_Claim 
     LABEL "View Claim":L 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_Discount 
     LABEL "Apply &Discount":L 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_Invoice 
     LABEL "View Invoice":L 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_LinkDetails 
     LABEL "View Details..." 
     SIZE 18.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_OpenPolicy 
     LABEL "Open Policy":L 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_Payments 
     LABEL "Show &Payments":L 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_PINUnpaid 
     LABEL "Person's Unpaid..." 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_PolicyUnpaid 
     LABEL "Policy Unpaid..." 
     SIZE 21 BY 1
     FONT 4.

DEFINE BUTTON Bn_Receipt 
     LABEL "Receipt" 
     SIZE 13.4 BY 1.14 TOOLTIP "Print Receipt"
     FONT 4.

DEFINE BUTTON Bn_Reschedule 
     LABEL "Reschedule..." 
     SIZE 21 BY 1 TOOLTIP "Reschedule Payment..."
     FONT 4.

DEFINE BUTTON Bn_Reset 
     LABEL "Reset Query" 
     SIZE 14.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Subscription 
     LABEL "&Subscriptions":L 
     SIZE 21 BY 1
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

DEFINE VARIABLE CB_Option AS CHARACTER FORMAT "X(256)":U INITIAL "A. All Insurance Related Records" 
     LABEL "Display" 
     VIEW-AS COMBO-BOX INNER-LINES 20
     LIST-ITEMS "A. All Insurance Related Records","A1. Premium Settlements","A11. Premiums","A12. Refund Premiums Only","A13. Down Payments","A14. Automatic Premium Settlements","A15. Loans on Policy","A16. Surrender Values","A2. All Claim Transactions","A21. Claim Payments","A22. Claim Fees","A23. Claim Recoveries","B1. Commission Bordereaux","B2. Advance on Commissions","C1. Payable Invoices","C2. Receivable Invoices" 
     DROP-DOWN-LIST
     SIZE 49.8 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Unpaid" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "Unpaid","Waiting","Paid","Cancelled" 
     DROP-DOWN-LIST
     SIZE 17.6 BY 1 TOOLTIP "Select Status"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "All" 
     DROP-DOWN-LIST
     SIZE 50.2 BY 1 NO-UNDO.

DEFINE VARIABLE cLinkDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Note" 
      VIEW-AS TEXT 
     SIZE 32.2 BY .76
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE cMsg AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 84.6 BY .76
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE cStatus AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 29.4 BY .76 TOOLTIP "Policy Status"
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 52.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ClaimNo AS CHARACTER FORMAT " X(256)":U 
     LABEL "Claim no" 
      VIEW-AS TEXT 
     SIZE 66.4 BY .62 TOOLTIP "Claim no and Claimants"
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CollectorName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 52.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ColName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 52.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsName AS CHARACTER FORMAT " X(256)":U 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 66.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InvoiceNo AS CHARACTER FORMAT " X(256)":U 
     LABEL "Invoice Reference" 
      VIEW-AS TEXT 
     SIZE 28.2 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PHolder AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy Holder" 
      VIEW-AS TEXT 
     SIZE 66.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdName AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 65 BY 1.05 TOOLTIP "Insurance Product"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_RecordType AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 41.8 BY .81 TOOLTIP "Record type"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE ld_AsAtDate AS DATE FORMAT "99/99/9999":U 
     LABEL "As At" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1 NO-UNDO.

DEFINE VARIABLE LD_Outstanding AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "O/standing" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 0 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_TotDiscount AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 0 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_DaysLate AS INTEGER FORMAT " ->>>,>>>":U INITIAL 0 
     LABEL "#Days Late" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 0 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE RD_Product AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "One Product", "1P",
"Multiple Products", "MP"
     SIZE 23.2 BY 2.24 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 1.62.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 38.6 BY 5.29.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 86 BY 6.95.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY UNPAID-BRW FOR 
      UNPAID, 
      CURRENCY, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNPAID-BRW MAIN-WIN _STRUCTURED
  QUERY UNPAID-BRW NO-LOCK DISPLAY
      UNPAID.PIN COLUMN-LABEL "P a y e r" FORMAT ">>>>>>>9":U WIDTH 12.4
      PERSONS.FirstName +  (IF (PERSONS.Father <>  "" ) THEN (" " + PERSONS.Father) ELSE ("")) + " " + PERSONS.Family COLUMN-LABEL " Payer Name" FORMAT "X(42)":U
            WIDTH 45.8 COLUMN-FONT 4
      (IF UNPAID.Product <> "" THEN TRIM(UNPAID.Product) + "/" + TRIM(STRING(UNPAID.Policy_No)) ELSE "") COLUMN-LABEL "  Policy  no" FORMAT "X(16)":U
            WIDTH 17.4 COLUMN-FONT 4
      UNPAID.DueDate COLUMN-LABEL " Due  date" FORMAT "99/99/9999":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(6)":U LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      UNPAID.TotalFC COLUMN-LABEL " Total Amount" FORMAT "->,>>>,>>>,>>9.99<":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      UNPAID.UnclearedFC COLUMN-LABEL " Uncleared" FORMAT "->,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (IF UNPAID.Prm_Status <> "C" THEN (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) ELSE 0) COLUMN-LABEL " Outstanding" FORMAT "->,>>>,>>>,>>9.99<":U
            WIDTH 22.8 COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 160.2 BY 12.19
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_PolicyUnpaid AT ROW 1.1 COL 112 HELP
          "Show Policy Unpaid"
     CB_Option AT ROW 1.19 COL 8.8 COLON-ALIGNED
     CB_Status AT ROW 1.19 COL 66.8 COLON-ALIGNED HELP
          "Select Status of your Query"
     RD_Product AT ROW 1.29 COL 87.8 NO-LABEL
     B_Reports AT ROW 1.57 COL 148.8 HELP
          "Reports"
     B_Done AT ROW 1.57 COL 154.8 HELP
          "Done"
     Bn_Receipt AT ROW 1.62 COL 134.8 HELP
          "Print Premium Receipt"
     Bn_PINUnpaid AT ROW 2.19 COL 112 HELP
          "Show Person's Unpaid"
     LC_Product AT ROW 2.33 COL 8.8 COLON-ALIGNED HELP
          "Enter Product Code (Press F1 for Help)"
     Bn_AgtUnpaid AT ROW 3.29 COL 112 HELP
          "Show Agent Unpaid"
     CB_Type AT ROW 3.52 COL 34 COLON-ALIGNED
     ld_AsAtDate AT ROW 3.57 COL 9.2 COLON-ALIGNED
     Bn_AgtCom AT ROW 4.38 COL 112 HELP
          "Show Agent Unpaid"
     UNPAID-BRW AT ROW 5.48 COL 1.4 HELP
          "Available Records"
     Bn_OpenPolicy AT ROW 17.86 COL 87.6 HELP
          "Open Policy Record"
     Bn_Subscription AT ROW 18.91 COL 87.6 HELP
          "Show Policy Subscriptions"
     Bn_Discount AT ROW 19.95 COL 87.6 HELP
          "Apply / Show Discount"
     Bn_Claim AT ROW 21 COL 87.6 HELP
          "View Claim Detail"
     Bn_Invoice AT ROW 22.05 COL 87.6 HELP
          "View Claim Detail"
     Bn_Payments AT ROW 23.1 COL 87.6 HELP
          "Show Payments Details"
     Bn_LinkDetails AT ROW 23.76 COL 53 HELP
          "Show Details"
     Bn_Reset AT ROW 23.76 COL 71.6 HELP
          "Reset Query"
     Bn_Reschedule AT ROW 24.14 COL 87.6 HELP
          "Reschedule Payment"
     LC_ProdName AT ROW 2.33 COL 19.4 COLON-ALIGNED NO-LABEL
     cMsg AT ROW 4.67 COL 1.8 NO-LABEL
     LC_RecordType AT ROW 17.86 COL 3.2 NO-LABEL
     cStatus AT ROW 17.91 COL 115.6 COLON-ALIGNED
     UNPAID.SerialNo AT ROW 18.29 COL 69.4 COLON-ALIGNED
          LABEL "s/n" FORMAT " >>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 0 FONT 4
     SUBFYL.Inception AT ROW 19 COL 32 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 15 BY .62 TOOLTIP "Inception Date"
          FGCOLOR 1 FONT 4
     SUBFYL.Expiry AT ROW 19 COL 60.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 1 FONT 4
     CURRENCY.Cur_Short AT ROW 19.52 COL 121.4 COLON-ALIGNED NO-LABEL FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 11 BY .62
          FGCOLOR 0 FONT 4
     LC_ClaimNo AT ROW 19.67 COL 18 COLON-ALIGNED
     LC_InvoiceNo AT ROW 19.67 COL 32 COLON-ALIGNED
     SUBFYL.Endors_No AT ROW 19.67 COL 32 COLON-ALIGNED
          LABEL "End./Receipt Inception" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 1 FONT 4
     UNPAID.TotalFC AT ROW 20.29 COL 121.8 COLON-ALIGNED
          LABEL "Total due" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .62
          BGCOLOR 0 FGCOLOR 14 
     LC_PHolder AT ROW 20.33 COL 4.6
     LD_TotDiscount AT ROW 20.91 COL 121.8 COLON-ALIGNED
     LC_InsName AT ROW 21 COL 10.2
     UNPAID.Agt_Code AT ROW 21.67 COL 18 COLON-ALIGNED FORMAT " x(4)"
           VIEW-AS TEXT 
          SIZE 13.4 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 161.4 BY 24.29
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_AgtName AT ROW 21.67 COL 34 NO-LABEL
     UNPAID.PaidFC AT ROW 21.67 COL 121.8 COLON-ALIGNED
          LABEL "Paid" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .62
          BGCOLOR 0 FGCOLOR 15 
     UNPAID.PaidDate AT ROW 22.29 COL 121.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 23 BY .62
          BGCOLOR 0 FGCOLOR 15 
     UNPAID.CollectorCode AT ROW 22.33 COL 18 COLON-ALIGNED FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 13.4 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_CollectorName AT ROW 22.33 COL 34 NO-LABEL
     UNPAID.UnclearedFC AT ROW 22.91 COL 121.8 COLON-ALIGNED
          LABEL "Uncleared" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .62
          BGCOLOR 0 FGCOLOR 11 
     UNPAID.Col_Code AT ROW 23 COL 18 COLON-ALIGNED
          LABEL "Dispatcher" FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 13.4 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_ColName AT ROW 23 COL 34 NO-LABEL
     LD_Outstanding AT ROW 23.67 COL 121.8 COLON-ALIGNED
     cLinkDesc AT ROW 23.95 COL 18 COLON-ALIGNED
     LI_DaysLate AT ROW 24.29 COL 121.8 COLON-ALIGNED
     RECT-1 AT ROW 1.38 COL 134
     RECT-4 AT ROW 18.19 COL 1.4
     RECT-3 AT ROW 19.86 COL 109
     " Amounts in" VIEW-AS TEXT
          SIZE 11.8 BY .62 AT ROW 19.52 COL 111.6
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 161.4 BY 24.29
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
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
         TITLE              = "Unpaid Records by Product"
         COLUMN             = 27.2
         ROW                = 4.67
         HEIGHT             = 24.29
         WIDTH              = 161.4
         MAX-HEIGHT         = 24.29
         MAX-WIDTH          = 171.2
         VIRTUAL-HEIGHT     = 24.29
         VIRTUAL-WIDTH      = 171.2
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
/* BROWSE-TAB UNPAID-BRW Bn_AgtCom MAIN-FRAME */
/* SETTINGS FOR FILL-IN UNPAID.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR BUTTON Bn_AgtCom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_AgtUnpaid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Claim IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON Bn_Discount IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON Bn_Invoice IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON Bn_LinkDetails IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       Bn_LinkDetails:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_OpenPolicy IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON Bn_Payments IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON Bn_PINUnpaid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PolicyUnpaid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Receipt IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Reschedule IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Reschedule:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reset IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Reset:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Subscription IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON B_Reports IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cLinkDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       cLinkDesc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       cMsg:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.CollectorCode IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPAID.Col_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN cStatus IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cStatus:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN SUBFYL.Endors_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
/* SETTINGS FOR FILL-IN SUBFYL.Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN SUBFYL.Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_ClaimNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ClaimNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_CollectorName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_ColName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_InsName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_InvoiceNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_InvoiceNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PHolder IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_ProdName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RecordType IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN ld_AsAtDate IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       ld_AsAtDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Outstanding IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TotDiscount IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_DaysLate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN UNPAID.PaidDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN UNPAID.PaidFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RADIO-SET RD_Product IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN UNPAID.SerialNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.TotalFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.UnclearedFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
ASSIGN 
       UNPAID-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 2.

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
     _TblList          = "ims.UNPAID,ims.CURRENCY OF ims.UNPAID,ims.PERSONS OF ims.UNPAID"
     _Options          = "NO-LOCK"
     _TblOptList       = ", FIRST,,"
     _Where[1]         = "UNPAID.Prm_Status = LC_Status
 AND UNPAID.Product = LC_Product"
     _FldNameList[1]   > ims.UNPAID.PIN
"UNPAID.PIN" "P a y e r" ? "integer" ? ? ? ? ? ? no ? no no "12.4" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"PERSONS.FirstName +  (IF (PERSONS.Father <>  """" ) THEN ("" "" + PERSONS.Father) ELSE ("""")) + "" "" + PERSONS.Family" " Payer Name" "X(42)" ? ? ? 4 ? ? ? no ? no no "45.8" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF UNPAID.Product <> """" THEN TRIM(UNPAID.Product) + ""/"" + TRIM(STRING(UNPAID.Policy_No)) ELSE """")" "  Policy  no" "X(16)" ? ? ? 4 ? ? ? no ? no no "17.4" yes no no "U" "" ""
     _FldNameList[4]   > ims.UNPAID.DueDate
"UNPAID.DueDate" " Due  date" ? "date" ? ? ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" "X(6)" "character" ? ? ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.UNPAID.TotalFC
"UNPAID.TotalFC" " Total Amount" "->,>>>,>>>,>>9.99<" "decimal" ? ? ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.UNPAID.UnclearedFC
"UNPAID.UnclearedFC" " Uncleared" "->,>>>,>>>,>>9.99<" "decimal" ? 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"(IF UNPAID.Prm_Status <> ""C"" THEN (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) ELSE 0)" " Outstanding" "->,>>>,>>>,>>9.99<" ? ? 12 ? 12 15 ? no ? no no "22.8" yes no no "U" "" ""
     _Query            is NOT OPENED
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


&Scoped-define SELF-NAME Bn_AgtCom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AgtCom MAIN-WIN
ON CHOOSE OF Bn_AgtCom IN FRAME MAIN-FRAME /* Agent Commisions... */
DO:
   RUN insur\AgtBord.w (UNPAID.Agt_Code, FRAME MAIN-FRAME:PARENT).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_AgtUnpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AgtUnpaid MAIN-WIN
ON CHOOSE OF Bn_AgtUnpaid IN FRAME MAIN-FRAME /* Agent Unpaid... */
DO:
   RUN insur\UnpAgt.w (UNPAID.Agt_Code, FRAME MAIN-FRAME:PARENT).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Claim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Claim MAIN-WIN
ON CHOOSE OF Bn_Claim IN FRAME MAIN-FRAME /* View Claim */
DO:
   LC_Program = GetProgram("insur\claims\Claims-D.w", GL_Develop).
   RUN VALUE(LC_Program) ("View", LI_ClaimSerNo, OUTPUT LL_Work).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
   APPLY "ENTRY" TO UNPAID-BRW.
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


&Scoped-define SELF-NAME Bn_Invoice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Invoice MAIN-WIN
ON CHOOSE OF Bn_Invoice IN FRAME MAIN-FRAME /* View Invoice */
DO:
   LC_Program = GetProgram("acc\ap\Inv-DB.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_InvRef, LI_InvSerial).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
   APPLY "ENTRY" TO UNPAID-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LinkDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LinkDetails MAIN-WIN
ON CHOOSE OF Bn_LinkDetails IN FRAME MAIN-FRAME /* View Details... */
DO:
   RUN ShowLinks.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_OpenPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_OpenPolicy MAIN-WIN
ON CHOOSE OF Bn_OpenPolicy IN FRAME MAIN-FRAME /* Open Policy */
DO:
   FIND POLCOM WHERE POLCOM.Pol_SerNo = UNPAID.ReferNo NO-LOCK NO-ERROR.
   IF AVAILABLE POLCOM THEN DO:
      RUN insur\PolMain.w (BUFFER POLCOM, "View", MAIN-WIN).
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      APPLY "VALUE-CHANGED" TO UNPAID-BRW.
      APPLY "ENTRY" TO UNPAID-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Payments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Payments MAIN-WIN
ON CHOOSE OF Bn_Payments IN FRAME MAIN-FRAME /* Show Payments */
DO:
   IF AVAILABLE UNPAID THEN DO:
      RUN acc\settlDet.w (BUFFER UNPAID).
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      APPLY "ENTRY" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PINUnpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PINUnpaid MAIN-WIN
ON CHOOSE OF Bn_PINUnpaid IN FRAME MAIN-FRAME /* Person's Unpaid... */
DO:
   RUN insur\UnpPin.w (UNPAID.PIN, FRAME MAIN-FRAME:PARENT).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PolicyUnpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PolicyUnpaid MAIN-WIN
ON CHOOSE OF Bn_PolicyUnpaid IN FRAME MAIN-FRAME /* Policy Unpaid... */
DO:
   RUN insur\UnpPol.w (UNPAID.Product, UNPAID.Policy_No, FRAME MAIN-FRAME:PARENT).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Receipt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Receipt MAIN-WIN
ON CHOOSE OF Bn_Receipt IN FRAME MAIN-FRAME /* Receipt */
DO:
   RUN PrintReceipt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reschedule
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reschedule MAIN-WIN
ON CHOOSE OF Bn_Reschedule IN FRAME MAIN-FRAME /* Reschedule... */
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
   DISABLE RD_Product WITH FRAME main-frame.
   LL_WorkMP = NO.
   IF LOOKUP (LC_Product,C_ProductList) > 0  AND RD_product <> "1P" 
      AND  SUBSTR(CB_Option,1,3) = "A11" THEN DO:
      MESSAGE "Product Already Printed" SKIP(1)
              "Do You Want To Print Another Product ?" SKIP(1)
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please select Action" 
      UPDATE LL_WORKMP.
      IF LL_WORKMP = NO THEN DO :
         RUN RunCAllExcel.
         ENABLE CB_Option WITH FRAME main-frame.
         ENABLE CB_Status WITH FRAME main-frame.
         ASSIGN C_ProductList = "".
      END.
      ELSE DO:
          APPLY "LEAVE" TO LC_Product.

      END.
   END.
   ELSE DO:
           RUN ExportToExcel.
           IF RD_product = "1P" OR SUBSTR(CB_Option,1,3) <> "A11" THEN DO:
               RUN RunCAllExcel.
           END.
           ELSE DO:
               LL_WorkMP = yes.
               MESSAGE "Do You Want To Print Another Product ?" SKIP(1)
                       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                       TITLE "Please select Action" 
               UPDATE LL_WORKMP.
               IF LL_WORKMP = NO THEN DO :
                  RUN RunCAllExcel.
                  ENABLE CB_Option WITH FRAME main-frame.
                  ENABLE CB_Status WITH FRAME main-frame.
                  ASSIGN C_ProductList = "".
               END.
               ELSE DO:
                   APPLY "LEAVE" TO LC_Product.
            
               END.
           END.
   END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Option MAIN-WIN
ON VALUE-CHANGED OF CB_Option IN FRAME MAIN-FRAME /* Display */
DO:
   DISABLE RD_product WITH FRAME MAIN-FRAME.
   ASSIGN CB_Option
          iOption = CB_Option:LOOKUP(CB_Option)
          cListRef = ENTRY(iOption,cRefList,"|").
   DISABLE RD_product WITH FRAME MAIN-FRAME.
   ASSIGN C_ProductList = "".
   IF SUBSTR(CB_Option,1,1) = "A" THEN DO:
      ASSIGN LC_Product = cSaveProd.
      DISPLAY LC_Product LC_ProdName WITH FRAME MAIN-FRAME.
      ENABLE LC_Product WITH FRAME MAIN-FRAME.
      DISABLE CB_Type Ld_AsAtDate WITH FRAME MAIN-FRAME.
      HIDE CB_Type Ld_AsAtDate IN FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LC_Product.
   END.
   ELSE DO:
      IF SUBSTR(CB_Option,1,1) = "C" THEN DO:
      HIDE LC_Product LC_ProdName IN FRAME MAIN-FRAME.
      ASSIGN LC_Product = ""
             LC_type    = "ALL,".
      IF  SUBSTR(CB_Option,1,2) = "C1" THEN
                                  ASSIGN LC_WorkType = "_INV-REFER-P".
          ELSE                    ASSIGN LC_WorkType = "_INV-REFER-R".
      FOR EACH CODES WHERE CODES.Tbl_Name = LC_WorkType NO-LOCK:
          LC_Type = LC_Type + "_" + CODES.CODE + " | " + CODES.Eng_Full + ",".
      END.
      ASSIGN LC_Type = SUBSTRING(LC_Type, 1, LENGTH(LC_Type) - 1)
             CB_Type:LIST-ITEMS = LC_Type
             CB_Type:SCREEN-VALUE = ENTRY(1, LC_Type)
             Ld_AsAtDate = TODAY.
      IF SUBSTRING(LC_Type,1,3) = "All" THEN
           ASSIGN LC_SaveInvType = "".
      ELSE ASSIGN LC_SaveInvType = ENTRY(1,CB_Type,"|").
      DISPLAY Ld_AsAtDate WITH FRAME MAIN-FRAME.

      ENABLE CB_Type Ld_AsAtDate WITH FRAME MAIN-FRAME.
/*      RUN OpenQuery.*/
   END.
   ELSE DO:
      HIDE LC_Product LC_ProdName CB_Type Ld_AsAtDate IN FRAME MAIN-FRAME.
      ASSIGN LC_Product = "".
      RUN OpenQuery.
   END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Status MAIN-WIN
ON VALUE-CHANGED OF CB_Status IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN {&SELF-NAME}.
   ASSIGN LC_Status = SUBSTR(CB_Status,1,1).
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type MAIN-WIN
ON VALUE-CHANGED OF CB_Type IN FRAME MAIN-FRAME /* Type */
DO:
    ASSIGN CB_Type.
    IF SUBSTRING(cb_Type,1,3) = "All" THEN
         ASSIGN LC_SaveInvType = "".
    ELSE ASSIGN LC_SaveInvType = ENTRY(1,cb_Type,"|").
/*    IF LC_SaveInvType <> "" THEN DO:*/
       RUN OpenQuery.
 /*   END.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON HELP OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
   LC_Work = "".
   {incl\FldHelp.i "help\Product.w (no, INPUT-OUTPUT LC_Work)"}
   IF LC_Work <> "" THEN DO:
      ASSIGN LC_Product  = ENTRY(1, LC_Work)
             LC_ProdName = ENTRY(2, LC_Work).
      DISPLAY LC_Product LC_ProdName
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
   DISABLE RD_product WITH FRAME MAIN-FRAME.

   ASSIGN LC_Product = CAPS(LC_Product:SCREEN-VALUE)
          cSaveProd = LC_Product.
   IF LC_Product = ""  AND RD_PRODUCT <> "MP" THEN DO:
      ASSIGN LC_ProdName = "All Products".
      DISPLAY LC_Product LC_ProdName WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      RUN lib\GetProd.p (LC_Product, no, OUTPUT LC_ProdName).
      DISPLAY LC_Product LC_ProdName WITH FRAME MAIN-FRAME.
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      IF  SUBSTR(CB_Option,1,3) = "A11" AND C_ProductList = "" THEN DO:
          ENABLE RD_product WITH FRAME MAIN-FRAME.
          APPLY "VALUE-CHANGED" TO RD_PRODUCT.
      END.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_AsAtDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_AsAtDate MAIN-WIN
ON LEAVE OF ld_AsAtDate IN FRAME MAIN-FRAME /* As At */
DO:
    ASSIGN ld_AsAtDate NO-ERROR.
  IF ERROR-STATUS:ERROR THEN DO:
     MESSAGE "Invalid Date - Please Correct & Retry." SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF ld_AsAtDate > TODAY THEN DO:
     MESSAGE "How in Goodness do you want me to know?" SKIP(1)
             "But if you insist, the Report will be" SKIP
             "Ready in" TRIM(STRING(ld_AsAtDate - TODAY)) "Days!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RD_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD_Product MAIN-WIN
ON VALUE-CHANGED OF RD_Product IN FRAME MAIN-FRAME
DO:
      Assign {&self-name}.
      ASSIGN C_ProductList = "".
      IF rd_product = "MP" THEN DO:
          DISABLE CB_Option WITH FRAME main-frame.
          DISABLE CB_Status WITH FRAME main-frame.
      END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNPAID-BRW
&Scoped-define SELF-NAME UNPAID-BRW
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
      RUN SetRecord (yes).
      IF LL_RSPLicensed THEN DO:
         Bn_Reschedule:SENSITIVE = (UNPAID.Prm_Status = "U") AND
                                   (UNPAID.UnclearedFC = 0) AND
                                   (LD_Outstanding <> 0).
      END.
   END.
   ELSE DO:
      ASSIGN Bn_PINUnpaid:SENSITIVE = no
             Bn_PolicyUnpaid:SENSITIVE = no
             Bn_AgtUnpaid:SENSITIVE = no
             Bn_AgtCom:SENSITIVE = no
             Bn_Discount:SENSITIVE = no
             Bn_OpenPolicy:SENSITIVE = no
             Bn_Subscription:SENSITIVE = no
             Bn_Claim:SENSITIVE = no
             Bn_Invoice:SENSITIVE = no
             Bn_Receipt:SENSITIVE = no
             B_Reports:SENSITIVE = no.
      HIDE {&LIST-1} {&LinkFields} LC_PHolder LC_InsName LC_ClaimNo LC_InvoiceNo
           SUBFYL.Inception SUBFYL.Endors_No SUBFYL.Expiry Bn_Reschedule
           IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainX.i}
    DISABLE CB_Type Ld_AsAtDate WITH FRAME MAIN-FRAME.
    HIDE CB_Type Ld_AsAtDate IN FRAME MAIN-FRAME.

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-WIN 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("acc\reports\Unpaid.xls", GL_Develop)
          cXLSFile    = GC_Dir + "Unpaid.xls"
          cXLSCaption = "Unpaid List as at: " + STRING(TODAY,"99/99/9999")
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
  DISPLAY CB_Option CB_Status RD_Product LC_Product CB_Type LC_ProdName 
          LC_RecordType LC_PHolder LD_TotDiscount LC_InsName LC_AgtName 
          LC_CollectorName LC_ColName LD_Outstanding LI_DaysLate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE UNPAID THEN 
    DISPLAY UNPAID.SerialNo UNPAID.TotalFC UNPAID.Agt_Code UNPAID.PaidFC 
          UNPAID.CollectorCode UNPAID.UnclearedFC UNPAID.Col_Code 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE CB_Option CB_Status B_Done LC_Product CB_Type ld_AsAtDate UNPAID-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-WIN 
PROCEDURE ExportToExcel :
DEF VAR cRefer   AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = GC_Dir + "Unpaid.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          cMsg = "Sending Data to Excel, Please Wait...".
   DISPLAY cMsg.
   IF   C_ProductList = "" THEN DO:
        ASSIGN iXNRec = 0.
        OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   END.
   ELSE DO:
            OUTPUT STREAM X-STREAM TO VALUE(cFileName) APPEND. 
   END.
   SESSION:SET-WAIT-STATE ("GENERAL").
   GET FIRST UNPAID-BRW NO-LOCK.
   DO WHILE AVAILABLE UNPAID:
      RUN SetRecord (no).
      cRefer = "".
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
           WHEN "OPF#" THEN cRefer = "Collection Fee".
           WHEN "RSP#" THEN cRefer = "Rescheduled Payment " + 
                                     (IF TRIM(LC_EndNo) <> "" 
                                         THEN ("End# " + LC_EndNo)
                                         ELSE "").
           WHEN "RSA#" THEN cRefer = "Rescheduled Amount".
           WHEN "RSL#" THEN cRefer = "Loan Payment".
           WHEN "LON#" THEN cRefer = "Initial Loan".
           WHEN "COM#" THEN cRefer = "Comission Bord. ".
           WHEN "ADV#" THEN cRefer = "Adv/Commission".
           WHEN "MCR#" THEN cRefer = "Pay.Inv# " + LC_InvoiceNo.
           WHEN "MDR#" THEN cRefer = "Rec.Inv# " + LC_InvoiceNo.
      END CASE.
      IF LOOKUP(UNPAID.ReferCode,"POL#,REF#") > 0 AND
         UNPAID.ReferCode = UNPAID.LinkReferCode AND
         UNPAID.ReferCode <> "OPF#" AND
         UNPAID.SerialNo  = UNPAID.LinkSerialNo THEN DO:
         cRefer = "Rescheduled " + cRefer.
      END.
      EXPORT STREAM X-STREAM DELIMITER ","
             TRIM(STRING(UNPAID.PIN)) + " - " + 
                 PERSONS.FirstName +  (IF (PERSONS.Father <>  "" ) THEN (" " + PERSONS.Father) ELSE ("")) + " " + PERSONS.Family
             (IF UNPAID.Product <> "" THEN TRIM(UNPAID.Product) + "/" + TRIM(STRING(UNPAID.Policy_No)) ELSE "")
             UNPAID.Agt_Code 
             UNPAID.CollectorCode 
             UNPAID.Col_Code 
             cRefer
             (IF UNPAID.DueDate <> ? THEN " " + STRING(UNPAID.DueDate,"99/99/9999") ELSE "")
             CURRENCY.Cur_Short
             UNPAID.TotalFC 
             UNPAID.PaidFC 
             (IF UNPAID.PaidDate <> ? AND
                 (LD_Outstanding = 0) THEN " " + STRING(UNPAID.PaidDate,"99/99/9999") ELSE "")
             UNPAID.UnclearedFC
             LD_TotDiscount
             (IF UNPAID.Prm_Status <> "C" THEN LD_Outstanding ELSE 0)
             LI_DaysLate
             cStatus
              .
       iXnRec = iXnRec + 1.
      GET NEXT UNPAID-BRW NO-LOCK.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   IF RD_product = "MP" AND SUBSTR(CB_Option,1,3) = "A11" THEN
      ASSIGN C_ProductList = C_ProductList + "," + LC_Product.
/*   ASSIGN cFileName = GC_Dir + "UnpaidHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   EXPORT STREAM X-STREAM DELIMITER ","
          "".
   EXPORT STREAM X-STREAM DELIMITER ","
          CB_Option:SCREEN-VALUE.
   CASE LC_Status:
        WHEN "U" THEN LC_Work = "UNPAID".
        WHEN "W" THEN LC_Work = "WAITING".
        WHEN "P" THEN LC_Work = "PAID".
        WHEN "C" THEN LC_Work = "CANCELLED".
   END CASE.
   IF LC_Product:VISIBLE AND
      LC_Product <> "" THEN
      LC_Work = LC_ProdName + " - " + LC_Work.
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work.
   OUTPUT STREAM X-STREAM CLOSE.
   HIDE cMsg.
   ASSIGN cSheetsList    = GC_Dir + "UnpaidHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "D,W" /* Destination Sheet Column */
          cXLSNRec       = "4," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
   APPLY "ENTRY" TO UNPAID-BRW. */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
A. All Insurance Related Records
A1. Premium Settlements
A11. Premiums
A12. Down Payments
A13. Automatic Premium Settlements
A14. Loans on Policy
A15. Surrender Values
A2. All Claim Transactions
A21. Claim Payments
A22. Claim Fees
A23. Claim Recoveries
B1. Commission Bordereaux
B2. Advance on Commissions
C1. Payable Invoices
C2. Receivable  Invoices

-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_RSPLicensed AND
      Bn_Reschedule:HIDDEN THEN DO:
      Bn_Reschedule:VISIBLE = yes.
   END.
   ASSIGN cMsg = "Finding Records, Please Wait...".
   DISPLAY cMsg.
   SESSION:SET-WAIT-STATE("GENERAL").
   IF SUBSTR(CB_Option,1,1) = "A" THEN DO:
      IF NUM-ENTRIES(cListRef) > 1 THEN DO:
         IF LC_Product <> "" THEN DO:
            OPEN QUERY UNPAID-BRW
              FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_Status
                                AND UNPAID.Product = LC_Product 
                                AND LOOKUP(UNPAID.ReferCode, cListRef) > 0 NO-LOCK,
                  EACH CURRENCY OF UNPAID NO-LOCK,
                  EACH PERSONS OF UNPAID NO-LOCK.
         END.
         ELSE DO:
            OPEN QUERY UNPAID-BRW
              FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_Status
                                AND LOOKUP(UNPAID.ReferCode, cListRef) > 0 NO-LOCK,
                  EACH CURRENCY OF UNPAID NO-LOCK,
                  EACH PERSONS OF UNPAID NO-LOCK.
         END.
      END.
      ELSE DO:
         IF cListRef = "PAR#" AND
            LC_Product = "" THEN DO:
            OPEN QUERY UNPAID-BRW
                 FOR EACH UNPAID WHERE UNPAID.ReferCode = cListRef
                                   AND UNPAID.Prm_Status = LC_Status NO-LOCK,
                     EACH CURRENCY OF UNPAID NO-LOCK,
                     EACH PERSONS OF UNPAID NO-LOCK.
         END.
         ELSE DO:
            OPEN QUERY UNPAID-BRW
                 FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_Status
                                   AND UNPAID.ReferCode = cListRef
                                   AND (LC_Product = "" OR
                                        UNPAID.Product = LC_Product) NO-LOCK,
                     EACH CURRENCY OF UNPAID NO-LOCK,
                     EACH PERSONS OF UNPAID NO-LOCK.
         END.
      END. /*else do */
   END.
   IF SUBSTR(CB_Option,1,1) = "C" THEN DO:
      IF LC_SaveInvType = "" THEN DO:
             OPEN QUERY UNPAID-BRW
              FOR EACH UNPAID WHERE UNPAID.ReferCode = cListRef
                                AND UNPAID.Prm_Status = LC_Status 
                                AND UNPAID.DueDate <= ld_AsAtDate NO-LOCK,
                  EACH CURRENCY OF UNPAID NO-LOCK,
                  EACH PERSONS OF UNPAID NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY UNPAID-BRW
              FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_Status
                                AND UNPAID.ReferCode = cListRef
                                AND UNPAID.DueDate <= ld_AsAtDate
                                AND UNPAID.Col_Code = LC_SaveInvType NO-LOCK,
                  EACH CURRENCY OF UNPAID NO-LOCK,
                  EACH PERSONS OF UNPAID NO-LOCK.
      END.
   END.
   IF SUBSTR(CB_Option,1,1) <> "A" AND SUBSTR(CB_Option,1,1) <> "C" THEN DO:
        OPEN QUERY UNPAID-BRW
             FOR EACH UNPAID WHERE UNPAID.ReferCode = cListRef
                               AND UNPAID.Prm_Status = LC_Status NO-LOCK,
                 EACH CURRENCY OF UNPAID NO-LOCK,
                 EACH PERSONS OF UNPAID NO-LOCK.
   END.
   IF AVAILABLE UNPAID THEN DO:
      GET FIRST UNPAID-BRW.
      REPOSITION UNPAID-BRW TO RECID RECID(UNPAID) NO-ERROR.
   END.
   HIDE cMsg.
   SESSION:SET-WAIT-STATE("").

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
   IF SUBFYL.FC_Total = 0 THEN DO:
      MESSAGE "Total Premium is NIL - No Receipt is Required!" SKIP(1)
        VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   FOR EACH T-SUBFYL:
       DELETE T-SUBFYL.
   END.
   FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SUBFYL THEN RETURN "ERROR".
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
   ENABLE CB_Option CB_Status
          LC_Product WHEN LC_Product:VISIBLE.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RunCallExcel MAIN-WIN 
PROCEDURE RunCallExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
   ASSIGN cFileName = GC_Dir + "UnpaidHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   EXPORT STREAM X-STREAM DELIMITER ","
          "".
   EXPORT STREAM X-STREAM DELIMITER ","
          CB_Option:SCREEN-VALUE.
   CASE LC_Status:
        WHEN "U" THEN LC_Work = "UNPAID".
        WHEN "W" THEN LC_Work = "WAITING".
        WHEN "P" THEN LC_Work = "PAID".
        WHEN "C" THEN LC_Work = "CANCELLED".
   END CASE.
   IF LC_Product:VISIBLE AND
      LC_Product <> "" THEN
      LC_Work = LC_ProdName + " - " + LC_Work.
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work.
   OUTPUT STREAM X-STREAM CLOSE.
   HIDE cMsg.
   ASSIGN cSheetsList    = GC_Dir + "UnpaidHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "D,W" /* Destination Sheet Column */
          cXLSNRec       = "4," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
   APPLY "ENTRY" TO UNPAID-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
 1 A. All Insurance Related Records
 2 A1. Premium Settlements
 3 A11. Premiums
 4 A12. Refund Premiums Only
 5 A13. Down Payments
 6 A14. Automatic Premium Settlements
 7 A15. Loans on Policy
 8 A16. Surrender Values
 9 A2. All Claim Transactions
10 A21. Claim Payments
11 A22. Claim Fees
12 A23. Claim Recoveries
13 B1. Commission Bordereaux
14 B2. Advance on Commissions
15 C1. Payable Invoices
16 C2. Receivable Invoices
17 C3. Collection Fees (Optional)
18 C4. Rescheduled Payments (Optional)
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST SYSENV NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   IF LOOKUP("OPK",SYSENV.CRCField,"-") > 0 THEN DO:
      CB_Option:LIST-ITEMS = CB_Option:LIST-ITEMS + ",D1. Collection Fees".
   END.
   /* DISABLED FOR NOW ***
   IF LOOKUP("RSP",SYSENV.CRCField,"-") > 0 THEN DO:
      CB_Option:LIST-ITEMS = CB_Option:LIST-ITEMS + ",D2. Rescheduled Payments" +
                                                    ",D3. Loan Payments" +
                                                    ",D4. Rescheduled Amounts". 
   END.
   *** */

   ASSIGN LL_RSPLicensed = (LOOKUP("RSP", SYSENV.CRCField, "-") > 0).

   ASSIGN cRefList = "POL#,REF#,APS#,LOP#,SRV#,PAR#,CPA#,CPD#,CRA#,CRD#,PCF#,XPF#,OPF#,RSP#|" +
                     "POL#,REF#,PAR#,OPF#,RSP#|" +
                     "POL#,REF#,OPF#,RSP#|" + 
                     "REF#|" +
                     "PAR#|APS#|LOP#|SRV#|CPA#,CPD#,CRA#,CRD#,PCF#,XPF#|" +
                     "CPA#,CPD#|PCF#,XPF#|CRA#,CRD#|" +
                     "COM#|ADV#|MCR#|MDR#|OPF#|RSP#|RSA#|RSL#".
   ASSIGN CB_Option = ENTRY(1,CB_Option:LIST-ITEMS)
          iOption = 1
          cListRef = ENTRY(iOption,cRefList,"|")
          LR_SavedRecID = ?.
   DISPLAY CB_Option.
   APPLY "ENTRY" TO CB_Option.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRecord MAIN-WIN 
PROCEDURE SetRecord :
DEF INPUT PARAMETER pDisplay AS LOG  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_EndNo = ""
             LC_ClaimNo = ""
             LC_InvoiceNo = ""
             cStatus = ""
             LD_Outstanding = UNPAID.TotalFC - UNPAID.PaidFC - 
                              (UNPAID.Discount + UNPAID.AddDiscountFC)
             LD_TotDiscount = UNPAID.Discount + UNPAID.AddDiscountFC
             LI_DaysLate = 0.
      IF pDisplay THEN DO:
         ASSIGN Bn_Payments:SENSITIVE = (UNPAID.PaidFC <> 0) AND (SUBSTR(COLLECTOR,1,1) <> "_")
                Bn_Receipt:SENSITIVE  = (ENTRY(1,Bn_Receipt:PRIVATE-DATA) = "1") AND 
                                        UNPAID.Prm_Status = "P" AND
                                        ((UNPAID.ReferCode = "POL#") OR
                                         (UNPAID.ReferCode = "REF#"))
                Bn_Discount:SENSITIVE = (UNPAID.ReferCode = "POL#") AND
                                        (ENTRY(1,Bn_Discount:PRIVATE-DATA) = "1")
                B_Reports:SENSITIVE = (ENTRY(1,B_Reports:PRIVATE-DATA) = "1").
      END.
      Bn_Discount:LABEL = (IF LC_Status = "U" THEN "Apply Discount" ELSE "View Discount").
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
         ENABLE {&LinkFields}.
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
      IF UNPAID.Prm_Status = "U" THEN
         LI_DaysLate = TODAY - UNPAID.DueDate.
      ELSE
         IF UNPAID.Prm_Status <> "C" THEN
            LI_DaysLate = UNPAID.PaidDate - UNPAID.DueDate.
         ELSE
            ASSIGN LD_Outstanding = 0.
      IF LOOKUP(UNPAID.ReferCode,"POL#,REF#") > 0 OR
         (UNPAID.ReferCode = "RSP#" AND
          LOOKUP(UNPAID.LinkReferCode,"POL#,REF#") > 0) THEN DO:
         FIND SUBFYL WHERE SUBFYL.Sub_SerNo = (IF UNPAID.ReferCode = "RSP#"
                                               THEN UNPAID.LinkSerialNo
                                               ELSE UNPAID.SerialNo) NO-LOCK NO-ERROR.
         IF AVAILABLE SUBFYL THEN DO:
            LC_EndNo = TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>>")).
            IF UNPAID.Prm_Status = "U" AND
               UNPAID.ReferCode <> "RSP#" THEN
               LI_DaysLate = MAXIMUM(0, TODAY - SUBFYL.Issued).
            ELSE
               LI_DaysLate = MAXIMUM(0, TODAY - UNPAID.DueDate).
            IF pDisplay THEN
               DISPLAY SUBFYL.Inception SUBFYL.Endors_No SUBFYL.Expiry
                  WITH FRAME MAIN-FRAME.
         END.
         ELSE DO:
            IF pDisplay THEN
               HIDE SUBFYL.Inception SUBFYL.Endors_No SUBFYL.Expiry
                 IN FRAME MAIN-FRAME.
         END.
      END.
      ELSE DO:
         IF pDisplay THEN
            HIDE SUBFYL.Inception SUBFYL.Endors_No SUBFYL.Expiry
              IN FRAME MAIN-FRAME.
      END.
      IF UNPAID.Product <> "" AND
         UNPAID.Policy_No <> 0 THEN DO:
         FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "1" 
                             AND POLCOM.Product  = UNPAID.Product
                             AND POLCOM.Policy_No = UNPAID.Policy_No NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM THEN DO:
            RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_InsName).
            IF RETURN-VALUE = "" THEN
               LC_InsName = TRIM(STRING(POLCOM.InsPIN)) + " - " + LC_InsName.
            ELSE
               LC_InsName = "".
            ASSIGN LC_PHolder = TRIM(STRING(POLCOM.PIN)) + " - " + POLCOM.PolicyName.
            IF pDisplay THEN DO:
               ASSIGN Bn_OpenPolicy:SENSITIVE = yes
                      Bn_Subscription:SENSITIVE = yes
                      Bn_PolicyUnpaid:SENSITIVE = yes.
            END.
            RUN lib\GetFFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT cStatus).
            cStatus = ENTRY(2,cStatus).
            IF pDisplay THEN 
               DISPLAY cStatus WITH FRAME MAIN-FRAME.
         END.
         ELSE DO:
            ASSIGN LC_InsName = "Policy Not Found!"
                   LC_PHolder = LC_InsName.
            IF pDisplay THEN DO:
               ASSIGN Bn_OpenPolicy:SENSITIVE = no
                   Bn_Subscription:SENSITIVE = no
                   Bn_PolicyUnpaid:SENSITIVE = no
                   Bn_Discount:SENSITIVE = no
                   cStatus:VISIBLE = no.
            END.
         END.
         IF pDisplay THEN 
            DISPLAY LC_PHolder LC_InsName WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         IF pDisplay THEN DO:
            HIDE LC_PHolder LC_InsName IN FRAME MAIN-FRAME.
            ASSIGN Bn_OpenPolicy:SENSITIVE = no
                   Bn_Subscription:SENSITIVE = no
                   Bn_PolicyUnpaid:SENSITIVE = no
                   Bn_Discount:SENSITIVE = no.
         END.
      END.
      IF pDisplay THEN 
         Bn_Claim:SENSITIVE = no.
      IF LOOKUP(UNPAID.ReferCode,"CPA#,CPD#,CRA#,CRD#,PCF#,XPF#") > 0 THEN DO:
         FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = UNPAID.SerialNo NO-LOCK NO-ERROR.
         IF AVAILABLE CLAIMDET THEN DO:
            FIND CLAIMS WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo NO-LOCK NO-ERROR.
            IF AVAILABLE CLAIMS THEN DO:
               ASSIGN LI_ClaimSerNo = CLAIMS.ClaimSerNo
                      LC_ClaimNo = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) + 
                                   (IF CLAIMDET.ClaimantName <> "" THEN " - " + CLAIMDET.ClaimantName ELSE "").
               IF pDisplay THEN DO:
                  Bn_Claim:SENSITIVE = yes.
                  DISPLAY LC_ClaimNo WITH FRAME MAIN-FRAME.
               END.
            END.
         END.
      END.
      IF pDisplay THEN DO:
         IF NOT Bn_Claim:SENSITIVE THEN
            HIDE LC_ClaimNo IN FRAME MAIN-FRAME.
         Bn_Invoice:SENSITIVE = no.
         END.
      IF LOOKUP(UNPAID.ReferCode,"MCR#,MDR#") > 0 THEN DO:
         FIND INVOICES WHERE INVOICES.InvType = (IF UNPAID.TotalFC < 0 THEN "P" ELSE "R")
                         AND INVOICES.SerialNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
         IF AVAILABLE INVOICES THEN DO:
            ASSIGN LC_InvRef    = INVOICES.ReferCode 
                   LI_InvSerial = INVOICES.SerialNo
                   LC_InvoiceNo = INVOICES.Reference.
            IF pDisplay THEN DO:
               Bn_Invoice:SENSITIVE = yes.
               DISPLAY LC_InvoiceNo WITH FRAME MAIN-FRAME.
            END.
         END.
      END.
      IF pDisplay THEN DO:
         IF NOT Bn_Invoice:SENSITIVE THEN
            HIDE LC_InvoiceNo IN FRAME MAIN-FRAME.
         ASSIGN Bn_PINUnpaid:SENSITIVE = yes
                Bn_AgtUnpaid:SENSITIVE = (UNPAID.Agt_Code <> "")
                Bn_AgtCom:SENSITIVE = (UNPAID.Agt_Code <> "").
      END.
      RUN lib\GetAName.p (UNPAID.Agt_Code, ?, OUTPUT LC_AgtName).
      RUN lib\GetColct.p (UNPAID.Col_Code, ?, OUTPUT LC_ColName).
      RUN lib\GetColct.p (UNPAID.CollectorCode, ?, OUTPUT LC_CollectorName).
      RUN lib\GetFull.p  ("_UNPAID-REFER-CODE", UNPAID.ReferCode, "0", no,
                          OUTPUT LC_RecordType).

      IF pDisplay THEN DO:
         DISPLAY {&LIST-1}.
         IF SUBSTR(UNPAID.CollectorCode,1,1) = "%" AND
         SUBSTR(UNPAID.CollectorCode,2)   = UNPAID.Agt_Code THEN
         ASSIGN UNPAID.CollectorCode:SCREEN-VALUE = "Agent" /* UNPAID.Agt_Code */
                LC_CollectorName:SCREEN-VALUE      = LC_AgtName.
         IF UNPAID.Col_Code = "" THEN 
            ASSIGN UNPAID.Col_Code:SCREEN-VALUE = "" /* UNPAID.Agt_Code */
                   LC_ColName:SCREEN-VALUE      = LC_AgtName.
      END.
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
      LR_SavedRecID = (IF LR_SavedRecID = ? THEN RECID(UNPAID) ELSE LR_SavedRecID).
      FIND B-UNPAID WHERE B-UNPAID.ReferCode = cRefer
                      AND B-UNPAID.SerialNo = iSerial NO-LOCK NO-ERROR.
      IF AVAILABLE B-UNPAID THEN DO:
         OPEN QUERY UNPAID-BRW
              FOR EACH UNPAID WHERE UNPAID.ReferCode = cRefer
                                AND UNPAID.SerialNo = iSerial NO-LOCK,
                     EACH CURRENCY OF UNPAID NO-LOCK,
                     EACH PERSONS OF UNPAID NO-LOCK.
         DISABLE CB_Option CB_Status
                 LC_Product WHEN LC_Product:VISIBLE.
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

