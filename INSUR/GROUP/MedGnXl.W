&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  insur\group\MedGnXl.w
  Description:  Medical General Exclusions
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  July 25, 1996
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           MEDGNXL
&SCOPED-DEFINE SUB-MODULE       MEDGXLD
&SCOPED-DEFINE MAIN-TABLE       MEDGNXL
&SCOPED-DEFINE MAIN-KEY         MEDGNXL.ExclRef
&SCOPED-DEFINE MAIN-LOG         MEDGNXL.ExclRef
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     yes
/* &SCOPED-DEFINE BUTTONS-2         */
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           MEDGNXL.ExclDesc
&SCOPED-DEFINE M-DEL-MSG        "General Exclusions Reference: " + {&MAIN-KEY} SKIP(1) ~
      "Note: All of its Related Records will be Deleted too!" SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          MEDGNXL.ExclDesc

&SCOPED-DEFINE CHILD-TABLE      MEDGXLD
&SCOPED-DEFINE CHILD-RELKEY     MEDGXLD.ExclRef
&SCOPED-DEFINE CHILD-KEY        MEDGXLD.ExclCode
&SCOPED-DEFINE CHILD-LOG        MEDGXLD.ExclRef + "-" + MEDGXLD.ExclCode
&SCOPED-DEFINE CHILD-WHERE      WHERE MEDGXLD.ExclRef = MEDGNXL.ExclRef
&SCOPED-DEFINE CHILD-By-1       
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    FALSE
/* &SCOPED-DEFINE BUTTONS-3        */
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY} 
&SCOPED-DEFINE C-DEL-MSG        "Reference:"  {&MAIN-KEY} "-" MEDGNXL.ExclDesc SKIP(1)~
                                "Exclusion Code: " + {&CHILD-KEY} SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          MEDGXLD.GenderRule
&SCOPED-DEFINE CHILD-DISPLAY    MEDGNXL.ExclDesc cExclusion
/* &SCOPED-DEFINE MANDATORY-LIST */

/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = ",1".

/* APPLICATION LOCAL VARIABLES:                                               */
DEF VAR cActType AS CHAR NO-UNDO.
DEF VAR cActCode AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES MEDGXLD MEDGNXL

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW MEDGXLD.ExclCode ~
IF (MEDGXLD.GenderRule = "M") THEN "Male" ELSE  (IF (MEDGXLD.GenderRule = "F") THEN "Female" ELSE ("Both")) ~
MEDGXLD.WaitingPeriod 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH MEDGXLD ~
      WHERE MEDGXLD.ExclRef = MEDGNXL.ExclRef NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW MEDGXLD
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW MEDGXLD


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW MEDGNXL.ExclRef MEDGNXL.ExclDesc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH MEDGNXL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW MEDGNXL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW MEDGNXL


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS MEDGXLD.ExclCode MEDGXLD.GenderRule ~
MEDGXLD.WaitingPeriod 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}ExclCode ~{&FP2}ExclCode ~{&FP3}~
 ~{&FP1}WaitingPeriod ~{&FP2}WaitingPeriod ~{&FP3}
&Scoped-define ENABLED-TABLES MEDGXLD
&Scoped-define FIRST-ENABLED-TABLE MEDGXLD
&Scoped-Define ENABLED-OBJECTS cExclusion B_OK_CHILD B_Cancel_CHILD ~
BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS MEDGNXL.ExclRef MEDGNXL.ExclDesc ~
MEDGXLD.ExclCode MEDGXLD.GenderRule MEDGXLD.WaitingPeriod 
&Scoped-Define DISPLAYED-OBJECTS cExclusion 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 cDesc ORDER-FILL 
&Scoped-define List-2 MEDGNXL.ExclDesc MEDGNXL.ExclNotes 
&Scoped-define List-3 MEDGXLD.GenderRule MEDGXLD.WaitingPeriod 
&Scoped-define List-6 SEL-MEDACTS SEL-MEDCASE SEL-MEDEXCP cHdr1 cHdr2 cHdr3 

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

DEFINE VARIABLE cExclusion AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 93.4 BY 4
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.8 BY 4.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 92.4 BY 1.86.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.22
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.22.

DEFINE BUTTON B_AddMany 
     LABEL "Add Many..." 
     SIZE 17 BY 1.14
     FONT 4.

DEFINE BUTTON B_CopyFrom 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Copy Exclusions From...":L 
     SIZE 5.6 BY 1.22.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.22.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.22.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.22.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.22.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.22.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.22.

DEFINE VARIABLE cDesc AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 93.2 BY 4.33
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cEditor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 57 BY 6.57
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cHdr1 AS CHARACTER FORMAT "X(256)":U INITIAL " Excluded Medical Acts" 
      VIEW-AS TEXT 
     SIZE 25.8 BY .81 NO-UNDO.

DEFINE VARIABLE cHdr2 AS CHARACTER FORMAT "X(256)":U INITIAL " Excluded Medical Cases" 
      VIEW-AS TEXT 
     SIZE 28.6 BY .81 NO-UNDO.

DEFINE VARIABLE cHdr3 AS CHARACTER FORMAT "X(256)":U INITIAL "Medical Acts Expections" 
      VIEW-AS TEXT 
     SIZE 28.6 BY .81 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 5 BY 1.05
     FGCOLOR 8  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 150.6 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE SEL-MEDACTS AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 30 BY 6.14 TOOLTIP "Excluded Medical Acts"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE SEL-MEDCASE AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 30 BY 6.14 TOOLTIP "Excluded Medical Cases"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE SEL-MEDEXCP AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 30 BY 6.14 TOOLTIP "Included Medical Acts"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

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
     SIZE 115.6 BY 5.86.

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
      MEDGXLD SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      MEDGNXL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      MEDGXLD.ExclCode COLUMN-LABEL " Exclusion Code" FORMAT "X(33)"
            COLUMN-FONT 4
      IF (MEDGXLD.GenderRule = "M") THEN "Male" ELSE 
(IF (MEDGXLD.GenderRule = "F") THEN "Female" ELSE ("Both")) COLUMN-LABEL " Gender" FORMAT "X(5)"
            COLUMN-FONT 4
      MEDGXLD.WaitingPeriod COLUMN-LABEL " W/days" FORMAT ">,>>>"
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 57 BY 12.19
         FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      MEDGNXL.ExclRef COLUMN-LABEL " Exclusion Set Refer." COLUMN-FONT 4
      MEDGNXL.ExclDesc COLUMN-LABEL " Exclusion Set Description" FORMAT "X(65)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 93.2 BY 8.57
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
         AT COL 51 ROW 4.1
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     MEDGNXL.ExclRef AT ROW 1.24 COL 24.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Exclusion Reference" FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 32.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 FONT 4
     MEDGNXL.ExclDesc AT ROW 2.38 COL 24.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 115.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     MEDGNXL.ExclNotes AT ROW 4.33 COL 28.2 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 800 SCROLLBAR-VERTICAL
          SIZE 113 BY 5.24
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 20.67 COL 28.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 20.67 COL 45 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 20.67 COL 70.2
     BN_Prev_Main AT ROW 20.67 COL 75.8
     BN_Next_Main AT ROW 20.67 COL 81.4
     BN_Last_Main AT ROW 20.67 COL 87
     B_HELP_MAIN AT ROW 20.67 COL 93.6 HELP
          "Help"
     " Notes" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 3.62 COL 27.6
          FONT 4
     RECT-4 AT ROW 3.95 COL 26.6
     RECT-1 AT ROW 20.43 COL 27.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 152.8 BY 22.52
         FONT 8
         TITLE "Medical General Exclusions Reference":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     MEDGNXL.ExclRef AT ROW 1.19 COL 24.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 31.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     MEDGNXL.ExclDesc AT ROW 1.19 COL 56.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 93.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     MEDGXLD.ExclCode AT ROW 2.43 COL 24.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 31.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     cExclusion AT ROW 2.43 COL 58.8 NO-LABEL
     MEDGXLD.GenderRule AT ROW 4.62 COL 28.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Either", "",
"Male Only", "M":U,
"Female Only", "F":U
          SIZE 18.4 BY 2.95
          FGCOLOR 1 FONT 4
     MEDGXLD.WaitingPeriod AT ROW 8.14 COL 48.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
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
     " Applies to" VIEW-AS TEXT
          SIZE 10.8 BY .67 AT ROW 3.62 COL 27.8
          FONT 4
     RECT-2 AT ROW 20.38 COL 1.6
     RECT-146 AT ROW 3.95 COL 26.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 152.8 BY 22.52
         FONT 8
         TITLE "Exclusion Code":L.

DEFINE FRAME MAIN-FRAME
     B_AddMany AT ROW 3.24 COL 135.4 HELP
          "Add Many Exclusions"
     B_Open AT ROW 1.52 COL 3.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 8.8 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 14.4 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20 HELP
          "Delete Selected Record"
     B_CopyFrom AT ROW 1.52 COL 26 HELP
          "Copy Exclusions from another Reference"
     B_ORDER AT ROW 1.52 COL 129.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 134.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 140.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 146 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.24 COL 2.2 HELP
          "Select Medical General Exclusions Set Reference"
     CHILD-BRW AT ROW 4.48 COL 95.8 HELP
          "Exclusion linked to Selected Exclusions Set"
     cDesc AT ROW 11.91 COL 2.2 HELP
          "General Exclusion Description and Notes" NO-LABEL
     SEL-MEDACTS AT ROW 17.24 COL 2.2 HELP
          "Excluded Medical Acts" NO-LABEL
     SEL-MEDCASE AT ROW 17.24 COL 33.6 HELP
          "Excluded Medical Cases" NO-LABEL
     SEL-MEDEXCP AT ROW 17.24 COL 65.4 HELP
          "Included Medical Acts" NO-LABEL
     cEditor AT ROW 16.81 COL 95.8 NO-LABEL
     ORDER-FILL AT ROW 1.62 COL 83.6 COLON-ALIGNED NO-LABEL
     cHdr1 AT ROW 16.33 COL 2.2 NO-LABEL
     cHdr2 AT ROW 16.33 COL 33.6 NO-LABEL
     cHdr3 AT ROW 16.33 COL 65.4 NO-LABEL
     "Exclusions List" VIEW-AS TEXT
          SIZE 21.6 BY .67 AT ROW 3.67 COL 96
          FONT 23
     TOOLBAR-RECT AT ROW 1.24 COL 2.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 152.8 BY 22.52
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
         TITLE              = "Medical Insurance General Exclusions Sets"
         COLUMN             = 9
         ROW                = 2.62
         HEIGHT             = 22.52
         WIDTH              = 152.8
         MAX-HEIGHT         = 22.52
         MAX-WIDTH          = 152.8
         VIRTUAL-HEIGHT     = 22.52
         VIRTUAL-WIDTH      = 152.8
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
                "MEDGXLD-FORM".

ASSIGN 
       cExclusion:READ-ONLY IN FRAME CHILD-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN MEDGNXL.ExclDesc IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN MEDGNXL.ExclRef IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET MEDGXLD.GenderRule IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN MEDGXLD.WaitingPeriod IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* SETTINGS FOR BUTTON B_CopyFrom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "MEDGNXL-MAIN".

/* SETTINGS FOR EDITOR cDesc IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       cDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       cEditor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cHdr1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
ASSIGN 
       cHdr1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cHdr2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
ASSIGN 
       cHdr2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cHdr3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
ASSIGN 
       cHdr3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR SELECTION-LIST SEL-MEDACTS IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR SELECTION-LIST SEL-MEDCASE IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR SELECTION-LIST SEL-MEDEXCP IN FRAME MAIN-FRAME
   6                                                                    */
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
                "MEDGNXL-FORM".

/* SETTINGS FOR FILL-IN MEDGNXL.ExclDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR MEDGNXL.ExclNotes IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN MEDGNXL.ExclRef IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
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
     _TblList          = "ims.MEDGXLD"
     _Options          = "NO-LOCK"
     _Where[1]         = "MEDGXLD.ExclRef = MEDGNXL.ExclRef"
     _FldNameList[1]   > ims.MEDGXLD.ExclCode
"ExclCode" " Exclusion Code" "X(33)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"IF (MEDGXLD.GenderRule = ""M"") THEN ""Male"" ELSE 
(IF (MEDGXLD.GenderRule = ""F"") THEN ""Female"" ELSE (""Both""))" " Gender" "X(5)" ? ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.MEDGXLD.WaitingPeriod
"WaitingPeriod" " W/days" ">,>>>" "integer" ? 12 ? ? ? ? no ?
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
     _TblList          = "ims.MEDGNXL"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.MEDGNXL.ExclRef
"ExclRef" " Exclusion Set Refer." ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.MEDGNXL.ExclDesc
"ExclDesc" " Exclusion Set Description" "X(65)" "character" ? ? 4 ? ? ? no ?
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
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Exclusion Code */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Medical General Exclusions Reference */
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


&Scoped-define SELF-NAME B_AddMany
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_AddMany MAIN-WIN
ON CHOOSE OF B_AddMany IN FRAME MAIN-FRAME /* Add Many... */
DO:
   RUN AddManyExclusions.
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
ON CHOOSE OF B_CopyFrom IN FRAME MAIN-FRAME /* Copy Exclusions From... */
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
   IF AVAILABLE MEDGXLD THEN DO:
      FIND MEDEXCL WHERE MEDEXCL.ExclCode = MEDGXLD.ExclCode NO-LOCK NO-ERROR.
      ASSIGN B_AddMany:SENSITIVE = B_Add:SENSITIVE
             cEditor:BGCOLOR = 8
             cEditor:FGCOLOR = 9
             cEditor:HELP = "Exclusion Description"
             cEditor = (IF AVAILABLE MEDEXCL
                           THEN MEDEXCL.ExclDesc
                           ELSE "*** ERROR *** COULD NOT FIND EXCLUSION!")
             SEL-MEDACTS:LIST-ITEMS = MEDEXCL.ExclMedActs
             SEL-MEDCASE:LIST-ITEMS = MEDEXCL.ExclMedCases
             SEL-MEDEXCP:LIST-ITEMS = MEDEXCL.ExclExceptions.
      DISPLAY {&LIST-6} cEditor WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE {&LIST-6} cEditor IN FRAME MAIN-FRAME.
      B_AddMany:SENSITIVE = B_Add:SENSITIVE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME MEDGXLD.ExclCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MEDGXLD.ExclCode MAIN-WIN
ON HELP OF MEDGXLD.ExclCode IN FRAME CHILD-UPDATE-FRAME /* Exclusion Code */
DO:
   LC_Work = "".
   RUN help\MedExclusions.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" THEN RETURN NO-APPLY.
   IF NUM-ENTRIES(LC_Work) > 1 THEN DO:
      MESSAGE "Please Select ONLY One Exclusion!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN MEDGXLD.ExclCode:SCREEN-VALUE = LC_Work.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MEDGXLD.ExclCode MAIN-WIN
ON LEAVE OF MEDGXLD.ExclCode IN FRAME CHILD-UPDATE-FRAME /* Exclusion Code */
DO:
  &SCOPED-DEFINE CHILD-UNIQUE    CHILD-BUFFER.ExclRef = MEDGNXL.ExclRef AND ~
      CHILD-BUFFER.ExclCode = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-CUniq.i}
  &UNDEFINE CHILD-UNIQUE
   ASSIGN {&SELF-NAME}.
   FIND MEDEXCL WHERE MEDEXCL.ExclCode = MEDGXLD.ExclCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MEDEXCL THEN DO:
      cExclusion = "*** EXCLUSION CODE NOT FOUND! ***".
      DISPLAY cExclusion WITH FRAME CHILD-UPDATE-FRAME.
      RETURN NO-APPLY.
   END.
   cExclusion = MEDEXCL.ExclDesc.
   DISPLAY cExclusion WITH FRAME CHILD-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME MEDGNXL.ExclDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MEDGNXL.ExclDesc MAIN-WIN
ON LEAVE OF MEDGNXL.ExclDesc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MEDGNXL.ExclRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MEDGNXL.ExclRef MAIN-WIN
ON LEAVE OF MEDGNXL.ExclRef IN FRAME MAIN-UPDATE-FRAME /* Exclusion Reference */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE    MAIN-BUFFER.ExclRef = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUniq.i}
  &UNDEFINE MAIN-UNIQUE
  {incl\NotEmpty.i}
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
   DISABLE B_AddMany WITH FRAME MAIN-FRAME.
   HIDE {&LIST-6} cEditor IN FRAME MAIN-FRAME.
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
      ASSIGN B_CopyFrom:SENSITIVE = (ENTRY(1,B_CopyFrom:PRIVATE-DATA) = "1")
             cDesc:BGCOLOR = 15
             cDesc = MEDGNXL.ExclDesc + chr(10) + chr(10) + MEDGNXL.ExclNotes.
      DISPLAY cDesc WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN B_CopyFrom:SENSITIVE = no.
      HIDE cDesc IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-MEDACTS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-MEDACTS MAIN-WIN
ON ENTRY OF SEL-MEDACTS IN FRAME MAIN-FRAME
DO:
   ASSIGN cEditor:SCREEN-VALUE = ""
          cEditor:BGCOLOR = 15
          cEditor:FGCOLOR = 12
          cEditor:HELP = "Medical Act Description".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-MEDACTS MAIN-WIN
ON VALUE-CHANGED OF SEL-MEDACTS IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = SEL-MEDACTS:SCREEN-VALUE.
   IF LC_Work <> "" AND
      LC_Work <> ? THEN DO:
      ASSIGN cActType = ENTRY(1,LC_Work,":")
             cActCode = ENTRY(2,LC_Work,":").
      FIND MEDACTS WHERE MEDACTS.ActType = cActType 
                     AND MEDACTS.ActCode = cActCode NO-LOCK NO-ERROR.
      cEditor = (IF AVAILABLE MEDACTS
                    THEN MEDACTS.ActDesc
                    ELSE "***ERROR *** Medical Act Not Found!").
      DISPLAY cEditor WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE cEditor IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-MEDCASE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-MEDCASE MAIN-WIN
ON ENTRY OF SEL-MEDCASE IN FRAME MAIN-FRAME
DO:
   ASSIGN cEditor:SCREEN-VALUE = ""
          cEditor:BGCOLOR = 15
          cEditor:FGCOLOR = 4
          cEditor:HELP = "Medical Case Description".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-MEDCASE MAIN-WIN
ON VALUE-CHANGED OF SEL-MEDCASE IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = SEL-MEDCASE:SCREEN-VALUE.
   IF LC_Work <> "" AND
      LC_Work <> ? THEN DO:
      FIND MEDCASE WHERE MEDCASE.CaseCode = LC_Work NO-LOCK NO-ERROR.
      cEditor = (IF AVAILABLE MEDCASE
                    THEN MEDCASE.CaseDesc
                    ELSE "***ERROR *** Medical Case Not Found!").
      DISPLAY cEditor WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE cEditor IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-MEDEXCP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-MEDEXCP MAIN-WIN
ON ENTRY OF SEL-MEDEXCP IN FRAME MAIN-FRAME
DO:
   ASSIGN cEditor:SCREEN-VALUE = ""
          cEditor:BGCOLOR = 15
          cEditor:FGCOLOR = 9
          cEditor:HELP = "Medical Act Exception Full Description".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-MEDEXCP MAIN-WIN
ON VALUE-CHANGED OF SEL-MEDEXCP IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = SEL-MEDEXCP:SCREEN-VALUE.
   IF LC_Work <> "" AND
      LC_Work <> ? THEN DO:
      ASSIGN cActType = ENTRY(1,LC_Work,":")
             cActCode = ENTRY(2,LC_Work,":").
      FIND MEDACTS WHERE MEDACTS.ActType = cActType 
                     AND MEDACTS.ActCode = cActCode NO-LOCK NO-ERROR.
      cEditor = (IF AVAILABLE MEDACTS
                    THEN MEDACTS.ActDesc
                    ELSE "***ERROR *** Medical Act Not Found!").
      DISPLAY cEditor WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE cEditor IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{insur\group\medgnxl.msc}           /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{insur\group\medgxld.csc}           /* CHILD Table SPECIAL Code - Void file */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddManyExclusions MAIN-WIN 
PROCEDURE AddManyExclusions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cCode AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\MedExclusions.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" THEN RETURN NO-APPLY.
   LI_Work = NUM-ENTRIES(LC_Work).
   DO i = 1 TO LI_Work:
      cCode = ENTRY(i,LC_Work).
      FIND MEDGXLD WHERE MEDGXLD.ExclRef  = MEDGNXL.ExclRef
                     AND MEDGXLD.ExclCode = cCode NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MEDGXLD THEN DO:
         CREATE MEDGXLD.
         ASSIGN MEDGXLD.ExclRef = MEDGNXL.ExclRef
                MEDGXLD.ExclCode = cCode
                MEDGXLD.GenderRule = ""
                MEDGXLD.WaitingPeriod = 0.
      END.
   END.
   LC_Work = "".
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyFrom MAIN-WIN 
PROCEDURE CopyFrom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_FromRef    AS CHAR NO-UNDO.
DEF VAR LC_ToRef      AS CHAR NO-UNDO.
DEF VAR LC_Key          AS CHAR NO-UNDO.
DEF VAR LI_NbrCopied    AS INT  NO-UNDO.
DEF VAR LI_NotCopied    AS INT  NO-UNDO.
DEF VAR LI_Replaced     AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_FromRef  = ""
          LC_ToRef    = MEDGNXL.ExclRef.
   RUN help\MedGnXl.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" OR
      LC_Work = ? THEN RETURN "ERROR".
   LC_FromRef = ENTRY(1,LC_Work).
   IF LC_FromRef = LC_ToRef THEN DO:
      MESSAGE "Cannot Copy Exclusion Codes to Self" SKIP(1)
              "Please Select a Different General Exclusions Reference." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LL_Work = no.
   MESSAGE "Sure you want to Copy ALL Exclusion Codes" SKIP(1)
           "  of Reference:" LC_FromRef SKIP
           "  to Reference:" LC_ToRef "-" ENTRY(2,LC_Work) SKIP(1)
           "         Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".

   ASSIGN LI_NbrCopied = 0
          LI_NotCopied = 0
          LI_Replaced  = 0.
   FOR EACH CHILD-BUFFER WHERE CHILD-BUFFER.ExclRef = LC_FromRef NO-LOCK:
       FIND MEDGXLD WHERE MEDGXLD.ExclRef  = LC_ToRef
                      AND MEDGXLD.ExclCode = CHILD-BUFFER.ExclCode
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE MEDGXLD THEN DO:
          DELETE MEDGXLD.
          LI_Replaced = LI_Replaced + 1.
       END.
       ELSE DO:
          IF LOCKED MEDGXLD THEN DO:
             MESSAGE "Exclusion Code:" CHILD-BUFFER.ExclCode "of Reference:" LC_ToRef "Exists" SKIP
                     "and is LOCKED by Another User, Could Not Replace it with New Record!"
                VIEW-AS ALERT-BOX WARNING.
             ASSIGN LI_NotCopied  = LI_NotCopied  + 1.
             NEXT.
          END.
       END.
       ASSIGN LI_NbrCopied  = LI_NbrCopied  + 1.
       CREATE MEDGXLD.
       BUFFER-COPY CHILD-BUFFER
                TO MEDGXLD
            ASSIGN MEDGXLD.ExclRef = LC_ToRef.
   END.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   MESSAGE (LI_NbrCopied - LI_Replaced) "Exclusion Codes were Added." SKIP(1)
           LI_Replaced  "Exclusion Codes were Replaced." SKIP(1)
           LI_NotCopied "Exclusion Codes were NOT Copied." SKIP(1)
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
  DISPLAY cExclusion 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE MEDGNXL THEN 
    DISPLAY MEDGNXL.ExclRef MEDGNXL.ExclDesc 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE MEDGXLD THEN 
    DISPLAY MEDGXLD.ExclCode MEDGXLD.GenderRule MEDGXLD.WaitingPeriod 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE MEDGXLD.ExclCode cExclusion MEDGXLD.GenderRule MEDGXLD.WaitingPeriod 
         B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY cDesc SEL-MEDACTS SEL-MEDCASE SEL-MEDEXCP cEditor 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_AddMany B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP 
         Btn_Done MAIN-BRW CHILD-BRW cDesc SEL-MEDACTS SEL-MEDCASE SEL-MEDEXCP 
         cEditor 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE MEDGNXL THEN 
    DISPLAY MEDGNXL.ExclRef MEDGNXL.ExclDesc MEDGNXL.ExclNotes 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE MEDGNXL.ExclRef MEDGNXL.ExclDesc MEDGNXL.ExclNotes B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
     ASSIGN B_CopyFrom:SENSITIVE = no.
  ELSE
     ASSIGN B_CopyFrom:SENSITIVE = no.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


