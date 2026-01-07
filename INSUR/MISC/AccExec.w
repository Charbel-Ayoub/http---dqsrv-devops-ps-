&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\misc\AccExec.w
      PURPOSE:  Accounts Executives
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           ACCEXEC

&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         CODES.Code
&SCOPED-DEFINE MAIN-LOG         SUBSTR(CODES.Code,1,8) + " - " + CODES.ENG_Full
&SCOPED-DEFINE MAIN-WHERE       WHERE CODES.Tbl_Name = "_ACC-EXEC"
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     CODES.Code CODES.Eng_Short
&SCOPED-DEFINE MKL              CODES.CODE
&SCOPED-DEFINE MKOFF            CODES.CODE:SENSITIVE = NO
&SCOPED-DEFINE M-NXT-P          CODES.ENG_Full
&SCOPED-DEFINE M-DEL-MSG        "Account Executive: " + {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"
/* &SCOPED-DEFINE BUTTONS-2     */
/* &SCOPED-DEFINE BUT2-LIST     */

&SCOPED-DEFINE MANDATORY-LIST   CODES.ENG_Full CODES.Eng_Short
/* &SCOPED-DEFINE CALCULATOR-LIST   */
/* &SCOPED-DEFINE CALENDAR-LIST     */


/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */
DEF BUFFER B-PERSONS FOR PERSONS.
DEF BUFFER B-CODES   FOR CODES.
DEF VAR cAccExec    AS CHAR  NO-UNDO.
DEF VAR lc_filename AS CHAR  NO-UNDO.
DEF VAR lc_name    AS CHAR  NO-UNDO.
DEF VAR LC_AccX    AS CHAR  NO-UNDO.
DEF VAR LC_RepFrom AS CHAR  NO-UNDO.
DEF VAR LC_Repto   AS CHAR  NO-UNDO.
DEF VAR LR_RECID   AS RECID NO-UNDO.
DEF VAR I          AS INT   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ims.CODES ims.PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ims.CODES.Code ims.CODES.Eng_Full ~
ims.CODES.Eng_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.CODES ~
      WHERE CODES.Tbl_Name = "_ACC-EXEC" NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.CODES ~
      WHERE CODES.Tbl_Name = "_ACC-EXEC" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.CODES


/* Definitions for BROWSE PER-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-PER-BRW ims.PERSONS.PIN ims.PERSONS.Gender ~
PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PER-BRW 
&Scoped-define QUERY-STRING-PER-BRW FOR EACH ims.PERSONS ~
      WHERE PERSONS.Word_index CONTAINS cAccExec NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-PER-BRW OPEN QUERY PER-BRW FOR EACH ims.PERSONS ~
      WHERE PERSONS.Word_index CONTAINS cAccExec NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-PER-BRW ims.PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-PER-BRW ims.PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-PER-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW rd_HI FL-Pin PER-BRW RECT-11 
&Scoped-Define DISPLAYED-OBJECTS rd_HI FL-Pin FL_DESC 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 ims.CODES.Eng_Full ims.CODES.Eng_Short 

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
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_AddPerson 
     IMAGE-UP FILE "P:/ICONS/handshak.ico":U
     LABEL "Link Pin" 
     SIZE 15.2 BY 2.1
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE FL-Pin AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 15.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FL_DESC AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 60.4 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 4 BY .62
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE rd_HI AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Hcp", 1,
"Others", 2
     SIZE 18.6 BY .81 TOOLTIP "Select Hospitals or Others Persons"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79 BY 2.1.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 96.8 BY 1.86
     BGCOLOR 8 .

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 80.6 BY 1.81.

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
      ims.CODES SCROLLING.

DEFINE QUERY PER-BRW FOR 
      ims.PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ims.CODES.Code COLUMN-LABEL "Account!Executive" FORMAT "X(8)":U
            WIDTH 11.6 COLUMN-FGCOLOR 4
      ims.CODES.Eng_Full COLUMN-LABEL " N a m e" FORMAT "X(50)":U
            COLUMN-FONT 4
      ims.CODES.Eng_Short COLUMN-LABEL "Region" FORMAT "XXX":U
            WIDTH 11.4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 79 BY 7.71
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.

DEFINE BROWSE PER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PER-BRW MAIN-WIN _STRUCTURED
  QUERY PER-BRW NO-LOCK DISPLAY
      ims.PERSONS.PIN COLUMN-LABEL " P I N" FORMAT ">>>>>>>9":U
            WIDTH 11.6
      ims.PERSONS.Gender COLUMN-LABEL " G" FORMAT "X(1)":U WIDTH 3
      PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family COLUMN-LABEL "Full Name" FORMAT "X(50)":U
            WIDTH 74.8 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 95.4 BY 7.86
         FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 75.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.38 COL 81.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 87 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 92.6 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.1 COL 2.2 HELP
          "Accounts Executive"
     rd_HI AT ROW 10.86 COL 3.4 NO-LABEL
     B_AddPerson AT ROW 11.1 COL 82.8 HELP
          "Link Account Executive to Pin"
     FL-Pin AT ROW 11.81 COL 1.8 COLON-ALIGNED NO-LABEL
     FL_DESC AT ROW 11.81 COL 17.8 COLON-ALIGNED NO-LABEL
     PER-BRW AT ROW 13.24 COL 2.6 HELP
          "Related Persons"
     ORDER-FILL AT ROW 1.62 COL 46.4 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.1 COL 2.4
     RECT-11 AT ROW 11.1 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 99 BY 20.43
         FONT 8.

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
         AT COL 25.4 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     ims.CODES.Code AT ROW 1.14 COL 24 COLON-ALIGNED HELP
          "Enter good number"
          LABEL "A/c Executive Code" FORMAT "X(8)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.CODES.Eng_Full AT ROW 2.29 COL 18.6 HELP
          "Good description" DEBLANK  AUTO-RETURN 
          LABEL "Name" FORMAT "X(45)"
          VIEW-AS FILL-IN 
          SIZE 65.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.CODES.Eng_Short AT ROW 3.43 COL 17.4 DEBLANK  AUTO-RETURN 
          LABEL "Region" FORMAT "999"
          VIEW-AS FILL-IN 
          SIZE 7.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 5.1 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 5.1 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 5.1 COL 52.8
     BN_Prev_Main AT ROW 5.1 COL 58.4
     BN_Next_Main AT ROW 5.1 COL 64
     BN_Last_Main AT ROW 5.1 COL 69.6
     B_HELP_MAIN AT ROW 5.1 COL 76.4 HELP
          "Help"
     RECT-1 AT ROW 4.86 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 97.8 BY 20.43
         FONT 8
         TITLE "Create Account Executive":L.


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
         TITLE              = "Link Account Executive to Persons"
         COLUMN             = 32.4
         ROW                = 9.14
         HEIGHT             = 20.43
         WIDTH              = 100
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB PER-BRW FL_DESC MAIN-FRAME */
/* SETTINGS FOR BUTTON B_AddPerson IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "AccExec-MAIN".

/* SETTINGS FOR FILL-IN FL_DESC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GOODS-FORM".

/* SETTINGS FOR FILL-IN ims.CODES.Code IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT EXP-HELP                              */
/* SETTINGS FOR FILL-IN ims.CODES.Eng_Full IN FRAME MAIN-UPDATE-FRAME
   ALIGN-L 2 EXP-LABEL EXP-FORMAT EXP-HELP                              */
/* SETTINGS FOR FILL-IN ims.CODES.Eng_Short IN FRAME MAIN-UPDATE-FRAME
   ALIGN-L 2 EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       ims.CODES.Eng_Short:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:_GOODS-EXCL".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "ORDER-HELP".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = ""_ACC-EXEC"""
     _FldNameList[1]   > ims.CODES.Code
"Code" "Account!Executive" "X(8)" "character" ? 4 ? ? ? ? no ? no no "11.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"Eng_Full" " N a m e" "X(50)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CODES.Eng_Short
"Eng_Short" "Region" "XXX" "character" ? ? ? ? ? ? no ? no no "11.4" yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PER-BRW
/* Query rebuild information for BROWSE PER-BRW
     _TblList          = "ims.PERSONS"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "PERSONS.Word_index CONTAINS cAccExec"
     _FldNameList[1]   > ims.PERSONS.PIN
"PIN" " P I N" ">>>>>>>9" "integer" ? ? ? ? ? ? no ? no no "11.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.PERSONS.Gender
"Gender" " G" ? "character" ? ? ? ? ? ? no ? no no "3" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" "" + PERSONS.Family" "Full Name" "X(50)" ? ? ? ? ? ? 4 no ? no no "74.8" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE PER-BRW */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Create Account Executive */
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


&Scoped-define SELF-NAME B_AddPerson
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_AddPerson MAIN-WIN
ON CHOOSE OF B_AddPerson IN FRAME MAIN-FRAME /* Link Pin */
DO:
  FIND B-PERSONS WHERE RECID(B-PERSONS) = LR_RECID NO-ERROR.
  IF NOT AVAILABLE B-PERSONS THEN DO:
     MESSAGE "B-PERSONS Pin Not Found !" 
      VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
  END.
  I = INDEX(B-PERSONS.Word_index,"$AX").
  IF I > 0 THEN DO:
     ASSIGN LC_AccX = SUBSTR(B-PERSONS.Word_index, i + 3)
            LC_AccX = ENTRY(1,LC_AccX," ").
     FIND B-CODES WHERE B-CODES.TBL_NAME = "_ACC-EXEC"
                  AND B-CODES.CODE = TRIM(LC_AccX) NO-LOCK NO-ERROR.
     IF NOT AVAILABLE B-CODES THEN DO:
        MESSAGE "Strange ! Deffected Account Executive" SKIP(1)
                   LC_AccX + "-" + CODES.ENG_FULL SKIP(1)
                "    Linked to this Pin," SKIP(1)
                " Would you like to Replace it ?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
        UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN "".
     END.
     ELSE DO:
        MESSAGE "Account Executive"  SKIP(1)
                LC_AccX + "-" + B-CODES.ENG_FULL SKIP(1)
                "Already Linked to this Pin," SKIP(1)
                "Would you like to Replace it ?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
        UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN "".
     END.
     LC_repfrom = "$AX" + LC_AccX.
     LC_repto =  "$AX" + CODES.CODE.
     B-PERSONS.WORD_INDEX = REPLACE(B-PERSONS.WORD_INDEX, LC_repfrom, LC_repto).
  END.
  ELSE DO:
      B-PERSONS.WORD_INDEX = B-PERSONS.WORD_INDEX + " $AX" + CODES.CODE.
  END.
  DISABLE B_AddPerson WITH FRAME main-frame.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
   LC_filename = GC_DIR + "AccExec.Prn".
   OUTPUT TO VALUE(LC_filename).
   FOR EACH B-CODES WHERE B-CODES.TBL_NAME = "_ACC-EXEC" NO-LOCK,
       EACH B-PERSONS WHERE B-PERSONS.Word_index CONTAINS "$AX" + TRIM(B-CODES.CODE)
                     AND ENTRY(1,SUBSTR(B-PERSONS.Word_index, INDEX(B-PERSONS.Word_index,"$AX") + 3), " ") = B-CODES.CODE
                     NO-LOCK:
       LC_NAME = B-PERSONS.FIRSTNAME + " " + B-PERSONS.FATHER + " " + B-PERSONS.FAMILY.
       DISPLAY B-CODES.CODE  B-PERSONS.PIN  LC_NAME FORMAT "X(50)"
               WITH FRAME XXX DOWN STREAM-IO WIDTH 100.
   END.
   OUTPUT CLOSE.
   RUN util\ViewFilD.w (LC_filename).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.CODES.Code MAIN-WIN
ON LEAVE OF ims.CODES.Code IN FRAME MAIN-UPDATE-FRAME /* A/c Executive Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.Tbl_Name = "_ACC-EXEC" ~
                AND MAIN-BUFFER.Code = {&SELF-NAME}:SCREEN-VALUE 
   {incl\TM-MUniq.i}
   ASSIGN CODES.Tbl_Name = "_ACC-EXEC".
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ims.CODES.Eng_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.CODES.Eng_Full MAIN-WIN
ON LEAVE OF ims.CODES.Eng_Full IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   IF INDEX({&SELF-NAME}:SCREEN-VALUE, ",") > 0 THEN DO:
      MESSAGE "Please avoid using Commas (,) in Description."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ims.CODES.Eng_Short
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.CODES.Eng_Short MAIN-WIN
ON HELP OF ims.CODES.Eng_Short IN FRAME MAIN-UPDATE-FRAME /* Region */
DO:
   /*{incl\FldHelp.i "help\GoodExcl.w (False, INPUT-OUTPUT LC_RETURN)"}.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.CODES.Eng_Short MAIN-WIN
ON LEAVE OF ims.CODES.Eng_Short IN FRAME MAIN-UPDATE-FRAME /* Region */
DO:
   ASSIGN CODES.Eng_Short
          .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME FL-Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-Pin MAIN-WIN
ON HELP OF FL-Pin IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_PinName
  &SCOPED-DEFINE DISPLAY-MSG       no
  DEF VAR LC_RETURN   AS CHAR          NO-UNDO.
  DEF VAR LC_DEFAULT  AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE.
        /* LL_WORK = no.   */
  IF rd_HI = 1 THEN DO:
     run Help\hospital.w(false,INPUT-OUTPUT Lc_Return).
  END.
  ELSE DO:
     run Help\PERSONS.w(false, LC_DEFAULT, INPUT-OUTPUT Lc_Return).
  END.
  IF LC_RETURN <> "" THEN DO:
     ASSIGN self:SCREEN-VALUE = ENTRY(1,LC_RETURN).
     
     ASSIGN FL_Desc:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     
     APPLY "ENTRY" TO B_AddPerson.
  END.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-Pin MAIN-WIN
ON LEAVE OF FL-Pin IN FRAME MAIN-FRAME
DO:
  ASSIGN {&self-name}.
  IF rd_HI = 1 THEN DO:
       find HOSPITAL where HOSPITAL.pin = FL-Pin no-lock no-error.
       if not available HOSPITAL then do:
                 message "HCP Pin Not Found !" view-as alert-box error.
                 apply "help" to self.
                 return no-apply.
       end.
       find b-persons where B-persons.pin = hospital.pin no-lock no-error.   
       assign FL_Desc:screen-value = b-Persons.FirstName + " " + b-Persons.Father + " " + b-Persons.Family.
  END.
  ELSE DO:
       find b-PERSONS where B-PERSONS.pin = FL-Pin no-lock no-error.
       if not available B-PERSONS then do:
                 message "Pin Not Found !" view-as alert-box error.
                 apply "help" to self.
                 return no-apply.
       end.
       assign FL_Desc:screen-value = b-Persons.FirstName + " " + b-Persons.Father + " " + b-Persons.Family.
  END.
  LR_RECID = RECID(B-PERSONS).
  ENABLE B_AddPerson WITH FRAME main-frame.
  APPLY "ENTRY" TO B_AddPerson.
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
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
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
   IF AVAILABLE CODES THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN cAccExec = "$AX" + CODES.CODE.
          /*   B_AddPerson:SENSITIVE = YES.*/
      OPEN QUERY PER-BRW
             FOR EACH PERSONS WHERE PERSONS.Word_index CONTAINS cAccExec NO-LOCK.
   END.   
   ELSE DO:
      B_AddPerson:SENSITIVE = NO.
      CLOSE QUERY PER-BRW.
   END.
   ENABLE b_reports WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rd_HI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rd_HI MAIN-WIN
ON ENTRY OF rd_HI IN FRAME MAIN-FRAME
DO:
    ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rd_HI MAIN-WIN
ON VALUE-CHANGED OF rd_HI IN FRAME MAIN-FRAME
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\misc\AccExec.msc}              /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY rd_HI FL-Pin FL_DESC 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW rd_HI FL-Pin PER-BRW RECT-11 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE ims.CODES THEN 
    DISPLAY ims.CODES.Code ims.CODES.Eng_Full ims.CODES.Eng_Short 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ims.CODES.Eng_Full ims.CODES.Eng_Short B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES        incl\void.i
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   
&ENDIF

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &UNDEFINE CHILD-OTHER-INDEXES
&ENDIF

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
       Notes: In case you wish to add a new Button then insert the
              following lines:

              IF (LC_FOCUS = "M" AND
                  MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0) OR
                 (LC_FOCUS = "C" AND 
                  CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
                 ASSIGN B_xxxx:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
                        B_yyyy:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
                        etc... .
              ELSE
                 ASSIGN B_xxxx:SENSITIVE = no
                        B_yyyy:SENSITIVE = no
                        etc... .

              where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
              if the relative Browse contains any record, otherwise it will not.
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

