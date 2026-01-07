&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\FeeStruct.w
  Description: Fees Structure
    Structure: Code | FlatAmt | FlatPct | MinFees | MaxFees | Lim:Pct,Lim:Pct,...
               FA = Flat Amount
               FP = Flat Pct
               SP = Sliding Pct
               CP = Ceiling Based Pct
------------------------------------------------------------------------*/
{incl\sysvar.i}
/* Parameters Definitions --- */

DEF INPUT        PARAMETER  P_Action   AS CHAR NO-UNDO.
DEF INPUT        PARAMETER  P_CUR      AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER  PStructure AS CHAR NO-UNDO.

/* FOR TESTING ONLY 
DEF VAR  P_Action   AS CHAR INIT "EDIT" NO-UNDO.
def var  P_CUR      AS CHAR NO-UNDO.
DEF VAR  PStructure AS CHAR INIT "0%,1%|0,1" NO-UNDO.
 */
/* Local Variable Definitions --- */

DEF VAR LL_Work     AS LOG   NO-UNDO.
DEF VAR LL_Cancel   AS LOG   NO-UNDO.
DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR i    AS INT NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.
DEF VAR cStructure AS CHAR NO-UNDO.
DEF VAR cLstDesc   AS CHAR NO-UNDO.
DEF VAR cLstCode   AS CHAR NO-UNDO.

DEF TEMP-TABLE T-PCT NO-UNDO
    FIELD cOrder AS INT  FORMAT ">>9"
    FIELD cCode  AS CHAR FORMAT "x(10)"
    FIELD cDesc  AS CHAR FORMAT "x(40)"
    INDEX T-pct cOrder.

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
&Scoped-define INTERNAL-TABLES T-PCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-PCT.cOrder T-PCT.cCode T-PCT.cDesc   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-PCT.cOrder ~
T-PCT.cCode ~
T-PCT.cDesc   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-PCT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-PCT
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-PCT NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-PCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-PCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-PCT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Sort B_Del B_Test MAIN-BRW Btn_OK 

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
     LABEL "Next >>" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Del 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Sort 
     IMAGE-UP FILE "icons\sort_u":U
     IMAGE-DOWN FILE "icons\sort_d":U
     IMAGE-INSENSITIVE FILE "icons\sort_h":U
     LABEL "Sort":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Sort Limits"
     BGCOLOR 8 .

DEFINE BUTTON B_Test 
     LABEL "Test Structure..." 
     SIZE 20.6 BY 1.14
     FONT 4.

DEFINE VARIABLE LC_CUR AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN 
     SIZE 13.4 BY 1
     BGCOLOR 14 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.4 BY 1.71.

DEFINE RECTANGLE RECT-139
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.8 BY 1.71.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-PCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-PCT.cOrder COLUMN-LABEL "Order"       COLUMN-FONT 8
      T-PCT.cCode  COLUMN-LABEL "Code"        COLUMN-FONT 8
      T-PCT.cDesc  COLUMN-LABEL "Description" COLUMN-FONT 8
  ENABLE
      T-PCT.cOrder
      T-PCT.cCode
      T-PCT.cDesc
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 63 BY 10
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Add AT ROW 1.67 COL 3.6 HELP
          "New Limit"
     B_Sort AT ROW 1.67 COL 10 HELP
          "Sort Limits"
     B_Del AT ROW 1.67 COL 16 HELP
          "Delete Limit"
     LC_CUR AT ROW 1.71 COL 26 COLON-ALIGNED
     B_Test AT ROW 1.71 COL 44 HELP
          "Press here to test the Fees Structure you've Entered"
     MAIN-BRW AT ROW 3.38 COL 2 HELP
          "Brackets Upper Limits"
     Btn_Cancel AT ROW 13.57 COL 32 HELP
          "Cancel your Changes and Exit"
     Btn_OK AT ROW 13.57 COL 50.4 HELP
          "Save and Exit"
     RECT-139 AT ROW 1.43 COL 2.2
     RECT-138 AT ROW 1.43 COL 2.2
     SPACE(0.59) SKIP(11.71)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Combo Structure".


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
/* BROWSE-TAB MAIN-BRW B_Test MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_CUR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CUR:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-138 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-139 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-PCT NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Combo Structure */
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
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Next >> */
DO:
   IF P_Action <> "View" THEN DO:
      RUN SaveSchedule ("").
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   END.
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
   LR_RecID = RECID(T-PCT).
   OPEN QUERY MAIN-BRW FOR EACH T-PCT.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Test
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Test MAIN-FRAME
ON CHOOSE OF B_Test IN FRAME MAIN-FRAME /* Test Structure... */
DO:
   DEF VAR ll_cancel AS LOG NO-UNDO.
   DEF VAR cCode AS CHAR NO-UNDO.
   RUN SaveSchedule ("TEST").
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF cStructure = "" THEN do:
      MESSAGE "Empty List".
      RETURN NO-APPLY.
   END.
   RUN util\InpCombo.w ("Testing", 
                      "Testing Combo Structure...",
                      cStructure,
                      "Choose one ..." + (IF GL_Develop THEN (chr(10) + cStructure) ELSE ""),
                       INPUT-OUTPUT cCode, INPUT-OUTPUT LL_CANCEL).
   IF RETURN-VALUE <> "" OR LL_CANCEL THEN RETURN NO-APPLY.
   MESSAGE "You choose is:" cCode
                 VIEW-AS ALERT-BOX INFORMATION
     TITLE "Testing Combo Structure...".
   APPLY "ENTRY" TO SELF.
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
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-MAIN-BRW.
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
    RUN OVC-MAIN-BRW.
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, RETURN "ERROR".
   RUN enable_UI.
   IF P_Action = "View" THEN DO:
      DISABLE B_Sort B_Add B_Del 
              {&LIST-6}
         WITH FRAME MAIN-FRAME.
      ASSIGN T-PCT.cOrder:READ-ONLY IN BROWSE MAIN-BRW = YES
             T-PCT.cDesc:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-PCT.cCode:READ-ONLY IN BROWSE MAIN-BRW = yes.
   END.
   ELSE DO:
      DISPLAY Btn_Cancel WITH FRAME MAIN-FRAME.
      ENABLE Btn_Cancel WITH FRAME MAIN-FRAME.
      ASSIGN T-PCT.cOrder:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PCT.cDesc:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PCT.cCode:READ-ONLY IN BROWSE MAIN-BRW = no.
      IF P_CUR = "" THEN DO:
      END.
      ELSE DO:
         DISPLAY LC_CUR WITH FRAME MAIN-FRAME.
      END.
   END.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.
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
   FIND LAST T-PCT NO-LOCK NO-ERROR.
   LI_WORK = (IF AVAILABLE T-PCT THEN T-PCT.cOrder ELSE 0) + 1.
   CREATE T-PCT.
   ASSIGN T-PCT.cOrder = LI_WORK
          T-PCT.cCode  = ""
          T-PCT.cDesc  = "".
          LR_RecID = RECID(T-PCT).
   OPEN QUERY MAIN-BRW FOR EACH T-PCT.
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
   FIND CURRENT T-PCT EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-PCT THEN DO:
      DELETE T-PCT.
   END.
   OPEN QUERY MAIN-BRW FOR EACH T-PCT.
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
  ENABLE B_Add B_Sort B_Del B_Test MAIN-BRW Btn_OK 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-FRAME 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE T-PCT THEN DO:
       ENABLE B_Add  WHEN P_Action <> "View"
              B_Del  WHEN P_Action <> "View"
              B_Sort WHEN P_Action <> "View"
         WITH FRAME MAIN-FRAME.
    END.
    ELSE DO:
       DISABLE B_Del B_Sort WITH FRAME MAIN-FRAME.
       ENABLE B_Add WHEN P_Action <> "View"
         WITH FRAME MAIN-FRAME.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveSchedule MAIN-FRAME 
PROCEDURE SaveSchedule :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pTest AS CHAR NO-UNDO.

DEF VAR iPrv AS INT NO-UNDO.
DEF VAR dPrv AS DEC NO-UNDO.
DEF VAR cError AS CHAR NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
DEF VAR lNofees AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   assign cLstDesc = ""
          cLstCode = "".
   FOR EACH T-PCT:
       IF T-PCT.cCode = "" OR T-PCT.cDesc = "" THEN DO: 
          cError = cError + chr(10) +
                    "Order " + TRIM(STRING(T-PCT.cOrder)) + 
                    ": Empty Line".

          NEXT.
       END.
       IF INDEX(T-PCT.cCode,",") > 0 THEN DO:
           cError = cError + chr(10) +
                     "Order " + TRIM(STRING(T-PCT.cOrder)) + 
                     ": Delemiter ',' not Allowed".
       END.
       IF LOOKUP(T-PCT.cCode, cLstCode) > 0 THEN do:
           cError = cError + chr(10) +
                     "Order " + TRIM(STRING(T-PCT.cOrder)) + 
                     ": Duplicated Code".
          NEXT.
       END.
       ASSIGN cLstDesc = cLstDesc + "," + REPLACE(T-PCT.cDesc,","," ")
              cLstCode = cLstCode + "," + T-PCT.cCode.
   END.
   ASSIGN cLstDesc = substr(cLstDesc,2)
          cLstCode = substr(cLstCode,2).
   IF cError <> "" THEN DO:
      MESSAGE cError SKIP(1)
              "Please Correct Error(s) and Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   IF cLstDesc <> "" THEN
      cStructure = cLstDesc + "|" + cLstCode.
   ELSE cStructure = "".
   IF pTest = "" THEN
      pStructure = cStructure.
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
DEF VAR i AS INT NO-UNDO.
DEF VAR nLimits AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
  
   LL_Cancel = no.
   IF P_CUR <> "" THEN DO:
      RUN LIB\GETCYDES.P (P_CUR,NO, OUTPUT LC_CUR).
      IF RETURN-VALUE = "ERROR" THEN ASSIGN LC_CUR = P_CUR.
      ELSE ASSIGN LC_CUR = ENTRY(2,LC_CUR).
   END.
   IF PStructure <> "" THEN DO:
      IF NUM-ENTRIES(PStructure,"|") = 2 THEN DO:
         ASSIGN cLstDesc = ENTRY(1,PStructure,"|")
                cLstCode = ENTRY(2,PStructure,"|").
         DO i = 1 TO NUM-ENTRIES(cLstDesc):
            CREATE T-PCT.
            ASSIGN T-PCT.cOrder = i
                   T-PCT.cDesc  = ENTRY(i,cLstDesc)
                   T-PCT.cCode  = ENTRY(i,cLstCode).
         END.
      END.
   END.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

