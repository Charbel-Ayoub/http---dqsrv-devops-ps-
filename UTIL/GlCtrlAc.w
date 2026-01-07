&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  TABLES.W
  Description:  G/L Accounts
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  01/04/98 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           GL-ACC
&SCOPED-DEFINE SUB-MODULE       CODES
&SCOPED-DEFINE MAIN-TABLE       TABLES
&SCOPED-DEFINE MAIN-KEY         TABLES.Tbl_Name
&SCOPED-DEFINE MAIN-LOG         TABLES.Tbl_Name
&SCOPED-DEFINE MAIN-WHERE       WHERE TABLES.Tbl_Name BEGINS "_GL-" 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           TABLES.Tbl_Desc
&SCOPED-DEFINE M-DEL-MSG        "Category: " + {&MAIN-KEY} SKIP(1) ~
      "Note: All of its {&CHILD-TABLE} will be Deleted too!" SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      False
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no


&SCOPED-DEFINE CHILD-TABLE      CODES
&SCOPED-DEFINE CHILD-RELKEY     CODES.Tbl_Name
&SCOPED-DEFINE CHILD-KEY        CODES.Code
&SCOPED-DEFINE CHILD-LOG        CODES.Tbl_Name + "-" + CODES.Code
&SCOPED-DEFINE CHILD-WHERE      WHERE CODES.Tbl_Name = TABLES.Tbl_Name
&SCOPED-DEFINE CHILD-BY-1       BY CODES.Tbl_Name BY CODES.Code
&SCOPED-DEFINE CHILD-BY-2       BY CODES.Tbl_Name BY CODES.Eng_Full
&SCOPED-DEFINE CHILD-ADD-ONE    True
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "Category: " + {&M-DESC}  SKIP(1)~
                                "Account: " + {&CHILD-KEY} SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          CODES.Eng_Full
&SCOPED-DEFINE CHILD-DISPLAY    TABLES.Tbl_Desc LC_AcNo LC_Chart

&SCOPED-DEFINE CAPS-LIST        CODES.Code
&SCOPED-DEFINE MANDATORY-LIST   Eng_Full, Eng_Short
&SCOPED-DEFINE RETURN-LIST      CODES.Frn_Short, CODES.Repl_With


/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define & Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1"
       LI_ORD_CHILD          = 2                       /* 2 Indexes for CHILD */
       LC_ORDLST_CHILD       = "Account,1,Description,2"
       LL_CHILD_ORDER        = True                    /* Primary Index */
       LL_CHILD_ORDER        = False                   /* User-Selected Index */
       .

/* APPLICATION LOCAL VARIABLES:                                               */

DEF TEMP-TABLE T-BRANCH NO-UNDO LIKE BRANCH.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME BRANCH-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-BRANCH CODES TABLES

/* Definitions for BROWSE BRANCH-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-BRANCH-BRW T-BRANCH.Br_Code T-BRANCH.Eng_Desc T-BRANCH.Frn_Desc   
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRANCH-BRW T-BRANCH.Frn_Desc   
&Scoped-define FIELD-PAIRS-IN-QUERY-BRANCH-BRW~
 ~{&FP1}Frn_Desc ~{&FP2}Frn_Desc ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-BRANCH-BRW T-BRANCH no
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-BRANCH-BRW T-BRANCH
&Scoped-define SECOND-ENABLED-TABLE-IN-QUERY-BRANCH-BRW no
&Scoped-define SELF-NAME BRANCH-BRW
&Scoped-define OPEN-QUERY-BRANCH-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-BRANCH NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRANCH-BRW T-BRANCH
&Scoped-define FIRST-TABLE-IN-QUERY-BRANCH-BRW T-BRANCH


/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW CODES.Code CODES.Eng_Full ~
IF (CODES.Eng_Short =  "" ) THEN ("/Branch") ELSE ( STRING (CODES.Eng_Short,"99-999-99.9") ) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW CODES


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW SUBSTRING (TABLES.Tbl_Name,5) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH TABLES ~
      WHERE TABLES.Tbl_Name BEGINS "_GL-" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW TABLES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW TABLES


/* Definitions for FRAME CHILD-UPDATE-FRAME                             */

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CODES.Code CODES.Eng_Full CODES.Repl_With ~
CODES.Frn_Short CODES.Eng_Short 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Code ~{&FP2}Code ~{&FP3}~
 ~{&FP1}Eng_Full ~{&FP2}Eng_Full ~{&FP3}~
 ~{&FP1}Eng_Short ~{&FP2}Eng_Short ~{&FP3}
&Scoped-define ENABLED-TABLES CODES
&Scoped-define FIRST-ENABLED-TABLE CODES
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS TABLES.Tbl_Name TABLES.Tbl_Desc CODES.Code ~
CODES.Eng_Full CODES.Repl_With CODES.Frn_Short CODES.Eng_Short 
&Scoped-Define DISPLAYED-OBJECTS LC_AcNo LC_Chart 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 TABLES.Tbl_Desc ORDER-FILL 
&Scoped-define List-2 TABLES.Tbl_Desc TABLES.Modifiable TABLES.Code_Len ~
TABLES.Picture TABLES.Full_Len TABLES.Short_Len TABLES.User_Level ~
TABLES.Units TABLES.Users 
&Scoped-define List-3 CODES.Eng_Full CODES.Repl_With CODES.Frn_Short ~
CODES.Eng_Short 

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

DEFINE VARIABLE LC_AcNo AS CHARACTER FORMAT "99-999-99.9":U 
     LABEL "G/L a/c No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Chart AS CHARACTER FORMAT "X(256)":U 
     LABEL "G/L Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 67.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 1.86.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 16.38
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 1.48
     FGCOLOR 9 .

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
     IMAGE-UP FILE "icons\edit_u":U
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

DEFINE VARIABLE FILL-IN-3 AS CHARACTER FORMAT "X(256)":U INITIAL " System Control G/L Accounts" 
     VIEW-AS FILL-IN 
     SIZE 42.6 BY 1.29
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_ChartName AS CHARACTER FORMAT " X(70)":U 
     LABEL "G/L Name" 
      VIEW-AS TEXT 
     SIZE 75.8 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_GLNO AS CHARACTER FORMAT " 99.999.99.9":U 
     LABEL "G/L No" 
      VIEW-AS TEXT 
     SIZE 17.2 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
     LABEL "Order" 
      VIEW-AS TEXT 
     SIZE 28 BY .62
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Foreign C/Y", "CY",
"Local C/Y Only", "LC",
"By Branch (Local C/Y)", "PRD"
     SIZE 25.8 BY 2.57 TOOLTIP "Control A/c Type"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 4.38
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-93
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.2 BY 3.1.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.4 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_3rdParty AS LOGICAL INITIAL no 
     LABEL "Third-Party Accounts":L 
     VIEW-AS TOGGLE-BOX
     SIZE 23.8 BY .62 TOOLTIP "With 3rd-Party A/c?"
     FGCOLOR 9 FONT 4 NO-UNDO.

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
DEFINE QUERY BRANCH-BRW FOR 
      T-BRANCH SCROLLING.

DEFINE QUERY CHILD-BRW FOR 
      CODES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      TABLES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRANCH-BRW MAIN-WIN _FREEFORM
  QUERY BRANCH-BRW DISPLAY
      T-BRANCH.Br_Code COLUMN-LABEL "Branch" FORMAT "   X" COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
     T-BRANCH.Eng_Desc COLUMN-LABEL " Insurance Branch" FORMAT "X(40)"
            COLUMN-FONT 4
     T-BRANCH.Frn_Desc COLUMN-LABEL "G/L Account" FORMAT "XX-XXX"
  ENABLE
      T-BRANCH.Frn_Desc HELP "G/L Account no."
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 67.6 BY 9.52
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "G/L a/c by Insurance Branch".

DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      CODES.Code COLUMN-LABEL "A/c Code" FORMAT "X(29)" COLUMN-FONT 4
      CODES.Eng_Full COLUMN-LABEL "Description" FORMAT "X(45)"
            COLUMN-FGCOLOR 9 COLUMN-FONT 4
      IF (CODES.Eng_Short =  "" ) THEN ("/Branch") ELSE ( STRING (CODES.Eng_Short,"99-999-99.9") ) COLUMN-LABEL "G/L Account" FORMAT "X(13)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 93.8 BY 13.86
         BGCOLOR 15 FGCOLOR 4 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      SUBSTRING (TABLES.Tbl_Name,5) COLUMN-LABEL "Category" FORMAT "X(20)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 24.8 BY 13.86
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "G/L Categories".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHILD-UPDATE-FRAME
     TABLES.Tbl_Name AT ROW 1.38 COL 13.2 COLON-ALIGNED
          LABEL "Category"
          VIEW-AS FILL-IN NATIVE 
          SIZE 30.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     TABLES.Tbl_Desc AT ROW 1.38 COL 44.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 71.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     CODES.Code AT ROW 2.81 COL 21.8 COLON-ALIGNED HELP
          "Control A/c Code" DEBLANK  AUTO-RETURN 
          LABEL "Control &A/c Code"
          VIEW-AS FILL-IN 
          SIZE 33.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CODES.Eng_Full AT ROW 3.91 COL 21.8 COLON-ALIGNED HELP
          "Control A/c description" DEBLANK  AUTO-RETURN 
          LABEL "&Description"
          VIEW-AS FILL-IN 
          SIZE 67.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Repl_With AT ROW 3.91 COL 92.4 HELP
          "Control A/c Type" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&Foreign C/Y", "CY":U,
"&Local C/Y Only", "LC":U,
"By &Branch (Local C/Y)", "PRD":U
          SIZE 25.2 BY 2.67 TOOLTIP "Control A/c Type"
          FGCOLOR 1 FONT 4
     CODES.Frn_Short AT ROW 5.1 COL 23.8 HELP
          "Control A/c Supports 3rd-Party Accounts" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "With &Third-Party Accounts", "TPA":U,
"&Without Third-Party Accounts", ""
          SIZE 31.8 BY 1.81 TOOLTIP "Does Control c/c support 3rd-Party accounts?"
          FGCOLOR 1 FONT 4
     CODES.Eng_Short AT ROW 6.95 COL 21.8 COLON-ALIGNED HELP
          "G/Ledger A/c" DEBLANK  AUTO-RETURN 
          LABEL "&G/L Account" FORMAT "XX-XXX-XX.X"
          VIEW-AS FILL-IN 
          SIZE 17 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_AcNo AT ROW 6.95 COL 72 COLON-ALIGNED
     BRANCH-BRW AT ROW 8.05 COL 23.8 HELP
          "Control Account by Insurance Branch"
     LC_Chart AT ROW 17.67 COL 21.8 COLON-ALIGNED
     B_OK_CHILD AT ROW 19.29 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 19.29 COL 21.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 19.29 COL 87.8
     BN_Prev_Child AT ROW 19.29 COL 93.4
     BN_Next_Child AT ROW 19.29 COL 99
     BN_Last_Child AT ROW 19.29 COL 104.6
     B_HELP_CHILD AT ROW 19.29 COL 111.6 HELP
          "Help"
     RECT-7 AT ROW 1.19 COL 2.6
     RECT-6 AT ROW 2.57 COL 2.6
     RECT-2 AT ROW 19.05 COL 2.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.8 BY 21
         FONT 8
         TITLE "Control G/L Account":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     TABLES.Tbl_Name AT ROW 1.24 COL 18.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 36.6 BY 1.24
          FGCOLOR 4 
     TABLES.Tbl_Desc AT ROW 2.67 COL 18.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 78.6 BY 1.05
          FGCOLOR 1 
     TABLES.Modifiable AT ROW 2.76 COL 100.6
          VIEW-AS TOGGLE-BOX
          SIZE 19.4 BY 1
          FGCOLOR 4 
     TABLES.Code_Len AT ROW 5.95 COL 29.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          FGCOLOR 1 
     TABLES.Picture AT ROW 5.95 COL 69.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 29.6 BY 1.05
          FGCOLOR 1 
     TABLES.Full_Len AT ROW 7.24 COL 29.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Full Desc. Length"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          FGCOLOR 1 
     TABLES.Short_Len AT ROW 7.24 COL 69.2 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          FGCOLOR 1 
     TABLES.User_Level AT ROW 9.86 COL 24 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          FGCOLOR 1 
     TABLES.Units AT ROW 11.1 COL 20.8 NO-LABEL
          VIEW-AS EDITOR
          SIZE 96.6 BY 2.71
          FGCOLOR 1 
     TABLES.Users AT ROW 13.86 COL 20.8 NO-LABEL
          VIEW-AS EDITOR
          SIZE 96.6 BY 2.71
          FGCOLOR 1 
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
     " Data Entry" VIEW-AS TEXT
          SIZE 19.8 BY 1.19 AT ROW 4.48 COL 51.6
          FGCOLOR 9 
     RECT-1 AT ROW 17 COL 2.4
     "Users:" VIEW-AS TEXT
          SIZE 7.2 BY .81 AT ROW 13.86 COL 13.4
     "Units:" VIEW-AS TEXT
          SIZE 6.4 BY .81 AT ROW 11.1 COL 14.2
     RECT-8 AT ROW 9.43 COL 2.2
     " Security Access" VIEW-AS TEXT
          SIZE 26.4 BY 1.19 AT ROW 9 COL 48.4
          FGCOLOR 9 
     RECT-9 AT ROW 5.14 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.81 BY 19.29
         FONT 8
         TITLE "System Table":L.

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

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.43 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.43 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.43 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.43 COL 96.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.43 COL 101.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 107.4 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 113 HELP
          "Exit this Process"
     FILL-IN-3 AT ROW 1.48 COL 38 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 3.29 COL 2.2 HELP
          "Available G/L Categories"
     CHILD-BRW AT ROW 3.29 COL 27.2 HELP
          "Account"
     LC_Type AT ROW 19.14 COL 2.8 HELP
          "Control A/c Type" NO-LABEL
     LL_3rdParty AT ROW 19.29 COL 31.2 HELP
          "With 3rd-Party A/c?"
     TABLES.Tbl_Desc AT ROW 17.71 COL 12.2 COLON-ALIGNED
          LABEL "Category" FORMAT " X(70)"
           VIEW-AS TEXT 
          SIZE 56 BY .62
          BGCOLOR 7 FGCOLOR 14 
     ORDER-FILL AT ROW 17.71 COL 88.8 COLON-ALIGNED
     LC_GLNO AT ROW 19.33 COL 99.6 COLON-ALIGNED
     LC_ChartName AT ROW 20.05 COL 41 COLON-ALIGNED
     RECT-93 AT ROW 18.76 COL 2.2
     " Type" VIEW-AS TEXT
          SIZE 5.8 BY .62 AT ROW 18.43 COL 3
          FONT 4
     MAIN-RECT AT ROW 17.48 COL 2.2
     TOOLBAR-RECT AT ROW 1.19 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.8 BY 21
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
         TITLE              = "System G/L Control Accounts"
         COLUMN             = 20.8
         ROW                = 2.86
         HEIGHT             = 21
         WIDTH              = 121.8
         MAX-HEIGHT         = 21
         MAX-WIDTH          = 121.8
         VIRTUAL-HEIGHT     = 21
         VIRTUAL-WIDTH      = 121.8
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
/* BROWSE-TAB BRANCH-BRW LC_AcNo CHILD-UPDATE-FRAME */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR BROWSE BRANCH-BRW IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CODES-FORM".

/* SETTINGS FOR FILL-IN CODES.Code IN FRAME CHILD-UPDATE-FRAME
   EXP-LABEL EXP-HELP                                                   */
/* SETTINGS FOR FILL-IN CODES.Eng_Full IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL EXP-HELP                                                 */
/* SETTINGS FOR FILL-IN CODES.Eng_Short IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL EXP-FORMAT EXP-HELP                                      */
ASSIGN 
       CODES.Eng_Short:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RADIO-SET CODES.Frn_Short IN FRAME CHILD-UPDATE-FRAME
   3 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN LC_AcNo IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Chart IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET CODES.Repl_With IN FRAME CHILD-UPDATE-FRAME
   3 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN TABLES.Tbl_Desc IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TABLES.Tbl_Name IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW FILL-IN-3 MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "TABLES-MAIN".

/* SETTINGS FOR FILL-IN FILL-IN-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ChartName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLNO IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-93 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TABLES.Tbl_Desc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN TABLES.Code_Len IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Full_Len IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX TABLES.Modifiable IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Picture IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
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
   2                                                                    */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRANCH-BRW
/* Query rebuild information for BROWSE BRANCH-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-BRANCH NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE BRANCH-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = TABLES.Tbl_Name"
     _FldNameList[1]   > ims.CODES.Code
"CODES.Code" "A/c Code" "X(29)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Description" "X(45)" "character" ? 9 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"IF (CODES.Eng_Short =  """" ) THEN (""/Branch"") ELSE ( STRING (CODES.Eng_Short,""99-999-99.9"") )" "G/L Account" "X(13)" ? ? ? ? ? ? ? no ?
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
     _Where[1]         = "TABLES.Tbl_Name BEGINS ""_GL-"""
     _FldNameList[1]   > "_<CALC>"
"SUBSTRING (TABLES.Tbl_Name,5)" "Category" "X(20)" ? ? ? ? ? ? ? no ?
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
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Control G/L Account */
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


&Scoped-define BROWSE-NAME BRANCH-BRW
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-WIN
ON ENTRY OF BRANCH-BRW IN FRAME CHILD-UPDATE-FRAME
DO:
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-WIN
ON HELP OF BRANCH-BRW IN FRAME CHILD-UPDATE-FRAME
DO:
   LC_Work = "".
   RUN help\Chart.w(False, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN T-BRANCH.Frn_Desc:SCREEN-VALUE IN BROWSE BRANCH-BRW = 
             STRING(SUBSTR(ENTRY(1,LC_WORK),1,5),"99-999").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-WIN
ON ROW-ENTRY OF BRANCH-BRW IN FRAME CHILD-UPDATE-FRAME
DO:
   IF LC_Action <> "View" THEN DO:
      ASSIGN T-BRANCH.Frn_Desc:SCREEN-VALUE IN BROWSE BRANCH-BRW = 
                        STRING(T-BRANCH.Frn_Desc,"99-999").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-WIN
ON ROW-LEAVE OF BRANCH-BRW IN FRAME CHILD-UPDATE-FRAME
DO:
   IF LC_Action <> "View" THEN DO:
      
      ASSIGN LC_WORK = T-BRANCH.Frn_Desc:SCREEN-VALUE IN BROWSE BRANCH-BRW
             LC_WORK = REPLACE(LC_Work,"-","").
      IF LC_Work = "" THEN RETURN.
      FIND FIRST CHART WHERE CHART.GL_NO BEGINS LC_WORK NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHART THEN DO:
         ASSIGN LC_AcNo:SCREEN-VALUE  = ""
                LC_Chart:SCREEN-VALUE = "*** Error - Chart A/c Not Found ***".
         APPLY "HELP" TO {&SELF-NAME}.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_AcNo:SCREEN-VALUE = STRING(CHART.GL_NO, "99-999-99.9")
             LC_Chart:SCREEN-VALUE = CHART.GL_Desc.
      IF NOT CHART.GL_Grp_RCenter THEN DO:
         MESSAGE "G/L Account must be a Group of Cost/Revenue Accounts!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-WIN
ON VALUE-CHANGED OF BRANCH-BRW IN FRAME CHILD-UPDATE-FRAME
DO:
   IF T-BRANCH.Frn_Desc <> "" THEN DO:
      ASSIGN LC_WORK = TRIM(T-BRANCH.Frn_Desc).
      FIND FIRST CHART WHERE CHART.GL_NO BEGINS LC_WORK NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHART THEN
         ASSIGN LC_AcNo:SCREEN-VALUE  = ""
                LC_Chart:SCREEN-VALUE = "*** Error - Chart A/c Not Found ***".
      ELSE
         ASSIGN LC_AcNo:SCREEN-VALUE = STRING(CHART.GL_NO, "99-999-99.9")
                LC_Chart:SCREEN-VALUE = CHART.GL_Desc.
   END.
   ELSE
      ASSIGN LC_AcNo:SCREEN-VALUE  = ""
             LC_Chart:SCREEN-VALUE = "*** No G/L a/c Defined ***".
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
  {incl\TM-OkC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON ENTRY OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN DO:
      IF CODES.Repl_With <> "PRD" THEN DO:
         ASSIGN BRANCH-BRW:VISIBLE = no.
      END.
      ELSE DO:
         OPEN QUERY BRANCH-BRW
                FOR EACH T-BRANCH NO-LOCK.
         DISPLAY BRANCH-BRW
            WITH FRAME CHILD-UPDATE-FRAME.
         ASSIGN BRANCH-BRW:SENSITIVE = yes
                T-BRANCH.Frn_Desc:READ-ONLY IN BROWSE BRANCH-BRW = yes
                LC_Chart:SCREEN-VALUE = "".
      END.
   END.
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
      {incl\TM-DEL.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  {incl/tm-chent.i}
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
   IF AVAILABLE CODES THEN DO:
      IF CODES.Eng_Short = "" THEN
         ASSIGN LC_GLNo = ""
                LC_ChartName = "By Insurance Branch".
      ELSE DO:
         FIND FIRST CHART WHERE CHART.GL_NO BEGINS CODES.Eng_Short NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CHART THEN
            ASSIGN LC_GLNo      = ""
                   LC_ChartName = "*** Error - Chart Not Found ***".
         ELSE
            ASSIGN LC_GLNo      = CHART.GL_NO
                   LC_ChartName = CHART.GL_Desc.
      END.
      
      ASSIGN LC_Type = CODES.Repl_With
             LL_3rdParty = (CODES.Frn_Short = "TPA").
      DISPLAY LC_GLNo
              LC_ChartName
              LC_Type
              LL_3rdParty
         WITH FRAME MAIN-FRAME.
   END.
   ELSE
      ASSIGN LC_Type:VISIBLE = no
             LC_GLNO:VISIBLE = no
             LC_ChartName:VISIBLE = no
             LL_3rdParty:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON ENTRY OF CODES.Code IN FRAME CHILD-UPDATE-FRAME /* Control A/c Code */
DO:
   APPLY "VALUE-CHANGED" TO CODES.Repl_With.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON LEAVE OF CODES.Code IN FRAME CHILD-UPDATE-FRAME /* Control A/c Code */
DO:
   &SCOPED-DEFINE CHILD-UNIQUE CHILD-BUFFER.Tbl_Name = CODES.Tbl_Name AND ~
                               CHILD-BUFFER.Code     = {&SELF-NAME}:SCREEN-VALUE

   IF {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      MESSAGE "This is a Mandatory Field!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   {incl\TM-CUniq.i}

   &UNDEFINE CHILD-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Eng_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Full MAIN-WIN
ON ENTRY OF CODES.Eng_Full IN FRAME CHILD-UPDATE-FRAME /* Description */
DO:
   APPLY "VALUE-CHANGED" TO CODES.Repl_With.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Eng_Short
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Short MAIN-WIN
ON HELP OF CODES.Eng_Short IN FRAME CHILD-UPDATE-FRAME /* G/L Account */
DO:
   LC_Work = "".
   RUN help\Chart.w(False, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN LC_AcNo  = ENTRY(1,LC_WORK)
             {&SELF-NAME}:SCREEN-VALUE = STRING(LC_AcNo,"99-999-99.9")
             LC_Chart = ENTRY(2,LC_WORK).
      DISPLAY LC_AcNo
              LC_Chart
         WITH FRAME CHILD-UPDATE-FRAME.
      APPLY "ENTRY" TO {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Short MAIN-WIN
ON LEAVE OF CODES.Eng_Short IN FRAME CHILD-UPDATE-FRAME /* G/L Account */
DO:
   ASSIGN LC_Work = TRIM(REPLACE(CODES.Eng_Short:SCREEN-VALUE,"-",""))
          LC_Work = TRIM(REPLACE(LC_Work, ".","")).
   FIND FIRST CHART WHERE CHART.GL_NO BEGINS LC_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      ASSIGN LC_AcNo:SCREEN-VALUE  = ""
             LC_Chart:SCREEN-VALUE = "*** Error - Chart A/c Not Found ***".
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_AcNo:SCREEN-VALUE = STRING(CHART.GL_NO, "99-999-99.9")
          LC_Chart:SCREEN-VALUE = CHART.GL_Desc
          CODES.Eng_Short.
   IF CODES.Repl_With = "CY" THEN DO:
      IF CODES.Frn_Short = "TPA" THEN DO:
         IF NOT CHART.GL_Grp_3rdP THEN DO:
            MESSAGE "G/L A/c must be a Group of 3rd-Party Accounts!"
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
         ASSIGN CODES.Eng_Short = SUBSTR(CODES.Eng_Short,1,5).
      END.
      ELSE DO:
         IF CHART.GL_Detail OR
            SUBSTR(CHART.GL_No, 6,2) <> "00" THEN DO:
            MESSAGE "G/L A/c must be a Group of Details having a C/Y Code!"
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
      END.
   END.
   ELSE DO:
      IF NOT CHART.GL_Detail OR
         CHART.GL_3rdParty OR
         CHART.GL_RCENTER THEN DO:
         MESSAGE "G/L A/c must be a Detail A/c!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Frn_Short
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Frn_Short MAIN-WIN
ON VALUE-CHANGED OF CODES.Frn_Short IN FRAME CHILD-UPDATE-FRAME /* Short */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type MAIN-WIN
ON VALUE-CHANGED OF LC_Type IN FRAME MAIN-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_3rdParty
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_3rdParty MAIN-WIN
ON VALUE-CHANGED OF LL_3rdParty IN FRAME MAIN-FRAME /* Third-Party Accounts */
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
     {incl\TM-DEL.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Type:VISIBLE = no
          LC_GLNO:VISIBLE = no
          LC_ChartName:VISIBLE = no
          LL_3rdParty:VISIBLE = no.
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
  IF AVAILABLE TABLES THEN DO:
     ASSIGN CODES.Eng_Full:LABEL IN BROWSE CHILD-BRW = TABLES.Tbl_Desc
            CHILD-BRW:TOOLTIP = TABLES.Tbl_Desc
            CHILD-BRW:HELP    = TABLES.Tbl_Desc.
  END.
  ASSIGN B_Add:SENSITIVE = no
         B_Delete:SENSITIVE = no
         B_Edit:SENSITIVE = no
         B_Open:SENSITIVE = no
         B_ORDER:SENSITIVE = no
         B_Reports:SENSITIVE = no.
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Repl_With
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Repl_With MAIN-WIN
ON VALUE-CHANGED OF CODES.Repl_With IN FRAME CHILD-UPDATE-FRAME /* Replace */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "LC" THEN
      ASSIGN CODES.Frn_Short = ""
             CODES.Frn_Short:SCREEN-VALUE = ""
             CODES.Frn_Short:SENSITIVE = no
             CODES.Eng_Short:SENSITIVE = yes
             BRANCH-BRW:VISIBLE = no.
   ELSE DO:
      IF {&SELF-NAME} <> "PRD" THEN
         ASSIGN CODES.Frn_Short:SENSITIVE = yes
                CODES.Eng_Short:SENSITIVE = yes
                BRANCH-BRW:VISIBLE = no.
      ELSE DO:
         ASSIGN CODES.Frn_Short = ""
                CODES.Frn_Short:SCREEN-VALUE = ""
                CODES.Frn_Short:SENSITIVE    = no
                CODES.Eng_Short:SCREEN-VALUE = ""
                LC_AcNo:SCREEN-VALUE         = ""
                LC_Chart:SCREEN-VALUE        = ""
                CODES.Eng_Short:SENSITIVE    = no.
         OPEN QUERY BRANCH-BRW
                FOR EACH T-BRANCH NO-LOCK.
         DISPLAY BRANCH-BRW
            WITH FRAME CHILD-UPDATE-FRAME.
         ASSIGN BRANCH-BRW:SENSITIVE = yes
                T-BRANCH.Frn_Desc:READ-ONLY IN BROWSE BRANCH-BRW = no.
         APPLY "ENTRY" TO BRANCH-BRW.
      END.
   END.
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
&Scoped-define BROWSE-NAME BRANCH-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FOR EACH BRANCH NO-LOCK:
    CREATE T-BRANCH.
    ASSIGN T-BRANCH.Br_Code  = BRANCH.Br_Code
           T-BRANCH.Eng_Desc = BRANCH.Eng_Desc
           T-BRANCH.Frn_Desc = "".
END.

OPEN QUERY MAIN-BRW
     FOR EACH TABLES
         {&MAIN-WHERE} NO-LOCK.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{incl\Void.msc}                     /* MAIN  Table SPECIAL Code - Void file */
{util\GlCtrlAc.csc}                  /* CHILD Table SPECIAL Code - Void file */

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
  DISPLAY LC_AcNo LC_Chart 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code CODES.Eng_Full CODES.Repl_With CODES.Frn_Short 
          CODES.Eng_Short 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TABLES THEN 
    DISPLAY TABLES.Tbl_Name TABLES.Tbl_Desc 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CODES.Code CODES.Eng_Full CODES.Repl_With CODES.Frn_Short 
         CODES.Eng_Short B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child 
         BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY FILL-IN-3 LC_Type LL_3rdParty ORDER-FILL LC_GLNO LC_ChartName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TABLES THEN 
    DISPLAY TABLES.Tbl_Desc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW CHILD-BRW LC_Type LL_3rdParty 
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
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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


