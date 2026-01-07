&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\Events.w
      PURPOSE:  Manage Claim Events
       AUTHOR:  Nabil J. Salloum
      CREATED:  Aug. 4, 2001.
============================================================================= */
CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           EVENTS

&SCOPED-DEFINE MAIN-TABLE       EVENTS
&SCOPED-DEFINE MAIN-KEY         EVENTS.EventNo
&SCOPED-DEFINE MAIN-LOG         TRIM(STRING(EVENTS.EventNo))
&SCOPED-DEFINE MAIN-WHERE       WHERE EVENTS.EvtDesc CONTAINS cBegins
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Event no: " + TRIM(STRING({&MAIN-KEY})) SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no EVENTS.EvtDate:SENSITIVE = NOT CAN-FIND(FIRST EVENTCLM OF EVENTS NO-LOCK)
&SCOPED-DEFINE M-NXT-P          EVENTS.EvtDate

&SCOPED-DEFINE MAIN-VALIDATE    insur\re\Events.vld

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

&SCOPED-DEFINE MANDATORY-LIST   EVENTS.EvtDesc
&SCOPED-DEFINE RETURN-LIST      EVENTS.EvtCatastrophy
/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */
{incl\GetProg.i}

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 1                       /* 3 Indexes */
       LC_ORDLST_MAIN        = ",1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_FIELD AS CHAR NO-UNDO.
DEF VAR LH_FIELD AS WIDGET-HANDLE NO-UNDO.

DEF VAR LC_Program AS CHAR NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.
DEF VAR LL_HaveClaims AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CLAIM-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES EVENTCLM CLAIMS EVENTS

/* Definitions for BROWSE CLAIM-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CLAIM-BRW ~
TRIM(CLAIMS.Sub_Journal) + "/" + STRING(CLAIMS.ClaimYear, "9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) ~
CLAIMS.ClaimStatus 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CLAIM-BRW CLAIMS.ClaimStatus 
&Scoped-define ENABLED-TABLES-IN-QUERY-CLAIM-BRW CLAIMS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-CLAIM-BRW CLAIMS
&Scoped-define QUERY-STRING-CLAIM-BRW FOR EACH EVENTCLM NO-LOCK, ~
      EACH CLAIMS WHERE CLAIMS.ClaimSerNo = EVENTCLM.ClaimSerNo NO-LOCK
&Scoped-define OPEN-QUERY-CLAIM-BRW OPEN QUERY CLAIM-BRW FOR EACH EVENTCLM NO-LOCK, ~
      EACH CLAIMS WHERE CLAIMS.ClaimSerNo = EVENTCLM.ClaimSerNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CLAIM-BRW EVENTCLM CLAIMS
&Scoped-define FIRST-TABLE-IN-QUERY-CLAIM-BRW EVENTCLM
&Scoped-define SECOND-TABLE-IN-QUERY-CLAIM-BRW CLAIMS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW EVENTS.EventNo EVENTS.EvtDate ~
EVENTS.EvtCatastrophy SUBSTRING (EVENTS.EvtDesc,1,50) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW EVENTS.EventNo 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW EVENTS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW EVENTS
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH EVENTS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH EVENTS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW EVENTS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW EVENTS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS EVENTS.EvtDesc 
&Scoped-define ENABLED-TABLES EVENTS
&Scoped-define FIRST-ENABLED-TABLE EVENTS
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done cBegins LL_Catastrophy MAIN-BRW B_OpenClaim ~
B_EditClaim CLAIM-BRW 
&Scoped-Define DISPLAYED-FIELDS EVENTS.EvtDesc EVENTS.EvtEndDate 
&Scoped-define DISPLAYED-TABLES EVENTS
&Scoped-define FIRST-DISPLAYED-TABLE EVENTS
&Scoped-Define DISPLAYED-OBJECTS cBegins LL_Catastrophy ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 EVENTS.EvtDate EVENTS.EvtCatastrophy ~
EVENTS.EvtEndDate EVENTS.EvtDesc 
&Scoped-define List-5 EVENTCLM.ClaimSerNo EVENTCLM.DateLinked ~
EVENTCLM.User_No 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-EvtDesc 
       MENU-ITEM m_Print        LABEL "Print..."      .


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

DEFINE BUTTON B_EditClaim 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit Claim":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Claim".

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

DEFINE BUTTON B_OpenClaim 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "Open Claim":L 
     SIZE 5.6 BY 1.24 TOOLTIP "View Claim".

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

DEFINE VARIABLE cBegins AS CHARACTER FORMAT "X(256)":U 
     LABEL "Show Events having the Word(s)" 
     VIEW-AS FILL-IN 
     SIZE 53.6 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 4 BY .62
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-101
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.8 BY 1.52.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.8 BY 4.24.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.4 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_Catastrophy AS LOGICAL INITIAL no 
     LABEL "Show Catastrophies Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 28.6 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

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
     SIZE 82.4 BY 1.95.

DEFINE RECTANGLE RECT-100
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 7.71.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18 BY 2.

DEFINE RECTANGLE RECT-99
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.6 BY 4.62.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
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
DEFINE QUERY CLAIM-BRW FOR 
      EVENTCLM, 
      CLAIMS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      EVENTS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CLAIM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CLAIM-BRW MAIN-WIN _STRUCTURED
  QUERY CLAIM-BRW NO-LOCK DISPLAY
      TRIM(CLAIMS.Sub_Journal) + "/" + STRING(CLAIMS.ClaimYear, "9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) COLUMN-LABEL " Claim Official no" FORMAT "X(24)":U
            WIDTH 23.6 COLUMN-FONT 4
      CLAIMS.ClaimStatus COLUMN-LABEL " S" FORMAT "X(2)":U WIDTH 3
  ENABLE
      CLAIMS.ClaimStatus
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 31.8 BY 7.86
         BGCOLOR 15 FGCOLOR 12 FONT 8 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      EVENTS.EventNo COLUMN-LABEL "!Event Serial#" FORMAT ">>>,>>>,>>9":U
      EVENTS.EvtDate COLUMN-LABEL "! Occured on" FORMAT "99/99/9999":U
      EVENTS.EvtCatastrophy COLUMN-LABEL " Ktast-! rophy" FORMAT "yes/":U
            WIDTH 7.8 COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      SUBSTRING (EVENTS.EvtDesc,1,50) COLUMN-LABEL " Description" FORMAT "X(50)":U
            WIDTH 49.4 COLUMN-FONT 4
  ENABLE
      EVENTS.EventNo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 91.2 BY 6.86
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.76 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.76 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.76 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.48 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 31 ROW 3.84
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     EVENTS.EventNo AT ROW 1.86 COL 2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 15.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     EVENTS.EvtDate AT ROW 1.86 COL 33.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     EVENTS.EvtCatastrophy AT ROW 3.33 COL 22
          VIEW-AS TOGGLE-BOX
          SIZE 20.8 BY .86 TOOLTIP "Is Event a Catastrophy?"
          FGCOLOR 12 FONT 23
     EVENTS.EvtEndDate AT ROW 4.71 COL 33.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     EVENTS.EvtDesc AT ROW 8.38 COL 4 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 1000
          SIZE 113.6 BY 7
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 16.38 COL 2.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.38 COL 17.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 16.38 COL 54.4
     BN_Prev_Main AT ROW 16.38 COL 60
     BN_Next_Main AT ROW 16.38 COL 65.6
     BN_Last_Main AT ROW 16.38 COL 71.2
     B_HELP_MAIN AT ROW 16.38 COL 77.8 HELP
          "Help"
     RECT-98 AT ROW 1.43 COL 2.2
     RECT-100 AT ROW 7.91 COL 2.2
     RECT-1 AT ROW 16.05 COL 1.8
     RECT-99 AT ROW 1.43 COL 19.8
     " Description" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 7.57 COL 3.8
          FONT 4
     " Event no" VIEW-AS TEXT
          SIZE 10 BY .67 AT ROW 1.14 COL 3.6
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126 BY 18.19
         FONT 8
         TITLE "Claim Event Record":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.43 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.43 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.43 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.43 COL 102.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.43 COL 108 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 113.6 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 119.2 HELP
          "Exit this Process"
     cBegins AT ROW 3.24 COL 37.6 COLON-ALIGNED HELP
          "Enter Words to Search for in Events Description" DEBLANK  AUTO-RETURN 
     LL_Catastrophy AT ROW 3.43 COL 94 HELP
          "Check to See Catastrophies Only"
     MAIN-BRW AT ROW 4.57 COL 2.2 HELP
          "Select Event"
     B_OpenClaim AT ROW 4.71 COL 94.6 HELP
          "View Selected Claim Record"
     B_EditClaim AT ROW 4.71 COL 100.4 HELP
          "Edit/Modify Selected Claim Record"
     CLAIM-BRW AT ROW 6.19 COL 94 HELP
          "Linked Claims"
     EVENTS.EvtDesc AT ROW 12.29 COL 2.2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 91.2 BY 6.14 TOOLTIP "Event Description"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ORDER-FILL AT ROW 1.95 COL 82.4 COLON-ALIGNED NO-LABEL
     EVENTS.EvtEndDate AT ROW 11.52 COL 15.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 13.4 BY .62
          FGCOLOR 1 
     EVENTCLM.ClaimSerNo AT ROW 14.38 COL 105 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 17.2 BY .62
          FGCOLOR 0 FONT 4
     EVENTCLM.DateLinked AT ROW 15.24 COL 105 COLON-ALIGNED
          LABEL "Linked"
           VIEW-AS TEXT 
          SIZE 15 BY .62 TOOLTIP "Date Linked"
          FGCOLOR 0 FONT 4
     EVENTCLM.User_No AT ROW 16 COL 105 COLON-ALIGNED
          LABEL "By user" FORMAT ">>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 0 FONT 4
     RECT-101 AT ROW 4.57 COL 94
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-149 AT ROW 14.19 COL 94
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126 BY 18.19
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
         TITLE              = "Claim Event"
         COLUMN             = 17.6
         ROW                = 3.86
         HEIGHT             = 18.19
         WIDTH              = 126
         MAX-HEIGHT         = 18.19
         MAX-WIDTH          = 126
         VIRTUAL-HEIGHT     = 18.19
         VIRTUAL-WIDTH      = 126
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
/* BROWSE-TAB MAIN-BRW LL_Catastrophy MAIN-FRAME */
/* BROWSE-TAB CLAIM-BRW B_EditClaim MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "EVENTS-MAIN".

/* SETTINGS FOR FILL-IN EVENTCLM.ClaimSerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
/* SETTINGS FOR FILL-IN EVENTCLM.DateLinked IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       EVENTS.EvtDesc:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-EvtDesc:HANDLE
       EVENTS.EvtDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN EVENTS.EvtEndDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-101 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-149 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FILL-IN EVENTCLM.User_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "EVENTS-FORM".

/* SETTINGS FOR FILL-IN EVENTS.EventNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX EVENTS.EvtCatastrophy IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN EVENTS.EvtDate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR EVENTS.EvtDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN EVENTS.EvtEndDate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-100 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-99 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CLAIM-BRW
/* Query rebuild information for BROWSE CLAIM-BRW
     _TblList          = "ims.EVENTCLM,ims.CLAIMS WHERE ims.EVENTCLM ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "CLAIMS.ClaimSerNo = EVENTCLM.ClaimSerNo"
     _FldNameList[1]   > "_<CALC>"
"TRIM(CLAIMS.Sub_Journal) + ""/"" + STRING(CLAIMS.ClaimYear, ""9999"") + ""/"" + TRIM(STRING(CLAIMS.ClaimNo))" " Claim Official no" "X(24)" ? ? ? 4 ? ? ? no ? no no "23.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMS.ClaimStatus
"CLAIMS.ClaimStatus" " S" "X(2)" "character" ? ? ? ? ? ? yes ? no no "3" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CLAIM-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.EVENTS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.EVENTS.EventNo
"EVENTS.EventNo" "!Event Serial#" ? "integer" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.EVENTS.EvtDate
"EVENTS.EvtDate" "! Occured on" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.EVENTS.EvtCatastrophy
"EVENTS.EvtCatastrophy" " Ktast-! rophy" "yes/" "logical" ? 12 ? 12 15 ? no ? no no "7.8" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"SUBSTRING (EVENTS.EvtDesc,1,50)" " Description" "X(50)" ? ? ? 4 ? ? ? no ? no no "49.4" yes no no "U" "" ""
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Claim Event Record */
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


&Scoped-define SELF-NAME B_EditClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_EditClaim MAIN-WIN
ON CHOOSE OF B_EditClaim IN FRAME MAIN-FRAME /* Edit Claim */
DO:
   RUN OpenClaim ("Edit").
   OPEN QUERY CLAIM-BRW
          FOR EACH EVENTCLM WHERE EVENTCLM.EventNo = EVENTS.EventNo NO-LOCK,
              EACH CLAIMS WHERE CLAIMS.ClaimSerNo = EVENTCLM.ClaimSerNo NO-LOCK.
   APPLY "VALUE-CHANGED" TO CLAIM-BRW.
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


&Scoped-define SELF-NAME B_OpenClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OpenClaim MAIN-WIN
ON CHOOSE OF B_OpenClaim IN FRAME MAIN-FRAME /* Open Claim */
DO:
   RUN OpenClaim ("View").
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
   RUN PrintReport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cBegins
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cBegins MAIN-WIN
ON LEAVE OF cBegins IN FRAME MAIN-FRAME /* Show Events having the Word(s) */
DO:
   ASSIGN cBegins.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CLAIM-BRW
&Scoped-define SELF-NAME CLAIM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIM-BRW MAIN-WIN
ON ENTRY OF CLAIM-BRW IN FRAME MAIN-FRAME
DO:
   LC_Focus = "C".
   RUN OVC-CLAIM-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIM-BRW MAIN-WIN
ON VALUE-CHANGED OF CLAIM-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-CLAIM-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME EVENTS.EventNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.EventNo MAIN-WIN
ON ENTRY OF EVENTS.EventNo IN FRAME MAIN-UPDATE-FRAME /* Event no */
DO:
   APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.EventNo MAIN-WIN
ON LEAVE OF EVENTS.EventNo IN FRAME MAIN-UPDATE-FRAME /* Event no */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.EventNo = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}
   EVENTS.EventNo:SENSITIVE = no.
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME EVENTS.EvtCatastrophy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.EvtCatastrophy MAIN-WIN
ON VALUE-CHANGED OF EVENTS.EvtCatastrophy IN FRAME MAIN-UPDATE-FRAME /* Catastrophy */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN EVENTS.EvtEndDate:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN EVENTS.EvtEndDate:SENSITIVE = no
             EVENTS.EvtEndDate = EVENTS.EvtDate.
      DISPLAY EVENTS.EvtEndDate WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME EVENTS.EvtDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.EvtDate MAIN-WIN
ON ENTRY OF EVENTS.EvtDate IN FRAME MAIN-UPDATE-FRAME /* Occured on */
DO:
   IF LL_HaveClaims THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      DISABLE EVENTS.EvtDate EVENTS.EvtCatastrophy 
              EVENTS.EvtEndDate WHEN NOT EVENTS.EvtCatastrophy.
      APPLY "ENTRY" TO EVENTS.EvtDesc. 
   END.
   ELSE DO:
      APPLY "VALUE-CHANGED" TO EVENTS.EvtCatastrophy.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.EvtDate MAIN-WIN
ON LEAVE OF EVENTS.EvtDate IN FRAME MAIN-UPDATE-FRAME /* Occured on */
DO:
   ASSIGN dDate = DATE({&SELF-NAME}:SCREEN-VALUE) NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING(dDate,"99/99/9999")
          {&SELF-NAME}.
   IF dDate > TODAY THEN DO:
      MESSAGE "Are you Predicting a Catastrophy on:" {&SELF-NAME}:SCREEN-VALUE "?" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME EVENTS.EvtDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.EvtDesc MAIN-WIN
ON LEAVE OF EVENTS.EvtDesc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   ASSIGN EVENTS.EvtDesc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME EVENTS.EvtEndDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EVENTS.EvtEndDate MAIN-WIN
ON LEAVE OF EVENTS.EvtEndDate IN FRAME MAIN-UPDATE-FRAME /* Ended on */
DO:
   ASSIGN dDate = DATE({&SELF-NAME}:SCREEN-VALUE) NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING(dDate,"99/99/9999")
          {&SELF-NAME}.
   IF {&SELF-NAME} < EVENTS.EvtDate THEN DO:
      MESSAGE "Invalid Catastrophy End Date!" SKIP(1)
              "Contradicts with Occured on Date." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_Catastrophy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Catastrophy MAIN-WIN
ON VALUE-CHANGED OF LL_Catastrophy IN FRAME MAIN-FRAME /* Show Catastrophies Only */
DO:
   ASSIGN LL_Catastrophy.
   RUN OpenQuery.
   APPLY "ENTRY" TO MAIN-BRW.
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
ON END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_EditClaim:SENSITIVE = no
          B_OpenClaim:SENSITIVE = no.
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
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Print MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Print /* Print... */
DO:
   RUN PrintEvent.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CLAIM-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\Events.msc}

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
  DISPLAY cBegins LL_Catastrophy ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE EVENTS THEN 
    DISPLAY EVENTS.EvtDesc EVENTS.EvtEndDate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done cBegins 
         LL_Catastrophy MAIN-BRW B_OpenClaim B_EditClaim CLAIM-BRW 
         EVENTS.EvtDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE EVENTS THEN 
    DISPLAY EVENTS.EventNo EVENTS.EvtDate EVENTS.EvtCatastrophy EVENTS.EvtEndDate 
          EVENTS.EvtDesc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE EVENTS.EvtDate EVENTS.EvtCatastrophy EVENTS.EvtEndDate EVENTS.EvtDesc 
         B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenClaim MAIN-WIN 
PROCEDURE OpenClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF INPUT PARAMETER PC_Action AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Program = GetProgram("insur\claims\Claims-D.w", GL_Develop)
          MAIN-WIN:SENSITIVE = no.
   RUN VALUE(LC_Program) (PC_Action, CLAIMS.ClaimSerNo, OUTPUT LL_work).
   ASSIGN MAIN-WIN:SENSITIVE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cBegins = "" THEN DO:
      IF LL_Catastrophy THEN DO:
         OPEN QUERY MAIN-BRW
                FOR EACH EVENTS WHERE EVENTS.EvtCatastrophy = yes NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY MAIN-BRW
                FOR EACH EVENTS NO-LOCK.
      END.
   END.
   ELSE DO:
      ASSIGN cBegins = REPLACE(cBegins, " or ", " | ")
             cBegins = REPLACE(cBegins, " ou ", " | ")
             cBegins = REPLACE(cBegins, " and ", " ")
             cBegins = REPLACE(cBegins, " et ", " | ").
      IF LL_Catastrophy THEN DO:
         OPEN QUERY MAIN-BRW
                FOR EACH EVENTS WHERE EVENTS.EvtDesc CONTAINS cBegins 
                                  AND EVENTS.EvtCatastrophy = yes NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY MAIN-BRW
                FOR EACH EVENTS WHERE EVENTS.EvtDesc CONTAINS cBegins NO-LOCK.
      END.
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
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\OQ-Branc.i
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-CLAIM-BRW MAIN-WIN 
PROCEDURE OVC-CLAIM-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE CLAIMS THEN DO:
       ASSIGN B_OpenClaim:SENSITIVE = yes
              B_EditClaim:SENSITIVE = yes
              B_Reports:SENSITIVE = (ENTRY(1, B_Reports:PRIVATE-DATA) = "1").
       DISPLAY {&LIST-5} WITH FRAME MAIN-FRAME.
    END.
    ELSE DO:
       HIDE {&LIST-5} IN FRAME MAIN-FRAME.
       ASSIGN B_OpenClaim:SENSITIVE = no
              B_EditClaim:SENSITIVE = no
              B_Reports:SENSITIVE = no.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-WIN 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE EVENTS THEN DO:
       DISPLAY EVENTS.EvtDesc WITH FRAME MAIN-FRAME.
       IF EVENTS.EvtCatastrophy THEN
          DISPLAY EVENTS.EvtEndDate WITH FRAME MAIN-FRAME.
       ELSE
          HIDE EVENTS.EvtEndDate IN FRAME MAIN-FRAME.
       LL_haveClaims = CAN-FIND (FIRST EVENTCLM WHERE EVENTCLM.EventNo = EVENTS.EventNo NO-LOCK).
       OPEN QUERY CLAIM-BRW
              FOR EACH EVENTCLM WHERE EVENTCLM.EventNo = EVENTS.EventNo NO-LOCK,
                  EACH CLAIMS WHERE CLAIMS.ClaimSerNo = EVENTCLM.ClaimSerNo NO-LOCK.
       APPLY "VALUE-CHANGED" TO CLAIM-BRW.
       ASSIGN B_EditClaim:SENSITIVE = no
              B_OpenClaim:SENSITIVE = no
              B_Reports:SENSITIVE = (ENTRY(1, B_Reports:PRIVATE-DATA) = "1").
    END.
    ELSE DO:
       CLOSE QUERY CLAIM-BRW.
       HIDE EVENTS.EvtDesc IN FRAME MAIN-FRAME.
       LL_HaveClaims = no.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintEvent MAIN-WIN 
PROCEDURE PrintEvent :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   {incl\PrintEditor.i EVENTS.EvtDesc}
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport MAIN-WIN 
PROCEDURE PrintReport :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Focus = "M" THEN DO:
      ASSIGN MAIN-BRW:PRIVATE-DATA = TRIM(STRING(LL_Catastrophy,"Catastrophy/All")) +
                                     " Declared Events as at: " + STRING(TODAY,"99/99/9999").
      IF cBegins <> "" THEN DO:
         ASSIGN MAIN-BRW:PRIVATE-DATA = MAIN-BRW:PRIVATE-DATA + chr(10) +
                                        " Having the Word(s): " + REPLACE(cBegins:SCREEN-VALUE,","," ").
      END.
      RUN util\BrwSend.w (MAIN-BRW:Handle).
   END.
   ELSE DO:
      ASSIGN CLAIM-BRW:PRIVATE-DATA = "Claims Related to Event# " + 
                                      TRIM(STRING(EVENTCLM.EventNo)) +
                                      " - " + REPLACE(SUBSTR(EVENTS.EvtDesc,1,50),","," ").
   
   RUN util\BrwSend.w (CLAIM-BRW:Handle).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN cBegins = "".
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

