&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-DQHELP FOR DQHELP.
DEFINE TEMP-TABLE T-DQHELP NO-UNDO LIKE DQHELP.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\DQHelp.w
  Description: Create Help 
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      ...

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER cHelpTopic AS CHAR NO-UNDO.
&ELSE
DEF VAR cHelpTopic AS CHAR NO-UNDO.
{incl\UIBisRUN.i}
FIND FIRST CODES WHERE CODES.Tbl_Name = "_HELP-TOPICS" NO-LOCK NO-ERROR.
cHelpTopic = CODES.Code.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR LL_Editing AS LOG NO-UNDO.

DEF STREAM R-STREAM.

/* DEFINE TEMP-TABLES HERE 
DEF TEMP-TABLE T-TableName NO-UNDO
    FIELD 
    INDEX T-TableName .
*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES DQHELP CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW DQHELP.HelpKey ~
ENTRY(INDEX("TDFPK", DQHELP.RecType) + 1,  "Undefined,Table,Data Item,Form,Process,Keyword") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH DQHELP ~
      WHERE DQHELP.HelpKey = cHelpTopic NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW DQHELP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW DQHELP


/* Definitions for BROWSE TOPIC-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-TOPIC-BRW CODES.Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TOPIC-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-TOPIC-BRW
&Scoped-define OPEN-QUERY-TOPIC-BRW OPEN QUERY TOPIC-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = "_HELP-TOPICS" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-TOPIC-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-TOPIC-BRW CODES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-TOPIC-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cTopic CB_Topic B_Add B_Done MAIN-BRW ~
TOPIC-BRW cDesc 
&Scoped-Define DISPLAYED-OBJECTS cTopic CB_Topic cType cDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 cType cDesc 
&Scoped-define List-2 cType cDesc 
&Scoped-define List-3 cTopic CB_Topic B_Add B_Edit B_Delete B_Print ~
MAIN-BRW TOPIC-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-cDesc 
       MENU-ITEM m_Print_Topic  LABEL "Print Topic"   .


/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE CB_Topic AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX SORT INNER-LINES 9
     LIST-ITEMS "*" 
     SIZE 42.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cDesc AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 107.6 BY 10.43
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cTopic AS CHARACTER FORMAT "X(20)":U 
     LABEL "Topic" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 39 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cType AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Table", "T":U,
"Data Item", "D":U,
"Form", "F":U,
"Process", "P":U,
"Keyword", "K":U,
"Undefined", ""
     SIZE 16.4 BY 4.48
     FGCOLOR 1 .

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 54.8 BY 1.71.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.2 BY 4.91.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      DQHELP SCROLLING.

DEFINE QUERY TOPIC-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      DQHELP.HelpKey COLUMN-LABEL " Help Key" FORMAT "X(30)"
      ENTRY(INDEX("TDFPK", DQHELP.RecType) + 1, 
"Undefined,Table,Data Item,Form,Process,Keyword") COLUMN-LABEL " Record Type" FORMAT "X(10)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 48.6 BY 4.95
         BGCOLOR 15 FGCOLOR 1 .

DEFINE BROWSE TOPIC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TOPIC-BRW MAIN-FRAME _STRUCTURED
  QUERY TOPIC-BRW DISPLAY
      CODES.Code COLUMN-LABEL " Help Topic" FORMAT "X(30)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 34.8 BY 4.91
         BGCOLOR 8 FGCOLOR 9 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cTopic AT ROW 1.19 COL 6.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_Topic AT ROW 1.19 COL 6.4 COLON-ALIGNED NO-LABEL
     B_Add AT ROW 1.38 COL 56
     B_Edit AT ROW 1.38 COL 61.8
     B_Delete AT ROW 1.38 COL 67.6
     B_Save AT ROW 1.38 COL 91
     B_Print AT ROW 1.38 COL 98.2
     B_Done AT ROW 1.38 COL 104
     MAIN-BRW AT ROW 2.86 COL 2.2
     TOPIC-BRW AT ROW 2.91 COL 55.4
     cType AT ROW 3.24 COL 92.8 NO-LABEL
     cDesc AT ROW 8.05 COL 2.4 NO-LABEL
     RECT-146 AT ROW 3 COL 91
     RECT-145 AT ROW 1.14 COL 55.4
     SPACE(0.99) SKIP(16.00)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "DQ Application Help Utility".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-DQHELP B "?" ? ims DQHELP
      TABLE: T-DQHELP T "?" NO-UNDO ims DQHELP
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Done MAIN-FRAME */
/* BROWSE-TAB TOPIC-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Topic IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR EDITOR cDesc IN FRAME MAIN-FRAME
   1 2                                                                  */
ASSIGN 
       cDesc:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-cDesc:HANDLE
       cDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cTopic IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RADIO-SET cType IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE TOPIC-BRW IN FRAME MAIN-FRAME
   3                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.DQHELP"
     _Where[1]         = "ims.DQHELP.HelpKey = cHelpTopic"
     _FldNameList[1]   > ims.DQHELP.HelpKey
"HelpKey" " Help Key" "X(30)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"ENTRY(INDEX(""TDFPK"", DQHELP.RecType) + 1, 
""Undefined,Table,Data Item,Form,Process,Keyword"")" " Record Type" "X(10)" ? ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TOPIC-BRW
/* Query rebuild information for BROWSE TOPIC-BRW
     _TblList          = "ims.CODES"
     _Where[1]         = "ims.CODES.Tbl_Name = ""_HELP-TOPICS"""
     _FldNameList[1]   > ims.CODES.Code
"Code" " Help Topic" "X(30)" "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE TOPIC-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* DQ Application Help Utility */
DO:
   IF LL_Editing THEN DO WITH FRAME MAIN-FRAME.
      DISABLE cType B_Save.
      ENABLE {&LIST-3}.
      ASSIGN cDesc:READ-ONLY = yes
             LL_Editing = no.
      APPLY "ENTRY" TO MAIN-BRW.
   
END.
   ELSE DO:
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* DQ Application Help Utility */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN AddRecord.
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


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Editing THEN RETURN NO-APPLY. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN EditRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintTopic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Topic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Topic MAIN-FRAME
ON VALUE-CHANGED OF CB_Topic IN FRAME MAIN-FRAME
DO:
   ASSIGN CB_Topic.
   IF CB_Topic:SCREEN-VALUE = "" AND
      CB_Topic:SCREEN-VALUE = ? THEN RETURN.
   ASSIGN cTopic = CB_Topic:SCREEN-VALUE.
   DISPLAY cTopic WITH FRAME MAIN-FRAME.
   CB_Topic:MOVE-TO-BOTTOM().
   RUN SetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cTopic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cTopic MAIN-FRAME
ON HELP OF cTopic IN FRAME MAIN-FRAME /* Topic */
DO:
   
LC_Work = "".
   RUN help\Codes.w ("_HELP-TOPICS", no, INPUT-OUTPUT LC_Work).
   
ASSIGN cTopic:SCREEN-VALUE = LC_Work.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cTopic MAIN-FRAME
ON LEAVE OF cTopic IN FRAME MAIN-FRAME /* Topic */
DO:
   ASSIGN cTopic.
   IF TRIM(cTopic) = "" THEN RETURN "".
   IF INDEX(cTopic, "?") > 0 THEN RETURN NO-APPLY.
   ASSIGN cTopic = TRIM(cTopic)
          i = LOOKUP(cTopic, CB_Topic:LIST-ITEMS).
   IF i = 0 THEN DO:
      CB_Topic:ADD-LAST(cTopic).
   END.
   CB_Topic:MOVE-TO-BOTTOM().
   RUN SetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN APPLY "CHOOSE" TO B_Delete.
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
   IF AVAILABLE DQHELP THEN DO:
      ASSIGN cType = DQHELP.RecType
             cDesc = DQHELP.Description.
      DISPLAY {&LIST-1} WITH FRAME MAIN-FRAME.
      ENABLE B_Delete B_Edit B_Print WITH FRAME MAIN-FRAME.
      DISABLE B_Save WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      DISABLE B_Delete B_Edit B_Print B_Save WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Print_Topic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Print_Topic MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_Print_Topic /* Print Topic */
DO:
   DO WITH FRAME MAIN-FRAME:
      IF B_Print:SENSITIVE THEN APPLY "CHOOSE" TO B_Print.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TOPIC-BRW
&Scoped-define SELF-NAME TOPIC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TOPIC-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF TOPIC-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES THEN DO:
      ASSIGN cTopic = TRIM(CODES.Code)
             i = LOOKUP(cTopic, CB_Topic:LIST-ITEMS).
      IF i = 0 THEN DO:
         CB_Topic:ADD-LAST(cTopic).
      END.
      DISPLAY cTopic WITH FRAME MAIN-FRAME.
      CB_Topic:MOVE-TO-BOTTOM().
      RUN SetQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   CB_Topic:MOVE-TO-BOTTOM().
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF B_Done.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddRecord MAIN-FRAME 
PROCEDURE AddRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cTopic:SCREEN-VALUE = "" OR
      cTopic:SCREEN-VALUE = ?  THEN RETURN "ERROR".
   IF INDEX(cTopic, "*") > 0 THEN DO:
      MESSAGE "The Topic should not have a * character" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   CREATE DQHELP.
   ASSIGN DQHELP.HelpKey = cTopic
          DQHELP.RecType = ""
          DQHELP.Description = "".
   RUN SetQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteRecord MAIN-FRAME 
PROCEDURE DeleteRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT DQHELP EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE DQHELP THEN DO:
      DELETE DQHELP.
      RUN SetQuery.
   END.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditRecord MAIN-FRAME 
PROCEDURE EditRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cDesc:READ-ONLY = no
          LL_Editing = yes.
   ENABLE {&LIST-2} B_Save.
   DISABLE {&LIST-3}.
   APPLY "ENTRY" TO cDesc.
END.
RETURN "".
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
  DISPLAY cTopic CB_Topic cType cDesc 
      WITH FRAME MAIN-FRAME.
  ENABLE cTopic CB_Topic B_Add B_Done MAIN-BRW TOPIC-BRW cDesc 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintTopic MAIN-FRAME 
PROCEDURE PrintTopic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord MAIN-FRAME 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cType cDesc.
   IF cType = "" THEN DO:
      MESSAGE "Unknown Record Type is Not Acceptable!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND B-DQHELP WHERE B-DQHELP.HelpKey = DQHELP.HelpKey
                   AND B-DQHELP.RecType = cType NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-DQHELP AND
      AMBIGUOUS B-DQHELP THEN DO:
      MESSAGE "A [" cType "] Record Type Already Exists for:" DQHELP.HelpKey SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND CURRENT DQHELP EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE DQHELP THEN DO:
      ASSIGN DQHELP.RecType = cType
             DQHELP.Description = cDesc.
   END.
   DISABLE cType B_Save.
   ENABLE {&LIST-3}.
   ASSIGN cDesc:READ-ONLY = yes
          LL_Editing = no.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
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
   IF NOT GL_Develop THEN RETURN "ERROR".
   FIND CODES WHERE CODES.Tbl_Name = "_HELP-TOPICS"
                AND CODES.Code = cHelpTopic NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN RETURN "ERROR".
   ASSIGN cTopic = cHelpTopic
          CB_Topic:LIST-ITEMS = cHelpTopic + ",*".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetQuery MAIN-FRAME 
PROCEDURE SetQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
IF INDEX(cTopic, "*") > 0 THEN DO:
      ASSIGN i = INDEX(cTopic, "*")
             LC_Work = SUBSTR(cTopic,1, (i - 1)).
      OPEN QUERY MAIN-BRW
             FOR EACH DQHELP WHERE DQHELP.HelpKey BEGINS LC_Work NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH DQHELP WHERE DQHELP.HelpKey = cTopic NO-LOCK.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


