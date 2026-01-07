&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN


/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-PRODUCT FOR PRODUCT.
DEFINE BUFFER B-SUBFYL FOR SUBFYL.
DEFINE BUFFER C-POLCOM FOR POLCOM.
DEFINE BUFFER S-SUBFYL FOR SUBFYL.



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolCancl.w
 Description: Cancel Policy
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE APPLY-REFUND     (yes OR (GC_CoDir <> "Nisr"))
&SCOPED-DEFINE MODULE           POLCANCL
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE MAIN-BROWSE      SUBFYL-BRW
&SCOPED-DEFINE CHILD-TABLE      SUBFYL
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
 DEF INPUT  PARAMETER LL_3UWMember AS LOG           NO-UNDO.
 DEF INPUT  PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER AMEND-REC    AS RECID         NO-UNDO.
 DEF OUTPUT PARAMETER PL_Done      AS LOG           NO-UNDO.
&ELSE
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEF VAR AMEND-REC     AS RECID         NO-UNDO.
 DEF VAR PL_Done       AS LOG           NO-UNDO.
 FIND POLCOM WHERE  POLCOM.Rec_Type = "1"
               AND POLCOM.Product  = "KYN"
               AND POLCOM.Policy_No = 379
                  /* POLCOM.Pol_SerNo = 67578    30664 */
                      NO-ERROR. 
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
 FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".

 {insur\SeekProdStr.i}
 /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR. */
 IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".

&ENDIF

DEF VAR LL_Amendment    AS LOG   NO-UNDO.
DEF VAR LL_Proposal     AS LOG   NO-UNDO.
DEF VAR LH_Widget       AS WIDGET-HANDLE NO-UNDO.
DEF VAR LI_Year         AS INT   NO-UNDO.
DEF VAR P_Action        AS CHAR  NO-UNDO.
DEF VAR LI_DefProposal  AS INT   NO-UNDO.
DEF VAR LD_MinInception AS DATE  NO-UNDO.
DEF VAR LD_MaxInception AS DATE  NO-UNDO.
DEF VAR LD_Expiry       AS DATE  NO-UNDO.
DEF VAR LD_PosIssued    AS DATE  NO-UNDO.
DEF VAR LL_Done         AS LOG   NO-UNDO.
DEF VAR LL_OpenCover    AS LOG   NO-UNDO.

DEF VAR LD_PolCurRate AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DECIMAL NO-UNDO.
DEF VAR LL_TaxExempt  AS LOG     NO-UNDO.
DEF VAR LL_StpExempt  AS LOG     NO-UNDO.
DEF VAR LD_StampsRate AS DEC     NO-UNDO.
DEF VAR LD_MunTaxRate AS DEC     NO-UNDO.
DEF VAR LD_StpRate    AS DEC     NO-UNDO.
DEF VAR LD_TaxRate    AS DEC     NO-UNDO.
DEF VAR LI_RoundUp    AS INT     NO-UNDO.
DEF VAR LI_RoundLC    AS INT     NO-UNDO.
DEF VAR LD_1CopyLC    AS DEC     NO-UNDO.

DEF VAR LD_NetFrq       AS DEC   NO-UNDO.
DEF VAR LD_FrqChg       AS DEC   NO-UNDO.
DEF VAR LD_Total        AS DEC   NO-UNDO.
DEF VAR LD_NetFirst     AS DEC   NO-UNDO.
DEF VAR LD_ChargesFirst AS DEC   NO-UNDO.
DEF VAR LD_CostFirst    AS DEC   NO-UNDO.
DEF VAR LD_FixedFirst   AS DEC   NO-UNDO.
DEF VAR LD_StampsFirst  AS DEC   NO-UNDO.
DEF VAR LD_TaxFirst     AS DEC   NO-UNDO.
DEF VAR LD_TotalFirst   AS DEC   NO-UNDO.
DEF VAR LD_NetLC        AS DEC   NO-UNDO.
DEF VAR LD_ChargesLC    AS DEC   NO-UNDO.
DEF VAR LD_CostLC       AS DEC   NO-UNDO.
DEF VAR LD_FixedLC      AS DEC   NO-UNDO.
DEF VAR LD_StampsLC     AS DEC   NO-UNDO.
DEF VAR LD_TaxLC        AS DEC   NO-UNDO.
DEF VAR LD_TotalLC      AS DEC   NO-UNDO.
DEF VAR LD_StpCost      AS DEC   NO-UNDO.
DEF VAR LD_TaxCost      AS DEC   NO-UNDO.
DEF VAR LD_StpCostLC    AS DEC   NO-UNDO.
DEF VAR LD_TaxCostLC    AS DEC   NO-UNDO.
DEF VAR LI_StpFrq       AS INT   NO-UNDO.
DEF VAR LI_TaxFrq       AS INT   NO-UNDO.
DEF VAR LD_TotalIssued  AS DEC   NO-UNDO.
DEF VAR LD_TotalCharges AS DEC   NO-UNDO.
DEF VAR LD_CostFC       AS DEC   NO-UNDO.
DEF VAR LD_StpTaxRef    AS DEC   NO-UNDO.
DEF VAR LD_StpTaxRefLC  AS DEC   NO-UNDO.
DEF VAR LI_PolSerNo     AS INT   NO-UNDO.
DEF VAR LL_Floating     AS LOG   NO-UNDO.
DEF VAR LD_FloatingRatio AS DEC  NO-UNDO.
DEF VAR LI_RoundMaxFC   AS INT   NO-UNDO.
DEF VAR LI_RoundMaxLC   AS INT   NO-UNDO.
DEF VAR LD_CRefPrem     AS DEC   NO-UNDO.
DEF VAR LD_TotalDisc    AS DEC   NO-UNDO.
DEF VAR LD_NewDate      AS DATE  NO-UNDO.
DEF VAR LD_MinRefPrem   AS DEC   NO-UNDO.
DEF VAR LI_NDays        AS INT   NO-UNDO.
DEF VAR LL_MinRefPrem   AS LOG   NO-UNDO.

DEF VAR LD_CanRefundLC  AS DEC   NO-UNDO.
DEF VAR LD_CVRate       AS DEC   NO-UNDO.
DEF VAR LI_CurRound     AS INT   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LD_AgtShareLC   AS DEC   NO-UNDO.
DEF VAR LD_AvgIntRate   AS DEC   NO-UNDO.
DEF VAR LD_AvgChgRate   AS DEC   NO-UNDO.

DEF VAR LC_Program      AS CHAR  NO-UNDO.
DEF VAR LI_SuspDays     AS INT   NO-UNDO.
DEF VAR LL_AgentWarning AS LOG   NO-UNDO.
DEF VAR LL_ShortPerDays AS LOG   NO-UNDO.
DEF VAR cMainPolicy AS CHAR NO-UNDO.

DEF VAR cPackageLog AS CHAR NO-UNDO.
DEF VAR LD_RefCost  AS DEC  NO-UNDO.

DEF VAR LL_ClaimsEntered AS LOG NO-UNDO.
DEF VAR LD_OldCancelDate AS DATE NO-UNDO.
DEF VAR LL_TPPROD AS LOG NO-UNDO.
DEF VAR lNoFixedStamps AS LOG NO-UNDO.

DEF VAR LD_RSKRATIO     AS DEC INIT 1     NO-UNDO.
/* FOR ALPSUBS VR*/
DEF VAR LD_FEES         AS DEC      NO-UNDO.
DEF VAR LD_ACQ          AS DEC      NO-UNDO.
DEF VAR LD_ALOC         AS DEC      NO-UNDO.
DEF VAR LD_RSK          AS DEC      NO-UNDO.
DEF VAR LD_Ratio        AS DEC      NO-UNDO.
DEF VAR LD_ALPFEES      AS DEC      NO-UNDO.
DEF VAR LD_ALPACQ       AS DEC      NO-UNDO.
DEF VAR LD_ALPALOC      AS DEC      NO-UNDO.
DEF VAR LD_ALPRSK       AS DEC      NO-UNDO.
DEF VAR LC_ACCKEY       AS CHAR     NO-UNDO.
DEF VAR LD_TOT_AMOUNT   AS DEC      NO-UNDO.
DEF VAR LD_CASHVALUE    AS DEC      NO-UNDO.
DEF VAR LL_UNITLNKD     AS LOG      NO-UNDO.
DEF VAR PC_LtrRef       AS CHAR     NO-UNDO.
DEF VAR ld_ApsAmt       AS DEC      NO-UNDO.
DEF VAR LD_refund        AS DEC      NO-UNDO.
DEF VAR LL_refund        AS LOG      NO-UNDO.
DEF VAR ld_date         AS DATE     NO-UNDO.
DEF VAR LC_LC           AS CHAR INIT "01" NO-UNDO.
DEF VAR LC_CC           AS CHAR INIT "02" NO-UNDO.
DEF VAR LD_AVAILABLE    AS DEC      NO-UNDO.
DEF VAR LC_unpref       AS CHAR     NO-UNDO.
DEF VAR li_unpserial    AS INT      NO-UNDO.
DEF VAR LL_Rfd_charges  AS LOG   NO-UNDO.
{INSUR\prod\alp\transactions\ALPTRN.I "NEW"}
{INSUR\prod\alp\transactions\ULPTRANS.I "NEW"}
DEFINE BUFFER B-UNPAID FOR UNPAID.
DEFINE BUFFER G-UNPAID FOR UNPAID.
DEFINE BUFFER A-UNPAID FOR UNPAID.
DEFINE BUFFER G-SUBFYL FOR SUBFYL.

DEF BUFFER UNPAPS           FOR UNPAID.
DEF BUFFER UNPPOL           FOR UNPAID.

DEF NEW SHARED TEMP-TABLE TT-ALPSUBS LIKE ALPSUBS.
{incl\RollBack.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME SUBFYL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SUBFYL B-POLCOM

/* Definitions for BROWSE SUBFYL-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-SUBFYL-BRW SUBFYL.Endors_No ~
(Entry(Integer(SUBFYL.Sub_Type) + 1, "New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation")) ~
SUBFYL.Is_Issued SUBFYL.Issued SUBFYL.Inception SUBFYL.Expiry 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUBFYL-BRW 
&Scoped-define QUERY-STRING-SUBFYL-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No ~
 AND SUBFYL.FC_Net <> 0 ~
 AND SUBFYL.Inception >= POLCOM.Inception NO-LOCK, ~
      EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo ~
  AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq NO-LOCK
&Scoped-define OPEN-QUERY-SUBFYL-BRW OPEN QUERY SUBFYL-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No ~
 AND SUBFYL.FC_Net <> 0 ~
 AND SUBFYL.Inception >= POLCOM.Inception NO-LOCK, ~
      EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo ~
  AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SUBFYL-BRW SUBFYL B-POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-SUBFYL-BRW SUBFYL
&Scoped-define SECOND-TABLE-IN-QUERY-SUBFYL-BRW B-POLCOM


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.OldSystem POLCOM.StpExempt POLCOM.Computation 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS RECT-67 B_Reports B_Help LD_Inception ~
LI_NCopy SUBFYL-BRW LD_RefCharges LD_Cost LC_Editor B_Done 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.OldSystem SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.FC_Charges ~
SUBFYL.LC_Charges SUBFYL.FC_Cost SUBFYL.LC_Cost SUBFYL.FC_Fixed ~
SUBFYL.LC_Fixed SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax ~
SUBFYL.LC_Tax POLCOM.StpExempt SUBFYL.FC_Total SUBFYL.LC_Total ~
POLCOM.Computation POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product ~
POLCOM.Inception POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception ~
POLCOM.Agt_Code SUBFYL.Com_Rate PRODSTR.Product PRODSTR.Str_No 
&Scoped-define DISPLAYED-TABLES POLCOM SUBFYL PRODSTR
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE SUBFYL
&Scoped-define THIRD-DISPLAYED-TABLE PRODSTR
&Scoped-Define DISPLAYED-OBJECTS LD_Inception FILL-IN-8 LI_NCopy LD_RefPrem ~
LD_RefCharges LD_Cost LD_RefTotal LC_Editor LC_CurShort LC_LocalCY LI_PIN ~
LC_PINName LC_Product LI_Insured LC_InsuredName LC_CurCode LC_AgtName ~
LC_Status LD_RefDiscount 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.FC_Charges ~
SUBFYL.LC_Charges SUBFYL.FC_Cost SUBFYL.LC_Cost SUBFYL.FC_Fixed ~
SUBFYL.LC_Fixed SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax ~
SUBFYL.LC_Tax SUBFYL.FC_Total SUBFYL.LC_Total SUBFYL.Com_Rate LC_Status 
&Scoped-define List-6 LL_FleetPolicy 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Cancel  NO-FOCUS
     LABEL "Cancel Policy":L 
     SIZE 25 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done  NO-FOCUS
     LABEL "Do Not Cancel":L 
     SIZE 17.2 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 78.2 BY 3.24 TOOLTIP "Cancellation Notes"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE dClaims AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total Claims" 
     VIEW-AS FILL-IN 
     SIZE 23.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FILL-IN-8 AS CHARACTER FORMAT "X(256)":U INITIAL " Subscriptions" 
     VIEW-AS FILL-IN 
     SIZE 20.8 BY 1.19
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 59.6 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 32 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurShort AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64.4 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LocalCY AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05 TOOLTIP "Local Currency"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 68.4 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 68.4 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "Selected Subscription Record Status"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_AgtShare AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Stp/Tax on Agent" 
      VIEW-AS TEXT 
     SIZE 21.8 BY .62 TOOLTIP "Agent's Share of Refunded Taxes"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_AvgComRate AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Avg. Com" 
      VIEW-AS TEXT 
     SIZE 10 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_CanRefund AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Refundable Taxes" 
     VIEW-AS FILL-IN 
     SIZE 21.8 BY 1 TOOLTIP "Refundable Stamps & Taxes"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_Cost AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Policy Cost" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1 TOOLTIP "Policy Cost"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Inception AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1 TOOLTIP "Cancellation Date"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_OurShare AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Stp/Tax on ..." 
      VIEW-AS TEXT 
     SIZE 21.8 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_RefCharges AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Refunded Charges" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1 TOOLTIP "Refunded Charges"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_RefDiscount AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Refunded Discount" 
      VIEW-AS TEXT 
     SIZE 21.8 BY .62 TOOLTIP "Refunded Charges"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_RefPrem AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Refunded Net Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1 TOOLTIP "Refund Premium"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_RefTotal AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Refund Total Premium" 
     VIEW-AS FILL-IN 
     SIZE 21.8 BY 1 TOOLTIP "Refund Total Premium"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE Ld_sop AS CHARACTER FORMAT " X(256)":U 
     LABEL "State of Portfolio" 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "State Of Portfolio"
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_TotalAgtCom AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Total Commissions Paid" 
      VIEW-AS TEXT 
     SIZE 21.8 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_FCRoundUp AS INTEGER FORMAT ">>,>>9":U INITIAL 0 
     LABEL "R" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Insured PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_NCopy AS INTEGER FORMAT ">9":U INITIAL 2 
     LABEL "#Copies" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Refund AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "on Agent's a/c", "1",
"on our Own a/c", "2"
     SIZE 20 BY 1.33 TOOLTIP "Refund Stamps & Taxes to Client"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-60
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 56.2 BY 1.81.

DEFINE RECTANGLE RECT-61
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 33.4 BY 1.76.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 57.4 BY 8.1.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 78.2 BY 3.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 15 BY 4.05.

DEFINE RECTANGLE RECT-85
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 15.4 BY 2.14.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 47.6 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Package AS LOGICAL INITIAL no 
     LABEL "Package" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_RefundTaxes AS LOGICAL INITIAL no 
     LABEL "Refund Stamps and Taxes" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.6 BY .62 TOOLTIP "Do we Refund Stamps and Taxes to Client?"
     FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY SUBFYL-BRW FOR 
      SUBFYL, 
      B-POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE SUBFYL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUBFYL-BRW MAIN-WIN _STRUCTURED
  QUERY SUBFYL-BRW NO-LOCK DISPLAY
      SUBFYL.Endors_No COLUMN-LABEL "End/Recpt" FORMAT ">>>>>>>>":U
            COLUMN-FGCOLOR 4
      (Entry(Integer(SUBFYL.Sub_Type) + 1, "New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation")) COLUMN-LABEL "Record Type" FORMAT "X(15)":U
            WIDTH 14.8 COLUMN-FGCOLOR 4
      SUBFYL.Is_Issued FORMAT "yes/no":U
      SUBFYL.Issued FORMAT "99/99/9999":U
      SUBFYL.Inception COLUMN-LABEL "  Inception" FORMAT "99/99/9999":U
      SUBFYL.Expiry COLUMN-LABEL "Expiry date" FORMAT "99/99/9999":U
            WIDTH 13.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 78.2 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 FIT-LAST-COLUMN TOOLTIP "Policy Subscriptions Record".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Cancel AT ROW 6.33 COL 24.6 HELP
          "Create Amendment"
     POLCOM.Rec_Type AT ROW 1.29 COL 90.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.2 BY 3.62 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     LL_Package AT ROW 3.19 COL 73
     LL_FleetPolicy AT ROW 3.91 COL 23.8 HELP
          "Fleet Policy?"
     POLCOM.Src_of_Bus AT ROW 4.62 COL 2.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.2 BY 1.43 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     dClaims AT ROW 4.91 COL 54.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     POLCOM.OldSystem AT ROW 5.29 COL 107
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .62 TOOLTIP "Active if Record is from Old System"
          FGCOLOR 3 FONT 4
     B_Reports AT ROW 6.24 COL 49.8 HELP
          "Generate Reports"
     B_Help AT ROW 6.24 COL 55.4 HELP
          "Get Help on R/I Cessions"
     LD_Inception AT ROW 6.43 COL 86 COLON-ALIGNED HELP
          "Enter Cancellation Effective date" AUTO-RETURN 
     LL_RefundTaxes AT ROW 6.43 COL 107 HELP
          "Do we Refund Stamps & Taxes to Client?"
     FILL-IN-8 AT ROW 6.57 COL 1.8 NO-LABEL
     LC_Refund AT ROW 7.19 COL 115.2 NO-LABEL
     LI_NCopy AT ROW 7.52 COL 90.8 COLON-ALIGNED HELP
          "# of Copies" DEBLANK  AUTO-RETURN 
     SUBFYL-BRW AT ROW 7.91 COL 1.6 HELP
          "Policy Subscription Records"
     LD_RefPrem AT ROW 8.62 COL 113 COLON-ALIGNED
     LD_RefCharges AT ROW 9.71 COL 113 COLON-ALIGNED
     LI_FCRoundUp AT ROW 10.81 COL 86 COLON-ALIGNED HELP
          "Round UP Foreign C/Y to" DEBLANK  AUTO-RETURN 
     LD_Cost AT ROW 10.81 COL 113 COLON-ALIGNED
     LD_CanRefund AT ROW 11.86 COL 113 COLON-ALIGNED
     LD_RefTotal AT ROW 12.91 COL 113 COLON-ALIGNED
     LC_Editor AT ROW 14.19 COL 1.6 NO-LABEL
     LC_CurShort AT ROW 14.19 COL 89.4 COLON-ALIGNED NO-LABEL
     LC_LocalCY AT ROW 14.19 COL 113 COLON-ALIGNED NO-LABEL
     SUBFYL.FC_Net AT ROW 15.29 COL 89.4 COLON-ALIGNED
          LABEL "Net"
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1 TOOLTIP "Net Premium in Policy C/Y"
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.LC_Net AT ROW 15.29 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1 TOOLTIP "Net Premium in Policy C/Y"
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.FC_Charges AT ROW 16.33 COL 89.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.LC_Charges AT ROW 16.33 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.FC_Cost AT ROW 17.38 COL 89.4 COLON-ALIGNED
          LABEL "Cost"
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.LC_Cost AT ROW 17.38 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.FC_Fixed AT ROW 18.43 COL 89.4 COLON-ALIGNED
          LABEL "Fixed"
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 137.6 BY 22.05
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     SUBFYL.LC_Fixed AT ROW 18.43 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     B_Done AT ROW 6.33 COL 61.4 HELP
          "Cancel Amendment Creation"
     SUBFYL.FC_Stamps AT ROW 19.48 COL 89.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.LC_Stamps AT ROW 19.48 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.FC_Tax AT ROW 20.57 COL 89.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.LC_Tax AT ROW 20.57 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.StpExempt AT ROW 21.48 COL 2.4
          VIEW-AS TOGGLE-BOX
          SIZE 18.4 BY .62
          FGCOLOR 4 FONT 4
     SUBFYL.FC_Total AT ROW 21.67 COL 89.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 12 FGCOLOR 15 
     SUBFYL.LC_Total AT ROW 21.67 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1 TOOLTIP "Total Premium in Local C/Y"
          BGCOLOR 12 FGCOLOR 15 
     POLCOM.Computation AT ROW 22.14 COL 2.4
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .62
          FGCOLOR 4 FONT 4
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 20.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 114.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Policy No" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 128.6 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.81 COL 9.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.81 COL 20.8 NO-LABEL
     POLCOM.Inception AT ROW 1.81 COL 121 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.48 COL 9.4 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 24.8 NO-LABEL
     POLCOM.Expiry AT ROW 2.48 COL 121 COLON-ALIGNED
          LABEL "Expiry"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 3.19 COL 9.4 COLON-ALIGNED
     POLCOM.Endors_No AT ROW 3.71 COL 121 COLON-ALIGNED
          LABEL "No" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Latest Endorsement no"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 4.38 COL 121 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 137.6 BY 22.05
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Agt_Code AT ROW 17.57 COL 7.8 COLON-ALIGNED
          LABEL "Agent" FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 10 BY .62
          BGCOLOR 1 FGCOLOR 14 
     LC_AgtName AT ROW 17.57 COL 20.2 NO-LABEL
     SUBFYL.Com_Rate AT ROW 18.24 COL 7.8 COLON-ALIGNED
          LABEL "Com" FORMAT " >9.99 %"
           VIEW-AS TEXT 
          SIZE 10 BY .62
          BGCOLOR 1 FGCOLOR 14 
     Ld_sop AT ROW 18.29 COL 37.4
     PRODSTR.Product AT ROW 19.05 COL 7.8 COLON-ALIGNED
          LABEL "Str" FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 27.4 BY .62
          FGCOLOR 7 
     PRODSTR.Str_No AT ROW 19.05 COL 35 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6 BY .62
          FGCOLOR 7 
     LC_Status AT ROW 19.24 COL 48.6
     LD_RefDiscount AT ROW 20.14 COL 55.2 COLON-ALIGNED
     LD_AvgComRate AT ROW 20.71 COL 12.6 COLON-ALIGNED
     LD_TotalAgtCom AT ROW 20.81 COL 55.2 COLON-ALIGNED
     LD_AgtShare AT ROW 21.48 COL 55.2 COLON-ALIGNED
     LD_OurShare AT ROW 22.14 COL 55.2 COLON-ALIGNED
     " Endorsement" VIEW-AS TEXT
          SIZE 13.8 BY .62 AT ROW 3.14 COL 106
          FONT 4
     " Source" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 3.86 COL 2.8
          FONT 4
     " Cancellation" VIEW-AS TEXT
          SIZE 17.8 BY .95 AT ROW 5.43 COL 82
          FGCOLOR 4 FONT 23
     RECT-60 AT ROW 6 COL 23.6
     RECT-70 AT ROW 19.95 COL 1.6
     RECT-84 AT ROW 1.14 COL 89.8
     RECT-61 AT ROW 3.43 COL 104.4
     RECT-85 AT ROW 4.14 COL 1.6
     RECT-67 AT ROW 6 COL 80.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 137.6 BY 22.05
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: B-PRODUCT B "?" ? ims PRODUCT
      TABLE: B-SUBFYL B "?" ? ims SUBFYL
      TABLE: C-POLCOM B "?" ? ims POLCOM
      TABLE: S-SUBFYL B "?" ? ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Life Policy Cancellation"
         COLUMN             = 17.4
         ROW                = 3
         HEIGHT             = 22.05
         WIDTH              = 137.6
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
   FRAME-NAME                                                           */
/* BROWSE-TAB SUBFYL-BRW LI_NCopy MAIN-FRAME */
/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR BUTTON Bn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLCANCEL-MAIN".

/* SETTINGS FOR FILL-IN SUBFYL.Com_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN dClaims IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       dClaims:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Charges IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Cost IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Fixed IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Net IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Tax IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Total IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN FILL-IN-8 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Charges IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Cost IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurShort IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Editor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.LC_Fixed IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_LocalCY IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Net IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RADIO-SET LC_Refund IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Refund:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.LC_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 5                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Tax IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Total IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_AgtShare IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_AgtShare:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_AvgComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_AvgComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_CanRefund IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CanRefund:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_OurShare IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_OurShare:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_RefDiscount IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_RefPrem IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_RefTotal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Ld_sop IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       Ld_sop:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_TotalAgtCom IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_TotalAgtCom:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_FCRoundUp IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_FCRoundUp:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Package IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Package:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_RefundTaxes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_RefundTaxes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODSTR.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-60 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-61 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-84 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-85 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODSTR.Str_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUBFYL-BRW
/* Query rebuild information for BROWSE SUBFYL-BRW
     _TblList          = "ims.SUBFYL,ims.B-POLCOM WHERE ims.SUBFYL  ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "SUBFYL.Product = POLCOM.Product
 AND SUBFYL.Policy_No = POLCOM.Policy_No
 AND SUBFYL.FC_Net <> 0
 AND SUBFYL.Inception >= POLCOM.Inception"
     _JoinCode[2]      = "B-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo
  AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq"
     _FldNameList[1]   > ims.SUBFYL.Endors_No
"SUBFYL.Endors_No" "End/Recpt" ">>>>>>>>" "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > "_<CALC>"
"(Entry(Integer(SUBFYL.Sub_Type) + 1, ""New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation""))" "Record Type" "X(15)" ? ? 4 ? ? ? ? no ? no no "14.8" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[3]   = ims.SUBFYL.Is_Issued
     _FldNameList[4]   = ims.SUBFYL.Issued
     _FldNameList[5]   > ims.SUBFYL.Inception
"SUBFYL.Inception" "  Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[6]   > ims.SUBFYL.Expiry
"SUBFYL.Expiry" "Expiry date" ? "date" ? ? ? ? ? ? no ? no no "13.6" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is NOT OPENED
*/  /* BROWSE SUBFYL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Life Policy Cancellation */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON END-ERROR OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel MAIN-WIN
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Cancel Policy */
DO:
    RUN UTIL\INPDate.W("Letter Date","Enter Letter Date","99/99/9999",
                       "Please Enter Cancellation Letter Date.",
                        INPUT-OUTPUT Ld_date).
    RUN CancelPolicy.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Do Not Cancel */
DO:                
   IF LL_TPPROD THEN DO:
      FIND CURRENT POLCOM NO-ERROR.
      IF AVAILABLE POLCOM THEN DO:
         ASSIGN POLCOM.SRC_OF_BUS = "1".
      END.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN PrintCancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Computation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Computation MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Computation IN FRAME MAIN-FRAME /* Tax Exempt */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dClaims
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dClaims MAIN-WIN
ON LEAVE OF dClaims IN FRAME MAIN-FRAME /* Total Claims */
DO:
   ASSIGN dClaims
          LL_ClaimsEntered = yes.
   APPLY "ENTRY" TO LD_Inception.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Refund
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Refund MAIN-WIN
ON VALUE-CHANGED OF LC_Refund IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Refund
          LL_AgentWarning = (LC_Refund = "1").
   RUN SetTaxRefund.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CanRefund
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CanRefund MAIN-WIN
ON LEAVE OF LD_CanRefund IN FRAME MAIN-FRAME /* Refundable Taxes */
DO:
  DEF VAR LD_Chrg   AS DEC  NO-UNDO.
  
  ASSIGN LD_RefCharges.
  IF LD_RefCharges > 0 THEN DO:
     MESSAGE "Refund Charges Cannot be Positive!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN.
  END.
  IF (ABSOLUTE(LD_RefCharges) - LD_TotalCharges) > 1 THEN DO:
     IF PRODUCT.Long_Term THEN DO:     
        MESSAGE "Refunded Charges:" LD_RefCharges "is Greater than" SKIP
                "Total Issued Charges:" LD_TotalCharges SKIP(1)
                "Invalid Refunded Charges Amount!" SKIP(1)
                "   THIS IS JUST A WARNING"
           VIEW-AS ALERT-BOX WARNING.
     END.
     ELSE DO:
        MESSAGE "Refunded Charges:" LD_RefCharges "is Greater than" SKIP
                "Total Issued Charges:" LD_TotalCharges SKIP(1)
                "Invalid Refunded Charges Amount!"
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
  END.
  IF LD_RefPrem <> 0 THEN DO:
     ASSIGN LD_Chrg = ROUND(LD_RefPrem * POLCOM.ChargesPct / 100,2).
     IF ABSOLUTE(LD_RefCharges) > ABSOLUTE(LD_Chrg) THEN DO:
        MESSAGE "You're Refunding More Charges than you should" SKIP(1)
                "           This is just a Warning." SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
     END.
  END.
  RUN ComputeRefund.
  RUN DisplayPremium.
  IF LD_RefPrem = 0 AND
     LD_RefCharges <> 0 THEN DO:
     MESSAGE "No Commission will be Refunded from Agent," SKIP
             "since Refunded Net Premium is Nil!" SKIP(1)
             "         This is Just a WARNING."
        VIEW-AS ALERT-BOX WARNING.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Cost
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Cost MAIN-WIN
ON LEAVE OF LD_Cost IN FRAME MAIN-FRAME /* Policy Cost */
DO:
  ASSIGN LD_RefPrem
         LD_RefCharges
         LD_Cost
         LL_AgentWarning = no.
  IF LD_Cost < 0 THEN DO:
     MESSAGE "Policy Cost Cannot be Refunded!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

  IF LD_Cost > LD_CostFC THEN DO:
     MESSAGE "Policy Cost is > than Cost on New Business:"
             LC_CurShort LD_CostFC SKIP(1)
        VIEW-AS ALERT-BOX WARNING.
  END.
  IF LD_Cost < LD_CostFC THEN DO:
     IF NOT LL_3UWMember THEN 
        MESSAGE "Policy Cost is < than Cost on New Business:"
                LC_CurShort LD_CostFC SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
  END.
  IF LD_Cost = 0 THEN DO:
     IF NOT LL_3UWMember THEN 
        MESSAGE "               ATTENTION!" SKIP(1)
                "You've Decided Not to Take Policy Cost!" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
  END.
  RUN ComputeRefund.
  RUN DisplayPremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Inception
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Inception MAIN-WIN
ON ENTRY OF LD_Inception IN FRAME MAIN-FRAME /* Date */
DO:
   RUN DisplayPremium.
   DISABLE Bn_Cancel WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Inception MAIN-WIN
ON LEAVE OF LD_Inception IN FRAME MAIN-FRAME /* Date */
DO:
  DEF VAR nDays         AS INT      NO-UNDO.

  ASSIGN LD_Inception NO-ERROR.
  IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
  DISPLAY LD_Inception WITH FRAME MAIN-FRAME.
  IF LD_OldCancelDate <> LD_Inception THEN 
     LL_ClaimsEntered = no.
  ASSIGN LD_Cost = (IF POLCOM.Src_of_Bus = "0" THEN LD_CostFC ELSE 0).
  IF LD_Inception = ? OR
     LD_Inception < LD_MinInception OR
     LD_Inception > LD_MaxInception THEN DO:
     IF LD_Inception <> ? THEN
        MESSAGE "Invalid Inception Date!" SKIP(1)
                "Acceptable Range: " + STRING(LD_MinInception, "99/99/9999") +
                " - " + STRING(LD_MaxInception, "99/99/9999")
           VIEW-AS ALERT-BOX ERROR.
     RETURN.    
  END.
  
  RUN CheckSuspension.
  IF RETURN-VALUE <> "" THEN RETURN.

  RUN CheckPackage.
  IF RETURN-VALUE <> "" THEN RETURN.

  IF GC_CoDir = "Medgulf" THEN DO:
     IF PRODUCT.Category = "H" THEN DO:
        ENABLE dClaims WITH FRAME MAIN-FRAME.
        IF NOT LL_ClaimsEntered OR
           LD_OldCancelDate <> LD_Inception THEN DO:
           ASSIGN LD_OldCancelDate = LD_Inception
                  dClaims = 0.
           DISPLAY dClaims WITH FRAME MAIN-FRAME.
           MESSAGE "ATTENTION!" GC_UserID SKIP(1)
                   "Please Enter the Total Incurred Claims During this Policy Period." SKIP(1)
                   "This is a TEMPORARY Requirement Until Claims Data is Available!" SKIP(1)
              VIEW-AS ALERT-BOX WARNING.
           APPLY "ENTRY" TO dClaims.
           RETURN NO-APPLY.
        END.
     END.
  END.
  
  /*
  IF PRODUCT.Long_Term AND
     DAY(LD_Inception) <> DAY(POLCOM.Inception) THEN DO:
     MESSAGE "Invalid Inception Date!" SKIP(1)
             "Must have the same Original Inception Day!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN.
  END. */
  ASSIGN LL_MinRefPrem = no
         LC_Editor = (IF LI_SuspDays > 0
                         THEN ("Policy was SUSPENDED for: " + TRIM(STRING(LI_SuspDays, ">,>>9")) + " days." + chr(10))
                         ELSE "") +
                     "- Minimum  Cancellation date: " + STRING(LD_MinInception, "99/99/9999") + CRLF + 
                     "- Maximum Cancellation date: " + STRING(LD_MaxInception, "99/99/9999").
  IF LL_Floating THEN DO:
     ASSIGN LD_RefPrem      = 0
            LD_TotalIssued  = 0
            LD_TotalCharges = 0
            LD_PosIssued = POLCOM.Issued.
     RUN lib\GetCYRat.p (LD_PosIssued, POLCOM.Cur_Code, OUTPUT LD_CVRate).
     IF RETURN-VALUE = "ERROR" THEN LD_CVRate = LD_PolCurRate.

     FIND B-SUBFYL WHERE B-SUBFYL.Product   = POLCOM.Product
                      AND B-SUBFYL.Policy_No = POLCOM.Policy_No
                      AND B-SUBFYL.Endors_No = 0
                      AND SUBFYL.Sub_Type    = "0" NO-LOCK NO-ERROR.
     IF AVAILABLE B-SUBFYL THEN DO:
        ASSIGN LD_RefPrem      = - ROUND(B-SUBFYL.FC_Net * LD_FloatingRatio,LI_CurRound)
               LD_TotalIssued  = B-SUBFYL.FC_Net
               LD_TotalCharges = B-SUBFYL.FC_Charges 
               LD_PosIssued    = B-SUBFYL.Issued
               LC_Editor = "A T T E N T I O N!  " + 
                        "Cancellation of a Floating Policy Issued on: " + STRING(POLCOM.Issued, "99/99/9999") + CRLF + 
                        "Last Issued Certificate Inception: " + STRING((LD_MaxInception - 1), "99/99/9999") + CRLF +
                        "Unused Ratio: " + TRIM(STRING(LD_FloatingRatio * 100, ">>9.99%")) + CRLF +
                        "Maximum Refund: " + TRIM(STRING(ABSOLUTE(LD_RefPrem),"->>>,>>>,>>>,>>9.99<")) + " " + LC_CurShort.
     END.
  END.
  ELSE DO:
       ASSIGN LL_Work = yes
              LD_NewDate = LD_Inception.
       IF GC_CoDir = "MedGulf" THEN DO:
          LL_Work = (LOOKUP(POLCOM.Product, "MDL,MDF") > 0).
       END.        
       IF LL_Work AND
          (POLCOM.Src_of_Bus = "0") AND
          ((PRODUCT.Long_Term AND
           INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) = 0) OR
          POLCOM.Pay_Frq = "S" OR
          (NOT PRODUCT.Long_Term AND
           NOT PRODUCT.WholePeriod AND
           PRODUCT.Category <> "M")) THEN DO:
          ASSIGN LI_NDays = (LD_Inception - POLCOM.Inception)
                 LI_Work  = LI_NDays
                 LL_MinRefPrem = no
                 LD_NewDate = LD_Inception
                 LC_Editor = LC_Editor + CRLF +
                             "- No Penalty is Applied.".

          RUN lib\ShortPer.p (PRODSTR.Product, PRODSTR.Str_No, yes, INPUT-OUTPUT LI_Work).
          IF LI_Work <> LI_NDays AND
             NOT LL_ShortPerDays THEN DO:
             ASSIGN nDays   = POLCOM.Expiry - LD_Inception. /* 365 */
             IF POLCOM.Pay_Frq <> "S" AND
                PRODUCT.LONG_Term THEN DO:
                ASSIGN nDays = POLCOM.Next_Premium - LD_Inception. /* 365 */
             END.
             ASSIGN /* nDays   = POLCOM.Expiry - LD_Inception */
                    LI_Work = ROUND(DECIMAL(nDays * (100 - LI_Work) / 100) + .49, 0)
                 /* LI_Work = MAXIMUM(POLCOM.Expiry - POLCOM.Inception - LI_Work, 0) */
                    LI_Work = LI_Work + LI_NDays.
          END.
          IF LI_Work <> LI_NDays THEN DO:
             ASSIGN LD_NewDate = POLCOM.Inception + (365 - LI_Work)
                    LD_NewDate = MINIMUM(LD_NewDate, LD_MaxInception).
             
/*              MESSAGE "Cancelling after:" LI_NDays "Days" SKIP                      */
/*                      "Penalty - Adding:" LI_Work "Days to Policy Inception" SKIP   */
/*                      "= Cancellation as at:" STRING(LD_NewDate, "99/99/9999") SKIP */
/*                      ld_inception ld_maxinception.                                 */
             
             IF LD_NewDate > LD_Inception AND
                LD_NewDate <= LD_MaxInception THEN DO:
                RUN insur\KclPrem.p(BUFFER POLCOM, BUFFER PRODUCT, LD_NewDate,
                                    OUTPUT LD_MinRefPrem, 
                                    OUTPUT LD_TotalIssued, 
                                    OUTPUT LD_TotalCharges, 
                                    OUTPUT LD_TotalDisc, 
                                    OUTPUT LD_PosIssued,
                                    OUTPUT LD_CVRate).

                IF LD_CVRate = ? THEN DO:
                   RUN lib\GetCYRat.p (LD_Inception, POLCOM.Cur_Code, OUTPUT LD_CVRate).
                END.
                ASSIGN LL_MinRefPrem = yes
                       LC_Editor = "A T T E N T I O N!   The Applicable Short Period Cancellation Rule Requires" + CRLF + 
                                   "  a Maximum Refund of: " + TRIM(STRING(ABSOLUTE(LD_MinRefPrem),"->>>,>>>,>>>,>>9.99<")) + " " + LC_CurShort + "," + CRLF +
                                   "  by Simulating a Cancellation date of: " + STRING(LD_NewDate, "99/99/9999") + CRLF +
                                   "  with a " + TRIM(STRING((365 - LI_Work),">>>>9")) + " days Penalty.".
             END.
          END.
       END.

       LD_RefPrem = LD_MinRefPrem.
       IF (LL_3UWMember OR
           (GC_Codir = "Medgulf" AND PRODUCT.Category = "H") OR
           LI_Work = LI_NDays) THEN DO:
          RUN insur\KclPrem.p(BUFFER POLCOM, BUFFER PRODUCT, LD_Inception,
                         OUTPUT LD_RefPrem, 
                         OUTPUT LD_TotalIssued, 
                         OUTPUT LD_TotalCharges, 
                         OUTPUT LD_TotalDisc, 
                         OUTPUT LD_PosIssued,
                         OUTPUT LD_CVRate).
          IF LD_CVRate = ? THEN DO:
             RUN lib\GetCYRat.p (LD_Inception, POLCOM.Cur_Code, OUTPUT LD_CVRate).
          END.
       END.
  END.
  IF GC_CoDir = "MedGulf" AND
     PRODUCT.Category = "H" THEN DO:
     RUN RefundCost (OUTPUT LD_RefCost).
  END.
  ASSIGN LD_RefCharges  = ROUND((LD_RefPrem * POLCOM.ChargesPct / 100) - LD_RefCost, LI_CurRound)
         LD_RefDiscount = LD_TotalDisc
         LD_RefPrem:SENSITIVE = (LL_3UWMember OR GL_Develop OR
                                 (PRODUCT.Category = "H") OR
                                 (PRODUCT.Category = "L" AND POLCOM.OldSystem))
         LD_CRefPrem = LD_RefPrem. /* Save Computed Refund Premium */
  DISPLAY LD_RefPrem LD_RefDiscount LC_Editor WITH FRAME MAIN-FRAME.

  RUN GetCommissions.
  RUN ComputeRefund.
  RUN DisplayPremium.
  RUN GETSOP.
  ENABLE Bn_Cancel WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_RefCharges
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_RefCharges MAIN-WIN
ON LEAVE OF LD_RefCharges IN FRAME MAIN-FRAME /* Refunded Charges */
DO:
  DEF VAR LD_Chrg     AS DEC  NO-UNDO.
  DEF VAR LD_FixedRef AS DEC  NO-UNDO.
  
  ASSIGN LD_RefCharges
         LL_AgentWarning = no
         LD_FixedRef = (IF LL_StpExempt 
                           THEN 0 
                           ELSE ROUND((LI_NCopy * LD_1CopyLC) / LD_PolCurRate,LI_CurRound)).
  IF LD_RefCharges > 0 THEN DO:
     MESSAGE "Refund Charges Cannot be Positive!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN.
  END.
  IF (ABSOLUTE(LD_RefCharges) - (LD_TotalCharges + LD_FixedRef)) > 1 THEN DO:
     IF PRODUCT.Long_Term THEN DO:     
        MESSAGE "Refunded Charges:" LD_RefCharges "is Greater than" SKIP
                "Total Issued Charges:" LD_TotalCharges SKIP(1)
                "Invalid Refunded Charges Amount!" SKIP(1)
                "   THIS IS JUST A WARNING"
           VIEW-AS ALERT-BOX WARNING.
     END.
     ELSE DO:
        MESSAGE "Refunded Charges:" LD_RefCharges "is Greater than" SKIP
                "Total Issued Charges:" LD_TotalCharges SKIP(1)
                "Invalid Refunded Charges Amount!"
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
  END.
  IF LD_RefPrem <> 0 THEN DO:
     ASSIGN LD_Chrg = ROUND(ROUND(LD_RefPrem * LD_AvgChgRate / 100,LI_CurRound) - LD_FixedRef, LI_CurRound).
     IF ABSOLUTE(LD_RefCharges) > ABSOLUTE(LD_Chrg) THEN DO:
        MESSAGE "You're Refunding More Charges than you should." SKIP
                "Maximum Charges Refund:" TRIM(STRING(ABSOLUTE(LD_Chrg),">>>,>>>,>>>,>>9.99<")) SKIP(1)
                "           This is just a Warning." SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
     END.
  END.
  RUN ComputeRefund.
  RUN DisplayPremium.
  IF LD_RefPrem = 0 AND
     LD_RefCharges <> 0 THEN DO:
     MESSAGE "No Commission will be Refunded from Agent," SKIP
             "since Refunded Net Premium is Nil!" SKIP(1)
             "         This is Just a WARNING."
        VIEW-AS ALERT-BOX WARNING.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_RefDiscount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_RefDiscount MAIN-WIN
ON LEAVE OF LD_RefDiscount IN FRAME MAIN-FRAME /* Refunded Discount */
DO:
  DEF VAR LD_Chrg   AS DEC  NO-UNDO.
  
  ASSIGN LD_RefCharges.
  IF LD_RefCharges > 0 THEN DO:
     MESSAGE "Refund Charges Cannot be Positive!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN.
  END.
  IF (ABSOLUTE(LD_RefCharges) - LD_TotalCharges) > 1 THEN DO:
     IF PRODUCT.Long_Term THEN DO:     
        MESSAGE "Refunded Charges:" LD_RefCharges "is Greater than" SKIP
                "Total Issued Charges:" LD_TotalCharges SKIP(1)
                "Invalid Refunded Charges Amount!" SKIP(1)
                "   THIS IS JUST A WARNING"
           VIEW-AS ALERT-BOX WARNING.
     END.
     ELSE DO:
        MESSAGE "Refunded Charges:" LD_RefCharges "is Greater than" SKIP
                "Total Issued Charges:" LD_TotalCharges SKIP(1)
                "Invalid Refunded Charges Amount!"
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
  END.
  IF LD_RefPrem <> 0 THEN DO:
     ASSIGN LD_Chrg = ROUND(LD_RefPrem * POLCOM.ChargesPct / 100,2).
     IF ABSOLUTE(LD_RefCharges) > ABSOLUTE(LD_Chrg) THEN DO:
        MESSAGE "You're Refunding More Charges than you should" SKIP(1)
                "           This is just a Warning." SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
     END.
  END.
  RUN ComputeRefund.
  RUN DisplayPremium.
  IF LD_RefPrem = 0 AND
     LD_RefCharges <> 0 THEN DO:
     MESSAGE "No Commission will be Refunded from Agent," SKIP
             "since Refunded Net Premium is Nil!" SKIP(1)
             "         This is Just a WARNING."
        VIEW-AS ALERT-BOX WARNING.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_RefPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_RefPrem MAIN-WIN
ON LEAVE OF LD_RefPrem IN FRAME MAIN-FRAME /* Refunded Net Premium */
DO:
  DEF VAR LL_ByPass   AS LOG NO-UNDO.
  ASSIGN LD_RefPrem
         LD_RefCharges
         LL_ByPass = no
         LL_AgentWarning = yes.
  IF LD_Inception = POLCOM.Expiry AND
     LD_RefPrem < 0 THEN DO:
     MESSAGE "Refund Net Premium:" LD_RefPrem "is Invalid," SKIP
             "Since Cancellation Date = Expiry Date!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF LD_RefPrem > 0 THEN DO:
     MESSAGE "Refund Net Premium:" LD_RefPrem "is Supposed to be Negative!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF LD_CRefPrem > LD_RefPrem THEN DO:
     IF POLCOM.OldSystem THEN DO:
        LL_Work = no.
        MESSAGE "        A T T E N T I O N !" SKIP(1)
                "You're Refunding more than you Should!" SKIP(1)
                "Maximum Refund Premium:" LD_CRefPrem SKIP(1)
                "        Sure you want to Proceed?"
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN NO-APPLY.
        LL_ByPass = yes.
     END.
     ELSE DO:
        MESSAGE "You're Refunding more than you Should!" SKIP(1)
                "Maximum Refund Premium:" LD_CRefPrem SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
  END.

  ASSIGN LD_RefCharges = ROUND((LD_RefPrem * POLCOM.ChargesPct / 100) - LD_RefCost, LI_CurRound).
  RUN ComputeRefund.
  RUN DisplayPremium.
  /* MESSAGE ABSOLUTE(LD_RefPrem)  LD_TotalIssued. */
  IF (ABSOLUTE(LD_RefPrem) - LD_TotalIssued) > 0 THEN DO:
     IF PRODUCT.Long_Term and no THEN DO:
        MESSAGE "Refund Net Premium:" LD_RefPrem "is Greater than" SKIP
                "Total Issued Premiums:" LD_TotalIssued SKIP(1)
                "Invalid Refund Premium!" SKIP(1)
                "    THIS IS JUST A WARNING"
           VIEW-AS ALERT-BOX WARNING.
     END.
     ELSE DO:
        IF GC_CoDir = "Medgulf" AND
           POLCOM.Product = "XTL" AND
           POLCOM.OldSystem THEN DO:
           LL_Work = no.
           MESSAGE "A T T E N T I O N !" GC_UserID SKIP(1)
                   "You're Refunding Net Premium More than you Should!" SKIP(1)
                   "Since this is an Expatriate OLD Policy where" SKIP
                   "the PA Premium used to be Separate, you are" SKIP
                   "Allowed to Refund More Just in this Case!" SKIP
                   "Please Make sure this is the Reason Why" SKIP
                   "You are REFUNDING More Premium than Required!" SKIP(1)
                   "        Sure you want to Proceed?"
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm..."
            UPDATE LL_Work.
           IF NOT LL_Work THEN RETURN NO-APPLY.
        END.
        ELSE DO:
           IF NOT LL_ByPass THEN DO:
              MESSAGE "Refund Net Premium:" LD_RefPrem "is Greater than" SKIP
                      "Total Issued Premiums:" LD_TotalIssued SKIP(1)
                      "Invalid Refund Premium!"
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
        
   END.
        END.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_FCRoundUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FCRoundUp MAIN-WIN
ON LEAVE OF LI_FCRoundUp IN FRAME MAIN-FRAME /* R */
DO:
   ASSIGN {&SELF-NAME}
          LI_RoundUp = {&SELF-NAME}
          LI_Work = (IF POLCOM.Cur_Code = "01" THEN LI_RoundMaxLC ELSE LI_RoundMaxFC).
   IF LI_RoundUP > LI_Work THEN DO:
      MESSAGE "Maximum Allowed Rounding Up:" STRING(LI_Work,">>,>>9") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN LI_FCRoundUP = LI_Work.
      DISPLAY LI_FCRoundUp WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   RUN ComputeRefund.
   RUN DisplayPremium. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NCopy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NCopy MAIN-WIN
ON LEAVE OF LI_NCopy IN FRAME MAIN-FRAME /* #Copies */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < 2 THEN DO:
      MESSAGE "Minimum #Copies is 2" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} > 9 THEN DO:
      MESSAGE "Hey, Wathc it. #Copies might be Wrong!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   RUN ComputeRefund.
   RUN DisplayPremium. 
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


&Scoped-define SELF-NAME LL_Package
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Package MAIN-WIN
ON VALUE-CHANGED OF LL_Package IN FRAME MAIN-FRAME /* Package */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_RefundTaxes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_RefundTaxes MAIN-WIN
ON VALUE-CHANGED OF LL_RefundTaxes IN FRAME MAIN-FRAME /* Refund Stamps and Taxes */
DO:
   ASSIGN LL_RefundTaxes.
   RUN SetTaxRefund.
   LD_RefTotal = LD_TotalFirst + LD_StpTaxRef.
   RUN DisplayPremium.          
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


&Scoped-define SELF-NAME RECT-67
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RECT-67 MAIN-WIN
ON MOUSE-SELECT-CLICK OF RECT-67 IN FRAME MAIN-FRAME
DO:
   RUN DisplayPremium. 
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


&Scoped-define SELF-NAME POLCOM.StpExempt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.StpExempt MAIN-WIN
ON VALUE-CHANGED OF POLCOM.StpExempt IN FRAME MAIN-FRAME /* Stamps Exempt */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SUBFYL-BRW
&Scoped-define SELF-NAME SUBFYL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBFYL-BRW MAIN-WIN
ON ENTRY OF SUBFYL-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-SUBFYL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBFYL-BRW MAIN-WIN
ON VALUE-CHANGED OF SUBFYL-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-SUBFYL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */



ON ENTRY OF LD_RefPrem, LD_Cost, LD_RefCharges DO:
   RUN DisplayPremium.
END.

{INCL\SRC_OF_BUS.I POLCOM.PRODUCT}
{insur\IfMFPReturn.i}

IF LL_TPPROD THEN DO:
   FIND CURRENT POLCOM NO-ERROR.
   ASSIGN POLCOM.SRC_OF_BUS = "0". 
END.

RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CancelPolicy MAIN-WIN 
PROCEDURE CancelPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NewSerNo     AS INT   NO-UNDO.
DEF VAR LR_SourceRec    AS RECID NO-UNDO.
DEF VAR LI_PolSeq       AS INT   NO-UNDO.


DO WITH FRAME MAIN-FRAME:
    ASSIGN LD_Inception
           LD_RefPrem
           LD_RefCharges
           LD_Cost
           LR_SourceRec = RECID(POLCOM).
    IF LD_RefPrem > 0 THEN DO:
       MESSAGE "Refund Premium Cannot be Positive!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       APPLY "ENTRY" TO LD_RefPrem.
       RETURN "ERROR".
    END.
    IF LD_RefCharges > 0 THEN DO:
       MESSAGE "Refund Premium Cannot be Positive!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       APPLY "ENTRY" TO LD_RefPrem.
       RETURN "ERROR".
    END.
    IF LD_Cost < 0 THEN DO:
       MESSAGE "Policy Cost Cannot be Negative!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       APPLY "ENTRY" TO LD_Cost.
       RETURN "ERROR".
    END.
    RUN GETSOP.
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    IF PRODUCT.Category <> "M" THEN DO:
       IF LD_Inception < POLCOM.Inception OR
          LD_Inception > LD_MaxInception THEN DO:
          MESSAGE "Invalid Inception Date!" SKIP(1)
                  "Acceptable Range: " + STRING(POLCOM.Inception, "99/99/9999") +
                     " - " + STRING(LD_MaxInception, "99/99/9999") SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO LD_Inception.
          RETURN "ERROR".
       END.

       /*
       IF PRODUCT.Long_Term AND
          DAY(LD_Inception) <> DAY(POLCOM.Inception) THEN DO:
          MESSAGE "Invalid Inception Date!" SKIP(1)
                  "Must have the same Original Inception Day!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO LD_Inception.
          RETURN "ERROR".
       END.
       */
       IF LD_Inception < LD_MinInception THEN DO:
          LL_Work = no.
          MESSAGE "                  ATTENTION!" SKIP(1)
                  "Cancellation Date is Retroactive." SKIP
                  "Last Amendment Date is: " + STRING(LD_MinInception, "99/99/9999") SKIP(1)
                  "           Do you wish to Proceed?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
           UPDATE LL_Work.
          IF NOT LL_Work THEN DO:
             APPLY "ENTRY" TO LD_Inception.
             RETURN "ERROR".
          END.
       END.
    END.
    RUN CheckNotIssued.
    IF RETURN-VALUE <> "" THEN RETURN.

   IF NOT dClaims:SENSITIVE THEN DO:
     IF NOT LL_Package THEN DO:
        dClaims = 0.
        RUN CheckClaims (POLCOM.Product, POLCOM.Policy_No, POLCOM.Pol_SerNo).
        IF RETURN-VALUE <> "" THEN 
           RETURN "ERROR". 
     END.
     ELSE DO:
        dClaims = 0.
        FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy NO-LOCK,
            EACH B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                            AND B-POLCOM.Product = PACKAGES.Product
                            AND B-POLCOM.Policy_No = PACKAGES.Policy_No NO-LOCK:
            RUN CheckClaims (B-POLCOM.Product, B-POLCOM.Policy_No, B-POLCOM.Pol_SerNo).
            IF RETURN-VALUE = "ERROR" THEN 
               RETURN "ERROR". 
        END.
     END. 
    END.
    DISPLAY dClaims WITH FRAME MAIN-FRAME.
    IF dClaims > 0 AND
       LD_RefPrem <> 0 THEN DO:
       MESSAGE "ATTENTION!" GC_UserID SKIP(1)
               "Policy have Claims during its Period" SKIP
               "and you are REFUNDING a Premium!" SKIP(1)
               "Sure you want to Proceed?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Cancelling a Claimed Policy!"
        UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN "ERROR".
    END.
    RUN CheckSuspension.
    IF RETURN-VALUE <> "" THEN RETURN.
    ASSIGN PL_Done = no.
    RUN DisplayPremium.
    IF LL_MinRefPrem AND
       LD_MinRefPrem > LD_RefPrem THEN DO:
       ASSIGN LL_Work = no.
       MESSAGE "             A T T E N T I O N!" SKIP(1)
               "You're Refunding More than you Should." SKIP(1)
               "  - Refunded Premium:" TRIM(STRING(ABSOLUTE(LD_RefPrem),"->>>,>>>,>>>,>>9.99<")) LC_CurShort SKIP
               "  - Exceeds Suggested Amount of:" TRIM(STRING(ABSOLUTE(LD_MinRefPrem),"->>>,>>>,>>>,>>9.99<")) LC_CurShort SKIP(1)
               "           Would you like to Proceed?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
       IF NOT LL_Work THEN DO:
          APPLY "ENTRY" TO LD_Inception.
          RETURN "ERROR".
       END.
    END.
    ASSIGN LL_Work = no.
    MESSAGE "       A T T E N T I O N!" SKIP(1)
            "YOU ARE CANCELLING THE POLICY." SKIP(1)
            "THIS IS AN IRREVOCABLE ACTION," SKIP(1)
            "   Would you like to Proceed?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Confirm Policy Cancellation..."
     UPDATE LL_Work.
    IF NOT LL_Work THEN DO:
       APPLY "ENTRY" TO LD_Inception.
       RETURN "ERROR".
    END.

    CANCEL-TRN:
    DO TRANSACTION
      ON ERROR  UNDO CANCEL-TRN, LEAVE CANCEL-TRN
      ON QUIT   UNDO CANCEL-TRN, LEAVE CANCEL-TRN
      ON ENDKEY UNDO CANCEL-TRN, LEAVE CANCEL-TRN
      ON STOP   UNDO CANCEL-TRN, LEAVE CANCEL-TRN:   
      ASSIGN FRAME MAIN-FRAME:SENSITIVE = no.

      ASSIGN POLCOM.Status_Code = "C"         /* Cancelled  */
             POLCOM.Status_Date = LD_Inception
             POLCOM.EndPrem = (IF POLCOM.EndPrem = "" THEN "," ELSE POLCOM.EndPrem) +
                              "," + TRIM(STRING(LD_RefPrem, "->>>>>>>>>>>9.99<")) +
                              "," + STRING(LD_PosIssued, "99/99/9999").

      RUN IssueCancellation.
      IF LL_TPPROD THEN ASSIGN POLCOM.SRC_OF_BUS = "1".
      ASSIGN LC_WORK = RETURN-VALUE
             CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
             FRAME MAIN-FRAME:SENSITIVE = yes.

      IF LC_WORK <> "" THEN DO:
         MESSAGE "An Error Occured During Cancellation Process" SKIP
                 "Error Code:" LC_Work SKIP(1)
                 "Cancellation was Not Committed!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO CANCEL-TRN, LEAVE CANCEL-TRN.
      END.
    /*Create cancellation Letter*/
      PC_LtrRef = "".
      IF  PRODUCT.ALPRODUCT THEN DO:
          IF Ld_date = ? THEN RUN create_letter ("RE").
                         ELSE RUN create_letter ("AN").
          IF RETURN-VALUE <> "" THEN DO:
              MESSAGE RETURN-VALUE VIEW-AS ALERT-BOX INFORMATION.
              UNDO CANCEL-TRN, LEAVE CANCEL-TRN.
          END.
      END.
      ASSIGN PL_Done = yes
             LC_Work = "Cancellation of: " + 
                         " Policy# " + TRIM(POLCOM.Product) + "/" +
                                       TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                                 "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                         " Serial# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).
      RUN SYSLOG IN DQ-LIB1 (LC_Work).
      IF LL_MinRefPrem THEN DO:
         LC_Work = "Cancellation of: " + 
                   " Policy# " + TRIM(POLCOM.Product) + "/" +
                                 TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                           "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                   " Serial# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")) + 
                   " - Suggested Refund: " + TRIM(STRING(ABSOLUTE(LD_MinRefPrem),"->>>>>>>>>>>9.99<")) + " " + LC_CurShort + 
                   " and Refunded: " + TRIM(STRING(ABSOLUTE(LD_RefPrem),"->>>,>>>,>>>,>>9.99<")) + " " + LC_CurShort.
      END.
      LC_Work = LC_Work + (IF cPackageLog <> "" THEN (" - " + cPackageLog) ELSE "").
      RUN DBSysLog IN DQ-LIB1 ("U/W", "Cancellation", 31, LC_Work).
      ASSIGN LL_Done = yes
             B_Done:LABEL = "Close"
             B_Done:TOOLTIP = "Close Process".
      DISABLE Bn_Cancel LD_RefPrem LC_Refund LD_Cost LD_Inception LD_RefCharges
              SUBFYL-BRW
         WITH FRAME MAIN-FRAME.
      MESSAGE "Cancellation Completed." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
    END.
    ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
    IF NOT PL_Done THEN DO:
       MESSAGE "Cancellation was Not Committed!" SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
    END.
    ELSE DO:
        IF PC_LtrRef <> "" THEN DO:
           RUN Insur\LETTERS\OneLtr.p(PC_LtrRef).
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckClaims MAIN-WIN 
PROCEDURE CheckClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER P_Product  LIKE POLCOM.Product NO-UNDO.
DEF INPUT PARAMETER P_PolicyNo LIKE POLCOM.Policy_No NO-UNDO.
DEF INPUT PARAMETER P_PolSerNo LIKE POLCOM.Pol_SerNo NO-UNDO.

DEF VAR cPackageMsg AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = yes
          cPackageMsg = (IF LL_Package THEN ("Member of Package: " + cMainPolicy) ELSE "").
   FIND B-PRODUCT WHERE B-PRODUCT.Product = P_Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PRODUCT THEN RETURN "NO-PRODUCT".
   IF NOT B-PRODUCT.Open_Cover OR LL_Floating THEN DO:
      FOR EACH CLAIMS WHERE CLAIMS.Product   = P_Product
                        AND CLAIMS.Policy_No = P_PolicyNo NO-LOCK:
          IF CLAIMS.DateOccured >= POLCOM.Inception THEN DO:
             dClaims = dClaims + CLAIMS.ClaimEval[1].
          END.
          IF CLAIMS.DateOccured >= LD_Inception THEN DO:
             RUN CheckMedicalClaim.
             IF RETURN-VALUE = "" THEN DO:
                LL_Work = no.
                MESSAGE "Claim no:" CLAIMS.Sub_Journal "/" CLAIMS.ClaimYear "/" CLAIMS.ClaimNo 
                        "on Policy:" TRIM(P_Product) + "/" + TRIM(STRING(P_PolicyNo)) cPackageMsg SKIP(1)
                        " Occured on:" STRING(CLAIMS.DateOccured,"99/99/9999") ", Therefore" SKIP(1)
                        "Cancellation Date:" STRING(LD_Inception,"99/99/9999") "is INVALID!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
             END.
          END.
      END.
   END.
   ELSE DO:
      FOR EACH CLAIMS WHERE CLAIMS.Product   = P_Product
                        AND CLAIMS.Policy_No = P_PolicyNo 
                        AND CLAIMS.Pol_SerNo = P_PolSerNo NO-LOCK:
          IF CLAIMS.DateOccured >= POLCOM.Inception THEN DO:
             dClaims = dClaims + CLAIMS.ClaimEval[1].
          END.
          IF CLAIMS.DateOccured >= LD_Inception THEN DO:
             LL_Work = no.
             MESSAGE "Claim no:" CLAIMS.Sub_Journal "/" CLAIMS.ClaimYear "/" CLAIMS.ClaimNo 
                     " Occured on:" STRING(CLAIMS.DateOccured,"99/99/9999") SKIP(1)
                     "Cancellation Date:" STRING(LD_Inception,"99/99/9999") "is Invalid!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
          END.
      END.
   END.
   IF NOT LL_Work THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckMedicalClaim MAIN-WIN 
PROCEDURE CheckMedicalClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF B-PRODUCT.Category <> "H" THEN RETURN "".
   IF LOOKUP("CS$3$VOID",CLAIMS.MedIndex) = 0 AND
      LOOKUP("CS$3$RJCT",CLAIMS.MedIndex) = 0 THEN RETURN "VOID".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckNotIssued MAIN-WIN 
PROCEDURE CheckNotIssued :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Found   AS LOG NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FOR EACH S-SUBFYL WHERE S-SUBFYL.Product = POLCOM.Product
                       AND S-SUBFYL.Policy_No = POLCOM.Policy_No
                       AND S-SUBFYL.Is_Issued = no NO-LOCK:
       LL_Found = yes.
       LEAVE.
   END.
   IF LL_Found THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPackage MAIN-WIN 
PROCEDURE CheckPackage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_BDCancellation AS LOG NO-UNDO.
ASSIGN LL_BDCancellation = no.
{insur\PackageMember.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPremiums MAIN-WIN 
PROCEDURE CheckPremiums :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST UNPAID WHERE UNPAID.Product    = POLCOM.Product
                       AND UNPAID.Policy_No  = POLCOM.Policy_No
                       AND UNPAID.Prm_Status = "W"
                       AND (UNPAID.ReferCode = "POL#" OR
                            UNPAID.ReferCode = "REF#") NO-LOCK NO-ERROR.
   IF AVAILABLE UNPAID THEN DO:
      MESSAGE "Policy has O/S Premium(s) that is (are) WAITING to be CLEARED!" SKIP(1)
              "CANCELLATION HAS TO WAIT FOR CLEARANCE" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckRICessions MAIN-WIN 
PROCEDURE CheckRICessions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/*{insur\ManRICss.i}*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckSuspension MAIN-WIN 
PROCEDURE CheckSuspension :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_Program = GetProgram("insur\Suspended.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, LD_Inception, yes, OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckUW MAIN-WIN 
PROCEDURE CheckUW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF GL_Develop THEN RETURN "".
   IF (GC_UserDept = PRODUCT.Issue_Unit OR
      CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit)) THEN DO:
      LL_Work = no.
      RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_Work).
      IF NOT LL_Work THEN
         RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_Work).
      IF LL_Work THEN RETURN "".
   END.
   RETURN "ERROR".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_ALLOCATION MAIN-WIN 
PROCEDURE CLOSE_ALLOCATION :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM     pc_ref      AS CHAR     NO-UNDO.
DEF INPUT PARAM     pi_serial   AS INT      NO-UNDO.

DEF VAR LC_ACCKEY       AS CHAR     NO-UNDO.

ASSIGN LC_ACCKEY = TRIM(product.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/Aloc-Canceled". 
RUN INSUR\FUNDS\CANCEL_ALLOC.P(BUFFER POLCOM,LC_ACCKEY,PC_ref,pi_serial).
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE. 

/*
PLACE_ALLOC:
DO TRANSACTION
   ON ERROR  UNDO PLACE_ALLOC, RETURN "ERROR"
   ON ENDKEY UNDO PLACE_ALLOC, RETURN "ERROR"
   ON STOP   UNDO PLACE_ALLOC, RETURN "ERROR"
   ON QUIT   UNDO PLACE_ALLOC, RETURN "ERROR":
    FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN     = polcom.pin
                        AND T-ORDTRN.Acc_Key = LC_ACCKEY
                      NO-LOCK :
        CREATE TT-ALPSUBS.
        ASSIGN TT-ALPSUBS.ReferCode    = T-ORDTRN.ReferCode 
               TT-ALPSUBS.SerialNo     = T-ORDTRN.SerialNo   
               TT-ALPSUBS.Pol_SerNo    = polcom.pol_serno     
               TT-ALPSUBS.Policy_No    = polcom.policy_no      
               TT-ALPSUBS.Product      = polcom.product         
               TT-ALPSUBS.AgencyNo     = POLCOM.AgencyNo         
               TT-ALPSUBS.Cur_Code     = POLCOM.CUR_CODE          
               /*TT-ALPSUBS.Endors_No    = SUBFYL.Endors_No*/      
               TT-ALPSUBS.Inception    = T-ORDTRN.Value_DATE        
               TT-ALPSUBS.CPT_REF      = ""                          
               TT-ALPSUBS.POL_ACC_NO   = ""                           
               TT-ALPSUBS.Cr_acc_done  = NO                            
               TT-ALPSUBS.Prem_no      = 0                              
               TT-ALPSUBS.Fees_bank    = 0                               
               TT-ALPSUBS.Acq_bank     = 0                                
               TT-ALPSUBS.InsAge       = 0                                 
               TT-ALPSUBS.Fees_ins     = 0                                  
               TT-ALPSUBS.Acq_Ins      = 0                                   
               TT-ALPSUBS.Aloc_amt     = T-ORDTRN.OrdTrn_Value                
               TT-ALPSUBS.Rsk_Prm      = 0                                     
               TT-ALPSUBS.Fundcode     = T-ORDTRN.FUNDCODE                      
               TT-ALPSUBS.Issu_Type    = T-ORDTRN.OrdTrn_Type                    
               TT-ALPSUBS.Pol_year     = INT(T-ORDTRN.Ordtrn_Fiscal)                   
               TT-ALPSUBS.Status_date  = TODAY.
    
        FIND UNPAID WHERE UNPAID.ReferCode  = TT-ALPSUBS.ReferCode
                      AND UNPAID.SerialNo   = TT-ALPSUBS.SerialNo
                    NO-LOCK NO-ERROR.
        IF AVAILABLE UNPAID THEN DO:
            RUN INSUR\FUNDS\ALP-PLCUNPORDR.P(BUFFER UNPAID).
            IF RETURN-VALUE <> "" THEN UNDO PLACE_ALLOC, RETURN RETURN-VALUE.
        END.
    
    END.
END.
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_APS MAIN-WIN 
PROCEDURE CLOSE_APS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_ACCKEY       AS CHAR     NO-UNDO.
DEF VAR LL_PPAID        AS LOG      NO-UNDO.
DEF VAR LC_FUNDCODE     AS CHAR     NO-UNDO.
DEF VAR LC_PCTFUND      AS CHAR     NO-UNDO.


RUN INSUR\PROD\ALPGETSTR.P (POLCOM.PRODUCT,POLCOM.STR_NO,"LoanFundCode",POLCOM.CUR_CODE,OUTPUT LC_FUNDCODE).
IF RETURN-VALUE <> "" THEN ASSIGN LC_FUNDCODE = "".

ASSIGN LC_ACCKEY = TRIM(product.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/APS-DUE"
       LC_PCTFUND  = "100"
       ld_ApsAmt   = 0.

FOR EACH TT-ULPTRANS:
    DELETE TT-ULPTRANS.
END.
CLOSEAPS:
DO TRANSACTION
   ON ERROR  UNDO CLOSEAPS, RETURN RETURN-VALUE
   ON ENDKEY UNDO CLOSEAPS, RETURN RETURN-VALUE
   ON STOP   UNDO CLOSEAPS, RETURN RETURN-VALUE
   ON QUIT   UNDO CLOSEAPS, RETURN RETURN-VALUE:

    FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN     = polcom.pin
                        AND T-ORDTRN.Acc_Key = LC_ACCKEY
                        NO-LOCK :
        CREATE ULPTRANS.
        ASSIGN ULPTRANS.Trn_Type     = "W"                 
               ULPTRANS.Trn_Fiscal   = gc_fiscal          
               ULPTRANS.Trn_refer    = NEXT-VALUE(trnseq)   
               ULPTRANS.Cur_Code     = polcom.cur_code       
               ULPTRANS.PIN          = polcom.pin                   
               ULPTRANS.Policy_No    = polcom.policy_no        
               ULPTRANS.Pol_SerNo    = polcom.pol_serno         
               ULPTRANS.Product      = polcom.product              
               ULPTRANS.TRN_VDate    = T-ORDTRN.Value_DATE        
               ULPTRANS.User_No      = gi_userno                     
               ULPTRANS.Trn_date     = TODAY                         
               ULPTRANS.trn_Time     = STRING(TIME,"HH:MM:SS")        
               ULPTRANS.AgencyNo     = INT(GC_AGENCY)                  
               ULPTRANS.Fixed_Stamps = 0 /*SYSENV.LC_Fxd_Stp */ /*GET FROM SYSENV*/
               ULPTRANS.Trn_Amount   = T-ORDTRN.OrdTrn_Value + ULPTRANS.Fixed_Stamps
               ULPTRANS.Trn_Fees     = T-ORDTRN.OrdTrn_Fees            
               ULPTRANS.trn_cost     = 0                                 
               ULPTRANS.trn_status   = "W" /* SET TO "P" WHEN DONE AND ORDHDR IS EXECUTED*/      
               ULPTRANS.Acc_Type     = "APS"                                
               ULPTRANS.CC_Seq       = 0                                      
               ULPTRANS.TRN_HDR      = "#U" + T-ORDTRN.ReferCode + "/" + STRING(T-ORDTRN.SerialNo)
               /*B-ULPTRANS.TRN_HDR + " #O" +  PLORD_FISCAL + "-" + PLORD_STATION + "-" + STRING(PLORD_ORDNO).*/
                        /* WHEN DONE AND ORDHDR IS EXECUTED*/
               ULPTRANS.TRN_SHDR     = "3"                                                       
               ULPTRANS.trn_rectyp   = "1" /*SET TO "3" WHEN DONE AND ORDHDR IS EXECUTED*/
               ULPTRANS.Fund_out     = LC_FUNDCODE + "|" + LC_PCTFUND   
               .
                
            /*
            ULPTRANS.Fee_InDisc 
            ULPTRANS.Fee_InStruct 
            ULPTRANS.Fee_OutDisc 
            ULPTRANS.Fee_OutStruct 
            ULPTRANS.Fund_in 
            ULPTRANS.Fund_out 
            ULPTRANS.Surr_out_Acc 
            ULPTRANS.Loan_Fiscal
            ULPTRANS.Loan_refer 
            ULPTRANS.Loan_Interest 
            ULPTRANS.trn_dCost 
            */
            ASSIGN ld_ApsAmt = ld_ApsAmt + ULPTRANS.Trn_Amount. /* To be sent to create_letter*/
            ASSIGN LL_PPAID = NO. /* PARTIALY PAID*/
            RUN INSUR\PROD\ALP\TRANSACTIONS\ALPTRANS_ACC.P(BUFFER ULPTRANS).
            IF RETURN-VALUE <> "" THEN UNDO CLOSEAPS, RETURN "ERROR".
            CREATE TT-ULPTRANS.
            BUFFER-COPY ULPTRANS TO TT-ULPTRANS.
    END.
    RUN INSUR\PROD\ALP\TRANSACTIONS\DO_PLACEORDER.P.
    IF GL_DEVELOP THEN MESSAGE "DO_PLACEORDER.P APS-DUE: " RETURN-VALUE.
    IF RETURN-VALUE <> "" THEN UNDO CLOSEAPS, RETURN "ERROR".

    FOR EACH TT-ULPTRANS NO-LOCK:
        FIND UNPPOL WHERE UNPPOL.REFERCODE = "POL#" 
                      AND UNPPOL.SERIALNO  = TT-ULPTRANS.SerialNo NO-LOCK NO-ERROR.
        IF NOT AVAIL UNPPOL THEN UNDO CLOSEAPS, RETURN "UNPPOL-NOT-FOUND".
        
        FIND UNPAPS WHERE UNPAPS.REFERCODE = "APS#" 
                      AND UNPAPS.SERIALNO  = TT-ULPTRANS.SerialNo NO-LOCK NO-ERROR.
        IF NOT AVAIL UNPAPS THEN UNDO CLOSEAPS, RETURN "".
    
        RUN INSUR\PROD\ALP\TRANSACTIONS\set-aps-topaid.P (BUFFER UNPAPS, BUFFER UNPPOL) . 
        IF RETURN-VALUE <> "" THEN MESSAGE "An Error Occured " + RETURN-VALUE skip(1)
                                           "In Creating Automatic Premium Settlement"
                               VIEW-AS ALERT-BOX ERROR.
    END.

END. /*TRANS*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOS_UNPALOC MAIN-WIN 
PROCEDURE CLOS_UNPALOC :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_ACCKEY       AS CHAR     NO-UNDO.
DEF VAR LC_PCTFUND      AS CHAR     NO-UNDO.


ASSIGN LC_ACCKEY = TRIM(product.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/Alloc-Unpaid"
       LC_PCTFUND  = "100".

FOR EACH TT-ULPTRANS:
    DELETE TT-ULPTRANS.
END.
CLOSEUNP:
DO TRANSACTION
   ON ERROR  UNDO CLOSEUNP, RETURN RETURN-VALUE
   ON ENDKEY UNDO CLOSEUNP, RETURN RETURN-VALUE
   ON STOP   UNDO CLOSEUNP, RETURN RETURN-VALUE
   ON QUIT   UNDO CLOSEUNP, RETURN RETURN-VALUE:

    FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN     = polcom.pin
                        AND T-ORDTRN.Acc_Key = LC_ACCKEY
                        NO-LOCK :
        CREATE TT-ULPTRANS.
        ASSIGN TT-ULPTRANS.Trn_Type     = "A"
               TT-ULPTRANS.Trn_Fiscal   = gc_fiscal          
               TT-ULPTRANS.Trn_refer    = NEXT-VALUE(trnseq)   
               TT-ULPTRANS.Cur_Code     = polcom.cur_code       
               TT-ULPTRANS.PIN          = polcom.pin                   
               TT-ULPTRANS.Policy_No    = polcom.policy_no        
               TT-ULPTRANS.Pol_SerNo    = polcom.pol_serno         
               TT-ULPTRANS.Product      = polcom.product              
               TT-ULPTRANS.TRN_VDate    = T-ORDTRN.Value_DATE        
               TT-ULPTRANS.User_No      = gi_userno                     
               TT-ULPTRANS.Trn_date     = TODAY                         
               TT-ULPTRANS.trn_Time     = STRING(TIME,"HH:MM:SS")        
               TT-ULPTRANS.AgencyNo     = INT(GC_AGENCY)                  
               TT-ULPTRANS.Fixed_Stamps = 0 /*SYSENV.LC_Fxd_Stp */ /*GET FROM SYSENV*/
               TT-ULPTRANS.Trn_Amount   = T-ORDTRN.OrdTrn_Value + TT-ULPTRANS.Fixed_Stamps
               TT-ULPTRANS.Trn_Fees     = T-ORDTRN.OrdTrn_Fees            
               TT-ULPTRANS.trn_cost     = 0                                 
               TT-ULPTRANS.trn_status   = "W" /* SET TO "P" WHEN DONE AND ORDHDR IS EXECUTED*/      
               TT-ULPTRANS.Acc_Type     = "PRM"                                
               TT-ULPTRANS.CC_Seq       = 0
               TT-ULPTRANS.Surr_out_Acc = "3"
               TT-ULPTRANS.TRN_HDR      = "#U" + T-ORDTRN.ReferCode + "/" + STRING(T-ORDTRN.SerialNo)
               TT-ULPTRANS.TRN_SHDR     = "3"                                                       
               TT-ULPTRANS.trn_rectyp   = "1"
               TT-ULPTRANS.Fund_out     = T-ORDTRN.FUNDCODE + "|" + LC_PCTFUND   
               tt-ULPTRANS.ReferCode    = T-ORDTRN.ReferCode
               tt-ULPTRANS.SerialNo     = T-ORDTRN.SerialNo.
    END.
    RUN INSUR\PROD\ALP\TRANSACTIONS\DO_PLACEORDER.P.
    IF GL_DEVELOP THEN MESSAGE "DO_PLACEORDER.P Alloc-Unpaid : " RETURN-VALUE.
    IF RETURN-VALUE <> "" THEN UNDO CLOSEUNP, RETURN "ERROR".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRefund MAIN-WIN 
PROCEDURE ComputeRefund :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* RUN CheckClaims.
   IF RETURN-VALUE = "ERROR" THEN 
       RETURN "ERROR". */

   IF LD_RefPrem = 0 AND
      LD_RefCharges = 0 THEN DO:
      ASSIGN LD_RefTotal = 0   LD_RefCharges = 0   LD_NetFirst = 0  LD_ChargesFirst = 0
             LD_CostFirst = 0  LD_StampsFirst = 0  LD_TaxFirst = 0  LD_NetLC = 0
             LD_ChargesLC = 0  LD_CostLC = 0       LD_StampsLC = 0  LD_TaxLC = 0
             LD_FixedLC    = (IF LL_StpExempt THEN 0 ELSE (LI_NCopy * LD_1CopyLC))
             LD_TotalLC = LD_FixedLC
             LD_FixedFirst = (IF LL_StpExempt THEN 0 ELSE ROUND(LD_FixedLC / LD_PolCurRate, LI_CurRound))
             LD_TotalFirst = LD_FixedFirst
             LD_Cost:SCREEN-VALUE = "0.00"
             LC_Refund = "1"
             LD_CanRefund = 0 LD_CanRefundLC = 0 LD_StpTaxRef = 0 LD_StpTaxRefLC = 0
             LD_AgtShare  = 0 LD_AgtShareLC  = 0 LD_OurShare = 0.
      HIDE LL_RefundTaxes LC_Refund LD_CanRefund LD_TotalAgtCom
           LD_AgtSHare LD_OurShare 
        IN FRAME MAIN-FRAME.
      RETURN "".
   END.
   DISPLAY LD_Cost
      WITH FRAME MAIN-FRAME.
   ASSIGN LD_NetFirst = LD_RefPrem.
   IF PRODUCT.ALPRODUCT AND PRODUCT.ulproduct THEN 
      ASSIGN LD_NetFirst = - (LD_ALPFEES + LD_ALPACQ + LD_ALPALOC + LD_ALPRSK).
   ASSIGN /* LD_NetLC    = ROUND((LD_NetFirst * LD_PolCurRate), LI_CurRound) */
          LD_NetLC    = ROUND((LD_NetFirst * LD_CVRate), LI_LCDec)
          LD_FixedLC    = (IF lNoFixedStamps OR
                              (LL_StpExempt) THEN 0 ELSE (LI_NCopy * LD_1CopyLC)).
          LD_FixedFirst = (IF lNoFixedStamps OR
                              (LL_StpExempt) THEN 0 ELSE ROUND(LD_FixedLC / LD_PolCurRate,LI_CurRound)).
    IF POLCOM.Src_of_Bus = "0" THEN DO:         /* Direct Business */
      ASSIGN LD_ChargesFirst = LD_RefCharges
             LD_CostFirst    = LD_Cost
          /* LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_PolCurRate), LI_CurRound) */
             LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_CVRate), LI_LCDec)
             LD_CostLC       = ROUND((LD_Cost * LD_PolCurRate), LI_LCDec).
   END.
   ELSE DO:
      ASSIGN LD_ChargesFirst = 0 LD_CostFirst = 0 LD_ChargesLC = 0 LD_CostLC = 0.
   END.
   RUN lib\NegPrem.p (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, 
                      INPUT-OUTPUT LD_ChargesFirst, 
                      LD_CostFirst, 
                      INPUT-OUTPUT LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp, 
                      TODAY,
                      TODAY,              /* Assume Today */
                      LI_StpFrq,                /* Stamps Declaration Frq */
                      LI_TaxFrq,                /* Tax    Declaration Frq */
                      OUTPUT  LD_StampsFirst,
                      OUTPUT  LD_TaxFirst,
                      OUTPUT  LD_StpCost,
                      OUTPUT  LD_TaxCost,
                      OUTPUT  LD_TotalFirst).
   ASSIGN LD_CanRefund = LD_StampsFirst + LD_TaxFirst.
   RUN lib\NegPrem.p (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, 
                      INPUT-OUTPUT LD_ChargesFirst, 
                      LD_CostFirst, 
                      INPUT-OUTPUT LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp, 
                      TODAY,
                      LD_PosIssued,           /* Date of Cancelled Premium */
                      LI_StpFrq,                /* Stamps Declaration Frq */
                      LI_TaxFrq,                /* Tax    Declaration Frq */
                      OUTPUT  LD_StampsFirst,
                      OUTPUT  LD_TaxFirst,
                      OUTPUT  LD_StpCost,
                      OUTPUT  LD_TaxCost,
                      OUTPUT  LD_TotalFirst).
   IF GC_CoDir = "Nisr" THEN
      ASSIGN LD_TotalFirst  = LD_TotalFirst - LD_StampsFirst
             LD_StampsFirst = 0.
   ASSIGN LD_CanRefund   = LD_CanRefund - (LD_StampsFirst + LD_TaxFirst)
       /* LD_CanRefundLC = ROUND((LD_CanRefund * LD_PolCurRate), LI_CurRound). */
          LD_CanRefundLC = ROUND((LD_CanRefund * LD_CVRate), LI_LCDec).

   IF LD_RefPrem = 0 THEN
      ASSIGN LD_CanRefund = 0
             LD_CanRefundLC = 0.
   IF {&APPLY-REFUND} AND
      POLCOM.Src_of_Bus = "0" AND 
      LD_CanRefund < 0 THEN DO:
      DISPLAY LL_RefundTaxes WITH FRAME MAIN-FRAME.
      ENABLE  LL_RefundTaxes WITH FRAME MAIN-FRAME.
      RUN SetTaxRefund.
   END.
   ELSE DO:
      ASSIGN LL_RefundTaxes = no
             LC_Refund = "1"
             LD_StpTaxRef = 0 LD_StpTaxRefLC = 0
             LD_AgtShare  = 0 LD_AgtShareLC  = 0 LD_OurShare = 0.
      HIDE LL_RefundTaxes LC_Refund LD_CanRefund LD_TotalAgtCom
           LD_AgtSHare LD_OurShare 
        IN FRAME MAIN-FRAME.
   END.

   ASSIGN LD_RefTotal    = LD_TotalFirst  + LD_StpTaxRef
          LD_StampsFirst = LD_StampsFirst + LD_StpCost
          LD_TaxFirst    = LD_TaxFirst    + LD_TaxCost
          LD_RefTotal    = LD_TotalFirst  + LD_StpTaxRef
          LD_RefCharges  = LD_ChargesFirst.
   DISPLAY LD_RefCharges WITH FRAME MAIN-FRAME.
   IF POLCOM.Cur_Code = "01" THEN DO:
      ASSIGN LD_NetLC      = LD_NetFirst
             LD_ChargesLC  = LD_ChargesFirst
             LD_CostLC     = LD_CostFirst
             LD_FixedLC    = LD_FixedFirst
             LD_StampsLC   = LD_StampsFirst
             LD_TaxLC      = LD_TaxFirst
             LD_TotalLC    = LD_TotalFirst.
   END.
   ELSE DO:
       ASSIGN LD_ChargesLC = ROUND((LD_ChargesFirst * LD_CVRate), LI_LCDec)
              LD_CostLC    = ROUND((LD_CostFirst * LD_PolCurRate), LI_LCDec).
       RUN lib\NegPrem.p (POLCOM.Src_of_Bus, "01", LD_NetLC, 
                          INPUT-OUTPUT LD_ChargesLC, 
                          LD_CostLC, 
                          INPUT-OUTPUT LD_FixedLC, LD_StpRate, LD_TaxRate, LI_RoundLC,
                          TODAY,
                          LD_PosIssued,            /* Date of Cancelled Premium */
                          LI_StpFrq,                /* Stamps Declaration Frq */
                          LI_TaxFrq,                /* Tax    Declaration Frq */
                          OUTPUT  LD_StampsLC,
                          OUTPUT  LD_TaxLC,
                          OUTPUT  LD_StpCostLC,
                          OUTPUT  LD_TaxCostLC,
                          OUTPUT  LD_TotalLC).
   END.
   IF GC_CoDir = "Nisr" THEN
      ASSIGN LD_TotalLC  = LD_TotalLC - LD_StampsLC
             LD_StampsLC = 0.
   ASSIGN LD_StampsLC = LD_StampsLC + LD_StpCostLC
          LD_TaxLC    = LD_TaxLC    + LD_TaxCostLC.
   IF LD_TotalFirst = 0 AND
      LD_NetFirst = 0   AND
      LD_CostFirst = 0  AND
      LD_ChargesFirst <> 0 AND
      (LD_ChargesLC + LD_FixedLC) <> 0 AND
      (LD_ChargesLC + LD_FixedLC) = LD_TotalLC THEN DO:
      ASSIGN LD_ChargesLC = - LD_FixedLC
             LD_TotalLC = LD_ChargesLC + LD_FixedLC.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREATE_ALPSUBS MAIN-WIN 
PROCEDURE CREATE_ALPSUBS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
PLACE_ORDER:
DO TRANSACTION
   ON ERROR  UNDO PLACE_ORDER, RETURN "ERROR"
   ON ENDKEY UNDO PLACE_ORDER, RETURN "ERROR"
   ON STOP   UNDO PLACE_ORDER, RETURN "ERROR"
   ON QUIT   UNDO PLACE_ORDER, RETURN "ERROR":

CREATE ALPSUBS.
ASSIGN ALPSUBS.ReferCode    = UNPAID.REFERCODE 
       ALPSUBS.SerialNo     = UNPAID.SerialNo
       ALPSUBS.Pol_SerNo    = polcom.pol_serno
       ALPSUBS.Policy_No    = polcom.policy_no
       ALPSUBS.Product      = polcom.product
       ALPSUBS.AgencyNo     = POLCOM.AgencyNo
       ALPSUBS.Cur_Code     = POLCOM.CUR_CODE
       ALPSUBS.Endors_No    = SUBFYL.Endors_No
       ALPSUBS.Inception    = subfyl.inception
       ALPSUBS.Issued       = subfyl.issued
       ALPSUBS.CPT_REF      = ""
       ALPSUBS.POL_ACC_NO   = ""
       ALPSUBS.Cr_acc_done  = YES
       ALPSUBS.Prem_no      = 0
       ALPSUBS.Fees_bank    = 0
       ALPSUBS.Acq_bank     = 0 
       ALPSUBS.InsAge       = 0
       ALPSUBS.Fees_ins     = - LD_ALPFEES 
       ALPSUBS.Acq_Ins      = - LD_ALPACQ 
       ALPSUBS.Aloc_amt     = - LD_ALPALOC 
       ALPSUBS.Rsk_Prm      = - LD_ALPRSK 
       ALPSUBS.Fundcode     = smaalp.PrmFnd 
       ALPSUBS.Issu_Type    = subfyl.sub_type /*"{1}"*/
       ALPSUBS.Pol_year     = SMAALP.Pol_year
       ALPSUBS.Status_date  = TODAY
       ALPSUBS.Sub_Status   = UNPAID.Prm_Status.
/*
FOR EACH TT-ALPSUBS:
    RUN INSUR\FUNDS\ALP-PLCUNPORDR.P(BUFFER UNPAID).
    IF RETURN-VALUE <> "" THEN UNDO PLACE_ORDER, RETURN RETURN-VALUE.
END.
*/
/*
RUN PLACE_ORDER.
IF RETURN-VALUE <> "" THEN RETURN "CANT-PLACE-ORDER".
*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_letter MAIN-WIN 
PROCEDURE Create_letter :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE INPUT PARAMETER pc_type AS CHAR NO-UNDO.
DEF VAR LC_type                AS CHAR NO-UNDO.
DEF VAR LD_FinalRefund          AS DEC  NO-UNDO.

/*   IF polcom.cur_code = LC_lc THEN ASSIGN ld_refund =  UNPAID.TotalLC       .
   ELSE ASSIGN ld_refund = UNPAID.TotalFC.*/

   ASSIGN LC_type = "1".
   IF pc_type = "RE" OR (ld_ApsAmt = 0 AND LD_refund = 0) THEN LC_type = "2".
   
   ASSIGN LD_FinalRefund = MAX(LD_refund - (LD_ChargesFirst + LD_StpTaxRef + LD_CostFirst + 
                           LD_FixedFirst + LD_StampsFirst + LD_TaxFirst),0)
          LC_work = "Aps_amt=" + string(ld_ApsAmt) + "|Ref_Amt=" + string(LD_FinalRefund) + "|ld_cnldate=" + string(LD_Inception) + "|lc_type=" + LC_type + "|Rqst_date=" + (IF ld_date = ? THEN "" ELSE STRING(ld_date)) .
  
   /* r.k 09/03/06 */
   /*ASSIGN LC_work = "Aps_amt=" + string(ld_ApsAmt) + "|Ref_Amt=" + string(LD_RefTotal) + "|ld_cnldate=" + string(LD_Inception) + "|lc_type=" + LC_type + "|Rqst_date=" + (IF ld_date = ? THEN "" ELSE STRING(ld_date)) .*/
   RUN INSUR\LETTERS\CREATELETTER.P(PC_TYPE + ","+ POLCOM.Lang,BUFFER POLCOM, LC_work, YES, OUTPUT PC_LtrRef).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR-LETTER".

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayPremium MAIN-WIN 
PROCEDURE DisplayPremium :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN SUBFYL.FC_Total:BGCOLOR = 12
          SUBFYL.LC_Total:BGCOLOR = 12.
   DISPLAY LD_NetFirst      @ SUBFYL.FC_Net      FORMAT "->>>,>>>,>>>,>>9.99<"
           (LD_ChargesFirst + LD_StpTaxRef)  
                            @ SUBFYL.FC_Charges  FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_CostFirst     @ SUBFYL.FC_Cost     FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_FixedFirst    @ SUBFYL.FC_Fixed    FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_StampsFirst   @ SUBFYL.FC_Stamps   FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_TaxFirst      @ SUBFYL.FC_Tax      FORMAT "->>>,>>>,>>>,>>9.99<"
           (LD_TotalFirst   + LD_StpTaxRef)
                            @ SUBFYL.FC_Total    FORMAT "->>>,>>>,>>>,>>9.99<"

           LD_NetLC         @ SUBFYL.LC_Net      FORMAT "->>>,>>>,>>>,>>9.99<"
           (LD_ChargesLC    + LD_StpTaxRefLC) 
                            @ SUBFYL.LC_Charges  FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_CostLC        @ SUBFYL.LC_Cost     FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_FixedLC       @ SUBFYL.LC_Fixed    FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_StampsLC      @ SUBFYL.LC_Stamps   FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_TaxLC         @ SUBFYL.LC_Tax      FORMAT "->>>,>>>,>>>,>>9.99<"
           (LD_TotalLC      + LD_StpTaxRefLC) 
                            @ SUBFYL.LC_Total    FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_RefTotal
           LD_RefCharges
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRIRecords MAIN-WIN 
PROCEDURE DumpRIRecords :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT TO VALUE(LC_Work) PAGED PAGE-SIZE 60 APPEND.
DISPLAY "" SKIP "REINSURANCE CESSIONS:" SKIP(1)
   WITH FRAME RIC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                     AND CESSION.Policy_No = POLCOM.Policy_No
                  /* AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo */
                     AND CESSION.Rec_Sign  <= "3" NO-LOCK:
    DISPLAY CESSION.Product + "/" + trim(String(CESSION.Policy_No,">>>>>>>9"))
                                 COLUMN-LABEL "Policy No" FORMAT "X(13)"
            CESSION.Pol_SerNo  COLUMN-LABEL "Policy s/n"
            CESSION.CSerNo     COLUMN-LABEL "Cession#"
            CESSION.EndorsNo   COLUMN-LABEL "Endors#"
            CESSION.Class_Code + "-" + STRING(CESSION.Path_Seq,"999")
                                 COLUMN-LABEL "R/I Path" FORMAT "X(8)"
            CESSION.Created_on COLUMN-LABEL "Created on"
            CESSION.Rec_Type   COLUMN-LABEL "T"
            CESSION.Rec_Sign   COLUMN-LABEL "+"
            CESSION.CessStatus COLUMN-LABEL "S"
            CESSION.NetPremium COLUMN-LABEL "Net Premium"
            CESSION.Cur_Code   COLUMN-LABEL "CY"
            CESSION.Sum_at_Risk
            CESSION.Sum_Insured
            CESSION.FacPct     COLUMN-LABEL "Fac%"
            CESSION.FacSAR
            CESSION.QsPct      COLUMN-LABEL "Q/S%"
            CESSION.QsSAR 
            CESSION.Risk_ID    COLUMN-LABEL "Risk"
            CESSION.Risk_No    COLUMN-LABEL "Risk#"
            CESSION.C_Inception 
            CESSION.C_Expiry 
       WITH FRAME RIC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.
DISPLAY "" SKIP "FACULTATIVE CESSIONS:" AT 15 SKIP(1)
   WITH FRAME FAC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                  AND FACESS.CSign     <= 3 NO-LOCK:
    DISPLAY FACESS.Pol_SerNo AT 15 COLUMN-LABEL "Policy s/n"
            FACESS.CSerNo          COLUMN-LABEL "Cession#"
            FACESS.CSign           COLUMN-LABEL "+"
            FACESS.PIN             COLUMN-LABEL "Carrier"
            FACESS.FCStatus        COLUMN-LABEL "S"
            FACESS.StatusDate      COLUMN-LABEL "Created on"
            FACESS.CededPct        COLUMN-LABEL "Ceded%"
            FACESS.CededPrem       COLUMN-LABEL "Ceded Net"
            FACESS.ComRate         COLUMN-LABEL "Com%"
       WITH FRAME FAC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.

PAGE.
DISPLAY POLCOM 
   WITH FRAME POL-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

PAGE.
DISPLAY "SUBSCRIPTION RECORD:" SKIP(1)
   WITH FRAME SUB-01 DOWN NO-BOX STREAM-IO WIDTH 240.
DISPLAY SUBFYL 
   WITH FRAME SUB-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
IF AVAILABLE UNPAID THEN DO:
   PAGE.
   DISPLAY "UNPAID RECORD:" SKIP(1)
      WITH FRAME UNP-01 DOWN NO-BOX STREAM-IO WIDTH 240.
   DISPLAY UNPAID
      WITH FRAME UNP-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
END.
PAGE.
DISPLAY "COMFILE RECORD:" SKIP(1)
   WITH FRAME COM-01 DOWN NO-BOX STREAM-IO WIDTH 240.
FOR EACH COMFILE WHERE COMFILE.ComSerNo = SUBFYL.Sub_SerNo NO-LOCK.
    DISPLAY COMFILE
       WITH FRAME COM-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
END. 

PAGE.
DISPLAY "UNPDET RECORD:" SKIP(1)
   WITH FRAME COM-01 DOWN NO-BOX STREAM-IO WIDTH 240.
FOR EACH UNPAID WHERE UNPAID.Product = POLCOM.Product
                  AND UNPAID.Policy_No = POLCOM.Policy_No 
                  AND UNPAID.Prm_Status = "W" NO-LOCK,
    EACH UNPDET WHERE UNPDET.ReferCode = UNPAID.ReferCode
                  AND UNPDET.SerialNo  = UNPAID.SerialNo 
                  AND UNPDET.DetSeq > 0 NO-LOCK,
    EACH B-UNPAID WHERE B-UNPAID.ReferCode = UNPDET.DetReferCode 
                    AND B-UNPAID.SerialNo  = UNPDET.DetSerialNo NO-LOCK:

   DISPLAY B-UNPAID
      WITH FRAME UNPDET-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
END.
OUTPUT CLOSE.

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
  DISPLAY LD_Inception FILL-IN-8 LI_NCopy LD_RefPrem LD_RefCharges LD_Cost 
          LD_RefTotal LC_Editor LC_CurShort LC_LocalCY LI_PIN LC_PINName 
          LC_Product LI_Insured LC_InsuredName LC_CurCode LC_AgtName LC_Status 
          LD_RefDiscount 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.OldSystem POLCOM.StpExempt 
          POLCOM.Computation POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product 
          POLCOM.Inception POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception 
          POLCOM.Agt_Code 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PRODSTR THEN 
    DISPLAY PRODSTR.Product PRODSTR.Str_No 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SUBFYL THEN 
    DISPLAY SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.FC_Charges SUBFYL.LC_Charges 
          SUBFYL.FC_Cost SUBFYL.LC_Cost SUBFYL.FC_Fixed SUBFYL.LC_Fixed 
          SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax SUBFYL.LC_Tax 
          SUBFYL.FC_Total SUBFYL.LC_Total SUBFYL.Com_Rate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-67 POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.OldSystem B_Reports 
         B_Help LD_Inception LI_NCopy SUBFYL-BRW LD_RefCharges LD_Cost 
         LC_Editor B_Done POLCOM.StpExempt POLCOM.Computation 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCommissions MAIN-WIN 
PROCEDURE GetCommissions :
DEF VAR LD_TotNet       AS DEC NO-UNDO.
DEF VAR LD_TotChg       AS DEC NO-UNDO.
DEF VAR LD_TotIntrodCom AS DEC NO-UNDO.
DEF VAR LD_ComAmt       AS DEC NO-UNDO.
DEF VAR LD_ComRate      AS DEC NO-UNDO.
DEF VAR LD_Ratio        AS DEC NO-UNDO.
DEF VAR LD_TotAmt       AS DEC NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.
FOR EACH TT-ALPSUBS:
    DELETE TT-ALPSUBS.
END.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotalAgtCom  = 0
          LD_TotIntrodCom = 0
          LD_AvgComRate   = 0
          LD_AvgIntRate   = 0
          LD_AvgChgRate   = 0
          LD_TotNet       = 0
          LD_TotChg       = 0
          LD_ALPFEES      = 0
          LD_REFUND       = 0 
          LL_REFUND       = NO
          LD_ALPACQ       = 0
          LD_ALPALOC      = 0
          LD_ALPRSK       = 0
          .

   FOR EACH B-SUBFYL WHERE B-SUBFYL.Product = POLCOM.Product
                       AND B-SUBFYL.Policy_No = POLCOM.Policy_No
                       AND B-SUBFYL.FC_Net <> 0
                       AND B-SUBFYL.Inception >= POLCOM.Inception
                       AND (B-SUBFYL.Expiry = ? OR 
                            B-SUBFYL.Expiry > LD_Inception) NO-LOCK,
       EACH B-POLCOM WHERE B-POLCOM.POL_SERNO = B-SUBFYL.POL_SERNO AND (NOT PRODUCT.Open_Cover OR 
                    (PRODUCT.Open_Cover AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq)) NO-LOCK:
       IF B-SUBFYL.Sub_Status = "C" THEN NEXT.
       CASE B-POLCOM.Com_Type:
            WHEN ""  THEN ASSIGN LD_TotAmt = B-SUBFYL.FC_Net.
            WHEN "1" THEN ASSIGN LD_TotAmt = B-SUBFYL.FC_Net + B-SUBFYL.FC_Charges.
            WHEN "2" THEN ASSIGN LD_TotAmt = B-SUBFYL.FC_Net + B-SUBFYL.FC_Charges + B-SUBFYL.FC_Cost.
            WHEN "3" THEN ASSIGN LD_TotAmt = B-SUBFYL.FC_Total. 
       END CASE.

       ASSIGN LD_Ratio = 1.
       IF B-SUBFYL.Inception < LD_Inception AND B-SUBFYL.Expiry <> ? THEN
          LD_Ratio = (B-SUBFYL.Expiry - LD_Inception) / (B-SUBFYL.Expiry - B-SUBFYL.Inception).
       
       ASSIGN LD_TotNet       = LD_TotNet        + (LD_TotAmt * LD_Ratio)
              LD_TotChg       = LD_TotChg        + (B-SUBFYL.FC_Charges  * LD_Ratio).

       IF NOT PRODUCT.ALPRODUCT THEN DO: 
          ASSIGN LD_ComAmt       = ROUND(LD_TotAmt  * LD_Ratio * B-SUBFYL.Com_Rate / 100, LI_CurRound)
                 LD_TotIntrodCom = LD_TotIntrodCom  + (LD_ComAmt * B-SUBFYL.IntrodComRate / 100)
                 LD_TotalAgtCom  = LD_TotalAgtCom   + LD_ComAmt.
       END.
       ELSE DO:
          RUN insur\cmpcom.p(BUFFER B-subfyl, OUTPUT LD_ComRate, OUTPUT LD_ComAmt).
          ASSIGN LD_ComAmt       = ROUND(LD_ComAmt  * LD_Ratio , LI_CurRound)
                 LD_TotIntrodCom = LD_TotIntrodCom  + (LD_ComAmt * B-SUBFYL.IntrodComRate / 100)
                 LD_TotalAgtCom  = LD_TotalAgtCom   + LD_ComAmt.
       END.

       IF PRODUCT.ALPRODUCT THEN DO:
           FIND ALPSUBS WHERE ALPSUBS.ReferCode = (IF B-SUBFYL.Sub_Type = "7" THEN "REF#" ELSE "POL#")
                          AND ALPSUBS.SerialNo  = B-SUBFYL.Sub_SerNo
                          NO-LOCK NO-ERROR.
           IF AVAILABLE ALPSUBS THEN DO:
               ASSIGN LD_ALPFEES  = LD_ALPFEES +  (ALPSUBS.Fees_ins * LD_Ratio)
                      LD_ALPACQ   = LD_ALPACQ  +  (ALPSUBS.Acq_Ins  * LD_Ratio) 
                      LD_ALPALOC  = LD_ALPALOC +  ((ALPSUBS.Aloc_amt * LD_Ratio) *
                                    (IF B-SUBFYL.Sub_Status = "P" AND LL_UNITLNKD THEN 0 ELSE 1))
                      LD_ALPRSK   = LD_ALPRSK  +  (ALPSUBS.Rsk_Prm  * LD_Ratio) * LD_RSKRATIO.
           END.

           IF B-SUBFYL.Sub_Status = "P" THEN DO:
               ASSIGN LD_REFUND = LD_REFUND + 
                      (ALPSUBS.Fees_ins * LD_Ratio) +
                      (ALPSUBS.Acq_Ins  * LD_Ratio) +
                      ((ALPSUBS.Aloc_amt * LD_Ratio) * (IF B-SUBFYL.Sub_Status = "P" AND LL_UNITLNKD THEN 0 ELSE 1)) +
                      (ALPSUBS.Rsk_Prm  * LD_Ratio) * LD_RSKRATIO.
           END.
           /*IF GL_DEVELOP THEN MESSAGE LD_ALPFEES SKIP
                                      LD_ALPACQ  SKIP
                                      LD_ALPALOC SKIP LD_ALPRSK.*/
       END.
   END.

   ASSIGN LD_ALPFEES = ROUND(LD_ALPFEES,LI_CurRound)
          LD_ALPACQ  = ROUND(LD_ALPACQ,LI_CurRound)
          LD_ALPALOC = ROUND(LD_ALPALOC,LI_CurRound)
          LD_ALPRSK  = ROUND(LD_ALPRSK,LI_CurRound)
          LD_REFUND  = ROUND(LD_REFUND,LI_CurRound).

   IF PRODUCT.ALPRODUCT AND PRODUCT.ULPRODUCT THEN ASSIGN LD_TotNet = (LD_ALPFEES + LD_ALPACQ + LD_ALPALOC + LD_ALPRSK).

   IF LD_TotNet <> 0 THEN
      ASSIGN LD_AvgComRate = ROUND(LD_TotalAgtCom  * 100 / LD_TotNet, 2)
             LD_AvgIntRate = ROUND(LD_TotIntrodCom * 100 / LD_TotalAgtCom, 2)
             LD_AvgIntRate = (IF LD_AvgIntRate = ? THEN 0.00 ELSE LD_AvgIntRate)
             LD_AvgChgRate = ROUND(LD_TotChg       * 100 / LD_TotNet, 2).

/*   IF GL_DEVELOP THEN 
      MESSAGE LD_ALPFEES SKIP LD_ALPACQ SKIP LD_ALPALOC SKIP LD_ALPRSK SKIP 
              LD_REFUND SKIP LD_TotNet SKIP LD_AvgComRate SKIP LD_AvgIntRate SKIP LD_TotalAgtCom SKIP LD_TotIntrodCom.*/

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GETSOP MAIN-WIN 
PROCEDURE GETSOP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LDATE_SOP AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    LD_CASHVALUE = 0.
    ASSIGN ld_sop:SCREEN-VALUE = string(LD_CASHVALUE)
           ld_sop.
    DISPLAY ld_sop WITH FRAME main-frame.
    IF NOT PRODUCT.ALPRODUCT OR NOT PRODUCT.ULPRODUCT THEN RETURN "".

    FOR EACH G-UNPAID  WHERE G-UNPAID.PRM_STATUS = "U"
                         AND G-UNPAID.PRODUCT    = polcom.product
                         AND G-UNPAID.POLICY_NO  = polcom.POLICY_NO NO-LOCK,
        EACH G-SUBFYL  WHERE G-subfyl.SUB_SERNO = G-UNPAID.SerialNo 
                         AND G-SUBFYL.INCEPTION < LD_INCEPTION NO-LOCK:

        FIND A-UNPAID WHERE A-UNPAID.ReferCode = "APS#" 
                        AND A-UNPAID.SerialNo  = G-UNPAID.SerialNo
                        NO-LOCK NO-ERROR.
        IF AVAILABLE A-UNPAID THEN NEXT.
        ASSIGN LC_ACCKEY = TRIM(product.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/".
        /*LDATE_SOP = (IF G-SUBFYL.EXPIRY < LD_INCEPTION THEN G-SUBFYL.EXPIRY ELSE LD_INCEPTION).*/
        LDATE_SOP = G-SUBFYL.INCEPTION.
        RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY,"3",LDATE_SOP,OUTPUT LD_TOT_AMOUNT,OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).
        IF LD_CASHVALUE < 0 THEN DO:
            MESSAGE "Cannot Cancel Policy at this date!" SKIP(1) "Cash Value not Enough For Cancelation".
            APPLY "ENTRY" TO LD_Inception.
            RETURN "ERROR".
        END.
    END.
    
    ASSIGN LC_ACCKEY = TRIM(product.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/".
    RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY,"3",LD_Inception,OUTPUT LD_TOT_AMOUNT,OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).
    IF LD_CASHVALUE < 0 THEN DO:
       MESSAGE "Cannot Cancel Policy at this date!" SKIP(1) "Cash Value not Enough For Cancelation".
       APPLY "ENTRY" TO LD_Inception.
       RETURN "ERROR".
    END.

    ASSIGN ld_sop:SCREEN-VALUE = string(LD_CASHVALUE)
           ld_sop.
    DISPLAY ld_sop WITH FRAME main-frame.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IssueCancellation MAIN-WIN 
PROCEDURE IssueCancellation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_EndorsNo     AS INT      NO-UNDO.
DEF VAR LI_SubSerNo     AS INT      NO-UNDO.
DEF VAR LI_PolYear      AS INT      NO-UNDO.
DEF VAR LC_SubType      AS CHAR     NO-UNDO.
DEF VAR LD_ComRate      AS DEC      NO-UNDO.
DEF VAR LD_IntComRate   AS DEC      NO-UNDO.
DEF VAR LC_Collector    AS CHAR     NO-UNDO.
DEF VAR LC_SubStatus    AS CHAR     NO-UNDO.
DEF VAR LC_PaidIn       AS CHAR     NO-UNDO.
DEF VAR LR_DocRecID     AS RECID    NO-UNDO.
DEF VAR LD_RIPrem       AS DEC      NO-UNDO.
DEF VAR LD_DiscountLC   AS DEC      NO-UNDO.
DEF VAR LR_RecID        AS RECID    NO-UNDO.

ISSUE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON STOP   UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO ISSUE-BLOCK, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   ASSIGN LC_unpref    = ""
          li_unpserial = 0.
   IF LD_RefPrem < 0 THEN DO:
      RUN CheckRICessions.
      IF RETURN-VALUE <> "" THEN 
         UNDO ISSUE-BLOCK, RETURN "NO-RI-CESS".
   END.
   
   FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BRANCH THEN RETURN "NO-BRANCH".

   FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE POLGEN THEN DO:
      IF LOCKED POLGEN THEN
         UNDO ISSUE-BLOCK, RETURN "GEN-LOCKED".
      UNDO ISSUE-BLOCK, RETURN "GEN-MISSING".
   END.
   ASSIGN LI_EndorsNo       = POLGEN.End_SeqGen   + 1
          POLGEN.End_SeqGen = LI_EndorsNo
          LI_PolYear        = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
          LC_SubType        = "1"                /* Amendment  */
          LD_Expiry         = POLCOM.Next_Premium. /* POLCOM.Expiry */
   /**** DISABLE CODE
   IF POLCOM.Src_of_Bus = "0" AND
      PRODUCT.Category <> "M" AND
      LI_PolYear > 1 THEN DO:
      ASSIGN LD_ComRate = 
                (IF LI_PolYear <= (POLCOM.Com2_Period + 1)
                    THEN POLCOM.Com2_Rate
                    ELSE (IF LI_PolYear <= (POLCOM.Com2_Period + POLCOM.Com3_Period + 1)
                             THEN POLCOM.Com3_Rate
                             ELSE 0))
             LD_IntComRate = (IF LI_PolYear = 1
                                 THEN POLCOM.IntrodCom[1] 
                                 ELSE POLCOM.IntrodCom[2]).
   END.
   ELSE DO:
      ASSIGN LD_ComRate    = POLCOM.Com1_Rate
             LD_IntComRate = POLCOM.IntrodCom[1].
   END.
   ****/
   ASSIGN LD_ComRate    = LD_AvgComRate
          LD_IntComRate = LD_AvgIntRate.

   /******* UPDATE INSUREDS (if applicable) **********************/
   IF POLCOM.InsPIN > 0 THEN DO:
      /* Is it a Medical Individual Plan?
         - If so, then Create Insureds from MSMADEP,
         - Else Create 1 Record from POLCOM.InsPIN */
      IF CAN-FIND (FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                                   AND MSMADEP.Policy_No = POLCOM.Pol_SerNo) THEN DO:
         FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                            AND MSMADEP.Policy_No = POLCOM.Pol_SerNo:
             ASSIGN MSMADEP.Cancelled = yes 
                    MSMADEP.Last_Modified = TODAY
                    MSMADEP.StatusDate = LD_Inception.
             FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                            AND INSURED.Policy_No = POLCOM.Policy_No
                            AND INSURED.PIN       = MSMADEP.PIN NO-ERROR.
             IF AVAILABLE INSURED THEN
                INSURED.InsStatus = "2".             /* Not Covered */
         END.
      END.
      ELSE DO:
         FOR EACH INSURED WHERE INSURED.Product   = POLCOM.Product
                            AND INSURED.Policy_No = POLCOM.Policy_No:
            INSURED.InsStatus = "2".                 /* Not Covered */
         END.
      END.
   END.
   /******* Created SUBFYL Record ********************/
   ASSIGN LC_Collector = (IF POLCOM.Col_Code = "" OR YES
                             THEN "%" + POLCOM.Agt_Code
                             ELSE POLCOM.Col_Code).
   CASE POLCOM.Pay_Mode:
        WHEN "A" THEN DO:                /* in Account  */
             ASSIGN LC_SubStatus = "P"          /* Paid     */
                    LC_PaidIn    = "A".         /* In A/c   */
         END.
        OTHERWISE DO:
             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                    LC_PaidIn    = "0".         /* n/a      */
         END.
   END CASE. 

   IF LD_NetFirst < 0 THEN ASSIGN LC_SubType        = "7".
   CREATE SUBFYL.
   ASSIGN SUBFYL.Sub_Type    = LC_SubType
          SUBFYL.Product     = POLCOM.Product
          SUBFYL.Policy_No   = POLCOM.Policy_No
          SUBFYL.Endors_No   = LI_EndorsNo
          SUBFYL.Sub_SerNo   = - ((GI_UserNo * 1000) + INTEGER(GC_Station)).
   GET-SUBSERNO:
   REPEAT:
      FIND LAST S-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
      ASSIGN LI_SubSerNo = S-SUBFYL.Sub_SerNo + 1.
      ASSIGN SUBFYL.Sub_SerNo = LI_SubSerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
   END.
   ASSIGN SUBFYL.Sub_Type    = LC_SubType
          SUBFYL.Product     = POLCOM.Product
          SUBFYL.Policy_No   = POLCOM.Policy_No
          SUBFYL.Endors_No   = LI_EndorsNo
          SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
          SUBFYL.Cur_Code    = POLCOM.Cur_Code
          SUBFYL.Src_of_Bus  = (IF LL_TPPROD THEN "1" ELSE POLCOM.Src_of_Bus)
          SUBFYL.PIN         = POLCOM.PIN
          SUBFYL.Inception   = LD_Inception
          SUBFYL.Expiry      = LD_Expiry
          SUBFYL.Issued      = TODAY
          SUBFYL.Is_Issued   = yes
          SUBFYL.Sub_Journal = BRANCH.Sub_Journal
          SUBFYL.Sub_Status  = LC_SubStatus
          SUBFYL.Acc_Dest    = PRODUCT.Acc_Dest
          SUBFYL.Agt_Code    = POLCOM.Agt_Code
          SUBFYL.IntrodAgt   = POLCOM.IntrodAgt
          SUBFYL.Com_Rate    = LD_ComRate
          SUBFYL.IntrodComRate = LD_IntComRate
          SUBFYL.Paid_in     = LC_PaidIn
          SUBFYL.Pay_Frq     = POLCOM.Pay_Frq
          SUBFYL.Pay_Mode    = POLCOM.Pay_Mode
          SUBFYL.Who_Pays    = POLCOM.Who_Pays
          SUBFYL.Acc_PIN     = POLCOM.Acc_PIN 
          SUBFYL.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
          SUBFYL.CC_Seq      = POLCOM.CC_Seq
          SUBFYL.FC_StpCost  = LD_StpCost
          SUBFYL.FC_TaxCost  = LD_TaxCost
          SUBFYL.LC_StpCost  = LD_StpCostLC
          SUBFYL.LC_TaxCost  = LD_TaxCostLC
          SUBFYL.Discount    = LD_RefDiscount
          SUBFYL.AddDiscount = 0
          SUBFYL.FC_Net      = LD_NetFirst
          SUBFYL.FC_Charges  = LD_ChargesFirst + LD_StpTaxRef
          SUBFYL.FC_Cost     = LD_CostFirst
          SUBFYL.FC_Fixed    = LD_FixedFirst
          SUBFYL.FC_Stamps   = LD_StampsFirst
          SUBFYL.FC_Tax      = LD_TaxFirst
          SUBFYL.FC_Total    = LD_TotalFirst   + LD_StpTaxRef
          SUBFYL.LC_Net      = LD_NetLC
          SUBFYL.LC_Charges  = LD_ChargesLC    + LD_StpTaxRefLC
          SUBFYL.LC_Cost     = LD_CostLC
          SUBFYL.LC_Fixed    = LD_FixedLC
          SUBFYL.LC_Stamps   = LD_StampsLC
          SUBFYL.LC_Tax      = LD_TaxLC
          SUBFYL.LC_Total    = LD_TotalLC      + LD_StpTaxRefLC
          SUBFYL.PrmRefDate  = LD_PosIssued
          SUBFYL.AgencyNo    = INT(GC_AGENCY). 
          POLCOM.EndPrem     = POLCOM.EndPrem + "," + TRIM(STRING(LI_EndorsNo, ">>>>>>>>9"))
                                              + "," + TRIM(STRING(LI_SubSerNo, ">>>>>>>>9")).

   {insur\AddStamps.i}
   IF SUBFYL.FC_Total <> 0 OR
      SUBFYL.LC_Total <> 0 THEN DO:
      CREATE UNPAID.
      ASSIGN UNPAID.ReferCode     = (IF LC_SubType = "7" THEN "REF#" ELSE "POL#")
             UNPAID.SerialNo      = LI_SubSerNo
             UNPAID.Product       = POLCOM.Product
             UNPAID.Policy_No     = POLCOM.Policy_No
             UNPAID.ReferNo       = POLCOM.Pol_SerNo
             UNPAID.PIN           = POLCOM.Acc_PIN 
             UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
             UNPAID.Agt_Code      = POLCOM.Agt_Code
             UNPAID.DueDate       = SUBFYL.Issued
             UNPAID.Discount      = SUBFYL.Discount
             LD_DiscountLC        = ROUND((SUBFYL.Discount * LD_PolCurRate), 0)
             /* Collector Based on Mode of Payment */
             UNPAID.CollectorCode = LC_Collector
             UNPAID.Col_Code      = POLCOM.Agt_Code  /* POLCOM.Col_Code */
             UNPAID.Cur_Code      = POLCOM.Cur_Code
             UNPAID.TotalFC       = SUBFYL.FC_Total
             UNPAID.TotalLC       = SUBFYL.LC_Total
             UNPAID.DiffXchng     = 0.
      ASSIGN LC_unpref    = UNPAID.ReferCode
             li_unpserial = UNPAID.SerialNo .
      CASE SUBFYL.Sub_Status:
           WHEN "P" THEN DO:
                ASSIGN UNPAID.PaidDate    = TODAY
                       UNPAID.PaidFC      = UNPAID.TotalFC - UNPAID.Discount
                       UNPAID.PaidLC      = UNPAID.TotalLC - LD_DiscountLC
                       UNPAID.UnclearedFC = 0 
                       UNPAID.UnclearedLC = 0
                       UNPAID.Prm_Status  = "P".
            END.
           OTHERWISE DO:
                ASSIGN UNPAID.PaidDate    = ?
                       UNPAID.PaidFC      = 0
                       UNPAID.PaidLC      = 0
                       UNPAID.UnclearedFC = 0
                       UNPAID.UnclearedLC = 0
                       UNPAID.Prm_Status  = "U".
            END.
      END CASE.
/*MESSAGE LD_refund   SKIP
        LD_ChargesFirst SKIP 
        LD_StpTaxRef        SKIP
        LD_CostFirst            SKIP
        LD_FixedFirst               SKIP
        LD_StampsFirst                  SKIP
        LD_TaxFirst.*/


      IF UNPAID.TotalFC = 0 THEN 
         ASSIGN UNPAID.PaidDate   = TODAY
                UNPAID.Prm_Status = "P"
                SUBFYL.Sub_Status = "P".

      /****** IF PAID CREATE COMFYL Record ***********************/
      IF UNPAID.Prm_Status = "P" AND 
         SUBFYL.Is_Issued        
         /*By R.I. for ALProduct
         SUBFYL.Com_Rate <> 0    AND
         SUBFYL.FC_Net   <> 0  */  THEN DO:
         LC_Program = GetProgram("insur\CrSubCom.p", GL_Develop).
         RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER SUBFYL,
                                BUFFER PRODUCT, BUFFER PRODSTR).
         IF RETURN-VALUE <> "" THEN DO:
            LC_WORK = RETURN-VALUE.
            UNDO ISSUE-BLOCK, RETURN LC_WORK.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN SUBFYL.Sub_Status = "P".
   END.
   IF product.alproduct THEN DO:
       IF gl_develop THEN MESSAGE "CREATE_ALPSUBS".
       /*IF AVAILABLE unpaid THEN DO:*/
       IF LC_unpref <> "" AND li_unpserial <> 0 THEN DO:
          RUN CREATE_ALPSUBS.
          IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
       END.
       IF GL_DEVELOP THEN MESSAGE "SETTING CR-DONE = TRUE".
       RUN PRV_UNPAID.
       IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
       IF gl_develop THEN MESSAGE "Close_aps".
       RUN CLOSE_APS.
       IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
       IF NOT LL_UNITLNKD THEN DO:
            IF gl_develop THEN MESSAGE "Close_allocation".
            RUN CLOSE_ALLOCATION(LC_unpref,li_unpserial).
            IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
       END.
       ELSE DO:
           IF gl_develop THEN MESSAGE "Close_Unapid_Allocation".
           RUN CLOS_UNPALOC. 
           IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
           IF GL_DEVELOP THEN MESSAGE "Cancelling Waiting Orders".
           RUN prv_orders.
           IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
       END.
   END.

   ASSIGN LD_RIPrem = (IF PRODUCT.Category = "M"
                          THEN LD_RefPrem
                          ELSE SUBFYL.FC_Net)
          LC_Program = GetProgram("insur\RICancel.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER PRODUCT, LD_RIPrem, LI_EndorsNo).
   IF RETURN-VALUE <> "" THEN
      UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
   LR_DocRecID = ?.
   /****** Create Accounting Document *************************/        
   IF SUBFYL.Is_Issued THEN DO:
      IF SUBFYL.FC_Total <> 0 OR
         SUBFYL.LC_Total <> 0 THEN DO:
         LC_Program = GetProgram("insur\GSubAcc.p", GL_Develop).
         RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER SUBFYL, BUFFER PRODUCT,
                                0, 0, OUTPUT LR_DocRecID).
         IF RETURN-VALUE <> "" THEN DO:
            ASSIGN LC_WORK = RETURN-VALUE.
            UNDO ISSUE-BLOCK, RETURN LC_WORK.
         END.
      END.
      DO: 
         IF LD_StpTaxRef <> 0 THEN DO:   /* Generate Stamps & Taxes Document */
            ASSIGN LL_Work = (LC_Refund = "1")   /* On Agent? */
                   LC_Program = GetProgram("insur\GStpTax.p", GL_Develop).
            RUN VALUE(LC_Program) (BUFFER SUBFYL, 
                                   BUFFER PRODUCT,
                                   BUFFER SYSENV,
                                   - LD_StpTaxRef, 
                                   - LD_StpTaxRefLC,
                                   LL_Work,
                                   "C",            /* Cancellation */
                                   OUTPUT LR_RecID).
            IF RETURN-VALUE <> "" THEN DO:
               ASSIGN LC_WORK = RETURN-VALUE.
               UNDO ISSUE-BLOCK, RETURN LC_WORK.
            END.
         END.

         IF LD_AgtShare <> 0 THEN DO:
            ASSIGN LD_AgtShareLC = ROUND((LD_AgtShare * LD_CVRate), LI_LCDec)
                   LC_Program = GetProgram("insur\CrStpTax.p", GL_Develop).
            RUN VALUE(LC_Program) (BUFFER SUBFYL, LD_AgtShare,LD_AgtShareLC).
            IF RETURN-VALUE <> "" THEN DO:
               ASSIGN LC_WORK = RETURN-VALUE.
               UNDO ISSUE-BLOCK, RETURN LC_WORK.
            END.
         END.
     END.
     
     LC_Program = GetProgram("acc\ResetPayments.p", GL_Develop).
     RUN VALUE(LC_Program) (BUFFER POLCOM).
     IF LL_RollBack THEN DO:
        IF LR_DocRecID <> ? THEN DO:
           FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_DocRecID NO-LOCK NO-ERROR.
           IF NOT AVAILABLE GLDOCHDR THEN DO:
              MESSAGE "Could not Find Document!" SKIP(1)
                 VIEW-AS ALERT-BOX ERROR.
              UNDO ISSUE-BLOCK, RETURN "ERROR".
           END.
        END.   
        ASSIGN LL_WORK = no.
        MESSAGE "ROLL-BACK OPTION" SKIP(1)
                "Commit Transaction?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Roll-Back Option..."
         UPDATE LL_WORK.
        IF NOT LL_Work THEN DO:
           LC_Work = GC_Dir + "GLDocErr.txt".
           IF LR_DocRecID <> ? THEN
           RUN acc\gl\R-AcDoc.p (RECID(GLDOCHDR), OUTPUT LC_WORK).
           RUN DumpRIRecords.
           RUN util\ViewFilD.w (LC_WORK).
           IF LD_StpTaxRef <> 0 THEN DO:
              RUN acc\gl\R-AcDoc.p (LR_RecID, OUTPUT LC_WORK).
              RUN util\ViewFilD.w (LC_WORK).
           END.
           UNDO ISSUE-BLOCK, RETURN "ERROR".
        END.
     END.
   END.
      
   /****** Create DOCPRINT Record *************************/        
   IF SUBFYL.Is_Issued THEN DO:
      LC_Program = GetProgram("insur\CrPrnDoc.p", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM,
                             "11",         /* Policy Cancellation */
                             SUBFYL.Sub_SerNo, "").
      IF RETURN-VALUE <> "" THEN
         UNDO ISSUE-BLOCK, RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenOCoverQuery MAIN-WIN 
PROCEDURE OpenOCoverQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* MESSAGE "O/C Query" SKIP(1)
           "Certificate:" POLCOM.Product "/" POLCOM.Policy_No "-" POLCOM.Policy_Seq SKIP
           " Policy s/n:" POLCOM.Pol_SerNo. */
   OPEN QUERY SUBFYL-BRW
        FOR EACH SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                          AND SUBFYL.Policy_No = POLCOM.Policy_No 
                          AND SUBFYL.FC_Net <> 0 NO-LOCK,
            EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo
                            AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq NO-LOCK.
   IF AVAILABLE SUBFYL THEN DO:
      GET FIRST SUBFYL-BRW.
      REPOSITION SUBFYL-BRW TO RECID RECID(SUBFYL) NO-ERROR.
   END.
   APPLY "ENTRY" TO SUBFYL-BRW.
   APPLY "VALUE-CHANGED" TO SUBFYL-BRW.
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
   OPEN QUERY SUBFYL-BRW
        FOR EACH SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                          AND SUBFYL.Policy_No = POLCOM.Policy_No 
                          AND SUBFYL.FC_Net <> 0 NO-LOCK,
            EACH B-POLCOM OF SUBFYL NO-LOCK
              BY SUBFYL.Issued DESCENDING.
   IF AVAILABLE SUBFYL THEN DO:
      GET FIRST SUBFYL-BRW.
      REPOSITION SUBFYL-BRW TO RECID RECID(SUBFYL) NO-ERROR.
   END.
   APPLY "ENTRY" TO SUBFYL-BRW.
   APPLY "VALUE-CHANGED" TO SUBFYL-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-SUBFYL-BRW MAIN-WIN 
PROCEDURE OVC-SUBFYL-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE SUBFYL THEN DO:
       RUN lib\GetFull.p ("_SUB-STATUS", SUBFYL.Sub_Status, "0", no, OUTPUT LC_Status).
       ASSIGN SUBFYL.FC_Total:BGCOLOR = 1
              SUBFYL.LC_Total:BGCOLOR = 1.
       DISPLAY {&LIST-5}
          WITH FRAME MAIN-FRAME.
    END.
    ELSE DO:
       ASSIGN B_Reports:SENSITIVE = no.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PLACE_ORDER MAIN-WIN 
PROCEDURE PLACE_ORDER :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
DEF VAR LD_FEES      AS DEC      NO-UNDO.
DEF VAR LD_ACQ       AS DEC      NO-UNDO.
DEF VAR LD_ALOC      AS DEC      NO-UNDO.
DEF VAR LD_RSK       AS DEC      NO-UNDO.
DEF VAR LD_Ratio     AS DEC      NO-UNDO.
DEF BUFFER UNPAID  FOR UNPAID.
FOR EACH TT-ALPSUBS:
    DELETE TT-ALPSUBS.
END.
ASSIGN LD_FEES = 0
       LD_ACQ  = 0
       LD_ALOC = 0
       LD_RSK  = 0.

FOR EACH B-SUBFYL WHERE B-SUBFYL.Product = POLCOM.Product
                    AND B-SUBFYL.Policy_No = POLCOM.Policy_No
                    AND B-SUBFYL.FC_Net <> 0
                    AND B-SUBFYL.Inception >= POLCOM.Inception
                    AND (B-SUBFYL.Expiry = ? OR B-SUBFYL.Expiry > LD_Inception) 
                  NO-LOCK,
       EACH B-POLCOM WHERE B-POLCOM.POL_SERNO = B-SUBFYL.POL_SERNO AND (NOT PRODUCT.Open_Cover OR 
                    (PRODUCT.Open_Cover AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq)) NO-LOCK:
       ASSIGN LD_Ratio = 1.
       IF B-SUBFYL.Inception < LD_Inception AND B-SUBFYL.Expiry <> ? THEN
          LD_Ratio = (B-SUBFYL.Expiry - LD_Inception) / (B-SUBFYL.Expiry - B-SUBFYL.Inception).
       
       FIND ALPSUBS WHERE ALPSUBS.SerialNo  = SUBFYL.Sub_SerNo
                      AND ALPSUBS.ReferCode = (IF SUBFYL.Sub_Type = "7" THEN "REF#" ELSE "POL#")
                    NO-LOCK NO-ERROR.
       IF AVAILABLE ALPSUBS THEN DO:
           ASSIGN LD_FEES  = (ALPSUBS.Fees_ins * LD_Ratio)
                  LD_ACQ   = (ALPSUBS.Acq_Ins  * LD_Ratio) 
                  LD_ALOC  = (ALPSUBS.Aloc_amt * LD_Ratio)
                  LD_RSK   = (ALPSUBS.Rsk_Prm  * LD_Ratio).

           FIND UNPAID WHERE UNPAID.ReferCode  = ALPSUBS.ReferCode
                         AND UNPAID.SerialNo   = ALPSUBS.SerialNo
                       NO-LOCK NO-ERROR.
           IF AVAILABLE UNPAID THEN DO:
               CREATE  TT-ALPSUBS.
                   ASSIGN  TT-ALPSUBS.ReferCode    = UNPAID.REFERCODE 
                           TT-ALPSUBS.SerialNo     = UNPAID.SerialNo
                           TT-ALPSUBS.Pol_SerNo    = polcom.pol_serno
                           TT-ALPSUBS.Policy_No    = polcom.policy_no
                           TT-ALPSUBS.Product      = polcom.product
                           TT-ALPSUBS.AgencyNo     = POLCOM.AgencyNo
                           TT-ALPSUBS.Cur_Code     = POLCOM.CUR_CODE
                           TT-ALPSUBS.Endors_No    = SUBFYL.Endors_No
                           TT-ALPSUBS.Inception    = subfyl.inception
                           TT-ALPSUBS.Issued       = subfyl.issued
                           TT-ALPSUBS.CPT_REF      = ""
                           TT-ALPSUBS.POL_ACC_NO   = ""
                           TT-ALPSUBS.Cr_acc_done  = NO
                           TT-ALPSUBS.Prem_no      = 0
                           TT-ALPSUBS.Fees_bank    = 0
                           TT-ALPSUBS.Acq_bank     = 0 
                           TT-ALPSUBS.InsAge       = 0
                           TT-ALPSUBS.Fees_ins     = LD_ALPFEES 
                           TT-ALPSUBS.Acq_Ins      = LD_ALPACQ 
                           TT-ALPSUBS.Aloc_amt     = LD_ALPALOC 
                           TT-ALPSUBS.Rsk_Prm      = LD_ALPRSK 
                           TT-ALPSUBS.Fundcode     = smaalp.PrmFnd 
                           TT-ALPSUBS.Issu_Type    = subfyl.sub_type /*"{1}"*/
                           TT-ALPSUBS.Pol_year     = SMAALP.Pol_year
                           TT-ALPSUBS.Status_date  = TODAY
                           TT-ALPSUBS.Sub_Status   = UNPAID.Prm_Status.         
               RUN INSUR\FUNDS\ALP-PLCUNPORDR.P(BUFFER UNPAID).
               IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
           END.
       END.
END.
RETURN "".*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintCancel MAIN-WIN 
PROCEDURE PrintCancel :
/*------------------------------------------------------------------------------
  Purpose:   Print Cancellation Premium Ventilation  
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE prv_orders MAIN-WIN 
PROCEDURE prv_orders :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RUN INSUR\FUNDS\ALPCANCELORDER.P(product.product,polcom.policy_no,LI_PIN).
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
/*
DEF VAR LC_KEYACC       AS CHAR     NO-UNDO.
DEF VAR LL_CHANGE       AS LOG      NO-UNDO.
DEF VAR LC_ordstat      AS CHAR     NO-UNDO.
DEF VAR LI              AS INT      NO-UNDO.
DEF VAR LD_HOLDAMT      AS DEC      NO-UNDO.

DEF BUFFER B-ORDHDR FOR ORDHDR.
DEF BUFFER B-ORDDET FOR ORDDET.

ASSIGN LC_KEYACC = TRIM(product.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/"
       LC_ordstat = "W,U".
PRV-ORDER:
DO TRANSACTION 
    ON ERROR  UNDO PRV-ORDER, RETURN "ERROR"
    ON ENDKEY UNDO PRV-ORDER, RETURN "ERROR"
    ON STOP   UNDO PRV-ORDER, RETURN "ERROR"
    ON QUIT   UNDO PRV-ORDER, RETURN "ERROR":
    ASSIGN LL_CHANGE = YES.
    DO LI = 1 TO NUM-ENTRIES(LC_ORDSTAT):
      FOR EACH ordhdr WHERE ORDHDR.OrdHdr_Status = ENTRY(LI,LC_ORDSTAT)
                        AND ORDHDR.Acc_Key       BEGINS LC_KEYACC 
                        AND ORDHDR.PIN           = LI_PIN NO-LOCK:
        FOR EACH orddet WHERE ORDdet.Fiscal_Year = ORDHDR.Fiscal_Year
                          AND ORDdet.Station_No  = ORDHDR.Station_No
                          AND ORDdet.Order_No    = ORDHDR.Order_No NO-LOCK:
             FIND B-ORDdet WHERE RECID(B-ORDdet) = RECID(ORDdet) EXCLUSIVE NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-ORDdet THEN DO:
                    IF LOCKED B-ORDdet THEN UNDO PRV-order, RETURN "Orderdet is Locked".
                    UNDO PRV-order, RETURN "Order not Found".
             END.
             IF B-ORDDET.OrdDet_Status = "P" THEN ASSIGN LL_CHANGE = NO.
             ASSIGN B-ORDDET.OrdDet_Status = (IF B-ORDDET.OrdDet_Status <> "P" THEN "C" ELSE B-ORDDET.OrdDet_Status)
                    B-ORDDET.OrdDet_SDate  = (IF B-ORDDET.OrdDet_Status <> "P" THEN TODAY ELSE B-ORDDET.OrdDet_SDate).
        END.
        
        FIND B-ORDHDR WHERE RECID(B-ORDHDR) = RECID(ORDHDR) EXCLUSIVE NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-ORDHDR THEN DO:
               IF LOCKED B-ORDHDR THEN UNDO PRV-order, RETURN "Orderhdr is Locked".
               UNDO PRV-order, RETURN "Order not Found".
        END.
        ASSIGN B-ORDHDR.OrdHdr_Status = (IF LL_CHANGE THEN "C" ELSE "P")
               B-ORDHDR.OrdHdr_SDATE  = TODAY.
      END.
    END.
    FOR EACH FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = GC_FISCAL 
                       AND FUNDBAL.PIN         = LI_PIN
                       AND FUNDBAL.ACC_KEY     BEGINS LC_KEYACC NO-LOCK:
        ASSIGN LD_HOLDAMT = FUNDBAL.FD_HoldUNIT[14].
        IF LD_HOLDAMT <> 0 THEN DO:
           RUN INSUR\FUNDS\SETFUNDHOLD.P ("R",FUNDBAL.PIN,FUNDBAL.ACC_KEY,FUNDBAL.FUNDCODE,FUNDBAL.ACC_CURCODE,
                                           TODAY,LD_HOLDAMT).
           IF RETURN-VALUE <> "" THEN 
              UNDO PRV-order, RETURN "Could not Release Hold".
        END.
    END.
END.          */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRV_UNPAID MAIN-WIN 
PROCEDURE PRV_UNPAID :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER UNPAID FOR UNPAID.

FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                  AND UNPAID.Product    = PRODUCT.PRODUCT
                  AND UNPAID.Policy_No  = polcom.policy_no NO-LOCK:
    FIND ALPSUBS WHERE ALPSUBS.ReferCode  = UNPAID.ReferCode
                   AND ALPSUBS.SerialNo   = UNPAID.SerialNo
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF AVAILABLE ALPSUBS THEN ASSIGN ALPSUBS.Cr_acc_done = YES.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RefundCost MAIN-WIN 
PROCEDURE RefundCost :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER dRefCost AS DEC NO-UNDO.
DEF VAR dRatio AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   dRefCost = 0.
   FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                     AND SUBFYL.Policy_No = POLCOM.Policy_No 
                     AND SUBFYL.FC_Net    > 0
                     AND SUBFYL.Expiry    > ld_inception 
                     /*AND SUBFYL.Inception >= POLCOM.Inception*/ NO-LOCK,
       EACH C-POLCOM WHERE C-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK:
       /*IF C-POLCOM.Policy_Seq MODULO 100 > 0 THEN NEXT.*/
       
/* FOR NOW we'll consider PRORATA
       dRatio = (LD_NewDate - C-POLCOM.Inception) /
                        (C-POLCOM.Expiry - C-POLCOM.Inception).
       */

       dRatio = (SUBFYL.Expiry - LD_Inception) /
                        (SUBFYL.Expiry - SUBFYL.Inception).
       
       dRefCost = dRefCost + (SUBFYL.FC_Cost * dRatio).
       /*
       MESSAGE "Cost:" dRefCost SKIP(1)
               "P/Cost:" C-POLCOM.Policy_Cost "x" dRatio SKIP(1)
               STRING(LD_NewDate,"99/99/9999") SKIP(1)
               . */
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
DEF VAR LD_FIRST_UNP AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_MinInception = POLCOM.Inception
          LD_MaxInception = POLCOM.Next_Premium
          LD_Inception    = LD_MaxInception
          LD_Expiry       = POLCOM.Next_Premium /* POLCOM.Expiry */
          LL_Floating     = no
          LI_FCRoundUp    = POLCOM.RoundTo
          LI_NCopy        = POLCOM.Nbr_Copies
          LD_OurShare:LABEL = "Stp/Tax on " + CAPS(GC_CoDir)
          LL_Work = LC_REFUND:REPLACE("on " + CAPS(GC_CoDir) + " a/c", "", "on our Own a/c").
   FIND FIRST SUBFYL WHERE SUBFYL.Product    = POLCOM.PRODUCT
                       AND SUBFYL.Policy_No  = POLCOM.POLICY_NO
                       AND SUBFYL.Sub_Status = "W" NO-LOCK NO-ERROR.
   IF AVAILABLE SUBFYL OR LOCKED SUBFYL THEN DO:
       MESSAGE "Cannot Cancel Policy!!" SKIP(1) "Policy Has Premium Waiting".
       RETURN "error".
   END.
   {insur\PackageMbr.i LL_Package}
   IF PRODUCT.Long_Term AND PRODUCT.Prod_Scod <> "X" THEN
      LD_MinInception = (IF POLCOM.EndInception = ?
                             THEN POLCOM.Inception
                             ELSE POLCOM.EndInception).
    
   IF PRODUCT.ALPRODUCT  THEN DO:
      run insur\prod\alpgetstr.p(polcom.product,polcom.Str_No,"UnitLnkPlan",polcom.cur_code,OUTPUT LC_work).
      IF RETURN-VALUE <> "" THEN LC_WORK = "NO".
      IF LC_WORK = "NO" THEN LL_UNITLNKD = NO.
                        ELSE LL_UNITLNKD = YES.
      ASSIGN LD_FIRST_UNP = POLCOM.NEXT_PREMIUM.
      FOR EACH SUBFYL WHERE SUBFYL.Product    = POLCOM.PRODUCT
                        AND SUBFYL.Policy_No  = POLCOM.POLICY_NO
                        AND SUBFYL.Sub_Status = "U" NO-LOCK:
          IF SUBFYL.Inception < LD_FIRST_UNP THEN LD_FIRST_UNP = SUBFYL.Inception.
      END.
      ASSIGN LD_MinInception = LD_FIRST_UNP.
      FOR EACH SUBFYL WHERE SUBFYL.Product    = POLCOM.PRODUCT
                        AND SUBFYL.Policy_No  = POLCOM.POLICY_NO
                        AND SUBFYL.Sub_Status = "P" NO-LOCK 
                        BREAK BY SUBFYL.Inception:
          IF SUBFYL.Inception < LD_FIRST_UNP THEN LD_MinInception = SUBFYL.Inception.
      END.
      FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SMAALP THEN RETURN "Could Not Find SMAALP Record".
   END.
   /*IF GL_DEVELOP THEN MESSAGE "LD_MinInception: " LD_MinInception SKIP "POLCOM.FIRSTInception: " POLCOM.FIRSTInception.*/
   IF PRODUCT.Category = "M" THEN DO:
      ASSIGN LD_MaxInception  = POLCOM.Inception
             LD_Inception     = POLCOM.Inception
             LD_FloatingRatio = 0.
             
      IF PRODUCT.Open_Cover THEN DO:
         FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo 
                       AND POLSMA.SMA_No    = 1 NO-LOCK NO-ERROR.
         IF AVAILABLE POLSMA THEN DO:
            ASSIGN LL_Floating = (POLSMA.OpenCover = "2").
            IF LL_Floating THEN DO:   /* Floating */
               LD_FloatingRatio = (POLSMA.TotalLimit - POLSMA.TotalUsed) / POLSMA.TotalLimit.
               FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type  = "1"
                                        AND MAIN-BUFFER.Product   = POLCOM.Product
                                        AND MAIN-BUFFER.Policy_No = POLCOM.Policy_No
                                        AND MAIN-BUFFER.Policy_Seq > 0 
                                        AND MAIN-BUFFER.Status_Code = "I" NO-LOCK NO-ERROR.
               IF AVAILABLE MAIN-BUFFER THEN
                  ASSIGN LD_Inception    = MAIN-BUFFER.Inception + 1
                         LD_MinInception = LD_Inception
                         LD_MaxInception = LD_Inception. /* MAIN-BUFFER.Expiry. */
            END. 
         END.
      END. 
      IF NOT PRODUCT.Open_Cover OR LL_Floating THEN
         RUN OpenQuery.
      ELSE DO:
         RUN OpenOCoverQuery.
      END.
   END.
   ELSE DO:
      RUN OpenQuery.
   END.
    
   /********* added by Lina ***********/
   RUN lib\CanDoIt.p  ("{&MODULE}","RFD-CHARGES", OUTPUT LL_Rfd_charges).
   LD_RefCharges:SENSITIVE = LL_Rfd_charges.
   /**********************************/
 
   IF POLCOM.Src_Of_Bus = "1" THEN DO:
      ASSIGN LD_Cost:SENSITIVE = no
             LD_RefCharges:SENSITIVE = no.
   END.
   IF LL_Package THEN DO:
      DISPLAY LL_Package.
      ENABLE LL_Package.
   END.
   LD_Inception = ?.
   DISPLAY LD_Inception.
   IF LL_FleetPolicy THEN DO:
      DISPLAY LL_FleetPolicy.
      ENABLE  LL_FleetPolicy.
   END.
   RUN CheckUW.
   RUN GetCommissions.
   IF RETURN-VALUE = "ERROR" THEN ASSIGN Bn_Cancel:SENSITIVE = no.
   APPLY "ENTRY" TO LD_Inception.
   APPLY "VALUE-CHANGED" TO SUBFYL-BRW.
   DISABLE Bn_Cancel WITH FRAME MAIN-FRAME.
   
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
DEF VAR cFleetMain AS CHAR NO-UNDO.
DEF VAR lFleetMbr  AS LOG  NO-UNDO.
DEF VAR iFleetStrNo AS INT NO-UNDO.
DEF VAR cFleetStr  AS CHAR NO-UNDO.

/*RUN LIB\GETPARAM.P("_SYSTEM.INI","LOCAL_CUR",OUTPUT LC_LC).
IF LC_LC = "" OR RETURN-VALUE <> "" THEN LC_LC = "01".

RUN LIB\GETPARAM.P("_SYSTEM.INI","CONTROL_CUR",OUTPUT LC_CC).
IF LC_CC = "" OR RETURN-VALUE <> "" THEN LC_CC = "02".*/

DO WITH FRAME MAIN-FRAME:
  FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
  {insur\GetRound.i POLCOM.Cur_Code LI_RoundMaxFC}
  {insur\GetRound.i POLCOM.Cur_Code LI_RoundMaxLC}
  RUN lib\ProdExt.p ("_NO-FIXED-STAMPS", POLCOM.Product, OUTPUT lNoFixedStamps).
  ASSIGN LC_Product      = PRODUCT.Prod_Desc
         LL_ShortPerDays = (PRODUCT.ShortPeriod = "D")
         LI_PIN          = PERSONS.PIN
         LC_PINName      = {incl\FullName.i}
         LI_Insured      = POLCOM.InsPIN
         LI_PolSerNo     = POLCOM.Pol_SerNo
         LC_InsuredName  = ""
         LC_WORK         = STRING(POLCOM.Policy_Seq,"9999")
         LI_Year         = INTEGER(SUBSTR(LC_WORK,1,2))
         LI_Work         = INTEGER(SUBSTR(LC_WORK,3,2))
         LL_Proposal     = (POLCOM.Rec_Type = "0")
         LL_Amendment    = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
         P_Action        = "View"
         LL_Done         = no
         LC_Work         = "Policy"
         LC_Editor = "Start by Entering a Cancellation Date..."
         LL_OpenCover    = no.
  IF PRODUCT.Category = "M" AND 
     PRODUCT.Open_Cover THEN DO:
     ASSIGN LL_Amendment  = no
            POLCOM.Policy_Seq:TOOLTIP = "Certificate No"
            LL_OpenCover  = yes.
     IF POLCOM.Policy_Seq = 0 THEN
        LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System) - " ELSE " - ").
     ELSE
        LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9")) + " - ".
  END.
  ASSIGN MAIN-WIN:TITLE = "Cancel " + LC_Work.

  IF LI_Insured = LI_PIN THEN
     LC_InsuredName = LC_PINName.
  ELSE DO:
     IF LI_Insured > 0 THEN
        RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
  END.
  RUN lib\GetAName.p (POLCOM.Agt_Code, no, OUTPUT LC_AgtName).

  RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  ASSIGN LC_LocalCY = ENTRY(2,LC_Work)
         LI_LCDec  = INTEGER(ENTRY(3,LC_Work))
         LI_LCDec  = (IF GC_CoDir = "Nisr" THEN LI_LCDec ELSE 0).

  RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
         LC_CurShort = ENTRY(2,LC_Work)
         LI_CurRound = INTEGER(ENTRY(3,LC_Work)).
  RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  ASSIGN LD_CostFC = ROUND(PRODSTR.LC_Cost_End / LD_PolCurRate, 2)
         LD_Cost   = LD_CostFC.

  /* Get Rounding Data */
  IF POLCOM.Src_of_Bus = "1" THEN
     ASSIGN LI_RoundUp = 0
            LI_RoundLC = 0.
  ELSE DO:
    /* LC_Work = "01".
     insur\GetRound.i LC_WORK         LI_RoundLC
     insur\GetRound.i POLCOM.Cur_Code LI_RoundUp */
    ASSIGN LI_RoundUp = POLCOM.RoundTo
           LI_RoundLC = POLCOM.RoundTo.
    IF POLCOM.Cur_Code <> "01" THEN LI_RoundLC = 1.
  END.
  /* SYSENV */
  FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
    RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "NO-SYSENV-C/Y".
    ASSIGN LC_CCurCode = ENTRY(2,LC_Work).
    RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
    ASSIGN LD_1CopyLC   = SYSENV.LC_Fxd_Stp
           LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
           LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
           LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
           LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1")).

  /* PRODSTR */
    {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
    {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}  

     ASSIGN LL_TaxExempt = POLCOM.Computation
            LL_StpExempt = POLCOM.StpExempt
            LD_StpRate   = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
            LD_TaxRate   = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
            LC_Program = GetProgram("insur\SuspDays.p", GL_Develop).
    RUN VALUE(LC_Program) (BUFFER POLCOM, OUTPUT LI_SuspDays).
    IF PRODUCT.FleetPolicy THEN DO:    /* Is it a Fleet Policy? */
       {insur\FleetPolicy.i LL_FleetPolicy}
       IF LL_FleetPolicy THEN DO:
          ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy".
       END.
       ELSE DO:
          LC_Program = GetProgram("insur\GetFleetData.p", GL_Develop).
          RUN VALUE(LC_Program) (BUFFER POLCOM, OUTPUT lFleetMbr,
                                 OUTPUT cFleetMain, OUTPUT cFleetStr, OUTPUT iFleetStrNo).
          IF RETURN-VALUE <> "" THEN RETURN "NO-FLEET-MAIN".
          LL_FleetPolicy = lFleetMbr.
          IF LL_FleetPolicy THEN DO:
             ASSIGN LL_FleetPolicy:LABEL = "Fleet Member (" + cFleetMain + ")".
          END.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTaxRefund MAIN-WIN 
PROCEDURE SetTaxRefund :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME.
   IF LL_RefundTaxes THEN DO:
      RUN GetCommissions.
      ASSIGN LD_TotalAgtCom = LD_TotalAgtCom +
                              ROUND(LD_RefPrem * LD_AvgComRate / 100, LI_CurRound).
      VIEW LC_Refund LD_CanRefund LD_TotalAgtCom LD_AvgComRate LD_AgtSHare LD_OurShare 
        IN FRAME MAIN-FRAME.
      ENABLE LC_Refund WITH FRAME MAIN-FRAME.
      /*
      IF LD_TotalAgtCom = 0 THEN DO:
         ASSIGN LC_Refund = "2"
                LC_Refund:SCREEN-VALUE = "2".
                LL_Work = LC_Refund:DISABLE("on Agent's a/c").
      END.
      ELSE DO:
         LL_Work = LC_Refund:ENABLE("on Agent's a/c").
      END. 
      */
      IF LC_Refund = "1" AND /* on Agent */
         ABSOLUTE(LD_TotalAgtCom) < ABSOLUTE(LD_CanRefund) AND
         LL_AgentWarning THEN DO:
         MESSAGE "ATTENTION!" SKIP(1)
                 "Agent's Commission is < Refundable Amount!" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
      ASSIGN LC_Refund.
      IF LC_Refund = "2" THEN DO:
         ASSIGN LD_AgtShare = 0
                LD_AgtShareLC = 0
                LD_OurShare = ABSOLUTE(LD_CanRefund).
      END.
      ELSE DO:
         ASSIGN /* LD_AgtShare = MINIMUM(ABSOLUTE(LD_CanRefund), LD_TotalAgtCom) */
                LD_AgtShare = ABSOLUTE(LD_CanRefund)
                LD_OurShare = ABSOLUTE(LD_CanRefund) - LD_AgtShare.
      END.
      DISPLAY LC_Refund WITH FRAME MAIN-FRAME.
      ENABLE  LC_Refund WITH FRAME MAIN-FRAME.
      ASSIGN LD_StpTaxRef   = LD_CanRefund
             LD_StpTaxRefLC = LD_CanRefundLC.
      DISPLAY LD_CanRefund LD_TotalAgtCom LD_AvgComRate LD_AgtSHare LD_OurShare
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE LC_Refund LD_CanRefund LD_AvgComRate LD_TotalAgtCom LD_AgtSHare LD_OurShare 
        IN FRAME MAIN-FRAME.
      ASSIGN LD_StpTaxRef   = 0
             LD_StpTaxRefLC = 0
             LD_AgtShare  = 0 LD_AgtShareLC  = 0 LD_OurShare = 0.             
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

