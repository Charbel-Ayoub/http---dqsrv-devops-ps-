&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\CashTrf.w
Description: Cash Transfer Operation
 Parameters: Input  BUFFER STATIONS
             Output PL_Cancel
     Author: Nabil J. Salloum
--------------------------------------------------------------------------*/

{incl\sysvar.i}

&SCOPED-DEFINE BANKS-ACC        "_GL-BANKS"
&SCOPED-DEFINE BANK-CHARGES     "BANK-CHARGES"
&SCOPED-DEFINE IN-COMING        LC_Operation = "2"
&SCOPED-DEFINE OUT-COMING       LC_Operation = "1"
&SCOPED-DEFINE CASH-ROUNDING    "CASH-ROUND-"
&SCOPED-DEFINE CASH-MAXDIF      "CASH-MAXDIF-"
&SCOPED-DEFINE CASH-CASH        "C0"
&SCOPED-DEFINE CASH-BANK        "C1"
&SCOPED-DEFINE CASH-CLIENT      "C2"

&IF DEFINED(UIB_is_Running) NE 0 &THEN
GL_Develop = yes.
RUN util\SesSetup.p.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work  AS CHAR NO-UNDO.
DEF VAR LI_Work  AS INT  NO-UNDO.
DEF VAR LL_Work  AS LOG  NO-UNDO.
DEF VAR LD_Work  AS DEC  NO-UNDO.
DEF VAR LD_Rate  AS DEC  NO-UNDO.
DEF VAR LD_Date  AS DATE NO-UNDO.

DEF VAR LC_CurList        AS CHAR NO-UNDO.
DEF VAR LC_STList         AS CHAR NO-UNDO.
DEF VAR LC_STCurList      AS CHAR NO-UNDO.
DEF VAR LC_CashCur        AS CHAR NO-UNDO.
DEF VAR LC_FromCur        AS CHAR NO-UNDO.
DEF VAR LC_ToCur          AS CHAR NO-UNDO.
DEF VAR LC_LocalCY        AS CHAR NO-UNDO.
DEF VAR LC_ToCurCode      AS CHAR NO-UNDO.
DEF VAR LC_FromGL         AS CHAR NO-UNDO.
DEF VAR LC_ToGL           AS CHAR NO-UNDO.
DEF VAR LI_Cur            AS INT  NO-UNDO.
DEF VAR LC_OtherStation   AS CHAR NO-UNDO.
DEF VAR LL_Error          AS LOG  NO-UNDO.
DEF VAR LI_Doc_No         AS INT              NO-UNDO.
DEF VAR LI_DocDetail      AS INT              NO-UNDO.
DEF VAR LI_NbrDetails     AS INT              NO-UNDO.
DEF VAR LD_TotDBLC        AS DEC              NO-UNDO.
DEF VAR LD_TotCRLC        AS DEC              NO-UNDO.
DEF VAR LC_CCurCode       AS CHAR             NO-UNDO.
DEF VAR LD_CCurRate       AS DEC              NO-UNDO.
DEF VAR LD_CCAmount       AS DEC              NO-UNDO.
DEF VAR LD_LCurRate       AS DEC              NO-UNDO.
DEF VAR LD_AmountLC       AS DEC              NO-UNDO.
DEF VAR LC_OPCurCode      AS CHAR             NO-UNDO.
DEF VAR LC_ACCurCode      AS CHAR             NO-UNDO.
DEF VAR LC_ChargesAcc     AS CHAR             NO-UNDO.
DEF VAR LI_RoundTo        AS INT              NO-UNDO.
DEF VAR LI_MaxDif         AS INT              NO-UNDO.
DEF VAR LI_FromDec        AS INT              NO-UNDO.
DEF VAR LI_ToDec          AS INT              NO-UNDO.
DEF VAR LI_LCDec          AS INT              NO-UNDO.
DEF VAR LI_CCDec          AS INT              NO-UNDO.

DEF BUFFER B-STATIONS FOR STATIONS.

{incl\RollBack.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME BANKAC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES BANKAC ACCOUNTS PERSONS CURRENCY

/* Definitions for BROWSE BANKAC-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-BANKAC-BRW ~
(TRIM ( STRING (BANKAC.PIN,">>>>>>>9"))  +  "-"  +  STRING (BANKAC.PIN_Seq,"99")) ~
(PERSONS.Maiden +  " ("  + ACCOUNTS.Acc_Name +  ")") CURRENCY.Cur_Short ~
BANKAC.BankAccNo 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BANKAC-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-BANKAC-BRW
&Scoped-define OPEN-QUERY-BANKAC-BRW OPEN QUERY BANKAC-BRW FOR EACH BANKAC ~
      WHERE BANKAC.Cur_Code = LC_CashCur  NO-LOCK, ~
      EACH ACCOUNTS OF BANKAC ~
      WHERE ACCOUNTS.Acc_Status = FALSE NO-LOCK, ~
      EACH PERSONS OF BANKAC NO-LOCK, ~
      EACH CURRENCY OF BANKAC NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BANKAC-BRW BANKAC ACCOUNTS PERSONS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-BANKAC-BRW BANKAC


/* Definitions for DIALOG-BOX Main-Dlg                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS STATIONS.AcceptCash STATIONS.PayCash ~
STATIONS.AccountSettle STATIONS.CheckPayment 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES STATIONS
&Scoped-define FIRST-ENABLED-TABLE STATIONS
&Scoped-Define ENABLED-OBJECTS B_Reports B_Help SEL-CurList LC_Operation ~
LD_Amount B_Done 
&Scoped-Define DISPLAYED-FIELDS STATIONS.AcceptCash STATIONS.PayCash ~
STATIONS.AccountSettle STATIONS.CheckPayment STATIONS.CashName 
&Scoped-Define DISPLAYED-OBJECTS SEL-CurList LC_SrcHdr LC_Operation ~
LC_Source LC_Action LD_Amount LC_DocNo LC_Station LC_Cashier LD_Today 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CB_Station LD_ToCashBal LD_ToCashShort 
&Scoped-define List-2 LD_AccBal LC_AccSign LD_Charges LC_Libelle 
&Scoped-define List-3 RECT-22 SEL-CurList2 LD_CBRTo LD_ExchgRate ~
LC_SrcHdr-2 LD_ToCashBal LD_CurAmt LD_ToCashShort LD_CashCurAmt LC_Libelle 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK 
     LABEL "Commit":L 
     SIZE 14 BY 1.14 TOOLTIP "Commit Transaction"
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14 TOOLTIP "Cancel Transaction"
     BGCOLOR 8 FONT 8.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Help"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Reports"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE CB_Station AS CHARACTER FORMAT "X(256)":U 
     LABEL "&Station" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 41.4 BY 1 TOOLTIP "Select Station"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Action AS CHARACTER FORMAT "X(256)":U INITIAL " COLLECT" 
     VIEW-AS FILL-IN 
     SIZE 18.6 BY 1.1
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Cashier AS CHARACTER FORMAT " X(256)":U 
     LABEL "Cashier" 
      VIEW-AS TEXT 
     SIZE 47.8 BY .62
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DocNo AS CHARACTER FORMAT "X(256)":U 
     LABEL "Document" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Libelle AS CHARACTER FORMAT "X(50)":U 
     LABEL "Reference" 
     VIEW-AS FILL-IN 
     SIZE 84 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SrcHdr AS CHARACTER FORMAT "X(256)":U INITIAL " Destination" 
     VIEW-AS FILL-IN 
     SIZE 13.6 BY 1
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SrcHdr-2 AS CHARACTER FORMAT "X(256)":U INITIAL " P  A  Y" 
     VIEW-AS FILL-IN 
     SIZE 17.4 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " XXXX":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 8 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_AccBal AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Account's Balance" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LD_Amount AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "WWWW" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CashBal AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "WWWW" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62 TOOLTIP "Cash on Hand"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LD_CashCurAmt AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "WWWW" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CBRFrom AS DECIMAL FORMAT " >>,>>9.99<<<":U INITIAL 0 
     LABEL "" 
      VIEW-AS TEXT 
     SIZE 17.4 BY .62 TOOLTIP "Central Bank Rate"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LD_CBRTo AS DECIMAL FORMAT ">>,>>9.99<<<":U INITIAL 0 
     LABEL "" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.8 BY 1.05 TOOLTIP "Central Bank Rate"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_Charges AS DECIMAL FORMAT ">>>,>>9.99<":U INITIAL 0 
     LABEL "Charges/WWWW" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CurAmt AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "WWWW" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_ExchgRate AS DECIMAL FORMAT ">>,>>9.99<<<":U INITIAL 0 
     LABEL "" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.8 BY 1.05 TOOLTIP "Exchange Rate"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_ToCashBal AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "WWWW" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 7 FGCOLOR 10  NO-UNDO.

DEFINE VARIABLE LD_ToCashShort AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "WWWW" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE IMAGE IMG-From
     FILENAME "gui/arw08lt":U
     SIZE 6.4 BY 1.48 TOOLTIP "Incoming".

DEFINE IMAGE IMG-TO
     FILENAME "gui/arw08rt":U
     SIZE 6.4 BY 1.48 TOOLTIP "Outgoing".

DEFINE VARIABLE LC_AccSign AS CHARACTER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "DR", "DR",
"CR", "CR"
     SIZE 21.2 BY 1.05 TOOLTIP "Account Balance Sign"
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Operation AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&OUT-GOING", "1",
"&IN-COMING", "2"
     SIZE 22.4 BY 3.38 TOOLTIP "Select Operation Type"
     FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Source AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&CASH Station", "1",
"&BANK A/c", "2",
"C&LIENT", "3"
     SIZE 28.2 BY 3.38
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.4 BY 1.29.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.8 BY 5.1.

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.4 BY 4.38.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31 BY 4.38.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.8 BY 3.33.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.6 BY 2.19.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.4 BY 1.57.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.8 BY 15.81.

DEFINE VARIABLE SEL-CurList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13.4 BY 4.33 TOOLTIP "Select Currency"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SEL-CurList2 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13.4 BY 4.71 TOOLTIP "Select the Other Currency"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BANKAC-BRW FOR 
      BANKAC, 
      ACCOUNTS, 
      PERSONS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BANKAC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BANKAC-BRW Main-Dlg _STRUCTURED
  QUERY BANKAC-BRW NO-LOCK DISPLAY
      (TRIM ( STRING (BANKAC.PIN,">>>>>>>9"))  +  "-"  +  STRING (BANKAC.PIN_Seq,"99")) COLUMN-LABEL "Account#" FORMAT "X(12)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      (PERSONS.Maiden +  " ("  + ACCOUNTS.Acc_Name +  ")") COLUMN-LABEL "Bank Account Name" FORMAT "X(60)"
            COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)" COLUMN-FONT 4
      BANKAC.BankAccNo COLUMN-LABEL "Bank A/c No" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 115.6 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Bank Accounts".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     B_Reports AT ROW 1.38 COL 107.4 HELP
          "Reporting"
     B_Help AT ROW 1.38 COL 113.2 HELP
          "Help"
     STATIONS.AcceptCash AT ROW 1.43 COL 75
          VIEW-AS TOGGLE-BOX
          SIZE 18 BY .81 TOOLTIP "You may Accept Cash if Activated"
          FGCOLOR 4 FONT 4
     SEL-CurList AT ROW 1.48 COL 61.2 HELP
          "Available Cash Currencies" NO-LABEL
     STATIONS.PayCash AT ROW 2.24 COL 75
          VIEW-AS TOGGLE-BOX
          SIZE 15.2 BY .81 TOOLTIP "You may Pay Cash if Activated"
          FGCOLOR 4 FONT 4
     STATIONS.AccountSettle AT ROW 3.05 COL 75
          VIEW-AS TOGGLE-BOX
          SIZE 25.4 BY .81 TOOLTIP "You may Settle in A/c if Activated"
          FGCOLOR 4 FONT 4
     STATIONS.CheckPayment AT ROW 3.81 COL 75
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .81 TOOLTIP "You may Issue Checks if Activated"
          FGCOLOR 4 FONT 4
     LC_SrcHdr AT ROW 6.38 COL 81.4 COLON-ALIGNED NO-LABEL
     LC_Operation AT ROW 7.43 COL 10.2 HELP
          "Select Transfer Flow" NO-LABEL
     LC_Source AT ROW 7.43 COL 83.4 HELP
          "Select Source / Destination" NO-LABEL
     LC_Action AT ROW 7.48 COL 34.8 COLON-ALIGNED NO-LABEL
     LD_Amount AT ROW 8.76 COL 45.2 COLON-ALIGNED HELP
          "Enter Amount" DEBLANK  AUTO-RETURN 
     BANKAC-BRW AT ROW 11.38 COL 3 HELP
          "Available Bank Accounts"
     CB_Station AT ROW 12.05 COL 50.2 COLON-ALIGNED HELP
          "Select Station"
     SEL-CurList2 AT ROW 13.29 COL 13.4 HELP
          "Select Exchange C/Y" NO-LABEL
     LD_CBRTo AT ROW 13.29 COL 50.2 COLON-ALIGNED
     LD_ExchgRate AT ROW 14.52 COL 50.2 COLON-ALIGNED
     LC_SrcHdr-2 AT ROW 15.14 COL 83.6 COLON-ALIGNED NO-LABEL
     LD_ToCashBal AT ROW 16.38 COL 50.2 COLON-ALIGNED
     LD_CurAmt AT ROW 16.38 COL 92.8 COLON-ALIGNED HELP
          "Enter Amount" DEBLANK  AUTO-RETURN 
     LD_ToCashShort AT ROW 17.62 COL 50.2 COLON-ALIGNED
     LD_CashCurAmt AT ROW 17.62 COL 92.8 COLON-ALIGNED HELP
          "Enter Amount" DEBLANK  AUTO-RETURN 
     LD_AccBal AT ROW 19.43 COL 32.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_AccSign AT ROW 19.43 COL 57.2 HELP
          "Account's Balance" NO-LABEL
     LD_Charges AT ROW 19.43 COL 103.8 COLON-ALIGNED HELP
          "Bank Charges" DEBLANK  AUTO-RETURN 
     LC_Libelle AT ROW 20.67 COL 32.4 COLON-ALIGNED HELP
          "Enter Client Name and Reason" DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 22.19 COL 45.6 HELP
          "Commit Transfer"
     B_Done AT ROW 22.19 COL 61.2 HELP
          "Exit Process"
     LC_DocNo AT ROW 22.24 COL 13 COLON-ALIGNED
     LC_Station AT ROW 1.48 COL 10.4 COLON-ALIGNED
     STATIONS.CashName AT ROW 2.24 COL 10.4 COLON-ALIGNED
          LABEL "Name" FORMAT " X(16)"
           VIEW-AS TEXT 
          SIZE 47.8 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LC_Cashier AT ROW 3 COL 10.4 COLON-ALIGNED
     LD_Today AT ROW 3.76 COL 10.4 COLON-ALIGNED
     LD_CashBal AT ROW 5 COL 35.6 COLON-ALIGNED
     LD_CBRFrom AT ROW 5 COL 85.2 COLON-ALIGNED
     RECT-2 AT ROW 1.19 COL 1.8
     " Transfer Flow" VIEW-AS TEXT
          SIZE 14.8 BY .71 AT ROW 6.48 COL 10.6
          FONT 4
     RECT-20 AT ROW 6.81 COL 9.2
     RECT-23 AT ROW 8.05 COL 35.8
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Dlg
     RECT-21 AT ROW 6.86 COL 82.2
     IMG-TO AT ROW 8.38 COL 74
     RECT-22 AT ROW 15.62 COL 84.2
     IMG-From AT ROW 8.38 COL 74
     RECT-3 AT ROW 6.19 COL 1.8
     RECT-16 AT ROW 4.52 COL 27.4
     " Cash on Hand" VIEW-AS TEXT
          SIZE 15.6 BY .62 AT ROW 4.24 COL 28.6
          FONT 4
     RECT-24 AT ROW 1.19 COL 105.2
     SPACE(0.99) SKIP(20.66)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Dialog Box 1":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB BANKAC-BRW LD_Amount Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR BROWSE BANKAC-BRW IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       BANKAC-BRW:HIDDEN  IN FRAME Main-Dlg            = TRUE.

/* SETTINGS FOR BUTTON Btn_OK IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "CASHTRF-FORM".

/* SETTINGS FOR FILL-IN STATIONS.CashName IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR COMBO-BOX CB_Station IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CB_Station:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR IMAGE IMG-From IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR IMAGE IMG-TO IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_AccSign IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       LC_AccSign:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_Action IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cashier IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DocNo IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Libelle IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 2 3                                             */
ASSIGN 
       LC_Libelle:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RADIO-SET LC_Source IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SrcHdr IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SrcHdr-2 IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LC_SrcHdr-2:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_Station IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_AccBal IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       LD_AccBal:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_CashBal IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CashBal:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_CashCurAmt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LD_CashCurAmt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_CBRFrom IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CBRFrom:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_CBRTo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LD_CBRTo:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Charges IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       LD_Charges:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_CurAmt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LD_CurAmt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_ExchgRate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LD_ExchgRate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_ToCashBal IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 3                                             */
ASSIGN 
       LD_ToCashBal:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_ToCashShort IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 3                                             */
ASSIGN 
       LD_ToCashShort:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Today IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-21 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME Main-Dlg
   NO-ENABLE 3                                                          */
ASSIGN 
       RECT-22:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-CurList2 IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       SEL-CurList2:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BANKAC-BRW
/* Query rebuild information for BROWSE BANKAC-BRW
     _TblList          = "ims.BANKAC,ims.ACCOUNTS OF ims.BANKAC,ims.PERSONS OF ims.BANKAC,ims.CURRENCY OF ims.BANKAC"
     _Options          = "NO-LOCK"
     _Where[1]         = "BANKAC.Cur_Code = LC_CashCur "
     _Where[2]         = "ACCOUNTS.Acc_Status = FALSE"
     _FldNameList[1]   > "_<CALC>"
"(TRIM ( STRING (BANKAC.PIN,"">>>>>>>9""))  +  ""-""  +  STRING (BANKAC.PIN_Seq,""99""))" "Account#" "X(12)" ? ? 4 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(PERSONS.Maiden +  "" (""  + ACCOUNTS.Acc_Name +  "")"")" "Bank Account Name" "X(60)" ? ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.BANKAC.BankAccNo
"BANKAC.BankAccNo" "Bank A/c No" ? "character" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE BANKAC-BRW */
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
ON END-ERROR OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.AcceptCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AcceptCash Main-Dlg
ON VALUE-CHANGED OF STATIONS.AcceptCash IN FRAME Main-Dlg /* Accepts Cash */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.AccountSettle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AccountSettle Main-Dlg
ON VALUE-CHANGED OF STATIONS.AccountSettle IN FRAME Main-Dlg /* Current a/c Settlement */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BANKAC-BRW
&Scoped-define SELF-NAME BANKAC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF BANKAC-BRW IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC-BRW Main-Dlg
ON RETURN OF BANKAC-BRW IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC-BRW Main-Dlg
ON VALUE-CHANGED OF BANKAC-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE BANKAC THEN DO:
      RUN acc\GetAcBal.p (GC_Fiscal, BANKAC.PIN, BANKAC.PIN_Seq, "FC",
                          OUTPUT LD_AccBal).
      ASSIGN LD_AccBal:LABEL    = "Account's Balance /" + SEL-CurList
             LC_AccSign         = (IF LD_AccBal <= 0 THEN "DR" ELSE "CR")
             LC_AccSign:FGCOLOR = (IF LD_AccBal <= 0 THEN  9 ELSE 12)
             LD_AccBal:FGCOLOR  = (IF LD_AccBal <= 0 THEN 10 ELSE 14)
             LD_AccBal          = ABSOLUTE(LD_AccBal)
             LD_Charges:SENSITIVE = yes
             LC_AccSign:SENSITIVE = yes
             Btn_OK:SENSITIVE     = yes.
   END.
   ELSE DO:
      ASSIGN LD_AccBal            = 0
             LC_AccSign           = "CR"
             LC_AccSign:VISIBLE   = no
             LD_Charges:SENSITIVE = no
             Btn_OK:SENSITIVE     = no.
   END.
   DISPLAY {&LIST-2}
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Commit */
DO:
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN CommitTransaction.
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Transaction ABORTED due to: " + RETURN-VALUE
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN GetDocumentNo.
   ASSIGN LC_Libelle = ""
          LD_Amount  = 0
          LD_CurAmt  = 0.
   DISPLAY LC_DocNo
      WITH FRAME Main-Dlg.
   APPLY "VALUE-CHANGED" TO SEL-CurList.
   APPLY "ENTRY" TO SEL-CurList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done Main-Dlg
ON CHOOSE OF B_Done IN FRAME Main-Dlg /* Cancel */
DO:
   APPLY "GO" TO FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help Main-Dlg
ON CHOOSE OF B_Help IN FRAME Main-Dlg /* Help */
OR HELP OF FRAME {&FRAME-NAME}
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Station
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Station Main-Dlg
ON RETURN OF CB_Station IN FRAME Main-Dlg /* Station */
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Station Main-Dlg
ON VALUE-CHANGED OF CB_Station IN FRAME Main-Dlg /* Station */
DO:
   ASSIGN CB_Station
          LC_OtherStation = SUBSTR(CB_Station,1,4).
   FIND B-STATIONS WHERE B-STATIONS.Stno = LC_OtherStation NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-STATIONS THEN DO:
      MESSAGE "Station# " + LC_OtherStation + " is not Available now"
         VIEW-AS ALERT-BOX INFORMATION.
      ASSIGN LL_Error         = yes
             Btn_OK:SENSITIVE = no.
      RETURN.
   END.
   ASSIGN LI_Work = INTEGER(SUBSTR(B-STATIONS.CashGL_No,1,5) + LC_CashCur).
   RUN lib\CKGld.p (INPUT-OUTPUT LI_WORK).
   ASSIGN LC_ToGL = STRING(LI_Work, "99999999").
   RUN acc\GetGLBal.p (GC_Fiscal, LC_ToGL, "FC", OUTPUT LD_ToCashBal).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "ERROR Finding G/L: " + STRING(LC_ToGL, "99-999-99.9")
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN LL_Error = yes.
             Btn_OK:SENSITIVE = no.
      RETURN.
   END.
   ASSIGN LD_ToCashBal = - LD_ToCashBal.
   HIDE LD_ToCashShort.
   ASSIGN LD_ToCashBal:LABEL   = "Cash St#" + LC_OtherStation + " - On Hand " + LC_FromCur
          LD_ToCashShort       = LD_Amount - LD_ToCashBal
          LD_ToCashShort:LABEL = "Short of " + LC_FromCur
          LL_Error             = {&IN-COMING} AND (LD_ToCashShort > 0)
          Btn_OK:SENSITIVE     = NOT LL_ERROR.
   DISPLAY LD_ToCashBal
           LD_ToCashShort    WHEN {&IN-COMING} AND LL_Error
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.CheckPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CheckPayment Main-Dlg
ON VALUE-CHANGED OF STATIONS.CheckPayment IN FRAME Main-Dlg /* Issue Checks */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_AccSign
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AccSign Main-Dlg
ON VALUE-CHANGED OF LC_AccSign IN FRAME Main-Dlg
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Libelle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Libelle Main-Dlg
ON LEAVE OF LC_Libelle IN FRAME Main-Dlg /* Reference */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Operation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Operation Main-Dlg
ON ENTRY OF LC_Operation IN FRAME Main-Dlg
DO:
   DO WITH FRAME {&FRAME-NAME}:
      HIDE {&LIST-1} {&LIST-2} {&LIST-3} BANKAC-BRW.
      ASSIGN Btn_OK:SENSITIVE = no
             LL_Error         = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Operation Main-Dlg
ON RETURN OF LC_Operation IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Operation Main-Dlg
ON VALUE-CHANGED OF LC_Operation IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}
          LC_Source:SENSITIVE = no.
   IF {&SELF-NAME} = "1" THEN DO:
      ASSIGN IMG-To:VISIBLE    = yes
             IMG-From:VISIBLE  = no
             LC_Action         = "    P  A  Y"
             LC_Action:FGCOLOR = 4
             LC_SrcHdr         = " Destination ".
   END.
   ELSE DO:
      ASSIGN IMG-To:VISIBLE    = no
             IMG-From:VISIBLE  = yes
             LC_Action         = " COLLECT"
             LC_Action:FGCOLOR = 1
             LC_SrcHdr         = " Source "
             LC_Source         = "1".
   END.
   ASSIGN LC_Source:TOOLTIP = "Select" + LC_SrcHdr.
   DISPLAY LC_Action
           LC_SrcHdr
      WITH FRAM {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Source
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Source Main-Dlg
ON RETURN OF LC_Source IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Source Main-Dlg
ON VALUE-CHANGED OF LC_Source IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}
          CB_Station:INNER-LINES = 5
          Btn_OK:SENSITIVE       = no
          LD_Charges             = 0
          LL_Error               = no.
   DO WITH FRAME {&FRAME-NAME}:
      CASE {&SELF-NAME}:
           WHEN "1" THEN DO:
                ASSIGN LC_ToCurCode = LC_CashCur.
                HIDE BANKAC-BRW {&LIST-2} {&LIST-3}.
                DISPLAY {&LIST-1}.
                ENABLE CB_Station.
                APPLY "VALUE-CHANGED" TO CB_Station.
            END.
           WHEN "2" THEN DO:
                ASSIGN LC_ToCurCode = LC_CashCur.
                HIDE {&LIST-1} {&LIST-3}.
                OPEN QUERY BANKAC-BRW
                       FOR EACH BANKAC WHERE BANKAC.Cur_Code = LC_CashCur NO-LOCK,
                           EACH ACCOUNTS OF BANKAC
                               WHERE ACCOUNTS.Acc_Status = FALSE NO-LOCK,
                           EACH PERSONS  OF BANKAC NO-LOCK,
                           EACH CURRENCY OF BANKAC NO-LOCK.
                ASSIGN LD_Charges:LABEL = "C&harges/" + SEL-CurList
                       LC_Libelle:LABEL = "Re&ference"
                       LC_Libelle = (IF {&IN-COMING}
                                        THEN "Cash Withdrawal "
                                        ELSE "Cash Deposit ") +
                                    SEL-CurList + " (St#" + GC_Station + ") Bank Ref: ".
                DISPLAY BANKAC-BRW
                        LC_Libelle
                        LD_Charges.
                ENABLE BANKAC-BRW LD_Charges LC_Libelle.
                GET FIRST BANKAC-BRW NO-LOCK.
                IF AVAILABLE BANKAC THEN DO:
                   REPOSITION BANKAC-BRW TO RECID RECID(BANKAC) NO-ERROR.
                   APPLY "VALUE-CHANGED" TO BANKAC-BRW.
                   APPLY "ENTRY" TO BANKAC-BRW.
                END.
            END.
           WHEN "3" THEN DO:
                ASSIGN SEL-CurList2:LIST-ITEMS = LC_CurList
                       LL_Work = SEL-CurList2:DELETE(SEL-CurList)
                       SEL-CurList2 = ENTRY(1, SEL-CurList2:LIST-ITEMS).
                HIDE {&LIST-1} {&LIST-2} BANKAC-BRW.
                ASSIGN LC_Libelle:LABEL = "Clie&nt"
                       LC_Libelle       = "".
                DISPLAY {&LIST-3}.
                ENABLE LC_Libelle SEL-CurList2 LD_CashCurAmt.
                APPLY "VALUE-CHANGED" TO SEL-CurList2.
            END.
      END CASE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_AccBal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_AccBal Main-Dlg
ON ENTRY OF LD_AccBal IN FRAME Main-Dlg /* Account's Balance */
DO:
   DO WITH FRAME {&FRAME-NAME}:
      HIDE {&LIST-1} {&LIST-2} {&LIST-3} BANKAC-BRW.
      ASSIGN Btn_OK:SENSITIVE = no
             LL_Error         = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_AccBal Main-Dlg
ON LEAVE OF LD_AccBal IN FRAME Main-Dlg /* Account's Balance */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      ASSIGN Btn_OK:SENSITIVE = no
             LL_Error = yes.
   END.
   ELSE DO:
      IF LC_Operation = "1" AND
         LD_Amount > LD_CashBal THEN DO:
         MESSAGE "Insufficient Funds!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_Source:SENSITIVE = yes.
      IF LC_Operation = "1" THEN
         ASSIGN LL_Work = LC_Source:DISABLE("CLIENT").
      ELSE
         ASSIGN LL_Work = LC_Source:ENABLE("CLIENT").
      APPLY "VALUE-CHANGED" TO LC_Source.
   END.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Amount Main-Dlg
ON ENTRY OF LD_Amount IN FRAME Main-Dlg /* WWWW */
DO:
   DO WITH FRAME {&FRAME-NAME}:
      HIDE {&LIST-1} {&LIST-2} {&LIST-3} BANKAC-BRW.
      ASSIGN Btn_OK:SENSITIVE = no
             LL_Error         = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Amount Main-Dlg
ON LEAVE OF LD_Amount IN FRAME Main-Dlg /* WWWW */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      ASSIGN Btn_OK:SENSITIVE = no
             LL_Error = yes.
   END.
   ELSE DO:
      IF LC_Operation = "1" AND
         LD_Amount > LD_CashBal THEN DO:
         MESSAGE "Insufficient Funds!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_Source:SENSITIVE = yes.
      IF LC_Operation = "1" THEN
         ASSIGN LL_Work = LC_Source:DISABLE("CLIENT")
                LL_Work = LC_Source:ENABLE("CASH Station").
      ELSE
         ASSIGN LL_Work = LC_Source:ENABLE("CLIENT")
                LL_Work = LC_Source:DISABLE("CASH Station").
      APPLY "VALUE-CHANGED" TO LC_Source.
   END.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Amount Main-Dlg
ON RETURN OF LD_Amount IN FRAME Main-Dlg /* WWWW */
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CashCurAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CashCurAmt Main-Dlg
ON LEAVE OF LD_CashCurAmt IN FRAME Main-Dlg /* WWWW */
DO:
   ASSIGN {&SELF-NAME}.
   IF LD_CashCurAmt = 0 THEN DO:
      MESSAGE "Invalid Amount!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF ABSOLUTE(LD_CurAmt - LD_CashCurAmt) > LI_MaxDif THEN DO:
      MESSAGE "Max. Allowed Difference:" TRIM(STRING(LI_MaxDif,">>>,>>9")) SEL-CurList2 SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Charges
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Charges Main-Dlg
ON LEAVE OF LD_Charges IN FRAME Main-Dlg /* Charges/WWWW */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 0 AND
      {&SELF-NAME} >= LD_Amount THEN DO:
      MESSAGE "Wrong Charges Amount!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Charges Main-Dlg
ON RETURN OF LD_Charges IN FRAME Main-Dlg /* Charges/WWWW */
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CurAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CurAmt Main-Dlg
ON LEAVE OF LD_CurAmt IN FRAME Main-Dlg /* WWWW */
DO:
   ASSIGN {&SELF-NAME}.
   IF LC_Operation = "1" AND
      LD_Amount > LD_CashBal THEN DO:
      MESSAGE "Insufficient Funds!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.PayCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.PayCash Main-Dlg
ON VALUE-CHANGED OF STATIONS.PayCash IN FRAME Main-Dlg /* Pays Cash */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-CurList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CurList Main-Dlg
ON ENTRY OF SEL-CurList IN FRAME Main-Dlg
DO:
   DO WITH FRAME {&FRAME-NAME}:
      HIDE {&LIST-1} {&LIST-2} {&LIST-3} BANKAC-BRW.
      ASSIGN Btn_OK:SENSITIVE = no
             LL_Error         = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CurList Main-Dlg
ON RETURN OF SEL-CurList IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CurList Main-Dlg
ON VALUE-CHANGED OF SEL-CurList IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}
          LI_Cur   = SEL-CurList:LOOKUP(SEL-CurList)
          LL_Error = no
          Btn_OK:SENSITIVE = no.
   DO WITH FRAME Main-Dlg:
      ASSIGN LC_CashCur = ENTRY(LI_Cur, STATIONS.CashCurList)
             LI_Work    = INTEGER(SUBSTR(STATIONS.CashGL_No,1,5) + LC_CashCur).
      RUN lib\CKGld.p (INPUT-OUTPUT LI_WORK).
      ASSIGN LC_FromGL = STRING(LI_Work, "99999999").
      RUN acc\GetGLBal.p (GC_Fiscal, LC_FromGL, "FC", OUTPUT LD_CashBal).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "ERROR Finding G/L: " + STRING(LC_FromGL, "99-999-99.9")
            VIEW-AS ALERT-BOX ERROR.
      END.
      ASSIGN LD_CashBal = - LD_CashBal.
      RUN lib\GetCYDes.p (LC_CashCur, no , OUTPUT LC_Work).
          ASSIGN LC_FromCur = ENTRY(2, LC_WORK)
                 LI_FromDec = INTEGER(ENTRY(3, LC_WORK)).
      RUN lib\GetCYRat.p (TODAY, LC_CashCur, OUTPUT LD_CBRTo).
          RUN lib\GetCYRat.p (TODAY, LC_CashCur, OUTPUT LD_CBRFrom).
      ASSIGN LD_CashBal:LABEL = SEL-CurList
             LD_Amount:LABEL  = SEL-CurList
             LD_CBRFrom:LABEL = SEL-CurList + "/" + LC_LocalCY
             LD_Amount = 0
             LD_CurAmt = 0.
      HIDE LD_CBRFrom.
      DISPLAY LD_CashBal
              LD_CBRFrom    WHEN LI_Cur > 1
              LD_Amount.
      IF LC_Source = "3" AND
         LC_Source:SENSITIVE THEN DO:
         APPLY "VALUE-CHANGED" TO LC_Source.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-CurList2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CurList2 Main-Dlg
ON RETURN OF SEL-CurList2 IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CurList2 Main-Dlg
ON VALUE-CHANGED OF SEL-CurList2 IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}
          LI_Cur = SEL-CurList:LOOKUP(SEL-CurList2).
   DO WITH FRAME Main-Dlg:
      ASSIGN LC_ToCurCode = ENTRY(LI_Cur, STATIONS.CashCurList)
             LI_Work      = INTEGER(SUBSTR(STATIONS.CashGL_No,1,5) + LC_ToCurCode).
      RUN lib\CKGld.p (INPUT-OUTPUT LI_WORK).
      ASSIGN LC_ToGL = STRING(LI_Work, "99999999").
      RUN acc\GetGLBal.p (GC_Fiscal, LC_ToGL, "FC", OUTPUT LD_ToCashBal).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "ERROR Finding G/L: " + STRING(LC_ToGL, "99-999-99.9")
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN Btn_OK:SENSITIVE = no.
         RETURN.
      END.
      ASSIGN LD_ToCashBal = - LD_ToCashBal.
      /* Old Code
      FIND CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI" AND
                       CODES.Code     =  {&CASH-ROUNDING} + LC_ToCurCode
                    NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CODES 
         THEN ASSIGN LI_RoundTo = 1.
         ELSE ASSIGN LI_RoundTo = INTEGER(ENTRY(2, CODES.Eng_Full, "="))
                     LI_RoundTo = (IF LI_RoundTo = 0 THEN 1 ELSE LI_RoundTo).
      */
      RUN insur\GetCurVal.p({&CASH-ROUNDING}, LC_ToCurCode, 1, OUTPUT LD_Work).
      LI_RoundTo = INTEGER(LD_Work).
      /* Old Code
      FIND CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI" AND
                       CODES.Code     =  {&CASH-MAXDIF} + LC_ToCurCode
                    NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CODES 
         THEN ASSIGN LI_MaxDif = LI_RoundTo.
         ELSE ASSIGN LI_MaxDif = INTEGER(ENTRY(2, CODES.Eng_Full, "=")).
      
*/
      RUN insur\GetCurVal.p({&CASH-MAXDIF}, LC_ToCurCode, LI_RoundTo, OUTPUT LD_Work).
      LI_MaxDif = INTEGER(LD_Work).
      /* MESSAGE LI_RoundTo SKIP LI_MaxDif. */
      RUN lib\GetCYRat.p (TODAY, LC_ToCurCode, OUTPUT LD_CBRTo).
      ASSIGN LD_CurAmt:LABEL      = SEL-CurList2
             LD_CashCurAmt:LABEL  = SEL-CurList2
             LD_ToCashBal:LABEL   = "On hand " + SEL-CurList2
             LD_CBRTo:LABEL       = SEL-CurList2 + "/" + LC_LocalCY
             LD_CurAmt            = 0
             LD_CashCurAmt        = 0
             LD_ExchgRate         = LD_CBRFrom / LD_CBRTo
             LD_ExchgRate:LABEL   = SEL-CurList + "/" + SEL-CurList2
             LD_CurAmt            = Round(LD_Amount * LD_ExchgRate, 2)
             LD_CurAmt            = TRUNCATE(LD_CurAmt / LI_RoundTo,0) * LI_RoundTo
             LD_ToCashShort       = LD_CurAmt - LD_ToCashBal
             LD_ToCashShort:Label = "Short of " + SEL-CurList2
             LL_Error             = (LD_ToCashShort > 0)
             Btn_OK:SENSITIVE     = NOT LL_ERROR.
      HIDE LD_CBRTo LD_ToCashShort.
      DISPLAY LD_CurAmt LD_CashCurAmt
              LD_ToCashBal
              LD_CBRTo        WHEN LI_Cur > 1
              LD_ExchgRate
              LD_ToCashShort  WHEN LL_Error.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
ASSIGN LC_CCurCode = SYSENV.Budget_Cur.
RUN lib\GetCYDes.p (LC_CCurCode, no, OUTPUT LC_Work).
ASSIGN LI_CCDec = INTEGER(ENTRY(3,LC_WORK)).

RUN lib\GetGLAcc.p ({&BANKS-ACC}, {&BANK-CHARGES}, "", OUTPUT LC_ChargesAcc).
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN GetDocumentNo.
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   ASSIGN LC_LocalCY = ENTRY(2,LC_WORK)
          LI_LCDec   = INTEGER(ENTRY(3,LC_WORK))
          FRAME Main-Dlg:TITLE = "C A S H   T r a n s f e r"
          GC_STACK   = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                       THIS-PROCEDURE:PRIVATE-DATA
          LD_Today   = TODAY
          LC_Station = GC_Station.
   FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
   IF NOT AVAILABLE STATIONS OR
      NOT STATIONS.CashStation OR
      (STATIONS.CashStation AND
      NOT CAN-DO(STATIONS.CashUsers, GC_UserID) AND
      STATIONS.CashCurList <> "") THEN DO:
      IF NOT GL_Develop THEN DO:
         MESSAGE "Operation Allowed Only from a Cash Station" SKIP
                 "    Operated by an Authorized Cashier!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.

   RUN lib\GetUser.p (GI_UserNo, no, OUTPUT LC_Cashier).
   ASSIGN LC_CurList = "".
   DO LI_Work = 1 TO NUM-ENTRIES(STATIONS.CashCurList):
      RUN lib\GetCYDes.p (ENTRY(LI_Work, STATIONS.CashCurList), no,
                          OUTPUT LC_Work).
      ASSIGN LC_CurList = LC_CurList + "," + ENTRY(2,LC_Work).
   END.
   ASSIGN LC_CurList   = SUBSTR(LC_CurList,2)
          SEL-CurList:LIST-ITEMS = LC_CurList
          SEL-CurList  = ENTRY(1, LC_CurList)
          LC_StList    = ""
          LC_STCurList = "".

   FOR EACH B-STATIONS WHERE B-STATIONS.AgencyNo = INTEGER(GC_Agency) NO-LOCK:
       IF NOT B-STATIONS.CashStation OR
          NOT B-STATIONS.AcceptCash  OR
          B-STATIONS.Stno = GC_Station THEN NEXT.
       ASSIGN LC_STList    = LC_STList + "," + 
                             B-STATIONS.Stno + " - " + B-STATIONS.CashName
              LC_STCurList = LC_STCurList + "|" + B-STATIONS.CashCurList.
   END.
   ASSIGN LC_STList    = SUBSTR(LC_STList,2)
          LC_STCurList = SUBSTR(LC_STCurList,2)
          CB_Station:LIST-ITEMS = LC_STList
          CB_Station   = ENTRY(1,LC_STList)
          LL_WORK = LC_Operation:MOVE-AFTER-TAB(SEL-CurList:handle)
          LL_WORK = LD_Amount:MOVE-AFTER-TAB(LC_Operation:handle)
          LL_WORK = LC_Source:MOVE-AFTER-TAB(LD_Amount:handle)
          LL_WORK = LD_Charges:MOVE-AFTER-TAB(BANKAC-BRW:handle)
          LL_WORK = LC_Libelle:MOVE-AFTER-TAB(LD_Charges:handle)
          LL_WORK = Btn_OK:MOVE-AFTER-TAB(LC_Libelle:handle)
          LL_WORK = B_Done:MOVE-AFTER-TAB(Btn_OK:handle)
          LL_WORK = B_Reports:MOVE-AFTER-TAB(B_Done:handle)
          LL_WORK = B_Help:MOVE-AFTER-TAB(B_Reports:handle).
   
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO SEL-CurList.
   APPLY "VALUE-CHANGED" TO LC_Operation.
   APPLY "ENTRY" TO SEL-CurList.
   /*
   WAIT-FOR GO OF FRAME {&FRAME-NAME}. */
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CommitTransaction Main-Dlg 
PROCEDURE CommitTransaction :
/* -----------------------------------------------------------
 Purpose:     
-------------------------------------------------------------*/
DEF VAR LI_PIN           AS INT              NO-UNDO.
DEF VAR LI_PINSeq        AS INT              NO-UNDO.
DEF VAR LC_OPCode        AS CHAR             NO-UNDO.
DEF VAR LR_HdrRecID      AS RECID            NO-UNDO.
DEF VAR LC_DocLibelle    AS CHAR             NO-UNDO.
DEF VAR LC_DBLibelle     AS CHAR             NO-UNDO.
DEF VAR LC_CRLibelle     AS CHAR             NO-UNDO.
DEF VAR LC_DebitAcc      AS CHAR             NO-UNDO.
DEF VAR LC_CreditAcc     AS CHAR             NO-UNDO.
DEF VAR LL_DB3rdParty    AS LOG              NO-UNDO.
DEF VAR LL_CR3rdParty    AS LOG              NO-UNDO.
DEF VAR LPI_PIN          AS INT              NO-UNDO.
DEF VAR LPI_PINSeq       AS INT              NO-UNDO.
DEF VAR LD_ChargesLC     AS DEC              NO-UNDO.
DEF VAR LD_ChargesCC     AS DEC              NO-UNDO.
DEF VAR LD_XRate         AS DEC              NO-UNDO.


/* Compute Local C/Y Amount */
IF LC_CashCur = "01" THEN
      ASSIGN LD_AmountLC = LD_Amount.
   ELSE
      IF LC_ToCurCode = "01" THEN 
         ASSIGN LD_AmountLC = LD_CurAmt.
      ELSE DO:
         RUN lib\GetCYRat.p (TODAY, LC_CashCur, OUTPUT LD_LCurRate).
         ASSIGN LD_AmountLC = ROUND(LD_Amount * LD_LCurRate, LI_LCDec).
      END.

/* Compute Control C/Y Amount */
IF LC_CCurCode = LC_CashCur THEN
      ASSIGN LD_CCAmount   = LD_Amount.
   ELSE
      IF LC_CCurCode = LC_ToCurCode THEN 
         ASSIGN LD_CCAmount  = LD_CurAmt.
      ELSE DO:
         RUN lib\GetCYRat.p (TODAY, LC_CCurCode, OUTPUT LD_CCurRate).
         ASSIGN LD_CCAmount = ROUND(LD_AmountLC / LD_CCurRate, LI_CCDec).
         IF LD_CCAmount = ? THEN LD_CCAmount = 0.
      END.

ASSIGN LD_ChargesLC     = Round(LD_Charges * LD_AmountLC / LD_Amount, LI_LCDec)
       LD_ChargesCC     = (IF LC_CashCur = LC_CCurCode
                              THEN LD_Charges
                              ELSE Round(LD_ChargesLC / (LD_AmountLC / LD_CCAmount), LI_CCDec))
       LD_ChargesCC     = (IF LD_ChargesCC = ? THEN 0 ELSE LD_ChargesCC)
       LI_NbrDetails    = 0
       LD_TotDBLC       = 0
       LD_TotCRLC       = 0.

TRN-COMMIT:
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME Main-Dlg:

   IF {&IN-COMING} THEN DO:
      ASSIGN LC_DebitAcc = LC_FromGL.
      CASE LC_Source:
           WHEN "1" THEN DO:
                ASSIGN LC_DocLibelle = SEL-CurList + " CASH Transfer Between St#" + GC_Station + " and St#" + LC_OtherStation
                       LC_DBLibelle  = SEL-CurList + " CASH Transfer From St#" + LC_OtherStation
                       LC_CRLibelle  = SEL-CurList + " CASH Transfer To St#" + GC_Station
                       LI_PIN        = 0
                       LI_PINSeq     = 0
                       LL_CR3rdParty = no
                       LC_CreditAcc  = LC_ToGL
                       LC_OPCurCode  = LC_CashCur
                       LC_ACCurCode  = LC_CashCur
                       LC_OPCode     = {&CASH-CASH}
                       LD_CurAmt     = LD_Amount.
            END.
           WHEN "2" THEN DO:
                ASSIGN LC_DocLibelle = SEL-CurList + " CASH Transfer Between St#" + GC_Station + 
                                         " and Bank: " + 
                                         PERSONS.Maiden + " (" +
                                         ACCOUNTS.Acc_Name + ") A/c# " +
                                         Trim(String(ACCOUNTS.PIN, ">>>>>>>9")) +
                                         "-" + String(ACCOUNTS.PIN_Seq, "99")
                       LC_DBLibelle  = SEL-CurList + " CASH Trf.From (" + 
                                         PERSONS.Maiden + ") Bank a/c# " +
                                         Trim(String(ACCOUNTS.PIN, ">>>>>>>9")) +
                                         "-" + String(ACCOUNTS.PIN_Seq, "99")
                       LC_CRLibelle  = LC_Libelle
                       LI_PIN        = ACCOUNTS.PIN 
                       LI_PINSeq     = ACCOUNTS.PIN_Seq
                       LL_CR3rdParty = yes
                       LC_CreditAcc  = ACCOUNTS.GL_No
                       LC_OPCurCode  = LC_CashCur
                       LC_ACCurCode  = LC_CashCur
                       LC_OPCode     = {&CASH-BANK}
                       LD_CurAmt     = LD_Amount.
            END.
           WHEN "3" THEN DO:
                ASSIGN LD_XRate = (IF LC_CashCur = "01" THEN (LD_Amount / LD_CashCurAmt)
                                                        ELSE (LD_CashCurAmt / LD_Amount))
                       LC_DocLibelle = SEL-CurList + "/" + SEL-CurList2 +
                                       " CASH Exchange with: " + LC_Libelle + 
                                       " @ " + TRIM(STRING(LD_XRate,">>>,>>9.99<<<<")) /*
                                       (IF LC_CashCur = "01"
                                           THEN LD_CBRTo:LABEL + " " + TRIM(STRING(LD_CBRTo,">>>,>>9.99<<<"))
                                           ELSE LD_ExchgRate:LABEL + " " + TRIM(STRING(LD_ExchgRate,">>>,>>9.99<<<"))) */
                       LC_DBLibelle  = "F/X " + SEL-CurList2 + " v/s " + SEL-CurList +
                                       "  with: " + LC_Libelle
                       LC_CRLibelle  = LC_DBLibelle
                       LI_PIN        = 0
                       LI_PINSeq     = 0
                       LL_CR3rdParty = no
                       LC_CreditAcc  = LC_ToGL
                       LC_OPCurCode  = LC_CashCur
                       LC_ACCurCode  = LC_ToCurCode 
                       LC_OPCode     = {&CASH-CLIENT}.
            END.
      END CASE.
   END.
   ELSE DO:
      ASSIGN LC_CreditAcc = LC_FromGL.
      CASE LC_Source:
           WHEN "1" THEN DO:
                ASSIGN LC_DocLibelle = SEL-CurList + " CASH Transfer Between St#" + GC_Station + " and St#" + LC_OtherStation
                       LC_DBLibelle  = SEL-CurList + " CASH Trf. To St#" + LC_OtherStation
                       LC_CRLibelle  = SEL-CurList + " CASH Trf. From St#" + GC_Station
                       LI_PIN        = 0
                       LI_PINSeq     = 0
                       LL_DB3rdParty = no
                       LC_DebitAcc   = LC_ToGL
                       LC_OPCurCode  = LC_CashCur
                       LC_ACCurCode  = LC_CashCur
                       LC_OPCode     = {&CASH-CASH}
                       LD_CurAmt     = LD_Amount.
            END.
           WHEN "2" THEN DO:
                ASSIGN LC_DocLibelle = SEL-CurList + " CASH Transfer Between St#" + GC_Station +
                                         " and Bank: " + 
                                         PERSONS.Maiden + " (" +
                                         ACCOUNTS.Acc_Name + ") A/c# " +
                                         Trim(String(ACCOUNTS.PIN, ">>>>>>>9")) +
                                         "-" + String(ACCOUNTS.PIN_Seq, "99")
                       LC_DBLibelle  = LC_Libelle
                       LC_CRLibelle  = SEL-CurList + " CASH Trf.To(" + 
                                         PERSONS.Maiden + ") Bk a/c# " +
                                         Trim(String(ACCOUNTS.PIN, ">>>>>>>9")) +
                                         "-" + String(ACCOUNTS.PIN_Seq, "99")
                       LI_PIN        = ACCOUNTS.PIN 
                       LI_PINSeq     = ACCOUNTS.PIN_Seq
                       LL_DB3rdParty = yes
                       LC_DebitAcc   = ACCOUNTS.GL_No
                       LC_OPCurCode  = LC_CashCur
                       LC_ACCurCode  = LC_CashCur
                       LC_OPCode     = {&CASH-BANK}
                       LD_CurAmt     = LD_Amount.
            END.
      END CASE.
   END.

   /* Create G/L Document Header */
   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = INTEGER(GC_Station)
          GLDOCHDR.Doc_No       = LI_Doc_No
          GLDOCHDR.Doc_Date     = TODAY
          GLDOCHDR.Doc_Source   = LC_OPCode
          GLDOCHDR.Doc_Desc     = LC_DocLibelle
          GLDOCHDR.LC_Credit    = 0
          GLDOCHDR.LC_Debit     = 0
          GLDOCHDR.Link_Type    = ""
          GLDOCHDR.Link_Refer   = ""
          GLDOCHDR.Nbr_Details  = 0
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Balanced     = no
          GLDOCHDR.Posted       = no
          GLDOCHDR.Reversed     = no
          LI_DocDetail          = 0
          LD_TotDBLC            = 0
          LD_TotCRLC            = 0.

   /* DEBIT */
   IF LL_DB3rdParty 
      THEN ASSIGN LPI_PIN    = LI_PIN
                  LPI_PINSeq = LI_PINSeq.
      ELSE ASSIGN LPI_PIN    = 0
                  LPI_PINSeq = 0.
   IF LC_Source = "3" THEN
      ASSIGN LC_AcCurCode = LC_OPCurCode.

   IF {&IN-COMING} THEN
      RUN CreateDocDetail (LL_DB3rdParty, LPI_PIN, LPI_PINSeq, 
                        LC_DebitAcc,
                        LC_DBLibelle,
                        LC_OPCurCode,
                        LC_AcCurCode,
                        - (LD_Amount),
                        - (LD_AmountLC),
                        ABSOLUTE(LD_Amount),
                        - (LD_CCAmount)).
   ELSE
      RUN CreateDocDetail (LL_DB3rdParty, LPI_PIN, LPI_PINSeq, 
                        LC_DebitAcc,
                        LC_DBLibelle,
                        LC_OPCurCode,
                        LC_AcCurCode,
                        - (LD_Amount - LD_Charges),
                        - (LD_AmountLC - LD_ChargesLC),
                        ABSOLUTE(LD_Amount - LD_Charges),
                        - (LD_CCAmount - LD_ChargesCC)).
      
   /* CREDIT */
   IF LL_CR3rdParty 
      THEN ASSIGN LPI_PIN    = LI_PIN
                  LPI_PINSeq = LI_PINSeq.
      ELSE ASSIGN LPI_PIN    = 0
                  LPI_PINSeq = 0.
   IF LC_Source = "3" THEN
      ASSIGN LC_AcCurCode = LC_TOCurCode.

   IF {&IN-COMING} THEN
      RUN CreateDocDetail (LL_CR3rdParty, LPI_PIN, LPI_PINSeq, 
                        LC_CreditAcc,
                        LC_CRLibelle,
                        LC_OPCurCode,
                        LC_AcCurCode,
                        (LD_CurAmt + LD_Charges),
                        (LD_AmountLC + LD_ChargesLC),
                        ABSOLUTE(LD_Amount + LD_Charges),
                        (LD_CCAmount + LD_ChargesCC)).
   ELSE
      RUN CreateDocDetail (LL_CR3rdParty, LPI_PIN, LPI_PINSeq, 
                        LC_CreditAcc,
                        LC_CRLibelle,
                        LC_OPCurCode,
                        LC_AcCurCode,
                        LD_CurAmt,
                        LD_AmountLC,
                        ABSOLUTE(LD_Amount),
                        LD_CCAmount).
   
   /* Bank Charges */
   IF LD_Charges > 0 THEN DO:
      RUN CreateDocDetail (no, 0, 0, 
                           LC_ChargesAcc,
                           "Bank Charges",
                           LC_OPCurCode,
                           "01",
                           - LD_ChargesLC,
                           - LD_ChargesLC,
                           LD_Charges,
                           - LD_ChargesCC).
   END.
   /* Update Document Header */
   ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
          GLDOCHDR.LC_Credit    = LD_TotCRLC
          GLDOCHDR.LC_Debit     = LD_TotDBLC
          GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
          LR_HdrRecID           = RECID(GLDOCHDR).
   IF NOT GLDOCHDR.Balanced THEN DO:
      /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                  LC Amounts              Date: Sep. 27th, 1999 */
      RUN acc\gl\DocAdjLC.p (LR_HdrRecID).     /* Try to Adjust */
      IF RETURN-VALUE = "" THEN DO:
         ASSIGN LD_TotDBLC = 0
                LD_TotCRLC = 0.
         FOR EACH GLDOCDET OF GLDOCHDR NO-LOCK:
             IF GLDOCDET.LC_Amount < 0
                THEN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
                ELSE LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
         END.
         ASSIGN GLDOCHDR.LC_Credit = LD_TotCRLC
                GLDOCHDR.LC_Debit  = LD_TotDBLC
                GLDOCHDR.Balanced  = (LD_TotDBLC = LD_TotCRLC).
         IF NOT GLDOCHDR.Balanced THEN DO:
            MESSAGE "W  A  R  N  I  N  G" SKIP(1)
                    "Generated Document Not Balanced" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            LC_Work = GC_Dir + "GLDocErr.txt".
            RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
            RUN util\ViewFilD.w (LC_WORK).
            UNDO TRN-COMMIT, RETURN "UNBALANCED".
         END.
      END.
      ELSE DO:
         LC_Work = RETURN-VALUE.
         MESSAGE "W  A  R  N  I  N  G" SKIP(1)
                 "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                 "Generated Document Not Balanced" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         LC_Work = GC_Dir + "GLDocErr.txt".
         RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
         RUN util\ViewFilD.w (LC_WORK).
         UNDO TRN-COMMIT, RETURN "UNBALANCED".
      END.
   END.

   RUN acc\gl\DOC-POST.p (LR_HdrRecID).
   IF RETURN-VALUE = "ERROR" THEN 
      UNDO TRN-COMMIT, RETURN "POSTING".
   IF LL_RollBack THEN DO:
      ASSIGN LL_WORK = no.
      MESSAGE " ROLL-BACK OPTION" SKIP(1)
              "Commit Transaction?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN DO:
         RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
         RUN util\ViewFilD.w (LC_WORK).
         UNDO TRN-COMMIT, RETURN "ROLL-BACK-OPTION".
      END.
   END.
END.   /* TRANSACTION */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDetail Main-Dlg 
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
DEF INPUT PARAMETER    XC_AccCur_Code    AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XFC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XLC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XOC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XCC_Amount        AS DEC    NO-UNDO.

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":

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
          GLDOCDET.Cur_Code    = XC_AccCur_Code
          GLDOCDET.Doc_Libelle = XC_Libelle
          GLDOCDET.Org_Cur     = XC_Cur_Code
          GLDOCDET.OC_Amount   = XOC_Amount
          GLDOCDET.FC_Amount   = XFC_Amount
          GLDOCDET.LC_Amount   = XLC_Amount
          GLDOCDET.CC_Amount   = XCC_Amount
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  DISPLAY SEL-CurList LC_SrcHdr LC_Operation LC_Source LC_Action LD_Amount 
          LC_DocNo LC_Station LC_Cashier LD_Today 
      WITH FRAME Main-Dlg.
  IF AVAILABLE STATIONS THEN 
    DISPLAY STATIONS.AcceptCash STATIONS.PayCash STATIONS.AccountSettle 
          STATIONS.CheckPayment STATIONS.CashName 
      WITH FRAME Main-Dlg.
  ENABLE B_Reports B_Help STATIONS.AcceptCash SEL-CurList STATIONS.PayCash 
         STATIONS.AccountSettle STATIONS.CheckPayment LC_Operation LD_Amount 
         B_Done 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDocumentNo Main-Dlg 
PROCEDURE GetDocumentNo :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                        AND GLDOCHDR.Station_No  = INTEGER(GC_Station) 
                         NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR
      THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
      ELSE LI_Doc_No = 1.
   ASSIGN LC_DocNo   = GC_Fiscal + "/" + GC_Station + "-" + 
                       STRING(LI_Doc_No,"9999999").
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Dlg 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LL_OK     AS LOG   NO-UNDO.
DEF VAR LC_Errors AS CHAR  NO-UNDO.
DEF VAR LC_CRLF   AS CHAR  NO-UNDO.

DO WITH FRAME Main-Dlg:  
   ASSIGN LC_CRLF   = chr(13) + chr(10)
          LL_OK     = yes
          LC_Errors = "".
   
   /* Validate Entered Data */

   IF LC_Source > "1" THEN DO:
      ASSIGN LC_Libelle.
      IF LC_Libelle = "" THEN 
         ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Libelle is Mandatory"
                LL_OK     = no.
      IF LC_Source = "3" THEN DO:            /* Client */
         IF (LD_CurAmt = 0 OR
             LD_CurAmt = ?) THEN
            ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Invalid C/Y Amount!"
                   LL_OK     = no.
         ELSE DO:
            IF ABSOLUTE(LD_CurAmt - LD_CashCurAmt) > LI_MaxDif THEN 
               ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Max. Allowed Difference: " + TRIM(STRING(LI_MaxDif,">>>,>>9")) + " " + SEL-CurList2
                      LL_OK     = no.
         END.
         ASSIGN LD_CurAmt = LD_CashCurAmt.
         /* DISPLAY LD_CurAmt WITH FRAME Main-Dlg. */
      END.
   END.

   IF LD_Charges >= LD_Amount THEN DO:
         ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Wrong Charges Amount"
                LL_OK     = no.
   END.         

   IF NOT LL_OK THEN DO:
      ASSIGN LC_ERRORS = SUBSTR(LC_Errors,3).
      MESSAGE LC_Errors SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Correct Error(s) and Retry".
      RETURN "ERROR".
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


