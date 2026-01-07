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

&SCOPED-DEFINE CALLED-MODULE    ALPDPND
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    HELP\alp-DEPEND.w
&SCOPED-DEFINE MAIN-TABLE       ALPDPND
&SCOPED-DEFINE MAIN-KEY         string(ALPDPND.dp_seq)
&SCOPED-DEFINE MAIN-DESC        REPLACE(ALPDPND.Dp_Name,","," ")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE ALPDPND.Pol_SerNo = P_polserno
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False
&SCOPED-DEFINE PRE-RUN          SetFrame

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.
    DEF VAR P_polserno AS INT INIT 364400        NO-UNDO.
    DEF VAR P_NEW      AS LOG INIT TRUE          NO-UNDO.
    DEF VAR P_RETURN   AS CHAR                   NO-UNDO.
&ELSE
    {incl\sysvar.i}
    DEF INPUT PARAMETER  P_polserno     AS INT  NO-UNDO.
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
&Scoped-define INTERNAL-TABLES ALPDPND

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ALPDPND.Dp_seq ALPDPND.Dp_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH ALPDPND ~
      WHERE ALPDPND.Pol_SerNo = P_polserno NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH ALPDPND ~
      WHERE ALPDPND.Pol_SerNo = P_polserno NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW ALPDPND
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW ALPDPND


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_OK B_Cancel B_Help B_NEW HELP-BRW 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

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

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      ALPDPND SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      ALPDPND.Dp_seq COLUMN-LABEL "Sequence" FORMAT ">>9":U WIDTH 11.6
      ALPDPND.Dp_Name COLUMN-LABEL "Dependent Name" FORMAT "X(15)":U
            WIDTH 32.4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 49.8 BY 8.33
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_OK AT ROW 1.29 COL 2.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.29 COL 8
     B_Help AT ROW 1.29 COL 13.8 HELP
          "Help"
     B_NEW AT ROW 1.43 COL 35 HELP
          "Add a New User"
     B_Edit AT ROW 1.48 COL 29
     HELP-BRW AT ROW 2.9 COL 1.4 HELP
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
         TITLE              = "Dependent"
         COLUMN             = 50.4
         ROW                = 8.1
         HEIGHT             = 10.76
         WIDTH              = 51.8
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
/* BROWSE-TAB HELP-BRW B_Edit HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON B_Edit IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Edit:HIDDEN IN FRAME HELP-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

ASSIGN 
       B_NEW:HIDDEN IN FRAME HELP-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.ALPDPND"
     _Options          = "NO-LOCK"
     _Where[1]         = "ALPDPND.Pol_SerNo = P_polserno"
     _FldNameList[1]   > ims.ALPDPND.Dp_seq
"Dp_seq" "Sequence" ? "integer" ? ? ? ? ? ? no ? no no "11.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.ALPDPND.Dp_Name
"Dp_Name" "Dependent Name" ? "character" ? ? ? ? ? ? no ? no no "32.4" yes no no "U" "" ""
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
   /*RUN \dqprog\util\AddCode.w (P_Table, "Edit", CODES.Code).*/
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
  /* RUN \dqprog\util\AddCode.w (P_Table, "Add", CODES.Code).*/
   HELP-BRW:REFRESH().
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


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
/*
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
          LL_Edit = (ENTRY(1,LC_Work) = "1").*/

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
  ENABLE B_OK B_Cancel B_Help B_NEW HELP-BRW 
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
  /* ASSIGN B_NEW:SENSITIVE  = LL_New
          B_Edit:SENSITIVE = LL_Edit.*/
    ASSIGN B_NEW:HIDDEN IN FRAME HELP-FRAME = TRUE.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

