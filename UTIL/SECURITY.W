&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  util\Security.w
  Description:  User Security Access
   Parameters:  Input        <none>
                Output       <none>
       Author:  N.Salloum
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

&SCOPED-DEFINE DIR              

&SCOPED-DEFINE MODULE           SECURITY
&SCOPED-DEFINE MAIN-TABLE       MODULES
&SCOPED-DEFINE MAIN-KEY         MODULES.Module
&SCOPED-DEFINE MAIN-LOG         MODULES.Module
&SCOPED-DEFINE MAIN-WHERE       WHERE MODULES.Module_Status = 2
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MKL              
&SCOPED-DEFINE M-DESC           MODULES.Module_Desc
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
/*&SCOPED-DEFINE M-ANXT-P       used for Add button   */
&SCOPED-DEFINE M-NXT-P          MODULES.Module_Desc
&SCOPED-DEFINE M-DEL-MSG        "Module: " + {&MAIN-KEY} SKIP(1) ~
    "Note: All of its Related Records will be Deleted too!" SKIP(1)~
    "Proceed with DELETE"
&SCOPED-DEFINE NO-ADD-CODE      yes
&SCOPED-DEFINE NO-EDIT-CODE     yes
&SCOPED-DEFINE NO-DELETE-CODE   yes
&SCOPED-DEFINE NO-VIEW-CODE     yes

/* DQ-CHANGE - The MAIN-VALIDATE is an include file for TABLE Validation
   on OK Button, UNCOMMENT and use if REQUIRED...
&SCOPED-DEFINE MAIN-VALIDATE    
*/

/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR ACCESS-RECID AS RECID   NO-UNDO.
DEF VAR LC_BUFUsers  AS CHAR    NO-UNDO.
DEF VAR LC_BUFUnits  AS CHAR    NO-UNDO.
DEF VAR LI_BUFLevel  AS INT     NO-UNDO.
DEF VAR LL_BUFLog    AS LOG     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACCESS MODULES

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW ~
ACCESS.Button_Desc +  IF (ACCESS.HideSecurity) THEN (" (H)") ELSE ("") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH ACCESS ~
      WHERE ACCESS.Module = MODULES.Module ~
 AND ACCESS.HideSecurity = FALSE NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH ACCESS ~
      WHERE ACCESS.Module = MODULES.Module ~
 AND ACCESS.HideSecurity = FALSE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW ACCESS
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW ACCESS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW SUBSTRING (MODULES.SysModule,2) ~
MODULES.Module_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH MODULES ~
      WHERE MODULES.Module_Status = 2 NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH MODULES ~
      WHERE MODULES.Module_Status = 2 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW MODULES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW MODULES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Find B_HELP Btn_Done MAIN-BRW B_Reports ~
CHILD-BRW Bn_SetLogin B_SetUnits B_SetUsers B_Same B_CopyTo B_PasteFrom ~
UNIT-LABEL USER-LABEL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 MODULES.Module_Desc MODULES.Module_Status ~
MODULES.Author MODULES.Installed MODULES.Pathname MODULES.Program 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Edit 
     LABEL "Description" 
     SIZE 13 BY 1.1 TOOLTIP "Change Description".

DEFINE BUTTON Bn_Hide 
     LABEL "Hide / Unhide" 
     SIZE 16.2 BY 1.1 TOOLTIP "Press to Hide / Unhide Task".

DEFINE BUTTON Bn_SetLogin 
     LABEL "Set Login &Security Parameters..." 
     SIZE 55.6 BY 1.14.

DEFINE BUTTON Bn_SetPwd 
     IMAGE-UP FILE "icons\key1":U
     LABEL "Set &Password..." 
     SIZE 6.4 BY 1.86 TOOLTIP "Set Password".

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_CopyTo 
     IMAGE-UP FILE "gui/copy-u":U
     IMAGE-DOWN FILE "gui/copy-d":U
     IMAGE-INSENSITIVE FILE "gui/copy-i":U NO-FOCUS
     LABEL "Copy Security List to Buffer":L 
     SIZE 8 BY 1.91 TOOLTIP "Copy Security List to Buffer"
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit  NO-FOCUS
     LABEL "":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Find 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U NO-FOCUS
     LABEL "Find Process":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Search for a Process by Word"
     FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_PasteFrom 
     IMAGE-UP FILE "gui/paste-u":U
     IMAGE-DOWN FILE "gui/paste-d":U
     IMAGE-INSENSITIVE FILE "gui/paste-i":U NO-FOCUS
     LABEL "Paste Security List From Buffer":L 
     SIZE 8 BY 1.91 TOOLTIP "Paste Security List From Buffer"
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U NO-FOCUS
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Same 
     IMAGE-UP FILE "gui/flds-u":U
     IMAGE-DOWN FILE "gui/flds-d":U
     IMAGE-INSENSITIVE FILE "gui/flds-i":U NO-FOCUS
     LABEL "Copy Security List to All Tasks of Process":L 
     SIZE 8 BY 1.91 TOOLTIP "Copy Security List to All Tasks of Process"
     FONT 4.

DEFINE BUTTON B_SetUnits 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U NO-FOCUS
     LABEL "Select Units":L 
     SIZE 5.6 BY 1.29 TOOLTIP "Select Units".

DEFINE BUTTON B_SetUsers 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U NO-FOCUS
     LABEL "Select Users":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Select Users".

DEFINE VARIABLE LC_ModDetails AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 61.8 BY 9.52 TOOLTIP "Process Details"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE cButtonLabel AS CHARACTER FORMAT " X(256)":U 
     LABEL "Label" 
      VIEW-AS TEXT 
     SIZE 49.2 BY .81
     BGCOLOR 0 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_LevelVal AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Level" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1 TOOLTIP "Access Level Value"
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3 BY 1.05
     FGCOLOR 15  NO-UNDO.

DEFINE IMAGE UNIT-LABEL
     FILENAME "icons\cntrlhry":U
     SIZE 9.8 BY 1.38 TOOLTIP "Units".

DEFINE IMAGE USER-LABEL
     FILENAME "icons\users":U
     SIZE 9.8 BY 1.24 TOOLTIP "Users".

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 4 GRAPHIC-EDGE  
     SIZE 18.4 BY 1.86
     BGCOLOR 9 FGCOLOR 14 .

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 4 GRAPHIC-EDGE  
     SIZE 12.8 BY 1.86
     BGCOLOR 9 FGCOLOR 14 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33 BY 1.76
     BGCOLOR 8 .

DEFINE VARIABLE SEL-Units AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 26 BY 8.24
     FGCOLOR 5  NO-UNDO.

DEFINE VARIABLE SEL-Users AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 26 BY 8.24
     FGCOLOR 5  NO-UNDO.

DEFINE VARIABLE LI_Level AS INTEGER INITIAL 0 
     VIEW-AS SLIDER MIN-VALUE 0 MAX-VALUE 90 HORIZONTAL 
     TIC-MARKS BOTTOM FREQUENCY 5
     SIZE 105.4 BY .95 TOOLTIP "Set Security Access Level"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE ALL-Units AS LOGICAL INITIAL no 
     LABEL "All":L 
     VIEW-AS TOGGLE-BOX
     SIZE 7.2 BY 1 TOOLTIP "Activate to Select All Units"
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE ALL-Users AS LOGICAL INITIAL no 
     LABEL "All":L 
     VIEW-AS TOGGLE-BOX
     SIZE 6.6 BY 1 TOOLTIP "Activate to Select All Users"
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LL_LogEvent AS LOGICAL INITIAL no 
     LABEL "&Log Event" 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .76 TOOLTIP "Activate to Log Event"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_ShowAll AS LOGICAL INITIAL no 
     LABEL "Show All" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.8 BY 1.1 TOOLTIP "Activate to Show All Tasks"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_TaskPwd AS LOGICAL INITIAL no 
     LABEL "Task Password" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.4 BY .76 TOOLTIP "Active if Task has a Password"
     FGCOLOR 3  NO-UNDO.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "gui/pvfirst":U
     IMAGE-DOWN FILE "gui/pvfirstd":U
     IMAGE-INSENSITIVE FILE "gui/pvfirstx":U
     LABEL "First":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "gui/pvlast":U
     IMAGE-DOWN FILE "gui/pvlastd":U
     IMAGE-INSENSITIVE FILE "gui/pvlastx":U
     LABEL "Last":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "gui/pvforw":U
     IMAGE-DOWN FILE "gui/pvforwd":U
     IMAGE-INSENSITIVE FILE "gui/pvforwx":U
     LABEL "Next":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "gui/pvback":U
     IMAGE-DOWN FILE "gui/pvbackd":U
     IMAGE-INSENSITIVE FILE "gui/pvbackx":U
     LABEL "Previous":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     FONT 4.

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "gui/pvmark":U
     IMAGE-DOWN FILE "gui/pvmarkd":U
     IMAGE-INSENSITIVE FILE "gui/pvmark":U
     LABEL "Help":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.24
     FONT 4.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 84.2 BY 1.81.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     FONT 4.

DEFINE BUTTON B_Help_ORDER DEFAULT 
     LABEL "Help":L 
     SIZE 8.4 BY 1.24
     FONT 4.

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.24
     FONT 4.

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 9  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 9  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      ACCESS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      MODULES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      ACCESS.Button_Desc +  IF (ACCESS.HideSecurity) THEN (" (H)") ELSE ("") COLUMN-LABEL "Task Description" FORMAT "X(51)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 55.6 BY 14.71
         BGCOLOR 15 FGCOLOR 1 .

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      SUBSTRING (MODULES.SysModule,2) COLUMN-LABEL "Mod" FORMAT "X(3)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 8
      MODULES.Module_Desc COLUMN-LABEL "Process Name" FORMAT "X(52)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 61.8 BY 7.43
         BGCOLOR 15 FGCOLOR 9  TOOLTIP "Available Processes".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     MODULES.Module AT ROW 1.48 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 29.6 BY 1.24
          FGCOLOR 4 
     MODULES.Module_Desc AT ROW 3.05 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 67 BY 1.24
          FGCOLOR 9 
     MODULES.Module_Status AT ROW 4.76 COL 20.4 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Not Available", 0,
"Development", 1,
"Available", 2
          SIZE 59.6 BY 1.19
          FGCOLOR 9 
     MODULES.Author AT ROW 6.33 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.24
          FGCOLOR 9 
     MODULES.Installed AT ROW 6.33 COL 57.2 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 17.6 BY 1.24
          FGCOLOR 9 
     MODULES.Pathname AT ROW 8.24 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 57.6 BY 1.24
          FGCOLOR 9 
     MODULES.Program AT ROW 9.71 COL 18 COLON-ALIGNED DEBLANK 
          VIEW-AS FILL-IN 
          SIZE 22.6 BY 1.24
          FGCOLOR 9 
     B_OK_MAIN AT ROW 12.43 COL 5 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 12.43 COL 19 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 12.43 COL 54
     BN_Prev_Main AT ROW 12.43 COL 60.6
     BN_Next_Main AT ROW 12.43 COL 67
     BN_Last_Main AT ROW 12.43 COL 73.6
     B_HELP_MAIN AT ROW 12.43 COL 80 HELP
          "Help"
     RECT-1 AT ROW 12.29 COL 3.6
     "Status:" VIEW-AS TEXT
          SIZE 8.2 BY .81 AT ROW 4.91 COL 11.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 13.21 ROW 2.65
         SIZE 89.8 BY 14.91
         FONT 8
         TITLE "System Module":L.

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 19 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 53.6 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 30.01 ROW 3.88
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Edit AT ROW 1.43 COL 80.2 HELP
          "Update Users' Access to Selected Operation"
     B_Find AT ROW 1.52 COL 88 HELP
          "Find Process by Name"
     B_ORDER AT ROW 1.43 COL 80.2 HELP
          "Set Display Order"
     B_Delete AT ROW 1.43 COL 80.2 HELP
          "Delete Selected Record"
     B_Open AT ROW 1.43 COL 80.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 80.2 HELP
          "Add a New Record"
     B_HELP AT ROW 1.52 COL 108.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 114 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.67 COL 92.4 COLON-ALIGNED NO-LABEL
     Bn_Edit AT ROW 1.71 COL 21.2 HELP
          "Change Process/Task Description"
     Bn_Hide AT ROW 1.71 COL 34.6 HELP
          "Hide / Unhide Task from Security"
     LL_ShowAll AT ROW 1.71 COL 51.4
     MAIN-BRW AT ROW 3.24 COL 2.2 HELP
          "Select Business Process"
     B_Reports AT ROW 1.52 COL 102.8 HELP
          "Generate Reports"
     CHILD-BRW AT ROW 3.24 COL 64.8 HELP
          "Select Task"
     LC_ModDetails AT ROW 10.86 COL 2.2 HELP
          "Process Detailed Description" NO-LABEL
     ALL-Units AT ROW 10.86 COL 13.2 HELP
          "Check this box to Select All Units"
     ALL-Users AT ROW 10.86 COL 49.4 HELP
          "Check this box to Select All Users"
     SEL-Units AT ROW 12.1 COL 2.2 HELP
          "Units with or without Access Rights to Selected Task" NO-LABEL
     SEL-Users AT ROW 12.14 COL 38.6 HELP
          "Users with or without Access Rights to Selected Task" NO-LABEL
     Bn_SetLogin AT ROW 18.05 COL 64.8 HELP
          "Set Login Security Parameters"
     Bn_SetPwd AT ROW 19.24 COL 64.8 HELP
          "Set a Password on Task Execution"
     LL_TaskPwd AT ROW 19.29 COL 71.4 HELP
          "Press [Set Password...] Button to change this Setting"
     LL_LogEvent AT ROW 19.43 COL 106.8 HELP
          "Active to Log Event when fired"
     LI_LevelVal AT ROW 21.19 COL 6.4 COLON-ALIGNED
     LI_Level AT ROW 21.24 COL 15 HELP
          "Set Security Access Level" NO-LABEL
     B_SetUnits AT ROW 10.76 COL 22.6 HELP
          "Set Units Access Rights"
     B_SetUsers AT ROW 10.76 COL 58.6 HELP
          "Set Users Access rights"
     B_Same AT ROW 14.71 COL 29.6 HELP
          "Copy Security List to All Tasks of Process"
     B_CopyTo AT ROW 16.62 COL 29.6 HELP
          "Copy Security List to Buffer"
     B_PasteFrom AT ROW 18.48 COL 29.6 HELP
          "Paste Security List From Buffer"
     cButtonLabel AT ROW 18.19 COL 69.2 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.33 COL 87.4
     RECT-20 AT ROW 1.29 COL 2.2
     RECT-21 AT ROW 1.29 COL 64.8
     " Processes" VIEW-AS TEXT
          SIZE 15.2 BY 1.05 AT ROW 1.67 COL 4
          BGCOLOR 9 FGCOLOR 14 FONT 23
     " Tasks" VIEW-AS TEXT
          SIZE 10 BY 1.05 AT ROW 1.67 COL 66.6
          BGCOLOR 9 FGCOLOR 14 FONT 23
     UNIT-LABEL AT ROW 10.71 COL 2.4
     USER-LABEL AT ROW 10.91 COL 39
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.8 BY 21.33.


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
         TITLE              = "System Security Setup"
         COLUMN             = 13.4
         ROW                = 3.43
         HEIGHT             = 21.33
         WIDTH              = 121.8
         MAX-HEIGHT         = 21.33
         MAX-WIDTH          = 121.8
         VIRTUAL-HEIGHT     = 21.33
         VIRTUAL-WIDTH      = 121.8
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_ShowAll MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW B_Reports MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX ALL-Units IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ALL-Units:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX ALL-Users IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ALL-Users:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Edit:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Hide IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Hide:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_SetPwd IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SetPwd:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Add:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_CopyTo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Delete:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Edit:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SECURITY-MAIN".

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Open:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_ORDER IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_ORDER:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_PasteFrom:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Same:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cButtonLabel IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cButtonLabel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR LC_ModDetails IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ModDetails:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       LC_ModDetails:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR SLIDER LI_Level IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_Level:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_LevelVal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_LevelVal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_LogEvent IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_LogEvent:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_ShowAll IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_ShowAll:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_TaskPwd IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_TaskPwd:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-21 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Units IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-Units:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR SELECTION-LIST SEL-Users IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-Users:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN MODULES.Author IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "MODULES-FORM".

/* SETTINGS FOR FILL-IN MODULES.Installed IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       MODULES.Installed:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN MODULES.Module_Desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET MODULES.Module_Status IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN MODULES.Pathname IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN MODULES.Program IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.ACCESS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ACCESS.Module = MODULES.Module
 AND ACCESS.HideSecurity = FALSE"
     _FldNameList[1]   > "_<CALC>"
"ACCESS.Button_Desc +  IF (ACCESS.HideSecurity) THEN ("" (H)"") ELSE ("""")" "Task Description" "X(51)" ? ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.MODULES"
     _Options          = "NO-LOCK"
     _Where[1]         = "MODULES.Module_Status = 2"
     _FldNameList[1]   > "_<CALC>"
"SUBSTRING (MODULES.SysModule,2)" "Mod" "X(3)" ? ? 4 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.MODULES.Module_Desc
"MODULES.Module_Desc" "Process Name" "X(52)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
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


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* System Module */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ALL-Units
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALL-Units MAIN-WIN
ON VALUE-CHANGED OF ALL-Units IN FRAME MAIN-FRAME /* All */
DO:
   ASSIGN All-Units.
   IF All-Units THEN DO:
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
                  EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
      IF AVAILABLE ACCESS THEN DO:
         ASSIGN ACCESS.Units = "*".
         FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
         APPLY "ENTRY" TO CHILD-BRW.
         APPLY "VALUE-CHANGED" TO CHILD-BRW.
      END.
   END.
   ELSE DO:
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
                  EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
      IF AVAILABLE ACCESS THEN DO:
         ASSIGN ACCESS.Units = "".
         FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
         APPLY "CHOOSE" TO B_SetUnits.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ALL-Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALL-Users MAIN-WIN
ON VALUE-CHANGED OF ALL-Users IN FRAME MAIN-FRAME /* All */
DO:
   ASSIGN All-Users.
   IF All-Users THEN DO:
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
                  EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
      IF AVAILABLE ACCESS THEN DO:
         ASSIGN ACCESS.Users = "*".
         FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
         APPLY "ENTRY" TO CHILD-BRW.
         APPLY "VALUE-CHANGED" TO CHILD-BRW.
      END.
   END.
   ELSE DO:
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
                  EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
      IF AVAILABLE ACCESS THEN DO:
         ASSIGN ACCESS.Users = "".
         FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
         APPLY "CHOOSE" TO B_SetUsers.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit MAIN-WIN
ON CHOOSE OF Bn_Edit IN FRAME MAIN-FRAME /* Description */
DO:
   IF NOT GL_Develop THEN RETURN NO-APPLY.
   CASE LC_Focus:
        WHEN "M" THEN DO:
           ASSIGN LC_Work = MODULES.Module_Desc
                  LL_Work = no.
           RUN util\InpChar.w ("Process Description",
                               "Update Process Description",
                               "X(40)",
                               "Enter Process Description as per the User Understanding" +
                               " - Path: " + MODULES.Pathname + " Program: " + MODULES.Program +
                               " Module Name: " + MODULES.Module,
                               INPUT-OUTPUT LC_Work,
                               INPUT-OUTPUT LL_Work).
           IF LL_Work OR 
              LC_Work = "" THEN RETURN NO-APPLY.
           FIND MODULES WHERE RECID(MODULES) = MAIN-REC
                       EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
           IF AVAILABLE MODULES THEN DO:
              ASSIGN MODULES.Module_Desc = LC_Work.
              FIND MODULES WHERE RECID(MODULES) = MAIN-REC NO-LOCK NO-ERROR.
              ASSIGN LL_Work = MAIN-BRW:REFRESH().
              APPLY "ENTRY" TO MAIN-BRW.
              APPLY "VALUE-CHANGED" TO MAIN-BRW.
           END.
         END.
        WHEN "C" THEN DO:
           ASSIGN LC_Work = ACCESS.Button_Desc
                  LL_Work = no.
           RUN util\InpChar.w ("Task Description",
                               "Update Task Description",
                               "X(40)",
                               "Enter Task Description as per the User Understanding" + CRLF +
                               "Module: " + ACCESS.Module + " - Button: " + ACCESS.Button + CRLF +
                               "Program: " + MODULES.Pathname + MODULES.Program,
                               INPUT-OUTPUT LC_Work,
                               INPUT-OUTPUT LL_Work).
           IF LL_Work OR 
              LC_Work = "" THEN RETURN NO-APPLY.
           FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID
                       EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
           IF AVAILABLE ACCESS THEN DO:
              ASSIGN ACCESS.Button_Desc = LC_Work.
              FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
              ASSIGN LL_Work = CHILD-BRW:REFRESH().
              APPLY "ENTRY" TO CHILD-BRW.
              APPLY "VALUE-CHANGED" TO CHILD-BRW.
           END.
         END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Hide
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Hide MAIN-WIN
ON CHOOSE OF Bn_Hide IN FRAME MAIN-FRAME /* Hide / Unhide */
DO:
   IF NOT GL_Develop THEN RETURN NO-APPLY.
   FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF AVAILABLE ACCESS THEN DO:
      ASSIGN ACCESS.HideSecurity = NOT ACCESS.HideSecurity.
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
      ASSIGN LL_Work = CHILD-BRW:REFRESH().
      APPLY "ENTRY" TO CHILD-BRW.
      APPLY "VALUE-CHANGED" TO CHILD-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_SetLogin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SetLogin MAIN-WIN
ON CHOOSE OF Bn_SetLogin IN FRAME MAIN-FRAME /* Set Login Security Parameters... */
DO:
   RUN util\SecLog.w.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SetPwd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SetPwd MAIN-WIN
ON CHOOSE OF Bn_SetPwd IN FRAME MAIN-FRAME /* Set Password... */
DO:
   ASSIGN LC_Work = ""
          LL_Work = no.
   RUN util\InpChar.w ("Task Password",
                       "Setting / Deleting Password on Task Execution",
                       "X(16)",
                       (IF ACCESS.Password = ""
                           THEN "No Password Currently exists on Task."
                           ELSE "Currently, Task needs a Password to Execute. Press Cancel to Leave the Password as is.") +
                       " Setting a Password, will prevent Executing the Task unless" +
                       " the user manages to enter the Correct Password. Leave Blank to " +
                       "Delete any existing Password.",
                       INPUT-OUTPUT LC_Work,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN NO-APPLY.
   IF LC_Work <> "" AND
      LENGTH(TRIM(LC_Work)) < 3 THEN DO:
      MESSAGE "Password length is < 3 characters, which might" SKIP
              "be an easy password to break.  Anyway, this is" SKIP
              "just a Warning. The Password has been Set."
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF LC_Work = "" AND
      ACCESS.Password <> "" THEN DO:
      MESSAGE "Task Password was Deleted"
         VIEW-AS ALERT-BOX INFORMATION.
   END. 
   FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF AVAILABLE ACCESS THEN DO:
      IF LC_Work = "" THEN
         ASSIGN ACCESS.Password = "".
      ELSE
         ASSIGN ACCESS.Password = ENCODE(TRIM(LC_WORK)).
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
      APPLY "ENTRY" TO CHILD-BRW.
      APPLY "VALUE-CHANGED" TO CHILD-BRW.
   END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_CopyTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CopyTo MAIN-WIN
ON CHOOSE OF B_CopyTo IN FRAME MAIN-FRAME /* Copy Security List to Buffer */
DO:
   ASSIGN LC_BufUsers = ACCESS.Users
          LC_BufUnits = ACCESS.Units
          LI_BufLevel = ACCESS.Level
          LL_BufLog   = ACCESS.Log_Event.
   MESSAGE "Security Access List was Copied" SKIP
           "to the Program Buffer"       
      VIEW-AS ALERT-BOX INFORMATION
        IN WINDOW MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = ACCESS.Users
          LH_PARENT:SENSITIVE = no.

  RUN help\User-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN
     FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
                 EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
     IF AVAILABLE ACCESS THEN DO:
        ASSIGN ACCESS.Users = LC_RETURN
               ALL-Users = (INDEX(ACCESS.Users, "*") > 0)
               LC_WORK   = REPLACE(ACCESS.Users, "*", "")
               LC_WORK   = REPLACE(LC_WORK, "!", "NOT - ")
               SEL-Users:LIST-ITEMS = LC_WORK.

        DISPLAY All-Users
                SEL-USERS
           WITH FRAME MAIN-FRAME.
        FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
        APPLY "ENTRY" TO SEL-USERS.
     END.
     ELSE DO:
     END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Find MAIN-WIN
ON CHOOSE OF B_Find IN FRAME MAIN-FRAME /* Find Process */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
                   
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
         LC_RETURN = "".
  RUN help\Modules.w(False, INPUT-OUTPUT LC_RETURN).
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO:
     FIND MODULES WHERE MODULES.Module = ENTRY(1,LC_RETURN)
                   NO-LOCK NO-ERROR.
     IF AVAILABLE MODULES THEN DO:
        ASSIGN MAIN-REC = RECID(MODULES).
        REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
        APPLY "ENTRY" TO MAIN-BRW.
        RETURN NO-APPLY.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
  {incl\TM-OKORD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_PasteFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PasteFrom MAIN-WIN
ON CHOOSE OF B_PasteFrom IN FRAME MAIN-FRAME /* Paste Security List From Buffer */
DO:
   FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF AVAILABLE ACCESS THEN DO:
      ASSIGN ACCESS.Users     = LC_BufUsers
             ACCESS.Units     = LC_BufUnits
             ACCESS.Level     = LI_BufLevel
             ACCESS.Log_Event = LL_BufLog.
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
      APPLY "ENTRY" TO CHILD-BRW.
      APPLY "VALUE-CHANGED" TO CHILD-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Same
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Same MAIN-WIN
ON CHOOSE OF B_Same IN FRAME MAIN-FRAME /* Copy Security List to All Tasks of Process */
DO:
  DEF VAR REC-ACCESS AS RECID NO-UNDO.
  DEF VAR LC_Users   AS CHAR  NO-UNDO.
  DEF VAR LC_Units   AS CHAR  NO-UNDO.
  DEF VAR LI_Level   AS INT   NO-UNDO.
  DEF VAR LL_Log     AS LOG   NO-UNDO.
  
  ASSIGN REC-ACCESS = RECID(ACCESS)
         LC_Users   = ACCESS.Users
         LC_Units   = ACCESS.Units
         LI_Level   = ACCESS.Level
         LL_Log     = ACCESS.Log_Event
         LL_Work    = yes.
  UPD-LOOP:
  DO ON ERROR  UNDO UPD-LOOP, LEAVE UPD-LOOP
     ON ENDKEY UNDO UPD-LOOP, LEAVE UPD-LOOP
     ON STOP   UNDO UPD-LOOP, LEAVE UPD-LOOP:
     
     FOR EACH ACCESS WHERE ACCESS.Module = MODULES.Module
                       AND ACCESS.HideSecurity = False
                     EXCLUSIVE-LOCK:
         IF AVAILABLE ACCESS THEN
            ASSIGN ACCESS.Users     = LC_Users
                   ACCESS.Units     = LC_Units
                   ACCESS.Level     = LI_Level
                   ACCESS.Log_Event = LL_Log.
         ELSE DO:
            MESSAGE "Someone else is Updating Security!" SKIP
                    "Please Try sometimes later"
               VIEW-AS ALERT-BOX WARNING
                 IN WINDOW MAIN-WIN.
            LL_Work = no.
            UNDO UPD-LOOP, LEAVE UPD-LOOP.
         END.
     END.
  END.
  IF LL_Work THEN DO:
      MESSAGE "Security Access List was Copied" SKIP
              "to All Actions of Process"       SKIP
              MODULES.Module_Desc
         VIEW-AS ALERT-BOX INFORMATION
           IN WINDOW MAIN-WIN.
      REPOSITION CHILD-BRW TO RECID REC-ACCESS.
      APPLY "ENTRY" TO CHILD-BRW.
      APPLY "VALUE-CHANGED" TO CHILD-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SetUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SetUnits MAIN-WIN
ON CHOOSE OF B_SetUnits IN FRAME MAIN-FRAME /* Select Units */
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = ACCESS.UNITS
          LH_PARENT:SENSITIVE = no.

  RUN help\Unit-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN
     FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
                 EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
     IF AVAILABLE ACCESS THEN DO:
        ASSIGN ACCESS.Units = LC_RETURN
               ALL-Units = (INDEX(ACCESS.Units, "*") > 0)
               LC_WORK   = REPLACE(ACCESS.Units, "*", "")
               LC_WORK   = REPLACE(LC_WORK, "!", "NOT - ")
               SEL-Units:LIST-ITEMS = LC_WORK.

        DISPLAY All-Units
                SEL-UNITS
           WITH FRAME MAIN-FRAME.
        FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
        APPLY "ENTRY" TO SEL-UNITS.
     END.
     ELSE DO:
     END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SetUsers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SetUsers MAIN-WIN
ON CHOOSE OF B_SetUsers IN FRAME MAIN-FRAME /* Select Users */
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = ACCESS.Users
          LH_PARENT:SENSITIVE = no.

  RUN help\User-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN
     FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
                 EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
     IF AVAILABLE ACCESS THEN DO:
        ASSIGN ACCESS.Users = LC_RETURN
               ALL-Users = (INDEX(ACCESS.Users, "*") > 0)
               LC_WORK   = REPLACE(ACCESS.Users, "*", "")
               LC_WORK   = REPLACE(LC_WORK, "!", "NOT - ")
               SEL-Users:LIST-ITEMS = LC_WORK.

        DISPLAY All-Users
                SEL-USERS
           WITH FRAME MAIN-FRAME.
        FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
        APPLY "ENTRY" TO SEL-USERS.
     END.
     ELSE DO:
     END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_SetUsers:Visible    = AVAILABLE ACCESS
          B_SetUnits:Visible    = AVAILABLE ACCESS
          B_SetUsers:SENSITIVE  = AVAILABLE ACCESS          
          B_SetUnits:SENSITIVE  = AVAILABLE ACCESS
          B_Reports:SENSITIVE   = no
          B_Find:SENSITIVE      = no
          LC_ModDetails:VISIBLE = no
          LC_ModDetails:HIDDEN  = yes
          Bn_SetLogin:VISIBLE   = no.
   IF GL_Develop THEN DO:
      IF AVAILABLE ACCESS THEN
         ASSIGN Bn_Hide:SENSITIVE = yes.
      ELSE
         ASSIGN Bn_Hide:SENSITIVE = no.
   END.
  /* APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF GL_Develop THEN APPLY "CHOOSE" TO Bn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE ACCESS AND 
      B_SetUsers:SENSITIVE THEN DO:
      ASSIGN ACCESS-RECID         = RECID(ACCESS)
             cButtonLabel = ACCESS.Button
             B_CopyTo:VISIBLE     = yes
             B_Same:VISIBLE       = yes
             B_PasteFrom:VISIBLE  = yes
             USER-LABEL:VISIBLE   = yes
             UNIT-LABEL:VISIBLE   = yes
             SEL-Users:SENSITIVE  = yes
             ALL-Users = (INDEX(ACCESS.Users, "*") > 0)
             ALL-Users:SENSITIVE = yes
             LC_WORK   = REPLACE(ACCESS.Users, "*", "")
             LC_WORK   = REPLACE(LC_WORK, "!", "NOT - ")
             LC_Focus  = "C"
             SEL-Users:LIST-ITEMS  = LC_WORK
             SEL-USers:TOOLTIP = "Users Access List"
             SEL-Units:SENSITIVE  = yes
             SEL-Units:TOOLTIP = "Units Access List"
             ALL-Units = (INDEX(ACCESS.Units, "*") > 0)
             ALL-Units:SENSITIVE = yes
             LC_WORK   = REPLACE(ACCESS.Units, "*", "")
             LC_WORK   = REPLACE(LC_WORK, "!", "NOT - ")
             SEL-Units:LIST-ITEMS  = LC_WORK
             B_CopyTo:SENSITIVE    = yes
             B_Same:SENSITIVE      = yes
             Bn_SetPwd:SENSITIVE   = yes
             Bn_SetPwd:VISIBLE     = yes
             Bn_SetPwd:TOOLTIP = "Set Password on Task Execution"
             B_PasteFrom:SENSITIVE = (LC_BufUsers <> "" OR LC_BufUnits <> "")
             LL_TaskPwd            = (ACCESS.Password <> "")
             LL_TaskPwd:VISIBLE    = yes
             LL_TaskPwd:SENSITIVE  = yes
             LL_TaskPwd:TOOLTIP    = (IF LL_TaskPwd THEN "Task has a Password"
                                         ELSE "Task has No Password")
             LI_Level = ACCESS.Level
             LI_Level:TOOLTIP = "Task Current Access Level: " + TRIM(STRING(LI_Level,">>9"))
             LI_LevelVal = ACCESS.Level
             LL_LogEvent = ACCESS.Log_Event
             LL_LogEvent:TOOLTIP = "Activate to Log the [" + ACCESS.Button_Desc + "] Event".
      DISPLAY USER-Label
              UNIT-Label
              SEL-Units
              All-Units
              SEL-Users
              All-Users
              LI_Level
              LI_LevelVal
              LL_LogEvent
              LL_TaskPwd
         WITH FRAME MAIN-FRAME.
      IF GL_Develop THEN
         DISPLAY cButtonLabel WITH FRAME MAIN-FRAME.
      ENABLE LI_Level LL_LogEvent
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN ACCESS-RECID         = 0
             USER-LABEL:VISIBLE   = no
             UNIT-LABEL:VISIBLE   = no
             SEL-Users:VISIBLE    = no
             All-Users:VISIBLE    = no
             SEL-Units:VISIBLE    = no
             All-Units:VISIBLE    = no
             B_CopyTo:VISIBLE     = no
             B_Same:VISIBLE       = no
             B_PasteFrom:VISIBLE  = no
             LI_Level:VISIBLE     = no
             LL_LogEvent:VISIBLE  = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ModDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ModDetails MAIN-WIN
ON LEAVE OF LC_ModDetails IN FRAME MAIN-FRAME
DO:
   IF GL_Develop AND 
      LC_ModDetails:FGCOLOR = 1 THEN DO:
      FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         ASSIGN LC_ModDetails
                LC_ModDetails:READ-ONLY = yes
                LC_ModDetails:FGCOLOR = 4
                MAIN-BUFFER.ModDetails = LC_ModDetails.
         FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = MAIN-REC NO-LOCK NO-ERROR.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ModDetails MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF LC_ModDetails IN FRAME MAIN-FRAME
DO:
   IF GL_Develop THEN DO:
      ASSIGN LC_ModDetails:READ-ONLY = no
             LC_ModDetails:FGCOLOR = 1.
      MESSAGE "Edit Mode".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Level
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Level MAIN-WIN
ON VALUE-CHANGED OF LI_Level IN FRAME MAIN-FRAME
DO:
   IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = LI_Level THEN RETURN NO-APPLY.
   ASSIGN LI_Level
          LI_LevelVal = LI_Level
          LI_Level:TOOLTIP = "Access Level: " + TRIM(STRING(LI_Level,">>9")).
   DISPLAY LI_LevelVal
      WITH FRAME {&FRAME-NAME}.
   FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF AVAILABLE ACCESS THEN DO:
      ASSIGN ACCESS.Level = LI_Level.
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
      APPLY "ENTRY" TO CHILD-BRW.
      APPLY "VALUE-CHANGED" TO CHILD-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_LogEvent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_LogEvent MAIN-WIN
ON VALUE-CHANGED OF LL_LogEvent IN FRAME MAIN-FRAME /* Log Event */
DO:
   ASSIGN LL_Work = LL_LogEvent
          LL_LogEvent.
   IF LL_Work = LL_LogEvent THEN RETURN NO-APPLY.
   FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID 
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF AVAILABLE ACCESS THEN DO:
      ASSIGN ACCESS.Log_Event = LL_LogEvent.
      FIND ACCESS WHERE RECID(ACCESS) = ACCESS-RECID NO-LOCK NO-ERROR.
      APPLY "ENTRY" TO CHILD-BRW.
      APPLY "VALUE-CHANGED" TO CHILD-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ShowAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowAll MAIN-WIN
ON VALUE-CHANGED OF LL_ShowAll IN FRAME MAIN-FRAME /* Show All */
DO:
   ASSIGN {&SELF-NAME}.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_TaskPwd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_TaskPwd MAIN-WIN
ON VALUE-CHANGED OF LL_TaskPwd IN FRAME MAIN-FRAME /* Task Password */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   HIDE cButtonLabel IN FRAME MAIN-FRAME.
   ASSIGN B_Find:SENSITIVE     = yes
          B_SetUsers:Visible   = no
          B_SetUnits:Visible   = no
          SEL-Units:VISIBLE    = no
          ALL-Units:VISIBLE    = no
          UNIT-LABEL:VISIBLE   = no 
          SEL-Users:VISIBLE    = no
          ALL-Users:VISIBLE    = no
          USER-LABEL:VISIBLE   = no 
          B_CopyTo:VISIBLE     = no
          B_Same:VISIBLE       = no
          B_PasteFrom:VISIBLE  = no
          LI_Level:VISIBLE     = no
          LI_LevelVal:VISIBLE  = no
          LL_LogEvent:VISIBLE  = no
          LL_TaskPwd:VISIBLE   = no
          Bn_SetPwd:VISIBLE    = no
          Bn_SetLogin:VISIBLE  = yes.
   IF GL_Develop THEN DO:
      ASSIGN Bn_Edit:VISIBLE   = yes
             Bn_Edit:SENSITIVE = yes
             Bn_Hide:VISIBLE   = yes
             Bn_Hide:SENSITIVE = no
             LL_ShowAll:SENSITIVE = yes
             LL_ShowAll:VISIBLE   = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF GL_Develop THEN APPLY "CHOOSE" TO Bn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE MODULES AND 
      (SUBSTR(B_SetUsers:PRIVATE-DATA,1,1) = "1") THEN DO:
      ASSIGN CHILD-BRW:TOOLTIP = MODULES.Module_Desc + " Available Tasks"
             MAIN-REC = RECID(MODULES).
      OPEN QUERY CHILD-BRW
             FOR EACH ACCESS WHERE ACCESS.Module = MODULES.Module 
                               AND (ACCESS.HideSecurity = FALSE OR 
                                    LL_ShowALl) NO-LOCK.
      ASSIGN LC_ModDetails = MODULES.ModDetails
             LC_ModDetails:SENSITIVE = yes
             LC_ModDetails:READ-ONLY = yes.
      DISPLAY LC_ModDetails
         WITH FRAME {&FRAME-NAME}.
   END.
   ELSE DO:
      OPEN QUERY CHILD-BRW
             FOR EACH ACCESS WHERE ACCESS.Module = ? 
                                AND ACCESS.HideSecurity = FALSE NO-LOCK.
      ASSIGN LC_ModDetails = ""
             LC_ModDetails:VISIBLE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME MODULES.Module
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MODULES.Module MAIN-WIN
ON LEAVE OF MODULES.Module IN FRAME MAIN-UPDATE-FRAME /* Module */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Module = {&SELF-NAME}:SCREEN-VALUE

   {incl\TM-MUNIQ.i}

   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN lib\CheckTrn.p.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files */

{incl\Void.msc}                   /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{incl\Void.csc}                   /* CHILD Table SPECIAL Code - Void file */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  ENABLE B_Find B_HELP Btn_Done MAIN-BRW B_Reports CHILD-BRW Bn_SetLogin 
         B_SetUnits B_SetUsers B_Same B_CopyTo B_PasteFrom UNIT-LABEL 
         USER-LABEL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE MODULES THEN 
    DISPLAY MODULES.Module MODULES.Module_Desc MODULES.Module_Status 
          MODULES.Author MODULES.Installed MODULES.Pathname MODULES.Program 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE MODULES.Module MODULES.Module_Desc MODULES.Module_Status 
         MODULES.Author MODULES.Installed MODULES.Pathname MODULES.Program 
         B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN RECT-1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
     ASSIGN B_CopyTo:SENSITIVE = (ENTRY(1,B_CopyTo:PRIVATE-DATA) = "1")
            B_PasteFrom:SENSITIVE = (ENTRY(1,B_PasteFrom:PRIVATE-DATA) = "1")
            B_Same:SENSITIVE = (ENTRY(1,B_Same:PRIVATE-DATA) = "1")
            Bn_SetLogin:SENSITIVE = (GC_UserID = "Admin") OR GL_Develop
            B_SetUsers:SENSITIVE  = (ENTRY(1,B_SetUsers:PRIVATE-DATA) = "1").
   ELSE
     ASSIGN B_CopyTo:SENSITIVE    = no
            B_PasteFrom:SENSITIVE = no
            B_Same:SENSITIVE      = no
            Bn_SetLogin:SENSITIVE = no
            B_SetUsers:SENSITIVE  = no.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

