&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  \dqprog\util\Units.w
  Description:  UNITS / DEPARTMENTS
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN Table Here ***/

&SCOPED-DEFINE MODULE           UNITS
&SCOPED-DEFINE MAIN-TABLE       UNITS
&SCOPED-DEFINE MAIN-KEY         UNITS.Unit_ID
&SCOPED-DEFINE MAIN-LOG         UNITS.Unit_ID
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        BY UNITS.Unit_ID
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     Parent-Name
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Unit: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          UNITS.Unit_Name
&SCOPED-DEFINE RETURN-LIST      UNITS.Unit_Status, UNITS.Unit_Type
&SCOPED-DEFINE MANDATORY-LIST   Unit_Name Unit_Parent

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:   DQ-CHANGE                                 */

ASSIGN LI_ORD_MAIN           = 0                       /* B_ORDER Disabled */
       LC_ORDLST_MAIN        = "Unit ID,1".

/* APPLICATION VARIABLES:                                                     */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES UNITS USERS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW UNITS.Unit_ID UNITS.Unit_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH UNITS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW UNITS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW UNITS


/* Definitions for BROWSE USERS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-USERS-BRW USERS.User_Id 
&Scoped-define ENABLED-FIELDS-IN-QUERY-USERS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-USERS-BRW
&Scoped-define OPEN-QUERY-USERS-BRW OPEN QUERY USERS-BRW FOR EACH USERS ~
      WHERE USERS.Unit_ID = UNITS.Unit_ID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-USERS-BRW USERS
&Scoped-define FIRST-TABLE-IN-QUERY-USERS-BRW USERS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done STURCTURE-SEL MAIN-BRW USERS-BRW 
&Scoped-Define DISPLAYED-FIELDS UNITS.Unit_Type UNITS.Unit_Status ~
UNITS.Unit_Parent 
&Scoped-Define DISPLAYED-OBJECTS STURCTURE-SEL SEL-HEADER PAR-NAME ~
ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 UNITS.Unit_Type UNITS.Unit_Status SEL-HEADER ~
UNITS.Unit_Parent PAR-NAME ORDER-FILL 
&Scoped-define List-2 UNITS.Unit_Name UNITS.Unit_Status UNITS.Unit_Type ~
UNITS.Unit_Parent 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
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

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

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

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
      VIEW-AS TEXT 
     SIZE 17.2 BY .62
     FGCOLOR 7  NO-UNDO.

DEFINE VARIABLE PAR-NAME AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 55.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE SEL-HEADER AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 18.2 BY .67
     FGCOLOR 0 FONT 8 NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.6 BY 3.05.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.6 BY 1.86.

DEFINE VARIABLE STURCTURE-SEL AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 39.8 BY 12.19
     FGCOLOR 3 FONT 8 NO-UNDO.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE Parent-Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-78
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.8 BY 2.86.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.4 BY 1.86.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      UNITS SCROLLING.

DEFINE QUERY USERS-BRW FOR 
      USERS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      UNITS.Unit_ID
      UNITS.Unit_Name COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 49.8 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE USERS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS USERS-BRW MAIN-WIN _STRUCTURED
  QUERY USERS-BRW NO-LOCK DISPLAY
      USERS.User_Id COLUMN-LABEL "User Name" FORMAT "X(16)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 20.8 BY 12.14
         BGCOLOR 8 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     UNITS.Unit_ID AT ROW 1.19 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     UNITS.Unit_Name AT ROW 2.38 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 67.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     UNITS.Unit_Status AT ROW 3.76 COL 17.6
          VIEW-AS TOGGLE-BOX
          SIZE 10.6 BY .62
          FGCOLOR 1 FONT 4
     UNITS.Unit_Type AT ROW 4.33 COL 69.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Department", yes,
"Group", no
          SIZE 15.2 BY 2.19
          FGCOLOR 1 FONT 4
     UNITS.Unit_Parent AT ROW 7.1 COL 15.6 COLON-ALIGNED AUTO-RETURN  FORMAT "X(2)"
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     Parent-Name AT ROW 7.1 COL 23.4 COLON-ALIGNED NO-LABEL
     B_OK_MAIN AT ROW 17.48 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.48 COL 19 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.48 COL 60
     BN_Prev_Main AT ROW 17.48 COL 65.6
     BN_Next_Main AT ROW 17.48 COL 71.2
     BN_Last_Main AT ROW 17.48 COL 76.8
     B_HELP_MAIN AT ROW 17.48 COL 83.6 HELP
          "Help"
     " Type" VIEW-AS TEXT
          SIZE 6.4 BY .62 AT ROW 3.67 COL 68.8
          FONT 4
     RECT-78 AT ROW 3.95 COL 67.6
     RECT-8 AT ROW 17.19 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.6 BY 19.24
         FONT 8
         TITLE "Unit":L.

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 27.6 ROW 3.38
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 96.2 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 101.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 107.4 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 113 HELP
          "Exit this Process"
     STURCTURE-SEL AT ROW 4.43 COL 79.2 HELP
          "Select Unit (Double-click or Press Enter)" NO-LABEL
     MAIN-BRW AT ROW 4.48 COL 2.4 HELP
          "Select Unit"
     USERS-BRW AT ROW 4.48 COL 55.4 HELP
          "Users of Selected Unit"
     UNITS.Unit_Type AT ROW 17 COL 2.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Unit", yes,
"Group", no
          SIZE 10 BY 1.71
          FGCOLOR 1 FONT 4
     UNITS.Unit_Status AT ROW 17 COL 108.2
          VIEW-AS TOGGLE-BOX
          SIZE 10.2 BY .62
          FGCOLOR 1 FONT 4
     SEL-HEADER AT ROW 3.71 COL 77.4 COLON-ALIGNED NO-LABEL
     USERS.User_Name AT ROW 17.1 COL 26.8 COLON-ALIGNED
          LABEL "Resource" FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 49.8 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     UNITS.Unit_Parent AT ROW 19.05 COL 26.8 COLON-ALIGNED FORMAT " 99"
           VIEW-AS TEXT 
          SIZE 7.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     PAR-NAME AT ROW 19.05 COL 34.4 COLON-ALIGNED NO-LABEL
     ORDER-FILL AT ROW 19.05 COL 99.2 COLON-ALIGNED
     " Resources" VIEW-AS TEXT
          SIZE 13.4 BY .62 AT ROW 3.76 COL 55.6
     MAIN-RECT AT ROW 16.81 COL 1.8
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     " U n i t s" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 3.76 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.6 BY 19.24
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
         TITLE              = "Units / Departments"
         COLUMN             = 10.4
         ROW                = 3.19
         HEIGHT             = 19.24
         WIDTH              = 121.6
         MAX-HEIGHT         = 19.24
         MAX-WIDTH          = 121.6
         VIRTUAL-HEIGHT     = 19.24
         VIRTUAL-WIDTH      = 121.6
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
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
/* BROWSE-TAB MAIN-BRW STURCTURE-SEL MAIN-FRAME */
/* BROWSE-TAB USERS-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "UNITS-MAIN".

/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PAR-NAME IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SEL-HEADER IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FILL-IN UNITS.Unit_Parent IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR TOGGLE-BOX UNITS.Unit_Status IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET UNITS.Unit_Type IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN USERS.User_Name IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       USERS.User_Name:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "UNIT-FORM".

/* SETTINGS FOR FILL-IN Parent-Name IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-78 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNITS.Unit_Name IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN UNITS.Unit_Parent IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       UNITS.Unit_Parent:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX UNITS.Unit_Status IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET UNITS.Unit_Type IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.UNITS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   = ims.UNITS.Unit_ID
     _FldNameList[2]   > ims.UNITS.Unit_Name
"UNITS.Unit_Name" ? ? "character" ? ? 4 ? ? ? no ?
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE USERS-BRW
/* Query rebuild information for BROWSE USERS-BRW
     _TblList          = "ims.USERS"
     _Options          = "NO-LOCK"
     _Where[1]         = "USERS.Unit_ID = UNITS.Unit_ID"
     _FldNameList[1]   > ims.USERS.User_Id
"USERS.User_Id" "User Name" "X(16)" "character" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE USERS-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON ALT-D OF FRAME MAIN-FRAME
ANYWHERE
DO:
  IF FRAME MAIN-FRAME:VISIBLE = yes
     THEN APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON ALT-P OF FRAME MAIN-FRAME
ANYWHERE
DO:
  IF FRAME MAIN-FRAME:VISIBLE = yes AND SEL-HEADER:SCREEN-VALUE = " Parent"
     THEN APPLY "ENTRY" TO STURCTURE-SEL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON ALT-S OF FRAME MAIN-FRAME
ANYWHERE
DO:
  IF FRAME MAIN-FRAME:VISIBLE = yes AND SEL-HEADER:SCREEN-VALUE = " Structure"
     THEN APPLY "ENTRY" TO STURCTURE-SEL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON ALT-U OF FRAME MAIN-FRAME
ANYWHERE
DO:
  IF FRAME MAIN-FRAME:VISIBLE = yes AND USERS-BRW:SENSITIVE = yes
     THEN APPLY "ENTRY" TO USERS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Unit */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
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
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
  {incl\TM-Add.i}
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
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   {incl\TM-Edit.i}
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
  {incl\TM-OkM.i}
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
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   {incl\TM-Open.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
   {incl\TM-Order.i}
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


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   USERS.User_Name:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     {incl\TM-Add.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  DEF VAR LC_STRUCTURE AS CHAR NO-UNDO.
  
  IF AVAILABLE {&MAIN-TABLE} THEN DO:
     ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
     ORDER-FILL = ENTRY((INTEGER(LC_ORD_MAIN) * 2) - 1, LC_ORDLST_MAIN).
     IF UNITS.Unit_Parent <> "" THEN DO:
        FIND MAIN-BUFFER WHERE MAIN-BUFFER.Unit_ID = UNITS.Unit_Parent
                            NO-LOCK NO-ERROR.
        IF AVAILABLE MAIN-BUFFER
           THEN PAR-NAME = MAIN-BUFFER.Unit_Name.
           ELSE PAR-NAME = "*** NOT FOUND! ***".
        ASSIGN PARENT-NAME = PAR-NAME.
     END.
     ELSE 
        ASSIGN PARENT-NAME = ""
               PAR-NAME    = "".
     /* Refresh Users List */
     OPEN QUERY USERS-BRW 
            FOR EACH USERS WHERE USERS.Unit_ID = UNITS.Unit_ID NO-LOCK.
     IF AVAILABLE USERS THEN
        USERS-BRW:SENSITIVE = yes.
     ELSE
        USERS-BRW:SENSITIVE = no.
     LC_STRUCTURE = "".
     IF NOT CAN-FIND(FIRST MAIN-BUFFER
                      WHERE MAIN-BUFFER.Unit_Parent = UNITS.Unit_ID) THEN DO:
        SEL-HEADER = " Parent".
        FIND MAIN-BUFFER WHERE MAIN-BUFFER.Unit_ID = UNITS.Unit_Parent
                          NO-LOCK NO-ERROR.
        IF AVAILABLE MAIN-BUFFER 
           THEN LC_STRUCTURE = UNITS.Unit_Parent + " " +
                               substr(MAIN-BUFFER.Unit_Name,1,28).
     END.
     ELSE DO:
        SEL-HEADER = " Structure".
        FOR EACH MAIN-BUFFER
                 WHERE MAIN-BUFFER.Unit_Parent = UNITS.Unit_ID NO-LOCK:
            LC_STRUCTURE = LC_STRUCTURE + "," + MAIN-BUFFER.Unit_ID + " " +
                             substr(MAIN-BUFFER.Unit_Name,1,28).
        END.
        IF LC_STRUCTURE <> "" 
           THEN LC_STRUCTURE = substr(LC_STRUCTURE,2).
     END.
     STURCTURE-SEL:LIST-ITEMS = LC_STRUCTURE.
     DISPLAY {&LIST-1}             /* FIELDS to DISPLAY in MAIN-FRAME */
          WITH FRAME MAIN-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STURCTURE-SEL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STURCTURE-SEL MAIN-WIN
ON DEFAULT-ACTION OF STURCTURE-SEL IN FRAME MAIN-FRAME
DO:
   DEF VAR LC_UNIT LIKE UNITS.Unit_ID.
   LC_UNIT = substr(STURCTURE-SEL:SCREEN-VALUE,1,2).
   FIND UNITS WHERE UNITS.Unit_ID = LC_UNIT NO-LOCK NO-ERROR.
   IF AVAILABLE UNITS THEN DO:
      MAIN-REC = RECID(UNITS).
      REPOSITION MAIN-BRW TO RECID MAIN-REC.
      APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
   END.
   ELSE
      RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STURCTURE-SEL MAIN-WIN
ON ENTRY OF STURCTURE-SEL IN FRAME MAIN-FRAME
DO:
  DISABLE B_Add B_Delete B_Edit B_Open B_ORDER B_Reports
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME UNITS.Unit_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS.Unit_ID MAIN-WIN
ON LEAVE OF UNITS.Unit_ID IN FRAME MAIN-UPDATE-FRAME /* Unit ID */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Unit_ID = {&SELF-NAME}:SCREEN-VALUE

   {incl\TM-MUNIQ.i}

   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UNITS.Unit_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS.Unit_Name MAIN-WIN
ON LEAVE OF UNITS.Unit_Name IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UNITS.Unit_Parent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS.Unit_Parent MAIN-WIN
ON HELP OF UNITS.Unit_Parent IN FRAME MAIN-UPDATE-FRAME /* Parent */
OR "MOUSE-SELECT-DBLCLICK" OF {&SELF-NAME} IN FRAME MAIN-UPDATE-FRAME
DO:
   &SCOPED-DEFINE DESC-FIELD      Parent-Name
   &SCOPED-DEFINE DISPLAY-MSG     yes
   DEF VAR LC_FILT   AS CHAR      NO-UNDO.
   LC_FILT = IF Unit_Type:SCREEN-VALUE IN FRAME MAIN-UPDATE-FRAME = "yes"
                THEN "A"
                ELSE "G".
   {incl\FldHelp.i "help\unit_id.w(LC_FILT,True, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS.Unit_Parent MAIN-WIN
ON LEAVE OF UNITS.Unit_Parent IN FRAME MAIN-UPDATE-FRAME /* Parent */
DO:
   &SCOPED-DEFINE DESC-FIELD      Parent-Name
   &SCOPED-DEFINE DISPLAY-MSG     yes
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "00" THEN DO:
      Parent-Name:SCREEN-VALUE = "".
      RETURN.
   END.
   {incl\IfHelpGo.i}
   RUN lib\GetUnit.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
   {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME USERS-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME USERS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS-BRW MAIN-WIN
ON ENTRY OF USERS-BRW IN FRAME MAIN-FRAME
DO:
  DISABLE B_Add B_Delete B_Edit B_Open B_ORDER B_Reports
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS-BRW MAIN-WIN
ON VALUE-CHANGED OF USERS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE USERS THEN
      ASSIGN USERS.User_Name:VISIBLE = yes
             USERS.User_Name:SCREEN-VALUE = USERS.User_Name.
   ELSE
      USERS.User_Name:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library  */
{incl\TM-IPLib.i}                   /* ONE-TABLE TEMPLATE Library  */


{\dqprog\util\Units.msc}            /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY STURCTURE-SEL SEL-HEADER PAR-NAME ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE UNITS THEN 
    DISPLAY UNITS.Unit_Type UNITS.Unit_Status UNITS.Unit_Parent 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         STURCTURE-SEL MAIN-BRW USERS-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY Parent-Name 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE UNITS THEN 
    DISPLAY UNITS.Unit_ID UNITS.Unit_Name UNITS.Unit_Status UNITS.Unit_Type 
          UNITS.Unit_Parent 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE UNITS.Unit_ID UNITS.Unit_Name UNITS.Unit_Status UNITS.Unit_Type 
         UNITS.Unit_Parent B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-3 ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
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
     Purpose: Open Query and Set Index using the &MAIN-BY-n
  Parameters: <none>
       Notes: IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/
 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


