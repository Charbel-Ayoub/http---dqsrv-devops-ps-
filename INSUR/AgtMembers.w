&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-AGTGRP NO-UNDO LIKE AGTGRP.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\AgtMembers.w
  Description: Agent Group Members
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "AGTMEMBER"
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER  P_AgtCode AS CHAR NO-UNDO.
&ELSE
DEF VAR P_AgtCode  AS CHAR                NO-UNDO.
FIND FIRST AGENTS WHERE AGENTS.AgtGroup = YES NO-LOCK NO-ERROR.
P_AgtCode = AGENTS.Agt_Code.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.
DEF VAR LL_CanEdit  AS LOG  NO-UNDO.
DEF VAR cAgtCode    AS CHAR NO-UNDO.
DEF VAR rRecID AS RECID NO-UNDO.

DEF STREAM R-STREAM.
DEF BUFFER BT-AGTGRP FOR T-AGTGRP.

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
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-AGTGRP

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-AGTGRP.MbrAgent ~
GetAgentName(T-AGTGRP.MbrAgent) T-AGTGRP.AgtShare 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-AGTGRP.AgtShare 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-AGTGRP
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-AGTGRP
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-AGTGRP NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-AGTGRP NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-AGTGRP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-AGTGRP


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cHdr B_Help B_Done MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS cHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetAgentName MAIN-FRAME 
FUNCTION GetAgentName RETURNS CHARACTER
  ( pAgent AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u.bmp":U
     IMAGE-DOWN FILE "icons/new_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/new_h.bmp":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u.bmp":U
     IMAGE-DOWN FILE "icons/del_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/del_h.bmp":U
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

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons/save_u.bmp":U
     IMAGE-DOWN FILE "icons/save_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/save_h.bmp":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cHdr AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 56.2 BY 2.95
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-AGTGRP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-AGTGRP.MbrAgent COLUMN-LABEL "Member" FORMAT "X(4)":U WIDTH 8
            COLUMN-FONT 8
      GetAgentName(T-AGTGRP.MbrAgent) COLUMN-LABEL " Agent Name" FORMAT "X(50)":U
            WIDTH 65.6 COLUMN-FONT 4
      T-AGTGRP.AgtShare FORMAT ">>9.99 %":U WIDTH 11.4 COLUMN-FGCOLOR 9 COLUMN-FONT 8
  ENABLE
      T-AGTGRP.AgtShare
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 91 BY 8.29
         FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cHdr AT ROW 1.14 COL 2.2 NO-LABEL
     B_Add AT ROW 1.38 COL 61.2
     B_Delete AT ROW 1.38 COL 67
     B_Save AT ROW 1.38 COL 74.6
     B_Help AT ROW 1.38 COL 81.2
     B_Done AT ROW 1.38 COL 87.2
     MAIN-BRW AT ROW 4.33 COL 1.6
     RECT-145 AT ROW 1.19 COL 60.4
     SPACE(0.59) SKIP(10.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Agent Members...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-AGTGRP T "?" NO-UNDO ims AGTGRP
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Done MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cHdr:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-AGTGRP"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _FldNameList[1]   > Temp-Tables.T-AGTGRP.MbrAgent
"T-AGTGRP.MbrAgent" "Member" ? "character" ? ? 8 ? ? ? no ? no no "8" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"GetAgentName(T-AGTGRP.MbrAgent)" " Agent Name" "X(50)" ? ? ? 4 ? ? ? no ? no no "65.6" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-AGTGRP.AgtShare
"T-AGTGRP.AgtShare" ? ? "decimal" ? 9 8 ? ? ? yes ? no no "11.4" yes no no "U" "" ""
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Agent Members... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN AddNewAgent.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DeleteAgent.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveData.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   T-AGTGRP.AgtShare:READ-ONLY IN BROWSE MAIN-BRW = NOT LL_CanEdit. 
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


&Scoped-define SELF-NAME T-AGTGRP.MbrAgent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-AGTGRP.MbrAgent MAIN-BRW _BROWSE-COLUMN MAIN-FRAME
ON ENTRY OF T-AGTGRP.MbrAgent IN BROWSE MAIN-BRW /* Member */
DO:
   ASSIGN LC_Work = T-AGTGRP.MbrAgent:SCREEN-VALUE IN BROWSE MAIN-BRW.
   FIND BT-AGTGRP WHERE BT-AGTGRP.Agt_Code = cAgtCode
                    AND BT-AGTGRP.MbrAgent = LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE BT-AGTGRP AND
      RECID(T-AGTGRP) <> RECID(BT-AGTGRP) THEN DO:
      MESSAGE "Agent:" LC_Work "Already Exists!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN T-AGTGRP.Agt_Code = cAgtCode
          T-AGTGRP.MbrAgent = LC_Work.
   MAIN-BRW:REFRESH() IN FRAME MAIN-FRAME.
   ASSIGN T-AGTGRP.MbrAgent:READ-ONLY IN BROWSE MAIN-BRW = YES
          T-AGTGRP.AgtShare:READ-ONLY IN BROWSE MAIN-BRW = NO.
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddNewAgent MAIN-FRAME 
PROCEDURE AddNewAgent :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN HELP\Agents.w (NO, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" THEN RETURN "ERROR".
   LC_Work = ENTRY(1, LC_Work).
   FIND BT-AGTGRP WHERE BT-AGTGRP.Agt_Code = cAgtCode
                    AND BT-AGTGRP.MbrAgent = LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE BT-AGTGRP THEN DO:
      MESSAGE "Agent:" LC_Work "Already Exists!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND AGENTS WHERE AGENTS.Agt_Code = LC_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE AGENTS THEN DO:
       MESSAGE "Could Not Find Agent:" LC_Work SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   IF AGENTS.AgtGroup THEN DO:
       MESSAGE "Agent:" LC_Work "is a Group of Agents, and" SKIP
               "an Agent Member Cannot be a Group of Agents!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   CREATE T-AGTGRP.
   ASSIGN T-AGTGRP.Agt_Code = cAgtCode
          T-AGTGRP.MbrAgent = LC_Work
          T-AGTGRP.AgtShare = 0
          rRecID = RECID(T-AGTGRP).
   OPEN QUERY MAIN-BRW FOR EACH T-AGTGRP.
   REPOSITION MAIN-BRW TO RECID rRecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
DO WITH FRAME MAIN-FRAME:
   IF SELF:PRIVATE-DATA = "NYD" THEN DO:
      MESSAGE "HELP IS NOT YET DEFINED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteAgent MAIN-FRAME 
PROCEDURE DeleteAgent :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    rRecID = ?.
    FIND FIRST BT-AGTGRP WHERE BT-AGTGRP.Agt_Code = cAgtCode
                           AND BT-AGTGRP.MbrAgent > T-AGTGRP.MbrAgent NO-LOCK NO-ERROR.
    IF NOT AVAILABLE BT-AGTGRP THEN DO:
       FIND LAST BT-AGTGRP WHERE BT-AGTGRP.Agt_Code = cAgtCode
                             AND BT-AGTGRP.MbrAgent < T-AGTGRP.MbrAgent NO-LOCK NO-ERROR.
       IF AVAILABLE BT-AGTGRP THEN DO:
          rRecid = RECID(BT-AGTGRP).
       END.
    END.
    ELSE DO:
       rRecid = RECID(BT-AGTGRP).
    END.
    FIND BT-AGTGRP WHERE BT-AGTGRP.Agt_Code = cAgtCode
                     AND BT-AGTGRP.MbrAgent = T-AGTGRP.MbrAgent NO-LOCK NO-ERROR.
    IF NOT AVAILABLE BT-AGTGRP THEN RETURN "ERROR".
    DELETE BT-AGTGRP.
    OPEN QUERY MAIN-BRW FOR EACH T-AGTGRP.
    IF rRecid <> ? THEN DO:
       REPOSITION MAIN-BRW TO RECID rRecID NO-ERROR.
    END.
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
  DISPLAY cHdr 
      WITH FRAME MAIN-FRAME.
  ENABLE cHdr B_Help B_Done MAIN-BRW 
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
    IF AVAILABLE T-AGTGRP THEN DO:
       ASSIGN B_Add:SENSITIVE = LL_CanEdit
              B_Save:SENSITIVE = LL_CanEdit
              B_Delete:SENSITIVE = LL_CanEdit.
    END.
    ELSE DO:
        ASSIGN B_Add:SENSITIVE = LL_CanEdit
               B_Save:SENSITIVE = NO
               B_Delete:SENSITIVE = NO.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveData MAIN-FRAME 
PROCEDURE SaveData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR nZero AS INT NO-UNDO.
DEF VAR cList AS CHAR NO-UNDO.
DEF VAR dTotal AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN nZero = 0  cList = "" dTotal = 0  LC_Work = "".
   FOR EACH BT-AGTGRP NO-LOCK:
       IF BT-AGTGRP.AgtShare = 0 THEN DO:
          ASSIGN nZero = nZero + 1
                 cList = cList + " " + BT-AGTGRP.MbrAgent.
       END.
       ELSE DO:
          dTotal = dTotal + BT-AGTGRP.AgtShare.
       END.
   END.
   IF dTotal <> 100 THEN DO:
      MESSAGE "ATTENTION!" SKIP(1)
              "Total Shares = " TRIM(STRING(dTotal, ">>>,>>9.99 %")) ", Must be 100%!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".                
   END.
   IF nZero > 0 THEN DO:
       LL_Work = NO.
       MESSAGE "ATTENTION!" SKIP(1)
               TRIM(STRING(nZero, ">>>,>>9")) +
                "Members Have a Zero Share and Will be Deleted!" SKIP(1)
               "Would you Like to Proceed?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN "ERROR".
   END.
   UPDATE-LOOP:
   DO TRANSACTION
      ON ERROR  UNDO UPDATE-LOOP, RETURN "ERROR"
      ON ENDKEY UNDO UPDATE-LOOP, RETURN "ERROR"
      ON QUIT   UNDO UPDATE-LOOP, RETURN "ERROR"
      ON STOP   UNDO UPDATE-LOOP, RETURN "ERROR":
      FOR EACH AGTGRP WHERE AGTGRP.Agt_Code = cAgtCode:
          DELETE AGTGRP.
      END.
      FOR EACH BT-AGTGRP WHERE BT-AGTGRP.Agt_Code = cAgtCode
                           AND BT-AGTGRP.AgtShare > 0 NO-LOCK:
          CREATE AGTGRP.
          BUFFER-COPY BT-AGTGRP
                   TO    AGTGRP.
      END.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cName AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "EDIT", OUTPUT LL_CanEdit).
   ASSIGN cAgtCode = P_AgtCode.
   RUN lib\GetAgent.p (cAgtCode, NO, OUTPUT cName).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   FOR EACH AGTGRP WHERE AGTGRP.Agt_Code = cAgtCode NO-LOCK:
       CREATE T-AGTGRP.
       BUFFER-COPY   AGTGRP
                TO T-AGTGRP.
   END.
   ASSIGN cHdr = " Agents Member of Group Agent: " + CHR(10) +
                 " " + P_AgtCode + " - " + cName
          T-AGTGRP.AgtShare:READ-ONLY IN BROWSE MAIN-BRW = YES.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetAgentName MAIN-FRAME 
FUNCTION GetAgentName RETURNS CHARACTER
  ( pAgent AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR cAgtName AS CHAR NO-UNDO.
IF pAgent = "" THEN DO:
   cAgtName = "<-- Please Enter Member Agent Code".
END.
ELSE DO:
   IF pAgent = P_AgtCode THEN DO:
      cAgtName = "Cannot be the Agent Group itself!".
   END.
   ELSE DO:
      RUN lib\GetAgent.p (pAgent, NO, OUTPUT cAgtName).
   END.
END.
  RETURN cAgtName.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

