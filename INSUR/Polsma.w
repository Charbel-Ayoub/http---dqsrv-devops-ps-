&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolSMA.w
 Description: Policy Subject Matter Assured
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE TO-LIMITS-RATE   (XLD_PolCurRate / XLD_LimCurRate)
&SCOPED-DEFINE TO-POLICY-RATE   (XLD_LimCurRate / XLD_PolCurRate)
&SCOPED-DEFINE MAX-PER-SHIPMENT "CRGO1MX"
&SCOPED-DEFINE OPEN-COVER-TYPE  "CRGO0TY"
&SCOPED-DEFINE FOC-TOTAL-LIMIT  "CRGO2AS"
&SCOPED-DEFINE PageWidth        90

&SCOPED-DEFINE MODULE           POLSMA
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          InitialiseWindow
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

{incl\TM-InitX.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR LL_CanEdit    AS LOG  NO-UNDO.
 DEF SHARED VAR LL_1UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_2UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_3UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LI_UWLevel    AS INT  NO-UNDO.

 DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
 DEF PARAMETER BUFFER SYSENV  FOR SYSENV.
 DEF INPUT PARAMETER  P_Action    AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
 DEF SHARED TEMP-TABLE T-DOCDET  NO-UNDO LIKE DOCDET.
&ELSE
 DEF NEW SHARED VAR LL_CanEdit    AS LOG  INIT yes NO-UNDO.
 DEF NEW SHARED VAR LL_1UWMember  AS LOG  INIT yes NO-UNDO.
 DEF NEW SHARED VAR LL_2UWMember  AS LOG  INIT yes NO-UNDO.
 DEF NEW SHARED VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF NEW SHARED VAR LI_UWLevel    AS INT  INIT 2   NO-UNDO.
 DEF VAR ENTITY-RECID  AS RECID             NO-UNDO.
 DEF VAR P_Action      AS CHAR INIT "View"  NO-UNDO.
 FIND FIRST POLCOM WHERE /* POLCOM.rec_type = "0" 
                     and polcom.product  = "FAP" 
                     and polcom.policy_no = 58115 */
                     POLCOM.Pol_SerNo = 212815 NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
 FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
 FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
 ASSIGN LL_3UWMember = yes
        LL_2UWMember = no
        LL_1UWMember = no
        LI_UWLevel = 3.
        GL_Develop = yes.
 DEF NEW SHARED TEMP-TABLE T-DOCDET  NO-UNDO LIKE DOCDET.
&ENDIF

DEF BUFFER B-POLSMA   FOR POLSMA.
DEF BUFFER B-POLCOM   FOR POLCOM.

DEF VAR LC_Program     AS CHAR  NO-UNDO.
DEF VAR LC_Lang        AS CHAR  NO-UNDO.
DEF VAR LC_Action      AS CHAR  NO-UNDO.

DEF VAR LC_ShowAll     AS CHAR  INIT "Z" NO-UNDO.
DEF VAR LC_SMAList     AS CHAR  NO-UNDO.

DEF VAR POLCOM-RECID        AS RECID NO-UNDO.
DEF VAR MAIN-REC            AS RECID NO-UNDO.
DEF VAR SMARATES-REC        AS RECID NO-UNDO.
DEF VAR RATES-REC           AS RECID NO-UNDO.
DEF VAR LC_SelCover         AS CHAR  NO-UNDO.
DEF VAR LC_TmpFieldID       AS CHAR  NO-UNDO.
DEF VAR LL_Rates            AS LOG   INIT no NO-UNDO.
DEF VAR LC_ClassCode        AS CHAR  NO-UNDO.
DEF VAR LI_PathSeq          AS INT   NO-UNDO.
DEF VAR LI_PathAcc          AS INT   NO-UNDO.
DEF VAR LC_Browse           AS CHAR  NO-UNDO.
DEF VAR LD_OldSumIns        AS DEC   NO-UNDO.
DEF VAR LL_Accum            AS LOG   NO-UNDO.
DEF VAR LC_MainCOB          AS CHAR  NO-UNDO.
DEF VAR LC_MainRiskList     AS CHAR  NO-UNDO. 
DEF VAR LC_MainUwGrill      AS CHAR  NO-UNDO.
DEF VAR LI_QsPct            AS INT   NO-UNDO.
DEF VAR LI_RiskNo           AS INT   NO-UNDO.
DEF VAR LI_LoadedRisk       AS INT   NO-UNDO.
DEF VAR POLSMA-REC          AS RECID NO-UNDO.
DEF VAR POLSMA-LOADED-REC   AS RECID NO-UNDO.
DEF VAR LI_SMARowID         AS INT   NO-UNDO.
DEF VAR LC_RskHelpFile      AS CHAR  NO-UNDO.
DEF VAR LC_RiskData         AS CHAR  NO-UNDO.
DEF VAR LD_TotalPrem        AS DEC   NO-UNDO.
DEF VAR LC_Subject          AS CHAR  NO-UNDO.
DEF VAR LC_Selection        AS CHAR  NO-UNDO.
DEF VAR LI_NbrErr           AS INT   NO-UNDO.
DEF VAR LC_UWNotes          AS CHAR  NO-UNDO.
DEF VAR LC_CoversList       AS CHAR  NO-UNDO.
DEF VAR LC_GlobalCovers     AS CHAR  NO-UNDO.
DEF VAR LI_HelpColor        AS INT   INIT 4 NO-UNDO.
DEF VAR LL_SumChoose        AS LOG   NO-UNDO.
DEF VAR LL_CvrChoose        AS LOG   NO-UNDO.
DEF VAR LC_SMADetails       AS CHAR  NO-UNDO.
DEF VAR LC_PolSpclType      AS CHAR  NO-UNDO.
DEF NEW SHARED VAR LL_EditSubject      AS LOG   NO-UNDO.          

DEF VAR LL_Marine           AS LOG   NO-UNDO.
DEF VAR LL_OpenCover        AS LOG   NO-UNDO.
DEF VAR LL_Certificate      AS LOG   NO-UNDO.
DEF VAR LL_Updated          AS LOG   NO-UNDO.
DEF VAR LL_Recompute        AS LOG   NO-UNDO.
DEF VAR LL_ReBuildSMA       AS LOG   NO-UNDO.
DEF VAR LD_MaxShipment      AS DEC   NO-UNDO.
DEF VAR LL_OldCanEdit       AS LOG   NO-UNDO.

DEF VAR XLL_Proposal        AS LOG   NO-UNDO.
DEF VAR XLL_Amendment       AS LOG   NO-UNDO.
DEF VAR XLL_Renewal         AS LOG   NO-UNDO.
DEF VAR XLI_PolicyYear      AS INT   NO-UNDO.
DEF VAR XLD_CYDate          AS DATE  NO-UNDO.
DEF VAR XLC_Beneficiary     AS CHAR  NO-UNDO.
DEF VAR XLC_WordPol         AS CHAR  NO-UNDO.
DEF NEW SHARED VAR XLD_PolCurRate      AS DEC   NO-UNDO.
DEF NEW SHARED VAR XLD_LimCurRate      AS DEC   NO-UNDO.
DEF NEW SHARED VAR XLC_LimCurDesc      AS CHAR  NO-UNDO.

DEF NEW SHARED TEMP-TABLE SMATMP    LIKE SMATMP.
DEF NEW SHARED TEMP-TABLE SMARATES  LIKE SMARATES.
DEF NEW SHARED TEMP-TABLE SUMRATES  LIKE SMARATES.
DEF NEW SHARED TEMP-TABLE CVRRATES  LIKE SMARATES.
DEF NEW SHARED TEMP-TABLE RIPRATES  LIKE SMARATES.

DEF VAR LC_DedPerClaim      AS CHAR     NO-UNDO.  /* ", Deductible/Claim: " */
DEF VAR LC_DedEEClaim       AS CHAR     NO-UNDO.  /* " of E&E Claim" */
DEF VAR LC_DedofSumInsured  AS CHAR     NO-UNDO.  /* " of Sum Insured" */
DEF VAR LC_DedWithMinimum   AS CHAR     NO-UNDO.  /* ", with a Minimum of: "*/
DEF VAR LC_DedMinPerClaim   AS CHAR     NO-UNDO.  /* ", Minimum Deductible/Claim: " */
DEF VAR LC_DedwithDeductOn  AS CHAR     NO-UNDO.  /* " with Deductible on:" */
DEF VAR LC_DedTrailing      AS CHAR     NO-UNDO.  /* " (SNA) for each and every loss" */
DEF VAR LC_AddressHdr       AS CHAR     NO-UNDO.  /* "Address:" */
DEF VAR LC_PlotNo           AS CHAR     NO-UNDO.  /* "Plot no:" */
DEF VAR LC_HSubjectAssured  AS CHAR     NO-UNDO.  /* "I  - SUBJECT ASSURED:" */
DEF VAR LC_HCoverages       AS CHAR     NO-UNDO.  /* "II - COVERAGES:" */
DEF VAR LC_HAsPerGenCond    AS CHAR     NO-UNDO.  /* "as per General..." */
DEF VAR LC_HTotalSumatRisk  AS CHAR     NO-UNDO.  /* "     TOTAL SUM AT RISK:" */
DEF VAR LC_HGlobalSumatRisk AS CHAR     NO-UNDO.  /* "    POLICY SUM AT RISK:" */
DEF VAR LC_Address          AS CHAR     NO-UNDO. 
DEF VAR LC_Section          AS CHAR     NO-UNDO.
DEF VAR LL_SaveDocDet       AS LOG      NO-UNDO.
DEF VAR LI_SubSerNo         AS INT      NO-UNDO.
DEF VAR LC_SMADump          AS CHAR     /*NO-UNDO BY MC*/. 
DEF VAR LC_DocType          AS CHAR     NO-UNDO.
DEF VAR LI_RiskLoaded       AS INT      NO-UNDO.
DEF VAR LL_PrintSAR         AS LOG      NO-UNDO.
DEF VAR LC_CvrRef           AS CHAR     NO-UNDO.
DEF VAR LI_CurDec           AS INT      NO-UNDO.
DEF VAR LC_SMAPositions     AS CHAR     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DEBUG-FRAME
&Scoped-define BROWSE-NAME BROWSE-1

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SMARATES SMAFIELD SMATMP POLSMA

/* Definitions for BROWSE BROWSE-1                                      */
&Scoped-define FIELDS-IN-QUERY-BROWSE-1 SMARATES.FieldID SMARATES.Cover ~
SMARATES.CvrName SMARATES.SumIns SMARATES.Rate SMARATES.Premium ~
SMARATES.DedType SMARATES.DedPct SMARATES.DedMin SMARATES.AddToSI ~
SMARATES.Class_Code SMARATES.Path_Seq SMARATES.Path_Acc SMARATES.DefRate ~
SMARATES.DefaultRate SMARATES.DefDedType SMARATES.DefDedPct ~
SMARATES.DefDedMin 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BROWSE-1 
&Scoped-define QUERY-STRING-BROWSE-1 FOR EACH SMARATES NO-LOCK
&Scoped-define OPEN-QUERY-BROWSE-1 OPEN QUERY BROWSE-1 FOR EACH SMARATES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BROWSE-1 SMARATES
&Scoped-define FIRST-TABLE-IN-QUERY-BROWSE-1 SMARATES


/* Definitions for BROWSE BYCVR-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-BYCVR-BRW ~
(IF (SMARATES.FieldID <> LC_TmpFieldID) THEN ("") ELSE (" > ")) ~
SMAFIELD.EngLabel SMARATES.SumIns ~
(IF (SMARATES.Rate = 0) THEN ("") ELSE STRING(SMARATES.Rate,"zz9.999")) ~
SMARATES.Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BYCVR-BRW 
&Scoped-define QUERY-STRING-BYCVR-BRW FOR EACH SMARATES ~
      WHERE SMARATES.Cover = LC_SelCover  NO-LOCK, ~
      EACH SMAFIELD WHERE SMATMP.FieldID = SMAFIELD.FieldID NO-LOCK, ~
      EACH SMATMP WHERE TRUE /* Join to SMAFIELD incomplete */ NO-LOCK ~
    BY SMATMP.FieldOrder
&Scoped-define OPEN-QUERY-BYCVR-BRW OPEN QUERY BYCVR-BRW FOR EACH SMARATES ~
      WHERE SMARATES.Cover = LC_SelCover  NO-LOCK, ~
      EACH SMAFIELD WHERE SMATMP.FieldID = SMAFIELD.FieldID NO-LOCK, ~
      EACH SMATMP WHERE TRUE /* Join to SMAFIELD incomplete */ NO-LOCK ~
    BY SMATMP.FieldOrder.
&Scoped-define TABLES-IN-QUERY-BYCVR-BRW SMARATES SMAFIELD SMATMP
&Scoped-define FIRST-TABLE-IN-QUERY-BYCVR-BRW SMARATES
&Scoped-define SECOND-TABLE-IN-QUERY-BYCVR-BRW SMAFIELD
&Scoped-define THIRD-TABLE-IN-QUERY-BYCVR-BRW SMATMP


/* Definitions for BROWSE ITEM-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-ITEM-BRW SMATMP.FieldLabel ~
SMATMP.BrowseField 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ITEM-BRW 
&Scoped-define QUERY-STRING-ITEM-BRW FOR EACH SMATMP ~
      WHERE SMATMP.IsFilled <= LC_ShowAll ~
 AND SMATMP.HideItem = FALSE NO-LOCK, ~
      EACH SMAFIELD WHERE SMAFIELD.FieldID = SMATMP.FieldID NO-LOCK
&Scoped-define OPEN-QUERY-ITEM-BRW OPEN QUERY ITEM-BRW FOR EACH SMATMP ~
      WHERE SMATMP.IsFilled <= LC_ShowAll ~
 AND SMATMP.HideItem = FALSE NO-LOCK, ~
      EACH SMAFIELD WHERE SMAFIELD.FieldID = SMATMP.FieldID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ITEM-BRW SMATMP SMAFIELD
&Scoped-define FIRST-TABLE-IN-QUERY-ITEM-BRW SMATMP
&Scoped-define SECOND-TABLE-IN-QUERY-ITEM-BRW SMAFIELD


/* Definitions for BROWSE RATES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RATES-BRW SMARATES.CvrName SMARATES.SumIns ~
(IF (SMARATES.Rate = 0) THEN "" ELSE STRING(SMARATES.Rate,"zz9.999")) ~
SMARATES.Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RATES-BRW 
&Scoped-define QUERY-STRING-RATES-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = SMATMP.FieldID NO-LOCK
&Scoped-define OPEN-QUERY-RATES-BRW OPEN QUERY RATES-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = SMATMP.FieldID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RATES-BRW SMARATES
&Scoped-define FIRST-TABLE-IN-QUERY-RATES-BRW SMARATES


/* Definitions for BROWSE RICVR-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RICVR-BRW ~
(IF (SMARATES.AddToSI) THEN (" +") ELSE ("")) SMARATES.CvrName ~
(IF (SMARATES.Rate = 0) THEN ("") ELSE STRING(SMARATES.Rate,"zz9.999")) ~
SMARATES.SumIns SMARATES.Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RICVR-BRW 
&Scoped-define QUERY-STRING-RICVR-BRW FOR EACH SMARATES ~
      WHERE SMARATES.Cover = LC_SelCover  NO-LOCK
&Scoped-define OPEN-QUERY-RICVR-BRW OPEN QUERY RICVR-BRW FOR EACH SMARATES ~
      WHERE SMARATES.Cover = LC_SelCover  NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RICVR-BRW SMARATES
&Scoped-define FIRST-TABLE-IN-QUERY-RICVR-BRW SMARATES


/* Definitions for BROWSE RIPATH-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-RIPATH-BRW ~
(SMARATES.Class_Code +  "-"  +  STRING (SMARATES.Path_Seq,"999")  +  "."  +  STRING (SMARATES.Path_Acc,"9")) ~
SMARATES.CvrName SMARATES.SumIns SMARATES.Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RIPATH-BRW 
&Scoped-define QUERY-STRING-RIPATH-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = "$RIP" NO-LOCK
&Scoped-define OPEN-QUERY-RIPATH-BRW OPEN QUERY RIPATH-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = "$RIP" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RIPATH-BRW SMARATES
&Scoped-define FIRST-TABLE-IN-QUERY-RIPATH-BRW SMARATES


/* Definitions for BROWSE RISKS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RISKS-BRW ~
trim(string(POLSMA.SMA_No,">>9")) +  IF (POLSMA.SMA_No = LI_LoadedRisk) THEN (" <") ELSE ("") ~
POLSMA.Risk_No POLSMA.Loc_Code POLSMA.PlotNo POLSMA.TotalNet 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RISKS-BRW 
&Scoped-define QUERY-STRING-RISKS-BRW FOR EACH POLSMA ~
      WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK
&Scoped-define OPEN-QUERY-RISKS-BRW OPEN QUERY RISKS-BRW FOR EACH POLSMA ~
      WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RISKS-BRW POLSMA
&Scoped-define FIRST-TABLE-IN-QUERY-RISKS-BRW POLSMA


/* Definitions for FRAME DEBUG-FRAME                                    */

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-ITEM-BRW}~
    ~{&OPEN-QUERY-RISKS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS BROWSE-1 Btn_Done 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.Rec_Type LC_CurCode LI_PIN LC_PINName ~
POLCOM.Policy_No POLCOM.Inception POLCOM.Product LC_Product POLCOM.Proposal ~
POLCOM.Expiry LI_Insured LC_InsuredName 
&Scoped-define List-4 RISKS-BRW 
&Scoped-define List-5 LC_DedType LI_DedPct LI_MinDed 
&Scoped-define List-6 Bn_RiskDetails Bn_ShowHelp Bn_ReConstruct Bn_Clauses ~
LC_RisksHelp 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-CVR-Help 
       MENU-ITEM m_ChangeColor1 LABEL "Change &Color" .

DEFINE MENU POPUP-MENU-ITEM-BRW 
       MENU-ITEM m_EditItem     LABEL "&Edit u/w Item  [ Enter ]"
       MENU-ITEM m_DeleteItem   LABEL "&Delete Item Data [ Del ]"
       RULE
       MENU-ITEM m_ExpandItem   LABEL "E&xpand Item"  
       RULE
       MENU-ITEM m_SetRates     LABEL "Set Coverages &Rates ( Alt-R )"
       MENU-ITEM m_ShowSummary  LABEL "Show &Summary ( Alt-S )"
       MENU-ITEM m_ShowRI       LABEL "Show R/I &Cessions ( Alt-C )".

DEFINE MENU POPUP-MENU-LC_Editor 
       MENU-ITEM m_EditItem1    LABEL "Edit &Item"    .

DEFINE MENU POPUP-MENU-LC_RisksHelp 
       MENU-ITEM m_GotoTop      LABEL "Go to &Top"    
       MENU-ITEM m_GotoBottom   LABEL "Go to &Bottom" 
       RULE
       MENU-ITEM m_GoBack       LABEL "Help &Index"   
       MENU-ITEM m_ViewSubject  LABEL "&View Subject" 
       MENU-ITEM m_NextSection  LABEL "&Next Section" 
       MENU-ITEM m_PreviousSection LABEL "&Previous Section"
       RULE
       MENU-ITEM m_ChangeColor  LABEL "Change &Color" 
       MENU-ITEM m_PrintSubjectAssured LABEL "Print Subject Assured".

DEFINE MENU POPUP-MENU-RISKS-BRW 
       MENU-ITEM m_LoadRisk     LABEL "&Load Risk Data"
       RULE
       MENU-ITEM m_AddRisk      LABEL "&Add a New Risk"
       MENU-ITEM m_EditRisk     LABEL "&Edit Risk Data"
       MENU-ITEM m_DeleteRisk   LABEL "&Delete Risk"  
       RULE
       MENU-ITEM m_UndoChanges  LABEL "&Undo Changes" 
       MENU-ITEM m_ViewErrors   LABEL "&View Errors"  
       RULE
       MENU-ITEM m_SearchRisks  LABEL "&Search Risks" 
       MENU-ITEM m_SaveRisk     LABEL "Sa&ve Risk"    .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Done DEFAULT 
     LABEL "&Done":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Bn_Cancel 
     LABEL "Cancel":L 
     SIZE 11 BY 1.14 TOOLTIP "Cancel Changes"
     FONT 4.

DEFINE BUTTON Bn_Clauses 
     LABEL "Special Clauses" 
     SIZE 18 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_LoadRates 
     LABEL "Load Rates":L 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_LoadSMA 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U NO-FOCUS
     LABEL "Load Selected Risk Data":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON BN_Rates 
     LABEL "Set &Rates":L 
     SIZE 11.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ReConstruct 
     LABEL "Reconstruct" 
     SIZE 15 BY 1.14 TOOLTIP "Reconstruct Subject Matter Assured"
     FONT 4.

DEFINE BUTTON BN_RIPath 
     LABEL "R/I &Cessions":L 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_RiskDetails 
     LABEL "Risk Details" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Save 
     LABEL "&Save":L 
     SIZE 11 BY 1.14 TOOLTIP "Save Changes"
     FONT 4.

DEFINE BUTTON Bn_SaveRates 
     LABEL "Save Rates":L 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON BN_SaveSMA 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U NO-FOCUS
     LABEL "Save Risk":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_ShowHelp 
     LABEL "Show &Help" 
     SIZE 13.8 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Summary 
     LABEL "&Summary":L 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add a New Risk":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete Selected u/w Data Item":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit Selected u/w Data Item":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U NO-FOCUS
     LABEL "Report":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Search 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U NO-FOCUS
     LABEL "Search":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_SMADelete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U NO-FOCUS
     LABEL "Delete Selected Risk":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_SMAEdit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U NO-FOCUS
     LABEL "Edit Selected Risk Data":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Address and Risk Category"
     FONT 4.

DEFINE BUTTON B_Undo 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U NO-FOCUS
     LABEL "Undo Changes":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_ViewErrors 
     IMAGE-UP FILE "icons\cancl1_u":U
     IMAGE-DOWN FILE "icons\cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons\cancl1_h":U NO-FOCUS
     LABEL "View Errors (if any)":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE CVR-Desc AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 8000 SCROLLBAR-VERTICAL
     SIZE 89.4 BY 4.76 TOOLTIP "Global Coverage Desciprion"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE CVR-Help AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 49 BY 8.33 TOOLTIP "Read Why and How to Set Coverages Rates"
     BGCOLOR 15 FGCOLOR 7 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 65 BY 3.48
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RisksHelp AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 93.8 BY 16.67
     BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN 
     SIZE 11.8 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "Covers Summary" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.6 BY 1.24
     BGCOLOR 14 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 58 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Label AS CHARACTER FORMAT " X(60)":U 
      VIEW-AS TEXT 
     SIZE 60.4 BY .81 TOOLTIP "Item's Full Description"
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 58 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 58 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RiskDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Risk" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52 BY 1 TOOLTIP "Selected Subject Matter Assured Risk Category"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_CvrRate AS DECIMAL FORMAT ">>9.9999":U INITIAL 0 
     LABEL "Rate/mil" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CvrSI AS DECIMAL FORMAT ">>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Sum Insured/USD" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotPremium AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Total Ann.Net Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_DedPct AS INTEGER FORMAT ">9 %":U INITIAL 0 
     LABEL "% Sum Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Insured PIN"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_MinDed AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Minimum" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "P/holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_DedType AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "No Deductible", "0",
"%Claim", "1",
"%Sum Insured", "2"
     SIZE 17.6 BY 2.38 TOOLTIP "Select type of Deductible"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32 BY 1.57.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 58.4 BY 1.57.

DEFINE RECTANGLE RECT-69
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.4 BY 1.57.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.8 BY 2.05.

DEFINE RECTANGLE RECT-71
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 9.8 BY 1.24
     BGCOLOR 15 .

DEFINE VARIABLE LL_Advance AS LOGICAL INITIAL yes 
     LABEL "Auto Advance":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .62 TOOLTIP "Activate to Advance to Next Item when Editing"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.4 BY .67 TOOLTIP "Amendment?"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .67 TOOLTIP "Renewal?"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ShowAll AS LOGICAL INITIAL yes 
     LABEL "Show &All u/w Items":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .62 TOOLTIP "Activate to Show All Items"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SIOnly AS LOGICAL INITIAL no 
     LABEL "w/SI only":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.2 BY .62 TOOLTIP "Activate to Show Only Items with Sum Insured > 0"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SumShowAll AS LOGICAL INITIAL yes 
     LABEL "Sho&w All Covers":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY .71 TOOLTIP "Activate to Show All Coverages"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BROWSE-1 FOR 
      SMARATES SCROLLING.

DEFINE QUERY BYCVR-BRW FOR 
      SMARATES, 
      SMAFIELD, 
      SMATMP SCROLLING.

DEFINE QUERY ITEM-BRW FOR 
      SMATMP, 
      SMAFIELD SCROLLING.

DEFINE QUERY RATES-BRW FOR 
      SMARATES SCROLLING.

DEFINE QUERY RICVR-BRW FOR 
      SMARATES SCROLLING.

DEFINE QUERY RIPATH-BRW FOR 
      SMARATES SCROLLING.

DEFINE QUERY RISKS-BRW FOR 
      POLSMA SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BROWSE-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BROWSE-1 MAIN-WIN _STRUCTURED
  QUERY BROWSE-1 NO-LOCK DISPLAY
      SMARATES.FieldID FORMAT "X(7)":U COLUMN-FGCOLOR 4
      SMARATES.Cover FORMAT "X(12)":U COLUMN-FGCOLOR 4
      SMARATES.CvrName COLUMN-LABEL "Name" FORMAT "X(45)":U COLUMN-FONT 4
      SMARATES.SumIns FORMAT ">>>,>>>,>>>,>>9":U
      SMARATES.Rate FORMAT ">>9.999":U
      SMARATES.Premium FORMAT ">>>,>>>,>>9.999":U
      SMARATES.DedType COLUMN-LABEL "Ded" FORMAT "X(1)":U
      SMARATES.DedPct COLUMN-LABEL "%Clm" FORMAT ">>>":U
      SMARATES.DedMin COLUMN-LABEL "Min.Ded." FORMAT ">>>,>>>,>>>":U
      SMARATES.AddToSI COLUMN-LABEL " +SI" FORMAT "yes/":U COLUMN-FONT 4
      SMARATES.Class_Code FORMAT "X(3)":U COLUMN-FGCOLOR 3
      SMARATES.Path_Seq COLUMN-LABEL "Seq" FORMAT "999":U COLUMN-FGCOLOR 3
      SMARATES.Path_Acc COLUMN-LABEL "a/c" FORMAT "9":U COLUMN-FGCOLOR 3
      SMARATES.DefRate COLUMN-LABEL "Def." FORMAT "yes/":U COLUMN-FONT 4
      SMARATES.DefaultRate COLUMN-LABEL "Default Rate/Prm" FORMAT ">>>,>>>,>>9.999":U
      SMARATES.DefDedType COLUMN-LABEL "Def!Ded" FORMAT "X(1)":U
      SMARATES.DefDedPct COLUMN-LABEL "Def!%Clm" FORMAT ">>9 %":U
      SMARATES.DefDedMin COLUMN-LABEL "Default!Min.Ded." FORMAT ">>>,>>>,>>>":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 154 BY 22.24
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE BYCVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BYCVR-BRW MAIN-WIN _STRUCTURED
  QUERY BYCVR-BRW NO-LOCK DISPLAY
      (IF (SMARATES.FieldID <> LC_TmpFieldID) THEN ("") ELSE (" > ")) COLUMN-LABEL " R" FORMAT "X(3)":U
      SMAFIELD.EngLabel COLUMN-LABEL "Object Assured" FORMAT "X(40)":U
            WIDTH 41.2 COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      SMARATES.SumIns FORMAT ">>>,>>>,>>>,>>>":U
      (IF (SMARATES.Rate = 0) THEN ("") ELSE STRING(SMARATES.Rate,"zz9.999")) COLUMN-LABEL "Rate/mil" FORMAT "X(7)":U
      SMARATES.Premium FORMAT ">>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 92 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE ITEM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ITEM-BRW MAIN-WIN _STRUCTURED
  QUERY ITEM-BRW NO-LOCK DISPLAY
      SMATMP.FieldLabel COLUMN-LABEL " Risk# 1 Underwriting Items" FORMAT "X(35)":U
            COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      SMATMP.BrowseField FORMAT "X(18)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 58.4 BY 13
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE TOOLTIP "Underwriting Items".

DEFINE BROWSE RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RATES-BRW MAIN-WIN _STRUCTURED
  QUERY RATES-BRW NO-LOCK DISPLAY
      SMARATES.CvrName COLUMN-LABEL "Cover Name" FORMAT "X(47)":U
            WIDTH 45.2 COLUMN-FGCOLOR 4 COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      SMARATES.SumIns FORMAT ">>>,>>>,>>>,>>>":U
      (IF (SMARATES.Rate = 0) THEN "" ELSE STRING(SMARATES.Rate,"zz9.999")) COLUMN-LABEL "Rate/mil" FORMAT "X(7)":U
      SMARATES.Premium FORMAT ">>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 92.4 BY 6.14
         BGCOLOR 15 FGCOLOR 9 FONT 8.

DEFINE BROWSE RICVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RICVR-BRW MAIN-WIN _STRUCTURED
  QUERY RICVR-BRW NO-LOCK DISPLAY
      (IF (SMARATES.AddToSI) THEN (" +") ELSE ("")) COLUMN-LABEL " =" FORMAT "X(3)":U
            COLUMN-FGCOLOR 4
      SMARATES.CvrName COLUMN-LABEL "Coverage" FORMAT "X(40)":U
            COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (IF (SMARATES.Rate = 0) THEN ("") ELSE STRING(SMARATES.Rate,"zz9.999")) COLUMN-LABEL "Rate/mil" FORMAT "X(7)":U
            WIDTH 10
      SMARATES.SumIns FORMAT ">>>,>>>,>>>,>>>":U
      SMARATES.Premium FORMAT ">>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 92 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE RIPATH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RIPATH-BRW MAIN-WIN _STRUCTURED
  QUERY RIPATH-BRW NO-LOCK DISPLAY
      (SMARATES.Class_Code +  "-"  +  STRING (SMARATES.Path_Seq,"999")  +  "."  +  STRING (SMARATES.Path_Acc,"9")) COLUMN-LABEL "R/I Path" FORMAT "X(13)":U
            COLUMN-FGCOLOR 4
      SMARATES.CvrName COLUMN-LABEL "R/I Path" FORMAT "X(42)":U
            WIDTH 40.4 COLUMN-FONT 4
      SMARATES.SumIns FORMAT ">>>,>>>,>>>,>>>":U
      SMARATES.Premium FORMAT ">>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 91.6 BY 6.14
         FGCOLOR 1 FONT 8.

DEFINE BROWSE RISKS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RISKS-BRW MAIN-WIN _STRUCTURED
  QUERY RISKS-BRW DISPLAY
      trim(string(POLSMA.SMA_No,">>9")) + 
IF (POLSMA.SMA_No = LI_LoadedRisk) THEN (" <") ELSE ("") COLUMN-LABEL "Risk #" FORMAT "X(5)":U
            COLUMN-FGCOLOR 4
      POLSMA.Risk_No COLUMN-LABEL "RisKtg" FORMAT ">>>>>":U
      POLSMA.Loc_Code FORMAT "X(9)":U
      POLSMA.PlotNo COLUMN-LABEL "P l o t  #" FORMAT "X(9)":U
      POLSMA.TotalNet FORMAT ">>>,>>>,>>>,>>9.99<":U WIDTH 18.4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 58.4 BY 4.38
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE TOOLTIP "Subject Matter Assureds".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DEBUG-FRAME
     BROWSE-1 AT ROW 1.19 COL 1.4
     Btn_Done AT ROW 23.62 COL 71.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.4 ROW 1
         SIZE 154.8 BY 24.05
         FONT 8
         DEFAULT-BUTTON Btn_Done.

DEFINE FRAME MAIN-FRAME
     B_Reports AT ROW 3.95 COL 136.6 HELP
          "Print Components"
     POLCOM.Rec_Type AT ROW 1.14 COL 84.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.6 BY 3.19 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     LL_Amendment AT ROW 2.52 COL 108.2 HELP
          "Amendment?"
     POLCOM.OldSystem AT ROW 2.62 COL 140.2
          VIEW-AS TOGGLE-BOX
          SIZE 14.6 BY .67 TOOLTIP "Checked if Record comes from Old System"
          FGCOLOR 3 FONT 4
     LL_Renewal AT ROW 3.24 COL 108.2 HELP
          "Renewal?"
     LL_ShowAll AT ROW 3.71 COL 1.8 HELP
          "Select to Show All Items"
     LL_SIOnly AT ROW 3.95 COL 62 HELP
          "Select to Show Only Items with Sum Insured"
     B_Edit AT ROW 3.95 COL 123.8 HELP
          "Modify Selected Cover"
     B_Delete AT ROW 3.95 COL 129.6 HELP
          "Remove Selected Item Data"
     B_Help AT ROW 3.95 COL 142.6 HELP
          "Get Help"
     B_Done AT ROW 3.95 COL 148.6 HELP
          "Done"
     ITEM-BRW AT ROW 4.48 COL 2 HELP
          "Policy Item & Press [Enter] to edit"
     LL_Advance AT ROW 4.71 COL 62 HELP
          "Select to Advance to Next Item After Editing."
     LC_CurCode AT ROW 5.67 COL 125 COLON-ALIGNED
     BN_RIPath AT ROW 5.67 COL 139.8 HELP
          "List Reinsurance Cessions"
     LC_Editor AT ROW 6.71 COL 61.2 HELP
          "Item Value" NO-LABEL
     Bn_RiskDetails AT ROW 6.91 COL 61.2 HELP
          "Display Risk Details"
     Bn_ShowHelp AT ROW 6.91 COL 77.2 HELP
          "Show Screen Help"
     Bn_ReConstruct AT ROW 6.91 COL 92 HELP
          "Edit Special Clauses, Conditions and Exclusions"
     Bn_Clauses AT ROW 6.91 COL 108 HELP
          "Edit Special Clauses, Conditions and Exclusions"
     BN_Rates AT ROW 6.91 COL 127 HELP
          "Set Coverages Sum Insureds, Rates/Premiums"
     BN_Summary AT ROW 6.91 COL 139.8 HELP
          "Show Summary per Coverage"
     LC_RisksHelp AT ROW 8.14 COL 61 NO-LABEL
     LL_SumShowAll AT ROW 8.14 COL 127 HELP
          "Select to Show All Coverages"
     Bn_LoadRates AT ROW 8.91 COL 61.2 HELP
          "Load Rates from Product Rates List"
     Bn_SaveRates AT ROW 8.91 COL 77.2 HELP
          "Save Rates to Product Rates List"
     LC_Header AT ROW 8.95 COL 125 COLON-ALIGNED NO-LABEL
     LD_TotPremium AT ROW 9.14 COL 102.4 COLON-ALIGNED
     RATES-BRW AT ROW 10.29 COL 61.2 HELP
          "Rates Browse"
     RIPATH-BRW AT ROW 10.29 COL 62 HELP
          "Reinsurance Cessions"
     RICVR-BRW AT ROW 16.57 COL 61.6 HELP
          "Coverages by R/I Path"
     BYCVR-BRW AT ROW 16.57 COL 61.6 HELP
          "Object Assured by Cover"
     Bn_LoadSMA AT ROW 17.76 COL 12.8 HELP
          "Load Selected Subject Matter Assured Data"
     LD_CvrSI AT ROW 16.57 COL 85.2 COLON-ALIGNED HELP
          "Enter Coverage Sum Insured" AUTO-RETURN 
     CVR-Help AT ROW 16.57 COL 104.6 NO-LABEL
     LD_CvrRate AT ROW 16.57 COL 131.6 COLON-ALIGNED HELP
          "Enter Coverage Rate/mil" AUTO-RETURN 
     CVR-Desc AT ROW 17.67 COL 64.2 NO-LABEL
     B_Add AT ROW 17.76 COL 18.8 HELP
          "Add a New Subject Matter Assured"
     RISKS-BRW AT ROW 19.33 COL 2 HELP
          "Subject Matter Assured(s)"
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 155 BY 24.05
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_DedType AT ROW 22.48 COL 64.2 HELP
          "Select Deductible Type" NO-LABEL
     LI_DedPct AT ROW 22.48 COL 98.2 COLON-ALIGNED HELP
          "Deductible as a % of Claim" DEBLANK  AUTO-RETURN 
     LI_MinDed AT ROW 22.48 COL 119 COLON-ALIGNED HELP
          "Enter Minimum Deductible Amount" AUTO-RETURN 
     B_SMAEdit AT ROW 17.76 COL 24.8 HELP
          "Edit Risk Address and Category"
     Bn_Save AT ROW 22.52 COL 142.6 HELP
          "Save data"
     Bn_Cancel AT ROW 23.71 COL 142.6 HELP
          "Cancel"
     LC_RiskDesc AT ROW 23.86 COL 2.4
     B_SMADelete AT ROW 17.76 COL 30.6 HELP
          "Delete Selected Subject Matter Assured"
     B_Undo AT ROW 17.76 COL 36.4 HELP
          "Undo Changes and Restore Old Data"
     B_ViewErrors AT ROW 17.76 COL 42.2 HELP
          "View Errors (if any)"
     B_Search AT ROW 17.76 COL 48 HELP
          "Search for a Subject Matter Assured by Address"
     BN_SaveSMA AT ROW 17.76 COL 53.8 HELP
          "Save Selected Subject Matter Assured Data"
     LI_PIN AT ROW 1.14 COL 10.2 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 25.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 106.2 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Policy_Seq AT ROW 1.14 COL 119.4 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 7 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Inception AT ROW 1.14 COL 138.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception date"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Product AT ROW 1.81 COL 10.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_Product AT ROW 1.81 COL 25.8 NO-LABEL
     POLCOM.Proposal AT ROW 1.81 COL 106.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Expiry AT ROW 1.81 COL 138.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry date"
          BGCOLOR 15 FGCOLOR 1 
     LI_Insured AT ROW 2.48 COL 10.2 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 25.8 NO-LABEL
     LC_Label AT ROW 5.76 COL 59.2 COLON-ALIGNED NO-LABEL
     RECT-67 AT ROW 3.81 COL 122.8
     RECT-68 AT ROW 17.62 COL 2
     RECT-70 AT ROW 3.52 COL 61.2
     RECT-71 AT ROW 17.81 COL 2.8
     RECT-69 AT ROW 3.81 COL 122.8
     " Options" VIEW-AS TEXT
          SIZE 8.6 BY .62 AT ROW 3.19 COL 62
          FONT 4
     "(+) Expandable Items." VIEW-AS TEXT
          SIZE 20.6 BY .67 TOOLTIP "Double-Click on Items with (+) to Expand them" AT ROW 24.19 COL 83.6
          FGCOLOR 4 FONT 4
     "(*) Globally defined Cover" VIEW-AS TEXT
          SIZE 24.2 BY .67 AT ROW 24.19 COL 117.2
          FGCOLOR 4 FONT 4
     "Ris&ks" VIEW-AS TEXT
          SIZE 8 BY .91 TOOLTIP "Press (Alt-K)  anywhere to Select the Risks Browse" AT ROW 17.95 COL 3.8
          BGCOLOR 15 FGCOLOR 12 FONT 23
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 155 BY 24.05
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
         TITLE              = "Policy Subject Matter Assured"
         COLUMN             = 2.8
         ROW                = 1.81
         HEIGHT             = 24.1
         WIDTH              = 155.2
         MAX-HEIGHT         = 32.1
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 32.1
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = yes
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
/* SETTINGS FOR FRAME DEBUG-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB BROWSE-1 1 DEBUG-FRAME */
ASSIGN 
       FRAME DEBUG-FRAME:HIDDEN           = TRUE.

ASSIGN 
       BROWSE-1:NUM-LOCKED-COLUMNS IN FRAME DEBUG-FRAME     = 3.

/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB ITEM-BRW B_Done MAIN-FRAME */
/* BROWSE-TAB RATES-BRW LD_TotPremium MAIN-FRAME */
/* BROWSE-TAB RIPATH-BRW RATES-BRW MAIN-FRAME */
/* BROWSE-TAB RICVR-BRW RIPATH-BRW MAIN-FRAME */
/* BROWSE-TAB BYCVR-BRW RICVR-BRW MAIN-FRAME */
/* BROWSE-TAB RISKS-BRW B_Add MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Clauses IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       Bn_Clauses:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_LoadRates IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_LoadRates:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_ReConstruct IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       Bn_ReConstruct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_RiskDetails IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       Bn_RiskDetails:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_SaveRates IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SaveRates:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_ShowHelp IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       Bn_ShowHelp:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE BYCVR-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       BYCVR-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLSMA-MAIN".

/* SETTINGS FOR EDITOR CVR-Desc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CVR-Desc:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       CVR-Desc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR CVR-Help IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CVR-Help:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       CVR-Help:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-CVR-Help:HANDLE
       CVR-Help:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       ITEM-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-ITEM-BRW:HANDLE.

/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET LC_DedType IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LC_DedType:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR LC_Editor IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Editor:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_Editor:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-LC_Editor:HANDLE
       LC_Editor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Header IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Header:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Label IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Label:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_RiskDesc IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR EDITOR LC_RisksHelp IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_RisksHelp:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_RisksHelp:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-LC_RisksHelp:HANDLE
       LC_RisksHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LD_CvrRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CvrRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_CvrSI IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CvrSI:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_TotPremium IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_TotPremium:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_DedPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LI_DedPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_MinDed IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LI_MinDed:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_SIOnly IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       LL_SIOnly:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_SumShowAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LL_SumShowAll:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR BROWSE RATES-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RATES-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-68 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-69 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-71 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET POLCOM.Rec_Type IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BROWSE RICVR-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RICVR-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR BROWSE RIPATH-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RIPATH-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR BROWSE RISKS-BRW IN FRAME MAIN-FRAME
   4                                                                    */
ASSIGN 
       RISKS-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-RISKS-BRW:HANDLE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BROWSE-1
/* Query rebuild information for BROWSE BROWSE-1
     _TblList          = "ims.SMARATES"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.SMARATES.FieldID
"SMARATES.FieldID" ? ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SMARATES.Cover
"SMARATES.Cover" ? "X(12)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.SMARATES.CvrName
"SMARATES.CvrName" "Name" "X(45)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.SMARATES.SumIns
     _FldNameList[5]   = ims.SMARATES.Rate
     _FldNameList[6]   > ims.SMARATES.Premium
"SMARATES.Premium" ? ">>>,>>>,>>9.999" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.SMARATES.DedType
"SMARATES.DedType" "Ded" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.SMARATES.DedPct
"SMARATES.DedPct" "%Clm" ">>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.SMARATES.DedMin
"SMARATES.DedMin" "Min.Ded." ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.SMARATES.AddToSI
"SMARATES.AddToSI" " +SI" "yes/" "logical" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.SMARATES.Class_Code
"SMARATES.Class_Code" ? ? "character" ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > ims.SMARATES.Path_Seq
"SMARATES.Path_Seq" "Seq" ? "integer" ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > ims.SMARATES.Path_Acc
"SMARATES.Path_Acc" "a/c" ? "integer" ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[14]   > ims.SMARATES.DefRate
"SMARATES.DefRate" "Def." "yes/" "logical" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[15]   > ims.SMARATES.DefaultRate
"SMARATES.DefaultRate" "Default Rate/Prm" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[16]   > ims.SMARATES.DefDedType
"SMARATES.DefDedType" "Def!Ded" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[17]   > ims.SMARATES.DefDedPct
"SMARATES.DefDedPct" "Def!%Clm" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[18]   > ims.SMARATES.DefDedMin
"SMARATES.DefDedMin" "Default!Min.Ded." ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE BROWSE-1 */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BYCVR-BRW
/* Query rebuild information for BROWSE BYCVR-BRW
     _TblList          = "ims.SMARATES,ims.SMAFIELD WHERE ims.SMARATES ...,ims.SMATMP WHERE ims.SMAFIELD ..."
     _Options          = "NO-LOCK"
     _OrdList          = "sna.SMATMP.FieldOrder|yes"
     _Where[1]         = "SMARATES.Cover = LC_SelCover "
     _JoinCode[2]      = "SMATMP.FieldID = SMAFIELD.FieldID"
     _FldNameList[1]   > "_<CALC>"
"(IF (SMARATES.FieldID <> LC_TmpFieldID) THEN ("""") ELSE ("" > ""))" " R" "X(3)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SMAFIELD.EngLabel
"SMAFIELD.EngLabel" "Object Assured" "X(40)" "character" ? ? 4 15 4 ? no ? no no "41.2" yes no no "U" "" ""
     _FldNameList[3]   > ims.SMARATES.SumIns
"SMARATES.SumIns" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF (SMARATES.Rate = 0) THEN ("""") ELSE STRING(SMARATES.Rate,""zz9.999""))" "Rate/mil" "X(7)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   = ims.SMARATES.Premium
     _Query            is NOT OPENED
*/  /* BROWSE BYCVR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME DEBUG-FRAME
/* Query rebuild information for FRAME DEBUG-FRAME
     _Query            is NOT OPENED
*/  /* FRAME DEBUG-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ITEM-BRW
/* Query rebuild information for BROWSE ITEM-BRW
     _TblList          = "ims.SMATMP,ims.SMAFIELD WHERE ims.SMATMP ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "SMATMP.IsFilled <= LC_ShowAll
 AND SMATMP.HideItem = FALSE"
     _JoinCode[2]      = "SMAFIELD.FieldID = SMATMP.FieldID"
     _FldNameList[1]   > ims.SMATMP.FieldLabel
"SMATMP.FieldLabel" " Risk# 1 Underwriting Items" "X(35)" "character" ? ? 4 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SMATMP.BrowseField
"SMATMP.BrowseField" ? "X(18)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE ITEM-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RATES-BRW
/* Query rebuild information for BROWSE RATES-BRW
     _TblList          = "ims.SMARATES"
     _Options          = "NO-LOCK"
     _Where[1]         = "SMARATES.FieldID = SMATMP.FieldID"
     _FldNameList[1]   > ims.SMARATES.CvrName
"SMARATES.CvrName" "Cover Name" "X(47)" "character" ? 4 4 15 4 ? no ? no no "45.2" yes no no "U" "" ""
     _FldNameList[2]   > ims.SMARATES.SumIns
"SMARATES.SumIns" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF (SMARATES.Rate = 0) THEN """" ELSE STRING(SMARATES.Rate,""zz9.999""))" "Rate/mil" "X(7)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.SMARATES.Premium
     _Query            is NOT OPENED
*/  /* BROWSE RATES-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RICVR-BRW
/* Query rebuild information for BROWSE RICVR-BRW
     _TblList          = "ims.SMARATES"
     _Options          = "NO-LOCK"
     _Where[1]         = "SMARATES.Cover = LC_SelCover "
     _FldNameList[1]   > "_<CALC>"
"(IF (SMARATES.AddToSI) THEN ("" +"") ELSE (""""))" " =" "X(3)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SMARATES.CvrName
"SMARATES.CvrName" "Coverage" "X(40)" "character" ? ? 4 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF (SMARATES.Rate = 0) THEN ("""") ELSE STRING(SMARATES.Rate,""zz9.999""))" "Rate/mil" "X(7)" ? ? ? ? ? ? ? no ? no no "10" yes no no "U" "" ""
     _FldNameList[4]   > ims.SMARATES.SumIns
"SMARATES.SumIns" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   = ims.SMARATES.Premium
     _Query            is NOT OPENED
*/  /* BROWSE RICVR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RIPATH-BRW
/* Query rebuild information for BROWSE RIPATH-BRW
     _TblList          = "ims.SMARATES"
     _Options          = "NO-LOCK"
     _Where[1]         = "SMARATES.FieldID = ""$RIP"""
     _FldNameList[1]   > "_<CALC>"
"(SMARATES.Class_Code +  ""-""  +  STRING (SMARATES.Path_Seq,""999"")  +  "".""  +  STRING (SMARATES.Path_Acc,""9""))" "R/I Path" "X(13)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SMARATES.CvrName
"SMARATES.CvrName" "R/I Path" "X(42)" "character" ? ? 4 ? ? ? no ? no no "40.4" yes no no "U" "" ""
     _FldNameList[3]   > ims.SMARATES.SumIns
"SMARATES.SumIns" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.SMARATES.Premium
     _Query            is NOT OPENED
*/  /* BROWSE RIPATH-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RISKS-BRW
/* Query rebuild information for BROWSE RISKS-BRW
     _TblList          = "ims.POLSMA"
     _Where[1]         = "POLSMA.Pol_SerNo = POLCOM.Pol_SerNo"
     _FldNameList[1]   > "_<CALC>"
"trim(string(POLSMA.SMA_No,"">>9"")) + 
IF (POLSMA.SMA_No = LI_LoadedRisk) THEN ("" <"") ELSE ("""")" "Risk #" "X(5)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLSMA.Risk_No
"POLSMA.Risk_No" "RisKtg" ">>>>>" "integer" ? ? ? ? ? ? no "Risk Category" no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLSMA.Loc_Code
"POLSMA.Loc_Code" ? "X(9)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.POLSMA.PlotNo
"POLSMA.PlotNo" "P l o t  #" "X(9)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.POLSMA.TotalNet
"POLSMA.TotalNet" ? ? "decimal" ? ? ? 15 4 ? no ? no no "18.4" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE RISKS-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME DEBUG-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEBUG-FRAME MAIN-WIN
ON ENDKEY OF FRAME DEBUG-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel MAIN-WIN
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   ASSIGN LD_CvrSI:VISIBLE = no
          LD_CvrRate:VISIBLE = no
          LC_DedType:VISIBLE = no
          LI_DedPct:VISIBLE = no
          LI_MinDed:VISIBLE = no
          CVR-Desc:VISIBLE = no
          Bn_Save:VISIBLE = no
          Bn_Cancel:VISIBLE = no
          BN_Rates:SENSITIVE = yes
          BN_Summary:SENSITIVE = yes
          BN_RIPath:SENSITIVE = yes
          ITEM-BRW:SENSITIVE = yes
          RATES-BRW:SENSITIVE = yes
          B_Done:SENSITIVE = yes
          B_Help:SENSITIVE = yes
          LL_SumShowAll:SENSITIVE = yes
          Bn_LoadRates:SENSITIVE = yes
          Bn_SaveRates:SENSITIVE = (P_Action <> "View") AND LL_2UWMember.
   ENABLE {&LIST-4} WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO RATES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Clauses
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Clauses MAIN-WIN
ON CHOOSE OF Bn_Clauses IN FRAME MAIN-FRAME /* Special Clauses */
DO:
   RUN SpecialClauses.
   ASSIGN LL_Recompute  = yes
          LL_RebuildSMA = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LoadRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LoadRates MAIN-WIN
ON CHOOSE OF Bn_LoadRates IN FRAME MAIN-FRAME /* Load Rates */
DO:
   RUN SelectCoverRates.
   LL_Recompute = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LoadSMA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LoadSMA MAIN-WIN
ON CHOOSE OF Bn_LoadSMA IN FRAME MAIN-FRAME /* Load Selected Risk Data */
DO:
   RUN LoadSubjectAssured.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Rates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Rates MAIN-WIN
ON CHOOSE OF BN_Rates IN FRAME MAIN-FRAME /* Set Rates */
DO:
    RUN SetRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ReConstruct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ReConstruct MAIN-WIN
ON CHOOSE OF Bn_ReConstruct IN FRAME MAIN-FRAME /* Reconstruct */
DO:
   RUN ReConstructSMA(LI_LoadedRisk).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_RIPath
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_RIPath MAIN-WIN
ON CHOOSE OF BN_RIPath IN FRAME MAIN-FRAME /* R/I Cessions */
DO:
   RUN ShowRICessions.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_RiskDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RiskDetails MAIN-WIN
ON CHOOSE OF Bn_RiskDetails IN FRAME MAIN-FRAME /* Risk Details */
DO:
    RUN ShowRiskDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-WIN
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   ASSIGN LD_CvrSI
          LD_CvrRate
          LC_DedType
          LI_DedPct
          LI_MinDed
          CVR-Desc.
   IF LC_DedType > "0" AND
      (LI_DedPct = 0 AND LI_MinDed = 0) THEN DO:
      MESSAGE "Missing Deductible Data!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN SMARATES.CvrName = REPLACE(SMARATES.CvrName, "(*)","").
   IF LD_CvrSI > 0 THEN
      ASSIGN SMARATES.CvrName = REPLACE(SMARATES.CvrName, "(*)","") + " (*)".

   IF LD_CvrRate:LABEL = "Rate" THEN
      ASSIGN SMARATES.Premium = ROUND(LD_CvrSI * LD_CvrRate / 1000, LI_CurDec)
             SMARATES.SumIns  = LD_CvrSI
             SMARATES.Rate    = LD_CvrRate.
   ELSE
      ASSIGN SMARATES.Premium = LD_CvrRate
             SMARATES.SumIns  = LD_CvrSI
             SMARATES.Rate    = (IF LD_CvrSI > 0 
                                    THEN ROUND(LD_CvrRate * 1000 / LD_CvrSI,3)
                                    ELSE 0).
   ASSIGN SMARATES.DedType = LC_DedType
          SMARATES.DedPct  = LI_DedPct
          SMARATES.DedMin  = LI_MinDed
          SMARATES.SMADesc = CVR-Desc.
   FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                   AND CVRRATES.Cover   = SMARATES.Cover.
   ASSIGN CVRRATES.CvrName = SMARATES.CvrName
          CVRRATES.SumIns  = SMARATES.SumIns
          CVRRATES.Rate    = SMARATES.Rate
          CVRRATES.Premium = SMARATES.Premium
          CVRRATES.DedType = SMARATES.DedType
          CVRRATES.DedPct  = SMARATES.DedPct
          CVRRATES.DedMin  = SMARATES.DedMin
          CVRRATES.SMADesc = SMARATES.SMADesc
          LD_CvrSI:VISIBLE = no
          LD_CvrRate:VISIBLE = no
          LC_DedType:VISIBLE = no
          LI_DedPct:VISIBLE = no
          LI_MinDed:VISIBLE = no
          CVR-Desc:VISIBLE = no
          Bn_Save:VISIBLE = no
          Bn_Cancel:VISIBLE = no
          LL_WORK = RATES-BRW:REFRESH()
          BN_Rates:SENSITIVE = yes
          BN_Summary:SENSITIVE = yes
          BN_RIPath:SENSITIVE = yes
          ITEM-BRW:SENSITIVE = yes
          RATES-BRW:SENSITIVE = yes
          B_Done:SENSITIVE = yes
          B_Help:SENSITIVE = yes
          LL_SumShowAll:SENSITIVE = yes
          Bn_LoadRates:SENSITIVE = yes
          LL_Recompute = yes
          Bn_SaveRates:SENSITIVE = (P_Action <> "View") AND LL_2UWMember.
   IF CVRRATES.SumIns > 0 THEN DO:
      ASSIGN SMARATES-REC = RECID(SMARATES).
      FOR EACH SMARATES WHERE SMARATES.Cover = CVRRATES.Cover
                          AND SUBSTR(SMARATES.FieldID,1,1) <> "$":
          ASSIGN SMARATES.CvrName = REPLACE(SMARATES.CvrName, "(*)","") + " (*)"
                 SMARATES.SumIns  = CVRRATES.SumIns
                 SMARATES.Rate    = CVRRATES.Rate
                 SMARATES.Premium = CVRRATES.Premium
                 SMARATES.DedType = CVRRATES.DedType
                 SMARATES.DedPct  = CVRRATES.DedPct
                 SMARATES.DedMin  = CVRRATES.DedMin
                 SMARATES.SMADesc = CVRRATES.SMADesc.
      END.
      REPOSITION RATES-BRW TO RECID(SMARATES-REC).
   END.
   ELSE DO:
      IF LD_OldSumIns > 0 THEN DO:
         FOR EACH SMARATES WHERE SMARATES.Cover = CVRRATES.Cover
                             AND SUBSTR(SMARATES.FieldID,1,1) <> "$":
             ASSIGN SMARATES.CvrName = REPLACE(SMARATES.CvrName, " (*)","")
                    SMARATES.SumIns  = 0
                    SMARATES.Rate    = 0
                    SMARATES.Premium = 0
                    SMARATES.DedType = "0"
                    SMARATES.DedPct  = 0
                    SMARATES.DedMin  = 0
                    SMARATES.SMADesc = "".
         END.
      END.
      IF CVRRATES.Rate > 0 THEN DO:
         LL_Work = no.
         MESSAGE "Would you like to Update all Rates/Premiums of:" SKIP
                 CVRRATES.CvrName + "?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          UPDATE LL_Work IN WINDOW ACTIVE-WINDOW.
         IF LL_Work THEN DO:
            SMARATES-REC = RECID(SMARATES).
            FOR EACH SMARATES WHERE SMARATES.Cover = CVRRATES.Cover
                                AND SUBSTR(SMARATES.FieldID,1,1) <> "$"
                                AND SMARATES.SumIns > 0:
                IF SMARATES.DefRate AND 
                   NOT LL_3UWMember THEN NEXT.     /* Only if 3rd u/w */
                IF LD_CvrRate:LABEL = "Rate" THEN
                   ASSIGN SMARATES.Rate    = CVRRATES.Rate
                          SMARATES.Premium = ROUND(SMARATES.SumIns * CVRRATES.Rate / 1000, LI_CurDec).
                ELSE
                   ASSIGN SMARATES.Rate    = ROUND(CVRRATES.Premium * 1000 / SMARATES.SumIns,3)
                          SMARATES.Premium = CVRRATES.Premium.
            END.
            REPOSITION RATES-BRW TO RECID(SMARATES-REC).
         END.
      END.
   END.
   LC_SMADetails = "".
   IF LL_Advance THEN DO:
      GET NEXT RATES-BRW NO-LOCK.
      IF AVAILABLE SMARATES THEN
         REPOSITION RATES-BRW TO RECID RECID(SMARATES).
   END.
   LL_Updated = yes.
   ENABLE {&LIST-4} WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO RATES-BRW.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SaveRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SaveRates MAIN-WIN
ON CHOOSE OF Bn_SaveRates IN FRAME MAIN-FRAME /* Save Rates */
DO:
   RUN SaveCoverRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_SaveSMA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_SaveSMA MAIN-WIN
ON CHOOSE OF BN_SaveSMA IN FRAME MAIN-FRAME /* Save Risk */
DO:
   ASSIGN LC_Label = "Saving Risk, Please Wait...".
   DISPLAY LC_Label WITH FRAME MAIN-FRAME.
   RUN SaveSMA.
   ASSIGN LC_Label = ""
          LC_Label:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ShowHelp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ShowHelp MAIN-WIN
ON CHOOSE OF Bn_ShowHelp IN FRAME MAIN-FRAME /* Show Help */
DO:
   RUN ShowHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Summary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Summary MAIN-WIN
ON CHOOSE OF BN_Summary IN FRAME MAIN-FRAME /* Summary */
DO:
   RUN ShowSummary.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BROWSE-1
&Scoped-define FRAME-NAME DEBUG-FRAME
&Scoped-define SELF-NAME BROWSE-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BROWSE-1 MAIN-WIN
ON ENTRY OF BROWSE-1 IN FRAME DEBUG-FRAME
DO:
    {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME DEBUG-FRAME /* Done */
DO:
   HIDE FRAME DEBUG-FRAME.
   VIEW FRAME MAIN-FRAME.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BYCVR-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BYCVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BYCVR-BRW MAIN-WIN
ON ENTRY OF BYCVR-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete B_Edit B_Reports LL_Advance LL_ShowAll Bn_LoadSMA
           Bn_SaveSMA Bn_LoadRates B_Search B_SMADelete B_SMAEdit B_Undo B_ViewErrors
      WITH FRAME {&FRAME-NAME}.
   ASSIGN CVR-Help:VISIBLE = no.
   {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add a New Risk */
DO:
   RUN AddNewRisk.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete Selected u/w Data Item */
DO:
   RUN DeleteItemData.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Updated THEN DO:
      LL_Work = ?.
      MESSAGE "Changes were made to Current Subject Assured."  SKIP(1)
              "      Would you like to Save these Changes"     SKIP
              "               Before Leaving?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
        TITLE "About to Leave without Saving..."
       UPDATE LL_Work.
      IF LL_Work = ? THEN RETURN NO-APPLY.
      IF LL_Work THEN DO:
         MESSAGE "Please Select Risk and Save Changes by" SKIP
                 "Pressing the Save Button then Exit." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         APPLY "ENTRY"  TO ITEM-BRW.
         APPLY "ENTRY"  TO RISKS-BRW.
         /* RUN SaveSMA. */
         RETURN NO-APPLY.
      END.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit Selected u/w Data Item */
DO:
   RUN EditItem.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p ({&SELF-NAME}:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Report */
DO:
   RUN PrintLogic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SMADelete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SMADelete MAIN-WIN
ON CHOOSE OF B_SMADelete IN FRAME MAIN-FRAME /* Delete Selected Risk */
DO:
   RUN DeleteRisk.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SMAEdit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SMAEdit MAIN-WIN
ON CHOOSE OF B_SMAEdit IN FRAME MAIN-FRAME /* Edit Selected Risk Data */
DO:
   RUN EditRisk.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Undo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Undo MAIN-WIN
ON CHOOSE OF B_Undo IN FRAME MAIN-FRAME /* Undo Changes */
DO:
   RUN UndoChanges.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ViewErrors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ViewErrors MAIN-WIN
ON CHOOSE OF B_ViewErrors IN FRAME MAIN-FRAME /* View Errors (if any) */
DO:
    ASSIGN LC_RisksHelp  = "*** Selected Risk Errors - " + 
                           TRIM(STRING(POLSMA.NbrErr, ">>>9")) + "Error(s) Found ***" +
                           chr(13) + chr(10) + chr(13) + chr(10) +
                           POLSMA.UWNotes
           LC_RisksHelp:TOOLTIP = "Risk Errors".
    DISPLAY LC_RisksHelp
       WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ITEM-BRW
&Scoped-define SELF-NAME ITEM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEM-BRW MAIN-WIN
ON CTRL-J OF ITEM-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE SMATMP THEN
      APPLY "LEFT-MOUSE-DBLCLICK" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEM-BRW MAIN-WIN
ON DELETE-CHARACTER OF ITEM-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE SMATMP AND B_Delete:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEM-BRW MAIN-WIN
ON ENTRY OF ITEM-BRW IN FRAME MAIN-FRAME
DO:
   RUN OnEntryOfItems.
   {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEM-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF ITEM-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE SMATMP AND B_Edit:SENSITIVE THEN 
       APPLY "CHOOSE" TO B_Edit.
   /*RUN ExpandItem.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEM-BRW MAIN-WIN
ON RETURN OF ITEM-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE SMATMP AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEM-BRW MAIN-WIN
ON VALUE-CHANGED OF ITEM-BRW IN FRAME MAIN-FRAME
DO:
  RUN ITEM-BRW-VALUE-CHANGED.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DedType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType MAIN-WIN
ON END-ERROR OF LC_DedType IN FRAME MAIN-FRAME
DO:
   APPLY "CHOOSE" TO Bn_Cancel.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType MAIN-WIN
ON RETURN OF LC_DedType IN FRAME MAIN-FRAME
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType MAIN-WIN
ON VALUE-CHANGED OF LC_DedType IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > "0" THEN DO:
      ASSIGN LI_DedPct:LABEL = (IF {&SELF-NAME} = "1" THEN "%Claim" ELSE "%Sum Insured")
             LI_DedPct:SENSITIVE = yes
             LI_MinDed:SENSITIVE = yes.
      DISPLAY LI_DedPct LI_MinDed
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN LI_DedPct:SENSITIVE = no
             LI_MinDed:SENSITIVE = no
             LI_DedPct:VISIBLE   = no
             LI_MinDed:VISIBLE   = no
             LI_DedPct = 0
             LI_MinDed = 0.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CvrRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CvrRate MAIN-WIN
ON END-ERROR OF LD_CvrRate IN FRAME MAIN-FRAME /* Rate/mil */
DO:
   APPLY "CHOOSE" TO Bn_Cancel.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CvrRate MAIN-WIN
ON LEAVE OF LD_CvrRate IN FRAME MAIN-FRAME /* Rate/mil */
DO:
   ASSIGN {&SELF-NAME}
          LD_CvrSI.
   IF LD_CvrSI > 0 AND
      LD_CvrRate = 0 THEN DO:
      MESSAGE "a Nil Rate/mil might be Wrong, since Sum Insured > 0!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      /* RETURN NO-APPLY. */
   END.
   IF LD_CvrRate:LABEL <> "Rate" AND
      LD_CvrSI = 0 AND
      LD_CvrRate > 0 THEN DO:
      MESSAGE "You may not Define a Flat Premium without a Sum Insured!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CvrSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CvrSI MAIN-WIN
ON END-ERROR OF LD_CvrSI IN FRAME MAIN-FRAME /* Sum Insured/USD */
DO:
   APPLY "CHOOSE" TO Bn_Cancel.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CvrSI MAIN-WIN
ON ENTRY OF LD_CvrSI IN FRAME MAIN-FRAME /* Sum Insured/USD */
DO:
   DISABLE LC_DedType
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CvrSI MAIN-WIN
ON LEAVE OF LD_CvrSI IN FRAME MAIN-FRAME /* Sum Insured/USD */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      ASSIGN LC_DedType = "0"
             LI_MinDed  = 0
             LI_DedPct  = 0
             CVR-Desc   = "".
      DISPLAY LC_DedType CVR-Desc
         WITH FRAME MAIN-FRAME.
      HIDE LI_DedPct LI_MinDed CVR-Desc
        IN FRAME MAIN-FRAME.
      DISABLE LC_DedType 
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISPLAY LC_DedType CVR-Desc
         WITH FRAME MAIN-FRAME.
      ASSIGN CVR-Desc:READ-ONLY = no
             CVR-Desc:TOOLTIP   = SMARATES.CvrName.
      ENABLE LC_DedType CVR-Desc
         WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LC_DedType.      
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_DedPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DedPct MAIN-WIN
ON END-ERROR OF LI_DedPct IN FRAME MAIN-FRAME /* % Sum Insured */
DO:
   APPLY "CHOOSE" TO Bn_Cancel.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_MinDed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MinDed MAIN-WIN
ON END-ERROR OF LI_MinDed IN FRAME MAIN-FRAME /* Minimum */
DO:
   APPLY "CHOOSE" TO Bn_Cancel.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MinDed MAIN-WIN
ON LEAVE OF LI_MinDed IN FRAME MAIN-FRAME /* Minimum */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Advance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Advance MAIN-WIN
ON VALUE-CHANGED OF LL_Advance IN FRAME MAIN-FRAME /* Auto Advance */
DO:
   ASSIGN {&SELF-NAME}.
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


&Scoped-define SELF-NAME LL_Renewal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Renewal MAIN-WIN
ON VALUE-CHANGED OF LL_Renewal IN FRAME MAIN-FRAME /* Renewal */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ShowAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowAll MAIN-WIN
ON VALUE-CHANGED OF LL_ShowAll IN FRAME MAIN-FRAME /* Show All u/w Items */
DO:
   ASSIGN {&SELF-NAME}
          LC_ShowAll = (IF {&SELF-NAME} THEN "N1" ELSE "A1").
   IF {&SELF-NAME} THEN
      ASSIGN LL_SIOnly = no 
             LL_SIOnly:VISIBLE = no.
   ELSE DO:
      DISPLAY LL_SIOnly
         WITH FRAME {&FRAME-NAME}.
   END.
   OPEN QUERY ITEM-BRW
          FOR EACH SMATMP WHERE SMATMP.IsFilled <= LC_ShowAll 
                            AND SMATMP.HideItem = no NO-LOCK,
              EACH SMAFIELD WHERE SMAFIELD.FieldID = SMATMP.FieldID NO-LOCK.
   REPOSITION ITEM-BRW TO RECID MAIN-REC NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      GET FIRST ITEM-BRW NO-LOCK.
      REPOSITION ITEM-BRW TO RECID RECID(SMATMP) NO-ERROR.
   END.
   APPLY "ENTRY" TO ITEM-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SIOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SIOnly MAIN-WIN
ON VALUE-CHANGED OF LL_SIOnly IN FRAME MAIN-FRAME /* w/SI only */
DO:
   ASSIGN {&SELF-NAME}
          LC_ShowAll = (IF LL_ShowAll   THEN "N" ELSE "A") + 
                       (IF {&SELF-NAME} THEN "0" ELSE "1").
   OPEN QUERY ITEM-BRW
          FOR EACH SMATMP WHERE SMATMP.IsFilled <= LC_ShowAll 
                            AND SMATMP.HideItem = no NO-LOCK,
              EACH SMAFIELD WHERE SMAFIELD.FieldID = SMATMP.FieldID NO-LOCK.
   REPOSITION ITEM-BRW TO RECID MAIN-REC NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      GET FIRST ITEM-BRW NO-LOCK.
      REPOSITION ITEM-BRW TO RECID RECID(SMATMP) NO-ERROR.
   END.
   APPLY "ENTRY" TO ITEM-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SumShowAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SumShowAll MAIN-WIN
ON VALUE-CHANGED OF LL_SumShowAll IN FRAME MAIN-FRAME /* Show All Covers */
DO:
   ASSIGN {&SELF-NAME}.
   CASE LC_Browse:
        WHEN "SUM" THEN DO:
             ASSIGN LL_SumChoose = {&SELF-NAME}.
             APPLY "CHOOSE" TO BN_Summary.
         END.
        WHEN "CVR" THEN DO:
             ASSIGN LL_CvrChoose = {&SELF-NAME}.
             APPLY "CHOOSE" TO BN_Rates.
         END.
        WHEN "ITM" THEN DO:
             APPLY "VALUE-CHANGED" TO ITEM-BRW.
         END.
   END CASE.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AddRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AddRisk MAIN-WIN
ON CHOOSE OF MENU-ITEM m_AddRisk /* Add a New Risk */
DO:
   IF B_Add:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ChangeColor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ChangeColor MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ChangeColor /* Change Color */
DO:
   IF LI_HelpColor = 13 THEN 
      LI_HelpColor = -1.
   ASSIGN LI_HelpColor = LI_HelpColor + 1
          LC_RisksHelp:FGCOLOR IN FRAME MAIN-FRAME = LI_HelpColor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ChangeColor1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ChangeColor1 MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ChangeColor1 /* Change Color */
DO:
   IF LI_HelpColor = 13 THEN 
      LI_HelpColor = -1.
   ASSIGN LI_HelpColor = LI_HelpColor + 1
          CVR-Help:FGCOLOR IN FRAME MAIN-FRAME = LI_HelpColor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DeleteItem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DeleteItem MAIN-WIN
ON CHOOSE OF MENU-ITEM m_DeleteItem /* Delete Item Data [ Del ] */
DO:
   IF B_Delete:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DeleteRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DeleteRisk MAIN-WIN
ON CHOOSE OF MENU-ITEM m_DeleteRisk /* Delete Risk */
DO:
   IF B_SMADelete:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_SMADelete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_EditItem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_EditItem MAIN-WIN
ON CHOOSE OF MENU-ITEM m_EditItem /* Edit u/w Item  [ Enter ] */
DO:
   IF B_Edit:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_EditItem1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_EditItem1 MAIN-WIN
ON CHOOSE OF MENU-ITEM m_EditItem1 /* Edit Item */
DO:
   IF B_Edit:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_EditRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_EditRisk MAIN-WIN
ON CHOOSE OF MENU-ITEM m_EditRisk /* Edit Risk Data */
DO:
   IF B_SMAEdit:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_SMAEdit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ExpandItem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ExpandItem MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ExpandItem /* Expand Item */
DO:
   RUN ExpandItem.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_GoBack
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_GoBack MAIN-WIN
ON CHOOSE OF MENU-ITEM m_GoBack /* Help Index */
DO:
   /* LC_RisksHelp:SET-SELECTION(1,2)   IN FRAME MAIN-FRAME NO-ERROR. */
   LC_RisksHelp:MOVE-TO-EOF() IN FRAME MAIN-FRAME NO-ERROR.
   LC_RisksHelp:SEARCH(" " + LC_Subject,2) IN FRAME MAIN-FRAME NO-ERROR. 
   LC_RisksHelp:SEARCH(" " + LC_Subject,2) IN FRAME MAIN-FRAME NO-ERROR. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_GotoBottom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_GotoBottom MAIN-WIN
ON CHOOSE OF MENU-ITEM m_GotoBottom /* Go to Bottom */
DO:
  LC_RisksHelp:MOVE-TO-EOF() IN FRAME MAIN-FRAME NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_GotoTop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_GotoTop MAIN-WIN
ON CHOOSE OF MENU-ITEM m_GotoTop /* Go to Top */
DO:
   LC_RisksHelp:SET-SELECTION(1,2) IN FRAME MAIN-FRAME NO-ERROR.
   LC_Subject = "[0]".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_LoadRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_LoadRisk MAIN-WIN
ON CHOOSE OF MENU-ITEM m_LoadRisk /* Load Risk Data */
DO:
   IF Bn_LoadRates:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO Bn_LoadRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_NextSection
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_NextSection MAIN-WIN
ON CHOOSE OF MENU-ITEM m_NextSection /* Next Section */
DO:
   LC_RisksHelp:SEARCH("[",1) IN FRAME MAIN-FRAME NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PreviousSection
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PreviousSection MAIN-WIN
ON CHOOSE OF MENU-ITEM m_PreviousSection /* Previous Section */
DO:
   LC_RisksHelp:SEARCH("] ",2) IN FRAME MAIN-FRAME NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PrintSubjectAssured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PrintSubjectAssured MAIN-WIN
ON CHOOSE OF MENU-ITEM m_PrintSubjectAssured /* Print Subject Assured */
DO:
   RUN PrintSMA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SaveRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SaveRisk MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SaveRisk /* Save Risk */
DO:
   IF BN_SaveSMA:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO Bn_SaveSMA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SearchRisks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SearchRisks MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SearchRisks /* Search Risks */
DO:
   IF B_Search:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_Search.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SetRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SetRates MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SetRates /* Set Coverages Rates ( Alt-R ) */
DO:
   IF BN_Rates:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO Bn_Rates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ShowRI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ShowRI MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ShowRI /* Show R/I Cessions ( Alt-C ) */
DO:
   IF BN_RIPath:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO Bn_RIPath.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ShowSummary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ShowSummary MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ShowSummary /* Show Summary ( Alt-S ) */
DO:
   IF BN_Summary:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO Bn_Summary.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_UndoChanges
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_UndoChanges MAIN-WIN
ON CHOOSE OF MENU-ITEM m_UndoChanges /* Undo Changes */
DO:
   IF B_Undo:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_Undo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewErrors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewErrors MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ViewErrors /* View Errors */
DO:
   IF B_ViewErrors:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_ViewErrors.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewSubject
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewSubject MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ViewSubject /* View Subject */
DO:
   ASSIGN LC_Work = TRIM(LC_RisksHelp:SELECTION-TEXT IN FRAME MAIN-FRAME).
   IF LC_Work = "" OR
      SUBSTR(LC_Work,1,1) <> "[" OR
      SUBSTR(LC_Work,LENGTH(LC_Work),1) <> "]" THEN DO WITH FRAME MAIN-FRAME:
      LC_Selection = LC_Work.
      LC_RisksHelp:SEARCH(LC_Selection,32) NO-ERROR.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      LC_Subject = LC_Work.
      LC_RisksHelp:MOVE-TO-EOF() NO-ERROR.
      LC_RisksHelp:SEARCH(LC_Subject,2) NO-ERROR.
   END.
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


&Scoped-define BROWSE-NAME RATES-BRW
&Scoped-define SELF-NAME RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON DELETE-CHARACTER OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   IF NOT LL_Rates OR (P_Action = "View") OR NOT LL_CanEdit THEN RETURN NO-APPLY.
   IF SMARATES.SumIns > 0 OR
      SMARATES.Rate   > 0 THEN
      MESSAGE "To Delete a Global Coverage or a Default Rate" SKIP
              "Press [ Enter ] to Edit the Coverage Record, " SKIP
              "and Enter 0 for Sum Insured and/or Rate."
         VIEW-AS ALERT-BOX INFORMATION.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON ENTRY OF RATES-BRW IN FRAME MAIN-FRAME
DO:
    RUN OnEntryOfRates.
    {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   RUN OnReturnOfRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON RETURN OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   RUN OnReturnOfRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON VALUE-CHANGED OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   RUN RATES-BRW-VALUE-CHANGED.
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


&Scoped-define BROWSE-NAME RICVR-BRW
&Scoped-define SELF-NAME RICVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RICVR-BRW MAIN-WIN
ON ENTRY OF RICVR-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete B_Edit B_Reports LL_Advance LL_ShowAll Bn_LoadSMA
           Bn_SaveSMA Bn_LoadRates B_Search B_SMADelete B_SMAEdit B_Undo B_ViewErrors
      WITH FRAME {&FRAME-NAME}.
   ASSIGN CVR-Help:VISIBLE = no
          CVR-Desc:VISIBLE = no.
   {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RIPATH-BRW
&Scoped-define SELF-NAME RIPATH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH-BRW MAIN-WIN
ON ENTRY OF RIPATH-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete B_Edit B_Reports LL_ShowAll LL_Advance Bn_LoadSMA
           Bn_SaveSMA Bn_LoadRates B_Search B_SMADelete B_SMAEdit B_Undo B_ViewErrors
      WITH FRAME {&FRAME-NAME}.
   ASSIGN CVR-Help:VISIBLE = no
          CVR-Desc:VISIBLE = no.
/*   APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH-BRW MAIN-WIN
ON VALUE-CHANGED OF RIPATH-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE SMARATES THEN DO:
      ASSIGN LC_ClassCode = SMARATES.Class_Code
             LI_PathSeq   = SMARATES.Path_Seq
             LI_PathAcc   = SMARATES.Path_Acc
             LC_Work      = SMARATES.Class_Code + "-" + 
                            STRING(SMARATES.Path_Seq,"999") + "." + 
                            STRING(SMARATES.Path_Acc,"9")
             RICVR-BRW:TOOLTIP = "R/I Path: " + LC_Work + " Coverages"
             SMARATES.CvrName:LABEL IN BROWSE RICVR-BRW = RICVR-BRW:TOOLTIP.

      OPEN QUERY RICVR-BRW
             FOR EACH SMARATES WHERE SMARATES.FieldID    = "$SUM"
                                 AND SMARATES.Class_Code = LC_ClassCode
                                 AND SMARATES.Path_Seq   = LI_PathSeq
                                 AND SMARATES.Path_Acc   = LI_PathAcc 
                                 AND (SMARATES.SumIns    > 0 OR 
                                      SMARATES.Premium   > 0) NO-LOCK.
         DISPLAY RICVR-BRW
            WITH FRAME MAIN-FRAME.
         ASSIGN RICVR-BRW:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RISKS-BRW
&Scoped-define SELF-NAME RISKS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RISKS-BRW MAIN-WIN
ON DELETE-CHARACTER OF RISKS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SMADelete:SENSITIVE THEN
      APPLY "CHOOSE" TO B_SMADelete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RISKS-BRW MAIN-WIN
ON ENTRY OF RISKS-BRW IN FRAME MAIN-FRAME
DO:
   RUN OnEntryOfRisk.
   {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RISKS-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF RISKS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SMAEdit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_SMAEdit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RISKS-BRW MAIN-WIN
ON RETURN OF RISKS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SMAEdit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_SMAEdit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RISKS-BRW MAIN-WIN
ON VALUE-CHANGED OF RISKS-BRW IN FRAME MAIN-FRAME
DO:
   RUN RISKS-BRW-VALUE-CHANGED.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME DEBUG-FRAME
&Scoped-define BROWSE-NAME BROWSE-1
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ON ALT-K ANYWHERE DO:
   APPLY "ENTRY" TO RISKS-BRW IN FRAME MAIN-FRAME.
END.
RUN SetLanguage.
RUN lib\PrintSAR.p (POLCOM.Product, POLCOM.Inception, OUTPUT LL_PrintSAR).

IF P_Action <> "View" THEN
   LL_EditSubject = no.
ELSE
   RUN lib\CanDoIt.p  ("PolCom", "EditSub", OUTPUT LL_EditSubject).
   
ASSIGN POLCOM-RECID   = RECID(POLCOM)
       LC_Lang        = POLCOM.Lang
       LC_Product     = PRODUCT.Prod_Desc
       LI_PIN         = PERSONS.PIN
       LC_PINName     = {incl\FullName.i}
       LI_Insured     = POLCOM.InsPIN
       LC_InsuredName = ""
       LL_Accum       = PRODUCT.SMAAdr
       LI_SMARowID    = 1
       LC_RiskData    = ""
       LL_Certificate = no
       LL_Marine      = (PRODUCT.Category = "M")
       LL_OpenCover   = PRODUCT.Open_Cover
       LL_SumChoose   = no
       LL_CvrChoose   = yes
       LL_Updated     = no
       LL_Recompute   = yes
       LL_ReBuildSMA  = yes
       LL_SaveDocDet  = no
       LI_SubSerNo    = 0
       LC_PolSpclType =  "Special Conditions,Special Clauses,Exclusions,Payment Notes," +
                         "Medical Notes,U/w Notes,Special Notes,Beneficiary".

IF LI_Insured = LI_PIN THEN
   LC_InsuredName = LC_PINName.
ELSE DO:
   IF LI_Insured > 0 THEN
      RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
END.

ASSIGN POLCOM-RECID    = RECID(POLCOM)
       LI_Work         = POLCOM.Policy_Seq MODULO 100
       XLL_Proposal    = (POLCOM.Rec_Type = "0")
       XLL_Amendment   = (LI_Work > 0)
       LL_Amendment    = XLL_Amendment
       XLL_Renewal     = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       LL_Renewal      = XLL_Renewal
       XLI_PolicyYear  = POLCOM.Policy_Seq / 100
       XLD_CYDate      = (IF XLL_Proposal  
                             THEN TODAY 
                             ELSE (IF XLL_Amendment 
                                      THEN POLCOM.EndInception
                                      ELSE POLCOM.Issued) )
       XLD_CYDate      = (IF XLD_CYDate = ? THEN TODAY ELSE XLD_CYDate).

/* Check Old System Policy Rates Date */
IF POLCOM.OldSystem THEN DO:
   FIND CYRATES WHERE CYRATES.Fiscal_Year = STRING(YEAR(XLD_CYDate),"9999")
                  AND CYRATES.Cur_Code    = POLCOM.Cur_Code 
                  AND CYRATES.Cur_Month   = Month(XLD_CYDate) NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CYRATES THEN DO:
      IF P_Action <> "View" THEN 
         MESSAGE "No C/Y Rates were Found for:" XLD_CYDate SKIP(1)
                 "Today's Rates are Considered." SKIP
            VIEW-AS ALERT-BOX WARNING.
      ASSIGN XLD_CYDate = TODAY.
   END.
END.

/*  Get Policy C/Y Desc & Rate *************/
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    ASSIGN LC_CurCode = ENTRY(2,LC_Work)
           LI_CurDec  = INTEGER(ENTRY(3,LC_Work)).
    RUN lib\GetCYRat.p (XLD_CYDate, POLCOM.Cur_Code, OUTPUT XLD_PolCurRate).

/*  Get Product Limits C/Y Desc & Rate *************/
    RUN lib\GetCYDes.p (PRODUCT.Cur_Code  + POLCOM.LANG, no, OUTPUT LC_Work).
    ASSIGN XLC_LimCurDesc = ENTRY(2,LC_Work).
    RUN lib\GetCYRat.p (XLD_CYDate, PRODUCT.Cur_Code, OUTPUT XLD_LimCurRate).

&IF DEFINED(UIB_is_Running) NE 0 &THEN
RUN lib\CanDoIt.p  ("PolCom", "Add", OUTPUT LL_CanEdit).
RUN lib\CanDoIt.p  ("UWREQ-1ST-GROUP", POLCOM.Product, OUTPUT LL_1UWMember).
RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_2UWMember).
RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).
IF      LL_3UWMember THEN LI_UWLevel = 3.
ELSE IF LL_2UWMember THEN LI_UWLevel = 2.
ELSE IF LL_1UWMember THEN LI_UWLevel = 1.
ELSE                      LI_UWLevel = 0.
&ENDIF

ASSIGN LL_OldCanEdit = LL_CanEdit.
RUN lib\CanDoIt.p  ("PolCom", "Add", OUTPUT LL_CanEdit).
/* Get MAIN R/I Class of Business data */
FIND PRODRI WHERE PRODRI.Product = POLCOM.Product 
              AND PRODRI.OrderNo = 1 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODRI THEN RETURN "ERROR".
ASSIGN LC_MainCOB      = PRODRI.Class_Code 
       LC_MainRiskList = PRODRI.RiskList 
       LC_MainUwGrill  = PRODRI.UWGrill
       LI_QsPct        = PRODRI.QSPct.
RUN SetDocDet.
RUN LoadSMAData (1).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

ASSIGN LI_LoadedRisk = 1
       SMATMP.BrowseField:LABEL IN BROWSE ITEM-BRW = "Sum Ins/" + LC_CurCode
       SMARATES.SumIns:LABEL  IN BROWSE RATES-BRW  = "Sum Ins/" + LC_CurCode
       SMARATES.Premium:LABEL IN BROWSE RATES-BRW  = "Prem/"    + LC_CurCode
       SMARATES.SumIns:LABEL  IN BROWSE RIPATH-BRW = "Sum Ins/" + LC_CurCode
       SMARATES.Premium:LABEL IN BROWSE RIPATH-BRW = "Prem/"    + LC_CurCode
       SMARATES.SumIns:LABEL  IN BROWSE BYCVR-BRW  = "Sum Ins/" + LC_CurCode
       SMARATES.Premium:LABEL IN BROWSE BYCVR-BRW  = "Prem/"    + LC_CurCode.
       
IF PRODUCT.WholePeriod THEN
   ASSIGN LD_TotPremium:LABEL   IN FRAME MAIN-FRAME = "Total Net Premium /" + LC_CurCode
          POLSMA.TotalNet:LABEL IN BROWSE RISKS-BRW = " Total  Net/" + LC_CurCode.
ELSE
   ASSIGN LD_TotPremium:LABEL IN FRAME MAIN-FRAME = "Total Annual Net Premium /" + LC_CurCode
          POLSMA.TotalNet:LABEL IN BROWSE RISKS-BRW = "Annual Net/" + LC_CurCode.

ASSIGN LC_Work = (IF XLL_Proposal 
                     THEN (IF XLL_Amendment 
                              THEN "Policy Amendment" 
                              ELSE (IF XLL_Renewal 
                                       THEN "Policy Renewal"
                                       ELSE "New Business Proposal"))
                     ELSE (IF POLCOM.Rec_Type = "1"
                              THEN "Most Recent Policy"
                              ELSE "Policy History"))
       MAIN-WIN:TITLE = LC_Work + " - " + PRODUCT.Prod_Desc.
IF LL_Marine AND LL_OpenCover THEN DO:
   ASSIGN LL_Amendment  = no
          LL_Renewal    = no
          XLD_CYDate    = (IF XLL_Proposal THEN TODAY ELSE POLCOM.Issued)
          POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
   RUN lib\GetCYRat.p (XLD_CYDate, PRODUCT.Cur_Code, OUTPUT XLD_LimCurRate).   
   IF POLCOM.Policy_Seq = 0 THEN
      ASSIGN MAIN-WIN:TITLE = "Open Cover Policy Record" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "")
             LL_Certificate = no.
   ELSE DO:
      ASSIGN MAIN-WIN:TITLE = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9"))
             LL_Certificate = yes
             LD_MaxShipment = 0.
      RUN ReadItemValue ({&MAX-PER-SHIPMENT}, OUTPUT LD_MaxShipment).
   END.
END.

{incl\TM-MainX.i}
ASSIGN LL_CanEdit = LL_OldCanEdit.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddNewRisk MAIN-WIN 
PROCEDURE AddNewRisk :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_Updated THEN DO:
      MESSAGE "Changes were  made  to Current Subject Assured."  SKIP
              "Please, either Save Data or Undo Changes First."  SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN.
   END.
   LL_Work = no.
   MESSAGE "Sure you want to Create a New" SKIP
           "Subject Matter Assured Record?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN.
   RUN CreateNewSMA.
   APPLY "CHOOSE" TO B_SMAEdit.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BuildAddress MAIN-WIN 
PROCEDURE BuildAddress :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Address   = ""
          LC_RisksHelp = "    Policy No: " + POLCOM.Product + "/" + 
                         TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) + " - " + LC_Product + 
                         "        (C/Y: " + LC_CurCode + ")" + CRLF +
                         (IF LL_OpenCover THEN ""
                             ELSE "    Policy Yr: " + STRING((XLI_PolicyYear + 1), ">9")) +
                         "   U/Yr: " + STRING(POLCOM.Und_Yr,"9999") +
                         "         " + 
                         (IF LL_Amendment 
                             THEN (" [X] Amendment" + 
                                   (IF NOT LL_Certificate 
                                       THEN (" no." + SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),3)) 
                                       ELSE "") )
                             ELSE "") +
                         (IF LL_Renewal   THEN " [X] Renewal" ELSE "") +
                         (IF XLL_Proposal AND NOT LL_Certificate
                             THEN (" Proposal: " +  TRIM(STRING(POLCOM.Proposal,">>>>>>>9"))) 
                             ELSE "") + 
                         (IF LL_Certificate THEN (" [X] O/C Certificate " + TRIM(STRING(POLCOM.Policy_Seq ,">>>9")) )
                                            ELSE "") + 
                         (IF NOT XLL_Proposal 
                             THEN ("  Issued on: " + STRING(POLCOM.Issued,"99/99/9999")) ELSE "") +
                         CRLF + CRLF +
                         "Policy Holder: " + POLCOM.PolicyName + CRLF + 
                         (IF POLCOM.InsPIN > 0 AND 
                             POLCOM.PIN <> POLCOM.InsPIN
                             THEN ("      Insured: " + LC_InsuredName + CRLF) 
                             ELSE CRLF) + 
                         FILL(" ",20) + "SUBJECT MATTER ASSURED" + 
                         (IF LI_RiskNo = LI_LoadedRisk THEN "" ELSE " NOT") +
                         " CURRENTLY BEING PROCESSED (U" + TRIM(STRING(POLCOM.User_No,">>>>>9")) + "/L" + STRING(LI_UwLevel,"9") + ")" +
                         CRLF + CRLF.
   IF POLSMA.OpenCover = "2" AND
      POLCOM.Policy_Seq = 0 THEN DO:
      ASSIGN LC_RisksHelp = LC_RisksHelp +
                            "Floating O/Cover Policy: " +
                            " a) Total Limit: " + TRIM(STRING(POLSMA.TotalLimit, ">>>,>>>,>>>,>>9")) +
                            " b) Used so far: " + TRIM(STRING(POLSMA.TotalUsed , ">>>,>>>,>>>,>>9")) + CRLF +
                            " c) Balance: " + TRIM(STRING((POLSMA.TotalLimit - POLSMA.TotalUsed), ">>>,>>>,>>>,>>9")) + CRLF +
                            CRLF.
   END.
   IF LL_Accum THEN DO:
      ASSIGN LC_Address = (IF POLSMA.Building <> "" THEN POLSMA.Building + CRLF ELSE "") +
                          (IF POLSMA.StreetName <> "" THEN POLSMA.StreetName + CRLF ELSE "") +
                          (IF POLSMA.CityName <> "" THEN POLSMA.CityName + CRLF ELSE "") + 
                          (IF POLSMA.PlotNo <> "" THEN (LC_PlotNo + POLSMA.PlotNo) ELSE "") +
                          (IF POLSMA.PlotZone > 0 THEN (" - Zone: " + TRIM(STRING(POLSMA.PlotZone,">>>>"))) ELSE "") +
                          (IF POLSMA.ACardNo > 0
                              THEN (" (AC# " + TRIM(STRING(POLSMA.ACardNo,">>>>>>>>9")) + ")")
                              ELSE "")
             LC_RisksHelp = LC_RisksHelp + 
                            "[ Address           (Risk: " + LC_RiskDesc + ")" + CRLF +
                       "  " + POLSMA.Building   + CRLF +
                       "  " + POLSMA.StreetName + CRLF +
                       "  " + POLSMA.CityName   + CRLF + 
                       "  " + LC_PlotNo + (IF POLSMA.PlotNo = "" THEN "Undefined" ELSE POLSMA.PlotNo) +
                       " - Zone: " + STRING(POLSMA.PlotZone,"9999") + "  ]" + 
                       (IF POLSMA.ACardNo > 0 THEN
                           (" ACCUMULATION CARD# " + TRIM(STRING(POLSMA.ACardNo,">>>>>>>>9")))
                           ELSE "").
   END.
   ELSE DO:
      ASSIGN LC_RisksHelp = LC_RisksHelp +
                       "Risk: " + LC_RiskDesc.
   END.
   LC_RisksHelp = LC_RisksHelp + 
                  CRLF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BuildObject MAIN-WIN 
PROCEDURE BuildObject :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NFields AS INT  NO-UNDO.
DEF VAR LI_Item    AS INT  NO-UNDO.
DEF VAR LI_Length  AS INT  NO-UNDO.
DEF VAR LI_Indent  AS INT  NO-UNDO.
DEF VAR LC_String  AS CHAR NO-UNDO.
DEF VAR LC_Hdr     AS CHAR NO-UNDO.
DEF VAR LC_FValue  AS CHAR NO-UNDO.
DEF VAR LC_SumIns  AS CHAR NO-UNDO.
DEF VAR LC_AsPer   AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Section      = "S" + STRING(LI_RiskLoaded,"9999") + "-E"
          LI_Length       = {&PageWidth}
          LI_NFields      = 0
          LC_SMAPositions = "".
   FOR EACH SMATMP   /* WHERE SMATMP.IsFilled BEGINS "A" */ NO-LOCK,
       EACH SMAFIELD WHERE SMAFIELD.FieldID = SMATMP.FieldID NO-LOCK,
       EACH PRODSMA  WHERE PRODSMA.FieldID = SMATMP.FieldID 
                       AND PRODSMA.Product = POLCOM.Product
                       AND PRODSMA.Str_No  = POLCOM.Str_No
                       AND PRODSMA.ToPrint = yes NO-LOCK
         BY SMATMP.FieldOrder:
       IF SMATMP.IsFilled BEGINS "A" OR
          PRODSMA.PrintWhen = "2" THEN 
          ASSIGN LI_NFields = LI_NFields + 1.
       ELSE 
          NEXT.

       IF gc_codir = "fidelity" AND polcom.policy_seq MOD 100 > 0 
                                AND SMAFIELD.FieldNo >= 68 AND SMAFIELD.FieldNo <= 70 THEN next. /* Open cover*/
       ASSIGN LI_Item   = LI_Item + 1
              LC_String = TRIM(IF POLCOM.Lang = "0" THEN SMAFIELD.EngLabel 
                              ELSE (IF POLCOM.Lang = "1" THEN SMAFIELD.FrnLabel 
                                       ELSE SMAFIELD.ArbLabel))
              LC_String = (IF LC_String = "" THEN TRIM(SMATMP.FieldLabel) ELSE LC_String)
              LC_String = (IF INDEX("-+", SUBSTR(LC_String,1,1)) > 0
                              THEN SUBSTR(LC_String,3)
                              ELSE LC_String) 
              LC_Hdr    = LC_String
              LC_FValue = ""
              LI_Indent = LENGTH(LC_String) + 7
              LC_String = (IF SMATMP.GetSI
                              THEN (" (" + LC_CurCode + " " + TRIM(STRING(SMATMP.SumIns, ">>>,>>>,>>>,>>9")) + ")")
                              ELSE "")
              LC_SumIns = (IF SMATMP.GetSI 
                              THEN TRIM(STRING(SMATMP.SumIns, ">>>,>>>,>>>,>>9"))
                              ELSE "").
       
       IF SMATMP.FieldValue <> "" THEN DO:
          IF INDEX("CET",SMAFIELD.FieldType) > 0 THEN DO:
             RUN SetValue (SMAFIELD.FieldType, 
                           SMATMP.FieldValue, 
                           SMAFIELD.FieldFormat, 
                           OUTPUT LC_FValue).
          END.
          ELSE DO:
             LC_FValue = SMATMP.FieldValue.
          END.
          LC_String = LC_String + " " + LC_FValue.
       END.
       
       RUN lib\WrapStr.p (LI_Length, LI_Indent, INPUT-OUTPUT LC_String).
       ASSIGN LC_SMADetails = LC_SMADetails + CRLF + 
                              STRING(LI_Item, ">>9") + "- " + 
                              LC_Hdr + ": " + (IF LENGTH(LC_String) < 500 THEN LC_STRING ELSE SUBSTRING(LC_STRING,1,500) + "...").
       IF LL_SaveDocDet THEN DO:
          IF SMATMP.IsFilled BEGINS "A" OR
             PRODSMA.PrintWhen = "2" THEN DO:
                RUN CreateDocDet (LC_Section, "TAB", SMATMP.FieldOrder,
                                  TRIM(STRING(LI_Item, ">>9")),
                                  LC_Hdr, LC_FValue, LC_SumIns, "",string(SMAFIELD.FieldID)).
                ASSIGN LC_SMAPositions = LC_SMAPositions + string(SMAFIELD.FieldID) + ",".                  
          END.      
       END.
   END.
   IF LC_SMADetails <> "" THEN 
      LC_SMADetails = CRLF + LC_HSubjectAssured + CRLF +
                      LC_SMADetails + CRLF + CRLF.
   LC_SMADetails    = LC_SMADetails + LC_HCoverages + CRLF.
   IF LL_SaveDocDet THEN DO:
      LC_Section = "S" + STRING(LI_RiskLoaded,"9999") + "-A".
      RUN CreateDocDet (LC_Section, "HDR", 0,
                        "I", LC_HSubjectAssured , "","","","").
      /* RUN CreateDocDet (LC_Section, "B", 1,"","","","","",""). */
      IF LC_Address <> "" THEN DO:
         ASSIGN LC_Section = "S" + STRING(LI_RiskLoaded,"9999") + "-C".
         RUN CreateDocDet (LC_Section, "2C", 0,
                           LC_AddressHdr,
                           LC_Address, "","","","").
      END.
      IF LI_NFields > 0 THEN 
         RUN CreateDocDet (LC_Section + "A", "SMA", 0,"","","","","","").
      ASSIGN LC_Section = "S" + STRING(LI_RiskLoaded,"9999") + "-H"
             LC_AsPer = (IF PRODUCT.Category = "M" THEN "" ELSE LC_HAsPerGenCond).
      RUN CreateDocDet (LC_Section, "HDR", 0,
                        "II", LC_HCoverages, LC_AsPer,"","","").
      RUN CreateDocDet (LC_Section, "CVH", 1,"","","","","","").      
   /* RUN CreateDocDet (LC_Section, "B", 1,"","","","","",""). */
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BuildSMA MAIN-WIN 
PROCEDURE BuildSMA :
/*------------------------------------------------------------------------------
  Purpose: Build SMA Summary
------------------------------------------------------------------------------*/
DEF VAR LD_TotSI        AS DEC      NO-UNDO.
DEF VAR LD_TotPrem      AS DEC      NO-UNDO.
DEF VAR LI_Paragraph    AS INT      NO-UNDO.
DEF VAR LC_Deductible   AS CHAR     NO-UNDO.
DEF VAR LC_DetailedAs   AS CHAR     NO-UNDO.
DEF VAR LC_SDetailedAs  AS CHAR     NO-UNDO.
DEF VAR LI_NbrDetails   AS INT      NO-UNDO.
DEF VAR LI_NbrClauses   AS INT      NO-UNDO.
DEF VAR i               AS INT      NO-UNDO.
DEF VAR LI_Section      AS INT      NO-UNDO.
DEF VAR LC_Clause       AS CHAR     NO-UNDO.
DEF VAR LC_Prefix       AS CHAR     NO-UNDO.
DEF VAR LC_String       AS CHAR     NO-UNDO.
DEF VAR LC_Attachements AS CHAR     NO-UNDO.
DEF VAR LC_FLabel       AS CHAR     NO-UNDO.
DEF VAR LI_Length       AS INT      NO-UNDO.
DEF VAR LI_Indent       AS INT      NO-UNDO.
DEF VAR LC_CSection     AS CHAR     NO-UNDO.
DEF VAR LI_DocSeq       AS INT      NO-UNDO.
DEF VAR LC_WithDeduct   AS CHAR     NO-UNDO.
DEF VAR LD_RISAR        AS DEC      NO-UNDO.
DEF VAR LI_Nbr          AS INT      NO-UNDO.
DEF VAR LC_SAME         AS CHAR     NO-UNDO.
DEF VAR LC_Applicable   AS CHAR     NO-UNDO.

IF NOT LL_ReBuildSMA THEN RETURN "".
IF LL_Recompute THEN DO:
   RUN ComputeSummary.
   RUN UpdateRIPath.
END.
LD_RISAR = 0.
FOR EACH SMARATES WHERE SMARATES.FieldID = "$RIP" NO-LOCK:
    LD_RISAR = LD_RISAR + SMARATES.SumIns.
END.
RUN CleanDocDet.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotalPrem  = 0
          LC_SMADetails = ""
          LI_Paragraph  = 0
          LI_Length     = {&PageWidth}
          LC_Section = "S" + STRING(LI_RiskLoaded,"9999") + "-J-"
          LI_DocSeq  = 0.

   RUN BuildObject.
   CLOSE QUERY RATES-BRW.
   FOR EACH SUMRATES WHERE SUMRATES.FieldID = "$SUM" NO-LOCK,
       EACH CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                       AND CVRRATES.Cover   = SUMRATES.Cover NO-LOCK,
       EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_no  = POLCOM.Str_No
                       AND PRODTMPL.Cover   = SUMRATES.Cover NO-LOCK
         BY PRODTMPL.Order:
       
       ASSIGN LD_TotSI    = 0
              LD_TotPrem  = 0
              LC_CSection = LC_Section + PRODTMPL.Order
              LI_DocSeq   = LI_DocSeq  + 1.
       CASE PRODTMPL.AsPerCode:
            WHEN "0" THEN ASSIGN LC_CvrRef = "".
            WHEN "1" THEN ASSIGN LC_CvrRef = (IF POLCOM.Lang = "0" 
                                                 THEN PRODTMPL.AsPerEng
                                                 ELSE (IF POLCOM.Lang = "1"
                                                          THEN PRODTMPL.AsPerFrn
                                                          ELSE PRODTMPL.AsPerArb)).
            WHEN "2" THEN ASSIGN LC_CvrRef = PRODTMPL.AsPerEng.
       END CASE.
       IF CVRRATES.SumIns > 0 THEN DO:
          ASSIGN LD_TotPrem       = CVRRATES.Premium
                 LI_Paragraph     = LI_Paragraph + 1
                 LC_Deductible    = "".
          IF CVRRATES.DedPct > 0 THEN
             ASSIGN LC_Deductible = LC_DedPerClaim +
                                    TRIM(STRING(CVRRATES.DedPct, ">9%")) + 
                                    (IF CVRRATES.DedType = "1" 
                                        THEN LC_DedEEClaim 
                                        ELSE LC_DedofSumInsured) + 
                                    (IF CVRRATES.DedMin > 0 
                                        THEN (LC_DedWithMinimum + LC_CurCode + " " + 
                                              TRIM(String(CVRRATES.DedMin,">>>,>>>,>>>,>>9")) + ".-")
                                        ELSE ("")) +
                                    (IF TRIM(LC_DedTrailing) <> "" 
                                        THEN LC_DedTrailing + "."
                                        ELSE ".").
          ELSE
             IF CVRRATES.DedType <> "0" AND
                CVRRATES.DedMin > 0 THEN
                ASSIGN LC_Deductible = LC_DedMinPerClaim +
                                       LC_CurCode + " " + 
                                       TRIM(String(CVRRATES.DedMin,">>>,>>>,>>>,>>9")) + ".-" + 
                                    (IF TRIM(LC_DedTrailing) <> "" 
                                        THEN LC_DedTrailing + "."
                                        ELSE ".").          
          ASSIGN LC_String = SUMRATES.CvrName + ": (" + 
                             LC_CurCode + " " + TRIM(String(CVRRATES.SumIns,">>>,>>>,>>>,>>9")) + ")" +
                             (IF LC_Deductible <> ""
                                 THEN (LC_Deductible) ELSE ("")) +
                             (IF CVRRATES.SMADesc <> "" 
                                 THEN (CRLF + CVRRATES.SMADesc)
                                 ELSE ("")).
          RUN lib\WrapStr.p (LI_Length, 5, INPUT-OUTPUT LC_String).
        ASSIGN LC_SMADetails = LC_SMADetails + CRLF + 
                               STRING(LI_Paragraph, ">>9") + "- " + 
                               (IF LENGTH(LC_String) < 500 THEN LC_STRING ELSE SUBSTRING(LC_STRING,1,500) + "...").
  
        IF LL_SaveDocDet THEN DO:
            IF SUBSTRING(PRODTMPL.ORDER,1,1) <> "-" THEN DO:
               RUN CreateDocDet (LC_CSection, "4C", LI_DocSeq,
                                  TRIM(STRING(LI_Paragraph,">>9")),
                                  (SUMRATES.CvrName /* + ":" */ ),
                                  TRIM(String(CVRRATES.SumIns,">>>,>>>,>>>,>>9")),
                                  "", /* CVRRATES.SMADesc,  14/09/1999 */  
                                  LC_CvrRef,PRODTMPL.Cover).
                IF LC_Deductible <> "" THEN DO:
                   IF SUBSTRING(LC_Deductible,1,1) = "," THEN 
                      ASSIGN LC_Deductible = TRIM(SUBSTRING(LC_Deductible,2))
                             LC_Deductible = STRING(SUBSTRING(LC_Deductible,1,1),"!") + SUBSTRING(LC_Deductible,2).
                   LI_DocSeq = LI_DocSeq + 1.
                   RUN CreateDocDet (LC_CSection, "SUB", LI_DocSeq,
                                     LC_Deductible,
                                     "","","","","").
                END.
                IF CVRRATES.SMADesc <> "" THEN DO:
                   LI_DocSeq = LI_DocSeq + 1.
                    RUN CreateDocDet (LC_CSection, "SUB", LI_DocSeq,
                                     CVRRATES.SMADesc,
                                     "","","","","").
                END.
            END.
            ELSE LI_Paragraph = LI_Paragraph - 1.
         END.
       END.
       ELSE DO:
          ASSIGN LC_DetailedAs  = ""
                 LC_SDetailedAs = ""
                 LI_NbrDetails  = 0
                 LI_Nbr         = 0
                 LC_Same        = "".
                 
          FOR EACH SMARATES WHERE SMARATES.Cover   = SUMRATES.Cover 
                              AND SUBSTR(SMARATES.FieldID,1,1) <> "$" NO-LOCK,
              EACH SMAFIELD WHERE SMAFIELD.FieldID = SMARATES.FieldID NO-LOCK,
              EACH SMATMP   WHERE SMATMP.FieldID   = SMAFIELD.FieldID NO-LOCK:
              IF SMARATES.SumIns  > 0 OR 
                 SMARATES.Premium > 0 THEN DO:
                 ASSIGN LI_Nbr = LI_Nbr + 1.
                 IF LC_SAME = "" THEN 
                     ASSIGN LC_SAME = SMARATES.DedType + STRING(SMARATES.DedPct,">>9%") 
                                                       + STRING(SMARATES.DedMin,">>>>>>>>9").
                 ELSE IF LC_SAME <> SMARATES.DedType + STRING(SMARATES.DedPct,">>9%") 
                                                     + STRING(SMARATES.DedMin,">>>>>>>>9") THEN
                     ASSIGN LC_SAME = "ERROR".    
              END.       
          END.
          IF LC_SAME <> "ERROR" AND LI_Nbr > 1 THEN DO:
             ASSIGN LI_Nbr = 1.
          END.
             
          FOR EACH SMARATES WHERE SMARATES.Cover   = SUMRATES.Cover 
                              AND SUBSTR(SMARATES.FieldID,1,1) <> "$" NO-LOCK,
              EACH SMAFIELD WHERE SMAFIELD.FieldID = SMARATES.FieldID NO-LOCK,
              EACH SMATMP   WHERE SMATMP.FieldID   = SMAFIELD.FieldID NO-LOCK:
                /* BY SMATMP.FieldOrder: */
              IF SMARATES.SumIns  > 0 OR 
                 SMARATES.Premium > 0 THEN DO:
                 ASSIGN LD_TotSI      = LD_TotSI   + SMARATES.SumIns
                        LD_TotPrem    = LD_TotPrem + SMARATES.Premium
                        LC_Deductible = ""
                        LI_NbrDetails = LI_NbrDetails + 1.

                 IF SMARATES.DedPct > 0 THEN DO:
                    ASSIGN LC_Deductible = LC_DedPerClaim +
                                            TRIM(STRING(SMARATES.DedPct, ">>9%")) + 
                                            (IF SMARATES.DedType = "1" 
                                                THEN LC_DedEEClaim 
                                                ELSE LC_DedofSumInsured) +
                                            (IF SMARATES.DedMin > 0 
                                                THEN (LC_DedWithMinimum + LC_CurCode + " " + 
                                                      TRIM(String(SMARATES.DedMin,">>>,>>>,>>>,>>9")) + ".-")
                                                ELSE ("")) +
                                            (IF TRIM(LC_DedTrailing) <> "" 
                                                THEN LC_DedTrailing + "."
                                                ELSE ".").
                 END.
                 ELSE DO:
                    IF SMARATES.DedType <> "0" AND
                       SMARATES.DedMin  > 0 THEN
                       ASSIGN LC_Deductible = LC_DedMinPerClaim +
                                           LC_CurCode + " " + 
                                           TRIM(String(SMARATES.DedMin,">>>,>>>,>>>,>>9")) + ".-" +
                                           (IF TRIM(LC_DedTrailing) <> "" 
                                           THEN LC_DedTrailing + "."
                                           ELSE ".").
                 END.
                 IF LC_Deductible <> "" THEN DO:
                    IF LI_Nbr = 1 THEN 
                       ASSIGN LC_SDetailedAs = LC_Deductible
                              LC_DetailedAs  = LC_Deductible.                    
                    ELSE
                       ASSIGN LC_FLabel = (IF POLCOM.Lang = "0" THEN SMAFIELD.EngLabel
                                              ELSE (IF POLCOM.Lang = "1" THEN SMAFIELD.FrnLabel
                                                       ELSE SMAFIELD.ArbLabel))
                              LC_FLabel = (IF LC_FLabel = "" THEN SMAFIELD.EngLabel ELSE LC_FLabel)
                              LC_SDetailedAs = LC_SDetailedAs + CRLF + 
                                               "- " + LC_FLabel + LC_Deductible
                              LC_DetailedAs = LC_DetailedAs + CRLF + 
                                              "     - " + LC_FLabel + 
                                              LC_Deductible.
                 END.
              END.
          END. 
          IF LD_TotSI > 0 OR
             LD_TotPrem > 0 THEN DO:
             ASSIGN LI_Paragraph  = LI_Paragraph + 1
                    LC_String     = SUMRATES.CvrName + ": (" + 
                                    LC_CurCode + " " + TRIM(String(SUMRATES.SumIns,">>>,>>>,>>>,>>9")) + ") "
                    LC_WithDeduct = "".
             IF LC_DetailedAs <> "" THEN DO:
                ASSIGN LC_String  = LC_String + 
                                    (IF LI_NbrDetails > 1
                                        THEN (LC_DedwithDeductOn + LC_DetailedAs)
                                        ELSE (LC_Deductible))
                       LC_WithDeduct = LC_DedwithDeductOn.
             END.
             RUN lib\WrapStr.p (LI_Length, 5, INPUT-OUTPUT LC_String).
             ASSIGN LC_SMADetails = LC_SMADetails + CRLF + 
                                    STRING(LI_Paragraph, ">>9") + "- " + (IF LENGTH(LC_String) < 500 THEN LC_STRING ELSE SUBSTRING(LC_STRING,1,500) + "...").

             IF LL_SaveDocDet THEN DO:
                LC_Applicable = "".
                FOR EACH SMARATES WHERE SMARATES.Cover = SUMRATES.Cover 
                                    AND NOT (SMARATES.FieldID BEGINS "$")
                                    AND (SMARATES.SumIns  > 0 OR
                                         SMARATES.Premium > 0) NO-LOCK,
                     EACH SMATMP WHERE SMATMP.FieldID = SMARates.FieldID NO-LOCK
                     BY SMATMP.FieldOrder:
                     IF LOOKUP(SMARATES.FieldID,LC_SMAPositions) > 0 THEN 
                        ASSIGN LC_Applicable = LC_Applicable + "," +
                                               CHR(64 + LOOKUP(SMARATES.FieldID,LC_SMAPOSITIONS)).
                END.
                IF LC_Applicable <> "" THEN 
                   LC_Applicable = SUBSTRING(LC_Applicable,2,LENGTH(LC_APPLICABLE) - 1).
                IF SUBSTRING(PRODTMPL.ORDER,1,1) <> "-" THEN DO:
                RUN CreateDocDet (LC_CSection, "4C", LI_DocSeq,
                                  TRIM(STRING(LI_Paragraph,">>9")),
                                  (SUMRATES.CvrName /* + ":" */),
                                  TRIM(String(SUMRATES.SumIns,">>>,>>>,>>>,>>9")),
                                  (IF GC_CODIR = "SNA" THEN lc_applicable ELSE LC_WithDeduct), LC_CvrRef,SUMrates.cover).
                IF LC_DetailedAs <> "" THEN DO:
                   ASSIGN LI_DocSeq = LI_DocSeq + 1
                          LC_SDetailedAs = (IF LC_SDetailedAs <> "" THEN SUBSTR(LC_SDetailedAs,3) ELSE "").
                   RUN CreateDocDet (LC_CSection, "SUB", LI_DocSeq,
                                     LC_SDetailedAs, "","","","","").
       
                END.
                END.
                ELSE DO:
                   LI_Paragraph = LI_Paragraph - 1.
                END.
             END.
          END.
       END.
       ASSIGN LD_TotalPrem = LD_TotalPrem + LD_TotPrem.
   END.
   /* Total Sum at Risk */
   IF LL_PrintSAR THEN 
      ASSIGN LC_SMADetails = LC_SMADetails + CRLF + CRLF +
                             LC_HTotalSumatRisk + " (" + LC_CurCode + " " + TRIM(STRING(LD_RISAR,">>>,>>>,>>>,>>9")) + ")" +
                             CRLF.
   IF LL_SaveDocDet AND 
      LL_PrintSAR THEN DO:
      LI_DocSeq = LI_DocSeq + 1.
      /* RUN CreateDocDet (LC_CSection, "B", LI_DocSeq,"","","","","",""). */
      LC_Section = "S" + STRING(LI_RiskLoaded,"9999") + "SAR".
      RUN CreateDocDet (LC_Section, "SAR", 0,
                        LC_HTotalSumatRisk,
                        TRIM(STRING(LD_RISAR,">>>,>>>,>>>,>>9")),
                        "","","","").
      /* RUN CreateDocDet (LC_Section, "B", 1,"","","","","",""). */
   END.
    
   /* Build Attachements */
   LC_Program = GetProgram("insur\Attachmt.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, LC_DocType, LI_SubSerNo,
                          LI_Length, LL_SaveDocDet, yes, OUTPUT LC_Attachements).

   ASSIGN LC_SMADetails   = LC_SMADetails + CRLF + CRLF + (IF LENGTH(LC_SMADetails) < 15000 THEN 
                            SUBSTRING(lc_Attachements,1, 20000 - LENGTH(LC_SMADetails)) ELSE "")
          LL_ReBuildSMA   = no
          lc_Attachements = "".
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
   FOR EACH T-DOCDET:
       DELETE T-DOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeSummary MAIN-WIN 
PROCEDURE ComputeSummary :
/*------------------------------------------------------------------------------
  Purpose: Compute SMA Summary
------------------------------------------------------------------------------*/
DEF VAR LD_TotSI        AS DEC      NO-UNDO.
DEF VAR LD_TotPrem      AS DEC      NO-UNDO.
DEF VAR i               AS INT      NO-UNDO.

IF NOT LL_Recompute THEN RETURN "".

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotalPrem  = 0.
   CLOSE QUERY RATES-BRW.
   FOR EACH SUMRATES WHERE SUMRATES.FieldID = "$SUM",
       EACH CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                       AND CVRRATES.Cover   = SUMRATES.Cover NO-LOCK,
       EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_no  = POLCOM.Str_No
                       AND PRODTMPL.Cover   = SUMRATES.Cover NO-LOCK
         BY PRODTMPL.Order:
       ASSIGN LD_TotSI   = 0
              LD_TotPrem = 0.

       /* FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                       AND CVRRATES.Cover   = SUMRATES.Cover NO-LOCK NO-ERROR. */
       IF CVRRATES.SumIns > 0 THEN DO:
          ASSIGN SUMRATES.SumIns  = CVRRATES.SumIns
                 SUMRATES.Rate    = CVRRATES.Rate
                 SUMRATES.Premium = CVRRATES.Premium
                 SUMRATES.DedType = CVRRATES.DedType
                 SUMRATES.DedPct  = CVRRATES.DedPct
                 SUMRATES.DedMin  = CVRRATES.DedMin
                 SUMRATES.SMADesc = CVRRATES.SMADesc
                 LD_TotPrem       = CVRRATES.Premium
                 SUMRATES.CvrName = REPLACE(CVRRATES.CvrName ,"(*)", "") + " (*)".
       END.
       ELSE DO:
          FOR EACH SMARATES WHERE SMARATES.Cover = SUMRATES.Cover 
                              AND SUBSTR(SMARATES.FieldID,1,1) <> "$" NO-LOCK,
              EACH SMAFIELD WHERE SMAFIELD.FieldID = SMARATES.FieldID NO-LOCK,
              EACH SMATMP WHERE SMATMP.FieldID = SMAFIELD.FieldID NO-LOCK:
              IF SMARATES.SumIns  > 0 OR 
                 SMARATES.Premium > 0 THEN DO:
                 ASSIGN LD_TotSI      = LD_TotSI   + SMARATES.SumIns
                        LD_TotPrem    = LD_TotPrem + SMARATES.Premium.

              END.
          END. 
          ASSIGN SUMRATES.SumIns  = LD_TotSI
                 SUMRATES.Premium = LD_TotPrem
                 SUMRATES.CvrName = CVRRATES.CvrName
                 SUMRATES.Rate    = (IF LD_TotSI > 0 
                                        THEN ROUND(LD_TotPrem * 1000 / LD_TotSI, 3)
                                        ELSE 0).
       END.
       ASSIGN LD_TotalPrem = LD_TotalPrem + LD_TotPrem.
   END.
    
   FOR EACH SUMRATES NO-LOCK,
       EACH SMARATES WHERE SMARATES.FieldID = SUMRATES.FieldID
                       AND SMARATES.Cover   = SUMRATES.Cover:
       ASSIGN SMARATES.SumIns  = SUMRATES.SumIns
              SMARATES.Rate    = SUMRATES.Rate
              SMARATES.Premium = SUMRATES.Premium
              SMARATES.CvrName = SUMRATES.CvrName
              SMARATES.DedType = SUMRATES.DedType
              SMARATES.DedPct  = SUMRATES.DedPct
              SMARATES.DedMin  = SUMRATES.DedMin
              SMARATES.SMADesc = SUMRATES.SMADesc.
   END.
   ASSIGN LL_Recompute = no.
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
DEF INPUT  PARAMETER PC_Section  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_DetType  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_SeqNo    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Field1   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field2   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field3   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field4   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field5   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field6   AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   CREATE T-DOCDET.
   ASSIGN T-DOCDET.DocType     = LC_DocType
          T-DOCDET.Pol_SerNo   = POLCOM.Pol_SerNo
          T-DOCDET.Sub_SerNo   = LI_SubSerNo
          T-DOCDET.Det_Section = PC_Section
          T-DOCDET.Det_Seq     = PI_SeqNo
          T-DOCDET.Det_Type    = PC_DetType
          T-DOCDET.Det_Fld1    = PC_Field1
          T-DOCDET.Det_Fld2    = PC_Field2
          T-DOCDET.Det_Fld3    = PC_Field3
          T-DOCDET.Det_Fld4    = PC_Field4
          T-DOCDET.Det_Fld5    = PC_Field5
          T-DOCDET.Det_Fld6    = PC_Field6.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateNewSMA MAIN-WIN 
PROCEDURE CreateNewSMA :
/*------------------------------------------------------------------------------
  Purpose: Add a New SMA Record
------------------------------------------------------------------------------*/
DEF VAR LI_NewNo    AS INT   NO-UNDO.
DO TRANSACTION:
   FIND LAST POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
   IF AVAILABLE POLSMA THEN
      ASSIGN LI_NewNo = POLSMA.SMA_No + 1.
   ELSE
      ASSIGN LI_NewNo = 1.
   CREATE POLSMA.
   ASSIGN POLSMA.Pol_SerNo  = POLCOM.Pol_SerNo
          POLSMA.SMA_No     = LI_NewNo
          POLSMA.Risk_No    = 0
          POLSMA.SMA_Active = yes
          LI_RiskNo         = LI_NewNo
          LL_Updated        = yes.
END.
LL_Recompute = yes.
RUN OpenSMAQuery.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRates MAIN-WIN 
PROCEDURE CreateRates :
/* -----------------------------------------------------------
   Purpose: Create Rates Table of Selected SMA No. (LI_RiskNo)
-------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Product AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_StrNo   AS INT  NO-UNDO.

DEF VAR LC_List       AS CHAR NO-UNDO.
DEF VAR LC_Cover      AS CHAR NO-UNDO.
DEF VAR LI_NbrCovers  AS INT  NO-UNDO.
DEF VAR i             AS INT  NO-UNDO.
DEF VAR LI_CoverEntry AS INT  NO-UNDO.
DEF VAR LD_Rate       AS DEC  NO-UNDO.
DEF VAR LD_DefRate    AS DEC  NO-UNDO.
DEF VAR LL_Default    AS LOG  NO-UNDO.
DEF VAR LC_Type       AS CHAR NO-UNDO.
DEF VAR LD_SumIns     AS DEC  NO-UNDO.
DEF VAR LC_DedType    AS CHAR NO-UNDO.
DEF VAR LI_DedPct     AS INT  NO-UNDO.
DEF VAR LI_DedMin     AS INT  NO-UNDO.
DEF VAR LD_Premium    AS DEC  NO-UNDO.
DEF VAR LC_DefDedType AS CHAR NO-UNDO.
DEF VAR LI_DefDedPct  AS INT  NO-UNDO.
DEF VAR LI_DefDedMin  AS INT  NO-UNDO.

FOR EACH SMARATES:
    DELETE SMARATES.
END.
FOR EACH CVRRATES:
    DELETE CVRRATES.
END.
FOR EACH SUMRATES:
    DELETE SUMRATES.
END.
FOR EACH RIPRATES:
    DELETE RIPRATES.
END.

DO TRANSACTION:
  
  /* Creating R/I Path Records */
  FOR EACH PRODTMPL WHERE PRODTMPL.Product = PC_Product
                      AND PRODTMPL.Str_No  = PI_StrNo NO-LOCK,
      EACH CLOFBUS  OF PRODTMPL NO-LOCK
      BREAK BY PRODTMPL.Class_Code
            By PRODTMPL.Path_Acc:
      IF FIRST-OF(PRODTMPL.Path_Acc) THEN DO:
         FIND FIRST RIPATH WHERE RIPATH.Class_Code = PRODTMPL.Class_Code NO-LOCK NO-ERROR.
         IF AVAILABLE RIPATH THEN DO:
            CREATE RIPRATES.
            ASSIGN RIPRATES.FieldID    = "$RIP"
                   RIPRATES.Cover      = CLOFBUS.Class_Code + STRING(RIPATH.Path_Seq,"999") + STRING(PRODTMPL.Path_Acc,"9")
                   RIPRATES.CvrName    = CLOFBUS.Class_Desc
                   RIPRATES.Rate       = 0
                   RIPRATES.Class_Code = PRODTMPL.Class_Code
                   RIPRATES.Path_Seq   = RIPATH.Path_Seq
                   RIPRATES.Path_Acc   = PRODTMPL.Path_Acc
                   RIPRATES.DefRate    = no
                   RIPRATES.Premium    = 0
                   RIPRATES.SumIns     = 0. 
            CREATE SMARATES.
            ASSIGN SMARATES.FieldID    = "$RIP"
                   SMARATES.Cover      = CLOFBUS.Class_Code + STRING(RIPATH.Path_Seq,"999") + STRING(PRODTMPL.Path_Acc,"9")
                   SMARATES.CvrName    = CLOFBUS.Class_Desc
                   SMARATES.Rate       = 0
                   SMARATES.Class_Code = PRODTMPL.Class_Code
                   SMARATES.Path_Seq   = RIPATH.Path_Seq
                   SMARATES.Path_Acc   = PRODTMPL.Path_Acc
                   SMARATES.DefRate    = no
                   SMARATES.Premium    = 0
                   SMARATES.SumIns     = 0. 
         END.
         ELSE DO:
            MESSAGE "R/I Path for Class: " + PRODTMPL.Class_Code + " Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            IF NOT GL_Develop THEN RETURN "ERROR".
         END.
      END.
  END.      /* End Creating R/I Path Records */

  /* Creating Coverages Records */
  FOR EACH PRODTMPL WHERE PRODTMPL.Product = PC_Product
                      AND PRODTMPL.Str_No  = PI_StrNo NO-LOCK,
      EACH COVERAGE WHERE COVERAGE.Cover   = PRODTMPL.Cover NO-LOCK:
      FIND RIPRATES WHERE RIPRATES.Class_Code = PRODTMPL.Class_Code
                      AND RIPRATES.Path_Acc   = PRODTMPL.Path_Acc NO-LOCK.
      IF NOT AVAILABLE RIPRATES THEN DO:
         MESSAGE "R/I Path for: " + PRODTMPL.Class_Code SKIP
                 "a/c:" PRODTMPL.Path_Acc "Was Not Found" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      LC_Work = COVERAGE.Eng_Desc.
      IF LC_Lang = "1" AND COVERAGE.Frn_Desc <> ""
         THEN LC_Work = COVERAGE.Frn_Desc.
      ELSE
         IF LC_Lang = "2" AND COVERAGE.Arb_Desc <> ""
            THEN LC_Work = COVERAGE.Arb_Desc.
      
      /* Creating Coverages Rates Records */
      CREATE SMARATES.
      ASSIGN SMARATES.FieldID    = "$CVR"
             SMARATES.Cover      = PRODTMPL.Cover
             SMARATES.CvrName    = REPLACE(LC_Work, " (*)", "")
             SMARATES.Rate       = 0
             SMARATES.Class_Code = PRODTMPL.Class_Code
             SMARATES.Path_Seq   = RIPRATES.Path_Seq
             SMARATES.Path_Acc   = PRODTMPL.Path_Acc
             SMARATES.AddToSI    = (PRODTMPL.SAR_Formula = "0")
             SMARATES.DefRate    = no
             SMARATES.Premium    = 0
             SMARATES.SumIns     = 0. 
      CREATE CVRRATES.
      ASSIGN CVRRATES.FieldID    = "$CVR"
             CVRRATES.Cover      = PRODTMPL.Cover
             CVRRATES.CvrName    = REPLACE(LC_Work, " (*)", "")
             CVRRATES.Rate       = 0
             CVRRATES.Class_Code = PRODTMPL.Class_Code
             CVRRATES.Path_Seq   = RIPRATES.Path_Seq
             CVRRATES.Path_Acc   = PRODTMPL.Path_Acc
             CVRRATES.AddToSI    = (PRODTMPL.SAR_Formula = "0")
             CVRRATES.DefRate    = no
             CVRRATES.Premium    = 0
             CVRRATES.SumIns     = 0
             CVRRATES.DedType    = "0"
             CVRRATES.DedPct     = 0
             CVRRATES.DedMin     = 0.

      /* Creating Coverages Summary Records */
      CREATE SMARATES.
      ASSIGN SMARATES.FieldID    = "$SUM"
             SMARATES.Cover      = PRODTMPL.Cover
             SMARATES.CvrName    = REPLACE(LC_Work, " (*)", "")
             SMARATES.Rate       = 0
             SMARATES.Class_Code = PRODTMPL.Class_Code
             SMARATES.Path_Seq   = RIPRATES.Path_Seq
             SMARATES.Path_Acc   = PRODTMPL.Path_Acc
             SMARATES.AddToSI    = (PRODTMPL.SAR_Formula = "0")
             SMARATES.DefRate    = no
             SMARATES.Premium    = 0
             SMARATES.SumIns     = 0. 
      CREATE SUMRATES.
      ASSIGN SUMRATES.FieldID    = "$SUM"
             SUMRATES.Cover      = PRODTMPL.Cover
             SMARATES.CvrName    = REPLACE(LC_Work, " (*)", "")
             SUMRATES.Rate       = 0
             SUMRATES.Class_Code = PRODTMPL.Class_Code
             SUMRATES.Path_Seq   = RIPRATES.Path_Seq
             SUMRATES.Path_Acc   = PRODTMPL.Path_Acc
             SUMRATES.AddToSI    = (PRODTMPL.SAR_Formula = "0")
             SUMRATES.DefRate    = no
             SUMRATES.Premium    = 0
             SUMRATES.SumIns     = 0. 
  END. /* End Creating Coverages Records */
  
  /* Creating UDI Fields Records */
  FOR EACH SMATMP NO-LOCK,
      EACH SMAFIELD WHERE SMAFIELD.FieldID =  SMATMP.FieldID NO-LOCK:
      IF NOT SMAFIELD.GetSI THEN NEXT.

      FIND PRODSMA WHERE PRODSMA.FieldID = SMATMP.FieldID
                     AND PRODSMA.Product = PC_Product
                     AND PRODSMA.Str_No  = PI_StrNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODSMA THEN DO:
         MESSAGE "Field ID: " + SMATMP.FieldID + " was Not Found in" SKIP
                 "Product Design of: " + PC_Product + " Strategy# " +
                 STRING(PI_StrNo, ">>>9") SKIP(1)
                 "Please Inform System Administrator!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      ASSIGN LC_List      = PRODSMA.CoversList
             LI_NbrCovers = NUM-ENTRIES(LC_List).
      DO i = 1 TO LI_NbrCovers:
         ASSIGN LC_Cover = ENTRY(i,LC_List).
         FIND COVERAGE WHERE COVERAGE.Cover = LC_Cover NO-LOCK NO-ERROR.
         IF NOT AVAILABLE COVERAGE THEN DO:
            MESSAGE "Cover: " + LC_Cover + "was Not Found in Coverages!" SKIP(1)
                    "Please Inform System Administrator!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         FIND PRODTMPL WHERE PRODTMPL.Product = PC_Product
                         AND PRODTMPL.Str_No  = PI_StrNo
                         AND PRODTMPL.Cover   = LC_Cover NO-LOCK NO-ERROR.
         IF NOT AVAILABLE PRODTMPL THEN DO:
            MESSAGE "Cover: " + LC_Cover + "was Not Found for" SKIP
                    "Field ID: " + SMATMP.FieldID +
                    " in Product Design of: " PC_Product + " Strategy# " +
                    STRING(PI_StrNo, ">>>9") SKIP(1)
                    "Please Inform System Administrator!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         FIND RIPRATES WHERE RIPRATES.Class_Code = PRODTMPL.Class_Code
                         AND RIPRATES.Path_Acc   = PRODTMPL.Path_Acc NO-LOCK.
         IF NOT AVAILABLE RIPRATES THEN DO:
            MESSAGE "R/I Path for: " + PRODTMPL.Class_Code SKIP
                    "a/c:" PRODTMPL.Path_Acc "Was Not Found" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.

         ASSIGN LD_Rate    = DECIMAL(ENTRY(i, PRODSMA.RatesList))
                LL_Default = no.
         IF PRODTMPL.Prem_Type = "2" THEN       /* Flat Premium */
            LD_Rate = ROUND(LD_Rate * {&TO-POLICY-RATE}, LI_CurDec).

         IF LD_Rate > 0 THEN
            ASSIGN LL_Default = yes
                   LD_DefRate = LD_Rate.

         ASSIGN LC_DefDedType =         ENTRY(i, PRODSMA.DedType)
                LI_DefDedPct  = INTEGER(ENTRY(i, PRODSMA.DedPctList))
                LI_DefDedMin  = ROUND(INTEGER(ENTRY(i, PRODSMA.MinDedList)) * 
                                      {&TO-POLICY-RATE},0).
         
         /* SMATMP.Rates Structure: 
             Cover,Rate,Premium,DedType,DedPct,DedMin,Cover ... where:
             1 - Cover Code
             2 - Rate
             3 - Premium
             4 - DedType = Deductible type (0=n/a, 1=Any 1 Claim, 2=Any 1 Event
             5 - DedPct  = Deductible % if DedType <> "0" else 0
             6 - DedMin  = Min. Deductible if applicable (0 if DedType = "0")
         */
         ASSIGN LI_CoverEntry = LOOKUP(LC_Cover, SMATMP.Rates)
                LD_Rate = 0.
         IF LI_CoverEntry > 0 THEN DO:
            ASSIGN LD_Rate    = DECIMAL(ENTRY(LI_CoverEntry + 1, SMATMP.Rates))
                   LD_Premium = DECIMAL(ENTRY(LI_CoverEntry + 2, SMATMP.Rates))
                   LC_DedType =         ENTRY(LI_CoverEntry + 3, SMATMP.Rates)
                   LI_DedPct  = INTEGER(ENTRY(LI_CoverEntry + 4, SMATMP.Rates))
                   LI_DedMin  = INTEGER(ENTRY(LI_CoverEntry + 5, SMATMP.Rates))
                /* LD_SumIns  = (IF LD_Rate = 0 THEN 0 ELSE SMATMP.SumIns) -> Hide Rate 0 Covers */
                   LD_SumIns  = SMATMP.SumIns.  /* Show 0 Rates Covers */
         END.
         ELSE DO:
            ASSIGN LD_Rate    = 0
                   LD_Premium = 0
                   LC_DedType = "0"
                   LI_DedPct  = 0
                   LI_DedMin  = 0
                   LD_SumIns  = 0.
         END.
         /* IF LD_Rate > 0 OR LD_Premium > 0 OR LD_SumIns > 0 THEN
            MESSAGE "Rate:" LD_Rate SKIP
                    "Prem:" LD_Premium SKIP
                    " S/I:" LD_SumIns. */
         LC_Work = COVERAGE.Eng_Desc.
         IF LC_Lang = "1" AND COVERAGE.Frn_Desc <> ""
            THEN LC_Work = COVERAGE.Frn_Desc.
         ELSE
            IF LC_Lang = "1" AND COVERAGE.Arb_Desc <> ""
               THEN LC_Work = COVERAGE.Arb_Desc.
         CREATE SMARATES.
         ASSIGN SMARATES.FieldID     = SMATMP.FieldID
                SMARATES.Cover       = LC_Cover
                SMARATES.CvrName     = REPLACE(LC_Work, " (*)", "")
                SMARATES.Class_Code  = PRODTMPL.Class_Code
                SMARATES.Path_Seq    = RIPRATES.Path_Seq
                SMARATES.Path_Acc    = PRODTMPL.Path_Acc
                SMARATES.SumIns      = LD_SumIns
                SMARATES.AddToSI     = (PRODTMPL.SAR_Formula = "0")
                SMARATES.Rate        = LD_Rate
                SMARATES.Premium     = LD_Premium
                SMARATES.DedType     = LC_DedType
                SMARATES.DedPct      = LI_DedPct
                SMARATES.DedMin      = LI_DedMin
                SMARATES.DefRate     = LL_Default
                SMARATES.DefaultRate = LD_DefRate
                SMARATES.DefDedType  = LC_DefDedType 
                SMARATES.DefDedPct   = LI_DefDedPct
                SMARATES.DefDedMin   = LI_DefDedMin.
      END.
  END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateSMATMP MAIN-WIN 
PROCEDURE CreateSMATMP :
/* -----------------------------------------------------------
     Purpose:  Create SMATMP of Selected SMA No. (LI_RiskNo)
  Parameters:  INPUT PC_Product
               INPUT PC_SMAList
-------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Product AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_StrNo   AS INT  NO-UNDO.

DEF VAR LC_Value      AS CHAR  NO-UNDO.
DEF VAR LD_SumIns     AS DEC   NO-UNDO.
DEF VAR LC_RatesList  AS CHAR  NO-UNDO.
DEF VAR LL_Empty      AS LOG   NO-UNDO.

FOR EACH SMATMP:
    DELETE SMATMP.
END.

FOR EACH PRODSMA WHERE PRODSMA.Product = PC_Product 
                   AND PRODSMA.Str_No  = PI_StrNo NO-LOCK,
    EACH SMAFIELD WHERE SMAFIELD.FieldID = PRODSMA.FieldID NO-LOCK:
    FIND POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
                    AND POLSDATA.SMA_No    = LI_RiskNo
                    AND POLSDATA.FieldNo   = SMAFIELD.FieldNo NO-LOCK NO-ERROR.

    IF AVAILABLE POLSDATA THEN DO:
       ASSIGN LC_Value     = POLSDATA.FieldValue 
              LD_SumIns    = POLSDATA.SumIns
              LC_RatesList = POLSDATA.Rates.
    END.
    ELSE DO:
       ASSIGN LC_Value     = ""
              LD_SumIns    = 0
              LC_RatesList = "".
    END.


    IF LC_Lang = "0" THEN 
       LC_Work = SMAFIELD.EngLabel.
    ELSE
       IF LC_Lang = "1" THEN
          LC_Work = (IF SMAFIELD.FrnLabel = "" THEN SMAFIELD.EngLabel ELSE SMAFIELD.FrnLabel).
       ELSE
          LC_Work = (IF SMAFIELD.ArbLabel = "" THEN SMAFIELD.EngLabel ELSE SMAFIELD.ArbLabel).

    CREATE SMATMP.
    ASSIGN SMATMP.FieldID    = PRODSMA.FieldID
           SMATMP.FieldLabel = FILL(" ",PRODSMA.FieldLevel) + "- " + LC_Work
           SMATMP.FieldLevel = PRODSMA.FieldLevel
           SMATMP.FieldOrder = PRODSMA.FieldOrder
           SMATMP.FieldValue = LC_Value
           SMATMP.IsFilled   = ""
           SMATMP.Rates       = LC_RatesList        /* Effective Rates */
           SMATMP.SumIns      = LD_SumIns
           SMATMP.IsMandatory = PRODSMA.IsMandatory
           SMATMP.RatesList   = PRODSMA.RatesList   /* Default Rates */
           SMATMP.GetSI       = SMAFIELD.GetSI
           SMATMP.BrowseField = (IF SMATMP.GetSI 
                                    THEN TRIM(STRING(LD_SumIns, ">>>,>>>,>>>,>>>"))
                                    ELSE (LC_Value))
                                         /*(IF SMAFIELD.FieldType = "C" 
                                             THEN ENTRY(1,LC_Value, "-")
                                             ELSE LC_Value))*/
           SMATMP.HideItem    = no.


    IF SMAFIELD.FieldType <> "H" THEN DO:
       CASE SMAFIELD.FieldType:
            WHEN "V" THEN LL_Empty = (LD_SumIns = 0).
            WHEN "N" THEN LL_Empty = (DECIMAL(LC_Value) = 0) AND (LD_SumIns = 0).
            WHEN "D" THEN LL_Empty = (LC_Value = ? OR LC_Value = "") AND (LD_SumIns = 0).
            OTHERWISE     LL_Empty = (LC_Value = "") AND (LD_SumIns = 0).
       END.
       ASSIGN SMATMP.IsFilled = (IF LL_Empty THEN "N" ELSE "A") +
                                (IF SMATMP.GetSI THEN "0" ELSE "1").
    END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DebugSMARates MAIN-WIN 
PROCEDURE DebugSMARates :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  HIDE FRAME MAIN-FRAME.
  VIEW FRAME DEBUG-FRAME.
  DO WITH FRAME DEBUG-FRAME:
     OPEN QUERY BROWSE-1 FOR EACH SMARATES NO-LOCK.
     DISPLAY BROWSE-1
             Btn_Done.
     ENABLE  BROWSE-1
             Btn_Done.
  END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteItemData MAIN-WIN 
PROCEDURE DeleteItemData :
/*------------------------------------------------------------------------------
  Purpose:  Delete Selected Item Data
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF SMAFIELD.GetSI THEN DO:
      LL_Work = no.
      MESSAGE "Sure you want to Delete Data of:" SKIP
              LC_Label + "?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       UPDATE LL_Work IN WINDOW ACTIVE-WINDOW.
      IF NOT LL_Work THEN RETURN "ERROR".
   END.
   DO TRANSACTION:
      LL_Recompute = yes.
      FIND SMATMP WHERE RECID(SMATMP) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE SMATMP THEN RETURN "ERROR".
      ASSIGN SMATMP.FieldValue  = ""
             SMATMP.SumIns      = 0
             SMATMP.IsFilled    = "N"
             SMATMP.BrowseField = "".
      FIND SMATMP WHERE RECID(SMATMP) = MAIN-REC NO-LOCK NO-ERROR.
      LC_SMADetails = "".
      FOR EACH SMARATES WHERE SMARATES.FieldID = SMATMP.FieldID:
          IF INDEX (SMARATES.CvrName, "(*)") = 0 THEN
             ASSIGN SMARATES.SumIns  = 0
                    SMARATES.Rate    = 0
                    SMARATES.Premium = 0
                    SMARATES.DedMin  = 0
                    SMARATES.DedType = "0"
                    SMARATES.DedPct  = 0.
      END.
      ASSIGN LL_Work = ITEM-BRW:REFRESH()
             LC_Editor = "".
      IF SMAFIELD.FieldType <> "V" THEN DO:
         DISPLAY LC_Editor
            WITH FRAME MAIN-FRAME.
      END.
      LL_Updated = yes.
      APPLY "ENTRY" TO ITEM-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteRisk MAIN-WIN 
PROCEDURE DeleteRisk :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you want to Delete Selected" SKIP
           "Subject Matter Assured Record?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN LC_Label = "Saving Risk, Please Wait...".
   DISPLAY LC_Label WITH FRAME MAIN-FRAME.
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
      FIND POLSMA WHERE RECID(POLSMA) = POLSMA-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLSMA THEN DO:
         MESSAGE "Record is Currently Locked by another" SKIP 
                 "User, please try sometimes later!"
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO, RETURN "ERROR".
      END.
      FOR EACH POLSDATA WHERE POLSDATA.Pol_SerNo = POLSMA.Pol_SerNo
                          AND POLSDATA.SMA_No    = POLSMA.SMA_No:
          DELETE POLSDATA.
      END.
      FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLSMA.Pol_SerNo
                        AND POLATM.SMA_No    = POLSMA.SMA_No:
          DELETE POLATM.
      END.
      DELETE POLSMA.
      RUN UpdateNbrRisks.
      ASSIGN LL_Updated = yes
             LI_RiskNo  = 1.
      RUN LoadSMAData (LI_RiskNo).
      IF RETURN-VALUE = "ERROR" THEN DO:
         RUN LoadSMAData (LI_LoadedRisk).
         FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                       AND POLSMA.SMA_NO    = LI_LoadedRisk NO-LOCK NO-ERROR.
         ASSIGN POLSMA-REC        = RECID(POLSMA)
                POLSMA-LOADED-REC = POLSMA-REC.
      END.
      ELSE
         ASSIGN LI_LoadedRisk = LI_RiskNo.

      ASSIGN ITEM-BRW:TOOLTIP = " Risk# " + TRIM(STRING(LI_LoadedRisk,">>>>9")) +
                                " Underwriting Items"
             ITEM-BRW:HELP = "Select " + ITEM-BRW:TOOLTIP
             SMATMP.FieldLabel:LABEL IN BROWSE ITEM-BRW = ITEM-BRW:TOOLTIP.
      RISKS-BRW:REFRESH().
      REPOSITION RISKS-BRW TO RECID POLSMA-REC NO-ERROR.
      LI_SMARowID = RISKS-BRW:GET-REPOSITIONED-ROW().
      RISKS-BRW:SELECT-FOCUSED-ROW().
      RISKS-BRW:SET-REPOSITIONED-ROW(LI_SMARowID, "CONDITIONAL").
      RUN OpenItemQuery. 
   END.
   ASSIGN LI_RiskNo = 1
          LL_Recompute = yes
          LL_RebuildSMA = yes.
   RUN OpenSMAQuery.
   ASSIGN LC_Label = ""
          LC_Label:VISIBLE = no.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpDocDet MAIN-WIN 
PROCEDURE DumpDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_SaveHelp     AS CHAR NO-UNDO.
DEF VAR LC_SMASection   AS CHAR NO-UNDO.

ASSIGN LC_SMASection = "S" + STRING(POLSMA.SMA_No,"9999").
OUTPUT TO VALUE(GC_Dir + "DocDet.d").
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-DOCDET WHERE T-DOCDET.Det_Section BEGINS LC_SMASection NO-LOCK:
       EXPORT T-DOCDET.
   END.
   OUTPUT CLOSE.
   ASSIGN LC_SaveHelp = LC_RisksHelp
          LL_Work = LC_RisksHelp:READ-FILE(GC_Dir + "DocDet.d")
          LC_SMADump = LC_RisksHelp:SCREEN-VALUE
          LC_RisksHelp:SCREEN-VALUE = LC_SaveHelp
          LC_SaveHelp = "".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditItem MAIN-WIN 
PROCEDURE EditItem :
/*------------------------------------------------------------------------------
  Purpose:  Edit Selected Item
------------------------------------------------------------------------------*/
DEF VAR LC_Value      AS CHAR  NO-UNDO.
DEF VAR LD_SumIns     AS DEC   NO-UNDO.
DEF VAR LL_Cancel     AS LOG   NO-UNDO.
DEF VAR LL_Empty     AS LOG   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF POLSMA.Risk_No = 0 THEN DO:
      MESSAGE "Please Define the Subject Matter Assured" SKIP
              "Risk Category First. To do so, Select the" SKIP(1)
              "Subject Matter Assured and Press [ Enter ]"
         VIEW-AS ALERT-BOX WARNING.
      APPLY "ENTRY" TO RISKS-BRW.
      RETURN "ERROR".
   END.
   IF POLCOM.Policy_Seq > 0 AND
      SMAFIELD.FieldEditMode = "3" THEN DO:
      MESSAGE "You may Not Change this Value!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO ITEM-BRW.
      RETURN "ERROR".
   END.
   ASSIGN LC_Lang    = POLCOM.Lang
          LL_Updated = yes
          LC_Value   = SMATMP.FieldValue 
          LD_SumIns  = SMATMP.SumIns
          LC_Program = GetProgram("insur\InpSMAF.w", GL_Develop).
   RUN VALUE(LC_Program)(BUFFER SMAFIELD,
                         BUFFER POLCOM,
                         LC_CurCode,
                         LC_Lang,
                         OUTPUT LL_Cancel,
                         INPUT-OUTPUT LC_Value,
                         INPUT-OUTPUT LD_SumIns).
   IF LL_Cancel THEN RETURN "ERROR".


   DO TRANSACTION:
      FIND SMATMP WHERE RECID(SMATMP) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT.
      IF NOT AVAILABLE SMATMP THEN RETURN "ERROR".

      ASSIGN SMATMP.FieldValue  = LC_Value
             SMATMP.SumIns      = LD_SumIns
             LL_Recompute       = yes
             LL_ReBuildSMA      = yes.
      CASE SMAFIELD.FieldType:
           WHEN "V" THEN LL_Empty = (LD_SumIns = 0).
           WHEN "N" THEN LL_Empty = (DECIMAL(LC_Value) = 0) AND (LD_SumIns = 0).
           WHEN "D" THEN LL_Empty = (LC_Value = ? OR LC_Value = "") AND (LD_SumIns = 0).
           OTHERWISE     LL_Empty = (LC_Value = "") AND (LD_SumIns = 0).
      END.
      ASSIGN SMATMP.IsFilled    = (IF LL_Empty THEN "N" ELSE "A") +
                                  (IF SMATMP.GetSI THEN "0" ELSE "1")
             SMATMP.BrowseField = (IF SMATMP.GetSI 
                                      THEN TRIM(STRING(LD_SumIns, ">>>,>>>,>>>,>>>"))
                                      ELSE (LC_Value)). 
                                           /*(IF SMAFIELD.FieldType = "C" 
                                               THEN ENTRY(1,LC_Value, "-")
                                               ELSE LC_Value)).*/

   FIND SMATMP WHERE RECID(SMATMP) = MAIN-REC NO-LOCK NO-ERROR.
      ITEM-BRW:REFRESH().
      IF INDEX("CET",SMAFIELD.FieldType) > 0 THEN DO:
         RUN SetValue (SMAFIELD.FieldType, 
                       SMATMP.FieldValue, 
                       SMAFIELD.FieldFormat, 
                       OUTPUT LC_Editor).
         DISPLAY LC_Editor
            WITH FRAME MAIN-FRAME.
      END.
   END.
   LC_SMADetails = "".
   IF LL_Advance THEN DO:
      GET NEXT ITEM-BRW NO-LOCK.
      IF AVAILABLE SMATMP THEN DO:
         MAIN-REC = RECID(SMATMP).
         REPOSITION ITEM-BRW TO RECID MAIN-REC NO-ERROR.
      END.   
   END.
   APPLY "VALUE-CHANGED" TO ITEM-BRW.
   APPLY "ENTRY" TO ITEM-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditRisk MAIN-WIN 
PROCEDURE EditRisk :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Cancel     AS LOG  NO-UNDO.
DEF VAR cAction       AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   cAction = (IF LL_EditSubject THEN "Edit" ELSE P_Action).
   RUN insur\InpSMAdr.w (BUFFER PRODUCT,
                         BUFFER POLSMA,
                         BUFFER POLCOM,
                         LC_MainCoB,
                         cAction,
                         OUTPUT LL_Cancel).
   ASSIGN LL_Updated = yes
          LL_Recompute = yes.
   RISKS-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO RISKS-BRW.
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
  DISPLAY LL_Amendment LL_Renewal LL_ShowAll LL_Advance LC_CurCode LL_SumShowAll 
          LC_RiskDesc LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Policy_No POLCOM.Policy_Seq 
          POLCOM.Inception POLCOM.Product POLCOM.Proposal POLCOM.Expiry 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Reports POLCOM.Rec_Type LL_Amendment POLCOM.OldSystem LL_Renewal 
         LL_ShowAll LL_SIOnly B_Edit B_Delete B_Help B_Done ITEM-BRW LL_Advance 
         BN_RIPath BN_Rates BN_Summary Bn_LoadSMA B_Add RISKS-BRW B_SMAEdit 
         B_SMADelete B_Undo B_ViewErrors B_Search BN_SaveSMA 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  ENABLE BROWSE-1 Btn_Done 
      WITH FRAME DEBUG-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-DEBUG-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExpandItem MAIN-WIN 
PROCEDURE ExpandItem :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Level  AS INT   NO-UNDO.
DEF VAR LR_RECID  AS RECID NO-UNDO.
DEF VAR LL_Hide   AS LOG   NO-UNDO.
DEF VAR LI_Skip   AS INT   NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work   = SMATMP.FieldOrder
          LI_Level  = SMATMP.FieldLevel
          LR_RECID  = RECID(SMATMP)
          LL_Work   = no
          LL_Hide   = (INDEX(SMATMP.FieldLabel, "+") = 0)
          LI_Skip   = 999999.
   FOR EACH SMATMP WHERE SMATMP.FieldOrder > LI_Work:
       IF SMATMP.FieldLevel <= LI_Level THEN LEAVE.
       IF SMATMP.FieldLevel > LI_Skip THEN NEXT.
       IF LL_HIDE <> SMATMP.HideItem THEN DO:
          ASSIGN SMATMP.HideItem = LL_Hide
                 LL_Work = yes.
          IF INDEX(SMATMP.FieldLabel,"+") > 0 THEN
             LI_Skip = SMATMP.FieldLevel.
          ELSE
             LI_Skip = 999999.
       END.
   END.
   IF LL_Work THEN DO:
      FIND SMATMP WHERE RECID(SMATMP) = LR_RECID.
      IF INDEX(SMATMP.FieldLabel,"+") = 0 THEN
         ASSIGN SMATMP.FieldLabel = FILL(" ",SMATMP.FieldLevel) + "+ " + 
                                    LEFT-TRIM(SMATMP.FieldLabel," -").
      ELSE
         ASSIGN SMATMP.FieldLabel = FILL(" ",SMATMP.FieldLevel) + "- " +
                                    LEFT-TRIM(REPLACE(SMATMP.FieldLabel,"+","")).
      OPEN QUERY ITEM-BRW
             FOR EACH SMATMP   WHERE SMATMP.IsFilled <= LC_ShowAll 
                                 AND SMATMP.HideItem = no NO-LOCK,
                 EACH SMAFIELD WHERE SMAFIELD.FieldID = SMATMP.FieldID NO-LOCK.
      REPOSITION ITEM-BRW TO RECID LR_RECID NO-ERROR.
      LI_Work = ITEM-BRW:GET-REPOSITIONED-ROW().
      ITEM-BRW:SELECT-FOCUSED-ROW().
      ITEM-BRW:SET-REPOSITIONED-ROW(LI_Work,"CONDITIONAL").
   END.
   APPLY "VALUE-CHANGED" TO SELF.
   APPLY "ENTRY" TO ITEM-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetSMARisk MAIN-WIN 
PROCEDURE GetSMARisk :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF POLSMA.Risk_No = 0 THEN DO:
      LC_RiskDesc = "*** Undefined ***".
      DISPLAY LC_RiskDesc WITH FRAME MAIN-FRAME.
      APPLY "CHOOSE" TO B_SMAEdit.
   END.
   ELSE DO:
      FIND COBRISK WHERE COBRISK.Class_Code = LC_MainCoB
                     AND COBRISK.Risk_No    = POLSMA.Risk_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COBRISK THEN
         ASSIGN LC_RiskDesc = "*** Not Found ***".
      ELSE
         ASSIGN LC_RiskDesc = COBRISK.Risk_Name.
   END.
   DISPLAY LC_RiskDesc WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseWindow MAIN-WIN 
PROCEDURE InitialiseWindow :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
 DO WITH FRAME MAIN-FRAME:
    ASSIGN LL_Advance:SENSITIVE = (P_Action <> "View" AND LL_CanEdit)
           LL_ShowAll = yes
           LL_SIOnly  = no
           LL_SIOnly:VISIBLE = no
           LC_Work = "insur\PolSma" + GC_Language + ".hlp".
    IF SEARCH(LC_Work) = ? THEN
       LC_Work = "insur\PolSma0.hlp".
    CVR-Help:READ-FILE(LC_Work).

    ASSIGN LC_Work = "insur\PolRsk" + GC_Language + ".hlp".
    IF SEARCH(LC_Work) = ? THEN
       LC_Work = "insur\PolRsk0.hlp".
    LC_RskHelpFile = LC_Work.
    
    IF NOT AVAILABLE SMATMP THEN DO:
       MESSAGE "Subject Matter Assured Design was Not Found!"
          VIEW-AS ALERT-BOX ERROR.
       APPLY "CLOSE" TO THIS-PROCEDURE.
    END.
    /* Load Default Rates Silently, if any */
    FIND PRODRATE WHERE PRODRATE.Product = POLCOM.Product
                    AND PRODRATE.SeqNo = 0 NO-LOCK NO-ERROR.
    IF AVAILABLE PRODRATE THEN DO:
       RUN LoadCoverRates (-1). 
    END.
    GET FIRST ITEM-BRW NO-LOCK.
    REPOSITION ITEM-BRW TO RECID RECID(SMATMP) NO-ERROR.
    LI_Work = ITEM-BRW:GET-REPOSITIONED-ROW().
    ITEM-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
    RUN GetSMARisk.
    APPLY "ENTRY" TO ITEM-BRW.
 END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ITEM-BRW-VALUE-CHANGED MAIN-WIN 
PROCEDURE ITEM-BRW-VALUE-CHANGED :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LL_Expandable    AS LOG      NO-UNDO.
DEF VAR LD_ItemSI        AS DEC      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE SMATMP THEN DO:
      ASSIGN MAIN-REC = RECID(SMATMP)
             LC_RisksHelp:VISIBLE = no
             LC_TmpFieldID = SMATMP.FieldID
             LD_ItemSI     = SMATMP.SumIns
             RATES-BRW:TOOLTIP = SMAFIELD.EngLabel + " Coverages"
             B_Reports:SENSITIVE   = yes
             LC_Editor = ""
             LL_Expandable = (SUBSTR(LEFT-TRIM(SMATMP.FieldLabel),1,1) = "+").
      /*ITEM-BRW:SELECT-FOCUSED-ROW().*/
      IF LL_Expandable THEN
         ITEM-BRW:TOOLTIP = "Right-Click on Item to Expand". /* "Double-Click on Item to Expand".*/
      ELSE
         ITEM-BRW:TOOLTIP = "Underwriting Data Item".
      IF SMAFIELD.FieldType = "H" THEN DO:
         ASSIGN B_Edit:SENSITIVE   = no
                B_Delete:SENSITIVE = no
                LC_Label:VISIBLE   = no
                LC_Editor:TOOLTIP  = ""
                LC_Editor:VISIBLE  = no
                RATES-BRW:VISIBLE  = no
                BYCVR-BRW:VISIBLE  = no
                LC_Header:VISIBLE  = no
                LL_SumShowAll:VISIBLE = no
                SMATMP.BrowseField:LABEL IN BROWSE ITEM-BRW  = " "
                SMATMP.BrowseField:LABEL-FGCOLOR IN BROWSE ITEM-BRW = 0
                SMATMP.BrowseField:LABEL-BGCOLOR IN BROWSE ITEM-BRW = 8.
      END.
      ELSE DO:
         ASSIGN LC_Label = (IF LC_Lang = "0" THEN SMAFIELD.EngLabel
                               ELSE (IF LC_Lang = "1" THEN SMAFIELD.FrnLabel
                                        ELSE SMAFIELD.ArbLabel))
                LC_Label = (IF LL_Expandable THEN "(+) " ELSE "") + 
                           (IF LC_Label = "" THEN SMAFIELD.EngLabel ELSE LC_Label)
                B_Edit:SENSITIVE   = (LL_CanEdit AND (P_Action = "Edit")) OR 
                                     (P_Action = "View" AND LL_EditSubject)
                B_Delete:SENSITIVE = LL_CanEdit AND P_Action = "Edit"
                LC_Label:SCREEN-VALUE = LC_Label
                LC_Label:VISIBLE  = yes
                LC_Header:VISIBLE = SMAFIELD.GetSI
                RATES-BRW:BGCOLOR = 15
                RATES-BRW:VISIBLE = SMAFIELD.GetSI AND LD_ItemSI > 0
                LL_SumShowAll:VISIBLE = SMAFIELD.GetSI.
             /* BYCVR-BRW:VISIBLE = SMAFIELD.GetSI AND LD_ItemSI > 0. */
         IF INDEX("CET",SMAFIELD.FieldType) > 0 THEN DO:
            RUN SetValue (SMAFIELD.FieldType, 
                          SMATMP.FieldValue, 
                          SMAFIELD.FieldFormat, 
                          OUTPUT LC_Editor).
            ASSIGN LC_Editor:TOOLTIP   = SMAFIELD.EngLabel.
                   LC_Editor:SENSITIVE = yes.
            DISPLAY LC_Editor
               WITH FRAME MAIN-FRAME.
         END.
         ELSE DO:
            IF SMAFIELD.FieldAssist <> "" THEN DO:
               ASSIGN LC_Editor = SMAFIELD.FieldAssist
                      LC_Editor:TOOLTIP = SMAFIELD.EngLabel + " Field Help"
                      LC_Editor:VISIBLE = yes.
               DISPLAY LC_Editor
                  WITH FRAME MAIN-FRAME.
            END.
            ELSE DO:
               ASSIGN LC_Editor:VISIBLE = no.
            END.
         END.
         IF SMAFIELD.GetSI THEN DO:
            ASSIGN SMATMP.BrowseField:LABEL IN BROWSE ITEM-BRW  = " Sum Ins/" + LC_CurCode
                   SMATMP.BrowseField:LABEL-FGCOLOR IN BROWSE ITEM-BRW = 12
                   SMATMP.BrowseField:LABEL-BGCOLOR IN BROWSE ITEM-BRW = 14.
            IF SMATMP.SumIns > 0 THEN DO:
               CLOSE QUERY RATES-BRW.
               IF LL_SumShowAll THEN
                  OPEN QUERY RATES-BRW
                         FOR EACH SMARATES WHERE SMARATES.FieldID = SMATMP.FieldID
                                              NO-LOCK.
               ELSE
                  OPEN QUERY RATES-BRW
                         FOR EACH SMARATES WHERE SMARATES.FieldID = SMATMP.FieldID
                                             AND (SMARATES.SumIns  > 0 OR
                                                  SMARATES.Premium > 0) NO-LOCK.
               ASSIGN RATES-BRW:SENSITIVE = yes
                      BYCVR-BRW:VISIBLE = no.
               /* APPLY "VALUE-CHANGED" TO RATES-BRW. */
               ASSIGN SMARATES.CvrName:LABEL   IN BROWSE RATES-BRW = SMAFIELD.EngLabel + " Coverages".
            END.
            ELSE DO:
               ASSIGN RATES-BRW:VISIBLE = no
                      BYCVR-BRW:VISIBLE = no.
            END.
         END.
         ELSE
            ASSIGN SMATMP.BrowseField:LABEL IN BROWSE ITEM-BRW  = " V a l u e"
                   SMATMP.BrowseField:LABEL-FGCOLOR IN BROWSE ITEM-BRW = 0
                   SMATMP.BrowseField:LABEL-BGCOLOR IN BROWSE ITEM-BRW = 8.
            
      END.
      IF LL_Expandable THEN
         MENU-ITEM m_ExpandItem:LABEL IN MENU POPUP-MENU-ITEM-BRW  = "E&xpand Item".
      ELSE
         MENU-ITEM m_ExpandItem:LABEL IN MENU POPUP-MENU-ITEM-BRW  = "Collapse Item".

      ASSIGN MENU-ITEM m_EditItem:SENSITIVE IN MENU POPUP-MENU-ITEM-BRW    = B_Edit:SENSITIVE
             MENU-ITEM m_DeleteItem:SENSITIVE IN MENU POPUP-MENU-ITEM-BRW  = B_Delete:SENSITIVE
             MENU-ITEM m_SetRates:SENSITIVE IN MENU POPUP-MENU-ITEM-BRW    = BN_Rates:SENSITIVE
             MENU-ITEM m_ShowSummary:SENSITIVE IN MENU POPUP-MENU-ITEM-BRW = BN_Summary:SENSITIVE
             MENU-ITEM m_ShowRI:SENSITIVE IN MENU POPUP-MENU-ITEM-BRW      = BN_RIPath:SENSITIVE.
      
   END.
   ELSE DO:
      ASSIGN LC_TmpFieldID = ""
             B_Reports:SENSITIVE = no.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadCoverRates MAIN-WIN 
PROCEDURE LoadCoverRates :
/* -----------------------------------------------------------
     Purpose:  Load Product Cover Rates Table into CVRRATES
  Parameters:  Seq.#
-------------------------------------------------------------*/
DEF INPUT PARAMETER P_Seq       AS INT NO-UNDO.
DEF VAR             i           AS INT NO-UNDO.
DEF VAR             LL_SI       AS LOG NO-UNDO INIT no.
DEF VAR             LD_SumIns   AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
 IF P_Seq >= 0 THEN DO:    /* User Selected Table */
    FOR EACH CVRRATES NO-LOCK:
        IF CVRRATES.SumIns > 0 THEN LL_SI   = yes.
    END.
    LL_SI = no.
    /*
    IF LL_SI THEN DO:
       LL_Work = no.
       MESSAGE "Some Coverages contain Sum Insured Amounts" SKIP
               "Disregard these Coverages Rates?" SKIP(1)
               "Yes = Rate will NOT be Changed" SKIP
               "No  = Rate and Premium ONLY will be Changed" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        UPDATE LL_Work IN WINDOW ACTIVE-WINDOW.
       LL_SI = LL_Work.
    END. */
 END.    

 FIND PRODRATE WHERE PRODRATE.Product = POLCOM.Product
                 AND PRODRATE.SeqNo = (IF P_Seq < 0 THEN 0 ELSE P_Seq)
                  NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODRATE THEN RETURN "ERROR".
 ASSIGN LI_Work = NUM-ENTRIES(PRODRATE.CvrList).
 /* DEBUGGING CODE
 MESSAGE PRODRATE.CvrList SKIP
         PRODRATE.SIList  SKIP
         PRODRATE.RateList SKIP
         PRODRATE.DedTypeList SKIP
         PRODRATE.DedPctList SKIP
         PRODRATE.DedMinList. */
         
 DO i = 1 TO LI_Work:
    FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                    AND CVRRATES.Cover = ENTRY(i, PRODRATE.CvrList) NO-ERROR.
    IF NOT AVAILABLE CVRRATES THEN NEXT.

    FIND SMARATES WHERE SMARATES.FieldID = CVRRATES.FieldID
                    AND SMARATES.Cover   = CVRRATES.Cover.
    IF CVRRATES.SumIns  > 0 AND LL_SI THEN NEXT.

    FIND PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                    AND PRODTMPL.Str_No  = POLCOM.Str_No
                    AND PRODTMPL.Cover   = CVRRATES.Cover NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODTMPL THEN DO:
       MESSAGE "Could not Find Template Record for Cover" CVRRATES.Cover SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       NEXT.
    END.
    ASSIGN LD_SumIns = DECIMAL(ENTRY(i, PRODRATE.SIList)).
    IF LD_SumIns > 0 THEN        /* Gobally Define Coverage */
       ASSIGN CVRRATES.CvrName = REPLACE(CVRRATES.CvrName, "(*)","") + " (*)"
              CVRRATES.SumIns  = LD_SumIns.

    IF PRODTMPL.Prem_Type = "2" THEN        /* Flat Premium */
       ASSIGN CVRRATES.Premium = DECIMAL(ENTRY(i, PRODRATE.RateList))
              CVRRATES.Rate    = (IF CVRRATES.SumIns = 0 THEN 0
                                     ELSE (ROUND(CVRRATES.Premium * 1000 / CVRRATES.SumIns,3))) 
              CVRRATES.DedType =         ENTRY(i, PRODRATE.DedTypeList)
              CVRRATES.DedPct  = INTEGER(ENTRY(i, PRODRATE.DedPctList))
              CVRRATES.DedMin  = INTEGER(ENTRY(i, PRODRATE.DedMinList)).
    ELSE
       ASSIGN CVRRATES.Rate    = DECIMAL(ENTRY(i, PRODRATE.RateList))
              CVRRATES.DefaultRate = CVRRATES.Rate
              CVRRATES.Premium = ROUND(CVRRATES.SumIns * CVRRATES.Rate / 1000, LI_CurDec)
              CVRRATES.DedType =         ENTRY(i, PRODRATE.DedTypeList)
              CVRRATES.DedPct  = INTEGER(ENTRY(i, PRODRATE.DedPctList))
              CVRRATES.DedMin  = INTEGER(ENTRY(i, PRODRATE.DedMinList)).

    ASSIGN SMARATES.CvrName = CVRRATES.CvrName
           SMARATES.SumIns  = CVRRATES.SumIns
           SMARATES.Rate    = CVRRATES.Rate
           SMARATES.Premium = CVRRATES.Premium
           SMARATES.DedType = CVRRATES.DedType
           SMARATES.DedPct  = CVRRATES.DedPct
           SMARATES.DedMin  = CVRRATES.DedMin.
 END.
 /* Update Fields Cover Records */
 FOR EACH SMARATES WHERE SUBSTR(SMARATES.FieldID,1,1) <> "$",
                   /*AND SMARATES.SumIns > 0
                     AND SMARATES.DefRate = no, */
     EACH CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                     AND CVRRATES.Cover = SMARATES.Cover NO-LOCK:
     IF CVRRATES.SumIns > 0 THEN DO:    /* Gobally Define Coverage */
        ASSIGN SMARATES.CvrName = REPLACE(SMARATES.CvrName, "(*)","") + " (*)"
               SMARATES.SumIns  = CVRRATES.SumIns
               SMARATES.Rate    = CVRRATES.Rate
               SMARATES.Premium = CVRRATES.Premium
               SMARATES.DedType = CVRRATES.DedType
               SMARATES.DedPct  = CVRRATES.DedPct
               SMARATES.DedMin  = CVRRATES.DedMin.
     END.
     ELSE DO:                         /* Default Rate or Premium Only */
        IF CVRRATES.Rate > 0 THEN
           ASSIGN SMARATES.Rate    = CVRRATES.Rate
                  SMARATES.Premium = ROUND(SMARATES.SumIns * SMARATES.Rate / 1000, LI_CurDec).
        ELSE                          /* Flat Premium w/o Sum Insured */
           ASSIGN SMARATES.Rate    = 0
                  SMARATES.SumIns  = 0
                  SMARATES.Premium = CVRRATES.Premium.
     END.
 END.
 IF P_Seq >= 0 THEN DO:
    ASSIGN LL_WORK = RATES-BRW:REFRESH().
    MESSAGE "Rates Table:" REPLACE(PRODRATE.RatesDesc,("$" + POLCOM.Product),"") SKIP
            "was Successfully Loaded." SKIP(1)
       VIEW-AS ALERT-BOX INFORMATION.
 END.
END.
LL_Updated = yes.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadSMAData MAIN-WIN 
PROCEDURE LoadSMAData :
/*------------------------------------------------------------------------------
  Purpose: Load SMA data FROM POLSDATA and Save it in TEMP-TABLEs
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_SMANo    AS INT  NO-UNDO.
DEF VAR LC_Type                 AS CHAR NO-UNDO.
DEF VAR LC_Cover                AS CHAR NO-UNDO.
DEF VAR i                       AS INT  NO-UNDO.
DEF VAR LD_SumIns               AS DEC  NO-UNDO.
DEF VAR LD_Rate                 AS DEC  NO-UNDO.
DEF VAR LD_Premium              AS DEC  NO-UNDO.
DEF VAR LC_DedType              AS CHAR NO-UNDO.
DEF VAR LI_DedPct               AS INT  NO-UNDO.
DEF VAR LI_DedMin               AS INT  NO-UNDO.
DEF VAR LC_SMADesc              AS CHAR NO-UNDO.
DEF VAR LL_NewSMA               AS LOG  NO-UNDO.
DEF VAR LD_RISAR                AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
ASSIGN LL_NewSMA = no
       LI_RiskLoaded = PI_SMANo.
FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo AND
                  POLSMA.SMA_No    = PI_SMANo NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLSMA THEN DO:
   CREATE POLSMA.
   ASSIGN POLSMA.Pol_SerNo  = POLCOM.Pol_SerNo
          POLSMA.SMA_No     = PI_SMANo
          POLSMA.Risk_No    = 0
          POLSMA.SMA_Active = yes
          LL_NewSMA         = yes.
END.
ASSIGN LI_RiskNo         = PI_SMANo.
       POLSMA-LOADED-REC = RECID(POLSMA).
RUN CreateSMATMP (POLCOM.Product, POLCOM.Str_No).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
RUN CreateRates  (POLCOM.Product, POLCOM.Str_No).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

/* Load Globally Defined Coverages */
IF POLSMA.CoversList <> "" THEN DO:
   /* ASSIGN LI_Work = NUM-ENTRIES(POLSMA.CoversList, "|"). */
   ASSIGN LI_Work = NUM-ENTRIES(POLSMA.CoversList).

   DO i = 1 TO LI_Work:
      /* ASSIGN LC_Work    = ENTRY(i,POLSMA.CoversList, "|")
             LC_Cover   =         ENTRY(1,LC_Work)
             LD_SumIns  = DECIMAL(ENTRY(2,LC_Work))
             LD_Rate    = DECIMAL(ENTRY(3,LC_Work))
             LD_Premium = DECIMAL(ENTRY(4,LC_Work))
             LC_DedType =         ENTRY(5,LC_Work)
             LI_DedPct  = INTEGER(ENTRY(6,LC_Work))
             LI_DedMin  = INTEGER(ENTRY(7,LC_Work)). */
      ASSIGN LC_Cover   = ENTRY(i,POLSMA.CoversList)
             LD_SumIns  = 0
             LD_Rate    = 0
             LD_Premium = 0
             LC_DedType = "0"
             LI_DedPct  = 0
             LI_DedMin  = 0
             LC_SMADesc = "".

      FIND PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                      AND PRODTMPL.Str_No  = POLCOM.Str_No
                      AND PRODTMPL.Cover   = LC_Cover NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODTMPL THEN NEXT.

      FIND POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                      AND POLATM.SMA_No    = PI_SMANo
                      AND POLATM.Cover     = LC_Cover NO-LOCK NO-ERROR.
      IF AVAILABLE POLATM THEN
         ASSIGN LD_SumIns  = POLATM.SI_Amt 
                LD_Rate    = POLATM.Prm_Rate 
                LD_Premium = POLATM.AnnCvrPrem
                LC_DedType = POLATM.Deduct_Mode
                LI_DedPct  = POLATM.Deduct_Pct
                LI_DedMin  = POLATM.Deduct_Min
                LC_SMADesc = POLATM.SMAData.
      
      FIND SMARATES WHERE SMARATES.FieldID = "$CVR"
                      AND SMARATES.Cover   = LC_Cover.
      IF LD_SumIns > 0 THEN
         ASSIGN SMARATES.CvrName = SMARATES.CvrName + " (*)"
                SMARATES.SumIns  = LD_SumIns
                SMARATES.Rate    = LD_Rate
                SMARATES.Premium = LD_Premium
                SMARATES.DedType = LC_DedType
                SMARATES.DedPct  = LI_DedPct
                SMARATES.DedMin  = LI_DedMin
                SMARATES.SMADesc = LC_SMADesc.
      FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                      AND CVRRATES.Cover   = LC_Cover.
      ASSIGN CVRRATES.SumIns  = LD_SumIns
             CVRRATES.Rate    = LD_Rate
             CVRRATES.Premium = LD_Premium
             CVRRATES.DedType = LC_DedType
             CVRRATES.DedPct  = LI_DedPct
             CVRRATES.DedMin  = LI_DedMin
             CVRRATES.SMADesc = LC_SMADesc.
      FOR EACH SMARATES WHERE SUBSTR(SMARATES.FieldID,1,1) <> "$"
                          AND SMARATES.Cover = LC_Cover:
         ASSIGN SMARATES.CvrName = SMARATES.CvrName + " (*)"
                SMARATES.SumIns  = LD_SumIns
                SMARATES.Rate    = LD_Rate
                SMARATES.Premium = LD_Premium
                SMARATES.DedType = LC_DedType
                SMARATES.DedPct  = LI_DedPct
                SMARATES.DedMin  = LI_DedMin
                SMARATES.SMADesc = LC_SMADesc.
      END.
   END.
END.
ASSIGN LL_Recompute  = yes
       LL_ReBuildSMA = yes.
RUN ComputeSummary.
RUN BuildAddress.

/* MESSAGE "New SMA?" LL_NewSMA SKIP
        "Record:" POLCOM.Rec_type SKIP
        "X/Data:" SUBSTR(LC_SMADump,1,100). */
IF NOT LL_NewSMA AND
   POLCOM.Rec_type > "0" AND
   (POLSMA.ExtraData = "" OR
    SUBSTR(POLSMA.ExtraData,1,2) = '""') THEN DO:
   RUN UpdateRIPath.
   FOR EACH SMARATES WHERE SMARATES.FieldID = "$RIP" NO-LOCK:
       LD_RISAR = LD_RISAR + SMARATES.SumIns.
   END.
   FIND B-POLSMA WHERE RECID(B-POLSMA) = POLSMA-LOADED-REC
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE B-POLSMA THEN DO:
      ASSIGN B-POLSMA.SumAtRisk = LD_RISAR
             LL_SaveDocDet = yes
             LL_Recompute  = yes.
      FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                    AND POLSMA.SMA_No    = PI_SMANo NO-LOCK NO-ERROR.
      RUN BuildSMA.
      RUN DumpDocDet.
      LL_SaveDocDet = no.
      /* MESSAGE "R/I SAR:" LD_RISAR SKIP
              "X/Data:"  SUBSTR(LC_SMADump,1,100). */
      ASSIGN B-POLSMA.ExtraData = LC_SMADump
             LC_SMADump = "".
      FIND B-POLSMA WHERE RECID(B-POLSMA) = POLSMA-LOADED-REC NO-LOCK NO-ERROR.
   END.
   FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                 AND POLSMA.SMA_No    = PI_SMANo NO-LOCK NO-ERROR.
END.
ELSE DO:
   LL_Recompute  = yes.
   RUN BuildSMA.
END.

LL_Updated = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadSubjectAssured MAIN-WIN 
PROCEDURE LoadSubjectAssured :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF P_Action <> "View" AND
      LL_Updated THEN DO: 
      LL_Work = no.
      MESSAGE "Sure you want to Load Data of Selected Risk?" SKIP(1)
              "Note: Changes will be Saved before Loading." SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN.
   END.
   IF LL_Updated OR LL_RebuildSMA THEN DO:
      LL_Recompute = yes.
      RUN ValidateData.
      IF RETURN-VALUE = "ERROR" THEN DO:
         LL_Work = no.
         MESSAGE "Subject Matter Assured Contains Errors/Warnings" SKIP(1)
                 "            Would you like to Continue?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN.
      END.
      ASSIGN LC_Label = "Saving Risk, Please Wait...".
      DISPLAY LC_Label WITH FRAME MAIN-FRAME.
      RUN SaveSMA.
   END.
   ASSIGN LC_Label = "Loading Selected Risk, Please Wait...".
   DISPLAY LC_Label WITH FRAME MAIN-FRAME.
   RUN LoadSMAData (LI_RiskNo).
   IF RETURN-VALUE = "ERROR" THEN DO:
      ASSIGN LC_Label = "Loading Previous Risk, Please Wait...".
      DISPLAY LC_Label WITH FRAME MAIN-FRAME.
      RUN LoadSMAData (LI_LoadedRisk).
      FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                    AND POLSMA.SMA_NO    = LI_LoadedRisk NO-LOCK NO-ERROR.
      ASSIGN POLSMA-REC        = RECID(POLSMA)
             POLSMA-LOADED-REC = POLSMA-REC.
   END.
   ELSE
      ASSIGN LI_LoadedRisk = LI_RiskNo.

   ASSIGN LL_Recompute = yes
          ITEM-BRW:TOOLTIP = " Risk# " + TRIM(STRING(LI_LoadedRisk,">>>>9")) +
                             " Underwriting Items"
          ITEM-BRW:HELP = "Select " + ITEM-BRW:TOOLTIP
          SMATMP.FieldLabel:LABEL IN BROWSE ITEM-BRW = ITEM-BRW:TOOLTIP.
   ASSIGN LC_Label = "Computing Risk Summary, Please Wait...".
   DISPLAY LC_Label WITH FRAME MAIN-FRAME.
   RUN ComputeSummary.
   RISKS-BRW:REFRESH().
   REPOSITION RISKS-BRW TO RECID POLSMA-REC NO-ERROR.
   ASSIGN LI_SMARowID = RISKS-BRW:GET-REPOSITIONED-ROW()
          LC_Label = ""
          LC_Label:VISIBLE = no.
   RISKS-BRW:SELECT-FOCUSED-ROW().
   RISKS-BRW:SET-REPOSITIONED-ROW(LI_SMARowID, "CONDITIONAL").
   RUN OpenItemQuery. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MAIN-CLOSE-CODE MAIN-WIN 
PROCEDURE MAIN-CLOSE-CODE :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnEntryOfItems MAIN-WIN 
PROCEDURE OnEntryOfItems :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Browse = "ITM"
          LL_Work   = (P_Action <> "View").
   RUN ResetRisksBrowse.
   HIDE {&LIST-5} IN FRAME MAIN-FRAME.
   ASSIGN LC_Action             = "View"
          BN_Rates:SENSITIVE    = LL_Work OR LL_EditSubject
          LL_Advance:SENSITIVE  = LL_Work OR LL_EditSubject
          LL_SIOnly:SENSITIVE   = LL_SIOnly:VISIBLE OR LL_EditSubject
          RICVR-BRW:TOOLTIP     = ""
          LC_Header             = " Item's Coverages"
          LC_Header:SCREEN-VALUE = LC_Header
          LL_Rates = no
          LL_SumShowAll              = no
          LL_SumShowAll:VISIBLE      = yes
          LL_SumShowAll:SCREEN-VALUE = "no".
   HIDE  LD_TotPremium Bn_LoadRates Bn_SaveRates RIPATH-BRW CVR-Desc
         RICVR-BRW BYCVR-BRW LC_RisksHelp CVR-Help 
     IN FRAME MAIN-FRAME.
   DISABLE B_Add B_Search B_Reports B_Undo B_ViewErrors B_SMADelete B_SMAEdit
           Bn_SaveSMA Bn_LoadSMA
      WITH FRAME MAIN-FRAME.
   ENABLE LL_SumShowAll LL_ShowAll
     WITH FRAME MAIN-FRAME.
   CLOSE QUERY BYCVR-BRW.
   APPLY "VALUE-CHANGED" TO ITEM-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnEntryOfRates MAIN-WIN 
PROCEDURE OnEntryOfRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISABLE B_Add B_Delete B_Edit B_Reports LL_ShowAll LL_SIOnly Bn_LoadSMA
           Bn_SaveSMA B_Search B_SMADelete B_SMAEdit B_Undo B_ViewErrors
      WITH FRAME MAIN-FRAME.
   ASSIGN LL_Advance:SENSITIVE = (LL_Rates AND (P_Action <> "View") AND LL_CanEdit)
          CVR-Desc:VISIBLE     = no.
   IF LC_Browse = "CVR" THEN DO:
      ASSIGN CVR-Help:VISIBLE   = yes
             CVR-Help:SENSITIVE = yes
             CVR-Help:FGCOLOR   = LI_HelpColor
             LL_Work = CVR-HELP:SET-SELECTION(1,2) NO-ERROR.
   END.
   ELSE
      ASSIGN CVR-Help:VISIBLE   = no
             CVR-Help:SENSITIVE = no.
   APPLY "VALUE-CHANGED" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnEntryOfRisk MAIN-WIN 
PROCEDURE OnEntryOfRisk :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Action = "View"
          LL_Rates  = no
          LC_Browse = "SMA"
          LC_RisksHelp:VISIBLE = yes
          LL_SIOnly:SENSITIVE  = LL_SIOnly:VISIBLE
          Bn_LoadSMA:SENSITIVE  = PRODUCT.Mutliple_Risks
          B_Search:SENSITIVE    = PRODUCT.SMAAdr
          B_Search:TOOLTIP      = (IF PRODUCT.SMAAdr THEN "Search Risk Addresses" ELSE "")
          Bn_SaveSMA:SENSITIVE  = (P_Action <> "View") OR LL_EditSubject
          B_ViewErrors:SENSITIVE = (POLSMA.NbrErr > 0)
          B_Add:SENSITIVE       = (P_Action <> "View") AND PRODUCT.Mutliple_Risks
          B_SMAEdit:SENSITIVE   = (P_Action <> "View") OR LL_EditSubject.
    ENABLE B_Reports Bn_Rates LC_RisksHelp B_Undo
      WITH FRAME MAIN-FRAME.
    DISABLE B_SMADelete B_Delete B_Edit LL_ShowAll LL_Advance 
       WITH FRAME MAIN-FRAME.

    HIDE    CVR-Desc     {&LIST-5}    LC_Editor     LC_Label LC_Header CVR-Help
            RATES-BRW    RIPATH-BRW   RICVR-BRW     BYCVR-BRW
            Bn_SaveRates Bn_LoadRates LD_TotPremium LL_SumShowAll 
         IN FRAME MAIN-FRAME.

    DISPLAY {&LIST-6}
       WITH FRAME MAIN-FRAME.
    IF LC_RiskData = "" THEN DO:        /* Loading it Once */
       LC_RisksHelp:READ-FILE(LC_RskHelpFile).
       LC_RiskData = LC_RisksHelp:SCREEN-VALUE.
    END.
    APPLY "VALUE-CHANGED" TO RISKS-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnReturnOfRates MAIN-WIN 
PROCEDURE OnReturnOfRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_EditRate AS LOG NO-UNDO.
DEF VAR LL_EditSI   AS LOG NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF NOT LL_Rates THEN RETURN.
   IF P_Action = "View" AND NOT LL_EditSubject AND SMARATES.SumIns > 0 THEN RETURN.
   IF NOT LL_CanEdit AND NOT LL_EditSubject THEN RETURN.
   FIND PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                   AND PRODTMPL.Str_No  = POLCOM.Str_No
                   AND PRODTMPL.Cover   = SMARATES.Cover NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODTMPL THEN DO:
      MESSAGE "Could not find Cover in Template!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   ASSIGN CVR-Help:VISIBLE = no.
   IF PRODTMPL.Prem_Type = "2" THEN
      ASSIGN LD_CvrRate:LABEL  = "Premium/" + LC_CurCode
             LD_CvrRate:HELP   = "Premium in " + LC_CurCode
             LD_CvrRate:FORMAT = ">,>>>,>>>,>>>"
             LD_CvrRate        = SMARATES.Premium.
   ELSE
      ASSIGN LD_CvrRate:LABEL  = "Rate"
             LD_CvrRate:HELP   = "x Rate/mil"
             LD_CvrRate:FORMAT = ">>9.9999 /mil"
             LD_CvrRate        = SMARATES.Rate
             LL_EditRate       = yes
             LL_EditSI         = yes.
   IF NOT LL_3UWMember THEN DO:
      FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                      AND CVRRATES.Cover = SMARATES.Cover NO-LOCK NO-ERROR.
      IF AVAILABLE CVRRATES THEN DO:
         ASSIGN LL_EditRate = (CVRRATES.DefaultRate = 0)
                LL_EditSI   = (CVRRATES.SumIns = 0).
      END.
      ELSE DO:
         ASSIGN LL_EditRate = yes
                LL_EditSI   = yes.
      END.
      IF INDEX(SMARATES.CvrName, "(*)") > 0 THEN
         ASSIGN LL_EditSI   = yes.
   END.
   ASSIGN BN_Rates:SENSITIVE = no
          BN_Summary:SENSITIVE = no
          BN_RIPath:SENSITIVE = no
          ITEM-BRW:SENSITIVE = no
          RATES-BRW:SENSITIVE = no
          B_Done:SENSITIVE = no
          B_Help:SENSITIVE = no
          LD_CvrSI   = SMARATES.SumIns
          LC_DedType = SMARATES.DedType
          LI_DedPct  = SMARATES.DedPct
          LI_MinDed  = SMARATES.DedMin
          CVR-Desc   = SMARATES.SMADesc
          LD_CvrSI:SENSITIVE = LL_EditSI AND NOT LL_EditSubject
          LD_CvrSI:LABEL = "Sum Insured/" + LC_CurCode
          LD_CvrRate:SENSITIVE = LL_EditRate AND NOT LL_EditSubject
          Bn_Save:SENSITIVE = yes
          Bn_Cancel:SENSITIVE = yes
          LL_SumShowAll:SENSITIVE = no
          Bn_LoadRates:SENSITIVE = no
          Bn_SaveRates:SENSITIVE = no.
   DISABLE {&LIST-4} WITH FRAME MAIN-FRAME.        
   DISPLAY LD_CvrSI
           LD_CvrRate
           LC_DedType     
           LI_DedPct    WHEN LD_CvrSI > 0
           LI_MinDed    WHEN LD_CvrSI > 0
           CVR-Desc     WHEN LD_CvrSI > 0
           Bn_Save
           Bn_Cancel
      WITH FRAME MAIN-FRAME.
   ASSIGN LD_OldSumIns = LD_CvrSI.
   IF LL_EditSubject THEN DO:
      ASSIGN CVR-Desc:READ-ONLY = no
             CVR-Desc:TOOLTIP   = SMARATES.CvrName.      
      ENABLE CVR-Desc
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      APPLY "ENTRY" TO LD_CvrSI.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenItemQuery MAIN-WIN 
PROCEDURE OpenItemQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY ITEM-BRW
          FOR EACH SMATMP   WHERE SMATMP.IsFilled <= LC_ShowAll 
                              AND SMATMP.HideItem = no NO-LOCK,
              EACH SMAFIELD WHERE SMAFIELD.FieldID = SMATMP.FieldID NO-LOCK.
   GET FIRST ITEM-BRW NO-LOCK.
   REPOSITION ITEM-BRW TO RECID RECID(SMATMP) NO-ERROR.
   APPLY "VALUE-CHANGED" TO ITEM-BRW.
   APPLY "ENTRY" TO ITEM-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenSMAQuery MAIN-WIN 
PROCEDURE OpenSMAQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                 AND POLSMA.SMA_No    = LI_RiskNo NO-LOCK NO-ERROR.
   IF AVAILABLE POLSMA THEN
      POLSMA-REC = RECID(POLSMA).
   ELSE 
      POLSMA-REC = ?.
   OPEN QUERY RISKS-BRW
          FOR EACH POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK.
   IF POLSMA-REC = ? THEN DO:
      GET FIRST RISKS-BRW NO-LOCK.
      REPOSITION RISKS-BRW TO RECID RECID(POLSMA) NO-ERROR.
   END.
   ELSE
      REPOSITION RISKS-BRW TO RECID POLSMA-REC NO-ERROR.
   APPLY "VALUE-CHANGED" TO RISKS-BRW.
   APPLY "ENTRY" TO RISKS-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintLogic MAIN-WIN 
PROCEDURE PrintLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF GL_Develop THEN
      RUN insur\SMAPrint.p (BUFFER POLCOM, BUFFER Product, "",
                            LC_DocType, LI_SubSerNo, {&PageWidth}).
   RUN PrintSMA.
   
   IF GL_Develop THEN DO:
      RUN DebugSMARates.
      RETURN.
   END. 
   /* DISABLED CODE....................
   &IF DEFINED(UIB_is_Running) NE 0 &THEN
    RUN insur\WordPol.p (BUFFER POLCOM,
                         BUFFER PRODUCT,
                         XLL_Proposal, XLL_Amendment, "0", "",
                         OUTPUT XLC_WordPol).
    IF RETURN-VALUE = "ERROR" THEN DO:
       MESSAGE "Error in insur\WordPol.p".
       RETURN NO-APPLY.
    END.
    OUTPUT STREAM WordStream TO VALUE(GC_Dir + "WordPol.Dat").
    PUT STREAM WordStream UNFORMATTED XLC_WordPol
    OUTPUT STREAM WordStream CLOSE.
   &ELSE
    FRAME MAIN-FRAME:SENSITIVE = no.
    RUN util\Reports.p("SMA" + POLCOM.Product, POLCOM-RECID, MAIN-WIN).
    FRAME MAIN-FRAME:SENSITIVE = yes.
    APPLY "ENTRY" TO ITEM-BRW.
   &ENDIF
   ............... END OF DISABLED CODE */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintSMA MAIN-WIN 
PROCEDURE PrintSMA :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_FileName AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_FileName = GC_Dir + "POLSMA.Prn"
          LL_Work = LC_RisksHelp:SAVE-FILE(LC_FileName).
   IF LL_Work THEN DO:
      RUN util\ViewFilD.w (LC_FileName).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RATES-BRW-VALUE-CHANGED MAIN-WIN 
PROCEDURE RATES-BRW-VALUE-CHANGED :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE SMARATES THEN DO:
      ASSIGN LC_SelCover = SMARATES.Cover
             RATES-REC   = RECID(SMARATES).
      IF NOT LL_Rates THEN DO:
         IF INDEX(SMARATES.CvrName, "(*)") > 0 THEN DO:
             ASSIGN BYCVR-BRW:TOOLTIP  = ""
                    BYCVR-BRW:VISIBLE  = no.
             IF NOT LL_Rates THEN DO:
                ASSIGN LC_DedType = SMARATES.DedType
                       LI_DedPct  = SMARATES.DedPct
                       LI_MinDed  = SMARATES.DedMin
                       CVR-Desc   = SMARATES.SMADesc.
                DISPLAY {&LIST-5} CVR-Desc
                   WITH FRAME MAIN-FRAME.
                DISABLE {&LIST-5}.
                ASSIGN CVR-Desc:READ-ONLY = yes
                       CVR-Desc:SENSITIVE = yes
                       CVR-Desc:TOOLTIP   = SMARATES.CvrName.
             END.
             RETURN "".
         END.
         ELSE
             HIDE CVR-Desc {&LIST-5} IN FRAME MAIN-FRAME.

         ASSIGN BYCVR-BRW:TOOLTIP = SMARATES.CvrName + " Objects Assured".
         IF AVAILABLE SMARATES THEN
            ASSIGN SMAFIELD.EngLabel:LABEL IN BROWSE BYCVR-BRW = SMARATES.CvrName + " Objects".
         ELSE
            ASSIGN SMAFIELD.EngLabel:LABEL IN BROWSE BYCVR-BRW = "No Object Assured".
         IF LL_SumShowAll THEN         
            OPEN QUERY BYCVR-BRW
                   FOR EACH SMARATES WHERE SMARATES.Cover = LC_SelCover NO-LOCK,
                       EACH SMAFIELD WHERE SMAFIELD.FieldID = SMARATES.FieldID NO-LOCK,
                       EACH SMATMP WHERE SMATMP.FieldID = SMAFIELD.FieldID NO-LOCK
                         BY SMATMP.FieldOrder.
         ELSE 
            OPEN QUERY BYCVR-BRW
                   FOR EACH SMARATES WHERE SMARATES.Cover = LC_SelCover 
                                       AND (SMARATES.SumIns  > 0 OR
                                            SMARATES.Premium > 0) NO-LOCK,
                       EACH SMAFIELD WHERE SMAFIELD.FieldID = SMARATES.FieldID NO-LOCK,
                       EACH SMATMP WHERE SMATMP.FieldID = SMAFIELD.FieldID NO-LOCK
                         BY SMATMP.FieldOrder.
         ASSIGN LL_WORK = BYCVR-BRW:MOVE-TO-TOP().
         DISPLAY BYCVR-BRW
            WITH FRAME MAIN-FRAME.
         ASSIGN BYCVR-BRW:SENSITIVE = yes.
      END.
      ELSE
         ASSIGN CVR-Desc:VISIBLE  = no.
   END.
   ELSE DO:
      ASSIGN BYCVR-BRW:TOOLTIP = ""
             BYCVR-BRW:VISIBLE = no
             CVR-Desc:VISIBLE  = no.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReadItemCode MAIN-WIN 
PROCEDURE ReadItemCode :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_FieldID  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_Value    AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN PC_Value = "".
   FIND SMAFIELD WHERE SMAFIELD.FieldID = PC_FieldID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SMAFIELD THEN DO:
      MESSAGE "Could Not Find Field" PC_FieldID "!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
                   AND POLSDATA.SMA_No    = 1
                   AND POLSDATA.FieldNo   = SMAFIELD.FieldNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLSDATA THEN DO:
      MESSAGE "Could Not Find Field" PC_FieldID "Data!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   PC_Value = POLSDATA.FieldValue.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReadItemValue MAIN-WIN 
PROCEDURE ReadItemValue :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_FieldID  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PD_Value    AS DEC  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN PD_Value = 0.
   FIND SMAFIELD WHERE SMAFIELD.FieldID = PC_FieldID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SMAFIELD THEN DO:
      MESSAGE "Could Not Find Field" PC_FieldID "!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
                   AND POLSDATA.SMA_No    = 1
                   AND POLSDATA.FieldNo   = SMAFIELD.FieldNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLSDATA THEN DO:
      MESSAGE "Could Not Find Field" PC_FieldID "Data!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   PD_Value = DECIMAL(POLSDATA.FieldValue).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReConstructSMA MAIN-WIN 
PROCEDURE ReConstructSMA :
/*------------------------------------------------------------------------------
  Purpose: Re-Construct SMA Based on New Design 
     Note: CRITICAL because Policy might have been delivered to Client based
           on an Older Design - WARN USER.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_SMANo    AS INT  NO-UNDO.
DEF VAR LD_RISAR                AS DEC  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "This will Reconstruct the Subject Matter Assured" SKIP
           "        Based on the Product's Latest Design." SKIP(1)
           "                     W  A  R  N  I  N  G"  SKIP(1)
           "If the Policy has been Delivered to  the Client" SKIP
           "and you Proceed, then you will not be able to" SKIP
           "           REPRODUCE the Client's Copy." SKIP(1)
           "             Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN.
   ASSIGN LL_Recompute  = yes
          LL_ReBuildSMA = yes.
   RUN UpdateRIPath.
   FOR EACH SMARATES WHERE SMARATES.FieldID = "$RIP" NO-LOCK:
       LD_RISAR = LD_RISAR + SMARATES.SumIns.
   END.
   FIND B-POLSMA WHERE RECID(B-POLSMA) = POLSMA-LOADED-REC
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE B-POLSMA THEN DO:
      ASSIGN B-POLSMA.SumAtRisk = LD_RISAR
             LL_SaveDocDet = yes
             LL_Recompute  = yes.
      FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                    AND POLSMA.SMA_No    = PI_SMANo NO-LOCK NO-ERROR.
      RUN BuildSMA.
      RUN DumpDocDet.
      LL_SaveDocDet = no.
      /* MESSAGE "R/I SAR:" LD_RISAR SKIP
              "X/Data:"  SUBSTR(LC_SMADump,1,100). */
      ASSIGN B-POLSMA.ExtraData = LC_SMADump
             LC_SMADump = "".
      FIND B-POLSMA WHERE RECID(B-POLSMA) = POLSMA-LOADED-REC NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetRisksBrowse MAIN-WIN 
PROCEDURE ResetRisksBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
   IF LI_LoadedRisk <> LI_RiskNo THEN DO:
      REPOSITION RISKS-BRW TO RECID(POLSMA-LOADED-REC) NO-ERROR.
      ASSIGN LI_RiskNo  = LI_loadedRisk
             POLSMA-REC = POLSMA-LOADED-REC.
      RUN GetSMARisk.
   END.
   DISABLE Bn_SaveSMA B_Search B_SMADelete B_SMAEdit B_Undo B_ViewErrors
           Bn_LoadSMA B_Add 
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RISKS-BRW-VALUE-CHANGED MAIN-WIN 
PROCEDURE RISKS-BRW-VALUE-CHANGED :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE POLSMA THEN DO:
      ASSIGN LI_RiskNo  = POLSMA.SMA_No
             POLSMA-REC = RECID(POLSMA)
             LL_Work    = (LI_LoadedRisk = LI_RiskNo)
             B_SMADelete:SENSITIVE = (P_Action <> "View") AND LL_Work AND (LI_RiskNo > 1)
             Bn_SaveSMA:SENSITIVE  = (P_Action <> "View" OR LL_EditSubject) AND LL_Work AND LL_Updated
             B_Undo:SENSITIVE      = (P_Action <> "View" OR LL_EditSubject) AND LL_Work AND LL_Updated
             B_ViewErrors:SENSITIVE = LL_Work AND (POLSMA.NbrErr > 0)
             B_Add:SENSITIVE       = (P_Action <> "View") AND PRODUCT.Mutliple_Risks
             Bn_LoadSMA:SENSITIVE  = NOT LL_Work AND PRODUCT.Mutliple_Risks 
             B_SMAEdit:SENSITIVE   = (P_Action <> "View" OR LL_EditSubject) AND LL_Work
             Bn_RiskDetails:SENSITIVE = LL_Work AND (LC_SMADetails = "")
             Bn_ShowHelp:SENSITIVE    = (LC_SMADetails <> "") AND LL_Work
             Bn_Clauses:SENSITIVE     = yes
             Bn_ReConstruct:SENSITIVE = POLCOM.Rec_Type > "0" AND LL_3UWMember.
      RUN GetSMARisk.
      RUN BuildAddress.
      IF LL_Work THEN DO:
         LC_Label = "Refreshing Object Assured, Please Wait...".
         DISPLAY LC_Label WITH FRAME MAIN-FRAME.
         RUN BuildSMA.
         ASSIGN LC_Label = ""
                LC_Label:VISIBLE = no.
      END.
      IF LC_SMADetails <> "" AND LL_Work THEN DO:
         ASSIGN LC_RisksHelp  = LC_RisksHelp + LC_SMADetails
                LC_SMADetails = ""
                LC_RisksHelp:TOOLTIP = "Risk Details"
                MENU-ITEM m_NextSection:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = no
                MENU-ITEM m_PreviousSection:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = no
                MENU-ITEM m_GoBack:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = no
                MENU-ITEM m_PrintSubjectAssured:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
                MENU-ITEM m_ViewSubject:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = no.
      END.
      ELSE DO:
         ASSIGN LC_RisksHelp = LC_RisksHelp + LC_RiskData
                LC_RisksHelp:TOOLTIP = "Risk U/W Help"
                LC_RisksHelp:FGCOLOR = LI_HelpColor
                MENU-ITEM m_NextSection:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
                MENU-ITEM m_PreviousSection:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
                MENU-ITEM m_GoBack:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
                MENU-ITEM m_ViewSubject:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
                MENU-ITEM m_PrintSubjectAssured:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = no.
      END.

      IF LC_Browse = "SMA" THEN 
         DISPLAY LC_RisksHelp
            WITH FRAME MAIN-FRAME.
      ASSIGN MENU-ITEM m_LoadRisk:SENSITIVE IN MENU POPUP-MENU-RISKS-BRW    = Bn_LoadSMA:SENSITIVE
             MENU-ITEM m_AddRisk:SENSITIVE IN MENU POPUP-MENU-RISKS-BRW     = B_Add:SENSITIVE
             MENU-ITEM m_EditRisk:SENSITIVE IN MENU POPUP-MENU-RISKS-BRW    = B_SMAEdit:SENSITIVE
             MENU-ITEM m_DeleteRisk:SENSITIVE IN MENU POPUP-MENU-RISKS-BRW  = B_SMADelete:SENSITIVE
             MENU-ITEM m_UndoChanges:SENSITIVE IN MENU POPUP-MENU-RISKS-BRW = B_Undo:SENSITIVE
             MENU-ITEM m_ViewErrors:SENSITIVE IN MENU POPUP-MENU-RISKS-BRW  = B_ViewErrors:SENSITIVE
             MENU-ITEM m_SearchRisks:SENSITIVE IN MENU POPUP-MENU-RISKS-BRW = B_Search:SENSITIVE
             MENU-ITEM m_SaveRisk:SENSITIVE IN MENU POPUP-MENU-RISKS-BRW    = BN_SaveSMA:SENSITIVE.
   END.
   ELSE DO:
      HIDE LC_RiskDesc LC_RisksHelp 
        IN FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveCoverRates MAIN-WIN 
PROCEDURE SaveCoverRates :
/* -----------------------------------------------------------
     Purpose: Save $CVR Rates in PRODRATE table
  Parameters: 
-------------------------------------------------------------*/
DEF VAR LC_CvrList      AS CHAR NO-UNDO.
DEF VAR LC_RateList     AS CHAR NO-UNDO.
DEF VAR LC_SIList       AS CHAR NO-UNDO.
DEF VAR LC_DedType      AS CHAR NO-UNDO.
DEF VAR LC_DedPct       AS CHAR NO-UNDO.
DEF VAR LC_DedMin       AS CHAR NO-UNDO.
DEF VAR LC_TableName    AS CHAR NO-UNDO.
DEF VAR LC_TableNotes   AS CHAR NO-UNDO.
DEF VAR LC_RisksList    AS CHAR NO-UNDO.

  SAVE-RATES:
  DO TRANSACTION ON ERROR UNDO SAVE-RATES, RETURN "ERROR"
                 ON STOP  UNDO SAVE-RATES, RETURN "ERROR"
                 ON QUIT  UNDO SAVE-RATES, RETURN "ERROR":
     ASSIGN LI_Work = 0
            LC_WORK = ""
            LC_CvrList  = ""
            LC_SIList   = ""
            LC_RateList = ""
            LC_DedType  = ""
            LC_DedPct   = ""
            LC_DedMin   = "".
            
     FOR EACH CVRRATES WHERE CVRRATES.SumIns > 0
                          OR CVRRATES.Rate   > 0 NO-LOCK:
         ASSIGN LI_Work     = LI_Work + 1
                LC_CvrList  = LC_CvrList  + "," + CVRRATES.Cover
                LC_SIList   = LC_SIList   + "," + TRIM(STRING(CVRRATES.SumIns, ">>>>>>>>>>>9"))
                LC_RateList = LC_RateList + "," + TRIM(STRING(CVRRATES.Rate, ">>>>>>>>>>>>>.<<<"))
                LC_DedType  = LC_DedType  + "," + CVRRATES.DedType
                LC_DedPct   = LC_DedPct   + "," + TRIM(STRING(CVRRATES.DedPct,">>9"))
                LC_DedMin   = LC_DedMIn   + "," + TRIM(STRING(CVRRATES.DedMin,">>>>>>>>9")).
     END.
     IF LI_Work = 0 THEN DO:
        MESSAGE "There is Nothing to Save!"
           VIEW-AS ALERT-BOX WARNING.
        UNDO SAVE-RATES, RETURN "".
     END.
     LL_Work = no.
     MESSAGE "Sure you want to Save Rates for later reference?" SKIP
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm Saving the Rates Table..."
      UPDATE LL_Work IN WINDOW ACTIVE-WINDOW.
     IF NOT LL_Work THEN UNDO SAVE-RATES, RETURN "".

     /* Get Rates Table Name */
     RUN util\InpChar.w ("Rates Table Description","Enter Tables Description", "X(50)",
                         "Enter Description (Token(s)) that will help you later" +
                         chr(13) + chr(10) + "to identify this Rates Table.",
                         INPUT-OUTPUT LC_TableName,
                         INPUT-OUTPUT LL_Work).
     IF LL_Work THEN UNDO SAVE-RATES, RETURN "".
  
     IF LC_TableName = "" THEN DO:
        MESSAGE "Rates Table Description cannot be Empty!".
        UNDO SAVE-RATES, RETURN "".
     END.

     /* Get u/w Notes */
     RUN util\InpEdit.w ("Rates Table Underwriting Notes (Optional)",
                         "Enter any Underwriting Notes that may be Helpful when Using this Rates Table.",
                         INPUT-OUTPUT LC_TableNotes,
                         INPUT-OUTPUT LL_Work).
     IF LL_Work THEN UNDO SAVE-RATES, RETURN "".
     IF LENGTH(LC_TableNotes) > 1000 THEN DO:
        MESSAGE "Notes are too long (more than 1K), Only" SKIP
                "the first 1,000 Characters will be Saved." SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
        ASSIGN LC_TableNotes = SUBSTR(LC_TableNotes,1,1000).
     END.
     
     /* Get Risks List */
     REPEAT:
        ASSIGN LC_RisksList = "".
        RUN help\CoBRiskM.w (no, LC_MainCOB, INPUT-OUTPUT LC_RisksList).
        IF NUM-ENTRIES(LC_RisksList) > 0 THEN LEAVE.
        LL_Work = no.
        MESSAGE "You should Specify the Risk Categories" SKIP
                "to which the Rates you're Saving apply" SKIP(1)
                "Would you like to Retry Selecting Risks?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work IN WINDOW ACTIVE-WINDOW.
        IF NOT LL_Work THEN DO:
           MESSAGE "Rates were Not Saved."
              VIEW-AS ALERT-BOX INFORMATION.
           UNDO SAVE-RATES, RETURN "".
        END.
     END.

     /* Create PRODRATE Table */
     ASSIGN LC_CvrList  = SUBSTR(LC_CvrList,2)
            LC_SIList   = SUBSTR(LC_SIList,2)
            LC_RateList = SUBSTR(LC_RateList,2)
            LC_DedType  = SUBSTR(LC_DedType,2)
            LC_DedPct   = SUBSTR(LC_DedPct,2)
            LC_DedMin   = SUBSTR(LC_DedMin,2).

     FIND LAST PRODRATE WHERE PRODRATE.Product = POLCOM.Product NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODRATE THEN
        ASSIGN LI_Work = 0.
     ELSE
        ASSIGN LI_Work = PRODRATE.SeqNo.
     CREATE PRODRATE.
     ASSIGN PRODRATE.Product     = POLCOM.Product
            PRODRATE.SeqNo       = LI_Work + 1
            PRODRATE.RatesDesc   = LC_TableName
            PRODRATE.CvrList     = LC_CvrList
            PRODRATE.SIList      = LC_SIList
            PRODRATE.RateList    = LC_RateList
            PRODRATE.DedTypeList = LC_DedType
            PRODRATE.DedPctList  = LC_DedPct
            PRODRATE.DedMinList  = LC_DedMin
            PRODRATE.RatesNotes  = LC_TableNotes
            PRODRATE.RisksList   = LC_RisksList
            LC_Work = LC_TableName + " " + LC_TableNotes.
     {insur\AdjStr.i LC_Work}
   
     ASSIGN PRODRATE.WIndexField = "$" + POLCOM.Product + " " + LC_Work
            LC_Work = "*** CREATED U/W Rates Table: " + 
                      PRODRATE.Product + "/" + TRIM(STRING(PRODRATE.SeqNo, ">>>>>>>>9")) + " - " +
                      REPLACE(PRODRATE.RatesDesc, ",", " ") + " ***".
     RUN SysLog IN DQ-LIB1 (LC_Work).
     ASSIGN LC_Work = "CREATED U/W Rates Table: " + 
                      PRODRATE.Product + "/" + TRIM(STRING(PRODRATE.SeqNo, ">>>>>>>>9")) + " - Named: " +
                      PRODRATE.RatesDesc.
     RUN DBSysLog IN DQ-LIB1 ("U/W","RatesTable",20,LC_Work).
     MESSAGE "Rates were Saved under Seq#:"
             PRODRATE.Product + "/" + TRIM(STRING(PRODRATE.SeqNo, ">>>>>>>>9")) SKIP
             "Named: " + PRODRATE.RatesDesc
        VIEW-AS ALERT-BOX INFORMATION.
  END.
  RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SavePOLSDATA MAIN-WIN 
PROCEDURE SavePOLSDATA :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LC_RatesList  AS CHAR   NO-UNDO.

FOR EACH SMATMP,
    EACH SMAFIELD WHERE SMAFIELD.FieldID = SMATMP.FieldID NO-LOCK:
    IF (    SMATMP.GetSI AND SMATMP.SumIns = 0) OR
       (NOT SMATMP.GetSI AND SMATMP.FieldValue = "") THEN DO:
       /* Delete Empty Fields: 
          A Sum Insured Field with 0 Sum Insured is Considered Empty even
            if its FieldValue is Not Empty */
       FIND POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
                       AND POLSDATA.SMA_No    = LI_LoadedRisk
                       AND POLSDATA.FieldNo   = SMAFIELD.FieldNo 
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE POLSDATA THEN
          DELETE POLSDATA.
       NEXT.
    END.
    
    ASSIGN LC_RatesList = "".
    IF SMAFIELD.GetSI AND 
       SMATMP.SumIns > 0 THEN DO:
       FOR EACH SMARATES WHERE SMARATES.FieldID = SMATMP.FieldID
                           AND LOOKUP(SMARATES.Cover,LC_GlobalCovers) = 0
                           AND (SMARATES.SumIns  > 0 OR
                                SMARATES.Premium > 0) NO-LOCK:
           /* SMATMP.Rates Structure: 
               Cover,Rate,Premium,DedType,DedPct,DedMin,Cover, ... where:
               1 - Cover Code
               2 - Rate/mil
               3 - Premium
               4 - DedType = Deductible type (0=n/a, 1=Any 1 Claim, 2=Any 1 Event
               5 - DedPct  = Deductible % if DedType <> "0" else 0
               6 - DedMin  = Min. Deductible if applicable (0 if DedType = "0")
           */
           ASSIGN LC_RatesList = LC_RatesList           + "," +
                                    SMARATES.Cover      + "," +
                        TRIM(STRING(SMARATES.Rate, ">>>.999")) + "," +
                        TRIM(STRING(SMARATES.Premium, ">>>>>>>>>>>>.999")) + "," +
                                    SMARATES.DedType    + "," +
                        TRIM(STRING(SMARATES.DedPct, ">>9"))  + "," +
                        TRIM(STRING(SMARATES.DedMin, ">>>>>>>>9")).
       END.
       IF LC_RatesList <> "" THEN
          LC_RatesList = SUBSTR(LC_RatesList, 2).
    END.
    
    FIND POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
                    AND POLSDATA.SMA_No    = LI_LoadedRisk
                    AND POLSDATA.FieldNo   = SMAFIELD.FieldNo 
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE POLSDATA THEN DO:
       IF LOCKED POLSDATA THEN DO:
          MESSAGE "Policy SMA Record Currently Locked" SKIP
                  "by another User, Please Try Later." SKIP(1)
             VIEW-AS ALERT-BOX INFORMATION.
          RETURN "ERROR".
       END.
       CREATE POLSDATA.
       ASSIGN POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
              POLSDATA.SMA_No    = LI_LoadedRisk
              POLSDATA.FieldNo   = SMAFIELD.FieldNo.
    END.
    ASSIGN POLSDATA.FieldValue = SMATMP.FieldValue
           POLSDATA.SumIns     = SMATMP.SumIns
           POLSDATA.Rates      = LC_RatesList
           SMATMP.Rates        = LC_RatesList.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveSMA MAIN-WIN 
PROCEDURE SaveSMA :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Deductible   AS CHAR     NO-UNDO.
DEF VAR LC_OCType       AS CHAR     NO-UNDO.
DEF VAR LD_Value        AS DEC      NO-UNDO.
DEF VAR LD_RISAR        AS DEC      NO-UNDO.
DEF VAR LD_TotLimit     AS DEC      NO-UNDO.
DEF VAR LC_DedType      AS CHAR     NO-UNDO.
DEF VAR LI_DedMin       AS INT      NO-UNDO.
DEF VAR LI_DedPct       AS INT      NO-UNDO.
DEF VAR LC_LogMsg       AS CHAR     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_CoversList   = ""
          LC_GlobalCovers = ""
          LI_NbrErr       = 0
          LC_UWNotes      = "".

   /* Build Global Coverages List */
   FOR EACH CVRRATES WHERE CVRRATES.SumIns > 0 NO-LOCK:
       ASSIGN LC_CoversList = LC_CoversList + "|" +
                      CVRRATES.Cover + "," +
                      TRIM(STRING(CVRRATES.SumIns,">>>>>>>>>>>>>>>>>9")) + "," + 
                      TRIM(STRING(CVRRATES.Rate, ">>>>>>>>9.9<<"))       + "," + 
                      TRIM(STRING(CVRRATES.Premium,">>>>>>>>>>>>9.99<")) + "," + 
                      CVRRATES.DedType + "," +
                      TRIM(STRING(CVRRATES.DedPct,">>9")) + "," + 
                      TRIM(STRING(CVRRATES.DedMin, ">>>>>>>>9"))
              LC_GlobalCovers = LC_GlobalCovers + "," + CVRRATES.Cover.
   END.
   IF LC_GlobalCovers <> "" THEN
      ASSIGN LC_GlobalCovers = SUBSTR(LC_GlobalCovers,2)
             LC_CoversList   = SUBSTR(LC_CoversList, 2).

   RUN ValidateData.
   
   ASSIGN LL_Recompute  = yes
          LI_RiskLoaded = LI_LoadedRisk.
   RUN ComputeSummary.
   IF LD_TotalPrem = 0 THEN DO:
      MESSAGE "Total Premium = 0" SKIP
              "No Data will be Saved" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RUN UpdateRIPath.

   ASSIGN LL_Recompute  = yes
          LL_RebuildSMA = yes
          LL_SaveDocDet = yes.
   RUN BuildSMA.
   RUN DumpDocDet.
   ASSIGN LL_SaveDocDet = no.
    
   RUN SavePOLSDATA.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

   ASSIGN LC_OCType = ""
          LD_RISAR  = 0
          LD_TotLimit = 0.
   FOR EACH SMARATES WHERE SMARATES.FieldID = "$RIP" NO-LOCK:
       LD_RISAR = LD_RISAR + SMARATES.SumIns.
   END.

    IF LL_Certificate OR (LL_Marine AND LL_OpenCover) THEN DO:
        RUN ReadItemCode ({&OPEN-COVER-TYPE}, OUTPUT LC_OCType).
        IF RETURN-VALUE <> "" THEN DO:
           ASSIGN LI_NbrErr  = LI_NbrErr + 1
                  LC_UWNotes = LC_UWNotes + CRLF +
                               "Open Cover Policy Type is Undefined!".
        END.
        ASSIGN LC_OCType = SUBSTR(LC_OCType,1,1).
        IF INDEX("12",LC_OCType) = 0 THEN DO:
           ASSIGN LI_NbrErr  = LI_NbrErr + 1
                  LC_UWNotes = LC_UWNotes + CRLF +
                               "Open Cover Policy Type is Undefined!".
        END.
    END.

   IF LL_Certificate THEN DO:
      FIND FIRST SMARATES WHERE SMARATES.FieldID = "$RIP" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SMARATES THEN DO:
         ASSIGN LI_NbrErr  = LI_NbrErr + 1
                LC_UWNotes = LC_UWNotes + CRLF +
                             "Could Not Find R/I Record!".
      END.
      ELSE DO:
         LD_RISAR = SMARATES.SumIns.
         IF SMARATES.SumIns > LD_MaxShipment THEN DO:
            ASSIGN LI_NbrErr  = LI_NbrErr + 1
                   LC_UWNotes = LC_UWNotes + CRLF +
                                "Sum Insured Exceeds Maximum/Shipment: " + 
                                TRIM(STRING(LD_MaxShipment,">>>,>>>,>>>,>>9")) + " " + LC_CurCode.
         END.
         ELSE
             IF LC_OCType = "2" THEN DO:    /* Floating Open Cover */
                 FIND B-POLCOM WHERE B-POLCOM.Rec_Type   = "1"
                                 AND B-POLCOM.Product    = POLCOM.Product
                                 AND B-POLCOM.Policy_No  = POLCOM.Policy_No
                                 AND B-POLCOM.Policy_Seq = 0 NO-LOCK NO-ERROR.
                 IF AVAILABLE B-POLCOM THEN DO:
                    FIND B-POLSMA WHERE B-POLSMA.Pol_SerNo = B-POLCOM.Pol_SerNo
                                    AND B-POLSMA.SMA_No    = 1 NO-LOCK NO-ERROR.
                    IF AVAILABLE B-POLSMA THEN DO:
                        RUN ReadItemValue ({&FOC-TOTAL-LIMIT}, OUTPUT LD_Value).
                        ASSIGN LD_TotLimit = LD_Value.
                        IF B-POLSMA.TotalUsed + SMARATES.SumIns > LD_TotLimit THEN DO:
                            ASSIGN LI_NbrErr  = LI_NbrErr + 1
                                   LC_UWNotes = LC_UWNotes + CRLF +
                                         "Total Sum Insured Used: " 
                                         + TRIM(STRING(B-POLSMA.TotalUsed + SMARATES.SumIns,">>>,>>>,>>>,>>9")) 
                                         + " " + LC_CurCode
                                         + " Exceeds Estimated Annual Turnover: " + 
                                         TRIM(STRING(LD_TotLimit,">>>,>>>,>>>,>>9")) + " " + LC_CurCode.
                        END.
                    END.
                    ELSE
                        ASSIGN LI_NbrErr  = LI_NbrErr + 1
                               LC_UWNotes = LC_UWNotes + CRLF + "Main Policy SMA Not Found".
                 END.
                 ELSE
                     ASSIGN LI_NbrErr  = LI_NbrErr + 1
                            LC_UWNotes = LC_UWNotes + CRLF + "Main Policy Not Found".
             END.
      END.
   END.
   ELSE DO:
      IF LL_Marine AND LL_OpenCover THEN DO:
         RUN ReadItemValue ({&MAX-PER-SHIPMENT}, OUTPUT LD_MaxShipment).
         IF LD_MaxShipment <= 0 THEN DO:
            ASSIGN LI_NbrErr  = LI_NbrErr + 1
                   LC_UWNotes = LC_UWNotes + CRLF +
                                "Maximum per Shipment in " + LC_CurCode + " is NOT DEFINED!".
         END.

         /*RUN ReadItemCode ({&OPEN-COVER-TYPE}, OUTPUT LC_OCType).
         IF RETURN-VALUE <> "" THEN DO:
            ASSIGN LI_NbrErr  = LI_NbrErr + 1
                   LC_UWNotes = LC_UWNotes + CRLF +
                                "Open Cover Policy Type is Undefined!".
         END.
         ASSIGN LC_OCType = SUBSTR(LC_OCType,1,1).
         IF INDEX("12",LC_OCType) = 0 THEN DO:
            ASSIGN LI_NbrErr  = LI_NbrErr + 1
                   LC_UWNotes = LC_UWNotes + CRLF +
                                "Open Cover Policy Type is Undefined!".
         END.*/
         FIND FIRST SMARATES WHERE SMARATES.FieldID = "$RIP" NO-LOCK NO-ERROR.
         IF NOT AVAILABLE SMARATES THEN DO:
            ASSIGN LI_NbrErr  = LI_NbrErr + 1
                   LC_UWNotes = LC_UWNotes + CRLF +
                                "Could Not Find R/I Record!".
         END.
         ELSE DO:
            ASSIGN LD_RISAR = SMARATES.SumIns
                   LD_Value = 0.
            IF LC_OCType = "2" THEN DO:    /* Floating Open Cover */
               RUN ReadItemValue ({&FOC-TOTAL-LIMIT}, OUTPUT LD_Value).
               ASSIGN LD_TotLimit = LD_Value.
               IF LD_TotLimit <> SMARATES.SumIns THEN DO:
                  ASSIGN LI_NbrErr  = LI_NbrErr + 1
                         LC_UWNotes = LC_UWNotes + CRLF +
                                      "Total Policy Limit: " + 
                                      TRIM(STRING(LD_Value,">>>,>>>,>>>,>>9")) + " " + LC_CurCode +
                                      " <> Sum at Risk: " + 
                                      TRIM(STRING(SMARATES.SumIns,">>>,>>>,>>>,>>9")) + " " + LC_CurCode.
               END.
            END.
         END.
      END.
   END.

   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      IF LL_EditSubject THEN DO:
         LC_LogMsg = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) +
                     "-" + STRING(POLCOM.Policy_Seq,"9999") + " (s/n: " + TRIM(STRING(POLCOM.Pol_SerNo)) + 
                     ") Subject Assured was EDITED AFTER POLICY WAS ISSUED!".
         RUN DBSysLog IN DQ-LIB1 ("U/W", "EditPolicy", 82, LC_LogMsg).
         LI_Work = POLCOM.Pol_SerNo.
         FIND POLCOM WHERE POLCOM.Pol_SerNo = LI_Work EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE POLCOM THEN DO:
            MESSAGE "Policy Record Record Currently" SKIP
                    "Locked by another User, Please try later." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            UNDO, RETURN "ERROR".
         END.
      END.
      FIND POLSMA WHERE RECID(POLSMA) = POLSMA-LOADED-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLSMA THEN DO:
         MESSAGE "Subject Matter Assured Record Currently" SKIP
                 "Locked by another User, Please try later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO, RETURN "ERROR".
      END.
      ASSIGN POLSMA.TotalNet   = LD_TotalPrem
             POLSMA.NbrErr     = LI_NbrErr
             POLSMA.UWNotes    = LC_UWNotes
             POLSMA.OpenCover  = LC_OCType     WHEN POLCOM.Policy_Seq = 0
             POLSMA.TotalLimit = LD_TotLimit   WHEN POLCOM.Policy_Seq = 0
             POLSMA.TotalUsed  = 0             WHEN POLCOM.Policy_Seq = 0
             POLSMA.SumAtRisk  = LD_RISAR
             POLSMA.ExtraData  = LC_SMADump
             POLSMA.CoversList = LC_GlobalCovers /* LC_CoversList. */
             LC_SMADump        = "".
      FIND POLSMA WHERE RECID(POLSMA) = POLSMA-LOADED-REC NO-LOCK NO-ERROR.

      FOR EACH SUMRATES WHERE SUMRATES.SumIns > 0
                           OR SUMRATES.Premium > 0:
          FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                        AND POLATM.SMA_No    = LI_LoadedRisk
                        AND POLATM.Cover     = SUMRATES.Cover
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE POLATM THEN DO:
             IF LOCKED POLATM THEN DO:
                MESSAGE "Policy Coverage Record Currently" SKIP
                        "Locked by another User, Please try later." SKIP(1)
                   VIEW-AS ALERT-BOX INFORMATION.
                UNDO, RETURN "ERROR".
             END.
             CREATE POLATM.
             ASSIGN POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                    POLATM.SMA_No    = LI_LoadedRisk
                    POLATM.Cover     = SUMRATES.Cover.
          END.
          
          IF LOOKUP(SUMRATES.Cover, LC_GlobalCovers) > 0 THEN DO:
             FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                             AND CVRRATES.Cover   = SUMRATES.Cover NO-LOCK.
             IF CVRRATES.DedType = "0" THEN LC_Deductible = "N/A".
             ELSE 
                LC_Deductible = (IF CVRRATES.DedPct > 0 
                                    THEN (TRIM(STRING(CVRRATES.DedPct, ">9 %")) + " of ")
                                    ELSE "") +
                                (IF CVRRATES.DedType = "1" 
                                    THEN "E&E Claim" ELSE "Sum Insured") +
                                (IF CVRRATES.DedMin > 0 
                                    THEN (" ,w/Minimum of " + TRIM(STRING(CVRRATES.DedMin, ">>>,>>>,>>9")) + " " + LC_CurCode + ".")
                                    ELSE ".").
             ASSIGN POLATM.SI_Amt       = CVRRATES.SumIns
                    POLATM.Prm_Rate     = CVRRATES.Rate
                    POLATM.AnnCvrPrem   = CVRRATES.Premium
                    POLATM.Ann_Premium  = CVRRATES.Premium
                    POLATM.Class_Code   = CVRRATES.Class_Code
                    POLATM.Path_Seq     = CVRRATES.Path_Seq
                    POLATM.RiskData     = Trim(String(POLSMA.Risk_No,">>>9")) + "," +
                                          Trim(String(LI_QsPct,">>9"))
                    POLATM.DeductData   = LC_Deductible
                    POLATM.Deduct_Mode  = CVRRATES.DedType
                    POLATM.Deduct_Pct   = CVRRATES.DedPct 
                    POLATM.Deduct_Min   = CVRRATES.DedMin
                    POLATM.SMAData      = CVRRATES.SMADesc.
          END.
          ELSE DO:
             /*  What about Different Deductibles under the same Cover?
                      - what Deductible to we store on the Cover?
             */
             
             ASSIGN LC_DedType = "-"
                    LI_DedMin  = 0
                    LI_DedPct  = 0.
             FOR EACH SMARATES WHERE SMARATES.Cover   = SUMRATES.Cover 
                                 AND SUBSTR(SMARATES.FieldID,1,1) <> "$" 
                                 AND (SMARATES.SumIns > 0 OR SMARATES.Premium > 0) NO-LOCK:
                 IF LC_DedType = "-" THEN 
                    ASSIGN LC_DedType =  SMARATES.DedType
                           LI_DedMin  =  SMARATES.DedMin
                           LI_DedPct  =  SMARATES.DedPct.             
                 ELSE IF   LC_DedType <> SMARATES.DedType OR 
                           LI_DedMin  <> SMARATES.DedMin  OR
                           LI_DedPct  <> SMARATES.DedPct  THEN 
                    ASSIGN LC_DedType =  "+"
                           LI_DedMin  =  0
                           LI_DedPct  =  0.     
             END.
             
             IF LC_DedType = "0" THEN LC_Deductible = "N/A".
             ELSE IF LC_DedType = "+" THEN LC_Deductible = "Refer to SMA Details.".
             ELSE
                  LC_Deductible = (IF LI_DedPct > 0 
                                    THEN (TRIM(STRING(LI_DedPct, ">9 %")) + " of ")
                                    ELSE "") +
                                (IF LC_DedType = "1" 
                                    THEN "E&E Claim" ELSE "Sum Insured") +
                                (IF LI_DedMin > 0 
                                    THEN (" ,w/Minimum of " + TRIM(STRING(LI_DedMin, ">>>,>>>,>>9")) + " " + LC_CurCode + ".")
                                    ELSE ".").

             ASSIGN POLATM.SI_Amt       = SUMRATES.SumIns
                    POLATM.Prm_Rate     = SUMRATES.Rate
                    POLATM.AnnCvrPrem   = SUMRATES.Premium
                    POLATM.Ann_Premium  = SUMRATES.Premium
                    POLATM.Class_Code   = SUMRATES.Class_Code
                    POLATM.Path_Seq     = SUMRATES.Path_Seq
                    POLATM.RiskData     = Trim(String(POLSMA.Risk_No,">>>9")) + "," +
                                          Trim(String(LI_QsPct,">>9"))
                    POLATM.DeductData   = LC_Deductible
                    POLATM.Deduct_Mode  = LC_DedType
                    POLATM.Deduct_Pct   = LI_DedPct 
                    POLATM.Deduct_Min   = LI_DedMin                    
                    POLATM.SMAData      = "".
          END.
      END.
      FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                        AND POLATM.SMA_No    = LI_LoadedRisk:
          FIND SUMRATES WHERE SUMRATES.FieldID = "$SUM"
                          AND SUMRATES.Cover   = POLATM.Cover NO-ERROR.
          IF NOT AVAILABLE SUMRATES THEN
             DELETE POLATM.
          ELSE DO:
             IF SUMRATES.SumIns  = 0 AND
                SUMRATES.Premium = 0 THEN
                DELETE POLATM.
          END.
      END.
      RUN UpdateError.
   END.
   RUN UpdateNbrRisks.
   RISKS-BRW:REFRESH().
   LL_Updated = no.
   APPLY "ENTRY" TO RISKS-BRW.
   APPLY "VALUE-CHANGED" TO RISKS-BRW.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectCoverRates MAIN-WIN 
PROCEDURE SelectCoverRates :
/* -----------------------------------------------------------
     Purpose:  Load Product Cover Rates Table
  Parameters:  <none>
-------------------------------------------------------------*/
DEF VAR LC_RETURN AS CHAR          NO-UNDO.
DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LH_PARENT           = ITEM-BRW:FRAME
          LC_RETURN           = ""
          LH_PARENT:SENSITIVE = no.
   RUN help\ProdRate.w(POLCOM.Product, POLSMA.Risk_No, LL_3UWMember, 
                       no, INPUT-OUTPUT LC_RETURN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> ? AND
      LC_RETURN <> "" THEN DO:
      LI_Work = INTEGER(ENTRY(1,LC_Return)).
      RUN LoadCoverRates (LI_Work).
   END.
END. 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDocDet MAIN-WIN 
PROCEDURE SetDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  IF XLL_Proposal THEN DO:
     ASSIGN LI_SubSerNo = 0
            LC_DocType  = "00". /* Offer */
  END.
  ELSE DO:
     ASSIGN LI_SubSerNo = 0
            LC_DocType  = "01". /* Policy/Amendment */
     FIND FIRST SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                         AND SUBFYL.Policy_No = POLCOM.Policy_No
                         AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
     IF AVAILABLE SUBFYL THEN LI_SubSerNo = SUBFYL.Sub_SerNo.
  END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLanguage MAIN-WIN 
PROCEDURE SetLanguage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   {insur\SetPLang.i}
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRates MAIN-WIN 
PROCEDURE SetRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Label = "Setting Global Rates, Please Wait...".
    DISPLAY LC_Label WITH FRAME MAIN-FRAME.
    RUN ResetRisksBrowse.
    HIDE {&LIST-5} IN FRAME MAIN-FRAME.
    ASSIGN LC_Editor:VISIBLE = no
           LC_Header = "  Coverages Rates"
           LC_Header:SCREEN-VALUE = LC_Header
           LC_Header:VISIBLE = yes
           LC_RisksHelp:VISIBLE = no
           RATES-BRW:BGCOLOR = 15
           BYCVR-BRW:VISIBLE = no
           BYCVR-BRW:TOOLTIP = ""
           RICVR-BRW:VISIBLE = no
           RICVR-BRW:TOOLTIP = ""
           RIPATH-BRW:VISIBLE = no
           RATES-BRW:VISIBLE = yes
           RATES-BRW:SENSITIVE = yes
           LL_SumShowAll:SENSITIVE = yes
           LL_SumShowAll = LL_CvrChoose
           RATES-BRW:TOOLTIP   = "Coverages Sum Insureds and Rates"
           LL_Rates = yes
           LC_Browse = "CVR"
           LD_TotPremium:VISIBLE = no
           Bn_LoadRates:VISIBLE = yes
           Bn_SaveRates:VISIBLE = yes
           Bn_LoadRates:SENSITIVE = (P_Action <> "View")
           Bn_SaveRates:SENSITIVE = (P_Action <> "View") AND LL_3UWMember
           SMARATES.CvrName:LABEL IN BROWSE RATES-BRW = " COVERAGES: S/Insureds &/or Rates" +
                               (IF LL_SumShowAll THEN " (All)" ELSE "(SI >0)").
    DISPLAY LL_SumShowAll
       WITH FRAME MAIN-FRAME.
    IF LL_SumShowAll THEN DO:
       OPEN QUERY RATES-BRW
            FOR EACH SMARATES WHERE SMARATES.FieldID = "$CVR" NO-LOCK.
    END.
    ELSE DO:
       OPEN QUERY RATES-BRW
            FOR EACH SMARATES WHERE SMARATES.FieldID = "$CVR"
                                AND (SMARATES.SumIns > 0 OR
                                     SMARATES.Rate > 0) NO-LOCK.
    END.
    ASSIGN LC_Label = ""
           LC_Label:VISIBLE = no.
    GET FIRST RATES-BRW.
    IF AVAILABLE SMARATES THEN DO:
       REPOSITION RATES-BRW TO RECID RECID(SMARATES).
       APPLY "ENTRY" TO RATES-BRW.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetValue MAIN-WIN 
PROCEDURE SetValue :
/* -----------------------------------------------------------
     Purpose:  Set Value in String Format
  Parameters:  
-------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_FieldType   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_FieldValue  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_FieldFormat AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_Value       AS CHAR NO-UNDO.

PC_Value = PC_FieldValue.
IF PC_FieldType = "C" AND
   NUM-ENTRIES(PC_FieldValue,"-") > 1 THEN DO:
   LI_WORK = INDEX(PC_FieldValue, "-").
   IF LI_Work > 0 THEN
      PC_Value = TRIM(SUBSTR(PC_FieldValue,LI_Work + 1)).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowHelp MAIN-WIN 
PROCEDURE ShowHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN BuildAddress.
   ASSIGN LC_RisksHelp = LC_RisksHelp + LC_RiskData
          LC_RisksHelp:TOOLTIP = "Risk U/W Help"
          LC_RisksHelp:FGCOLOR = LI_HelpColor
          LC_RisksHelp:SCREEN-VALUE = LC_RisksHelp
          Bn_ShowHelp:SENSITIVE = no
          Bn_RiskDetails:SENSITIVE = (LI_LoadedRisk = LI_RiskNo) AND 
                                     (LC_SMADetails <> "")
          MENU-ITEM m_NextSection:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
          MENU-ITEM m_PreviousSection:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
          MENU-ITEM m_GoBack:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
          MENU-ITEM m_ViewSubject:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = yes
          MENU-ITEM m_PrintSubjectAssured:SENSITIVE IN MENU POPUP-MENU-LC_RisksHelp = no.
   APPLY "ENTRY" TO LC_RisksHelp.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowRICessions MAIN-WIN 
PROCEDURE ShowRICessions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Label = "Computing R/I Cessions, Please Wait...".
    DISPLAY LC_Label WITH FRAME MAIN-FRAME.
    RUN ResetRisksBrowse.
    HIDE {&LIST-5} IN FRAME MAIN-FRAME.
    ASSIGN LC_Editor:VISIBLE = no
           LC_Header = "    R/I Cessions"
           LC_Header:SCREEN-VALUE = LC_Header
           LC_RisksHelp:VISIBLE = no
           LC_Header:VISIBLE = yes
           BYCVR-BRW:VISIBLE = no
           RATES-BRW:VISIBLE = no
           RIPATH-BRW:VISIBLE = yes
           RIPATH-BRW:SENSITIVE = yes
           LL_Advance:SENSITIVE = no
           LL_Rates = no
           LC_Browse = "RIP"
           LL_SumShowAll:VISIBLE = no
           LD_TotPremium:VISIBLE = no
           Bn_LoadRates:VISIBLE = no
           Bn_SaveRates:VISIBLE = no.

    RUN ComputeSummary.

    RUN UpdateRIPath.
    
    OPEN QUERY RIPATH-BRW
         FOR EACH SMARATES WHERE SMARATES.FieldID = "$RIP"
                             AND SMARATES.Premium > 0  NO-LOCK.
    GET FIRST RIPATH-BRW.
    IF AVAILABLE SMARATES THEN DO:
       REPOSITION RIPATH-BRW TO RECID RECID(SMARATES) NO-ERROR.
    END.
    ASSIGN RIPATH-BRW:TOOLTIP = "Reinsurance Cessions /Path"
           LC_Label = ""
           LC_Label:VISIBLE = no.
    APPLY "ENTRY" TO RIPATH-BRW.
    APPLY "VALUE-CHANGED" TO RIPATH-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowRiskDetails MAIN-WIN 
PROCEDURE ShowRiskDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Label = "Refreshing Object Assured, Please Wait..."
           LL_ReBuildSMA = yes.
    DISPLAY LC_Label WITH FRAME MAIN-FRAME.
    RUN BuildSMA.
    ASSIGN LC_Label = ""
           LC_Label:VISIBLE = no.
    APPLY "VALUE-CHANGED" TO RISKS-BRW.
    APPLY "ENTRY" TO LC_RisksHelp.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowSummary MAIN-WIN 
PROCEDURE ShowSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Label = "Computing Summary, Please Wait...".
    DISPLAY LC_Label WITH FRAME MAIN-FRAME.
    RUN ResetRisksBrowse.
    ASSIGN LC_Editor:VISIBLE = no
           LC_Header = "Covers Summary"
           LC_Header:SCREEN-VALUE = LC_Header
           LC_RisksHelp:VISIBLE = no
           LC_Header:VISIBLE = yes
           RATES-BRW:BGCOLOR = 8
           RIPATH-BRW:VISIBLE = no
           RICVR-BRW:VISIBLE = no
           RICVR-BRW:TOOLTIP = ""
           RATES-BRW:VISIBLE = yes
           RATES-BRW:SENSITIVE = yes
           RATES-BRW:TOOLTIP = "Coverages Summary"
           LL_SumShowAll:SENSITIVE = yes
           LL_SumShowAll = LL_SumChoose
           LL_Rates = no
           LC_Browse = "SUM"
           Bn_LoadRates:VISIBLE = no
           Bn_SaveRates:VISIBLE = no.
    DISPLAY LL_SumShowAll
       WITH FRAME MAIN-FRAME.

    RUN ComputeSummary.

    ASSIGN SMARATES.CvrName:LABEL IN BROWSE RATES-BRW = " COVERAGES SUMMARY" +
                    (IF LL_SumShowAll THEN " (All)" ELSE " (SI >0 only)").

    IF LL_SumShowAll THEN DO:
       OPEN QUERY RATES-BRW
            FOR EACH SMARATES WHERE SMARATES.FieldID = "$SUM" NO-LOCK.
    END.
    ELSE DO:
       OPEN QUERY RATES-BRW
            FOR EACH SMARATES WHERE SMARATES.FieldID = "$SUM"
                                AND SMARATES.SumIns > 0 NO-LOCK.
    END.
    GET FIRST RATES-BRW.
    IF AVAILABLE SMARATES THEN DO:
       REPOSITION RATES-BRW TO RECID RECID(SMARATES).
       APPLY "ENTRY" TO RATES-BRW.
    END.
    ASSIGN LD_TotPremium = LD_TotalPrem
           LC_Label = ""
           LC_Label:VISIBLE = no.
    DISPLAY LD_TotPremium
       WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SpecialClauses MAIN-WIN 
PROCEDURE SpecialClauses :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Program      AS CHAR           NO-UNDO.
DEF VAR VOID-HANDLE     AS WIDGET-HANDLE  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-WIN:SENSITIVE = no
          LC_Program  = "insur\PolSpcl.w"
          LC_Program  = GetProgram(LC_Program, GL_Develop)
          LC_Work     = P_Action
          VOID-HANDLE = ?.
   RUN VALUE(LC_Program) (BUFFER POLCOM,
                          BUFFER PERSONS,
                          BUFFER PRODUCT,
                          BUFFER PRODSTR,
                          LC_Work,
                          VOID-HANDLE).
   ASSIGN MAIN-WIN:SENSITIVE = yes.
   RUN ComputeSummary.
   APPLY "VALUE-CHANGED" TO RISKS-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UndoChanges MAIN-WIN 
PROCEDURE UndoChanges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you want to Undo your Changes, and" SKIP
           "Restore OLD Subject Matter Assured Data?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN.
   ASSIGN LC_Label = "Re-Loading Risk Original Data, Please Wait...".
   DISPLAY LC_Label WITH FRAME MAIN-FRAME.
   RUN LoadSMAData (LI_LoadedRisk).
   RUN OpenItemQuery. 
   ASSIGN LC_Label = ""
          LC_Label:VISIBLE = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateError MAIN-WIN 
PROCEDURE UpdateError :
/* ***********************************************************
   Purpose: Update POLSPCL Error Record 0 if Required and,
            Update Beneficiary Clause if PRODUCT.Beneficiary
  ********************************************************* */
DEF VAR LI_DTStamp AS INT   NO-UNDO.

DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType   = "9"   /* Error */
                  AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-ERROR.
   IF LI_NbrErr > 0  THEN DO:
      IF NOT AVAILABLE POLSPCL THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                POLSPCL.RecType     = "9"  /* Error */
                POLSPCL.RecNo       = 0
                POLSPCL.UserDefined = yes.
      END.                                     
      RUN lib\DTStamp.p(OUTPUT LI_DTStamp).
      ASSIGN POLSPCL.Details = LC_UWNotes + CRLF +
                               "(" + STRING(LI_DTStamp,"999999999") + ")".
      POLSPCL.UserDefined = yes.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "9"   /* Error */
                     AND POLSPCL.RecNo     = 0 NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      IF AVAILABLE POLSPCL THEN DO:
         DELETE POLSPCL.
      END.
   END.   

   IF PRODUCT.Beneficiary THEN DO:
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "8"      /* Beneficary */
                     AND POLSPCL.RecNo     = 1 EXCLUSIVE-LOCK NO-ERROR.
      IF NOT AVAILABLE POLSPCL THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                POLSPCL.RecType     = "8"
                POLSPCL.RecNo       = 1
                POLSPCL.UserDefined = yes.
      END.
      /* ASSIGN POLSPCL.Details = XLC_Beneficiary. */
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "8"
                     AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateNbrRisks MAIN-WIN 
PROCEDURE UpdateNbrRisks :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NbrRisks   AS INT  NO-UNDO.
FIND LAST POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
ASSIGN POLCOM.Nbr_Risks = POLSMA.SMA_No.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateRIPath MAIN-WIN 
PROCEDURE UpdateRIPath :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_TotSI     AS DEC NO-UNDO.
DEF VAR LD_TotPrem   AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FOR EACH RIPRATES:
       ASSIGN LD_TotSI = 0
              LD_TotPrem = 0.
       FOR EACH SMARATES WHERE SMARATES.Class_Code = RIPRATES.Class_Code
                           AND SMARATES.Path_Seq   = RIPRATES.Path_Seq
                           AND SMARATES.Path_Acc   = RIPRATES.Path_Acc
                           AND SMARATES.FieldID <> "$SUM" 
                           AND SMARATES.FieldID <> "$RIP"  
                           AND SMARATES.FieldID <> "$CVR" /*
                           AND SMARATES.Premium  > 0      */ NO-LOCK:
            
           /* Consider ONLY NON Globally Defined Coverages */
           FIND CVRRATES WHERE CVRRATES.Cover = SMARATES.Cover.
           IF CVRRATES.SumIns > 0 THEN DO:
              ASSIGN CVRRATES.AddToSI = SMARATES.AddToSI.
           END.
           ELSE DO:
              IF SMARATES.AddToSI THEN
                 ASSIGN LD_TotSI = LD_TotSI   + SMARATES.SumIns.
              ASSIGN LD_TotPrem  = LD_TotPrem + SMARATES.Premium.
           END.
       END. 
       
       /* Process Globally Defined Coverages */
       FOR EACH CVRRATES WHERE CVRRATES.Class_Code = RIPRATES.Class_Code
                           AND CVRRATES.Path_Seq   = RIPRATES.Path_Seq
                           AND CVRRATES.Path_Acc   = RIPRATES.Path_Acc
                           AND CVRRATES.SumIns  > 0 /*
                           AND CVRRATES.Premium > 0  */ NO-LOCK:
           IF CVRRATES.AddToSI THEN DO:
              ASSIGN LD_TotSI = LD_TotSI   + CVRRATES.SumIns.
           END.
           ASSIGN LD_TotPrem  = LD_TotPrem + CVRRATES.Premium.
       END.
        
       ASSIGN RIPRATES.SumIns  = LD_TotSI
              RIPRATES.Premium = LD_TotPrem.
       
       FIND SMARATES WHERE SMARATES.FieldID = "$RIP"
                       AND SMARATES.Cover   = RIPRATES.Cover.
       ASSIGN SMARATES.SumIns  = LD_TotSI
              SMARATES.Premium = LD_TotPrem.        
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-WIN 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_UWNotes = ""
          LI_NbrErr = 0.
   FOR EACH SMATMP NO-LOCK,
       EACH PRODSMA WHERE PRODSMA.Product = POLCOM.Product
                      AND PRODSMA.Str_No  = PRODSTR.Str_No
                      AND PRODSMA.FieldID = SMATMP.FieldID NO-LOCK,
       EACH SMAFIELD WHERE SMAFIELD.FieldID   = SMATMP.FieldID 
                       AND SMAFIELD.FieldType <> "H" NO-LOCK:
       IF PRODSMA.IsMandatory THEN DO:
          IF (SMAFIELD.GetSI AND
              SMATMP.SumIns = 0) OR
             (SMAFIELD.FieldType <> "V" AND
              SMATMP.BrowseField = "") THEN DO:
             ASSIGN LI_NbrErr  = LI_NbrErr + 1
                    LC_UWNotes = LC_UWNotes + CRLF +
                                   STRING(LI_NbrErr,">>9") + " - " + 
                                   SMATMP.FieldLabel + " IS MANDATORY!".
          END.
       END.
       IF SMAFIELD.GetSI AND
          SMATMP.SumIns > 0 AND
          SMATMP.RatesList = "" THEN DO:
          ASSIGN LI_NbrErr  = LI_NbrErr + 1
                 LC_UWNotes = LC_UWNotes + CRLF +
                              STRING(LI_NbrErr,">>9") + " - " + 
                              SMATMP.FieldLabel + " Has a Sum Insured w/o Rates!".
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

