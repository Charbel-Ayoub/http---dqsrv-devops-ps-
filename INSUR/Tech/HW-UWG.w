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
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "HWUWGRILL"

/* Parameters Definitions --- */
/*
DEF INPUT  PARAMETER  P_Action   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER  PTable AS CHAR NO-UNDO.
*/
/* FOR TESTING ONLY */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

DEF VAR  P_Action   AS CHAR INIT "Edit" NO-UNDO.
DEF VAR  PTable AS CHAR INIT "LIFE-LOADING" NO-UNDO.

/* Local Variable Definitions --- */

DEF VAR LC_Work     AS CHAR  NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR LL_Cancel   AS LOG   NO-UNDO.
DEF VAR LL_CanDOIt  AS LOG   NO-UNDO.
DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR LR_RecID    AS RECID NO-UNDO.

DEF TEMP-TABLE T-Limits NO-UNDO
    FIELD Factor AS INT FORMAT "->>9"
    FIELD Descr  AS CHAR FORMAT "X(50)"
    FIELD Action AS LOG FORMAT "Load/Reject"
    FIELD Loading   AS DEC FORMAT ">>9.99 %"
    INDEX T-Limits Factor.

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
&Scoped-define INTERNAL-TABLES T-Limits

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-Limits.Factor T-Limits.Descr T-Limits.Action T-Limits.Loading   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-Limits.Factor ~
T-Limits.Action ~
T-Limits.Loading   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-Limits
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-Limits
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-Limits NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-Limits NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-Limits
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-Limits


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW Btn_OK iHeight iWeight B_Test B_Add ~
B_Sort B_Del B_Edit 
&Scoped-Define DISPLAYED-OBJECTS iHeight iWeight cTable 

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

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u.bmp":U
     IMAGE-DOWN FILE "icons/edit_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/edit_h.bmp":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Limits"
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
     SIZE 23.4 BY 1.81
     FONT 4.

DEFINE VARIABLE cTable AS CHARACTER FORMAT " X(256)":U 
     LABEL "Table" 
     VIEW-AS FILL-IN 
     SIZE 27.2 BY 1
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE iHeight AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Height /cm" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iWeight AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Weight /Kgs" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 59.8 BY 3.67.

DEFINE RECTANGLE RECT-139
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-Limits SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-Limits.Factor COLUMN-LABEL " Factor =" FORMAT "->>9" COLUMN-FONT 8
      T-Limits.Descr  COLUMN-LABEL "  Weight - (Height - 100)" FORMAT "X(23)"
      T-Limits.Action COLUMN-LABEL " Action (R/L)" FORMAT "Load/Reject" 
      T-Limits.Loading COLUMN-LABEL " Loading%" FORMAT ">,>>>" COLUMN-FONT 8 
  ENABLE
      T-Limits.Factor
      T-Limits.Action
      T-Limits.Loading
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 59.8 BY 8.33
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 4.91 COL 1.2 HELP
          "Brackets Upper Limits"
     Btn_OK AT ROW 13.38 COL 46 HELP
          "Save and Exit"
     Btn_Cancel AT ROW 13.38 COL 29.8 HELP
          "Cancel your Changes and Exit"
     iHeight AT ROW 2.57 COL 26.2 COLON-ALIGNED
     iWeight AT ROW 3.62 COL 26.2 COLON-ALIGNED
     B_Test AT ROW 2.81 COL 37 HELP
          "Press here to test the Fees Structure you've Entered"
     cTable AT ROW 1.43 COL 7 COLON-ALIGNED
     B_Add AT ROW 1.33 COL 37.6 HELP
          "New Limit"
     B_Sort AT ROW 1.33 COL 49 HELP
          "Sort Limits"
     B_Del AT ROW 1.33 COL 54.6 HELP
          "Delete Limit"
     B_Edit AT ROW 1.33 COL 43.4 HELP
          "Edit Limits"
     RECT-138 AT ROW 1.14 COL 1.2
     RECT-139 AT ROW 1.14 COL 37
     SPACE(0.39) SKIP(11.90)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Height / Weight Loading Table".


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
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cTable IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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
OPEN QUERY {&SELF-NAME} FOR EACH T-Limits NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Height / Weight Loading Table */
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
      RUN SaveLimits.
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
   RUN AddLimit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Del MAIN-FRAME
ON CHOOSE OF B_Del IN FRAME MAIN-FRAME /* Delete */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   RUN DelLimit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   ASSIGN T-Limits.Factor:READ-ONLY IN BROWSE MAIN-BRW = no
          T-Limits.Action:READ-ONLY IN BROWSE MAIN-BRW = no
          T-Limits.Loading:READ-ONLY IN BROWSE MAIN-BRW = no
          B_Edit:SENSITIVE = NO
          .

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Sort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Sort MAIN-FRAME
ON CHOOSE OF B_Sort IN FRAME MAIN-FRAME /* Sort */
DO:
   LR_RecID = RECID(T-Limits).
   OPEN QUERY MAIN-BRW FOR EACH T-Limits.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Test
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Test MAIN-FRAME
ON CHOOSE OF B_Test IN FRAME MAIN-FRAME /* Test Structure... */
DO:
   DEF VAR iFactor AS INT NO-UNDO.
   DEF VAR iLoading AS INT NO-UNDO.

   ASSIGN iHeight  iWeight.
   IF iHeight = 0 OR
      iWeight = 0 THEN DO:
      MESSAGE "Entered Values are Incorrect!"SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION
         TITLE "Testing Loading Table...".
       APPLY "ENTRY" TO SELF.
       RETURN NO-APPLY.
   END.
   ASSIGN iFactor = iWeight - (iHeight - 100)
          LC_Work = "REJECT CASE."
          iLoading = 0.
   FIND FIRST T-LIMITS WHERE T-LIMITS.Factor >= iFactor NO-LOCK NO-ERROR.
   IF AVAILABLE T-LIMITS THEN DO:
      IF T-LIMITS.Action = YES THEN  
         ASSIGN iLoading = T-LIMITS.Loading
                LC_Work = (IF iLoading = 0
                              THEN "NORMAL CASE"
                              ELSE "APPLY a LOADING of " + TRIM(STRING(iLoading,">>,>>9 %"))
                          ).
   END.
   MESSAGE "Height:" iHeight "cm  -  Weight:" iWeight "Kgs" SKIP(1)
           "    Computed Factor=" iFactor SKIP(1)
           "RESULT:   " LC_Work SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Testing Loading Table...".
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-Limits THEN DO:
   END.
   ELSE DO:
      DISABLE B_Edit B_Del B_Sort WITH FRAME MAIN-FRAME.
      ENABLE B_Add WHEN P_Action <> "View" AND LL_CanDoit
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
      DISABLE B_Sort B_Add B_Del B_Edit {&LIST-6}
         WITH FRAME MAIN-FRAME.      
      ASSIGN T-Limits.Factor:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-Limits.Action:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-Limits.Loading:READ-ONLY IN BROWSE MAIN-BRW = YES
             .
   END.
   ELSE DO:
      RUN lib\Candoit.p ("PRODUCT", "HW-LIMITS", OUTPUT LL_CanDoIt).
      IF LL_CanDoIt = NO THEN DO:
         DISABLE B_Sort B_Add B_Del B_Edit {&LIST-6}
            WITH FRAME MAIN-FRAME.
      END.
      DISPLAY Btn_Cancel WITH FRAME MAIN-FRAME.
      ENABLE Btn_Cancel  WITH FRAME MAIN-FRAME.
      ASSIGN T-Limits.Factor:READ-ONLY IN BROWSE MAIN-BRW = YES
             T-Limits.Action:READ-ONLY IN BROWSE MAIN-BRW = YES
             T-Limits.Loading:READ-ONLY IN BROWSE MAIN-BRW = YES
             .
      /*APPLY "VALUE-CHANGED" TO RB_Option.*/
   END.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddLimit MAIN-FRAME 
PROCEDURE AddLimit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_Work = (IF NOT AVAILABLE T-Limits THEN 999 ELSE (T-Limits.Factor + 1)).
   CREATE T-Limits.
   ASSIGN T-Limits.Factor = LI_Work
          T-Limits.Action = YES
          T-Limits.Loading = 0
          LR_RecID = RECID(T-Limits).
   OPEN QUERY MAIN-BRW FOR EACH T-Limits.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
   MAIN-BRW:CURRENT-COLUMN = MAIN-BRW:FIRST-COLUMN.
END.
RETURN "".
END PROCEDURE.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelLimit MAIN-FRAME 
PROCEDURE DelLimit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT T-Limits EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-Limits THEN DO:
      DELETE T-Limits.
   END.
   OPEN QUERY MAIN-BRW FOR EACH T-Limits.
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
  DISPLAY iHeight iWeight cTable 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW Btn_OK iHeight iWeight B_Test B_Add B_Sort B_Del B_Edit 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveLimits MAIN-FRAME 
PROCEDURE SaveLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iPrv AS INT NO-UNDO.
DEF VAR dPrv AS DEC NO-UNDO.
DEF VAR iError AS INT NO-UNDO.
DEF VAR cError AS CHAR NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
DEF VAR lNofees AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN lNofees = FALSE
          iPrv = -1
          dPrv = -1
          iNbr = 0
          iError = 0  cError  = "".
   FOR EACH T-Limits:
       iNbr = iNbr + 1.
       IF iPrv = T-Limits.Factor THEN DO:
          ASSIGN iError = iError + 1
                 cError = cError + chr(10) + TRIM(STRING(iError)) + "- " +
                          "Factor " + TRIM(STRING(T-Limits.Factor)) + 
                          " in Line# " + TRIM(STRING(iNbr)) + " IS DUPLICATE!".
       END.
       IF T-Limits.Action = NO AND
          T-Limits.Loading <> 0 THEN DO:
          ASSIGN iError = iError + 1
                 cError = cError + chr(10) + TRIM(STRING(iError)) + "- " +
                          "Factor " + TRIM(STRING(T-Limits.Factor)) + 
                          " in Line# " + TRIM(STRING(iNbr)) + " IS REJECTED with Loading!".
       END.
       ASSIGN iPrv = T-Limits.Factor.
   END.
   IF iPrv <> 999 THEN DO:
      ASSIGN iError = iError + 1
             cError = cError + chr(10) + TRIM(STRING(iError)) + "- " +
                      "The High Factor Boundary Mark: 999 is Missing!".
   END.
   IF cError <> "" THEN DO:
      MESSAGE cError SKIP(1)
              "Please Correct Error(s) and Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FOR EACH CODES WHERE CODES.Tbl_Name = PTable:
       DELETE CODES.
   END.
   iPrv = 0.
   FOR EACH T-LIMITS NO-LOCK:
       CREATE CODES.
       ASSIGN CODES.Tbl_Name = PTable
              CODES.CODE = STRING(T-LIMITS.Factor,"-999")
              CODES.Eng_Full = (IF iPrv = 0 
                                   THEN " Factor <= "
                                   ELSE (IF T-LIMITS.Factor = 999
                                            THEN (" Factor > " + TRIM(STRING(iPrv,"->>9")))
                                            ELSE (TRIM(STRING(iPrv,"->>9")) + " < Factor <= "))) +
                               (IF T-LIMITS.Factor < 999 
                                   THEN TRIM(STRING(T-LIMITS.Factor, "->>9"))
                                   ELSE "")
              CODES.Eng_Short = (IF T-LIMITS.Action = NO 
                                    THEN "D" 
                                    ELSE TRIM(STRING(T-LIMITS.Loading)))
              iPrv = T-LIMITS.Factor.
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
DEF VAR i AS INT NO-UNDO.
DEF VAR nLimits AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.

   /* MESSAGE "Input:" pStructure. */
   LL_Cancel = no.
   cTable = PTable.
   FOR EACH CODES WHERE CODES.Tbl_Name = PTable NO-LOCK:
       CREATE T-Limits.
       ASSIGN T-Limits.Factor = INTEGER(CODES.CODE)
              T-Limits.Descr  = CODES.Eng_Full
              T-Limits.Loading = (IF CODES.Eng_Short = "D" 
                                     THEN 0
                                     ELSE INTEGER(CODES.Eng_Short)) 
              T-Limits.Action = (CODES.Eng_Short <> "D") 
           NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

