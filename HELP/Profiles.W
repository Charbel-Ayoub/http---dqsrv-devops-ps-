&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Codes.w
  Description:  Help on Codes Table (Single Selection)
   Parameters:  P_TABLE/INPUT    CHAR - Table Name
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    CODES

&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         CODES.Code
&SCOPED-DEFINE MAIN-DESC        CODES.Eng_short
&SCOPED-DEFINE WHERE-CLAUSE     WHERE CODES.tbl_name = "_bank-reconciliation"
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False
&SCOPED-DEFINE PRE-RUN          SetFrame

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.
    DEF VAR P_TABLE  AS CHAR INIT "WeekDays"   NO-UNDO.
    DEF VAR P_NEW    AS LOG  INIT True         NO-UNDO.
    DEF VAR P_RETURN AS CHAR                   NO-UNDO.
&ELSE
    {incl\sysvar.i}
    DEF INPUT  PARAMETER P_TABLE        AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_NEW          AS LOG  NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR i         AS INT         NO-UNDO.
DEF VAR LC_Dept   AS CHAR        NO-UNDO.
DEF VAR LC_String AS CHAR        NO-UNDO.
DEF VAR LC_Tokens AS CHAR        NO-UNDO.
DEF VAR LL_Edit   AS LOG         NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW CODES.Eng_Short CODES.Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = "_bank-reconciliation" NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = "_bank-reconciliation" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW CODES


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_LookFor ~
HELP-BRW 
&Scoped-Define DISPLAYED-OBJECTS Table-Name LC_LookFor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 Table-Name 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Edit DEFAULT 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Edit Selected Code"
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Add a New Code".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Code"
     BGCOLOR 8 .

DEFINE VARIABLE LC_LookFor AS CHARACTER FORMAT "X(256)":U 
     LABEL "&Search for" 
     VIEW-AS FILL-IN 
     SIZE 48 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE Table-Name AS CHARACTER FORMAT " X(70)":U 
     VIEW-AS FILL-IN 
     SIZE 40.2 BY 1.24
     BGCOLOR 1 FGCOLOR 14 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      CODES.Eng_Short FORMAT "X(40)":U
      CODES.Code FORMAT "X(20)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 65.4 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New User"
     B_Edit AT ROW 1.14 COL 7.2
     B_OK AT ROW 1.14 COL 12.8 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 18.6
     B_Help AT ROW 1.14 COL 65.8 HELP
          "Help"
     Table-Name AT ROW 1.19 COL 23 COLON-ALIGNED NO-LABEL
     LC_LookFor AT ROW 2.62 COL 1.4 HELP
          "Enter tokens to search for and press <Enter>" DEBLANK 
     HELP-BRW AT ROW 3.86 COL 4.2 HELP
          "Select One Item and press Return"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on System Codes"
         COLUMN             = 55.6
         ROW                = 6.52
         HEIGHT             = 14.62
         WIDTH              = 71.8
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = no.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW LC_LookFor HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON B_Edit IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN LC_LookFor IN FRAME HELP-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN Table-Name IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = ""_bank-reconciliation"""
     _FldNameList[1]   > ims.CODES.Eng_Short
"CODES.Eng_Short" ? "X(40)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Code
"CODES.Code" ? ? "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  {help\FH-Cancl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit HELP-WIN
ON CHOOSE OF B_Edit IN FRAME HELP-FRAME /* Edit */
DO:
   RUN \dqprog\util\AddCode.w (P_Table, "Edit", CODES.Code).
   HELP-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_NEW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NEW HELP-WIN
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* New Unit */
DO:
  /*DEF VAR LC_hdle AS HANDLE NO-UNDO. 
  Help-win:VISIBLE = NO.
  LC_hdle = help-win:HANDLE.
  RUN dev\vicky\bankprofile.w(LC_hdle).
  Help-win:VISIBLE = YES.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
  APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Deflt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE CODES THEN DO:
      ASSIGN B_Edit:SENSITIVE = GL_Develop OR (LL_Edit AND NOT CODES.Protected).
   END.
   ELSE DO:
      ASSIGN B_Edit:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_LookFor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LookFor HELP-WIN
ON END-ERROR OF LC_LookFor IN FRAME HELP-FRAME /* Search for */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LookFor HELP-WIN
ON LEAVE OF LC_LookFor IN FRAME HELP-FRAME /* Search for */
DO:

  Assign LC_WORK = LC_LookFor
         LC_LookFor.
 IF LC_lookfor = "" THEN DO:
    OPEN QUERY HELP-BRW FOR EACH CODES 
             WHERE codes.tbl_name = "_bank-reconciliation" NO-LOCK.
 END.
 ELSE DO:
      OPEN QUERY HELP-BRW FOR EACH CODES 
                 WHERE codes.tbl_name = "_bank-reconciliation" AND 
                       CODES.CODE = lc_lookfor  NO-LOCK.
      IF AVAILABLE CODES THEN DO:
         REPOSITION HELP-BRW TO RECID RECID(CODES).
         APPLY "ENTRY" TO HELP-BRW.
      END.
      ELSE DO:
        OPEN QUERY HELP-BRW FOR EACH CODES 
                 WHERE codes.tbl_name = "_bank-reconciliation" AND 
                       CODES.eng_short = lc_lookfor  NO-LOCK.
          IF AVAILABLE CODES THEN DO:
             REPOSITION HELP-BRW TO RECID RECID(CODES).
             APPLY "ENTRY" TO HELP-BRW.
          END.
          ELSE RETURN NO-APPLY.
      END.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LookFor HELP-WIN
ON RETURN OF LC_LookFor IN FRAME HELP-FRAME /* Search for */
DO:
  APPLY "LEAVE" TO SELF.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */

FIND TABLES WHERE TABLES.Tbl_Name = P_TABLE NO-LOCK NO-ERROR.
IF NOT AVAILABLE TABLES THEN RETURN "ERROR".
        
ASSIGN PARENT-RECID = RECID(TABLES)
       TABLE-NAME   = TABLES.Tbl_Desc
       LC_String    = "%" + P_TABLE + "%"
       LC_Tokens    = LC_String
       LL_NEW       = False               /* Disable Security in FH-MainB.i */
       LC_WORK      = "0,".               /* Security Vector */

IF P_NEW THEN
   SECURITY-CHECK:
   DO:
      IF GL_DEVELOP THEN DO:
            LC_WORK = "1,".
            LEAVE SECURITY-CHECK.
      END.
      IF TABLES.Modifiable THEN DO:
         IF GI_UserLevel < TABLES.User_Level OR
            NOT CAN-DO(TABLES.Users, GC_UserID)  THEN LEAVE SECURITY-CHECK.
                 
         IF NOT CAN-DO(TABLES.Units, GC_UserDept) THEN DO:
            /*** Does user have access Thru his UnitsList? ***/
            LC_WORK = "0".
            IF GC_UserUnits = "*" THEN 
               LC_WORK = "1,".
            ELSE IF GC_UserUnits <> "" THEN 
               CHECK-DEPTS:
               DO i = 1 TO NUM-ENTRIES(GC_UserUnits):
                  lc_Dept = ENTRY(i, GC_UserUnits).
                  IF CAN-DO(TABLES.Units, lc_Dept) THEN DO:
                     LC_WORK = "1,".
                     LEAVE CHECK-DEPTS.
                  END.
               END.
         END.
         ELSE 
            LC_WORK = "1,".
      END.
      ELSE
         LC_WORK = "0,".
   END.         
   ASSIGN LL_New  = (ENTRY(1,LC_Work) = "1")
          LL_Edit = (ENTRY(1,LC_Work) = "1").

{help\DFHMainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
  THEN DELETE WIDGET HELP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN  _DEFAULT-ENABLE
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
  DISPLAY Table-Name LC_LookFor 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_LookFor HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame HELP-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   ASSIGN B_NEW:SENSITIVE  = NO /* LL_New*/
          B_Edit:SENSITIVE = NO /*LL_Edit*/ .
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

