&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-COMFILE NO-UNDO LIKE COMFILE.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
         File: acc\CashOpr.w
  Description: Cash Operations
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

{incl\sysvar.i}
{incl\Process.i}            /* Variables used to Disbale/Enable Menu Item */
{incl\GetProg.i}

&SCOPED-DEFINE MODULE        CASHOPR
/** for report builder **/
&SCOPED-DEFINE REP_NAME     "CashJournal"
&SCOPED-DEFINE REP_DESC     "Production"
&SCOPED-DEFINE REP_TABLE    GLDOCDET
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"
/**                  **/

/* TEMPLATE VARIABLES: */
DEF VAR LC_Program          AS CHAR                  NO-UNDO.
DEF VAR CRLF                AS CHAR                  NO-UNDO.
DEF VAR LC_ACTION           AS CHAR                  NO-UNDO.
DEF VAR LC_MOVE             AS CHAR                  NO-UNDO.
DEF VAR LL_VIEWED           AS LOG                   NO-UNDO.
DEF VAR LL_LOOP             AS LOG                   NO-UNDO.
DEF VAR MAIN-REC            AS RECID                 NO-UNDO.
DEF VAR ADDED-REC           AS RECID                 NO-UNDO.
DEF VAR LC_FOCUS            AS CHAR INIT "M"         NO-UNDO.
DEF VAR LL_CHOICE           AS LOG                   NO-UNDO.
DEF VAR LC_ORD_MAIN         AS CHAR INIT "1"         NO-UNDO.
DEF VAR LC_ORDLST_MAIN      AS CHAR                  NO-UNDO.
DEF VAR LI_ORD_MAIN         AS INT                   NO-UNDO.
DEF VAR LR_WORK             AS RECID                 NO-UNDO.
DEF VAR LD_WORK             AS DECIMAL               NO-UNDO.
DEF VAR LC_WORK             AS CHAR                  NO-UNDO.
DEF VAR LD_WDate            AS DATE                  NO-UNDO.
DEF VAR WH_WORK             AS WIDGET-HANDLE         NO-UNDO.
DEF VAR WH_FIELD-WIDGET     AS WIDGET-HANDLE         NO-UNDO.
DEF VAR H_WORK              AS HANDLE                NO-UNDO.
DEF VAR LL_WORK             AS LOG                   NO-UNDO.
DEF VAR LI_WORK             AS INT                   NO-UNDO.
DEF VAR LC_LOGMSG           AS CHAR                  NO-UNDO.
DEF VAR LL_HELP             AS LOG INIT False        NO-UNDO.
DEF VAR LL_MODIFIED         AS LOG                   NO-UNDO.
DEF VAR LL_TRANSWARN        AS LOG INIT False        NO-UNDO.

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF

DEF VAR LC_Called_Modules   AS CHAR                  NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LI_Fiscal           AS INT     NO-UNDO.
DEF VAR LI_DocNo            AS INT     NO-UNDO.
DEF VAR LC_CurList          AS CHAR    NO-UNDO.
DEF VAR LC_Option           AS CHAR    NO-UNDO.
DEF VAR LC_FromCur          AS CHAR    NO-UNDO.
DEF VAR LC_ToCur            AS CHAR    NO-UNDO.
DEF VAR LI_FromDoc          AS INT     NO-UNDO.
DEF VAR LI_ToDoc            AS INT     NO-UNDO.
DEF VAR LR_RECID            AS RECID   NO-UNDO.

DEF VAR LC_LocalCY          AS CHAR    NO-UNDO.
DEF VAR LC_CashGL           AS CHAR    NO-UNDO.
DEF VAR LC_Station          AS CHAR    NO-UNDO.
DEF VAR LL_CanViewAll       AS LOG     NO-UNDO.
DEF VAR LC_MsgLog           AS CHAR    NO-UNDO.
DEF VAR Ld_UnpaidDate       AS DATE    NO-UNDO.

DEF VAR LR_HdrRecID AS RECID NO-UNDO.
DEF VAR LI_Show AS INT INIT 1 NO-UNDO.
DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME JOURNAL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCDET GLDOCHDR GLDOCSRC CFLOWTRN CURRENCY

/* Definitions for BROWSE JOURNAL-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-JOURNAL-BRW GLDOCDET.Doc_No ~
GLDOCSRC.Eng_Name GLDOCDET.Doc_Date ~
(IF (GLDOCDET.FC_Amount < 0) THEN (Trim(String( - GLDOCDET.FC_Amount, ">>>,>>>,>>>,>>9.99<"))) ELSE ("")) ~
(IF (GLDOCDET.FC_Amount < 0) THEN ("") ELSE (Trim(String(GLDOCDET.FC_Amount, ">>>,>>>,>>>,>>9.99<")))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-JOURNAL-BRW 
&Scoped-define QUERY-STRING-JOURNAL-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.GL_No = LC_CashGL ~
 AND GLDOCDET.Doc_Date = LD_Date NO-LOCK, ~
      EACH GLDOCHDR OF GLDOCDET NO-LOCK, ~
      EACH GLDOCSRC OF GLDOCHDR NO-LOCK
&Scoped-define OPEN-QUERY-JOURNAL-BRW OPEN QUERY JOURNAL-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.GL_No = LC_CashGL ~
 AND GLDOCDET.Doc_Date = LD_Date NO-LOCK, ~
      EACH GLDOCHDR OF GLDOCDET NO-LOCK, ~
      EACH GLDOCSRC OF GLDOCHDR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-JOURNAL-BRW GLDOCDET GLDOCHDR GLDOCSRC
&Scoped-define FIRST-TABLE-IN-QUERY-JOURNAL-BRW GLDOCDET
&Scoped-define SECOND-TABLE-IN-QUERY-JOURNAL-BRW GLDOCHDR
&Scoped-define THIRD-TABLE-IN-QUERY-JOURNAL-BRW GLDOCSRC


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(Integer(Substr(String (CFLOWTRN.CFDocNo, "99999999999"),5))) ~
CFLOWTRN.CFDate ~
(Entry(Index("CKTAL",CFLOWTRN.CFMode), "C a s h,Check,Transfer,in Account,Clearing")) ~
CURRENCY.Cur_Short ~
(IF (CFLOWTRN.OCAmount >= 0) THEN (Trim(String(CFLOWTRN.OCAmount,">>>,>>>,>>>,>>9.99<"))) ELSE ("")) ~
(IF (CFLOWTRN.OCAmount < 0) THEN (Trim(String(- CFLOWTRN.OCAmount,">>>,>>>,>>>,>>9.99<"))) ELSE ("")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CFLOWTRN ~
      WHERE CFLOWTRN.CFDate = LD_Date ~
 AND CFLOWTRN.Cur_Code >= LC_FromCur ~
 AND CFLOWTRN.Cur_Code <= LC_ToCur ~
 AND CFLOWTRN.CFDocNo > LI_FromDoc ~
 AND CFLOWTRN.CFDocNo <= LI_ToDoc NO-LOCK, ~
      EACH CURRENCY OF CFLOWTRN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CFLOWTRN ~
      WHERE CFLOWTRN.CFDate = LD_Date ~
 AND CFLOWTRN.Cur_Code >= LC_FromCur ~
 AND CFLOWTRN.Cur_Code <= LC_ToCur ~
 AND CFLOWTRN.CFDocNo > LI_FromDoc ~
 AND CFLOWTRN.CFDocNo <= LI_ToDoc NO-LOCK, ~
      EACH CURRENCY OF CFLOWTRN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CFLOWTRN CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CFLOWTRN
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS STATIONS.AcceptCash STATIONS.PayCash ~
STATIONS.CheckPayment STATIONS.AccountSettle 
&Scoped-define ENABLED-TABLES STATIONS
&Scoped-define FIRST-ENABLED-TABLE STATIONS
&Scoped-Define ENABLED-OBJECTS CB_Stations SEL-CurList B_Reports B_Help ~
B_Done B_IssuedChecks Bn_Previous Bn_Month LD_Date LD_ToDate LI_PIN ~
LC_Agent LC_Collector CB_Show MAIN-BRW B_DownPayment B_Transfer B_Clearing ~
LC_Editor 
&Scoped-Define DISPLAYED-FIELDS STATIONS.AcceptCash STATIONS.PayCash ~
STATIONS.CheckPayment STATIONS.AccountSettle STATIONS.CashName 
&Scoped-define DISPLAYED-TABLES STATIONS
&Scoped-define FIRST-DISPLAYED-TABLE STATIONS
&Scoped-Define DISPLAYED-OBJECTS CB_Stations SEL-CurList LD_Date LD_ToDate ~
LI_PIN LC_FullName LC_Agent LC_AgentName LC_Collector LC_ColName CB_Show ~
LC_Editor LC_Cashier LD_Today 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Month 
     LABEL "This Month":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Next 
     IMAGE-UP FILE "icons/nextsmlu":U
     IMAGE-DOWN FILE "icons/nextsmld":U
     IMAGE-INSENSITIVE FILE "icons/nextsmlh":U
     LABEL "Next Day":L 
     SIZE 4.4 BY .76.

DEFINE BUTTON Bn_Previous 
     IMAGE-UP FILE "icons/prevsmlu":U
     IMAGE-DOWN FILE "icons/prevsmld":U
     IMAGE-INSENSITIVE FILE "icons/prevsmlh":U
     LABEL "Previous Day":L 
     SIZE 4.4 BY .81.

DEFINE BUTTON Bn_Today 
     LABEL "Today":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON B_Accounts 
     LABEL "Show Accou&nts":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_CancelOper 
     LABEL "Cancel Operation":L 
     SIZE 24.4 BY 1.14 TOOLTIP "Cancel Cash Settlement"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Clearing 
     LABEL "Checks to &Bank":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_ComBrd 
     LABEL "Co&mmissions":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_DownPayment 
     LABEL "Down Payment":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_GLDoc 
     LABEL "A/c D&ocument":L 
     SIZE 24.4 BY 1.14 TOOLTIP "Show Accounting Document"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_IssuedChecks 
     LABEL "&Issued Checks":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Settle 
     LABEL "&Settlement":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_SettlementDetails 
     LABEL "Settlement &Details":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Transfer 
     LABEL "Cash &Transfer":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_Unpaid 
     LABEL "Show &Unpaid":L 
     SIZE 24.4 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE CB_Show AS CHARACTER FORMAT "X(256)":U INITIAL "1- Payable/Receivable Settlements" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1- Payable/Receivable Settlements","2- Cash Journal" 
     DROP-DOWN-LIST
     SIZE 46 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Stations AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "0001" 
     DROP-DOWN-LIST
     SIZE 9.8 BY 1 TOOLTIP "Select Cash Station"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 89.8 BY 3.05 TOOLTIP "Accounting Document Description"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(4)":U 
     LABEL "&Agent" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cashier AS CHARACTER FORMAT " X(256)":U 
     LABEL "Cashier" 
      VIEW-AS TEXT 
     SIZE 29.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Collector AS CHARACTER FORMAT "X(5)":U 
     LABEL "&Collector" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ColName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FullName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_CashBal AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "WWWW" 
     VIEW-AS FILL-IN 
     SIZE 22.4 BY 1.05 TOOLTIP "Cash on Hand"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CYRate AS DECIMAL FORMAT ">>,>>9.99<<<":U INITIAL 0 
     LABEL "Rate/WWWW" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 TOOLTIP "Book Rate"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "&PIN" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.4 BY 2.67.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.2 BY 1.57.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 100.2 BY 4.95.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 100.2 BY 3.62.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.2 BY 18.33.

DEFINE VARIABLE SEL-CurList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13.4 BY 4.57 TOOLTIP "Select Currency"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY JOURNAL-BRW FOR 
      GLDOCDET, 
      GLDOCHDR, 
      GLDOCSRC SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CFLOWTRN, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE JOURNAL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS JOURNAL-BRW MAIN-WIN _STRUCTURED
  QUERY JOURNAL-BRW NO-LOCK DISPLAY
      GLDOCDET.Doc_No COLUMN-LABEL "Document" FORMAT ">>>>>>9":U
      GLDOCSRC.Eng_Name COLUMN-LABEL "Operation" FORMAT "X(28)":U
            COLUMN-FONT 4
      GLDOCDET.Doc_Date COLUMN-LABEL "Oper.  date" FORMAT "99/99/9999":U
            COLUMN-FONT 4
      (IF (GLDOCDET.FC_Amount < 0) THEN (Trim(String( - GLDOCDET.FC_Amount, ">>>,>>>,>>>,>>9.99<"))) ELSE ("")) COLUMN-LABEL "D e b i t" FORMAT "X(19)":U
            COLUMN-FGCOLOR 9
      (IF (GLDOCDET.FC_Amount < 0) THEN ("") ELSE (Trim(String(GLDOCDET.FC_Amount, ">>>,>>>,>>>,>>9.99<")))) COLUMN-LABEL "C r e d i t" FORMAT "X(19)":U
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 97.8 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (Integer(Substr(String (CFLOWTRN.CFDocNo, "99999999999"),5))) COLUMN-LABEL "Document" FORMAT ">>>>>>9":U
            COLUMN-FGCOLOR 1
      CFLOWTRN.CFDate COLUMN-LABEL "Oper.  date" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      (Entry(Index("CKTAL",CFLOWTRN.CFMode), "C a s h,Check,Transfer,in Account,Clearing")) COLUMN-LABEL "Mode" FORMAT "X(12)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U COLUMN-FGCOLOR 1
      (IF (CFLOWTRN.OCAmount >= 0) THEN (Trim(String(CFLOWTRN.OCAmount,">>>,>>>,>>>,>>9.99<"))) ELSE ("")) COLUMN-LABEL "Collected" FORMAT "X(20)":U
            COLUMN-FGCOLOR 9
      (IF (CFLOWTRN.OCAmount < 0) THEN (Trim(String(- CFLOWTRN.OCAmount,">>>,>>>,>>>,>>9.99<"))) ELSE ("")) COLUMN-LABEL "P a i d" FORMAT "X(20)":U
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 91 BY 8.71
         FGCOLOR 9 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     CB_Stations AT ROW 1.19 COL 9.2 COLON-ALIGNED
     SEL-CurList AT ROW 1.19 COL 61.2 HELP
          "Available Cash Currencies" NO-LABEL
     STATIONS.AcceptCash AT ROW 1.24 COL 75.6
          VIEW-AS TOGGLE-BOX
          SIZE 18 BY .81 TOOLTIP "You may Accept Cash if Activated"
          FGCOLOR 4 FONT 4
     B_Reports AT ROW 1.24 COL 102 HELP
          "Reporting"
     B_Help AT ROW 1.24 COL 115.2 HELP
          "Help"
     B_Done AT ROW 1.24 COL 120.8 HELP
          "Exit Process"
     STATIONS.PayCash AT ROW 2.1 COL 75.6
          VIEW-AS TOGGLE-BOX
          SIZE 15.2 BY .81 TOOLTIP "You may Pay Cash if Activated"
          FGCOLOR 4 FONT 4
     B_IssuedChecks AT ROW 2.76 COL 102 HELP
          "Browse Issued Checks"
     STATIONS.CheckPayment AT ROW 2.95 COL 75.6
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .81 TOOLTIP "You may Issue Checks if Activated"
          FGCOLOR 4 FONT 4
     Bn_Previous AT ROW 3.24 COL 7.2 HELP
          "Show Previous Day"
     Bn_Today AT ROW 3.38 COL 46.6 HELP
          "Set to Today's date"
     STATIONS.AccountSettle AT ROW 3.91 COL 75.6
          VIEW-AS TOGGLE-BOX
          SIZE 25.2 BY .81 TOOLTIP "You may Settle in A/c if Activated"
          FGCOLOR 4 FONT 4
     Bn_Next AT ROW 4 COL 7.2 HELP
          "Show Next Day"
     Bn_Month AT ROW 4.57 COL 46.6 HELP
          "Set to Today's date"
     B_GLDoc AT ROW 4.62 COL 102 HELP
          "Show Accounting Document"
     LD_Date AT ROW 4.67 COL 10.4 COLON-ALIGNED HELP
          "Enter Date of Settlements you wish to list" DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 4.67 COL 29.2 COLON-ALIGNED HELP
          "Enter Date of Settlements you wish to list" DEBLANK  AUTO-RETURN 
     B_Unpaid AT ROW 5.91 COL 102 HELP
          "Show Unpaid Records"
     LI_PIN AT ROW 6.1 COL 12.8 COLON-ALIGNED HELP
          "Enter PIN" DEBLANK  AUTO-RETURN 
     LC_FullName AT ROW 6.1 COL 26.8 COLON-ALIGNED NO-LABEL
     B_ComBrd AT ROW 7.14 COL 102 HELP
          "Commissions Bordereaux"
     LC_Agent AT ROW 7.19 COL 12.8 COLON-ALIGNED HELP
          "Enter Agent / Broker Code" DEBLANK  AUTO-RETURN 
     LC_AgentName AT ROW 7.19 COL 26.8 COLON-ALIGNED NO-LABEL
     LC_Collector AT ROW 8.29 COL 12.8 COLON-ALIGNED HELP
          "Enter Collector Code" DEBLANK  AUTO-RETURN 
     LC_ColName AT ROW 8.29 COL 26.8 COLON-ALIGNED NO-LABEL
     B_Accounts AT ROW 8.38 COL 102 HELP
          "Show PIN Accounts"
     CB_Show AT ROW 9.57 COL 12.8 COLON-ALIGNED HELP
          "Select what to Show"
     JOURNAL-BRW AT ROW 10.62 COL 1.4 HELP
          "Cash Journal"
     MAIN-BRW AT ROW 10.62 COL 1.4 HELP
          "Settlement Operations"
     B_SettlementDetails AT ROW 10.62 COL 102 HELP
          "Show Settlement Details"
     B_CancelOper AT ROW 12.05 COL 102 HELP
          "Browse Issued Checks"
     B_DownPayment AT ROW 13.52 COL 102 HELP
          "Down Payment on Proposal"
     B_Settle AT ROW 15 COL 102 HELP
          "Settlement"
     B_Transfer AT ROW 16.52 COL 102 HELP
          "Cash Transfer"
     B_Clearing AT ROW 18 COL 102 HELP
          "Clear Checks to Bank"
     LC_Editor AT ROW 19.43 COL 1.4 HELP
          "A/c Document Description" NO-LABEL
     LD_CashBal AT ROW 20.14 COL 102 COLON-ALIGNED
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127 BY 21.76
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LD_CYRate AT ROW 21.24 COL 107.4 COLON-ALIGNED
     STATIONS.CashName AT ROW 1.19 COL 29.2 COLON-ALIGNED
          LABEL "Name" FORMAT " X(16)"
           VIEW-AS TEXT 
          SIZE 27 BY .62 TOOLTIP "This Station"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LC_Cashier AT ROW 1.91 COL 29.2 COLON-ALIGNED
     LD_Today AT ROW 2.62 COL 29.2 COLON-ALIGNED
     RECT-6 AT ROW 5.91 COL 1.4
     RECT-5 AT ROW 1.05 COL 1.4
     RECT-16 AT ROW 19.81 COL 93
     RECT-7 AT ROW 1.05 COL 101.2
     RECT-22 AT ROW 1.05 COL 101.2
     " Cash on Hand" VIEW-AS TEXT
          SIZE 15.6 BY .71 AT ROW 19.48 COL 94.4
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127 BY 21.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-COMFILE T "?" NO-UNDO ims COMFILE
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "C A S H   Operations"
         COLUMN             = 55.8
         ROW                = 10.19
         HEIGHT             = 21.76
         WIDTH              = 127
         MAX-HEIGHT         = 21.76
         MAX-WIDTH          = 127
         VIRTUAL-HEIGHT     = 21.76
         VIRTUAL-WIDTH      = 127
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
/* BROWSE-TAB JOURNAL-BRW CB_Show MAIN-FRAME */
/* BROWSE-TAB MAIN-BRW JOURNAL-BRW MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Next IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Accounts IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_CancelOper IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_ComBrd IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_GLDoc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CASHOPR-FORM".

/* SETTINGS FOR BUTTON B_Settle IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SettlementDetails IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Unpaid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN STATIONS.CashName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR BROWSE JOURNAL-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       JOURNAL-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cashier IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ColName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Editor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_FullName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CashBal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CashBal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_CYRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CYRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE JOURNAL-BRW
/* Query rebuild information for BROWSE JOURNAL-BRW
     _TblList          = "ims.GLDOCDET,ims.GLDOCHDR OF ims.GLDOCDET,ims.GLDOCSRC OF ims.GLDOCHDR"
     _Options          = "NO-LOCK"
     _Where[1]         = "GLDOCDET.GL_No = LC_CashGL
 AND GLDOCDET.Doc_Date = LD_Date"
     _FldNameList[1]   > ims.GLDOCDET.Doc_No
"GLDOCDET.Doc_No" "Document" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.GLDOCSRC.Eng_Name
"GLDOCSRC.Eng_Name" "Operation" "X(28)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.GLDOCDET.Doc_Date
"GLDOCDET.Doc_Date" "Oper.  date" ? "date" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF (GLDOCDET.FC_Amount < 0) THEN (Trim(String( - GLDOCDET.FC_Amount, "">>>,>>>,>>>,>>9.99<""))) ELSE (""""))" "D e b i t" "X(19)" ? ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(IF (GLDOCDET.FC_Amount < 0) THEN ("""") ELSE (Trim(String(GLDOCDET.FC_Amount, "">>>,>>>,>>>,>>9.99<""))))" "C r e d i t" "X(19)" ? ? 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE JOURNAL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CFLOWTRN,ims.CURRENCY OF ims.CFLOWTRN"
     _Options          = "NO-LOCK"
     _Where[1]         = "CFLOWTRN.CFDate = LD_Date
 AND CFLOWTRN.Cur_Code >= LC_FromCur
 AND CFLOWTRN.Cur_Code <= LC_ToCur
 AND CFLOWTRN.CFDocNo > LI_FromDoc
 AND CFLOWTRN.CFDocNo <= LI_ToDoc"
     _FldNameList[1]   > "_<CALC>"
"(Integer(Substr(String (CFLOWTRN.CFDocNo, ""99999999999""),5)))" "Document" ">>>>>>9" ? ? 1 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CFLOWTRN.CFDate
"CFLOWTRN.CFDate" "Oper.  date" ? "date" ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(Entry(Index(""CKTAL"",CFLOWTRN.CFMode), ""C a s h,Check,Transfer,in Account,Clearing""))" "Mode" "X(12)" ? ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? 1 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(IF (CFLOWTRN.OCAmount >= 0) THEN (Trim(String(CFLOWTRN.OCAmount,"">>>,>>>,>>>,>>9.99<""))) ELSE (""""))" "Collected" "X(20)" ? ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"(IF (CFLOWTRN.OCAmount < 0) THEN (Trim(String(- CFLOWTRN.OCAmount,"">>>,>>>,>>>,>>9.99<""))) ELSE (""""))" "P a i d" "X(20)" ? ? 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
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


&Scoped-define SELF-NAME STATIONS.AcceptCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AcceptCash MAIN-WIN
ON VALUE-CHANGED OF STATIONS.AcceptCash IN FRAME MAIN-FRAME /* Accepts Cash */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.AccountSettle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AccountSettle MAIN-WIN
ON VALUE-CHANGED OF STATIONS.AccountSettle IN FRAME MAIN-FRAME /* Current a/c Settlement */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Month MAIN-WIN
ON CHOOSE OF Bn_Month IN FRAME MAIN-FRAME /* This Month */
DO:
   ASSIGN LD_Date            = DATE(MONTH(TODAY),1,YEAR(TODAY))
          LD_ToDate          = TODAY
          Bn_Today:SENSITIVE = (LD_Date <> TODAY)
          Bn_Next:SENSITIVE = no.
   DISPLAY LD_Date LD_ToDate
      WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Next MAIN-WIN
ON CHOOSE OF Bn_Next IN FRAME MAIN-FRAME /* Next Day */
DO:
   ASSIGN LD_Date = LD_Date + 1
          Bn_Next:SENSITIVE  = (LD_Date <> TODAY)
          Bn_Today:SENSITIVE = Bn_Next:SENSITIVE.
   DISPLAY LD_Date
      WITH FRAME {&FRAME-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Previous
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Previous MAIN-WIN
ON CHOOSE OF Bn_Previous IN FRAME MAIN-FRAME /* Previous Day */
DO:
   ASSIGN LD_Date = LD_Date - 1
          Bn_Next:SENSITIVE  = (LD_Date <> TODAY)
          Bn_Today:SENSITIVE = Bn_Next:SENSITIVE.
   DISPLAY LD_Date
      WITH FRAME {&FRAME-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Today
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Today MAIN-WIN
ON CHOOSE OF Bn_Today IN FRAME MAIN-FRAME /* Today */
DO:
   ASSIGN LD_Date            = TODAY
          LD_ToDate          = TODAY
          Bn_Today:SENSITIVE = no
          Bn_Next:SENSITIVE = no.
   DISPLAY LD_Date LD_ToDate
      WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Accounts MAIN-WIN
ON CHOOSE OF B_Accounts IN FRAME MAIN-FRAME /* Show Accounts */
DO:
   IF LI_PIN > 0 THEN DO:
      FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         MESSAGE "Person's Record Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LR_RECID = RECID(PERSONS)
             FRAME MAIN-FRAME:VISIBLE = no
             LC_Program = GetProgram("acc\gl\accounts.w", GL_Develop).
      RUN VALUE(LC_Program) (LR_RECID, MAIN-WIN).
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
             FRAME MAIN-FRAME:VISIBLE = yes.
      APPLY "ENTRY" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_CancelOper
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CancelOper MAIN-WIN
ON CHOOSE OF B_CancelOper IN FRAME MAIN-FRAME /* Cancel Operation */
DO:
   DEF VAR LC_Desc    AS CHAR  NO-UNDO.
   DEF VAR LC_Amount  AS CHAR  NO-UNDO.

   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   
   IF AVAILABLE CFLOWDET     AND
      AVAILABLE CFLOWTRN     AND
      CFLOWDET.CFMode <> "K" AND
      CFLOWDET.CFStatus = "" THEN DO:

      ASSIGN LC_Work = (Entry(Index("CKTAL",CFLOWDET.CFMode), 
                              "CASH,CHECK,TRANSFER,IN ACCOUNT,CLEARING"))
             LC_Amount = TRIM(CURRENCY.Cur_Short) + " " + 
                         Trim(String(ABSOLUTE(CFLOWTRN.OCAmount),">>>,>>>,>>>,>>9.99<")).
             LL_Work = no.

      CASE CFLOWTRN.CFType:
           WHEN "I" THEN DO:
                LC_Desc = "- You're PAYING BACK " + LC_Amount + ", which has been COLLECTED " +
                          (Entry(Index("CTAL",CFLOWDET.CFMode), 
                                 "in CASH,by TRANSFER,IN ACCOUNT,by CLEARING")) + ".".
            END.
           WHEN "O" THEN DO:
                LC_Desc = "- You're COLLECTING BACK " + LC_Amount + ", which has been PAID " +
                          (Entry(Index("CTAL",CFLOWDET.CFMode), 
                                 "in CASH,by TRANSFER,IN ACCOUNT,by CLEARING")) + ".".
            END.
           WHEN "L" THEN DO:
                LC_Desc = "- You're Reversing the CLEARING Transaction.".
            END.
      END CASE.
      LC_LogMsg = "Cancelled " + LC_Work + " Settlement Ref:" +
                  STRING(CFLOWDET.CFYear,"9999") + "/" + LC_Station + "/" +
                  SUBSTR(String(CFLOWTRN.CFDocNo,"99999999999"),5) +
                  " Dated: " + STRING(CFLOWTRN.CFDate,"99/99/9999") + 
                  (IF CFLOWTRN.CFType = "L" THEN "" 
                      ELSE " for the Amount of: " + LC_Amount).
      MESSAGE "You are about to CANCEL the" LC_Work "Settlement Ref:"
                STRING(CFLOWDET.CFYear,"9999") "/" LC_Station "/"
                SUBSTR(String(CFLOWTRN.CFDocNo,"99999999999"),5) SKIP
              "Dated:" STRING(CFLOWTRN.CFDate,"99/99/9999") " - MEANING that:" SKIP(1)
              LC_Desc SKIP(1)
              "Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Cancelling a CASH FLOW Transaction, Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         APPLY "ENTRY" TO MAIN-BRW.
         RETURN NO-APPLY.
      END.
      RUN CANCEL-OPERATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Clearing
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Clearing MAIN-WIN
ON CHOOSE OF B_Clearing IN FRAME MAIN-FRAME /* Checks to Bank */
DO:
   IF LC_Station <> GC_Station THEN DO:
      MESSAGE "You Cannot Operate another Station!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN MAIN-WIN:VISIBLE = no
          LC_Program = GetProgram("acc\ChkColct.w", GL_Develop).
   RUN VALUE(LC_Program).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW   = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ComBrd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ComBrd MAIN-WIN
ON CHOOSE OF B_ComBrd IN FRAME MAIN-FRAME /* Commissions */
DO:
   ASSIGN LC_Program = GetProgram("insur\AgtBord.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_Agent, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DownPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DownPayment MAIN-WIN
ON CHOOSE OF B_DownPayment IN FRAME MAIN-FRAME /* Down Payment */
DO:
   DEF VAR LC_Payer    AS CHAR     NO-UNDO.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF LC_Station <> GC_Station THEN DO:
      MESSAGE "You Cannot Operate another Station!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Payer = "".
   IF LC_Agent <> "" THEN 
      LC_Payer = LC_Agent.
   ASSIGN MAIN-WIN:VISIBLE = no
          LC_Program = GetProgram("acc\Arrhes.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_Payer).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW   = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GLDoc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GLDoc MAIN-WIN
ON CHOOSE OF B_GLDoc IN FRAME MAIN-FRAME /* A/c Document */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no
          LC_Program = GetProgram("acc\gl\GLDoc-DB.w", GL_Develop).
   RUN VALUE(LC_Program) (RECID(GLDOCHDR), no).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_IssuedChecks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_IssuedChecks MAIN-WIN
ON CHOOSE OF B_IssuedChecks IN FRAME MAIN-FRAME /* Issued Checks */
DO:
   IF LC_Station <> GC_Station THEN DO:
      MESSAGE "You Cannot Operate another Station!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   ASSIGN MAIN-WIN:VISIBLE = no
          LC_Program = GetProgram("acc\ChkIssu.w", GL_Develop).
   RUN VALUE(LC_Program).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW   = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
  RUN PrintJournal. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Settle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Settle MAIN-WIN
ON CHOOSE OF B_Settle IN FRAME MAIN-FRAME /* Settlement */
DO:
   DEF VAR LC_Payer    AS CHAR     NO-UNDO.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF LC_Station <> GC_Station THEN DO:
      MESSAGE "You Cannot Operate another Station!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LI_PIN > 0 THEN DO:
      ASSIGN LC_Payer = ""
             LC_Payer = (IF LC_Agent <> "" 
                            THEN LC_Agent
                            ELSE LC_Collector)
             LC_Program = GetProgram ("acc\PayBPin.w", GL_Develop).
      RUN VALUE(LC_Program) (LI_PIN, LC_Payer, MAIN-WIN).
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      APPLY "ENTRY" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SettlementDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SettlementDetails MAIN-WIN
ON CHOOSE OF B_SettlementDetails IN FRAME MAIN-FRAME /* Settlement Details */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no
          LC_Program = GetProgram("acc\SettlOpr.w", GL_Develop).
   RUN VALUE(LC_Program) (LI_Fiscal, LI_DocNo).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Transfer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Transfer MAIN-WIN
ON CHOOSE OF B_Transfer IN FRAME MAIN-FRAME /* Cash Transfer */
DO:
   IF LC_Station <> GC_Station THEN DO:
      MESSAGE "You Cannot Operate another Station!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN MAIN-WIN:VISIBLE = no
          LC_Program = GetProgram("acc\CashTrf.w", GL_Develop).
   RUN VALUE(LC_Program).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Unpaid MAIN-WIN
ON CHOOSE OF B_Unpaid IN FRAME MAIN-FRAME /* Show Unpaid */
DO:
   IF LC_Agent <> "" THEN DO:
      ASSIGN LC_Program = GetProgram("insur\UnpAgt.w", GL_Develop).
      RUN VALUE(LC_Program) (LC_Agent, MAIN-WIN).
   END.
   ELSE DO:
      IF LI_PIN > 0 THEN DO:
         ASSIGN LC_Program = GetProgram("insur\UnpPIN.w", GL_Develop).
         RUN VALUE(LC_Program) (LI_PIN, MAIN-WIN).
      END.
      ELSE DO:
         ASSIGN LC_Program = GetProgram("insur\UnpCol.w", GL_Develop).
         /* RUN VALUE(LC_Program) (LC_Collector, MAIN-WIN). */
      END.
   END.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Show MAIN-WIN
ON VALUE-CHANGED OF CB_Show IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN LI_Work = LI_Show
          CB_Show
          LI_Show = INTEGER(SUBSTR(CB_Show,1,1)).
   IF LI_Show = 2 THEN
      DISABLE B_CancelOper WITH FRAME MAIN-FRAME.
   IF LI_Work <> LI_Show THEN
      RUN OpenQuery.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Stations
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Stations MAIN-WIN
ON VALUE-CHANGED OF CB_Stations IN FRAME MAIN-FRAME /* Station */
DO:
   ASSIGN LC_Work = CB_Stations
          CB_Stations.
   IF LC_Work = CB_Stations THEN RETURN.
   ASSIGN LC_Station = CB_Stations
          LC_CurList = "(All)"
          LC_Option  = ""
          LI_Show = 0.
   DO LI_Work = 1 TO NUM-ENTRIES(STATIONS.CashCurList):
      RUN lib\GetCYDes.p (ENTRY(LI_Work, STATIONS.CashCurList), no,
                          OUTPUT LC_Work).
      ASSIGN LC_CurList = LC_CurList + "," + ENTRY(2,LC_Work).
   END.
   ASSIGN SEL-CurList:LIST-ITEMS = LC_CurList
          SEL-CurList = ENTRY(1, LC_CurList)
          LI_FromDoc = INTEGER(LC_Station) * 10000000
          LI_ToDoc   = LI_FromDoc + 9999999
          LC_FromCur = "00"
          LC_ToCur   = "99".
   DISPLAY SEL-CurList WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO SEL-CurList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.CheckPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CheckPayment MAIN-WIN
ON VALUE-CHANGED OF STATIONS.CheckPayment IN FRAME MAIN-FRAME /* Issue Checks */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME JOURNAL-BRW
&Scoped-define SELF-NAME JOURNAL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL JOURNAL-BRW MAIN-WIN
ON ENTRY OF JOURNAL-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_CancelOper WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL JOURNAL-BRW MAIN-WIN
ON VALUE-CHANGED OF JOURNAL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE GLDOCDET THEN DO:
      ASSIGN B_GLDoc:SENSITIVE      = yes
             LC_Editor:SCREEN-VALUE = GLDOCHDR.Doc_Desc
             LI_Fiscal = INTEGER(GLDOCHDR.Fiscal_Year)
             LI_DocNo  = (GLDOCHDR.Station_No * 10000000) + GLDOCHDR.Doc_No.
             B_SettlementDetails:SENSITIVE = 
               CAN-FIND(CFLOWTRN WHERE CFLOWTRN.CFYear = LI_Fiscal
                                   AND CFLOWTRN.CFDocNo = LI_DocNo NO-LOCK).
   END.
   ELSE DO:
      ASSIGN B_GLDoc:SENSITIVE      = no
             LC_Editor:SCREEN-VALUE = ""
             B_SettlementDetails:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent MAIN-WIN
ON HELP OF LC_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AgentName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\Agents.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent MAIN-WIN
ON LEAVE OF LC_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
 DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Agent = CAPS({&SELF-NAME}:SCREEN-VALUE).
   IF LC_Agent = "" THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_AgentName = ""
             B_ComBrd:SENSITIVE = no
             B_Unpaid:SENSITIVE = (LI_PIN > 0 OR LC_Collector <> "").
      DISPLAY LC_AgentName.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      FIND AGENTS WHERE AGENTS.Agt_Code = LC_Agent NO-LOCK NO-ERROR.
      IF NOT AVAILABLE AGENTS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      RUN lib\GetPName.p (AGENTS.PIN, no, OUTPUT LC_AgentName).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_AgentName = LC_AgentName + " (PIN: " + TRIM(STRING(AGENTS.PIN,">>>>>>>9")) + ")"
             B_ComBrd:SENSITIVE = (ENTRY(1,B_ComBrd:PRIVATE-DATA) = "1")
             B_Unpaid:SENSITIVE = (ENTRY(1,B_Unpaid:PRIVATE-DATA) = "1")
             LC_Collector = ""
             LC_ColName   = "".
   END.
   DISPLAY LI_PIN       LC_FullName
           LC_Agent     LC_AgentName 
           LC_Collector LC_ColName.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Collector
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Collector MAIN-WIN
ON HELP OF LC_Collector IN FRAME MAIN-FRAME /* Collector */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_ColName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\Col_Code.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Collector MAIN-WIN
ON LEAVE OF LC_Collector IN FRAME MAIN-FRAME /* Collector */
DO:
 DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Collector = CAPS({&SELF-NAME}:SCREEN-VALUE).
   IF LC_Collector = "" THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_ColName = ""
             B_Unpaid:SENSITIVE = (LI_PIN > 0 OR LC_Agent <> "").
      DISPLAY LC_ColName.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      FIND COLLECTOR WHERE COLLECTOR.Col_Code = LC_Collector NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COLLECTOR THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      RUN lib\GetPName.p (COLLECTOR.PIN, no, OUTPUT LC_ColName).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_ColName = LC_ColName + " (PIN: " + TRIM(STRING(COLLECTOR.PIN,">>>>>>>9")) + ")"
             B_ComBrd:SENSITIVE = no
             B_Unpaid:SENSITIVE = (ENTRY(1,B_Unpaid:PRIVATE-DATA) = "1")
             LC_Agent     = ""
             LC_AgentName = "".
   END.
   DISPLAY LI_PIN       LC_FullName
           LC_Agent     LC_AgentName 
           LC_Collector LC_ColName.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date MAIN-WIN
ON LEAVE OF LD_Date IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN LD_WDate = LD_Date
          {&SELF-NAME}.
   IF LD_Date = LD_WDate THEN RETURN.
   IF LD_Date > TODAY OR
      YEAR(LD_Date) <> INTEGER(GC_Fiscal) OR
      LD_Date > LD_ToDate THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN Bn_Today:SENSITIVE = (LD_Date <> TODAY)
          Bn_Next:SENSITIVE  = Bn_Today:SENSITIVE.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate MAIN-WIN
ON LEAVE OF LD_ToDate IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN LD_WDate = LD_ToDate
          {&SELF-NAME}.
   IF LD_ToDate = LD_WDate THEN RETURN.
   IF LD_ToDate > TODAY OR
      YEAR(LD_ToDate) <> INTEGER(GC_Fiscal) OR
      LD_ToDate < LD_Date THEN DO:
      MESSAGE "Invalid Date!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_FullName
   &SCOPED-DEFINE DISPLAY-MSG       no
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = SELF:SCREEN-VALUE
          LH_PARENT:SENSITIVE = no.
   RUN help\Persons.w(no, "", INPUT-OUTPUT LC_RETURN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" THEN DO:
      ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             {&SELF-NAME}.
      RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), 
                          {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
      ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   END.
   APPLY "ENTRY" TO SELF.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
 DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_PIN.
   IF LI_PIN = 0 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FullName = ""
             B_Accounts:SENSITIVE = no
             B_Unpaid:SENSITIVE   = (LC_Agent <> "" OR LC_Collector <> "")
             B_Settle:SENSITIVE   = no.
      DISPLAY LC_FullName.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_FullName).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN B_Accounts:SENSITIVE = (ENTRY(1,B_Accounts:PRIVATE-DATA) = "1")
             B_Unpaid:SENSITIVE   = (ENTRY(1,B_Unpaid:PRIVATE-DATA) = "1")
             B_Settle:SENSITIVE   = (ENTRY(1,B_Settle:PRIVATE-DATA) = "1").
   END.
   DISPLAY LC_FullName
           LC_Agent     LC_AgentName 
           LC_Collector LC_ColName.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CFLOWTRN THEN DO:
      ASSIGN B_SettlementDetails:SENSITIVE = yes
             B_GLDoc:SENSITIVE             = yes
             LC_Work = String(CFLOWTRN.CFDocNo,"99999999999")
             LI_Fiscal = CFLOWTRN.CFYear
             LI_DocNo  = CFLOWTRN.CFDocNo.
      FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(CFLOWTRN.CFYear,"9999")
                      AND GLDOCHDR.Station_No  = INTEGER(SUBSTR(LC_Work,1,4))
                      AND GLDOCHDR.Doc_No      = INTEGER(SUBSTR(LC_Work,5))
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GLDOCHDR THEN DO:
         MESSAGE "Could not Find Document: " + STRING(CFLOWTRN.CFYear,"9999") +
                     "/" + SUBSTR(LC_Work,1,2) + "-" + SUBSTR(LC_Work,3) SKIP(1)
                 "Please, Inform System Admin!"
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN B_GLDoc:SENSITIVE = no
                LC_Editor:SCREEN-VALUE = "".
      END.
      ELSE DO:
         ASSIGN LC_Editor:SCREEN-VALUE = GLDOCHDR.Doc_Desc.
         FIND CFLOWDET WHERE CFLOWDET.CFYear  = CFLOWTRN.CFYear
                         AND CFLOWDET.CFDocNo = CFLOWTRN.CFDocNo NO-LOCK NO-ERROR.
         IF AVAILABLE CFLOWDET THEN DO:
            IF CFLOWDET.CFStatus = "" AND
               CFLOWDET.CFMode <> "K" AND
               MONTH(CFLOWTRN.CFDate) = MONTH(TODAY) AND
               YEAR (CFLOWTRN.CFDate) = YEAR (TODAY) AND
               (LC_Station = GC_Station OR
                GL_Develop) THEN
               ENABLE  B_CancelOper WITH FRAME MAIN-FRAME.
            ELSE
               DISABLE B_CancelOper WITH FRAME MAIN-FRAME.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN B_SettlementDetails:SENSITIVE = no
             B_GLDoc:SENSITIVE             = no
             LC_Editor:SCREEN-VALUE        = "".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.PayCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.PayCash MAIN-WIN
ON VALUE-CHANGED OF STATIONS.PayCash IN FRAME MAIN-FRAME /* Pays Cash */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-CurList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CurList MAIN-WIN
ON VALUE-CHANGED OF SEL-CurList IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          {&SELF-NAME}
          LI_Work = SEL-CurList:LOOKUP(SEL-CurList).
   /* IF LC_Work = {&SELF-NAME} THEN RETURN NO-APPLY. */
   IF LI_Work = 1 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FromCur = "01"
             LC_ToCur   = "99"
             LI_Show    = 1
             CB_Show = ENTRY(1, CB_SHOW:LIST-ITEMS).
      HIDE LD_CashBal LD_CYRate.
      DISPLAY CB_Show.
      ASSIGN CB_Show:SENSITIVE = yes.
      APPLY "VALUE-CHANGED" TO CB_Show.
      ASSIGN CB_Show:SENSITIVE = no.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FromCur = ENTRY(LI_Work - 1, STATIONS.CashCurList)
             LC_ToCur   = LC_FromCur
             LI_Work    = INTEGER(SUBSTR(STATIONS.CashGL_No,1,5) + LC_FromCur)
             CB_Show:SENSITIVE = yes.
      RUN lib\CKGld.p (INPUT-OUTPUT LI_WORK).
      ASSIGN LC_CashGL = STRING(LI_Work, "99999999").
      FIND LEDGER WHERE LEDGER.Fiscal_Year = GC_Fiscal
                    AND LEDGER.GL_No       = LC_CashGL NO-LOCK NO-ERROR.
      IF NOT AVAILABLE LEDGER THEN DO:
         IF STATIONS.PayCash OR STATIONS.AcceptCash THEN DO:
            ASSIGN LD_CashBal = ?.
            MESSAGE "Could not find G/L: " + STRING(LC_CashGL, "99-999-99.9")
               VIEW-AS ALERT-BOX ERROR.
         END.
         ELSE DO:
            ASSIGN LD_CashBal = 0.
         END.
      END.
      ELSE DO:
         ASSIGN LD_CashBal = - (LEDGER.FC_Credit[14] - LEDGER.FC_Debit[14]).
      END.
      HIDE LD_CYRate.
      IF LC_FromCur > "01" THEN
         RUN lib\GetCYRat.p (TODAY, LC_FromCur, OUTPUT LD_CYRate).
      ASSIGN LD_CashBal:LABEL = SEL-CurList
             LD_CYRate:LABEL  = "Rate/" + LC_LocalCY.
      DISPLAY LD_CashBal
              LD_CYRate    WHEN LC_FromCur > "01".
      APPLY "VALUE-CHANGED" TO CB_Show.
   END.
   RUN OpenQuery.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME JOURNAL-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN MAIN-WIN:STATUS-AREA-FONT = 4.
                            
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */

ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       LC_WORK = (IF GC_STACK = "" THEN string(0)
                  ELSE (substr(ENTRY(2,ENTRY(NUM-ENTRIES(GC_STACK), GC_STACK),":"),4))
                 )
       THIS-PROCEDURE:PRIVATE-DATA   = "{&MODULE}" + 
                                       ":TP-" + string(THIS-PROCEDURE) +
                                       ":CW-" + string(CURRENT-WINDOW) +
                                       ":PP-" + LC_WORK
       LL_VIEWED                     = FALSE.
   
/* The CLOSE event can be used from inside or outside the procedure to
   terminate it.                                                        */

ON CLOSE OF THIS-PROCEDURE
DO:
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
   Assign LI_WORK = LOOKUP(THIS-PROCEDURE:PRIVATE-DATA, GC_STACK).
   IF LI_WORK > 0 THEN 
      ASSIGN ENTRY(LI_WORK, GC_STACK) = "*"
             GC_STACK = REPLACE(GC_STACK, ",*,", ",")
             GC_STACK = REPLACE(GC_STACK, ",*", "")
             GC_STACK = REPLACE(GC_STACK, "*,", "")
             GC_STACK = REPLACE(GC_STACK, "*", "").
  &ENDIF

   IF LL_VIEWED THEN DO:
      RUN disable_UI.
   END.
   ELSE IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                                     ELSE RETURN.
END.

/* These events will close the window and terminate the procedure.
   NOTE: a) Yhis will override any user-defined triggers previously
            defined on the window.
         b) The IF FRAME... statement was added to prevent WINDOW-CLOSE 
            if any CHILD FRAME is ACTIVE                                */

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN
     APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN DO:
     APPLY "CLOSE":U TO THIS-PROCEDURE.
     RETURN NO-APPLY.
  END.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.
   NOTE: handle ERROR and END-KEY so cleanup code will always fire.     */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN BtnSecur IN DQ-LIB1 (FRAME MAIN-FRAME:HANDLE, "{&MODULE}").
   RUN UpdateButtons.
   Assign GC_STACK   = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                       THIS-PROCEDURE:PRIVATE-DATA
          LD_Today   = TODAY
          LD_Date    = TODAY
          LD_ToDate  = TODAY
          LC_Station = GC_Station
          LC_Work    = "".
   FOR EACH STATIONS WHERE STATIONS.CashStation = yes NO-LOCK:
       LC_Work = LC_Work + "," + STATIONS.Stno.
   END.
   ASSIGN LC_Work = SUBSTR(LC_Work,2)
          CB_Stations:LIST-ITEMS = LC_Work
          CB_Stations = LC_Station.
   RUN lib\GetUser.p (GI_UserNo, no, OUTPUT LC_Cashier).
   RUN lib\CanDoIt.p  ("CASHOPR", "CanViewAll", OUTPUT LL_CanViewAll).
   RUN acc\IsCashOk.p.
   IF RETURN-VALUE = "ERROR" AND
      NOT LL_CanViewAll THEN DO:
      MESSAGE "Either, this is Not a Cash Station," SKIP
              "      or you're Not a Cash User." SKIP(1)
              "Anyway, Operation is Not Allowed!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      IF NOT GL_Develop THEN DO:
         APPLY "CLOSE" TO THIS-PROCEDURE.
         LEAVE MAIN-BLOCK.
      END.
   END.
   FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
   IF NOT AVAILABLE STATIONS THEN DO:
      APPLY "CLOSE" TO THIS-PROCEDURE.
      LEAVE MAIN-BLOCK.
   END.

   ASSIGN LC_CurList = "(All)"
          LC_Option  = "".
   DO LI_Work = 1 TO NUM-ENTRIES(STATIONS.CashCurList):
      RUN lib\GetCYDes.p (ENTRY(LI_Work, STATIONS.CashCurList), no,
                          OUTPUT LC_Work).
      ASSIGN LC_CurList = LC_CurList + "," + ENTRY(2,LC_Work).
   END.
   ASSIGN SEL-CurList:LIST-ITEMS = LC_CurList
          SEL-CurList = ENTRY(1, LC_CurList)
          LL_Work = SEL-CurList:MOVE-AFTER-TAB(LD_CashBal:Handle)
          LL_Work = LC_Agent:MOVE-AFTER-TAB(LI_PIN:Handle)
          LL_Work = LC_Collector:MOVE-AFTER-TAB(LC_Agent:Handle)
          LL_Work = B_Settle:MOVE-AFTER-TAB(LC_Collector:Handle)
          B_IssuedChecks:SENSITIVE = STATIONS.CheckPayment
          LI_FromDoc = INTEGER(GC_Station) * 10000000
          LI_ToDoc   = LI_FromDoc + 9999999
          LC_FromCur = "00"
          LC_ToCur   = "99"
          B_Accounts:SENSITIVE          = no
          B_ComBrd:SENSITIVE            = no
          B_Settle:SENSITIVE            = no
          B_Unpaid:SENSITIVE            = no
          B_SettlementDetails:SENSITIVE = no
          Bn_Today:SENSITIVE            = no.
          
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   ASSIGN LC_LocalCY = ENTRY(2,LC_Work).
   
   RUN enable_UI.
   ASSIGN CB_Stations:SENSITIVE = LL_CanViewAll
          LL_VIEWED = TRUE.
   APPLY "ENTRY" TO LI_PIN.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CANCEL-ACCDOC MAIN-WIN 
PROCEDURE CANCEL-ACCDOC :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PC_RevDocNo AS CHAR NO-UNDO.

DEF VAR DOC-RECID   AS RECID NO-UNDO.
DEF VAR NEW-RECID   AS RECID NO-UNDO.
DEF VAR LI_NewDoc   LIKE GLDOCHDR.Doc_No NO-UNDO.
DEF VAR LC_OrgDoc   AS CHAR  NO-UNDO.
DEF VAR LD_TotDBLC  AS DEC   NO-UNDO.
DEF VAR LD_TotCRLC  AS DEC   NO-UNDO.

DEF BUFFER DOC-BUFFER FOR GLDOCHDR.
DEF BUFFER DET-BUFFER FOR GLDOCDET.

MAKE-CANCACC:
   DO TRANSACTION 
      ON ERROR   UNDO MAKE-CANCACC, RETURN "ERROR"
      ON QUIT    UNDO MAKE-CANCACC, RETURN "ERROR"
      ON STOP    UNDO MAKE-CANCACC, RETURN "ERROR"
      ON ENDKEY  UNDO MAKE-CANCACC, RETURN "ERROR":

      ASSIGN DOC-RECID = RECID(GLDOCHDR).
            
      FIND LAST  DOC-BUFFER 
           WHERE DOC-BUFFER.Fiscal_Year = GC_Fiscal
             AND DOC-BUFFER.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.
      IF AVAILABLE DOC-BUFFER
         THEN LI_NewDoc = DOC-BUFFER.Doc_No + 1.
         ELSE LI_NewDoc = 1.
         
      FIND DOC-BUFFER WHERE RECID(DOC-BUFFER) = DOC-RECID 
                    EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE DOC-BUFFER THEN DO:
         UNDO MAKE-CANCACC, RETURN "ERROR".
      END.
      
      CREATE GLDOCHDR.
      ASSIGN LC_OrgDoc   = DOC-BUFFER.Fiscal_Year + "/" +
                           STRING(DOC-BUFFER.Station_No,"99") + "/" +
                           STRING(DOC-BUFFER.Doc_No,"9999999")
             GLDOCHDR.Fiscal_Year  = GC_Fiscal
             GLDOCHDR.Station_No   = INTEGER(GC_Station)
             GLDOCHDR.Doc_No       = LI_NewDoc
             PC_RevDocNo = GLDOCHDR.Fiscal_Year + "/" +
                           STRING(GLDOCHDR.Station_No,"99") + "/" +
                           STRING(GLDOCHDR.Doc_No,"9999999")
             GLDOCHDR.Doc_Date     = TODAY
             GLDOCHDR.Doc_Desc     = "Cancellation of Document: " + LC_OrgDoc
             GLDOCHDR.Doc_Source   = "9C" 
             GLDOCHDR.LC_Credit    = 0
             GLDOCHDR.LC_Debit     = 0
             GLDOCHDR.Link_Type    = ""
             GLDOCHDR.Link_Refer   = ""
             GLDOCHDR.Nbr_Details  = DOC-BUFFER.Nbr_Details
             GLDOCHDR.User_No      = GI_UserNo
             GLDOCHDR.Balanced     = no
             GLDOCHDR.Posted       = no
             GLDOCHDR.Reversed     = no
             NEW-RECID             = RECID(GLDOCHDR)
             LR_HdrRecID = RECID(GLDOCHDR).
      
      FOR EACH DET-BUFFER OF DOC-BUFFER NO-LOCK:
          CREATE GLDOCDET.
          ASSIGN GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                 GLDOCDET.Station_No  = GLDOCHDR.Station_No
                 GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                 GLDOCDET.Doc_Seq     = DET-BUFFER.Doc_Seq
                 GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                 GLDOCDET.Cur_Code    = DET-BUFFER.Cur_Code
                 GLDOCDET.Third_Party = DET-BUFFER.Third_Party
                 GLDOCDET.PIN         = DET-BUFFER.PIN
                 GLDOCDET.PIN_Seq     = DET-BUFFER.PIN_Seq
                 GLDOCDET.GL_No       = DET-BUFFER.GL_No
                 GLDOCDET.Doc_Libelle = "Rev/" + DET-BUFFER.Doc_Libelle
                 GLDOCDET.Org_Cur     = DET-BUFFER.Org_Cur
                 GLDOCDET.OC_Amount   =   DET-BUFFER.OC_Amount
                 GLDOCDET.FC_Amount   = - DET-BUFFER.FC_Amount
                 GLDOCDET.LC_Amount   = - DET-BUFFER.LC_Amount
                 GLDOCDET.CC_Amount   = - DET-BUFFER.CC_Amount
                 GLDOCDET.Anl_Status  = ""
                 GLDOCDET.Formula_ID  = DET-BUFFER.Formula_ID.

          IF GLDOCDET.LC_Amount < 0 THEN 
             ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
          ELSE
             ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
      END.

      ASSIGN GLDOCHDR.LC_Credit = LD_TotCRLC
             GLDOCHDR.LC_Debit  = LD_TotDBLC
             GLDOCHDR.Balanced  = (LD_TotDBLC = LD_TotCRLC).

      IF NOT GLDOCHDR.Balanced THEN DO:
         /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                     LC Amounts              Date: Sep. 27th, 1999 */
         RUN acc\gl\DocAdjLC.p (NEW-RECID).  /* Try to Adjust */
         IF RETURN-VALUE = "" THEN DO:
            RUN UpdateDocHdr.
            IF NOT GLDOCHDR.Balanced THEN DO:
               MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                       "Please Inform Data Quest Immediately." SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               LC_Work = GC_Dir + "GLDocErr.txt".
               RUN acc\gl\R-AcDoc.p (NEW-RECID, OUTPUT LC_WORK).
               RUN util\ViewFilD.w (LC_WORK).
               UNDO MAKE-CANCACC,RETURN "ERROR".
            END.
         END.
         ELSE DO:
            LC_Work = RETURN-VALUE.
            MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                    "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                    "Please Inform Data Quest Immediately." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            LC_Work = GC_Dir + "GLDocErr.txt".
            RUN acc\gl\R-AcDoc.p (NEW-RECID, OUTPUT LC_WORK).
            RUN util\ViewFilD.w (LC_WORK).
            UNDO MAKE-CANCACC,RETURN "ERROR".
         END.
      END. 
      RUN acc\gl\DOC-POST.p (NEW-RECID).
      IF RETURN-VALUE = "ERROR" THEN DO:
         MESSAGE "An ERROR Occured while Posting Document!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
         UNDO MAKE-CANCACC, RETURN "ERROR".
      END.
      /*
      IF GL_Develop THEN DO:
         LL_WORK = no.
         MESSAGE "ROLL-BACK OPTION" SKIP(1)
                 "Commit Transaction?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Roll-Back Option..."
          UPDATE LL_WORK.
         IF NOT LL_WORK THEN DO:
            RUN acc\gl\R-AcDoc.p (NEW-RECID, OUTPUT LC_WORK).
            RUN util\ViewFilD.w (LC_WORK).
            UNDO MAKE-CANCACC, RETURN "ABORTED-BY-USER".
         END.
      END. */
   END.  /* TRANSACTION */
RETURN "".   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CANCEL-OPERATION MAIN-WIN 
PROCEDURE CANCEL-OPERATION :
/*------------------------------------------------------------------------------
  Purpose: Cancel CASH Operation
  ------------------------------------------------------------------------------*/
DEF VAR LC_RevDocNo     AS CHAR NO-UNDO.
CANCL-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO CANCL-LOOP, RETURN "ERROR"
   ON ENDKEY UNDO CANCL-LOOP, RETURN "ERROR"
   ON STOP   UNDO CANCL-LOOP, RETURN "ERROR"
   ON QUIT   UNDO CANCL-LOOP, RETURN "ERROR"

   WITH FRAME MAIN-FRAME:
    
   IF GL_Develop THEN DO:
      OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + "KCLCash.prn") PAGED PAGE-SIZE 60.
      ASSIGN LC_Work = (Entry(Index("CKTAL",CFLOWDET.CFMode), 
                              "CASH,CHECK,TRANSFER,IN ACCOUNT,CLEARING")).
      DISPLAY STREAM R-STREAM
       "CANCELLATION OF THE " + LC_Work + " SETTLEMENT REF:" +
           STRING(CFLOWDET.CFYear,"9999") + "/" + LC_Station + "/" +
           SUBSTR(String(CFLOWTRN.CFDocNo,"99999999999"),5) + 
           " DATED: " + STRING(CFLOWTRN.CFDate,"99/99/9999") FORMAT "X(200)" SKIP(1)
       "  Reference       Policy No         Serial# PIN-Seq      CY S Paid on           Total Due/CY             Paid/CY        Uncleared/CY Add.Discount/CY        Total Due/LC             Paid/LC        Uncleared/LC Add.Discount/LC"
       "  ---------       ---------         ------- -------      -- - ---------- ------------------- ------------------- ------------------- --------------- ------------------- ------------------- ------------------- ---------------"
         WITH FRAME UNP-HDR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 240.
      FOR EACH T-COMFILE:
          DELETE T-COMFILE.
      END.
   END.
   ASSIGN LR_WORK = RECID(CFLOWDET).
           Ld_UnpaidDate = ?.

   FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN DO:
      IF LOCKED CFLOWDET THEN DO:
         MESSAGE "Check record is Locked by another User." SKIP(1) 
                 "        Please Try Sometimes Later" 
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Check record was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
      END.
      UNDO CANCL-LOOP, RETURN "ERROR".
   END.

   ASSIGN CFLOWDET.CFStatus = "C".

   RUN CANCEL-ACCDOC (OUTPUT LC_RevDocNo).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not Create Accounting Movement!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO CANCL-LOOP, RETURN "ERROR".   
   END.
   ASSIGN CFLOWDET.SignedBy = LC_RevDocNo.
   
   FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear     = CFLOWDET.CFYear
                       AND CFLOWSTL.CFDocNo    = CFLOWDET.CFDocNo 
                       AND CFLOWSTL.ReferCode <> "#ACC" 
                       AND CFLOWSTL.ReferCode <> "STP#" NO-LOCK:

       FIND UNPAID WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode
                     AND UNPAID.SerialNo  = CFLOWSTL.SerialNo
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE UNPAID THEN DO:
          IF LOCKED UNPAID THEN DO:
             MESSAGE "Unpaid record is Locked by another User" SKIP(1) 
                     "     Please Try Sometimes Later!" SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
          END.
          ELSE DO:
             MESSAGE "Unpaid Record was Not Found!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.      
          END.
          UNDO CANCL-LOOP,RETURN "ERROR".
       END.    
       IF GL_Develop THEN
          RUN DisplayUnpaid ("B").

       IF UNPAID.Prm_Status = "P" THEN DO:
          IF LOOKUP(UNPAID.ReferCode,"POL#,REF#") > 0  THEN DO:
          /*IF UNPAID.ReferCode  = "POL#" OR 
             UNPAID.ReferCode  = "REF#" THEN DO:*/
              /* Request # 4254 30/10/2006 */
              FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
              IF NOT AVAILABLE SUBFYL THEN DO:
                 MESSAGE "Subscription Record#" UNPAID.SerialNo "Not Found!" SKIP
                         "  OPERATION IS ABORTED. - Call Data Quest." SKIP(1)
                    VIEW-AS ALERT-BOX ERROR.
                 UNDO CANCL-LOOP, RETURN "ERROR".
              END.
              ASSIGN SUBFYL.Sub_Status  = "U"
                     Ld_UnpaidDate     = UNPAID.PaidDate
                     SUBFYL.AddDiscount = UNPAID.AddDiscountFC.
              FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
              /* to cancel orders of alp products */
              RUN INSUR\FUNDS\UNPLCPAIDORDR.P(BUFFER UNPAID).
              IF RETURN-VALUE <> "" THEN DO:
                  MESSAGE "An Error occured while reversing investment order for Life product!" SKIP
                          "         OPERATION IS ABORTED." SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  UNDO CANCL-LOOP, RETURN RETURN-VALUE.
              END.
              /********************/

              /* End of Request # 4254 */
             RUN UpdateCOMFYL.
             IF RETURN-VALUE <> "" THEN
                UNDO CANCL-LOOP, RETURN "COMFYL".
          END.
          ELSE DO:
             IF UNPAID.ReferCode = "COM#" THEN DO:
                FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF NOT AVAILABLE COMBRD THEN UNDO CANCL-LOOP, RETURN "COMBRD".
                ASSIGN COMBRD.BrdStatus = "U".
                FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
             END.
          END.
       END.
       ASSIGN UNPAID.PaidFC = UNPAID.PaidFC - CFLOWSTL.FCPaid
              UNPAID.PaidLC = UNPAID.PaidLC - CFLOWSTL.LCPaid
              UNPAID.Prm_Status = "U"
              UNPAID.PaidDate   = ?.
       IF GL_Develop THEN
          RUN DisplayUnpaid ("").
   END.

   RUN DBSysLog IN DQ-LIB1 ("CSH","CancelOpr",21,LC_MsgLog).
   IF GL_Develop THEN DO:
      RUN DumpComFile.
      OUTPUT STREAM R-STREAM CLOSE.
      LL_WORK = no.
      MESSAGE " ROLL-BACK OPTION" SKIP(1)
              "Commit Transaction?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN DO:
         RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
         RUN util\ViewFilD.w (LC_WORK).
         RUN util\ViewFilD.w (GC_Dir + "KCLCash.prn").
         UNDO CANCL-LOOP, RETURN "ABORTED-BY-USER".
      END.
   END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayUnpaid MAIN-WIN 
PROCEDURE DisplayUnpaid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_String   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   DISPLAY STREAM R-STREAM
           PC_String        NO-LABEL FORMAT "X(1)" WHEN no
           UNPAID.ReferCode + " " + TRIM(STRING(UNPAID.SerialNo)) 
                            COLUMN-LABEL "Reference" FORMAT "X(15)" WHEN PC_String <> ""
           UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No))
                            COLUMN-LABEL "Policy No" FORMAT "X(15)" WHEN PC_String <> ""
           UNPAID.ReferNo   COLUMN-LABEL "Serial#" FORMAT ">>>>>>>>>" WHEN PC_String <> ""
           TRIM(STRING(UNPAID.PIN)) + "-" + TRIM(STRING(UNPAID.PINSeq,">99"))
                            COLUMN-LABEL "PIN-Seq" FORMAT "X(12)" WHEN PC_String <> ""
           UNPAID.Cur_Code      COLUMN-LABEL "CY" FORMAT "99" WHEN PC_String <> ""
           UNPAID.Prm_Status    COLUMN-LABEL "S" FORMAT "X(1)"
           UNPAID.PaidDate      COLUMN-LABEL "Paid on" FORMAT "99/99/9999"
           UNPAID.TotalFC       COLUMN-LABEL "Total Due/CY"
           UNPAID.PaidFC        COLUMN-LABEL "Paid/CY"
           UNPAID.UnclearedFC   COLUMN-LABEL "Uncleared/CY" WHEN UNPAID.UnclearedFC <> 0
           UNPAID.AddDiscountFC COLUMN-LABEL "Add.Discount/CY" WHEN UNPAID.AddDiscountFC <>0
           UNPAID.TotalLC       COLUMN-LABEL "Total Due/LC"
           UNPAID.PaidLC        COLUMN-LABEL "Paid/LC"
           UNPAID.UnclearedLC   COLUMN-LABEL "Uncleared/LC" WHEN UNPAID.UnclearedLC <> 0
           UNPAID.AddDiscountLC COLUMN-LABEL "Add.Discount/LC" WHEN UNPAID.AddDiscountLC <> 0
      WITH FRAME UNPAID-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpComFile MAIN-WIN 
PROCEDURE DumpComFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           "The Following COMMISSION Records were Deleted:" SKIP(1)
      WITH FRAME COM1-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 240.
   FOR EACH T-COMFILE:
       DISPLAY STREAM R-STREAM
               T-COMFILE.ComSerNo     COLUMN-LABEL "Com. s/n"
               T-COMFILE.RecType      COLUMN-LABEL "T"
               T-COMFILE.ComValue     COLUMN-LABEL "YrMonth"
               T-COMFILE.Agt_Code     COLUMN-LABEL "Agnt"
               T-COMFILE.Cur_Code     COLUMN-LABEL "CY"
               T-COMFILE.ComType      COLUMN-LABEL "C"
               T-COMFILE.FC_ComAmt    COLUMN-LABEL "Amount /CY"
               T-COMFILE.FC_Discount  COLUMN-LABEL "Discount /CY" WHEN T-COMFILE.FC_Discount <> 0
               T-COMFILE.LC_ComAmt    COLUMN-LABEL "Amount /LC"
               T-COMFILE.LC_Discount  COLUMN-LABEL "Discount /LC" WHEN T-COMFILE.LC_Discount <> 0
               T-COMFILE.ComRate      COLUMN-LABEL "Com %"
               T-COMFILE.AppliedRate  COLUMN-LABEL "A-Com"
               T-COMFILE.IntRate      COLUMN-LABEL "Intr%" WHEN T-COMFILE.IntRate <> 0
               T-COMFILE.OvrRate      COLUMN-LABEL "Ovr %" WHEN T-COMFILE.OvrRate <> 0
               T-COMFILE.SrcAgt       COLUMN-LABEL "S-Agt" WHEN T-COMFILE.SrcAgt <> T-COMFILE.Agt_Code
               T-COMFILE.ComStatus    COLUMN-LABEL "S"
          WITH FRAME COM2-FRAME DOWN NO-BOX STREAM-IO WIDTH 240.
   END.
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
  DISPLAY CB_Stations SEL-CurList LD_Date LD_ToDate LI_PIN LC_FullName LC_Agent 
          LC_AgentName LC_Collector LC_ColName CB_Show LC_Editor LC_Cashier 
          LD_Today 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE STATIONS THEN 
    DISPLAY STATIONS.AcceptCash STATIONS.PayCash STATIONS.CheckPayment 
          STATIONS.AccountSettle STATIONS.CashName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE CB_Stations SEL-CurList STATIONS.AcceptCash B_Reports B_Help B_Done 
         STATIONS.PayCash B_IssuedChecks STATIONS.CheckPayment Bn_Previous 
         STATIONS.AccountSettle Bn_Month LD_Date LD_ToDate LI_PIN LC_Agent 
         LC_Collector CB_Show MAIN-BRW B_DownPayment B_Transfer B_Clearing 
         LC_Editor 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LI_Show = 1 THEN DO:
      CLOSE QUERY JOURNAL-BRW.
      HIDE JOURNAL-BRW.
      OPEN QUERY MAIN-BRW 
           FOR EACH CFLOWTRN WHERE CFLOWTRN.CFDate   >= LD_Date
                               AND CFLOWTRN.CFDate   <= LD_ToDate
                               AND CFLOWTRN.Cur_Code >= LC_FromCur
                               AND CFLOWTRN.Cur_Code <= LC_ToCur 
                               AND CFLOWTRN.CFDocNo  >  LI_FromDoc 
                               AND CFLOWTRN.CFDocNo  <= LI_ToDoc NO-LOCK,
                   EACH CURRENCY OF CFLOWTRN NO-LOCK.
      DISPLAY MAIN-BRW
         WITH FRAME MAIN-FRAME.
      ENABLE MAIN-BRW WITH FRAME MAIN-FRAME.
      GET FIRST MAIN-BRW.
      IF AVAILABLE CFLOWTRN THEN DO:
         REPOSITION MAIN-BRW TO RECID RECID(CFLOWTRN) NO-ERROR.
      END.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      CLOSE QUERY MAIN-BRW.
      HIDE MAIN-BRW.
      OPEN QUERY JOURNAL-BRW 
           FOR EACH GLDOCDET WHERE GLDOCDET.GL_No = LC_CashGL
                               AND GLDOCDET.Doc_Date >= LD_Date 
                               AND GLDOCDET.Doc_Date <= LD_ToDate 
                               AND GLDOCDET.Station  = INTEGER(LC_Station) NO-LOCK,
               EACH GLDOCHDR OF GLDOCDET NO-LOCK,
               EACH GLDOCSRC OF GLDOCHDR NO-LOCK.
      DISPLAY JOURNAL-BRW
         WITH FRAME MAIN-FRAME.
      ENABLE JOURNAL-BRW WITH FRAME MAIN-FRAME.
      GET FIRST JOURNAL-BRW.
      IF AVAILABLE GLDOCDET THEN DO:
         REPOSITION JOURNAL-BRW TO RECID RECID(GLDOCDET) NO-ERROR.
      END.
      APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
      APPLY "ENTRY" TO JOURNAL-BRW.
   END.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintJournal MAIN-WIN 
PROCEDURE PrintJournal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
    DEF VAR LC_RepName          AS CHAR     NO-UNDO.
    DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
    DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
    DEF VAR LC_TITLE            AS CHAR     NO-UNDO.
    DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
    DEF VAR LI_Copies           AS INT      NO-UNDO.

    DEF VAR DATE1 AS  CHAR    NO-UNDO.
    DEF VAR DATE2 AS  CHAR    NO-UNDO.

  ASSIGN
     Date1  = string(month(ld_date))  + "/" + string(day(ld_date))  + "/" + string(year(ld_date))
     Date2  = string(month(ld_todate)) + "/" + string(day(ld_todate)) + "/" + string(year(ld_todate))
     LC_RepLib = GetProgram({&Rep_lib}, GL_Develop)
     LC_Title  = {&Rep_Desc}
     LC_RepName = {&Rep_NAME}
     LC_OtherParameters = 'C_FromTo = ' + 'From ' + Date1 + ' To ' + Date2 + ' ' + SEL-CurList:screen-value 
     LI_Copies = 0 /* Set to 0 to enable the user to choose */
     LC_FilterType = "O"      /* O=Override   E=Entire report  S=use report filter   ?=get input from user */ 
     LC_Filter = 'GLDOCDET.GL_NO = "' +  string(LC_CASHGL) + '" and GLDOCDET.doc_date >= ' + date1 + ' and gldocdet.doc_date <= ' + date2 .

     IF TRIM(LC_CASHGL) <> ""  THEN DO:
        IF GL_Develop THEN DO:
           MESSAGE "Lib:" LC_RepLib SKIP
                   "Report:" LC_RepName SKIP
                   "Title:" LC_Title SKIP
                   "F-Type:" LC_FilterType SKIP
                   "Filter:" LC_Filter SKIP
                   "Param:" LC_OtherParameters.
        END.
        /* Call the report engine routine: */
        RUN util\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, 
                            LC_Filter, LC_OtherParameters, LI_Copies).
     END.
     ELSE DO: 
        MESSAGE "a Specific Curreny must be Set in order" SKIP
                "to Generate Reports from here!"SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
     END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateButtons MAIN-WIN 
PROCEDURE UpdateButtons :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN B_Accounts:SENSITIVE = (ENTRY(1,B_Accounts:PRIVATE-DATA) = "1")
          B_Clearing:SENSITIVE = (ENTRY(1,B_Clearing:PRIVATE-DATA) = "1")
          B_ComBrd:SENSITIVE = (ENTRY(1,B_ComBrd:PRIVATE-DATA) = "1")
          B_IssuedChecks:SENSITIVE = (ENTRY(1,B_IssuedChecks:PRIVATE-DATA) = "1")
          B_Reports:SENSITIVE = (ENTRY(1,B_Reports:PRIVATE-DATA) = "1")
          B_Settle:SENSITIVE = (ENTRY(1,B_Settle:PRIVATE-DATA) = "1")
          B_DownPayment:SENSITIVE = (ENTRY(1,B_DownPayment:PRIVATE-DATA) = "1")
          B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
          B_Transfer:SENSITIVE = (ENTRY(1,B_Transfer:PRIVATE-DATA) = "1")
          B_Unpaid:SENSITIVE = (ENTRY(1,B_Unpaid:PRIVATE-DATA) = "1").
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateCOMFYL MAIN-WIN 
PROCEDURE UpdateCOMFYL :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
COMFILE-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO COMFILE-LOOP, RETURN "ERROR"
   ON ENDKEY UNDO COMFILE-LOOP, RETURN "ERROR"
   ON STOP   UNDO COMFILE-LOOP, RETURN "ERROR"
   ON QUIT   UNDO COMFILE-LOOP, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   DEF VAR  iComVal AS INTEGER NO-UNDO.
   DEF BUFFER BCOMFILE FOR COMFILE.
   
   IF Ld_UnpaidDate = ?  THEN RETURN "Error" .
   iComVal = YEAR(Ld_UnpaidDate) * 100 + MONTH(Ld_UnpaidDate).
   FOR EACH COMFILE WHERE COMFILE.ComSerNo = SUBFYL.Sub_SerNo
                      AND COMFILE.RecType < "3"
                      AND COMFILE.COMVALUE = iComVal:
   
       FIND  COMBRD WHERE COMBRD.BRDDATE  = iComVal 
                      AND COMBRD.AGT_CODE = COMFILE.AGT_CODE
                      AND COMBRD.CUR_CODE = COMFILE.CUR_CODE NO-LOCK NO-ERROR.
       IF GL_Develop THEN DO:
          CREATE T-COMFILE.
          BUFFER-COPY   COMFILE
                   TO T-COMFILE.
       END.
       IF NOT AVAIL COMBRD THEN DO:
          DELETE COMFILE.
       END.
       ELSE DO:
          CREATE BCOMFILE.
          BUFFER-COPY   COMFILE
                   TO   BCOMFILE
               ASSIGN   BCOMFILE.COMVALUE    = YEAR(TODAY) * 100 + MONTH(TODAY)
                        BCOMFILE.RECTYPE     = ENTRY(LOOKUP(COMFILE.RECTYPE,"0,1,2"),"A,B,C") 
                        BCOMFILE.FC_ComAmt   = -1 * COMFILE.FC_ComAmt 
                        BCOMFILE.FC_Discount = -1 * COMFILE.FC_Discount 
                        BCOMFILE.LC_ComAmt   = -1 * COMFILE.LC_ComAmt 
                        BCOMFILE.LC_Discount = -1 * COMFILE.LC_Discount.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

