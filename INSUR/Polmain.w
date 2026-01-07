&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN


/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CESSION FOR CESSION.
DEFINE BUFFER B-PRODSTR FOR PRODSTR.
DEFINE BUFFER B-PRODUCT FOR PRODUCT.
DEFINE NEW SHARED TEMP-TABLE P-FACESS NO-UNDO LIKE FACESS.



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\polmain.w 
      PURPOSE:  Insurance Portfolio Main Data Entry Screen
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */
&SCOPED-DEFINE EAGLE-PRODUCT    (LOOKUP(POLCOM.Product,LC_Eagle) > 0)
&SCOPED-DEFINE CHANGE-DATE      (LOOKUP(POLCOM.Product,LC_ChangeDate) > 0)
&SCOPED-DEFINE RENEWAL-PROPOSAL (LL_Renewal AND POLCOM.Proposal > 0 AND POLCOM.Proposal = POLCOM.Endors_No)
&SCOPED-DEFINE MAX-POLICY-PERIOD    LI_MaxPolicyPeriod

&SCOPED-DEFINE MODULE           POLMAIN
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      POLCOM.Lang, POLCOM.PropSigned, POLCOM.Pay_Frq
&SCOPED-DEFINE CAPS-LIST        POLCOM.Agt_Code
&SCOPED-DEFINE PRE-RUN          InitializeWindow
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14
&SCOPED-DEFINE MARINE-CASE      (PRODUCT.Category = "M")
&SCOPED-DEFINE NON-MARINE-CASE  (PRODUCT.Category <> "M")

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF PARAMETER BUFFER {&MAIN-TABLE} FOR {&MAIN-TABLE}.
    DEF INPUT PARAMETER P_Action   AS CHAR NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
    DEF VAR ENTITY-RECID AS RECID NO-UNDO.
    DEF VAR P_Action     AS CHAR  INIT "Edit" NO-UNDO.
    FIND POLCOM WHERE POLCOM.Pol_SerNo = 217483 NO-ERROR.
    IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                        ELSE ENTITY-RECID = ?.
    {incl\UIBisRUN.i}
&ENDIF

DEF NEW SHARED VAR LL_CanEdit       AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_1UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_2UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_3UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LI_UWLevel       AS INT  NO-UNDO.
DEF NEW SHARED VAR lMainFleet AS LOG NO-UNDO.
DEF NEW SHARED VAR lFleetMbr AS LOG NO-UNDO.
DEF NEW SHARED VAR cFleetMain AS CHAR NO-UNDO.
DEF NEW SHARED VAR cFleetStr AS CHAR NO-UNDO.
DEF NEW SHARED VAR iFleetStrNo AS INT NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-DOCDET NO-UNDO LIKE DOCDET.

DEF VAR POLCOM-RECID    AS RECID NO-UNDO.
DEF VAR ORGPOL-RECID    AS RECID NO-UNDO.
DEF VAR LC_Action       AS CHAR  NO-UNDO.
DEF VAR LC_HolderSex    AS CHAR  NO-UNDO.
DEF VAR LI_Errors       AS INT   NO-UNDO.
DEF VAR LC_Errors       AS CHAR  NO-UNDO.
DEF VAR LD_WDate        AS DATE  NO-UNDO.
DEF VAR LC_PolStatus    AS CHAR  NO-UNDO.
DEF VAR LL_CanEditName  AS LOG   NO-UNDO.
DEF VAR LL_CanEditAgent AS LOG   NO-UNDO.
DEF VAR LL_CanPrint     AS LOG   NO-UNDO.

DEF VAR LL_Proposal   AS LOG   NO-UNDO.
DEF VAR LD_PolCurRate AS DEC   NO-UNDO.
DEF VAR LD_LimCurRate AS DEC   NO-UNDO.
DEF VAR LC_LimCurCode AS CHAR  NO-UNDO.
DEF VAR LD_StpRate    AS DEC   NO-UNDO.
DEF VAR LD_TaxRate    AS DEC   NO-UNDO.
DEF VAR LD_1CopyLC    AS DEC   NO-UNDO.
DEF VAR LI_RoundUp    AS INT   NO-UNDO.
DEF VAR LD_CYDate     AS DATE  NO-UNDO.
DEF VAR LI_Insured    AS INT   NO-UNDO.
DEF VAR LC_PolName  AS CHAR NO-UNDO.

DEF VAR LC_Pyramid    AS CHAR  NO-UNDO.
DEF VAR LC_FrqList    AS CHAR  NO-UNDO.
DEF VAR LD_Com1Rate   AS DEC   NO-UNDO.
DEF VAR LI_Com2Period AS INT   NO-UNDO.
DEF VAR LD_Com2Rate   AS DEC   NO-UNDO.
DEF VAR LI_Com3Period AS INT   NO-UNDO.
DEF VAR LD_Com3Rate   AS DEC   NO-UNDO.
DEF VAR LC_ComType    AS CHAR NO-UNDO.
DEF VAR LL_SpcCom     AS LOG  NO-UNDO.

DEF VAR LL_OldSMA     AS LOG   NO-UNDO.
DEF VAR LL_OldSpcl    AS LOG   NO-UNDO.
DEF VAR LL_OldUWReq   AS LOG   NO-UNDO.
DEF VAR LL_OldRICess  AS LOG   NO-UNDO.
DEF VAR LL_OldFaCess  AS LOG   NO-UNDO.

DEF VAR LL_ProductSMA AS LOG   NO-UNDO.
DEF VAR LL_Marine     AS LOG   NO-UNDO.
DEF VAR LL_OpenCover  AS LOG   NO-UNDO.
DEF VAR LI_RoundFixed AS INT   NO-UNDO.
DEF VAR LC_OrgAgent   AS CHAR  NO-UNDO.
DEF VAR LC_OrgIntro   AS CHAR  NO-UNDO.
DEF VAR LC_OrgName    AS CHAR  NO-UNDO.
DEF VAR LI_OrgIns     AS INT   NO-UNDO.

DEF VAR LL_1stTimeSpcl AS LOG   NO-UNDO.
DEF VAR LL_Certificate AS LOG   NO-UNDO.

DEF VAR SLC_Lang           LIKE POLCOM.Lang NO-UNDO.
DEF VAR SLD_Inception      LIKE POLCOM.Inception NO-UNDO.
DEF VAR SLD_Expiry         LIKE POLCOM.Expiry NO-UNDO.
DEF VAR SLC_Cur_Code       LIKE POLCOM.Cur_Code NO-UNDO.
DEF VAR SLI_InsPIN         LIKE POLCOM.InsPIN NO-UNDO.
DEF VAR SLI_Nbr_Copies     LIKE POLCOM.Nbr_Copies NO-UNDO.
DEF VAR SLI_Nbr_Risks      LIKE POLCOM.Nbr_Risks NO-UNDO.
DEF VAR SLL_PropSigned     LIKE POLCOM.PropSigned NO-UNDO.
DEF VAR SLD_FirstInception LIKE POLCOM.FirstInception NO-UNDO.
DEF VAR SLD_Next_Premium   LIKE POLCOM.Next_Premium NO-UNDO.
DEF VAR SLI_Und_Yr         LIKE POLCOM.Und_Yr NO-UNDO.
DEF VAR SLC_Src_of_Bus     LIKE POLCOM.Src_of_Bus NO-UNDO.
DEF VAR SLD_AB_Share       LIKE POLCOM.AB_Share NO-UNDO.
DEF VAR SLC_AB_Ref         LIKE POLCOM.AB_Ref NO-UNDO.
DEF VAR SLC_Pay_Frq        LIKE POLCOM.Pay_Frq NO-UNDO.
DEF VAR SLC_Agt_Code       LIKE POLCOM.Agt_Code NO-UNDO.
DEF VAR SLC_Agt_Area       LIKE POLCOM.Agt_Area NO-UNDO.
DEF VAR SLC_Agt_Type       LIKE POLCOM.Agt_Type NO-UNDO.
DEF VAR SLI_Level          LIKE POLCOM.Level NO-UNDO.
DEF VAR SLD_Com1_Rate      LIKE POLCOM.Com1_Rate NO-UNDO.
DEF VAR SLD_Com2_Rate      LIKE POLCOM.Com2_Rate NO-UNDO.
DEF VAR SLI_Com2_Period    LIKE POLCOM.Com2_Period NO-UNDO.
DEF VAR SLD_Com3_Rate      LIKE POLCOM.Com3_Rate NO-UNDO.
DEF VAR SLI_Com3_Period    LIKE POLCOM.Com3_Period NO-UNDO.
DEF VAR SLI_Acc_PIN        LIKE POLCOM.Acc_PIN NO-UNDO.
DEF VAR SLC_PremFormat     LIKE POLCOM.PremFormat NO-UNDO.
DEF VAR SLC_PolicyName     LIKE POLCOM.PolicyName NO-UNDO.
DEF VAR SLD_ChangeDate     LIKE POLCOM.Change_Date NO-UNDO.
DEF VAR SLL_CoInsurance    AS LOG  NO-UNDO.

DEF VAR LI_MaxPolicyPeriod AS INT  NO-UNDO.
DEF VAR LC_Program         AS CHAR          NO-UNDO.
DEF VAR LC_OldAction       AS CHAR          NO-UNDO.

DEF VAR LL_OldSystem       AS LOG           NO-UNDO.

DEF VAR LD_AmendPrem       AS DEC           NO-UNDO.
DEF VAR LL_OCAmendment     AS LOG           NO-UNDO.
DEF VAR LI_InceptBack      AS INT           NO-UNDO.
DEF VAR LL_PremiumPressed  AS LOG           NO-UNDO.

DEF VAR LI_SubSerNo        AS INT           NO-UNDO.
DEF VAR LC_DocType         AS CHAR          NO-UNDO.
DEF VAR LL_ReadyToIssue    AS LOG           NO-UNDO.
DEF VAR LL_IssueEdited     AS LOG           NO-UNDO.
DEF VAR LI_RoundPolCur     AS INT           NO-UNDO.
DEF VAR LI_CurDec          AS INT           NO-UNDO.
DEF VAR LI_LCDec           AS INT           NO-UNDO.

DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.

DEF VAR LC_Eagle      AS CHAR NO-UNDO.
DEF VAR LC_ChangeDate AS CHAR NO-UNDO.

DEF VAR LI_StpFrq       AS INT  NO-UNDO.
DEF VAR LI_TaxFrq       AS INT  NO-UNDO.
DEF VAR LC_Refund       AS CHAR NO-UNDO.
DEF VAR LD_WHAmtFC      AS DEC  NO-UNDO.
DEF VAR LD_WHAmtLC      AS DEC  NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR LD_NextAnniv    AS DATE NO-UNDO.

DEF VAR LL_MainFleet AS LOG  INIT NO NO-UNDO.
DEF VAR cPackageMain AS CHAR NO-UNDO.  /* Main Product in a Package */
DEF VAR iPackNbrPol AS INT NO-UNDO.
DEF VAR iPackageSerNo AS INT NO-UNDO.  /* Package Main Policy SerNo */
DEF VAR cMainPolicy AS CHAR NO-UNDO. /* as Product/PolicyNo */
DEF VAR nPackageProposals AS INT NO-UNDO.
DEF VAR iPackComboIndex AS INT NO-UNDO.
DEF VAR LL_PartiallyIssued AS LOG NO-UNDO.
DEF VAR LL_CompulsoryPackage AS LOG NO-UNDO.
DEF VAR li_MainPolserno     AS INT      NO-UNDO.

DEF BUFFER B-POLCOM        FOR POLCOM.

{incl\OfferPIN.i}
{incl\RollBack.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Inception POLCOM.Expiry POLCOM.Lang ~
POLCOM.PolicyName POLCOM.Agt_Code POLCOM.Nbr_Copies POLCOM.Rec_Type ~
POLCOM.OldSystem POLCOM.Pay_Frq 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LL_CoInsurance CB_Product B_Edit B_Reports ~
B_HELP B_Done LL_HasClaims Btn_SpecialClause SEL-SPCL Btn_Agent Btn_SMA ~
Btn_Covers Btn_Payment Btn_RICessions Btn_UWReq Btn_Premium Btn_Facultative ~
Btn_Reject Btn_Issue 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Src_of_Bus POLCOM.AB_Share ~
POLCOM.Inception POLCOM.Expiry POLCOM.Lang POLCOM.Cur_Code POLCOM.InsPIN ~
POLCOM.PolicyName POLCOM.Agt_Code POLCOM.Nbr_Risks POLCOM.Nbr_Copies ~
POLCOM.PropSigned POLCOM.Computation POLCOM.StpExempt POLCOM.Rec_Type ~
POLCOM.Endors_No POLCOM.Und_Yr POLCOM.EndInception POLCOM.OldSystem ~
POLCOM.FirstInception POLCOM.Issued POLCOM.Next_Premium POLCOM.PolicySigned ~
POLCOM.Pay_Frq POLCOM.Net_Premium POLCOM.Charges POLCOM.Policy_Cost ~
POLCOM.Fixed_Stamps POLCOM.Stamps POLCOM.Tax POLCOM.Fac_Share ~
POLCOM.Total_Premium POLCOM.Status_Date POLCOM.Net_Period POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.Pol_SerNo POLCOM.Proposal 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LL_CoInsurance LC_AB_Ref CB_Product ~
LL_Amendment LL_Renewal LC_CurCode LC_InsuredName LC_AgentName LL_HasClaims ~
LC_PremiumHdr SEL-SPCL LC_GCondRef LI_UwLvl LC_Status1 LI_PIN LC_PINName ~
iStrNo cEndHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.Computation POLCOM.StpExempt LL_Amendment ~
POLCOM.Endors_No LL_Renewal POLCOM.Und_Yr LC_CurCode POLCOM.EndInception ~
LC_InsuredName POLCOM.FirstInception POLCOM.Issued LC_AgentName ~
POLCOM.Next_Premium POLCOM.PolicySigned LL_HasClaims LC_PremiumHdr ~
POLCOM.Net_Premium POLCOM.Charges POLCOM.Policy_Cost POLCOM.Fixed_Stamps ~
POLCOM.Stamps POLCOM.Tax LC_GCondRef POLCOM.Fac_Share LI_UwLvl ~
POLCOM.Total_Premium LC_Status1 POLCOM.Status_Date POLCOM.Net_Period LI_PIN ~
LC_PINName POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Pol_SerNo iStrNo ~
cEndHdr 
&Scoped-define List-2 POLCOM.Src_of_Bus LL_CoInsurance LC_AB_Ref ~
POLCOM.AB_Share POLCOM.Inception POLCOM.Expiry POLCOM.Lang POLCOM.Cur_Code ~
POLCOM.InsPIN POLCOM.Agt_Code POLCOM.Nbr_Risks POLCOM.Nbr_Copies ~
POLCOM.PropSigned 
&Scoped-define List-3 Btn_SpecialClause SEL-SPCL Btn_Agent Btn_SMA ~
Btn_Covers Btn_Payment Btn_RICessions Btn_UWReq Btn_Premium Btn_Facultative ~
Btn_Reject Btn_Issue 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_PropData 
     LABEL "?" 
     SIZE 3.4 BY .81
     FONT 4.

DEFINE BUTTON Bn_Tarif 
     LABEL "Change Tarif..." 
     SIZE 19 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_Agent  NO-FOCUS
     LABEL "&Agent":L 
     SIZE 12.6 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_Covers  NO-FOCUS
     LABEL "&Coverages":L 
     SIZE 12.6 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_Facultative  NO-FOCUS
     LABEL "&Facultative":L 
     SIZE 18.2 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_Issue  NO-FOCUS
     LABEL "&Issue Policy":L 
     SIZE 44.2 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_Payment  NO-FOCUS
     LABEL "&Payment":L 
     SIZE 12.6 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_Premium  NO-FOCUS
     LABEL "Pre&mium":L 
     SIZE 12.6 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_Reject  NO-FOCUS
     LABEL "Reject":L 
     SIZE 12.6 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_RICessions  NO-FOCUS
     LABEL "&R/I Cessions":L 
     SIZE 18.2 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_SMA  NO-FOCUS
     LABEL "&Subject Assured":L 
     SIZE 18.2 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_SpecialClause 
     LABEL "Attached &Documents":L 
     SIZE 22.8 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_UWReq  NO-FOCUS
     LABEL "&U/w Req.":L 
     SIZE 12.6 BY 1.1
     FONT 4.

DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Undo Changes"
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Policy / Offer".

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "&Save":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE CB_Product AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Empty" 
     DROP-DOWN-LIST
     SIZE 70.8 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cEndHdr AS CHARACTER FORMAT " X(256)":U INITIAL " Endorsement" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE iStrNo AS INTEGER FORMAT " >>>9" INITIAL 0 
     LABEL "Strg#" 
      VIEW-AS TEXT 
     SIZE 8.4 BY .81 TOOLTIP "Strategy no"
     BGCOLOR 14 FGCOLOR 1 .

DEFINE VARIABLE LC_AB_Ref AS CHARACTER FORMAT "X(45)" 
     LABEL "Ref" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.2 BY 1 TOOLTIP "Ceding Co. Reference"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 39.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GCondRef AS CHARACTER FORMAT " X(20)":U 
     LABEL "Gn/C Ref" 
      VIEW-AS TEXT 
     SIZE 28 BY .62 TOOLTIP "General Conditions Reference"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 75.2 BY .81
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PremiumHdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Status1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 35.2 BY .62
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .81
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_UwLvl AS INTEGER FORMAT " >":U INITIAL 3 
      VIEW-AS TEXT 
     SIZE 3 BY .62 TOOLTIP "u/w Level"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-63
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 24 BY 5.

DEFINE RECTANGLE RECT-64
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 45.6 BY 8.67.

DEFINE RECTANGLE RECT-65
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 13.6 BY 3.91.

DEFINE RECTANGLE RECT-66
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 80.8 BY 3.91.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 24.6 BY 8.67.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 131.6 BY 5.95.

DEFINE RECTANGLE RECT-69
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 38.6 BY 16.14.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 32.2 BY 5.29.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 93.4 BY 1.57.

DEFINE RECTANGLE RECT-97
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 51.2 BY 2.81.

DEFINE VARIABLE SEL-SPCL AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 23 BY 4.62 TOOLTIP "Attached Documents"
     BGCOLOR 15 FGCOLOR 3  NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.4 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_CoInsurance AS LOGICAL INITIAL no 
     LABEL "Co-Insurance" 
     VIEW-AS TOGGLE-BOX
     SIZE 17 BY .86 TOOLTIP "Accepted in Co-Insurance"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 34.4 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_HasClaims AS LOGICAL INITIAL no 
     LABEL "Claim(s)" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.4 BY .81 TOOLTIP "Has Claims"
     FGCOLOR 12 FONT 23.

DEFINE VARIABLE LL_Package AS LOGICAL INITIAL no 
     LABEL "Package Product" 
     VIEW-AS TOGGLE-BOX
     SIZE 34.4 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_RIAmendment AS LOGICAL INITIAL no 
     LABEL "R/I Technical Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.4 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LL_RIAmendment AT ROW 12.14 COL 26.2
     Bn_PropData AT ROW 2.19 COL 103 HELP
          "Proposal Data"
     Bn_Tarif AT ROW 4.05 COL 62.6 HELP
          "Change Tarif"
     POLCOM.Src_of_Bus AT ROW 4 COL 30.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.8 BY 2.19
          FGCOLOR 4 FONT 4
     LL_CoInsurance AT ROW 5.19 COL 44.8 HELP
          "Is Business Accepted in Co-Insurance?"
     LC_AB_Ref AT ROW 6.29 COL 33.2 COLON-ALIGNED HELP
          "Enter Ceding Co. Reference" DEBLANK  AUTO-RETURN 
     POLCOM.AB_Share AT ROW 6.29 COL 67.4 COLON-ALIGNED
          LABEL "o/shr" FORMAT ">>9.999%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1 TOOLTIP "Our Share"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Inception AT ROW 3.81 COL 116.4 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Expiry AT ROW 4.91 COL 116.4 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Lang AT ROW 4.05 COL 16.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "English", "0":U,
"French", "1":U,
"Arabic", "2":U
          SIZE 11.8 BY 3.14 TOOLTIP "Policy Language"
          FGCOLOR 1 FONT 4
     POLCOM.Cur_Code AT ROW 7.62 COL 33.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XX"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.2 BY 1
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.InsPIN AT ROW 8.95 COL 10.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.PolicyName AT ROW 10 COL 10.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "P/Holder"
          VIEW-AS FILL-IN NATIVE 
          SIZE 81.4 BY 1 TOOLTIP "Policy Holder as Printed on the Policy"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     POLCOM.Agt_Code AT ROW 11.05 COL 10.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Agent" FORMAT "x(4)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Nbr_Risks AT ROW 12.19 COL 10.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Change_Date AT ROW 13.1 COL 116.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 12 FGCOLOR 15 
     POLCOM.Nbr_Copies AT ROW 13.24 COL 10.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.PropSigned AT ROW 12.95 COL 26.2
          VIEW-AS TOGGLE-BOX
          SIZE 19.2 BY .62 TOOLTIP "Signed Proposal?"
          FGCOLOR 1 FONT 4
     POLCOM.Computation AT ROW 13.81 COL 72.4
          LABEL "Tax"
          VIEW-AS TOGGLE-BOX
          SIZE 8 BY .62 TOOLTIP "Policy Holder does not Pay Taxes?"
          FGCOLOR 3 FONT 4
     POLCOM.StpExempt AT ROW 12.95 COL 72.4
          LABEL "Stamps"
          VIEW-AS TOGGLE-BOX
          SIZE 11 BY .62
          FGCOLOR 3 FONT 4
     B_Save AT ROW 14.76 COL 31 HELP
          "Save Record"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 133.2 BY 24.05
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     B_Cancel AT ROW 14.76 COL 36.4 HELP
          "Cancel Changes"
     CB_Product AT ROW 2 COL 9.8 COLON-ALIGNED HELP
          "Select Product"
     LL_FleetPolicy AT ROW 3.29 COL 44.8 HELP
          "Fleet Policy?"
     POLCOM.Rec_Type AT ROW 4.1 COL 2.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.2 BY 3.14 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     LL_Amendment AT ROW 6.19 COL 83
     POLCOM.Endors_No AT ROW 6.38 COL 116.4 COLON-ALIGNED
          LABEL "no" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1 TOOLTIP "Endorsement#"
          BGCOLOR 15 FGCOLOR 1 
     LL_Renewal AT ROW 7 COL 83
     POLCOM.Und_Yr AT ROW 7.62 COL 10.6 COLON-ALIGNED
          LABEL "U/year"
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1
          BGCOLOR 1 FGCOLOR 15 
     LC_CurCode AT ROW 7.62 COL 39.8 COLON-ALIGNED NO-LABEL
     POLCOM.EndInception AT ROW 7.52 COL 116.4 COLON-ALIGNED
          LABEL "Inception"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1 TOOLTIP "Endorsement Inception"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.OldSystem AT ROW 8 COL 83
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .62 TOOLTIP "Active if Old System Policy"
          FGCOLOR 3 FONT 4
     LC_InsuredName AT ROW 8.95 COL 26 NO-LABEL
     POLCOM.FirstInception AT ROW 8.95 COL 116.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Issued AT ROW 10 COL 116.4 COLON-ALIGNED
          LABEL "Issued on"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_AgentName AT ROW 11.05 COL 26 NO-LABEL
     POLCOM.Next_Premium AT ROW 11.05 COL 116.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.NextRIPrem AT ROW 12.1 COL 116.4 COLON-ALIGNED
          LABEL "Next R/I"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1 TOOLTIP "Next R/I Premium Cession"
          BGCOLOR 7 FGCOLOR 11 
     LL_Package AT ROW 3.29 COL 44.8 HELP
          "Part of Package Policy?"
     POLCOM.PolicySigned AT ROW 13.81 COL 26.2
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .62 TOOLTIP "Signed Policy?"
          FGCOLOR 1 FONT 4
     B_Edit AT ROW 14.76 COL 25.8 HELP
          "Edit Record"
     B_Reports AT ROW 14.76 COL 54 HELP
          "Reports"
     B_HELP AT ROW 14.76 COL 59.2 HELP
          "Help"
     B_Done AT ROW 14.76 COL 64.4 HELP
          "Exit"
     LL_HasClaims AT ROW 14.81 COL 2.8
     Btn_SpecialClause AT ROW 14.81 COL 71.2 HELP
          "Policy Attached Documents"
     LC_PremiumHdr AT ROW 14.76 COL 109.4 COLON-ALIGNED NO-LABEL
     SEL-SPCL AT ROW 16.29 COL 71.2 HELP
          "Policy Components List" NO-LABEL
     POLCOM.Pay_Frq AT ROW 16.71 COL 4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "Y":U,
"Half-yearly", "H":U,
"Quarterly", "Q":U,
"Monthly", "M":U,
"Single Premium", "S":U
          SIZE 19 BY 4.19
          FGCOLOR 1 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 133.2 BY 24.05
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Net_Premium AT ROW 15.76 COL 109.4 COLON-ALIGNED
          LABEL "Net"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Charges AT ROW 16.76 COL 109.4 COLON-ALIGNED
          LABEL "Charge"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21 BY 1
          BGCOLOR 7 FGCOLOR 15 
     POLCOM.Policy_Cost AT ROW 17.76 COL 109.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 21 BY 1
          BGCOLOR 7 FGCOLOR 15 
     POLCOM.Fixed_Stamps AT ROW 18.76 COL 109.4 COLON-ALIGNED
          LABEL "Fixed"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21 BY 1
          BGCOLOR 7 FGCOLOR 15 
     POLCOM.Stamps AT ROW 19.76 COL 109.4 COLON-ALIGNED
          LABEL "P/Stps"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21 BY 1
          BGCOLOR 7 FGCOLOR 15 
     POLCOM.Tax AT ROW 20.76 COL 109.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 21 BY 1
          BGCOLOR 7 FGCOLOR 15 
     LC_GCondRef AT ROW 21.14 COL 10.8 COLON-ALIGNED
     POLCOM.Fac_Share AT ROW 21.14 COL 53 COLON-ALIGNED
          LABEL "Facultative" FORMAT " >>9.99 %"
           VIEW-AS TEXT 
          SIZE 11.6 BY .62
          BGCOLOR 12 FGCOLOR 15 
     LI_UwLvl AT ROW 21.14 COL 65.2 COLON-ALIGNED NO-LABEL
     POLCOM.Total_Premium AT ROW 21.76 COL 109.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 21 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_Status1 AT ROW 21.91 COL 10.8 COLON-ALIGNED
     POLCOM.Status_Date AT ROW 21.91 COL 53 COLON-ALIGNED
          LABEL "as at"
           VIEW-AS TEXT 
          SIZE 15.2 BY .62
          BGCOLOR 15 FGCOLOR 12 
     POLCOM.Net_Period AT ROW 22.86 COL 109.4 COLON-ALIGNED
          LABEL "Period Net" FORMAT ">,>>>,>>>,>>9.99<"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21 BY 1
          BGCOLOR 7 FGCOLOR 14 
     Btn_Agent AT ROW 16.29 COL 25.8 HELP
          "Agent, Collector Information"
     Btn_SMA AT ROW 16.29 COL 38.8 HELP
          "View/Edit Subject Matter Assured"
     Btn_Covers AT ROW 16.29 COL 57.4 HELP
          "Insurance Coverages"
     Btn_Payment AT ROW 17.48 COL 25.8 HELP
          "Policy Payment Mode"
     Btn_RICessions AT ROW 17.48 COL 38.8 HELP
          "Reinsurance Cessions"
     Btn_UWReq AT ROW 17.48 COL 57.4 HELP
          "U/writing Requirements"
     Btn_Premium AT ROW 18.62 COL 25.8 HELP
          "Premium Details"
     Btn_Facultative AT ROW 18.62 COL 38.8 HELP
          "Facultative Cessions"
     Btn_Reject AT ROW 18.62 COL 57.4 HELP
          "Reject Proposal"
     Btn_Issue AT ROW 19.76 COL 25.8 HELP
          "Issue Policy/Endorsement"
     LI_PIN AT ROW 1.1 COL 9.8 COLON-ALIGNED
     LC_PINName AT ROW 1.1 COL 25.6 NO-LABEL
     POLCOM.Policy_No AT ROW 1.1 COL 110.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Policy no" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.1 COL 124.2 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 133.2 BY 24.05
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Pol_SerNo AT ROW 1.76 COL 110.6 COLON-ALIGNED
          LABEL "s/n" FORMAT " ->>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 19.8 BY .62
          BGCOLOR 7 FGCOLOR 11 
     iStrNo AT ROW 2.1 COL 90.4 COLON-ALIGNED
     POLCOM.Proposal AT ROW 2.43 COL 116.4 COLON-ALIGNED
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 15 
     cEndHdr AT ROW 5.76 COL 100.2 COLON-ALIGNED NO-LABEL
     " Status" VIEW-AS TEXT
          SIZE 7.4 BY .62 AT ROW 3.29 COL 2.4
          FONT 4
     " Policy Period" VIEW-AS TEXT
          SIZE 13.8 BY .62 AT ROW 3.29 COL 102.2
          FONT 4
     " Language" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 3.29 COL 16.4
          FONT 4
     " Source" VIEW-AS TEXT
          SIZE 8.2 BY .62 AT ROW 3.29 COL 30
          FONT 4
     " Exempted from" VIEW-AS TEXT
          SIZE 15.4 BY .62 AT ROW 12.19 COL 71.6
          FONT 4
     " Frequency" VIEW-AS TEXT
          SIZE 11.8 BY .62 AT ROW 15.81 COL 2.8
          FONT 4
     RECT-63 AT ROW 16.1 COL 1.6
     RECT-64 AT ROW 12.43 COL 25.2
     RECT-65 AT ROW 3.57 COL 15.6
     RECT-66 AT ROW 3.57 COL 1.6
     RECT-67 AT ROW 12.43 COL 70.4
     RECT-68 AT ROW 8.76 COL 1.6
     RECT-69 AT ROW 8.76 COL 94.6
     RECT-70 AT ROW 3.57 COL 101
     RECT-8 AT ROW 14.62 COL 1.6
     RECT-97 AT ROW 6.05 COL 82
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 133.2 BY 24.05
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-CESSION B "?" ? ims CESSION
      TABLE: B-PRODSTR B "?" ? ims PRODSTR
      TABLE: B-PRODUCT B "?" ? ims PRODUCT
      TABLE: P-FACESS T "NEW SHARED" NO-UNDO ims FACESS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Insurance Portfolio"
         COLUMN             = 64
         ROW                = 8.1
         HEIGHT             = 24.05
         WIDTH              = 133.2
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
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* SETTINGS FOR FILL-IN POLCOM.AB_Share IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR BUTTON Bn_PropData IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_PropData:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Tarif IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Tarif:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Btn_Agent IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_Covers IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_Facultative IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_Issue IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_Payment IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_Premium IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_Reject IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_RICessions IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_SMA IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_SpecialClause IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_UWReq IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLMAIN-FORM".

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cEndHdr IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Change_Date IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       POLCOM.Change_Date:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Charges IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX POLCOM.Computation IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Cur_Code IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Cur_Code:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.FirstInception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Fixed_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       POLCOM.InsPIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Issued IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN iStrNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET POLCOM.Lang IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_AB_Ref IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_GCondRef IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PremiumHdr IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Status1 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_UwLvl IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Amendment IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_CoInsurance IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_HasClaims IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Package IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Package:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Renewal IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_RIAmendment IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_RIAmendment:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Nbr_Copies IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Risks IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Net_Period IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Net_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.NextRIPrem IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       POLCOM.NextRIPrem:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Next_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR TOGGLE-BOX POLCOM.PolicySigned IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Cost IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR TOGGLE-BOX POLCOM.PropSigned IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RECTANGLE RECT-63 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-64 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-65 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-66 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-68 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-69 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-97 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-SPCL IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Src_of_Bus IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Status_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX POLCOM.StpExempt IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Tax IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Total_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Und_Yr IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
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

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.AB_Share
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.AB_Share MAIN-WIN
ON LEAVE OF POLCOM.AB_Share IN FRAME MAIN-FRAME /* o/shr */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 OR
      {&SELF-NAME} > 100 THEN DO:
      MESSAGE "Invalid Accepted Business Share %" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Agt_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Agt_Code MAIN-WIN
ON HELP OF POLCOM.Agt_Code IN FRAME MAIN-FRAME /* Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AgentName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\Agents.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Agt_Code MAIN-WIN
ON LEAVE OF POLCOM.Agt_Code IN FRAME MAIN-FRAME /* Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AgentName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} = "" THEN DO:
     ASSIGN {&DESC-FIELD}:SCREEN-VALUE = "*** Invalid Agent Code ***".
     RETURN NO-APPLY.
  END.
  IF (LL_Renewal OR LL_Amendment) AND
     POLCOM.Agt_Code <> LC_OrgAgent THEN DO:
     ASSIGN LL_Work = no.
     MESSAGE "Sure you want to Change the Agent/Broker?" SKIP(1)
             "     This will be Logged and Reported." SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm"
      UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         POLCOM.Agt_Code = LC_OrgAgent.
         DISPLAY POLCOM.Agt_Code
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         RUN PolicyLog("Agent Changed from: " + LC_OrgAgent + " To: " + POLCOM.Agt_Code).
      END.
  END.
  /* {incl\IfHelpGo.i} */
  RUN lib\GetAgent.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  IF RETURN-VALUE = "" THEN DO:
     {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
RUN SetAgentCom.
     IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  END.
  ELSE DO:
     APPLY "HELP" TO {&SELF-NAME}.
     RETURN NO-APPLY.
  END.

  FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
  IF AVAILABLE AGENTS THEN DO:
     RUN lib\CheckBList.p (Agents.Pin, "A", OUTPUT LL_Work).
     IF LL_Work THEN DO:
       MESSAGE "Agent : " Polcom.Agt_Code +  "-" LC_AgentName:SCREEN-VALUE SKIP(1)
              "               IS BLACKLISTED" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
  END.   

  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PropData
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PropData MAIN-WIN
ON CHOOSE OF Bn_PropData IN FRAME MAIN-FRAME /* ? */
DO:
   RUN SeeOtherData.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Tarif
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Tarif MAIN-WIN
ON CHOOSE OF Bn_Tarif IN FRAME MAIN-FRAME /* Change Tarif... */
DO:
   RUN ChangeTarif.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Agent MAIN-WIN
ON CHOOSE OF Btn_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
   IF LL_RIAmendment THEN DO:
      RUN RIAmendMsg.
      RETURN "ERROR".
   END.   ASSIGN LC_OldAction = LC_Action       /* Save Action */
          LC_Action    = (IF POLCOM.OldSystem AND NOT LL_Proposal
                             THEN "View" ELSE LC_Action)
          LC_Program   = "insur\PolCAgt.w".
   RUN RunProgram ("S").
   ASSIGN LC_Action = LC_OldAction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Agent MAIN-WIN
ON END-ERROR OF Btn_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Covers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Covers MAIN-WIN
ON CHOOSE OF Btn_Covers IN FRAME MAIN-FRAME /* Coverages */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
    RUN SetCovers.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Facultative
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Facultative MAIN-WIN
ON CHOOSE OF Btn_Facultative IN FRAME MAIN-FRAME /* Facultative */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
    RUN Facultative.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Issue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Issue MAIN-WIN
ON CHOOSE OF Btn_Issue IN FRAME MAIN-FRAME /* Issue Policy */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
   RUN IssueProposal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Payment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Payment MAIN-WIN
ON CHOOSE OF Btn_Payment IN FRAME MAIN-FRAME /* Payment */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
   IF LL_RIAmendment THEN DO:
      RUN RIAmendMsg.
      RETURN "ERROR".
   END.   ASSIGN LC_OldAction = LC_Action       /* Save Action */
          LC_Action    = (IF POLCOM.OldSystem AND NOT LL_Proposal
                             THEN "View" ELSE LC_Action)
          LC_Program = "insur\PolPaym.w".
   RUN RunProgram ("S").
   ASSIGN LC_Action = LC_OldAction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Premium
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Premium MAIN-WIN
ON CHOOSE OF Btn_Premium IN FRAME MAIN-FRAME /* Premium */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
   ASSIGN LC_OldAction = LC_Action       /* Save Action */
          LC_Action    = (IF POLCOM.OldSystem AND NOT LL_Proposal
                             THEN "View" ELSE LC_Action)
          LC_Program = "insur\PolPrem.w".
   RUN SetTaxRates.
   DISPLAY POLCOM.Computation POLCOM.StpExempt WITH FRAME MAIN-FRAME.
   RUN RunProgram ("P").
   ASSIGN LC_Action = LC_OldAction
          LL_PremiumPressed = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Reject
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Reject MAIN-WIN
ON CHOOSE OF Btn_Reject IN FRAME MAIN-FRAME /* Reject */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
    RUN RejectProposal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_RICessions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_RICessions MAIN-WIN
ON CHOOSE OF Btn_RICessions IN FRAME MAIN-FRAME /* R/I Cessions */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
   ASSIGN LC_OldAction = LC_Action.       /* Save Action */
   IF POLCOM.OldSystem AND LC_OldAction <> "View" THEN
      LC_Action = "Edit".
   IF LI_UWLevel < 3    /* Only 3rd u/w deals with R/I Cessions */
      THEN ASSIGN LC_Program = "insur\PolEval.w".
      ELSE ASSIGN LC_Program = "insur\PolRiCes.w".
   RUN RunProgram ("S").
   /*DISPLAY POLCOM.Fac_Share WITH FRAME MAIN-FRAME.*/
    ASSIGN POLCOM.Fac_Share:SCREEN-VALUE = STRING(POLCOM.Fac_Share).
    ASSIGN LC_Action = LC_OldAction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SMA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SMA MAIN-WIN
ON CHOOSE OF Btn_SMA IN FRAME MAIN-FRAME /* Subject Assured */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
    RUN SubjectAssured.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SpecialClause
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SpecialClause MAIN-WIN
ON CHOOSE OF Btn_SpecialClause IN FRAME MAIN-FRAME /* Attached Documents */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
   IF LL_RIAmendment THEN DO:
      RUN RIAmendMsg.
      RETURN "ERROR".
   END.
   ASSIGN LC_OldAction = LC_Action       /* Save Action */
          LC_Action    = (IF POLCOM.OldSystem AND NOT LL_Proposal
                             THEN "View" ELSE LC_Action)
          LC_Program = "insur\PolSpcl.w".
   RUN RunProgram ("S").
   IF RETURN-VALUE <> "" THEN DO:
      ASSIGN LC_Action = LC_OldAction.
      RETURN NO-APPLY.
   END.
   IF LC_Action <> "View" THEN DO:
      RUN AllwaysIncludeSpcl.
      RUN CoverBasedSpcl.
      ASSIGN LC_Program         = "insur\PSpcList.p"
             LC_Program = GetProgram(LC_Program, GL_Develop).
      RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, OUTPUT LC_WORK).
      ASSIGN SEL-SPCL:LIST-ITEMS = LC_Work.
      DISPLAY SEL-SPCL
         WITH FRAME MAIN-FRAME.
   END.
   ASSIGN LC_Action = LC_OldAction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_UWReq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_UWReq MAIN-WIN
ON CHOOSE OF Btn_UWReq IN FRAME MAIN-FRAME /* U/w Req. */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
   ASSIGN LC_OldAction = LC_Action       /* Save Action */
          LC_Action    = (IF POLCOM.OldSystem AND NOT LL_Proposal
                             THEN "View" ELSE LC_Action)
          LC_Program = "insur\PolUWReq.w".
   RUN RunProgram ("S").
   ASSIGN LC_Action = LC_OldAction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   RUN RestoreData.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LC_Action <> "View" THEN DO:
      RUN PolicyLog.
      /*
      IF LI_UWLevel = 1 AND
         INDEX("45678",POLCOM.Status_Code) > 0 THEN DO:
         LL_WORK = no.
         MESSAGE "You're Sending the Case to" SKIP(1)
                 "the 2nd u/writer - Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm Action"
          UPDATE LL_WORK.
         IF NOT LL_WORK THEN RETURN NO-APPLY.
      END.
      */
   END.
   IF NUM-ENTRIES(CB_Product:LIST-ITEMS) > 1 THEN DO:
      IF LL_PartiallyIssued THEN DO:
         LL_Work = no.
         MESSAGE "Attention!" GC_UserID SKIP(1)
                 "This is a Package Policy that is PARTIALLY ISSUED," SKIP
                 "You still have" STRING(nPackageProposals,">>9") "NOT ISSUED PROPOSALS," SKIP(1)
                 "which need to be ISSUED to Complete the PACKAGE!" SKIP(1)
                 "Sure you want to Leave Now?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Package Partially Issued..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN NO-APPLY.
      END.
      FIND POLCOM WHERE RECID(POLCOM) = ORGPOL-RECID NO-LOCK NO-ERROR.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN .
    END.
    RUN SetEdit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   IF PRODUCT.Group_Pol THEN DO:
      RUN PrintGroup.
   END.
   ELSE DO:
      RUN PrintLogic.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Product MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CB_Product IN FRAME MAIN-FRAME /* Product */
DO:
   MESSAGE cPackageMain iPackageSerNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Product MAIN-WIN
ON VALUE-CHANGED OF CB_Product IN FRAME MAIN-FRAME /* Product */
DO:
   RUN SetPolicy.
   ASSIGN CB_Product = "Empty"
          CB_Product:LIST-ITEMS = "Empty"
          CB_Product:SCREEN-VALUE = "Empty".
   RUN SetTables.
   DISPLAY CB_Product WITH FRAME MAIN-FRAME.
   RUN SetFrame.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Change_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Change_Date MAIN-WIN
ON LEAVE OF POLCOM.Change_Date IN FRAME MAIN-FRAME /* Change on */
DO:
   RUN ValidateChangeDate.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Cur_Code MAIN-WIN
ON HELP OF POLCOM.Cur_Code IN FRAME MAIN-FRAME /* C/Y */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_CurCode
  &SCOPED-DEFINE DISPLAY-MSG     no
  {incl\FldHelp.i "help\Cur_Code.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Cur_Code MAIN-WIN
ON LEAVE OF POLCOM.Cur_Code IN FRAME MAIN-FRAME /* C/Y */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_CurCode
  &SCOPED-DEFINE DISPLAY-MSG     no
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetCYDes.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT LC_WORK).
   ASSIGN {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1, LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.EndInception
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.EndInception MAIN-WIN
ON LEAVE OF POLCOM.EndInception IN FRAME MAIN-FRAME /* Inception */
DO:
   ASSIGN {&SELF-NAME}.
   IF ERROR-STATUS:ERROR OR {&SELF-NAME} = ? THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Endors_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Endors_No MAIN-WIN
ON LEAVE OF POLCOM.Endors_No IN FRAME MAIN-FRAME /* no */
DO:
   ASSIGN POLCOM.Endors_No.
   RUN CheckEndorsNo.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Expiry
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Expiry MAIN-WIN
ON LEAVE OF POLCOM.Expiry IN FRAME MAIN-FRAME /* Expiry */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR  THEN RETURN NO-APPLY.
   IF {&SELF-NAME} = ? OR
      {&SELF-NAME} <= POLCOM.Inception THEN DO:
      MESSAGE "Invalid Expiry Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN SetFrequency.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.FirstInception
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.FirstInception MAIN-WIN
ON LEAVE OF POLCOM.FirstInception IN FRAME MAIN-FRAME /* 1st Inception */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR OR {&SELF-NAME} = ? THEN RETURN NO-APPLY.
   IF PRODUCT.Long_Term THEN DO:
      IF POLCOM.FirstInception <> POLCOM.Inception THEN DO:
         MESSAGE "First Inception must be = to Inception Date!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      IF POLCOM.FirstInception > POLCOM.Inception THEN DO:
         MESSAGE "First Inception must be <= to Inception Date!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Inception
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Inception MAIN-WIN
ON LEAVE OF POLCOM.Inception IN FRAME MAIN-FRAME /* Inception */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR  THEN RETURN NO-APPLY.
   IF {&SELF-NAME} < TODAY AND
      ((TODAY - {&SELF-NAME}) > LI_InceptBack) /* AND
      NOT LL_OldSystem */ THEN DO:
      MESSAGE "Inception is Far Behind Today!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF NOT LL_Amendment THEN DO:
      IF NOT LL_OldSystem THEN
         ASSIGN POLCOM.Und_Yr = YEAR(TODAY).
      ASSIGN POLCOM.Und_Yr:SCREEN-VALUE = STRING(POLCOM.Und_Yr,"9999").
      IF LL_Renewal THEN DO:
         ASSIGN POLCOM.EndInception = POLCOM.Inception.
         DISPLAY POLCOM.EndInception WITH FRAME MAIN-FRAME.
      END.
   END.
   IF NOT LL_Amendment AND
      NOT LL_Renewal   AND
      NOT LL_OldSystem THEN
      ASSIGN POLCOM.FirstInception = {&SELF-NAME}
             POLCOM.FirstInception:SCREEN-VALUE = STRING({&SELF-NAME},"99/99/9999").
   IF {&NON-MARINE-CASE} THEN DO:
      IF POLCOM.Expiry = ? OR
         POLCOM.Inception >= POLCOM.Expiry THEN DO:
         ASSIGN LD_WDate = {&SELF-NAME}.
         RUN lib\AddMth.p (INPUT-OUTPUT LD_WDate, 12).
         IF lFleetMbr THEN DO:
            IF NOT FLEETPOL.SameExpiry THEN
               ASSIGN POLCOM.Expiry = LD_WDate
                      POLCOM.Expiry:SCREEN-VALUE = STRING(LD_WDate, "99/99/9999").
         END.
         ELSE DO:
            ASSIGN POLCOM.Expiry = LD_WDate
                   POLCOM.Expiry:SCREEN-VALUE = STRING(LD_WDate, "99/99/9999").
         END.
      END.
   END.
   ELSE DO:
      IF PRODUCT.Open_Cover THEN DO:
         IF POLCOM.Policy_Seq = 0 THEN DO:
            /* ASSIGN LD_WDate = DATE(12,31, YEAR({&SELF-NAME})). */
            ASSIGN LD_WDate = {&SELF-NAME}.
            RUN lib\AddMth.p (INPUT-OUTPUT LD_WDate, 12).
            ASSIGN POLCOM.Expiry = LD_WDate
                   POLCOM.Expiry:SCREEN-VALUE = STRING(LD_WDate, "99/99/9999").
         END.
         ELSE DO:
            FIND MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type  = "1"
                               AND MAIN-BUFFER.PRODUCT   = POLCOM.Product
                               AND MAIN-BUFFER.Policy_No = POLCOM.Policy_No
                               AND MAIN-BUFFER.Policy_Seq = 0 NO-LOCK NO-ERROR.
            IF NOT AVAILABLE MAIN-BUFFER THEN DO:
               MESSAGE "Could Not Find Open Cover Main Record!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
            END.
            ELSE DO:
               /* ASSIGN LD_WDate = DATE(12,31, YEAR(MAIN-BUFFER.Inception)). */
               ASSIGN LD_WDate = MAIN-BUFFER.Expiry.
               IF POLCOM.Inception > LD_WDate THEN DO:
                  MESSAGE "Certificate Inception Cannot be > Open Cover Expiry!"
                          "O/C Policy Period:" STRING(MAIN-BUFFER.Inception,"99/99/9999") "-"
                          STRING(MAIN-BUFFER.Expiry,"99/99/9999") SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  RETURN NO-APPLY.
               END.
               IF POLCOM.Inception < MAIN-BUFFER.Inception THEN DO:
                  MESSAGE "Certificate Inception Cannot be < Open Cover Inception!" SKIP(1)
                          "O/C Policy Period:" STRING(MAIN-BUFFER.Inception,"99/99/9999") "-"
                          STRING(MAIN-BUFFER.Expiry,"99/99/9999") SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  RETURN NO-APPLY.
               END.
               /* PENDING ISSUE: What about Certificate U/Year? */
               
            END.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.InsPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.InsPIN MAIN-WIN
ON HELP OF POLCOM.InsPIN IN FRAME MAIN-FRAME /* Insured */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_InsuredName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE ADD-NEW       yes
  {incl\PINHelp.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
  &UNDEFINE      ADD-NEW
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.InsPIN MAIN-WIN
ON LEAVE OF POLCOM.InsPIN IN FRAME MAIN-FRAME /* Insured */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_InsuredName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN DO:
     IF POLCOM.Src_of_Bus = "1" THEN
        ASSIGN LC_InsuredName:SCREEN-VALUE = "".
     ELSE
        ASSIGN LC_InsuredName:SCREEN-VALUE = "*** ERROR - Invalid Insured PIN ***".
     RETURN.
  END.
  {incl\PINLeave.i}
  FIND PERSONS WHERE PERSONS.PIN = INTEGER(POLCOM.InsPIN:SCREEN-VALUE) NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN NO-APPLY.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "Insured Status Must Be NORMAL." SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF LI_PIN <> LI_OfferPIN AND
     INTEGER(POLCOM.InsPIN:SCREEN-VALUE) = LI_OfferPIN THEN DO:
     MESSAGE "Invalid Insured PIN!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
  ASSIGN POLCOM.InsPIN.
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Issued
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Issued MAIN-WIN
ON LEAVE OF POLCOM.Issued IN FRAME MAIN-FRAME /* Issued on */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR OR {&SELF-NAME} = ? THEN RETURN NO-APPLY.
   ASSIGN POLCOM.Und_Yr = YEAR({&SELF-NAME})
          LL_IssueEdited = yes.
   IF PRODUCT.Long_Term THEN DO:
      MESSAGE "ATTENTION! Please, Make sure you've entered" SKIP
              "THE FIRST ISSUE DATE of the Policy !" SKIP(1)
              "       U/Year will be Set to:" POLCOM.Und_Yr SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      MESSAGE "ATTENTION!    Please, Make sure you've entered the" SKIP
              "Issue Date of the Policy OR of its Latest Renewal!" SKIP(1)
              "       U/Year will be Set to:" POLCOM.Und_Yr SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   DISPLAY POLCOM.Und_Yr WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Lang
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Lang MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Lang IN FRAME MAIN-FRAME /* Language */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_AB_Ref
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AB_Ref MAIN-WIN
ON LEAVE OF LC_AB_Ref IN FRAME MAIN-FRAME /* Ref */
DO:
   ASSIGN LC_AB_Ref.
   IF INDEX(LC_AB_Ref,"|") > 0 THEN DO:
      ASSIGN LC_AB_Ref = REPLACE(LC_AB_Ref,"|","/")
             LC_AB_Ref:SCREEN-VALUE = LC_AB_Ref.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_PINName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE ADD-NEW       no
  {incl\PINHelp.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
  &UNDEFINE      ADD-NEW
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_PINName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINLeave.i}
  FIND PERSONS WHERE PERSONS.PIN = INTEGER(LI_PIN:SCREEN-VALUE) NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN NO-APPLY.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "Policy Holder Status Must Be NORMAL!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF PERSONS.Gender = "I" THEN DO:
     MESSAGE "Policy Holder Cannot be Changed to an Insurance Company!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN LI_PIN.
  IF LI_PIN <> LI_OfferPIN THEN DO:
     ASSIGN POLCOM.PIN = LI_PIN
            POLCOM.InsPIN = LI_PIN
            POLCOM.PolicyName = {incl\FullName.i}
            LC_InsuredName = POLCOM.PolicyName.
     DISPLAY POLCOM.InsPIN POLCOM.PolicyName LC_InsuredName WITH FRAME MAIN-FRAME.
  END.
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CoInsurance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CoInsurance MAIN-WIN
ON VALUE-CHANGED OF LL_CoInsurance IN FRAME MAIN-FRAME /* Co-Insurance */
DO:
   ASSIGN LL_CoInsurance.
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


&Scoped-define SELF-NAME LL_HasClaims
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_HasClaims MAIN-WIN
ON VALUE-CHANGED OF LL_HasClaims IN FRAME MAIN-FRAME /* Claim(s) */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Package
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Package MAIN-WIN
ON VALUE-CHANGED OF LL_Package IN FRAME MAIN-FRAME /* Package Product */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_RIAmendment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_RIAmendment MAIN-WIN
ON VALUE-CHANGED OF LL_RIAmendment IN FRAME MAIN-FRAME /* R/I Technical Amendment */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Nbr_Copies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Nbr_Copies MAIN-WIN
ON LEAVE OF POLCOM.Nbr_Copies IN FRAME MAIN-FRAME /* #Copies */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < 2 THEN DO:
      IF NOT lFleetMbr THEN DO:
         MESSAGE "Minimum #Copies is 2" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   IF {&SELF-NAME} > 5 THEN DO:
      MESSAGE "#Copies could be Wrong!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Nbr_Risks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Nbr_Risks MAIN-WIN
ON LEAVE OF POLCOM.Nbr_Risks IN FRAME MAIN-FRAME /* #Risks */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < 1 THEN DO:
      MESSAGE "Invalid #Risks!".
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Next_Premium
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Next_Premium MAIN-WIN
ON LEAVE OF POLCOM.Next_Premium IN FRAME MAIN-FRAME /* Next Renewal */
DO:
   ASSIGN {&SELF-NAME}.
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.PolicyName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.PolicyName MAIN-WIN
ON LEAVE OF POLCOM.PolicyName IN FRAME MAIN-FRAME /* P/Holder */
DO:
   RUN OLPolicyName.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN CheckName. /*celine */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.PropSigned
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.PropSigned MAIN-WIN
ON VALUE-CHANGED OF POLCOM.PropSigned IN FRAME MAIN-FRAME /* Proposal signed */
DO:
   ASSIGN {&SELF-NAME}.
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


&Scoped-define SELF-NAME SEL-SPCL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-SPCL MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-SPCL IN FRAME MAIN-FRAME
DO:
   IF Btn_SpecialClause:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_SpecialClause. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "1" THEN DO:         /* Accepted Business */
      IF LL_FleetPolicy THEN DO:
         MESSAGE "Fleet Policy Cannot be Accepted!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN {&SELF-NAME} = "0"
                {&SELF-NAME}:SCREEN-VALUE = "0".
         RETURN NO-APPLY.
      END.
      ASSIGN LC_AB_Ref:SENSITIVE          = yes
             POLCOM.AB_Share:SENSITIVE    = yes
             LL_CoInsurance:SENSITIVE     = yes
             POLCOM.ChargesPct            = 0.
   END.
   ELSE DO:                               /* Direct Business */
      ASSIGN LC_AB_Ref                    = ""
             POLCOM.AB_Share              = 0
             LL_CoInsurance  = no
             LC_AB_Ref:SENSITIVE           = no
             POLCOM.AB_Share:SENSITIVE    = no
             LL_CoInsurance:SENSITIVE     = no
             LC_AB_Ref:SCREEN-VALUE       = ""
             POLCOM.AB_Share:SCREEN-VALUE = ""
             POLCOM.ChargesPct            = (IF POLCOM.ChargesPct <> 0 AND
                                                POLCOM.ChargesPct <> PRODSTR.Charges_Pct
                                                THEN POLCOM.ChargesPct 
                                                ELSE PRODSTR.Charges_Pct).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Und_Yr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Und_Yr MAIN-WIN
ON LEAVE OF POLCOM.Und_Yr IN FRAME MAIN-FRAME /* U/year */
DO:
  /* Valid for OldSystem Policy Only */
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} > YEAR(POLCOM.Inception) + 1 OR
     {&SELF-NAME} < YEAR(POLCOM.Inception) - 1 THEN DO:
     MESSAGE "Invalid U/Year!" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
IF P_Action <> "View" THEN DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   RUN lib\canupdatepol.p(BUFFER polcom, OUTPUT ll_work).
   IF ll_work = NO THEN RETURN "error".
END.

ASSIGN ORGPOL-RECID = RECID(POLCOM)
       LC_Action = P_Action.
RUN SetTables.
IF RETURN-VALUE <> "" THEN DO:
   MESSAGE "Could Not Run this Program due to the" SKIP
           "following Error [" RETURN-VALUE "]".
   RETURN "ERROR".
END.

{incl\TM-MainX.i}
{incl\TM-IPLbX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AllwaysIncludeSpcl MAIN-WIN 
PROCEDURE AllwaysIncludeSpcl :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RefList      AS CHAR NO-UNDO.
FOR EACH PRODSPCL WHERE PRODSPCL.Product = POLCOM.Product 
                    AND PRODSPCL.IncludeRef = "1" NO-LOCK
    BREAK BY PRODSPCL.RecType:
    IF FIRST-OF (PRODSPCL.RecType) THEN DO:
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                      AND POLSPCL.RecType     = PRODSPCL.RecType
                      AND POLSPCL.RecNo       = 1 
                      AND POLSPCL.UserDefined = no NO-LOCK NO-ERROR.
       LC_RefList = (IF AVAILABLE POLSPCL THEN POLSPCL.Details ELSE "").
    END.
    IF LOOKUP(PRODSPCL.GCondRef, LC_RefList) = 0 THEN
       LC_RefList = LC_RefList + "," + PRODSPCL.GCondRef.
    IF LAST-OF (PRODSPCL.RecType) THEN DO:
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                      AND POLSPCL.RecType     = PRODSPCL.RecType
                      AND POLSPCL.RecNo       = 1 
                      AND POLSPCL.UserDefined = no EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE POLSPCL THEN DO:
          CREATE POLSPCL.
          ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                 POLSPCL.RecType     = PRODSPCL.RecType
                 POLSPCL.RecNo       = 1
                 POLSPCL.UserDefined = no
                 POLSPCL.Details     = "".
       END.
       ASSIGN POLSPCL.Details = (IF SUBSTR(LC_RefList,1,1) = "," 
                                    THEN SUBSTR(LC_RefList,2)
                                    ELSE LC_RefList).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CanIssueAmnd MAIN-WIN 
PROCEDURE CanIssueAmnd :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE BUFFER a-polcom FOR polcom.
DEF VAR LR_RECID AS RECID NO-UNDO.


FREEZ-IT:
DO TRANSACTION 
  ON ERROR     UNDO FREEZ-IT,  RETURN "ERROR"
  ON ENDKEY    UNDO FREEZ-IT,  RETURN "ERROR"
  ON STOP      UNDO FREEZ-IT,  RETURN "ERROR"
  ON QUIT      UNDO FREEZ-IT,  RETURN "ERROR":
    IF PRODUCT.ALPRODUCT AND LL_AMENDMENT THEN DO:
       FIND A-POLCOM WHERE A-POLCOM.REC_TYPE  = "1"
                       AND A-POLCOM.PRODUCT   = POLCOM.PRODUCT
                       AND A-POLCOM.POLICY_NO = POLCOM.POLICY_NO
                       NO-LOCK NO-ERROR.
       IF NOT AVAILABLE A-POLCOM THEN DO:
           MESSAGE "Error! Original Policy record not found!".
           RETURN "Error".
       END.

       LD_NextAnniv = A-POLCOM.Expiry.
       REPEAT WHILE LD_NextAnniv >= A-POLCOM.NEXT_PREMIUM:
           RUN lib\SubMth.p (INPUT-OUTPUT LD_NextAnniv, 12).
       END.
       RUN lib\AddMth.p (INPUT-OUTPUT LD_NextAnniv, 12).

       IF POLCOM.ENDINCEPTION >= LD_NextAnniv /*A-POLCOM.NEXT_PREMIUM*/ THEN DO:
          MESSAGE " Amendment will be Freezed Until: " POLCOM.ENDINCEPTION SKIP(1)
                   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                   TITLE "Please Confirm Action" UPDATE LL_WORK.
          IF NOT LL_WORK THEN RETURN "ERROR".
          ASSIGN LR_RECID = RECID(POLCOM).
          FIND A-POLCOM WHERE RECID(A-POLCOM) = LR_RECID EXCLUSIVE NO-WAIT NO-ERROR.
          IF NOT AVAILABLE A-POLCOM THEN DO:
             MESSAGE "Error! Amendment Proposal record not found or locked!".
             RETURN "ERROR".
          END.
          ASSIGN A-polcom.STATUS_code = "F".
          RETURN "FREEZED".
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeTarif MAIN-WIN 
PROCEDURE ChangeTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Tarif AS CHAR NO-UNDO.
DEF VAR iNewPolSerNo AS INT NO-UNDO.
DEF VAR iNewStrNo AS INT NO-UNDO.
DEF VAR cProdStr AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF P_Action <> "View" THEN DO:
        RUN lib\CheckTrn.p.
        IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    END.
   IF LL_RIAmendment THEN DO:
      RUN RIAmendMsg.
      RETURN "ERROR".
   END.
   LC_Tarif = "".
   RUN help\FleetTarifs.w (POLCOM.Product, no, INPUT-OUTPUT LC_Tarif).
   IF RETURN-VALUE <> "" OR
      LC_Tarif = "" THEN RETURN "".
   ASSIGN iNewPolSerNo = INTEGER(ENTRY(1, LC_Tarif))
          iNewStrNo = INTEGER(ENTRY(2, LC_Tarif))
          LL_Work = no.
   IF iNewPolSerNo < 0 THEN DO:
      MESSAGE "Selected Tarif:" SKIP
              ENTRY(3, LC_Tarif) SKIP(1)
              "Was Stopped and Cannot be Applied!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF AVAILABLE FLEETPOL THEN DO:
      IF iNewPolSerNo = FLEETPOL.Pol_SerNo AND
         iNewStrNo = FLEETPOL.FleetSeq THEN DO:
         MESSAGE "It is Already Linked to Tarif:" SKIP
                 ENTRY(3, LC_Tarif) SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
   END.
   MESSAGE "This will Apply the " SKIP(1)
           ENTRY(3, LC_Tarif) SKIP(1)
           "Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Tarif Application..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   
   APPLY-TARIF:
   DO TRANSACTION
      ON ERROR  UNDO APPLY-TARIF, RETURN "ERROR"
      ON ENDKEY UNDO APPLY-TARIF, RETURN "ERROR"
      ON STOP   UNDO APPLY-TARIF, RETURN "ERROR"
      ON QUIT   UNDO APPLY-TARIF, RETURN "ERROR":
      FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                      AND FLEETDET.Product  = POLCOM.Product
                      AND FLEETDET.Policy_No = POLCOM.Policy_No EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE FLEETDET THEN DO:
         IF LOCKED FLEETDET THEN DO:
            MESSAGE "Currently the Fleet Record is Locked" SKIP(1)
                    "by another user, Please try sometimes later" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            UNDO APPLY-TARIF, RETURN "ERROR".
         END. 
         CREATE FLEETDET.
         ASSIGN FLEETDET.Rec_Type = POLCOM.Rec_Type
                FLEETDET.Product  = POLCOM.Product
                FLEETDET.Policy_No = POLCOM.Policy_No
                FLEETDET.Pol_SerNo = iNewPolSerNo
                FLEETDET.FleetSeq = iNewStrNo
                FLEETDET.FleetCert = 0.
      END.
      IF iNewPolSerNo = 0 THEN DO:
         DELETE FLEETDET.
         ASSIGN cProdStr = POLCOM.Product
                iStrNo   = POLCOM.Str_No.
         FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                        AND PRODSTR.Str_No  = iStrNo NO-LOCK NO-ERROR.
         ASSIGN cProdStr = POLCOM.Product
                iStrNo = POLCOM.Str_No
                cFleetStr = ""
                cFleetMain = ""
                LL_FleetPolicy = no
                lFleetMbr = no
                LL_FleetPolicy:VISIBLE = no.
         RETURN "".
      END.
      ELSE DO:
         ASSIGN FLEETDET.Pol_SerNo = iNewPolSerNo
                FLEETDET.FleetSeq = iNewStrNo.
         FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                         AND FLEETDET.Product  = POLCOM.Product
                         AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
      END.
      RUN insur\GetFleetData.p (BUFFER POLCOM, OUTPUT lFleetMbr,
                                OUTPUT cFleetMain, OUTPUT cFleetStr, OUTPUT iFleetStrNo).
      IF RETURN-VALUE <> "" THEN 
         UNDO APPLY-TARIF, RETURN "NO-FLEET-MAIN".
      ASSIGN LL_FleetPolicy = lFleetMbr.
      IF LL_FleetPolicy THEN DO:
         ASSIGN lMainFleet = no
                LL_FleetPolicy:LABEL = "Fleet Tarif# " + TRIM(STRING(iFleetStrNo)) + " (" + cFleetMain + ")"
                cProdStr = POLCOM.Product + "-" + cFleetStr
                iStrNo = iFleetStrNo.
      END.
      IF NOT CAN-FIND(B-PRODSTR WHERE B-PRODSTR.Product = cProdStr
                                  AND B-PRODSTR.Str_No  = iStrNo NO-LOCK) THEN 
         RETURN "NO-PRODSTR-" + cProdStr + "-" + STRING(iStrNo,"9999").
      FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                     AND PRODSTR.Str_No  = iStrNo NO-LOCK NO-ERROR.
      FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = iNewPolSerNo
                      AND FLEETPOL.FleetSeq  = iNewStrNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN
         RETURN "NO-FLEETPOL-" + cProdStr + "-" + STRING(iStrNo,"9999").

      DISPLAY LL_FleetPolicy.
      RUN insur\ApplyFleet.p (BUFFER FLEETPOL, BUFFER POLCOM).
   END. /* END TRANSACTION */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckAddress MAIN-WIN 
PROCEDURE CheckAddress :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iAdrNo LIKE ADDRESS.Adr_Seq NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF POLCOM.Adr_Seq <> 0 OR LL_RIAmendment THEN RETURN "".
   ASSIGN iAdrNo = 0   iNbr = 0.
   FOR EACH ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN NO-LOCK:
       ASSIGN iAdrNo = ADDRESS.Adr_Seq
              iNbr = iNbr + 1.
   END.
   IF iNbr = 1 THEN DO:
      ASSIGN POLCOM.Adr_Seq = iAdrNo.
      RETURN "".
   END.
   MESSAGE "Legal Address is Still Undefined," SKIP(1)
           "with Policyholder having" TRIM(STRING(iNbr)) "Address(es) Defined!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckBRICessions MAIN-WIN 
PROCEDURE CheckBRICessions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cError    AS CHAR NO-UNDO.
DEF VAR LD_TotSAR AS DEC  NO-UNDO.
DEF VAR LD_TRIPrm AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cError = "" 
          LI_Work = 0.
   FOR EACH CESSION WHERE CESSION.Product   = B-POLCOM.Product
                      AND CESSION.Policy_No = B-POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = B-POLCOM.Pol_SerNo NO-LOCK:      
       LI_Work = LI_Work + 1.
       IF CESSION.CessStatus <> "9" OR
          CESSION.Sum_at_Risk <= 0 OR
          CESSION.Sum_at_Risk  = ? OR
          CESSION.Sum_Insured <= 0 OR
          CESSION.Sum_Insured  = ? OR
          CESSION.RI_Ret <= 0 OR
          CESSION.QsSAR   = ? OR
          CESSION.QsPct   = ? OR
          CESSION.NetPremium = 0 OR
          CESSION.NetPremium = ? OR
          CESSION.Path_Seq <= 0 OR
          CESSION.Risk_No = 0 OR
          CESSION.FacPct  = ? OR
          CESSION.Class_Code = "" OR
          CESSION.Class_Code = ? THEN DO:
          ASSIGN cError = "CESSION-ERROR".
          LEAVE.
       END.
       ASSIGN LD_TotSAR = CESSION.QsSAR    + CESSION.FacSAR   + 
                          CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] +
                          CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]
              LD_TRIPrm = LD_TRIPrm + CESSION.NetPremium.
       IF LD_TotSAR <> CESSION.Sum_at_Risk OR
          LD_TotSAR = ? THEN DO:
          ASSIGN cError = "DIF-SAR".
          LEAVE.
       END.
   END.
   IF LI_Work = 0 THEN
      cError = "NO-CESSION".
   IF cError <> "" THEN RETURN cError.
END.
RETURN cError.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckEndorsNo MAIN-WIN 
PROCEDURE CheckEndorsNo :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                       AND SUBFYL.Policy_No = POLCOM.Policy_No
                       AND SUBFYL.Endors_No = POLCOM.Endors_No
                       AND SUBFYL.Sub_Type  < "4" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SUBFYL THEN DO:
      MESSAGE "Endorsement#" POLCOM.Endors_No "for Policy#" POLCOM.Product "/" POLCOM.Policy_No SKIP
              "was Not Found in the Subscriptions File!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF SUBFYL.FC_Net <= 0 THEN DO:
      IF POLCOM.Endors_No > 0 OR
         (POLCOM.Endors_No = 0 AND SUBFYL.FC_Net < 0) THEN DO:
         MESSAGE "Endorsement#" POLCOM.Endors_No "of Policy#" POLCOM.Product "/" POLCOM.Policy_No SKIP
                 "has an Invalid (Negative or Nil) Net Premium!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   IF SUBFYL.Inception <  POLCOM.Inception OR
      SUBFYL.Inception >= POLCOM.Expiry    OR
      SUBFYL.Expiry    <= POLCOM.Inception OR
      SUBFYL.Expiry    >  POLCOM.Expiry THEN DO:
      MESSAGE "Endorsement#" POLCOM.Endors_No "of Policy#" POLCOM.Product "/" POLCOM.Policy_No SKIP
              "Period:" STRING(SUBFYL.Inception,"99/99/9999") "-" STRING(SUBFYL.Expiry,"99/99/9999") SKIP(1)
              "is in Discrepancy with Policy" SKIP
              "Period:" STRING(POLCOM.Inception,"99/99/9999") "-" STRING(POLCOM.Expiry,"99/99/9999") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF POLCOM.Endors_No = 0 THEN
      ASSIGN POLCOM.EndInception = ?.
   ELSE
      ASSIGN POLCOM.EndInception = SUBFYL.Inception.
   DISPLAY POLCOM.EndInception WITH FRAME MAIN-FRAME.
   DISABLE POLCOM.EndInception WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckName MAIN-WIN 
PROCEDURE CheckName :
DO WITH FRAME Main-Frame:

    DEF VAR LC_Name     AS CHAR NO-UNDO.
    DEF VAR LC_Title    AS CHAR NO-UNDO.
    
    RUN lib\GetShort.p("TITLE",Persons.Per_title,Persons.Cor_Lang,NO,OUTPUT LC_Title).
    IF RETURN-VALUE <> "" THEN LC_Title = "".
    ASSIGN LC_Name    = LC_Title + " " + {incl\FullName.i}.
    
    IF TRIM(LC_Name) <> TRIM(Polcom.PolicyName) THEN
        ASSIGN  LC_PolName = TRIM(Polcom.PolicyName) + CHR(32). /*To know that the user has changed it on edit mode */ 
    ELSE 
        ASSIGN LC_PolName  = TRIM(Polcom.PolicyName) .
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
DEF VAR LL_Error AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF NOT LL_Package THEN RETURN "".
   IF LL_Proposal AND
      POLCOM.Policy_Seq = 0 THEN DO:
      IF PRODUCT.Package THEN DO:
         LL_Error = no.
         FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy 
                             AND PACKAGES.MainFlag = "1" NO-LOCK:
             FIND B-POLCOM WHERE B-POLCOM.Rec_Type = PACKAGES.Rec_Type
                             AND B-POLCOM.Product = PACKAGES.Product
                             AND B-POLCOM.Policy_No = PACKAGES.Policy_No NO-LOCK NO-ERROR.
             IF NOT AVAILABLE B-POLCOM THEN DO:
                MESSAGE "Could Not Find Proposal Record for:" PACKAGES.Product "/" PACKAGES.Policy_No SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF B-POLCOM.Status_Code <> "9" THEN DO:
                MESSAGE "Proposal:" PACKAGES.Product "/" PACKAGES.Policy_No SKIP(1)
                        "IS NOT READY FOR ISSUANCE - Status:" B-POLCOM.Status_Code SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             RUN CheckBRICessions.
             IF RETURN-VALUE <> "" THEN DO:
                MESSAGE "Proposal:" PACKAGES.Product "/" PACKAGES.Policy_No SKIP(1)
                        "IS NOT READY FOR ISSUANCE - Incomplete R/I Cessions." SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
         END.
         RETURN "".
      END.
      FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = iPackageSerNo NO-LOCK NO-ERROR.
      IF B-POLCOM.Rec_Type = "0" OR
         B-POLCOM.Status_Code <> "I" THEN DO:
         MESSAGE "Attention!" GC_UserID SKIP(1)
                 "This Proposal is a Child of Package Policy, and" SKIP
                 "and in order to issue this Proposal, the MAIN" SKIP
                 "Proposal:" cMainPolicy "which MUST be ISSUED First!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckRefund MAIN-WIN 
PROCEDURE CheckRefund :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_WHStampsFC   AS DEC  NO-UNDO.
DEF VAR LD_WHStampsLC   AS DEC  NO-UNDO.
DEF VAR LD_WHTaxFC      AS DEC  NO-UNDO.
DEF VAR LD_WHTaxLC      AS DEC  NO-UNDO.
DEF VAR LI_RefundStp    AS INT  NO-UNDO.
DEF VAR LI_RefundTax    AS INT  NO-UNDO.
DEF VAR LL_RefundStp    AS LOG  NO-UNDO.
DEF VAR LL_RefundTax    AS LOG  NO-UNDO.
DEF VAR LD_OldCurRate   AS DEC  NO-UNDO.
DEF VAR LD_EndPrem      AS DEC  NO-UNDO.
DEF VAR LD_Issued       AS DATE NO-UNDO.
DEF VAR LC_RefProg      AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType = "P"
                  AND POLSPCL.RecNo = 1
                  AND POLSPCL.UserDefined = yes NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLSPCL THEN DO:
      MESSAGE "Could not find Issued Premium Details!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LD_EndPrem = DECIMAL(ENTRY(1, POLSPCL.Details, "|")) +
                       DECIMAL(ENTRY(2, POLSPCL.Details, "|"))
          LD_Issued  = DATE(ENTRY(2,POLCOM.EndPrem))
          LL_RefundStp = no
          LL_RefundTax = no
          LD_WHStampsFC = 0
          LD_WHStampsLC = 0
          LD_WHTaxFC    = 0
          LD_WHTaxLC    = 0
          LD_WHAmtFC    = 0
          LD_WHAmtLC    = 0.
          LC_Refund     = "".
   IF LD_EndPrem > 0 THEN RETURN "".
   IF GC_CoDir = "Nisr" THEN RETURN "".
   ASSIGN LC_RefProg = GetProgram("lib\YRefund.p", GL_Develop).
   RUN VALUE(LC_RefProg) (LD_Issued, TODAY, LI_StpFrq, OUTPUT LL_RefundStp).
   RUN VALUE(LC_RefProg) (LD_Issued, TODAY, LI_TaxFrq, OUTPUT LL_RefundTax).
   IF LL_RefundTax AND LL_RefundStp THEN RETURN "".
   RUN lib\GetCYRat.p (LD_Issued, POLCOM.Cur_Code,  OUTPUT LD_OldCurRate).
   ASSIGN LD_EndPrem    = - LD_EndPrem
          LI_RefundStp  = (IF LL_RefundStp THEN 1 ELSE 0)
          LI_RefundTax  = (IF LL_RefundTax THEN 1 ELSE 0)
          LD_WHStampsFC = ROUND(LD_EndPrem * LD_StpRate / 100, LI_CurDec) * (1 - LI_RefundStp)
          LD_WHStampsLC = ROUND(LD_WHStampsFC * LD_OldCurRate,  LI_LCDec)
          LD_WHTaxFC    = ROUND(LD_EndPrem * LD_TaxRate / 100, LI_CurDec) * (1 - LI_RefundTax)
          LD_WHTaxLC    = ROUND(LD_WHTaxFC * LD_OldCurRate,  LI_LCDec)
          LD_WHAmtFC    = LD_WHStampsFC + LD_WHTaxFC
          LD_WHAmtLC    = LD_WHStampsLC + LD_WHTaxLC
          LC_RefProg = GetProgram("insur\RfStpTax.w", GL_Develop).
   RUN VALUE(LC_RefProg) (BUFFER POLCOM, LC_AgentName, 
                          LD_EndPrem, LD_WHStampsFC, LD_WHTaxFC, POLCOM.Com1_Rate,
                          OUTPUT LC_Refund).
   IF LC_Refund > "2" THEN DO:
      ASSIGN LD_WHAmtFC = 0
             LD_WHAmtLC = 0.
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
DEF VAR cError    AS CHAR NO-UNDO.
DEF VAR LD_TotSAR AS DEC  NO-UNDO.
DEF VAR LD_TRIPrm AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cError = "" 
          LI_Work = 0.
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:      
       LI_Work = LI_Work + 1.
       IF CESSION.CessStatus <> "9" OR
          CESSION.Sum_at_Risk <= 0 OR
          CESSION.Sum_at_Risk  = ? OR
          CESSION.Sum_Insured <= 0 OR
          CESSION.Sum_Insured  = ? OR
          CESSION.RI_Ret <= 0 OR
          CESSION.QsSAR   = ? OR
          CESSION.QsPct   = ? OR
          CESSION.NetPremium = 0 OR
          CESSION.NetPremium = ? OR
          CESSION.Path_Seq <= 0 OR
          CESSION.Risk_No = 0 OR
          CESSION.FacPct  = ? OR
          CESSION.Class_Code = "" OR
          CESSION.Class_Code = ? THEN DO:
          ASSIGN cError = "CESSION-ERROR".
          LEAVE.
       END.
       ASSIGN LD_TotSAR = CESSION.QsSAR    + CESSION.FacSAR   + 
                          CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] +
                          CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]
              LD_TRIPrm = LD_TRIPrm + CESSION.NetPremium.
       IF LD_TotSAR <> CESSION.Sum_at_Risk OR
          LD_TotSAR = ? THEN DO:
          ASSIGN cError = "DIF-SAR".
          LEAVE.
       END.
   END.
   IF LI_Work = 0 THEN
      cError = "NO-CESSION".
   IF cError <> "" THEN RETURN cError.
   /* IF LD_TRIPrm <> T-POLCOM.Net_Premium OR
      LD_TRIPrm = ? THEN
      ASSIGN cError = "DIF-PRM". */
END.
RETURN cError.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckUndYear MAIN-WIN 
PROCEDURE CheckUndYear :
/*------------------------------------------------------------------------------
  Purpose: Check if U/Year has Changed in case of a New Policy or a Renewal
------------------------------------------------------------------------------*/
DEF VAR LI_NewPath  AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF POLCOM.OldSystem THEN RETURN "".
   IF LL_OpenCover AND POLCOM.Policy_Seq > 0 THEN RETURN "".
   IF LL_Renewal AND PRODUCT.Long_Term THEN RETURN "".
   IF LL_Renewal OR
      NOT LL_Amendment THEN LL_Work = no.
   ELSE DO:
      RETURN "".
   END.
   IF POLCOM.Und_Yr = YEAR(TODAY) THEN RETURN "".

   MESSAGE "Risk was first written with U/year:" POLCOM.Und_Yr "and," SKIP
           "since it'll be issued Today, U/year becomes:" YEAR(TODAY) SKIP(1)
           "then of course, you need to RE-Write the Risk." SKIP(1)
           "          Would you like to do so?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   UPDATE-UYEAR:
   DO TRANSACTION
      ON ERROR  UNDO UPDATE-UYEAR, RETURN "ERROR"
      ON STOP   UNDO UPDATE-UYEAR, RETURN "ERROR"
      ON QUIT   UNDO UPDATE-UYEAR, RETURN "ERROR"
      ON ENDKEY UNDO UPDATE-UYEAR, RETURN "ERROR":
           
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         RUN LockedMsg.
         UNDO UPDATE-UYEAR, RETURN "ERROR".
      END.
      ASSIGN POLCOM.Und_Yr = YEAR(TODAY)
             POLCOM.Und_Yr:SCREEN-VALUE = STRING(YEAR(TODAY),"9999")
             POLCOM.Status_Code = "3"
             POLCOM.Status_Date = TODAY
             Btn_Issue:SENSITIVE = no.

      FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                         AND CESSION.Policy_No  = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo NO-LOCK:
          RUN insur\GetRISeq.p (CESSION.Class_Code, TODAY, POLCOM.Und_Yr, OUTPUT LI_NewPath).
          IF RETURN-VALUE <> "" THEN UNDO UPDATE-UYEAR, RETURN "ERROR".
          FIND B-CESSION WHERE RECID(B-CESSION) = RECID(CESSION) 
                         EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-CESSION THEN DO:
             MESSAGE "R/I Cessions are locked by another User." SKIP
                     "Operation was Aborted - Try sometimes later!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             UNDO UPDATE-UYEAR, RETURN "ERROR".
          END.
          ASSIGN B-CESSION.Path_Seq = LI_NewPath.
      END.
      RUN UpdatePremium.
      ASSIGN POLCOM.Status_Code = "3"
             POLCOM.Status_Date = TODAY
             Btn_Issue:SENSITIVE = no.
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
  END.

  RUN SetFrame.
  RETURN "ERROR".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckWarnings MAIN-WIN 
PROCEDURE CheckWarnings :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF VAR LL_Proceed AS LOG NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF LOOKUP("Warnings",SEL-SPCL:LIST-ITEMS) > 0 THEN DO:
      LL_Proceed = no.
      MESSAGE "ATTENTION" GC_UserID SKIP(1)
              "Proposal Contains Warnings, that you need to Check!" SKIP(1)
              "Would you like to Proceed despite these Warnings?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Warnings Exist..."
       UPDATE LL_Proceed.
      IF NOT LL_Proceed THEN RETURN "ERROR".
      RUN DBSysLog IN DQ-LIB1 ("U/w", "3UW-Rules", 51,
               GC_UserID + " Issued Proposal despite Warning(s)").
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDocDet MAIN-WIN 
PROCEDURE CleanDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH DOCDET WHERE DOCDET.DocType   = DOCPRINT.DocType
                     AND DOCDET.Pol_SerNo = DOCPRINT.Pol_SerNo
                     AND DOCDET.Sub_SerNo = DOCPRINT.Sub_SerNo:
       DELETE DOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CoverBasedSpcl MAIN-WIN 
PROCEDURE CoverBasedSpcl :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RefList    AS CHAR NO-UNDO.
FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
    FOR EACH PRODSPCL WHERE PRODSPCL.Product = POLCOM.Product
                        AND PRODSPCL.IncludeRef = "2"  /* Cover Based */
                        AND LOOKUP(POLATM.Cover, PRODSPCL.CoversList) > 0 NO-LOCK,
        EACH GENCOND  WHERE GENCOND.RecType  = PRODSPCL.RecType
                        AND GENCOND.GCondRef = PRODSPCL.GCondRef NO-LOCK
        BREAK BY PRODSPCL.RecType:
        IF FIRST-OF (PRODSPCL.RecType) THEN DO:
           FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                          AND POLSPCL.RecType     = PRODSPCL.RecType
                          AND POLSPCL.RecNo       = 1 
                          AND POLSPCL.UserDefined = no NO-LOCK NO-ERROR.
           LC_RefList = (IF AVAILABLE POLSPCL THEN POLSPCL.Details ELSE "").
        END.
        IF LOOKUP(PRODSPCL.GCondRef, LC_RefList) = 0 THEN DO:
           LC_RefList = LC_RefList + "," + PRODSPCL.GCondRef.
        END.
        IF LAST-OF (PRODSPCL.RecType) THEN DO:
           FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                          AND POLSPCL.RecType     = PRODSPCL.RecType
                          AND POLSPCL.RecNo       = 1 
                          AND POLSPCL.UserDefined = no EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE POLSPCL THEN DO:
              CREATE POLSPCL.
              ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                     POLSPCL.RecType     = PRODSPCL.RecType
                     POLSPCL.RecNo       = 1
                     POLSPCL.UserDefined = no
                     POLSPCL.Details     = "".
           END.
           ASSIGN POLSPCL.Details = (IF SUBSTR(LC_RefList,1,1) = "," 
                                        THEN SUBSTR(LC_RefList,2) 
                                        ELSE LC_RefList).
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDet MAIN-WIN 
PROCEDURE CreateDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-DOCDET:
       CREATE DOCDET.
       BUFFER-COPY T-DOCDET
                TO   DOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocPrint MAIN-WIN 
PROCEDURE CreateDocPrint :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
CREATE-DOCPRINT:
DO TRANSACTION 
   ON ERROR UNDO CREATE-DOCPRINT, RETURN "ERROR"
   ON STOP  UNDO CREATE-DOCPRINT, RETURN "ERROR"
   ON QUIT  UNDO CREATE-DOCPRINT, RETURN "ERROR":
   CREATE DOCPRINT.
   ASSIGN DOCPRINT.DocType   = LC_DocType
          DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
          DOCPRINT.Sub_SerNo = LI_SubSerNo
          DOCPRINT.Product   = POLCOM.Product
          DOCPRINT.CreatedOn = TODAY
          DOCPRINT.DocLang   = POLCOM.Lang
          DOCPRINT.IsPrinted = no
          DOCPRINT.PrintedBy = GI_UserNo
          DOCPRINT.PrintedOn = TODAY
          DOCPRINT.ReprintBy = 0
          DOCPRINT.ReprintOn = ?
          DOCPRINT.Reprints  = 0
          DOCPRINT.WordDoc   = LC_WordDoc
          DOCPRINT.WordHdr   = LC_WordHdr
          LL_Exists = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteDocPrint MAIN-WIN 
PROCEDURE DeleteDocPrint :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DELETE-DOCPRINT:
DO TRANSACTION 
   ON ERROR UNDO DELETE-DOCPRINT, RETURN "ERROR"
   ON STOP  UNDO DELETE-DOCPRINT, RETURN "ERROR"
   ON QUIT  UNDO DELETE-DOCPRINT, RETURN "ERROR":
   FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                   AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                   AND DOCPRINT.Sub_SerNo = LI_SubSerNo 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE DOCPRINT THEN DO:
      RUN CleanDocDet.
      DELETE DOCPRINT.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRIRecords MAIN-WIN 
PROCEDURE DumpRIRecords :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Ref AS CHAR NO-UNDO.
OUTPUT TO VALUE(LC_Work) PAGED PAGE-SIZE 60 APPEND.
DISPLAY "" SKIP "REINSURANCE CESSIONS:" SKIP(1)
   WITH FRAME RIC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH CESSION WHERE CESSION.Product     = POLCOM.Product
                     AND CESSION.Policy_No = POLCOM.Policy_No
                  /* AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo */
                     AND CESSION.Rec_Sign  <= "3" NO-LOCK:
    DISPLAY CESSION.Product + "/" + trim(String(CESSION.Policy_No,">>>>>>>9"))
                                 COLUMN-LABEL "Policy No" FORMAT "X(13)"
            CESSION.Pol_SerNo  COLUMN-LABEL "Policy s/n"
            CESSION.CSerNo     COLUMN-LABEL "Cession#"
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
            FACESS.FxdStp          COLUMN-LABEL "Fixed"
            FACESS.OrgCededPrem    COLUMN-LABEL "Org.Ceded Net"
            FACESS.DocNo           COLUMN-LABEL "A/c Doc No."
            FACESS.C_Inception     COLUMN-LABEL "Inception"
            FACESS.C_Expiry        COLUMN-LABEL "Expiry"
       WITH FRAME FAC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.

PAGE.
DISPLAY POLCOM 
   WITH FRAME POL-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

FOR EACH SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                  AND SUBFYL.Policy_No = POLCOM.Policy_No
                  AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
    PAGE.
    DISPLAY "SUBSCRIPTION RECORD:" SKIP(1)
       WITH FRAME SUB-01 DOWN NO-BOX STREAM-IO WIDTH 240.
    DISPLAY SUBFYL 
       WITH FRAME SUB-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
    LC_Ref = (IF SUBFYL.FC_Net >= 0 THEN "POL#" ELSE "REF#").
    FIND UNPAID WHERE UNPAID.ReferCode = LC_Ref
                  AND UNPAID.SerialNo  = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE UNPAID THEN DO:
       DISPLAY "UNPAID RECORD:" SKIP(1)
          WITH FRAME UNP-00 DOWN NO-BOX STREAM-IO WIDTH 240.
    END.
    ELSE DO:
       PAGE.
       DISPLAY "UNPAID RECORD:" SKIP(1)
          WITH FRAME UNP-01 DOWN NO-BOX STREAM-IO WIDTH 240.
       DISPLAY UNPAID
          WITH FRAME UNP-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
    END.
END.
FIND PACKAGES WHERE PACKAGES.Rec_Type = POLCOM.Rec_Type
                AND PACKAGES.Product = POLCOM.Product
                AND PACKAGES.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
IF AVAILABLE PACKAGES THEN DO:
    PAGE.
    DISPLAY "PACKAGE OF:" PACKAGES.MainPolicyNo FORMAT "X(20)" SKIP(1)
       WITH FRAME PKG-01 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
    LC_Ref = PACKAGES.MainPolicyNo.
    FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = LC_Ref NO-LOCK,
        EACH MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type = PACKAGES.Rec_Type
                           AND MAIN-BUFFER.Product = PACKAGES.Product
                           AND MAIN-BUFFER.Policy_No = PACKAGES.Policy_No NO-LOCK:
    
    DISPLAY PACKAGES.MainPolicyNo COLUMN-LABEL "Main Policy"
                PACKAGES.Rec_Type + "-" +
                PACKAGES.Product + "/" +
                TRIM(STRING(PACKAGES.Policy_No)) COLUMN-LABEL "Policy No" FORMAT "X(40)"
                (IF PACKAGES.MainFlag = "0" THEN "Main" ELSE "Child")
                        COLUMN-LABEL "Type" FORMAT "X(5)"
                MAIN-BUFFER.Status_Code COLUMN-LABEL "Status" FORMAT "X(1)"
           WITH FRAME PKG-02 DOWN STREAM-IO WIDTH 240.
    END.
END.
OUTPUT CLOSE.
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
  DISPLAY LL_CoInsurance LC_AB_Ref CB_Product LL_Amendment LL_Renewal LC_CurCode 
          LC_InsuredName LC_AgentName LL_HasClaims LC_PremiumHdr SEL-SPCL 
          LC_GCondRef LI_UwLvl LC_Status1 LI_PIN LC_PINName iStrNo cEndHdr 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Src_of_Bus POLCOM.AB_Share POLCOM.Inception POLCOM.Expiry 
          POLCOM.Lang POLCOM.Cur_Code POLCOM.InsPIN POLCOM.PolicyName 
          POLCOM.Agt_Code POLCOM.Nbr_Risks POLCOM.Nbr_Copies POLCOM.PropSigned 
          POLCOM.Computation POLCOM.StpExempt POLCOM.Rec_Type POLCOM.Endors_No 
          POLCOM.Und_Yr POLCOM.EndInception POLCOM.OldSystem 
          POLCOM.FirstInception POLCOM.Issued POLCOM.Next_Premium 
          POLCOM.PolicySigned POLCOM.Pay_Frq POLCOM.Net_Premium POLCOM.Charges 
          POLCOM.Policy_Cost POLCOM.Fixed_Stamps POLCOM.Stamps POLCOM.Tax 
          POLCOM.Fac_Share POLCOM.Total_Premium POLCOM.Status_Date 
          POLCOM.Net_Period POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Pol_SerNo 
          POLCOM.Proposal 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE LL_CoInsurance POLCOM.Inception POLCOM.Expiry POLCOM.Lang 
         POLCOM.PolicyName POLCOM.Agt_Code POLCOM.Nbr_Copies CB_Product 
         POLCOM.Rec_Type POLCOM.OldSystem B_Edit B_Reports B_HELP B_Done 
         LL_HasClaims Btn_SpecialClause SEL-SPCL POLCOM.Pay_Frq Btn_Agent 
         Btn_SMA Btn_Covers Btn_Payment Btn_RICessions Btn_UWReq Btn_Premium 
         Btn_Facultative Btn_Reject Btn_Issue 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Facultative MAIN-WIN 
PROCEDURE Facultative :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_Renewal AND
      POLCOM.Proposal > 0 AND
      POLCOM.Proposal = POLCOM.Endors_No THEN DO:
      LL_Work = no.
      MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
              "This is Renewal#" TRIM(STRING(POLCOM.Proposal)) " that is part of the" SKIP
              "Next Month Renewals Batch, and since Policies with Facultative" SKIP
              "Placement must be Issued Individually, then this Proposal will" SKIP
              "be EXCLUDED form the Batch, and Renewal#" TRIM(STRING(POLCOM.Proposal)) "will become VOID." SKIP(1)
              "          Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Facultative needed for Renewal Proposal"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR". 
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Proposal is currently Locked by another user!" SKIP(1)
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      ASSIGN POLCOM.Proposal = 0
             POLCOM.Endors_No = 0.
      DISPLAY POLCOM.Proposal POLCOM.Endors_No WITH FRAME MAIN-FRAME.
      RUN DBSysLog IN DQ-LIB1 ("U/w", "RenewalsFacult", 41, 
                "Policy " + TRIM(STRING(POLCOM.Product)) + "/" + TRIM(STRING(POLCOM.Policy_No)) +
                  "-" + STRING(POLCOM.Policy_Seq,"9999") + " Renewal Proposal no. " + TRIM(STRING(POLCOM.Proposal)) + 
                " will become VOID due to Facultative Requirements.").
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   END.
   ASSIGN LC_OldAction = LC_Action       /* Save Action */
          LC_Program = "insur\PolFaclt.w".
   IF POLCOM.OldSystem AND LC_OldAction <> "View" THEN
      LC_Action = "Edit".
   RUN RunProgram ("S").
   ASSIGN LC_Action = LC_OldAction.   
END.
RETURN "".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN insur\PSpcList.p (POLCOM.Pol_SerNo, OUTPUT LC_WORK).
   ASSIGN SEL-SPCL:LIST-ITEMS         = LC_Work
          LC_Action                   = P_Action
          POLCOM.Src_of_Bus:SENSITIVE = (PERSONS.Gender = "I")
          LL_CoInsurance = no
          LC_AB_Ref = POLCOM.AB_Ref.
   IF POLCOM.Src_of_Bus = "1" AND
      NUM-ENTRIES(POLCOM.AB_Ref,"|") > 1 THEN DO:
      ASSIGN LL_CoInsurance = (ENTRY(2,POLCOM.AB_Ref,"|") = "CoIns")
             LC_AB_Ref = ENTRY(1,POLCOM.AB_Ref,"|").
   END.
   DISABLE {&LIST-2} Polcom.PolicyName
      WITH FRAME MAIN-FRAME.
   RUN SetFrame.
   ASSIGN B_Edit:SENSITIVE = (P_Action <> "View") AND
                             (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
          LL_Work = B_Save:MOVE-AFTER(POLCOM.Pay_Frq:Handle)
          LL_Work = B_Cancel:MOVE-AFTER(B_Save:Handle).
   IF LL_FleetPolicy THEN DO:
      DISPLAY LL_FleetPolicy.
      ENABLE  LL_FleetPolicy.
   END.
   IF P_Action <> "View" AND
      PRODUCT.FleetPolicy THEN DO:
      IF (LL_FleetPolicy AND 
          LL_FleetPolicy:LABEL BEGINS "Fleet Tarif") OR
         NOT LL_FleetPolicy THEN DO:
         DISPLAY Bn_Tarif.
         Bn_Tarif:SENSITIVE = (ENTRY(1,Bn_Tarif:PRIVATE-DATA) = "1").
      END.
   END.
   APPLY "ENTRY" TO SEL-SPCL.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IssueProposal MAIN-WIN 
PROCEDURE IssueProposal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Entity   AS CHAR NO-UNDO.
DEF VAR LD_RIPrmDif AS DEC  NO-UNDO.
DEF VAR cRIAmendProgram AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF PRODUCT.ALPRODUCT AND LL_AMENDMENT THEN DO:
       RUN CanIssueAmnd.
       IF RETURN-VALUE <> "" THEN DO:
          IF RETURN-VALUE = "FREEZED" THEN DO:
             MESSAGE "Endorsement was Freezed Until Anniversary." 
                     SKIP(1) VIEW-AS ALERT-BOX INFORMATION.
             APPLY "CHOOSE" TO B_Done.
             RETURN "".
          END.
          ELSE DO:
             MESSAGE "Error! Could not ISSUE this Endorsement"
                     SKIP(1) VIEW-AS ALERT-BOX INFORMATION.
             RETURN "ERROR".
          END.
       END.
   END.
   RUN RenewalStatus.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   IF LL_Offer THEN DO:
      APPLY "CHOOSE" TO B_Reports.
      RETURN "".
   END.
   ASSIGN LL_Work   = no
          LC_Entity = (IF LL_Amendment OR LL_OCAmendment
                        THEN "Endorsement" 
                        ELSE (IF LL_Certificate THEN "Certificate" ELSE "Policy")).
          LC_Entity = (IF LL_OldSystem THEN "Old Policy" ELSE LC_Entity).
   RUN CheckUndYear.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   MESSAGE "Sure you want to Issue the" LC_Entity "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm Action"
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "ERROR".
   IF LI_UWLevel < 1 AND
      POLCOM.Status_Code <> "9" THEN DO:
      LC_Work = (IF POLCOM.Status_Code = "4" THEN "2nd" ELSE "3rd").
      MESSAGE "Please Send Case to" LC_Work "U/writer" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "".
   END.
   ASSIGN LC_Program = (IF LL_Amendment OR LL_OCAmendment
                           THEN "insur\IssueAmd.p" 
                           ELSE (IF LL_Certificate THEN "insur\IssueCrt.p" 
                                                   ELSE "insur\IssuePol.p"))
          LC_Program = (IF LL_OldSystem THEN "insur\IssuePol.p" ELSE LC_Program)
          LC_Program = GetProgram(LC_Program, GL_Develop).

   IF LL_Amendment OR LL_OCAmendment THEN DO:
      RUN CheckRefund.
      IF RETURN-VALUE <> "" OR 
         LC_Refund = "4" THEN RETURN "ERROR".
   END.
   RUN CheckPackage.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   ISSUE-IT:
   DO TRANSACTION 
      ON ERROR     UNDO ISSUE-IT,  RETURN "ERROR"
      ON STOP      UNDO ISSUE-IT,  RETURN "ERROR"
      ON QUIT      UNDO ISSUE-IT,  RETURN "ERROR":
      IF LC_Action <> "VIEW" THEN DO:
         FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID 
                       EXCLUSIVE-LOCK NO-ERROR.
         IF NOT AVAILABLE POLCOM THEN DO:
            RUN LockedMsg.
            UNDO ISSUE-IT, RETURN "ERROR".
         END.
      END.
      RUN CheckAddress.
      IF RETURN-VALUE <> "" THEN UNDO ISSUE-IT, RETURN "ERROR".
      IF LI_UWLevel = 3 THEN DO:
         RUN CheckWarnings.
         IF RETURN-VALUE <> "" THEN UNDO ISSUE-IT, RETURN "ERROR".
      END.
      ASSIGN FRAME MAIN-FRAME:SENSITIVE = no.
      {incl\wait.i}
      RUN lib\Message.p (MAIN-WIN, "Issuing Policy - Please wait...",
                        {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
      IF LL_Amendment OR
         LL_OCAmendment THEN DO:
         LD_AmendPrem = ROUND(DECIMAL(ENTRY(1,POLCOM.EndPrem)), LI_CurDec).
         RUN insur\RIAmend.p (BUFFER POLCOM, BUFFER PRODUCT, LD_AmendPrem, 
                              yes, OUTPUT LD_RIPrmDif).
         IF RETURN-VALUE = "ERROR" THEN DO:
            ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
                   FRAME MAIN-FRAME:SENSITIVE = yes.
            RUN lib\Message.p (MAIN-WIN, "",
                  {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
            UNDO ISSUE-IT, RETURN "ERROR".
         END.
      END.

      IF LL_Amendment OR
         LL_OCAmendment THEN DO:
         RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PRODUCT, 
                                BUFFER PRODSTR, BUFFER SYSENV,
                                LD_WHAmtFC, LD_WHAmtLC, LC_Refund).
      END.
      ELSE DO: 
         RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PRODUCT, 
                                BUFFER PRODSTR, BUFFER SYSENV).
      END.
      ASSIGN LC_Work = RETURN-VALUE
             CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
             FRAME MAIN-FRAME:SENSITIVE = yes.
      RUN lib\Message.p (MAIN-WIN, "",
                        {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
      IF LC_Work = "" THEN DO:
         IF LL_RollBack OR
            PRODUCT.TestProduct THEN DO:
            ASSIGN LL_WORK = no.
            IF PRODUCT.TestProduct THEN DO:
               MESSAGE "Product is in Test Mode, therefore" SKIP(1)
                       "    Policy will NOT be ISSUED" SKIP(1)
                       "Transaction will NOT be Committed." SKIP(1)
                  VIEW-AS ALERT-BOX WARNING
                 TITLE "Product Testing".
            END.
            ELSE DO:
               MESSAGE "ROLL-BACK OPTION" SKIP(1)
                       "Commit Transaction?" SKIP(1)
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Please Confirm..."
                UPDATE LL_WORK.
            END.
            IF NOT LL_WORK THEN DO:
               LC_Work = GC_Dir + "GLDocErr.txt".
               FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                                    AND GLDOCHDR.Station_No  = INTEGER(GC_Station)
                                     NO-LOCK NO-ERROR.
               IF NOT AVAILABLE GLDOCHDR THEN DO:
                  OS-DELETE VALUE(LC_Work).
                  MESSAGE "Could not Find Document!"
                     VIEW-AS ALERT-BOX ERROR.
               END.
               ELSE DO:
                  IF LC_Refund <> "3" AND 
                     LC_Refund <> "" THEN
                     FIND PREV GLDOCHDR NO-LOCK NO-ERROR.                  
                  RUN acc\gl\R-AcDoc.p (RECID(GLDOCHDR), OUTPUT LC_WORK).
               END.
               RUN DumpRIRecords.
               RUN util\ViewFilD.w (LC_WORK).
               IF LC_Refund <> "3" AND
                  LC_Refund <> "" THEN DO:
                  FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                                       AND GLDOCHDR.Station_No  = INTEGER(GC_Station)
                                        NO-LOCK NO-ERROR.
                  RUN acc\gl\R-AcDoc.p (RECID(GLDOCHDR), OUTPUT LC_WORK).
                  RUN util\ViewFilD.w (LC_WORK).
                  IF LC_Refund = "1" THEN DO:
                     LC_Work = GC_Dir + "StpTax.prn".
                     RUN util\ViewFilD.w (LC_WORK).
                  END.
               END.
               UNDO ISSUE-IT, RETURN "ERROR".
            END.
         END.
      END.
      ELSE DO:
         MESSAGE "Error: [" LC_Work "] Occured During the Issuing Process." SKIP(1)
                 "           Policy was NOT ISSUED." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         UNDO ISSUE-IT, RETURN "ERROR".
      END.
   END.  /* End Transaction */
   IF NOT LL_Amendment AND LL_Package THEN DO:
      ASSIGN nPackageProposals = nPackageProposals - 1
             cMainPolicy = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)).
      IF nPackageProposals = 0 THEN DO:
         MESSAGE "The Complete Package is ISSUED." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         APPLY "CHOOSE" TO B_Done.
      END.
      ELSE DO:
         MESSAGE LC_Entity "was ISSUED." SKIP(1)
                 "Still to Issue Proposals:" STRING(iPackNbrPol - nPackageProposals,">9") SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         ASSIGN iPackComboIndex = (IF iPackComboIndex = iPackNbrPol 
                                      THEN 1
                                      ELSE (iPackComboIndex + 1))
                CB_Product:SCREEN-VALUE = ENTRY(iPackComboIndex, CB_Product:LIST-ITEMS).
         /* MESSAGE "Switching now to:" iPackComboIndex SKIP
                 CB_Product:SCREEN-VALUE. */
         APPLY "VALUE-CHANGED" TO CB_Product.
      END.
   END.
   ELSE DO:
      IF PRODUCT.ALPRODUCT THEN DO:
          RUN UnfreezProp.
      END.
      MESSAGE LC_Entity "was ISSUED." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      APPLY "CHOOSE" TO B_Done.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockedMsg MAIN-WIN 
PROCEDURE LockedMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  MESSAGE "Record Locked by Another User" SKIP
          "Please, try Sometimes Later" SKIP(1)
     VIEW-AS ALERT-BOX INFORMATION.  
  FIND CURRENT POLCOM NO-LOCK NO-ERROR.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LogPolicy MAIN-WIN 
PROCEDURE LogPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Msg  AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                  AND POLSPCL.RecType   = "7" /* Other Notes */
                  AND POLSPCL.RecNo     = 1
                  AND POLSPCL.UserDefined = yes
                EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLSPCL THEN DO:
      CREATE POLSPCL.
      ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
             POLSPCL.RecType     = "7"
             POLSPCL.RecNo       = 1
             POLSPCL.UserDefined = yes
             POLSPCL.Details     = "".
   END.
   ASSIGN POLSPCL.Details = PC_Msg + chr(13) + chr(10) + 
                            POLSPCL.Details.
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                  AND POLSPCL.RecType   = "7"
                  AND POLSPCL.RecNo     = 1
                  AND POLSPCL.UserDefined = yes
                NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLPolicyName MAIN-WIN 
PROCEDURE OLPolicyName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_BothNames  AS CHAR        NO-UNDO.
DEF VAR LC_Token      AS CHAR        NO-UNDO.
DEF VAR i             AS INT         NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = POLCOM.PolicyName:SCREEN-VALUE.
   IF POLCOM.PIN = LI_OfferPIN THEN DO:
      ASSIGN POLCOM.PolicyName.
      RETURN "".
   END.
   {insur\AdjStr.i LC_Work}
   IF TRIM(LC_Work) = "" OR
      LENGTH(TRIM(LC_Work)) < 3 THEN DO:
      RUN lib\GetShort.p ("TITLE", PERSONS.Per_Title, POLCOM.Lang, no, 
                         OUTPUT LC_Work).
      IF RETURN-VALUE = "ERROR" THEN LC_Work = "".
      POLCOM.PolicyName:SCREEN-VALUE = (IF TRIM(LC_Work) <> "" 
                                      THEN (TRIM(LC_Work) + " ")
                                      ELSE "") + LC_PINName.
      ASSIGN POLCOM.PolicyName.
      RETURN "".
   END.
   ASSIGN LI_Work = NUM-ENTRIES(LC_Work, " ")
          LL_Work = no
          LC_Work = LC_PINName.
   {insur\AdjStr.i LC_Work}
   ASSIGN LC_BothNames = LC_Work.
   IF LI_PIN <> POLCOM.InsPIN AND
      POLCOM.InsPIN > 0 THEN DO:
      LC_Work = LC_InsuredName.
      {insur\AdjStr.i LC_Work}
      ASSIGN LC_BothNames = LC_BothNames + " " + LC_Work.
   END.

   DO i = 1 TO LI_WORK:
      LC_Token = ENTRY(i, LC_Work, " ").
      IF LC_Token = "" OR LENGTH(LC_Token) < 3 THEN NEXT.
      IF LOOKUP(LC_Token, LC_BothNames, " ") > 0 THEN DO:
         LL_Work = yes.
         LEAVE.
      END.
   END.
   IF NOT LL_Work THEN DO:
      MESSAGE "I Could not Match your Entry with either the" SKIP 
              "Policy Holder or the Insured Names. Are you" SKIP
              "Sure you want to keep the entered Name?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
   END.
   ASSIGN POLCOM.PolicyName.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PolicyLog MAIN-WIN 
PROCEDURE PolicyLog :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Logged  AS LOG  NO-UNDO.
DEF VAR LC_LogMsg  AS CHAR NO-UNDO.
DEF VAR LC_Message AS CHAR NO-UNDO.
DEF VAR LC_Policy  AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Logged  = no
          LC_Message = "".
   IF LL_Offer THEN RETURN "".
   IF POLCOM.PolicyName <> LC_OrgName THEN DO:
      ASSIGN LL_Logged = yes.
             LC_LogMsg = "P/Holder Name - Old: [" + 
                         LC_OrgName + "] New: [" + POLCOM.PolicyName + "]".
      RUN LogPolicy("  - " + LC_LogMsg).
      LC_Message = LC_LogMsg.
   END.
   IF LL_Amendment OR LL_Renewal THEN DO:
      LC_Policy = "Serious Changes on " +
                  (IF LL_Amendment THEN "Amendment" ELSE "Renewal") +
                  " of Policy: " + POLCOM.Product + "/" + 
                  TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + "-" +
                  STRING(POLCOM.Policy_Seq,"9999").
      IF POLCOM.InsPIN <> LI_OrgIns THEN DO:
         ASSIGN LL_Logged = yes.
                LC_LogMsg = "Insured PIN - Old: [" + 
                            TRIM(STRING(LI_OrgIns,">>>>>>>>9")) + "] New: [" + 
                            TRIM(STRING(POLCOM.InsPIN,">>>>>>>>9")) + "]".
         RUN LogPolicy("  - " + LC_LogMsg).
         LC_Message = LC_Message + CRLF + LC_LogMsg.
      END.
      IF POLCOM.Agt_Code <> LC_OrgAgent THEN DO:
         ASSIGN LL_Logged = yes.
                LC_LogMsg = "Agent - Old: [" + 
                            LC_OrgAgent + "] New: [" + POLCOM.Agt_Code + "]".
         RUN LogPolicy("  - " + LC_LogMsg).
         LC_Message = LC_Message + CRLF + LC_LogMsg.
      END.
      IF POLCOM.IntrodAgt <> LC_OrgIntro THEN DO:
         ASSIGN LL_Logged = yes.
                LC_LogMsg = "Introducer - Old: [" + 
                            LC_OrgIntro + "] New: [" + POLCOM.IntrodAgt + "]".
         RUN LogPolicy("  - " + LC_LogMsg).
         LC_Message = LC_Message + CRLF + LC_LogMsg.
      END.
   END.
   ELSE DO:
      LC_Policy = "Serious Changes on Proposal: " + POLCOM.Product + "/" + 
                  TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + "-" +
                  STRING(POLCOM.Policy_Seq,"9999").
   END.
   IF LL_Logged THEN DO:
      RUN LogPolicy(STRING(TODAY,"99/99/9999") + " " +
                    STRING(TIME, "HH:MM:SS")   + " " + 
                    GC_UserID + " (L" + STRING(LI_UWLevel,"9") + ")").
      ASSIGN LC_Message = LC_Policy + CRLF + LC_Message.
      RUN DBSysLog IN DQ-LIB1 ("U/W","NameChange",20,LC_Message).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintGroup MAIN-WIN 
PROCEDURE PrintGroup :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND GROUPS WHERE GROUPS.Grp_SerNo = POLCOM.Proposal NO-LOCK NO-ERROR.
   IF AVAILABLE GROUPS THEN DO:
      ASSIGN LC_Program = GetProgram("insur\group\GrpMList.w", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER GROUPS).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintLogic MAIN-WIN 
PROCEDURE PrintLogic :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF VAR LL_RICessionOK  AS LOG  NO-UNDO.
DEF VAR LL_AmendPremOK  AS LOG  NO-UNDO.
DEF VAR LC_Entity       AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work   = no
          LC_Entity = (IF LL_Amendment OR LL_OCAmendment
                        THEN "Endorsement" 
                        ELSE (IF LL_Certificate THEN "Certificate" ELSE "Policy"))
          LL_RICessionOK = yes
          LI_Work = 0
          LL_AmendPremOK = yes.
   IF LL_Amendment AND POLCOM.EndPrem = "" THEN
      LL_AmendPremOK = no.
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product 
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1.
       IF CESSION.CessStatus <> "9" THEN
          LL_RICessionOK = no.
   END.
   IF LI_Work = 0 THEN
      LL_RICessionOK = no.

   IF LL_Proposal THEN
      ASSIGN LL_Work = LL_RICessionOK AND
                       LL_AmendPremOK AND
                       (POLCOM.Status_Code = "9" AND
                        LI_UWLevel > 0 AND
                       CAN-FIND(POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                                          AND POLSPCL.RecType   = "P" NO-LOCK) AND
                        (GC_UserDept = PRODUCT.Issue_Unit OR
                         CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit))).
   ELSE
      ASSIGN LL_Work = LI_UWLevel >  0 AND
                       (GC_UserDept = PRODUCT.Issue_Unit OR
                        CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit)).
   IF NOT LL_Work THEN DO:
      MESSAGE "Either" LC_Entity "is NOT Ready for Issuance, or" SKIP
              "You are Not Allowed to Print!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN RETURN "ERROR".
   END.
   IF product.alproduct THEN RUN PrintPolicyALP.
                        ELSE RUN PrintPolicy.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPolicy MAIN-WIN 
PROCEDURE PrintPolicy PRIVATE :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "Sure you want to" B_Reports:TOOLTIP "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   ASSIGN LC_Program = GetProgram("insur\SMAPrint.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER PRODUCT, LC_GCondRef,
                          LC_DocType, LI_SubSerNo, 85).
   IF RETURN-VALUE = "" THEN DO:
      ASSIGN LL_Exists = yes
             LC_Lang = (IF POLCOM.Lang = "0" THEN "E" 
                           ELSE (IF POLCOM.Lang = "1" THEN "F" ELSE "A")).
      IF POLCOM.Src_of_Bus = "0" THEN DO:   /* Direct Business */
         /* Watch for Fleet Printing!!!! Nabil */
         ASSIGN LC_WordHdr = POLCOM.Product + STRING(POLCOM.Str_No,"9999")
                LC_WordDoc = POLCOM.Product + STRING(POLCOM.Str_No,"9999") + LC_Lang.
      END.
      ELSE DO:                              /* Accepted Business */
         ASSIGN LC_WordHdr = "ACCBUS"
                LC_WordDoc = "ACCBUS".
      END.
      FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                      AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                      AND DOCPRINT.Sub_SerNo = LI_SubSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE DOCPRINT THEN DO:
         RUN CreateDocPrint.
         IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      END.
      RUN CleanDocDet.
      RUN CreateDocDet.

      /* Construct Library and Report Names */
      IF LC_WordHdr = "ACCBUS" THEN DO:
         ASSIGN LC_Program = GetProgram("insur\reports\AccBus" + POLCOM.Lang + ".prl", GL_Develop)
                LC_Report  = "AccPol".
      END.
      ELSE DO:
         IF PRODUCT.SAR_Code = "" OR
            NUM-ENTRIES(PRODUCT.SAR_Code,"|") <> 2 THEN DO:
            
            ASSIGN LC_Program = GetProgram("insur\reports\Reports" + POLCOM.Lang + ".prl", GL_Develop)
                   LC_Report  = "GenPolicy".
         END.
         ELSE DO:
            ASSIGN LC_Work    = "insur\reports\" + ENTRY(1,PRODUCT.SAR_Code,"|") + POLCOM.Lang + ".prl"
                   LC_Program = GetProgram(LC_Work, GL_Develop)
                   LC_Report  = ENTRY(2,PRODUCT.SAR_Code,"|").
            IF GC_CoDir = "SNA" AND POLCOM.Product = "MDI" THEN LC_report = LC_Report + "-MDI".
         END.    
      END.
      ASSIGN LC_Filter  = "DOCPRINT.DocType = " + '"' + LC_DocType + '"' +
                          " AND DOCPRINT.Pol_SerNo = " + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>9")) +
                          " AND DOCPRINT.Sub_SerNo = " + TRIM(STRING(LI_SubSerNo,">>>>>>>9")).
      IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
         MESSAGE "Library:" LC_Program SKIP
                 "Report:"  LC_Report  SKIP
                 "Filter:"  LC_Filter. 
      END.
      
      /* Call Report Engine Here */
      IF GL_NetWork THEN DO: 
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "Policy/Endorsement Printing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */
         ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      END.
      IF LC_DocType = "00" THEN DO:  /* DELETE OFFER */
         RUN DeleteDocPrint.
      END.
      ELSE DO:
         /* There is no way to tell whether Physical Printing has occured!
                  this is why we cannot execute the following code segment.
         IF LL_Exists AND 
            GL_Network THEN DO:
            FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                            AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                            AND DOCPRINT.Sub_SerNo = LI_SubSerNo 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF AVAILABLE DOCPRINT THEN DO:
               IF DOCPRINT.IsPrinted THEN
                  ASSIGN DOCPRINT.ReprintBy = GI_UserNo
                         DOCPRINT.ReprintOn = TODAY
                         DOCPRINT.Reprints  = DOCPRINT.Reprints + 1.
               ELSE
                  ASSIGN DOCPRINT.IsPrinted = yes
                         DOCPRINT.PrintedBy = GI_UserNo
                         DOCPRINT.PrintedOn = TODAY.
            END.
            FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                            AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                            AND DOCPRINT.Sub_SerNo = LI_SubSerNo NO-LOCK NO-ERROR.
         END.
         */
      END.

      /* log policy printing - for ALProduct, it is done once is pre-polprint.p */
      RUN VALUE(GetProgram("insur\reports\PrintLog.p", GL_Develop)) (POLCOM.POL_SERNO).
      IF RETURN-VALUE <> "" THEN DO:
          MESSAGE "Error in Print Logging!" 
              VIEW-AS ALERT-BOX ERROR.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE printpolicyalp MAIN-WIN 
PROCEDURE printpolicyalp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Report      AS CHAR NO-UNDO.
DEF VAR LC_Library     AS CHAR NO-UNDO.
DEF VAR LC_Filter      AS CHAR NO-UNDO.
DEF VAR LC_WordHdr     AS CHAR NO-UNDO.
DEF VAR LC_WordDoc     AS CHAR NO-UNDO.
DEF VAR LC_Lang        AS CHAR NO-UNDO.
DEF VAR LL_Exists      AS LOG  NO-UNDO.
DEF VAR LC_Sar_Code    AS CHAR NO-UNDO.
DEF VAR cOption        AS CHAR NO-UNDO.
DEF VAR LL_Work        AS LOG  NO-UNDO.
DEF VAR cHeaderProgram AS CHAR NO-UNDO.
DEF VAR cLabel         AS CHAR NO-UNDO.
DEF VAR li_entry       AS INT  NO-UNDO.
DEF VAR li_subserno    AS INT  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LL_Work       = NO
          LC_DocType    = "01"
          cLabel        = "Print Contract".
   IF polcom.rec_type = "0" THEN ASSIGN LC_DocType = "00"
                                        cLabel     = "Print Offer".
   MESSAGE "Sure you want to " cLabel "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".

   ASSIGN LC_Program = "insur\reports\pre-polprint.p"
          li_subserno = (IF AVAILABLE subfyl THEN subfyl.sub_serno ELSE 0).
   ASSIGN LC_Program = GetProgram(LC_Program, GL_Develop).

   RUN VALUE(LC_program) (polcom.pol_serno,li_subserno, OUTPUT LC_filter, OUTPUT LC_library, OUTPUT LC_Report).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE RETURN-VALUE.
      RETURN "".
   END.

   RUN util\R-Print.w (LC_Library,    /* Library Name */
                       LC_Report,     /* Report Name */
                       "Policy/Endorsement Printing...",
                       "O",           /* Override Filter */
                       LC_Filter,     /* Filter */
                       "",            /* Parameters */
                       0).            /* #Copies */
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not print Contract!".
      RETURN "".
   END.
   FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                   AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                   AND DOCPRINT.Sub_SerNo = LI_SubSerNo 
                   AND DOCPRINT.IsPrinted = yes
                   NO-LOCK NO-ERROR.
   IF AVAILABLE DOCPRINT THEN DO:
      RUN ConfirmPrinting (cLabel, LC_DocType).
   END.

   IF polcom.rec_type = "0" THEN RUN printtechalp.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE printtechalp MAIN-WIN 
PROCEDURE printtechalp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Report      AS CHAR NO-UNDO.
DEF VAR LC_Library     AS CHAR NO-UNDO.
DEF VAR LC_Filter      AS CHAR NO-UNDO.
DEF VAR LL_Work        AS LOG  NO-UNDO.
DEF VAR li_subserno    AS INT  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LL_Work       = NO.
   MESSAGE "Do you want to print technical sheet?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".

   ASSIGN LC_Program = "insur\reports\pre-techprint.p"
          li_subserno = (IF AVAILABLE subfyl THEN subfyl.sub_serno ELSE 0).
   ASSIGN LC_Program = GetProgram(LC_Program, GL_Develop).

   RUN VALUE(LC_program) (polcom.pol_serno,li_subserno, OUTPUT LC_filter, OUTPUT LC_library, OUTPUT LC_Report).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE RETURN-VALUE.
      RETURN "".
   END.

   RUN util\R-Print.w (LC_Library,    /* Library Name */
                       LC_Report,     /* Report Name */
                       "Technical Sheet Printing...",
                       "O",           /* Override Filter */
                       LC_Filter,     /* Filter */
                       "",            /* Parameters */
                       0).            /* #Copies */
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not print Technical Sheet!".
      RETURN "".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RejectProposal MAIN-WIN 
PROCEDURE RejectProposal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Entity  AS CHAR   NO-UNDO.
DEF VAR LC_Reason  AS CHAR   NO-UNDO.
DEF VAR LL_RejectMember AS LOG NO-UNDO.
DEF VAR LI_NbrMembers AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LL_RIAmendment THEN DO:
      RUN RIAmendMsg.
      RETURN "ERROR".
   END.
   IF POLCOM.OldSystem THEN RETURN "ERROR".
   ASSIGN LL_Work   = no   LL_RejectMember = no  LI_NbrMembers = 0
          LC_Reason = ""
          LC_Entity = (IF LL_Amendment THEN "Amendment" ELSE "Proposal").
   MESSAGE "Sure you want to Reject " + LC_Entity + "?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm Action"
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "ERROR".
   IF POLCOM.Policy_Seq = 0 THEN DO:
      IF LL_CompulsoryPackage THEN DO:
         MESSAGE "This is a COMPULSORY PACKAGE Product!" SKIP(1)
                 "You may NOT REJECT any Member Policy." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR". 
      END.
      ELSE DO:
         IF LL_PartiallyIssued THEN DO:
            MESSAGE "At least one Member Policy of this PACKAGE Product" SKIP
                    "has been ISSUED." SKIP(1)
                    "Sure you want to REJECT this Proposal?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Rejecting Proposal from a Package Product..."
             UPDATE LL_RejectMember.
            IF NOT LL_RejectMember THEN RETURN "ERROR".
         END.
         ELSE DO:
            IF POLCOM.Product = cPackageMain THEN DO:
               MESSAGE "This Proposal is the MAIN Member of a PACKAGE Product" SKIP
                       
"Rejecting it will Invalidate the PACKAGE and will" SKIP
                       "Render the Remaining Proposals as Indiviual" SKIP
                       "Proposals which you need to handle as such." SKIP(1)
                       "Sure you want to REJECT this Proposal?" SKIP(1)
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Rejecting Proposal from a Package Product..."
                UPDATE LL_RejectMember.
            END.
            ELSE DO:
               MESSAGE "This Proposal is a Member of a PACKAGE Product" SKIP
                       "Sure you want to REJECT this Proposal?" SKIP(1)
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Rejecting Proposal from a Package Product..."
                UPDATE LL_RejectMember.
            END.
            IF NOT LL_RejectMember THEN RETURN "ERROR".
         END.
      END.
   END.

   RUN util\InpEdit.w ("Rejection Reason(s)",
                       "Please, Enter a brief description of the Reason(s) you are Rejecting this Case.",
                       INPUT-OUTPUT LC_Reason,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".  /* CANCEL was Pressed */
   IF LC_Reason = "" THEN DO:       /* Rejection Reason is Blank */
      MESSAGE "You must State Rejection Cause(s)!" SKIP(1)
              "Case was not Rejected." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   
   DO TRANSACTION 
      ON ERROR     UNDO,  LEAVE
      ON STOP      UNDO,  LEAVE
      ON QUIT      UNDO,  LEAVE:
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID EXCLUSIVE-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         RUN LockedMsg.
         RETURN "ERROR".
      END.
      FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                         AND CESSION.Policy_No = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo:
          ASSIGN CESSION.CessStatus = "8"        /* Rejected */ 
                 CESSION.Rec_Type   = "9".       /* Rejected */ 
      END.

      FOR EACH FACESS  WHERE FACESS.Pol_SerNo  = POLCOM.Pol_SerNo:
          IF FACESS.FCStatus > "0" AND          /* Contacted, Waiting or */
             FACESS.FCStatus < "4"              /* Confirmed */
             THEN FACESS.RejectAction = "2".       /* Inform Reinsurer */
             ELSE FACESS.RejectAction = "1".       /* Do Nothing */
          ASSIGN FACESS.FCStatus = "4".         /* Set as Rejected */
      END.
      ASSIGN POLCOM.Status_Code = "R"
             POLCOM.Status_Date = TODAY
             POLCOM.User_No     = GI_UserNo.

      CREATE POLSPCL.
      ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
             POLSPCL.RecType     = "6"        /* U/W Note */
             POLSPCL.RecNo       = 1          /* Rejection Reason(s) */
             POLSPCL.Details     = LC_Reason
             POLSPCL.UserDefined = yes.

      {insur\ResetPol.i}              /* Reset Policy Record */

      IF LL_RejectMember THEN DO:
         FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy:
             
IF POLCOM.Product = cPackageMain THEN DO:
                DELETE PACKAGES.
             END.
             ELSE DO:
                IF PACKAGES.Rec_Type = POLCOM.Rec_Type AND
                   PACKAGES.Product  = POLCOM.Product AND
                   PACKAGES.Policy_No = POLCOM.Policy_No THEN DO:
                   DELETE PACKAGES.
                END.
                ELSE DO:
                   LI_NbrMembers = LI_NbrMembers + 1.
                END.
             END.
         END.
         IF LI_NbrMembers = 1 THEN DO:
            FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy:
                DELETE PACKAGES.
            END.
         END.
      END.
   END.
   FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RenewalStatus MAIN-WIN 
PROCEDURE RenewalStatus :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_Renewal AND
      POLCOM.Proposal > 0 THEN DO:
      IF POLCOM.Proposal = POLCOM.Policy_No OR
         POLCOM.Issued = ? THEN DO:
         MESSAGE "This Policy Renewal Cannot be ISSUED from Here!" SKIP
                 "USE the TENTATIVE Renewals Process Instead." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      /*
      IF POLCOM.Proposal = POLCOM.Endors_No AND
         POLCOM.Issued > TODAY THEN DO:
         MESSAGE "This Policy Renewal Cannot be ISSUED" SKIP
                 "Before:" STRING(POLCOM.Issued,"99/99/9999") SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      */
      IF POLCOM.Proposal = POLCOM.Endors_No THEN DO:
         MESSAGE "This Policy Renewal Cannot be ISSUED" SKIP
                 "From this Process!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RestoreData MAIN-WIN 
PROCEDURE RestoreData :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
   DO WITH FRAME MAIN-FRAME:
      /* Reset {LIST-2} */
      ASSIGN POLCOM.Lang           = SLC_Lang
             POLCOM.Inception      = SLD_Inception
             POLCOM.Expiry         = SLD_Expiry
             POLCOM.Cur_Code       = SLC_Cur_Code
             POLCOM.Lang           = SLC_Lang
             POLCOM.InsPIN         = SLI_InsPIN
             POLCOM.Nbr_Copies     = SLI_Nbr_Copies
             POLCOM.Nbr_Risks      = SLI_Nbr_Risks
             POLCOM.PropSigned     = SLL_PropSigned
             POLCOM.FirstInception = SLD_FirstInception
             POLCOM.Next_Premium   = SLD_Next_Premium
             POLCOM.Und_Yr         = SLI_Und_Yr
             POLCOM.Src_of_Bus     = SLC_Src_of_Bus
             POLCOM.AB_Share       = SLD_AB_Share
             POLCOM.AB_Ref         = SLC_AB_Ref + 
                                     (IF LL_CoInsurance THEN "|CoIns" ELSE "")
             POLCOM.Pay_Frq        = SLC_Pay_Frq
             POLCOM.Agt_Code       = SLC_Agt_Code 
             POLCOM.Agt_Area       = SLC_Agt_Area
             POLCOM.Agt_Type       = SLC_Agt_Type
             POLCOM.Level          = SLI_Level
             POLCOM.Com1_Rate      = SLD_Com1_Rate
             POLCOM.Com2_Rate      = SLD_Com2_Rate
             POLCOM.Com2_Period    = SLI_Com2_Period
             POLCOM.Com3_Rate      = SLD_Com3_Rate
             POLCOM.Com3_Period    = SLI_Com3_Period
             POLCOM.Acc_PIN        = SLI_Acc_PIN
             POLCOM.PremFormat     = SLC_PremFormat
             POLCOM.PolicyName     = SLC_PolicyName
             POLCOM.Change_Date    = SLD_ChangeDate.
      IF LL_Offer THEN DO:
         ASSIGN LI_PIN:FGCOLOR = 14
                LI_PIN:BGCOLOR = 7
                POLCOM.PIN     = LI_OfferPIN
                LI_PIN         = LI_OfferPIN.
         RUN lib\GetPName.p (LI_PIN,        no, OUTPUT LC_PINName).
         RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_InsuredName).
         DISABLE LI_PIN.
         DISPLAY LI_PIN LC_InsuredName LC_PINName WITH FRAME MAIN-FRAME.
      END.

      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
      DISABLE {&LIST-2} POLCOM.Change_Date Polcom.PolicyName.
      IF LL_OldSystem THEN
         DISABLE POLCOM.Issued       POLCOM.EndInception POLCOM.Und_Yr 
                 POLCOM.Next_Premium POlCOM.Endors_No    POLCOM.FirstInception.
      DISPLAY {&LIST-2} Polcom.PolicyName.
      ENABLE  {&LIST-3}
              B_Done B_HELP.
      ASSIGN B_Edit:SENSITIVE = (P_Action <> "View") AND
                                (ENTRY(1,B_Edit:PRIVATE-DATA) = "1").
      RUN SetFrame.
   END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RIAmendMsg MAIN-WIN 
PROCEDURE RIAmendMsg :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "ATTENTION" GC_UserID SKIP(1)
           "When this Amendment was Created, It was Decided" SKIP
           "that it will Just Issue the Reinsurance Cession" SKIP
           "without Changing the Risk. Therefore, you cannot" SKIP
           "Change anything besides this Specific Action." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Reinsurance Technical Amendment...".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RunProgram MAIN-WIN 
PROCEDURE RunProgram :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cRunOption AS CHAR   NO-UNDO.
ASSIGN LC_Program = GetProgram(LC_Program, GL_Develop).
DO WITH FRAME MAIN-FRAME:
   DO TRANSACTION 
      ON ERROR     UNDO,  LEAVE
      ON STOP      UNDO,  LEAVE
      ON QUIT      UNDO,  LEAVE:
      IF LC_Action <> "VIEW" THEN DO:
         FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE POLCOM THEN DO:
            RUN LockedMsg.
            RETURN "ERROR".
         END.
      END.
                          
      ASSIGN li_MainPolserno = polcom.pol_serno .
      
      RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PERSONS,
                             BUFFER PRODUCT, BUFFER PRODSTR,
                             LC_Action, MAIN-WIN).

      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.

      /*This case was added due to the Tech. Amend and rejection of cession, the proposal is
        deleted and the buffer will be pointing to the policy record to which some moditication will be done since
        the action is EDIT initialy which is wrong VG */ 

      IF li_MainPolserno <> polcom.pol_serno THEN DO:
         ASSIGN LC_action = "view"
                LC_OldAction = "VIEW"
                P_Action     = "VIEW".
         APPLY "CLOSE" TO THIS-PROCEDURE.
         RETURN "".
      END.
      IF LC_Action <> "VIEW" THEN DO:
         CASE cRunOption: 
              WHEN "S" THEN RUN SetStatus.
              WHEN "P" THEN RUN UpdatePremium.
         END CASE.
         FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
      END.
      RUN SetFrame.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveData MAIN-WIN 
PROCEDURE SaveData :
/*------------------------------------------------------------------------------
  Purpose:     
 ------------------------------------------------------------------------------*/
DEF VAR LI_PolPeriod AS INT NO-UNDO.
   DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_PolName  = TRIM(Polcom.PolicyName) .
      LL_PremiumPressed  = no.
      IF LL_OldSystem AND NOT LL_IssueEdited THEN DO:
         MESSAGE "You Must Edit the Policy Issue Date!" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
         APPLY "ENTRY" TO POLCOM.Issued.
         RETURN "ERROR".
      END.
      ASSIGN  {&LIST-2}  
              Polcom.PolicyName = LC_PolName
              POLCOM.User_No    = GI_UserNo
              POLCOM.UWLevel    = LI_UWLevel
              POLCOM.AB_Ref     = LC_AB_Ref.
      IF POLCOM.Src_of_Bus = "1" THEN DO:
         ASSIGN POLCOM.AB_Ref  = LC_AB_Ref + (IF LL_CoInsurance THEN "|CoIns" ELSE "").
             /*"|CoIns".  Viviane September 23 2004*/
      END.
      IF NOT PRODUCT.Long_Term AND 
         NOT PRODUCT.WholePeriod THEN DO:
         LI_PolPeriod = (POLCOM.Expiry - POLCOM.Inception) / 365.
         IF LI_PolPeriod > {&MAX-POLICY-PERIOD} THEN DO:
            MESSAGE "Invalid Expiry Date!" SKIP(1)
                    "Policy Period:" TRIM(STRING(LI_PolPeriod)) "years > Max.Period of " +
                    TRIM(STRING({&MAX-POLICY-PERIOD})) "years" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO POLCOM.Expiry.
            RETURN "ERROR".
         END.
      END.
      DISABLE {&LIST-2} POLCOM.Change_Date Polcom.PolicyName.
      IF LL_Offer THEN DO:
         ASSIGN LI_PIN:FGCOLOR = 14
                LI_PIN:BGCOLOR = 7.
         DISABLE LI_PIN.
         LL_Offer = (LI_OfferPIN = LI_PIN).
      END.
      IF LL_OldSystem THEN
         DISABLE POLCOM.Issued       POLCOM.EndInception POLCOM.Und_Yr POLCOM.InsPIN
                 POLCOM.Next_Premium POlCOM.Endors_No    POLCOM.FirstInception.
      ENABLE  {&LIST-3}
              CB_Product WHEN LL_Package
              B_Done B_Edit B_HELP.

      IF SLD_Inception <> POLCOM.Inception OR
         SLD_Expiry    <> POLCOM.Expiry THEN DO:
         RUN UpdatePremium.
         IF LOOKUP("TRV",Product.TemplateCode) > 0 THEN DO:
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
                ASSIGN POLSPCL.Details = "- Edit Subject Assured " + CHR(13) + CHR(10)  + POLSPCL.Details .
             
             FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                            AND POLSPCL.RecType   = "9"   /* Error */
                            AND POLSPCL.RecNo     = 0 NO-LOCK NO-ERROR.

         END.
         IF PRODUCT.ALPRODUCT THEN DO: 
             /* make the user compute whenever he enters the SMA */
             ASSIGN POLCOM.Anl_Premium   = 0
                    POLCOM.Net_Premium   = 0
                    POLCOM.NetFirst      = 0
                    POLCOM.Net_Frq       = 0
                    POLCOM.Net_Period    = 0
                    POLCOM.Total_Premium = 0
                    POLCOM.Status_Code   = "0". 
             FOR EACH POLATM WHERE POLATM.POL_SERNO = POLCOM.POL_SERNO:
                 ASSIGN POLATM.AnnCvrPrem  = 0
                        POLATM.AnnRIPrem   = 0
                        POLATM.Ann_Premium = 0.
             END.

         END.
      END.
      RUN SetStatus.
      
      IF lFleetMbr THEN DO:
         RUN insur\ApplyFleet.p (BUFFER FLEETPOL, BUFFER POLCOM).
      END.
      IF LL_FleetPolicy AND
         PRODUCT.Ins_Person AND
         NOT lFleetMbr THEN
         POLCOM.InsPIN = LI_OfferPIN.
      RUN SetFrame.
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
      IF NOT LL_Offer AND 
         SLC_PolicyName <> POLCOM.PolicyName THEN DO:
         ASSIGN LC_Work = "*** Policy Name Changed from: " +
                          REPLACE(SLC_PolicyName, "," , " ") + " to: " +
                          REPLACE(POLCOM.PolicyName, "," , " ") + " ***".
         RUN SysLog IN DQ-LIB1 (LC_Work).
      END.
   END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SeeOtherData MAIN-WIN 
PROCEDURE SeeOtherData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cUser AS CHAR NO-UNDO.
DEF VAR cAgency AS CHAR NO-UNDO.
DEF VAR cDate AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF POLCOM.OtherData <> "" THEN DO:
      FIND AGENCY WHERE AGENCY.AgencyNo = INTEGER(ENTRY(3, POLCOM.OtherData)) NO-LOCK NO-ERROR.
      cAgency = (IF AVAILABLE AGENCY
                    THEN (AGENCY.AgencyName + " - ")
                    ELSE "") +
                (IF ENTRY(3, POLCOM.OtherData) = "" THEN "Unknown Agency" ELSE ("Agency# " + ENTRY(3, POLCOM.OtherData))) .
      FIND USERS WHERE USERS.User_No = INTEGER(ENTRY(4, POLCOM.OtherData)) NO-LOCK NO-ERROR.
      cUser = (IF ENTRY(4, POLCOM.OtherData) = "" 
                  THEN "Unknown User"
                  ELSE ("User# " + ENTRY(4, POLCOM.OtherData))) +
              (IF AVAILABLE USERS
                  THEN (" - " + USERS.User_Name)
                  ELSE "").
              " at Agency# " + (IF ENTRY(3, POLCOM.OtherData) = "" THEN "Unknown" ELSE ENTRY(3, POLCOM.OtherData)).
      
IF ENTRY(1, POLCOM.OtherData) = "" THEN
         cDate = "Unknown Date and Time".
      ELSE
         cDate = ENTRY(1, POLCOM.OtherData) + " at: " + ENTRY(2, POLCOM.OtherData).
      MESSAGE "Proposal was Created:" SKIP(1)
              " - on:" cDate SKIP
              " - by:" cUser SKIP
              " - at:" cAgency SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "Proposal Information...".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAgentCom MAIN-WIN 
PROCEDURE SetAgentCom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/


DO WITH FRAME MAIN-FRAME:
     FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
     IF AVAILABLE AGENTS THEN DO:
        IF POLCOM.Policy_Seq = 0 OR NOT PRODUCT.Long_Term THEN 
           ASSIGN POLCOM.Agt_Area = AGENTS.Agt_Area 
                  POLCOM.Agt_Type = AGENTS.Agt_Type.
        IF POLCOM.Who_Pays = "A" THEN POLCOM.Acc_PIN = AGENTS.PIN.
        RUN SetCommission.
        IF POLCOM.Agt_Type = "M" THEN DO:
           FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = POLCOM.Agt_Code
                               AND AGTPYR.Pyr_ID   = LC_Pyramid 
                               AND AGTPYR.Is_Active NO-LOCK NO-ERROR.
           IF NOT AVAILABLE AGTPYR THEN DO:
              MESSAGE "Agent Pyramid Record was Not Found!".
              RETURN "ERROR".
           END.
           IF POLCOM.Policy_Seq = 0 OR NOT PRODUCT.Long_Term THEN 
              ASSIGN POLCOM.Level       = AGTPYR.Level
                     POLCOM.Com1_Rate   = LD_Com1Rate
                     POLCOM.Com2_Rate   = LD_Com2Rate
                     POLCOM.Com2_Period = LI_Com2Period
                     POLCOM.Com3_Rate   = LD_Com3Rate
                     POLCOM.Com3_Period = LI_Com3Period
                     POLCOM.Com_Type    = LC_ComType.
        END.
        ELSE DO:
           ASSIGN POLCOM.Level = "1".
           FIND PYRCATEG WHERE PYRCATEG.Pyr_ID = LC_Pyramid
                           AND PYRCATEG.Agt_Type = POLCOM.Agt_Type NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PYRCATEG THEN DO:
              MESSAGE "Agent type: " + POLCOM.Agt_Type SKIP(1)
                      " For Pyramid" + LC_Pyramid + " was Not Found!".
              RETURN "ERROR".              
           END.
           IF NOT POLCOM.Spc_Com THEN DO:
              IF LL_SpcCom THEN
                 ASSIGN POLCOM.Com1_Rate   = ROUND(LD_Com1Rate,2)
                        POLCOM.Com2_Rate   = ROUND(LD_Com2Rate,2)
                        POLCOM.Com2_Period = LI_Com2Period
                        POLCOM.Com3_Rate   = ROUND(LD_Com3Rate,2)
                        POLCOM.Com3_Period = LI_Com3Period
                        POLCOM.Com_Type    = LC_ComType.
              ELSE
                  ASSIGN POLCOM.Com1_Rate   = ROUND(LD_Com1Rate * PYRCATEG.Com_Pct / 100,2)
                         POLCOM.Com2_Rate   = ROUND(LD_Com2Rate * PYRCATEG.Com_Pct / 100,2)
                         POLCOM.Com2_Period = LI_Com2Period
                         POLCOM.Com3_Rate   = ROUND(LD_Com3Rate * PYRCATEG.Com_Pct / 100,2)
                         POLCOM.Com3_Period = LI_Com3Period
                         POLCOM.Com_Type    = LC_ComType.
           END.
           /*
           IF PRODUCT.Ins_Person AND 
              PRODUCT.Long_Term THEN
              ASSIGN POLCOM.Com2_Rate = ROUND(LD_Com2Rate * PYRCATEG.Com_Pct / 100,2)
                     POLCOM.Com3_Rate = ROUND(LD_Com3Rate * PYRCATEG.Com_Pct / 100,2).
           ELSE
              ASSIGN POLCOM.Com2_Rate   = 0
                     POLCOM.Com2_Period = 0
                     POLCOM.Com3_Rate   = 0
                     POLCOM.Com3_Period = 0.
           */
        END.
     END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCommission MAIN-WIN 
PROCEDURE SetCommission :
DO WITH FRAME MAIN-FRAME:
    ASSIGN LL_SpcCom = FALSE. 
    IF POLCOM.Spc_Com THEN DO:
       ASSIGN LC_ComType = POLCOM.Com_Type.
       RETURN "".
    END.
    ASSIGN LI_Com2Period  = PRODSTR.Com2_Period
           LI_Com3Period  = PRODSTR.Com3_Period.
    IF POLCOM.Agt_Code = "" THEN DO:
       ASSIGN LC_ComType = PRODSTR.Com_Type.
       IF LC_ComType = "" THEN DO:
          ASSIGN LD_Com1Rate    = PRODSTR.Com1_Rate 
                 LD_Com2Rate    = PRODSTR.Com2_Rate 
                 LD_Com3Rate    = PRODSTR.Com3_Rate.
       END.
       ELSE DO:
          ASSIGN LD_Com1Rate    = PRODSTR.FCom1_Rate 
                 LD_Com2Rate    = PRODSTR.FCom2_Rate 
                 LD_Com3Rate    = PRODSTR.fCom3_Rate.
       END.
    END.
    ELSE DO:
        RUN insur\GetComType.p (BUFFER POLCOM, BUFFER PRODUCT, BUFFER PRODSTR,
                                OUTPUT LL_SpcCom,
                                OUTPUT LC_ComType, 
                                OUTPUT LD_Com1Rate,
                                OUTPUT LD_Com2Rate,
                                OUTPUT LD_Com3Rate).
        IF RETURN-VALUE <> "" THEN DO:
           MESSAGE "Getting Commission Data RETURNED ERROR [" RETURN-VALUE "]" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
           RETURN "ERROR".
        END.
    END.
    IF P_Action <> "View" THEN
       ASSIGN POLCOM.Com_Type = LC_ComType.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCovers MAIN-WIN 
PROCEDURE SetCovers :
/*------------------------------------------------------------------------------
  Notes: Allow Coverages Manual Maintenance ONLY if Product has:
           - NO TEMPLATE
           - NO TECHNICAL PROGRAM AND
           - HAS NO SUBJECT MATTER ASSURED DESIGN OR
           - ACEPTED BUSINESS OR
           - AS A SPECIAL CASE IS AN OLD-SYSTEM RECORD
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_RIAmendment THEN DO:
      RUN RIAmendMsg.
      RETURN "ERROR".
   END.
   ASSIGN LC_OldAction = LC_Action       /* Save Action */
          LC_Program = "insur\PolCovr.w".
   IF POLCOM.Src_of_Bus = "0" THEN DO:
      IF (PRODUCT.TemplateCode <> "" OR
          PRODUCT.Tech_Program <> "" OR
          PRODUCT.ALProduct = yes OR
          LL_ProductSMA) AND 
         (PRODUCT.Prod_Scod <> "X")  THEN
         ASSIGN LC_Action = "View".
   END.
   IF POLCOM.OldSystem AND 
      PRODUCT.TemplateCode = "" AND
      NOT LL_ProductSMA AND
      LC_OldAction <> "View" THEN
      ASSIGN LC_Action = "Edit".
   RUN RunProgram ("P").
   IF RETURN-VALUE = "" THEN DO:
      IF LC_Action <> "View" THEN DO:
         ASSIGN LL_PremiumPressed = no.
         RUN CoverBasedSpcl.
      END.
   END.
   ASSIGN LC_Action = LC_OldAction.      /* Restore Action */
   RUN SetFrame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEdit MAIN-WIN 
PROCEDURE SetEdit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_PackageChild AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LL_RIAmendment THEN DO:
      RUN RIAmendMsg.
      RETURN "ERROR".
   END.
      /* Save {LIST-2} */
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         RUN LockedMsg.
         RETURN "ERROR".
      END.
      ASSIGN LL_PremiumPressed  = no  
             LL_PackageChild = LL_Package AND cPackageMain <> POLCOM.Product
             SLC_Lang = POLCOM.Lang
             SLD_Inception = POLCOM.Inception
             SLD_Expiry = POLCOM.Expiry
             SLC_Cur_Code = POLCOM.Cur_Code
             SLC_Lang = POLCOM.Lang
             SLI_InsPIN = POLCOM.InsPIN
             SLI_Nbr_Copies = POLCOM.Nbr_Copies
             SLI_Nbr_Risks = POLCOM.Nbr_Risks
             SLL_PropSigned = POLCOM.PropSigned
             SLD_FirstInception = POLCOM.FirstInception
             SLD_Next_Premium = POLCOM.Next_Premium
             SLI_Und_Yr = POLCOM.Und_Yr
             SLC_Src_of_Bus = POLCOM.Src_of_Bus
             SLL_CoInsurance = LL_CoInsurance
             SLD_AB_Share = SLD_AB_Share
             SLC_AB_Ref = LC_AB_Ref
             SLC_Pay_Frq = POLCOM.Pay_Frq
             SLC_Agt_Code = POLCOM.Agt_Code
             SLC_Agt_Area = POLCOM.Agt_Area
             SLC_Agt_Type = POLCOM.Agt_Type
             SLI_Level = POLCOM.Level
             SLD_Com1_Rate = POLCOM.Com1_Rate
             SLD_Com2_Rate = POLCOM.Com2_Rate
             SLI_Com2_Period = POLCOM.Com2_Period
             SLD_Com3_Rate = POLCOM.Com3_Rate
             SLI_Com3_Period = POLCOM.Com3_Period
             SLI_Acc_PIN = POLCOM.Acc_PIN
             SLC_PremFormat = POLCOM.PremFormat
             SLC_PolicyName = POLCOM.PolicyName
             SLD_ChangeDate = POLCOM.Change_Date.

      IF PRODUCT.ALPRODUCT THEN DO:
          DISABLE {&LIST-2} {&LIST-3} CB_Product B_Done B_Edit B_HELP B_Reports.
          ENABLE POLCOM.PROPSIGNED POLCOM.INCEPTION POLCOM.LANG POLCOM.PolicyName B_Cancel B_Save.
          RETURN "".
      END.

      DISABLE {&LIST-3} CB_Product
              B_Done B_Edit B_HELP B_Reports.
      ENABLE  {&LIST-2} Polcom.PolicyName
              B_Cancel B_Save.

      IF LL_Offer THEN DO:
         ASSIGN LI_PIN:FGCOLOR = 1
                LI_PIN:BGCOLOR = 15.
         ENABLE LI_PIN.
      END.
      IF {&MARINE-CASE} THEN
         ASSIGN POLCOM.Expiry:FGCOLOR       = 14
                POLCOM.Expiry:BGCOLOR       = 7
                POLCOM.Expiry:SENSITIVE     = no.
      
      IF /*LL_Certificate OR */
         (LL_Amendment AND PRODUCT.Ins_Person) OR
         LL_FleetPolicy THEN
         ASSIGN POLCOM.InsPIN:SENSITIVE = no.

      IF NOT (PRODUCT.Mutliple_Risks AND
              NOT PRODUCT.Ins_Person) OR
         PRODUCT.Group_Pol THEN
         ASSIGN POLCOM.Nbr_Risks:FGCOLOR   = 14
                POLCOM.Nbr_Risks:BGCOLOR   = 7
                POLCOM.Nbr_Risks:SENSITIVE = no.
      ELSE
         ASSIGN POLCOM.Nbr_Risks:FGCOLOR   = 1
                POLCOM.Nbr_Risks:BGCOLOR   = 15.
                
      IF PRODUCT.Group_Pol THEN
         ASSIGN POLCOM.InsPIN:FGCOLOR   = 14
                POLCOM.InsPIN:BGCOLOR   = 7
                POLCOM.InsPIN:SENSITIVE = no.
      ELSE
         ASSIGN POLCOM.InsPIN:FGCOLOR   = 1
                POLCOM.InsPIN:BGCOLOR   = 15.

      IF LC_HolderSex = "I" AND
         POLCOM.PIN <> GI_CoPIN THEN DO:
         ASSIGN POLCOM.Src_of_Bus:SENSITIVE = NOT LL_Certificate
                LC_AB_Ref:SENSITIVE         = (POLCOM.Src_of_Bus:SCREEN-VALUE = "1") AND NOT LL_Certificate
                POLCOM.AB_Share:SENSITIVE   = (POLCOM.Src_of_Bus:SCREEN-VALUE = "1") AND NOT LL_Certificate
                LL_CoInsurance:SENSITIVE    = (POLCOM.Src_of_Bus:SCREEN-VALUE = "1") AND NOT LL_Certificate
                POLCOM.PropSigned:SENSITIVE = no
                POLCOM.PropSigned           = yes
                POLCOM.Agt_Code:SENSITIVE   = (POLCOM.Src_of_Bus:SCREEN-VALUE = "0").
         DISPLAY POLCOM.PropSigned WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN POLCOM.Src_of_Bus:SENSITIVE = no
                LC_AB_Ref:SENSITIVE         = no
                POLCOM.AB_Share:SENSITIVE   = no
                LL_CoInsurance:SENSITIVE    = no
                POLCOM.PropSigned:SENSITIVE = yes.
      END.

      IF PRODUCT.TemplateCode <> "" AND
         PRODUCT.Ins_Person         AND
         PRODUCT.Long_Term THEN DO:
         ASSIGN POLCOM.Expiry:FGCOLOR       = 14
                POLCOM.Expiry:BGCOLOR       = 7
                POLCOM.Expiry:SENSITIVE     = no.
      END.
      ELSE DO:
         ASSIGN POLCOM.Expiry:FGCOLOR       = 1
                POLCOM.Expiry:BGCOLOR       = 15.
      END.
         
      IF LL_Amendment OR LL_Renewal THEN DO:
         ASSIGN POLCOM.Src_of_Bus:SENSITIVE = no
                POLCOM.Inception:FGCOLOR    = 14
                POLCOM.Inception:BGCOLOR    = 7
                POLCOM.Inception:SENSITIVE  = LL_Renewal
                POLCOM.Expiry:FGCOLOR       = 14
                POLCOM.Expiry:BGCOLOR       = 7
                POLCOM.Expiry:SENSITIVE     = LL_Renewal
                POLCOM.Agt_Code:SENSITIVE   = LL_CanEditAgent
                POLCOM.PolicyName:SENSITIVE = LL_CanEditName
                POLCOM.Cur_Code:FGCOLOR     = 14
                POLCOM.Cur_Code:BGCOLOR     = 7
                POLCOM.Cur_Code:SENSITIVE   = no.
          IF {&EAGLE-PRODUCT} OR {&CHANGE-DATE} THEN DO:
             DISPLAY POLCOM.Change_Date WITH FRAME MAIN-FRAME.
             ASSIGN POLCOM.Change_Date:SENSITIVE = yes.
          END.
          IF LL_Renewal THEN
             ASSIGN POLCOM.Inception:FGCOLOR    = 1
                    POLCOM.Inception:BGCOLOR    = 15
                    POLCOM.Expiry:FGCOLOR       = 1
                    POLCOM.Expiry:BGCOLOR       = 15.
      END.
      ELSE DO:
         IF {&EAGLE-PRODUCT} OR {&CHANGE-DATE}THEN DO:
            DISPLAY POLCOM.Change_Date WITH FRAME MAIN-FRAME.
            ASSIGN POLCOM.Change_Date:SENSITIVE = yes.
         END.
         IF POLCOM.Net_Premium > 0 THEN
            ASSIGN POLCOM.Cur_Code:FGCOLOR   = 14
                   POLCOM.Cur_Code:BGCOLOR   = 7
                   POLCOM.Cur_Code:SENSITIVE = no.
         ELSE
            ASSIGN POLCOM.Cur_Code:FGCOLOR   = 1
                   POLCOM.Cur_Code:BGCOLOR   = 15.
      END.      
      IF LL_OldSystem THEN DO:
         ENABLE POLCOM.Und_Yr           WHEN GL_Develop
                POLCOM.InsPIN
                POLCOM.PropSigned
                POLCOM.Endors_No
             /* POLCOM.EndInception     WHEN POLCOM.Endors_No > 0 */
                POLCOM.FirstInception
                POLCOM.Issued
                POLCOM.Next_Premium     WHEN GL_Develop.
         ASSIGN POLCOM.InsPIN:FGCOLOR   = 1
                POLCOM.InsPIN:BGCOLOR   = 15.
      END.
      /* RUN SetFrequency. */
      IF lFleetMbr THEN RUN SetFleetMember.
      IF LL_FleetPolicy AND
         PRODUCT.Ins_Person AND
         NOT lFleetMbr THEN DO:
         POLCOM.InsPIN = LI_OfferPIN.
      END.
      IF LL_PackageChild THEN DO:
         DISABLE POLCOM.PolicyName POLCOM.Src_Of_Bus LL_CoInsurance LC_AB_Ref POLCOM.AB_Share
                 POLCOM.Agt_Code POLCOM.PropSigned POLCOM.Und_Yr POLCOM.Inception
                 POLCOM.Expiry POLCOM.EndInception POLCOM.InsPIN POLCOM.Lang.
      END.
      APPLY "ENTRY" TO POLCOM.Lang.

      
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFleetMember MAIN-WIN 
PROCEDURE SetFleetMember :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF FLEETPOL.SamePolicyHolder THEN ENABLE POLCOM.InsPIN.
   IF FLEETPOL.SameCurrency THEN DISABLE POLCOM.Cur_Code.
   IF FLEETPOL.SameAgent THEN DISABLE POLCOM.Agt_Code.
   IF FLEETPOL.SameExpiry THEN DISABLE POLCOM.Expiry.
   IF FLEETPOL.Nbr_Copies > 2 THEN DISABLE POLCOM.Nbr_Copies.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -------------------------------------------------------------------------
   Purpose: Set Frame Objects and Security Access
  Security: - Reject Proposal               - u/w Level > 1
            - Issue Policy/Amendment        - Status = "9" (READY) AND
                                              u/w Level > 0 AND
                                              u/w level > Last u/w Level AND
                                              User Dept. in Issuing Dept AND 
                                              All R/I Cessions are "Proceed" AND
                                              Amendment AND POLCOM.EndPrem <> ""
            - Risk Evaluation               - u/w Level > 0 AND
                                              u/w level > Last u/w Level
            - R/I Cessions Distribution     - u/w Level = 3
            - Facultative R/I Cessions      - u/w Level = 3
---------------------------------------------------------------------------- */
DEF VAR LL_RICessionOK  AS LOG NO-UNDO.
DEF VAR LL_AmendPremOK  AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF P_Action <> "View" AND
      LL_1stTimeSpcl THEN DO:
      RUN AllwaysIncludeSpcl.
      LL_1stTimeSpcl = no.
   END.
   ASSIGN LL_RICessionOK = yes
          LI_Work = 0
          LL_AmendPremOK = yes.
   IF LL_Amendment AND POLCOM.EndPrem = "" THEN
      LL_AmendPremOK = no.
   RUN CheckRICessions.
   IF RETURN-VALUE <> "" THEN LL_RICessionOK = no.
   /*
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product 
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1.
       IF CESSION.CessStatus <> "9" THEN
          LL_RICessionOK = no.
   END.
   IF LI_Work = 0 THEN
      LL_RICessionOK = no.
   */

   ASSIGN LL_WORK           = MAIN-WIN:MOVE-TO-TOP()
          LC_PremiumHdr     = (IF PRODUCT.WholePeriod
                                  THEN "Period Premium"
                                  ELSE "Annual Premium")
          POLCOM.Proposal:LABEL = (IF LL_Certificate THEN "O/C s/n" ELSE "Proposal")
          B_Save:VISIBLE    = no
          B_Cancel:VISIBLE  = no
          POLCOM.PolicyName:TOOLTIP = (IF LL_Proposal 
             THEN "Policy Holder as it will be Printed on the Policy"
             ELSE "Policy Holder as Printed on the Policy")
          LL_WORK = (POLCOM.Cur_Code <> "" AND
                    ((POLCOM.Inception <> ? AND
                      {&MARINE-CASE}) OR 
                     ({&NON-MARINE-CASE} AND POLCOM.Expiry <> ?)) AND
                     POLCOM.InsPIN    <> 0 AND
                     POLCOM.Nbr_Copies > (IF lFleetMbr THEN -1 ELSE 1) AND
                     POLCOM.Nbr_Risks  > 0) 
        
          B_Edit:SENSITIVE            = (LC_Action <> "View") /* AND 
                                        NOT POLCOM.OldSystem */
          Btn_Agent:SENSITIVE         = LL_Work           
          Btn_Covers:SENSITIVE        = LL_Work
          Btn_Payment:SENSITIVE       = LL_Work
          Btn_Reject:SENSITIVE        = LL_Proposal AND NOT LL_Offer AND
                                        NOT LL_Amendment AND
                                        NOT LL_Renewal   AND
                                        (LC_Action <> "View") AND
                                        (LI_UWLevel > 1) /* 2nd & 3rd Only */
          Btn_Premium:SENSITIVE       = LL_Work AND (POLCOM.Net_Premium <> 0)
          Btn_SpecialClause:SENSITIVE = LL_Work AND (LL_OldSpcl OR GL_Develop).
          /* ATTENTION! Following Line will neutralize the LL_Premium Pressed variable so, 
                        the user is not forced to press the Premium Button each time he 
                        leaves the proposal, therefore LL_Premium Pressed will be set to 
                        true always */
          /* LL_PremiumPressed   = yes  
             Above was resolved by Calling SetPremiumPressed  (Nabil 26/4/2000) */
           /*MESSAGE "LL_RICessionOK" LL_RICessionOK SKIP
                  "LL_AmendPremOK" LL_AmendPremOK SKIP
                  "LL_PremiumPressed" LL_PremiumPressed SKIP
                  "(POLCOM.Status_Code:" POLCOM.Status_Code SKIP
                  " LI_UWLevel:" LI_UWLevel SKIP
                  " POLCOM.UWLevel:" POLCOM.UWLevel SKIP
                  " GL_Develop:" GL_Develop SKIP. */
                  /*
        MESSAGE "POLCOM.Src_of_Bus"  POLCOM.Src_of_Bus SKIP
                "LL Work" LL_Work SKIP
                "LL_OldSMA" LL_OldSMA SKIP
                "Group_Pol" Group_Pol SKIP
                "PRODUCT.Template" PRODUCT.Template SKIP
                "PRODUCT.Tech_Program" PRODUCT.Tech_Program SKIP 
                "LL_ProductSMA" LL_ProductSMA.
*/

          ASSIGN 
          LL_ReadyToIssue     = LL_RICessionOK AND
                                LL_AmendPremOK AND 
                                LL_PremiumPressed AND
                                (POLCOM.Status_Code = "9" AND
                                 LI_UWLevel >  0          AND
                                 LI_UWLevel >= POLCOM.UWLevel) AND
                                 (GC_UserDept = PRODUCT.Issue_Unit OR GL_Develop OR
                                  CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit))
          Btn_Issue:SENSITIVE = (LC_Action <> "View") AND LL_ReadyToIssue
          Btn_Issue:LABEL     = (IF LL_Amendment OR LL_OCAmendment
                                    THEN "&Issue Endorsement"
                                    ELSE (IF LL_Certificate 
                                             THEN "&Issue Certificale" 
                                             ELSE (IF LL_Renewal THEN "&Issue Renewal Policy" ELSE "&Issue Policy")))
          Btn_Issue:LABEL     = (IF LL_Offer THEN "Print Offer" ELSE Btn_Issue:LABEL)
          Btn_Issue:TOOLTIP   = REPLACE(Btn_Issue:LABEL, "&", "")
          B_Reports:SENSITIVE = (LL_ReadyToIssue OR 
                                 (INDEX("ICXS",POLCOM.Status_Code) > 0 AND NOT POLCOM.OldSystem)) AND 
                                ((LI_UwLevel > 0) OR GL_Develop)
          Btn_UWReq:SENSITIVE = POLCOM.Src_of_Bus = "0" AND (POLCOM.UWReq <> ",") AND LL_OldUWReq
          Btn_SMA:SENSITIVE   = (POLCOM.Src_of_Bus = "0") AND
                                LL_Work AND LL_OldSMA AND 
                                NOT PRODUCT.Group_Pol AND
                                /*(PRODUCT.Prod_Scod <> "X") AND*/
                                ((PRODUCT.Template <> "") OR (PRODUCT.ALProduct) OR
                                 (PRODUCT.Tech_Program <> "") OR LL_ProductSMA)
          SEL-SPCL:SENSITIVE  = LL_Work AND LL_OldSpcl
          LL_Work = LL_Work AND
                    CAN-FIND(FIRST CESSION WHERE CESSION.Product  = POLCOM.Product
                                             AND CESSION.Policy_No = POLCOM.Policy_No
                                             AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo).
   IF LI_UWLevel < 3 THEN DO:
      ASSIGN Btn_RICessions:LABEL      = "&Evaluation"
             Btn_RICessions:TOOLTIP    = "Risk Evaluation"
             Btn_RICessions:SENSITIVE  = LL_Work AND LL_OldRICess AND 
                                         (POLCOM.Status_Code > "1") AND
                                         (LI_UWLevel > 0) AND
                                         (LI_UWLevel >= POLCOM.UWLevel)
             Btn_Facultative:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN Btn_RICessions:LABEL      = "&R/I Cessions"
             Btn_RICessions:TOOLTIP    = "R/I Cessions"
             Btn_RICessions:SENSITIVE  = LL_Work AND LL_OldRICess AND 
                                         (POLCOM.Status_Code > "1")
             Btn_Facultative:SENSITIVE = LL_Work AND LL_OldFaCess AND 
                                         (POLCOM.Status_Code > "1") AND 
                                         (POLCOM.Fac_Share > 0 OR POLCOM.Fac_Share2 > 0 ).
   END.

   IF POLCOM.Status_Code = "0" THEN
      ASSIGN Btn_SpecialClause:LABEL   = "Show &Errors"
             Btn_SpecialClause:TOOLTIP = "Show Errors".
   ELSE
      ASSIGN Btn_SpecialClause:LABEL   = "Attached &Documents"
             Btn_SpecialClause:TOOLTIP = "Attached Documents".
   
   IF POLCOM.Agt_Code = "" THEN
      LC_AgentName = "** Undefined **".
   ELSE
      RUN lib\GetAgent.p (POLCOM.Agt_Code, no, OUTPUT LC_AgentName).
   
   RUN lib\GetFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT LC_Status1).
   IF LI_UWLevel < 3 THEN DO:
      IF INDEX("45678",POLCOM.Status_Code) > 0 THEN
         LC_Status1 = "Ready to Issue".
   END.
   LL_HasClaims = no.
   IF POLCOM.Rec_Type <> "0" THEN
      LL_HasClaims = CAN-FIND(FIRST CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                                             AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK).

   IF LL_Proposal THEN DO:
      IF {&RENEWAL-PROPOSAL} THEN
         ASSIGN LI_SubSerNo = 0
                B_Reports:TOOLTIP = "Print Renewal Policy"
                POLCOM.EndInception:TOOLTIP = "Renewal Inception" 
                POLCOM.Endors_No:TOOLTIP = "Renewal no"
                cEndHdr = " Renewal"
                LC_DocType  = "01".
      ELSE 
         ASSIGN LI_SubSerNo = 0
                B_Reports:TOOLTIP = "Print " + 
                                    (IF LL_Renewal 
                                        THEN "Renewal" 
                                        ELSE (IF LL_Amendment THEN "Amendment" ELSE "")) + " Offer"
                cEndHdr = " Endorsement"
                POLCOM.EndInception:TOOLTIP = "Endorsement Inception" 
                POLCOM.Endors_No:TOOLTIP = "Endorsement no"
                LC_DocType  = "00". /* Offer */      
   END.
   ELSE DO:
      ASSIGN LI_SubSerNo = 0
             B_Reports:TOOLTIP = "Print Policy"
             LC_DocType  = "01". /* Policy/Amendment */
      IF LL_Renewal THEN
         ASSIGN cEndHdr = " Renewal"
                POLCOM.EndInception:TOOLTIP = "Renewal Inception" 
                POLCOM.Endors_No:TOOLTIP = "Renewal no".
      ELSE
         ASSIGN POLCOM.EndInception:TOOLTIP = "Endorsement Inception" 
                POLCOM.Endors_No:TOOLTIP = "Endorsement no"
                cEndHdr = " Endorsement".
      FIND FIRST SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                          AND SUBFYL.Policy_No = POLCOM.Policy_No
                          AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
      IF AVAILABLE SUBFYL THEN LI_SubSerNo = SUBFYL.Sub_SerNo.
   END.

   SEL-SPCL:SCREEN-VALUE = ?.
   DISPLAY {&LIST-1} POLCOM.Rec_Type
           {&LIST-2} Polcom.PolicyName SEL-SPCL
           POLCOM.Change_Date WHEN POLCOM.Change_Date <> ? 
                               AND POLCOM.Change_Date < POLCOM.Expiry
      WITH FRAME MAIN-FRAME.
   IF POLCOM.OtherData <> "" THEN DO:
      DISPLAY Bn_PropData.
      ENABLE Bn_PropData.
   END.
   ELSE DO:
      HIDE Bn_PropData.
   END.
    
   IF POLCOM.Pay_Frq = "S" THEN
      DISPLAY POLCOM.NextRIPrem WITH FRAME MAIN-FRAME.
   ELSE
      HIDE    POLCOM.NextRIPrem IN   FRAME MAIN-FRAME.
   IF LL_RIAmendment THEN DO:
      DISPLAY LL_RIAmendment.
      ENABLE  LL_RIAmendment.
   END.
   IF NOT LL_Package THEN DO:
      DISABLE CB_Product.
   END.
   ELSE DO:
      DISPLAY LL_Package.
      ENABLE LL_Package.
   END.
   IF P_Action = "View" THEN
      HIDE Btn_Issue. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrequency MAIN-WIN 
PROCEDURE SetFrequency :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LI_NbrDays    AS INT  NO-UNDO.
DEF VAR LI_FrqDays    AS INT  NO-UNDO.
DEF VAR LC_FrqDays    AS CHAR INIT "0,180,90,30,0" NO-UNDO.
DEF VAR LC_Frq        AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF PRODUCT.WholePeriod OR
      (LL_Amendment AND POLCOM.Pay_Frq = "S") THEN DO:
      ASSIGN POLCOM.Pay_Frq = "S"
             LL_WORK = POLCOM.Pay_Frq:DISABLE("Yearly")
             LL_WORK = POLCOM.Pay_Frq:DISABLE("Half-yearly")
             LL_WORK = POLCOM.Pay_Frq:DISABLE("Quarterly")
             LL_WORK = POLCOM.Pay_Frq:DISABLE("Monthly")
             LL_WORK = POLCOM.Pay_Frq:ENABLE("Single Premium")
             POLCOM.Next_Premium = POLCOM.Expiry.
      RETURN "".
   END.
   IF POLCOM.Src_of_Bus = "1" THEN DO:
      ASSIGN POLCOM.Pay_Frq = "Y"
             LL_WORK = POLCOM.Pay_Frq:DISABLE("Half-yearly")
             LL_WORK = POLCOM.Pay_Frq:DISABLE("Quarterly")
             LL_WORK = POLCOM.Pay_Frq:DISABLE("Monthly")
             LL_WORK = POLCOM.Pay_Frq:DISABLE("Single Premium").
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
   /* IF NOT LL_Amendment THEN
      RUN SetRenewalDate. */
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPackagePool MAIN-WIN 
PROCEDURE SetPackagePool :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT LL_Package THEN RETURN "".
   IF cPackageMain = POLCOM.Product THEN RETURN "".

   FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = iPackageSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      MESSAGE "Could not Find Package Main Policy:" cMainPolicy SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   
   ASSIGN POLCOM.AB_Ref = B-POLCOM.AB_Ref
          POLCOM.AB_Share = B-POLCOM.AB_Share
          POLCOM.Acc_PIN = B-POLCOM.Acc_PIN
          POLCOM.Acc_PIN_Seq = B-POLCOM.Acc_PIN_Seq
          POLCOM.Adr_Seq = B-POLCOM.Adr_Seq
          POLCOM.Agt_Area = B-POLCOM.Agt_Area
          POLCOM.Agt_Code = B-POLCOM.Agt_Code
          POLCOM.Agt_Type = B-POLCOM.Agt_Type
          POLCOM.CC_Seq = B-POLCOM.CC_Seq
          POLCOM.Col_Code = B-POLCOM.Col_Code
          POLCOM.Computation = B-POLCOM.Computation
          POLCOM.Cur_Code = B-POLCOM.Cur_Code
       /* POLCOM.EndInception = B-POLCOM.EndInception */
          POLCOM.Expiry = B-POLCOM.Expiry
          POLCOM.Inception = B-POLCOM.Inception
          POLCOM.InsPIN = B-POLCOM.InsPIN 
          POLCOM.IntrodAgt = B-POLCOM.IntrodAgt
          POLCOM.Lang = B-POLCOM.Lang 
          POLCOM.Level = B-POLCOM.Level
       /* POLCOM.Nbr_Copies = B-POLCOM.Nbr_Copies */
          POLCOM.Pay_Frq = B-POLCOM.Pay_Frq 
          POLCOM.Pay_Mode = B-POLCOM.Pay_Mode 
          POLCOM.PIN = B-POLCOM.PIN 
          POLCOM.PolicyName = B-POLCOM.PolicyName 
          POLCOM.PremFormat = B-POLCOM.PremFormat 
          POLCOM.PropSigned = B-POLCOM.PropSigned 
          POLCOM.Src_of_Bus = B-POLCOM.Src_of_Bus 
          POLCOM.StpExempt = B-POLCOM.StpExempt 
          POLCOM.Who_Pays = B-POLCOM.Who_Pays.

   RUN SetAgentCom.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPolicy MAIN-WIN 
PROCEDURE SetPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cRecType AS CHAR NO-UNDO.
DEF VAR cProduct AS CHAR NO-UNDO.
DEF VAR iPolicyNo AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LC_Action <> "View" THEN DO:
      RUN PolicyLog.
   END.
   ASSIGN LC_Work = ENTRY(1,CB_Product:SCREEN-VALUE,"-")
          cProduct = ENTRY(1,LC_Work,"/")
          iPolicyNo = INTEGER(ENTRY(2,LC_Work,"/")).
   /* MESSAGE CB_Product:SCREEN-VALUE SKIP(1)
           LC_Work SKIP
           cRecType cProduct iPolicyNo. */
   iPackComboIndex = LOOKUP(CB_Product:SCREEN-VALUE, CB_Product:LIST-ITEMS).
   /* MESSAGE iPackComboIndex. */
   FIND FIRST PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy
                         AND PACKAGES.Product = cProduct
                         AND PACKAGES.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
   
   IF NOT AVAILABLE PACKAGES THEN DO:
      MESSAGE "Could Not Find Record:" cProduct "/" iPolicyNo SKIP
              "Under Package:" cMainPolicy SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   cRecType = PACKAGES.Rec_Type.
   FIND POLCOM WHERE POLCOM.Rec_Type = cRecType
                 AND POLCOM.Product = cProduct
                 AND POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
      LC_Work = (IF cRecType = "0" THEN "Proposal:" ELSE "Policy:") +
                LC_Work.
      MESSAGE "Could Not Find:" LC_Work SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPremiumPressed MAIN-WIN 
PROCEDURE SetPremiumPressed :
/*------------------------------------------------------------------------------
  Purpose:  
------------------------------------------------------------------------------*/
DEF VAR LL_RICessionOK  AS LOG NO-UNDO.
DEF VAR LL_AmendPremOK  AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LL_PremiumPressed = no.
   IF P_Action = "View" THEN RETURN "".
   ASSIGN LL_RICessionOK = yes
          LI_Work = 0
          LL_AmendPremOK = yes.
   IF LL_Amendment AND POLCOM.EndPrem = "" THEN
      LL_AmendPremOK = no.
   RUN CheckRICessions.
   IF RETURN-VALUE <> "" THEN LL_RICessionOK = no.
   /* MESSAGE "R/I:" LL_RICessionOK SKIP
           "Amd:" LL_AmendPremOK SKIP
           "Status" POLCOM.Status_Code SKIP
           "R-Value:" RETURN-VALUE. */
   LL_PremiumPressed = LL_RICessionOK AND
                       LL_AmendPremOK AND
                       (POLCOM.Status_Code = "9").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRenewalDate MAIN-WIN 
PROCEDURE SetRenewalDate :
/* -----------------------------------------------------------
   Purpose: 
-------------------------------------------------------------*/
DEF VAR LL_Fraction    AS LOG  NO-UNDO.
DEF VAR LD_FPremTo     AS DATE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Program = "lib\NxtRenew.p"
          LC_Program = GetProgram(LC_Program, GL_Develop).
   RUN VALUE(LC_Program) (POLCOM.Inception, POLCOM.Expiry, POLCOM.Pay_Frq,
                          OUTPUT LD_FPremTo,
                          OUTPUT LL_Fraction).
   ASSIGN POLCOM.Next_Premium = LD_FPremTo.
   DISPLAY POLCOM.Next_Premium
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetStatus MAIN-WIN 
PROCEDURE SetStatus :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
IF LC_Action = "View" THEN RETURN "".

DO WITH FRAME MAIN-FRAME:
   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, "Updating Policy Record - Please wait...",
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).

   RUN SetPackagePool.
   ASSIGN LC_PolStatus = POLCOM.Status_Code
          LC_Program = "insur\ValidPrp.p"
          LC_Program = GetProgram(LC_Program, GL_Develop).
 
   RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PRODUCT,
                          BUFFER PRODSTR, BUFFER SYSENV,
                          LI_UWLevel,
                          no,                /* DO NOT CREATE R/I Cessions */
                          OUTPUT LI_Work,
                          OUTPUT LD_Work,
                          OUTPUT LC_PolStatus).
  
   RUN lib\Message.p (MAIN-WIN, "",
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "ERROR: " + RETURN-VALUE SKIP(1)
              "Call System Administrator.".
      RETURN "ERROR".
   END.
   IF NOT POLCOM.OldSystem OR
      (LL_Proposal AND POLCOM.OldSystem) THEN DO:
      ASSIGN POLCOM.Status_Code = LC_PolStatus
             POLCOM.Status_Date = TODAY.
   END.
   ASSIGN POLCOM.Nbr_Covers  = LI_Work
          POLCOM.UWLevel     = LI_UWLevel
          LC_Program         = "insur\PSpcList.p"
          LC_Program = GetProgram(LC_Program, GL_Develop).
   RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, OUTPUT LC_WORK).
   ASSIGN SEL-SPCL:LIST-ITEMS = LC_Work.
   DISPLAY SEL-SPCL WITH FRAME MAIN-FRAME.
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
DEF VAR cProdStr AS CHAR NO-UNDO.
DEF VAR cProdName AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN POLCOM-RECID = RECID(POLCOM)
           LL_OldSMA = yes  LL_OldSpcl = yes  LL_OldUWReq = yes  LL_OldRICess = yes
           LL_OldFaCess = yes  LL_1stTimeSpcl = yes  LL_IssueEdited = no
           LC_Work = "SMA,SPCL,UWReq,RICess,FaCess"
           LI_MaxPolicyPeriod = 2  LL_MainFleet = no  LL_FleetPolicy = no lMainFleet = no
           lFleetMbr = no  cFleetMain = "/"  cFleetStr = ""  iFleetStrNo = POLCOM.Str_No
           cProdStr = POLCOM.Product  iStrNo = POLCOM.Str_No LL_CompulsoryPackage = no
           iPackNbrPol = 0  nPackageProposals = 0  LL_PartiallyIssued = no
           LL_RIAmendment = no.
     IF NUM-ENTRIES(POLCOM.OtherData) > 5 THEN
       LL_RIAmendment = (ENTRY(5,POLCOM.OtherData) = "RI").
    FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
    IF product.alproduct THEN DO:
       FIND smaalp WHERE smaalp.pol_serno = polcom.pol_serno NO-LOCK NO-ERROR.
    END.
    ASSIGN LC_Product = PRODUCT.Prod_Desc
           LL_Marine = (PRODUCT.Category = "M")
           LL_OpenCover = PRODUCT.Open_Cover
           LL_Package = PRODUCT.Package
           cPackageMain = ""  iPackageSerNo = 0.
    IF LL_Package THEN DO:
       ASSIGN cPackageMain = POLCOM.Product
              iPackageSerNo = POLCOM.Pol_SerNo.
       {insur\PackageMbr.i LL_Package}
       IF NOT LL_Package THEN ASSIGN cPackageMain = ""  iPackageSerNo = 0.
    END.
    ELSE DO:
       {insur\PackageMbr.i LL_Package}
    END.
    IF LL_Package AND 
       CB_Product:LIST-ITEMS = "Empty" THEN DO:
       FIND PACKAGES WHERE PACKAGES.Rec_Type = POLCOM.Rec_Type
                       AND PACKAGES.Product = POLCOM.Product
                       AND PACKAGES.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PACKAGES THEN RETURN "NO-PACK-REC".
       ASSIGN cMainPolicy = PACKAGES.MainPolicy
              LL_Package:LABEL = "Package (" + cMainPolicy + ")"
              LC_Work = ""  iPackNbrPol = 0  LI_Work = 0.
       FOR EACH PACKAGES WHERE PACKAGES.MainPolicy = cMainPolicy NO-LOCK:
           ASSIGN iPackNbrPol = iPackNbrPol + 1.
           IF PACKAGES.Rec_Type = "0" THEN DO:
              nPackageProposals = nPackageProposals + 1.
           END.
           IF PACKAGES.Product = POLCOM.Product AND
              PACKAGES.Policy_No = POLCOM.Policy_No THEN DO:
              LI_Work = iPackNbrPol.
           END.
           RUN lib\GetProd.p (PACKAGES.Product, no, OUTPUT cProdName).
           ASSIGN cProdName = REPLACE(cProdName, ",", " ")
                  cProdName = REPLACE(cProdName, "-", " ")
                  cProdName = REPLACE(cProdName, "/", " ").
           LC_Work = LC_Work + "," + TRIM(PACKAGES.Product) + "/" +
                         TRIM(STRING(PACKAGES.Policy_No)) + " - " + cProdName +
                         (IF PACKAGES.MainFlag = "0" 
                             THEN " (Main)"
                             ELSE "").
           IF PACKAGES.MainFlag = "0" THEN DO:
              cPackageMain = PACKAGES.Product.
              FIND B-PRODUCT WHERE B-PRODUCT.Product = cPackageMain NO-LOCK NO-ERROR.
              IF NOT AVAILABLE B-PRODUCT THEN RETURN "NO-MAIN-PRODUCT".
              LL_CompulsoryPackage = PRODUCT.PackageCompulsory.
              IF LI_Work <> iPackNbrPol THEN DO:
                 FIND B-POLCOM WHERE B-POLCOM.Rec_Type = PACKAGES.Rec_Type
                                 AND B-POLCOM.Product  = PACKAGES.Product
                                 AND B-POLCOM.Policy_No = PACKAGES.Policy_No NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE B-POLCOM THEN RETURN "NO-MAIN-PACK".
                 ASSIGN iPackageSerNo = B-POLCOM.Pol_SerNo.
              END.
              ELSE DO:
                 ASSIGN iPackageSerNo = POLCOM.Pol_SerNo.
              END.        
           END.
       END.
       ASSIGN CB_Product:LIST-ITEMS = SUBSTR(LC_Work,2)
              CB_Product = ENTRY(LI_Work, CB_Product:LIST-ITEMS)
              LL_PartiallyIssued = (nPackageProposals > 0) AND (nPackageProposals <> iPackNbrPol)
              LC_Program = "insur\PSpcList.p"
              LC_Program = GetProgram(LC_Program, GL_Develop).
       RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, OUTPUT LC_WORK).
       ASSIGN SEL-SPCL:LIST-ITEMS = LC_Work.
    END.
    ELSE DO:
       ASSIGN CB_Product:LIST-ITEMS = TRIM(POLCOM.Product) + "/" +
                            TRIM(STRING(POLCOM.Policy_No)) + " - " + LC_Product
              CB_Product = ENTRY(1, CB_Product:LIST-ITEMS).
    END.
    IF PRODUCT.FleetPolicy THEN DO:    /* Is it a Fleet Policy? */
       {insur\FleetPolicy.i LL_FleetPolicy}
       IF LL_FleetPolicy THEN DO:
          ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy"
                 LL_MainFleet = yes   lMainFleet = yes.
          FIND FIRST FLEETPOL WHERE FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
          IF NOT AVAILABLE FLEETPOL THEN "NO-MAIN-FLEET".
          ASSIGN cFleetStr = TRIM(STRING(FLEETPOL.Pol_SerNo))
                 cProdStr = POLCOM.Product + "-" + cFleetStr
                 iStrNo = FLEETPOL.Str_No.
       END.
       ELSE DO:
          RUN insur\GetFleetData.p (BUFFER POLCOM, OUTPUT lFleetMbr,
                                    OUTPUT cFleetMain, OUTPUT cFleetStr, OUTPUT iFleetStrNo).
          IF RETURN-VALUE <> "" THEN RETURN "NO-FLEET-MAIN".
          ASSIGN LL_FleetPolicy = lFleetMbr.
          IF LL_FleetPolicy THEN DO:
             ASSIGN lMainFleet = no
                    LL_FleetPolicy:LABEL = "Fleet Member (" + cFleetMain + ")"
                    cProdStr = POLCOM.Product + "-" + cFleetStr
                    iStrNo = iFleetStrNo.
             FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = INTEGER(cFleetStr) 
                             AND FLEETPOL.FleetSeq  = iFleetStrNo NO-LOCK NO-ERROR.
             IF NOT AVAILABLE FLEETPOL THEN RETURN "NO-FLEETMAIN".
             IF FLEETPOL.PIN = 1 THEN
                LL_FleetPolicy:LABEL = "Fleet Tarif# " + TRIM(STRING(iFleetStrNo)) + " (" + cFleetMain + ")".
          END.
       END.
    END.
    FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                   AND POLSPCL.RecType   = "X"
                   AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
    LL_OldSystem = (AVAILABLE POLSPCL AND 
                    INTEGER(SUBSTR(ENTRY(1,POLSPCL.Details),12)) = POLCOM.Proposal).
    
    IF LOOKUP(GC_Codir, "SNA,Nisr") > 0 THEN DO:
       FIND CODES WHERE CODES.Tbl_Name = "_LIFE-PRODUCTS"
                    AND CODES.Code = "EAGLE" NO-LOCK NO-ERROR.
       IF AVAILABLE CODES THEN
          LC_Eagle = CODES.Eng_Full.
    END.
    IF LOOKUP(GC_Codir, "SNA") > 0 THEN DO:
       FIND CODES WHERE CODES.Tbl_Name = "_ChangeDate"
                    AND CODES.Code = "Product" NO-LOCK NO-ERROR.
       IF AVAILABLE CODES THEN
          LC_ChangeDate = CODES.Eng_Full.
    END.
    
    IF POLCOM.OldSystem THEN DO:
       FIND CODES WHERE CODES.Tbl_Name = "_OLD-SYSTEM-PRODUCT"
                    AND CODES.Code     = POLCOM.Product NO-LOCK NO-ERROR.
       IF AVAILABLE CODES THEN DO:
          LC_Work = CODES.Frn_Full.
          ASSIGN LL_OldSMA    = (LOOKUP("SMA",    LC_Work) > 0)
                 LL_OldSpcl   = (LOOKUP("Spcl",   LC_Work) > 0) OR
                                CAN-FIND(FIRST POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK)
                 LL_OldUWReq  = (LOOKUP("UWReq",  LC_Work) > 0)
                 LL_OldRICess = (LOOKUP("RICess", LC_Work) > 0)
                 LL_OldFaCess = (LOOKUP("FaCess", LC_Work) > 0).
       END.
    END.
    
    RUN lib\GetParam.p ("_SYSTEM.INI", "INCEPTION-BACK-DATE", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN LI_InceptBack = 60.
    LI_InceptBack = INTEGER(LC_Work).
    IF GC_CoDir = "nisr" THEN DO:
       RUN lib\SysParam.p ("_SYSTEM.INI", "MAX-POLICY-PERIOD", OUTPUT LC_Work).
       IF RETURN-VALUE = "" THEN LI_MaxPolicyPeriod = INTEGER(LC_Work).
    END.
    ELSE DO:
       RUN lib\SysParam.p ("_SYSTEM.INI", "_MAX-POLICY-PERIOD", OUTPUT LC_Work).
       IF RETURN-VALUE = "" THEN LI_MaxPolicyPeriod = INTEGER(LC_Work).
    END.

    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN RETURN "NO-POLCOM-PIN".
    FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                   AND PRODSTR.Str_No  = iStrNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODSTR THEN RETURN "NO-PRODSTR-" + cProdStr + "-" + STRING(iStrNo,"9999").

    ASSIGN LC_Pyramid     = PRODSTR.Pyr_ID
           LD_Com1Rate    = PRODSTR.Com1_Rate 
           LI_Com2Period  = PRODSTR.Com2_Period 
           LD_Com2Rate    = PRODSTR.Com2_Rate 
           LI_Com3Period  = PRODSTR.Com3_Period 
           LD_Com3Rate    = PRODSTR.Com3_Rate
           LL_Offer       = (LI_OfferPIN = POLCOM.PIN)
           LL_ProductSMA  = CAN-FIND(FIRST PRODSMA WHERE PRODSMA.Product = POLCOM.Product
                                                     AND PRODSMA.STR_NO  = POLCOM.STR_NO).
    
    FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
      ASSIGN LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
             LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
             LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
             LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1")).
    
    RUN SetTaxRates.
    RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work)).
    
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LC_CurCode = ENTRY(1,LC_Work)
           LI_CurDec  = INTEGER(ENTRY(3,LC_Work)).
    
    IF POLCOM.Src_of_Bus = "1" THEN
       ASSIGN LI_RoundUp = 0
              LI_RoundFixed = LI_CurDec.
    ELSE DO:
       /* insur\GetRound.i POLCOM.Cur_Code LI_RoundUp */
       ASSIGN LI_RoundUP = POLCOM.RoundTo.
       ASSIGN LI_RoundFixed = 2.
    END.
    
    RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    
    ASSIGN LC_LimCurCode    = ENTRY(2,LC_Work)
           LI_RoundPolCur   = INTEGER(ENTRY(3,LC_Work))
           LC_FrqList       = PRODSTR.Frq_List
           LI_PIN           = PERSONS.PIN
           LC_HolderSex     = PERSONS.Gender
           LC_PINName       = {incl\FullName.i}
           LI_Insured       = POLCOM.InsPIN
           LC_InsuredName   = ""
           LI_Work          = (POLCOM.Policy_Seq MODULO 100)
           LL_Renewal       = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0) AND NOT POLCOM.OldSystem
           LL_Renewal       = (IF product.alproduct AND AVAILABLE smaalp AND smaalp.plamd THEN FALSE ELSE LL_Renewal)
           LL_Proposal      = (POLCOM.Rec_Type = "0")
           LL_Amendment     = (LI_Work > 0) OR (LL_Renewal AND PRODUCT.Long_Term)
           LL_Amendment     = (IF product.alproduct AND AVAILABLE smaalp AND smaalp.plamd THEN true ELSE LL_Amendment)
           LL_OCAmendment   = no
           LC_Work          = (IF LL_Proposal 
                                  THEN (IF LL_Amendment 
                                           THEN "Policy Amendment" 
                                           ELSE (IF LL_Renewal 
                                                    THEN "Policy Renewal"
                                                    ELSE "New Business Proposal"))
                                  ELSE (IF POLCOM.Rec_Type = "1"
                                           THEN "Most Recent Policy"
                                           ELSE "Policy History"))
           MAIN-WIN:TITLE   = LC_Work + " Record" + (IF POLCOM.OldSystem THEN "(Old System)" ELSE "")
           LD_CYDate        = (IF LL_Proposal THEN TODAY 
                                  ELSE (IF POLCOM.Issued <> ? 
                                           THEN POLCOM.Issued
                                           ELSE POLCOM.Status_Date)).
    
    IF LL_Marine AND LL_OpenCover THEN DO:
       ASSIGN LL_Amendment  = no
              LL_Renewal    = no
              LD_CYDate     = (IF LL_Proposal THEN TODAY ELSE POLCOM.Issued)
              POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
       IF POLCOM.Policy_Seq = 0 THEN
          ASSIGN MAIN-WIN:TITLE = "Open Cover Policy Record" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "")
                 LL_Certificate = no.
       ELSE DO:
          ASSIGN MAIN-WIN:TITLE = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9"))
                 LL_Certificate = yes.
          IF CAN-FIND(B-POLCOM WHERE B-POLCOM.Rec_Type    = "1"
                                 AND B-POLCOM.Product     = POLCOM.Product
                                 AND B-POLCOM.Policy_No   = POLCOM.Policy_No
                                 AND B-POLCOM.Policy_Seq  = POLCOM.Policy_Seq NO-LOCK)
             THEN LL_OCAmendment = yes.
       END.
    END.
    
    {insur\OldSysD.i P_Action}
    
    RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,  OUTPUT LD_PolCurRate).
    RUN lib\GetCYRat.p (LD_CYDate, PRODUCT.Cur_Code, OUTPUT LD_LimCurRate).   
    
    IF LI_Insured = LI_PIN THEN 
       LC_InsuredName = LC_PINName.
    ELSE DO:
       IF LI_Insured > 0 THEN
          RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    END.
    
    RUN lib\GetGCond.p (POLCOM.Product, POLCOM.Inception, OUTPUT LC_GCondRef).
    
    RUN lib\CanDoIt.p  ("PolCom",         "Edit_All",      OUTPUT LL_CanEdit).
    RUN lib\CanDoIt.p  ("PolCom",         "EditName",      OUTPUT LL_CanEditName).
    RUN lib\CanDoIt.p  ("PolCom",         "EditAgent",     OUTPUT LL_CanEditAgent).
    RUN lib\CanDoIt.p  ("PolCom",         "CanPrint",      OUTPUT LL_CanPrint).
    RUN lib\CanDoIt.p  ("UWREQ-1ST-GROUP", POLCOM.Product, OUTPUT LL_1UWMember).
    RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_2UWMember).
    RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).
    /*
    ASSIGN LL_3UWMember = no
           LL_2UWMember = no
           LL_1UWMember = yes.
    */
    
    IF LL_3UWMember      THEN LI_UWLevel = 3.
    ELSE IF LL_2UWMember THEN LI_UWLevel = 2.
    ELSE IF LL_1UWMember THEN LI_UWLevel = 1.
    ELSE               ASSIGN LI_UWLevel = 0.
    
    ASSIGN LL_CanEdit = LL_3UWMember OR LL_CanEdit
           LL_CanEditAgent = LL_3UWMember  OR LL_CanEditAgent
           LC_Action = (IF POLCOM.Rec_Type = "0" THEN P_Action ELSE "View")
           LI_UwLvl   = LI_UWLevel.
    IF P_Action <> "View" THEN DO:
       IF LL_Amendment OR
          LL_Renewal THEN DO:
          ASSIGN LC_OrgAgent = POLCOM.Agt_Code
                 LC_OrgName  = TRIM(POLCOM.PolicyName)
                 LI_OrgIns   = POLCOM.InsPIN 
                 LC_OrgIntro = POLCOM.IntrodAgt.
       END.
       ELSE DO:
          ASSIGN LC_OrgAgent = ""
                 LC_OrgName  = TRIM(POLCOM.PolicyName)
                 LI_OrgIns   = 0
                 LC_OrgIntro = "".
       END.
       RUN SetPremiumPressed. 
       LL_PremiumPressed = (IF LL_Package THEN LL_PremiumPressed ELSE no).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTaxRates MAIN-WIN 
PROCEDURE SetTaxRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF POLCOM.Computation THEN DO:      /* Tax Exempted */
      ASSIGN LD_TaxRate = 0.
   END.
   ELSE DO:
      {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_TaxRate}
   END.

   IF POLCOM.StpExempt THEN DO:       /* Stamps Exempted */
      ASSIGN LD_StpRate = 0
             LD_1CopyLC = 0.
   END.
   ELSE DO:
      ASSIGN LD_1CopyLC  = SYSENV.LC_Fxd_Stp.
      {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StpRate}
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SubjectAssured MAIN-WIN 
PROCEDURE SubjectAssured :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Program     AS CHAR NO-UNDO.
DEF VAR LC_NewAction   AS CHAR NO-UNDO.
DEF VAR LL_RIStatus    AS LOG  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF LL_RIAmendment THEN DO:
      RUN RIAmendMsg.
      RETURN "ERROR".
   END.
           
   IF PRODUCT.Template = "" OR lookup("no-template", PRODUCT.ProductScope) > 0 THEN DO:
      ASSIGN LC_Program = (IF PRODUCT.Tech_Program <> ""
                              THEN "insur\" + PRODUCT.Tech_Program
                                ELSE "insur\PolSMA.w").
   
   END.
   ELSE DO:
       ASSIGN LC_Program = "insur\prod\" + TRIM(PRODUCT.TemplateCode) + "-DE.w".
   END.
   ASSIGN LC_Program = GetProgram(LC_Program, GL_Develop).
   
   /* ASSIGN LC_Program = GetProgram(LC_Program, no). 
     MESSAGE "Network:" GL_Network SKIP
          "Developer:" GL_Develop SKIP
          "User No:" GI_UserNo SKIP
          "Program:" LC_Program. */
   IF SEARCH(LC_Program) = ? THEN DO:
      MESSAGE "Subject Matter Assured Data Entry Program" SKIP
              "for Product: " + PRODUCT.Prod_Desc SKIP(1)
              "is not Coded yet!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
   END.
   LC_NewAction = (IF POLCOM.OldSystem AND NOT LL_Proposal
                      THEN "View" ELSE LC_Action).
   IF LC_Action = "View" /* OR POLCOM.OldSystem */ THEN DO:
      ASSIGN LL_RIStatus  = no.
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PERSONS,
                             BUFFER PRODUCT, BUFFER PRODSTR, BUFFER SYSENV,
                             LC_NewAction, MAIN-WIN).
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      RUN SetFrame.
      RETURN "".
   END.
   DO TRANSACTION 
      ON ERROR     UNDO,  LEAVE
      ON STOP      UNDO,  LEAVE
      ON QUIT      UNDO,  LEAVE:
      IF LC_NewAction <> "VIEW" THEN DO:
         FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID EXCLUSIVE-LOCK NO-ERROR.
         IF NOT AVAILABLE POLCOM THEN DO:
            RUN LockedMsg.
            RETURN "ERROR".
         END.
         /*** Check R/I Status ***/
         ASSIGN LL_RIStatus = CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo).
         IF NOT LL_RIStatus THEN DO:
            FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                               AND CESSION.Policy_No = POLCOM.Policy_No
                               AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
                IF CESSION.CessStatus > "0" THEN DO:
                   LL_RIStatus = yes.
                   LEAVE.
                END.
            END.
         END.
         IF LL_RIStatus THEN DO:
            LL_Work = ?.
            MESSAGE "Reinsurance Records exist. Editing Subject Matter"  SKIP
                    "Assured will Delete the Risk Evaluation data, plus" SKIP
                    "All Reinsurance Cessions including Facultative."    SKIP(1)
                    "            EDIT Subject Matter Assured?"           SKIP(1) 
                    "( YES = EDIT Record)      ( NO =  VIEW Record)"     SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
              TITLE "A T T E N T I O N!"
             UPDATE LL_WORK.
            IF LL_Work = ? THEN UNDO, LEAVE.
            IF NOT LL_WORK THEN DO:
               ASSIGN LC_NewAction = "View".
            END.
            ELSE DO:
               ASSIGN LL_RIStatus  = no
                      LC_NewAction = LC_Action
                      POLCOM.Fac_Share = 0.
               FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                                  AND CESSION.Policy_No = POLCOM.Policy_No
                                  AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo:
                   /* DELETE CESSION. */
                   ASSIGN CESSION.CessStatus = "0"  /* Pending */
                          cession.rec_type = "0". /* a.j. to modify rejected record */
               END.
               FOR EACH FACESS  WHERE FACESS.Pol_SerNo  = POLCOM.Pol_SerNo:
                   /* DELETE FACESS. */
                   ASSIGN FACESS.StatusDate = TODAY
                          FACESS.FCStatus   = "0"
                          FACESS.ConfirmRef = ""
                          FACESS.ContactName = ""
                          FACESS.ContactTime =""
                          FACESS.FaxRefer = "".
               END.
            END.
         END.  
      END.
      /*** **************** ***/
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PERSONS,
                             BUFFER PRODUCT, BUFFER PRODSTR, BUFFER SYSENV,
                             LC_NewAction, MAIN-WIN).
      ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      IF LC_NewAction <> "View" THEN DO:
         ASSIGN POLCOM.EndPrem = ""
                LL_PremiumPressed = no.
         RUN UpdatePremium.
         RUN CoverBasedSpcl.
         FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.

      END.
      RUN SetFrame.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Unfreezprop MAIN-WIN 
PROCEDURE Unfreezprop :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER FZ-POLCOM  FOR POLCOM.
DEF BUFFER FZ-Product FOR PRODUCT.

FOR EACH FZ-POLCOM WHERE FZ-POLCOM.PIN         = POLCOM.PIN
                     AND FZ-POLCOM.REC_TYPE    = "0"
                     AND FZ-POLCOM.STATUS_CODE = "F" ,
    EACH FZ-PRODUCT WHERE FZ-PRODUCT.PRODUCT = FZ-POLCOM.PRODUCT AND FZ-PRODUCT.ALPRODUCT NO-LOCK:
    ASSIGN FZ-POLCOM.STATUS_CODE = "0" .
    MESSAGE "ATTENTION! Freezed Amendment of Contract No. " + FZ-POLCOM.PRODUCT + "/" + string(FZ-POLCOM.policy_no) SKIP
            "was Reinstated. Please Edit it Again." VIEW-AS ALERT-BOX INFORMATION.
END.


RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdatePremium MAIN-WIN 
PROCEDURE UpdatePremium :
/* -----------------------------------------------------------
     Purpose: After Returning from Subject Matter Assured
               1- Validate Proposal:
                  a) Creating R/I Cessions IIF POLATM exist
               2- Compute New Total Annual Premium
  Parameters:  <none>
-------------------------------------------------------------*/
DEF VAR LL_CreateRI    AS LOG  NO-UNDO.
DEF VAR LD_Charges     AS DEC  NO-UNDO.
DEF VAR LD_Stamps      AS DEC  NO-UNDO.
DEF VAR LD_Tax         AS DEC  NO-UNDO.
DEF VAR LD_Total       AS DEC  NO-UNDO.
DEF VAR LC_Status      AS CHAR NO-UNDO.
DEF VAR LI_NCovers     AS INT  NO-UNDO.
DEF VAR LD_TotPrem     AS DEC  NO-UNDO.
DEF VAR LD_Ratio       AS DEC  NO-UNDO.
DEF VAR LD_IncDate     AS DATE NO-UNDO.
DEF VAR LD_Expiry      AS DATE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, "Updating Policy Record - Please wait...",
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   ASSIGN LL_CreateRI = no.
   FOR EACH POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       IF POLATM.AnnCvrPrem > 0 THEN DO:
          LL_CreateRI = yes.
          LEAVE.
       END.
   END.

   RUN SetPackagePool.
   ASSIGN LC_Status      = POLCOM.Status_Code
          POLCOM.UW_Eval = (IF LI_UWLevel > 0 AND LI_UWLevel < 3 THEN 5 ELSE POLCOM.UW_Eval)
          LC_Program = "insur\ValidPrp.p"
          LC_Program = GetProgram(LC_Program, GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PRODUCT,
                          BUFFER PRODSTR, BUFFER SYSENV,
                          LI_UWLevel,
                          LL_CreateRI,
                          OUTPUT LI_NCovers,
                          OUTPUT LD_TotPrem,
                          OUTPUT LC_Status).
   IF NOT POLCOM.OldSystem OR
      (LL_Proposal AND POLCOM.OldSystem) THEN DO:
      ASSIGN POLCOM.Status_Code = LC_Status
             POLCOM.Status_Date = TODAY.
   END.

   RUN SetTaxRates.
   ASSIGN POLCOM.Nbr_Covers   = LI_NCovers
          POLCOM.Net_Premium  = LD_TotPrem
          POLCOM.Anl_Premium  = LD_TotPrem
          POLCOM.Fixed_Stamps = (IF POLCOM.StpExempt
                                    THEN 0
                                    ELSE ROUND((POLCOM.Nbr_Copies * LD_1CopyLC / LD_PolCurRate), LI_RoundFixed)).
          
   IF POLCOM.Src_of_Bus = "0" THEN DO:
      ASSIGN POLCOM.Charges = ROUND((LD_TotPrem * POLCOM.ChargesPct / 100), LI_CurDec)
             LD_Charges     = POLCOM.Charges
             LI_RoundUp     = POLCOM.RoundTo.
   END.
   ELSE DO:
      ASSIGN POLCOM.Policy_Cost = 0
             POLCOM.Charges     = 0
             LD_Charges         = 0
             LI_RoundUp         = 0.
   END.

   ASSIGN LC_Program = "lib\Premium.p"
          LC_Program = GetProgram(LC_Program, GL_Develop).

   RUN lib\Message.p (MAIN-WIN, "Computing Total Premium...",
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   RUN VALUE(LC_Program) (POLCOM.Src_of_Bus, 
                          POLCOM.Cur_Code, 
                          POLCOM.Net_Premium, 
                          INPUT-OUTPUT LD_Charges, 
                          POLCOM.Policy_Cost,
                          POLCOM.Fixed_Stamps,
                          LD_StpRate,
                          LD_TaxRate,
                          LI_RoundUp,
                          OUTPUT  LD_Stamps,
                          OUTPUT  LD_Tax,
                          OUTPUT  LD_Total).

   ASSIGN POLCOM.Charges       = LD_Charges
          POLCOM.Stamps        = LD_Stamps
          POLCOM.Tax           = LD_Tax
          POLCOM.Total_Premium = LD_Total
          POLCOM.UWLevel       = LI_UWLevel
          LC_Program = "insur\PSpcList.p"
          LC_Program = GetProgram(LC_Program, GL_Develop).
   
   RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, OUTPUT LC_WORK).
   ASSIGN SEL-SPCL:LIST-ITEMS = LC_Work.
   DISPLAY SEL-SPCL WITH FRAME MAIN-FRAME.
   RUN lib\Message.p (MAIN-WIN, "",
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateChangeDate MAIN-WIN 
PROCEDURE ValidateChangeDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN POLCOM.Change_Date NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF POLCOM.Change_Date = ? THEN RETURN "".
   IF POLCOM.Change_Date > POLCOM.Expiry OR
      POLCOM.Change_Date <= POLCOM.EndInception THEN DO:
      MESSAGE "Invalid Change Date!" SKIP(1)
              "End. Inception:" STRING(POLCOM.EndInception, "99/99/9999") SKIP
              "Policy Expiry:" STRING(POLCOM.Expiry, "99/99/9999") 
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

