&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\AcqStruct.w
  Description: Fees Structure
    Structure: Lim:RemPct:MaxPct:OnPrm,...,...
------------------------------------------------------------------------*/
{incl\sysvar.i}
/* Parameters Definitions --- */

DEF INPUT        PARAMETER  P_Action   AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER  PStructure AS CHAR NO-UNDO.

/* FOR TESTING ONLY 
DEF VAR  P_Action   AS CHAR INIT "EDIT" NO-UNDO.
DEF VAR  PStructure AS CHAR INIT "1:10.00:10.00:Y,2:5.00:5.00:Y,3:5.00:5.00:Y,999:0.00:0.00:y|" NO-UNDO.
*/
/* Local Variable Definitions --- */

DEF VAR LL_Work     AS LOG   NO-UNDO.
DEF VAR LL_Cancel   AS LOG   NO-UNDO.
DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR nNbr AS INT NO-UNDO.
DEF VAR i    AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.
DEF VAR cLimits  AS CHAR NO-UNDO.
DEF VAR cStructure AS CHAR NO-UNDO.

DEF VAR dAmount  AS DEC  NO-UNDO.
DEF VAR dFeesAmt AS DEC  NO-UNDO.

DEF TEMP-TABLE T-PCT NO-UNDO
    FIELD Limit AS INT FORMAT ">>9"
    FIELD RemPct   AS DEC FORMAT ">>9.99 %"
    FIELD MaxPct   AS DEC FORMAT ">>9.99 %"
    FIELD OnPrm    AS log 
    INDEX T-PAYMENT Limit.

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
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-PCT.Limit T-PCT.RemPct T-PCT.MaxPct T-PCT.onPrm   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-PCT.Limit ~
T-PCT.RemPct ~
T-PCT.MaxPct ~
T-PCT.onPrm   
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
&Scoped-Define ENABLED-OBJECTS B_Add B_Sort B_Del MAIN-BRW Btn_OK 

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

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.8 BY 3.19.

DEFINE RECTANGLE RECT-139
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.6 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-PCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-PCT.Limit COLUMN-LABEL " Upper Year" FORMAT ">>9" COLUMN-FONT 8
      T-PCT.RemPct   COLUMN-LABEL "(Term - Age) %" FORMAT ">9.99 %" COLUMN-FONT 8 
      T-PCT.MaxPct   COLUMN-LABEL "Maximum %" FORMAT ">>9.99 %" COLUMN-FONT 8 
      T-PCT.onPrm    COLUMN-LABEL "Appl. On Prm" FORMAT "yes/no" COLUMN-FONT 8 
      
  ENABLE
      T-PCT.Limit HELP "Enter Upper year"
      T-PCT.RemPct
      T-PCT.MaxPct
      T-PCT.onPrm
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 56.4 BY 8.33
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Test AT ROW 1.38 COL 38 HELP
          "Press here to test the Fees Structure you've Entered"
     B_Add AT ROW 2.91 COL 38.6 HELP
          "New Limit"
     B_Sort AT ROW 2.91 COL 46 HELP
          "Sort Limits"
     B_Del AT ROW 2.91 COL 53.2 HELP
          "Delete Limit"
     MAIN-BRW AT ROW 4.57 COL 2.8 HELP
          "Brackets Upper Limits"
     Btn_Cancel AT ROW 13.05 COL 25.4 HELP
          "Cancel your Changes and Exit"
     Btn_OK AT ROW 13.05 COL 44 HELP
          "Save and Exit"
     RECT-139 AT ROW 2.71 COL 38
     RECT-138 AT ROW 1.14 COL 2.8
     SPACE(1.19) SKIP(10.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Acquisition Application Structure".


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
/* BROWSE-TAB MAIN-BRW B_Del MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Test IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Test:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Acquisition Application Structure */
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
  /*
   RUN SaveSchedule ("TEST").
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN util\InpDec.w ("Amount", 
                      "Testing Fees Structure...",
                      "->>>,>>>,>>9.99",
                      "Enter the Amount for which you want to Compute the Fees, "
                         + "based on the Structure you've Entered." 
                         + (IF GL_Develop THEN (chr(10) + cStructure) ELSE ""),
                       INPUT-OUTPUT dAmount).
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN insur\ComputeFees.p (dAmount, cStructure, 2, OUTPUT dFeesAmt).
   MESSAGE "Entered Amount:" TRIM(STRING(dAmount, "->>>,>>>,>>9.99")) SKIP(1)
           " Computed Fees:" TRIM(STRING(dFeesAmt, "->>>,>>>,>>9.99")) SKIP(1)
           "(Computed with 2 decimals Rounding)" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Testing Fees Structure...".
   APPLY "ENTRY" TO SELF.
   */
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
   APPLY "VALUE-CHANGED" TO SELF.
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
      ASSIGN T-PCT.Limit:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-PCT.remPct:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-PCT.MaxPct:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-PCT.onprm:READ-ONLY IN BROWSE MAIN-BRW = yes
             .
   END.
   ELSE DO:
      DISPLAY Btn_Cancel WITH FRAME MAIN-FRAME.
      ENABLE Btn_Cancel  WITH FRAME MAIN-FRAME.
      ASSIGN T-PCT.Limit:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PCT.rempct:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PCT.maxpct:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PCT.onprm:READ-ONLY IN BROWSE MAIN-BRW = no
             .
      /*APPLY "VALUE-CHANGED" TO RB_Option.*/
   END.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.
/*
MESSAGE "Cancelled?" LL_Cancel SKIP(1)
        "Fees Structure:" PStructure.

*/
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
   LI_Work = (IF NOT AVAILABLE T-PCT THEN 999 ELSE (T-PCT.Limit + 1)).
   CREATE T-PCT.
   ASSIGN T-PCT.Limit = LI_Work
          T-PCT.remPct = 0
          T-PCT.maxPct = 0
          T-PCT.onPrm = yes.
          LR_RecID = RECID(T-PCT).
   OPEN QUERY MAIN-BRW FOR EACH T-PCT.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
   MAIN-BRW:CURRENT-COLUMN = MAIN-BRW:FIRST-COLUMN.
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
  ENABLE B_Add B_Sort B_Del MAIN-BRW Btn_OK 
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
DEF INPUT PARAMETER pTest AS CHAR NO-UNDO.

DEF VAR iPrv AS INT NO-UNDO.
DEF VAR dPrv AS DEC NO-UNDO.
DEF VAR cError AS CHAR NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
DEF VAR lNofees AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
             assign lNofees = false.
             ASSIGN iPrv = -1
                    dPrv = -1
                    iNbr = 0
                    cLimits = ""
                    cError  = "".
             FOR EACH T-PCT:
                 iNbr = iNbr + 1.
                 IF iPrv = T-PCT.Limit THEN DO:
                    cError = cError + chr(10) +
                             "Year " + TRIM(STRING(T-PCT.Limit)) + 
                             " in Line# " + TRIM(STRING(iNbr)) + " IS DUPLICATE!".
                 END.
                 ASSIGN iPrv = T-PCT.Limit
                        cLimits = cLimits + "," +
                        TRIM(STRING(T-PCT.Limit)) + ":" +
                        TRIM(STRING(T-PCT.remPct)) + ":" +
                        TRIM(STRING(T-PCT.maxPct)) + ":" +
                        (IF T-PCT.onPrm THEN "Y" ELSE "N")
                        .
             END.
             IF iPrv <> 999 THEN DO:
                MESSAGE "Please Create the High Year of: 999" SKIP(1)
                        "in Order to Set the Table Upper Boundary." SKIP
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF cError <> "" THEN DO:
                MESSAGE cError SKIP(1)
                        "Please Correct Error(s) and Retry." SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF cLimits = "" THEN DO:
                MESSAGE "No Records was Found!" SKIP(1)
                        "Please Add Records." SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             ASSIGN cLimits = SUBSTR(cLimits,2).
   cStructure = cLimits + "|".
   /*MESSAGE "Saving:" cStructure.*/
   IF lNofees THEN ASSIGN cStructure = "".
   IF pTest = "" THEN pStructure = cStructure.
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
   /* MESSAGE "Input:" pStructure. */
   LL_Cancel = no.
   IF PStructure = "" THEN DO:
   END.
   ELSE DO:
     /* IF NUM-ENTRIES(PStructure, "|") < 2 THEN RETURN "ERROR".*/
      ASSIGN cLimits   = ENTRY(1, PStructure, "|") NO-ERROR.
      IF ERROR-STATUS:ERROR THEN RETURN "ERROR".
      
      /* Create TEMP-TABLE */
      nLimits = NUM-ENTRIES(cLimits).
      DO i = 1 TO nLimits:
         cEntry = ENTRY(i, cLimits).
         CREATE T-PCT.
         ASSIGN T-PCT.Limit = INTEGER(ENTRY(1,cEntry,":"))
                T-PCT.remPct   = DECIMAL(ENTRY(2,cEntry,":"))
                T-PCT.maxPct   = DECIMAL(ENTRY(3,cEntry,":"))
                T-PCT.onPrm   = (ENTRY(4,cEntry,":") = "Y")
                .
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

