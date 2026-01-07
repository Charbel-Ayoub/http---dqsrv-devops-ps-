&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER X_CODES FOR CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Br_Code.w
  Description:  Help on Br_Code (Single Selection)
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    BRANCH
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    root\branch.w
&SCOPED-DEFINE MAIN-TABLE       DEPLOC
&SCOPED-DEFINE MAIN-KEY         STRING(DEPLOC.Art_Seq,"999")
&SCOPED-DEFINE MAIN-DESC        STRING(DEPLOC.Art_LocCod,"99") + "," + STRING(X_CODES.Code,"99")
&SCOPED-DEFINE WHERE-CLAUSE     WHERE DEPLOC.Art_Status = "1" AND DEPLOC.Article_No = Li_Article AND DEPLoc.Art_Qty > 0 NO-LOCK, ~
                                      EACH CODES WHERE CODES.Tbl_Name = "DEPLOC" AND CODES.CODE = STRING(DEPLOC.Art_LocCod,"99"), ~
EACH X_CODES WHERE X_CODES.Tbl_Name = "DEPDiv" AND X_CODES.Code = STRING(DEPLoc.Art_DivCod,"99")
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False
/* &SCOPED-DEFINE NO-FIND-KEY      yes */

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW      AS LOG  INIT True  NO-UNDO.            /* DNC */
    DEF VAR Li_Article AS INT  INIT 2     NO-UNDO.
    DEF VAR P_RETURN   AS CHAR INIT "123" NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW          AS LOG.                   /* DNC */
    DEF INPUT  PARAMETER Li_Article     AS INT NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR .            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_Action AS CHAR NO-UNDO.
DEF VAR CHOICE    AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES DEPLoc CODES X_CODES

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW DEPLoc.Art_Seq CODES.Eng_Full ~
X_CODES.Eng_Full DEPLoc.Art_InDate DEPLoc.Art_Qty 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH DEPLoc ~
      WHERE DEPLoc.Art_Status = "1" ~
 AND DEPLoc.Article_No = Li_Article  ~
 AND DEPLoc.Art_Qty >= 0 NO-LOCK, ~
      EACH CODES WHERE CODES.Code = STRING(DEPLoc.Art_LocCod,"99") ~
      AND CODES.Tbl_Name = "DEPLOC" NO-LOCK, ~
      EACH X_CODES WHERE X_CODES.Code = STRING(DEPLoc.Art_DivCod,"99") ~
      AND X_CODES.Tbl_Name = "DEPDiv" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW DEPLoc CODES X_CODES
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW DEPLoc


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Edit B_NEW B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-4 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 FILL-IN-4 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     LABEL "Edit" 
     SIZE 6.2 BY 1.38.

DEFINE BUTTON Btn_View 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     LABEL "View" 
     SIZE 6.2 BY 1.33.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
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
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE FILL-IN-4 AS CHARACTER FORMAT "X(256)":U INITIAL " Sequences" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.4 BY 1.24
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      DEPLoc, 
      CODES, 
      X_CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      DEPLoc.Art_Seq COLUMN-LABEL "Art Seq"
      CODES.Eng_Full COLUMN-LABEL "Location" FORMAT "X(20)"
      X_CODES.Eng_Full COLUMN-LABEL "Division" FORMAT "X(20)"
      DEPLoc.Art_InDate COLUMN-LABEL "InDate"
      DEPLoc.Art_Qty COLUMN-LABEL "Qty" FORMAT ">>>,>>9"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 73.6 BY 10.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     Btn_Edit AT ROW 1.1 COL 7
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New User"
     Btn_View AT ROW 1.14 COL 13
     FILL-IN-4 AT ROW 1.19 COL 27.2 COLON-ALIGNED NO-LABEL
     B_OK AT ROW 1.19 COL 58.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 63.8
     B_Help AT ROW 1.19 COL 69.4 HELP
          "Help"
     HELP-BRW AT ROW 2.67 COL 1.8 HELP
          "Available Branches"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: X_CODES B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on Sequences"
         COLUMN             = 27.8
         ROW                = 7.05
         HEIGHT             = 12.95
         WIDTH              = 75.8
         MAX-HEIGHT         = 25.29
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 25.29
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW B_Help HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Btn_View IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN FILL-IN-4 IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.DEPLoc,ims.CODES WHERE ims.DEPLoc ...,ims.X_CODES WHERE ims.DEPLoc ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "DEPLoc.Art_Status = ""1""
 AND DEPLoc.Article_No = Li_Article 
 AND DEPLoc.Art_Qty >= 0"
     _JoinCode[2]      = "CODES.Code = STRING(DEPLoc.Art_LocCod,""99"")"
     _Where[2]         = "CODES.Tbl_Name = ""DEPLOC"""
     _JoinCode[3]      = "X_CODES.Code = STRING(DEPLoc.Art_DivCod,""99"")"
     _Where[3]         = "X_CODES.Tbl_Name = ""DEPDiv"""
     _FldNameList[1]   > ims.DEPLoc.Art_Seq
"DEPLoc.Art_Seq" "Art Seq" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Location" "X(20)" "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > Temp-Tables.X_CODES.Eng_Full
"X_CODES.Eng_Full" "Division" "X(20)" "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.DEPLoc.Art_InDate
"DEPLoc.Art_InDate" "InDate" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.DEPLoc.Art_Qty
"DEPLoc.Art_Qty" "Qty" ">>>,>>9" "integer" ? ? ? ? ? ? no ?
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


&Scoped-define SELF-NAME Btn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Edit HELP-WIN
ON CHOOSE OF Btn_Edit IN FRAME HELP-FRAME /* Edit */
DO:
/*  ASSIGN LC_Action = "EDIT".
 * 
 * RUN Dev\Cosette\Deprec\AddDiv1.w(LC_ACTION,DEPDIV.Art_LocCod,DEPDIV.Art_DivCod).
 * 
 *    OPEN QUERY HELP-BRW
 *       FOR EACH DEPDIV WHERE DEPDIV.Art_LocCod = P_LOC NO-LOCK.
 *    DISPLAY HELP-BRW
 *       WITH FRAME Help-Frame.
 * 
 *    APPLY "ENTRY" TO HELP-BRW.
 *    APPLY "VALUE-CHANGED" TO HELP-BRW.  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_View HELP-WIN
ON CHOOSE OF Btn_View IN FRAME HELP-FRAME /* View */
DO:
  ASSIGN LC_ACTION = "View".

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


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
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
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
{help\FH-MainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN _DEFAULT-ENABLE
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
  DISPLAY FILL-IN-4 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE Btn_Edit B_NEW B_OK B_Cancel B_Help HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


