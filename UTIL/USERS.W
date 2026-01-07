&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  \dqprog\util\Users.w
      PURPOSE:  System Users Maintenance
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           USERS

&SCOPED-DEFINE MAIN-TABLE       USERS
&SCOPED-DEFINE MAIN-KEY         USERS.User_ID
&SCOPED-DEFINE MAIN-LOG         USERS.User_ID
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        BY USERS.User_ID
&SCOPED-DEFINE MAIN-BY-2        BY USERS.User_NO
&SCOPED-DEFINE MAIN-BY-3        BY USERS.Unit_ID
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     User_No Created Login_Date Login_Time Logoff_Date Logoff_Time UNIT-NAME SEL-Units ~
USERS.PwdChanged USERS.PwdGrpLogin
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          USERS.User_Name
&SCOPED-DEFINE M-DEL-MSG        "User ID: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
/* &SCOPED-DEFINE BUTTONS-2     */
/* &SCOPED-DEFINE BUT2-LIST     */

/* DQ-CHANGE - The MAIN-VALIDATE is an include file for TABLE Validation
   on OK Button, UNCOMMENT and use if REQUIRED...
&SCOPED-DEFINE MAIN-VALIDATE    
*/

/* DQ-CHANGE - The MANDATORY-LIST is a SPACE separated list of fields in 
   BOTH the MAIN-UPDATE-FRAME and CHILD-UPDATE-FRAME that must not be left
   empty when OK Button is Pressed */
&SCOPED-DEFINE MANDATORY-LIST Unit_ID User_Id User_Name


/* DQ-CHANGE - The CALCULATOR-LIST is a COMMA separated list of NUMERIC fields 
   where HELP will invoke the util\Calc.w program
&SCOPED-DEFINE CALCULATOR-LIST
*/

/* DQ-CHANGE - The CALENDAR-LIST is a COMMA separated list of DATE fields 
   where HELP will invoke the util\Calendar.w program
&SCOPED-DEFINE CALENDAR-LIST
*/

/* DQ-CHANGE - The CAPS-LIST is a COMMA separated list of fields in 
   BOTH the MAIN-UPDATE-FRAME and CHILD-UPDATE-FRAME that will be changed
   to CAPS on ANY PRINTABLE */
&SCOPED-DEFINE CAPS-LIST      USERS.User_Id


/* DQ-CHANGE - The RETURN-LIST is a COMMA separated list of fields of type
   CHECKBOX, RADIO-BUTTONS or COMBO-BOX that will move ON RETURN */
&SCOPED-DEFINE RETURN-LIST    USERS.Language



/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 3
       LC_ORDLST_MAIN        = "User ID,1,User No,2,Department,3".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_USERID LIKE USERS.User_ID.
DEF VAR LC_SignLevels  AS CHAR  NO-UNDO.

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
&Scoped-define INTERNAL-TABLES USERS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW USERS.User_Id USERS.User_Name ~
USERS.User_No USERS.Unit_ID USERS.Level USERS.UserSCode USERS.Login_Date ~
USERS.Login_Time USERS.Logoff_Date USERS.Logoff_Time 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH USERS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH USERS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW USERS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW USERS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS USERS.MenuType USERS.Language ~
USERS.RemoteAccess 
&Scoped-define ENABLED-TABLES USERS
&Scoped-define FIRST-ENABLED-TABLE USERS
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW Bn_ResetPwd 
&Scoped-Define DISPLAYED-FIELDS USERS.MenuType USERS.Language ~
USERS.RemoteAccess USERS.Auto_Login USERS.Auto_Quit USERS.Created 
&Scoped-define DISPLAYED-TABLES USERS
&Scoped-define FIRST-DISPLAYED-TABLE USERS
&Scoped-Define DISPLAYED-OBJECTS DEP-NAME ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 USERS.MenuType USERS.Language USERS.RemoteAccess ~
DEP-NAME USERS.Auto_Login USERS.Auto_Quit USERS.Created ORDER-FILL 
&Scoped-define List-2 USERS.User_Name USERS.Language USERS.MenuType ~
USERS.RemoteAccess USERS.Level USERS.UserSCode USERS.Unit_ID ~
USERS.Auto_Login SEL-Agencies USERS.Auto_Quit 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ResetPwd 
     IMAGE-UP FILE "icons\keys1":U
     LABEL "&Reset Password":L 
     SIZE 8.4 BY 2.1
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

DEFINE VARIABLE DEP-NAME AS CHARACTER FORMAT " X(256)":U 
     LABEL "Department" 
      VIEW-AS TEXT 
     SIZE 57.2 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
     LABEL "Order" 
      VIEW-AS TEXT 
     SIZE 28.6 BY .62
     FGCOLOR 7  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.6 BY 4.05.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.8 BY 3.

DEFINE RECTANGLE RECT-77
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.2 BY 3.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.2 BY 1.86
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

DEFINE VARIABLE UNIT-NAME AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 59.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 1.91.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.4 BY 3.91.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.8 BY 3.1.

DEFINE RECTANGLE RECT-75
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.8 BY 3.1.

DEFINE RECTANGLE RECT-76
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14 BY 6.95.

DEFINE RECTANGLE RECT-78
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.6 BY 6.95.

DEFINE VARIABLE SEL-Agencies AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 12.2 BY 6.43
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SEL-Units AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 12.2 BY 6.43
     FGCOLOR 1  NO-UNDO.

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
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      USERS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      USERS.User_Id COLUMN-LABEL "User ID" FORMAT "X(14)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      USERS.User_Name COLUMN-LABEL "User Name" FORMAT "X(28)":U
            COLUMN-FONT 4
      USERS.User_No COLUMN-LABEL "User No" FORMAT ">>>>>9":U COLUMN-FGCOLOR 4
      USERS.Unit_ID COLUMN-LABEL "Unit" FORMAT "XX":U
      USERS.Level COLUMN-LABEL "Lvl" FORMAT ">9":U
      USERS.UserSCode COLUMN-LABEL "S" FORMAT "X(1)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      USERS.Login_Date COLUMN-LABEL "Login Date" FORMAT "99/99/9999":U
      USERS.Login_Time COLUMN-LABEL "Time in" FORMAT "x(10)":U
      USERS.Logoff_Date COLUMN-LABEL "Logged out" FORMAT "99/99/9999":U
      USERS.Logoff_Time COLUMN-LABEL "Time out" FORMAT "x(10)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 117 BY 12.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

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
     RECT-3 AT ROW 5.48 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 30.01 ROW 3.88
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     USERS.User_Id AT ROW 1.29 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(12)"
          VIEW-AS FILL-IN 
          SIZE 22.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     USERS.User_No AT ROW 1.29 COL 70.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     USERS.User_Name AT ROW 2.38 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 66 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     USERS.Language AT ROW 3.1 COL 85.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "English", "0":U,
"French", "1":U,
"Arabic", "2":U
          SIZE 11.2 BY 2.48
          FGCOLOR 1 FONT 4
     USERS.MenuType AT ROW 3.1 COL 101.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standard", "S":U,
"Tree View", "T":U
          SIZE 14.4 BY 2.29
          FGCOLOR 1 FONT 4
     USERS.RemoteAccess AT ROW 3.71 COL 17.6
          VIEW-AS TOGGLE-BOX
          SIZE 19.4 BY .62
          FGCOLOR 1 FONT 4
     USERS.Level AT ROW 4.62 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     USERS.UserSCode AT ROW 4.62 COL 48.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Signature" FORMAT "X(1)"
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     USERS.Unit_ID AT ROW 5.71 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XX"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     UNIT-NAME AT ROW 5.71 COL 21.8 COLON-ALIGNED NO-LABEL
     USERS.Auto_Login AT ROW 6.95 COL 48.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SEL-Units AT ROW 7.52 COL 3.6 HELP
          "Units where User have Access" NO-LABEL
     SEL-Agencies AT ROW 7.52 COL 17.4 HELP
          "Agencies where User have Access" NO-LABEL
     USERS.Auto_Quit AT ROW 8.1 COL 48.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 18.05 COL 3.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.05 COL 19.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.05 COL 52.6
     BN_Prev_Main AT ROW 18.05 COL 58.2
     BN_Next_Main AT ROW 18.05 COL 63.8
     BN_Last_Main AT ROW 18.05 COL 69.4
     B_HELP_MAIN AT ROW 18.05 COL 76.4 HELP
          "Help"
     USERS.Created AT ROW 10.52 COL 48.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 4 
     USERS.PwdChanged AT ROW 10.52 COL 102.2 COLON-ALIGNED
          LABEL "Password Last Changed on"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Date of Last Password Change"
          FGCOLOR 4 
     USERS.PwdGrpLogin AT ROW 11.19 COL 102.2 COLON-ALIGNED FORMAT ">>>,>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "#Times user can still Login using Current Password"
          FGCOLOR 4 
     USERS.Login_Date AT ROW 12.67 COL 48.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 4 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.6 BY 19.95
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     USERS.Login_Time AT ROW 12.67 COL 63.2 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 17 BY .62
          FGCOLOR 4 
     USERS.Logoff_Date AT ROW 13.33 COL 48.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 4 
     USERS.Logoff_Time AT ROW 13.33 COL 63.2 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 17 BY .62
          FGCOLOR 4 
     RECT-1 AT ROW 17.76 COL 2.6
     RECT-78 AT ROW 7.24 COL 16.2
     RECT-76 AT ROW 7.24 COL 2.6
     RECT-75 AT ROW 2.67 COL 99
     RECT-74 AT ROW 2.67 COL 84.2
     RECT-7 AT ROW 10.29 COL 30.4
     " Menu Type" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 2.38 COL 100.2
          FONT 4
     " Agencies" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 6.91 COL 17.4
          FONT 4
     " Units" VIEW-AS TEXT
          SIZE 5.8 BY .62 AT ROW 6.91 COL 3.8
          FONT 4
     "Last Date" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 11.95 COL 50.2
          FONT 4
     "Time" VIEW-AS TEXT
          SIZE 5.6 BY .62 AT ROW 11.95 COL 65.2
          FONT 4
     " Language" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 2.38 COL 85.2
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.6 BY 19.95
         FONT 8
         TITLE "System User":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 96.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 101.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 107.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 113 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.19 COL 2.4 HELP
          "Select User"
     USERS.MenuType AT ROW 17.1 COL 90.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standard", "S":U,
"Tree View", "T":U
          SIZE 14 BY 2.38
          FGCOLOR 1 FONT 4
     USERS.Language AT ROW 17.1 COL 107.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "English", "0":U,
"French", "1":U,
"Arabic", "2":U
          SIZE 10.8 BY 2.38
          FGCOLOR 1 FONT 4
     Bn_ResetPwd AT ROW 18.48 COL 2.8 HELP
          "Reset Selected User's Password"
     USERS.RemoteAccess AT ROW 19.81 COL 89.8
          VIEW-AS TOGGLE-BOX
          SIZE 19.6 BY .62
          FGCOLOR 1 FONT 4
     DEP-NAME AT ROW 16.91 COL 30 COLON-ALIGNED
     USERS.Auto_Login AT ROW 17.57 COL 30 COLON-ALIGNED FORMAT " >>9"
           VIEW-AS TEXT 
          SIZE 5.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     USERS.Auto_Quit AT ROW 18.24 COL 30 COLON-ALIGNED FORMAT " >>9"
           VIEW-AS TEXT 
          SIZE 5.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     USERS.Created AT ROW 18.91 COL 30 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     ORDER-FILL AT ROW 19.86 COL 30 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     MAIN-RECT AT ROW 16.67 COL 2.4
     RECT-77 AT ROW 16.67 COL 89.8
     RECT-73 AT ROW 16.67 COL 105.2
     "  Language" VIEW-AS TEXT
          SIZE 12 BY .62 AT ROW 16.33 COL 106.4
          FONT 4
     " Menu Type" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 16.33 COL 91
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.6 BY 19.95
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
         TITLE              = "System Users"
         COLUMN             = 20.4
         ROW                = 5.57
         HEIGHT             = 19.95
         WIDTH              = 120.6
         MAX-HEIGHT         = 19.95
         MAX-WIDTH          = 120.6
         VIRTUAL-HEIGHT     = 19.95
         VIRTUAL-WIDTH      = 120.6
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
/* SETTINGS FOR FILL-IN USERS.Auto_Login IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN USERS.Auto_Quit IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "USERS-MAIN".

/* SETTINGS FOR FILL-IN USERS.Created IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN DEP-NAME IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET USERS.Language IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET USERS.MenuType IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-77 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX USERS.RemoteAccess IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN USERS.Auto_Login IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN USERS.Auto_Quit IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "USERS-FORM".

/* SETTINGS FOR FILL-IN USERS.Created IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET USERS.Language IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN USERS.Level IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN USERS.Login_Date IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN USERS.Login_Time IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN USERS.Logoff_Date IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN USERS.Logoff_Time IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET USERS.MenuType IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN USERS.PwdChanged IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN USERS.PwdGrpLogin IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-75 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-76 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-78 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX USERS.RemoteAccess IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR SELECTION-LIST SEL-Agencies IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       SEL-Agencies:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

ASSIGN 
       SEL-Units:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN UNIT-NAME IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN USERS.Unit_ID IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       USERS.Unit_ID:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN USERS.UserSCode IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN USERS.User_Id IN FRAME MAIN-UPDATE-FRAME
   EXP-FORMAT                                                           */
/* SETTINGS FOR FILL-IN USERS.User_Name IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN USERS.User_No IN FRAME MAIN-UPDATE-FRAME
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
     _TblList          = "ims.USERS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.USERS.User_Id
"USERS.User_Id" "User ID" "X(14)" "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.USERS.User_Name
"USERS.User_Name" "User Name" "X(28)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.USERS.User_No
"USERS.User_No" "User No" ">>>>>9" "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.USERS.Unit_ID
"USERS.Unit_ID" "Unit" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.USERS.Level
"USERS.Level" "Lvl" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.USERS.UserSCode
"USERS.UserSCode" "S" ? "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.USERS.Login_Date
"USERS.Login_Date" "Login Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.USERS.Login_Time
"USERS.Login_Time" "Time in" "x(10)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.USERS.Logoff_Date
"USERS.Logoff_Date" "Logged out" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.USERS.Logoff_Time
"USERS.Logoff_Time" "Time out" "x(10)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* System User */
DO:
  IF LC_ACTION = "Add" THEN
     ASSIGN USERS.User_No:SCREEN-VALUE IN FRAME MAIN-UPDATE-FRAME = ""
            USERS.Created:SCREEN-VALUE IN FRAME MAIN-UPDATE-FRAME =
                        STRING(TODAY,"99/99/9999").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* System User */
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
&Scoped-define SELF-NAME Bn_ResetPwd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ResetPwd MAIN-WIN
ON CHOOSE OF Bn_ResetPwd IN FRAME MAIN-FRAME /* Reset Password */
DO:
   IF NOT GL_Develop AND
      NOT GL_Admin THEN DO:
      MESSAGE "Sorry, but you're not Allowed" SKIP
              "to Reset Users Passwords, Only" SKIP
              "the System Administrator can do so."
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   MESSAGE "This will Reset the Password of" SKIP
           "User ID:" USERS.User_Id "-" USERS.User_Name SKIP(1)
           "to BLANKS - Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Reset Password?"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   FIND USERS WHERE RECID(USERS) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE USERS THEN DO:
      MESSAGE "User Record is Currentlly Not Available!" SKIP
              "       Please, Try Sometimes Later."
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   ASSIGN USERS.Password  = ENCODE("").
   RUN DBSYSLOG IN DQ-LIB1 ("","",99,"User: " + USERS.User_ID + " Password was Reset to Blanks.").
   RUN SYSLOG IN DQ-LIB1 ("- User " + USERS.User_ID + "'s Password was Reset to Blanks.").
   FIND USERS WHERE RECID(USERS) = MAIN-REC NO-LOCK NO-ERROR.
   MESSAGE USERS.User_ID "Password was Reset to Blanks" SKIP
           "He'll be required to Enter a Non-Blank" SKIP
           "Password on his Next Login."
      VIEW-AS ALERT-BOX INFORMATION.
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


&Scoped-define SELF-NAME USERS.Language
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.Language MAIN-WIN
ON VALUE-CHANGED OF USERS.Language IN FRAME MAIN-FRAME /* Language */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME USERS.Level
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.Level MAIN-WIN
ON LEAVE OF USERS.Level IN FRAME MAIN-UPDATE-FRAME /* Level */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 90 AND
      NOT GL_Develop THEN DO:
      MESSAGE "Maximum Allowed Level is 90"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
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
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     RUN DELETE_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
     RUN ADD_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE USERS THEN DO:
      ASSIGN B_Add:SENSITIVE       = yes
             B_Delete:SENSITIVE    = yes
             B_Edit:SENSITIVE      = yes
             B_Open:SENSITIVE      = yes
             Bn_ResetPwd:SENSITIVE = yes.
      
      IF (USERS.Unit_ID = "99" OR
          USERS.User_Id = "Admin") AND NOT GL_Develop THEN
         ASSIGN B_Delete:SENSITIVE    = no 
                B_Edit:SENSITIVE      = no
                Bn_ResetPwd:SENSITIVE = no.
      IF NOT (GL_Develop OR GL_Admin) THEN
         ASSIGN B_Add:SENSITIVE       = no 
                B_Delete:SENSITIVE    = no 
                B_Edit:SENSITIVE      = no
                Bn_ResetPwd:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME USERS.MenuType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.MenuType MAIN-WIN
ON VALUE-CHANGED OF USERS.MenuType IN FRAME MAIN-FRAME /* Menu */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME USERS.RemoteAccess
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.RemoteAccess MAIN-WIN
ON VALUE-CHANGED OF USERS.RemoteAccess IN FRAME MAIN-FRAME /* Remote Access */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SEL-Agencies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Agencies MAIN-WIN
ON HELP OF SEL-Agencies IN FRAME MAIN-UPDATE-FRAME
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  IF LC_Action = "View" THEN RETURN NO-APPLY.
  
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:LIST-ITEMS
         LH_PARENT:SENSITIVE = no
         LC_RETURN = IF TRIM(LC_Return) = "" THEN "" ELSE LC_RETURN.

  RUN help\Agencies.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     ASSIGN SELF:LIST-ITEMS = IF LC_RETURN = "" THEN " " ELSE LC_RETURN
            USERS.Agencies  = LC_RETURN
            SEL-Agencies = ENTRY(1,LC_RETURN).
  END.
  DISPLAY SEL-Agencies 
     WITH FRAME MAIN-UPDATE-FRAME. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Units
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Units MAIN-WIN
ON HELP OF SEL-Units IN FRAME MAIN-UPDATE-FRAME
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  IF LC_Action = "View" THEN RETURN NO-APPLY.
  
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:LIST-ITEMS
         LH_PARENT:SENSITIVE = no
         LC_RETURN = IF TRIM(LC_Return) = "" THEN "" ELSE LC_RETURN.

  RUN help\Unit-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     ASSIGN SELF:LIST-ITEMS = IF LC_RETURN = "" THEN " " ELSE LC_RETURN
            USERS.Units     = LC_RETURN
            SEL-UNITS       = ENTRY(1,LC_RETURN).
  END.
  DISPLAY SEL-Units
     WITH FRAME MAIN-UPDATE-FRAME. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Units MAIN-WIN
ON VALUE-CHANGED OF SEL-Units IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LOOKUP("99",USERS.Units) > 0 AND NOT GL_Develop THEN DO:
      MESSAGE "You may NOT Grant Access as a Data Quest" SKIP
              "Member, Since you're not one yourself!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME USERS.Unit_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.Unit_ID MAIN-WIN
ON HELP OF USERS.Unit_ID IN FRAME MAIN-UPDATE-FRAME /* Department */
OR "MOUSE-SELECT-DBLCLICK" OF USERS.Unit_ID IN FRAME MAIN-UPDATE-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD        UNIT-NAME
  {incl\FldHelp.i "help\Unit_ID.w('D',True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.Unit_ID MAIN-WIN
ON LEAVE OF USERS.Unit_ID IN FRAME MAIN-UPDATE-FRAME /* Department */
DO:
  &SCOPED-DEFINE DESC-FIELD    UNIT-NAME
  &SCOPED-DEFINE DISPLAY-MSG   yes
  ASSIGN {&SELF-NAME}.
  {incl\IFHelpGo.i}
  RUN lib\GetUnit.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  IF {&SELF-NAME} = "99" AND
      NOT GL_Develop THEN DO:
      MESSAGE "You may not Create Users as Data Quest" SKIP
              "Members, Since you're not one yourself!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME USERS.UserSCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.UserSCode MAIN-WIN
ON LEAVE OF USERS.UserSCode IN FRAME MAIN-UPDATE-FRAME /* Signature */
DO:
   ASSIGN {&SELF-NAME} = CAPS({&SELF-NAME}:SCREEN-VALUE)
          {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
   IF {&SELF-NAME} <> "" AND
      INDEX(LC_SignLevels, {&SELF-NAME}) = 0 THEN DO:
      MESSAGE "Invalid Signature Code!" SKIP(1)
              "Valid Codes: None or [" LC_SignLevels "]" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME USERS.User_Id
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.User_Id MAIN-WIN
ON LEAVE OF USERS.User_Id IN FRAME MAIN-UPDATE-FRAME /* User ID */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.User_ID = {&SELF-NAME}:SCREEN-VALUE

   {incl\TM-MUNIQ.i}

   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME USERS.User_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL USERS.User_Name MAIN-WIN
ON ENTRY OF USERS.User_Name IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   ASSIGN SEL-Units:LIST-ITEMS = (IF LC_Action = "Edit" 
                                     THEN USERS.Units
                                     ELSE "*")
          SEL-Units = ENTRY(1,USERS.Units)
          SEL-Units:SENSITIVE = yes.
   DISPLAY SEL-Units
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
RUN lib\GetParam.p ("_SYSTEM.INI", "CHECK-SIGN-LEVELS", OUTPUT LC_SignLevels).
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{util\Users.msc}            /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY DEP-NAME ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE USERS THEN 
    DISPLAY USERS.MenuType USERS.Language USERS.RemoteAccess USERS.Auto_Login 
          USERS.Auto_Quit USERS.Created 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW USERS.MenuType USERS.Language Bn_ResetPwd USERS.RemoteAccess 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY UNIT-NAME SEL-Units SEL-Agencies 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE USERS THEN 
    DISPLAY USERS.User_Id USERS.User_No USERS.User_Name USERS.Language 
          USERS.MenuType USERS.RemoteAccess USERS.Level USERS.UserSCode 
          USERS.Unit_ID USERS.Auto_Login USERS.Auto_Quit USERS.Created 
          USERS.PwdChanged USERS.PwdGrpLogin USERS.Login_Date USERS.Login_Time 
          USERS.Logoff_Date USERS.Logoff_Time 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE USERS.User_Id USERS.User_Name USERS.Language USERS.MenuType 
         USERS.RemoteAccess USERS.Level USERS.UserSCode USERS.Unit_ID 
         USERS.Auto_Login SEL-Units SEL-Agencies USERS.Auto_Quit B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    \dqprog\util\OQ-Users.i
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
   PurPose: 
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}
  IF MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN Bn_ResetPwd:SENSITIVE = GL_Develop OR GL_Admin.
  ELSE
     ASSIGN Bn_ResetPwd:SENSITIVE = no.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

