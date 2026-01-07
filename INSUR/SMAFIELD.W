&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\smafield.w
      PURPOSE:  SMA Fields
   PARAMETERS:  none
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           SMAFIELD
&SCOPED-DEFINE MAIN-TABLE       SMAFIELD
&SCOPED-DEFINE MAIN-KEY         SMAFIELD.FieldID
&SCOPED-DEFINE MAIN-KEY1        
&SCOPED-DEFINE MAIN-LOG         SMAFIELD.FieldID
&SCOPED-DEFINE MAIN-WHERE       WHERE SMAFIELD.FieldID BEGINS LC_Filter
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     SMAFIELD.FieldNo
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Field: " + string(SMAFIELD.FieldID,"XXX-999X") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            SMAFIELD.FieldID:SENSITIVE = False
&SCOPED-DEFINE M-NXT-P          SMAFIELD.EngLabel
&SCOPED-DEFINE CAPS-LIST        SMAFIELD.FieldID
&SCOPED-DEFINE RETURN-LIST      SMAFIELD.FieldType, SMAFIELD.GetSI
&SCOPED-DEFINE MANDATORY-LIST   SMAFIELD.EngLabel SMAFIELD.FieldID
/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LL_Used         AS LOG      NO-UNDO.
DEF VAR LC_OldFieldID   AS CHAR     NO-UNDO.

DEF BUFFER B-PRODSMA    FOR PRODSMA.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SMAFIELD PRODSMA PRODSTR PRODUCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(STRING (SMAFIELD.FieldID,"XXX-999X")) ~
IF (SMAFIELD.FieldType =  "H" ) THEN ("x") ELSE ( "") SMAFIELD.EngLabel ~
SMAFIELD.GetSI 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH SMAFIELD ~
      WHERE SMAFIELD.FieldID BEGINS LC_Filter NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW SMAFIELD
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW SMAFIELD


/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW PRODSTR.Product PRODSTR.Str_No ~
PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-PROD-BRW
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY PROD-BRW FOR EACH PRODSMA ~
      WHERE PRODSMA.FieldID = SMAFIELD.FieldID NO-LOCK, ~
      EACH PRODSTR WHERE PRODSTR.Product = PRODSMA.Product ~
  AND PRODSTR.Str_No = PRODSMA.Str_No NO-LOCK, ~
      EACH PRODUCT OF PRODSMA NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW PRODSMA PRODSTR PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW PRODSMA


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SMAFIELD.FieldType SMAFIELD.GetSI ~
SMAFIELD.FieldAssist 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}FieldType ~{&FP2}FieldType ~{&FP3}~
 ~{&FP1}GetSI ~{&FP2}GetSI ~{&FP3}~
 ~{&FP1}FieldAssist ~{&FP2}FieldAssist ~{&FP3}
&Scoped-define ENABLED-TABLES SMAFIELD
&Scoped-define FIRST-ENABLED-TABLE SMAFIELD
&Scoped-Define ENABLED-OBJECTS TOOLBAR-RECT MAIN-BRW PROD-BRW LC_Filter ~
B_Open B_Add B_Edit B_Delete B_Copy B_ORDER B_Reports B_HELP Btn_Done 
&Scoped-Define DISPLAYED-FIELDS SMAFIELD.FrnLabel SMAFIELD.ArbLabel ~
SMAFIELD.FieldNo SMAFIELD.FieldType SMAFIELD.GetSI SMAFIELD.FieldLength ~
SMAFIELD.FieldFormat SMAFIELD.Tbl_Name SMAFIELD.FieldAssist 
&Scoped-Define DISPLAYED-OBJECTS LC_Filter 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL SMAFIELD.FrnLabel SMAFIELD.ArbLabel ~
SMAFIELD.FieldNo SMAFIELD.FieldType SMAFIELD.GetSI SMAFIELD.FieldLength ~
SMAFIELD.FieldFormat SMAFIELD.Tbl_Name SMAFIELD.FieldAssist 
&Scoped-define List-2 SMAFIELD.EngLabel SMAFIELD.FrnLabel SMAFIELD.ArbLabel ~
SMAFIELD.FieldType SMAFIELD.FieldLength SMAFIELD.FieldFormat ~
SMAFIELD.FieldHelp SMAFIELD.Tbl_Name SMAFIELD.GetSI SMAFIELD.FieldEditMode ~
SMAFIELD.FieldAssist 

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

DEFINE BUTTON B_Copy 
     IMAGE-UP FILE "icons/copy_u":U
     IMAGE-DOWN FILE "icons/copy_d":U
     IMAGE-INSENSITIVE FILE "icons/copy_h":U
     LABEL "&Copy":L 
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

DEFINE VARIABLE LC_Filter AS CHARACTER FORMAT "X(8)":U 
     LABEL "Show Only Fields &Starting with" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 141.2 BY 1.86.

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

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 49.4 BY 6.86.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.6 BY 1.86.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43.8 BY 1.48.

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
      SMAFIELD SCROLLING.

DEFINE QUERY PROD-BRW FOR 
      PRODSMA, 
      PRODSTR, 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (STRING (SMAFIELD.FieldID,"XXX-999X")) COLUMN-LABEL "Field ID" FORMAT "X(15)"
            COLUMN-FGCOLOR 4
      IF (SMAFIELD.FieldType =  "H" ) THEN ("x") ELSE ( "") COLUMN-LABEL "Hdr" FORMAT "  X(1)"
            COLUMN-FGCOLOR 1
      SMAFIELD.EngLabel COLUMN-LABEL "English Description" FORMAT "X(46)"
            COLUMN-FONT 4
      SMAFIELD.GetSI COLUMN-LABEL "S I" FORMAT " x/" COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 75 BY 17.24
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "All Defined Fields".

DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW MAIN-WIN _STRUCTURED
  QUERY PROD-BRW NO-LOCK DISPLAY
      PRODSTR.Product COLUMN-LABEL "Product" COLUMN-FGCOLOR 4
      PRODSTR.Str_No COLUMN-LABEL "Str #" COLUMN-FGCOLOR 4
      PRODUCT.Prod_Desc COLUMN-LABEL "Product Description" FORMAT "X(45)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 65 BY 4.43
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Product Strategies where Field is Currently Used".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     SMAFIELD.FieldID AT ROW 1.14 COL 13.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XXX-XXXX"
          VIEW-AS FILL-IN 
          SIZE 20 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     SMAFIELD.FieldNo AT ROW 1.14 COL 75.2 COLON-ALIGNED
          LABEL "Field s/n" FORMAT ">>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.4 BY 1.05 TOOLTIP "Field Unique no."
          BGCOLOR 7 FGCOLOR 14 
     SMAFIELD.EngLabel AT ROW 2.24 COL 13.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 77 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     SMAFIELD.FrnLabel AT ROW 3.33 COL 13.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 77 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     SMAFIELD.ArbLabel AT ROW 4.43 COL 13.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 77 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     SMAFIELD.FieldType AT ROW 5.52 COL 15.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "V":U,
"Header", "H":U,
"Text", "T":U,
"Numeric", "N":U,
"Date", "D":U,
"Logical", "L":U,
"Code", "C":U,
"Long Text", "E":U
          SIZE 18 BY 8.38 TOOLTIP "Select Field type"
          FGCOLOR 1 FONT 23
     SMAFIELD.FieldLength AT ROW 5.52 COL 46.8 COLON-ALIGNED AUTO-RETURN  FORMAT ">>>>"
          VIEW-AS FILL-IN 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAFIELD.FieldFormat AT ROW 6.62 COL 46.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 43.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAFIELD.FieldHelp AT ROW 7.71 COL 46.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Help Key"
          VIEW-AS FILL-IN 
          SIZE 43.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAFIELD.Tbl_Name AT ROW 8.81 COL 46.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 43.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAFIELD.GetSI AT ROW 13.05 COL 50
          VIEW-AS TOGGLE-BOX
          SIZE 26.8 BY .86 TOOLTIP "Activate if Sum Insured Applies"
          FGCOLOR 1 FONT 23
     SMAFIELD.FieldEditMode AT ROW 13.05 COL 94.4 HELP
          "You don't want to Change this Field!" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "1":U,
"Default", "2":U,
"Constant", "3":U,
"Cond'l Override", "4":U,
"Rates", "5":U
          SIZE 19.6 BY 5.24
          FGCOLOR 1 FONT 4
     SMAFIELD.FieldAssist AT ROW 14.62 COL 27.6 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 300
          SIZE 65 BY 2.81 TOOLTIP "Enter User Assistance"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 18 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18 COL 61.8
     BN_Prev_Main AT ROW 18 COL 67.4
     BN_Next_Main AT ROW 18 COL 73
     BN_Last_Main AT ROW 18 COL 78.6
     B_HELP_MAIN AT ROW 18 COL 85.4 HELP
          "Help"
     "Type:" VIEW-AS TEXT
          SIZE 5.8 BY .71 AT ROW 5.52 COL 9.4
     RECT-9 AT ROW 12.76 COL 48.8
     RECT-10 AT ROW 12.76 COL 93.2
     "User Assist:" VIEW-AS TEXT
          SIZE 13.6 BY .71 AT ROW 14.62 COL 13.6
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     RECT-8 AT ROW 17.76 COL 3
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 142.8 BY 19.81
         FONT 8
         TITLE "Insurance Data Element":L.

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
         AT COL 36.6 ROW 3.43
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 3.14 COL 1.6 HELP
          "Select Field"
     PROD-BRW AT ROW 16 COL 77.8 HELP
          "Product Strategies where Data Field is Currently Used"
     LC_Filter AT ROW 1.52 COL 86 COLON-ALIGNED HELP
          "Enter Starting String to Filter Fields" DEBLANK  AUTO-RETURN 
     B_Open AT ROW 1.38 COL 2.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 14 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 19.6 HELP
          "Delete Selected Record"
     B_Copy AT ROW 1.38 COL 25.2 HELP
          "Create a Copy of Selected Record"
     B_ORDER AT ROW 1.38 COL 119 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 124.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 130.2 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 135.8 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.57 COL 105.6 COLON-ALIGNED NO-LABEL
     SMAFIELD.FrnLabel AT ROW 3.14 COL 86 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 54.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     SMAFIELD.ArbLabel AT ROW 4.24 COL 86 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 54.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     SMAFIELD.FieldNo AT ROW 5.43 COL 86 COLON-ALIGNED
          LABEL "Field s/n" FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1.05 TOOLTIP "Selected Field Serial#"
          BGCOLOR 8 FGCOLOR 4 
     SMAFIELD.FieldType AT ROW 5.43 COL 124.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "V":U,
"Header", "H":U,
"Text", "T":U,
"Numeric", "N":U,
"Date", "D":U,
"Logical", "L":U,
"Code", "C":U,
"Long Text", "E":U
          SIZE 18 BY 7.52 TOOLTIP "Selected Field type"
          FGCOLOR 4 FONT 23
     SMAFIELD.GetSI AT ROW 6.62 COL 88.2
          VIEW-AS TOGGLE-BOX
          SIZE 26.6 BY .95 TOOLTIP "Selected Field Requires a Sum Insured?"
          FGCOLOR 4 FONT 23
     SMAFIELD.FieldLength AT ROW 9.71 COL 86 COLON-ALIGNED FORMAT ">>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.6 BY 1.05 TOOLTIP "Selected Field Maximum Length"
          BGCOLOR 7 FGCOLOR 14 
     SMAFIELD.FieldFormat AT ROW 10.86 COL 86 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 36 BY 1.05 TOOLTIP "Selected Field Format"
          BGCOLOR 7 FGCOLOR 14 
     SMAFIELD.Tbl_Name AT ROW 11.95 COL 86 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 36 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SMAFIELD.FieldAssist AT ROW 13.05 COL 77.8 NO-LABEL
          VIEW-AS EDITOR
          SIZE 65 BY 2.81 TOOLTIP "Selected field User Assistance"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     TOOLBAR-RECT AT ROW 1.14 COL 1.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 142.8 BY 19.81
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
         TITLE              = "Subject Matter Assured Fields"
         COLUMN             = 2.2
         ROW                = 1.86
         HEIGHT             = 19.81
         WIDTH              = 142.8
         MAX-HEIGHT         = 19.81
         MAX-WIDTH          = 143.8
         VIRTUAL-HEIGHT     = 19.81
         VIRTUAL-WIDTH      = 143.8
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
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
/* BROWSE-TAB PROD-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR FILL-IN SMAFIELD.ArbLabel IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SMAFIELD-MAIN".

/* SETTINGS FOR EDITOR SMAFIELD.FieldAssist IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       SMAFIELD.FieldAssist:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       SMAFIELD.FieldAssist:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN SMAFIELD.FieldFormat IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldLength IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RADIO-SET SMAFIELD.FieldType IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN SMAFIELD.FrnLabel IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX SMAFIELD.GetSI IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN SMAFIELD.Tbl_Name IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE
       FRAME MAIN-UPDATE-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR FILL-IN SMAFIELD.ArbLabel IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "SMAFIELD-FORM".

/* SETTINGS FOR FILL-IN SMAFIELD.EngLabel IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR SMAFIELD.FieldAssist IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       SMAFIELD.FieldAssist:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR RADIO-SET SMAFIELD.FieldEditMode IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldFormat IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldHelp IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldID IN FRAME MAIN-UPDATE-FRAME
   EXP-FORMAT                                                           */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldLength IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RADIO-SET SMAFIELD.FieldType IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAFIELD.FrnLabel IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX SMAFIELD.GetSI IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SMAFIELD.Tbl_Name IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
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
     _TblList          = "ims.SMAFIELD"
     _Options          = "NO-LOCK"
     _Where[1]         = "SMAFIELD.FieldID BEGINS LC_Filter"
     _FldNameList[1]   > "_<CALC>"
"(STRING (SMAFIELD.FieldID,""XXX-999X""))" "Field ID" "X(15)" ? ? 4 ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"IF (SMAFIELD.FieldType =  ""H"" ) THEN (""x"") ELSE ( """")" "Hdr" "  X(1)" ? ? 1 ? ? ? ? no ?
     _FldNameList[3]   > ims.SMAFIELD.EngLabel
"SMAFIELD.EngLabel" "English Description" "X(46)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.SMAFIELD.GetSI
"SMAFIELD.GetSI" "S I" " x/" "logical" ? 4 ? ? ? ? no ?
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
     _TblList          = "ims.PRODSMA,ims.PRODSTR WHERE ims.PRODSMA ...,ims.PRODUCT OF ims.PRODSMA"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODSMA.FieldID = SMAFIELD.FieldID"
     _JoinCode[2]      = "PRODSTR.Product = PRODSMA.Product
  AND PRODSTR.Str_No = PRODSMA.Str_No"
     _FldNameList[1]   > ims.PRODSTR.Product
"PRODSTR.Product" "Product" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.PRODSTR.Str_No
"PRODSTR.Str_No" "Str #" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Product Description" "X(45)" "character" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE PROD-BRW */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Insurance Data Element */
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
&Scoped-define SELF-NAME B_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Copy MAIN-WIN
ON CHOOSE OF B_Copy IN FRAME MAIN-FRAME /* Copy */
DO:
  DEF VAR LC_NewID  AS CHAR NO-UNDO.
  DEF VAR LI_Serial AS INT  NO-UNDO.
  RUN lib\CheckTrn.p.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  
  ASSIGN LC_NewID = "".
  RUN util\InpChar.w ("New Field ID","Enter New Field ID", "XXX-XXXX",
                      "Enter New Field ID that will Hold the New Information." +
                      chr(13) + chr(10) + "  Format: XXX-999X",
                      INPUT-OUTPUT LC_NewID,
                      INPUT-OUTPUT LL_Work).
  IF LL_Work THEN RETURN NO-APPLY.
  
  IF LC_NewID = "" THEN DO:
     MESSAGE "Field ID cannot be Blank!".
     RETURN NO-APPLY.
  END.
  FIND LAST MAIN-BUFFER USE-INDEX SMABYNO NO-LOCK NO-ERROR.
  IF NOT AVAILABLE MAIN-BUFFER THEN
     ASSIGN LI_Serial = 1.
  ELSE
     ASSIGN LI_Serial = MAIN-BUFFER.FieldNo + 1.
  FIND MAIN-BUFFER WHERE MAIN-BUFFER.FieldID = LC_NewID NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER THEN DO:
     MESSAGE "Field ID: " + CAPS(LC_NewID) + " Already Exists!".
     RETURN NO-APPLY.
  END.
  DO TRANSACTION:
     CREATE MAIN-BUFFER.
     ASSIGN MAIN-BUFFER.FieldID     = CAPS(LC_NewID)
            MAIN-BUFFER.FieldNo     = LI_Serial
            MAIN-BUFFER.ArbLabel    = SMAFIELD.ArbLabel
            MAIN-BUFFER.EngLabel    = SMAFIELD.EngLabel
            MAIN-BUFFER.FieldAssist = SMAFIELD.FieldAssist
            MAIN-BUFFER.FieldFormat = SMAFIELD.FieldFormat
            MAIN-BUFFER.FieldHelp   = SMAFIELD.FieldHelp
            MAIN-BUFFER.FieldLength = SMAFIELD.FieldLength
            MAIN-BUFFER.FieldType   = SMAFIELD.FieldType
            MAIN-BUFFER.FrnLabel    = SMAFIELD.FrnLabel
            MAIN-BUFFER.GetSI       = SMAFIELD.GetSI
            MAIN-BUFFER.Tbl_Name    = SMAFIELD.Tbl_Name.
     FIND MAIN-BUFFER WHERE MAIN-BUFFER.FieldID = LC_NewID NO-LOCK NO-ERROR.
     ASSIGN MAIN-REC = RECID(MAIN-BUFFER).
     RUN Open_Query.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   IF AVAILABLE SMAFIELD THEN
      ASSIGN LC_OldFieldID = SMAFIELD.FieldID.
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
&Scoped-define SELF-NAME SMAFIELD.EngLabel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.EngLabel MAIN-WIN
ON ENTRY OF SMAFIELD.EngLabel IN FRAME MAIN-UPDATE-FRAME /* English */
DO:
   ASSIGN SMAFIELD.FieldID.
   APPLY "VALUE-CHANGED" TO SMAFIELD.FieldType.
   IF NOT GL_Develop AND
      LL_Used THEN DO:
      IF SMAFIELD.GetSI THEN
         SMAFIELD.FieldType:DISABLE("Header").
      ASSIGN SMAFIELD.GetSI:SENSITIVE = no.
   END.
   ELSE DO:
      SMAFIELD.FieldType:ENABLE("Header").
      ASSIGN SMAFIELD.FieldID:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.EngLabel MAIN-WIN
ON LEAVE OF SMAFIELD.EngLabel IN FRAME MAIN-UPDATE-FRAME /* English */
DO:
   Assign {&SELF-NAME}.
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAFIELD.FieldID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.FieldID MAIN-WIN
ON ENTRY OF SMAFIELD.FieldID IN FRAME MAIN-UPDATE-FRAME /* Field ID */
DO:
   ASSIGN LL_Used = no.
   APPLY "VALUE-CHANGED" TO SMAFIELD.FieldType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.FieldID MAIN-WIN
ON LEAVE OF SMAFIELD.FieldID IN FRAME MAIN-UPDATE-FRAME /* Field ID */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.FieldID = REPLACE({&SELF-NAME}:SCREEN-VALUE,"-","")
   IF TRIM(REPLACE({&SELF-NAME}:SCREEN-VALUE,"-","")) = "" THEN DO:
      MESSAGE "Field ID is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   {incl\TM-MUniq.i}
   ASSIGN LC_Work = SMAFIELD.FieldID:SCREEN-VALUE.
   IF LC_Action = "Edit" AND
      LC_Work <> LC_OldFieldID THEN DO:
      LL_Work = no.
      MESSAGE "You have Renamed:" LC_OldFieldID "to Become:" LC_Work SKIP
              "This will rename the field everywhere" SKIP(1)
              "         Sure you want to do so?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         ASSIGN SMAFIELD.FieldID:SCREEN-VALUE = LC_OldFieldID.
         RETURN NO-APPLY.
      END.

      IF CAN-FIND(FIRST PRODSMA WHERE PRODSMA.FieldID = LC_OldFieldID) THEN DO:
          RENAME-LOOP:
          DO TRANSACTION
             ON ERROR  UNDO RENAME-LOOP, LEAVE RENAME-LOOP
             ON ENDKEY UNDO RENAME-LOOP, LEAVE RENAME-LOOP
             ON QUIT   UNDO RENAME-LOOP, LEAVE RENAME-LOOP
             ON STOP   UNDO RENAME-LOOP, LEAVE RENAME-LOOP:
             ASSIGN SMAFIELD.FieldID
                    LL_Work = no.
             FOR EACH PRODSMA WHERE PRODSMA.FieldID = LC_OldFieldID NO-LOCK:
                 FIND B-PRODSMA WHERE RECID(B-PRODSMA) = RECID(PRODSMA)
                            EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                 IF NOT AVAILABLE B-PRODSMA THEN 
                    UNDO RENAME-LOOP, LEAVE RENAME-LOOP.
                 ASSIGN B-PRODSMA.FieldID = SMAFIELD.FieldID.
                 FIND B-PRODSMA WHERE RECID(B-PRODSMA) = RECID(PRODSMA) NO-LOCK NO-ERROR.
             END.
         END.
         LL_Work = yes.
         IF NOT LL_Work THEN DO:
            MESSAGE "Resources are Locked by another user" SKIP
                    "     Renaming Field was Aborted!"
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
         MESSAGE "Field:" LC_OldFieldID "was Successfully Renamed as:" SMAFIELD.FieldID
            VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME SMAFIELD.FieldType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.FieldType MAIN-WIN
ON VALUE-CHANGED OF SMAFIELD.FieldType IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SMAFIELD.FieldType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.FieldType MAIN-WIN
ON VALUE-CHANGED OF SMAFIELD.FieldType IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = INDEX("VHNDLTEC",{&SELF-NAME})
          SMAFIELD.FieldAssist:SENSITIVE = (LI_Work <> 2)
          SMAFIELD.FieldFormat:SENSITIVE = (LI_Work > 2)
          SMAFIELD.FieldHelp:SENSITIVE   = (LI_Work > 2)
          SMAFIELD.FieldLength:SENSITIVE = (LI_Work > 6)
          SMAFIELD.GetSI:SENSITIVE = (LI_Work <> 2) AND NOT LL_Used
          SMAFIELD.Tbl_Name:SENSITIVE = (LI_WORK = 8)
          SMAFIELD.FieldEditMode:SENSITIVE = (LI_Work <> 2) AND GL_Develop.
   IF LI_Work = 2 THEN
      ASSIGN SMAFIELD.FieldAssist = ""
             SMAFIELD.FieldFormat = ""
             SMAFIELD.FieldHelp = ""
             SMAFIELD.FieldLength = 0
             SMAFIELD.GetSI = no
             SMAFIELD.Tbl_Name = ""
             SMAFIELD.FieldEditMode = "1".
   IF LI_Work < 3 THEN
      ASSIGN SMAFIELD.FieldFormat = ""
             SMAFIELD.FieldLength = 0
             SMAFIELD.Tbl_Name = "".
   ELSE  IF LI_Work < 8 THEN
      ASSIGN SMAFIELD.Tbl_Name = "".

   DISPLAY SMAFIELD.FieldAssist
           SMAFIELD.FieldFormat
           SMAFIELD.FieldHelp
           SMAFIELD.FieldLength
           SMAFIELD.GetSI
           SMAFIELD.Tbl_Name
           SMAFIELD.FieldEditMode
      WITH FRAME MAIN-UPDATE-FRAME.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME SMAFIELD.GetSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.GetSI MAIN-WIN
ON VALUE-CHANGED OF SMAFIELD.GetSI IN FRAME MAIN-FRAME /* Get Sum Insured */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Filter
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Filter MAIN-WIN
ON LEAVE OF LC_Filter IN FRAME MAIN-FRAME /* Show Only Fields Starting with */
DO:
   ASSIGN {&SELF-NAME} = CAPS({&SELF-NAME}:SCREEN-VALUE)
          {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}
          MAIN-BRW:TOOLTIP = (IF {&SELF-NAME} = ""
                                 THEN "All Defined Fields"
                                 ELSE "Fields Starting with [" + {&SELF-NAME} + "]").
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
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
   IF NOT AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN B_Copy:SENSITIVE = no.
      HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      OPEN QUERY PROD-BRW
             FOR EACH PRODSMA WHERE PRODSMA.FieldID = ? NO-LOCK,
                 EACH PRODSTR WHERE PRODSTR.Product = PRODSMA.Product
                                AND PRODSTR.Str_No = PRODSMA.Str_No NO-LOCK,
                 EACH PRODUCT OF PRODSMA NO-LOCK.
   END.
   ELSE DO:
      ASSIGN B_Copy:SENSITIVE = (ENTRY(1,B_Copy:PRIVATE-DATA) = "1")
             LL_Used = CAN-FIND(FIRST PRODSMA WHERE PRODSMA.FieldID = SMAFIELD.FieldID)
             B_Delete:SENSITIVE = (NOT LL_Used AND (ENTRY(1,B_Delete:PRIVATE-DATA) = "1"))
                                   OR GL_Develop.
      OPEN QUERY PROD-BRW
             FOR EACH PRODSMA WHERE PRODSMA.FieldID = SMAFIELD.FieldID NO-LOCK,
                 EACH PRODSTR WHERE PRODSTR.Product = PRODSMA.Product
                                AND PRODSTR.Str_No = PRODSMA.Str_No NO-LOCK,
                 EACH PRODUCT OF PRODSMA NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SMAFIELD.Tbl_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.Tbl_Name MAIN-WIN
ON HELP OF SMAFIELD.Tbl_Name IN FRAME MAIN-UPDATE-FRAME /* Table */
DO:
   {incl\FldHelp.i "help\Tables.w (no, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.Tbl_Name MAIN-WIN
ON LEAVE OF SMAFIELD.Tbl_Name IN FRAME MAIN-UPDATE-FRAME /* Table */
DO:
   DEF VAR LC_Type          AS CHAR     NO-UNDO.
   DEF VAR LC_Argument      AS CHAR     NO-UNDO.
   ASSIGN {&SELF-NAME}
          LC_Work = "{insur\SMACode.val}".
   IF SUBSTR({&SELF-NAME},1,1) = "[" THEN DO:
      IF INDEX({&SELF-NAME}, ":") = 0 THEN
         ASSIGN LC_Type     = {&SELF-NAME}
                LC_Argument = "".
      ELSE
         ASSIGN LC_Type = ENTRY(1, {&SELF-NAME}, ":") + "]"
                LC_Argument = REPLACE(ENTRY(2, {&SELF-NAME}, ":"), "]", "").
      IF LOOKUP(LC_Type, LC_Work) = 0 THEN DO:
         MESSAGE "Invalid Type:" LC_Type
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      CASE LC_Type:
           WHEN "[TABLE]" THEN DO:
                FIND TABLES WHERE TABLES.Tbl_Name = LC_Argument NO-LOCK NO-ERROR.
                IF NOT AVAILABLE TABLES THEN DO:
                   MESSAGE "Could not Find Table:" LC_Argument
                      VIEW-AS ALERT-BOX ERROR.
                   RETURN NO-APPLY.
                END.
            END.
           WHEN "[EXPERT]" THEN DO:
                FIND BRANCH WHERE BRANCH.Br_Code = LC_Argument NO-LOCK NO-ERROR.
                IF NOT AVAILABLE BRANCH THEN DO:
                   MESSAGE "Invalid Insurance Branch:" LC_Argument
                      VIEW-AS ALERT-BOX ERROR.
                   RETURN NO-APPLY.
                END.
            END.
      END CASE.
   END.
   ELSE DO:
      FIND TABLES WHERE TABLES.Tbl_Name = {&SELF-NAME} NO-LOCK NO-ERROR.
      IF NOT AVAILABLE TABLES THEN DO:
         MESSAGE "Could not Find Table:" {&SELF-NAME}
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN LC_Filter = "".
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\smafield.msc}                /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY LC_Filter 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SMAFIELD THEN 
    DISPLAY SMAFIELD.FrnLabel SMAFIELD.ArbLabel SMAFIELD.FieldNo 
          SMAFIELD.FieldType SMAFIELD.GetSI SMAFIELD.FieldLength 
          SMAFIELD.FieldFormat SMAFIELD.Tbl_Name SMAFIELD.FieldAssist 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE TOOLBAR-RECT MAIN-BRW PROD-BRW LC_Filter B_Open B_Add B_Edit B_Delete 
         B_Copy B_ORDER B_Reports B_HELP Btn_Done SMAFIELD.FieldType 
         SMAFIELD.GetSI SMAFIELD.FieldAssist 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE SMAFIELD THEN 
    DISPLAY SMAFIELD.FieldID SMAFIELD.FieldNo SMAFIELD.EngLabel SMAFIELD.FrnLabel 
          SMAFIELD.ArbLabel SMAFIELD.FieldType SMAFIELD.FieldLength 
          SMAFIELD.FieldFormat SMAFIELD.FieldHelp SMAFIELD.Tbl_Name 
          SMAFIELD.GetSI SMAFIELD.FieldEditMode SMAFIELD.FieldAssist 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE SMAFIELD.FieldID SMAFIELD.EngLabel SMAFIELD.FrnLabel SMAFIELD.ArbLabel 
         SMAFIELD.FieldType SMAFIELD.FieldLength SMAFIELD.FieldFormat 
         SMAFIELD.FieldHelp SMAFIELD.Tbl_Name SMAFIELD.GetSI 
         SMAFIELD.FieldEditMode SMAFIELD.FieldAssist B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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
DO WITH FRAME MAIN-FRAME:

   OPEN QUERY MAIN-BRW
          FOR EACH {&MAIN-TABLE}
                   {&MAIN-WHERE} NO-LOCK.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      GET FIRST MAIN-BRW.
      IF AVAILABLE {&MAIN-TABLE} THEN DO:
         MAIN-REC = RECID({&MAIN-TABLE}).
         REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
      END.
   END.      
   APPLY "ENTRY" TO MAIN-BRW.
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
  
  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN B_Copy:SENSITIVE = (ENTRY(1,B_Copy:PRIVATE-DATA) = "1").
   ELSE
     ASSIGN B_Copy:SENSITIVE = no.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


