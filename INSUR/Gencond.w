&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\GenCond.w
      PURPOSE:  General Conditions
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  August 6, 1996
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           GENCOND

&SCOPED-DEFINE MAIN-TABLE       GENCOND
&SCOPED-DEFINE MAIN-KEY         GENCOND.RecType
&SCOPED-DEFINE MAIN-KEY1        GENCOND.GCondRef
&SCOPED-DEFINE MAIN-LOG         GENCOND.RecType + "/" + GENCOND.GCondRef
&SCOPED-DEFINE MAIN-WHERE       WHERE GENCOND.RecType = LC_FromType
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        BY GENCOND.NextOrder
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_GenCondNote
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY} {&MAIN-KEY1}
&SCOPED-DEFINE M-DEL-MSG        "Ref: " + {&MAIN-KEY} + "/" + {&MAIN-KEY1} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no {&MAIN-KEY1}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          GENCOND.EngName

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

&SCOPED-DEFINE MAIN-VALIDATE           insur\GenCond.vld
&SCOPED-DEFINE MANDATORY-LIST          EngName GCondRef
/* &SCOPED-DEFINE CALCULATOR-LIST      */
/* &SCOPED-DEFINE CALENDAR-LIST        */
&SCOPED-DEFINE CAPS-LIST               GENCOND.GCondRef
&SCOPED-DEFINE RETURN-LIST             GENCOND.RecType


/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 2                       /* Disabled      */
       LC_ORDLST_MAIN        = "Reference,1,Next Order,2".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_Choice   AS CHAR NO-UNDO.
DEF VAR LC_FromType AS CHAR NO-UNDO.
DEF VAR LC_ToType   AS CHAR NO-UNDO.
DEF VAR LC_FilesLoc AS CHAR NO-UNDO.
DEF VAR LI_Error    AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GENCOND PRODCOND PRODUCT PRODSPCL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GENCOND.GCondRef GENCOND.NextOrder 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GENCOND ~
      WHERE GENCOND.RecType = LC_FromType NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GENCOND
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GENCOND


/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW PRODCOND.Product PRODUCT.Prod_Desc ~
PRODCOND.EffectDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-PROD-BRW
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY PROD-BRW FOR EACH PRODCOND ~
      WHERE PRODCOND.GCondRef = GENCOND.GCondRef NO-LOCK, ~
      EACH PRODUCT OF PRODCOND NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW PRODCOND PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW PRODCOND


/* Definitions for BROWSE PROD-BRW2                                     */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW2 PRODSPCL.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW2 
&Scoped-define FIELD-PAIRS-IN-QUERY-PROD-BRW2
&Scoped-define OPEN-QUERY-PROD-BRW2 OPEN QUERY PROD-BRW2 FOR EACH PRODSPCL ~
      WHERE PRODSPCL.RecType = GENCOND.RecType ~
 AND PRODSPCL.GCondRef = GENCOND.GCondRef NO-LOCK, ~
      EACH PRODUCT OF PRODSPCL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW2 PRODSPCL PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW2 PRODSPCL


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GENCOND.GCondNotes ~
GENCOND.PhysicalAttachement 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}GCondNotes ~{&FP2}GCondNotes ~{&FP3}~
 ~{&FP1}PhysicalAttachement ~{&FP2}PhysicalAttachement ~{&FP3}
&Scoped-define ENABLED-TABLES GENCOND
&Scoped-define FIRST-ENABLED-TABLE GENCOND
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done CB_Choice MAIN-BRW LL_EnglishDetails ~
LL_FrenchDetails LL_ArabicDetails PROD-BRW2 PROD-BRW 
&Scoped-Define DISPLAYED-FIELDS GENCOND.GCondNotes ~
GENCOND.PhysicalAttachement GENCOND.EngName GENCOND.CreationDate ~
GENCOND.SupplierName GENCOND.LastPrint GENCOND.LastQty GENCOND.NextOrder 
&Scoped-Define DISPLAYED-OBJECTS CB_Choice LL_EnglishDetails ~
LL_FrenchDetails LL_ArabicDetails ORDER-FILL LC_GenCondNote1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 GENCOND.GCondNotes GENCOND.PhysicalAttachement ~
GENCOND.EngName GENCOND.CreationDate GENCOND.SupplierName GENCOND.LastPrint ~
GENCOND.LastQty GENCOND.NextOrder ORDER-FILL LC_GenCondNote1 
&Scoped-define List-2 GENCOND.PhysicalAttachement GENCOND.EngName ~
GENCOND.FrnName GENCOND.ArbName GENCOND.CreationDate GENCOND.SupplierName ~
GENCOND.LastPrint GENCOND.LastQty GENCOND.NextOrder GENCOND.GCondNotes 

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

DEFINE VARIABLE CB_Choice AS CHARACTER FORMAT "X(256)":U INITIAL "1- General Conditions" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1- General Conditions","2- Special Conditions","3- Special Clauses","4- Exclusions" 
     SIZE 31.6 BY 1.05
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_GenCondNote1 AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 60.6 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
     LABEL "Order" 
      VIEW-AS TEXT 
     SIZE 43.6 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 122.2 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_ArabicDetails AS LOGICAL INITIAL no 
     LABEL "Arabic" 
     VIEW-AS TOGGLE-BOX
     SIZE 10.2 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_EnglishDetails AS LOGICAL INITIAL no 
     LABEL "English" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.4 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FrenchDetails AS LOGICAL INITIAL no 
     LABEL "French" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.4 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE BUTTON Bn_AppendText 
     LABEL "Append File..." 
     SIZE 15 BY 1.14 TOOLTIP "Append User-Defined Text file"
     FONT 4.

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

DEFINE BUTTON Bn_LoadUserText 
     LABEL "Load File..." 
     SIZE 12.8 BY 1.14 TOOLTIP "Load User-Defined Text file"
     FONT 4.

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

DEFINE BUTTON Bn_SaveText 
     LABEL "Save Details to file..." 
     SIZE 24 BY 1.14 TOOLTIP "Save Details as User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_SpellCheck 
     IMAGE-UP FILE "icons\spellcku":U
     IMAGE-INSENSITIVE FILE "icons\spellcki":U
     LABEL "Spell Check" 
     SIZE 5.6 BY 1.24 TOOLTIP "Spell Check"
     FONT 4.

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

DEFINE VARIABLE LC_Details AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 8000 SCROLLBAR-VERTICAL
     SIZE 122.8 BY 5.38 TOOLTIP "English Details"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DetailsHdr AS CHARACTER FORMAT "X(256)":U INITIAL "Component Details to Print in:" 
      VIEW-AS TEXT 
     SIZE 32.8 BY .71 NO-UNDO.

DEFINE VARIABLE LC_GenCondNote AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 77.6 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Lang AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "&English", "0",
"&French", "1",
"&Arabic", "2"
     SIZE 35.6 BY .81 TOOLTIP "Select Language"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76 BY 1.81.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40.2 BY 1.81.

DEFINE RECTANGLE RECT-71
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.8 BY 3.24.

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
     FGCOLOR 9  NO-UNDO.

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
DEFINE QUERY MAIN-BRW FOR 
      GENCOND SCROLLING.

DEFINE QUERY PROD-BRW FOR 
      PRODCOND, 
      PRODUCT SCROLLING.

DEFINE QUERY PROD-BRW2 FOR 
      PRODSPCL, 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GENCOND.GCondRef FORMAT "X(34)" COLUMN-FGCOLOR 1
      GENCOND.NextOrder
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 51.6 BY 15.52
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW MAIN-WIN _STRUCTURED
  QUERY PROD-BRW NO-LOCK DISPLAY
      PRODCOND.Product FORMAT "X(7)"
      PRODUCT.Prod_Desc COLUMN-LABEL "Insurance Product" FORMAT "X(46)"
            COLUMN-FONT 4
      PRODCOND.EffectDate COLUMN-LABEL "  Effective"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 70 BY 7.05
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Insurance Product using Select Component".

DEFINE BROWSE PROD-BRW2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW2 MAIN-WIN _STRUCTURED
  QUERY PROD-BRW2 NO-LOCK DISPLAY
      PRODSPCL.Product COLUMN-LABEL "Product" FORMAT "X(7)"
      PRODUCT.Prod_Desc COLUMN-LABEL "Product Name" FORMAT "X(56)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 70 BY 7.05
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Insurance Product using Select Component".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     GENCOND.RecType AT ROW 1.76 COL 4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "General Condition", "0":U,
"Special Condition", "1":U,
"Special Clause", "2":U,
"Exclusion", "3":U
          SIZE 21.6 BY 2.62 TOOLTIP "Policy Component Type"
          FGCOLOR 1 FONT 4
     GENCOND.GCondRef AT ROW 1.81 COL 26.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 36.2 BY 1.05 TOOLTIP "Reference"
          BGCOLOR 15 FGCOLOR 4 
     GENCOND.PhysicalAttachement AT ROW 2.24 COL 67.6
          VIEW-AS TOGGLE-BOX
          SIZE 24 BY .62
          FGCOLOR 1 FONT 4
     GENCOND.EngName AT ROW 4.67 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(200)"
          VIEW-AS FILL-IN 
          SIZE 112.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GENCOND.FrnName AT ROW 5.71 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(200)"
          VIEW-AS FILL-IN 
          SIZE 112.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GENCOND.ArbName AT ROW 6.81 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(200)"
          VIEW-AS FILL-IN 
          SIZE 112.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GENCOND.CreationDate AT ROW 7.91 COL 23.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     GENCOND.SupplierName AT ROW 7.91 COL 53.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 69 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GENCOND.LastPrint AT ROW 9 COL 53.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     GENCOND.LastQty AT ROW 9 COL 81.4 COLON-ALIGNED AUTO-RETURN  FORMAT ">>>,>>>"
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     GENCOND.NextOrder AT ROW 9 COL 108.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     GENCOND.GCondNotes AT ROW 10.14 COL 9.8 HELP
          "Notes related to this Policy Component" NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 4000 SCROLLBAR-VERTICAL
          SIZE 115 BY 3.33 TOOLTIP "Component Notes"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Bn_LoadUserText AT ROW 13.62 COL 72 HELP
          "Load User-Defined Text File"
     Bn_AppendText AT ROW 13.62 COL 85.2 HELP
          "Append User-Defined Text File"
     Bn_SaveText AT ROW 13.62 COL 100.8 HELP
          "Save Details as User-Defined Text file"
     LC_Lang AT ROW 13.81 COL 35 HELP
          "Select Language to Display/Edit" NO-LABEL
     LC_Details AT ROW 14.91 COL 2 HELP
          "Enter Details in above Selected Language" NO-LABEL
     Bn_SpellCheck AT ROW 20.76 COL 3 HELP
          "Spell Check"
     B_OK_MAIN AT ROW 20.76 COL 10.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 20.76 COL 26.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 20.76 COL 48
     BN_Prev_Main AT ROW 20.76 COL 53.6
     BN_Next_Main AT ROW 20.76 COL 59.2
     BN_Last_Main AT ROW 20.76 COL 64.8
     B_HELP_MAIN AT ROW 20.76 COL 71.6 HELP
          "Help"
     LC_GenCondNote AT ROW 3.81 COL 43.8 COLON-ALIGNED NO-LABEL
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     LC_DetailsHdr AT ROW 13.81 COL 2 NO-LABEL
     RECT-71 AT ROW 1.38 COL 2
     " Reference" VIEW-AS TEXT
          SIZE 11.4 BY .62 AT ROW 1.05 COL 27.6
          FONT 4
     RECT-1 AT ROW 20.48 COL 2
     "Notes:" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 10.29 COL 2
     RECT-70 AT ROW 1.38 COL 26.4
     " Component" VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 1.05 COL 3.2
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124.8 BY 22.43
         FONT 8
         TITLE "Policy Component Record":L.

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
         AT COL 31.2 ROW 3.05
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 100.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 106.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 112 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 117.6 HELP
          "Exit this Process"
     CB_Choice AT ROW 3.29 COL 8.2 COLON-ALIGNED HELP
          "Select What to Show"
     MAIN-BRW AT ROW 4.57 COL 2 HELP
          "Select Component"
     GENCOND.GCondNotes AT ROW 8.29 COL 54.4 HELP
          "Notes about Selected Policy Component" NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 70 BY 4.67 TOOLTIP "Component Notes"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     LL_EnglishDetails AT ROW 13.1 COL 71.2 HELP
          "Details Exist?"
     LL_FrenchDetails AT ROW 13.1 COL 89.2 HELP
          "Details Exist?"
     LL_ArabicDetails AT ROW 13.1 COL 107.6 HELP
          "Details Exist?"
     PROD-BRW2 AT ROW 14.19 COL 54.4 HELP
          "Products using/used Selected Component"
     PROD-BRW AT ROW 14.19 COL 54.4 HELP
          "Products using/used Selected Component"
     GENCOND.PhysicalAttachement AT ROW 21.1 COL 9.8
          VIEW-AS TOGGLE-BOX
          SIZE 23.4 BY .62
          FGCOLOR 4 FONT 4
     GENCOND.EngName AT ROW 22.24 COL 7.8 COLON-ALIGNED
          LABEL "Name" FORMAT "X(200)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 115.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GENCOND.CreationDate AT ROW 4.57 COL 67.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     GENCOND.SupplierName AT ROW 5.29 COL 67.8 COLON-ALIGNED FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 54.6 BY .62
          FGCOLOR 1 FONT 4
     GENCOND.LastPrint AT ROW 6 COL 106.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     GENCOND.LastQty AT ROW 6.71 COL 106.2 COLON-ALIGNED FORMAT " >>>,>>>"
           VIEW-AS TEXT 
          SIZE 16.2 BY .62
          FGCOLOR 1 
     GENCOND.NextOrder AT ROW 7.43 COL 106.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     ORDER-FILL AT ROW 20.29 COL 7.8 COLON-ALIGNED
     LC_GenCondNote1 AT ROW 21.52 COL 41.6 COLON-ALIGNED NO-LABEL
     "Has Details in:" VIEW-AS TEXT
          SIZE 15.2 BY .62 AT ROW 13.1 COL 54.6
     "Notes:" VIEW-AS TEXT
          SIZE 7.4 BY .71 AT ROW 7.48 COL 54.4
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124.8 BY 22.48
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
         TITLE              = "Policy Components Management"
         COLUMN             = 17.2
         ROW                = 2.05
         HEIGHT             = 22.48
         WIDTH              = 124.8
         MAX-HEIGHT         = 22.48
         MAX-WIDTH          = 124.8
         VIRTUAL-HEIGHT     = 22.48
         VIRTUAL-WIDTH      = 124.8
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
/* BROWSE-TAB MAIN-BRW CB_Choice MAIN-FRAME */
/* BROWSE-TAB PROD-BRW2 LL_ArabicDetails MAIN-FRAME */
/* BROWSE-TAB PROD-BRW PROD-BRW2 MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GENCOND-MAIN".

/* SETTINGS FOR FILL-IN GENCOND.CreationDate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GENCOND.EngName IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR EDITOR GENCOND.GCondNotes IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
ASSIGN 
       GENCOND.GCondNotes:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       GENCOND.GCondNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN GENCOND.LastPrint IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GENCOND.LastQty IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN LC_GenCondNote1 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GENCOND.NextOrder IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX GENCOND.PhysicalAttachement IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN GENCOND.SupplierName IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN GENCOND.ArbName IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR BUTTON Bn_AppendText IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_AppendText:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_LoadUserText IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_LoadUserText:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_SaveText IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SaveText:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_SpellCheck IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SpellCheck:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GENCOND-FORM".

/* SETTINGS FOR FILL-IN GENCOND.CreationDate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GENCOND.EngName IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN GENCOND.FrnName IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR EDITOR GENCOND.GCondNotes IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN GENCOND.GCondRef IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN GENCOND.LastPrint IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GENCOND.LastQty IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       LC_Details:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN LC_DetailsHdr IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_GenCondNote IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GENCOND.NextOrder IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX GENCOND.PhysicalAttachement IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-71 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GENCOND.SupplierName IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GENCOND"
     _Options          = "NO-LOCK"
     _Where[1]         = "GENCOND.RecType = LC_FromType"
     _FldNameList[1]   > ims.GENCOND.GCondRef
"GENCOND.GCondRef" ? "X(34)" "character" ? 1 ? ? ? ? no ?
     _FldNameList[2]   = ims.GENCOND.NextOrder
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW
/* Query rebuild information for BROWSE PROD-BRW
     _TblList          = "ims.PRODCOND,ims.PRODUCT OF ims.PRODCOND"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODCOND.GCondRef = GENCOND.GCondRef"
     _FldNameList[1]   > ims.PRODCOND.Product
"PRODCOND.Product" ? "X(7)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Insurance Product" "X(46)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.PRODCOND.EffectDate
"PRODCOND.EffectDate" "  Effective" ? "date" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW2
/* Query rebuild information for BROWSE PROD-BRW2
     _TblList          = "ims.PRODSPCL,ims.PRODUCT OF ims.PRODSPCL"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODSPCL.RecType = GENCOND.RecType
 AND PRODSPCL.GCondRef = GENCOND.GCondRef"
     _FldNameList[1]   > ims.PRODSPCL.Product
"PRODSPCL.Product" "Product" "X(7)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Product Name" "X(56)" "character" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE PROD-BRW2 */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON CTRL-C OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Policy Component Record */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Bn_AppendText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AppendText MAIN-WIN
ON CHOOSE OF Bn_AppendText IN FRAME MAIN-UPDATE-FRAME /* Append File... */
DO:
   RUN LoadFile("A").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LoadUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LoadUserText MAIN-WIN
ON CHOOSE OF Bn_LoadUserText IN FRAME MAIN-UPDATE-FRAME /* Load File... */
DO:
   RUN LoadFile("L").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SaveText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SaveText MAIN-WIN
ON CHOOSE OF Bn_SaveText IN FRAME MAIN-UPDATE-FRAME /* Save Details to file... */
DO:
   IF TRIM(LC_Details:SCREEN-VALUE) = "" THEN DO:
      MESSAGE "There is Nothing to Save!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN SaveFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SpellCheck
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SpellCheck MAIN-WIN
ON CHOOSE OF Bn_SpellCheck IN FRAME MAIN-UPDATE-FRAME /* Spell Check */
DO:
   IF LC_Details = "" THEN DO:
      MESSAGE "No Error is Found since there's Nothing to Check!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   RUN lib\SpellChk.p (LC_Details:Handle).
   ASSIGN LC_Details.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   RUN SetFrame.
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
   IF LC_Choice <> "A" THEN DO:
      RUN reports\R-PolComp.p (LC_Choice).
   END.
   ELSE DO:
      MESSAGE "Please Select One Component Type anf Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Choice MAIN-WIN
ON VALUE-CHANGED OF CB_Choice IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN {&SELF-NAME}.
   ASSIGN LC_Choice = STRING(INTEGER(SUBSTR(CB_Choice,1,1)) - 1,"9")
          LC_FromType = LC_Choice
          LC_ToType   = LC_Choice.
   RUN Open_Query.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      GET FIRST MAIN-BRW.
      REPOSITION MAIN-BRW TO RECID RECID({&MAIN-TABLE}).
      APPLY "ENTRY" TO MAIN-BRW.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      HIDE GENCOND.EngName   GENCOND.CreationDate GENCOND.SupplierName
           GENCOND.LastPrint GENCOND.LastQty      GENCOND.GCondNotes 
           GENCOND.NextOrder PROD-BRW             PROD-BRW2
        IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GENCOND.EngName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GENCOND.EngName MAIN-WIN
ON ENTRY OF GENCOND.EngName IN FRAME MAIN-UPDATE-FRAME /* English */
DO:
   GENCOND.GCondNotes:READ-ONLY = no.
   IF GENCOND.RecType:SCREEN-VALUE = "0" THEN DO:
      /* 
      DISABLE LC_Lang LC_Details Bn_AppendText Bn_LoadUserText Bn_SaveText
         WITH FRAME MAIN-UPDATE-FRAME.
      ASSIGN LC_Details:SCREEN-VALUE = "".
      */
      ASSIGN LC_DetailsHdr = "Particular Conditions Text in:".
   END.
   ELSE DO:
      ASSIGN LC_DetailsHdr = "Component Details to Print in:".
   END.
   DO:
      DISPLAY LC_DetailsHdr WITH FRAME MAIN-UPDATE-FRAME.
      ASSIGN LC_Details:READ-ONLY = no
             Bn_AppendText:VISIBLE = yes
             Bn_LoadUserText:VISIBLE = yes
             Bn_SpellCheck:VISIBLE = yes
             Bn_SaveText:VISIBLE = yes.
      ENABLE LC_Lang LC_Details Bn_SpellCheck Bn_AppendText Bn_LoadUserText Bn_SaveText
        WITH FRAME MAIN-UPDATE-FRAME.
      APPLY "VALUE-CHANGED" TO LC_Lang.
      APPLY "VALUE-CHANGED" TO GENCOND.PhysicalAttachement.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GENCOND.EngName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GENCOND.EngName MAIN-WIN
ON LEAVE OF GENCOND.EngName IN FRAME MAIN-FRAME /* Name */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GENCOND.GCondRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GENCOND.GCondRef MAIN-WIN
ON LEAVE OF GENCOND.GCondRef IN FRAME MAIN-UPDATE-FRAME /* Refererence */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.RecType = GENCOND.RecType:SCREEN-VALUE ~
                          AND MAIN-BUFFER.GCondRef = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   {incl\NotEmpty.i}   
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Details MAIN-WIN
ON LEAVE OF LC_Details IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action <> "View" THEN DO:
      ASSIGN LC_Details.
      CASE LC_Lang:
           WHEN "0" THEN ASSIGN GENCOND.EngDetails = LC_Details.
           WHEN "1" THEN ASSIGN GENCOND.FrnDetails = LC_Details.
           WHEN "2" THEN ASSIGN GENCOND.ArbDetails = LC_Details.
      END CASE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Lang
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Lang MAIN-WIN
ON VALUE-CHANGED OF LC_Lang IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_Lang.
   CASE LC_Lang:
        WHEN "0" THEN ASSIGN LC_Details = GENCOND.EngDetails
                             LC_Details:TOOLTIP = "English Details".
        WHEN "1" THEN ASSIGN LC_Details = GENCOND.FrnDetails
                             LC_Details:TOOLTIP = "French Details".
        WHEN "2" THEN ASSIGN LC_Details = GENCOND.ArbDetails
                             LC_Details:TOOLTIP = "Arabic Details".
   END CASE.
   DISPLAY LC_Details
      WITH FRAME MAIN-UPDATE-FRAME.
   ENABLE LC_Details WITH FRAME MAIN-UPDATE-FRAME.
   ASSIGN LC_Details:READ-ONLY = (LC_Action = "View").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_ArabicDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ArabicDetails MAIN-WIN
ON VALUE-CHANGED OF LL_ArabicDetails IN FRAME MAIN-FRAME /* Arabic */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_EnglishDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_EnglishDetails MAIN-WIN
ON VALUE-CHANGED OF LL_EnglishDetails IN FRAME MAIN-FRAME /* English */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FrenchDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FrenchDetails MAIN-WIN
ON VALUE-CHANGED OF LL_FrenchDetails IN FRAME MAIN-FRAME /* French */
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
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     RUN DELETE_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
     RUN ADD_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ENABLE GENCOND.EngName WITH FRAME MAIN-FRAME.
      IF GENCOND.RecType = "0" THEN DO:
         HIDE PROD-BRW2 LL_ArabicDetails LL_EnglishDetails LL_FrenchDetails
           IN FRAME MAIN-FRAME.
         ASSIGN PROD-BRW:NUM-LOCKED-COLUMNS = 1.
         OPEN QUERY PROD-BRW
                FOR EACH PRODCOND
                         WHERE PRODCOND.GCondRef = {&MAIN-KEY1} NO-LOCK,
                    EACH PRODUCT OF PRODCOND NO-LOCK.
         GET FIRST PROD-BRW.
         DISPLAY PROD-BRW
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE PROD-BRW IN FRAME MAIN-FRAME.
         ASSIGN PROD-BRW2:NUM-LOCKED-COLUMNS = 1
                LL_EnglishDetails = (GENCOND.EngDetails <> "")
                LL_FrenchDetails  = (GENCOND.FrnDetails <> "")
                LL_ArabicDetails  = (GENCOND.ArbDetails <> "").
         OPEN QUERY PROD-BRW2
                FOR EACH PRODSPCL WHERE PRODSPCL.RecType = GENCOND.RecType
                                    AND PRODSPCL.GCondRef = GENCOND.GCondRef NO-LOCK,
                    EACH PRODUCT OF PRODSPCL NO-LOCK.
         GET FIRST PROD-BRW2.
         DISPLAY PROD-BRW2 LL_ArabicDetails LL_EnglishDetails LL_FrenchDetails
            WITH FRAME MAIN-FRAME.
      END. 
   END.
   ELSE DO:
      HIDE GENCOND.EngName IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GENCOND.PhysicalAttachement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GENCOND.PhysicalAttachement MAIN-WIN
ON VALUE-CHANGED OF GENCOND.PhysicalAttachement IN FRAME MAIN-FRAME /* Physical Attachment */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GENCOND.PhysicalAttachement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GENCOND.PhysicalAttachement MAIN-WIN
ON VALUE-CHANGED OF GENCOND.PhysicalAttachement IN FRAME MAIN-UPDATE-FRAME /* Physical Attachment */
DO:
   ASSIGN {&SELF-NAME}
          LC_GenCondNote = "".
   IF NOT {&SELF-NAME} THEN DO:
      ASSIGN LC_GenCondNote = (IF GENCOND.RecType:SCREEN-VALUE = "0"
                                  THEN "ATTENTION! No Reference will be made to General Conditions."
                                  ELSE "")
             GENCOND.SupplierName = ""
             GENCOND.LastPrint    = ?
             GENCOND.LastQty      = 0
             GENCOND.NextOrder    = ?.
      DISPLAY GENCOND.SupplierName GENCOND.LastPrint GENCOND.LastQty GENCOND.NextOrder
              LC_GenCondNote
         WITH FRAME MAIN-UPDATE-FRAME.
      DISABLE GENCOND.SupplierName GENCOND.LastPrint GENCOND.LastQty GENCOND.NextOrder
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ENABLE  GENCOND.SupplierName GENCOND.LastPrint GENCOND.LastQty GENCOND.NextOrder
         WITH FRAME MAIN-UPDATE-FRAME.
      DISPLAY LC_GenCondNote
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-WIN
ON ENTRY OF PROD-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN B_Add:SENSITIVE = no
         B_Delete:SENSITIVE = no
         B_Edit:SENSITIVE = no
         B_Open:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-WIN
ON VALUE-CHANGED OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_WORK = PRODUCT.Product.
   OPEN QUERY COVER-BRW
        FOR EACH PRODTMPL
                 WHERE PRODTMPL.Product = LC_WORK NO-LOCK,
            EACH COVERAGE OF PRODTMPL NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW2
&Scoped-define SELF-NAME PROD-BRW2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW2 MAIN-WIN
ON ENTRY OF PROD-BRW2 IN FRAME MAIN-FRAME
DO:
  ASSIGN B_Add:SENSITIVE = no
         B_Delete:SENSITIVE = no
         B_Edit:SENSITIVE = no
         B_Open:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW2 MAIN-WIN
ON VALUE-CHANGED OF PROD-BRW2 IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_WORK = PRODUCT.Product.
   OPEN QUERY COVER-BRW
        FOR EACH PRODTMPL
                 WHERE PRODTMPL.Product = LC_WORK NO-LOCK,
            EACH COVERAGE OF PRODTMPL NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GENCOND.RecType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GENCOND.RecType MAIN-WIN
ON VALUE-CHANGED OF GENCOND.RecType IN FRAME MAIN-UPDATE-FRAME /* Record type */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "0" THEN DO:
      ASSIGN LC_Lang:SENSITIVE = no
             LC_Details:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN LC_Lang:SENSITIVE = yes
             LC_Details:SENSITIVE = yes
             LC_Details:READ-ONLY = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_FilesLoc).
ASSIGN LC_FilesLoc = LC_FilesLoc + "\Insur\UserText\"
       LC_Choice = "0"
       LC_FromType = "0"
       LC_ToType   = "0".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\GenCond.msc}                     /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY CB_Choice LL_EnglishDetails LL_FrenchDetails LL_ArabicDetails 
          ORDER-FILL LC_GenCondNote1 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GENCOND THEN 
    DISPLAY GENCOND.GCondNotes GENCOND.PhysicalAttachement GENCOND.EngName 
          GENCOND.CreationDate GENCOND.SupplierName GENCOND.LastPrint 
          GENCOND.LastQty GENCOND.NextOrder 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         CB_Choice MAIN-BRW GENCOND.GCondNotes LL_EnglishDetails 
         LL_FrenchDetails LL_ArabicDetails PROD-BRW2 PROD-BRW 
         GENCOND.PhysicalAttachement 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Lang LC_Details LC_GenCondNote LC_DetailsHdr 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GENCOND THEN 
    DISPLAY GENCOND.RecType GENCOND.GCondRef GENCOND.PhysicalAttachement 
          GENCOND.EngName GENCOND.FrnName GENCOND.ArbName GENCOND.CreationDate 
          GENCOND.SupplierName GENCOND.LastPrint GENCOND.LastQty 
          GENCOND.NextOrder GENCOND.GCondNotes 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE GENCOND.RecType GENCOND.GCondRef GENCOND.PhysicalAttachement 
         GENCOND.EngName GENCOND.FrnName GENCOND.ArbName GENCOND.CreationDate 
         GENCOND.SupplierName GENCOND.LastPrint GENCOND.LastQty 
         GENCOND.NextOrder GENCOND.GCondNotes LC_Lang LC_Details B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile MAIN-WIN 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PL_Action AS CHAR NO-UNDO.
DEF VAR LC_Contents AS CHAR NO-UNDO.
DO WITH FRAME MAIN-UPDATE-FRAME:
   LC_Work = "".
   RUN help\UtfFile.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      IF PL_Action = "A" THEN
         LC_Contents = LC_Details:SCREEN-VALUE + chr(10).
      ELSE 
         LC_Contents = "".
      ASSIGN LC_Work = ENTRY(1,LC_Work)
             LL_Work = LC_Details:READ-FILE(LC_Work)
             LC_Details
             LC_Details = LC_Contents + LC_Details.
      DISPLAY LC_Details WITH FRAME MAIN-UPDATE-FRAME.
      APPLY "ENTRY" TO LC_Details.
   END.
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\gencond.oqr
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFile MAIN-WIN 
PROCEDURE SaveFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR DirName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN DirName  = LC_FilesLoc
          FileName = "".
   
   DO WHILE True:
      SYSTEM-DIALOG GET-FILE FileName
                    TITLE   "Save Note as User Text File"
                    FILTERS "User Text Files"  "*.UTF"
                    DEFAULT-EXTENSION "prn"
                    INITIAL-DIR DirName
                    RETURN-TO-START-DIR
                    ASK-OVERWRITE
                    SAVE-AS
                    UPDATE OK_Pressed
                 IN WINDOW MAIN-WIN.
      IF OK_Pressed THEN DO:
         IF FileName BEGINS LC_FilesLoc THEN DO:
            LL_Work = LC_Details:SAVE-FILE(FileName).
            IF NOT LL_Work THEN DO:
               MESSAGE "File Could Not be Saved Due to an Error" SKIP
                       "Returned from the Operating System!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            MESSAGE "Text was Saved on File:" FileName SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
             LEAVE.
         END.
         MESSAGE "User-Defined Text must be Saved under the" SKIP
                 LC_FilesLoc "Directory Structure Only!" SKIP(1)
                 "Text was Not Saved - Please Retry." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         NEXT.
      END.
      MESSAGE "File was NOT SAVED - Operation Aborted!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF LC_Action = "View" THEN DO:
      ASSIGN GENCOND.GCondNotes:READ-ONLY = yes
             GENCOND.GCondNotes:SENSITIVE = yes
             LC_GenCondNote = (IF GENCOND.RecType:SCREEN-VALUE = "0" AND
                                  NOT GENCOND.PhysicalAttachement
                                  THEN "ATTENTION! No Reference will be made to General Conditions."
                                  ELSE "").
      IF GENCOND.RecType <> "X" THEN DO:
         ASSIGN LC_Details:READ-ONLY = yes.
         ENABLE LC_Lang LC_Details WITH FRAME MAIN-UPDATE-FRAME.
         APPLY "VALUE-CHANGED" TO LC_Lang.
      END.
      ELSE DO:
         DISABLE LC_Lang LC_Details WITH FRAME MAIN-UPDATE-FRAME.
         ASSIGN LC_Details:SCREEN-VALUE = "".
      END.
   END.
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


