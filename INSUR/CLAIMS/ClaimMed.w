&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B_CLAIMS FOR CLAIMS.
DEFINE BUFFER B_COVERAGE FOR COVERAGE.
DEFINE NEW SHARED TEMP-TABLE T-CLAIMRI NO-UNDO LIKE CLAIMRI.
DEFINE TEMP-TABLE TT_POLATM NO-UNDO LIKE POLATM.
DEFINE TEMP-TABLE T_LIMITS NO-UNDO LIKE CODES.
DEFINE NEW SHARED TEMP-TABLE T_POLATM NO-UNDO LIKE POLATM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\claims\ClaimMed.w
  Purpose: Detail Medical Claimed Amount
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF PARAMETER BUFFER CLAIMS FOR CLAIMS.
DEF INPUT PARAMETER  PC_CyDes        AS CHAR NO-UNDO.
DEF INPUT PARAMETER  PC_Action       AS CHAR NO-UNDO.
DEF INPUT PARAMETER  PL_GrpOldNoData AS LOG  NO-UNDO.
&ELSE
{incl\UIBisRUN.i}
FIND CLAIMS WHERE CLAIMS.ClaimSerNo = 3 NO-LOCK NO-ERROR.
FIND POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK NO-ERROR.
DEF VAR PC_CyDes        AS CHAR INIT "USD"  NO-UNDO.
DEF VAR PC_Action       AS CHAR INIT "Edit" NO-UNDO.
DEF VAR PL_GrpOldNoData AS LOG  INIT yes    NO-UNDO.
&ENDIF


/* Local Variable Definitions ---                                       */

DEF VAR LI_ClaimSerNo   AS INT   NO-UNDO.
DEF VAR LI_PolSerNo     AS INT   NO-UNDO.
DEF VAR LI_GrpSerNo     AS INT   NO-UNDO.
DEF VAR LI_StrNo        AS INT   NO-UNDO.
DEF VAR LC_Product      AS CHAR  NO-UNDO.
DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LC_Errors       AS CHAR  NO-UNDO.
DEF VAR LC_Help         AS CHAR  NO-UNDO.
DEF VAR CRLF            AS CHAR  NO-UNDO.
DEF VAR LC_Program      AS CHAR  NO-UNDO.
DEF VAR LI_SMANo        AS INT   NO-UNDO.
DEF VAR LC_InsGender    AS CHAR  NO-UNDO.
DEF VAR LI_Age          AS INT   NO-UNDO.
DEF VAR LD_InsDOB       AS DATE  NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.

DEF BUFFER B-CLAIMRI  FOR CLAIMRI.
DEF BUFFER TB-CLAIMRI FOR T-CLAIMRI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CVR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES TT_POLATM B_COVERAGE T_LIMITS CODES ~
T-CLAIMRI PRODTMPL COVERAGE

/* Definitions for BROWSE CVR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-CVR-BRW TT_POLATM.Cover TT_POLATM.Prm_Rate ~
B_COVERAGE.Eng_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CVR-BRW 
&Scoped-define QUERY-STRING-CVR-BRW FOR EACH TT_POLATM NO-LOCK, ~
      EACH B_COVERAGE OF TT_POLATM NO-LOCK ~
    BY TT_POLATM.Class_Code
&Scoped-define OPEN-QUERY-CVR-BRW OPEN QUERY CVR-BRW FOR EACH TT_POLATM NO-LOCK, ~
      EACH B_COVERAGE OF TT_POLATM NO-LOCK ~
    BY TT_POLATM.Class_Code.
&Scoped-define TABLES-IN-QUERY-CVR-BRW TT_POLATM B_COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-CVR-BRW TT_POLATM
&Scoped-define SECOND-TABLE-IN-QUERY-CVR-BRW B_COVERAGE


/* Definitions for BROWSE LIMITS-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-LIMITS-BRW CODES.Eng_Full T_LIMITS.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-LIMITS-BRW 
&Scoped-define QUERY-STRING-LIMITS-BRW FOR EACH T_LIMITS ~
      WHERE T_LIMITS.Eng_Full <> "" ~
 OR T_LIMITS.Arb_Short <> "" NO-LOCK, ~
      EACH CODES OF T_LIMITS NO-LOCK
&Scoped-define OPEN-QUERY-LIMITS-BRW OPEN QUERY LIMITS-BRW FOR EACH T_LIMITS ~
      WHERE T_LIMITS.Eng_Full <> "" ~
 OR T_LIMITS.Arb_Short <> "" NO-LOCK, ~
      EACH CODES OF T_LIMITS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-LIMITS-BRW T_LIMITS CODES
&Scoped-define FIRST-TABLE-IN-QUERY-LIMITS-BRW T_LIMITS
&Scoped-define SECOND-TABLE-IN-QUERY-LIMITS-BRW CODES


/* Definitions for BROWSE TMPL-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-TMPL-BRW CODES.Eng_Full T-CLAIMRI.RecovEval ~
T-CLAIMRI.ClaimPaid T-CLAIMRI.ClaimedAmt T-CLAIMRI.SumInsured ~
T-CLAIMRI.Deductible 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TMPL-BRW T-CLAIMRI.ClaimedAmt ~
T-CLAIMRI.SumInsured T-CLAIMRI.Deductible 
&Scoped-define ENABLED-TABLES-IN-QUERY-TMPL-BRW T-CLAIMRI
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-TMPL-BRW T-CLAIMRI
&Scoped-define QUERY-STRING-TMPL-BRW FOR EACH T-CLAIMRI ~
      WHERE T-CLAIMRI.RecType = "3" ~
 AND T-CLAIMRI.ClaimedAmt > 0 ~
 OR LL_ShowAll  NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" ~
  AND CODES.Code = T-CLAIMRI.CoverClass NO-LOCK
&Scoped-define OPEN-QUERY-TMPL-BRW OPEN QUERY TMPL-BRW FOR EACH T-CLAIMRI ~
      WHERE T-CLAIMRI.RecType = "3" ~
 AND T-CLAIMRI.ClaimedAmt > 0 ~
 OR LL_ShowAll  NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" ~
  AND CODES.Code = T-CLAIMRI.CoverClass NO-LOCK.
&Scoped-define TABLES-IN-QUERY-TMPL-BRW T-CLAIMRI CODES
&Scoped-define FIRST-TABLE-IN-QUERY-TMPL-BRW T-CLAIMRI
&Scoped-define SECOND-TABLE-IN-QUERY-TMPL-BRW CODES


/* Definitions for BROWSE TMPL-BRW-2                                    */
&Scoped-define FIELDS-IN-QUERY-TMPL-BRW-2 COVERAGE.Cover COVERAGE.Eng_Desc ~
GetSumInsured (LI_PolSerNo, COVERAGE.Cover) ~
GetDeductible (LI_PolSerNo, COVERAGE.Cover) T-CLAIMRI.ClaimedAmt ~
T-CLAIMRI.Deductible 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TMPL-BRW-2 
&Scoped-define QUERY-STRING-TMPL-BRW-2 FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = LC_Product ~
 AND PRODTMPL.Str_No = LI_StrNo NO-LOCK, ~
      EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
  AND T-CLAIMRI.RecType  = "1" ~
  AND T-CLAIMRI.CoverClass  = PRODTMPL.Cover NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK ~
    BY PRODTMPL.Order
&Scoped-define OPEN-QUERY-TMPL-BRW-2 OPEN QUERY TMPL-BRW-2 FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = LC_Product ~
 AND PRODTMPL.Str_No = LI_StrNo NO-LOCK, ~
      EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
  AND T-CLAIMRI.RecType  = "1" ~
  AND T-CLAIMRI.CoverClass  = PRODTMPL.Cover NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK ~
    BY PRODTMPL.Order.
&Scoped-define TABLES-IN-QUERY-TMPL-BRW-2 PRODTMPL T-CLAIMRI COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-TMPL-BRW-2 PRODTMPL
&Scoped-define SECOND-TABLE-IN-QUERY-TMPL-BRW-2 T-CLAIMRI
&Scoped-define THIRD-TABLE-IN-QUERY-TMPL-BRW-2 COVERAGE


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-CVR-BRW}~
    ~{&OPEN-QUERY-LIMITS-BRW}~
    ~{&OPEN-QUERY-TMPL-BRW}~
    ~{&OPEN-QUERY-TMPL-BRW-2}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CLAIMS.XGracia 
&Scoped-define ENABLED-TABLES CLAIMS
&Scoped-define FIRST-ENABLED-TABLE CLAIMS
&Scoped-Define ENABLED-OBJECTS LI_Hospital LD_Admission LD_Discharge ~
LI_Doctor LC_ClaimCode LC_Disease LL_ShowAll LC_Show LD_ClaimedAmt TMPL-BRW ~
LIMITS-BRW LL_UpdateDeductible CVR-BRW Bn_ClaimDetails Bn_Attachments ~
LL_Pending Bn_Validate Btn_Cancel TMPL-BRW-2 Bn_Claimants 
&Scoped-Define DISPLAYED-FIELDS CLAIMS.XGracia 
&Scoped-define DISPLAYED-TABLES CLAIMS
&Scoped-define FIRST-DISPLAYED-TABLE CLAIMS
&Scoped-Define DISPLAYED-OBJECTS LI_Hospital LC_Hospital LD_Admission ~
LD_Discharge LI_Doctor LC_Doctor LI_NbrDays LC_ClaimCode LC_Disease ~
LC_Insured LL_ShowAll LC_Show LD_ClaimedAmt LD_TotalSS LD_TotalDeductible ~
LD_TotalClaimed LL_UpdateDeductible LL_Pending 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 Bn_Claimants 
&Scoped-define List-6 LI_Hospital LD_Admission LD_Discharge LI_Doctor ~
LC_ClaimCode LD_ClaimedAmt LL_UpdateDeductible Bn_Validate Bn_Deductible ~
Btn_OK 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetDeductible MAIN-FRAME 
FUNCTION GetDeductible RETURNS CHARACTER
  ( PI_PolSerNo AS INT, PC_Cover AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetSumInsured MAIN-FRAME 
FUNCTION GetSumInsured RETURNS CHARACTER
  ( PI_PolSerNo AS INT, PC_Cover AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Attachments 
     LABEL "Attachements" 
     SIZE 17.57 BY 1.15 TOOLTIP "View Policy Exclusions / Special Clauses"
     FONT 4.

DEFINE BUTTON Bn_Claimants 
     LABEL "Claimant(s) ..." 
     SIZE 17.57 BY 1.15 TOOLTIP "View/Edit Claimant(s) Information"
     FONT 4.

DEFINE BUTTON Bn_ClaimDetails 
     LABEL "Claims List" 
     SIZE 16 BY 1.15 TOOLTIP "View Insured's Claims"
     FONT 4.

DEFINE BUTTON Bn_Deductible 
     LABEL "Change Deductible" 
     SIZE 23 BY 1.15 TOOLTIP "Change Deductible Amounts"
     FONT 4.

DEFINE BUTTON Bn_Exclusions 
     LABEL "Exclusions" 
     SIZE 15.57 BY 1.15 TOOLTIP "View Insured Exclusions"
     FONT 4.

DEFINE BUTTON Bn_Validate 
     LABEL "Validate Claim" 
     SIZE 16 BY 1.15 TOOLTIP "Validate Claim Amount"
     FONT 4.

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15.57 BY 1.15
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "Save Claim" 
     SIZE 17.57 BY 1.15 TOOLTIP "Save Claim and Exit"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_ClaimCode AS CHARACTER FORMAT "X(10)":U 
     LABEL "Disease" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.04
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Disease AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.86 BY 1.04 TOOLTIP "Disease description"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Doctor AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.86 BY 1.04 TOOLTIP "Treating Physician"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Hospital AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.86 BY 1.04 TOOLTIP "Health-Care Provider"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT "X(256)":U 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.57 BY 1.04
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Admission AS DATE FORMAT "99/99/9999":U 
     LABEL "Admission" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.04
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ClaimedAmt AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.43 BY 1.04 TOOLTIP "Total Claimed Amount"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_Discharge AS DATE FORMAT "99/99/9999":U 
     LABEL "Discharge" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.04
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotalClaimed AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Totals" 
     VIEW-AS FILL-IN 
     SIZE 25.43 BY 1.04
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_TotalDeductible AS DECIMAL FORMAT ">>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1.04 TOOLTIP "Total Deductibles"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_TotalSS AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.14 BY 1.04 TOOLTIP "Social Security Share"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Doctor AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Doctor" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.04
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Hospital AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "H/C PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.04 TOOLTIP "Health Care Provider"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_NbrDays AS INTEGER FORMAT ">,>>9":U INITIAL 0 
     LABEL "#Days stay" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.57 BY 1.04
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Show AS CHARACTER INITIAL "ALL" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "ALL Claim Items", "ALL",
"I/P Claim Items", "MEDIP",
"O/P Claim Items", "MEDOP"
     SIZE 19.57 BY 2.19 TOOLTIP "Select what to Show"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Pending AS LOGICAL INITIAL no 
     LABEL "has Pending Claims" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.57 BY .81
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ShowAll AS LOGICAL INITIAL yes 
     LABEL "Show ALL" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.14 BY .81 TOOLTIP "Show All Claim Items with/without Amounts"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_UpdateDeductible AS LOGICAL INITIAL yes 
     LABEL "Re-Compute Deductible" 
     VIEW-AS TOGGLE-BOX
     SIZE 27 BY .81 TOOLTIP "Check to Re-Compute Deductible"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CVR-BRW FOR 
      TT_POLATM, 
      B_COVERAGE SCROLLING.

DEFINE QUERY LIMITS-BRW FOR 
      T_LIMITS, 
      CODES SCROLLING.

DEFINE QUERY TMPL-BRW FOR 
      T-CLAIMRI, 
      CODES SCROLLING.

DEFINE QUERY TMPL-BRW-2 FOR 
      PRODTMPL, 
      T-CLAIMRI, 
      COVERAGE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CVR-BRW MAIN-FRAME _STRUCTURED
  QUERY CVR-BRW NO-LOCK DISPLAY
      TT_POLATM.Cover FORMAT "X(9)":U COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 8
      TT_POLATM.Prm_Rate COLUMN-LABEL " Paid so far / USD" FORMAT "->>>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 8
      B_COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Name" FORMAT "X(42)":U
            COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 8 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 77.43 BY 3.58
         BGCOLOR 8 FGCOLOR 1 FONT 8 TOOLTIP "Used so far /Cover".

DEFINE BROWSE LIMITS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS LIMITS-BRW MAIN-FRAME _STRUCTURED
  QUERY LIMITS-BRW NO-LOCK DISPLAY
      CODES.Eng_Full COLUMN-LABEL "Benefit Limit" FORMAT "X(40)":U
            COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15 COLUMN-FONT 4
      T_LIMITS.Eng_Full COLUMN-LABEL " L i m i t  in USDX" FORMAT "X(20)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 65.57 BY 7.85
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Applicable Limits".

DEFINE BROWSE TMPL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TMPL-BRW MAIN-FRAME _STRUCTURED
  QUERY TMPL-BRW NO-LOCK DISPLAY
      CODES.Eng_Full COLUMN-LABEL "Claim Item" FORMAT "X(47)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4
      T-CLAIMRI.RecovEval COLUMN-LABEL " Nbr" FORMAT ">>>>>":U
            COLUMN-FGCOLOR 4
      T-CLAIMRI.ClaimPaid COLUMN-LABEL " Total Used so Far" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      T-CLAIMRI.ClaimedAmt COLUMN-LABEL " Claimed  Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-CLAIMRI.SumInsured COLUMN-LABEL " Soc. Security Share" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      T-CLAIMRI.Deductible COLUMN-LABEL " Deductible" FORMAT ">>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
  ENABLE
      T-CLAIMRI.ClaimedAmt
      T-CLAIMRI.SumInsured
      T-CLAIMRI.Deductible
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 145.57 BY 6.15
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Claim Details".

DEFINE BROWSE TMPL-BRW-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TMPL-BRW-2 MAIN-FRAME _STRUCTURED
  QUERY TMPL-BRW-2 NO-LOCK DISPLAY
      COVERAGE.Cover FORMAT "X(9)":U
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" FORMAT "X(30)":U
            COLUMN-FONT 4
      GetSumInsured (LI_PolSerNo, COVERAGE.Cover) COLUMN-LABEL "Sum Insured" FORMAT "X(16)":U
      GetDeductible (LI_PolSerNo, COVERAGE.Cover) COLUMN-LABEL "Deductible" FORMAT "X(20)":U
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
      T-CLAIMRI.ClaimedAmt COLUMN-LABEL " Claimed  Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-CLAIMRI.Deductible FORMAT ">>>,>>>,>>9.99<":U COLUMN-FGCOLOR 9
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 127.14 BY 3.58
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Policy Coverages".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_Hospital AT ROW 1.04 COL 11 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Hospital AT ROW 1.04 COL 24.86 COLON-ALIGNED NO-LABEL
     LD_Admission AT ROW 1.04 COL 97.43 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_Discharge AT ROW 1.04 COL 127.57 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Doctor AT ROW 2.15 COL 11 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Doctor AT ROW 2.15 COL 24.86 COLON-ALIGNED NO-LABEL
     LI_NbrDays AT ROW 2.15 COL 127.57 COLON-ALIGNED
     LC_ClaimCode AT ROW 3.23 COL 11 COLON-ALIGNED
     LC_Disease AT ROW 3.23 COL 24.86 COLON-ALIGNED NO-LABEL
     LC_Insured AT ROW 4.35 COL 11 COLON-ALIGNED
     LL_ShowAll AT ROW 5.54 COL 1.43
     LC_Show AT ROW 5.54 COL 16 NO-LABEL
     LD_ClaimedAmt AT ROW 6.65 COL 73.57 COLON-ALIGNED HELP
          "Claimed Amount in Policy C/y" DEBLANK  AUTO-RETURN 
     LD_TotalSS AT ROW 6.65 COL 99.43 COLON-ALIGNED NO-LABEL
     LD_TotalDeductible AT ROW 6.65 COL 122.14 COLON-ALIGNED NO-LABEL
     TMPL-BRW AT ROW 7.77 COL 1.14
     LIMITS-BRW AT ROW 14.04 COL 1
     LD_TotalClaimed AT ROW 14.04 COL 73.14 COLON-ALIGNED
     CLAIMS.XGracia AT ROW 14.12 COL 101
          LABEL "Ex-Gracia"
          VIEW-AS TOGGLE-BOX
          SIZE 17.57 BY .85 TOOLTIP "Accepted on Ex-Gracia Basis?"
          FGCOLOR 4 FONT 23
     LL_UpdateDeductible AT ROW 14.15 COL 119.57
     CVR-BRW AT ROW 15.31 COL 69.14
     Bn_ClaimDetails AT ROW 18.96 COL 69.14
     Bn_Attachments AT ROW 18.96 COL 110.86
     Bn_Exclusions AT ROW 18.96 COL 131
     LL_Pending AT ROW 19.12 COL 86.14
     Bn_Validate AT ROW 20.77 COL 69.14
     Bn_Deductible AT ROW 20.77 COL 86.43
     Btn_OK AT ROW 20.77 COL 110.86
     Btn_Cancel AT ROW 20.77 COL 131
     TMPL-BRW-2 AT ROW 22.12 COL 19.57
     Bn_Claimants AT ROW 22.19 COL 1
     "Claimed" VIEW-AS TEXT
          SIZE 10.86 BY .81 AT ROW 5.77 COL 84.86
          FGCOLOR 12 FONT 23
     "S/Security" VIEW-AS TEXT
          SIZE 14.43 BY .81 AT ROW 5.77 COL 101.43
          FGCOLOR 3 FONT 23
     "Deductible" VIEW-AS TEXT
          SIZE 14.43 BY .81 AT ROW 5.77 COL 124.14
          FGCOLOR 9 FONT 23
     SPACE(9.42) SKIP(19.17)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Medical Claimed Amount".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B_CLAIMS B "?" ? ims CLAIMS
      TABLE: B_COVERAGE B "?" ? ims COVERAGE
      TABLE: T-CLAIMRI T "NEW SHARED" NO-UNDO ims CLAIMRI
      TABLE: TT_POLATM T "?" NO-UNDO ims POLATM
      TABLE: T_LIMITS T "?" NO-UNDO ims CODES
      TABLE: T_POLATM T "NEW SHARED" NO-UNDO ims POLATM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB TMPL-BRW LD_TotalDeductible MAIN-FRAME */
/* BROWSE-TAB LIMITS-BRW TMPL-BRW MAIN-FRAME */
/* BROWSE-TAB CVR-BRW LL_UpdateDeductible MAIN-FRAME */
/* BROWSE-TAB TMPL-BRW-2 Btn_Cancel MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Claimants IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_Deductible IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bn_Exclusions IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Exclusions:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Validate IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_OK IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_ClaimCode IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_Doctor IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Hospital IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Admission IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LD_ClaimedAmt IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LD_Discharge IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LD_TotalClaimed IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotalDeductible IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotalSS IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Doctor IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LI_Hospital IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LI_NbrDays IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_UpdateDeductible IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.XGracia IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CVR-BRW
/* Query rebuild information for BROWSE CVR-BRW
     _TblList          = "Temp-Tables.TT_POLATM,ims.B_COVERAGE OF Temp-Tables.TT_POLATM"
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.TT_POLATM.Class_Code|yes"
     _FldNameList[1]   > Temp-Tables.TT_POLATM.Cover
"TT_POLATM.Cover" ? "X(9)" "character" 8 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"TT_POLATM.Prm_Rate" " Paid so far / USD" "->>>>,>>>,>>>,>>9.99<" ? 8 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"B_COVERAGE.Eng_Desc" "Coverage Name" "X(42)" ? 8 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CVR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE LIMITS-BRW
/* Query rebuild information for BROWSE LIMITS-BRW
     _TblList          = "Temp-Tables.T_LIMITS,ims.CODES OF Temp-Tables.T_LIMITS"
     _Options          = "NO-LOCK"
     _Where[1]         = "Temp-Tables.T_LIMITS.Eng_Full <> """"
 OR Temp-Tables.T_LIMITS.Arb_Short <> """""
     _FldNameList[1]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Benefit Limit" ? "character" 15 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T_LIMITS.Eng_Full
"T_LIMITS.Eng_Full" " L i m i t  in USDX" "X(20)" "character" 15 4 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE LIMITS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TMPL-BRW
/* Query rebuild information for BROWSE TMPL-BRW
     _TblList          = "Temp-Tables.T-CLAIMRI,ims.CODES WHERE Temp-Tables.T-CLAIMRI ... ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "Temp-Tables.T-CLAIMRI.RecType = ""3""
 AND Temp-Tables.T-CLAIMRI.ClaimedAmt > 0
 OR LL_ShowAll "
     _JoinCode[2]      = "ims.CODES.Tbl_Name = ""_MED-CLAIM""
  AND ims.CODES.Code = Temp-Tables.T-CLAIMRI.CoverClass"
     _FldNameList[1]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Claim Item" "X(47)" "character" 15 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-CLAIMRI.RecovEval
"T-CLAIMRI.RecovEval" " Nbr" ">>>>>" "decimal" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-CLAIMRI.ClaimPaid
"T-CLAIMRI.ClaimPaid" " Total Used so Far" "->>>,>>>,>>>,>>9.99<" "decimal" 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-CLAIMRI.ClaimedAmt
"T-CLAIMRI.ClaimedAmt" " Claimed  Amount" ? "decimal" 15 12 ? 12 15 ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-CLAIMRI.SumInsured
"T-CLAIMRI.SumInsured" " Soc. Security Share" ">>>,>>>,>>>,>>9.99<" "decimal" 15 3 ? 3 15 ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-CLAIMRI.Deductible
"T-CLAIMRI.Deductible" " Deductible" ? "decimal" ? 9 ? 9 15 ? yes ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE TMPL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TMPL-BRW-2
/* Query rebuild information for BROWSE TMPL-BRW-2
     _TblList          = "ims.PRODTMPL,Temp-Tables.T-CLAIMRI WHERE ims.PRODTMPL ...,ims.COVERAGE OF ims.PRODTMPL"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.PRODTMPL.Order|yes"
     _Where[1]         = "ims.PRODTMPL.Product = LC_Product
 AND ims.PRODTMPL.Str_No = LI_StrNo"
     _JoinCode[2]      = "Temp-Tables.T-CLAIMRI.ClaimSerNo = LI_ClaimSerNo
  AND Temp-Tables.T-CLAIMRI.RecType  = ""1""
  AND Temp-Tables.T-CLAIMRI.CoverClass  = ims.PRODTMPL.Cover"
     _FldNameList[1]   > ims.COVERAGE.Cover
"COVERAGE.Cover" ? "X(9)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Coverage Description" "X(30)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"GetSumInsured (LI_PolSerNo, COVERAGE.Cover)" "Sum Insured" "X(16)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"GetDeductible (LI_PolSerNo, COVERAGE.Cover)" "Deductible" "X(20)" ? ? 12 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-CLAIMRI.ClaimedAmt
"T-CLAIMRI.ClaimedAmt" " Claimed  Amount" ? "decimal" 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-CLAIMRI.Deductible
"T-CLAIMRI.Deductible" ? ? "decimal" ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE TMPL-BRW-2 */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Medical Claimed Amount */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Attachments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Attachments MAIN-FRAME
ON CHOOSE OF Bn_Attachments IN FRAME MAIN-FRAME /* Attachements */
DO:
   RUN SpecialClauses.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Claimants
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Claimants MAIN-FRAME
ON CHOOSE OF Bn_Claimants IN FRAME MAIN-FRAME /* Claimant(s) ... */
DO:
   LC_Work = CLAIMS.Claimants.
   RUN insur\claims\ClaimDsc.w ("View", "Claimant(s) Information", 400,
                                INPUT-OUTPUT LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ClaimDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ClaimDetails MAIN-FRAME
ON CHOOSE OF Bn_ClaimDetails IN FRAME MAIN-FRAME /* Claims List */
DO:
   RUN insur\claims\PINMdClm.w (CLAIMS.PIN, 
                                CLAIMS.Product, CLAIMS.Policy_No,
                                CLAIMS.ClaimSerNo).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Deductible
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Deductible MAIN-FRAME
ON CHOOSE OF Bn_Deductible IN FRAME MAIN-FRAME /* Change Deductible */
DO:
  ASSIGN T-CLAIMRI.Deductible:READ-ONLY IN BROWSE TMPL-BRW = no
         SELF:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Exclusions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Exclusions MAIN-FRAME
ON CHOOSE OF Bn_Exclusions IN FRAME MAIN-FRAME /* Exclusions */
DO:
   IF PRODUCT.Group_Pol THEN DO:
      IF PRODUCT.Category = "H" THEN
         RUN ShowGrpDpn.
      ELSE
         RUN ShowGrpMbr.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Validate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Validate MAIN-FRAME
ON CHOOSE OF Bn_Validate IN FRAME MAIN-FRAME /* Validate Claim */
DO:
   RUN Validate.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "ENTRY" TO LD_TotalSS.
      RETURN NO-APPLY.
   END.
   TMPL-BRW:REFRESH().
   ASSIGN Bn_Deductible:SENSITIVE = yes
          Btn_OK:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Save Claim */
DO:
   IF LD_ClaimedAmt = 0 THEN DO:
      MESSAGE "Claimed Amount is Nil!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LL_UpdateDeductible = no.
   RUN ComputeTotals.
   IF LD_ClaimedAmt <> LD_TotalClaimed THEN DO:
      MESSAGE "Total Claimed Amount Differs from" SKIP
              "Sum of Claimed Amounts by Coverage!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RUN SaveData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CVR-BRW
&Scoped-define SELF-NAME CVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVR-BRW MAIN-FRAME
ON ENTRY OF CVR-BRW IN FRAME MAIN-FRAME
DO:
    {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ClaimCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ClaimCode MAIN-FRAME
ON HELP OF LC_ClaimCode IN FRAME MAIN-FRAME /* Disease */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  /* National Surgical Procedures */
  RUN help\IllNess.w("MED-NSP", True, INPUT-OUTPUT LC_RETURN).
  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
               LC_Disease:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
  END.
  ASSIGN {&SELF-NAME}.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ClaimCode MAIN-FRAME
ON LEAVE OF LC_ClaimCode IN FRAME MAIN-FRAME /* Disease */
DO:
   ASSIGN LC_ClaimCode.
   IF LC_ClaimCode = "" THEN DO:
      ASSIGN LC_Disease = "Unknown"
             LC_Disease:SCREEN-VALUE = LC_Disease.
      RETURN.
   END.
   RUN lib\GetFull.p ("MED-NSP", LC_ClaimCode, "0", no, OUTPUT LC_Disease).
   LC_Disease:SCREEN-VALUE = LC_Disease.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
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


&Scoped-define SELF-NAME LC_Insured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Insured MAIN-FRAME
ON LEAVE OF LC_Insured IN FRAME MAIN-FRAME /* Insured */
DO:
   ASSIGN LC_Insured:SCREEN-VALUE = LC_Insured.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Show MAIN-FRAME
ON VALUE-CHANGED OF LC_Show IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Admission
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Admission MAIN-FRAME
ON LEAVE OF LD_Admission IN FRAME MAIN-FRAME /* Admission */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ClaimedAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ClaimedAmt MAIN-FRAME
ON LEAVE OF LD_ClaimedAmt IN FRAME MAIN-FRAME /* Total */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Discharge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Discharge MAIN-FRAME
ON LEAVE OF LD_Discharge IN FRAME MAIN-FRAME /* Discharge */
DO:
   ASSIGN LD_Admission
          LD_Discharge NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date(s)" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   IF LD_Discharge <> ? AND
      LD_Admission <> ? AND
      LD_Discharge >= LD_Admission THEN DO:
      ASSIGN LI_NbrDays = LD_Discharge - LD_Admission.
      DISPLAY LI_NbrDays
         WITH FRAME MAIN-FRAME.
   END.
   /*
   ELSE DO:
      MESSAGE "Invalid Dates!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_TotalSS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_TotalSS MAIN-FRAME
ON LEAVE OF LD_TotalSS IN FRAME MAIN-FRAME
DO:
   ASSIGN LD_TotalSS.
   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.RecType = "3"
                        AND T-CLAIMRI.ClaimedAmt > 0:
       ASSIGN T-CLAIMRI.SumInsured = ROUND(LD_TotalSS * T-CLAIMRI.ClaimedAmt / LD_ClaimedAmt,0).
   END.
   OPEN QUERY TMPL-BRW 
          FOR EACH T-CLAIMRI WHERE T-CLAIMRI.RecType = "3"
                               AND T-CLAIMRI.ClaimedAmt > 0
                                OR LL_ShowAll  NO-LOCK,
              EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                           AND CODES.Code = T-CLAIMRI.CoverClass NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME LIMITS-BRW
&Scoped-define SELF-NAME LIMITS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LIMITS-BRW MAIN-FRAME
ON ENTRY OF LIMITS-BRW IN FRAME MAIN-FRAME
DO:
    {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Doctor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Doctor MAIN-FRAME
ON HELP OF LI_Doctor IN FRAME MAIN-FRAME /* Doctor */
DO:
  ASSIGN LC_Work = "".
  RUN help\Persons.w (no, "P,D", INPUT-OUTPUT LC_Work).
  IF LC_Work <> "" THEN DO:
     ASSIGN LI_Doctor:SCREEN-VALUE = ENTRY(1, LC_Work)
            LC_Doctor = ENTRY(2, LC_Work)
            LC_Doctor:SCREEN-VALUE = LC_Doctor.
  END.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Doctor MAIN-FRAME
ON LEAVE OF LI_Doctor IN FRAME MAIN-FRAME /* Doctor */
DO:
   ASSIGN LI_Doctor.
   IF LI_Doctor = 0 THEN DO:
      ASSIGN LC_Doctor = ""
             LC_Doctor:SCREEN-VALUE = LC_Doctor.
      RETURN.
   END.
   FIND PERSONS WHERE PERSONS.PIN = LI_Doctor NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Invalid Doctor PIN" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Doctor = {incl\FullName.i}
          LC_Doctor:SCREEN-VALUE = LC_Doctor.
   IF PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "Doctor Status Must Be NORMAL."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF INDEX(PERSONS.Word_index, "#D") = 0 THEN DO:
      MESSAGE LC_Doctor "is NOT a Doctor!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Hospital
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Hospital MAIN-FRAME
ON HELP OF LI_Hospital IN FRAME MAIN-FRAME /* H/C PIN */
DO:
  ASSIGN LC_Work = "".
  RUN help\Persons.w (no, "H", INPUT-OUTPUT LC_Work).
  IF LC_Work <> "" THEN DO:
     ASSIGN LI_Hospital:SCREEN-VALUE = ENTRY(1, LC_Work)
            LC_Hospital = ENTRY(2, LC_Work)
            LC_Hospital:SCREEN-VALUE = LC_Hospital.
  END.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Hospital MAIN-FRAME
ON LEAVE OF LI_Hospital IN FRAME MAIN-FRAME /* H/C PIN */
DO:
   ASSIGN LI_Hospital.
   IF LI_Hospital = 0 THEN DO:
      ASSIGN LC_Hospital = ""
             LC_Hospital:SCREEN-VALUE = LC_Hospital
             LD_Admission = ?
             LD_Admission:SENSITIVE = no
             LD_Admission:SCREEN-VALUE = ""
             LD_Discharge = ?
             LD_Discharge:SENSITIVE = no
             LD_Discharge:SCREEN-VALUE = "".
      RETURN.
   END.
   FIND PERSONS WHERE PERSONS.PIN = LI_Hospital NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Invalid Health Care Provider PIN" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Hospital = {incl\FullName.i}
          LC_Hospital:SCREEN-VALUE = LC_Hospital.
   IF PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "Health Care Provider Status Must Be NORMAL."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF NOT (SUBSTR(PERSONS.BA_Code,1,3) = "621" OR
           SUBSTR(PERSONS.BA_Code,1,3) = "622") THEN DO:
      MESSAGE LC_Hospital "is NOT a Health Care Provider!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF (SUBSTR(PERSONS.BA_Code,1,3) = "622") THEN DO:
      ASSIGN LD_Admission:SENSITIVE = yes
             LD_Discharge:SENSITIVE = yes
             LD_Admission = CLAIMS.DateOccured.
      DISPLAY LD_Admission WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN LD_Admission:SENSITIVE = no
             LD_Discharge:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Pending
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Pending MAIN-FRAME
ON VALUE-CHANGED OF LL_Pending IN FRAME MAIN-FRAME /* has Pending Claims */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ShowAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowAll MAIN-FRAME
ON VALUE-CHANGED OF LL_ShowAll IN FRAME MAIN-FRAME /* Show ALL */
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UpdateDeductible
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UpdateDeductible MAIN-FRAME
ON VALUE-CHANGED OF LL_UpdateDeductible IN FRAME MAIN-FRAME /* Re-Compute Deductible */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TMPL-BRW
&Scoped-define SELF-NAME TMPL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TMPL-BRW MAIN-FRAME
ON ENTRY OF TMPL-BRW IN FRAME MAIN-FRAME
DO:
    {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TMPL-BRW-2
&Scoped-define SELF-NAME TMPL-BRW-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TMPL-BRW-2 MAIN-FRAME
ON ENTRY OF TMPL-BRW-2 IN FRAME MAIN-FRAME
DO:
    {\dqprog\incl\tm-fixavc.i}.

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


&Scoped-define BROWSE-NAME CVR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
ASSIGN LI_CurDec = INTEGER(ENTRY(3,LC_Work)).
FIND PERSONS WHERE PERSONS.PIN = CLAIMS.PIN NO-LOCK NO-ERROR.
IF AVAILABLE PERSONS THEN DO:
   ASSIGN LC_InsGender = PERSONS.Gender.
   IF PERSONS.DOB_Year = 0 THEN 
      LI_Age = 0.
   ELSE DO:
      LD_InsDOB = DATE((IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month),
                       (IF PERSONS.DOB_Day = 0 THEN 1 ELSE PERSONS.DOB_Day),
                       PERSONS.DOB_Year) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN 
         LI_Age = 0.
      ELSE DO:
         RUN lib\Get-Age.p (LD_InsDOB, CLAIMS.DateOccured, "0", OUTPUT LI_Age).
      END.
   END.
END.
RUN lib\GetPName.p (CLAIMS.PIN, no, OUTPUT LC_Insured).

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN CRLF          = chr(13) + chr(10)
          LI_PolSerNo   = POLCOM.Pol_SerNo
          LC_Product    = POLCOM.Product
          LI_StrNo      = POLCOM.Str_no
          LI_ClaimSerNo = CLAIMS.ClaimSerNo
          LD_ClaimedAmt = CLAIMS.ClaimedAmt.
   RUN SetFrame.
   RUN enable_UI.
   IF PC_Action = "View" THEN DO:
      DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
      ASSIGN Btn_Cancel:LABEL = "Done".
   END.
   WAIT-FOR CHOOSE OF Btn_OK     IN FRAME {&FRAME-NAME}
         OR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeTotals MAIN-FRAME 
PROCEDURE ComputeTotals :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LD_Deductible   AS DEC      NO-UNDO.
DEF VAR LD_SSAmount     AS DEC      NO-UNDO.
DEF VAR LC_Warning      AS CHAR     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotalClaimed = 0
          LD_TotalDeductible = 0
          LD_TotalSS         = 0
          LC_Errors  = ""
          LC_Warning = "".
   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.RecType = "3",
       EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                    AND CODES.Code     = T-CLAIMRI.CoverClass NO-LOCK
       BREAK BY CODES.Eng_Short:
       IF FIRST-OF(CODES.Eng_Short) THEN DO:
          FIND TB-CLAIMRI WHERE TB-CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                            AND TB-CLAIMRI.RecType    = "1"
                            AND TB-CLAIMRI.CoverClass = CODES.Eng_Short NO-ERROR.
          ASSIGN TB-CLAIMRI.ClaimedAmt = 0
                 TB-CLAIMRI.Deductible = 0
                 LD_SSAmount = 0.
          FIND T_POLATM WHERE T_POLATM.Pol_SerNo = LI_PolSerNo
                          AND T_POLATM.SMA_No    = LI_SMANo
                          AND T_POLATM.Cover     = CODES.Eng_Short NO-LOCK NO-ERROR.
       END.

       IF LC_InsGender <> "" AND 
          T-CLAIMRI.ClaimedAmt > 0 AND
          T-CLAIMRI.RIAction <> "" AND
          T-CLAIMRI.RIAction <> LC_InsGender THEN DO:
          ASSIGN LC_Errors = LC_Errors + CRLF +
                             "- Gender Discrepancy for Item: " + CODES.Eng_Full.
       END.
          
       IF AVAILABLE T_POLATM THEN DO:
          IF T-CLAIMRI.ClaimedAmt = 0 THEN DO:
             ASSIGN T-CLAIMRI.Deductible = 0
                    T-CLAIMRI.SumInsured = 0.
          END.
          ELSE DO:
            CASE T_POLATM.Deduct_Mode:
                 WHEN "0" THEN LD_Deductible = 0.
                 WHEN "1" THEN DO:            /* % of Claim Amount */
                      LD_Deductible = MAXIMUM(ROUND((T-CLAIMRI.ClaimedAmt - T-CLAIMRI.SumInsured) * T_POLATM.Deduct_Pct / 100, LI_CurDec),
                                                    T_POLATM.Deduct_Min).
                  END.
                 WHEN "2" THEN DO:            /* % of Sum Insured */
                      LD_Deductible = MINIMUM(MAXIMUM(ROUND(T_POLATM.SI_Amt * T_POLATM.Deduct_Pct / 100, LI_CurDec),
                                                      T_POLATM.Deduct_Min),
                                              T-CLAIMRI.ClaimedAmt).
                  END.
            END CASE.
            IF LL_UpdateDeductible THEN DO:
               T-CLAIMRI.Deductible = LD_Deductible.
            END.
            ELSE DO:
               IF T-CLAIMRI.Deductible < LD_Deductible AND
                POLCOM.Src_of_Bus = "0" THEN DO:
                  LC_Warning = LC_Warning + CRLF +
                              "- " + CODES.Eng_Full + " Deductible < Required (" +
                                   PC_CYDes + " " + TRIM(STRING(LD_Deductible,">>>,>>>,>>>,>>9.99<")) + ")".
               END.
               ELSE DO:
                  IF T-CLAIMRI.Deductible > T-CLAIMRI.ClaimedAmt AND
                POLCOM.Src_of_Bus = "0" THEN DO:
                     LC_Errors = LC_Errors + CRLF +
                                 "- " + CODES.Eng_Full + " Deductible > Claimed Amount!".
                  END.
               END.
            END.
          END.
       END.
       IF T-CLAIMRI.SumInsured > T-CLAIMRI.ClaimedAmt THEN DO:
          LC_Errors = LC_Errors + CRLF +
                      "- " + CODES.Eng_Full + " SS Share > Claimed Amount!".
       END.
       IF (T-CLAIMRI.SumInsured + T-CLAIMRI.Deductible) > T-CLAIMRI.ClaimedAmt THEN DO:
          LC_Errors = LC_Errors + CRLF +
                      "- " + CODES.Eng_Full + " SS Share + Deductible > Claimed Amount!".
       END.
       ASSIGN LD_TotalClaimed    = LD_TotalClaimed    + T-CLAIMRI.ClaimedAmt
              LD_TotalDeductible = LD_TotalDeductible + T-CLAIMRI.Deductible
              LD_TotalSS         = LD_TotalSS         + T-CLAIMRI.SumInsured
              LD_SSAmount        = LD_SSAmount        + T-CLAIMRI.SumInsured
              TB-CLAIMRI.ClaimedAmt = TB-CLAIMRI.ClaimedAmt + T-CLAIMRI.ClaimedAmt
              TB-CLAIMRI.Deductible = TB-CLAIMRI.Deductible + T-CLAIMRI.Deductible + T-CLAIMRI.SumInsured.
       
       IF LAST-OF(CODES.Eng_Short) THEN DO:       
          IF NOT AVAILABLE T_POLATM THEN DO:
             IF TB-CLAIMRI.ClaimedAmt > 0 THEN
                ASSIGN LC_Errors = LC_Errors + CRLF + 
                                   "- Cover: " + TB-CLAIMRI.CoverClass + " is NOT Covered!".
          END.
          ELSE DO:
             ASSIGN TB-CLAIMRI.Path_Seq = T_POLATM.Path_Seq.
             IF TB-CLAIMRI.ClaimedAmt = 0 THEN DO:
                ASSIGN TB-CLAIMRI.Deductible = 0
                       TB-CLAIMRI.SumInsured = 0.
             END.
             ELSE DO:
                ASSIGN TB-CLAIMRI.SumInsured = T_POLATM.SI_Amt.
                CASE T_POLATM.Deduct_Mode:
                     WHEN "0" THEN LD_Deductible = 0.
                     WHEN "1" THEN DO:            /* % of Claim Amount */
                          LD_Deductible = MAXIMUM(ROUND((TB-CLAIMRI.ClaimedAmt - LD_SSAmount) * T_POLATM.Deduct_Pct / 100, LI_CurDec),
                                                        T_POLATM.Deduct_Min).
                      END.
                     WHEN "2" THEN DO:            /* % of Sum Insured */
                          LD_Deductible = MINIMUM(MAXIMUM(ROUND(T_POLATM.SI_Amt * T_POLATM.Deduct_Pct / 100, LI_CurDec),
                                                        T_POLATM.Deduct_Min),
                                                  TB-CLAIMRI.ClaimedAmt).
                      END.
                END CASE.
                IF LL_UpdateDeductible THEN DO:
                   TB-CLAIMRI.Deductible = LD_SSAmount + LD_Deductible.
                END.
                ELSE DO:
                   IF TB-CLAIMRI.Deductible < LD_Deductible THEN DO:
                      LC_Warning = LC_Warning + CRLF +
                                  "- Cover: " + T_POLATM.Cover + " Deductible < Required (" +
                                   PC_CYDes + " " + TRIM(STRING(LD_Deductible,">>>,>>>,>>>,>>9.99<")) + ")".
                   END.
                   ELSE DO:
                      IF TB-CLAIMRI.Deductible > TB-CLAIMRI.ClaimedAmt THEN DO:
                         LC_Errors = LC_Errors + CRLF +
                               "- Cover: " + T_POLATM.Cover + " Deductible > Claimed Amount!".
                      END.
                   END.
                END.
                IF (TB-CLAIMRI.ClaimedAmt - TB-CLAIMRI.Deductible) > T_POLATM.SI_Amt THEN DO:
                   LC_Errors = LC_Errors + CRLF +
                               "- Cover: " + T_POLATM.Cover + " Exceeding Sum Insured!".
                END.
                
             END.
          END.
       END.
   END.
             
   DISPLAY LD_TotalClaimed
           LD_TotalDeductible
           LD_TotalSS
      WITH FRAME MAIN-FRAME.
   IF LC_Warning <> "" THEN DO:
      MESSAGE LC_Warning
         VIEW-AS ALERT-BOX WARNING.
   END.

   IF LC_Errors <> "" THEN DO:
      MESSAGE LC_Errors
         VIEW-AS ALERT-BOX ERROR.
      IF NOT CLAIMS.XGracia THEN 
         RETURN "ERROR".
      ELSE 
         RETURN "".
   END.
   
   TMPL-BRW:REFRESH().   
   OPEN QUERY TMPL-BRW-2
          FOR EACH PRODTMPL  WHERE PRODTMPL.Product = LC_Product
                               AND PRODTMPL.Str_No = LI_StrNo NO-LOCK,
              EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimSerNo = LI_ClaimSerNo
                               AND T-CLAIMRI.RecType  = "1"
                               AND T-CLAIMRI.CoverClass  = PRODTMPL.Cover NO-LOCK,
              EACH COVERAGE OF PRODTMPL NO-LOCK
                BY PRODTMPL.Order.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeUsage MAIN-FRAME 
PROCEDURE ComputeUsage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Pending = no.
   FOR EACH B_CLAIMS  WHERE B_CLAIMS.PIN         = CLAIMS.PIN
                        AND B_CLAIMS.Product     = CLAIMS.Product
                        AND B_CLAIMS.Policy_No   = CLAIMS.Policy_No
                        AND B_CLAIMS.ClaimSerno  < CLAIMS.ClaimSerNo
                        AND B_CLAIMS.DateOccured >= POLCOM.Inception
                        AND B_CLAIMS.DateOccured < POLCOM.Expiry USE-INDEX CLMBYPIN NO-LOCK,
       EACH CLAIMRI   WHERE CLAIMRI.ClaimSerNo = B_CLAIMS.ClaimSerNo
                        AND CLAIMRI.RecType    = "3" NO-LOCK,
       EACH CODES     WHERE CODES.Tbl_Name = "_MED-CLAIM"
                        AND CODES.Code     = CLAIMRI.CoverClass NO-LOCK:

       FIND T-CLAIMRI WHERE T-CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND T-CLAIMRI.RecType    = "3"
                        AND T-CLAIMRI.CoverClass = CLAIMRI.CoverClass.
       IF NOT AVAILABLE T-CLAIMRI THEN NEXT.
       ASSIGN T-CLAIMRI.RecovEval = T-CLAIMRI.RecovEval + (IF CODES.Frn_Short = "Count" THEN 1 ELSE 0)
              T-CLAIMRI.ClaimPaid = T-CLAIMRI.ClaimPaid + 
                                    (CLAIMRI.ClaimEval - CLAIMRI.Recovered)
              LL_Pending = LL_Pending OR (B_CLAIMS.ClaimStatus = "1").
       FIND TT_POLATM WHERE TT_POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
                        AND TT_POLATM.SMA_No     = 1
                        AND TT_POLATM.Cover      = CODES.Eng_Short NO-ERROR.
       IF AVAILABLE TT_POLATM THEN DO:
          ASSIGN TT_POLATM.Prm_Rate = TT_POLATM.Prm_Rate + 
                                      (CLAIMRI.ClaimEval + CLAIMRI.FeesEval - CLAIMRI.Recovered).
       END.
   END.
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
  DISPLAY LI_Hospital LC_Hospital LD_Admission LD_Discharge LI_Doctor LC_Doctor 
          LI_NbrDays LC_ClaimCode LC_Disease LC_Insured LL_ShowAll LC_Show 
          LD_ClaimedAmt LD_TotalSS LD_TotalDeductible LD_TotalClaimed 
          LL_UpdateDeductible LL_Pending 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.XGracia 
      WITH FRAME MAIN-FRAME.
  ENABLE LI_Hospital LD_Admission LD_Discharge LI_Doctor LC_ClaimCode 
         LC_Disease LL_ShowAll LC_Show LD_ClaimedAmt TMPL-BRW LIMITS-BRW 
         CLAIMS.XGracia LL_UpdateDeductible CVR-BRW Bn_ClaimDetails 
         Bn_Attachments LL_Pending Bn_Validate Btn_Cancel TMPL-BRW-2 
         Bn_Claimants 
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
   IF LC_Show = "ALL" THEN DO:
      IF LL_ShowAll THEN DO:
         TMPL-BRW:TOOLTIP = "ALL Claim Items".
         OPEN QUERY TMPL-BRW 
                FOR EACH T-CLAIMRI NO-LOCK,
                    EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                                 AND CODES.Code = T-CLAIMRI.CoverClass NO-LOCK.
      END.
      ELSE DO:
         TMPL-BRW:TOOLTIP = "All Claimed Items Only".
         OPEN QUERY TMPL-BRW 
                FOR EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimedAmt > 0 NO-LOCK,
                    EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                                 AND CODES.Code = T-CLAIMRI.CoverClass NO-LOCK.
      END.
   END.
   ELSE DO:
      IF LL_ShowAll THEN DO:
         TMPL-BRW:TOOLTIP = "All " + (IF LC_Show = "MEDIP" THEN "I/P" ELSE "O/P") + " Items Only".
         OPEN QUERY TMPL-BRW 
                FOR EACH T-CLAIMRI NO-LOCK,
                    EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                                 AND CODES.Code = T-CLAIMRI.CoverClass 
                                 AND CODES.Eng_Short = LC_Show NO-LOCK.
      END.
      ELSE DO:
         TMPL-BRW:TOOLTIP = (IF LC_Show = "MEDIP" THEN "I/P" ELSE "O/P") + " Claimed Items Only".
         OPEN QUERY TMPL-BRW 
                FOR EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimedAmt > 0 NO-LOCK,
                    EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                                 AND CODES.Code = T-CLAIMRI.CoverClass 
                                 AND CODES.Eng_Short = LC_Show NO-LOCK.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveData MAIN-FRAME 
PROCEDURE SaveData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_ClassTotalClaim  AS DEC      NO-UNDO.
DEF VAR LD_ClassTotalDeduct AS DEC      NO-UNDO.
DEF VAR LD_ClassSumAtRisk   AS DEC      NO-UNDO.
DEF VAR LC_Classes          AS CHAR     NO-UNDO.
DEF VAR LI_PathSeq          AS INT      NO-UNDO.

ASSIGN LC_Classes = "".

UPDATE-CLAIM:
DO TRANSACTION
   ON ERROR  UNDO UPDATE-CLAIM,  RETURN "ERROR"
   ON ENDKEY UNDO UPDATE-CLAIM,  RETURN "ERROR"
   ON QUIT   UNDO UPDATE-CLAIM,  RETURN "ERROR"
   ON STOP   UNDO UPDATE-CLAIM,  RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.RecType    = "3"
                        AND T-CLAIMRI.ClaimedAmt > 0 NO-LOCK:
       FIND CLAIMRI   WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND CLAIMRI.RecType    = "3"
                        AND CLAIMRI.CoverClass = T-CLAIMRI.CoverClass 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE CLAIMRI THEN DO:
          IF LOCKED CLAIMRI THEN DO:
             MESSAGE "Claim is Locked by Another User," SKIP
                     "      Please Try Later."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO UPDATE-CLAIM, RETURN "ERROR".
          END.
          CREATE CLAIMRI.
          ASSIGN CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                 CLAIMRI.RecType    = "3"
                 CLAIMRI.CoverClass = T-CLAIMRI.CoverClass.
       END.
       ASSIGN CLAIMRI.ClaimedAmt  = T-CLAIMRI.ClaimedAmt
              CLAIMRI.Deductible  = T-CLAIMRI.Deductible
              CLAIMRI.SumInsured  = T-CLAIMRI.SumInsured.
   END.

   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.RecType    = "3"
                        AND T-CLAIMRI.ClaimedAmt = 0 NO-LOCK:
       FIND CLAIMRI   WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND CLAIMRI.RecType    = "3"
                        AND CLAIMRI.CoverClass = T-CLAIMRI.CoverClass 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE CLAIMRI THEN DO:
          IF CLAIMRI.ClaimEval = 0 AND
             CLAIMRI.ClaimPaid = 0 AND
             CLAIMRI.FeesEval  = 0 AND 
             CLAIMRI.FeesPaid  = 0 AND
             CLAIMRI.RecovEval = 0 AND
             CLAIMRI.Recovered = 0 THEN DO:
             DELETE CLAIMRI.
          END.
          ELSE DO:
             IF CLAIMRI.ClaimPaid > 0 OR
                CLAIMRI.Recovered > 0 THEN DO:
                FIND CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" 
                             AND CODES.Code = CLAIMRI.CoverClass NO-LOCK NO-ERROR.
                LC_Work = (IF AVAILABLE CODES THEN CODES.Eng_Full ELSE CLAIMRI.CoverClass).
                MESSAGE "Claim Item:" LC_Work "has a ZERO Claimed Amount with:" SKIP(1)
                        " - Claims Already Paid:" STRING(CLAIMRI.ClaimPaid,">>>,>>>,>>>,>>9.99<") SKIP(1)
                        " - Recovered on Claim:"  STRING(CLAIMRI.Recovered,">>>,>>>,>>>,>>9.99<") SKIP(1)
                        "                     Invalid Operation!"
                   VIEW-AS ALERT-BOX INFORMATION.
                UNDO UPDATE-CLAIM, RETURN "ERROR".
             END.
          END.
       END.
       ELSE DO:
          IF LOCKED CLAIMRI THEN DO:
             MESSAGE "Claim Rec. is Locked by Another User," SKIP
                     "      Please Try Later."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO UPDATE-CLAIM, RETURN "ERROR".
          END.
       END.
   END.

   /* CREATE Cover Records */
   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.RecType    = "1"
                        AND T-CLAIMRI.ClaimedAmt > 0 NO-LOCK:
       FIND CLAIMRI   WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND CLAIMRI.RecType    = "1"
                        AND CLAIMRI.CoverClass = T-CLAIMRI.CoverClass 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE CLAIMRI THEN DO:
          IF LOCKED CLAIMRI THEN DO:
             MESSAGE "Claim is Locked by Another User," SKIP
                     "      Please Try Later."
                VIEW-AS ALERT-BOX ERROR.
             UNDO UPDATE-CLAIM, RETURN "ERROR".
          END.
          CREATE CLAIMRI.
          ASSIGN CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                 CLAIMRI.RecType    = "1"
                 CLAIMRI.CoverClass = T-CLAIMRI.CoverClass.
       END.
       ASSIGN CLAIMRI.ClaimedAmt  = T-CLAIMRI.ClaimedAmt
              CLAIMRI.Deductible  = T-CLAIMRI.Deductible
              CLAIMRI.SumInsured  = T-CLAIMRI.SumInsured.
   END.
   
   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.RecType    = "1"
                        AND T-CLAIMRI.ClaimedAmt = 0 NO-LOCK:
       FIND CLAIMRI   WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND CLAIMRI.RecType    = "1"
                        AND CLAIMRI.CoverClass = T-CLAIMRI.CoverClass 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE CLAIMRI THEN DO:
          IF CLAIMRI.ClaimEval = 0 AND
             CLAIMRI.ClaimPaid = 0 AND
             CLAIMRI.FeesEval  = 0 AND 
             CLAIMRI.FeesPaid  = 0 AND
             CLAIMRI.RecovEval = 0 AND
             CLAIMRI.Recovered = 0 THEN DO:
             DELETE CLAIMRI.
          END.
          ELSE DO:
             IF CLAIMRI.ClaimPaid > 0 OR
                CLAIMRI.Recovered > 0 THEN DO:
                MESSAGE "Cover:" CLAIMRI.CoverClass "has a ZERO Claimed Amount with:" SKIP(1)
                        " - Claims Already Paid:" STRING(CLAIMRI.ClaimPaid,">>>,>>>,>>>,>>9.99<") SKIP(1)
                        " - Recovered on Claim:"  STRING(CLAIMRI.Recovered,">>>,>>>,>>>,>>9.99<") SKIP(1)
                        "                     Invalid Operation!"
                   VIEW-AS ALERT-BOX ERROR.
                UNDO UPDATE-CLAIM, RETURN "ERROR".
             END.
          END.
       END.
       ELSE DO:
          IF LOCKED CLAIMRI THEN DO:
             MESSAGE "Claim Rec. is Locked by Another User," SKIP
                     "      Please Try Later."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO UPDATE-CLAIM, RETURN "ERROR".
          END.
       END.
   END.

   /* CREATE R/I Records */
   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.RecType    = "1"
                        AND T-CLAIMRI.ClaimedAmt > 0 NO-LOCK,
       EACH PRODTMPL WHERE PRODTMPL.Product = LC_Product
                       AND PRODTMPL.Str_No  = LI_StrNo
                       AND PRODTMPL.Cover   = T-CLAIMRI.CoverClass NO-LOCK
       BREAK BY (PRODTMPL.Class_Code):
       IF FIRST-OF(PRODTMPL.Class_Code) THEN DO:
          FIND FIRST CESSION WHERE CESSION.Product    = LC_Product
                         AND CESSION.Policy_No  = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                         AND CESSION.CSerNo     = POLCOM.Policy_Seq * 100
                         AND CESSION.Rec_Sign   = "0"    /* Premium */
                         AND CESSION.Class_Code = PRODTMPL.Class_Code
                          NO-LOCK NO-ERROR.
          IF NOT AVAILABLE CESSION THEN DO:
             ASSIGN LC_Errors = LC_Errors + CRLF +
                                "- Class: " + T-CLAIMRI.CoverClass + " No R/I Cession was Found!".
                    LI_PathSeq = 0.
             IF POLCOM.OldSystem THEN DO:
                MESSAGE "No R/I Cession Record was Found!" SKIP(1)
                        "You Need to Create a Manual Cession" SKIP
                        "Before Proceeding with Claim Processing"
                   VIEW-AS ALERT-BOX ERROR.
             END.
             ELSE DO:
                MESSAGE "No R/I Cession Record was Found!" SKIP(1)
                        "Someone Messed up the Database!" SKIP
                   VIEW-AS ALERT-BOX ERROR.
             END.
             UNDO UPDATE-CLAIM, RETURN "ERROR".
          END.
          ELSE DO:
            ASSIGN LI_PathSeq = CESSION.Path_Seq.
          END.
          ASSIGN LD_ClassTotalClaim  = 0
                 LD_ClassTotalDeduct = 0
                 LD_ClassSumAtRisk   = 0.
       END.

       ASSIGN LD_ClassTotalClaim  = LD_ClassTotalClaim  + T-CLAIMRI.ClaimedAmt
              LD_ClassTotalDeduct = LD_ClassTotalDeduct + T-CLAIMRI.Deductible
              LD_ClassSumAtRisk   = LD_ClassSumAtRisk   +
                            (IF PRODTMPL.SAR_Formula = "0" 
                                    THEN T-CLAIMRI.SumInsured ELSE 0).

       IF LAST-OF(PRODTMPL.Class_Code) THEN DO:
          ASSIGN LC_Classes = LC_Classes + "," + PRODTMPL.CLass_Code.
          FIND CLAIMRI WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo
                         AND CLAIMRI.RecType    = "2"
                         AND CLAIMRI.CoverClass = PRODTMPL.CLass_Code
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE CLAIMRI THEN DO:
             IF LOCKED CLAIMRI THEN DO:
                MESSAGE "Claim R/I Record is Locked by Another User," SKIP
                        "           Please Try Later."
                   VIEW-AS ALERT-BOX INFORMATION.
                UNDO UPDATE-CLAIM, RETURN "ERROR".
             END.
             CREATE CLAIMRI.
             ASSIGN CLAIMRI.ClaimSerNo = LI_ClaimSerNo
                    CLAIMRI.RecType    = "2"
                    CLAIMRI.CoverClass = PRODTMPL.CLass_Code
                    CLAIMRI.Path_Seq   = LI_PathSeq
                    CLAIMRI.SumInsured = CESSION.Sum_at_Risk.
             /* DISABLED TO KEEP Same Path_Seq as CESSION
             FIND RIPATH WHERE RIPATH.Class_Code = PRODTMPL.CLass_Code
                           AND RIPATH.Path_Seq   = LI_PathSeq NO-LOCK NO-ERROR.
             IF NOT AVAILABLE RIPATH THEN DO:
                MESSAGE "R/I Path Record:" 
                         PRODTMPL.Class_Code + "-" + STRING(LI_PathSeq,"999") 
                         "was NOT Found!" SKIP
                   VIEW-AS ALERT-BOX ERROR.
                UNDO UPDATE-CLAIM, RETURN "ERROR".
             END.
             IF NOT RIPATH.UY_Based THEN DO:
                FIND FIRST RIPATH WHERE RIPATH.Class_Code = PRODTMPL.Class_Code NO-LOCK NO-ERROR.
                IF NOT AVAILABLE RIPATH THEN DO:
                   MESSAGE "Cannot Find a R/I Path Record for:" 
                            PRODTMPL.Class_Code SKIP
                      VIEW-AS ALERT-BOX ERROR.
                   UNDO UPDATE-CLAIM, RETURN "ERROR".
                END.
                ASSIGN LI_PathSeq       = RIPATH.Path_Seq
                       CLAIMRI.Path_Seq = LI_PathSeq.
             END.
             */
          END.
          ASSIGN CLAIMRI.ClaimedAmt  = LD_ClassTotalClaim
                 CLAIMRI.Deductible  = LD_ClassTotalDeduct. /*
                 CLAIMRI.SumInsured  = LD_ClassSumAtRisk. */
       END.
   END.

   ASSIGN LC_Classes = SUBSTR(LC_Classes,2)
          LI_Work    = NUM-ENTRIES(LC_Classes).
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = LI_ClaimSerNo      
                      AND CLAIMRI.RecType    = "2"
                      AND CLAIMRI.CoverClass = LC_Work NO-LOCK:
       IF LOOKUP(CLAIMRI.CoverClass, LC_Classes) > 0 THEN NEXT.
       IF CLAIMRI.ClaimEval = 0 AND
          CLAIMRI.ClaimPaid = 0 AND
          CLAIMRI.FeesEval  = 0 AND 
          CLAIMRI.FeesPaid  = 0 AND
          CLAIMRI.RecovEval = 0 AND
          CLAIMRI.Recovered = 0 THEN DO:
          FIND B-CLAIMRI WHERE RECID(B-CLAIMRI) = RECID(CLAIMRI)
                         EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF AVAILABLE B-CLAIMRI THEN
             DELETE B-CLAIMRI.
          ELSE DO:
             MESSAGE "Claim R/I Rec. is Locked by Another User," SKIP
                     "      Please Try Later."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO UPDATE-CLAIM, RETURN "ERROR".
          END.
       END.
       ELSE DO:
          IF CLAIMRI.ClaimPaid > 0 OR
             CLAIMRI.Recovered > 0 OR
             CLAIMRI.FeesPaid  > 0 THEN DO:
             MESSAGE "Class:" T-CLAIMRI.CoverClass "has an Invalid NIL Claimed Amount!" SKIP(1)
                     "Although it has Committed Claim Transaction Amounts!" SKIP(1)
                     "You may Not Delete a Claimed Amount after" SKIP
                     "a Transaction has been Done on the Claim!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             UNDO UPDATE-CLAIM, RETURN "ERROR".       
          END.
       END.
   END.

   /* UPDATE CLAIMS Record */
   FIND CLAIMS WHERE CLAIMS.ClaimSerNo = LI_ClaimSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CLAIMS THEN DO:
      MESSAGE "Claim Record is Locked by Another User," SKIP
              "           Please Try Later."
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO UPDATE-CLAIM, RETURN "ERROR".
   END.
   /* CLAIMS.MedIndex Structure: HC:# DR:# DC:Code AD:Date DS:Date #D:Nbr #S:x AG:# */
   ASSIGN CLAIMS.MedIndex = "HC:" + TRIM(STRING(LI_Hospital,">>>>>>>9")) + " " +
                            "DR:" + TRIM(STRING(LI_DOCTOR,">>>>>>>9"))   + " " +
                            "DC:" + (IF LC_ClaimCode = "" THEN "_" ELSE LC_ClaimCode) + " " + 
                            "AD:" + (IF LD_Admission <> ? THEN STRING(LD_Admission,"99/99/9999") ELSE "_") + " " +
                            "DS:" + (IF LD_Discharge <> ? THEN STRING(LD_Discharge,"99/99/9999") ELSE "_") + " " +
                            "#D:" + TRIM(STRING(LI_NbrDays,">>>>>>9")) + " " +
                            "#S:" + (IF LC_InsGender =""  THEN "_" ELSE LC_InsGender) + " " +
                            "AG:" + TRIM(STRING(LI_Age,">>9"))
          CLAIMS.ClaimedAmt  = LD_TotalClaimed
          CLAIMS.Deductible  = LD_TotalDeductible
          CLAIMS.CLaimErrors = SUBSTR(LC_Errors,2).
   FIND CLAIMS WHERE CLAIMS.ClaimSerNo = LI_ClaimSerNo NO-LOCK NO-ERROR.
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
DEF VAR LC_IPPlan  AS CHAR   NO-UNDO.
DEF VAR LC_OPPlan  AS CHAR   NO-UNDO.
DEF VAR LI_IPClass AS INT    NO-UNDO.
DEF VAR LI_OPCode  AS INT    NO-UNDO.
DEF VAR i          AS INT    NO-UNDO.
/* CLAIMS.MedIndex Structure: HC:# DR:# DC:Code AD:Date DS:Date #D:Nbr */
DO WITH FRAME MAIN-FRAME:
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
   IF LC_ClaimCode = "_" OR
      LC_ClaimCode = "" THEN
      ASSIGN LC_ClaimCode = ""
             LC_Disease   = "Unknown".
   ELSE
      RUN lib\GetFull.p ("MED-NSP", LC_ClaimCode, "0", no, OUTPUT LC_Disease).

   LI_SMANo = (IF PRODUCT.Group_Pol THEN 1 ELSE CLAIMS.SMA_No).
   FOR EACH POLATM WHERE POLATM.Pol_SerNo = LI_PolSerNo
                     AND POLATM.SMA_No    = LI_SMANo NO-LOCK:
       CREATE T_POLATM.
       BUFFER-COPY   POLATM
                TO T_POLATM.
   END.
   ASSIGN T-CLAIMRI.ClaimedAmt:LABEL IN BROWSE TMPL-BRW = " Claimed Amount/" + PC_CYDes + " "
          T-CLAIMRI.Deductible:LABEL IN BROWSE TMPL-BRW = " Deductible /" + PC_CYDes + " "          
          T-CLAIMRI.ClaimedAmt:LABEL IN BROWSE TMPL-BRW-2 = " Claimed Amount/" + PC_CYDes + " "
          T-CLAIMRI.Deductible:LABEL IN BROWSE TMPL-BRW-2 = " Deductible /" + PC_CYDes + " "
          TT_POLATM.Prm_Rate:LABEL IN BROWSE CVR-BRW = "Used so far/" + PC_CYDes
          T_LIMITS.Eng_Full:LABEL IN BROWSE LIMITS-BRW = " L i m i t  / " + PC_CYDes + " "
          T-CLAIMRI.Deductible:READ-ONLY IN BROWSE TMPL-BRW = yes
          T-CLAIMRI.ClaimedAmt:READ-ONLY IN BROWSE TMPL-BRW = (PC_Action = "View")
          T-CLAIMRI.SumInsured:READ-ONLY IN BROWSE TMPL-BRW = (PC_Action = "View")
          LD_ClaimedAmt:LABEL = "Totals/" + PC_CYDes
          LL_UpdateDeductible = (CLAIMS.Deductible = 0).

   FOR EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_No  = POLCOM.Str_No NO-LOCK:
       CREATE T-CLAIMRI.
       ASSIGN T-CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
              T-CLAIMRI.RecType    = "1"
              T-CLAIMRI.CoverClass = PRODTMPL.Cover
              T-CLAIMRI.ClaimedAmt = 0
              T-CLAIMRI.Deductible = 0.
       CREATE TT_POLATM.
       ASSIGN TT_POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
              TT_POLATM.SMA_No     = 1
              TT_POLATM.Class_Code = PRODTMPL.Order
              TT_POLATM.Cover      = PRODTMPL.Cover
              TT_POLATM.Prm_Rate   = 0.
   END.
   
   FOR EACH CLAIMRI   WHERE   CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo 
                        AND   CLAIMRI.RecType    = "1" NO-LOCK:
       FIND T-CLAIMRI WHERE T-CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND T-CLAIMRI.RecType    = "1"
                        AND T-CLAIMRI.CoverClass = CLAIMRI.CoverClass NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-CLAIMRI THEN DO:
          CREATE T-CLAIMRI.
       END.
       BUFFER-COPY   CLAIMRI 
                TO T-CLAIMRI.
   END.
   ASSIGN LD_TotalClaimed    = 0
          LD_TotalDeductible = 0
          LD_TotalSS         = 0.
   FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" NO-LOCK:
       IF NOT CAN-FIND(PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                                  AND PRODTMPL.Str_No  = POLCOM.Str_No
                                  AND PRODTMPL.Cover   = CODES.Eng_Short NO-LOCK)
          THEN NEXT.
       CREATE T-CLAIMRI.
       FIND CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                      AND CLAIMRI.RecType    = "3"
                      AND CLAIMRI.CoverClass = CODES.Code NO-LOCK NO-ERROR.
       IF AVAILABLE CLAIMRI THEN DO:
          BUFFER-COPY   CLAIMRI
                   TO T-CLAIMRI
               ASSIGN T-CLAIMRI.RIAction   = CODES.Repl_With
                      T-CLAIMRI.RecovEval  = 0
                      T-CLAIMRI.ClaimPaid  = 0.
          ASSIGN LD_TotalClaimed    = LD_TotalClaimed    + T-CLAIMRI.ClaimedAmt
                 LD_TotalDeductible = LD_TotalDeductible + T-CLAIMRI.Deductible
                 LD_TotalSS         = LD_TotalSS         + T-CLAIMRI.SumInsured.
       END.
       ELSE DO:
          ASSIGN T-CLAIMRI.ClaimSerNo  = CLAIMS.ClaimSerNo
                 T-CLAIMRI.RecType     = "3"
                 T-CLAIMRI.CoverClass  = CODES.Code
                 T-CLAIMRI.ClaimedAmt  = 0
                 T-CLAIMRI.Deductible  = 0
                 T-CLAIMRI.RecovEval   = 0
                 T-CLAIMRI.ClaimPaid   = 0
                 T-CLAIMRI.SumInsured  = 0
                 T-CLAIMRI.RIAction    = CODES.Repl_With.
       END.
   END.
   IF PRODUCT.Group_Pol AND
      PL_GrpOldNoData = no THEN DO:
      ASSIGN Bn_Exclusions:VISIBLE = yes
             Bn_Exclusions:SENSITIVE = yes.
      RUN insur\GrpSerNo.p (LI_PolSerNo, OUTPUT LI_GrpSerNo).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "Could Not Find Group Policy Record!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      
      FIND INSURED WHERE INSURED.Product   = "_GR"
                     AND INSURED.Policy_No = LI_GrpSerNo
                     AND INSURED.PIN       = CLAIMS.PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE INSURED THEN DO:
         MESSAGE "Could Not Find Insured's Record!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.

      RUN insur\claims\GetMbrSI.p (LI_PolSerNo, CLAIMS.DateOccured, CLAIMS.SMA_No, INSURED.Dep_no,
                                   OUTPUT LI_IPClass, OUTPUT LI_OPCode).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "Could Not Find Group Insured Record!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      FOR EACH PRODTRF WHERE PRODTRF.Product = CLAIMS.Product
                         AND PRODTRF.Str_No  = POLCOM.Proposal 
                         AND PRODTRF.YValue BEGINS "." NO-LOCK:
          CREATE T_LIMITS.
          ASSIGN T_LIMITS.Tbl_Name = "_MED-" + SUBSTR(PRODTRF.ZValue,1,1) + "DATA"
                 T_LIMITS.Code     = PRODTRF.YValue
                 i = (IF SUBSTR(PRODTRF.ZValue,1,1) = "I" THEN LI_IPClass ELSE LI_OPCode)
                 T_LIMITS.Eng_Full = (IF i > 0 
                                         THEN TRIM(STRING(PRODTRF.XValue[i],">>>,>>>,>>>,>>>"))
                                         ELSE "").
      END.
   END.
   ELSE DO:
      FIND FIRST MSMADEP WHERE MSMADEP.PRODUCT = POLCOM.Product
                           AND MSMADEP.Policy_No = POLCOM.Pol_Serno
                           AND MSMADEP.PIN    = CLAIMS.PIN NO-LOCK NO-ERROR.
      IF AVAILABLE MSMADEP THEN DO:
         ASSIGN LC_IPPlan  = SUBSTR(MSMADEP.IP_Class,1,1)
                LI_IPClass = INTEGER(SUBSTR(MSMADEP.IP_Class,2,1))
                LC_OPPlan  = SUBSTR(MSMADEP.OPCode,1,1)
                LI_OPCode  = INTEGER(SUBSTR(MSMADEP.OPCode,2,1)).

         FOR EACH PRODTRF WHERE PRODTRF.Product = "L-" + CLAIMS.Product
                            AND PRODTRF.Str_No  = POLCOM.Str_No NO-LOCK:
             IF PRODTRF.ZValue  = "I" + LC_IPPlan OR
                PRODTRF.ZValue  = "O" + LC_OPPlan THEN DO:
                CREATE T_LIMITS.
                ASSIGN T_LIMITS.Tbl_Name = "_MED-" + SUBSTR(PRODTRF.ZValue,1,1) + "DATA"
                       T_LIMITS.Code     = PRODTRF.YValue
                       i = (IF SUBSTR(PRODTRF.ZValue,1,1) = "I" THEN LI_IPClass ELSE LI_OPCode)
                       T_LIMITS.Eng_Full = TRIM(STRING(PRODTRF.XValue[i],">>>,>>>,>>>,>>>")).
             END.
         END.
      END.
   END.
   FOR EACH T_LIMITS,
       EACH CODES OF T_LIMITS NO-LOCK:
       ASSIGN T_LIMITS.Arb_Short = CODES.Arb_Short.
   END.
   RUN ComputeUsage.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowGrpDpn MAIN-FRAME 
PROCEDURE ShowGrpDpn :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
          LC_Program  = "insur\group\GrpDpn.w"
          LC_Program  = GetProgram(LC_Program, GL_Develop).

   FIND GROUPS WHERE GROUPS.Grp_SerNo = POLCOM.Proposal NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GROUPS THEN RETURN "ERROR".
   FIND FIRST GRPPOL OF GROUPS NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GRPPOL THEN RETURN "ERROR".
   FIND FIRST MSMADEP WHERE MSMADEP.Product = "_GR"
                  AND MSMADEP.Policy_No = GROUPS.Grp_SerNo
                  AND MSMADEP.PIN = CLAIMS.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE MSMADEP THEN RETURN "ERROR".
   FIND FIRST GRPMBR  WHERE GRPMBR.Grp_SerNo  = GROUPS.Grp_SerNo
                        AND GRPMBR.Grp_CertNo = MSMADEP.CertNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GRPMBR THEN RETURN "ERROR".
   
   RUN VALUE(LC_Program) ("View", 
                          BUFFER GROUPS,
                          BUFFER GRPPOL,
                          BUFFER GRPMBR,
                          RECID(MSMADEP),
                          OUTPUT LL_Work).
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowGrpMbr MAIN-FRAME 
PROCEDURE ShowGrpMbr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
          LC_Program  = "insur\group\GrpDpn.w"
          LC_Program  = GetProgram(LC_Program, GL_Develop).

   FIND GROUPS WHERE GROUPS.Grp_SerNo = POLCOM.Proposal NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GROUPS THEN RETURN "ERROR".
   FIND FIRST GRPPOL OF GROUPS NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GRPPOL THEN RETURN "ERROR".
   FIND FIRST GRPMBR  WHERE GRPMBR.Grp_SerNo  = GROUPS.Grp_SerNo
                        AND GRPMBR.PIN = CLAIMS.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GRPMBR THEN RETURN "ERROR".
   
   RUN VALUE(LC_Program) ("View", 
                          BUFFER GROUPS,
                          BUFFER GRPPOL,
                          RECID(GRPMBR),
                          OUTPUT LL_Work).
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SpecialClauses MAIN-FRAME 
PROCEDURE SpecialClauses :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR VOID-HANDLE     AS WIDGET-HANDLE  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
          LC_Program  = "insur\PolSpcl.w"
          LC_Program  = GetProgram(LC_Program, GL_Develop)
          LC_Work     = "View"
          VOID-HANDLE = ?.
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Could not Find PIN:" POLCOM.PIN SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   {insur\SeekProdStr.i}
   /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                  AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR. */
   IF NOT AVAILABLE PRODSTR THEN DO:
      MESSAGE "Could not Strategy:" POLCOM.Product "-" POLCOM.Str_No SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RUN VALUE(LC_Program) (BUFFER POLCOM,
                          BUFFER PERSONS,
                          BUFFER PRODUCT,
                          BUFFER PRODSTR,
                          LC_Work,
                          VOID-HANDLE).
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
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
   ASSIGN LC_Disease LD_Admission LD_Discharge 
          LI_Doctor  LI_Hospital  LI_NbrDays.
   IF LI_Hospital = 0 AND
      LI_Doctor = 0 THEN DO:
      MESSAGE "Health Care Provider &/or Doctor must be Defined!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LI_Hospital > 0 THEN DO: 
      IF LD_Discharge:SENSITIVE AND
         LD_Admission = ? THEN DO:
         MESSAGE "Admission Date is Mandatory!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF LD_Discharge:SENSITIVE AND 
         (LD_Discharge <> ? AND
          LD_Admission > LD_Discharge) THEN DO:
         MESSAGE "Admission / Discharge Dates are Incorrect!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   
   IF LD_ClaimedAmt = 0 THEN DO:
      MESSAGE "Claimed Amount is Nil!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RUN ComputeTotals.
   IF LD_ClaimedAmt <> LD_TotalClaimed THEN DO:
      MESSAGE "Total Claimed Amount Differs from" SKIP
              "Sum of Claimed Amounts by Benefit!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetDeductible MAIN-FRAME 
FUNCTION GetDeductible RETURNS CHARACTER
  ( PI_PolSerNo AS INT, PC_Cover AS CHAR) :

  DEF VAR LC_Deductible AS CHAR NO-UNDO.
  DEF VAR LD_Deductible AS DEC  NO-UNDO.
  FIND T_POLATM WHERE T_POLATM.Pol_SerNo = PI_PolSerNo
                  AND T_POLATM.Cover     = PC_Cover NO-LOCK NO-ERROR.
  IF NOT AVAILABLE T_POLATM THEN 
     LC_Deductible = "".
  ELSE DO:
     CASE T_POLATM.Deduct_Mode:
          WHEN "0" THEN LC_Deductible = "None".
          WHEN "1" THEN LC_Deductible = (IF T_POLATM.Deduct_Pct = 0 
                                            THEN "" 
                                            ELSE Trim(String(T_POLATM.Deduct_Pct,">>9%")) + " (EEL)").
          WHEN "2" THEN LC_Deductible = (IF T_POLATM.Deduct_Pct = 0 
                                            THEN "" 
                                            ELSE Trim(String(T_POLATM.Deduct_Pct,">>9%")) + " (SI)").
     END CASE.
     IF T_POLATM.Deduct_Mode <> "0" AND
        T_POLATM.Deduct_Min > 0 THEN
        LC_Deductible = LC_Deductible + (IF LC_Deductible = "" THEN "" ELSE " Min. ") +
                        TRIM(STRING(T_POLATM.Deduct_Min, ">>>,>>>,>>>,>>9")).
  END.
  RETURN LC_Deductible.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetSumInsured MAIN-FRAME 
FUNCTION GetSumInsured RETURNS CHARACTER
  ( PI_PolSerNo AS INT, PC_Cover AS CHAR) :

  DEF VAR LC_SumInsured AS CHAR NO-UNDO.
  FIND T_POLATM WHERE T_POLATM.Pol_SerNo = PI_PolSerNo
                  AND T_POLATM.Cover     = PC_Cover NO-LOCK NO-ERROR.
  IF NOT AVAILABLE T_POLATM THEN 
     LC_SumInsured = "".
  ELSE DO:
     IF T_POLATM.SI_Amt > 0 THEN
        LC_SumInsured = TRIM(String(T_POLATM.SI_Amt, ">>>,>>>,>>>,>>9")).
     ELSE
        LC_SumInsured = "S.I. is N/A".
  END.
  RETURN LC_SumInsured.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

