&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER T-CURRENCY FOR CURRENCY.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\ProcessForex.w
      PURPOSE:  Forex Processing
   PARAMETERS:  Input        None
                Output       None
       AUTHOR:  Reina
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ORDSUMQ
&SCOPED-DEFINE MAIN-TABLE       ORDSUM
&SCOPED-DEFINE MAIN-KEY         ORDSUM.SUM_REF 
&SCOPED-DEFINE MAIN-LOG         {&MAIN-KEY}
&SCOPED-DEFINE MANDATORY-LIST
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK,~
                                EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDSUM.Fst_CurCode NO-LOCK, ~
                                EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = ORDSUM.Scd_CurCode 
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          ORDSUM.SUM_REF 
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = NO
/*&SCOPED-DEFINE M-ANXT-P         STRING(ORDSUM.SUM_SEQ)*/
&SCOPED-DEFINE M-DEL-MSG        "No Delete"

/*&SCOPED-DEFINE RETURN-LIST      
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE BUTTONS-2*/




/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */


ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = ",1".
{incl\GetCur.i}
DEF BUFFER B-CODES FOR CODES.

DEF VAR LC_ENTRY      AS CHAR NO-UNDO.
DEF VAR LC_LstFd      AS CHAR NO-UNDO.
DEF VAR LC_LstCy      AS CHAR NO-UNDO.
DEF VAR LL_CPT_RATE   AS LOG  NO-UNDO.
DEF VAR LL_UPD        AS LOG  NO-UNDO.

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
&Scoped-define INTERNAL-TABLES ORDSUM CURRENCY T-CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ORDSUM.Sum_Date int(ORDSUM.SUM_REF) ~
ORDSUM.Sum_Seq ~
(IF (ORDSUM.Sum_Act = "P") THEN ("Pur.") ELSE ("Sale")) + " " + CURRENCY.Cur_Short + "/" + T-CURRENCY.Cur_Short ~
ORDSUM.Fst_Amount CURRENCY.Cur_Short ORDSUM.Sum_Rate ORDSUM.Scd_Amount ~
T-CURRENCY.Cur_Short ORDSUM.Bal_Amount STRING(CURRENCY.Cur_Short,"X(4)") ~
ORDSUM.Sum_Profit STRING(T-CURRENCY.Cur_Short,"X(4)") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ORDSUM NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDSUM.Fst_CurCode NO-LOCK, ~
      EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = ORDSUM.Scd_CurCode NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ORDSUM NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDSUM.Fst_CurCode NO-LOCK, ~
      EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = ORDSUM.Scd_CurCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ORDSUM CURRENCY T-CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ORDSUM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW T-CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ORDSUM.SUM_REF ~
ORDSUM.Sum_Seq 
&Scoped-define QUERY-STRING-MAIN-UPDATE-FRAME FOR EACH ORDSUM SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-UPDATE-FRAME OPEN QUERY MAIN-UPDATE-FRAME FOR EACH ORDSUM SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-UPDATE-FRAME ORDSUM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-UPDATE-FRAME ORDSUM


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done RD_SORT ld_Date Btn_PRINT F_Ref MAIN-BRW RECT-153 
&Scoped-Define DISPLAYED-OBJECTS RD_SORT ld_Date F_Ref ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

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
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_PRINT 
     LABEL "&Print" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE F_Ref AS CHARACTER FORMAT "X(12)":U 
     LABEL "" 
     VIEW-AS FILL-IN 
     SIZE 24.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ld_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "" 
     VIEW-AS FILL-IN 
     SIZE 14.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE RD_SORT AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", "A",
"Date", "D",
"Reference", "R"
     SIZE 15.6 BY 3.1
     FGCOLOR 0  NO-UNDO.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 69 BY 3.62.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 143 BY 1.76.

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

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 75.6 BY 1.81.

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
DEFINE QUERY MAIN-BRW FOR 
      ORDSUM, 
      CURRENCY, 
      T-CURRENCY SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      ORDSUM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ORDSUM.Sum_Date COLUMN-LABEL "            Date" FORMAT "99/99/9999":U
      int(ORDSUM.SUM_REF) COLUMN-LABEL "Reference" FORMAT ">>>>>>>>9":U
      ORDSUM.Sum_Seq COLUMN-LABEL "Seq" FORMAT ">>9":U
      (IF (ORDSUM.Sum_Act = "P") THEN ("Pur.") ELSE ("Sale")) + " " + CURRENCY.Cur_Short + "/" + T-CURRENCY.Cur_Short COLUMN-LABEL "Operation" FORMAT "X(20)":U
            WIDTH 18.2
      ORDSUM.Fst_Amount COLUMN-LABEL "Amount In" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 18.2 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4
      CURRENCY.Cur_Short COLUMN-LABEL "  C~\Y" FORMAT "X(4)":U
            WIDTH 8.2 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4
      ORDSUM.Sum_Rate FORMAT ">>>,>>9.9<<<<<":U
      ORDSUM.Scd_Amount COLUMN-LABEL "Amount In" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 18 COLUMN-FGCOLOR 5 LABEL-FGCOLOR 5
      T-CURRENCY.Cur_Short COLUMN-LABEL "  C~\Y" FORMAT "X(4)":U
            WIDTH 8 COLUMN-FGCOLOR 5 LABEL-FGCOLOR 5
      ORDSUM.Bal_Amount COLUMN-LABEL "Deal Amount In" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 18.2 COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2
      STRING(CURRENCY.Cur_Short,"X(4)") COLUMN-LABEL "   C~\Y" FORMAT "X(4)":U
            WIDTH 8 COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2
      ORDSUM.Sum_Profit COLUMN-LABEL "Profit~\Loss In" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 18.2 COLUMN-FGCOLOR 3 LABEL-FGCOLOR 3
      STRING(T-CURRENCY.Cur_Short,"X(4)") COLUMN-LABEL "   C~\Y" FORMAT "X(4)":U
            WIDTH 7.2 COLUMN-FGCOLOR 3 LABEL-FGCOLOR 3
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 143 BY 9.81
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
         AT COL 37.6 ROW 3.86
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     ORDSUM.SUM_REF AT ROW 3 COL 32 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14.6 BY 1
     ORDSUM.Sum_Seq AT ROW 5.24 COL 32 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
     B_OK_MAIN AT ROW 10.81 COL 4.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 10.81 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 10.81 COL 48
     BN_Prev_Main AT ROW 10.81 COL 53.6
     BN_Next_Main AT ROW 10.81 COL 59.2
     BN_Last_Main AT ROW 10.81 COL 64.8
     B_HELP_MAIN AT ROW 10.81 COL 71.8 HELP
          "Help"
     RECT-8 AT ROW 10.52 COL 3
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 28 ROW 1.33
         SIZE 78 BY 12.71
         TITLE "Process Detail".

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 4 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.6 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15.2 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.8 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 121.4 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 127 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 132.6 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 138.2 HELP
          "Exit this Process"
     RD_SORT AT ROW 3.71 COL 4.4 NO-LABEL
     ld_Date AT ROW 4.67 COL 12.2 COLON-ALIGNED
     Btn_PRINT AT ROW 5.57 COL 54.8 HELP
          "Print"
     F_Ref AT ROW 5.71 COL 18.8 COLON-ALIGNED
     MAIN-BRW AT ROW 7.1 COL 2 HELP
          "Select Forex Orders"
     ORDER-FILL AT ROW 1.52 COL 83.2 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.14 COL 2
     RECT-153 AT ROW 3.33 COL 2
     " View" VIEW-AS TEXT
          SIZE 6 BY .67 AT ROW 3 COL 3.6
          FGCOLOR 0 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 144.4 BY 16.86
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-CURRENCY B "?" ? ims CURRENCY
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Order Forex Query"
         COLUMN             = 8.2
         ROW                = 6.29
         HEIGHT             = 16.95
         WIDTH              = 145.2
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
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW F_Ref MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

ASSIGN 
       F_Ref:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       ld_Date:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 9
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODFUND-FORM".

/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDSUM.SUM_REF IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDSUM.Sum_Seq IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ORDSUM,ims.CURRENCY WHERE ims.ORDSUM ...,ims.T-CURRENCY WHERE ims.ORDSUM ... ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "CURRENCY.Cur_Code = ORDSUM.Fst_CurCode"
     _JoinCode[3]      = "T-CURRENCY.Cur_Code = ORDSUM.Scd_CurCode"
     _FldNameList[1]   > ims.ORDSUM.Sum_Date
"ORDSUM.Sum_Date" "            Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"int(ORDSUM.SUM_REF)" "Reference" ">>>>>>>>9" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.ORDSUM.Sum_Seq
"ORDSUM.Sum_Seq" "Seq" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF (ORDSUM.Sum_Act = ""P"") THEN (""Pur."") ELSE (""Sale"")) + "" "" + CURRENCY.Cur_Short + ""/"" + T-CURRENCY.Cur_Short" "Operation" "X(20)" ? ? ? ? ? ? ? no ? no no "18.2" yes no no "U" "" ""
     _FldNameList[5]   > ims.ORDSUM.Fst_Amount
"ORDSUM.Fst_Amount" "Amount In" ? "decimal" ? 4 ? ? 4 ? no ? no no "18.2" yes no no "U" "" ""
     _FldNameList[6]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "  C\Y" ? "character" ? 4 ? ? 4 ? no ? no no "8.2" yes no no "U" "" ""
     _FldNameList[7]   > ims.ORDSUM.Sum_Rate
"ORDSUM.Sum_Rate" ? ">>>,>>9.9<<<<<" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.ORDSUM.Scd_Amount
"ORDSUM.Scd_Amount" "Amount In" ? "decimal" ? 5 ? ? 5 ? no ? no no "18" yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.T-CURRENCY.Cur_Short
"T-CURRENCY.Cur_Short" "  C\Y" ? "character" ? 5 ? ? 5 ? no ? no no "8" yes no no "U" "" ""
     _FldNameList[10]   > ims.ORDSUM.Bal_Amount
"ORDSUM.Bal_Amount" "Deal Amount In" ? "decimal" ? 2 ? ? 2 ? no ? no no "18.2" yes no no "U" "" ""
     _FldNameList[11]   > "_<CALC>"
"STRING(CURRENCY.Cur_Short,""X(4)"")" "   C\Y" "X(4)" ? ? 2 ? ? 2 ? no ? no no "8" yes no no "U" "" ""
     _FldNameList[12]   > ims.ORDSUM.Sum_Profit
"ORDSUM.Sum_Profit" "Profit\Loss In" ? "decimal" ? 3 ? ? 3 ? no ? no no "18.2" yes no no "U" "" ""
     _FldNameList[13]   > "_<CALC>"
"STRING(T-CURRENCY.Cur_Short,""X(4)"")" "   C\Y" "X(4)" ? ? 3 ? ? 3 ? no ? no no "7.2" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _TblList          = "ims.ORDSUM"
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
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_PRINT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_PRINT MAIN-WIN
ON CHOOSE OF Btn_PRINT IN FRAME MAIN-FRAME /* Print */
DO:
    RUN insur\funds\prt_fxorder.p(ORDSUM.SUM_REF).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   {incl\TM-Add.i}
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN DO:
      IF FUNDS.FundType = "3" THEN
         DISABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
      ELSE
         ENABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
   END.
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


&Scoped-define SELF-NAME F_Ref
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_Ref MAIN-WIN
ON LEAVE OF F_Ref IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME}.
    assign f_ref = string(int(f_ref),"999999999").
    RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_Date MAIN-WIN
ON LEAVE OF ld_Date IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME} NO-ERROR.
    IF LD_DATE = ? THEN ASSIGN LD_DATE:SCREEN-VALUE = STRING(TODAY,"99/99/9999")
                               LD_DATE.
    RUN Open_Query.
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
   LC_ENTRY = "D".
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
  RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RD_SORT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD_SORT MAIN-WIN
ON VALUE-CHANGED OF RD_SORT IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  RUN VC_VIEW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

/*{Incl\void.msc}                   /* MAIN  Table SPECIAL Code - Void file */*/
{insur\funds\ProcessFrx_Qry.msc}    /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY RD_SORT ld_Date F_Ref ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done RD_SORT 
         ld_Date Btn_PRINT F_Ref MAIN-BRW RECT-153 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE ORDSUM THEN 
    DISPLAY ORDSUM.SUM_REF ORDSUM.Sum_Seq 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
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
/*&SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\Funds\Process_orders.oqr

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
 */
 CASE RD_SORT:
    WHEN "A" THEN DO:
         OPEN QUERY MAIN-BRW FOR EACH ORDSUM NO-LOCK,
              EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDSUM.Fst_CurCode      NO-LOCK,
              EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = ORDSUM.Scd_CurCode  NO-LOCK.

    END.
    WHEN "D" THEN DO:
         OPEN QUERY MAIN-BRW FOR EACH ORDSUM WHERE ORDSUM.Sum_Date = LD_DATE  NO-LOCK,
              EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDSUM.Fst_CurCode      NO-LOCK,
              EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = ORDSUM.Scd_CurCode  NO-LOCK.
    END.
    WHEN "R" THEN DO:
         OPEN QUERY MAIN-BRW FOR EACH ORDSUM WHERE ORDSUM.SUM_REF = F_REF     NO-LOCK,
              EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDSUM.Fst_CurCode      NO-LOCK,
              EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = ORDSUM.Scd_CurCode  NO-LOCK.
    END.
 END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  ASSIGN B_ADD:SENSITIVE    = NO
         B_EDIT:SENSITIVE   = NO
         B_DELETE:SENSITIVE = NO
         B_OPEN:SENSITIVE   = NO
         .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VC_VIEW MAIN-WIN 
PROCEDURE VC_VIEW :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    CASE RD_SORT:
        WHEN "A" THEN DO:
            ASSIGN LD_DATE:VISIBLE = NO
                   F_REF:VISIBLE   = NO
                   LD_DATE:SCREEN-VALUE = ""
                   F_REF:SCREEN-VALUE   = ""
                   F_REF
                   LD_DATE.
        END.
        WHEN "D" THEN DO:
            ASSIGN LD_DATE:VISIBLE = YES
                   F_REF:VISIBLE   = NO
                   LD_DATE:SCREEN-VALUE = ""
                   F_REF:SCREEN-VALUE   = ""
                   F_REF
                   LD_DATE.
        END.
        WHEN "R" THEN DO:
            ASSIGN LD_DATE:VISIBLE = NO
                   F_REF:VISIBLE   = YES
                   LD_DATE:SCREEN-VALUE = ""
                   F_REF:SCREEN-VALUE   = ""
                   F_REF
                   LD_DATE.
        END.
    END.
    RUN Open_Query.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

