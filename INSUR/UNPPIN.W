&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-UNPAID FOR UNPAID.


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
&SCOPED-DEFINE WHERE-CLAUSE     WHERE UNPAID.PIN = PI_PIN AND UNPAID.Prm_Status >= LC_Status ~
 AND UNPAID.Prm_Status <= LC_StatusEnd NO-LOCK, EACH CURRENCY OF UNPAID NO-LOCK
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          OpenQuery 
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PI_PIN      AS INT          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR PI_PIN       AS INT  INIT 180483 NO-UNDO.
 FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
&ENDIF

DEF VAR P_Action         AS CHAR INIT "View" NO-UNDO.
DEF VAR LC_StatusEnd     AS CHAR INIT "U"    NO-UNDO.
DEF VAR LC_LocalCurrency AS CHAR             NO-UNDO.
DEF VAR LD_UnpaidFC      AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LD_UnpaidLC      AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LC_Type          AS CHAR             NO-UNDO.
DEF VAR LC_Run           AS CHAR             NO-UNDO.
DEF VAR LD_Rate          AS DEC              NO-UNDO.
DEF VAR LD_OutstandFC    AS DEC              NO-UNDO.
DEF VAR LR_PolREC        AS RECID            NO-UNDO.
DEF VAR LC_ReferList     AS CHAR             NO-UNDO.
DEF VAR LC_ReferCodes    AS CHAR             NO-UNDO.
DEF VAR LC_XLSFiles      AS CHAR             NO-UNDO.
DEF VAR cReferCodes      AS CHAR             NO-UNDO.
DEF VAR LL_CanKCLADVCOM  AS LOG              NO-UNDO.

DEF VAR LC_EndNo     AS CHAR NO-UNDO.
DEF VAR LC_ClaimNo   AS CHAR NO-UNDO.
DEF VAR LC_InvoiceNo AS CHAR NO-UNDO.
DEF VAR cNotes       AS CHAR NO-UNDO.
DEF VAR cStatus      AS CHAR NO-UNDO.
DEF VAR cPHolder     AS CHAR NO-UNDO.
DEF VAR LR_SavedRecID AS RECID NO-UNDO.
DEF VAR LL_RSPLicensed AS LOG NO-UNDO.

DEF VAR cFileName    AS CHAR NO-UNDO.
DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM X-STREAM.

DEF TEMP-TABLE COMBRD   NO-UNDO LIKE COMBRD.
DEF TEMP-TABLE T-UNPAID NO-UNDO LIKE UNPAID.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME SUM-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COMBRD CURRENCY UNPAID

/* Definitions for BROWSE SUM-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SUM-BRW CURRENCY.Cur_Short COMBRD.FC_Net ~
COMBRD.FC_TotCom 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUM-BRW 
&Scoped-define QUERY-STRING-SUM-BRW FOR EACH COMBRD NO-LOCK, ~
      EACH CURRENCY OF COMBRD NO-LOCK
&Scoped-define OPEN-QUERY-SUM-BRW OPEN QUERY SUM-BRW FOR EACH COMBRD NO-LOCK, ~
      EACH CURRENCY OF COMBRD NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SUM-BRW COMBRD CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-SUM-BRW COMBRD
&Scoped-define SECOND-TABLE-IN-QUERY-SUM-BRW CURRENCY


/* Definitions for BROWSE UNPAID-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-UNPAID-BRW UNPAID.Prm_Status ~
(IF UNPAID.Policy_No > 0 THEN (UNPAID.Product +  "/"  +  Trim(String(UNPAID.Policy_No,">>>>>>>9"))) ELSE "") ~
CURRENCY.Cur_Short UNPAID.TotalFC ~
(UNPAID.TotalFC - UNPAID.PaidFC - UNPAID.Discount - UNPAID.AddDiscountFC) ~
UNPAID.UnclearedFC 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNPAID-BRW 
&Scoped-define QUERY-STRING-UNPAID-BRW FOR EACH UNPAID ~
      WHERE UNPAID.PIN = PI_PIN ~
 AND UNPAID.Prm_Status >= LC_Status ~
 AND UNPAID.Prm_Status <= LC_StatusEnd NO-LOCK, ~
      EACH CURRENCY OF UNPAID NO-LOCK
&Scoped-define OPEN-QUERY-UNPAID-BRW OPEN QUERY UNPAID-BRW FOR EACH UNPAID ~
      WHERE UNPAID.PIN = PI_PIN ~
 AND UNPAID.Prm_Status >= LC_Status ~
 AND UNPAID.Prm_Status <= LC_StatusEnd NO-LOCK, ~
      EACH CURRENCY OF UNPAID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNPAID-BRW UNPAID CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-UNPAID-BRW UNPAID
&Scoped-define SECOND-TABLE-IN-QUERY-UNPAID-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-UNPAID-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Reports B_Done LC_Status LL_PrintDaysLate ~
LL_PrintUncleared LL_PrintClaimNotes LL_PrintDiscount LL_PrintPaid ~
LL_PrintClaimants CB_Refer UNPAID-BRW LC_Refer Bn_Payments Bn_Subscription ~
Bn_Discount 
&Scoped-Define DISPLAYED-FIELDS UNPAID.ReferCode UNPAID.SerialNo ~
UNPAID.ReferNo CURRENCY.Cur_Short UNPAID.TotalFC UNPAID.PaidFC ~
UNPAID.UnclearedFC UNPAID.Agt_Code UNPAID.CollectorCode UNPAID.Col_Code ~
UNPAID.DueDate UNPAID.PaidDate 
&Scoped-define DISPLAYED-TABLES UNPAID CURRENCY
&Scoped-define FIRST-DISPLAYED-TABLE UNPAID
&Scoped-define SECOND-DISPLAYED-TABLE CURRENCY
&Scoped-Define DISPLAYED-OBJECTS LC_Status LL_PrintDaysLate ~
LL_PrintUncleared LL_PrintClaimNotes LL_PrintDiscount LL_PrintPaid ~
LL_PrintClaimants CB_Refer LC_Refer LI_PIN LC_PINName LC_AgtName ~
LC_CollectorName LC_ColName LI_PHolder LC_PolicyHolder LI_Insured ~
LC_Insured LI_DaysLate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,LinkFields,List-5,List-6                        */
&Scoped-define List-1 RECT-2 LC_Refer Bn_Payments Bn_Subscription ~
Bn_Discount Bn_ViewDetail UNPAID.ReferCode UNPAID.SerialNo UNPAID.ReferNo ~
CURRENCY.Cur_Short UNPAID.TotalFC LD_Discount UNPAID.PaidFC ~
UNPAID.UnclearedFC LD_Outstanding UNPAID.Agt_Code LC_AgtName ~
UNPAID.CollectorCode LC_CollectorName UNPAID.Col_Code LC_ColName ~
UNPAID.DueDate UNPAID.PaidDate LI_DaysLate cPrmStatus 
&Scoped-define LinkFields Bn_LinkDetails cLinkDesc 
&Scoped-define List-5 UNPAID.DueDate UNPAID.PaidDate LI_DaysLate ~
UNPAID.TotalLC UNPAID.PaidLC 
&Scoped-define List-6 SUBFYL.Inception SUBFYL.Expiry 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Discount 
     LABEL "Apply &Discount":L 
     SIZE 32.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_LinkDetails 
     LABEL "View Details..." 
     SIZE 22.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Payments 
     LABEL "&Show Payments":L 
     SIZE 32.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_PrintReport 
     LABEL "Print Report" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reschedule 
     LABEL "Reschedule Payment..." 
     SIZE 32.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reset 
     LABEL "Reset Query" 
     SIZE 19 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Subscription 
     LABEL "Su&bscriptions":L 
     SIZE 32.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Summary 
     LABEL "&Summary by C/y":L 
     SIZE 19.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ViewDetail 
     LABEL "&View Source":L 
     SIZE 32.4 BY 1.14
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

DEFINE VARIABLE CB_Refer AS CHARACTER FORMAT "X(256)":U INITIAL "1- All Types" 
     LABEL "Display" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "1- All Types" 
     DROP-DOWN-LIST
     SIZE 39 BY 1 TOOLTIP "Select Record type"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Refer AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 35.8 BY 1.86
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE cLinkDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Note" 
      VIEW-AS TEXT 
     SIZE 33.8 BY .76
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE cPrmStatus AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 33.8 BY .76
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CollectorName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ColName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61.4 BY .62
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61.4 BY .62
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 67.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolicyHolder AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61.4 BY .62
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Discount AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 22.6 BY .76
     BGCOLOR 0 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Outstanding AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Unpaid" 
      VIEW-AS TEXT 
     SIZE 22.6 BY .76
     BGCOLOR 0 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_DaysLate AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "Days Late" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LI_PHolder AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "Payer" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER INITIAL "U" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Unpaid", "U",
"&Waiting", "W",
"&Paid", "P",
"&Cancelled", "C",
"&Outstanding", "O",
"&All", "A"
     SIZE 15.6 BY 4.48 TOOLTIP "Select Status to List"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.4 BY 1.62.

DEFINE RECTANGLE RECT-144
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.4 BY 4.91.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 90.4 BY 1.76.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.2 BY 6.38.

DEFINE VARIABLE LL_PrintClaimants AS LOGICAL INITIAL no 
     LABEL "Print Claimants" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintClaimNotes AS LOGICAL INITIAL no 
     LABEL "Print Claim Notes" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.2 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintDaysLate AS LOGICAL INITIAL no 
     LABEL "Print Days Late" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.6 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintDiscount AS LOGICAL INITIAL no 
     LABEL "Print Discount" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.6 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintPaid AS LOGICAL INITIAL no 
     LABEL "Print Paid Amount" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.2 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintUncleared AS LOGICAL INITIAL no 
     LABEL "Print Uncleared Amount" 
     VIEW-AS TOGGLE-BOX
     SIZE 26.8 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY SUM-BRW FOR 
      COMBRD, 
      CURRENCY SCROLLING.

DEFINE QUERY UNPAID-BRW FOR 
      UNPAID, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE SUM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUM-BRW MAIN-WIN _STRUCTURED
  QUERY SUM-BRW NO-LOCK DISPLAY
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)":U COLUMN-FGCOLOR 4
      COMBRD.FC_Net COLUMN-LABEL "Due Amount in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<":U
      COMBRD.FC_TotCom COLUMN-LABEL "Due amount in L/Cy" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 54.2 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Unpaid Summary by C/Y at Today's rates".

DEFINE BROWSE UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNPAID-BRW MAIN-WIN _STRUCTURED
  QUERY UNPAID-BRW NO-LOCK DISPLAY
      UNPAID.Prm_Status COLUMN-LABEL "St" FORMAT "X(2)":U COLUMN-FGCOLOR 4
      (IF UNPAID.Policy_No > 0 THEN (UNPAID.Product +  "/"  +  Trim(String(UNPAID.Policy_No,">>>>>>>9"))) ELSE "") COLUMN-LABEL "P o l i c y   No." FORMAT "X(14)":U
            COLUMN-FGCOLOR 4
      CURRENCY.Cur_Short COLUMN-LABEL " C / y" FORMAT "X(7)":U
      UNPAID.TotalFC COLUMN-LABEL "Total Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
      (UNPAID.TotalFC - UNPAID.PaidFC - UNPAID.Discount - UNPAID.AddDiscountFC) COLUMN-LABEL "Unpaid Amout" FORMAT "->>>,>>>,>>>,>>9.99<":U
      UNPAID.UnclearedFC COLUMN-LABEL "Uncleared Amt" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 90.4 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Reports AT ROW 1.57 COL 116.4 HELP
          "Reports"
     B_Done AT ROW 1.57 COL 122 HELP
          "Done"
     LC_Status AT ROW 1.67 COL 96 HELP
          "Select Status" NO-LABEL
     LL_PrintDaysLate AT ROW 2 COL 20
     LL_PrintUncleared AT ROW 2 COL 40.2
     LL_PrintClaimNotes AT ROW 2 COL 71.6
     Bn_PrintReport AT ROW 2.1 COL 3 HELP
          "Outstanding Detailed Report"
     LL_PrintDiscount AT ROW 2.76 COL 20
     LL_PrintPaid AT ROW 2.76 COL 40.2
     LL_PrintClaimants AT ROW 2.76 COL 71.6
     Bn_Summary AT ROW 3.67 COL 2.2 HELP
          "Show Outstanding Summary by C/Y"
     CB_Refer AT ROW 3.76 COL 51.4 COLON-ALIGNED
     UNPAID-BRW AT ROW 4.91 COL 2.2
     SUM-BRW AT ROW 4.91 COL 2.2 HELP
          "Unpaid Summary by C/y"
     LC_Refer AT ROW 8.19 COL 94.2 NO-LABEL
     Bn_Payments AT ROW 16.19 COL 95 HELP
          "Show Payment Details"
     Bn_Subscription AT ROW 17.43 COL 95 HELP
          "Show Policy Subscription Records"
     Bn_Discount AT ROW 18.57 COL 95 HELP
          "Apply / Show Discount"
     Bn_ViewDetail AT ROW 19.71 COL 95 HELP
          "Show Data Source"
     Bn_LinkDetails AT ROW 20.81 COL 51 HELP
          "Show Details"
     Bn_Reset AT ROW 20.81 COL 73.6 HELP
          "Reset Query"
     Bn_Reschedule AT ROW 20.95 COL 95 HELP
          "Reschedule Payment"
     LI_PIN AT ROW 1.1 COL 9.4 COLON-ALIGNED
     LC_PINName AT ROW 1.1 COL 25 NO-LABEL
     UNPAID.ReferCode AT ROW 6.29 COL 104 COLON-ALIGNED FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 16 BY .62
          BGCOLOR 15 FGCOLOR 9 
     UNPAID.SerialNo AT ROW 6.91 COL 104 COLON-ALIGNED FORMAT " >>>>>>>>9"
           VIEW-AS TEXT 
          SIZE 16 BY .62
          BGCOLOR 15 FGCOLOR 9 
     UNPAID.ReferNo AT ROW 7.57 COL 104 COLON-ALIGNED FORMAT " >>>>>>>>>9"
           VIEW-AS TEXT 
          SIZE 16 BY .62
          BGCOLOR 15 FGCOLOR 9 
     CURRENCY.Cur_Short AT ROW 10.14 COL 104 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 22.6 BY .76
          BGCOLOR 0 FGCOLOR 14 
     UNPAID.TotalFC AT ROW 10.91 COL 104 COLON-ALIGNED
          LABEL "Total due" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.6 BY .76
          BGCOLOR 0 FGCOLOR 14 
     LD_Discount AT ROW 11.67 COL 104 COLON-ALIGNED
     UNPAID.PaidFC AT ROW 12.43 COL 104 COLON-ALIGNED
          LABEL "Paid" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.6 BY .76
          BGCOLOR 0 FGCOLOR 14 
     UNPAID.UnclearedFC AT ROW 13.19 COL 104 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.6 BY .76
          BGCOLOR 0 FGCOLOR 14 
     LD_Outstanding AT ROW 13.95 COL 104 COLON-ALIGNED
     UNPAID.Agt_Code AT ROW 14.71 COL 14.4 COLON-ALIGNED FORMAT " x(4)"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_AgtName AT ROW 14.71 COL 29.2 COLON-ALIGNED NO-LABEL
     UNPAID.CollectorCode AT ROW 15.38 COL 14.4 COLON-ALIGNED FORMAT " X(8)"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_CollectorName AT ROW 15.38 COL 29.2 COLON-ALIGNED NO-LABEL
     UNPAID.Col_Code AT ROW 16.05 COL 14.4 COLON-ALIGNED
          LABEL "Dispatcher" FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 15 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 129 BY 21.24
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_ColName AT ROW 16.05 COL 29.2 COLON-ALIGNED NO-LABEL
     LI_PHolder AT ROW 16.71 COL 14.4 COLON-ALIGNED
     LC_PolicyHolder AT ROW 16.71 COL 29.2 COLON-ALIGNED NO-LABEL
     LI_Insured AT ROW 17.38 COL 14.4 COLON-ALIGNED
     LC_Insured AT ROW 17.38 COL 29.2 COLON-ALIGNED NO-LABEL
     UNPAID.DueDate AT ROW 18.14 COL 14.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     UNPAID.PaidDate AT ROW 18.14 COL 38.4 COLON-ALIGNED
          LABEL "Paid on"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     LI_DaysLate AT ROW 18.14 COL 68 COLON-ALIGNED
     SUBFYL.Inception AT ROW 18.91 COL 14.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 4 
     SUBFYL.Expiry AT ROW 18.91 COL 38.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 4 
     UNPAID.TotalLC AT ROW 18.91 COL 68 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.6 BY .62 TOOLTIP "Total in Local C/y"
          BGCOLOR 0 FGCOLOR 15 
     UNPAID.PaidLC AT ROW 19.52 COL 68 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 22.6 BY .62 TOOLTIP "Paid in Local C/Y"
          BGCOLOR 0 FGCOLOR 15 
     cPrmStatus AT ROW 20 COL 14.4 COLON-ALIGNED
     cLinkDesc AT ROW 21 COL 10.2
     RECT-144 AT ROW 1.38 COL 93.4
     RECT-145 AT ROW 1.81 COL 2.2
     RECT-1 AT ROW 1.38 COL 112.4
     RECT-2 AT ROW 15.86 COL 93
     " Show" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 1.05 COL 94.4
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 129 BY 21.24
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-UNPAID B "?" ? ims UNPAID
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Unpaid by Client"
         COLUMN             = 18
         ROW                = 2.71
         HEIGHT             = 21.24
         WIDTH              = 129.2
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
/* BROWSE-TAB UNPAID-BRW CB_Refer MAIN-FRAME */
/* BROWSE-TAB SUM-BRW UNPAID-BRW MAIN-FRAME */
/* SETTINGS FOR FILL-IN UNPAID.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR BUTTON Bn_Discount IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_LinkDetails IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
ASSIGN 
       Bn_LinkDetails:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Payments IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_PrintReport IN FRAME MAIN-FRAME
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
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_Summary IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Summary:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_ViewDetail IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN cLinkDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 4                                       */
ASSIGN 
       cLinkDesc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.CollectorCode IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPAID.Col_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN cPrmStatus IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       cPrmStatus:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN UNPAID.DueDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR FILL-IN SUBFYL.Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       SUBFYL.Expiry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       SUBFYL.Inception:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CollectorName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_ColName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PolicyHolder IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_Refer IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Refer:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LD_Discount IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LD_Outstanding IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LI_DaysLate IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Insured:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_PHolder IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_PHolder:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNPAID.PaidDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 5 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN UNPAID.PaidFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.PaidLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-FORMAT                                    */
ASSIGN 
       UNPAID.PaidLC:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-144 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN UNPAID.ReferCode IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPAID.ReferNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPAID.SerialNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR BROWSE SUM-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       SUM-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.TotalFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.TotalLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-FORMAT                                    */
ASSIGN 
       UNPAID.TotalLC:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.UnclearedFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUM-BRW
/* Query rebuild information for BROWSE SUM-BRW
     _TblList          = "ims.COMBRD,ims.CURRENCY OF ims.COMBRD"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.COMBRD.FC_Net
"COMBRD.FC_Net" "Due Amount in C/Y" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.COMBRD.FC_TotCom
"COMBRD.FC_TotCom" "Due amount in L/Cy" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE SUM-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNPAID-BRW
/* Query rebuild information for BROWSE UNPAID-BRW
     _TblList          = "ims.UNPAID,ims.CURRENCY OF ims.UNPAID"
     _Options          = "NO-LOCK"
     _Where[1]         = "UNPAID.PIN = PI_PIN
 AND UNPAID.Prm_Status >= LC_Status
 AND UNPAID.Prm_Status <= LC_StatusEnd"
     _FldNameList[1]   > ims.UNPAID.Prm_Status
"UNPAID.Prm_Status" "St" "X(2)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF UNPAID.Policy_No > 0 THEN (UNPAID.Product +  ""/""  +  Trim(String(UNPAID.Policy_No,"">>>>>>>9""))) ELSE """")" "P o l i c y   No." "X(14)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.UNPAID.TotalFC
"UNPAID.TotalFC" "Total Amount" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(UNPAID.TotalFC - UNPAID.PaidFC - UNPAID.Discount - UNPAID.AddDiscountFC)" "Unpaid Amout" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.UNPAID.UnclearedFC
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
ON CHOOSE OF Bn_LinkDetails IN FRAME MAIN-FRAME /* View Details... */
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


&Scoped-define SELF-NAME Bn_PrintReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintReport MAIN-WIN
ON CHOOSE OF Bn_PrintReport IN FRAME MAIN-FRAME /* Print Report */
DO:
   RUN ExportToExcel.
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
   RUN acc\SubFyl.w (LR_PolREC, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Summary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Summary MAIN-WIN
ON CHOOSE OF Bn_Summary IN FRAME MAIN-FRAME /* Summary by C/y */
DO:
   ASSIGN LD_UnpaidLC = 0
          LD_UnpaidFC = 0
          Bn_PrintReport:SENSITIVE = no
          B_Reports:SENSITIVE = no.
   FIND FIRST COMBRD NO-LOCK NO-ERROR.
   IF AVAILABLE COMBRD AND
      COMBRD.BrdDate = PI_PIN THEN DO:
      RUN ShowSummary.
      RETURN.
   END.
   FOR EACH COMBRD:
       DELETE COMBRD.
   END.
   GET FIRST UNPAID-BRW.
   DO WHILE AVAILABLE UNPAID:
      RUN lib\GetCYRat.p (TODAY, UNPAID.Cur_Code, OUTPUT LD_Rate).
      ASSIGN LD_Outstanding = UNPAID.TotalFC - UNPAID.PaidFC - 
                              (UNPAID.Discount + UNPAID.AddDiscountFC)
             LD_OutstandFC  = ROUND(LD_Outstanding * LD_Rate, CURRENCY.Nbr_Dec)
             LI_WORK = INTEGER(UNPAID.Cur_Code)
             LD_UnpaidFC [ LI_Work ] = LD_UnpaidFC [ LI_Work ] + LD_OutstandFC
             LD_UnpaidLC [ LI_Work ] = LD_UnpaidLC [ LI_Work ] + LD_Outstanding.
      GET NEXT UNPAID-BRW.
   END.
   /****
   FOR EACH UNPAID WHERE UNPAID.PIN        = PI_PIN
                     AND UNPAID.Prm_Status = "U" NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = UNPAID.Cur_Code NO-LOCK:
       RUN lib\GetCYRat.p (TODAY, UNPAID.Cur_Code, OUTPUT LD_Rate).
       ASSIGN LD_Outstanding = UNPAID.TotalFC - UNPAID.PaidFC - 
                               (UNPAID.Discount + UNPAID.AddDiscountFC)
              LD_OutstandFC  = ROUND(LD_Outstanding * LD_Rate, CURRENCY.Nbr_Dec)
              LI_WORK = INTEGER(UNPAID.Cur_Code)
              LD_UnpaidFC [ LI_Work ] = LD_UnpaidFC [ LI_Work ] + LD_OutstandFC
              LD_UnpaidLC [ LI_Work ] = LD_UnpaidLC [ LI_Work ] + LD_Outstanding.
   END.
   ***/
   DO LI_Work = 1 TO 99:
      IF LD_UnpaidFC [LI_Work] = 0 AND
         LD_UnpaidLC [LI_Work] = 0 THEN NEXT.
      CREATE COMBRD.
      ASSIGN COMBRD.BordSerNo = LI_Work
             COMBRD.Agt_Code  = ""
             COMBRD.BrdDate   = PI_PIN
             COMBRD.Cur_Code  = STRING(LI_Work,"99")
             COMBRD.FC_TotCom = LD_UnpaidFC [LI_Work]
             COMBRD.FC_Net    = LD_UnpaidLC [LI_Work].
   END.
   RUN ShowSummary.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ViewDetail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ViewDetail MAIN-WIN
ON CHOOSE OF Bn_ViewDetail IN FRAME MAIN-FRAME /* View Source */
DO:
   IF LC_Run <> "" THEN DO:
      RUN VALUE(LC_Run) (SUBSTR(UNPAID.Col_Code,2), UNPAID.SerialNo).
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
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


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
  ASSIGN LC_Status.

  RUN insur\reports\R-Unpaid.w (LI_Pin, LC_Status).
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Refer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Refer MAIN-WIN
ON VALUE-CHANGED OF CB_Refer IN FRAME MAIN-FRAME /* Display */
DO:
   ASSIGN CB_Refer
          LI_Work = LOOKUP(CB_Refer, LC_ReferList).
   IF LI_Work > 1 THEN DO:
      cReferCodes = ENTRY(LI_Work, LC_ReferCodes,"|").
   END.
   ELSE DO:
      cReferCodes = "".
   END.
   FOR EACH COMBRD:
       DELETE COMBRD.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Status MAIN-WIN
ON VALUE-CHANGED OF LC_Status IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   CASE {&SELF-NAME}:
        WHEN "A" THEN ASSIGN LC_Status    = ""
                             LC_StatusEnd = "Z".
        WHEN "O" THEN ASSIGN LC_Status    = "U"
                             LC_StatusEnd = "W".
        OTHERWISE     ASSIGN LC_Status    = {&SELF-NAME}
                             LC_StatusEnd = {&SELF-NAME}.
   END CASE.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintClaimants
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintClaimants MAIN-WIN
ON VALUE-CHANGED OF LL_PrintClaimants IN FRAME MAIN-FRAME /* Print Claimants */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintClaimNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintClaimNotes MAIN-WIN
ON VALUE-CHANGED OF LL_PrintClaimNotes IN FRAME MAIN-FRAME /* Print Claim Notes */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintDaysLate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintDaysLate MAIN-WIN
ON VALUE-CHANGED OF LL_PrintDaysLate IN FRAME MAIN-FRAME /* Print Days Late */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintDiscount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintDiscount MAIN-WIN
ON VALUE-CHANGED OF LL_PrintDiscount IN FRAME MAIN-FRAME /* Print Discount */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintPaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintPaid MAIN-WIN
ON VALUE-CHANGED OF LL_PrintPaid IN FRAME MAIN-FRAME /* Print Paid Amount */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintUncleared
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintUncleared MAIN-WIN
ON VALUE-CHANGED OF LL_PrintUncleared IN FRAME MAIN-FRAME /* Print Uncleared Amount */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SUM-BRW
&Scoped-define SELF-NAME SUM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUM-BRW MAIN-WIN
ON LEAVE OF SUM-BRW IN FRAME MAIN-FRAME
DO:
   HIDE SELF IN FRAME MAIN-FRAME.
   VIEW UNPAID-BRW
        Bn_Summary
        Bn_ViewDetail
        Bn_Subscription
        Bn_Payments.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
   APPLY "ENTRY" TO UNPAID-BRW.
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
ON ENTRY OF UNPAID-BRW IN FRAME MAIN-FRAME
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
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
    DEFINE VARIABLE LC_Tooltip AS CHARACTER  NO-UNDO.
  
    ASSIGN  LC_Tooltip = "".
    IF AVAILABLE UNPAID THEN DO WITH FRAME MAIN-FRAME:
      
        /*test for the tooltip*/
      IF  UNPAID.Prm_Status = "C" AND UNPAID.ReferCode = "ADV#" THEN DO:
          ASSIGN LC_Tooltip = UNPAID.OtherData
            LC_Tooltip = REPLACE(LC_Tooltip,"|"," ").
            LC_ToolTip = REPLACE(LC_Tooltip,"=",":").
      END.
      FIND CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE"
                   AND CODES.Code     = UNPAID.ReferCode NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CODES THEN 
         ASSIGN LC_Refer = "**ERROR**"
                LC_Type  = ?
                LC_Run   = "".
      ELSE
         ASSIGN LC_Refer = CODES.Eng_Full + " (" + CODES.Frn_Short + ")"
                LC_Type  = CODES.Frn_Short
                LC_Run   = CODES.Arb_Full.

     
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
      IF LL_RSPLicensed THEN DO:
         /*Bn_CancelADV:SENSITIVE = NO.*/
         Bn_Reschedule:SENSITIVE = (UNPAID.Prm_Status = "U") AND
                                   (UNPAID.UnclearedFC = 0) AND
                                   (LD_Outstanding <> 0).
      END.
      DISPLAY {&LIST-5}.
      ASSIGN Bn_ViewDetail:SENSITIVE  = (LC_Run <> "")
             Bn_PrintReport:SENSITIVE = (ENTRY(1, Bn_PrintReport:PRIVATE-DATA) = "1")
             B_Reports:SENSITIVE = (ENTRY(1, B_Reports:PRIVATE-DATA) = "1")
             LD_Discount    = UNPAID.Discount + UNPAID.AddDiscountFC 
             LD_Outstanding = UNPAID.TotalFC - UNPAID.PaidFC - LD_Discount
             Bn_Payments:SENSITIVE = (UNPAID.PaidFC <> 0)
             LI_Work = (IF UNPAID.TotalFC > 0 THEN 11 ELSE 10)
             cPrmStatus = ENTRY(INDEX("CPUW",UNPAID.Prm_Status) + 1, ",Cancelled,Paid,Unpaid,Waiting")
             UNPAID.TotalFC:FGCOLOR     = LI_Work
             UNPAID.PaidFC:FGCOLOR      = LI_Work
             LD_Discount:FGCOLOR        = LI_Work
             UNPAID.UnclearedFC:FGCOLOR = LI_Work
             LD_Outstanding:FGCOLOR     = LI_Work
             LI_DaysLate                = (IF UNPAID.Prm_Status = "U"
                                              THEN TODAY - UNPAID.DueDate
                                              ELSE UNPAID.PaidDate - UNPAID.DueDate)
             LI_DaysLate = (IF LI_DaysLate < 0 THEN 0 ELSE LI_DaysLate).
      IF INDEX("SP",LC_Type) = 0 THEN DO:
         HIDE UNPAID.Agt_Code UNPAID.CollectorCode UNPAID.Col_Code
              LC_CollectorName LC_ColName LI_PHolder LI_Insured
              LC_PolicyHolder LC_Insured SUBFYL.Inception SUBFYL.Expiry.
         ASSIGN LC_AgtName = LC_Refer + " " + UNPAID.ReferCode + 
                             TRIM(STRING(UNPAID.SerialNo,">>>,>>>,>>9"))
                Bn_Subscription:SENSITIVE = no
                Bn_Discount:SENSITIVE     = no
                Bn_ViewDetail:SENSITIVE   = (LC_Run <> "").
         DISPLAY Bn_Discount Bn_Payments Bn_Subscription Bn_ViewDetail
                 UNPAID.ReferCode UNPAID.ReferNo UNPAID.SerialNo
                 LC_Refer
                 LC_AgtName
                 CURRENCY.Cur_Short
                 UNPAID.PaidDate
                 UNPAID.SerialNo
                 LD_Discount
                 LD_Outstanding UNPAID.PaidFC UNPAID.TotalFC UNPAID.UnclearedFC
                 {&LIST-5}.
         RETURN.
      END.
      ELSE DO:
         ASSIGN Bn_ViewDetail:SENSITIVE = no.
         IF LC_Type = "S" THEN DO:
            FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
            IF AVAILABLE SUBFYL THEN DO:
               DISPLAY SUBFYL.Inception SUBFYL.Expiry WITH FRAME MAIN-FRAME.
               ASSIGN Bn_Discount:SENSITIVE = (SUBFYL.FC_Net > 0) AND
                                               UNPAID.ReferCode = "POL#".
               FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
               IF AVAILABLE POLCOM THEN DO:
                  ASSIGN LI_PHolder = POLCOM.PIN 
                         LI_Insured = POLCOM.InsPIN.
                  IF LI_PHolder = 0 THEN 
                     LC_PolicyHolder = "".
                  ELSE
                     RUN lib\GetPName.p (LI_PHolder, no, OUTPUT LC_PolicyHolder).
                  IF LI_PHolder <> LI_Insured THEN
                     RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_Insured).
                  ELSE
                     ASSIGN LC_Insured = LC_PolicyHolder.
               END.
               ELSE DO:
                  ASSIGN LI_PHolder = 0
                         LI_Insured = 0
                         LC_PolicyHolder = ""
                         LC_Insured      = "".
               END.
            END.
            ELSE DO:
               HIDE SUBFYL.Inception SUBFYL.Expiry.
               ASSIGN LI_PHolder = 0
                      LI_Insured = 0
                      LC_PolicyHolder = ""
                      LC_Insured      = "".
            END.
         END.
         ELSE DO:
            ASSIGN Bn_Discount:SENSITIVE = no.
            HIDE SUBFYL.Inception SUBFYL.Expiry.
            FIND POLCOM WHERE POLCOM.Pol_SerNo = UNPAID.ReferNo NO-LOCK NO-ERROR.
            IF AVAILABLE POLCOM THEN DO:
               ASSIGN LI_PHolder = POLCOM.PIN 
                      LI_Insured = POLCOM.InsPIN.
               IF LI_PHolder = 0 THEN 
                  LC_PolicyHolder = "".
               ELSE
                  RUN lib\GetPName.p (LI_PHolder, no, OUTPUT LC_PolicyHolder).
               IF LI_PHolder <> LI_Insured THEN
                  RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_Insured).
               ELSE
                  ASSIGN LC_Insured = LC_PolicyHolder.
            END.
            ELSE DO:
               ASSIGN LI_PHolder = 0
                      LI_Insured = 0
                      LC_PolicyHolder = ""
                      LC_Insured      = "".
            END.
         END.
         DISPLAY LI_PHolder      LI_Insured
                 LC_PolicyHolder LC_Insured.
         ASSIGN Bn_Discount:SENSITIVE = (UNPAID.Prm_Status <> "U") OR
                                        (ENTRY(1,Bn_Discount:PRIVATE-DATA) = "1")
                Bn_Discount:LABEL     = (IF UNPAID.Prm_Status = "U"
                                            THEN "Apply &Discount"
                                            ELSE "Show &Discount")
                Bn_Discount:TOOLTIP   = (IF UNPAID.Prm_Status = "U"
                                            THEN "Apply Discount"
                                            ELSE "Show Discount").
      END.
      RUN lib\GetAName.p (UNPAID.Agt_Code, ?, OUTPUT LC_AgtName).
      RUN lib\GetColct.p (UNPAID.Col_Code, ?, OUTPUT LC_ColName).
      RUN lib\GetColct.p (UNPAID.CollectorCode, ?, OUTPUT LC_CollectorName).
      IF SUBSTR(UNPAID.CollectorCode,1,1) = "$" THEN DO:
         FIND BANKBR WHERE BANKBR.BankNo   = INTEGER(SUBSTR(UNPAID.CollectorCode,2,3))
                       AND BANKBR.BranchNo = INTEGER(SUBSTR(UNPAID.CollectorCode,5,3))
                        NO-LOCK NO-ERROR.
         IF AVAILABLE BANKBR 
            THEN ASSIGN LC_CollectorName = "Branch: " + BANKBR.BranchName.
            ELSE ASSIGN LC_CollectorName = "Branch: Not Found!".
      END.
      DISPLAY {&LIST-1}.
      IF SUBSTR(UNPAID.CollectorCode,1,1) = "%" AND
         SUBSTR(UNPAID.CollectorCode,2)   = UNPAID.Agt_Code THEN
         ASSIGN UNPAID.CollectorCode:SCREEN-VALUE = "Agent" /* UNPAID.Agt_Code */
                LC_CollectorName:SCREEN-VALUE     = LC_AgtName.
      IF SUBSTR(UNPAID.Col_Code,1,1) = "%" AND
         SUBSTR(UNPAID.Col_Code,2)   = UNPAID.Agt_Code THEN
         ASSIGN UNPAID.Col_Code:SCREEN-VALUE = "Agent" /* UNPAID.Agt_Code */
                LC_ColName:SCREEN-VALUE     = LC_AgtName.
      IF UNPAID.Col_Code = "" THEN 
         ASSIGN UNPAID.Col_Code:SCREEN-VALUE = "" /* UNPAID.Agt_Code */
                LC_ColName:SCREEN-VALUE      = LC_AgtName.

      IF UNPAID.ReferCode <> "PAR#" THEN DO:
         FIND POLCOM WHERE POLCOM.Rec_Type  = "1"
                       AND POLCOM.Product   = UNPAID.Product
                       AND POLCOM.Policy_No = UNPAID.Policy_No NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM THEN DO:
            ASSIGN Bn_Subscription:SENSITIVE = yes
                   LR_PolREC = RECID(POLCOM).
         END.
         ELSE DO:
            ASSIGN Bn_Subscription:SENSITIVE = no
                   LR_PolREC = ?.
         END.
      END.
      ELSE DO:
         ASSIGN Bn_Subscription:SENSITIVE = no
                LR_PolREC = RECID(POLCOM).
         HIDE UNPAID.Agt_Code UNPAID.CollectorCode UNPAID.Col_Code
              LC_CollectorName LC_ColName.
         ASSIGN LC_AgtName = LC_Refer + " " + UNPAID.ReferCode + 
                             TRIM(STRING(UNPAID.SerialNo,">>>,>>>,>>9"))
                Bn_Subscription:SENSITIVE = no
                Bn_Discount:SENSITIVE     = no.
         DISPLAY UNPAID.ReferCode UNPAID.ReferNo UNPAID.SerialNo
                 LC_Refer
                 LC_AgtName
                 CURRENCY.Cur_Short
                 UNPAID.PaidDate
                 UNPAID.SerialNo
                 LD_Discount
                 LD_Outstanding UNPAID.PaidFC UNPAID.TotalFC UNPAID.UnclearedFC.
      END.
      IF LOOKUP(UNPAID.ReferCode,"POL#,REF#") > 0 THEN DO:
         FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
         IF AVAILABLE SUBFYL THEN DO:
            IF SUBFYL.Endors_No = 0 THEN
               LC_Refer:SCREEN-VALUE = "First " + LC_Refer.
            ELSE
               LC_Refer:SCREEN-VALUE = LC_Refer + chr(10) + "E# " + TRIM(STRING(SUBFYL.Endors_No)).
         END.
      END.
   END.
   ELSE DO:
      ASSIGN Bn_PrintReport:SENSITIVE = no
             B_Reports:SENSITIVE = no.
       /*Mirna*/
    
      HIDE {&LIST-1} LC_Refer SUBFYL.Inception SUBFYL.Expiry LI_PHolder LC_PolicyHolder
           LI_Insured LC_Insured {&LIST-5} cLinkDesc Bn_LinkDetails Bn_Reschedule.
     
      END.
   RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SUM-BRW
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
   ASSIGN cOrgXLS     = GetProgram ("acc\reports\UnpPIN.xls", GL_Develop)
          cXLSFile    = GC_Dir + "UnpPIN.xls"
          cXLSCaption = "Payer Unpaid List as at: " + STRING(TODAY,"99/99/9999")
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
  DISPLAY LC_Status LL_PrintDaysLate LL_PrintUncleared LL_PrintClaimNotes 
          LL_PrintDiscount LL_PrintPaid LL_PrintClaimants CB_Refer LC_Refer 
          LI_PIN LC_PINName LC_AgtName LC_CollectorName LC_ColName LI_PHolder 
          LC_PolicyHolder LI_Insured LC_Insured LI_DaysLate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE UNPAID THEN 
    DISPLAY UNPAID.ReferCode UNPAID.SerialNo UNPAID.ReferNo UNPAID.TotalFC 
          UNPAID.PaidFC UNPAID.UnclearedFC UNPAID.Agt_Code UNPAID.CollectorCode 
          UNPAID.Col_Code UNPAID.DueDate UNPAID.PaidDate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Reports B_Done LC_Status LL_PrintDaysLate LL_PrintUncleared 
         LL_PrintClaimNotes LL_PrintDiscount LL_PrintPaid LL_PrintClaimants 
         CB_Refer UNPAID-BRW LC_Refer Bn_Payments Bn_Subscription Bn_Discount 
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
   ASSIGN cFileName = GC_Dir + "UnpPIN.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   GET FIRST UNPAID-BRW NO-LOCK.
   DO WHILE AVAILABLE UNPAID:
      RUN SetRecord.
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
           WHEN "COM#" THEN cRefer = "Comission Bord. ".
           WHEN "OPF#" THEN cRefer = "Collection Fee".
           WHEN "RSP#" THEN cRefer = "Rescheduled " + 
                                     (IF TRIM(LC_EndNo) <> "" 
                                         THEN ("End# " + LC_EndNo)
                                         ELSE "").
           WHEN "RSA#" THEN cRefer = "Rescheduled Amount".
           WHEN "RSL#" THEN cRefer = "Loan Payment".
           WHEN "LON#" THEN cRefer = "Initial Loan".
           WHEN "ADV#" THEN cRefer = "Adv/Commission".
           WHEN "MCR#" THEN cRefer = "Pay.Inv# " + LC_InvoiceNo.
           WHEN "MDR#" THEN cRefer = "Rec.Inv# " + LC_InvoiceNo.
      END CASE.
      
      EXPORT STREAM X-STREAM DELIMITER ","
             (IF UNPAID.Product <> "" THEN TRIM(UNPAID.Product) + "/" + TRIM(STRING(UNPAID.Policy_No)) ELSE "")
             cPHolder
             cRefer
             (IF UNPAID.DueDate <> ? THEN " " + STRING(UNPAID.DueDate,"99/99/9999") ELSE "")
             CURRENCY.Cur_Short
             UNPAID.TotalFC 
             (IF UNPAID.Prm_Status <> "C" THEN LD_Outstanding ELSE 0)
             cNotes 
              .
       iXnRec = iXnRec + 1.
      GET NEXT UNPAID-BRW NO-LOCK.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "UnpPINHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   EXPORT STREAM X-STREAM DELIMITER ","
          "Payer: " + TRIM(STRING(LI_PIN)) + " - " + LC_PINName.
   EXPORT STREAM X-STREAM DELIMITER ","
          CB_Refer:SCREEN-VALUE.
   CASE LC_Status:SCREEN-VALUE:
        WHEN "U" THEN LC_Work = "UNPAID".
        WHEN "W" THEN LC_Work = "WAITING".
        WHEN "P" THEN LC_Work = "PAID".
        WHEN "C" THEN LC_Work = "CANCELLED".
        WHEN "O" THEN LC_Work = "OUTSTANDING".
        WHEN "A" THEN LC_Work = "All Records".
   END CASE.
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "UnpPINHdr.txt" + "," + 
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
   
   IF cReferCodes = "" THEN DO:
      OPEN QUERY UNPAID-BRW
           FOR EACH UNPAID 
                    {&WHERE-CLAUSE}
                 BY UNPAID.DueDate.
   END.
   ELSE DO:
      OPEN QUERY UNPAID-BRW
           FOR EACH UNPAID WHERE UNPAID.PIN = PI_PIN 
                             AND UNPAID.Prm_Status >= LC_Status
                             AND UNPAID.Prm_Status <= LC_StatusEnd 
                             AND LOOKUP(UNPAID.ReferCode, cReferCodes) > 0 NO-LOCK, 
               EACH CURRENCY OF UNPAID NO-LOCK
                 BY UNPAID.DueDate.
   END.
   GET FIRST UNPAID-BRW NO-LOCK.
   IF AVAILABLE UNPAID THEN DO:
      IF (LC_Status = "U" AND LC_StatusEnd = "U") THEN
         ASSIGN Bn_Summary:SENSITIVE = yes
                Bn_Summary:VISIBLE   = yes.
      ELSE
         ASSIGN Bn_Summary:VISIBLE = no.
      REPOSITION UNPAID-BRW TO RECID RECID(UNPAID) NO-ERROR.
   END.
   ELSE DO:
      ASSIGN Bn_Summary:VISIBLE = no.
   END.
   APPLY "ENTRY" TO UNPAID-BRW.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport MAIN-WIN 
PROCEDURE PrintReport :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
END.
RETURN "".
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
   ENABLE CB_Refer LC_Status.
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
      (UNPAID.LinkReferCode = "RSP#" AND
       LOOKUP(UNPAID.LinkReferCode,"POL#,REF#") > 0) THEN DO:
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = (IF UNPAID.ReferCode = "RSP#"
                                               THEN UNPAID.LinkSerialNo
                                               ELSE UNPAID.SerialNo) NO-LOCK NO-ERROR.
      IF AVAILABLE SUBFYL THEN DO:
         LC_EndNo = TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>>")).
         IF UNPAID.Prm_Status = "U" AND
            UNPAID.ReferCOde <> "RSP#" THEN
            LI_DaysLate = TODAY - SUBFYL.Issued.
         ELSE
            LI_DaysLate = TODAY - UNPAID.DueDate.
      END.
   END.
      
   IF UNPAID.Product <> "" AND
      UNPAID.Policy_No <> 0 THEN DO:
      FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "1" 
                          AND POLCOM.Product  = UNPAID.Product
                          AND POLCOM.Policy_No = UNPAID.Policy_No NO-LOCK NO-ERROR.
      IF AVAILABLE POLCOM THEN DO:
         cPHolder = TRIM(STRING(POLCOM.PIN)) + " - " + POLCOM.PolicyName.
         IF POLCOM.PIN <> POLCOM.InsPIN THEN DO:
            RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_Insured).
            IF RETURN-VALUE = "" THEN
               cPHolder = cPHolder + " / " + TRIM(STRING(POLCOM.InsPIN)) + " - " + LC_Insured.
         END.
         RUN lib\GetFFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT cStatus).
         cStatus = ENTRY(2,cStatus).
      END.
      ELSE DO:
         ASSIGN cPHolder = "Policy Not Found!".
      END.
   END.
      
   IF LOOKUP(UNPAID.ReferCode,"CPA#,CPD#,CRA#,CRD#,PCF#,XPF#") > 0 THEN DO:
      FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = UNPAID.SerialNo NO-LOCK NO-ERROR.
      IF AVAILABLE CLAIMDET THEN DO:
         FIND CLAIMS WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo NO-LOCK NO-ERROR.
         IF AVAILABLE CLAIMS THEN DO:
            ASSIGN LI_ClaimSerNo = CLAIMS.ClaimSerNo
                   LC_ClaimNo = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo))
                   cNotes = (IF LL_PrintClaimants AND
                                CLAIMDET.ClaimantName <> "" 
                                THEN CLAIMDET.ClaimantName + "; "
                                ELSE "") +
                            (IF LL_PrintClaimNotes THEN CLAIMS.ClaimDesc ELSE "")
                   cNotes = REPLACE(cNotes, chr(10), " ")
                   cNotes = REPLACE(cNotes, chr(13), " ")
                   cNotes = REPLACE(cNotes, ",", " ")
                   .
         END.
      END.
   END.
      
   IF UNPAID.ReferCode = "COM#" THEN DO:
      FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
      IF AVAILABLE COMBRD THEN DO:
         ASSIGN cNotes = "Bordereau: " + STRING(COMBRD.BrdDate,"9999/99").
      END.
   END.
    
   IF UNPAID.ReferCode = "ADV#" THEN DO:
      FIND COMADV WHERE COMADV.AdvSerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
      IF AVAILABLE COMADV THEN DO:
         ASSIGN LC_InvoiceNo = (IF COMADV.RecType = "0" THEN "Adv/Com." ELSE "Adjust/Com.")
                cNotes = REPLACE(COMADV.AdjDetails,",","").
      END.
   END.

   IF LOOKUP(UNPAID.ReferCode,"MCR#,MDR#") > 0 THEN DO:
      FIND INVOICES WHERE INVOICES.InvType = (IF UNPAID.TotalFC < 0 THEN "P" ELSE "R")
                      AND INVOICES.SerialNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
      IF AVAILABLE INVOICES THEN DO:
         ASSIGN LC_InvRef    = INVOICES.ReferCode 
                LI_InvSerial = INVOICES.SerialNo
                LC_InvoiceNo = INVOICES.Reference
                cNotes = REPLACE(INVOICES.InvDesc, chr(10), " ")
                cNotes = REPLACE(cNotes, chr(13), " ")
                cNotes = REPLACE(cNotes, ",", " ").
      END.
   END.

   IF LL_PrintDiscount AND
      LD_Discount <> 0 THEN
      cNotes = cNotes + " (Discount: " + TRIM(STRING(LD_Discount)) + ")".
   
   IF LL_PrintPaid AND
      UNPAID.PaidFC <> 0 THEN
      cNotes = cNotes + " (Paid: " + TRIM(STRING(UNPAID.PaidFC)) + 
                      (IF UNPAID.PaidDate <> ? 
                          THEN (" on: " + STRING(UNPAID.PaidDate,"99/99/9999"))
                          ELSE "" ) 
                      + ")".
      
   IF LL_PrintUncleared AND
      UNPAID.UnclearedFC <> 0 THEN
      cNotes = cNotes + " (Uncleared: " + TRIM(STRING(UNPAID.UnclearedFC)) + ")".
 
   IF LL_PrintDaysLate AND
      UNPAID.Prm_Status <> "C" AND
      LI_DaysLate > 0 THEN
      cNotes = cNotes + "(" + TRIM(STRING(LI_DaysLate)) + " days Late)".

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
           LC_ReferList  = "1- All Types,2- Premiums Related,3- Claim Transactions,4- Claim Fees,5- Commissions,6- Payable/Receivable Invoices"
           LC_ReferCodes = "|POL#,REF#,RSP#,OPF#,APS#,PAR#,LOP#,SRV#|CPA#,CPD#,CRA#,CRD#|PCF#|ADV#,COM#,COL#|MCR#,MDR#,RSA#,RSL#"
           LC_XLSFiles   = "Unpaid.xls|Unpaid.xls|UnpClaim.xls|UnpFees.xls|Unpaid.xls|Unpaid.xls"
           LR_SavedRecID = ?.
    FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
    
    ASSIGN MAIN-WIN:TITLE = "Unpaid by Client"
           LI_PIN         = PERSONS.PIN
           CB_Refer:LIST-ITEMS = LC_ReferList
           CB_Refer = ENTRY(1, LC_ReferList)
           LC_PINName     = {incl\FullName.i}.
    
    RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    ASSIGN LC_LocalCurrency = ENTRY(2,LC_Work).
    UNPAID-BRW:SET-REPOSITIONED-ROW(5,"CONDITIONAL").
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
                     EACH CURRENCY OF UNPAID NO-LOCK.
         DISABLE CB_Refer LC_Status.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowSummary MAIN-WIN 
PROCEDURE ShowSummary :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
   DO WITH FRAME MAIN-FRAME:
      HIDE UNPAID-BRW Bn_Summary Bn_Payments Bn_ViewDetail Bn_Subscription
           {&LIST-1} {&LIST-5} LI_Insured LC_Insured Bn_Reschedule
           LC_Refer SUBFYL.Inception SUBFYL.Expiry LI_PHolder LC_PolicyHolder.
      OPEN QUERY SUM-BRW
             FOR EACH COMBRD NO-LOCK,
                 EACH CURRENCY WHERE CURRENCY.Cur_Code = COMBRD.Cur_Code NO-LOCK.
      DISPLAY SUM-BRW.
      ENABLE  SUM-BRW.
      GET FIRST SUM-BRW NO-LOCK.
      REPOSITION SUM-BRW TO RECID RECID(COMBRD).
      APPLY "ENTRY" TO SUM-BRW.
   END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

