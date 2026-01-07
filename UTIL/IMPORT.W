&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  util\import.w
      PURPOSE:  IMPORT Tables
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 1st, 1995
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           IMPORT
&SCOPED-DEFINE MAIN-TABLE       _file

{incl\TM-Init.i}

DEF VAR LC_Include AS CHAR NO-UNDO.
DEF VAR LC_Open    AS CHAR NO-UNDO.
DEF VAR LC_Close   AS CHAR NO-UNDO.

DEF STREAM InclTable.

ASSIGN CRLF     = CHR(13) + CHR(10)
       LC_Open  = chr(123)
       LC_Close = chr(125)
       LC_Include = "import\table.i".

DEFINE QUERY MAIN-BRW FOR _file. 

DEFINE BROWSE MAIN-BRW QUERY MAIN-BRW NO-LOCK DISPLAY 
      _file._file-Name  COLUMN-LABEL "Table" FORMAT "X(30)"
      _file._File-Label COLUMN-LABEL "Description" FORMAT "X(66)"
    WITH SEPARATORS SIZE 101.6 BY 11.38
         BGCOLOR 15 FGCOLOR 9 FONT 8.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Import B_Export B_HELP Btn_Done 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U NO-FOCUS
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Quit"
     BGCOLOR 8 .

DEFINE BUTTON B_Export 
     LABEL "E&xport":L 
     SIZE 11.4 BY 1.24
     FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U NO-FOCUS
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Help".

DEFINE BUTTON B_Import 
     LABEL "&Import":L 
     SIZE 11.4 BY 1.24
     FONT 4.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.6 BY 1.86.

DEFINE BUTTON Btn_Cancel DEFAULT 
     LABEL "Cancel":L 
     SIZE 16.8 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 16.8 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Files 
     IMAGE-UP FILE "icons/bfile3-u":U
     IMAGE-DOWN FILE "icons/bfile3-d":U
     IMAGE-INSENSITIVE FILE "icons/bfile3-h":U NO-FOCUS
     LABEL "Files...":L 
     SIZE 8.4 BY 2.19 TOOLTIP "Browse...".

DEFINE VARIABLE LC_Filename AS CHARACTER FORMAT "X(256)":U 
     LABEL "Source" 
     VIEW-AS FILL-IN 
     SIZE 74 BY 1.05
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IMPORT AS CHARACTER FORMAT "X(256)":U 
     LABEL "IMPORT" 
     VIEW-AS FILL-IN 
     SIZE 83.4 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Table AS CHARACTER FORMAT "X(256)":U 
     LABEL "Table" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 33.4 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LL_Test AS LOGICAL INITIAL yes 
     LABEL "&Test Import":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_Table AT ROW 1.19 COL 10.4 COLON-ALIGNED
     B_Files AT ROW 1.62 COL 89 HELP
          "Choose File"
     LC_Filename AT ROW 2.43 COL 10.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_Test AT ROW 3.67 COL 12.4
     LC_IMPORT AT ROW 4.91 COL 10.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 16.81 COL 33.2
     Btn_Cancel AT ROW 16.81 COL 59.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 106.4 BY 18.57
         FONT 8
         TITLE "Import Utility":L
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.

DEFINE FRAME MAIN-FRAME
     B_Import AT ROW 1.62 COL 4 HELP
          "Import Table from (.d) file"
     B_Export AT ROW 1.62 COL 16.6 HELP
          "Export  Table to (.d) file"
     B_HELP AT ROW 1.62 COL 91.4 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 97 HELP
          "Exit this Process"
     TOOLBAR-RECT AT ROW 1.29 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 106.4 BY 18.57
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
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Data Quest IMPORT / EXPORT Utilities"
         COLUMN             = 22.6
         ROW                = 3.67
         HEIGHT             = 18.57
         WIDTH              = 106.4
         MAX-HEIGHT         = 18.57
         MAX-WIDTH          = 106.4
         VIRTUAL-HEIGHT     = 18.57
         VIRTUAL-WIDTH      = 106.4
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "IMPORT-UTILITY".

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN LC_Table IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-WIN
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
   HIDE FRAME MAIN-UPDATE-FRAME.
   VIEW FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-WIN
ON CHOOSE OF Btn_OK IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   ASSIGN LC_Filename LC_IMPORT LL_Test.
   OUTPUT STREAM incltable TO VALUE(LC_Include).
   PUT STREAM incltable UNFORMATTED
          LC_Open + "incl\import.i " + LC_FileName + " " +  
                              LC_TABLE    + " " + 
                              LC_IMPORT   + " " + 
                             (IF LL_TEST THEN "yes" ELSE "no") + LC_Close.
   OUTPUT STREAM incltable CLOSE.
   IF SEARCH("import\imp-util.r") <> ? THEN DO:
      OS-DELETE "import\imp-util.r".
   END.
   
   RUN import\imp-util.p.
   
   HIDE FRAME MAIN-UPDATE-FRAME.
   VIEW FRAME MAIN-FRAME.
   APPLY "ENTRY" TO FRAME MAIN-FRAME.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Files
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Files MAIN-WIN
ON CHOOSE OF B_Files IN FRAME MAIN-UPDATE-FRAME /* Files... */
DO:
   DEF VAR FileName   AS CHAR       NO-UNDO.
   DEF VAR DirName    AS CHAR       NO-UNDO.
   DEF VAR OK_Pressed AS LOG        NO-UNDO.
   DEF VAR i          AS INT        NO-UNDO.

   FileName = LC_FileName.
   IF FileName = ""
      THEN ASSIGN DirName  = "import\data\"
                  FileName = "import\data\*.d".
      ELSE ASSIGN DirName  = "import\data\"
                  FileName = FileName.
   
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Choose File to Import"
                 FILTERS "Data Files (*.d)"  "*.d"
                 INITIAL-FILTER 1
                 INITIAL-DIR DirName
                 DEFAULT-EXTENSION "*.d"
                 MUST-EXIST
                 USE-FILENAME
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF OK_Pressed THEN DO:
      ASSIGN LC_FileName = FileName.
      DISPLAY LC_FileName
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
   APPLY "ENTRY" TO LC_FileName IN FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Import
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Import MAIN-WIN
ON CHOOSE OF B_Import IN FRAME MAIN-FRAME /* Import */
DO:
 DO WITH FRAME MAIN-UPDATE-FRAME:
   Assign LC_Table    = _file._file-Name
          LC_FileName = "import\data\" + TRIM(SUBSTR(LC_Table,1,8)) + ".d".
          LC_IMPORT   = LC_Table.
   HIDE FRAME MAIN-FRAME.
   VIEW FRAME MAIN-UPDATE-FRAME.
   DISPLAY LC_Filename LC_IMPORT LC_Table LL_Test.
   ENABLE Btn_Cancel Btn_OK LC_Filename LC_IMPORT LL_Test.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */

ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       LC_WORK = (IF GC_STACK = "" THEN string(0)
                  ELSE (substr(ENTRY(2,ENTRY(NUM-ENTRIES(GC_STACK), GC_STACK),":"),4))
                 )
       THIS-PROCEDURE:PRIVATE-DATA   = "{&MODULE}" + 
                                       ":TP-" + string(THIS-PROCEDURE) +
                                       ":CW-" + string(CURRENT-WINDOW) +
                                       ":PP-" + LC_WORK.
/* The CLOSE event can be used from inside or outside the procedure to
   terminate it.                                                        */

ON CLOSE OF THIS-PROCEDURE
DO:
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
   Assign LI_WORK = LOOKUP(THIS-PROCEDURE:PRIVATE-DATA, GC_STACK)
          ENTRY(LI_WORK, GC_STACK) = "*"
          GC_STACK = REPLACE(GC_STACK, ",*,", ",")
          GC_STACK = REPLACE(GC_STACK, ",*", "")
          GC_STACK = REPLACE(GC_STACK, "*,", "")
          GC_STACK = REPLACE(GC_STACK, "*", "").
  &ENDIF
  RUN disable_UI.
END.

/* These events will close the window and terminate the procedure.
   NOTE: a) Yhis will override any user-defined triggers previously
            defined on the window.
         b) The IF FRAME... statement was added to prevent WINDOW-CLOSE 
            if any CHILD FRAME is ACTIVE                                */

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN
     APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN DO:
     APPLY "CLOSE":U TO THIS-PROCEDURE.
     RETURN NO-APPLY.
  END.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.
   NOTE: handle ERROR and END-KEY so cleanup code will always fire.     */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   Assign GC_STACK   = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                       THIS-PROCEDURE:PRIVATE-DATA.
   RUN enable_UI.
   DISPLAY MAIN-BRW AT ROW 3.5 COL 2.4 
           HELP "Select Table to IMPORT"
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
         
   OPEN QUERY MAIN-BRW FOR EACH _file
        WHERE NOT (_file._File-Name BEGINS "_") NO-LOCK.
   ENABLE MAIN-BRW WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      GET FIRST MAIN-BRW.
      REPOSITION MAIN-BRW TO RECID RECID({&MAIN-TABLE}).
   END.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* EOF incl\TM-MainB.i *************************************************/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
  ENABLE B_Import B_Export B_HELP Btn_Done 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Table LC_Filename LL_Test LC_IMPORT 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Files LC_Filename LL_Test LC_IMPORT Btn_OK Btn_Cancel 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


