&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PRODUCT FOR PRODUCT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\polcom.w
      PURPOSE:  Insurance Portfolio
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE FORCE-FIRST-UW   no
&SCOPED-DEFINE PRODUCT-NORMAL   (PRODUCT.Prod_Scod = "N")
&SCOPED-DEFINE PRODUCT-STOPPED  (PRODUCT.Prod_Scod = "S")
&SCOPED-DEFINE PRODUCT-EXTERNAL (PRODUCT.Prod_Scod = "X")

&SCOPED-DEFINE MODULE           CLAIMS
&SCOPED-DEFINE MAIN-TABLE       CLAIMS
&SCOPED-DEFINE MAIN-WHERE       
/* &SCOPED-DEFINE MAIN-VALIDATE     insur\Polcom.vld */
/* &SCOPED-DEFINE MANDATORY-LIST */
/* &SCOPED-DEFINE RETURN-LIST   */
&SCOPED-DEFINE CAPS-LIST        LC_ProdCode
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER ENTITY-RECID AS RECID.
DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
    DEF NEW SHARED VAR LL_CanEdit    AS LOG  NO-UNDO.
    DEF NEW SHARED VAR LL_1UWMember  AS LOG  NO-UNDO.
    DEF NEW SHARED VAR LL_2UWMember  AS LOG  NO-UNDO.
    DEF NEW SHARED VAR LL_3UWMember  AS LOG  NO-UNDO.
    DEF NEW SHARED VAR LI_UWLevel    AS INT  NO-UNDO.
    DEF NEW SHARED VAR lMainFleet AS LOG NO-UNDO.
    DEF NEW SHARED VAR lFleetMbr AS LOG NO-UNDO.
    DEF NEW SHARED VAR cFleetMain AS CHAR NO-UNDO.
    DEF NEW SHARED VAR cFleetStr AS CHAR NO-UNDO.
    DEF NEW SHARED VAR iFleetStrNo AS INT NO-UNDO.
&ELSE
DEF VAR ENTITY-RECID AS RECID NO-UNDO.
ENTITY-RECID = ?.
    DEF NEW SHARED VAR LL_CanEdit    AS LOG  INIT yes NO-UNDO.
    DEF NEW SHARED VAR LL_1UWMember  AS LOG  INIT yes NO-UNDO.
    DEF NEW SHARED VAR LL_2UWMember  AS LOG  INIT yes NO-UNDO.
    DEF NEW SHARED VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
    DEF NEW SHARED VAR LI_UWLevel    AS INT  INIT 0   NO-UNDO.
    DEF NEW SHARED VAR lMainFleet AS LOG NO-UNDO.
    DEF NEW SHARED VAR lFleetMbr AS LOG NO-UNDO.
    DEF NEW SHARED VAR cFleetMain AS CHAR NO-UNDO.
    DEF NEW SHARED VAR cFleetStr AS CHAR NO-UNDO.
    DEF NEW SHARED VAR iFleetStrNo AS INT NO-UNDO.
&ENDIF

{incl\TM-InitX.i}
{incl\GetProg.i}

DEF VAR LL_UnitOK     AS LOG  NO-UNDO.
DEF VAR LI_IntI       AS INT  NO-UNDO.

DEF VAR LC_Show       AS CHAR NO-UNDO.
DEF VAR LC_CC_Short   LIKE CURRENCY.Cur_Short NO-UNDO.
DEF VAR LC_Products   AS CHAR NO-UNDO.
DEF VAR LC_PROD_CODES AS CHAR NO-UNDO.
DEF VAR LC_ProdJrn    AS CHAR NO-UNDO.
DEF VAR LC_Journals   AS CHAR NO-UNDO.
DEF VAR LC_JrnNos     AS CHAR NO-UNDO.
DEF VAR LC_JrnCode    AS CHAR NO-UNDO.
DEF VAR LI_FirstYear  AS INT  NO-UNDO.
DEF VAR LL_ByJournal  AS LOG  NO-UNDO.
DEF VAR LL_ByInsured  AS LOG  NO-UNDO.

DEF VAR LC_FromType   AS CHAR NO-UNDO.
DEF VAR LC_ToType     AS CHAR NO-UNDO.
DEF VAR LC_FromProd   AS CHAR NO-UNDO.
DEF VAR LC_ToProd     AS CHAR NO-UNDO.
DEF VAR LC_OldAction  AS CHAR NO-UNDO.
DEF VAR LI_Errors     AS INT  NO-UNDO.
DEF VAR LC_Errors     AS CHAR NO-UNDO.
DEF VAR LD_WDate      AS DATE NO-UNDO.
DEF VAR LC_PolStatus  AS CHAR NO-UNDO.
DEF VAR P_Action      AS CHAR NO-UNDO.
DEF VAR LC_Action     AS CHAR NO-UNDO.
DEF VAR LC_Focus      AS CHAR INIT "M" NO-UNDO.
DEF VAR LL_Choice     AS LOG  NO-UNDO.
DEF VAR MAIN-REC      AS RECID         NO-UNDO.
DEF VAR LR_FindRec    AS RECID         NO-UNDO.
DEF VAR LH_Work       AS WIDGET-HANDLE NO-UNDO.
DEF VAR LC_Codes      AS CHAR          NO-UNDO.
DEF VAR LC_Descr      AS CHAR          NO-UNDO.
DEF VAR LC_Program    AS CHAR          NO-UNDO.
DEF VAR i             AS INT           NO-UNDO.
DEF VAR LL_Medical    AS LOG           NO-UNDO.
DEF VAR LL_OnePolicy  AS LOG           NO-UNDO.
DEF VAR LI_PolSerNo   AS INT           NO-UNDO. /* Policy s/n for wich to create 
                                                   a New Claim in case of Add */
DEF VAR LL_OldClaim   AS LOG           NO-UNDO.

DEF VAR LC_RecType    AS CHAR NO-UNDO. /* Added for SNA GRH */
DEF VAR LC_ShowData   AS CHAR          NO-UNDO.
DEF VAR LC_SProdCode  AS CHAR NO-UNDO.
DEF VAR LC_SShow      AS CHAR NO-UNDO.
DEF VAR LR_SRecID     AS RECID NO-UNDO.
DEF VAR LL_SavedQuery AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COVER-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CLAIMRI COVERAGE CLAIMS PERSONS POLCOM ~
CURRENCY

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW ~
CLAIMRI.CoverClass +  "-"  + COVERAGE.Eng_Desc CLAIMRI.SumInsured ~
CLAIMRI.ClaimedAmt CLAIMRI.Deductible CLAIMRI.ClaimEval CLAIMRI.ClaimPaid ~
CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid CLAIMRI.RecovEval CLAIMRI.Recovered ~
CLAIMRI.RecovEval - CLAIMRI.Recovered CLAIMRI.FeesEval CLAIMRI.FeesPaid ~
CLAIMRI.FeesEval - CLAIMRI.FeesPaid 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define QUERY-STRING-COVER-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo ~
 AND CLAIMRI.RecType = "1" NO-LOCK, ~
      EACH COVERAGE WHERE COVERAGE.Cover = CLAIMRI.CoverClass NO-LOCK
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo ~
 AND CLAIMRI.RecType = "1" NO-LOCK, ~
      EACH COVERAGE WHERE COVERAGE.Cover = CLAIMRI.CoverClass NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW CLAIMRI COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW CLAIMRI
&Scoped-define SECOND-TABLE-IN-QUERY-COVER-BRW COVERAGE


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
TRIM(CLAIMS.Product) +  "/" +  TRIM(String(CLAIMS.Policy_No,">>>>>>>9")) ~
PERSONS.FirstName +  " "  +  (IF (PERSONS.Father <>  "" ) THEN (PERSONS.Father +  " " ) ELSE ( "" )) + PERSONS.Family ~
CLAIMS.Sub_Journal +  "/"  +  STRING(CLAIMS.ClaimYear,"9999") + "/" + trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) ~
CLAIMS.DateOccured ~
SUBSTRING ( STRING ((POLCOM.Policy_Seq + 100),"9999"),1,2) ~
CURRENCY.Cur_Short +  " "  + Trim(String(CLAIMS.ClaimedAmt, "->>>,>>>,>>>,>>9.99<")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.ClaimStatus >= LC_FromType ~
 AND CLAIMS.ClaimStatus <= LC_ToType ~
 AND CLAIMS.Product >= LC_FromProd ~
 AND CLAIMS.Product <= LC_ToProd NO-LOCK, ~
      EACH PERSONS OF CLAIMS NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK, ~
      EACH CURRENCY OF CLAIMS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.ClaimStatus >= LC_FromType ~
 AND CLAIMS.ClaimStatus <= LC_ToType ~
 AND CLAIMS.Product >= LC_FromProd ~
 AND CLAIMS.Product <= LC_ToProd NO-LOCK, ~
      EACH PERSONS OF CLAIMS NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK, ~
      EACH CURRENCY OF CLAIMS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CLAIMS PERSONS POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CLAIMS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CLAIMS.VoidClaim CLAIMS.Src_of_Bus ~
CLAIMS.ClaimStatus CLAIMS.DeclSigned CLAIMS.CriticalClaim ~
CLAIMS.ExpertReport CLAIMS.LegalAction CLAIMS.ToReview CLAIMS.XGracia 
&Scoped-define ENABLED-TABLES CLAIMS
&Scoped-define FIRST-ENABLED-TABLE CLAIMS
&Scoped-Define ENABLED-OBJECTS B_Open B_Add Btn-MotorSearch B_Edit B_Query ~
B_Reports B_HELP B_Done LC_ProdCode CB_Product CB_ShowStatus CB_Journals ~
LC_Journal LI_Year LI_ClaimNo LI_InsuredPIN MAIN-BRW B_REOPEN CB_Show ~
LC_Claimants Bn_MotorClaim LL_Evaluated Bn_OldCLaim COVER-BRW 
&Scoped-Define DISPLAYED-FIELDS CLAIMS.VoidClaim CLAIMS.Src_of_Bus ~
CLAIMS.ClaimStatus CLAIMS.DeclSigned CLAIMS.CriticalClaim ~
CLAIMS.ExpertReport CLAIMS.LegalAction CLAIMS.ToReview CLAIMS.XGracia ~
CLAIMS.StatusDate CLAIMS.DateDeclared CLAIMS.DateOccured POLCOM.Inception ~
POLCOM.Expiry POLCOM.EndInception 
&Scoped-define DISPLAYED-TABLES CLAIMS POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE CLAIMS
&Scoped-define SECOND-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_ProdCode CB_Product LI_Policy ~
CB_ShowStatus CB_Journals LC_Journal LI_Year LI_ClaimNo LI_InsuredPIN ~
CB_Show LC_Claimants LL_Evaluated FI_IntClmNo LI_PIN LC_MName LI_InsPIN ~
LC_IName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CLAIMS.VoidClaim CLAIMS.ClaimStatus CLAIMS.DeclSigned ~
CLAIMS.CriticalClaim CLAIMS.ExpertReport CLAIMS.LegalAction CLAIMS.ToReview ~
LL_Evaluated CLAIMS.XGracia CLAIMS.StatusDate CLAIMS.DateDeclared ~
CLAIMS.DateOccured POLCOM.Inception POLCOM.Expiry POLCOM.EndInception 
&Scoped-define List-6 LC_ProdCode CB_Product LI_InsuredPIN 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-LC_Claimants 
       MENU-ITEM m_Print        LABEL "Print..."      .

DEFINE MENU POPUP-MENU-LC_Journal 
       MENU-ITEM m_SelectJournal LABEL "Select and View Journal"
       MENU-ITEM m_ViewbyJournal LABEL "View by Journal"
       MENU-ITEM m_FindJournaLastClaim LABEL "Find Journal Last Claim"
       RULE
       MENU-ITEM m_ResetQuery   LABEL "Reset Query"   .

DEFINE MENU POPUP-MENU-MAIN-BRW 
       MENU-ITEM m_View_Claim_Details LABEL "View Claim Details"
       MENU-ITEM m_Edit_Selected_Claim LABEL "Edit Selected Claim"
       RULE
       MENU-ITEM m_Find_a_Claim LABEL "Find a Claim..."
       MENU-ITEM m_FindMotorPolicy LABEL "Find Motor Policy..."
       RULE
       MENU-ITEM m_Get_Policy_Claims LABEL "Get Selected Policy Claims"
       MENU-ITEM m_Get_Insureds_Claims LABEL "Get Selected Insured's Claims"
       RULE
       MENU-ITEM m_View_Journal_Claims LABEL "View this Journal Claims"
       MENU-ITEM m_Find_Journals_Last_Claim LABEL "Find Journal's Last Claim"
       RULE
       MENU-ITEM m_BrowseResetQuery LABEL "Reset Query"   .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_MedClaim 
     IMAGE-UP FILE "icons\plus":U
     IMAGE-INSENSITIVE FILE "icons\plus-i":U NO-FOCUS
     LABEL "Change Insured on Policy Medical Claims" 
     SIZE 4 BY 1 TOOLTIP "Correct Medical Claims"
     FONT 4.

DEFINE BUTTON Bn_MotorClaim 
     IMAGE-UP FILE "icons\cars":U
     LABEL "Find Vehicle..." 
     SIZE 8.2 BY 1.71 TOOLTIP "Search for Motor Vehicle"
     FONT 4.

DEFINE BUTTON Bn_OldCLaim 
     LABEL "Create Old Claim" 
     SIZE 19.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ResetQuery 
     LABEL "Reset Query" 
     SIZE 31.4 BY 1.14
     FONT 23.

DEFINE BUTTON Bn_Void 
     LABEL "Flag as Void" 
     SIZE 19.2 BY 1.14 TOOLTIP "Flag Selected Claim no as Void"
     FONT 4.

DEFINE BUTTON Btn-MotorSearch  NO-FOCUS FLAT-BUTTON
     LABEL "Adv.Search" 
     SIZE 12 BY 1.05 TOOLTIP "Advanced Motor Claims"
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Exit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_MedDefaults 
     LABEL "Defaults" 
     SIZE 12 BY 1.05 TOOLTIP "Set Medical Claims Defaults"
     FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Query 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U
     LABEL "Find Claims":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Find a Claim".

DEFINE BUTTON B_REOPEN 
     LABEL "&ReOpen Claim" 
     SIZE 19 BY 1.14
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_Journals AS CHARACTER FORMAT "X(256)":U 
     LABEL "Journal" 
     VIEW-AS COMBO-BOX INNER-LINES 11
     DROP-DOWN-LIST
     SIZE 36.4 BY 1 TOOLTIP "Select Claim Journal"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Product AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS COMBO-BOX SORT INNER-LINES 20
     LIST-ITEMS "All" 
     DROP-DOWN-LIST
     SIZE 55.2 BY 1 TOOLTIP "Select Product"
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE CB_Show AS CHARACTER FORMAT "X(256)":U INITIAL "3- Claimant(s) Information" 
     LABEL "Display" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "1- Subject Matter Assured Description","2- Claim Description","3- Claimant(s) Information","4- Recovery Notes","5- Claim Status Notes","6- Claim Errors" 
     DROP-DOWN-LIST
     SIZE 45 BY 1
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE CB_ShowStatus AS CHARACTER FORMAT "X(256)":U INITIAL "Pending Claims" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "All Claims","Pending Claims","Settled Claims","Closed Claims" 
     DROP-DOWN-LIST
     SIZE 22.8 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT ">>>>":U INITIAL 0 
     VIEW-AS COMBO-BOX INNER-LINES 21
     LIST-ITEMS "2000","1999","1998" 
     DROP-DOWN-LIST
     SIZE 10 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Claimants AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 76.8 BY 2.62
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE FI_IntClmNo AS CHARACTER FORMAT "X(15)":U 
     LABEL "" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 5 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_HasClaim AS CHARACTER FORMAT " X(256)":U INITIAL " Has No Claim Record" 
      VIEW-AS TEXT 
     SIZE 76.8 BY .81
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_IName AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 63.8 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Journal AS CHARACTER FORMAT "XX":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1.05 TOOLTIP "Official Claim Journal"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 63.8 BY .62 TOOLTIP "Policyholder"
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdCode AS CHARACTER FORMAT "X(3)":U 
     LABEL "Pro&duct" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_ClaimNo AS INTEGER FORMAT ">>>>>>>>>":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "Claim no"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_InsuredPIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_Policy AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Policy" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE IMAGE IMG-EVENT
     FILENAME "icons\lighton":U
     SIZE 6.6 BY 1.62 TOOLTIP "Show Event".

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 148.2 BY 1.86.

DEFINE VARIABLE LL_Evaluated AS LOGICAL INITIAL no 
     LABEL "Evaluated" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.2 BY .81
     FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      CLAIMRI, 
      COVERAGE SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CLAIMS, 
      PERSONS, 
      POLCOM, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW MAIN-WIN _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      CLAIMRI.CoverClass +  "-"  + COVERAGE.Eng_Desc COLUMN-LABEL "Claimed Coverage" FORMAT "X(35)":U
            WIDTH 35.4 COLUMN-FONT 4
      CLAIMRI.SumInsured FORMAT ">>>,>>>,>>>,>>>":U COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      CLAIMRI.ClaimedAmt FORMAT "->>>,>>>,>>>,>>9.99<":U COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      CLAIMRI.Deductible FORMAT "->>>,>>>,>>9.99<":U COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.ClaimEval COLUMN-LABEL "Claim Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CLAIMRI.ClaimPaid COLUMN-LABEL "Claims Paid Amt." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid COLUMN-LABEL "O/S Claims Amt." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CLAIMRI.RecovEval COLUMN-LABEL "Recovery Eval." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.Recovered FORMAT "->>>,>>>,>>>,>>9.99<":U COLUMN-FGCOLOR 9
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.RecovEval - CLAIMRI.Recovered COLUMN-LABEL "O/S Recovery" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.FeesEval COLUMN-LABEL "Fees Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      CLAIMRI.FeesPaid COLUMN-LABEL "Total Fees Paid" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      CLAIMRI.FeesEval - CLAIMRI.FeesPaid COLUMN-LABEL "O/S Fees Amt." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 148.2 BY 5.19
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      TRIM(CLAIMS.Product) +  "/" +  TRIM(String(CLAIMS.Policy_No,">>>>>>>9")) COLUMN-LABEL "Policy No" FORMAT "X(15)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      PERSONS.FirstName +  " "  +  (IF (PERSONS.Father <>  "" ) THEN (PERSONS.Father +  " " ) ELSE ( "" )) + PERSONS.Family COLUMN-LABEL "I  n  s  u  r  e  d" FORMAT "X(45)":U
            WIDTH 45.4 COLUMN-FONT 4
      CLAIMS.Sub_Journal +  "/"  +  STRING(CLAIMS.ClaimYear,"9999") + "/" + trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) COLUMN-LABEL "Claim Official#" FORMAT "X(18)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      CLAIMS.DateOccured FORMAT "99/99/9999":U
      SUBSTRING ( STRING ((POLCOM.Policy_Seq + 100),"9999"),1,2) COLUMN-LABEL "P/Yr" FORMAT " XX":U
      CURRENCY.Cur_Short +  " "  + Trim(String(CLAIMS.ClaimedAmt, "->>>,>>>,>>>,>>9.99<")) COLUMN-LABEL "Claimed Amount" FORMAT "X(25)":U
            WIDTH 25.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 128.4 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.33 COL 2.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.33 COL 8.2 HELP
          "Insert / Add a New Record"
     Btn-MotorSearch AT ROW 4 COL 135.8 HELP
          "Advanced Motor Search"
     B_Edit AT ROW 1.33 COL 13.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.33 COL 19.4 HELP
          "Delete Selected Record"
     B_Query AT ROW 1.33 COL 26.4 HELP
          "Search for Claim"
     B_Reports AT ROW 1.33 COL 132.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.33 COL 138 HELP
          "Help"
     B_Done AT ROW 1.33 COL 143.6 HELP
          "Exit this Process"
     LC_ProdCode AT ROW 1.43 COL 40 COLON-ALIGNED HELP
          "Enter Product Code (Leave Empty for All)" DEBLANK  AUTO-RETURN 
     CB_Product AT ROW 1.43 COL 50.6 COLON-ALIGNED HELP
          "Select Product you want to Display" NO-LABEL
     LI_Policy AT ROW 1.43 COL 116.2 COLON-ALIGNED HELP
          "Enter Policy no (0 for all)" DEBLANK  AUTO-RETURN 
     B_MedDefaults AT ROW 2.95 COL 135.8 HELP
          "Set Medical Claims Defaults"
     CB_ShowStatus AT ROW 3.19 COL 7.2 COLON-ALIGNED
     Bn_MedClaim AT ROW 12.81 COL 89.6 HELP
          "Correct Policy Medical Claims"
     CB_Journals AT ROW 3.19 COL 40 COLON-ALIGNED
     LC_Journal AT ROW 3.19 COL 76.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Year AT ROW 3.19 COL 82.6 COLON-ALIGNED HELP
          "Select Year of Claim" NO-LABEL
     LI_ClaimNo AT ROW 3.19 COL 92.8 COLON-ALIGNED HELP
          "Enter Claim Official no" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_InsuredPIN AT ROW 3.19 COL 116.2 COLON-ALIGNED HELP
          "Enter Insured PIN" DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 4.48 COL 1.8 HELP
          "Insurance Portfolio"
     CLAIMS.VoidClaim AT ROW 5.86 COL 130.8
          LABEL "Void Claim#"
          VIEW-AS TOGGLE-BOX
          SIZE 20.2 BY .86
          FGCOLOR 0 FONT 23
     CLAIMS.Src_of_Bus AT ROW 6.81 COL 130.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.4 BY 1.81 TOOLTIP "Source of Business"
          FGCOLOR 1 FONT 4
     CLAIMS.ClaimStatus AT ROW 8.71 COL 133 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Pending", "1":U,
"Settled", "2":U,
"Closed", "3":U
          SIZE 15.8 BY 2.48 TOOLTIP "Claim Status"
          FGCOLOR 4 FONT 23
     B_REOPEN AT ROW 12 COL 131 HELP
          "Reopen a closed claim"
     CLAIMS.DeclSigned AT ROW 13.29 COL 125.6
          VIEW-AS TOGGLE-BOX
          SIZE 22.2 BY .71
          FGCOLOR 4 FONT 4
     CLAIMS.CriticalClaim AT ROW 14 COL 125.6
          VIEW-AS TOGGLE-BOX
          SIZE 24.4 BY .71
          FGCOLOR 4 FONT 4
     CLAIMS.ExpertReport AT ROW 14.71 COL 125.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .71
          FGCOLOR 4 FONT 4
     Bn_ResetQuery AT ROW 14.76 COL 57.6 HELP
          "Reset Previous Query"
     CB_Show AT ROW 14.81 COL 10.2 COLON-ALIGNED HELP
          "Select what to display below"
     CLAIMS.LegalAction AT ROW 15.43 COL 125.6
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .71
          FGCOLOR 4 FONT 4
     LC_Claimants AT ROW 15.91 COL 12.2 NO-LABEL
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 150.4 BY 23.1
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     Bn_Void AT ROW 16.19 COL 105.6 HELP
          "Make Selected Claim no as Void"
     CLAIMS.ToReview AT ROW 16.19 COL 125.6
          VIEW-AS TOGGLE-BOX
          SIZE 14.6 BY .71
          FGCOLOR 1 FONT 4
     Bn_MotorClaim AT ROW 16.81 COL 2 HELP
          "Find Motor Policy Using Vehicle data"
     LL_Evaluated AT ROW 16.86 COL 125.6
     Bn_OldCLaim AT ROW 17.38 COL 105.6 HELP
          "Create an Old System Claim"
     CLAIMS.XGracia AT ROW 17.71 COL 125.6
          LABEL "Ex-Gracia"
          VIEW-AS TOGGLE-BOX
          SIZE 17.2 BY .81 TOOLTIP "X/Gracia status"
          FGCOLOR 4 FONT 23
     COVER-BRW AT ROW 18.67 COL 1.8 HELP
          "Coverages of Selected Policy/Proposal"
     FI_IntClmNo AT ROW 5.1 COL 135 COLON-ALIGNED
     CLAIMS.StatusDate AT ROW 11.24 COL 133.8 COLON-ALIGNED
          LABEL "at"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Status date"
          BGCOLOR 12 FGCOLOR 15 
     LI_PIN AT ROW 12.48 COL 10.2 COLON-ALIGNED HELP
          "Enter Policy Holder PIN" DEBLANK  AUTO-RETURN 
     LC_MName AT ROW 12.48 COL 25.2 NO-LABEL
     CLAIMS.DateDeclared AT ROW 12.48 COL 108.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 0 FGCOLOR 14 
     CLAIMS.DateOccured AT ROW 13.1 COL 108.8 COLON-ALIGNED
          LABEL "Occured on"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 0 FGCOLOR 14 
     LI_InsPIN AT ROW 13.19 COL 10.2 COLON-ALIGNED HELP
          "Enter Insured PIN" DEBLANK  AUTO-RETURN 
     LC_IName AT ROW 13.19 COL 25.2 NO-LABEL
     POLCOM.Inception AT ROW 13.86 COL 108.8 COLON-ALIGNED
          LABEL "Policy Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Related Policy Inception"
          BGCOLOR 0 FGCOLOR 11 
     LC_HasClaim AT ROW 13.91 COL 10.2 COLON-ALIGNED NO-LABEL
     POLCOM.Expiry AT ROW 14.48 COL 108.8 COLON-ALIGNED
          LABEL "Policy Expiry"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Related Policy Expiry"
          BGCOLOR 0 FGCOLOR 11 
     POLCOM.EndInception AT ROW 15.1 COL 108.8 COLON-ALIGNED
          LABEL "Endors.Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Related Endorsement Inception"
          BGCOLOR 0 FGCOLOR 11 
     TOOLBAR-RECT AT ROW 1.05 COL 1.8
     IMG-EVENT AT ROW 16 COL 89.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 150.4 BY 23.1
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Other Settings: COMPILE
   Temp-Tables and Buffers:
      TABLE: B-PRODUCT B "?" ? ims PRODUCT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Insurance Claims"
         COLUMN             = 8.6
         ROW                = 5.81
         HEIGHT             = 23.1
         WIDTH              = 150.4
         MAX-HEIGHT         = 23.1
         MAX-WIDTH          = 150.4
         VIRTUAL-HEIGHT     = 23.1
         VIRTUAL-WIDTH      = 150.4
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
/* BROWSE-TAB MAIN-BRW LI_InsuredPIN MAIN-FRAME */
/* BROWSE-TAB COVER-BRW XGracia MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR BUTTON Bn_MedClaim IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_MedClaim:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_ResetQuery IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_ResetQuery:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Void IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CLAIMS-MAIN".

/* SETTINGS FOR BUTTON B_MedDefaults IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_MedDefaults:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_Product IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR RADIO-SET CLAIMS.ClaimStatus IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       COVER-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 4.

/* SETTINGS FOR TOGGLE-BOX CLAIMS.CriticalClaim IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN CLAIMS.DateDeclared IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.DateOccured IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.DeclSigned IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.ExpertReport IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN FI_IntClmNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       FI_IntClmNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR IMAGE IMG-EVENT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       IMG-EVENT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
ASSIGN 
       LC_Claimants:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-LC_Claimants:HANDLE
       LC_Claimants:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_HasClaim IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_HasClaim:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_IName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       LC_Journal:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-LC_Journal:HANDLE.

/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_ProdCode IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.LegalAction IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_InsuredPIN IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Policy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Evaluated IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       MAIN-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-MAIN-BRW:HANDLE.

/* SETTINGS FOR FILL-IN CLAIMS.StatusDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.ToReview IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.VoidClaim IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.XGracia IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVER-BRW
/* Query rebuild information for BROWSE COVER-BRW
     _TblList          = "ims.CLAIMRI,ims.COVERAGE WHERE ims.CLAIMRI ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
 AND CLAIMRI.RecType = ""1"""
     _JoinCode[2]      = "COVERAGE.Cover = CLAIMRI.CoverClass"
     _FldNameList[1]   > "_<CALC>"
"CLAIMRI.CoverClass +  ""-""  + COVERAGE.Eng_Desc" "Claimed Coverage" "X(35)" ? ? ? 4 ? ? ? no ? no no "35.4" yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMRI.SumInsured
"CLAIMRI.SumInsured" ? ">>>,>>>,>>>,>>>" "decimal" 15 3 ? 3 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CLAIMRI.ClaimedAmt
"CLAIMRI.ClaimedAmt" ? "->>>,>>>,>>>,>>9.99<" "decimal" 15 0 ? 0 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CLAIMRI.Deductible
"CLAIMRI.Deductible" ? "->>>,>>>,>>9.99<" "decimal" 15 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CLAIMRI.ClaimEval
"CLAIMRI.ClaimEval" "Claim Evaluation" "->>>,>>>,>>>,>>9.99<" "decimal" 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CLAIMRI.ClaimPaid
"CLAIMRI.ClaimPaid" "Claims Paid Amt." "->>>,>>>,>>>,>>9.99<" "decimal" 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid" "O/S Claims Amt." "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CLAIMRI.RecovEval
"CLAIMRI.RecovEval" "Recovery Eval." "->>>,>>>,>>>,>>9.99<" "decimal" ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.CLAIMRI.Recovered
"CLAIMRI.Recovered" ? "->>>,>>>,>>>,>>9.99<" "decimal" ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"CLAIMRI.RecovEval - CLAIMRI.Recovered" "O/S Recovery" "->>>,>>>,>>>,>>9.99<" ? ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.CLAIMRI.FeesEval
"CLAIMRI.FeesEval" "Fees Evaluation" "->>>,>>>,>>>,>>9.99<" "decimal" ? 4 ? 4 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > ims.CLAIMRI.FeesPaid
"CLAIMRI.FeesPaid" "Total Fees Paid" "->>>,>>>,>>>,>>9.99<" "decimal" ? 4 ? 4 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > "_<CALC>"
"CLAIMRI.FeesEval - CLAIMRI.FeesPaid" "O/S Fees Amt." "->>>,>>>,>>>,>>9.99<" ? ? 4 ? 4 15 ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CLAIMS,ims.PERSONS OF ims.CLAIMS,ims.POLCOM WHERE ims.CLAIMS ...,ims.CURRENCY OF ims.CLAIMS"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,"
     _Where[1]         = "CLAIMS.ClaimStatus >= LC_FromType
 AND CLAIMS.ClaimStatus <= LC_ToType
 AND CLAIMS.Product >= LC_FromProd
 AND CLAIMS.Product <= LC_ToProd"
     _JoinCode[3]      = "POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo"
     _FldNameList[1]   > "_<CALC>"
"TRIM(CLAIMS.Product) +  ""/"" +  TRIM(String(CLAIMS.Policy_No,"">>>>>>>9""))" "Policy No" "X(15)" ? 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"PERSONS.FirstName +  "" ""  +  (IF (PERSONS.Father <>  """" ) THEN (PERSONS.Father +  "" "" ) ELSE ( """" )) + PERSONS.Family" "I  n  s  u  r  e  d" "X(45)" ? ? ? 4 ? ? ? no ? no no "45.4" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"CLAIMS.Sub_Journal +  ""/""  +  STRING(CLAIMS.ClaimYear,""9999"") + ""/"" + trim(String(CLAIMS.ClaimNo,"">>>>>>>>9""))" "Claim Official#" "X(18)" ? 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.CLAIMS.DateOccured
     _FldNameList[5]   > "_<CALC>"
"SUBSTRING ( STRING ((POLCOM.Policy_Seq + 100),""9999""),1,2)" "P/Yr" " XX" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"CURRENCY.Cur_Short +  "" ""  + Trim(String(CLAIMS.ClaimedAmt, ""->>>,>>>,>>>,>>9.99<""))" "Claimed Amount" "X(25)" ? ? ? ? ? ? ? no ? no no "25.6" yes no no "U" "" ""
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


&Scoped-define SELF-NAME Bn_MedClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MedClaim MAIN-WIN
ON CHOOSE OF Bn_MedClaim IN FRAME MAIN-FRAME /* Change Insured on Policy Medical Claims */
DO:
   IF GC_CoDir = "SNA" THEN
      RUN PatchMedicalClaim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_MotorClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MotorClaim MAIN-WIN
ON CHOOSE OF Bn_MotorClaim IN FRAME MAIN-FRAME /* Find Vehicle... */
DO:
   RUN FindMotorPolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_OldCLaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_OldCLaim MAIN-WIN
ON CHOOSE OF Bn_OldCLaim IN FRAME MAIN-FRAME /* Create Old Claim */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF LC_ProdCode = "" OR
      LI_Policy   = 0  OR
      LI_PolSerNo = 0 THEN DO:
      MESSAGE "A Valid Policy No must be Entered"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   LL_OldClaim = yes.
   RUN NewClaim.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ResetQuery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ResetQuery MAIN-WIN
ON CHOOSE OF Bn_ResetQuery IN FRAME MAIN-FRAME /* Reset Query */
DO:
   RUN ResetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Void
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Void MAIN-WIN
ON CHOOSE OF Bn_Void IN FRAME MAIN-FRAME /* Flag as Void */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   RUN MakeVoid.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-MotorSearch
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-MotorSearch MAIN-WIN
ON CHOOSE OF Btn-MotorSearch IN FRAME MAIN-FRAME /* Adv.Search */
/*DEF VAR LC_Recid AS RECID NO-UNDO.
    RUN "Insur\Claims\MotorClaims\MotorClmSearch.w"(NO, INPUT-OUTPUT LC_Recid).
    REPOSITION Main-Brw TO RECID LC_Recid NO-ERROR. */

/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO:
  
   LC_Work = "".
   RUN "Insur\Claims\MotorClaims\TLSearch.w"(NO, INPUT-OUTPUT LC_Work) .
   
   IF LC_Work <> "" AND LC_Work <> ? THEN DO:
      LI_Work = INTEGER(ENTRY(1,LC_Work)).
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.ClaimSerNo = LI_Work NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         ASSIGN LR_FindRec  = RECID(MAIN-BUFFER)
                LC_ProdCode = MAIN-BUFFER.Product
                LI_Policy   = MAIN-BUFFER.Policy
                LC_Show     = MAIN-BUFFER.ClaimStatus
                CB_ShowStatus = ENTRY(INTEGER(LC_Show) + 1, CB_ShowStatus:LIST-ITEMS)
                LI_WORK     = LOOKUP(LC_ProdCode, LC_PROD_CODES)
                CB_Product  = ENTRY(LI_Work,CB_Product:LIST-ITEMS)
                LC_FromProd = LC_ProdCode
                LC_ToProd   = LC_FromProd.
         DISPLAY LC_ProdCode CB_Product LI_Policy CB_ShowStatus
            WITH FRAME MAIN-FRAME.
         ASSIGN LC_SProdCode = LC_ProdCode
                LC_SShow     = LC_Show
                LL_SavedQuery = yes
                LR_SRecID = RECID(MAIN-BUFFER).
         /*
         RUN ResetQuery.
         */
         RUN SaveQueryData.
         OPEN QUERY MAIN-BRW 
              FOR EACH CLAIMS WHERE CLAIMS.Sub_Journal = MAIN-BUFFER.Sub_Journal
                                AND CLAIMS.ClaimYear = MAIN-BUFFER.ClaimYear
                                AND CLAIMS.ClaimNo = MAIN-BUFFER.ClaimNo NO-LOCK,
                  EACH PERSONS OF CLAIMS NO-LOCK,
                  EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                  EACH CURRENCY OF CLAIMS NO-LOCK.
         APPLY "ENTRY" TO MAIN-BRW.
      END.
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF LC_ProdCode = "" OR
      LI_Policy   = 0  OR
      LI_PolSerNo = 0 THEN DO:
      MESSAGE "A Valid Policy No must be Entered" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   LL_OldClaim = no.
   RUN NewClaim.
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


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   ASSIGN LC_Action = "Edit".
    IF GC_CoDir = "Medgulf" AND LC_JOURNAL = "20" AND INDEX(CLAIMS.WordIdx,"TC$") > 0 THEN DO:
       MESSAGE "This is an external Claim from (Motion)" SKIP(1)
               " So, EDIT is is not allowed."
               VIEW-AS ALERT-BOX ERROR.
               RETURN NO-APPLY.
    END.
   RUN ClaimRecord.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define SELF-NAME B_MedDefaults
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_MedDefaults MAIN-WIN
ON CHOOSE OF B_MedDefaults IN FRAME MAIN-FRAME /* Defaults */
DO:
   RUN SetDefaults.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   ASSIGN LC_Action = "View".
   RUN ClaimRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Query
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Query MAIN-WIN
ON CHOOSE OF B_Query IN FRAME MAIN-FRAME /* Find Claims */
DO:
   RUN FindClaim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_REOPEN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_REOPEN MAIN-WIN
ON CHOOSE OF B_REOPEN IN FRAME MAIN-FRAME /* ReOpen Claim */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   RUN ReOpen.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Journals
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Journals MAIN-WIN
ON VALUE-CHANGED OF CB_Journals IN FRAME MAIN-FRAME /* Journal */
DO:
   ASSIGN LC_Work = CB_Journals
          CB_Journals.
   IF LC_Work = CB_Journals THEN RETURN NO-APPLY.
   ASSIGN LI_Work = LOOKUP(CB_Journals, LC_Journals)
          LC_JrnCode = ENTRY(LI_Work,LC_JrnNos)
          LC_Journal = LC_JrnCode
          LC_ProdCode = ""
          CB_Product  = ENTRY(1, CB_Product:LIST-ITEMS).
   IF GC_CoDir = "MEDGULF" AND LC_JOURNAL = "02" THEN DO:
      RUN GetInterClmNo.
   END.
   ELSE DO:
      HIDE FI_IntclmNo IN FRAME MAIN-FRAME.
   END.
   DISPLAY LC_ProdCode CB_Product LC_Journal WITH FRAME MAIN-FRAME.
   RUN ViewByJournal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Product MAIN-WIN
ON VALUE-CHANGED OF CB_Product IN FRAME MAIN-FRAME
DO:
   DEF VAR i AS INT NO-UNDO.
   DEF VAR j AS INT NO-UNDO.
   ASSIGN {&SELF-NAME}
          i = CB_Product:LOOKUP(CB_Product)
          LC_FromProd = ENTRY(i,LC_PROD_CODES)
          LC_ProdCode = LC_FromProd
          LC_ProdCode:SCREEN-VALUE = LC_FromProd.
   IF i = 1 THEN DO:
      ASSIGN LC_FromProd = ""
             LC_ToProd   = "ZZZ"
             LC_ProdCode = ""
             LC_ProdCode:SCREEN-VALUE = ""
             LC_JrnCode = ""
             CB_Journals = ENTRY(1, CB_Journals:LIST-ITEMS)
             LI_Policy = 0
             LI_Policy:SENSITIVE = no
             LI_Policy:SCREEN-VALUE = ""
             LC_Show = (IF LC_Show = "0" THEN "1" ELSE LC_Show)
             CB_ShowStatus = ENTRY(INTEGER(LC_Show) + 1, CB_ShowStatus:LIST-ITEMS).
      DISPLAY CB_ShowStatus CB_Journals WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN LC_ToProd   = LC_FromProd
             LC_ProdCode = LC_FromProd
             LC_ProdCode:SCREEN-VALUE = LC_FromProd
             LI_Policy:SENSITIVE = yes
             LC_JrnCode = ENTRY(i, LC_ProdJrn)
             j = MAXIMUM(LOOKUP(LC_JrnCode,LC_JrnNos),1)
             CB_Journals = ENTRY(j, LC_Journals).
      DISPLAY CB_Journals WITH FRAME MAIN-FRAME.
      FIND PRODUCT WHERE PRODUCT.Product = LC_ProdCode NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN DO:
         FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
         IF AVAILABLE BRANCH THEN DO:
            ASSIGN LC_Journal = BRANCH.Sub_Journal.
            DISPLAY LC_Journal
               WITH FRAME MAIN-FRAME.
         END.
      END.
   END.
   APPLY "VALUE-CHANGED" TO CB_ShowStatus.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Show MAIN-WIN
ON VALUE-CHANGED OF CB_Show IN FRAME MAIN-FRAME /* Display */
DO:
   ASSIGN CB_Show
          LC_ShowData = SUBSTR(CB_Show,1,1).
   RUN ProcessObject (LC_ShowData).
   DISPLAY LC_Claimants WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_ShowStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_ShowStatus MAIN-WIN
ON VALUE-CHANGED OF CB_ShowStatus IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN CB_ShowStatus.
   CASE CB_ShowStatus:
        WHEN "All Claims"     THEN LC_Show = "0".
        WHEN "Pending Claims" THEN LC_Show = "1".
        WHEN "Settled Claims" THEN LC_Show = "2".
        WHEN "Closed Claims"  THEN LC_Show = "3".
   END CASE.
   IF LC_Show = "0" THEN
      ASSIGN LC_FromType = "1"
             LC_ToType   = "3".
   ELSE
      ASSIGN LC_FromType = LC_Show
             LC_ToType   = LC_Show.
   IF LL_ByJournal THEN
      RUN ViewByJournal.
   ELSE
      IF LL_ByInsured THEN
         RUN OpenInsuredClaims.
      ELSE
         RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ClaimStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ClaimStatus MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CLAIMS.ClaimStatus IN FRAME MAIN-FRAME /* Status */
DO:
   RUN insur\claims\UMedIdx.w (BUFFER CLAIMS).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ClaimStatus MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.ClaimStatus IN FRAME MAIN-FRAME /* Status */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&Scoped-define SELF-NAME COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON ENTRY OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete B_Edit B_Open B_Reports Bn_Void B_REOPEN Bn_OldCLaim
      WITH FRAME MAIN-FRAME.
   {incl\tm-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.CriticalClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.CriticalClaim MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.CriticalClaim IN FRAME MAIN-FRAME /* Consider on Renewal */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.DeclSigned
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.DeclSigned MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.DeclSigned IN FRAME MAIN-FRAME /* Declaration Signed */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ExpertReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ExpertReport MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.ExpertReport IN FRAME MAIN-FRAME /* Claim Report */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMG-EVENT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMG-EVENT MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF IMG-EVENT IN FRAME MAIN-FRAME
DO:
   RUN ShowEvent.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Journal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Journal MAIN-WIN
ON HELP OF LC_Journal IN FRAME MAIN-FRAME
DO:
   {incl/fldhelp.i "help\journal.w(False,INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Journal MAIN-WIN
ON LEAVE OF LC_Journal IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Journal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ProdCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ProdCode MAIN-WIN
ON ENTRY OF LC_ProdCode IN FRAME MAIN-FRAME /* Product */
DO:
   DISABLE B_Add B_Delete B_Edit B_Open B_Reports
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ProdCode MAIN-WIN
ON HELP OF LC_ProdCode IN FRAME MAIN-FRAME /* Product */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\PRODUCT.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ProdCode MAIN-WIN
ON LEAVE OF LC_ProdCode IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN {&SELF-NAME}.
  IF LC_ProdCode = "" THEN
     ASSIGN LI_Work = 1
            LI_Policy:SENSITIVE = no
            LI_Policy = 0
            LI_Policy:SCREEN-VALUE = "".
  ELSE DO:
     ASSIGN LI_WORK = LOOKUP(LC_ProdCode, LC_PROD_CODES).
     IF LI_Work = 0 THEN DO:
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
  END.
  ASSIGN CB_Product = ENTRY(LI_WORK,CB_Product:LIST-ITEMS)
         LI_Policy:SENSITIVE = yes.
  DISPLAY CB_Product WITH FRAME MAIN-FRAME.
  IF LL_ByInsured THEN DO:
     RUN OpenInsuredClaims.
  END.
  ELSE DO:
     APPLY "VALUE-CHANGED" TO CB_Product.
  END.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.LegalAction
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.LegalAction MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.LegalAction IN FRAME MAIN-FRAME /* Legal Action */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_ClaimNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ClaimNo MAIN-WIN
ON LEAVE OF LI_ClaimNo IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Journal LI_Year
          LI_ClaimNo.
   IF LI_ClaimNo = 0 THEN RETURN.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.Sub_Journal = LC_Journal
                      AND MAIN-BUFFER.ClaimYear   = LI_Year
                      AND MAIN-BUFFER.ClaimNo     = LI_ClaimNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "Official Claim No." LC_Journal + "/" + STRING(LI_Year,"9999") + "/" + TRIM(STRING(LI_ClaimNo)) "Not Found!"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN.
   END.
   ASSIGN LR_FindRec  = RECID(MAIN-BUFFER)
          LC_ProdCode = MAIN-BUFFER.Product
          LI_Policy   = MAIN-BUFFER.Policy
          LC_Show     = MAIN-BUFFER.ClaimStatus
          CB_ShowStatus = ENTRY(INTEGER(LC_Show) + 1, CB_ShowStatus:LIST-ITEMS)
          LI_WORK     = LOOKUP(LC_ProdCode, LC_PROD_CODES)
          CB_Product  = ENTRY(LI_Work,CB_Product:LIST-ITEMS)
          LI_Work     = MAXIMUM(LOOKUP(LC_Journal, LC_JrnNos),1)
          CB_Journals = ENTRY(LI_Work, LC_Journals)
          LC_FromProd = LC_ProdCode
          LC_ToProd   = LC_FromProd.
   DISPLAY LC_ProdCode CB_Product LI_Policy CB_ShowStatus CB_Journals
      WITH FRAME MAIN-FRAME.
   OPEN QUERY MAIN-BRW 
        FOR EACH CLAIMS WHERE CLAIMS.Sub_Journal = LC_Journal
                          AND CLAIMS.ClaimYear = LI_Year
                          AND CLAIMS.ClaimNo = LI_ClaimNo NO-LOCK,
            EACH PERSONS OF CLAIMS NO-LOCK,
            EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
            EACH CURRENCY OF CLAIMS NO-LOCK.
   APPLY "ENTRY" TO MAIN-BRW.
   /*
   APPLY "VALUE-CHANGED" TO CB_ShowStatus.
   REPOSITION MAIN-BRW TO RECID LR_FindRec NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   IF NOT ERROR-STATUS:ERROR THEN 
      APPLY "ENTRY" TO MAIN-BRW.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_InsPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_InsPIN MAIN-WIN
ON HELP OF LI_InsPIN IN FRAME MAIN-FRAME /* Insured */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_IName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINHelp.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_InsuredPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_InsuredPIN MAIN-WIN
ON HELP OF LI_InsuredPIN IN FRAME MAIN-FRAME /* Insured */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_IName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINHelp.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_InsuredPIN MAIN-WIN
ON LEAVE OF LI_InsuredPIN IN FRAME MAIN-FRAME /* Insured */
DO:
   ASSIGN LI_InsuredPIN.
   IF LI_InsuredPIN = 0 THEN DO:
      HIDE LC_HasClaim IN FRAME MAIN-FRAME.
      RETURN.
   END.
   FIND PERSONS WHERE PERSONS.PIN = LI_InsuredPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      HIDE LC_HasClaim IN FRAME MAIN-FRAME.
      MESSAGE "Invalid Insured PIN!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_IName = {incl\FullName.i}.
   DISPLAY LC_IName
      WITH FRAME MAIN-FRAME.

   IF yes or LC_ProdCode = "" THEN DO:
      FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PIN = LI_InsuredPIN NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         LR_FindRec = RECID(MAIN-BUFFER).
         RUN OpenInsuredClaims.
         RETURN.
      END.
   END.
   ELSE DO:
      LL_ByInsured = yes.
      IF LI_Policy = 0 THEN DO:
         FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PIN = LI_InsuredPIN
                                  AND MAIN-BUFFER.Product = LC_ProdCode NO-LOCK NO-ERROR.
      END.
      ELSE DO:
         FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PIN = LI_InsuredPIN
                                  AND MAIN-BUFFER.Product = LC_ProdCode 
                                  AND MAIN-BUFFER.Policy_No = LI_Policy
                                   NO-LOCK NO-ERROR.
      END.
   END.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      LC_HasClaim = " Insured: " + TRIM(STRING(LI_InsuredPIN,">>>>>>>9")) + " Has No Claim Record".
      DISPLAY LC_HasClaim WITH FRAME MAIN-FRAME.
      RETURN.
   END.
   HIDE LC_HasClaim IN FRAME MAIN-FRAME.
   ASSIGN LC_HasClaim = ""
          LR_FindRec  = RECID(MAIN-BUFFER)
          LC_ProdCode = MAIN-BUFFER.Product
          LC_FromProd = MAIN-BUFFER.Product
          LC_ToProd   = MAIN-BUFFER.Product
          LI_Policy   = MAIN-BUFFER.Policy_No
          LI_Policy:SENSITIVE = yes
          LI_PolSerNo = MAIN-BUFFER.Pol_SerNo
          LI_WORK     = LOOKUP(LC_ProdCode, LC_PROD_CODES)
          LC_Show     = "0"
          CB_ShowStatus = ENTRY(INTEGER(LC_Show) + 1, CB_ShowStatus:LIST-ITEMS)
          CB_Product  = ENTRY(LI_Work,CB_Product:LIST-ITEMS).
   DISPLAY LC_ProdCode CB_Product LI_Policy CB_ShowStatus
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO CB_ShowStatus.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Policy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Policy MAIN-WIN
ON LEAVE OF LI_Policy IN FRAME MAIN-FRAME /* Policy */
DO:
   ASSIGN LI_Policy
          LI_PolSerNo = 0.
   IF LI_Policy = 0 THEN DO:
      HIDE LC_HasClaim IN FRAME MAIN-FRAME.
      RETURN.
   END.
   FIND POLCOM WHERE POLCOM.Rec_Type  = "1" 
                 AND POLCOM.Product   = LC_ProdCode
                 AND POLCOM.Policy_No = LI_Policy NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
      LL_Work = no.
      IF GC_CoDir = "SNA" THEN DO:
         FIND POLCOM WHERE POLCOM.Rec_Type  = "0" 
                       AND POLCOM.Product   = LC_ProdCode
                       AND POLCOM.Policy_No = LI_Policy NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM AND POLCOM.OldSystem THEN 
            LL_Work = yes.
      END.
      IF NOT LL_Work THEN DO:
         MESSAGE "Policy no:" LC_ProdCode "/" LI_Policy "Not Found!"
            VIEW-AS ALERT-BOX ERROR.
         HIDE LC_HasClaim IN FRAME MAIN-FRAME.
         RETURN.
      END.
   END.
   ASSIGN LI_PolSerNo = POLCOM.Pol_SerNo
          LI_PIN   = POLCOM.PIN
          LC_MName = POLCOM.PolicyName.
   IF POLCOM.InsPIN = 0 THEN DO:
      ASSIGN LI_InsPIN = 0
             LC_IName  = "".
   END.
   ELSE DO:
      ASSIGN LI_InsPIN = POLCOM.InsPIN.
      RUN lib\GetPName.p (LI_InsPIN, no, OUTPUT LC_IName).
   END.
   DISPLAY LI_PIN LC_MName LI_InsPIN LC_IName
      WITH FRAME MAIN-FRAME.
   FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Product   = LC_ProdCode
                            AND MAIN-BUFFER.Policy_No = LI_Policy NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      ASSIGN LC_HasClaim = " Policy no: " + TRIM(LC_ProdCode) + "/" + TRIM(STRING(LI_Policy,">>>>>>>9")) +
                           " Has No Claim Record.".
      DISPLAY LC_HasClaim WITH FRAME MAIN-FRAME.
      RETURN.
   END.
   HIDE LC_HasClaim IN FRAME MAIN-FRAME.
   ASSIGN LC_HasClaim = ""
          LR_FindRec  = RECID(MAIN-BUFFER)
          LC_ProdCode = MAIN-BUFFER.Product
          LC_FromProd = MAIN-BUFFER.Product
          LC_ToProd   = MAIN-BUFFER.Product
          LI_Policy   = MAIN-BUFFER.Policy
          LI_Policy:SENSITIVE = yes
          LI_PolSerNo = MAIN-BUFFER.Pol_SerNo
          LI_WORK     = LOOKUP(LC_ProdCode, LC_PROD_CODES)
          LC_Show     = "0"
          CB_ShowStatus = ENTRY(INTEGER(LC_Show) + 1, CB_ShowStatus:LIST-ITEMS)
          CB_Product  = ENTRY(LI_Work,CB_Product:LIST-ITEMS)
          LL_ByJournal = no
          LL_ByInsured = no.
   DISPLAY LC_ProdCode CB_Product LI_Policy CB_ShowStatus
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO CB_ShowStatus.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year MAIN-WIN
ON VALUE-CHANGED OF LI_Year IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Year.
   IF LL_ByJournal THEN RUN ViewByJournal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Evaluated
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Evaluated MAIN-WIN
ON VALUE-CHANGED OF LL_Evaluated IN FRAME MAIN-FRAME /* Evaluated */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ANY-PRINTABLE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
ON END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN CB_Product:INNER-LINES = 20.
  IF AVAILABLE ({&MAIN-TABLE}) THEN
       ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
  ELSE ASSIGN MAIN-REC = ?.
  RUN OVC-MAIN-BRW.
  {incl\tm-fixavc.i}.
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
ON ROW-DISPLAY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLAIMS THEN DO:
      IF CLAIMS.VoidClaim THEN DO:
         ASSIGN CLAIMS.DateOccured:BGCOLOR IN BROWSE MAIN-BRW = 12
                CLAIMS.DateOccured:FGCOLOR IN BROWSE MAIN-BRW = 15.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_BrowseResetQuery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_BrowseResetQuery MAIN-WIN
ON CHOOSE OF MENU-ITEM m_BrowseResetQuery /* Reset Query */
DO:
   RUN ResetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Edit_Selected_Claim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Edit_Selected_Claim MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Edit_Selected_Claim /* Edit Selected Claim */
DO:
   DO WITH FRAME MAIN-FRAME:
      IF AVAILABLE CLAIMS AND
         B_Edit:SENSITIVE THEN DO:
         APPLY "CHOOSE" TO B_Edit.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_FindJournaLastClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_FindJournaLastClaim MAIN-WIN
ON CHOOSE OF MENU-ITEM m_FindJournaLastClaim /* Find Journal Last Claim */
DO:
   RUN FindLastClaim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_FindMotorPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_FindMotorPolicy MAIN-WIN
ON CHOOSE OF MENU-ITEM m_FindMotorPolicy /* Find Motor Policy... */
DO:
   RUN FindMotorPolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Find_a_Claim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Find_a_Claim MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Find_a_Claim /* Find a Claim... */
DO:
   DO WITH FRAME MAIN-FRAME:
      IF B_Query:SENSITIVE THEN DO:
         APPLY "CHOOSE" TO B_Query.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Find_Journals_Last_Claim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Find_Journals_Last_Claim MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Find_Journals_Last_Claim /* Find Journal's Last Claim */
DO:
  RUN FindLastClaim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Get_Insureds_Claims
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Get_Insureds_Claims MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Get_Insureds_Claims /* Get Selected Insured's Claims */
DO:
   IF AVAILABLE CLAIMS THEN DO WITH FRAME MAIN-FRAME:
      RUN SaveQueryData.
      ASSIGN LI_InsuredPIN = CLAIMS.PIN
             LL_ByJournal  = no.
      DISPLAY LI_InsuredPIN.
      APPLY "LEAVE" TO LI_InsuredPIN.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Get_Policy_Claims
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Get_Policy_Claims MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Get_Policy_Claims /* Get Selected Policy Claims */
DO:
   IF AVAILABLE CLAIMS THEN DO WITH FRAME MAIN-FRAME:
      RUN SaveQueryData.
      ASSIGN LI_Policy = CLAIMS.Policy_No
             LC_ProdCode = CLAIMS.Product
             LI_Work = MAXIMUM(LOOKUP(LC_ProdCode, LC_Prod_Codes),1)
             CB_Product = ENTRY(LI_Work, LC_Products)
             LL_ByJournal  = no.
      DISPLAY LI_Policy LC_ProdCode CB_Product.
      APPLY "LEAVE" TO LI_Policy.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Print MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Print /* Print... */
DO:
   RUN PrintText.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ResetQuery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ResetQuery MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ResetQuery /* Reset Query */
DO:
   RUN ResetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SelectJournal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SelectJournal MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SelectJournal /* Select and View Journal */
DO:
   DO WITH FRAME MAIN-FRAME:
      APPLY "ENTRY" TO LC_Journal.
      APPLY "HELP"  TO LC_Journal.
      RUN ViewByJournal.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewbyJournal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewbyJournal MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ViewbyJournal /* View by Journal */
DO:
   DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_Journal.
      RUN ViewByJournal.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_View_Claim_Details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_View_Claim_Details MAIN-WIN
ON CHOOSE OF MENU-ITEM m_View_Claim_Details /* View Claim Details */
DO:
   DO WITH FRAME MAIN-FRAME:
      IF AVAILABLE CLAIMS AND
         B_Open:SENSITIVE THEN DO:
         APPLY "CHOOSE" TO B_Open.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_View_Journal_Claims
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_View_Journal_Claims MAIN-WIN
ON CHOOSE OF MENU-ITEM m_View_Journal_Claims /* View this Journal Claims */
DO:
   IF AVAILABLE CLAIMS THEN DO:
      RUN ViewByJournal.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.Src_of_Bus MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ToReview
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ToReview MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.ToReview IN FRAME MAIN-FRAME /* Remind me */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.VoidClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.VoidClaim MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.VoidClaim IN FRAME MAIN-FRAME /* Void Claim# */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.XGracia
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.XGracia MAIN-WIN
ON VALUE-CHANGED OF CLAIMS.XGracia IN FRAME MAIN-FRAME /* Ex-Gracia */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND PERSONS WHERE PERSONS.PIN = GI_CoPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LI_FirstYear = (IF PERSONS.In_Date <> ? THEN YEAR(PERSONS.In_Date) ELSE 1980)
       MAIN-WIN:TITLE = "Insurance Claims"
       LC_PRODUCTS   = " All"
       LC_PROD_CODES = ""
       LC_ProdJrn    = ""
       LC_Journals   = " All Journals"
       LC_JrnNos     = "".
FOR EACH PRODUCT NO-LOCK,
    EACH BRANCH OF PRODUCT NO-LOCK
      BY PRODUCT.Prod_Desc:
    ASSIGN LC_Products   = LC_Products   + "," + REPLACE(TRIM(PRODUCT.Prod_Desc), ",", " ") + 
                                (IF PRODUCT.Prod_Scod <> "N" 
                                    THEN "(" + PRODUCT.Prod_Scod + ")"
                                    ELSE "")
           LC_PROD_CODES = LC_PROD_CODES + "," + PRODUCT.Product
           LC_ProdJrn    = LC_ProdJrn    + "," + BRANCH.Sub_Journal.
END.
FOR EACH JOURNAL NO-LOCK:
    ASSIGN LC_Journals = LC_Journals + "," + REPLACE(TRIM(JOURNAL.Descr), ",", " ")
           LC_JrnNos   = LC_JrnNos   + "," + JOURNAL.Sub_Journal.
END.
LC_Work = "".
DO i = YEAR(TODAY) TO LI_FirstYear BY -1:
   LC_Work = LC_Work + "," + STRING(i,"9999").
END.

ASSIGN LI_Year:LIST-ITEMS = LC_Work
       LI_Year = YEAR(TODAY).
ASSIGN CB_Journals = " All Journals"
       CB_Journals:LIST-ITEMS = LC_Journals
       P_Action   = "View"
       CB_Product = " All"
       CB_Product:LIST-ITEMS = LC_Products
       LC_FromProd           = ""
       LC_ToProd             = "ZZZ"
       LC_FromType  = "0"
       LC_ToType    = "1"
       LI_PolSerNo  = 0
       LC_ShowData = "3".

{incl\TM-MainX.i}

{incl\TM-IPLbx.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckUnit MAIN-WIN 
PROCEDURE CheckUnit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_UnitOK = no.
   FIND B-PRODUCT WHERE B-PRODUCT.Product = (IF AVAILABLE CLAIMS THEN CLAIMS.Product ElSE LC_ProdCode)
                     NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PRODUCT THEN RETURN "".
   LL_UnitOK = (B-PRODUCT.Claim_Unit = GC_UserDept) OR
               CAN-DO(GC_UserUnits, B-PRODUCT.Claim_Unit).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ClaimRecord MAIN-WIN 
PROCEDURE ClaimRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Program = GetProgram("insur\claims\Claims-D.w", GL_Develop)
          MAIN-WIN:SENSITIVE = no.
   RUN VALUE(LC_Program) (LC_Action, CLAIMS.ClaimSerNo, OUTPUT LL_work).
   ASSIGN MAIN-WIN:SENSITIVE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO MAIN-BRW.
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
  DISPLAY LC_ProdCode CB_Product LI_Policy CB_ShowStatus CB_Journals LC_Journal 
          LI_Year LI_ClaimNo LI_InsuredPIN CB_Show LC_Claimants LL_Evaluated 
          FI_IntClmNo LI_PIN LC_MName LI_InsPIN LC_IName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.VoidClaim CLAIMS.Src_of_Bus CLAIMS.ClaimStatus 
          CLAIMS.DeclSigned CLAIMS.CriticalClaim CLAIMS.ExpertReport 
          CLAIMS.LegalAction CLAIMS.ToReview CLAIMS.XGracia CLAIMS.StatusDate 
          CLAIMS.DateDeclared CLAIMS.DateOccured 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Inception POLCOM.Expiry POLCOM.EndInception 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add Btn-MotorSearch B_Edit B_Query B_Reports B_HELP B_Done 
         LC_ProdCode CB_Product CB_ShowStatus CB_Journals LC_Journal LI_Year 
         LI_ClaimNo LI_InsuredPIN MAIN-BRW CLAIMS.VoidClaim CLAIMS.Src_of_Bus 
         CLAIMS.ClaimStatus B_REOPEN CLAIMS.DeclSigned CLAIMS.CriticalClaim 
         CLAIMS.ExpertReport CB_Show CLAIMS.LegalAction LC_Claimants 
         CLAIMS.ToReview Bn_MotorClaim LL_Evaluated Bn_OldCLaim CLAIMS.XGracia 
         COVER-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindClaim MAIN-WIN 
PROCEDURE FindClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\ClmHelp.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" AND LC_Work <> ? THEN DO:
      LI_Work = INTEGER(ENTRY(1,LC_Work)).
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.ClaimSerNo = LI_Work NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         ASSIGN LR_FindRec  = RECID(MAIN-BUFFER)
                LC_ProdCode = MAIN-BUFFER.Product
                LI_Policy   = MAIN-BUFFER.Policy
                LC_Show     = MAIN-BUFFER.ClaimStatus
                CB_ShowStatus = ENTRY(INTEGER(LC_Show) + 1, CB_ShowStatus:LIST-ITEMS)
                LI_WORK     = LOOKUP(LC_ProdCode, LC_PROD_CODES)
                CB_Product  = ENTRY(LI_Work,CB_Product:LIST-ITEMS)
                LC_FromProd = LC_ProdCode
                LC_ToProd   = LC_FromProd.
         DISPLAY LC_ProdCode CB_Product LI_Policy CB_ShowStatus
            WITH FRAME MAIN-FRAME.
         ASSIGN LC_SProdCode = LC_ProdCode
                LC_SShow     = LC_Show
                LL_SavedQuery = yes
                LR_SRecID = RECID(MAIN-BUFFER).
         /*
         RUN ResetQuery.
         */
         RUN SaveQueryData.
         OPEN QUERY MAIN-BRW 
              FOR EACH CLAIMS WHERE CLAIMS.Sub_Journal = MAIN-BUFFER.Sub_Journal
                                AND CLAIMS.ClaimYear = MAIN-BUFFER.ClaimYear
                                AND CLAIMS.ClaimNo = MAIN-BUFFER.ClaimNo NO-LOCK,
                  EACH PERSONS OF CLAIMS NO-LOCK,
                  EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                  EACH CURRENCY OF CLAIMS NO-LOCK.
         APPLY "ENTRY" TO MAIN-BRW.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindLastClaim MAIN-WIN 
PROCEDURE FindLastClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN lib\GetJornl.p (LC_Journal, no, OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "ENTRY" TO LC_Journal.
      APPLY "HELP" TO LC_Journal.
      RETURN "".
   END.
/*
   RUN SaveQueryData. */
   FIND LAST CLAIMS WHERE CLAIMS.Sub_Journal = LC_Journal USE-INDEX CLMOFFICIAL NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CLAIMS THEN DO:
      MESSAGE "Journal" LC_Work "has No Claim Record!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   RUN SaveQueryData.
   LI_Work = CLAIMS.ClaimNo - 8.
   OPEN QUERY MAIN-BRW 
        FOR EACH CLAIMS WHERE CLAIMS.Sub_Journal = LC_Journal
                          AND CLAIMS.ClaimYear = YEAR(TODAY)
                          AND CLAIMS.ClaimNo >  LI_Work NO-LOCK,
                  EACH PERSONS OF CLAIMS NO-LOCK,
                  EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                  EACH CURRENCY OF CLAIMS NO-LOCK.
         APPLY "ENTRY" TO MAIN-BRW.

   /*
   ASSIGN LC_SProdCode = (IF CLAIMS.Product = LC_ProdCode THEN LC_ProdCode ELSE "")
          LC_SShow     = CLAIMS.ClaimStatus
          LL_SavedQuery = yes
          LR_SRecID = RECID(CLAIMS).
   RUN ResetQuery.
   */
/*
   ASSIGN LI_Year = CLAIMS.ClaimYear 
          LI_ClaimNo = CLAIMS.ClaimNo.
   DISPLAY LI_Year LI_ClaimNo WITH FRAME MAIN-FRAME.
   VIEW Bn_ResetQuery.
   ENABLE Bn_ResetQuery.
   APPLY "LEAVE" TO LI_ClaimNo.
   ASSIGN LI_Policy = 0.
   DISPLAY LI_Policy WITH FRAME MAIN-FRAME.
*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindMotorPolicy MAIN-WIN 
PROCEDURE FindMotorPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\Motor.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" AND LC_Work <> ? THEN DO:
      RUN SaveQueryData.
      ASSIGN LC_ProdCode = ENTRY(2,LC_Work)
             LI_Policy   = INTEGER(ENTRY(2, LC_ProdCode, "/"))
             LC_ProdCode = ENTRY(1, LC_ProdCode, "/").
      DISPLAY LC_ProdCode LI_Policy WITH FRAME MAIN-FRAME.
      APPLY "LEAVE" TO LI_Policy.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetInterClmNo MAIN-WIN 
PROCEDURE GetInterClmNo :
/*----------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   VIEW FI_IntClmNo IN FRAME MAIN-FRAME.
   CASE GC_CoDir:
       WHEN "MEDGULF" THEN DO:
           IF LC_JOURNAL = "02" THEN DO:
               ASSIGN FI_IntClmNo:LABEL = "MCA"
                      FI_IntClmNo:TOOLTIP = "Medgulf Assitance Claim Number".
               LI_IntI = INDEX(CLAIMS.MEDINDEX,"TC$").
               LI_IntI = LI_IntI + 3.
               FI_IntClmNo:SCREEN-VALUE = TRIM(SUBSTR(MEDINDEX,LI_IntI)).
           END.
           ELSE DO:
               IF LC_JOURNAL = "20" AND INDEX(CLAIMS.WordIdx,"TC$") > 0 THEN DO:
                   ASSIGN FI_IntClmNo:LABEL = "MOT"
                          FI_IntClmNo:TOOLTIP = "MOTION Claim Number".
                   LI_IntI = INDEX(CLAIMS.WordIdx,"TC$").
                   LI_IntI = LI_IntI + 3.
                   FI_IntClmNo:SCREEN-VALUE = TRIM(SUBSTR(CLAIMS.WordIdx,LI_IntI,8)).
               END.
               ELSE DO:
               FI_IntClmNo:SCREEN-VALUE = "".
                  HIDE FI_IntclmNo IN FRAME MAIN-FRAME.
               END.
           END.
       END.
       WHEN "MDGSA" THEN DO:
           IF LC_JOURNAL = "05" THEN DO:
               ASSIGN FI_IntClmNo:LABEL = "MCA"
                      FI_IntClmNo:TOOLTIP = "Medgulf Assitance Claim Number".
               LI_IntI = INDEX(CLAIMS.MEDINDEX,"TC$").
               LI_IntI = LI_IntI + 3.
                /* Check What happens in ASIA */
               FI_IntClmNo:SCREEN-VALUE = TRIM(SUBSTR(MEDINDEX,LI_IntI,10)).
           END.
           ELSE DO:
              HIDE FI_IntclmNo IN FRAME MAIN-FRAME.
           END. 
       END.
       OTHERWISE HIDE FI_IntclmNo IN FRAME MAIN-FRAME.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IsMedical MAIN-WIN 
PROCEDURE IsMedical :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF PRODUCT.Group_Pol THEN 
      ASSIGN LC_Work = "_GR"
             LI_Work = POLCOM.Proposal.
   ELSE
      ASSIGN LC_Work = POLCOM.Product
             LI_Work = POLCOM.Pol_SerNo.
   LL_Medical = CAN-FIND (FIRST MSMADEP WHERE MSMADEP.Product = LC_Work
                                AND MSMADEP.Policy_No = LI_Work NO-LOCK).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MakeVoid MAIN-WIN 
PROCEDURE MakeVoid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_MSGLOG AS CHAR NO-UNDO.
MAKE-VOID:
DO TRANSACTION
   ON ERROR  UNDO MAKE-VOID, RETURN "ERROR"
   ON ENDKEY UNDO MAKE-VOID, RETURN "ERROR"
   ON QUIT   UNDO MAKE-VOID, RETURN "ERROR"
   ON STOP   UNDO MAKE-VOID, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   LC_MsgLog = "CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
               STRING(CLAIMS.ClaimYear,"9999") + "/" +
               TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")).
   LL_Work = no.
   MESSAGE "ATTENTION! This is an IRREVOCABLE Operation, Once" SKIP
           "Flagged as VOID, you cannot Edit the Claim Anymore!" SKIP(1)
           "Sure you want to FLAG" LC_MsgLog "as VOID?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN UNDO MAKE-VOID, RETURN "".
   FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CLAIMS THEN DO:
      MESSAGE "Claim Record Locked by Another User" SKIP
              "      Please try sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO MAKE-VOID, RETURN "ERROR".
   END.

   /* Viviane 23/11/2005 */ /* Reacivate Polcom, GROUP & Person status*/
   RUN value(GetProgram("insur\claims\ReactivateStatus.p", GL_Develop))(claims.claimserno,"").
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Error in Status Activation process"  VIEW-AS ALERT-BOX INFORMATION.
      UNDO MAKE-VOID, RETURN "ERROR".
   END.

   ASSIGN CLAIMS.ClaimStatus = "3"
          CLAIMS.VoidClaim   = yes
          CLAIMS.StatusDate  = TODAY
          CLAIMS.User_No     = GI_UserNo
          CLAIMS.LastUpdate  = TODAY
          CLAIMS.ToReview    = no
          CLAIMS.ReviewDate  = ?
          CLAIMS.StatusNotes = "MADE VOID on " + STRING(TODAY,"99/99/9999") + " by: " + GC_UserID + chr(10) +
                               CLAIMS.StatusNotes.
          LC_MsgLog = LC_MsgLog + " - MADE VOID.".
   RUN UpdateIndex.
   /* STOPPED FOR NOW - Decide Later whether we want to DELETE ALL 
                        CLAIMRI Records!
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo:
       DELETE CLAIMRI.
   END.
   ****** */
   FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
   RUN DBSysLog IN DQ-LIB1 ("CLM","MadeVoid",50,LC_MsgLog).  
   RUN SetFrame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NewClaim MAIN-WIN 
PROCEDURE NewClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_ClaimSerNo       AS INT      NO-UNDO.
DEF VAR LL_Certificate      AS LOG      NO-UNDO.
DEF VAR LC_Type             AS CHAR     NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND PRODUCT WHERE PRODUCT.Product = LC_ProdCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN DO:
      MESSAGE "Could not find Product:" LC_ProdCode
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF (PRODUCT.Category = "M") AND
      PRODUCT.Open_Cover THEN DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = LI_PolSerNo NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      ASSIGN LC_Work = "Policy no: " + LC_ProdCode + "/" + 
                       TRIM(STRING(LI_Policy,">>>>>>>9")).
      FIND POLCOM WHERE POLCOM.Rec_Type  = LC_RecType
                    AND POLCOM.Product   = LC_ProdCode
                    AND POLCOM.Policy_No = LI_Policy NO-LOCK NO-ERROR.
   END.
   IF NOT AVAILABLE POLCOM THEN DO:
      LL_Work = no.
      IF GC_CoDir = "SNA" THEN DO:
         FIND POLCOM WHERE POLCOM.Rec_Type  = "0"
                       AND POLCOM.Product   = LC_ProdCode
                       AND POLCOM.Policy_No = LI_Policy NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM AND POLCOM.OldSystem THEN 
            LL_Work = yes.
      END.
      IF NOT LL_Work THEN DO:
         MESSAGE "Policy no:" LC_ProdCode "/" LI_Policy "Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   IF (PRODUCT.Category = "M") AND
      PRODUCT.Open_Cover THEN DO:
      IF POLCOM.Policy_Seq = 0 THEN DO:
         IF NOT POLCOM.OldSystem THEN DO:
            MESSAGE "Claim cannot Relay to the Open Cover Policy" SKIP(1)
                    "It must be rather be linked to a Certificate!"
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
      END.
      LC_Work = "Policy no: " + LC_ProdCode + "/" + 
                TRIM(STRING(LI_Policy,">>>>>>>9")) + " Certificate: " +
                TRIM(STRING(POLCOM.Policy_Seq,">>>>9")).
      IF POLCOM.Status_Code = "C" THEN DO:
         MESSAGE LC_Work "is CANCELLED!" SKIP(1)
                 "         Claims Do Not Apply."
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   ASSIGN LL_Work = no
          LC_Type = (IF LL_OldClaim THEN "OLD" ELSE "NEW").
   MESSAGE "Sure you want to Create a" LC_Type "Claim for:" SKIP(1)
           LC_Work     SKIP(1)
           "P/Holder:" POLCOM.PolicyName SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN LC_Program = GetProgram("insur\claims\NewClaim.w", GL_Develop)
          LI_ClaimSerNo = 0
          MAIN-REC = ?
          MAIN-WIN:SENSITIVE = no.
   RUN VALUE(LC_Program) (BUFFER POLCOM, LL_OldClaim, OUTPUT LI_ClaimSerNo).
   ASSIGN MAIN-WIN:SENSITIVE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   IF LI_ClaimSerNo = 0 THEN RETURN "ERROR".
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.ClaimSerNo = LI_ClaimSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "New Claim s/n" LI_ClaimSerNo "Not Found!" SKIP(1)
              "Strange Error - Call Data Quest NOW." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN MAIN-REC    = RECID(MAIN-BUFFER)
          LR_FindRec  = MAIN-REC
          LC_HasClaim = ""
          LC_HasClaim:SCREEN-VALUE = "".
   /* RUN Open_Query. */
   OPEN QUERY MAIN-BRW 
        FOR EACH CLAIMS WHERE CLAIMS.ClaimSerNo = LI_ClaimSerNo NO-LOCK,
               EACH PERSONS OF CLAIMS NO-LOCK,
               EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
               EACH CURRENCY OF CLAIMS NO-LOCK.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenInsuredClaims MAIN-WIN 
PROCEDURE OpenInsuredClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SaveQueryData.
   DISABLE {&LIST-6}.
   VIEW Bn_ResetQuery.
   ENABLE Bn_ResetQuery.
   SESSION:SET-WAIT-STATE ("GENERAL").
   ASSIGN LL_ByJournal = no
          LL_ByInsured = yes
          LC_HasClaim  = " Retrieving Insured's Claims, Please wait..."
          LC_HasClaim:BGCOLOR = 12
          LC_HasClaim:FGCOLOR = 15.
   DISPLAY LC_HasClaim WITH FRAME MAIN-FRAME.
   CLOSE QUERY MAIN-BRW. 
   OPEN QUERY MAIN-BRW 
          FOR EACH CLAIMS WHERE CLAIMS.PIN = LI_InsuredPIN
                            AND CLAIMS.ClaimStatus >= LC_FromType
                            AND CLAIMS.ClaimStatus <= LC_ToType
                            USE-INDEX CLMBYPIN NO-LOCK,
              EACH PERSONS OF CLAIMS NO-LOCK,
              EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
              EACH CURRENCY OF CLAIMS NO-LOCK.
   SESSION:SET-WAIT-STATE ("").
   ASSIGN LC_HasClaim  = ""
          LC_HasClaim:BGCOLOR = 15
          LC_HasClaim:FGCOLOR = 12.
   HIDE LC_HasClaim IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
DO WITH FRAME MAIN-FRAME:
   IF LL_SavedQuery THEN DO:
      VIEW Bn_ResetQuery.
      ENABLE Bn_ResetQuery.
   END.
   SESSION:SET-WAIT-STATE ("").
   ASSIGN LC_HasClaim  = " Retrieving Data, Please wait..."
          LC_HasClaim:BGCOLOR = 12
          LC_HasClaim:FGCOLOR = 15
          LL_ByJournal = no
          LL_ByInsured = no.
   DISPLAY LC_HasClaim WITH FRAME MAIN-FRAME.
   ENABLE {&LIST-6}.
   IF LL_OnePolicy THEN DO:   /* One Policy */
      OPEN QUERY MAIN-BRW 
           FOR EACH CLAIMS WHERE CLAIMS.Product = LC_ProdCode 
                             AND CLAIMS.Policy_No = LI_Policy
                             AND CLAIMS.ClaimStatus >= LC_FromType
                             AND CLAIMS.ClaimStatus <= LC_ToType
                             USE-INDEX CLMBYPOL NO-LOCK,
               EACH PERSONS OF CLAIMS NO-LOCK,
               EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
               EACH CURRENCY OF CLAIMS NO-LOCK.
      IF MAIN-REC = ? THEN DO:
         GET FIRST MAIN-BRW NO-LOCK.
         IF AVAILABLE {&MAIN-TABLE} THEN
            MAIN-REC = RECID({&MAIN-TABLE}).
      END.
      SESSION:SET-WAIT-STATE ("").
      ASSIGN LC_HasClaim  = ""
             LC_HasClaim:BGCOLOR = 15
             LC_HasClaim:FGCOLOR = 12.
      HIDE LC_HasClaim IN FRAME MAIN-FRAME.
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
      LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
      MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
      RETURN "".
   END.
   IF LC_Show = "0" THEN DO:   /* All CLaims */
      IF LI_Policy > 0 THEN DO:
         OPEN QUERY MAIN-BRW 
              FOR EACH CLAIMS WHERE CLAIMS.Product = LC_ProdCode 
                                AND CLAIMS.Policy_No = LI_Policy
                              USE-INDEX CLMBYPOL NO-LOCK,
                  EACH PERSONS OF CLAIMS NO-LOCK,
                  EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                  EACH CURRENCY OF CLAIMS NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY MAIN-BRW 
              FOR EACH CLAIMS WHERE CLAIMS.Product = LC_ProdCode 
                              USE-INDEX CLMBYPOL NO-LOCK,
                  EACH PERSONS OF CLAIMS NO-LOCK,
                  EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                  EACH CURRENCY OF CLAIMS NO-LOCK.
      END.
   END.
   ELSE DO: /* Specific Status */
      IF LI_Policy > 0 THEN DO:
         OPEN QUERY MAIN-BRW 
              FOR EACH CLAIMS WHERE CLAIMS.Product = LC_ProdCode 
                                AND CLAIMS.Policy_No = LI_Policy
                                AND CLAIMS.ClaimStatus >= LC_FromType
                                AND CLAIMS.ClaimStatus <= LC_ToType
                                USE-INDEX CLMBYPOL NO-LOCK,
                  EACH PERSONS OF CLAIMS NO-LOCK,
                  EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                  EACH CURRENCY OF CLAIMS NO-LOCK.
      END.
      ELSE DO:
         IF LC_ProdCode = "" THEN DO:      /* All Products */
            OPEN QUERY MAIN-BRW 
              FOR EACH CLAIMS WHERE CLAIMS.ClaimStatus = LC_Show NO-LOCK,
                  EACH PERSONS OF CLAIMS NO-LOCK,
                  EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                  EACH CURRENCY OF CLAIMS NO-LOCK.
         END.
         ELSE DO:     /* Specific Product */
            OPEN QUERY MAIN-BRW 
              FOR EACH CLAIMS WHERE CLAIMS.ClaimStatus = LC_Show
                                AND CLAIMS.Product = LC_ProdCode NO-LOCK,
                  EACH PERSONS OF CLAIMS NO-LOCK,
                  EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                  EACH CURRENCY OF CLAIMS NO-LOCK.
         END.
      END.
   END.
   SESSION:SET-WAIT-STATE ("").
   ASSIGN LC_HasClaim  = ""
          LC_HasClaim:BGCOLOR = 15
          LC_HasClaim:FGCOLOR = 12.
   HIDE LC_HasClaim IN FRAME MAIN-FRAME.
   
   LL_WORK = no.
   IF LR_FindRec <> ? THEN DO:
      REPOSITION MAIN-BRW TO RECID LR_FindRec NO-ERROR.
      ASSIGN LL_Work = ERROR-STATUS:ERROR
             LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
      MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
      IF NOT LL_Work THEN RETURN "".
   END.
   GET FIRST MAIN-BRW NO-LOCK.
   IF AVAILABLE {&MAIN-TABLE} THEN
      MAIN-REC = RECID({&MAIN-TABLE}).
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-WIN 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    RUN GetInterClmNo.
    RUN Update_Buttons.
    IF AVAILABLE {&MAIN-TABLE} THEN DO:
       ASSIGN LI_PIN       = POLCOM.PIN
              LI_InsPIN    = CLAIMS.PIN
              LC_Journal   = CLAIMS.Sub_Journal 
              LI_Year      = CLAIMS.ClaimYear
              LI_ClaimNo   = CLAIMS.ClaimNo
              Bn_MedClaim:SENSITIVE = (LOOKUP(CLAIMS.Product, "GRH,MDI") > 0)
              LL_Evaluated = (CLAIMS.ClaimEval[1] > 0) OR
                             (CAN-FIND(FIRST CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                                                        AND CLAIMDET.RecType = "1" NO-LOCK))
              LR_FindRec   = ?.
       RUN ProcessObject (LC_ShowData).
       IF POLCOM.Policy_No = LI_Policy THEN
          ASSIGN LI_Policy:SCREEN-VALUE = TRIM(STRING(LI_Policy,">>>>>>>9"))
                 LI_Policy = POLCOM.Policy_No.
       ELSE
          LI_Policy:SCREEN-VALUE = "".
       IF CLAIMS.EventNo > 0 THEN
          ASSIGN IMG-EVENT:VISIBLE = yes
                 IMG-EVENT:SENSITIVE = yes.
       ELSE
          ASSIGN IMG-EVENT:VISIBLE = no.
       RUN lib\GetPName.p (LI_PIN,    no, OUTPUT LC_MName).
       RUN lib\GetPName.p (LI_InsPIN, no, OUTPUT LC_IName).
       OPEN QUERY COVER-BRW
              FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                                 AND CLAIMRI.RecType = "1" NO-LOCK,
                  EACH COVERAGE WHERE COVERAGE.Cover = CLAIMRI.CoverClass NO-LOCK.
       DISPLAY CB_Show Bn_MedClaim LI_PIN     LC_MName   LI_InsPIN   LC_IName    LC_Claimants
               LC_Journal LI_Year    LI_ClaimNo
               {&LIST-1}
          WITH FRAME MAIN-FRAME.

       /**************** Check U/writer Level ****************************/
       RUN lib\CanDoIt.p  ("UWREQ-1ST-GROUP", POLCOM.Product, OUTPUT LL_1UWMember).
       RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_2UWMember).
       RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).
       IF LL_3UWMember      THEN LI_UWLevel = 3.
       ELSE IF LL_2UWMember THEN LI_UWLevel = 2.
       ELSE IF LL_1UWMember THEN LI_UWLevel = 1.
       ELSE                      LI_UWLevel = 0.
       IF LOOKUP(GC_CoDir, "SNA,Nisr,AMI") > 0 THEN DO:
          ASSIGN B_MedDefaults:VISIBLE   = yes
                 B_MedDefaults:SENSITIVE = yes.
       END.
    END.         
    ELSE DO:
       OPEN QUERY COVER-BRW
              FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = 0 NO-LOCK,
                  EACH COVERAGE WHERE COVERAGE.Cover = ? NO-LOCK.
       ASSIGN LC_Claimants = ""
              LC_MName     = ""
              LC_IName     = ""
              LI_UWLevel   = 0
              Bn_MedClaim:SENSITIVE = no.
       HIDE   LI_PIN LI_InsPIN LC_Claimants LC_MName LC_IName CB_Show Bn_MedClaim
              {&LIST-1} B_MedDefaults
        IN FRAME MAIN-FRAME.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PatchMedicalClaim MAIN-WIN 
PROCEDURE PatchMedicalClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN insur\claims\sna\RelClaim.w (BUFFER CLAIMS, no).
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintText MAIN-WIN 
PROCEDURE PrintText :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   {incl\PrintEditor.i LC_Claimants}
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessObject MAIN-WIN 
PROCEDURE ProcessObject :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Object     AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   CASE PC_Object:
       WHEN "1" THEN ASSIGN LC_Claimants = CLAIMS.SMA_Desc.
       WHEN "2" THEN ASSIGN LC_Claimants = CLAIMS.ClaimDesc.
       WHEN "3" THEN ASSIGN LC_Claimants = CLAIMS.Claimants.
       WHEN "4" THEN ASSIGN LC_Claimants = CLAIMS.RecoverFrom.
       WHEN "5" THEN ASSIGN LC_Claimants = CLAIMS.StatusNotes.
       WHEN "6" THEN ASSIGN LC_Claimants = (IF CLAIMS.XGracia 
                                            THEN ("- EX-GRACIA Last Accepted by User# " + TRIM(STRING(CLAIMS.XGUser)) + chr(10) + chr(10))
                                            ELSE "") +
                                        CLAIMS.ClaimErrors.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Reopen MAIN-WIN 
PROCEDURE Reopen :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LC_MSGLOG AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LC_MsgLog = "CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
               STRING(CLAIMS.ClaimYear,"9999") + "/" +
               TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")).
   IF YEAR(CLAIMS.StatusDate) < YEAR(TODAY) THEN DO:
      MESSAGE LC_MsgLog "Occured on:" STRING(CLAIMS.DateOccured, "99/99/9999") SKIP 
              "was Declared on:" STRING(CLAIMS.DateDeclared,  "99/99/9999") "and" SKIP
              "was    Closed on:" STRING(CLAIMS.StatusDate,  "99/99/9999") ", therefore" SKIP
              "it was Not Outstanding at End of Previous Year:" STRING(YEAR(TODAY) - 1,"9999") SKIP(1)
              " Sure you want to Re-Open this CLOSED Claim ?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "".
   END.
   LL_Work = no.
   MESSAGE "Sure you want to Re-Open this CLOSED Claim ?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CLAIMS THEN DO:
      MESSAGE "Claim Record Locked by Another User" SKIP
              "      Please try sometimes later."
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ASSIGN CLAIMS.ClaimStatus = "1"
          CLAIMS.StatusDate  = TODAY
          CLAIMS.User_No     = GI_UserNo
          CLAIMS.LastUpdate  = TODAY
          CLAIMS.ToReview    = no
          CLAIMS.ReviewDate  = ?
          CLAIMS.StatusNotes = "RE-OPENED on " + STRING(TODAY,"99/99/9999") + " by: " + GC_UserID + chr(10) +
                               CLAIMS.StatusNotes.
          LC_MsgLog = LC_MsgLog + " - RE-OPENED.".
   RUN SysLog IN DQ-LIB1 (LC_MsgLog).
   RUN DBSysLog IN DQ-LIB1 ("CLM","ReOpen Claim",5,LC_MsgLog).  
   RUN UpdateIndex.
   FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
   RUN SetFrame.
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
   IF LL_SavedQuery THEN DO:
      ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
      HIDE Bn_ResetQuery.
      ASSIGN LC_Show = LC_SShow
             CB_ShowStatus = ENTRY(INTEGER(LC_Show) + 1, CB_ShowStatus:LIST-ITEMS)
             LC_ProdCode = LC_SProdCode
             LL_SavedQuery = no
             LL_ByJournal = no
             LI_Policy = 0
             LI_InsuredPIN = 0
             LR_FindRec = LR_SRecID
             LL_ByJournal = no
             LL_ByInsured = no.
      DISPLAY LI_Policy LI_InsuredPIN CB_ShowStatus LC_ProdCode.
      IF LC_ProdCode <> "" THEN
         APPLY "LEAVE" TO LC_ProdCode.
      ELSE
         APPLY "VALUE-CHANGED" TO CB_ShowStatus.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveQueryData MAIN-WIN 
PROCEDURE SaveQueryData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_SavedQuery THEN RETURN "".
   ASSIGN LC_SProdCode = LC_ProdCode
          LC_SShow     = LC_Show
          LL_SavedQuery = yes.
   IF AVAILABLE CLAIMS THEN 
      LR_SRecID = RECID(CLAIMS).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDefaults MAIN-WIN 
PROCEDURE SetDefaults :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE GC_CoDir:
        WHEN "AMI" THEN DO:
             CASE LC_Journal:
                  WHEN "05" THEN RUN insur\claims\ami\DefaultVar.w.
             END CASE.
         END.
        WHEN "SNA" THEN DO:
             CASE LC_Journal:
                  WHEN "02" THEN RUN insur\claims\sna\DefaultVar.w.
             END CASE.
         END.
        WHEN "NISR" THEN DO:
             CASE LC_Journal:
                  WHEN "MD" THEN RUN insur\claims\nisr\DefaultVar.w.
             END CASE.
         END.
   END CASE.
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
   FIND POLCOM WHERE RECID(POLCOM) = ENTITY-RECID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
      ASSIGN LC_ProdCode  = ""
             LI_Policy    = 0
             LI_PolSerNo  = 0
             LC_HasClaim  = ""
             LC_RecType   = "1"
             LL_OnePolicy = no.
   END.
   ELSE DO:
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      RUN IsMedical.
      ASSIGN LC_RecType   = POLCOM.Rec_Type
             LL_OnePolicy = yes
             LC_ProdCode  = POLCOM.Product
             LI_PolSerNo  = POLCOM.Pol_SerNo
             LI_Policy    = POLCOM.Policy_No
             LI_PIN       = POLCOM.PIN
             LI_InsuredPIN = POLCOM.InsPIN
             LC_MName     = POLCOM.PolicyName
             LI_WORK     = LOOKUP(TRIM(LC_ProdCode), LC_PROD_CODES)
             CB_Product  = ENTRY(LI_Work,CB_Product:LIST-ITEMS)
             LC_FromProd = LC_ProdCode
             LC_ToProd   = LC_FromProd
             LC_ProdCode:SENSITIVE = no
             CB_Product:SENSITIVE  = no
             LI_Policy:SENSITIVE   = no
             LI_InsuredPIN:SENSITIVE = (PRODUCT.Group_Pol OR LL_Medical)
             LC_Journal:SENSITIVE  = no
             LI_Year:SENSITIVE     = no
             LI_ClaimNo:SENSITIVE  = no
             LC_Show = "0"
             CB_ShowStatus = ENTRY(INTEGER(LC_Show) + 1, CB_ShowStatus:LIST-ITEMS)
             LI_PIN = POLCOM.PIN.
      RUN lib\GetPName.p (POLCOM.PIN, no, OUTPUT LC_MName).
      FIND FIRST CLAIMS WHERE CLAIMS.Product   = POLCOM.Product
                          AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CLAIMS THEN
         ASSIGN LC_HasClaim = " Policy no: " + POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
                              " Has No Claim Record.".
      ELSE
         ASSIGN LC_HasClaim = "".

      DISPLAY LC_ProdCode CB_Product LI_Policy CB_ShowStatus
              LI_PIN LC_MName
              LC_HasClaim   WHEN LC_HasClaim <> ""
         WITH FRAME MAIN-FRAME.
      IF POLCOM.InsPIN > 0 THEN DO:
         ASSIGN LI_InsuredPIN = POLCOM.InsPIN.
         RUN lib\GetPName.p (LI_InsuredPIN, no, OUTPUT LC_IName).
      END.
      ELSE DO:
         ASSIGN LI_InsuredPIN = 0
                LC_IName  = "".
      END.      
   END.
   DISPLAY LC_ProdCode LI_Policy LI_PIN LC_MName LI_InsPIN LC_IName
           LI_InsuredPIN
      WITH FRAME MAIN-FRAME.
   IF GC_CoDir = "SNA" THEN DO:
      VIEW Bn_MedClaim IN FRAME MAIN-FRAME.
      DISABLE Bn_MedClaim WITH FRAME MAIN-FRAME.
   END.
   APPLY "VALUE-CHANGED" TO CB_ShowStatus.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowEvent MAIN-WIN 
PROCEDURE ShowEvent :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF VAR cDesc AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND EVENTS WHERE EVENTS.EventNo = CLAIMS.EventNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE EVENTS THEN RETURN "".
   cDesc = "Event# " + TRIM(STRING(CLAIMS.EventNo)) + " " +
           (IF EVENTS.EvtCatastrophy 
               THEN ("is a CATASTROPHY, that ")
               ELSE "") + chr(10) + chr(10) +
           "Occured on " + STRING(EVENTS.EvtDate,"99/99/9999") + 
           (IF EVENTS.EvtCatastrophy 
               THEN (" and" + chr(10) + "   Ended on " + STRING(EVENTS.EvtEndDate,"99/99/9999"))
               ELSE ".").
   RUN util/DispEdit.w ("Claim Event# " + TRIM(STRING(CLAIMS.EventNo)) + " Description...",
                        cDesc,
                        EVENTS.EvtDesc).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateIndex MAIN-WIN 
PROCEDURE UpdateIndex :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DEF VAR LC_WORDS AS CHAR NO-UNDO.
   RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
   ASSIGN CLAIMS.WordIdx    = LC_Words.
   IF CLAIMS.MedIndex <> "" THEN DO:
      RUN UpdateMedIndex.
   END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateMedIndex MAIN-WIN 
PROCEDURE UpdateMedIndex :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cEntry   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   cEntry = ENTRY(18, CLAIMS.MedIndex, " ") NO-ERROR.
   IF NOT ERROR-STATUS:ERROR THEN DO:
      IF CLAIMS.ClaimStatus = "3" THEN DO:
         IF CLAIMS.ClaimEval[1] = 0 AND
            CLAIMS.FeesEval[1]  = 0 AND
            CLAIMS.RecoveryEval[1] = 0 THEN DO:
            cEntry = (IF CLAIMS.VoidClaim THEN "CS$3$VOID" ELSE "CS$3$RJCT").
         END.
         ELSE DO:
            cEntry = "CS$3" + SUBSTR(cEntry,5).
         END.
      END.
      ELSE DO:
         cEntry = "CS$" + CLAIMS.ClaimStatus + SUBSTR(cEntry,5).
      END.
      ENTRY(18, CLAIMS.MedIndex, " ") = cEntry.
   END.
END.
RETURN "".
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
  RUN CheckUnit.
  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 AND 
     LL_UnitOk THEN DO:
     ASSIGN B_OPEN:SENSITIVE    = (ENTRY(1,B_OPEN:PRIVATE-DATA) = "1") 
            B_ADD:SENSITIVE     = (ENTRY(1,B_ADD:PRIVATE-DATA)  = "1")
            B_EDIT:SENSITIVE    = (ENTRY(1,B_EDIT:PRIVATE-DATA) = "1") AND 
                                   (CLAIMS.ClaimStatus <> "3")
            B_DELETE:SENSITIVE  = no /*(ENTRY(1,B_DELETE:PRIVATE-DATA) = "1") AND
                                       (CLAIMS.Sub_Journal = "" AND
                                        CLAIMS.ClaimNo = 0) */
            B_REPORTS:SENSITIVE = (ENTRY(1,B_REPORTS:PRIVATE-DATA) = "1") AND
                                  CAN-FIND(FIRST REPORTS WHERE REPORTS.Rep_Table = "CLAIMS")
            B_REOPEN:SENSITIVE = (ENTRY(1,B_REOPEN:PRIVATE-DATA) = "1") AND
                                 (CLAIMS.ClaimStatus = "3") AND
                                 (CLAIMS.VoidClaim = no) 
            Bn_OldCLaim:SENSITIVE = (ENTRY(1,Bn_OldCLaim:PRIVATE-DATA) = "1")
            Bn_Void:SENSITIVE = (ENTRY(1,Bn_Void:PRIVATE-DATA) = "1") AND
                                (CLAIMS.ClaimEval[1] = 0) AND
                                (CLAIMS.RecoveryEval[1] = 0) AND 
                                (CLAIMS.FeesEval[1] = 0) AND
                                (CLAIMS.VoidClaim = NO) AND
                                (NOT CAN-FIND(FIRST CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                                                               AND CLAIMDET.RecType > "1" NO-LOCK)).
     END.
   ELSE DO:
     ASSIGN B_OPEN:SENSITIVE    = no
            B_ADD:SENSITIVE     = (ENTRY(1,B_ADD:PRIVATE-DATA)  = "1") AND LL_UnitOk AND LC_ProdCode <> ""
            B_EDIT:SENSITIVE    = no
            B_DELETE:SENSITIVE  = no
            B_REPORTS:SENSITIVE = no
            B_REOPEN:SENSITIVE  = no
            Bn_Void:SENSITIVE   = no
            Bn_OldCLaim:SENSITIVE = (ENTRY(1,Bn_OldCLaim:PRIVATE-DATA) = "1") AND LL_UnitOk.
   END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewByJournal MAIN-WIN 
PROCEDURE ViewByJournal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /*IF LI_Year = 0 THEN DO:
      MESSAGE "Year of Journal must be Defined!" SKIP(1)
              "Please Enter Year and Retry" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      APPLY "ENTRY" TO LI_Year.
      RETURN "ERROR".
   END. */
   RUN lib\GetJornl.p (LC_Journal, no, OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "ENTRY" TO LC_Journal.
      APPLY "HELP" TO LC_Journal.
      RETURN "".
   END.
   RUN SaveQueryData.
   DISABLE {&LIST-6}.
   VIEW Bn_ResetQuery.
   ENABLE Bn_ResetQuery.
   SESSION:SET-WAIT-STATE ("GENERAL").
   ASSIGN LL_ByJournal = yes
          LL_ByInsured = no
          LC_HasClaim  = " Retrieving data, Please wait..."
          LC_HasClaim:BGCOLOR = 12
          LC_HasClaim:FGCOLOR = 15.
   DISPLAY LC_HasClaim WITH FRAME MAIN-FRAME.
   CLOSE QUERY MAIN-BRW. 
   IF LI_Year > 0 THEN DO:
      OPEN QUERY MAIN-BRW 
             FOR EACH CLAIMS WHERE CLAIMS.Sub_Journal = LC_Journal
                               AND CLAIMS.ClaimYear   = LI_Year
                               AND CLAIMS.ClaimStatus >= LC_FromType
                               AND CLAIMS.ClaimStatus <= LC_ToType
                               USE-INDEX CLMOFFICIAL NO-LOCK,
                 EACH PERSONS OF CLAIMS NO-LOCK,
                 EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                 EACH CURRENCY OF CLAIMS NO-LOCK. /*
                   BY CLAIMS.ClaimNo DESCENDING.  */
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW 
             FOR EACH CLAIMS WHERE CLAIMS.Sub_Journal = LC_Journal
                               AND CLAIMS.ClaimStatus >= LC_FromType
                               AND CLAIMS.ClaimStatus <= LC_ToType
                               USE-INDEX CLMOFFICIAL NO-LOCK,
                 EACH PERSONS OF CLAIMS NO-LOCK,
                 EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                 EACH CURRENCY OF CLAIMS NO-LOCK. /*
                   BY CLAIMS.ClaimYear DESCENDING
                   BY CLAIMS.ClaimNo DESCENDING.  */
   END.
   SESSION:SET-WAIT-STATE ("").
   ASSIGN LC_HasClaim  = ""
          LC_HasClaim:BGCOLOR = 15
          LC_HasClaim:FGCOLOR = 12.
   HIDE LC_HasClaim IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

