&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\MrkCamp.w
      PURPOSE:  Marketing Campaign
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  July 12, 1996.
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           MRKCAMP

&SCOPED-DEFINE MAIN-TABLE       MRKCAMP
&SCOPED-DEFINE MAIN-KEY         MRKCAMP.CampCode
&SCOPED-DEFINE MAIN-LOG         MRKCAMP.CampCode
&SCOPED-DEFINE MAIN-WHERE       WHERE MRKCAMP.StatusCode >= cFromStatus AND MRKCAMP.StatusCode <= cToStatus
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     MRKCAMP.EndedDate
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Marketing Campaign: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          MRKCAMP.CampDesc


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

/* &SCOPED-DEFINE MANDATORY-LIST   
&SCOPED-DEFINE CAPS-LIST        */

/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* 0 Indexes */
       LC_ORDLST_MAIN        = ",1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_FIELD AS CHAR NO-UNDO.
DEF VAR LH_FIELD AS WIDGET-HANDLE NO-UNDO.
DEF VAR cFromStatus AS CHAR INIT "1" NO-UNDO.
DEF VAR cToStatus   AS CHAR INIT "3" NO-UNDO.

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
&Scoped-define INTERNAL-TABLES ims.MRKCAMP ims.MRKDET ims.POLCOM ~
ims.PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ims.MRKCAMP.CampCode ~
ims.MRKCAMP.CampDesc ims.MRKCAMP.StartedOn ims.MRKCAMP.Duration ~
ENTRY(INTEGER(MRKCAMP.StatusCode) + 1, ",Scheduled,Running,Finished") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW ims.MRKCAMP.CampCode 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW ims.MRKCAMP
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW ims.MRKCAMP
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.MRKCAMP ~
      WHERE MRKCAMP.StatusCode >= cFromStatus ~
 AND MRKCAMP.StatusCode <= cToStatus NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.MRKCAMP ~
      WHERE MRKCAMP.StatusCode >= cFromStatus ~
 AND MRKCAMP.StatusCode <= cToStatus NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.MRKCAMP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.MRKCAMP


/* Definitions for BROWSE POL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-POL-BRW ~
(IF MRKDET.Rec_Type = "0" THEN "Proposal" ELSE "Policy") ~
TRIM(MRKDET.Product) + "/" + TRIM(STRING(MRKDET.Policy_No)) ims.POLCOM.PIN ~
(IF INDEX("MF", PERSONS.Gender) > 0 THEN (PERSONS.Family + ", " + PERSONS.FirstName) ELSE PERSONS.FirstName) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-POL-BRW ims.POLCOM.PIN 
&Scoped-define ENABLED-TABLES-IN-QUERY-POL-BRW ims.POLCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-POL-BRW ims.POLCOM
&Scoped-define QUERY-STRING-POL-BRW FOR EACH ims.MRKDET ~
      WHERE MRKDET.CampCode = MRKCAMP.CampCode NO-LOCK, ~
      EACH ims.POLCOM WHERE POLCOM.Rec_Type = MRKDET.Rec_Type ~
  AND POLCOM.Product = MRKDET.Product ~
  AND POLCOM.Policy_No = MRKDET.Policy_No NO-LOCK, ~
      EACH ims.PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK
&Scoped-define OPEN-QUERY-POL-BRW OPEN QUERY POL-BRW FOR EACH ims.MRKDET ~
      WHERE MRKDET.CampCode = MRKCAMP.CampCode NO-LOCK, ~
      EACH ims.POLCOM WHERE POLCOM.Rec_Type = MRKDET.Rec_Type ~
  AND POLCOM.Product = MRKDET.Product ~
  AND POLCOM.Policy_No = MRKDET.Policy_No NO-LOCK, ~
      EACH ims.PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-POL-BRW ims.MRKDET ims.POLCOM ims.PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-POL-BRW ims.MRKDET
&Scoped-define SECOND-TABLE-IN-QUERY-POL-BRW ims.POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-POL-BRW ims.PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-POL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done CB_Show MAIN-BRW POL-BRW 
&Scoped-Define DISPLAYED-OBJECTS CB_Show ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 ims.MRKCAMP.CampDesc ims.MRKCAMP.StatusCode ~
ims.MRKCAMP.StartedOn ims.MRKCAMP.Duration ims.MRKCAMP.EstimatedCost ~
ims.MRKCAMP.CampNotes 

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

DEFINE VARIABLE CB_Show AS CHARACTER FORMAT "X(256)":U INITIAL "0 - All" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "0 - All","1 - Scheduled","2 - Running","3 - Finished" 
     DROP-DOWN-LIST
     SIZE 20.6 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cProduct AS CHARACTER FORMAT " X(256)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 104.8 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 51.2 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 8.8 BY .62
     FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 1.86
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
     SIZE 82.4 BY 1.95.

DEFINE RECTANGLE RECT-97
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21 BY 3.52.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.6 BY 4.91.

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
DEFINE QUERY MAIN-BRW FOR 
      ims.MRKCAMP SCROLLING.

DEFINE QUERY POL-BRW FOR 
      ims.MRKDET, 
      ims.POLCOM, 
      ims.PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ims.MRKCAMP.CampCode COLUMN-LABEL " C  o  d  e" FORMAT "X(12)":U
            COLUMN-FONT 4
      ims.MRKCAMP.CampDesc COLUMN-LABEL " Marketing Campaign Description" FORMAT "X(58)":U
            WIDTH 58.6 COLUMN-FONT 4
      ims.MRKCAMP.StartedOn COLUMN-LABEL " Date Started" FORMAT "99/99/9999":U
      ims.MRKCAMP.Duration COLUMN-LABEL " # Days" FORMAT ">,>>9":U
      ENTRY(INTEGER(MRKCAMP.StatusCode) + 1, ",Scheduled,Running,Finished") COLUMN-LABEL " S t a t u s" FORMAT "X(16)":U
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
  ENABLE
      ims.MRKCAMP.CampCode
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 116.2 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE POL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS POL-BRW MAIN-WIN _STRUCTURED
  QUERY POL-BRW NO-LOCK DISPLAY
      (IF MRKDET.Rec_Type = "0" THEN "Proposal" ELSE "Policy") COLUMN-LABEL " T y p e" FORMAT "X(13)":U
            COLUMN-FONT 4
      TRIM(MRKDET.Product) + "/" + TRIM(STRING(MRKDET.Policy_No)) COLUMN-LABEL " Reference" FORMAT "X(15)":U
            WIDTH 14.4
      ims.POLCOM.PIN COLUMN-LABEL " P/Holder" FORMAT ">>>>>>>>>9":U
            COLUMN-FONT 4
      (IF INDEX("MF", PERSONS.Gender) > 0 THEN (PERSONS.Family + ", " + PERSONS.FirstName) ELSE PERSONS.FirstName) COLUMN-LABEL " Policy Holder Name" FORMAT "X(70)":U
            COLUMN-FONT 4
  ENABLE
      ims.POLCOM.PIN
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 116.2 BY 6.43
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .71.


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
     ims.MRKCAMP.CampCode AT ROW 1.14 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Campaign Code" FORMAT "X(8)"
          VIEW-AS FILL-IN 
          SIZE 21 BY 1
          BGCOLOR 15 FGCOLOR 4 
     ims.MRKCAMP.CampDesc AT ROW 2.19 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Description" FORMAT "X(60)"
          VIEW-AS FILL-IN 
          SIZE 70 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.MRKCAMP.StatusCode AT ROW 2.67 COL 97 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Scheduled", "1":U,
"Running", "2":U,
"Finished", "3":U
          SIZE 15.2 BY 2.57
          FGCOLOR 1 FONT 4
     ims.MRKCAMP.StartedOn AT ROW 3.24 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.MRKCAMP.Duration AT ROW 4.29 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Duration /Days"
          VIEW-AS FILL-IN 
          SIZE 7 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.MRKCAMP.EstimatedCost AT ROW 4.29 COL 70.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Estimated Cost/USD" FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.MRKCAMP.EndedDate AT ROW 5.33 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.MRKCAMP.CampNotes AT ROW 7.19 COL 4.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 109.4 BY 4
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 18.1 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.1 COL 19 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.1 COL 54.4
     BN_Prev_Main AT ROW 18.1 COL 60
     BN_Next_Main AT ROW 18.1 COL 65.6
     BN_Last_Main AT ROW 18.1 COL 71.2
     B_HELP_MAIN AT ROW 18.1 COL 77.8 HELP
          "Help"
     RECT-1 AT ROW 17.76 COL 2.6
     RECT-97 AT ROW 2 COL 95
     RECT-98 AT ROW 6.67 COL 2.4
     " Status" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 1.67 COL 96.2
          FONT 4
     " Notes" VIEW-AS TEXT
          SIZE 6.8 BY .67 AT ROW 6.38 COL 3.8
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.2 BY 19.95
         FONT 8
         TITLE "Marketing Campaign":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.57 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.57 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.57 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.57 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.57 COL 95 HELP
          "Set Display Order"
     B_Reports AT ROW 1.57 COL 100.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 106.2 HELP
          "Help"
     Btn_Done AT ROW 1.57 COL 112.6 HELP
          "Exit this Process"
     CB_Show AT ROW 1.71 COL 33 COLON-ALIGNED HELP
          "Select Campaign Status"
     MAIN-BRW AT ROW 3.48 COL 2.6 HELP
          "Marketing Campaign List"
     POL-BRW AT ROW 12.33 COL 2.6 HELP
          "Related Policies"
     ORDER-FILL AT ROW 2.05 COL 77.6 COLON-ALIGNED NO-LABEL
     cProduct AT ROW 19.05 COL 12 COLON-ALIGNED
     LC_Status AT ROW 19.76 COL 12 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.29 COL 2.4
     " Marketing Campaigns" VIEW-AS TEXT
          SIZE 30.8 BY 1 AT ROW 1.71 COL 56
          FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.2 BY 19.95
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
         TITLE              = "Marketing Campaigns"
         COLUMN             = 6.6
         ROW                = 4.19
         HEIGHT             = 19.95
         WIDTH              = 123.2
         MAX-HEIGHT         = 19.95
         MAX-WIDTH          = 123.2
         VIRTUAL-HEIGHT     = 19.95
         VIRTUAL-WIDTH      = 123.2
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
/* BROWSE-TAB MAIN-BRW CB_Show MAIN-FRAME */
/* BROWSE-TAB POL-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "MRKCAMP-MAIN".

/* SETTINGS FOR FILL-IN cProduct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cProduct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Status:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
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

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "MRKCAMP-FORM".

/* SETTINGS FOR FILL-IN ims.MRKCAMP.CampCode IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN ims.MRKCAMP.CampDesc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR EDITOR ims.MRKCAMP.CampNotes IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.MRKCAMP.Duration IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ims.MRKCAMP.EndedDate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.MRKCAMP.EstimatedCost IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-97 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.MRKCAMP.StartedOn IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET ims.MRKCAMP.StatusCode IN FRAME MAIN-UPDATE-FRAME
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
     _TblList          = "ims.MRKCAMP"
     _Options          = "NO-LOCK"
     _Where[1]         = "MRKCAMP.StatusCode >= cFromStatus
 AND MRKCAMP.StatusCode <= cToStatus"
     _FldNameList[1]   > ims.MRKCAMP.CampCode
"CampCode" " C  o  d  e" "X(12)" "character" ? ? 4 ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.MRKCAMP.CampDesc
"CampDesc" " Marketing Campaign Description" "X(58)" "character" ? ? 4 ? ? ? no ? no no "58.6" yes no no "U" "" ""
     _FldNameList[3]   > ims.MRKCAMP.StartedOn
"StartedOn" " Date Started" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.MRKCAMP.Duration
"Duration" " # Days" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"ENTRY(INTEGER(MRKCAMP.StatusCode) + 1, "",Scheduled,Running,Finished"")" " S t a t u s" "X(16)" ? ? 12 4 ? ? ? no ? no no ? yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE POL-BRW
/* Query rebuild information for BROWSE POL-BRW
     _TblList          = "ims.MRKDET,ims.POLCOM WHERE ims.MRKDET ...,ims.PERSONS WHERE ims.POLCOM ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "MRKDET.CampCode = MRKCAMP.CampCode"
     _JoinCode[2]      = "POLCOM.Rec_Type = MRKDET.Rec_Type
  AND POLCOM.Product = MRKDET.Product
  AND POLCOM.Policy_No = MRKDET.Policy_No"
     _JoinCode[3]      = "PERSONS.PIN = POLCOM.PIN"
     _FldNameList[1]   > "_<CALC>"
"(IF MRKDET.Rec_Type = ""0"" THEN ""Proposal"" ELSE ""Policy"")" " T y p e" "X(13)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"TRIM(MRKDET.Product) + ""/"" + TRIM(STRING(MRKDET.Policy_No))" " Reference" "X(15)" ? ? ? ? ? ? ? no ? no no "14.4" yes no no "U" "" ""
     _FldNameList[3]   > ims.POLCOM.PIN
"POLCOM.PIN" " P/Holder" ">>>>>>>>>9" "integer" ? ? 4 ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF INDEX(""MF"", PERSONS.Gender) > 0 THEN (PERSONS.Family + "", "" + PERSONS.FirstName) ELSE PERSONS.FirstName)" " Policy Holder Name" "X(70)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE POL-BRW */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Marketing Campaign */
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
   
IF cToStatus <> "1" THEN DO:
      MESSAGE "In Order to ADD a New Campaign, you need to Select" SKIP
              "the SCHEDULED Marketing Campaigns VIEW First." SKIP(1)
               SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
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
   RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.MRKCAMP.CampCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.MRKCAMP.CampCode MAIN-WIN
ON ENTRY OF ims.MRKCAMP.CampCode IN FRAME MAIN-UPDATE-FRAME /* Campaign Code */
DO:
   RUN SetStatus.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.MRKCAMP.CampCode MAIN-WIN
ON LEAVE OF ims.MRKCAMP.CampCode IN FRAME MAIN-UPDATE-FRAME /* Campaign Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.CampCode = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   {incl\NotEmpty.i}   
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ims.MRKCAMP.CampDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.MRKCAMP.CampDesc MAIN-WIN
ON ENTRY OF ims.MRKCAMP.CampDesc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   RUN SetStatus.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.MRKCAMP.CampDesc MAIN-WIN
ON LEAVE OF ims.MRKCAMP.CampDesc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
  {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CB_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Show MAIN-WIN
ON VALUE-CHANGED OF CB_Show IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN CB_Show
          LC_Work = SUBSTR(CB_Show:SCREEN-VALUE,1,1).
   IF LC_Work = "0" THEN DO:
      ASSIGN cFromStatus = "1"
             cToStatus = "3".
   END.
   ELSE DO:
      ASSIGN cFromStatus = LC_Work
             cToStatus = LC_Work.
   END.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.MRKCAMP.Duration
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.MRKCAMP.Duration MAIN-WIN
ON LEAVE OF ims.MRKCAMP.Duration IN FRAME MAIN-UPDATE-FRAME /* Duration /Days */
DO:
   ASSIGN MRKCAMP.Duration.
   IF MRKCAMP.Duration <= 0 THEN DO:
      MESSAGE "Invalid Duration Nbr of Days!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN SetStatus.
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
ON CTRL-P OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN util\BrwSend.w (SELF).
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
   HIDE LC_Status cProduct IN FRAME MAIN-FRAME.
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
   IF AVAILABLE MRKCAMP THEN DO:
      B_Reports:SENSITIVE = (ENTRY(1,B_Reports:PRIVATE-DATA) = "1").
      OPEN QUERY POL-BRW
             FOR EACH MRKDET WHERE MRKDET.CampCode = MRKCAMP.CampCode NO-LOCK,
                 EACH POLCOM WHERE POLCOM.Rec_Type = MRKDET.Rec_Type
                               AND POLCOM.Product = MRKDET.Product
                               AND POLCOM.Policy_No = MRKDET.Policy_No NO-LOCK,
                 EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK.
   END.
   ELSE DO:
      CLOSE QUERY POL-BRW.
      B_Reports:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME POL-BRW
&Scoped-define SELF-NAME POL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-BRW MAIN-WIN
ON ENTRY OF POL-BRW IN FRAME MAIN-FRAME
DO:
   LC_Focus = "C".
   DISABLE B_Add B_Delete B_Edit B_Open WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-BRW MAIN-WIN
ON VALUE-CHANGED OF POL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE MRKDET THEN DO:
      RUN lib\GetFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT LC_Status).
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      ASSIGN cProduct = (IF AVAILABLE PRODUCT THEN PRODUCT.Prod_Desc ELSE "")
             B_Reports:SENSITIVE = (ENTRY(1,B_Reports:PRIVATE-DATA) = "1").
      DISPLAY LC_Status cProduct WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE LC_Status cProduct IN FRAME MAIN-FRAME.
      ASSIGN B_Reports:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.MRKCAMP.StartedOn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.MRKCAMP.StartedOn MAIN-WIN
ON LEAVE OF ims.MRKCAMP.StartedOn IN FRAME MAIN-UPDATE-FRAME /* Date Started */
DO:
   ASSIGN MRKCAMP.StartedOn NO-ERROR.
   IF MRKCAMP.StartedOn = ? OR
      ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Please Retry" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN SetStatus.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ims.MRKCAMP.StatusCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.MRKCAMP.StatusCode MAIN-WIN
ON VALUE-CHANGED OF ims.MRKCAMP.StatusCode IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN POLCOM.PIN:READ-ONLY IN BROWSE POL-BRW = yes
       MRKCAMP.CampCode:READ-ONLY IN BROWSE MAIN-BRW = yes.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files      */

{incl\void.msc}                  /* Branch SPECIAL Code */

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
  DISPLAY CB_Show ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done CB_Show 
         MAIN-BRW POL-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE ims.MRKCAMP THEN 
    DISPLAY ims.MRKCAMP.CampCode ims.MRKCAMP.CampDesc ims.MRKCAMP.StatusCode 
          ims.MRKCAMP.StartedOn ims.MRKCAMP.Duration ims.MRKCAMP.EstimatedCost 
          ims.MRKCAMP.EndedDate ims.MRKCAMP.CampNotes 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ims.MRKCAMP.CampCode ims.MRKCAMP.CampDesc ims.MRKCAMP.StatusCode 
         ims.MRKCAMP.StartedOn ims.MRKCAMP.Duration ims.MRKCAMP.EstimatedCost 
         ims.MRKCAMP.CampNotes B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintList MAIN-WIN 
PROCEDURE PrintList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE LC_Focus:
        WHEN "M" THEN DO:
             ASSIGN MAIN-BRW:PRIVATE-DATA = "HTML-AUTORUN" + "Marketing Campaigns" + chr(10) +
                                  "Defined as at: " +
                                  STRING(TODAY, "99/99/9999") + 
                                  " at: " + STRING(TIME, "HH:MM:SS") + chr(10).
             RUN util\BrwSend.w (MAIN-BRW:Handle).
         END.
        WHEN "C" THEN DO:
             ASSIGN POL-BRW:PRIVATE-DATA = "Marketing Campaign" + chr(10) +
                                  "Code: " + MRKCAMP.CampCode + " - " +
                                   REPLACE(MRKCAMP.CampDesc, ",", " ") + chr(10) +
                                   "Started on: " + STRING(MRKCAMP.StartedOn,"99/99/9999") + chr(10) +
                                   "Ended on: " + (IF MRKCAMP.EndedDate = ? THEN "" ELSE STRING(MRKCAMP.EndedDate,"99/99/9999")) + chr(10) +
                                   "Status: " + ENTRY(INTEGER(MRKCAMP.StatusCode) + 1, ",Scheduled,Running,Finished") + chr(10) + 
                                   "Related Business List" + chr(10).
             RUN util\BrwSend.w (POL-BRW:Handle).
         END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetStatus MAIN-WIN 
PROCEDURE SetStatus :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF MRKCAMP.StartedOn = ? THEN DO:
      MRKCAMP.StatusCode:ENABLE("Scheduled").
      MRKCAMP.StatusCode:DISABLE("Running").
      MRKCAMP.StatusCode:DISABLE("Finished").
      RETURN "".
   END.
   IF MRKCAMP.StartedOn >= TODAY THEN DO:
      ASSIGN MRKCAMP.StatusCode = "1"
             MRKCAMP.EndedDate = MRKCAMP.Started + MRKCAMP.Duration.
      DISPLAY MRKCAMP.EndedDate MRKCAMP.StatusCode WITH FRAME MAIN-UPDATE-FRAME.
      MRKCAMP.StatusCode:ENABLE("Scheduled").
      MRKCAMP.StatusCode:DISABLE("Running").
      MRKCAMP.StatusCode:DISABLE("Finished").
   END.
   ELSE DO:
      IF MRKCAMP.StartedOn < TODAY THEN DO:
         IF MRKCAMP.Duration = 0 THEN DO:
            ASSIGN MRKCAMP.StatusCode = "2"
                   MRKCAMP.EndedDate = ?.
            DISPLAY MRKCAMP.StatusCode MRKCAMP.EndedDate WITH FRAME MAIN-UPDATE-FRAME.
            MRKCAMP.StatusCode:DISABLE("Scheduled").
            MRKCAMP.StatusCode:ENABLE("Running").
            MRKCAMP.StatusCode:ENABLE("Finished").
         END.
         ELSE DO:
            MRKCAMP.EndedDate = MRKCAMP.Started + MRKCAMP.Duration.
            DISPLAY MRKCAMP.EndedDate.
            IF MRKCAMP.EndedDate < TODAY THEN DO:
               MRKCAMP.StatusCode = "3".
               DISPLAY MRKCAMP.StatusCode WITH FRAME MAIN-UPDATE-FRAME.
               MRKCAMP.StatusCode:DISABLE("Scheduled").
               MRKCAMP.StatusCode:DISABLE("Running").
               MRKCAMP.StatusCode:ENABLE("Finished").
            END.
            ELSE DO:
               MRKCAMP.StatusCode = "2".
               DISPLAY MRKCAMP.StatusCode WITH FRAME MAIN-UPDATE-FRAME.
               MRKCAMP.StatusCode:DISABLE("Scheduled").
               MRKCAMP.StatusCode:ENABLE("Running").
               MRKCAMP.StatusCode:DISABLE("Finished").
            END.
         END.
      END.
   END.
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

