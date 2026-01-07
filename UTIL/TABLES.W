&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-CODES NO-UNDO LIKE CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  TABLES.W
  Description:  System Tables & Codes Maintenance
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           TABLES
&SCOPED-DEFINE SUB-MODULE       CODES
&SCOPED-DEFINE MAIN-TABLE       TABLES
&SCOPED-DEFINE MAIN-KEY         TABLES.Tbl_Name
&SCOPED-DEFINE MAIN-LOG         TABLES.Tbl_Name
&SCOPED-DEFINE MAIN-WHERE       WHERE IF GL_DEVELOP THEN True ELSE TABLES.Tbl_Name < chr(255)
&SCOPED-DEFINE MAIN-BY-1        BY TABLES.Tbl_Name
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           TABLES.Tbl_Desc
&SCOPED-DEFINE M-DEL-MSG        "Table: " + {&MAIN-KEY} SKIP(1) ~
      "Note: All of its {&CHILD-TABLE} will be Deleted too!" SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no


&SCOPED-DEFINE CHILD-TABLE      CODES
&SCOPED-DEFINE CHILD-RELKEY     CODES.Tbl_Name
&SCOPED-DEFINE CHILD-KEY        CODES.Code
&SCOPED-DEFINE CHILD-LOG        CODES.Tbl_Name + "-" + CODES.Code
&SCOPED-DEFINE CHILD-WHERE      WHERE CODES.Tbl_Name = TABLES.Tbl_Name
&SCOPED-DEFINE CHILD-BY-1       BY CODES.Tbl_Name BY CODES.Code
&SCOPED-DEFINE CHILD-BY-2       BY CODES.Tbl_Name BY CODES.Eng_Full
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "Table: " + {&MAIN-KEY}  SKIP(1)~
                                " Code: " + {&CHILD-KEY} SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          CODES.Code_Status
&SCOPED-DEFINE CHILD-DISPLAY    TABLES.Picture

&SCOPED-DEFINE CAPS-LIST        TABLES.Tbl_Name, CODES.Code
&SCOPED-DEFINE MANDATORY-LIST   Tbl_Name Eng_Full Picture Code_Len Full_Len Short_Len
&SCOPED-DEFINE RETURN-LIST      TABLES.Modifiable, CODES.Code_Status, CODES.Protected


/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define & Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 1                       /* Disabled            */
       LC_ORDLST_MAIN        = "Table Name,1"
       LI_ORD_CHILD          = 2                       /* 2 Indexes for CHILD */
       LC_ORDLST_CHILD       = "Code,1,Description,2"
       LL_CHILD_ORDER        = True                    /* Primary Index */
       LL_CHILD_ORDER        = False                   /* User-Selected Index */
       .

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_TblList AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES TABLES

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW CODES.Code CODES.Eng_Full ~
CODES.Protected 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW CODES


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW TABLES.Tbl_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH TABLES NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH TABLES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW TABLES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW TABLES


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CODES.Code CODES.Code_Status CODES.Protected ~
CODES.Eng_Full CODES.Eng_Short CODES.Frn_Full CODES.Frn_Short ~
CODES.Arb_Full CODES.Arb_Short CODES.Repl_With CODES.WordIndex 
&Scoped-define ENABLED-TABLES CODES
&Scoped-define FIRST-ENABLED-TABLE CODES
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS TABLES.Tbl_Name CODES.Code TABLES.Picture ~
CODES.Code_Status CODES.Protected CODES.Eng_Full CODES.Eng_Short ~
CODES.Frn_Full CODES.Frn_Short CODES.Arb_Full CODES.Arb_Short ~
CODES.Repl_With 
&Scoped-define DISPLAYED-TABLES TABLES CODES
&Scoped-define FIRST-DISPLAYED-TABLE TABLES
&Scoped-define SECOND-DISPLAYED-TABLE CODES


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 TABLES.Tbl_Desc TABLES.Modifiable LL_CanDoIt ~
TABLES.Code_Len TABLES.Picture TABLES.Full_Len TABLES.Short_Len ~
TABLES.User_Level ORDER-FILL 
&Scoped-define List-2 TABLES.Tbl_Desc TABLES.Modifiable TABLES.Code_Len ~
TABLES.Picture TABLES.Full_Len TABLES.Short_Len TABLES.User_Level ~
TABLES.Units TABLES.Users 
&Scoped-define List-3 CODES.Code_Status CODES.Protected CODES.Eng_Full ~
CODES.Eng_Short CODES.Frn_Full CODES.Frn_Short CODES.Arb_Full ~
CODES.Arb_Short CODES.Repl_With 
&Scoped-define List-6 B_Load B_Save B_EmptyList B_AddToList ~
B_RemoveFromList B_ShowList 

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
     SIZE 116.2 BY 1.86.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.8 BY 1.86.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.4 BY 1.86.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 6.33.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 2.86.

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

DEFINE BUTTON B_AddToList 
     LABEL "+":L 
     SIZE 3.6 BY .86.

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

DEFINE BUTTON B_EmptyList 
     LABEL "C":L 
     SIZE 3.6 BY .86
     FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Load 
     IMAGE-UP FILE "icons\copy-u":U
     IMAGE-DOWN FILE "icons\copy-d":U
     IMAGE-INSENSITIVE FILE "icons\copy-h":U
     LABEL "Load table":L 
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

DEFINE BUTTON B_Reindex 
     IMAGE-UP FILE "icons\graph_u":U
     IMAGE-DOWN FILE "icons\graph_d":U
     IMAGE-INSENSITIVE FILE "icons\graph_h":U
     LABEL "Reindex":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_RemoveFromList 
     LABEL "-":L 
     SIZE 3.6 BY .86.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Search 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U
     LABEL "Search for Code":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ShowList 
     LABEL "=":L 
     SIZE 3.6 BY .86.

DEFINE VARIABLE LC_GoTo AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 31.6 BY 1.05 TOOLTIP "Enter Table Name"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 8 FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.6 BY 4.05.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE 4.8 BY 12.14.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.6 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_CanDoIt AS LOGICAL INITIAL no 
     LABEL "Can Update Codes":L 
     VIEW-AS TOGGLE-BOX
     SIZE 23.6 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_List AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY .81 TOOLTIP "List Exists?" NO-UNDO.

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
     SIZE 117.4 BY 1.81.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.4 BY 7.38.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.8 BY 3.76.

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
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      CODES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      TABLES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      CODES.Code FORMAT "X(20)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CODES.Eng_Full COLUMN-LABEL "English Description" FORMAT "X(47)":U
            COLUMN-FONT 4
      CODES.Protected COLUMN-LABEL "Prot?" FORMAT "yes/":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 80 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      TABLES.Tbl_Name FORMAT "X(27)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 31.6 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     TABLES.Tbl_Name AT ROW 1.24 COL 18.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 36.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     TABLES.Tbl_Desc AT ROW 2.48 COL 18.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 78.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TABLES.Modifiable AT ROW 2.48 COL 100.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY 1
          FGCOLOR 4 
     TABLES.Code_Len AT ROW 5.95 COL 29.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TABLES.Picture AT ROW 5.95 COL 69.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 29.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TABLES.Full_Len AT ROW 7.19 COL 29.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Full Desc. Length" FORMAT ">>9"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TABLES.Short_Len AT ROW 7.19 COL 69.2 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TABLES.User_Level AT ROW 9.86 COL 18.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "Level"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TABLES.Units AT ROW 11.1 COL 20.8 NO-LABEL
          VIEW-AS EDITOR
          SIZE 96.6 BY 2.71
          BGCOLOR 15 FGCOLOR 1 
     TABLES.Users AT ROW 13.86 COL 20.8 NO-LABEL
          VIEW-AS EDITOR
          SIZE 96.6 BY 2.71
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 17.24 COL 4.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.24 COL 20.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.24 COL 89
     BN_Prev_Main AT ROW 17.24 COL 94.6
     BN_Next_Main AT ROW 17.24 COL 100.2
     BN_Last_Main AT ROW 17.24 COL 105.8
     B_HELP_MAIN AT ROW 17.24 COL 112.4 HELP
          "Help"
     RECT-9 AT ROW 5.14 COL 2.4
     RECT-1 AT ROW 17 COL 2.4
     RECT-8 AT ROW 9.43 COL 2.2
     " Data Entry" VIEW-AS TEXT
          SIZE 16.2 BY 1.19 AT ROW 4.48 COL 51.6
          FGCOLOR 4 FONT 23
     " Security Access" VIEW-AS TEXT
          SIZE 22.4 BY 1.19 AT ROW 9 COL 48.4
          FGCOLOR 4 FONT 23
     "Units:" VIEW-AS TEXT
          SIZE 6.4 BY .81 AT ROW 11.1 COL 14.2
     "Users:" VIEW-AS TEXT
          SIZE 7.2 BY .81 AT ROW 13.86 COL 13.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.81 BY 19.29
         FONT 8
         TITLE "System Table":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.33 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.33 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.33 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.33 COL 20.6 HELP
          "Delete Selected Record"
     B_Reindex AT ROW 1.33 COL 29 HELP
          "Reindex Table"
     B_Search AT ROW 1.33 COL 35.8 HELP
          "Search for Code in Table"
     B_Load AT ROW 1.33 COL 41.2 HELP
          "Load Table to Disk"
     B_Save AT ROW 1.33 COL 46.6 HELP
          "Save Table to Disk"
     B_ORDER AT ROW 1.33 COL 96.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.33 COL 101.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.33 COL 107.4 HELP
          "Help"
     Btn_Done AT ROW 1.33 COL 113 HELP
          "Exit this Process"
     LC_GoTo AT ROW 3.19 COL 2.6 HELP
          "Enter Table Name to Seek" NO-LABEL DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 4.38 COL 2.6 HELP
          "Select System Table"
     CHILD-BRW AT ROW 4.38 COL 40
     B_EmptyList AT ROW 4.52 COL 35.2 HELP
          "Remove Table From List"
     B_AddToList AT ROW 5.52 COL 35.2 HELP
          "Add Table to List"
     B_RemoveFromList AT ROW 6.52 COL 35.2 HELP
          "Remove Table From List"
     B_ShowList AT ROW 7.52 COL 35.2 HELP
          "Show Tables List"
     LL_List AT ROW 8.52 COL 35.6
     TABLES.Tbl_Desc AT ROW 17.1 COL 18.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 59.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     TABLES.Modifiable AT ROW 17.1 COL 90.4
          VIEW-AS TOGGLE-BOX
          SIZE 15.6 BY 1.05
          FGCOLOR 1 FONT 4
     LL_CanDoIt AT ROW 18.29 COL 90.4
     TABLES.Code_Len AT ROW 18.33 COL 18.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     TABLES.Picture AT ROW 18.33 COL 34.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 43.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     TABLES.Full_Len AT ROW 19.57 COL 18.4 COLON-ALIGNED
          LABEL "Full Desc.Len" FORMAT ">>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     TABLES.Short_Len AT ROW 19.57 COL 52.2 COLON-ALIGNED
          LABEL "Short Desc.Len"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     TABLES.User_Level AT ROW 19.57 COL 72 COLON-ALIGNED
          LABEL "Req.Level"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     ORDER-FILL AT ROW 19.57 COL 88.4 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.1 COL 2.4
     RECT-22 AT ROW 4.38 COL 34.6
     MAIN-RECT AT ROW 16.86 COL 2.4
     " Codes" VIEW-AS TEXT
          SIZE 10 BY .81 AT ROW 3.43 COL 36
          FGCOLOR 4 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.4 BY 20.62
         FONT 8.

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
         AT COL 29.2 ROW 3.27
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     TABLES.Tbl_Name AT ROW 1.57 COL 11.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 35 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CODES.Code AT ROW 2.81 COL 11.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 35 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TABLES.Picture AT ROW 2.81 COL 69.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 35 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CODES.Code_Status AT ROW 4.71 COL 5
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY 1
          FGCOLOR 1 FONT 23
     CODES.Protected AT ROW 4.71 COL 99.8
          VIEW-AS TOGGLE-BOX
          SIZE 18 BY 1
          FGCOLOR 1 FONT 23
     CODES.Eng_Full AT ROW 7.43 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "English"
          VIEW-AS FILL-IN 
          SIZE 67.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Eng_Short AT ROW 7.43 COL 81.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 33.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Frn_Full AT ROW 8.67 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 67.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Frn_Short AT ROW 8.67 COL 81.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 33.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Arb_Full AT ROW 9.91 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 67.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Arb_Short AT ROW 9.91 COL 81.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 33.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Repl_With AT ROW 11.14 COL 11.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 29.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.WordIndex AT ROW 12.76 COL 13.8 NO-LABEL
          VIEW-AS EDITOR
          SIZE 105.2 BY 3.95
          FGCOLOR 4 
     B_OK_CHILD AT ROW 17.1 COL 4.4 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 17.1 COL 21.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 17.1 COL 88
     BN_Prev_Child AT ROW 17.1 COL 93.6
     BN_Next_Child AT ROW 17.1 COL 99.2
     BN_Last_Child AT ROW 17.1 COL 104.8
     B_HELP_CHILD AT ROW 17.1 COL 111.8 HELP
          "Help"
     RECT-2 AT ROW 16.86 COL 3
     RECT-7 AT ROW 1.24 COL 2.6
     RECT-5 AT ROW 4.24 COL 2.6
     RECT-4 AT ROW 4.24 COL 98.2
     RECT-6 AT ROW 6.24 COL 2.6
     "Full Description" VIEW-AS TEXT
          SIZE 18.8 BY .81 AT ROW 6.57 COL 13.4
     "Short Description" VIEW-AS TEXT
          SIZE 25.8 BY .81 AT ROW 6.57 COL 83.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.8 BY 19
         FONT 8
         TITLE "Code":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-CODES T "?" NO-UNDO ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "System Tables"
         COLUMN             = 17.2
         ROW                = 3.38
         HEIGHT             = 20.62
         WIDTH              = 121.4
         MAX-HEIGHT         = 20.62
         MAX-WIDTH          = 121.4
         VIRTUAL-HEIGHT     = 20.62
         VIRTUAL-WIDTH      = 121.4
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN CODES.Arb_Full IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN CODES.Arb_Short IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CODES-FORM".

/* SETTINGS FOR TOGGLE-BOX CODES.Code_Status IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN CODES.Eng_Full IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CODES.Eng_Short IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN CODES.Frn_Full IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN CODES.Frn_Short IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Picture IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CODES.Protected IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CODES.Repl_With IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Tbl_Name IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR CODES.WordIndex IN FRAME CHILD-UPDATE-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       CODES.WordIndex:HIDDEN IN FRAME CHILD-UPDATE-FRAME           = TRUE
       CODES.WordIndex:READ-ONLY IN FRAME CHILD-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_GoTo MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* SETTINGS FOR BUTTON B_AddToList IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_EmptyList IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "TABLES-MAIN".

/* SETTINGS FOR BUTTON B_Load IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_RemoveFromList IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_ShowList IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Code_Len IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN TABLES.Full_Len IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN LC_GoTo IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR TOGGLE-BOX LL_CanDoIt IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX TABLES.Modifiable IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN TABLES.Picture IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TABLES.Short_Len IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN TABLES.Tbl_Desc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TABLES.User_Level IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN TABLES.Code_Len IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Full_Len IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR TOGGLE-BOX TABLES.Modifiable IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Picture IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TABLES.Short_Len IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Tbl_Desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR TABLES.Units IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       TABLES.Units:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR EDITOR TABLES.Users IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       TABLES.Users:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN TABLES.User_Level IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = TABLES.Tbl_Name"
     _FldNameList[1]   > ims.CODES.Code
"CODES.Code" ? ? "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "English Description" "X(47)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CODES.Protected
"CODES.Protected" "Prot?" "yes/" "logical" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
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
     _TblList          = "ims.TABLES"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.TABLES.Tbl_Name
"TABLES.Tbl_Name" ? "X(27)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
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
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* Code */
DO:
   ASSIGN CODES.WordIndex:VISIBLE = GL_Develop.
   IF GL_Develop THEN
      ASSIGN CODES.WordIndex:SCREEN-VALUE = CODES.WordIndex.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Code */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* System Table */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ORDER-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON END-ERROR OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Cancel_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON GO OF FRAME ORDER-FRAME /* Set Order To */
DO:
  FRAME MAIN-FRAME:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON HELP OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Help_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Arb_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Arb_Full MAIN-WIN
ON LEAVE OF CODES.Arb_Full IN FRAME CHILD-UPDATE-FRAME /* Arabic */
DO:
   IF TABLES.Tbl_Name < "_" AND
      GC_APPLANG = "2" AND
      {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Description is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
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
   IF LC_FOCUS = "C" 
      THEN APPLY "ENTRY" TO CHILD-BRW IN FRAME MAIN-FRAME.
   {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_AddToList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_AddToList MAIN-WIN
ON CHOOSE OF B_AddToList IN FRAME MAIN-FRAME /* + */
DO:
   IF LOOKUP(TABLES.Tbl_Name, LC_TblList) = 0 THEN
      LC_TblList = LC_TblList + "," + TABLES.Tbl_Name.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclM.i}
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


&Scoped-define SELF-NAME B_EmptyList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_EmptyList MAIN-WIN
ON CHOOSE OF B_EmptyList IN FRAME MAIN-FRAME /* C */
DO:
   ASSIGN LC_TblList = "".
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Load MAIN-WIN
ON CHOOSE OF B_Load IN FRAME MAIN-FRAME /* Load table */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN LoadTable.
   LC_GoTo:SCREEN-VALUE = LC_GoTo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkM.i}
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


&Scoped-define SELF-NAME B_Reindex
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reindex MAIN-WIN
ON CHOOSE OF B_Reindex IN FRAME MAIN-FRAME /* Reindex */
DO:
    RUN lib\CheckTrn.p.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    FOR EACH CODES WHERE CODES.Tbl_Name = TABLES.Tbl_Name:
        ASSIGN CODES.WordIndex = "%" + CODES.Tbl_Name + "% " +
            (IF GC_APPLANG = "0" 
                THEN CODES.Eng_Full
                ELSE (IF GC_APPLANG = "1" 
                         THEN CODES.Frn_Full
                         ELSE CODES.Arb_Full)).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_RemoveFromList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_RemoveFromList MAIN-WIN
ON CHOOSE OF B_RemoveFromList IN FRAME MAIN-FRAME /* - */
DO:
   ASSIGN LI_Work = LOOKUP(TABLES.Tbl_Name, LC_TblList).
   IF LI_Work > 0 THEN DO:
      ASSIGN ENTRY(LI_Work,LC_TblList) = "\"
             LC_TblList = REPLACE(LC_TblList, ",\,", ",")
             LC_TblList = REPLACE(LC_TblList, ",\", "")
             LC_TblList = REPLACE(LC_TblList, "\,", ",").
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   IF LC_FOCUS = "M" THEN DO:
      RUN PrintTables.
      LC_GoTo:SCREEN-VALUE = LC_GoTo.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN SaveTable.
   LC_GoTo:SCREEN-VALUE = LC_GoTo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Search MAIN-WIN
ON CHOOSE OF B_Search IN FRAME MAIN-FRAME /* Search for Code */
DO:
   RUN help\Codes.w (TABLES.Tbl_Name, no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN DO:
      LC_Work = ENTRY(1, LC_Work).
      FIND CHILD-BUFFER WHERE CHILD-BUFFER.Tbl_Name = TABLES.Tbl_Name
                          AND CHILD-BUFFER.Code     = LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE CHILD-BUFFER THEN DO:
         REPOSITION CHILD-BRW TO RECID RECID(CHILD-BUFFER).
         APPLY "ENTRY" TO CHILD-BRW.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ShowList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ShowList MAIN-WIN
ON CHOOSE OF B_ShowList IN FRAME MAIN-FRAME /* = */
DO:
   LC_Work = (IF LC_TblList = "" THEN "Empty" ELSE SUBSTR(LC_TblList,2)).
   MESSAGE LC_Work SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Tables List Value".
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
      {incl\TM-DEL.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  {incl/tm-chent.i}
  ASSIGN FRAME CHILD-UPDATE-FRAME:HIDDEN = TRUE
         CODES.Code:SCREEN-VALUE IN FRAME CHILD-UPDATE-FRAME = ""
         CODES.Code:FORMAT IN FRAME CHILD-UPDATE-FRAME = TABLES.Picture
         CODES.Code:HELP IN FRAME CHILD-UPDATE-FRAME = "Code Value in Format " +
                                                       CAPS(TABLES.Picture)
         LC_WORK = (IF TABLES.Tbl_Name < "_" 
                       THEN "X(" + STRING(TABLES.Full_Len,"99") + ")"
                       ELSE "X(900)")
         Eng_Full:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
         Frn_Full:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
         Arb_Full:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
         LC_WORK = (IF TABLES.Tbl_Name < "_" 
                       THEN "X(" + STRING(TABLES.Short_Len,"99") + ")"
                       ELSE "X(900)")
         Eng_Short:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
         Frn_Short:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
         Arb_Short:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
         B_Reindex:SENSITIVE = GL_Develop /* AND (TABLES.Tbl_Name BEGINS "_") */ .
  DISABLE B_AddToList B_EmptyList B_RemoveFromList B_ShowList B_Load B_Save
          WITH FRAME MAIN-FRAME.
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
   IF GL_Develop THEN
      ASSIGN B_Add:SENSITIVE   = yes
             B_Edit:SENSITIVE  = yes
             B_Delete:SENSITIVE   = yes.
   ELSE
      ASSIGN B_Add:SENSITIVE  =  (ENTRY(3,B_Add:PRIVATE-DATA) = "1")
                                  AND LL_CanDoIt
             B_Edit:SENSITIVE = ((ENTRY(3,B_Edit:PRIVATE-DATA) = "1")
                                  AND NOT CODES.Protected) AND LL_CanDoIt
             B_Delete:SENSITIVE  = ((ENTRY(3,B_Delete:PRIVATE-DATA) = "1")
                                  AND NOT CODES.Protected) AND LL_CanDoIt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON LEAVE OF CODES.Code IN FRAME CHILD-UPDATE-FRAME /* Code */
DO:
   &SCOPED-DEFINE CHILD-UNIQUE CHILD-BUFFER.Tbl_Name = CODES.Tbl_Name AND ~
                               CHILD-BUFFER.Code     = {&SELF-NAME}:SCREEN-VALUE

   {incl\TM-CUniq.i}

   &UNDEFINE CHILD-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Code_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code_Status MAIN-WIN
ON ENTRY OF CODES.Code_Status IN FRAME CHILD-UPDATE-FRAME /* Active */
DO:
   CODES.Protected:SENSITIVE = GL_Develop.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code_Status MAIN-WIN
ON RETURN OF CODES.Code_Status IN FRAME CHILD-UPDATE-FRAME /* Active */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Eng_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Full MAIN-WIN
ON LEAVE OF CODES.Eng_Full IN FRAME CHILD-UPDATE-FRAME /* English */
DO:
   IF TABLES.Tbl_Name < "_" AND
      GC_APPLANG = "0" AND
      {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Description is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Frn_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Frn_Full MAIN-WIN
ON LEAVE OF CODES.Frn_Full IN FRAME CHILD-UPDATE-FRAME /* French */
DO:
   IF TABLES.Tbl_Name < "_" AND
      GC_APPLANG = "1" AND
      {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Description is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_GoTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoTo MAIN-WIN
ON ANY-PRINTABLE OF LC_GoTo IN FRAME MAIN-FRAME
DO:
  RUN SeekTable. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoTo MAIN-WIN
ON BACKSPACE OF LC_GoTo IN FRAME MAIN-FRAME
DO:
  RUN SeekTable.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoTo MAIN-WIN
ON LEAVE OF LC_GoTo IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_GoTo.
   IF LC_GoTo <> "" THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Tbl_Name = LC_GoTo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Tbl_Name BEGINS LC_GoTo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE MAIN-BUFFER THEN DO:
            MESSAGE "Table:" CAPS(LC_GoTo) "Not Found, and" SKIP
                    "No Table Starts with" CAPS(LC_GoTo) "was Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO MAIN-BRW.
            RETURN.
         END.
      END.
      MAIN-REC = RECID(MAIN-BUFFER).
      REPOSITION MAIN-BRW TO RECID MAIN-REC.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CanDoIt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CanDoIt MAIN-WIN
ON VALUE-CHANGED OF LL_CanDoIt IN FRAME MAIN-FRAME /* Can Update Codes */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_List
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_List MAIN-WIN
ON VALUE-CHANGED OF LL_List IN FRAME MAIN-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON + OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_AddToList:SENSITIVE THEN APPLY "CHOOSE" TO B_AddToList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON - OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_RemoveFromList:SENSITIVE THEN APPLY "CHOOSE" TO B_RemoveFromList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON = OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_ShowList:SENSITIVE THEN APPLY "CHOOSE" TO B_ShowList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
     {incl\TM-DEL.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   ASSIGN B_Reindex:SENSITIVE = no.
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
  RUN CHK-SECURITY.
  LL_List = (LC_TblList <> "").
  IF NOT GL_Develop THEN
     DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
  ELSE DO:
     ENABLE  {&LIST-6} WITH FRAME MAIN-FRAME.
     DISABLE B_RemoveFromList WITH FRAME MAIN-FRAME.
     IF NOT LL_List THEN
        DISABLE B_EmptyList 
                B_ShowList 
                WITH FRAME MAIN-FRAME.
     IF LOOKUP(TABLES.Tbl_Name, LC_TblList) > 0 THEN DO:
        ENABLE  B_RemoveFromList WITH FRAME MAIN-FRAME.
        DISABLE B_AddToList      WITH FRAME MAIN-FRAME.
     END.
     ELSE DO:
        DISABLE B_RemoveFromList WITH FRAME MAIN-FRAME.
        ENABLE  B_AddToList      WITH FRAME MAIN-FRAME.
     END.
  END.
  DISPLAY LL_CanDoIt LL_List
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME TABLES.Modifiable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TABLES.Modifiable MAIN-WIN
ON RETURN OF TABLES.Modifiable IN FRAME MAIN-UPDATE-FRAME /* Modifiable */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME TABLES.Modifiable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TABLES.Modifiable MAIN-WIN
ON VALUE-CHANGED OF TABLES.Modifiable IN FRAME MAIN-FRAME /* Modifiable */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Protected
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Protected MAIN-WIN
ON RETURN OF CODES.Protected IN FRAME CHILD-UPDATE-FRAME /* Protected */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME TABLES.Tbl_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TABLES.Tbl_Desc MAIN-WIN
ON LEAVE OF TABLES.Tbl_Desc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TABLES.Tbl_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TABLES.Tbl_Name MAIN-WIN
ON LEAVE OF TABLES.Tbl_Name IN FRAME MAIN-UPDATE-FRAME /* Table */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Tbl_Name = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUNIQ.i}
   {incl\NotEmpty.i}
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TABLES.Units
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TABLES.Units MAIN-WIN
ON HELP OF TABLES.Units IN FRAME MAIN-UPDATE-FRAME /* Dep. List */
OR "MOUSE-SELECT-DBLCLICK" OF {&SELF-NAME} IN FRAME MAIN-UPDATE-FRAME
DO:
  &SCOPED-DEFINE MULTIPLE-SEL
  {incl\FldHelp.i "help\Unit_IDm.w('A',True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TABLES.Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TABLES.Users MAIN-WIN
ON HELP OF TABLES.Users IN FRAME MAIN-UPDATE-FRAME /* Users List */
OR "MOUSE-SELECT-DBLCLICK" OF {&SELF-NAME} IN FRAME MAIN-UPDATE-FRAME
DO:
  &SCOPED-DEFINE MULTIPLE-SEL
  {incl\FldHelp.i "help\User_IDm.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN CHILD-BRW:NUM-LOCKED-COLUMNS = 1
       LL_CanDoIt = GL_Develop.

OPEN QUERY MAIN-BRW
     FOR EACH TABLES
         {&MAIN-WHERE} NO-LOCK.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{incl\Void.msc}                     /* MAIN  Table SPECIAL Code - Void file */
{\dqprog\util\codes.csc}            /* CHILD Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHK-SECURITY MAIN-WIN 
PROCEDURE CHK-SECURITY :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  /*
  MESSAGE "Before:" SKIP(1)
          "UserID:" GC_UserID SKIP
          "-Level:" GI_UserLevel SKIP
          "-Dept.:" GC_UserDept  SKIP
          "-Units:" GC_UserUnits SKIP
          "Develp?" GL_Develop   SKIP
          "Admini?" GL_Admin     SKIP(1)
          "Tbl-Lvl:" TABLES.User_Level SKIP
          "T-Users:" TABLES.Users SKIP
          "T-Units:" TABLES.Units SKIP(1)
          "CanDoIt?" LL_CanDoIt. */

  IF GL_Develop
  THEN LL_CanDoIt = yes.
  ELSE DO:
     LL_CanDoIt = yes.
     IF NOT TABLES.Modifiable OR
        (GI_UserLevel < TABLES.User_Level) OR
        NOT CAN-DO(TABLES.Users, GC_UserID) THEN
        LL_CanDoIt = no.
     ELSE DO:
        IF NOT CAN-DO(TABLES.Units, GC_UserDept) THEN DO:
           LL_CanDoIt = no.
           IF GC_UserUnits = "*"  THEN
              LL_CanDoIt = yes.
           ELSE DO:
              IF GC_UserUnits <> "" THEN 
                 CHECK-DEPTS:
                 DO LI_Work = 1 TO NUM-ENTRIES(GC_UserUnits):
                    LC_Work = ENTRY(LI_Work, GC_UserUnits).
                    IF CAN-DO(TABLES.Units, LC_Work) THEN DO:
                       LL_CanDoIt = yes.
                       LEAVE CHECK-DEPTS.
                    END.
                 END.
           END.
        END.
     END.
  END.
  /*
  MESSAGE "After:" SKIP(1)
          "UserID:" GC_UserID SKIP
          "-Level:" GI_UserLevel SKIP
          "-Dept.:" GC_UserDept  SKIP
          "-Units:" GC_UserUnits SKIP
          "Develp?" GL_Develop   SKIP
          "Admini?" GL_Admin     SKIP(1)
          "Tbl-Lvl:" TABLES.User_Level SKIP
          "T-Users:" TABLES.Users SKIP
          "T-Units:" TABLES.Units SKIP(1)
          "CanDoIt?" LL_CanDoIt. */
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code CODES.Code_Status CODES.Protected CODES.Eng_Full 
          CODES.Eng_Short CODES.Frn_Full CODES.Frn_Short CODES.Arb_Full 
          CODES.Arb_Short CODES.Repl_With 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TABLES THEN 
    DISPLAY TABLES.Tbl_Name TABLES.Picture 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CODES.Code CODES.Code_Status CODES.Protected CODES.Eng_Full 
         CODES.Eng_Short CODES.Frn_Full CODES.Frn_Short CODES.Arb_Full 
         CODES.Arb_Short CODES.Repl_With CODES.WordIndex B_OK_CHILD 
         B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY LC_GoTo LL_List LL_CanDoIt ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TABLES THEN 
    DISPLAY TABLES.Tbl_Desc TABLES.Modifiable TABLES.Code_Len TABLES.Picture 
          TABLES.Full_Len TABLES.Short_Len TABLES.User_Level 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Reindex B_Search B_Load B_Save B_ORDER 
         B_Reports B_HELP Btn_Done LC_GoTo MAIN-BRW CHILD-BRW B_EmptyList 
         B_AddToList B_RemoveFromList B_ShowList LL_List TABLES.Modifiable 
         LL_CanDoIt 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE TABLES THEN 
    DISPLAY TABLES.Tbl_Name TABLES.Tbl_Desc TABLES.Modifiable TABLES.Code_Len 
          TABLES.Picture TABLES.Full_Len TABLES.Short_Len TABLES.User_Level 
          TABLES.Units TABLES.Users 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE TABLES.Tbl_Name TABLES.Tbl_Desc TABLES.Modifiable TABLES.Code_Len 
         TABLES.Picture TABLES.Full_Len TABLES.Short_Len TABLES.User_Level 
         TABLES.Units TABLES.Users B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN RECT-1 RECT-8 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadTable MAIN-WIN 
PROCEDURE LoadTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName    AS CHAR       NO-UNDO.
DEF VAR DirName     AS CHAR       NO-UNDO.
DEF VAR OK_Pressed  AS LOG        NO-UNDO.
DEF VAR LI_Deleted  AS INT        NO-UNDO.
DEF VAR LI_Created  AS INT        NO-UNDO.
DEF VAR LI_Replaced AS INT        NO-UNDO.
DEF VAR LI_Errors   AS INT        NO-UNDO.
DEF VAR LL_LoadFile AS LOG        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_GoTo:SCREEN-VALUE = "Loading File...".
   IF CAN-FIND(FIRST T-CODES WHERE T-CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK) THEN DO:
      LL_Work = ?.
      MESSAGE "    Load from Already Loaded File?" SKIP(1)
              "(a NO Answer will Load Another File)" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
        TITLE "Please Select Option..."
       UPDATE LL_Work.
      IF LL_Work = ? THEN RETURN "ERROR".
      LL_LoadFile = NOT LL_Work.
   END.
   ELSE DO:
      LL_LoadFile = yes.
   END.
   IF LL_LoadFile THEN DO:
      ASSIGN DirName  = "C:\" + GC_CoDir + "\Tables"
             FileName = REPLACE(TABLES.Tbl_Name, " ", "")
             FileName = REPLACE(FileName, ".", "")
             FileName = REPLACE(FileName, "?", "")
             FileName = REPLACE(FileName, "*", "")
             FileName = REPLACE(FileName, "/", "")
             FileName = REPLACE(FileName, "\", "")
             FileName = REPLACE(FileName, ",", "")
             FileName = REPLACE(FileName, "*", "") + ".d".
      SYSTEM-DIALOG GET-FILE FileName
                    TITLE "Choose System Table File"
                    FILTERS "Saved Tables (*.d)"  "*.d"
                    INITIAL-DIR DirName
                    RETURN-TO-START-DIR
                    DEFAULT-EXTENSION "*.d"
                    MUST-EXIST
                    UPDATE OK_Pressed
                 IN WINDOW MAIN-WIN.
      IF NOT OK_Pressed THEN RETURN "ERROR".
      IF FileName = "" THEN RETURN "ERROR".
      FOR EACH T-CODES:
          DELETE T-CODES.
      END.
      INPUT FROM VALUE(FileName).
      REPEAT:
         CREATE T-CODES.
         IMPORT T-CODES.
      END.
      INPUT CLOSE.
      FIND FIRST T-CODES NO-ERROR.
      IF AVAILABLE T-CODES AND T-CODES.Tbl_Name = "" THEN
         DELETE T-CODES.
   END.

   ASSIGN LI_Work = 0  LI_Deleted = 0 LI_Created = 0 LI_Replaced = 0 LI_Errors = 0
          LL_Work = ?.

   FOR EACH T-CODES WHERE T-CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1.
   END.
   IF LI_Work = 0 THEN DO:
      MESSAGE "Loaded file:" FileName "Contains 0 Records for" SKIP
              "Table:" TABLES.Tbl_Name "-" TABLES.Tbl_Desc SKIP(1)
              "       Operation was Aborted!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   MESSAGE "Loaded File:" FileName "Contains" LI_Work "Records for" SKIP
           "Table:" TABLES.Tbl_Name "-" TABLES.Tbl_Desc SKIP(1)
           "Would you like to Replace ALL Codes by the New Ones?" SKIP(1)
           "Note: a NO Answer will ONLY ADD Non-Existing Codes" SKIP
           "        and REPLACE Existing Codes." SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
     TITLE "Please Select Option..."
    UPDATE LL_Work.
   IF LL_Work = ? THEN DO:
      MESSAGE "Operation was Cancelled!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   IF LL_Work THEN DO:
      FOR EACH CHILD-BUFFER WHERE CHILD-BUFFER.Tbl_Name = TABLES.Tbl_Name:
          ASSIGN LI_Deleted = LI_Deleted + 1.
          DELETE CHILD-BUFFER.
      END.
   END.
   FOR EACH T-CODES WHERE T-CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK:
       FIND CODES WHERE CODES.Tbl_Name = TABLES.Tbl_Name
                    AND CODES.Code     = T-CODES.Code EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE CODES THEN DO:
          IF LOCKED CODES THEN DO:
             MESSAGE "Code: " T-CODES.Code "of Table:" TABLES.Tbl_Name SKIP(1)
                     "is LOCKED by Another User - It'll be Skipped!" SKIP(1)
                VIEW-AS ALERT-BOX WARNING.
             LI_Errors = LI_Errors + 1.
             NEXT.
          END.
          CREATE CODES.
          ASSIGN LI_Created = LI_Created + 1.
       END.
       ELSE DO:
          ASSIGN LI_Replaced = LI_Replaced + 1.
       END.
       BUFFER-COPY T-CODES
                TO   CODES.
   END.
   MESSAGE "Table:" TABLES.Tbl_Name "was Updated." SKIP(1)
           "   #Created Records:" LI_Created SKIP
           "   #Updated Records:" LI_Replaced SKIP
           "   #Deleted Records:" LI_Deleted SKIP
           "   #Errors:" LI_Errors SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   \dqprog\util\OQ-Codes.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintTables MAIN-WIN 
PROCEDURE PrintTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR TableList    AS CHAR       NO-UNDO.
DEF VAR LC_Title     AS CHAR       NO-UNDO.
DEF VAR LC_Errors    AS CHAR       NO-UNDO.
DEF VAR i            AS INT        NO-UNDO.
DEF VAR LC_NotFound  AS CHAR       NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_GoTo:SCREEN-VALUE = "Printing Table(s)..."
          TableList  = (IF LC_TblList = "" THEN TABLES.Tbl_Name ELSE SUBSTR(LC_TblList,2))
          LC_Errors  = ""
          LC_Title   = "".
   IF GL_Develop THEN DO:
      RUN util\InpChar.w ("Table Name(s)",
                          "Printing Table(s) ...",
                          "X(2000)",
                          "Enter Table Names to Print, using a Comma to Seperate Table Names." +
                          CRLF + "Enter * to Print ALL Tables, or any String ending with * to Print All Tables Starting with your Entry.",
                          INPUT-OUTPUT TableList,
                          INPUT-OUTPUT LL_Work).
      IF LL_Work THEN RETURN "ERROR".
      IF TableList = "" THEN DO:
         MESSAGE "You must Enter at least a Table Name!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF TableList = "*" THEN DO:
         TableList = "".
         FOR EACH MAIN-BUFFER NO-LOCK:
             TableList = TableList + "," + MAIN-BUFFER.Tbl_Name.
         END.
         ASSIGN TableList = SUBSTR(TableList,2)
                LC_Errors = "ALL TABLES will be Printed.".
      END.
      ELSE DO:
         IF INDEX(TableList,"*") > 0 THEN DO:
            LI_Work = LENGTH(TRIM(TableList)).
             IF SUBSTR(TableList,LI_Work,1) <> "*" OR
               INDEX(TableList,"*") <> LI_Work THEN DO:
               MESSAGE "The (*) must be the Last Character of your Entry!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            ASSIGN LC_Work = SUBSTR(TableList,1, (LI_Work - 1))
                   TableList = "".
            FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Tbl_Name BEGINS LC_Work NO-LOCK:
                TableList = TableList + "," + MAIN-BUFFER.Tbl_Name.
            END.
            ASSIGN TableList = SUBSTR(TableList,2)
                   LC_TblList = "," + TableList
                   LC_Errors = "The following Tables:" + CRLF + 
                                REPLACE(TableList,",", ", ") + CRLF + "will be Printed - Would you like to Proceed?".
         END.
         ELSE DO:
            /* A List of Tables was Entered */
            IF NUM-ENTRIES(TableList) > 1 THEN DO:
               ASSIGN LC_Errors = ""
                      LC_NotFound = "".
               DO i = 1 TO NUM-ENTRIES(TableList):
                  ASSIGN LC_Work = TRIM(ENTRY(i, TableList)).
                  FIND MAIN-BUFFER WHERE MAIN-BUFFER.Tbl_Name = LC_Work NO-LOCK NO-ERROR.
                  IF AVAILABLE MAIN-BUFFER THEN DO:
                     IF LOOKUP(LC_Work,LC_Errors) = 0 THEN
                        ASSIGN LC_Errors = LC_Errors + "," + LC_Work.
                  END.
                  ELSE 
                     ASSIGN LC_NotFound = LC_NotFound + "," + LC_Work.
               END.
               ASSIGN LC_Errors   = (IF LC_Errors <> ""   THEN SUBSTR(LC_Errors,2) ELSE "")
                      LC_NotFound = (IF LC_NotFound <> "" THEN SUBSTR(LC_NotFound,2) ELSE "").
               IF LC_NotFound <> "" THEN DO:
                  MESSAGE "The Following Tables:" SKIP(1)
                          LC_NotFound SKIP(1)
                          "were Not Found in Tables, and will Not be Printed." SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
               END.
               ASSIGN TableList = LC_Errors
                      LC_Errors = "The following Tables:" + CRLF + 
                                   REPLACE(TableList,",", ", ") + CRLF + "will be Printed - Would you like to Proceed?".
               IF TableList = "" THEN DO:
                  MESSAGE "All Entered Tables were Not Found," SKIP
                          "therefore, Nothing will be Printed!" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  RETURN "ERROR".
               END.
            END.
         END.
      END.
      IF LC_Errors <> "" THEN DO:
         RUN util\InpChar.w ("Report Title",
                             "Printing Table(s) Report under Title...",
                             "X(80)",
                             "Enter Title of Report where following Tables are Printed:" + 
                             CRLF + TableList,
                             INPUT-OUTPUT LC_Title,
                             INPUT-OUTPUT LL_Work).
         IF LL_Work THEN RETURN "ERROR".
         LL_Work = no.
         MESSAGE "Report Title:" LC_Title SKIP(1)
                 LC_Errors SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN "ERROR".
      END.
   END.
   RUN reports\R-Tables.p (TableList, LC_Title).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveTable MAIN-WIN 
PROCEDURE SaveTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR TableList  AS CHAR       NO-UNDO.
DEF VAR LC_Errors  AS CHAR       NO-UNDO.
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR DirName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.
DEF VAR i          AS INT        NO-UNDO.
DEF VAR LI_Tables  AS INT        NO-UNDO.
DEF VAR LI_Records AS INT        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_GoTo:SCREEN-VALUE = "Saving Table(s)..."
          TableList  = (IF LC_TblList = "" THEN TABLES.Tbl_Name ELSE SUBSTR(LC_TblList,2))
          LI_Tables  = 0
          LI_Records = 0
          LC_Errors  = "".
   RUN util\InpChar.w ("Table Name(s)",
                       "Saving Table(s) to Disk File...",
                       "X(2000)",
                       "Enter Table Names to Save, using a Comma to Seperate Table Names." +
                       CRLF + "Enter * to Save ALL Tables, or any String ending with * to Save All Tables Starting with your Entry.",
                       INPUT-OUTPUT TableList,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
   IF TableList = "" THEN DO:
      MESSAGE "You must Enter at least a Table Name!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF TableList = "*" THEN DO:
      TableList = "".
      FOR EACH MAIN-BUFFER NO-LOCK:
          TableList = TableList + "," + MAIN-BUFFER.Tbl_Name.
      END.
      ASSIGN TableList = SUBSTR(TableList,2)
             LC_Errors = "ALL TABLES will be Saved.".
   END.
   IF INDEX(TableList,"*") > 0 THEN DO:
      LI_Work = LENGTH(TRIM(TableList)).
      IF SUBSTR(TableList,LI_Work,1) <> "*" OR
         INDEX(TableList,"*") <> LI_Work THEN DO:
         MESSAGE "The (*) must be the Last Character of your Entry!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      ASSIGN LC_Work = SUBSTR(TableList,1, (LI_Work - 1))
             TableList = "".
      FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Tbl_Name BEGINS LC_Work NO-LOCK:
          TableList = TableList + "," + MAIN-BUFFER.Tbl_Name.
      END.
      ASSIGN TableList = SUBSTR(TableList,2)
             LC_TblList = "," + TableList
             LC_Errors = "The following Tables:" + CRLF + 
                          REPLACE(TableList,",", ", ") + CRLF + "will be Saved.".
   END.
   IF LC_Errors <> "" THEN DO:
      MESSAGE LC_Errors SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      LC_Errors = "".
   END.
   ASSIGN DirName  = "C:\" + GC_CoDir + "\Tables"
          FileName = "".
   IF NUM-ENTRIES(TableList) = 1 THEN
      ASSIGN FileName = REPLACE(TABLES.Tbl_Name, " ", "")
          FileName = REPLACE(FileName, ".", "")
          FileName = REPLACE(FileName, "?", "")
          FileName = REPLACE(FileName, "*", "")
          FileName = REPLACE(FileName, "/", "")
          FileName = REPLACE(FileName, "\", "")
          FileName = REPLACE(FileName, ",", "")
          FileName = REPLACE(FileName, "*", "") + ".d".
   DO WHILE True:
      SYSTEM-DIALOG GET-FILE FileName
                    TITLE   "Save Table as..."
                    FILTERS "Saved Tables (*.d)"  "*.d"
                    DEFAULT-EXTENSION "d"
                    INITIAL-DIR DirName
                    RETURN-TO-START-DIR
                    ASK-OVERWRITE
                    SAVE-AS
                    UPDATE OK_Pressed
                 IN WINDOW MAIN-WIN.
      IF OK_Pressed THEN DO:
         OUTPUT TO Value(FileName).
         DO i = 1 TO NUM-ENTRIES(TableList):
            ASSIGN LC_Work = ENTRY(i,TableList).
            FIND MAIN-BUFFER WHERE MAIN-BUFFER.Tbl_Name = LC_Work NO-LOCK NO-ERROR.
            IF AVAILABLE MAIN-BUFFER THEN DO:
               ASSIGN LI_Tables = LI_Tables + 1.
               FOR EACH CODES WHERE CODES.Tbl_Name = LC_Work NO-LOCK:
                   LI_Records = LI_Records + 1.
                   EXPORT CODES.
               END.
            END.
            ELSE DO:
               LC_Errors = LC_Errors + "," + LC_Work.
            END.
         END.
         OUTPUT CLOSE.
         LC_Errors = (IF LC_Errors <> ""
                         THEN "The Following Tables: " + CRLF + SUBSTR(LC_Errors,2) + CRLF + "were NOT FOUND in TABLES!" + CRLF
                         ELSE "").
         MESSAGE "Saved" LI_Tables "Table(s) to File:" FileName SKIP(1)
                 LI_Records "Records were Copied." SKIP(1)
                 LC_Errors SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         LEAVE.
      END.
      ELSE RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SeekTable MAIN-WIN 
PROCEDURE SeekTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_GoTo = LC_GoTo:SCREEN-VALUE.
   FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Tbl_Name BEGINS LC_GoTo NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(MAIN-BUFFER).
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) OR
     (LC_FOCUS = "C" AND CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

