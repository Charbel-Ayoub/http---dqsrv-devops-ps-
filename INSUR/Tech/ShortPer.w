&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  insur\tech\ShortPer.w
  Description:  Short Period Premiums Rules
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  October 11, 1995
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           SHORTPREM
&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         CODES.Code
&SCOPED-DEFINE MAIN-LOG         "Short Premium for: " + CODES.Code
&SCOPED-DEFINE MAIN-WHERE       WHERE CODES.Tbl_Name = LC_Table NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = CODES.Code
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
/* &SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE BUT2-LIST        */
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           LC_ProdDesc 
&SCOPED-DEFINE MAIN-DISPLAY     LC_ProdDesc LC_HelpEditor PER-BRW1 Per-Header1A Per-HeaderA
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PER-BRW1
&SCOPED-DEFINE M-DEL-MSG        "Product: " + {&MAIN-KEY} SKIP(1) ~
    "Proceed with DELETE"

/* &SCOPED-DEFINE MAIN-VALIDATE    */

/* &SCOPED-DEFINE MANDATORY-LIST   */
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST        CODES.Code
/* &SCOPED-DEFINE RETURN-LIST      */

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_Table         AS CHAR NO-UNDO.
DEF VAR LC_DefaultValues AS CHAR NO-UNDO.
DEF VAR i                AS INT  NO-UNDO.

DEF VAR LL_ShortPerDays AS LOG NO-UNDO.
DEF VAR cFormat AS CHAR NO-UNDO.
DEF VAR cIssuing AS CHAR NO-UNDO.
DEF VAR cCancelling AS CHAR NO-UNDO.

DEFINE TEMP-TABLE T-SHORT
  FIELD IRec AS INT FORMAT ">9"
  FIELD LessThan AS INT COLUMN-LABEL " if #days! less than" FORMAT ">>>9"
  FIELD ApplyNbr AS INT COLUMN-LABEL " Apply!#days" FORMAT ">>9"
  FIELD NegNbr AS INT COLUMN-LABEL " Apply!#days" FORMAT ">>9"
  INDEX T-SHORT iRec.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES PRODUCT T-SHORT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CODES.Code PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = LC_Table NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = CODES.Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CODES PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for BROWSE PER-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-PER-BRW T-SHORT.LessThan T-SHORT.ApplyNbr T-SHORT.NegNbr   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PER-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-PER-BRW
&Scoped-define SELF-NAME PER-BRW
&Scoped-define OPEN-QUERY-PER-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-SHORT.
&Scoped-define TABLES-IN-QUERY-PER-BRW T-SHORT
&Scoped-define FIRST-TABLE-IN-QUERY-PER-BRW T-SHORT


/* Definitions for BROWSE PER-BRW1                                      */
&Scoped-define FIELDS-IN-QUERY-PER-BRW1 T-SHORT.LessThan T-SHORT.ApplyNbr T-SHORT.NegNbr   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PER-BRW1 T-SHORT.ApplyNbr  T-SHORT.NegNbr   
&Scoped-define FIELD-PAIRS-IN-QUERY-PER-BRW1~
 ~{&FP1}ApplyNbr ~{&FP2}ApplyNbr ~{&FP3}~
 ~{&FP1}NegNbr ~{&FP2}NegNbr ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-PER-BRW1 T-SHORT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-PER-BRW1 T-SHORT
&Scoped-define SELF-NAME PER-BRW1
&Scoped-define OPEN-QUERY-PER-BRW1 OPEN QUERY {&SELF-NAME} FOR EACH T-SHORT.
&Scoped-define TABLES-IN-QUERY-PER-BRW1 T-SHORT
&Scoped-define FIRST-TABLE-IN-QUERY-PER-BRW1 T-SHORT


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME ~
    ~{&OPEN-QUERY-PER-BRW1}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW LC_Editor 
&Scoped-Define DISPLAYED-OBJECTS LC_Editor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Default 
     LABEL "Reset to Default Values" 
     SIZE 26.2 BY 1.14
     FONT 4.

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

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 119.4 BY 1.71
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE Per-Header AS CHARACTER FORMAT " X(256)":U INITIAL "    Issuing" 
     LABEL "While" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .71
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE Per-Header1 AS CHARACTER FORMAT "X(256)":U INITIAL " Cancellling" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .71
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.4 BY 1.86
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

DEFINE VARIABLE LC_HelpEditor AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 53 BY 3.62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT "X(40)" 
     VIEW-AS FILL-IN 
     SIZE 93.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE Per-Header1A AS CHARACTER FORMAT "X(256)":U INITIAL " Cancellling" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .71
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE Per-HeaderA AS CHARACTER FORMAT " X(256)":U INITIAL "    Issuing" 
     LABEL "While" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .71
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.4 BY 1.81.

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
      CODES, 
      PRODUCT SCROLLING.

DEFINE QUERY PER-BRW FOR 
      T-SHORT SCROLLING.

DEFINE QUERY PER-BRW1 FOR 
      T-SHORT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CODES.Code COLUMN-LABEL "Product" FORMAT "X(8)" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      PRODUCT.Prod_Desc COLUMN-LABEL " Insurance Product" FORMAT "X(65)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 79.4 BY 12.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE PER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PER-BRW MAIN-WIN _FREEFORM
  QUERY PER-BRW DISPLAY
      T-SHORT.LessThan
      T-SHORT.ApplyNbr COLUMN-LABEL " %Annual! Premium" COLUMN-FGCOLOR 9
      T-SHORT.NegNbr   COLUMN-LABEL " %Annual! Premium" COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 39 BY 12
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE PER-BRW1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PER-BRW1 MAIN-WIN _FREEFORM
  QUERY PER-BRW1 DISPLAY
      T-SHORT.LessThan
      T-SHORT.ApplyNbr COLUMN-LABEL " %Annual! Premium" COLUMN-FGCOLOR 9
      T-SHORT.NegNbr   COLUMN-LABEL " %Annual! Premium" COLUMN-FGCOLOR 12
ENABLE
   T-SHORT.ApplyNbr
   T-SHORT.NegNbr
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 39 BY 12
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
         AT COL 26.6 ROW 3.1
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     CODES.Code AT ROW 1.19 COL 9.8 COLON-ALIGNED HELP
          "Enter Exclusion Code" DEBLANK  AUTO-RETURN 
          LABEL "Product" FORMAT "X(3)"
          VIEW-AS FILL-IN 
          SIZE 8.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_ProdDesc AT ROW 1.19 COL 19.4 COLON-ALIGNED HELP
          "Product Description" NO-LABEL DEBLANK  AUTO-RETURN 
     PER-BRW1 AT ROW 3.19 COL 21.6 HELP
          "Applicalble Short Period Rule"
     LC_HelpEditor AT ROW 11.52 COL 61.8 NO-LABEL
     B_OK_MAIN AT ROW 15.52 COL 3.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 15.52 COL 19 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 15.52 COL 55.2
     BN_Prev_Main AT ROW 15.52 COL 60.8
     BN_Next_Main AT ROW 15.52 COL 66.4
     BN_Last_Main AT ROW 15.52 COL 72
     B_HELP_MAIN AT ROW 15.52 COL 78.6 HELP
          "Help"
     Per-HeaderA AT ROW 2.33 COL 32 COLON-ALIGNED
     Per-Header1A AT ROW 2.33 COL 44 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 15.29 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 17.29
         FONT 8
         TITLE "Short Period Policy Premium Rules":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     ORDER-FILL AT ROW 1.52 COL 36.2 COLON-ALIGNED NO-LABEL
     B_ORDER AT ROW 1.52 COL 98 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 103.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 109.2 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 114.8 HELP
          "Exit this Process"
     Bn_Default AT ROW 1.62 COL 55.6 HELP
          "Reset #Days to Default"
     MAIN-BRW AT ROW 3.29 COL 2.4 HELP
          "Insurance Products with Short Period Rules"
     PER-BRW AT ROW 4.24 COL 82.6 HELP
          "Applicalble Short Period Rule"
     LC_Editor AT ROW 16.33 COL 2.4 HELP
          "This is not a field you can modify!" NO-LABEL
     Per-Header AT ROW 3.38 COL 93.4 COLON-ALIGNED
     Per-Header1 AT ROW 3.38 COL 105.4 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 17.29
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
         TITLE              = "Short Period Policy Business Rules /Product"
         COLUMN             = 19
         ROW                = 3.48
         HEIGHT             = 17.29
         WIDTH              = 123
         MAX-HEIGHT         = 21.05
         MAX-WIDTH          = 123
         VIRTUAL-HEIGHT     = 21.05
         VIRTUAL-WIDTH      = 123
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
/* BROWSE-TAB MAIN-BRW Bn_Default MAIN-FRAME */
/* BROWSE-TAB PER-BRW MAIN-BRW MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Default IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Default:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SHORTPER-MAIN".

ASSIGN 
       LC_Editor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE PER-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PER-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR FILL-IN Per-Header IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Per-Header:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN Per-Header1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Per-Header1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB PER-BRW1 LC_ProdDesc MAIN-UPDATE-FRAME */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "SHORTPER-FORM".

/* SETTINGS FOR FILL-IN CODES.Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
ASSIGN 
       LC_HelpEditor:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE PER-BRW1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PER-BRW1:HIDDEN  IN FRAME MAIN-UPDATE-FRAME            = TRUE.

/* SETTINGS FOR FILL-IN Per-Header1A IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Per-Header1A:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN Per-HeaderA IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Per-HeaderA:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CODES,ims.PRODUCT WHERE ims.CODES ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ","
     _Where[1]         = "ims.CODES.Tbl_Name = LC_Table"
     _JoinCode[2]      = "ims.PRODUCT.Product = ims.CODES.Code"
     _FldNameList[1]   > ims.CODES.Code
"CODES.Code" "Product" "X(8)" "character" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" " Insurance Product" "X(65)" "character" ? ? 4 ? ? ? no ?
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PER-BRW
/* Query rebuild information for BROWSE PER-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-SHORT.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE PER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PER-BRW1
/* Query rebuild information for BROWSE PER-BRW1
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-SHORT.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE PER-BRW1 */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Short Period Policy Premium Rules */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Default
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Default MAIN-WIN
ON CHOOSE OF Bn_Default IN FRAME MAIN-FRAME /* Reset to Default Values */
DO:
   IF AVAILABLE CODES THEN DO:
      LL_Work = no.
      MESSAGE "Attention" GC_UserID + "!" SKIP(1)
              "This will Replace the Current Rule by the" SKIP
              "Default Proportional Short Period Rule." SKIP(1)
              "     Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      FIND CODES WHERE RECID(CODES) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CODES THEN DO:
         MESSAGE "Record Locked by another user!" SKIP(1)
                 "Please, try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
      ASSIGN CODES.Eng_Full = ""
             CODES.Frn_Full = "".
      FIND CODES WHERE RECID(CODES) = MAIN-REC NO-LOCK NO-ERROR.
      MAIN-BRW:REFRESH().
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN DO:
      ENABLE PER-BRW1 
             LC_HelpEditor WITH FRAME MAIN-UPDATE-FRAME.
      ASSIGN T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW1 = yes
             T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW1 = yes.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON HELP OF CODES.Code IN FRAME MAIN-UPDATE-FRAME /* Product */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\PRODUCT.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON LEAVE OF CODES.Code IN FRAME MAIN-UPDATE-FRAME /* Product */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Tbl_Name = LC_Table AND MAIN-BUFFER.Code = {&SELF-NAME}:SCREEN-VALUE
   IF CODES.Code:SCREEN-VALUE = "" THEN RETURN NO-APPLY.
   {incl\TM-MUniq.i}
   ASSIGN CODES.Code.
   FIND PRODUCT WHERE PRODUCT.Product = CODES.Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN DO:
      MESSAGE "Invalid Product Code!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   LC_ProdDesc = PRODUCT.Prod_Desc.
   DISPLAY LC_ProdDesc
      WITH FRAME MAIN-UPDATE-FRAME.
   &UNDEFINE  MAIN-UNIQUE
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
   IF AVAILABLE CODES THEN DO WITH FRAME MAIN-FRAME:
      LL_ShortPerDays = (PRODUCT.ShortPeriod = "D").
      RUN SetPerBrw.
      OPEN QUERY PER-BRW 
           FOR EACH T-SHORT NO-LOCK.
      DISPLAY PER-BRW Per-Header Per-Header1.
      ENABLE PER-BRW.
      IF LL_ShortPerDays THEN DO:
         ASSIGN cFormat = ">>9 days"
                T-SHORT.ApplyNbr:LABEL IN BROWSE PER-BRW = " A p p l y! #Days"
                T-SHORT.NegNbr:LABEL IN BROWSE PER-BRW = " A p p l y! #Days".
      END.
      ELSE DO:
         ASSIGN cFormat = ">>9 %"
                T-SHORT.ApplyNbr:LABEL IN BROWSE PER-BRW = " %Annual! Premium"
                T-SHORT.NegNbr:LABEL IN BROWSE PER-BRW = " %Annual!Premium".
      END.
   END.
   ELSE DO:
      HIDE PER-BRW Per-Header Per-Header1 IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PER-BRW1
&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PER-BRW1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PER-BRW1 MAIN-WIN
ON ENTRY OF PER-BRW1 IN FRAME MAIN-UPDATE-FRAME
DO:
   ENABLE LC_HelpEditor WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{insur\tech\ShortPer.msc}           /* MAIN  Table SPECIAL Code */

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
  DISPLAY LC_Editor 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW LC_Editor 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_ProdDesc LC_HelpEditor 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CODES.Code LC_HelpEditor B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPerBrw MAIN-WIN 
PROCEDURE SetPerBrw :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF CODES.Eng_Full = "" THEN DO:
      FOR EACH T-SHORT:
          LI_Work = (IF LL_ShortPerDays
                        THEN T-SHORT.LessThan
                        ELSE ROUND((T-SHORT.LessThan * 100 / 365) + .49, 0)).
          ASSIGN T-SHORT.ApplyNbr = LI_Work
                 T-SHORT.NegNbr   = LI_Work.
      END.
   END.
   ELSE DO:
      ASSIGN LI_Work = NUM-ENTRIES(CODES.Eng_Full)
             cWork   = (IF CODES.Frn_Full = "" 
                           THEN CODES.Eng_Full
                           ELSE CODES.Frn_Full).
      DO i = 1 TO LI_Work:
         FIND T-SHORT WHERE T-SHORT.iRec = i NO-ERROR.
         IF AVAILABLE T-SHORT THEN DO:
            ASSIGN T-SHORT.ApplyNbr = INTEGER(ENTRY(i, CODES.Eng_Full))
                   T-SHORT.NegNbr = INTEGER(ENTRY(i, cWork)).
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Table = "_SHORT-PERIODS"
          LC_HelpEditor = "The above rule will apply on Initial Subscription of a Policy, " +
                          "and in case of Cancellations.  For Long Term Policies, the Cancellation" +
                          " rule applies Only if Cancellation occurs during the First Year" +
                          " of Coverage."
          LC_Editor     = LC_HelpEditor
          LC_DefaultValues = "30,60,90,120,150,180,210,240,270,300,330,360".
   RUN lib\SysParam.p ("_SYSTEM.INI", "_SHORT-PERIOD-DAYS", OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN 
      LL_ShortPerDays = no.
   ELSE 
      LL_ShortPerDays = (LC_Work = "yes").
   DO i = 1 TO 12:
      CREATE T-SHORT.
      ASSIGN T-SHORT.iRec = i
             T-SHORT.LessThan = (i * 30)
             T-SHORT.ApplyNbr = T-SHORT.LessThan
             T-SHORT.NegNbr = T-SHORT.LessThan.
   END.

   FIND CODES WHERE CODES.Tbl_Name = LC_Table
                AND CODES.Code     = "" NO-LOCK NO-ERROR.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  ASSIGN B_Reports:SENSITIVE = no 
         Bn_Default:SENSITIVE = AVAILABLE CODES.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-WIN 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iWork AS INT  NO-UNDO.
DEF VAR iMax  AS INT  NO-UNDO.
DEF VAR iMin  AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cCancelling = ""  cIssuing = ""  LI_Work = 0  iWork = 0 
          iMax = (IF LL_ShortPerDays THEN 365 ELSE 100).
   FOR EACH T-SHORT NO-LOCK:
       iMin = (IF LL_ShortPerDays
                  THEN T-SHORT.LessThan
                  ELSE ROUND((T-SHORT.LessThan * 100 / 365) + .49, 0)).
       IF T-SHORT.ApplyNbr < LI_Work THEN DO:
          MESSAGE "Invalid Issuing Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.ApplyNbr,cFormat) "<" STRING(LI_Work,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW.
          RETURN "ERROR".
       END.
       IF T-SHORT.ApplyNbr > iMax THEN DO:
          MESSAGE "Invalid Issuing Value for:" T-SHORT.LessThan "days"SKIP(1)
                  STRING(T-SHORT.ApplyNbr,cFormat) ">" STRING(iMax,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW.
          RETURN "ERROR".
       END.
       IF T-SHORT.ApplyNbr < iMin THEN DO:
          MESSAGE "Invalid Issuing Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.ApplyNbr,cFormat) "Should Not be Less than" STRING(iMin,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW.
          RETURN "ERROR".
       END.
       IF T-SHORT.NegNbr < iWork THEN DO:
          MESSAGE "Invalid Value for:" T-SHORT.LessThan SKIP(1)
                  STRING(T-SHORT.NegNbr,cFormat) "<" STRING(iWork,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW.
          RETURN "ERROR".
       END.
       IF T-SHORT.NegNbr > iMax THEN DO:
          MESSAGE "Invalid Cancelling Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.NegNbr,cFormat) ">" STRING(iMax,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW.
          RETURN "ERROR".
       END.
       IF T-SHORT.NegNbr < iMin THEN DO:
          MESSAGE "Invalid Cancelling Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.NegNbr,cFormat) "Should Not be Less than" STRING(iMin,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW.
          RETURN "ERROR".
       END.
       IF T-SHORT.NegNbr < T-SHORT.ApplyNbr THEN DO:
          MESSAGE "Invalid Cancelling Value for:" T-SHORT.LessThan "days" SKIP(1)
                  STRING(T-SHORT.NegNbr,cFormat) "<" STRING(T-SHORT.ApplyNbr,cFormat) SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "ENTRY" TO PER-BRW.
          RETURN "ERROR".
       END.
       ASSIGN cIssuing = cIssuing       + "," + TRIM(STRING(T-SHORT.ApplyNbr))
              cCancelling = cCancelling + "," + TRIM(STRING(T-SHORT.NegNbr))
              LI_Work = T-SHORT.ApplyNbr
              iWork   = T-SHORT.NegNbr.
   END.
   ASSIGN cIssuing = SUBSTR(cIssuing,2)
          cCancelling = SUBSTR(cCancelling,2).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


