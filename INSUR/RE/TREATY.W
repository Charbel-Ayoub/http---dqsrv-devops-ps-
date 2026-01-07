&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\re\treaty.w
      PURPOSE:  R/I Path Treaties
   PARAMETERS:  Input        PATH-Recid
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 2nd, 1996
======================================================================= */
CREATE WIDGET-POOL.

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           TREATY
&SCOPED-DEFINE MAIN-TABLE       TREATY
&SCOPED-DEFINE MAIN-KEY         TREATY.Class_Code
&SCOPED-DEFINE MAIN-KEY1        TREATY.Path_Seq
&SCOPED-DEFINE MAIN-KEY2        TREATY.Type
&SCOPED-DEFINE MAIN-KEY3        TREATY.Acc_Seq
&SCOPED-DEFINE MAIN-LOG         TREATY.Class_Code + "-" + string(TREATY.Path_Seq,"999")~
  + "-" + TREATY.Type + "." + string(TREATY.Acc_Seq,"9")
&SCOPED-DEFINE MAIN-WHERE       WHERE TREATY.Class_Code = RIPATH.Class_Code AND ~
 TREATY.Path_Seq   = RIPATH.Path_Seq AND TREATY.Type = TTY-Type
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True    /* Do Not Change this Setting */
&SCOPED-DEFINE MAIN-DISPLAY     TREATY.Acc_Seq LC_RIPATH1 RIPATH-NAME1 LC_Treaty1 LC_Cur1
/*&SCOPED-DEFINE MKL              */
&SCOPED-DEFINE M-DEL-MSG        "Treaty a/c: " + string({&MAIN-KEY3},"9") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY3}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          TREATY.Reference
&SCOPED-DEFINE MAIN-VALIDATE    insur\re\Treaty.vld

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER PATH-RECID AS RECID.
    DEF INPUT PARAMETER TTY-Type   AS CHAR.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR PATH-RECID AS RECID NO-UNDO.
      DEF VAR TTY-Type   AS CHAR  NO-UNDO.
      TTY-Type = "S1".
      FIND RIPATH WHERE RIPATH.Class_Code = "FAP" AND RIPATH.Path_Seq = 13
           NO-LOCK NO-ERROR.
      IF AVAILABLE RIPATH THEN PATH-RECID = RECID(RIPATH).
                          ELSE PATH-RECID = ?.
   END.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_SEQ         LIKE TREATY.Acc_Seq  NO-UNDO.
DEF VAR LL_CanEdit     AS LOG  NO-UNDO.
DEF VAR LC_PComScale   AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES TREATY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW TREATY.Acc_Seq TREATY.Prm_Deposit ~
TREATY.Loss_Deposit TREATY.PremReserves TREATY.LossReserves TREATY.IntRate ~
TREATY.ComRate TREATY.Brokerage TREATY.Overriding TREATY.Mgt_Exp ~
TREATY.Profit_Com TREATY.LCF_Yrs 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH TREATY ~
      WHERE TREATY.Class_Code = RIPATH.Class_Code ~
 AND TREATY.Path_Seq = RIPATH.Path_Seq ~
 AND TREATY.Type = TTY-Type NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW TREATY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW TREATY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS RIPATH.ActivePath RIPATH.PathType 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES RIPATH
&Scoped-define FIRST-ENABLED-TABLE RIPATH
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS RIPATH.ActivePath RIPATH.PathType ~
RIPATH.RIPathName RIPATH.HeaderName TREATY.Reference 
&Scoped-Define DISPLAYED-OBJECTS LC_Treaty LC_RIPATH LC_CoBDesc LC_Cur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL LC_Treaty TREATY.Reference 
&Scoped-define List-2 TREATY.Reference TREATY.ReleaseFrq TREATY.Prm_Deposit ~
TREATY.Loss_Deposit TREATY.IntRate TREATY.PremReserves TREATY.LossReserves ~
TREATY.ComRate TREATY.Brokerage TREATY.Overriding TREATY.Mgt_Exp ~
TREATY.PCAdjustment TREATY.Profit_Com TREATY.LCF_Yrs TREATY.XoLMDP ~
TREATY.PrmPerIns TREATY.NFreeReinst TREATY.NReinstMDP TREATY.XoLMinPct ~
TREATY.XolMaxPct TREATY.XoLoading 
&Scoped-define List-3 TREATY.XoLMDP TREATY.PrmPerIns TREATY.XoLMinPct ~
TREATY.XolMaxPct TREATY.XoLoading 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Scale 
     LABEL "Profit Commission Scale..." 
     SIZE 29.4 BY 1.14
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

DEFINE VARIABLE LC_CoBDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Class" 
      VIEW-AS TEXT 
     SIZE 57.2 BY .62 TOOLTIP "Class of Business"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT " X(256)":U 
     LABEL "Treaty Currency" 
      VIEW-AS TEXT 
     SIZE 32.6 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIPATH AS CHARACTER FORMAT " X(256)":U 
     LABEL "R/I Path" 
      VIEW-AS TEXT 
     SIZE 15.8 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Treaty AS CHARACTER FORMAT "X(256)":U INITIAL "Catastrophy Excess of Loss 3 Treaty Accounts" 
     VIEW-AS FILL-IN 
     SIZE 64.2 BY 1.24
     BGCOLOR 15 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3.6 BY 1.05
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 67 BY 1.81
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120 BY 7.1.

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 3.24.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.4 BY 1.86.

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

DEFINE VARIABLE LC_Cur1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIPATH1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "R/I Path" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Treaty1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 63.8 BY 1.24
     BGCOLOR 15 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE RIPATH-NAME1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 71.6 BY 1.86
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 65.6 BY 1.86.

DEFINE RECTANGLE RECT-93
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.8 BY 4.62.

DEFINE RECTANGLE RECT-94
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.6 BY 2.76.

DEFINE RECTANGLE RECT-NonPropTTY
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 55 BY 8.14.

DEFINE RECTANGLE RECT-PropTTY
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65.6 BY 13.24.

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
      TREATY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      TREATY.Acc_Seq COLUMN-LABEL "A/c" FORMAT " 9" COLUMN-FGCOLOR 4
      TREATY.Prm_Deposit COLUMN-LABEL "Prm/Dep" FORMAT ">>9.99%"
      TREATY.Loss_Deposit COLUMN-LABEL "Loss/Dep" FORMAT ">>9.99%"
      TREATY.PremReserves COLUMN-LABEL "Prm/Res." FORMAT ">>9.99%"
      TREATY.LossReserves COLUMN-LABEL "Loss/Res." FORMAT ">>9.99%"
      TREATY.IntRate FORMAT ">9.99%"
      TREATY.ComRate COLUMN-LABEL " Com. %" FORMAT ">9.99%"
      TREATY.Brokerage COLUMN-LABEL "Brokerg" FORMAT ">9.99%"
      TREATY.Overriding COLUMN-LABEL "Overide" FORMAT ">9.99%"
      TREATY.Mgt_Exp COLUMN-LABEL "Mgt.Exp." FORMAT ">9.99%"
      TREATY.Profit_Com COLUMN-LABEL "Prof/Com" FORMAT ">9.99%"
      TREATY.LCF_Yrs COLUMN-LABEL "LC/fr"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 120 BY 7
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
         AT COL 27.6 ROW 3.43
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     TREATY.Acc_Seq AT ROW 2.62 COL 18.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 5.2 BY 1.24
          BGCOLOR 15 FGCOLOR 4 FONT 23
     TREATY.Reference AT ROW 4.29 COL 17.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Description" FORMAT "X(50)"
          VIEW-AS FILL-IN 
          SIZE 71.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     TREATY.ReleaseFrq AT ROW 6.33 COL 4.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&Monthly", "4":U,
"&Quarterly", "3":U,
"&Half-yearly", "2":U,
"&Yearly", "1":U
          SIZE 14.2 BY 3.86
          FGCOLOR 1 FONT 4
     TREATY.Prm_Deposit AT ROW 5.76 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Premium Deposit"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.Loss_Deposit AT ROW 6.86 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.IntRate AT ROW 7.95 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">9.99 %"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.PremReserves AT ROW 9.05 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Premium Reserves"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.LossReserves AT ROW 10.14 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.ComRate AT ROW 11.24 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Commission" FORMAT ">9.99 %"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.Brokerage AT ROW 12.33 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.Overriding AT ROW 13.43 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.Mgt_Exp AT ROW 14.52 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Management Expenses"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.PCAdjustment AT ROW 15.48 COL 4.2
          LABEL "Scale Based Profit Commission"
          VIEW-AS TOGGLE-BOX
          SIZE 33.2 BY .62
          FGCOLOR 1 FONT 4
     TREATY.Profit_Com AT ROW 16.19 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Profit Commission Rate"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.LCF_Yrs AT ROW 17.33 COL 52.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Loss Carried Forward /years"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_RIPATH1 AT ROW 1.14 COL 12.8 COLON-ALIGNED
     RIPATH-NAME1 AT ROW 1.14 COL 29.4 COLON-ALIGNED NO-LABEL
     LC_Treaty1 AT ROW 2.62 COL 24.6 COLON-ALIGNED NO-LABEL
     LC_Cur1 AT ROW 4.29 COL 94.4 COLON-ALIGNED
     TREATY.XoLMDP AT ROW 5.76 COL 103.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Min. Deposit Premium (MDP)"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     TREATY.PrmPerIns AT ROW 6.86 COL 103.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.NFreeReinst AT ROW 7.95 COL 103.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.NReinstMDP AT ROW 9.05 COL 103.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "#Reinstatements per MDP"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.XoLMinPct AT ROW 10.14 COL 103.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Minimum Pct"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.XolMaxPct AT ROW 11.24 COL 103.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Maximum Pct"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 1 
     TREATY.XoLoading AT ROW 12.33 COL 103.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Loading Factor"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 19.19 COL 2.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.19 COL 18.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.19 COL 36.4
     BN_Prev_Main AT ROW 19.19 COL 42
     BN_Next_Main AT ROW 19.19 COL 47.6
     BN_Last_Main AT ROW 19.19 COL 53.2
     B_HELP_MAIN AT ROW 19.19 COL 59.8 HELP
          "Help"
     RECT-24 AT ROW 2.33 COL 19.6
     RECT-8 AT ROW 18.95 COL 1.8
     RECT-93 AT ROW 5.95 COL 2.8
     RECT-94 AT ROW 15.76 COL 2.8
     RECT-NonPropTTY AT ROW 5.52 COL 67
     RECT-PropTTY AT ROW 5.52 COL 1.8
     " Release Frequency" VIEW-AS TEXT
          SIZE 20.2 BY .62 AT ROW 5.67 COL 3.8
          FONT 4
     "Account no:" VIEW-AS TEXT
          SIZE 12.8 BY 1.24 AT ROW 2.62 COL 6.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.2 BY 21
         FONT 8
         TITLE "Treaty Account Record":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     ORDER-FILL AT ROW 1.38 COL 91.4 COLON-ALIGNED NO-LABEL
     B_ORDER AT ROW 1.38 COL 99.4 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 105 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 110.6 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 116.2 HELP
          "Exit this Process"
     RIPATH.ActivePath AT ROW 3.05 COL 105.8
          VIEW-AS TOGGLE-BOX
          SIZE 11 BY .62 TOOLTIP "Active R/I Path?"
          FGCOLOR 3 FONT 4
     RIPATH.PathType AT ROW 4 COL 106.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standalone", "1":U,
"Header", "2":U,
"Child", "3":U
          SIZE 15 BY 2.33 TOOLTIP "Path type"
          FGCOLOR 4 FONT 4
     LC_Treaty AT ROW 5.81 COL 3.8 NO-LABEL
     MAIN-BRW AT ROW 7.48 COL 2.4 HELP
          "Select Treaty Account"
     Bn_Scale AT ROW 14.95 COL 92 HELP
          "Define Profit Commission Scale"
     LC_RIPATH AT ROW 3.14 COL 10.2 COLON-ALIGNED
     RIPATH.RIPathName AT ROW 3.14 COL 26.6 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 70.8 BY .62 TOOLTIP "RI/Path Name"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     RIPATH.HeaderName AT ROW 3.86 COL 10.2 COLON-ALIGNED
          LABEL "Header" FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 87.2 BY .62 TOOLTIP "R/I Path Header Name"
          BGCOLOR 7 FGCOLOR 11 FONT 4
     LC_CoBDesc AT ROW 4.57 COL 10.2 COLON-ALIGNED
     LC_Cur AT ROW 6.71 COL 87.8 COLON-ALIGNED
     TREATY.Reference AT ROW 14.95 COL 17 COLON-ALIGNED FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 71.8 BY .62 TOOLTIP "Treaty Description or Reference"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     TREATY.XoLMDP AT ROW 16.05 COL 34.6 COLON-ALIGNED
          LABEL "Minimum Deposit Premium" FORMAT " >>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 7 FGCOLOR 14 
     TREATY.NFreeReinst AT ROW 16.05 COL 76.8 COLON-ALIGNED
          LABEL "#Free Reinstatements" FORMAT " >>>,>>9"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 7 FGCOLOR 14 
     TREATY.PrmPerIns AT ROW 16.76 COL 34.6 COLON-ALIGNED FORMAT " >>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 7 FGCOLOR 14 
     TREATY.NReinstMDP AT ROW 16.76 COL 76.8 COLON-ALIGNED
          LABEL "#Reinstatements /MDP" FORMAT " >>>,>>9"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 7 FGCOLOR 14 
     TREATY.XoLMinPct AT ROW 17.48 COL 34.6 COLON-ALIGNED
          LABEL "Minimum Pct" FORMAT " >9.99 %"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 7 FGCOLOR 14 
     TREATY.XolMaxPct AT ROW 18.19 COL 34.6 COLON-ALIGNED
          LABEL "Maximum Pct" FORMAT " >9.99 %"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 7 FGCOLOR 14 
     TREATY.XoLoading AT ROW 18.91 COL 34.6 COLON-ALIGNED
          LABEL "Loading Factor" FORMAT " >9.999"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 7 FGCOLOR 14 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-26 AT ROW 3.29 COL 104.6
     RECT-23 AT ROW 5.52 COL 2.6
     RECT-25 AT ROW 14.67 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.4 BY 21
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
         TITLE              = "Reinsurance Path Treaty Accounts"
         COLUMN             = 11.6
         ROW                = 2.52
         HEIGHT             = 21
         WIDTH              = 122.4
         MAX-HEIGHT         = 21
         MAX-WIDTH          = 122.4
         VIRTUAL-HEIGHT     = 21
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Treaty MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Scale IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Scale:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "TREATY-MAIN".

/* SETTINGS FOR FILL-IN RIPATH.HeaderName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN LC_CoBDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RIPATH IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Treaty IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN TREATY.NFreeReinst IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       TREATY.NFreeReinst:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN TREATY.NReinstMDP IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       TREATY.NReinstMDP:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN TREATY.PrmPerIns IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-FORMAT                                    */
ASSIGN 
       TREATY.PrmPerIns:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-25 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-26 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TREATY.Reference IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN RIPATH.RIPathName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TREATY.XolMaxPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       TREATY.XolMaxPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN TREATY.XoLMDP IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       TREATY.XoLMDP:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN TREATY.XoLMinPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       TREATY.XoLMinPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN TREATY.XoLoading IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       TREATY.XoLoading:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN TREATY.Acc_Seq IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN TREATY.Brokerage IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "TREATY-FORM".

/* SETTINGS FOR FILL-IN TREATY.ComRate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN TREATY.IntRate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN TREATY.LCF_Yrs IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN LC_Cur1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RIPATH1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Treaty1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TREATY.LossReserves IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TREATY.Loss_Deposit IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TREATY.Mgt_Exp IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN TREATY.NFreeReinst IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TREATY.NReinstMDP IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN TREATY.Overriding IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX TREATY.PCAdjustment IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN TREATY.PremReserves IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN TREATY.PrmPerIns IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TREATY.Prm_Deposit IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN TREATY.Profit_Com IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-93 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-94 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-NonPropTTY IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-PropTTY IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TREATY.Reference IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RADIO-SET TREATY.ReleaseFrq IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH-NAME1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TREATY.XolMaxPct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN TREATY.XoLMDP IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN TREATY.XoLMinPct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN TREATY.XoLoading IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.TREATY"
     _Options          = "NO-LOCK"
     _Where[1]         = "TREATY.Class_Code = RIPATH.Class_Code
 AND TREATY.Path_Seq = RIPATH.Path_Seq
 AND TREATY.Type = TTY-Type"
     _FldNameList[1]   > ims.TREATY.Acc_Seq
"TREATY.Acc_Seq" "A/c" " 9" "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.TREATY.Prm_Deposit
"TREATY.Prm_Deposit" "Prm/Dep" ">>9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.TREATY.Loss_Deposit
"TREATY.Loss_Deposit" "Loss/Dep" ">>9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.TREATY.PremReserves
"TREATY.PremReserves" "Prm/Res." ">>9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.TREATY.LossReserves
"TREATY.LossReserves" "Loss/Res." ">>9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[6]   > ims.TREATY.IntRate
"TREATY.IntRate" ? ">9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[7]   > ims.TREATY.ComRate
"TREATY.ComRate" " Com. %" ">9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[8]   > ims.TREATY.Brokerage
"TREATY.Brokerage" "Brokerg" ">9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[9]   > ims.TREATY.Overriding
"TREATY.Overriding" "Overide" ">9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[10]   > ims.TREATY.Mgt_Exp
"TREATY.Mgt_Exp" "Mgt.Exp." ">9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[11]   > ims.TREATY.Profit_Com
"TREATY.Profit_Com" "Prof/Com" ">9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[12]   > ims.TREATY.LCF_Yrs
"TREATY.LCF_Yrs" "LC/fr" ? "integer" ? ? ? ? ? ? no ?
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
ON END-ERROR OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Treaty Account Record */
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
&Scoped-define SELF-NAME Bn_Scale
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Scale MAIN-WIN
ON CHOOSE OF Bn_Scale IN FRAME MAIN-FRAME /* Profit Commission Scale... */
DO:
   ASSIGN LC_Work = TREATY.PCScale.
   RUN insur\re\PComScale.w("R/I Path: " + LC_RIPATH + " - " +
                            RIPATH.RIPathName + chr(10) +
                            "Treaty: " + LC_Treaty,
                            (IF B_Edit:SENSITIVE THEN "Edit" ELSE "View"),
                            INPUT-OUTPUT LC_Work).
   IF B_Edit:SENSITIVE AND
      RETURN-VALUE = "" AND
      LC_Work <> "" THEN DO:
      FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
        MESSAGE "Treaty A/c is Currently Locked by Another User!" SKIP(1)
                "Please try sometimes later." SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
      END.
      ASSIGN MAIN-BUFFER.PCScale = LC_Work.
      FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = MAIN-REC NO-LOCK NO-ERROR.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  RUN CheckTreaties.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.Class_Code = RIPATH.Class_Code
                           AND MAIN-BUFFER.Path_Seq   = RIPATH.Path_Seq 
                           AND MAIN-BUFFER.Type       = TTY-Type 
                         NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN DO:
      IF MAIN-BUFFER.Acc_Seq = RIPATH.Nbr_Acc THEN DO:
         RUN AppMsg IN DQ-LIB1 ("RI0102", "E", OUTPUT LC_WORK).
         RETURN NO-APPLY.
      END.
      ASSIGN LI_Seq = MAIN-BUFFER.Acc_Seq + 1.
   END.
   ELSE DO:
      ASSIGN LI_Seq = 1.
   END.
   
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
&Scoped-define SELF-NAME TREATY.Loss_Deposit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TREATY.Loss_Deposit MAIN-WIN
ON LEAVE OF TREATY.Loss_Deposit IN FRAME MAIN-UPDATE-FRAME /* Loss Deposit */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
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
   IF AVAILABLE TREATY THEN DO:
      /* R/I Path Status: *******
         Status Description 
         ------ ----------- 
         0      Pending     
         1      Revised     
         2      Tentative   
         3      Locked
         4      Conrolled
         6      Old Treaty
         9      Closed
         ************************ */
      IF INDEX("234", RIPATH.Path_Status) > 0 THEN 
         ASSIGN B_Add:SENSITIVE    = no
                B_Edit:SENSITIVE   = LL_CanEdit
                B_Delete:SENSITIVE = no.

      IF INDEX("QSF",SUBSTR(TREATY.Type,1,1)) = 0 THEN DO: /* Non-Propotional */
         DISPLAY {&LIST-3}
            WITH FRAME MAIN-FRAME.
         ASSIGN Bn_Scale:VISIBLE = no.
         IF SUBSTR(TREATY.Type,1,1) <> "L" THEN
            DISPLAY TREATY.NFreeReinst TREATY.NReinstMDP
               WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         IF TREATY.PCAdjustment THEN DO:
            ASSIGN Bn_Scale:VISIBLE = yes
                   Bn_Scale:SENSITIVE = yes.
         END.
         ELSE DO:
            ASSIGN Bn_Scale:VISIBLE = no.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN LI_Seq = 0
             Bn_Scale:SENSITIVE = no.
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
&Scoped-define SELF-NAME TREATY.PCAdjustment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TREATY.PCAdjustment MAIN-WIN
ON VALUE-CHANGED OF TREATY.PCAdjustment IN FRAME MAIN-UPDATE-FRAME /* Scale Based Profit Commission */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN TREATY.Profit_Com:SCREEN-VALUE = "0.00 %"
             TREATY.Profit_Com:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN TREATY.Profit_Com:SCREEN-VALUE = TRIM(STRING(TREATY.Profit_Com,">>9.99 %"))
             TREATY.Profit_Com:SENSITIVE = yes
             TREATY.PCScale = "".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TREATY.Reference
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TREATY.Reference MAIN-WIN
ON ENTRY OF TREATY.Reference IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   IF INDEX("QSF",SUBSTR(TREATY.Type,1,1)) > 0 THEN DO: /* Propotional Treaty */
      DISABLE TREATY.XoLMDP       TREATY.PrmPerIns    TREATY.NFreeReinst 
              TREATY.NReinstMDP 
              TREATY.XoLMinPct    TREATY.XolMaxPct    TREATY.XoLoading
         WITH FRAME MAIN-UPDATE-FRAME.
      IF TREATY.PCAdjustment THEN DO:
         DISABLE TREATY.Profit_Com WITH FRAME MAIN-UPDATE-FRAME.
      END.
      ELSE DO:
         ENABLE  TREATY.Profit_Com WITH FRAME MAIN-UPDATE-FRAME.
      END.
   END.
   ELSE DO WITH FRAME MAIN-UPDATE-FRAME: /* Non-Proportional Treaty */
      ASSIGN TREATY.ReleaseFrq = "1".
      DISPLAY TREATY.ReleaseFrq.
      DISABLE TREATY.ComRate      TREATY.IntRate      TREATY.LCF_Yrs 
              TREATY.LossReserves TREATY.Loss_Deposit TREATY.Mgt_Exp 
              TREATY.Overriding   TREATY.PremReserves TREATY.Prm_Deposit 
              TREATY.Profit_Com   TREATY.Brokerage    TREATY.ReleaseFrq
              TREATY.PCAdjustment
         WITH FRAME MAIN-UPDATE-FRAME.
      IF SUBSTR(TREATY.Type,1,1) = "L" THEN 
         DISABLE TREATY.NFreeReinst TREATY.NReinstMDP.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND RIPATH WHERE RECID(RIPATH) = PATH-RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE RIPATH  THEN RETURN "ERROR".

FIND CLOFBUS WHERE CLOFBUS.Class_Code = RIPATH.Class_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CLOFBUS THEN RETURN "ERROR".

ASSIGN LC_CobDesc   = CLOFBUS.Class_Desc
       LC_RIPATH    = RIPATH.Class_Code + "-" + string(RIPATH.Path_Seq,"999")
       LI_Work      = LOOKUP(TTY-Type, "QS,S1,S2,S3,F1,F2,F3,W1,W2,W3,C1,C2,C3,L1,L2,L3").
IF LI_Work = 0 THEN RETURN "ERROR".
IF LI_Work < 2 THEN
   ASSIGN LC_Treaty = "Quota Share".
ELSE DO:
   ASSIGN LI_Work   = LOOKUP(SUBSTR(TTY-Type,1,1), "S,F,W,C,L")
          LC_Treaty = ENTRY(LI_Work, "Surplus,Facob,Working Excess of Loss,Catastrophy Excess of Loss,Stop Loss") +
                      " " + SUBSTR(TTY-Type,2,1).
END.
ASSIGN LC_Treaty1   = "of  " + LC_Treaty + "  Treaty"
       LC_Treaty    = LC_Treaty + " Treaty Accounts"
       RIPATH-NAME1 = RIPATH.RIPathName
       LC_RIPATH1   = LC_RIPATH.
RUN lib\GetCYDes.p (RIPATH.Path_Cur, no, OUTPUT LC_Work).
ASSIGN LC_Cur  = ENTRY(1, LC_Work)
       LC_Cur1 = LC_Cur.

RUN lib\CanDoIt.p  ("RIPATH", "EditLocked", OUTPUT LL_CanEdit).

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\treaty.msc}               /* TREATY Table SPECIAL Code */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckTreaties MAIN-WIN 
PROCEDURE CheckTreaties :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Class_Code = RIPATH.Class_Code
                          AND MAIN-BUFFER.Path_Seq = RIPATH.Path_Seq
                          AND MAIN-BUFFER.Type = TTY-Type NO-LOCK:
       IF MAIN-BUFFER.PCAdjustment AND
          MAIN-BUFFER.PCScale = "" THEN DO:
          MESSAGE "A/c:" MAIN-BUFFER.Acc_Seq "Reference:" TREATY.Reference SKIP(1)
                  "Profit Commission Scale is MISSING!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY LC_Treaty LC_RIPATH LC_CoBDesc LC_Cur 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.ActivePath RIPATH.PathType RIPATH.RIPathName RIPATH.HeaderName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TREATY THEN 
    DISPLAY TREATY.Reference 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         RIPATH.ActivePath RIPATH.PathType MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_RIPATH1 RIPATH-NAME1 LC_Treaty1 LC_Cur1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TREATY THEN 
    DISPLAY TREATY.Acc_Seq TREATY.Reference TREATY.ReleaseFrq TREATY.Prm_Deposit 
          TREATY.Loss_Deposit TREATY.IntRate TREATY.PremReserves 
          TREATY.LossReserves TREATY.ComRate TREATY.Brokerage TREATY.Overriding 
          TREATY.Mgt_Exp TREATY.PCAdjustment TREATY.Profit_Com TREATY.LCF_Yrs 
          TREATY.XoLMDP TREATY.PrmPerIns TREATY.NFreeReinst TREATY.NReinstMDP 
          TREATY.XoLMinPct TREATY.XolMaxPct TREATY.XoLoading 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE TREATY.Reference TREATY.ReleaseFrq TREATY.Prm_Deposit 
         TREATY.Loss_Deposit TREATY.IntRate TREATY.PremReserves 
         TREATY.LossReserves TREATY.ComRate TREATY.Brokerage TREATY.Overriding 
         TREATY.Mgt_Exp TREATY.PCAdjustment TREATY.Profit_Com TREATY.LCF_Yrs 
         TREATY.XoLMDP TREATY.PrmPerIns TREATY.NFreeReinst TREATY.NReinstMDP 
         TREATY.XoLMinPct TREATY.XolMaxPct TREATY.XoLoading B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-WIN 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Msg AS CHAR NO-UNDO.
MESSAGE PC_Msg
   VIEW-AS ALERT-BOX ERROR.  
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
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


