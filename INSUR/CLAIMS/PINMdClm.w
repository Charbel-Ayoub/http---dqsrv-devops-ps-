&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\claims\PINMdClm.w
  Purpose: Show Insured's Medical Claims
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE           CLAIMS
&SCOPED-DEFINE MAIN-TABLE       CLAIMS

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PI_PIN          AS INT  NO-UNDO.
DEF INPUT        PARAMETER PC_Product      AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PI_PolicyNo     AS INT  NO-UNDO.
DEF INPUT        PARAMETER PI_ClaimSerNo   AS INT  NO-UNDO.
&ELSE
DEF VAR PI_PIN          AS INT  NO-UNDO.
DEF VAR PC_Product      AS CHAR NO-UNDO.
DEF VAR PI_PolicyNo     AS INT  NO-UNDO.
DEF VAR PI_ClaimSerNo   AS INT  NO-UNDO.
FIND LAST CLAIMS NO-LOCK.
ASSIGN PI_PIN      = 1456486
       PC_Product  = "GRH"
       PI_PolicyNo = 75
       PI_ClaimSerNo = CLAIMS.ClaimSerNo.
{incl\UIBisRun.i}
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LL_Cancel       AS LOG  NO-UNDO.

/* PARAMETERS DEFINITIONS:                                                    */


DEF VAR LL_1UWMember  AS LOG  NO-UNDO.
DEF VAR LL_2UWMember  AS LOG  NO-UNDO.
DEF VAR LL_3UWMember  AS LOG  NO-UNDO.
DEF VAR LI_UWLevel    AS INT  NO-UNDO.

DEF VAR LC_CC_Short   LIKE CURRENCY.Cur_Short NO-UNDO.
DEF VAR LC_FromType   AS CHAR NO-UNDO.
DEF VAR LC_ToType     AS CHAR NO-UNDO.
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
DEF VAR LH_Work       AS WIDGET-HANDLE NO-UNDO.
DEF VAR LC_Codes      AS CHAR          NO-UNDO.
DEF VAR LC_Descr      AS CHAR          NO-UNDO.
DEF VAR LC_Program    AS CHAR          NO-UNDO.
DEF VAR i             AS INT           NO-UNDO.
DEF VAR LL_Medical    AS LOG           NO-UNDO.
DEF VAR iCur          AS INT           NO-UNDO.

DEF VAR LR_WORK             AS RECID                 NO-UNDO.
DEF VAR LD_WORK             AS DECIMAL               NO-UNDO.
DEF VAR LC_WORK             AS CHAR                  NO-UNDO.
DEF VAR WH_WORK             AS WIDGET-HANDLE         NO-UNDO.
DEF VAR WH_FIELD-WIDGET     AS WIDGET-HANDLE         NO-UNDO.
DEF VAR H_WORK              AS HANDLE                NO-UNDO.
DEF VAR LL_WORK             AS LOG                   NO-UNDO.
DEF VAR LI_WORK             AS INT                   NO-UNDO.
DEF VAR LC_LOGMSG           AS CHAR                  NO-UNDO.
DEF VAR LL_HELP             AS LOG INIT False        NO-UNDO.
DEF VAR LC_XGUser           AS CHAR                  NO-UNDO.
DEF VAR LI_ClaimSerNo       AS INT                   NO-UNDO.
DEF VAR LD_UpToDate         AS DATE                  NO-UNDO.

DEF BUFFER MAIN-BUFFER FOR CLAIMS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COVER-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CLAIMRI CODES CLAIMS POLCOM CURRENCY PRODUCT

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW CODES.Eng_Full CLAIMRI.ClaimedAmt ~
CLAIMRI.Deductible + CLAIMRI.SumInsured CLAIMRI.ClaimEval CLAIMRI.ClaimPaid ~
CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid CLAIMRI.RecovEval CLAIMRI.Recovered ~
CLAIMRI.RecovEval - CLAIMRI.Recovered 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW CODES.Eng_Full 
&Scoped-define ENABLED-TABLES-IN-QUERY-COVER-BRW CODES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-COVER-BRW CODES
&Scoped-define QUERY-STRING-COVER-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo ~
 AND CLAIMRI.RecType = "3" NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" ~
  AND CODES.Code = CLAIMRI.CoverClass NO-LOCK
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo ~
 AND CLAIMRI.RecType = "3" NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" ~
  AND CODES.Code = CLAIMRI.CoverClass NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW CLAIMRI CODES
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW CLAIMRI
&Scoped-define SECOND-TABLE-IN-QUERY-COVER-BRW CODES


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
CLAIMS.Sub_Journal  + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) ~
CLAIMS.DateOccured CURRENCY.Cur_Short ~
GetDateYMD(SUBSTR(ENTRY(4,CLAIMS.MedIndex, " "),4)) ~
GetClaimType(SUBSTR(ENTRY(8,CLAIMS.MedIndex, " "),5)) ~
GetMedAct(CLAIMS.MedIndex) CLAIMS.ClaimedAmt ~
CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1] ~
(CLAIMS.ClaimEval[1] - CLAIMS.RecoveryAmt[1]) ~
(CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1]) - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]) ~
CLAIMS.RecoveryAmt[1] CLAIMS.ClaimDesc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW CLAIMS.DateOccured 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW CLAIMS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW CLAIMS
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.PIN = PI_PIN AND ~
CLAIMS.DateOccured <= LD_UpToDate AND ~
CLAIMS.Product = PC_Product AND ~
CLAIMS.Policy_No = PI_PolicyNo AND ~
CLAIMS.ClaimStatus >= LC_FromType ~
 AND CLAIMS.ClaimStatus <= LC_ToType ~
 AND CLAIMS.VoidClaim = FALSE ~
  NO-LOCK, ~
      EACH POLCOM OF CLAIMS  NO-LOCK, ~
      EACH CURRENCY OF CLAIMS NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = CLAIMS.Product ~
  AND PRODUCT.Category = "H" NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.PIN = PI_PIN AND ~
CLAIMS.DateOccured <= LD_UpToDate AND ~
CLAIMS.Product = PC_Product AND ~
CLAIMS.Policy_No = PI_PolicyNo AND ~
CLAIMS.ClaimStatus >= LC_FromType ~
 AND CLAIMS.ClaimStatus <= LC_ToType ~
 AND CLAIMS.VoidClaim = FALSE ~
  NO-LOCK, ~
      EACH POLCOM OF CLAIMS  NO-LOCK, ~
      EACH CURRENCY OF CLAIMS NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = CLAIMS.Product ~
  AND PRODUCT.Category = "H" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CLAIMS POLCOM CURRENCY PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CLAIMS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW PRODUCT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CLAIMS.Src_of_Bus CLAIMS.ClaimStatus ~
CLAIMS.DeclSigned CLAIMS.CriticalClaim CLAIMS.ExpertReport ~
CLAIMS.LegalAction CLAIMS.XGracia CLAIMS.ToReview 
&Scoped-define ENABLED-TABLES CLAIMS
&Scoped-define FIRST-ENABLED-TABLE CLAIMS
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Reports B_HELP B_Done ~
LC_Show LC_Scope MAIN-BRW LL_AllPolicies Bn_SMA LL_SMADesc Bn_ClaimDesc ~
LL_ClaimDesc Bn_Claimants LL_Claimants Bn_Recover LL_Recovery ~
Bn_StatusNotes LL_SNotes Bn_ViewErrors LL_WErrors COVER-BRW 
&Scoped-Define DISPLAYED-FIELDS CLAIMS.Src_of_Bus CLAIMS.ClaimStatus ~
CLAIMS.DeclSigned CLAIMS.CriticalClaim CLAIMS.ExpertReport ~
CLAIMS.LegalAction CLAIMS.XGracia CLAIMS.ToReview CLAIMS.Product ~
CLAIMS.Policy_No CLAIMS.DateDeclared CLAIMS.DateOccured 
&Scoped-define DISPLAYED-TABLES CLAIMS
&Scoped-define FIRST-DISPLAYED-TABLE CLAIMS
&Scoped-Define DISPLAYED-OBJECTS LI_InsPIN LC_Insured LC_Show LC_Scope ~
LL_AllPolicies LL_SMADesc LL_ClaimDesc LL_Claimants LL_Recovery LL_SNotes ~
LL_WErrors iNbrClaims dTotalClaims LD_ClaimDate LC_Journal LI_Year ~
LI_ClaimNo LI_PIN LC_MName LI_Hospital LC_Hospital LD_Admission LI_Doctor ~
LC_Doctor LD_Discharge LC_ClaimCode LC_Disease LI_NbrDays 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CLAIMS.Src_of_Bus CLAIMS.ClaimStatus ~
CLAIMS.DeclSigned CLAIMS.CriticalClaim CLAIMS.ExpertReport ~
CLAIMS.LegalAction CLAIMS.XGracia CLAIMS.ToReview CLAIMS.Product ~
CLAIMS.Policy_No LC_Journal LI_Year LI_ClaimNo CLAIMS.DateDeclared ~
CLAIMS.DateOccured LI_Hospital LC_Hospital LD_Admission LI_Doctor LC_Doctor ~
LD_Discharge LC_ClaimCode LC_Disease LI_NbrDays 
&Scoped-define List-5 Bn_SMA Bn_ClaimDesc Bn_Claimants Bn_Recover ~
Bn_StatusNotes Bn_ViewErrors 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetClaimType MAIN-FRAME 
FUNCTION GetClaimType RETURNS CHARACTER
  ( INPUT cType AS CHARACTER )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetDateYMD MAIN-FRAME 
FUNCTION GetDateYMD RETURNS CHARACTER
  ( INPUT cDate AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetMedAct MAIN-FRAME 
FUNCTION GetMedAct RETURNS CHARACTER
  ( INPUT cMedIndex AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Claimants 
     LABEL "Claimant(s) ..." 
     SIZE 20 BY 1.14 TOOLTIP "View Claimant(s) Information"
     FONT 4.

DEFINE BUTTON Bn_ClaimDesc 
     LABEL "Claim Description" 
     SIZE 20 BY 1.14 TOOLTIP "View Claim Description"
     FONT 4.

DEFINE BUTTON Bn_Recover 
     LABEL "Recover From ..." 
     SIZE 20 BY 1.14 TOOLTIP "View Recovery Information"
     FONT 4.

DEFINE BUTTON Bn_SMA 
     LABEL "Subject Assured" 
     SIZE 20 BY 1.14 TOOLTIP "View Subject Assured"
     FONT 4.

DEFINE BUTTON Bn_StatusNotes 
     LABEL "Status Notes" 
     SIZE 20 BY 1.14 TOOLTIP "View Status Notes"
     FONT 4.

DEFINE BUTTON Bn_ViewErrors 
     LABEL "View Errors" 
     SIZE 20 BY 1.14 TOOLTIP "View Errors (if any)"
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
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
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

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LC_Show AS CHARACTER FORMAT "X(256)":U INITIAL "All Claims" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "All Claims","Pending Claims","Settled Claims","Closed Claims" 
     DROP-DOWN-LIST
     SIZE 22.6 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dTotalClaims AS DECIMAL FORMAT " >>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Total Claims/USD" 
      VIEW-AS TEXT 
     SIZE 22 BY .81
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE iNbrClaims AS INTEGER FORMAT " >>>,>>9":U INITIAL 0 
     LABEL "#Claims" 
      VIEW-AS TEXT 
     SIZE 13.2 BY .81
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_ClaimCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "Disease" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Disease AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 65 BY .62 TOOLTIP "Disease Description"
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Doctor AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 65 BY .62 TOOLTIP "Treating Physician"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Hospital AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 65 BY .62 TOOLTIP "Health Care Provider"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 83.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Journal AS CHARACTER FORMAT " XX":U 
     LABEL "Claim no" 
      VIEW-AS TEXT 
     SIZE 5.8 BY .62 TOOLTIP "Official Journal"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 65 BY .62 TOOLTIP "Policyholder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Admission AS DATE FORMAT "99/99/9999":U 
     LABEL "Admission" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LD_ClaimDate AS DATE FORMAT "99/99/9999":U 
      VIEW-AS TEXT 
     SIZE 14 BY .62 TOOLTIP "Date the Claim you're Processing Occured"
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Discharge AS DATE FORMAT "99/99/9999":U 
     LABEL "Discharge" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LI_ClaimNo AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Claim no"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LI_Doctor AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Doctor" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Hospital AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "H/C PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Insured" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_NbrDays AS INTEGER FORMAT ">,>>>":U INITIAL 0 
     LABEL "#Days Stay" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT " 9999":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 6.8 BY .62
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LC_Scope AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Claims", "1",
"Up to Claim Date:", "2"
     SIZE 22.2 BY 1.81 TOOLTIP "Select Scope"
     FGCOLOR 0  NO-UNDO.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39.8 BY 3.38.

DEFINE RECTANGLE RECT-78
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 150.8 BY 1.81.

DEFINE VARIABLE LL_AllPolicies AS LOGICAL INITIAL no 
     LABEL "Disregard Policy No" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.8 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Claimants AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY .81 NO-UNDO.

DEFINE VARIABLE LL_ClaimDesc AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY .81 NO-UNDO.

DEFINE VARIABLE LL_Recovery AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY .81 NO-UNDO.

DEFINE VARIABLE LL_SMADesc AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY .81 NO-UNDO.

DEFINE VARIABLE LL_SNotes AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY .81 NO-UNDO.

DEFINE VARIABLE LL_WErrors AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY .81 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      CLAIMRI, 
      CODES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CLAIMS, 
      POLCOM, 
      CURRENCY, 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW MAIN-FRAME _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      CODES.Eng_Full COLUMN-LABEL "Claim Item" FORMAT "X(40)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CLAIMRI.ClaimedAmt FORMAT ">>>,>>>,>>>,>>9.99<":U COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      CLAIMRI.Deductible + CLAIMRI.SumInsured COLUMN-LABEL " Deductibles" FORMAT ">>>,>>>,>>>,>>>":U
            COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      CLAIMRI.ClaimEval COLUMN-LABEL "Claim Evaluation" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CLAIMRI.ClaimPaid COLUMN-LABEL "Claims Paid Amt." FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid COLUMN-LABEL "O/S Claims Amt." FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CLAIMRI.RecovEval COLUMN-LABEL "Recovery Eval." FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.Recovered FORMAT ">>>,>>>,>>>,>>9.99<":U COLUMN-FGCOLOR 9
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.RecovEval - CLAIMRI.Recovered COLUMN-LABEL "O/S Recovery" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
  ENABLE
      CODES.Eng_Full
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 137.4 BY 5.24
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE TOOLTIP "Claim Details by Claim Item".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CLAIMS.Sub_Journal  + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) COLUMN-LABEL "Claim Official No" FORMAT "X(20)":U
      CLAIMS.DateOccured FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "Currency" FORMAT "X(4)":U
      GetDateYMD(SUBSTR(ENTRY(4,CLAIMS.MedIndex, " "),4)) COLUMN-LABEL "Admission" FORMAT "x(10)":U
      GetClaimType(SUBSTR(ENTRY(8,CLAIMS.MedIndex, " "),5)) COLUMN-LABEL "In/Out" FORMAT "x(4)":U
      GetMedAct(CLAIMS.MedIndex) COLUMN-LABEL "Medical Act" FORMAT "x(40)":U
            WIDTH 25
      CLAIMS.ClaimedAmt COLUMN-LABEL "Claimed Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 24.6
      CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1] COLUMN-LABEL "Claim Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 24.6
      (CLAIMS.ClaimEval[1] - CLAIMS.RecoveryAmt[1]) COLUMN-LABEL "C l a i m  -  Recovery" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      (CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1]) - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]) COLUMN-LABEL " Outstanding Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CLAIMS.RecoveryAmt[1] COLUMN-LABEL "Recovered Amt." FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 20.6 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMS.ClaimDesc FORMAT "X(25)":U
  ENABLE
      CLAIMS.DateOccured
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 109.8 BY 10.48
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 2.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.2 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 13.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 19.4 HELP
          "Delete Selected Record"
     B_Reports AT ROW 1.38 COL 135.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 140.8 HELP
          "Help"
     B_Done AT ROW 1.38 COL 146.2 HELP
          "Close Process"
     LI_InsPIN AT ROW 1.48 COL 34.2 COLON-ALIGNED
     LC_Insured AT ROW 1.48 COL 48 COLON-ALIGNED NO-LABEL
     LC_Show AT ROW 3.48 COL 7.4 COLON-ALIGNED
     LC_Scope AT ROW 3.86 COL 114.6 NO-LABEL
     MAIN-BRW AT ROW 4.62 COL 1.8 HELP
          "Insurance Portfolio"
     LL_AllPolicies AT ROW 5.91 COL 114.6
     Bn_SMA AT ROW 6.81 COL 128.4 HELP
          "N/A"
     LL_SMADesc AT ROW 6.95 COL 149.6
     Bn_ClaimDesc AT ROW 8.1 COL 128.4 HELP
          "N/A"
     LL_ClaimDesc AT ROW 8.24 COL 149.6
     Bn_Claimants AT ROW 9.38 COL 128.4 HELP
          "N/A"
     LL_Claimants AT ROW 9.57 COL 149.6
     CLAIMS.Src_of_Bus AT ROW 10.19 COL 112.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.6 BY 1.67 TOOLTIP "Source of Business"
          FGCOLOR 1 FONT 4
     Bn_Recover AT ROW 10.67 COL 128.4 HELP
          "N/A"
     LL_Recovery AT ROW 10.76 COL 149.6
     Bn_StatusNotes AT ROW 11.95 COL 128.4 HELP
          "N/A"
     LL_SNotes AT ROW 12.1 COL 149.6
     CLAIMS.ClaimStatus AT ROW 12.48 COL 112.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Pending", "1":U,
"Settled", "2":U,
"Closed", "3":U
          SIZE 15 BY 2.62 TOOLTIP "Claim Status"
          FGCOLOR 4 FONT 23
     Bn_ViewErrors AT ROW 13.29 COL 128.4 HELP
          "N/A"
     LL_WErrors AT ROW 13.43 COL 149.6
     CLAIMS.DeclSigned AT ROW 14.57 COL 128.4
          VIEW-AS TOGGLE-BOX
          SIZE 22.2 BY .62
          FGCOLOR 4 FONT 4
     CLAIMS.CriticalClaim AT ROW 15.29 COL 128.4
          VIEW-AS TOGGLE-BOX
          SIZE 24.4 BY .62
          FGCOLOR 4 FONT 4
     CLAIMS.ExpertReport AT ROW 15.95 COL 128.4
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .62
          FGCOLOR 4 FONT 4
     CLAIMS.LegalAction AT ROW 16.62 COL 128.4
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .62
          FGCOLOR 4 FONT 4
     CLAIMS.XGracia AT ROW 17.29 COL 128.4
          LABEL "Ex-Gracia"
          VIEW-AS TOGGLE-BOX
          SIZE 13.4 BY .62
          FGCOLOR 4 FONT 4
     CLAIMS.ToReview AT ROW 17.95 COL 128.4
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .62
          FGCOLOR 1 FONT 4
     COVER-BRW AT ROW 18.71 COL 13.2 HELP
          "Coverages of Selected Policy/Proposal"
     iNbrClaims AT ROW 3.43 COL 53.6 COLON-ALIGNED
     dTotalClaims AT ROW 3.43 COL 87.4 COLON-ALIGNED
     LD_ClaimDate AT ROW 4.86 COL 135 COLON-ALIGNED NO-LABEL
     CLAIMS.Product AT ROW 15.29 COL 11.2 COLON-ALIGNED
          LABEL "Policy no" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     CLAIMS.Policy_No AT ROW 15.29 COL 19.6 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_Journal AT ROW 15.29 COL 63.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Year AT ROW 15.29 COL 69.6 COLON-ALIGNED NO-LABEL
     LI_ClaimNo AT ROW 15.29 COL 76.8 COLON-ALIGNED HELP
          "Enter Policy no (0 for all)" NO-LABEL DEBLANK  AUTO-RETURN 
     CLAIMS.DateDeclared AT ROW 15.29 COL 110.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_PIN AT ROW 15.95 COL 11.2 COLON-ALIGNED HELP
          "Enter Policy Holder PIN" DEBLANK  AUTO-RETURN 
     LC_MName AT ROW 15.95 COL 26.8 NO-LABEL
     CLAIMS.DateOccured AT ROW 15.95 COL 110.4 COLON-ALIGNED
          LABEL "Occured on"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 11 
     LI_Hospital AT ROW 16.62 COL 11.2 COLON-ALIGNED HELP
          "Enter Policy Holder PIN" DEBLANK  AUTO-RETURN 
     LC_Hospital AT ROW 16.62 COL 26.8 NO-LABEL
     LD_Admission AT ROW 16.62 COL 110.4 COLON-ALIGNED
     LI_Doctor AT ROW 17.29 COL 11.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Doctor AT ROW 17.29 COL 26.8 NO-LABEL
     LD_Discharge AT ROW 17.29 COL 110.4 COLON-ALIGNED
     LC_ClaimCode AT ROW 17.95 COL 11.2 COLON-ALIGNED
     LC_Disease AT ROW 17.95 COL 26.8 NO-LABEL
     LI_NbrDays AT ROW 17.95 COL 110.4 COLON-ALIGNED
     RECT-78 AT ROW 1.1 COL 1.8
     RECT-147 AT ROW 3.33 COL 112.6
     " Scope" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 3.05 COL 113.4
          FONT 4
     SPACE(32.19) SKIP(20.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Insured's Medical Policy Claims".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Scope MAIN-FRAME */
/* BROWSE-TAB COVER-BRW ToReview MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Claimants IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_ClaimDesc IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_Recover IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_SMA IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_StatusNotes IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_ViewErrors IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "MEDCLM-MAIN".

/* SETTINGS FOR RADIO-SET CLAIMS.ClaimStatus IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       COVER-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3.

/* SETTINGS FOR TOGGLE-BOX CLAIMS.CriticalClaim IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN CLAIMS.DateDeclared IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.DateOccured IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.DeclSigned IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN dTotalClaims IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.ExpertReport IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN iNbrClaims IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ClaimCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Disease IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Doctor IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Hospital IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Journal IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LD_Admission IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ClaimDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Discharge IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.LegalAction IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LI_ClaimNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Doctor IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Hospital IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrDays IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Year IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN CLAIMS.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-78 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET CLAIMS.Src_of_Bus IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.ToReview IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.XGracia IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVER-BRW
/* Query rebuild information for BROWSE COVER-BRW
     _TblList          = "ims.CLAIMRI,ims.CODES WHERE ims.CLAIMRI ... ... ... ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
 AND CLAIMRI.RecType = ""3"""
     _JoinCode[2]      = "CODES.Tbl_Name = ""_MED-CLAIM""
  AND CODES.Code = CLAIMRI.CoverClass"
     _FldNameList[1]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Claim Item" ? "character" ? 4 4 ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMRI.ClaimedAmt
"CLAIMRI.ClaimedAmt" ? ? "decimal" 15 0 ? 0 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"CLAIMRI.Deductible + CLAIMRI.SumInsured" " Deductibles" ">>>,>>>,>>>,>>>" ? 15 3 ? 3 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CLAIMRI.ClaimEval
"CLAIMRI.ClaimEval" "Claim Evaluation" ? "decimal" 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CLAIMRI.ClaimPaid
"CLAIMRI.ClaimPaid" "Claims Paid Amt." ? "decimal" 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid" "O/S Claims Amt." ">>>,>>>,>>>,>>9.99<" ? 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.CLAIMRI.RecovEval
"CLAIMRI.RecovEval" "Recovery Eval." ? "decimal" ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CLAIMRI.Recovered
"CLAIMRI.Recovered" ? ? "decimal" ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"CLAIMRI.RecovEval - CLAIMRI.Recovered" "O/S Recovery" ">>>,>>>,>>>,>>9.99<" ? ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CLAIMS,ims.POLCOM OF ims.CLAIMS ,ims.CURRENCY OF ims.CLAIMS,ims.PRODUCT WHERE ims.CLAIMS ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,"
     _Where[1]         = "CLAIMS.PIN = PI_PIN AND
CLAIMS.DateOccured <= LD_UpToDate AND
CLAIMS.Product = PC_Product AND
CLAIMS.Policy_No = PI_PolicyNo AND
CLAIMS.ClaimStatus >= LC_FromType
 AND CLAIMS.ClaimStatus <= LC_ToType
 AND CLAIMS.VoidClaim = FALSE
 "
     _JoinCode[2]      = "POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo"
     _JoinCode[3]      = "POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo"
     _JoinCode[4]      = "PRODUCT.Product = CLAIMS.Product
  AND PRODUCT.Category = ""H"""
     _FldNameList[1]   > "_<CALC>"
"CLAIMS.Sub_Journal  + ""/"" + STRING(CLAIMS.ClaimYear,""9999"") + ""/"" + TRIM(STRING(CLAIMS.ClaimNo))" "Claim Official No" "X(20)" ? ? ? ? ? ? ? no "Claim No" no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMS.DateOccured
"CLAIMS.DateOccured" ? ? "date" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "Currency" ? "character" ? ? ? ? ? ? no "Currency" no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"GetDateYMD(SUBSTR(ENTRY(4,CLAIMS.MedIndex, "" ""),4))" "Admission" "x(10)" ? ? ? ? ? ? ? no "Admission Date" no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"GetClaimType(SUBSTR(ENTRY(8,CLAIMS.MedIndex, "" ""),5))" "In/Out" "x(4)" ? ? ? ? ? ? ? no "Claim Type" no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"GetMedAct(CLAIMS.MedIndex)" "Medical Act" "x(40)" ? ? ? ? ? ? ? no "Medical Act" no no "25" yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"CLAIMS.ClaimedAmt" "Claimed Amount" ">>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no "24.6" yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1]" "Claim Amount" ">>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no "24.6" yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"(CLAIMS.ClaimEval[1] - CLAIMS.RecoveryAmt[1])" "C l a i m  -  Recovery" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"(CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1]) - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1])" " Outstanding Amount" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > "_<CALC>"
"CLAIMS.RecoveryAmt[1]" "Recovered Amt." "->>>,>>>,>>>,>>9.99<" ? ? 9 ? 9 15 ? no ? no no "20.6" yes no no "U" "" ""
     _FldNameList[12]   > ims.CLAIMS.ClaimDesc
"CLAIMS.ClaimDesc" ? "X(25)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Insured's Medical Policy Claims */
DO:
   APPLY "CHOOSE" TO B_Done.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Claimants
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Claimants MAIN-FRAME
ON CHOOSE OF Bn_Claimants IN FRAME MAIN-FRAME /* Claimant(s) ... */
DO:
   RUN ProcessObject ("3").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ClaimDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ClaimDesc MAIN-FRAME
ON CHOOSE OF Bn_ClaimDesc IN FRAME MAIN-FRAME /* Claim Description */
DO:
   RUN ProcessObject ("2").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Recover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Recover MAIN-FRAME
ON CHOOSE OF Bn_Recover IN FRAME MAIN-FRAME /* Recover From ... */
DO:
   RUN ProcessObject ("4").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SMA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SMA MAIN-FRAME
ON CHOOSE OF Bn_SMA IN FRAME MAIN-FRAME /* Subject Assured */
DO:
   RUN ProcessObject ("1").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_StatusNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_StatusNotes MAIN-FRAME
ON CHOOSE OF Bn_StatusNotes IN FRAME MAIN-FRAME /* Status Notes */
DO:
   RUN ProcessObject ("5").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ViewErrors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ViewErrors MAIN-FRAME
ON CHOOSE OF Bn_ViewErrors IN FRAME MAIN-FRAME /* View Errors */
DO:
   RUN ProcessObject ("E").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-FRAME
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   ASSIGN LC_Action = "View".
   RUN ClaimRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-FRAME
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN PrintClaims.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ClaimStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ClaimStatus MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.ClaimStatus IN FRAME MAIN-FRAME /* Status */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&Scoped-define SELF-NAME COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-FRAME
ON ENTRY OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   LC_Focus = "C".
   DISABLE B_Add B_Delete B_Edit B_Open  
      WITH FRAME MAIN-FRAME.
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-FRAME
ON VALUE-CHANGED OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLAIMRI THEN DO:
      ENABLE B_Reports WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE B_Reports WITH FRAME MAIN-FRAME.
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.CriticalClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.CriticalClaim MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.CriticalClaim IN FRAME MAIN-FRAME /* Consider on Renewal */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.DeclSigned
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.DeclSigned MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.DeclSigned IN FRAME MAIN-FRAME /* Declaration Signed */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ExpertReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ExpertReport MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.ExpertReport IN FRAME MAIN-FRAME /* Claim Report */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Disease
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Disease MAIN-FRAME
ON LEAVE OF LC_Disease IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Disease:SCREEN-VALUE = LC_Disease.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Scope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Scope MAIN-FRAME
ON VALUE-CHANGED OF LC_Scope IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Scope
          LD_UpToDate = (IF LC_Scope = "1" THEN TODAY ELSE LD_ClaimDate).
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Show MAIN-FRAME
ON VALUE-CHANGED OF LC_Show IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN LC_Show.
   CASE LC_Show:
        WHEN "All Claims" THEN ASSIGN LC_FromType = "1"
                                      LC_ToType   = "3".
        WHEN "Pending Claims" THEN ASSIGN LC_FromType = "1"
                                          LC_ToType   = "1".
        WHEN "Settled Claims" THEN ASSIGN LC_FromType = "2"
                                          LC_ToType   = "2".
        WHEN "Closed Claims"  THEN ASSIGN LC_FromType = "3"
                                          LC_ToType   = "3".
   END CASE.
   RUN OpenQuery.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.LegalAction
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.LegalAction MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.LegalAction IN FRAME MAIN-FRAME /* Legal Action */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AllPolicies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllPolicies MAIN-FRAME
ON VALUE-CHANGED OF LL_AllPolicies IN FRAME MAIN-FRAME /* Disregard Policy No */
DO:
   ASSIGN LL_AllPolicies.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Claimants
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Claimants MAIN-FRAME
ON VALUE-CHANGED OF LL_Claimants IN FRAME MAIN-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ClaimDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ClaimDesc MAIN-FRAME
ON VALUE-CHANGED OF LL_ClaimDesc IN FRAME MAIN-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Recovery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Recovery MAIN-FRAME
ON VALUE-CHANGED OF LL_Recovery IN FRAME MAIN-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SMADesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SMADesc MAIN-FRAME
ON VALUE-CHANGED OF LL_SMADesc IN FRAME MAIN-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SNotes MAIN-FRAME
ON VALUE-CHANGED OF LL_SNotes IN FRAME MAIN-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_WErrors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_WErrors MAIN-FRAME
ON VALUE-CHANGED OF LL_WErrors IN FRAME MAIN-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  LC_Focus = "M".
  IF AVAILABLE ({&MAIN-TABLE}) THEN
       ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
  ELSE ASSIGN MAIN-REC = ?.
  {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN Update_Buttons.
   IF AVAILABLE CLAIMS THEN DO:
      ASSIGN LI_PIN       = POLCOM.PIN
             LC_Journal   = CLAIMS.Sub_Journal 
             LI_Year      = CLAIMS.ClaimYear
             LI_ClaimNo   = CLAIMS.ClaimNo
             LL_ClaimDesc = (CLAIMS.ClaimDesc <> "")
             LL_SMADesc   = (CLAIMS.SMA_Desc  <> "")
             LL_Claimants = (CLAIMS.Claimants <> "")
             LL_WErrors   = (CLAIMS.ClaimErrors <> "")
             LL_SNotes    = (CLAIMS.StatusNotes <> "")
             LL_Recovery  = (CLAIMS.RecoverFrom <> "").
      DISPLAY LL_ClaimDesc LL_SMADesc LL_Claimants LL_WErrors LL_Recovery LL_SNotes
         WITH FRAME MAIN-FRAME.
      ENABLE Bn_Claimants Bn_ClaimDesc Bn_Recover Bn_SMA Bn_StatusNotes Bn_ViewErrors
        WITH FRAME MAIN-FRAME.
      RUN ClaimDetail.
      RUN lib\GetPName.p (LI_PIN,    no, OUTPUT LC_MName).
      OPEN QUERY COVER-BRW
             FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                                AND CLAIMRI.RecType = "3" NO-LOCK,
                 EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" 
                              AND CODES.Code     = CLAIMRI.CoverClass NO-LOCK.
      DISPLAY LI_PIN     LC_MName   
              LC_Journal LI_Year    LI_ClaimNo
              {&LIST-1}
         WITH FRAME MAIN-FRAME.
      IF CLAIMS.XGracia THEN DO:
         FIND USERS WHERE USERS.User_No = CLAIMS.XGUser NO-LOCK NO-ERROR.
         IF NOT AVAILABLE USERS THEN 
            LC_XGUser = "Unknown!".
         ELSE
            LC_XGUser = USERS.User_Id.
         END.
      ELSE DO:
         ASSIGN LC_XGUser = "".
      END.
   END.         
   ELSE DO:
      OPEN QUERY COVER-BRW
             FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = ?
                                AND CLAIMRI.RecType = "3" NO-LOCK,
                 EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" 
                              AND CODES.Code     = ? NO-LOCK.
      ASSIGN LC_MName     = ""
             LI_UWLevel   = 0
             LL_ClaimDesc = no
             LL_SMADesc   = no
             LL_Claimants = no
             LL_WErrors   = no
             LL_SNotes    = no
             LL_Recovery  = no.
      DISABLE Bn_Claimants Bn_ClaimDesc Bn_Recover Bn_SMA Bn_StatusNotes Bn_ViewErrors
         WITH FRAME MAIN-FRAME.
      HIDE   LI_PIN LC_MName 
             {&LIST-1} IN FRAME MAIN-FRAME.
      DISPLAY LL_ClaimDesc LL_SMADesc LL_Claimants LL_WErrors LL_Recovery LL_SNotes
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.Src_of_Bus MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ToReview
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ToReview MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.ToReview IN FRAME MAIN-FRAME /* Remind me */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.XGracia
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.XGracia MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.XGracia IN FRAME MAIN-FRAME /* Ex-Gracia */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN lib\GetPName.p (PI_PIN, no, OUTPUT LC_Insured).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
RUN BtnSecur IN DQ-LIB1 (FRAME MAIN-FRAME:HANDLE, "{&MODULE}").
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   RUN OpenQuery.
   APPLY "VALUE-CHANGED" TO LC_Show.
   WAIT-FOR CHOOSE OF B_Done IN FRAME {&FRAME-NAME}.
END.

RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ClaimDetail MAIN-FRAME 
PROCEDURE ClaimDetail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Hospital = 0
          LC_Hospital = ""
          LI_Doctor   = 0
          LC_Doctor   = ""
          LC_ClaimCode = ""
          LC_Disease   = ""
          LD_Admission = ?
          LD_Discharge = ?
          LI_NbrDays   = 0.
   IF CLAIMS.MedIndex <> "" THEN DO:
      ASSIGN LI_Hospital  = INTEGER(SUBSTR(ENTRY(1,CLAIMS.MedIndex, " "),4))
             LI_Doctor    = INTEGER(SUBSTR(ENTRY(2,CLAIMS.MedIndex, " "),4))
             LC_ClaimCode =         SUBSTR(ENTRY(3,CLAIMS.MedIndex, " "),4)
             LD_Admission =    DATE(SUBSTR(ENTRY(4,CLAIMS.MedIndex, " "),4))
             LD_Discharge =    DATE(SUBSTR(ENTRY(5,CLAIMS.MedIndex, " "),4))
             LI_NbrDays   = INTEGER(SUBSTR(ENTRY(6,CLAIMS.MedIndex, " "),4)) NO-ERROR.
   END.
   IF LI_Hospital > 0 THEN
      RUN lib\GetPName.p (LI_Hospital, no, OUTPUT LC_Hospital).
   IF LI_Doctor > 0 THEN
      RUN lib\GetPName.p (LI_Doctor, no, OUTPUT LC_Doctor).
   IF LC_ClaimCode = "_" THEN
      ASSIGN LC_ClaimCode = ""
             LC_Disease   = "Unknown".
   ELSE
      RUN lib\GetFull.p ("MED-NSP", LC_ClaimCode, "0", no, OUTPUT LC_Disease).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeTotals MAIN-FRAME 
PROCEDURE ComputeTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN iNbrClaims = 0   dTotalClaims = 0.
   GET FIRST MAIN-BRW.
   DO WHILE AVAILABLE CLAIMS:
      ASSIGN iNbrClaims = iNbrClaims + 1
             dTotalClaims = dTotalClaims +
                           (CLAIMS.ClaimEval[iCur] + 
                            CLAIMS.FeesEval[iCur] -
                            CLAIMS.RecoveryAmt[iCur]).             
      GET NEXT MAIN-BRW.
   END.
   DISPLAY iNbrClaims dTotalClaims.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LI_InsPIN LC_Insured LC_Show LC_Scope LL_AllPolicies LL_SMADesc 
          LL_ClaimDesc LL_Claimants LL_Recovery LL_SNotes LL_WErrors iNbrClaims 
          dTotalClaims LD_ClaimDate LC_Journal LI_Year LI_ClaimNo LI_PIN 
          LC_MName LI_Hospital LC_Hospital LD_Admission LI_Doctor LC_Doctor 
          LD_Discharge LC_ClaimCode LC_Disease LI_NbrDays 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.Src_of_Bus CLAIMS.ClaimStatus CLAIMS.DeclSigned 
          CLAIMS.CriticalClaim CLAIMS.ExpertReport CLAIMS.LegalAction 
          CLAIMS.XGracia CLAIMS.ToReview CLAIMS.Product CLAIMS.Policy_No 
          CLAIMS.DateDeclared CLAIMS.DateOccured 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Reports B_HELP B_Done LC_Show LC_Scope MAIN-BRW 
         LL_AllPolicies Bn_SMA LL_SMADesc Bn_ClaimDesc LL_ClaimDesc 
         Bn_Claimants LL_Claimants CLAIMS.Src_of_Bus Bn_Recover LL_Recovery 
         Bn_StatusNotes LL_SNotes CLAIMS.ClaimStatus Bn_ViewErrors LL_WErrors 
         CLAIMS.DeclSigned CLAIMS.CriticalClaim CLAIMS.ExpertReport 
         CLAIMS.LegalAction CLAIMS.XGracia CLAIMS.ToReview COVER-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_AllPolicies THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH CLAIMS WHERE CLAIMS.PIN = PI_PIN
                               AND CLAIMS.ClaimStatus >= LC_FromType
                               AND CLAIMS.ClaimStatus <= LC_ToType
                               /*AND CLAIMS.ClaimSerNo <> LI_ClaimSerNo */
                               AND CLAIMS.VoidClaim  = no 
                               AND CLAIMS.DateOccured <= LD_UpToDate 
                             USE-INDEX CLMBYPIN NO-LOCK,
                 EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                 EACH CURRENCY OF CLAIMS NO-LOCK,
                 EACH PRODUCT WHERE PRODUCT.Product = CLAIMS.Product
                                AND PRODUCT.Category = "H" NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH CLAIMS WHERE CLAIMS.PIN = PI_PIN
                               AND CLAIMS.Product = PC_Product 
                               AND CLAIMS.Policy_No = PI_PolicyNo 
                               AND CLAIMS.ClaimStatus >= LC_FromType
                               AND CLAIMS.ClaimStatus <= LC_ToType
                               /*AND CLAIMS.ClaimSerNo <> LI_ClaimSerNo */
                               AND CLAIMS.VoidClaim  = no 
                               AND CLAIMS.DateOccured <= LD_UpToDate 
                             USE-INDEX CLMBYPIN NO-LOCK,
                 EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
                 EACH CURRENCY OF CLAIMS NO-LOCK,
                 EACH PRODUCT WHERE PRODUCT.Product = CLAIMS.Product
                                AND PRODUCT.Category = "H" NO-LOCK.
  END.
  ASSIGN LL_WORK = no
         MAIN-BRW:TOOLTIP = LC_Show + (IF LC_Scope = "1" THEN " Until Today" ELSE (" Up to " + STRING(LD_ClaimDate,"99/99/9999"))).

  RUN ComputeTotals.

  IF MAIN-REC <> ? THEN DO:
     REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
     LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
     MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
     IF NOT ERROR-STATUS:ERROR THEN RETURN "".
  END.
  
  GET FIRST MAIN-BRW NO-LOCK.
  IF AVAILABLE {&MAIN-TABLE} THEN
     MAIN-REC = RECID({&MAIN-TABLE}).
  REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
  LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
  MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintClaims MAIN-FRAME 
PROCEDURE PrintClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Focus = "M" THEN DO:
      MAIN-BRW:PRIVATE-DATA = MAIN-BRW:TOOLTIP +
                " of PIN: " + LI_InsPIN:SCREEN-VALUE + " - " +
                LC_Insured:SCREEN-VALUE.
      RUN util\BrwSend.w (MAIN-BRW:Handle).
   END.
   ELSE DO:
      COVER-BRW:PRIVATE-DATA = COVER-BRW:TOOLTIP +
                " of Claim# " + CLAIMS.Sub_Journal + "/" +
                        STRING(CLAIMS.ClaimYear, "9999") + "/" +
                        TRIM(STRING(CLAIMS.ClaimNo)) + 
                " of PIN: " + LI_InsPIN:SCREEN-VALUE + " - " +
                LC_Insured:SCREEN-VALUE.
      RUN util\BrwSend.w (COVER-BRW:Handle).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessObject MAIN-FRAME 
PROCEDURE ProcessObject :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Object     AS CHAR NO-UNDO.
DEF VAR LC_Editor                 AS CHAR NO-UNDO.
DEF VAR LC_ActionCode             AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LC_ActionCode = "View".
   CASE PC_Object:
       WHEN "1" THEN ASSIGN LC_Work = "Subject Matter Assured Description"
                            LC_Editor = CLAIMS.SMA_Desc
                            LC_ActionCode = "View".
       WHEN "2" THEN ASSIGN LC_Work = "Claim Description"
                            LC_Editor = CLAIMS.ClaimDesc.
       WHEN "3" THEN ASSIGN LC_Work = "Claimant(s) Information"
                            LC_Editor = CLAIMS.Claimants.
       WHEN "4" THEN ASSIGN LC_Work = "Recovery Notes"
                            LC_Editor = CLAIMS.RecoverFrom.
       WHEN "5" THEN ASSIGN LC_Work = "Claim Status Notes"
                            LC_Editor = CLAIMS.StatusNotes.
       WHEN "E" THEN ASSIGN LC_Work = "Claim Errors"
                            LC_Editor = (IF CLAIMS.XGracia 
                                            THEN ("EX-GRACIA Last Accepted by: " + LC_XGUser + chr(13) + chr(10))
                                            ELSE "") +
                                        CLAIMS.ClaimErrors.
   END.
   RUN insur\claims\ClaimDsc.w (LC_ActionCode, LC_Work, 400,
                                INPUT-OUTPUT LC_Editor).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_InsPIN = PI_PIN
          LI_ClaimSerNo = PI_ClaimSerNo
          CLAIMS.DateOccured:READ-ONLY IN BROWSE MAIN-BRW = yes
          CODES.Eng_Full:READ-ONLY IN BROWSE COVER-BRW = yes.

   FIND CLAIMS WHERE CLAIMS.ClaimSerNo = LI_ClaimSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CLAIMS THEN RETURN "ERROR".
   ASSIGN LD_ClaimDate = CLAIMS.DateOccured
          LD_UptoDate  = TODAY
          LC_Scope     = "1". /* All Claims */
   IF GC_CoDir = "Nisr" THEN
      ASSIGN iCur = 1
             dTotalClaims:LABEL = "Total Claims/JD".
   ELSE
      ASSIGN iCur = 3
             dTotalClaims:LABEL = "Total Claims/USD".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-FRAME 
PROCEDURE Update_Buttons :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN DO:
     ASSIGN B_OPEN:SENSITIVE    = no
            B_ADD:SENSITIVE     = no
            B_EDIT:SENSITIVE    = no
            B_DELETE:SENSITIVE  = no            
            B_REPORTS:SENSITIVE = (ENTRY(1,B_REPORTS:PRIVATE-DATA) = "1") AND
                                  CAN-FIND(FIRST REPORTS WHERE REPORTS.Rep_Table = "CLAIMS").
     END.
   ELSE DO:
     ASSIGN B_OPEN:SENSITIVE          = no
            B_ADD:SENSITIVE           = no 
            B_EDIT:SENSITIVE          = no
            B_DELETE:SENSITIVE        = no
            B_REPORTS:SENSITIVE       = no.
   END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetClaimType MAIN-FRAME 
FUNCTION GetClaimType RETURNS CHARACTER
  ( INPUT cType AS CHARACTER ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  IF cType = "I" THEN 
      RETURN "I/P".
  ELSE
      RETURN "O/P".
     /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetDateYMD MAIN-FRAME 
FUNCTION GetDateYMD RETURNS CHARACTER
  ( INPUT cDate AS CHAR ) :

DEF VAR cdDate     AS CHAR NO-UNDO.
DEF VAR iMonth     AS INT  NO-UNDO.
DEF VAR cMonths    AS CHAR NO-UNDO.
DO:
  cMonths = "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec".
  IF cDate = "_" THEN DO:
     ASSIGN cdDate = "".
  END.
  ELSE DO:
     iMonth = LOOKUP(SUBSTR(cDate,5,3), cMonths).
     IF iMonth = 0 THEN DO:
        ASSIGN cdDate = ?.
     END.
     ELSE DO:
        ASSIGN cdDate = (SUBSTR(cDate,1,4) + "/" + 
                            STRING(iMonth,"99") + "/" + 
                            SUBSTR(cDate,8,2)) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN cdDate = "".
     END.
  END.
END.
  RETURN cdDate.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetMedAct MAIN-FRAME 
FUNCTION GetMedAct RETURNS CHARACTER
  ( INPUT cMedIndex AS CHAR) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR cClaimCode AS CHAR NO-UNDO.
DEF VAR cMedAct AS CHAR NO-UNDO.
DO:
    cMedAct = "".
    IF cMedIndex <> "" THEN DO:
       ASSIGN cClaimCode = SUBSTR(ENTRY(3,cMedIndex, " "),4).
       FIND CODES WHERE CODES.Tbl_Name = "MED-NSP"
                    AND CODES.CODE = cClaimCode NO-LOCK NO-ERROR.
       IF AVAILABLE CODES THEN DO:
          ASSIGN cMedAct = cClaimCode + " - " + CODES.Eng_Full.
       END.
    END.
END.
RETURN cMedAct.

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

