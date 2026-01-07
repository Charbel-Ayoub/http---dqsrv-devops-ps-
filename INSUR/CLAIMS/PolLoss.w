&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR ims.POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
  File: insur\claim\PolLoss.w
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
&ELSE
{incl\UIBisRUN.i}
FIND LAST POLCOM WHERE POLCOM.Rec_Type = "1"
              AND POLCOM.Product  = "MAR" 
              AND POLCOM.Policy_No = 600288 
              NO-LOCK NO-ERROR.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LL_CanDoIt          AS LOG    NO-UNDO.
DEF VAR LC_Program          AS CHAR   NO-UNDO.
DEF VAR LL_Work             AS LOG    NO-UNDO.
DEF VAR LC_MsgLog           AS CHAR   NO-UNDO.
DEF VAR LL_Marine           AS LOG    NO-UNDO.
DEF VAR LL_OpenCover        AS LOG    NO-UNDO.
DEF VAR LL_SuspendPol       AS LOG    NO-UNDO.
DEF VAR LI_SusPeriod        AS INT    NO-UNDO.
DEF VAR LI_FromSeq          AS INT    NO-UNDO.
DEF VAR LI_ToSeq            AS INT    NO-UNDO.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CLM-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CLAIMS B-POLCOM SUBFYL

/* Definitions for BROWSE CLM-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-CLM-BRW CLAIMS.DateOccured ~
CLAIMS.Sub_Journal +  "/"  +  STRING(CLAIMS.ClaimYear,"9999") + "/" + trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) ~
CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1] - CLAIMS.RecoveryAmt[1] ~
(CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1]) - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]) ~
ENTRY (Integer(CLAIMS.ClaimStatus),"Pending,Settled,") ~
IF (CLAIMS.RecoveryAmt[1] > 0) THEN (" x") ELSE ("") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CLM-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CLM-BRW
&Scoped-define OPEN-QUERY-CLM-BRW OPEN QUERY CLM-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.Product = POLCOM.Product ~
 AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK, ~
      EACH B-POLCOM OF CLAIMS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CLM-BRW CLAIMS B-POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-CLM-BRW CLAIMS


/* Definitions for BROWSE SUB-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SUB-BRW SUBFYL.Inception SUBFYL.FC_Net 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUB-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-SUB-BRW
&Scoped-define OPEN-QUERY-SUB-BRW OPEN QUERY SUB-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No ~
 AND SUBFYL.FC_Net <> 0 NO-LOCK, ~
      EACH B-POLCOM OF SUBFYL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SUB-BRW SUBFYL B-POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-SUB-BRW SUBFYL


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Src_of_Bus 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS Bn_Compute Btn_Print Btn_Close SUB-BRW ~
CLM-BRW Bn_Subscriptio LL_Current RECT-2 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Product POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.AB_Share POLCOM.Pol_SerNo POLCOM.Src_of_Bus ~
POLCOM.PolicyName POLCOM.Issued POLCOM.Inception POLCOM.Expiry ~
POLCOM.FirstInception POLCOM.Endors_No POLCOM.EndInception POLCOM.Fac_Share ~
CURRENCY.Cur_Desc 
&Scoped-Define DISPLAYED-OBJECTS LD_FromDate LD_ToDate LL_Period LL_Current ~
LD_TotClaims LD_ClaimsPaid LD_OSClaims LD_Premiums LD_LossRatio 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 CLAIMS.PIN LC_ClaimName 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Claim 
     LABEL "View Claim Record" 
     SIZE 38.2 BY 1.14
     FONT 23.

DEFINE BUTTON Bn_Compute 
     LABEL "Compute Loss Ratio" 
     SIZE 22.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Subscriptio 
     LABEL "View Subscription Details" 
     SIZE 38.2 BY 1.14
     FONT 23.

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_ClaimName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 68.2 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SusPeriod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Policy was Suspended for" 
     VIEW-AS FILL-IN 
     SIZE 20.2 BY 1.1
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Warning AS CHARACTER FORMAT "X(256)":U INITIAL "WATCH-IT" 
     VIEW-AS FILL-IN 
     SIZE 23.2 BY 1.14
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_ClaimsPaid AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Paid Claims" 
     VIEW-AS FILL-IN 
     SIZE 21.4 BY 1.05 TOOLTIP "Claims Paid less Recovery"
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_LossRatio AS DECIMAL FORMAT ">>>,>>9.99< %":U INITIAL 0 
     LABEL "Loss Ratio" 
     VIEW-AS FILL-IN 
     SIZE 21.4 BY 1.24
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_OSClaims AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "O/S Claims" 
     VIEW-AS FILL-IN 
     SIZE 23.2 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_Premiums AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Premiums" 
     VIEW-AS FILL-IN 
     SIZE 21.4 BY 1.05
     BGCOLOR 9 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotClaims AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Paid + O/S" 
     VIEW-AS FILL-IN 
     SIZE 21.4 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.2 BY 3.29.

DEFINE VARIABLE LL_Current AS LOGICAL INITIAL yes 
     LABEL "Current Year Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 46.2 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Period AS LOGICAL INITIAL yes 
     LABEL "Compute Loss Ratio -" 
     VIEW-AS TOGGLE-BOX
     SIZE 29 BY 1
     FGCOLOR 0  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CLM-BRW FOR 
      CLAIMS, 
      B-POLCOM SCROLLING.

DEFINE QUERY SUB-BRW FOR 
      SUBFYL, 
      B-POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CLM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CLM-BRW MAIN-FRAME _STRUCTURED
  QUERY CLM-BRW NO-LOCK DISPLAY
      CLAIMS.DateOccured COLUMN-LABEL " Claim  Date" COLUMN-FGCOLOR 1
      CLAIMS.Sub_Journal +  "/"  +  STRING(CLAIMS.ClaimYear,"9999") + "/" + trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) COLUMN-LABEL "Claim Official#" FORMAT "X(22)"
            COLUMN-FGCOLOR 1
      CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1] - CLAIMS.RecoveryAmt[1] COLUMN-LABEL "Paid - Recovery" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15
      (CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1]) - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]) COLUMN-LABEL "O/S Claim Amount" FORMAT "->>>,>>>,>>>,>>9.99<"
      ENTRY (Integer(CLAIMS.ClaimStatus),"Pending,Settled,") COLUMN-LABEL "Status" FORMAT "X(8)"
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      IF (CLAIMS.RecoveryAmt[1] > 0) THEN (" x") ELSE ("") COLUMN-LABEL "Rc" FORMAT "X(2)"
            COLUMN-FGCOLOR 3 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 91.8 BY 9.1
         BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE BROWSE SUB-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUB-BRW MAIN-FRAME _STRUCTURED
  QUERY SUB-BRW NO-LOCK DISPLAY
      SUBFYL.Inception COLUMN-LABEL "Inception date"
      SUBFYL.FC_Net
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 38.2 BY 10.62
         BGCOLOR 15 FGCOLOR 3 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Product AT ROW 1.14 COL 18.4 COLON-ALIGNED
          LABEL "Policy No"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_No AT ROW 1.14 COL 27.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 42 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.AB_Share AT ROW 1.14 COL 94.4 COLON-ALIGNED
          LABEL "o/Share"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Pol_SerNo AT ROW 1.14 COL 116.6 COLON-ALIGNED
          LABEL "s/n"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05 TOOLTIP "Policy Serial#"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Src_of_Bus AT ROW 1.19 COL 51.8 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 34.2 BY .95
          FONT 23
     POLCOM.PolicyName AT ROW 2.24 COL 18.4 COLON-ALIGNED
          LABEL "Policy Holder"
          VIEW-AS FILL-IN NATIVE 
          SIZE 112.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     POLCOM.Issued AT ROW 3.33 COL 18.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Inception AT ROW 3.33 COL 59.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Expiry AT ROW 3.33 COL 83.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.FirstInception AT ROW 3.33 COL 116.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Endors_No AT ROW 4.43 COL 18.4 COLON-ALIGNED FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 4.43 COL 59.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Fac_Share AT ROW 4.43 COL 116.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     Bn_Compute AT ROW 5.52 COL 2
     LD_FromDate AT ROW 5.52 COL 59.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 5.52 COL 83.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_Print AT ROW 5.52 COL 121.2 HELP
          "Print"
     Btn_Close AT ROW 5.52 COL 127.2
     LL_Period AT ROW 5.57 COL 25
     SUB-BRW AT ROW 7.05 COL 1.8
     CLM-BRW AT ROW 7.05 COL 40.6
     CLAIMS.PIN AT ROW 16.57 COL 48.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     LC_ClaimName AT ROW 16.57 COL 62.2 COLON-ALIGNED NO-LABEL
     Bn_Subscriptio AT ROW 17.81 COL 1.8
     Bn_Claim AT ROW 17.81 COL 40.6
     LC_SusPeriod AT ROW 17.81 COL 110.2 COLON-ALIGNED
     CURRENCY.Cur_Desc AT ROW 19.23 COL 53.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 31.6 BY 1
          FGCOLOR 0 FONT 23
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LL_Current AT ROW 19.38 COL 3.2
     LD_TotClaims AT ROW 20.43 COL 17 COLON-ALIGNED
     LD_ClaimsPaid AT ROW 20.43 COL 53.4 COLON-ALIGNED
     LD_OSClaims AT ROW 20.43 COL 89 COLON-ALIGNED
     LD_Premiums AT ROW 21.57 COL 17 COLON-ALIGNED
     LD_LossRatio AT ROW 21.57 COL 53.4 COLON-ALIGNED
     LC_Warning AT ROW 21.57 COL 89.2 COLON-ALIGNED NO-LABEL
     RECT-2 AT ROW 19.76 COL 2.2
     SPACE(14.99) SKIP(0.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Policy Loss Ratio Analysis".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB SUB-BRW LL_Period MAIN-FRAME */
/* BROWSE-TAB CLM-BRW SUB-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Share IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR BUTTON Bn_Claim IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Desc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.FirstInception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Issued IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ClaimName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LC_ClaimName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_SusPeriod IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_SusPeriod:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Warning IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_ClaimsPaid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_LossRatio IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_OSClaims IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Premiums IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotClaims IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Period IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CLAIMS.PIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       CLAIMS.PIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CLM-BRW
/* Query rebuild information for BROWSE CLM-BRW
     _TblList          = "ims.CLAIMS,ims.B-POLCOM OF ims.CLAIMS"
     _Options          = "NO-LOCK"
     _Where[1]         = "CLAIMS.Product = POLCOM.Product
 AND CLAIMS.Policy_No = POLCOM.Policy_No"
     _FldNameList[1]   > ims.CLAIMS.DateOccured
"CLAIMS.DateOccured" " Claim  Date" ? "date" ? 1 ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"CLAIMS.Sub_Journal +  ""/""  +  STRING(CLAIMS.ClaimYear,""9999"") + ""/"" + trim(String(CLAIMS.ClaimNo,"">>>>>>>>9""))" "Claim Official#" "X(22)" ? ? 1 ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1] - CLAIMS.RecoveryAmt[1]" "Paid - Recovery" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"(CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1]) - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1])" "O/S Claim Amount" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"ENTRY (Integer(CLAIMS.ClaimStatus),""Pending,Settled,"")" "Status" "X(8)" ? ? 1 4 ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"IF (CLAIMS.RecoveryAmt[1] > 0) THEN ("" x"") ELSE ("""")" "Rc" "X(2)" ? ? 3 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE CLM-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUB-BRW
/* Query rebuild information for BROWSE SUB-BRW
     _TblList          = "ims.SUBFYL,ims.B-POLCOM OF ims.SUBFYL"
     _Options          = "NO-LOCK"
     _Where[1]         = "SUBFYL.Product = POLCOM.Product
 AND SUBFYL.Policy_No = POLCOM.Policy_No
 AND SUBFYL.FC_Net <> 0"
     _FldNameList[1]   > ims.SUBFYL.Inception
"SUBFYL.Inception" "Inception date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[2]   = ims.SUBFYL.FC_Net
     _Query            is NOT OPENED
*/  /* BROWSE SUB-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Policy Loss Ratio Analysis */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Claim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Claim MAIN-FRAME
ON CHOOSE OF Bn_Claim IN FRAME MAIN-FRAME /* View Claim Record */
DO:
   IF AVAILABLE CLAIMS THEN 
      RUN ClaimRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Compute MAIN-FRAME
ON CHOOSE OF Bn_Compute IN FRAME MAIN-FRAME /* Compute Loss Ratio */
DO:
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN OpenSubQuery.
   RUN OpenClaimQuery.
   RUN GetLossRatio.
   APPLY "ENTRY" to SUB-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Subscriptio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Subscriptio MAIN-FRAME
ON CHOOSE OF Bn_Subscriptio IN FRAME MAIN-FRAME /* View Subscription Details */
DO:
   RUN Subscriptions.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintLossRatio.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CLM-BRW
&Scoped-define SELF-NAME CLM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLM-BRW MAIN-FRAME
ON VALUE-CHANGED OF CLM-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLAIMS THEN DO:
      ASSIGN Bn_Claim:SENSITIVE = yes.
      RUN lib\GetPName.p (CLAIMS.PIN, no, OUTPUT LC_ClaimName).
      DISPLAY CLAIMS.PIN LC_ClaimName
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE CLAIMS.PIN LC_ClaimName Bn_Claim
        IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate MAIN-FRAME
ON LEAVE OF LD_FromDate IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN LD_FromDate.
   IF LD_FromDate >= TODAY OR
      LD_FromDate < POLCOM.FirstInception THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
              "Valid Range:" STRING(POLCOM.FirstInception,"99/99/9999")
              "-" STRING(TODAY,"99/99/9999") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate MAIN-FRAME
ON LEAVE OF LD_ToDate IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN LD_ToDate.
   IF LD_ToDate < LD_FromDate OR
      LD_ToDate > TODAY THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
              "Valid Range:" STRING(LD_FromDate,"99/99/9999")
              "-" STRING(TODAY,"99/99/9999") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Current
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Current MAIN-FRAME
ON VALUE-CHANGED OF LL_Current IN FRAME MAIN-FRAME /* Current Year Only */
DO:
   IF PRODUCT.Category = "M" THEN DO:
      ASSIGN LL_Current:SCREEN-VALUE = "yes".
      RETURN NO-APPLY.
   END.
   LL_Period:SENSITIVE = PRODUCT.Group_Pol.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN LL_Period = no
             LL_Period:SCREEN-VALUE = "no".
      IF LL_Period:SENSITIVE THEN
         APPLY "VALUE-CHANGED" TO LL_Period.
      ASSIGN LD_FromDate:SCREEN-VALUE = STRING(POLCOM.Inception,"99/99/9999")
             LD_ToDate:SCREEN-VALUE   = STRING(MINIMUM(TODAY,POLCOM.Expiry),"99/99/9999").
   END.
   ELSE DO:
      ASSIGN LD_FromDate:SCREEN-VALUE = STRING(POLCOM.FirstInception,"99/99/9999")
             LD_ToDate:SCREEN-VALUE   = STRING(TODAY,"99/99/9999").
   END.
   RUN OpenSubQuery.
   RUN OpenClaimQuery.
   RUN GetLossRatio.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Period
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Period MAIN-FRAME
ON VALUE-CHANGED OF LL_Period IN FRAME MAIN-FRAME /* Compute Loss Ratio - */
DO:
   ASSIGN {&SELF-NAME}.
   IF LL_Period THEN DO:
      ASSIGN LD_FromDate:SENSITIVE = yes
             LD_ToDate:SENSITIVE = yes
             LL_Current = no
             LL_Current:SENSITIVE = no
             LL_Current:SCREEN-VALUE = "no".
   END.
   ELSE DO:
      ASSIGN LD_FromDate:SENSITIVE = no
             LD_ToDate:SENSITIVE = no
             LL_Current:SENSITIVE = yes
             LD_FromDate:SCREEN-VALUE = ""
             LD_ToDate:SCREEN-VALUE = ""
             LD_FromDate = ?
             LD_ToDate = ?.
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


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN LEAVE MAIN-BLOCK.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CURRENCY THEN LEAVE MAIN-BLOCK.
   ASSIGN LL_Period = no
          LD_FromDate = POLCOM.Inception
          LD_ToDate = MINIMUM(TODAY,POLCOM.Expiry)
          LL_Marine = no
          LL_OpenCover = no
          LL_SuspendPol = no
          LI_FromSeq = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) * 100
          LI_ToSeq   = LI_FromSeq + 99.

   FIND CODES WHERE CODES.Tbl_Name = "_NT-ENDORSEMENTS"
                AND CODES.Code     = "SUSPEND-POLICY" NO-LOCK NO-ERROR.
   IF AVAILABLE CODES AND
      LOOKUP(POLCOM.Product, CODES.Eng_Full) > 0 THEN
      LL_SuspendPol = yes.

   IF PRODUCT.Category = "M" THEN DO:
      ASSIGN LL_Marine = yes
             LL_OpenCover = PRODUCT.Open_Cover
             LL_Current = yes.
      IF LL_OpenCover THEN
         LL_Current:LABEL = (IF POLCOM.Policy_Seq = 0 
                                THEN "Whole Open Cover Policy"
                                ELSE "This Certificate Only").
   END.
   ELSE DO:
      IF PRODUCT.Group_Pol THEN DO:
         ASSIGN LL_Period:SENSITIVE = yes.
      END.
      IF POLCOM.Rec_Type = "2" THEN
         ASSIGN LL_Current:LABEL = "Current Policy Year Only".
   END.
   
   RUN OpenSubQuery.
   RUN OpenClaimQuery.
   RUN enable_UI.
   RUN GetSuspensionPeriod.
   APPLY "VALUE-CHANGED" TO LL_Current.
   RUN GetLossRatio.
   WAIT-FOR CHOOSE OF Btn_Close.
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
   ASSIGN LC_Program = GetProgram("insur\claims\Claims-D.w", GL_Develop)
          FRAME MAIN-FRAME:VISIBLE = no.
   RUN VALUE(LC_Program) ("View", CLAIMS.ClaimSerNo, OUTPUT LL_work).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO CLM-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LD_FromDate LD_ToDate LL_Period LL_Current LD_TotClaims LD_ClaimsPaid 
          LD_OSClaims LD_Premiums LD_LossRatio 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Desc 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Product POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.AB_Share 
          POLCOM.Pol_SerNo POLCOM.Src_of_Bus POLCOM.PolicyName POLCOM.Issued 
          POLCOM.Inception POLCOM.Expiry POLCOM.FirstInception POLCOM.Endors_No 
          POLCOM.EndInception POLCOM.Fac_Share 
      WITH FRAME MAIN-FRAME.
  ENABLE POLCOM.Src_of_Bus Bn_Compute Btn_Print Btn_Close SUB-BRW CLM-BRW 
         Bn_Subscriptio LL_Current RECT-2 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetLossRatio MAIN-FRAME 
PROCEDURE GetLossRatio :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Option   AS LOG  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LL_Option = (IF LL_OpenCover AND POLCOM.Policy_Seq = 0 THEN no ELSE LL_Current).
   RUN insur\claims\PolLossR.p (BUFFER POLCOM, LL_Option,
                                LD_FromDate, LD_ToDate, LI_SusPeriod,
                                OUTPUT LD_Premiums,
                                OUTPUT LD_ClaimsPaid,
                                OUTPUT LD_OSClaims,
                                OUTPUT LD_LossRatio).
   ASSIGN LD_TotClaims = LD_ClaimsPaid + LD_OSClaims.
   IF LD_LossRatio > 100 THEN
      ASSIGN LC_Warning           = "You're Loosing"
             LC_Warning:VISIBLE   = yes
             LD_LossRatio:BGCOLOR = 12.
   ELSE DO:
      IF LD_Premiums = 0 AND
         LD_TotClaims <> 0 THEN
         ASSIGN LC_Warning = "Very Strange!"
                LC_Warning:VISIBLE   = yes
                LD_LossRatio:BGCOLOR = 5.
      ELSE
         ASSIGN LC_Warning = ""
                LC_Warning:VISIBLE   = no
                LD_LossRatio:BGCOLOR = 9.
      LD_LossRatio = (IF LD_LossRatio < 0 THEN 0 ELSE LD_LossRatio).
   END.
   IF LD_TotClaims < 0 THEN
      LD_TotClaims:BGCOLOR = 9.
   ELSE
      LD_TotClaims:BGCOLOR = 12.
   IF LD_ClaimsPaid < 0 THEN
      LD_ClaimsPaid:BGCOLOR = 9.
   ELSE
      LD_ClaimsPaid:BGCOLOR = 12.
   DISPLAY CURRENCY.Cur_Desc
           LD_TotClaims LD_ClaimsPaid LD_LossRatio LD_OSClaims LD_Premiums
           LC_Warning WHEN (LC_Warning <> "")
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetSuspensionPeriod MAIN-FRAME 
PROCEDURE GetSuspensionPeriod :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_SusFrom    AS DATE   NO-UNDO.
DEF VAR LD_SusTo      AS DATE   NO-UNDO.

ASSIGN LI_SusPeriod = 0.
IF NOT LL_SuspendPol THEN RETURN "".
DO WITH FRAME MAIN-FRAME:
   FOR EACH POLEND WHERE POLEND.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLEND.Sub_SerNo > 0 
                     AND SUBSTR(POLEND.EndType,1,3) = "SUS" NO-LOCK:
       ASSIGN LD_SusFrom = DATE(ENTRY(2,POLEND.EndType))
              LD_SusTo   = DATE(ENTRY(3,POLEND.EndType)).
       IF LD_SusFrom >= TODAY THEN NEXT.
       ASSIGN LI_SusPeriod = LI_SusPeriod +
                             (IF LD_SusTo > TODAY
                                 THEN (TODAY    - LD_SusFrom)
                                 ELSE (LD_SusTo - LD_SusFrom)).
   END.
   IF LI_SusPeriod > 0 THEN DO:
      ASSIGN LC_SusPeriod = TRIM(STRING(LI_SusPeriod,">>>,>>9")) + " Days".
      DISPLAY LC_SusPeriod WITH FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenClaimQuery MAIN-FRAME 
PROCEDURE OpenClaimQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Option   AS LOG  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LL_Option = (IF LL_OpenCover AND POLCOM.Policy_Seq = 0 THEN no ELSE LL_Current).
   IF LL_Option THEN DO:
      IF LL_OpenCover THEN DO:
         OPEN QUERY CLM-BRW
              FOR EACH CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                                AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK,
                  EACH B-POLCOM OF CLAIMS NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY CLM-BRW
              FOR EACH CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                                AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK,
                  EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo
                                  AND B-POLCOM.Policy_Seq >= LI_FromSeq
                                  AND B-POLCOM.Policy_Seq <= LI_ToSeq NO-LOCK.
      END.
   END.
   ELSE DO:
      IF LL_Period THEN DO:
         OPEN QUERY CLM-BRW
              FOR EACH CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                                AND CLAIMS.Policy_No = POLCOM.Policy_No 
                                AND CLAIMS.DateOccured >= LD_FromDate
                                AND CLAIMS.DateOccured <= LD_ToDate NO-LOCK,
                  EACH B-POLCOM OF CLAIMS.
      END.
      ELSE DO:
         OPEN QUERY CLM-BRW
              FOR EACH CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                                AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK,
                  EACH B-POLCOM OF CLAIMS.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenSubQuery MAIN-FRAME 
PROCEDURE OpenSubQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Option   AS LOG  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_FromDate LD_ToDate
          LL_Option = (IF LL_OpenCover AND POLCOM.Policy_Seq = 0 THEN no ELSE LL_Current).
   IF LL_Option THEN DO:
      IF LL_OpenCover THEN DO:
         OPEN QUERY SUB-BRW 
              FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                                AND SUBFYL.Policy_No = POLCOM.Policy_No 
                                AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo
                                AND SUBFYL.FC_Net <> 0 NO-LOCK,
                  EACH B-POLCOM OF SUBFYL NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY SUB-BRW 
           FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                             AND SUBFYL.Policy_No = POLCOM.Policy_No 
                             AND SUBFYL.FC_Net <> 0 NO-LOCK,
               EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo
                               AND B-POLCOM.Policy_Seq >= LI_FromSeq
                               AND B-POLCOM.Policy_Seq <= LI_ToSeq NO-LOCK.
      END.
   END.
   ELSE DO:
      IF LL_Period THEN DO:
         OPEN QUERY SUB-BRW 
              FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                                AND SUBFYL.Policy_No = POLCOM.Policy_No
                                AND (SUBFYL.Inception >= LD_FromDate OR
                                     SUBFYL.Expiry > LD_FromDate OR
                                     SUBFYL.Expiry > LD_ToDate)
                                AND SUBFYL.Inception < LD_ToDate 
                                AND SUBFYL.FC_Net <> 0 NO-LOCK,
                  EACH B-POLCOM OF SUBFYL NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY SUB-BRW 
              FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                                AND SUBFYL.Policy_No = POLCOM.Policy_No
                                AND SUBFYL.FC_Net <> 0 NO-LOCK,
                  EACH B-POLCOM OF SUBFYL NO-LOCK.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintLossRatio MAIN-FRAME 
PROCEDURE PrintLossRatio :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + "PoLossR,prn") PAGED PAGE-SIZE 66.
DO WITH FRAME MAIN-FRAME:

END.
OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Subscriptions MAIN-FRAME 
PROCEDURE Subscriptions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Program = GetProgram("acc\SubFyl.w", GL_Develop)
          FRAME MAIN-FRAME:VISIBLE = no.
   RUN VALUE(LC_Program) (RECID(POLCOM), ?).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO SUB-BRW.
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
   ASSIGN LD_FromDate LD_ToDate.
   IF LL_Period THEN DO:
      IF LD_FromDate >= TODAY OR
         LD_FromDate < POLCOM.FirstInception THEN DO:
         MESSAGE "Invalid Period Starting Date!" SKIP(1)
                 "Valid Range:" STRING(POLCOM.FirstInception,"99/99/9999")
                 "-" STRING(TODAY,"99/99/9999") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LD_FromDate.
         RETURN "ERROR".
      END.
      IF LD_ToDate < LD_FromDate OR
         LD_ToDate > TODAY THEN DO:
         MESSAGE "Invalid Period Ending Date!" SKIP(1)
                 "Valid Range:" STRING(LD_FromDate,"99/99/9999")
                 "-" STRING(TODAY,"99/99/9999") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LD_ToDate.
         RETURN "ERROR".      
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


