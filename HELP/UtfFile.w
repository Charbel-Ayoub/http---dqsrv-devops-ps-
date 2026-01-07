&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\accdest.w
  Description:  Help on A/c Destinations
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  August 8, 1996
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    XXX
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    lib\NotYet.p
&SCOPED-DEFINE MAIN-TABLE       T-OSDIR
&SCOPED-DEFINE MAIN-KEY         T-OSDIR.AbsName
&SCOPED-DEFINE MAIN-DESC        ""
&SCOPED-DEFINE WHERE-CLAUSE     
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT True  NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF var cFileBase   AS CHAR FORMAT "X(40)" NO-UNDO.
DEF var cFileName   AS CHAR FORMAT "X(40)" NO-UNDO.
DEF var cType       AS CHAR FORMAT "X(1)" NO-UNDO.
DEF var cDir        AS CHAR NO-UNDO.
DEF VAR LC_FilesLoc AS CHAR NO-UNDO.

DEF TEMP-TABLE T-OSDIR NO-UNDO
    field BaseName   AS CHAR LABEL "File Name" FORMAT "X(30)"
    field AbsName    AS CHAR LABEL "Absolute Name" FORMAT "X(120)"
    field Type       AS CHAR LABEL "Type" FORMAT "X(1)"
    INDEX T-OSDIR Type BaseName.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-OSDIR

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW T-OSDIR.BaseName   
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-OSDIR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW T-OSDIR
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW T-OSDIR


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW ~
LC_Contents 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LC_Contents 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header 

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
     LABEL "New File":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Contents AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 98.2 BY 13
     BGCOLOR 15 FGCOLOR 9 FONT 3 NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL " User-Defined Text File" 
     VIEW-AS FILL-IN 
     SIZE 34 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      T-OSDIR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _FREEFORM
  QUERY HELP-BRW NO-LOCK DISPLAY
      T-OSDIR.BaseName COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 34.6 BY 13
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 12.8
     B_Help AT ROW 1.14 COL 129.8 HELP
          "Help"
     LC_Header AT ROW 1.19 COL 52.2 COLON-ALIGNED NO-LABEL
     HELP-BRW AT ROW 2.71 COL 2.2 HELP
          "Select Accounting Destination"
     LC_Contents AT ROW 2.71 COL 37.2 NO-LABEL
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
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
         TITLE              = "Help on User-Defined Text Files"
         COLUMN             = 18.4
         ROW                = 4.19
         HEIGHT             = 15.38
         WIDTH              = 135.6
         MAX-HEIGHT         = 17.95
         MAX-WIDTH          = 135.6
         VIRTUAL-HEIGHT     = 17.95
         VIRTUAL-WIDTH      = 135.6
         RESIZE             = yes
         SCROLL-BARS        = no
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
/* BROWSE-TAB HELP-BRW LC_Header HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

ASSIGN 
       LC_Contents:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-OSDIR NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  {help\FH-Cancl.i}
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


&Scoped-define SELF-NAME B_NEW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NEW HELP-WIN
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* New File */
DO:
  {help\FH-New.i}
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
  IF AVAILABLE T-OSDIR THEN DO:
     IF T-OSDIR.Type = "D" THEN DO:
        IF T-OSDIR.AbsName = LC_FilesLoc + ".." THEN DO:
           MESSAGE "You may Not Select files above this Structure!" SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
           RETURN NO-APPLY.
        END.
        ASSIGN cDir = T-OSDIR.AbsName.
        RUN GetFiles.
        OPEN QUERY HELP-BRW FOR EACH T-OSDIR.
        APPLY "ENTRY" TO HELP-BRW.
        APPLY "VALUE-CHANGED" TO HELP-BRW.
        RETURN NO-APPLY.
     END.
  END.
  {help\FH-Deflt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE T-OSDIR THEN DO:
      CASE T-OSDIR.Type:
           WHEN "F" THEN DO:
              ASSIGN LL_Work = LC_Contents:READ-FILE(T-OSDIR.AbsName) NO-ERROR.
              ASSIGN LC_Contents
                     HELP-BRW:TOOLTIP = "Press [Enter] to Select File"
                     B_OK:TOOLTIP = "Select File Name".
              IF NOT LL_Work THEN DO:
                 LC_Contents = "File is too large to display...".
              END.
              DISPLAY LC_Contents WITH FRAME HELP-FRAME.
            END.
           WHEN "D" THEN DO:
              ASSIGN HELP-BRW:TOOLTIP = "Press [Enter] to Expand Directory"
                     B_OK:TOOLTIP = "Expand Directory".
              HIDE LC_Contents IN FRAME HELP-FRAME.
            END.
           OTHERWISE DO:
              ASSIGN HELP-BRW:TOOLTIP = ""
                     B_OK:TOOLTIP = "".
              HIDE LC_Contents IN FRAME HELP-FRAME.
            END.
      END CASE.
   END.
   ELSE DO:
      ASSIGN HELP-BRW:TOOLTIP = ""
             B_OK:TOOLTIP = "".
      HIDE LC_Contents IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_FilesLoc).
  ASSIGN LC_FilesLoc = LC_FilesLoc + "\Insur\UserText\".
         cDir        = LC_FilesLoc.
RUN GetFiles.

{help\DFHMainB.i}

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
  DISPLAY LC_Header LC_Contents 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW LC_Contents 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFiles HELP-WIN 
PROCEDURE GetFiles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
   FOR EACH T-OSDIR:
       DELETE T-OSDIR.
   END.
   INPUT FROM OS-DIR (cDir) NO-ECHO.
   REPEAT WITH FRAME XXXS:
      CREATE T-OSDIR.
      IMPORT T-OSDIR.
   END.
   INPUT CLOSE.
   FOR EACH T-OSDIR WHERE T-OSDIR.Type = "D":
       IF T-OSDIR.BaseName = "." THEN
          DELETE T-OSDIR.
       ELSE DO:
          IF T-OSDIR.BaseName <> ".." THEN
             T-OSDIR.BaseName = LC(T-OSDIR.BaseName).
       END.
   END.
   FOR EACH T-OSDIR WHERE T-OSDIR.BaseName = "":
          DELETE T-OSDIR.
   END.
   FOR EACH T-OSDIR WHERE T-OSDIR.Type = "F":
       IF T-OSDIR.BaseName = "." OR
          T-OSDIR.BaseName = ""  OR
          INDEX(T-OSDIR.BaseName, ".UTF") = 0 THEN
          DELETE T-OSDIR.
       ELSE DO:
          T-OSDIR.BaseName = REPLACE(T-OSDIR.BaseName,".UTF","").
       END.
   END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


