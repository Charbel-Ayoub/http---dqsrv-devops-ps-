&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PERSONS FOR PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolFaclt.w
 Description: Policy R/I Facultative Cessions
 -------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

&SCOPED-DEFINE MODULE           POLFACLT
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE MAIN-BROWSE      FACESS-BRW
&SCOPED-DEFINE CHILD-TABLE      FACESS
&SCOPED-DEFINE B-CANCEL         yes
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE RETURN-LIST      LC_CessionDetails
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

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
 DEF INPUT PARAMETER  PX_Action   AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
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

 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEF VAR PX_Action     AS CHAR INIT "Edit" NO-UNDO.
 FIND POLCOM WHERE POLCOM.Pol_SerNo = 213496 NO-ERROR.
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

DEF BUFFER B-CESSION  FOR CESSION.
DEF BUFFER B-FACESS   FOR FACESS.

DEF VAR P_Action      AS CHAR  NO-UNDO.
DEF VAR LL_Proposal   AS LOG   NO-UNDO.
DEF VAR FACESS-RECID  AS RECID NO-UNDO.
DEF VAR LC_MainClass  AS CHAR  NO-UNDO.
DEF VAR LC_ClassList  AS CHAR  NO-UNDO.
DEF VAR LC_SARList    AS CHAR  NO-UNDO.
DEF VAR LC_PremList   AS CHAR  NO-UNDO.
DEF VAR i             AS INT   NO-UNDO.
DEF VAR LD_MaxCession AS DEC   NO-UNDO.
DEF VAR LD_MaxSAR     AS DEC   NO-UNDO.
DEF VAR LD_MinPrem    AS DEC   NO-UNDO.
DEF VAR LC_FacDetails AS CHAR  NO-UNDO.
DEF VAR LL_Warnings   AS LOG   NO-UNDO.
DEF VAR LD_PolCurRate AS DEC   NO-UNDO.
DEF VAR LD_USDCurRate AS DEC   NO-UNDO.
DEF VAR LD_CYConvRate AS DEC   NO-UNDO.
DEF VAR LD_CYDate           AS DATE  NO-UNDO.
DEF VAR LC_PolRef           AS CHAR  NO-UNDO.
DEF VAR LC_FacLog           AS CHAR  NO-UNDO.
DEF VAR LL_FacOverride      AS LOG   NO-UNDO.
DEF VAR LC_FacOvrride       AS CHAR  NO-UNDO.
DEF VAR LD_MaxSelfCession   AS DEC   NO-UNDO.

DEF VAR LL_EditPrem         AS LOG   NO-UNDO.
DEF VAR LD_MaxPrmDev        AS DEC   NO-UNDO.
DEF VAR LD_OrgCededPrem     AS DEC   NO-UNDO.
DEF VAR LD_CededPremDif     AS DEC   NO-UNDO.
DEF VAR LD_CededPremDev     AS DEC   NO-UNDO.
DEF VAR LC_Notes            AS CHAR  NO-UNDO.
DEF VAR LC_CoversList       AS CHAR  NO-UNDO.
DEF VAR LC_Action           AS CHAR  NO-UNDO.
DEF VAR LI_CurDec           AS INT   NO-UNDO.

DEF VAR LL_DiffCovers AS LOG   NO-UNDO.
DEF VAR LC_DefCovers  AS CHAR  NO-UNDO.
DEF VAR LC_ProdCovers AS CHAR  NO-UNDO.   /* All Product Covers */
DEF VAR LC_SMAList    AS CHAR  NO-UNDO.
DEF VAR LC_CVRList    AS CHAR  NO-UNDO.
DEF VAR LC_SUMList    AS CHAR  NO-UNDO.
DEF VAR MAIN-REC      AS RECID NO-UNDO.
DEF VAR LC_CvrCode    AS CHAR  NO-UNDO.
DEF VAR LD_CvrSI      AS DEC   NO-UNDO.
DEF VAR LI_OldPIN     AS INT   NO-UNDO.
DEF VAR LD_OldPrmPct  AS DEC   NO-UNDO.
DEF VAR LD_OldCededPrem AS DEC NO-UNDO.
DEF VAR LL_SpcFacult  AS LOG   NO-UNDO.
DEF VAR LD_XoLoss     AS DEC   NO-UNDO.
DEF VAR LC_CurShort   AS CHAR  NO-UNDO.

DEF VAR LD_TotalSAR     AS DEC  NO-UNDO.
DEF VAR LD_TotalFacSAR  AS DEC  NO-UNDO.
DEF VAR LL_ExcessOfLoss AS LOG  NO-UNDO.

&SCOPED-DEFINE  CUR-ACCOUNTS     "_GL-ACCOUNTS"
&SCOPED-DEFINE  FAC-CUR-ACC-LOC   LC_LocalFacAcc
&SCOPED-DEFINE  FAC-CUR-ACC-INTL  LC_IntlFacAcc

DEF VAR LC_LocalFacAcc  AS CHAR NO-UNDO.
DEF VAR LC_IntlFacAcc   AS CHAR NO-UNDO.
DEF VAR LC_FacAccLoc    AS CHAR NO-UNDO.
DEF VAR LC_FacAccIntl   AS CHAR NO-UNDO.
DEF VAR LC_FacAccGL     AS CHAR NO-UNDO.
DEF VAR LC_LocalNat     AS CHAR NO-UNDO.

{insur\FacultAcc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CESSIONS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CESSION PRODRI FACESS PERSONS

/* Definitions for BROWSE CESSIONS-BRW                                  */
&Scoped-define FIELDS-IN-QUERY-CESSIONS-BRW PRODRI.OrderNo ~
CESSION.Class_Code CESSION.Sum_at_Risk CESSION.FacSAR 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CESSIONS-BRW 
&Scoped-define QUERY-STRING-CESSIONS-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = POLCOM.Product ~
 AND CESSION.Policy_No = POLCOM.Policy_No ~
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND CESSION.Rec_Sign = "0" ~
 AND CESSION.FacPct > 0 NO-LOCK, ~
      EACH PRODRI OF CESSION NO-LOCK ~
    BY PRODRI.OrderNo
&Scoped-define OPEN-QUERY-CESSIONS-BRW OPEN QUERY CESSIONS-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = POLCOM.Product ~
 AND CESSION.Policy_No = POLCOM.Policy_No ~
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND CESSION.Rec_Sign = "0" ~
 AND CESSION.FacPct > 0 NO-LOCK, ~
      EACH PRODRI OF CESSION NO-LOCK ~
    BY PRODRI.OrderNo.
&Scoped-define TABLES-IN-QUERY-CESSIONS-BRW CESSION PRODRI
&Scoped-define FIRST-TABLE-IN-QUERY-CESSIONS-BRW CESSION
&Scoped-define SECOND-TABLE-IN-QUERY-CESSIONS-BRW PRODRI


/* Definitions for BROWSE FACESS-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-FACESS-BRW FACESS.PIN PERSONS.FirstName ~
FACESS.CededPct 
&Scoped-define ENABLED-FIELDS-IN-QUERY-FACESS-BRW 
&Scoped-define QUERY-STRING-FACESS-BRW FOR EACH FACESS ~
      WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND FACESS.CSign = 0 ~
 AND FACESS.InsPIN = CESSION.PIN NO-LOCK, ~
      EACH PERSONS OF FACESS NO-LOCK
&Scoped-define OPEN-QUERY-FACESS-BRW OPEN QUERY FACESS-BRW FOR EACH FACESS ~
      WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND FACESS.CSign = 0 ~
 AND FACESS.InsPIN = CESSION.PIN NO-LOCK, ~
      EACH PERSONS OF FACESS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FACESS-BRW FACESS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-FACESS-BRW FACESS
&Scoped-define SECOND-TABLE-IN-QUERY-FACESS-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-CESSIONS-BRW}~
    ~{&OPEN-QUERY-FACESS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS B_Add LL_Amendment LL_Renewal ~
cFacCessionType B_Info B_Edit B_Delete B_Help B_Done LL_Standard FACESS-BRW ~
CESSIONS-BRW Bn_Notes LL_Notes LL_ShowDetails LL_DifCededPrem Btn_Save ~
B_Reports B_Cancel LL_AckReceived Bn_Contacted Bn_Confirm Bn_Reject 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus FACESS.OrgCededPrem FACESS.C_Inception FACESS.C_Expiry ~
FACESS.StatusDate POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product ~
POLCOM.Proposal POLCOM.Inception POLCOM.Expiry 
&Scoped-define DISPLAYED-TABLES POLCOM FACESS
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE FACESS
&Scoped-Define DISPLAYED-OBJECTS LL_Amendment LL_Renewal cFacCessionType ~
LL_Standard LI_RIPIN LC_RIName LL_Notes LL_ShowDetails LD_CededPct ~
LD_ContactDate LD_CededPrem LL_DifCededPrem LD_ContactName LD_ComRate ~
LD_ComAmt LC_FaxRefer LD_ConfirmRef LC_Status LC_CaseStatus LD_ConfDate ~
LC_USD LD_SumAtRisk LL_AckReceived LI_PIN LC_PINName LC_Product LI_Insured ~
LC_InsuredName LC_CurCode LD_XofLossSAR LC_FacHeader Ld__Fac_Share ~
LD_TotCededPct LD_RemainingPct 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_RIPIN LC_RIName LD_CededPct LD_ContactDate ~
LD_CededPrem LL_DifCededPrem LD_ContactName LD_ComRate LD_ComAmt ~
LC_FaxRefer LD_ConfirmRef LC_Status LD_ConfDate LL_AckReceived 
&Scoped-define List-4 FACESS.C_Inception FACESS.C_Expiry 
&Scoped-define List-6 Ld__Fac_Share LD_TotCededPct LD_RemainingPct 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Confirm  NO-FOCUS
     LABEL "Con&firmed":L 
     SIZE 12.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Contacted  NO-FOCUS
     LABEL "&Contacted":L 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Covers 
     LABEL "Reinsured Covers..." 
     SIZE 21.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Notes 
     LABEL "Notes..." 
     SIZE 10.6 BY 1.14 TOOLTIP "Cession Notes"
     FONT 4.

DEFINE BUTTON Bn_Received 
     LABEL "Confirmation Received" 
     SIZE 24.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reject  NO-FOCUS
     LABEL "&Declined":L 
     SIZE 11 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Save 
     LABEL "Save":L 
     SIZE 11.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U NO-FOCUS
     LABEL "Cede a New Company":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel 
     LABEL "Cancel":L 
     SIZE 11.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete Cession":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit Cession":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Info 
     LABEL "Rules..." 
     SIZE 12.2 BY 1.14 TOOLTIP "Cessions Rules"
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U NO-FOCUS
     LABEL "Print":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LC_CessionDetails AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 64.2 BY 6.52 TOOLTIP "Cession Details"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CaseStatus AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44.6 BY 1.14 TOOLTIP "Case Status"
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 37.4 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FacHeader AS CHARACTER FORMAT " X(256)":U INITIAL "Facultative" 
      VIEW-AS TEXT 
     SIZE 12.6 BY .76
     BGCOLOR 0 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FaxRefer AS CHARACTER FORMAT "X(20)" 
     LABEL "Our Fax" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 55.8 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 60 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 60 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 63 BY 1 TOOLTIP "Reinsurer Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN 
     SIZE 25.8 BY 1.05 TOOLTIP "Selected Cession Status"
     BGCOLOR 15 FGCOLOR 4 FONT 22 NO-UNDO.

DEFINE VARIABLE LC_USD AS CHARACTER FORMAT "X(4)":U INITIAL "USD" 
     LABEL "SAR/" 
     VIEW-AS FILL-IN 
     SIZE 8.2 BY 1
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_CededPct AS DECIMAL FORMAT ">>9.99 %" INITIAL 0 
     LABEL "Ceded" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.4 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_CededPrem AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Ceded Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.8 BY 1 TOOLTIP "Ceded Premium"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_ComAmt AS DECIMAL FORMAT "->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Com.Amt" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.8 BY 1 TOOLTIP "Commission on Ceded Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT ">9.99 %" INITIAL 0 
     LABEL "Com" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.4 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_ConfDate AS DATE FORMAT "99/99/9999" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 4 .

DEFINE VARIABLE LD_ConfirmRef AS CHARACTER FORMAT "X(20)" 
     LABEL "Reference" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LD_ContactDate AS DATE FORMAT "99/99/9999" 
     LABEL "Contact Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_ContactName AS CHARACTER FORMAT "X(20)" 
     LABEL "Contact Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LD_RemainingPct AS DECIMAL FORMAT " ->>9.99%" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62 TOOLTIP "Facultative Cessions Balance"
     BGCOLOR 15 FGCOLOR 12 .

DEFINE VARIABLE LD_SumAtRisk AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 21.4 BY 1 TOOLTIP "Sum @ Risk"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_TotCededPct AS DECIMAL FORMAT " >>9.99%" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62 TOOLTIP "Already Ceded"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_XofLossSAR AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Treaty Sum at Risk" 
      VIEW-AS TEXT 
     SIZE 20.8 BY .62 TOOLTIP "Treaty Sum at Risk"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Ld__Fac_Share AS DECIMAL FORMAT " >>9.99%" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62 TOOLTIP "Total Facultative % to Cede"
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Insured PIN"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Policy Holder PIN"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_RIPIN AS INTEGER FORMAT ">>>>>>9" INITIAL 0 
     LABEL "Reinsurer" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE cFacCessionType AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Proportional to", "P",
"in Excess of Loss with", "X"
     SIZE 25.4 BY 1.57 TOOLTIP "Facultative Cession Type"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE EDIT-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 25.2 BY 1.43.

DEFINE RECTANGLE RECT-101
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.8 BY 3.1.

DEFINE RECTANGLE RECT-60
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.6 BY 1.76.

DEFINE RECTANGLE RECT-86
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.8 BY 2.14.

DEFINE VARIABLE LL_AckReceived AS LOGICAL INITIAL no 
     LABEL "Received on:" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.8 BY .91 TOOLTIP "Confirmation Status"
     FGCOLOR 0 .

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .62
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_DifCededPrem AS LOGICAL INITIAL no 
     LABEL "Different" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .95 NO-UNDO.

DEFINE VARIABLE LL_Different AS LOGICAL INITIAL no 
     LABEL "Different" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY 1 TOOLTIP "Different Reinsured Covers?"
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 50.8 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Notes AS LOGICAL INITIAL no 
     LABEL "Notes" 
     VIEW-AS TOGGLE-BOX
     SIZE 10 BY 1 TOOLTIP "has Notes?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.8 BY .62
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ShowDetails AS LOGICAL INITIAL no 
     LABEL "Cession &Details":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.6 BY 1 TOOLTIP "Activate to Show Cession Details"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Standard AS LOGICAL INITIAL no 
     LABEL "Standard" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.8 BY .62
     FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CESSIONS-BRW FOR 
      CESSION, 
      PRODRI SCROLLING.

DEFINE QUERY FACESS-BRW FOR 
      FACESS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CESSIONS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CESSIONS-BRW MAIN-WIN _STRUCTURED
  QUERY CESSIONS-BRW NO-LOCK DISPLAY
      PRODRI.OrderNo COLUMN-LABEL "No" FORMAT "9":U COLUMN-FGCOLOR 4
      CESSION.Class_Code FORMAT "X(3)":U
      CESSION.Sum_at_Risk FORMAT ">>>,>>>,>>>,>>9":U WIDTH 16.6
      CESSION.FacSAR COLUMN-LABEL "Facultative" FORMAT ">>>,>>>,>>>,>>9":U
            WIDTH 14
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 46.4 BY 4.43
         BGCOLOR 15 FGCOLOR 9 FONT 8 EXPANDABLE.

DEFINE BROWSE FACESS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FACESS-BRW MAIN-WIN _STRUCTURED
  QUERY FACESS-BRW NO-LOCK DISPLAY
      FACESS.PIN COLUMN-LABEL "R/I PIN" FORMAT ">>>>>>>9":U COLUMN-FGCOLOR 4
      PERSONS.FirstName COLUMN-LABEL "Reinsurer Name" FORMAT "X(50)":U
            WIDTH 48.6 COLUMN-FONT 4
      FACESS.CededPct FORMAT ">>9.99":U WIDTH 9.4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 73.6 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Add AT ROW 6.43 COL 52.8 HELP
          "Add a Facultative Cession"
     POLCOM.Rec_Type AT ROW 1.29 COL 81.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.2 BY 2.81 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     POLCOM.OldSystem AT ROW 2.62 COL 109.6
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .62
          FGCOLOR 3 FONT 4
     POLCOM.Src_of_Bus AT ROW 2.67 COL 95.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.2 BY 2 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     LL_FleetPolicy AT ROW 3.19 COL 30.2
     LL_Amendment AT ROW 3.38 COL 109.6 HELP
          "Amendment?"
     LL_Renewal AT ROW 4.1 COL 109.6 HELP
          "Renewal?"
     cFacCessionType AT ROW 4.52 COL 3.8 HELP
          "Cannot be Changed from Here!" NO-LABEL
     B_Info AT ROW 4.91 COL 82.2 HELP
          "Read Facultative Cessions Rules"
     B_Edit AT ROW 6.43 COL 58.4 HELP
          "Modify Cession Information"
     B_Delete AT ROW 6.43 COL 64 HELP
          "Delete Facultative Cession"
     B_Help AT ROW 6.43 COL 112.6 HELP
          "Get Help on R/I Cessions"
     B_Done AT ROW 6.43 COL 118.2 HELP
          "Done"
     LL_Standard AT ROW 6.57 COL 1.8 HELP
          "User-Defined Facultative Cession"
     FACESS-BRW AT ROW 8.05 COL 1.8 HELP
          "Policy Reinsurance Cessions"
     CESSIONS-BRW AT ROW 8.05 COL 76.4 HELP
          "Facultative needs / Class of Business"
     Bn_Covers AT ROW 12.76 COL 89.2 HELP
          "Select Reinsured Covers"
     Bn_Notes AT ROW 12.76 COL 112.6 HELP
          "Edit Cession Notes"
     LL_Different AT ROW 12.91 COL 76.4
     LI_RIPIN AT ROW 14.33 COL 11.8 COLON-ALIGNED HELP
          "Reinsurer Personal Identification No." AUTO-RETURN 
     LC_RIName AT ROW 14.33 COL 25.6 COLON-ALIGNED NO-LABEL
     LL_Notes AT ROW 14.33 COL 91.4
     LL_ShowDetails AT ROW 14.33 COL 104.6 HELP
          "Check to see Cession Details per Class of Business"
     LD_CededPct AT ROW 15.38 COL 11.8 COLON-ALIGNED HELP
          "Ceded % of Sum at Risk" AUTO-RETURN 
     FACESS.OrgCededPrem AT ROW 15.38 COL 35.6 COLON-ALIGNED
          LABEL "Premium" FORMAT "->,>>>,>>>,>>9.99<"
          VIEW-AS FILL-IN 
          SIZE 20.8 BY 1 TOOLTIP "Computed Ceded Premium"
          BGCOLOR 15 FGCOLOR 1 
     LC_CessionDetails AT ROW 15.43 COL 59 HELP
          "Cession Details" NO-LABEL
     LD_ContactDate AT ROW 15.67 COL 74.8 COLON-ALIGNED HELP
          "Contact date"
     LD_CededPrem AT ROW 16.43 COL 35.6 COLON-ALIGNED HELP
          "Ceded Net Premium" DEBLANK  AUTO-RETURN 
     LL_DifCededPrem AT ROW 16.52 COL 4.4
     LD_ContactName AT ROW 16.76 COL 74.8 COLON-ALIGNED HELP
          "Reinsurer Contact Person"
     LD_ComRate AT ROW 17.52 COL 11.8 COLON-ALIGNED HELP
          "Commission Rate" AUTO-RETURN 
     LD_ComAmt AT ROW 17.52 COL 35.6 COLON-ALIGNED
     LC_FaxRefer AT ROW 17.86 COL 74.8 COLON-ALIGNED HELP
          "Our Fax Sent Reference"
     FACESS.C_Inception AT ROW 18.57 COL 11.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1 TOOLTIP "Cession Inception"
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124.6 BY 23
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     FACESS.C_Expiry AT ROW 18.57 COL 35.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1 TOOLTIP "Cession Expiry"
          BGCOLOR 15 FGCOLOR 1 
     LD_ConfirmRef AT ROW 18.95 COL 74.8 COLON-ALIGNED HELP
          "Confirmation Reference"
     LC_Status AT ROW 19.62 COL 5.6
     FACESS.StatusDate AT ROW 19.62 COL 42.4 COLON-ALIGNED
          LABEL "at"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05 TOOLTIP "Cession Status date"
          BGCOLOR 15 FGCOLOR 4 
     LC_CaseStatus AT ROW 20.71 COL 13.8 NO-LABEL
     Bn_Received AT ROW 22.19 COL 1.6 HELP
          "Receive Confirmation"
     LD_ConfDate AT ROW 22.24 COL 42.4 COLON-ALIGNED HELP
          "Acknowledgement Received on" NO-LABEL
     LC_USD AT ROW 22.24 COL 91.2 COLON-ALIGNED
     LD_SumAtRisk AT ROW 22.24 COL 99.4 COLON-ALIGNED NO-LABEL
     Btn_Save AT ROW 22.29 COL 59.6 HELP
          "Save Record"
     B_Reports AT ROW 6.43 COL 107.2 HELP
          "Generate Reports"
     B_Cancel AT ROW 22.29 COL 72 HELP
          "Cancel Modifications"
     LL_AckReceived AT ROW 22.33 COL 26.4 HELP
          "Acknowledgement Received?"
     Bn_Contacted AT ROW 6.52 COL 70.2 HELP
          "Press if you have Contacted Reinsurer"
     Bn_Confirm AT ROW 6.52 COL 82.8 HELP
          "Press if Reinsurer Comfirmed Accepting the Business"
     Bn_Reject AT ROW 6.52 COL 95.6 HELP
          "Press if Reinsurer Declined the Business"
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 20.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 103.2 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Policy_Seq AT ROW 1.14 COL 116.6 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Product AT ROW 1.81 COL 9.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.8 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_Product AT ROW 1.81 COL 20.8 NO-LABEL
     POLCOM.Proposal AT ROW 1.81 COL 107.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 14 FGCOLOR 1 
     LI_Insured AT ROW 2.48 COL 9.6 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 25 NO-LABEL
     LC_CurCode AT ROW 4.57 COL 41.4 COLON-ALIGNED
     POLCOM.Inception AT ROW 4.86 COL 107.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception date"
          BGCOLOR 3 FGCOLOR 14 
     LD_XofLossSAR AT ROW 5.24 COL 58 COLON-ALIGNED
     POLCOM.Expiry AT ROW 5.48 COL 107.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Exipry date"
          BGCOLOR 3 FGCOLOR 14 
     LC_FacHeader AT ROW 7.29 COL 1.8 NO-LABEL
     Ld__Fac_Share AT ROW 7.29 COL 15.8 COLON-ALIGNED NO-LABEL
     LD_TotCededPct AT ROW 7.29 COL 27.2 COLON-ALIGNED NO-LABEL AUTO-RETURN 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124.6 BY 23
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LD_RemainingPct AT ROW 7.29 COL 38.4 COLON-ALIGNED NO-LABEL AUTO-RETURN 
     RECT-86 AT ROW 4.14 COL 1.8
     RECT-101 AT ROW 1.14 COL 81.2
     EDIT-RECT AT ROW 22.14 COL 59
     RECT-60 AT ROW 6.19 COL 52
     " Facultative Cessions are" VIEW-AS TEXT
          SIZE 24.2 BY .67 AT ROW 3.81 COL 2.8
          FONT 4
     " To Cede" VIEW-AS TEXT
          SIZE 10.4 BY .62 AT ROW 6.62 COL 17.8
          BGCOLOR 0 FGCOLOR 15 FONT 4
     "   Ceded" VIEW-AS TEXT
          SIZE 10.4 BY .62 AT ROW 6.62 COL 29
          BGCOLOR 0 FGCOLOR 15 FONT 4
     "  Balance" VIEW-AS TEXT
          SIZE 10.4 BY .62 AT ROW 6.62 COL 40.4
          BGCOLOR 0 FGCOLOR 15 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124.6 BY 23
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-PERSONS B "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Reinsurance Cession"
         COLUMN             = 16.2
         ROW                = 2.38
         HEIGHT             = 23
         WIDTH              = 124.8
         MAX-HEIGHT         = 24
         MAX-WIDTH          = 130.6
         VIRTUAL-HEIGHT     = 24
         VIRTUAL-WIDTH      = 130.6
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
/* BROWSE-TAB FACESS-BRW LL_Standard MAIN-FRAME */
/* BROWSE-TAB CESSIONS-BRW FACESS-BRW MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Covers IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Covers:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Received IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLFACLT-MAIN".

/* SETTINGS FOR FILL-IN FACESS.C_Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN FACESS.C_Inception IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR RECTANGLE EDIT-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CaseStatus IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR EDITOR LC_CessionDetails IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CessionDetails:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_CessionDetails:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FacHeader IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_FaxRefer IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_RIName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LC_RIName:MANUAL-HIGHLIGHT IN FRAME MAIN-FRAME = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_USD IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CededPct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CededPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ComAmt IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ConfDate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ConfirmRef IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ContactDate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ContactName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_RemainingPct IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_SumAtRisk IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotCededPct IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_XofLossSAR IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Ld__Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_RIPIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_AckReceived IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_DifCededPrem IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Different IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Different:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN FACESS.OrgCededPrem IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-101 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-60 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-86 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.StatusDate IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CESSIONS-BRW
/* Query rebuild information for BROWSE CESSIONS-BRW
     _TblList          = "ims.CESSION,ims.PRODRI OF ims.CESSION"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.PRODRI.OrderNo|yes"
     _Where[1]         = "CESSION.Product = POLCOM.Product
 AND CESSION.Policy_No = POLCOM.Policy_No
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
 AND CESSION.Rec_Sign = ""0""
 AND CESSION.FacPct > 0"
     _FldNameList[1]   > ims.PRODRI.OrderNo
"PRODRI.OrderNo" "No" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.CESSION.Class_Code
     _FldNameList[3]   > ims.CESSION.Sum_at_Risk
"CESSION.Sum_at_Risk" ? ? "decimal" ? ? ? ? ? ? no ? no no "16.6" yes no no "U" "" ""
     _FldNameList[4]   > ims.CESSION.FacSAR
"CESSION.FacSAR" "Facultative" ? "decimal" ? ? ? ? ? ? no ? no no "14" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CESSIONS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FACESS-BRW
/* Query rebuild information for BROWSE FACESS-BRW
     _TblList          = "ims.FACESS,ims.PERSONS OF ims.FACESS"
     _Options          = "NO-LOCK"
     _Where[1]         = "FACESS.Pol_SerNo = POLCOM.Pol_SerNo
 AND FACESS.CSign = 0
 AND FACESS.InsPIN = CESSION.PIN"
     _FldNameList[1]   > ims.FACESS.PIN
"FACESS.PIN" "R/I PIN" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "Reinsurer Name" "X(50)" "character" ? ? 4 ? ? ? no ? no no "48.6" yes no no "U" "" ""
     _FldNameList[3]   > ims.FACESS.CededPct
"FACESS.CededPct" ? ? "decimal" ? ? ? ? ? ? no ? no no "9.4" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE FACESS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_Confirm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Confirm MAIN-WIN
ON CHOOSE OF Bn_Confirm IN FRAME MAIN-FRAME /* Confirmed */
DO:
    RUN ConfirmCession.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Contacted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Contacted MAIN-WIN
ON CHOOSE OF Bn_Contacted IN FRAME MAIN-FRAME /* Contacted */
DO:
    RUN SetContact.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Covers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Covers MAIN-WIN
ON CHOOSE OF Bn_Covers IN FRAME MAIN-FRAME /* Reinsured Covers... */
DO:
    RUN ReinsuredCovers.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Notes MAIN-WIN
ON CHOOSE OF Bn_Notes IN FRAME MAIN-FRAME /* Notes... */
DO:
    RUN CessionNotes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Received
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Received MAIN-WIN
ON CHOOSE OF Bn_Received IN FRAME MAIN-FRAME /* Confirmation Received */
DO:
   RUN ConfReceived.
   IF RETURN-VALUE = "" THEN DO:
       RUN OVC-FACESS-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reject
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reject MAIN-WIN
ON CHOOSE OF Bn_Reject IN FRAME MAIN-FRAME /* Declined */
DO:
    RUN RejectCession.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-WIN
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:  
    RUN SaveRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Cede a New Company */
DO:
   ASSIGN P_Action = "Add"
          LC_Action = P_Action
          LL_Warnings = no
          LC_CoversList = "".
   DISABLE FACESS-BRW CESSIONS-BRW Bn_Reject Bn_Confirm Bn_Contacted
           B_Done B_Add B_Edit B_Help B_Reports
           LL_ShowDetails
      WITH FRAME MAIN-FRAME.

   ASSIGN EDIT-RECT:VISIBLE = yes
          LC_CaseStatus:VISIBLE = no
          LI_RIPIN = 0
          LD_CededPct = 0
          LD_ComRate = 0
          LD_ComAmt = 0
          LD_CededPrem = 0
          LC_CessionDetails = ""
          LC_RIName = ""
          LC_Status = ""
          LC_CessionDetails:VISIBLE = yes
          LC_CessionDetails:SENSITIVE = yes
          LC_CessionDetails:SCREEN-VALUE = LC_CessionDetails.
   DISPLAY LI_RIPIN  LD_CededPct  LD_ComRate 
           LC_RIName LD_CededPrem LD_ComAmt  LC_Status
      WITH FRAME MAIN-FRAME.
   ENABLE LI_RIPIN LD_CededPct 
          LD_CededPrem  WHEN LL_EditPrem AND (NOT LL_Standard OR LL_ExcessOfLoss)
          LD_ComRate
          B_Cancel   Btn_Save  Bn_Notes
     WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LI_RIPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID NO-LOCK NO-ERROR.   
   HIDE Bn_Covers IN FRAME MAIN-FRAME.
   DISABLE LI_RIPIN       LD_CededPct    LD_ComRate 
           LD_ContactDate LD_ContactName LD_CededPrem
           LD_ConfirmRef  LC_FaxRefer
           B_Cancel       Btn_Save
     WITH FRAME MAIN-FRAME.
   ENABLE  FACESS-BRW CESSIONS-BRW B_Done B_Help 
      WITH FRAME MAIN-FRAME.
   RUN ComputeRemaining.
   RUN SetButtons.
   APPLY "ENTRY" TO FACESS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete Cession */
DO:
    RUN DeleteCession.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:                
   DEF VAR i            AS INT  NO-UNDO.
   DEF VAR LL_FacobOK   AS LOG  NO-UNDO.

   IF P_ACTION <> "VIEW" THEN DO:
      IF LC_CaseStatus = "Totally Placed" AND
         AVAILABLE FACESS AND
         POLCOM.Status_Code <> "9" THEN DO:
/*
         FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Pol_SerNo = POLCOM.Pol_SerNo
                                AND MAIN-BUFFER.CSign = 0 NO-LOCK:
             
         END.
*/
         LL_WORK = no.
         MESSAGE "Facultative Cessions are Complete" SKIP(1)
                 "   Release Case for Issuance?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm Action"
          UPDATE LL_WORK.
         IF LL_WORK THEN DO:
            FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                               AND CESSION.Policy_No = POLCOM.Policy_No
                               AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo:
                LL_FacobOK = yes.
                DO i = 1 TO 3:
                   IF CESSION.FoSAR[i] > 0 AND
                      INDEX("23",CESSION.FoStatus[i]) > 0 THEN DO:
                      ASSIGN LL_FacobOK = no.
                      LEAVE.
                   END.
                END.                
                IF LL_FacobOK THEN DO:
                   ASSIGN CESSION.CessStatus = "9".    /* Proceed */
                END.
                ELSE DO:
                   MESSAGE "Sorry, but at least 1 FACOB " SKIP
                           "Cession is still Pending"
                      VIEW-AS ALERT-BOX INFORMATION.
                END.
            END.
            LC_FacLog = "FAC/CESS. COMPLETED - Case RELEASED for Issuance ".
         END.
         ELSE DO:
            LC_FacLog = "FAC/CESS. COMPLETED - Case NOT RELEASED for Issuance ".
         END.
      END.
      RUN SYSLOG IN DQ-LIB1 (LC_FacLog + LC_PolRef).
   END.
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit Cession */
DO:
   ASSIGN P_Action = "Edit"
          LC_Action = P_Action
          LL_Warnings = no.
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE FACESS THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "Please, Try again Later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   DISABLE FACESS-BRW CESSIONS-BRW Bn_Reject Bn_Confirm Bn_Contacted
           B_Done B_Edit B_Help B_Reports
           LL_ShowDetails
      WITH FRAME MAIN-FRAME.
   ASSIGN EDIT-RECT:VISIBLE = yes
          LC_CaseStatus:VISIBLE = no
          LD_RemainingPct = LD_RemainingPct + LD_CededPct
          LD_TotCededPct  = LD_TotCededPct  - LD_CededPct
          LC_CessionDetails:VISIBLE = yes
          LC_CessionDetails:SENSITIVE = yes
          LC_CessionDetails:SCREEN-VALUE = LC_CessionDetails.
   DISPLAY LD_TotCededPct
           LD_RemainingPct
           LC_CessionDetails 
           Bn_Covers  
      WITH FRAME MAIN-FRAME.
   ENABLE LI_RIPIN LD_CededPct 
          LD_CededPrem  WHEN LL_EditPrem OR LL_ExcessOfLoss /* AND LL_Different */ AND NOT LL_Standard
          LD_ComRate 
          B_Cancel Btn_Save Bn_Notes
          Bn_Covers  WHEN LL_Different
     WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LI_RIPIN.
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


&Scoped-define SELF-NAME B_Info
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Info MAIN-WIN
ON CHOOSE OF B_Info IN FRAME MAIN-FRAME /* Rules... */
DO:
   RUN ShowRules.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintFax.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CESSIONS-BRW
&Scoped-define SELF-NAME CESSIONS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSIONS-BRW MAIN-WIN
ON ENTRY OF CESSIONS-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Add:SENSITIVE        = no
          B_Edit:SENSITIVE       = no
          Bn_Confirm:SENSITIVE   = no
          Bn_Contacted:SENSITIVE = no
          Bn_Reject:SENSITIVE    = no
          B_Delete:SENSITIVE     = no
          B_Reports:SENSITIVE    = no.
   RUN OVC-CESSIONS-BRW.
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSIONS-BRW MAIN-WIN
ON VALUE-CHANGED OF CESSIONS-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-CESSIONS-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cFacCessionType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFacCessionType MAIN-WIN
ON VALUE-CHANGED OF cFacCessionType IN FRAME MAIN-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FACESS-BRW
&Scoped-define SELF-NAME FACESS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON DELETE-CHARACTER OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON ENTRY OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Cancel:VISIBLE     = no
          Btn_Save:VISIBLE     = no
          EDIT-Rect:VISIBLE    = no
          LC_USD:VISIBLE       = no
          LD_SumAtRisk:VISIBLE = no
          LC_Action = "View".
   RUN OVC-FACESS-BRW.
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON INSERT-MODE OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON RETURN OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON VALUE-CHANGED OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-FACESS-BRW.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_FaxRefer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FaxRefer MAIN-WIN
ON LEAVE OF LC_FaxRefer IN FRAME MAIN-FRAME /* Our Fax */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CededPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CededPct MAIN-WIN
ON LEAVE OF LD_CededPct IN FRAME MAIN-FRAME /* Ceded */
DO:
   DEF VAR LD_MainSARAmt  AS DEC  NO-UNDO.
   DEF VAR LD_MainSARUSD  AS DEC  NO-UNDO.
   DEF VAR LD_CededPrmUSD AS DEC  NO-UNDO.
   
   DEF VAR LD_UseNetPremium AS DEC  NO-UNDO.
   DEF VAR LD_UseSumAtRisk  AS DEC  NO-UNDO.

   ASSIGN {&SELF-NAME}.
   
   IF LD_CededPct < 0 OR
      LD_CededPct > Ld__Fac_Share /* OR 
      LD_CededPct > LD_RemainingPct  */ THEN DO:
      MESSAGE "Invalid Cession %" SKIP(1)
         ViEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   ASSIGN LD_CededPrem = 0
          LC_ClassList = ""
          LC_SARList   = ""
          LC_PremList  = ""
          LD_MainSARAmt = 0.

   FOR EACH B-CESSION WHERE B-CESSION.Product   = POLCOM.Product
                        AND B-CESSION.Policy_No = POLCOM.Policy_No
                        AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                        AND B-CESSION.PIN       = CESSION.PIN  
                        /* modified by cy on 9/06/2004 AND B-CESSION.CLASS_CODE = CESSION.CLASS_CODE */ NO-LOCK:
       /*modified by cy on 9/06/2004*/
       IF PRODUCT.ALProduct AND B-CESSION.CLASS_CODE <> CESSION.CLASS_CODE THEN NEXT.
       /**/
       ASSIGN LD_CededPrem = LD_CededPrem + ROUND(B-CESSION.NetPremium * LD_CededPct / 100, LI_CurDec)
              LC_ClassList = LC_ClassList + "," + B-CESSION.Class_Code
              LC_SARList   = LC_SARList   + "," + 
                             TRIM(STRING(ROUND(B-CESSION.Sum_at_Risk * LD_CededPct / 100, 0), ">>>>>>>>>>>9"))
              LC_PremList  = LC_PremList  + "," +
                             TRIM(STRING(ROUND(B-CESSION.NetPremium * LD_CededPct / 100, LI_CurDec) , ">>>>>>>>>>>9.99<")).
       IF LC_MainClass = B-CESSION.Class_Code THEN
          ASSIGN LD_MainSARAmt = ROUND(B-CESSION.Sum_at_Risk * LD_CededPct / 100, 0)
                 LD_MainSARUSD = ROUND((LD_MainSARAmt * LD_CYConvRate) + .049, 0).
   END.
   IF LI_RIPIN = GI_CoPIN AND
      LD_MainSARUSD > LD_MaxSelfCession THEN DO:
      MESSAGE "You've Exceeded the Facultative Self-Cession Threshold!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_ClassList      = SUBSTR(LC_ClassList,2)
          LC_SARList        = SUBSTR(LC_SARList,2)
          LC_PremList       = SUBSTR(LC_PremList,2)
          LD_CededPrmUSD    = ROUND((LD_CededPrem * LD_CYConvRate) + .049, 2)
          LD_OrgCededPrem   = LD_CededPrem
          LC_CessionDetails = "".

   IF LC_Action = "Edit" AND
      LI_OldPIN = LI_RIPIN AND
      LD_OldPrmPct = LD_CededPct AND
      LL_DifCededPrem THEN
      LD_CededPrem = LD_OldCededPrem.

   DO i = 1 TO NUM-ENTRIES(LC_ClassList):
      LC_CessionDetails = LC_CessionDetails + CRLF +
                          ENTRY(i, LC_ClassList) + ": " +
                          TRIM(STRING(DECIMAL(ENTRY(i, LC_SARList)),">>>,>>>,>>>,>>9")) + 
                          " (P: " + TRIM(STRING(DECIMAL(ENTRY(i, LC_PremList)),">>>,>>>,>>>,>>9.99<")) + ")".
   END.
   IF LD_CededPct = 0 THEN DO:
      ASSIGN LC_CessionDetails:SCREEN-VALUE = LC_FacDetails + CRLF +
                                              "- Ceding % to define by Reinsurer" + CRLF +
                                              LC_CessionDetails.
   END.
   ELSE DO:
      ASSIGN LC_CessionDetails:SCREEN-VALUE = LC_FacDetails + LC_CessionDetails.
   END.

   ASSIGN LD_ComAmt = ROUND(LD_CededPrem * LD_ComRate / 100, LI_CurDec).
   DISPLAY LD_CededPrem
           LD_ComAmt
      WITH FRAME MAIN-FRAME.

   ASSIGN LC_WORK = ""
          FACESS.OrgCededPrem:SCREEN-VALUE = TRIM(STRING(LD_OrgCededPrem,"->>>,>>>,>>>,>>9.99<")).
          
   IF LD_MaxSAR > 0 AND
      LD_MaxSAR < LD_CededPct THEN
      LC_Work = "- You are Exceeding Maximum % of SAR".

   IF LD_MaxCession > 0 AND
      LD_MaxCession < LD_MainSARUSD THEN
      LC_Work = LC_Work + CRLF + 
                (IF POLCOM.Cur_Code <> "02" 
                    THEN "- Ceded USD " + TRIM(STRING(LD_MainSARUSD,">>>,>>>,>>>,>>9")) + " is in "
                    ELSE "- In ") +
                "Excess of Max.Cession.".

   IF LD_MinPrem  > 0 AND
      LD_CededPct > 0 AND
      LD_MinPrem > LD_CededPrmUSD THEN
      LC_Work = LC_Work + CRLF +
                (IF POLCOM.Cur_Code <> "02" 
                    THEN "- Ceded Prem. USD " + TRIM(STRING(LD_CededPrmUSD,">>>,>>>,>>>,>>9"))
                    ELSE "- Ceded Premium") +
                " is < Minimum Premium.".

   IF LC_Work <> "" AND 
      NOT LL_Warnings THEN DO:
      ASSIGN LC_Work = "ATTENTION!" + CRLF + LC_Work
             LL_Warnings = yes.
      MESSAGE LC_Work SKIP(1)
              "This is Just a Warning" SKIP(1)
         VIEW-AS ALERT-BOX WARNING
        TITLE "Facultative Strategy Violation".
   END.
   IF LD_CededPrem:SENSITIVE THEN
      APPLY "ENTRY" TO LD_CededPrem.
   ELSE
      APPLY "ENTRY" TO LD_ComRate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CededPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CededPrem MAIN-WIN
ON LEAVE OF LD_CededPrem IN FRAME MAIN-FRAME /* Ceded Premium */
DO:
   ASSIGN LD_CededPrem
          LD_CededPremDif = LD_OrgCededPrem - LD_CededPrem
          LD_CededPremDev = Round(LD_CededPremDif * 100 / LD_OrgCededPrem,2).
   IF LD_CededPremDif = 0 THEN DO:
      LL_DifCededPrem = no.
      DISPLAY LL_DifCededPrem WITH FRAME MAIN-FRAME. 
      IF LL_SpcFacult OR 
         LL_ExcessOfLoss THEN DO:
         DISPLAY Bn_Covers WITH FRAME MAIN-FRAME. 
         ENABLE  Bn_Covers WITH FRAME MAIN-FRAME. 
      END.
      ELSE DO:
        HIDE Bn_Covers IN FRAME MAIN-FRAME.
      END.
      LC_CoversList = "*".
      RETURN.
   END.
   IF (LD_OrgCededPrem > 0 AND LD_CededPrem <= 0) OR
      (LD_OrgCededPrem < 0 AND LD_CededPrem >= 0) THEN DO:
      MESSAGE "Invalid Ceded Premium!" SKIP(1)
              "Must have same Sign as Issued Net Premium." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF NOT LL_Standard /* LL_Different */ THEN DO:
      IF ABSOLUTE(LD_CededPremDev) > LD_MaxPrmDev AND
         NOT LL_DiffCovers AND
         NOT LL_ExcessOfLoss THEN DO:
         MESSAGE "Ceded Premium Exceeded Maximum Deviation Threshold!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      IF LD_CededPrem <> LD_OldCededPrem AND
         NOT LL_ExcessOfLoss THEN DO:
         LL_Work = no.
         MESSAGE "ATTENTION!   You're Ceeding at a Different Premium" SKIP(1)
                 "Computed Cession:"    TRIM(STRING(LD_OrgCededPrem,"->>>,>>>,>>>,>>9.99<")) SKIP
                 "      Your Cession:"  TRIM(STRING(LD_CededPrem,"->>>,>>>,>>>,>>9.99<")) SKIP
                 "         Difference:" TRIM(STRING(LD_CededPremDif,"->>>,>>>,>>>,>>9.99<")) 
                       "(" + TRIM(STRING(LD_CededPremDev,"->>>>9.99%")) "of Cession)" SKIP(1)
                 "           Would you like to Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN DO:
            ASSIGN LD_CededPrem = LD_OrgCededPrem
                   LL_DifCededPrem = no.
            DISPLAY LD_CededPrem LL_DifCededPrem WITH FRAME MAIN-FRAME.
            RETURN NO-APPLY.
         END.
      END.
   END.
   LL_DifCededPrem = (LD_CededPrem <> LD_OrgCededPrem).
   DISPLAY LL_DifCededPrem Bn_Covers 
      WITH FRAME MAIN-FRAME. 
   ENABLE  Bn_Covers WITH FRAME MAIN-FRAME. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ComRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ComRate MAIN-WIN
ON ENTRY OF LD_ComRate IN FRAME MAIN-FRAME /* Com */
DO:
   Btn_Save:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ComRate MAIN-WIN
ON LEAVE OF LD_ComRate IN FRAME MAIN-FRAME /* Com */
DO:
   ASSIGN {&SELF-NAME}
          LD_ComAmt = ROUND(LD_CededPrem * LD_ComRate / 100, LI_CurDec).
   DISPLAY LD_ComAmt
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ConfirmRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ConfirmRef MAIN-WIN
ON LEAVE OF LD_ConfirmRef IN FRAME MAIN-FRAME /* Reference */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ContactDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ContactDate MAIN-WIN
ON LEAVE OF LD_ContactDate IN FRAME MAIN-FRAME /* Contact Date */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = ? OR
      {&SELF-NAME} > TODAY THEN DO:
      MESSAGE "Invalid Contact Date!".
      RETURN NO-APPLY.
   END.
   APPLY "ENTRY" TO LD_ContactName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ContactName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ContactName MAIN-WIN
ON LEAVE OF LD_ContactName IN FRAME MAIN-FRAME /* Contact Name */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_RIPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RIPIN MAIN-WIN
ON ENTRY OF LI_RIPIN IN FRAME MAIN-FRAME /* Reinsurer */
DO:
   /* HIDE Bn_Covers IN FRAME MAIN-FRAME. */
   ASSIGN LC_CessionDetails:SCREEN-VALUE = ""
          Btn_Save:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RIPIN MAIN-WIN
ON HELP OF LI_RIPIN IN FRAME MAIN-FRAME /* Reinsurer */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_RIName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\InsurCo.w (False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RIPIN MAIN-WIN
ON LEAVE OF LI_RIPIN IN FRAME MAIN-FRAME /* Reinsurer */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_RIName
   {incl\IfHelpGo.i}
   ASSIGN {&SELF-NAME}.
   FIND PERSONS WHERE PERSONS.PIN = LI_RIPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      ASSIGN LC_RIName:SCREEN-VALUE = "*** ERROR - PIN Not Found! ***".
      MESSAGE "PIN Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF PERSONS.Gender <> "I" THEN DO:
      ASSIGN LC_RIName:SCREEN-VALUE = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family.
      MESSAGE "Selected PIN is Not an Insurance Company!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_FacAccGL = (IF PERSONS.Nationality = LC_LocalNat
                            THEN LC_FacAccLoc
                            ELSE LC_FacAccIntl)
          LC_RIName:SCREEN-VALUE = PERSONS.FirstName
          LC_FacOvrride = "".
   FIND INSURCO WHERE INSURCO.PIN = LI_RIPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE INSURCO OR
     (AVAILABLE INSURCO AND 
      NOT INSURCO.Cede) THEN DO:
      IF LL_FacOverride THEN DO:
         LL_Work = no.
         MESSAGE "Ceding Facultative Business to this Carrier" SKIP
                 "      is Against Your Company's Strategy!"   SKIP(1)
                 " Would you like to Override the Company"   SKIP
                 "and Cede this Carrier? (I'll Report it)"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Facultative Business Rule Violation!"
          UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN NO-APPLY.
         ASSIGN LC_FacOvrride = "FAC. Cession Strategy OVERRULED by Ceding to Carrier: " +
                                TRIM(STRING(LI_RIPIN,">>>>>>>9")) + 
                                REPLACE(PERSONS.FirstName, ",", " ") + ".".
      END.
      ELSE DO:
         MESSAGE "Ceding this Carrier, on Facultative Basis" SKIP
                 "    is Against " CAPS(GC_CoDir) + "'s Strategy!"   SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
   END.
   /* Just in Case the Policy Holder happens to be a Risk Carrier, either
      in case of a Retro-Cession or even Direct Bisuness, we must disregard
      him from Facultative Placement */
   IF POLCOM.PIN = LI_RIPIN THEN DO:
      LC_Work = (IF POLCOM.Src_of_Bus = "1" THEN "Original Risk Carrier?"
                    ELSE "Policy Holder?").
      MESSAGE "Well, I am Somehow Confused!" SKIP(1)  
              "Do you Really Intend to CEDE BACK the Original Risk Carrier?" SKIP(1)
              "I'm Sorry, but I'll have to Disagree with you on this one!" SKIP(1)
              "AFAIK, this is not a good thing to do." SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Very Confusing...".
      IF NOT GL_Develop THEN RETURN NO-APPLY.
   END.
   FIND B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                   AND B-FACESS.CSerNo    = (POLCOM.Policy_Seq * 100)
                   AND B-FACESS.CSign     = 0
                   AND B-FACESS.PIN       = LI_RIPIN 
                   AND B-FACESS.INSPIN    = CESSION.PIN NO-LOCK NO-ERROR.
   IF AVAILABLE B-FACESS AND
      (LC_Action = "Add" OR
       (LC_Action = "Edit" AND
        FACESS-RECID <> RECID(B-FACESS))) THEN DO:
      MESSAGE "Reinsurer has already been Ceded" TRIM(STRING(B-FACESS.CededPct, ">>9.99%")) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   FIND FACULT WHERE FACULT.PIN        = LI_RIPIN 
                 AND FACULT.Class_Code = LC_MainClass NO-LOCK NO-ERROR.
   IF NOT AVAILABLE FACULT THEN DO:
      ASSIGN LD_MaxSAR     = 0
             LD_MaxCession = 0
             LD_MinPrem    = 0
             LC_WORK       = "No Facultative Strategy Found" + CRLF.
   END.
   ELSE DO:
      ASSIGN LD_ComRate    = (IF P_Action = "Add" 
                                 THEN FACULT.ComRate ELSE LD_ComRate)
             LD_MaxSAR     = FACULT.Max_SAR
             LD_MaxCession = FACULT.Max_Cession
             LD_MinPrem    = FACULT.Min_Premium
             LC_WORK       = "".
      IF LD_MaxSAR > 0
         THEN LC_WORK = LC_WORK + "Max. %SAR: " + TRIM(STRING(LD_MaxSAR,">>9")) + CRLF.
         ELSE LC_WORK = LC_WORK + "NO Maximum % of SAR" + CRLF.
      IF LD_MaxCession > 0
         THEN LC_WORK = LC_WORK + "Max. Cession/USD " + TRIM(STRING(LD_MaxCession,">>>,>>>,>>>,>>9")) + CRLF.
         ELSE LC_WORK = LC_WORK + "NO Maximum Cession." + CRLF.
      IF LD_MinPrem > 0
         THEN LC_WORK = LC_WORK + "Min. Premium/USD " + TRIM(STRING(LD_MinPrem,">>>,>>>,>>>,>>9")) + CRLF.
         ELSE LC_WORK = LC_WORK + "NO Minimum Premium" + CRLF.
   END.
   ASSIGN LC_FacDetails = LC_WORK
          LC_CessionDetails:SCREEN-VALUE = LC_WORK + CRLF + LC_CessionDetails.
   FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN = LI_RIPIN 
                         AND ACCOUNTS.Cur_Code = POLCOM.Cur_Code 
                         AND ACCOUNTS.GL_No = LC_FacAccGL
                         AND ACCOUNTS.Acc_Status = no NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCOUNTS THEN DO:
      MESSAGE "Reinsurer Carrier has NO ACTIVE Account" SKIP
              "in" LC_CurCode "under G/L:" STRING(LC_FacAccGL,"99-999-99.9") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF ACCOUNTS.Acc_Status THEN DO:
      MESSAGE "Reinsurer's Account in Policy C/Y is Stopped!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   DISPLAY LD_ComRate
      WITH FRAME MAIN-FRAME.
  &UNDEFINE      DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AckReceived
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AckReceived MAIN-WIN
ON VALUE-CHANGED OF LL_AckReceived IN FRAME MAIN-FRAME /* Received on: */
DO:
  {incl\NoChgTB.i}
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


&Scoped-define SELF-NAME LL_DifCededPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_DifCededPrem MAIN-WIN
ON VALUE-CHANGED OF LL_DifCededPrem IN FRAME MAIN-FRAME /* Different */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Different
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Different MAIN-WIN
ON VALUE-CHANGED OF LL_Different IN FRAME MAIN-FRAME /* Different */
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


&Scoped-define SELF-NAME LL_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Notes MAIN-WIN
ON VALUE-CHANGED OF LL_Notes IN FRAME MAIN-FRAME /* Notes */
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


&Scoped-define SELF-NAME LL_ShowDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowDetails MAIN-WIN
ON VALUE-CHANGED OF LL_ShowDetails IN FRAME MAIN-FRAME /* Cession Details */
DO:
   ASSIGN LL_ShowDetails.
   IF LL_ShowDetails THEN
      ASSIGN LC_CessionDetails:VISIBLE = yes
             LC_CessionDetails:SENSITIVE = yes
             LC_CessionDetails:SCREEN-VALUE = LC_CessionDetails
             LC_CessionDetails:TOOLTIP = "Cession Details" +
                                         (IF LL_Notes THEN " + Notes" ELSE "").
   ELSE
      ASSIGN LC_CessionDetails:VISIBLE = no
             LC_CessionDetails:SENSITIVE  = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Standard
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Standard MAIN-WIN
ON VALUE-CHANGED OF LL_Standard IN FRAME MAIN-FRAME /* Standard */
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


&Scoped-define SELF-NAME FACESS.OrgCededPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS.OrgCededPrem MAIN-WIN
ON LEAVE OF FACESS.OrgCededPrem IN FRAME MAIN-FRAME /* Premium */
DO:
   /* DISABLED CODE
   ASSIGN LD_CededPrem
          LD_CededPremDif = LD_OrgCededPrem - LD_CededPrem
          LD_CededPremDev = Round(LD_CededPremDif * 100 / LD_OrgCededPrem, 2).
   IF LD_CededPremDif = 0 THEN DO:
      HIDE Bn_Covers IN FRAME MAIN-FRAME. 
      LC_CoversList = "*".
      RETURN.
   END.
   LL_Work = no.
   MESSAGE "ATTENTION! You're Ceeding at at Different Premium" SKIP(1)
           "Computed Cession:"    TRIM(STRING(LD_OrgCededPrem,"->>>,>>>,>>>,>>9.99<")) SKIP
           "      Your Cession:"  TRIM(STRING(LD_CededPrem,"->>>,>>>,>>>,>>9.99<")) SKIP
           "         Difference:" TRIM(STRING(LD_CededPremDif,"->>>,>>>,>>>,>>9.99<")) 
                 "(" + TRIM(STRING(LD_CededPremDev,">>>>9.99%")) "of Cession)" SKIP(1)
           "           Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN DO:
      LD_CededPrem = LD_OrgCededPrem.
      DISPLAY LD_CededPrem WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   IF (LD_OrgCededPrem > 0 AND LD_CededPrem <= 0) OR
      (LD_OrgCededPrem < 0 AND LD_CededPrem >= 0) THEN DO:
      MESSAGE "Invalid Ceded Premium!" SKIP(1)
              "Must have same Sign as Issued Net Premium." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF ABSOLUTE(LD_CededPremDev) > LD_MaxPrmDev  THEN DO:
      MESSAGE "Ceded Premium Exceeded Maximum Deviation Threshold!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   DISPLAY Bn_Covers WITH FRAME MAIN-FRAME. 
   ENABLE  Bn_Covers WITH FRAME MAIN-FRAME. 
   */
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


&Scoped-define BROWSE-NAME CESSIONS-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BuildCessDetails MAIN-WIN 
PROCEDURE BuildCessDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
      ASSIGN FACESS-RECID      = RECID(FACESS)
             LC_CessionDetails = "".

      DO i = 1 TO NUM-ENTRIES(FACESS.ClassList):
         ASSIGN LC_CessionDetails = LC_CessionDetails + CRLF +
                             ENTRY(i, FACESS.ClassList) + " - SAR: " +
                             TRIM(STRING(DECIMAL(ENTRY(i, FACESS.SARList)),"zzz,zz,zzz,zzz")) + 
                             " P: " + TRIM(STRING(ABSOLUTE(DECIMAL(ENTRY(i, FACESS.PremList))),">>>,>>>,>>>,>>9.99<")) +
                             (IF FACESS.CededPrem < 0 THEN " REFUND." ELSE "").
      END.
      ASSIGN LC_CessionDetails = SUBSTR(LC_CessionDetails,3)
             LD_ComAmt         = ROUND(FACESS.CededPrem * FACESS.ComRate / 100, LI_CurDec).
      IF LD_CededPct = 0 THEN DO:
         IF FACESS.FCStatus = "4" THEN
            ASSIGN LC_CessionDetails = "- " + FACESS.ConfirmRef.
         ELSE
            ASSIGN LC_CessionDetails = "- Ceding % to define by Reinsurer".
      END.
      IF FACESS.FCStatus > "4" THEN
         ASSIGN LC_CessionDetails = LC_CessionDetails + CRLF +
                   "A/c Doc: " + FACESS.DocNo + 
                   " - Fixed Stp: " + TRIM(STRING(FACESS.FxdStp,"->>>,>>>,>>9.99<")).
      IF NOT LL_ExcessOfLoss THEN DO:
         IF FACESS.CoversList <> "" AND
            FACESS.CoversList <> "*" THEN DO:
            ASSIGN LC_SMAList = ENTRY(1, FACESS.CoversList, "|")
                   LC_CVRList = ENTRY(2, FACESS.CoversList, "|")
                   LC_SUMList = ENTRY(3, FACESS.CoversList, "|")
                   LD_XoLoss  = 0
                   LC_CessionDetails = LC_CessionDetails + CRLF + 
                                       "___________________C O V E R S___________________".
            IF NUM-ENTRIES(FACESS.CoversList,"|") > 3 THEN
               LD_XoLoss  = DECIMAL(ENTRY(4, FACESS.CoversList, "|")).
            IF LC_CvrList = "*" THEN DO:
               LC_CessionDetails = LC_CessionDetails + CRLF +
                                   "Covers and Sums at Risk: Same as Original Policy.".
            END.
            ELSE DO:
               DO i = 1 TO NUM-ENTRIES(LC_CVRList):
                  ASSIGN LC_CvrCode = ENTRY(i, LC_CVRList)
                         LD_CvrSI   = ROUND(DECIMAL(ENTRY(i, LC_SUMList)) * FACESS.CededPct / 100, 0).
                  FIND COVERAGE WHERE COVERAGE.Cover = LC_CvrCode NO-LOCK NO-ERROR.
                  LC_Work = "- " + (IF AVAILABLE COVERAGE THEN COVERAGE.Eng_Desc ELSE "***Cover Not Found ***").
                  LC_CessionDetails = LC_CessionDetails + CRLF + 
                                      (IF LENGTH(LC_Work) > 40 
                                          THEN (SUBSTR(LC_Work, 1, 37) + "...")
                                          ELSE TRIM(STRING(LC_Work, "X(40)"))) + ": " +
                                      TRIM(STRING(LD_CvrSI,">>>,>>>,>>>,>>9")) + " "  + LC_CurShort +
                                      " (" + TRIM(LC_CvrCode) + ")".
               END.
            END.
            IF LD_XoLoss > 0 THEN DO:
               LC_CessionDetails = LC_CessionDetails + CRLF + 
                                   "IN EXCESS OF: " +
                                   TRIM(STRING(LD_XoLoss,">>>,>>>,>>>,>>9")) + " " + LC_CurShort.
            END.
         END.
      END.
      ELSE DO:
         ASSIGN LC_CessionDetails = "____________ EXCESS OF LOSS CESSION ____________" + chr(10) +
                                    "R/I Carrier Order:" + ENTRY(5, FACESS.CoversList, "|")
                LI_Work = NUM-ENTRIES(FACESS.CoversList, "|").
         DO i = 6 TO LI_Work:
            ASSIGN LC_Work = ENTRY(i,FACESS.CoversList, "|")
                   LC_CessionDetails = LC_CessionDetails + CRLF + 
                                "Class: " + ENTRY(1,LC_Work) + 
                                    " Net Premium: " + TRIM(STRING(DECIMAL(ENTRY(2,LC_Work)),"->>>,>>>,>>9.99<")) + chr(10) +
                                " - In Excess of: " + TRIM(STRING(DECIMAL(ENTRY(3,LC_Work)),">>>,>>>,>>>,>>9")) + 
                                " with Max.Liability: " + TRIM(STRING(DECIMAL(ENTRY(4,LC_Work)),">>>,>>>,>>>,>>9")).
         END.
      END.
      IF FACESS.CessNotes <> "" THEN
         ASSIGN LC_CessionDetails = LC_CessionDetails + CRLF + 
                                    (IF LC_CessionDetails <> "" 
                                        THEN ("____________________N O T E S____________________" + CRLF)
                                        ELSE "") +
                                    FACESS.CessNotes.
      IF LC_CessionDetails BEGINS CRLF THEN
         LC_CessionDetails = SUBSTR(LC_CessionDetails,3).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CessionNotes MAIN-WIN 
PROCEDURE CessionNotes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Notes = FACESS.CessNotes.
    RUN util\InpEdit.w ("Facultative Cession Notes",
                        "Enter Notes about this particular Cession",
                        INPUT-OUTPUT LC_Notes,
                        INPUT-OUTPUT LL_Work).
    IF LL_Work THEN 
       LC_Notes = FACESS.CessNotes.
    IF LC_Action = "Edit" THEN DO:
       DO TRANSACTION:
          FACESS.CessNotes = LC_Notes.
       END.
       RUN BuildCessDetails.
       DISPLAY LC_CessionDetails WITH FRAME MAIN-FRAME.
    END.
    ELSE DO:
       IF LC_Action = "View" THEN DO:
          DO TRANSACTION:
             FIND CURRENT FACESS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE FACESS THEN DO:
                MESSAGE "Fac.Cession Record Locked by another user!" SKIP(1)
                        "Please try sometimes later." SKIP(1)
                   VIEW-AS ALERT-BOX INFORMATION.
             END.
             ELSE DO:
                FACESS.CessNotes = LC_Notes.
                RUN BuildCessDetails.
                DISPLAY LC_CessionDetails WITH FRAME MAIN-FRAME.
                FIND CURRENT FACESS NO-LOCK NO-ERROR.
             END.
          END.
          APPLY "ENTRY" TO FACESS-BRW.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckCessionPremium MAIN-WIN 
PROCEDURE CheckCessionPremium :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dTotalPrem      AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH B-CESSION WHERE B-CESSION.Product   = POLCOM.Product
                        AND B-CESSION.Policy_No = POLCOM.Policy_No
                        AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                        AND B-CESSION.PIN       = CESSION.PIN 
       /* modified by cy on 9/06/2004 AND B-CESSION.CLASS_CODE = CESSION.CLASS_CODE */
                        NO-LOCK:
       /*modified by cy on 9/06/2004*/
       IF PRODUCT.ALProduct AND B-CESSION.CLASS_CODE <> CESSION.CLASS_CODE THEN NEXT.
       /**/
       dTotalPrem = dTotalPrem + ROUND(B-CESSION.NetPremium * FACESS.CededPct / 100, LI_CurDec).
   END.

   IF FACESS.OrgCededPrem <> dTotalPrem THEN DO:
      MESSAGE "Cession Premium has Changed!" SKIP(1)
              "Please Edit Facultative Cession and Retry." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   IF FACESS.ComRate = 0 THEN DO:
      MESSAGE "Facultative Cession Commission Rate is NIL!" SKIP(1)
              "         This is just a Warning." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckExcessOfLoss MAIN-WIN 
PROCEDURE CheckExcessOfLoss :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_XofLossSAR  = 0
          LD_TotalSAR    = 0
          LD_TotalFacSAR = 0
          cFacCessionType = "P"
          LL_ExcessOfLoss = no.
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                      AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100)
                      AND CESSION.Rec_Sign  < "3"
                      AND CESSION.CessStatus <> "8" NO-LOCK:
       ASSIGN cFacCessionType = (IF (cFacCessionType = "X" OR CESSION.SpcFac) THEN "X" ELSE "P")
              LD_XofLossSAR   = LD_XofLossSAR  + CESSION.SpcFacSAR
              LD_TotalSAR     = LD_TotalSAR    + CESSION.Sum_at_Risk
              LD_TotalFacSAR  = LD_TotalFacSAR + CESSION.FacSAR.
   END.
   IF cFacCessionType = "X" THEN DO:
      LL_ExcessOfLoss = yes.
      IF LL_Standard THEN DO:
         ASSIGN LL_Standard   = no
                LL_DiffCovers = no
                LC_DefCovers  = ""
                LL_SpcFacult  = yes.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRemaining MAIN-WIN 
PROCEDURE ComputeRemaining :
/* -----------------------------------------------------------
  Purpose: Compute Remaining Cession.
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotCededPct = 0
          LL_WORK = yes.
   FOR EACH B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                       AND B-FACESS.CSign     = 0 
                       AND B-FACESS.FCStatus  <> "4" 
                       AND B-FACESS.INSPIN = CESSION.PIN NO-LOCK:  /* Not Rejected */
       LD_TotCededPct = LD_TotCededPct + B-FACESS.CededPct.
       IF B-FACESS.FCStatus < "3" THEN LL_WORK = no.
   END.
   ASSIGN LD_RemainingPct = Ld__Fac_Share - LD_TotCededPct.
   IF (NOT LL_WORK) OR 
      LD_RemainingPct <> 0 THEN
      ASSIGN LC_CaseStatus = "Pending"
             LC_CaseStatus:FGCOLOR = 12.
   ELSE
      ASSIGN LC_CaseStatus = "Totally Placed"
             LC_CaseStatus:FGCOLOR = 1.
   IF LD_RemainingPct >= 0 THEN 
      ASSIGN LD_RemainingPct:FGCOLOR = 12.
   ELSE
      ASSIGN LD_RemainingPct:FGCOLOR = 1.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmCession MAIN-WIN 
PROCEDURE ConfirmCession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    P_Action = "Confirm".
    FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                 EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
    IF NOT AVAILABLE FACESS THEN DO:
       MESSAGE "Record Locked by another User" SKIP
               "Please, Try again Later." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.

    DISABLE FACESS-BRW CESSIONS-BRW Bn_Reject Bn_Confirm Bn_Contacted
            B_Done B_Edit B_Help B_Reports
            LL_ShowDetails
       WITH FRAME MAIN-FRAME.

    ASSIGN EDIT-RECT:VISIBLE = yes
           LC_CaseStatus:VISIBLE = no
           LC_CessionDetails:VISIBLE = no.

    DISPLAY LD_ContactDate
            LD_ContactName
       WITH FRAME MAIN-FRAME.

    ENABLE LD_ConfirmRef
           B_Cancel   Btn_Save  Bn_Notes
      WITH FRAME MAIN-FRAME.
    APPLY "ENTRY" TO LD_ConfirmRef.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfReceived MAIN-WIN 
PROCEDURE ConfReceived :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_ConfDate = FACESS.AckDate.
   RUN util\InpDate.w ("Date Confirmation Received",
                       "Facultative Confirmation Received on...", "99/99/9999",
                       "Enter Date when you have Received Confirmation about your R/I Slip, Enter (?) if Not Yet Received",
                       INPUT-OUTPUT LD_ConfDate).
   IF LD_ConfDate <> ? AND
      (LD_ConfDate < FACESS.StatusDate OR
       LD_ConfDate > TODAY) THEN DO:
      MESSAGE "R/I Slip was Printed on" STRING(FACESS.StatusDate,"99/99/9999") SKIP(1)
              "- Invalid Reception Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE FACESS THEN DO:
      MESSAGE "Facultative Cession is Locked by another User" SKIP(1)
              "        Please try sometimes later" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   IF LD_ConfDate = ? THEN
      ASSIGN FACESS.AckReceived = no
             FACESS.AckDate = ?.
   ELSE
      ASSIGN FACESS.AckReceived = yes
             FACESS.AckDate = LD_ConfDate.
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteCession MAIN-WIN 
PROCEDURE DeleteCession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LL_Work = no.
    MESSAGE "Sure you want to Delete Cession?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Confirm Action..."
     UPDATE LL_WORK.
    IF NOT LL_WORK THEN RETURN "ERROR".
    DELETE-BLOCK:
    DO TRANSACTION
        ON ERROR UNDO DELETE-BLOCK, RETURN "ERROR"
        ON ENDKEY UNDO DELETE-BLOCK, RETURN "ERROR"
        ON STOP UNDO DELETE-BLOCK, RETURN "ERROR"
        ON QUIT UNDO DELETE-BLOCK, RETURN "ERROR":
        FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                     EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
        IF NOT AVAILABLE FACESS THEN DO:
           MESSAGE "Record Locked by another User" SKIP
                   "Please, Try again Later." SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
           UNDO DELETE-BLOCK, RETURN "ERROR".
        END.   
        LC_FacLog = "FAC/CESS. DELETED CESSION - PIN" + Trim(String(FACESS.PIN,">>>>>>9")) +
                    " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) + 
                    LC_PolRef.
        DELETE FACESS.
    END.
    RUN SYSLOG IN DQ-LIB1 (LC_FacLog).
    RUN ComputeRemaining.
    RUN OpenQuery.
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
  DISPLAY LL_Amendment LL_Renewal cFacCessionType LL_Standard LI_RIPIN LC_RIName 
          LL_Notes LL_ShowDetails LD_CededPct LD_ContactDate LD_CededPrem 
          LL_DifCededPrem LD_ContactName LD_ComRate LD_ComAmt LC_FaxRefer 
          LD_ConfirmRef LC_Status LC_CaseStatus LD_ConfDate LC_USD LD_SumAtRisk 
          LL_AckReceived LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName 
          LC_CurCode LD_XofLossSAR LC_FacHeader Ld__Fac_Share LD_TotCededPct 
          LD_RemainingPct 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FACESS THEN 
    DISPLAY FACESS.OrgCededPrem FACESS.C_Inception FACESS.C_Expiry 
          FACESS.StatusDate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Src_of_Bus POLCOM.Policy_No 
          POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal POLCOM.Inception 
          POLCOM.Expiry 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Src_of_Bus LL_Amendment 
         LL_Renewal cFacCessionType B_Info B_Edit B_Delete B_Help B_Done 
         LL_Standard FACESS-BRW CESSIONS-BRW Bn_Notes LL_Notes LL_ShowDetails 
         LL_DifCededPrem Btn_Save B_Reports B_Cancel LL_AckReceived 
         Bn_Contacted Bn_Confirm Bn_Reject 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCessionParam MAIN-WIN 
PROCEDURE GetCessionParam :
/*------------------------------------------------------------------------------
  Purpose: LL_Standard   - (N)on-Standard Cession means the user may Select Covers
           LL_DiffCovers - (Y/N) Whether Different Covers from the Insured Risk 
                           can Be Selected
           LC_DefCovers  - CSList of Default Covers that are used in Non-Standard
                           Cessions
------------------------------------------------------------------------------*/
DO:
   FIND B-PERSONS WHERE B-PERSONS.PIN = GI_CoPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PERSONS THEN RETURN "NO-COPIN".
   ASSIGN LC_LocalNat = B-PERSONS.Nationality
          LC_ProdCovers = "".
   FOR EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_No  = POLCOM.Str_No NO-LOCK:
       LC_ProdCovers = LC_ProdCovers + "," + PRODTMPL.Cover.
   END.
   LC_ProdCovers = SUBSTR(LC_ProdCovers,2).
   FIND CODES WHERE CODES.Tbl_Name = "_SPECIAL-FACULT"
                AND CODES.Code = POLCOM.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      ASSIGN LL_Standard   = yes 
             LL_DiffCovers = no
             LC_DefCovers  = ""
             LL_SpcFacult  = no.
   END.
   ELSE DO:
      ASSIGN LL_Standard   = (ENTRY(1,CODES.Eng_Short) = "N") 
             LL_DiffCovers = (ENTRY(2,CODES.Eng_Short) = "Y")
             LC_DefCovers  = CODES.Frn_Full
             LL_SpcFacult  = yes.
   END.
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
   OPEN QUERY FACESS-BRW
        FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                          AND FACESS.CSign     = 0 
                          AND FACESS.INSPIN = CESSION.PIN NO-LOCK,
            EACH PERSONS OF FACESS NO-LOCK.
   IF AVAILABLE FACESS THEN DO:
      GET FIRST FACESS-BRW.
      REPOSITION FACESS-BRW TO RECID RECID(FACESS) NO-ERROR.
   END.
   APPLY "ENTRY" TO FACESS-BRW.
   APPLY "VALUE-CHANGED" TO FACESS-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-CESSIONS-BRW MAIN-WIN 
PROCEDURE OVC-CESSIONS-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE CESSION 
       THEN ASSIGN LD_SumAtRisk = ROUND((CESSION.Sum_at_Risk * LD_CYConvRate) + .49, 0).
       ELSE ASSIGN LD_SumAtRisk = 0.

    ASSIGN LI_Insured = (IF AVAILABLE CESSION AND CESSION.PIN <> 0 THEN CESSION.PIN ELSE POLCOM.InsPIN).
    RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    DISPLAY LI_Insured LC_InsuredName WITH FRAME MAIN-FRAME.
    IF LI_Insured =  POLCOM.InsPIN THEN Ld__Fac_Share    = polcom.fac_share.
                                   ELSE Ld__Fac_Share    = polcom.fac_share2.
    RUN ComputeRemaining.
    IF POLCOM.Cur_Code <> "02" THEN        /* USD */
       DISPLAY LC_USD LD_SumAtRisk WITH FRAME MAIN-FRAME.
    RUN OPENQUERY.
    RUN OVC-FACESS-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-FACESS-BRW MAIN-WIN 
PROCEDURE OVC-FACESS-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i           AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    RUN SetButtons.
    IF AVAILABLE FACESS THEN DO:
       ASSIGN LI_RIPIN        = FACESS.PIN
              LD_CededPct     = FACESS.CededPct 
              LD_CededPrem    = FACESS.CededPrem 
              LD_ComRate      = FACESS.ComRate
              MAIN-REC        = RECID(FACESS)
              LD_ContactDate  = FACESS.ContactDate
              LC_FaxRefer     = FACESS.FaxRefer
              LD_ConfDate     = FACESS.AckDate 
              LL_AckReceived  = FACESS.AckReceived
              LD_ContactName  = FACESS.ContactName
              Bn_Received:SENSITIVE = (FACESS.FCStatus > "5")
              LD_ConfirmRef   = FACESS.ConfirmRef
              LL_DifCededPrem = (FACESS.CededPrem <> FACESS.OrgCededPrem) AND 
                                 FACESS.CededPrem <> 0 AND
                                 FACESS.OrgCededPrem <> 0
              LD_OrgCededPrem = FACESS.OrgCededPrem
              LC_Notes        = FACESS.CessNotes
              LL_Notes        = (FACESS.CessNotes <> "")
              LI_OldPIN       = FACESS.PIN
              LD_OldPrmPct    = FACESS.CededPct
              LD_OldCededPrem = LD_CededPrem
              LL_ShowDetails:SENSITIVE = yes
              LL_ShowDetails:TOOLTIP = "Show Cession Details" +
                                       (IF LL_Notes THEN " + Notes" ELSE "")
              LC_CoversList = (IF FACESS.CoversList = "*" THEN "" ELSE FACESS.CoversList)
              .
       IF NOT LL_Standard THEN DO:
          ASSIGN LL_Different = (LC_CoversList <> "")
                 LL_ShowDetails = (IF LL_Different THEN yes ELSE LL_ShowDetails).
          DISPLAY LL_Different LL_ShowDetails Bn_Covers WITH FRAME MAIN-FRAME.
          ENABLE  LL_Different WITH FRAME MAIN-FRAME.
          IF PX_Action <> "View" AND 
             Bn_Contacted:SENSITIVE THEN
             ENABLE Bn_Covers WITH FRAME MAIN-FRAME.
          ELSE
             DISABLE Bn_Covers WITH FRAME MAIN-FRAME.
       END.
       RUN lib\GetFull.p ("_FACULT-CESS-STATUS", FACESS.FCStatus, "0", no, OUTPUT LC_Status).
       RUN lib\GetPName.p (FACESS.PIN, no, OUTPUT LC_RIName).
       ASSIGN FACESS-RECID      = RECID(FACESS)
              LC_CessionDetails = "".
       RUN BuildCessDetails.
       DISPLAY LD__Fac_Share
               {&LIST-1} 
               LD_TotCededPct  WHEN LL_Proposal
               LD_RemainingPct WHEN LL_Proposal
               {&LIST-4}
               FACESS.OrgCededPrem FACESS.StatusDate LL_Notes
          WITH FRAME MAIN-FRAME.
       APPLY "VALUE-CHANGED" TO LL_ShowDetails.
    END.
    ELSE DO:
       HIDE LL_Different Bn_Covers IN FRAME MAIN-FRAME.
       ASSIGN B_Add:SENSITIVE           = (P_Action <> "VIEW") AND
                                          (INDEX("45", POLCOM.Status_Code) > 0 OR
                                           POLCOM.OldSystem)
              B_Edit:SENSITIVE          = no
              B_Delete:SENSITIVE        = no
              B_Reports:SENSITIVE       = no
              Bn_Contacted:SENSITIVE    = no
              Bn_Received:SENSITIVE     = no
              Bn_Received:VISIBLE       = no             
              Bn_Confirm:SENSITIVE      = no
              Bn_Reject:SENSITIVE       = no
              LL_ShowDetails:SENSITIVE  = no
              LC_CessionDetails         = ""
              LC_CessionDetails:VISIBLE = no
              LD_ComAmt                 = 0
              LI_RIPIN     = 0
              LD_CededPct  = 0
              LD_ComRate   = 0
              LC_RIName    = ""
              LD_CededPrem = 0
              LC_Status    = ""
              MAIN-REC     = ?.
       DISPLAY LI_RIPIN     LD_CededPct LD_ComRate LC_RIName
               LD_CededPrem LC_Status
          WITH FRAME MAIN-FRAME.
    END.
    IF NOT LL_Proposal THEN 
       HIDE {&LIST-6} IN FRAME MAIN-FRAME.
    DISPLAY Ld__Fac_Share
            LD_RemainingPct WHEN LL_Proposal
            LD_TotCededPct  WHEN LL_Proposal
            LC_CaseStatus
       WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintFax MAIN-WIN 
PROCEDURE PrintFax :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReinsuredCovers MAIN-WIN 
PROCEDURE ReinsuredCovers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Work = LC_CoversList.
    IF LL_ExcessOfLoss THEN DO:
       RUN help\XLFacCover.w (no, LI_RIPIN, POLCOM.Pol_SerNo, 
                              LD_CededPrem, LD_CededPct, LD_ComRate, LD_RemainingPct,
                              INPUT-OUTPUT LC_Work).
    END.
    ELSE DO:
       RUN help\FacCover.w (no, LI_RIPIN, POLCOM.Pol_SerNo, 
                            LL_DiffCovers, LC_DefCovers, LD_CededPct,
                            INPUT-OUTPUT LC_Work).
    END.
    ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
    IF PX_Action <> "View" THEN DO:
       IF LC_Work = "" THEN DO:
          IF LL_ExcessOfLoss THEN DO:
             MESSAGE "Invalid Excess of Loss Definition!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             LC_CoversList = "".
          END.
          ELSE DO:
             IF NUM-ENTRIES(LC_Work,"|") <> 4 THEN RETURN NO-APPLY.
             MESSAGE "No Cover, No Reinsurance!" SKIP(1)
                     "ALL Covers will be Selected." SKIP(1)
                VIEW-AS ALERT-BOX WARNING.
             LC_CoversList = "*|*|*|0".
          END.
       END.
       ELSE DO:
          LC_CoversList = LC_Work.
       END.
       IF LC_Action = "View" THEN DO:
          FIND FACESS WHERE RECID(FACESS) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF AVAILABLE FACESS THEN DO:
             FACESS.CoversList = (IF LC_CoversList = "*|*|*|0" THEN "*" ELSE LC_CoversList).
             FIND FACESS WHERE RECID(FACESS) = MAIN-REC NO-LOCK NO-ERROR.
             APPLY "ENTRY" TO FACESS-BRW.
          END.
          ELSE DO:
             MESSAGE "Facultative Cession is Locked by Another User" SKIP
                     "Please try sometimes later." SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
          END.
       END.
       ELSE DO:
          IF LC_Action = "Edit" THEN DO:
             RUN BuildCessDetails.
             DISPLAY LC_CessionDetails WITH FRAME MAIN-FRAME.
          END.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RejectCession MAIN-WIN 
PROCEDURE RejectCession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

    LL_Work = no.
    MESSAGE "Reinsurer Declined the Business?" SKIP
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Confirm Action..."
     UPDATE LL_WORK.
    IF NOT LL_WORK THEN RETURN NO-APPLY.
    FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                 EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
    IF NOT AVAILABLE FACESS THEN DO:
       MESSAGE "Record Locked by another User" SKIP
               "Please, Try again Later." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.   
    ASSIGN FACESS.FCStatus   = "4"            /* Rejected */
           FACESS.StatusDate = TODAY
           FACESS.ConfirmRef = "Declined " + TRIM(STRING(FACESS.CededPct,">>9.99%"))
           FACESS.CededPct   = 0
           FACESS.CededPrem  = 0
           FACESS.OrgCededPrem = 0
           FACESS.CoversList = ""
           LD_TotCededPct    = LD_TotCededPct - LD_CededPct
           LD_RemainingPct   = Ld__Fac_Share - LD_TotCededPct.
           LC_FacLog = "FAC/CESS. DECLINED by PIN" + Trim(String(FACESS.PIN,">>>>>>9")) +
                       " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) +
                       LC_PolRef.
    RUN SYSLOG IN DQ-LIB1 (LC_FacLog).
    FIND FACESS WHERE RECID(FACESS) = FACESS-RECID NO-LOCK NO-ERROR.
    ASSIGN LL_Work = FACESS-BRW:REFRESH().
    RUN ComputeRemaining.
    RUN OVC-FACESS-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord MAIN-WIN 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    CASE P_Action:
         WHEN  "Contact" THEN DO:
               IF LD_ContactDate = ? THEN DO:
                  MESSAGE "Contact Date is Mandatory" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO LD_ContactDate.
                  RETURN "ERROR".
               END.
               IF LD_ContactName = "" THEN DO:
                  MESSAGE "Contact Name is Mandatory" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO LD_ContactName.
                  RETURN "ERROR".
               END.
               IF LC_FaxRefer = "" THEN DO:
                  MESSAGE "Fax Reference is Mandatory" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO LC_FaxRefer.
                  RETURN "ERROR".
               END.
               ASSIGN FACESS.ContactDate = LD_ContactDate
                      FACESS.ContactName = LD_ContactName
                      FACESS.FaxRefer    = LC_FaxRefer
                      FACESS.FCStatus    = "2"            /* Waiting */
                      FACESS.CessNotes   = LC_Notes
                      FACESS.StatusDate  = TODAY
                      LC_FacLog = "FAC/CESS. CONTACTED PIN: " + Trim(String(FACESS.PIN,">>>>>>9")) +
                                  " Name: " + REPLACE(LD_ContactName,","," ") +
                                  " o/Fax: " + REPLACE(LC_FaxRefer,","," ") +
                                  " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) + 
                                  " o/Com: "  + TRIM(STRING(FACESS.ComRate,  ">>9.99%")).
          END.
         WHEN  "Confirm" THEN DO:
               IF LD_ConfirmRef = "" THEN DO:
                  MESSAGE "Confirmation Reference is Mandatory" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO LD_ConfirmRef.
                  RETURN "ERROR".
               END.
               ASSIGN FACESS.ConfirmRef  = LD_ConfirmRef
                      FACESS.FCStatus    = "3"            /* Confirmed */
                      FACESS.StatusDate  = TODAY
                      FACESS.CessNotes   = LC_Notes
                      LC_FacLog = "FAC/CESS.CONFIRMED w/PIN: " + Trim(String(FACESS.PIN,">>>>>>9")) +
                                  " Name: "  + REPLACE(LD_ContactName,","," ") +
                                  " o/Fax: " + REPLACE(LC_FaxRefer,","," ") +
                                  " w/Ref: " + REPLACE(LD_ConfirmRef,","," ") +
                                  " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) + 
                                  " o/Com: "  + TRIM(STRING(FACESS.ComRate,  ">>9.99%")).
          END.
         WHEN  "Add" OR WHEN "Edit" THEN DO:   
               FIND FIRST B-CESSION WHERE B-CESSION.Product   = POLCOM.Product
                                      AND B-CESSION.Policy_No = POLCOM.Policy_No
                                      AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                                      AND B-CESSION.PIN       = CESSION.PIN
                                      NO-LOCK NO-ERROR.
               IF NOT AVAILABLE B-CESSION THEN DO:
                  MESSAGE "Could Not Find R/I Cession(s)!" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO LI_RIPIN.
                  RETURN "ERROR".
               END.
               IF LI_RIPIN = 0 THEN DO:
                  MESSAGE "I need the Reinsurer PIN for a Start!" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO LI_RIPIN.
                  RETURN "ERROR".
               END.
               IF LD_CededPct > Ld__Fac_Share /* OR
                  LD_CededPct = 0 OR 
                  LD_CededPrem = 0 */ THEN DO:
                  MESSAGE "Invalid Cession % /Premium" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO LD_CededPct.
                  RETURN "ERROR".
               END.
               IF LD_CededPct > 0 AND
                  LD_ComRate = 0 THEN DO:
                  MESSAGE " Commission % is NIL!" SKIP(1)
                          "This is just a WARNING." SKIP(1)
                     VIEW-AS ALERT-BOX WARNING.
               END.

               IF LL_ExcessOfLoss AND
                  LC_CoversList = "" THEN DO:
                  MESSAGE "Missing Excess of Loss Specifications!" SKIP(1)
                          "Please press the Reinsured Covers..." SKIP
                          "Button to define Excess of Loss." SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO Bn_Covers.
                  RETURN "ERROR".
               END.

               IF P_Action = "Add" THEN DO:
                  CREATE FACESS.
                  ASSIGN FACESS.Pol_SerNo    = POLCOM.Pol_SerNo
                         FACESS.CSerNo       = (POLCOM.Policy_Seq * 100)
                         FACESS.CSign        = 0
                         FACESS.Class_Code   = LC_MainClass
                         FACESS-RECID        = RECID(FACESS).
               END.
               ASSIGN FACESS.PIN          = LI_RIPIN
                      FACESS.INSPIN       = B-CESSION.PIN
                      FACESS.C_Inception  = B-CESSION.C_Inception
                      FACESS.C_Expiry     = B-CESSION.C_Expiry
                      FACESS.CededPct     = LD_CededPct
                      FACESS.CededPrem    = LD_CededPrem
                      FACESS.OrgCededPrem = LD_OrgCededPrem
                      FACESS.ComRate      = LD_ComRate
                      FACESS.ClassList    = LC_ClassList
                      FACESS.PremList     = LC_PremList
                      FACESS.SARList      = LC_SARList
                      FACESS.FCStatus     = (IF FACESS.ContactName = ""
                                                THEN "0"   /* Suggested */
                                                ELSE "2")  /* Waiting */
                      FACESS.ConfirmRef   = ""
                      FACESS.StatusDate   = TODAY
                      FACESS.RejectAction = "0"
                      FACESS.CoversList   = LC_CoversList.
               HIDE Bn_Covers IN FRAME MAIN-FRAME.
          END.
    END CASE.
    FIND FACESS WHERE RECID(FACESS) = FACESS-RECID NO-LOCK NO-ERROR.   
    RUN SYSLOG IN DQ-LIB1 (LC_FacLog + LC_PolRef).

    IF P_Action = "Add" OR
       P_Action = "Edit" THEN DO:
       IF LL_DifCededPrem THEN DO:
          LC_Work = "SPECIAL FAC/CESS.CEDED to PIN: " + Trim(String(FACESS.PIN,">>>>>>9")) +
                    " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) + 
                    " o/Com: "  + TRIM(STRING(FACESS.ComRate,  ">>9.99%")) +
                    " Org.Prm: "  + TRIM(STRING(FACESS.OrgCededPrem, "->>>>>>>>>>>>9.99<")) +
                    " Ceded: "  + TRIM(STRING(FACESS.CededPrem, "->>>>>>>>>>>>9.99<")) + chr(10) + 
                    " Covers: "  + REPLACE(LC_CoversList, ",", "/") + chr(10) + 
                    LC_PolRef.
          RUN SYSLOG IN DQ-LIB1 (LC_Work).
          RUN DBSysLog IN DQ-LIB1 ("U/W", "Fac.Special", 62, LC_Work).
       END.

       IF LC_FacOvrride <> "" THEN DO:
          RUN SYSLOG IN DQ-LIB1 (LC_FacOvrride + LC_PolRef).
          LC_Work = LC_FacOvrride + LC_PolRef.
          RUN DBSysLog IN DQ-LIB1 ("U/W", "Fac.Violation", 69, LC_Work).
       END.
    END.

    ENABLE  FACESS-BRW CESSIONS-BRW B_Done B_Help
       WITH FRAME MAIN-FRAME.
    DISABLE LI_RIPIN       LD_CededPct    LD_ComRate 
            LD_ContactDate LD_ContactName LD_CededPrem
            LD_ConfirmRef  LC_FaxRefer
            B_Cancel       Btn_Save
      WITH FRAME MAIN-FRAME.
    IF P_Action = "Add" THEN DO:
       RUN OpenQuery.
    END.
    ELSE DO:
       LL_Work = FACESS-BRW:REFRESH().
    END.
    RUN ComputeRemaining.
    RUN SetButtons.
    APPLY "ENTRY" TO FACESS-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetButtons MAIN-WIN 
PROCEDURE SetButtons :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work             = (P_Action <> "VIEW") AND
                                (INDEX("45", POLCOM.Status_Code) > 0 OR 
                                 POLCOM.OldSystem)
          B_Add:SENSITIVE     = LL_WORK.
   IF AVAILABLE FACESS THEN DO:
      ASSIGN B_Edit:SENSITIVE       = LL_WORK AND (FACESS.FCStatus < "4") 
             Bn_Notes:VISIBLE       = (P_Action <> "VIEW")
             B_Delete:SENSITIVE     = LL_WORK AND (INDEX("014",FACESS.FCStatus) > 0)
             B_Reports:SENSITIVE    = LL_3UWMember OR GL_Develop
             Bn_Contacted:SENSITIVE = LL_WORK AND (FACESS.FCStatus < "3")
             Bn_Confirm:SENSITIVE   = LL_WORK AND (FACESS.FCStatus = "2")  /* Waiting */
                                              AND (FACESS.CededPct > 0) 
                                              AND (FACESS.CededPrem > 0)
                                              AND (FACESS.FaxRefer <> "")
             Bn_Reject:SENSITIVE    = LL_WORK AND (FACESS.FCStatus = "2"). /* Waiting */
   END.
   ELSE DO:
      ASSIGN B_Edit:SENSITIVE       = no
             Bn_Notes:VISIBLE       = no
             B_Delete:SENSITIVE     = no
             B_Reports:SENSITIVE    = no
             Bn_Contacted:SENSITIVE = no
             Bn_Confirm:SENSITIVE   = no
             Bn_Reject:SENSITIVE    = no.
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetContact MAIN-WIN 
PROCEDURE SetContact :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    RUN CheckCessionPremium.
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    P_Action = "Contact".
    FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                 EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
    IF NOT AVAILABLE FACESS THEN DO:
       MESSAGE "Record Locked by another User" SKIP
               "Please, Try again Later." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.
    IF FACESS.ContactName = "" THEN DO:
       ASSIGN LD_ContactDate = TODAY.
       FIND INSURCO WHERE INSURCO.PIN = FACESS.PIN NO-LOCK NO-ERROR.
       LD_ContactName = (IF AVAILABLE INSURCO THEN INSURCO.CoNotes ELSE "").
    END.
    DISABLE FACESS-BRW CESSIONS-BRW Bn_Reject Bn_Confirm Bn_Contacted
            B_Done B_Edit B_Help B_Reports
            LL_ShowDetails
       WITH FRAME MAIN-FRAME.

    ASSIGN EDIT-RECT:VISIBLE = yes
           LC_CaseStatus:VISIBLE = no
           LC_CessionDetails:VISIBLE = no.

    DISPLAY LD_ContactDate
            LD_ContactName LC_FaxRefer
       WITH FRAME MAIN-FRAME.

    ENABLE LD_ContactDate LD_ContactName LC_FaxRefer
           B_Cancel   Btn_Save  Bn_Notes
      WITH FRAME MAIN-FRAME.
    APPLY "ENTRY" TO LD_ContactName.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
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
    FIND PRODRI  WHERE PRODRI.Product  = POLCOM.Product
                   AND PRODRI.OrderNo  = 1 NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODRI  THEN RETURN "NO-PRODRI".
    RUN GetCessionParam.
    RUN CheckExcessOfLoss.
    ASSIGN LC_Product       = PRODUCT.Prod_Desc
           LC_MainClass     = PRODRI.Class_Code
           LI_PIN           = PERSONS.PIN
           LC_PINName       = {incl\FullName.i}
           LI_Insured       = POLCOM.InsPIN
           Ld__Fac_Share    = polcom.fac_share
           LC_InsuredName   = ""
           P_Action         = PX_Action
           LI_Work          = (POLCOM.Policy_Seq MODULO 100)
           LL_Renewal       = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
           LL_Proposal      = (POLCOM.Rec_Type = "0")
           LL_Amendment     = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
           LC_Work       = (IF LL_Proposal 
                               THEN (IF LL_Amendment 
                                        THEN "Policy Amendment" 
                                        ELSE (IF LL_Renewal 
                                                 THEN "Policy Renewal"
                                                 ELSE "New Business Proposal"))
                               ELSE (IF POLCOM.Rec_Type = "1"
                                        THEN "Most Recent Policy"
                                        ELSE "Policy History"))
           LD_CYDate      = (IF LL_Proposal THEN TODAY 
                                ELSE (IF POLCOM.Issued <> ? 
                                         THEN POLCOM.Issued
                                         ELSE POLCOM.Status_Date))
           LC_PolRef = " - Proposal# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  + 
                       " Policy# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                       "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                       " s/n " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).

    FIND FIRST CESSION WHERE CESSION.Product   = POLCOM.Product
                         AND CESSION.Policy_No = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                         AND CESSION.Rec_Sign = "0" NO-LOCK NO-ERROR.
    IF AVAILABLE CESSION AND CESSION.PIN <> 0 THEN ASSIGN LI_Insured = CESSION.PIN.
    IF LI_Insured =  POLCOM.InsPIN THEN Ld__Fac_Share    = polcom.fac_share.
                                   ELSE Ld__Fac_Share    = polcom.fac_share2.

    IF PRODUCT.Category = "M" AND 
       PRODUCT.Open_Cover THEN DO:
       ASSIGN LL_Amendment  = no
              LL_Renewal    = no
              LD_CYDate     = (IF LL_Proposal THEN TODAY ELSE POLCOM.Issued)
              POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
       IF POLCOM.Policy_Seq = 0 THEN
          LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "").
       ELSE
          LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9")).
    END.
    ASSIGN MAIN-WIN:TITLE = LC_Work + " - Facultative Cessions".
    
    RUN lib\GetParam.p ("_SYSTEM.INI", "_FAC-OVERRIDE", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN LC_Work = "yes".
     ASSIGN LL_FacOverride = (LC_Work = "yes").
    
    RUN lib\GetParam.p ("_SYSTEM.INI", "_FAC-PLAC-DIF-RATES", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN LC_Work = "no".
     ASSIGN LL_EditPrem  = (LC_Work = "yes")
            LD_MaxPrmDev = 0.
     IF LL_EditPrem THEN DO:
        RUN lib\GetParam.p ("_SYSTEM.INI", "RI-FAC-MAX-DEV", OUTPUT LC_Work).
         IF RETURN-VALUE = "" THEN LD_MaxPrmDev = DECIMAL(LC_Work).
     END.
     /* Limit above Option to Products having records under _DIF-FACULT */
     /* DISABLED for Now
     IF LL_EditPrem THEN DO:  /* Only if System Wide Parameter is True */
        FIND CODES WHERE CODES.Tbl_Name = "_DIF-FACULT"
                     AND CODES.Code     = PRODUCT.Product NO-LOCK NO-ERROR.
        IF NOT AVAILABLE CODES THEN DO:
           ASSIGN LL_EditPrem  = no
                  LD_MaxPrmDev = 0.
        END.
        ELSE DO:
           ASSIGN LD_MaxPrmDev = (IF CODES.Eng_Short <> ""
                                     THEN DECIMAL(CODES.Eng_Short)
                                     ELSE LD_MaxPrmDev).
        END.
     END.
     End of Disabled Code */
    
    /* MESSAGE "Edit Premium?" LL_EditPrem SKIP
            "Max. Dev. %"   LD_MaxPrmDev. */
    
    {insur\OldSysD.i PX_Action}
           
    RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,  OUTPUT LD_PolCurRate).
    RUN lib\GetCYRat.p (LD_CYDate, "02",             OUTPUT LD_USDCurRate).   
    
    IF POLCOM.Cur_Code = "02" THEN        /* USD */
       ASSIGN LD_CYConvRate = 1.
    ELSE
       ASSIGN LD_CYConvRate = LD_PolCurRate / LD_USDCurRate.
    
    IF LI_Insured = LI_PIN THEN
       LC_InsuredName = LC_PINName.
    ELSE DO:
       IF LI_Insured > 0 THEN
          RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    END.
    
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "NO-CY".
    ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
           LC_CurShort = ENTRY(2,LC_Work)
           LI_CurDec   = INTEGER(ENTRY(3,LC_Work))
           LD_MaxSelfCession = 0.
    
    RUN lib\GetParam.p ("_SYSTEM.INI", "RI-FAC-MBR-MAX", OUTPUT LC_Work).
    IF RETURN-VALUE = "" THEN 
       LD_MaxSelfCession = DECIMAL(LC_Work).
    
    RUN lib\GetGLAcc.p ({&CUR-ACCOUNTS}, {&FAC-CUR-ACC-LOC}, 
                        POLCOM.Cur_Code, OUTPUT LC_FacAccLoc).
     IF RETURN-VALUE = "ERROR" THEN RETURN "FAC-CUR-LOCAL".
    RUN lib\GetGLAcc.p ({&CUR-ACCOUNTS}, {&FAC-CUR-ACC-INTL}, 
                        POLCOM.Cur_Code, OUTPUT LC_FacAccIntl).
     IF RETURN-VALUE = "ERROR" THEN RETURN "FAC-CUR-INTL".
    
    RUN ComputeRemaining.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowRules MAIN-WIN 
PROCEDURE ShowRules :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO:
   MESSAGE "Product:" POLCOM.Product " - " LC_Product SKIP(1)
           "  - Allow Special Cession?" String(LL_SpcFacult,"yes/no") SKIP
           "  - Standard Cession?" String(LL_Standard,"yes/no") SKIP
           "  - Cede Different Covers?" String(LL_Different,"yes/no") SKIP
           "  - Default Covers:" LC_DefCovers SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Facultative Cessions Rule for:".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

