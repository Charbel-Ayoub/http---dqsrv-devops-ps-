&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\gvoldisc.w
      PURPOSE:  Group Insurance Volume Discount Rates
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           GVOLDISC

&SCOPED-DEFINE MAIN-TABLE       GVOLDISC
&SCOPED-DEFINE MAIN-KEY         GVOLDISC.VD_Nbr
&SCOPED-DEFINE MAIN-LOG         "Treaty: " + STRING(LI_Year,"9999") + "/" + GVOLDISC.VD_Table + ":" + TRIM(STRING({&MAIN-KEY},">>>>>9"))
&SCOPED-DEFINE MAIN-WHERE       WHERE GVOLDISC.GT_Year = LI_Year AND GVOLDISC.VD_Table = LC_Benefit
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_BenDesc LC_PrevNbr LC_PrevRate LC_NextNbr LC_NextRate LI_TTYear1
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          GVOLDISC.VD_Rate
&SCOPED-DEFINE M-DEL-MSG        " Treaty: " + STRING(LI_Year,"9999") SKIP ~
                                "Benefit: " + LC_BenDesc SKIP ~
                                "  Range: " + TRIM(STRING({&MAIN-KEY},">>>,>>9")) SKIP(1) ~
                                "Proceed with DELETE"
/* &SCOPED-DEFINE BUTTONS-2     */
/* &SCOPED-DEFINE BUT2-LIST     */

/*&SCOPED-DEFINE MAIN-VALIDATE     */
&SCOPED-DEFINE MANDATORY-LIST    VD_Nbr
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */

/* PARAMETERS DEFINITIONS:                                              */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER TTY_Year LIKE GRPTTY.GT_Year NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR TTY_Year LIKE GRPTTY.GT_Year NO-UNDO.
      TTY_Year = 1996.
   END.
&ENDIF

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "#Risks,1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_BnfList  AS CHAR NO-UNDO.
DEF VAR LC_BnfCodes AS CHAR NO-UNDO.
DEF VAR LC_Benefit  AS CHAR NO-UNDO.
DEF VAR LD_PrevNbr  LIKE GVOLDISC.VD_Nbr  NO-UNDO.
DEF VAR LD_PrevRate LIKE GVOLDISC.VD_Rate NO-UNDO.
DEF VAR LD_NextNbr  LIKE GVOLDISC.VD_Nbr  NO-UNDO.
DEF VAR LD_NextRate LIKE GVOLDISC.VD_Rate NO-UNDO.
DEF VAR LL_Current  AS LOG  NO-UNDO.
DEF VAR LD_CurNbr   LIKE GVOLDISC.VD_Nbr  NO-UNDO.
DEF VAR LD_CurRate  LIKE GVOLDISC.VD_Rate NO-UNDO.
DEF VAR LI_Year     LIKE GRPTTY.GT_Year NO-UNDO.
ASSIGN LI_Year    = TTY_Year
       LC_BnfList = ""
       LC_BnfCodes = "".
FOR EACH CODES WHERE CODES.Tbl_Name = "_GRP-VOLDISC" NO-LOCK:
    ASSIGN LC_BnfCodes = LC_BnfCodes + "," + CODES.Code
           LC_BnfList  = LC_BnfList  + "," + CODES.Eng_Full.
END.
ASSIGN LC_BnfCodes = SUBSTR(LC_BnfCodes,2)
       LC_BnfList  = SUBSTR(LC_BnfList,2)
       LC_Benefit = ENTRY(1, LC_BnfCodes).

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GVOLDISC

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GVOLDISC.VD_Nbr GVOLDISC.VD_Rate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GVOLDISC ~
      WHERE GVOLDISC.GT_Year = LI_Year ~
AND GVOLDISC.VD_Table = LC_Benefit ~
  NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GVOLDISC
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GVOLDISC


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done CB_Benefits MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS LI_TTYear CB_Benefits ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 GVOLDISC.VD_Rate 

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

DEFINE VARIABLE CB_Benefits AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS COMBO-BOX INNER-LINES 8
     LIST-ITEMS "Item 1" 
     SIZE 45.6 BY 1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_TTYear AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Treaty" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 8 FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 48.4 BY 2.71.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.4 BY 1.86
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

DEFINE VARIABLE LC_BenDesc AS CHARACTER FORMAT "X(40)":U 
     LABEL "For" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 53.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_NextNbr AS CHARACTER FORMAT "X(10)":U INITIAL "0" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_NextRate AS CHARACTER FORMAT "X(10)":U INITIAL "0" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_PrevNbr AS CHARACTER FORMAT "X(10)":U INITIAL "0" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_PrevRate AS CHARACTER FORMAT "X(10)":U INITIAL "0" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_TTYear1 AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Treaty" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.4 BY 1.81.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 66 BY 3.38.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 66 BY 8.86.

DEFINE RECTANGLE RECT-H1
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 52 BY .24.

DEFINE RECTANGLE RECT-H2
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 52 BY .24.

DEFINE RECTANGLE RECT-H3
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 52 BY .24.

DEFINE RECTANGLE RECT-H4
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 52 BY .24.

DEFINE RECTANGLE RECT-V1
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 1.2 BY 7.19.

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
      GVOLDISC SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GVOLDISC.VD_Nbr COLUMN-LABEL "#Risks Less or Equal to" FORMAT "        >>>,>>9"
            COLUMN-FGCOLOR 4
      GVOLDISC.VD_Rate COLUMN-LABEL "Apply Discount"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 47.8 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LI_TTYear1 AT ROW 1.57 COL 13 COLON-ALIGNED
     LC_BenDesc AT ROW 3.14 COL 10.2
     LC_PrevNbr AT ROW 7 COL 13.2 COLON-ALIGNED NO-LABEL
     LC_PrevRate AT ROW 7 COL 47.4 COLON-ALIGNED NO-LABEL
     GVOLDISC.VD_Nbr AT ROW 9.19 COL 13.2 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          FGCOLOR 4 
     GVOLDISC.VD_Rate AT ROW 9.19 COL 47.4 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          FGCOLOR 1 
     LC_NextNbr AT ROW 11.19 COL 13.2 COLON-ALIGNED NO-LABEL
     LC_NextRate AT ROW 11.19 COL 47.4 COLON-ALIGNED NO-LABEL
     B_OK_MAIN AT ROW 16.57 COL 4.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.57 COL 20.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 16.57 COL 39
     BN_Prev_Main AT ROW 16.57 COL 44.6
     BN_Next_Main AT ROW 16.57 COL 50.2
     BN_Last_Main AT ROW 16.57 COL 55.8
     B_HELP_MAIN AT ROW 16.57 COL 62.4 HELP
          "Help"
     RECT-17 AT ROW 1.24 COL 3.8
     RECT-4 AT ROW 4.95 COL 3.6
     "#Risks" VIEW-AS TEXT
          SIZE 8.2 BY .71 AT ROW 5.52 COL 15.2
     "Discount" VIEW-AS TEXT
          SIZE 10 BY .71 AT ROW 5.52 COL 49.4
     RECT-V1 AT ROW 6.19 COL 38.6
     RECT-H1 AT ROW 6.48 COL 13.4
     RECT-H2 AT ROW 8.48 COL 13.6
     RECT-H3 AT ROW 10.62 COL 13.6
     RECT-H4 AT ROW 12.81 COL 13.6
     RECT-1 AT ROW 16.33 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 74 BY 18.48
         FONT 8
         TITLE "Volume Discount":L.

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
         AT COL 4.81 ROW 3.38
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
     B_ORDER AT ROW 1.52 COL 49.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 55.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 61 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 66.6 HELP
          "Exit this Process"
     LI_TTYear AT ROW 1.67 COL 36 COLON-ALIGNED
     CB_Benefits AT ROW 4.62 COL 4 HELP
          "Select Group Insurance Benefit" NO-LABEL
     MAIN-BRW AT ROW 6.33 COL 2.6 HELP
          "Select Range"
     ORDER-FILL AT ROW 17.91 COL 8 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.29 COL 2.4
     MAIN-RECT AT ROW 3.48 COL 2.4
     "Volume Discount for:" VIEW-AS TEXT
          SIZE 23.6 BY .71 AT ROW 3.76 COL 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 74 BY 18.47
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
         TITLE              = "Treaty Group Ins. Volume Discount"
         COLUMN             = 33
         ROW                = 3.67
         HEIGHT             = 18.48
         WIDTH              = 74
         MAX-HEIGHT         = 18.48
         MAX-WIDTH          = 74
         VIRTUAL-HEIGHT     = 18.48
         VIRTUAL-WIDTH      = 74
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
/* BROWSE-TAB MAIN-BRW CB_Benefits MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GVOLDISC-MAIN".

/* SETTINGS FOR COMBO-BOX CB_Benefits IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN LI_TTYear IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GVOLDISC-FORM".

/* SETTINGS FOR FILL-IN LC_BenDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_NextNbr IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_NextRate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PrevNbr IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PrevRate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_TTYear1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GVOLDISC.VD_Rate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "ORDER-HELP".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GVOLDISC"
     _Options          = "NO-LOCK"
     _Where[1]         = "GVOLDISC.GT_Year = LI_Year
AND GVOLDISC.VD_Table = LC_Benefit
 "
     _FldNameList[1]   > ims.GVOLDISC.VD_Nbr
"GVOLDISC.VD_Nbr" "#Risks Less or Equal to" "        >>>,>>9" "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.GVOLDISC.VD_Rate
"GVOLDISC.VD_Rate" "Apply Discount" ? "decimal" ? ? ? ? ? ? no ?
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Volume Discount */
DO:
   ASSIGN LL_WORK = RECT-H1:MOVE-TO-BOTTOM()
          LL_WORK = RECT-H2:MOVE-TO-BOTTOM()
          LL_WORK = RECT-H3:MOVE-TO-BOTTOM()
          LL_WORK = RECT-H4:MOVE-TO-BOTTOM()
          LL_WORK = RECT-V1:MOVE-TO-TOP()
          LL_WORK = RECT-H2:MOVE-TO-TOP()
          LL_WORK = RECT-H4:MOVE-TO-TOP().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Volume Discount */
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


&Scoped-define SELF-NAME CB_Benefits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Benefits MAIN-WIN
ON VALUE-CHANGED OF CB_Benefits IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_Benefits, LC_BnfList)
          LC_WORK = ENTRY(LI_WORK, LC_BnfCodes)
          LC_BenDesc = ENTRY(LI_Work, LC_BnfList).
   IF LC_WORK <> LC_Benefit THEN DO:
      ASSIGN LC_Benefit = LC_Work.
      CLOSE QUERY MAIN-BRW.
      OPEN QUERY MAIN-BRW
             FOR EACH GVOLDISC
                     {&MAIN-WHERE} NO-LOCK.
      GET FIRST MAIN-BRW.
      IF AVAILABLE {&MAIN-TABLE} THEN DO:
         MAIN-REC = RECID({&MAIN-TABLE}).
         REPOSITION MAIN-BRW TO RECID(MAIN-REC).
      END.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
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
   ASSIGN CB_Benefits:INNER-LINES = 8.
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
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LL_CURRENT = True
             LD_CurNbr  = GVOLDISC.VD_Nbr
             LD_CurRate = GVOLDISC.VD_Rate.
      RUN GET-BORDERS.
   END.
   ELSE ASSIGN LL_Current  = False
               LC_PrevNbr  = ""
               LC_PrevRate = ""
               LD_PrevNbr  = 0
               LD_PrevRate = 0.00
               LC_NextNbr  = ""
               LC_NextRate = ""
               LD_NextNbr  = 1000000
               LD_NextRate = 100.00.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GVOLDISC.VD_Nbr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GVOLDISC.VD_Nbr MAIN-WIN
ON LEAVE OF GVOLDISC.VD_Nbr IN FRAME MAIN-UPDATE-FRAME /* #Risks */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE     MAIN-BUFFER.GT_Year = LI_Year AND MAIN-BUFFER.VD_Table = LC_Benefit AND MAIN-BUFFER.VD_Nbr = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= LD_PrevNbr OR
      {&SELF-NAME} >= LD_NextNbr THEN
      {incl\MsgRNA.i "RI0802"}
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GVOLDISC.VD_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GVOLDISC.VD_Rate MAIN-WIN
ON LEAVE OF GVOLDISC.VD_Rate IN FRAME MAIN-UPDATE-FRAME /* Discount */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= LD_PrevRate OR
      {&SELF-NAME} >= LD_NextRate THEN
      {incl\MsgRNA.i "RI0803"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN CB_Benefits:LIST-ITEMS = LC_BnfList
       CB_Benefits = ENTRY(1, LC_BnfList)
       LC_Benefit = ENTRY(1, LC_BnfCodes)
       LC_BenDesc = ENTRY(1, LC_BnfList)
       LI_TTYear  = LI_Year
       LI_TTYear1 = LI_Year.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
Assign MAIN-WIN = WIN-HANDLE.            /* DO NOT REMOVE */
&ENDIF

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\gvoldisc.msc}             /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY LI_TTYear CB_Benefits ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         CB_Benefits MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LI_TTYear1 LC_BenDesc LC_PrevNbr LC_PrevRate LC_NextNbr LC_NextRate 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE GVOLDISC THEN 
    DISPLAY GVOLDISC.VD_Nbr GVOLDISC.VD_Rate 
      WITH FRAME MAIN-UPDATE-FRAME.
  ENABLE RECT-V1 RECT-H1 RECT-H2 GVOLDISC.VD_Nbr GVOLDISC.VD_Rate RECT-H3 
         RECT-H4 B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET-BORDERS MAIN-WIN 
PROCEDURE GET-BORDERS :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
      FIND LAST MAIN-BUFFER WHERE  MAIN-BUFFER.GT_Year  = LI_Year
                               AND MAIN-BUFFER.VD_Table = LC_Benefit 
                               AND MAIN-BUFFER.VD_Nbr < GVOLDISC.VD_Nbr
                                NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER 
         THEN ASSIGN LC_PrevNbr  = TRIM(STRING(MAIN-BUFFER.VD_Nbr, ">>>,>>9"))
                     LD_PrevNbr  = MAIN-BUFFER.VD_Nbr
                     LC_PrevRate = TRIM(STRING(MAIN-BUFFER.VD_Rate, ">>9.99 %"))
                     LD_PrevRate = MAIN-BUFFER.VD_Rate.
         ELSE ASSIGN LC_PrevNbr  = ""
                     LC_PrevRate = ""
                     LD_PrevRate = 0.00.

      FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.GT_Year  = LI_Year
                               AND MAIN-BUFFER.VD_Table = LC_Benefit 
                               AND MAIN-BUFFER.VD_Nbr > GVOLDISC.VD_Nbr
                                NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER 
         THEN ASSIGN LC_NextNbr  = TRIM(STRING(MAIN-BUFFER.VD_Nbr, ">>>,>>9"))
                     LD_NextNbr  = MAIN-BUFFER.VD_Nbr
                     LC_NextRate = TRIM(STRING(MAIN-BUFFER.VD_Rate, ">>9.99 %"))
                     LD_NextRate = MAIN-BUFFER.VD_Rate.
         ELSE ASSIGN LC_NextNbr  = ""
                     LC_NextRate = ""
                     LD_NextRate = 100.00.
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES        incl\void.i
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


