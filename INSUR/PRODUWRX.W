&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          sna              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\ProdUWrs.w
      PURPOSE:  Product Underwriters
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  Oct. 7, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           PRODUWRS
&SCOPED-DEFINE MAIN-TABLE       PRODUCT
&SCOPED-DEFINE MAIN-KEY         PRODUCT.Product
&SCOPED-DEFINE MAIN-LOG         PRODUCT.Product + "(U/W Lists)"
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        ""
&SCOPED-DEFINE MKOFF            
&SCOPED-DEFINE M-NXT-P          

/* &SCOPED-DEFINE CAPS-LIST     */
/* &SCOPED-DEFINE MANDATORY-LIST   */
/* &SCOPED-DEFINE RETURN-LIST      */

&SCOPED-DEFINE NO_VIEW_CODE     yes
&SCOPED-DEFINE NO_ADD_CODE      yes
&SCOPED-DEFINE NO_EDIT_CODE     yes
&SCOPED-DEFINE NO_DELETE_CODE   yes

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN    = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN = ",1".

DEF VAR LC_Level AS CHAR NO-UNDO.
DEF VAR LC_List  AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODUCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODUCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODUCT


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS TOOLBAR-RECT B_Open B_Add B_Edit B_Delete ~
B_ORDER B_Reports B_HELP Btn_Done Btn_CopyFrom MAIN-BRW SEL-First ~
SEL-Second SEL-Third RECT-64 LL_AllUsers LL_Excluding LL_NoListFound ~
LL_Warning 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-7 ORDER-FILL FILL-IN-8 LC_Hdr1st ~
LC_Hdr2nd LC_Hdr3rd SEL-First SEL-Second SEL-Third LL_AllUsers LL_Excluding ~
LC_UserName LL_NoListFound LL_Warning 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_CopyFrom 
     LABEL "&Set Lists Same as...":L 
     SIZE 24.4 BY 1.24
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

DEFINE VARIABLE FILL-IN-7 AS CHARACTER FORMAT "X(256)":U INITIAL "  Underwriters by Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 37 BY 1.24
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE FILL-IN-8 AS CHARACTER FORMAT "X(256)":U INITIAL " Products" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.8 BY 1.38
     BGCOLOR 9 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Hdr1st AS CHARACTER FORMAT "X(256)":U INITIAL "   1st Underwriters" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.38
     BGCOLOR 7 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Hdr2nd AS CHARACTER FORMAT "X(256)":U INITIAL "   2nd Underwriters" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 27.8 BY 1.38
     BGCOLOR 7 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Hdr3rd AS CHARACTER FORMAT "X(256)":U INITIAL "   3rd Underwriters" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.38
     BGCOLOR 7 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_UserName AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 75 BY 1.05
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-64
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 84.8 BY 6.24.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 145 BY 1.86.

DEFINE VARIABLE SEL-First AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 28 BY 10.43
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SEL-Second AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 28 BY 10.43
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE SEL-Third AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 28 BY 10.43
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_AllUsers AS LOGICAL INITIAL no 
     LABEL "All Users":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.6 BY 1
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Excluding AS LOGICAL INITIAL no 
     LABEL "Excluding List":L 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY 1
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_NoListFound AS LOGICAL INITIAL yes 
     LABEL "No Lists were Found":L 
     VIEW-AS TOGGLE-BOX
     SIZE 32.8 BY 1
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Warning AS LOGICAL INITIAL no 
     LABEL "Warning - User exists in more than 1 List":L 
     VIEW-AS TOGGLE-BOX
     SIZE 59.6 BY 1
     FGCOLOR 4 FONT 23 NO-UNDO.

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

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.6 BY 1.86.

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
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODUCT.Product COLUMN-LABEL "Product" FORMAT "X(7)"
      PRODUCT.Prod_Desc COLUMN-LABEL "Product Description" FORMAT "X(45)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 59 BY 16.81
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     B_OK_MAIN AT ROW 13.38 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 13.38 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 13.38 COL 77.8
     BN_Prev_Main AT ROW 13.38 COL 83.4
     BN_Next_Main AT ROW 13.38 COL 89
     BN_Last_Main AT ROW 13.38 COL 94.6
     B_HELP_MAIN AT ROW 13.38 COL 101.2 HELP
          "Help"
     RECT-8 AT ROW 13.1 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 110.21 BY 15.33
         FONT 8
         TITLE "Product Underwriters":L.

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
         AT COL 27.8 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Create Product's U/writers Lists"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Modify Product's U/writers Lists"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     FILL-IN-7 AT ROW 1.62 COL 60.6 COLON-ALIGNED NO-LABEL
     B_ORDER AT ROW 1.62 COL 123.4 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 129 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 134.6 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 140.2 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.76 COL 117.4 NO-LABEL
     FILL-IN-8 AT ROW 3.43 COL 2.6 NO-LABEL
     LC_Hdr1st AT ROW 3.43 COL 62.6 NO-LABEL
     LC_Hdr2nd AT ROW 3.43 COL 91.2 NO-LABEL
     LC_Hdr3rd AT ROW 3.43 COL 119.8 NO-LABEL
     Btn_CopyFrom AT ROW 3.48 COL 18 HELP
          "Copy Underwriters Lists from another Product"
     MAIN-BRW AT ROW 4.95 COL 2.4 HELP
          "Products List, Select List and Press Edit or Double-Click"
     SEL-First AT ROW 4.95 COL 62.6 HELP
          "First Underwriters List" NO-LABEL
     SEL-Second AT ROW 4.95 COL 90.8 HELP
          "Second Underwriters List" NO-LABEL
     SEL-Third AT ROW 4.95 COL 119.8 HELP
          "Third Underwriters List" NO-LABEL
     LL_AllUsers AT ROW 15.86 COL 64.2 HELP
          "You cannot Change this Setting"
     LL_Excluding AT ROW 16.86 COL 64.2 HELP
          "You cannot Change this Setting"
     LC_UserName AT ROW 18.1 COL 68.8 COLON-ALIGNED
     LL_NoListFound AT ROW 19.33 COL 64.2 HELP
          "You cannot Change this Setting, Use Add button to Create Lists"
     LL_Warning AT ROW 20.38 COL 64.2 HELP
          "You cannot Change this Setting"
     TOOLBAR-RECT AT ROW 1.38 COL 2.4
     RECT-64 AT ROW 15.57 COL 62.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 147.6 BY 21.05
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
         TITLE              = "Product Underwriters"
         COLUMN             = 2.8
         ROW                = 1.52
         HEIGHT             = 21.05
         WIDTH              = 147.6
         MAX-HEIGHT         = 24.76
         MAX-WIDTH          = 152
         VIRTUAL-HEIGHT     = 24.76
         VIRTUAL-WIDTH      = 152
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
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_CopyFrom MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODUWRS-MAIN".

/* SETTINGS FOR FILL-IN FILL-IN-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FILL-IN-8 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Hdr1st IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Hdr2nd IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Hdr3rd IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_UserName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE
       FRAME MAIN-UPDATE-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODSPCL-FORM".

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "sna.PRODUCT"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > sna.PRODUCT.Product
"PRODUCT.Product" "Product" "X(7)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > sna.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Product Description" "X(45)" "character" ? ? ? ? ? ? no ?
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Product Underwriters */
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
&Scoped-define SELF-NAME Btn_CopyFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CopyFrom MAIN-WIN
ON CHOOSE OF Btn_CopyFrom IN FRAME MAIN-FRAME /* Set Lists Same as... */
DO:
   DEF VAR LC_Product AS CHAR NO-UNDO.
   DEF VAR LC_Prodesc AS CHAR NO-UNDO.
   DEF VAR LC_List1   AS CHAR NO-UNDO.
   DEF VAR LC_List2   AS CHAR NO-UNDO.
   DEF VAR LC_List3   AS CHAR NO-UNDO.
   
   ASSIGN LC_Action           = "SameAs"
          LC_Work             = ""
          FRAME MAIN-FRAME:SENSITIVE = no.

   RUN help\PRODUCT.w(False, INPUT-OUTPUT LC_Work).

   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          FRAME MAIN-FRAME:SENSITIVE = yes.
   IF LC_Work = ?  OR 
      LC_Work = "" THEN DO:
      APPLY "ENTRY" TO MAIN-BRW.
      RETURN NO-APPLY.
   END.
   IF ENTRY(1,LC_Work) = PRODUCT.Product THEN DO:
      MESSAGE "You cannot Copy for Self!".
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Product = ENTRY(1,LC_Work)
          LC_Prodesc = ENTRY(2,LC_Work)
          LL_Work    = no.
   MESSAGE "Copying Underwriters Lists" SKIP(1)
           "From: " + LC_Prodesc + " (" + LC_Product + ")" SKIP(1)
           "Would you like to Proceed?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Pelase Confirm Action"
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-1ST-GROUP"
                 AND ACCESS.Button = LC_Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCESS THEN DO:
      MESSAGE "Could not Find 1st U/writers for Product" SKIP(1)
              LC_Product + " - " + LC_Prodesc.
      RETURN NO-APPLY.      
   END.
   LC_List1 = ACCESS.Users.
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-2ND-GROUP"
                 AND ACCESS.Button = LC_Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCESS THEN DO:
      MESSAGE "Could not Find 2nd U/writers for Product" SKIP(1)
              LC_Product + " - " + LC_Prodesc.
      RETURN NO-APPLY.      
   END.      
   LC_List2 = ACCESS.Users.
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-3RD-GROUP"
                 AND ACCESS.Button = LC_Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCESS THEN DO:
      MESSAGE "Could not Find 3rd U/writers for Product" SKIP(1)
              LC_Product + " - " + LC_Prodesc.
      RETURN NO-APPLY.      
   END.      
   LC_List3 = ACCESS.Users.
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-1ST-GROUP"
                 AND ACCESS.Button = PRODUCT.Product 
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE ACCESS THEN DO:
      IF LOCKED ACCESS THEN DO:
         MESSAGE "Record Locked by another User" SKIP(1)
                 "Please, Retry later.".
         RETURN NO-APPLY.
      END.
      RUN CreateAccess ("UWREQ-1ST-GROUP",PRODUCT.Product).         
   END.
   ASSIGN ACCESS.Users = LC_List1.
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-1ST-GROUP"
                 AND ACCESS.Button = PRODUCT.Product NO-LOCK NO-ERROR.

   FIND ACCESS WHERE ACCESS.Module = "UWREQ-2ND-GROUP"
                 AND ACCESS.Button = PRODUCT.Product 
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE ACCESS THEN DO:
      IF LOCKED ACCESS THEN DO:
         MESSAGE "Record Locked by another User" SKIP(1)
                 "Please, Retry later.".
         RETURN NO-APPLY.
      END.
      RUN CreateAccess ("UWREQ-2ND-GROUP",PRODUCT.Product).         
   END.
   ASSIGN ACCESS.Users = LC_List2.
   
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-3RD-GROUP"
                 AND ACCESS.Button = PRODUCT.Product NO-LOCK NO-ERROR.   
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-3RD-GROUP"
                 AND ACCESS.Button = PRODUCT.Product 
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE ACCESS THEN DO:
      IF LOCKED ACCESS THEN DO:
         MESSAGE "Record Locked by another User" SKIP(1)
                 "Please, Retry later.".
         RETURN NO-APPLY.
      END.
      RUN CreateAccess ("UWREQ-3RD-GROUP",PRODUCT.Product).         
   END.
   ASSIGN ACCESS.Users = LC_List3.
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-3RD-GROUP"
                 AND ACCESS.Button = PRODUCT.Product NO-LOCK NO-ERROR.   
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   RUN CreateAccess ("UWREQ-1ST-GROUP",PRODUCT.Product).
   RUN CreateAccess ("UWREQ-2ND-GROUP",PRODUCT.Product).
   APPLY "ENTRY" TO MAIN-BRW.
   RETURN NO-APPLY.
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
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   IF LC_Level = "UWREQ-1ST-GROUP" THEN DO:
      LC_Work  = SEL-First:LIST-ITEMS.
      IF SEL-First:LIST-ITEMS = "Nobody" THEN
         SEL-First:LIST-ITEMS = "".
   END.
   ELSE DO:
      IF LC_Level = "UWREQ-2ND-GROUP" THEN DO:
         LC_Work  = SEL-Second:LIST-ITEMS.
         IF SEL-Second:LIST-ITEMS = "Nobody" THEN
            SEL-Second:LIST-ITEMS = "".
      END.
      ELSE DO:
         LC_Work  = SEL-Third:LIST-ITEMS.
         IF SEL-Third:LIST-ITEMS = "Nobody" THEN
            SEL-Third:LIST-ITEMS = "".
      END.
   END.

   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = (IF LC_Level = "UWREQ-1ST-GROUP"
                                    THEN SEL-First:LIST-ITEMS
                                    ELSE (IF LC_Level = "UWREQ-2ND-GROUP"
                                             THEN SEL-Second:LIST-ITEMS
                                             ELSE SEL-Third:LIST-ITEMS))
          LH_PARENT:SENSITIVE = no.

  RUN help\User-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     IF INDEX(LC_RETURN, "!") > 0 AND
        INDEX(LC_RETURN, "*") = 0 THEN DO:
        IF LC_Level = "UWREQ-1ST-GROUP" THEN DO:
           ASSIGN SEL-First:LIST-ITEMS = LC_WORK
                  SEL-First = ENTRY(1,LC_WORK).
        END.
        ELSE DO:
           IF LC_Level = "UWREQ-2ND-GROUP" THEN DO:
              ASSIGN SEL-Second:LIST-ITEMS = LC_WORK
                     SEL-Second = ENTRY(1,LC_WORK).
           END.
           ELSE DO:
              ASSIGN SEL-Third:LIST-ITEMS = LC_WORK
                     SEL-Third = ENTRY(1,LC_WORK).
           END.
        END.
        MESSAGE "In order to  Exclude Users,  Either" SKIP(1)
                "- Select All Except List Option, or" SKIP
                "- just Select Users Member of Group."
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
     FIND ACCESS WHERE ACCESS.Module = LC_Level
                   AND ACCESS.Button = PRODUCT.Product 
                 EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
     IF AVAILABLE ACCESS THEN DO:
        ASSIGN ACCESS.Users = LC_RETURN.
        FIND ACCESS WHERE ACCESS.Module = LC_Level
                      AND ACCESS.Button = PRODUCT.Product NO-LOCK NO-ERROR.
        IF LC_Level = "UWREQ-1ST-GROUP" THEN DO:
           ASSIGN SEL-First:LIST-ITEMS = (IF LC_RETURN = "" THEN "Nobody" ELSE LC_RETURN)
                  SEL-First = ENTRY(1,LC_RETURN).
           DISPLAY SEL-First
              WITH FRAME MAIN-FRAME.
           APPLY "ENTRY" TO MAIN-BRW.
        END.
        ELSE DO:
           IF LC_Level = "UWREQ-1ST-GROUP" THEN DO:
              ASSIGN SEL-Second:LIST-ITEMS = (IF LC_RETURN = "" THEN "Nobody" ELSE LC_RETURN)
                     SEL-Second = ENTRY(1,LC_RETURN).
              DISPLAY SEL-Second
                 WITH FRAME MAIN-FRAME.
              APPLY "ENTRY" TO MAIN-BRW.
           END.
           ELSE DO:
              ASSIGN SEL-Third:LIST-ITEMS = (IF LC_RETURN = "" THEN "Nobody" ELSE LC_RETURN)
                     SEL-Third = ENTRY(1,LC_RETURN).
              DISPLAY SEL-Third
                 WITH FRAME MAIN-FRAME.
              APPLY "ENTRY" TO MAIN-BRW.
           END.
        END.
     END.
  END.
  RETURN NO-APPLY.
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
   /* 
   IF LC_Action = "View" THEN
      ASSIGN PRODSPCL.Arb_Clause:SENSITIVE = yes
             PRODSPCL.Arb_Clause:READ-ONLY = yes
             PRODSPCL.Eng_Clause:SENSITIVE = yes
             PRODSPCL.Eng_Clause:READ-ONLY = yes
             PRODSPCL.Frn_Clause:SENSITIVE = yes
             PRODSPCL.Frn_Clause:READ-ONLY = yes.
   */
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


&Scoped-define SELF-NAME LL_AllUsers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllUsers MAIN-WIN
ON VALUE-CHANGED OF LL_AllUsers IN FRAME MAIN-FRAME /* All Users */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Excluding
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Excluding MAIN-WIN
ON VALUE-CHANGED OF LL_Excluding IN FRAME MAIN-FRAME /* Excluding List */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_NoListFound
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_NoListFound MAIN-WIN
ON VALUE-CHANGED OF LL_NoListFound IN FRAME MAIN-FRAME /* No Lists were Found */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Warning
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Warning MAIN-WIN
ON VALUE-CHANGED OF LL_Warning IN FRAME MAIN-FRAME /* Warning - User exists in more than 1 List */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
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
   ASSIGN LC_Hdr1st:BGCOLOR    = 7
          LC_Hdr1st:FGCOLOR    = 15
          LC_Hdr2nd:BGCOLOR    = 7
          LC_Hdr2nd:FGCOLOR    = 15
          LC_Hdr3rd:BGCOLOR    = 7
          LC_Hdr3rd:FGCOLOR    = 15
          LC_UserName:VISIBLE  = no
          LL_AllUsers:VISIBLE  = no
          LL_Excluding:VISIBLE = no
          LL_Warning:VISIBLE   = no
          Btn_CopyFrom:VISIBLE = yes.
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   ASSIGN B_Open:SENSITIVE   = no
          B_Edit:SENSITIVE   = no
          B_Delete:SENSITIVE = no.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      FIND ACCESS WHERE ACCESS.Module = "UWREQ-1ST-GROUP"
                    AND ACCESS.Button = PRODUCT.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ACCESS THEN DO:
         ASSIGN B_Add:SENSITIVE  = (ENTRY(1,B_Add:PRIVATE-DATA) = "1")
                LL_NoListFound:VISIBLE = yes
                SEL-First              = "Nobody"
                SEL-First:LIST-ITEMS   = "Nobody"
                SEL-Second             = "Nobody"
                SEL-Second:LIST-ITEMS  = "Nobody"
                SEL-Third              = "Nobody"
                SEL-Third:LIST-ITEMS   = "Nobody".
      END.
      ELSE DO:
         ASSIGN B_Add:SENSITIVE  = no
                LL_NoListFound:VISIBLE = no
                SEL-First:LIST-ITEMS = (IF ACCESS.Users = "" THEN "Nobody" ELSE ACCESS.Users)
                SEL-First = ENTRY(1,SEL-First:LIST-ITEMS).

         FIND ACCESS WHERE ACCESS.Module = "UWREQ-2ND-GROUP"
                       AND ACCESS.Button = PRODUCT.Product NO-LOCK NO-ERROR.
         IF NOT AVAILABLE ACCESS THEN DO:
            RUN CreateAccess ("UWREQ-2ND-GROUP",PRODUCT.Product).
         END.
         ASSIGN SEL-Second:LIST-ITEMS = (IF ACCESS.Users = "" THEN "Nobody" ELSE ACCESS.Users)
                SEL-Second = ENTRY(1,SEL-Second:LIST-ITEMS).

         FIND ACCESS WHERE ACCESS.Module = "UWREQ-3RD-GROUP"
                       AND ACCESS.Button = PRODUCT.Product NO-LOCK NO-ERROR.
         IF NOT AVAILABLE ACCESS THEN DO:
            RUN CreateAccess ("UWREQ-3RD-GROUP",PRODUCT.Product).
         END.
         ASSIGN SEL-Third:LIST-ITEMS = (IF ACCESS.Users = "" THEN "Nobody" ELSE ACCESS.Users)
                SEL-Third = ENTRY(1,SEL-Third:LIST-ITEMS).
      END.
   END.
   ELSE DO:
     ASSIGN B_Add:SENSITIVE       = no
            SEL-First:LIST-ITEMS  = ""
            SEL-Second:LIST-ITEMS = ""
            SEL-Third:LIST-ITEMS  = "".
   END.
   DISPLAY SEL-First
           SEL-Second
           SEL-Third
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-First
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-First MAIN-WIN
ON ENTRY OF SEL-First IN FRAME MAIN-FRAME
DO:
    ASSIGN LC_Level = "UWREQ-1ST-GROUP"
           B_Edit:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") AND
                              CAN-FIND(ACCESS WHERE ACCESS.Module = LC_Level
                                                AND ACCESS.Button = PRODUCT.Product)
           LC_List  = SEL-First:LIST-ITEMS
           Btn_CopyFrom:VISIBLE = no
           B_Add:SENSITIVE = no
           LL_NoListFound:VISIBLE = no
           LC_Hdr1st:BGCOLOR = 4
           LC_Hdr1st:FGCOLOR = 14
           LC_Hdr2nd:BGCOLOR = 7
           LC_Hdr2nd:FGCOLOR = 15
           LC_Hdr3rd:BGCOLOR = 7
           LC_Hdr3rd:FGCOLOR = 15.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-First MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-First IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-First MAIN-WIN
ON VALUE-CHANGED OF SEL-First IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = SEL-First:SCREEN-VALUE.
   IF LC_Work = "Nobody" THEN DO:
      ASSIGN LC_UserName:VISIBLE  = no
             LL_AllUsers:VISIBLE  = no
             LL_Excluding:VISIBLE = no
             LL_Warning:VISIBLE   = no.
      RETURN.
   END.
   RUN DisplayUser.

   IF SUBSTR(LC_Work,1,1) <> "!" THEN DO:
      IF CAN-DO(SEL-Second:LIST-ITEMS, LC_Work) OR
         CAN-DO(SEL-Third:LIST-ITEMS,  LC_Work) THEN DO:
         LL_Warning = yes.
         DISPLAY LL_Warning
            WITH FRAME MAIN-FRAME.
      END.
      ELSE
         LL_Warning:VISIBLE = no.
   END.
   ELSE
      LL_Warning:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Second
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Second MAIN-WIN
ON ENTRY OF SEL-Second IN FRAME MAIN-FRAME
DO:
    ASSIGN LC_Level = "UWREQ-2ND-GROUP"
           B_Edit:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") AND
                              CAN-FIND(ACCESS WHERE ACCESS.Module = LC_Level
                                                AND ACCESS.Button = PRODUCT.Product)
           LC_List  = SEL-Second:LIST-ITEMS
           Btn_CopyFrom:VISIBLE = no
           B_Add:SENSITIVE = no
           LL_NoListFound:VISIBLE = no
           LC_Hdr1st:BGCOLOR = 7
           LC_Hdr1st:FGCOLOR = 15
           LC_Hdr2nd:BGCOLOR = 4
           LC_Hdr2nd:FGCOLOR = 14
           LC_Hdr3rd:BGCOLOR = 7
           LC_Hdr3rd:FGCOLOR = 15.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Second MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-Second IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Second MAIN-WIN
ON VALUE-CHANGED OF SEL-Second IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = SEL-Second:SCREEN-VALUE.
   IF LC_Work = "Nobody" THEN DO:
      ASSIGN LC_UserName:VISIBLE  = no
             LL_AllUsers:VISIBLE  = no
             LL_Excluding:VISIBLE = no
             LL_Warning:VISIBLE   = no.
      RETURN.
   END.
   RUN DisplayUser.

   IF SUBSTR(LC_Work,1,1) <> "!" THEN DO:
      IF CAN-DO(SEL-First:LIST-ITEMS, LC_Work) OR
         CAN-DO(SEL-Third:LIST-ITEMS, LC_Work) THEN DO:
         LL_Warning = yes.
         DISPLAY LL_Warning
            WITH FRAME MAIN-FRAME.
      END.
      ELSE
         LL_Warning:VISIBLE = no.
   END.
   ELSE
      LL_Warning:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Third
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Third MAIN-WIN
ON ENTRY OF SEL-Third IN FRAME MAIN-FRAME
DO:
    ASSIGN LC_Level = "UWREQ-3RD-GROUP"
           B_Edit:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") AND
                              CAN-FIND(ACCESS WHERE ACCESS.Module = LC_Level
                                                AND ACCESS.Button = PRODUCT.Product)
           LC_List  = SEL-Third:LIST-ITEMS
           Btn_CopyFrom:VISIBLE = no
           B_Add:SENSITIVE = no
           LL_NoListFound:VISIBLE = no
           LC_Hdr1st:BGCOLOR = 7
           LC_Hdr1st:FGCOLOR = 15
           LC_Hdr2nd:BGCOLOR = 7
           LC_Hdr2nd:FGCOLOR = 15
           LC_Hdr3rd:BGCOLOR = 4
           LC_Hdr3rd:FGCOLOR = 14.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Third MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-Third IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Third MAIN-WIN
ON VALUE-CHANGED OF SEL-Third IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = SEL-Third:SCREEN-VALUE.
   IF LC_Work = "Nobody" THEN DO:
      ASSIGN LC_UserName:VISIBLE  = no
             LL_AllUsers:VISIBLE  = no
             LL_Excluding:VISIBLE = no
             LL_Warning:VISIBLE   = no.
      RETURN.
   END.
   RUN DisplayUser.

   IF SUBSTR(LC_Work,1,1) <> "!" THEN DO:
      IF CAN-DO(SEL-First:LIST-ITEMS,  LC_Work) OR
         CAN-DO(SEL-Second:LIST-ITEMS, LC_Work) THEN DO:
         LL_Warning = yes.
         DISPLAY LL_Warning
            WITH FRAME MAIN-FRAME.
      END.
      ELSE
         LL_Warning:VISIBLE = no.
   END.
   ELSE
      LL_Warning:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\ProdUWrs.msc}                /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateAccess MAIN-WIN 
PROCEDURE CreateAccess :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF INPUT PARAMETER P_Level   AS CHAR NO-UNDO.
DEF INPUT PARAMETER P_Product AS CHAR NO-UNDO.
CREATE ACCESS.
ASSIGN ACCESS.Module = P_Level
       ACCESS.Button = P_Product
       ACCESS.Users  = "".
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
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayUser MAIN-WIN 
PROCEDURE DisplayUser :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Work <> "" THEN DO:
      IF LC_Work = "*" THEN DO:
         ASSIGN LL_AllUsers          = yes
                LL_AllUsers:VISIBLE  = yes
                LL_Excluding:VISIBLE = no
                LC_UserName:VISIBLE  = no.
         DISPLAY LL_AllUsers.
         IF NUM-ENTRIES(LC_List) > 1 THEN DO:
            ASSIGN LL_Excluding = yes.
            DISPLAY LL_Excluding.
         END.
      END.
      ELSE DO:
         IF SUBSTR(LC_Work,1,1) = "!" THEN DO:
            ASSIGN LL_AllUsers = yes
                   LL_Excluding = yes
                   LL_AllUsers:VISIBLE = yes
                   LL_Excluding:VISIBLE = yes
                   LC_UserName:LABEL = "Not".
            FIND USERS WHERE USERS.User_Id = SUBSTR(LC_Work,2) NO-LOCK NO-ERROR.
            IF NOT AVAILABLE USERS THEN
               LC_UserName:SCREEN-VALUE = "*** Error - User Not Found! ***".
            ELSE
               LC_UserName:SCREEN-VALUE = USERS.User_Name.
            ASSIGN LC_UserName:VISIBLE = yes.
            DISPLAY LL_AllUsers LL_Excluding.
         END.
         ELSE DO:
            ASSIGN LL_AllUsers = no
                   LL_Excluding = no
                   LL_AllUsers:VISIBLE  = no
                   LL_Excluding:VISIBLE = no
                   LC_UserName:LABEL = "User".
            FIND USERS WHERE USERS.User_Id = LC_Work NO-LOCK NO-ERROR.
            IF NOT AVAILABLE USERS THEN
               LC_UserName:SCREEN-VALUE = "*** Error - User Not Found! ***".
            ELSE
               LC_UserName:SCREEN-VALUE = USERS.User_Name.
            ASSIGN LC_UserName:VISIBLE = yes.
         END.
      END.
   END.
END.  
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
  DISPLAY FILL-IN-7 ORDER-FILL FILL-IN-8 LC_Hdr1st LC_Hdr2nd LC_Hdr3rd SEL-First 
          SEL-Second SEL-Third LL_AllUsers LL_Excluding LC_UserName 
          LL_NoListFound LL_Warning 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE TOOLBAR-RECT B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP 
         Btn_Done Btn_CopyFrom MAIN-BRW SEL-First SEL-Second SEL-Third RECT-64 
         LL_AllUsers LL_Excluding LL_NoListFound LL_Warning 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  ENABLE RECT-8 B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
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


