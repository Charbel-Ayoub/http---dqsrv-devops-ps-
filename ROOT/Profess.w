&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  root\Profess.w
      PURPOSE:  Professions Table
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE DIR              dev\<username>\

&SCOPED-DEFINE MODULE           PROFESSION

&SCOPED-DEFINE MAIN-TABLE       PROFESSION
&SCOPED-DEFINE MAIN-KEY         PROFESSION.Prof_Code
&SCOPED-DEFINE MAIN-LOG         STRING(PROFESSION.Prof_Code, ">>>>>9") + " - " + PROFESSION.Prof_Desc
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     PROFESSION.Prof_Code
&SCOPED-DEFINE MKL              PROFESSION.Prof_Code
&SCOPED-DEFINE MKOFF            PROFESSION.Prof_Code:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PROFESSION.Prof_Desc
&SCOPED-DEFINE M-DEL-MSG        "Code: " + {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"
/* &SCOPED-DEFINE BUTTONS-2     */
/* &SCOPED-DEFINE BUT2-LIST     */

&SCOPED-DEFINE MAIN-VALIDATE    root\Profess.vld
&SCOPED-DEFINE MANDATORY-LIST   PROFESSION.Prof_Desc
/* &SCOPED-DEFINE CALCULATOR-LIST   */
/* &SCOPED-DEFINE CALENDAR-LIST     */
/* &SCOPED-DEFINE CAPS-LIST         */
&SCOPED-DEFINE RETURN-LIST      PROFESSION.ProfCateg


/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LI_LEN    AS INT NO-UNDO.
DEF VAR LC_FILTER AS CHAR INIT "$C*" NO-UNDO.

DEF VAR PER-RECID   AS RECID NO-UNDO.

DEF STREAM X-STREAM.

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
&Scoped-define INTERNAL-TABLES PROFESSION PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PROFESSION.Prof_Code ~
PROFESSION.Prof_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PROFESSION NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PROFESSION NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PROFESSION
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PROFESSION


/* Definitions for BROWSE PERSONS-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-PERSONS-BRW PERSONS.PIN ~
PERSONS.Per_Title +  " "  + {incl\FullName.i} 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PERSONS-BRW 
&Scoped-define QUERY-STRING-PERSONS-BRW FOR EACH PERSONS ~
      WHERE PERSONS.Word_index CONTAINS "%P" + TRIM(STRING(PROFESS.Prof_Coe)) NO-LOCK
&Scoped-define OPEN-QUERY-PERSONS-BRW OPEN QUERY PERSONS-BRW FOR EACH PERSONS ~
      WHERE PERSONS.Word_index CONTAINS "%P" + TRIM(STRING(PROFESS.Prof_Coe)) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PERSONS-BRW PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-PERSONS-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PROFESSION.WarExcl 
&Scoped-define ENABLED-TABLES PROFESSION
&Scoped-define FIRST-ENABLED-TABLE PROFESSION
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_Search ~
B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW LI_GoTo LL_ShowPersons ~
BN_Address BN_Accounts BN_Policies BN_Unpaid BN_CCards BN_Alarms B_Save 
&Scoped-Define DISPLAYED-FIELDS PROFESSION.WarExcl PROFESSION.LifeKtg ~
PROFESSION.DisKtg PROFESSION.AccKtg PROFESSION.LtdKtg PROFESSION.MedKtg ~
PROFESSION.MotorKtg PROFESSION.FrnDesc PROFESSION.ArbDesc 
&Scoped-define DISPLAYED-TABLES PROFESSION
&Scoped-define FIRST-DISPLAYED-TABLE PROFESSION
&Scoped-Define DISPLAYED-OBJECTS LI_GoTo LL_ShowPersons ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,ButtonsList,List-6                       */
&Scoped-define List-1 PROFESSION.WarExcl PROFESSION.LifeKtg ~
PROFESSION.DisKtg PROFESSION.AccKtg PROFESSION.LtdKtg PROFESSION.MedKtg ~
PROFESSION.MotorKtg ORDER-FILL PROFESSION.FrnDesc PROFESSION.ArbDesc 
&Scoped-define List-2 PROFESSION.Prof_Desc PROFESSION.FrnDesc ~
PROFESSION.ArbDesc PROFESSION.ProfCateg PROFESSION.LifeKtg ~
PROFESSION.DisKtg PROFESSION.LtdKtg PROFESSION.AccKtg PROFESSION.MedKtg ~
PROFESSION.MotorKtg PROFESSION.WarExcl 
&Scoped-define ButtonsList BN_Address BN_Accounts BN_Policies BN_Unpaid ~
BN_CCards BN_Alarms B_Save 
&Scoped-define List-6 BN_Address BN_Accounts BN_Policies BN_Unpaid ~
BN_CCards BN_Alarms B_Save 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_Accounts 
     LABEL "Accou&nts":L 
     SIZE 15.6 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Address 
     LABEL "&Addresses...":L 
     SIZE 15.6 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Alarms 
     LABEL "&Black-List":L 
     SIZE 15.6 BY 1.14 TOOLTIP "Black List Information"
     FONT 4.

DEFINE BUTTON BN_CCards 
     LABEL "Cr&edit Cards":L 
     SIZE 15.6 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Policies 
     LABEL "&Policies":L 
     SIZE 15.6 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Unpaid 
     LABEL "&Unpaid":L 
     SIZE 15.6 BY 1.14
     FONT 4.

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

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Persons".

DEFINE BUTTON B_Search 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U
     LABEL "Search":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE iAdded AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 15.2 BY .62 TOOLTIP "Nbr. of Persons Added"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_GoTo AS INTEGER FORMAT ">>>>>9":U INITIAL 0 
     LABEL "&Go to" 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 12.2 BY .62
     BGCOLOR 8 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 112.6 BY 9.76.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.2 BY 6.14.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 112.8 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_ShowPersons AS LOGICAL INITIAL yes 
     LABEL "Show Persons" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.6 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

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

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.8 BY 1.81.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 90.4 BY 5.62.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 53.8 BY 7.76.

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
      PROFESSION SCROLLING.

DEFINE QUERY PERSONS-BRW FOR 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PROFESSION.Prof_Code COLUMN-LABEL " C  o  d  e" FORMAT ">>>>>>>9":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 8
      PROFESSION.Prof_Desc FORMAT "X(75)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 89.8 BY 7.43
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE PERSONS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PERSONS-BRW MAIN-WIN _STRUCTURED
  QUERY PERSONS-BRW DISPLAY
      PERSONS.PIN COLUMN-LABEL " Person PIN" FORMAT ">>>>>>>9":U
      PERSONS.Per_Title +  " "  + {incl\FullName.i} COLUMN-LABEL "Full Name" FORMAT "X(75)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 93.4 BY 8.76
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_Search AT ROW 1.52 COL 26.8 HELP
          "Find Profession"
     B_ORDER AT ROW 1.52 COL 91.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 97 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 102.6 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 108.2 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.43 COL 2.4 HELP
          "Select Profession"
     PROFESSION.WarExcl AT ROW 8.81 COL 97
          VIEW-AS TOGGLE-BOX
          SIZE 16.4 BY .62 TOOLTIP "War Coverage is Excluded"
          FGCOLOR 4 FONT 4
     LI_GoTo AT ROW 9.76 COL 100.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_ShowPersons AT ROW 12.76 COL 3.8
     PERSONS-BRW AT ROW 13.57 COL 3.8
     BN_Address AT ROW 13.57 COL 98.4 HELP
          "Person's Addresses"
     BN_Accounts AT ROW 14.76 COL 98.4 HELP
          "Person's Accounts"
     BN_Policies AT ROW 15.95 COL 98.4 HELP
          "Person's Insurance Portfolio"
     BN_Unpaid AT ROW 17.14 COL 98.4 HELP
          "Unpaid Premiums"
     BN_CCards AT ROW 18.38 COL 98.4 HELP
          "Person's Credit Cards"
     BN_Alarms AT ROW 19.57 COL 98.4 HELP
          "Alarming Information"
     B_Save AT ROW 20.76 COL 98.4 HELP
          "Save Persons List"
     PROFESSION.LifeKtg AT ROW 3.81 COL 105.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 5.6 BY .62
          BGCOLOR 0 FGCOLOR 14 
     PROFESSION.DisKtg AT ROW 4.48 COL 105.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 5.6 BY .62
          BGCOLOR 0 FGCOLOR 14 
     PROFESSION.AccKtg AT ROW 5.14 COL 105.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 5.6 BY .62
          BGCOLOR 0 FGCOLOR 14 
     PROFESSION.LtdKtg AT ROW 5.81 COL 105.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 5.6 BY .62
          BGCOLOR 0 FGCOLOR 14 
     PROFESSION.MedKtg AT ROW 6.48 COL 105.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 5.6 BY .62
          BGCOLOR 0 FGCOLOR 14 
     PROFESSION.MotorKtg AT ROW 7.14 COL 105.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 5.6 BY .62
          BGCOLOR 0 FGCOLOR 14 
     ORDER-FILL AT ROW 11 COL 100.8 COLON-ALIGNED NO-LABEL
     PROFESSION.FrnDesc AT ROW 11.05 COL 11.8 COLON-ALIGNED FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 78.4 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PROFESSION.ArbDesc AT ROW 11.81 COL 11.8 COLON-ALIGNED FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 78.4 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     iAdded AT ROW 22 COL 96.4 COLON-ALIGNED NO-LABEL
     RECT-10 AT ROW 13.05 COL 2.4
     RECT-9 AT ROW 3.52 COL 92.8
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     " U/W Category" VIEW-AS TEXT
          SIZE 17.4 BY .62 AT ROW 3.19 COL 94
          FGCOLOR 0 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116 BY 22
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
         AT COL 19.2 ROW 3.64
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     PROFESSION.Prof_Code AT ROW 1.29 COL 14.6 COLON-ALIGNED FORMAT ">>>>>9"
          VIEW-AS FILL-IN 
          SIZE 11.4 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     PROFESSION.Prof_Desc AT ROW 3.19 COL 7.4 DEBLANK  AUTO-RETURN 
          LABEL "English" FORMAT "X(50)"
          VIEW-AS FILL-IN 
          SIZE 74.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PROFESSION.FrnDesc AT ROW 4.33 COL 14.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 74.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PROFESSION.ArbDesc AT ROW 5.48 COL 14.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 74.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PROFESSION.ProfCateg AT ROW 6.81 COL 16.6
          LABEL "Category of Professions"
          VIEW-AS TOGGLE-BOX
          SIZE 26.6 BY .81
          FGCOLOR 1 FONT 4
     PROFESSION.LifeKtg AT ROW 8.81 COL 52.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PROFESSION.DisKtg AT ROW 9.95 COL 52.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PROFESSION.LtdKtg AT ROW 11.1 COL 52.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PROFESSION.AccKtg AT ROW 12.19 COL 52.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PROFESSION.MedKtg AT ROW 13.33 COL 52.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PROFESSION.MotorKtg AT ROW 14.48 COL 52.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PROFESSION.WarExcl AT ROW 14.86 COL 73.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.4 BY .86 TOOLTIP "War Coverage is Excluded?"
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 19.95 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.95 COL 20.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.95 COL 60.4
     BN_Prev_Main AT ROW 19.95 COL 66
     BN_Next_Main AT ROW 19.95 COL 71.6
     BN_Last_Main AT ROW 19.95 COL 77.2
     B_HELP_MAIN AT ROW 19.95 COL 84 HELP
          "Help"
     RECT-11 AT ROW 2.71 COL 2.6
     RECT-8 AT ROW 8.24 COL 39.2
     RECT-1 AT ROW 19.71 COL 2.6
     " Description in" VIEW-AS TEXT
          SIZE 14.4 BY .67 AT ROW 2.43 COL 4.2
          FONT 4
     " U/writing Categories" VIEW-AS TEXT
          SIZE 20.6 BY .62 AT ROW 7.91 COL 41.6
          FGCOLOR 0 FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116 BY 22
         FONT 8
         TITLE "Profession":L.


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
         TITLE              = "Professions"
         COLUMN             = 5
         ROW                = 2.14
         HEIGHT             = 22
         WIDTH              = 116
         MAX-HEIGHT         = 22
         MAX-WIDTH          = 119.2
         VIRTUAL-HEIGHT     = 22
         VIRTUAL-WIDTH      = 119.2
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
/* BROWSE-TAB PERSONS-BRW LL_ShowPersons MAIN-FRAME */
/* SETTINGS FOR FILL-IN PROFESSION.AccKtg IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PROFESSION.ArbDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR BUTTON BN_Accounts IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR BUTTON BN_Address IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR BUTTON BN_Alarms IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR BUTTON BN_CCards IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR BUTTON BN_Policies IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR BUTTON BN_Unpaid IN FRAME MAIN-FRAME
   5 6                                                                  */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PROFESS-MAIN".

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR FILL-IN PROFESSION.DisKtg IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PROFESSION.FrnDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN iAdded IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iAdded:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN PROFESSION.LifeKtg IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PROFESSION.LtdKtg IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PROFESSION.MedKtg IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PROFESSION.MotorKtg IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE PERSONS-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PERSONS-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PROFESSION.WarExcl IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN PROFESSION.AccKtg IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PROFESSION.ArbDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PROFESS-FORM".

/* SETTINGS FOR FILL-IN PROFESSION.DisKtg IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PROFESSION.FrnDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PROFESSION.LifeKtg IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PROFESSION.LtdKtg IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PROFESSION.MedKtg IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PROFESSION.MotorKtg IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX PROFESSION.ProfCateg IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PROFESSION.Prof_Code IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN PROFESSION.Prof_Desc IN FRAME MAIN-UPDATE-FRAME
   ALIGN-L 2 EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PROFESSION.WarExcl IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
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
     _TblList          = "ims.PROFESSION"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.PROFESSION.Prof_Code
"PROFESSION.Prof_Code" " C  o  d  e" ">>>>>>>9" "integer" ? 4 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PROFESSION.Prof_Desc
"PROFESSION.Prof_Desc" ? "X(75)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PERSONS-BRW
/* Query rebuild information for BROWSE PERSONS-BRW
     _TblList          = "ims.PERSONS"
     _Where[1]         = "PERSONS.Word_index CONTAINS ""%P"" + TRIM(STRING(PROFESS.Prof_Coe))"
     _FldNameList[1]   > ims.PERSONS.PIN
"PERSONS.PIN" " Person PIN" ">>>>>>>9" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"PERSONS.Per_Title +  "" ""  + {incl\FullName.i}" "Full Name" "X(75)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE PERSONS-BRW */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Profession */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Accounts MAIN-WIN
ON CHOOSE OF BN_Accounts IN FRAME MAIN-FRAME /* Accounts */
DO:
  RUN Hide_Frames.
  RUN acc\gl\accounts.w (PER-RECID, MAIN-WIN).
  RUN Show_MAIN_FRAME.
  APPLY "ENTRY" TO PERSONS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Address MAIN-WIN
ON CHOOSE OF BN_Address IN FRAME MAIN-FRAME /* Addresses... */
DO:
  RUN Hide_Frames.
  RUN root\address.w (PER-RECID, MAIN-WIN, no).
  RUN Show_MAIN_FRAME.
  APPLY "ENTRY" TO PERSONS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Alarms
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Alarms MAIN-WIN
ON CHOOSE OF BN_Alarms IN FRAME MAIN-FRAME /* Black-List */
DO:
  RUN Hide_Frames.
  RUN root\BlackList.w (PER-RECID, MAIN-WIN).
  RUN Show_MAIN_FRAME.
  APPLY "VALUE-CHANGED" TO PERSONS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_CCards
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_CCards MAIN-WIN
ON CHOOSE OF BN_CCards IN FRAME MAIN-FRAME /* Credit Cards */
DO:
  RUN Hide_Frames.
  RUN acc\CrCards.w (PER-RECID, MAIN-WIN).
  RUN Show_MAIN_FRAME.
  APPLY "ENTRY" TO PERSONS-BRW.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BN_Policies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Policies MAIN-WIN
ON CHOOSE OF BN_Policies IN FRAME MAIN-FRAME /* Policies */
DO:
  ASSIGN MAIN-WIN:VISIBLE = no
         LC_Work = "H," + TRIM(STRING(PERSONS.PIN,">>>>>>>>9")).
  RUN insur\PolCom.w (LC_Work).
  ASSIGN MAIN-WIN:VISIBLE = yes
         CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  APPLY "ENTRY" TO PERSONS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BN_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Unpaid MAIN-WIN
ON CHOOSE OF BN_Unpaid IN FRAME MAIN-FRAME /* Unpaid */
DO:
  IF CAN-FIND (FIRST UNPAID WHERE UNPAID.PIN = PERSONS.PIN) THEN DO:
     RUN insur\UnpPIN.w (PERSONS.PIN, MAIN-WIN).
     ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  END.
  ELSE DO:
     MESSAGE "No Unpaid Record was Found for Selected Entity"
        VIEW-AS ALERT-BOX INFORMATION.
  END.
  APPLY "ENTRY" TO PERSONS-BRW.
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
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SavePersons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Search MAIN-WIN
ON CHOOSE OF B_Search IN FRAME MAIN-FRAME /* Search */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
         LC_RETURN                  = "".
  RUN help\Profess.w(False, INPUT-OUTPUT LC_RETURN).
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO:
     FIND PROFESSION 
               WHERE PROFESSION.Prof_Code = INTEGER(ENTRY(1,LC_RETURN)) 
                  NO-LOCK NO-ERROR.
     ASSIGN MAIN-REC = RECID(PROFESSION).
     REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
     APPLY "ENTRY" TO MAIN-BRW.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_GoTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_GoTo MAIN-WIN
ON LEAVE OF LI_GoTo IN FRAME MAIN-FRAME /* Go to */
DO:
   ASSIGN LI_GoTo.
   FIND FIRST PROFESSION WHERE PROFESSION.Prof_Code >= LI_GoTo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PROFESSION THEN DO:
      FIND LAST PROFESSION NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PROFESSION THEN RETURN.
   END.
   ASSIGN MAIN-REC = RECID(PROFESSION).
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_GoTo MAIN-WIN
ON RETURN OF LI_GoTo IN FRAME MAIN-FRAME /* Go to */
DO:
  APPLY "LEAVE" TO SELF.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ShowPersons
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowPersons MAIN-WIN
ON VALUE-CHANGED OF LL_ShowPersons IN FRAME MAIN-FRAME /* Show Persons */
DO:
   ASSIGN {&SELF-NAME}.
   DISABLE {&ButtonsList} WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
   DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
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
   IF AVAILABLE PROFESSION THEN DO:
      IF LL_ShowPersons THEN DO:
         OPEN QUERY PERSONS-BRW
                FOR EACH PERSONS WHERE PERSONS.Word_index CONTAINS "%P" + TRIM(STRING(PROFESSION.Prof_Code)) NO-LOCK.
         DISPLAY PERSONS-BRW WITH FRAME MAIN-FRAME.
         ENABLE  PERSONS-BRW WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         CLOSE QUERY PERSONS-BRW.
         HIDE PERSONS-BRW IN FRAME MAIN-FRAME.
      END.
      ASSIGN LI_GoTo = PROFESSION.Prof_Code.
      DISPLAY LI_GoTo
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      CLOSE QUERY PERSONS-BRW.
      HIDE PERSONS-BRW IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PERSONS-BRW
&Scoped-define SELF-NAME PERSONS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS-BRW MAIN-WIN
ON ENTRY OF PERSONS-BRW IN FRAME MAIN-FRAME
DO:
  DISABLE B_Add B_Delete B_Edit B_Open 
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS-BRW MAIN-WIN
ON VALUE-CHANGED OF PERSONS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PERSONS THEN DO:
      ASSIGN PER-RECID = RECID(PERSONS).
      ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PROFESSION.Prof_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROFESSION.Prof_Code MAIN-WIN
ON LEAVE OF PROFESSION.Prof_Code IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.Prof_Code = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PROFESSION.Prof_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROFESSION.Prof_Desc MAIN-WIN
ON LEAVE OF PROFESSION.Prof_Desc IN FRAME MAIN-UPDATE-FRAME /* English */
DO:
   IF INDEX({&SELF-NAME}:SCREEN-VALUE, ",") > 0 THEN DO:
      MESSAGE "Please avoid using Commas (,) in Description."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PROFESSION.WarExcl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROFESSION.WarExcl MAIN-WIN
ON VALUE-CHANGED OF PROFESSION.WarExcl IN FRAME MAIN-FRAME /* Exclude War */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{root\Profess.msc}                  /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY LI_GoTo LL_ShowPersons ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PROFESSION THEN 
    DISPLAY PROFESSION.WarExcl PROFESSION.LifeKtg PROFESSION.DisKtg 
          PROFESSION.AccKtg PROFESSION.LtdKtg PROFESSION.MedKtg 
          PROFESSION.MotorKtg PROFESSION.FrnDesc PROFESSION.ArbDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Search B_ORDER B_Reports B_HELP 
         Btn_Done MAIN-BRW PROFESSION.WarExcl LI_GoTo LL_ShowPersons BN_Address 
         BN_Accounts BN_Policies BN_Unpaid BN_CCards BN_Alarms B_Save 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE PROFESSION THEN 
    DISPLAY PROFESSION.Prof_Code PROFESSION.Prof_Desc PROFESSION.FrnDesc 
          PROFESSION.ArbDesc PROFESSION.ProfCateg PROFESSION.LifeKtg 
          PROFESSION.DisKtg PROFESSION.LtdKtg PROFESSION.AccKtg 
          PROFESSION.MedKtg PROFESSION.MotorKtg PROFESSION.WarExcl 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PROFESSION.Prof_Desc PROFESSION.FrnDesc PROFESSION.ArbDesc 
         PROFESSION.ProfCateg PROFESSION.LifeKtg PROFESSION.DisKtg 
         PROFESSION.LtdKtg PROFESSION.AccKtg PROFESSION.MedKtg 
         PROFESSION.MotorKtg PROFESSION.WarExcl B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SavePersons MAIN-WIN 
PROCEDURE SavePersons :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed  AS LOG        NO-UNDO.
DEF VAR cImportFile AS CHAR       NO-UNDO.

DO WITH FRAME MAIN-FRAME.
   ASSIGN FileName   = "Persons.pin".
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Enter FileName to Save"
                 FILTERS "Persons PINs (*.pin)"  "*.pin"
                 INITIAL-DIR "c:\ims"
                 UPDATE OK_Pressed
                 RETURN-TO-START-DIR
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN NO-APPLY.
   ASSIGN cImportFile = LC(FileName).
   IF cImportFile <> "" THEN DO:
      IF ENTRY(2,cImportFile,".") <> "pin" THEN DO:
         MESSAGE "Invalid File type!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   IF SEARCH(cImportFile) <> ? THEN DO:
      LL_Work = ?.
      MESSAGE "File:" cImportFile "Already Exists," SKIP(1)
              "Would you like to Overwrite Data?" SKIP(1)
              "a NO answer will APPEND to Existing data." SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF LL_Work = ? THEN RETURN "ERROR".
   END.
   LI_Work = 0.
   IF LL_Work THEN DO:
      OUTPUT STREAM X-STREAM TO VALUE(cImportFile).
      iAdded = 0.
   END.
   ELSE DO:
      OUTPUT STREAM X-STREAM TO VALUE(cImportFile) APPEND.
   END.
   GET FIRST PERSONS-BRW.
   DO WHILE AVAILABLE PERSONS:
      EXPORT STREAM X-STREAM PERSONS.PIN.
      ASSIGN iAdded = iAdded + 1
             lI_Work = LI_Work + 1.
      DISPLAY iAdded WITH FRAME MAIN-FRAME.
      GET NEXT PERSONS-BRW.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   MESSAGE TRIM(STRING(LI_Work)) "Persons were Added to:" cImportFile SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".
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

