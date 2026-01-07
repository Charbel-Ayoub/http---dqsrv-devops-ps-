&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B_POLCOM FOR POLCOM.
DEFINE NEW SHARED TEMP-TABLE T_POLATM NO-UNDO LIKE POLATM.
DEFINE TEMP-TABLE T_POLCOM NO-UNDO LIKE POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\claims\NewClaim.w
  Purpose: Creating a New Claim
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER    POLCOM             FOR POLCOM.
DEF INPUT     PARAMETER PL_OldClaim        AS LOG  NO-UNDO.
DEF OUTPUT    PARAMETER PI_ClaimSerNo      AS INT  NO-UNDO.
&ELSE
{incl\UIBisRun.i}
DEF VAR PI_ClaimSerNo   AS INT  NO-UNDO.
DEF VAR PL_OldClaim     AS LOG  NO-UNDO.
FIND LAST CLAIMS WHERE CLAIMS.Product = "GRH" NO-LOCK NO-ERROR.
FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "0" 
                   AND POLCOM.Product  = "GRH" 
                   AND POLCOM.PIN = 1887 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LL_Cancel       AS LOG  NO-UNDO.
DEF VAR LC_CYCode       AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LD_Date         AS DATE NO-UNDO.
DEF VAR CRLF            AS CHAR NO-UNDO.

DEF VAR INS-REC         AS RECID NO-UNDO.
DEF VAR LC_Journal      AS CHAR NO-UNDO.
DEF VAR LI_ClaimNo      AS INT  NO-UNDO.
DEF VAR LC_SMADesc      AS CHAR NO-UNDO.
DEF VAR LD_FromDate     AS DATE NO-UNDO.
DEF VAR LD_ToDate       AS DATE NO-UNDO.
DEF VAR LI_ClaimLink    AS INT  NO-UNDO.
DEF VAR LI_GrpSerNo     AS INT  NO-UNDO.
DEF VAR LL_XGracia      AS LOG  NO-UNDO.
DEF VAR LL_CanXGracia   AS LOG  NO-UNDO.
DEF VAR LC_Program      AS CHAR NO-UNDO.
DEF VAR LL_Medical      AS LOG  NO-UNDO.
DEF VAR LC_Words        AS CHAR NO-UNDO.
DEF VAR LI_ClaimYear    AS INT  NO-UNDO.
DEF VAR LL_OpenCover    AS LOG  NO-UNDO.
DEF VAR LL_Marine       AS LOG  NO-UNDO.
DEF VAR LC_MsgLog       AS CHAR NO-UNDO.
DEF VAR LL_DefineInsPIN AS LOG  NO-UNDO.
DEF VAR LL_AtExpiry     AS LOG  NO-UNDO.
DEF VAR LL_SusPendPol   AS LOG  NO-UNDO.
DEF VAR LL_GrpOldNoData AS LOG  NO-UNDO.
DEF VAR LC_MaintPeriod  AS CHAR NO-UNDO.

DEF BUFFER B-CLAIMS  FOR CLAIMS.
DEF BUFFER B-PERSONS FOR PERSONS.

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
&Scoped-define INTERNAL-TABLES T_POLATM COVERAGE INSURED PERSONS T_POLCOM

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW T_POLATM.Cover COVERAGE.Eng_Desc ~
T_POLATM.SI_Amt 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define QUERY-STRING-COVER-BRW FOR EACH T_POLATM ~
      WHERE T_POLATM.Pol_SerNo = T_POLCOM.Pol_SerNo NO-LOCK, ~
      EACH COVERAGE OF T_POLATM NO-LOCK
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH T_POLATM ~
      WHERE T_POLATM.Pol_SerNo = T_POLCOM.Pol_SerNo NO-LOCK, ~
      EACH COVERAGE OF T_POLATM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW T_POLATM COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW T_POLATM
&Scoped-define SECOND-TABLE-IN-QUERY-COVER-BRW COVERAGE


/* Definitions for BROWSE INS-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-INS-BRW INSURED.PIN ~
(Trim(String (INSURED.CertNo,">>>>>>>>>>")))  + (IF INSURED.Dep_no = 0 THEN "" ELSE "-" + STRING(INSURED.Dep_no,"99")) ~
PERSONS.FirstName +  (IF (PERSONS.Father <>  "" ) THEN ( " "  + PERSONS.Father) ELSE ("")) +  " "  + PERSONS.Family + (IF (PERSONS.Maiden <>  "" ) THEN ( " ("  + PERSONS.Maiden + ")") ELSE ("")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-INS-BRW 
&Scoped-define QUERY-STRING-INS-BRW FOR EACH INSURED ~
      WHERE INSURED.Product = POLCOM.Product ~
 AND INSURED.Policy_No = POLCOM.Policy_No NO-LOCK, ~
      EACH PERSONS OF INSURED NO-LOCK ~
    BY INSURED.CertNo ~
       BY INSURED.Dep_no
&Scoped-define OPEN-QUERY-INS-BRW OPEN QUERY INS-BRW FOR EACH INSURED ~
      WHERE INSURED.Product = POLCOM.Product ~
 AND INSURED.Policy_No = POLCOM.Policy_No NO-LOCK, ~
      EACH PERSONS OF INSURED NO-LOCK ~
    BY INSURED.CertNo ~
       BY INSURED.Dep_no.
&Scoped-define TABLES-IN-QUERY-INS-BRW INSURED PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-INS-BRW INSURED
&Scoped-define SECOND-TABLE-IN-QUERY-INS-BRW PERSONS


/* Definitions for BROWSE POL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-POL-BRW ~
INTEGER (T_POLCOM.Policy_Seq / 100)  + 1 T_POLCOM.Policy_Seq MODULO 100 ~
T_POLCOM.Inception T_POLCOM.Expiry T_POLCOM.Endors_No T_POLCOM.EndInception ~
IF (T_POLCOM.Rec_Type =  "1" ) THEN ("Current") ELSE (Trim(String(T_POLCOM.Pol_SerNo,">>>>>>>>9"))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-POL-BRW 
&Scoped-define QUERY-STRING-POL-BRW FOR EACH T_POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-POL-BRW OPEN QUERY POL-BRW FOR EACH T_POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-POL-BRW T_POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-POL-BRW T_POLCOM


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Src_of_Bus POLCOM.OldSystem ~
INSURED.InsStatus 
&Scoped-define ENABLED-TABLES POLCOM INSURED
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-define SECOND-ENABLED-TABLE INSURED
&Scoped-Define ENABLED-OBJECTS Bn_Policy POL-BRW COVER-BRW INS-BRW ~
LD_ClaimDate LD_Declared LL_DeclSigned LD_Claimed Bn_Exclusions ~
LC_Claimants Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Product POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.Pol_SerNo POLCOM.PIN POLCOM.PolicyName ~
POLCOM.Nbr_Risks POLCOM.Inception POLCOM.Endors_No POLCOM.Agt_Code ~
POLCOM.Src_of_Bus POLCOM.Expiry POLCOM.EndInception POLCOM.AB_Ref ~
POLCOM.Issued POLCOM.Status_Date POLCOM.Fac_Share POLCOM.OldSystem ~
INSURED.InsStatus 
&Scoped-define DISPLAYED-TABLES POLCOM INSURED
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE INSURED
&Scoped-Define DISPLAYED-OBJECTS LC_ProdName LC_Status LI_InsPIN LC_Insured ~
LC_Currency LD_ClaimDate LI_PolSerNo LD_Declared LL_DeclSigned LD_Claimed ~
LC_Claimants LI_SMANo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_ClaimDate LD_Declared LL_DeclSigned LD_Claimed 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Exclusions 
     LABEL "Exclusions" 
     SIZE 22.43 BY 1.15 TOOLTIP "View Policy Exclusions / Special Clauses"
     FONT 23.

DEFINE BUTTON Bn_Policy 
     LABEL "View Selected Policy Record Details" 
     SIZE 37 BY 1.15 TOOLTIP "View Selected Policy Record Details"
     FONT 4.

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.15 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Save" 
     SIZE 15 BY 1.15 TOOLTIP "Save Claim Record"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Claimants AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 400 SCROLLBAR-VERTICAL
     SIZE 46 BY 4.54 TOOLTIP "Claimant(s) Information"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Currency AS CHARACTER FORMAT "X(256)":U INITIAL "US Dollars" 
     VIEW-AS FILL-IN 
     SIZE 28.43 BY 1.15 TOOLTIP "Policy Currency"
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 68.14 BY 1.04 TOOLTIP "Insured Name"
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60.14 BY 1.04
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 51.57 BY 1.04 TOOLTIP "Current Policy Status"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_ClaimDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Occured on" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.04
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Claimed AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Amount/USD" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23 BY 1.04
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Declared AS DATE FORMAT "99/99/9999":U 
     LABEL "Declared on" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.04
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.04
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PolSerNo AS INTEGER FORMAT ">>>,>>>,>>>":U INITIAL 0 
     LABEL "Matching s/n" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.14 BY 1.12 TOOLTIP "Matching Policy s/n"
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_SMANo AS INTEGER FORMAT ">>>,>>9":U INITIAL 1 
     LABEL "Risk no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.04 TOOLTIP "Risk or Certificate no"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-77
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65.86 BY 8.65.

DEFINE VARIABLE LL_DeclSigned AS LOGICAL INITIAL no 
     LABEL "Declaration Signed" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.14 BY .81 TOOLTIP "Is Declaration Signed by Policy Holder?"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_OldClaimFlag AS LOGICAL INITIAL yes 
     LABEL "Old Claim" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.57 BY .77 TOOLTIP "You're Creating an Old Claim"
     FGCOLOR 12 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      T_POLATM, 
      COVERAGE SCROLLING.

DEFINE QUERY INS-BRW FOR 
      INSURED
    FIELDS(INSURED.PIN
      INSURED.CertNo
      INSURED.Dep_no
      INSURED.Dep_no), 
      PERSONS
    FIELDS(PERSONS.FirstName
      PERSONS.Father
      PERSONS.Father
      PERSONS.Family
      PERSONS.Maiden
      PERSONS.Maiden) SCROLLING.

DEFINE QUERY POL-BRW FOR 
      T_POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW MAIN-FRAME _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      T_POLATM.Cover FORMAT "X(10)":U
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" FORMAT "X(29)":U
            COLUMN-FONT 4
      T_POLATM.SI_Amt COLUMN-LABEL " Sum Insured/ USD" FORMAT ">>>,>>>,>>>,>>>":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 66 BY 5.31
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Policy Coverages".

DEFINE BROWSE INS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS INS-BRW MAIN-FRAME _STRUCTURED
  QUERY INS-BRW NO-LOCK DISPLAY
      INSURED.PIN FORMAT ">>>>>>>9":U COLUMN-FGCOLOR 4
      (Trim(String (INSURED.CertNo,">>>>>>>>>>")))  + (IF INSURED.Dep_no = 0 THEN "" ELSE "-" + STRING(INSURED.Dep_no,"99")) COLUMN-LABEL "Certif.no" FORMAT "X(12)":U
            COLUMN-FGCOLOR 4
      PERSONS.FirstName +  (IF (PERSONS.Father <>  "" ) THEN ( " "  + PERSONS.Father) ELSE ("")) +  " "  + PERSONS.Family + (IF (PERSONS.Maiden <>  "" ) THEN ( " ("  + PERSONS.Maiden + ")") ELSE ("")) COLUMN-LABEL "Insured Name" FORMAT "X(52)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 79 BY 7.92
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Insured(s) under Policy".

DEFINE BROWSE POL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS POL-BRW MAIN-FRAME _STRUCTURED
  QUERY POL-BRW NO-LOCK DISPLAY
      INTEGER (T_POLCOM.Policy_Seq / 100)  + 1 COLUMN-LABEL "Year" FORMAT " >>9":U
            COLUMN-FGCOLOR 4
      T_POLCOM.Policy_Seq MODULO 100 COLUMN-LABEL "Seq" FORMAT ">>>":U
      T_POLCOM.Inception COLUMN-LABEL "  Inception" FORMAT "99/99/9999":U
      T_POLCOM.Expiry COLUMN-LABEL "Expiry date" FORMAT "99/99/9999":U
      T_POLCOM.Endors_No COLUMN-LABEL "Endors.No" FORMAT ">>>>>>>>":U
      T_POLCOM.EndInception COLUMN-LABEL "End.Inception" FORMAT "99/99/9999":U
      IF (T_POLCOM.Rec_Type =  "1" ) THEN ("Current") ELSE (Trim(String(T_POLCOM.Pol_SerNo,">>>>>>>>9"))) COLUMN-LABEL "Notes" FORMAT "X(10)":U
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 79 BY 6.15
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Policy History Records".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Product AT ROW 1.12 COL 11.57 COLON-ALIGNED
          LABEL "Policy no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.57 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.Policy_No AT ROW 1.12 COL 20.57 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     LC_ProdName AT ROW 1.12 COL 34.14 COLON-ALIGNED NO-LABEL
     POLCOM.Policy_Seq AT ROW 1.12 COL 108.86 COLON-ALIGNED
          LABEL "Age/End" FORMAT "9999"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.04 TOOLTIP "Policy Age / Endorsement Seq#"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Pol_SerNo AT ROW 1.12 COL 130.57 COLON-ALIGNED
          LABEL "s/n"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.14 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.PIN AT ROW 2.23 COL 11.57 COLON-ALIGNED
          LABEL "P/H PIN"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.04 TOOLTIP "Policy Holder"
          BGCOLOR 1 FGCOLOR 14 
     POLCOM.PolicyName AT ROW 2.23 COL 26.14 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 68.14 BY 1.04 TOOLTIP "Policy Holder"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     POLCOM.Nbr_Risks AT ROW 2.23 COL 130.57 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.14 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.Inception AT ROW 3.35 COL 11.57 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.Endors_No AT ROW 3.35 COL 42.86 COLON-ALIGNED
          LABEL "Endors. No" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.Agt_Code AT ROW 3.35 COL 84 COLON-ALIGNED
          LABEL "Agent"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.43 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.AB_Share AT ROW 3.35 COL 130.57 COLON-ALIGNED
          LABEL "O/Share"
          VIEW-AS FILL-IN 
          SIZE 14.14 BY 1.04
          BGCOLOR 12 FGCOLOR 15 
     POLCOM.Src_of_Bus AT ROW 3.38 COL 96.86 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted Ref:", "1":U
          SIZE 17.57 BY 2.04
          FGCOLOR 4 FONT 4
     POLCOM.Expiry AT ROW 4.42 COL 11.57 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.EndInception AT ROW 4.42 COL 42.86 COLON-ALIGNED
          LABEL "End. Inception"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.04 TOOLTIP "Enforsement Inception"
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.AB_Ref AT ROW 4.42 COL 112.43 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 32.43 BY 1.04
          FGCOLOR 1 FONT 4
     POLCOM.Issued AT ROW 5.54 COL 11.57 COLON-ALIGNED
          LABEL "Issued on"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.04
          BGCOLOR 7 FGCOLOR 11 
     LC_Status AT ROW 5.54 COL 42.86 COLON-ALIGNED
     POLCOM.Status_Date AT ROW 5.54 COL 101.14 COLON-ALIGNED
          LABEL "as at"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.04
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Fac_Share AT ROW 5.54 COL 130.57 COLON-ALIGNED
          LABEL "Facult.Share"
          VIEW-AS FILL-IN 
          SIZE 14.14 BY 1.04
          BGCOLOR 12 FGCOLOR 15 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LI_InsPIN AT ROW 6.62 COL 11.57 COLON-ALIGNED HELP
          "Insured PIN" DEBLANK  AUTO-RETURN 
     LC_Insured AT ROW 6.62 COL 26.14 COLON-ALIGNED NO-LABEL
     POLCOM.OldSystem AT ROW 6.69 COL 97.57
          VIEW-AS TOGGLE-BOX
          SIZE 19.43 BY .77
          FGCOLOR 3 FONT 23
     Bn_Policy AT ROW 7.81 COL 80.86
     LC_Currency AT ROW 7.81 COL 116.43 COLON-ALIGNED NO-LABEL
     POL-BRW AT ROW 8.15 COL 1.14
     COVER-BRW AT ROW 9 COL 80.86
     INS-BRW AT ROW 14.46 COL 1.14
     LD_ClaimDate AT ROW 15 COL 97.57 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_PolSerNo AT ROW 15 COL 129.57 COLON-ALIGNED
     LD_Declared AT ROW 16.15 COL 97.57 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_DeclSigned AT ROW 16.23 COL 115
     LD_Claimed AT ROW 17.58 COL 97.57 COLON-ALIGNED
     Bn_Exclusions AT ROW 17.58 COL 123.14
     LC_Claimants AT ROW 18.77 COL 99.57 NO-LABEL
     LL_OldClaimFlag AT ROW 19.85 COL 81.57
     Btn_OK AT ROW 20.85 COL 81.57
     Btn_Cancel AT ROW 22.15 COL 81.57
     LI_SMANo AT ROW 22.46 COL 64.14 COLON-ALIGNED
     INSURED.InsStatus AT ROW 22.65 COL 1.43 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Covered", "1":U,
"Not Covered", "2":U
          SIZE 33.43 BY .81 TOOLTIP "Insured's Status"
          FGCOLOR 4 FONT 4
     RECT-77 AT ROW 14.81 COL 80.57
     "Claimants:" VIEW-AS TEXT
          SIZE 11.57 BY .65 AT ROW 18.77 COL 87.14
     "Claimed" VIEW-AS TEXT
          SIZE 9.14 BY .65 AT ROW 17.15 COL 84.86
     " Claim Data" VIEW-AS TEXT
          SIZE 16 BY .81 AT ROW 14.38 COL 82
          FGCOLOR 0 FONT 23
     SPACE(49.39) SKIP(8.47)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Creating a New Claim Record".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B_POLCOM B "?" ? ims POLCOM
      TABLE: T_POLATM T "NEW SHARED" NO-UNDO ims POLATM
      TABLE: T_POLCOM T "?" NO-UNDO ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB POL-BRW LC_Currency MAIN-FRAME */
/* BROWSE-TAB COVER-BRW POL-BRW MAIN-FRAME */
/* BROWSE-TAB INS-BRW COVER-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Ref IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.AB_Share IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       POLCOM.AB_Share:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR BUTTON Btn_OK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Issued IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       LC_Claimants:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN LC_Currency IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProdName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_ClaimDate IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Claimed IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Declared IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PolSerNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_SMANo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_DeclSigned IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_OldClaimFlag IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_OldClaimFlag:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Nbr_Risks IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-77 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Status_Date IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVER-BRW
/* Query rebuild information for BROWSE COVER-BRW
     _TblList          = "Temp-Tables.T_POLATM,ims.COVERAGE OF Temp-Tables.T_POLATM"
     _Options          = "NO-LOCK"
     _Where[1]         = "T_POLATM.Pol_SerNo = T_POLCOM.Pol_SerNo"
     _FldNameList[1]   > Temp-Tables.T_POLATM.Cover
"T_POLATM.Cover" ? "X(10)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Coverage Description" "X(29)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T_POLATM.SI_Amt
"T_POLATM.SI_Amt" " Sum Insured/ USD" ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE INS-BRW
/* Query rebuild information for BROWSE INS-BRW
     _TblList          = "ims.INSURED,ims.PERSONS OF ims.INSURED"
     _Options          = "NO-LOCK"
     _TblOptList       = "USED, USED"
     _OrdList          = "ims.INSURED.CertNo|yes,ims.INSURED.Dep_no|yes"
     _Where[1]         = "INSURED.Product = POLCOM.Product
 AND INSURED.Policy_No = POLCOM.Policy_No"
     _FldNameList[1]   > ims.INSURED.PIN
"INSURED.PIN" ? ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(Trim(String (INSURED.CertNo,"">>>>>>>>>>"")))  + (IF INSURED.Dep_no = 0 THEN """" ELSE ""-"" + STRING(INSURED.Dep_no,""99""))" "Certif.no" "X(12)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"PERSONS.FirstName +  (IF (PERSONS.Father <>  """" ) THEN ( "" ""  + PERSONS.Father) ELSE ("""")) +  "" ""  + PERSONS.Family + (IF (PERSONS.Maiden <>  """" ) THEN ( "" (""  + PERSONS.Maiden + "")"") ELSE (""""))" "Insured Name" "X(52)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE INS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE POL-BRW
/* Query rebuild information for BROWSE POL-BRW
     _TblList          = "Temp-Tables.T_POLCOM"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"INTEGER (T_POLCOM.Policy_Seq / 100)  + 1" "Year" " >>9" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"T_POLCOM.Policy_Seq MODULO 100" "Seq" ">>>" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T_POLCOM.Inception
"T_POLCOM.Inception" "  Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T_POLCOM.Expiry
"T_POLCOM.Expiry" "Expiry date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T_POLCOM.Endors_No
"T_POLCOM.Endors_No" "Endors.No" ">>>>>>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T_POLCOM.EndInception
"T_POLCOM.EndInception" "End.Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"IF (T_POLCOM.Rec_Type =  ""1"" ) THEN (""Current"") ELSE (Trim(String(T_POLCOM.Pol_SerNo,"">>>>>>>>9"")))" "Notes" "X(10)" ? ? 12 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE POL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Creating a New Claim Record */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Creating a New Claim Record */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Exclusions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Exclusions MAIN-FRAME
ON CHOOSE OF Bn_Exclusions IN FRAME MAIN-FRAME /* Exclusions */
DO:
   RUN SpecialClauses.
   APPLY "ENTRY" TO POL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Policy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Policy MAIN-FRAME
ON CHOOSE OF Bn_Policy IN FRAME MAIN-FRAME /* View Selected Policy Record Details */
DO:
   RUN SetPolicyRecord.
   APPLY "ENTRY" TO POL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   ASSIGN PI_ClaimSerNo = 0.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Save */
DO:
   RUN Validate.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&Scoped-define SELF-NAME COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-FRAME
ON ENTRY OF COVER-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN INSURED.InsStatus:VISIBLE = no
         Btn_OK:SENSITIVE = no.
  {\dqprog\incl\tm-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME INS-BRW
&Scoped-define SELF-NAME INS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INS-BRW MAIN-FRAME
ON ENTRY OF INS-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN Btn_OK:SENSITIVE = Product.Group_Pol AND LL_GrpOldNoData.
  {\dqprog\incl\tm-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INS-BRW MAIN-FRAME
ON VALUE-CHANGED OF INS-BRW IN FRAME MAIN-FRAME
DO:
   DEF VAR LI_IPClass   AS INT      NO-UNDO.
   DEF VAR LI_OPCode    AS INT      NO-UNDO.

   IF AVAILABLE INSURED THEN DO:
      IF LI_InsPIN:SENSITIVE THEN DO:
         ASSIGN LI_InsPIN  = INSURED.PIN.
         RUN lib\GetPName.p (LI_InsPIN, no, OUTPUT LC_Insured).
         DISPLAY LI_InsPIN LC_Insured
            WITH FRAME MAIN-FRAME.
      END.
      DISPLAY INSURED.InsStatus
         WITH FRAME MAIN-FRAME.
      IF PRODUCT.Group_Pol AND 
         (LL_GrpOldNoData = no)THEN DO:
         ASSIGN LI_SMANo = INSURED.CertNo.
         DISPLAY LI_SMANo
            WITH FRAME MAIN-FRAME.
         IF LD_ClaimDate <> ? AND
            LD_ClaimDate:SCREEN-VALUE <> "" THEN DO:
            LC_Program = GetProgram("insur\claims\GetMbrSI.p", GL_Develop).
            RUN VALUE(LC_Program) ("Add", T_POLCOM.Pol_SerNo, LD_ClaimDate, INSURED.CertNo, INSURED.Dep_no,
                                   OUTPUT LI_IPClass, OUTPUT LI_OPCode).
            ASSIGN LL_XGracia = (RETURN-VALUE <> "")
                   Btn_OK:SENSITIVE = yes
                   INSURED.InsStatus:SCREEN-VALUE = STRING(LL_XGracia,"2/1").
            OPEN QUERY COVER-BRW
                   FOR EACH T_POLATM WHERE T_POLATM.Pol_SerNo = T_POLCOM.Pol_SerNo NO-LOCK,
                       EACH COVERAGE OF T_POLATM NO-LOCK.
         END.
         ELSE DO:
            ASSIGN Btn_OK:SENSITIVE = no
                   LL_XGracia = no.
         END.
      END.
      ELSE DO:
         IF LD_ClaimDate <> ? AND
            LD_ClaimDate:SCREEN-VALUE <> "" THEN DO:
            ASSIGN Btn_OK:SENSITIVE = yes.
            IF LL_Medical THEN DO:
               RUN SetMedicalSI.
            END.
         END.
         ELSE DO:
            ASSIGN Btn_OK:SENSITIVE = no
                   LL_XGracia = no.
         END.
      END.
   END.
   ELSE DO:
      HIDE INSURED.InsStatus LI_SMANo
        IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INSURED.InsStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURED.InsStatus MAIN-FRAME
ON VALUE-CHANGED OF INSURED.InsStatus IN FRAME MAIN-FRAME /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ClaimDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ClaimDate MAIN-FRAME
ON ENTRY OF LD_ClaimDate IN FRAME MAIN-FRAME /* Occured on */
DO:
   ASSIGN Btn_OK:SENSITIVE = NOT LL_DefineInsPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ClaimDate MAIN-FRAME
ON LEAVE OF LD_ClaimDate IN FRAME MAIN-FRAME /* Occured on */
DO:
   ASSIGN LD_ClaimDate NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      LD_ClaimDate < DATE(1,1,1950) THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF PRODUCT.Group_Pol AND
      (LL_GrpOldNoData = no) THEN DO:
      RUN insur\group\GrpAtm.p (T_POLCOM.Pol_SerNo, LD_ClaimDate, OUTPUT LI_GrpSerNo).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "Claim Date Outside Policy Period!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN Btn_OK:SENSITIVE = no.
      END.
      ELSE DO:
         OPEN QUERY COVER-BRW
                FOR EACH T_POLATM WHERE T_POLATM.Pol_SerNo = LI_GrpSerNo NO-LOCK,
                    EACH COVERAGE OF T_POLATM NO-LOCK.
         ASSIGN Btn_OK:SENSITIVE = yes.
         APPLY "VALUE-CHANGED" TO INS-BRW.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Declared
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Declared MAIN-FRAME
ON LEAVE OF LD_Declared IN FRAME MAIN-FRAME /* Declared on */
DO:
   ASSIGN LD_Declared NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      LD_ClaimDate < DATE(1,1,1950) THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_InsPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_InsPIN MAIN-FRAME
ON ENTRY OF LI_InsPIN IN FRAME MAIN-FRAME /* Insured */
DO:
   DISABLE Btn_OK WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_InsPIN MAIN-FRAME
ON HELP OF LI_InsPIN IN FRAME MAIN-FRAME /* Insured */
DO:
   ASSIGN LC_Work = "".
   RUN help\Persons.w (no, "", INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      ASSIGN LI_InsPIN:SCREEN-VALUE = ENTRY(1, LC_Work)
             LC_Insured:SCREEN-VALUE = ENTRY(2, LC_Work).
   END.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_InsPIN MAIN-FRAME
ON LEAVE OF LI_InsPIN IN FRAME MAIN-FRAME /* Insured */
DO:
   ASSIGN LI_InsPIN.
   RUN lib\GetPName.p (LI_InsPIN, yes, OUTPUT LC_Insured).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   DISPLAY LC_Insured WITH FRAME MAIN-FRAME.
   IF PRODUCT.Group_Pol THEN
      ASSIGN LC_Work = "_GR"
             LI_Work = LI_GrpSerNo.
   ELSE
      ASSIGN LC_Work = POLCOM.Product
             LI_Work = POLCOM.Policy_No.
   FIND INSURED WHERE INSURED.Product = LC_Work
                  AND INSURED.Policy_No = LI_Work
                  AND INSURED.PIN = LI_InsPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE INSURED THEN DO:
      MESSAGE LC_Insured "is NOT Insured under Policy:" 
              POLCOM.Product "/" POLCOM.Policy_No SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
      ASSIGN INS-REC = RECID(INSURED).
      REPOSITION INS-BRW TO RECID(INS-REC) NO-ERROR.
      IF INSURED.InsStatus = "2" THEN DO:
         MESSAGE LC_Insured "is NOT COVERED any more under Policy:" 
                 POLCOM.Product "/" POLCOM.Policy_No SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
         ASSIGN LL_XGracia = yes.
      END.
   END.
   APPLY "VALUE-CHANGED" TO INS-BRW.
   APPLY "ENTRY" TO INS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_SMANo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_SMANo MAIN-FRAME
ON ENTRY OF LI_SMANo IN FRAME MAIN-FRAME /* Risk no */
DO:
   DISABLE Btn_OK WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_SMANo MAIN-FRAME
ON LEAVE OF LI_SMANo IN FRAME MAIN-FRAME /* Risk no */
DO:
   ASSIGN LI_SMANo.
   IF LI_SMANo = 0 THEN RETURN.
   IF PRODUCT.Group_Pol THEN DO:
      FIND LAST GRPMBR WHERE GRPMBR.Grp_SerNo  = LI_GrpSerNo
                         AND GRPMBR.Grp_CertNo = LI_SMANo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GRPMBR THEN DO:
         LC_Work = (IF GL_Develop THEN ("Group s/n: " + TRIM(STRING(LI_GrpSerNo))) ELSE "").
         MESSAGE "Could Not Find Certificate:" LI_SMANo SKIP
                 LC_Work
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      FIND INSURED WHERE INSURED.Product = "_GR"
                     AND INSURED.Policy_No = LI_GrpSerNo
                     AND INSURED.PIN = GRPMBR.PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE INSURED THEN DO:
         LC_Work = (IF GL_Develop THEN ("Group s/n: " + TRIM(STRING(LI_GrpSerNo))) ELSE "").
         MESSAGE "Could Not Find Certificate:" LI_SMANo "Insured Record!" SKIP
                 LC_Work
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      ASSIGN INS-REC = RECID(INSURED).
      REPOSITION INS-BRW TO RECID(INS-REC) NO-ERROR.
      IF INSURED.InsStatus = "2" THEN DO:
         MESSAGE LC_Insured "is NOT COVERED any more under Policy:" 
                 POLCOM.Product "/" POLCOM.Policy_No SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
      APPLY "VALUE-CHANGED" TO INS-BRW.
      APPLY "ENTRY" TO INS-BRW.
   END.
   ELSE DO:
      IF LI_SMANo > T_POLCOM.Nbr_Risks THEN DO:
         MESSAGE "Invalid Subject Matter Assured no!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      OPEN QUERY COVER-BRW
             FOR EACH T_POLATM WHERE T_POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                                 AND T_POLATM.SMA_No = LI_SMANo NO-LOCK,
                 EACH COVERAGE OF T_POLATM NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_OldClaimFlag
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_OldClaimFlag MAIN-FRAME
ON VALUE-CHANGED OF LL_OldClaimFlag IN FRAME MAIN-FRAME /* Old Claim */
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


&Scoped-define BROWSE-NAME POL-BRW
&Scoped-define SELF-NAME POL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-BRW MAIN-FRAME
ON ENTRY OF POL-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN INSURED.InsStatus:VISIBLE = no
          Btn_OK:SENSITIVE = no.
 /*  APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-BRW MAIN-FRAME
ON VALUE-CHANGED OF POL-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE T_POLCOM THEN DO:
     ASSIGN Bn_Policy:SENSITIVE = (T_POLCOM.Pol_SerNo <> POLCOM.Pol_SerNo)
            LI_GrpSerNo = T_POLCOM.Proposal.
     IF NOT PRODUCT.Group_Pol THEN DO:
        OPEN QUERY INS-BRW
               FOR EACH INSURED WHERE INSURED.Product = T_POLCOM.Product
                                  AND INSURED.Policy_No = T_POLCOM.Policy_No NO-LOCK,
                   EACH PERSONS OF INSURED NO-LOCK
                   BY INSURED.CertNo
                   BY INSURED.Dep_no.
        OPEN QUERY COVER-BRW
               FOR EACH T_POLATM WHERE T_POLATM.Pol_SerNo = T_POLCOM.Pol_SerNo NO-LOCK,
                   EACH COVERAGE OF T_POLATM NO-LOCK.
        ASSIGN LI_SMANo:SENSITIVE = (T_POLCOM.Nbr_Risks > 1).
     END.
     ELSE DO:
        IF LL_Medical THEN DO:
           OPEN QUERY INS-BRW
                  FOR EACH INSURED WHERE INSURED.Product = "_GR"
                                     AND INSURED.Policy_No = LI_GrpSerNo NO-LOCK,
                      EACH PERSONS OF INSURED NO-LOCK
                      BY INSURED.CertNo
                      BY INSURED.Dep_no.
        END.
        ELSE DO:
           OPEN QUERY INS-BRW
                  FOR EACH INSURED WHERE INSURED.Product = "_GR"
                                     AND INSURED.Policy_No = LI_GrpSerNo 
                                     AND INSURED.Dep_no = 0 NO-LOCK,
                      EACH PERSONS OF INSURED NO-LOCK
                      BY INSURED.CertNo.
        END.
        OPEN QUERY COVER-BRW
               FOR EACH T_POLATM WHERE T_POLATM.Pol_SerNo = T_POLCOM.Pol_SerNo NO-LOCK,
                   EACH COVERAGE OF T_POLATM NO-LOCK.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
ASSIGN LL_Marine    = (PRODUCT.Category = "M")
       LL_OpenCover = LL_Marine AND PRODUCT.Open_Cover
       LL_Medical   = (PRODUCT.Category = "H")
       LL_DefineInsPIN = LL_Medical OR PRODUCT.Group_Pol
       LL_SuspendPol  = no
       LL_GrpOldNoData = no.
RUN lib\SysParam.p ("_SYSTEM.INI", "_GRP-OLD-NODATA", OUTPUT LC_Work).
 IF RETURN-VALUE = "" THEN 
    LL_GrpOldNoData = (LC_Work = "no").
LL_GrpOldNoData = LL_GrpOldNoData AND POLCOM.OldSystem.
RUN lib\GetFull.p  ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT LC_Status).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
       
FIND CODES WHERE CODES.Tbl_Name = "_NT-ENDORSEMENTS"
             AND CODES.Code     = "SUSPEND-POLICY" NO-LOCK NO-ERROR.
IF AVAILABLE CODES AND
   LOOKUP(POLCOM.Product, CODES.Eng_Full) > 0 THEN 
   LL_SuspendPol = yes.

FOR EACH B_POLCOM WHERE B_POLCOM.Rec_Type  = (IF POLCOM.Rec_Type = "0" THEN "0" ELSE "1")
                    AND B_POLCOM.Product   = POLCOM.Product
                    AND B_POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK:
    IF LL_OpenCover THEN DO:
       IF NOT POLCOM.OldSystem AND 
          B_POLCOM.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT.
       IF B_POLCOM.Status_Code = "C" THEN NEXT.
    END.
    CREATE T_POLCOM.
    BUFFER-COPY B_POLCOM
             TO T_POLCOM.
    FOR EACH POLATM WHERE POLATM.Pol_SerNo = B_POLCOM.Pol_SerNo NO-LOCK:
        CREATE T_POLATM.
        BUFFER-COPY   POLATM
                 TO T_POLATM.
    END.
END.
FOR EACH B_POLCOM WHERE B_POLCOM.Rec_Type = "2"
                    AND B_POLCOM.Product   = POLCOM.Product
                    AND B_POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK:
    IF LL_OpenCover THEN DO:
       IF B_POLCOM.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT.       
       IF B_POLCOM.Status_Code = "C" THEN NEXT.
    END.
    CREATE T_POLCOM.
    BUFFER-COPY B_POLCOM
             TO T_POLCOM.
    FOR EACH POLATM WHERE POLATM.Pol_SerNo = B_POLCOM.Pol_SerNo NO-LOCK:
        CREATE T_POLATM.
        BUFFER-COPY   POLATM
                 TO T_POLATM.
    END.
END.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN CRLF = chr(13) + chr(10).
   IF PL_OldClaim THEN
      FRAME MAIN-FRAME:TITLE = "Creating an OLD System Claim Record".
   RUN SetFrame.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   RUN enable_UI.
   IF PL_OldClaim THEN DO:
      ASSIGN LL_OldClaimFlag = yes
             LL_OldClaimFlag:SCREEN-VALUE = "yes"
             LL_OldClaimFlag:VISIBLE = yes
             LL_OldClaimFlag:SENSITIVE = yes.
   END.
   IF GC_CoDir = "AROPE" THEN DO:
      LD_Declared = TODAY.
      DISPLAY LD_Declared WITH FRAME MAIN-FRAME.
      DISABLE LD_Declared WITH FRAME MAIN-FRAME.
   END.
   APPLY "ENTRY" TO POL-BRW.
   
   WAIT-FOR CHOOSE OF Btn_OK IN FRAME {&FRAME-NAME}
         OR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.

RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckSuspension MAIN-FRAME 
PROCEDURE CheckSuspension :
/*------------------------------------------------------------------------------
  Purpose: Check if a Suspension Record Cover Claim date
------------------------------------------------------------------------------*/
DEF VAR LD_SusFrom  AS DATE  NO-UNDO.
DEF VAR LD_SusTo    AS DATE  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF NOT LL_SuspendPol THEN RETURN "".
   FOR EACH POLEND WHERE /* Pol_SerNo = LI_PolSerNo */
                         POLEND.Product = POLCOM.Product
                     AND POLEND.Policy_No = POLCOM.Policy_No
                     AND POLEND.Sub_SerNo > 0 
                     AND ENTRY(1,POLEND.EndType) = "SUS" NO-LOCK:
       ASSIGN LD_SusFrom = DATE(ENTRY(2,POLEND.EndType))
              LD_SusTo   = DATE(ENTRY(3,POLEND.EndType)).
       IF LD_ClaimDate >= LD_SusFrom AND
          LD_ClaimDate <  LD_SusTo THEN DO:
          LL_Work = no.
          MESSAGE "Claim Occured During Policy Suspension Period:" SKIP
                  "   From:" STRING(LD_SusFrom,"99/99/9999")
                  "To:"   STRING(LD_SusTo,"99/99/9999") SKIP(1)
                  "    CLAIM SHOULD NOT BE COVERED." SKIP(1)
                  "Would you like to Settle Claim as X/Gracia?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Decide..."
           UPDATE LL_Work.
          IF NOT LL_Work THEN RETURN "ERROR".
          LL_XGracia = yes.
          LEAVE.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateClaim MAIN-FRAME 
PROCEDURE CreateClaim :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF VAR LI_NewClaimSerNo        AS INT      NO-UNDO.
DEF VAR LC_Errors               AS CHAR     NO-UNDO.

ASSIGN LC_Errors = (IF LD_Claimed = 0 
                       THEN ("- Claim Amount is NIL." +
                             (IF LC_Claimants = ""
                                 THEN (CRLF + "- Missing Claimant(s) data.")
                                 ELSE ""))
                       ELSE "").
IF PL_OldClaim THEN DO:
   RUN GetOldClaimNo.
   IF RETURN-VALUE <> "" OR
      LI_ClaimNo = 0 THEN RETURN "ERROR".
END.

DO TRANSACTION
   WITH FRAME MAIN-FRAME
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   
   FIND LAST B-CLAIMS USE-INDEX CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-CLAIMS THEN DO:
      IF LOCKED B-CLAIMS THEN DO:
         MESSAGE "Someone else is Creating a New Claim Right Now" SKIP
                 "Please, Retry in a few Seconds."
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO, RETURN "ERROR".
      END.
      ASSIGN LI_NewClaimSerNo = 1.
   END.
   ELSE DO:
      ASSIGN LI_NewClaimSerNo = B-CLAIMS.ClaimSerNo + 1.
   END.

   CREATE CLAIMS.
   ASSIGN CLAIMS.ClaimSerNo     = LI_NewClaimSerNo
          CLAIMS.Pol_SerNo      = T_POLCOM.Pol_SerNo
          CLAIMS.Product        = T_POLCOM.Product
          CLAIMS.Policy_No      = T_POLCOM.Policy_No
          CLAIMS.Src_of_Bus     = T_POLCOM.Src_of_Bus
          CLAIMS.Cur_Code       = T_POLCOM.Cur_Code
          CLAIMS.PIN            = LI_InsPIN
          CLAIMS.SMA_No         = LI_SMANo
          CLAIMS.SMA_Desc       = LC_SMADesc
          CLAIMS.DateOccured    = LD_ClaimDate
          CLAIMS.DateDeclared   = LD_Declared
          LI_ClaimYear          = YEAR(LD_Declared)
          CLAIMS.ClaimYear      = LI_ClaimYear
          CLAIMS.DeclSigned     = LL_DeclSigned
          CLAIMS.ClaimedAmt     = LD_Claimed
          CLAIMS.Claimants      = LC_Claimants
          CLAIMS.ClaimLink      = LI_ClaimLink
          CLAIMS.ClaimStatus    = "1"           /* Pending */
          CLAIMS.Sub_Journal    = LC_Journal
          CLAIMS.ClaimNo        = LI_ClaimNo
          CLAIMS.StatusDate     = TODAY
          CLAIMS.StatusNotes    = "New Claim"
          CLAIMS.LastUpdate     = TODAY
          CLAIMS.User_No        = GI_UserNo
          CLAIMS.ToReview       = yes
          CLAIMS.ReviewDate     = TODAY
          CLAIMS.CashLoss       = no
          CLAIMS.CatastrophyNo  = 0
          CLAIMS.ClaimDesc      = ""
          CLAIMS.ClaimEval      = 0
          CLAIMS.ClaimPaid      = 0
          CLAIMS.ClassList      = ""
          CLAIMS.CoverList      = ""
          CLAIMS.CriticalClaim  = no
          CLAIMS.ExpertNotified = ?
          CLAIMS.ExpertPIN      = 0
          CLAIMS.ExpertReport   = no
          CLAIMS.FeesEval       = 0
          CLAIMS.LegalAction    = no
          CLAIMS.LegalFileRef   = ""
          CLAIMS.LFeesPaid      = 0
          CLAIMS.Liability      = 0
          CLAIMS.RecoverFrom    = ""
          CLAIMS.RecoveryAmt    = 0
          CLAIMS.RecoveryEval   = 0
          CLAIMS.WordIdx        = ""
          CLAIMS.XFeesPaid      = 0
          CLAIMS.ClaimErrors    = LC_Errors
          CLAIMS.XGracia        = LL_XGracia
          CLAIMS.XGUser         = (IF LL_XGracia THEN GI_UserNo ELSE 0).

    IF CLAIMS.ClaimNo = 0 OR
       CLAIMS.Sub_Journal = "" THEN DO:
       RELEASE B-CLAIMS.
       FIND LAST B-CLAIMS WHERE B-CLAIMS.Sub_Journal = LC_Journal
                            AND B-CLAIMS.ClaimYear   = LI_ClaimYear
                            USE-INDEX CLMOFFICIAL EXCLUSIVE-LOCK 
                             NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-CLAIMS THEN DO:
          IF LOCKED B-CLAIMS THEN DO:
             MESSAGE "Someone else is Getting an New Official Claim#" SKIP
                     "Right Now.  -  Please, Retry in a few Seconds."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO, RETURN "ERROR".
          END.
          ASSIGN LI_ClaimNo = 1.
       END.
       ELSE DO:
          ASSIGN LI_ClaimNo = B-CLAIMS.ClaimNo + 1.
       END.
       ASSIGN CLAIMS.ClaimNo = LI_ClaimNo.
    END.
    ASSIGN PI_ClaimSerNo = CLAIMS.ClaimSerNo.

    IF PRODUCT.Prod_Scod = "X" OR
       PRODUCT.Group_Pol OR
       (PRODUCT.Ins_Person AND PRODUCT.TemplateCode = "") THEN DO:
       ASSIGN LC_Program = "insur\claims\Insured.p".
    END.
    ELSE DO:
       IF PRODUCT.TemplateCode <> "" THEN
          ASSIGN LC_Program = (IF LL_Medical THEN "insur\claims\Insured.p"
                                  ELSE ("insur\claims\" + PRODUCT.TemplateCode + "-SA.p")).
       ELSE DO:
          IF PRODUCT.Category = "M" THEN /* Marine */
             ASSIGN LC_Program = "insur\claims\Marine.p".
          ELSE DO:
             IF PRODUCT.SMAAdr THEN
                ASSIGN LC_Program = "insur\claims\SMAAdr.p".
             ELSE
                ASSIGN LC_Program = "".
          END.
       END.
    END.
    LC_Program = GetProgram (LC_Program, GL_Develop).
    IF LC_Program <> "" AND
       SEARCH(LC_Program) <> ? THEN DO:
       IF NOT LL_Medical THEN DO:
          RUN VALUE(LC_Program) (CLAIMS.Pol_SerNo, CLAIMS.SMA_No, OUTPUT LC_SMADesc).
       END.
       ELSE DO:
          RUN MedicalSMA.
       END.
       IF RETURN-VALUE = "" THEN DO:
          ASSIGN CLAIMS.SMA_Desc = LC_SMADesc.
       END.
    END.
    /* DEBUGGING SMADesc
    MESSAGE LC_SMADesc.
    UNDO, RETURN "ERROR".
    */
    RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
    ASSIGN CLAIMS.WordIdx = LC_Words.
    IF PL_OldClaim THEN DO:
       LC_MsgLog = "CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
                   STRING(CLAIMS.ClaimYear,"9999") + "/" +
                   TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " - CREATED AS AN OLD CLAIM.".
       RUN SysLog IN DQ-LIB1 (LC_MsgLog).
       RUN DBSysLog IN DQ-LIB1 ("CLM","Old Claim",60,LC_MsgLog).
    END.
    IF LL_XGracia THEN DO:
       LC_MsgLog = "CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
                   STRING(CLAIMS.ClaimYear,"9999") + "/" +
                   TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " - ACCEPTED ON EX-GRACIA BASIS.".
       RUN SysLog IN DQ-LIB1 (LC_MsgLog).
       RUN DBSysLog IN DQ-LIB1 ("CLM","X/Gracia Claim",30,LC_MsgLog).
    END.
    IF LC_MaintPeriod <> "" THEN DO:
       LC_MaintPeriod = "CLAIM NO: " + STRING(CLAIMS.Sub_Journal,"XX/") + 
                        STRING(CLAIMS.ClaimYear,"9999") + "/" +
                        TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " - " +
                        LC_MaintPeriod.
       RUN DBSysLog IN DQ-LIB1 ("CLM","MaintPeriod",30,LC_MaintPeriod).
END.
    RELEASE B-CLAIMS.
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
  DISPLAY LC_ProdName LC_Status LI_InsPIN LC_Insured LC_Currency LD_ClaimDate 
          LI_PolSerNo LD_Declared LL_DeclSigned LD_Claimed LC_Claimants LI_SMANo 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE INSURED THEN 
    DISPLAY INSURED.InsStatus 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Product POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Pol_SerNo 
          POLCOM.PIN POLCOM.PolicyName POLCOM.Nbr_Risks POLCOM.Inception 
          POLCOM.Endors_No POLCOM.Agt_Code POLCOM.Src_of_Bus POLCOM.Expiry 
          POLCOM.EndInception POLCOM.AB_Ref POLCOM.Issued POLCOM.Status_Date 
          POLCOM.Fac_Share POLCOM.OldSystem 
      WITH FRAME MAIN-FRAME.
  ENABLE POLCOM.Src_of_Bus POLCOM.OldSystem Bn_Policy POL-BRW COVER-BRW INS-BRW 
         LD_ClaimDate LD_Declared LL_DeclSigned LD_Claimed Bn_Exclusions 
         LC_Claimants Btn_Cancel INSURED.InsStatus 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetOldClaimNo MAIN-FRAME 
PROCEDURE GetOldClaimNo :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_LastClaimNo AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LC_Work = "Enter Claim Official No (as per your books) of the Claim you're" +
             " Creating for Policy No: " + POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
             " (Policy Holder: " + POLCOM.PolicyName.
   RUN util\InpInt.w ("Claim Official No",
                      "Creating an OLD System Claim...",
                      ">>>>>>>>9",
                      LC_Work,
                      INPUT-OUTPUT LI_ClaimNo).
   IF RETURN-VALUE <> "" OR
      LI_ClaimNo = 0 THEN RETURN "ERROR".
   ASSIGN LI_ClaimYear = YEAR(LD_Declared).
   FIND B-CLAIMS WHERE B-CLAIMS.Sub_Journal = LC_Journal
                   AND B-CLAIMS.ClaimYear   = LI_ClaimYear
                   AND B-CLAIMS.ClaimNo     = LI_ClaimNo NO-LOCK NO-ERROR.
   IF AVAILABLE B-CLAIMS THEN DO:
      MESSAGE "Claim No:" LC_Journal "/" LI_ClaimYear "/" LI_ClaimNo SKIP(1)
              "Already exists for Policy No:" B-CLAIMS.Product "/" B-CLAIMS.Policy_No SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LI_ClaimYear = YEAR(TODAY) THEN DO:
      FIND LAST B-CLAIMS WHERE B-CLAIMS.Sub_Journal = LC_Journal
                           AND B-CLAIMS.ClaimYear   = YEAR(TODAY)
                           USE-INDEX CLMOFFICIAL NO-LOCK NO-ERROR.
      IF AVAILABLE B-CLAIMS THEN DO:
         ASSIGN LI_LastClaimNo = B-CLAIMS.ClaimNo.
         IF LI_ClaimNo >= B-CLAIMS.ClaimNo THEN DO:
            MESSAGE "Claim No:" LC_Journal "/" LI_ClaimYear "/" LI_ClaimNo SKIP(1)
                    "is INVALID, since it's Greater that the Last on File!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            IF NOT GL_Develop THEN 
               RETURN "ERROR".
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MedicalSMA MAIN-FRAME 
PROCEDURE MedicalSMA :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_IPDesc       AS CHAR NO-UNDO.
DEF VAR LC_OPDesc       AS CHAR NO-UNDO.
DEF VAR LC_Class        AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T_POLATM NO-LOCK:
       IF SUBSTR(T_POLATM.DeductData,1,2) = "IP" THEN DO:
          ASSIGN LC_Class = ENTRY(INTEGER(SUBSTR(T_POLATM.DeductData,3,1)),
                            "DE-LUXE,FIRST,SECOND,THIRD") + " CLASS"
                 LC_IPDesc = "IN-PATIENT " + LC_Class + "- Limit: " + TRIM(STRING(T_POLATM.SI_Amt,">>>,>>>,>>9")) + " " + LC_CYCode + chr(13) + chr(10) +
                      "CNSS: " + ENTRY(3, T_POLATM.DeductData) + chr(13) + chr(10) +
                      "Deductible: " + TRIM(STRING(T_POLATM.Deduct_Pct,">>9%")) + " /Claim" + chr(13) + chr(10) +
                      "Exclusions: " + ENTRY(4, T_POLATM.DeductData).
       END.
       ELSE DO:
          IF T_POLATM.SI_Amt = 0 THEN
             LC_OPDesc = "OUT-PATIENT: NOT COVERED".
          ELSE
             LC_OPDesc = "OUT-PATIENT - Limit: " + TRIM(STRING(T_POLATM.SI_Amt,">>>,>>>,>>9")) + " " + LC_CYCode + chr(13) + chr(10) +
                         " Deductible: " + TRIM(STRING(T_POLATM.Deduct_Pct,">>9%")) + " /Claim" + chr(13) + chr(10) +
                         " #DR.Visits: " + ENTRY(2,T_POLATM.DeductData) + chr(13) + chr(10) +
                         " Max./Visit: " + ENTRY(3,T_POLATM.DeductData) + " " + LC_CYCode.
       END.
   END.
   LC_SMADesc = LC_IPDesc + chr(13) + chr(10) + chr(13) + chr(10) + LC_OPDesc.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetError MAIN-FRAME 
PROCEDURE SetError :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Message AS CHAR NO-UNDO.
MESSAGE PC_Message
   VIEW-AS ALERT-BOX ERROR.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME
   ON ERROR UNDO, RETURN "ERROR":
   RUN lib\CanDoIt.p  ("CLAIMS", "EX-GRACIA", OUTPUT LL_CanXGracia).
   RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Currency).
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   ASSIGN LC_CYCode   = ENTRY(2, LC_Currency)
          LC_Currency = ENTRY(1, LC_Currency)
          LD_Claimed:LABEL = "Amount/" + LC_CYCode.
   IF POLCOM.InsPIN > 0 THEN DO:
      RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_Insured).
      ASSIGN LI_InsPIN = POLCOM.InsPIN
             LI_InsPIN:SENSITIVE = LL_Medical OR PRODUCT.Group_Pol.
   END.
   ELSE DO:
      ASSIGN LI_InsPIN = 0
             LI_InsPIN:SENSITIVE = PRODUCT.Group_Pol AND (LL_GrpOldNoData = no)
             LC_Insured = "".
   END.
   ASSIGN LC_ProdName = PRODUCT.Prod_Desc.
   IF NOT PRODUCT.Group_Pol OR
      (PRODUCT.Group_Pol AND
       LL_GrpOldNoData) THEN DO:
      ASSIGN T_POLATM.SI_Amt:LABEL IN BROWSE COVER-BRW = "Sum Insured/" + LC_CYCode
             LI_SMANo:SENSITIVE = (POLCOM.Nbr_Risks > 1)
             LI_SMANo:LABEL     = "Risk no"
             LI_SMANo           = 1.
      OPEN QUERY INS-BRW
             FOR EACH INSURED WHERE INSURED.Product = POLCOM.Product
                                AND INSURED.Policy_No = POLCOM.Policy_No NO-LOCK,
                 EACH PERSONS OF INSURED NO-LOCK.
      OPEN QUERY COVER-BRW
             FOR EACH T_POLATM WHERE T_POLATM.Pol_SerNo = T_POLCOM.Pol_SerNo 
                                 AND T_POLATM.SMA_No = LI_SMANo NO-LOCK,
                 EACH COVERAGE OF T_POLATM NO-LOCK.
   END.
   ELSE DO:
      ASSIGN COVER-BRW:VISIBLE  = yes
             LI_SMANo:SENSITIVE = yes
             LI_SMANo:LABEL     = "Certificate no"
             LI_GrpSerNo        = 0
             T_POLATM.SI_Amt:LABEL IN BROWSE COVER-BRW = "Sum Insured/" + LC_CYCode
             LI_GrpSerNo = POLCOM.Proposal.
         /* RUN insur\GrpSerNo.p (POLCOM.Pol_SerNo, OUTPUT LI_GrpSerNo).*/
      FIND FIRST GRPPOL WHERE GRPPOL.Grp_SerNo = LI_GrpSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GRPPOL THEN DO:
         MESSAGE "Could Not Find Group Insurance Policy Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN Btn_OK:SENSITIVE = no.
      END.
      ELSE DO:
         /*MESSAGE "G.s/n:" LI_GrpSerNo SKIP
                 "P.s/n:" POLCOM.Pol_SerNo SKIP
                 "P.Inc:" GRPPOL.Inception. */
         RUN insur\group\GrpAtm.p (POLCOM.Pol_SerNo, GRPPOL.Inception, OUTPUT LI_GrpSerNo).
         /* MESSAGE LI_GrpSerNo. */
         OPEN QUERY COVER-BRW
                FOR EACH T_POLATM WHERE T_POLATM.Pol_SerNo = T_POLCOM.Pol_SerNo NO-LOCK,
                    EACH COVERAGE OF T_POLATM NO-LOCK.
         ASSIGN Btn_OK:SENSITIVE = yes.
      END.
      IF LL_Medical THEN DO:
         OPEN QUERY INS-BRW
                FOR EACH INSURED WHERE INSURED.Product = "_GR"
                                   AND INSURED.Policy_No = LI_GrpSerNo NO-LOCK,
                    EACH PERSONS OF INSURED NO-LOCK
                    BY INSURED.CertNo
                    BY INSURED.Dep_no.
      END.
      ELSE DO:
         OPEN QUERY INS-BRW
                FOR EACH INSURED WHERE INSURED.Product = "_GR"
                                   AND INSURED.Policy_No = LI_GrpSerNo 
                                   AND INSURED.Dep_no = 0 NO-LOCK,
                    EACH PERSONS OF INSURED NO-LOCK
                    BY INSURED.CertNo.
      END.
      GET FIRST INS-BRW.
      IF AVAILABLE INSURED THEN
         LI_InsPIN:SENSITIVE = yes.
   END.
   IF POLCOM.Src_of_Bus = "1" THEN
      DISPLAY POLCOM.AB_Share
         WITH FRAME MAIN-FRAME.
   OPEN QUERY POL-BRW
          FOR EACH T_POLCOM NO-LOCK.
   DISPLAY POL-BRW WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMedicalSI MAIN-FRAME 
PROCEDURE SetMedicalSI :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Class AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T_POLATM:
       ASSIGN T_POLATM.SI_Amt      = 0
              T_POLATM.Deduct_Mode = "0" /* none */
              T_POLATM.Deduct_Pct  = 0
              T_POLATM.Deduct_Min  = 0
              T_POLATM.DeductData  = "".
   END.
   FIND MSMADEP WHERE MSMADEP.PIN        = LI_InsPIN
                  AND MSMADEP.Product    = T_POLCOM.Product
                  AND MSMADEP.Policy_No  = T_POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MSMADEP THEN RETURN "".
   LC_Program = GetProgram("insur\prod\MedLimit.p", GL_Develop).
   RUN VALUE(LC_Program) (T_POLCOM.Product, T_POLCOM.Str_No, 
                          SUBSTR(MSMADEP.IP_Class,2,1), 
                          SUBSTR(MSMADEP.OPCode,2,1),
                          OUTPUT LC_Work).
   /* LC_Work Structure: (IPLimit,IPDed%,OPLimit,OPDed%,#Dr.Visits,Visit Limit) */

   FIND FIRST T_POLATM WHERE T_POLATM.Cover = "MEDIP" NO-ERROR.
   IF AVAILABLE T_POLATM THEN 
      ASSIGN T_POLATM.SI_Amt      = DECIMAL(ENTRY(1, LC_Work))
             T_POLATM.Deduct_Pct  = DECIMAL(ENTRY(2, LC_Work))
             T_POLATM.Deduct_Mode = "1"   /* EEL */
             LC_CLass = STRING(INTEGER(SUBSTR(MSMADEP.IP_Class,2,1)) + 1, "9")
             T_POLATM.DeductData  = "IP" + LC_Class + "," +
                     STRING(MSMADEP.CoIns,">>9") + "," +
                     STRING(MSMADEP.IP_CNSS,"CNSS/NO-CNSS") + "," +
                     (IF MSMADEP.Exclusions = "" THEN "NONE" 
                         ELSE REPLACE(MSMADEP.Exclusions, ",", "|")).
   FIND FIRST T_POLATM WHERE T_POLATM.Cover = "MEDOP" NO-ERROR.
   IF AVAILABLE T_POLATM THEN 
      ASSIGN T_POLATM.SI_Amt      = DECIMAL(ENTRY(3, LC_Work))
             T_POLATM.Deduct_Pct  = DECIMAL(ENTRY(4, LC_Work))
             T_POLATM.Deduct_Mode = "1"  /* EEL */
             T_POLATM.DeductData  = "OP," + ENTRY(5, LC_Work) + "," + ENTRY(6, LC_Work).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPolicyRecord MAIN-FRAME 
PROCEDURE SetPolicyRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND POLCOM WHERE POLCOM.Pol_SerNo = LI_PolSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".
   RUN SetFrame.
   FIND T_POLCOM WHERE T_POLCOM.Pol_SerNo = LI_PolSerNo NO-LOCK NO-ERROR.
   REPOSITION POL-BRW TO RECID RECID(T_POLCOM) NO-ERROR.
   APPLY "VALUE-CHANGED" TO POL-BRW.
END.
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
   FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                  AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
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
DEF VAR LR_TPOLCOM AS RECID NO-UNDO.
DEF VAR LI_MaintDays    AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_ClaimDate
          LD_Declared
          LI_InsPIN
          LL_DeclSigned
          LD_Claimed
          LC_Claimants
          LC_Journal = ""
          LI_ClaimNo = (IF PL_OldClaim THEN LI_ClaimNo ELSE 0)
          LI_ClaimLink = 0
          LL_XGracia   = (IF PRODUCT.Group_Pol THEN LL_XGracia ELSE no)
          LC_MaintPeriod = "".
   IF LD_ClaimDate = ? OR 
      LD_ClaimDate > TODAY THEN DO:
      RUN SetError("Invalid Claim Date!").
      RETURN "ERROR".
   END.

   /* Check if Claim already exists */
   IF LL_DefineInsPIN THEN DO:
      FIND FIRST B-CLAIMS WHERE B-CLAIMS.Product = POLCOM.Product
                            AND B-CLAIMS.Policy_No = POLCOM.Policy_No
                            AND B-CLAIMS.SMA_No    = LI_SMANo
                            AND B-CLAIMS.DateOccured = LD_ClaimDate 
                            AND B-CLAIMS.PIN         = LI_InsPIN
                            USE-INDEX CLMBYPOL NO-LOCK NO-ERROR.
      IF AVAILABLE B-CLAIMS THEN DO:
         IF B-CLAIMS.ClaimStatus = "1" THEN DO:
            LL_Work = ?.
            MESSAGE "A Claim with Same Occurence Date" SKIP
                    "Already Exists for this Policy,"  SKIP
                    "   and is Still NOT CLOSED." SKIP(1)
                    "Official Claim#" B-CLAIMS.Sub_Journal "/" B-CLAIMS.ClaimYear "/" B-CLAIMS.ClaimNo SKIP(1)
                    "    Is it the Same Claim?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
              TITLE "Please Confirm..."
             UPDATE LL_Work.
            IF LL_Work = ? THEN RETURN "ERROR".
            IF LL_Work = yes THEN DO:
               MESSAGE "Then, Please press Cancel and Update the" SKIP
                       "Claim#" B-CLAIMS.Sub_Journal "/" B-CLAIMS.ClaimYear "/" B-CLAIMS.ClaimNo SKIP(1)
                  VIEW-AS ALERT-BOX INFORMATION.
               RETURN "ERROR".
            END.
         END.
         ELSE DO:
            ASSIGN LL_Work = no
                   LI_ClaimLink = B-CLAIMS.ClaimSerNo.
            MESSAGE "A Claim with Same Occurence Date" SKIP
                    "Already Exists for this Policy."  SKIP(1)
                    "Official Claim#" B-CLAIMS.Sub_Journal "/" B-CLAIMS.ClaimYear "/" B-CLAIMS.ClaimNo SKIP(1)
                    "Is this Claim Linked to Claim s/n" LI_ClaimLink "?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please Confirm..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN 
               LI_ClaimLink = 0.
         END.
      END.
   END.
   IF LD_Declared = ? OR
      LD_Declared > TODAY OR
      (YEAR(LD_Declared) <> YEAR(TODAY) AND NOT PL_OldClaim) THEN DO:
      RUN SetError("Invalid Claim Declaration Date!").
      RETURN "ERROR".
   END.
   IF LD_Declared < LD_ClaimDate THEN DO:
      IF PRODUCT.Category = "H" THEN DO:
         MESSAGE "ATTENTION!" SKIP(1)
                 "Claim Date is > Claim Declaration Date!" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
      ELSE DO:
         RUN SetError("Invalid Claim Declaration Date!").
         RETURN "ERROR".
      END.
   END.

   IF PL_OldClaim AND
      LD_Declared = TODAY THEN DO:
      RUN SetError("Why Create an Old Claim since Declaration Date is Today!").
      RETURN "ERROR".
   END.
   IF LL_DeclSigned AND 
      LD_Declared = ? THEN DO:
      RUN SetError("Missing Claim Declaration Date!").
      RETURN "ERROR".
   END.
   IF LD_Claimed = 0 THEN DO:
      MESSAGE "Claimed Amount in" LC_CYCode "is NIL!" SKIP(1)
              "       This is just a WARNING"   SKIP(1)
              "A Claim Record will Still be Created." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF LC_Claimants = "" THEN DO:
      MESSAGE "Missing Claimant(s) Information" SKIP(1)
              "       This is just a WARNING"   SKIP(1)
              "A Claim Record will Still be Created." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.

   /* Verify Claim Date with Policy Period */
   ASSIGN LI_PolSerNo = 0
          LD_FromDate = TODAY
          LD_ToDate   = TODAY - 1
          LI_ClaimYear = YEAR(LD_Declared)
          LC_Journal   = ""
          LI_ClaimYear = 0
          LI_ClaimNo   = 0
          LR_TPOLCOM   = RECID(T_POLCOM)
          LL_XGracia   = (IF PRODUCT.Group_Pol THEN LL_XGracia ELSE no).
   
   FOR EACH T_POLCOM NO-LOCK:
       RUN lib\MaintPeriod.p (T_POLCOM.Product, T_POLCOM.Pol_SerNo, 
                              LI_SMANo, OUTPUT LI_MaintDays).
       CASE T_POLCOM.Status_Code:
            WHEN "C" THEN DO:      /* Cancelled */
                 ASSIGN LD_FromDate = (IF T_POLCOM.Endors_No > 0 AND
                                          NOT PRODUCT.Group_Pol  
                                          THEN T_POLCOM.EndInception
                                          ELSE T_POLCOM.Inception)
                        LD_ToDate   = T_POLCOM.Status_Date. /* Cancellation date */
             END.
            WHEN "A" OR WHEN "I" OR WHEN "X" OR WHEN "S" THEN DO:
                 ASSIGN LD_FromDate = (IF T_POLCOM.Endors_No > 0 AND
                                          NOT PRODUCT.Group_Pol
                                          THEN T_POLCOM.EndInception
                                          ELSE T_POLCOM.Inception)
                        LD_ToDate   = T_POLCOM.Expiry + LI_MaintDays. /* Expiry date + Maintenance Period */
                 IF PRODUCT.Category = "H" THEN
                    LD_ToDate = LD_ToDate + 1.
             END.
            OTHERWISE DO:
                 IF T_POLCOM.Rec_Type = "0" AND
                    GC_CoDir = "SNA" AND
                    LOOKUP(T_POLCOM.Product, "GRH,GRL,GRA") > 0 AND
                    T_POLCOM.OldSystem THEN DO:
                 ASSIGN LD_FromDate = (IF T_POLCOM.Endors_No > 0 AND
                                          NOT PRODUCT.Group_Pol
                                          THEN T_POLCOM.EndInception
                                          ELSE T_POLCOM.Inception)
                        LD_ToDate   = T_POLCOM.Expiry. /* Expiry date */
                 IF PRODUCT.Category = "H" THEN
                    LD_ToDate = LD_ToDate + 1.
                 END.
             END.
       END.
       LL_AtExpiry = no.
       IF LL_OpenCover OR
          LL_Marine THEN
          ASSIGN LD_ToDate = TODAY + 1.
       IF LD_ClaimDate >= LD_FromDate AND
          LD_ClaimDate <  LD_ToDate THEN DO:
          ASSIGN LI_PolSerNo = T_POLCOM.Pol_SerNo.
          IF PRODUCT.Category = "H" AND
             (LD_ClaimDate = LD_FromDate OR
              LD_ClaimDate = (LD_ToDate - 1)) THEN DO:
             LL_AtExpiry = yes.
          END.
          IF LD_ClaimDate > (LD_ToDate - LI_MaintDays) THEN DO:
             MESSAGE "ATTENTION!" GC_UserID SKIP(1)
                     "Claim was Covered DUE to a" SKIP(1)
                     "Maintenance Period of:" TRIM(STRING(LI_MaintDays)) "days!" SKIP(1)
                VIEW-AS ALERT-BOX WARNING.
             LC_MaintPeriod = "Claim was Covered due to a Maintenance Period of: " + TRIM(STRING(LI_MaintDays)) + " days.".
          END.
          LEAVE.
       END.
   END.

   IF LI_PolSerNo = 0 THEN DO:
      FIND T_POLCOM WHERE RECID(T_POLCOM) = LR_TPOLCOM NO-LOCK NO-ERROR.
      IF LL_CanXGracia THEN DO:
         LL_Work = no.
         MESSAGE "Claim Not Covered under any Policy Record!" SKIP(1)
                 "Unless you have entered a Wrong Claim Date" SKIP
                 "      You Should Not Settle this Claim."    SKIP(1)
                 "Would you like to Settle Claim as X/Gracia?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN "ERROR".
         ASSIGN LI_PolSerNo = POLCOM.Pol_SerNo
                LL_XGracia  = yes.
      END.
      ELSE DO:
         MESSAGE "Claim Not Covered under any Policy Record!" SKIP(1)
                 "Unless you have entered a Wrong Claim Date" SKIP
                 "      You Should Not Settle this Claim."    SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
         RETURN "ERROR".
      END.
   END.
   ELSE DO:
      IF PRODUCT.Group_Pol AND 
         LL_XGracia THEN DO:
         IF LL_CanXGracia THEN DO:
            LL_Work = no.
            MESSAGE "Claim Not Covered as Defined - Insured Not Covered!" SKIP(1)
                    "Unless you have entered a Wrong Claim Date, or" SKIP
                    "                    a Wrong Insured's PIN," SKIP
                    "      You Should Not Settle this Claim."    SKIP(1)
                    "Would you like to Settle Claim as X/Gracia?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please Confirm..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN RETURN "ERROR".
            ASSIGN LL_XGracia  = yes.
         END.
         ELSE DO:
            MESSAGE "Claim Not Covered under any Policy Record!" SKIP(1)
                    "Unless you have entered a Wrong Claim Date" SKIP
                    "      You Should Not Settle this Claim."    SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
            RETURN "ERROR".
         END.         
     END.
   END.

   DISPLAY LI_PolSerNo
      WITH FRAME MAIN-FRAME.
   RUN CheckSuspension.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   IF NOT LL_XGracia THEN DO:
      FIND T_POLCOM WHERE RECID(T_POLCOM) = LR_TPOLCOM NO-LOCK NO-ERROR.
      IF T_POLCOM.Pol_SerNo <> LI_PolSerNo THEN DO:
         IF NOT LL_AtExpiry OR
            (LL_AtExpiry AND
             LD_ClaimDate <> T_POLCOM.Expiry) THEN DO:
            MESSAGE "Policy Period Covering Claim is Different" SKIP
                    "from the One you were Viewing, I'll Display" SKIP
                    " the Corresponding Policy.  - Please, Verify" SKIP
                    "Displayed Policy Data and Press Save again if" SKIP
                    "Satisfied, in order to Create the Claim Record."
               VIEW-AS ALERT-BOX INFORMATION.
            RUN SetPolicyRecord.
            IF LL_Medical OR
               PRODUCT.Group_Pol THEN
               APPLY "VALUE-CHANGED" TO INS-BRW.
            RETURN "ERROR".
         END.
         ELSE DO:
            IF LL_AtExpiry THEN DO:
               MESSAGE "Claim Occured on the day of Inception/Expiry" SKIP
                       "of 2 Policy Periods - System will Accept either" SKIP
                       "Period based on your Selection." SKIP (1)
                  VIEW-AS ALERT-BOX WARNING.
            END.
            /* RUN CheckSuspension.
            IF RETURN-VALUE <> "" THEN RETURN "ERROR".*/
         END.
      END.
   END.
   IF LC_Journal = "" THEN DO:
      FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE BRANCH THEN DO:
         RUN SetError ("Could not find Insurance Branch: " + PRODUCT.Br_Code).
         RETURN "ERROR".
      END.
      ASSIGN LC_Journal = BRANCH.Sub_Journal.
   END.

   FIND T_POLCOM WHERE T_POLCOM.Pol_SerNo = LI_PolSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T_POLCOM THEN DO:
      MESSAGE "Could Not Locate Policy Record!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LL_Medical OR 
      PRODUCT.Group_Pol THEN DO:
      ASSIGN LL_Work = no
             LC_Work = (IF LL_XGracia THEN "AS X/GRACIA" ELSE "").
      MESSAGE "Creating New Claim For PIN:" LI_InsPIN  SKIP(1)
              "Named:" LC_Insured SKIP(1)
              "       " LC_WORK   SKIP(1)
              "Occured on:"  STRING(LD_ClaimDate, "99/99/9999") SKIP
              "Declared on:" STRING(LD_Declared,  "99/99/9999") SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm New Claim..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
   END.
   RUN CreateClaim.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

