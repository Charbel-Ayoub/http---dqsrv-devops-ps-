&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolPaym.w
 Description: Payment Frequency and Mode of POLCOM
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

&SCOPED-DEFINE  CUR-ACCOUNTS     "_GL-ACCOUNTS"
&SCOPED-DEFINE  RI-CUR-ACC-LOC   "RI-LOCAL" + (IF INDEX("LH",PRODUCT.Category) = 0 THEN "-N" ELSE "")
&SCOPED-DEFINE  RI-CUR-ACC-INTL  "RI-INTL"  + (IF INDEX("LH",PRODUCT.Category) = 0 THEN "-N" ELSE "")

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLPAYM
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE RETURN-LIST      POLCOM.Pay_Frq, POLCOM.Pay_Mode, POLCOM.Disc_Type, POLCOM.Who_Pays
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR LL_CanEdit    AS LOG  NO-UNDO.
 DEF SHARED VAR LL_1UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_2UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_3UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LI_UWLevel    AS INT  NO-UNDO.
 DEF SHARED VAR lMainFleet AS LOG NO-UNDO.
 DEF SHARED VAR lFleetMbr AS LOG NO-UNDO.
 DEF SHARED VAR cFleetMain AS CHAR NO-UNDO.
 DEF SHARED VAR cFleetStr AS CHAR NO-UNDO.
 DEF SHARED VAR iFleetStrNo AS INT NO-UNDO.

 DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
 DEF INPUT PARAMETER P_Action   AS CHAR NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR LL_CanEdit    AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_1UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_2UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 0   NO-UNDO.
 DEF VAR lMainFleet AS LOG NO-UNDO.
 DEF VAR lFleetMbr AS LOG NO-UNDO.
 DEF VAR cFleetMain AS CHAR NO-UNDO.
 DEF VAR cFleetStr AS CHAR NO-UNDO.
 DEF VAR iFleetStrNo AS INT NO-UNDO.
 
 DEF VAR ENTITY-RECID AS RECID NO-UNDO.
 DEF VAR P_Action     AS CHAR  INIT "Edit" NO-UNDO.
 FIND POLCOM WHERE POLCOM.Pol_SerNo = 120814 NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
 FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
 FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
&ENDIF

DEF VAR LC_FrqList    AS CHAR NO-UNDO.
DEF VAR LC_AccPINName AS CHAR NO-UNDO.
DEF VAR LC_Frq        AS CHAR NO-UNDO.
DEF VAR LL_Proposal   AS LOG  NO-UNDO.
DEF VAR LI_CurDec     AS INT  NO-UNDO.

DEF VAR LL_WaiveDisc AS LOG NO-UNDO.
DEF VAR LL_LNLCFLow  AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.OldSystem POLCOM.DiscPayer 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LL_Amendment B_Done LL_Renewal 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.OldSystem POLCOM.Pay_Frq POLCOM.Disc_Type POLCOM.Disc_Pct ~
POLCOM.StpExempt POLCOM.DiscPayer POLCOM.DiscAmt POLCOM.Computation ~
POLCOM.Agt_Code POLCOM.Pay_Mode POLCOM.Who_Pays POLCOM.Acc_PIN ~
POLCOM.Acc_PIN_Seq POLCOM.CC_Seq POLCOM.Policy_No POLCOM.Policy_Seq ~
POLCOM.Product POLCOM.Proposal POLCOM.Endors_No POLCOM.EndInception ~
POLCOM.Inception POLCOM.Expiry POLCOM.Net_Premium POLCOM.Next_Premium ~
POLCOM.Policy_Cost POLCOM.ChargesPct POLCOM.Charges POLCOM.Nbr_Copies ~
POLCOM.Fixed_Stamps POLCOM.Stamps POLCOM.Tax POLCOM.Com1_Rate ~
POLCOM.Total_Premium 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LL_Amendment LL_Renewal LC_AgtCode ~
LI_AgtPIN LC_AccDesc LC_CardNo LI_PIN LC_PINName LC_Product LI_Insured ~
LC_InsuredName LC_CurCode LC_CurShort LD_ComAmt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.Rec_Type POLCOM.Src_of_Bus LL_Amendment ~
LL_Renewal POLCOM.Disc_Pct POLCOM.StpExempt POLCOM.DiscAmt ~
POLCOM.Computation POLCOM.Agt_Code LI_AgtPIN LI_PIN LC_PINName ~
POLCOM.Policy_No POLCOM.Product LC_Product POLCOM.Proposal LI_Insured ~
LC_InsuredName LC_CurCode POLCOM.Inception LC_CurShort POLCOM.Expiry ~
POLCOM.Net_Premium POLCOM.Next_Premium POLCOM.Policy_Cost POLCOM.ChargesPct ~
POLCOM.Charges POLCOM.Nbr_Copies POLCOM.Fixed_Stamps POLCOM.Stamps ~
POLCOM.Tax POLCOM.Com1_Rate POLCOM.Total_Premium LD_ComAmt 
&Scoped-define List-2 POLCOM.Pay_Frq POLCOM.Disc_Type POLCOM.DiscPayer ~
POLCOM.Pay_Mode 
&Scoped-define List-3 POLCOM.Disc_Pct POLCOM.DiscAmt POLCOM.Who_Pays ~
POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.33
     BGCOLOR 8 .

DEFINE VARIABLE LC_AccDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Payer Name" 
     VIEW-AS FILL-IN 
     SIZE 65.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 65.2 BY 1.05 TOOLTIP "Agent Name"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CardNo AS CHARACTER FORMAT "X(40)" 
     LABEL "Card No" 
     VIEW-AS FILL-IN 
     SIZE 32 BY 1.05 TOOLTIP "Credit Card no."
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 47 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurShort AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .81 TOOLTIP "Policy Currency"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 66.2 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 70.6 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 70.6 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_ComAmt AS DECIMAL FORMAT " >>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Amount" 
      VIEW-AS TEXT 
     SIZE 18 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_AgtPIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Agent PIN" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Insured PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-107
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36 BY 2.14.

DEFINE RECTANGLE RECT-108
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36 BY 2.19.

DEFINE RECTANGLE RECT-59
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 123 BY 5.05.

DEFINE RECTANGLE RECT-65
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 94 BY 4.24.

DEFINE RECTANGLE RECT-66
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 58.4 BY 5.57.

DEFINE RECTANGLE RECT-69
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.8 BY 1.71.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.4 BY 4.1.

DEFINE RECTANGLE RECT-71
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18 BY 4.1.

DEFINE RECTANGLE RECT-72
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.8 BY 3.14.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.8 BY 2.86.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.8 BY 1.81.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 51.8 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Rec_Type AT ROW 3.38 COL 60.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.6 BY 2.76 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     POLCOM.Src_of_Bus AT ROW 3.91 COL 76.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.6 BY 1.57 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     LL_FleetPolicy AT ROW 3.95 COL 7
     LL_Amendment AT ROW 4.81 COL 93.8 HELP
          "Amendment?"
     B_Done AT ROW 4.81 COL 117.6 HELP
          "Done"
     POLCOM.OldSystem AT ROW 5.43 COL 76.8
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .71
          FGCOLOR 3 FONT 4
     LL_Renewal AT ROW 5.52 COL 93.8
     POLCOM.Pay_Frq AT ROW 6.71 COL 2.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "Y":U,
"Half-yearly", "H":U,
"Quarterly", "Q":U,
"Monthly", "M":U,
"Single Premium", "S":U
          SIZE 18.4 BY 4.62 TOOLTIP "Premium Frequency"
          FGCOLOR 1 FONT 4
     POLCOM.Disc_Type AT ROW 12.14 COL 2.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "0":U,
"Discounted", "1":U,
"1st year on Payment", "2":U,
"Renewable on Payment", "3":U
          SIZE 27.2 BY 3.38 TOOLTIP "Discount Mode"
          FGCOLOR 1 FONT 4
     POLCOM.Disc_Pct AT ROW 13.67 COL 42.8 COLON-ALIGNED
          LABEL "Disc% /Net"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.StpExempt AT ROW 14.05 COL 104.4
          VIEW-AS TOGGLE-BOX
          SIZE 18.8 BY .71
          FGCOLOR 3 FONT 4
     POLCOM.DiscPayer AT ROW 14.19 COL 61.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Agent", "",
"Company", "C":U
          SIZE 17 BY 1.52
          FGCOLOR 1 FONT 4
     POLCOM.DiscAmt AT ROW 14.76 COL 42.8 COLON-ALIGNED HELP
          "Discount Amount on Annual Net Premium"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.4 BY 1 TOOLTIP "on Annual Net Premium"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Computation AT ROW 14.86 COL 104.4
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .71
          FGCOLOR 3 FONT 4
     POLCOM.Agt_Code AT ROW 16.05 COL 47.6 COLON-ALIGNED
          LABEL "Agent"
          VIEW-AS FILL-IN 
          SIZE 8.2 BY 1.05 TOOLTIP "Agent Code"
          BGCOLOR 1 FGCOLOR 14 
     LC_AgtCode AT ROW 16.05 COL 58.2 NO-LABEL
     POLCOM.Pay_Mode AT ROW 16.91 COL 4.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Cash/Check", "C":U,
"in Account", "A":U,
"Bank Order", "B":U,
"Credit Card", "K":U
          SIZE 15.8 BY 3.52 TOOLTIP "Mode of Payment"
          FGCOLOR 1 FONT 4
     POLCOM.Who_Pays AT ROW 16.91 COL 24.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Client", "C":U,
"Agent", "A":U,
"3rd Party", "3":U
          SIZE 12.8 BY 3.48 TOOLTIP "Who's Paying?"
          FGCOLOR 1 FONT 4
     POLCOM.Acc_PIN AT ROW 17.19 COL 42.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "PIN"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 20.1
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Acc_PIN_Seq AT ROW 17.19 COL 56.2 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI_AgtPIN AT ROW 17.19 COL 108.4 COLON-ALIGNED
     LC_AccDesc AT ROW 18.38 COL 44
     POLCOM.CC_Seq AT ROW 19.62 COL 50.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "PIN Card#"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_CardNo AT ROW 19.62 COL 68 COLON-ALIGNED
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 20.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 100.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Policy" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 114.2 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.8 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.81 COL 9.8 COLON-ALIGNED FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.81 COL 20.8 NO-LABEL
     POLCOM.Proposal AT ROW 1.81 COL 107 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.48 COL 9.8 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 25.2 NO-LABEL
     LC_CurCode AT ROW 3.19 COL 9.8 COLON-ALIGNED
     POLCOM.Endors_No AT ROW 3.19 COL 107 COLON-ALIGNED
          LABEL "No" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 3.86 COL 107 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Endorsement Inception date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Inception AT ROW 6.43 COL 42.8 COLON-ALIGNED
          LABEL "Policy Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception date"
          BGCOLOR 1 FGCOLOR 14 
     LC_CurShort AT ROW 6.43 COL 102.4 COLON-ALIGNED NO-LABEL
     POLCOM.Expiry AT ROW 7.1 COL 42.8 COLON-ALIGNED
          LABEL "Policy Expiry"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry date"
          BGCOLOR 1 FGCOLOR 14 
     POLCOM.Net_Premium AT ROW 7.33 COL 102.4 COLON-ALIGNED
          LABEL "Annual Net" FORMAT " >,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19.4 BY .81
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Next_Premium AT ROW 7.81 COL 42.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Date of Next Renewal"
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Policy_Cost AT ROW 8.24 COL 102.4 COLON-ALIGNED
          LABEL "Policy Cost" FORMAT " >>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19.4 BY .81
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.ChargesPct AT ROW 9.1 COL 80.4 COLON-ALIGNED
          LABEL "Charges" FORMAT " >>9.99%"
           VIEW-AS TEXT 
          SIZE 10.6 BY .81 TOOLTIP "Chages %"
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 20.1
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Charges AT ROW 9.1 COL 102.4 COLON-ALIGNED FORMAT " >,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19.4 BY .81
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Nbr_Copies AT ROW 9.95 COL 80.4 COLON-ALIGNED FORMAT " >9"
           VIEW-AS TEXT 
          SIZE 5.6 BY .81
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Fixed_Stamps AT ROW 9.95 COL 102.4 COLON-ALIGNED
          LABEL "Fixed Stamps" FORMAT " >>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19.4 BY .81
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Stamps AT ROW 10.81 COL 102.4 COLON-ALIGNED FORMAT " >,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19.4 BY .81 TOOLTIP "Proportional Stamps"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Tax AT ROW 11.67 COL 102.4 COLON-ALIGNED FORMAT " >,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19.4 BY .81
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Com1_Rate AT ROW 12.05 COL 74.4 COLON-ALIGNED
          LABEL "Commission" FORMAT " >9.99 %"
           VIEW-AS TEXT 
          SIZE 18 BY .62 TOOLTIP "Agent's Commission %"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Total_Premium AT ROW 12.62 COL 102.4 COLON-ALIGNED FORMAT " >,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19.4 BY .81
          BGCOLOR 15 FGCOLOR 1 
     LD_ComAmt AT ROW 12.71 COL 74.4 COLON-ALIGNED
     RECT-69 AT ROW 4.62 COL 92
     RECT-73 AT ROW 3.48 COL 75.6
     RECT-59 AT ROW 15.86 COL 1.2
     RECT-71 AT ROW 16.57 COL 3.2
     RECT-66 AT ROW 6.24 COL 1.2
     RECT-72 AT ROW 3.19 COL 59.2
     RECT-74 AT ROW 2.91 COL 92
     RECT-108 AT ROW 13.76 COL 59.2
     RECT-107 AT ROW 11.71 COL 59.2
     RECT-65 AT ROW 11.71 COL 1.2
     RECT-70 AT ROW 16.57 COL 23.2
     " Source" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 3.19 COL 76.8
          FONT 4
     " Payment" VIEW-AS TEXT
          SIZE 10 BY .71 AT ROW 15.52 COL 2.8
          FONT 4
     " Who" VIEW-AS TEXT
          SIZE 6.2 BY .67 AT ROW 16.29 COL 24.6
          FONT 4
     " Endorsement" VIEW-AS TEXT
          SIZE 13.8 BY .62 AT ROW 2.62 COL 93.2
          FONT 4
     " Frequency" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 5.95 COL 2.4
          FONT 4
     " How" VIEW-AS TEXT
          SIZE 6.2 BY .67 AT ROW 16.29 COL 4.4
          FONT 4
     " Agent's" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 11.38 COL 60.4
          FONT 4
     " Discount" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 11.38 COL 2.4
          FONT 4
     " Discount Payable by" VIEW-AS TEXT
          SIZE 20.8 BY .62 AT ROW 13.48 COL 60.4
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 20.1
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
         TITLE              = "Payment Frequency and Mode"
         COLUMN             = -2.4
         ROW                = -1.57
         HEIGHT             = 20.1
         WIDTH              = 125.2
         MAX-HEIGHT         = 20.1
         MAX-WIDTH          = 125.2
         VIRTUAL-HEIGHT     = 20.1
         VIRTUAL-WIDTH      = 125.2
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
/* SETTINGS FOR FILL-IN POLCOM.Acc_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL                                                */
ASSIGN 
       POLCOM.Acc_PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Acc_PIN_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       POLCOM.Acc_PIN_Seq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.CC_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL                                                */
ASSIGN 
       POLCOM.CC_Seq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Charges IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.ChargesPct IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Com1_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR TOGGLE-BOX POLCOM.Computation IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.DiscAmt IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-HELP                                               */
/* SETTINGS FOR RADIO-SET POLCOM.DiscPayer IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Disc_Pct IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-LABEL                                              */
/* SETTINGS FOR RADIO-SET POLCOM.Disc_Type IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Fixed_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_AccDesc IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_CardNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurShort IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_ComAmt IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_AgtPIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Amendment IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Renewal IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Copies IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Net_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Next_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET POLCOM.Pay_Frq IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RADIO-SET POLCOM.Pay_Mode IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Cost IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-107 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-108 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-59 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-65 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-66 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-69 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-71 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-72 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET POLCOM.Rec_Type IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Src_of_Bus IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR TOGGLE-BOX POLCOM.StpExempt IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Tax IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Total_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR RADIO-SET POLCOM.Who_Pays IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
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

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME POLCOM.Acc_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Acc_PIN MAIN-WIN
ON HELP OF POLCOM.Acc_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  DEF VAR LC_Filter AS CHAR    NO-UNDO.
  &SCOPED-DEFINE DESC-FIELD    LC_AccDesc
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE DEF-FILTER    LC_Filter
  ASSIGN LC_Filter = (IF POLCOM.PAY_Mode = "B" THEN "B" ELSE "").
  {incl\PINHelp.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
  &UNDEFINE      DEF-FILTER
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Acc_PIN MAIN-WIN
ON LEAVE OF POLCOM.Acc_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_Accdesc
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINLeave.i}
  ASSIGN POLCOM.Acc_PIN
         LC_AccPINName = LC_Accdesc.
  IF POLCOM.PAY_Mode = "B" THEN DO:
     FIND PERSONS WHERE PERSONS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN DO:
        FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
     END.
     IF PERSONS.Gender <> "B" THEN DO:
        MESSAGE "PIN must be a Bank"
           VIEW-AS ALERT-BOX ERROR.
        FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
     END.
     RETURN.
  END.
  IF {&SELF-NAME} = LI_PIN THEN DO:
     ASSIGN POLCOM.Who_Pays = "C".
     DISPLAY POLCOM.Who_Pays
        WITH FRAME {&FRAME-NAME}.
     APPLY "VALUE-CHANGED" TO POLCOM.Who_Pays.
  END.
  IF {&SELF-NAME} = LI_AgtPIN THEN DO:
     ASSIGN POLCOM.Who_Pays = "A".
     DISPLAY POLCOM.Who_Pays
        WITH FRAME {&FRAME-NAME}.
     APPLY "VALUE-CHANGED" TO POLCOM.Who_Pays.
  END.
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Acc_PIN_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Acc_PIN_Seq MAIN-WIN
ON HELP OF POLCOM.Acc_PIN_Seq IN FRAME MAIN-FRAME /* Seq */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.

  ASSIGN POLCOM.Acc_PIN.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LH_PARENT:SENSITIVE = no.
  IF POLCOM.Pay_Mode = "A" THEN DO:
     RUN help\PIN_Seq.w(POLCOM.Acc_PIN, False, INPUT-OUTPUT LC_RETURN).
  END.
  ELSE DO:
     RUN help\BankBr.w(POLCOM.Acc_PIN, False, INPUT-OUTPUT LC_RETURN).
  END.
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO:
     SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN).
  END.
  ASSIGN {&SELF-NAME}.
  APPLY "ENTRY" TO SELF.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Acc_PIN_Seq MAIN-WIN
ON LEAVE OF POLCOM.Acc_PIN_Seq IN FRAME MAIN-FRAME /* Seq */
DO:
  DEF VAR WH_FIELD AS WIDGET-HANDLE NO-UNDO.
  DEF VAR LC_AName AS CHAR          NO-UNDO.
  DEFINE BUFFER BF-Codes FOR Codes .
  ASSIGN  WH_FIELD = LAST-EVENT:WIDGET-ENTER.
  IF WH_FIELD:NAME = "WHO_PAYS" OR
     WH_FIELD:NAME = "ACC_PIN" THEN RETURN.
  
  ASSIGN POLCOM.Acc_PIN
         POLCOM.Acc_PIN_Seq.
  IF POLCOM.Pay_Mode = "A" THEN DO:
     FIND ACCOUNTS WHERE ACCOUNTS.PIN     = POLCOM.Acc_PIN
                     AND ACCOUNTS.PIN_Seq = POLCOM.Acc_PIN_Seq NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ACCOUNTS THEN DO:
        LC_AName = "Account Not Found!".
        MESSAGE LC_AName SKIP(1)
           VIEW-AS ALERT-BOX ERROR.        
     END.
     ELSE DO:
        LC_AName = ACCOUNTS.Acc_Name.
        IF ACCOUNTS.Acc_Status = yes THEN             /* Stopped Account? */
           LC_AName = LC_AName + " (STOPPED)".
        IF ACCOUNTS.Cur_Code <> POLCOM.Cur_Code THEN DO:
           MESSAGE "Account must be " + LC_CurShort SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
        END.
        IF POLCOM.Src_of_Bus = "1" THEN DO:
           
        END. 
        IF LL_LNLCFLow THEN DO: 
           FIND BF-Codes WHERE BF-Codes.tbl_name   = "_LNLPINACC" 
                           AND BF-Codes.CODE       = String (POLCOM.Acc_PIN) + "-" + STRING (POLCOM.Acc_PIN_Seq,"99") NO-LOCK NO-ERROR .
           IF NOT AVAIL BF-Codes THEN 
              MESSAGE "Account must be a defined " + (IF product.product = "L" THEN "life" ELSE "Non life") + " Account No." 
              SKIP(1) VIEW-AS ALERT-BOX ERROR.
           ELSE DO:
              IF Product.Br_code = "L" AND TRIM (BF-Codes.Eng_Short) <> "L" THEN
                 MESSAGE "Account should be Life type same as the product branch" SKIP(1) VIEW-AS ALERT-BOX ERROR.
              IF Product.Br_code <> "L" AND TRIM (BF-Codes.Eng_Short) = "L" THEN
                 MESSAGE "Account should be Non Life type same as the product branch" SKIP(1) VIEW-AS ALERT-BOX ERROR. 
           END.
        END.        
     END.
     ASSIGN LC_AccDesc = LC_AccPINName + " (" + LC_AName + ")".
  END.
  ELSE DO:
     RUN FindBranch.
  END.
  DISPLAY LC_AccDesc
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF P_ACTION <> "VIEW" THEN DO:
      APPLY "VALUE-CHANGED" TO POLCOM.Pay_Mode.
      ASSIGN {&LIST-2}
             {&LIST-3}.
   END.
   
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.CC_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.CC_Seq MAIN-WIN
ON HELP OF POLCOM.CC_Seq IN FRAME MAIN-FRAME /* PIN Card# */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_CardNo
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\PINCards.w(POLCOM.Acc_PIN, False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD    
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.CC_Seq MAIN-WIN
ON LEAVE OF POLCOM.CC_Seq IN FRAME MAIN-FRAME /* PIN Card# */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_CardNo
  &SCOPED-DEFINE DISPLAY-MSG   yes
  DEF VAR WH_FIELD AS WIDGET-HANDLE NO-UNDO.
  ASSIGN  WH_FIELD = LAST-EVENT:WIDGET-ENTER.
  IF WH_FIELD:NAME = "PAY_MODE" THEN RETURN.

   ASSIGN {&SELF-NAME}
          POLCOM.ACC_PIN.
   RUN lib\GetCrdNo.p (POLCOM.Acc_PIN, {&SELF-Name}, yes, OUTPUT LC_CardNo).
   DISPLAY LC_CardNo
      WITH FRAME {&FRAME-NAME}.
   IF RETURN-VALUE = "EXPIRED" THEN DO:
      MESSAGE "Card has Expired or was Stopped!".
   END.
  &UNDEFINE DESC-FIELD    
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.DiscAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.DiscAmt MAIN-WIN
ON LEAVE OF POLCOM.DiscAmt IN FRAME MAIN-FRAME /* Discount */
DO:
   DEF VAR LD_Discount AS DEC NO-UNDO.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      MESSAGE "Invalid Discount Amount" SKIP(1).
      RETURN NO-APPLY.
   END.
   ASSIGN LD_Discount = ROUND(POLCOM.DiscAmt * 100 / POLCOM.Net_Premium,2).
   IF LD_Discount <> POLCOM.Disc_Pct THEN
      POLCOM.Disc_Pct = LD_Discount.
   DISPLAY POLCOM.Disc_Pct WITH FRAME {&FRAME-NAME}.
   RUN SetDiscPayer.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.DiscPayer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.DiscPayer MAIN-WIN
ON VALUE-CHANGED OF POLCOM.DiscPayer IN FRAME MAIN-FRAME /* Discount Paid by */
DO:
   DEF VAR LL_Confirm AS LOG NO-UNDO.
   IF NOT LL_WaiveDisc THEN DO:
      IF POLCOM.DiscPayer:SCREEN-VALUE = "C" AND
         POLCOM.Disc_Type > "1" AND
         (POLCOM.Com1_Rate + POLCOM.Com2_Rate + POLCOM.Com3_Rate) > 0 THEN DO:
         IF NOT LL_3UWMember THEN DO:
            MESSAGE "ATTENTION" GC_UserID SKIP(1)
                    "Company Rule States that whenever a Discount is" SKIP
                    "Granted on a Business with Payable Commission," SKIP
                    "then the Agent will have to Pay the Discount." SKIP(1)
                    "You cannot change the above Rule!" SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
            POLCOM.DiscPayer:SCREEN-VALUE = "".
         END.
         ELSE DO:
            LL_Confirm = no.
            MESSAGE "ATTENTION" GC_UserID SKIP(1)
                    "Company Rule States that whenever a Discount is" SKIP
                    "Granted on a Business with Payable Commission," SKIP
                    "then the Agent will have to Pay the Discount." SKIP(1)
                    "Sure you want to Change the above Rule?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Company will Pay the Discount!"
             UPDATE LL_Confirm.
            IF NOT LL_Confirm THEN
               POLCOM.DiscPayer:SCREEN-VALUE = "".
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Disc_Pct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Disc_Pct MAIN-WIN
ON LEAVE OF POLCOM.Disc_Pct IN FRAME MAIN-FRAME /* Disc% /Net */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 0 THEN
      ASSIGN POLCOM.DiscAmt = ROUND(POLCOM.Net_Premium * {&SELF-NAME} / 100,0).
   DISPLAY POLCOM.DiscAmt WITH FRAME {&FRAME-NAME}.
   RUN SetDiscPayer.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Disc_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Disc_Type MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Disc_Type IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < "2" THEN DO:
      ASSIGN POLCOM.DiscAmt  = 0
             POLCOM.Disc_Pct = 0
             POLCOM.DiscAmt:SCREEN-VALUE  = "0"
             POLCOM.Disc_Pct:SCREEN-VALUE = "0"
             POLCOM.DiscAmt:SENSITIVE     = no
             POLCOM.Disc_Pct:SENSITIVE    = no.
   END.
   ELSE DO:
      ASSIGN POLCOM.DiscAmt:SENSITIVE  = yes
             POLCOM.Disc_Pct:SENSITIVE = yes.
   END.
   RUN SetDiscPayer.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Amendment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Amendment MAIN-WIN
ON VALUE-CHANGED OF LL_Amendment IN FRAME MAIN-FRAME /* Amendment */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FleetPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FleetPolicy MAIN-WIN
ON VALUE-CHANGED OF LL_FleetPolicy IN FRAME MAIN-FRAME /* Fleet Member (MAR/99999999) */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Renewal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Renewal MAIN-WIN
ON VALUE-CHANGED OF LL_Renewal IN FRAME MAIN-FRAME /* Renewal */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem MAIN-WIN
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME MAIN-FRAME /* Old System */
DO:
   {incl\NoChgTB.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Pay_Frq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Pay_Frq MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Pay_Frq IN FRAME MAIN-FRAME /* Frequency */
DO:
   {incl\NoChgRB.i}
   /*
   DEF VAR LL_Fraction    AS LOG  NO-UNDO.
   DEF VAR LD_FPremTo     AS DATE NO-UNDO.
   
   ASSIGN POLCOM.Pay_Frq.
   RUN lib\NxtRenew.p (POLCOM.Inception, POLCOM.Expiry, POLCOM.Pay_Frq,
                       OUTPUT LD_FPremTo,
                       OUTPUT LL_Fraction).
   ASSIGN POLCOM.Next_Premium = LD_FPremTo.
   DISPLAY POLCOM.Next_Premium
      WITH FRAME MAIN-FRAME.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Pay_Mode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Pay_Mode MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Pay_Mode IN FRAME MAIN-FRAME /* Payment Mode */
DO:
   ASSIGN {&SELF-NAME}
          POLCOM.Acc_PIN_Seq:WIDTH-CHARS = 5.60
          POLCOM.Acc_PIN_Seq:FORMAT      = "99".
   CASE {&SELF-NAME}:
        WHEN "C" THEN DO:
            ASSIGN POLCOM.Acc_PIN_Seq              = 0
                   POLCOM.Acc_PIN_Seq:SENSITIVE    = no
                   POLCOM.Acc_PIN_Seq:SCREEN-VALUE = ""
                   POLCOM.CC_Seq                   = 0
                   POLCOM.CC_Seq:SCREEN-VALUE      = ""
                   LC_CardNo:SCREEN-VALUE          = ""
                   POLCOM.CC_Seq:SENSITIVE         = no
                   POLCOM.Who_Pays:SENSITIVE       = yes.
            APPLY "VALUE-CHANGED" TO POLCOM.Who_Pays.
         END.
        WHEN "B" THEN DO:
            ASSIGN POLCOM.Acc_PIN_Seq:WIDTH-CHARS  = 7.00
                   POLCOM.Acc_PIN_Seq:FORMAT       = ">>9"
                   POLCOM.Acc_PIN:SENSITIVE        = yes
                   POLCOM.Acc_PIN_Seq:SENSITIVE    = yes
                   POLCOM.CC_Seq                   = 0
                   POLCOM.CC_Seq:SCREEN-VALUE      = ""
                   LC_CardNo:SCREEN-VALUE          = ""
                   POLCOM.CC_Seq:SENSITIVE         = no
                   POLCOM.Who_Pays:SENSITIVE       = no
                   POLCOM.Who_Pays                 = "C"
                   POLCOM.Who_Pays:SCREEN-VALUE    = "C".
         END.
        WHEN "A" THEN DO:
            ASSIGN POLCOM.Who_Pays:SENSITIVE       = yes
                   POLCOM.Acc_PIN:SENSITIVE        = yes
                   POLCOM.Acc_PIN_Seq:SENSITIVE    = yes
                   POLCOM.CC_Seq                   = 0
                   POLCOM.CC_Seq:SCREEN-VALUE      = ""
                   LC_CardNo:SCREEN-VALUE          = ""
                   POLCOM.CC_Seq:SENSITIVE         = no.
            FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN = LI_AgtPIN
                                  AND ACCOUNTS.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
            IF AVAILABLE ACCOUNTS THEN DO:

            END.
            IF POLCOM.Src_of_Bus = "0" THEN DO:
               IF POLCOM.Agt_Type = "M" THEN 
                  ASSIGN LL_WORK = POLCOM.Who_Pays:DISABLE("Agent").
               ELSE
                  ASSIGN LL_WORK = POLCOM.Who_Pays:ENABLE("Agent").
            END.
            APPLY "VALUE-CHANGED" TO POLCOM.Who_Pays.
         END.
        WHEN "K" THEN DO:
            ASSIGN POLCOM.Who_Pays:SENSITIVE       = yes
                   POLCOM.Acc_PIN_Seq              = 0
                   POLCOM.Acc_PIN_Seq:SCREEN-VALUE = ""
                   POLCOM.Acc_PIN:SENSITIVE        = yes
                   POLCOM.Acc_PIN_Seq:SENSITIVE    = no
                   POLCOM.CC_Seq:SENSITIVE         = yes.
            APPLY "VALUE-CHANGED" TO POLCOM.Who_Pays.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME MAIN-FRAME /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Who_Pays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Who_Pays MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Who_Pays IN FRAME MAIN-FRAME /* Who Pays */
DO:
   ASSIGN {&SELF-NAME}.
   CASE {&SELF-NAME}:
        WHEN "C" THEN DO:
             ASSIGN POLCOM.Acc_PIN = LI_PIN
                    LC_AccPINName = LC_PINName
                    LC_AccDesc = LC_PINName
                    POLCOM.Acc_PIN:SENSITIVE = no
                    POLCOM.Acc_PIN_Seq:SENSITIVE = (POLCOM.Pay_Mode = "A").
             DISPLAY POLCOM.Acc_PIN
                     LC_AccDesc
                WITH FRAME {&FRAME-NAME}.
         END.             
        WHEN "A" THEN DO:
             ASSIGN POLCOM.Acc_PIN = LI_AgtPIN
                    LC_AccPINName = LC_AgtCode
                    LC_AccDesc = LC_AgtCode
                    POLCOM.Acc_PIN:SENSITIVE = no
                    POLCOM.Acc_PIN_Seq:SENSITIVE = (POLCOM.Pay_Mode = "A").
             DISPLAY POLCOM.Acc_PIN
                     LC_AccDesc
                WITH FRAME {&FRAME-NAME}.
         END.             
        WHEN "3" THEN DO:
             IF lFleetMbr THEN DO:
                ASSIGN POLCOM.Acc_PIN:SENSITIVE = (FLEETPOL.WhoPays = "D").
             END.
             ELSE DO:
                ASSIGN POLCOM.Acc_PIN:SENSITIVE = yes.
             END.
             POLCOM.Acc_PIN_Seq:SENSITIVE = (POLCOM.Pay_Mode = "A").
         END.             
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{insur\GetComAmt.i}
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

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
  DISPLAY LL_Amendment LL_Renewal LC_AgtCode LI_AgtPIN LC_AccDesc LC_CardNo 
          LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName LC_CurCode 
          LC_CurShort LD_ComAmt 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.OldSystem POLCOM.Pay_Frq 
          POLCOM.Disc_Type POLCOM.Disc_Pct POLCOM.StpExempt POLCOM.DiscPayer 
          POLCOM.DiscAmt POLCOM.Computation POLCOM.Agt_Code POLCOM.Pay_Mode 
          POLCOM.Who_Pays POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq 
          POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal 
          POLCOM.Endors_No POLCOM.EndInception POLCOM.Inception POLCOM.Expiry 
          POLCOM.Net_Premium POLCOM.Next_Premium POLCOM.Policy_Cost 
          POLCOM.ChargesPct POLCOM.Charges POLCOM.Nbr_Copies POLCOM.Fixed_Stamps 
          POLCOM.Stamps POLCOM.Tax POLCOM.Com1_Rate POLCOM.Total_Premium 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type POLCOM.Src_of_Bus LL_Amendment B_Done POLCOM.OldSystem 
         LL_Renewal POLCOM.DiscPayer 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindBranch MAIN-WIN 
PROCEDURE FindBranch :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
  DO WITH FRAME MAIN-FRAME:
     FIND PERSONS WHERE PERSONS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN
        ASSIGN LC_AccDesc = "*** Bank Not Found ***".
     ELSE DO:
        IF PERSONS.Gender <> "B" THEN 
           ASSIGN LC_Work = "** Is Not a Bank **".
        ELSE DO:
           FIND BANKS WHERE BANKS.PIN = PERSONS.PIN NO-LOCK NO-ERROR.
           IF NOT AVAILABLE BANKS THEN
              ASSIGN LC_Work = "** Not Defined in BDL List **".
           ELSE DO:
              FIND BANKBR WHERE BANKBR.BankNo   = BANKS.BankNo
                            AND BANKBR.BranchNo = POLCOM.Acc_PIN_Seq NO-LOCK NO-ERROR.
              IF NOT AVAILABLE BANKBR THEN
                 ASSIGN LC_Work = "** Branch Not Found **".
              ELSE
                 ASSIGN LC_Work = "- " + BANKBR.BranchName.
           END.
        END.
        ASSIGN LC_AccDesc = PERSONS.FirstName + " " + LC_Work
               LC_AccDesc = (IF LENGTH(LC_AccDesc) > 40
                                THEN PERSONS.Maiden + " " + LC_Work
                                ELSE LC_AccDesc).
     END.
     /* Reposition on POLCOM.PIN */
     FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
  END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDiscPayer MAIN-WIN 
PROCEDURE SetDiscPayer :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Disable AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LL_Disable = no.
   IF POLCOM.Disc_Type < "2" THEN DO:
      LL_Disable = yes.
   END.
   ELSE DO:
      IF (POLCOM.Com1_Rate + POLCOM.Com2_Rate + POLCOM.Com3_Rate) = 0 OR
         (POLCOM.Disc_Pct = 0 AND POLCOM.DiscAmt = 0) THEN 
         LL_Disable = yes.
   END.
   IF LL_Disable THEN DO:
      POLCOM.DiscPayer = "C".
      DISPLAY POLCOM.DiscPayer.
      POLCOM.DiscPayer:DISABLE("Agent").
   END.
   ELSE DO:
      POLCOM.DiscPayer = "".
      DISPLAY POLCOM.DiscPayer.
      POLCOM.DiscPayer:ENABLE("Agent").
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
DEF VAR LI_NbrDays      AS INT                       NO-UNDO.
DEF VAR LC_FrqDays      AS CHAR INIT "0,180,90,30,0" NO-UNDO.
DEF VAR LI_FrqDays      AS INT                       NO-UNDO.
DEF VAR ll_Discount     AS LOG  INIT FALSE           NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN POLCOM.Net_Premium:LABEL = (IF PRODUCT.WholePeriod
                                         THEN "Period Net Premium"
                                         ELSE "Annual Net Premium").
   POLCOM.DiscPayer:REPLACE(CAPS(GC_CoDir),"","Company").
   IF POLCOM.Pay_Mode = "B" THEN DO:
      ASSIGN POLCOM.Acc_PIN_Seq:FORMAT      = ">>9".
   END.
   ELSE DO:
      ASSIGN POLCOM.Acc_PIN_Seq:FORMAT      = "99".
   END.
   IF P_Action = "View" THEN DO:
      APPLY "ENTRY" TO B_Done.
      RETURN "".
   END.

   IF POLCOM.Src_of_Bus = "1" THEN DO:
      IF PRODUCT.WholePeriod THEN DO:
         ASSIGN POLCOM.Pay_Frq = "S"
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Yearly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Half-yearly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Quarterly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Monthly")
                LL_WORK = POLCOM.Pay_Frq:ENABLE("Single Premium")
                POLCOM.Next_Premium = POLCOM.Expiry.
      END.
      ELSE DO:
         ASSIGN POLCOM.Pay_Frq = "Y"
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Half-yearly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Quarterly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Monthly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Single Premium").
      END.
      ASSIGN POLCOM.Disc_Type = "0"
             LL_WORK = POLCOM.Disc_Type:DISABLE("Discounted")
             LL_WORK = POLCOM.Disc_Type:DISABLE("1st year on Payment")
             LL_WORK = POLCOM.Disc_Type:DISABLE("Renewable on Payment")
             POLCOM.Disc_Pct  = 0
             POLCOM.DiscAmt   = 0
             POLCOM.Pay_Mode  = "A"
             LL_WORK = POLCOM.Pay_Mode:DISABLE("Cash/Check")
             LL_WORK = POLCOM.Pay_Mode:DISABLE("Bank Order")
             LL_WORK = POLCOM.Pay_Mode:DISABLE("Credit Card")
             POLCOM.Who_Pays = "C"
             LL_WORK = POLCOM.Who_Pays:DISABLE("Agent")
             LL_WORK = POLCOM.Who_Pays:DISABLE("3rd Party")
             POLCOM.Acc_PIN  = POLCOM.PIN
             POLCOM.Acc_PIN_Seq = 0
             POLCOM.Acc_PIN:SENSITIVE = no
             POLCOM.Acc_PIN_Seq:SENSITIVE = no
             POLCOM.CC_Seq = 0
             POLCOM.CC_Seq:SENSITIVE = no
             LC_CardNo  = ""
             LC_AccDesc = LC_PINName.
      IF POLCOM.Acc_PIN_Seq = 0 THEN DO:
         FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN = POLCOM.PIN
                               AND ACCOUNTS.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
         IF AVAILABLE ACCOUNTS THEN
            ASSIGN POLCOM.Acc_PIN_Seq = ACCOUNTS.PIN_Seq
                   LC_AccDesc = LC_AccDesc + " (" + ACCOUNTS.Acc_Name + ")".
         ELSE
            LC_AccDesc = LC_AccDesc + " (No a/c Found " + LC_CurShort + ")".
      END.
      DISPLAY POLCOM.Pay_Frq  POLCOM.Disc_Type    POLCOM.Disc_Pct
              POLCOM.DiscAmt  POLCOM.Pay_Mode     POLCOM.Who_Pays
              POLCOM.Acc_PIN  POLCOM.Acc_PIN_Seq  POLCOM.CC_Seq
              LC_CardNo       LC_AccDesc
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      IF PRODUCT.WholePeriod THEN DO:
         ASSIGN POLCOM.Pay_Frq = "S"
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Yearly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Half-yearly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Quarterly")
                LL_WORK = POLCOM.Pay_Frq:DISABLE("Monthly")
                LL_WORK = POLCOM.Pay_Frq:ENABLE("Single Premium")
                POLCOM.Next_Premium = (IF PRODUCT.Category = "M" THEN ? ELSE POLCOM.Expiry).
         DISPLAY POLCOM.Next_Premium WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LI_NbrDays = POLCOM.Expiry - 
                             (IF LL_Amendment AND (POLCOM.EndInception <> ?)
                                 THEN POLCOM.EndInception
                                 ELSE POLCOM.Inception).
         DO LI_WORK = 1 TO 5:
            ASSIGN LC_WORK = ENTRY(LI_WORK,"Y,H,Q,M,S")
                   LC_Frq  = ENTRY(LI_WORK,"Yearly,Half-yearly,Quarterly,Monthly,Single Premium").
            IF LOOKUP(LC_WORK, LC_FrqList) = 0 THEN
               ASSIGN LL_WORK = POLCOM.Pay_Frq:DISABLE(LC_Frq).
            ELSE DO:
               IF LI_Work < 5 THEN DO:
                  ASSIGN LI_FrqDays = INTEGER(ENTRY(LI_WORK, LC_FrqDays)).
                  IF LI_FrqDays < LI_NbrDays THEN
                     ASSIGN LL_WORK = POLCOM.Pay_Frq:ENABLE(LC_Frq).
                  ELSE
                     ASSIGN LL_WORK = POLCOM.Pay_Frq:DISABLE(LC_Frq).
               END.
            END.
         END.
         IF LOOKUP("Y", LC_FrqList) > 0 THEN
            ASSIGN LL_WORK = POLCOM.Pay_Frq:ENABLE("Yearly").
      END.
      RUN SetDiscPayer.
      DISPLAY POLCOM.Pay_Frq.
      /*marie */ 
      
      RUN Lib\CanDoIt.p("{&MODULE}","Discount",OUTPUT ll_Discount).
      ll_Discount = (ll_Discount OR  Gl_Develop).
      IF NOT PRODSTR.Allow_Discount OR NOT ll_Discount THEN DO: /*marie */

         ASSIGN POLCOM.Disc_Type = "0"
                LL_WORK = POLCOM.Disc_Type:DISABLE("Discounted")
                LL_WORK = POLCOM.Disc_Type:DISABLE("1st year on Payment")
                LL_WORK = POLCOM.Disc_Type:DISABLE("Renewable on Payment").
      END.
      ELSE DO:
         ASSIGN LL_WORK = POLCOM.Disc_Type:ENABLE("Discounted")
                LL_WORK = POLCOM.Disc_Type:ENABLE("1st year on Payment")
                LL_WORK = POLCOM.Disc_Type:ENABLE("Renewable on Payment").
         IF PRODUCT.Long_Term THEN DO:
            CASE GC_CoDir:
                 WHEN "_____" THEN
                      ASSIGN LL_WORK = POLCOM.Disc_Type:DISABLE("Renewable on Payment").
                 OTHERWISE 
                      ASSIGN LL_WORK = POLCOM.Disc_Type:ENABLE("Renewable on Payment").         
            END CASE.
         END.
         IF POLCOM.Pay_Frq = "S" THEN
            ASSIGN LL_WORK = POLCOM.Disc_Type:DISABLE("Renewable on Payment").
      END.
   END.
   IF lFleetMbr THEN DO:
      ASSIGN LL_FleetPolicy:LABEL = "Fleet Member (" + cFleetMain + ")"
             LL_FleetPolicy = yes.
      DISPLAY LL_FleetPolicy.
      ENABLE LL_FleetPolicy.
      FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                      AND FLEETDET.Product  = POLCOM.Product
                      AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETDET THEN DO:
         MESSAGE "Could Not Find Fleet Policy Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = INTEGER(cFleetStr)
                      AND FLEETPOL.FleetSeq = FLEETDET.FleetSeq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN DO:
         MESSAGE "Could Not Find MAIN Fleet Policy Record:" cFleetStr "/" STRING(FLEETDET.FleetSeq,"9999") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      
      CASE FLEETPOL.WhoPays:
           WHEN "S" THEN DO:
                CASE POLCOM.Who_Pays:
                     WHEN "C" THEN ASSIGN LL_Work = POLCOM.Who_Pays:DISABLE("Agent")
                                          LL_Work = POLCOM.Who_Pays:DISABLE("3rd Party").
                     WHEN "A" THEN ASSIGN LL_Work = POLCOM.Who_Pays:DISABLE("Cleint")
                                          LL_Work = POLCOM.Who_Pays:DISABLE("3rd Party").
                     WHEN "3" THEN ASSIGN LL_Work = POLCOM.Who_Pays:DISABLE("Client")
                                          LL_Work = POLCOM.Who_Pays:DISABLE("Agent").
                END CASE.
                DISPLAY POLCOM.Who_Pays.
                DISABLE POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq.
            END.
           WHEN "A" THEN DO:
                ASSIGN POLCOM.Who_Pays = "A"
                       LL_Work = POLCOM.Who_Pays:DISABLE("Client")
                       LL_Work = POLCOM.Who_Pays:DISABLE("3rd Party")
                       POLCOM.Acc_PIN_Seq:SENSITIVE = (POLCOM.Pay_Mode = "A").
                DISPLAY POLCOM.Who_Pays POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq
                        LC_AccDesc.
                DISABLE POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq.
            END.
           WHEN "P" THEN DO:
                ASSIGN POLCOM.Who_Pays = "C"
                       LL_Work = POLCOM.Who_Pays:DISABLE("Agent")
                       LL_Work = POLCOM.Who_Pays:DISABLE("3rd Party")
                       POLCOM.Acc_PIN = LI_PIN
                       LC_AccDesc = LC_PINName
                       POLCOM.Acc_PIN_Seq:SENSITIVE = (POLCOM.Pay_Mode = "A").
                DISPLAY POLCOM.Who_Pays POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq
                        LC_AccDesc.
                DISABLE POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq.
            END.
           WHEN "I" THEN DO:
                ASSIGN POLCOM.Who_Pays = "3"
                       LL_Work = POLCOM.Who_Pays:DISABLE("Client")
                       LL_Work = POLCOM.Who_Pays:DISABLE("Agent")
                       POLCOM.Acc_PIN = POLCOM.InsPIN
                       POLCOM.Acc_PIN_Seq:SENSITIVE = (POLCOM.Pay_Mode = "A").
                RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_AccDesc).
                DISPLAY POLCOM.Who_Pays POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq
                        LC_AccDesc.
                DISABLE POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq.
            END.
      END CASE. 
      APPLY "VALUE-CHANGED" TO POLCOM.Pay_Mode.
      IF FLEETPOL.SamePayMode THEN DO:
         DISABLE POLCOM.Pay_Mode.
      END.
   END.
   ELSE DO:
      IF lMainFleet THEN DO:
         ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy"
                LL_FleetPolicy = yes.
         DISPLAY LL_FleetPolicy.
         ENABLE LL_FleetPolicy.
      END.
      ELSE DO:
         APPLY "VALUE-CHANGED" TO POLCOM.Pay_Mode.
      END.
   END.
   APPLY "VALUE-CHANGED" TO POLCOM.Disc_Type.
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
    FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
    IF AVAILABLE AGENTS THEN DO:
       LI_AgtPIN = AGENTS.PIN.
       RUN lib\GetPName.p (LI_AgtPIN, no, OUTPUT LC_AgtCode).
    END.
    ELSE
       ASSIGN LI_AgtPIN  = 0
              LC_AgtCode = "*** ERROR - Agent Not Found ***".

    RUN lib\SysParam.p ("_SYSTEM.INI", "ALLOW-DISC-CO", OUTPUT LC_Work).
    IF RETURN-VALUE <> "" THEN LL_WaiveDisc = yes.
    ELSE LL_WaiveDisc = (LC_Work = "yes").

    RUN lib\SysParam.p ("_SYSTEM.INI", "LNLCFLOW", OUTPUT LC_Work).
    IF RETURN-VALUE <> "" THEN LL_LNLCFLow = NO.
    ELSE LL_LNLCFLow = (LC_Work = "yes").

    ASSIGN LC_FrqList     = PRODSTR.Frq_List
           LC_Product     = PRODUCT.Prod_Desc
           LI_PIN         = PERSONS.PIN
           LC_PINName     = {incl\FullName.i}
           LI_Insured     = POLCOM.InsPIN
           LC_InsuredName = ""
           LI_Work        = (POLCOM.Policy_Seq MODULO 100)
           LL_Renewal     = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
           LL_Proposal    = (POLCOM.Rec_Type = "0")
           LL_Amendment   = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
           LC_Work        = (IF LL_Proposal 
                               THEN (IF LL_Amendment 
                                        THEN "Policy Amendment" 
                                        ELSE (IF LL_Renewal 
                                                 THEN "Policy Renewal"
                                                 ELSE "New Business Proposal"))
                               ELSE (IF POLCOM.Rec_Type = "1"
                                        THEN "Most Recent Policy"
                                        ELSE "Policy History"))
           POLCOM.Endors_No:LABEL = (IF LL_Renewal 
                                        THEN "Receipt"
                                        ELSE POLCOM.Endors_No:LABEL).
    IF PRODUCT.Category = "M" AND 
       PRODUCT.Open_Cover THEN DO:
       ASSIGN LL_Amendment  = no
              LL_Renewal    = no
              POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
       IF POLCOM.Policy_Seq = 0 THEN
          LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "").
       ELSE
          LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9")).
    END.
    ASSIGN MAIN-WIN:TITLE = LC_Work + " - Payment Mode and Frequency".
    
    IF LI_Insured = LI_PIN THEN
       LC_InsuredName = LC_PINName.
    ELSE DO:
       IF LI_Insured > 0 THEN 
          RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    END.
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
           LC_CurShort = "in " + ENTRY(2,LC_Work)
           LI_CurDec   = INTEGER(ENTRY(3,LC_Work)).
           /* LD_ComAmt   = ROUND(POLCOM.Net_Premium * POLCOM.Com1_Rate / 100, LI_CurDec).*/
    RUN GetComAmt(BUFFER POLCOM, OUTPUT LD_ComAmt).
    
    IF POLCOM.Pay_Mode = "A" OR
       POLCOM.Pay_Mode = "C" OR 
       POLCOM.Pay_Mode = "B" THEN DO:
       ASSIGN LC_CardNo = "".
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
       IF AVAILABLE PERSONS THEN DO:
          ASSIGN LC_AccDesc = {incl\FullName.i}.
          IF POLCOM.Pay_Mode = "A" THEN DO:
             FIND ACCOUNTS WHERE ACCOUNTS.PIN = POLCOM.Acc_PIN
                             AND ACCOUNTS.PIN_Seq = POLCOM.Acc_PIN_Seq NO-LOCK NO-ERROR.
             IF AVAILABLE ACCOUNTS THEN 
                ASSIGN LC_AccDesc = LC_AccDesc + " (" + ACCOUNTS.Acc_Name + ")".
             ELSE
                ASSIGN LC_AccDesc = LC_AccDesc + " (*** Error *** A/c Not Found)".
          END.
          ELSE DO:
             IF POLCOM.Pay_Mode = "B" THEN DO:
                FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
                IF NOT AVAILABLE BANKS THEN 
                   ASSIGN LC_Work = " ** BDL Record Not Found **".
                ELSE DO:
                   FIND BANKBR WHERE BANKBR.BankNo   = BANKS.BankNo
                                 AND BANKBR.BranchNo = POLCOM.Acc_PIN_Seq NO-LOCK NO-ERROR.
                   IF NOT AVAILABLE BANKBR THEN
                      ASSIGN LC_Work = "- Branch " + STRING(POLCOM.Acc_PIN_Seq,"999") +
                                          " Not Found! **".
                   ELSE
                      ASSIGN LC_Work = "- " + BANKBR.BranchName.
                END.   
                ASSIGN LC_AccDesc = PERSONS.FirstName + " " + LC_Work
                       LC_AccDesc = (IF LENGTH(LC_AccDesc) > 40
                                        THEN PERSONS.Maiden + " " + LC_Work
                                        ELSE LC_AccDesc).
             END.
          END.
          /*** Reposition PERSONS on POLCOM Policy-Holder ***/
          FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
       END.
       ELSE DO:
          ASSIGN LC_AccDesc = "*** Error PIN Not Found ***".
       END.
    END.
    ELSE DO:
       RUN lib\GetPName.p (POLCOM.Acc_PIN, no, OUTPUT LC_AccDesc).
       RUN lib\GetCrdNo.p (POLCOM.Acc_PIN, POLCOM.CC_Seq, no, OUTPUT LC_CardNo).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

