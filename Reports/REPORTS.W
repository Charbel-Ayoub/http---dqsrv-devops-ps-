&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  reports\reports.w
      PURPOSE:  System Reports Maintenance
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Shadi Safa
      CREATED:  August 21, 1996

============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           Reports

&SCOPED-DEFINE MAIN-TABLE       Reports
&SCOPED-DEFINE MAIN-KEY         REPORTS.Rep_Name
&SCOPED-DEFINE MAIN-LOG         REPORTS.Rep_Name
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        BY REPORTS.Rep_Name
&SCOPED-DEFINE MAIN-BY-2        BY REPORTS.Rep_Table
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     FALSE
&SCOPED-DEFINE MAIN-DISPLAY     REPORTS.Rep_Name
&SCOPED-DEFINE BUTTONS-2        BQ_Printers
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          REPORTS.Rep_Table
&SCOPED-DEFINE M-DEL-MSG        "Report: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
/* DQ-CHANGE -  DELETE THE NEXT LINE IF YOUR PROGRAM MAINTAINS ONE TABLE ONLY */

/* &SCOPED-DEFINE CHILD-TABLE       */

&IF DEFINED(CHILD-TABLE) &THEN
    &SCOPED-DEFINE SUB-MODULE       
    &SCOPED-DEFINE CHILD-RELKEY     
    &SCOPED-DEFINE CHILD-KEY        
    &SCOPED-DEFINE CHILD-WHERE      
    &SCOPED-DEFINE CHILD-BY-1       
    &SCOPED-DEFINE CHILD-BY-2       
    &SCOPED-DEFINE CHILD-ADD-ONE    
    /* &SCOPED-DEFINE CHILD-DISPLAY    */
&ENDIF

/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 2                       /* Disabled      */
       LC_ORDLST_MAIN        = "Report Name,1,Main Table,2".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES REPORTS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW LC(REPORTS.Rep_Name) ~
REPORTS.Rep_Desc[1] REPORTS.Log_Event REPORTS.HideInHelp ~
LC(REPORTS.Rep_Table) LC(REPORTS.Prog_Name) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH REPORTS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW REPORTS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW REPORTS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW LL_SecurityRecord LL_LogEvent LL_Hide ~
LL_Pwd 
&Scoped-Define DISPLAYED-OBJECTS ORDER-FILL LL_SecurityRecord LL_LogEvent ~
LC_Units LI_Level LC_Users LL_Hide LL_Pwd 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 REPORTS.Rep_Desc[1] REPORTS.Rep_Table ~
REPORTS.HideInHelp REPORTS.Path_Name REPORTS.Prog_Name REPORTS.Rep_Type ~
REPORTS.Rep_Scope REPORTS.Rep_Temp REPORTS.Nbr_Reports REPORTS.Prn_ID ~
REPORTS.Nbr_Copies REPORTS.Min_Copies REPORTS.Default_Font ~
REPORTS.Page_Width REPORTS.Page_Length REPORTS.Time_Treshold ~
REPORTS.Laser_Only REPORTS.Force_Font REPORTS.Log_Event REPORTS.Must_Print ~
REPORTS.Front_Page REPORTS.Allow_Stop 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn-Queries 
     LABEL "Report Queries...":L 
     SIZE 20.8 BY 1.14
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

DEFINE VARIABLE LC_Units AS CHARACTER FORMAT "X(256)":U 
     LABEL "Units" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.4 BY 1 TOOLTIP "Units Access List"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Users AS CHARACTER FORMAT "X(256)":U 
     LABEL "Users" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.4 BY 1 TOOLTIP "Users Access List"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Level AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Level" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.4 BY 1 TOOLTIP "Users Access Level"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.6 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 118 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_Hide AS LOGICAL INITIAL no 
     LABEL "Hide in Help" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.8 BY .81 TOOLTIP "Hide Report?"
     FGCOLOR 3  NO-UNDO.

DEFINE VARIABLE LL_LogEvent AS LOGICAL INITIAL no 
     LABEL "Log Event" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.2 BY .81 TOOLTIP "Printing Report will be Logged?"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_Pwd AS LOGICAL INITIAL no 
     LABEL "Password" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .81 TOOLTIP "Report requires a Password?"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_SecurityRecord AS LOGICAL INITIAL no 
     LABEL "Security Record" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .81 TOOLTIP "Security Recod exists?"
     FGCOLOR 9  NO-UNDO.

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

DEFINE BUTTON BQ_Printers 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U NO-FOCUS
     LABEL "Help on Printers":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Printers List".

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
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 1.81.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 6.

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
     FGCOLOR 9 FONT 4 NO-UNDO.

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
      REPORTS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      LC(REPORTS.Rep_Name) COLUMN-LABEL "Report ID" FORMAT "X(20)"
            COLUMN-FGCOLOR 4
      REPORTS.Rep_Desc[1] COLUMN-LABEL "Report Description" FORMAT "X(55)"
            COLUMN-FONT 4
      REPORTS.Log_Event COLUMN-LABEL " L" FORMAT " L/" COLUMN-FGCOLOR 4
      REPORTS.HideInHelp COLUMN-LABEL "H" FORMAT "H/" COLUMN-FGCOLOR 4
      LC(REPORTS.Rep_Table) COLUMN-LABEL "Main Table" FORMAT "X(15)"
      LC(REPORTS.Prog_Name) COLUMN-LABEL "Program" FORMAT "X(15)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 118 BY 14.67
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     REPORTS.Rep_Name AT ROW 1.14 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 25.4 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     REPORTS.Rep_Desc[1] AT ROW 1.14 COL 37.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT "X(60)"
          VIEW-AS FILL-IN 
          SIZE 80.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Rep_Table AT ROW 2.24 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 25.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.HideInHelp AT ROW 2.38 COL 39.8
          LABEL "Hide in Help"
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .81
          FGCOLOR 4 
     REPORTS.Path_Name AT ROW 3.33 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 46.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Prog_Name AT ROW 3.33 COL 67.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(50)"
          VIEW-AS FILL-IN 
          SIZE 50.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Rep_Type AT ROW 4.43 COL 13.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Report Builder", "1":U,
"4GL Text", "2":U,
"Reserved", "3":U
          SIZE 17.8 BY 2.71
          FGCOLOR 1 
     REPORTS.Rep_Scope AT ROW 4.43 COL 41.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Table", "T":U,
"Record", "R":U
          SIZE 11.6 BY 1.81
          FGCOLOR 1 
     REPORTS.Rep_Temp AT ROW 4.43 COL 67.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 25.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Nbr_Reports AT ROW 5.57 COL 67.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Rep_Desc[2] AT ROW 7.29 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Filter" FORMAT "X(400)"
          VIEW-AS FILL-IN 
          SIZE 107 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Rep_Desc[3] AT ROW 8.38 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Parameters" FORMAT "X(400)"
          VIEW-AS FILL-IN 
          SIZE 107 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     BQ_Printers AT ROW 9.81 COL 40.2 HELP
          "Help on Units"
     REPORTS.Prn_ID AT ROW 9.86 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 25.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Nbr_Copies AT ROW 9.86 COL 54.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Min_Copies AT ROW 9.86 COL 81.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Default_Font AT ROW 11.05 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Font no"
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Page_Width AT ROW 12.24 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     REPORTS.Page_Length AT ROW 12.24 COL 39.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Time_Treshold AT ROW 12.24 COL 66.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 9 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     REPORTS.Laser_Only AT ROW 13.43 COL 13.8
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .91
          FGCOLOR 1 
     REPORTS.Force_Font AT ROW 13.43 COL 41
          VIEW-AS TOGGLE-BOX
          SIZE 22.2 BY .91
          FGCOLOR 1 
     REPORTS.Log_Event AT ROW 13.43 COL 71.2
          LABEL "Log Event"
          VIEW-AS TOGGLE-BOX
          SIZE 14.6 BY .91
          FGCOLOR 1 
     REPORTS.Must_Print AT ROW 14.43 COL 13.8
          VIEW-AS TOGGLE-BOX
          SIZE 16.8 BY .91
          FGCOLOR 1 
     REPORTS.Front_Page AT ROW 14.43 COL 41
          VIEW-AS TOGGLE-BOX
          SIZE 19.4 BY .91
          FGCOLOR 1 
     REPORTS.Allow_Stop AT ROW 14.43 COL 71.2
          VIEW-AS TOGGLE-BOX
          SIZE 23.6 BY .91
          FGCOLOR 1 
     B_OK_MAIN AT ROW 17.52 COL 3 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.52 COL 19.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.52 COL 90.8
     BN_Prev_Main AT ROW 17.52 COL 96.4
     BN_Next_Main AT ROW 17.52 COL 102
     BN_Last_Main AT ROW 17.52 COL 107.6
     B_HELP_MAIN AT ROW 17.52 COL 114.4 HELP
          "Help"
     "Report Type:" VIEW-AS TEXT
          SIZE 12.6 BY .76 AT ROW 4.43 COL 1
     "Scope:" VIEW-AS TEXT
          SIZE 6.8 BY .76 AT ROW 4.43 COL 34.6
     RECT-11 AT ROW 9.57 COL 2.4
     RECT-1 AT ROW 17.29 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.2 BY 19.24
         FONT 4
         TITLE "Report Definition":L.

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
         AT COL 30.01 ROW 3.88
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.33 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.33 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.33 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.33 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.33 COL 96.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.33 COL 102.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.33 COL 108 HELP
          "Help"
     Btn_Done AT ROW 1.33 COL 113.6 HELP
          "Exit this Process"
     Bn-Queries AT ROW 1.48 COL 51 HELP
          "Zoom to Report Queries"
     ORDER-FILL AT ROW 1.52 COL 79 COLON-ALIGNED
     MAIN-BRW AT ROW 3.14 COL 2.4 HELP
          "Select Report"
     LL_SecurityRecord AT ROW 17.95 COL 2.6 HELP
          "Security Recod exists?"
     LL_LogEvent AT ROW 17.95 COL 24.4 HELP
          "Printing Report will be Logged?"
     LC_Units AT ROW 17.95 COL 57.2 COLON-ALIGNED
     LI_Level AT ROW 19.1 COL 43.8 COLON-ALIGNED
     LC_Users AT ROW 19.1 COL 57.2 COLON-ALIGNED
     LL_Hide AT ROW 19.19 COL 2.6 HELP
          "Security Recod exists?"
     LL_Pwd AT ROW 19.19 COL 24.4 HELP
          "Report requires a Password?"
     TOOLBAR-RECT AT ROW 1.1 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.2 BY 19.24.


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
         TITLE              = "System Reports"
         COLUMN             = 19.2
         ROW                = 6.33
         HEIGHT             = 19.24
         WIDTH              = 121.2
         MAX-HEIGHT         = 19.43
         MAX-WIDTH          = 123.8
         VIRTUAL-HEIGHT     = 19.43
         VIRTUAL-WIDTH      = 123.8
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
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn-Queries IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn-Queries:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Reports-MAIN".

/* SETTINGS FOR FILL-IN LC_Units IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Users IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Level IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR TOGGLE-BOX REPORTS.Allow_Stop IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "REPORTS-FORM".

/* SETTINGS FOR FILL-IN REPORTS.Default_Font IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Force_Font IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Front_Page IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX REPORTS.HideInHelp IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Laser_Only IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Log_Event IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN REPORTS.Min_Copies IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX REPORTS.Must_Print IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Nbr_Copies IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Nbr_Reports IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Page_Length IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Page_Width IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Path_Name IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN REPORTS.Prn_ID IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Prog_Name IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REPORTS.Rep_Desc[1] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN REPORTS.Rep_Desc[2] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       REPORTS.Rep_Desc[2]:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REPORTS.Rep_Desc[3] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       REPORTS.Rep_Desc[3]:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET REPORTS.Rep_Scope IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Rep_Table IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Rep_Temp IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR RADIO-SET REPORTS.Rep_Type IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REPORTS.Time_Treshold IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.REPORTS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"LC(REPORTS.Rep_Name)" "Report ID" "X(20)" ? ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.REPORTS.Rep_Desc[1]
"Rep_Desc[1]" "Report Description" "X(55)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.REPORTS.Log_Event
"Log_Event" " L" " L/" "logical" ? 4 ? ? ? ? no ?
     _FldNameList[4]   > ims.REPORTS.HideInHelp
"HideInHelp" "H" "H/" "logical" ? 4 ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"LC(REPORTS.Rep_Table)" "Main Table" "X(15)" ? ? ? ? ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"LC(REPORTS.Prog_Name)" "Program" "X(15)" ? ? ? ? ? ? ? no ?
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Report Definition */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME REPORTS.Allow_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Allow_Stop MAIN-WIN
ON RETURN OF REPORTS.Allow_Stop IN FRAME MAIN-UPDATE-FRAME /* Enable Stop Printing */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn-Queries
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Queries MAIN-WIN
ON CHOOSE OF Bn-Queries IN FRAME MAIN-FRAME /* Report Queries... */
DO:
   Assign FRAME MAIN-FRAME:HIDDEN = TRUE
          FRAME MAIN-FRAME:SENSITIVE = FALSE.
   Run reports\repquery.w (input REPORTS.Rep_Name).
   Assign FRAME MAIN-FRAME:HIDDEN = FALSE
          FRAME MAIN-FRAME:SENSITIVE = TRUE.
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


&Scoped-define SELF-NAME BQ_Printers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BQ_Printers MAIN-WIN
ON CHOOSE OF BQ_Printers IN FRAME MAIN-UPDATE-FRAME /* Help on Printers */
DO:
   &SCOPED-DEFINE HELP-FIELD        REPORTS.Prn_ID
   {incl\BQ-Help.i}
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
  IF LC_Action <> "View" THEN DO:
     IF REPORTS.Rep_Desc[1]:SCREEN-VALUE = "" THEN
        {incl\MsgRNA.i "GN9001"}
  END.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME REPORTS.Force_Font
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Force_Font MAIN-WIN
ON RETURN OF REPORTS.Force_Font IN FRAME MAIN-UPDATE-FRAME /* Allow Font Change */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME REPORTS.Front_Page
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Front_Page MAIN-WIN
ON RETURN OF REPORTS.Front_Page IN FRAME MAIN-UPDATE-FRAME /* Print Front Page */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME REPORTS.Laser_Only
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Laser_Only MAIN-WIN
ON RETURN OF REPORTS.Laser_Only IN FRAME MAIN-UPDATE-FRAME /* Laser Only */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_Hide
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Hide MAIN-WIN
ON VALUE-CHANGED OF LL_Hide IN FRAME MAIN-FRAME /* Hide in Help */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_LogEvent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_LogEvent MAIN-WIN
ON VALUE-CHANGED OF LL_LogEvent IN FRAME MAIN-FRAME /* Log Event */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Pwd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Pwd MAIN-WIN
ON VALUE-CHANGED OF LL_Pwd IN FRAME MAIN-FRAME /* Password */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SecurityRecord
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SecurityRecord MAIN-WIN
ON VALUE-CHANGED OF LL_SecurityRecord IN FRAME MAIN-FRAME /* Security Record */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME REPORTS.Log_Event
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Log_Event MAIN-WIN
ON RETURN OF REPORTS.Log_Event IN FRAME MAIN-UPDATE-FRAME /* Log Event */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE REPORTS THEN DO WITH FRAME MAIN-FRAME:
      FIND ACCESS WHERE ACCESS.Module = "Reports-SA"
                    AND ACCESS.Button = REPORTS.Rep_Name NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ACCESS THEN DO:
         ASSIGN  LL_SecurityRecord = no.
         DISPLAY LL_SecurityRecord.
         HIDE LC_Units LC_Users LI_Level LL_LogEvent LL_Pwd LL_Hide.
      END.
      ELSE DO:
         ASSIGN  LL_SecurityRecord = yes
                 LL_LogEvent       = ACCESS.Log_Event 
                 LI_Level          = ACCESS.Level 
                 LL_Pwd            = (ACCESS.Password <> "")
                 LL_Hide           = ACCESS.HideSecurity
                 LC_Users          = ACCESS.Users 
                 LC_Units          = ACCESS.Units.
         DISPLAY LL_SecurityRecord LL_Hide
                 LL_LogEvent 
                 LI_Level
                 LL_Pwd
                 LC_Users
                 LC_Units.
      END.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN  LL_SecurityRecord = no.
      DISPLAY LL_SecurityRecord.
      HIDE LC_Units LC_Users LI_Level LL_LogEvent LL_Pwd LL_Hide.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME REPORTS.Must_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Must_Print MAIN-WIN
ON RETURN OF REPORTS.Must_Print IN FRAME MAIN-UPDATE-FRAME /* Must Print */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME REPORTS.Nbr_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Nbr_Reports MAIN-WIN
ON LEAVE OF REPORTS.Nbr_Reports IN FRAME MAIN-UPDATE-FRAME /* #Reports */
DO:
  if integer(self:screen-value) > 3 or integer(self:screen-value) < 1 
  then do:
         message "You can't have more than 3 reports"
             view-as alert-box warning buttons ok.
         return no-apply.
       end.
  ASSIGN reports.Nbr_Reports.
  CASE Nbr_Reports:
  when 2 then assign Rep_Desc[2]:sensitive = true
                     Rep_Desc[2]:visible   = true
                     Rep_Desc[3]:sensitive = false
                     Rep_Desc[3]:visible   = false.
  when 3 then assign Rep_Desc[2]:sensitive = true
                     Rep_Desc[2]:visible   = true
                     Rep_Desc[3]:sensitive = true
                     Rep_Desc[3]:visible   = true.
  OtherWise   assign Rep_Desc[2]:sensitive = false
                     Rep_Desc[2]:visible   = false
                     Rep_Desc[3]:sensitive = false
                     Rep_Desc[3]:visible   = false.
  End Case.
  if Rep_Desc[2]:sensitive = true then do:
                                         apply "entry" to Rep_Desc[2].
                                         return no-apply.
                                       end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME REPORTS.Prn_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Prn_ID MAIN-WIN
ON HELP OF REPORTS.Prn_ID IN FRAME MAIN-UPDATE-FRAME /* Printer ID */
OR "MOUSE-SELECT-DBLCLICK" OF Prn_ID IN FRAME MAIN-UPDATE-FRAME
DO:
  {incl\FldHelp.i "help\sysprn.w(FALSE, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Prn_ID MAIN-WIN
ON LEAVE OF REPORTS.Prn_ID IN FRAME MAIN-UPDATE-FRAME /* Printer ID */
DO:
  if last-event:widget-enter = BQ_Printers:handle then leave.
  else
  do:
     if self:screen-value = "" then leave.
     else 
     do:
       if not can-find (first sysprn where sysprn.prn_id = self:screen-value) 
                               then do:
                                      Message "Invalid Printer Id." skip
                                              "Please Choose the Help button."
                                            view-as alert-box warning buttons ok.
                                      return no-apply.
                                    end.
     end.
  end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME REPORTS.Rep_Desc[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Rep_Desc[1] MAIN-WIN
ON LEAVE OF REPORTS.Rep_Desc[1] IN FRAME MAIN-UPDATE-FRAME /* Description[1] */
DO:
  if self:screen-value = "" then do:
    message "Report Description should not be empty."
          view-as alert-box warning buttons ok.
    return no-apply.
  end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME REPORTS.Rep_Scope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Rep_Scope MAIN-WIN
ON RETURN OF REPORTS.Rep_Scope IN FRAME MAIN-UPDATE-FRAME /* Scope */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME REPORTS.Rep_Table
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Rep_Table MAIN-WIN
ON ENTRY OF REPORTS.Rep_Table IN FRAME MAIN-UPDATE-FRAME /* Main Table */
DO:
   APPLY "VALUE-CHANGED" TO REPORTS.Rep_Type.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME REPORTS.Rep_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Rep_Type MAIN-WIN
ON RETURN OF REPORTS.Rep_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORTS.Rep_Type MAIN-WIN
ON VALUE-CHANGED OF REPORTS.Rep_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
  case self:screen-value :
  when "1" then DO:
  /*  disable BQ_Printers Default_Font Front_Page Laser_Only reports.Nbr_Copies 
     Nbr_Reports Page_Length Page_Width Path_Name Prn_ID Prog_Name 
     Rep_Desc[1] Rep_Desc[2] Rep_Desc[3] 
     Rep_Scope Rep_Temp 
     Allow_Stop Force_Font Log_Event Min_Copies Must_Print Time_Treshold
    with frame main-update-frame.*/
    DISABLE REPORTS.Nbr_Reports with frame main-update-frame.
    enable BQ_Printers Default_Font Front_Page Laser_Only Nbr_Copies 
     Page_Length Page_Width Path_Name Prn_ID Prog_Name 
     Rep_Desc[1] 
     Rep_Desc[2] 
     Rep_Desc[3] 
     Rep_Scope Rep_Temp 
     Allow_Stop Force_Font Log_Event Min_Copies Must_Print Time_Treshold
    with frame main-update-frame.
  END. 
  OtherWise 
    enable BQ_Printers Default_Font Front_Page Laser_Only Nbr_Copies 
     Nbr_Reports Page_Length Page_Width Path_Name Prn_ID Prog_Name 
     Rep_Desc[1] 
     Rep_Desc[2] when Nbr_Reports > 1
     Rep_Desc[3] when Nbr_Reports > 2
     Rep_Scope Rep_Temp 
     Allow_Stop Force_Font Log_Event Min_Copies Must_Print Time_Treshold
    with frame main-update-frame.
  end case.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{reports\reports.msc}               /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY ORDER-FILL LL_SecurityRecord LL_LogEvent LC_Units LI_Level LC_Users 
          LL_Hide LL_Pwd 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW LL_SecurityRecord LL_LogEvent LL_Hide LL_Pwd 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE REPORTS THEN 
    DISPLAY REPORTS.Rep_Name REPORTS.Rep_Desc[1] REPORTS.Rep_Table 
          REPORTS.HideInHelp REPORTS.Path_Name REPORTS.Prog_Name 
          REPORTS.Rep_Type REPORTS.Rep_Scope REPORTS.Rep_Temp 
          REPORTS.Nbr_Reports REPORTS.Rep_Desc[2] REPORTS.Rep_Desc[3] 
          REPORTS.Prn_ID REPORTS.Nbr_Copies REPORTS.Min_Copies 
          REPORTS.Default_Font REPORTS.Page_Width REPORTS.Page_Length 
          REPORTS.Time_Treshold REPORTS.Laser_Only REPORTS.Force_Font 
          REPORTS.Log_Event REPORTS.Must_Print REPORTS.Front_Page 
          REPORTS.Allow_Stop 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE REPORTS.Rep_Name REPORTS.Rep_Desc[1] REPORTS.Rep_Table 
         REPORTS.HideInHelp REPORTS.Path_Name REPORTS.Prog_Name 
         REPORTS.Rep_Type REPORTS.Rep_Scope REPORTS.Rep_Temp 
         REPORTS.Nbr_Reports BQ_Printers REPORTS.Prn_ID REPORTS.Nbr_Copies 
         REPORTS.Min_Copies REPORTS.Default_Font REPORTS.Page_Width 
         REPORTS.Page_Length REPORTS.Time_Treshold REPORTS.Laser_Only 
         REPORTS.Force_Font REPORTS.Must_Print REPORTS.Front_Page 
         REPORTS.Allow_Stop B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    \dqprog\reports\OQ-Rep.i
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
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


