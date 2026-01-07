&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  acc\ap\InvRefer.w
  Description:  PAyable/Receivable Invoice References
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  October 11, 1995
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           INVREFER
&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         CODES.Code
&SCOPED-DEFINE MAIN-LOG         "Invoice Reference: " + CODES.Code
&SCOPED-DEFINE MAIN-WHERE       WHERE CODES.Tbl_Name = LC_Table
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_Type1 LC_GLDesc lc_desc1 lc_desc2
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           CODES.Eng_Full
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          CODES.Eng_Full
&SCOPED-DEFINE M-DEL-MSG        "Reference: " + {&MAIN-KEY} SKIP(1) ~
    "Proceed with DELETE"

/* &SCOPED-DEFINE MAIN-VALIDATE    */

/* &SCOPED-DEFINE MANDATORY-LIST   */
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST        CODES.Code
/* &SCOPED-DEFINE RETURN-LIST      */

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_Table         AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CODES.Code CODES.Eng_Full ~
IF (CODES.Eng_Short =  "" ) THEN ("") ELSE (String(CODES.Eng_Short,"XX-XXX-XX.X")) ~
IF (CODES.Repl_With =  "yes" ) THEN ("yes") ELSE ("") ~
IF (CODES.Frn_Short =  "" ) THEN ("") ELSE (String(CODES.Frn_Short,"XX-XXX")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = LC_Table NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done LC_Type MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Type 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 CODES.Eng_Full LC_DefGLNo LL_FixedGL LC_GLBegins ~
LL_Terms LC_DefGLNo-2 LC_GLDesc-2 Lc_desc1 Lc_desc2 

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
     VIEW-AS FILL-IN 
     SIZE 4 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Payable", "P",
"Receivable", "R"
     SIZE 43.2 BY .81 TOOLTIP "Select Invoice Type"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 87.2 BY 1.86
     BGCOLOR 8 .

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

DEFINE VARIABLE LC_DefGLNo AS CHARACTER FORMAT "XX-XXX-XX.X":U 
     LABEL "Default G/L" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_DefGLNo-2 AS CHARACTER FORMAT "XX-XXX-XX.X":U 
     LABEL "G/L" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Lc_desc1 AS CHARACTER FORMAT "X(256)":U INITIAL "Enter the corresponding G/Ledger Account where Advances should" 
      VIEW-AS TEXT 
     SIZE 71.6 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_desc2 AS CHARACTER FORMAT "X(256)":U INITIAL "be placed?" 
      VIEW-AS TEXT 
     SIZE 14.2 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLBegins AS CHARACTER FORMAT "XX XXX":U 
     LABEL "G/L must Begin with" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_GLDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLDesc-2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Type1 AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Payable", "P",
"Receivable", "R"
     SIZE 39.2 BY .91 TOOLTIP "Invoice type"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.4 BY 1.81.

DEFINE VARIABLE LL_FixedGL AS LOGICAL INITIAL no 
     LABEL "G/Ledger Cannot be Changed by User" 
     VIEW-AS TOGGLE-BOX
     SIZE 41.2 BY .81 TOOLTIP "Fixed G/L no"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Terms AS LOGICAL INITIAL no 
     LABEL "Payable/Receivable with terms" 
     VIEW-AS TOGGLE-BOX
     SIZE 39.8 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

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
DEFINE QUERY MAIN-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CODES.Code COLUMN-LABEL "C o d e" FORMAT "X(8)" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CODES.Eng_Full COLUMN-LABEL "Reference Description" COLUMN-FONT 4
      IF (CODES.Eng_Short =  "" ) THEN ("") ELSE (String(CODES.Eng_Short,"XX-XXX-XX.X")) COLUMN-LABEL "Default G/L" FORMAT "X(13)"
      IF (CODES.Repl_With =  "yes" ) THEN ("yes") ELSE ("") COLUMN-LABEL "Fixed" FORMAT "X(4)"
      IF (CODES.Frn_Short =  "" ) THEN ("") ELSE (String(CODES.Frn_Short,"XX-XXX")) COLUMN-LABEL "G/L Begins" FORMAT "X(7)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 87.2 BY 12.1
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_Type1 AT ROW 1.19 COL 16.4 NO-LABEL
     CODES.Code AT ROW 2.52 COL 14 COLON-ALIGNED HELP
          "Enter Exclusion Code" DEBLANK  AUTO-RETURN 
          LABEL "Code" FORMAT "X(4)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CODES.Eng_Full AT ROW 3.81 COL 14 COLON-ALIGNED HELP
          "Exclusion Description" DEBLANK  AUTO-RETURN 
          LABEL "Description" FORMAT "X(40)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 69.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_DefGLNo AT ROW 5.1 COL 14 COLON-ALIGNED HELP
          "Default G/L No (Leave Blank if no Default exists)" DEBLANK  AUTO-RETURN 
     LC_GLDesc AT ROW 5.1 COL 29 COLON-ALIGNED NO-LABEL
     LL_FixedGL AT ROW 6.38 COL 16 HELP
          "Fixed G/L no?"
     LC_GLBegins AT ROW 7.38 COL 47.6 COLON-ALIGNED HELP
          "G/L must Begins with (Optional)" DEBLANK  AUTO-RETURN 
     LL_Terms AT ROW 8.76 COL 15.8
     LC_DefGLNo-2 AT ROW 11.48 COL 11.2 HELP
          "Default G/L No (Leave Blank if no Default exists)" DEBLANK  AUTO-RETURN 
     LC_GLDesc-2 AT ROW 11.48 COL 29 COLON-ALIGNED NO-LABEL
     B_OK_MAIN AT ROW 13.81 COL 3.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 13.81 COL 19 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 13.81 COL 55.2
     BN_Prev_Main AT ROW 13.81 COL 60.8
     BN_Next_Main AT ROW 13.81 COL 66.4
     BN_Last_Main AT ROW 13.81 COL 72
     B_HELP_MAIN AT ROW 13.81 COL 78.6 HELP
          "Help"
     Lc_desc1 AT ROW 9.76 COL 14 COLON-ALIGNED NO-LABEL
     Lc_desc2 AT ROW 10.48 COL 13.8 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 13.57 COL 2.2
     "Type:" VIEW-AS TEXT
          SIZE 6 BY .91 AT ROW 1.19 COL 9.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 89.6 BY 15.71
         FONT 8
         TITLE "Invoice Reference":L.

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
         AT COL 15.4 ROW 3.1
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 66.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 71.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 77.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 83 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.71 COL 58.8 COLON-ALIGNED NO-LABEL
     LC_Type AT ROW 3.29 COL 17.2 HELP
          "Select Invoice Type" NO-LABEL
     MAIN-BRW AT ROW 4.33 COL 2.4 HELP
          "Select Reference Code"
     "Invoice type:" VIEW-AS TEXT
          SIZE 13.8 BY .81 AT ROW 3.29 COL 2.4
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 89.6 BY 15.71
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
         TITLE              = "Payable/Receivable Invoice References"
         COLUMN             = 25.6
         ROW                = 6.62
         HEIGHT             = 15.71
         WIDTH              = 89.6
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
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Type MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "INVREFER-MAIN".

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "INVREFER-FORM".

/* SETTINGS FOR FILL-IN CODES.Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
/* SETTINGS FOR FILL-IN CODES.Eng_Full IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT EXP-HELP                                      */
/* SETTINGS FOR FILL-IN LC_DefGLNo IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_DefGLNo-2 IN FRAME MAIN-UPDATE-FRAME
   ALIGN-L 2                                                            */
/* SETTINGS FOR FILL-IN Lc_desc1 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN Lc_desc2 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_GLBegins IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_GLDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLDesc-2 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET LC_Type1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_FixedGL IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Terms IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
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
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = LC_Table"
     _FldNameList[1]   > ims.CODES.Code
"CODES.Code" "C o d e" "X(8)" "character" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Reference Description" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"IF (CODES.Eng_Short =  """" ) THEN ("""") ELSE (String(CODES.Eng_Short,""XX-XXX-XX.X""))" "Default G/L" "X(13)" ? ? ? ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"IF (CODES.Repl_With =  ""yes"" ) THEN (""yes"") ELSE ("""")" "Fixed" "X(4)" ? ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"IF (CODES.Frn_Short =  """" ) THEN ("""") ELSE (String(CODES.Frn_Short,""XX-XXX""))" "G/L Begins" "X(7)" ? ? ? ? ? ? ? no ?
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Invoice Reference */
DO:
    IF CODES.ARB_SHORT <> "" THEN
    ASSIGN LL_TERMS:CHECKED = YES
           LC_DefGlNo-2:SCREEN-VALUE = CODES.Arb_Short.
    ELSE 
    ASSIGN LL_TERMS:CHECKED = NO.

    IF LL_TERMS:CHECKED = YES THEN
    ASSIGN LC_DefGlNo-2:HIDDEN = NO
           LC_GLDesc-2:HIDDEN = NO
           LC_Desc1:HIDDEN = NO
           LC_Desc2:HIDDEN = NO.
    ELSE 
    ASSIGN LC_DefGlNo-2:HIDDEN = YES
           LC_GLDesc-2:HIDDEN = YES
           LC_Desc1:HIDDEN = YES
           LC_Desc2:HIDDEN = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Invoice Reference */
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
    {incl\TM-ADD.i}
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
  if Codes.Code:screen-value = "" 
  or Codes.Eng_Full:screen-value = ""
  or (ll_terms:checked = yes and lc_defglno-2:screen-value < "10-")  then do:
     message "Some Fields Are Still Empty" view-as alert-box. 
  end.
  else do:
  {incl\TM-OKM.i}
  end.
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
   RUN ACC\REPORTS\R-INVTYPE.p.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON LEAVE OF CODES.Code IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Tbl_Name = LC_Table AND MAIN-BUFFER.Code = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   &UNDEFINE  MAIN-UNIQUE

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DefGLNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DefGLNo MAIN-WIN
ON HELP OF LC_DefGLNo IN FRAME MAIN-UPDATE-FRAME /* Default G/L */
DO:
   LC_Work = "".
   RUN help\Chart-d.w(False, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN LC_DefGLNo:SCREEN-VALUE = STRING(ENTRY(1,LC_WORK),"99-999-99.9")
             LC_GLDesc:SCREEN-VALUE  = ENTRY(2,LC_WORK).   
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DefGLNo MAIN-WIN
ON LEAVE OF LC_DefGLNo IN FRAME MAIN-UPDATE-FRAME /* Default G/L */
DO:
   ASSIGN {&SELF-NAME}
          LC_DefGLNo = REPLACE(LC_DefGLNo, "-", "")
          LC_DefGLNo = REPLACE(LC_DefGLNo, ".", "").
   IF {&SELF-NAME} = "" THEN DO:
      ASSIGN LC_GLDesc = "".
      DISPLAY LC_GLDesc
         WITH FRAME MAIN-UPDATE-FRAME.
      RETURN.
   END.
   FIND CHART WHERE CHART.GL_No = LC_DefGLNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   DISPLAY LC_GLDesc
      WITH FRAME MAIN-UPDATE-FRAME.
   IF NOT CHART.GL_Detail THEN DO:
      MESSAGE "G/L No must be a Detail A/c!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DefGLNo-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DefGLNo-2 MAIN-WIN
ON HELP OF LC_DefGLNo-2 IN FRAME MAIN-UPDATE-FRAME /* G/L */
DO:
   LC_Work = "".
   RUN help\Chart-d.w(False, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN LC_DefGLNo-2:SCREEN-VALUE = STRING(ENTRY(1,LC_WORK),"99-999-99.9")
             LC_GLDesc-2:SCREEN-VALUE  = ENTRY(2,LC_WORK).   
   END.
   ASSIGN LC_DefGLNo-2 = LC_DefGLNo-2:SCREEN-VALUE.
   APPLY "LEAVE" TO LC_DefGLNo-2.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DefGLNo-2 MAIN-WIN
ON LEAVE OF LC_DefGLNo-2 IN FRAME MAIN-UPDATE-FRAME /* G/L */
DO:
  ASSIGN {&SELF-NAME}
          LC_DefGLNo-2 = REPLACE(LC_DefGLNo-2, "-", "")
          LC_DefGLNo-2 = REPLACE(LC_DefGLNo-2, ".", "").
   IF {&SELF-NAME} = "" THEN DO:
      ASSIGN LC_GLDesc-2 = "".
      DISPLAY LC_GLDesc-2
         WITH FRAME MAIN-UPDATE-FRAME.
      RETURN.
   END.
   FIND CHART WHERE CHART.GL_No = LC_DefGLNo-2 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   DISPLAY LC_GLDesc-2
      WITH FRAME MAIN-UPDATE-FRAME.
   IF NOT CHART.GL_Detail THEN DO:
      MESSAGE "G/L No must be a Detail A/c!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF CHART.Cur_Code <> "01" THEN DO:
      MESSAGE "G/L No must be in Local Currency!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
  ASSIGN CODES.ARB_SHORT = LC_DefGLNo-2
         CODES.ARB_Full  = "Payable/Receivable In Advance Gl_No ---------------------------------------->". 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_GLBegins
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GLBegins MAIN-WIN
ON LEAVE OF LC_GLBegins IN FRAME MAIN-UPDATE-FRAME /* G/L must Begin with */
DO:
  ASSIGN LC_GLBegins
         LC_GLBegins = REPLACE(LC_GLBegins, "-", "").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type MAIN-WIN
ON VALUE-CHANGED OF LC_Type IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LC_Table = "_INV-REFER-" + {&SELF-NAME}
          LC_Type1 = LC_Type.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LL_Terms
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Terms MAIN-WIN
ON VALUE-CHANGED OF LL_Terms IN FRAME MAIN-UPDATE-FRAME /* Payable/Receivable with terms */
DO:
    ASSIGN LC_DefGlNo-2:SCREEN-VALUE = CODES.Arb_Short.
    IF LL_TERMS:CHECKED = YES THEN 
    ASSIGN LC_DefGlNo-2:HIDDEN = NO
           LC_GLDesc-2:HIDDEN = NO
           LC_Desc1:HIDDEN = NO
           LC_Desc2:HIDDEN = NO
           LC_DefGlNo-2:SENSITIVE = YES
           LC_GLDesc-2:SENSITIVE = YES
           LC_Desc1:SENSITIVE = YES
           LC_Desc2:SENSITIVE = YES.
    ELSE 
    ASSIGN LC_DefGlNo-2:HIDDEN = YES
           LC_GLDesc-2:HIDDEN = YES
           LC_Desc1:HIDDEN = YES
           LC_Desc2:HIDDEN = YES
           CODES.Arb_Short = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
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
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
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
   {incl\TM-MNVCh.i}
   ASSIGN B_Reports:SENSITIVE = (ENTRY(1,B_REPORTS:PRIVATE-DATA) = "1") AND 
                                AVAILABLE CODES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN LC_Table = "_INV-REFER-P".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{acc\ap\InvRefer.msc}               /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY LC_Type 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done LC_Type 
         MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Type1 LC_DefGLNo LC_GLDesc LL_FixedGL LC_GLBegins LL_Terms 
          LC_DefGLNo-2 LC_GLDesc-2 Lc_desc1 Lc_desc2 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code CODES.Eng_Full 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CODES.Code CODES.Eng_Full LC_DefGLNo LL_FixedGL LC_GLBegins LL_Terms 
         LC_DefGLNo-2 LC_GLDesc-2 B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN Lc_desc1 Lc_desc2 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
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
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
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
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) OR
     (LC_FOCUS = "C" AND CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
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


