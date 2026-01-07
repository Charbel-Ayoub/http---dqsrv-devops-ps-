&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\gl\anlfor.w
      PURPOSE:  Analytical Formula
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           ANLFOR

&SCOPED-DEFINE MAIN-TABLE       ANLFOR
&SCOPED-DEFINE MAIN-KEY         ANLFOR.Formula_ID
&SCOPED-DEFINE MAIN-LOG         ANLFOR.Formula_ID
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE BUTTONS-2        Btn_Deselect Btn_Deselect-All Btn_Select Btn_Select-All
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-MSG            "Formula: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          ANLFOR.Formula_Desc

&SCOPED-DEFINE MAIN-DISPLAY     SEL-Units SEL_Selected
&SCOPED-DEFINE MAIN-VALIDATE    acc\gl\Anlfor.VLD
&SCOPED-DEFINE CAPS-LIST        ANLFOR.Formula_ID
&SCOPED-DEFINE RETURN-LIST      ANLFOR.Permanent

/* &SCOPED-DEFINE MAIN-DISPLAY     */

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
       LC_ORDLST_MAIN        = ",1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR List-AllUnits     AS CHAR INIT "" NO-UNDO.
DEF VAR List-SelUnits     AS CHAR INIT "" NO-UNDO.

FOR EACH UNITS NO-LOCK:
    IF UNITS.Unit_Type = yes THEN
       Assign List-AllUnits = List-AllUnits + "," + 
                              UNITS.Unit_ID + " " + UNITS.Unit_Name.
END.
List-AllUnits = substr(List-AllUnits,2).

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ANLFOR

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ANLFOR.Formula_ID 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ANLFOR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ANLFOR
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ANLFOR


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-4 TOOLBAR-RECT B_Open B_Add B_Edit ~
B_Delete B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW SEL-Display 
&Scoped-Define DISPLAYED-FIELDS ANLFOR.Permanent ANLFOR.Formula_Desc 
&Scoped-Define DISPLAYED-OBJECTS SEL-Display 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ANLFOR.Permanent ANLFOR.Formula_Desc ORDER-FILL 
&Scoped-define List-2 ANLFOR.Formula_Desc ANLFOR.Permanent SEL-Units ~
SEL_Selected 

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

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 4 BY 1.24
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.4 BY 15.81.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.4 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE SEL-Display AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 91.2 BY 15.14
     FGCOLOR 4 FONT 8 NO-UNDO.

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

DEFINE BUTTON Btn_Deselect 
     LABEL "< Remove":L 
     SIZE 20.4 BY 1.24.

DEFINE BUTTON Btn_Deselect-All 
     LABEL "<< Remove All":L 
     SIZE 20.4 BY 1.24.

DEFINE BUTTON Btn_Select 
     LABEL "Include >":L 
     SIZE 20.4 BY 1.24.

DEFINE BUTTON Btn_Select-All 
     LABEL "Include All >>":L 
     SIZE 20.4 BY 1.24.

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

DEFINE VARIABLE Total_Pct AS INTEGER FORMAT "zz9%":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 13.8 BY 1.48
     FGCOLOR 4 FONT 26.

DEFINE VARIABLE Unit_Pct AS INTEGER FORMAT "zz9%":U INITIAL 0 
     LABEL "Unit pct" 
     VIEW-AS FILL-IN 
     SIZE 9 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.2 BY 1.95.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.2 BY 1.95.

DEFINE VARIABLE SEL-Units AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 44.2 BY 12.14
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE SEL_Selected AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 50.6 BY 12.14
     FGCOLOR 1 FONT 8 NO-UNDO.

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
      ANLFOR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ANLFOR.Formula_ID COLUMN-LABEL "Name"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 19.8 BY 15
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     ANLFOR.Formula_ID AT ROW 1.24 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Formula Name"
          VIEW-AS FILL-IN 
          SIZE 22.6 BY 1.24
          FGCOLOR 4 FONT 9
     ANLFOR.Formula_Desc AT ROW 2.76 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 75.8 BY 1.05
          FGCOLOR 1 
     ANLFOR.Permanent AT ROW 2.86 COL 101.8
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY 1
          FGCOLOR 1 
     SEL-Units AT ROW 5 COL 2.6 HELP
          "Press [ Enter ] or button [ Include] to Select this Unit" NO-LABEL
     SEL_Selected AT ROW 5 COL 69 HELP
          "Press [ Enter ] or button [ Remove ] to Remove this Unit" NO-LABEL
     Btn_Select AT ROW 7.76 COL 47.4 HELP
          "Move Selected Unit"
     Btn_Select-All AT ROW 9.14 COL 47.4 HELP
          "Move All Units"
     Btn_Deselect AT ROW 12.05 COL 47.4 HELP
          "Delete Selected Unit"
     Btn_Deselect-All AT ROW 13.52 COL 47.4 HELP
          "Delete All Selected Units"
     B_OK_MAIN AT ROW 17.86 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.86 COL 19.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.86 COL 43.6
     BN_Prev_Main AT ROW 17.86 COL 49.2
     BN_Next_Main AT ROW 17.86 COL 54.8
     BN_Last_Main AT ROW 17.86 COL 60.4
     B_HELP_MAIN AT ROW 17.86 COL 67 HELP
          "Help"
     Total_Pct AT ROW 17.86 COL 104 COLON-ALIGNED NO-LABEL
     Unit_Pct AT ROW 18.1 COL 85.2 COLON-ALIGNED HELP
          "Enter % that selected unit will assume"
     "Selected Units" VIEW-AS TEXT
          SIZE 30 BY .81 AT ROW 4.24 COL 69.4
          FGCOLOR 4 FONT 44
     RECT-1 AT ROW 17.62 COL 3
     RECT-19 AT ROW 17.62 COL 76.4
     "Total:" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 18.29 COL 98.8
     "Units to Select From" VIEW-AS TEXT
          SIZE 32 BY .81 AT ROW 4.24 COL 2.6
          FGCOLOR 4 FONT 44
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.6 BY 19.97
         FONT 8
         TITLE "Formula Distribution Record":L.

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
         AT COL 19.2 ROW 4.14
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
     B_ORDER AT ROW 1.52 COL 95.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 101 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 106.6 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 112.2 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 4.38 COL 4 HELP
          "Select Formula"
     SEL-Display AT ROW 4.38 COL 28.4 HELP
          "Formula Distribution among Units" NO-LABEL
     ANLFOR.Permanent AT ROW 19.71 COL 90.8
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY 1
          FGCOLOR 1 
     ANLFOR.Formula_Desc AT ROW 19.76 COL 18.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 64.4 BY 1.05
          FGCOLOR 1 
     ORDER-FILL AT ROW 19.52 COL 113.6 COLON-ALIGNED NO-LABEL
     RECT-4 AT ROW 3.76 COL 2.6
     " Formulas" VIEW-AS TEXT
          SIZE 12.8 BY .81 AT ROW 3.43 COL 4
          FGCOLOR 4 
     "Distribution" VIEW-AS TEXT
          SIZE 17 BY .81 AT ROW 3.38 COL 28.8
          FGCOLOR 4 
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.6 BY 19.97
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
         TITLE              = "Analytical Formula for Expense Distribution"
         COLUMN             = 7.8
         ROW                = 2.48
         HEIGHT             = 20
         WIDTH              = 120.6
         MAX-HEIGHT         = 24.76
         MAX-WIDTH          = 128
         VIRTUAL-HEIGHT     = 24.76
         VIRTUAL-WIDTH      = 128
         RESIZE             = yes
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
                "ANLFOR-MAIN".

/* SETTINGS FOR FILL-IN ANLFOR.Formula_Desc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR TOGGLE-BOX ANLFOR.Permanent IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ANLFOR-FORM".

/* SETTINGS FOR FILL-IN ANLFOR.Formula_Desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ANLFOR.Formula_ID IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR TOGGLE-BOX ANLFOR.Permanent IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR SELECTION-LIST SEL-Units IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR SELECTION-LIST SEL_Selected IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN Total_Pct IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Unit_Pct IN FRAME MAIN-UPDATE-FRAME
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
     _TblList          = "ims.ANLFOR"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.ANLFOR.Formula_ID
"ANLFOR.Formula_ID" "Name" ? "character" ? ? ? ? ? ? no ?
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Formula Distribution Record */
DO:
  DEF VAR i AS INT NO-UNDO.
  DEF VAR j AS INT NO-UNDO.
  
  Assign SEL-Units:LIST-ITEMS = ""
         SEL_Selected:LIST-ITEMS = "".
         
  IF LC_ACTION = "Add" THEN DO:
     Assign SEL-Units:LIST-ITEMS    = List-AllUnits
            SEL_Selected:LIST-ITEMS = ""
            Unit_Pct  = 0
            Total_Pct = 0.
  END.
  ELSE DO:
     Assign Sel_Selected:LIST-ITEMS = ""
            Total_Pct = 0.
     Fill-Loop:
     DO i = 1 TO 50:
         IF ANLFOR.Units_Array[i] = "" THEN LEAVE Fill-Loop.
         FIND UNITS WHERE UNITS.Unit_ID = ANLFOR.Units_Array[i] NO-LOCK NO-ERROR.
         Assign LL_WORK = Sel_Selected:ADD-FIRST(
                                string(ANLFOR.Rates_Array[i], ">>9%") + " " +
                                       UNITS.Unit_ID + " " + UNITS.Unit_Name)
                Total_Pct = Total_Pct + ANLFOR.Rates_Array[i].
     END.
     Assign SEL-Units:LIST-ITEMS    = List-AllUnits.
     DO i = 1 TO SEL_Selected:NUM-ITEMS:
        ASSIGN j = SEL-Units:LOOKUP(substr(Sel_Selected:ENTRY(i),6))
               LL_WORK = SEL-UNITS:DELETE(j).
     END.
  END.
  DISPLAY Sel-Units
          Sel_Selected
          Total_Pct
     WITH FRAME MAIN-UPDATE-FRAME.
  Assign Unit_Pct:SENSITIVE = no
         Btn_Deselect:SENSITIVE = no
         Btn_Deselect-All:SENSITIVE = no
         Btn_Select:SENSITIVE = no
         Btn_Select-All:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Formula Distribution Record */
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


&Scoped-define SELF-NAME Btn_Deselect
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Deselect MAIN-WIN
ON CHOOSE OF Btn_Deselect IN FRAME MAIN-UPDATE-FRAME /* < Remove */
DO:
   APPLY "DEFAULT-ACTION" TO SEL_Selected.
   APPLY "ENTRY" TO SEL_Selected.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Deselect-All
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Deselect-All MAIN-WIN
ON CHOOSE OF Btn_Deselect-All IN FRAME MAIN-UPDATE-FRAME /* << Remove All */
DO:
  Assign  SEL-Units:LIST-ITEMS    = List-AllUnits
          SEL_Selected:LIST-ITEMS = ""
          Unit_Pct  = 0
          Total_Pct = 0.
  DISPLAY Sel-Units
          Sel_Selected
          Total_Pct
     WITH FRAME MAIN-UPDATE-FRAME.
  APPLY "ENTRY" TO SEL-Units.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Btn_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Select MAIN-WIN
ON CHOOSE OF Btn_Select IN FRAME MAIN-UPDATE-FRAME /* Include > */
DO:
  APPLY "DEFAULT-ACTION" TO SEL-Units.
  APPLY "ENTRY" TO SEL-Units.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Select-All
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Select-All MAIN-WIN
ON CHOOSE OF Btn_Select-All IN FRAME MAIN-UPDATE-FRAME /* Include All >> */
DO:
  DEF VAR i AS INT NO-UNDO.
  IF SEL-Units:NUM-ITEMS > 0 THEN
     DO i = 1 TO SEL-Units:NUM-ITEMS:
        LL_WORK = SEL_Selected:ADD-FIRST("  0% " + SEL-Units:ENTRY(i)).
     END.
  SEL-Units:LIST-ITEMS = "".
  DISPLAY Sel-Units
          Sel_Selected
          Total_Pct
     WITH FRAME MAIN-UPDATE-FRAME.
  APPLY "ENTRY" TO SEL_Selected.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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
  RUN UPDATE_FIELDS.
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
&Scoped-define SELF-NAME ANLFOR.Formula_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ANLFOR.Formula_Desc MAIN-WIN
ON LEAVE OF ANLFOR.Formula_Desc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
  {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ANLFOR.Formula_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ANLFOR.Formula_ID MAIN-WIN
ON LEAVE OF ANLFOR.Formula_ID IN FRAME MAIN-UPDATE-FRAME /* Formula Name */
DO:
  {incl\NotEmpty.i}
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   DEF VAR iii AS INT NO-UNDO.
   
   {incl\TM-MNVCh.i}

   Assign SEL-Display:LIST-ITEMS = "".
   IF AVAILABLE ANLFOR THEN DO:
      DO iii = 1 TO 50:
         IF ANLFOR.Units_Array[iii] = "" THEN LEAVE.
         FIND UNITS WHERE UNITS.Unit_ID = ANLFOR.Units_Array[iii] 
                       NO-LOCK NO-ERROR.
         Assign LL_WORK = Sel-Display:ADD-FIRST(
                            string(ANLFOR.Rates_Array[iii], ">>9%") + "   " +
                                   UNITS.Unit_ID + " " + UNITS.Unit_Name).
      END.
   END.
   DISPLAY SEL-Display
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Display
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Display MAIN-WIN
ON ENTRY OF SEL-Display IN FRAME MAIN-FRAME
DO:
  Assign B_Add:SENSITIVE = no
         B_Delete:SENSITIVE = no
         B_Edit:SENSITIVE = no
         B_Open:SENSITIVE = no
         B_ORDER:SENSITIVE = no
         B_Reports:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SEL-Units
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Units MAIN-WIN
ON DEFAULT-ACTION OF SEL-Units IN FRAME MAIN-UPDATE-FRAME
DO:
  DEF VAR ii AS INT NO-UNDO.
  IF self:NUM-ITEMS > 0 THEN
     DO ii = 1 TO self:NUM-ITEMS:
        IF self:IS-SELECTED(ii) THEN
           DO:
              LL_WORK = SEL_Selected:ADD-FIRST("  0% " + self:ENTRY(ii)).
              LL_WORK = self:DELETE(ii).
              leave.
           END.
     END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Units MAIN-WIN
ON ENTRY OF SEL-Units IN FRAME MAIN-UPDATE-FRAME
DO:
  Assign Unit_Pct:SCREEN-VALUE = ""
         Unit_Pct:SENSITIVE = no
         Btn_Deselect:SENSITIVE = no
         Btn_Deselect-All:SENSITIVE = no
         Btn_Select:SENSITIVE = yes
         Btn_Select-All:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL_Selected
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_Selected MAIN-WIN
ON DEFAULT-ACTION OF SEL_Selected IN FRAME MAIN-UPDATE-FRAME
DO:
  DEF VAR ii AS INT NO-UNDO.
  IF self:NUM-ITEMS > 0 THEN
     DO ii = 1 TO self:NUM-ITEMS:
        IF self:IS-SELECTED(ii) THEN DO:
           Assign LI_WORK = integer(substr(self:ENTRY(ii),1,3))
                  LL_WORK = SEL-Units:ADD-FIRST(substr(self:ENTRY(ii),6))
                  Total_Pct = Total_Pct - LI_WORK
                  LL_WORK = self:DELETE(ii).
           DISPLAY Total_Pct
              WITH FRAME MAIN-UPDATE-FRAME.
           LEAVE.
        END.
     END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_Selected MAIN-WIN
ON ENTRY OF SEL_Selected IN FRAME MAIN-UPDATE-FRAME
DO:
  Assign Unit_Pct:SENSITIVE = yes
         Btn_Select:SENSITIVE = no
         Btn_Select-All:SENSITIVE = no
         Btn_Deselect:SENSITIVE = yes
         Btn_Deselect-All:SENSITIVE = yes.
         
  APPLY "VALUE-CHANGED" TO self.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_Selected MAIN-WIN
ON VALUE-CHANGED OF SEL_Selected IN FRAME MAIN-UPDATE-FRAME
DO:
  DEF VAR i AS INT NO-UNDO.
  IF self:NUM-ITEMS > 0 THEN
     DO i = 1 TO self:NUM-ITEMS:
        IF self:IS-SELECTED(i) THEN DO:
           Assign Unit_Pct:SCREEN-VALUE = substr(self:ENTRY(i),1,4).
           APPLY "ENTRY" TO Unit_Pct.
           LEAVE.
        END.
     END.
  ELSE
     Assign Unit_Pct:SCREEN-VALUE = "  0%"
            Unit_Pct:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Unit_Pct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Unit_Pct MAIN-WIN
ON RETURN OF Unit_Pct IN FRAME MAIN-UPDATE-FRAME /* Unit pct */
DO:
  DEF VAR i AS INT NO-UNDO.
  DEF VAR iOldPct AS INT NO-UNDO.
  
  IF integer(replace(self:SCREEN-VALUE,"%","")) <=0 THEN
     DO:
        BELL.
        APPLY "ENTRY" TO self.
        RETURN NO-APPLY.
     END.
     
  IF SEL_Selected:NUM-ITEMS > 0 THEN
     LOOP1:
     DO i = 1 TO SEL_Selected:NUM-ITEMS:
        IF SEL_Selected:IS-SELECTED(i) THEN
           DO:
              Assign iOldPct = integer(substr(SEL_Selected:ENTRY(i),1,3))
                     LI_WORK = integer(replace(self:SCREEN-VALUE, "%",""))
                     LC_WORK = string(LI_WORK, ">>9%") + " " + 
                               substr(SEL_Selected:ENTRY(i),6)
                     LL_WORK = SEL_Selected:DELETE(i)
                     LL_WORK = SEL_Selected:ADD-FIRST(LC_WORK)
                     Total_Pct = Total_Pct - iOldPct + LI_WORK.
              DISPLAY SEL_Selected
                      Total_Pct
                 WITH FRAME MAIN-UPDATE-FRAME.
              LEAVE LOOP1.
           END.
     END.
     APPLY "ENTRY" TO SEL_Selected.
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

{acc\gl\Anlfor.msc}                 /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY SEL-Display 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ANLFOR THEN 
    DISPLAY ANLFOR.Permanent ANLFOR.Formula_Desc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-4 TOOLBAR-RECT B_Open B_Add B_Edit B_Delete B_ORDER B_Reports 
         B_HELP Btn_Done MAIN-BRW SEL-Display 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY SEL-Units SEL_Selected Total_Pct Unit_Pct 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ANLFOR THEN 
    DISPLAY ANLFOR.Formula_ID ANLFOR.Formula_Desc ANLFOR.Permanent 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-1 RECT-19 ANLFOR.Formula_ID ANLFOR.Formula_Desc ANLFOR.Permanent 
         SEL-Units SEL_Selected Btn_Select Btn_Select-All Btn_Deselect 
         Btn_Deselect-All B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPDATE_FIELDS MAIN-WIN 
PROCEDURE UPDATE_FIELDS :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEF VAR i AS INT NO-UNDO.
  DEF VAR j AS INT NO-UNDO.

  IF LC_ACTION = "Add" OR
     LC_ACTION = "Edit" THEN DO WITH FRAME MAIN-UPDATE-FRAME:
       IF Total_Pct <> 100 THEN 
          {incl\MsgErr.i "GL0011"}
       Assign j = 0
              ANLFOR.Units_Array = ""
              ANLFOR.Rates_Array = 0.
       DO i = 1 TO SEL_Selected:NUM-ITEMS:
          LI_WORK = integer(substr(SEL_Selected:ENTRY(i),1,3)).
          IF LI_WORK > 0 THEN DO:
             Assign  j = j + 1
                     ANLFOR.Units_Array[j] = substr(SEL_Selected:ENTRY(i),6,2)
                     ANLFOR.Rates_Array[j] = LI_WORK.
          END.
       END.
  END.
  RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


