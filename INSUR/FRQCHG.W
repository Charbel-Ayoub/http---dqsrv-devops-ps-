&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\frqchg.w
      PURPOSE:  Frequency Charges Strategies
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  July 12, 1996.
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           FRQCHG

&SCOPED-DEFINE MAIN-TABLE       FRQCHG
&SCOPED-DEFINE MAIN-KEY         FRQCHG.Frq_Strategy
&SCOPED-DEFINE MAIN-KEY1        FRQCHG.Cur_Code
&SCOPED-DEFINE MAIN-LOG         string(FRQCHG.Frq_Strategy,"999") + "-" + FRQCHG.Cur_Code
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, EACH CURRENCY OF FRQCHG
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_Cur LC_Strategy-1
&SCOPED-DEFINE MKL              {&MAIN-KEY} {&MAIN-KEY1}
&SCOPED-DEFINE M-DEL-MSG        "Strategy: " + string({&MAIN-KEY},"999") + "-" + {&MAIN-KEY1} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no {&MAIN-KEY1}:SENSITIVE = no 
&SCOPED-DEFINE M-NXT-P          FRQCHG.Descr
&SCOPED-DEFINE MANDATORY-LIST   Cur_Code Descr Half_Yearly Quarterly Monthly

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
       LI_ORD_MAIN           = 0                       /* Disabled */
       LC_ORDLST_MAIN        = "Strategy/Currency,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FRQCHG CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW FRQCHG.Frq_Strategy ~
CURRENCY.Cur_Short CURRENCY.Cur_Desc FRQCHG.Half_Yearly FRQCHG.Quarterly ~
FRQCHG.Monthly 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FRQCHG NO-LOCK, ~
      EACH CURRENCY OF FRQCHG NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FRQCHG CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FRQCHG


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS FRQCHG.Descr FRQCHG.Max_Value ~
CURRENCY.Cur_Short 
&Scoped-Define DISPLAYED-OBJECTS LC_Strategy ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Strategy FRQCHG.Descr FRQCHG.Max_Value ~
CURRENCY.Cur_Short ORDER-FILL 
&Scoped-define List-2 FRQCHG.Descr FRQCHG.Half_Yearly FRQCHG.Quarterly ~
FRQCHG.Monthly FRQCHG.Max_Value 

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

DEFINE VARIABLE LC_Strategy AS CHARACTER FORMAT " X(256)":U 
     LABEL "Strategy" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
     LABEL "Order" 
      VIEW-AS TEXT 
     SIZE 33 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 86.6 BY 1.86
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

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Strategy-1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.2 BY 1.76.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.4 BY 4.38.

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
      FRQCHG, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      FRQCHG.Frq_Strategy COLUMN-LABEL "Str #" COLUMN-FGCOLOR 4
      CURRENCY.Cur_Short COLUMN-LABEL "C / Y" COLUMN-FGCOLOR 4
      CURRENCY.Cur_Desc COLUMN-LABEL "Currency" FORMAT "X(39)"
            COLUMN-FONT 4
      FRQCHG.Half_Yearly COLUMN-LABEL "H/Yearly" FORMAT ">9.999"
      FRQCHG.Quarterly FORMAT ">9.999"
      FRQCHG.Monthly FORMAT ">9.999"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 86.4 BY 12.05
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
         AT COL 10 ROW 4.36
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     FRQCHG.Frq_Strategy AT ROW 1.38 COL 15.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_Strategy-1 AT ROW 1.38 COL 23.6 COLON-ALIGNED NO-LABEL
     FRQCHG.Cur_Code AT ROW 2.62 COL 15.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XX"
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_Cur AT ROW 2.62 COL 23.6 COLON-ALIGNED NO-LABEL
     FRQCHG.Descr AT ROW 3.86 COL 4 DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 69.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     FRQCHG.Half_Yearly AT ROW 6.91 COL 16.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">9.999"
          VIEW-AS FILL-IN 
          SIZE 12.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     FRQCHG.Quarterly AT ROW 6.91 COL 42.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">9.999"
          VIEW-AS FILL-IN 
          SIZE 12.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     FRQCHG.Monthly AT ROW 6.91 COL 68.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">9.999"
          VIEW-AS FILL-IN 
          SIZE 12.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     FRQCHG.Max_Value AT ROW 8.71 COL 42.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "with a Maximum Yearly Amount"
          VIEW-AS FILL-IN 
          SIZE 18.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 15.71 COL 2.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 15.71 COL 18.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 15.71 COL 56
     BN_Prev_Main AT ROW 15.71 COL 61.6
     BN_Next_Main AT ROW 15.71 COL 67.2
     BN_Last_Main AT ROW 15.71 COL 72.8
     B_HELP_MAIN AT ROW 15.71 COL 79.6 HELP
          "Help"
     " Multiply by" VIEW-AS TEXT
          SIZE 11.4 BY .62 AT ROW 5.81 COL 3.2
          FGCOLOR 0 FONT 4
     RECT-4 AT ROW 6.1 COL 1.6
     RECT-1 AT ROW 15.52 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 90.8 BY 17.52
         FONT 8
         TITLE "Frequency Charges Strategy":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 65.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 70.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 76.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 82 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.24 COL 2.6 HELP
          "Select Frequency Strategy"
     LC_Strategy AT ROW 15.43 COL 15.6 COLON-ALIGNED
     FRQCHG.Descr AT ROW 16.14 COL 15.6 COLON-ALIGNED FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 71.4 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     FRQCHG.Max_Value AT ROW 16.86 COL 15.6 COLON-ALIGNED FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 7 FGCOLOR 14 
     CURRENCY.Cur_Short AT ROW 16.86 COL 31.2 COLON-ALIGNED NO-LABEL FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 11 BY .62
          BGCOLOR 7 FGCOLOR 14 
     ORDER-FILL AT ROW 17.71 COL 53.8 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 90.8 BY 17.49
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
         TITLE              = "Frequency Charges Strategies"
         COLUMN             = 16.2
         ROW                = 3.1
         HEIGHT             = 17.52
         WIDTH              = 90.8
         MAX-HEIGHT         = 17.52
         MAX-WIDTH          = 90.8
         VIRTUAL-HEIGHT     = 17.52
         VIRTUAL-WIDTH      = 90.8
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
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "FRQCHG-MAIN".

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN FRQCHG.Descr IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN LC_Strategy IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN FRQCHG.Max_Value IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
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
                "FRQCHG-FORM".

/* SETTINGS FOR FILL-IN FRQCHG.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       FRQCHG.Cur_Code:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN FRQCHG.Descr IN FRAME MAIN-UPDATE-FRAME
   ALIGN-L 2                                                            */
ASSIGN 
       FRQCHG.Frq_Strategy:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:FRQCHG".

/* SETTINGS FOR FILL-IN FRQCHG.Half_Yearly IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Strategy-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FRQCHG.Max_Value IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN FRQCHG.Monthly IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN FRQCHG.Quarterly IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FRQCHG,ims.CURRENCY OF ims.FRQCHG"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.FRQCHG.Frq_Strategy
"FRQCHG.Frq_Strategy" "Str #" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C / Y" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.CURRENCY.Cur_Desc
"CURRENCY.Cur_Desc" "Currency" "X(39)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.FRQCHG.Half_Yearly
"FRQCHG.Half_Yearly" "H/Yearly" ">9.999" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.FRQCHG.Quarterly
"FRQCHG.Quarterly" ? ">9.999" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[6]   > ims.FRQCHG.Monthly
"FRQCHG.Monthly" ? ">9.999" "decimal" ? ? ? ? ? ? no ?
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Frequency Charges Strategy */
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
&Scoped-define SELF-NAME FRQCHG.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FRQCHG.Cur_Code MAIN-WIN
ON HELP OF FRQCHG.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
   &SCOPED-DEFINE DESC-FIELD      LC_Cur
   &SCOPED-DEFINE DISPLAY-MSG     yes
   {incl\FldHelp.i "help\Cur_Code.w(False, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FRQCHG.Cur_Code MAIN-WIN
ON LEAVE OF FRQCHG.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.Frq_Strategy = INTEGER(FRQCHG.Frq_Strategy:SCREEN-VALUE) AND ~
                              MAIN-BUFFER.Cur_Code = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   {incl\NotEmpty.i}   
  &UNDEFINE MAIN-UNIQUE
  &SCOPED-DEFINE DESC-FIELD      LC_Cur
  &SCOPED-DEFINE DISPLAY-MSG     yes
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetCYDes.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
   {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1,{&DESC-FIELD}).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FRQCHG.Frq_Strategy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FRQCHG.Frq_Strategy MAIN-WIN
ON HELP OF FRQCHG.Frq_Strategy IN FRAME MAIN-UPDATE-FRAME /* Strategy */
DO:
   &SCOPED-DEFINE DESC-FIELD      LC_Strategy-1
   &SCOPED-DEFINE DISPLAY-MSG     yes
   {incl\CodeHelp.i}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FRQCHG.Frq_Strategy MAIN-WIN
ON LEAVE OF FRQCHG.Frq_Strategy IN FRAME MAIN-UPDATE-FRAME /* Strategy */
DO:
  &SCOPED-DEFINE TABLE-NAME      "FRQCHG"
  &SCOPED-DEFINE DESC-FIELD      LC_Strategy-1
  &SCOPED-DEFINE DISPLAY-MSG     yes
   ASSIGN {&SELF-NAME}.
   {\dqprog\incl\IFHelpGo.i}
   RUN lib\GetFull.p ({&TABLE-NAME}, STRING({&SELF-NAME}, "999"), GC_Language, 
                     {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
   {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   &UNDEFINE TABLE-NAME
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FRQCHG.Half_Yearly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FRQCHG.Half_Yearly MAIN-WIN
ON LEAVE OF FRQCHG.Half_Yearly IN FRAME MAIN-UPDATE-FRAME /* Half-yearly */
DO:
  Assign FRQCHG.Half_Yearly.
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
&Scoped-define SELF-NAME FRQCHG.Monthly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FRQCHG.Monthly MAIN-WIN
ON LEAVE OF FRQCHG.Monthly IN FRAME MAIN-UPDATE-FRAME /* Monthly */
DO:
  Assign FRQCHG.Monthly.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FRQCHG.Quarterly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FRQCHG.Quarterly MAIN-WIN
ON LEAVE OF FRQCHG.Quarterly IN FRAME MAIN-UPDATE-FRAME /* Quarterly */
DO:
  Assign FRQCHG.Quarterly.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files      */

{insur\frqchg.msc}                  /* Branch SPECIAL Code */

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
  DISPLAY LC_Strategy ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FRQCHG THEN 
    DISPLAY FRQCHG.Descr FRQCHG.Max_Value 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Strategy-1 LC_Cur 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FRQCHG THEN 
    DISPLAY FRQCHG.Frq_Strategy FRQCHG.Cur_Code FRQCHG.Descr FRQCHG.Half_Yearly 
          FRQCHG.Quarterly FRQCHG.Monthly FRQCHG.Max_Value 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE FRQCHG.Frq_Strategy FRQCHG.Descr FRQCHG.Half_Yearly FRQCHG.Quarterly 
         FRQCHG.Monthly FRQCHG.Max_Value B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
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


