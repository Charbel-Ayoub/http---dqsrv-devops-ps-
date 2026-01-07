&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\gl\ACBal.w
Description: 3rd-Party A/c Balances
 Parameters: Input BUFFER ACCOUNTS
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&SCOPED-DEFINE NEGATIVE-ACC-BAL  "NEGATIVE-ACC-BAL"
{incl\sysvar.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER PI_PIN  AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_ACC  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_FUND AS CHAR NO-UNDO.
&ELSE
DEF VAR PI_PIN  AS INT  NO-UNDO.
DEF VAR PC_ACC  AS CHAR NO-UNDO.
DEF VAR PC_FUND AS CHAR NO-UNDO.
FIND first FUNDBAL NO-LOCK NO-ERROR.
IF AVAILABLE FUNDBAL THEN PC_FUND = FUNDBAL.FUNDCODE.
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
DEF VAR LD_Date      AS DATE    NO-UNDO.
DEF VAR ACBAL-REC    AS RECID   NO-UNDO.
DEF VAR LI_AcBalSign AS INT     NO-UNDO.

DEF TEMP-TABLE       ACBAL  NO-UNDO LIKE ACBAL.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACBAL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ACBAL.AB_Month ACBAL.FC_Credit ~
ACBAL.FC_Debit ACBAL.FC_Balance LC_Credit LC_Debit LC_Balance 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ACBAL NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ACBAL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ACBAL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ACBAL


/* Definitions for DIALOG-BOX Main-Dlg                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Reports Btn_OK LI_Fiscal MAIN-BRW ~
Bn_Statement 
&Scoped-Define DISPLAYED-FIELDS ACBAL.CC_Balance FUNDS.FundCode ~
FUNDS.FundDesc 
&Scoped-define DISPLAYED-TABLES ACBAL FUNDS
&Scoped-define FIRST-DISPLAYED-TABLE ACBAL
&Scoped-define SECOND-DISPLAYED-TABLE FUNDS
&Scoped-Define DISPLAYED-OBJECTS LI_Fiscal LC_FCDesc LC_OCDesc Li_PIN ~
LC_PINname LC_acc FC_Cur LC_CyDesc dBookRate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ACBAL.CC_Balance 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Statement 
     LABEL "&Statement of Account":L 
     SIZE 25.2 BY 1.14 TOOLTIP "Show Statement of Account"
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

DEFINE VARIABLE dBookRate AS DECIMAL FORMAT " ->>>,>>>,>>9.99<":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 29.6 BY 1.14
     BGCOLOR 0 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE FC_Cur AS CHARACTER FORMAT " 99" 
     LABEL "Currency" 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_acc AS CHARACTER FORMAT " X(256)":U 
     LABEL "A/c" 
      VIEW-AS TEXT 
     SIZE 30 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CyDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 42.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FCDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 65.6 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_OCDesc AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 66.6 BY 1
     BGCOLOR 8 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINname AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 78.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Fiscal AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN 
     SIZE 7.6 BY 1 TOOLTIP "Fiscal Year"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Li_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "Pin" 
      VIEW-AS TEXT 
     SIZE 15 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13 BY 1.62.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 1.43.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 31.2 BY 1.62
     BGCOLOR 0 .

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ACBAL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ACBAL.AB_Month COLUMN-LABEL " Month" FORMAT "X(15)":U COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 8 COLUMN-FONT 4
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 3 LABEL-FONT 4
      ACBAL.FC_Credit COLUMN-LABEL "P u r c h a s e" FORMAT ">>,>>>,>>>,>>>,>>9.99<<<<<":U
            WIDTH 19.2 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 4 LABEL-BGCOLOR 8 LABEL-FONT 4
      ACBAL.FC_Debit COLUMN-LABEL "S a l e" FORMAT ">>,>>>,>>>,>>>,>>9.99<<<<<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 8 LABEL-FONT 4
      ACBAL.FC_Balance COLUMN-LABEL "Balance EOM" FORMAT "->,>>>,>>>,>>>,>>9.99<<<<<":U
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 8 LABEL-FONT 4
      LC_Credit COLUMN-LABEL "P u r c h a s e" FORMAT ">>,>>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-BGCOLOR 15 LABEL-FONT 4
      LC_Debit COLUMN-LABEL "S a l e" FORMAT ">>,>>>,>>>,>>>,>>9.99<":U
            WIDTH 20.8 COLUMN-FGCOLOR 4 LABEL-BGCOLOR 15 LABEL-FONT 4
      LC_Balance COLUMN-LABEL "Balance EOM" FORMAT "->>,>>>,>>>,>>>,>>9.99<":U
            WIDTH 22.2 LABEL-BGCOLOR 15 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 152.6 BY 13
         FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Reports AT ROW 2 COL 142 HELP
          "Print Balances"
     Btn_OK AT ROW 2 COL 148.2 HELP
          "Close Window"
     LI_Fiscal AT ROW 3.67 COL 7.6 COLON-ALIGNED HELP
          "Enter Fiscal Year" DEBLANK  AUTO-RETURN 
     LC_FCDesc AT ROW 3.86 COL 16.6 COLON-ALIGNED NO-LABEL
     LC_OCDesc AT ROW 3.86 COL 82.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 5 COL 2.2 HELP
          "A/c Balances"
     Bn_Statement AT ROW 18.19 COL 86.6 HELP
          "Display Statement of A/c"
     ACBAL.CC_Balance AT ROW 18.24 COL 60 COLON-ALIGNED
          LABEL "Units Held at End of Month" FORMAT "->>>,>>>,>>>,>>>,>>9.99<<<<<"
          VIEW-AS FILL-IN 
          SIZE 22.2 BY 1.05
          BGCOLOR 12 FGCOLOR 15 
     Li_PIN AT ROW 1.14 COL 13.4 COLON-ALIGNED
     LC_PINname AT ROW 1.14 COL 29 COLON-ALIGNED NO-LABEL
     LC_acc AT ROW 1.91 COL 13.4 COLON-ALIGNED
     FC_Cur AT ROW 1.91 COL 59 COLON-ALIGNED
     LC_CyDesc AT ROW 1.91 COL 65.2 COLON-ALIGNED NO-LABEL
     dBookRate AT ROW 2.1 COL 109.4 COLON-ALIGNED NO-LABEL
     FUNDS.FundCode AT ROW 2.67 COL 13.4 COLON-ALIGNED
          LABEL "F/I Code" FORMAT " X(15)"
           VIEW-AS TEXT 
          SIZE 15 BY .62 TOOLTIP "Finanacial Instrument Code"
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.FundDesc AT ROW 2.67 COL 29 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 78.6 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     RECT-6 AT ROW 1.81 COL 110.6
     RECT-4 AT ROW 1.81 COL 141.4
     RECT-5 AT ROW 3.48 COL 2.2
     " Book Rate" VIEW-AS TEXT
          SIZE 11.8 BY .76 AT ROW 1.1 COL 110.6
          BGCOLOR 0 FGCOLOR 15 FONT 4
     SPACE(33.19) SKIP(17.65)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Account's Financial Instrument Balances...":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_OCDesc Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN ACBAL.CC_Balance IN FRAME Main-Dlg
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN dBookRate IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FC_Cur IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FUNDS.FundCode IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN FUNDS.FundDesc IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN LC_acc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CyDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OCDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PINname IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Li_PIN IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ACBAL"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.ACBAL.AB_Month
"ACBAL.AB_Month" " Month" "X(15)" "character" 8 0 4 3 15 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.ACBAL.FC_Credit
"ACBAL.FC_Credit" "P u r c h a s e" ">>,>>>,>>>,>>>,>>9.99<<<<<" "decimal" ? 9 ? 8 4 4 no ? no no "19.2" yes no no "U" "" ""
     _FldNameList[3]   > ims.ACBAL.FC_Debit
"ACBAL.FC_Debit" "S a l e" ">>,>>>,>>>,>>>,>>9.99<<<<<" "decimal" ? 4 ? 8 4 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.ACBAL.FC_Balance
"ACBAL.FC_Balance" "Balance EOM" "->,>>>,>>>,>>>,>>9.99<<<<<" "decimal" ? ? ? 8 4 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"LC_Credit" "P u r c h a s e" ">>,>>>,>>>,>>>,>>9.99<" ? ? 9 ? 15 ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"LC_Debit" "S a l e" ">>,>>>,>>>,>>>,>>9.99<" ? ? 4 ? 15 ? 4 no ? no no "20.8" yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"LC_Balance" "Balance EOM" "->>,>>>,>>>,>>>,>>9.99<" ? ? ? ? 15 ? 4 no ? no no "22.2" yes no no "U" "" ""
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
ON END-ERROR OF FRAME Main-Dlg /* Account's Financial Instrument Balances... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Statement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Statement Main-Dlg
ON CHOOSE OF Bn_Statement IN FRAME Main-Dlg /* Statement of Account */
DO:
   ASSIGN FRAME Main-Dlg:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (PI_PIN,PC_ACC,PC_FUND, LD_Date).
   ASSIGN FRAME Main-Dlg:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Fiscal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Fiscal Main-Dlg
ON LEAVE OF LI_Fiscal IN FRAME Main-Dlg /* Year */
DO:
   ASSIGN LI_Work   = LI_Fiscal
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
   RUN CreateACBal.
   ASSIGN MAIN-BRW:FGCOLOR = (IF LI_Fiscal <> INTEGER(GC_Fiscal) THEN 4 ELSE 1).
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ENTRY OF MAIN-BRW IN FRAME Main-Dlg
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   ASSIGN ACBAL-REC = RECID(ACBAL).
   IF ACBAL.AB_RecNo > 0  AND
      ACBAL.AB_RecNo < 13 THEN DO:
      ASSIGN LD_Date = DATE(ACBAL.AB_RecNo, 1, LI_Fiscal)
             Bn_Statement:SENSITIVE = yes
             CC_BALANCE:LABEL = "Units on Hold at End " + ENTRY(2,ACBAL.AB_MONTH," ").
   END.
   ELSE DO:
      ASSIGN Bn_Statement:SENSITIVE = no
             CC_BALANCE:LABEL = "Units on Hold at End " + ENTRY(2,ACBAL.AB_MONTH," ").
   END.
   IF ACBAL.LC_Balance <> 0 AND
      ACBAL.FC_Balance <> 0 THEN DO:
      ASSIGN dBookRate = ROUND(ACBAL.LC_Balance / ACBAL.FC_Balance, 2).
      DISPLAY dBookRate WITH FRAME Main-Dlg.
   END.
   ELSE DO:
      HIDE dBookRate IN FRAME Main-Dlg.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
FIND FUNDS WHERE FUNDS.FUNDCODE = PC_FUND NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDS THEN RETURN "ERROR".

DO li_work = INT(gc_fiscal) TO 1985 BY -1:
    FIND FUNDBAL WHERE fundbal.fiscal_year = STRING(li_work,"9999")
                   AND fundbal.PIN         = PI_PIN
                   AND fundbal.Acc_Key     = PC_ACC
                   AND fundbal.fundcode    = funds.fundcode NO-LOCK NO-ERROR.
    IF AVAIL FUNDBAL THEN LEAVE.
END.
IF NOT AVAILABLE FUNDBAL THEN do:
   MESSAGE "Account Balance Record not found!".
   RETURN "ERROR".
END.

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
   FC_Cur = FUNDBAL.Acc_CurCode.
   RUN lib\GetCYDes.p (FC_Cur, no, OUTPUT LC_Work).
   ASSIGN LC_CyDesc  = ENTRY(1, LC_Work)
          LI_Fiscal  = INTEGER(GC_Fiscal)
          LI_Work    = 40
          LC_FCDesc  = FILL(" ", LI_WORK) + " " + "I n   U n i t s"
          LC_OCDesc  = FILL(" ", LI_WORK) + " " + "A m o u n t s  /  " + ENTRY(2, LC_Work)
          LI_Work    = LI_Fiscal
          Li_Pin     = Pi_Pin
          Lc_Acc     = Pc_Acc.
   IF Li_Pin <> 0 then do:
      FIND PERSONS WHERE PERSONS.PIN = Li_Pin NO-LOCK NO-ERROR.
      IF AVAILABLE PERSONS THEN LC_PINNAME = {INCL\FULLNAME.I}.
   end.

   RUN CreateACBal.

   DO WITH FRAME Main-Dlg:
      RUN enable_UI.
{\DQPROG\INCL\fix_brwmouse.i}
      RUN OpenQuery.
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
   FIND fundbal WHERE fundbal.Fiscal_Year = STRING(LI_Fiscal,"9999")
                  AND fundbal.PIN         = PI_PIN
                  AND fundbal.Acc_Key     = PC_ACC
                  and fundbal.fundcode    = funds.fundcode
                  NO-LOCK NO-ERROR.
   IF NOT AVAILABLE fundbal THEN DO:
      MESSAGE "No Records for Fiscal Year " + STRING(LI_Fiscal,"9999")
         VIEW-AS ALERT-BOX INFORMATION.
      ASSIGN LI_Fiscal = LI_Work.
      DISPLAY LI_Fiscal WITH FRAME Main-Dlg.
      RETURN "ERROR".
   END.
   /* Get BBF */
   ASSIGN LD_FCBAL = fundbal.Fd_PURUNIT[13]  - fundbal.FD_SALUNIT[13]
          LD_LCBAL = fundbal.FD_PURVALUE[13] - fundbal.FD_SALVALUE[13]
          LD_CCBAL = fundbal.fd_holdunit[13].

   FIND ACBAL WHERE ACBAL.AB_RecNo = 0 NO-ERROR.
   ASSIGN ACBAL.AB_Month   = "- BBF " + STRING(LI_Fiscal - 1, "9999")
          ACBAL.FC_Debit   = fundbal.Fd_SALUNIT[13]
          ACBAL.FC_Credit  = fundbal.FD_PURUNIT[13]
          ACBAL.FC_Balance = LD_FCBAL
          ACBAL.LC_Debit   = fundbal.FD_SALVALUE[13]
          ACBAL.LC_Credit  = fundbal.FD_PURVALUE[13]
          ACBAL.LC_Balance = LD_LCBAL
          ACBAL.CC_Balance = LD_CCBAL.

    DO i = 1 TO 14:
       IF i = 13 THEN NEXT.
       ASSIGN LI_Work = (IF i = 14 THEN 13 ELSE i).
       FIND ACBAL WHERE ACBAL.AB_RecNo = LI_Work NO-ERROR.
       IF i < 13 THEN
          ASSIGN LC_Work = STRING(i,"99") + ". " + ENTRY(i, {incl\months.i}).
       ELSE
          ASSIGN LC_WORK = (IF LI_Fiscal = INTEGER(GC_Fiscal)
                               THEN "** YTD **"
                               ELSE "- Bal/End " + STRING(LI_Fiscal, "9999")).
       IF i = 14 THEN 
          ASSIGN LD_FCBAL = 0
                 LD_LCBAL = 0
                 LD_CCBAL = 0.
       ASSIGN ACBAL.AB_Month   = LC_Work
              ACBAL.FC_Debit   = fundbal.Fd_SALUNIT[i]
              ACBAL.FC_Credit  = fundbal.FD_PURUNIT[i]
              LD_FCBAL         = LD_FCBAL - ACBAL.FC_Debit + ACBAL.FC_Credit
              ACBAL.FC_Balance = LD_FCBAL
              ACBAL.LC_Debit   = fundbal.FD_SALVALUE[i]
              ACBAL.LC_Credit  = fundbal.FD_PURVALUE[i]
              LD_LCBAL         = LD_LCBAL - ACBAL.LC_Debit + ACBAL.LC_Credit
              LD_CCBAL         = LD_CCBAL + fundbal.FD_HOLDUNIT[i]
              ACBAL.LC_Balance = LD_LCBAL
              ACBAL.CC_Balance = LD_CCBAL.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY LI_Fiscal LC_FCDesc LC_OCDesc Li_PIN LC_PINname LC_acc FC_Cur 
          LC_CyDesc dBookRate 
      WITH FRAME Main-Dlg.
  IF AVAILABLE ACBAL THEN 
    DISPLAY ACBAL.CC_Balance 
      WITH FRAME Main-Dlg.
  IF AVAILABLE FUNDS THEN 
    DISPLAY FUNDS.FundCode FUNDS.FundDesc 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Reports Btn_OK LI_Fiscal MAIN-BRW Bn_Statement 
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
   /* GET FIRST MAIN-BRW. */
   REPOSITION MAIN-BRW TO RECID ACBAL-REC NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

