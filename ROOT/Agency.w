&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-STATIONS FOR STATIONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  root\Agency.w
      PURPOSE:  Insurance Co. Agencies
       AUTHOR:  Nabil J. Salloum
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           AGENCY

&SCOPED-DEFINE MAIN-TABLE       AGENCY
&SCOPED-DEFINE MAIN-KEY         AGENCY.AgencyNo
&SCOPED-DEFINE MAIN-LOG         STRING(AGENCY.AgencyNo,"99")
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     cAddress
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          AGENCY.AgencyName
&SCOPED-DEFINE M-DEL-MSG        "Agency: " + STRING({&MAIN-KEY},"99") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          AGENCY.AgencyName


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
    &SCOPED-DEFINE CKL             {&CHILD-KEY}
&ENDIF

&SCOPED-DEFINE MANDATORY-LIST   AgencyName
/* &SCOPED-DEFINE CAPS-LIST */

/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* 0 Index */
       LC_ORDLST_MAIN        = ",1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_FIELD AS CHAR NO-UNDO.
DEF VAR LH_FIELD AS WIDGET-HANDLE NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES AGENCY STATIONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW AGENCY.AgencyNo AGENCY.AgencyName ~
ENTRY(INTEGER(AGENCY.AgencyStatus) + 1, " Active, Stopped") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH AGENCY NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW AGENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW AGENCY


/* Definitions for BROWSE STATIONS-BRW                                  */
&Scoped-define FIELDS-IN-QUERY-STATIONS-BRW STATIONS.Stno STATIONS.IsActive ~
STATIONS.CashStation 
&Scoped-define ENABLED-FIELDS-IN-QUERY-STATIONS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-STATIONS-BRW
&Scoped-define OPEN-QUERY-STATIONS-BRW OPEN QUERY STATIONS-BRW FOR EACH STATIONS ~
      WHERE STATIONS.AgencyNo = AGENCY.AgencyNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-STATIONS-BRW STATIONS
&Scoped-define FIRST-TABLE-IN-QUERY-STATIONS-BRW STATIONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS AGENCY.AgencyType AGENCY.AgencyAccess 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}AgencyType ~{&FP2}AgencyType ~{&FP3}~
 ~{&FP1}AgencyAccess ~{&FP2}AgencyAccess ~{&FP3}
&Scoped-define ENABLED-TABLES AGENCY
&Scoped-define FIRST-ENABLED-TABLE AGENCY
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW iStno STATIONS-BRW 
&Scoped-Define DISPLAYED-FIELDS AGENCY.AgencyType AGENCY.AgencyAccess 
&Scoped-Define DISPLAYED-OBJECTS iStno 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL AGENCY.AgencyType AGENCY.AgencyAccess 
&Scoped-define List-2 AGENCY.AgencyName SEL-PRODUCTS SEL-CLAIMS ~
AGENCY.AgencyStatus AGENCY.AgencyType AGENCY.AgencyAccess 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ChangeAgency 
     LABEL "Change Agency..." 
     SIZE 26.6 BY 1.14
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

DEFINE VARIABLE iStno AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Seek" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44.4 BY 3.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 1.86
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

DEFINE VARIABLE cAddress AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 50 BY 4.1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.4 BY 1.95.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19 BY 2.33.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19 BY 2.33.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19 BY 3.38.

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.8 BY 11.86.

DEFINE RECTANGLE RECT-27
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.2 BY 11.86.

DEFINE VARIABLE SEL-CLAIMS AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17.2 BY 10.95
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SEL-PRODUCTS AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17.2 BY 10.95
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
      AGENCY SCROLLING.

DEFINE QUERY STATIONS-BRW FOR 
      STATIONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      AGENCY.AgencyNo COLUMN-LABEL " No"
      AGENCY.AgencyName COLUMN-LABEL "Agency Name" FORMAT "X(69)"
            COLUMN-FONT 4
      ENTRY(INTEGER(AGENCY.AgencyStatus) + 1, " Active, Stopped") COLUMN-LABEL " Status" FORMAT "X(9)"
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 88.4 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE STATIONS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS STATIONS-BRW MAIN-WIN _STRUCTURED
  QUERY STATIONS-BRW NO-LOCK DISPLAY
      STATIONS.Stno
      STATIONS.IsActive FORMAT " yes/" COLUMN-FGCOLOR 9
      STATIONS.CashStation COLUMN-LABEL "Cash" FORMAT " yes/" COLUMN-FGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 26.6 BY 13
         FGCOLOR 4 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     AGENCY.AgencyNo AT ROW 1.29 COL 14 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Agency no" FORMAT "999"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     AGENCY.AgencyName AT ROW 2.38 COL 14 COLON-ALIGNED FORMAT "X(50)"
          VIEW-AS FILL-IN 
          SIZE 65 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     AGENCY.Adr_Seq AT ROW 3.52 COL 14 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Address"
          VIEW-AS FILL-IN 
          SIZE 5.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     cAddress AT ROW 3.52 COL 21.8 NO-LABEL
     SEL-PRODUCTS AT ROW 4.24 COL 74.6 NO-LABEL
     SEL-CLAIMS AT ROW 4.24 COL 95.4 NO-LABEL
     AGENCY.AgencyStatus AT ROW 5.52 COL 4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Active", "0":U,
"Stopped", "1":U
          SIZE 13.4 BY 1.71
          FGCOLOR 1 FONT 4
     AGENCY.AgencyType AT ROW 8.48 COL 4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Physical", "0":U,
"Virtual", "1":U
          SIZE 12.2 BY 1.67
          FGCOLOR 1 FONT 4
     AGENCY.AgencyAccess AT ROW 11.62 COL 4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "LAN", "0":U,
"RTS", "1":U,
"Seperate DB", "2":U
          SIZE 16 BY 2.71
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 16.24 COL 3 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.24 COL 18.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 16.24 COL 53.6
     BN_Prev_Main AT ROW 16.24 COL 59.2
     BN_Next_Main AT ROW 16.24 COL 64.8
     BN_Last_Main AT ROW 16.24 COL 70.4
     B_HELP_MAIN AT ROW 16.24 COL 77 HELP
          "Help"
     " Status" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 4.81 COL 3.4
          FONT 4
     " Allowed Products" VIEW-AS TEXT
          SIZE 18 BY .62 AT ROW 3.52 COL 74
          FONT 4
     RECT-24 AT ROW 11.19 COL 2.2
     " Type" VIEW-AS TEXT
          SIZE 6.6 BY .62 AT ROW 7.76 COL 3.4
          FONT 4
     RECT-1 AT ROW 16 COL 1.8
     " Manage Claims of" VIEW-AS TEXT
          SIZE 18 BY .62 AT ROW 3.52 COL 94.8
          FONT 4
     RECT-27 AT ROW 3.81 COL 93.2
     " Access through" VIEW-AS TEXT
          SIZE 16.4 BY .62 AT ROW 10.86 COL 3.4
          FONT 4
     RECT-23 AT ROW 8.05 COL 2.2
     RECT-22 AT ROW 5.14 COL 2.2
     RECT-26 AT ROW 3.81 COL 72.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.4 BY 18.19
         FONT 8
         TITLE "Agency Record":L.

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
         AT COL 31 ROW 3.84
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
     B_ORDER AT ROW 1.52 COL 95 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 100.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 106.2 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 111.8 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.67 COL 85.4 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 3.48 COL 2.6 HELP
          "Select Agency"
     iStno AT ROW 3.29 COL 111 COLON-ALIGNED HELP
          "Seek Station no." DEBLANK  AUTO-RETURN 
     STATIONS-BRW AT ROW 4.43 COL 93 HELP
          "Stations of Selected Agency"
     Bn_ChangeAgency AT ROW 17.57 COL 93 HELP
          "Move Station to Another Agency"
     AGENCY.AgencyType AT ROW 16.57 COL 4.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Physical", "0":U,
"Virtual", "1":U
          SIZE 14 BY 1.71
          FGCOLOR 1 FONT 4
     AGENCY.AgencyAccess AT ROW 16.57 COL 22.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "LAN", "0":U,
"RTS", "1":U,
"Seperate DB", "2":U
          SIZE 18.4 BY 2.14
          FGCOLOR 1 FONT 4
     RECT-25 AT ROW 15.91 COL 2.6
     "Stations" VIEW-AS TEXT
          SIZE 9.6 BY .86 AT ROW 3.38 COL 93
          FGCOLOR 4 
     " Access Through" VIEW-AS TEXT
          SIZE 17.4 BY .62 AT ROW 15.67 COL 22.2
          FONT 4
     " Type" VIEW-AS TEXT
          SIZE 6.2 BY .62 AT ROW 15.67 COL 4.2
          FONT 4
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.41 BY 18.05
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-STATIONS B "?" ? ims STATIONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Company Agencies"
         COLUMN             = 26.8
         ROW                = 7.19
         HEIGHT             = 18.19
         WIDTH              = 119.4
         MAX-HEIGHT         = 18.19
         MAX-WIDTH          = 119.4
         VIRTUAL-HEIGHT     = 18.19
         VIRTUAL-WIDTH      = 119.4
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
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* BROWSE-TAB STATIONS-BRW iStno MAIN-FRAME */
/* SETTINGS FOR RADIO-SET AGENCY.AgencyAccess IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RADIO-SET AGENCY.AgencyType IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_ChangeAgency IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "AGENCY-MAIN".

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-25 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN AGENCY.Adr_Seq IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR RADIO-SET AGENCY.AgencyAccess IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN AGENCY.AgencyName IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN AGENCY.AgencyNo IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR RADIO-SET AGENCY.AgencyStatus IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET AGENCY.AgencyType IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "AGENCY-FORM".

ASSIGN 
       cAddress:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-26 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-27 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-CLAIMS IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR SELECTION-LIST SEL-PRODUCTS IN FRAME MAIN-UPDATE-FRAME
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
     _TblList          = "ims.AGENCY"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.AGENCY.AgencyNo
"AGENCY.AgencyNo" " No" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.AGENCY.AgencyName
"AGENCY.AgencyName" "Agency Name" "X(69)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"ENTRY(INTEGER(AGENCY.AgencyStatus) + 1, "" Active, Stopped"")" " Status" "X(9)" ? ? ? ? 12 15 ? no ?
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE STATIONS-BRW
/* Query rebuild information for BROWSE STATIONS-BRW
     _TblList          = "ims.STATIONS"
     _Options          = "NO-LOCK"
     _Where[1]         = "STATIONS.AgencyNo = AGENCY.AgencyNo"
     _FldNameList[1]   = ims.STATIONS.Stno
     _FldNameList[2]   > ims.STATIONS.IsActive
"STATIONS.IsActive" ? " yes/" "logical" ? 9 ? ? ? ? no ?
     _FldNameList[3]   > ims.STATIONS.CashStation
"STATIONS.CashStation" "Cash" " yes/" "logical" ? 9 ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE STATIONS-BRW */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Agency Record */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME AGENCY.Adr_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENCY.Adr_Seq MAIN-WIN
ON LEAVE OF AGENCY.Adr_Seq IN FRAME MAIN-UPDATE-FRAME /* Address */
DO:
   ASSIGN {&SELF-NAME}.
   RUN ReadAddress.
   DISPLAY cAddress WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME AGENCY.AgencyAccess
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENCY.AgencyAccess MAIN-WIN
ON VALUE-CHANGED OF AGENCY.AgencyAccess IN FRAME MAIN-FRAME /* Access */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME AGENCY.AgencyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENCY.AgencyNo MAIN-WIN
ON LEAVE OF AGENCY.AgencyNo IN FRAME MAIN-UPDATE-FRAME /* Agency no */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.AgencyNo = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME AGENCY.AgencyType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENCY.AgencyType MAIN-WIN
ON VALUE-CHANGED OF AGENCY.AgencyType IN FRAME MAIN-FRAME /* Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ChangeAgency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ChangeAgency MAIN-WIN
ON CHOOSE OF Bn_ChangeAgency IN FRAME MAIN-FRAME /* Change Agency... */
DO:
   RUN ChangeAgency.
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


&Scoped-define SELF-NAME iStno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iStno MAIN-WIN
ON LEAVE OF iStno IN FRAME MAIN-FRAME /* Seek */
DO:
   ASSIGN iStno.
   IF iStno = 0 THEN RETURN.
   FIND B-STATIONS WHERE B-STATIONS.Stno = STRING(iStno,"9999") NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-STATIONS THEN DO:
      MESSAGE "Station#" iStno "is Not Defined!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   LR_RecID = RECID(B-STATIONS).
   IF B-STATIONS.AgencyNo <> AGENCY.AgencyNo THEN DO:
      LL_Work = yes.
      MESSAGE "Station#" iStno "Does Not Belong to Agency#" STRING(AGENCY.AgencyNo,"99") SKIP(1)
              "It is in Agency#" STRING(B-STATIONS.AgencyNo,"99") SKIP(1)
              "Would you like to Seek it anyway?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Seek Station..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN.
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.AgencyNo = B-STATIONS.AgencyNo NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         REPOSITION MAIN-BRW TO RECID RECID(MAIN-BUFFER) NO-ERROR.
         IF ERROR-STATUS:ERROR = no THEN DO:
            APPLY "ENTRY" TO MAIN-BRW.
         END.
      END.
   END.
   REPOSITION STATIONS-BRW TO RECID LR_RecID.
   APPLY "ENTRY" TO STATIONS-BRW.
   APPLY "VALUE-CHANGED" TO STATIONS-BRW.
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
   Bn_ChangeAgency:SENSITIVE = no.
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
   IF AVAILABLE AGENCY THEN DO:
      OPEN QUERY STATIONS-BRW
           FOR EACH STATIONS
               WHERE STATIONS.AgencyNo = AGENCY.AgencyNo NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SEL-CLAIMS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CLAIMS MAIN-WIN
ON HELP OF SEL-CLAIMS IN FRAME MAIN-UPDATE-FRAME
DO:
   LC_Work = SEL-CLAIMS:LIST-ITEMS.
   RUN help\ProdSel01.w(no, INPUT-OUTPUT LC_Work).
   ASSIGN SEL-CLAIMS:LIST-ITEMS = LC_Work.
   SEL-CLAIMS = ENTRY(1,LC_Work).
   DISPLAY SEL-CLAIMS WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CLAIMS MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-CLAIMS IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action <> "View" THEN 
      APPLY "HELP" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-PRODUCTS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-PRODUCTS MAIN-WIN
ON HELP OF SEL-PRODUCTS IN FRAME MAIN-UPDATE-FRAME
DO:
   LC_Work = SEL-PRODUCTS:LIST-ITEMS.
   RUN help\ProdSel01.w(no, INPUT-OUTPUT LC_Work).
   ASSIGN SEL-PRODUCTS:LIST-ITEMS = LC_Work.
   SEL-PRODUCTS = ENTRY(1,LC_Work).
   DISPLAY SEL-PRODUCTS WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-PRODUCTS MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-PRODUCTS IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action <> "View" THEN 
      APPLY "HELP" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME STATIONS-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME STATIONS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS-BRW MAIN-WIN
ON ENTRY OF STATIONS-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN B_Add:SENSITIVE = no
         B_Delete:SENSITIVE = no
         B_Edit:SENSITIVE = no
         B_Open:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS-BRW MAIN-WIN
ON VALUE-CHANGED OF STATIONS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE STATIONS THEN DO:
      Bn_ChangeAgency:SENSITIVE = (STATIONS.IsActive = no) AND
                                  (ENTRY(1,Bn_ChangeAgency:PRIVATE-DATA) = "1").
   END.
   ELSE DO:
      Bn_ChangeAgency:SENSITIVE = no.
   END.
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

/* SPECIAL CODE: Replace the following 2 includes by appropriate files      */

{root\Agency.msc}                  /* Branch SPECIAL Code */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeAgency MAIN-WIN 
PROCEDURE ChangeAgency :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\Agency.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" OR
      NUM-ENTRIES(LC_Work) <> 2 THEN RETURN "".
   ASSIGN LI_Work = INTEGER(ENTRY(1,LC_Work))
          LC_Work = ENTRY(2,LC_Work)
          LL_Work = no.
   IF LI_Work = STATIONS.AgencyNo THEN DO:
      MESSAGE "You did not Change the Agency for Station:" STATIONS.StNo SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   MESSAGE "You have Selected to Move Station#" STATIONS.Stno SKIP(1)
           " - From Agency:" STRING(STATIONS.AgencyNo,"99") "-" AGENCY.AgencyName SKIP(1)
           " - To Agency:" STRING(LI_Work,"99") "-" LC_Work SKIP(1)
           "    Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Moving Station..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   FIND CURRENT STATIONS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE STATIONS THEN DO:
      MESSAGE "Station#" STATIONS.Stno "is Currently Locked by another User!" SKIP(1)
              "Please try sometimes later" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.AgencyNo = LI_Work NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN DO:
      ASSIGN STATIONS.AgencyNo = LI_Work
             STATIONS.Adr_Seq  = MAIN-BUFFER.Adr_Seq.
   END.
   FIND CURRENT STATIONS NO-LOCK NO-ERROR.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY iStno 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE AGENCY THEN 
    DISPLAY AGENCY.AgencyType AGENCY.AgencyAccess 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW iStno STATIONS-BRW AGENCY.AgencyType AGENCY.AgencyAccess 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY cAddress SEL-PRODUCTS SEL-CLAIMS 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE AGENCY THEN 
    DISPLAY AGENCY.AgencyNo AGENCY.AgencyName AGENCY.Adr_Seq AGENCY.AgencyStatus 
          AGENCY.AgencyType AGENCY.AgencyAccess 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE AGENCY.AgencyNo AGENCY.AgencyName AGENCY.Adr_Seq cAddress SEL-PRODUCTS 
         SEL-CLAIMS AGENCY.AgencyStatus AGENCY.AgencyType AGENCY.AgencyAccess 
         B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN 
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
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReadAddress MAIN-WIN 
PROCEDURE ReadAddress :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FIND ADDRESS WHERE ADDRESS.PIN     = GI_CoPIN AND
                   ADDRESS.Adr_Seq = AGENCY.Adr_Seq NO-LOCK NO-ERROR.
  IF AVAILABLE ADDRESS THEN
     ASSIGN cAddress = ADDRESS.Adr_Line1 + CRLF +
                       ADDRESS.Adr_Line2 + CRLF +
                       ADDRESS.Adr_Line3.
  ELSE 
     ASSIGN cAddress = "*** Address Not Found ***".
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


