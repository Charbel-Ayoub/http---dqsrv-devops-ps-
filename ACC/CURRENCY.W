&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\currency.w
      PURPOSE:  Currency Table
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           CURRENCY

&SCOPED-DEFINE MAIN-TABLE       CURRENCY
&SCOPED-DEFINE MAIN-KEY         CURRENCY.Cur_Code
&SCOPED-DEFINE MAIN-LOG         CURRENCY.Cur_Code
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        BY CURRENCY.Cur_Code
&SCOPED-DEFINE MAIN-BY-2        BY CURRENCY.Cur_Short
&SCOPED-DEFINE MAIN-BY-3        BY CURRENCY.CBCode
&SCOPED-DEFINE MAIN-BY-4        BY CURRENCY.ISOCode
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     {&MAIN-KEY} CURRENCY.Last_Update CURRENCY.User_No
&SCOPED-DEFINE MKL              CURRENCY.Cur_Code
&SCOPED-DEFINE M-DEL-MSG        "Currency: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          CURRENCY.Cur_Desc
&SCOPED-DEFINE MANDATORY-LIST   Cur_Code Cur_Desc Cur_Short CBCode ISOCode Cur_FDesc Cur_AShort Cur_FShort Cur_ADesc
&SCOPED-DEFINE CAPS-LIST        CURRENCY.Cur_Short, CURRENCY.Cur_FShort, CURRENCY.Cur_AShort
&SCOPED-DEFINE RETURN-LIST      CURRENCY.Is_Metal
&SCOPED-DEFINE MAIN-VALIDATE    acc\Currency.vld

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
&ENDIF

/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 4                       /* Disabled      */
       LC_ORDLST_MAIN        = "Internal Code,1,Short Description,2,Central Bank Code,3,ISO Code,4".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_Months   AS CHAR  NO-UNDO.
DEF VAR LC_WeekDays AS CHAR  NO-UNDO.
DEF VAR LC_LocalCur LIKE CURRENCY.Cur_Code.
DEF VAR LC_CtrlCur  LIKE CURRENCY.Cur_Code.
DEF VAR LC_LocalDes LIKE CURRENCY.Cur_Short.
DEF VAR LC_Fiscal   LIKE CYRATES.Fiscal_Year.
DEF VAR LD_Start    AS DATE  NO-UNDO.
DEF VAR LC_Day      AS CHAR  NO-UNDO.
DEF VAR LI_Month    AS INT   NO-UNDO.
DEF VAR LD_Rates    AS DEC EXTENT 99 NO-UNDO.
DEF VAR LD_Diff     AS DEC   NO-UNDO.
DEF VAR LC_Diff     AS CHAR  NO-UNDO.
DEF VAR LL_UPDATE   AS LOG   NO-UNDO.
DEF VAR LC_NextYear AS CHAR  NO-UNDO.
DEF VAR LL_NextYear AS LOG   NO-UNDO.

Run lib\FillCBox.p("Months",   INPUT-OUTPUT LC_Months,   GC_APPLANG).
Run lib\FillCBox.p("WeekDays", INPUT-OUTPUT LC_WeekDays, GC_APPLANG).
Assign LD_Rates = 0
       LL_UPDATE = no
       LC_WeekDays = ENTRY(1,LC_WeekDays,"|").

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
&Scoped-define INTERNAL-TABLES CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CURRENCY.Cur_Code CURRENCY.Cur_Desc ~
CURRENCY.Cur_Short CURRENCY.CBCode CURRENCY.ISOCode ~
IF (CURRENCY.Last_Update = Today OR CURRENCY.Cur_Code =  "01" ) THEN ("") ELSE ("  (Old)") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CURRENCY NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CURRENCY NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW BN_Prev_Year BN_Next_Year CB_Months ~
SEL_Rates ld_Rate Btn_Rates 
&Scoped-Define DISPLAYED-FIELDS CURRENCY.Last_Update CURRENCY.Cur_FDesc ~
CURRENCY.User_No CURRENCY.Cur_ADesc 
&Scoped-define DISPLAYED-TABLES CURRENCY
&Scoped-define FIRST-DISPLAYED-TABLE CURRENCY
&Scoped-Define DISPLAYED-OBJECTS LD_Today CB_Months LC_Year LC_Rates_Hdr ~
SEL_Rates LC_Rate_Label ld_Rate ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_Today LC_Year LC_Rates_Hdr LC_Rate_Label ld_Rate ~
CURRENCY.Last_Update CURRENCY.Cur_FDesc CURRENCY.User_No CURRENCY.Cur_ADesc ~
ORDER-FILL 
&Scoped-define List-2 CURRENCY.CBCode CURRENCY.ISOCode CURRENCY.Cur_Desc ~
CURRENCY.Cur_Short CURRENCY.Cur_FDesc CURRENCY.Cur_FShort ~
CURRENCY.Cur_ADesc CURRENCY.Cur_AShort CURRENCY.Nbr_Dec 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_Next_Year 
     IMAGE-UP FILE "gui/pvforw":U
     IMAGE-DOWN FILE "gui/pvforwd":U
     IMAGE-INSENSITIVE FILE "gui/pvforwx":U
     LABEL "Next year":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON Bn_NxtYearRates 
     LABEL "Next Year Rates" 
     SIZE 30.4 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Prev_Year 
     IMAGE-UP FILE "gui/pvback":U
     IMAGE-DOWN FILE "gui/pvbackd":U
     IMAGE-INSENSITIVE FILE "gui/pvbackx":U
     LABEL "Previous year":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON Btn_Rates 
     LABEL "Update Rates":L 
     SIZE 53.8 BY 1.14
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

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 22.4 BY 1 TOOLTIP "Select Month"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Rates_Hdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 53.8 BY 1.24 TOOLTIP "Current Rate"
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Rate_Label AS CHARACTER FORMAT "X(256)":U 
     LABEL "Today's Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Year AS CHARACTER FORMAT "9999":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.4 BY 1.05 TOOLTIP "Year of Rates"
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE ld_Rate AS DECIMAL FORMAT ">>>,>>9.99<<<<<":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 19.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today is" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.4 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 136.6 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE SEL_Rates AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 53.8 BY 13.52
     FGCOLOR 9 FONT 31 NO-UNDO.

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
     SIZE 76.4 BY 1.95.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.4 BY 2.19.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.4 BY 2.05.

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
     SIZE 51.4 BY 4.43
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 32.4 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CURRENCY.Cur_Code COLUMN-LABEL "Code" FORMAT "99":U COLUMN-FGCOLOR 4
      CURRENCY.Cur_Desc FORMAT "X(39)":U COLUMN-FONT 4
      CURRENCY.Cur_Short FORMAT "X(4)":U COLUMN-FGCOLOR 3
      CURRENCY.CBCode COLUMN-LABEL "CBK-C" FORMAT " 999":U
      CURRENCY.ISOCode COLUMN-LABEL "ISO-C" FORMAT " 999":U
      IF (CURRENCY.Last_Update = Today OR CURRENCY.Cur_Code =  "01" ) THEN ("") ELSE ("  (Old)") COLUMN-LABEL "Rate"
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 81.2 BY 13
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     CURRENCY.Cur_Code AT ROW 1.81 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Your Code"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CURRENCY.CBCode AT ROW 1.81 COL 47.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CURRENCY.ISOCode AT ROW 1.81 COL 69.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CURRENCY.Cur_Desc AT ROW 6 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "English"
          VIEW-AS FILL-IN NATIVE 
          SIZE 48.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CURRENCY.Cur_Short AT ROW 6 COL 65.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CURRENCY.Cur_FDesc AT ROW 7.24 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 48.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CURRENCY.Cur_FShort AT ROW 7.24 COL 65.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CURRENCY.Cur_ADesc AT ROW 8.52 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 48.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CURRENCY.Cur_AShort AT ROW 8.52 COL 77.2 RIGHT-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CURRENCY.Nbr_Dec AT ROW 9.91 COL 15.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "#Decimals" FORMAT "9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CURRENCY.Is_Metal AT ROW 9.91 COL 67.2
          VIEW-AS TOGGLE-BOX
          SIZE 12.4 BY 1
          FGCOLOR 1 FONT 4
     CURRENCY.Last_Update AT ROW 16.52 COL 15.8 COLON-ALIGNED
          LABEL "On"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CURRENCY.User_No AT ROW 16.52 COL 63.2 COLON-ALIGNED
          LABEL "By User no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 18.76 COL 4.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.76 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.76 COL 49.6
     BN_Prev_Main AT ROW 18.76 COL 55.2
     BN_Next_Main AT ROW 18.76 COL 60.8
     BN_Last_Main AT ROW 18.76 COL 66.4
     B_HELP_MAIN AT ROW 18.76 COL 72.8 HELP
          "Help"
     RECT-4 AT ROW 15.95 COL 3.6
     RECT-1 AT ROW 18.48 COL 3.6
     RECT-5 AT ROW 1.29 COL 3.8
     "Full Description" VIEW-AS TEXT
          SIZE 18.6 BY .67 AT ROW 5.19 COL 18.4
     "Short" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 5.19 COL 67.8
     " Rates were last updated" VIEW-AS TEXT
          SIZE 33.8 BY 1.19 AT ROW 15.24 COL 25.8
          FGCOLOR 4 FONT 23
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 139.2 BY 20.67
         FONT 8
         TITLE "Currency Record":L.

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.29 COL 5 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 7.14 COL 5.6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 8.57 COL 5 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 8.57 COL 21.8 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 8.57 COL 56.6 HELP
          "Help"
     RECT-3 AT ROW 8.29 COL 3.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 26.8 ROW 3.24
         SIZE 65 BY 10.81
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 115.6 HELP
          "Set Display Order"
     B_Reports AT ROW 1.62 COL 121.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 126.8 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 132.4 HELP
          "Exit this Process"
     Bn_NxtYearRates AT ROW 1.76 COL 85.2 HELP
          "Create Next Fiscal Year Rates"
     LD_Today AT ROW 1.81 COL 56.2
     MAIN-BRW AT ROW 3.43 COL 2.4 HELP
          "Select Currency"
     BN_Prev_Year AT ROW 3.43 COL 126 HELP
          "Go to Previous year"
     BN_Next_Year AT ROW 3.43 COL 132.4 HELP
          "Go to next year"
     CB_Months AT ROW 3.52 COL 91.6 COLON-ALIGNED HELP
          "Select Month"
     LC_Year AT ROW 3.52 COL 114.6 COLON-ALIGNED NO-LABEL
     LC_Rates_Hdr AT ROW 4.76 COL 83.2 COLON-ALIGNED NO-LABEL
     SEL_Rates AT ROW 6.1 COL 85.2 HELP
          "Currency Rates" NO-LABEL
     LC_Rate_Label AT ROW 16.67 COL 2
     ld_Rate AT ROW 16.67 COL 30.2 COLON-ALIGNED HELP
          "Change Rate & press Enter to Update" NO-LABEL AUTO-RETURN 
     CURRENCY.Last_Update AT ROW 17.76 COL 15.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     CURRENCY.Cur_FDesc AT ROW 17.76 COL 39 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 42.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     CURRENCY.User_No AT ROW 18.86 COL 15.2 COLON-ALIGNED
          LABEL "by User No"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     CURRENCY.Cur_ADesc AT ROW 18.86 COL 39 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 42.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     Btn_Rates AT ROW 19.86 COL 85.2 HELP
          "Press to Update Currency Rates"
     ORDER-FILL AT ROW 20.33 COL 15.2 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.38 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 139.2 BY 20.67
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
         TITLE              = "Currency Table"
         COLUMN             = 11.4
         ROW                = 2.24
         HEIGHT             = 20.67
         WIDTH              = 139.2
         MAX-HEIGHT         = 20.67
         MAX-WIDTH          = 139.2
         VIRTUAL-HEIGHT     = 20.67
         VIRTUAL-WIDTH      = 139.2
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
/* BROWSE-TAB MAIN-BRW LD_Today MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_NxtYearRates IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CURRENCY-MAIN".

/* SETTINGS FOR FILL-IN CURRENCY.Cur_ADesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_FDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CURRENCY.Last_Update IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Rates_Hdr IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Rate_Label IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Year IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_Rate IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FILL-IN CURRENCY.User_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "CURRENCY-FORM".

/* SETTINGS FOR FILL-IN CURRENCY.CBCode IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_ADesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_AShort IN FRAME MAIN-UPDATE-FRAME
   ALIGN-R 2                                                            */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Desc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_FDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_FShort IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN CURRENCY.ISOCode IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX CURRENCY.Is_Metal IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CURRENCY.Is_Metal:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Last_Update IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CURRENCY.Nbr_Dec IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CURRENCY.User_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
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
     _TblList          = "ims.CURRENCY"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.CURRENCY.Cur_Code
"CURRENCY.Cur_Code" "Code" ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CURRENCY.Cur_Desc
"CURRENCY.Cur_Desc" ? "X(39)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" ? ? "character" ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.CBCode
"CURRENCY.CBCode" "CBK-C" " 999" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.ISOCode
"CURRENCY.ISOCode" "ISO-C" " 999" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"IF (CURRENCY.Last_Update = Today OR CURRENCY.Cur_Code =  ""01"" ) THEN ("""") ELSE (""  (Old)"")" "Rate" ? ? ? 12 4 ? ? ? no ? no no ? yes no no "U" "" ""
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Currency Record */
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BN_Next_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Year MAIN-WIN
ON CHOOSE OF BN_Next_Year IN FRAME MAIN-FRAME /* Next year */
DO:
   Assign LC_Fiscal = String(INTEGER(LC_Fiscal) + 1, "9999")
          LC_Year   = LC_Fiscal.
   DISPLAY LC_Year WITH FRAME MAIN-FRAME.
   IF CAN-FIND(CYRATES WHERE CYRATES.Fiscal_Year = LC_Fiscal
                   AND CYRATES.Cur_Code    = CURRENCY.Cur_Code
                   AND CYRATES.Cur_Month   = INTEGER(CB_Months:PRIVATE-DATA)) THEN DO:
      IF DATE(INTEGER(CB_Months:PRIVATE-DATA),1, INTEGER(LC_Fiscal)) <= TODAY THEN DO:
         APPLY "VALUE-CHANGED" TO MAIN-BRW.
         RETURN NO-APPLY.
      END.
      RUN AppMsg IN DQ-LIB1 ("CY0101", "E", OUTPUT LC_WORK).
      Assign LC_Fiscal = String(INTEGER(LC_Fiscal) - 1, "9999")
          LC_Year   = LC_Fiscal.
      DISPLAY LC_Year WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      Assign LC_Fiscal = String(INTEGER(LC_Fiscal) - 1, "9999")
             LC_Year   = LC_Fiscal.
      RUN AppMsg IN DQ-LIB1 ("CY0102", "E", OUTPUT LC_WORK).
      DISPLAY LC_Year WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_NxtYearRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_NxtYearRates MAIN-WIN
ON CHOOSE OF Bn_NxtYearRates IN FRAME MAIN-FRAME /* Next Year Rates */
DO:
   RUN NextYearRates.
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
&Scoped-define SELF-NAME BN_Prev_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Year MAIN-WIN
ON CHOOSE OF BN_Prev_Year IN FRAME MAIN-FRAME /* Previous year */
DO:
  Assign LC_Fiscal = String(INTEGER(LC_Fiscal) - 1, "9999")
          LC_Year   = LC_Fiscal.
   DISPLAY LC_Year WITH FRAME MAIN-FRAME.
   IF CAN-FIND(CYRATES 
                 WHERE CYRATES.Fiscal_Year = LC_Fiscal
                   AND CYRATES.Cur_Code    = CURRENCY.Cur_Code
                   AND CYRATES.Cur_Month   = INTEGER(CB_Months:PRIVATE-DATA))
      THEN DO:
              APPLY "VALUE-CHANGED" TO MAIN-BRW.
              RETURN NO-APPLY.
           END.
      ELSE DO:
              Assign LC_Fiscal = String(INTEGER(LC_Fiscal) + 1, "9999")
                     LC_Year   = LC_Fiscal.
              RUN AppMsg IN DQ-LIB1 ("CY0102", "E", OUTPUT LC_WORK).
              DISPLAY LC_Year WITH FRAME MAIN-FRAME.
           END.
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


&Scoped-define SELF-NAME Btn_Rates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Rates MAIN-WIN
ON CHOOSE OF Btn_Rates IN FRAME MAIN-FRAME /* Update Rates */
DO:
   Def var iMonth AS INT NO-UNDO.
   Def var iFrom  AS INT NO-UNDO.
   Def var iDay   AS INT NO-UNDO.
   Def var ld_NewRate AS Decimal NO-UNDO.

   IF CURRENCY.Last_Update = TODAY THEN DO:
      IF CAN-FIND(FIRST GLDOCHDR WHERE GLDOCHDR.Doc_Date = TODAY) THEN DO:
         {incl\Question.i "CY0015" LL_CHOICE}
         IF NOT LL_CHOICE THEN RETURN NO-APPLY.
      END.
   END.
   
   {incl\wait.i}
   Assign LC_WORK = "Updating Currency Rate -  Please wait...".
   RUN lib\Message.p (MAIN-WIN, LC_WORK, 
                      MSG-FONT, MSG-COLOR, yes, yes, 
                      INPUT-OUTPUT WH_WORK).

   Assign ld_NewRate = Decimal(ld_Rate:SCREEN-VALUE).
   DO TRANSACTION:
      FIND CURRENCY WHERE RECID(CURRENCY) = MAIN-REC EXCLUSIVE NO-WAIT.
      IF NOT AVAILABLE CURRENCY THEN
         {incl\MsgRNA.i "CY9001"}
      Assign CURRENCY.Last_Update = TODAY
             CURRENCY.User_No     = GI_UserNo.
      DO iMonth = Month(TODAY) TO 12:
        FOR EACH CYRATES WHERE CYRATES.Fiscal_Year = GC_Fiscal
                           AND CYRATES.Cur_Code    = CURRENCY.Cur_Code
                           AND CYRATES.Cur_Month   >= iMonth EXCLUSIVE:
            ASSIGN iFrom = (IF iMonth = Month(TODAY) THEN Day(TODAY) ELSE 1)
                   LD_Rates[INTEGER(CURRENCY.Cur_Code)] = LD_NewRate.
            DO iDay = iFrom TO 31:
               Assign Cur_Rate[iDay] = LD_NewRate.
            END.
        END.
      END.
      RUN SYSLOG IN DQ-LIB1 ("C/Y Rate(" + CURRENCY.Cur_Code + ")=" +
                              string(ld_NewRate, ">>>>>9.99<<<<<")).
      IF LL_NextYear THEN DO:
         DO iMonth = 1 TO 12:
           FOR EACH CYRATES WHERE CYRATES.Fiscal_Year = LC_NextYear
                              AND CYRATES.Cur_Code    = CURRENCY.Cur_Code
                              AND CYRATES.Cur_Month   >= iMonth EXCLUSIVE:
               DO iDay = 1 TO 31:
                  Assign Cur_Rate[iDay] = LD_NewRate.
               END.
           END.
         END.
         RUN SYSLOG IN DQ-LIB1 (LC_NextYear + " C/Y Rate(" + CURRENCY.Cur_Code + ")=" +
                                 string(ld_NewRate, ">>>>>9.99<<<<<")).
      END.
   END.
   RUN lib\Message.p (MAIN-WIN, "", 
                      MSG-FONT, MSG-COLOR, yes, yes, 
                      INPUT-OUTPUT WH_WORK). 
   FIND CURRENCY WHERE RECID(CURRENCY) = MAIN-REC NO-LOCK NO-ERROR.
   GET NEXT MAIN-BRW NO-LOCK NO-WAIT.
   IF AVAILABLE CURRENCY
      THEN REPOSITION MAIN-BRW TO RECID RECID(CURRENCY).
      ELSE REPOSITION MAIN-BRW TO RECID MAIN-REC.
   MAIN-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO ld_Rate.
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
   IF CURRENCY.Cur_Code = LC_CtrlCur OR
      CURRENCY.Cur_Code = LC_LocalCur THEN DO:
      MESSAGE "You Cannot Delete this Currency!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CURRENCY.CBCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CURRENCY.CBCode MAIN-WIN
ON LEAVE OF CURRENCY.CBCode IN FRAME MAIN-UPDATE-FRAME /* Central Bank Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.CBCode = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUNIQ.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-WIN
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO:
   Assign CB_Months
          LI_WORK = LOOKUP(CB_Months, CB_Months:LIST-ITEMS).
          /* LI_WORK = CB_Months:LOOKUP(CB_Months). */
   IF  LI_WORK > MONTH(TODAY) AND
      INTEGER(LC_FISCAL) = YEAR(TODAY) THEN DO:
      /* HIDE LC_RATE_LABEL LD_RATE Btn_Rates IN FRAME MAIN-FRAME. */
      Assign SEL_Rates:LIST-ITEMS = "".
      RUN AppMsg IN DQ-LIB1 ("CY0101", "E", OUTPUT LC_WORK).
      Assign LI_WORK = MONTH(TODAY)
             CB_Months:SCREEN-VALUE = ENTRY(LI_WORK, LC_Months)
             CB_Months.
   END.
   Assign CB_Months:PRIVATE-DATA = STRING(LI_WORK, "99").
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CURRENCY.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CURRENCY.Cur_Code MAIN-WIN
ON LEAVE OF CURRENCY.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Your Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Cur_Code = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUNIQ.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CURRENCY.Cur_Short
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CURRENCY.Cur_Short MAIN-WIN
ON LEAVE OF CURRENCY.Cur_Short IN FRAME MAIN-UPDATE-FRAME /* Short */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Cur_Short = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUNIQ.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CURRENCY.ISOCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CURRENCY.ISOCode MAIN-WIN
ON LEAVE OF CURRENCY.ISOCode IN FRAME MAIN-UPDATE-FRAME /* ISO Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.ISOCode = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUNIQ.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME ld_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_Rate MAIN-WIN
ON LEAVE OF ld_Rate IN FRAME MAIN-FRAME
DO:
  IF decimal(ld_Rate:SCREEN-VALUE) <> LD_Work
     THEN LL_UPDATE = yes.
     ELSE LL_UPDATE = no.
     Btn_Rates:Sensitive = yes.
     /*
     THEN Btn_Rates:Sensitive = yes.
     ELSE Btn_Rates:Sensitive = no.
     */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_Rate MAIN-WIN
ON RETURN OF ld_Rate IN FRAME MAIN-FRAME
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_Rate MAIN-WIN
ON TAB OF ld_Rate IN FRAME MAIN-FRAME
DO:
   APPLY "LEAVE" TO SELF.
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
   ASSIGN Btn_Rates:Sensitive = no
          CB_Months:INNER-LINES = 12
          SEL_Rates:TOOLTIP = CURRENCY.Cur_Desc + " Rates"
          Bn_NxtYearRates:SENSITIVE = (LL_NextYear = no) AND
                                      ((MONTH(TODAY) = 12) OR
                                       ((MONTH(TODAY) = 11) AND (DAY(TODAY) > 15)))
          Bn_NxtYearRates:LABEL   = "Create " + LC_NextYear + " Rates"
          Bn_NxtYearRates:TOOLTIP = "Create " + LC_NextYear + " Rates".
   IF CURRENCY.Cur_Code = "01" THEN DO:
      HIDE LC_RATE_LABEL 
           LD_RATE 
           Btn_Rates 
           CURRENCY.Last_Update 
           CURRENCY.User_No
           LC_Rates_Hdr
        IN FRAME MAIN-FRAME. 
      ASSIGN LD_Work = 1.00
             CB_Months:SENSITIVE = no
             BN_Next_Year:SENSITIVE = no
             BN_Prev_Year:SENSITIVE = no
             SEL_Rates:LIST-ITEMS = ""
             LC_Rates_Hdr:SCREEN-VALUE = "".
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN CB_Months:SENSITIVE = yes
             BN_Next_Year:SENSITIVE = (ENTRY(1,BN_Next_Year:PRIVATE-DATA) = "1")
             BN_Prev_Year:SENSITIVE = (ENTRY(1,BN_Prev_Year:PRIVATE-DATA) = "1")
             LC_Rates_Hdr:SCREEN-VALUE = "1 " + CURRENCY.Cur_Short + " = " +
               trim(string(LD_Rates[INTEGER(CURRENCY.Cur_Code)], ">>>,>>9.99<<")) + " " +
                                         LC_LocalDes
                         LC_Rate_Label = "1 " + CURRENCY.Cur_Short + " =".
      DISPLAY LC_Rate_Label.
      VIEW LC_RATE_LABEL 
           LD_RATE 
           Btn_Rates 
           CURRENCY.Last_Update 
           CURRENCY.User_No
           LC_Rates_Hdr
        IN FRAME MAIN-FRAME.
      IF INTEGER(CB_Months:PRIVATE-DATA) = MONTH(TODAY) AND
         INTEGER(LC_Fiscal) = YEAR(TODAY) THEN DO:
         /* MESSAGE "GC_Fiscal" GC_Fiscal skip
                 INTEGER(CB_Months:PRIVATE-DATA). */
         ASSIGN SEL_Rates:FGCOLOR = 9
                LD_Rate:Sensitive = (ENTRY(1,Btn_Rates:PRIVATE-DATA) = "1").
                
         FIND CYRATES WHERE CYRATES.Fiscal_Year = GC_Fiscal 
                        AND CYRATES.Cur_Code    = CURRENCY.Cur_Code
                        AND CYRATES.Cur_Month   = Month(TODAY) NO-LOCK NO-ERROR.
         IF AVAILABLE CYRATES
            THEN ASSIGN LD_Rate = CYRATES.Cur_Rate[Day(TODAY)]
                        LD_Rate:SCREEN-VALUE = string(LD_Rate, ">>>,>>9.99<<<<<").
            ELSE ASSIGN LD_Rate = 0
                        LD_Rate:SCREEN-VALUE = "0.00".
         ASSIGN LD_Work = LD_Rate.
      END.
      ELSE DO WITH FRAME MAIN-FRAME:
         /* MESSAGE "LC_Fiscal" LC_Fiscal skip
                 INTEGER(CB_Months:PRIVATE-DATA). */
         ASSIGN SEL_Rates:FGCOLOR = 12
                LD_Rate = LD_Rates[INTEGER(CURRENCY.Cur_Code)]
                LD_Rate:SENSITIVE = no
                Btn_Rates:SENSITIVE = no.
         FIND CYRATES WHERE CYRATES.Fiscal_Year = LC_Fiscal 
                        AND CYRATES.Cur_Code    = CURRENCY.Cur_Code
                        AND CYRATES.Cur_Month   = INTEGER(CB_Months:PRIVATE-DATA)
                         NO-LOCK NO-ERROR.
         DISPLAY LC_Rate_LABEL
                 LD_Rate.
         IF NOT AVAILABLE CYRATES THEN DO:
            RUN AppMsg IN DQ-LIB1 ("CY0102", "E", OUTPUT LC_WORK).
            ASSIGN SEL_Rates:LIST-ITEMS = "".
            RETURN.
         END.
         /* HIDE LC_RATE_LABEL LD_RATE Btn_Rates IN FRAME MAIN-FRAME. */
      END.
      ASSIGN LI_Month = INTEGER(CB_Months:PRIVATE-DATA)
             LD_Start = date(LI_Month, 1, INTEGER(LC_Fiscal))
             SEL_Rates:LIST-ITEMS = "Week 1"
             LI_WORK  = IF WEEKDAY(LD_START) = 1 THEN 0 ELSE 1.
      DO WHILE MONTH(LD_START) = LI_Month:
         IF LI_Month = MONTH(TODAY) AND LD_START > TODAY THEN LEAVE.
         ASSIGN LC_Day   = Substr(ENTRY(WEEKDAY(LD_START), LC_WeekDays),1,9)
                LD_DIFF  = ((LD_Rate - CYRATES.Cur_Rate[DAY(LD_Start)]) / 
                             CYRATES.Cur_Rate[DAY(LD_Start)]) * 100
                LC_DIFF  = (IF LD_DIFF = 0 
                            THEN (IF LD_Start = TODAY THEN "" ELSE "     same")
                            ELSE (IF LD_DIFF = ? THEN ""
                                  ELSE String(LD_DIFF, " +>>>>9.99%")))
                LC_WORK  = (IF LD_START = TODAY THEN "**" ELSE 
                            (IF WEEKDAY(LD_START) = 1 THEN " ." ELSE "  ")) +
                             string(DAY(LD_START),"99") + " " + LC_Day +
                             FILL(" ",10 - LENGTH(LC_Day)) +
                     String(CYRATES.Cur_Rate[DAY(LD_Start)], ">>>>>9.99<<") +
                     LC_DIFF
                LL_WORK  = SEL_Rates:ADD-LAST(LC_WORK)
                LD_Start = LD_Start + 1.
         IF WEEKDAY(LD_START) = 2 AND 
            MONTH(LD_START) = LI_Month THEN DO:
            ASSIGN LI_WORK = LI_WORK + 1
                   LL_WORK = SEL_Rates:ADD-LAST("Week " + string(LI_WORK, "9")).
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

FIND FIRST SYSENV NO-LOCK NO-ERROR.
Assign LC_LocalCur = SYSENV.Base_Cur
       LC_CtrlCur  = SYSENV.Budget_Cur
       LC_Fiscal = GC_Fiscal
       LC_Year   = LC_Fiscal
       LD_Today  = TODAY
       CB_Months:LIST-ITEMS   = {incl\Months.i}
       CB_Months = ENTRY(MONTH(TODAY), LC_Months)
       CB_Months:PRIVATE-DATA = string(MONTH(TODAY),"99")
       LC_NextYear = STRING(INTEGER(GC_Fiscal) + 1, "9999")
       LL_NextYear = CAN-FIND(CYRATES WHERE CYRATES.Fiscal_Year = LC_NextYear
                                        AND CYRATES.Cur_Code    = "01"
                                        AND CYRATES.Cur_Month   = 1 NO-LOCK).

RUN lib\GetCYDes.p(LC_LocalCur, yes, OUTPUT LC_WORK).
Assign LC_LocalDes = ENTRY(2,LC_WORK).

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{acc\currency.msc}                  /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY LD_Today CB_Months LC_Year LC_Rates_Hdr SEL_Rates LC_Rate_Label 
          ld_Rate ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Last_Update CURRENCY.Cur_FDesc CURRENCY.User_No 
          CURRENCY.Cur_ADesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW BN_Prev_Year BN_Next_Year CB_Months SEL_Rates ld_Rate 
         Btn_Rates 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Code CURRENCY.CBCode CURRENCY.ISOCode CURRENCY.Cur_Desc 
          CURRENCY.Cur_Short CURRENCY.Cur_FDesc CURRENCY.Cur_FShort 
          CURRENCY.Cur_ADesc CURRENCY.Cur_AShort CURRENCY.Nbr_Dec 
          CURRENCY.Last_Update CURRENCY.User_No 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CURRENCY.Cur_Code CURRENCY.CBCode CURRENCY.ISOCode CURRENCY.Cur_Desc 
         CURRENCY.Cur_Short CURRENCY.Cur_FDesc CURRENCY.Cur_FShort 
         CURRENCY.Cur_ADesc CURRENCY.Cur_AShort CURRENCY.Nbr_Dec B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-WIN 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NextYearRates MAIN-WIN 
PROCEDURE NextYearRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "You're Creating C/Y Rates for Fiscal Year:" LC_NextYear SKIP(1)
           "           Sure you want to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   DISABLE Bn_NxtYearRates WITH FRAME MAIN-FRAME.
   LL_NextYear = yes.
   RUN acc\NxtYrCYR.p (LC_NextYear).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   MESSAGE "C/Y Rates for:" LC_NextYear "were Successfully Created."
      VIEW-AS ALERT-BOX INFORMATION.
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    acc\currency.oqr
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

