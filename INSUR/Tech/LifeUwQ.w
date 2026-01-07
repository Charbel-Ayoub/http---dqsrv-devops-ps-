&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\prod\tech\LifeUwQ.w
  Description: Group Member Coverages
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

&SCOPED-DEFINE MODULE-NAME      "LIFEUWQ"
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER P_Action AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_PolSerNo AS INT NO-UNDO.
DEF INPUT PARAMETER PC_Info  AS CHAR   NO-UNDO.
&ELSE
DEF VAR P_Action   AS CHAR   INIT "Edit"  NO-UNDO.
DEF VAR PL_Cancel  AS LOG                 NO-UNDO.
DEF VAR PI_PolSerNo AS INT  INIT 123121    NO-UNDO.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.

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
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ims.POLSDATA ims.SMAFIELD

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ims.SMAFIELD.EngLabel ~
ims.POLSDATA.FieldValue 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.POLSDATA ~
      WHERE POLSDATA.Pol_SerNo = PI_PolSerNo ~
 AND POLSDATA.SMA_No = 1 NO-LOCK, ~
      EACH ims.SMAFIELD WHERE SMAFIELD.FieldNo = POLSDATA.FieldNo NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.POLSDATA ~
      WHERE POLSDATA.Pol_SerNo = PI_PolSerNo ~
 AND POLSDATA.SMA_No = 1 NO-LOCK, ~
      EACH ims.SMAFIELD WHERE SMAFIELD.FieldNo = POLSDATA.FieldNo NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.POLSDATA ims.SMAFIELD
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.POLSDATA
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW ims.SMAFIELD


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS ims.POLSDATA.FieldValue 
&Scoped-define ENABLED-TABLES ims.POLSDATA
&Scoped-define FIRST-ENABLED-TABLE ims.POLSDATA
&Scoped-Define ENABLED-OBJECTS cInfo B_Help B_Done MAIN-BRW cQuestion 
&Scoped-Define DISPLAYED-FIELDS ims.POLSDATA.FieldValue 
&Scoped-define DISPLAYED-TABLES ims.POLSDATA
&Scoped-define FIRST-DISPLAYED-TABLE ims.POLSDATA
&Scoped-Define DISPLAYED-OBJECTS cInfo cQuestion 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 cQuestion ims.POLSDATA.FieldValue 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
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

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cInfo AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 64.2 BY 1.62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cQuestion AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL NO-BOX
     SIZE 44.8 BY 4
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ims.POLSDATA, 
      ims.SMAFIELD SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ims.SMAFIELD.EngLabel COLUMN-LABEL " Underwriting Item" FORMAT "X(40)":U
            WIDTH 44.6 COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15
      ims.POLSDATA.FieldValue COLUMN-LABEL " Value" FORMAT "X(20)":U
            WIDTH 33.6 LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 83.4 BY 6.71 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cInfo AT ROW 1.1 COL 1.8 NO-LABEL NO-TAB-STOP 
     B_Print AT ROW 1.29 COL 67
     B_Help AT ROW 1.29 COL 73
     B_Done AT ROW 1.29 COL 79
     MAIN-BRW AT ROW 2.81 COL 1.8
     cQuestion AT ROW 9.86 COL 2.8 HELP
          "Text to Assist User" NO-LABEL
     ims.POLSDATA.FieldValue AT ROW 9.86 COL 48.2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL NO-BOX
          SIZE 37 BY 4
          FGCOLOR 9 FONT 4
     RECT-145 AT ROW 1.1 COL 66.4
     SPACE(1.19) SKIP(11.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Personal Underwriting Items".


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
/* BROWSE-TAB MAIN-BRW B_Done MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "LIFEUWQ-MAIN".

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cInfo:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR EDITOR cQuestion IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       cQuestion:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR EDITOR ims.POLSDATA.FieldValue IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       ims.POLSDATA.FieldValue:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.POLSDATA,ims.SMAFIELD WHERE ims.POLSDATA  ..."
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "POLSDATA.Pol_SerNo = PI_PolSerNo
 AND POLSDATA.SMA_No = 1"
     _JoinCode[2]      = "SMAFIELD.FieldNo = POLSDATA.FieldNo"
     _FldNameList[1]   > ims.SMAFIELD.EngLabel
"SMAFIELD.EngLabel" " Underwriting Item" "X(40)" "character" 15 1 ? ? ? ? no "U/W Item" no no "44.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.POLSDATA.FieldValue
"POLSDATA.FieldValue" " Value" "X(20)" "character" ? ? ? 1 15 ? no "Answer" no no "33.6" yes no no "U" "" ""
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Personal Underwriting Items */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   .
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


&Scoped-define SELF-NAME B_Print
&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLSDATA THEN DO:
      ASSIGN cQuestion = SMAFIELD.EngLabel + chr(10) +
                         SMAFIELD.FieldAssist.
      DISPLAY {&List-1} WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE {&List-1} IN FRAME MAIN-FRAME.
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
  DISPLAY cInfo cQuestion 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE ims.POLSDATA THEN 
    DISPLAY ims.POLSDATA.FieldValue 
      WITH FRAME MAIN-FRAME.
  ENABLE cInfo B_Help B_Done MAIN-BRW cQuestion ims.POLSDATA.FieldValue 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   cInfo = PC_Info.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

