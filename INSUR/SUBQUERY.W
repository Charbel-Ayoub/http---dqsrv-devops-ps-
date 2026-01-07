&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
         File: insur\SubQuery.w
  Description: Subscriptions Query
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

&SCOPED-DEFINE MODULE           SUBQUERY

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* TEMPLATE VARIABLES:                                                */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\sysvar.i "NEW" "GLOBAL"}.
&ELSE
    {\dqprog\incl\sysvar.i}
&ENDIF

{\dqprog\incl\Process.i}        /* Variables used to Disbale/Enable Menu Item */
/*
RUN lib\ChkSRes.p.   /* Check System Resources */
IF RETURN-VALUE = "ERROR" THEN DO:
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  &ENDIF
   RETURN "ERROR".
END.
*/

DEF VAR CRLF                AS CHAR                  NO-UNDO.
DEF VAR LC_ACTION           AS CHAR                  NO-UNDO.
DEF VAR LC_MOVE             AS CHAR                  NO-UNDO.
DEF VAR LL_VIEWED           AS LOG                   NO-UNDO.
DEF VAR LL_LOOP             AS LOG                   NO-UNDO.
DEF VAR MAIN-REC            AS RECID                 NO-UNDO.
DEF VAR ADDED-REC           AS RECID                 NO-UNDO.
DEF VAR LC_FOCUS            AS CHAR INIT "M"         NO-UNDO.
DEF VAR LL_CHOICE           AS LOG                   NO-UNDO.
DEF VAR LC_ORD_MAIN         AS CHAR INIT "1"         NO-UNDO.
DEF VAR LC_ORDLST_MAIN      AS CHAR                  NO-UNDO.
DEF VAR LI_ORD_MAIN         AS INT                   NO-UNDO.
DEF VAR LR_WORK             AS RECID                 NO-UNDO.
DEF VAR LD_WORK             AS DECIMAL               NO-UNDO.
DEF VAR LC_WORK             AS CHAR                  NO-UNDO.
DEF VAR WH_WORK             AS WIDGET-HANDLE         NO-UNDO.
DEF VAR WH_FIELD-WIDGET     AS WIDGET-HANDLE         NO-UNDO.
DEF VAR H_WORK              AS HANDLE                NO-UNDO.
DEF VAR LL_WORK             AS LOG                   NO-UNDO.
DEF VAR LI_WORK             AS INT                   NO-UNDO.
DEF VAR LC_LOGMSG           AS CHAR                  NO-UNDO.
DEF VAR LL_HELP             AS LOG INIT False        NO-UNDO.
DEF VAR LL_MODIFIED         AS LOG                   NO-UNDO.
DEF VAR LL_TRANSWARN        AS LOG INIT False        NO-UNDO.

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF

DEF VAR LC_Called_Modules   AS CHAR                  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LI_QUERY Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LI_QUERY 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "E&xit":L 
     SIZE 16.8 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "&Run Query...":L 
     SIZE 16.8 BY 1.24 TOOLTIP "Start Query now"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LI_QUERY AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Product", 1,
"&Accounting Destination", 2
     SIZE 27.8 BY 2.19 TOOLTIP "Select Option"
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_QUERY AT ROW 1.76 COL 23.2 HELP
          "Select Query Mode" NO-LABEL
     Btn_OK AT ROW 7.81 COL 23.2
     Btn_Cancel AT ROW 7.81 COL 41.4
     "Query by:" VIEW-AS TEXT
          SIZE 10.6 BY .71 AT ROW 1.95 COL 11.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 76.4 BY 8.62
         FONT 8
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Query on Subscriptions"
         COLUMN             = 25.2
         ROW                = 5.81
         HEIGHT             = 8.62
         WIDTH              = 76.4
         MAX-HEIGHT         = 19.81
         MAX-WIDTH          = 114.8
         VIRTUAL-HEIGHT     = 19.81
         VIRTUAL-WIDTH      = 114.8
         RESIZE             = yes
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-WIN
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Run Query... */
DO:
   ASSIGN LR_WORK = ?.
   CASE LI_QUERY:
        WHEN 1 THEN DO:
             RUN acc\Subfyl.w (LR_WORK, MAIN-WIN).
         END.
        WHEN 2 THEN DO:
             RUN acc\SubfylN.w (LR_WORK, MAIN-WIN).
         END.
   END CASE.
   ASSIGN LL_WORK = MAIN-WIN:MOVE-TO-TOP().
   APPLY "ENTRY" TO LI_QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_QUERY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_QUERY MAIN-WIN
ON VALUE-CHANGED OF LI_QUERY IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

ASSIGN MAIN-WIN:STATUS-AREA-FONT = 4.
                            
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */

ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       LC_WORK = (IF GC_STACK = "" THEN string(0)
                  ELSE (substr(ENTRY(2,ENTRY(NUM-ENTRIES(GC_STACK), GC_STACK),":"),4))
                 )
       THIS-PROCEDURE:PRIVATE-DATA   = "{&MODULE}" + 
                                       ":TP-" + string(THIS-PROCEDURE) +
                                       ":CW-" + string(CURRENT-WINDOW) +
                                       ":PP-" + LC_WORK
       LL_VIEWED                     = FALSE.
   
/* The CLOSE event can be used from inside or outside the procedure to
   terminate it.                                                        */

ON CLOSE OF THIS-PROCEDURE
DO:
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
   Assign LI_WORK = LOOKUP(THIS-PROCEDURE:PRIVATE-DATA, GC_STACK).
   IF LI_WORK > 0 THEN 
      ASSIGN ENTRY(LI_WORK, GC_STACK) = "*"
             GC_STACK = REPLACE(GC_STACK, ",*,", ",")
             GC_STACK = REPLACE(GC_STACK, ",*", "")
             GC_STACK = REPLACE(GC_STACK, "*,", "")
             GC_STACK = REPLACE(GC_STACK, "*", "").
  &ENDIF

   IF LL_VIEWED THEN DO:
      RUN disable_UI.
   END.
   ELSE IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                                     ELSE RETURN.
END.

/* These events will close the window and terminate the procedure.
   NOTE: a) Yhis will override any user-defined triggers previously
            defined on the window.
         b) The IF FRAME... statement was added to prevent WINDOW-CLOSE 
            if any CHILD FRAME is ACTIVE                                */

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN
     APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN DO:
     APPLY "CLOSE":U TO THIS-PROCEDURE.
     RETURN NO-APPLY.
  END.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.
   NOTE: handle ERROR and END-KEY so cleanup code will always fire.     */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   Assign GC_STACK   = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                       THIS-PROCEDURE:PRIVATE-DATA.
   RUN enable_UI.
   LL_VIEWED = TRUE.

   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
  DISPLAY LI_QUERY 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE LI_QUERY Btn_OK Btn_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


