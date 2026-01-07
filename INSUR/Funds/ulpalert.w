&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-ISSUE NO-UNDO LIKE ULPALERT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\FundQuery.w
      PURPOSE:  Orders Processing
   PARAMETERS:  Input        None
                Output       None
       AUTHOR:  J.Roukoz
      CREATED:  December 08, 2001
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */
&SCOPED-DEFINE REPORT_LTR-PRL       "INSUR\LETTERS\Letters.prl"
&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"

&SCOPED-DEFINE MODULE           ULPALERT
&SCOPED-DEFINE MAIN-TABLE       ULPALERT
&SCOPED-DEFINE MAIN-KEY         ULPALERT.PIN
&SCOPED-DEFINE MAIN-BY-1        

&SCOPED-DEFINE MAIN-LOG         STRING(ULPALERT.PIN) + " " + ULPALERT.ACC_KEY
&SCOPED-DEFINE MAIN-WHERE       WHERE ULPALERT.Issued = T-ISSUE.Issued NO-LOCK, ~
                                EACH PERSONS OF ULPALERT

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          ULPALERT.iSSUED
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL            */
&SCOPED-DEFINE M-DEL-MSG         "Proceed with DELETE"
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */


/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.             
&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = "By ,1".


DEF VAR PD_DATE AS DATE NO-UNDO.
DEF TEMP-TABLE T-ULPALERT LIKE ULPALERT.

{INCL\DQ-LOOKUP.I}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ISSU-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ISSUE ULPALERT PERSONS

/* Definitions for BROWSE ISSU-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-ISSU-BRW T-ISSUE.Issued 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ISSU-BRW 
&Scoped-define QUERY-STRING-ISSU-BRW FOR EACH T-ISSUE NO-LOCK
&Scoped-define OPEN-QUERY-ISSU-BRW OPEN QUERY ISSU-BRW FOR EACH T-ISSUE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ISSU-BRW T-ISSUE
&Scoped-define FIRST-TABLE-IN-QUERY-ISSU-BRW T-ISSUE


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ULPALERT.PIN ULPALERT.Acc_Key ~
ULPALERT.MinFundBal ULPALERT.RiskPrem ULPALERT.LocalFund ~
if lookup(ULPALERT.Status_Code,"W,T,P") > 0 then (entry(lookup(ULPALERT.Status_Code,"W,T,P"),",New Letter," + ULPALERT.LtrRef)) else ("") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ULPALERT ~
      WHERE ULPALERT.Issued = T-ISSUE.Issued NO-LOCK, ~
      EACH PERSONS OF ULPALERT OUTER-JOIN NO-LOCK ~
    BY ULPALERT.Issued ~
       BY ULPALERT.PIN ~
        BY ULPALERT.Acc_Key
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ULPALERT ~
      WHERE ULPALERT.Issued = T-ISSUE.Issued NO-LOCK, ~
      EACH PERSONS OF ULPALERT OUTER-JOIN NO-LOCK ~
    BY ULPALERT.Issued ~
       BY ULPALERT.PIN ~
        BY ULPALERT.Acc_Key.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ULPALERT PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ULPALERT
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-ISSU-BRW}

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ULPALERT.Issued 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ULPALERT.Issued 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-UPDATE-FRAME ULPALERT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-UPDATE-FRAME ULPALERT
&Scoped-define QUERY-STRING-MAIN-UPDATE-FRAME FOR EACH ULPALERT SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-UPDATE-FRAME OPEN QUERY MAIN-UPDATE-FRAME FOR EACH ULPALERT SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-UPDATE-FRAME ULPALERT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-UPDATE-FRAME ULPALERT


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done ISSU-BRW MAIN-BRW tg-del 
&Scoped-Define DISPLAYED-OBJECTS tg-del F_name 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_name 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_PrintAll 
     LABEL "Print All Letters" 
     SIZE 26.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_PrintOne 
     LABEL "Print One Letter" 
     SIZE 26.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Process 
     LABEL "Create Letters" 
     SIZE 28.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_rvstoPrint 
     LABEL "Reverse Tag of Create Letter" 
     SIZE 35 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_toPrint 
     LABEL "Tag/UnTag to Create Letter" 
     SIZE 35 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_toPrintALL 
     LABEL "Tag All" 
     SIZE 17 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_toWaitALL 
     LABEL "UnTag All" 
     SIZE 17 BY 1.14
     FONT 4.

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

DEFINE VARIABLE F_name AS CHARACTER FORMAT "X(50)":U 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 89 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 2.8 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.4 BY 4.05.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33 BY 4.05.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 70 BY 4.05.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.6 BY 2.

DEFINE VARIABLE tg-del AS LOGICAL INITIAL no 
     LABEL "Delete UnSelected Alerts ?" 
     VIEW-AS TOGGLE-BOX
     SIZE 30 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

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

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 75.6 BY 1.81.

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
DEFINE QUERY ISSU-BRW FOR 
      T-ISSUE SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ULPALERT, 
      PERSONS SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      ULPALERT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ISSU-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ISSU-BRW MAIN-WIN _STRUCTURED
  QUERY ISSU-BRW NO-LOCK DISPLAY
      T-ISSUE.Issued FORMAT "99/99/9999":U WIDTH 12.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 17 BY 11.62
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ULPALERT.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U
      ULPALERT.Acc_Key FORMAT "X(20)":U
      ULPALERT.MinFundBal COLUMN-LABEL "Min Balance" FORMAT "yes/no":U
            WIDTH 14
      ULPALERT.RiskPrem COLUMN-LABEL "Risk Premium" FORMAT "yes/no":U
      ULPALERT.LocalFund COLUMN-LABEL "Local F/I" FORMAT "yes/no":U
            WIDTH 10.4
      if lookup(ULPALERT.Status_Code,"W,T,P") > 0 then (entry(lookup(ULPALERT.Status_Code,"W,T,P"),",New Letter," + ULPALERT.LtrRef)) else ("") COLUMN-LABEL "Letter" FORMAT "x(20)":U
            WIDTH 20.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 98.6 BY 11.62
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.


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
         AT COL 47 ROW 4.19
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     ULPALERT.Issued AT ROW 4 COL 18 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
     B_OK_MAIN AT ROW 7.29 COL 3.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 7.29 COL 18.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 7.29 COL 46.8
     BN_Prev_Main AT ROW 7.29 COL 52.4
     BN_Next_Main AT ROW 7.29 COL 58
     BN_Last_Main AT ROW 7.29 COL 63.6
     B_HELP_MAIN AT ROW 7.29 COL 70.6 HELP
          "Help"
     RECT-8 AT ROW 7 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 23.6 ROW 3.71
         SIZE 78 BY 9.19
         TITLE "Process Detail".

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 95.4 HELP
          "Change Order"
     B_Reports AT ROW 1.52 COL 101 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 106.6 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 112.2 HELP
          "Exit this Process"
     ISSU-BRW AT ROW 3.24 COL 2.4
     MAIN-BRW AT ROW 3.24 COL 20.4
     Bn_toPrint AT ROW 16.1 COL 22 HELP
          "Flag to Print"
     Bn_PrintOne AT ROW 16.1 COL 91.6 HELP
          "Print One Letter"
     tg-del AT ROW 16.24 COL 59.2
     Bn_toPrintALL AT ROW 17.29 COL 22 HELP
          "Flag to Print All"
     Bn_toWaitALL AT ROW 17.29 COL 40 HELP
          "Flag  All to Wait"
     Bn_Process AT ROW 17.29 COL 60 HELP
          "Process ALERT Decision"
     Bn_rvstoPrint AT ROW 18.48 COL 22 HELP
          "Reverse Flag to Print"
     Bn_PrintAll AT ROW 18.48 COL 91.6 HELP
          "Print All"
     ORDER-FILL AT ROW 1.67 COL 77.2 COLON-ALIGNED NO-LABEL
     F_name AT ROW 15 COL 25 COLON-ALIGNED
     RECT-9 AT ROW 15.86 COL 21
     RECT-10 AT ROW 15.86 COL 90.6
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-11 AT ROW 15.86 COL 58
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.4 BY 20.1
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-ISSUE T "?" NO-UNDO ims ULPALERT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Alert Query"
         COLUMN             = 16.4
         ROW                = 2.38
         HEIGHT             = 20.1
         WIDTH              = 120.4
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB ISSU-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB MAIN-BRW ISSU-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR BUTTON Bn_PrintAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrintOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Process IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_rvstoPrint IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_toPrint IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_toPrintALL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_toWaitALL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR FILL-IN F_name IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       ISSU-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODFUND-FORM".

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

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ISSU-BRW
/* Query rebuild information for BROWSE ISSU-BRW
     _TblList          = "Temp-Tables.T-ISSUE"
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER"
     _FldNameList[1]   > Temp-Tables.T-ISSUE.Issued
"T-ISSUE.Issued" ? ? "date" ? ? ? ? ? ? no ? no no "12.2" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE ISSU-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ULPALERT,ims.PERSONS OF ims.ULPALERT"
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER"
     _OrdList          = "ims.ULPALERT.Issued|yes,ims.ULPALERT.PIN|yes,ims.ULPALERT.Acc_Key|yes"
     _Where[1]         = "ULPALERT.Issued = T-ISSUE.Issued"
     _FldNameList[1]   > ims.ULPALERT.PIN
"ULPALERT.PIN" "PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.ULPALERT.Acc_Key
     _FldNameList[3]   > ims.ULPALERT.MinFundBal
"ULPALERT.MinFundBal" "Min Balance" ? "logical" ? ? ? ? ? ? no ? no no "14" yes no no "U" "" ""
     _FldNameList[4]   > ims.ULPALERT.RiskPrem
"ULPALERT.RiskPrem" "Risk Premium" ? "logical" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.ULPALERT.LocalFund
"ULPALERT.LocalFund" "Local F/I" ? "logical" ? ? ? ? ? ? no ? no no "10.4" yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"if lookup(ULPALERT.Status_Code,""W,T,P"") > 0 then (entry(lookup(ULPALERT.Status_Code,""W,T,P""),"",New Letter,"" + ULPALERT.LtrRef)) else ("""")" "Letter" "x(20)" ? ? ? ? ? ? ? no ? no no "20.6" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _TblList          = "ims.ULPALERT"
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
&Scoped-define SELF-NAME Bn_PrintAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintAll MAIN-WIN
ON CHOOSE OF Bn_PrintAll IN FRAME MAIN-FRAME /* Print All Letters */
DO:
    RUN PrintAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintOne MAIN-WIN
ON CHOOSE OF Bn_PrintOne IN FRAME MAIN-FRAME /* Print One Letter */
DO:
    RUN PrintOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Process
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Process MAIN-WIN
ON CHOOSE OF Bn_Process IN FRAME MAIN-FRAME /* Create Letters */
DO:
    LL_Work = no.
    MESSAGE "Sure you want to Process Alert's Decision?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    
    RUN ProcessAlert.
    IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
    /*
    MESSAGE "Process Normaly Terminated".
    
    apply "choose" to Btn_Done.
    */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_rvstoPrint
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_rvstoPrint MAIN-WIN
ON CHOOSE OF Bn_rvstoPrint IN FRAME MAIN-FRAME /* Reverse Tag of Create Letter */
DO:
    RUN RevrsPrint.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_toPrint
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_toPrint MAIN-WIN
ON CHOOSE OF Bn_toPrint IN FRAME MAIN-FRAME /* Tag/UnTag to Create Letter */
DO:
    RUN FlipPrint.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_toPrintALL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_toPrintALL MAIN-WIN
ON CHOOSE OF Bn_toPrintALL IN FRAME MAIN-FRAME /* Tag All */
DO:
    RUN FlipallPrint("T").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_toWaitALL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_toWaitALL MAIN-WIN
ON CHOOSE OF Bn_toWaitALL IN FRAME MAIN-FRAME /* UnTag All */
DO:
    RUN FlipallPrint("W").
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN DO:
      IF FUNDS.FundType = "3" THEN
         DISABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
      ELSE
         ENABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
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


&Scoped-define BROWSE-NAME ISSU-BRW
&Scoped-define SELF-NAME ISSU-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ISSU-BRW MAIN-WIN
ON ENTRY OF ISSU-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ISSU-BRW MAIN-WIN
ON VALUE-CHANGED OF ISSU-BRW IN FRAME MAIN-FRAME
DO:
  RUN OPEN_QUERY. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-del MAIN-WIN
ON VALUE-CHANGED OF tg-del IN FRAME MAIN-FRAME /* Delete UnSelected Alerts ? */
DO:
  ASSIGN tg-del.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ISSU-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{INSUR\FUNDS\ulpalert.msc}        /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPrinted MAIN-WIN 
PROCEDURE CheckPrinted :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ULPALERT FOR ULPALERT.
FOR EACH ULPALERT WHERE ULPALERT.Issued = T-ISSUE.Issued
                    AND ULPALERT.STATUS_CODE = "P" NO-LOCK,
    EACH LETTERS WHERE LETTERS.LtrType      = entry(1,ULPALERT.LTRREF,"/")
                   AND LETTERS.LtrRef       = substring(ULPALERT.LTRREF, length(ENTRY(1,ULPALERT.LTRREF,"/")) + 2) 
                   AND LETTERS.STATUS_CODE <> "W" NO-LOCK:
    FIND B-ULPALERT WHERE RECID(B-ULPALERT) = RECID(ULPALERT) EXCLUSIVE NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-ULPALERT THEN DO:
       MESSAGE "Could not Update Alert Record".
       UNDO, RETURN "ERROR".
    END.
    DELETE B-ULPALERT.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY tg-del F_name 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         ISSU-BRW MAIN-BRW tg-del 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE ULPALERT THEN 
    DISPLAY ULPALERT.Issued 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ULPALERT.Issued B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Issue MAIN-WIN 
PROCEDURE Fill_Issue :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-ISSUE:
    DELETE T-ISSUE.
END.
FOR EACH ulpalert NO-LOCK
    BREAK BY ULPALERT.Issued :
    IF FIRST-OF (ULPALERT.Issued) THEN DO:
       CREATE T-ISSUE.
       BUFFER-COPY ulpalert TO T-ISSUE.
       RELEASE T-ISSUE.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlipallPrint MAIN-WIN 
PROCEDURE FlipallPrint :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LC_TYPE AS CHAR NO-UNDO.
DEF BUFFER B-ULPALERT FOR ULPALERT.
DO WITH FRAME main-frame:
    FOR EACH B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued EXCLUSIVE:
        IF B-ULPALERT.STATUS_CODE = "P" THEN NEXT.
        ASSIGN B-ULPALERT.STATUS_CODE = LC_TYPE.
    END.
    RUN OPEN_query.
    APPLY "entry" TO main-brw.    
    Bn_Process:SENSITIVE = CAN-FIND(FIRST B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued 
                                                       AND B-ULPALERT.STATUS_CODE = "T" USE-INDEX BYSTAT NO-LOCK).
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlipPrint MAIN-WIN 
PROCEDURE FlipPrint :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ULPALERT FOR ULPALERT.
DO WITH FRAME main-frame:
    IF NOT AVAILABLE ULPALERT OR ULPALERT.STATUS_CODE = "P" THEN RETURN "".
    FIND B-ULPALERT WHERE RECID(B-ULPALERT) = RECID(ULPALERT) EXCLUSIVE NO-WAIT NO-ERROR.
    IF AVAILABLE B-ULPALERT THEN DO:
       ASSIGN B-ULPALERT.STATUS_CODE = (IF B-ULPALERT.STATUS_CODE = "W" THEN "T" ELSE "W").
       MAIN-BRW:REFRESH(). 
    END.
    Bn_Process:SENSITIVE = CAN-FIND(FIRST B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued 
                                                       AND B-ULPALERT.STATUS_CODE = "T" USE-INDEX BYSTAT NO-LOCK).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\Void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAll MAIN-WIN 
PROCEDURE PrintAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF BUFFER B-ULPALERT FOR ULPALERT.
    DEF VAR   LC_Program            AS CHAR          NO-UNDO.
    DEF VAR   LC_RepName            AS CHAR          NO-UNDO.
    DEF VAR   LC_Title              AS CHAR          NO-UNDO.
    DEF VAR   LC_Filter             AS CHAR          NO-UNDO.
    DEF VAR   lcReport              AS CHAR          NO-UNDO.
DO WITH FRAME main-frame:        
    RUN CheckPrinted.
    FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER}:
        DELETE DOCDET.
    END.
    FOR EACH T-ULPALERT:
        DELETE T-ULPALERT.
    END.

    FOR EACH b-ulpalert WHERE B-ULPALERT.Issued = T-ISSUE.Issued 
                          AND B-ULPALERT.STATUS_CODE = "P" NO-LOCK:
        lcReport = "INSUR\letters\Ltr-Rep.P".
        run value (lcReport) (B-ULPALERT.LtrRef).
        IF RETURN-VALUE <> "" THEN NEXT.
        CREATE T-ULPALERT.
        BUFFER-COPY B-ULPALERT TO T-ULPALERT.
    END.
    FIND FIRST T-ULPALERT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-ULPALERT THEN DO:
       MESSAGE "Nothing to Print".
       RETURN "".
    END.
    FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER} NO-LOCK
        BREAK BY DOCDET.DocType:
        IF FIRST-OF(DOCDET.DocType) THEN DO:
            ASSIGN LC_Program = {&REPORT_LTR-PRL}
                   LC_RepName = ENTRY(2, DOCDET.DocType, ":")
                   LC_Title   = "Letters" + 
                                " (" + ENTRY(1, LC_RepName, "-") + ")"
                   LC_Filter  = "DOCDET.DocType = '" + DOCDET.DocType + "'". 
                                                          
            IF GL_NetWork THEN DO: 
               RUN util\R-Print.w (LC_Program,         /* Library Name */
                                   LC_RepName,        /* Report Name */
                                   LC_Title,
                                   "O",                /* Override Filter */
                                   LC_Filter,          /* Filter */
                                   "",                 /* Parameters */
                                   0).                 /* #Copies */
            END.
        END.
    END.
    LL_Work = no.
    MESSAGE "Sure your Printing Ended Normaly?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "ERROR".
    for each T-ulpalert NO-LOCK:
        DO TRANSACTION
            ON ERROR  UNDO, RETURN "ERROR"
            ON ENDKEY UNDO, RETURN "ERROR"
            ON STOP   UNDO, RETURN "ERROR"
            ON QUIT   UNDO, RETURN "ERROR":
            RUN INSUR\LETTERS\FlagLetter.p(T-ULPALERT.LTRREF,"P","").
            IF RETURN-VALUE <> "" THEN DO:
               MESSAGE "Could not Update Letter Record".
               UNDO, RETURN "ERROR".
            END.
            FIND B-ULPALERT WHERE B-ULPALERT.PIN      = T-ULPALERT.PIN
                              AND B-ULPALERT.ACC_KEY  = T-ULPALERT.ACC_KEY
                              AND B-ULPALERT.Issued   = T-ULPALERT.Issued EXCLUSIVE NO-WAIT NO-ERROR.
            IF NOT AVAILABLE B-ULPALERT THEN DO:
                MESSAGE "Could not Update Alert Record".
               UNDO, RETURN "ERROR".
            END.
            DELETE B-ULPALERT.
        END.
    END.
    RUN OPEN_query.
    APPLY "entry" TO main-brw.
    Bn_PrintAll:SENSITIVE = CAN-FIND(FIRST B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued 
                                                        AND B-ULPALERT.STATUS_CODE = "P" USE-INDEX BYSTAT NO-LOCK).

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintOne MAIN-WIN 
PROCEDURE PrintOne :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ULPALERT FOR ULPALERT.
DO WITH FRAME main-frame:
    IF NOT AVAILABLE ULPALERT OR ULPALERT.STATUS_CODE <> "P" THEN RETURN "".
    RUN insur\Letters\OneLtr.p (ULPALERT.LTRREF).
    IF RETURN-VALUE <> "" THEN RETURN "".
    LL_Work = no.
    MESSAGE "Sure your Printing Ended Normaly?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "".
    DO TRANSACTION
        ON ERROR  UNDO, RETURN "ERROR"
        ON ENDKEY UNDO, RETURN "ERROR"
        ON STOP   UNDO, RETURN "ERROR"
        ON QUIT   UNDO, RETURN "ERROR":
        RUN INSUR\LETTERS\FlagLetter.p(ULPALERT.LTRREF,"P","").
        IF RETURN-VALUE <> "" THEN DO:
           MESSAGE "Could not Update Letter Record".
           UNDO, RETURN "ERROR".
        END.
        FIND B-ULPALERT WHERE RECID(B-ULPALERT) = RECID(ULPALERT) EXCLUSIVE NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-ULPALERT THEN DO:
            MESSAGE "Could not Update Alert Record".
           UNDO, RETURN "ERROR".
        END.
        DELETE B-ULPALERT.
    END.
    RUN OPEN_query.
    APPLY "entry" TO main-brw.
    Bn_PrintAll:SENSITIVE = CAN-FIND(FIRST B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued 
                                                        AND B-ULPALERT.STATUS_CODE = "P" USE-INDEX BYSTAT NO-LOCK).

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessAlert MAIN-WIN 
PROCEDURE ProcessAlert :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ULPALERT FOR ULPALERT.
DEF VAR LC_DETAIL AS CHAR NO-UNDO.
DEF VAR LC_REFER  AS CHAR NO-UNDO.
DO WITH FRAME main-frame:
    FOR EACH ULPALERT WHERE ULPALERT.Issued = T-ISSUE.Issued USE-INDEX BYDATE NO-LOCK:
       IF ULPALERT.STATUS_CODE = "P" THEN NEXT.
       IF ULPALERT.STATUS_CODE = "T" THEN DO:
          FIND POLCOM WHERE POLCOM.REC_TYPE  = "1" 
                        AND POLCOM.PRODUCT   = ENTRY(1, ULPALERT.ACC_KEY,"/")
                        AND POLCOM.POLICY_NO = INT(ENTRY(2, ULPALERT.ACC_KEY,"/")) NO-LOCK NO-ERROR.
          IF NOT AVAILABLE POLCOM THEN NEXT.
          LC_DETAIL = "MBAL"   + {&LETTER-EQUAL-DLM} + STRING(ULPALERT.MinFundBal,"1/0") + {&LETTER-SEPAR-DLM} +
                      "RSKP"   + {&LETTER-EQUAL-DLM} + STRING(ULPALERT.RiskPrem  ,"1/0") + {&LETTER-SEPAR-DLM} +
                      "MLOCAL" + {&LETTER-EQUAL-DLM} + STRING(ULPALERT.LocalFund ,"1/0")
                      .
          IF ULPALERT.MinFundBal THEN
             LC_DETAIL = LC_DETAIL + {&LETTER-SEPAR-DLM} +
                         "MBFUND" + {&LETTER-EQUAL-DLM} + ULPALERT.FundList.
          
          IF ULPALERT.RiskPrem OR ULPALERT.LocalFund THEN DO:
             ASSIGN LC_WORK = ULPALERT.Remark.
             IF {&LETTER-EQUAL-DLM} <> "=" THEN
                ASSIGN LC_WORK = REPLACE(LC_WORK,"=", {&LETTER-EQUAL-DLM}).
             IF {&LETTER-SEPAR-DLM} <> "," THEN
              ASSIGN LC_WORK = REPLACE(LC_WORK,",", {&LETTER-SEPAR-DLM}).
              LC_DETAIL = LC_DETAIL + {&LETTER-SEPAR-DLM} + LC_WORK.
          END.
          
          RUN insur\Letters\CreateLetter.p ("W1", BUFFER POLCOM, LC_DETAIL, YES, OUTPUT LC_REFER).
          IF RETURN-VALUE <> "" THEN NEXT.
       END.
       ELSE DO:
          IF NOT tg-del THEN NEXT.
       END.
       FIND B-ULPALERT WHERE RECID(B-ULPALERT) = RECID(ULPALERT) EXCLUSIVE NO-WAIT NO-ERROR.
       IF AVAILABLE B-ULPALERT THEN DO:
           IF ULPALERT.STATUS_CODE = "T" THEN DO:
               ASSIGN B-ULPALERT.STATUS_CODE = "P"
                      B-ULPALERT.LtrRef      = LC_REFER.
           END.
           ELSE DELETE B-ULPALERT.
       END.
    END.
    RUN OPEN_query.
    APPLY "entry" TO main-brw.    
    Bn_Process:SENSITIVE = CAN-FIND(FIRST B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued 
                                                       AND B-ULPALERT.STATUS_CODE = "T" USE-INDEX BYSTAT  NO-LOCK).
    Bn_PrintAll:SENSITIVE = CAN-FIND(FIRST B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued 
                                                        AND B-ULPALERT.STATUS_CODE = "P" USE-INDEX BYSTAT NO-LOCK).

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE revrsPrint MAIN-WIN 
PROCEDURE revrsPrint :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ULPALERT FOR ULPALERT.
DO WITH FRAME main-frame:
    FOR EACH B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued EXCLUSIVE:
       IF B-ULPALERT.STATUS_CODE = "P" THEN NEXT.
       ASSIGN B-ULPALERT.STATUS_CODE = (IF B-ULPALERT.STATUS_CODE = "W" THEN "T" ELSE "W").
    END.
    RUN OPEN_query.
    APPLY "entry" TO main-brw.    
    Bn_Process:SENSITIVE = CAN-FIND(FIRST B-ULPALERT WHERE B-ULPALERT.Issued = T-ISSUE.Issued 
                                                       AND B-ULPALERT.STATUS_CODE = "T" USE-INDEX BYSTAT  NO-LOCK).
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
  ASSIGN B_ADD:SENSITIVE    = NO
         B_EDIT:SENSITIVE   = NO
         B_DELETE:SENSITIVE = NO
         B_OPEN:SENSITIVE   = NO
/*          Bn_toPrint:SENSITIVE    = ((ENTRY(1,Bn_toPrint:PRIVATE-DATA) = "1") AND AVAILABLE ulpalert) */
         Bn_toPrintALL:SENSITIVE = ((ENTRY(1,Bn_toPrintALL:PRIVATE-DATA) = "1") AND AVAILABLE ulpalert)
         Bn_toWaitALL:SENSITIVE  = ((ENTRY(1,Bn_toWaitALL:PRIVATE-DATA) = "1") AND AVAILABLE ulpalert)
         Bn_rvstoPrint:SENSITIVE = ((ENTRY(1,Bn_rvstoPrint:PRIVATE-DATA) = "1") AND AVAILABLE ulpalert)
/*          Bn_PrintOne:SENSITIVE   = ((ENTRY(1,Bn_PrintOne:PRIVATE-DATA) = "1") AND AVAILABLE ulpalert) */
/*          Bn_PrintAll:SENSITIVE   = ((ENTRY(1,Bn_PrintAll:PRIVATE-DATA) = "1") AND AVAILABLE ulpalert) */
         .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

