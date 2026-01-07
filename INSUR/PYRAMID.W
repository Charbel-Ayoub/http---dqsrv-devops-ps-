&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\Pyramid.w
      PURPOSE:  Commission Pyramid
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  July 12, 1996.

============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           PYRAMID

&SCOPED-DEFINE MAIN-TABLE       PYRAMID
&SCOPED-DEFINE MAIN-KEY         PYRAMID.Pyr_ID
&SCOPED-DEFINE MAIN-LOG         PYRAMID.Pyr_ID
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     Previous_Pct[1] Previous_Pct[2] Previous_Pct[3] Previous_Pct[4]
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Pyramid ID: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PYRAMID.Pyr_Name
&SCOPED-DEFINE MANDATORY        Effective Pyr_Name Agt_Type

/* DQ-CHANGE -  DELETE THE NEXT LINE IF YOUR PROGRAM MAINTAINS ONE TABLE ONLY */

&SCOPED-DEFINE CHILD-TABLE      PYRCATEG

&IF DEFINED(CHILD-TABLE) &THEN
    &SCOPED-DEFINE SUB-MODULE       PYRCATEG
    &SCOPED-DEFINE CHILD-RELKEY     PYRCATEG.Pyr_ID
    &SCOPED-DEFINE CHILD-KEY        PYRCATEG.Agt_Type
    &SCOPED-DEFINE CHILD-LOG        PYRCATEG.Pyr_ID + "-" + PYRCATEG.Agt_Type
    &SCOPED-DEFINE CHILD-WHERE      WHERE PYRCATEG.Pyr_ID = PYRAMID.Pyr_ID NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "Agent Type" AND  CODES.Code = PYRCATEG.Agt_Type
    &SCOPED-DEFINE CHILD-WHERE-DEL  WHERE PYRCATEG.Pyr_ID = PYRAMID.Pyr_ID
    &SCOPED-DEFINE CHILD-BY-1       
    &SCOPED-DEFINE CHILD-BY-2       
    &SCOPED-DEFINE CHILD-ADD-ONE    False
    &SCOPED-DEFINE CHILD-DISPLAY    LC_Type
    &SCOPED-DEFINE CKL              {&CHILD-KEY}
    &SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
    &SCOPED-DEFINE M-DESC           "Pyramid: " + {&MAIN-KEY}
    &SCOPED-DEFINE C-del-MSG        "Pyramid ID: " + {&MAIN-KEY} SKIP ~
                                    "Category : " + {&CHILD-KEY}
    &SCOPED-DEFINE CASCADE-DEL      True
    &SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no
    &SCOPED-DEFINE C-NXT-P          PYRCATEG.Com_Pct
&ENDIF

/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled */
       LC_ORDLST_MAIN        = "Pyramid ID,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "Agent Categ.,1".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LI_PCT AS INT EXTENT 4.
DEF VAR LD_EFDAT AS DATE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PYRCATEG CODES PYRAMID

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW CODES.Eng_Full PYRCATEG.Com_Pct 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH PYRCATEG ~
      WHERE PYRCATEG.Pyr_ID = PYRAMID.Pyr_ID NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name =  NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW PYRCATEG CODES
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW PYRCATEG


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PYRAMID.Pyr_ID PYRAMID.Pyr_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PYRAMID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PYRAMID
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PYRAMID


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PYRCATEG.Agt_Type PYRCATEG.Com_Pct 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Agt_Type ~{&FP2}Agt_Type ~{&FP3}~
 ~{&FP1}Com_Pct ~{&FP2}Com_Pct ~{&FP3}
&Scoped-define ENABLED-TABLES PYRCATEG
&Scoped-define FIRST-ENABLED-TABLE PYRCATEG
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS PYRAMID.Pyr_ID PYRAMID.Pyr_Name ~
PYRCATEG.Agt_Type PYRCATEG.Com_Pct 
&Scoped-Define DISPLAYED-OBJECTS LC_Type 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 PYRAMID.Override_Pct[1] PYRAMID.Override_Pct[2] ~
PYRAMID.Override_Pct[3] PYRAMID.Override_Pct[4] PYRAMID.Effective ~
ORDER-FILL 
&Scoped-define List-2 PYRAMID.Pyr_Name PYRAMID.Effective ~
PYRAMID.Override_Pct[1] PYRAMID.Override_Pct[2] PYRAMID.Override_Pct[3] ~
PYRAMID.Override_Pct[4] 
&Scoped-define List-3 PYRCATEG.Com_Pct 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_First_Child 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Type AS CHARACTER FORMAT "X(30)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 49.6 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.6 BY 1.86.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.6 BY 2.67.

DEFINE BUTTON Bn_Structure 
     LABEL "Structure":L 
     SIZE 18.2 BY 1.24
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

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN 
     SIZE 18.2 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.8 BY 1.86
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

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 84.2 BY 1.95.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.8 BY 4.95.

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
DEFINE QUERY CHILD-BRW FOR 
      PYRCATEG, 
      CODES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      PYRAMID SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      CODES.Eng_Full COLUMN-LABEL "Agent Category" FORMAT "X(26)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      PYRCATEG.Com_Pct COLUMN-LABEL "% Comiss."
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 43.2 BY 7.91
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PYRAMID.Pyr_ID COLUMN-FGCOLOR 4
      PYRAMID.Pyr_Name COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 57.2 BY 13
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHILD-UPDATE-FRAME
     PYRAMID.Pyr_ID AT ROW 1.38 COL 15 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     PYRAMID.Pyr_Name AT ROW 1.38 COL 32.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 69.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     PYRCATEG.Agt_Type AT ROW 3.05 COL 15 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_Type AT ROW 3.05 COL 32.2 COLON-ALIGNED NO-LABEL
     PYRCATEG.Com_Pct AT ROW 6 COL 52 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_CHILD AT ROW 8.86 COL 5 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 8.86 COL 22.2 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 8.86 COL 71.2
     BN_Prev_Child AT ROW 8.86 COL 76.8
     BN_Next_Child AT ROW 8.86 COL 82.4
     BN_Last_Child AT ROW 8.86 COL 88
     B_HELP_CHILD AT ROW 8.86 COL 96.2 HELP
          "Help"
     RECT-4 AT ROW 5.24 COL 37.2
     RECT-2 AT ROW 8.62 COL 3.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 4.26
         SIZE 104.8 BY 11.35
         FONT 8.

DEFINE FRAME MAIN-UPDATE-FRAME
     PYRAMID.Pyr_ID AT ROW 1.24 COL 16.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 17.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     PYRAMID.Pyr_Name AT ROW 2.48 COL 16.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 67.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PYRAMID.Effective AT ROW 3.71 COL 16.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PYRAMID.Override_Pct[1] AT ROW 8.24 COL 24 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PYRAMID.Override_Pct[2] AT ROW 8.24 COL 37 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PYRAMID.Override_Pct[3] AT ROW 8.24 COL 52.4 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PYRAMID.Override_Pct[4] AT ROW 8.24 COL 67.4 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PYRAMID.Previous_Pct[1] AT ROW 9.71 COL 24 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     PYRAMID.Previous_Pct[2] AT ROW 9.71 COL 37 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     PYRAMID.Previous_Pct[3] AT ROW 9.71 COL 52.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     PYRAMID.Previous_Pct[4] AT ROW 9.71 COL 67.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     B_OK_MAIN AT ROW 12.57 COL 4.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 12.57 COL 19.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 12.57 COL 56.8
     BN_Prev_Main AT ROW 12.57 COL 62.4
     BN_Next_Main AT ROW 12.57 COL 68
     BN_Last_Main AT ROW 12.57 COL 73.6
     B_HELP_MAIN AT ROW 12.57 COL 80.2 HELP
          "Help"
     RECT-5 AT ROW 6.38 COL 3.6
     "Unit Head" VIEW-AS TEXT
          SIZE 11.2 BY .76 AT ROW 7.14 COL 26
     "Consultant" VIEW-AS TEXT
          SIZE 13.2 BY .76 AT ROW 7.14 COL 39
     "Salesman" VIEW-AS TEXT
          SIZE 11.2 BY .76 AT ROW 7.14 COL 54.4
     "Trainee" VIEW-AS TEXT
          SIZE 9.8 BY .76 AT ROW 7.14 COL 69.4
     "Override Pct:" VIEW-AS TEXT
          SIZE 15.2 BY .76 AT ROW 8.57 COL 9.6
     "Previous Pct:" VIEW-AS TEXT
          SIZE 15.2 BY .76 AT ROW 9.91 COL 9.2
     RECT-1 AT ROW 12.33 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 10.4 ROW 1.86
         SIZE 90.4 BY 15.02
         FONT 8
         TITLE "Pyramid":L.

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
         AT COL 23.4 ROW 3.79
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
     B_ORDER AT ROW 1.52 COL 82.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 88 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 93.6 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 99.2 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.48 COL 3 HELP
          "Select Pyramid"
     CHILD-BRW AT ROW 3.48 COL 62.8 HELP
          "Select Button"
     PYRAMID.Override_Pct[1] AT ROW 11.95 COL 87 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     PYRAMID.Override_Pct[2] AT ROW 13.19 COL 87 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     PYRAMID.Override_Pct[3] AT ROW 14.43 COL 87 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     PYRAMID.Override_Pct[4] AT ROW 15.67 COL 87 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     PYRAMID.Effective AT ROW 16.76 COL 87 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 15.2 BY 1.05
          BGCOLOR 15 FGCOLOR 9 FONT 8
     Bn_Structure AT ROW 16.81 COL 3 HELP
          "Display Pyramid Structure"
     ORDER-FILL AT ROW 16.86 COL 39.8 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     "Unit Head:" VIEW-AS TEXT
          SIZE 11 BY 1.05 AT ROW 11.95 COL 77.8
     "Consultant:" VIEW-AS TEXT
          SIZE 12.8 BY 1.05 AT ROW 13.19 COL 76
     "Salesman:" VIEW-AS TEXT
          SIZE 11.8 BY 1.05 AT ROW 14.43 COL 77
     "Trainee:" VIEW-AS TEXT
          SIZE 9.4 BY 1.05 AT ROW 15.67 COL 79.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 107.41 BY 17.18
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
         TITLE              = "Commission Pyramid"
         COLUMN             = 18
         ROW                = 4.91
         HEIGHT             = 17.33
         WIDTH              = 107.6
         MAX-HEIGHT         = 17.33
         MAX-WIDTH          = 107.6
         VIRTUAL-HEIGHT     = 17.33
         VIRTUAL-WIDTH      = 107.6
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "COBRISK-FORM".

/* SETTINGS FOR FILL-IN PYRCATEG.Com_Pct IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN LC_Type IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PYRAMID.Pyr_ID IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PYRAMID.Pyr_Name IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PYRAMID-MAIN".

/* SETTINGS FOR FILL-IN PYRAMID.Effective IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PYRAMID.Override_Pct[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PYRAMID.Override_Pct[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PYRAMID.Override_Pct[3] IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PYRAMID.Override_Pct[4] IN FRAME MAIN-FRAME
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
                "PYRAMID-FORM".

/* SETTINGS FOR FILL-IN PYRAMID.Effective IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PYRAMID.Override_Pct[1] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PYRAMID.Override_Pct[2] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PYRAMID.Override_Pct[3] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PYRAMID.Override_Pct[4] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PYRAMID.Previous_Pct[1] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PYRAMID.Previous_Pct[2] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PYRAMID.Previous_Pct[3] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PYRAMID.Previous_Pct[4] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PYRAMID.Pyr_Name IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-UPDATE-FRAME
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.PYRCATEG,ims.CODES WHERE ims.PYRCATEG ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "PYRCATEG.Pyr_ID = PYRAMID.Pyr_ID"
     _JoinCode[2]      = "CODES.Tbl_Name = "
     _FldNameList[1]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Agent Category" "X(26)" "character" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.PYRCATEG.Com_Pct
"PYRCATEG.Com_Pct" "% Comiss." ? "integer" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PYRAMID"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.PYRAMID.Pyr_ID
"PYRAMID.Pyr_ID" ? ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.PYRAMID.Pyr_Name
"PYRAMID.Pyr_Name" ? ? "character" ? ? 4 ? ? ? no ?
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

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME CHILD-UPDATE-FRAME
DO:
   RUN CHILD-AFTER-MOVE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Pyramid */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PYRCATEG.Agt_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PYRCATEG.Agt_Type MAIN-WIN
ON HELP OF PYRCATEG.Agt_Type IN FRAME CHILD-UPDATE-FRAME /* Type */
DO:
  {incl/fldhelp.i "help\Codes.w('Agent Type',False,INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PYRCATEG.Agt_Type MAIN-WIN
ON LEAVE OF PYRCATEG.Agt_Type IN FRAME CHILD-UPDATE-FRAME /* Type */
DO:
  &SCOPED-DEFINE CHILD-UNIQUE CHILD-BUFFER.Pyr_ID = PYRAMID.Pyr_ID AND ~
                              CHILD-BUFFER.Agt_Type = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-CUniq.i}
   {incl\NotEmpty.i}   
  &UNDEFINE CHILD-UNIQUE
   Assign PYRCATEG.Agt_Type = CAPS({&SELF-NAME}:SCREEN-VALUE)
          {&SELF-NAME}:SCREEN-VALUE = PYRCATEG.Agt_Type.
   .
   IF LOOKUP(PYRCATEG.Agt_Type, "M,S") > 0 THEN
      {incl\MsgRNA.i "PK0001"}
   RUN lib\GetFull.p ("Agent Type", PYRCATEG.Agt_Type, GC_Language, no, OUTPUT LC_Type).
   IF RETURN-VALUE = "" THEN DO:
      DISPLAY LC_Type
         WITH FRAME CHILD-UPDATE-FRAME.
   END.
   ELSE DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_First_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Child MAIN-WIN
ON CHOOSE OF BN_First_Child IN FRAME CHILD-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Child MAIN-WIN
ON CHOOSE OF BN_Last_Child IN FRAME CHILD-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Child MAIN-WIN
ON CHOOSE OF BN_Next_Child IN FRAME CHILD-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Child MAIN-WIN
ON CHOOSE OF BN_Prev_Child IN FRAME CHILD-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLC.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_CHILD MAIN-WIN
ON CHOOSE OF B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME /* Help */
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKC.i}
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


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
      {incl\TM-Del.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
    IF B_Add:SENSITIVE = yes THEN DO:
      {incl\TM-Add.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
    IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PYRAMID.Effective
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PYRAMID.Effective MAIN-WIN
ON LEAVE OF PYRAMID.Effective IN FRAME MAIN-UPDATE-FRAME /* Effective */
DO:
  IF {&SELF-NAME}:SCREEN-VALUE = "" THEN RETURN NO-APPLY.
  ASSIGN PYRAMID.Effective.
  IF PYRAMID.Effective < LD_EFDAT
      THEN {incl\MsgRna.i "PYR102"}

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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PYRAMID.Override_Pct[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PYRAMID.Override_Pct[1] MAIN-WIN
ON LEAVE OF PYRAMID.Override_Pct[1] IN FRAME MAIN-UPDATE-FRAME /* Override[1] */
DO:
   Assign PYRAMID.Override_Pct[1].
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PYRAMID.Override_Pct[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PYRAMID.Override_Pct[2] MAIN-WIN
ON LEAVE OF PYRAMID.Override_Pct[2] IN FRAME MAIN-UPDATE-FRAME /* Override[2] */
DO:
   Assign PYRAMID.Override_Pct[2].
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PYRAMID.Override_Pct[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PYRAMID.Override_Pct[3] MAIN-WIN
ON LEAVE OF PYRAMID.Override_Pct[3] IN FRAME MAIN-UPDATE-FRAME /* Override[3] */
DO:
   Assign PYRAMID.Override_Pct[3].
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PYRAMID.Override_Pct[4]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PYRAMID.Override_Pct[4] MAIN-WIN
ON LEAVE OF PYRAMID.Override_Pct[4] IN FRAME MAIN-UPDATE-FRAME /* Override[4] */
DO:
   Assign PYRAMID.Override_Pct[4].
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PYRAMID.Pyr_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PYRAMID.Pyr_ID MAIN-WIN
ON LEAVE OF PYRAMID.Pyr_ID IN FRAME MAIN-UPDATE-FRAME /* Pyramid ID */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.Pyr_ID = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   {incl\NotEmpty.i}   
  &UNDEFINE MAIN-UNIQUE
  ASSIGN PYRAMID.Pyr_ID = CAPS({&SELF-NAME}:SCREEN-VALUE)
         {&SELF-NAME}:SCREEN-VALUE = PYRAMID.Pyr_ID.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files      */

{insur\Pyramid.msc}                 /* PYRAMID SPECIAL Code */
{insur\PyrCateg.csc}                /* PYRCATEG SPECIAL Code */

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
  DISPLAY ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PYRAMID THEN 
    DISPLAY PYRAMID.Override_Pct[1] PYRAMID.Override_Pct[2] 
          PYRAMID.Override_Pct[3] PYRAMID.Override_Pct[4] PYRAMID.Effective 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW CHILD-BRW Bn_Structure 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE PYRAMID THEN 
    DISPLAY PYRAMID.Pyr_ID PYRAMID.Pyr_Name PYRAMID.Effective 
          PYRAMID.Override_Pct[1] PYRAMID.Override_Pct[2] 
          PYRAMID.Override_Pct[3] PYRAMID.Override_Pct[4] 
          PYRAMID.Previous_Pct[1] PYRAMID.Previous_Pct[2] 
          PYRAMID.Previous_Pct[3] PYRAMID.Previous_Pct[4] 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PYRAMID.Pyr_ID PYRAMID.Pyr_Name PYRAMID.Effective 
         PYRAMID.Override_Pct[1] PYRAMID.Override_Pct[2] 
         PYRAMID.Override_Pct[3] PYRAMID.Override_Pct[4] B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  DISPLAY LC_Type 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PYRAMID THEN 
    DISPLAY PYRAMID.Pyr_ID PYRAMID.Pyr_Name 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PYRCATEG THEN 
    DISPLAY PYRCATEG.Agt_Type PYRCATEG.Com_Pct 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PYRCATEG.Agt_Type PYRCATEG.Com_Pct B_OK_CHILD B_Cancel_CHILD 
         BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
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
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i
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


