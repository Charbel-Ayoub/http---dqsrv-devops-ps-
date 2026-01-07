&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  acc\SubJornl.w
      PURPOSE:  Insurance Subscrptions Journal
   PARAMETERS:  Input        Journal Code
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE FORCE-FIRST-UW   no
&SCOPED-DEFINE MODULE           SUBJORNL
&SCOPED-DEFINE MAIN-TABLE       SUBFYL
&SCOPED-DEFINE MAIN-WHERE       WHERE SUBFYL.Sub_Journal = PC_Journal AND SUBFYL.Issued >= LD_FromDate ~
 AND SUBFYL.Issued <= LD_ToDate
/* &SCOPED-DEFINE MAIN-VALIDATE     insur\Polcom.vld */
/* &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      CB_Months
/* &SCOPED-DEFINE CAPS-LIST      */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER PC_Journal AS CHAR          NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
   DO:
      DEF VAR PC_Journal AS CHAR  NO-UNDO.
      FIND JOURNAL WHERE JOURNAL.Sub_Journal = "02" NO-LOCK NO-ERROR.
      IF AVAILABLE JOURNAL THEN PC_Journal = JOURNAL.Sub_Journal.
                           ELSE PC_Journal = "".
   END.
&ENDIF


{incl\TM-InitX.i}
{incl\GetProg.i}

DEF VAR LL_CanEdit    AS LOG  NO-UNDO.
DEF VAR LL_1UWMember  AS LOG  NO-UNDO.
DEF VAR LL_2UWMember  AS LOG  NO-UNDO.
DEF VAR LL_3UWMember  AS LOG  NO-UNDO.
DEF VAR LI_UWLevel    AS INT  NO-UNDO.

DEF VAR LC_CC_Short   LIKE CURRENCY.Cur_Short NO-UNDO.
DEF VAR LC_Products   AS CHAR NO-UNDO.
DEF VAR LC_PROD_CODES AS CHAR NO-UNDO.
DEF VAR LI_PolicyFrom AS INT  NO-UNDO.
DEF VAR LI_PolicyTo   AS INT  NO-UNDO.
DEF VAR LC_OldAction  AS CHAR NO-UNDO.
DEF VAR LC_Pyramid    AS CHAR NO-UNDO.
DEF VAR LC_AccPINName AS CHAR NO-UNDO.
DEF VAR LI_AgtPIN     AS INT  NO-UNDO.
DEF VAR LI_Errors     AS INT  NO-UNDO.
DEF VAR LC_Errors     AS CHAR NO-UNDO.
DEF VAR LD_WDate      AS DATE NO-UNDO.
DEF VAR LC_PolStatus  AS CHAR NO-UNDO.
DEF VAR P_Action      AS CHAR NO-UNDO.
DEF VAR LC_Action     AS CHAR NO-UNDO.
DEF VAR LC_Focus      AS CHAR INIT "M" NO-UNDO.
DEF VAR LL_Choice     AS LOG  NO-UNDO.
DEF VAR MAIN-REC      AS RECID         NO-UNDO.
DEF VAR LH_Work       AS WIDGET-HANDLE NO-UNDO.
DEF VAR LC_CardName   AS CHAR NO-UNDO.

DEF VAR LD_FromDate   AS DATE NO-UNDO.
DEF VAR LD_ToDate     AS DATE NO-UNDO.
DEF VAR LI_Month      AS INT  NO-UNDO.
DEF VAR LC_Months     AS CHAR NO-UNDO.

DEF VAR LC_FileName AS CHAR  NO-UNDO.
DEF VAR LC_Program  AS CHAR  NO-UNDO.
DEF VAR LR_RecID    AS RECID NO-UNDO.
DEF VAR LD_CYRatDif AS DEC   NO-UNDO.
DEF VAR LI_CurDec   AS INT   NO-UNDO.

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
&Scoped-define INTERNAL-TABLES SUBFYL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
TRIM(SUBFYL.Product) + "/ " + TRIM(STRING(SUBFYL.Policy_No)) ~
SUBFYL.Endors_No ~
(Entry(Integer(SUBFYL.Sub_Type) + 1, "New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Sub_Journal = PC_Journal ~
 AND SUBFYL.Issued >= LD_FromDate ~
 AND SUBFYL.Issued <= LD_ToDate NO-LOCK ~
    BY SUBFYL.Product ~
       BY SUBFYL.Policy_No
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Sub_Journal = PC_Journal ~
 AND SUBFYL.Issued >= LD_FromDate ~
 AND SUBFYL.Issued <= LD_ToDate NO-LOCK ~
    BY SUBFYL.Product ~
       BY SUBFYL.Policy_No.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW SUBFYL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW SUBFYL


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_Reports ~
B_HELP B_Done Bn_OpenPolicy Bn_CurrentMonth B_Prev iDay CB_Months LI_Year ~
B_Next MAIN-BRW LC_Source LC_PayMode LC_WhoPays LL_IsIssued 
&Scoped-Define DISPLAYED-OBJECTS LC_Journal LC_JournalName iDay CB_Months ~
LI_Year LC_LocalCY LC_Source LD_ChgPct LC_PayMode LC_WhoPays LL_IsIssued ~
LC_AgtCode LC_AgentName LD_Discount LD_AddDiscount LI_Holder LC_HolderName ~
LI_InsPIN LC_InsuredName LI_Holder1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_AgentName LC_HolderName LC_InsuredName ~
LC_CreditCardNo LC_AccountName 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_CurrentMonth 
     LABEL "&Current Month":L 
     SIZE 17.6 BY 1.14 TOOLTIP "Show Current Month Premiums"
     FONT 4.

DEFINE BUTTON Bn_OpenPolicy 
     LABEL "Open &Policy":L 
     SIZE 26.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Exit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Next 
     IMAGE-UP FILE "icons\nextsmld":U
     LABEL "Next Day" 
     SIZE 4.6 BY .81.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Prev 
     IMAGE-UP FILE "icons\prev-sml":U
     LABEL "Previous Day" 
     SIZE 4.6 BY .81 TOOLTIP "Previous Day".

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 24 BY 1 TOOLTIP "Select Month"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iDay AS INTEGER FORMAT "99":U INITIAL 1 
     LABEL "Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AccDest AS CHARACTER FORMAT " XX" 
     LABEL "A/c Destination" 
      VIEW-AS TEXT 
     SIZE 6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AccountName AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 57.2 BY .62
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 45.6 BY .62
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT " X(4)" 
     LABEL "Agent" 
      VIEW-AS TEXT 
     SIZE 9.4 BY .62
     BGCOLOR 3 FGCOLOR 15 .

DEFINE VARIABLE LC_CreditCardNo AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 57.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_HolderName AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 63.2 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 63.2 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IntrodAgt AS CHARACTER FORMAT " X(4)" 
     LABEL "Introducer" 
      VIEW-AS TEXT 
     SIZE 9.4 BY .62 TOOLTIP "Introducer code"
     BGCOLOR 3 FGCOLOR 15 .

DEFINE VARIABLE LC_Journal AS CHARACTER FORMAT "X(2)":U 
     LABEL "Journal" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_JournalName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 61.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LocalCY AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05 TOOLTIP "Local Currency"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_PolCur AS CHARACTER FORMAT "X(4)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "Premium Status"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SubJournal AS CHARACTER FORMAT " XX" 
     LABEL "Journal" 
      VIEW-AS TEXT 
     SIZE 6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_AddDiscount AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Collection Discount" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62 TOOLTIP "Collection Discount"
     BGCOLOR 3 FGCOLOR 14 .

DEFINE VARIABLE LD_Charges AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Chrges" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ChargesLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ChgPct AS DECIMAL FORMAT ">>9.99 %" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1.05 TOOLTIP "Charges %"
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LD_ComAmt AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62 TOOLTIP "Commission Amount"
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_ComAmtLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT " >9.99%" INITIAL 0 
     LABEL "Com" 
      VIEW-AS TEXT 
     SIZE 9.4 BY .62 TOOLTIP "Agent's Commission rate"
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_Cost AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Cost" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CostLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Discount AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 3 FGCOLOR 14 .

DEFINE VARIABLE LD_Expiry AS DATE FORMAT "99/99/9999" 
     LABEL "To" 
      VIEW-AS TEXT 
     SIZE 14 BY .62 TOOLTIP "Expiry"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_Fixed AS DECIMAL FORMAT "->>>,>>9.99<" INITIAL 0 
     LABEL "Fixed" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_FixedLC AS DECIMAL FORMAT "->>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Inception AS DATE FORMAT "99/99/9999" 
     LABEL "From" 
      VIEW-AS TEXT 
     SIZE 14 BY .62 TOOLTIP "Inception"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_IntrodComRate AS DECIMAL FORMAT " >>9.99%" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 10.6 BY .62 TOOLTIP "Introducer Share of Commission"
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_Net AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Net" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_NetLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_PolCurRate AS DECIMAL FORMAT ">>,>>9.99<<<<" INITIAL 0 
     LABEL "@" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1.05 TOOLTIP "Central Bank Rate"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_PolRate AS DECIMAL FORMAT " >>,>>9.999999" INITIAL 0 
     LABEL "Pol. C/Y" 
      VIEW-AS TEXT 
     SIZE 20 BY .62 TOOLTIP "Policy C/Y Rate differs by > 1"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_Stamps AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Stamps" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_StampsLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Tax AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Tax" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TaxLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Total AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotalLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_AccPIN AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "Account" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_AccSeq AS INTEGER FORMAT " >>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_CCSeq AS INTEGER FORMAT " 99" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Copies AS INTEGER FORMAT ">9 Copies" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 14.4 BY 1.05 TOOLTIP "Nbr of Copies"
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LI_Holder AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 14 .

DEFINE VARIABLE LI_Holder1 AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "C/Card" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 15 .

DEFINE VARIABLE LI_PolSerNo AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Policy s/n" 
      VIEW-AS TEXT 
     SIZE 20 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_SubSerNo AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Sub. s/n" 
      VIEW-AS TEXT 
     SIZE 20 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT ">>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_PayMode AS CHARACTER INITIAL "C" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Cash/Check", "C",
"in Account", "A",
"Bank Order", "B",
"Credit Card", "K"
     SIZE 16.6 BY 3.38 TOOLTIP "Mode of Payment"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Source AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Direct", "0",
"Accepted", "1"
     SIZE 13.4 BY 1.76 TOOLTIP "Source of Business"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_WhoPays AS CHARACTER INITIAL "C" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Client", "C",
"Agent", "A",
"3rd Party", "3"
     SIZE 13 BY 3.29 TOOLTIP "Who Pays code"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15 BY 3.95.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.4 BY 3.95.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 121 BY 1.86.

DEFINE VARIABLE LL_IsIssued AS LOGICAL INITIAL no 
     LABEL "Issued":L 
     VIEW-AS TOGGLE-BOX
     SIZE 11.4 BY .62
     FGCOLOR 0  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      SUBFYL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      TRIM(SUBFYL.Product) + "/ " + TRIM(STRING(SUBFYL.Policy_No)) COLUMN-LABEL "Policy No" FORMAT "X(16)":U
      SUBFYL.Endors_No COLUMN-LABEL "Endors. No" FORMAT ">>>>>>>>":U
      (Entry(Integer(SUBFYL.Sub_Type) + 1, "New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation")) COLUMN-LABEL "Type" FORMAT "X(17)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 51.6 BY 13.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.67 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.67 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.67 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.67 COL 20.6 HELP
          "Delete Selected Record"
     B_Reports AT ROW 1.67 COL 104.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.67 COL 110.4 HELP
          "Help"
     B_Done AT ROW 1.67 COL 116 HELP
          "Exit this Process"
     LC_Journal AT ROW 1.81 COL 34.2 COLON-ALIGNED HELP
          "Enter Journal"
     LC_JournalName AT ROW 1.81 COL 40.4 COLON-ALIGNED NO-LABEL
     Bn_OpenPolicy AT ROW 3.43 COL 76.8 HELP
          "Show Selected Policy Record"
     Bn_CurrentMonth AT ROW 3.43 COL 104.8 HELP
          "Show Current Month's Journal"
     B_Prev AT ROW 3.48 COL 48.8 HELP
          "Previous Day"
     iDay AT ROW 3.76 COL 7.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_Months AT ROW 3.76 COL 14.4 COLON-ALIGNED NO-LABEL
     LI_Year AT ROW 3.76 COL 38.8 COLON-ALIGNED HELP
          "Year of Journal" NO-LABEL DEBLANK  AUTO-RETURN 
     B_Next AT ROW 4.24 COL 48.8 HELP
          "Next Day"
     LC_PolCur AT ROW 4.95 COL 75.2 COLON-ALIGNED
     LD_PolCurRate AT ROW 4.95 COL 91.4 COLON-ALIGNED HELP
          "Fixed Stamps in Currency"
     LC_LocalCY AT ROW 4.95 COL 109.8 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 5.1 COL 1.8 HELP
          "Subscription Entries"
     LC_Source AT ROW 5.67 COL 55 NO-LABEL
     LD_Net AT ROW 6.19 COL 75.2 COLON-ALIGNED HELP
          "Net Premium in Currency"
     LD_NetLC AT ROW 6.19 COL 98.4 COLON-ALIGNED HELP
          "Net Premium in Currency" NO-LABEL
     LD_Charges AT ROW 7.43 COL 75.2 COLON-ALIGNED
     LD_ChargesLC AT ROW 7.43 COL 98.4 COLON-ALIGNED NO-LABEL
     LD_ChgPct AT ROW 7.52 COL 53 COLON-ALIGNED HELP
          "Commission Rate" NO-LABEL
     LD_Cost AT ROW 8.67 COL 75.2 COLON-ALIGNED
     LD_CostLC AT ROW 8.67 COL 98.4 COLON-ALIGNED NO-LABEL
     LD_Fixed AT ROW 9.91 COL 75.2 COLON-ALIGNED HELP
          "Fixed Stamps in Currency"
     LD_FixedLC AT ROW 9.91 COL 98.4 COLON-ALIGNED HELP
          "Fixed Stamps in Currency" NO-LABEL
     LI_Copies AT ROW 10 COL 53 COLON-ALIGNED HELP
          "Fixed Stamps in Currency" NO-LABEL
     LD_Stamps AT ROW 11.14 COL 75.2 COLON-ALIGNED
     LD_StampsLC AT ROW 11.14 COL 98.4 COLON-ALIGNED NO-LABEL
     LD_Tax AT ROW 12.38 COL 75.2 COLON-ALIGNED
     LD_TaxLC AT ROW 12.38 COL 98.4 COLON-ALIGNED NO-LABEL
     LD_Total AT ROW 13.62 COL 75.2 COLON-ALIGNED HELP
          "Total Premium in Currency"
     LD_TotalLC AT ROW 13.62 COL 98.4 COLON-ALIGNED HELP
          "Total Premium in Currency" NO-LABEL
     LC_PayMode AT ROW 18.14 COL 90.8 NO-LABEL
     LC_WhoPays AT ROW 18.14 COL 108.8 NO-LABEL
     LL_IsIssued AT ROW 19.1 COL 20.6
     LC_AgtCode AT ROW 14.86 COL 65 COLON-ALIGNED
     LC_AgentName AT ROW 14.86 COL 75.2 COLON-ALIGNED NO-LABEL
     LD_ComRate AT ROW 15.52 COL 65 COLON-ALIGNED HELP
          "Commission Rate"
     LD_ComAmt AT ROW 15.52 COL 75.2 COLON-ALIGNED NO-LABEL
     LD_ComAmtLC AT ROW 15.52 COL 98.4 COLON-ALIGNED NO-LABEL
     LC_IntrodAgt AT ROW 16.19 COL 65 COLON-ALIGNED
     LD_IntrodComRate AT ROW 16.19 COL 75.2 COLON-ALIGNED HELP
          "Commission Rate" NO-LABEL
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.2 BY 23.19
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LD_Discount AT ROW 16.19 COL 98.4 COLON-ALIGNED HELP
          "Original Discount"
     LD_AddDiscount AT ROW 16.86 COL 98.4 COLON-ALIGNED HELP
          "Additional Discount"
     LD_Inception AT ROW 19.05 COL 37.4 COLON-ALIGNED
     LD_Expiry AT ROW 19.71 COL 37.4 COLON-ALIGNED
     LI_Holder AT ROW 20.48 COL 10.4 COLON-ALIGNED
     LC_HolderName AT ROW 20.48 COL 24 COLON-ALIGNED NO-LABEL
     LI_InsPIN AT ROW 21.14 COL 10.4 COLON-ALIGNED
     LC_InsuredName AT ROW 21.14 COL 24 COLON-ALIGNED NO-LABEL
     LI_Holder1 AT ROW 21.86 COL 10.4 COLON-ALIGNED
     LI_CCSeq AT ROW 21.86 COL 24 COLON-ALIGNED NO-LABEL
     LC_CreditCardNo AT ROW 21.86 COL 30 COLON-ALIGNED NO-LABEL
     LI_PolSerNo AT ROW 21.86 COL 100.8 COLON-ALIGNED
     LI_AccPIN AT ROW 22.57 COL 10.4 COLON-ALIGNED HELP
          "A/c's PIN"
     LI_AccSeq AT ROW 22.57 COL 24 COLON-ALIGNED NO-LABEL
     LC_AccountName AT ROW 22.57 COL 30 COLON-ALIGNED NO-LABEL
     LI_SubSerNo AT ROW 22.62 COL 100.8 COLON-ALIGNED
     LC_Status AT ROW 23.29 COL 10.4 COLON-ALIGNED
     LC_AccDest AT ROW 23.29 COL 62.2 COLON-ALIGNED HELP
          "Accounting Destination"
     LC_SubJournal AT ROW 23.29 COL 81.2 COLON-ALIGNED
     LD_PolRate AT ROW 23.29 COL 100.8 COLON-ALIGNED
     RECT-146 AT ROW 17.81 COL 107.8
     RECT-147 AT ROW 17.81 COL 89.8
     TOOLBAR-RECT AT ROW 1.43 COL 1.8
     " Payment" VIEW-AS TEXT
          SIZE 9.8 BY .67 AT ROW 17.52 COL 90.8
          FONT 4
     " By" VIEW-AS TEXT
          SIZE 4.4 BY .67 AT ROW 17.52 COL 109
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.2 BY 23.19
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-SUBFYL T "NEW SHARED" NO-UNDO ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Subscription Journal"
         COLUMN             = 81
         ROW                = 8.67
         HEIGHT             = 23.19
         WIDTH              = 123.2
         MAX-HEIGHT         = 23.19
         MAX-WIDTH          = 123.2
         VIRTUAL-HEIGHT     = 23.19
         VIRTUAL-WIDTH      = 123.2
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
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_LocalCY MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SUBJORNL-MAIN".

/* SETTINGS FOR FILL-IN LC_AccDest IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_AccDest:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_AccountName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_AccountName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CreditCardNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_CreditCardNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_HolderName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_IntrodAgt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_IntrodAgt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Journal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_JournalName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LocalCY IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PolCur IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_PolCur:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Status:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_SubJournal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_SubJournal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_AddDiscount IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Charges IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_ChargesLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_ChgPct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_ComAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ComAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ComAmtLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ComAmtLC:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Cost IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_CostLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Discount IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Expiry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Fixed IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_FixedLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Inception:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_IntrodComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_IntrodComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Net IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_NetLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_PolCurRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_PolRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_PolRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Stamps IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_StampsLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Tax IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_TaxLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Total IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_TotalLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_AccPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_AccPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_AccSeq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_AccSeq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_CCSeq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_CCSeq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Copies IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_Holder IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Holder1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PolSerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_PolSerNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_SubSerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_SubSerNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.SUBFYL"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.SUBFYL.Product|yes,ims.SUBFYL.Policy_No|yes"
     _Where[1]         = "SUBFYL.Sub_Journal = PC_Journal
 AND SUBFYL.Issued >= LD_FromDate
 AND SUBFYL.Issued <= LD_ToDate"
     _FldNameList[1]   > "_<CALC>"
"TRIM(SUBFYL.Product) + ""/ "" + TRIM(STRING(SUBFYL.Policy_No))" "Policy No" "X(16)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SUBFYL.Endors_No
"SUBFYL.Endors_No" "Endors. No" ">>>>>>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(Entry(Integer(SUBFYL.Sub_Type) + 1, ""New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation""))" "Type" "X(17)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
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


&Scoped-define SELF-NAME Bn_CurrentMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CurrentMonth MAIN-WIN
ON CHOOSE OF Bn_CurrentMonth IN FRAME MAIN-FRAME /* Current Month */
DO:
   ASSIGN LI_Month   = MONTH(TODAY)
          LI_Year    = YEAR(TODAY)
          iDay = 1
          CB_Months  = ENTRY(LI_Month, LC_Months).
   DISPLAY CB_Months
           LI_Year
           iDay
      WITH FRAME MAIN-FRAME.
   RUN SetDates.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_OpenPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_OpenPolicy MAIN-WIN
ON CHOOSE OF Bn_OpenPolicy IN FRAME MAIN-FRAME /* Open Policy */
DO:
   FIND PRODUCT WHERE PRODUCT.Product = SUBFYL.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN DO:
      MESSAGE "Product" SUBFYL.Product "was Not Found!" SKIP(1)
              "Corrupted Database - Please Inform System Admin!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF PRODUCT.Group_Pol THEN DO:
      ASSIGN MAIN-WIN:VISIBLE = no.
      RUN insur\group\groups.w(SUBFYL.PIN).
      ASSIGN MAIN-WIN:VISIBLE = yes.
   END.
   ELSE DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Policy Serial# " + Trim(String(SUBFYL.Pol_SerNo, ">>>>>>>>9")) +
                     " was Not Found!" SKIP
                 "Please, Inform System Admin."
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      RUN insur\PolMain.w (BUFFER POLCOM, "View", MAIN-WIN).
   END.
   CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Next MAIN-WIN
ON CHOOSE OF B_Next IN FRAME MAIN-FRAME /* Next Day */
DO:
   IF iDay > 31 THEN RETURN NO-APPLY.
   ASSIGN iDay = iDay + 1.
   RUN SetDates.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DISPLAY iDay WITH FRAME MAIN-FRAME.
   RUN Open_Query.     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Prev
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Prev MAIN-WIN
ON CHOOSE OF B_Prev IN FRAME MAIN-FRAME /* Previous Day */
DO:
   IF iDay < 2 THEN RETURN NO-APPLY.
   ASSIGN iDay = iDay - 1.
   RUN SetDates.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DISPLAY iDay WITH FRAME MAIN-FRAME.
   RUN Open_Query.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN PrintReceipt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-WIN
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME
DO:
   ASSIGN CB_Months
          LI_Month = CB_Months:LOOKUP(CB_Months)
          iDay = 1.
   DISPLAY iDay WITH FRAME MAIN-FRAME.
   RUN SetDates.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iDay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iDay MAIN-WIN
ON LEAVE OF iDay IN FRAME MAIN-FRAME /* Date */
DO:
   ASSIGN iDay.
   IF iDay < 1 THEN DO:
      MESSAGE "Invalid Day!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN SetDates.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PayMode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PayMode MAIN-WIN
ON VALUE-CHANGED OF LC_PayMode IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Source
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Source MAIN-WIN
ON VALUE-CHANGED OF LC_Source IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_WhoPays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_WhoPays MAIN-WIN
ON VALUE-CHANGED OF LC_WhoPays IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year MAIN-WIN
ON LEAVE OF LI_Year IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Year.
   IF LI_Year = 0 OR
      LI_Year > INTEGER(GC_Fiscal) + 1 THEN DO:
      MESSAGE "Invalid Year of Journal"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LI_Year < 100 THEN
      ASSIGN LI_Year = LI_Year + 1900
             LI_Year:SCREEN-VALUE = STRING(LI_Year,"9999").
   RUN SetDates.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_IsIssued
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_IsIssued MAIN-WIN
ON VALUE-CHANGED OF LL_IsIssued IN FRAME MAIN-FRAME /* Issued */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Delete.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN CB_Months:INNER-LINES = 12
         Bn_CurrentMonth:SENSITIVE = (MONTH(TODAY) <> LI_Month OR
                                      YEAR(TODAY)  <> LI_Year).
  IF AVAILABLE ({&MAIN-TABLE}) THEN
       ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
  ELSE ASSIGN MAIN-REC = ?.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Add.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Open.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Open.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
      
      RUN Update_Buttons.
      ASSIGN MAIN-REC = RECID({&MAIN-TABLE})
             Bn_OpenPolicy:SENSITIVE = AVAILABLE POLCOM.
      IF NOT AVAILABLE POLCOM THEN DO:
          RUN lib\GetPName.p  (SUBFYL.PIN, no, OUTPUT LC_HolderName).
          HIDE LC_LocalCY     LC_PolCur     LI_Holder      LI_InsPIN     LC_AgtCode
               LC_AgentName   LC_InsuredName LD_PolCurRate
               LD_Net         LD_Charges    LD_Cost        LD_Fixed      LI_Copies
               LD_Stamps      LD_Tax        LD_Total       LC_PolCur     LD_ComAmt
               LD_NetLC       LD_ChargesLC  LD_CostLC      LD_FixedLC    LC_LocalCY
               LD_StampsLC    LD_TaxLC      LD_TotalLC     LD_ComAmtLC
               LD_ComRate     LL_IsIssued   LC_Source      LC_PayMode    LC_Status
               LC_WhoPays     LI_AccPIN     LI_AccSeq      LI_Holder1    LI_CCSeq
               LC_AccountName LD_ChgPct     LD_Inception   LD_Expiry     LC_CreditCardNo
               LC_AccDest     LC_SubJournal LI_SubSerNo    LI_PolSerNo
               LC_IntrodAgt   LD_IntrodComRate
            IN FRAME MAIN-FRAME.
          DISPLAY LC_HolderName WITH FRAME MAIN-FRAME.
          RETURN.
      END.
      RUN lib\GetFull.p ("_SUB-STATUS", SUBFYL.Sub_Status, "0", no, OUTPUT LC_Status).
      RUN lib\GetCYDes.p(SUBFYL.Cur_Code, no, OUTPUT LC_WORK).
      ASSIGN LC_PolCur     = ENTRY(2, LC_WORK)
             LI_CurDec     = INTEGER(ENTRY(3, LC_WORK))
             LC_AgtCode    = SUBFYL.Agt_Code
             LI_InsPIN     = POLCOM.InsPIN
             LI_Holder     = SUBFYL.PIN
             LI_Holder1    = SUBFYL.Acc_PIN
             LD_ChgPct     = POLCOM.ChargesPct
             LD_ComRate    = SUBFYL.Com_Rate
             LL_IsIssued   = SUBFYL.Is_Issued
             LC_Source     = SUBFYL.Src_of_Bus
             LC_PayMode    = SUBFYL.Pay_Mode
             LC_WhoPays    = SUBFYL.Who_Pays
             LI_AccPIN     = SUBFYL.Acc_PIN
             LI_AccSeq     = SUBFYL.Acc_PIN_Seq
             LI_CCSeq      = SUBFYL.CC_Seq
             LD_Net        = SUBFYL.FC_Net
             LD_Charges    = SUBFYL.FC_Charges 
             LD_Cost       = SUBFYL.FC_Cost
             LD_Fixed      = SUBFYL.FC_Fixed 
             LI_Copies     = POLCOM.Nbr_Copies
             LD_Stamps     = SUBFYL.FC_Stamps
             LD_Tax        = SUBFYL.FC_Tax
             LD_Total      = SUBFYL.FC_Total
             LD_ComAmt     = ROUND(SUBFYL.FC_Net * SUBFYL.Com_Rate / 100, LI_CurDec)
             LD_NetLC      = SUBFYL.LC_Net
             LD_ChargesLC  = SUBFYL.LC_Charges 
             LD_CostLC     = SUBFYL.LC_Cost
             LD_FixedLC    = SUBFYL.LC_Fixed 
             LD_StampsLC   = SUBFYL.LC_Stamps
             LD_TaxLC      = SUBFYL.LC_Tax   
             LD_TotalLC    = SUBFYL.LC_Total
             LD_ComAmtLC   = ROUND(SUBFYL.LC_Net * SUBFYL.Com_Rate / 100, LI_CurDec)
             LD_Inception  = SUBFYL.Inception
             LD_Expiry     = SUBFYL.Expiry
             LC_AccDest    = SUBFYL.Acc_Dest
             LC_SubJournal = SUBFYL.Sub_Journal
             LI_SubSerNo   = SUBFYL.Sub_SerNo
             LI_PolSerNo   = SUBFYL.Pol_SerNo
             LD_Discount   = SUBFYL.Discount
             LD_AddDiscount = SUBFYL.AddDiscount
             LD_PolRate    = SUBFYL.LC_Net / SUBFYL.FC_Net.
      RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PolCurRate).
      RUN lib\GetAName.p  (SUBFYL.Agt_Code, no, OUTPUT LC_AgentName).
      RUN lib\GetPName.p  (SUBFYL.PIN,      no, OUTPUT LC_HolderName).
      ASSIGN LD_CYRatDif = ABSOLUTE(LD_PolCurRate - LD_PolRate).
      IF POLCOM.InsPIN <> POLCOM.PIN THEN DO:
         IF POLCOM.InsPIN <> 0 THEN DO:
            RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_InsuredName).
         END.
         ELSE DO:
            ASSIGN LC_InsuredName = "".
         END.
      END.
      ELSE DO:
         ASSIGN LC_InsuredName = LC_HolderName.
      END.

      IF LI_AccPIN > 0 AND LI_AccSeq > 0 THEN DO:
         IF LC_PayMode = "B" THEN DO:
            ASSIGN LI_AccPIN:LABEL = "B/Order".
            RUN lib\GetPName.p (LI_AccPIN, no, OUTPUT LC_AccountName).
            FIND BANKS WHERE BANKS.PIN = LI_AccPIN NO-LOCK NO-ERROR.
            IF AVAILABLE BANKS THEN DO:
               FIND BANKBR WHERE BANKBR.BankNo   = BANKS.BankNo 
                             AND BANKBR.BranchNo = LI_AccSeq NO-LOCK NO-ERROR.
               IF AVAILABLE BANKBR THEN DO:
                  ASSIGN LC_AccountName = LC_AccountName + " (" +
                                          BANKBR.BranchName + ")".
               END.
               ELSE 
                  ASSIGN LC_AccountName = LC_AccountName + " *** Inv.Branch ***".
            END.
         END.
         ELSE DO:
            ASSIGN LI_AccPIN:LABEL = "Account".
            RUN lib\GetACNam.p (LI_AccPIN, LI_AccSeq, no, OUTPUT LC_AccountName).
         END.
         DISPLAY LI_AccPIN LI_AccSeq LC_AccountName
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LC_AccountName = ""
                LI_AccPIN      = 0.
         HIDE LI_AccPIN LI_AccSeq LC_AccountName
           IN FRAME MAIN-FRAME.
      END.
      IF SUBFYL.IntrodAgt <> "" THEN DO:
         ASSIGN LC_IntrodAgt     = SUBFYL.IntrodAgt
                LD_IntrodComRate = SUBFYL.IntrodComRate.
         DISPLAY LC_IntrodAgt LD_IntrodComRate
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LC_IntrodAgt LD_IntrodComRate
           IN FRAME MAIN-FRAME.
      END.

      IF LI_CCSeq > 0 THEN DO:
         FIND CRCARDS WHERE CRCARDS.PIN    = SUBFYL.Acc_PIN
                        AND CRCARDS.CC_Seq = SUBFYL.CC_Seq NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CRCARDS THEN
            ASSIGN LC_CreditCardNo = "*** Error - C/Card Not Found! ***".
         ELSE DO:
            FIND CCARDSP WHERE CCARDSP.CC_ID = CRCARDS.CC_ID NO-LOCK NO-ERROR.
            IF NOT AVAILABLE CCARDSP THEN
               ASSIGN LC_CardName = "(Unknown)"
                      LC_Work     = "X(30)".
            ELSE
               ASSIGN LC_CardName = CCARDSP.CC_NAME
                      LC_Work     = CCARDSP.CC_Format.
            ASSIGN LC_CreditCardNo = LC_CardName + " " + 
                                     STRING(CRCARDS.CC_NO, LC_WORK).
         END.
         DISPLAY LI_Holder1 LI_CCSeq LC_CreditCardNo
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LI_Holder1 LI_CCSeq LC_CreditCardNo
           IN FRAME MAIN-FRAME.
      END.
      /* SUBFYL.Sub_Type is 0=New, 1=Endorsment, 3=Renewal, 
                            6=Pos. Born Dead,  7=Cancellation, 
                            8=Cancellation Bord Dead */
      ASSIGN LD_Net:FGCOLOR       = (IF LD_Net > 0       THEN 1 ELSE 4)
             LD_Charges:FGCOLOR   = (IF LD_Charges > 0   THEN 1 ELSE 4)
             LD_Cost:FGCOLOR      = (IF LD_Cost > 0      THEN 1 ELSE 4)
             LD_Fixed:FGCOLOR     = (IF LD_Fixed > 0     THEN 1 ELSE 4)
             LD_Stamps:FGCOLOR    = (IF LD_Stamps > 0    THEN 1 ELSE 4)
             LD_Tax:FGCOLOR       = (IF LD_Tax > 0       THEN 1 ELSE 4)
             LD_Total:FGCOLOR     = (IF LD_Total > 0     THEN 1 ELSE 4)
             LD_ComAmt:FGCOLOR    = (IF LD_ComAmt > 0    THEN 11 ELSE 15)
             LD_NetLC:FGCOLOR     = (IF LD_NetLC > 0     THEN 1 ELSE 4)
             LD_ChargesLC:FGCOLOR = (IF LD_ChargesLC > 0 THEN 1 ELSE 4)
             LD_CostLC:FGCOLOR    = (IF LD_CostLC > 0    THEN 1 ELSE 4)
             LD_FixedLC:FGCOLOR   = (IF LD_FixedLC > 0   THEN 1 ELSE 4)
             LD_StampsLC:FGCOLOR  = (IF LD_StampsLC > 0  THEN 1 ELSE 4)
             LD_TaxLC:FGCOLOR     = (IF LD_TaxLC > 0     THEN 1 ELSE 4)
             LD_TotalLC:FGCOLOR   = (IF LD_TotalLC > 0   THEN 1 ELSE 4)
             LD_ComAmtLC:FGCOLOR  = (IF LD_ComAmtLC > 0  THEN 11 ELSE 15).

      DISPLAY LD_Net         LD_Charges    LD_Cost        LD_Fixed    LI_Copies
              LD_Stamps      LD_Tax        LD_Total       LC_PolCur   LD_ComAmt
              LD_NetLC       LD_ChargesLC  LD_CostLC      LD_FixedLC  LC_LocalCY
              LD_StampsLC    LD_TaxLC      LD_TotalLC     LD_ComAmtLC
              LC_PolCur      LI_Holder     LI_InsPIN      LC_AgtCode
              LC_AgentName   LC_HolderName LC_InsuredName LD_PolCurRate
              LD_ComRate     LL_IsIssued   LC_Source      LC_PayMode
              LC_WhoPays     LD_ChgPct     LD_Inception   LD_Expiry   LC_Status
              LC_AccDest     LC_SubJournal LI_SubSerNo    LI_PolSerNo
              LD_AddDiscount LD_Discount
         WITH FRAME MAIN-FRAME.
      IF LD_CYRatDif > 1 
         THEN DISPLAY LD_PolRate WITH FRAME MAIN-FRAME.
         ELSE HIDE    LD_PolRate IN   FRAME MAIN-FRAME.
   END.
   ELSE DO:
      RUN Update_Buttons.
      ASSIGN Bn_OpenPolicy:SENSITIVE = no.
      HIDE LC_LocalCY     LC_PolCur     LI_Holder      LI_InsPIN     LC_AgtCode
           LC_AgentName   LC_HolderName LC_InsuredName LD_PolCurRate
           LD_Net         LD_Charges    LD_Cost        LD_Fixed      LI_Copies
           LD_Stamps      LD_Tax        LD_Total       LC_PolCur     LD_ComAmt
           LD_NetLC       LD_ChargesLC  LD_CostLC      LD_FixedLC    LC_LocalCY
           LD_StampsLC    LD_TaxLC      LD_TotalLC     LD_ComAmtLC
           LD_ComRate     LL_IsIssued   LC_Source      LC_PayMode    LC_Status
           LC_WhoPays     LI_AccPIN     LI_AccSeq      LI_Holder1    LI_CCSeq
           LC_AccountName LD_ChgPct     LD_Inception   LD_Expiry     LC_CreditCardNo
           LC_AccDest     LC_SubJournal LI_SubSerNo    LI_PolSerNo
           LC_IntrodAgt   LD_IntrodComRate LD_AddDiscount LD_Discount LD_PolRate
        IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

ASSIGN MAIN-WIN:TITLE = "Subscription Journal Records"
       P_Action       = "View"
       LC_Journal     = PC_Journal
       LC_Months      = {incl\Months.i}
       CB_Months:LIST-ITEMS = LC_Months
       LI_Month       = MONTH(TODAY)
       LI_Year        = YEAR(TODAY)
       iDay = 1
       CB_Months      = ENTRY(LI_Month, LC_Months).

RUN SetDates.

FIND JOURNAL WHERE JOURNAL.Sub_Journal = PC_Journal NO-LOCK NO-ERROR.
IF NOT AVAILABLE JOURNAL THEN RETURN "ERROR".
ASSIGN LC_JournalName = JOURNAL.Descr.


RUN lib\GetCYDes.p("01", no, OUTPUT LC_Work).
ASSIGN LC_LocalCY = ENTRY(2,LC_Work).

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_Journal LC_JournalName iDay CB_Months LI_Year LC_LocalCY LC_Source 
          LD_ChgPct LC_PayMode LC_WhoPays LL_IsIssued LC_AgtCode LC_AgentName 
          LD_Discount LD_AddDiscount LI_Holder LC_HolderName LI_InsPIN 
          LC_InsuredName LI_Holder1 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Reports B_HELP B_Done Bn_OpenPolicy 
         Bn_CurrentMonth B_Prev iDay CB_Months LI_Year B_Next MAIN-BRW 
         LC_Source LC_PayMode LC_WhoPays LL_IsIssued 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW 
          FOR EACH {&MAIN-TABLE} 
                   {&MAIN-WHERE} NO-LOCK
                BY SUBFYL.Product
                BY SUBFYL.Policy_No.
   LL_WORK = no.
   IF MAIN-REC <> ? THEN DO:
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
      IF ERROR-STATUS:ERROR THEN LL_WORK = yes.
   END.
   ELSE 
      LL_Work = yes.
   IF LL_Work THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE {&MAIN-TABLE} THEN
         MAIN-REC = RECID({&MAIN-TABLE}).
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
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
   CREATE T-SUBFYL.
   BUFFER-COPY   SUBFYL
            TO T-SUBFYL.
   ASSIGN LR_RecID    = RECID(T-SUBFYL)
          LC_FileName = GC_Dir + "SubRecpt.prn".
          LC_Program = GetProgram("insur\reports\D-Rceipt.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_FileName, LR_RecID).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFile.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDates MAIN-WIN 
PROCEDURE SetDates :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF iDay = 0 THEN DO:
      ASSIGN LD_FromDate = DATE(LI_Month, 01, LI_Year).
      IF LI_Month = 12 THEN
         ASSIGN LD_ToDate = DATE(12, 31, LI_Year).
      ELSE 
         ASSIGN LD_ToDate = DATE(LI_Month + 1, 01, LI_Year)
                LD_ToDate = LD_ToDate - 1.
   END.
   ELSE DO:
      ASSIGN LD_FromDate = DATE(LI_Month, iDay, LI_Year) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         MESSAGE "Day" iDay "is Invalid for" CB_Months:SCREEN-VALUE LI_Year SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO iDay.
         RETURN "ERROR".
      END.
      ASSIGN LD_ToDate = LD_FromDate.
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_WORK    = MAIN-BRW:MOVE-AFTER(LI_Year:Handle).
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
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
  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN DO:
     ASSIGN B_OPEN:SENSITIVE    = no
            B_ADD:SENSITIVE     = no
            B_EDIT:SENSITIVE    = no
            B_DELETE:SENSITIVE  = no
            B_REPORTS:SENSITIVE = (ENTRY(1,B_REPORTS:PRIVATE-DATA) = "1")
            B_REPORTS:TOOLTIP   = "Print Receipt".
     END.
   ELSE DO:
     ASSIGN B_OPEN:SENSITIVE          = no
            B_ADD:SENSITIVE           = no /* (ENTRY(1,B_ADD:PRIVATE-DATA)  = "1") */
            B_EDIT:SENSITIVE          = no
            B_DELETE:SENSITIVE        = no
            B_REPORTS:SENSITIVE       = no.
   END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

