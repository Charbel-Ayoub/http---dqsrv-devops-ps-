&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LI_SusPeriod   AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CLM-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CLAIMS POLCOM CURRENCY SUBFYL

/* Definitions for BROWSE CLM-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-CLM-BRW CLAIMS.DateOccured CLAIMS.Pol_SerNo ~
CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1] - CLAIMS.RecoveryAmt[1] ~
CLAIMS.ClaimEval[1] - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CLM-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CLM-BRW
&Scoped-define OPEN-QUERY-CLM-BRW OPEN QUERY CLM-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.Product = POLCOM.Product ~
 AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CLM-BRW CLAIMS
&Scoped-define FIRST-TABLE-IN-QUERY-CLM-BRW CLAIMS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
POLCOM.Product +  "/"  +  TRIM ( STRING (POLCOM.Policy_No,">>>>>>>>9")) ~
POLCOM.Policy_Seq POLCOM.Pol_SerNo POLCOM.PolicyName POLCOM.Inception ~
POLCOM.Expiry 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH POLCOM ~
      WHERE POLCOM.Rec_Type = "1" ~
 AND POLCOM.Product = LC_Product ~
 NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW POLCOM


/* Definitions for BROWSE SUB-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SUB-BRW SUBFYL.Inception SUBFYL.FC_Net 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUB-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-SUB-BRW
&Scoped-define OPEN-QUERY-SUB-BRW OPEN QUERY SUB-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No ~
 AND SUBFYL.FC_Net <> 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SUB-BRW SUBFYL
&Scoped-define FIRST-TABLE-IN-QUERY-SUB-BRW SUBFYL


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Cancel LC_Product LL_InForce MAIN-BRW ~
LL_Current SUB-BRW CLM-BRW 
&Scoped-Define DISPLAYED-FIELDS CURRENCY.Cur_Desc 
&Scoped-Define DISPLAYED-OBJECTS LC_Product LL_InForce LL_Current ~
LD_Premiums LD_ClaimsPaid LD_OSClaims LD_LossRatio LD_FromDate LD_ToDate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Close" 
     SIZE 12 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U INITIAL "MDI" 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 11.6 BY 1
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Warning AS CHARACTER FORMAT "X(256)":U INITIAL "WATCH-IT" 
     VIEW-AS FILL-IN 
     SIZE 17.8 BY 1.14
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_ClaimsPaid AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Paid Claims" 
     VIEW-AS FILL-IN 
     SIZE 24 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U INITIAL ? 
     LABEL "From" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_LossRatio AS DECIMAL FORMAT ">>>,>>9.99< %":U INITIAL 0 
     LABEL "Loss Ratio" 
     VIEW-AS FILL-IN 
     SIZE 24 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_OSClaims AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "O/S Claims" 
     VIEW-AS FILL-IN 
     SIZE 24 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_Premiums AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Premiums" 
     VIEW-AS FILL-IN 
     SIZE 24 BY 1
     BGCOLOR 15 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LL_Current AS LOGICAL INITIAL yes 
     LABEL "Current Year Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.6 BY .81
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_InForce AS LOGICAL INITIAL yes 
     LABEL "In Force Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.8 BY .81
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CLM-BRW FOR 
      CLAIMS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      POLCOM, 
      CURRENCY SCROLLING.

DEFINE QUERY SUB-BRW FOR 
      SUBFYL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CLM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CLM-BRW MAIN-FRAME _STRUCTURED
  QUERY CLM-BRW DISPLAY
      CLAIMS.DateOccured COLUMN-LABEL " Claim  Date"
      CLAIMS.Pol_SerNo
      CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1] - CLAIMS.RecoveryAmt[1] COLUMN-LABEL "Claim Paid" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15
      CLAIMS.ClaimEval[1] - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]) COLUMN-LABEL "O/S Claim Amount" FORMAT "->>>,>>>,>>>,>>9.99<"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 69 BY 7.62
         BGCOLOR 15 FGCOLOR 4 .

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      POLCOM.Product +  "/"  +  TRIM ( STRING (POLCOM.Policy_No,">>>>>>>>9")) COLUMN-LABEL "Policy No." FORMAT "X(16)"
            COLUMN-FONT 4
      POLCOM.Policy_Seq
      POLCOM.Pol_SerNo COLUMN-LABEL "Pol. Serial#"
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(75)"
      POLCOM.Inception COLUMN-LABEL "Inception date"
      POLCOM.Expiry COLUMN-LABEL "  Expiry   date"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 144 BY 9
         BGCOLOR 15 FGCOLOR 1 .

DEFINE BROWSE SUB-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUB-BRW MAIN-FRAME _STRUCTURED
  QUERY SUB-BRW DISPLAY
      SUBFYL.Inception COLUMN-LABEL "Inception date"
      SUBFYL.FC_Net
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 38.4 BY 7.62
         BGCOLOR 15 FGCOLOR 3 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Cancel AT ROW 1.19 COL 133.6
     LC_Product AT ROW 1.29 COL 8.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_InForce AT ROW 1.43 COL 24.6
     MAIN-BRW AT ROW 2.57 COL 1.8
     LL_Current AT ROW 11.67 COL 1.8
     CURRENCY.Cur_Desc AT ROW 11.91 COL 110.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 33.6 BY 1
          FGCOLOR 9 FONT 23
     LD_Premiums AT ROW 13.1 COL 120.4 COLON-ALIGNED
     SUB-BRW AT ROW 13.19 COL 1.8
     CLM-BRW AT ROW 13.19 COL 41
     LD_ClaimsPaid AT ROW 14.19 COL 120.4 COLON-ALIGNED
     LD_OSClaims AT ROW 15.38 COL 120.4 COLON-ALIGNED
     LD_LossRatio AT ROW 16.52 COL 120.4 COLON-ALIGNED
     LC_Warning AT ROW 17.62 COL 120.4 COLON-ALIGNED NO-LABEL
     LD_FromDate AT ROW 11.71 COL 45 COLON-ALIGNED
     LD_ToDate AT ROW 12.43 COL 45 COLON-ALIGNED
     SPACE(85.59) SKIP(7.75)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Loss Ratio by Policy"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_InForce MAIN-FRAME */
/* BROWSE-TAB SUB-BRW LD_Premiums MAIN-FRAME */
/* BROWSE-TAB CLM-BRW SUB-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Desc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CLM-BRW
/* Query rebuild information for BROWSE CLM-BRW
     _TblList          = "ims.CLAIMS"
     _Where[1]         = "CLAIMS.Product = POLCOM.Product
 AND CLAIMS.Policy_No = POLCOM.Policy_No"
     _FldNameList[1]   > ims.CLAIMS.DateOccured
"CLAIMS.DateOccured" " Claim  Date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[2]   = ims.CLAIMS.Pol_SerNo
     _FldNameList[3]   > "_<CALC>"
"CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1] - CLAIMS.RecoveryAmt[1]" "Claim Paid" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"CLAIMS.ClaimEval[1] - (CLAIMS.ClaimPaid[1] + CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1])" "O/S Claim Amount" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE CLM-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.POLCOM,ims.CURRENCY OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLCOM.Rec_Type = ""1""
 AND POLCOM.Product = LC_Product
"
     _FldNameList[1]   > "_<CALC>"
"POLCOM.Product +  ""/""  +  TRIM ( STRING (POLCOM.Policy_No,"">>>>>>>>9""))" "Policy No." "X(16)" ? ? ? 4 ? ? ? no ?
     _FldNameList[2]   = ims.POLCOM.Policy_Seq
     _FldNameList[3]   > ims.POLCOM.Pol_SerNo
"POLCOM.Pol_SerNo" "Pol. Serial#" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.POLCOM.PolicyName
"POLCOM.PolicyName" "Policy Holder" "X(75)" "character" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.POLCOM.Inception
"POLCOM.Inception" "Inception date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[6]   > ims.POLCOM.Expiry
"POLCOM.Expiry" "  Expiry   date" ? "date" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUB-BRW
/* Query rebuild information for BROWSE SUB-BRW
     _TblList          = "ims.SUBFYL"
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Loss Ratio by Policy */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-FRAME
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
   APPLY "VALUE-CHANGED" TO LL_Current.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Current
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Current MAIN-FRAME
ON VALUE-CHANGED OF LL_Current IN FRAME MAIN-FRAME /* Current Year Only */
DO:
   ASSIGN {&SELF-NAME}.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_InForce
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_InForce MAIN-FRAME
ON VALUE-CHANGED OF LL_InForce IN FRAME MAIN-FRAME /* In Force Only */
DO:
   ASSIGN LL_InForce.
   RUN OpenQuery.
   APPLY "VALUE-CHANGED" TO LL_Current.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLCOM THEN DO:
      IF LL_Current THEN
         ASSIGN LD_FromDate = POLCOM.Inception.
      ELSE
         ASSIGN LD_FromDate = DATE(1,1,1901).
      LD_ToDate = MINIMUM(TODAY, POLCOM.Expiry).
      DISPLAY LD_FromDate LD_ToDate WITH FRAME MAIN-FRAME.
      OPEN QUERY SUB-BRW 
             FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                               AND SUBFYL.Policy_No = POLCOM.Policy_No
                               AND SUBFYL.FC_Net <> 0 
                               AND SUBFYL.Inception >= LD_FromDate
                               AND SUBFYL.Expiry <= LD_ToDate NO-LOCK.
      OPEN QUERY CLM-BRW
             FOR EACH CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                               AND CLAIMS.Policy_No = POLCOM.Policy_No 
                               AND CLAIMS.DateOccured >= LD_FromDate
                               AND CLAIMS.DateOccured <= LD_ToDate NO-LOCK.
      RUN insur\claims\PolLossR.p (BUFFER POLCOM, LL_Current,
                                   LD_FromDate, LD_ToDate, 0,
                                   OUTPUT LD_Premiums,
                                   OUTPUT LD_ClaimsPaid,
                                   OUTPUT LD_OSClaims,
                                   OUTPUT LD_LossRatio).
      LC_Warning:VISIBLE = (LD_LossRatio > 100).
      DISPLAY CURRENCY.Cur_Desc
              LD_ClaimsPaid LD_LossRatio LD_OSClaims LD_Premiums
              LC_Warning WHEN (LD_LossRatio > 100)
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CLM-BRW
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
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_Product LL_InForce LL_Current LD_Premiums LD_ClaimsPaid LD_OSClaims 
          LD_LossRatio LD_FromDate LD_ToDate 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Desc 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Cancel LC_Product LL_InForce MAIN-BRW LL_Current SUB-BRW CLM-BRW 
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
   IF LL_InForce THEN DO:
      OPEN QUERY MAIN-BRW 
             FOR EACH POLCOM WHERE POLCOM.Product = LC_Product
                               AND POLCOM.Rec_Type = "1"
                               AND POLCOM.Status_Code = "I" 
                               AND POLCOM.Expiry > TODAY NO-LOCK,
                 EACH CURRENCY OF POLCOM NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW 
             FOR EACH POLCOM WHERE POLCOM.Product = LC_Product
                               AND POLCOM.Rec_Type = "1" NO-LOCK,
                 EACH CURRENCY OF POLCOM NO-LOCK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


