&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\ProdRI.w
      PURPOSE:  Product Reinsurance Paths
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  Oct. 7, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           PRODRI
&SCOPED-DEFINE MAIN-TABLE       PRODRI
&SCOPED-DEFINE MAIN-KEY         PRODRI.Class_Code
&SCOPED-DEFINE MAIN-KEY1        
&SCOPED-DEFINE MAIN-LOG         PRODRI.Product + "-" + PRODRI.Class_Code
&SCOPED-DEFINE MAIN-WHERE        WHERE PRODRI.Product = PRODUCT.Product NO-LOCK, EACH CLOFBUS OF PRODRI 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_ProdDesc LC_Product LL_Main LC_Notes LC_COB LC_RiskName LC_UWGrill LC_CurDesc
&SCOPED-DEFINE MKL              {&MAIN-KEY} PRODRI.OrderNo
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no PRODRI.OrderNo:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PRODRI.OrderNo

&SCOPED-DEFINE M-DEL-MSG       "R/I Path: " + PRODRI.Product + "-" + PRODRI.Class_Code SKIP(1) ~
                               "Proceed with DELETE"

&SCOPED-DEFINE CAPS-LIST       PRODRI.Class_Code
&SCOPED-DEFINE RETURN-LIST     LL_AllRisks, SEL-Risks
&SCOPED-DEFINE MANDATORY-LIST  Class_Code OrderNo
&SCOPED-DEFINE MAIN-VALIDATE   insur\ProdRI.vld

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID NO-UNDO.
      FIND PRODUCT WHERE PRODUCT.Product = "FAP" NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN ENTITY-RECID = RECID(PRODUCT).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LL_CanDelete AS LOG  NO-UNDO.
DEF VAR LI_Risk      AS INT  NO-UNDO.
DEF VAR LC_Errors    AS CHAR NO-UNDO.
DEF VAR LI_Errors    AS INT  NO-UNDO.
DEF VAR LL_DifFacult AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHECK-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODRI CLOFBUS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODRI.OrderNo PRODRI.Class_Code ~
CLOFBUS.Class_Desc PRODRI.MinSIAmt PRODRI.MaxSIAmt PRODRI.QSPct ~
PRODRI.UWGrill PRODRI.TTYShieldLimit 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODRI ~
      WHERE PRODRI.Product = PRODUCT.Product NO-LOCK, ~
      EACH CLOFBUS OF PRODRI NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODRI CLOFBUS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODRI


/* Definitions for FRAME CHECK-FRAME                                    */
&Scoped-define FIELDS-IN-QUERY-CHECK-FRAME PRODRI.Class_Code ~
CLOFBUS.Class_Desc 
&Scoped-define OPEN-QUERY-CHECK-FRAME OPEN QUERY CHECK-FRAME FOR EACH PRODRI SHARE-LOCK, ~
      EACH CLOFBUS OF PRODRI SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-CHECK-FRAME PRODRI CLOFBUS
&Scoped-define FIRST-TABLE-IN-QUERY-CHECK-FRAME PRODRI


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_CHECK-OK 
&Scoped-Define DISPLAYED-FIELDS PRODRI.Class_Code CLOFBUS.Class_Desc 
&Scoped-Define DISPLAYED-OBJECTS LC_Product-2 LC_ProdDes2 CHECK-EDITOR 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_CYDesc 
&Scoped-define List-2 PRODRI.MinSIAmt PRODRI.QSPct PRODRI.MaxSIAmt ~
PRODRI.TTYShieldLimit PRODRI.UWGrill SEL-Risks LL_AllRisks 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_CHECK-OK AUTO-GO DEFAULT 
     LABEL "D o n e":L 
     SIZE 13.8 BY 1.1 TOOLTIP "Done"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE CHECK-EDITOR AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 123 BY 16.24
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDes2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 99 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE BUTTON Bn_Check 
     LABEL "Check with R/I Path(s)":L 
     SIZE 26.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Facultative 
     LABEL "Facultative R/I":L 
     SIZE 26.6 BY 1.14 TOOLTIP "Set Facultative R/I"
     FONT 4.

DEFINE BUTTON BN_Main 
     LABEL "Make Main Path":L 
     SIZE 26.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "U/w Limits C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.6 BY 1.05 TOOLTIP "Product U/w Limits C/Y"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_ProdDes1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 67.4 BY 1.05 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-1 AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 5 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 121.8 BY 1.62.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 52.6 BY 1.43
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28 BY 4.14.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 121.8 BY 1.86.

DEFINE VARIABLE LC_RiskList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SIZE 85.4 BY 7.67 TOOLTIP "Acceptable Risks when 1st and/or 2nd Underwriter"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Used AS LOGICAL INITIAL no 
     LABEL "Product Used":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.8 BY .76 TOOLTIP "is Product used?"
     FGCOLOR 9 FONT 23 NO-UNDO.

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

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 74.2 BY 2.48 TOOLTIP "1st and 2nd U/w Acceptable Risks"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_COB AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 63 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "U/w Limits in" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 42 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 85.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_RiskName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Risk Description" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 74.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UWGrill AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116 BY 1.86.

DEFINE VARIABLE SEL-Risks AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 18.8 BY 8.57
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_AllRisks AS LOGICAL INITIAL no 
     LABEL "All Risks":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Main AS LOGICAL INITIAL no 
     LABEL "Main Path":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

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
      PRODRI, 
      CLOFBUS SCROLLING.

DEFINE QUERY CHECK-FRAME FOR 
      PRODRI, 
      CLOFBUS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODRI.OrderNo COLUMN-LABEL "S#" COLUMN-FGCOLOR 4
      PRODRI.Class_Code COLUMN-FGCOLOR 4
      CLOFBUS.Class_Desc COLUMN-LABEL "Class of Business" COLUMN-FONT 4
      PRODRI.MinSIAmt COLUMN-LABEL "1st U/w Limit"
      PRODRI.MaxSIAmt COLUMN-LABEL "2nd U/w Limit"
      PRODRI.QSPct COLUMN-LABEL "Q/Shar" FORMAT ">>>9%"
      PRODRI.UWGrill COLUMN-LABEL "U/Grill"
      PRODRI.TTYShieldLimit
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 121.8 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHECK-FRAME
     LC_Product-2 AT ROW 1.14 COL 13 COLON-ALIGNED
     LC_ProdDes2 AT ROW 1.14 COL 24 COLON-ALIGNED NO-LABEL
     Btn_CHECK-OK AT ROW 2.29 COL 111.4
     PRODRI.Class_Code AT ROW 2.33 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CLOFBUS.Class_Desc AT ROW 2.33 COL 24 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 84 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     CHECK-EDITOR AT ROW 3.52 COL 2.2 NO-LABEL
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 18.95
         FONT 8
         DEFAULT-BUTTON Btn_CHECK-OK.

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
         AT COL 27.4 ROW 4.1
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_Product AT ROW 1.14 COL 22.2 COLON-ALIGNED
     LC_ProdDesc AT ROW 1.14 COL 33.4 COLON-ALIGNED NO-LABEL
     PRODRI.Class_Code AT ROW 2.24 COL 22.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Class of Business"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_COB AT ROW 2.24 COL 33.4 COLON-ALIGNED NO-LABEL
     LC_CurDesc AT ROW 3.33 COL 22.2 COLON-ALIGNED
     PRODRI.OrderNo AT ROW 3.33 COL 90.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LL_Main AT ROW 3.33 COL 102.6
     PRODRI.MinSIAmt AT ROW 5.1 COL 22.2 COLON-ALIGNED HELP
          "1st U/writer Sum at Risk Limit" AUTO-RETURN 
          LABEL "1st U/w Limit"
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODRI.QSPct AT ROW 5.1 COL 86.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Retention as % of Q/Share"
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODRI.MaxSIAmt AT ROW 6.19 COL 22.2 COLON-ALIGNED HELP
          "2nd U/writer Sum at Risk Limit" AUTO-RETURN 
          LABEL "2nd U/w Limit"
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODRI.TTYShieldLimit AT ROW 7.29 COL 22.2 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODRI.UWGrill AT ROW 8.81 COL 22.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 12.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_UWGrill AT ROW 8.81 COL 35.2 COLON-ALIGNED NO-LABEL
     SEL-Risks AT ROW 8.81 COL 101.2 HELP
          "Acceptable Risks" NO-LABEL
     LL_AllRisks AT ROW 10.05 COL 24.2
     LC_Notes AT ROW 11.24 COL 24.2 HELP
          "Help on How to Enter Acceptable Risks" NO-LABEL
     LC_RiskName AT ROW 16.29 COL 22.2 COLON-ALIGNED
     B_OK_MAIN AT ROW 17.81 COL 6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.81 COL 22 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.81 COL 89
     BN_Prev_Main AT ROW 17.81 COL 94.6
     BN_Next_Main AT ROW 17.81 COL 100.2
     BN_Last_Main AT ROW 17.81 COL 105.8
     B_HELP_MAIN AT ROW 17.81 COL 112.4 HELP
          "Help"
     "1st and 2nd U/writers" VIEW-AS TEXT
          SIZE 23.6 BY .71 AT ROW 4.52 COL 58.4
     "Acceptable Risks" VIEW-AS TEXT
          SIZE 19.6 BY .71 AT ROW 7.91 COL 101.2
     "Notes:" VIEW-AS TEXT
          SIZE 7 BY .71 AT ROW 11.24 COL 15
     RECT-8 AT ROW 17.52 COL 4.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 18.95
         FONT 8.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 100.2 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 105.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 111.4 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 117 HELP
          "Exit this Process"
     LC_CYDesc AT ROW 3.62 COL 94.2
     LC_Product-1 AT ROW 3.67 COL 12 COLON-ALIGNED
     LC_ProdDes1 AT ROW 3.67 COL 23.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 5.14 COL 2.6 HELP
          "Select R/I Path"
     LC_RiskList AT ROW 11.48 COL 10 HELP
          "Acceptable Risks List" NO-LABEL
     LL_Used AT ROW 11.48 COL 96.4
     BN_Main AT ROW 15.24 COL 97 HELP
          "Move Cover Up"
     Bn_Facultative AT ROW 16.48 COL 97 HELP
          "Display Sum at Risk Formula per Class"
     Bn_Check AT ROW 17.76 COL 97 HELP
          "Display Sum at Risk Formula per Class"
     ORDER-FILL AT ROW 1.81 COL 92.8 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-24 AT ROW 1.33 COL 36
     "Product U/writing Limits per R/I Path" VIEW-AS TEXT
          SIZE 49.6 BY 1 AT ROW 1.57 COL 37.4
          BGCOLOR 15 FGCOLOR 9 FONT 23
     RECT-14 AT ROW 3.38 COL 2.6
     "Risks:" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 11.48 COL 2.6
     RECT-25 AT ROW 15 COL 96.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 18.95
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Policy Underwriting Limits per R/I Path"
         COLUMN             = 14
         ROW                = 4.14
         HEIGHT             = 18.95
         WIDTH              = 125.2
         MAX-HEIGHT         = 18.95
         MAX-WIDTH          = 125.2
         VIRTUAL-HEIGHT     = 18.95
         VIRTUAL-WIDTH      = 125.2
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.



/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME CHECK-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHECK-FRAME:HIDDEN           = TRUE
       FRAME CHECK-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR EDITOR CHECK-EDITOR IN FRAME CHECK-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       CHECK-EDITOR:READ-ONLY IN FRAME CHECK-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN PRODRI.Class_Code IN FRAME CHECK-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CLOFBUS.Class_Desc IN FRAME CHECK-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProdDes2 IN FRAME CHECK-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-2 IN FRAME CHECK-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_ProdDes1 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR BUTTON Bn_Facultative IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Facultative:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODRI-MAIN".

/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_ProdDes1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-25 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODRI-FORM".

/* SETTINGS FOR FILL-IN PRODRI.Class_Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
ASSIGN 
       PRODRI.Class_Code:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_COB IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RiskName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UWGrill IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_AllRisks IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Main IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODRI.MaxSIAmt IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-HELP                                                 */
/* SETTINGS FOR FILL-IN PRODRI.MinSIAmt IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-HELP                                                 */
/* SETTINGS FOR FILL-IN PRODRI.OrderNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODRI.QSPct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Risks IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       SEL-Risks:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODRI.TTYShieldLimit IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PRODRI.UWGrill IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODRI.UWGrill:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHECK-FRAME
/* Query rebuild information for FRAME CHECK-FRAME
     _TblList          = "ims.PRODRI,ims.CLOFBUS OF ims.PRODRI"
     _Query            is NOT OPENED
*/  /* FRAME CHECK-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODRI,ims.CLOFBUS OF ims.PRODRI"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODRI.Product = PRODUCT.Product"
     _FldNameList[1]   > ims.PRODRI.OrderNo
"PRODRI.OrderNo" "S#" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.PRODRI.Class_Code
"PRODRI.Class_Code" ? ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.CLOFBUS.Class_Desc
"CLOFBUS.Class_Desc" "Class of Business" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.PRODRI.MinSIAmt
"PRODRI.MinSIAmt" "1st U/w Limit" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.PRODRI.MaxSIAmt
"PRODRI.MaxSIAmt" "2nd U/w Limit" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[6]   > ims.PRODRI.QSPct
"PRODRI.QSPct" "Q/Shar" ">>>9%" "integer" ? ? ? ? ? ? no ?
     _FldNameList[7]   > ims.PRODRI.UWGrill
"PRODRI.UWGrill" "U/Grill" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[8]   = ims.PRODRI.TTYShieldLimit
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

&Scoped-define SELF-NAME CHECK-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHECK-FRAME MAIN-WIN
ON END-ERROR OF FRAME CHECK-FRAME
DO:
  RETURN NO-APPLY.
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
ON HELP OF FRAME MAIN-UPDATE-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Check
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Check MAIN-WIN
ON CHOOSE OF Bn_Check IN FRAME MAIN-FRAME /* Check with R/I Path(s) */
DO:
   LC_Action = "XXX".
   RUN Check_RIP.
   LC_Action = "Browse".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facultative
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facultative MAIN-WIN
ON CHOOSE OF Bn_Facultative IN FRAME MAIN-FRAME /* Facultative R/I */
DO:
   RUN FacultativeRI.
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
&Scoped-define SELF-NAME BN_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Main MAIN-WIN
ON CHOOSE OF BN_Main IN FRAME MAIN-FRAME /* Make Main Path */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DO TRANSACTION ON ERROR UNDO, RETURN NO-APPLY:
      FIND PRODRI WHERE RECID(PRODRI) = MAIN-REC EXCLUSIVE NO-ERROR.
      IF NOT AVAILABLE PRODRI THEN DO:
         UNDO.
         MESSAGE "Record Currently Locked"
            VIEW-AS ALERT-BOX INFORMATION
              IN WINDOW MAIN-WIN.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_WORK = PRODRI.OrderNo
             PRODRI.OrderNo  = 0
             PRODRI.UWGrill  = ""
             PRODRI.RiskList = "".
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product
                         AND MAIN-BUFFER.OrderNo = 1 EXCLUSIVE NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         ASSIGN MAIN-BUFFER.OrderNo  = LI_Work
                MAIN-BUFFER.UWGrill  = ""
                MAIN-BUFFER.RiskList = "".
      END.
      ASSIGN PRODRI.OrderNo = 1.
   END.
   MESSAGE "You must Update Both Paths"
      VIEW-AS ALERT-BOX WARNING
        IN WINDOW MAIN-WIN.
   OPEN QUERY MAIN-BRW 
              FOR EACH {&MAIN-TABLE} 
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-By-1}.
   REPOSITION MAIN-BRW TO RECID(MAIN-REC).
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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


&Scoped-define FRAME-NAME CHECK-FRAME
&Scoped-define SELF-NAME Btn_CHECK-OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CHECK-OK MAIN-WIN
ON CHOOSE OF Btn_CHECK-OK IN FRAME CHECK-FRAME /* D o n e */
DO:
   HIDE FRAME CHECK-FRAME.
   VIEW FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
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
  IF LC_Action <> "View" THEN DO:
     IF NOT LL_AllRisks AND
        PRODRI.RiskList = "" THEN DO:
        MESSAGE "You must Select the Risks to Consider!"
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
  END.
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN
      ASSIGN SEL-RISKS:SENSITIVE = yes.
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


&Scoped-define FRAME-NAME CHECK-FRAME
&Scoped-define SELF-NAME CHECK-EDITOR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHECK-EDITOR MAIN-WIN
ON END-ERROR OF CHECK-EDITOR IN FRAME CHECK-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODRI.Class_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODRI.Class_Code MAIN-WIN
ON HELP OF PRODRI.Class_Code IN FRAME MAIN-UPDATE-FRAME /* Class of Business */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_COB
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\Clofbus.w(True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODRI.Class_Code MAIN-WIN
ON LEAVE OF PRODRI.Class_Code IN FRAME MAIN-UPDATE-FRAME /* Class of Business */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE    MAIN-BUFFER.Product = LC_Product AND ~
                                MAIN-BUFFER.Class_Code = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUniq.i}
  &UNDEFINE MAIN-UNIQUE

  &SCOPED-DEFINE DESC-FIELD    LC_COB
  &SCOPED-DEFINE DISPLAY-MSG   yes
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  FIND CLOFBUS WHERE CLOFBUS.Class_Code BEGINS {&SELF-NAME} NO-LOCK NO-ERROR.
  IF AVAILABLE CLOFBUS AND
     NOT AMBIGUOUS CLOFBUS THEN DO:
     ASSIGN {&SELF-NAME}:SCREEN-VALUE  = CLOFBUS.Class_Code
            {&SELF-NAME}               = CLOFBUS.Class_Code
            {&DESC-FIELD}:SCREEN-VALUE = CLOFBUS.Class_Desc.
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AllRisks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllRisks MAIN-WIN
ON VALUE-CHANGED OF LL_AllRisks IN FRAME MAIN-UPDATE-FRAME /* All Risks */
DO:
   ASSIGN {&SELF-NAME}.
   IF LL_AllRisks THEN DO:
      ASSIGN SEL-Risks:LIST-ITEMS = "*"
             SEL-Risks:SENSITIVE  = no
             LC_RiskName = "All Class of Business Risks"
             PRODRI.RiskList = "*".
   END.
   ELSE DO:
      ASSIGN SEL-Risks:LIST-ITEMS = PRODRI.RiskList
             SEL-Risks:SENSITIVE  = yes
             LC_RiskName = "".
   END.
   DISPLAY LC_RiskName
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_Used
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Used MAIN-WIN
ON VALUE-CHANGED OF LL_Used IN FRAME MAIN-FRAME /* Product Used */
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
   IF AVAILABLE PRODRI
      THEN ASSIGN Bn_Check:SENSITIVE = yes
                  BN_Main:SENSITIVE  = (PRODRI.OrderNo > 1) and LL_CanDelete.
      ELSE ASSIGN Bn_Check:SENSITIVE = no
                  BN_Main:SENSITIVE  = no.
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
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN BN_Main:SENSITIVE = (PRODRI.OrderNo > 1) AND
                                 (ENTRY(1,BN_Main:PRIVATE-DATA) = "1")
             LC_RiskList = ""
             SEL-RISKS = ""
             SEL-RISKS:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = PRODRI.RiskList.
      IF GL_Develop OR
         (LL_DifFacult AND
          (ENTRY(1,Bn_Facultative:PRIVATE-DATA) = "1")) THEN DO:
         DISPLAY Bn_Facultative WITH FRAME MAIN-FRAME.
         ENABLE  Bn_Facultative WITH FRAME MAIN-FRAME.
      END.
      IF PRODRI.RiskList = "" 
      THEN LC_RiskList:LIST-ITEMS = "- User-Defined when Writing Business.".
      ELSE IF PRODRI.RiskList = "*"
           THEN LC_RiskList:LIST-ITEMS = "- All Risks under Class of Business".
           ELSE DO:
                ASSIGN LC_RiskList:LIST-ITEMS = "X".
                DO LI_WORK = 1 to NUM-ENTRIES(PRODRI.RiskList):
                   LI_RISK = INTEGER(ENTRY(LI_WORK, PRODRI.RiskList)).
                   FIND COBRISK WHERE COBRISK.Class_Code = PRODRI.Class_Code
                                  AND COBRISK.Risk_No = LI_Risk NO-LOCK NO-ERROR.
                   IF AVAILABLE COBRISK
                   THEN LC_RiskList:LIST-ITEMS = LC_RiskList:LIST-ITEMS + "," + 
                                                 STRING(LI_Risk, ">>>9") + " " +
                                                 REPLACE(COBRISK.Risk_Name,","," ").
                   ELSE LC_RiskList:LIST-ITEMS = LC_RiskList:LIST-ITEMS + "," + 
                                                 STRING(LI_Risk, ">>>9") + 
                                                 " *** Not Found under Class of Business ***".
                END.
                LC_RiskList:LIST-ITEMS = SUBSTR(LC_RiskList:LIST-ITEMS,3).
           END.

   END.
   ELSE DO:
      DISABLE Bn_Facultative Bn_Check BN_Main WITH FRAME MAIN-FRAME.
      LC_RiskList:LIST-ITEMS = "".
   END.
   DISPLAY LC_RiskList
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODRI.MinSIAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODRI.MinSIAmt MAIN-WIN
ON ENTRY OF PRODRI.MinSIAmt IN FRAME MAIN-UPDATE-FRAME /* 1st U/w Limit */
DO:
  ASSIGN LL_AllRisks:SENSITIVE = yes
         LL_AllRisks = (PRODRI.RiskList = "*")
         SEL-Risks:SENSITIVE = (PRODRI.RiskList <> "*").
  IF LL_Main THEN DO:
     ASSIGN PRODRI.UWGrill:SENSITIVE = yes.
  END.
  ELSE DO: 
     ASSIGN PRODRI.UWGrill:SENSITIVE = no
            PRODRI.UWGrill = ""
            PRODRI.UWGrill:SCREEN-VALUE = ""
            LC_UWGrill = ""
            LC_UWGrill:SCREEN-VALUE = "".
  END.
  APPLY "VALUE-CHANGED" TO LL_AllRisks.
  LC_RiskName = "".
  DISPLAY LL_MAIN
          LC_Notes
          LL_AllRisks
          LC_RiskName
     WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODRI.OrderNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODRI.OrderNo MAIN-WIN
ON LEAVE OF PRODRI.OrderNo IN FRAME MAIN-UPDATE-FRAME /* Seq# */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE    MAIN-BUFFER.Product = LC_Product AND ~
                                MAIN-BUFFER.OrderNo = INTEGER({&SELF-NAME}:SCREEN-VALUE)
  {incl\TM-MUniq.i}
  &UNDEFINE MAIN-UNIQUE
  IF INTEGER({&SELF-NAME}:SCREEN-VALUE) < 1 THEN DO:
     MESSAGE "0 is Invalid!".
     RETURN NO-APPLY.
  END.
  ASSIGN {&SELF-NAME}
         LL_Main = ({&SELF-NAME} = 1).
  IF LL_Main THEN
     ASSIGN PRODRI.UWGrill:SENSITIVE = yes.
  ELSE 
     ASSIGN PRODRI.UWGrill:SENSITIVE = no
            PRODRI.UWGrill = ""
            PRODRI.UWGrill:SCREEN-VALUE = ""
            LC_UWGrill = ""
            LC_UWGrill:SCREEN-VALUE = "".
  DISPLAY LL_MAIN
          LC_Notes
          LL_AllRisks
     WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODRI.QSPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODRI.QSPct MAIN-WIN
ON LEAVE OF PRODRI.QSPct IN FRAME MAIN-UPDATE-FRAME /* Retention as % of Q/Share */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= 0 OR 
      {&SELF-NAME} > 100 THEN DO:
      MESSAGE "Invalid % of Quota-Share Limit!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Risks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Risks MAIN-WIN
ON HELP OF SEL-Risks IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" THEN RETURN.
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = (IF PRODRI.RiskList = "*" THEN "" ELSE PRODRI.RiskList)
          LH_PARENT:SENSITIVE = no.

  RUN help\COBRiskm.w(False, PRODRI.Class, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     ASSIGN SEL-Risks:LIST-ITEMS = LC_Return
            PRODRI.RiskList = LC_Return.
     DISPLAY SEL-Risks
        WITH FRAME MAIN-UPDATE-FRAME.
     APPLY "ENTRY" TO SEL-Risks.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Risks MAIN-WIN
ON VALUE-CHANGED OF SEL-Risks IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   IF LC_Work <> "" THEN DO:
      IF LC_Work <> "*" THEN DO:
         FIND COBRISK WHERE COBRISK.Class_Code = PRODRI.Class_Code
                            AND COBRISK.Risk_No = INTEGER(LC_Work)
                             NO-LOCK NO-ERROR.
         IF NOT AVAILABLE COBRISK THEN
            ASSIGN LC_RiskName = "*** Error - Not Found ***".
         ELSE
            ASSIGN LC_RiskName = COBRISK.Risk_Name.
      END.
      ELSE ASSIGN LC_RiskName = "- All Risks".
   END.
   ELSE  ASSIGN LC_RiskName = "".
   ASSIGN LC_RiskName:SCREEN-VALUE = LC_RiskName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODRI.UWGrill
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODRI.UWGrill MAIN-WIN
ON HELP OF PRODRI.UWGrill IN FRAME MAIN-UPDATE-FRAME /* U/w Grill */
DO:
  &SCOPED-DEFINE DESC-FIELD     LC_UWGrill
  &SCOPED-DEFINE DISPLAY-MSG    yes  
  {incl\FldHelp.i "help\UwGrill.w (False,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODRI.UWGrill MAIN-WIN
ON LEAVE OF PRODRI.UWGrill IN FRAME MAIN-UPDATE-FRAME /* U/w Grill */
DO:
  &SCOPED-DEFINE TABLE-NAME     "_UWREQ-GRILLS"
  &SCOPED-DEFINE DESC-FIELD     LC_UWGrill
  &SCOPED-DEFINE DISPLAY-MSG    yes
  IF {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
     ASSIGN {&SELF-NAME}
            LC_UWGrill = "No Underwriting Grill is Applicable."
            LC_UWGrill:SCREEN-VALUE = LC_UWGrill.
     RETURN.
  END.
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHECK-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND PRODUCT WHERE RECID(PRODUCT) = ENTITY-RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".

ASSIGN LC_PRODUCT   = PRODUCT.Product
       LC_PRODUCT-1 = LC_PRODUCT
       LC_PRODUCT-2 = LC_PRODUCT
       LC_ProdDesc  = PRODUCT.Prod_Desc
       LC_ProdDes1  = PRODUCT.Prod_Desc
       LC_ProdDes2  = PRODUCT.Prod_Desc.
RUN CheckIfUsed.

FIND CURRENCY WHERE CURRENCY.Cur_Code = PRODUCT.Cur_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN DO:
     MESSAGE "Product Limits C/y is Not Defined!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
ASSIGN LC_CurDesc = CURRENCY.Cur_Desc
       LC_CYDesc  = CURRENCY.Cur_Short
       LC_Notes   = "Check ALL RISKS, or enter list of Risks to accept for this Product. " +
                    " This will be Applicable only for 1st and 2nd U/writers.".
   
RUN lib\GetParam.p ("_SYSTEM.INI", "_FAC-PLAC-DIF-RATES", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN LC_Work = "no".
 ASSIGN LL_DifFacult  = (LC_Work = "yes").

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\NoWindow.i}
&ELSE
{incl\UIB_Now.i}
&ENDIF

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\ProdRI.msc}                  /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckIfUsed MAIN-WIN 
PROCEDURE CheckIfUsed :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND LAST POLCOM WHERE POLCOM.Rec_Type = "1"
                      AND POLCOM.Product  = PRODUCT.Product NO-LOCK NO-ERROR.
   IF AVAILABLE POLCOM THEN DO:
      LL_Used = yes.
      IF NOT LL_Used THEN DO:
         FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "0"
                             AND POLCOM.Product  = PRODUCT.Product 
                             AND POLCOM.PIN <> 1 NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM THEN
            ASSIGN LL_Used = yes.
      END.
   END.
   ASSIGN LL_CanDelete = (NOT LL_Used) OR GL_Develop.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Check_RIP MAIN-WIN 
PROCEDURE Check_RIP :
/* -----------------------------------------------------------
     Purpose: Check with R/I Path(s)
  Parameters:  <none>
       Notes: -Check if R/I Path exist
              -Check if Maximum Sum Insured defined in PRODRI
               are not in clonflict with R/I Path
              -Check if all Risks exists and issue WARNING if
               they belong to different R/I Risk Categories.
-------------------------------------------------------------*/
   DEF VAR i               AS INT NO-UNDO.
   DEF VAR j               AS INT  NO-UNDO.
   DEF VAR LC_RIClass      AS CHAR NO-UNDO.
   DEF VAR LC_ClassName    AS CHAR NO-UNDO.
   DEF VAR LC_PathRisks    AS CHAR NO-UNDO.
   DEF VAR LC_PathLimits   AS CHAR NO-UNDO.
   DEF VAR LD_RiskLimit    AS DEC  NO-UNDO.
   DEF VAR LC_PathCur      AS CHAR NO-UNDO.

   HIDE FRAME MAIN-FRAME.
   VIEW FRAME CHECK-FRAME IN WINDOW MAIN-WIN.
   CHECK-EDITOR = "WORKING ON IT, PLEASE BE PATIENT..., THANK YOU".
   DISPLAY LC_Product-2
           LC_ProdDes2
           PRODRI.Class_Code
           CLOFBUS.Class_Desc
           CHECK-EDITOR
      WITH FRAME CHECK-FRAME.
   ASSIGN CHECK-EDITOR = ""
          LC_ERRORS    = ""
          LI_ERRORS    = 0.
   FIND FIRST RIPATH WHERE RIPATH.Class_Code = PRODRI.Class_Code 
                       NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RIPATH THEN DO:
      ASSIGN LI_Errors = 1
             LC_Errors = "- NO R/I Path was Found!." + CRLF.
   END.
   ELSE DO:
      IF RIPATH.Path_Cur = PRODUCT.Cur_Code THEN DO:
         ASSIGN LC_PathCur = LC_CYDesc.
      END.
      ELSE DO:
         FIND CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CURRENCY THEN DO:
            ASSIGN LI_ERRORS = LI_ERRORS + 1
                   LC_ERRORS = LC_ERRORS + "*** R/I Path Currency [" + RIPATH.Path_Cur + "] Not Found!" + CRLF.
         END.         
         ELSE LC_PathCur = CURRENCY.Cur_Short.
      END.
      ASSIGN LC_PathRisks  = ""
             LC_PathLimits = ""
             LC_WORK = ENTRY(INTEGER(RIPATH.Path_Status) + 1, 
                             "Pending,Revised,Tentative,Locked,Controlled,,,,,Closed")
             LC_Errors = LC_Errors + 
                         "Path: " + RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999") + "   C/Y: " + LC_PathCur + CRLF + CRLF +
                         "- Dated: " + STRING(RIPATH.Path_Date,"99/99/9999") + 
                             "    U/Year: " + STRING(RIPATH.Und_Year, "9999") + 
                             "    #Accounts: " + STRING(RIPATH.Nbr_Acc, ">9") + CRLF + CRLF +
                         "- Status: " + LC_Work + CRLF + CRLF +
                         "Risk     Total Limit" + CRLF + CRLF.

      FOR EACH RIPTHRSK WHERE RIPTHRSK.Class_Code = RIPATH.Class_Code
                          AND RIPTHRSK.Path_Seq   = RIPATH.Path_Seq NO-LOCK:
          ASSIGN LC_PathRisks = LC_PathRisks + "," + RIPTHRSK.Risk_ID
                 LD_RiskLimit = RIPTHRSK.QS_Limit + 
                                RIPTHRSK.Limit[1] + RIPTHRSK.Limit[2] + RIPTHRSK.Limit[3] +
                                RIPTHRSK.Limit[4] + RIPTHRSK.Limit[5] + RIPTHRSK.Limit[6]
                 LC_PathLimits   = LC_PathLimits   + "," + TRIM(STRING(LD_RiskLimit,">>>>>>>>>>>9"))
                 LC_ERRORS = LC_ERRORS + " " + RIPTHRSK.Risk_ID + " - " + RIPTHRSK.Descr + "  " + STRING(LD_RiskLimit, ">>>,>>>,>>>,>>9") + 
                             CRLF.
      END.
      IF NUM-ENTRIES(LC_PathRisks) = 0 THEN DO:
         ASSIGN LI_Errors = LI_Errors + 1
                LC_Errors = LC_Errors + "- No Risks are defined under R/I Path!" + CRLF.
      END.
      ELSE DO:
         ASSIGN LC_PathRisks  = SUBSTR(LC_PathRisks,2)
                LC_PathLimits = SUBSTR(LC_PathLimits,2).
         DO i = 1 TO NUM-ENTRIES(LC_PathLimits):
            ASSIGN LD_RiskLimit = DECIMAL(ENTRY(i,LC_PathLimits))
                   LC_Errors = LC_Errors + CRLF.
            IF PRODRI.MinSIAmt > 0 AND
               PRODRI.MinSIAmt > LD_RiskLimit THEN
               ASSIGN LI_Errors = LI_Errors + 1
                      LC_Errors = LC_Errors + 
                           "  WARNING - Risk ID: [" + ENTRY(i,LC_PathRisks) + 
                           "] Limit < 1st U/writer Limit." + CRLF.
            IF PRODRI.MaxSIAmt > 0 AND
               PRODRI.MaxSIAmt > LD_RiskLimit THEN
               ASSIGN LI_Errors = LI_Errors + 1
                      LC_Errors = LC_Errors + 
                           "  WARNING - Risk ID: [" + ENTRY(i,LC_PathRisks) + 
                           "] Limit < 2nd U/writer Limit." + CRLF.
            IF PRODRI.TTYShieldLimit > 0 AND
               PRODRI.TTYShieldLimit > LD_RiskLimit THEN
               ASSIGN LI_Errors = LI_Errors + 1
                      LC_Errors = LC_Errors + 
                           "  WARNING - Risk ID: [" + ENTRY(i,LC_PathRisks) + 
                           "] Limit < Treaty Shield Limit." + CRLF.
         END.
      END.
   END.

   IF LI_ERRORS > 0 THEN
      LC_ERRORS = "***** ATTENTION! THIS PRODUCT CONTAINS " +
                  STRING(LI_ERRORS, ">>9") + " ERROR(S) *****" + CRLF + CRLF +
                  LC_Errors.
   ELSE
      LC_ERRORS = "** OK ** Everything Seems Fine." + CRLF + CRLF +
                  LC_Errors.

   ASSIGN CHECK-EDITOR = LC_ERRORS.
   DISPLAY CHECK-EDITOR
      WITH FRAME CHECK-FRAME IN WINDOW MAIN-WIN.
   ENABLE CHECK-EDITOR
      WITH FRAME CHECK-FRAME IN WINDOW MAIN-WIN.
   UPDATE Btn_CHECK-OK
     WITH FRAME CHECK-FRAME  IN WINDOW MAIN-WIN.
   HIDE FRAME CHECK-FRAME.
   VIEW FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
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
  /* Hide all frames. */
  HIDE FRAME CHECK-FRAME.
  HIDE FRAME MAIN-FRAME.
  HIDE FRAME MAIN-UPDATE-FRAME.
  HIDE FRAME ORDER-FRAME.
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
  DISPLAY LC_Product-2 LC_ProdDes2 CHECK-EDITOR 
      WITH FRAME CHECK-FRAME.
  IF AVAILABLE CLOFBUS THEN 
    DISPLAY CLOFBUS.Class_Desc 
      WITH FRAME CHECK-FRAME.
  IF AVAILABLE PRODRI THEN 
    DISPLAY PRODRI.Class_Code 
      WITH FRAME CHECK-FRAME.
  ENABLE Btn_CHECK-OK 
      WITH FRAME CHECK-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-CHECK-FRAME}
  FRAME CHECK-FRAME:SENSITIVE = NO.
  DISPLAY LC_CYDesc LC_Product-1 LC_ProdDes1 LC_RiskList LL_Used ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW LC_RiskList LL_Used BN_Main Bn_Check 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Product LC_ProdDesc LC_COB LC_CurDesc LL_Main LC_UWGrill SEL-Risks 
          LL_AllRisks LC_Notes LC_RiskName 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE PRODRI THEN 
    DISPLAY PRODRI.Class_Code PRODRI.OrderNo PRODRI.MinSIAmt PRODRI.QSPct 
          PRODRI.MaxSIAmt PRODRI.TTYShieldLimit PRODRI.UWGrill 
      WITH FRAME MAIN-UPDATE-FRAME.
  ENABLE PRODRI.Class_Code PRODRI.MinSIAmt PRODRI.QSPct PRODRI.MaxSIAmt 
         PRODRI.TTYShieldLimit PRODRI.UWGrill LL_AllRisks LC_Notes B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FacultativeRI MAIN-WIN 
PROCEDURE FacultativeRI :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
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
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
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


