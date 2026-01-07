&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\re\facult.w
      PURPOSE:  R/I Path Facultative Strategy
   PARAMETERS:  Input        PATH-Recid
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  July 12, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           FACULT
&SCOPED-DEFINE MAIN-TABLE       FACULT
&SCOPED-DEFINE MAIN-KEY         FACULT.Class_Code
&SCOPED-DEFINE MAIN-KEY1        FACULT.PIN
&SCOPED-DEFINE MAIN-KEY2        
&SCOPED-DEFINE MAIN-LOG         FACULT.Class_Code + "-" + trim(string(FACULT.PIN,">>>>>>>9"))
&SCOPED-DEFINE MAIN-WHERE       WHERE FACULT.Class_Code = P_Class NO-LOCK, ~
      EACH PERSONS OF FACULT NO-LOCK, EACH INSURCO OF FACULT WHERE INSURCO.Cede = TRUE
&SCOPED-DEFINE MAIN-BY-1        BY INSURCO.CessionGroup BY INSURCO.CessionOrder BY INSURCO.TotBalance
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_RIPATH1 RIPATH-NAME1 LC_Treaty1 SEC_NAME Prv_TotPrem Tot_Prem LC_Note1 LC_CessionGroup LI_CessionOrder
&SCOPED-DEFINE MKL              {&MAIN-KEY1}
&SCOPED-DEFINE M-DEL-MSG        "Reinsurer: " + string({&MAIN-KEY1},">>>>>>>9") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY1}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          FACULT.Max_SAR

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER P_Class    AS CHAR  NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
   DO:
      DEF VAR P_Class   AS CHAR  NO-UNDO.
      FIND CLOFBUS WHERE CLOFBUS.Class_Code = ? NO-LOCK NO-ERROR.
      IF AVAILABLE CLOFBUS THEN P_Class = CLOFBUS.Class_Code.
                           ELSE P_Class = "".
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0            /* 2 Indexes */
       LC_ORDLST_MAIN        = ",".

DEF VAR LC_CLOFBUS     AS CHAR NO-UNDO.
DEF VAR LC_CLASS_CODES AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ims.FACULT ims.PERSONS ims.INSURCO

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ims.INSURCO.CessionGroup ~
ims.INSURCO.CessionOrder ims.INSURCO.TotBalance ims.FACULT.PIN ~
(PERSONS.FirstName +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) ~
ims.FACULT.Tot_Prem 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.FACULT ~
      WHERE FACULT.Class_Code = P_Class ~
 NO-LOCK, ~
      EACH ims.PERSONS OF ims.FACULT NO-LOCK, ~
      EACH ims.INSURCO OF ims.FACULT NO-LOCK ~
    BY ims.INSURCO.CessionGroup ~
       BY ims.INSURCO.CessionOrder ~
        BY ims.INSURCO.TotBalance
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.FACULT ~
      WHERE FACULT.Class_Code = P_Class ~
 NO-LOCK, ~
      EACH ims.PERSONS OF ims.FACULT NO-LOCK, ~
      EACH ims.INSURCO OF ims.FACULT NO-LOCK ~
    BY ims.INSURCO.CessionGroup ~
       BY ims.INSURCO.CessionOrder ~
        BY ims.INSURCO.TotBalance.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.FACULT ims.PERSONS ims.INSURCO
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.FACULT
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW ims.PERSONS
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW ims.INSURCO


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done CB_CLOFBUS MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS ims.FACULT.Max_SAR ims.FACULT.Prv_TotPrem ~
ims.FACULT.Max_Cession ims.FACULT.Min_Premium ims.FACULT.ComRate 
&Scoped-define DISPLAYED-TABLES ims.FACULT
&Scoped-define FIRST-DISPLAYED-TABLE ims.FACULT
&Scoped-Define DISPLAYED-OBJECTS LC_Treaty CB_CLOFBUS LC_Note 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Treaty LC_Note ORDER-FILL ims.FACULT.Max_SAR ~
ims.FACULT.Prv_TotPrem ims.FACULT.Max_Cession ims.FACULT.Min_Premium ~
ims.FACULT.ComRate 
&Scoped-define List-2 ims.FACULT.Max_SAR ims.FACULT.Max_Cession ~
ims.FACULT.Min_Premium ims.FACULT.ComRate 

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
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_CLOFBUS AS CHARACTER FORMAT "X(256)":U 
     LABEL "Class of Business" 
     VIEW-AS COMBO-BOX INNER-LINES 15
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 47.2 BY 1.05 TOOLTIP "Select Class of Business"
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_Note AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Treaty AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41 BY 1.38
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 4.2 BY 1.05
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 1.86.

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

DEFINE VARIABLE LC_CessionGroup AS CHARACTER FORMAT "X(8)" 
     LABEL "Group" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Note1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIPATH1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Class" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.2 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Treaty1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 81.2 BY 1.24
     BGCOLOR 9 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_CessionOrder AS INTEGER FORMAT "99" INITIAL 0 
     LABEL "Order" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE RIPATH-NAME1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 75 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE SEC_NAME AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 84.8 BY 1.86
     BGCOLOR 9 .

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.4 BY 1.86.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.2 BY 2.81.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 38.6 BY 2.48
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
      ims.FACULT, 
      ims.PERSONS, 
      ims.INSURCO SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ims.INSURCO.CessionGroup COLUMN-LABEL "Grp" FORMAT "X(1)":U
            COLUMN-FGCOLOR 4
      ims.INSURCO.CessionOrder COLUMN-LABEL "Ord" FORMAT "99":U
            COLUMN-FGCOLOR 4
      ims.INSURCO.TotBalance COLUMN-LABEL "Balance/USD" FORMAT "->>>,>>>,>>>":U
      ims.FACULT.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U COLUMN-FGCOLOR 4
      (PERSONS.FirstName +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) COLUMN-LABEL "Full Name" FORMAT "x(65)":U
            COLUMN-FONT 4
      ims.FACULT.Tot_Prem COLUMN-LABEL "Total Ceded" FORMAT ">>>,>>>,>>>":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 117 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_RIPATH1 AT ROW 1.29 COL 18.6 COLON-ALIGNED
     RIPATH-NAME1 AT ROW 1.29 COL 28.2 COLON-ALIGNED NO-LABEL
     LC_Treaty1 AT ROW 2.81 COL 20.2 COLON-ALIGNED NO-LABEL
     ims.FACULT.PIN AT ROW 4.52 COL 18.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 4 
     SEC_NAME AT ROW 4.52 COL 34.2 COLON-ALIGNED NO-LABEL
     LC_CessionGroup AT ROW 5.57 COL 18.6 COLON-ALIGNED HELP
          "Group Code for Facultative Cessions"
     LI_CessionOrder AT ROW 5.57 COL 34.2 COLON-ALIGNED HELP
          "Cession Order within a Group"
     LC_Note1 AT ROW 5.57 COL 52.2 NO-LABEL
     ims.FACULT.Max_SAR AT ROW 6.62 COL 18.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.FACULT.Max_Cession AT ROW 6.62 COL 50 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.FACULT.Min_Premium AT ROW 6.62 COL 86 COLON-ALIGNED
          LABEL "Min.Prem"
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.FACULT.ComRate AT ROW 7.67 COL 18.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.FACULT.Tot_Prem AT ROW 11.43 COL 50.2 COLON-ALIGNED
          LABEL "Ceded Prem."
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 8 FGCOLOR 4 
     ims.FACULT.Prv_TotPrem AT ROW 11.43 COL 69 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 8 FGCOLOR 4 
     B_OK_MAIN AT ROW 19.29 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.29 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.29 COL 73.8
     BN_Prev_Main AT ROW 19.29 COL 79.4
     BN_Next_Main AT ROW 19.29 COL 85
     BN_Last_Main AT ROW 19.29 COL 90.6
     B_HELP_MAIN AT ROW 19.29 COL 97.4 HELP
          "Help"
     RECT-8 AT ROW 19 COL 2.8
     RECT-9 AT ROW 9.95 COL 33.4
     RECT-22 AT ROW 2.48 COL 20.4
     "Total Ceded Business" VIEW-AS TEXT
          SIZE 30.2 BY 1.24 AT ROW 9.38 COL 47
          FGCOLOR 0 FONT 23
     "This Year" VIEW-AS TEXT
          SIZE 11.4 BY .67 AT ROW 10.62 COL 52
     "Previous Year" VIEW-AS TEXT
          SIZE 16 BY .67 AT ROW 10.62 COL 71
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.2 BY 21.14
         FONT 8
         TITLE "R/I Facultative Cession Strategy":L.

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.76 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.76 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.76 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.48 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 27.4 ROW 4.14
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     LC_Treaty AT ROW 1.48 COL 39.6 COLON-ALIGNED NO-LABEL
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 96.2 HELP
          "Change Order"
     B_Reports AT ROW 1.52 COL 101.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 107.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 113 HELP
          "Exit this Process"
     CB_CLOFBUS AT ROW 3.19 COL 21.6 COLON-ALIGNED HELP
          "Select Class of Business"
     LC_Note AT ROW 3.19 COL 77.8 NO-LABEL
     MAIN-BRW AT ROW 4.48 COL 2.4 HELP
          "Select Insurance co."
     ORDER-FILL AT ROW 17 COL 3.2 NO-LABEL
     ims.FACULT.Max_SAR AT ROW 16.76 COL 38 COLON-ALIGNED
          LABEL "Max. Cession % SAR" FORMAT " >>9 %"
           VIEW-AS TEXT 
          SIZE 11.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     ims.FACULT.Prv_TotPrem AT ROW 16.76 COL 97.8 COLON-ALIGNED
          LABEL "Previous Year Total Premium" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 19.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     ims.FACULT.Max_Cession AT ROW 17.43 COL 38 COLON-ALIGNED
          LABEL "Maximum Cession SAR" FORMAT " >>>,>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 24 BY .62
          BGCOLOR 7 FGCOLOR 14 
     ims.FACULT.Min_Premium AT ROW 17.43 COL 97.8 COLON-ALIGNED
          LABEL "Minimum Cession Premium" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 19.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     ims.FACULT.ComRate AT ROW 18.1 COL 97.8 COLON-ALIGNED FORMAT " >9.99 %"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 7 FGCOLOR 14 
     TOOLBAR-RECT AT ROW 1.24 COL 2.6
     "Note: Balance USD is current year balance between Ceded and Accepted Business" VIEW-AS TEXT
          SIZE 82.4 BY .71 AT ROW 21.24 COL 2.2
          FGCOLOR 9 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.2 BY 21.14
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
         TITLE              = "R/I Facultative Cessions Strategy"
         COLUMN             = 11
         ROW                = 2.57
         HEIGHT             = 21.14
         WIDTH              = 122.4
         MAX-HEIGHT         = 21.14
         MAX-WIDTH          = 122.4
         VIRTUAL-HEIGHT     = 21.14
         VIRTUAL-WIDTH      = 122.4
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Note MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "FACULT-MAIN".

/* SETTINGS FOR FILL-IN ims.FACULT.ComRate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN LC_Note IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Treaty IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ims.FACULT.Max_Cession IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ims.FACULT.Max_SAR IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ims.FACULT.Min_Premium IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ims.FACULT.Prv_TotPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "FACULT-FORM".

/* SETTINGS FOR FILL-IN ims.FACULT.ComRate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_CessionGroup IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Note1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_RIPATH1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Treaty1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_CessionOrder IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.FACULT.Max_Cession IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.FACULT.Max_SAR IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.FACULT.Min_Premium IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       ims.FACULT.PIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN ims.FACULT.Prv_TotPrem IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH-NAME1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SEC_NAME IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.FACULT.Tot_Prem IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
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
     _TblList          = "ims.FACULT,ims.PERSONS OF ims.FACULT,ims.INSURCO OF ims.FACULT"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.INSURCO.CessionGroup|yes,ims.INSURCO.CessionOrder|yes,ims.INSURCO.TotBalance|yes"
     _Where[1]         = "FACULT.Class_Code = P_Class
"
     _FldNameList[1]   > ims.INSURCO.CessionGroup
"INSURCO.CessionGroup" "Grp" ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.INSURCO.CessionOrder
"INSURCO.CessionOrder" "Ord" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.INSURCO.TotBalance
"INSURCO.TotBalance" "Balance/USD" "->>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.FACULT.PIN
"FACULT.PIN" "PIN" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(PERSONS.FirstName +  IF (TRIM(PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + PERSONS.Maiden + "")""))" "Full Name" "x(65)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.FACULT.Tot_Prem
"FACULT.Tot_Prem" "Total Ceded" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* R/I Facultative Cession Strategy */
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


&Scoped-define SELF-NAME CB_CLOFBUS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_CLOFBUS MAIN-WIN
ON VALUE-CHANGED OF CB_CLOFBUS IN FRAME MAIN-FRAME /* Class of Business */
DO:
   DEF VAR i AS INT NO-UNDO.
   Assign i = CB_CLOFBUS:LOOKUP(CB_CLOFBUS:SCREEN-VALUE)
          P_Class = ENTRY(i,LC_CLASS_CODES)
          RIPATH-NAME1 = CB_CLOFBUS:SCREEN-VALUE
          LC_RIPATH1   = P_Class.
   RUN Open_Query.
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
   {incl\TM-MNEnt.i}
   ASSIGN CB_CLOFBUS:INNER-LINES = 15.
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
   IF AVAILABLE FACULT THEN DO:
      ASSIGN LC_CessionGroup = INSURCO.CessionGroup
             LI_CessionOrder = INSURCO.CessionOrder.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.FACULT.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.FACULT.PIN MAIN-WIN
ON HELP OF ims.FACULT.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        SEC_NAME
  &SCOPED-DEFINE DISPLAY-MSG       yes
  &SCOPED-DEFINE DEF-FILTER        "I"
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE DEF-FILTER
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.FACULT.PIN MAIN-WIN
ON LEAVE OF ims.FACULT.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        SEC_NAME
  &SCOPED-DEFINE DISPLAY-MSG       yes
  &SCOPED-DEFINE MAIN-UNIQUE       MAIN-BUFFER.Class_Code = P_Class AND ~
      MAIN-BUFFER.PIN = INTEGER({&SELF-NAME}:SCREEN-VALUE)
  {incl\TM-MUniq.i}
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  FIND PERSONS WHERE PERSONS.PIN = FACULT.PIN NO-LOCK NO-ERROR.
  IF AVAILABLE PERSONS THEN DO:
     SEC_NAME:SCREEN-VALUE = {incl\FullName.i}.
     IF PERSONS.Gender <> "I" THEN DO:
        Message {incl\FullName.i} + " must be an INSURANCE Co."
           VIEW-AS ALERT-BOX.
        RETURN NO-APPLY.
     END.
     FIND INSURCO WHERE INSURCO.PIN = FACULT.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE INSURCO THEN DO:
        MESSAGE "Cannot Find Incurance Co. in Insurance Cies file"
           VIEW-AS ALERT-BOX.
        RETURN NO-APPLY.
     END.
     ASSIGN LC_CessionGroup:SCREEN-VALUE = INSURCO.CessionGroup
            LI_CessionOrder:SCREEN-VALUE = STRING(INSURCO.CessionOrder,">9").
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "Insurance Co. Status Must Be NORMAL."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN FACULT.Class_Code = P_Class.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
Assign LC_CLOFBUS     = ""
       LC_CLASS_CODES = "".
FOR EACH CLOFBUS NO-LOCK:
    ASSIGN LC_CLOFBUS     = LC_CLOFBUS     + "," + CLOFBUS.Class_Desc
           LC_CLASS_CODES = LC_CLASS_CODES + "," + CLOFBUS.Class_Code.
END.
Assign LC_CLOFBUS = SUBSTR(LC_CLOFBUS,2)
       LC_CLASS_CODES = SUBSTR(LC_CLASS_CODES,2)
       CB_CLOFBUS:LIST-ITEMS = LC_CLOFBUS.

IF P_Class = "" THEN 
   P_Class = ENTRY(1,LC_CLASS_CODES).
FIND CLOFBUS WHERE CLOFBUS.Class_Code = P_Class NO-LOCK NO-ERROR.
IF NOT AVAILABLE CLOFBUS THEN DO:
   MESSAGE LC_CLOFBUS
           P_Class.
   RETURN "ERROR".
END.

ASSIGN CB_CLOFBUS  = CLOFBUS.Class_Desc
       LC_Treaty   = " Facultative Cession Strategy"
       RIPATH-NAME1 = CLOFBUS.Class_Desc
       LC_RIPATH1   = P_Class
       LC_Treaty1   = LC_Treaty
       LC_Note  = "Note: All Amounts are in USD"
       LC_Note1 = LC_Note.
/*
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\NoWindow.i}
&ELSE
{incl\UIB_NoW.i}
&ENDIF
*/
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\facult.msc}             /* TTYSECUR Special Code */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  DISPLAY LC_Treaty CB_CLOFBUS LC_Note 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ims.FACULT THEN 
    DISPLAY ims.FACULT.Max_SAR ims.FACULT.Prv_TotPrem ims.FACULT.Max_Cession 
          ims.FACULT.Min_Premium ims.FACULT.ComRate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         CB_CLOFBUS MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_RIPATH1 RIPATH-NAME1 LC_Treaty1 SEC_NAME LC_CessionGroup 
          LI_CessionOrder LC_Note1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ims.FACULT THEN 
    DISPLAY ims.FACULT.PIN ims.FACULT.Max_SAR ims.FACULT.Max_Cession 
          ims.FACULT.Min_Premium ims.FACULT.ComRate ims.FACULT.Tot_Prem 
          ims.FACULT.Prv_TotPrem 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ims.FACULT.PIN ims.FACULT.Max_SAR ims.FACULT.Max_Cession 
         ims.FACULT.Min_Premium ims.FACULT.ComRate B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
         RECT-22 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\re\OQ-Facul.i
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

