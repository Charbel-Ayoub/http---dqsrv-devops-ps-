&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\qxrates.w
      PURPOSE:  Age Related Rates Tables
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE DIR
&SCOPED-DEFINE MODULE           QXRATES

&SCOPED-DEFINE MAIN-TABLE       QXRATES
&SCOPED-DEFINE MAIN-KEY         QXRATES.QX_Table
&SCOPED-DEFINE MAIN-LOG         "Table: " + QXRATES.QX_Code + "/" + QXRATES.QX_Table
&SCOPED-DEFINE MAIN-WHERE       WHERE QXRATES.QX_Code = LC_QxTable
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_QxDesc
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          QXRATES.QX_Desc
&SCOPED-DEFINE M-DEL-MSG        "Table: " + QXRATES.QX_Code + "/" + QXRATES.QX_Table SKIP ~
                                "Proceed with DELETE"
&SCOPED-DEFINE BUTTONS-2        SL_A1 SL_A2 SL_A3 SL_A4 SL_A5 SL_A6
&SCOPED-DEFINE BUT2-LIST        SL_A1, SL_A2, SL_A3, SL_A4, SL_A5, SL_A6

/*&SCOPED-DEFINE MAIN-VALIDATE     */
&SCOPED-DEFINE MANDATORY-LIST    QX_Desc QX_Table QX-Table
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST      QXRATES.QX_Table,QX-Table IN FRAME COMPUTE-FRAME
/* &SCOPED-DEFINE RETURN-LIST      */

/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "Table ID,1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_FILL     AS CHAR    NO-UNDO.
DEF VAR LL_END      AS LOGICAL NO-UNDO.
DEF VAR LC_FILE     AS CHAR    NO-UNDO.
DEF VAR LI_ENTRY    AS INT     NO-UNDO.
DEF VAR LD_NUMBER   AS DECIMAL FORMAT ">>9.999" NO-UNDO.
DEF VAR LC_OPERATOR AS CHAR.
DEF VAR LC_NUMBER   AS CHAR.

DEF VAR LC_1       AS CHAR NO-UNDO.
DEF VAR LC_2       AS CHAR NO-UNDO.
DEF VAR LC_3       AS CHAR NO-UNDO.
DEF VAR LC_4       AS CHAR NO-UNDO.
DEF VAR LC_5       AS CHAR NO-UNDO.
DEF VAR LC_6       AS CHAR NO-UNDO.
DEF VAR LC_QxList  AS CHAR NO-UNDO.
DEF VAR LC_QxCodes AS CHAR NO-UNDO.
DEF VAR LC_QxCode  AS CHAR NO-UNDO.
DEF VAR LC_QxTable AS CHAR NO-UNDO.


ASSIGN LC_QXList = ""
       LC_QXCodes = "".
FOR EACH CODES WHERE CODES.Tbl_Name  = "_QX-TABLES" NO-LOCK:
    ASSIGN LC_QxCodes = LC_QxCodes + "," + CODES.Code
           LC_QxList  = LC_QxList  + "," + CODES.Eng_Full.
END.
ASSIGN LC_QxCodes = SUBSTR(LC_QxCodes,2)
       LC_QxList  = SUBSTR(LC_QxList,2)
       LC_QxTable = ENTRY(1, LC_QxCodes).

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME COMPUTE-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES QXRATES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW QXRATES.QX_Table QXRATES.QX_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH QXRATES ~
      WHERE QXRATES.QX_Code = LC_QxTable NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW QXRATES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW QXRATES


/* Definitions for FRAME COMPUTE-FRAME                                  */
&Scoped-define OPEN-QUERY-COMPUTE-FRAME OPEN QUERY COMPUTE-FRAME FOR EACH QXRATES SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-COMPUTE-FRAME QXRATES
&Scoped-define FIRST-TABLE-IN-QUERY-COMPUTE-FRAME QXRATES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB-QxTables QX-Table B_OK_COMPUTE ~
B_Cancel_COMPUTE 
&Scoped-Define DISPLAYED-OBJECTS CB-QxTables QX-Table TABLE-FILL FROM-FILL ~
TO-FILL MULT-FILL ADD-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 SL_R1 SL_R2 SL_R3 SL_R4 SL_R5 SL_R6 LC_Notes ~
ORDER-FILL 
&Scoped-define List-2 QXRATES.QX_Desc QXRATES.QX_Notes 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel_COMPUTE DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_COMPUTE DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE CB-QxTables AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "","" 
     SIZE 63.2 BY 1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE ADD-FILL AS DECIMAL FORMAT "->>9.999":U INITIAL 0 
     LABEL "then Add" 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FROM-FILL AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "From Age" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE MULT-FILL AS DECIMAL FORMAT "9.999":U INITIAL 1 
     LABEL "Multiply By" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE QX-Table AS CHARACTER FORMAT "X(3)" 
     LABEL "Source Table" 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE TABLE-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 59 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE TO-FILL AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "To Age" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.8 BY 4.43.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.4 BY 1.81.

DEFINE BUTTON Bn_Compute 
     LABEL "Compute &Rates":L 
     SIZE 36.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Load 
     LABEL "&Load Rates":L 
     SIZE 36.6 BY 1.14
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

DEFINE VARIABLE CB_QxTables AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Item 1" 
     SIZE 35.2 BY 1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 83.2 BY 2.29
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 29.4 BY 1.05
     BGCOLOR 8 FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37.8 BY 2.71.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 121.6 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE SL_R1 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SL_R2 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SL_R3 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SL_R4 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SL_R5 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SL_R6 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1  NO-UNDO.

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

DEFINE VARIABLE LC_QxDesc AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 36.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FILL AS DECIMAL FORMAT ">>9.999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 10 BY .86
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.2 BY 1.81.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122 BY 1.71.

DEFINE VARIABLE SL_A1 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE SL_A2 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE SL_A3 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE SL_A4 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE SL_A5 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE SL_A6 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 13.6 BY 13.52
     FGCOLOR 1 FONT 8 NO-UNDO.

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
      QXRATES SCROLLING.

DEFINE QUERY COMPUTE-FRAME FOR 
      QXRATES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      QXRATES.QX_Table COLUMN-FGCOLOR 4
      QXRATES.QX_Desc FORMAT "X(25)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 36.6 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     QXRATES.QX_Table AT ROW 1.48 COL 45 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 8.4 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     QXRATES.QX_Desc AT ROW 1.48 COL 62.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Name"
          VIEW-AS FILL-IN 
          SIZE 58.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     QXRATES.QX_Notes AT ROW 4 COL 1.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 38 BY 9.62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     SL_A1 AT ROW 4 COL 40 HELP
          "Press [ Enter ] or Double-Click to edit rate" NO-LABEL
     SL_A2 AT ROW 4 COL 54 HELP
          "Press [ Enter ] or Double-Click to edit rate" NO-LABEL
     SL_A3 AT ROW 4 COL 68 HELP
          "Press [ Enter ] or Double-Click to edit rate" NO-LABEL
     SL_A4 AT ROW 4 COL 82 HELP
          "Press [ Enter ] or Double-Click to edit rate" NO-LABEL
     SL_A5 AT ROW 4 COL 96 HELP
          "Press [ Enter ] or Double-Click to edit rate" NO-LABEL
     SL_A6 AT ROW 4 COL 110 HELP
          "Press [ Enter ] or Double-Click to edit rate" NO-LABEL
     B_OK_MAIN AT ROW 17.95 COL 41.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.95 COL 58.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.95 COL 92.6
     BN_Prev_Main AT ROW 17.95 COL 98.2
     BN_Next_Main AT ROW 17.95 COL 103.8
     BN_Last_Main AT ROW 17.95 COL 109.4
     B_HELP_MAIN AT ROW 17.95 COL 116 HELP
          "Help"
     LC_QxDesc AT ROW 1.48 COL 2.2 NO-LABEL
     LD_FILL AT ROW 3 COL 52.6 RIGHT-ALIGNED NO-LABEL
     RECT-1 AT ROW 17.71 COL 40.4
     RECT-17 AT ROW 1.19 COL 1.2
     "Notes:" VIEW-AS TEXT
          SIZE 7.6 BY .71 AT ROW 3.14 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.8 BY 19.76
         FONT 8
         TITLE "Age Related Rates Table":L.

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
         AT COL 28.01 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME COMPUTE-FRAME
     CB-QxTables AT ROW 3.24 COL 3.6 HELP
          "Select Age Related Table Type" NO-LABEL
     QX-Table AT ROW 5 COL 17.2 COLON-ALIGNED HELP
          "Rates Table Identification Code" DEBLANK  AUTO-RETURN 
     TABLE-FILL AT ROW 5 COL 29.2 COLON-ALIGNED NO-LABEL
     FROM-FILL AT ROW 7.14 COL 25 COLON-ALIGNED HELP
          "Enter Starting Age" DEBLANK  AUTO-RETURN 
     TO-FILL AT ROW 7.14 COL 60.6 COLON-ALIGNED HELP
          "Enter Ending Age" DEBLANK  AUTO-RETURN 
     MULT-FILL AT ROW 8.48 COL 25 COLON-ALIGNED HELP
          "Enter Multiplier Ratio"
     ADD-FILL AT ROW 8.48 COL 60.6 COLON-ALIGNED HELP
          "Enter Constant to Add or Subtract" DEBLANK  AUTO-RETURN 
     B_OK_COMPUTE AT ROW 11.1 COL 25 HELP
          "Save Record & Exit"
     B_Cancel_COMPUTE AT ROW 11.1 COL 53.4 HELP
          "Abort Update & Exit"
     MAIN-RECT-2 AT ROW 2.14 COL 2
     "Age Related Rates Table for:" VIEW-AS TEXT
          SIZE 32 BY .71 AT ROW 2.48 COL 3.6
     RECT-2 AT ROW 10.86 COL 23.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 17 ROW 4.66
         SIZE 92.2 BY 13.72
         FONT 8
         TITLE "Compute Rates":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 99.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 104.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 110.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 116 HELP
          "Exit this Process"
     SL_R1 AT ROW 4.14 COL 40.4 HELP
          "Rates" NO-LABEL
     SL_R2 AT ROW 4.14 COL 54.4 HELP
          "Rates" NO-LABEL
     SL_R3 AT ROW 4.14 COL 68.4 HELP
          "Rates" NO-LABEL
     SL_R4 AT ROW 4.14 COL 82.4 HELP
          "Rates" NO-LABEL
     SL_R5 AT ROW 4.14 COL 96.4 HELP
          "Rates" NO-LABEL
     SL_R6 AT ROW 4.14 COL 110.4 HELP
          "Rates" NO-LABEL
     CB_QxTables AT ROW 4.62 COL 4 HELP
          "Select Age Related Table Type" NO-LABEL
     MAIN-BRW AT ROW 6.33 COL 2.6 HELP
          "Select Rates Table"
     Bn_Load AT ROW 17.81 COL 2.6 HELP
          "Load Rates from a Text File"
     LC_Notes AT ROW 17.81 COL 40.4 HELP
          "Notes about this Table" NO-LABEL
     Bn_Compute AT ROW 19 COL 2.6 HELP
          "Compute Rates based on a set of Formulas"
     ORDER-FILL AT ROW 20.24 COL 8 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     " x   Rate" VIEW-AS TEXT
          SIZE 9.6 BY .71 AT ROW 3.19 COL 41.8
     " x   Rate" VIEW-AS TEXT
          SIZE 9.6 BY .71 AT ROW 3.19 COL 55.8
     " x   Rate" VIEW-AS TEXT
          SIZE 9.6 BY .71 AT ROW 3.19 COL 69.8
     " x   Rate" VIEW-AS TEXT
          SIZE 9.6 BY .71 AT ROW 3.19 COL 83.4
     " x   Rate" VIEW-AS TEXT
          SIZE 9.6 BY .71 AT ROW 3.19 COL 97.8
     " x   Rate" VIEW-AS TEXT
          SIZE 9.6 BY .71 AT ROW 3.19 COL 111.8
     MAIN-RECT AT ROW 3.48 COL 2.4
     "Age Related Rates Table for:" VIEW-AS TEXT
          SIZE 32 BY .71 AT ROW 3.76 COL 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.8 BY 20.67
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
         TITLE              = "Age Related Rates Tables"
         COLUMN             = 11.6
         ROW                = 2.29
         HEIGHT             = 20.67
         WIDTH              = 123.8
         MAX-HEIGHT         = 20.67
         MAX-WIDTH          = 123.8
         VIRTUAL-HEIGHT     = 20.67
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
/* SETTINGS FOR FRAME COMPUTE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME COMPUTE-FRAME:HIDDEN           = TRUE
       FRAME COMPUTE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN ADD-FILL IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB-QxTables IN FRAME COMPUTE-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN FROM-FILL IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE MAIN-RECT-2 IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN MULT-FILL IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TABLE-FILL IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TO-FILL IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW CB_QxTables MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GVOLDISC-MAIN".

/* SETTINGS FOR COMBO-BOX CB_QxTables IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR EDITOR LC_Notes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR SELECTION-LIST SL_R1 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR SELECTION-LIST SL_R2 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR SELECTION-LIST SL_R3 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR SELECTION-LIST SL_R4 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR SELECTION-LIST SL_R5 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR SELECTION-LIST SL_R6 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GVOLDISC-FORM".

/* SETTINGS FOR FILL-IN LC_QxDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LD_FILL IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-R                                         */
ASSIGN 
       LD_FILL:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN QXRATES.QX_Desc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR EDITOR QXRATES.QX_Notes IN FRAME MAIN-UPDATE-FRAME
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

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME COMPUTE-FRAME
/* Query rebuild information for FRAME COMPUTE-FRAME
     _TblList          = "ims.QXRATES"
     _Query            is NOT OPENED
*/  /* FRAME COMPUTE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.QXRATES"
     _Options          = "NO-LOCK"
     _Where[1]         = "QXRATES.QX_Code = LC_QxTable"
     _FldNameList[1]   > ims.QXRATES.QX_Table
"QXRATES.QX_Table" ? ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.QXRATES.QX_Desc
"QXRATES.QX_Desc" ? "X(25)" "character" ? ? 4 ? ? ? no ?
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

&Scoped-define SELF-NAME COMPUTE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMPUTE-FRAME MAIN-WIN
ON END-ERROR OF FRAME COMPUTE-FRAME /* Compute Rates */
DO:
  APPLY "CHOOSE" TO B_Cancel_COMPUTE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMPUTE-FRAME MAIN-WIN
ON ENTRY OF FRAME COMPUTE-FRAME /* Compute Rates */
DO:
  ASSIGN CB-QxTables:INNER-LINES = 6.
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Age Related Rates Table */
DO:
   ASSIGN SL_A1:SENSITIVE = yes
          SL_A2:SENSITIVE = yes
          SL_A3:SENSITIVE = yes
          SL_A4:SENSITIVE = yes
          SL_A5:SENSITIVE = yes
          SL_A6:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Age Related Rates Table */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ADD-FILL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADD-FILL MAIN-WIN
ON LEAVE OF ADD-FILL IN FRAME COMPUTE-FRAME /* then Add */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Compute MAIN-WIN
ON CHOOSE OF Bn_Compute IN FRAME MAIN-FRAME /* Compute Rates */
DO:
  FIND {&MAIN-TABLE} WHERE RECID({&MAIN-TABLE}) = MAIN-REC EXCLUSIVE-LOCK NO-ERROR.
  ASSIGN FRAME COMPUTE-FRAME:HIDDEN = FALSE
         FRAME COMPUTE-FRAME:SENSITIVE = TRUE
         FRAME MAIN-FRAME:SENSITIVE = FALSE
         CB-QxTables:SCREEN-VALUE IN FRAME COMPUTE-FRAME = CB-QxTables:ENTRY(1). 
  ENABLE CB-QxTables QX-TABLE FROM-FILL TO-FILL MULT-FILL ADD-FILL B_OK_COMPUTE B_Cancel_COMPUTE WITH FRAME COMPUTE-FRAME.
  APPLY "VALUE-CHANGED" TO CB-QxTables IN FRAME COMPUTE-FRAME.
  APPLY "ENTRY" TO CB-QxTables IN FRAME COMPUTE-FRAME.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Load MAIN-WIN
ON CHOOSE OF Bn_Load IN FRAME MAIN-FRAME /* Load Rates */
DO:
  SYSTEM-DIALOG GET-FILE LC_FILE
    TITLE      "Choose a FILE to load ..."
    FILTERS    "Text Files (*.TXT)"   "*.TXT"
    MUST-EXIST
    UPDATE LL_WORK.
  IF LL_WORK THEN RUN LOAD-RATES.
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


&Scoped-define FRAME-NAME COMPUTE-FRAME
&Scoped-define SELF-NAME B_Cancel_COMPUTE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_COMPUTE MAIN-WIN
ON CHOOSE OF B_Cancel_COMPUTE IN FRAME COMPUTE-FRAME /* Cancel */
DO:
  CLEAR FRAME COMPUTE-FRAME.
  ASSIGN FRAME COMPUTE-FRAME:HIDDEN = TRUE
         FRAME COMPUTE-FRAME:SENSITIVE = FALSE
         FRAME MAIN-FRAME:SENSITIVE = TRUE.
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


&Scoped-define FRAME-NAME COMPUTE-FRAME
&Scoped-define SELF-NAME B_OK_COMPUTE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_COMPUTE MAIN-WIN
ON CHOOSE OF B_OK_COMPUTE IN FRAME COMPUTE-FRAME /* OK */
DO:
  ASSIGN FROM-FILL
         TO-FILL
         QX-Table
         MULT-FILL
         ADD-FILL.
         
  RUN COMPUTE-RATES (LC_QxCode,QX-Table).
  CLEAR FRAME COMPUTE-FRAME.
  ASSIGN FRAME COMPUTE-FRAME:HIDDEN = TRUE
         FRAME COMPUTE-FRAME:SENSITIVE = FALSE
         FRAME MAIN-FRAME:SENSITIVE = TRUE.
  APPLY "VALUE-CHANGED" TO MAIN-BRW IN FRAME MAIN-FRAME.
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


&Scoped-define FRAME-NAME COMPUTE-FRAME
&Scoped-define SELF-NAME CB-QxTables
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB-QxTables MAIN-WIN
ON RETURN OF CB-QxTables IN FRAME COMPUTE-FRAME
DO:
  APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB-QxTables MAIN-WIN
ON VALUE-CHANGED OF CB-QxTables IN FRAME COMPUTE-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK   = LOOKUP(CB-QxTAbles, LC_QxList)
          LC_QxCode = ENTRY(LI_WORK, LC_QxCodes)
          QX-Table:SCREEN-VALUE = ""
          TABLE-FILL:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CB_QxTables
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_QxTables MAIN-WIN
ON VALUE-CHANGED OF CB_QxTables IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_QxTAbles, LC_QxList)
          LC_WORK = ENTRY(LI_WORK, LC_QxCodes)
          LC_QxDesc = ENTRY(LI_Work, LC_QxList).
   IF LC_WORK <> LC_QxTable THEN DO:
      ASSIGN LC_QxTable = LC_Work.
      CLOSE QUERY MAIN-BRW.
      OPEN QUERY MAIN-BRW
             FOR EACH QXRATES
                     {&MAIN-WHERE} NO-LOCK.
      GET FIRST MAIN-BRW.
      IF AVAILABLE {&MAIN-TABLE} THEN DO:
         MAIN-REC = RECID({&MAIN-TABLE}).
         REPOSITION MAIN-BRW TO RECID(MAIN-REC).
      END.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME COMPUTE-FRAME
&Scoped-define SELF-NAME FROM-FILL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FROM-FILL MAIN-WIN
ON LEAVE OF FROM-FILL IN FRAME COMPUTE-FRAME /* From Age */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} < 1 OR {&SELF-NAME} > 120 THEN 
     {INCL\MSGRNA.I "GN1035"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LD_FILL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FILL MAIN-WIN
ON END-ERROR OF LD_FILL IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN LL_WORK              = LD_FILL:MOVE-TO-BOTTOM()
         LD_FILL:SENSITIVE    = FALSE
         LD_FILL:HIDDEN       = TRUE
         LD_FILL:VISIBLE      = FALSE.  
  APPLY "ENTRY" TO WH_WORK.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FILL MAIN-WIN
ON ENTRY OF LD_FILL IN FRAME MAIN-UPDATE-FRAME
DO:
  WH_WORK:SCREEN-VALUE = LC_FILL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FILL MAIN-WIN
ON LEAVE OF LD_FILL IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN LL_WORK              = LD_FILL:MOVE-TO-BOTTOM()
         LD_FILL:SENSITIVE    = FALSE
         LD_FILL:HIDDEN       = TRUE
         LD_FILL:VISIBLE      = FALSE.
  IF LAST-EVENT:WIDGET-ENTER <> WH_WORK THEN ASSIGN WH_WORK:SCREEN-VALUE = ?.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FILL MAIN-WIN
ON RETURN OF LD_FILL IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN LC_WORK = WH_WORK:SCREEN-VALUE
         LC_FILL = REPLACE (LC_FILL,SUBSTRING(LC_WORK,5),STRING(DECIMAL(LD_FILL:SCREEN-VALUE),"zz9.999"))
         LL_WORK = WH_WORK:REPLACE(LC_FILL,LC_WORK)
         WH_WORK:SCREEN-VALUE = LC_FILL.
  RUN RE-APPLY.
  IF LL_END THEN APPLY "LEAVE" TO SELF.
  RETURN NO-APPLY.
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
   ASSIGN CB_QxTables:INNER-LINES = 6.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      LC_QxDesc = QXRATES.QX_Desc.
      /*
      ASSIGN LC_NOTES = QXRATES.QX_Notes
             LC_WORK  = QXRATES.QX_Rates.
      RUN Set-Rates. */
   END.
   ELSE DO:
      ASSIGN SL_R1:LIST-ITEMS IN FRAME MAIN-FRAME = ""
             SL_R2:LIST-ITEMS IN FRAME MAIN-FRAME = ""
             SL_R3:LIST-ITEMS IN FRAME MAIN-FRAME = ""
             SL_R4:LIST-ITEMS IN FRAME MAIN-FRAME = ""
             SL_R5:LIST-ITEMS IN FRAME MAIN-FRAME = ""
             SL_R6:LIST-ITEMS IN FRAME MAIN-FRAME = ""
             SL_A1:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = ""
             SL_A2:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = ""
             SL_A3:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = ""
             SL_A4:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = ""
             SL_A5:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = ""
             SL_A6:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = "".

      DISPLAY LC_Notes
              SL_R1 SL_R2 SL_R3 SL_R4 SL_R5 SL_R6
         WITH FRAME MAIN-FRAME.
   END.
   IF AVAILABLE {&MAIN-TABLE} THEN 
        ASSIGN Bn_Compute:SENSITIVE = TRUE
               Bn_Load:SENSITIVE    = TRUE.
   ELSE ASSIGN Bn_Compute:SENSITIVE = FALSE
               Bn_Load:SENSITIVE    = FALSE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME COMPUTE-FRAME
&Scoped-define SELF-NAME MULT-FILL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MULT-FILL MAIN-WIN
ON LEAVE OF MULT-FILL IN FRAME COMPUTE-FRAME /* Multiply By */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QX-Table
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QX-Table MAIN-WIN
ON HELP OF QX-Table IN FRAME COMPUTE-FRAME /* Source Table */
DO:
  &SCOPED-DEFINE DESC-FIELD    TABLE-FILL
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\QXRATES.W(LC_QxCode, True, OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QX-Table MAIN-WIN
ON LEAVE OF QX-Table IN FRAME COMPUTE-FRAME /* Source Table */
DO:
  &SCOPED-DEFINE DESC-FIELD    TABLE-FILL
  &SCOPED-DEFINE DISPLAY-MSG   YES
  ASSIGN {&SELF-NAME}.
  {incl\IFHelpGo.i}
  RUN lib\GETQXTBL.p (LC_QxCode, {&SELF-NAME},{&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TO-FILL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TO-FILL MAIN-WIN
ON LEAVE OF TO-FILL IN FRAME COMPUTE-FRAME /* To Age */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} < 1 OR {&SELF-NAME} > 120 THEN 
     {INCL\MSGRNA.I "GN1035"}
  IF FROM-FILL > TO-FILL THEN 
     {INCL\MSGRNA.I "GN1034"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN CB_QxTables:LIST-ITEMS IN FRAME MAIN-FRAME    = LC_QxList
       CB-QxTables:LIST-ITEMS IN FRAME COMPUTE-FRAME = LC_QxList
       CB_QxTables            = ENTRY(1, LC_QxList)
       LC_QxTable             = ENTRY(1, LC_QxCodes)
       LC_QxDesc              = ENTRY(1, LC_QxList).

ON LEAVE OF SL_R1 ,SL_R2 ,SL_R3 ,SL_R4 ,SL_R5 ,SL_R6 IN FRAME MAIN-FRAME
DO:
  ASSIGN SELF:SCREEN-VALUE = ?.
END.

ON LEAVE OF SL_A1 ,SL_A2 ,SL_A3 ,SL_A4 ,SL_A5 ,SL_A6 IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN SELF:SCREEN-VALUE = ?.
END.

ON MOUSE-SELECT-DBLCLICK OF SL_A1 ,SL_A2 ,SL_A3 ,SL_A4 ,SL_A5 ,SL_A6 IN FRAME MAIN-UPDATE-FRAME
DO:
  IF LC_ACTION = "EDIT" OR LC_ACTION = "ADD" THEN DO:
     IF SELF:TYPE = "SELECTION-LIST" THEN ASSIGN WH_WORK = SELF:HANDLE.
     RUN ENABLE-FILL.
  END.
END.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\qxRates.msc}             /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE COMPUTE-RATES MAIN-WIN 
PROCEDURE COMPUTE-RATES :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEF INPUT PARAMETER PC_CODE  AS CHAR.
  DEF INPUT PARAMETER PC_TABLE AS CHAR.
DO TRANSACTION:
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.QX_Code  = PC_CODE
                      AND MAIN-BUFFER.QX_Table = PC_TABLE EXCLUSIVE-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN DO:
      LC_WORK = {&MAIN-TABLE}.QX_RATES.
      DO LI_WORK = FROM-FILL TO TO-FILL:
         ASSIGN LC_NUMBER = STRING(INTEGER(ENTRY(LI_WORK,MAIN-BUFFER.QX_RATES)) 
                                     * MULT-FILL + ADD-FILL)
                ENTRY(LI_WORK,LC_WORK) = (IF DECIMAL(LC_NUMBER) < 0 
                                             THEN "0" ELSE LC_NUMBER).
      END.
      ASSIGN {&MAIN-TABLE}.QX_RATES = LC_WORK.
   END.  
END.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ENABLE-FILL MAIN-WIN 
PROCEDURE ENABLE-FILL :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
  ASSIGN LC_FILL              = WH_WORK:SCREEN-VALUE
         LD_FILL:COL          = WH_WORK:COL + WH_WORK:WIDTH - LD_FILL:WIDTH + 0.48
  /*     LD_FILL:ROW          = 2.78 + WH_WORK:LOOKUP(WH_WORK:SCREEN-VALUE) * 0.585 */
         LD_FILL:ROW          = 4.00 + ((WH_WORK:LOOKUP(WH_WORK:SCREEN-VALUE) - 1) * 0.67)

         LD_FILL:SCREEN-VALUE = SUBSTRING(LC_FILL,5)
         LD_FILL:HIDDEN       = FALSE
         LD_FILL:SENSITIVE    = TRUE
         LL_WORK              = LD_FILL:MOVE-TO-TOP(). 
  APPLY "ENTRY" TO LD_FILL.
END.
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
  DISPLAY SL_R1 SL_R2 SL_R3 SL_R4 SL_R5 SL_R6 CB_QxTables LC_Notes ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done SL_R1 
         SL_R2 SL_R3 SL_R4 SL_R5 SL_R6 CB_QxTables MAIN-BRW Bn_Load LC_Notes 
         Bn_Compute 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY SL_A1 SL_A2 SL_A3 SL_A4 SL_A5 SL_A6 LC_QxDesc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE QXRATES THEN 
    DISPLAY QXRATES.QX_Table QXRATES.QX_Desc QXRATES.QX_Notes 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-1 RECT-17 QXRATES.QX_Table QXRATES.QX_Desc QXRATES.QX_Notes SL_A1 
         SL_A2 SL_A3 SL_A4 SL_A5 SL_A6 B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  DISPLAY CB-QxTables QX-Table TABLE-FILL FROM-FILL TO-FILL MULT-FILL ADD-FILL 
      WITH FRAME COMPUTE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CB-QxTables QX-Table B_OK_COMPUTE B_Cancel_COMPUTE 
      WITH FRAME COMPUTE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-COMPUTE-FRAME}
  FRAME COMPUTE-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LOAD-RATES MAIN-WIN 
PROCEDURE LOAD-RATES :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  INPUT FROM VALUE(LC_FILE).
  LC_WORK = QXRATES.QX_Rates.
  REPEAT WITH FRAME MAIN-FRAME:
         IMPORT DELIMITER " "
                LI_ENTRY LD_NUMBER .
         ENTRY(LI_ENTRY,LC_WORK) = TRIM(STRING((LD_NUMBER),">>>9.999")).
  END.
  DO TRANSACTION:
     FIND {&MAIN-TABLE} WHERE RECID({&MAIN-TABLE}) = MAIN-REC EXCLUSIVE-LOCK NO-ERROR.
     IF AVAILABLE {&MAIN-TABLE} THEN 
        ASSIGN {&MAIN-TABLE}.QX_Rates = LC_WORK. 
  END.
  RUN SET-RATES.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RE-APPLY MAIN-WIN 
PROCEDURE RE-APPLY :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN LI_WORK = WH_WORK:LOOKUP(WH_WORK:SCREEN-VALUE) + 1
          LL_END  = FALSE.
   IF LI_WORK = 21 THEN DO:
      CASE INTEGER (SUBSTRING(WH_WORK:SCREEN-VALUE,1,3)):
           WHEN 20 THEN DO:
                ASSIGN LI_WORK = 1
                       WH_WORK:SCREEN-VALUE = ?
                       WH_WORK = SL_A2:HANDLE.
           END.
           WHEN 40 THEN DO:
                ASSIGN LI_WORK = 1
                       WH_WORK:SCREEN-VALUE = ?
                       WH_WORK = SL_A3:HANDLE. 
           END.
           WHEN 60 THEN DO:
                ASSIGN LI_WORK = 1
                       WH_WORK:SCREEN-VALUE = ?
                       WH_WORK = SL_A4:HANDLE.
           END.
           WHEN 80 THEN DO:
                ASSIGN LI_WORK = 1
                       WH_WORK:SCREEN-VALUE = ?
                       WH_WORK = SL_A5:HANDLE. 
           END.
           WHEN 100 THEN DO:
                ASSIGN LI_WORK = 1
                       WH_WORK:SCREEN-VALUE = ?
                       WH_WORK = SL_A6:HANDLE. 
           END.
           WHEN 120 THEN DO:
                ASSIGN WH_WORK:SCREEN-VALUE = ?
                       LL_END = TRUE.
                UNDO , lEAVE.
           END.
      END CASE.
   END.
   ASSIGN WH_WORK:SCREEN-VALUE = WH_WORK:ENTRY(LI_WORK). 
   RUN ENABLE-FILL.  
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set-Rates MAIN-WIN 
PROCEDURE Set-Rates :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEF VAR i AS INT NO-UNDO.
  ASSIGN LC_1 = ""
         LC_2 = ""
         LC_3 = ""
         LC_4 = ""
         LC_5 = ""
         LC_6 = "".
  DO i = 1 TO 20:
     ASSIGN LC_1 = LC_1 + "," + STRING(i      , "ZZ9") + " " +
                                STRING(DECIMAL(ENTRY(i      , LC_WORK)), "zzz9.999")
            LC_2 = LC_2 + "," + STRING(i +  20, "ZZ9") + " " +
                                STRING(DECIMAL(ENTRY(i +  20, LC_WORK)), "zzz9.999")
            LC_3 = LC_3 + "," + STRING(i +  40, "ZZ9") + " " +
                                STRING(DECIMAL(ENTRY(i +  40, LC_WORK)), "zzz9.999")
            LC_4 = LC_4 + "," + STRING(i +  60, "ZZ9") + " " +
                                STRING(DECIMAL(ENTRY(i +  60, LC_WORK)), "zzz9.999")
            LC_5 = LC_5 + "," + STRING(i +  80, "ZZ9") + " " +
                                STRING(DECIMAL(ENTRY(i +  80, LC_WORK)), "zzz9.999")
            LC_6 = LC_6 + "," + STRING(i + 100, "ZZ9") + " " +
                                STRING(DECIMAL(ENTRY(i + 100, LC_WORK)), "zzz9.999").
   END.
             
   ASSIGN SL_R1:LIST-ITEMS IN FRAME MAIN-FRAME = SUBSTR(LC_1, 2)
          SL_R2:LIST-ITEMS IN FRAME MAIN-FRAME = SUBSTR(LC_2, 2)
          SL_R3:LIST-ITEMS IN FRAME MAIN-FRAME = SUBSTR(LC_3, 2)
          SL_R4:LIST-ITEMS IN FRAME MAIN-FRAME = SUBSTR(LC_4, 2)
          SL_R5:LIST-ITEMS IN FRAME MAIN-FRAME = SUBSTR(LC_5, 2)
          SL_R6:LIST-ITEMS IN FRAME MAIN-FRAME = SUBSTR(LC_6, 2)
          SL_A1:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = SUBSTR(LC_1, 2)
          SL_A2:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = SUBSTR(LC_2, 2)
          SL_A3:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = SUBSTR(LC_3, 2)
          SL_A4:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = SUBSTR(LC_4, 2)
          SL_A5:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = SUBSTR(LC_5, 2)
          SL_A6:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = SUBSTR(LC_6, 2)
          LC_1 = ""
          LC_2 = ""
          LC_3 = ""
          LC_4 = ""
          LC_5 = ""
          LC_6 = "".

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


