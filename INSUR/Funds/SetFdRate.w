&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-FundRate NO-UNDO LIKE FUNDRATE.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\SetFdRate.w
      PURPOSE:  Update Fund Rates
   PARAMETERS:  Input        PC_List  /*List Of Funds*/
                             PD_Date  
                Output       None
       AUTHOR:  J.Roukoz
      CREATED:  December 11, 2001
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           SETFDRATE
&SCOPED-DEFINE MAIN-TABLE       t-FUNDRATE
&SCOPED-DEFINE MAIN-KEY         t-FUNDRATE.RateYear 
&SCOPED-DEFINE MAIN-KEY1        t-FUNDRATE.FundCode
&SCOPED-DEFINE MAIN-KEY2        t-FUNDRATE.FundRate

&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        

&SCOPED-DEFINE MAIN-LOG         t-FUNDRATE.RateYear + "-" + t-FUNDRATE.FundCode + "-" + STRING(t-FUNDRATE.FundMonth) 
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK,~
                                EACH FUNDS    WHERE FUNDS.FundCode    = t-FUNDRATE.FundCode NO-LOCK,~
                                EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.Cur_Code

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          t-FUNDRATE.FundCode
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL           */
&SCOPED-DEFINE M-DEL-MSG        /* "Proceed with DELETE"*/
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */


/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT  PARAMETER Pc_List  AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER Pd_Date  AS DATE NO-UNDO.
    
&ELSE
   DO:
      DEF VAR PC_List  AS CHAR NO-UNDO.
      DEF VAR PD_Date  AS DATE NO-UNDO.
      ASSIGN PC_LIST = "A,B,GF-LBP,_CA-02"
             PD_DATE = 5/22/2002.
   END.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1,2".

{incl\GetCur.i}

DEF VAR LI_I AS INT NO-UNDO.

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
&Scoped-define INTERNAL-TABLES T-FundRate FUNDS CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-FundRate.FundCode FUNDS.FundDesc ~
CURRENCY.Cur_Short T-FundRate.SBIDValue[31] T-FundRate.SASKValue[31] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-FundRate.SBIDValue[31] ~
T-FundRate.SASKValue[31] 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-FundRate
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-FundRate
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-FundRate NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-FundRate.FundCode NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.Cur_Code NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-FundRate NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-FundRate.FundCode NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-FundRate FUNDS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-FundRate
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW FUNDS
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define FIELDS-IN-QUERY-MAIN-UPDATE-FRAME T-FundRate.FundCode 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ~
T-FundRate.FundCode 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-UPDATE-FRAME T-FundRate
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-UPDATE-FRAME T-FundRate
&Scoped-define QUERY-STRING-MAIN-UPDATE-FRAME FOR EACH T-FundRate SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-UPDATE-FRAME OPEN QUERY MAIN-UPDATE-FRAME FOR EACH T-FundRate SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-UPDATE-FRAME T-FundRate
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-UPDATE-FRAME T-FundRate


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW Btn_Update lc_msg 
&Scoped-Define DISPLAYED-OBJECTS Ld_date lc_msg ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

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

DEFINE BUTTON Btn_Update 
     LABEL "Update Fund Rate..." 
     SIZE 28.6 BY 1.14
     FONT 4.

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

DEFINE VARIABLE lc_msg AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 108.2 BY 5.52
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE Ld_date AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 19.8 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.4 BY 2.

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
DEFINE QUERY MAIN-BRW FOR 
      T-FundRate, 
      FUNDS, 
      CURRENCY SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      T-FundRate SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-FundRate.FundCode COLUMN-LABEL " Fund Code" FORMAT "X(15)":U
      FUNDS.FundDesc COLUMN-LABEL " Financial Instrument Name" FORMAT "X(50)":U
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(7)":U COLUMN-FONT 8
      T-FundRate.SBIDValue[31] COLUMN-LABEL " B I D   R a t e" FORMAT ">>>,>>>,>>9.9<<<<<<":U
            COLUMN-FGCOLOR 12 COLUMN-FONT 8
      T-FundRate.SASKValue[31] COLUMN-LABEL " A S K   R a t e" FORMAT ">>>,>>>,>>9.9<<<<<<":U
            COLUMN-FONT 8
  ENABLE
      T-FundRate.SBIDValue[31]
      T-FundRate.SASKValue[31]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 108.2 BY 8.29
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     T-FundRate.FundCode AT ROW 2.57 COL 23 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     B_OK_MAIN AT ROW 6.81 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 6.81 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 6.81 COL 47.6
     BN_Prev_Main AT ROW 6.81 COL 53.2
     BN_Next_Main AT ROW 6.81 COL 58.8
     BN_Last_Main AT ROW 6.81 COL 64.4
     B_HELP_MAIN AT ROW 6.81 COL 71.4 HELP
          "Help"
     RECT-8 AT ROW 6.52 COL 2.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 19.4 ROW 1.71
         SIZE 78 BY 9.33
         TITLE "Updating Fund Rate".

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
         AT COL 37.6 ROW 3.86
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.2 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 14.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.4 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 93.4 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 99 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 104.6 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 110.2 HELP
          "Exit this Process"
     Ld_date AT ROW 1.76 COL 48.8 COLON-ALIGNED
     MAIN-BRW AT ROW 3.52 COL 2.6 HELP
          "Select Fund Rates"
     Btn_Update AT ROW 12.24 COL 40.8 HELP
          "Update Fund Rate"
     lc_msg AT ROW 13.81 COL 2.6 NO-LABEL
     ORDER-FILL AT ROW 1.76 COL 68.2 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.24 COL 2.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116.8 BY 18.67
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-FundRate T "?" NO-UNDO ims FUNDRATE
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Update Fund Rates"
         COLUMN             = 7.8
         ROW                = 3.67
         HEIGHT             = 18.67
         WIDTH              = 117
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
/* BROWSE-TAB MAIN-BRW Ld_date MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SETFDRATE-MAIN".

ASSIGN 
       lc_msg:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN Ld_date IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "SETFDRATE-FORM".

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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-FundRate,ims.FUNDS WHERE Temp-Tables.T-FundRate ... ...,ims.CURRENCY WHERE ims.FUNDS   ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "FUNDS.FundCode = T-FundRate.FundCode"
     _JoinCode[3]      = "ims.CURRENCY.Cur_Code = ims.FUNDS.Cur_Code"
     _FldNameList[1]   > Temp-Tables.T-FundRate.FundCode
"T-FundRate.FundCode" " Fund Code" "X(15)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.FUNDS.FundDesc
"FUNDS.FundDesc" " Financial Instrument Name" "X(50)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" "X(7)" "character" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-FundRate.SBIDValue[31]
"T-FundRate.SBIDValue[31]" " B I D   R a t e" ? "decimal" ? 12 8 ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-FundRate.SASKValue[31]
"T-FundRate.SASKValue[31]" " A S K   R a t e" ? "decimal" ? ? 8 ? ? ? yes ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _TblList          = "Temp-Tables.T-FundRate"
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
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Update
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Update MAIN-WIN
ON CHOOSE OF Btn_Update IN FRAME MAIN-FRAME /* Update Fund Rate... */
DO:
   def var dDiff as dec no-undo.
   ASSIGN LC_MSG = "".
   FOR EACH T-FUNDRATE ,
       each funds where funds.fundcode = t-fundrate.fundcode no-lock:
       IF T-FUNDRATE.SBIDVALUE[31] = 0 OR T-FUNDRATE.SASKVALUE[31] = 0 THEN DO:
          LC_MSG = LC_MSG + CHR(10) + "FUND " + T-FUNDRATE.FUNDCODE + ": BID Price or ASK Price not declared!".
          NEXT.
       END.
       IF T-FUNDRATE.SBIDVALUE[31] > T-FUNDRATE.SASKVALUE[31] THEN DO:
          LC_MSG = LC_MSG + CHR(10) + "FUND " + T-FUNDRATE.FUNDCODE + ": BID Price Cannot be Greater than ASK Price!".
          NEXT.
       END.
        IF FUNDS.MaxAskBidSpread > 0 THEN DO:
           dDiff = T-FUNDRATE.SASKVALUE[31] - T-FUNDRATE.SBIDVALUE[31].
           IF dDiff > FUNDS.MaxAskBidSpread THEN DO:
              LL_Work = no.
              MESSAGE "New BID/ASK Values Exceeds Maximum Defined Spread! for Fund: " + T-FUNDRATE.FUNDCODE SKIP(1)
                      "         Sure you would to Proceed?" SKIP(1) 
                 VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "BID/ASK Prices Tolerance Exceeded!"
               UPDATE LL_Work.
              IF NOT LL_Work THEN DO:
                 LC_MSG = LC_MSG + CHR(10) + "FUND " + T-FUNDRATE.FUNDCODE + 
                          ": New BID/ASK Values Exceeds Maximum Defined Spread!".
                 next.
              END.
           END.
        END.
        dDiff = T-FUNDRATE.SBIDVALUE[01] - T-FUNDRATE.SBIDVALUE[31].
        IF FUNDS.MaxRateDiff > 0 AND
           ABSOLUTE(dDiff) > FUNDS.MaxRateDiff AND
           T-FUNDRATE.SBIDVALUE[01] > 0 THEN DO:
           LL_Work = no.
           MESSAGE "New BID Price Exceeds Price Variation Tolerance! for Fund: " + T-FUNDRATE.FUNDCODE SKIP(1)
                   "Sure you would to Proceed?" SKIP(1) 
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Price Variation Tolerance Exceeded!"
            UPDATE LL_Work.
           IF NOT LL_Work THEN DO:
              LC_MSG = LC_MSG + CHR(10) + "FUND " + T-FUNDRATE.FUNDCODE + 
                       ": New BID Price Exceeds Price Variation Tolerance!".
              next.
           END.
        END.
     
        dDiff = T-FUNDRATE.SASKVALUE[01] - T-FUNDRATE.SASKVALUE[31].
        IF FUNDS.MaxRateDiff > 0 AND
           ABSOLUTE(dDiff) > FUNDS.MaxRateDiff AND
           T-FUNDRATE.SASKVALUE[01] > 0 THEN DO:
           LL_Work = no.
           MESSAGE "New ASK Price Exceeds Price Variation Tolerance! for Fund: " + T-FUNDRATE.FUNDCODE SKIP(1)
                   "Sure you would to Proceed?" SKIP(1) 
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Price Variation Tolerance Exceeded!"
            UPDATE LL_Work.
           IF NOT LL_Work THEN DO:
              LC_MSG = LC_MSG + CHR(10) + "FUND " + T-FUNDRATE.FUNDCODE + 
                       ": New ASK Price Exceeds Price Variation Tolerance!".
              next.
           END.
        END.

   END.
   IF LC_MSG <> "" THEN DO:
      LC_MSG:screen-value = LC_MSG.
      RETURN NO-APPLY.
   END.
   LL_Work = no.
   MESSAGE "Sure you want to Confirm Updating Rates?" 
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
   UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   Run Update_Rate.
   APPLY "CHOOSE" TO Btn_Done.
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN LD_DATE = PD_DATE .
/*IF PD_DATE = TODAY THEN DO:
 *    MESSAGE "Date must be less then TODAY, Please use F/I Command...".
 *    Return "Error".
 * END.*/
LC_MSG = "".
DO LI_I = 1 TO NUM-ENTRIES(PC_LIST):
    FIND FUNDS WHERE FUNDS.FundCode = ENTRY(LI_I,PC_LIST)      NO-LOCK NO-ERROR.
    IF NOT AVAILABLE FUNDS OR  FUNDS.FUNDTYPE <> "2" THEN NEXT.

    FIND FUNDRATE WHERE FUNDRATE.RateYear  = STRING(YEAR(PD_DATE),"9999") 
                    AND FUNDRATE.FundCode  = ENTRY(LI_I,PC_LIST)
                    AND FUNDRATE.FundMonth = MONTH(PD_DATE)       NO-LOCK NO-ERROR.
    /* IF AVAILABLE FUNDRATE AND FUNDRATE.UPDATD_RATE[day(PD_DATE)] = "Y" THEN NEXT.*/ 
    CREATE t-FUNDRATE. 
    ASSIGN t-FUNDRATE.FundCode  = ENTRY(LI_I,PC_LIST).
    IF AVAILABLE FUNDRATE then assign t-FUNDRATE.SBIDVALUE[31] = FUNDRATE.SBIDVALUE[day(PD_DATE)]
                                      t-FUNDRATE.SASKVALUE[31] = FUNDRATE.SASKVALUE[day(PD_DATE)]
                                      t-FUNDRATE.SBIDVALUE[01] = FUNDRATE.SBIDVALUE[day(PD_DATE)]
                                      t-FUNDRATE.SASKVALUE[01] = FUNDRATE.SASKVALUE[day(PD_DATE)].
/*    IF GL_DEVELOP OR YES THEN DO:
 *        ASSIGN LC_MSG = LC_MSG + CHR(10) + FUNDS.FundCode + ": Bid = " + STRING(FUNDRATE.SBIDVALUE[day(PD_DATE)])
 *                                                          + "/ Ask = " + STRING(FUNDRATE.SASKVALUE[day(PD_DATE)]).
 *     END.*/
    
END.                 
   
FIND FIRST T-FUNDRATE NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-FUNDRATE THEN DO:
   MESSAGE " Nothing To Update...".
   Return "Error".
END.

{incl\TM-MainB.i}
{incl\IPAppLib.i}                   /* Application Common Library         */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library         */
{Incl\void.msc}                   /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY Ld_date lc_msg ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW Btn_Update lc_msg 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE T-FundRate THEN 
    DISPLAY T-FundRate.FundCode 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE T-FundRate.FundCode B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\Void.i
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
  ASSIGN B_ADD:SENSITIVE    = NO
         B_EDIT:SENSITIVE   = NO
         B_DELETE:SENSITIVE = NO
         B_OPEN:SENSITIVE   = NO.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE update_rate MAIN-WIN 
PROCEDURE update_rate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LL_OK AS LOG NO-UNDO.
DEF VAR iMonth AS INT NO-UNDO.
DEF VAR iFrom  AS INT NO-UNDO.
DEF VAR iDay   AS INT NO-UNDO.


FOR EACH t-FUNDRATE:
    LL_OK = TRUE.
    REPL-FUND:
    DO iMonth = Month(PD_DATE) TO 12:

/*         FOR EACH FUNDRATE WHERE FUNDRATE.RateYear = STRING(YEAR(PD_DATE),"9999")   */
/*                            AND FUNDRATE.FUNDCode    = t-FUNDRATE.FUNDCODE          */
/*                            AND FUNDRATE.FUNDMonth   >= iMonth EXCLUSIVE:           */
/*             ASSIGN iFrom = (IF iMonth = Month(PD_DATE) THEN Day(PD_DATE) ELSE 1).  */
/*             REPL-DAY:                                                              */
/*             DO iDay = iFrom TO 31:                                                 */
/* /*               IF FUNDRATE.Updatd_Rate[iDay] = "Y" THEN DO:                      */
/*  *                   LL_OK = FALSE.                                                */
/*  *                   LEAVE REPL-DAY.                                               */
/*  *                END.*/                                                           */
/*                Assign FUNDRATE.SBIDVALUE[iDay] = t-FUNDRATE.SBIDVALUE[31]          */
/*                       FUNDRATE.SASKVALUE[iDay] = t-FUNDRATE.SASKVALUE[31].         */
/*             END.                                                                   */
/*             IF iMonth = Month(PD_DATE) THEN                                        */
/*                Assign iDay = Day(PD_DATE)                                          */
/*                       FUNDRATE.Updatd_Rate[iDay] = "Y".                            */
/*             IF NOT LL_OK THEN LEAVE REPL-FUND.                                     */
/*         END.                                                                       */

        FIND FUNDRATE WHERE FUNDRATE.RateYear    = STRING(YEAR(PD_DATE),"9999")
                        AND FUNDRATE.FUNDCode    = t-FUNDRATE.FUNDCODE
                        AND FUNDRATE.FUNDMonth   = iMonth EXCLUSIVE 
                        NO-WAIT NO-ERROR.
        IF  AVAILABLE fundrate THEN DO:
            ASSIGN iFrom = (IF iMonth = Month(PD_DATE) THEN Day(PD_DATE) ELSE 1).
            REPL-DAY:
            DO iDay = iFrom TO 31:
               IF FUNDRATE.Updatd_Rate[iDay] = "Y" AND (iMonth <> Month(PD_DATE) OR iDay <> Day(PD_DATE)) THEN DO:
                  LL_OK = FALSE.
                  LEAVE REPL-DAY.
               END.
               Assign FUNDRATE.SBIDVALUE[iDay] = t-FUNDRATE.SBIDVALUE[31]
                      FUNDRATE.SASKVALUE[iDay] = t-FUNDRATE.SASKVALUE[31].
            END.
            IF iMonth = Month(PD_DATE) THEN
               Assign iDay = Day(PD_DATE)
                      FUNDRATE.Updatd_Rate[iDay] = "Y".
            IF NOT LL_OK THEN LEAVE REPL-FUND.
        END.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

