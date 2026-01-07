&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\bankac.w
      PURPOSE:  Bank Accounts
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           BANKAC

&SCOPED-DEFINE MAIN-TABLE       BANKAC
&SCOPED-DEFINE MAIN-KEY         BANKAC.PIN_Seq
&SCOPED-DEFINE MAIN-LOG         Trim(String(BANKAC.PIN,">>>>>>>9")) + "-" + String(BANKAC.PIN_Seq,"99")
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, EACH PERSONS OF BANKAC NO-LOCK, EACH CURRENCY OF BANKAC NO-LOCK, ~
    EACH ACCOUNTS OF BANKAC 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Bank a/c: " + {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         BANKAC.PIN_Seq
&SCOPED-DEFINE M-NXT-P          BANKAC.BankAccNo

/* &SCOPED-DEFINE MAIN-VALIDATE        */
/* &SCOPED-DEFINE MANDATORY-LIST          */
/* &SCOPED-DEFINE CALCULATOR-LIST      */
/* &SCOPED-DEFINE CALENDAR-LIST        */
/* &SCOPED-DEFINE CAPS-LIST            */   
/* &SCOPED-DEFINE RETURN-LIST          */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER PI_PIN AS INT         NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR PI_PIN AS INT INIT 145 NO-UNDO.
 FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK.
 PI_PIN = PERSONS.PIN.
&ENDIF

/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".


/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR BANKAC-REC          AS RECID   NO-UNDO.
DEF VAR LL_ParallelRun      AS LOG     NO-UNDO.
DEF VAR LL_CanReset         AS LOG     NO-UNDO.

DEF BUFFER B-PERSONS FOR PERSONS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES BANKAC PERSONS CURRENCY ACCOUNTS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW BANKAC.PIN_Seq ACCOUNTS.Acc_Name ~
CURRENCY.Cur_Short ~
(Entry(Integer(BANKAC.CheckBooks) +  1, ",Manual,Pre-numbered,Generated")) ~
BANKAC.CheckNo (Entry(Integer(BANKAC.AccType), "Checking,Overdraft,")) ~
ACCOUNTS.GL_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH BANKAC ~
      WHERE BANKAC.PIN = LI_BankPIN NO-LOCK, ~
      EACH PERSONS OF BANKAC NO-LOCK, ~
      EACH CURRENCY OF BANKAC NO-LOCK, ~
      EACH ACCOUNTS OF BANKAC NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW BANKAC PERSONS CURRENCY ACCOUNTS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW BANKAC


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS BANKAC.IssuingStatus 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES BANKAC
&Scoped-define FIRST-ENABLED-TABLE BANKAC
&Scoped-Define ENABLED-OBJECTS B_Add B_Delete B_ORDER B_Reports B_HELP ~
Btn_Done MAIN-BRW LL_CheckSource Bn_CheckBook Bn_AuditReport LL_Signature ~
Bn_Signatures 
&Scoped-Define DISPLAYED-FIELDS BANKAC.BankAccNo BANKAC.CheckSource ~
BANKAC.CheckBooks BANKAC.NbrChecks BANKAC.NbrUsed BANKAC.LastSession ~
BANKAC.IssuingStatus 
&Scoped-Define DISPLAYED-OBJECTS LI_BankPIN LC_BankName LL_CheckSource ~
LI_FromCheck LI_Remaining LL_Signature 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ACCOUNTS.Acc_Name BANKAC.BankAccNo LI_FromCheck ~
BANKAC.CheckSource BANKAC.CheckBooks BANKAC.NbrChecks BANKAC.NbrUsed ~
LI_Remaining BANKAC.CheckNo BANKAC.LastSession BANKAC.IssuingStatus 
&Scoped-define List-2 BANKAC.BankAccNo BANKAC.CheckSource BANKAC.CheckBooks 
&Scoped-define List-3 BANKAC.PIN_Seq 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AuditReport 
     LABEL "Print Audit Report":L 
     SIZE 24 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_CheckBook 
     LABEL "New Check Book":L 
     SIZE 29.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Signatures 
     LABEL "Who Can Sign...":L 
     SIZE 24 BY 1.14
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

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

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

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons\help_u":U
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

DEFINE VARIABLE LC_BankName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 81.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_BankPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 12 
     LABEL "Bank" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_FromCheck AS INTEGER FORMAT ">>>,>>>,>>>":U INITIAL 0 
     LABEL "From Check#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.4 BY 1.05
     BGCOLOR 8 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LI_Remaining AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "Remaining" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3 BY 1
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.8 BY 1.67.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 55.8 BY 6.05.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 75 BY 1.48.

DEFINE RECTANGLE RECT-93
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 3.71.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_CheckSource AS LOGICAL INITIAL no 
     LABEL "Checks Source" 
     VIEW-AS TOGGLE-BOX
     SIZE 24.8 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Signature AS LOGICAL INITIAL no 
     LABEL "Signatures Defined" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.6 BY .76
     FGCOLOR 3 FONT 4 NO-UNDO.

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
      BANKAC, 
      PERSONS, 
      CURRENCY, 
      ACCOUNTS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      BANKAC.PIN_Seq COLUMN-LABEL "A/c#" COLUMN-FGCOLOR 4
      ACCOUNTS.Acc_Name COLUMN-LABEL "Account Name" FORMAT "X(40)"
            COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)" COLUMN-FGCOLOR 9
      (Entry(Integer(BANKAC.CheckBooks) +  1, ",Manual,Pre-numbered,Generated")) COLUMN-LABEL "Checks type" FORMAT "X(18)"
      BANKAC.CheckNo COLUMN-LABEL "Next Chk#" FORMAT ">>>,>>>,>>>"
      (Entry(Integer(BANKAC.AccType), "Checking,Overdraft,")) COLUMN-LABEL "A/c Type" FORMAT "X(16)"
      ACCOUNTS.GL_No COLUMN-LABEL "G/Ledger #"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 118.2 BY 6.95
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
         AT COL 7.61 ROW 3.48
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
     B_ORDER AT ROW 1.52 COL 97.6 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 103.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 108.8 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 114.4 HELP
          "Exit this Process"
     LI_BankPIN AT ROW 3.24 COL 7 COLON-ALIGNED HELP
          "Enter Bank PIN (0 for All)" DEBLANK  AUTO-RETURN 
     LC_BankName AT ROW 3.24 COL 20.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 4.48 COL 2.4 HELP
          "Bank Accounts"
     BANKAC.PIN_Seq AT ROW 11.67 COL 10.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "A/c Seq#"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     ACCOUNTS.Acc_Name AT ROW 11.67 COL 19 NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 71 BY 1.05 TOOLTIP "Account name"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LL_CheckSource AT ROW 11.76 COL 96
     BANKAC.BankAccNo AT ROW 12.91 COL 10.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Bank a/c"
          VIEW-AS FILL-IN 
          SIZE 53.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     Bn_CheckBook AT ROW 13.1 COL 67 HELP
          "Enter New Check Book or Batch"
     Bn_AuditReport AT ROW 13.1 COL 97 HELP
          "Enter New Check Book or Batch"
     LI_FromCheck AT ROW 14.38 COL 81.2 COLON-ALIGNED
     BANKAC.CheckSource AT ROW 14.81 COL 57.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Checks Source" FORMAT "99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     BANKAC.CheckBooks AT ROW 14.91 COL 4.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "N/A", "0":U,
"Manual", "1":U,
"Prenumbered", "2":U,
"Generated", "3":U
          SIZE 17.2 BY 3.05 TOOLTIP "Checks Printing mode"
          FGCOLOR 1 FONT 4
     BANKAC.NbrChecks AT ROW 15.48 COL 81.2 COLON-ALIGNED
          LABEL "Nbr. Checks" FORMAT ">>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.4 BY 1.05
          BGCOLOR 8 FGCOLOR 9 
     BANKAC.NbrUsed AT ROW 15.48 COL 107.8 COLON-ALIGNED
          LABEL "Nbr.Used" FORMAT ">>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.2 BY 1.05
          BGCOLOR 8 FGCOLOR 9 
     LI_Remaining AT ROW 16.57 COL 81.2 COLON-ALIGNED
     LL_Signature AT ROW 16.62 COL 97.2
     Bn_Signatures AT ROW 17.52 COL 97 HELP
          "Set who Can Sign and for How Much"
     BANKAC.CheckNo AT ROW 17.67 COL 81.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Next Check #" FORMAT ">>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     B_OK_MAIN AT ROW 19 COL 3 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19 COL 18.4 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 19 COL 37.4 HELP
          "Help"
     BANKAC.LastSession AT ROW 19.24 COL 57.2 COLON-ALIGNED FORMAT ">>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.2 BY 1.05 TOOLTIP "Checks Printing Session no"
          BGCOLOR 7 FGCOLOR 14 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     BANKAC.IssuingStatus AT ROW 19.24 COL 74.2 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Ready", "1":U,
"Not Printed", "2":U,
"Printed", "3":U
          SIZE 46.2 BY 1.05 TOOLTIP "Printing Session Status"
          FGCOLOR 4 FONT 4
     ORDER-FILL AT ROW 1.62 COL 93.2 NO-LABEL
     RECT-93 AT ROW 14.43 COL 2.4
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     RECT-4 AT ROW 12.86 COL 66
     " Printing" VIEW-AS TEXT
          SIZE 8.6 BY .62 AT ROW 14.1 COL 3.2
          FONT 4
     Btn-RECT AT ROW 18.86 COL 2.2
     RECT-5 AT ROW 19 COL 46.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.6 BY 19.81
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
         TITLE              = "Banks Accounts"
         COLUMN             = 9.6
         ROW                = 3.43
         HEIGHT             = 19.81
         WIDTH              = 121.6
         MAX-HEIGHT         = 19.81
         MAX-WIDTH          = 121.6
         VIRTUAL-HEIGHT     = 19.81
         VIRTUAL-WIDTH      = 121.6
         RESIZE             = no
         SCROLL-BARS        = no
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
/* BROWSE-TAB MAIN-BRW LC_BankName MAIN-FRAME */
/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_Name IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
/* SETTINGS FOR FILL-IN BANKAC.BankAccNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BANKAC-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BANKAC-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET BANKAC.CheckBooks IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN BANKAC.CheckNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN BANKAC.CheckSource IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR RADIO-SET BANKAC.IssuingStatus IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN BANKAC.LastSession IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN LC_BankName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_BankPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_FromCheck IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Remaining IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN BANKAC.NbrChecks IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN BANKAC.NbrUsed IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR FILL-IN BANKAC.PIN_Seq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL                                     */
ASSIGN 
       BANKAC.PIN_Seq:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       BANKAC.PIN_Seq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-93 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.BANKAC,ims.PERSONS OF ims.BANKAC,ims.CURRENCY OF ims.BANKAC,ims.ACCOUNTS OF ims.BANKAC"
     _Options          = "NO-LOCK"
     _Where[1]         = "BANKAC.PIN = LI_BankPIN"
     _FldNameList[1]   > ims.BANKAC.PIN_Seq
"BANKAC.PIN_Seq" "A/c#" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.ACCOUNTS.Acc_Name
"ACCOUNTS.Acc_Name" "Account Name" "X(40)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? 9 ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"(Entry(Integer(BANKAC.CheckBooks) +  1, "",Manual,Pre-numbered,Generated""))" "Checks type" "X(18)" ? ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.BANKAC.CheckNo
"BANKAC.CheckNo" "Next Chk#" ">>>,>>>,>>>" "integer" ? ? ? ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"(Entry(Integer(BANKAC.AccType), ""Checking,Overdraft,""))" "A/c Type" "X(16)" ? ? ? ? ? ? ? no ?
     _FldNameList[7]   > ims.ACCOUNTS.GL_No
"ACCOUNTS.GL_No" "G/Ledger #" ? "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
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


&Scoped-define SELF-NAME BANKAC.BankAccNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.BankAccNo MAIN-WIN
ON ENTRY OF BANKAC.BankAccNo IN FRAME MAIN-FRAME /* Bank a/c */
DO:
   IF {&SELF-NAME} = "0" OR 
      CAN-FIND(FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PIN = BANKAC.PIN
                                   AND MAIN-BUFFER.CheckSource = BANKAC.PIN_Seq
                                   AND MAIN-BUFFER.PIN_Seq <> BANKAC.PIN_Seq NO-LOCK) THEN
      ASSIGN BANKAC.CheckSource:SENSITIVE = no.
  ELSE
      ASSIGN BANKAC.CheckSource:SENSITIVE = yes.
   IF LL_Signature THEN
      BANKAC.CheckBooks:DISABLE("N/A").
   ELSE
      BANKAC.CheckBooks:ENABLE("N/A").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CheckBook
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CheckBook MAIN-WIN
ON CHOOSE OF Bn_CheckBook IN FRAME MAIN-FRAME /* New Check Book */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF B-PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "Bank Status Must Be NORMAL."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   DO TRANSACTION:
      FIND BANKAC WHERE RECID(BANKAC) = BANKAC-REC 
                  EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
      IF NOT AVAILABLE BANKAC THEN DO:
         MESSAGE "Bank A/c is Currently Locked by another user" SKIP
                 "Please, try sometimes later."
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO, RETURN NO-APPLY.
      END.
      ASSIGN LL_Work = no.
      RUN acc\ChkBook.w (BUFFER BANKAC,
                         BUFFER PERSONS,
                         BUFFER ACCOUNTS,
                         LL_ParallelRun,
                         OUTPUT LL_Work).
      IF LL_Work THEN 
         UNDO, LEAVE.
      ASSIGN LL_Work = MAIN-BRW:REFRESH().
   END.
   FIND BANKAC WHERE RECID(BANKAC) = BANKAC-REC NO-LOCK NO-ERROR.
   MAIN-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Signatures
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Signatures MAIN-WIN
ON CHOOSE OF Bn_Signatures IN FRAME MAIN-FRAME /* Who Can Sign... */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DO TRANSACTION:
      FIND BANKAC WHERE RECID(BANKAC) = BANKAC-REC 
                  EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
      IF NOT AVAILABLE BANKAC THEN DO:
         MESSAGE "Bank A/c is Currently Locked by another user" SKIP
                 "Please, try sometimes later."
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO, RETURN NO-APPLY.
      END.
      ASSIGN LL_Work = no.
      RUN acc\ChkSign.w (BUFFER BANKAC,
                         BUFFER PERSONS,
                         BUFFER ACCOUNTS,
                         OUTPUT LL_Work).
      IF LL_Work THEN 
         UNDO, LEAVE.
      ASSIGN LL_Work = MAIN-BRW:REFRESH().
   END.
   FIND BANKAC WHERE RECID(BANKAC) = BANKAC-REC NO-LOCK NO-ERROR.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   IF B-PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "Bank Status Must Be NORMAL."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
   {incl/tm-kclm.i}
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
   ASSIGN Bn_Signatures:SENSITIVE = no
          Bn_AuditReport:SENSITIVE = no
          Bn_CheckBook:SENSITIVE = no.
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


&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-FRAME /* Help */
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-FRAME /* OK */
DO:
   {incl/tm-okm.i}
   MAIN-BRW:REFRESH().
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


&Scoped-define SELF-NAME BANKAC.CheckBooks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.CheckBooks MAIN-WIN
ON ENTRY OF BANKAC.CheckBooks IN FRAME MAIN-FRAME /* Check Book */
DO:
   IF {&SELF-NAME} = "0" OR 
      CAN-FIND(FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PIN = BANKAC.PIN
                                   AND MAIN-BUFFER.CheckSource = BANKAC.PIN_Seq
                                   AND MAIN-BUFFER.PIN_Seq <> BANKAC.PIN_Seq NO-LOCK) THEN
      ASSIGN BANKAC.CheckSource:SENSITIVE = no.
  ELSE
      ASSIGN BANKAC.CheckSource:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.CheckBooks MAIN-WIN
ON VALUE-CHANGED OF BANKAC.CheckBooks IN FRAME MAIN-FRAME /* Check Book */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "0" THEN
      ASSIGN BANKAC.AccType = "3"
             BANKAC.CheckSource = BANKAC.PIN_Seq
             BANKAC.CheckSource:SCREEN-VALUE = STRING(BANKAC.PIN_Seq,"99")
             BANKAC.CheckSource:SENSITIVE = no.
   ELSE DO:
      ASSIGN BANKAC.AccType = "1".
      IF CAN-FIND(FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PIN = BANKAC.PIN
                                      AND MAIN-BUFFER.CheckSource = BANKAC.PIN_Seq
                                      AND MAIN-BUFFER.PIN_Seq <> BANKAC.PIN_Seq NO-LOCK) THEN
         ASSIGN BANKAC.CheckSource:SENSITIVE = no.
      ELSE
         ASSIGN BANKAC.CheckSource:SENSITIVE = yes.
   END.
             
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BANKAC.CheckSource
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.CheckSource MAIN-WIN
ON LEAVE OF BANKAC.CheckSource IN FRAME MAIN-FRAME /* Checks Source */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <> BANKAC.PIN_Seq THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN = BANKAC.PIN
                         AND MAIN-BUFFER.PIN_Seq = {&SELF-NAME} NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "Bank A/c Seq:" {&SELF-NAME} "Could Not be Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      IF MAIN-BUFFER.PIN_Seq <> MAIN-BUFFER.CheckSource THEN DO:
         MESSAGE "Bank A/c Seq:" {&SELF-NAME} "is NOT a Checks Source!" SKIP
                 "It Gets its Checks from A/c Seq:" MAIN-BUFFER.CheckSource SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BANKAC.IssuingStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.IssuingStatus MAIN-WIN
ON VALUE-CHANGED OF BANKAC.IssuingStatus IN FRAME MAIN-FRAME /* Status */
DO:
   IF GL_Develop OR LL_CanReset THEN DO:
      FIND CURRENT BANKAC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE BANKAC THEN DO:
         ASSIGN {&SELF-NAME}.
      END.
      FIND CURRENT BANKAC NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      {incl\NoChgTB.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CheckSource
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CheckSource MAIN-WIN
ON VALUE-CHANGED OF LL_CheckSource IN FRAME MAIN-FRAME /* Checks Source */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Signature
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Signature MAIN-WIN
ON VALUE-CHANGED OF LL_Signature IN FRAME MAIN-FRAME /* Signatures Defined */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     RUN DELETE_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
     RUN ADD_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN 
     APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LL_Signature   = (BANKAC.Signataire <> "")
             LL_CheckSource = (BANKAC.PIN_Seq = BANKAC.CheckSource).
      DISPLAY BANKAC.PIN_Seq
              LL_CheckSource
         WITH FRAME {&FRAME-NAME}.
      IF BANKAC.CheckBooks > "0" AND
         BANKAC.CheckBooks < "3" THEN DO:
         ASSIGN LI_FromCheck = BANKAC.CheckNo   - BANKAC.NbrUsed
                LI_Remaining = BANKAC.NbrChecks - BANKAC.NbrUsed
                BANKAC-REC   = RECID(BANKAC)
                Bn_AuditReport:SENSITIVE = LL_CheckSource
                Bn_Signatures:SENSITIVE  = LL_CheckSource
                Bn_CheckBook:SENSITIVE   = LL_CheckSource AND
                                           NOT ACCOUNTS.Acc_Status AND
                                           ((BANKAC.NbrChecks = BANKAC.NbrUsed)
                                            OR LL_ParallelRun).
           DISPLAY LI_FromCheck  WHEN LL_CheckSource
                   LI_Remaining  WHEN LL_CheckSource
              WITH FRAME {&FRAME-NAME}.
      END.
      ELSE DO:
         ASSIGN LI_FromCheck = 0
                LI_Remaining = 0
                BANKAC-REC   = RECID(BANKAC)
                Bn_AuditReport:SENSITIVE = LL_CheckSource AND (BANKAC.CheckBooks = "3")
                Bn_CheckBook:SENSITIVE   = no.
         IF BANKAC.CheckBooks = "0" THEN DO:
            HIDE BANKAC.CheckNo BANKAC.IssuingStatus BANKAC.LastSession BANKAC.NbrChecks BANKAC.NbrUsed
                 LI_FromCheck LI_Remaining
              IN FRAME {&FRAME-NAME}.
         END.
         ELSE DO:
           DISPLAY LI_FromCheck
                   LI_Remaining
              WITH FRAME {&FRAME-NAME}.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN LL_Signature = no
             Bn_AuditReport:SENSITIVE = no
             Bn_CheckBook:SENSITIVE   = no
             Bn_Signatures:SENSITIVE  = no.
   END.
   DISPLAY LL_Signature
      WITH FRAME {&FRAME-NAME}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BANKAC.PIN_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.PIN_Seq MAIN-WIN
ON END-ERROR OF BANKAC.PIN_Seq IN FRAME MAIN-FRAME /* A/c Seq# */
DO:
   APPLY "CHOOSE" TO B_Cancel_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.PIN_Seq MAIN-WIN
ON HELP OF BANKAC.PIN_Seq IN FRAME MAIN-FRAME /* A/c Seq# */
DO:
  &SCOPED-DEFINE DISPLAY-MSG       no
  {incl\FldHelp.i "help\PIN_Seq.w (LI_BankPIN, no, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.PIN_Seq MAIN-WIN
ON LEAVE OF BANKAC.PIN_Seq IN FRAME MAIN-FRAME /* A/c Seq# */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.PIN = LI_BankPIN ~
                         AND MAIN-BUFFER.PIN_SEQ = INTEGER({&SELF-NAME}:SCREEN-VALUE)
  {incl\TM-MUNIQ.i}
  ASSIGN BANKAC.PIN = LI_BankPIN
         BANKAC.PIN_Seq
         BANKAC.AccType = "1".    /* Checking */
  FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_BankPIN
                  AND ACCOUNTS.PIN_Seq = BANKAC.PIN_Seq NO-LOCK NO-ERROR.
  IF NOT AVAILABLE ACCOUNTS THEN DO:
     ASSIGN ACCOUNTS.Acc_Name:SCREEN-VALUE = PERSONS.Maiden + " - " + "** A/c Not Found **".
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN ACCOUNTS.Acc_Name:SCREEN-VALUE = ACCOUNTS.Acc_Name
         BANKAC.Cur_Code = ACCOUNTS.Cur_Code
         BANKAC.AccType  = "1".      /* Checking */
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
FIND B-PERSONS WHERE B-PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE B-PERSONS THEN RETURN "ERROR".
ASSIGN LI_BankPIN  = PI_PIN
       LC_BankName = B-PERSONS.FirstName
       CURRENT-WINDOW:TITLE = "Bank Checking/Current Accounts".
RUN lib\GetParam.p ("_SYSTEM.INI", "_PARALLEL-RUN", OUTPUT LC_Work).
LL_ParallelRun = (LC_Work = "yes").
RUN lib\CanDoIt.p  ("BANKAC","CanReset", OUTPUT LL_CanReset).

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library           */

{acc\bankac.msc}                    /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY LI_BankPIN LC_BankName LL_CheckSource LI_FromCheck LI_Remaining 
          LL_Signature 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE BANKAC THEN 
    DISPLAY BANKAC.BankAccNo BANKAC.CheckSource BANKAC.CheckBooks BANKAC.NbrChecks 
          BANKAC.NbrUsed BANKAC.LastSession BANKAC.IssuingStatus 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Delete B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
         LL_CheckSource Bn_CheckBook Bn_AuditReport LL_Signature Bn_Signatures 
         BANKAC.IssuingStatus 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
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
--------------------------------------------------------------------------------*/

  {incl\TM-IPUB1.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


