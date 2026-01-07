&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  Holiday.W
      PURPOSE:  Holiday TABLE Maintenance
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Walid Sayegh
      CREATED:  February 12, 1999

============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           Holiday

&SCOPED-DEFINE MAIN-TABLE       Holiday
&SCOPED-DEFINE MAIN-KEY         HOLIDAY.Cur_Code
&SCOPED-DEFINE MAIN-LOG         HOLIDAY.H_desc
&SCOPED-DEFINE MAIN-WHERE       WHERE HOLIDAY.Cur_Code = LC_CUR AND YEAR(H_DATE) = LN_YY
&SCOPED-DEFINE MAIN-BY-1
&SCOPED-DEFINE MAIN-BY-2
&SCOPED-DEFINE MAIN-BY-3
&SCOPED-DEFINE MANDATORY-LIST
&SCOPED-DEFINE MAIN-VALIDATE    root\holiday.vld
&SCOPED-DEFINE RETURN-LIST      HOLIDAY.H_Fixed
&SCOPED-DEFINE MAIN-ADD-ONE     FALSE
&SCOPED-DEFINE MAIN-DISPLAY     HOLIDAY.Cur_code LC_Fcur
&SCOPED-DEFINE BUTTONS-2
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          H_Date
&SCOPED-DEFINE M-DEL-MSG        "Holiday: " + HOLIDAY.H_desc SKIP(1) ~
                                "Proceed with DELETE"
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
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF
/* Functions          */
{incl\GetNewDate.i}
/* incl\GetValueDate.i  */


/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR GL_AGC_ADD AS LOG INIT Yes NO-UNDO.

DEF VAR LC_CUR    AS CHAR   NO-UNDO.
DEF VAR LN_YY     AS INT    NO-UNDO.

DEF VAR LC_CpyCy AS CHAR NO-UNDO.
DEF VAR LC_CpyDs AS CHAR NO-UNDO.
/* DEF VAR LN_CpyYr AS INT NO-UNDO. */

DEF TEMP-TABLE BUF-HOLIDAY LIKE HOLIDAY.

ASSIGN LN_YY   = YEAR(TODAY)
       LC_CUR  = "01".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DIALOG2
&Scoped-define BROWSE-NAME CUR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CURRENCY HOLIDAY

/* Definitions for BROWSE CUR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-CUR-BRW CURRENCY.Cur_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CUR-BRW 
&Scoped-define QUERY-STRING-CUR-BRW FOR EACH CURRENCY NO-LOCK
&Scoped-define OPEN-QUERY-CUR-BRW OPEN QUERY CUR-BRW FOR EACH CURRENCY NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CUR-BRW CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-CUR-BRW CURRENCY


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW HOLIDAY.H_DATE HOLIDAY.H_desc ~
HOLIDAY.H_Fixed 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH HOLIDAY ~
      WHERE HOLIDAY.Cur_code = LC_CUR AND YEAR(H_DATE) = LN_YEAR NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH HOLIDAY ~
      WHERE HOLIDAY.Cur_code = LC_CUR AND YEAR(H_DATE) = LN_YEAR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW HOLIDAY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW HOLIDAY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-CUR-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Dn D_Cur D_Date C_Prd L_FRX L_Mat L_Val ~
B_OK-2 RECT-57 RECT-58 RECT-59 
&Scoped-Define DISPLAYED-OBJECTS D_Cur D_Date C_Prd L_FRX L_Mat L_Val ~
V_DATE 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 HOLIDAY.H_DATE HOLIDAY.H_desc HOLIDAY.H_Fixed 
&Scoped-define List-4 LL-DAY1 LL-FX1 LL-DAY2 LL-FX2 LL-DAY3 LL-FX3 LL-DAY4 ~
LL-FX4 LL-DAY5 LL-FX5 LL-DAY6 LL-FX6 LL-DAY7 LL-FX7 
&Scoped-define List-5 B_Open B_Add B_Edit B_Delete Btn_Done BT-PREVIOUS ~
BT-NEXT BN_COPY LN_YEAR CUR-BRW MAIN-BRW BN-Copy BN-Paste 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-CUR-BRW 
       MENU-ITEM m_Copy         LABEL "&Copy"         
       MENU-ITEM m_Paste        LABEL "&Paste"        
              DISABLED.


/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Dn 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK-2 
     LABEL "&Compute" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE C_Prd AS CHARACTER FORMAT "XXX":U INITIAL "2Q" 
     LABEL "Period" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE D_Cur AS CHARACTER FORMAT "99":U INITIAL "01" 
     LABEL "C/y" 
     VIEW-AS FILL-IN 
     SIZE 6.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE D_Date AS DATE FORMAT "99/99/9999":U INITIAL 12/31/98 
     LABEL "Date" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE V_DATE AS DATE FORMAT "99/99/9999":U 
     LABEL "Value Date" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-57
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 70 BY 1.19.

DEFINE RECTANGLE RECT-58
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 70 BY 1.62.

DEFINE RECTANGLE RECT-59
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 70 BY 4.52.

DEFINE VARIABLE L_FRX AS LOGICAL INITIAL no 
     LABEL "Check Forex" 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE L_Mat AS LOGICAL INITIAL yes 
     LABEL "Is Maturity" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE L_Val AS LOGICAL INITIAL yes 
     LABEL "Value Date" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE BUTTON BN-Copy 
     LABEL "Copy" 
     SIZE 9 BY 1.14.

DEFINE BUTTON BN-OFFDAY 
     LABEL "Update Off Days" 
     SIZE 37 BY 1.38.

DEFINE BUTTON BN-Paste 
     LABEL "Paste" 
     SIZE 28.2 BY 1.14.

DEFINE BUTTON BN_COPY 
     LABEL "Copy To ..." 
     SIZE 18 BY 1.14.

DEFINE BUTTON BT-NEXT 
     IMAGE-UP FILE "adeicon\pvforw":U
     IMAGE-DOWN FILE "adeicon\pvfirstd":U
     IMAGE-INSENSITIVE FILE "adeicon\pvforwx":U
     LABEL "Next Year" 
     SIZE 6.8 BY 1.14.

DEFINE BUTTON BT-PREVIOUS 
     IMAGE-UP FILE "adeicon\pvback":U
     IMAGE-DOWN FILE "adeicon\pvbackd":U
     IMAGE-INSENSITIVE FILE "adeicon\pvbackx":U
     LABEL "Previous Year" 
     SIZE 7.6 BY 1.14.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON BT_NDATE 
     LABEL "Valid Date" 
     SIZE 13.4 BY 1.14.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_OFF DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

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

DEFINE BUTTON B_OK_OFF AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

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

DEFINE VARIABLE LN_YEAR AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 9 BY 1
     FONT 6 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 2 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18 BY 5.52.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18 BY 5.52.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 105 BY 1.91
     BGCOLOR 8 .

DEFINE VARIABLE LL-DAY1 AS LOGICAL INITIAL no 
     LABEL "Sunday" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 NO-UNDO.

DEFINE VARIABLE LL-DAY2 AS LOGICAL INITIAL no 
     LABEL "Monday" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 NO-UNDO.

DEFINE VARIABLE LL-DAY3 AS LOGICAL INITIAL no 
     LABEL "Tuesday" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 NO-UNDO.

DEFINE VARIABLE LL-DAY4 AS LOGICAL INITIAL no 
     LABEL "Wednesday" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81 NO-UNDO.

DEFINE VARIABLE LL-DAY5 AS LOGICAL INITIAL no 
     LABEL "Thursday" 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .81 NO-UNDO.

DEFINE VARIABLE LL-DAY6 AS LOGICAL INITIAL no 
     LABEL "Friday" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 NO-UNDO.

DEFINE VARIABLE LL-DAY7 AS LOGICAL INITIAL no 
     LABEL "Saturday" 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .81 NO-UNDO.

DEFINE VARIABLE LL-FX1 AS LOGICAL INITIAL no 
     LABEL "Sunday" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 NO-UNDO.

DEFINE VARIABLE LL-FX2 AS LOGICAL INITIAL no 
     LABEL "Monday" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 NO-UNDO.

DEFINE VARIABLE LL-FX3 AS LOGICAL INITIAL no 
     LABEL "Tuesday" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 NO-UNDO.

DEFINE VARIABLE LL-FX4 AS LOGICAL INITIAL no 
     LABEL "Wednesday" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81 NO-UNDO.

DEFINE VARIABLE LL-FX5 AS LOGICAL INITIAL no 
     LABEL "Thursday" 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .81 NO-UNDO.

DEFINE VARIABLE LL-FX6 AS LOGICAL INITIAL no 
     LABEL "Friday" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 NO-UNDO.

DEFINE VARIABLE LL-FX7 AS LOGICAL INITIAL no 
     LABEL "Saturday" 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .81 NO-UNDO.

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

DEFINE VARIABLE LC_FCUR AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 45.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 72 BY 1.81.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72 BY 6.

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
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 9  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CUR-BRW FOR 
      CURRENCY SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      HOLIDAY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CUR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CUR-BRW MAIN-WIN _STRUCTURED
  QUERY CUR-BRW NO-LOCK DISPLAY
      CURRENCY.Cur_Desc COLUMN-LABEL "Currency" FORMAT "X(33)":U
            WIDTH 33.4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 38 BY 9.1
         BGCOLOR 15 FGCOLOR 1  EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      HOLIDAY.H_DATE COLUMN-LABEL " Holiday  Date" FORMAT "99/99/9999":U
      HOLIDAY.H_desc FORMAT "X(40)":U
      HOLIDAY.H_Fixed FORMAT "yes/no":U WIDTH 5.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 65 BY 17.95
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.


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
         AT COL 8.2 ROW 5.24
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_FCUR AT ROW 2.29 COL 24.8 COLON-ALIGNED NO-LABEL
     HOLIDAY.Cur_Code AT ROW 2.29 COL 18 COLON-ALIGNED
          LABEL "C/y"
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     HOLIDAY.H_DATE AT ROW 3.62 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     HOLIDAY.H_desc AT ROW 4.95 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 53 BY 1
          BGCOLOR 15 FGCOLOR 1 
     HOLIDAY.H_Fixed AT ROW 6.29 COL 20.2
          VIEW-AS TOGGLE-BOX
          SIZE 12 BY .81
          FGCOLOR 1 
     B_OK_MAIN AT ROW 8.43 COL 5.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 8.43 COL 21.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 8.43 COL 45.6
     BN_Prev_Main AT ROW 8.43 COL 51.6
     BN_Next_Main AT ROW 8.43 COL 57.6
     BN_Last_Main AT ROW 8.43 COL 63.6
     B_HELP_MAIN AT ROW 8.43 COL 69.6 HELP
          "Help"
     RECT-1 AT ROW 8.14 COL 4.6
     RECT-8 AT ROW 1.67 COL 4.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 16.6 ROW 3.05
         SIZE 78.2 BY 9.43
         FONT 8.

DEFINE FRAME DIALOG2
     Btn_Dn AT ROW 1.57 COL 65.2 HELP
          "Exit Compute"
     D_Cur AT ROW 1.81 COL 10.8 COLON-ALIGNED HELP
          "Enter Currency" DEBLANK  AUTO-RETURN 
     D_Date AT ROW 3 COL 10.8 COLON-ALIGNED HELP
          "ENTER DATE" DEBLANK  AUTO-RETURN 
     C_Prd AT ROW 4.38 COL 11 COLON-ALIGNED HELP
          "ENTER A Period" DEBLANK  AUTO-RETURN 
     L_FRX AT ROW 5.91 COL 7 HELP
          "Forex"
     L_Mat AT ROW 5.91 COL 31 HELP
          "Maturity Date"
     L_Val AT ROW 5.91 COL 53 HELP
          "Maturity Date"
     B_OK-2 AT ROW 7.1 COL 4.4 HELP
          "CALCULATE NEW DATE"
     V_DATE AT ROW 7.19 COL 46.2 COLON-ALIGNED HELP
          "RETURN VALUE DATE"
     RECT-57 AT ROW 5.76 COL 1.8
     RECT-58 AT ROW 6.86 COL 1.8
     RECT-59 AT ROW 1.33 COL 1.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 18.8 ROW 3.81
         SIZE 72 BY 7.86.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.48 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.48 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.48 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.48 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.48 COL 84 HELP
          "Set Display Order"
     B_Reports AT ROW 1.48 COL 89.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.48 COL 94.8 HELP
          "Help"
     Btn_Done AT ROW 1.48 COL 100.2 HELP
          "Exit this Process"
     BT_NDATE AT ROW 1.52 COL 26.8 HELP
          "NEW WORK DATE"
     BT-PREVIOUS AT ROW 1.52 COL 40.6 HELP
          "Previous Year"
     BT-NEXT AT ROW 1.52 COL 57.4 HELP
          "Next Year"
     BN_COPY AT ROW 1.52 COL 65 HELP
          "Copy To Next Year"
     LN_YEAR AT ROW 1.62 COL 46 COLON-ALIGNED NO-LABEL
     CUR-BRW AT ROW 3.38 COL 2
     ORDER-FILL AT ROW 3.38 COL 38 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 3.38 COL 42 HELP
          "Select Holiday"
     BN-Copy AT ROW 12.67 COL 2 HELP
          "Copy Currency"
     BN-Paste AT ROW 12.67 COL 12 HELP
          "Paste Currency"
     LL-DAY1 AT ROW 15.05 COL 4
     LL-FX1 AT ROW 15.05 COL 23
     LL-DAY2 AT ROW 15.76 COL 4
     LL-FX2 AT ROW 15.76 COL 23
     LL-DAY3 AT ROW 16.48 COL 4
     LL-FX3 AT ROW 16.48 COL 23
     LL-DAY4 AT ROW 17.19 COL 4
     LL-FX4 AT ROW 17.19 COL 23
     LL-DAY5 AT ROW 17.91 COL 4
     LL-FX5 AT ROW 17.91 COL 23
     LL-DAY6 AT ROW 18.62 COL 4
     LL-FX6 AT ROW 18.62 COL 23
     LL-DAY7 AT ROW 19.33 COL 4
     LL-FX7 AT ROW 19.33 COL 23
     BN-OFFDAY AT ROW 20.52 COL 3 HELP
          "Paste Currency"
     B_OK_OFF AT ROW 20.52 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_OFF AT ROW 20.52 COL 23 HELP
          "Abort Update & Exit"
     TOOLBAR-RECT AT ROW 1.14 COL 2
     RECT-11 AT ROW 14.76 COL 22
     RECT-9 AT ROW 14.76 COL 3
     " Forex Off" VIEW-AS TEXT
          SIZE 10 BY .67 AT ROW 14.19 COL 22
          BGCOLOR 0 FGCOLOR 15 
     " Days Off" VIEW-AS TEXT
          SIZE 10 BY .76 AT ROW 14.1 COL 3
          BGCOLOR 0 FGCOLOR 15 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 107.2 BY 21.05.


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
         TITLE              = "Days Off Calendar"
         COLUMN             = 15.2
         ROW                = 4.14
         HEIGHT             = 21.14
         WIDTH              = 107.2
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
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
/* SETTINGS FOR FRAME DIALOG2
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME DIALOG2:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN V_DATE IN FRAME DIALOG2
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB CUR-BRW LN_YEAR MAIN-FRAME */
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* SETTINGS FOR BUTTON BN-Copy IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON BN-Paste IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR BUTTON BN_COPY IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON BT-NEXT IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON BT-PREVIOUS IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON Btn_Done IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON B_Cancel_OFF IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_OFF:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   5                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Reports-MAIN".

/* SETTINGS FOR BUTTON B_OK_OFF IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_OFF:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BROWSE CUR-BRW IN FRAME MAIN-FRAME
   5                                                                    */
ASSIGN 
       CUR-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-CUR-BRW:HANDLE.

/* SETTINGS FOR TOGGLE-BOX LL-DAY1 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-DAY2 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-DAY3 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-DAY4 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-DAY5 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-DAY6 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-DAY7 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-FX1 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-FX2 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-FX3 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-FX4 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-FX5 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-FX6 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL-FX7 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LN_YEAR IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "REPORTS-FORM".

/* SETTINGS FOR FILL-IN HOLIDAY.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN HOLIDAY.H_DATE IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN HOLIDAY.H_desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX HOLIDAY.H_Fixed IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_FCUR IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CUR-BRW
/* Query rebuild information for BROWSE CUR-BRW
     _TblList          = "ims.CURRENCY"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.CURRENCY.Cur_Desc
"CURRENCY.Cur_Desc" "Currency" "X(33)" "character" ? ? ? ? ? ? no ? no no "33.4" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CUR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME DIALOG2
/* Query rebuild information for FRAME DIALOG2
     _Query            is NOT OPENED
*/  /* FRAME DIALOG2 */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.HOLIDAY"
     _Options          = "NO-LOCK"
     _Where[1]         = "HOLIDAY.Cur_code = LC_CUR AND YEAR(H_DATE) = LN_YEAR"
     _FldNameList[1]   > ims.HOLIDAY.H_DATE
"HOLIDAY.H_DATE" " Holiday  Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.HOLIDAY.H_desc
     _FldNameList[3]   > ims.HOLIDAY.H_Fixed
"HOLIDAY.H_Fixed" ? ? "logical" ? ? ? ? ? ? no ? no no "5.6" yes no no "U" "" ""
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
ON ENTRY OF FRAME MAIN-FRAME
DO:
  HIDE FRAME DIALOG1.
  ASSIGN BT_NDATE:VISIBLE = (GL_Develop)
         LN_YEAR   = YEAR(TODAY)
         LN_YEAR:SCREEN-VALUE = STRING(LN_YEAR,"9999")
         BN_COPY:LABEL = "Paste &To " + string( LN_YY + 1 ).
  APPLY "LEAVE" TO LN_YEAR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-UPDATE-FRAME
DO:

  IF LC_ACTION = "VIEW" THEN HOLIDAY.H_Fixed:SENSITIVE = YES.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BN-Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-Copy MAIN-WIN
ON CHOOSE OF BN-Copy IN FRAME MAIN-FRAME /* Copy */
DO:
   {INCL\TM-ANYBT.I}
   ASSIGN LC_CpyCy = LC_CUR
          LC_CpyDs = Currency.Cur_Short.
/* ASSIGN LN_CpyYr = LN_YEAR. */

   APPLY "VALUE-CHANGED" TO CUR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN-OFFDAY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-OFFDAY MAIN-WIN
ON CHOOSE OF BN-OFFDAY IN FRAME MAIN-FRAME /* Update Off Days */
DO:
{INCL\TM-ANYBT.I}
  Find currency where currency.cur_code = LC_CUR exclusive-lock NO-WAIT NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN DO:
     RETURN NO-APPLY.
  END.
  ELSE DO WITH FRAME MAIN-FRAME:
    disable {&LIST-5}.
    enable {&LIST-4}.
    assign bn-offday:visible = no
           B_ok_off:visible  = yes
           B_Cancel_off:visible = yes
           B_ok_off:SENSITIVE  = yes
           B_Cancel_off:SENSITIVE = yes.
    if bt_ndate:visible then bt_ndate:visible = false.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN-Paste
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-Paste MAIN-WIN
ON CHOOSE OF BN-Paste IN FRAME MAIN-FRAME /* Paste */
DO:
{INCL\TM-ANYBT.I}
  IF LC_CpyCy = LC_CUR /* AND LN_CpyYr = LN_YEAR */ THEN RETURN NO-APPLY.
  RUN Creat_NxtCy.
  APPLY "VALUE-CHANGED" TO CUR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_COPY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_COPY MAIN-WIN
ON CHOOSE OF BN_COPY IN FRAME MAIN-FRAME /* Copy To ... */
DO:
  {INCL\TM-ANYBT.I}
  RUN CREAT_NXTYR.
  APPLY "LEAVE" TO LN_YEAR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
{INCL\TM-ANYBT.I}
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
{INCL\TM-ANYBT.I}
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
{INCL\TM-ANYBT.I}
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
{INCL\TM-ANYBT.I}
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BT-NEXT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BT-NEXT MAIN-WIN
ON CHOOSE OF BT-NEXT IN FRAME MAIN-FRAME /* Next Year */
DO:
{INCL\TM-ANYBT.I}
      IF LN_YEAR < LN_YY + 1 THEN ASSIGN LN_YEAR = LN_YEAR + 1.
      LN_YEAR:SCREEN-VALUE = STRING(LN_YEAR) .
      APPLY "LEAVE" TO LN_YEAR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BT-PREVIOUS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BT-PREVIOUS MAIN-WIN
ON CHOOSE OF BT-PREVIOUS IN FRAME MAIN-FRAME /* Previous Year */
DO:
{INCL\TM-ANYBT.I}
   ASSIGN LN_YEAR = LN_YEAR - 1 .
   LN_YEAR:SCREEN-VALUE = STRING(LN_YEAR) .
   APPLY "LEAVE" TO LN_YEAR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME DIALOG2
&Scoped-define SELF-NAME Btn_Dn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Dn MAIN-WIN
ON CHOOSE OF Btn_Dn IN FRAME DIALOG2 /* Done */
DO:
{INCL\TM-ANYBT.I}
   HIDE FRAME DIALOG2 .
   VIEW FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
{INCL\TM-ANYBT.I}
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BT_NDATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BT_NDATE MAIN-WIN
ON CHOOSE OF BT_NDATE IN FRAME MAIN-FRAME /* Valid Date */
DO:
{INCL\TM-ANYBT.I}
   HIDE FRAME MAIN-FRAME.
   VIEW FRAME DIALOG2.
   APPLY "ENTRY" TO D_DATE .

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
{INCL\TM-ANYBT.I}
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Cancel_OFF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_OFF MAIN-WIN
ON CHOOSE OF B_Cancel_OFF IN FRAME MAIN-FRAME /* Cancel */
DO:
{INCL\TM-ANYBT.I}
 DO WITH FRAME MAIN-FRAME:
    enable  {&LIST-5}.
    disable {&LIST-4}.
    assign BT_NDATE:VISIBLE = (GL_Develop)
           bn-offday:visible = yes
           B_ok_off:visible  = no
           B_Cancel_off:visible = no
           B_ok_off:SENSITIVE  = no
           B_Cancel_off:SENSITIVE = no.
    Find currency where currency.cur_code = LC_CUR NO-LOCK NO-ERROR.
 END.

 RUN Update_off(yes).
 APPLY "VALUE-CHANGED" TO CUR-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
    {incl\TM-del.i}
    APPLY "LEAVE" TO LN_YEAR.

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
{INCL\TM-ANYBT.I}
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME /* Help */
DO:
{INCL\TM-ANYBT.I}
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
{INCL\TM-ANYBT.I}
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME DIALOG2
&Scoped-define SELF-NAME B_OK-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK-2 MAIN-WIN
ON CHOOSE OF B_OK-2 IN FRAME DIALOG2 /* Compute */
DO:

{INCL\TM-ANYBT.I}
  assign V_DATE:SCREEN-VALUE =  string(GetNewDate(D_CUR:SCREEN-VALUE, DATE(D_Date:SCREEN-VALUE), C_PRD:SCREEN-VALUE, L_FRX, L_Mat, L_Val )  ) .

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
{INCL\TM-ANYBT.I}
/* IF AGENCY.AGC_NO:SCREEN-VALUE = "" OR  AGENCY.AGC_DES:SCREEN-VALUE = "" THEN RETURN NO-APPLY.*/
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_OK_OFF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_OFF MAIN-WIN
ON CHOOSE OF B_OK_OFF IN FRAME MAIN-FRAME /* OK */
DO:
{INCL\TM-ANYBT.I}
DEF VAR LI_LEN AS INT INIT 4 NO-UNDO.
DEF VAR LC_LEN AS CHAR NO-UNDO.
LC_LEN = STRING(LI_LEN / 2).
CREATCUR-LOOP:
DO TRANSACTION
   ON ERROR  UNDO, LEAVE
   ON ENDKEY UNDO, LEAVE
   ON STOP   UNDO, LEAVE
   ON QUIT   UNDO, LEAVE
   WITH FRAME MAIN-FRAME:

   ASSIGN LC_WORK = ""
          LC_WORK = LC_WORK + (IF LL-DAY1 THEN ",1" ELSE "")
          LC_WORK = LC_WORK + (IF LL-DAY2 THEN ",2" ELSE "")
          LC_WORK = LC_WORK + (IF LL-DAY3 THEN ",3" ELSE "")
          LC_WORK = LC_WORK + (IF LL-DAY4 THEN ",4" ELSE "")
          LC_WORK = LC_WORK + (IF LL-DAY5 THEN ",5" ELSE "")
          LC_WORK = LC_WORK + (IF LL-DAY6 THEN ",6" ELSE "")
          LC_WORK = LC_WORK + (IF LL-DAY7 THEN ",7" ELSE "").
   IF LENGTH(LC_WORK) > LI_LEN THEN DO:
      {incl\MsgAdd.i "HY0001" LC_LEN }
      UNDO, LEAVE.
   END.
   ASSIGN CURRENCY.CUR_DAYOFF = SUBSTR(LC_WORK,2).

   ASSIGN LC_WORK = ""
          LC_WORK = LC_WORK + (IF LL-FX1 THEN ",1" ELSE "")
          LC_WORK = LC_WORK + (IF LL-FX2 THEN ",2" ELSE "")
          LC_WORK = LC_WORK + (IF LL-FX3 THEN ",3" ELSE "")
          LC_WORK = LC_WORK + (IF LL-FX4 THEN ",4" ELSE "")
          LC_WORK = LC_WORK + (IF LL-FX5 THEN ",5" ELSE "")
          LC_WORK = LC_WORK + (IF LL-FX6 THEN ",6" ELSE "")
          LC_WORK = LC_WORK + (IF LL-FX7 THEN ",7" ELSE "").
   IF LENGTH(LC_WORK) > LI_LEN THEN DO:
      {incl\MsgAdd.i "HY0002" LC_LEN }
      UNDO, LEAVE.
   END.

   ASSIGN CURRENCY.CUR_FXOFF = SUBSTR(LC_WORK,2).

   APPLY "CHOOSE" TO B_Cancel_OFF.
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
{INCL\TM-ANYBT.I}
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


&Scoped-define BROWSE-NAME CUR-BRW
&Scoped-define SELF-NAME CUR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CUR-BRW MAIN-WIN
ON VALUE-CHANGED OF CUR-BRW IN FRAME MAIN-FRAME
DO:

  ASSIGN LC_CUR = CURRENCY.Cur_Code.
  IF ( LC_CpyCy <> "" and LC_CpyCy <> LC_Cur ) THEN
       ASSIGN BN-Paste:LABEL = "Paste From " + LC_CpyDs + " to " + Currency.Cur_Short.
  ELSE ASSIGN BN-Paste:LABEL = "Paste".
  assign BN-Paste:SENSITIVE = ( LC_CpyCy <> "" and LC_CpyCy <> LC_Cur )
         MENU-ITEM M_Paste:SENSITIVE IN MENU POPUP-MENU-CUR-BRW = BN-Paste:SENSITIVE .
                                               /* AND LN_CpyYr <> LN_Year ). */

  RUN Update_off(yes).

  {&OPEN-QUERY-MAIN-BRW}
  APPLY "ENTRY" TO MAIN-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME HOLIDAY.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOLIDAY.Cur_Code MAIN-WIN
ON HELP OF HOLIDAY.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* C/y */
DO:
    &SCOPED-DEFINE DESC-FIELD         LC_FCur
    &SCOPED-DEFINE DISPLAY-MSG        yes

    {incl\FldHelp.i "help\cur_code.w (false, INPUT-OUTPUT LC_RETURN)" }

    &UNDEFINE DESC-FIELD
    &UNDEFINE DISPLAY-MSG

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOLIDAY.Cur_Code MAIN-WIN
ON LEAVE OF HOLIDAY.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* C/y */
DO:
    &SCOPED-DEFINE DESC-FIELD         LC_FCur
    &SCOPED-DEFINE DISPLAY-MSG        yes
    ASSIGN {&SELF-NAME}.
    {incl\IFHelpGo.i}
    RUN lib\GetCyDes.p ({&SELF-NAME}, {&DISPLAY-MSG} , OUTPUT LC_WORK ).
    {&DESC-FIELD}:SCREEN-VALUE = ENTRY( 1 , Lc_work ).
    IF RETURN-VALUE = "ERROR" THEN do:
       APPLY "HELP" TO SELF.
       RETURN NO-APPLY.
    end.
    &UNDEFINE DESC-FIELD
    &UNDEFINE DISPLAY-MSG

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME HOLIDAY.H_DATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOLIDAY.H_DATE MAIN-WIN
ON LEAVE OF HOLIDAY.H_DATE IN FRAME MAIN-UPDATE-FRAME /* Date */
DO:

  IF YEAR(DATE({&SELF-NAME}:SCREEN-VALUE)) <> LN_YEAR THEN DO:
     {incl\MsgAdd.i "HY0003" LN_YEAR }
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME HOLIDAY.H_Fixed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOLIDAY.H_Fixed MAIN-WIN
ON VALUE-CHANGED OF HOLIDAY.H_Fixed IN FRAME MAIN-UPDATE-FRAME /* Fixed */
DO:
   IF LC_ACTION = "VIEW" THEN {INCL\NOCHGTB.I}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL-DAY1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-DAY1 MAIN-WIN
ON VALUE-CHANGED OF LL-DAY1 IN FRAME MAIN-FRAME /* Sunday */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-DAY2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-DAY2 MAIN-WIN
ON VALUE-CHANGED OF LL-DAY2 IN FRAME MAIN-FRAME /* Monday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-DAY3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-DAY3 MAIN-WIN
ON VALUE-CHANGED OF LL-DAY3 IN FRAME MAIN-FRAME /* Tuesday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-DAY4
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-DAY4 MAIN-WIN
ON VALUE-CHANGED OF LL-DAY4 IN FRAME MAIN-FRAME /* Wednesday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-DAY5
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-DAY5 MAIN-WIN
ON VALUE-CHANGED OF LL-DAY5 IN FRAME MAIN-FRAME /* Thursday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-DAY6
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-DAY6 MAIN-WIN
ON VALUE-CHANGED OF LL-DAY6 IN FRAME MAIN-FRAME /* Friday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-DAY7
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-DAY7 MAIN-WIN
ON VALUE-CHANGED OF LL-DAY7 IN FRAME MAIN-FRAME /* Saturday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-FX1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-FX1 MAIN-WIN
ON VALUE-CHANGED OF LL-FX1 IN FRAME MAIN-FRAME /* Sunday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-FX2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-FX2 MAIN-WIN
ON VALUE-CHANGED OF LL-FX2 IN FRAME MAIN-FRAME /* Monday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-FX3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-FX3 MAIN-WIN
ON VALUE-CHANGED OF LL-FX3 IN FRAME MAIN-FRAME /* Tuesday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-FX4
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-FX4 MAIN-WIN
ON VALUE-CHANGED OF LL-FX4 IN FRAME MAIN-FRAME /* Wednesday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-FX5
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-FX5 MAIN-WIN
ON VALUE-CHANGED OF LL-FX5 IN FRAME MAIN-FRAME /* Thursday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-FX6
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-FX6 MAIN-WIN
ON VALUE-CHANGED OF LL-FX6 IN FRAME MAIN-FRAME /* Friday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-FX7
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-FX7 MAIN-WIN
ON VALUE-CHANGED OF LL-FX7 IN FRAME MAIN-FRAME /* Saturday */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LN_YEAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LN_YEAR MAIN-WIN
ON LEAVE OF LN_YEAR IN FRAME MAIN-FRAME
DO:
    ASSIGN LN_YEAR.
    IF LN_YEAR <> LN_YY THEN ASSIGN BN_COPY:VISIBLE = NO
                                    BN-COPY:VISIBLE = NO
                                    BN-PASTE:VISIBLE = NO.
       ELSE                  ASSIGN BN_COPY:VISIBLE = YES
                                    BN-COPY:VISIBLE = YES
                                    BN-PASTE:VISIBLE = YES.
    {&OPEN-QUERY-MAIN-BRW}
    APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME DIALOG2
&Scoped-define SELF-NAME L_FRX
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL L_FRX MAIN-WIN
ON VALUE-CHANGED OF L_FRX IN FRAME DIALOG2 /* Check Forex */
DO:
  assign L_FRX.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME L_Mat
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL L_Mat MAIN-WIN
ON VALUE-CHANGED OF L_Mat IN FRAME DIALOG2 /* Is Maturity */
DO:
  assign L_Mat.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME L_Val
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL L_Val MAIN-WIN
ON VALUE-CHANGED OF L_Val IN FRAME DIALOG2 /* Value Date */
DO:
  assign L_Val.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Delete.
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
  IF B_Add:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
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


&Scoped-define SELF-NAME m_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Copy MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Copy /* Copy */
DO:
  APPLY "CHOOSE" TO BN-COPY IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Paste
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Paste MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Paste /* Paste */
DO:
  APPLY "CHOOSE" TO BN-PASTE  IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME DIALOG2
&Scoped-define BROWSE-NAME CUR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */


{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{root\holiday.msc}                  /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREAT_NVALUE MAIN-WIN 
PROCEDURE CREAT_NVALUE :
/*------------------------------------------------------------------------------
  Purpose:     CREAT_NVALUE
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DO WITH FRAME DIALOG2:
/*
DEF INPUT  PARAMETER LC_CY    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER LD_DATE  AS DATE NO-UNDO.
DEF INPUT  PARAMETER LI_NUM   AS INT  NO-UNDO.
DEF INPUT  PARAMETER LL_FRX   AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER LD_VDATE AS DATE NO-UNDO.
LD_VDATE = LD_DATE.
REPEAT :
        LD_VDATE = LD_VDATE + 1 .
        IF  NOT ( CAN-FIND (HOLIDAY WHERE HOLIDAY.Cur_Code = LC_CY AND HOLIDAY.H_DATE = LD_VDATE) OR WEEKDAY(LD_DATE) = 1 )
               THEN LI_NUM = LI_NUM - 1 .
        IF  LI_NUM = 0  THEN LEAVE .
END.

*/
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Creat_NxtCy MAIN-WIN 
PROCEDURE Creat_NxtCy :
/*------------------------------------------------------------------------------
  Purpose:     Creat_NxtCy.
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/

DEF VAR LL_CREC AS RECID NO-UNDO.
DEF VAR GONE AS LOG NO-UNDO.

/* UNDO NXTYR-LOOP,RETURN "ERROR". */

NXTCY-LOOP:
DO TRANSACTION
   ON ERROR  UNDO,RETURN "ERROR"
   ON ENDKEY UNDO,RETURN "ERROR"
   ON STOP   UNDO,RETURN "ERROR"
   ON QUIT   UNDO,RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FOR EACH HOLIDAY WHERE HOLIDAY.Cur_Code = LC_CpyCy /*and YEAR(HOLIDAY.H_DATE) = LN_CpyYr */ NO-LOCK:
       CREATE BUF-HOLIDAY.
       BUFFER-COPY HOLIDAY TO BUF-HOLIDAY.
       ASSIGN BUF-HOLIDAY.Cur_Code = LC_Cur.
/*       ASSIGN BUF-HOLIDAY.H_DATE = DATE( MONTH(BUF-HOLIDAY.H_DATE) , DAY(BUF-HOLIDAY.H_DATE) , LN_Year). */
   END.

   FOR EACH HOLIDAY WHERE HOLIDAY.Cur_Code = LC_Cur /* and YEAR(HOLIDAY.H_DATE) = LN_YEAR */ EXCLUSIVE-LOCK:
       DELETE HOLIDAY.
   END.

   FOR EACH BUF-HOLIDAY NO-LOCK:
       CREATE HOLIDAY.
       BUFFER-COPY BUF-HOLIDAY TO HOLIDAY.
   END.

   FOR EACH BUF-HOLIDAY:
       DELETE BUF-HOLIDAY.
   END.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Creat_NxtYr MAIN-WIN 
PROCEDURE Creat_NxtYr :
/*------------------------------------------------------------------------------
  Purpose:     Creat_NxtYr.
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/

DEF VAR LL_CREC AS RECID NO-UNDO.
DEF VAR GONE AS LOG NO-UNDO.

/* UNDO NXTYR-LOOP,RETURN "ERROR". */

NXTYR-LOOP:
DO TRANSACTION
   ON ERROR  UNDO,RETURN "ERROR"
   ON ENDKEY UNDO,RETURN "ERROR"
   ON STOP   UNDO,RETURN "ERROR"
   ON QUIT   UNDO,RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FOR EACH HOLIDAY WHERE YEAR(HOLIDAY.H_DATE) = LN_YY NO-LOCK:
       CREATE BUF-HOLIDAY.
       BUFFER-COPY HOLIDAY TO BUF-HOLIDAY.
       ASSIGN BUF-HOLIDAY.H_DATE = DATE( MONTH(BUF-HOLIDAY.H_DATE) , DAY(BUF-HOLIDAY.H_DATE) , YEAR(BUF-HOLIDAY.H_DATE) + 1).
   END.

   FOR EACH HOLIDAY WHERE YEAR(HOLIDAY.H_DATE) = LN_YY + 1 EXCLUSIVE-LOCK:
       DELETE HOLIDAY.
   END.

   FOR EACH BUF-HOLIDAY NO-LOCK:
       CREATE HOLIDAY.
       BUFFER-COPY BUF-HOLIDAY TO HOLIDAY.
   END.

   FOR EACH BUF-HOLIDAY:
       DELETE BUF-HOLIDAY.
   END.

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
  DISPLAY LN_YEAR LL-DAY1 LL-FX1 LL-DAY2 LL-FX2 LL-DAY3 LL-FX3 LL-DAY4 LL-FX4 
          LL-DAY5 LL-FX5 LL-DAY6 LL-FX6 LL-DAY7 LL-FX7 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         BT_NDATE BT-PREVIOUS BT-NEXT BN_COPY LN_YEAR CUR-BRW MAIN-BRW BN-Copy 
         BN-OFFDAY RECT-11 RECT-9 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_FCUR 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE HOLIDAY THEN 
    DISPLAY HOLIDAY.Cur_Code HOLIDAY.H_DATE HOLIDAY.H_desc HOLIDAY.H_Fixed 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE HOLIDAY.Cur_Code HOLIDAY.H_DATE HOLIDAY.H_desc HOLIDAY.H_Fixed 
         B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN RECT-1 RECT-8 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY D_Cur D_Date C_Prd L_FRX L_Mat L_Val V_DATE 
      WITH FRAME DIALOG2 IN WINDOW MAIN-WIN.
  ENABLE Btn_Dn D_Cur D_Date C_Prd L_FRX L_Mat L_Val B_OK-2 RECT-57 RECT-58 
         RECT-59 
      WITH FRAME DIALOG2 IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-DIALOG2}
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\VOID.i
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPDATE_BUTTONS MAIN-WIN 
PROCEDURE UPDATE_BUTTONS :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}
    
ASSIGN B_ADD:SENSITIVE     = (B_ADD:SENSITIVE     AND GL_AGC_ADD)
       B_EDIT:SENSITIVE    = (B_EDIT:SENSITIVE    AND GL_AGC_ADD)
       B_DELETE:SENSITIVE  = (B_DELETE:SENSITIVE  AND GL_AGC_ADD)
       BN_COPY:SENSITIVE   = (BN_COPY:SENSITIVE   AND GL_AGC_ADD)
       BN-Copy:SENSITIVE   = (BN-Copy:SENSITIVE   AND GL_AGC_ADD)
       BN-Paste:SENSITIVE  = (BN-Paste:SENSITIVE  AND GL_AGC_ADD)
       BN-OFFDAY:SENSITIVE = (BN-OFFDAY:SENSITIVE AND GL_AGC_ADD).    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_off MAIN-WIN 
PROCEDURE Update_off :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LL_DISP AS LOG INIT yes NO-UNDO.
DO WITH FRAME MAIN-FRAME:

  ASSIGN LL-DAY1 = ( INDEX( CURRENCY.CUR_DAYOFF, "1" ) > 0 )
         LL-DAY2 = ( INDEX( CURRENCY.CUR_DAYOFF, "2" ) > 0 )
         LL-DAY3 = ( INDEX( CURRENCY.CUR_DAYOFF, "3" ) > 0 )
         LL-DAY4 = ( INDEX( CURRENCY.CUR_DAYOFF, "4" ) > 0 )
         LL-DAY5 = ( INDEX( CURRENCY.CUR_DAYOFF, "5" ) > 0 )
         LL-DAY6 = ( INDEX( CURRENCY.CUR_DAYOFF, "6" ) > 0 )
         LL-DAY7 = ( INDEX( CURRENCY.CUR_DAYOFF, "7" ) > 0 )
         LL-FX1  = ( INDEX( CURRENCY.CUR_FXOFF, "1"  ) > 0 )
         LL-FX2  = ( INDEX( CURRENCY.CUR_FXOFF, "2"  ) > 0 )
         LL-FX3  = ( INDEX( CURRENCY.CUR_FXOFF, "3"  ) > 0 )
         LL-FX4  = ( INDEX( CURRENCY.CUR_FXOFF, "4"  ) > 0 )
         LL-FX5  = ( INDEX( CURRENCY.CUR_FXOFF, "5"  ) > 0 )
         LL-FX6  = ( INDEX( CURRENCY.CUR_FXOFF, "6"  ) > 0 )
         LL-FX7  = ( INDEX( CURRENCY.CUR_FXOFF, "7"  ) > 0 ).
  IF LL_DISP THEN DISPLAY {&LIST-4}.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

