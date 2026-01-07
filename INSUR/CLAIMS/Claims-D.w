&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-CLAIMDET NO-UNDO LIKE CLAIMDET.
DEFINE NEW SHARED TEMP-TABLE T-CLAIMRI NO-UNDO LIKE CLAIMRI.
DEFINE NEW SHARED TEMP-TABLE T-CLAIMS NO-UNDO LIKE CLAIMS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\claims\Claims-D.w
  Purpose: Claim Record Data Entry
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PC_Action       AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PI_ClaimSerNo   AS INT  NO-UNDO.
DEF OUTPUT       PARAMETER PL_Cancel       AS LOG  NO-UNDO.
&ELSE
DEF VAR PC_Action       AS CHAR NO-UNDO.
DEF VAR PI_ClaimSerNo   AS INT  NO-UNDO.
DEF VAR PL_Cancel       AS LOG  NO-UNDO.
FIND CLAIMS WHERE /* CLAIMS.Sub_Journal = "02"
              AND CLAIMS.ClaimYear = 1999
              AND CLAIMS.ClaimNo = 23194 */
            CLAIMS.ClaimSerNo = 82152
               NO-LOCK NO-ERROR.

ASSIGN PC_Action = "Edit"
       PI_ClaimSerNo = CLAIMS.ClaimSerNo.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LD_Work             AS DEC          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR LD_Date             AS DATE         NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
DEF VAR LC_Program          AS CHAR         NO-UNDO.

DEF VAR LI_ClaimSerNo       AS INT          NO-UNDO.
DEF VAR LC_CYList           AS CHAR         NO-UNDO.
DEF VAR LC_PolCy            AS CHAR         NO-UNDO.
DEF VAR LC_Action           AS CHAR         NO-UNDO.
DEF VAR LC_ProductSaved     AS CHAR         NO-UNDO.
DEF VAR LL_XGracia          AS LOG          NO-UNDO.
DEF VAR LC_Words            AS CHAR         NO-UNDO.
DEF VAR LC_MsgLog           AS CHAR         NO-UNDO.
DEF VAR LD_OldOccuredDate   AS DATE         NO-UNDO.
DEF VAR LL_Medical          AS LOG          NO-UNDO.
DEF VAR LL_SuspendPol       AS LOG          NO-UNDO.
DEF VAR LL_GrpOldNoData     AS LOG          NO-UNDO.
DEF VAR LL_NoRI             AS LOG          NO-UNDO.

DEFINE BUFFER B-CLAIMS      FOR CLAIMS.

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
&Scoped-define INTERNAL-TABLES CLAIMRI COVERAGE CODES CLOFBUS

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW COVERAGE.Eng_Desc ~
CLAIMRI.SumInsured CLAIMRI.ClaimedAmt CLAIMRI.Deductible CLAIMRI.ClaimEval ~
CLAIMRI.ClaimPaid CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid CLAIMRI.RecovEval ~
CLAIMRI.Recovered CLAIMRI.RecovEval - CLAIMRI.Recovered CLAIMRI.FeesEval ~
CLAIMRI.FeesPaid CLAIMRI.FeesEval - CLAIMRI.FeesPaid 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define QUERY-STRING-COVER-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
 AND CLAIMRI.RecType = "1" NO-LOCK, ~
      EACH COVERAGE WHERE COVERAGE.Cover = CLAIMRI.CoverClass NO-LOCK
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
 AND CLAIMRI.RecType = "1" NO-LOCK, ~
      EACH COVERAGE WHERE COVERAGE.Cover = CLAIMRI.CoverClass NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW CLAIMRI COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW CLAIMRI
&Scoped-define SECOND-TABLE-IN-QUERY-COVER-BRW COVERAGE


/* Definitions for BROWSE MED-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-MED-BRW CODES.Eng_Full CLAIMRI.ClaimedAmt ~
CLAIMRI.Deductible + CLAIMRI.SumInsured CLAIMRI.ClaimEval CLAIMRI.ClaimPaid ~
CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid CLAIMRI.RecovEval CLAIMRI.Recovered ~
CLAIMRI.RecovEval - CLAIMRI.Recovered CLAIMRI.FeesEval CLAIMRI.FeesPaid ~
CLAIMRI.FeesEval - CLAIMRI.FeesPaid 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MED-BRW 
&Scoped-define QUERY-STRING-MED-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
 AND CLAIMRI.RecType = "3" NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" ~
  AND CODES.Code = CLAIMRI.CoverClass NO-LOCK
&Scoped-define OPEN-QUERY-MED-BRW OPEN QUERY MED-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
 AND CLAIMRI.RecType = "3" NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" ~
  AND CODES.Code = CLAIMRI.CoverClass NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MED-BRW CLAIMRI CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MED-BRW CLAIMRI
&Scoped-define SECOND-TABLE-IN-QUERY-MED-BRW CODES


/* Definitions for BROWSE RI-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-RI-BRW ~
CLAIMRI.CoverClass +  "-"  + String(CLAIMRI.Path_Seq,"999") + " - "  + CLOFBUS.Class_Desc ~
CLAIMRI.SumInsured CLAIMRI.ClaimedAmt CLAIMRI.Deductible CLAIMRI.ClaimEval ~
CLAIMRI.ClaimPaid CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid CLAIMRI.RecovEval ~
CLAIMRI.Recovered CLAIMRI.RecovEval - CLAIMRI.Recovered CLAIMRI.FeesEval ~
CLAIMRI.FeesPaid CLAIMRI.FeesEval - CLAIMRI.FeesPaid 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RI-BRW 
&Scoped-define QUERY-STRING-RI-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
 AND CLAIMRI.RecType = "1" NO-LOCK, ~
      EACH CLOFBUS WHERE CLOFBUS.Class_Code = CLAIMRI.CoverClass NO-LOCK
&Scoped-define OPEN-QUERY-RI-BRW OPEN QUERY RI-BRW FOR EACH CLAIMRI ~
      WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
 AND CLAIMRI.RecType = "1" NO-LOCK, ~
      EACH CLOFBUS WHERE CLOFBUS.Class_Code = CLAIMRI.CoverClass NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RI-BRW CLAIMRI CLOFBUS
&Scoped-define FIRST-TABLE-IN-QUERY-RI-BRW CLAIMRI
&Scoped-define SECOND-TABLE-IN-QUERY-RI-BRW CLOFBUS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-COVER-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CLAIMS.CriticalClaim CLAIMS.DeclSigned ~
CLAIMS.Src_of_Bus CLAIMS.ExpertReport CLAIMS.LegalAction POLCOM.OldSystem ~
CLAIMS.ToReview CLAIMS.XGracia 
&Scoped-define ENABLED-TABLES CLAIMS POLCOM
&Scoped-define FIRST-ENABLED-TABLE CLAIMS
&Scoped-define SECOND-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS Btn_Edit Btn_Save Btn_Print Btn_Help ~
Btn_Close Bn_OpenPolicy Bn_UnpaidPol Bn_Claimed Bn_SMA LI_Cur ~
LC_ClaimStatus Bn_ClaimTrn LL_ClaimDesc Bn_ClaimDesc Bn_RIRecords ~
Bn_Claimants LL_Claimants LC_View Bn_Recover LL_RecoveryData Bn_StatusNotes ~
LL_StatusNotes COVER-BRW LL_RIStatus 
&Scoped-Define DISPLAYED-FIELDS CLAIMS.Product CLAIMS.Policy_No POLCOM.PIN ~
POLCOM.PolicyName CLAIMS.Sub_Journal CLAIMS.ClaimYear CLAIMS.ClaimNo ~
CLAIMS.PIN CLAIMS.CatastrophyNo CLAIMS.ClaimSerNo POLCOM.Inception ~
POLCOM.Endors_No CLAIMS.DateOccured CLAIMS.CriticalClaim CLAIMS.Pol_SerNo ~
POLCOM.Expiry POLCOM.EndInception CLAIMS.DateDeclared CLAIMS.DeclSigned ~
CLAIMS.SMA_No CLAIMS.ClaimLink CLAIMS.ExpertPIN CLAIMS.Src_of_Bus ~
CLAIMS.ExpertNotified CLAIMS.ExpertReport CLAIMS.LegalAction ~
CLAIMS.LegalFileRef POLCOM.OldSystem CLAIMS.Liability CLAIMS.ToReview ~
CLAIMS.ReviewDate CLAIMS.XGracia CLAIMS.ClaimedAmt CLAIMS.Deductible ~
POLCOM.Fac_Share CLAIMS.LastUpdate 
&Scoped-define DISPLAYED-TABLES CLAIMS POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE CLAIMS
&Scoped-define SECOND-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_Insured LC_Expert LC_PolCur LI_Cur ~
LC_ClaimStatus LL_ClaimDesc LC_AmtCur LL_Claimants LC_View LL_RecoveryData ~
LL_StatusNotes LL_RIStatus LD_ClaimEval LD_ClaimPaid LD_OSClaims ~
LD_FeesEval LD_FeesPaid LD_OSFees LD_RecoveryEval LD_RecoveryAmt ~
LD_OSRecovery LC_User LC_XGUser 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CLAIMS.Product CLAIMS.Policy_No POLCOM.PolicyName ~
CLAIMS.Sub_Journal CLAIMS.ClaimYear CLAIMS.ClaimNo LC_Insured ~
CLAIMS.ClaimSerNo POLCOM.Inception POLCOM.Endors_No CLAIMS.DateOccured ~
CLAIMS.Pol_SerNo POLCOM.Expiry POLCOM.EndInception CLAIMS.SMA_No LC_Expert ~
CLAIMS.Src_of_Bus LC_PolCur POLCOM.OldSystem LC_ClaimStatus LL_ClaimDesc ~
LC_AmtCur LL_Claimants LL_RecoveryData LL_StatusNotes CLAIMS.ClaimedAmt ~
CLAIMS.Deductible LD_ClaimEval LD_ClaimPaid LD_OSClaims LD_FeesEval ~
LD_FeesPaid LD_OSFees LD_RecoveryEval LD_RecoveryAmt LD_OSRecovery ~
CLAIMS.LastUpdate LC_User LC_XGUser 
&Scoped-define List-2 CLAIMS.CatastrophyNo CLAIMS.CriticalClaim ~
CLAIMS.DateDeclared CLAIMS.DeclSigned CLAIMS.ClaimLink CLAIMS.ExpertPIN ~
CLAIMS.ExpertNotified CLAIMS.ExpertReport CLAIMS.LegalAction ~
CLAIMS.LegalFileRef CLAIMS.Liability CLAIMS.ToReview CLAIMS.ReviewDate 
&Scoped-define List-3 CLAIMS.PIN 
&Scoped-define List-4 RECT-RI CLAIMRI.CashLoss CLAIMRI.WxoLoss ~
CLAIMRI.FacStatus CLAIMRI.RIAction CLAIMRI.LossAdvice Bn_RIAction ~
CLAIMRI.CashLossAmt LC_CashLossLabel LC_WxoLLabel LC_FacLabel ~
LC_ActionLabel CLAIMRI.CashLossDate CLAIMRI.LossAdvDate CLAIMRI.WxoLossAmt ~
CLAIMRI.WxoLRecovery CLAIMRI.WxoLossDate 
&Scoped-define List-5 Bn_OpenPolicy Bn_UnpaidPol Bn_SMA Bn_ClaimTrn ~
Bn_ClaimDesc Bn_RIRecords Bn_Claimants Bn_Errors Bn_Recover Bn_StatusNotes 
&Scoped-define List-6 CLAIMS.CriticalClaim CLAIMS.DeclSigned ~
CLAIMS.ExpertReport CLAIMS.LegalAction POLCOM.OldSystem LL_ClaimDesc ~
LL_Claimants LL_RecoveryData LL_StatusNotes CLAIMS.ToReview 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Claimants 
     LABEL "Claimant(s) ..." 
     SIZE 20 BY 1.14 TOOLTIP "View/Edit Claimant(s) Information"
     FONT 4.

DEFINE BUTTON Bn_ClaimDesc 
     LABEL "Claim Description" 
     SIZE 20 BY 1.14 TOOLTIP "View/Edit Claim Description"
     FONT 4.

DEFINE BUTTON Bn_Claimed 
     LABEL "Claimed Amount" 
     SIZE 24 BY 1.14 TOOLTIP "Define Claimed Amount"
     FONT 23.

DEFINE BUTTON Bn_ClaimTrn 
     LABEL "Transactions" 
     SIZE 24 BY 1.14 TOOLTIP "Open Claim Transactions file"
     FONT 23.

DEFINE BUTTON Bn_CloseClaim 
     LABEL "Close Claim" 
     SIZE 24 BY 1.14 TOOLTIP "Close Claim Record"
     FONT 23.

DEFINE BUTTON Bn_Errors 
     LABEL "Show Errors" 
     SIZE 24 BY 1.14 TOOLTIP "Show Errors"
     FONT 23.

DEFINE BUTTON Bn_OpenPolicy 
     LABEL "Open Policy" 
     SIZE 15 BY 1.14 TOOLTIP "Open Policy file at time of Claim"
     FONT 4.

DEFINE BUTTON Bn_Recover 
     LABEL "Recover From ..." 
     SIZE 20 BY 1.14 TOOLTIP "View/Edit Recovery Information"
     FONT 4.

DEFINE BUTTON Bn_RIAction 
     LABEL "Follow-up" 
     SIZE 13.4 BY 1.14 TOOLTIP "R/I Follow-up"
     FONT 4.

DEFINE BUTTON Bn_RIRecords 
     LABEL "Reinsurance" 
     SIZE 24 BY 1.14 TOOLTIP "Open R/I Claim Records"
     FONT 23.

DEFINE BUTTON Bn_SMA 
     LABEL "Subject Assured" 
     SIZE 20 BY 1.14 TOOLTIP "View/Edit Subject Assured"
     FONT 4.

DEFINE BUTTON Bn_StatusNotes 
     LABEL "Status Notes" 
     SIZE 20 BY 1.14 TOOLTIP "View/Edit Status Notes"
     FONT 4.

DEFINE BUTTON Bn_UnpaidPol 
     LABEL "Policy Unpaid" 
     SIZE 15 BY 1.14 TOOLTIP "Show Policy Unpaid Records"
     FONT 4.

DEFINE BUTTON Bn_XGracia 
     LABEL "X-Gracia" 
     SIZE 15 BY 1.38 TOOLTIP "Set Ex-Gracia Status"
     FONT 23.

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close Process"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Claim Record"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24 TOOLTIP "Get Help"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Reset 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Reset" 
     SIZE 5.6 BY 1.24 TOOLTIP "Undo Changes"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Claim Record"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_ActionLabel AS CHARACTER FORMAT "X(256)":U INITIAL " Action" 
      VIEW-AS TEXT 
     SIZE 7.6 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AmtCur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 33.6 BY 1.05 TOOLTIP "Evaluations / Payments / Outstanding C/y"
     BGCOLOR 8 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_CashLossLabel AS CHARACTER FORMAT "X(256)":U INITIAL " Cash Loss" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Expert AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.8 BY 1.05 TOOLTIP "Expert Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FacLabel AS CHARACTER FORMAT "X(256)":U INITIAL " Facultative" 
      VIEW-AS TEXT 
     SIZE 12.2 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60.8 BY 1.05 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "by" 
      VIEW-AS TEXT 
     SIZE 21.8 BY .62 TOOLTIP "User who Last Updated file"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_WxoLLabel AS CHARACTER FORMAT "X(256)":U INITIAL " W.X/Loss" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_XGUser AS CHARACTER FORMAT "X(256)":U 
     LABEL "by" 
      VIEW-AS TEXT 
     SIZE 21.8 BY .62 TOOLTIP "User who Last Accepted X/Gracia"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_ClaimEval AS DECIMAL FORMAT " >>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Claim" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_ClaimPaid AS DECIMAL FORMAT " >>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "Claim Paid"
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_FeesEval AS DECIMAL FORMAT " >>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Fees" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_FeesPaid AS DECIMAL FORMAT " >>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "Fees Paid"
     BGCOLOR 15 FGCOLOR 9 .

DEFINE VARIABLE LD_OSClaims AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "O/s Claim Amount"
     BGCOLOR 12 FGCOLOR 15 .

DEFINE VARIABLE LD_OSFees AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "O/s Claim Fees Amount"
     BGCOLOR 12 FGCOLOR 15 .

DEFINE VARIABLE LD_OSRecovery AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "O/s Recovery Amount"
     BGCOLOR 12 FGCOLOR 15 .

DEFINE VARIABLE LD_RecoveryAmt AS DECIMAL FORMAT " >>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 23 BY .62 TOOLTIP "Recovered Amount"
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_RecoveryEval AS DECIMAL FORMAT " >>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Recovery" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_ClaimStatus AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pending", "1":U,
"Settled", "2":U,
"Closed", "3":U
     SIZE 14.8 BY 2.43 TOOLTIP "Claim Status"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_View AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Claim Items", "3",
"Coverages", "1",
"R/I records", "2"
     SIZE 15.2 BY 2.33 TOOLTIP "Select what to View"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Cur AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Policy c/y", 1,
"Local c/y", 2,
"Control c/y", 3
     SIZE 14.6 BY 2.91 TOOLTIP "Show Amounts in what Currency?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-75
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 149.6 BY 8.

DEFINE RECTANGLE RECT-79
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 53.2 BY 4.52.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 49 BY 4.19.

DEFINE RECTANGLE RECT-85
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.6 BY 3.38.

DEFINE RECTANGLE RECT-86
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.8 BY 6.24.

DEFINE RECTANGLE RECT-RI
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.8 BY 4.19.

DEFINE VARIABLE LL_Claimants AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.4 BY 1.05 TOOLTIP "Claimants Defined?" NO-UNDO.

DEFINE VARIABLE LL_ClaimDesc AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.4 BY 1.05 TOOLTIP "Claim Described?" NO-UNDO.

DEFINE VARIABLE LL_RecoveryData AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.4 BY 1.05 TOOLTIP "Recovery From... Defined?" NO-UNDO.

DEFINE VARIABLE LL_RIStatus AS LOGICAL INITIAL no 
     LABEL "on SNA a/c" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_StatusNotes AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.4 BY 1.05 TOOLTIP "Status Notes Exists?" NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      CLAIMRI, 
      COVERAGE SCROLLING.

DEFINE QUERY MED-BRW FOR 
      CLAIMRI, 
      CODES SCROLLING.

DEFINE QUERY RI-BRW FOR 
      CLAIMRI, 
      CLOFBUS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW MAIN-FRAME _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" FORMAT "X(32)":U
            COLUMN-FONT 4
      CLAIMRI.SumInsured FORMAT ">>>,>>>,>>>,>>9":U COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      CLAIMRI.ClaimedAmt COLUMN-LABEL "Claimed Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      CLAIMRI.Deductible COLUMN-LABEL " Deductible Amt." FORMAT "->>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.ClaimEval COLUMN-LABEL "Claim Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.ClaimPaid COLUMN-LABEL "Claim Paid" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid COLUMN-LABEL "O/s Claim Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.RecovEval COLUMN-LABEL "Recovery Eval." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.Recovered COLUMN-LABEL "Recovered Amt." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.RecovEval - CLAIMRI.Recovered COLUMN-LABEL "O/s Recovery" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.FeesEval COLUMN-LABEL "Fees Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CLAIMRI.FeesPaid COLUMN-LABEL "Total Paid Fees" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CLAIMRI.FeesEval - CLAIMRI.FeesPaid COLUMN-LABEL "O/s Fees Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 149.6 BY 5.14
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 TOOLTIP "Claim Details /Coverage".

DEFINE BROWSE MED-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MED-BRW MAIN-FRAME _STRUCTURED
  QUERY MED-BRW NO-LOCK DISPLAY
      CODES.Eng_Full COLUMN-LABEL "Claim Item" FORMAT "X(48)":U
            COLUMN-FONT 4
      CLAIMRI.ClaimedAmt COLUMN-LABEL "Claimed Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      CLAIMRI.Deductible + CLAIMRI.SumInsured COLUMN-LABEL " Deductible Amt." FORMAT "->>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.ClaimEval COLUMN-LABEL "Claim Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.ClaimPaid COLUMN-LABEL "Claim Paid" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid COLUMN-LABEL "O/s Claim Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.RecovEval COLUMN-LABEL "Recovery Eval." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.Recovered COLUMN-LABEL "Recovered Amt." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.RecovEval - CLAIMRI.Recovered COLUMN-LABEL "O/s Recovery" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.FeesEval COLUMN-LABEL "Fees Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CLAIMRI.FeesPaid COLUMN-LABEL "Total Paid Fees" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CLAIMRI.FeesEval - CLAIMRI.FeesPaid COLUMN-LABEL "O/s Fees Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 149.6 BY 5.14
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 TOOLTIP "Claim Details /Item".

DEFINE BROWSE RI-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RI-BRW MAIN-FRAME _STRUCTURED
  QUERY RI-BRW NO-LOCK DISPLAY
      CLAIMRI.CoverClass +  "-"  + String(CLAIMRI.Path_Seq,"999") + " - "  + CLOFBUS.Class_Desc COLUMN-LABEL "R/I Path" FORMAT "X(32)":U
            COLUMN-FONT 4
      CLAIMRI.SumInsured FORMAT ">>>,>>>,>>>,>>9":U COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      CLAIMRI.ClaimedAmt COLUMN-LABEL "Claimed Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      CLAIMRI.Deductible COLUMN-LABEL " Deductible Amt." FORMAT "->>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CLAIMRI.ClaimEval COLUMN-LABEL "Claim Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.ClaimPaid COLUMN-LABEL "Claim Paid" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid COLUMN-LABEL "O/s Claim Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      CLAIMRI.RecovEval COLUMN-LABEL "Recovery Eval." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.Recovered COLUMN-LABEL "Recovered Amt." FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.RecovEval - CLAIMRI.Recovered COLUMN-LABEL "O/s Recovery" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      CLAIMRI.FeesEval COLUMN-LABEL "Fees Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CLAIMRI.FeesPaid COLUMN-LABEL "Total Paid Fees" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CLAIMRI.FeesEval - CLAIMRI.FeesPaid COLUMN-LABEL "O/s Fees Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 149.6 BY 5.14
         BGCOLOR 8 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 TOOLTIP "Claim Details / R/I Path".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     CLAIMS.Product AT ROW 1.14 COL 11.6 COLON-ALIGNED
          LABEL "Policy no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9.8 BY 1.05 TOOLTIP "Insurance Product"
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.Policy_No AT ROW 1.14 COL 21.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05 TOOLTIP "Policy No"
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.PIN AT ROW 1.14 COL 40.8 COLON-ALIGNED
          LABEL "P/H"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05 TOOLTIP "Policy Holder Pin"
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.PolicyName AT ROW 1.14 COL 54.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 60.2 BY 1.05 TOOLTIP "Policy Holder Name"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     CLAIMS.Sub_Journal AT ROW 1.14 COL 122 COLON-ALIGNED
          LABEL "Off#" FORMAT "XX/"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.2 BY 1.05 TOOLTIP "Official Claim no"
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.ClaimYear AT ROW 1.14 COL 127.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05 TOOLTIP "Official Claim no"
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.ClaimNo AT ROW 1.14 COL 134.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.8 BY 1.05 TOOLTIP "Official Claim no"
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.PIN AT ROW 2.24 COL 11.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_Insured AT ROW 2.24 COL 26.2 COLON-ALIGNED NO-LABEL
     CLAIMS.CatastrophyNo AT ROW 2.24 COL 100.6 COLON-ALIGNED
          LABEL "Ktastrofy#" FORMAT ">>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Catastrophy ID no. (if applicable)"
          BGCOLOR 15 FGCOLOR 1 
     CLAIMS.ClaimSerNo AT ROW 2.24 COL 134.8 COLON-ALIGNED
          LABEL "Claim s/n"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.8 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.VoidClaim AT ROW 2.33 COL 89.8
          LABEL "Void Claim No"
          VIEW-AS TOGGLE-BOX
          SIZE 23.8 BY .86 TOOLTIP "Claim no is Void"
          FGCOLOR 12 FONT 23
     POLCOM.Inception AT ROW 3.38 COL 11.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Policy Inception"
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.Endors_No AT ROW 3.38 COL 45.4 COLON-ALIGNED
          LABEL "Endorsement" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Endorsement no"
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.DateOccured AT ROW 3.38 COL 73 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CLAIMS.CriticalClaim AT ROW 3.38 COL 89.8
          VIEW-AS TOGGLE-BOX
          SIZE 32.2 BY 1.05
          FGCOLOR 4 FONT 23
     CLAIMS.Pol_SerNo AT ROW 3.38 COL 134.8 COLON-ALIGNED
          LABEL "Policy s/n" FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.8 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.Expiry AT ROW 4.48 COL 11.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Policy Expiry"
          BGCOLOR 7 FGCOLOR 11 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.EndInception AT ROW 4.48 COL 45.4 COLON-ALIGNED
          LABEL "End.Inception"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.DateDeclared AT ROW 4.48 COL 73 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Declared"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CLAIMS.DeclSigned AT ROW 4.48 COL 89.8
          VIEW-AS TOGGLE-BOX
          SIZE 28.8 BY 1.05
          FGCOLOR 1 FONT 23
     CLAIMS.SMA_No AT ROW 4.48 COL 134.8 COLON-ALIGNED
          LABEL "Risk#" FORMAT ">>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.8 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.ClaimLink AT ROW 5.57 COL 11.6 COLON-ALIGNED
          LABEL "Linked to" FORMAT ">>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Claim s/n to which this Claim is linked"
          BGCOLOR 15 FGCOLOR 1 
     CLAIMS.ExpertPIN AT ROW 5.57 COL 45.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Expert PIN"
          BGCOLOR 15 FGCOLOR 1 
     LC_Expert AT ROW 5.57 COL 60.2 COLON-ALIGNED NO-LABEL
     POLCOM.AB_Share AT ROW 5.57 COL 134.8 COLON-ALIGNED
          LABEL "o/shr" FORMAT ">9.999%"
          VIEW-AS FILL-IN 
          SIZE 13.8 BY 1.05 TOOLTIP "Our Share of Accepted Business"
          BGCOLOR 12 FGCOLOR 15 
     CLAIMS.Src_of_Bus AT ROW 5.71 COL 119.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accp.", "1":U
          SIZE 9.6 BY 2 TOOLTIP "Source of Business"
          FGCOLOR 1 FONT 4
     LC_PolCur AT ROW 6.67 COL 11.6 COLON-ALIGNED
     CLAIMS.ExpertNotified AT ROW 6.67 COL 45.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Expert Notification Date"
          BGCOLOR 15 FGCOLOR 1 
     CLAIMS.ExpertReport AT ROW 6.67 COL 62.2
          VIEW-AS TOGGLE-BOX
          SIZE 16.6 BY 1.05 TOOLTIP "Did we receive a Claim Report?"
          FGCOLOR 1 FONT 4
     CLAIMS.LegalAction AT ROW 6.67 COL 81.8
          LABEL "Legal Action Ref:"
          VIEW-AS TOGGLE-BOX
          SIZE 20.2 BY 1.05 TOOLTIP "Legal Proceedings in Action?"
          FGCOLOR 1 FONT 4
     CLAIMS.LegalFileRef AT ROW 6.67 COL 100.2 COLON-ALIGNED HELP
          "Legal File Reference" NO-LABEL DEBLANK  AUTO-RETURN  FORMAT "X(20)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1.05 TOOLTIP "Legal File Reference"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.AB_Ref AT ROW 6.67 COL 134.8 COLON-ALIGNED
          LABEL "Ref"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Accepted Bus. Reference"
          BGCOLOR 7 FGCOLOR 11 
     Btn_Edit AT ROW 8.05 COL 117
     Btn_Save AT ROW 8.05 COL 122.6 HELP
          "Save Claim Record"
     Btn_Reset AT ROW 8.05 COL 128.2
     Btn_Print AT ROW 8.05 COL 133.8 HELP
          "Save Claim Record"
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     Btn_Help AT ROW 8.05 COL 139.4
     Btn_Close AT ROW 8.05 COL 144.8 HELP
          "Cancel Changes"
     POLCOM.OldSystem AT ROW 8.1 COL 39.4
          VIEW-AS TOGGLE-BOX
          SIZE 18.8 BY .86 TOOLTIP "Claim on an Old System Policy?"
          FGCOLOR 3 FONT 23
     CLAIMS.Liability AT ROW 8.1 COL 70.4 COLON-ALIGNED
          LABEL "O/Liability"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05 TOOLTIP "Our Liability in Claim (info only)"
          BGCOLOR 15 FGCOLOR 1 
     Bn_OpenPolicy AT ROW 8.1 COL 84.8 HELP
          "Open Policy File"
     Bn_UnpaidPol AT ROW 8.1 COL 100.6
     Bn_Claimed AT ROW 9.62 COL 101.2
     Bn_SMA AT ROW 9.62 COL 130.4
     LI_Cur AT ROW 9.91 COL 67.4 NO-LABEL
     LC_ClaimStatus AT ROW 10.05 COL 84.6 NO-LABEL
     Bn_ClaimTrn AT ROW 10.86 COL 101.2 HELP
          "Open Claim Transactions file"
     LL_ClaimDesc AT ROW 10.86 COL 126.4
     Bn_ClaimDesc AT ROW 10.86 COL 130.4
     LC_AmtCur AT ROW 11.95 COL 30.2 COLON-ALIGNED NO-LABEL
     Bn_RIRecords AT ROW 12.1 COL 101.2 HELP
          "Open Claim Transactions file"
     Bn_Claimants AT ROW 12.1 COL 130.4
     LL_Claimants AT ROW 12.19 COL 126.4
     LC_View AT ROW 13.29 COL 85 NO-LABEL
     Bn_Errors AT ROW 13.33 COL 101.2 HELP
          "Open Claim Transactions file"
     Bn_Recover AT ROW 13.33 COL 130.4
     LL_RecoveryData AT ROW 13.43 COL 126.4
     Bn_CloseClaim AT ROW 14.57 COL 101.2 HELP
          "Open Claim Transactions file"
     Bn_StatusNotes AT ROW 14.57 COL 130.4
     LL_StatusNotes AT ROW 14.67 COL 126.4
     COVER-BRW AT ROW 15.95 COL 1.6 HELP
          "Claim by Coverage"
     MED-BRW AT ROW 15.95 COL 1.6 HELP
          "Claim by Coverage"
     RI-BRW AT ROW 15.95 COL 1.6 HELP
          "Claim by Coverage"
     CLAIMS.ToReview AT ROW 21.48 COL 99.2
          LABEL "Remind me to Review on:"
          VIEW-AS TOGGLE-BOX
          SIZE 36.8 BY 1 TOOLTIP "Do I remind you?"
          FGCOLOR 0 FONT 23
     CLAIMS.ReviewDate AT ROW 21.48 COL 134.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05 TOOLTIP "Review date"
          FGCOLOR 0 
     CLAIMRI.CashLoss AT ROW 21.95 COL 35.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "N/A", "1":U,
"Pending", "2":U,
"Requested", "3":U,
"Received", "4":U
          SIZE 14.2 BY 3.62 TOOLTIP "Cash Loss Status"
          FGCOLOR 1 FONT 4
     CLAIMRI.WxoLoss AT ROW 21.95 COL 52.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "N/A", "1":U,
"Pending", "2":U,
"Claimed", "3":U,
"Received", "4":U
          SIZE 13.6 BY 3.62 TOOLTIP "Working X/Loss Status"
          FGCOLOR 5 FONT 4
     CLAIMRI.FacStatus AT ROW 21.95 COL 68.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "N/A", "1":U,
"Notified", "2":U,
"Claimed", "3":U,
"Collected", "4":U
          SIZE 13.2 BY 3.62 TOOLTIP "Facultative Status"
          FGCOLOR 3 FONT 4
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     CLAIMRI.RIAction AT ROW 21.95 COL 84.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "1":U,
"Required", "2":U,
"Done", "3":U
          SIZE 12.8 BY 2.38 TOOLTIP "R/I Action Status"
          FGCOLOR 4 FONT 4
     CLAIMRI.LossAdvice AT ROW 22.48 COL 4
          VIEW-AS TOGGLE-BOX
          SIZE 15.6 BY .62 TOOLTIP "Loss Advice Required?"
          FGCOLOR 4 FONT 4
     Bn_XGracia AT ROW 24.1 COL 99.4
     CLAIMS.XGracia AT ROW 24.1 COL 115.6
          LABEL "X/G"
          VIEW-AS TOGGLE-BOX
          SIZE 8 BY .62 TOOLTIP "Ex-Gracia Claim?"
          FGCOLOR 4 FONT 4
     Bn_RIAction AT ROW 24.48 COL 83.8 HELP
          "Reinsurance Follow-up"
     LL_RIStatus AT ROW 24.86 COL 115.6
     CLAIMS.ClaimedAmt AT ROW 8.14 COL 11.6 COLON-ALIGNED
          LABEL "Claimed" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23 BY .62 TOOLTIP "Total Claimed Amount in Policy C/y"
          BGCOLOR 15 FGCOLOR 12 
     CLAIMS.Deductible AT ROW 8.81 COL 11.6 COLON-ALIGNED
          LABEL "Deduct." FORMAT " ->>>,>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 23 BY .62 TOOLTIP "Total Deductible Amount"
          BGCOLOR 15 FGCOLOR 9 
     POLCOM.Fac_Share AT ROW 9.52 COL 23.6 COLON-ALIGNED
          LABEL "Facultative" FORMAT " >>9.99%"
           VIEW-AS TEXT 
          SIZE 11 BY .62 TOOLTIP "Ceded as Facultative"
          BGCOLOR 12 FGCOLOR 15 
     LD_ClaimEval AT ROW 13.76 COL 11.6 COLON-ALIGNED HELP
          "Most Recent Claim Evaluation"
     LD_ClaimPaid AT ROW 13.76 COL 35 COLON-ALIGNED NO-LABEL
     LD_OSClaims AT ROW 13.76 COL 58.4 COLON-ALIGNED HELP
          "Expert Fees Paid" NO-LABEL
     LD_FeesEval AT ROW 14.43 COL 11.6 COLON-ALIGNED
     LD_FeesPaid AT ROW 14.43 COL 35 COLON-ALIGNED HELP
          "Expert Fees Paid" NO-LABEL
     LD_OSFees AT ROW 14.43 COL 58.4 COLON-ALIGNED HELP
          "Expert Fees Paid" NO-LABEL
     LD_RecoveryEval AT ROW 15.1 COL 11.6 COLON-ALIGNED
     LD_RecoveryAmt AT ROW 15.1 COL 35 COLON-ALIGNED NO-LABEL
     LD_OSRecovery AT ROW 15.1 COL 58.4 COLON-ALIGNED HELP
          "Expert Fees Paid" NO-LABEL
     CLAIMRI.CashLossAmt AT ROW 21.24 COL 13 COLON-ALIGNED
          LABEL "Cash Loss" FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 19 BY .62 TOOLTIP "Cash Loss Amount"
          BGCOLOR 15 FGCOLOR 12 
     LC_CashLossLabel AT ROW 21.24 COL 33.6 COLON-ALIGNED NO-LABEL
     LC_WxoLLabel AT ROW 21.24 COL 50.6 COLON-ALIGNED NO-LABEL
     LC_FacLabel AT ROW 21.24 COL 66.6 COLON-ALIGNED NO-LABEL
     LC_ActionLabel AT ROW 21.24 COL 82.4 COLON-ALIGNED NO-LABEL
     CLAIMRI.CashLossDate AT ROW 21.86 COL 18 COLON-ALIGNED
          LABEL "Cash Loss Date"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Cash Loss Status Date"
          BGCOLOR 15 FGCOLOR 12 
     CLAIMRI.LossAdvDate AT ROW 22.48 COL 18 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Loss Advice Date Sent"
          BGCOLOR 15 FGCOLOR 12 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     CLAIMS.LastUpdate AT ROW 22.62 COL 107.8 COLON-ALIGNED
          LABEL "Updated"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Last Updated on"
          FGCOLOR 9 
     LC_User AT ROW 22.62 COL 126.8 COLON-ALIGNED
     CLAIMRI.WxoLossAmt AT ROW 23.71 COL 13 COLON-ALIGNED
          LABEL "X/L Claim" FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 19 BY .62 TOOLTIP "Working X/Loss Claim"
          BGCOLOR 15 FGCOLOR 12 
     LC_XGUser AT ROW 24.1 COL 126.4 COLON-ALIGNED
     CLAIMRI.WxoLRecovery AT ROW 24.33 COL 13 COLON-ALIGNED
          LABEL "X/L Rcovry" FORMAT ">>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 19 BY .62 TOOLTIP "X/L Recovery"
          BGCOLOR 15 FGCOLOR 9 
     CLAIMRI.WxoLossDate AT ROW 24.95 COL 13 COLON-ALIGNED
          LABEL "as at"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "X/L Recovery date"
          BGCOLOR 15 FGCOLOR 5 
     RECT-79 AT ROW 21.24 COL 98.2
     RECT-RI AT ROW 21.57 COL 83.2
     RECT-85 AT ROW 9.62 COL 66.2
     RECT-86 AT ROW 9.62 COL 84
     RECT-75 AT ROW 7.86 COL 1.6
     RECT-84 AT ROW 21.57 COL 34.6
     " Display" VIEW-AS TEXT
          SIZE 9.2 BY .62 AT ROW 9.29 COL 67.4
          FONT 4
     " Status" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 9.29 COL 85
          FONT 4
     " View" VIEW-AS TEXT
          SIZE 6.6 BY .62 AT ROW 12.57 COL 85.2
          FONT 4
     "Payments" VIEW-AS TEXT
          SIZE 12.8 BY .62 AT ROW 13.05 COL 37
     "Outstanding" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 13.05 COL 60.4
     "Evaluations" VIEW-AS TEXT
          SIZE 12.8 BY .57 AT ROW 13.1 COL 13.6
     SPACE(125.39) SKIP(12.27)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Claim Record".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-CLAIMDET T "NEW SHARED" NO-UNDO ims CLAIMDET
      TABLE: T-CLAIMRI T "NEW SHARED" NO-UNDO ims CLAIMRI
      TABLE: T-CLAIMS T "NEW SHARED" NO-UNDO ims CLAIMS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB COVER-BRW LL_StatusNotes MAIN-FRAME */
/* BROWSE-TAB MED-BRW COVER-BRW MAIN-FRAME */
/* BROWSE-TAB RI-BRW MED-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Ref IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       POLCOM.AB_Ref:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Share IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       POLCOM.AB_Share:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Claimants IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_ClaimDesc IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_ClaimTrn IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_CloseClaim IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Errors IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR BUTTON Bn_OpenPolicy IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_Recover IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_RIAction IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
ASSIGN 
       Bn_RIAction:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_RIRecords IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_SMA IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_StatusNotes IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_UnpaidPol IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_XGracia IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CLAIMS-FORM".

/* SETTINGS FOR BUTTON Btn_Reset IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Reset:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET CLAIMRI.CashLoss IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       CLAIMRI.CashLoss:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMRI.CashLossAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       CLAIMRI.CashLossAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMRI.CashLossDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL                                     */
ASSIGN 
       CLAIMRI.CashLossDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.CatastrophyNo IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CLAIMS.ClaimedAmt IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CLAIMS.ClaimLink IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CLAIMS.ClaimNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.ClaimSerNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CLAIMS.ClaimYear IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       COVER-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 4.

/* SETTINGS FOR TOGGLE-BOX CLAIMS.CriticalClaim IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN CLAIMS.DateDeclared IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CLAIMS.DateOccured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.DeclSigned IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN CLAIMS.Deductible IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CLAIMS.ExpertNotified IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.ExpertPIN IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-FORMAT                                               */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.ExpertReport IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET CLAIMRI.FacStatus IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       CLAIMRI.FacStatus:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.LastUpdate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_ActionLabel IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LC_ActionLabel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_AmtCur IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CashLossLabel IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LC_CashLossLabel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LC_ClaimStatus IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_Expert IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_FacLabel IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LC_FacLabel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_PolCur IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_User IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_WxoLLabel IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LC_WxoLLabel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_XGUser IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ClaimEval IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ClaimPaid IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FeesEval IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FeesPaid IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_OSClaims IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_OSFees IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_OSRecovery IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_RecoveryAmt IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_RecoveryEval IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.LegalAction IN FRAME MAIN-FRAME
   2 6 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN CLAIMS.LegalFileRef IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT EXP-HELP                            */
/* SETTINGS FOR FILL-IN CLAIMS.Liability IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX LL_Claimants IN FRAME MAIN-FRAME
   1 6                                                                  */
/* SETTINGS FOR TOGGLE-BOX LL_ClaimDesc IN FRAME MAIN-FRAME
   1 6                                                                  */
/* SETTINGS FOR TOGGLE-BOX LL_RecoveryData IN FRAME MAIN-FRAME
   1 6                                                                  */
/* SETTINGS FOR TOGGLE-BOX LL_StatusNotes IN FRAME MAIN-FRAME
   1 6                                                                  */
/* SETTINGS FOR FILL-IN CLAIMRI.LossAdvDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL                                     */
ASSIGN 
       CLAIMRI.LossAdvDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX CLAIMRI.LossAdvice IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       CLAIMRI.LossAdvice:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE MED-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MED-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
       MED-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3.

/* SETTINGS FOR TOGGLE-BOX POLCOM.OldSystem IN FRAME MAIN-FRAME
   1 6                                                                  */
/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CLAIMS.PIN IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.Pol_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CLAIMS.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE RECT-75 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-79 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-84 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-85 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-86 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-RI IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN CLAIMS.ReviewDate IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR BROWSE RI-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RI-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
       RI-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 4.

/* SETTINGS FOR RADIO-SET CLAIMRI.RIAction IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       CLAIMRI.RIAction:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.SMA_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RADIO-SET CLAIMS.Src_of_Bus IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN CLAIMS.Sub_Journal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.ToReview IN FRAME MAIN-FRAME
   2 6 EXP-LABEL                                                        */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.VoidClaim IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       CLAIMS.VoidClaim:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET CLAIMRI.WxoLoss IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       CLAIMRI.WxoLoss:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMRI.WxoLossAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       CLAIMRI.WxoLossAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMRI.WxoLossDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL                                     */
ASSIGN 
       CLAIMRI.WxoLossDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMRI.WxoLRecovery IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       CLAIMRI.WxoLRecovery:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX CLAIMS.XGracia IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVER-BRW
/* Query rebuild information for BROWSE COVER-BRW
     _TblList          = "ims.CLAIMRI,ims.COVERAGE WHERE ims.CLAIMRI ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ","
     _Where[1]         = "ims.CLAIMRI.ClaimSerNo = LI_ClaimSerNo
 AND ims.CLAIMRI.RecType = ""1"""
     _JoinCode[2]      = "ims.COVERAGE.Cover = CLAIMRI.CoverClass"
     _FldNameList[1]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Coverage Description" "X(32)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMRI.SumInsured
"CLAIMRI.SumInsured" ? ? "decimal" 15 3 ? 3 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CLAIMRI.ClaimedAmt
"CLAIMRI.ClaimedAmt" "Claimed Amount" "->>>,>>>,>>>,>>9.99<" "decimal" 15 0 ? 0 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CLAIMRI.Deductible
"CLAIMRI.Deductible" " Deductible Amt." "->>>,>>>,>>9.99<" "decimal" 15 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CLAIMRI.ClaimEval
"CLAIMRI.ClaimEval" "Claim Evaluation" "->>>,>>>,>>>,>>9.99<" "decimal" ? 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CLAIMRI.ClaimPaid
"CLAIMRI.ClaimPaid" "Claim Paid" "->>>,>>>,>>>,>>9.99<" "decimal" ? 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid" "O/s Claim Amount" "->>>,>>>,>>>,>>9.99<" ? ? 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CLAIMRI.RecovEval
"CLAIMRI.RecovEval" "Recovery Eval." "->>>,>>>,>>>,>>9.99<" "decimal" ? 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.CLAIMRI.Recovered
"CLAIMRI.Recovered" "Recovered Amt." "->>>,>>>,>>>,>>9.99<" "decimal" ? 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"CLAIMRI.RecovEval - CLAIMRI.Recovered" "O/s Recovery" "->>>,>>>,>>>,>>9.99<" ? ? 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.CLAIMRI.FeesEval
"CLAIMRI.FeesEval" "Fees Evaluation" "->>>,>>>,>>>,>>9.99<" "decimal" ? 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > ims.CLAIMRI.FeesPaid
"CLAIMRI.FeesPaid" "Total Paid Fees" "->>>,>>>,>>>,>>9.99<" "decimal" ? 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > "_<CALC>"
"CLAIMRI.FeesEval - CLAIMRI.FeesPaid" "O/s Fees Amount" "->>>,>>>,>>>,>>9.99<" ? ? 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MED-BRW
/* Query rebuild information for BROWSE MED-BRW
     _TblList          = "ims.CLAIMRI,ims.CODES WHERE ims.CLAIMRI ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ","
     _Where[1]         = "ims.CLAIMRI.ClaimSerNo = LI_ClaimSerNo
 AND ims.CLAIMRI.RecType = ""3"""
     _JoinCode[2]      = "ims.CODES.Tbl_Name = ""_MED-CLAIM""
  AND ims.CODES.Code = CLAIMRI.CoverClass"
     _FldNameList[1]   > "_<CALC>"
"CODES.Eng_Full" "Claim Item" "X(48)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMRI.ClaimedAmt
"CLAIMRI.ClaimedAmt" "Claimed Amount" "->>>,>>>,>>>,>>9.99<" "decimal" 15 0 ? 0 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"CLAIMRI.Deductible + CLAIMRI.SumInsured" " Deductible Amt." "->>>,>>>,>>9.99<" ? 15 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CLAIMRI.ClaimEval
"CLAIMRI.ClaimEval" "Claim Evaluation" "->>>,>>>,>>>,>>9.99<" "decimal" 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CLAIMRI.ClaimPaid
"CLAIMRI.ClaimPaid" "Claim Paid" "->>>,>>>,>>>,>>9.99<" "decimal" 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid" "O/s Claim Amount" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.CLAIMRI.RecovEval
"CLAIMRI.RecovEval" "Recovery Eval." "->>>,>>>,>>>,>>9.99<" "decimal" 15 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CLAIMRI.Recovered
"CLAIMRI.Recovered" "Recovered Amt." "->>>,>>>,>>>,>>9.99<" "decimal" 15 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"CLAIMRI.RecovEval - CLAIMRI.Recovered" "O/s Recovery" "->>>,>>>,>>>,>>9.99<" ? 15 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.CLAIMRI.FeesEval
"CLAIMRI.FeesEval" "Fees Evaluation" "->>>,>>>,>>>,>>9.99<" "decimal" 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.CLAIMRI.FeesPaid
"CLAIMRI.FeesPaid" "Total Paid Fees" "->>>,>>>,>>>,>>9.99<" "decimal" 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > "_<CALC>"
"CLAIMRI.FeesEval - CLAIMRI.FeesPaid" "O/s Fees Amount" "->>>,>>>,>>>,>>9.99<" ? 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MED-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RI-BRW
/* Query rebuild information for BROWSE RI-BRW
     _TblList          = "ims.CLAIMRI,ims.CLOFBUS WHERE ims.CLAIMRI ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ","
     _Where[1]         = "ims.CLAIMRI.ClaimSerNo = LI_ClaimSerNo
 AND ims.CLAIMRI.RecType = ""1"""
     _JoinCode[2]      = "ims.CLOFBUS.Class_Code = CLAIMRI.CoverClass"
     _FldNameList[1]   > "_<CALC>"
"CLAIMRI.CoverClass +  ""-""  + String(CLAIMRI.Path_Seq,""999"") + "" - ""  + CLOFBUS.Class_Desc" "R/I Path" "X(32)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMRI.SumInsured
"CLAIMRI.SumInsured" ? ? "decimal" 15 3 ? 3 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CLAIMRI.ClaimedAmt
"CLAIMRI.ClaimedAmt" "Claimed Amount" "->>>,>>>,>>>,>>9.99<" "decimal" 15 0 ? 0 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CLAIMRI.Deductible
"CLAIMRI.Deductible" " Deductible Amt." "->>>,>>>,>>9.99<" "decimal" 15 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CLAIMRI.ClaimEval
"CLAIMRI.ClaimEval" "Claim Evaluation" "->>>,>>>,>>>,>>9.99<" "decimal" 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CLAIMRI.ClaimPaid
"CLAIMRI.ClaimPaid" "Claim Paid" "->>>,>>>,>>>,>>9.99<" "decimal" 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid" "O/s Claim Amount" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CLAIMRI.RecovEval
"CLAIMRI.RecovEval" "Recovery Eval." "->>>,>>>,>>>,>>9.99<" "decimal" 15 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.CLAIMRI.Recovered
"CLAIMRI.Recovered" "Recovered Amt." "->>>,>>>,>>>,>>9.99<" "decimal" 15 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"CLAIMRI.RecovEval - CLAIMRI.Recovered" "O/s Recovery" "->>>,>>>,>>>,>>9.99<" ? 15 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.CLAIMRI.FeesEval
"CLAIMRI.FeesEval" "Fees Evaluation" "->>>,>>>,>>>,>>9.99<" "decimal" 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > ims.CLAIMRI.FeesPaid
"CLAIMRI.FeesPaid" "Total Paid Fees" "->>>,>>>,>>>,>>9.99<" "decimal" 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > "_<CALC>"
"CLAIMRI.FeesEval - CLAIMRI.FeesPaid" "O/s Fees Amount" "->>>,>>>,>>>,>>9.99<" ? 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE RI-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Claim Record */
DO:
   IF LC_Action <> "Edit" THEN RETURN NO-APPLY.
   FIND T-CLAIMS WHERE T-CLAIMS.ClaimSerNo = 0.
   BUFFER-COPY T-CLAIMS
            TO   CLAIMS
        ASSIGN CLAIMS.ClaimSerNo = LI_ClaimSerNo
               CLAIMS.Product    = LC_ProductSaved.        
   RUN SetFrame.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Claim Record */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.AB_Ref
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.AB_Ref MAIN-FRAME
ON LEAVE OF POLCOM.AB_Ref IN FRAME MAIN-FRAME /* Ref */
DO:
   DISPLAY POLCOM.AB_Ref
      WITH FRAME MAIN-FRAME.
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


&Scoped-define SELF-NAME Bn_Claimed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Claimed MAIN-FRAME
ON CHOOSE OF Bn_Claimed IN FRAME MAIN-FRAME /* Claimed Amount */
DO:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no.
   IF PRODUCT.Category = "H" THEN DO:
      LC_Program = GetProgram("insur\claims\ClaimMed.w", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER CLAIMS, LC_PolCy, PC_Action, LL_GrpOldNoData).
   END.
   ELSE DO:
      LC_Program = GetProgram("insur\claims\ClaimAmt.w", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER CLAIMS, LC_PolCy, LL_GrpOldNoData).
   END.
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes
          LC_View = (IF LC_View = "2" THEN "1" ELSE LC_View).
   DISPLAY LC_View
           CLAIMS.ClaimedAmt 
           CLAIMS.Deductible
      WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
   APPLY "VALUE-CHANGED" TO LC_View.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ClaimTrn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ClaimTrn MAIN-FRAME
ON CHOOSE OF Bn_ClaimTrn IN FRAME MAIN-FRAME /* Transactions */
DO:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
          LC_Program = GetProgram("insur\claims\ClaimTrn.w", GL_Develop).
   RUN VALUE(LC_Program) (PC_Action, CLAIMS.ClaimSerNo).
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
   RUN SetFrame.
   ASSIGN LC_View = (IF LC_View = "2" THEN "1" ELSE LC_View).
          LC_ClaimStatus = CLAIMS.ClaimStatus.
   DISPLAY LC_View
           CLAIMS.ClaimedAmt 
           CLAIMS.Deductible
           LD_ClaimEval     LD_ClaimPaid    LD_OSClaims 
           LD_FeesEval      LD_FeesPaid     LD_OSFees 
           LD_RecoveryEval  LD_RecoveryAmt  LD_OSRecovery 
           LC_ClaimStatus
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO LC_View.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CloseClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CloseClaim MAIN-FRAME
ON CHOOSE OF Bn_CloseClaim IN FRAME MAIN-FRAME /* Close Claim */
DO:
   RUN CheckClaimClose.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN CloseClaim. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Errors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Errors MAIN-FRAME
ON CHOOSE OF Bn_Errors IN FRAME MAIN-FRAME /* Show Errors */
DO:
  RUN ProcessObject ("E").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_OpenPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_OpenPolicy MAIN-FRAME
ON CHOOSE OF Bn_OpenPolicy IN FRAME MAIN-FRAME /* Open Policy */
DO:
    RUN OpenPolicy.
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


&Scoped-define SELF-NAME Bn_RIAction
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RIAction MAIN-FRAME
ON CHOOSE OF Bn_RIAction IN FRAME MAIN-FRAME /* Follow-up */
DO:
   RUN RIActions.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_RIRecords
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RIRecords MAIN-FRAME
ON CHOOSE OF Bn_RIRecords IN FRAME MAIN-FRAME /* Reinsurance */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN insur\Ricsspol.w (POLCOM.Pol_SerNo, ?).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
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


&Scoped-define SELF-NAME Bn_UnpaidPol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UnpaidPol MAIN-FRAME
ON CHOOSE OF Bn_UnpaidPol IN FRAME MAIN-FRAME /* Policy Unpaid */
DO:
   RUN PolicyUnpaid.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_XGracia
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_XGracia MAIN-FRAME
ON CHOOSE OF Bn_XGracia IN FRAME MAIN-FRAME /* X-Gracia */
DO:
   RUN EX-Gracia.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Close MAIN-FRAME
ON CHOOSE OF Btn_Close IN FRAME MAIN-FRAME /* Close */
DO:
   IF LC_Action = "Edit" THEN
      APPLY "END-ERROR" TO FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Edit MAIN-FRAME
ON CHOOSE OF Btn_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN LockClaimRecord.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

   DISABLE Bn_Claimants Bn_ClaimDesc Bn_ClaimTrn Bn_CloseClaim Bn_OpenPolicy 
           Bn_Recover Bn_RIRecords Bn_SMA Bn_StatusNotes Bn_UnpaidPol 
           Btn_Edit Btn_Help Btn_Print Btn_Reset Bn_Claimed Bn_Errors 
           Bn_XGracia COVER-BRW
      WITH FRAME MAIN-FRAME.
   ASSIGN LC_Action = "Edit"
          LD_Work   = LD_ClaimPaid + LD_FeesPaid + LD_RecoveryAmt
          LD_OldOccuredDate = CLAIMS.DateOccured.
   FIND T-CLAIMS WHERE T-CLAIMS.ClaimSerNo = 0.
   BUFFER-COPY   CLAIMS
            TO T-CLAIMS
        ASSIGN T-CLAIMS.ClaimSerNo = 0
               T-CLAIMS.Product    = "___".
   
   DISABLE CLAIMS.ExpertReport
      WITH FRAME MAIN-FRAME.
   LL_Work = (LC_ClaimStatus = "1") AND 
             ((LD_OSClaims + LD_OSFees + LD_OSRecovery) = 0).
   ENABLE  CLAIMS.CatastrophyNo     
           CLAIMS.DateOccured       WHEN LL_Work OR GL_Develop
           CLAIMS.DateDeclared      WHEN 1 = 2
           CLAIMS.DeclSigned        WHEN NOT LL_Medical
           CLAIMS.CriticalClaim     
           CLAIMS.ClaimLink         WHEN 1 = 2
           CLAIMS.ExpertPIN         
           CLAIMS.ExpertNotified    WHEN CLAIMS.ExpertPIN > 0
           CLAIMS.ExpertReport      WHEN CLAIMS.ExpertPIN > 0
           CLAIMS.LegalAction 
           CLAIMS.LegalFileRef      WHEN CLAIMS.LegalAction
           CLAIMS.Liability         WHEN NOT LL_Medical
           CLAIMS.ToReview
           CLAIMS.ReviewDate        WHEN CLAIMS.ToReview
           Btn_Save
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO CLAIMS.CriticalClaim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintClaimForm.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Reset MAIN-FRAME
ON CHOOSE OF Btn_Reset IN FRAME MAIN-FRAME /* Reset */
DO:
   /* DISABLED - WE DON'T NEED IT
   LL_Work = no.
   MESSAGE "Sure you want to Undo All your Changes?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   FIND T-CLAIMS WHERE T-CLAIMS.ClaimSerNo = LI_ClaimSerNo NO-LOCK.
   BUFFER-COPY T-CLAIMS
            TO   CLAIMS.
   RUN SetFrame.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-FRAME
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN Validate.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN UpdateIndex.
   RUN SetFrame.
   ASSIGN LC_Action = "View".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMRI.CashLoss
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMRI.CashLoss MAIN-FRAME
ON VALUE-CHANGED OF CLAIMRI.CashLoss IN FRAME MAIN-FRAME /* Cash Loss */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.CriticalClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.CriticalClaim MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.CriticalClaim IN FRAME MAIN-FRAME /* Consider on Renewal */
DO:
   IF LC_Action <> "Edit" THEN DO:
      {incl\NoChgTB.i}
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.DateOccured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.DateOccured MAIN-FRAME
ON LEAVE OF CLAIMS.DateOccured IN FRAME MAIN-FRAME /* Claim Date */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LD_Date = (IF POLCOM.EndInception <> ?
                        THEN POLCOM.EndInception
                        ELSE POLCOM.Inception).          
   IF CLAIMS.DateOccured = ? OR
      ((CLAIMS.DateOccured < LD_Date OR
        CLAIMS.DateOccured >= POLCOM.Expiry) AND 
       NOT CLAIMS.XGracia) THEN DO:
      MESSAGE "Invalid Occurance Date - Valid Dates are:" SKIP(1)
              " - From:" STRING(LD_Date,"99/99/9999") SKIP
              " -   To:" STRING(POLCOM.Expiry,"99/99/9999") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN CheckSuspension.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   
   IF PRODUCT.Category = "H" THEN DO:
      IF ({&SELF-NAME} - TODAY) > 60 THEN DO:
         MESSAGE "Claim is more than 60 days from today!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      IF {&SELF-NAME} > CLAIMS.DateDeclared THEN DO:
         MESSAGE "Claim Occured After Declaration!" SKIP
                 "            How come?" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.DeclSigned
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.DeclSigned MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.DeclSigned IN FRAME MAIN-FRAME /* Declaration Signed */
DO:
   IF LC_Action <> "Edit" THEN DO:
      {incl\NoChgTB.i}
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ExpertPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ExpertPIN MAIN-FRAME
ON HELP OF CLAIMS.ExpertPIN IN FRAME MAIN-FRAME /* Expert */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  ASSIGN LC_RETURN = "".
  RUN help\Expert.w (no, PRODUCT.Br_Code, INPUT-OUTPUT LC_RETURN).
  IF LC_RETURN <> "" THEN DO:
     ASSIGN CLAIMS.ExpertPIN:SCREEN-VALUE = ENTRY(1, LC_RETURN).
  END.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ExpertPIN MAIN-FRAME
ON LEAVE OF CLAIMS.ExpertPIN IN FRAME MAIN-FRAME /* Expert */
DO:
 &SCOPED-DEFINE DESC-FIELD    LC_Expert
 &SCOPED-DEFINE DISPLAY-MSG   yes
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} = 0 THEN DO:
     ASSIGN LC_Expert = ""
            LC_Expert:SCREEN-VALUE = LC_Expert
            CLAIMS.ExpertReport = no
            CLAIMS.ExpertReport:SENSITIVE = no
            CLAIMS.ExpertReport:SCREEN-VALUE = "no"
            CLAIMS.ExpertNotified:SCREEN-VALUE = ?
            CLAIMS.ExpertNotified = ?
            CLAIMS.ExpertNotified:SENSITIVE = no.
     RETURN.
  END.

  FIND PERSONS WHERE PERSONS.PIN = {&SELF-NAME} NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN DO:
     ASSIGN LC_Expert = "*** Expert PIN NOT FOUND ***"
            LC_Expert:SCREEN-VALUE = LC_Expert.
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_Expert = {incl\FullName.i}
         LC_Expert:SCREEN-VALUE = LC_Expert.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "PIN Status Must Be NORMAL."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

  FIND EXPERT WHERE EXPERT.PIN     = CLAIMS.ExpertPIN
                AND EXPERT.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE EXPERT THEN DO:
     FIND FIRST EXPERT WHERE EXPERT.PIN = CLAIMS.ExpertPIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE EXPERT THEN DO:
        MESSAGE LC_Expert "is Not Declared as an Expert!"
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
     ELSE DO:
        MESSAGE LC_Expert "is Not Declared as Expert for this" SKIP
                "Product's Branch  -  This is just a WARNING."
           VIEW-AS ALERT-BOX WARNING.
     END.
  END.
  ASSIGN CLAIMS.ExpertNotified:SENSITIVE = yes
         CLAIMS.ExpertReport:SENSITIVE   = yes.
 &UNDEFINE      DESC-FIELD
 &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ExpertReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ExpertReport MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.ExpertReport IN FRAME MAIN-FRAME /* Claim Report */
DO:
   IF LC_Action <> "Edit" THEN DO:
      {incl\NoChgTB.i}
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMRI.FacStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMRI.FacStatus MAIN-FRAME
ON VALUE-CHANGED OF CLAIMRI.FacStatus IN FRAME MAIN-FRAME /* Facultative */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ClaimStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ClaimStatus MAIN-FRAME
ON VALUE-CHANGED OF LC_ClaimStatus IN FRAME MAIN-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_View MAIN-FRAME
ON VALUE-CHANGED OF LC_View IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   CASE LC_View:
        WHEN "1" THEN DO:
          ASSIGN COVER-BRW:VISIBLE = yes.
          HIDE MED-BRW RI-BRW {&LIST-4} IN FRAME MAIN-FRAME.
          RUN OpenQuery.
         END.
        WHEN "2" THEN DO:
          ASSIGN RI-BRW:VISIBLE   = yes
                 RI-BRW:SENSITIVE = yes
                 COVER-BRW:VISIBLE = no
                 Bn_RIRecords:SENSITIVE = no
                 MED-BRW:VISIBLE = no.
          RUN OpenRIQuery.
          APPLY "VALUE-CHANGED" TO RI-BRW.
         END.
        WHEN "3" THEN DO:
          ASSIGN MED-BRW:VISIBLE = yes
                 MED-BRW:SENSITIVE = yes
                 Bn_RIRecords:SENSITIVE = no.
          HIDE COVER-BRW RI-BRW {&LIST-4} IN FRAME MAIN-FRAME.
          RUN OpenMedQuery.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.LegalAction
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.LegalAction MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.LegalAction IN FRAME MAIN-FRAME /* Legal Action Ref: */
DO:
   IF LC_Action <> "Edit" THEN DO:
      {incl\NoChgTB.i}
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      ASSIGN CLAIMS.LegalFileRef:SENSITIVE = yes.
   ELSE
      ASSIGN CLAIMS.LegalFileRef:SENSITIVE = no
             CLAIMS.LegalFileRef:SCREEN-VALUE = ""
             CLAIMS.LegalFileRef = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.Liability
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.Liability MAIN-FRAME
ON LEAVE OF CLAIMS.Liability IN FRAME MAIN-FRAME /* O/Liability */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 100 THEN DO:
      MESSAGE "How Come? Maximum Liability is 100%" SKIP
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Cur MAIN-FRAME
ON VALUE-CHANGED OF LI_Cur IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Cur
          LC_AmtCur = ENTRY(LI_Cur, LC_CYList)
          LC_AmtCur:SCREEN-VALUE = LC_AmtCur.
   RUN SetAmounts.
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


&Scoped-define SELF-NAME LL_RecoveryData
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_RecoveryData MAIN-FRAME
ON VALUE-CHANGED OF LL_RecoveryData IN FRAME MAIN-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_RIStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_RIStatus MAIN-FRAME
ON VALUE-CHANGED OF LL_RIStatus IN FRAME MAIN-FRAME /* on SNA a/c */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_StatusNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_StatusNotes MAIN-FRAME
ON VALUE-CHANGED OF LL_StatusNotes IN FRAME MAIN-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMRI.LossAdvice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMRI.LossAdvice MAIN-FRAME
ON VALUE-CHANGED OF CLAIMRI.LossAdvice IN FRAME MAIN-FRAME /* Loss Advice */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME MAIN-FRAME /* Old System */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RI-BRW
&Scoped-define SELF-NAME RI-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RI-BRW MAIN-FRAME
ON ENTRY OF RI-BRW IN FRAME MAIN-FRAME
DO:
    {incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RI-BRW MAIN-FRAME
ON VALUE-CHANGED OF RI-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLAIMRI THEN DO:
      DISPLAY {&LIST-4} WITH FRAME MAIN-FRAME.
      IF CLAIMRI.WxoLossAmt > 0 THEN DO:
         IF CLAIMRI.WxoLossAmt = CLAIMRI.WxoLRecovery THEN
            CLAIMRI.WxoLossDate:TOOLTIP = "Date X/L Received".
         ELSE
            CLAIMRI.WxoLossDate:TOOLTIP = (IF CLAIMRI.WxoLossDate = ?
                                              THEN "X/L Not yet Claimed"
                                              ELSE "Date X/L Claimed").
         DISPLAY CLAIMRI.WxoLoss CLAIMRI.WxoLossAmt CLAIMRI.WxoLossDate 
                 CLAIMRI.WxoLRecovery WITH FRAME MAIN-FRAME.
         ENABLE CLAIMRI.WxoLoss WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE CLAIMRI.WxoLoss CLAIMRI.WxoLossAmt CLAIMRI.WxoLossDate 
              CLAIMRI.WxoLRecovery IN FRAME MAIN-FRAME.
      END.
      IF CLAIMRI.RIAction > "1" OR
         POLCOM.Fac_Share > 0 THEN DO:
         DISPLAY Bn_RIAction WITH FRAME MAIN-FRAME.
         ENABLE  Bn_RIAction WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE Bn_RIAction IN FRAME MAIN-FRAME.
      END.
      ASSIGN Bn_RIRecords:SENSITIVE = yes
             CLAIMRI.CashLoss:SENSITIVE = yes
             CLAIMRI.LossAdvice:SENSITIVE = yes
             CLAIMRI.RIAction:SENSITIVE = yes
             CLAIMRI.FacStatus:SENSITIVE = yes.
   END.
   ELSE DO:
      HIDE {&LIST-4} CLAIMRI.WxoLoss CLAIMRI.WxoLossAmt CLAIMRI.WxoLossDate 
              CLAIMRI.WxoLRecovery Bn_RIAction IN FRAME MAIN-FRAME.
      ASSIGN Bn_RIRecords:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMRI.RIAction
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMRI.RIAction MAIN-FRAME
ON VALUE-CHANGED OF CLAIMRI.RIAction IN FRAME MAIN-FRAME /* Action */
DO:
  {incl\NoChgRB.i}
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
ON VALUE-CHANGED OF CLAIMS.ToReview IN FRAME MAIN-FRAME /* Remind me to Review on: */
DO:
   IF LC_Action <> "Edit" THEN DO:
      {incl\NoChgTB.i}
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      ASSIGN CLAIMS.ReviewDate:SENSITIVE = yes.
   ELSE
      ASSIGN CLAIMS.ReviewDate:SENSITIVE = no
             CLAIMS.ReviewDate:SCREEN-VALUE = ?
             CLAIMS.ReviewDate = ?.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.VoidClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.VoidClaim MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.VoidClaim IN FRAME MAIN-FRAME /* Void Claim No */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMRI.WxoLoss
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMRI.WxoLoss MAIN-FRAME
ON VALUE-CHANGED OF CLAIMRI.WxoLoss IN FRAME MAIN-FRAME /* W.X/Loss */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.XGracia
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.XGracia MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.XGracia IN FRAME MAIN-FRAME /* X/G */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND CLAIMS WHERE CLAIMS.ClaimSerNo = PI_ClaimSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CLAIMS THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetTables.
   RUN enable_UI.
   RUN SetFrame.
   IF LC_View = "3" THEN DO:
      ASSIGN LC_View:SCREEN-VALUE = "3".
      APPLY "VALUE-CHANGED" TO LC_View.
   END.
   WAIT-FOR CHOOSE OF Btn_Close IN FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckClaimClose MAIN-FRAME 
PROCEDURE CheckClaimClose :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_UnpaidKey        AS CHAR NO-UNDO.
DEF VAR LI_UnpaidSerial     AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH CLAIMDET WHERE CLAIMDET.CLaimSerNo = CLAIMS.ClaimSerNo
                       AND CLAIMDET.RecType > "1" NO-LOCK:

       CASE CLAIMDET.RecType:
            WHEN "2" OR WHEN "3" THEN LC_UnpaidKey = "PCF#".
            WHEN "4" THEN LC_UnpaidKey = (IF POLCOM.Src_of_Bus = "0" THEN "CPD#" ELSE "CPA#").
            WHEN "5" THEN LC_UnpaidKey = (IF POLCOM.Src_of_Bus = "0" THEN "CRD#" ELSE "CRA#").
       END CASE.
        
       IF CLAIMDET.CancelSerial = 0 THEN
          ASSIGN LI_UnpaidSerial = CLAIMDET.ClaimSerial.
       ELSE
          ASSIGN LI_UnpaidSerial = (IF CLAIMDET.Cancelled  
                                       THEN CLAIMDET.ClaimSerial
                                       ELSE CLAIMDET.CancelSerial).
        
       FIND UNPAID WHERE UNPAID.ReferCode = LC_UnpaidKey
                     AND UNPAID.SerialNo  = LI_UnpaidSerial NO-LOCK NO-ERROR.
       IF NOT AVAILABLE UNPAID THEN DO:
          MESSAGE "Claim Unpaid Record" LC_UnpaidKey LI_UnpaidSerial "Not Found!" SKIP(1)
                  "            Claim Cannot be Closed." SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
       IF UNPAID.Prm_Status = "U" OR
          UNPAID.Prm_Status = "W" THEN DO:
          MESSAGE "Claim has Outstanding Settlement Records," SKIP(1)
                  "        Claim Cannot be Closed." SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckSuspension MAIN-FRAME 
PROCEDURE CheckSuspension :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_SusFrom  AS DATE  NO-UNDO.
DEF VAR LD_SusTo    AS DATE  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF NOT LL_SuspendPol THEN RETURN "".
   FOR EACH POLEND WHERE POLEND.Pol_SerNo = CLAIMS.Pol_SerNo 
                     AND POLEND.Sub_SerNo > 0 
                     AND ENTRY(1,POLEND.EndType) = "SUS" NO-LOCK:
       ASSIGN LD_SusFrom = DATE(ENTRY(2,POLEND.EndType))
              LD_SusTo   = DATE(ENTRY(3,POLEND.EndType)).
       IF CLAIMS.DateOccured >= LD_SusFrom AND
          CLAIMS.DateOccured <  LD_SusTo THEN DO:
          IF CLAIMS.XGracia THEN DO:
             MESSAGE "Claim Occured During Policy Suspension Period:" SKIP
                     "   From:" STRING(LD_SusFrom,"99/99/9999")
                     "To:"   STRING(LD_SusTo,"99/99/9999") SKIP(1)
                     "    CLAIM SHOULD NOT BE COVERED." SKIP(1)
                     "BUT IT'S ACCEPTED ON X/GRACIA BASIS." SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
             RETURN "".
          END.
          MESSAGE "Claim Occured During Policy Suspension Period:" SKIP
                  "   From:" STRING(LD_SusFrom,"99/99/9999")
                  "To:"   STRING(LD_SusTo,"99/99/9999") SKIP(1)
                  "       CLAIM WILL NOT BE COVERED," SKIP(1)
                  "UNLESS YOU ACCEPT IT ON X/GRACIA BASIS." SKIP(1)
             VIEW-AS ALERT-BOX WARNING.
          RETURN "ERROR".
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseClaim MAIN-FRAME 
PROCEDURE CloseClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  LL_Work = no.
  IF CLAIMS.ClaimEval[1] = 0 AND
     CLAIMS.FeesEval[1]  = 0 AND
     CLAIMS.RecoveryEval[1] = 0 THEN DO:
     MESSAGE "Closing the Claim with ZERO Claim Evaluations" SKIP
             "   means that you are REJECTING the Claim!" SKIP(1)
             "           Sure you want to do so?" SKIP(1)
             "Note: In case it is a VOID Claim, Please use the"
             "         Flag as Void Function to Flag it as such." SKIP(1) 
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm"
      UPDATE LL_Work.
  END.
  ELSE DO:
     MESSAGE "Closing the Claim Supposes that you have:" SKIP(1)
             "- Irrevocable and Signed Settlement"  SKIP 
             "  Documents from  A L L  CLAIMANTS." SKIP(1)
             "  Sure you want to Close the Claim?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm"
      UPDATE LL_Work.
  END.
  IF NOT LL_Work THEN RETURN "".
  FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF NOT AVAILABLE CLAIMS THEN DO:
     MESSAGE "Claim Record Locked by Another User" SKIP
             "      Please try sometimes later."
        VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
  END.
  ASSIGN CLAIMS.ClaimStatus = "3"
         CLAIMS.StatusDate  = TODAY
         CLAIMS.User_No     = GI_UserNo
         CLAIMS.LastUpdate  = TODAY
         CLAIMS.ToReview    = no
         CLAIMS.ReviewDate  = ?
         PC_Action          = "View"
         LC_MsgLog = "CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
                         STRING(CLAIMS.ClaimYear,"9999") + "/" +
                         TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " - CLOSED.".
  RUN SysLog IN DQ-LIB1 (LC_MsgLog).
  RUN DBSysLog IN DQ-LIB1 ("CLM","Closed Claim",5,LC_MsgLog).  
  RUN UpdateIndex.
  RUN UpdateMedIndex.
  FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
  RUN SetFrame.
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
  DISPLAY LC_Insured LC_Expert LC_PolCur LI_Cur LC_ClaimStatus LL_ClaimDesc 
          LC_AmtCur LL_Claimants LC_View LL_RecoveryData LL_StatusNotes 
          LL_RIStatus LD_ClaimEval LD_ClaimPaid LD_OSClaims LD_FeesEval 
          LD_FeesPaid LD_OSFees LD_RecoveryEval LD_RecoveryAmt LD_OSRecovery 
          LC_User LC_XGUser 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.Product CLAIMS.Policy_No CLAIMS.Sub_Journal CLAIMS.ClaimYear 
          CLAIMS.ClaimNo CLAIMS.PIN CLAIMS.CatastrophyNo CLAIMS.ClaimSerNo 
          CLAIMS.DateOccured CLAIMS.CriticalClaim CLAIMS.Pol_SerNo 
          CLAIMS.DateDeclared CLAIMS.DeclSigned CLAIMS.SMA_No CLAIMS.ClaimLink 
          CLAIMS.ExpertPIN CLAIMS.Src_of_Bus CLAIMS.ExpertNotified 
          CLAIMS.ExpertReport CLAIMS.LegalAction CLAIMS.LegalFileRef 
          CLAIMS.Liability CLAIMS.ToReview CLAIMS.ReviewDate CLAIMS.XGracia 
          CLAIMS.ClaimedAmt CLAIMS.Deductible CLAIMS.LastUpdate 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.PIN POLCOM.PolicyName POLCOM.Inception POLCOM.Endors_No 
          POLCOM.Expiry POLCOM.EndInception POLCOM.OldSystem POLCOM.Fac_Share 
      WITH FRAME MAIN-FRAME.
  ENABLE CLAIMS.CriticalClaim CLAIMS.DeclSigned CLAIMS.Src_of_Bus 
         CLAIMS.ExpertReport CLAIMS.LegalAction Btn_Edit Btn_Save Btn_Print 
         Btn_Help Btn_Close POLCOM.OldSystem Bn_OpenPolicy Bn_UnpaidPol 
         Bn_Claimed Bn_SMA LI_Cur LC_ClaimStatus Bn_ClaimTrn LL_ClaimDesc 
         Bn_ClaimDesc Bn_RIRecords Bn_Claimants LL_Claimants LC_View Bn_Recover 
         LL_RecoveryData Bn_StatusNotes LL_StatusNotes COVER-BRW 
         CLAIMS.ToReview CLAIMS.XGracia LL_RIStatus 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EX-Gracia MAIN-FRAME 
PROCEDURE EX-Gracia :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_XAction AS CHAR NO-UNDO.
DEF VAR LC_Assist  AS CHAR NO-UNDO.

XGRACIA-FLIP:
DO TRANSACTION 
   ON ERROR  UNDO XGRACIA-FLIP, RETURN "ERROR"
   ON ENDKEY UNDO XGRACIA-FLIP, RETURN "ERROR"
   ON QUIT   UNDO XGRACIA-FLIP, RETURN "ERROR"
   ON STOP   UNDO XGRACIA-FLIP, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   IF CLAIMS.ClaimPaid[1]   <> 0 OR
      CLAIMS.RecoveryAmt[1] <> 0 OR 
      CLAIMS.XFeesPaid[1]   <> 0 OR 
      CLAIMS.LFeesPaid[1]   <> 0 THEN DO:
      MESSAGE "Payments/Recovery have already been made on this Claim" SKIP(1)
              "EX-Gracia Status Cannot be Removed anymore."  SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.

   ASSIGN LC_XAction = "1".
          LC_Assist = "Accepting Claim as Ex-Gracia may be done either on the TREATY Account, meaning that the Reinsurers will PAY, or on your OWN Account and Reinsurers will NOT PAY." +
                      chr(10) + chr(10) + "     What is it going to be?".
   IF CLAIMS.XGracia THEN DO:
      ASSIGN LC_Work = "Do Nothing - I've changed my mind,DELETE Claim Ex-Gracia Acceptance,ACCEPT Claim as Ex-Gracia on " + CAPS(GC_CoDir) + " Account,ACCEPT Claim as Ex-Gracia on TREATY Account|1,2,3,4".
   END.
   ELSE DO:
      ASSIGN LC_Work = "Do Nothing - I've changed my mind,ACCEPT Claim as Ex-Gracia on TREATY Account,ACCEPT Claim as Ex-Gracia on " + CAPS(GC_CoDir) + " Account|1,2,3".
   END.
   RUN util\InpRadio.w ("23", "Select X-Gracia Action...",
                        LC_Work,
                        LC_Assist,
                        INPUT-OUTPUT LC_XAction,
                        INPUT-OUTPUT LL_Work).
   IF LL_Work OR LC_XAction = "1" THEN RETURN NO-APPLY.
   LL_NoRI = (LC_XAction = "3").
   
   FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CLAIMS THEN DO:
      MESSAGE "Claim Record Locked by Another User" SKIP
              "      Please try sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ASSIGN CLAIMS.XGracia = (IF CLAIMS.XGracia AND LC_XAction = "2" THEN no ELSE yes)
          LC_MsgLog      = "CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
                           STRING(CLAIMS.ClaimYear,"9999") + "/" +
                           TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " - EX-GRACIA: " +
                           STRING(CLAIMS.XGracia,"APPLIED/DELETED").
   IF CLAIMS.XGracia THEN DO:
      ASSIGN CLAIMS.XGUser = GI_UserNo
             LC_XGUser     = GC_UserID
             LC_MsgLog = LC_MsgLog + " " +
                         (IF LL_NoRI 
                             THEN "ON TREATY A/C - REINSURERS WILL NOT PAY."
                             ELSE "ON OWN A/C - REINSURERS WILL PAY.").
      IF LL_NoRI THEN DO:
         IF INDEX(CLAIMS.WordIdx, "NR#") = 0 THEN
            CLAIMS.WordIdx = CLAIMS.WordIdx + " NR#".
      END.
      ELSE DO:
         IF INDEX(CLAIMS.WordIdx, "NR#") > 0 THEN
            CLAIMS.WordIdx = REPLACE(CLAIMS.WordIdx, "NR#", "").
      END.
      LL_RIStatus = LL_NoRI.
   END.
   ELSE DO:
      IF INDEX(CLAIMS.WordIdx, "NR#") > 0 THEN
         CLAIMS.WordIdx = REPLACE(CLAIMS.WordIdx, "NR#", "").
      LL_RIStatus = no.
      RUN CheckSuspension.
      IF RETURN-VALUE <> "" THEN UNDO XGRACIA-FLIP, RETURN "ERROR".
   END.
   ASSIGN LL_RIStatus:TOOLTIP = "Reinsurers will " +
                                 STRING(LL_RIStatus,"NOT Pay/Pay").
   RUN SysLog IN DQ-LIB1 (LC_MsgLog).
   RUN DBSysLog IN DQ-LIB1 ("CLM","X/Gracia Claim",30,LC_MsgLog).
   DISPLAY CLAIMS.XGracia LC_XGUser LL_RIStatus WITH FRAME MAIN-FRAME.
   RUN UpdateIndex.
   FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockClaimRecord MAIN-FRAME 
PROCEDURE LockClaimRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF NOT AVAILABLE CLAIMS THEN DO:
     MESSAGE "Claim Record Locked by Another User" SKIP
             "      Please try sometimes later."
        VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
  END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenMedQuery MAIN-FRAME 
PROCEDURE OpenMedQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MED-BRW
          FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo
                             AND CLAIMRI.RecType = "3" NO-LOCK,
              EACH CODES   WHERE CODES.Tbl_Name = "_MED-CLAIM"
                             AND CODES.Code     = CLAIMRI.CoverClass NO-LOCK.
   DISPLAY MED-BRW
      WITH FRAME MAIN-FRAME.
   Bn_Errors:SENSITIVE = (CLAIMS.ClaimErrors <> "").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenPolicy MAIN-FRAME 
PROCEDURE OpenPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   IF NOT PRODUCT.Group_Pol OR
      (PRODUCT.Group_Pol AND
       LL_GrpOldNoData) THEN DO:
      ASSIGN LC_Program = GetProgram("insur\PolMain.w", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM, "View", ?).
   END.
   ELSE DO:
      ASSIGN LC_Program = GetProgram("insur\group\Groups.w", GL_Develop).
      RUN VALUE(LC_Program) (POLCOM.PIN).
   END.
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY COVER-BRW
          FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo
                             AND CLAIMRI.RecType = "1" NO-LOCK,
              EACH COVERAGE WHERE COVERAGE.Cover = CLAIMRI.CoverClass NO-LOCK.
   DISPLAY COVER-BRW
      WITH FRAME MAIN-FRAME.
   ASSIGN Bn_RIRecords:SENSITIVE = no
          Bn_Errors:SENSITIVE = (CLAIMS.ClaimErrors <> "").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenRIQuery MAIN-FRAME 
PROCEDURE OpenRIQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY RI-BRW
          FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo
                             AND CLAIMRI.RecType = "2" NO-LOCK,
              EACH CLOFBUS WHERE CLOFBUS.Class_Code = CLAIMRI.CoverClass NO-LOCK.
   DISPLAY RI-BRW
      WITH FRAME MAIN-FRAME.
   Bn_Errors:SENSITIVE = (CLAIMS.ClaimErrors <> "").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PolicyUnpaid MAIN-FRAME 
PROCEDURE PolicyUnpaid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN insur\UnpPol.w (POLCOM.Product, POLCOM.Policy_No, ?).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintClaimForm MAIN-FRAME 
PROCEDURE PrintClaimForm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Filter    AS CHAR  NO-UNDO.
DEF VAR LC_Report    AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Program = GetProgram("insur\claims\reports\Claims01.prl", GL_Develop)
           LC_Report  = "ClaimForm"
           LC_Filter  = "CLAIMS.ClaimSerNo = " + TRIM(STRING(CLAIMS.ClaimSerNo,">>>>>>>>9")).
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_Program SKIP
               " - Report:"  LC_Report 
               " - Filter:"  LC_Filter. 
    END.
    /* Call Report Engine Here */
    IF GL_NetWork THEN DO: 
       RUN util\R-Print.w (LC_Program,      /* Library Name */
                           LC_Report,       /* Report Name */
                           "Claim Advice...",
                           "O",           /* Override Filter */
                           LC_Filter,     /* Filter */
                           "",            /* Parameters */
                           0).            /* #Copies */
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
DEF VAR LL_Same                   AS LOG  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF PC_Action <> "View" THEN DO:
      FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CLAIMS THEN DO:
         MESSAGE "Claim Record Locked by Another User" SKIP
                 "      Please try sometimes later."
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
   END.
   LC_ActionCode = PC_Action.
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
                            LC_Editor = CLAIMS.StatusNotes
                            LC_ActionCode = (IF LL_Medical THEN "View" ELSE PC_Action)
                            LC_ActionCode = PC_Action.
       WHEN "E" THEN ASSIGN LC_Work = "Claim Errors"
                            LC_Editor = (IF CLAIMS.XGracia 
                                            THEN ("- EX-GRACIA Last Accepted by: " + LC_XGUser + "    ( " +
                                                  (IF LL_RIStatus THEN CAPS(LL_RIStatus:LABEL) ELSE "REINSURERS WILL PAY") + 
                                                  " )" + chr(10))
                                            ELSE "") +
                                        CLAIMS.ClaimErrors
                            LC_ActionCode = "View"
                            LL_Same = yes.
   END.
   RUN insur\claims\ClaimDsc.w (LC_ActionCode, LC_Work, 400,
                                INPUT-OUTPUT LC_Editor).
   IF PC_Action <> "View" THEN DO:
      CASE PC_Object:
            WHEN "2" THEN ASSIGN LL_Same = no
                                 CLAIMS.ClaimDesc   = LC_Editor.
            WHEN "3" THEN ASSIGN LL_Same = (CLAIMS.Claimants = LC_Editor)
                                 CLAIMS.Claimants   = LC_Editor.
            WHEN "4" THEN ASSIGN LL_Same = (CLAIMS.RecoverFrom = LC_Editor)
                                 CLAIMS.RecoverFrom = LC_Editor.
            WHEN "5" THEN ASSIGN LL_Same = (CLAIMS.StatusNotes = LC_Editor)
                                 CLAIMS.StatusNotes = LC_Editor.
      END.
      IF NOT LL_Same THEN DO:
         RUN SysLog IN DQ-LIB1 ("CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
                                STRING(CLAIMS.ClaimYear,"9999") + "/" +
                                TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " - " +
                                ENTRY(INTEGER(PC_Object), ",SMA Description,Claimant(s),Recover From,Status Notes") + " CHANGED.").
      END.
      ASSIGN LL_Claimants      = (CLAIMS.Claimants <> "")
             LL_ClaimDesc      = (CLAIMS.ClaimDesc <> "")
             LL_RecoveryData   = (CLAIMS.RecoverFrom <> "")
             LL_StatusNotes    = (CLAIMS.StatusNotes <> "").
      DISPLAY LL_Claimants LL_ClaimDesc LL_RecoveryData LL_StatusNotes
              CLAIMS.LastUpdate LC_User
         WITH FRAME MAIN-FRAME.
      RUN UpdateIndex.
      FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RIActions MAIN-FRAME 
PROCEDURE RIActions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /*
   RUN insur\claims\RIAction.w (BUFFER CLAIMS, BUFFER CLAIMRI).
   */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveClaimData MAIN-FRAME 
PROCEDURE SaveClaimData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_ProductSaved = CLAIMS.Product.
   CREATE T-CLAIMS.
   BUFFER-COPY   CLAIMS
            TO T-CLAIMS
        ASSIGN T-CLAIMS.ClaimSerNo = 0      /* Work Area */
               T-CLAIMS.Product    = "___".
   
   CREATE T-CLAIMS.                     /* Saved Record */
   BUFFER-COPY   CLAIMS
            TO T-CLAIMS.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAmounts MAIN-FRAME 
PROCEDURE SetAmounts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
   ASSIGN i = LI_Cur
          LD_ClaimEval    = CLAIMS.ClaimEval[i]
          LD_FeesEval     = CLAIMS.FeesEval [i]
          LD_RecoveryEval = CLAIMS.RecoveryEval[i]
          LD_ClaimPaid    = CLAIMS.ClaimPaid[i]
          LD_FeesPaid     = CLAIMS.LFeesPaid[i] + CLAIMS.XFeesPaid[i]
          LD_RecoveryAmt  = CLAIMS.RecoveryAmt[i]
          LD_OSClaims     = LD_ClaimEval    - LD_ClaimPaid
          LD_OSFees       = LD_FeesEval     - LD_FeesPaid
          LD_OSRecovery   = LD_RecoveryEval - LD_RecoveryAmt
          LC_ClaimStatus  = CLAIMS.ClaimStatus.
   DISPLAY LD_ClaimEval   LD_FeesEval   LD_RecoveryEval
           LD_ClaimPaid   LD_FeesPaid   LD_RecoveryAmt
           LD_OSClaims    LD_OSFees     LD_OSRecovery
           LC_ClaimStatus
      WITH FRAME MAIN-FRAME.
   
   IF PC_Action <> "View"   AND
      LI_Cur = 1            AND
      LD_OSClaims   = 0     AND
      LD_OSFees     = 0     AND
      LD_OSRecovery = 0     AND
      CLAIMS.ClaimedAmt > 0 AND
      (LD_ClaimEval > 0 OR
       CAN-FIND(FIRST CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                                 AND CLAIMDET.RecType = "1" NO-LOCK) ) THEN
      ASSIGN Bn_CloseClaim:SENSITIVE = yes.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN COVER-BRW:TOOLTIP   = "Claim Details /Coverage in " + LC_PolCy
          LC_Action           = "View"
          LC_ClaimStatus      = CLAIMS.ClaimStatus
          Bn_Errors:SENSITIVE = (CLAIMS.ClaimErrors <> "").
   ENABLE  Bn_Claimants Bn_ClaimDesc Bn_ClaimTrn Bn_OpenPolicy 
           Bn_Recover Bn_RIRecords Bn_SMA Bn_StatusNotes Bn_UnpaidPol 
           Btn_Close Btn_Help Btn_Print COVER-BRW
      WITH FRAME MAIN-FRAME.
   FIND CURRENT CLAIMS NO-LOCK NO-ERROR.

   IF POLCOM.Src_of_Bus = "1" THEN DO:
      DISPLAY POLCOM.AB_Ref POLCOM.AB_Share
         WITH FRAME MAIN-FRAME.
      ENABLE POLCOM.AB_Ref.
   END.
   IF POLCOM.Fac_Share > 0 THEN DO:
      CLAIMRI.FacStatus:REPLACE("Notify","","N/A") NO-ERROR.
   END.
   
   ASSIGN LL_Claimants      = (CLAIMS.Claimants <> "")
          LL_ClaimDesc      = (CLAIMS.ClaimDesc <> "")
          LL_RecoveryData   = (CLAIMS.RecoverFrom <> "")
          LL_StatusNotes    = (CLAIMS.StatusNotes <> "").
   IF LL_Medical THEN DO:
      LC_View:ENABLE("Claim Items").
      LC_View = "3".
   END.
   ELSE
      LC_View:DISABLE("Claim Items").
   DISPLAY {&LIST-1}
           {&LIST-2}
      WITH FRAME MAIN-FRAME.

   IF PC_Action = "View" THEN DO:
      ASSIGN Bn_CloseClaim:SENSITIVE = no
             Btn_Edit:SENSITIVE = no
             Btn_Reset:SENSITIVE = no
             Btn_Save:SENSITIVE = no
             Bn_Claimed:SENSITIVE = (PRODUCT.Category = "H") AND (CLAIMS.VoidClaim = no)
             Bn_ClaimTrn:SENSITIVE = (CLAIMS.VoidClaim = no)
             Bn_XGracia:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN Bn_CloseClaim:SENSITIVE = no
             Btn_Edit:SENSITIVE = yes
             Btn_Reset:SENSITIVE = yes
             Bn_Claimed:SENSITIVE = (CLAIMS.ClaimStatus < "3")
             Btn_Save:SENSITIVE = no
             Bn_XGracia:SENSITIVE = LL_XGracia AND (CLAIMS.ClaimStatus < "2").
      DISABLE {&LIST-2} CLAIMS.DateOccured
         WITH FRAME MAIN-FRAME.
      ENABLE COVER-BRW
         WITH FRAME MAIN-FRAME.
   END.
   
   RUN SetAmounts.
   RUN OpenQuery.
   ENABLE {&LIST-6}
     WITH FRAME MAIN-FRAME.
   IF CLAIMS.VoidClaim THEN DO:
      HIDE    CLAIMS.CatastrophyNo  IN FRAME MAIN-FRAME.
      DISPLAY CLAIMS.VoidClaim WITH FRAME MAIN-FRAME.
      ENABLE  CLAIMS.VoidClaim WITH FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-FRAME 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME
   ON ERROR UNDO, RETURN "ERROR":
   RUN lib\CanDoIt.p  ("CLAIMS", "EX-GRACIA", OUTPUT LL_XGracia).
   ASSIGN LI_ClaimSerNo = CLAIMS.ClaimSerNo
          Bn_XGracia:SENSITIVE = LL_XGracia AND (PC_Action <> "View")
          LL_SuspendPol = no
          LL_RIStatus = (INDEX(CLAIMS.WordIdx, "NR#") > 0)
          LL_RIStatus:LABEL   = "on " + CAPS(GC_CoDir) + " a/c"
          LL_RIStatus:TOOLTIP = "Reinsurers will " +
                                STRING(LL_RIStatus,"NOT Pay/Pay").
          
   FIND CODES WHERE CODES.Tbl_Name = "_NT-ENDORSEMENTS"
                AND CODES.Code     = "SUSPEND-POLICY" NO-LOCK NO-ERROR.
   IF AVAILABLE CODES AND
      LOOKUP(CLAIMS.Product, CODES.Eng_Full) > 0 THEN 
      LL_SuspendPol = yes.
   
   FIND POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK.
   RUN lib\GetPName.p (CLAIMS.PIN, no,      OUTPUT LC_Insured).
   IF CLAIMS.ExpertPIN > 0 THEN
      RUN lib\GetPName.p  (CLAIMS.ExpertPIN, no, OUTPUT LC_Expert).
   ELSE
      LC_Expert = "".
   RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
   ASSIGN LC_PolCur = ENTRY(1, LC_Work)
          LC_PolCy  = ENTRY(2, LC_Work)
          LC_CYList = LC_PolCur
          LC_AmtCur = LC_PolCur
          LL_GrpOldNoData = no.
   RUN lib\SysParam.p ("_SYSTEM.INI", "_GRP-OLD-NODATA", OUTPUT LC_Work).
    IF RETURN-VALUE = "" THEN 
       LL_GrpOldNoData = (LC_Work = "no").
   LL_GrpOldNoData = LL_GrpOldNoData AND POLCOM.OldSystem.
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   ASSIGN LC_CYList = LC_CYList + "," + ENTRY(1,LC_Work).
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK.
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
   ASSIGN LC_CYList = LC_CYList + "," + ENTRY(1,LC_Work).
   FIND USERS WHERE USERS.User_No = CLAIMS.User_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE USERS THEN 
      LC_User = "Unknown!".
   ELSE
      LC_User = USERS.User_Id.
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
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK.
   LL_Medical = (PRODUCT.Category = "H").
   RUN SaveClaimData.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateIndex MAIN-FRAME 
PROCEDURE UpdateIndex :
/*------------------------------------------------------------------------------
  Purpose: Update Word Index.
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
   ASSIGN CLAIMS.User_No    = GI_UserNo
          CLAIMS.LastUpdate = TODAY
          CLAIMS.WordIdx    = LC_Words.
   FIND USERS WHERE USERS.User_No = CLAIMS.User_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE USERS THEN 
      LC_User = "Unknown!".
   ELSE
      LC_User = USERS.User_Id.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateMedIndex MAIN-FRAME 
PROCEDURE UpdateMedIndex :
/*------------------------------------------------------------------------------
  Purpose: Used for Advanced Medical System Only
------------------------------------------------------------------------------*/
DEF VAR cEntry          AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   /****
   IF LL_Medical THEN DO:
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
   ***/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}
          LD_Date = CLAIMS.DateOccured.
   IF CLAIMS.ToReview AND
      (CLAIMS.ReviewDate = ? OR
       CLAIMS.ReviewDate:SCREEN-VALUE = "" OR
       CLAIMS.ReviewDate:SCREEN-VALUE = "  /  /" OR
       CLAIMS.ReviewDate <= TODAY) THEN DO: 
       MESSAGE "Invalid Claim Review Date!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       APPLY "ENTRY" TO CLAIMS.ReviewDate.
       RETURN "ERROR".
   END.
   IF CLAIMS.CatastrophyNo > 0 THEN DO:
      FIND KTASTROF WHERE KTASTROF.CatastrophyNo = CLAIMS.CatastrophyNo 
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE KTASTROF THEN DO:
         MESSAGE "Invalid Catastrophy no!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO CLAIMS.CatastrophyNo.
         RETURN "ERROR".
      END.
      ASSIGN LD_Date = KTASTROF.DateOccured.
   END.
      
   IF CLAIMS.DateOccured = ? OR
      ((CLAIMS.DateOccured < POLCOM.Inception OR
        CLAIMS.DateOccured >= POLCOM.Expiry) AND
       NOT CLAIMS.XGracia) OR
      CLAIMS.DateOccured <> LD_Date THEN DO:
      MESSAGE "Invalid Claim Occurence Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO CLAIMS.DateOccured.
      RETURN "ERROR".
   END.
   /*
   IF CLAIMS.DateDeclared > TODAY OR
      (CLAIMS.DateDeclared < CLAIMS.DateOccured AND NOT LL_Medical) THEN DO:
      MESSAGE "Invalid Claim Declaration Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO CLAIMS.DateOccured.
      RETURN "ERROR".
   END.
   */
   IF CLAIMS.ClaimLink > 0 THEN DO:
      FIND B-CLAIMS WHERE B-CLAIMS.ClaimSerNo = CLAIMS.ClaimLink
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-CLAIMS THEN DO:
         MESSAGE "Invalid Claim Link no!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO CLAIMS.ClaimLink.
         RETURN "ERROR".
      END.
      IF B-CLAIMS.DateOccured  <> CLAIMS.DateOccured OR
         B-CLAIMS.PIN          <> CLAIMS.PIN         OR
         B-CLAIMS.Product      <> CLAIMS.Product     OR
         B-CLAIMS.Policy_No    <> CLAIMS.Policy_No   OR
         B-CLAIMS.Pol_SerNo    <> CLAIMS.Pol_SerNo   OR
         B-CLAIMS.SMA_No       <> CLAIMS.SMA_No THEN DO:
         MESSAGE "Discrepancy with Linked Claim no!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   IF CLAIMS.ExpertPIN > 0 AND 
      NOT LL_Medical THEN DO:
      IF CLAIMS.ExpertNotified = ? OR
         CLAIMS.ExpertNotified < CLAIMS.DateOccured THEN DO:
         MESSAGE "Invalid Expert Notification Date!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   RUN SysLog IN DQ-LIB1 ("CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
                          STRING(CLAIMS.ClaimYear,"9999") + "/" +
                          TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " - UPDATED."). 
   IF LD_OldOccuredDate <> CLAIMS.DateOccured THEN DO:
      LC_Work = "CHANGED OCCURANCE DATE OF CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
                STRING(CLAIMS.ClaimYear,"9999") + "/" +
                TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " From: " +
                STRING(LD_OldOccuredDate, "99/99/9999")   + " To: " +
                STRING(CLAIMS.DateOccured,"99/99/9999") + ".".
      RUN DBSysLog IN DQ-LIB1 ("CLM","ChangeDate",30, LC_Work).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

