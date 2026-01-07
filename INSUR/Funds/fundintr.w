&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  root\address.w
      PURPOSE:  Addresses Table
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           FUNDINTR
&SCOPED-DEFINE MAIN-TABLE       FUNDINTR
&SCOPED-DEFINE MAIN-KEY         FUNDINTR.FundCode
&SCOPED-DEFINE MAIN-KEY1        FUNDINTR.RATEYEAR  
&SCOPED-DEFINE MAIN-LOG         FUNDINTR.FundCode
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, ~
                                EACH FUNDS WHERE FUNDS.FundCode = FUNDINTR.FundCode ~
                                             AND FUNDS.FundClass <> "3" 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-ADD-ONE     NO
&SCOPED-DEFINE MAIN-DISPLAY     FUNDINTR.FundCode FUNDINTR.RATEYEAR FUNDINTR.Adjusted
&SCOPED-DEFINE MKL             FUNDINTR.FundCode 
&SCOPED-DEFINE M-DEL-MSG        "FUNDINTR Rate For Year " + FUNDINTR.RATEYEAR + "& Product Code" + FUNDINTR.FundCode SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY1}:SENSITIVE = no /*(IF RD_CHOICE <> "F" THEN {&MAIN-KEY1}:SENSITIVE = no  ELSE {&MAIN-KEY}:SENSITIVE = no)*/
&SCOPED-DEFINE M-NXT-P          FUNDINTR.FundCode 
&SCOPED-DEFINE MANDATORY-LIST   FUNDINTR.FinalRate FUNDINTR.RATEYEAR FUNDINTR.FundCode

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_FRST_YEAR    AS INT     NO-UNDO.
DEF VAR LI_LAST_YEAR    AS INT     NO-UNDO.

DEF VAR LC_TYPE     AS CHAR     NO-UNDO.
DEF VAR LC_FUND     AS CHAR     NO-UNDO.
DEF VAR LC_YEAR     AS CHAR     NO-UNDO.
DEF VAR LL_ALL      AS LOG      NO-UNDO.
DEF VAR LL_WORKS     AS LOG      NO-UNDO.

DEF BUFFER B-FUNDINTR FOR FUNDINTR.
DEF BUFFER B-FUNDS    FOR FUNDS.

DEF TEMP-TABLE T-FUND NO-UNDO
    FIELD FUND_CODE      AS CHAR     FORMAT "X(10)"
    FIELD FUND_DESC      AS CHAR     FORMAT "X(40)"
    FIELD FUND_YEAR      AS CHAR     FORMAT "X(4)"
    INDEX T-DESC     FUND_CODE
    INDEX T-YEAR     FUND_YEAR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME BRW-FDY

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-FUND FUNDINTR FUNDS

/* Definitions for BROWSE BRW-FDY                                       */
&Scoped-define FIELDS-IN-QUERY-BRW-FDY IF (RD_CHOICE <> "Y") THEN (T-FUND.Fund_Desc + "(" + T-FUND.FUND_CODE + ")") ELSE (T-FUND.FUND_Year)   
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRW-FDY   
&Scoped-define SELF-NAME BRW-FDY
&Scoped-define QUERY-STRING-BRW-FDY FOR EACH T-FUND
&Scoped-define OPEN-QUERY-BRW-FDY OPEN QUERY {&SELF-NAME} FOR EACH T-FUND .
&Scoped-define TABLES-IN-QUERY-BRW-FDY T-FUND
&Scoped-define FIRST-TABLE-IN-QUERY-BRW-FDY T-FUND


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
IF (RD_CHOICE = "Y" ) THEN (FUNDS.FundDesc + " (" + FUNDINTR.FundCode + ")") ELSE (FUNDINTR.RATEYear) ~
FUNDINTR.FinalRate FUNDINTR.Adjusted 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH FUNDINTR NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = FUNDINTR.FundCode ~
  AND FUNDS.FundClass <> "3" NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FUNDINTR NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = FUNDINTR.FundCode ~
  AND FUNDS.FundClass <> "3" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FUNDINTR FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FUNDINTR
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW FUNDS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-BRW-FDY}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done rd_choice MAIN-BRW BRW-FDY B_clear B_all B_one ~
B_paste 
&Scoped-Define DISPLAYED-OBJECTS rd_choice ORDER-FILL F_lab F_lab2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 FUNDINTR.FinalRate 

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

DEFINE BUTTON B_all 
     LABEL "&Copy All":L 
     SIZE 11 BY 1
     FONT 4.

DEFINE BUTTON B_clear 
     LABEL "Clea&r":L 
     SIZE 11 BY 1
     FONT 4.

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

DEFINE BUTTON B_one 
     LABEL "Copy &One":L 
     SIZE 11 BY 1
     FONT 4.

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

DEFINE BUTTON B_paste 
     LABEL "&Paste":L 
     SIZE 11 BY 1
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE F_lab AS CHARACTER FORMAT "X(256)":U INITIAL "       Year" 
      VIEW-AS TEXT 
     SIZE 31.6 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE F_lab2 AS CHARACTER FORMAT "X(256)":U INITIAL "       Year" 
      VIEW-AS TEXT 
     SIZE 31.6 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 2.6 BY .62
     FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE VARIABLE rd_choice AS CHARACTER INITIAL "F" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "General/Investment Funds", "F",
"Loan Funds", "L",
"Year", "Y"
     SIZE 70.6 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.2 BY 1.86.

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

DEFINE VARIABLE F_desC AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.4 BY 1.86.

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
     SIZE 56 BY .95 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BRW-FDY FOR 
      T-FUND SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      FUNDINTR, 
      FUNDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BRW-FDY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRW-FDY MAIN-WIN _FREEFORM
  QUERY BRW-FDY DISPLAY
      IF (RD_CHOICE <> "Y") THEN (T-FUND.Fund_Desc + "(" + T-FUND.FUND_CODE + ")") 
      ELSE (T-FUND.FUND_Year) LABEL "" FORMAT "X(40)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 44.6 BY 13.1
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      IF (RD_CHOICE = "Y" ) THEN (FUNDS.FundDesc + " (" + FUNDINTR.FundCode + ")") ELSE (FUNDINTR.RATEYear) FORMAT "X(40)":U
            WIDTH 33.6
      FUNDINTR.FinalRate COLUMN-LABEL "   Rates" FORMAT ">9.99 %":U
      FUNDINTR.Adjusted COLUMN-LABEL "Conf?" FORMAT "yes/no":U
            WIDTH 5.4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 53 BY 13.1
         BGCOLOR 15 FGCOLOR 1 FONT 4.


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
         AT COL 2.8 ROW 2.62
         SIZE 64.4 BY 7.79
         FONT 9
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     FUNDINTR.FundCode AT ROW 1.86 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     F_desC AT ROW 1.86 COL 27.2 COLON-ALIGNED NO-LABEL
     FUNDINTR.RateYear AT ROW 3.1 COL 15.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     FUNDINTR.FinalRate AT ROW 4.43 COL 15.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     FUNDINTR.Adjusted AT ROW 4.48 COL 31
          LABEL "Confirmed"
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .81
     BN_First_Main AT ROW 6 COL 38.6
     BN_Prev_Main AT ROW 6 COL 44.2
     BN_Next_Main AT ROW 6 COL 49.8
     BN_Last_Main AT ROW 6 COL 55.4
     B_HELP_MAIN AT ROW 6 COL 62.2 HELP
          "Help"
     B_OK_MAIN AT ROW 6.05 COL 5.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 6.05 COL 21.2 HELP
          "Abort Update & Exit"
     RECT-8 AT ROW 5.76 COL 4.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 24.2 ROW 6
         SIZE 71 BY 8.19
         FONT 8
         TITLE "DIVIDEND Rate":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 92.2 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 97.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 103.4 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 109 HELP
          "Exit this Process"
     rd_choice AT ROW 3.71 COL 5.2 NO-LABEL
     MAIN-BRW AT ROW 5.05 COL 63.8 HELP
          "Select Message"
     BRW-FDY AT ROW 5.19 COL 4.6
     B_clear AT ROW 5.91 COL 51.6 HELP
          "Clear"
     B_all AT ROW 7.1 COL 51.6 HELP
          "Copy All"
     B_one AT ROW 8.29 COL 51.6 HELP
          "Copy One"
     B_paste AT ROW 9.48 COL 51.6 HELP
          "Paste"
     ORDER-FILL AT ROW 1.86 COL 28.6 NO-LABEL
     F_lab AT ROW 5.29 COL 63 COLON-ALIGNED NO-LABEL
     F_lab2 AT ROW 5.33 COL 3.8 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.29 COL 1.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 117.8 BY 17.71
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
         TITLE              = "DIVIDEND Rates"
         COLUMN             = 25
         ROW                = 6.52
         HEIGHT             = 17.81
         WIDTH              = 118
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
                                                                        */
/* BROWSE-TAB MAIN-BRW rd_choice MAIN-FRAME */
/* BROWSE-TAB BRW-FDY MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:MOVABLE          = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ADDRESS-MAIN".

/* SETTINGS FOR FILL-IN F_lab IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_lab2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR TOGGLE-BOX FUNDINTR.Adjusted IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR BUTTON BN_First_Main IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON BN_Last_Main IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON BN_Next_Main IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ADDRESS-FORM".

/* SETTINGS FOR FILL-IN FUNDINTR.FinalRate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN F_desC IN FRAME MAIN-UPDATE-FRAME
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
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRW-FDY
/* Query rebuild information for BROWSE BRW-FDY
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-FUND .
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE BRW-FDY */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FUNDINTR,ims.FUNDS WHERE ims.FUNDINTR ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ","
     _JoinCode[2]      = "FUNDS.FundCode = FUNDINTR.FundCode
  AND FUNDS.FundClass <> ""3"""
     _FldNameList[1]   > "_<CALC>"
"IF (RD_CHOICE = ""Y"" ) THEN (FUNDS.FundDesc + "" ("" + FUNDINTR.FundCode + "")"") ELSE (FUNDINTR.RATEYear)" ? "X(40)" ? ? ? ? ? ? ? no ? no no "33.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.FUNDINTR.FinalRate
"FUNDINTR.FinalRate" "   Rates" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.FUNDINTR.Adjusted
"FUNDINTR.Adjusted" "Conf?" ? "logical" ? ? ? ? ? ? no "Rate Confirmed?" no no "5.4" yes no no "U" "" ""
     _Query            is NOT OPENED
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* DIVIDEND Rate */
DO:

    RUN UPD_SETTING.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* DIVIDEND Rate */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDINTR.Adjusted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDINTR.Adjusted MAIN-WIN
ON VALUE-CHANGED OF FUNDINTR.Adjusted IN FRAME MAIN-UPDATE-FRAME /* Confirmed */
DO:
        /* if adjustment is turned on ... */
        IF {&SELF-NAME}:SCREEN-VALUE = "yes" THEN DO:
           /* ... check if the previous year was already adjusted */
           Find first B-FUNDINTR where B-FUNDINTR.FundCode = FUNDINTR.FundCode and
                                       B-FUNDINTR.RATEYear < FUNDINTR.RATEYear  NO-LOCK NO-ERROR.
           /* if it was not then deny changes */    
           if AVAILABLE B-FUNDINTR AND B-FUNDINTR.Adjusted = NO THEN DO:
               ASSIGN {&SELF-NAME}:SCREEN-VALUE = "no".  
               MESSAGE "Rate is still not confirmed for previous year: " B-FUNDINTR.RATEYear + "!".
               RETURN NO-APPLY.
           end.    
            /* if previous year WAS adjusted then no problem. */
            ASSIGN {&SELF-NAME}.
        END.
        ELSE DO:
            ASSIGN {&SELF-NAME}.
        END.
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


&Scoped-define BROWSE-NAME BRW-FDY
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BRW-FDY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-FDY MAIN-WIN
ON VALUE-CHANGED OF BRW-FDY IN FRAME MAIN-FRAME
DO:
  RUN Open_Query.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
  RUN Update_Buttons.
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


&Scoped-define SELF-NAME B_all
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_all MAIN-WIN
ON CHOOSE OF B_all IN FRAME MAIN-FRAME /* Copy All */
DO:
   ASSIGN LC_TYPE = RD_CHOICE
          LC_FUND = (IF RD_CHOICE <> "Y" THEN T-FUND.FUND_CODE ELSE "")
          LC_YEAR = (IF RD_CHOICE = "Y"  THEN T-FUND.FUND_YEAR ELSE "")
          LL_ALL  = YES.

   APPLY "ENTRY" TO MAIN-BRW.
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
&Scoped-define SELF-NAME B_clear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_clear MAIN-WIN
ON CHOOSE OF B_clear IN FRAME MAIN-FRAME /* Clear */
DO:
   ASSIGN LC_TYPE = ""
          LC_FUND = ""
          LC_YEAR = "".   
   APPLY "ENTRY" TO MAIN-BRW.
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
  RUN VALIDATE-DATA.
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
&Scoped-define SELF-NAME B_one
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_one MAIN-WIN
ON CHOOSE OF B_one IN FRAME MAIN-FRAME /* Copy One */
DO:
   ASSIGN LC_TYPE = RD_CHOICE
          LC_FUND = (IF RD_CHOICE <> "Y" THEN T-FUND.FUND_CODE ELSE FUNDINTR.FUNDCODE)
          LC_YEAR = (IF RD_CHOICE = "Y"  THEN T-FUND.FUND_YEAR ELSE FUNDINTR.RATEYear)
          LL_ALL  = NO.

   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&Scoped-define SELF-NAME B_paste
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_paste MAIN-WIN
ON CHOOSE OF B_paste IN FRAME MAIN-FRAME /* Paste */
DO:
   RUN PASTE_REC.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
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
&Scoped-define SELF-NAME FUNDINTR.FinalRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDINTR.FinalRate MAIN-WIN
ON LEAVE OF FUNDINTR.FinalRate IN FRAME MAIN-UPDATE-FRAME /* Final Rate */
DO:
  ASSIGN {&SELF-NAME}.
  IF FundIntr.FinalRate <> 0 AND FUNDS.LoanAccount THEN
     ASSIGN FundIntr.Adjusted = YES
           FundIntr.Adjusted:SCREEN-VALUE = "YES"
           FundIntr.Adjusted:SENSITIVE   = (gl_develop OR FALSE) .
  
  ELSE ASSIGN FundIntr.Adjusted = NO
              FundIntr.Adjusted:SCREEN-VALUE = "NO"
              FundIntr.Adjusted:SENSITIVE   = (gl_develop OR NOT FUNDS.LoanAccount) .

  APPLY "VALUE-CHANGED" TO FundIntr.Adjusted IN FRAME Main-Update-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDINTR.FundCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDINTR.FundCode MAIN-WIN
ON HELP OF FUNDINTR.FundCode IN FRAME MAIN-UPDATE-FRAME /* Fund Code */
DO:
  DEF VAR LC_FUNDCODE   AS CHAR     INIT ""     NO-UNDO.
  RUN HELP\FUND_CODE.W(NO, INPUT-OUTPUT LC_FundCode).
  IF RETURN-VALUE = "ERROR" OR NUM-ENTRIES(LC_FUNDCODE) < 2 THEN RETURN NO-APPLY.
  ASSIGN FUNDINTR.FundCode:SCREEN-VALUE = ENTRY(1,LC_FUNDCODE)
         FUNDINTR.FundCode
         F_DESC:SCREEN-VALUE            = ENTRY(2,LC_FUNDCODE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDINTR.FundCode MAIN-WIN
ON LEAVE OF FUNDINTR.FundCode IN FRAME MAIN-UPDATE-FRAME /* Fund Code */
DO:
  FIND FIRST B-FUNDS WHERE B-FUNDS.FundCode = {&SELF-NAME}:SCREEN-VALUE NO-LOCK NO-ERROR.
  IF NOT AVAILABLE B-FUNDS THEN DO:
      MESSAGE "Unavailable Fund".
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = ""
             {&SELF-NAME}.
  END.
  ELSE ASSIGN {&SELF-NAME}
       F_DESC:SCREEN-VALUE = B-FUNDS.FundDesc.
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
ON CTRL-PAGE-DOWN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RETURN NO-APPLY.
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
ON END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RETURN NO-APPLY.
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
   RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDINTR.RateYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDINTR.RateYear MAIN-WIN
ON LEAVE OF FUNDINTR.RateYear IN FRAME MAIN-UPDATE-FRAME /* Year */
DO:
  IF {&SELF-NAME}:SCREEN-VALUE <> "" THEN DO:
      IF {&SELF-NAME}:SCREEN-VALUE > GC_FISCAL THEN DO:
         MESSAGE "Year Must Be Less Or Equal Then: " GC_FISCAL.
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING("").
         RETURN NO-APPLY.
      END.
      
      
    Find first B-FUNDINTR where B-FUNDINTR.FundCode = FUNDINTR.FundCode and
                                B-FUNDINTR.RATEYear = FUNDINTR.RATEYear:screen-value no-lock no-error.
      if available B-FUNDINTR then do:
            Message "Record Already Exist for Year: " FUNDINTR.RATEYear:screen-value + "!".
            apply "entry" to FUNDINTR.RATEYear.
            return no-apply.
      end.                
      ASSIGN {&SELF-NAME}.
  END.
  else do:
    message "Invalid Year!".
    return no-apply.
  end.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME rd_choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rd_choice MAIN-WIN
ON VALUE-CHANGED OF rd_choice IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}
         f_lab:screen-value  = (if RD_CHOICE = "Y" then "   Fund Description " else "         Year  ")
         f_lab2:screen-value = (if RD_CHOICE <> "Y" then "   Fund Description " else "         Year  ").         
  ASSIGN LC_TYPE = ""
         LC_FUND = ""
         LC_YEAR = "".
  RUN FILL_TEMP.
  {&OPEN-QUERY-BRW-FDY}
  RUN Open_Query.
  RUN Update_Buttons.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRW-FDY
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library   */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library   */

{INSUR\FUNDS\FUNDINTR.msc}               /*    */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Add_PreAnnRate MAIN-WIN 
PROCEDURE Add_PreAnnRate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
FIND funds WHERE funds.fundcode = FUNDINTR.FundCode NO-LOCK NO-ERROR.
IF AVAIL funds AND FUNDS.LOANACCOUNT THEN DO:
    ASSIGN FUNDINTR.PreAnnRate = FUNDINTR.FinalRate.
END.
*/
RETURN "".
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
  DISPLAY rd_choice ORDER-FILL F_lab F_lab2 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         rd_choice MAIN-BRW BRW-FDY B_clear B_all B_one B_paste 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  DISPLAY F_desC 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FUNDINTR THEN 
    DISPLAY FUNDINTR.FundCode FUNDINTR.RateYear FUNDINTR.FinalRate 
          FUNDINTR.Adjusted 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE FUNDINTR.FundCode FUNDINTR.RateYear FUNDINTR.FinalRate B_HELP_MAIN 
         B_OK_MAIN B_Cancel_MAIN RECT-8 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_TEMP MAIN-WIN 
PROCEDURE FILL_TEMP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I       AS INT      NO-UNDO.
FOR EACH T-FUND:
    DELETE T-FUND.
END.

CASE RD_CHOICE:
    WHEN "F" THEN DO:
        FOR EACH FUNDS NO-LOCK:
            IF funds.FundType <> "1" THEN NEXT.
            IF FUNDS.LoanAccount = TRUE THEN NEXT.
            CREATE T-FUND.
                   ASSIGN T-FUND.FUND_CODE = FUNDS.FundCode 
                          T-FUND.FUND_DESC = FUNDS.FundDesc
                          T-FUND.FUND_YEAR = "".
            RELEASE T-FUND.
        END.
    END.

    WHEN "L" THEN DO:
        FOR EACH FUNDS NO-LOCK:
           IF funds.FundType <> "1" THEN NEXT.
           IF FUNDS.LoanAccount <> TRUE THEN NEXT.
            CREATE T-FUND.
                   ASSIGN T-FUND.FUND_CODE = FUNDS.FundCode 
                          T-FUND.FUND_DESC = FUNDS.FundDesc
                          T-FUND.FUND_YEAR = "".
            RELEASE T-FUND.
        END.
    END.

    WHEN "Y" THEN DO:
        /*****?? CHECK FOR THE INDEX*****??????????????????????????????????????**/
        FIND FIRST B-fundintr WHERE INT(B-FUNDINTR.RATEYEAR) > 0 /*USE-INDEX FUNDYEAR*/ NO-LOCK NO-ERROR . 
        IF AVAILABLE B-FUNDINTR THEN ASSIGN LI_FRST_YEAR = INT(B-FUNDINTR.RATEYEAR).
                                ELSE ASSIGN LI_FRST_YEAR = 0.
        FIND LAST B-FUNDINTR WHERE INT(B-FUNDINTR.RATEYEAR) > 0 /*USE-INDEX FUNDYEAR*/ NO-LOCK NO-ERROR .
        IF AVAILABLE B-FUNDINTR THEN ASSIGN LI_LAST_YEAR = INT(B-FUNDINTR.RATEYEAR).
                                ELSE ASSIGN LI_LAST_YEAR = 0.
        IF LI_FRST_YEAR <> 0 AND LI_LAST_YEAR <> 0 THEN DO:
            DO I = LI_FRST_YEAR TO LI_LAST_YEAR:
                CREATE T-FUND.
                       ASSIGN T-FUND.FUND_CODE = "" 
                              T-FUND.FUND_DESC = ""
                              T-FUND.FUND_YEAR = STRING(I,"9999").
                RELEASE T-FUND.
            END.
        END.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/*&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
  {incl\TM-IPOQr.i}
 &UNDEFINE MAIN-OTHER-INDEXES
*/
case rd_choice:
    WHEN "F" OR WHEN "L" THEN DO:
        OPEN QUERY MAIN-BRW FOR EACH FUNDINTR WHERE FUNDINTR.FundCode = T-FUND.FUND_CODE NO-LOCK,
                                EACH FUNDS    WHERE FUNDS.FundCode = FUNDINTR.FundCode   NO-LOCK.
    END.
    WHEN "Y" THEN DO:
        OPEN QUERY MAIN-BRW FOR EACH FUNDINTR WHERE FUNDINTR.RATEYEAR = T-FUND.FUND_YEAR  NO-LOCK,
                                EACH FUNDS    WHERE FUNDS.FundCode    = FUNDINTR.FundCode NO-LOCK.
    END.
end.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PASTE_REC MAIN-WIN 
PROCEDURE PASTE_REC :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER C-FUNDINTR   FOR FUNDINTR.
IF LL_ALL THEN DO:
    CASE LC_TYPE :
        WHEN "F" OR WHEN "L" THEN DO:
            FOR EACH B-FUNDINTR WHERE B-FUNDINTR.FundCode = LC_FUND
                                NO-LOCK:
               
                FIND C-FUNDINTR WHERE C-FUNDINTR.FundCode = T-FUND.FUND_CODE
                                  AND C-FUNDINTR.RATEYear = B-FUNDINTR.RATEYear
                                NO-LOCK NO-ERROR.
                IF NOT AVAILABLE C-FUNDINTR THEN DO:
                    CREATE C-FUNDINTR.
                        ASSIGN C-FUNDINTR.FinalRate     = B-FUNDINTR.FinalRate
                               C-FUNDINTR.FinalRateDate = TODAY
                               C-FUNDINTR.RATEYear = B-FUNDINTR.RATEYear
                               C-FUNDINTR.FundCode = T-FUND.FUND_CODE.
                    RELEASE C-FUNDINTR.
                END.
            END.
        END.
        WHEN "Y" THEN DO:
            FOR EACH B-FUNDINTR WHERE B-FUNDINTR.RATEYear = LC_YEAR
                                NO-LOCK:
               
                FIND C-FUNDINTR WHERE C-FUNDINTR.RATEYear = T-FUND.FUND_YEAR
                                  AND C-FUNDINTR.FundCode = B-FUNDINTR.FundCode 
                                NO-LOCK NO-ERROR.
                IF NOT AVAILABLE C-FUNDINTR THEN DO:
                    CREATE C-FUNDINTR.
                        ASSIGN C-FUNDINTR.FinalRate     = B-FUNDINTR.FinalRate
                               C-FUNDINTR.FinalRateDate = TODAY
                               C-FUNDINTR.RATEYear = T-FUND.FUND_YEAR
                               C-FUNDINTR.FundCode = B-FUNDINTR.FundCode.
                    RELEASE C-FUNDINTR.
                END.
            END.
        END.
    END.
END.
ELSE DO:
    FIND B-FUNDINTR WHERE B-FUNDINTR.FundCode = LC_FUND
                      AND B-FUNDINTR.RATEYear = LC_YEAR
                    NO-LOCK NO-ERROR.
    IF AVAILABLE B-FUNDINTR THEN DO:
        CASE LC_TYPE :
            WHEN "F" OR WHEN "L" THEN DO: 
                FIND C-FUNDINTR WHERE C-FUNDINTR.FundCode = T-FUND.FUND_CODE
                                  AND C-FUNDINTR.RATEYear = LC_Year
                                NO-LOCK NO-ERROR.
                IF NOT AVAILABLE C-FUNDINTR THEN DO:
                    CREATE C-FUNDINTR.
                        ASSIGN C-FUNDINTR.FinalRate     = B-FUNDINTR.FinalRate
                               C-FUNDINTR.FinalRateDate = TODAY
                               C-FUNDINTR.RATEYear = B-FUNDINTR.RATEYear
                               C-FUNDINTR.FundCode = T-FUND.FUND_CODE.
                    RELEASE C-FUNDINTR.
                END.
            END.
            WHEN "Y" THEN DO:
                FIND C-FUNDINTR WHERE C-FUNDINTR.RATEYear = T-FUND.FUND_YEAR
                                  AND C-FUNDINTR.FundCode = B-FUNDINTR.FundCode 
                                NO-LOCK NO-ERROR.
                IF NOT AVAILABLE C-FUNDINTR THEN DO:
                    CREATE C-FUNDINTR.
                        ASSIGN C-FUNDINTR.FinalRate     = B-FUNDINTR.FinalRate
                               C-FUNDINTR.FinalRateDate = TODAY
                               C-FUNDINTR.RATEYear = T-FUND.FUND_YEAR
                               C-FUNDINTR.FundCode = B-FUNDINTR.FundCode.
                    RELEASE C-FUNDINTR.
                END.
            END.
        END.
    END. /***AVAILABLE****/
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
    ASSIGN B_Add:SENSITIVE    = (B_ADD:SENSITIVE  AND AVAILABLE T-FUND)
           B_Open:SENSITIVE   = (B_OPEN:SENSITIVE AND AVAILABLE FUNDINTR)
           B_Edit:SENSITIVE   = (B_EDIT:SENSITIVE AND AVAILABLE FUNDINTR)
           B_Delete:SENSITIVE = (GL_DEVELOP)
           B_clear:SENSITIVE  = (/*B_clear:SENSITIVE AND*/ LC_TYPE <> "")
           B_PASTE:SENSITIVE  = (/*B_PASTE:SENSITIVE AND*/ LC_TYPE <> "")
           B_ONE:SENSITIVE    = (/*B_ONE:SENSITIVE   AND*/ LC_TYPE  = "")
           B_ALL:SENSITIVE    = (/*B_ALL:SENSITIVE   AND*/ LC_TYPE  = "").
           
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPD_SETTING MAIN-WIN 
PROCEDURE UPD_SETTING :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
    ASSIGN F_DESC:SCREEN-VALUE = T-FUND.FUND_DESC.
    CASE LC_ACTION:
        WHEN "ADD" THEN DO:
            ASSIGN FUNDINTR.RATEYear:SENSITIVE  = (RD_CHOICE <> "Y")
                   FUNDINTR.FundCode:SENSITIVE  = (RD_CHOICE = "Y")
                   FUNDINTR.Adjusted:SENSITIVE  = (RD_CHOICE <> "L").
            IF RD_CHOICE = "Y" THEN ASSIGN FUNDINTR.RATEYear:SCREEN-VALUE = T-FUND.FUND_YEAR
                                           FUNDINTR.RATEYear.
                               ELSE ASSIGN FUNDINTR.FundCode:SCREEN-VALUE = T-FUND.FUND_CODE
                                           FUNDINTR.FundCode.
           
        END.
        WHEN "EDIT" THEN DO:
            ASSIGN FUNDINTR.RATEYear:SENSITIVE = NO
                   FUNDINTR.FundCode:SENSITIVE = NO
                /* deny changing Rate value if it is already adjusted */
                   FUNDINTR.FinalRate:SENSITIVE = NOT FUNDINTR.Adjusted
                /* confirming rate of current year not allowed */
                   FUNDINTR.Adjusted:SENSITIVE = gl_develop OR
                                                 (FUNDINTR.RateYear <> STRING(YEAR(TODAY))
                                                  AND NOT FUNDINTR.Adjusted AND RD_CHOICE <> "L").
            
        END.
    END.


        
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VALIDATE-DATA MAIN-WIN 
PROCEDURE VALIDATE-DATA :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF FUNDINTR.RATEYear = "" OR FUNDINTR.FundCode = "" THEN DO:
    MESSAGE "Please Make Sure that All fields Have Value".
    return "error".
END.

IF FundIntr.FinalRate <> 0 AND FUNDS.LoanAccount THEN
  ASSIGN FundIntr.Adjusted = YES.

    
CASE RD_CHOICE:
    WHEN "F" OR WHEN "L" THEN DO: 
        FIND FIRST B-FUNDS WHERE B-FUNDS.FundCode = FUNDINTR.FundCode NO-LOCK NO-ERROR.
        if not available b-funds then do:
            message "Unavailable Fund".
            return "error".
        end.
    END.
    WHEN "Y" THEN DO:
        if INT(FUNDINTR.RATEYear) > YEAR(TODAY) then do:
            MESSAGE "Year Must Be Less Then Or Equal: " YEAR(TODAY).
            return "error".
        end.
    END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

