&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\ProdCond.w
      PURPOSE:  Product General Conditions
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  Oct. 7, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           PRODCOND
&SCOPED-DEFINE MAIN-TABLE       PRODCOND
&SCOPED-DEFINE MAIN-KEY         PRODCOND.EffectDate
&SCOPED-DEFINE MAIN-KEY1        PRODCOND.GCondRef
&SCOPED-DEFINE MAIN-LOG         PRODCOND.Product + "-" + string(PRODCOND.EffectDate, "99/99/9999")
&SCOPED-DEFINE MAIN-WHERE       WHERE PRODCOND.Product = LC_Product NO-LOCK, EACH GENCOND WHERE GENCOND.RecType = "0" ~
 AND PRODCOND.GCondRef = GENCOND.GCondRef 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     {&MAIN-KEY} LC_PRODUCT LC_ProdDesc LC_CondName
&SCOPED-DEFINE MKL              {&MAIN-KEY} {&MAIN-KEY1}
&SCOPED-DEFINE M-DEL-MSG        "Gen.Conditions: " + PRODCOND.GCondRef SKIP(1) ~
            "WARNING - This might take some time to do." SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no {&MAIN-KEY1}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PRODCOND.GCondRef

&SCOPED-DEFINE CAPS-LIST        PRODCOND.GCondRef
&SCOPED-DEFINE MANDATORY-LIST   GCondRef

{incl\TM-Init.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER ENTITY-RECID AS RECID.
DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
{incl\UIBisRUN.i}
DEF VAR ENTITY-RECID AS RECID NO-UNDO.
FIND PRODUCT WHERE PRODUCT.Product = "MAR" NO-LOCK NO-ERROR.
IF AVAILABLE PRODUCT THEN ENTITY-RECID = RECID(PRODUCT).
                     ELSE ENTITY-RECID = ?.
&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LD_Date       AS DATE NO-UNDO.
DEF VAR LD_MostRecent AS DATE NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODCOND GENCOND

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODCOND.EffectDate ~
PRODCOND.GCondRef GENCOND.EngName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODCOND ~
      WHERE PRODCOND.Product = LC_Product NO-LOCK, ~
      EACH GENCOND WHERE GENCOND.RecType = "0"  ~
  AND GENCOND.GCondRef = PRODCOND.GCondRef NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODCOND GENCOND
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODCOND


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PRODCOND.PrintSAR PRODCOND.GCondNotes ~
GENCOND.GCondNotes 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}PrintSAR ~{&FP2}PrintSAR ~{&FP3}~
 ~{&FP1}GCondNotes ~{&FP2}GCondNotes ~{&FP3}
&Scoped-define ENABLED-TABLES PRODCOND GENCOND
&Scoped-define FIRST-ENABLED-TABLE PRODCOND
&Scoped-define SECOND-ENABLED-TABLE GENCOND
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS PRODCOND.PrintSAR PRODCOND.GCondNotes ~
GENCOND.GCondNotes 
&Scoped-Define DISPLAYED-OBJECTS LC_Product-1 LC_ProdDes1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 PRODCOND.PrintSAR PRODCOND.GCondNotes ~
GENCOND.GCondNotes 
&Scoped-define List-2 PRODCOND.PrintSAR PRODCOND.GCondNotes 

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

DEFINE VARIABLE LC_ProdDes1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 72 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-1 AS CHARACTER FORMAT "X(5)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 41.2 BY 1.38
     BGCOLOR 15 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.2 BY 1.86.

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

DEFINE VARIABLE LC_CondName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Name" 
     VIEW-AS FILL-IN 
     SIZE 107.2 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Directory AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product Documents Directory" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 86.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 80 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(5)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 69.8 BY 1.86.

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
      PRODCOND, 
      GENCOND SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODCOND.EffectDate COLUMN-LABEL "Effective Date" COLUMN-FGCOLOR 4
      PRODCOND.GCondRef
      GENCOND.EngName COLUMN-LABEL "English Description" FORMAT "X(55)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 96.4 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_Product AT ROW 1.14 COL 12.8 COLON-ALIGNED
     LC_ProdDesc AT ROW 1.14 COL 27.2 COLON-ALIGNED NO-LABEL
     PRODCOND.EffectDate AT ROW 2.48 COL 12.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     PRODCOND.GCondRef AT ROW 3.71 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 36.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     PRODCOND.PrintSAR AT ROW 3.91 COL 81.8
          VIEW-AS TOGGLE-BOX
          SIZE 27.4 BY .86 TOOLTIP "Do we Print Sum at Risk on Policy?"
          FGCOLOR 1 FONT 23
     LC_CondName AT ROW 4.86 COL 12.8 COLON-ALIGNED
     PRODCOND.GCondNotes AT ROW 6 COL 14.8 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 400 SCROLLBAR-VERTICAL
          SIZE 107.2 BY 4.81 TOOLTIP "Notes about General Conditions"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_Directory AT ROW 11.19 COL 33.8 COLON-ALIGNED
     B_OK_MAIN AT ROW 19.52 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.52 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.52 COL 41.6
     BN_Prev_Main AT ROW 19.52 COL 47.2
     BN_Next_Main AT ROW 19.52 COL 52.8
     BN_Last_Main AT ROW 19.52 COL 58.4
     B_HELP_MAIN AT ROW 19.52 COL 65.2 HELP
          "Help"
     "Notes:" VIEW-AS TEXT
          SIZE 7.6 BY .71 AT ROW 6 COL 7.2
     RECT-8 AT ROW 19.24 COL 2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.6 BY 21.24
         FONT 8
         TITLE "Product General Conditions Record":L.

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
         AT COL 25.8 ROW 3.67
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 14.4 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 98.6 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 104.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 109.8 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 115.4 HELP
          "Exit this Process"
     LC_Product-1 AT ROW 3.33 COL 12.6 COLON-ALIGNED
     LC_ProdDes1 AT ROW 3.33 COL 25.2 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 4.57 COL 2.6 HELP
          "Select General Conditions Record"
     PRODCOND.PrintSAR AT ROW 10.71 COL 101.2
          VIEW-AS TOGGLE-BOX
          SIZE 20.4 BY .86
          FGCOLOR 4 FONT 4
     PRODCOND.GCondNotes AT ROW 11.76 COL 22.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 99.2 BY 5.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ORDER-FILL AT ROW 12.57 COL 2.6 NO-LABEL
     GENCOND.GCondNotes AT ROW 17 COL 22.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 99.2 BY 5.1
          BGCOLOR 15 FGCOLOR 9 FONT 4
     TOOLBAR-RECT AT ROW 1.14 COL 2
     RECT-24 AT ROW 1.38 COL 41.2
     " General Conditions History" VIEW-AS TEXT
          SIZE 38 BY 1 AT ROW 1.57 COL 42.8
          BGCOLOR 15 FGCOLOR 9 FONT 23
     "Product Notes:" VIEW-AS TEXT
          SIZE 16.2 BY .71 AT ROW 11.76 COL 6.2
     "General" VIEW-AS TEXT
          SIZE 9 BY .71 AT ROW 16.33 COL 2.6
     "Conditions Notes:" VIEW-AS TEXT
          SIZE 19.8 BY .67 AT ROW 17 COL 2.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.6 BY 21.24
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
         TITLE              = "Product General Conditions History"
         COLUMN             = 14.4
         ROW                = 3.1
         HEIGHT             = 21.24
         WIDTH              = 122.6
         MAX-HEIGHT         = 21.24
         MAX-WIDTH          = 122.6
         VIRTUAL-HEIGHT     = 21.24
         VIRTUAL-WIDTH      = 122.6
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
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_ProdDes1 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODCOND-MAIN".

/* SETTINGS FOR EDITOR PRODCOND.GCondNotes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       PRODCOND.GCondNotes:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       PRODCOND.GCondNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR EDITOR GENCOND.GCondNotes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       GENCOND.GCondNotes:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       GENCOND.GCondNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdDes1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX PRODCOND.PrintSAR IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME MAIN-FRAME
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
                "PRODCOND-FORM".

/* SETTINGS FOR EDITOR PRODCOND.GCondNotes IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODCOND.GCondNotes:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN PRODCOND.GCondRef IN FRAME MAIN-UPDATE-FRAME
   EXP-FORMAT                                                           */
ASSIGN 
       PRODCOND.GCondRef:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_CondName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Directory IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Directory:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PRODCOND.PrintSAR IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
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
     _TblList          = "ims.PRODCOND,ims.GENCOND WHERE ims.PRODCOND ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODCOND.Product = LC_Product"
     _JoinCode[2]      = "GENCOND.RecType = ""0"" 
  AND GENCOND.GCondRef = PRODCOND.GCondRef"
     _FldNameList[1]   > ims.PRODCOND.EffectDate
"PRODCOND.EffectDate" "Effective Date" ? "date" ? 4 ? ? ? ? no ?
     _FldNameList[2]   = ims.PRODCOND.GCondRef
     _FldNameList[3]   > ims.GENCOND.EngName
"GENCOND.EngName" "English Description" "X(55)" "character" ? ? 4 ? ? ? no ?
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Product General Conditions Record */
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
&Scoped-define SELF-NAME PRODCOND.EffectDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCOND.EffectDate MAIN-WIN
ON LEAVE OF PRODCOND.EffectDate IN FRAME MAIN-UPDATE-FRAME /* Effective */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Product = LC_Product ~
                         AND MAIN-BUFFER.EffectDate = DATE({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}
  &UNDEFINE MAIN-UNIQUE
   ASSIGN LD_Date = DATE({&SELF-NAME}:SCREEN-VALUE).
   IF LD_Date = ? THEN RETURN NO-APPLY.
   IF LD_Date <= LD_MostRecent THEN DO:
      MESSAGE "Invalid Effective Date!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODCOND.GCondRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCOND.GCondRef MAIN-WIN
ON HELP OF PRODCOND.GCondRef IN FRAME MAIN-UPDATE-FRAME /* Reference */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_CondName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE NO-ASSIGN    yes
  {incl\FldHelp.i "help\GenCond.w(True,'0', INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE NO-ASSIGN
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCOND.GCondRef MAIN-WIN
ON LEAVE OF PRODCOND.GCondRef IN FRAME MAIN-UPDATE-FRAME /* Reference */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_CondName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  ASSIGN LC_WORK = {&SELF-NAME}:SCREEN-VALUE.
  {incl\IFHelpGo.i}
  FIND GENCOND WHERE GENCOND.RecType = "0"
                 AND GENCOND.GCondRef = LC_WORK NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GENCOND THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_CondName:SCREEN-VALUE = GENCOND.EngName.
  FIND MAIN-BUFFER WHERE MAIN-BUFFER.GCondRef = LC_Work 
                     AND MAIN-BUFFER.Product  = LC_Product NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER THEN DO:
     MESSAGE "Record already exists with a different" SKIP
             "Effective Date - a Reference cannot be" SKIP
             "more than once."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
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
      ASSIGN B_Delete:SENSITIVE = (PRODCOND.EffectDate = LD_MostRecent).
   END.
   ELSE
      ASSIGN PRODCOND.GCondNotes:SCREEN-VALUE = ""
             GENCOND.GCondNotes:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODCOND.PrintSAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCOND.PrintSAR MAIN-WIN
ON VALUE-CHANGED OF PRODCOND.PrintSAR IN FRAME MAIN-FRAME /* Print Sum at Risk */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND PRODUCT WHERE RECID(PRODUCT) = ENTITY-RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_Directory).
ASSIGN LC_Directory = LC_Directory + "\Insur\" + GC_CoDir + "\Worddoc\"
       LC_PRODUCT   = PRODUCT.Product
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

{insur\ProdCond.msc}                     /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckFile MAIN-WIN 
PROCEDURE CheckFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER Pc_FileName AS CHAR NO-UNDO.
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF PC_FileName = "" THEN RETURN "".
   IF INDEX(PC_FileName, ".") = 0 THEN DO:
      MESSAGE "File Name:" PC_FileName "is missing the Extension!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_Work = TRIM(PC_FileName)
          LI_Work = LENGTH(LC_Work)
          LC_Work = SUBSTR(LC_Work, (LI_Work - 2)).
   IF LOOKUP(LC_Work, "doc,xls") = 0 THEN DO:
      MESSAGE "File Name:" PC_FileName "has an Invalid Extension!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.   
   ASSIGN LC_Work = LC_Directory + PC_FileName.
   IF SEARCH(LC_Work) = ? THEN DO:
      MESSAGE "Document File:" PC_FileName "was Not Found in" SKIP
              "Directory:" LC_Directory
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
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
  DISPLAY LC_Product-1 LC_ProdDes1 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE GENCOND THEN 
    DISPLAY GENCOND.GCondNotes 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODCOND THEN 
    DISPLAY PRODCOND.PrintSAR PRODCOND.GCondNotes 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW PRODCOND.PrintSAR PRODCOND.GCondNotes GENCOND.GCondNotes 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Product LC_ProdDesc LC_CondName 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE PRODCOND THEN 
    DISPLAY PRODCOND.EffectDate PRODCOND.GCondRef PRODCOND.PrintSAR 
          PRODCOND.GCondNotes 
      WITH FRAME MAIN-UPDATE-FRAME.
  ENABLE PRODCOND.EffectDate PRODCOND.GCondRef PRODCOND.PrintSAR 
         PRODCOND.GCondNotes B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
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


