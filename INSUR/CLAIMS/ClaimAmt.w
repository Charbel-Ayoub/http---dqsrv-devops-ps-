&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-CLAIMRI NO-UNDO LIKE CLAIMRI.
DEFINE NEW SHARED TEMP-TABLE T_POLATM NO-UNDO LIKE POLATM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\claims\ClaimAmt.w
  Purpose: Detail Claimed Amount by Insurance Coverage
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF PARAMETER BUFFER CLAIMS FOR CLAIMS.
DEF INPUT PARAMETER  PC_CyDes        AS CHAR NO-UNDO.
DEF INPUT PARAMETER  PL_GrpOldNoData AS LOG  NO-UNDO.
&ELSE
{incl\UIBisRUN.i}
FIND FIRST CLAIMS WHERE /*CLAIMS.Product = "CAR"
                    AND CLAIMS.Policy_No = 45 */
                        CLAIMS.ClaimSerNo = 29418 NO-LOCK NO-ERROR.
FIND POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK NO-ERROR.
DEF VAR PC_CyDes        AS CHAR INIT "USD" NO-UNDO.
DEF VAR PL_GrpOldNoData AS LOG  INIT no    NO-UNDO.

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
DEF VAR LI_CurDec       AS INT   NO-UNDO.

DEF BUFFER B-CLAIMRI FOR CLAIMRI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME TMPL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODTMPL T-CLAIMRI COVERAGE

/* Definitions for BROWSE TMPL-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-TMPL-BRW COVERAGE.Cover COVERAGE.Eng_Desc ~
GetSumInsured (LI_PolSerNo, COVERAGE.Cover) ~
GetDeductible (LI_PolSerNo, COVERAGE.Cover) T-CLAIMRI.ClaimedAmt ~
T-CLAIMRI.Deductible 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TMPL-BRW T-CLAIMRI.ClaimedAmt ~
T-CLAIMRI.Deductible 
&Scoped-define ENABLED-TABLES-IN-QUERY-TMPL-BRW T-CLAIMRI
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-TMPL-BRW T-CLAIMRI
&Scoped-define QUERY-STRING-TMPL-BRW FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = LC_Product ~
 AND PRODTMPL.Str_No = LI_StrNo NO-LOCK, ~
      EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
  AND T-CLAIMRI.RecType  = "1" ~
  AND T-CLAIMRI.CoverClass  = PRODTMPL.Cover NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK ~
    BY PRODTMPL.Order
&Scoped-define OPEN-QUERY-TMPL-BRW OPEN QUERY TMPL-BRW FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = LC_Product ~
 AND PRODTMPL.Str_No = LI_StrNo NO-LOCK, ~
      EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimSerNo = LI_ClaimSerNo ~
  AND T-CLAIMRI.RecType  = "1" ~
  AND T-CLAIMRI.CoverClass  = PRODTMPL.Cover NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK ~
    BY PRODTMPL.Order.
&Scoped-define TABLES-IN-QUERY-TMPL-BRW PRODTMPL T-CLAIMRI COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-TMPL-BRW PRODTMPL
&Scoped-define SECOND-TABLE-IN-QUERY-TMPL-BRW T-CLAIMRI
&Scoped-define THIRD-TABLE-IN-QUERY-TMPL-BRW COVERAGE


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-TMPL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CLAIMS.XGracia 
&Scoped-define ENABLED-TABLES CLAIMS
&Scoped-define FIRST-ENABLED-TABLE CLAIMS
&Scoped-Define ENABLED-OBJECTS LD_ClaimedAmt TMPL-BRW CLAIM-Help ~
Bn_Validate LL_UpdateDeductible Bn_Exclusions Bn_Claimants Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Product POLCOM.Policy_No ~
POLCOM.PolicyName POLCOM.Inception CLAIMS.DateOccured POLCOM.Expiry ~
CLAIMS.Deductible CLAIMS.XGracia 
&Scoped-define DISPLAYED-TABLES POLCOM CLAIMS
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE CLAIMS
&Scoped-Define DISPLAYED-OBJECTS LD_ClaimedAmt LD_TotalClaimed ~
LD_TotalDeductible CLAIM-Help LL_UpdateDeductible 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 Bn_Claimants 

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
DEFINE BUTTON Bn_Claimants 
     LABEL "Claimant(s) ..." 
     SIZE 22.4 BY 1.14 TOOLTIP "View/Edit Claimant(s) Information"
     FONT 4.

DEFINE BUTTON Bn_Deductible 
     LABEL "Change Deductible" 
     SIZE 22.2 BY 1.14 TOOLTIP "Change Deductible Amounts"
     FONT 4.

DEFINE BUTTON Bn_Exclusions 
     LABEL "Exclusions" 
     SIZE 22.4 BY 1.14 TOOLTIP "View Policy Exclusions / Special Clauses"
     FONT 23.

DEFINE BUTTON Bn_Validate 
     LABEL "Validate Claim" 
     SIZE 22.2 BY 1.14 TOOLTIP "Validate Claim Amount"
     FONT 4.

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 22.2 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "Save Claim" 
     SIZE 22.2 BY 1.14 TOOLTIP "Save Claim and Exit"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE CLAIM-Help AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 77.4 BY 5.95
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_ClaimedAmt AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total Amounts" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_TotalClaimed AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Totals" 
     VIEW-AS FILL-IN 
     SIZE 25.4 BY 1.05
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_TotalDeductible AS DECIMAL FORMAT ">>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 18.6 BY 1.05
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LL_UpdateDeductible AS LOGICAL INITIAL yes 
     LABEL "Re-Compute Deductible" 
     VIEW-AS TOGGLE-BOX
     SIZE 27.2 BY .81 TOOLTIP "Check to Re-Compute Deductible"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY TMPL-BRW FOR 
      PRODTMPL, 
      T-CLAIMRI, 
      COVERAGE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE TMPL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TMPL-BRW MAIN-FRAME _STRUCTURED
  QUERY TMPL-BRW NO-LOCK DISPLAY
      COVERAGE.Cover FORMAT "X(9)":U
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" FORMAT "X(37)":U
            COLUMN-FONT 4
      GetSumInsured (LI_PolSerNo, COVERAGE.Cover) COLUMN-LABEL "Sum Insured" FORMAT "X(16)":U
      GetDeductible (LI_PolSerNo, COVERAGE.Cover) COLUMN-LABEL "Deductible" FORMAT "X(20)":U
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
      T-CLAIMRI.ClaimedAmt COLUMN-LABEL " Claimed  Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-CLAIMRI.Deductible FORMAT ">>>,>>>,>>9.99<":U COLUMN-FGCOLOR 9
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
  ENABLE
      T-CLAIMRI.ClaimedAmt
      T-CLAIMRI.Deductible
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 134.2 BY 7.76
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Product Template".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Product AT ROW 1.05 COL 7.4 COLON-ALIGNED
          LABEL "Policy"
          VIEW-AS FILL-IN 
          SIZE 8.8 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     POLCOM.Policy_No AT ROW 1.05 COL 16.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     POLCOM.PolicyName AT ROW 1.05 COL 31 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 80.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     POLCOM.Inception AT ROW 2.14 COL 16.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CLAIMS.DateOccured AT ROW 2.67 COL 43.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 12 FGCOLOR 15 
     POLCOM.Expiry AT ROW 3.24 COL 16.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LD_ClaimedAmt AT ROW 3.38 COL 85.8 COLON-ALIGNED HELP
          "Claimed Amount in Policy C/y" DEBLANK  AUTO-RETURN 
     CLAIMS.Deductible AT ROW 3.38 COL 111.6 COLON-ALIGNED NO-LABEL FORMAT ">>>,>>>,>>9.99<"
          VIEW-AS FILL-IN 
          SIZE 18.6 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     TMPL-BRW AT ROW 4.48 COL 1.6
     LD_TotalClaimed AT ROW 12.33 COL 85.8 COLON-ALIGNED
     LD_TotalDeductible AT ROW 12.33 COL 111.6 COLON-ALIGNED NO-LABEL
     CLAIM-Help AT ROW 12.38 COL 1.8 NO-LABEL
     Bn_Validate AT ROW 13.43 COL 113.6
     LL_UpdateDeductible AT ROW 13.67 COL 86
     Bn_Deductible AT ROW 14.67 COL 113.6
     CLAIMS.XGracia AT ROW 14.91 COL 86
          LABEL "Ex-Gracia"
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .86 TOOLTIP "Accepted on Ex-Gracia Basis?"
          FGCOLOR 4 FONT 23
     Bn_Exclusions AT ROW 15.91 COL 80
     Btn_OK AT ROW 15.91 COL 113.6
     Bn_Claimants AT ROW 17.14 COL 80
     Btn_Cancel AT ROW 17.14 COL 113.6
     "Claimed" VIEW-AS TEXT
          SIZE 10.8 BY .67 AT ROW 2.57 COL 87.8
          FGCOLOR 12 FONT 23
     "Deductible" VIEW-AS TEXT
          SIZE 14.4 BY .67 AT ROW 2.57 COL 113.6
          FGCOLOR 9 FONT 23
     SPACE(8.79) SKIP(15.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Claimed Amount by Insurance Coverage".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-CLAIMRI T "NEW SHARED" NO-UNDO ims CLAIMRI
      TABLE: T_POLATM T "NEW SHARED" NO-UNDO ims POLATM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB TMPL-BRW Deductible MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Claimants IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Bn_Deductible IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_OK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       CLAIM-Help:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.DateOccured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CLAIMS.Deductible IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotalClaimed IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotalDeductible IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.XGracia IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TMPL-BRW
/* Query rebuild information for BROWSE TMPL-BRW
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
"COVERAGE.Eng_Desc" "Coverage Description" "X(37)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"GetSumInsured (LI_PolSerNo, COVERAGE.Cover)" "Sum Insured" "X(16)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"GetDeductible (LI_PolSerNo, COVERAGE.Cover)" "Deductible" "X(20)" ? ? 12 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-CLAIMRI.ClaimedAmt
"T-CLAIMRI.ClaimedAmt" " Claimed  Amount" ? "decimal" 15 12 ? 12 15 ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-CLAIMRI.Deductible
"T-CLAIMRI.Deductible" ? ? "decimal" ? 9 ? 9 15 ? yes ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE TMPL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Claimed Amount by Insurance Coverage */
DO:
   RETURN NO-APPLY.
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
   ELSE DO:
      RUN SpecialClauses.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Validate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Validate MAIN-FRAME
ON CHOOSE OF Bn_Validate IN FRAME MAIN-FRAME /* Validate Claim */
DO:
   RUN Validate.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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


&Scoped-define SELF-NAME LD_ClaimedAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ClaimedAmt MAIN-FRAME
ON LEAVE OF LD_ClaimedAmt IN FRAME MAIN-FRAME /* Total Amounts */
DO:
   ASSIGN {&SELF-NAME}.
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


&Scoped-define SELF-NAME CLAIMS.XGracia
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.XGracia MAIN-FRAME
ON VALUE-CHANGED OF CLAIMS.XGracia IN FRAME MAIN-FRAME /* Ex-Gracia */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "NO-C/Y".
ASSIGN LI_CurDec = INTEGER(ENTRY(3,LC_Work)).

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
   ASSIGN LC_Work = "insur\claims\ClaimAmt.hlp".
   IF SEARCH(LC_Work) <> ? THEN
      CLAIM-Help:READ-FILE(LC_Work).
   LC_Help = CLAIM-Help:SCREEN-VALUE.
   WAIT-FOR CHOOSE OF Btn_OK     IN FRAME {&FRAME-NAME}
         OR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckIfValidCovers MAIN-FRAME 
PROCEDURE CheckIfValidCovers :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
DEF BUFFER B-COVERAGE FOR COVERAGE.
DEF BUFFER C-COVERAGE FOR COVERAGE.
DEF BUFFER BT-CLAIMRI FOR T-CLAIMRI.
DEF VAR cCoversList AS CHAR NO-UNDO.
       FOR EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimedAmt > 0 NO-LOCK,
           EACH B-COVERAGE WHERE B-COVERAGE.Cover = T-CLAIMRI.CoverClass NO-LOCK,
           EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-CONTROL"
                        AND CODES.CODE = TRIM(Claims.Product) + "." + TRIM(T-CLAIMRI.CoverClass) NO-LOCK:
           cCoversList = "".
           FOR EACH BT-CLAIMRI WHERE BT-CLAIMRI.ClaimedAmt > 0
                                 AND BT-CLAIMRI.CoverClass <> T-CLAIMRI.CoverClass NO-LOCK,
               EACH C-COVERAGE WHERE C-COVERAGE.Cover = BT-CLAIMRI.CoverClass NO-LOCK:
               IF LOOKUP(BT-CLAIMRI.CoverClass, CODES.Frn_Full) = 0 THEN DO:
                  cCoversList = cCoversList + "|" + BT-CLAIMRI.CoverClass + " - " + C-COVERAGE.Eng_Desc. 
               END.
           END.
           IF cCoversList <> "" THEN DO:
              cCoversList = TRIM(cCoversList).
               MESSAGE "Claiming on Cover:" T-CLAIMRI.CoverClass "-" B-COVERAGE.Eng_Desc SKIP(1)
                       "Cannot Co-Exist with a Claim on" 
                       (IF NUM-ENTRIES(cCoversList, "|") > 2
                           THEN "any of the following Covers:" 
                           ELSE ":") SKIP
                       REPLACE(cCoversList, "|", CHR(10)) SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
           END.
       END.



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
DEF VAR LD_Deductible   AS DEC      NO-UNDO.
DEF VAR LC_Warning      AS CHAR     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotalClaimed = 0
          LD_TotalDeductible = 0
          LC_Errors  = ""
          LC_Warning = "".
   RUN CheckIfValidCovers. /*marie */
   IF RETURN-VALUE <> "" THEN RETURN "Error".
   FOR EACH T-CLAIMRI: 
       FIND T_POLATM WHERE T_POLATM.Pol_SerNo = LI_PolSerNo
                       AND T_POLATM.SMA_No    = LI_SMANo
                       AND T_POLATM.Cover     = T-CLAIMRI.CoverClass NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T_POLATM THEN DO:
          IF T-CLAIMRI.ClaimedAmt = 0 THEN NEXT.
          ASSIGN LD_TotalClaimed    = LD_TotalClaimed    + T-CLAIMRI.ClaimedAmt
                 LD_TotalDeductible = LD_TotalDeductible + T-CLAIMRI.Deductible
                 LC_Errors = LC_Errors + CRLF + 
                             "- Cover: " + T-CLAIMRI.CoverClass + " is NOT Covered!".
          NEXT.
       END.
       ASSIGN T-CLAIMRI.Path_Seq = T_POLATM.Path_Seq.
       IF T-CLAIMRI.ClaimedAmt = 0 THEN DO:
          ASSIGN T-CLAIMRI.Deductible = 0
                 T-CLAIMRI.SumInsured = 0.
       END.
       ELSE DO:
          ASSIGN T-CLAIMRI.SumInsured = T_POLATM.SI_Amt.
          IF T-CLAIMRI.ClaimedAmt > T_POLATM.SI_Amt THEN DO:
             LC_Errors = LC_Errors + CRLF +
                         "- Cover: " + T_POLATM.Cover + " Exceeding Sum Insured!".
          END.
          CASE T_POLATM.Deduct_Mode:
               WHEN "0" THEN LD_Deductible = 0.
               WHEN "1" THEN DO:            /* % of Claim Amount */
                    LD_Deductible = MAXIMUM(ROUND(T-CLAIMRI.ClaimedAmt * T_POLATM.Deduct_Pct / 100, LI_CurDec),
                                                  T_POLATM.Deduct_Min).
                END.
               WHEN "2" THEN DO:            /* % of Sum Insured */
                    LD_Deductible = MINIMUM(MAXIMUM(ROUND(T_POLATM.SI_Amt * T_POLATM.Deduct_Pct / 100,LI_CurDec),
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
                            "- Cover: " + T_POLATM.Cover + " Deductible < Required!".
             END.
             ELSE DO:
                IF T-CLAIMRI.Deductible > T-CLAIMRI.ClaimedAmt AND
                POLCOM.Src_of_Bus = "0" THEN DO:
                   LC_Errors = LC_Errors + CRLF +
                               "- Cover: " + T_POLATM.Cover + " Deductible > Claimed Amount!".
                END.
             END.
          END.
       END.
       ASSIGN LD_TotalClaimed    = LD_TotalClaimed    + T-CLAIMRI.ClaimedAmt
              LD_TotalDeductible = LD_TotalDeductible + T-CLAIMRI.Deductible.
   END.
             
   DISPLAY LD_TotalClaimed
           LD_TotalDeductible
      WITH FRAME MAIN-FRAME.
   IF LC_Warning <> "" THEN DO:
      LC_Warning = "WARNING!" + CRLF + CRLF + LC_Warning.
      MESSAGE LC_Warning
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF LC_Errors <> "" THEN DO:
      ASSIGN CLAIM-Help:FGCOLOR = 12
             CLAIM-Help:SCREEN-VALUE = LC_Errors.
      IF NOT CLAIMS.XGracia THEN 
         RETURN "ERROR".
      ELSE 
         RETURN "".
   END.
   ELSE DO:
      ASSIGN CLAIM-Help:FGCOLOR = 1
             CLAIM-Help:SCREEN-VALUE = LC_Help.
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
  DISPLAY LD_ClaimedAmt LD_TotalClaimed LD_TotalDeductible CLAIM-Help 
          LL_UpdateDeductible 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.DateOccured CLAIMS.Deductible CLAIMS.XGracia 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Product POLCOM.Policy_No POLCOM.PolicyName POLCOM.Inception 
          POLCOM.Expiry 
      WITH FRAME MAIN-FRAME.
  ENABLE LD_ClaimedAmt TMPL-BRW CLAIM-Help Bn_Validate LL_UpdateDeductible 
         CLAIMS.XGracia Bn_Exclusions Bn_Claimants Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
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

   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimedAmt > 0 NO-LOCK:
       FIND CLAIMRI   WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND CLAIMRI.RecType    = "1"
                        AND CLAIMRI.CoverClass = T-CLAIMRI.CoverClass 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE CLAIMRI THEN DO:
          IF LOCKED CLAIMRI THEN DO:
             MESSAGE "Claim is Locked by Another User," SKIP
                     "      Please Try Sometimes Later." SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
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

   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimedAmt = 0 NO-LOCK:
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
                        "                     Invalid Operation!" SKIP(1)
                   VIEW-AS ALERT-BOX INFORMATION.
                UNDO UPDATE-CLAIM, RETURN "ERROR".
             END.
          END.
       END.
       ELSE DO:
          IF LOCKED CLAIMRI THEN DO:
             MESSAGE "Claim Rec. is Locked by Another User," SKIP
                     "      Please Try Sometimes Later." SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO UPDATE-CLAIM, RETURN "ERROR".
          END.
       END.
   END.
   /* CREATE R/I Records */
   FOR EACH T-CLAIMRI WHERE T-CLAIMRI.ClaimedAmt > 0 NO-LOCK,
       EACH PRODTMPL WHERE PRODTMPL.Product = LC_Product
                       AND PRODTMPL.Str_No  = LI_StrNo
                       AND PRODTMPL.Cover   = T-CLAIMRI.CoverClass NO-LOCK
       BREAK BY (PRODTMPL.Class_Code):
       IF FIRST-OF(PRODTMPL.Class_Code) THEN DO:
          FIND FIRST CESSION WHERE CESSION.Product  = LC_Product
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
                        "Before Proceeding with Claim Processing" SKIP(1)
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
                      /*AND CLAIMRI.CoverClass = LC_Work*/ NO-LOCK:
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
   ASSIGN CLAIMS.ClaimedAmt  = LD_TotalClaimed
          CLAIMS.Deductible  = LD_TotalDeductible
          CLAIMS.CLaimErrors = SUBSTR(LC_Errors,2).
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
DEF VAR LI_IPClass   AS INT      NO-UNDO.
DEF VAR LI_OPCode    AS INT      NO-UNDO.

DEF VAR cTarifBnfCodes AS CHAR  NO-UNDO.
DEF VAR cSubGroup      AS CHAR  NO-UNDO.


DO WITH FRAME MAIN-FRAME:
   LI_SMANo = (IF PRODUCT.Group_Pol THEN 1 ELSE CLAIMS.SMA_No).
   FOR EACH POLATM WHERE POLATM.Pol_SerNo = LI_PolSerNo
                     AND POLATM.SMA_No    = LI_SMANo NO-LOCK:
       CREATE T_POLATM.
       BUFFER-COPY   POLATM
                TO T_POLATM.
   END.

   ASSIGN T-CLAIMRI.ClaimedAmt:LABEL IN BROWSE TMPL-BRW = " Claimed Amount/" + PC_CYDes + " "
          T-CLAIMRI.Deductible:LABEL IN BROWSE TMPL-BRW = " Deductible /" + PC_CYDes + " "
          T-CLAIMRI.Deductible:READ-ONLY IN BROWSE TMPL-BRW = yes
          LD_ClaimedAmt:LABEL = "Total Amounts/" + PC_CYDes
          LL_UpdateDeductible = (CLAIMS.Deductible = 0).

   FOR EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_No  = POLCOM.Str_No NO-LOCK:
       CREATE T-CLAIMRI.
       ASSIGN T-CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
              T-CLAIMRI.RecType    = "1"
              T-CLAIMRI.CoverClass = PRODTMPL.Cover
              T-CLAIMRI.ClaimedAmt = 0
              T-CLAIMRI.Deductible = 0.
   END.
   FOR EACH CLAIMRI   WHERE   CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo 
                        AND   CLAIMRI.RecType    = "1" NO-LOCK:
       FIND T-CLAIMRI WHERE T-CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND T-CLAIMRI.RecType      = "1"
                        AND T-CLAIMRI.CoverClass = CLAIMRI.CoverClass NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-CLAIMRI THEN DO:
          CREATE T-CLAIMRI.
       END.
       BUFFER-COPY   CLAIMRI 
                TO T-CLAIMRI.
   END.
   IF PRODUCT.Group_Pol AND
      PL_GrpOldNoData = no THEN DO:
      RUN insur\GrpSerNo.p (LI_PolSerNo, OUTPUT LI_GrpSerNo).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "Could Not Find Group Policy Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      FIND INSURED WHERE INSURED.Product   = "_GR"
                     AND INSURED.Policy_No = LI_GrpSerNo
                     AND INSURED.PIN       = CLAIMS.PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE INSURED THEN DO:
         MESSAGE "Could Not Find Insured's Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      LC_Program = GetProgram("insur\claims\GetMbrSI.p", GL_Develop).
      RUN VALUE(LC_Program) ("Add",LI_PolSerNo, CLAIMS.DateOccured, CLAIMS.SMA_No, INSURED.Dep_no,
                             "", OUTPUT LI_IPClass, OUTPUT LI_OPCode,
                             OUTPUT cTarifBnfCodes,
                             OUTPUT cSubGroup). 
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "Could Not Find Group Insured Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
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
          LC_Program  = "insur\group\GrpMbrD.w"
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
   IF LD_ClaimedAmt = 0 THEN DO:
      MESSAGE "Claimed Amount is Nil!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RUN ComputeTotals.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   IF LD_ClaimedAmt <> LD_TotalClaimed THEN DO:
      MESSAGE "Total Claimed Amount Differs from" SKIP
              "Sum of Claimed Amounts by Coverage!" SKIP(1)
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

