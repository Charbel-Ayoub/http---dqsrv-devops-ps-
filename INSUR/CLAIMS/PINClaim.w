&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\claims\PINClaim.w
  Purpose: Show Insured's Claims
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE           CLAIMS
&SCOPED-DEFINE MAIN-TABLE       CLAIMS

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PI_PIN          AS INT  NO-UNDO.
&ELSE
DEF VAR PI_PIN          AS INT  NO-UNDO.
FIND FIRST CLAIMS NO-LOCK.
ASSIGN PI_PIN = CLAIMS.PIN.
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
&Scoped-define INTERNAL-TABLES CLAIMRI COVERAGE CLAIMS POLCOM CURRENCY ~
PRODUCT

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
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CLAIMS.DateOccured ~
CLAIMS.Product +  "/" +  Trim(String(CLAIMS.Policy_No,">>>>>>>9")) ~
PRODUCT.Prod_Desc ~
CLAIMS.Sub_Journal +  "/"  +  STRING(CLAIMS.ClaimYear,"9999") + "/" + Trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) ~
SUBSTRING ( STRING ((POLCOM.Policy_Seq + 100),"9999"),1,2) ~
CURRENCY.Cur_Short +  " "  + Trim(String(CLAIMS.ClaimedAmt, ">>>,>>>,>>>,>>9.99<")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.PIN = PI_PIN AND ~
CLAIMS.ClaimStatus >= LC_FromType ~
 AND CLAIMS.ClaimStatus <= LC_ToType ~
 NO-LOCK, ~
      EACH POLCOM WHERE TRUE /* Join to CLAIMS incomplete */ NO-LOCK, ~
      EACH CURRENCY OF CLAIMS NO-LOCK, ~
      EACH PRODUCT OF CLAIMS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.PIN = PI_PIN AND ~
CLAIMS.ClaimStatus >= LC_FromType ~
 AND CLAIMS.ClaimStatus <= LC_ToType ~
 NO-LOCK, ~
      EACH POLCOM WHERE TRUE /* Join to CLAIMS incomplete */ NO-LOCK, ~
      EACH CURRENCY OF CLAIMS NO-LOCK, ~
      EACH PRODUCT OF CLAIMS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CLAIMS POLCOM CURRENCY PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CLAIMS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW PRODUCT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CLAIMS.Src_of_Bus CLAIMS.XGracia ~
CLAIMS.ClaimStatus CLAIMS.DeclSigned CLAIMS.CriticalClaim ~
CLAIMS.ExpertReport CLAIMS.LegalAction CLAIMS.ToReview 
&Scoped-define ENABLED-TABLES CLAIMS
&Scoped-define FIRST-ENABLED-TABLE CLAIMS
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Reports B_HELP B_Done ~
LC_Show MAIN-BRW LC_Claimants COVER-BRW 
&Scoped-Define DISPLAYED-FIELDS CLAIMS.Src_of_Bus CLAIMS.XGracia ~
CLAIMS.ClaimStatus CLAIMS.DateDeclared CLAIMS.DeclSigned CLAIMS.DateOccured ~
CLAIMS.CriticalClaim POLCOM.Inception CLAIMS.ExpertReport POLCOM.Expiry ~
CLAIMS.LegalAction POLCOM.EndInception CLAIMS.ToReview 
&Scoped-define DISPLAYED-TABLES CLAIMS POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE CLAIMS
&Scoped-define SECOND-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LI_InsPIN LC_Insured LC_Show LC_Journal ~
LI_Year LI_ClaimNo LI_PIN LC_MName LC_Claimants 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CLAIMS.XGracia CLAIMS.ClaimStatus CLAIMS.DateDeclared ~
CLAIMS.DeclSigned CLAIMS.DateOccured CLAIMS.CriticalClaim POLCOM.Inception ~
CLAIMS.ExpertReport POLCOM.Expiry CLAIMS.LegalAction POLCOM.EndInception ~
CLAIMS.ToReview 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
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

DEFINE VARIABLE LC_Claimants AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 57.2 BY 2.48 TOOLTIP "Claimant(s)"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 80.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Journal AS CHARACTER FORMAT "XX":U 
     LABEL "Claim Official no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.8 BY 1.05 TOOLTIP "Official Journal"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65 BY 1.05 TOOLTIP "Policyholder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_ClaimNo AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "Claim no"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "P/Holder" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 9999 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6.8 BY 1.05
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LC_Show AS CHARACTER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "&All Claims", "0":U,
"&Pending", "1":U,
"&Settled", "2":U,
"&Closed", "3":U
     SIZE 73.2 BY 1.05 TOOLTIP "Select what to show"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-78
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 147.2 BY 1.81.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      CLAIMRI, 
      COVERAGE SCROLLING.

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
      CLAIMRI.CoverClass +  "-"  + COVERAGE.Eng_Desc COLUMN-LABEL "Claimed Coverage" FORMAT "X(35)":U
            COLUMN-FONT 4
      CLAIMRI.SumInsured FORMAT ">>>,>>>,>>>,>>>":U WIDTH 16.8
            COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      CLAIMRI.ClaimedAmt FORMAT ">>>,>>>,>>>,>>9.99<":U COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      CLAIMRI.Deductible FORMAT ">>>,>>>,>>>,>>>":U COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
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
      CLAIMRI.FeesEval COLUMN-LABEL "Fees Evaluation" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      CLAIMRI.FeesPaid COLUMN-LABEL "Total Fees Paid" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      CLAIMRI.FeesEval - CLAIMRI.FeesPaid COLUMN-LABEL "O/S Fees Amt." FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 148 BY 5.24
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE TOOLTIP "Claim Details by Coverage".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CLAIMS.DateOccured FORMAT "99/99/9999":U
      CLAIMS.Product +  "/" +  Trim(String(CLAIMS.Policy_No,">>>>>>>9")) COLUMN-LABEL "Policy No" FORMAT "X(16)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      PRODUCT.Prod_Desc COLUMN-LABEL "Insurance Product" FORMAT "X(44)":U
            WIDTH 44.6 COLUMN-FONT 4
      CLAIMS.Sub_Journal +  "/"  +  STRING(CLAIMS.ClaimYear,"9999") + "/" + Trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) COLUMN-LABEL "Claim Off.no" FORMAT "X(18)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      SUBSTRING ( STRING ((POLCOM.Policy_Seq + 100),"9999"),1,2) COLUMN-LABEL "P/Yr" FORMAT " XX":U
      CURRENCY.Cur_Short +  " "  + Trim(String(CLAIMS.ClaimedAmt, ">>>,>>>,>>>,>>9.99<")) COLUMN-LABEL "Claimed Amount" FORMAT "X(25)":U
            WIDTH 25.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 128.6 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE TOOLTIP "Insured's Claims".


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
     B_Reports AT ROW 1.38 COL 131.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 137.2 HELP
          "Help"
     B_Done AT ROW 1.38 COL 142.6 HELP
          "Close Process"
     LI_InsPIN AT ROW 1.48 COL 34.2 COLON-ALIGNED
     LC_Insured AT ROW 1.48 COL 48 COLON-ALIGNED NO-LABEL
     LC_Show AT ROW 3.05 COL 12 HELP
          "Select Option to Limit your Query" NO-LABEL
     LC_Journal AT ROW 3.05 COL 101.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Year AT ROW 3.05 COL 108.2 COLON-ALIGNED NO-LABEL
     LI_ClaimNo AT ROW 3.05 COL 115.4 COLON-ALIGNED HELP
          "Enter Policy no (0 for all)" NO-LABEL DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 4.29 COL 1.8 HELP
          "Insurance Portfolio"
     CLAIMS.Src_of_Bus AT ROW 4.38 COL 131 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.2 BY 1.76 TOOLTIP "Source of Business"
          FGCOLOR 1 FONT 4
     CLAIMS.XGracia AT ROW 7.38 COL 131.8
          LABEL "Ex-Gracia"
          VIEW-AS TOGGLE-BOX
          SIZE 17.2 BY .86
          FGCOLOR 4 FONT 23
     CLAIMS.ClaimStatus AT ROW 9.62 COL 130.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Pending", "1":U,
"Settled", "2":U,
"Closed", "3":U
          SIZE 15 BY 2.57 TOOLTIP "Claim Status"
          FGCOLOR 4 FONT 23
     LI_PIN AT ROW 12.33 COL 10 COLON-ALIGNED HELP
          "Enter Policy Holder PIN" DEBLANK  AUTO-RETURN 
     LC_MName AT ROW 12.33 COL 25.6 NO-LABEL
     CLAIMS.DateDeclared AT ROW 12.38 COL 106.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CLAIMS.DeclSigned AT ROW 12.38 COL 123.4
          VIEW-AS TOGGLE-BOX
          SIZE 22.2 BY .86
          FGCOLOR 4 FONT 4
     CLAIMS.DateOccured AT ROW 13.48 COL 106.2 COLON-ALIGNED
          LABEL "Occured on"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.CriticalClaim AT ROW 13.48 COL 123.4
          VIEW-AS TOGGLE-BOX
          SIZE 24.4 BY .86
          FGCOLOR 4 FONT 4
     LC_Claimants AT ROW 13.52 COL 12 NO-LABEL
     POLCOM.Inception AT ROW 14.57 COL 106.2 COLON-ALIGNED
          LABEL "Policy Inception"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Related Policy Inception"
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.ExpertReport AT ROW 14.57 COL 123.4
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .86
          FGCOLOR 4 FONT 4
     POLCOM.Expiry AT ROW 15.67 COL 106.2 COLON-ALIGNED
          LABEL "Policy Expiry"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Related Policy Expiry"
          BGCOLOR 7 FGCOLOR 11 
     CLAIMS.LegalAction AT ROW 15.67 COL 123.4
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .86
          FGCOLOR 4 FONT 4
     POLCOM.EndInception AT ROW 16.76 COL 106.2 COLON-ALIGNED
          LABEL "Endors.Inception"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Related Endorsement Inception"
          BGCOLOR 7 FGCOLOR 11 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     CLAIMS.ToReview AT ROW 16.76 COL 123.4
          VIEW-AS TOGGLE-BOX
          SIZE 14.6 BY .86
          FGCOLOR 1 FONT 4
     COVER-BRW AT ROW 18 COL 1 HELP
          "Coverages of Selected Policy/Proposal"
     RECT-78 AT ROW 1.1 COL 1.8
     "Show:" VIEW-AS TEXT
          SIZE 7 BY .86 AT ROW 3.05 COL 4.4
     "Claimant:" VIEW-AS TEXT
          SIZE 10 BY .67 AT ROW 13.52 COL 1
     SPACE(138.79) SKIP(9.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Insured's Claims".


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
/* BROWSE-TAB MAIN-BRW LI_ClaimNo MAIN-FRAME */
/* BROWSE-TAB COVER-BRW ToReview MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CLAIMS-MAIN".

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
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
ASSIGN 
       LC_Claimants:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Journal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.LegalAction IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LI_ClaimNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Year IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-78 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.ToReview IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.XGracia IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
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
"CLAIMRI.CoverClass +  ""-""  + COVERAGE.Eng_Desc" "Claimed Coverage" "X(35)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMRI.SumInsured
"CLAIMRI.SumInsured" ? ">>>,>>>,>>>,>>>" "decimal" 15 3 ? 3 15 ? no ? no no "16.8" yes no no "U" "" ""
     _FldNameList[3]   > ims.CLAIMRI.ClaimedAmt
"CLAIMRI.ClaimedAmt" ? ? "decimal" 15 0 ? 0 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CLAIMRI.Deductible
"CLAIMRI.Deductible" ? ">>>,>>>,>>>,>>>" "decimal" 15 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CLAIMRI.ClaimEval
"CLAIMRI.ClaimEval" "Claim Evaluation" ? "decimal" 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CLAIMRI.ClaimPaid
"CLAIMRI.ClaimPaid" "Claims Paid Amt." ? "decimal" 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid" "O/S Claims Amt." ">>>,>>>,>>>,>>9.99<" ? 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CLAIMRI.RecovEval
"CLAIMRI.RecovEval" "Recovery Eval." ? "decimal" ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.CLAIMRI.Recovered
"CLAIMRI.Recovered" ? ? "decimal" ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"CLAIMRI.RecovEval - CLAIMRI.Recovered" "O/S Recovery" ">>>,>>>,>>>,>>9.99<" ? ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.CLAIMRI.FeesEval
"CLAIMRI.FeesEval" "Fees Evaluation" ? "decimal" ? 4 ? 4 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > ims.CLAIMRI.FeesPaid
"CLAIMRI.FeesPaid" "Total Fees Paid" ? "decimal" ? 4 ? 4 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > "_<CALC>"
"CLAIMRI.FeesEval - CLAIMRI.FeesPaid" "O/S Fees Amt." ">>>,>>>,>>>,>>9.99<" ? ? 4 ? 4 15 ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CLAIMS,ims.POLCOM WHERE ims.CLAIMS ...,ims.CURRENCY OF ims.CLAIMS,ims.PRODUCT OF ims.CLAIMS"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,"
     _Where[1]         = "CLAIMS.PIN = PI_PIN AND
CLAIMS.ClaimStatus >= LC_FromType
 AND CLAIMS.ClaimStatus <= LC_ToType
"
     _JoinCode[3]      = "POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo"
     _FldNameList[1]   = ims.CLAIMS.DateOccured
     _FldNameList[2]   > "_<CALC>"
"CLAIMS.Product +  ""/"" +  Trim(String(CLAIMS.Policy_No,"">>>>>>>9""))" "Policy No" "X(16)" ? 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Insurance Product" "X(44)" "character" ? ? 4 ? ? ? no ? no no "44.6" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"CLAIMS.Sub_Journal +  ""/""  +  STRING(CLAIMS.ClaimYear,""9999"") + ""/"" + Trim(String(CLAIMS.ClaimNo,"">>>>>>>>9""))" "Claim Off.no" "X(18)" ? 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"SUBSTRING ( STRING ((POLCOM.Policy_Seq + 100),""9999""),1,2)" "P/Yr" " XX" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"CURRENCY.Cur_Short +  "" ""  + Trim(String(CLAIMS.ClaimedAmt, "">>>,>>>,>>>,>>9.99<""))" "Claimed Amount" "X(25)" ? ? ? ? ? ? ? no ? no no "25.6" yes no no "U" "" ""
     _Query            is OPENED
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Insured's Claims */
DO:
   APPLY "CHOOSE" TO B_Done.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN NewClaim.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   ASSIGN LC_Action = "Edit".
   RUN ClaimRecord.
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
   {incl\TM-Reprt.i}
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
   DISABLE B_Add B_Delete B_Edit B_Open B_Reports 
      WITH FRAME MAIN-FRAME.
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


&Scoped-define SELF-NAME LC_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Show MAIN-FRAME
ON VALUE-CHANGED OF LC_Show IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Show.
   IF LC_Show = "0" THEN
      ASSIGN LC_FromType = "1"
             LC_ToType   = "3".
   ELSE
      ASSIGN LC_FromType = LC_Show
             LC_ToType   = LC_Show.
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


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE ({&MAIN-TABLE}) THEN
       ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
  ELSE ASSIGN MAIN-REC = ?.
  {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Add.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Open.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Open.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN Update_Buttons.
   IF AVAILABLE CLAIMS THEN DO:
      ASSIGN LC_Claimants = CLAIMS.Claimants
             LI_PIN       = POLCOM.PIN
             LC_Journal   = CLAIMS.Sub_Journal 
             LI_Year      = CLAIMS.ClaimYear
             LI_ClaimNo   = CLAIMS.ClaimNo.

      RUN lib\GetPName.p (LI_PIN,    no, OUTPUT LC_MName).
      OPEN QUERY COVER-BRW
             FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                                AND CLAIMRI.RecType = "1" NO-LOCK,
                 EACH COVERAGE WHERE COVERAGE.Cover = CLAIMRI.CoverClass NO-LOCK.
      DISPLAY LI_PIN     LC_MName   LC_Claimants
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
   END.         
   ELSE DO:
      OPEN QUERY COVER-BRW
             FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = 0 NO-LOCK,
                 EACH COVERAGE WHERE COVERAGE.Cover = ? NO-LOCK.
      ASSIGN LC_Claimants = ""
             LC_MName     = ""
             LI_UWLevel   = 0.
      HIDE   LI_PIN LC_MName LC_Claimants
             {&LIST-1}
       IN FRAME MAIN-FRAME.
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
   APPLY "VALUE-CHANGED" TO LC_Show.
   WAIT-FOR CHOOSE OF B_Done IN FRAME {&FRAME-NAME}.
END.

RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ClaimRecord MAIN-FRAME 
PROCEDURE ClaimRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
          LC_Program = GetProgram("insur\claims\Claims-D.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_Action, CLAIMS.ClaimSerNo, OUTPUT LL_work).
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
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
  DISPLAY LI_InsPIN LC_Insured LC_Show LC_Journal LI_Year LI_ClaimNo LI_PIN 
          LC_MName LC_Claimants 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.Src_of_Bus CLAIMS.XGracia CLAIMS.ClaimStatus 
          CLAIMS.DateDeclared CLAIMS.DeclSigned CLAIMS.DateOccured 
          CLAIMS.CriticalClaim CLAIMS.ExpertReport CLAIMS.LegalAction 
          CLAIMS.ToReview 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Inception POLCOM.Expiry POLCOM.EndInception 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Reports B_HELP B_Done LC_Show MAIN-BRW 
         CLAIMS.Src_of_Bus CLAIMS.XGracia CLAIMS.ClaimStatus CLAIMS.DeclSigned 
         CLAIMS.CriticalClaim LC_Claimants CLAIMS.ExpertReport 
         CLAIMS.LegalAction CLAIMS.ToReview COVER-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IsMedical MAIN-FRAME 
PROCEDURE IsMedical :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = (IF PRODUCT.Group_Pol THEN "_GR" ELSE PRODUCT.Product)
   LL_Medical = CAN-FIND (FIRST MSMADEP WHERE MSMADEP.Product = LC_Work
                                AND MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NewClaim MAIN-FRAME 
PROCEDURE NewClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_ClaimSerNo       AS INT      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE POLCOM THEN DO:
      MESSAGE "No Policy Record is Selected!" SKIP(1)
              "Please Select Policy and Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_Program = GetProgram("insur\claims\NewClaim.w", GL_Develop)
          LI_ClaimSerNo = ?
          FRAME MAIN-FRAME:SENSITIVE = no.
   RUN VALUE(LC_Program) (BUFFER POLCOM, no, OUTPUT LI_ClaimSerNo).
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
   IF LI_ClaimSerNo = ? THEN RETURN "ERROR".
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.ClaimSerNo = LI_ClaimSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "New Claim s/n" LI_ClaimSerNo "Not Found!" SKIP(1)
              "Strange Error - Call Data Quest NOW." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN MAIN-REC = RECID(MAIN-BUFFER).
   RUN OpenQuery.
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
  OPEN QUERY MAIN-BRW
       FOR EACH CLAIMS WHERE CLAIMS.PIN = PI_PIN
                         AND CLAIMS.ClaimStatus >= LC_FromType
                         AND CLAIMS.ClaimStatus <= LC_ToType NO-LOCK,
           EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
           EACH CURRENCY OF CLAIMS NO-LOCK,
           EACH PRODUCT OF CLAIMS NO-LOCK.
  LL_WORK = no.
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
  RETURN "".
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
   ASSIGN LI_InsPIN = PI_PIN.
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
     ASSIGN B_OPEN:SENSITIVE    = (ENTRY(1,B_OPEN:PRIVATE-DATA) = "1")
            B_ADD:SENSITIVE     = no /* (ENTRY(1,B_ADD:PRIVATE-DATA)  = "1") */
            B_EDIT:SENSITIVE    = (ENTRY(1,B_EDIT:PRIVATE-DATA) = "1") AND
                                   (CLAIMS.ClaimStatus <> "3")
            B_DELETE:SENSITIVE  = (ENTRY(1,B_DELETE:PRIVATE-DATA) = "1") AND
                                   (CLAIMS.Sub_Journal = "" AND
                                    CLAIMS.ClaimNo = 0)
            B_REPORTS:SENSITIVE = (ENTRY(1,B_REPORTS:PRIVATE-DATA) = "1") AND
                                  CAN-FIND(FIRST REPORTS WHERE REPORTS.Rep_Table = "CLAIMS").
     END.
   ELSE DO:
     ASSIGN B_OPEN:SENSITIVE          = no
            B_ADD:SENSITIVE           = no /* (ENTRY(1,B_ADD:PRIVATE-DATA)  = "1") */
            B_EDIT:SENSITIVE          = no
            B_DELETE:SENSITIVE        = no
            B_REPORTS:SENSITIVE       = no.
   END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

