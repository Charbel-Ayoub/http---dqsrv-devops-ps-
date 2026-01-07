&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolPrem.w
 Description: Premium Computation
*/

CREATE WIDGET-POOL.

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE  BAS-Policy       (POLCOM.AgencyNo > 100 AND POLCOM.AgencyNo < 501)
&SCOPED-DEFINE GUI-RUN          "YES"
&SCOPED-DEFINE FIXED-STP-EXEMPT (GC_CoDir <> "ADIR")
&SCOPED-DEFINE MODULE           POLPAYM
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE RETURN-LIST      POLCOM.Pay_Frq, LL_TaxExempt, LL_StpExempt
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE GovernmentAgency "9900"
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}
{incl\GetProg.i}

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
 DEF VAR LI_UWLevel    AS INT  INIT 3   NO-UNDO.
 DEF VAR lMainFleet AS LOG NO-UNDO.
 DEF VAR lFleetMbr AS LOG NO-UNDO.
 DEF VAR cFleetMain AS CHAR NO-UNDO.
 DEF VAR cFleetStr AS CHAR NO-UNDO.
 DEF VAR iFleetStrNo AS INT NO-UNDO.
 DEF VAR ENTITY-RECID AS RECID NO-UNDO.
 DEF VAR P_Action     AS CHAR  INIT "View" NO-UNDO.
 FIND POLCOM WHERE /* POLCOM.Rec_Type = "1"  
               and polcom.product = "HGB"
               AND polcom.Policy_No = 39628 */
               POLCOM.Pol_SerNo = 120814
               NO-ERROR.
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

DEF VAR LI_AgtPIN     AS INT  NO-UNDO.
DEF VAR LC_FrqList    AS CHAR NO-UNDO.
DEF VAR LC_Frq        AS CHAR NO-UNDO.
DEF VAR LD_CYDate     AS DATE NO-UNDO.
DEF VAR LI_NbrPaym    AS INT NO-UNDO.
DEF VAR LD_FrqChg     AS DEC NO-UNDO.
DEF VAR LD_Total      AS DEC NO-UNDO.
DEF VAR LD_1CopyLC    LIKE SYSENV.LC_Fxd_Stp NO-UNDO.
DEF VAR LD_Charges    AS DEC NO-UNDO.
DEF VAR LD_Tax        AS DEC NO-UNDO.
DEF VAR LD_Stamps     AS DEC NO-UNDO.
DEF VAR LD_StampsRate AS DEC NO-UNDO.
DEF VAR LD_MunTaxRate AS DEC NO-UNDO.
DEF VAR LD_StpRate    AS DEC NO-UNDO.
DEF VAR LD_TaxRate    AS DEC NO-UNDO.
DEF VAR LI_RoundUp    AS INT NO-UNDO.
DEF VAR LI_RoundLC    AS INT NO-UNDO.
DEF VAR LL_Proposal   AS LOG NO-UNDO.
DEF VAR LD_PolicyCost AS DEC NO-UNDO.
DEF VAR LL_NoPolCost  AS LOG NO-UNDO.
DEF VAR LI_RoundFixed AS INT NO-UNDO.
DEF VAR LC_Program    AS CHAR NO-UNDO.
DEF VAR LI_StpFrq     AS INT NO-UNDO.
DEF VAR LI_TaxFrq     AS INT NO-UNDO.
DEF VAR LI_RoundMaxFC AS INT NO-UNDO.
DEF VAR LI_RoundMaxLC AS INT NO-UNDO.
DEF VAR LL_AllowEdit  AS LOG NO-UNDO.
DEF VAR LD_OldPrem    AS DEC NO-UNDO.
DEF VAR LD_NewPrem    AS DEC NO-UNDO.
DEF VAR LL_OCAmendment AS LOG NO-UNDO.
DEF VAR LC_OldPayFrq  AS CHAR NO-UNDO.
DEF VAR LD_OldExpiry  AS DATE NO-UNDO.
DEF VAR LD_OldNxtPrm  AS DATE NO-UNDO.
DEF VAR LL_AllowFrq   AS LOG  NO-UNDO.
DEF VAR LL_OldSystem  AS LOG  NO-UNDO.
DEF VAR LL_FxdStpExempt AS LOG  NO-UNDO.
DEF VAR LI_LCDec      AS INT NO-UNDO.
DEF VAR LI_CurDec     AS INT NO-UNDO.
DEF VAR LD_RoundUp    AS DEC NO-UNDO.
DEF VAR LL_ShortPerDays AS LOG NO-UNDO.
DEF VAR LL_OnePayCheck AS LOG NO-UNDO.
DEF VAR LL_BASSource    AS LOG NO-UNDO.
DEF VAR LD_OldChargesPct AS DEC NO-UNDO.

DEF BUFFER B-POLCOM   FOR POLCOM.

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
POLCOM.Pay_Mode POLCOM.OldSystem POLCOM.PremFormat 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LL_Renewable LL_Renewal B_Done LL_Amendment ~
Btn_CPrem 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.Pay_Mode POLCOM.OldSystem POLCOM.Pay_Frq POLCOM.Nbr_Copies ~
POLCOM.ChargesPct POLCOM.Net_Premium POLCOM.Charges POLCOM.Policy_Cost ~
POLCOM.Fixed_Stamps POLCOM.Stamps POLCOM.PremFormat POLCOM.Tax ~
POLCOM.Total_Premium POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product ~
POLCOM.Proposal POLCOM.Inception POLCOM.Expiry POLCOM.Endors_No ~
POLCOM.EndInception POLCOM.Next_Premium 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LL_Renewable LL_Renewal LL_Amendment ~
LL_TaxExempt LL_StpExempt LC_PremiumHdr LI_FCRoundUp LI_LCRoundUp ~
LD_NetFirst LD_NetLC LD_NetFrq LD_ChargesFirst LD_ChargesLC LD_ChargesFrq ~
LD_CostFirst LD_CostLC LD_CostFrq LD_FixedFirst LD_FixedLC LD_FixedFrq ~
LD_StampsFirst LD_StampsLC LD_StampsFrq LD_TaxFirst LD_TaxLC LD_TaxFrq ~
LD_TotalFirst LD_TotalLC LD_TotalFrq LI_PIN LC_PINName LC_Product ~
LI_Insured LC_InsuredName LC_CurCode LD_Discount LC_PremHdr LD_Multiplier ~
LD_FPremFrom LD_FPremTo LD_CYRate LC_CYShort LC_CYShort1 LC_LCCYShort ~
LC_CYShort2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.Pay_Mode ~
LL_Renewal LL_Amendment LL_TaxExempt LL_StpExempt POLCOM.Net_Premium ~
LD_NetFirst LD_NetLC LD_NetFrq POLCOM.Charges LD_ChargesFirst LD_ChargesLC ~
LD_ChargesFrq POLCOM.Policy_Cost LD_CostFirst LD_CostLC LD_CostFrq ~
POLCOM.Fixed_Stamps LD_FixedFirst LD_FixedLC LD_FixedFrq POLCOM.Stamps ~
LD_StampsFirst LD_StampsLC LD_StampsFrq POLCOM.Tax LD_TaxFirst LD_TaxLC ~
LD_TaxFrq POLCOM.Total_Premium LD_TotalFirst LD_TotalLC LD_TotalFrq LI_PIN ~
LC_PINName POLCOM.Policy_No POLCOM.Product LC_Product POLCOM.Proposal ~
LI_Insured LC_InsuredName POLCOM.Inception LC_CurCode POLCOM.Expiry ~
POLCOM.EndInception LD_Discount LD_CYRate LC_CYShort LC_CYShort1 ~
LC_LCCYShort LC_CYShort2 POLCOM.Next_Premium 
&Scoped-define List-2 POLCOM.Pay_Frq POLCOM.Nbr_Copies POLCOM.ChargesPct ~
POLCOM.PremFormat 
&Scoped-define List-3 POLCOM.Next_Premium 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_EditPremium 
     LABEL "Change Premium" 
     SIZE 20.2 BY 1 TOOLTIP "Change Amendment Premium"
     FONT 4.

DEFINE BUTTON Bn_PrintingMode 
     LABEL "Change" 
     SIZE 13.6 BY 1 TOOLTIP "Change Premium Printing Format"
     FONT 4.

DEFINE BUTTON Btn_CPrem 
     LABEL "Premium / Cover" 
     SIZE 19 BY 2.1
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "D o n e":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 37 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CYShort AS CHARACTER FORMAT " X(6)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Policy C/Y"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CYShort1 AS CHARACTER FORMAT " X(6)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Policy C/Y"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CYShort2 AS CHARACTER FORMAT " X(6)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Policy C/Y"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 53.6 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LCCYShort AS CHARACTER FORMAT " X(6)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Local C/Y"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 58 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PremHdr AS CHARACTER FORMAT " X(256)":U INITIAL " F i r s t   P r e m i u m" 
      VIEW-AS TEXT 
     SIZE 26.8 BY .81
     BGCOLOR 3 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_PremiumHdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 20.2 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 58 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_ChargesFirst AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_ChargesFrq AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_ChargesLC AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_CostFirst AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_CostFrq AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_CostLC AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_CYRate AS DECIMAL FORMAT " >>,>>9.9999":U INITIAL 0 
     LABEL "C/Y Rate" 
      VIEW-AS TEXT 
     SIZE 17.6 BY .62 TOOLTIP "Exchange Rate"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Discount AS DECIMAL FORMAT " >>>,>>>,>>>":U INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 18.2 BY .62 TOOLTIP "Applicable Discount"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FixedFirst AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FixedFrq AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FixedLC AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FPremFrom AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
      VIEW-AS TEXT 
     SIZE 14 BY .62 TOOLTIP "First Premium Inception"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FPremTo AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
      VIEW-AS TEXT 
     SIZE 14 BY .62 TOOLTIP "First Premium Expiry"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Multiplier AS DECIMAL FORMAT " >9.999":U INITIAL 0 
     LABEL "Frq.Ratio" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .62 TOOLTIP "Frequency Ratio Multiplier"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_NetFirst AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05 TOOLTIP "First Net Premium in Policy C/Y"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_NetFrq AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05 TOOLTIP "Frequency Net Premium"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_NetLC AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05 TOOLTIP "First Net Premium in Local C/Y"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_StampsFirst AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_StampsFrq AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_StampsLC AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_TaxFirst AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_TaxFrq AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_TaxLC AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_TotalFirst AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05 TOOLTIP "First Total Premium in Policy C/Y"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotalFrq AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05 TOOLTIP "Frequency Total Premium"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotalLC AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05 TOOLTIP "First Total Premium in Local C/Y"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_FCRoundUp AS INTEGER FORMAT ">>,>>9":U INITIAL 0 
     LABEL "Round to" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_LCRoundUp AS INTEGER FORMAT ">>,>>9":U INITIAL 0 
     LABEL "Round to" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-59
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 121.6 BY 13.52.

DEFINE RECTANGLE RECT-63
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47 BY 11.24
     BGCOLOR 15 FGCOLOR 9 .

DEFINE RECTANGLE RECT-72
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.2 BY 2.43.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.2 BY 3.52.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.2 BY 4.24.

DEFINE RECTANGLE RECT-75
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.2 BY 1.91.

DEFINE RECTANGLE RECT-76
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 4.24.

DEFINE RECTANGLE RECT-77
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 59.6 BY 4.24.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.4 BY 4.71.

DEFINE RECTANGLE RECT-86
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.4 BY 4.05.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ApplyStrategy AS LOGICAL INITIAL no 
     LABEL "Re-Apply Issuing Strategy" 
     VIEW-AS TOGGLE-BOX
     SIZE 28.8 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 57 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Package AS LOGICAL INITIAL no 
     LABEL "Package" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Renewable AS LOGICAL INITIAL no 
     LABEL "Renewable":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81 TOOLTIP "Discount is Renewable?"
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.2 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_StpExempt AS LOGICAL INITIAL no 
     LABEL "Stamps Exempt":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.8 BY .62 TOOLTIP "Policy Holder is Stamps Exempt?"
     FGCOLOR 1 FONT 4.

DEFINE VARIABLE LL_TaxExempt AS LOGICAL INITIAL no 
     LABEL "Tax Exempt":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.8 BY .62 TOOLTIP "Policy Holder is Tax Exempt?"
     FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Rec_Type AT ROW 1.38 COL 80.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.8 BY 2.91 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     LL_FleetPolicy AT ROW 4.81 COL 3.2
     POLCOM.Src_of_Bus AT ROW 4.95 COL 80.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.4 BY 1.91 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     POLCOM.Pay_Mode AT ROW 5.1 COL 62.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Cash/Check", "C":U,
"in Account", "A":U,
"Bank Order", "B":U,
"Credit Card", "K":U
          SIZE 15.8 BY 3.48
          FGCOLOR 1 FONT 4
     LL_Package AT ROW 5.71 COL 3.2
     LL_Renewable AT ROW 6.62 COL 3.2
     LL_Renewal AT ROW 6.62 COL 96.6 HELP
          "Renewal?"
     B_Done AT ROW 6.76 COL 117 HELP
          "Done"
     LL_Amendment AT ROW 7.52 COL 96.6 HELP
          "Amendment?"
     Bn_EditPremium AT ROW 7.62 COL 38.6 HELP
          "Change Amendment Premium"
     POLCOM.OldSystem AT ROW 7.91 COL 80.2
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .71
          FGCOLOR 3 FONT 4
     LL_ApplyStrategy AT ROW 8.38 COL 3.2
     Btn_CPrem AT ROW 8.86 COL 80.4 HELP
          "View Premium / Covers"
     LL_TaxExempt AT ROW 8.95 COL 60.8 HELP
          "Exempted from Stamps and Taxes"
     POLCOM.Pay_Frq AT ROW 9.14 COL 102 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "Y":U,
"Half-yearly", "H":U,
"Quarterly", "Q":U,
"Monthly", "M":U,
"Single Premium", "S":U
          SIZE 19.2 BY 4.05 TOOLTIP "Premium Frequency"
          FGCOLOR 1 FONT 4
     POLCOM.Nbr_Copies AT ROW 9.33 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.ChargesPct AT ROW 9.33 COL 36.6 COLON-ALIGNED
          LABEL "Charges" FORMAT ">>9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LL_StpExempt AT ROW 9.76 COL 60.8 HELP
          "Exempted from Stamps and Taxes"
     LC_PremiumHdr AT ROW 12.33 COL 16 COLON-ALIGNED NO-LABEL
     LI_FCRoundUp AT ROW 12.33 COL 49.6 COLON-ALIGNED HELP
          "Round UP Foreign C/Y to"
     LI_LCRoundUp AT ROW 12.33 COL 72.6 COLON-ALIGNED HELP
          "Round UP Local C/Y to"
     POLCOM.Net_Premium AT ROW 14.24 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1.05 TOOLTIP "Total Net Premium"
          BGCOLOR 15 FGCOLOR 1 
     LD_NetFirst AT ROW 14.24 COL 38 COLON-ALIGNED NO-LABEL
     LD_NetLC AT ROW 14.24 COL 60.8 COLON-ALIGNED NO-LABEL
     LD_NetFrq AT ROW 14.24 COL 84.4 COLON-ALIGNED NO-LABEL
     POLCOM.Charges AT ROW 15.33 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     LD_ChargesFirst AT ROW 15.33 COL 38 COLON-ALIGNED NO-LABEL
     LD_ChargesLC AT ROW 15.33 COL 60.8 COLON-ALIGNED NO-LABEL
     LD_ChargesFrq AT ROW 15.33 COL 84.4 COLON-ALIGNED NO-LABEL
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 21.62
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Policy_Cost AT ROW 16.43 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     LD_CostFirst AT ROW 16.43 COL 38 COLON-ALIGNED NO-LABEL
     LD_CostLC AT ROW 16.43 COL 60.8 COLON-ALIGNED NO-LABEL
     LD_CostFrq AT ROW 16.43 COL 84.4 COLON-ALIGNED NO-LABEL
     POLCOM.Fixed_Stamps AT ROW 17.57 COL 16 COLON-ALIGNED
          LABEL "Fixed Stps"
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LD_FixedFirst AT ROW 17.57 COL 38 COLON-ALIGNED NO-LABEL
     LD_FixedLC AT ROW 17.57 COL 60.8 COLON-ALIGNED NO-LABEL
     LD_FixedFrq AT ROW 17.57 COL 84.4 COLON-ALIGNED NO-LABEL
     POLCOM.Stamps AT ROW 18.67 COL 16 COLON-ALIGNED
          LABEL "Stamps"
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LD_StampsFirst AT ROW 18.67 COL 38 COLON-ALIGNED NO-LABEL
     LD_StampsLC AT ROW 18.67 COL 60.8 COLON-ALIGNED NO-LABEL
     LD_StampsFrq AT ROW 18.67 COL 84.4 COLON-ALIGNED NO-LABEL
     POLCOM.PremFormat AT ROW 18.67 COL 108.8 HELP
          "Premium Format when Printing" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Details", "1":U,
"Total Only", "2":U,
"As Agreed", "3":U
          SIZE 13.6 BY 2.29 TOOLTIP "Premium Printing Format"
          FGCOLOR 4 FONT 4
     POLCOM.Tax AT ROW 19.76 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LD_TaxFirst AT ROW 19.76 COL 38 COLON-ALIGNED NO-LABEL
     LD_TaxLC AT ROW 19.76 COL 60.8 COLON-ALIGNED NO-LABEL
     LD_TaxFrq AT ROW 19.76 COL 84.4 COLON-ALIGNED NO-LABEL
     POLCOM.Total_Premium AT ROW 20.91 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1.05 TOOLTIP "Total Premium in C/Y"
          BGCOLOR 15 FGCOLOR 1 
     LD_TotalFirst AT ROW 20.91 COL 38 COLON-ALIGNED NO-LABEL
     LD_TotalLC AT ROW 20.91 COL 60.8 COLON-ALIGNED NO-LABEL
     LD_TotalFrq AT ROW 20.91 COL 84.4 COLON-ALIGNED NO-LABEL
     Bn_PrintingMode AT ROW 21.05 COL 108.6 HELP
          "Change Premium Printing Format"
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 20.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 101.6 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 115 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.81 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.81 COL 20.8 NO-LABEL
     POLCOM.Proposal AT ROW 1.81 COL 107 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 21.62
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LI_Insured AT ROW 2.48 COL 9.8 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 25.2 NO-LABEL
     POLCOM.Inception AT ROW 2.48 COL 107 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 3.14 COL 9.8 COLON-ALIGNED
     POLCOM.Expiry AT ROW 3.14 COL 107 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Endors_No AT ROW 5 COL 106.4 COLON-ALIGNED
          LABEL "No" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Endorsement / Renewal no"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 5.67 COL 106.4 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Endorsement Inception"
          BGCOLOR 7 FGCOLOR 14 
     LD_Discount AT ROW 6.67 COL 28.6 COLON-ALIGNED
     LC_PremHdr AT ROW 10.62 COL 47.6 COLON-ALIGNED NO-LABEL
     LD_Multiplier AT ROW 10.95 COL 16 COLON-ALIGNED
     LD_FPremFrom AT ROW 11.57 COL 44.8 COLON-ALIGNED
     LD_FPremTo AT ROW 11.57 COL 67.8 COLON-ALIGNED
     LD_CYRate AT ROW 11.67 COL 16 COLON-ALIGNED
     LC_CYShort AT ROW 13.57 COL 16 COLON-ALIGNED NO-LABEL
     LC_CYShort1 AT ROW 13.57 COL 38 COLON-ALIGNED NO-LABEL
     LC_LCCYShort AT ROW 13.57 COL 60.8 COLON-ALIGNED NO-LABEL
     LC_CYShort2 AT ROW 13.57 COL 84.4 COLON-ALIGNED NO-LABEL
     POLCOM.Next_Premium AT ROW 13.57 COL 101 COLON-ALIGNED
          LABEL "at"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Next Premium date"
          BGCOLOR 7 FGCOLOR 14 
     RECT-73 AT ROW 1.14 COL 79.2
     RECT-83 AT ROW 8.71 COL 99.8
     RECT-72 AT ROW 6.38 COL 95
     RECT-59 AT ROW 8.71 COL 1.6
     RECT-63 AT ROW 11 COL 38.6
     RECT-77 AT ROW 4.57 COL 1.6
     RECT-75 AT ROW 4.57 COL 95
     RECT-86 AT ROW 18.19 COL 107.8
     RECT-74 AT ROW 4.57 COL 79.2
     RECT-76 AT ROW 4.57 COL 60.8
     "Frequency" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 12.29 COL 86.4
     " Source" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 4.29 COL 80.8
          FONT 4
     "Premium" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 12.91 COL 86.4
     " Endorsement" VIEW-AS TEXT
          SIZE 14 BY .62 AT ROW 4.29 COL 96.4
          FONT 4
     " Frequency" VIEW-AS TEXT
          SIZE 11.6 BY .62 AT ROW 8.43 COL 101
          FONT 4
     " Payment Mode" VIEW-AS TEXT
          SIZE 15.8 BY .62 AT ROW 4.29 COL 61.8
          FONT 4
     " Print" VIEW-AS TEXT
          SIZE 6 BY .62 AT ROW 17.91 COL 109
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 21.62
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
         TITLE              = "Policy Premiums"
         COLUMN             = 38.6
         ROW                = 11.29
         HEIGHT             = 21.62
         WIDTH              = 123.2
         MAX-HEIGHT         = 22.57
         MAX-WIDTH          = 135.6
         VIRTUAL-HEIGHT     = 22.57
         VIRTUAL-WIDTH      = 135.6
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
/* SETTINGS FOR BUTTON Bn_EditPremium IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_EditPremium:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_PrintingMode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_PrintingMode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Charges IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.ChargesPct IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Fixed_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CYShort IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CYShort1 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CYShort2 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_LCCYShort IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PremHdr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PremiumHdr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_ChargesFirst IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ChargesFrq IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ChargesLC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CostFirst IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CostFrq IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CostLC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CYRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Discount IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FixedFirst IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FixedFrq IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FixedLC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FPremFrom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FPremTo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Multiplier IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_NetFirst IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_NetFrq IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_NetLC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_StampsFirst IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_StampsFrq IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_StampsLC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TaxFirst IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TaxFrq IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TaxLC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TotalFirst IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TotalFrq IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TotalLC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_FCRoundUp IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_LCRoundUp IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Amendment IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_ApplyStrategy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_ApplyStrategy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Package IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Package:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Renewal IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_StpExempt IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_TaxExempt IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Copies IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Net_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Next_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-LABEL                                              */
/* SETTINGS FOR RADIO-SET POLCOM.Pay_Frq IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RADIO-SET POLCOM.Pay_Mode IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Cost IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR RADIO-SET POLCOM.PremFormat IN FRAME MAIN-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-59 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-63 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-72 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-75 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-76 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-77 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-83 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-86 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET POLCOM.Rec_Type IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Src_of_Bus IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Tax IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Total_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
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

&Scoped-define SELF-NAME Bn_EditPremium
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_EditPremium MAIN-WIN
ON CHOOSE OF Bn_EditPremium IN FRAME MAIN-FRAME /* Change Premium */
DO:
   RUN ChangePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintingMode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintingMode MAIN-WIN
ON CHOOSE OF Bn_PrintingMode IN FRAME MAIN-FRAME /* Change */
DO:
   RUN ChangeFormat.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_CPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CPrem MAIN-WIN
ON CHOOSE OF Btn_CPrem IN FRAME MAIN-FRAME /* Premium / Cover */
DO:

    DEF VAR LC_CvrProgram AS CHAR NO-UNDO.

    IF AVAIL POLCOM THEN DO:
        LC_Cvrprogram =  GetProgram("Insur\CoverPrem.w",GL_Develop).
        RUN VALUE(LC_CvrProgram)(INPUT POLCOM.Pol_Serno).
    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* D o n e */
DO:
   IF P_ACTION <> "VIEW" THEN DO:
      ASSIGN {&LIST-2}
             {&LIST-3}.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.ChargesPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.ChargesPct MAIN-WIN
ON LEAVE OF POLCOM.ChargesPct IN FRAME MAIN-FRAME /* Charges */
DO:
   
   ASSIGN {&SELF-NAME}.
   IF (PRODSTR.Check_Chg AND
       {&SELF-NAME} <> PRODSTR.Charges_Pct) OR
       {&SELF-NAME} > 99 THEN DO:
      MESSAGE "Entered Charges:" STRING({&SELF-NAME},">>9.99%") SKIP(1)
              "is Different from Strategy Defined Value:" STRING(PRODSTR.Charges_Pct,">>9%") SKIP(1)
              "     THIS IS JUST A WARNING." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   RUN ComputePremiums.
   RUN DisplayPremiums.

   IF LOOKUP("TRV",Product.TemplateCode) > 0 
        AND LD_OldChargesPct <> Polcom.ChargesPct THEN DO:
        
        FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                       AND POLSPCL.RecType   = "9"   /* Error */
                       AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE POLSPCL THEN DO:
            CREATE POLSPCL.
            ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                   POLSPCL.RecType     = "9"  /* Error */
                   POLSPCL.RecNo       = 0
                   POLSPCL.UserDefined = YES 
                   Polspcl.Details     = "- Edit Subject Assured" .
        END.    
        ELSE 
           ASSIGN POLSPCL.Details = "- Edit Subject Assured " /*+ CHR(13) + CHR(10)  + POLSPCL.Details*/ .

        FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                       AND POLSPCL.RecType   = "9"   /* Error */
                       AND POLSPCL.RecNo     = 0 NO-LOCK NO-ERROR.
    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FPremTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FPremTo MAIN-WIN
ON LEAVE OF LD_FPremTo IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN LD_FpremTo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_FCRoundUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FCRoundUp MAIN-WIN
ON LEAVE OF LI_FCRoundUp IN FRAME MAIN-FRAME /* Round to */
DO:
   ASSIGN {&SELF-NAME}
          LI_RoundUp = {&SELF-NAME}
          LI_Work = (IF POLCOM.Cur_Code = "01" THEN LI_RoundMaxLC ELSE LI_RoundMaxFC).
   IF LI_RoundUP > LI_Work THEN DO:
      MESSAGE "Maximum Allowed Rounding Up:" TRIM(STRING(LI_Work,">>,>>9")) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN LI_FCRoundUP = LI_Work.
      DISPLAY LI_FCRoundUp WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   ASSIGN POLCOM.RoundTo = LI_RoundUP.
   IF POLCOM.Cur_Code = "01"
      THEN ASSIGN LI_LCRoundUP = {&SELF-NAME}
                  LI_LCRoundUP:SCREEN-VALUE = STRING(LI_LCRoundUp,">>,>>9").
   RUN ComputePremiums.
   RUN DisplayPremiums. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_LCRoundUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_LCRoundUp MAIN-WIN
ON LEAVE OF LI_LCRoundUp IN FRAME MAIN-FRAME /* Round to */
DO:
   ASSIGN {&SELF-NAME}
          LI_RoundLC = {&SELF-NAME}.
   RUN ComputePremiums.
   RUN DisplayPremiums. 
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


&Scoped-define SELF-NAME LL_ApplyStrategy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ApplyStrategy MAIN-WIN
ON VALUE-CHANGED OF LL_ApplyStrategy IN FRAME MAIN-FRAME /* Re-Apply Issuing Strategy */
DO:
   ASSIGN LL_ApplyStrategy.
   RUN ComputePremiums.
   RUN DisplayPremiums.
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


&Scoped-define SELF-NAME LL_Renewable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Renewable MAIN-WIN
ON VALUE-CHANGED OF LL_Renewable IN FRAME MAIN-FRAME /* Renewable */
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


&Scoped-define SELF-NAME LL_StpExempt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_StpExempt MAIN-WIN
ON VALUE-CHANGED OF LL_StpExempt IN FRAME MAIN-FRAME /* Stamps Exempt */
DO:
   ASSIGN {&SELF-NAME}
          POLCOM.StpExempt    = {&SELF-NAME}
          LD_FixedLC          = (IF LL_StpExempt THEN 0 ELSE (LD_1CopyLC * POLCOM.Nbr_Copies))
          POLCOM.Fixed_Stamps = ROUND((LD_FixedLC / LD_CYRate), LI_RoundFixed)
          LD_FixedFirst       = POLCOM.Fixed_Stamps
          LD_FixedFrq         = POLCOM.Fixed_Stamps
          LD_StpRate          = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate).
   DISPLAY POLCOM.Fixed_Stamps
           LD_FixedFirst
           LD_FixedFrq
           LD_FixedLC
      WITH FRAME MAIN-FRAME.
   RUN ComputePremiums.
   RUN DisplayPremiums.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_TaxExempt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_TaxExempt MAIN-WIN
ON VALUE-CHANGED OF LL_TaxExempt IN FRAME MAIN-FRAME /* Tax Exempt */
DO:
   ASSIGN {&SELF-NAME}
          POLCOM.Computation  = {&SELF-NAME}
          LD_TaxRate          = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate).
   RUN ComputePremiums.
   RUN DisplayPremiums.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Nbr_Copies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Nbr_Copies MAIN-WIN
ON ENTRY OF POLCOM.Nbr_Copies IN FRAME MAIN-FRAME /* #Copies */
DO:
   ASSIGN LI_FCRoundUP:SENSITIVE  = (POLCOM.Src_of_Bus = "0")
          /* Just in Case Government starts owning Banks and Insrance Cies.
             - GOD Forbids! - but then the Test for BA_Code will have to 
               be Changed */
          LL_TaxExempt:SENSITIVE = INDEX("OBI", PERSONS.Gender) > 0 AND 
                                   PERSONS.BA_Code >= {&GovernmentAgency}
          LL_StpExempt:SENSITIVE = LL_TaxExempt:SENSITIVE. 

   /* Allow Charges% and Policy Cost modification Only if: 
      - Not a Mass Product OR 2nd u/w or above is working AND 
      - of course it's a DIRECT BUSINESS */
      ASSIGN POLCOM.ChargesPct:SENSITIVE  = no
             POLCOM.Policy_Cost:SENSITIVE = no
             POLCOM.Policy_Cost:BGCOLOR   = 7
             POLCOM.Policy_Cost:FGCOLOR   = 14.

   IF (NOT PRODUCT.Mass_Product OR
       (LI_UWLevel > 1)) AND
      (POLCOM.Src_of_Bus = "0") THEN DO:
      ASSIGN POLCOM.ChargesPct:SENSITIVE  = yes
             POLCOM.Policy_Cost:SENSITIVE = yes
             POLCOM.Policy_Cost:BGCOLOR   = 15
             POLCOM.Policy_Cost:FGCOLOR   = 1.
      DISPLAY LL_ApplyStrategy WITH FRAME MAIN-FRAME.
      ENABLE  LL_ApplyStrategy WITH FRAME MAIN-FRAME.
   END.
   IF lFleetMbr THEN DO:
      IF FLEETPOL.SameCharges THEN 
         DISABLE POLCOM.ChargesPct WITH FRAME MAIN-FRAME.
      IF FLEETPOL.SamePolicyCost THEN
         DISABLE Policy_Cost WITH FRAME MAIN-FRAME.
      IF FLEETPOL.SameRounding THEN
         DISABLE LI_FCRoundUp WITH FRAME MAIN-FRAME.
      IF PRODUCT.ALProduct OR
         LL_BASSource THEN DO:
         DISABLE POLCOM.ChargesPct Policy_Cost LI_FCRoundUp POLCOM.Nbr_Copies
                 LL_ApplyStrategy
            WITH FRAME MAIN-FRAME.
         IF LI_UWLevel > 2 OR GL_Develop THEN DO:
            ENABLE POLCOM.ChargesPct Policy_Cost LI_FCRoundUp
              WITH FRAME MAIN-FRAME.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Nbr_Copies MAIN-WIN
ON LEAVE OF POLCOM.Nbr_Copies IN FRAME MAIN-FRAME /* #Copies */
DO:
   IF lFleetMbr AND FLEETPOL.ForceNbrCopies THEN DO:
      IF INTEGER({&SELF-NAME}:SCREEN-VALUE) <> FLEETPOL.Nbr_Copies THEN DO:
         MESSAGE "Nbr. of Copies Must be:" FLEETPOL.Nbr_Copies SKIP(1)
                 "and will be Reset as such." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = TRIM(STRING(FLEETPOL.Nbr_Copies,">9")).
      END.
   END.
   ELSE DO:
      IF INTEGER({&SELF-NAME}:SCREEN-VALUE) < 2 THEN DO:
         MESSAGE "Minimum is 2 Copies" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   ASSIGN {&SELF-NAME}
          LD_FixedLC          = (IF LL_StpExempt THEN 0 ELSE (LD_1CopyLC * {&SELF-NAME}))
          POLCOM.Fixed_Stamps = ROUND((LD_FixedLC / LD_CYRate), LI_RoundFixed)
          LD_FixedFirst       = POLCOM.Fixed_Stamps
          LD_FixedFrq         = POLCOM.Fixed_Stamps.

   DISPLAY POLCOM.Fixed_Stamps
           LD_FixedFirst
           LD_FixedFrq
           LD_FixedLC
      WITH FRAME MAIN-FRAME.

   RUN ComputePremiums.
   RUN DisplayPremiums.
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
   ASSIGN {&SELF-NAME}.
   IF LL_Amendment AND
      LC_OldPayFrq = "S" AND
      {&SELF-NAME} <> "S" THEN DO:
      MESSAGE "A Single Premium Policy CANNOT Change its Payment Frequency!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN {&SELF-NAME} = "S".
      DISPLAY {&SELF-NAME} WITH FRAME MAIN-FRAME.
   END.
   RUN ComputePremiums.
   RUN DisplayPremiums.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Pay_Mode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Pay_Mode MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Pay_Mode IN FRAME MAIN-FRAME /* Payment Mode */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Policy_Cost
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Policy_Cost MAIN-WIN
ON LEAVE OF POLCOM.Policy_Cost IN FRAME MAIN-FRAME /* Cost */
DO:
   ASSIGN {&SELF-NAME}
          LD_PolicyCost = {&SELF-NAME}
          LL_NoPolCost  = ({&SELF-NAME} = 0).
   RUN ComputePremiums.
   RUN DisplayPremiums.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Policy_Cost MAIN-WIN
ON RETURN OF POLCOM.Policy_Cost IN FRAME MAIN-FRAME /* Cost */
DO:
   APPLY "TAB" TO SELF.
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


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeFormat MAIN-WIN 
PROCEDURE ChangeFormat :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Options    AS CHAR NO-UNDO.
DEF VAR LC_Selected   AS CHAR NO-UNDO.
DEF VAR LC_Format     AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Options = "Details,Total Only,As Agreed"
          LI_Work = INTEGER(POLCOM.PremFormat)
          LC_Selected = ENTRY(LI_Work, LC_Options).
   RUN util\InpSel.w ("Premium Format",
                      "Changing Premium Printing Format...",
                      LC_Options,
                      "Select Format in which the Premium Ventilation is to be Printed.",
                      INPUT-OUTPUT LC_Selected).
   ASSIGN LI_Work = LOOKUP(LC_Selected, LC_Options)
          LI_Work = (IF LI_Work = 0 THEN 1 ELSE LI_Work)
          LC_Format = STRING(LI_Work,"9").
   IF LC_Format <> POLCOM.PremFormat THEN DO:
      FIND B-POLCOM WHERE RECID(B-POLCOM) = RECID(POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE B-POLCOM THEN DO:
         ASSIGN B-POLCOM.PremFormat = LC_Format.
         FIND B-POLCOM WHERE RECID(B-POLCOM) = RECID(POLCOM) NO-LOCK NO-ERROR.
         FIND CURRENT POLCOM NO-LOCK NO-ERROR.
         DISPLAY POLCOM.PremFormat WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         MESSAGE "Policy/Proposal Record is Locked by another user!" SKIP(1)
                 "           Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangePremium MAIN-WIN 
PROCEDURE ChangePremium :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_NewPrem = LD_NetFirst.
   RUN util\InpDec.w ("Amendment Premium",
                      "Changing Amendment Premium - Operation will be Logged",
                      "->>>,>>>,>>>,>>9.99<",
                      ("WARNING - Changing the Amendment Premium is EXTREMELY CRITICAL " +
                       "AND MUST BE DONE WITH CAUTION," + CHR(10) +
                       "OPERATION WILL BE LOGGED AND REPORTED AS CRITICAL."),
                       INPUT-OUTPUT LD_NewPrem).
   IF LD_NetFirst = LD_NewPrem THEN DO:
      MESSAGE "Amendment Net Premium WAS NOT CHANGED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   ASSIGN LL_Work = no.
   MESSAGE "ATTENTION! You're Changing the Amendment Net Premium" SKIP(1)
           "From:"  TRIM(STRING(LD_NetFirst,"->>>,>>>,>>>,>>9.99<")) SKIP
           "   To:" TRIM(STRING(LD_NewPrem,"->>>,>>>,>>>,>>9.99<")) SKIP(1)
           "               Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   ASSIGN LC_Work = "Policy: " + POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
                    "-" + STRING(POLCOM.Policy_Seq,"9999") +
                    " (s/n: "  + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>>9")) + 
                    ") Amendment Net Premium Changed From: " +
                    TRIM(STRING(LD_NetFirst,"->>>,>>>,>>>,>>9.99<")) + " To: " +
                    TRIM(STRING(LD_NewPrem,"->>>,>>>,>>>,>>9.99<")).
   RUN DBSysLog IN DQ-LIB1 ("U/W", "Amendment", 61, LC_Work).
   RUN ComputePremiums.
   RUN DisplayPremiums.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeDiscount MAIN-WIN 
PROCEDURE ComputeDiscount :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
   IF POLCOM.Disc_Type < "2" THEN
      ASSIGN LD_Discount  = 0
             LL_Renewable = no.
   ELSE DO:
      ASSIGN LL_Renewable = (POLCOM.Disc_Type = "3").
      IF POLCOM.Disc_Pct = 0 THEN
         ASSIGN LD_Discount = POLCOM.DiscAmt.
      ELSE DO:
         ASSIGN LD_Discount = ROUND(POLCOM.Net_Premium * POLCOM.Disc_Pct / 100, 0)
                LD_Discount = POLCOM.DiscAmt.
      END.
   END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputePremiums MAIN-WIN 
PROCEDURE ComputePremiums :
{insur\PrmCompute.i}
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayPremiums MAIN-WIN 
PROCEDURE DisplayPremiums :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
   DISPLAY LD_Discount  LL_Renewable
           LD_Multiplier
           POLCOM.Next_Premium 
           LD_FpremFrom
           LD_FPremTo     POLCOM.ChargesPct
           POLCOM.Charges POLCOM.Stamps POLCOM.Tax POLCOM.Total_Premium
           POLCOM.Fixed_Stamps
           LD_NetFrq   LD_ChargesFrq   LD_CostFrq   LD_FixedFrq
                       LD_StampsFrq    LD_TaxFrq    LD_TotalFrq
           LD_NetFirst LD_ChargesFirst LD_CostFirst LD_FixedFirst
                       LD_StampsFirst  LD_TaxFirst  LD_TotalFirst
           LD_NetLC    LD_ChargesLC    LD_CostLC    LD_FixedLC
                       LD_StampsLC     LD_TaxLC     LD_TotalLC
      WITH FRAME MAIN-FRAME.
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
  DISPLAY LL_Renewable LL_Renewal LL_Amendment LL_TaxExempt LL_StpExempt 
          LC_PremiumHdr LI_FCRoundUp LI_LCRoundUp LD_NetFirst LD_NetLC LD_NetFrq 
          LD_ChargesFirst LD_ChargesLC LD_ChargesFrq LD_CostFirst LD_CostLC 
          LD_CostFrq LD_FixedFirst LD_FixedLC LD_FixedFrq LD_StampsFirst 
          LD_StampsLC LD_StampsFrq LD_TaxFirst LD_TaxLC LD_TaxFrq LD_TotalFirst 
          LD_TotalLC LD_TotalFrq LI_PIN LC_PINName LC_Product LI_Insured 
          LC_InsuredName LC_CurCode LD_Discount LC_PremHdr LD_Multiplier 
          LD_FPremFrom LD_FPremTo LD_CYRate LC_CYShort LC_CYShort1 LC_LCCYShort 
          LC_CYShort2 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.Pay_Mode POLCOM.OldSystem 
          POLCOM.Pay_Frq POLCOM.Nbr_Copies POLCOM.ChargesPct POLCOM.Net_Premium 
          POLCOM.Charges POLCOM.Policy_Cost POLCOM.Fixed_Stamps POLCOM.Stamps 
          POLCOM.PremFormat POLCOM.Tax POLCOM.Total_Premium POLCOM.Policy_No 
          POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal POLCOM.Inception 
          POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception POLCOM.Next_Premium 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.Pay_Mode LL_Renewable 
         LL_Renewal B_Done LL_Amendment POLCOM.OldSystem Btn_CPrem 
         POLCOM.PremFormat 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetNextPrem MAIN-WIN 
PROCEDURE GetNextPrem :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\GetNextPrem.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFirstPremium MAIN-WIN 
PROCEDURE SaveFirstPremium :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType   = "P"
                  AND POLSPCL.RecNo     = 1
                  AND POLSPCL.UserDefined = yes
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLSPCL THEN DO:
      CREATE POLSPCL.
      ASSIGN POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
             POLSPCL.RecType   = "P"
             POLSPCL.RecNo     = 1
             POLSPCL.UserDefined = yes.
   END.
   ASSIGN POLSPCL.Details = 
          TRIM(STRING(LD_NetFirst, "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING(LD_ChargesFirst, "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING(LD_CostFirst, "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING((LD_NetFirst + LD_ChargesFirst + LD_CostFirst), "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING(POLCOM.Nbr_Copies, "9")) + "|" +
          TRIM(STRING(LD_FixedFirst, "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING(LD_StampsFirst, "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING(LD_TaxFirst, "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING(LD_TotalFirst, "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING(LD_Discount, "->>>>>>>>>>>9.99<")) + "|" +
          TRIM(STRING(LD_TotalFrq, "->>>>>>>>>>>9.99<")) + "||||||||".
   IF LL_Renewal AND 
      POLCOM.Proposal > 0 AND
      POLCOM.Proposal = POLCOM.Endors_No THEN DO:
      ENTRY(12,POLSPCL.Details,"|") = TRIM(STRING(POLCOM.Proposal)).
   END.
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType   = "P"
                  AND POLSPCL.RecNo     = 1
                  AND POLSPCL.UserDefined = yes NO-LOCK NO-ERROR.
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
DEF VAR LL_CanChangeMode AS LOG                       NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN ComputeDiscount.
   ASSIGN LC_PremHdr = (IF LL_Amendment THEN "Amendment Premium"
                                        ELSE " F i r s t   P r e m i u m")
          LC_PremiumHdr = (IF PRODUCT.WholePeriod THEN "Period Premium"
                                                  ELSE "Annual Premium")
          LC_Work = (IF LL_Amendment THEN "Amendment" ELSE "First")
          LD_NetFirst:TOOLTIP = LC_Work + " Total Premium in Policy C/Y"
          LD_NetLC:TOOLTIP    = LC_Work + " Total Premium in Local C/Y"
          LD_TotalFirst:TOOLTIP = LC_Work + " Total Premium in Policy C/Y"
          LD_TotalLC:TOOLTIP = LC_Work + " Total Premium in Local C/Y"
          LD_FPremFrom:TOOLTIP = LC_Work + " Premium Inception"
          LD_FPremTo:TOOLTIP = LC_Work + " Premium Expiry"
          LD_NewPrem = 0.
   {insur\PackageMbr.i LL_Package}
   DISPLAY LC_PremiumHdr
           LC_PremHdr.
   IF LL_Package THEN DO:
      DISPLAY LL_Package.
      ENABLE LL_Package.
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

   END.
   ELSE DO:
      IF lMainFleet THEN DO:
         ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy"
                LL_FleetPolicy = yes.
         DISPLAY LL_FleetPolicy.
         ENABLE LL_FleetPolicy.
      END.
   END.

   RUN lib\CanDoIt.p("POLPREM", "CHANGE", OUTPUT LL_CanChangeMode).
   IF P_Action = "View" THEN DO:
      IF LL_Proposal OR (NOT LL_Proposal AND LL_CanChangeMode) THEN
          ENABLE Bn_PrintingMode WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO B_Done.
      RETURN "".
   END.
   HIDE Bn_PrintingMode IN FRAME MAIN-FRAME.
   IF POLCOM.Src_of_Bus = "1" THEN DO: /* Accepted Business */
      ASSIGN POLCOM.Pay_Frq:SENSITIVE    = no
             POLCOM.ChargesPct:SENSITIVE = no.
      IF PRODUCT.WholePeriod THEN DO:
         ASSIGN POLCOM.Pay_Frq           = "S"
                POLCOM.Next_Premium      = POLCOM.Expiry.
      END.
      DISPLAY POLCOM.Pay_Frq
              POLCOM.Next_Premium.
      APPLY "ENTRY" TO POLCOM.Nbr_Copies.      
      RETURN "".
   END.
   ASSIGN Bn_EditPremium:VISIBLE   = (LL_Amendment AND (GL_Develop OR LL_3UWMember) AND LL_AllowEdit) OR LL_OldSystem
          Bn_EditPremium:SENSITIVE = Bn_EditPremium:VISIBLE
          LD_OldChargesPct         = Polcom.ChargesPct.
   IF PRODUCT.ALProduct = NO THEN DO:
   /* Direct Business */
   IF PRODUCT.WholePeriod OR
      ((POLCOM.Expiry - POLCOM.Inception) < 30 /*365*/) THEN DO:
      ASSIGN POLCOM.Pay_Frq              = "S"
             POLCOM.Pay_Frq:SENSITIVE    = yes
             POLCOM.Next_Premium         = POLCOM.Expiry
             LL_Work = POLCOM.Pay_Frq:DISABLE("Yearly")
             LL_Work = POLCOM.Pay_Frq:DISABLE("Half-yearly")
             LL_Work = POLCOM.Pay_Frq:DISABLE("Quarterly")
             LL_Work = POLCOM.Pay_Frq:DISABLE("Monthly")
             LL_Work = POLCOM.Pay_Frq:ENABLE("Single Premium").
      APPLY "VALUE-CHANGED" TO POLCOM.Pay_Frq.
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
               IF LI_FrqDays <= LI_NbrDays AND 
                  LC_OldPayFrq <> "S" AND
                  LL_AllowFrq THEN
                  ASSIGN LL_WORK = POLCOM.Pay_Frq:ENABLE(LC_Frq).
               ELSE
                  ASSIGN LL_WORK = POLCOM.Pay_Frq:DISABLE(LC_Frq).
            END.
         END.
      END.
      IF LOOKUP("Y", LC_FrqList) > 0 AND
         LC_OldPayFrq <> "S" AND 
         LL_AllowFrq THEN
         ASSIGN LL_WORK = POLCOM.Pay_Frq:ENABLE("Yearly").
      ELSE DO:
         ASSIGN POLCOM.Pay_Frq = "S".
         DISPLAY POLCOM.Pay_Frq WITH FRAME MAIN-FRAME.
         APPLY "VALUE-CHANGED" TO POLCOM.Pay_Frq.
      END.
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

      RUN insur\ApplyFleet.p (BUFFER FLEETPOL, BUFFER POLCOM).
      IF FLEETPOL.SamePayFrq THEN 
         DISABLE POLCOM.Pay_Frq WITH FRAME MAIN-FRAME.
      IF FLEETPOL.SameRounding THEN
         DISABLE LI_FCRoundUp WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      IF lMainFleet THEN DO:
         ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy"
                LL_FleetPolicy = yes.
         DISPLAY LL_FleetPolicy.
         ENABLE LL_FleetPolicy.
      END.
   END.

   DISPLAY POLCOM.Pay_Frq
           POLCOM.Next_Premium.

   IF PRODUCT.ALProduct THEN DO:
      DISABLE POLCOM.Pay_Frq WITH FRAME MAIN-FRAME.
   END.
   APPLY "ENTRY" TO POLCOM.Nbr_Copies.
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
    /* MESSAGE PRODSTR.Product PRODSTR.Str_No SKIP
            PRODSTR.Charges_Pct SKIP 
            PRODSTR.LC_Cost_NB PRODSTR.LC_Cost_End. */
    LL_ShortPerDays = (PRODUCT.ShortPeriod = "D").
    FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
    ASSIGN LD_1CopyLC = SYSENV.LC_Fxd_Stp
           LL_FxdStpExempt = {&FIXED-STP-EXEMPT}
           LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
           LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
           LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
           LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
           LL_OnePayCheck = (INDEX(SYSENV.CRCField,"-OPK-") > 0)
           LL_BASSource = {&BAS-Policy}
           LC_Work    = "01".
    {insur\GetRound.i POLCOM.Cur_Code LI_RoundMaxFC}
    {insur\GetRound.i LC_Work         LI_RoundMaxLC}
    {insur\GetRound.i "01"            LI_RoundMaxLC}
    IF POLCOM.Src_of_Bus = "1" THEN
       ASSIGN LI_RoundUp = 0
              LI_RoundLC = 0
              LI_RoundFixed = (IF LOOKUP(GC_CoDir, "Nisr") = 0 THEN 2 ELSE 3).
    ELSE DO:
      ASSIGN LC_Work = "01"
             LI_RoundFixed = 2
             LI_RoundUP = POLCOM.RoundTo
             LI_RoundLC = POLCOM.RoundTo.
      /* insur\GetRound.i LC_WORK         LI_RoundLC
         insur\GetRound.i POLCOM.Cur_Code LI_RoundUp */
      IF POLCOM.Cur_Code <> "01" AND
         LOOKUP(GC_CoDir, "Nisr") = 0 THEN 
         ASSIGN LI_RoundLC = 1.
    END.
    
    {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
    {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}
    
    ASSIGN LL_TaxExempt   = POLCOM.Computation
           LL_StpExempt   = POLCOM.StpExempt
           LD_StpRate     = LD_StampsRate
           LD_TaxRate     = LD_MunTaxRate
           LC_FrqList     = PRODSTR.Frq_List
           LC_Product     = PRODUCT.Prod_Desc
           LI_PIN         = PERSONS.PIN
           LC_PINName     = {incl\FullName.i}
           LI_Insured     = POLCOM.InsPIN
           LC_InsuredName = ""
           LI_FCRoundUp   = LI_RoundUP
           LI_LCRoundUp   = LI_RoundLC
           LI_WORK        = (POLCOM.Policy_Seq MODULO 100)
           LL_Proposal    = (POLCOM.Rec_Type = "0")
           LL_Renewal     = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
           LL_Amendment   = (LI_Work > 0) OR (LL_Renewal AND PRODUCT.Long_Term)
           LL_OCAmendment = no
           LD_PolicyCost  = POLCOM.Policy_Cost
           LL_NoPolCost   = (LD_PolicyCost = 0) AND (POLCOM.NetFirst > 0)
           LC_OldPayFrq   = (IF LL_Amendment THEN POLCOM.Pay_Frq ELSE "")
           LL_AllowFrq    = PRODUCT.Long_Term OR
                            ((POLCOM.Expiry - POLCOM.Inception) < 730) /* < 2 years */
           LC_Work        = (IF LL_Proposal 
                                THEN (IF LL_Amendment 
                                         THEN "Policy Amendment" 
                                         ELSE (IF LL_Renewal 
                                                  THEN "Policy Renewal"
                                                  ELSE "New Business Proposal"))
                                ELSE (IF POLCOM.Rec_Type = "1"
                                         THEN "Most Recent Policy"
                                         ELSE "Policy History")).
    
    FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                   AND POLSPCL.RecType   = "X"
                   AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
    LL_OldSystem = (AVAILABLE POLSPCL AND 
                    INTEGER(SUBSTR(ENTRY(1,POLSPCL.Details),12)) = POLCOM.Proposal).
    
    IF PRODUCT.Category = "M" AND 
       PRODUCT.Open_Cover THEN DO:
       ASSIGN LL_Amendment  = no
              LL_Renewal    = no
              LD_CYDate     = (IF LL_Proposal THEN TODAY ELSE POLCOM.Issued)
              POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
       IF POLCOM.Policy_Seq = 0 THEN
          LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "").
       ELSE DO:
          LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9")).
          IF CAN-FIND(B-POLCOM WHERE B-POLCOM.Rec_Type    = "1"
                                 AND B-POLCOM.Product     = POLCOM.Product
                                 AND B-POLCOM.Policy_No   = POLCOM.Policy_No
                                 AND B-POLCOM.Policy_Seq  = POLCOM.Policy_Seq NO-LOCK)
             THEN LL_OCAmendment = yes.
       END.
    END.
    ELSE DO:
       IF LL_Amendment AND 
          (PRODUCT.Long_Term OR yes) AND
          NOT LL_OldSystem THEN DO:
          FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                          AND B-POLCOM.Product   = POLCOM.Product
                          AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
          IF NOT AVAILABLE B-POLCOM THEN RETURN "NO-B-POLCOM".
          ASSIGN LC_OldPayFrq = B-POLCOM.Pay_Frq
                 LD_OldExpiry = B-POLCOM.Expiry
                 /*LD_OldNxtPrm = (IF LL_Renewal 
                                    THEN POLCOM.Next_Premium 
                                    ELSE B-POLCOM.Next_Premium). */
                 LD_OldNxtPrm = B-POLCOM.Next_Premium . /* Case Renewal and Amendment (Anniversary of long term policy ) then we should take 
                                    B-Polcom Next Premium */
       END.
    END.
    ASSIGN MAIN-WIN:TITLE = LC_Work + " - Premium Ventilation".
    
    RUN lib\GetParam.p ("_SYSTEM.INI", "_PRUN-ALLOW-EDIT", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "NO-PRAE".
    LL_AllowEdit = (LC_Work = "yes").
    
    IF LI_Insured = LI_PIN THEN
       LC_InsuredName = LC_PINName.
    ELSE DO:
       IF LI_Insured > 0 THEN
       RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    END.
    RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    ASSIGN LC_LCCYShort = ENTRY(2,LC_Work)
           LI_LCDec     = INTEGER(ENTRY(3,LC_Work)).
    
    IF LOOKUP(GC_CoDir, "Nisr") > 0 THEN
       ASSIGN LD_RoundUp = 0 
              LI_LCDec   = 3.
    ELSE
       ASSIGN LD_RoundUp = 0.49
              LI_LCDec   = 0.
    
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "NO-CY".
    ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
           LC_CYShort  = ENTRY(2,LC_Work)
           LI_CurDec   = INTEGER(ENTRY(3,LC_Work))
           LC_CYShort1 = LC_CYShort
           LC_CYShort2 = LC_CYShort
           LD_CYDate   = (IF LL_Proposal THEN TODAY 
                             ELSE (IF POLCOM.Issued <> ? 
                                      THEN POLCOM.Issued
                                      ELSE POLCOM.Status_Date)).
    
    {insur\OldSysD.i P_Action}
    
    RUN lib/GetCYRat.p (LD_CYDate, POLCOM.Cur_Code, OUTPUT LD_CYRate).
    
    FIND FRQCHG WHERE FRQCHG.Frq_Strategy = PRODSTR.Frq_Strategy
                  AND FRQCHG.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE FRQCHG THEN DO:
       MESSAGE "Frequency Strategy No. " + STRING(PRODSTR.Frq_Strategy, "999") + "-" +
                   POLCOM.Cur_Code + " was Not Found!" SKIP(1)
               "Please, Inform System Admin."
          VIEW-AS ALERT-BOX ERROR.
       RETURN "NO-FRQCHG".
    END.
    
    RUN ComputePremiums.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

