&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\ProdPSchd.w
  Description: Product Default Payment Schedule
------------------------------------------------------------------------*/
/* Parameters Definitions --- */

DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.

DEF VAR  P_Action  AS CHAR INIT "EDIT" NO-UNDO.
DEF VAR  PSchedule AS CHAR INIT "" NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LL_Work     AS LOG   NO-UNDO.

DEF VAR LL_Add      AS LOG   NO-UNDO.
DEF VAR LL_3UWMember AS LOG   NO-UNDO.
DEF VAR LL_Cancel   AS LOG   NO-UNDO.
DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR nNbr AS INT NO-UNDO.
DEF VAR i    AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.

DEF TEMP-TABLE T-PAYMENT NO-UNDO
    FIELD Pct AS INT FORMAT ">9"
    FIELD NbrMonths AS INT FORMAT ">9"
    FIELD Descr AS CHAR FORMAT "X(40)"
    INDEX T-PAYMENT NbrMonths.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PAYMENT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-PAYMENT.Pct T-PAYMENT.NbrMonths T-PAYMENT.Descr   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-PAYMENT.Pct ~
T-PAYMENT.NbrMonths   
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}Pct ~{&FP2}Pct ~{&FP3}~
 ~{&FP1}NbrMonths ~{&FP2}NbrMonths ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-PAYMENT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-PAYMENT
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-PAYMENT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-PAYMENT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-PAYMENT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RB_Option B_Sort B_Add B_Del MAIN-BRW Btn_OK 
&Scoped-Define DISPLAYED-OBJECTS cProduct RB_Option 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "Save" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Payment"
     BGCOLOR 8 .

DEFINE BUTTON B_Del 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Payment"
     BGCOLOR 8 .

DEFINE BUTTON B_Sort 
     IMAGE-UP FILE "icons\sort_u":U
     IMAGE-DOWN FILE "icons\sort_d":U
     IMAGE-INSENSITIVE FILE "icons\sort_h":U
     LABEL "Sort":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Sort Payments"
     BGCOLOR 8 .

DEFINE VARIABLE cProduct AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 61.2 BY 2.05 NO-BOX 
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE RB_Option AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "None - Payment on Issuing", "1",
"Default Payments Schedule", "2"
     SIZE 40.2 BY 2.48
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.4 BY 5.43.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-PAYMENT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-PAYMENT.Pct COLUMN-LABEL " %Premium" FORMAT ">9 %" COLUMN-FONT 8
      T-PAYMENT.NbrMonths COLUMN-LABEL "Months" FORMAT ">9" COLUMN-FONT 8
      T-PAYMENT.Descr COLUMN-LABEL " Description" FORMAT "X(40)"
  ENABLE
      T-PAYMENT.Pct
      T-PAYMENT.NbrMonths
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 63.2 BY 10.71
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cProduct AT ROW 1.95 COL 3.2 NO-LABEL
     RB_Option AT ROW 4.14 COL 3.4 NO-LABEL
     B_Sort AT ROW 5.43 COL 47.2 HELP
          "New Payment"
     B_Add AT ROW 5.43 COL 53.2 HELP
          "New Payment"
     B_Del AT ROW 5.43 COL 59 HELP
          "New Payment"
     MAIN-BRW AT ROW 7.05 COL 2.2
     Btn_Cancel AT ROW 17.95 COL 34.4
     Btn_OK AT ROW 17.95 COL 50
     " Default Payment Schedule for:" VIEW-AS TEXT
          SIZE 30.2 BY .67 AT ROW 1.1 COL 4
          FONT 4
     RECT-138 AT ROW 1.43 COL 2.2
     SPACE(0.99) SKIP(12.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Product Default Payment Schedule".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Del MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cProduct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cProduct:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-138 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-PAYMENT NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Product Default Payment Schedule */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   ASSIGN LL_Cancel = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveSchedule.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   RUN AddPayment.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Del MAIN-FRAME
ON CHOOSE OF B_Del IN FRAME MAIN-FRAME /* Delete */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   RUN DelPayment.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Sort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Sort MAIN-FRAME
ON CHOOSE OF B_Sort IN FRAME MAIN-FRAME /* Sort */
DO:
   LR_RecID = RECID(T-PAYMENT).
   OPEN QUERY MAIN-BRW FOR EACH T-PAYMENT.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Del:SENSITIVE THEN APPLY "CHOOSE" TO B_Del.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-PAYMENT THEN DO:
      ENABLE B_Del  WHEN P_Action <> "View"
             B_Sort WHEN P_Action <> "View"
        WITH FRAME MAIN-FRAME.
   END.    ELSE DO:
      DISABLE B_Del B_Sort WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Option MAIN-FRAME
ON VALUE-CHANGED OF RB_Option IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Option.
   IF RB_Option = "1" THEN DO:
      IF CAN-FIND (FIRST T-PAYMENT NO-LOCK) THEN DO:
         LL_Work = no.
         MESSAGE "ATTENTION!" SKIP(1)
                 "This will DELETE the Current Payment Schedule!" SKIP(1)
                 "Would you like to Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Deleting Payment Schedule..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN DO:
            RB_Option = "2".
            DISPLAY RB_Option WITH FRAME MAIN-FRAME.
            RETURN NO-APPLY.
         END.          CLOSE QUERY MAIN-BRW.
      END.
   END.
   ELSE DO:
      IF NOT CAN-FIND (FIRST T-PAYMENT NO-LOCK) THEN DO:
         RUN AddPayment.
      END.
      OPEN QUERY MAIN-BRW FOR EACH T-PAYMENT.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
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
   RUN SetFrame.
   RUN enable_UI.
   IF P_Action = "View" THEN DO:
      DISABLE B_Sort B_Add B_Del RB_Option WITH FRAME MAIN-FRAME.
      ASSIGN T-PAYMENT.Pct:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-PAYMENT.NbrMonths:READ-ONLY IN BROWSE MAIN-BRW = yes.
   END.
   ELSE DO:
      DISPLAY Btn_Cancel WITH FRAME MAIN-FRAME.
      ENABLE Btn_Cancel B_Sort B_Add RB_Option WITH FRAME MAIN-FRAME.
      ASSIGN T-PAYMENT.Pct:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PAYMENT.NbrMonths:READ-ONLY IN BROWSE MAIN-BRW = no.
   END.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.
/* MESSAGE "Cancelled?" LL_Cancel SKIP(1)
        "Schedule:" PSchedule. */
IF LL_Cancel THEN RETURN "ERROR".
RETURN "".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddPayment MAIN-FRAME 
PROCEDURE AddPayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND LAST T-PAYMENT NO-LOCK NO-ERROR.
   LI_Work = (IF NOT AVAILABLE T-PAYMENT THEN 0 ELSE (T-PAYMENT.NbrMonths + 1)).
   CREATE T-PAYMENT.
   ASSIGN T-PAYMENT.Pct = 0
          T-PAYMENT.NbrMonths = LI_Work
          T-PAYMENT.Descr = (IF T-PAYMENT.NbrMonths = 0
                                THEN "On Issue Date"
                                ELSE (TRIM(STRING(T-PAYMENT.NbrMonths)) +
                                      " Month(s) after Issue Date"))
          LR_RecID = RECID(T-PAYMENT).
   OPEN QUERY MAIN-BRW FOR EACH T-PAYMENT.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelPayment MAIN-FRAME 
PROCEDURE DelPayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT T-PAYMENT EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-PAYMENT THEN DO:
      DELETE T-PAYMENT.
   END.
   OPEN QUERY MAIN-BRW FOR EACH T-PAYMENT.
   APPLY "ENTRY" TO MAIN-BRW.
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
  DISPLAY cProduct RB_Option 
      WITH FRAME MAIN-FRAME.
  ENABLE RB_Option B_Sort B_Add B_Del MAIN-BRW Btn_OK 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveSchedule MAIN-FRAME 
PROCEDURE SaveSchedule :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iPrv AS INT NO-UNDO.
DEF VAR iTot AS INT NO-UNDO.
DEF VAR cError AS CHAR NO-UNDO.
DEF VAR cResult AS CHAR NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF RB_Option = "1" THEN DO:
      PSchedule = "".
      RETURN "".
   END.
   ASSIGN iPrv = -1  
          iNbr = 0
          iTot = 0
          cResult = "".
   FOR EACH T-PAYMENT:
       iNbr = iNbr + 1.
       IF iPrv = T-PAYMENT.NbrMonths THEN DO:
          cError = cError + chr(10) +
                   "Month " + TRIM(STRING(T-PAYMENT.NbrMonths)) + 
                   " in Payment# " + TRIM(STRING(iNbr)) + " IS DUPLICATE!".
       END.
       IF T-PAYMENT.Pct = 0 THEN DO:
          cError = cError + chr(10) +
                   "Zero Payment% in Payment# " + TRIM(STRING(iNbr)) + " IS INVALID!".
       END.
       ASSIGN iPrv = T-PAYMENT.NbrMonths
              iTot = iTot + T-PAYMENT.Pct
              cResult = cResult + "," +
                        TRIM(STRING(T-PAYMENT.Pct)) + ":" +
                        TRIM(STRING(T-PAYMENT.NbrMonths)).
   END.
   IF cResult = "" THEN DO:
      MESSAGE "No Payment was Found!" SKIP(1)
              "Please Add Payments or Select the None Option if Not Applicable." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF iTot <> 100 THEN DO:
      cError = "Total Percentages MUST BE 100%" + cError.
   END.
   IF cError <> "" THEN DO:
      MESSAGE cError SKIP(1)
              "Please Correct Error(s) and Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF iNbr = 1 THEN DO:
      MESSAGE "Only ONE Payment of 100% was Found!" SKIP(1)
              "If this is what you Really Want, then" SKIP
              "Why don't you Select the None Option?" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   PSchedule = SUBSTR(cResult,2).
   FIND FIRST T-PAYMENT NO-LOCK NO-ERROR.
   IF T-PAYMENT.NbrMonths > 0 THEN DO:
      MESSAGE "WARNING" SKIP(1)
              "NO PAYMENT IS SCHEDULED ON POLICY ISSUING!" SKIP(1)
              "              This is Just a Warning" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF LL_Add THEN DO:
      CREATE CODES.
      ASSIGN CODES.Tbl_Name = "_PROD-DEF-PSCHD"
             CODES.Code     = PRODUCT.Product
             CODES.Eng_Full = PSchedule.
   END.
   ELSE DO:

      FIND CODES WHERE CODES.Tbl_Name = "_PROD-DEF-PSCHD"
                   AND CODES.Code     = PRODUCT.Product EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         ASSIGN CODES.Eng_Full = PSchedule.
         FIND CODES WHERE CODES.Tbl_Name = "_PROD-DEF-PSCHD"
                      AND CODES.Code     = PRODUCT.Product NO-LOCK NO-ERROR.
      END.
   END.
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
   RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", PRODUCT.Product, OUTPUT LL_3UWMember).
   ASSIGN P_Action = (IF LL_3UWMember THEN "Edit" ELSE "View")
          LL_Cancel = no
          cProduct = PRODUCT.Prod_Desc.
   FIND CODES WHERE CODES.Tbl_Name = "_PROD-DEF-PSCHD"
                AND CODES.Code     = PRODUCT.Product NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      ASSIGN LL_Add = no
             PSchedule = CODES.Eng_Full.
   END.
   ELSE DO:
      ASSIGN LL_Add = LL_3UWMember
             PSchedule = "".
   END.
   IF PSchedule = "" THEN DO:
      RB_Option = "1".
   END.
   ELSE DO:
      ASSIGN RB_Option = "2"
             nNbr = NUM-ENTRIES(PSchedule).
      DO i = 1 TO nNbr:
         CREATE T-PAYMENT.
         ASSIGN cEntry = ENTRY(i, pSchedule)
                T-PAYMENT.Pct       = INTEGER(ENTRY(1,cEntry, ":"))
                T-PAYMENT.NbrMonths = INTEGER(ENTRY(2,cEntry, ":"))
                T-PAYMENT.Descr = (IF T-PAYMENT.NbrMonths = 0
                                      THEN "On Issue Date"
                                      ELSE (TRIM(STRING(T-PAYMENT.NbrMonths)) +
                                            " Month(s) after Issue Date")).
      END.
      OPEN QUERY MAIN-BRW FOR EACH T-PAYMENT.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


