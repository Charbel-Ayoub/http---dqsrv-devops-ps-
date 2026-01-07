&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\gl\GLBal.w
Description: G/L Balances
 Parameters: Input BUFFER UNPAID
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */
&SCOPED-DEFINE NEGATIVE-ACC-BAL  "NEGATIVE-ACC-BAL"
{incl\sysvar.i}

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER    BUFFER CHART FOR CHART.
&ELSE
FIND FIRST CHART WHERE CHART.GL_NO BEGINS "53" 
                   AND CHART.GL_Detail NO-LOCK NO-ERROR.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work      AS CHAR    NO-UNDO.
DEF VAR LI_Work      AS INT     NO-UNDO.
DEF VAR LL_Work      AS LOG     NO-UNDO.

DEF VAR i            AS INT     NO-UNDO.
DEF VAR LC_LCDesc    AS CHAR    NO-UNDO.
DEF VAR LC_CCDesc    AS CHAR    NO-UNDO.
DEF VAR LD_FCBAL     AS DEC     NO-UNDO.
DEF VAR LD_LCBAL     AS DEC     NO-UNDO.
DEF VAR LD_CCBAL     AS DEC     NO-UNDO.
DEF VAR WH_Work      AS WIDGET-HANDLE NO-UNDO.
DEF VAR LD_Date      AS DATE    NO-UNDO.
DEF VAR ACBAL-REC    AS RECID   NO-UNDO.
DEF VAR LI_AcBalSign AS INT     NO-UNDO.

DEF NEW SHARED TEMP-TABLE ACBAL  LIKE ACBAL.
DEF BUFFER B-CHART FOR CHART.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACBAL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ACBAL.AB_Month ACBAL.FC_Debit ~
ACBAL.FC_Credit ACBAL.FC_Balance ~
(IF (LI_Show = 1) THEN (ACBAL.LC_Debit) ELSE (ACBAL.CC_Debit)) ~
(IF (LI_Show = 1) THEN (ACBAL.LC_Credit) ELSE (ACBAL.CC_Credit)) ~
(IF (LI_Show = 1) THEN (ACBAL.LC_Balance) ELSE (ACBAL.CC_Balance)) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ACBAL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ACBAL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ACBAL


/* Definitions for DIALOG-BOX Main-Dlg                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CHART.GL_Detail CHART.GL_Grp_3rdP ~
CHART.GL_Grp_Detail CHART.GL_3rdParty CHART.GL_Grp_RCenter CHART.GL_Trial 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES CHART
&Scoped-define FIRST-ENABLED-TABLE CHART
&Scoped-Define ENABLED-OBJECTS LI_Show Btn_Reports Btn_OK LI_Fiscal ~
MAIN-BRW Bn_Statement 
&Scoped-Define DISPLAYED-FIELDS CHART.GL_Desc CHART.GL_No CHART.GL_Parent ~
CHART.GL_Detail CHART.GL_Grp_3rdP CHART.GL_Grp_Detail CHART.GL_3rdParty ~
CHART.GL_Grp_RCenter CHART.GL_Trial CHART.GL_Official 
&Scoped-Define DISPLAYED-OBJECTS LI_Show LC_LCur LC_CCur LC_FCur LI_Fiscal ~
LC_FCDesc LC_OCDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Control 
     LABEL "Control Balances" 
     SIZE 25 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Statement 
     LABEL "&Statement of Account":L 
     SIZE 32.8 BY 1.14 TOOLTIP "Show Statement of Account"
     FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Done"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print"
     BGCOLOR 8 .

DEFINE VARIABLE LC_CCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 10  NO-UNDO.

DEFINE VARIABLE LC_FCDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.2 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "G/L C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_LCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_OCDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 66.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Fiscal AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Fiscal &Year" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Show AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Local", 1,
"&Control", 2
     SIZE 12.4 BY 2.38 TOOLTIP "Select Currency" NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.2 BY 1.52.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 68.4 BY 2.29.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ACBAL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ACBAL.AB_Month FORMAT "X(14)" COLUMN-FONT 4
      ACBAL.FC_Debit COLUMN-LABEL "D e b i t" FORMAT ">>,>>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 4
      ACBAL.FC_Credit COLUMN-LABEL "C r e d i t" FORMAT ">>,>>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 9
      ACBAL.FC_Balance COLUMN-LABEL "Balance EOM" FORMAT "->>,>>>,>>>,>>>,>>9.99<"
      (IF (LI_Show = 1) THEN (ACBAL.LC_Debit) ELSE (ACBAL.CC_Debit)) COLUMN-LABEL "D e b i t" FORMAT ">>,>>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 4
      (IF (LI_Show = 1) THEN (ACBAL.LC_Credit) ELSE (ACBAL.CC_Credit)) COLUMN-LABEL "C r e d i t" FORMAT ">>,>>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 9
      (IF (LI_Show = 1) THEN (ACBAL.LC_Balance) ELSE (ACBAL.CC_Balance)) COLUMN-LABEL "Balance EOM" FORMAT "->>,>>>,>>>,>>>,>>9.99<"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 152.4 BY 12.91
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     CHART.GL_Desc AT ROW 1.19 COL 28.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 68.4 BY 1.05 TOOLTIP "General Ledger Description"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LI_Show AT ROW 1.19 COL 111.8 HELP
          "Select C/Y Balances to List" NO-LABEL
     LC_LCur AT ROW 1.19 COL 127.6 COLON-ALIGNED
     CHART.GL_No AT ROW 1.24 COL 12.8 COLON-ALIGNED
          LABEL "G/Ledger" FORMAT "99-999-99.X"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     Btn_Reports AT ROW 1.33 COL 142.2 HELP
          "Print Balances"
     Btn_OK AT ROW 1.33 COL 148.4 HELP
          "Close Window"
     LC_CCur AT ROW 2.43 COL 127.6 COLON-ALIGNED
     CHART.GL_Parent AT ROW 2.48 COL 12.8 COLON-ALIGNED
          LABEL "Parent G/L" FORMAT "99-999-99.X"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CHART.GL_Detail AT ROW 2.52 COL 31.8
          VIEW-AS TOGGLE-BOX
          SIZE 9.6 BY .95
          FGCOLOR 4 FONT 4
     CHART.GL_Grp_3rdP AT ROW 2.52 COL 50
          VIEW-AS TOGGLE-BOX
          SIZE 28.2 BY .95
          FGCOLOR 4 FONT 4
     CHART.GL_Grp_Detail AT ROW 2.52 COL 80.6
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .95
          FGCOLOR 4 FONT 4
     CHART.GL_3rdParty AT ROW 3.48 COL 31.8
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .95
          FGCOLOR 4 FONT 4
     CHART.GL_Grp_RCenter AT ROW 3.48 COL 50
          VIEW-AS TOGGLE-BOX
          SIZE 27.2 BY .95
          FGCOLOR 4 FONT 4
     CHART.GL_Trial AT ROW 3.48 COL 80.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.8 BY .95
          FGCOLOR 4 FONT 4
     LC_FCur AT ROW 3.62 COL 127.6 COLON-ALIGNED
     CHART.GL_Official AT ROW 3.71 COL 12.8 COLON-ALIGNED
          LABEL "Official G/L"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_Fiscal AT ROW 4.91 COL 12.8 COLON-ALIGNED HELP
          "Enter Fiscal Year" DEBLANK  AUTO-RETURN 
     LC_FCDesc AT ROW 4.91 COL 21.2 COLON-ALIGNED NO-LABEL
     LC_OCDesc AT ROW 4.91 COL 82.8 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 6.14 COL 2.2 HELP
          "A/c Balances"
     Bn_Control AT ROW 19.29 COL 2.2
     Bn_Statement AT ROW 19.29 COL 64.4 HELP
          "Display Statement of A/c"
     RECT-4 AT ROW 1.19 COL 141.4
     "Show:" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 1.38 COL 104.6
     RECT-5 AT ROW 2.43 COL 30.4
     SPACE(57.19) SKIP(15.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "General Ledger Account's Balances":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_OCDesc Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Control IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Control:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CHART.GL_Desc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CHART.GL_No IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN CHART.GL_Official IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CHART.GL_Parent IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN LC_CCur IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCur IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LCur IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OCDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ACBAL"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.ACBAL.AB_Month
"ACBAL.AB_Month" ? "X(14)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.ACBAL.FC_Debit
"ACBAL.FC_Debit" "D e b i t" ">>,>>>,>>>,>>>,>>9.99<" "decimal" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.ACBAL.FC_Credit
"ACBAL.FC_Credit" "C r e d i t" ">>,>>>,>>>,>>>,>>9.99<" "decimal" ? 9 ? ? ? ? no ?
     _FldNameList[4]   > ims.ACBAL.FC_Balance
"ACBAL.FC_Balance" "Balance EOM" "->>,>>>,>>>,>>>,>>9.99<" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"(IF (LI_Show = 1) THEN (ACBAL.LC_Debit) ELSE (ACBAL.CC_Debit))" "D e b i t" ">>,>>>,>>>,>>>,>>9.99<" ? ? 4 ? ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"(IF (LI_Show = 1) THEN (ACBAL.LC_Credit) ELSE (ACBAL.CC_Credit))" "C r e d i t" ">>,>>>,>>>,>>>,>>9.99<" ? ? 9 ? ? ? ? no ?
     _FldNameList[7]   > "_<CALC>"
"(IF (LI_Show = 1) THEN (ACBAL.LC_Balance) ELSE (ACBAL.CC_Balance))" "Balance EOM" "->>,>>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* General Ledger Account's Balances */
DO:
  APPLY "GO" TO FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Control
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Control Main-Dlg
ON CHOOSE OF Bn_Control IN FRAME Main-Dlg /* Control Balances */
DO:
   IF NOT GL_Develop THEN RETURN NO-APPLY.
   IF ACBAL.AB_RecNo > 0  AND
      ACBAL.AB_RecNo < 13 THEN DO:
      RUN acc\gl\CtrlGLBal.p (LEDGER.GL_NO, ACBAL.AB_RecNo, LI_Fiscal).
      IF RETURN-VALUE = "" THEN DO:
         IF CHART.GL_Detail OR
            CHART.GL_3rdParty
            THEN RUN CreateACBal.
            ELSE RUN CreateGrpBal.
         RUN OpenQuery.
      END.
   END.
   ELSE DO:
      MESSAGE "AVAILABLE ONLY FOR A SELECT MONTH!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Statement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Statement Main-Dlg
ON CHOOSE OF Bn_Statement IN FRAME Main-Dlg /* Statement of Account */
DO:
   ASSIGN FRAME Main-Dlg:VISIBLE = no.
   RUN acc\gl\GLSOA.w (BUFFER CHART, LD_Date).
   ASSIGN FRAME Main-Dlg:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_3rdParty
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_3rdParty Main-Dlg
ON VALUE-CHANGED OF CHART.GL_3rdParty IN FRAME Main-Dlg /* 3rd Party A/c */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Detail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Detail Main-Dlg
ON VALUE-CHANGED OF CHART.GL_Detail IN FRAME Main-Dlg /* Detail */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Grp_3rdP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Grp_3rdP Main-Dlg
ON VALUE-CHANGED OF CHART.GL_Grp_3rdP IN FRAME Main-Dlg /* 3rd Party accounts Group */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Grp_Detail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Grp_Detail Main-Dlg
ON VALUE-CHANGED OF CHART.GL_Grp_Detail IN FRAME Main-Dlg /* Details Group */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Grp_RCenter
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Grp_RCenter Main-Dlg
ON VALUE-CHANGED OF CHART.GL_Grp_RCenter IN FRAME Main-Dlg /* Rev./Cost center Group */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Trial
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Trial Main-Dlg
ON VALUE-CHANGED OF CHART.GL_Trial IN FRAME Main-Dlg /* Trial Balance */
DO:   
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Fiscal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Fiscal Main-Dlg
ON LEAVE OF LI_Fiscal IN FRAME Main-Dlg /* Fiscal Year */
DO:
   ASSIGN LI_Work  = LI_Fiscal
          LI_Fiscal
          LI_Fiscal = (IF LI_Fiscal > 0 AND LI_Fiscal < 100
                          THEN (1900 + LI_Fiscal) ELSE LI_Fiscal).
   DISPLAY LI_Fiscal
      WITH FRAME {&FRAME-NAME}.
   IF LI_Fiscal > YEAR(TODAY) THEN DO:
      MESSAGE "Invalid Fiscal Year"
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN LI_Fiscal = LI_Work.
      DISPLAY LI_Fiscal WITH FRAME Main-Dlg.
      RETURN NO-APPLY.
   END.
   IF CHART.GL_Detail OR
      CHART.GL_3rdParty
      THEN RUN CreateACBal.
      ELSE RUN CreateGrpBal.
   ASSIGN MAIN-BRW:FGCOLOR = (IF LI_Fiscal <> INTEGER(GC_Fiscal) THEN 4 ELSE 1).
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Show Main-Dlg
ON VALUE-CHANGED OF LI_Show IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_Show = 1 THEN
      ASSIGN LC_OCDesc         = LC_LCDesc 
             LC_OCDesc:FGCOLOR = 14.
   ELSE 
      ASSIGN LC_OCDesc         = LC_CCDesc 
             LC_OCDesc:FGCOLOR = 10.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   ASSIGN ACBAL-REC = RECID(ACBAL).
   IF ACBAL.AB_RecNo > 0  AND
      ACBAL.AB_RecNo < 13 AND
      (CHART.GL_Detail OR
       CHART.GL_3rdParty) THEN DO:
      ASSIGN LD_Date = DATE(ACBAL.AB_RecNo, 1, LI_Fiscal)
             Bn_Statement:SENSITIVE = yes.
      IF GL_Develop THEN ENABLE Bn_Control WITH FRAME Main-Dlg.
   END.
   ELSE DO:
      ASSIGN Bn_Statement:SENSITIVE = no.
      IF GL_Develop THEN DISABLE Bn_Control WITH FRAME Main-Dlg.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".

RUN lib\GetParam.p ("_SYSTEM.INI", {&NEGATIVE-ACC-BAL}, OUTPUT LC_WORK).
ASSIGN LI_AcBalSign = (IF LC_WORK = "DB" THEN 1 ELSE -1).

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   DO i = 1 TO 14:
      CREATE ACBAL.
      ASSIGN ACBAL.AB_RecNo   = (i - 1)
             ACBAL.AB_Month   = ""
             ACBAL.FC_Debit   = 0
             ACBAL.FC_Credit  = 0
             ACBAL.FC_Balance = 0
             ACBAL.LC_Debit   = 0
             ACBAL.LC_Credit  = 0
             ACBAL.LC_Balance = 0
             ACBAL.CC_Debit   = 0
             ACBAL.CC_Credit  = 0
             ACBAL.CC_Balance = 0.
   END.
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
       ASSIGN LC_CCDesc = ENTRY(1, LC_Work)
              LC_CCur   = ENTRY(2, LC_Work)
              LI_Work   = (40 - LENGTH(TRIM(LC_CCDesc)) / 2)
              LC_CCDesc = FILL(" ", LI_WORK) + " " + LC_CCDesc.
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
       ASSIGN LC_LCDesc = ENTRY(1, LC_Work)
              LC_LCur   = ENTRY(2, LC_Work)
              LI_Work   = (40 - LENGTH(TRIM(LC_LCDesc)) / 2)
              LC_LCDesc = FILL(" ", LI_WORK) + " " + LC_LCDesc.
   RUN lib\GetCYDes.p (CHART.Cur_Code, no, OUTPUT LC_Work).
       ASSIGN LC_FCDesc = ENTRY(1, LC_Work)
              LC_FCur   = ENTRY(2, LC_Work)
              LI_Fiscal = INTEGER(GC_Fiscal)
              LI_Work   = (40 - LENGTH(TRIM(LC_FCDesc)) / 2)
              LC_FCDesc = FILL(" ", LI_WORK) + " " + LC_FCDesc
              LC_OCDesc = LC_LCDesc
              LL_WORK   = MAIN-BRW:MOVE-AFTER-TAB(LI_Fiscal:handle).
   
   DO WITH FRAME Main-Dlg:
      RUN enable_UI.
      IF CHART.GL_Parent = "00000000"
         THEN CHART.GL_Parent:SCREEN-VALUE = "".
      IF CHART.GL_Detail OR
         CHART.GL_3rdParty 
         THEN RUN CreateACBal.
         ELSE RUN CreateGrpBal.

      IF CHART.Cur_Code = "01" THEN
         ASSIGN LI_Show = 2
                LI_Show:SENSITIVE = yes
                LC_OCDesc = LC_CCDesc
                LC_OCDesc:FGCOLOR = 10.
      ELSE
         IF CHART.Cur_Code = SYSENV.Budget_Cur THEN
            ASSIGN LI_Show = 1
                   LI_Show:SENSITIVE = yes
                   LC_OCDesc = LC_LCDesc
                   LC_OCDesc:FGCOLOR = 14.
      RUN OpenQuery.
      IF GL_Develop THEN DO:
         ENABLE Bn_Control WITH FRAME {&FRAME-NAME}.
      END.
   END.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateACBal Main-Dlg 
PROCEDURE CreateACBal :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   FIND LEDGER WHERE LEDGER.Fiscal_Year = STRING(LI_Fiscal,"9999")
                 AND LEDGER.GL_NO  = CHART.GL_NO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE LEDGER THEN DO:
      MESSAGE "No Records for Fiscal Year " + STRING(LI_Fiscal,"9999")
         VIEW-AS ALERT-BOX INFORMATION.
      ASSIGN LI_Fiscal = LI_Work.
      DISPLAY LI_Fiscal WITH FRAME Main-Dlg.
      RETURN "ERROR".
   END.
   /* Get BBF */
   ASSIGN LD_FCBAL = LEDGER.FC_CREDIT[13] - LEDGER.FC_DEBIT[13]
          LD_LCBAL = LEDGER.LC_CREDIT[13] - LEDGER.LC_DEBIT[13]
          LD_CCBAL = LEDGER.CC_CREDIT[13] - LEDGER.CC_DEBIT[13].

   FIND ACBAL WHERE ACBAL.AB_RecNo = 0 NO-ERROR.
   ASSIGN ACBAL.AB_Month   = "- BBF " + STRING(LI_Fiscal - 1, "9999")
          ACBAL.FC_Debit   = LEDGER.FC_DEBIT[13]
          ACBAL.FC_Credit  = LEDGER.FC_CREDIT[13]
          ACBAL.FC_Balance = LD_FCBAL * LI_AcBalSign
          ACBAL.LC_Debit   = LEDGER.LC_DEBIT[13]
          ACBAL.LC_Credit  = LEDGER.LC_CREDIT[13]
          ACBAL.LC_Balance = LD_LCBAL * LI_AcBalSign
          ACBAL.CC_Debit   = LEDGER.CC_DEBIT[13]
          ACBAL.CC_Credit  = LEDGER.CC_CREDIT[13]
          ACBAL.CC_Balance = LD_CCBAL * LI_AcBalSign.

    DO i = 1 TO 14:
       IF i = 13 THEN NEXT.
       ASSIGN LI_Work = (IF i = 14 THEN 13 ELSE i).
       FIND ACBAL WHERE ACBAL.AB_RecNo = LI_Work NO-ERROR.
       IF i < 13 THEN
          ASSIGN LC_Work = STRING(i,"99") + ". " + ENTRY(i, {incl\months.i}).
       ELSE
          ASSIGN LC_WORK = (IF LI_Fiscal = INTEGER(GC_Fiscal)
                               THEN "** YTD **"
                               ELSE "- Bal/End " + STRING(LI_Fiscal, "9999") + " **").
       IF i = 14 THEN 
          ASSIGN LD_FCBAL = 0
                 LD_LCBAL = 0
                 LD_CCBAL = 0.
       ASSIGN ACBAL.AB_Month   = LC_Work
              ACBAL.FC_Debit   = LEDGER.FC_DEBIT[i]
              ACBAL.FC_Credit  = LEDGER.FC_CREDIT[i]
              LD_FCBAL         = LD_FCBAL - ACBAL.FC_Debit + ACBAL.FC_Credit
              ACBAL.FC_Balance = LD_FCBAL * LI_AcBalSign
              ACBAL.LC_Debit   = LEDGER.LC_DEBIT[i]
              ACBAL.LC_Credit  = LEDGER.LC_CREDIT[i]
              LD_LCBAL         = LD_LCBAL - ACBAL.LC_Debit + ACBAL.LC_Credit
              ACBAL.LC_Balance = LD_LCBAL * LI_AcBalSign
              ACBAL.CC_Debit   = LEDGER.CC_DEBIT[i]
              ACBAL.CC_Credit  = LEDGER.CC_CREDIT[i]
              LD_CCBAL         = LD_CCBAL - ACBAL.CC_Debit + ACBAL.CC_Credit
              ACBAL.CC_Balance = LD_CCBAL * LI_AcBalSign.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateGrpBal Main-Dlg 
PROCEDURE CreateGrpBal :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LD_FCTotDB       AS DEC   NO-UNDO.
DEF VAR LD_FCTotCR       AS DEC   NO-UNDO.
DEF VAR LD_LCTotDB       AS DEC   NO-UNDO.
DEF VAR LD_LCTotCR       AS DEC   NO-UNDO.
DEF VAR LD_CCTotDB       AS DEC   NO-UNDO.
DEF VAR LD_CCTotCR       AS DEC   NO-UNDO.

DO WITH FRAME Main-Dlg:
   ASSIGN FRAME Main-Dlg:SENSITIVE = no.
          LL_WORK = SESSION:SET-WAIT-STATE("general").
   FOR EACH ACBAL:
       ASSIGN ACBAL.FC_Debit   = 0
              ACBAL.FC_Credit  = 0
              ACBAL.FC_Balance = 0
              ACBAL.LC_Debit   = 0
              ACBAL.LC_Credit  = 0
              ACBAL.LC_Balance = 0
              ACBAL.CC_Debit   = 0
              ACBAL.CC_Credit  = 0
              ACBAL.CC_Balance = 0.
   END.
   RUN acc\gl\GLChild.p (CHART.GL_No, LI_Fiscal).

   FIND ACBAL WHERE ACBAL.AB_RecNo = 0 NO-ERROR.
   ASSIGN ACBAL.AB_Month   = " - BBF From " + STRING(LI_Fiscal - 1, "9999")
          ACBAL.FC_Balance = ACBAL.FC_Credit - ACBAL.FC_Debit
          LD_FCBal         = ACBAL.FC_Balance
          ACBAL.FC_Balance = ACBAL.LC_Credit - ACBAL.LC_Debit
          LD_LCBal         = ACBAL.LC_Balance
          ACBAL.CC_Balance = ACBAL.CC_Credit - ACBAL.CC_Debit
          LD_CCBal         = ACBAL.CC_Balance
          LD_FCTotDB       = ACBAL.FC_Debit
          LD_FCTotCR       = ACBAL.FC_Credit
          LD_LCTotDB       = ACBAL.LC_Debit
          LD_LCTotCR       = ACBAL.LC_Credit
          LD_CCTotDB       = ACBAL.CC_Debit
          LD_CCTotCR       = ACBAL.CC_Credit.
         
   FOR EACH ACBAL WHERE ACBAL.AB_RecNo > 0:
       IF ACBAL.AB_RecNo = 13 THEN DO:
          ASSIGN ACBAL.AB_Month    = (IF LI_Fiscal = INTEGER(GC_Fiscal)
                                         THEN "** YTD **"
                                         ELSE "- Bal/End " + STRING(LI_Fiscal, "9999") + " **")
                 ACBAL.FC_Debit    = LD_FCTotDB
                 ACBAL.FC_Credit   = LD_FCTotCR
                 ACBAL.FC_Balance  = LD_FCTotCR - LD_FCTotDB
                 ACBAL.LC_Debit    = LD_LCTotDB
                 ACBAL.LC_Credit   = LD_LCTotCR
                 ACBAL.LC_Balance  = LD_LCTotCR - LD_LCTotDB
                 ACBAL.CC_Debit    = LD_CCTotDB
                 ACBAL.CC_Credit   = LD_CCTotCR
                 ACBAL.CC_Balance  = LD_CCTotCR - LD_CCTotDB.
          NEXT.
       END.
       ASSIGN ACBAL.AB_Month   = STRING(ACBAL.AB_RecNo,"99") + ". " + 
                                 ENTRY(ACBAL.AB_RecNo, {incl\months.i})
              LD_FCBal         = LD_FCBal + ACBAL.FC_Credit - ACBAL.FC_Debit
              LD_FCTotDB       = LD_FCTotDB + ACBAL.FC_Debit
              LD_FCTotCR       = LD_FCTotCR + ACBAL.FC_Credit
              ACBAL.FC_Balance = LD_FCBal
              LD_LCBal         = LD_LCBal + ACBAL.LC_Credit - ACBAL.LC_Debit
              LD_LCTotDB       = LD_LCTotDB + ACBAL.LC_Debit
              LD_LCTotCR       = LD_LCTotCR + ACBAL.LC_Credit
              ACBAL.LC_Balance = LD_LCBal
              LD_CCBal         = LD_CCBal + ACBAL.CC_Credit - ACBAL.CC_Debit
              LD_CCTotDB       = LD_CCTotDB + ACBAL.CC_Debit
              LD_CCTotCR       = LD_CCTotCR + ACBAL.CC_Credit
              ACBAL.CC_Balance = LD_CCBal.
   END.
   FOR EACH ACBAL:
       ASSIGN ACBAL.FC_Balance = ACBAL.FC_Balance * LI_AcBalSign
              ACBAL.LC_Balance = ACBAL.LC_Balance * LI_AcBalSign
              ACBAL.CC_Balance = ACBAL.CC_Balance * LI_AcBalSign.
   END.

   ASSIGN FRAME Main-Dlg:SENSITIVE = yes
          LL_WORK = SESSION:SET-WAIT-STATE("").
   RUN OpenQuery.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  DISPLAY LI_Show LC_LCur LC_CCur LC_FCur LI_Fiscal LC_FCDesc LC_OCDesc 
      WITH FRAME Main-Dlg.
  IF AVAILABLE CHART THEN 
    DISPLAY CHART.GL_Desc CHART.GL_No CHART.GL_Parent CHART.GL_Detail 
          CHART.GL_Grp_3rdP CHART.GL_Grp_Detail CHART.GL_3rdParty 
          CHART.GL_Grp_RCenter CHART.GL_Trial CHART.GL_Official 
      WITH FRAME Main-Dlg.
  ENABLE LI_Show Btn_Reports Btn_OK CHART.GL_Detail CHART.GL_Grp_3rdP 
         CHART.GL_Grp_Detail CHART.GL_3rdParty CHART.GL_Grp_RCenter 
         CHART.GL_Trial LI_Fiscal MAIN-BRW Bn_Statement 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Main-Dlg 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   OPEN QUERY MAIN-BRW
        FOR EACH ACBAL NO-LOCK.
   DISPLAY LI_Show
           LC_OCDesc.
   REPOSITION MAIN-BRW TO RECID ACBAL-REC NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


