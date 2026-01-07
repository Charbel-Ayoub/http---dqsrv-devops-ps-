&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-AGENCY FOR AGENCY.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  util\Stations.w
      PURPOSE:  Systm Stations
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Rana Saliba        (1st Program)
      CREATED:  August 22, 1996

============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           STATIONS

&SCOPED-DEFINE MAIN-TABLE       STATIONS
&SCOPED-DEFINE MAIN-KEY         STATIONS.Stno
&SCOPED-DEFINE MAIN-LOG         STATIONS.Stno
&SCOPED-DEFINE MAIN-WHERE       WHERE STATIONS.Stno <= LC_UpToStno AND STATIONS.IsActive = yes NO-LOCK, ~
 EACH AGENCY WHERE AGENCY.AgencyNo = STATIONS.AgencyNo
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     STATIONS.IsActive LC_Address cAgencyName
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Station: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          STATIONS.PhysAddr
&SCOPED-DEFINE MAIN-VALIDATE    \dqprog\util\Stations.vld
&SCOPED-DEFINE CAPS-LIST        STATIONS.PhysAddr
&SCOPED-DEFINE RETURN-LIST      STATIONS.AccountSettle, STATIONS.PayCash, STATIONS.CashStation, STATIONS.AcceptCash, STATIONS.CheckPayment, STATIONS.Stopped, ~
    SEL-Cur, SEL-Users

/* DQ-CHANGE -  DELETE THE NEXT LINE IF YOUR PROGRAM MAINTAINS ONE TABLE ONLY */



/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_UptoStNo AS CHAR NO-UNDO.
DEF VAR LI_Agency AS INT NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES STATIONS AGENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW STATIONS.Stno STATIONS.User_No ~
GetUserID(STATIONS.User_No) ~
(IF STATIONS.IsActive THEN (IF STATIONS.LoginDate = ? then "" else ((string(STATIONS.LoginDate,"99/99/9999") + " " + STATIONS.LoginTime))) ELSE "") ~
(IF STATIONS.IsActive THEN (IF STATIONS.LogoutDate = ? then (IF(STATIONS.LoginDate < Today) Then "- Improper Logout" Else "")  else ((string(STATIONS.LogoutDate,"99/99/9999") + " " + STATIONS.LogoutTime))) ELSE "") ~
STATIONS.CashName STATIONS.Stopped 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH STATIONS ~
      WHERE STATIONS.Stno <= LC_UpToStno ~
 AND STATIONS.IsActive = TRUE NO-LOCK, ~
      EACH AGENCY OF STATIONS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW STATIONS AGENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW STATIONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS STATIONS.CashStation STATIONS.AcceptCash ~
STATIONS.PayCash STATIONS.CheckPayment STATIONS.AccountSettle ~
AGENCY.AgencyStatus 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}CashStation ~{&FP2}CashStation ~{&FP3}~
 ~{&FP1}AcceptCash ~{&FP2}AcceptCash ~{&FP3}~
 ~{&FP1}PayCash ~{&FP2}PayCash ~{&FP3}~
 ~{&FP1}CheckPayment ~{&FP2}CheckPayment ~{&FP3}~
 ~{&FP1}AccountSettle ~{&FP2}AccountSettle ~{&FP3}
&Scoped-define ENABLED-TABLES STATIONS AGENCY
&Scoped-define FIRST-ENABLED-TABLE STATIONS
&Scoped-define SECOND-ENABLED-TABLE AGENCY
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done LL_ShowActive CB_Agency MAIN-BRW SEL-Currencies ~
SEL-Cashiers 
&Scoped-Define DISPLAYED-FIELDS STATIONS.CashStation STATIONS.AcceptCash ~
STATIONS.PayCash STATIONS.CheckPayment STATIONS.AccountSettle ~
AGENCY.AgencyStatus AGENCY.AgencyName STATIONS.PhysAddr STATIONS.CashGL_No ~
STATIONS.ChecksGL_No 
&Scoped-Define DISPLAYED-OBJECTS LL_ShowActive CB_Agency SEL-Currencies ~
SEL-Cashiers LC_LoggedUser 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL SEL-Currencies SEL-Cashiers ~
STATIONS.CashStation STATIONS.AcceptCash STATIONS.PayCash ~
STATIONS.CheckPayment STATIONS.AccountSettle AGENCY.AgencyStatus ~
LC_LoggedUser AGENCY.AgencyName STATIONS.PhysAddr STATIONS.CashGL_No ~
STATIONS.ChecksGL_No 
&Scoped-define List-2 STATIONS.PhysAddr STATIONS.Adr_Seq STATIONS.AgencyNo ~
STATIONS.Stopped STATIONS.CashStation STATIONS.AcceptCash SEL-Cur SEL-Users ~
STATIONS.PayCash STATIONS.CheckPayment STATIONS.AccountSettle ~
STATIONS.CashName STATIONS.CashGL_No STATIONS.ChecksGL_No 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetUserID MAIN-WIN 
FUNCTION GetUserID RETURNS CHARACTER
  ( INPUT iUserNo AS INT )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ForceLogout 
     LABEL "Logout User" 
     SIZE 23.4 BY 1.14
     FONT 23.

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

DEFINE VARIABLE CB_Agency AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     LABEL "&Agency" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "All" 
     SIZE 55.8 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_LoggedUser AS CHARACTER FORMAT " X(256)":U 
     LABEL "Logged User" 
      VIEW-AS TEXT 
     SIZE 79.2 BY .62 TOOLTIP "Logged-in User Name of Selected Station"
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_NLogged AS INTEGER FORMAT " >,>>9":U INITIAL 0 
     LABEL "#Logged Users" 
      VIEW-AS TEXT 
     SIZE 7.6 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1.05
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.8 BY 7.05
     FGCOLOR 9 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 136.2 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE SEL-Cashiers AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 22.4 BY 8.57 TOOLTIP "Authorized Cashiers"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE SEL-Currencies AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 11 BY 8.57 TOOLTIP "Allowed Currencies"
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LL_ShowActive AS LOGICAL INITIAL yes 
     LABEL "&Show Active Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 28 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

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

DEFINE VARIABLE LC_Address AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 62.8 BY 3.38 TOOLTIP "Station Address"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE cAgencyName AS CHARACTER FORMAT "X(50)" 
     VIEW-AS FILL-IN 
     SIZE 50.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.8 BY 1.05 TOOLTIP "Selected Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_UserName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 45.4 BY 1.05 TOOLTIP "Authorized Cashier Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.6 BY 1.81.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 137 BY 10.33
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39.2 BY 1.76
     FGCOLOR 9 .

DEFINE VARIABLE SEL-Cur AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 14 BY 6.76 TOOLTIP "Allowed Currencies"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SEL-Users AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 22.4 BY 7.95 TOOLTIP "Authorized  Cashiers"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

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
      STATIONS, 
      AGENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      STATIONS.Stno COLUMN-FGCOLOR 4
      STATIONS.User_No COLUMN-LABEL "User no" FORMAT ">>>>>>" COLUMN-FGCOLOR 3 COLUMN-FONT 4
      GetUserID(STATIONS.User_No) COLUMN-LABEL "User ID" FORMAT "X(18)"
            COLUMN-FONT 4
      (IF STATIONS.IsActive THEN (IF STATIONS.LoginDate = ? then "" else ((string(STATIONS.LoginDate,"99/99/9999") + " " + STATIONS.LoginTime))) ELSE "") COLUMN-LABEL "Logged in" FORMAT "X(18)"
            COLUMN-FONT 4
      (IF STATIONS.IsActive THEN (IF STATIONS.LogoutDate = ? then (IF(STATIONS.LoginDate < Today) Then "- Improper Logout" Else "") 
else ((string(STATIONS.LogoutDate,"99/99/9999") + " " + STATIONS.LogoutTime))) ELSE "") COLUMN-LABEL "Logged out" FORMAT "X(18)"
            COLUMN-FONT 4
      STATIONS.CashName COLUMN-LABEL "Cash Name" COLUMN-FONT 4
      STATIONS.Stopped COLUMN-LABEL "Stop" FORMAT "yes/" COLUMN-FGCOLOR 12 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 102 BY 13.05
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
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 36.4 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     STATIONS.Stno AT ROW 1.19 COL 13 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XXXX"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.4 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     STATIONS.PhysAddr AT ROW 1.19 COL 74 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "NIC"
          VIEW-AS FILL-IN NATIVE 
          SIZE 33.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     STATIONS.Adr_Seq AT ROW 1.19 COL 131.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     STATIONS.AgencyNo AT ROW 2.29 COL 13 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Agency"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     cAgencyName AT ROW 2.29 COL 18.8 COLON-ALIGNED HELP
          "Agency Description" NO-LABEL
     LC_Address AT ROW 2.29 COL 76 NO-LABEL
     STATIONS.Stopped AT ROW 4 COL 3.6
          VIEW-AS TOGGLE-BOX
          SIZE 20.2 BY .62
          FGCOLOR 1 FONT 4
     STATIONS.IsActive AT ROW 4.86 COL 7.4
          VIEW-AS TOGGLE-BOX
          SIZE 10.8 BY .62
          FGCOLOR 1 FONT 4
     STATIONS.CashStation AT ROW 5.57 COL 3.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .95
          FGCOLOR 1 FONT 4
     STATIONS.AcceptCash AT ROW 6.62 COL 7.4
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .95
          FGCOLOR 1 FONT 4
     SEL-Cur AT ROW 6.91 COL 50.2 HELP
          "Cash Applicable Currencies" NO-LABEL
     SEL-Users AT ROW 6.91 COL 67.6 HELP
          "Cashiers List" NO-LABEL
     STATIONS.PayCash AT ROW 7.81 COL 7.4
          VIEW-AS TOGGLE-BOX
          SIZE 14.6 BY .95
          FGCOLOR 1 FONT 4
     STATIONS.CheckPayment AT ROW 9.05 COL 7.4
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .95
          FGCOLOR 1 FONT 4
     STATIONS.AccountSettle AT ROW 10.33 COL 7.4
          VIEW-AS TOGGLE-BOX
          SIZE 26 BY .95
          FGCOLOR 1 FONT 4
     STATIONS.CashName AT ROW 11.57 COL 13 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 30.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     STATIONS.CashGL_No AT ROW 12.81 COL 13 COLON-ALIGNED HELP
          "Enter Station's CASH G/L no. in Local C/Y" DEBLANK  AUTO-RETURN 
          LABEL "Cash G/L" FORMAT "XX-XXX-XX.X"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_CurDesc AT ROW 13.81 COL 48.6 COLON-ALIGNED NO-LABEL
     STATIONS.ChecksGL_No AT ROW 14 COL 13 COLON-ALIGNED HELP
          "Checks in Hand G/L no. in Local C/Y" DEBLANK  AUTO-RETURN 
          LABEL "Checks" FORMAT "XX-XXX-XX.X"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_UserName AT ROW 15.05 COL 65.6 COLON-ALIGNED NO-LABEL
     B_OK_MAIN AT ROW 18.14 COL 3.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.14 COL 19.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.14 COL 50.4
     BN_Prev_Main AT ROW 18.14 COL 56
     BN_Next_Main AT ROW 18.14 COL 61.6
     BN_Last_Main AT ROW 18.14 COL 67.2
     B_HELP_MAIN AT ROW 18.14 COL 74 HELP
          "Help"
     RECT-5 AT ROW 4.33 COL 1.8
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     " Cash Currencies" VIEW-AS TEXT
          SIZE 19.8 BY .71 AT ROW 6.1 COL 44.2
     RECT-1 AT ROW 17.91 COL 2
     "in Local C/Y (01)" VIEW-AS TEXT
          SIZE 18 BY 1.05 AT ROW 14 COL 29.6
     "in Local C/Y (01)" VIEW-AS TEXT
          SIZE 18 BY 1.05 AT ROW 12.81 COL 29.6
     "Cashiers" VIEW-AS TEXT
          SIZE 10.4 BY .71 AT ROW 6.1 COL 67.6
     RECT-4 AT ROW 6 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 139.2 BY 20
         FONT 8
         TITLE "System Workstation":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 114.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 120.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 126 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 131.6 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.71 COL 108.2 COLON-ALIGNED NO-LABEL
     LL_ShowActive AT ROW 1.81 COL 39.4 HELP
          "Select what to show"
     Bn_ForceLogout AT ROW 3.1 COL 80.8 HELP
          "Logout User from Station"
     CB_Agency AT ROW 3.19 COL 9.6 COLON-ALIGNED
     MAIN-BRW AT ROW 4.38 COL 2.2 HELP
          "Defined System Workstations"
     SEL-Currencies AT ROW 4.38 COL 105 HELP
          "Applicable Currencies" NO-LABEL
     SEL-Cashiers AT ROW 4.38 COL 116.4 HELP
          "Cashiers List" NO-LABEL
     STATIONS.CashStation AT ROW 13.1 COL 106.2
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .95
          FGCOLOR 4 FONT 4
     STATIONS.AcceptCash AT ROW 13.95 COL 110
          VIEW-AS TOGGLE-BOX
          SIZE 19 BY .95
          FGCOLOR 4 FONT 4
     STATIONS.PayCash AT ROW 14.95 COL 110
          VIEW-AS TOGGLE-BOX
          SIZE 14.6 BY .95
          FGCOLOR 4 FONT 4
     STATIONS.CheckPayment AT ROW 15.86 COL 110
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .95
          FGCOLOR 4 FONT 4
     STATIONS.AccountSettle AT ROW 16.81 COL 110
          VIEW-AS TOGGLE-BOX
          SIZE 25.4 BY .95
          FGCOLOR 4 FONT 4
     AGENCY.AgencyStatus AT ROW 18.95 COL 17.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Active", "0":U,
"Stopped", "1":U
          SIZE 12.6 BY 1.71 TOOLTIP "Agency Status"
          FGCOLOR 1 FONT 4
     LC_LoggedUser AT ROW 17.57 COL 15.6 COLON-ALIGNED
     AGENCY.AgencyName AT ROW 18.24 COL 15.6 COLON-ALIGNED
          LABEL "Agency" FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 79.2 BY .62
          BGCOLOR 1 FGCOLOR 15 FONT 4
     STATIONS.PhysAddr AT ROW 18.91 COL 67 COLON-ALIGNED
          LABEL "Physical Address" FORMAT " X(16)"
           VIEW-AS TEXT 
          SIZE 27.8 BY .62
          BGCOLOR 1 FGCOLOR 15 
     STATIONS.CashGL_No AT ROW 19 COL 120.2 COLON-ALIGNED
          LABEL "Cash G/L" FORMAT " XX-XXX-XX.X"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 1 FGCOLOR 14 
     STATIONS.ChecksGL_No AT ROW 19.67 COL 120.2 COLON-ALIGNED
          LABEL "Checks G/L" FORMAT " XX-XXX-XX.X"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 1 FGCOLOR 14 
     LI_NLogged AT ROW 19.95 COL 87.4 COLON-ALIGNED
     "Cashiers" VIEW-AS TEXT
          SIZE 10.4 BY .71 AT ROW 3.57 COL 116.4
     "C/Y list" VIEW-AS TEXT
          SIZE 8.4 BY .71 AT ROW 3.57 COL 105
     TOOLBAR-RECT AT ROW 1.29 COL 2.2
     RECT-15 AT ROW 13.52 COL 105
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 139.2 BY 20
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-AGENCY B "?" ? ims AGENCY
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "System Workstations"
         COLUMN             = 16.6
         ROW                = 2.86
         HEIGHT             = 20
         WIDTH              = 139.2
         MAX-HEIGHT         = 20
         MAX-WIDTH          = 139.2
         VIRTUAL-HEIGHT     = 20
         VIRTUAL-WIDTH      = 139.2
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
/* BROWSE-TAB MAIN-BRW CB_Agency MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX STATIONS.AcceptCash IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX STATIONS.AccountSettle IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN AGENCY.AgencyName IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RADIO-SET AGENCY.AgencyStatus IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_ForceLogout IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "STATIONS-MAIN".

/* SETTINGS FOR FILL-IN STATIONS.CashGL_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR TOGGLE-BOX STATIONS.CashStation IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX STATIONS.CheckPayment IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN STATIONS.ChecksGL_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN LC_LoggedUser IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_NLogged IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_NLogged:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX STATIONS.PayCash IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN STATIONS.PhysAddr IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Cashiers IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR SELECTION-LIST SEL-Currencies IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR TOGGLE-BOX STATIONS.AcceptCash IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX STATIONS.AccountSettle IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN STATIONS.Adr_Seq IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN STATIONS.AgencyNo IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "STATIONS-FORM".

/* SETTINGS FOR FILL-IN cAgencyName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN STATIONS.CashGL_No IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT EXP-HELP                                      */
/* SETTINGS FOR FILL-IN STATIONS.CashName IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX STATIONS.CashStation IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX STATIONS.CheckPayment IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN STATIONS.ChecksGL_No IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT EXP-HELP                                      */
/* SETTINGS FOR TOGGLE-BOX STATIONS.IsActive IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Address:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX STATIONS.PayCash IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN STATIONS.PhysAddr IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Cur IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       SEL-Cur:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR SELECTION-LIST SEL-Users IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       SEL-Users:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN STATIONS.Stno IN FRAME MAIN-UPDATE-FRAME
   EXP-FORMAT                                                           */
/* SETTINGS FOR TOGGLE-BOX STATIONS.Stopped IN FRAME MAIN-UPDATE-FRAME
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
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.STATIONS,ims.AGENCY OF ims.STATIONS"
     _Options          = "NO-LOCK"
     _Where[1]         = "STATIONS.Stno <= LC_UpToStno
 AND STATIONS.IsActive = TRUE"
     _FldNameList[1]   > ims.STATIONS.Stno
"STATIONS.Stno" ? ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.STATIONS.User_No
"STATIONS.User_No" "User no" ">>>>>>" "integer" ? 3 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"GetUserID(STATIONS.User_No)" "User ID" "X(18)" ? ? ? 4 ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"(IF STATIONS.IsActive THEN (IF STATIONS.LoginDate = ? then """" else ((string(STATIONS.LoginDate,""99/99/9999"") + "" "" + STATIONS.LoginTime))) ELSE """")" "Logged in" "X(18)" ? ? ? 4 ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"(IF STATIONS.IsActive THEN (IF STATIONS.LogoutDate = ? then (IF(STATIONS.LoginDate < Today) Then ""- Improper Logout"" Else """") 
else ((string(STATIONS.LogoutDate,""99/99/9999"") + "" "" + STATIONS.LogoutTime))) ELSE """")" "Logged out" "X(18)" ? ? ? 4 ? ? ? no ?
     _FldNameList[6]   > ims.STATIONS.CashName
"STATIONS.CashName" "Cash Name" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[7]   > ims.STATIONS.Stopped
"STATIONS.Stopped" "Stop" "yes/" "logical" ? 12 4 ? ? ? no ?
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* System Workstation */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME STATIONS.AcceptCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AcceptCash MAIN-WIN
ON VALUE-CHANGED OF STATIONS.AcceptCash IN FRAME MAIN-UPDATE-FRAME /* Accepts Cash */
DO:
   ASSIGN {&SELF-NAME}
          STATIONS.CashGL_No:SENSITIVE = (STATIONS.AcceptCash OR STATIONS.PayCash)
          STATIONS.ChecksGL_No:SENSITIVE = STATIONS.AcceptCash.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME STATIONS.AcceptCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AcceptCash MAIN-WIN
ON VALUE-CHANGED OF STATIONS.AcceptCash IN FRAME MAIN-FRAME /* Accepts Cash */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.AccountSettle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AccountSettle MAIN-WIN
ON VALUE-CHANGED OF STATIONS.AccountSettle IN FRAME MAIN-FRAME /* Current a/c Settlement */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME STATIONS.Adr_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.Adr_Seq MAIN-WIN
ON LEAVE OF STATIONS.Adr_Seq IN FRAME MAIN-UPDATE-FRAME /* Location */
DO:
   ASSIGN {&SELF-NAME}.
   RUN ReadAddress.
   DISPLAY LC_Address
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.AgencyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AgencyNo MAIN-WIN
ON HELP OF STATIONS.AgencyNo IN FRAME MAIN-UPDATE-FRAME /* Agency */
DO:
   LC_Work = STRING(STATIONS.AgencyNo,"99").
   RUN help\Agency.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" OR
      NUM-ENTRIES(LC_Work) <> 2 THEN RETURN NO-APPLY.
   ASSIGN STATIONS.AgencyNo:SCREEN-VALUE = ENTRY(1,LC_Work)
          cAgencyName:SCREEN-VALUE = ENTRY(2,LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AgencyNo MAIN-WIN
ON LEAVE OF STATIONS.AgencyNo IN FRAME MAIN-UPDATE-FRAME /* Agency */
DO:
   ASSIGN {&SELF-NAME}.
   FIND B-AGENCY WHERE B-AGENCY.AgencyNo = STATIONS.AgencyNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-AGENCY THEN DO:
      ASSIGN cAgencyName = "Invalid Agency Code!".
      DISPLAY cAgencyName WITH FRAME MAIN-UPDATE-FRAME.
      RETURN NO-APPLY.
   END.
   ASSIGN cAgencyName = B-AGENCY.AgencyName.
   DISPLAY cAgencyName WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME AGENCY.AgencyStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENCY.AgencyStatus MAIN-WIN
ON VALUE-CHANGED OF AGENCY.AgencyStatus IN FRAME MAIN-FRAME /* Status */
DO:
   {incl\NoChgRB.i}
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
&Scoped-define SELF-NAME Bn_ForceLogout
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ForceLogout MAIN-WIN
ON CHOOSE OF Bn_ForceLogout IN FRAME MAIN-FRAME /* Logout User */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN LogOutUser.
   APPLY "ENTRY" TO MAIN-BRW.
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
   IF NOT GL_Develop THEN RETURN NO-APPLY.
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
  &IF DEFINED(CHILD-TABLE) > 0 &THEN
   &SCOPED-DEFINE M-DESC  
  &ENDIF
  
    {incl\TM-Open.i}

  &IF DEFINED(CHILD-TABLE) > 0 &THEN
   &UNDEFINE M-DESC
  &ENDIF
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME STATIONS.CashGL_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CashGL_No MAIN-WIN
ON HELP OF STATIONS.CashGL_No IN FRAME MAIN-UPDATE-FRAME /* Cash G/L */
DO:
   IF STATIONS.AcceptCash:SCREEN-VALUE = "no" AND 
      STATIONS.PayCash:SCREEN-VALUE = "no" THEN 
      RETURN NO-APPLY.
   LC_Work = "".
   RUN help\Chart.w(no, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN {&SELF-NAME} = ENTRY(1,LC_WORK).
      DISPLAY {&SELF-NAME}
         WITH FRAME MAIN-UPDATE-FRAME.
      APPLY "ENTRY" TO {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CashGL_No MAIN-WIN
ON LEAVE OF STATIONS.CashGL_No IN FRAME MAIN-UPDATE-FRAME /* Cash G/L */
DO:
   IF STATIONS.AcceptCash:SCREEN-VALUE = "no" AND 
      STATIONS.PayCash:SCREEN-VALUE = "no" THEN DO:
      ASSIGN STATIONS.CashGL_No = ""
             STATIONS.CashGL_No:SCREEN-VALUE = ""
             STATIONS.CashGL_No:SENSITIVE = no.
      RETURN.
   END.
   ASSIGN LC_WORK = TRIM(REPLACE({&SELF-NAME}:SCREEN-VALUE,"-",""))
          LC_WORK = TRIM(REPLACE(LC_WORK,".","")).
   FIND FIRST CHART WHERE CHART.GL_NO = LC_WORK NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   IF CHART.Cur_Code <> "01" OR 
      CHART.GL_3rdParty OR
      NOT CHART.GL_Detail THEN DO:
      MESSAGE "Invalid Cash G/L Account!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME} = LC_Work.
   DISPLAY {&SELF-NAME}
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.CashName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CashName MAIN-WIN
ON LEAVE OF STATIONS.CashName IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO:
      MESSAGE "Cash Identification is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.CashStation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CashStation MAIN-WIN
ON VALUE-CHANGED OF STATIONS.CashStation IN FRAME MAIN-UPDATE-FRAME /* Cash station */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN STATIONS.PayCash:SENSITIVE       = yes
             STATIONS.AccountSettle:SENSITIVE = yes
             STATIONS.AcceptCash:SENSITIVE    = yes
             STATIONS.CheckPayment:SENSITIVE  = yes
             SEL-Cur:SENSITIVE                = yes
             SEL-Users:SENSITIVE              = yes
             STATIONS.CashName:SENSITIVE      = yes
             STATIONS.CashGL_No:SENSITIVE     = (STATIONS.AcceptCash OR STATIONS.PayCash)
             STATIONS.ChecksGL_No:SENSITIVE   = STATIONS.AcceptCash.
   END.
   ELSE DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN STATIONS.PayCash       = no
             STATIONS.AcceptCash    = no
             STATIONS.CheckPayment  = no
             STATIONS.AccountSettle = no
             SEL-Cur                = ""
             SEL-Cur:LIST-ITEMS     = ""
             SEL-Users              = ""
             SEL-Users:LIST-ITEMS   = ""
             LC_CurDesc             = ""
             LC_UserName            = ""
             STATIONS.CashName      = ""
             STATIONS.CashGL_No     = ""
             STATIONS.ChecksGL_No   = ""
             LC_CurDesc:VISIBLE     = no
             LC_UserName:VISIBLE    = no
             STATIONS.PayCash:SENSITIVE       = no
             STATIONS.AcceptCash:SENSITIVE    = no
             STATIONS.CheckPayment:SENSITIVE  = no
             STATIONS.AccountSettle:SENSITIVE = no
             SEL-Cur:SENSITIVE                = no
             SEL-Users:SENSITIVE              = no
             STATIONS.CashName:SENSITIVE      = no
             STATIONS.CashGL_No:SENSITIVE     = no
             STATIONS.ChecksGL_No:SENSITIVE   = no.
      DISPLAY STATIONS.PayCash
              STATIONS.AccountSettle
              STATIONS.AcceptCash
              STATIONS.CheckPayment
              STATIONS.CashGL_No
              STATIONS.ChecksGL_No
              SEL-Cur
              SEL-Users
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME STATIONS.CashStation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CashStation MAIN-WIN
ON VALUE-CHANGED OF STATIONS.CashStation IN FRAME MAIN-FRAME /* Cash station */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Agency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Agency MAIN-WIN
ON VALUE-CHANGED OF CB_Agency IN FRAME MAIN-FRAME /* Agency */
DO:
   ASSIGN CB_Agency.
   IF SUBSTR(CB_Agency,1,3) = "All" THEN DO:
      LI_Agency = -1.
   END.
   ELSE DO:
      LI_Agency = INTEGER(SUBSTR(CB_Agency,1,3)).
   END.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.CheckPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CheckPayment MAIN-WIN
ON VALUE-CHANGED OF STATIONS.CheckPayment IN FRAME MAIN-FRAME /* Issue Checks */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME STATIONS.ChecksGL_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.ChecksGL_No MAIN-WIN
ON HELP OF STATIONS.ChecksGL_No IN FRAME MAIN-UPDATE-FRAME /* Checks */
DO:
   IF STATIONS.AcceptCash:SCREEN-VALUE = "no" THEN 
      RETURN NO-APPLY.
   LC_Work = "".
   RUN help\Chart.w(no, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN {&SELF-NAME} = ENTRY(1,LC_WORK).
      DISPLAY {&SELF-NAME}
         WITH FRAME MAIN-UPDATE-FRAME.
      APPLY "ENTRY" TO {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.ChecksGL_No MAIN-WIN
ON LEAVE OF STATIONS.ChecksGL_No IN FRAME MAIN-UPDATE-FRAME /* Checks */
DO:
   IF STATIONS.AcceptCash:SCREEN-VALUE = "no" THEN DO:
      ASSIGN STATIONS.ChecksGL_No = ""
             STATIONS.ChecksGL_No:SCREEN-VALUE = ""
             STATIONS.ChecksGL_No:SENSITIVE = no.
      RETURN.
   END.
   ASSIGN LC_WORK = TRIM(REPLACE({&SELF-NAME}:SCREEN-VALUE,"-",""))
          LC_WORK = TRIM(REPLACE(LC_WORK,".","")).
   FIND FIRST CHART WHERE CHART.GL_NO = LC_WORK NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   IF CHART.Cur_Code <> "01" OR 
      CHART.GL_3rdParty OR
      NOT CHART.GL_Detail THEN DO:
      MESSAGE "Invalid Checks in Hand G/L Account!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME} = LC_Work.
   DISPLAY {&SELF-NAME}
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_ShowActive
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowActive MAIN-WIN
ON VALUE-CHANGED OF LL_ShowActive IN FRAME MAIN-FRAME /* Show Active Only */
DO:
   ASSIGN {&SELF-NAME}.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Delete.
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
  IF B_Add:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE STATIONS THEN DO:
      IF STATIONS.IsActive AND 
         STATIONS.LogoutDate = ? AND
         STATIONS.Stno <> GC_Station AND
         STATIONS.LoginDate < TODAY THEN DO:
         ENABLE Bn_ForceLogout WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         DISABLE Bn_ForceLogout WITH FRAME MAIN-FRAME.
/*         IF NOT GL_Develop AND modified on 05/11/2001 */
         FIND USERS WHERE USERS.USER_NO = STATIONS.USER_NO NO-LOCK NO-ERROR.
         IF NOT AVAILABLE USERS THEN DO:
            MESSAGE "ERROR NOT AVAILABLE USER".
            RETURN "".
         END.
         IF USERS.Unit_ID <> "99" AND
            STATIONS.IsActive THEN
            ENABLE Bn_ForceLogout WITH FRAME MAIN-FRAME.
         IF GL_Develop AND
            STATIONS.IsActive THEN
            ENABLE Bn_ForceLogout WITH FRAME MAIN-FRAME.
      END.
   END. 
   ELSE DO:
      HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      DISABLE Bn_ForceLogout WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.PayCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.PayCash MAIN-WIN
ON VALUE-CHANGED OF STATIONS.PayCash IN FRAME MAIN-FRAME /* Pays Cash */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME STATIONS.PayCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.PayCash MAIN-WIN
ON VALUE-CHANGED OF STATIONS.PayCash IN FRAME MAIN-UPDATE-FRAME /* Pays Cash */
DO:
   ASSIGN {&SELF-NAME}
          STATIONS.CashGL_No:SENSITIVE = (STATIONS.AcceptCash OR STATIONS.PayCash).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.PhysAddr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.PhysAddr MAIN-WIN
ON ENTRY OF STATIONS.PhysAddr IN FRAME MAIN-UPDATE-FRAME /* NIC */
DO:
   IF LC_Action = "Edit" THEN DO:
      ASSIGN LC_CurDesc:VISIBLE  = no
             LC_UserName:VISIBLE = no.
      IF INTEGER(STATIONS.Stno) > 213 THEN DO WITH FRAME MAIN-UPDATE-FRAME:
         ASSIGN STATIONS.CashStation = no.
         APPLY "VALUE-CHANGED" TO STATIONS.CashStation.
         DISABLE STATIONS.CashStation.
      END.
      ELSE DO:
         APPLY "VALUE-CHANGED" TO STATIONS.CashStation.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Cur MAIN-WIN
ON HELP OF SEL-Cur IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" THEN RETURN.
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = (IF STATIONS.CashCurList = "*" THEN "" ELSE STATIONS.CashCurList)
          LH_PARENT:SENSITIVE = no.

  RUN help\Cur-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     ASSIGN SEL-Cur:LIST-ITEMS   = LC_Return
            STATIONS.CashCurList = LC_Return.
     DISPLAY SEL-Cur
        WITH FRAME MAIN-UPDATE-FRAME.
     APPLY "ENTRY" TO SEL-Cur.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Cur MAIN-WIN
ON LEAVE OF SEL-Cur IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_CurDesc:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Cur MAIN-WIN
ON VALUE-CHANGED OF SEL-Cur IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   IF LC_Work <> "" THEN DO:
      IF LC_Work <> "*" THEN DO:
         RUN lib\GetCYDes.p (LC_Work, no, OUTPUT LC_CurDesc).
         LC_CurDesc = ENTRY(2,LC_CurDesc).
      END.
      ELSE ASSIGN LC_CurDesc = "- All Currencies".
   END.
   ELSE  ASSIGN LC_CurDesc = "".

   DISPLAY LC_CurDesc
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Users MAIN-WIN
ON HELP OF SEL-Users IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" THEN RETURN.
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = (IF STATIONS.CashUsers = "*" THEN "" ELSE STATIONS.CashUsers)
          LH_PARENT:SENSITIVE = no.

  RUN help\User-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     ASSIGN SEL-Users:LIST-ITEMS = LC_Return
            STATIONS.CashUsers   = LC_Return.
     DISPLAY SEL-Users
        WITH FRAME MAIN-UPDATE-FRAME.
     APPLY "ENTRY" TO SEL-Users.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Users MAIN-WIN
ON LEAVE OF SEL-Users IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_UserName:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Users MAIN-WIN
ON VALUE-CHANGED OF SEL-Users IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   IF LC_Work <> "" THEN DO:
      IF LC_Work <> "*" THEN DO:
         RUN lib\GetUsrID.p (LC_Work, no, OUTPUT LC_UserName).
      END.
      ELSE ASSIGN LC_UserName = "- All Users".
   END.
   ELSE  ASSIGN LC_UserName = "".

   DISPLAY LC_UserName
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.Stno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.Stno MAIN-WIN
ON ENTRY OF STATIONS.Stno IN FRAME MAIN-UPDATE-FRAME /* Station */
DO:
   ASSIGN LC_CurDesc:VISIBLE  = no
          LC_UserName:VISIBLE = no.
   APPLY "VALUE-CHANGED" TO STATIONS.CashStation.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.Stno MAIN-WIN
ON LEAVE OF STATIONS.Stno IN FRAME MAIN-UPDATE-FRAME /* Station */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Stno = {&SELF-NAME}:SCREEN-VALUE
   ASSIGN LI_Work = INTEGER({&SELF-NAME}:SCREEN-VALUE) NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      LI_Work = 0 THEN RETURN NO-APPLY.
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING(LI_Work,"9999").
   {incl\TM-MUNIQ.i}
   IF INTEGER(STATIONS.Stno:SCREEN-VALUE) > 213 THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN STATIONS.CashStation = no.
      DISPLAY STATIONS.CashStation.
      APPLY "VALUE-CHANGED" TO STATIONS.CashStation.
      DISABLE STATIONS.CashStation.
   END.
   ELSE DO:
      ENABLE STATIONS.CashStation WITH FRAME MAIN-UPDATE-FRAME.
   END.   
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN LL_ShowActive = yes
       LC_UptoStNo = (IF GL_Develop THEN "9999" ELSE "9990")
       LI_Agency = -1
       LC_Work = "All".
FOR EACH AGENCY NO-LOCK:
    LC_Work = LC_Work + "," + STRING(AGENCY.AgencyNo,"999") + " - " + REPLACE(AGENCY.AgencyName,","," ").
END.
ASSIGN CB_Agency:LIST-ITEMS = LC_Work
       LC_Work = "".
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{util\stations.msc}         /* SPECIAL Code */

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
  DISPLAY LL_ShowActive CB_Agency SEL-Currencies SEL-Cashiers LC_LoggedUser 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE AGENCY THEN 
    DISPLAY AGENCY.AgencyStatus AGENCY.AgencyName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE STATIONS THEN 
    DISPLAY STATIONS.CashStation STATIONS.AcceptCash STATIONS.PayCash 
          STATIONS.CheckPayment STATIONS.AccountSettle STATIONS.PhysAddr 
          STATIONS.CashGL_No STATIONS.ChecksGL_No 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         LL_ShowActive CB_Agency MAIN-BRW SEL-Currencies SEL-Cashiers 
         STATIONS.CashStation STATIONS.AcceptCash STATIONS.PayCash 
         STATIONS.CheckPayment STATIONS.AccountSettle AGENCY.AgencyStatus 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY cAgencyName LC_Address SEL-Cur SEL-Users LC_CurDesc LC_UserName 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE STATIONS THEN 
    DISPLAY STATIONS.Stno STATIONS.PhysAddr STATIONS.Adr_Seq STATIONS.AgencyNo 
          STATIONS.Stopped STATIONS.IsActive STATIONS.CashStation 
          STATIONS.AcceptCash STATIONS.PayCash STATIONS.CheckPayment 
          STATIONS.AccountSettle STATIONS.CashName STATIONS.CashGL_No 
          STATIONS.ChecksGL_No 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE STATIONS.Stno STATIONS.PhysAddr STATIONS.Adr_Seq STATIONS.AgencyNo 
         LC_Address STATIONS.Stopped STATIONS.CashStation STATIONS.AcceptCash 
         SEL-Cur SEL-Users STATIONS.PayCash STATIONS.CheckPayment 
         STATIONS.AccountSettle STATIONS.CashName STATIONS.CashGL_No 
         STATIONS.ChecksGL_No B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LogOutUser MAIN-WIN 
PROCEDURE LogOutUser :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND STATIONS WHERE RECID(STATIONS) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE STATIONS THEN DO:
      ASSIGN LC_Work = "Forced User# " + TRIM(STRING(STATIONS.User_No,">>>>>9")) +
                       " - Logged in: " + STRING(STATIONS.LoginDate,"99/99/9999") + 
                              " at: " + STATIONS.LoginTime
             STATIONS.User_No    = 0
             STATIONS.IsActive   = no
             STATIONS.LogoutDate = TODAY
             STATIONS.LogoutTime = STRING(TIME, "HH:MM:SS").
      RUN DBSysLog IN DQ-LIB1 ("SEC","ForcedLogout",21,LC_Work).
      FIND STATIONS WHERE RECID(STATIONS) = MAIN-REC NO-LOCK NO-ERROR.
      MAIN-BRW:REFRESH().
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
   ELSE DO:
      MESSAGE "Another User is Locking this Station" SKIP
              "    Please Try Sometimes Later!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO, RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LI_Agency < 0 THEN DO:
      IF LL_ShowActive THEN DO:
         LI_NLogged = 0.
         CLOSE QUERY MAIN-BRW.
         FOR EACH STATIONS WHERE STATIONS.Stno <= LC_UpToStno
                             AND STATIONS.IsActive = yes NO-LOCK:
             IF STATIONS.LogoutDate = ? AND 
                STATIONS.LoginDate < Today THEN NEXT.
             ASSIGN LI_NLogged = LI_NLogged + 1.
         END.
         OPEN QUERY MAIN-BRW
                FOR EACH STATIONS WHERE STATIONS.Stno <= LC_UpToStno
                                    AND STATIONS.IsActive = yes NO-LOCK,
                    EACH AGENCY OF STATIONS NO-LOCK.
         DISPLAY LI_NLogged WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LI_NLogged IN FRAME MAIN-FRAME.
         OPEN QUERY MAIN-BRW
                FOR EACH STATIONS WHERE STATIONS.Stno <= LC_UpToStno NO-LOCK,
                    EACH AGENCY OF STATIONS NO-LOCK.
      END.
   END.
   ELSE DO:
      IF LL_ShowActive THEN DO:
         LI_NLogged = 0.
         CLOSE QUERY MAIN-BRW.
         FOR EACH STATIONS WHERE STATIONS.AgencyNo = LI_Agency
                             AND STATIONS.Stno <= LC_UpToStno
                             AND STATIONS.IsActive = yes NO-LOCK:
             IF STATIONS.LogoutDate = ? AND 
                STATIONS.LoginDate < Today THEN NEXT.
             ASSIGN LI_NLogged = LI_NLogged + 1.
         END.
         OPEN QUERY MAIN-BRW
                FOR EACH STATIONS WHERE STATIONS.AgencyNo = LI_Agency
                                    AND STATIONS.Stno <= LC_UpToStno
                                    AND STATIONS.IsActive = yes NO-LOCK,
                    EACH AGENCY OF STATIONS NO-LOCK.
         DISPLAY LI_NLogged WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LI_NLogged IN FRAME MAIN-FRAME.
         OPEN QUERY MAIN-BRW
                FOR EACH STATIONS WHERE STATIONS.AgencyNo = LI_Agency
                                    AND STATIONS.Stno <= LC_UpToStno NO-LOCK,
                    EACH AGENCY OF STATIONS NO-LOCK.
      END.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReadAddress MAIN-WIN 
PROCEDURE ReadAddress :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
FIND ADDRESS WHERE ADDRESS.PIN     = GI_CoPIN AND
                   ADDRESS.Adr_Seq = STATIONS.Adr_Seq NO-LOCK NO-ERROR.
  IF AVAILABLE ADDRESS THEN
     ASSIGN LC_Address = ADDRESS.Adr_Line1 + CRLF +
                         ADDRESS.Adr_Line2 + CRLF +
                         ADDRESS.Adr_Line3.
  ELSE 
     ASSIGN LC_Address = "*** Address Not Found ***".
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


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetUserID MAIN-WIN 
FUNCTION GetUserID RETURNS CHARACTER
  ( INPUT iUserNo AS INT ) :
  IF iUserNo = 0 THEN RETURN("").
  FIND USERS WHERE USERS.User_No = iUserNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE USERS THEN RETURN "(Not Found)".
  RETURN (USERS.User_Id).

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


