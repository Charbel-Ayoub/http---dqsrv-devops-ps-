&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  acc\gl\gl-acc.w
      PURPOSE:  G/Ledger Accounts
   PARAMETERS:  Input        CHART-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996

======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE DIR              dev\<username>\

&SCOPED-DEFINE MODULE           ACCOUNTS
&SCOPED-DEFINE MAIN-TABLE       ACCOUNTS
&SCOPED-DEFINE MAIN-KEY         ACCOUNTS.PIN
&SCOPED-DEFINE MAIN-KEY1        
&SCOPED-DEFINE MAIN-LOG         String(ACCOUNTS.PIN,">>>>>>>9") + "-" + String(ACCOUNTS.PIN_Seq,"99")
&SCOPED-DEFINE MAIN-WHERE       WHERE ACCOUNTS.GL_NO = CHART.GL_NO
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     Acc_SDate Cur_Code EDITOR-2 Last_Trans lc_CurDesc Open_Date lc_FullName li_UPIN ~
 CHART.GL_Desc CHART.GL_No ACCOUNTS.SOA_Period
&SCOPED-DEFINE BUTTONS-2        
/*&SCOPED-DEFINE BUT2-LIST      */
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF       
/*&SCOPED-DEFINE M-ANXT-P         used in case of Add  */
&SCOPED-DEFINE M-NXT-P          Accounts.Acc_Name
&SCOPED-DEFINE M-DEL-MSG        "A/c no: " + String(ACCOUNTS.PIN,">>>>>>>9") + "-" ~
    + String(ACCOUNTS.PIN_Seq,"99") SKIP(1) ~
      "Proceed with DELETE"
    

/* DQ-CHANGE - The MAIN-VALIDATE is an include file for TABLE Validation
   on OK Button, UNCOMMENT and use if REQUIRED...
&SCOPED-DEFINE MAIN-VALIDATE    
*/

/* DQ-CHANGE - The MANDATORY-LIST is a SPACE separated list of fields in 
   BOTH the MAIN-UPDATE-FRAME and CHILD-UPDATE-FRAME that must not be left
   empty when OK Button is Pressed */
&SCOPED-DEFINE MANDATORY-LIST PIN Acc_Name


/* DQ-CHANGE - The CALCULATOR-LIST is a COMMA separated list of NUMERIC fields 
   where HELP will invoke the util\Calc.w program
&SCOPED-DEFINE CALCULATOR-LIST  */

/* DQ-CHANGE - The CALENDAR-LIST is a COMMA separated list of DATE fields 
   where HELP will invoke the util\Calendar.w program
&SCOPED-DEFINE CALENDAR-LIST    */

/* DQ-CHANGE - The CAPS-LIST is a COMMA separated list of fields in 
   BOTH the MAIN-UPDATE-FRAME and CHILD-UPDATE-FRAME that will be changed
   to CAPS on ANY PRINTABLE 
&SCOPED-DEFINE CAPS-LIST        */

/* DQ-CHANGE - The RETURN-LIST is a COMMA separated list of fields of type
   CHECKBOX, RADIO-BUTTONS or COMBO-BOX that will move ON RETURN */
&SCOPED-DEFINE RETURN-LIST    ACCOUNTS.Acc_Status

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER CHART-RECID AS RECID.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR CHART-RECID AS RECID NO-UNDO.
      FIND CHART WHERE CHART.GL_NO = "51210029" NO-LOCK NO-ERROR.
      IF AVAILABLE CHART THEN CHART-RECID = RECID(CHART).
                         ELSE CHART-RECID = ?.
   END.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LC_GLNO  LIKE CHART.GL_NO.
DEF VAR LC_ADDRESS AS CHAR NO-UNDO.

{incl\GetCur.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACCOUNTS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ACCOUNTS.PIN ACCOUNTS.PIN_Seq ~
ACCOUNTS.Acc_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ACCOUNTS ~
      WHERE ACCOUNTS.GL_No = CHART.GL_NO NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ACCOUNTS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ACCOUNTS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS ACCOUNTS.Acc_Status 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Acc_Status ~{&FP2}Acc_Status ~{&FP3}
&Scoped-define ENABLED-TABLES ACCOUNTS
&Scoped-define FIRST-ENABLED-TABLE ACCOUNTS
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW Bn_Balance Bn_Statement 
&Scoped-Define DISPLAYED-FIELDS ACCOUNTS.Open_Date ACCOUNTS.Last_Trans ~
ACCOUNTS.Acc_SDate ACCOUNTS.Acc_Status 
&Scoped-Define DISPLAYED-OBJECTS Lc_MGL ORDER-FILL Lc_GLDesc lc_Cur-Desc ~
ld_FC-Bal ld_LC-Bal LD_Rate ld_CC-Bal ld_CC_Rate lc_Entity 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL lc_Cur-Desc RECT-15 ld_FC-Bal ld_LC-Bal ~
ld_CC-Bal ld_CC_Rate ACCOUNTS.Open_Date ACCOUNTS.Last_Trans ~
ACCOUNTS.Acc_SDate ACCOUNTS.Acc_Status lc_Entity 
&Scoped-define List-2 ACCOUNTS.PIN ACCOUNTS.Acc_Name LC_SOAFRQ ~
ACCOUNTS.Adr_Seq ACCOUNTS.Acc_Status 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Balance 
     LABEL "Balances &Details":L 
     SIZE 49.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Statement 
     LABEL "&Statement of Account":L 
     SIZE 49.6 BY 1.14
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

DEFINE VARIABLE lc_Cur-Desc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Currency" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 39.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_Entity AS CHARACTER FORMAT "X(256)":U 
     LABEL "Person" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 95.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_GLDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 105.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_MGL AS CHARACTER FORMAT "99-999-99.9":U INITIAL "0" 
     LABEL "Accounts of G/L" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ld_CC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DB":U INITIAL 0 
     LABEL "CC" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ld_CC_Rate AS DECIMAL FORMAT ">>>,>>9.99<<<<<":U INITIAL 0 
     LABEL "Book Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE ld_FC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DB":U INITIAL 0 
     LABEL "FC" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ld_LC-Bal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DB":U INITIAL 0 
     LABEL "LBP" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Rate AS DECIMAL FORMAT ">>>,>>9.99<<<<<":U INITIAL 0 
     LABEL "Book Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.8 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 52.4 BY 8.81.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 107 BY 1.86.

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

DEFINE VARIABLE EDITOR-2 AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 74.4 BY 7.57
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_CurDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_FullName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 74.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_UPIN AS CHARACTER FORMAT "X(11)":U INITIAL "0" 
     LABEL "A/c No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_SOAFRQ AS CHARACTER INITIAL "M" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Monthly", "M",
"&Quarterly", "Q",
"&Half-Yearly", "H",
"&Yearly", "Y",
"&No Statement", "N"
     SIZE 18 BY 4.43
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 108 BY 1.86.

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
      ACCOUNTS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ACCOUNTS.PIN COLUMN-LABEL "PIN" COLUMN-FGCOLOR 4
      ACCOUNTS.PIN_Seq COLUMN-LABEL "A/c" COLUMN-FGCOLOR 4
      ACCOUNTS.Acc_Name FORMAT "X(35)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 53 BY 14.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     CHART.GL_No AT ROW 1.19 COL 15.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CHART.GL_Desc AT ROW 1.19 COL 33.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 74.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     ACCOUNTS.PIN AT ROW 2.43 COL 15.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     Lc_FullName AT ROW 2.43 COL 33.8 COLON-ALIGNED NO-LABEL
     Li_UPIN AT ROW 3.67 COL 15.2 COLON-ALIGNED
     ACCOUNTS.Acc_Name AT ROW 3.67 COL 47.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Description"
          VIEW-AS FILL-IN 
          SIZE 60.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ACCOUNTS.Cur_Code AT ROW 4.91 COL 15.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     lc_CurDesc AT ROW 4.91 COL 21.8 COLON-ALIGNED NO-LABEL
     ACCOUNTS.User_No AT ROW 6.1 COL 94.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     LC_SOAFRQ AT ROW 6.14 COL 17.2 HELP
          "Statement of Account Frequency" NO-LABEL
     ACCOUNTS.Adr_Seq AT ROW 7.33 COL 44.4 COLON-ALIGNED HELP
          "Enter Address no (0 if not related to a specific Address)" DEBLANK  AUTO-RETURN 
          LABEL "&Address"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ACCOUNTS.Open_Date AT ROW 7.33 COL 94.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     EDITOR-2 AT ROW 8.57 COL 35.8 NO-LABEL
     ACCOUNTS.SOA_Period AT ROW 10.91 COL 15.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     ACCOUNTS.Acc_Status AT ROW 12.14 COL 17.2
          VIEW-AS TOGGLE-BOX
          SIZE 15.6 BY 1
          FGCOLOR 1 FONT 4
     ACCOUNTS.Acc_SDate AT ROW 13.38 COL 15.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     ACCOUNTS.Last_Trans AT ROW 14.62 COL 15.2 COLON-ALIGNED
          LABEL "Last Trans."
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     B_OK_MAIN AT ROW 18.33 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.33 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.33 COL 80
     BN_Prev_Main AT ROW 18.33 COL 85.6
     BN_Next_Main AT ROW 18.33 COL 91.2
     BN_Last_Main AT ROW 18.33 COL 96.8
     B_HELP_MAIN AT ROW 18.33 COL 103.4 HELP
          "Help"
     "SOA Frq:" VIEW-AS TEXT
          SIZE 9.8 BY .81 AT ROW 6.14 COL 6.8
     RECT-8 AT ROW 18.05 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 111.2 BY 20.1
         FONT 8
         TITLE "Entity Account":L.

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
         AT COL 25.21 ROW 4.31
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 85.8 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 91.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 97 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 102.6 HELP
          "Exit this Process"
     Lc_MGL AT ROW 1.71 COL 55 COLON-ALIGNED
     ORDER-FILL AT ROW 1.76 COL 77.6 COLON-ALIGNED NO-LABEL
     Lc_GLDesc AT ROW 3.24 COL 2.4 NO-LABEL
     MAIN-BRW AT ROW 4.43 COL 2.4 HELP
          "Select Account"
     lc_Cur-Desc AT ROW 4.43 COL 66.4 COLON-ALIGNED
     Bn_Balance AT ROW 5.95 COL 58.2 HELP
          "Get Account Balances"
     Bn_Statement AT ROW 7.14 COL 58.2 HELP
          "Display Statement of A/c"
     ld_FC-Bal AT ROW 8.62 COL 77.4 COLON-ALIGNED
     ld_LC-Bal AT ROW 9.71 COL 77.4 COLON-ALIGNED
     LD_Rate AT ROW 10.81 COL 77.4 COLON-ALIGNED
     ld_CC-Bal AT ROW 12.19 COL 77.4 COLON-ALIGNED
     ld_CC_Rate AT ROW 13.29 COL 77.4 COLON-ALIGNED
     ACCOUNTS.Open_Date AT ROW 14.62 COL 91 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     ACCOUNTS.Last_Trans AT ROW 15.71 COL 91 COLON-ALIGNED
          LABEL "Last Transaction"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     ACCOUNTS.Acc_SDate AT ROW 16.81 COL 91 COLON-ALIGNED
          LABEL "at"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     ACCOUNTS.Acc_Status AT ROW 16.95 COL 76.6
          VIEW-AS TOGGLE-BOX
          SIZE 12.4 BY .81
          FGCOLOR 1 FONT 4
     lc_Entity AT ROW 19.29 COL 12.4 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.29 COL 2.4
     RECT-15 AT ROW 5.71 COL 57
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 111.2 BY 20.1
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
         TITLE              = "General Ledger Accounts"
         COLUMN             = 6.4
         ROW                = 2
         HEIGHT             = 20.1
         WIDTH              = 111.2
         MAX-HEIGHT         = 20.1
         MAX-WIDTH          = 111.2
         VIRTUAL-HEIGHT     = 20.1
         VIRTUAL-WIDTH      = 111.2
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
/* BROWSE-TAB MAIN-BRW Lc_GLDesc MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_SDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX ACCOUNTS.Acc_Status IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GLACC-MAIN".

/* SETTINGS FOR FILL-IN ACCOUNTS.Last_Trans IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN lc_Cur-Desc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN lc_Entity IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Lc_GLDesc IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN Lc_MGL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_CC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_CC_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_FC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_LC-Bal IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Rate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.Open_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_Name IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_SDate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX ACCOUNTS.Acc_Status IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ACCOUNTS.Adr_Seq IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-HELP                                                 */
ASSIGN 
       ACCOUNTS.Adr_Seq:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GLACC-FORM".

/* SETTINGS FOR FILL-IN ACCOUNTS.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR EDITOR-2 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       EDITOR-2:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN CHART.GL_Desc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CHART.GL_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.Last_Trans IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN lc_CurDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Lc_FullName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_SOAFRQ IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN Li_UPIN IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.Open_Date IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.PIN IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       ACCOUNTS.PIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.SOA_Period IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCOUNTS.User_No IN FRAME MAIN-UPDATE-FRAME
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

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ACCOUNTS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ACCOUNTS.GL_No = CHART.GL_NO"
     _FldNameList[1]   > ims.ACCOUNTS.PIN
"ACCOUNTS.PIN" "PIN" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.ACCOUNTS.PIN_Seq
"ACCOUNTS.PIN_Seq" "A/c" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.ACCOUNTS.Acc_Name
"ACCOUNTS.Acc_Name" ? "X(35)" "character" ? ? 4 ? ? ? no ?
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Entity Account */
DO:
  DEF VAR i            as int no-undo.
  
  IF LC_Action = "Add" THEN DO:
     Assign ACCOUNTS.GL_NO = LC_GLNO
            ACCOUNTS.PIN:SENSITIVE = yes.
  END.
  ELSE DO:
     Assign lc_SOAFRQ:SCREEN-VALUE = ACCOUNTS.SOA_FRQ
            ACCOUNTS.PIN:SENSITIVE = no
            Li_UPIN:SCREEN-VALUE = Trim(STRING(ACCOUNTS.PIN, ">>>>>>9")) + "-" +
                                   STRING(ACCOUNTS.PIN_Seq, "99").
     FIND ADDRESS WHERE ADDRESS.PIN = ACCOUNTS.PIN
                    AND ADDRESS.Adr_Seq = ACCOUNTS.Adr_Seq NO-LOCK NO-ERROR.
     RUN Fill_Address.
     EDITOR-2:SCREEN-VALUE = lc_Address.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Entity Account */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ACCOUNTS.Acc_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Acc_Status MAIN-WIN
ON VALUE-CHANGED OF ACCOUNTS.Acc_Status IN FRAME MAIN-UPDATE-FRAME /* Stopped */
DO:
  Assign ACCOUNTS.Acc_SDate = TODAY
         ACCOUNTS.Acc_SDate:SCREEN-VALUE = string(TODAY, "99/99/9999").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME ACCOUNTS.Acc_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Acc_Status MAIN-WIN
ON VALUE-CHANGED OF ACCOUNTS.Acc_Status IN FRAME MAIN-FRAME /* Stopped */
DO:
   {incl\NoChgTb.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ACCOUNTS.Adr_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Adr_Seq MAIN-WIN
ON HELP OF ACCOUNTS.Adr_Seq IN FRAME MAIN-UPDATE-FRAME /* Address */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  DEF VAR LI_PIN    AS INT NO-UNDO.

  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LH_PARENT:SENSITIVE = no
         LI_PIN              = INTEGER(ACCOUNTS.PIN:SCREEN-VALUE).

  RUN help\Adr_no.w(LI_PIN, True, INPUT-OUTPUT LC_RETURN).
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO:
     ASSIGN SELF:SCREEN-VALUE = LC_RETURN
            {&SELF-NAME}.
     FIND ADDRESS WHERE ADDRESS.PIN     = LI_PIN
                    AND ADDRESS.Adr_Seq = {&SELF-NAME} NO-LOCK NO-ERROR.
     RUN Fill_Address.
     EDITOR-2:SCREEN-VALUE = LC_Address.
  END.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.Adr_Seq MAIN-WIN
ON LEAVE OF ACCOUNTS.Adr_Seq IN FRAME MAIN-UPDATE-FRAME /* Address */
DO:
   ASSIGN {&SELF-NAME}.
   FIND ADDRESS WHERE ADDRESS.PIN = INTEGER(ACCOUNTS.PIN:SCREEN-VALUE)
                  AND ADDRESS.Adr_Seq = {&SELF-NAME}
                      NO-LOCK NO-ERROR.
   IF AVAILABLE ADDRESS OR
      {&SELF-NAME} = 0 THEN DO:
      RUN Fill_Address.
      EDITOR-2:SCREEN-VALUE = LC_Address.
   END.
   ELSE DO:
      EDITOR-2:SCREEN-VALUE = "*** INVALID ADDRESS ***".
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Balance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Balance MAIN-WIN
ON CHOOSE OF Bn_Balance IN FRAME MAIN-FRAME /* Balances Details */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\AcBal.w (BUFFER ACCOUNTS).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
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
&Scoped-define SELF-NAME Bn_Statement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Statement MAIN-WIN
ON CHOOSE OF Bn_Statement IN FRAME MAIN-FRAME /* Statement of Account */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\AcSOA.w (BUFFER ACCOUNTS, ?).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LC_SOAFRQ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SOAFRQ MAIN-WIN
ON RETURN OF LC_SOAFRQ IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN ACCOUNTS.SOA_Frq = SELF:SCREEN-VALUE.
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SOAFRQ MAIN-WIN
ON VALUE-CHANGED OF LC_SOAFRQ IN FRAME MAIN-UPDATE-FRAME
DO:
  Assign ACCOUNTS.SOA_Frq = self:SCREEN-VALUE.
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
   IF AVAILABLE ACCOUNTS THEN DO:
      ASSIGN Bn_Balance:SENSITIVE   = (ENTRY(1,Bn_Balance:PRIVATE-DATA) = "1")
             Bn_Statement:SENSITIVE = (ENTRY(1,Bn_Statement:PRIVATE-DATA) = "1").
      IF ACCOUNTS.Cur_Code = "01"
         THEN Assign LD_FC-Bal:VISIBLE IN FRAME MAIN-FRAME = no
                     LD_Rate:VISIBLE IN FRAME MAIN-FRAME   = no.
         ELSE Assign LD_FC-Bal:VISIBLE IN FRAME MAIN-FRAME = yes
                     LD_Rate:VISIBLE IN FRAME MAIN-FRAME   = yes.
      DISPLAY LD_Rate WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN Bn_Balance:SENSITIVE   = no
             Bn_Statement:SENSITIVE = no.
      HIDE {&LIST-1}
        IN FRAME {&FRAME-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ACCOUNTS.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.PIN MAIN-WIN
ON HELP OF ACCOUNTS.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_FullName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINHelp.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCOUNTS.PIN MAIN-WIN
ON LEAVE OF ACCOUNTS.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_FullName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINLeave.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
  
  ASSIGN ACCOUNTS.Acc_Name = LC_FULLNAME
         ACCOUNTS.CUR_CODE = CHART.CUR_CODE.
  DISPLAY LC_FULLNAME
          ACCOUNTS.CUR_CODE
     WITH FRAME MAIN-UPDATE-FRAME.
  FIND PERSONS WHERE PERSONS.PIN = INTEGER(ACCOUNTS.PIN:SCREEN-VALUE) NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN NO-APPLY.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "PIN Status Must Be NORMAL."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
         
  FIND CURRENCY WHERE CURRENCY.Cur_Code = CHART.Cur_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN 
    {incl\MsgRNA.i "CY0001"}
  ASSIGN {&SELF-NAME}
         LC_CURDESC           = CURRENCY.CUR_DESC
         ACCOUNTS.Acc_SDate   = TODAY
         ACCOUNTS.Acc_Status  = no
         ACCOUNTS.Adr_Seq     = 1
         ACCOUNTS.Last_Trans  = TODAY
         ACCOUNTS.Open_Date   = TODAY
         ACCOUNTS.PIN         = {&SELF-NAME}
         ACCOUNTS.SOA_Frq     = "M"
         ACCOUNTS.SOA_Period  = MONTH(TODAY) - 1
         ACCOUNTS.User_No     = GI_Userno.
  FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.PIN = {&SELF-NAME}
                           NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER
     THEN ACCOUNTS.PIN_Seq = MAIN-BUFFER.PIN_Seq + 1.
     ELSE ACCOUNTS.PIN_Seq = 1.

  ASSIGN LI_UPIN = STRING({&SELF-NAME}, ">>>>>>>9") + "-" +
                   STRING(ACCOUNTS.PIN_Seq, "99").
  DISPLAY ACCOUNTS.Acc_Name    
          ACCOUNTS.Acc_SDate   
          ACCOUNTS.Acc_Status  
          ACCOUNTS.Adr_Seq     
          ACCOUNTS.Last_Trans  
          ACCOUNTS.Open_Date   
          ACCOUNTS.SOA_Period  
          ACCOUNTS.User_No
          LC_CURDESC
          LI_UPIN
     WITH FRAME MAIN-UPDATE-FRAME.

  FIND ADDRESS WHERE ADDRESS.PIN = {&SELF-NAME}
                 AND ADDRESS.Adr_Seq = ACCOUNTS.Adr_Seq NO-LOCK NO-ERROR.
  RUN Fill_Address.
  EDITOR-2:SCREEN-VALUE = LC_Address.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND CHART WHERE RECID(CHART) = CHART-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE CHART THEN DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.
ASSIGN LC_GLNO      = CHART.GL_NO
       LC_MGL       = LC_GLNO
       LC_GLDESC    = CHART.GL_DESC.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\NoWindow.i}
&ELSE
{incl\UIB_Now.i}                         /* DO NOT REMOVE */
&ENDIF
ASSIGN CURRENT-WINDOW:TITLE = "General Ledger 3rd-Party Accounts".
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{acc\gl\gl-acc.msc}                 /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY Lc_MGL ORDER-FILL Lc_GLDesc lc_Cur-Desc ld_FC-Bal ld_LC-Bal LD_Rate 
          ld_CC-Bal ld_CC_Rate lc_Entity 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE ACCOUNTS THEN 
    DISPLAY ACCOUNTS.Open_Date ACCOUNTS.Last_Trans ACCOUNTS.Acc_SDate 
          ACCOUNTS.Acc_Status 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW Bn_Balance Bn_Statement ACCOUNTS.Acc_Status 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY Lc_FullName Li_UPIN lc_CurDesc LC_SOAFRQ EDITOR-2 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE ACCOUNTS THEN 
    DISPLAY ACCOUNTS.PIN ACCOUNTS.Acc_Name ACCOUNTS.Cur_Code ACCOUNTS.User_No 
          ACCOUNTS.Adr_Seq ACCOUNTS.Open_Date ACCOUNTS.SOA_Period 
          ACCOUNTS.Acc_Status ACCOUNTS.Acc_SDate ACCOUNTS.Last_Trans 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE CHART THEN 
    DISPLAY CHART.GL_No CHART.GL_Desc 
      WITH FRAME MAIN-UPDATE-FRAME.
  ENABLE ACCOUNTS.PIN ACCOUNTS.Acc_Name LC_SOAFRQ ACCOUNTS.Adr_Seq 
         ACCOUNTS.Acc_Status B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Address MAIN-WIN 
PROCEDURE Fill_Address :
/* -----------------------------------------------------------
  Purpose:     Fill Address Editor
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   DEF VAR CRLF AS CHAR NO-UNDO.
   CRLF = chr(13) + chr(10).
   IF AVAILABLE ADDRESS THEN
      Assign lc_Address = (IF ADDRESS.CoName <> "" 
                              THEN ADDRESS.CoName + CRLF ELSE "") +
                          ADDRESS.Adr_Line1 + CRLF + 
                          ADDRESS.Adr_Line2 + CRLF + 
                          ADDRESS.Adr_Line3 + CRLF + 
                          "Postal Code: " + ADDRESS.Adr_Key + CRLF + 
                          (IF ADDRESS.Adr_POBOX <> ""
                              THEN "POBox: " + ADDRESS.Adr_Pobox + CRLF 
                              ELSE "") + 
                          (IF ADDRESS.Adr_Telex <> ""
                              THEN "Telex: " + ADDRESS.Adr_Telex + CRLF 
                              ELSE "") + 
                          "Phones: " + ADDRESS.Adr_Phone[1] +
                                 " " + ADDRESS.Adr_Phone[2] +
                                 " " + ADDRESS.Adr_Phone[3] + CRLF + 
                          "Faxes: " + ADDRESS.Adr_Fax[1] +
                                " " + ADDRESS.Adr_Fax[2] + 
                                " " + ADDRESS.Adr_Fax[3].
   ELSE
      IF INTEGER(ACCOUNTS.Adr_Seq) = 0
         THEN Assign lc_Address = CRLF + CRLF + " NOT RELATED TO AN ADDRESS! ".
         ELSE Assign lc_Address = CRLF + CRLF + " ERROR - ADDRESS NOT FOUND ON FILE! ".
  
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
              holds the Security Vector. */

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


