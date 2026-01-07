&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  insur\clofbus.w
  Description:  Insurance Class of Business and
                their Risk Categories
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  July 25, 1996
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           CLOFBUS
&SCOPED-DEFINE SUB-MODULE       COBRISK
&SCOPED-DEFINE MAIN-TABLE       CLOFBUS
&SCOPED-DEFINE MAIN-KEY         CLOFBUS.Class_Code
&SCOPED-DEFINE MAIN-LOG         CLOFBUS.Class_Code
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
/* &SCOPED-DEFINE BUTTONS-2         */
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           CLOFBUS.Class_Desc
&SCOPED-DEFINE M-DEL-MSG        "Class of Business: " + {&MAIN-KEY} SKIP(1) ~
      "Note: All of its Related Records will be Deleted too!" SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          CLOFBUS.Class_Desc

&SCOPED-DEFINE CHILD-TABLE      COBRISK
&SCOPED-DEFINE CHILD-RELKEY     COBRISK.Class_Code
&SCOPED-DEFINE CHILD-KEY        COBRISK.Risk_No
&SCOPED-DEFINE CHILD-LOG        COBRISK.Class_Code + "-" + STRING(COBRISK.Risk_No,">>>9")
&SCOPED-DEFINE CHILD-WHERE      WHERE COBRISK.Class_Code = CLOFBUS.Class_Code
&SCOPED-DEFINE CHILD-By-1       
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    FALSE
/* &SCOPED-DEFINE BUTTONS-3        */
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY} 
&SCOPED-DEFINE C-DEL-MSG        "Class:"  {&MAIN-KEY} "-" CLOFBUS.Class_Desc SKIP(1)~
                                "Risk No: " + string({&CHILD-KEY},">>>9") SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          COBRISK.Risk_Name
&SCOPED-DEFINE CHILD-DISPLAY    CLOFBUS.Class_Desc
&SCOPED-DEFINE MANDATORY-LIST   Class_Code Class_Desc Risk_No Risk_Name

/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = "Risk No,1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_Class AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COBRISK PRODTMPL PRODUCT COVERAGE CLOFBUS

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW COBRISK.Risk_No COBRISK.Risk_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH COBRISK ~
      WHERE COBRISK.Class_Code = CLOFBUS.Class_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW COBRISK
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW COBRISK


/* Definitions for BROWSE COVERAGE-BRW                                  */
&Scoped-define FIELDS-IN-QUERY-COVERAGE-BRW PRODTMPL.Cover ~
COVERAGE.Eng_Desc PRODTMPL.Product PRODTMPL.Str_No PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVERAGE-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-COVERAGE-BRW
&Scoped-define OPEN-QUERY-COVERAGE-BRW OPEN QUERY COVERAGE-BRW FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Class_Code = LC_Class ~
 AND PRODTMPL.RecStatus = yes  NO-LOCK, ~
      EACH PRODUCT OF PRODTMPL NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVERAGE-BRW PRODTMPL PRODUCT COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVERAGE-BRW PRODTMPL


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CLOFBUS.Class_Code ~
CLOFBUS.Class_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CLOFBUS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CLOFBUS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CLOFBUS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS COBRISK.Risk_No COBRISK.Risk_Name ~
COBRISK.Risk_Notes 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Risk_No ~{&FP2}Risk_No ~{&FP3}~
 ~{&FP1}Risk_Name ~{&FP2}Risk_Name ~{&FP3}
&Scoped-define ENABLED-TABLES COBRISK
&Scoped-define FIRST-ENABLED-TABLE COBRISK
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS CLOFBUS.Class_Code CLOFBUS.Class_Desc ~
COBRISK.Risk_No COBRISK.Risk_Name COBRISK.Risk_Notes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CLOFBUS.Class_Type CLOFBUS.EQRisks ORDER-FILL 
&Scoped-define List-2 CLOFBUS.Class_Desc CLOFBUS.Class_Type CLOFBUS.EQRisks 
&Scoped-define List-3 COBRISK.Risk_Name COBRISK.Risk_Notes 
&Scoped-define List-6 CLOFBUS.Class_Type CLOFBUS.EQRisks 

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

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 92.4 BY 1.86.

DEFINE BUTTON Bn_Reindex 
     LABEL "Reindex":L 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_CheckRI 
     LABEL "Check R/I Path" 
     SIZE 23 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON Btn_RICessions 
     LABEL "R/I Cessions" 
     SIZE 16.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_CopyFrom 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Copy Risks From...":L 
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

DEFINE BUTTON B_FindRisk 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U
     LABEL "Find Risk Category":L 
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
      VIEW-AS TEXT 
     SIZE 5 BY 1.05
     FGCOLOR 8  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.4 BY 1.86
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
     SIZE 74 BY 1.81.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.2 BY 4.38.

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
      COBRISK SCROLLING.

DEFINE QUERY COVERAGE-BRW FOR 
      PRODTMPL, 
      PRODUCT, 
      COVERAGE SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CLOFBUS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      COBRISK.Risk_No COLUMN-LABEL "Risk #" FORMAT ">>>>9" COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 8
      COBRISK.Risk_Name COLUMN-LABEL "Description" FORMAT "X(48)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 60.4 BY 11.29
         BGCOLOR 8 FGCOLOR 1 FONT 8.

DEFINE BROWSE COVERAGE-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVERAGE-BRW MAIN-WIN _STRUCTURED
  QUERY COVERAGE-BRW NO-LOCK DISPLAY
      PRODTMPL.Cover COLUMN-LABEL "C o v e r" FORMAT "X(6)"
      COVERAGE.Eng_Desc COLUMN-LABEL "Cover Description" FORMAT "X(45)"
            COLUMN-FONT 4
      PRODTMPL.Product COLUMN-LABEL "Prod" FORMAT "X(6)" COLUMN-FGCOLOR 1
      PRODTMPL.Str_No COLUMN-FGCOLOR 1
      PRODUCT.Prod_Desc COLUMN-LABEL "Product Description" COLUMN-FGCOLOR 1 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 113.2 BY 6.14
         BGCOLOR 15 FGCOLOR 4 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CLOFBUS.Class_Code COLUMN-FGCOLOR 4
      CLOFBUS.Class_Desc COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 51.6 BY 10.38
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHILD-UPDATE-FRAME
     CLOFBUS.Class_Code AT ROW 1.38 COL 14.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Class"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CLOFBUS.Class_Desc AT ROW 1.38 COL 25.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 68 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     COBRISK.Risk_No AT ROW 3.14 COL 14.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     COBRISK.Risk_Name AT ROW 4.38 COL 9.2 DEBLANK  AUTO-RETURN 
          LABEL "Name" FORMAT "X(70)"
          VIEW-AS FILL-IN 
          SIZE 78.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     COBRISK.Risk_Notes AT ROW 5.57 COL 16.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 78.6 BY 3.48
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_CHILD AT ROW 20.67 COL 3 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 20.67 COL 18.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 20.67 COL 61.2
     BN_Prev_Child AT ROW 20.67 COL 66.8
     BN_Next_Child AT ROW 20.67 COL 72.4
     BN_Last_Child AT ROW 20.67 COL 78
     B_HELP_CHILD AT ROW 20.67 COL 86 HELP
          "Help"
     RECT-2 AT ROW 20.38 COL 1.6
     "Notes:" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 5.57 COL 9.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116 BY 22.52
         FONT 8
         TITLE "Risk Category":L.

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

DEFINE FRAME MAIN-UPDATE-FRAME
     CLOFBUS.Class_Code AT ROW 1.38 COL 17.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CLOFBUS.Class_Desc AT ROW 2.62 COL 17.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 57.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CLOFBUS.Class_Type AT ROW 4.86 COL 21.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standard", "",
"Life", "L":U,
"Accident", "A":U,
"Health", "H":U
          SIZE 14.4 BY 3.43
          FGCOLOR 1 FONT 4
     CLOFBUS.EQRisks AT ROW 8.91 COL 19.4
          VIEW-AS TOGGLE-BOX
          SIZE 30.6 BY .86
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 20.76 COL 3.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 20.76 COL 19.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 20.76 COL 44.6
     BN_Prev_Main AT ROW 20.76 COL 50.2
     BN_Next_Main AT ROW 20.76 COL 55.8
     BN_Last_Main AT ROW 20.76 COL 61.4
     B_HELP_MAIN AT ROW 20.76 COL 68 HELP
          "Help"
     " Type of Business" VIEW-AS TEXT
          SIZE 17.8 BY .62 AT ROW 3.91 COL 20.4
          FONT 4
     RECT-4 AT ROW 4.19 COL 19.4
     RECT-1 AT ROW 20.52 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116 BY 22.52
         FONT 8
         TITLE "Class of Business":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 8.8 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 14.4 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20 HELP
          "Delete Selected Record"
     B_CopyFrom AT ROW 1.52 COL 26 HELP
          "Copy Risk Categories from another Class"
     B_FindRisk AT ROW 1.52 COL 32 HELP
          "Find Risk Category"
     B_ORDER AT ROW 1.52 COL 92 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 97.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 103.2 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 108.8 HELP
          "Exit this Process"
     Bn_Reindex AT ROW 3.19 COL 24.6 HELP
          "Reindex Risk Categories"
     Btn_RICessions AT ROW 3.19 COL 37 HELP
          "Get Class R/I Cessions"
     Btn_CheckRI AT ROW 3.19 COL 92.4 HELP
          "Check Current Year's R/I Paths"
     MAIN-BRW AT ROW 4.52 COL 2.2 HELP
          "Select Class of Business"
     CHILD-BRW AT ROW 4.52 COL 55 HELP
          "Select Risk Category"
     COVERAGE-BRW AT ROW 15.95 COL 2.2 HELP
          "Products and Coverages under Class of Business"
     COBRISK.Risk_Word AT ROW 22.29 COL 2.2 NO-LABEL FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 113.2 BY 1.05
          BGCOLOR 0 FGCOLOR 14 FONT 4
     CLOFBUS.Class_Type AT ROW 22.48 COL 2.8 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Standard", "",
"Life", "L":U,
"Accident", "A":U,
"Health", "H":U
          SIZE 55.4 BY .62
          FGCOLOR 1 FONT 4
     CLOFBUS.EQRisks AT ROW 22.48 COL 83.8
          VIEW-AS TOGGLE-BOX
          SIZE 30.4 BY .62
          FGCOLOR 1 FONT 4
     ORDER-FILL AT ROW 1.62 COL 83.6 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.24 COL 2.2
     "COB Coverages and where used (Products)" VIEW-AS TEXT
          SIZE 49 BY .71 AT ROW 15.05 COL 2.4
     "COB Defined Risks" VIEW-AS TEXT
          SIZE 21.2 BY .71 AT ROW 3.71 COL 55
     "Class of Business" VIEW-AS TEXT
          SIZE 20.2 BY .81 AT ROW 3.62 COL 2.4
          FGCOLOR 0 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116 BY 22.52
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
         TITLE              = "Insurance Class of Business"
         COLUMN             = 9
         ROW                = 2.62
         HEIGHT             = 22.52
         WIDTH              = 116
         MAX-HEIGHT         = 22.52
         MAX-WIDTH          = 116
         VIRTUAL-HEIGHT     = 22.52
         VIRTUAL-WIDTH      = 116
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

/* SETTINGS FOR FILL-IN CLOFBUS.Class_Code IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CLOFBUS.Class_Desc IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN COBRISK.Risk_Name IN FRAME CHILD-UPDATE-FRAME
   ALIGN-L 3 EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR EDITOR COBRISK.Risk_Notes IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_CheckRI MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB COVERAGE-BRW CHILD-BRW MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Reindex IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_CopyFrom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_FindRisk IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CLOFBUS-MAIN".

/* SETTINGS FOR RADIO-SET CLOFBUS.Class_Type IN FRAME MAIN-FRAME
   1 6                                                                  */
/* SETTINGS FOR TOGGLE-BOX CLOFBUS.EQRisks IN FRAME MAIN-FRAME
   1 6                                                                  */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN COBRISK.Risk_Word IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L EXP-LABEL EXP-FORMAT                    */
ASSIGN 
       COBRISK.Risk_Word:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
                "CLOFBUS-FORM".

/* SETTINGS FOR FILL-IN CLOFBUS.Class_Desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET CLOFBUS.Class_Type IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX CLOFBUS.EQRisks IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-UPDATE-FRAME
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
     _TblList          = "ims.COBRISK"
     _Options          = "NO-LOCK"
     _Where[1]         = "COBRISK.Class_Code = CLOFBUS.Class_Code"
     _FldNameList[1]   > ims.COBRISK.Risk_No
"COBRISK.Risk_No" "Risk #" ">>>>9" "integer" 8 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.COBRISK.Risk_Name
"COBRISK.Risk_Name" "Description" "X(48)" "character" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVERAGE-BRW
/* Query rebuild information for BROWSE COVERAGE-BRW
     _TblList          = "ims.PRODTMPL,ims.PRODUCT OF ims.PRODTMPL,ims.COVERAGE OF ims.PRODTMPL"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,"
     _Where[1]         = "PRODTMPL.Class_Code = LC_Class
 AND PRODTMPL.RecStatus = yes "
     _FldNameList[1]   > ims.PRODTMPL.Cover
"PRODTMPL.Cover" "C o v e r" "X(6)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Cover Description" "X(45)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.PRODTMPL.Product
"PRODTMPL.Product" "Prod" "X(6)" "character" ? 1 ? ? ? ? no ?
     _FldNameList[4]   > ims.PRODTMPL.Str_No
"PRODTMPL.Str_No" ? ? "integer" ? 1 ? ? ? ? no ?
     _FldNameList[5]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Product Description" ? "character" ? 1 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE COVERAGE-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CLOFBUS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.CLOFBUS.Class_Code
"CLOFBUS.Class_Code" ? ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.CLOFBUS.Class_Desc
"CLOFBUS.Class_Desc" ? ? "character" ? ? 4 ? ? ? no ?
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
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Risk Category */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Class of Business */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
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
&Scoped-define SELF-NAME Bn_Reindex
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reindex MAIN-WIN
ON CHOOSE OF Bn_Reindex IN FRAME MAIN-FRAME /* Reindex */
DO:
   RUN ReindexRisks.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_CheckRI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CheckRI MAIN-WIN
ON CHOOSE OF Btn_CheckRI IN FRAME MAIN-FRAME /* Check R/I Path */
DO:
   RUN insur\re\CheckRI.p.
   IF RETURN-VALUE <> "" THEN DO:
      LC_Work = RETURN-VALUE.
      RUN util\ViewFilD.w (LC_Work).
   END.
   ELSE DO:
      
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define SELF-NAME Btn_RICessions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_RICessions MAIN-WIN
ON CHOOSE OF Btn_RICessions IN FRAME MAIN-FRAME /* R/I Cessions */
DO:
   RUN insur\RICess.w (CLOFBUS.Class_Code, 0, MAIN-WIN).
   APPLY "ENTRY" TO MAIN-BRW.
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
&Scoped-define SELF-NAME B_CopyFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CopyFrom MAIN-WIN
ON CHOOSE OF B_CopyFrom IN FRAME MAIN-FRAME /* Copy Risks From... */
DO:
   RUN CopyFrom.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&Scoped-define SELF-NAME B_FindRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_FindRisk MAIN-WIN
ON CHOOSE OF B_FindRisk IN FRAME MAIN-FRAME /* Find Risk Category */
DO:
   RUN FindRisk.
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
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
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
   IF AVAILABLE COBRISK THEN DO:
      B_FindRisk:SENSITIVE = yes.
      IF GL_Develop THEN
         DISPLAY COBRISK.Risk_Word WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      B_FindRisk:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CLOFBUS.Class_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLOFBUS.Class_Code MAIN-WIN
ON LEAVE OF CLOFBUS.Class_Code IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE    MAIN-BUFFER.Class_Code = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUniq.i}
  &UNDEFINE MAIN-UNIQUE
  {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLOFBUS.Class_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLOFBUS.Class_Desc MAIN-WIN
ON ENTRY OF CLOFBUS.Class_Desc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   IF LC_Action = "Edit" THEN DO:
      IF CLOFBUS.Class_Type = "" THEN DO:
      ASSIGN CLOFBUS.EQRisks:SCREEN-VALUE = STRING(CLOFBUS.EQRisks,"yes/no")
             CLOFBUS.EQRisks:SENSITIVE = yes.
      END.
      ELSE DO:
         ASSIGN CLOFBUS.EQRisks:SCREEN-VALUE = "no"
                CLOFBUS.EQRisks:SENSITIVE = no.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLOFBUS.Class_Desc MAIN-WIN
ON LEAVE OF CLOFBUS.Class_Desc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CLOFBUS.Class_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLOFBUS.Class_Type MAIN-WIN
ON VALUE-CHANGED OF CLOFBUS.Class_Type IN FRAME MAIN-FRAME /* Business Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CLOFBUS.Class_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLOFBUS.Class_Type MAIN-WIN
ON VALUE-CHANGED OF CLOFBUS.Class_Type IN FRAME MAIN-UPDATE-FRAME /* Business Type */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      ASSIGN CLOFBUS.EQRisks:SCREEN-VALUE = STRING(CLOFBUS.EQRisks,"yes/no")
             CLOFBUS.EQRisks:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN CLOFBUS.EQRisks:SCREEN-VALUE = "no"
             CLOFBUS.EQRisks:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVERAGE-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME COVERAGE-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVERAGE-BRW MAIN-WIN
ON ENTRY OF COVERAGE-BRW IN FRAME MAIN-FRAME
DO:
   Assign B_Add:SENSITIVE = no
          B_Delete:SENSITIVE = no
          B_Edit:SENSITIVE = no
          B_Open:SENSITIVE = no
          B_ORDER:SENSITIVE = no.
   HIDE COBRISK.Risk_Word IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLOFBUS.EQRisks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLOFBUS.EQRisks MAIN-WIN
ON VALUE-CHANGED OF CLOFBUS.EQRisks IN FRAME MAIN-FRAME /* Supports Earthquake Risks */
DO:
   {incl\NoChgTB.i}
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
   HIDE COBRISK.Risk_Word IN FRAME MAIN-FRAME.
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
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LC_Class = CLOFBUS.Class_Code
             COVERAGE-BRW:NUM-LOCKED-COLUMNS = 1
             B_FindRisk:SENSITIVE = yes
             B_CopyFrom:SENSITIVE = (ENTRY(1,B_CopyFrom:PRIVATE-DATA) = "1")
             Bn_Reindex:TOOLTIP = "Reindex " + CLOFBUS.Class_Code + " Risk Categories".
      OPEN QUERY COVERAGE-BRW
           FOR EACH PRODTMPL WHERE PRODTMPL.Class_Code = LC_Class
                               AND PRODTMPL.RecStatus = yes NO-LOCK,
             EACH PRODUCT  OF PRODTMPL NO-LOCK,
             EACH COVERAGE OF PRODTMPL NO-LOCK.
   END.
   ELSE DO:
      HIDE {&LIST-6} IN FRAME MAIN-FRAME.
      ASSIGN Bn_Reindex:TOOLTIP = ""
             Bn_Reindex:SENSITIVE = no
             B_FindRisk:SENSITIVE = no
             B_CopyFrom:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME COBRISK.Risk_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COBRISK.Risk_Name MAIN-WIN
ON LEAVE OF COBRISK.Risk_Name IN FRAME CHILD-UPDATE-FRAME /* Name */
DO:
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME COBRISK.Risk_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COBRISK.Risk_No MAIN-WIN
ON LEAVE OF COBRISK.Risk_No IN FRAME CHILD-UPDATE-FRAME /* Risk no */
DO:
  &SCOPED-DEFINE CHILD-UNIQUE    CHILD-BUFFER.Class_Code = CLOFBUS.Class_Code AND ~
      CHILD-BUFFER.Risk_No = INTEGER({&SELF-NAME}:SCREEN-VALUE)
  {incl\TM-CUniq.i}
  &UNDEFINE CHILD-UNIQUE
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= 0 THEN 
      {incl\MsgRNA.i "GN8002"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{insur\clofbus.msc}                 /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{insur\cobrisk.csc}                 /* CHILD Table SPECIAL Code - Void file */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyFrom MAIN-WIN 
PROCEDURE CopyFrom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_FromClass    AS CHAR NO-UNDO.
DEF VAR LC_ToClass      AS CHAR NO-UNDO.
DEF VAR LC_Key          AS CHAR NO-UNDO.
DEF VAR LI_NbrCopied    AS INT  NO-UNDO.
DEF VAR LI_NotCopied    AS INT  NO-UNDO.
DEF VAR LI_Replaced     AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_FromClass  = ""
          LC_ToClass    = CLOFBUS.Class_Code
          LC_Key        = "C$" + LC_ToClass.
   RUN help\ClofBus.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" OR
      LC_Work = ? THEN RETURN "ERROR".
   LC_FromClass = ENTRY(1,LC_Work).
   IF LC_FromClass = LC_ToClass THEN DO:
      MESSAGE "Cannot Copy Risk Categories to Self" SKIP(1)
              "Please Select a Different Class of Business." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LL_Work = no.
   MESSAGE "Sure you want to Copy ALL Risk Categories" SKIP(1)
           "         of Class:" LC_FromClass SKIP
           "         to Class:" LC_ToClass "-" ENTRY(2,LC_Work) SKIP(1)
           "Note that Risk Nos will be Attributed Sequentially" SKIP
           "when added to Class:" CLOFBUS.Class_Code SKIP(1)
           "         Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".

   ASSIGN LC_Work = "C$" + LC_FromClass
          LI_NbrCopied = 0
          LI_NotCopied = 0
          LI_Replaced  = 0.
   FOR EACH CHILD-BUFFER WHERE CHILD-BUFFER.Class_Code = LC_FromClass NO-LOCK:
       FIND COBRISK WHERE COBRISK.Class_Code = LC_ToClass
                      AND COBRISK.Risk_No    = CHILD-BUFFER.Risk_No 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE COBRISK THEN DO:
          DELETE COBRISK.
          LI_Replaced = LI_Replaced + 1.
       END.
       ELSE DO:
          IF LOCKED COBRISK THEN DO:
             MESSAGE "Risk:" CHILD-BUFFER.Risk_No "of Class:" LC_ToClass "Exists" SKIP
                     "and is LOCKED by Another User, Could Not Replace it with New Record!"
                VIEW-AS ALERT-BOX WARNING.
             ASSIGN LI_NotCopied  = LI_NotCopied  + 1.
             NEXT.
          END.
       END.
       ASSIGN LI_NbrCopied  = LI_NbrCopied  + 1.
       CREATE COBRISK.
       BUFFER-COPY CHILD-BUFFER
                TO COBRISK
            ASSIGN COBRISK.Class_Code = LC_ToClass.
       ASSIGN COBRISK.Risk_Word = REPLACE(COBRISK.Risk_Word, LC_Work, LC_Key).
   END.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   MESSAGE (LI_NbrCopied - LI_Replaced) "Risks were Added." SKIP(1)
           LI_Replaced  "Risks were Replaced." SKIP(1)
           LI_NotCopied "Risks were NOT Copied." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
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
  IF AVAILABLE CLOFBUS THEN 
    DISPLAY CLOFBUS.Class_Code CLOFBUS.Class_Desc 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE COBRISK THEN 
    DISPLAY COBRISK.Risk_No COBRISK.Risk_Name COBRISK.Risk_Notes 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE COBRISK.Risk_No COBRISK.Risk_Name COBRISK.Risk_Notes B_OK_CHILD 
         B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  IF AVAILABLE CLOFBUS THEN 
    DISPLAY CLOFBUS.Class_Type CLOFBUS.EQRisks 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         Btn_RICessions Btn_CheckRI MAIN-BRW CHILD-BRW COVERAGE-BRW 
         CLOFBUS.Class_Type CLOFBUS.EQRisks 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE CLOFBUS THEN 
    DISPLAY CLOFBUS.Class_Code CLOFBUS.Class_Desc CLOFBUS.Class_Type 
          CLOFBUS.EQRisks 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CLOFBUS.Class_Code CLOFBUS.Class_Desc CLOFBUS.Class_Type 
         CLOFBUS.EQRisks B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindRisk MAIN-WIN 
PROCEDURE FindRisk :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\COBRisk.w(no, CLOFBUS.Class_Code, YEAR(TODAY), INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      LI_Work = INTEGER(ENTRY(1,LC_Work)).
      FIND CHILD-BUFFER WHERE CHILD-BUFFER.Class_Code = CLOFBUS.Class_Code
                          AND CHILD-BUFFER.Risk_No = LI_Work NO-LOCK NO-ERROR.
      IF AVAILABLE CHILD-BUFFER THEN DO:
         CHILD-REC = RECID(CHILD-BUFFER).
         REPOSITION CHILD-BRW TO RECID(CHILD-REC) NO-ERROR.
         APPLY "ENTRY" TO CHILD-BRW.
      END.
   END.
   ELSE DO:
      IF LC_Focus = "M" THEN
         APPLY "ENTRY" TO MAIN-BRW.
      ELSE
         APPLY "ENTRY" TO CHILD-BRW.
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReindexRisks MAIN-WIN 
PROCEDURE ReindexRisks :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_INDEX AS CHAR NO-UNDO.
DEF VAR LC_LIST  AS CHAR NO-UNDO.
DEF VAR I AS INT NO-UNDO.
DEF VAR J AS INT NO-UNDO.
DEF VAR LC_SOUND AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH COBRISK WHERE COBRISK.Class_Code = CLOFBUS.Class_Code:
       ASSIGN COBRISK.Risk_Word = "C$" + CLOFBUS.Class_Code
              LC_LIST = ""
              LC_INDEX = COBRISK.Risk_Name + " " + Risk_Notes.
       {insur\AdjStr.i LC_Index}
       ASSIGN J = NUM-ENTRIES(LC_INDEX, " ").
       DO I = 1 TO J:
          LC_WORK = ENTRY(I, LC_INDEX, " ").
          IF LENGTH(LC_WORK) > 2 THEN DO:
             LC_LIST = LC_LIST + " " + LC_WORK.
          END.
       END.
       ASSIGN COBRISK.Risk_Word = COBRISK.Risk_Word + " " + LC_LIST.
   END.
   SESSION:SET-WAIT-STATE("").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
     ASSIGN Btn_RICessions:SENSITIVE = (ENTRY(Pos,Btn_RICessions:PRIVATE-DATA) = "1")
            B_CopyFrom:SENSITIVE = no
            Bn_Reindex:SENSITIVE = (ENTRY(Pos,Bn_Reindex:PRIVATE-DATA) = "1").
  ELSE
     ASSIGN Btn_RICessions:SENSITIVE = no
            B_CopyFrom:SENSITIVE = no
            Bn_Reindex:SENSITIVE = no.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


