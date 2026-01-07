&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\PShortPer.w
  Description: Product Short Period Premiums
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
&SCOPED-DEFINE MODULE           "SHORTPREM"

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
&ELSE
DEF VAR PC_Action AS CHAR INIT "EDIT" NO-UNDO.
FIND PRODUCT WHERE PRODUCT.Product = "PA" NO-LOCK NO-ERROR.
{incl\UIBisRun.i}
&ENDIF


/* Local Variable Definitions ---                                       */
DEF VAR LC_Table         AS CHAR NO-UNDO.
DEF VAR LC_DefaultValues AS CHAR NO-UNDO.
DEF VAR i                AS INT  NO-UNDO.
DEF VAR LI_Work          AS INT  NO-UNDO.
DEF VAR LL_Work          AS LOG  NO-UNDO.

DEF VAR LL_ShortPerDays AS LOG NO-UNDO.
DEF VAR cFormat AS CHAR NO-UNDO.
DEF VAR cIssuing AS CHAR NO-UNDO.
DEF VAR cCancelling AS CHAR NO-UNDO.

DEFINE TEMP-TABLE T-SHORT
  FIELD IRec AS INT FORMAT ">9"
  FIELD LessThan AS INT COLUMN-LABEL " if #days! less than" FORMAT ">>>9"
  FIELD ApplyNbr AS INT COLUMN-LABEL " Apply!#days" FORMAT ">>9"
  FIELD NegNbr AS INT COLUMN-LABEL " Apply!#days" FORMAT ">>9"
  INDEX T-SHORT iRec.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME PER-BRW1

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODUCT T-SHORT

/* Definitions for BROWSE PER-BRW1                                      */
&Scoped-define FIELDS-IN-QUERY-PER-BRW1 T-SHORT.LessThan T-SHORT.ApplyNbr T-SHORT.NegNbr   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PER-BRW1 T-SHORT.ApplyNbr  T-SHORT.NegNbr   
&Scoped-define FIELD-PAIRS-IN-QUERY-PER-BRW1~
 ~{&FP1}ApplyNbr ~{&FP2}ApplyNbr ~{&FP3}~
 ~{&FP1}NegNbr ~{&FP2}NegNbr ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-PER-BRW1 T-SHORT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-PER-BRW1 T-SHORT
&Scoped-define SELF-NAME PER-BRW1
&Scoped-define OPEN-QUERY-PER-BRW1 OPEN QUERY {&SELF-NAME} FOR EACH T-SHORT.
&Scoped-define TABLES-IN-QUERY-PER-BRW1 T-SHORT
&Scoped-define FIRST-TABLE-IN-QUERY-PER-BRW1 T-SHORT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME PRODUCT.ShortPeriod ~
PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME PRODUCT.ShortPeriod 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME PRODUCT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME PRODUCT
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-PER-BRW1}
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH PRODUCT SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME PRODUCT


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PRODUCT.ShortPeriod 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES PRODUCT
&Scoped-define FIRST-ENABLED-TABLE PRODUCT
&Scoped-Define ENABLED-OBJECTS PER-BRW1 LC_HelpEditor B_Close 
&Scoped-Define DISPLAYED-FIELDS PRODUCT.ShortPeriod PRODUCT.Product ~
PRODUCT.Prod_Desc 
&Scoped-Define DISPLAYED-OBJECTS LC_HelpEditor Per-HeaderA Per-Header1A 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Close 
     LABEL "Close" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     LABEL "Delete" 
     SIZE 15 BY 1.14.

DEFINE BUTTON B_Edit 
     LABEL "Edit" 
     SIZE 15 BY 1.14.

DEFINE BUTTON B_Save 
     LABEL "Save" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_HelpEditor AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 54 BY 5.48 NO-BOX 
     FONT 4.

DEFINE VARIABLE Per-Header1A AS CHARACTER FORMAT "X(256)":U INITIAL " Cancellling" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .71
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE Per-HeaderA AS CHARACTER FORMAT " X(256)":U INITIAL "    Issuing" 
     LABEL "While" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .71
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 54 BY 2.76.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY PER-BRW1 FOR 
      T-SHORT SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE PER-BRW1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PER-BRW1 MAIN-FRAME _FREEFORM
  QUERY PER-BRW1 DISPLAY
      T-SHORT.LessThan
      T-SHORT.ApplyNbr COLUMN-LABEL " %Annual! Premium" COLUMN-FGCOLOR 9
      T-SHORT.NegNbr   COLUMN-LABEL " %Annual! Premium" COLUMN-FGCOLOR 12
ENABLE
   T-SHORT.ApplyNbr
   T-SHORT.NegNbr
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 39 BY 12
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Edit AT ROW 2.62 COL 40.4 HELP
          "Change"
     PER-BRW1 AT ROW 2.91 COL 56.8 HELP
          "Applicalble Short Period Rule"
     PRODUCT.ShortPeriod AT ROW 3.05 COL 3.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proportional to #Days", "D":U,
"%Annual Premium", "P":U
          SIZE 24.8 BY 1.62
          FGCOLOR 1 
     B_Delete AT ROW 3.91 COL 40.4 HELP
          "Delete"
     LC_HelpEditor AT ROW 5.52 COL 2.2 NO-LABEL
     B_Save AT ROW 15 COL 56.8
     B_Close AT ROW 15 COL 80.8
     PRODUCT.Product AT ROW 1.19 COL 8.8 COLON-ALIGNED
          LABEL "Product" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 13 BY .76
          BGCOLOR 1 FGCOLOR 14 FONT 8
     PRODUCT.Prod_Desc AT ROW 1.19 COL 22.2 COLON-ALIGNED NO-LABEL FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 68.6 BY .76
          BGCOLOR 1 FGCOLOR 14 
     Per-HeaderA AT ROW 2.05 COL 67.2 COLON-ALIGNED
     Per-Header1A AT ROW 2.05 COL 79.2 COLON-ALIGNED NO-LABEL
     " Apply" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 2.19 COL 3.4
     RECT-98 AT ROW 2.48 COL 2.2
     SPACE(40.99) SKIP(11.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Product Short Period Premium...".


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
/* BROWSE-TAB PER-BRW1 B_Edit MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LC_HelpEditor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN Per-Header1A IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Per-HeaderA IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODUCT.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Desc IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _TblList          = "ims.PRODUCT"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PER-BRW1
/* Query rebuild information for BROWSE PER-BRW1
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-SHORT.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE PER-BRW1 */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Product Short Period Premium... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Product Short Period Premium... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Close MAIN-FRAME
ON CHOOSE OF B_Close IN FRAME MAIN-FRAME /* Close */
DO:
   IF B_Save:VISIBLE THEN DO:
      LL_Work = no.
      MESSAGE "Your Changed will be Lost!" SKIP(1)
              "Sure you want to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DeleteRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN SetEdit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveRecord.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.ShortPeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.ShortPeriod MAIN-FRAME
ON VALUE-CHANGED OF PRODUCT.ShortPeriod IN FRAME MAIN-FRAME /* ShortPeriod */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PER-BRW1
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
 /* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   APPLY "ENTRY" TO PER-BRW1.
   WAIT-FOR "CHOOSE" OF B_Save
         OR "CHOOSE" OF B_Close
         OR "CHOOSE" OF B_Delete.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteRecord MAIN-FRAME 
PROCEDURE DeleteRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "By Deleting these Rules, then the Short Period" SKIP
           "Premium will be computed based on the Exact" SKIP
           "Number of Days Covered." SKIP(1)
           "        Sure you want to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   FIND CODES WHERE CODES.Tbl_Name = LC_Table
                AND CODES.Code = PRODUCT.Product EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:

      MESSAGE "Someone is Updating the Same Record!" SKIP(1)
              "Please retry sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   DELETE CODES.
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
  DISPLAY LC_HelpEditor Per-HeaderA Per-Header1A 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.ShortPeriod PRODUCT.Product PRODUCT.Prod_Desc 
      WITH FRAME MAIN-FRAME.
  ENABLE PER-BRW1 PRODUCT.ShortPeriod LC_HelpEditor B_Close 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord MAIN-FRAME 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   FIND CODES WHERE CODES.Tbl_Name = LC_Table
                AND CODES.Code = PRODUCT.Product EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:

      MESSAGE "Someone is Updating the Same Record!" SKIP(1)
              "Please retry sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ASSIGN CODES.Eng_Full = cIssuing 
          CODES.Frn_Full  = cCancelling.
          CODES.WordIndex = "".

   FIND CODES WHERE CODES.Tbl_Name = LC_Table
                AND CODES.Code = PRODUCT.Product NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEdit MAIN-FRAME 
PROCEDURE SetEdit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW1 = no
          T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW1 = no
          B_Close:LABEL = "Cancel"
          B_Save:VISIBLE = yes
          B_Save:SENSITIVE = yes
          B_Edit:SENSITIVE = no
          B_Delete:SENSITIVE = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPerBrw MAIN-FRAME 
PROCEDURE SetPerBrw :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF CODES.Eng_Full = "" THEN DO:
      FOR EACH T-SHORT:
          LI_Work = (IF LL_ShortPerDays
                        THEN T-SHORT.LessThan
                        ELSE ROUND((T-SHORT.LessThan * 100 / 365) + .49, 0)).
          ASSIGN T-SHORT.ApplyNbr = LI_Work
                 T-SHORT.NegNbr   = LI_Work.
      END.
   END.
   ELSE DO:
      ASSIGN LI_Work = NUM-ENTRIES(CODES.Eng_Full)
             cWork   = (IF CODES.Frn_Full = "" 
                           THEN CODES.Eng_Full
                           ELSE CODES.Frn_Full).
      DO i = 1 TO LI_Work:
         FIND T-SHORT WHERE T-SHORT.iRec = i NO-ERROR.
         IF AVAILABLE T-SHORT THEN DO:
            ASSIGN T-SHORT.ApplyNbr = INTEGER(ENTRY(i, CODES.Eng_Full))
                   T-SHORT.NegNbr = INTEGER(ENTRY(i, cWork)).
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-FRAME 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Table = "_SHORT-PERIODS"
          LC_HelpEditor = "The following rules will apply on Initial Subscription of a Policy, " +
                          "and in case of Cancellations.  For Long Term Policies, the Cancellation" +
                          " rule applies Only if Cancellation occurs during the First Year" +
                          " of Coverage." + chr(10) + chr(10) +
                          "If no Rules are defined for a given Product, then the Short Period Premium " +
                          "will be computed proportionally based on the Exact number of days covered."
          LL_ShortPerDays = (PRODUCT.ShortPeriod = "D").
   RUN lib\CanDoIt.p ({&MODULE}, "Edit", OUTPUT LL_Work).
   ASSIGN B_Edit:SENSITIVE = LL_Work.
   RUN lib\CanDoIt.p ({&MODULE}, "Delete", OUTPUT LL_Work).
   ASSIGN B_Delete:SENSITIVE = LL_Work.
   IF LL_ShortPerDays THEN DO:
      ASSIGN cFormat = ">>9 days"
             T-SHORT.ApplyNbr:LABEL IN BROWSE PER-BRW1 = "    A p p l y! #Days"
             T-SHORT.NegNbr:LABEL IN BROWSE PER-BRW1   = "   A p p l y! #Days".
   END.
   ELSE DO:
      ASSIGN cFormat = ">>9 %"
             T-SHORT.ApplyNbr:LABEL IN BROWSE PER-BRW1 = " %Annual! Premium"
             T-SHORT.NegNbr:LABEL IN BROWSE PER-BRW1   = " %Annual! Premium".
   END.
   DO i = 1 TO 12:
      CREATE T-SHORT.
      ASSIGN T-SHORT.iRec = i
             T-SHORT.LessThan = (i * 30)
             T-SHORT.ApplyNbr = T-SHORT.LessThan
             T-SHORT.NegNbr = T-SHORT.LessThan.
   END.
   FIND CODES WHERE CODES.Tbl_Name = LC_Table 
                AND CODES.Code = PRODUCT.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      LL_Work = no.
      MESSAGE "Product:" PRODUCT.Prod_Desc SKIP(1)
              "have no Defined Short-Period Values yet." SKIP(1)
              "  Would you like to Create them?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN "ERROR".
     CREATE CODES.
     ASSIGN CODES.Tbl_Name = LC_Table
            CODES.Code = PRODUCT.Product
            CODES.Eng_Full = ""
            CODES.Frn_Full = "".
   END.
   RUN SetPerBrw.
   ASSIGN T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW1 = yes
          T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW1 = yes.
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

DEF VAR iWork AS INT  NO-UNDO.
DEF VAR iMax  AS INT  NO-UNDO.
DEF VAR iMin  AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cCancelling = ""  cIssuing = ""  LI_Work = 0  iWork = 0 
          iMax = (IF LL_ShortPerDays THEN 365 ELSE 100).
   FOR EACH T-SHORT NO-LOCK:
       iMin = (IF LL_ShortPerDays
                  THEN T-SHORT.LessThan
                  ELSE ROUND((T-SHORT.LessThan * 100 / 365) + .49, 0)).
       IF T-SHORT.ApplyNbr < LI_Work THEN DO:
          MESSAGE "Invalid Issuing Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.ApplyNbr,cFormat) "<" STRING(LI_Work,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW1.
          RETURN "ERROR".
       END.
       IF T-SHORT.ApplyNbr > iMax THEN DO:
          MESSAGE "Invalid Issuing Value for:" T-SHORT.LessThan "days"SKIP(1)
                  STRING(T-SHORT.ApplyNbr,cFormat) ">" STRING(iMax,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW1.
          RETURN "ERROR".
       END.
       IF T-SHORT.ApplyNbr < iMin THEN DO:
          MESSAGE "Invalid Issuing Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.ApplyNbr,cFormat) "Should Not be Less than" STRING(iMin,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW1.
          RETURN "ERROR".
       END.
       IF T-SHORT.NegNbr < iWork THEN DO:
          MESSAGE "Invalid Value for:" T-SHORT.LessThan SKIP(1)
                  STRING(T-SHORT.NegNbr,cFormat) "<" STRING(iWork,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW1.
          RETURN "ERROR".
       END.
       IF T-SHORT.NegNbr > iMax THEN DO:
          MESSAGE "Invalid Cancelling Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.NegNbr,cFormat) ">" STRING(iMax,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW1.
          RETURN "ERROR".
       END.
       IF T-SHORT.NegNbr < iMin THEN DO:
          MESSAGE "Invalid Cancelling Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.NegNbr,cFormat) "Should Not be Less than" STRING(iMin,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW1.
          RETURN "ERROR".
       END.
       IF T-SHORT.NegNbr < T-SHORT.ApplyNbr THEN DO:
          MESSAGE "Invalid Cancelling Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.NegNbr,cFormat) "<" STRING(T-SHORT.ApplyNbr,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW1.
          RETURN "ERROR".
       END.
       ASSIGN cIssuing = cIssuing       + "," + TRIM(STRING(T-SHORT.ApplyNbr))
              cCancelling = cCancelling + "," + TRIM(STRING(T-SHORT.NegNbr))
              LI_Work = T-SHORT.ApplyNbr
              iWork   = T-SHORT.NegNbr.
   END.
   ASSIGN cIssuing = SUBSTR(cIssuing,2)
          cCancelling = SUBSTR(cCancelling,2).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


