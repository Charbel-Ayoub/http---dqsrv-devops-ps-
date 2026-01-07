&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\re\ricobrsk.w
      PURPOSE:  R/I Path Risks Relartion with Class of Business Risks
   PARAMETERS:  Input        PATH-Recid
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  July 29, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           RICOBRSK
&SCOPED-DEFINE MAIN-TABLE       RIPTHRSK
&SCOPED-DEFINE MAIN-KEY         RIPTHRSK.Class_Code
&SCOPED-DEFINE MAIN-KEY1        RIPTHRSK.Path_Seq
&SCOPED-DEFINE MAIN-KEY2        RIPTHRSK.RISK_ID
&SCOPED-DEFINE MAIN-LOG         RIPTHRSK.Class_Code + "-" + string(RIPTHRSK.Path_Seq,"999")~
 + RIPTHRSK.RISK_ID
&SCOPED-DEFINE MAIN-WHERE       WHERE RIPTHRSK.Class_Code = RIPATH.Class_Code AND ~
 RIPTHRSK.Path_Seq   = RIPATH.Path_Seq
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True    /* Do Not Change this Setting */
&SCOPED-DEFINE MAIN-DISPLAY     LC_RIPATH1 LC_Treaty1
&SCOPED-DEFINE BUTTONS-2        Bn_Exclude Bn_Include SEL_Excluded SEL_Related
/*&SCOPED-DEFINE MKL              */
&SCOPED-DEFINE MKOFF            LC_WORK = ""
&SCOPED-DEFINE M-NXT-P          SEL_EXCLUDED

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER PATH-RECID AS RECID.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR PATH-RECID AS RECID NO-UNDO.
      FIND FIRST RIPATH WHERE RIPATH.Class_Code = "CAR" /* AND RIPATH.Path_Seq = 8 */
           NO-LOCK NO-ERROR.
      IF AVAILABLE RIPATH THEN PATH-RECID = RECID(RIPATH).
                          ELSE PATH-RECID = ?.
   END.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = "Path Risk ID,1".

DEF VAR LL_Fill_Again AS LOG NO-UNDO.
DEF VAR LL_CanEdit    AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES RICOBRSK COBRISK RIPTHRSK

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW RICOBRSK.Risk_No COBRISK.Risk_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH RICOBRSK ~
      WHERE RICOBRSK.Class_Code = RIPTHRSK.Class_Code ~
 AND RICOBRSK.Path_Seq = RIPTHRSK.Path_Seq ~
 AND RICOBRSK.Risk_ID = RIPTHRSK.Risk_ID NO-LOCK, ~
      EACH COBRISK OF RICOBRSK NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW RICOBRSK COBRISK
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW RICOBRSK


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW RIPTHRSK.Risk_ID RIPTHRSK.Descr 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH RIPTHRSK ~
      WHERE RIPTHRSK.Class_Code = RIPATH.Class_Code ~
 AND RIPTHRSK.Path_Seq = RIPATH.Path_Seq NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW RIPTHRSK
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW RIPTHRSK


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS RIPATH.PathType RIPATH.ActivePath 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES RIPATH
&Scoped-define FIRST-ENABLED-TABLE RIPATH
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW CHILD-BRW SEL_RiskNos 
&Scoped-Define DISPLAYED-FIELDS RIPATH.RIPathName RIPATH.PathType ~
RIPATH.HeaderName RIPATH.ActivePath 
&Scoped-Define DISPLAYED-OBJECTS LC_RIPATH LC_CoBDesc SEL_RiskNos 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 SEL_RiskNos 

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

DEFINE VARIABLE LC_CoBDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40 BY 1.05 TOOLTIP "Class of Business"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ExclRisk AS CHARACTER FORMAT "X(50)" 
     LABEL "Excluded Risk Description" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 72.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LC_RIPATH AS CHARACTER FORMAT "X(256)":U 
     LABEL "R/I Path" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.8 BY 1.24
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 128.4 BY 1.86.

DEFINE VARIABLE SEL_RiskNos AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     LIST-ITEMS "9999" 
     SIZE 10.8 BY 12.91
     BGCOLOR 15 FGCOLOR 4 .

DEFINE BUTTON Bn_Exclude 
     LABEL "E&xclude >>":L 
     SIZE 12 BY 1.24
     FONT 4.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON Bn_Include 
     LABEL "<< &Include":L 
     SIZE 12 BY 1.24
     FONT 4.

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

DEFINE VARIABLE LC_RIPATH1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Treaty1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "R/I Risk Category" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 95.2 BY 1.05 TOOLTIP "R/I Path Risk ID and Description"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE RIPATH-NAME1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 95.2 BY 1.05 TOOLTIP "R/I Path Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.4 BY 1.86.

DEFINE VARIABLE SEL_Excluded AS CHARACTER 
     VIEW-AS SELECTION-LIST MULTIPLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 57 BY 13.33 TOOLTIP "Select u/w risk(s) to Relate to Path Risk and press << Include"
     FGCOLOR 4 FONT 4.

DEFINE VARIABLE SEL_Related AS CHARACTER 
     VIEW-AS SELECTION-LIST MULTIPLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 57 BY 13.24 TOOLTIP "Select u/w risk(s) to Exclude and press Exclude >>"
     FGCOLOR 1 FONT 4.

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
DEFINE QUERY CHILD-BRW FOR 
      RICOBRSK, 
      COBRISK SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      RIPTHRSK SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      RICOBRSK.Risk_No COLUMN-LABEL "Risk#" FORMAT "9999" COLUMN-FGCOLOR 4
      COBRISK.Risk_Name COLUMN-LABEL "CoB u/w Risk Description"
            COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 61.6 BY 13.86
         FGCOLOR 9 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      RIPTHRSK.Risk_ID COLUMN-LABEL "ID#" COLUMN-FGCOLOR 4
      RIPTHRSK.Descr COLUMN-LABEL "R/I Path Risk Description" FORMAT "X(45)"
            COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 53.8 BY 13.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_RIPATH1 AT ROW 1.14 COL 2.4 NO-LABEL
     RIPATH-NAME1 AT ROW 1.14 COL 20.6 COLON-ALIGNED NO-LABEL
     LC_Treaty1 AT ROW 2.29 COL 2.8
     SEL_Related AT ROW 4.67 COL 2.2 HELP
          "Select u/w risks to Exclude from Path Risk & press Exclude >>" NO-LABEL
     SEL_Excluded AT ROW 4.67 COL 72.6 HELP
          "Select u/w risks to Relate to Path Risk & press << Include" NO-LABEL
     Bn_Include AT ROW 9.52 COL 60 HELP
          "Include Selected U/W Risks to R/I Path Risk"
     Bn_Exclude AT ROW 11.57 COL 60 HELP
          "Exclude Selected U/W Risks from R/I Path Risk"
     B_OK_MAIN AT ROW 18.71 COL 3 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.71 COL 19 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.71 COL 99.2
     BN_Prev_Main AT ROW 18.71 COL 104.8
     BN_Next_Main AT ROW 18.71 COL 110.4
     BN_Last_Main AT ROW 18.71 COL 116
     B_HELP_MAIN AT ROW 18.71 COL 122.8 HELP
          "Help"
     "Already Related U/W Risks" VIEW-AS TEXT
          SIZE 37 BY 1.05 AT ROW 3.48 COL 1.8
          FGCOLOR 1 FONT 23
     "Not yet Related U/W Risks (Excluded)" VIEW-AS TEXT
          SIZE 51.6 BY 1.05 AT ROW 3.48 COL 72.6
          FGCOLOR 4 FONT 23
     RECT-8 AT ROW 18.48 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 130.2 BY 20.81
         FONT 8
         TITLE "Relating Class of Business U/w Risks to R/I Path Risk Category":L.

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
         AT COL 29 ROW 3.91
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.33 COL 3.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.33 COL 9.2 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.33 COL 14.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.33 COL 20.4 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.33 COL 106.6 HELP
          "Change Order"
     B_Reports AT ROW 1.33 COL 112.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.33 COL 117.8 HELP
          "Help"
     Btn_Done AT ROW 1.33 COL 123.4 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.38 COL 101.6 COLON-ALIGNED NO-LABEL
     LC_RIPATH AT ROW 3.05 COL 2.8
     RIPATH.RIPathName AT ROW 3.05 COL 27.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 83 BY 1.05 TOOLTIP "R/I Path Name"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     RIPATH.PathType AT ROW 3.1 COL 113.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standalone", "1":U,
"Header", "2":U,
"Child", "3":U
          SIZE 15.2 BY 2.29 TOOLTIP "Path type"
          FGCOLOR 4 FONT 4
     RIPATH.HeaderName AT ROW 4.29 COL 10 COLON-ALIGNED
          LABEL "Header"
          VIEW-AS FILL-IN NATIVE 
          SIZE 60.2 BY 1.05 TOOLTIP "Header Path"
          BGCOLOR 7 FGCOLOR 11 FONT 4
     LC_CoBDesc AT ROW 4.29 COL 70.6 COLON-ALIGNED NO-LABEL
     RIPATH.ActivePath AT ROW 5.52 COL 113.6
          VIEW-AS TOGGLE-BOX
          SIZE 10.6 BY .86 TOOLTIP "R/I Path is Active?"
          FGCOLOR 3 FONT 4
     MAIN-BRW AT ROW 6.57 COL 2 HELP
          "R/I Path Defined Risk Categories"
     CHILD-BRW AT ROW 6.57 COL 56.2 HELP
          "Class of Bus. u/w Risks related to selected R/I Risk Category"
     SEL_RiskNos AT ROW 7.57 COL 118.2 HELP
          "Class of Business u/w Risks Excluded from R/I Path" NO-LABEL
     LC_ExclRisk AT ROW 20.62 COL 54.2 COLON-ALIGNED HELP
          "Risk Name"
     TOOLBAR-RECT AT ROW 1.1 COL 2
     "R/I Path Risk Categories" VIEW-AS TEXT
          SIZE 33.8 BY .91 AT ROW 5.57 COL 2
          FGCOLOR 1 FONT 23
     "Class of Business Related Risks" VIEW-AS TEXT
          SIZE 43.6 BY .91 AT ROW 5.57 COL 56.2
          FGCOLOR 9 FONT 23
     "Excluded" VIEW-AS TEXT
          SIZE 12.4 BY .86 AT ROW 6.57 COL 118.2
          FGCOLOR 4 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 130.2 BY 20.81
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
         TITLE              = "R/I Path Risks Relation with Class of Business u/w Risks"
         COLUMN             = 17.6
         ROW                = 2.95
         HEIGHT             = 20.81
         WIDTH              = 130.2
         MAX-HEIGHT         = 20.81
         MAX-WIDTH          = 130.2
         VIRTUAL-HEIGHT     = 20.81
         VIRTUAL-WIDTH      = 130.2
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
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
/* BROWSE-TAB MAIN-BRW TEXT-4 MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "RICOBRSK-MAIN".

/* SETTINGS FOR FILL-IN RIPATH.HeaderName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_CoBDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ExclRisk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ExclRisk:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_RIPATH IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN RIPATH.RIPathName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL_RiskNos IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "RICOBRSK-FORM".

/* SETTINGS FOR FILL-IN LC_RIPATH1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Treaty1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN RIPATH-NAME1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.RICOBRSK,ims.COBRISK OF ims.RICOBRSK"
     _Options          = "NO-LOCK"
     _Where[1]         = "RICOBRSK.Class_Code = RIPTHRSK.Class_Code
 AND RICOBRSK.Path_Seq = RIPTHRSK.Path_Seq
 AND RICOBRSK.Risk_ID = RIPTHRSK.Risk_ID"
     _FldNameList[1]   > ims.RICOBRSK.Risk_No
"RICOBRSK.Risk_No" "Risk#" "9999" "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.COBRISK.Risk_Name
"COBRISK.Risk_Name" "CoB u/w Risk Description" ? "character" ? ? 4 15 4 ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.RIPTHRSK"
     _Options          = "NO-LOCK"
     _Where[1]         = "RIPTHRSK.Class_Code = RIPATH.Class_Code
 AND RIPTHRSK.Path_Seq = RIPATH.Path_Seq"
     _FldNameList[1]   > ims.RIPTHRSK.Risk_ID
"RIPTHRSK.Risk_ID" "ID#" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.RIPTHRSK.Descr
"RIPTHRSK.Descr" "R/I Path Risk Description" "X(45)" "character" ? ? 4 15 1 ? no ?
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Relating Class of Business U/w Risks to R/I Path Risk Category */
DO:
   DISPLAY SEL_Excluded
           SEL_Related
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Relating Class of Business U/w Risks to R/I Path Risk Category */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.ActivePath
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.ActivePath MAIN-WIN
ON VALUE-CHANGED OF RIPATH.ActivePath IN FRAME MAIN-FRAME /* Active */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Bn_Exclude
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Exclude MAIN-WIN
ON CHOOSE OF Bn_Exclude IN FRAME MAIN-UPDATE-FRAME /* Exclude >> */
DO:
   DEF VAR i         AS INT     NO-UNDO.
   DEF VAR Nbr-Sel   AS INT     NO-UNDO.
   DEF VAR LI_RiskNo AS INT     NO-UNDO.
   Assign Nbr-Sel  = 0.
   RISK-EXCLUDE:
   DO TRANSACTION:
      DO i = 1 TO SEL_Related:NUM-ITEMS 
         ON ERROR  UNDO, LEAVE RISK-EXCLUDE
         ON ENDKEY UNDO, LEAVE RISK-EXCLUDE:

         IF SEL_Related:IS-SELECTED(i) THEN  DO:
            Assign Nbr-Sel   = Nbr-Sel + 1
                   LI_RiskNo = INTEGER(substr(SEL_Related:ENTRY(i),1,4)).
            FIND RICOBRSK WHERE RICOBRSK.Class_Code = RIPATH.Class_Code
                            AND RICOBRSK.Path_Seq   = RIPATH.Path_Seq
                            AND RICOBRSK.RISK_NO    = LI_RiskNo
                            AND RICOBRSK.RISK_ID    = RIPTHRSK.RISK_ID
                          EXCLUSIVE NO-WAIT.
            IF NOT AVAILABLE RICOBRSK THEN DO:
               RUN AppMsg IN DQ-LIB1 ("RI0012", "I", OUTPUT LC_WORK).
               Nbr-Sel = 0.
               UNDO, LEAVE RISK-EXCLUDE.
            END.
            DELETE RICOBRSK.
         END.
      END.
      DO i =SEL_Related:NUM-ITEMS TO 1 BY -1:
         IF SEL_Related:IS-SELECTED(i) THEN  DO:
            Assign LL_WORK   = SEL_Excluded:ADD-LAST(SEL_Related:ENTRY(i))
                   LL_WORK   = 
                     SEL_RiskNos:ADD-LAST(substr(SEL_Related:ENTRY(i),1,4)) 
                                 IN FRAME MAIN-FRAME
                   LL_WORK   = SEL_Related:DELETE(i).
         END.     
      END.
   END.
   IF Nbr-Sel = 0 THEN DO:
      MESSAGE IF SEL_Related:NUM-ITEMS > 0 
                 THEN "No Risk is Selected to be Excluded!"
                 ELSE "There is no Risk to Exclude"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ELSE
      DISPLAY SEL_Excluded
              SEL_Related
         WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
   APPLY "ENTRY" TO SEL_Related.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Include
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Include MAIN-WIN
ON CHOOSE OF Bn_Include IN FRAME MAIN-UPDATE-FRAME /* << Include */
DO:
   DEF VAR i         AS INT     NO-UNDO.
   DEF VAR Nbr-Sel   AS INT     NO-UNDO.
   DEF VAR LI_RiskNo AS INT     NO-UNDO.
   Assign Nbr-Sel  = 0.
   RISK-INCLUDE:
   DO TRANSACTION:
      DO i = 1 TO SEL_Excluded:NUM-ITEMS 
         ON ERROR  UNDO, LEAVE RISK-INCLUDE
         ON ENDKEY UNDO, LEAVE RISK-INCLUDE:

         IF SEL_Excluded:IS-SELECTED(i) THEN  DO:
            Assign Nbr-Sel   = Nbr-Sel + 1
                   LI_RiskNo = INTEGER(substr(SEL_Excluded:ENTRY(i),1,4)).
            CREATE RICOBRSK.
            Assign RICOBRSK.Class_Code = RIPATH.Class_Code
                   RICOBRSK.Path_Seq   = RIPATH.Path_Seq
                   RICOBRSK.RISK_NO    = LI_RiskNo
                   RICOBRSK.RISK_ID    = RIPTHRSK.RISK_ID.
         END.
      END.
      DO i = SEL_Excluded:NUM-ITEMS TO 1 BY -1:
         IF SEL_Excluded:IS-SELECTED(i) THEN  DO:
            Assign LL_WORK   = SEL_Related:ADD-LAST(SEL_Excluded:ENTRY(i))
                   LL_WORK   = SEL_RiskNos:DELETE(i) IN FRAME MAIN-FRAME
                   LL_WORK   = SEL_Excluded:DELETE(i).
         END.
      END.
   END.
   IF Nbr-Sel = 0 THEN DO:
      MESSAGE IF SEL_Excluded:NUM-ITEMS > 0 
                 THEN "No Risk is Selected to be Included!"
                 ELSE "There is no Risk to Include"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ELSE
      DISPLAY SEL_Excluded
              SEL_Related
         WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
   APPLY "ENTRY" TO SEL_Excluded.     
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
   {incl\TM-KCLM.i}
   Assign LL_Fill_Again = True.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
/*
   &SCOPED-DEFINE M-MSG      "Treaty a/c: " + string({&MAIN-KEY3},"9") SKIP(1) ~
                             "Proceed with DELETE"
    {incl\TM-Del.i}
  
   &UNDEFINE M-MSG
*/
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
      ASSIGN SEL_Related:SENSITIVE  = yes
             SEL_Excluded:SENSITIVE = yes.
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


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   Assign B_Open:SENSITIVE = no
          B_Edit:SENSITIVE = no
          LC_ExclRisk:VISIBLE = no.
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
   ASSIGN LC_ExclRisk:VISIBLE = no.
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
   ASSIGN B_Add:SENSITIVE    = no
          B_Delete:SENSITIVE = no
          B_Edit:SENSITIVE   = (ENTRY(1,B_Open:PRIVATE-DATA) = "1"). 
   IF INDEX("234", RIPATH.Path_Status) > 0 THEN 
      B_Edit:SENSITIVE = LL_CanEdit.

   IF LL_Fill_Again THEN RUN Fill_Excluded.
   
   IF AVAILABLE RIPTHRSK THEN DO:
      OPEN QUERY CHILD-BRW 
           FOR EACH RICOBRSK
                       WHERE RICOBRSK.Class_Code = RIPTHRSK.Class_Code
                         AND RICOBRSK.Path_Seq = RIPTHRSK.Path_Seq
                         AND RICOBRSK.Risk_ID = RIPTHRSK.Risk_ID NO-LOCK,
               EACH COBRISK OF RICOBRSK NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.PathType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.PathType MAIN-WIN
ON VALUE-CHANGED OF RIPATH.PathType IN FRAME MAIN-FRAME /* Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SEL_Excluded
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_Excluded MAIN-WIN
ON ENTRY OF SEL_Excluded IN FRAME MAIN-UPDATE-FRAME
DO:
   Assign Bn_Include:SENSITIVE = (LC_Action <> "View")
          Bn_Exclude:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL_Related
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_Related MAIN-WIN
ON ENTRY OF SEL_Related IN FRAME MAIN-UPDATE-FRAME
DO:
   Assign Bn_Include:SENSITIVE = no
          Bn_Exclude:SENSITIVE = (LC_Action <> "View").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME SEL_RiskNos
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_RiskNos MAIN-WIN
ON ENTRY OF SEL_RiskNos IN FRAME MAIN-FRAME
DO:
   Assign B_Open:SENSITIVE = no
          B_Edit:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_RiskNos MAIN-WIN
ON VALUE-CHANGED OF SEL_RiskNos IN FRAME MAIN-FRAME
DO:
   FIND COBRISK WHERE COBRISK.Class_Code = RIPATH.Class_Code
                  AND COBRISK.Risk_No    = INTEGER(SEL_RiskNos:SCREEN-VALUE)
                   NO-LOCK NO-ERROR.
   IF AVAILABLE COBRISK THEN
      LC_ExclRisk = COBRISK.Risk_Name.
   ELSE
      LC_ExclRisk = "*** Error - Risk Not Found ***".
   DISPLAY LC_ExclRisk
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND RIPATH WHERE RECID(RIPATH) = PATH-RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".

RUN lib\GetClass.p(RIPATH.Class_Code, no, OUTPUT LC_CoBDesc).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_RIPATH     = RIPATH.Class_Code + "-" + string(RIPATH.Path_Seq,"999")
       LC_RIPATH1    = LC_RIPATH
       RIPATH-NAME1  = RIPATH.RIPathName
       LL_Fill_Again = yes.

RUN lib\CanDoIt.p  ("RIPATH", "EditLocked", OUTPUT LL_CanEdit).

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\ricobrsk.msc}               /* RICOBRSK Table SPECIAL Code */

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
  DISPLAY LC_RIPATH LC_CoBDesc SEL_RiskNos 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.RIPathName RIPATH.PathType RIPATH.HeaderName RIPATH.ActivePath 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         RIPATH.PathType RIPATH.ActivePath MAIN-BRW CHILD-BRW SEL_RiskNos 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_RIPATH1 RIPATH-NAME1 LC_Treaty1 SEL_Related SEL_Excluded 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE SEL_Related SEL_Excluded Bn_Include Bn_Exclude RECT-8 B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Excluded MAIN-WIN 
PROCEDURE Fill_Excluded :
/* -----------------------------------------------------------
   Purpose:  Fill Excluded COB Risks
-------------------------------------------------------------*/
   Assign SEL_Excluded:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = ""
          SEL_RiskNos:LIST-ITEMS  IN FRAME MAIN-FRAME        = "".
   FOR EACH COBRISK WHERE COBRISK.Class_Code = RIPATH.Class_Code NO-LOCK:
    IF NOT CAN-FIND(RICOBRSK 
                         WHERE RICOBRSK.Class_Code = RIPATH.Class_Code
                           AND RICOBRSK.Path_Seq   = RIPATH.Path_Seq
                           AND RICOBRSK.Risk_No    = COBRISK.Risk_No) THEN
       Assign LL_WORK = 
                 SEL_Excluded:ADD-LAST(string(COBRISK.Risk_No, "9999") + 
                      " - " + REPLACE(COBRISK.Risk_Name,"," , " ")) IN FRAME MAIN-UPDATE-FRAME
              LL_WORK = SEL_RiskNos:ADD-LAST(string(COBRISK.Risk_No, "9999"))
               IN FRAME MAIN-FRAME.
   END.
   Assign LL_Fill_Again = False.
   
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
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


