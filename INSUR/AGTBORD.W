&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\AgtBord.w
 Description: Agent Commissions Bordereaux
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           AGTBORD
&SCOPED-DEFINE MAIN-TABLE       COMBRD
&SCOPED-DEFINE WHERE-CLAUSE     WHERE COMBRD.Agt_Code = LC_AgtCode AND COMBRD.BrdDate = LI_YearMonth NO-LOCK, ~
      EACH CURRENCY OF COMBRD NO-LOCK
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

&SCOPED-DEFINE UNPAID-BORD      UNPBRD-BRW LC_UnpBordHdr
&SCOPED-DEFINE ADV-RECORD       LC_Refer LD_TotalDisc /*COMADV.AdjDetails*/ COMADV.AdvDate LC_CYDesc1 LC_AdjDetails1 LC_AdjDetails2 
&SCOPED-DEFINE CUR-MONTH        LL_AllCur LC_CMCurCode LC_CMCurDesc LC_RecTypes

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PC_AgtCode  AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR PC_AgtCode   AS CHAR INIT "B020" NO-UNDO.
&ENDIF

DEF VAR P_Action     AS CHAR INIT "View"  NO-UNDO.
DEF VAR MAIN-REC     AS RECID             NO-UNDO.
DEF VAR LI_Month     AS INT               NO-UNDO.
DEF VAR LI_YearMonth AS INT               NO-UNDO.
DEF VAR LC_Months    AS CHAR              NO-UNDO.
DEF VAR LC_BordCur   AS CHAR              NO-UNDO.
DEF VAR LC_Work1     AS CHAR              NO-UNDO.
DEF VAR LC_FromCur   AS CHAR              NO-UNDO.
DEF VAR LC_ToCur     AS CHAR              NO-UNDO.
DEF VAR LC_FromType  AS CHAR              NO-UNDO.
DEF VAR LC_ToType    AS CHAR              NO-UNDO.
DEF VAR LC_Focus     AS CHAR              NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME BORD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COMBRD CURRENCY COMFILE

/* Definitions for BROWSE BORD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-BORD-BRW CURRENCY.Cur_Short COMBRD.FC_Net ~
COMBRD.BrdStatus 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BORD-BRW 
&Scoped-define QUERY-STRING-BORD-BRW FOR EACH COMBRD ~
      WHERE COMBRD.Agt_Code = LC_AgtCode ~
 AND COMBRD.BrdDate = LI_YearMonth NO-LOCK, ~
      EACH CURRENCY OF COMBRD NO-LOCK
&Scoped-define OPEN-QUERY-BORD-BRW OPEN QUERY BORD-BRW FOR EACH COMBRD ~
      WHERE COMBRD.Agt_Code = LC_AgtCode ~
 AND COMBRD.BrdDate = LI_YearMonth NO-LOCK, ~
      EACH CURRENCY OF COMBRD NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BORD-BRW COMBRD CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-BORD-BRW COMBRD
&Scoped-define SECOND-TABLE-IN-QUERY-BORD-BRW CURRENCY


/* Definitions for BROWSE COMFIL-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-COMFIL-BRW ~
(Entry(Integer(COMFILE.RecType) + 1, "Commission,Introd.Com,Override,Adjustment,Stamp/Tax,,Adv/Com.")) ~
COMFILE.ComSerNo (COMFILE.PolYear + 1) ~
(IF (COMFILE.Agt_Code = COMFILE.SrcAgt) THEN ("") ELSE (COMFILE.SrcAgt)) ~
CURRENCY.Cur_Short ~
(IF (COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate) = 0 THEN ("") ELSE (String(COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate,">>9.99%"))) ~
(IF (COMFILE.AppliedRate = 0) THEN ("") ELSE (String(COMFILE.AppliedRate,">>9.99%"))) ~
(COMFILE.FC_ComAmt + COMFILE.FC_Discount) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COMFIL-BRW COMFILE.ComSerNo 
&Scoped-define ENABLED-TABLES-IN-QUERY-COMFIL-BRW COMFILE
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-COMFIL-BRW COMFILE
&Scoped-define QUERY-STRING-COMFIL-BRW FOR EACH COMFILE ~
      WHERE COMFILE.Agt_Code = LC_AgtCode ~
 AND COMFILE.ComValue = LI_YearMonth ~
 AND COMFILE.Cur_Code = COMBRD.Cur_Code NO-LOCK, ~
      EACH CURRENCY OF COMFILE NO-LOCK
&Scoped-define OPEN-QUERY-COMFIL-BRW OPEN QUERY COMFIL-BRW FOR EACH COMFILE ~
      WHERE COMFILE.Agt_Code = LC_AgtCode ~
 AND COMFILE.ComValue = LI_YearMonth ~
 AND COMFILE.Cur_Code = COMBRD.Cur_Code NO-LOCK, ~
      EACH CURRENCY OF COMFILE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COMFIL-BRW COMFILE CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-COMFIL-BRW COMFILE
&Scoped-define SECOND-TABLE-IN-QUERY-COMFIL-BRW CURRENCY


/* Definitions for BROWSE UNPBRD-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-UNPBRD-BRW ~
(Substr(String(COMBRD.BrdDate,"999999"),1,4) + "/" + Substr(String(COMBRD.BrdDate,"999999"),5,2)) ~
CURRENCY.Cur_Short COMBRD.FC_Net 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNPBRD-BRW 
&Scoped-define QUERY-STRING-UNPBRD-BRW FOR EACH COMBRD ~
      WHERE COMBRD.Agt_Code = LC_AgtCode ~
 AND COMBRD.BrdStatus = "U" NO-LOCK, ~
      EACH CURRENCY OF COMBRD NO-LOCK
&Scoped-define OPEN-QUERY-UNPBRD-BRW OPEN QUERY UNPBRD-BRW FOR EACH COMBRD ~
      WHERE COMBRD.Agt_Code = LC_AgtCode ~
 AND COMBRD.BrdStatus = "U" NO-LOCK, ~
      EACH CURRENCY OF COMBRD NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNPBRD-BRW COMBRD CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-UNPBRD-BRW COMBRD
&Scoped-define SECOND-TABLE-IN-QUERY-UNPBRD-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-BORD-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Reports B_Done Bn_CurrentMonth ~
Bn_UnpaidBord CB_Months LI_Year Bn_Adjustment Bn_Advance BORD-BRW ~
COMFIL-BRW LC_Adjdetails2 LC_RecTypes LC_AdjDetails1 
&Scoped-Define DISPLAYED-FIELDS COMFILE.FC_Discount COMFILE.PolDuration 
&Scoped-define DISPLAYED-TABLES COMFILE
&Scoped-define FIRST-DISPLAYED-TABLE COMFILE
&Scoped-Define DISPLAYED-OBJECTS LC_AgtCode LC_AgentName CB_Months LI_Year ~
LC_Adjdetails2 LC_RecTypes LC_DetailsHdr LC_UnpBordHdr LC_AdjDetails1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-1 LC_BordStatus COMBRD.FC_TotCom COMBRD.FC_Tax ~
COMBRD.FC_Discount COMBRD.FC_StpTax COMBRD.FC_Advance COMBRD.FC_Adjustment ~
COMBRD.FC_Net 
&Scoped-define List-3 RECT-8 RECT-7 SUBFYL.Pay_Mode SUBFYL.Who_Pays ~
LC_Refer LI_SerialNo POLCOM.PIN LC_HolderName POLCOM.InsPIN LC_InsuredName ~
COMFILE.FC_Discount SUBFYL.Endors_No SUBFYL.Inception COMFILE.PolDuration ~
LC_CYDesc SUBFYL.Expiry SUBFYL.FC_Net SUBFYL.FC_Total LC_Paid LC_Paidby ~
LD_TotalDisc 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Adjustment 
     LABEL "&Adjustment":L 
     SIZE 17 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Advance 
     LABEL "Ad&vance/Com.":L 
     SIZE 17 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_CurrentMonth 
     LABEL "Current &Month":L 
     SIZE 17 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_UnpaidBord 
     LABEL "&Unpaid Bordereaux":L 
     SIZE 23.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "&Month" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 19 BY 1 TOOLTIP "Select Month"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Adjdetails2 AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 78 BY 3.1 TOOLTIP "Advance on Commission Comments"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AdjDetails1 AS CHARACTER FORMAT "X(80)":U 
     LABEL "Details" 
      VIEW-AS TEXT 
     SIZE 78 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(4)":U INITIAL "0" 
     LABEL "Agent" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_AgtLevel AS CHARACTER FORMAT " X(256)":U 
     LABEL "Level" 
      VIEW-AS TEXT 
     SIZE 20.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_BordStatus AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05
     BGCOLOR 14 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_CMCurCode AS CHARACTER FORMAT "X(2)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CMCurDesc AS CHARACTER FORMAT "X(8)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CYDesc1 AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_DetailsHdr AS CHARACTER FORMAT "X(256)":U INITIAL "Bordereau Details" 
      VIEW-AS TEXT 
     SIZE 25.8 BY .81
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_HolderName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Paid AS CHARACTER FORMAT " X(256)":U INITIAL "Paid" 
      VIEW-AS TEXT 
     SIZE 5.4 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Paidby AS CHARACTER FORMAT " X(256)":U INITIAL "By" 
      VIEW-AS TEXT 
     SIZE 4.2 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Refer AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy No" 
      VIEW-AS TEXT 
     SIZE 54 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_SrcAgt AS CHARACTER FORMAT " X(256)":U 
     LABEL "Source" 
      VIEW-AS TEXT 
     SIZE 9.6 BY .62 TOOLTIP "Source Agent"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_SrcName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UnpBordHdr AS CHARACTER FORMAT "X(256)":U INITIAL "Unpaid Bordereaux" 
      VIEW-AS TEXT 
     SIZE 27.4 BY .81
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_TotalDisc AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 21.8 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_SerialNo AS INTEGER FORMAT " >>>,>>>,>>9" INITIAL 0 
     LABEL "Serial#" 
      VIEW-AS TEXT 
     SIZE 14.8 BY .62
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 7.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_RecTypes AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Records", "0",
"Commissions", "1",
"Adjustments", "3",
"Stamps/Tax", "4",
"Discounts", "5",
"Advance/Com", "6"
     SIZE 16.8 BY 6.57 TOOLTIP "Record Type"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE DETAILS-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 91 BY 10.52.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.8 BY 10.52.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 4.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15 BY 4.

DEFINE VARIABLE LL_AllCur AS LOGICAL INITIAL yes 
     LABEL "All Currencies":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.6 BY .86 TOOLTIP "Activate to Show All Currencies"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_NotGenerated AS LOGICAL INITIAL yes 
     LABEL "Current Month":L 
     VIEW-AS TOGGLE-BOX
     SIZE 24.6 BY .81
     FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BORD-BRW FOR 
      COMBRD, 
      CURRENCY SCROLLING.

DEFINE QUERY COMFIL-BRW FOR 
      COMFILE, 
      CURRENCY SCROLLING.

DEFINE QUERY UNPBRD-BRW FOR 
      COMBRD, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BORD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BORD-BRW MAIN-WIN _STRUCTURED
  QUERY BORD-BRW NO-LOCK DISPLAY
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U COLUMN-FGCOLOR 4
      COMBRD.FC_Net COLUMN-LABEL "Net Amount due" FORMAT "->>>,>>>,>>>,>>9.99<":U
      COMBRD.BrdStatus COLUMN-LABEL "Stat" FORMAT "X(1)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 35.8 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE COMFIL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COMFIL-BRW MAIN-WIN _STRUCTURED
  QUERY COMFIL-BRW NO-LOCK DISPLAY
      (Entry(Integer(COMFILE.RecType) + 1, "Commission,Introd.Com,Override,Adjustment,Stamp/Tax,,Adv/Com.")) COLUMN-LABEL "Record type" FORMAT "X(15)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      COMFILE.ComSerNo COLUMN-LABEL "Reference#" FORMAT ">>>>>>>>9":U
      (COMFILE.PolYear + 1) COLUMN-LABEL "Yr" FORMAT ">>":U
      (IF (COMFILE.Agt_Code = COMFILE.SrcAgt) THEN ("") ELSE (COMFILE.SrcAgt)) COLUMN-LABEL "Source" FORMAT "X(4)":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U
      (IF (COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate) = 0 THEN ("") ELSE (String(COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate,">>9.99%"))) COLUMN-LABEL "T/Com%" FORMAT "X(7)":U
      (IF (COMFILE.AppliedRate = 0) THEN ("") ELSE (String(COMFILE.AppliedRate,">>9.99%"))) COLUMN-LABEL "Com. %" FORMAT "X(7)":U
      (COMFILE.FC_ComAmt + COMFILE.FC_Discount) COLUMN-LABEL "Due Amount" FORMAT "->>>>>>,>>>,>>9.99<":U
  ENABLE
      COMFILE.ComSerNo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 90.8 BY 8.71
         BGCOLOR 15 FGCOLOR 4 FONT 8.

DEFINE BROWSE UNPBRD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNPBRD-BRW MAIN-WIN _STRUCTURED
  QUERY UNPBRD-BRW NO-LOCK DISPLAY
      (Substr(String(COMBRD.BrdDate,"999999"),1,4) + "/" + Substr(String(COMBRD.BrdDate,"999999"),5,2)) COLUMN-LABEL "Month of" FORMAT "X(8)":U
            COLUMN-FGCOLOR 4
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U
      COMBRD.FC_Net COLUMN-LABEL "Net Amount due" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 41.4 BY 8.71
         FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Reports AT ROW 1.05 COL 117.2 HELP
          "Reports"
     B_Done AT ROW 1.05 COL 122.8 HELP
          "Done"
     Bn_CurrentMonth AT ROW 1.19 COL 76 HELP
          "Set to Current Month"
     Bn_UnpaidBord AT ROW 1.19 COL 93.6 HELP
          "Show Agent's Unpaid Bordereaux"
     LC_AgtCode AT ROW 1.24 COL 9 COLON-ALIGNED
     LC_AgentName AT ROW 1.24 COL 20.8 NO-LABEL
     CB_Months AT ROW 2.48 COL 9 COLON-ALIGNED HELP
          "Select Month of Bordereau"
     LI_Year AT ROW 2.48 COL 28 COLON-ALIGNED HELP
          "Enter Year of Bordereau" NO-LABEL AUTO-RETURN 
     Bn_Adjustment AT ROW 2.48 COL 93.6 HELP
          "Create Adjustment Record"
     Bn_Advance AT ROW 2.48 COL 111.4 HELP
          "Create Advance on Commission Record"
     LL_NotGenerated AT ROW 2.81 COL 68.4 HELP
          "Not Yet Generated Bordereau"
     BORD-BRW AT ROW 3.86 COL 1.6 HELP
          "Commissions Bordereaux"
     COMFIL-BRW AT ROW 3.86 COL 37.6 HELP
          "Commission Bordereau Details"
     UNPBRD-BRW AT ROW 3.86 COL 38.6 HELP
          "Agent's Unpaid Bordereaux"
     LL_AllCur AT ROW 12.95 COL 2.6
     LC_BordStatus AT ROW 12.95 COL 6.6
     LC_CMCurCode AT ROW 14.14 COL 13 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_CMCurDesc AT ROW 14.14 COL 20.4 COLON-ALIGNED NO-LABEL
     LC_Adjdetails2 AT ROW 14.43 COL 49.8 NO-LABEL NO-TAB-STOP 
     COMBRD.FC_TotCom AT ROW 15.24 COL 12.8 COLON-ALIGNED
          LABEL "Total Com"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_RecTypes AT ROW 15.43 COL 12 NO-LABEL
     COMBRD.FC_Tax AT ROW 16.33 COL 12.8 COLON-ALIGNED
          LABEL "Tac/Com"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     COMBRD.FC_Discount AT ROW 17.43 COL 12.8 COLON-ALIGNED
          LABEL "Discount"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     COMBRD.FC_StpTax AT ROW 18.52 COL 12.8 COLON-ALIGNED
          LABEL "Stp/Tax"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     COMBRD.FC_Advance AT ROW 19.62 COL 12.8 COLON-ALIGNED
          LABEL "Adv/Com"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.Pay_Mode AT ROW 19.81 COL 39.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Cash/Check", "C":U,
"in Account", "A":U,
"Bank Order", "B":U,
"Credit Card", "K":U
          SIZE 16.6 BY 3.19 TOOLTIP "Payment Mode"
          FGCOLOR 4 FONT 4
     SUBFYL.Who_Pays AT ROW 19.81 COL 58.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Client", "C":U,
"Agent", "A":U,
"3rd Party", "3":U
          SIZE 12.6 BY 2.57 TOOLTIP "Payer"
          FGCOLOR 1 FONT 4
     COMBRD.FC_Adjustment AT ROW 20.71 COL 12.8 COLON-ALIGNED
          LABEL "Adjust"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     COMBRD.FC_Net AT ROW 21.81 COL 12.8 COLON-ALIGNED
          LABEL "Net Due"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 129 BY 22.57
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_DetailsHdr AT ROW 2.81 COL 37.6 NO-LABEL
     LC_UnpBordHdr AT ROW 2.81 COL 38 NO-LABEL
     LC_Refer AT ROW 12.95 COL 47.8 COLON-ALIGNED
     LI_SerialNo AT ROW 12.95 COL 111 COLON-ALIGNED
     COMADV.AdvDate AT ROW 12.95 COL 111.8 COLON-ALIGNED
          LABEL "Dated"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 4 
     POLCOM.PIN AT ROW 13.71 COL 47.8 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_AdjDetails1 AT ROW 13.71 COL 47.8 COLON-ALIGNED
     LC_HolderName AT ROW 13.71 COL 61.8 COLON-ALIGNED NO-LABEL
     POLCOM.InsPIN AT ROW 14.48 COL 47.8 COLON-ALIGNED FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_InsuredName AT ROW 14.48 COL 61.8 COLON-ALIGNED NO-LABEL
     LC_AgtLevel AT ROW 15.24 COL 70.2 COLON-ALIGNED
     COMFILE.FC_Discount AT ROW 15.24 COL 104 COLON-ALIGNED
          LABEL "Disc/Share" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 21.8 BY .62
          BGCOLOR 7 FGCOLOR 15 
     LC_SrcAgt AT ROW 16 COL 47.8 COLON-ALIGNED
     LC_SrcName AT ROW 16 COL 61.8 COLON-ALIGNED NO-LABEL
     SUBFYL.Endors_No AT ROW 16.76 COL 47.8 COLON-ALIGNED
          LABEL "End/Rcpt" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.Inception AT ROW 16.76 COL 70.2 COLON-ALIGNED
          LABEL "From"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Inception"
          BGCOLOR 15 FGCOLOR 1 
     COMFILE.PolDuration AT ROW 16.76 COL 91.2 COLON-ALIGNED
          LABEL "#Yrs" FORMAT " >9"
           VIEW-AS TEXT 
          SIZE 5.6 BY .62 TOOLTIP "Period in years"
          BGCOLOR 15 FGCOLOR 1 
     LC_CYDesc AT ROW 16.76 COL 103.2 COLON-ALIGNED NO-LABEL
     SUBFYL.Expiry AT ROW 17.48 COL 70.2 COLON-ALIGNED
          LABEL "To"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Expiry"
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.FC_Net AT ROW 17.48 COL 103.2 COLON-ALIGNED
          LABEL "Net Premium" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 21.8 BY .62
          BGCOLOR 15 FGCOLOR 4 
     LC_CYDesc1 AT ROW 18.24 COL 103.2 COLON-ALIGNED NO-LABEL
     SUBFYL.FC_Total AT ROW 18.24 COL 103.2 COLON-ALIGNED
          LABEL "Total Premium" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 21.8 BY .62
          BGCOLOR 15 FGCOLOR 4 
     LC_Paid AT ROW 18.95 COL 36.8 COLON-ALIGNED NO-LABEL
     LC_Paidby AT ROW 18.95 COL 56.4 COLON-ALIGNED NO-LABEL
     LD_TotalDisc AT ROW 19.05 COL 103.2 COLON-ALIGNED
     RECT-1 AT ROW 12.71 COL 1.6
     DETAILS-RECT AT ROW 12.71 COL 37.6
     RECT-8 AT ROW 19.24 COL 57.2
     RECT-7 AT ROW 19.24 COL 37.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 129 BY 22.57
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Agent's Commission Bordereaux"
         COLUMN             = 24.4
         ROW                = 8.86
         HEIGHT             = 22.57
         WIDTH              = 129
         MAX-HEIGHT         = 32.86
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 32.86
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
   NOT-VISIBLE                                                          */
/* BROWSE-TAB BORD-BRW LL_NotGenerated MAIN-FRAME */
/* BROWSE-TAB COMFIL-BRW BORD-BRW MAIN-FRAME */
/* BROWSE-TAB UNPBRD-BRW COMFIL-BRW MAIN-FRAME */
/* SETTINGS FOR FILL-IN COMADV.AdvDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
/* SETTINGS FOR RECTANGLE DETAILS-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.Endors_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN SUBFYL.Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN COMBRD.FC_Adjustment IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN COMBRD.FC_Advance IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN COMFILE.FC_Discount IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN COMBRD.FC_Discount IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Net IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN COMBRD.FC_Net IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN COMBRD.FC_StpTax IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN COMBRD.FC_Tax IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Total IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN COMBRD.FC_TotCom IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN SUBFYL.Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-FORMAT                                    */
ASSIGN 
       LC_Adjdetails2:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgtLevel IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_BordStatus IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
/* SETTINGS FOR FILL-IN LC_CMCurCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_CMCurDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_CYDesc1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_DetailsHdr IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_HolderName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_Paid IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_Paidby IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_Refer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_SrcAgt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_SrcName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_UnpBordHdr IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LD_TotalDisc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LI_SerialNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR TOGGLE-BOX LL_AllCur IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_AllCur:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_NotGenerated IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR RADIO-SET SUBFYL.Pay_Mode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN COMFILE.PolDuration IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR BROWSE UNPBRD-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       UNPBRD-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR RADIO-SET SUBFYL.Who_Pays IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BORD-BRW
/* Query rebuild information for BROWSE BORD-BRW
     _TblList          = "ims.COMBRD,ims.CURRENCY OF ims.COMBRD"
     _Options          = "NO-LOCK"
     _Where[1]         = "COMBRD.Agt_Code = LC_AgtCode
 AND COMBRD.BrdDate = LI_YearMonth"
     _FldNameList[1]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.COMBRD.FC_Net
"COMBRD.FC_Net" "Net Amount due" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.COMBRD.BrdStatus
"COMBRD.BrdStatus" "Stat" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE BORD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COMFIL-BRW
/* Query rebuild information for BROWSE COMFIL-BRW
     _TblList          = "ims.COMFILE,ims.CURRENCY OF ims.COMFILE"
     _Options          = "NO-LOCK"
     _Where[1]         = "COMFILE.Agt_Code = LC_AgtCode
 AND COMFILE.ComValue = LI_YearMonth
 AND COMFILE.Cur_Code = COMBRD.Cur_Code"
     _FldNameList[1]   > "_<CALC>"
"(Entry(Integer(COMFILE.RecType) + 1, ""Commission,Introd.Com,Override,Adjustment,Stamp/Tax,,Adv/Com.""))" "Record type" "X(15)" ? ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.COMFILE.ComSerNo
"COMFILE.ComSerNo" "Reference#" ">>>>>>>>9" "integer" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(COMFILE.PolYear + 1)" "Yr" ">>" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF (COMFILE.Agt_Code = COMFILE.SrcAgt) THEN ("""") ELSE (COMFILE.SrcAgt))" "Source" "X(4)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"(IF (COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate) = 0 THEN ("""") ELSE (String(COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate,"">>9.99%"")))" "T/Com%" "X(7)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"(IF (COMFILE.AppliedRate = 0) THEN ("""") ELSE (String(COMFILE.AppliedRate,"">>9.99%"")))" "Com. %" "X(7)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"(COMFILE.FC_ComAmt + COMFILE.FC_Discount)" "Due Amount" "->>>>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE COMFIL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNPBRD-BRW
/* Query rebuild information for BROWSE UNPBRD-BRW
     _TblList          = "ims.COMBRD,ims.CURRENCY OF ims.COMBRD"
     _Options          = "NO-LOCK"
     _Where[1]         = "COMBRD.Agt_Code = LC_AgtCode
 AND COMBRD.BrdStatus = ""U"""
     _FldNameList[1]   > "_<CALC>"
"(Substr(String(COMBRD.BrdDate,""999999""),1,4) + ""/"" + Substr(String(COMBRD.BrdDate,""999999""),5,2))" "Month of" "X(8)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.COMBRD.FC_Net
"COMBRD.FC_Net" "Net Amount due" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE UNPBRD-BRW */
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


&Scoped-define SELF-NAME Bn_Adjustment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Adjustment MAIN-WIN
ON CHOOSE OF Bn_Adjustment IN FRAME MAIN-FRAME /* Adjustment */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LL_Work = no.
   RUN insur\ComAdjst.w(BUFFER AGENTS, OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      ASSIGN LL_AllCur = yes.
      DISPLAY LL_AllCur
         WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LL_AllCur.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Advance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Advance MAIN-WIN
ON CHOOSE OF Bn_Advance IN FRAME MAIN-FRAME /* Advance/Com. */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LL_Work = no.
   RUN insur\ComAdvnc.w(BUFFER AGENTS, OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      ASSIGN LL_AllCur = yes.
      DISPLAY LL_AllCur
         WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LL_AllCur.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CurrentMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CurrentMonth MAIN-WIN
ON CHOOSE OF Bn_CurrentMonth IN FRAME MAIN-FRAME /* Current Month */
DO:
   ASSIGN LI_Month   = MONTH(TODAY)
          LI_Year    = YEAR(TODAY)
          CB_Months  = ENTRY(LI_Month, LC_Months).
   DISPLAY CB_Months
           LI_Year
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO CB_Months.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_UnpaidBord
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UnpaidBord MAIN-WIN
ON CHOOSE OF Bn_UnpaidBord IN FRAME MAIN-FRAME /* Unpaid Bordereaux */
DO:
   DO WITH FRAME MAIN-FRAME:
      ASSIGN Bn_Adjustment:SENSITIVE = no
             Bn_Advance:SENSITIVE    = no.
      HIDE LC_DetailsHdr COMFIL-BRW DETAILS-RECT
           LL_NotGenerated
           {&ADV-RECORD}
           {&CUR-MONTH}
           {&LIST-3}.
      OPEN QUERY UNPBRD-BRW
             FOR EACH COMBRD WHERE COMBRD.Agt_Code  = LC_AgtCode
                               AND COMBRD.BrdStatus = "U" NO-LOCK,
                 EACH CURRENCY OF COMBRD NO-LOCK.
      DISPLAY {&UNPAID-BORD}.
      ENABLE  UNPBRD-BRW.
      ASSIGN Bn_UnpaidBord:SENSITIVE = no.
      GET FIRST UNPBRD-BRW NO-LOCK.
      IF AVAILABLE COMBRD THEN DO:
         REPOSITION UNPBRD-BRW TO RECID RECID(COMBRD) NO-ERROR.
         APPLY "ENTRY" TO UNPBRD-BRW.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BORD-BRW
&Scoped-define SELF-NAME BORD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BORD-BRW MAIN-WIN
ON ENTRY OF BORD-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN CB_Months:INNER-LINES     = 12
         Bn_CurrentMonth:SENSITIVE = (MONTH(TODAY) <> LI_Month OR
                                      YEAR(TODAY)  <> LI_Year)
         Bn_UnpaidBord:SENSITIVE   = yes
         Bn_Adjustment:SENSITIVE   = NOT Bn_CurrentMonth:SENSITIVE
         Bn_Advance:SENSITIVE      = NOT Bn_CurrentMonth:SENSITIVE.
  RUN HideDetails.
  /*APPLY "VALUE-CHANGED" TO BORD-BRW.*/
  {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BORD-BRW MAIN-WIN
ON VALUE-CHANGED OF BORD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE COMBRD THEN DO WITH FRAME MAIN-FRAME:
      HIDE LL_NotGenerated.
      ASSIGN MAIN-REC = RECID({&MAIN-TABLE})
             LC_Focus = "M"
             LC_BordCur    = COMBRD.Cur_Code
             LC_BordStatus = ENTRY(INDEX("UPCG", COMBRD.BrdStatus),
                                   "Unpaid,Paid,Cancelled,Not Generated").
      DISPLAY {&LIST-1}.
      OPEN QUERY COMFIL-BRW 
           FOR EACH COMFILE 
                    WHERE COMFILE.Agt_Code = LC_AgtCode
                      AND COMFILE.ComValue = LI_YearMonth 
                      AND COMFILE.Cur_Code = LC_BordCur NO-LOCK,
               EACH CURRENCY OF COMFILE NO-LOCK.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN MAIN-REC = ?.
      IF (MONTH(TODAY) = LI_Month AND
          YEAR(TODAY)  = LI_Year) THEN DO:
         DISPLAY LL_NotGenerated
                 LL_AllCur.
         ENABLE  LL_NotGenerated
                 LL_AllCur.
         IF LL_AllCur THEN DO:
            HIDE LC_CMCurCode LC_CMCurDesc LC_RecTypes.
            ASSIGN LC_FromCur  = "01"
                   LC_ToCur    = "99"
                   LC_FromType = "0"
                   LC_ToType   = "9".
         END.
         ELSE DO:
            DISPLAY LC_CMCurCode LC_CMCurDesc LC_RecTypes.
            
         END.
      END.
      ELSE
         HIDE LL_NotGenerated.
      HIDE {&LIST-1}.
      RUN CurMonthQuery.
   END.

   DISPLAY LC_DetailsHdr 
           COMFIL-BRW
      WITH FRAME MAIN-FRAME.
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
   IF LC_Focus = "C" THEN
      RUN PrintDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-WIN
ON ENTRY OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO:
   RUN HideDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-WIN
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO:
   ASSIGN CB_Months
          LI_Month     = CB_Months:LOOKUP(CB_Months:SCREEN-VALUE)
          LI_YearMonth = (LI_Year * 100) + LI_Month.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COMFIL-BRW
&Scoped-define SELF-NAME COMFIL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMFIL-BRW MAIN-WIN
ON ENTRY OF COMFIL-BRW IN FRAME MAIN-FRAME
DO:
   HIDE {&LIST-1}.
   ASSIGN Bn_UnpaidBord:SENSITIVE = yes
          LC_Focus = "C".
   /*APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMFIL-BRW MAIN-WIN
ON VALUE-CHANGED OF COMFIL-BRW IN FRAME MAIN-FRAME
DO: 
   ASSIGN LC_AdjDetails1 = "" 
          LC_AdjDetails2 = "" .
   IF AVAILABLE COMFILE THEN DO WITH FRAME MAIN-FRAME:
/*MESSAGE COMFILE.ComRate SKIP COMFILE.IntRate SKIP COMFILE.OvrRate.*/
      CASE COMFILE.RecType:
           WHEN "3" OR WHEN "6" THEN DO:   /* Adjustment or Advance */
                HIDE {&LIST-3} DETAILS-RECT {&ADV-RECORD} LC_SrcAgt LC_SrcName LC_AgtLevel.
                ASSIGN LC_Work1 = (IF COMFILE.RecType = "3" THEN "ADJ/" ELSE "ADV/").
                FIND COMADV WHERE COMADV.AdvSerNo  = COMFILE.ComSerNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE COMADV THEN DO:
                   MESSAGE "Could not find Ref: " + LC_Work1 +
                              Trim(String(COMFILE.ComSerNo,">>>>>>>>9")) SKIP(1)
                           "Please, Inform System Administrator" SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                   HIDE DETAILS-RECT {&LIST-3} {&ADV-RECORD}.
                   RETURN.
                END.
                IF COMFILE.Rectype = "3" THEN DO:
                   ASSIGN LC_AdjDetails1 = COMADV.Adjdetails . 
                   IF NUM-ENTRIES (COMADV.Adjdetails,"|") >= 3 THEN 
                      LC_AdjDetails1 = ENTRY (1,COMADV.Adjdetails,"|") + ENTRY (2,COMADV.Adjdetails,"|") 
                                      + IF ENTRY (3,COMADV.Adjdetails,"|") = "L" THEN "- LIFE" ELSE "- Non LIFE"  .
                END.
                ELSE DO:
                   LC_AdjDetails1 = ENTRY (1,COMADV.Adjdetails,"|") .
                   IF NUM-ENTRIES (COMADV.Adjdetails,"|") = 2 THEN
                      LC_AdjDetails2 = ENTRY (2,COMADV.Adjdetails,"|") .
                   IF NUM-ENTRIES (COMADV.Adjdetails,"|") >= 3 THEN
                      LC_AdjDetails2 = (IF ENTRY (2,COMADV.Adjdetails,"|") <> "" THEN ENTRY (2,COMADV.Adjdetails,"|") + Chr(10) ELSE "")
                                      + IF ENTRY (3,COMADV.Adjdetails,"|") = "L" THEN "- LIFE" ELSE "- Non LIFE" .
                END.

                RUN lib\GetCYDes.p (COMADV.Cur_Code, no, OUTPUT LC_Work).
                ASSIGN LC_CYDesc1   = ENTRY(2, LC_Work)
                       LC_Refer:LABEL = "Refer"
                       LC_Refer     = LC_Work1 +
                                      Trim(String(COMADV.AdvSerNo,">>>>>>>>9"))
                       LD_TotalDisc = COMADV.FC_Advance
                       LD_TotalDisc:LABEL = (IF COMFILE.RecType = "3" 
                                                THEN "Adjustment" 
                                                ELSE "Advance/Com").
                DISPLAY  DETAILS-RECT
                        {&ADV-RECORD}.
                IF COMFILE.RECTYPE = "3" THEN
                   HIDE LC_AdjDetails2 .
                
           END.
           OTHERWISE DO:                   /* Policy Records */
                HIDE {&ADV-RECORD}.
                FIND SUBFYL WHERE SUBFYL.Sub_SerNo = COMFILE.ComSerNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE SUBFYL THEN DO:
                   MESSAGE "Could not find Ref: SUB/" + Trim(String(COMFILE.ComSerNo,">>>>>>>>9")) SKIP(1)
                           "Please, Inform System Admin."
                      VIEW-AS ALERT-BOX ERROR.
                   HIDE DETAILS-RECT {&LIST-3} {&ADV-RECORD}.
                   RETURN.
                END.
                FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE POLCOM THEN DO:
                   MESSAGE "Could not find Policy Serial# " + Trim(String(SUBFYL.Pol_SerNo,">>>>>>>>9")) SKIP(1)
                           "Please, Inform System Admin."
                      VIEW-AS ALERT-BOX ERROR.
                   HIDE DETAILS-RECT {&LIST-3} {&ADV-RECORD}.
                   RETURN.
                END.
                RUN lib\GetPName.p (POLCOM.PIN,      no, OUTPUT LC_HolderName).
                RUN lib\GetPName.p (POLCOM.InsPIN,   no, OUTPUT LC_InsuredName).
                RUN lib\GetProd.p  (POLCOM.Product,  no, OUTPUT LC_Work1).
                RUN lib\GetCYDes.p (SUBFYL.Cur_Code, no, OUTPUT LC_Work).
                ASSIGN LC_CYDesc    = ENTRY(2, LC_Work)
                       LC_Refer:LABEL = "Policy No"
                       LC_Refer     = SUBFYL.Product + "/" +
                                      Trim(String(SUBFYL.Policy_No,">>>>>>>9")) +
                                      " (" + LC_Work1 + ")"
                       LI_SerialNo  = POLCOM.Pol_SerNo
                       LD_TotalDisc = SUBFYL.Discount + SUBFYL.AddDiscount
                       LD_TotalDisc:LABEL = "Discount".
                DISPLAY DETAILS-RECT
                        {&LIST-3}.
                IF COMFILE.Agt_Code = COMFILE.SrcAgt THEN DO:
                   HIDE LC_SrcAgt LC_SrcName.
                   ASSIGN LC_SrcAgt  = ""
                          LC_SrcName = "".
                END.
                ELSE DO:
                   ASSIGN LC_SrcAgt  = COMFILE.SrcAgt.
                   RUN lib\GetAName.p (LC_SrcAgt, no, OUTPUT LC_SrcName).
                          LC_SrcName = "".
                   DISPLAY LC_SrcAgt LC_SrcName.
                END.
                IF POLCOM.Agt_Type <> "M" THEN DO:
                   HIDE LC_AgtLevel.
                   ASSIGN LC_AgtLevel = "".
                END.
                ELSE DO:
                   ASSIGN LC_AgtLevel = ENTRY(INTEGER(POLCOM.Level),
                                              "Unit-Head,Consultant,Saleman,Trainee").
                   DISPLAY LC_Agtlevel.
                END.
            END.
      END CASE.

   END.
   ELSE DO:
      HIDE DETAILS-RECT UNPBRD-BRW
           {&ADV-RECORD}
           {&LIST-3}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_CMCurCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CMCurCode MAIN-WIN
ON LEAVE OF LC_CMCurCode IN FRAME MAIN-FRAME /* C/Y */
DO:
   ASSIGN LC_CMCurCode.
   RUN lib\GetCYDes.p (LC_CMCurCode, no, OUTPUT LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "Invalid C/Y Code"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_CMCurDesc = ENTRY(2,LC_Work)
          LC_CMCurDesc:SCREEN-VALUE = LC_CMCurDesc
          LC_FromCur   = LC_CMCurCode
          LC_ToCur     = LC_CMCurCode
          LC_RecTypes:SENSITIVE = yes.
   RUN CurMonthQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CMCurCode MAIN-WIN
ON RETURN OF LC_CMCurCode IN FRAME MAIN-FRAME /* C/Y */
DO:
   APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_RecTypes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_RecTypes MAIN-WIN
ON VALUE-CHANGED OF LC_RecTypes IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_RecTypes.
   IF LC_RecTypes = "0" THEN
      ASSIGN LC_FromType = "0"
             LC_ToType   = "9".
   ELSE
      IF LC_RecTypes = "1" THEN
         ASSIGN LC_FromType = "0"
                LC_ToType   = "2".
      ELSE
         ASSIGN LC_FromType = LC_RecTypes
                LC_ToType   = LC_RecTypes.
   RUN CurMonthQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year MAIN-WIN
ON ENTRY OF LI_Year IN FRAME MAIN-FRAME
DO:
   RUN HideDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year MAIN-WIN
ON LEAVE OF LI_Year IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_Year = 0 OR LI_Year > YEAR(TODAY) THEN DO:
      MESSAGE "Invalid Year!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LI_Year < 100 THEN DO:
      ASSIGN LI_Year = LI_Year + 1900
             LI_Year:SCREEN-VALUE = STRING(LI_Year,"9999").
   END.
   ASSIGN LI_YearMonth = (LI_Year * 100) + LI_Month.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AllCur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllCur MAIN-WIN
ON VALUE-CHANGED OF LL_AllCur IN FRAME MAIN-FRAME /* All Currencies */
DO:
   ASSIGN LL_AllCur.
   IF LL_AllCur THEN DO:
      ASSIGN LC_CMCurCode:VISIBLE = no
             LC_CMCurDesc:VISIBLE = no
             LC_RecTypes:VISIBLE  = no
             LC_FromCur           = "01"
             LC_ToCur             = "99"
             LC_FromType          = "0"
             LC_ToType            = "9".
      RUN CurMonthQuery.
   END.
   ELSE DO:
      ASSIGN LC_CMCurCode:VISIBLE   = yes
             LC_CMCurCode:SENSITIVE = yes
             LC_CMCurDesc:VISIBLE   = yes
             LC_RecTypes:VISIBLE    = yes.
      IF LC_CMCurCode <> "" THEN DO:
         ASSIGN LC_FromCur = LC_CMCurCode
             LC_ToCur      = LC_CMCurCode.
             LC_RecTypes:SENSITIVE  = yes.
         IF LC_RecTypes = "0" THEN
            ASSIGN LC_FromType = "0"
                   LC_ToType   = "9".
         ELSE
            IF LC_RecTypes = "1" THEN
               ASSIGN LC_FromType = "0"
                      LC_ToType   = "2".
            ELSE
               ASSIGN LC_FromType = LC_RecTypes
                      LC_ToType   = LC_RecTypes.
         RUN CurMonthQuery.
      END.
      ELSE DO:
         ASSIGN LC_RecTypes:SENSITIVE = no.
         APPLY "ENTRY" TO LC_CMCurCode.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_NotGenerated
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_NotGenerated MAIN-WIN
ON VALUE-CHANGED OF LL_NotGenerated IN FRAME MAIN-FRAME /* Current Month */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNPBRD-BRW
&Scoped-define SELF-NAME UNPBRD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPBRD-BRW MAIN-WIN
ON ENTRY OF UNPBRD-BRW IN FRAME MAIN-FRAME
DO:
   RUN HideOtherDetails.
   LC_Focus = "S".
   /*APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPBRD-BRW MAIN-WIN
ON VALUE-CHANGED OF UNPBRD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE COMBRD THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_BordStatus = ENTRY(INDEX("UPCG", COMBRD.BrdStatus),
                                   "Unpaid,Paid,Cancelled,Not Generated").
      DISPLAY {&LIST-1}.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      HIDE {&LIST-1}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BORD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* HOUSEKEEPING Code */
FIND AGENTS WHERE AGENTS.Agt_Code = PC_AgtCode NO-LOCK NO-ERROR.
IF NOT AVAILABLE AGENTS THEN RETURN "ERROR".
FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".

ASSIGN MAIN-WIN:TITLE = "Agent's Commission Bordereaux"
       COMFILE.ComSerNo:READ-ONLY IN BROWSE COMFIL-BRW = yes
       LC_AgtCode     = PC_AgtCode
       LC_AgentName   = {incl\FullName.i}
       LC_Months      = {incl\Months.i}
       CB_Months:LIST-ITEMS = LC_Months
       LI_Month       = MONTH(TODAY)
       LI_Year        = YEAR(TODAY)
       LI_YearMonth   = (LI_Year * 100) + LI_Month
       CB_Months      = ENTRY(LI_Month, LC_Months)
       LC_FromCur     = "01"
       LC_ToCur       = "99"
       LC_FromType    = "0"
       LC_ToType      = "9".
       
{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CurMonthQuery MAIN-WIN 
PROCEDURE CurMonthQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   HIDE DETAILS-RECT 
        {&UNPAID-BORD} 
        {&ADV-RECORD}
        LC_SrcAgt LC_SrcName LC_Agtlevel
        {&LIST-3}.
   IF LL_AllCur THEN DO:
      OPEN QUERY COMFIL-BRW 
           FOR EACH COMFILE 
                    WHERE COMFILE.Agt_Code = LC_AgtCode
                      AND COMFILE.ComValue = LI_YearMonth NO-LOCK,
               EACH CURRENCY OF COMFILE NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY COMFIL-BRW 
             FOR EACH COMFILE 
                      WHERE COMFILE.Agt_Code =  LC_AgtCode
                        AND COMFILE.ComValue =  LI_YearMonth 
                        AND COMFILE.Cur_Code >= LC_FromCur 
                        AND COMFILE.Cur_Code <= LC_FromCur 
                        AND COMFILE.RecType  >= LC_FromType
                        AND COMFILE.RecType  <= LC_ToType NO-LOCK,
                 EACH CURRENCY OF COMFILE NO-LOCK.
   END.
   GET FIRST COMFIL-BRW NO-LOCK.
   IF AVAILABLE COMFILE THEN DO:
      REPOSITION COMFIL-BRW TO RECID RECID(COMFILE) NO-ERROR.
   END.
   APPLY "ENTRY" TO COMFIL-BRW.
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
  DISPLAY LC_AgtCode LC_AgentName CB_Months LI_Year LC_Adjdetails2 LC_RecTypes 
          LC_DetailsHdr LC_UnpBordHdr LC_AdjDetails1 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE COMFILE THEN 
    DISPLAY COMFILE.FC_Discount COMFILE.PolDuration 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Reports B_Done Bn_CurrentMonth Bn_UnpaidBord CB_Months LI_Year 
         Bn_Adjustment Bn_Advance BORD-BRW COMFIL-BRW LC_Adjdetails2 
         LC_RecTypes LC_AdjDetails1 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE HideDetails MAIN-WIN 
PROCEDURE HideDetails :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   HIDE DETAILS-RECT 
        {&UNPAID-BORD} 
        {&ADV-RECORD}
        {&CUR-MONTH}
        LC_SrcAgt LC_SrcName LC_Agtlevel
        {&LIST-3}.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE HideOtherDetails MAIN-WIN 
PROCEDURE HideOtherDetails :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   HIDE DETAILS-RECT 
        {&ADV-RECORD}
        {&CUR-MONTH}
        LC_SrcAgt LC_SrcName LC_Agtlevel
        {&LIST-3}.
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY BORD-BRW
        FOR EACH COMBRD
                 {&WHERE-CLAUSE}.
   IF AVAILABLE COMBRD THEN DO:
      GET FIRST BORD-BRW.
      REPOSITION BORD-BRW TO RECID RECID(COMBRD) NO-ERROR.
   END.
   APPLY "ENTRY" TO BORD-BRW.
END.
RETURN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDetails MAIN-WIN 
PROCEDURE PrintDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-REC = RECID(COMFILE)
          COMFIL-BRW:PRIVATE-DATA = "Commission Records of Agent: " +
                                    LC_AgtCode + " - " + LC_AgentName + 
                                    " For the Month of: " + 
                                    CB_Months:SCREEN-VALUE + " - " + LI_Year:SCREEN-VALUE.
   RUN util\BrwSend.w (COMFIL-BRW:Handle).
   REPOSITION COMFIL-BRW TO RECID MAIN-REC NO-ERROR.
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
   RUN OpenQuery.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

