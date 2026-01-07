&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PRODSPCL FOR ims.PRODSPCL.
DEFINE BUFFER B-PRODUCT FOR ims.PRODUCT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\ProdSpcl.w
      PURPOSE:  Product Special Clauses
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  Oct. 7, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           PRODSPCL
&SCOPED-DEFINE MAIN-TABLE       PRODSPCL
&SCOPED-DEFINE MAIN-KEY         PRODSPCL.GCondRef
&SCOPED-DEFINE MAIN-LOG         PRODSPCL.Product + "-" + PRODSPCL.RecType + "/" + PRODSPCL.GCondRef
&SCOPED-DEFINE MAIN-WHERE       WHERE PRODSPCL.Product = LC_Product AND PRODSPCL.RecType = LC_Choice NO-LOCK, ~
 EACH GENCOND WHERE GENCOND.RecType = LC_Choice AND GENCOND.GCondRef = PRODSPCL.GCondRef 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_PRODUCT LC_ProdDesc LC_CondName PRODSPCL.RecType
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Refer: " + PRODSPCL.RecType + "/" + PRODSPCL.GCondRef SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PRODSPCL.IncludeRef

&SCOPED-DEFINE CAPS-LIST        PRODSPCL.GCondRef
&SCOPED-DEFINE MANDATORY-LIST   PRODSPCL.GCondRef
&SCOPED-DEFINE RETURN-LIST      PRODSPCL.RecType, PRODSPCL.IncludeRef

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID NO-UNDO.
      FIND PRODUCT WHERE PRODUCT.Product = "MAR" NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN ENTITY-RECID = RECID(PRODUCT).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF

DEF VAR LC_Choice AS CHAR INIT "1" NO-UNDO.

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN    = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN = ",1".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODSPCL GENCOND

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODSPCL.GCondRef GENCOND.EngName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODSPCL ~
      WHERE PRODSPCL.Product = LC_Product ~
 AND PRODSPCL.RecType = LC_Choice NO-LOCK, ~
      EACH GENCOND WHERE GENCOND.RecType = LC_Choice ~
 AND GENCOND.GCondRef = PRODSPCL.GCondRef NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODSPCL GENCOND
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODSPCL


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PRODSPCL.IncludeRef GENCOND.GCondNotes 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}IncludeRef ~{&FP2}IncludeRef ~{&FP3}
&Scoped-define ENABLED-TABLES PRODSPCL GENCOND
&Scoped-define FIRST-ENABLED-TABLE PRODSPCL
&Scoped-define SECOND-ENABLED-TABLE GENCOND
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_Dupl B_ORDER ~
B_Reports B_HELP Btn_Done Bn_ClaimReq CB_Choice LC_Lang MAIN-BRW LC_Notes 
&Scoped-Define DISPLAYED-FIELDS PRODSPCL.IncludeRef GENCOND.GCondNotes 
&Scoped-Define DISPLAYED-OBJECTS CB_Choice LC_Lang LC_Notes LC_Product-1 ~
LC_ProdDes1 ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 PRODSPCL.IncludeRef GENCOND.GCondNotes LC_Notes 
&Scoped-define List-2 PRODSPCL.IncludeRef SEL_CoversList 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ClaimReq 
     LABEL "Set Product Claim Requirements..." 
     SIZE 37.2 BY 1.14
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

DEFINE BUTTON B_Dupl 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Copy":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Copy From...".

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

DEFINE VARIABLE CB_Choice AS CHARACTER FORMAT "X(256)":U INITIAL "1- Special Conditions" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1- Special Conditions","2- Special Clauses","3- Exclusions" 
     SIZE 33.2 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 56 BY 3.43
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_ProdDes1 AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 92.2 BY .81
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-1 AS CHARACTER FORMAT " X(5)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .81
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 5 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Lang AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&English", "0",
"&French", "1",
"&Arabic", "2"
     SIZE 11 BY 2.29 TOOLTIP "Select Language"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 1.43.

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 33.2 BY 1.33
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.6 BY 3.19.

DEFINE RECTANGLE RECT-27
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.6 BY 12.38.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 1.86.

DEFINE VARIABLE SEL-Covers AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17.8 BY 5.91 TOOLTIP "Covers where Component applies"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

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

DEFINE VARIABLE LC_CondName AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 78.4 BY 2.38 NO-BOX 
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CoverDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cover" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 74.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 90.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(5)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.6 BY 4.1.

DEFINE RECTANGLE RECT-29
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.6 BY 3.91.

DEFINE RECTANGLE RECT-30
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 105 BY 7.91.

DEFINE RECTANGLE RECT-31
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81.8 BY 4.1.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.6 BY 1.86.

DEFINE VARIABLE SEL_CoversList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 18.4 BY 7.14 TOOLTIP "Covers where Components applies" NO-UNDO.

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
      PRODSPCL, 
      GENCOND SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODSPCL.GCondRef COLUMN-LABEL "Special Condition Reference" FORMAT "X(32)"
            COLUMN-FGCOLOR 4
      GENCOND.EngName COLUMN-LABEL "English Description" FORMAT "X(60)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 97.8 BY 11.29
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
         AT COL 32.2 ROW 3.76
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     PRODSPCL.RecType AT ROW 2.62 COL 17 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Special Condition", "1":U,
"Special Clause", "2":U,
"Exclusion", "3":U
          SIZE 21 BY 3.19
          FGCOLOR 1 FONT 4
     PRODSPCL.GCondRef AT ROW 2.62 COL 38.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 30.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_CondName AT ROW 3.81 COL 40.6 NO-LABEL
     PRODSPCL.IncludeRef AT ROW 6.81 COL 17.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&Manually", "0":U,
"&Always", "1":U,
"&Cover Based", "2":U
          SIZE 16.4 BY 2.86
          FGCOLOR 1 FONT 4
     SEL_CoversList AT ROW 10.52 COL 17.2 HELP
          "Covers where Component applies" NO-LABEL
     LC_CoverDesc AT ROW 16.62 COL 42.8 COLON-ALIGNED
     B_OK_MAIN AT ROW 18.76 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.76 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.76 COL 77.6
     BN_Prev_Main AT ROW 18.76 COL 83.2
     BN_Next_Main AT ROW 18.76 COL 88.8
     BN_Last_Main AT ROW 18.76 COL 94.4
     B_HELP_MAIN AT ROW 18.76 COL 101 HELP
          "Help"
     LC_Product AT ROW 1.14 COL 13.2 COLON-ALIGNED
     LC_ProdDesc AT ROW 1.14 COL 27.8 COLON-ALIGNED NO-LABEL
     " Type" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 1.91 COL 16.4
          FONT 4
     " Reference" VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 1.91 COL 40
          FONT 4
     RECT-28 AT ROW 2.29 COL 15.2
     RECT-31 AT ROW 2.29 COL 38.4
     " Include" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 6.05 COL 16.4
          FONT 4
     RECT-29 AT ROW 6.29 COL 15.2
     " Covers" VIEW-AS TEXT
          SIZE 8.2 BY .62 AT ROW 9.76 COL 16.6
          FONT 4
     RECT-30 AT ROW 10.1 COL 15.2
     RECT-8 AT ROW 18.48 COL 2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.8 BY 20.52
         FONT 8
         TITLE "Product Special Condition, Clause or Exclusion":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_Dupl AT ROW 1.38 COL 26.4 HELP
          "Copy Components from another Product"
     B_ORDER AT ROW 1.38 COL 97.8 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 103.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 109 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 114.6 HELP
          "Exit this Process"
     Bn_ClaimReq AT ROW 4.76 COL 62.8 HELP
          "Set Product Claim Requirements"
     CB_Choice AT ROW 4.86 COL 7.6 COLON-ALIGNED HELP
          "Select what to Show"
     LC_Lang AT ROW 4.91 COL 103.2 HELP
          "Select Language to Display Clause Details" NO-LABEL
     MAIN-BRW AT ROW 6.14 COL 2.2 HELP
          "Select Product Component"
     PRODSPCL.IncludeRef AT ROW 8 COL 103.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Manually", "0":U,
"Always", "1":U,
"Cover Based", "2":U
          SIZE 16.6 BY 2.57 TOOLTIP "When to Include Selected Component"
          FGCOLOR 9 FONT 4
     SEL-Covers AT ROW 10.67 COL 103 HELP
          "List of Covers where Selected Component Applies" NO-LABEL
     GENCOND.GCondNotes AT ROW 17.62 COL 9.2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 56 BY 3.43 TOOLTIP "Component Notes"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     LC_Notes AT ROW 17.62 COL 65.6 HELP
          "English Clause" NO-LABEL
     LC_Product-1 AT ROW 3.29 COL 13 COLON-ALIGNED
     LC_ProdDes1 AT ROW 3.29 COL 26.2 COLON-ALIGNED NO-LABEL
     ORDER-FILL AT ROW 19 COL 3 NO-LABEL
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-25 AT ROW 1.43 COL 45.6
     "  Product  Components" VIEW-AS TEXT
          SIZE 31 BY 1 AT ROW 1.57 COL 46.8
          BGCOLOR 15 FGCOLOR 9 FONT 23
     RECT-14 AT ROW 3.14 COL 2.4
     " Language" VIEW-AS TEXT
          SIZE 11.8 BY .62 AT ROW 4.14 COL 102.6
          FONT 4
     RECT-27 AT ROW 4.48 COL 101
     RECT-26 AT ROW 4.48 COL 101
     " Include" VIEW-AS TEXT
          SIZE 8.6 BY .62 AT ROW 7.29 COL 102.6
          FONT 4
     "Details" VIEW-AS TEXT
          SIZE 7.8 BY .71 AT ROW 16.86 COL 114.2
     "Notes:" VIEW-AS TEXT
          SIZE 7 BY .71 AT ROW 17.62 COL 2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.8 BY 20.52
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-PRODSPCL B "?" ? ims PRODSPCL
      TABLE: B-PRODUCT B "?" ? ims PRODUCT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Product Special Conditions / Exclusions"
         COLUMN             = 32.4
         ROW                = 7.05
         HEIGHT             = 20.52
         WIDTH              = 121.8
         MAX-HEIGHT         = 20.52
         MAX-WIDTH          = 121.8
         VIRTUAL-HEIGHT     = 20.52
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
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.



/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Lang MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODSPCL-MAIN".

/* SETTINGS FOR EDITOR GENCOND.GCondNotes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       GENCOND.GCondNotes:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       GENCOND.GCondNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RADIO-SET PRODSPCL.IncludeRef IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR EDITOR LC_Notes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Notes:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       LC_Notes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdDes1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-25 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-26 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-27 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Covers IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-Covers:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODSPCL-FORM".

/* SETTINGS FOR FILL-IN PRODSPCL.GCondRef IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PRODSPCL.GCondRef:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RADIO-SET PRODSPCL.IncludeRef IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR LC_CondName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_CondName:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_CoverDesc IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CoverDesc:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-29 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-30 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-31 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET PRODSPCL.RecType IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL_CoversList IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       SEL_CoversList:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODSPCL,ims.GENCOND WHERE ims.PRODSPCL ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODSPCL.Product = LC_Product
 AND PRODSPCL.RecType = LC_Choice"
     _JoinCode[2]      = "GENCOND.RecType = LC_Choice
 AND GENCOND.GCondRef = PRODSPCL.GCondRef"
     _FldNameList[1]   > ims.PRODSPCL.GCondRef
"PRODSPCL.GCondRef" "Special Condition Reference" "X(32)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.GENCOND.EngName
"GENCOND.EngName" "English Description" "X(60)" "character" ? ? 4 ? ? ? no ?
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
ON CTRL-C OF FRAME MAIN-UPDATE-FRAME /* Product Special Condition, Clause or Exclusion */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Product Special Condition, Clause or Exclusion */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ClaimReq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ClaimReq MAIN-WIN
ON CHOOSE OF Bn_ClaimReq IN FRAME MAIN-FRAME /* Set Product Claim Requirements... */
DO:
   RUN ClaimReq.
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


&Scoped-define SELF-NAME B_Dupl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Dupl MAIN-WIN
ON CHOOSE OF B_Dupl IN FRAME MAIN-FRAME /* Copy */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN CopyFrom.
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
   IF LC_Action = "View" THEN
      ASSIGN SEL_CoversList:SENSITIVE = yes.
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


&Scoped-define SELF-NAME CB_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Choice MAIN-WIN
ON VALUE-CHANGED OF CB_Choice IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN {&SELF-NAME}
          LC_Choice = SUBSTR(CB_Choice,1,1)
          LC_Work = ENTRY(INTEGER(LC_Choice), 
                    "Special Condition,Special Clause, Exclusion")
          PRODSPCL.GCondRef:LABEL IN BROWSE MAIN-BRW = LC_Work + " Reference".
   RUN Open_Query.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LC_Lang:SENSITIVE = yes
             MAIN-BRW:TOOLTIP = LC_ProdDes1 + " " + LC_Work + "s".
      GET FIRST MAIN-BRW.
      REPOSITION MAIN-BRW TO RECID RECID({&MAIN-TABLE}).
   END.
   ELSE DO:
      ASSIGN GENCOND.GCondNotes:SCREEN-VALUE = ""
             MAIN-BRW:TOOLTIP = "No " + LC_Work + "s are Defined for " + LC_ProdDes1
             LC_Lang:SENSITIVE = no
             LC_Notes:SCREEN-VALUE = "".
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODSPCL.GCondRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSPCL.GCondRef MAIN-WIN
ON HELP OF PRODSPCL.GCondRef IN FRAME MAIN-UPDATE-FRAME /* Reference */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_CondName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE NO-ASSIGN     yes
  {incl\FldHelp.i "help\GenCond.w(False, LC_Choice, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE NO-ASSIGN
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSPCL.GCondRef MAIN-WIN
ON LEAVE OF PRODSPCL.GCondRef IN FRAME MAIN-UPDATE-FRAME /* Reference */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.PRODUCT = LC_Product ~
                     AND MAIN-BUFFER.RecType      = LC_Choice ~
                     AND MAIN-BUFFER.GCondRef = {&SELF-NAME}:SCREEN-VALUE
  &SCOPED-DEFINE DESC-FIELD    LC_CondName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\IFHelpGo.i}
  {incl\TM-MUniq.i}
  {incl\NotEmpty.i}
  ASSIGN LC_WORK = {&SELF-NAME}:SCREEN-VALUE.
  FIND GENCOND WHERE GENCOND.RecType = LC_Choice
                 AND GENCOND.GCondRef = LC_WORK NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GENCOND THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_CondName:SCREEN-VALUE = GENCOND.EngName.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSPCL.IncludeRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSPCL.IncludeRef MAIN-WIN
ON VALUE-CHANGED OF PRODSPCL.IncludeRef IN FRAME MAIN-UPDATE-FRAME /* Include */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < "2" THEN DO:
      ASSIGN SEL_CoversList:LIST-ITEMS = ""
             SEL_CoversList = ""
             SEL_CoversList:SENSITIVE = no.
      DISPLAY SEL_CoversList
         WITH FRAME MAIN-UPDATE-FRAME.
      HIDE LC_CoverDesc IN FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ASSIGN SEL_CoversList:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PRODSPCL.IncludeRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSPCL.IncludeRef MAIN-WIN
ON VALUE-CHANGED OF PRODSPCL.IncludeRef IN FRAME MAIN-FRAME /* Include */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Lang
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Lang MAIN-WIN
ON VALUE-CHANGED OF LC_Lang IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      LC_Notes:SCREEN-VALUE = (IF LC_Lang = "0" 
                                  THEN GENCOND.EngDetails
                                  ELSE (IF LC_Lang = "1" 
                                           THEN GENCOND.FrnDetails
                                           ELSE GENCOND.ArbDetails)).
   END.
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
      ENABLE LC_Lang PRODSPCL.IncludeRef WITH FRAME MAIN-FRAME.
      ASSIGN LC_Notes:SCREEN-VALUE = (IF LC_Lang = "0" 
                                  THEN GENCOND.EngDetails
                                  ELSE (IF LC_Lang = "1" 
                                           THEN GENCOND.FrnDetails
                                           ELSE GENCOND.ArbDetails))
             LC_Notes:TOOLTIP = (IF LC_Lang = "0" 
                                  THEN "English"
                                  ELSE (IF LC_Lang = "1" 
                                           THEN "French"
                                           ELSE "Arabic")) + " Details".
      IF PRODSPCL.IncludeRef = "2" THEN DO:
         ASSIGN SEL-Covers:LIST-ITEMS = PRODSPCL.CoversList
                SEL-Covers:TOOLTIP    = "Covers where " + PRODSPCL.GCondRef + " applies"
                SEL-Covers            = ENTRY(1, PRODSPCL.CoversList)
                SEL-Covers:SENSITIVE  = yes.
                SEL-Covers:VISIBLE    = yes.
      END.
      ELSE DO:
         ASSIGN SEL-Covers:LIST-ITEMS = ""
                SEL-Covers:TOOLTIP    = ""
                SEL-Covers            = ""
                SEL-Covers:VISIBLE    = no.
      END.
   END.
   ELSE DO:
     ASSIGN GENCOND.GCondNotes:SCREEN-VALUE = ""
            LC_Notes:SCREEN-VALUE = ""
            SEL-Covers:VISIBLE = no.
     DISABLE LC_Lang PRODSPCL.IncludeRef WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SEL_CoversList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_CoversList MAIN-WIN
ON HELP OF SEL_CoversList IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" THEN RETURN NO-APPLY.
    ASSIGN LC_Work = SEL_CoversList:LIST-ITEMS
          LI_Work = PRODUCT.Prod_Str.
   RUN help\PTmplSel.w(False, LC_Product, LI_Work, INPUT-OUTPUT LC_Work).
   IF TRIM(LC_WORK) = "" THEN DO:
      ASSIGN SEL_CoversList:LIST-ITEMS = ""
             SEL_CoversList            = "".
   END.
   ELSE DO:
      ASSIGN SEL_CoversList:LIST-ITEMS = LC_Work
             SEL_CoversList            = ENTRY(1,LC_Work).
   END.
   DISPLAY SEL_CoversList
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_CoversList MAIN-WIN
ON VALUE-CHANGED OF SEL_CoversList IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   IF LC_Work = "" THEN DO:
      HIDE LC_CoverDesc IN FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      FIND COVERAGE WHERE COVERAGE.Cover = LC_Work NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COVERAGE THEN
         ASSIGN LC_CoverDesc = "*** Error - Covergae Not Found! ***".
      ELSE
         ASSIGN LC_CoverDesc = COVERAGE.Eng_Desc.
      DISPLAY LC_CoverDesc
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND PRODUCT WHERE RECID(PRODUCT) = ENTITY-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
ASSIGN LC_PRODUCT   = PRODUCT.Product
       LC_PRODUCT-1 = LC_PRODUCT
       LC_ProdDesc  = PRODUCT.Prod_Desc
       LC_ProdDes1  = PRODUCT.Prod_Desc.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\NoWindow.i}
&ELSE
{incl\UIB_NoW.i}
&ENDIF

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\ProdSpcl.msc}                /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ClaimReq MAIN-WIN 
PROCEDURE ClaimReq :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN Hide_Frames.
   RUN insur\ProdClmRq.w (BUFFER PRODUCT, MAIN-WIN).
   RUN Show_MAIN_FRAME.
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
DEF VAR cList  AS CHAR NO-UNDO.
DEF VAR cFromProduct AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cList = "".
   FOR EACH B-PRODUCT NO-LOCK:
       IF B-PRODUCT.Product = PRODUCT.Product THEN NEXT.
       IF NOT CAN-FIND(FIRST B-PRODSPCL WHERE B-PRODSPCL.Product = B-PRODUCT.Product
                                          AND B-PRODSPCL.RecType = LC_Choice NO-LOCK) THEN NEXT.
       cList = cList + "," + B-PRODUCT.Product + " - " + REPLACE(B-PRODUCT.Prod_Desc,",", " ").
   END.
   IF cList = "" THEN RETURN "ERROR".
   ASSIGN cList = SUBSTR(cList,2)
          cFromProduct = "" 
          LC_Work = "".
   RUN util\InpSel.w ("Product",
                     "Copy " + SUBSTR(CB_Choice:SCREEN-VALUE,4) + " from Product...",
                     cList,
                     "Please Select the Product which " + SUBSTR(CB_Choice:SCREEN-VALUE,4) +
                        " are to be Copied to " + LC_ProdDes1,
                     INPUT-OUTPUT cFromProduct).
   IF cFromProduct = "" OR
      cFromProduct = ? THEN DO:
      MESSAGE "No Product was Selected!" SKIP
              "Operation wsa Aborted." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   IF CAN-FIND (FIRST B-PRODSPCL WHERE B-PRODSPCL.Product = LC_Product
                                   AND B-PRODSPCL.RecType = LC_Choice NO-LOCK) THEN DO:
      LC_Work = "Product Existing " + SUBSTR(CB_Choice:SCREEN-VALUE,4) + " will be DELETED!".
   END.
   LL_Work = no.
   MESSAGE "You've Selected to Copy:" SUBSTR(CB_Choice:SCREEN-VALUE,4) SKIP(1)
           " - From:" cFromProduct SKIP
           " - To:" LC_ProdDes1 SKIP
           LC_Work SKIP(1)
           "    Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN cFromProduct = SUBSTR(cFromProduct,1,3)
          LC_Work = "".

   CLOSE QUERY MAIN-BRW.
   FOR EACH B-PRODSPCL WHERE B-PRODSPCL.Product = LC_Product
                         AND B-PRODSPCL.RecType = LC_Choice:
       DELETE B-PRODSPCL.
   END.

   FOR EACH B-PRODSPCL WHERE B-PRODSPCL.Product = cFromProduct
                         AND B-PRODSPCL.RecType = LC_Choice NO-LOCK:
       CREATE PRODSPCL.
       BUFFER-COPY B-PRODSPCL
                TO   PRODSPCL
            ASSIGN PRODSPCL.Product = LC_Product.
   END.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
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
  /* Hide all frames. */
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
  DISPLAY CB_Choice LC_Lang LC_Notes LC_Product-1 LC_ProdDes1 ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE GENCOND THEN 
    DISPLAY GENCOND.GCondNotes 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODSPCL THEN 
    DISPLAY PRODSPCL.IncludeRef 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Delete B_Dupl B_ORDER B_Reports B_HELP Btn_Done 
         Bn_ClaimReq CB_Choice LC_Lang MAIN-BRW PRODSPCL.IncludeRef 
         GENCOND.GCondNotes LC_Notes 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_CondName SEL_CoversList LC_Product LC_ProdDesc 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE PRODSPCL THEN 
    DISPLAY PRODSPCL.RecType PRODSPCL.GCondRef PRODSPCL.IncludeRef 
      WITH FRAME MAIN-UPDATE-FRAME.
  ENABLE PRODSPCL.IncludeRef SEL_CoversList B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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


