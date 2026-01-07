&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\gl\chart.w
      PURPOSE:  Chart of Accounts
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           CHART

&SCOPED-DEFINE MAIN-TABLE       CHART
&SCOPED-DEFINE MAIN-KEY         CHART.GL_NO
&SCOPED-DEFINE MAIN-LOG         CHART.GL_NO
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     CHART.GL_PARENT CHART.GL_LEVEL LC_CurDesc LC_GLType LC_Formula Ln_Option CHART.GL_DETAIL CHART.GL_3RDPARTY CHART.GL_RCENTER
/* &SCOPED-DEFINE BUTTONS-2        */
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "G/L no: " + string({&MAIN-KEY},"99-999-99.9") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          CHART.GL_Desc
&SCOPED-DEFINE RETURN-LIST      Ln_Option, CHART.GL_Analysis, CHART.Override_Formula
&SCOPED-DEFINE CAPS-LIST        CHART.GL_Code, CHART.GL_Official, CHART.Formula_ID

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

/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "G/L No,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

Def var lc_CurShort  LIKE CURRENCY.Cur_Short.
/*DEF VAR LC_SOURCE AS INT INITIAL 0.*/
DEF VAR LN_OK_PASSED AS INT INITIAL 0.
DEF VAR LC__WORK      AS CHAR INITIAL "".
{incl\GetCur.i}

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
&Scoped-define INTERNAL-TABLES CHART

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CHART.GL_No ~
(FILL (" ",CHART.GL_Level - 1) + CHART.GL_Desc) ~
IF (Integer(CHART.GL_Parent) = 0) THEN ("") ELSE (String(CHART.GL_Parent,"99-999-99.9")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CHART NO-LOCK ~
    BY CHART.GL_No
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CHART NO-LOCK ~
    BY CHART.GL_No.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CHART
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CHART


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CHART.GL_Detail CHART.GL_3rdParty ~
CHART.GL_RCENTER CHART.GL_Analysis CHART.GL_Trial 
&Scoped-define ENABLED-TABLES CHART
&Scoped-define FIRST-ENABLED-TABLE CHART
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_Find B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW Btn_Balance Btn_Accounts Btn_Statement ~
LC_GoToGL 
&Scoped-Define DISPLAYED-FIELDS CHART.GL_Detail CHART.GL_Code ~
CHART.GL_3rdParty CHART.GL_RCENTER CHART.GL_Analysis CHART.Formula_ID ~
CHART.GL_Trial 
&Scoped-define DISPLAYED-TABLES CHART
&Scoped-define FIRST-DISPLAYED-TABLE CHART
&Scoped-Define DISPLAYED-OBJECTS LC_GoToGL ld_FC-Bal ld_Rate ld_LC-Bal ~
ld_CC-Bal ld_CC_Rate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CHART.GL_Detail CHART.GL_Code CHART.GL_3rdParty ~
CHART.GL_RCENTER CHART.GL_Analysis CHART.Formula_ID CHART.GL_Trial 
&Scoped-define List-2 CHART.GL_Desc CHART.GL_Code CHART.Cur_Code ~
CHART.GL_Type CHART.GL_Official CHART.GL_Analysis CHART.Formula_ID ~
CHART.Override_Formula 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Accounts 
     LABEL "&Accounts":L 
     SIZE 23 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Balance 
     LABEL "&Balances":L 
     SIZE 23 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON Btn_Statement 
     LABEL "&Statement of Account":L 
     SIZE 23 BY 1.14
     FONT 4.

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

DEFINE BUTTON B_Find 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U
     LABEL "Find G/Ledger":L 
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

DEFINE VARIABLE LC_GoToGL AS CHARACTER FORMAT "X(8)":U 
     LABEL "&Go to" 
     VIEW-AS FILL-IN 
     SIZE 15.4 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE ld_CC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DR":U INITIAL 0 
     LABEL "CC" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE ld_CC_Rate AS DECIMAL FORMAT "->>>,>>>,>>9.99<<<<<":U INITIAL 0 
     LABEL "Book Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE ld_FC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DR":U INITIAL 0 
     LABEL "FC" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE ld_LC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DR":U INITIAL 0 
     LABEL "LBP" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE ld_Rate AS DECIMAL FORMAT "->>>,>>>,>>9.99<<<<<":U INITIAL 0 
     LABEL "Book Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 2.6 BY 1.24
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.8 BY 2.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.8 BY 2.43.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.6 BY 13.19.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.4 BY 4.95.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.4 BY 4.95.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.2 BY 4.95.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 121 BY 1.86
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

DEFINE VARIABLE lc_CurDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Formula AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLType AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LN_Option AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "G/L Group", 1,
"Group of detail accounts", 2,
"Group of 3rd party accounts", 3,
"Group of Rev/Cost center accounts", 4,
"Detail account", 5
     SIZE 38 BY 4.57
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.2 BY 1.67.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.2 BY 3.43.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46 BY 5.19.

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.4 BY 5.19.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.6 BY 2.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.2 BY 4.19.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 112.8 BY 3.14.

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
      CHART SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CHART.GL_No COLUMN-LABEL "G/Ledger No" FORMAT "99-999-99.X":U
            COLUMN-FGCOLOR 4
      (FILL (" ",CHART.GL_Level - 1) + CHART.GL_Desc) COLUMN-LABEL "Description" FORMAT "X(61)":U
            COLUMN-FONT 4
      IF (Integer(CHART.GL_Parent) = 0) THEN ("") ELSE (String(CHART.GL_Parent,"99-999-99.9")) COLUMN-LABEL "Parent G/L#" FORMAT "X(11)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 93.8 BY 12.14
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
         AT COL 33 ROW 5.54
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     CHART.GL_No AT ROW 1.71 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 19 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CHART.GL_Desc AT ROW 2.95 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Description"
          VIEW-AS FILL-IN 
          SIZE 96.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CHART.GL_Level AT ROW 4.14 COL 108.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CHART.GL_Parent AT ROW 4.24 COL 18 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 19 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LN_Option AT ROW 6.24 COL 6.8 NO-LABEL
     CHART.GL_Detail AT ROW 6.24 COL 53.4
          VIEW-AS TOGGLE-BOX
          SIZE 10 BY .95
          FGCOLOR 1 FONT 4
     CHART.GL_3rdParty AT ROW 7.48 COL 53.4
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .95
          FGCOLOR 1 FONT 4
     CHART.GL_RCENTER AT ROW 8.71 COL 53.4
          LABEL "Rev./Cost Center A/c"
          VIEW-AS TOGGLE-BOX
          SIZE 29.2 BY .95
          FGCOLOR 1 FONT 4
     CHART.GL_Code AT ROW 9.81 COL 87.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CHART.Cur_Code AT ROW 11.67 COL 17.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Currency"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     lc_CurDesc AT ROW 11.67 COL 24 COLON-ALIGNED NO-LABEL
     CHART.GL_Type AT ROW 12.91 COL 17.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "99"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_GLType AT ROW 12.91 COL 24 COLON-ALIGNED NO-LABEL
     CHART.GL_Official AT ROW 12.91 COL 87.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Official G/L No" FORMAT "X(10)"
          VIEW-AS FILL-IN 
          SIZE 19.6 BY 1.05
          FGCOLOR 1 
     CHART.GL_Analysis AT ROW 14.57 COL 4.4
          VIEW-AS TOGGLE-BOX
          SIZE 13.8 BY 1
          FGCOLOR 1 FONT 4
     CHART.Formula_ID AT ROW 15.76 COL 17.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 26.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Formula AT ROW 15.76 COL 44.4 COLON-ALIGNED NO-LABEL
     CHART.Override_Formula AT ROW 17.14 COL 19.2
          LABEL "Overridable"
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY 1
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 19.19 COL 6.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.19 COL 21.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.29 COL 88
     BN_Prev_Main AT ROW 19.29 COL 93.6
     BN_Next_Main AT ROW 19.29 COL 99.2
     BN_Last_Main AT ROW 19.29 COL 104.8
     B_HELP_MAIN AT ROW 19.29 COL 111.6 HELP
          "Help"
     RECT-22 AT ROW 1.29 COL 5.2
     RECT-20 AT ROW 5.95 COL 52.2
     RECT-23 AT ROW 11.33 COL 5.4
     RECT-18 AT ROW 15.05 COL 5.4
     RECT-1 AT ROW 19.05 COL 5.4
     RECT-19 AT ROW 5.95 COL 5.4
     RECT-21 AT ROW 9.05 COL 87.6
     " G/L shortcut" VIEW-AS TEXT
          SIZE 15.4 BY .71 AT ROW 8.71 COL 89.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122 BY 21.21
         FONT 8
         TITLE "Chart of Account Record":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_Find AT ROW 1.52 COL 26.4 HELP
          "Find G/L using Name"
     B_ORDER AT ROW 1.52 COL 99.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 104.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 110.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 116 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.71 COL 3.6 HELP
          "Select a G/Ledger Account"
     Btn_Balance AT ROW 3.71 COL 98.6 HELP
          "Press to Get Account's Balances by Period"
     Btn_Accounts AT ROW 4.91 COL 98.6 HELP
          "Press to Get 3rd Party Accounts"
     Btn_Statement AT ROW 6.1 COL 98.6 HELP
          "Display G/L Statement of A/c"
     LC_GoToGL AT ROW 14.86 COL 104 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CHART.GL_Detail AT ROW 17.29 COL 2.8 HELP
          "Is it a Detail A/c? (Not Modifiable from here)"
          VIEW-AS TOGGLE-BOX
          SIZE 11.8 BY .95
          FGCOLOR 1 FONT 4
     ld_FC-Bal AT ROW 18.1 COL 35.2 COLON-ALIGNED
     ld_Rate AT ROW 18.1 COL 73.4 COLON-ALIGNED
     CHART.GL_Code AT ROW 18.1 COL 94.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 25 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     CHART.GL_3rdParty AT ROW 18.14 COL 2.8 HELP
          "Is a Summary of 3rd-Part A/cs? (Not Modifiable from here)"
          VIEW-AS TOGGLE-BOX
          SIZE 18.2 BY .86
          FGCOLOR 1 FONT 4
     CHART.GL_RCENTER AT ROW 19.14 COL 2.8 HELP
          "Is this a Revenue & Cost Center? (Not Modifiable from here)"
          VIEW-AS TOGGLE-BOX
          SIZE 25.4 BY .86
          FGCOLOR 1 FONT 4
     ld_LC-Bal AT ROW 19.33 COL 35.2 COLON-ALIGNED
     CHART.GL_Analysis AT ROW 20.1 COL 2.8 HELP
          "Is this an Analytical A/c? (Not Modifiable from here)"
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .86
          FGCOLOR 1 FONT 4
     ld_CC-Bal AT ROW 20.57 COL 35.2 COLON-ALIGNED
     ld_CC_Rate AT ROW 20.57 COL 73.4 COLON-ALIGNED
     CHART.Formula_ID AT ROW 20.57 COL 94.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 25 BY 1.05
          BGCOLOR 7 FGCOLOR 15 FONT 8
     CHART.GL_Trial AT ROW 21 COL 2.8 HELP
          "Will Show on Trial Balance? (Not Modifiable from here)"
          VIEW-AS TOGGLE-BOX
          SIZE 18.2 BY .86
          FGCOLOR 1 FONT 4
     ORDER-FILL AT ROW 19.19 COL 59.4 COLON-ALIGNED NO-LABEL
     RECT-9 AT ROW 17.05 COL 59.8
     RECT-11 AT ROW 20 COL 95.6
     RECT-12 AT ROW 17.05 COL 95.6
     TOOLBAR-RECT AT ROW 1.24 COL 1.8
     RECT-4 AT ROW 3.29 COL 1.8
     RECT-7 AT ROW 17.05 COL 1.8
     RECT-8 AT ROW 17.05 COL 29.8
     " Balances" VIEW-AS TEXT
          SIZE 11.8 BY .76 AT ROW 16.76 COL 31
     "Book Rates" VIEW-AS TEXT
          SIZE 12 BY .76 AT ROW 16.76 COL 61
     "GL Code" VIEW-AS TEXT
          SIZE 10 BY .76 AT ROW 16.76 COL 96.4
     " Analytical Formula ID" VIEW-AS TEXT
          SIZE 24.4 BY .71 AT ROW 19.62 COL 96.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122 BY 21.21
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
         TITLE              = "Chart of Accounts"
         COLUMN             = 45.4
         ROW                = 9.52
         HEIGHT             = 21.24
         WIDTH              = 122.4
         MAX-HEIGHT         = 21.24
         MAX-WIDTH          = 122.4
         VIRTUAL-HEIGHT     = 21.24
         VIRTUAL-WIDTH      = 122.4
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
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
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CHART-MAIN".

/* SETTINGS FOR FILL-IN CHART.Formula_ID IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX CHART.GL_3rdParty IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
/* SETTINGS FOR TOGGLE-BOX CHART.GL_Analysis IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN CHART.GL_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX CHART.GL_Detail IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
/* SETTINGS FOR TOGGLE-BOX CHART.GL_RCENTER IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
/* SETTINGS FOR TOGGLE-BOX CHART.GL_Trial IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN ld_CC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_CC_Rate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_FC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_LC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_Rate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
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

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "CHART-FORM".

/* SETTINGS FOR FILL-IN CHART.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       CHART.Cur_Code:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN CHART.Formula_ID IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       CHART.Formula_ID:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX CHART.GL_3rdParty IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CHART.GL_Analysis IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN CHART.GL_Code IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CHART.GL_Desc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX CHART.GL_Detail IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CHART.GL_Level IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CHART.GL_Official IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN CHART.GL_Parent IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CHART.GL_RCENTER IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CHART.GL_Type IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       CHART.GL_Type:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:G/L TYPE".

/* SETTINGS FOR FILL-IN lc_CurDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Formula IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLType IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CHART.Override_Formula IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-UPDATE-FRAME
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CHART"
     _Options          = "NO-LOCK"
     _OrdList          = "sna.CHART.GL_No|yes"
     _FldNameList[1]   > ims.CHART.GL_No
"CHART.GL_No" "G/Ledger No" ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(FILL ("" "",CHART.GL_Level - 1) + CHART.GL_Desc)" "Description" "X(61)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"IF (Integer(CHART.GL_Parent) = 0) THEN ("""") ELSE (String(CHART.GL_Parent,""99-999-99.9""))" "Parent G/L#" "X(11)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Chart of Account Record */
DO:
/*  IF LC_Action = "Add" AND LN_OK_PASSED = 0 THEN DO:
     RUN BEFORE_ADD.
     ASSIGN LN_OK_PASSED = 1. 
     END.
  ELSE IF LC_Action = "Edit" THEN RUN REFRESH_SCREEN. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Chart of Account Record */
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
   ASSIGN LN_OK_PASSED = 0.
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   ASSIGN LN_OK_PASSED = 0.
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   ASSIGN LN_OK_PASSED = 0.
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   ASSIGN LN_OK_PASSED = 0.
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Accounts MAIN-WIN
ON CHOOSE OF Btn_Accounts IN FRAME MAIN-FRAME /* Accounts */
DO:
  RUN Hide_Frames.
  RUN acc\gl\gl-acc.w (MAIN-REC, MAIN-WIN).
  RUN Show_MAIN_FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Balance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Balance MAIN-WIN
ON CHOOSE OF Btn_Balance IN FRAME MAIN-FRAME /* Balances */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\GLBal.w (BUFFER CHART).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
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


&Scoped-define SELF-NAME Btn_Statement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Statement MAIN-WIN
ON CHOOSE OF Btn_Statement IN FRAME MAIN-FRAME /* Statement of Account */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\GLSOA.w (BUFFER CHART, ?).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  ASSIGN LN_OK_PASSED = 0. 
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


&Scoped-define SELF-NAME B_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Find MAIN-WIN
ON CHOOSE OF B_Find IN FRAME MAIN-FRAME /* Find G/Ledger */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.

  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
         LC_RETURN = "".
  RUN help\Chart-dc.w(False, "", INPUT-OUTPUT LC_RETURN).
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.

  IF LC_RETURN <> "" THEN DO:
     Assign LC_GoToGL = ENTRY(1,LC_RETURN).
     DISPLAY LC_GoToGL
        WITH FRAME MAIN-FRAME.
     FIND CHART WHERE CHART.GL_No = LC_GoToGL NO-LOCK NO-ERROR.
     ASSIGN MAIN-REC = RECID(CHART).
     REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
     APPLY "ENTRY" TO MAIN-BRW.
     RETURN NO-APPLY.
  END.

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
     ASSIGN LN_OK_PASSED = 0
            LC_GOTOGL:screen-value in frame main-frame = CHART.GL_NO.
  END.
  {incl\TM-OKM.i}

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  if lc_action = "View" then
     RUN REFRESH_SCREEN.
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
&Scoped-define SELF-NAME CHART.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.Cur_Code MAIN-WIN
ON HELP OF CHART.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_CurDesc
   &SCOPED-DEFINE DISPLAY-MSG       yes
   {incl/fldhelp.i "help\cur_code.w(False, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.Cur_Code MAIN-WIN
ON LEAVE OF CHART.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
   ASSIGN {&SELF-NAME}
          CHART.GL_3rdParty.
   &SCOPED-DEFINE DESC-FIELD        LC_CurDesc
   &SCOPED-DEFINE DISPLAY-MSG       yes
   RUN lib\GetCYDes.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1, LC_WORK).
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
         
  IF CHART.GL_3rdParty 
     AND SUBSTR(CHART.GL_NO,6,2) <> Cur_Code THEN
     {incl\MsgRNA.i "GL0008"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.Formula_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.Formula_ID MAIN-WIN
ON HELP OF CHART.Formula_ID IN FRAME MAIN-UPDATE-FRAME /* Formula ID */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_Formula
   &SCOPED-DEFINE DISPLAY-MSG       yes
   {incl/fldhelp.i "help\formula.w(True, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.Formula_ID MAIN-WIN
ON LEAVE OF CHART.Formula_ID IN FRAME MAIN-UPDATE-FRAME /* Formula ID */
DO:
   ASSIGN {&SELF-NAME}.
   &SCOPED-DEFINE DESC-FIELD        LC_Formula
   &SCOPED-DEFINE DISPLAY-MSG       yes
   IF TRIM({&SELF-NAME}) <> "" THEN DO:
      RUN lib\GetAnlFr.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   END.
   ELSE ASSIGN {&DESC-FIELD}:SCREEN-VALUE = "".
   IF CHART.FORMULA_ID = "" THEN DO:
      ASSIGN CHART.Override_Formula = NO
             CHART.Override_Formula:SENSITIVE = NO.
      DISPLAY CHART.Override_Formula WITH FRAME MAIN-UPDATE_FRAME.
      END.
   ELSE
      ASSIGN CHART.Override_Formula:SENSITIVE = YES.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CHART.GL_3rdParty
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_3rdParty MAIN-WIN
ON VALUE-CHANGED OF CHART.GL_3rdParty IN FRAME MAIN-FRAME /* 3rd Party A/c */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CHART.GL_3rdParty
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_3rdParty MAIN-WIN
ON VALUE-CHANGED OF CHART.GL_3rdParty IN FRAME MAIN-UPDATE-FRAME /* 3rd Party A/c */
DO:
  ASSIGN {&SELF-NAME}.
  IF NOT CHART.GL_3rdParty THEN DO:
     ASSIGN CHART.Cur_Code:SENSITIVE = yes.
  END.
  ELSE DO:
     ASSIGN CHART.Cur_Code:SCREEN-VALUE = substr(CHART.GL_NO, 6,2)
            CHART.Cur_Code
            CHART.Cur_Code:SENSITIVE       = no
            CHART.GL_Code:SENSITIVE = no
            CHART.GL_Code = ""
            CHART.GL_Analysis:SENSITIVE = no
            CHART.Override_Formula:SENSITIVE = no
            CHART.Formula_ID:SENSITIVE  = no.
     FIND CURRENCY WHERE CURRENCY.Cur_Code = CHART.Cur_Code NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CURRENCY THEN DO:
        APPLY "ENTRY" TO CHART.GL_NO IN FRAME MAIN-UPDATE-FRAME.
     END.
     ASSIGN LC_CurDesc:SCREEN-VALUE = CURRENCY.Cur_Desc.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CHART.GL_Analysis
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Analysis MAIN-WIN
ON VALUE-CHANGED OF CHART.GL_Analysis IN FRAME MAIN-FRAME /* Analytical */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CHART.GL_Analysis
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Analysis MAIN-WIN
ON VALUE-CHANGED OF CHART.GL_Analysis IN FRAME MAIN-UPDATE-FRAME /* Analytical */
DO:
  ASSIGN {&SELF-NAME}.
  IF CHART.GL_Analysis THEN DO:
     ASSIGN CHART.Formula_ID:SENSITIVE = yes
            CHART.Override_Formula:SENSITIVE = NO.
  END.
  ELSE DO:
     ASSIGN CHART.Formula_ID:SCREEN-VALUE = ""
            lc_Formula:SCREEN-VALUE = ""
            CHART.Formula_ID:SENSITIVE    = no
            CHART.Override_Formula:SCREEN-VALUE = "no"
            CHART.Override_Formula:SENSITIVE = no.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Code MAIN-WIN
ON LEAVE OF CHART.GL_Code IN FRAME MAIN-UPDATE-FRAME /* G/L Code */
DO:
  ASSIGN CHART.GL_CODE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Desc MAIN-WIN
ON ENTRY OF CHART.GL_Desc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
  CHART.GL_NO:SENSITIVE = NO.
  RUN REFRESH_SCREEN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Desc MAIN-WIN
ON LEAVE OF CHART.GL_Desc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
  {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CHART.GL_Detail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Detail MAIN-WIN
ON VALUE-CHANGED OF CHART.GL_Detail IN FRAME MAIN-FRAME /* Detail */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CHART.GL_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_No MAIN-WIN
ON ENTRY OF CHART.GL_No IN FRAME MAIN-UPDATE-FRAME /* G/L No. */
DO:
  IF LC_ACTION = "Add" THEN RUN BEFORE_ADD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_No MAIN-WIN
ON LEAVE OF CHART.GL_No IN FRAME MAIN-UPDATE-FRAME /* G/L No. */
DO:
  DEF VAR LC_CHP    AS CHAR NO-UNDO.
  DEF VAR LC_SUB    AS CHAR NO-UNDO.
  DEF VAR LC_AUX    AS CHAR NO-UNDO.
  DEF VAR LC_GLNO   AS CHAR NO-UNDO.
  DEF VAR LI_CHP    AS INT  NO-UNDO.
  DEF VAR LI_SUB    AS INT  NO-UNDO.
  DEF VAR LI_AUX    AS INT  NO-UNDO.
  DEF VAR LI_GLNO   AS INT  NO-UNDO.
  DEF VAR LI_PARENT AS INT  NO-UNDO.
  
  DO ON ERROR UNDO, RETURN NO-APPLY: 
     ASSIGN  
             LC_GLNO = SELF:SCREEN-VALUE
             LI_CHP  = INTEGER(SUBSTR(LC_GLNO,1,2))
             LI_SUB  = INTEGER(SUBSTR(LC_GLNO,4,3))
             LI_AUX  = INTEGER(SUBSTR(LC_GLNO,8,2))
             LI_GLNO = LI_CHP * 100000 + LI_SUB * 100 + LI_AUX
             LC_SUB  = STRING(LI_SUB,"999").
  
     IF LI_CHP = 0 THEN 
        {incl\MsgRNA.i "GL0011"}
     ELSE IF LI_SUB = 0 AND LI_AUX <> 0 THEN 
        {incl\MsgRNA.i "GL0001"}
     ELSE IF SUBSTRING(LC_SUB,1,1) = "0" AND LI_SUB <> 0 THEN
        {incl\MsgRNA.i "GL0002"}
     ELSE IF SUBSTRING(LC_SUB,2,1) = "0" AND SUBSTRING(LC_SUB,3,1) <> "0" THEN
        {incl\MsgRNA.i "GL0002"}.
  
     IF LI_SUB = 0 THEN CHART.GL_LEVEL = 1. 
     ELSE IF LI_AUX <> 0 THEN CHART.GL_LEVEL = 5. 
     ELSE IF SUBSTRING(LC_SUB,3,1) <> "0" THEN CHART.GL_LEVEL = 4.
     ELSE IF SUBSTRING(LC_SUB,2,1) <> "0" THEN CHART.GL_LEVEL = 3.
     ELSE IF SUBSTRING(LC_SUB,1,1) <> "0" THEN CHART.GL_LEVEL = 2.

     RUN lib\CkGld.p(INPUT-OUTPUT LI_GLNO).
     ASSIGN CHART.GL_NO:SCREEN-VALUE = STRING(STRING(LI_GLNO, "99999999"),"99-999-99.9").

     FIND MAIN-BUFFER WHERE MAIN-BUFFER.GL_NO = STRING(LI_GLNO, "99999999") NO-LOCK NO-ERROR.
     IF AVAILABLE MAIN-BUFFER THEN 
        {incl\MsgRNA.i "GL0010"}

     ASSIGN CHART.GL_NO = STRING(LI_GLNO, "99999999").
     DISPLAY CHART.GL_NO WITH FRAME MAIN-UPDATE-FRAME.
     IF CHART.GL_LEVEL <> 1 THEN DO:
        ASSIGN CHART.GL_PARENT = STRING(LI_CHP,"99") + ~
                                 SUBSTRING(LC_SUB,1,CHART.GL_LEVEL - 2) + ~
                                 SUBSTRING("00000" ,1,7 - CHART.GL_LEVEL)
               LI_PARENT = INTEGER(CHART.GL_PARENT).
        RUN lib\CkGld.p(INPUT-OUTPUT LI_PARENT).           
        ASSIGN CHART.GL_PARENT = STRING(LI_PARENT,"99999999").
        FIND MAIN-BUFFER WHERE MAIN-BUFFER.GL_NO = CHART.GL_PARENT NO-LOCK NO-ERROR.
        IF AVAILABLE MAIN-BUFFER THEN DO:
           IF MAIN-BUFFER.GL_DETAIL = YES OR
              MAIN-BUFFER.GL_3RDPARTY = YES OR
              MAIN-BUFFER.GL_RCENTER = YES THEN
              {incl\MsgRNA.i "GL0003"}
           ELSE DO:
              ASSIGN CHART.GL_Desc  = MAIN-BUFFER.GL_Desc
                     CHART.GL_Official = MAIN-BUFFER.GL_Official
                     CHART.Cur_Code    = MAIN-BUFFER.Cur_Code
                     CHART.GL_Type     = MAIN-BUFFER.GL_Type
                     CHART.GL_Detail   = ((CHART.GL_LEVEL = 5) AND NOT MAIN-BUFFER.GL_Grp_3rdP) OR
                                          (MAIN-BUFFER.GL_Grp_Detail) OR 
                                          (MAIN-BUFFER.GL_Grp_Rcenter)
                     /* CHART.GL_Detail   = (IF (CHART.GL_LEVEL = 5 AND MAIN-BUFFER.GL_Grp_Rcenter = NO
                                                                 AND MAIN-BUFFER.GL_Grp_3rdP = NO)     
                                          OR MAIN-BUFFER.GL_Grp_Detail = YES THEN YES ELSE NO) */
                     CHART.GL_Rcenter  = MAIN-BUFFER.GL_Grp_Rcenter
                     CHART.GL_3rdParty = MAIN-BUFFER.GL_Grp_3rdP.
              IF MAIN-BUFFER.GL_Grp_3rdP = YES OR 
                 MAIN-BUFFER.GL_Grp_Detail = YES OR 
                 MAIN-BUFFER.GL_Grp_RCenter = YES THEN DO:
                    IF CHART.GL_LEVEL <> 5 THEN 
                       {incl\MsgRNA.i "GL0008"}
                    ELSE DO:
                       IF MAIN-BUFFER.GL_Grp_3rdP = YES THEN DO:
                          FIND CURRENCY WHERE CURRENCY.Cur_Code = STRING(LI_AUX,"99") NO-LOCK NO-ERROR.
                          IF NOT AVAILABLE CURRENCY THEN
                             {incl\MsgRNA.i "CY0001"}   /* C/Y not Found */
                          ELSE ASSIGN CHART.CUR_CODE = STRING(LI_AUX,"99").
                       END.
                       ELSE IF MAIN-BUFFER.GL_GRP_RCENTER = YES THEN DO:
                          FIND ACCDEST WHERE ACCDEST.ACC_DEST = STRING(LI_AUX,"99") NO-LOCK NO-ERROR.
                          IF NOT AVAILABLE ACCDEST THEN
                             {incl\MsgRNA.i "GL0009"}   /* R Center not Found */
                          ELSE ASSIGN CHART.GL_DESC = TRIM(CHART.GL_DESC) + " - " + TRIM(ACCDEST.DEST_NAME).
                       END.            
                    END.
              
              END.
           END. /* ELSE Available main-buffer */         
        END.   /* Available main-buffer */
     ELSE
        {incl\MsgRNA.i "GL0004"}
  END. /* chart.gl_level <> 1 */
  ELSE DO:
       ASSIGN CHART.GL_PARENT = "00000000"
            CHART.CUR_CODE = CY_LC_Code
            CHART.GL_CODE = ""
            CHART.GL_Analysis = NO
            CHART.GL_GRP_DETAIL = NO
            CHART.GL_GRP_RCENTER = NO
            CHART.GL_GRP_3RDP = NO
            CHART.GL_DETAIL   = NO
            CHART.GL_RCENTER  = NO
            CHART.GL_3RDPARTY = NO.
  END. /* ELSE OF chart.gl_level <> 1 */

  END. /* do on error */  
END. /* end do */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Official
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Official MAIN-WIN
ON LEAVE OF CHART.GL_Official IN FRAME MAIN-UPDATE-FRAME /* Official G/L No */
DO:
  ASSIGN {&SELF-NAME}.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CHART.GL_RCENTER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_RCENTER MAIN-WIN
ON VALUE-CHANGED OF CHART.GL_RCENTER IN FRAME MAIN-FRAME /* Rev./Cost Center A/c */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Trial
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Trial MAIN-WIN
ON VALUE-CHANGED OF CHART.GL_Trial IN FRAME MAIN-FRAME /* Trial Balance */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CHART.GL_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Type MAIN-WIN
ON HELP OF CHART.GL_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
/***/
DO:
   &SCOPED-DEFINE TABLE-NAME    "G/L TYPE"
   &SCOPED-DEFINE DESC-FIELD    LC_GLType
   &SCOPED-DEFINE DISPLAY-MSG   yes
   {incl\CodeHelp.i}
   &UNDEFINE TABLE-NAME
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Type MAIN-WIN
ON LEAVE OF CHART.GL_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   &SCOPED-DEFINE TABLE-NAME    "G/L TYPE"
   &SCOPED-DEFINE DESC-FIELD    LC_GLType
   &SCOPED-DEFINE DISPLAY-MSG   yes
   {incl\CodeLeav.i}
   &UNDEFINE TABLE-NAME
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_GoToGL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoToGL MAIN-WIN
ON ANY-PRINTABLE OF LC_GoToGL IN FRAME MAIN-FRAME /* Go to */
DO:
  IF LC__WORK = "222" THEN DO:
     LC_GOTOGL:SCREEN-VALUE = TRIM(LC_GOTOGL:SCREEN-VALUE) + KEYLABEL(LASTKEY).
     APPLY "RIGHT" TO LC_GOTOGL.
     APPLY "RIGHT" TO LC_GOTOGL.
     LC__WORK = "".
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoToGL MAIN-WIN
ON BACK-TAB OF LC_GoToGL IN FRAME MAIN-FRAME /* Go to */
DO:
    APPLY "RETURN" TO LC_GOTOGL. 
    RETURN NO-APPLY. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoToGL MAIN-WIN
ON CURSOR-DOWN OF LC_GoToGL IN FRAME MAIN-FRAME /* Go to */
DO:
  APPLY "ENTRY" TO MAIN-BRW.
  APPLY "DOWN" TO MAIN-BRW.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoToGL MAIN-WIN
ON CURSOR-UP OF LC_GoToGL IN FRAME MAIN-FRAME /* Go to */
DO:
  APPLY "ENTRY" TO MAIN-BRW.
  APPLY "UP" TO MAIN-BRW.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoToGL MAIN-WIN
ON LEAVE OF LC_GoToGL IN FRAME MAIN-FRAME /* Go to */
DO:
    ASSIGN LC_GoToGL.
    IF LC_GOTOGL <> CHART.GL_NO THEN
        ASSIGN LC_GoToGL = CHART.GL_No
               LC_GoToGL:SCREEN-VALUE = LC_GoToGL.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoToGL MAIN-WIN
ON RETURN OF LC_GoToGL IN FRAME MAIN-FRAME /* Go to */
DO:
      ASSIGN LC_GoToGL.
      FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.GL_NO BEGINS LC_GoToGL 
                             USE-INDEX CHART NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         MAIN-REC = RECID(MAIN-BUFFER).
         REPOSITION MAIN-BRW TO RECID MAIN-REC.
         /*
         APPLY "VALUE-CHANGED" TO MAIN-BRW.
         APPLY "ENTRY" TO MAIN-BRW.
         */
      END.
      ELSE DO:
         MESSAGE "No G/L Account Begins with " + LC_GoToGL
              VIEW-AS ALERT-BOX INFORMATION IN WINDOW MAIN-WIN.
      
      END.
      APPLY "ENTRY" TO MAIN-BRW.
      RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoToGL MAIN-WIN
ON TAB OF LC_GoToGL IN FRAME MAIN-FRAME /* Go to */
DO:
    APPLY "RETURN" TO LC_GOTOGL.
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LN_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LN_Option MAIN-WIN
ON VALUE-CHANGED OF LN_Option IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN LN_OPTION
         CHART.GL_DETAIL = (IF LN_OPTION = 5 THEN YES ELSE NO)
         CHART.GL_GRP_DETAIL = (IF LN_OPTION = 2 THEN YES ELSE NO)         
         CHART.GL_GRP_3RDP = (IF LN_OPTION = 3 THEN YES ELSE NO)
         CHART.GL_GRP_RCENTER = (IF LN_OPTION = 4 THEN YES ELSE NO).
  RUN REFRESH_SCREEN.       
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ANY-PRINTABLE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN LC_GOTOGL:SCREEN-VALUE = KEYLABEL(LASTKEY)
         LC__WORK = "222".
  APPLY "ENTRY" TO LC_GOTOGL.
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
  IF AVAILABLE CHART THEN DO:
    ASSIGN LC_GoToGL = CHART.GL_No
           LC_GoToGL:SCREEN-VALUE = LC_GoToGL
           Btn_Balance:SENSITIVE   = yes
           Btn_Accounts:SENSITIVE  = CHART.GL_3rdParty
           Btn_Statement:SENSITIVE = CHART.GL_3rdParty OR CHART.GL_Detail.
    IF CHART.GL_Detail OR
       CHART.GL_3rdParty OR
       CHART.GL_RCENTER THEN DO:

       /* CHANGE THE SCREEN VALUE */
       IF NOT CHART.GL_ANALYSIS THEN 
          Formula_ID:SCREEN-VALUE = "Not Applicable".
       ELSE IF LENGTH(TRIM(CHART.FORMULA_ID)) = 0 THEN
          Formula_ID:SCREEN-VALUE = "N o n e".
       IF LENGTH(TRIM(CHART.GL_CODE)) = 0 THEN
          GL_CODE:SCREEN-VALUE = "N o n e".
          
       ASSIGN LD_CC-Bal:VISIBLE       = yes
              LD_CC_Rate:VISIBLE      = yes
              LD_LC-Bal:LABEL         = CY_LC_Short
              LD_CC-Bal:LABEL         = CY_CC_Short
              LD_CC_Rate:LABEL        = CY_CC_Short + " v/s " + CY_LC_Short.

              DISPLAY  LD_LC-Bal 
                       LD_CC-Bal 
                       LD_CC_Rate 
                 WITH FRAME MAIN-FRAME.
              
       IF CHART.Cur_Code = CY_LC_Code
          THEN Assign LD_FC-Bal:VISIBLE  = no
                      LD_Rate:VISIBLE    = no.
          ELSE DO:
               Assign LD_FC-Bal:VISIBLE  = yes
                      LD_Rate:VISIBLE    = yes
                      LD_FC-Bal:LABEL    = LC_CurShort
                      LD_Rate:LABEL      = LC_CurShort + " v/s " + CY_LC_Short.
               DISPLAY LD_FC-BAL LD_Rate with frame main-frame.
          END.
    END.
    ELSE
       ASSIGN LD_FC-Bal:VISIBLE      = no
              LD_LC-Bal:VISIBLE      = no
              LD_Rate:VISIBLE        = no
              LD_CC-Bal:VISIBLE      = no
              LD_CC_Rate:VISIBLE     = no.
  END.
  ELSE 
     ASSIGN Btn_Balance:SENSITIVE   = no
            Btn_Accounts:SENSITIVE  = no
            Btn_Statement:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{acc\gl\Chart.msc}                 /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE before_add MAIN-WIN 
PROCEDURE before_add :
/* -----------------------------------------------------------
  Purpose:     enables the input fields
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
     ASSIGN LC_CURDESC = ""
            LC_GLTYPE = ""
            LC_FORMULA = ""
            LN_OPTION:SENSITIVE = NO
            CHART.GL_NO:SCREEN-VALUE = LC_GOTOGL
            CHART.GL_NO:SENSITIVE = YES
            CHART.GL_DESC:SENSITIVE = YES
            CHART.GL_CODE:SENSITIVE = NO
            CHART.GL_TYPE:SENSITIVE = NO
            CHART.GL_DETAIL:SENSITIVE = NO
            CHART.GL_3RDPARTY:SENSITIVE = NO
            CHART.GL_RCENTER:SENSITIVE = NO
            CHART.CUR_CODE:SENSITIVE = NO
            CHART.GL_ANALYSIS:SENSITIVE = NO
            CHART.FORMULA_ID:SENSITIVE = NO
            CHART.OVERRIDE_FORMULA:SENSITIVE = NO
            CHART.GL_OFFICIAL:SENSITIVE = NO.
END.  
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
  DISPLAY LC_GoToGL ld_FC-Bal ld_Rate ld_LC-Bal ld_CC-Bal ld_CC_Rate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CHART THEN 
    DISPLAY CHART.GL_Detail CHART.GL_Code CHART.GL_3rdParty CHART.GL_RCENTER 
          CHART.GL_Analysis CHART.Formula_ID CHART.GL_Trial 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Find B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW Btn_Balance Btn_Accounts Btn_Statement LC_GoToGL 
         CHART.GL_Detail CHART.GL_3rdParty CHART.GL_RCENTER CHART.GL_Analysis 
         CHART.GL_Trial 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LN_Option lc_CurDesc LC_GLType LC_Formula 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CHART THEN 
    DISPLAY CHART.GL_No CHART.GL_Desc CHART.GL_Level CHART.GL_Parent 
          CHART.GL_Detail CHART.GL_3rdParty CHART.GL_RCENTER CHART.GL_Code 
          CHART.Cur_Code CHART.GL_Type CHART.GL_Official CHART.GL_Analysis 
          CHART.Formula_ID CHART.Override_Formula 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CHART.GL_No CHART.GL_Desc LN_Option CHART.GL_Code CHART.Cur_Code 
         CHART.GL_Type CHART.GL_Official CHART.GL_Analysis CHART.Formula_ID 
         CHART.Override_Formula B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN RECT-21 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE refresh_screen MAIN-WIN 
PROCEDURE refresh_screen :
/* -----------------------------------------------------------
  Purpose:     Refresh the main_update_frame
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEF VAR K             AS INT  NO-UNDO INITIAL 0.
  DEF VAR LL_NoTrans    AS LOG  NO-UNDO.
  DEF VAR LL_Children   AS LOG  NO-UNDO INIT no.

  DO WITH FRAME MAIN-UPDATE-FRAME:
     IF LC_Action = "Edit" THEN DO:
        ASSIGN LL_NoTrans = CAN-FIND(FIRST GLDOCDET WHERE GLDOCDET.GL_NO = CHART.GL_NO)
               LL_Children = CAN-FIND(FIRST MAIN-BUFFER WHERE MAIN-BUFFER.GL_Parent = CHART.GL_NO).
     END.
     ELSE DO:
        ASSIGN LL_NoTrans = yes.   
     END.
     ASSIGN LN_OPTION = 1.
     IF CHART.GL_GRP_DETAIL = YES THEN ASSIGN LN_OPTION = 2.
     IF CHART.GL_GRP_3RDP = YES THEN ASSIGN LN_OPTION = 3.
     IF CHART.GL_GRP_RCENTER = YES THEN ASSIGN LN_OPTION = 4.
     IF CHART.GL_DETAIL = YES THEN ASSIGN LN_OPTION = 5.
     IF CHART.GL_LEVEL = 5 AND (CHART.GL_DETAIL = NO AND CHART.GL_RCENTER = NO 
                                                     AND CHART.GL_3RDPARTY = NO) THEN DO:
        ASSIGN LN_OPTION = 5 
               CHART.GL_DETAIL = YES.
     END.
     IF LC_ACTION <> "View" THEN DO:
        IF LC_ACTION = "Edit" AND
           CHART.GL_DETAIL AND CHART.GL_LEVEL <> 5 THEN DO:
           FIND LEDGER WHERE LEDGER.Fiscal_Year = GC_Fiscal
                   AND LEDGER.GL_NO = CHART.GL_NO NO-LOCK NO-ERROR.
           IF AVAILABLE LEDGER THEN DO:         
              ASSIGN LD_FC-Bal = LEDGER.FC_Credit[14] - LEDGER.FC_Debit[14]
                     LD_LC-Bal = LEDGER.LC_Credit[14] - LEDGER.LC_Debit[14]
                     LD_CC-Bal = LEDGER.CC_Credit[14] - LEDGER.CC_Debit[14].
              ASSIGN LN_OPTION:SENSITIVE = (IF LD_FC-Bal + LD_LC-Bal + LD_CC-Bal = 0 THEN YES ELSE NO).
           END.
        END.
        ELSE DO:
           ASSIGN LN_OPTION:SENSITIVE = (IF CHART.GL_LEVEL = 5 OR 
                                            LL_Children OR 
                                            CHART.GL_LEVEL = 1 THEN NO ELSE YES).
        END.
        ASSIGN 
            CHART.GL_NO:SENSITIVE = NO
            CHART.GL_CODE:SENSITIVE = (IF CHART.GL_DETAIL =YES OR CHART.GL_RCENTER = YES THEN YES ELSE NO)
            CHART.GL_TYPE:SENSITIVE = YES
            CHART.CUR_CODE:SENSITIVE = CHART.GL_DETAIL AND LL_NoTrans AND NOT CHART.GL_RCENTER
            CHART.GL_OFFICIAL:SENSITIVE = YES
            CHART.GL_ANALYSIS:SENSITIVE = CHART.GL_DETAIL AND LL_NoTrans AND NOT CHART.GL_RCENTER
            CHART.FORMULA_ID:SENSITIVE = CHART.GL_ANALYSIS
            CHART.OVERRIDE_FORMULA:SENSITIVE = (IF LENGTH(TRIM(CHART.FORMULA_ID))=0 THEN NO ELSE YES)
            CHART.GL_DETAIL:SENSITIVE = NO
            CHART.GL_3RDPARTY:SENSITIVE = NO
            CHART.GL_RCENTER:SENSITIVE = NO.
     END.
          
     IF CHART.Formula_ID <> "" THEN
        RUN lib\GetAnlFr.p(CHART.Formula_ID, no, OUTPUT LC_Formula).
     ELSE LC_Formula = "".
     
     IF CHART.CUR_CODE <> "" THEN DO:
        RUN lib\GetCYDes.p(CHART.Cur_Code, no, OUTPUT LC_WORK).
        ASSIGN LC_CurDesc = ENTRY(1, LC_WORK). 
     END.
     ELSE 
        ASSIGN LC_CURDESC = "".
     
     IF CHART.GL_TYPE <> "" THEN DO:
        RUN lib\GetFull.p ("G/L TYPE", CHART.GL_TYPE, GC_Language, 
                            YES, OUTPUT LC_GLTYPE).
     END.
     ELSE 
        ASSIGN LC_GLTYPE = "".
     DISPLAY {&MAIN-DISPLAY}
             {&LIST-2} 
        WITH FRAME MAIN-UPDATE-FRAME.
  END.
  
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

