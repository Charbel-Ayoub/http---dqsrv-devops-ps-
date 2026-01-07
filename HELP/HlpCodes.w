&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Help-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-UNPAID NO-UNDO LIKE ims.UNPAID.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Help-Frame 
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

&SCOPED-DEFINE DB-TABLE         CODES
&SCOPED-DEFINE MAIN-KEY         CODES.CODE

/* ----------------------------------------- PARAMETERS DEFINITIONS ------------------------------*/

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         
    DEF VAR P_TblName    AS CHAR INIT "_ACC-EXEC"  NO-UNDO.            
    DEF VAR P_RETURN     AS CHAR INIT  ""   NO-UNDO.            
&ELSE
    {incl\sysvar.i}                                         
    DEF INPUT  PARAMETER P_TblName    AS CHAR.                  
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            
&ENDIF

DEF VAR AVAIL-RECID     AS RECID                    NO-UNDO.
DEF VAR LI_WORK      AS INT                      NO-UNDO.
DEF VAR LC_WORK      AS CHAR                     NO-UNDO.
DEF VAR LL_WORK      AS LOG                      NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Help-Frame
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ims.CODES

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ims.CODES.Code ims.CODES.Eng_Full ~
ims.CODES.Eng_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH ims.CODES ~
      WHERE CODES.Tbl_Name = cTblName NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH ims.CODES ~
      WHERE CODES.Tbl_Name = cTblName NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW ims.CODES
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW ims.CODES


/* Definitions for DIALOG-BOX Help-Frame                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS HELP-BRW B_OK B_Cancel SearchFor 
&Scoped-Define DISPLAYED-OBJECTS cMsg cTblName SearchFor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE cMsg AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 86.2 BY 1.52
     BGCOLOR 12 FGCOLOR 15 FONT 10 NO-UNDO.

DEFINE VARIABLE cTblName AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 37 BY .81
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE SearchFor AS CHARACTER FORMAT "X(30)":U 
     LABEL "Search For Name" 
     VIEW-AS FILL-IN 
     SIZE-PIXELS 204 BY 23 TOOLTIP "Enter AX Name Looking For"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 4 GRAPHIC-EDGE  NO-FILL 
     SIZE 92 BY 12.67.

DEFINE RECTANGLE TOOLBAR-RECT-5
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 1.57
     FGCOLOR 1 .

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      ims.CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW Help-Frame _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      ims.CODES.Code FORMAT "X(20)":U WIDTH 17.6
      ims.CODES.Eng_Full COLUMN-LABEL "N A M E" FORMAT "X(40)":U
            WIDTH 44.4
      ims.CODES.Eng_Short FORMAT "X(20)":U WIDTH 17.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 85.6 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Help-Frame
     HELP-BRW AT ROW 4.05 COL 6.4 HELP
          "Available Tables"
     B_OK AT ROW 1.14 COL 7.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 12.8
     cMsg AT ROW 16.57 COL 5.4 NO-LABEL
     cTblName AT ROW 1.24 COL 28.8 COLON-ALIGNED NO-LABEL
     SearchFor AT Y 35 X 139 COLON-ALIGNED HELP
          "Enter Customer Name Looking For" AUTO-RETURN 
     RECT-146 AT ROW 3.81 COL 3
     TOOLBAR-RECT-5 AT ROW 1.05 COL 3.6
     SPACE(75.99) SKIP(16.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-UNPAID T "?" NO-UNDO ims UNPAID
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Help-Frame
   NOT-VISIBLE EXP-POSITION Custom                                      */
/* BROWSE-TAB HELP-BRW 1 Help-Frame */
ASSIGN 
       FRAME Help-Frame:SCROLLABLE       = FALSE
       FRAME Help-Frame:ROW              = 1
       FRAME Help-Frame:COLUMN           = 1.

/* SETTINGS FOR EDITOR cMsg IN FRAME Help-Frame
   NO-ENABLE                                                            */
ASSIGN 
       cMsg:HIDDEN IN FRAME Help-Frame           = TRUE
       cMsg:READ-ONLY IN FRAME Help-Frame        = TRUE.

/* SETTINGS FOR FILL-IN cTblName IN FRAME Help-Frame
   NO-ENABLE                                                            */
ASSIGN 
       HELP-BRW:COLUMN-RESIZABLE IN FRAME Help-Frame       = TRUE
       HELP-BRW:COLUMN-MOVABLE IN FRAME Help-Frame         = TRUE.

/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME Help-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT-5 IN FRAME Help-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = cTblName"
     _FldNameList[1]   > ims.CODES.Code
"Code" ? ? "character" ? ? ? ? ? ? no ? no no "17.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"Eng_Full" "N A M E" ? "character" ? ? ? ? ? ? no ? no no "44.4" yes no no "U" "" ""
     _FldNameList[3]   > ims.CODES.Eng_Short
"ims.CODES.Eng_Short" ? ? "character" ? ? ? ? ? ? no ? no no "17.6" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Help-Frame
/* Query rebuild information for DIALOG-BOX Help-Frame
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Help-Frame */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Help-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Help-Frame Help-Frame
ON END-ERROR OF FRAME Help-Frame
DO:
  
    APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Help-Frame Help-Frame
ON WINDOW-CLOSE OF FRAME Help-Frame
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Help-Frame
ON CHOOSE OF B_Cancel IN FRAME Help-Frame /* Cancel */
DO:
  P_Return = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK Help-Frame
ON CHOOSE OF B_OK IN FRAME Help-Frame /* Select */
DO:

    P_Return = "".
    RUN RETURNVAR.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW Help-Frame
ON ENTRY OF HELP-BRW IN FRAME Help-Frame
DO:
 IF AVAILABLE ({&DB-TABLE}) THEN
       ASSIGN AVAIL-RECID = RECID({&DB-TABLE}).
  ELSE ASSIGN AVAIL-RECID = ?.
  APPLY "VALUE-CHANGED" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW Help-Frame
ON MOUSE-SELECT-DBLCLICK OF HELP-BRW IN FRAME Help-Frame
DO:
  APPLY "CHOOSE" TO B_OK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW Help-Frame
ON VALUE-CHANGED OF HELP-BRW IN FRAME Help-Frame
DO:
   IF NOT AVAILABLE ({&DB-TABLE}) THEN RETURN NO-APPLY.
   
   ASSIGN B_Ok:SENSITIVE       = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SearchFor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SearchFor Help-Frame
ON LEAVE OF SearchFor IN FRAME Help-Frame /* Search For Name */
OR RETURN OF SearchFor DO:

   IF SELF:SCREEN-VALUE NE "":U THEN DO:
     Assign  {&SELF-NAME}.
     RUN Execute-Query.
     SELF:SCREEN-VALUE = "":U.
  END.
End.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SearchFor Help-Frame
ON MOUSE-SELECT-DBLCLICK OF SearchFor IN FRAME Help-Frame /* Search For Name */
DO:
      CLOSE QUERY HELP-BRW.
      OPEN QUERY HELP-BRW 
           FOR EACH {&DB-TABLE}
               WHERE {&DB-TABLE}.Tbl_Name = cTblName
               NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Help-Frame 


/* ***************************  Main Block  *************************** */

RUN Pre-Form.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   RUN OpenQuery.
   WAIT-FOR CHOOSE OF B_Cancel
         OR CHOOSE OF B_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Help-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Help-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Help-Frame  _DEFAULT-ENABLE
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
  DISPLAY cMsg cTblName SearchFor 
      WITH FRAME Help-Frame.
  ENABLE HELP-BRW B_OK B_Cancel SearchFor 
      WITH FRAME Help-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Help-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Execute-Query Help-Frame 
PROCEDURE Execute-Query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   Hide cMsg In FRAME Help-Frame. 
   OPEN QUERY HELP-BRW 
        FOR EACH {&DB-TABLE}
            WHERE {&DB-TABLE}.Tbl_Name = cTblName
              AND {&DB-TABLE}.Eng_Full MATCHES SearchFor
            NO-LOCK.
    IF HELP-BRW:NUM-ITERATIONS  IN FRAME HELP-FRAME > 0 
    THEN DO:
         DISPLAY HELP-BRW WITH FRAME  HELP-FRAME.
         APPLY "ENTRY" TO HELP-BRW.
    END.
    ELSE DO:
         cMsg =  "No Names Match This Creteria > " + SearchFor.
         DISPLAY cMsg WITH FRAME HELP-Frame.
    END.

End.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Help-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME HELP-FRAME:
OPEN QUERY HELP-BRW 
           FOR EACH {&DB-TABLE}
               WHERE {&DB-TABLE}.Tbl_Name = cTblName
               NO-LOCK.
    
    IF AVAILABLE {&DB-TABLE} THEN DO:
       GET FIRST HELP-BRW.
       ASSIGN AVAIL-RECID = RECID({&DB-TABLE})
              B_OK:SENSITIVE = yes. 
       REPOSITION HELP-BRW TO RECID AVAIL-RECID.
    END.
    ELSE B_OK:SENSITIVE = no.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Pre-Form Help-Frame 
PROCEDURE Pre-Form :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
    ASSIGN cTblName = P_TblName.
    DISPLAY cTblName
       WITH FRAME HELP-FRAME .
    FIND Tables WHERE Tbl_Name = cTblName NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TABLES THEN DO:
       MESSAGE "Table " cTblName "not Defined" SKIP
               VIEW-AS ALERT-BOX.
       RETURN NO-APPLY.
    END.
    ASSIGN FRAME HELP-FRAME:Title = "Help On " + TABLES.Tbl_Desc +
                 FILL(" ",10) +  STRING(today,"99/99/9999")
           LL_WORK = B_OK:LOAD-MOUSE-POINTER("Glove")
           LL_WORK = B_Cancel:LOAD-MOUSE-POINTER("Glove")
           AVAIL-RECID = ?.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReturnVar Help-Frame 
PROCEDURE ReturnVar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR n       AS INT NO-UNDO.
DEF VAR i       AS INT NO-UNDO.
DEF VAR cVarChar AS CHAR NO-UNDO.

DO WITH FRAME HELP-FRAME:
   ASSIGN P_RETURN = ""
          n = HELP-BRW:NUM-SELECTED-ROWS.
   IF n > 0 THEN DO:
      DO i = 1 TO n:
         IF HELP-BRW:FETCH-SELECTED-ROW(i) THEN
            P_RETURN = P_RETURN + "," + {&MAIN-KEY}.
      END.
      P_RETURN = substr(P_RETURN,2).
   END. 
   ELSE DO:
     MESSAGE "No Selected Item! Browser Is Empty ................."
        VIEW-AS ALERT-BOX ERROR. 
     RETURN "ERROR".
   END.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE "RETURNED VALUE IS:" SKIP(1)
           "[" + P_RETURN + "]"
      VIEW-AS ALERT-BOX INFORMATION.
  &ENDIF
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

