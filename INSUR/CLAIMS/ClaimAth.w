&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CLAIMS FOR CLAIMS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
  File: insur\claim\ClaimAth.w
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}
{incl\VoidWin.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LL_CanDoIt          AS LOG    NO-UNDO.
DEF VAR LC_Program          AS CHAR   NO-UNDO.
DEF VAR LC_Work             AS CHAR   NO-UNDO.
DEF VAR LL_Work             AS LOG    NO-UNDO.
DEF VAR LD_OSAmount         AS DEC    NO-UNDO.
DEF VAR LC_MsgLog           AS CHAR   NO-UNDO.
DEF VAR LL_Edit             AS LOG    NO-UNDO.
DEF VAR LD_ClaimMaxSettle   AS DEC    NO-UNDO.
DEF VAR LD_USDRate          AS DEC    NO-UNDO.
DEF VAR LD_CYRate           AS DEC    NO-UNDO.
DEF VAR LL_CanSettleClaim   AS LOG    NO-UNDO.
DEF VAR LD_AuthCheck        AS DEC    NO-UNDO.
DEF VAR LL_ChkClmOS         AS LOG    NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CLAIMS POLCOM CURRENCY PRODUCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ENTRY (2,CLAIMS.AuthorityData) ~
IF ENTRY (1,CLAIMS.AuthorityData) = "Request" THEN "Pending" ELSE ENTRY (1,CLAIMS.AuthorityData) ~
CLAIMS.Sub_Journal +  "/"  +  STRING(CLAIMS.ClaimYear,"9999") + "/" + trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) ~
CLAIMS.Product +  "/" +  TRIM (String(CLAIMS.Policy_No,">>>>>>>>9")) ~
CURRENCY.Cur_Short CLAIMS.ClaimEval[1]    - CLAIMS.ClaimPaid[1] ~
ENTRY(3,CLAIMS.AuthorityData) ENTRY(4,CLAIMS.AuthorityData) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.WordIdx CONTAINS "AR#" ~
 AND (LL_CanDoIt OR ENTRY (2,CLAIMS.AuthorityData) = LC_User)  NO-LOCK, ~
      EACH POLCOM OF CLAIMS NO-LOCK, ~
      EACH CURRENCY OF CLAIMS NO-LOCK, ~
      EACH PRODUCT OF CLAIMS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.WordIdx CONTAINS "AR#" ~
 AND (LL_CanDoIt OR ENTRY (2,CLAIMS.AuthorityData) = LC_User)  NO-LOCK, ~
      EACH POLCOM OF CLAIMS NO-LOCK, ~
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
&Scoped-Define ENABLED-OBJECTS Btn_Close Bn_OpenPolicy Bn_Unpaid ~
Bn_PINUnpaid Bn_Accounts Bn_OpenClaim cJournal iClaimYear iClaimNo Bn_Find ~
MAIN-BRW Bn_Grant Bn_Reset Bn_Refuse 
&Scoped-Define DISPLAYED-FIELDS POLCOM.PolicyName 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_User cJournal iClaimYear iClaimNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Accounts 
     LABEL "Current Acc&ounts" 
     SIZE 22 BY 1.14 TOOLTIP "View Policy Holder Current Accounts"
     FONT 4.

DEFINE BUTTON Bn_Find 
     LABEL "Locate Claim" 
     SIZE 15 BY 1.05
     FONT 4.

DEFINE BUTTON Bn_Grant 
     LABEL "Grant Authority" 
     SIZE 19.8 BY 1.14 TOOLTIP "Grant Authority".

DEFINE BUTTON Bn_OpenClaim 
     LABEL "&View Claim" 
     SIZE 15 BY 1.14 TOOLTIP "Open Claim Record"
     FONT 4.

DEFINE BUTTON Bn_OpenPolicy 
     LABEL "View &Policy" 
     SIZE 15 BY 1.14 TOOLTIP "Open Policy Record"
     FONT 4.

DEFINE BUTTON Bn_PINUnpaid 
     LABEL "Policy &Holder Unpaid" 
     SIZE 23 BY 1.14 TOOLTIP "View All Policy Holder Unpaid Records"
     FONT 4.

DEFINE BUTTON Bn_Refuse 
     LABEL "Refuse Authority" 
     SIZE 23.2 BY 1.14 TOOLTIP "Refuse Authority".

DEFINE BUTTON Bn_Reset 
     LABEL "Reset as Pending" 
     SIZE 23.6 BY 1.14 TOOLTIP "Reset Request as Pending".

DEFINE BUTTON Bn_Unpaid 
     LABEL "Policy &Unpaid" 
     SIZE 15 BY 1.14 TOOLTIP "View Policy Unpaid Record"
     FONT 4.

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cJournal AS CHARACTER FORMAT "XX":U 
     LABEL "Claim no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iClaimNo AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iClaimYear AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Amount AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Authority Amount" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-137
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 129 BY 1.67.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 129 BY 1.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      CLAIMS, 
      POLCOM, 
      CURRENCY, 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ENTRY (2,CLAIMS.AuthorityData) COLUMN-LABEL "Requested by" FORMAT "X(15)":U
            COLUMN-FONT 4
      IF ENTRY (1,CLAIMS.AuthorityData) = "Request" THEN "Pending"
ELSE ENTRY (1,CLAIMS.AuthorityData) COLUMN-LABEL "S t a t u s" FORMAT "X(13)":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 4
      CLAIMS.Sub_Journal +  "/"  +  STRING(CLAIMS.ClaimYear,"9999") + "/" + trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) COLUMN-LABEL "Claim Official#" FORMAT "X(18)":U
            WIDTH 19
      CLAIMS.Product +  "/" +  TRIM (String(CLAIMS.Policy_No,">>>>>>>>9")) COLUMN-LABEL "Policy No" FORMAT "X(13)":U
      CURRENCY.Cur_Short COLUMN-LABEL " C / Y" FORMAT "X(4)":U
            COLUMN-FGCOLOR 12
      CLAIMS.ClaimEval[1]    - CLAIMS.ClaimPaid[1] COLUMN-LABEL "O/S Claim Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15
      ENTRY(3,CLAIMS.AuthorityData) COLUMN-LABEL "Granted by" FORMAT "X(13)":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 4
      ENTRY(4,CLAIMS.AuthorityData) COLUMN-LABEL "Authority Amount" FORMAT "X(20)":U
            WIDTH 20.6 COLUMN-FGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 129 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Close AT ROW 1.33 COL 125
     Bn_OpenPolicy AT ROW 1.38 COL 30.2
     Bn_Unpaid AT ROW 1.38 COL 46.2
     Bn_PINUnpaid AT ROW 1.38 COL 62.2
     Bn_Accounts AT ROW 1.38 COL 86
     Bn_OpenClaim AT ROW 1.38 COL 108.4
     LC_User AT ROW 1.43 COL 7.8 COLON-ALIGNED
     cJournal AT ROW 3.14 COL 13.6 COLON-ALIGNED AUTO-RETURN 
     iClaimYear AT ROW 3.14 COL 20.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     iClaimNo AT ROW 3.14 COL 28.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Bn_Find AT ROW 3.14 COL 46.2
     MAIN-BRW AT ROW 4.57 COL 2.2
     Bn_Grant AT ROW 17.91 COL 3.2
     Bn_Reset AT ROW 17.91 COL 81.6
     Bn_Refuse AT ROW 17.91 COL 106.8
     LD_Amount AT ROW 17.95 COL 44.4 COLON-ALIGNED
     CURRENCY.Cur_Short AT ROW 17.95 COL 65.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 11 BY 1.1
          FGCOLOR 1 FONT 23
     POLCOM.PolicyName AT ROW 16.91 COL 15.8 COLON-ALIGNED
          LABEL "Policy Holder" FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 113.4 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     RECT-137 AT ROW 1.14 COL 2.2
     RECT-138 AT ROW 17.67 COL 2.2
     SPACE(0.99) SKIP(0.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Granting Claim Settlement Authority".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CLAIMS B "?" ? ims CLAIMS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_Find MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CURRENCY.Cur_Short:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_User IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Amount IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Amount:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-137 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-138 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CLAIMS,ims.POLCOM OF ims.CLAIMS,ims.CURRENCY OF ims.CLAIMS,ims.PRODUCT OF ims.CLAIMS"
     _Options          = "NO-LOCK"
     _Where[1]         = "CLAIMS.WordIdx CONTAINS ""AR#""
 AND (LL_CanDoIt OR ENTRY (2,CLAIMS.AuthorityData) = LC_User) "
     _FldNameList[1]   > "_<CALC>"
"ENTRY (2,CLAIMS.AuthorityData)" "Requested by" "X(15)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF ENTRY (1,CLAIMS.AuthorityData) = ""Request"" THEN ""Pending""
ELSE ENTRY (1,CLAIMS.AuthorityData)" "S t a t u s" "X(13)" ? ? 9 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"CLAIMS.Sub_Journal +  ""/""  +  STRING(CLAIMS.ClaimYear,""9999"") + ""/"" + trim(String(CLAIMS.ClaimNo,"">>>>>>>>9""))" "Claim Official#" "X(18)" ? ? ? ? ? ? ? no ? no no "19" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"CLAIMS.Product +  ""/"" +  TRIM (String(CLAIMS.Policy_No,"">>>>>>>>9""))" "Policy No" "X(13)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / Y" ? "character" ? 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"CLAIMS.ClaimEval[1]    - CLAIMS.ClaimPaid[1]" "O/S Claim Amount" ">>>,>>>,>>>,>>9.99<" ? 15 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"ENTRY(3,CLAIMS.AuthorityData)" "Granted by" "X(13)" ? ? 9 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"ENTRY(4,CLAIMS.AuthorityData)" "Authority Amount" "X(20)" ? ? 9 ? ? ? ? no ? no no "20.6" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Granting Claim Settlement Authority */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Granting Claim Settlement Authority */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Accounts MAIN-FRAME
ON CHOOSE OF Bn_Accounts IN FRAME MAIN-FRAME /* Current Accounts */
DO:
   RUN PINAccounts.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Find MAIN-FRAME
ON CHOOSE OF Bn_Find IN FRAME MAIN-FRAME /* Locate Claim */
DO:
   RUN FindClaim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Grant
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Grant MAIN-FRAME
ON CHOOSE OF Bn_Grant IN FRAME MAIN-FRAME /* Grant Authority */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN EnableAmount.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_OpenClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_OpenClaim MAIN-FRAME
ON CHOOSE OF Bn_OpenClaim IN FRAME MAIN-FRAME /* View Claim */
DO:
  RUN ClaimRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_OpenPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_OpenPolicy MAIN-FRAME
ON CHOOSE OF Bn_OpenPolicy IN FRAME MAIN-FRAME /* View Policy */
DO:
   RUN OpenPolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PINUnpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PINUnpaid MAIN-FRAME
ON CHOOSE OF Bn_PINUnpaid IN FRAME MAIN-FRAME /* Policy Holder Unpaid */
DO:
   RUN PINUnpaid.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Refuse
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Refuse MAIN-FRAME
ON CHOOSE OF Bn_Refuse IN FRAME MAIN-FRAME /* Refuse Authority */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN RefuseAuthority.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reset MAIN-FRAME
ON CHOOSE OF Bn_Reset IN FRAME MAIN-FRAME /* Reset as Pending */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN ResetAsPending.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Unpaid MAIN-FRAME
ON CHOOSE OF Bn_Unpaid IN FRAME MAIN-FRAME /* Policy Unpaid */
DO:
   RUN PolicyUnpaid.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Close MAIN-FRAME
ON CHOOSE OF Btn_Close IN FRAME MAIN-FRAME /* Close */
DO:
   IF LL_Edit THEN DO:
      APPLY "ENTRY" TO MAIN-BRW.
      RETURN NO-APPLY.
   END.
   APPLY "GO" TO FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cJournal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cJournal MAIN-FRAME
ON LEAVE OF cJournal IN FRAME MAIN-FRAME /* Claim no */
DO:
   ASSIGN cJournal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iClaimNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iClaimNo MAIN-FRAME
ON LEAVE OF iClaimNo IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iClaimYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iClaimYear MAIN-FRAME
ON LEAVE OF iClaimYear IN FRAME MAIN-FRAME
DO:
   ASSIGN iClaimYear.
   IF iClaimYear > 0 AND iClaimYear < 100 THEN 
      ASSIGN iClaimYear = iClaimYear + 1900
             iClaimYear:SCREEN-VALUE = STRING(iClaimYear,"9999").  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Amount MAIN-FRAME
ON END-ERROR OF LD_Amount IN FRAME MAIN-FRAME /* Authority Amount */
DO:
   ENABLE MAIN-BRW
     WITH FRAME MAIN-FRAME.
   HIDE LD_Amount CURRENCY.Cur_Short
     IN FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Amount MAIN-FRAME
ON LEAVE OF LD_Amount IN FRAME MAIN-FRAME /* Authority Amount */
DO:
   ASSIGN LD_Amount.
   IF LD_Amount <= 0 OR
      LD_Amount > LD_ClaimMaxSettle OR
      LD_Amount > LD_OSAmount THEN DO:
      MESSAGE "Invalid Authority Amount!" SKIP(1)
              "Claim Evaluation:" CURRENCY.Cur_Short STRING(CLAIMS.ClaimEval[1],">>>,>>>,>>>,>>9.99<") SKIP
              "O/S Claim Amount:" CURRENCY.Cur_Short STRING(LD_OSAmount,">>>,>>>,>>>,>>9.99<") SKIP(1)
              "Y o u r Limit is:" CURRENCY.Cur_Short STRING(LD_ClaimMaxSettle,">>>,>>>,>>>,>>9.99<") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      ENABLE MAIN-BRW
        WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO MAIN-BRW.
      LL_Edit = yes.
   END.
   ELSE DO:
      ASSIGN LL_Work = no.
      MESSAGE "Sure you want to Grant Authorithy to:" ENTRY(2,CLAIMS.AuthorityData) SKIP(1)
              "for Claim Settlement of:" CURRENCY.Cur_Short + TRIM(STRING(LD_Amount,">>>,>>>,>>>,>>9.99<")) "?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF LL_Work THEN DO:
          FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE CLAIMS THEN DO:
             MESSAGE "Someone else is Locking this Record" SKIP(1)
                     "Please try sometimes later!" SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
          END.
          ELSE DO:
             ASSIGN ENTRY(1,CLAIMS.AuthorityData) = "GRANTED"
                    ENTRY(3,CLAIMS.AuthorityData) = GC_UserID
                    ENTRY(4,CLAIMS.AuthorityData) = TRIM(STRING(LD_Amount,">>>>>>>>>>>9.99<"))
                    LC_MsgLog = "AUTHORITY GRANTED TO: " + ENTRY(2,CLAIMS.AuthorityData) + 
                                " FOR SETTLEMENT OF CLAIM# " + STRING(CLAIMS.Sub_Journal,"99/") +
                                STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                                TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) +
                                " - Policy: " + CLAIMS.Product + "/" +
                                TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) + 
                                " For: " + CURRENCY.Cur_Short + " " + TRIM(STRING(LD_Amount,">>>>>>>>>>>9.99<")).
             RUN DBSysLog IN DQ-LIB1 ("CLM","AuthorityGranted",21,LC_MsgLog).
             ENABLE MAIN-BRW
               WITH FRAME MAIN-FRAME.
             MESSAGE "Authority to Settle Claim was Granted." SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
          END.
          FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
      END.
      ENABLE MAIN-BRW WITH FRAME MAIN-FRAME.
      MAIN-BRW:REFRESH().
      LL_Edit = no.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Amount MAIN-FRAME
ON RETURN OF LD_Amount IN FRAME MAIN-FRAME /* Authority Amount */
DO:
   APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   HIDE LD_Amount CURRENCY.Cur_Short
     IN FRAME MAIN-FRAME.
   LL_Edit = no.
  /* APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLAIMS THEN DO:
      ASSIGN Bn_Accounts:SENSITIVE = CAN-FIND(FIRST ACCOUNTS WHERE ACCOUNTS.PIN = POLCOM.PIN NO-LOCK)
             Bn_PINUnpaid:SENSITIVE = CAN-FIND (FIRST UNPAID WHERE UNPAID.PIN = PERSONS.PIN NO-LOCK)
             Bn_Grant:SENSITIVE  = LL_CanDoIt AND (ENTRY(1,CLAIMS.AuthorityData) = "REQUEST")
             Bn_Refuse:SENSITIVE = LL_CanDoIt AND (ENTRY(1,CLAIMS.AuthorityData) = "REQUEST")
             Bn_Reset:SENSITIVE  = LL_CanDoIt AND (ENTRY(1,CLAIMS.AuthorityData) <> "REQUEST")
             LL_Edit = no.
      DISPLAY POLCOM.PolicyName
        WITH FRAME MAIN-FRAME.
      ENABLE Bn_OpenClaim Bn_OpenPolicy Bn_Unpaid
        WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE CURRENCY.Cur_Short POLCOM.PolicyName LD_Amount
        IN FRAME MAIN-FRAME.
      DISABLE Bn_Grant Bn_OpenClaim Bn_OpenPolicy Bn_Refuse Bn_Reset
              Bn_Accounts Bn_PINUnpaid Bn_Unpaid
        WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
LL_ChkClmOS = yes. /* Default = Check w/ O/S */
IF CAN-FIND(CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI" 
                    AND CODES.Code     = "_CLMAUTH-W/OS" NO-LOCK) THEN DO:
   RUN lib\GetParam.p ("_SYSTEM.INI", "_CLMAUTH-W/OS",   OUTPUT LC_Work).
   IF RETURN-VALUE = "" THEN LL_ChkClmOS = (LC_Work = "yes").
END.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN LEAVE MAIN-BLOCK.
   LC_User = GC_UserID.
   
   RUN lib\CanDoIt.p  ("Claims", "Authority",  OUTPUT LL_CanDoIt).
   /* IF NOT LL_CanDoIt THEN DO:
      MESSAGE "Sorry, you're not Allowed to Run this Process!"
         VIEW-AS ALERT-BOX INFORMATION.
      LEAVE MAIN-BLOCK.
   END. */
   RUN lib\CanDoIt.p ("CLAIMS", "SETTLE-CLAIM", OUTPUT LL_CanSettleClaim).
   IF NOT LL_CanSettleClaim THEN DO:
      IF LL_CanDoIt THEN
         MESSAGE "Although you're Allowed to Grant Authority" SKIP
                 "for Claim Settlements, Somehow, you're not" SKIP
                 "Allowed to Settle a Claim!  - Please Check" SKIP
                 "        with System Administrator" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      ELSE
         MESSAGE "Sorry, you're not Allowed to Run this Process!"
            VIEW-AS ALERT-BOX INFORMATION.
      LEAVE MAIN-BLOCK.
   END.
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR GO OF FRAME MAIN-FRAME.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableAmount MAIN-FRAME 
PROCEDURE EnableAmount :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetLimit.
   ASSIGN LD_OSAmount  = CLAIMS.ClaimEval[1]    - CLAIMS.ClaimPaid[1]
          LD_AuthCheck = (IF LL_ChkClmOS THEN LD_OSAmount ELSE CLAIMS.ClaimEval[1])
          LD_Amount    = 0
          LL_Edit      = yes.
   DISPLAY LD_Amount
           CURRENCY.Cur_Short
      WITH FRAME MAIN-FRAME.
   ENABLE LD_Amount
     WITH FRAME MAIN-FRAME.
   DISABLE Bn_Accounts Bn_Grant Bn_OpenClaim Bn_OpenPolicy Bn_PINUnpaid 
           Bn_Refuse Bn_Reset Bn_Unpaid MAIN-BRW
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LD_Amount.
END.
RETURN "".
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
  DISPLAY LC_User cJournal iClaimYear iClaimNo 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.PolicyName 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Close Bn_OpenPolicy Bn_Unpaid Bn_PINUnpaid Bn_Accounts 
         Bn_OpenClaim cJournal iClaimYear iClaimNo Bn_Find MAIN-BRW Bn_Grant 
         Bn_Reset Bn_Refuse 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindClaim MAIN-FRAME 
PROCEDURE FindClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cJournal = "" OR
      iClaimYear = 0 OR
      iClaimNo = 0 THEN RETURN "".
   FIND B-CLAIMS WHERE B-CLAIMS.Sub_Journal = cJournal
                   AND B-CLAIMS.ClaimYear = iClaimYear
                   AND B-CLAIMS.ClaimNo = iClaimNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-CLAIMS THEN DO:
      MESSAGE "Clain no:" cJournal + "/" + STRING(iClaimYear) + "/" + TRIM(STRING(iClaimNo)) "was Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF INDEX(B-CLAIMS.WordIdx, "AR#") = 0 THEN DO:
      MESSAGE "Clain no:" cJournal + "/" + STRING(iClaimYear) + "/" + TRIM(STRING(iClaimNo)) "does not Show in Authority List!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   REPOSITION MAIN-BRW TO RECID RECID(B-CLAIMS) NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Could not Locate Clain no:" cJournal + "/" + STRING(iClaimYear) + "/" + TRIM(STRING(iClaimNo)) "in Authority List!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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
   IF NOT PRODUCT.Group_Pol THEN DO:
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PINAccounts MAIN-FRAME 
PROCEDURE PINAccounts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Could not find Person's Record!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN acc\gl\accounts.w (RECID(PERSONS), ?).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PINUnpaid MAIN-FRAME 
PROCEDURE PINUnpaid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN insur\UnpPIN.w (POLCOM.PIN, ?).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RefuseAuthority MAIN-FRAME 
PROCEDURE RefuseAuthority :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CLAIMS THEN DO:
      MESSAGE "Someone else is Locking this Record" SKIP(1)
              "Please try sometimes later!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      ASSIGN ENTRY(1,CLAIMS.AuthorityData) = "REFUSED"
             ENTRY(3,CLAIMS.AuthorityData) = GC_UserID
             ENTRY(4,CLAIMS.AuthorityData) = "0"
             LC_MsgLog = "AUTHORITY REQUESTED BY: " + ENTRY(2,CLAIMS.AuthorityData) + 
                         " FOR SETTLEMENT OF CLAIM# " + STRING(CLAIMS.Sub_Journal,"99/") +
                         STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                         TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) +
                         " - Policy: " + CLAIMS.Product + "/" +
                         TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) + 
                         " was REFUSED.".
      RUN DBSysLog IN DQ-LIB1 ("CLM","AuthorityRefused",21,LC_MsgLog).
   END.
   FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetAsPending MAIN-FRAME 
PROCEDURE ResetAsPending :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CLAIMS THEN DO:
      MESSAGE "Someone else is Locking this Record" SKIP(1)
              "Please try sometimes later!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      ASSIGN ENTRY(1,CLAIMS.AuthorityData) = "REQUEST"
             ENTRY(3,CLAIMS.AuthorityData) = ""
             ENTRY(4,CLAIMS.AuthorityData) = "0"
             LC_MsgLog = "AUTHORITY REQUESTED BY: " + ENTRY(2,CLAIMS.AuthorityData) + " FOR SETTLEMENT OF CLAIM# " + STRING(CLAIMS.Sub_Journal,"99/") +
                         STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                         TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) +
                         " - Policy: " + CLAIMS.Product + "/" +
                         TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) + 
                         " was RESET to PENDING.".
      RUN DBSysLog IN DQ-LIB1 ("CLM","AuthorityReset",21,LC_MsgLog).
   END.
   FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLimit MAIN-FRAME 
PROCEDURE SetLimit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN insur\claims\ClaimLim.p (GC_UserID, CLAIMS.Product, OUTPUT LD_ClaimMaxSettle).
   IF CLAIMS.Cur_Code <> SYSENV.USD_Cur THEN DO:
      RUN lib\GetCYRat.p (TODAY, SYSENV.USD_Cur,  OUTPUT LD_USDRate).
      RUN lib\GetCYRat.p (TODAY, CLAIMS.Cur_Code, OUTPUT LD_CYRate).
      ASSIGN LD_ClaimMaxSettle = ROUND(LD_ClaimMaxSettle * LD_USDRate / LD_CYRate, 0).
   END.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   IF GL_Develop THEN 
      ASSIGN LD_ClaimMaxSettle = 999999999999.
  &ENDIF
   
      
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

