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
        File: insur\UnpAgt.w
 Description: UNPAID by Agent
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           UNPAGT
&SCOPED-DEFINE MAIN-TABLE       UNPAID
&SCOPED-DEFINE WHERE-CLAUSE     WHERE UNPAID.Prm_Status = LC_Status AND UNPAID.Agt_Code = LC_AgtCode ~
  AND UNPAID.PIN >= LI_FromPIN AND UNPAID.PIN <= LI_ToPIN ~
  AND ( IF ( UNPAID.Prm_Status = "U" ) AND ( (  TODAY - UNPAID.DueDate ) < 0 ) THEN 0 ELSE (  TODAY - UNPAID.DueDate ) ) ~
       >= ( IF UNPAID.Prm_Status = "U" THEN  LI_NbLateDays ELSE (TODAY - UNPAID.DueDate) )  NO-LOCK, ~
      EACH PERSONS  OF UNPAID NO-LOCK, ~
      EACH CURRENCY OF UNPAID NO-LOCK

/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PC_AgtCode  AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR PC_AgtCode   AS CHAR INIT "N021" NO-UNDO.
&ENDIF

DEF VAR P_Action         AS CHAR INIT "View"  NO-UNDO.
DEF VAR LI_FromPIN       AS INT               NO-UNDO.
DEF VAR LI_ToPIN         AS INT               NO-UNDO.
DEF VAR LC_LocalCurrency AS CHAR              NO-UNDO.
DEF VAR LC_Type          AS CHAR              NO-UNDO.
DEF VAR LC_Refer         AS CHAR              NO-UNDO.
DEF VAR LR_PolREC        AS RECID             NO-UNDO.
DEF VAR LL_CanChangeCom  AS LOG               NO-UNDO.
DEF VAR LL_CanChangeCol  AS LOG               NO-UNDO.
DEF VAR LC_NewColCode    AS CHAR              NO-UNDO.
DEF VAR LC_Status        AS CHAR INIT "U" NO-UNDO.
DEF VAR MAIN-REC AS RECID NO-UNDO.
DEF VAR LR_SavedRecID AS RECID NO-UNDO.
DEF VAR LL_RSPLicensed AS LOG NO-UNDO.
DEF VAR LC_AgtName AS CHAR NO-UNDO.
DEF VAR LL_CanKCLADVCOM  AS LOG              NO-UNDO.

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
&Scoped-define INTERNAL-TABLES UNPAID PERSONS CURRENCY

/* Definitions for BROWSE UNPAID-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-UNPAID-BRW UNPAID.PIN ~
(PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family) ~
(UNPAID.Product + (IF UNPAID.ReferCode = "PAR#" THEN " *" ELSE "")) ~
UNPAID.Policy_No CURRENCY.Cur_Short UNPAID.TotalFC ~
(UNPAID.TotalFC - UNPAID.PaidFC - UNPAID.Discount - UNPAID.AddDiscountFC) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNPAID-BRW UNPAID.PIN 
&Scoped-define ENABLED-TABLES-IN-QUERY-UNPAID-BRW UNPAID
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-UNPAID-BRW UNPAID
&Scoped-define QUERY-STRING-UNPAID-BRW FOR EACH UNPAID ~
      WHERE UNPAID.Prm_Status = LC_Status ~
 AND UNPAID.Agt_Code = LC_AgtCode ~
 AND UNPAID.PIN >= LI_FromPIN ~
 AND UNPAID.PIN <= LI_ToPIN NO-LOCK, ~
      EACH PERSONS OF UNPAID NO-LOCK, ~
      EACH CURRENCY OF UNPAID NO-LOCK
&Scoped-define OPEN-QUERY-UNPAID-BRW OPEN QUERY UNPAID-BRW FOR EACH UNPAID ~
      WHERE UNPAID.Prm_Status = LC_Status ~
 AND UNPAID.Agt_Code = LC_AgtCode ~
 AND UNPAID.PIN >= LI_FromPIN ~
 AND UNPAID.PIN <= LI_ToPIN NO-LOCK, ~
      EACH PERSONS OF UNPAID NO-LOCK, ~
      EACH CURRENCY OF UNPAID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNPAID-BRW UNPAID PERSONS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-UNPAID-BRW UNPAID
&Scoped-define SECOND-TABLE-IN-QUERY-UNPAID-BRW PERSONS
&Scoped-define THIRD-TABLE-IN-QUERY-UNPAID-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-UNPAID-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LI_OnlyPIN B_Reports B_Done CB_Status ~
LI_NbLateDays LL_Self UNPAID-BRW LC_RecordType Bn_Discount Bn_Collector ~
Bn_Subscription Bn_Payments RECT-3 
&Scoped-Define DISPLAYED-FIELDS CURRENCY.Cur_Short UNPAID.TotalFC ~
UNPAID.DueDate UNPAID.PaidDate UNPAID.PaidFC UNPAID.UnclearedFC ~
UNPAID.CollectorCode UNPAID.Col_Code UNPAID.SerialNo 
&Scoped-define DISPLAYED-TABLES CURRENCY UNPAID
&Scoped-define FIRST-DISPLAYED-TABLE CURRENCY
&Scoped-define SECOND-DISPLAYED-TABLE UNPAID
&Scoped-Define DISPLAYED-OBJECTS LC_AgtCode LC_AgentName LI_OnlyPIN ~
CB_Status LI_NbLateDays LL_Self LC_RecordType LI_HolderPIN LC_HolderName ~
LI_InsPIN LC_InsName LD_Discount LI_DaysLate LD_Outstanding ~
LC_CollectorName LC_ColName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,LinkFields,List-5,List-6                        */
&Scoped-define List-1 LC_RecordType Bn_ChangeCom Bn_Discount Bn_Collector ~
Bn_Subscription Bn_Payments LI_HolderPIN LC_HolderName CURRENCY.Cur_Short ~
LI_InsPIN LC_InsName LD_Discount UNPAID.DueDate UNPAID.PaidDate LI_DaysLate ~
UNPAID.CollectorCode LC_CollectorName UNPAID.Col_Code LC_ColName ~
UNPAID.SerialNo 
&Scoped-define LinkFields Bn_LinkDetails cLinkDesc 
&Scoped-define List-5 CURRENCY.Cur_Short UNPAID.DueDate UNPAID.PaidDate ~
LI_DaysLate 
&Scoped-define List-6 LD_AgtComAmt LD_ComRate LD_ComAmt LD_IntComRate ~
LD_IntComAmt SUBFYL.Inception SUBFYL.Expiry 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_CancelADV 
     LABEL "Cancel advance on commission" 
     SIZE 32.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ChangeCom 
     LABEL "Commission":L 
     SIZE 17.4 BY 1.14 TOOLTIP "Change Commission"
     FONT 4.

DEFINE BUTTON Bn_Collector 
     LABEL "Collector":L 
     SIZE 17.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Discount 
     LABEL "Apply &Discount":L 
     SIZE 17.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_LinkDetails 
     LABEL "View Details..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Payments 
     LABEL "&Show Payments":L 
     SIZE 17.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reschedule 
     LABEL "Reschedule Payment..." 
     SIZE 34.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reset 
     LABEL "Reset Query" 
     SIZE 15.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Subscription 
     LABEL "Su&bscriptions":L 
     SIZE 17.4 BY 1.14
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

DEFINE VARIABLE CB_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Unpaid" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Unpaid","Paid","Waiting","Cancelled" 
     DROP-DOWN-LIST
     SIZE 18.8 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_RecordType AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 36.2 BY 3.19
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE cLinkDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Note" 
      VIEW-AS TEXT 
     SIZE 38.8 BY .76
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 60 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(4)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 8.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CollectorName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ColName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_HolderName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 61 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_AgtComAmt AS DECIMAL FORMAT " ->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Agent Com. Amount" 
      VIEW-AS TEXT 
     SIZE 19.8 BY .76
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_ComAmt AS DECIMAL FORMAT " ->>>,>>>,>>9.99<":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19.8 BY .76
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Com" 
      VIEW-AS TEXT 
     SIZE 13 BY .76
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Discount AS DECIMAL FORMAT " ->>>,>>>,>>9.99" INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 23 BY .71
     BGCOLOR 0 FGCOLOR 11 .

DEFINE VARIABLE LD_IntComAmt AS DECIMAL FORMAT " ->>>,>>>,>>9.99<":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19.8 BY .76 TOOLTIP "Introducer's Commission"
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_IntComRate AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Introd" 
      VIEW-AS TEXT 
     SIZE 11.8 BY .76 TOOLTIP "Introducer % (Com.Amount)"
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Outstanding AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Unpaid" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 0 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LI_DaysLate AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "Days Late" 
      VIEW-AS TEXT 
     SIZE 11.8 BY .62
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LI_HolderPIN AS INTEGER FORMAT " >>>>>>>":U INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .76
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT " >>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .76
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_NbLateDays AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "For Late Days >=" 
     VIEW-AS FILL-IN 
     SIZE 8.2 BY 1 TOOLTIP "Press Enter to Show the Late Days Unpaid"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_OnlyPIN AS INTEGER FORMAT ">>>>>>>":U INITIAL 0 
     LABEL "&Show Only PIN" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 12.4 BY 1.62.

DEFINE VARIABLE LL_Self AS LOGICAL INITIAL no 
     LABEL "Self":L 
     VIEW-AS TOGGLE-BOX
     SIZE 8.6 BY .86 TOOLTIP "Activate to show records where Agent is the Payer."
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY UNPAID-BRW FOR 
      UNPAID, 
      PERSONS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNPAID-BRW MAIN-WIN _STRUCTURED
  QUERY UNPAID-BRW NO-LOCK DISPLAY
      UNPAID.PIN COLUMN-LABEL "Payer PIN" FORMAT ">>>>>>>9":U COLUMN-FGCOLOR 4
      (PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family) COLUMN-LABEL "Payer Full Name" FORMAT "X(43)":U
            COLUMN-FONT 4
      (UNPAID.Product + (IF UNPAID.ReferCode = "PAR#" THEN " *" ELSE "")) COLUMN-LABEL "Prod(*)" FORMAT "X(5)":U
      UNPAID.Policy_No COLUMN-LABEL "Policy No." FORMAT ">>>>>>>>":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)":U
      UNPAID.TotalFC COLUMN-LABEL "Total Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
      (UNPAID.TotalFC - UNPAID.PaidFC - UNPAID.Discount - UNPAID.AddDiscountFC) COLUMN-LABEL "Unpaid amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
  ENABLE
      UNPAID.PIN
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 125.8 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_AgtCode AT ROW 1.14 COL 11.6 COLON-ALIGNED
     LC_AgentName AT ROW 1.14 COL 23 NO-LABEL
     LI_OnlyPIN AT ROW 1.14 COL 99.6 COLON-ALIGNED HELP
          "Enter Payer PIN to restrict Query on, or 0 for All" AUTO-RETURN 
     B_Reports AT ROW 1.33 COL 116.2 HELP
          "Reports"
     B_Done AT ROW 1.33 COL 122 HELP
          "Done"
     CB_Status AT ROW 2.29 COL 11.6 COLON-ALIGNED HELP
          "Select What to Show"
     LI_NbLateDays AT ROW 2.29 COL 51.6 COLON-ALIGNED
     Bn_CancelADV AT ROW 2.29 COL 71.6 HELP
          "Cancel Advance on commission"
     LL_Self AT ROW 2.33 COL 105.2 HELP
          "Show Records where Agent is Himself the Payer."
     UNPAID-BRW AT ROW 3.52 COL 2.2 HELP
          "Agent's Records"
     LC_RecordType AT ROW 19.57 COL 92 NO-LABEL
     Bn_ChangeCom AT ROW 21.62 COL 2.2 HELP
          "Change Commissions"
     Bn_Discount AT ROW 21.62 COL 20.4 HELP
          "Apply / Show Discount"
     Bn_Collector AT ROW 21.62 COL 38.6 HELP
          "Change Collector Code"
     Bn_Reschedule AT ROW 21.62 COL 56.8 HELP
          "Reschedule Payment"
     Bn_Subscription AT ROW 22.86 COL 2.2 HELP
          "Show Policy Subscription Records"
     Bn_Payments AT ROW 22.86 COL 20.4 HELP
          "Show Payments"
     Bn_LinkDetails AT ROW 22.86 COL 91.6 HELP
          "Show Details"
     Bn_Reset AT ROW 22.86 COL 112.2 HELP
          "Reset Query"
     LI_HolderPIN AT ROW 14.95 COL 14.2 COLON-ALIGNED
     LC_HolderName AT ROW 14.95 COL 28.2 COLON-ALIGNED NO-LABEL
     CURRENCY.Cur_Short AT ROW 14.95 COL 103 COLON-ALIGNED NO-LABEL FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 23 BY .76
          BGCOLOR 0 FGCOLOR 14 
     UNPAID.TotalFC AT ROW 15.71 COL 103 COLON-ALIGNED
          LABEL "Total due" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .71
          BGCOLOR 0 FGCOLOR 11 
     LI_InsPIN AT ROW 15.76 COL 14.2 COLON-ALIGNED
     LC_InsName AT ROW 15.76 COL 28.2 COLON-ALIGNED NO-LABEL
     LD_Discount AT ROW 16.43 COL 103 COLON-ALIGNED HELP
          "Discount Amount"
     UNPAID.DueDate AT ROW 16.67 COL 14.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 4 
     UNPAID.PaidDate AT ROW 16.67 COL 45.8 COLON-ALIGNED
          LABEL "Paid on"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     LI_DaysLate AT ROW 16.67 COL 77.4 COLON-ALIGNED
     UNPAID.PaidFC AT ROW 17.14 COL 103 COLON-ALIGNED
          LABEL "Paid" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .71
          BGCOLOR 0 FGCOLOR 11 
     LD_AgtComAmt AT ROW 17.43 COL 28.2 COLON-ALIGNED
     UNPAID.UnclearedFC AT ROW 17.86 COL 103 COLON-ALIGNED
          LABEL "Uncleared" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .76
          BGCOLOR 0 FGCOLOR 11 
     LD_ComRate AT ROW 18.29 COL 14.2 COLON-ALIGNED
     LD_ComAmt AT ROW 18.29 COL 28.2 COLON-ALIGNED NO-LABEL
     LD_IntComRate AT ROW 18.29 COL 57.2 COLON-ALIGNED
     LD_IntComAmt AT ROW 18.29 COL 69.4 COLON-ALIGNED NO-LABEL
     LD_Outstanding AT ROW 18.62 COL 103 COLON-ALIGNED
     UNPAID.CollectorCode AT ROW 19.1 COL 14.2 COLON-ALIGNED FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 13 BY .76
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 129 BY 23.24
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_CollectorName AT ROW 19.1 COL 28.2 COLON-ALIGNED NO-LABEL
     UNPAID.Col_Code AT ROW 19.91 COL 14.2 COLON-ALIGNED
          LABEL "Dispatcher" FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 13 BY .76
          BGCOLOR 7 FGCOLOR 14 
     LC_ColName AT ROW 19.91 COL 28.2 COLON-ALIGNED NO-LABEL
     UNPAID.SerialNo AT ROW 20.76 COL 14.2 COLON-ALIGNED
          LABEL "s/n" FORMAT ">>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 16.6 BY .76
          FGCOLOR 7 
     SUBFYL.Inception AT ROW 20.76 COL 50.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 15 BY .76
          FGCOLOR 4 
     SUBFYL.Expiry AT ROW 20.76 COL 74.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 15 BY .76
          FGCOLOR 4 
     cLinkDesc AT ROW 23.05 COL 50.2 COLON-ALIGNED
     RECT-3 AT ROW 1.14 COL 115.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 129 BY 23.24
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
         TITLE              = "Unpaid by Agent"
         COLUMN             = 50.8
         ROW                = 7.52
         HEIGHT             = 23.24
         WIDTH              = 129
         MAX-HEIGHT         = 34.62
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 34.62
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
/* BROWSE-TAB UNPAID-BRW LL_Self MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_CancelADV IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_ChangeCom IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON Bn_Collector IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_Discount IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_LinkDetails IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
ASSIGN 
       Bn_LinkDetails:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Payments IN FRAME MAIN-FRAME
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
/* SETTINGS FOR FILL-IN cLinkDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cLinkDesc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.CollectorCode IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPAID.Col_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME MAIN-FRAME
   NO-ENABLE 1 5 EXP-FORMAT                                             */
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

/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CollectorName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_ColName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_HolderName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR EDITOR LC_RecordType IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_RecordType:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LD_AgtComAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_AgtComAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ComAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_ComAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_ComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Discount IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_IntComAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_IntComAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_IntComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_IntComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Outstanding IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_DaysLate IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR FILL-IN LI_HolderPIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN UNPAID.PaidDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 5 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN UNPAID.PaidFC IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN UNPAID.SerialNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNPAID.TotalFC IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN UNPAID.UnclearedFC IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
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
     _TblList          = "ims.UNPAID,ims.PERSONS OF ims.UNPAID,ims.CURRENCY OF ims.UNPAID"
     _Options          = "NO-LOCK"
     _Where[1]         = "UNPAID.Prm_Status = LC_Status
 AND UNPAID.Agt_Code = LC_AgtCode
 AND UNPAID.PIN >= LI_FromPIN
 AND UNPAID.PIN <= LI_ToPIN"
     _JoinCode[2]      = "POLCOM.Pol_SerNo = UNPAID.ReferNo"
     _FldNameList[1]   > ims.UNPAID.PIN
"UNPAID.PIN" "Payer PIN" ? "integer" ? 4 ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(PERSONS.FirstName + "" "" + PERSONS.Father + "" "" + PERSONS.Family)" "Payer Full Name" "X(43)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(UNPAID.Product + (IF UNPAID.ReferCode = ""PAR#"" THEN "" *"" ELSE """"))" "Prod(*)" "X(5)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.UNPAID.Policy_No
"UNPAID.Policy_No" "Policy No." ">>>>>>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.UNPAID.TotalFC
"UNPAID.TotalFC" "Total Amount" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"(UNPAID.TotalFC - UNPAID.PaidFC - UNPAID.Discount - UNPAID.AddDiscountFC)" "Unpaid amount" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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


&Scoped-define SELF-NAME Bn_CancelADV
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CancelADV MAIN-WIN
ON CHOOSE OF Bn_CancelADV IN FRAME MAIN-FRAME /* Cancel advance on commission */
DO:
   
    DEFINE VARIABLE LI_Year   AS INTEGER    NO-UNDO.
    DEFINE VARIABLE LI_Mnth   AS INTEGER    NO-UNDO.
    DEFINE VARIABLE LI_ComVal AS INTEGER    NO-UNDO.

       LL_Work = no.
      MESSAGE "Sure you want to cancel the Advance of Commission?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.

     ELSE DO:
        ADV-COM:
        DO TRANSACTION
           ON ERROR  UNDO ADV-COM, RETURN "ERROR"
           ON ENDKEY UNDO ADV-COM, RETURN "ERROR"
           ON STOP   UNDO ADV-COM, RETURN "ERROR"
           ON QUIT   UNDO ADV-COM, RETURN "ERROR"
            WITH FRAME MAIN-FRAME:
              ASSIGN LI_Year   = Year(Unpaid.DueDate)
                            LI_Mnth   = MONTH(Unpaid.DueDate)
                            LI_ComVal = (LI_Year * 100) + LI_Mnth.
        
              FIND B-Unpaid WHERE B-UNPAID.ReferCode  = UNPAID.ReferCode 
                                         AND B-UNPAID.SerialNo   = UNPAID.SerialNo 
                                         AND B-UNPAID.Prm_Status = "U"
                                         AND UNPAID.PaidFC       = 0 exclusive-LOCK NO-WAIT NO-ERROR .
        
                         IF AVAILABLE B-Unpaid  THEN DO:
        
                          /*   FOR EACH COMFILE WHERE COMFILE.Agt_Code = UNPAID.Agt_Code AND COMFILE.ComValue = LI_ComVal
                                             AND COMFILE.CUR_Code       = Unpaid.Cur_Code
                                             AND COMFILE.Rectype        = '6'
                                             AND COMFILE.ComSerno       = UNPAID.SerialNo exclusive-LOCK :
                                 /*AND ABS(COMFILE.FC_ComAmt) =  ABS(UNPAID.TotalFC)    */
                           */
                             FOR EACH COMFILE WHERE    COMFILE.ComSerno       = UNPAID.SerialNo 
                                AND COMFILE.Rectype        = '6' exclusive-LOCK :
        
                                    /*IF AVAIL COMFILE THEN DO:*/
                                 ASSIGN COMFILE.ComStatus   = "C"
                                        COMFILE.ComRate     = 0
                                        COMFILE.FC_ComAmt   = 0 
                                        COMFILE.OvrRate     = 0 
                                        COMFILE.IntRate     = 0
                                        COMFILE.FC_Discount = 0
                                        COMFILE.IntRate     = 0 
                                        COMFILE.OvrRate     = 0 
                                        COMFILE.LC_Discount = 0
                                        COMFILE.LC_ComAmt   = 0.
        
                            /* END.*/
                             END.
        
        
        
                                ASSIGN B-UNPAID.Prm_Status = "C"
                                    B-UNPAID.OtherData  = B-UNPAID.OtherData + " CancelDoneBy= " + GC_UserId + " | Date= " + string(TODAY,"99/99/9999") + " |".
                                 {&open-query-unpaid-brw}
                                 /*ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
                                  LL_Work = UNPAID-BRW:REFRESH().*/
                                  APPLY "VALUE-CHANGED" TO UNPAID-BRW.
                                  APPLY "ENTRY" TO UNPAID-BRW.
        
                         END.
        
               END.

             
          END.
      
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
   IF AVAILABLE UNPAID THEN DO:
      RUN acc\settlDet.w (BUFFER UNPAID).
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      APPLY "ENTRY" TO SELF.
   END.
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
   RUN acc\subfyl.w (LR_PolREC, MAIN-WIN).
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
   RUN PrintBrowse.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Status MAIN-WIN
ON VALUE-CHANGED OF CB_Status IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN {&SELF-NAME}.
   ASSIGN LC_Status = SUBSTR(CB_Status,1,1).
   IF LC_Status = "U" THEN
       DISPLAY LI_NBLateDays WITH FRAME MAIN-FRAME .
   ELSE DO:
       ASSIGN LI_NBLateDays = 0 .
       HIDE  LI_NBLateDays .
   END.
   RUN OpenQuery.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NbLateDays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NbLateDays MAIN-WIN
ON LEAVE OF LI_NbLateDays IN FRAME MAIN-FRAME /* For Late Days >= */
DO:
  ASSIGN {&SELF-NAME}  .
  RUN OpenQuery.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_OnlyPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_OnlyPIN MAIN-WIN
ON HELP OF LI_OnlyPIN IN FRAME MAIN-FRAME /* Show Only PIN */
DO:
   {incl\PINHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_OnlyPIN MAIN-WIN
ON LEAVE OF LI_OnlyPIN IN FRAME MAIN-FRAME /* Show Only PIN */
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_OnlyPIN = 0 THEN DO:
      ASSIGN LI_FromPIN = 0
             LI_ToPIN   = 99999999.
   END.
   ELSE DO:
      RUN lib\GetPName.p (LI_OnlyPIN, yes, OUTPUT LC_Work).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_FromPIN = LI_OnlyPIN
             LI_ToPIN   = LI_OnlyPIN.
   END.
   ASSIGN LC_Status = "U"
          CB_Status = "Unpaid".
   DISPLAY LI_OnlyPIN
           CB_Status
      WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Self
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Self MAIN-WIN
ON VALUE-CHANGED OF LL_Self IN FRAME MAIN-FRAME /* Self */
DO:
   ASSIGN LL_Self.
   IF LL_Self THEN
      ASSIGN LI_OnlyPIN = AGENTS.PIN
             LI_FromPIN = AGENTS.PIN
             LI_ToPIN   = AGENTS.PIN
             LC_Status  = "U"
             CB_Status  = "Unpaid".
   ELSE 
      ASSIGN LI_OnlyPIN = 0
             LI_FromPIN = 0
             LI_ToPIN   = 99999999.

   DISPLAY LI_OnlyPIN
           CB_Status
      WITH FRAME MAIN-FRAME.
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
            LC_Tooltip = REPLACE(LC_Tooltip,"|"," ")
             LC_Tooltip = REPLACE(LC_Tooltip,"=",":")
            UNPAID-BRW:TOOLTIP = LC_Tooltip.
      END.
      
      FIND CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE"
                   AND CODES.Code     = UNPAID.ReferCode NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CODES THEN 
         ASSIGN LC_Refer = "**ERROR**"
                LC_Type  = ?.
      ELSE
         ASSIGN LC_Refer = CODES.Eng_Full
                LC_Type  = CODES.Frn_Short.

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
           
            ASSIGN  UNPAID-BRW:TOOLTIP = LC_Tooltip.
            IF UNPAID.ReferCode = "ADV#" AND Unpaid.PaidFC = 0 AND LC_Status = "U" THEN DO:
             
                IF MONTH(TODAY) = MONTH(Unpaid.DueDate)AND
                    (ENTRY(1,Bn_CancelADV:PRIVATE-DATA) = "1") THEN DO:
                    ENABLE Bn_CancelADV.
              END.
              ELSE DO:
                DISABLE Bn_CancelADV.
              END.
            END.
            ELSE DO: 
               DISABLE Bn_CancelADV.
            END.
         
            /*Mirna*/
         END.
      END.
      IF LL_RSPLicensed THEN DO:
         Bn_Reschedule:SENSITIVE = (UNPAID.Prm_Status = "U") AND
                                   (UNPAID.UnclearedFC = 0) AND
                                   (LD_Outstanding <> 0).
      END.
      ASSIGN LD_Discount    = UNPAID.Discount + UNPAID.AddDiscountFC
             LD_Outstanding = UNPAID.TotalFC - UNPAID.PaidFC - LD_Discount
             Bn_Payments:SENSITIVE = (UNPAID.PaidFC <> 0)
             Bn_Discount:SENSITIVE = UNPAID.ReferCode = "POL#" AND
                                     (ENTRY(1,Bn_Discount:PRIVATE-DATA) = "1")
             LI_Work = (IF UNPAID.TotalFC > 0 THEN 11 ELSE 10)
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
         HIDE UNPAID.SerialNo /*UNPAID.Agt_Code*/ UNPAID.CollectorCode UNPAID.Col_Code 
              LI_HolderPIN LI_InsPIN LC_HolderName LC_CollectorName LC_ColName /*LC_AgtName*/
              LD_Discount {&LIST-6}.
         ASSIGN LC_InsName = LC_Refer + " " + UNPAID.ReferCode + 
                             TRIM(STRING(UNPAID.SerialNo,">>>,>>>,>>9"))
                Bn_Subscription:SENSITIVE = no
                Bn_Discount:SENSITIVE     = no.
         DISPLAY LC_InsName
                 UNPAID.PaidDate
                 UNPAID.TotalFC UNPAID.PaidFC UNPAID.UnclearedFC
                 LD_Outstanding
                 {&LIST-5} LC_RecordType.
         LC_RecordType:SCREEN-VALUE = "(*) " + LC_Refer.
         DISABLE Bn_ChangeCom Bn_Collector WITH FRAME MAIN-FRAME.
         RETURN NO-APPLY.
      END.
      ELSE DO:
         ASSIGN Bn_Discount:SENSITIVE = (UNPAID.Prm_Status =  "U")    AND 
                                        (UNPAID.ReferCode  = "POL#") AND
                                        (ENTRY(1,Bn_Discount:PRIVATE-DATA) = "1")
                Bn_Discount:LABEL     = (IF UNPAID.Prm_Status = "U"
                                            THEN "Apply &Discount"
                                            ELSE "Show &Discount")
                Bn_Discount:TOOLTIP   = (IF UNPAID.Prm_Status = "U"
                                            THEN "Apply Discount"
                                            ELSE "Show Discount").
      END.
      /* OTHERWISE */
      RUN lib\GetAName.p (UNPAID.Agt_Code, ?, OUTPUT LC_AgtName).
      RUN lib\GetColct.p (UNPAID.Col_Code, ?, OUTPUT LC_ColName).
      RUN lib\GetColct.p (UNPAID.CollectorCode, ?, OUTPUT LC_CollectorName).
      ASSIGN LC_Work = (IF UNPAID.ReferCode = "PAR#" THEN "0" ELSE "1")
             Bn_Subscription:SENSITIVE = (LC_Work = "1").
      FIND POLCOM WHERE POLCOM.Rec_Type  = LC_Work
                    AND POLCOM.Product   = UNPAID.Product
                    AND POLCOM.Policy_No = UNPAID.Policy_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN 
         ASSIGN LI_HolderPIN  = 0
                LI_InsPIN     = 0
                Bn_Subscription:SENSITIVE = no
                LC_HolderName = (IF LC_Work = "0" 
                                    THEN "*** Policy "
                                    ELSE "*** Proposal ") + "Record Not Found ***"
                LC_InsName    = "".
      ELSE DO:
         ASSIGN LR_PolRec     = RECID(POLCOM)
                LI_HolderPIN  = POLCOM.PIN
                LI_InsPIN     = POLCOM.InsPIN.
         RUN lib\GetPName.p (LI_HolderPIN, no, OUTPUT LC_HolderName).
         IF LI_InsPIN = LI_HolderPIN THEN
            ASSIGN LC_InsName = LC_HolderName.
         ELSE
            RUN lib\GetPName.p (LI_InsPIN, no, OUTPUT LC_InsName).
      END.
      RUN NoOp.
      DISPLAY {&LIST-1}
         WITH FRAME MAIN-FRAME.
      IF SUBSTR(UNPAID.Col_Code,1,1) = "%" AND
         SUBSTR(UNPAID.Col_Code,2) = UNPAID.Agt_Code THEN
         ASSIGN UNPAID.Col_Code:SCREEN-VALUE = "Agent" /* UNPAID.Agt_Code */
                LC_ColName:SCREEN-VALUE      = LC_AgtName.
      IF SUBSTR(UNPAID.CollectorCode,1,1) = "%" AND
         SUBSTR(UNPAID.CollectorCode,2) = UNPAID.Agt_Code THEN
         ASSIGN UNPAID.CollectorCode:SCREEN-VALUE = "Agent" /* UNPAID.Agt_Code */
                LC_CollectorName:SCREEN-VALUE     = LC_AgtName.
      IF UNPAID.Col_Code = "" THEN 
         ASSIGN UNPAID.Col_Code:SCREEN-VALUE = "" /* UNPAID.Agt_Code */
                LC_ColName:SCREEN-VALUE      = LC_AgtName.
         DISPLAY LD_Outstanding
                 UNPAID.TotalFC UNPAID.PaidFC UNPAID.UnclearedFC.
      IF LOOKUP(UNPAID.ReferCode,"POL#,REF#") > 0 THEN DO:
         FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
         IF AVAILABLE SUBFYL THEN DO:
            ASSIGN LD_AgtComAmt = 0.
            RUN insur\sml-crsubcom.p(BUFFER polcom,BUFFER subfyl,OUTPUT LD_AgtComAmt).
            FIND Product WHERE Product.Product = Subfyl.Product NO-LOCK NO-ERROR.
            IF AVAIL Product THEN DO:
                IF Product.ALProduct THEN DO:
                    /* Added by A.J. on 31/10/2003 */
                    RUN insur\cmpcom.p(BUFFER subfyl, OUTPUT LD_ComRate, OUTPUT LD_ComAmt).
                    /**/
                END.
                ELSE DO: 
                    RUN GetComAmount (BUFFER SUBFYL, BUFFER POLCOM, OUTPUT LD_ComAmt).
                    ASSIGN LD_ComRate    = SUBFYL.Com_Rate.
                END.
            END.

            ASSIGN /*LD_ComRate    = SUBFYL.Com_Rate */
                   LD_IntComRate = SUBFYL.IntrodComRate
                   /*LD_ComAmt     = ROUND(SUBFYL.FC_Net * LD_ComRate / 100, 2)*/
                   LD_IntComAmt  = ROUND(LD_ComAmt * LD_IntComRate / 100, 2)
                   Bn_Collector:SENSITIVE = INDEX("UW",UNPAID.Prm_Status) > 0 AND
                                            LL_CanChangeCol.
                   Bn_ChangeCom:SENSITIVE = SUBFYL.FC_Net <> 0 AND
                                            INDEX("UW",UNPAID.Prm_Status) > 0 AND
                                            LL_CanChangeCom.
            DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
            
            IF SUBFYL.Endors_No = 0 THEN
               LC_RecordType:SCREEN-VALUE = "(*) First " + LC_Refer + chr(10) +
                                UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No)).
            ELSE
               LC_RecordType:SCREEN-VALUE = "(*) " + LC_Refer + chr(10) +
                                UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No)) +
                                " E# " + TRIM(STRING(SUBFYL.Endors_No)).
         END.
      END.
      ELSE DO:
         DISABLE Bn_ChangeCom WITH FRAME MAIN-FRAME.
         HIDE {&LIST-6}.
         LC_RecordType:SCREEN-VALUE = LC_Refer.
      END.
   END.
   ELSE DO:
      DISABLE Bn_ChangeCom WITH FRAME MAIN-FRAME.
      HIDE {&LIST-1} LC_RecordType {&LIST-6} cLinkDesc Bn_LinkDetails Bn_Reschedule
            LD_Outstanding UNPAID.TotalFC UNPAID.PaidFC UNPAID.UnclearedFC Bn_CancelADV.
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
{Insur\GetComAmount.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_AgtCode LC_AgentName LI_OnlyPIN CB_Status LI_NbLateDays LL_Self 
          LC_RecordType LI_HolderPIN LC_HolderName LI_InsPIN LC_InsName 
          LD_Discount LI_DaysLate LD_Outstanding LC_CollectorName LC_ColName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE UNPAID THEN 
    DISPLAY UNPAID.TotalFC UNPAID.DueDate UNPAID.PaidDate UNPAID.PaidFC 
          UNPAID.UnclearedFC UNPAID.CollectorCode UNPAID.Col_Code 
          UNPAID.SerialNo 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE LI_OnlyPIN B_Reports B_Done CB_Status LI_NbLateDays LL_Self UNPAID-BRW 
         LC_RecordType Bn_Discount Bn_Collector Bn_Subscription Bn_Payments 
         RECT-3 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NoOp MAIN-WIN 
PROCEDURE NoOp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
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
   OPEN QUERY UNPAID-BRW
        FOR EACH UNPAID 
                 {&WHERE-CLAUSE}.
               IF AVAILABLE UNPAID THEN DO:
      GET FIRST UNPAID-BRW.
      REPOSITION UNPAID-BRW TO RECID RECID(UNPAID) NO-ERROR.
   END.
   APPLY "ENTRY" TO UNPAID-BRW.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintBrowse MAIN-WIN 
PROCEDURE PrintBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-REC = RECID(UNPAID)
          UNPAID-BRW:PRIVATE-DATA = CB_Status:SCREEN-VALUE + " Records of Agent: " + 
                                   LC_AgtCode + " - " + LC_AgentName.
   RUN util\BrwSend.w (UNPAID-BRW:Handle).
   REPOSITION UNPAID-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO UNPAID-BRW.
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
   ENABLE CB_Status LI_OnlyPIN LL_Self.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_RSPLicensed AND
      Bn_Reschedule:HIDDEN THEN DO:
      Bn_Reschedule:VISIBLE = yes.
   END.
   ASSIGN LL_Work = UNPAID-BRW:MOVE-AFTER-TAB(LI_OnlyPIN:Handle)
          LR_SavedRecID = ?.
   RUN OpenQuery.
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
    FIND FIRST SYSENV NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
    ASSIGN LL_RSPLicensed = (LOOKUP("RSP", SYSENV.CRCField, "-") > 0).
    FIND AGENTS WHERE AGENTS.Agt_Code = PC_AgtCode NO-LOCK NO-ERROR.
    IF NOT AVAILABLE AGENTS THEN RETURN "ERROR".
    FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
    RUN lib\CanDoIt.p ("UnpAgt", "ChangeCom", OUTPUT LL_CanChangeCom).
    RUN lib\CanDoIt.p ("UnpAgt", "ChangeCol", OUTPUT LL_CanChangeCol).
    
    ASSIGN MAIN-WIN:TITLE = "Unpaid Premiums by Agent"
           UNPAID.PIN:READ-ONLY IN BROWSE UNPAID-BRW = yes
           LC_AgtCode     = PC_AgtCode
           LC_AgentName   = {incl\FullName.i}
           LI_FromPIN     = 0
           LI_ToPIN       = 99999999.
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
         IF UNPAID.LinkReferCode <> "OPF#" AND
            B-UNPAID.Agt_Code <> LC_AgtCode THEN DO:
            MESSAGE "Selected Record Must belong to Agent:" LC_AgtCode SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
            RETURN "ERROR".
         END.
         OPEN QUERY UNPAID-BRW
              FOR EACH UNPAID WHERE UNPAID.ReferCode = cRefer
                                AND UNPAID.SerialNo = iSerial NO-LOCK,
                  EACH PERSONS  OF UNPAID NO-LOCK,
                  EACH CURRENCY OF UNPAID NO-LOCK.
         DISABLE CB_Status LI_OnlyPIN LL_Self.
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

