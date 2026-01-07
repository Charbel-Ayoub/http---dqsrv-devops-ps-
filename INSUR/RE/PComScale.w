&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\re\PCScale.w
  Description: Treaty Profit Commissions Scale  
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER  PC_Title  AS CHAR NO-UNDO.
DEF INPUT PARAMETER  PC_Action AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_Scale AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_Title  AS CHAR  INIT "Title..." NO-UNDO.
DEF VAR PC_Action AS CHAR  INIT "Edit" NO-UNDO.
DEF VAR PC_Scale  AS CHAR  INIT "50,30|60,25|70,15" NO-UNDO.
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LD_Work         AS DEC   NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR i               AS INT   NO-UNDO.
DEF VAR LR_RecID        AS RECID NO-UNDO.
DEF VAR LC_OrgScale     AS CHAR  NO-UNDO.

DEF TEMP-TABLE T-SCALE NO-UNDO
    FIELD LossRatio AS DEC FORMAT ">,>>9.99 %"
    FIELD ComRate AS DEC FORMAT ">9.99 %"
    INDEX T-SCALE IS UNIQUE PRIMARY LossRatio.

DEF BUFFER B-SCALE FOR T-SCALE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-SCALE

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-SCALE.LossRatio T-SCALE.ComRate   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-SCALE.ComRate   
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}ComRate ~{&FP2}ComRate ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-SCALE
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-SCALE
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-SCALE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-SCALE
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-SCALE


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cEditor Btn_Close MAIN-BRW cHelp 
&Scoped-Define DISPLAYED-OBJECTS cEditor cHelp 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save New Limits"
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "New" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a new limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete limit"
     BGCOLOR 8 .

DEFINE VARIABLE cEditor AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 63.8 BY 6.52 NO-BOX 
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 63.6 BY 5.76 NO-BOX 
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.2 BY 1.62.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.8 BY 14.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-SCALE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-SCALE.LossRatio COLUMN-LABEL " Loss Ratio! less than" FORMAT ">>,>>9.99 %"
      T-SCALE.ComRate COLUMN-LABEL "Profit!Commission%" FORMAT ">9.99 %"
      ENABLE T-SCALE.ComRate
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 33.8 BY 11.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cEditor AT ROW 1.67 COL 2.4 NO-LABEL
     B_Add AT ROW 1.67 COL 68
     B_Delete AT ROW 1.67 COL 73.6
     Btn_Save AT ROW 1.67 COL 83.4
     Btn_Close AT ROW 1.67 COL 95.4
     MAIN-BRW AT ROW 3.24 COL 67
     cHelp AT ROW 9.33 COL 2.6 NO-LABEL
     RECT-1 AT ROW 1.43 COL 67.2
     RECT-2 AT ROW 1.43 COL 1.6
     SPACE(0.19) SKIP(0.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Treaty Profit Commissions Scale".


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
/* BROWSE-TAB MAIN-BRW Btn_Close MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cEditor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       cHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-SCALE NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "Temp-Tables.T-LIMITS.ReferCode = LC_LimitFor"
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Treaty Profit Commissions Scale */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Treaty Profit Commissions Scale */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Close MAIN-FRAME
ON CHOOSE OF Btn_Close IN FRAME MAIN-FRAME /* Close */
DO:
   ASSIGN LC_Work = "".
   FOR EACH B-SCALE NO-LOCK:
       ASSIGN LC_Work = LC_Work + "|" + 
                        TRIM(STRING(B-SCALE.LossRatio,">>>9.99")) + "," +
                        TRIM(STRING(B-SCALE.ComRate,">9.99")).
   END.
   IF LC_Work <> "" THEN DO:
      LC_Work = SUBSTR(LC_Work,2).
   END.
   IF LC_Work <> LC_OrgScale THEN DO:
      LL_Work = no.
      MESSAGE "Leaving without Saving the New Scale!" SKIP(1)
              "Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-FRAME
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   IF PC_Action <> "View" THEN DO:
      RUN Validate.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      RUN SaveLimits.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* New */
DO:
   ASSIGN LD_Work = 0.
   RUN util\InpDec.w ("For Loss Ratio Less Than", "Loss Ratio Upper Limit...", ">,>>9.99 %",
                      "Please Enter the Loss Ratio Upper Limit", INPUT-OUTPUT LD_Work).
   IF LD_Work <= 0 THEN RETURN NO-APPLY.

   FIND T-SCALE WHERE T-SCALE.LossRatio = LD_Work NO-LOCK NO-ERROR.
   IF AVAILABLE T-SCALE THEN DO:
      MESSAGE "Loss Ratio Limit:" TRIM(STRING(LD_Work,">,>>9.99 %")) "Already Exists!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ELSE DO TRANSACTION
           ON ERROR  UNDO, RETURN NO-APPLY
           ON ENDKEY UNDO, RETURN NO-APPLY
           ON QUIT   UNDO, RETURN NO-APPLY
           ON STOP   UNDO, RETURN NO-APPLY:
      CREATE T-SCALE.
      ASSIGN T-SCALE.LossRatio = LD_Work
             T-SCALE.ComRate   = 0.
      LR_RecID = RECID(T-SCALE).
      RUN OpenScaleQuery.
      REPOSITION MAIN-BRW TO RECID LR_RecID.
      DISPLAY T-SCALE.ComRate WITH BROWSE MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   LI_Work = LD_Work.
   FIND T-SCALE WHERE T-SCALE.LossRatio = LD_Work EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-SCALE THEN DO:
      MESSAGE "Loss Ratio Limit:" TRIM(STRING(LD_Work,">,>>9.99 %")) "is Locked by another User" SKIP
              "Please Try Sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   DELETE T-SCALE.
   RUN OpenScaleQuery.
   LD_Work = LI_Work.
   FIND FIRST T-SCALE WHERE T-SCALE.LossRatio > LD_Work NO-LOCK NO-ERROR.
   IF AVAILABLE T-SCALE THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(T-SCALE) NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-SCALE THEN DO:
      IF PC_Action <> "View" THEN 
         ENABLE B_Add B_Delete WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE B_Delete WITH FRAME MAIN-FRAME.
      IF PC_Action <> "View" THEN 
         ENABLE B_Add WITH FRAME MAIN-FRAME.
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
   RUN OpenScaleQuery.
   IF PC_Action <> "View" THEN
      ENABLE Btn_Save WITH FRAME {&FRAME-NAME}.
   WAIT-FOR CHOOSE OF Btn_Close
         OR CHOOSE OF Btn_Save.
END.
RUN disable_UI.
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    MESSAGE "Returned Value:" PC_Scale.
&ENDIF
IF PC_Scale = "" 
   THEN RETURN "ERROR".
   ELSE RETURN "".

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
  DISPLAY cEditor cHelp 
      WITH FRAME MAIN-FRAME.
  ENABLE cEditor Btn_Close MAIN-BRW cHelp 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenScaleQuery MAIN-FRAME 
PROCEDURE OpenScaleQuery :
/*------------------------------------------------------------------------------
  Purpose:
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW 
          FOR EACH T-SCALE NO-LOCK.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveLimits MAIN-FRAME 
PROCEDURE SaveLimits :
/*------------------------------------------------------------------------------
  Purpose: 
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Save New Profit Commission Scale & Exit?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN LC_Work = "".
   FOR EACH B-SCALE NO-LOCK:
       ASSIGN LC_Work = LC_Work + "|" + 
                        TRIM(STRING(B-SCALE.LossRatio,">>>9.99")) + "," +
                        TRIM(STRING(B-SCALE.ComRate,">9.99")).
   END.
   IF LC_Work <> "" THEN DO:
      LC_Work = SUBSTR(LC_Work,2).
   END.
   PC_Scale = LC_Work.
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
   ASSIGN LC_OrgScale = PC_Scale
          cEditor = PC_Title
          cHelp = "Please Enter the Applicable Profit Commission Scale." + chr(10) + chr(10) +
                  "Start by Defining Loss Ratio Upper Limits, then the applicable Profit Commission % for " +
                  "a Resulting Loss Ratio below the Defined Loss Ratios." 
          LI_Work = NUM-ENTRIES(PC_Scale,"|").
   DO i = 1 TO LI_Work:
      LC_Work = ENTRY(i, PC_Scale, "|").
      CREATE T-SCALE.
      ASSIGN T-SCALE.LossRatio = DECIMAL(ENTRY(1,LC_Work))
             T-SCALE.ComRate   = DECIMAL(ENTRY(2,LC_Work)).
   END.
   IF PC_Action = "View" THEN DO:
      T-SCALE.ComRate:READ-ONLY IN BROWSE MAIN-BRW = yes.
   END.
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
   ASSIGN LD_Work = 100
          LL_Work = no.
   FOR EACH B-SCALE NO-LOCK:
       IF LD_Work < B-SCALE.ComRate THEN DO:
          MESSAGE "Loss Ratio Limit:" TRIM(STRING(B-SCALE.LossRatio,">,>>9.99%")) "have a " SKIP(1)
                  "Commission Rate:" STRING(B-SCALE.ComRate,">9.99%") 
                  "that is Greater than:" STRING(LD_Work,">9.99%") SKIP
                  "   which is the Commission Rate of Previous Limit!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
       LD_Work = B-SCALE.ComRate.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


