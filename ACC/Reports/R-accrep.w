&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: R-ACCREP.w
  Description: Accounting Reporting Template
       Author: E. Irani
 XLS Password: SysAdmin
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
    DEF VAR PC_CurType      AS CHAR NO-UNDO INIT "".
&ELSE
/*    DEF INPUT PARAMETER PC_AccReport AS CHAR NO-UNDO.
    DEF INPUT PARAMETER PD_Date      AS DATE NO-UNDO.*/
    DEF INPUT PARAMETER PC_CurType   AS CHAR NO-UNDO.
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "ACCREP"
&SCOPED-DEFINE REP_DESC     "Accounting Reporting Template"
&SCOPED-DEFINE REP_TABLE    ACCREPHDR
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "ACC\"
&SCOPED-DEFINE PROG_NAME    "R-ACCREP.W"
&SCOPED-DEFINE REP_TEMP     "ACCREP.XLS"
DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR PB_Total            AS INT          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
DEF VAR cTruncGLNo          AS CHAR         NO-UNDO.
{incl\ExcelDef.i}
{incl\MakeRep.i}

/* Parameters Definitions ---                                           */
&IF "{&REP_SCOPE}" = "R" &THEN          /* IF Printing 1 Record Only */
    &IF DEFINED(UIB_is_Running) NE 0 &THEN
        DEF VAR LR_RECID AS RECID NO-UNDO.
        FIND FIRST USERS NO-LOCK.
        ASSIGN LR_RECID = RECID(USERS).
    &ELSE
        DEF INPUT PARAMETER LR_RECID AS RECID NO-UNDO.
    &ENDIF
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Program    AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS txtDate Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_ReportName txtDate LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetChartCurrency Main-Dlg 
FUNCTION GetChartCurrency RETURNS CHARACTER
  (INPUT PC_GL_No AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetCurrency Main-Dlg 
FUNCTION GetCurrency RETURNS CHARACTER
  (INPUT PC_CurType AS CHAR, INPUT PC_AccReport AS CHAR, INPUT PC_AccCell AS CHAR) FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetGLAccAmount Main-Dlg 
FUNCTION GetGLAccAmount RETURNS DECIMAL
 (PC_GL_No AS CHAR , PI_YEAR AS INT, PI_MONTH AS INT, PC_CURTYPE AS CHAR,
  PC_OPTYPE AS CHAR, PL_CUMUL AS LOG)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetLedger Main-Dlg 
FUNCTION GetLedger RETURNS DECIMAL
  (INPUT PC_OpType AS CHAR, INPUT PC_CurType AS CHAR, INPUT PI_Column AS INTEGER) FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetMonth Main-Dlg 
FUNCTION GetMonth RETURNS INTEGER
  (INPUT-OUTPUT PI_Year AS INT, INPUT PI_CurrentMonth AS INT, INPUT PI_Month AS INT, INPUT PC_Rel AS CHAR) FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetTechSum Main-Dlg 
FUNCTION GetTechSum RETURNS DECIMAL
  (INPUT PC_CurType AS CHAR, INPUT PC_ValueList AS CHAR) FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetTPAccAmount Main-Dlg 
FUNCTION GetTPAccAmount RETURNS DECIMAL
   (INPUT PI_PIN AS INT , INPUT PI_PIN_SEQ AS INT, INPUT PC_GL_No AS CHAR,
    INPUT PI_YEAR AS INT, INPUT PI_MONTH AS INT, INPUT  PC_CURTYPE AS CHAR,
    INPUT PC_OPTYPE AS CHAR, INPUT PL_CUMUL AS LOG)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetTPAccCurrency Main-Dlg 
FUNCTION GetTPAccCurrency RETURNS CHARACTER
  (INPUT PI_PIN AS INTEGER, INPUT PI_PIN_Seq AS INTEGER) FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetTPAcct Main-Dlg 
FUNCTION GetTPAcct RETURNS DECIMAL
 (INPUT PC_OpType AS CHAR, INPUT PC_CurType AS CHAR, INPUT PI_Column AS INTEGER) FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetTSByAccDest Main-Dlg 
FUNCTION GetTSByAccDest RETURNS DECIMAL
 (INPUT PI_YEAR AS INT, PI_MONTH AS INT, INPUT PC_AccDest AS CHAR, INPUT PC_SubType AS CHAR,
  INPUT PC_SrcOfBus AS CHAR, INPUT PC_ValueList AS CHAR, INPUT PC_CURTYPE AS CHAR, INPUT PL_CUMUL AS LOG)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetTSByBranch Main-Dlg 
FUNCTION GetTSByBranch RETURNS DECIMAL
 (INPUT PI_YEAR AS INT, PI_MONTH AS INT, INPUT PC_BrCode AS CHAR, INPUT PC_SubType AS CHAR,
  INPUT PC_SrcOfBus AS CHAR, INPUT PC_ValueList AS CHAR, INPUT PC_CURTYPE AS CHAR, INPUT PL_CUMUL AS LOG)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetTSByProduct Main-Dlg 
FUNCTION GetTSByProduct RETURNS DECIMAL
 (INPUT PI_YEAR AS INT, PI_MONTH AS INT, INPUT PC_Product AS CHAR, INPUT PC_SubType AS CHAR,
  INPUT PC_SrcOfBus AS CHAR, INPUT PC_ValueList AS CHAR, INPUT PC_CURTYPE AS CHAR, INPUT PL_CUMUL AS LOG)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetYear Main-Dlg 
FUNCTION GetYear RETURNS INTEGER
  (INPUT PI_CurrentYear AS INT, INPUT PI_Year AS INT, INPUT PL_Rel AS LOGICAL) FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD SumUpAccounts Main-Dlg 
FUNCTION SumUpAccounts RETURNS DECIMAL
 (INPUT PC_Report AS CHAR, INPUT PC_Cell AS CHAR, INPUT PI_Year AS INT, INPUT PI_Month AS INT,
  INPUT PL_UpTo AS LOGICAL, INPUT PC_BalType AS CHAR, INPUT PC_CurType AS CHAR) FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD TruncGLNo Main-Dlg 
FUNCTION TruncGLNo RETURNS CHARACTER
 (INPUT PC_Gl_No AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_ReportName AS CHARACTER FORMAT "X(256)":U INITIAL "Balance Sheet Report" 
     VIEW-AS FILL-IN 
     SIZE 31 BY 1
     FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Click the Print button to start generating the report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE txtDate AS DATE FORMAT "99/99/9999":U 
     LABEL "As At" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE txtReport AS CHARACTER FORMAT "X(256)":U INITIAL "R1" 
     LABEL "Report" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1.05 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     txtReport AT ROW 1.24 COL 8.6 COLON-ALIGNED
     LC_ReportName AT ROW 1.24 COL 16 COLON-ALIGNED NO-LABEL
     txtDate AT ROW 1.24 COL 54 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_Print AT ROW 1.24 COL 74.8 HELP
          "Generate Report"
     LC_Status AT ROW 2.43 COL 3 NO-LABEL
     Btn_Cancel AT ROW 2.48 COL 74.8
     SPACE(0.19) SKIP(0.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Generate ..."
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_ReportName IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN txtReport IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       txtReport:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Generate ... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Generate ... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Generate ... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
      ASSIGN LL_Halted = yes.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE <> "" THEN DO:
        MESSAGE "Invalid Report".
        APPLY "ENTRY" TO txtReport.
        RETURN NO-APPLY.
   END.
/*
   /* Count Records */
   {incl\DBCount.i &DB-TABLE     = "ACCREPDET" 
                   &WHERE-CLAUSE = " " 
                   &COUNTER      = "PB_Total"}
*/  
   ASSIGN Btn_Cancel:LABEL = "Stop"
          Btn_Print:SENSITIVE = FALSE
          LC_Status:SCREEN-VALUE = "Generating report... Click Stop to abort."
          LL_Halted = no.
   RUN Generate.
   IF LL_Halted THEN
      ASSIGN LC_Status:SCREEN-VALUE = "Report was cancelled on user request!"
             LC_Work = "** Started and Cancelled Report: " + {&REP_DESC} + " **".
   ELSE
      ASSIGN LC_Status:SCREEN-VALUE = "Report was successfully generated"
             LC_Work = "Generated Report: " + {&REP_DESC}.
   ASSIGN Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   ASSIGN txtDate:screen-value = STRING(TODAY)
          LC_Program = "acc\reports\AccRep.xls"
          LC_Program = GetProgram(LC_Program, GL_Develop)
        /*  LC_Program = "DEV\ELIE-I\AROPE\ACCREP.XLS" (for testing) */
          FRAME Main-Dlg:TITLE = "Generating " + LC_ReportName + "...".
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 &IF "{&MENU_RUN}" = "yes" &THEN
  RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                               ELSE RETURN.
 &ENDIF
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmStop Main-Dlg 
PROCEDURE ConfirmStop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN LL_Halted = no.
   MESSAGE "Would you like to Stop Generating Report:" SKIP(1)
           {&REP_DESC}
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Halted.
   IF LL_Halted THEN DO:
      Btn_Print:SENSITIVE = YES.
   END.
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
  DISPLAY LC_ReportName txtDate LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE txtDate Btn_Print Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NBR AS INT NO-UNDO INIT 0.
DEF VAR LC_FileName AS CHAR NO-UNDO.
DEF VAR I           AS INT  NO-UNDO.
DEF VAR MaxI        AS INT  NO-UNDO INIT 4.
DEF VAR LD_AccAmount AS DECIMAL EXTENT 4 NO-UNDO.
DEF VAR LI_Year     AS INT NO-UNDO.
DEF VAR LI_Month    AS INT NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LI_LastDay  AS INT NO-UNDO.
DEF VAR LC_CurShort AS CHAR NO-UNDO.
DEF VAR LC_CurType  AS CHAR NO-UNDO.


ASSIGN LC_FileName = GC_Dir + "ACCREPH.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
OUTPUT STREAM DataStream CLOSE. /* Close Stream */
ASSIGN LC_FileName   = GC_Dir + "ACCREP.TXT"
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).


MAIN-LOOP:
DO WITH FRAME Main-Dlg:
    FOR EACH AccRepHdr WHERE AccReport = txtReport NO-LOCK:
        PROCESS EVENTS.
        IF LL_Halted THEN DO:
           RUN ConfirmStop.
           IF LL_Halted THEN LEAVE MAIN-LOOP.
        END.
        LC_CurType = (IF PC_CurType = "" THEN ACCREPHDR.Acc_CurType ELSE PC_CurType).
        LC_CurShort = GetCurrency (LC_CurType, AccRepHdr.AccReport, AccRepHdr.Acc_Cell).
        RUN LIB\GETCYDES.P (INPUT LC_CurShort, INPUT no, OUTPUT LC_CurShort).
        LC_CurShort = ENTRY (2, LC_CurShort).
        DO I = 1 TO MaxI :
            IF NOT (AccRepHdr.Acc_Year[I] = 0 AND NOT AccRepHdr.Acc_Rel_Year[I]) THEN DO:
                LI_Year = GetYear (YEAR(txtDate), AccRepHdr.Acc_Year[I], AccRepHdr.Acc_Rel_Year[I]).
                LI_Month = GetMonth (LI_Year, MONTH (txtDate), AccRepHdr.Acc_Month[I], AccRepHdr.Acc_Rel_Month[I]).
                LD_AccAmount[I] = SumUpAccounts (ACCREPHDR.AccReport, ACCREPHDR.Acc_Cell, LI_Year, LI_Month,  AccRepHdr.Acc_ForUp, AccRepHdr.Acc_BalType, LC_CurType).
                IF LI_Month = 13 THEN LD_Date = DATE(01, 01, LI_Year).
                ELSE IF LI_Month = 14 THEN LD_Date = DATE(12, 31, LI_Year).
                ELSE DO:
                    LD_Date = DATE(LI_Month, 1, LI_Year).
                    RUN LIB\LASTDAY.P (INPUT LD_DATE, OUTPUT LI_LastDay).
                    LD_Date = DATE(LI_Month, LI_LastDay, LI_Year).
                    IF LD_Date > TODAY THEN LD_Date = TODAY.
                END.
                EXPORT STREAM DataStream DELIMITER "," AccRepHdr.Acc_Cell + STRING (I)
                                                     ACCREPHDR.Acc_Desc
                                                     "D" + STRING (LD_Date, "99/99/9999")
                                                     LC_CurShort
                                                     LD_AccAmount[I].
                LI_Nbr = LI_Nbr + 1.
            END. /* IF */
        END. /* DO */
    END. /* FOR EACH */
    OUTPUT STREAM DataStream CLOSE. /* closee stream */
END. /* DO WITH FRAME */
IF LL_Halted THEN RETURN "".
ASSIGN cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_Nbr,">>>>>>>>9"))
       cOrgXLS  = LC_Program
       cXLSFile = GC_Dir + "ACCREP.XLS"
       cXLSCaption = LC_ReportName
       iXLSSetupSheet = 8
       iHideSheetsFrom = 6
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

DO WITH FRAME MAIN-DLG:
    ASSIGN BTN_PRINT:SENSITIVE = YES.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN txtReport txtDate.
    FIND FIRST ACCREPHDR WHERE ACCREPHDR.AccReport = txtReport NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ACCREPHDR THEN RETURN "ERROR".
                               ELSE RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetChartCurrency Main-Dlg 
FUNCTION GetChartCurrency RETURNS CHARACTER
  (INPUT PC_GL_No AS CHAR) :
    FIND CHART WHERE CHART.GL_No = PC_GL_No NO-LOCK NO-ERROR.
    IF AVAILABLE CHART THEN RETURN CHART.Cur_Code.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetCurrency Main-Dlg 
FUNCTION GetCurrency RETURNS CHARACTER
  (INPUT PC_CurType AS CHAR, INPUT PC_AccReport AS CHAR, INPUT PC_AccCell AS CHAR):

    IF PC_CurType = "LC" OR PC_CurType = "CC" THEN DO:
        FIND SYSENV WHERE SYSENV.Co_No = "01".
        IF AVAILABLE SYSENV THEN DO:
            RETURN IF PC_CurType = "LC" THEN SYSENV.Base_Cur ELSE SYSENV.Budget_Cur.
        END.
    END.
    ELSE DO:
        FIND FIRST AccRepDet WHERE AccRepDet.AccReport = PC_AccReport AND AccRepDet.Acc_Cell = PC_AccCell NO-LOCK NO-ERROR.
        IF AVAILABLE AccRepDet THEN DO:
            IF AccRepDet.Acc_Type = "L" THEN
                RETURN GetChartCurrency (ACCREPDET.GL_No).
            ELSE IF AccRepDet.Acc_Type = "T" THEN
                RETURN GetTPaccCurrency (AccRepDet.PIN, AccRepDet.Acc_PINSeq).
        END.
    END.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetGLAccAmount Main-Dlg 
FUNCTION GetGLAccAmount RETURNS DECIMAL
 (PC_GL_No AS CHAR , PI_YEAR AS INT, PI_MONTH AS INT, PC_CURTYPE AS CHAR,
  PC_OPTYPE AS CHAR, PL_CUMUL AS LOG) :

    DEF VAR LD_ACCAMOUNT AS DECIMAL INIT 0 NO-UNDO.
    DEF VAR LD_BALANCE   AS DECIMAL INIT 0 NO-UNDO.
    DEF VAR I AS INTEGER NO-UNDO.
    ASSIGN cTruncGLNo = TruncGLNo(PC_GL_NO) .
    CASE PC_OPTYPE:
        WHEN "DB-BAL" OR WHEN "CR-BAL" THEN DO:
            FOR EACH CHART WHERE CHART.GL_NO BEGINS cTruncGLNo NO-LOCK:
                IF NOT CHART.GL_3rdParty THEN DO:
                    FIND LEDGER WHERE LEDGER.GL_NO = CHART.GL_NO AND LEDGER.FISCAL_YEAR = STRING(PI_YEAR) NO-LOCK NO-ERROR.
                    IF AVAILABLE LEDGER THEN DO:
                        IF PL_CUMUL AND PI_Month <= 12 THEN DO:
                            DO I = 1 TO PI_Month:
                                LD_Balance = GetLedger ("Balance", PC_CurType, I).
                                IF PC_OPTYPE = "DB-BAL" THEN
                                    LD_ACCAMOUNT = LD_ACCAMOUNT + (IF LD_Balance < 0 THEN ABS(LD_Balance) ELSE 0).
                                ELSE
                                    LD_ACCAMOUNT = LD_ACCAMOUNT + (IF LD_Balance > 0 THEN LD_Balance ELSE 0).
                            END. /* DO I */
                            LD_BALANCE = GetLedger ("Balance", PC_CurType, 13).
                            IF PC_OPTYPE = "DB-BAL" THEN
                                LD_ACCAMOUNT = LD_ACCAMOUNT + (IF LD_BALANCE < 0 THEN ABS(LD_BALANCE) ELSE 0).
                            ELSE
                                LD_ACCAMOUNT = LD_ACCAMOUNT + (IF LD_BALANCE > 0 THEN LD_BALANCE ELSE 0).
                        END. /* IF NOT PL_CUMUL OR PI_MONTH > 13 */
                        ELSE DO:
                            LD_Balance = GetLedger ("Balance", PC_CurType, PI_Month).
                            IF PC_OPTYPE = "DB-BAL" THEN
                                LD_ACCAMOUNT = LD_ACCAMOUNT + (IF LD_BALANCE < 0 THEN ABS(LD_BALANCE) ELSE 0).
                            ELSE
                                LD_ACCAMOUNT = LD_ACCAMOUNT + (IF LD_BALANCE > 0 THEN LD_BALANCE ELSE 0).
                        END.
                    END.    
                END.
                ELSE DO:
                    FOR EACH ACCOUNTS WHERE ACCOUNTS.GL_No = CHART.GL_No USE-INDEX ACCBYGL NO-LOCK,
                        EACH TPACCTF WHERE TPACCTF.Fiscal_Year = STRING (PI_YEAR)
                                       AND TPACCTF.PIN = ACCOUNTS.PIN
                                       AND TPACCTF.PIN_Seq = ACCOUNT.PIN_Seq NO-LOCK:
                        LD_Balance = GetTPAcct ("Balance", PC_CurType, PI_MONTH).
                        IF PC_OPTYPE = "DB-BAL" THEN
                            LD_ACCAMOUNT = LD_ACCAMOUNT + (IF LD_Balance < 0 THEN ABS(LD_Balance) ELSE 0).
                        ELSE
                            LD_ACCAMOUNT = LD_ACCAMOUNT + (IF LD_Balance > 0 THEN LD_Balance ELSE 0).
                    END.
                END.
            END.  /* FOR EACH CHART */
        END.
        OTHERWISE DO:
            FOR EACH LEDGER WHERE LEDGER.FISCAL_YEAR = STRING(PI_YEAR) AND LEDGER.GL_NO BEGINS cTruncGLNo NO-LOCK:
                IF PL_CUMUL AND PI_Month <= 12 THEN DO:
                    DO I = 1 TO PI_Month:
                        LD_ACCAMOUNT = LD_ACCAMOUNT + GetLedger (PC_OPTYPE, PC_CURTYPE, I).
                    END.
                    LD_AccAmount = LD_AccAmount + GetLedger (PC_OpType, PC_CurType, 13).
                END.
                ELSE LD_ACCAMOUNT = LD_AccAmount + GetLedger (PC_OPTYPE, PC_CURTYPE, PI_MONTH).
            END.
        END.    
    END CASE.
    RETURN LD_ACCAMOUNT.   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetLedger Main-Dlg 
FUNCTION GetLedger RETURNS DECIMAL
  (INPUT PC_OpType AS CHAR, INPUT PC_CurType AS CHAR, INPUT PI_Column AS INTEGER):

DEF VAR LD_Balance  AS DECIMAL NO-UNDO INIT 0.
DEF VAR LD_Sum      AS DECIMAL NO-UNDO INIT 0.

  CASE PC_OpType:
        WHEN "Debit" THEN DO:
            CASE PC_CurType:
                WHEN "LC" THEN RETURN LEDGER.LC_Debit[PI_Column].
                WHEN "CC" THEN RETURN LEDGER.CC_Debit[PI_Column].
                WHEN "AC" THEN RETURN LEDGER.FC_Debit[PI_Column].
            END CASE.
        END.
        WHEN "Credit" THEN DO:
            CASE PC_CurType:
                WHEN "LC" THEN RETURN LEDGER.LC_Credit[PI_Column].
                WHEN "CC" THEN RETURN LEDGER.CC_Credit[PI_Column].
                WHEN "AC" THEN RETURN LEDGER.FC_Credit[PI_Column].
            END CASE.
        END.
        WHEN "Balance" THEN DO:
            CASE PC_CurType:
                WHEN "LC" THEN RETURN LEDGER.LC_Credit[PI_Column] - LEDGER.LC_Debit[PI_Column].
                WHEN "CC" THEN RETURN LEDGER.CC_Credit[PI_Column] - LEDGER.CC_Debit[PI_Column].
                WHEN "AC" THEN RETURN LEDGER.FC_Credit[PI_Column] - LEDGER.FC_Debit[PI_Column].
            END CASE.
        END.
    END CASE.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetMonth Main-Dlg 
FUNCTION GetMonth RETURNS INTEGER
  (INPUT-OUTPUT PI_Year AS INT, INPUT PI_CurrentMonth AS INT, INPUT PI_Month AS INT, INPUT PC_Rel AS CHAR):

    DEF VAR LI_Month AS INT NO-UNDO.
    CASE PC_Rel:
        WHEN "R" THEN
        DO:
            LI_Month = PI_CurrentMonth + PI_Month.
            IF LI_Month > 12 THEN DO:
                ASSIGN PI_Year = PI_Year + 1
                       LI_Month = LI_Month - 12.
                RETURN LI_Month.
            END.
            ELSE IF LI_Month < 1 THEN DO:
                ASSIGN PI_Year = PI_Year - 1
                       LI_Month = PI_Month + 12.
                RETURN LI_Month.        
            END.
            ELSE RETURN LI_Month.
        END.    
        WHEN "F" THEN
            RETURN PI_Month.
        WHEN "B" THEN
            RETURN 13.
        WHEN "Y" THEN
            RETURN 14.
    END CASE.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetTechSum Main-Dlg 
FUNCTION GetTechSum RETURNS DECIMAL
  (INPUT PC_CurType AS CHAR, INPUT PC_ValueList AS CHAR):

    DEF VAR LD_Sum      AS DECIMAL NO-UNDO INIT 0.
    DEF VAR I           AS INTEGER NO-UNDO.
    DEF VAR LC_Sign     AS CHAR    NO-UNDO.
    DEF VAR LC_Value    AS CHAR    NO-UNDO.
    DEF VAR LD_Amount   AS DECIMAL NO-UNDO.
    DEF VAR LI_CurIndex AS INTEGER NO-UNDO.
    I = 1.
    LI_CurIndex = IF PC_CurType = "LC" THEN 1 ELSE 2.
    DO WHILE I < NUM-ENTRIES(PC_ValueList):
        ASSIGN LC_Sign  = ENTRY(I, PC_ValueList)
               LC_Value = ENTRY(I + 1, PC_ValueList).
        CASE LC_Value:
            WHEN "Net Issued" THEN LD_Amount = TECHSUM.NetIssued[LI_CurIndex].     /* NetIssued */
            WHEN "Charges" THEN LD_Amount = TECHSUM.Charges[LI_CurIndex].       /* Charges */
            WHEN "Policy Cost" THEN LD_Amount = TECHSUM.PolicyCost[LI_CurIndex].    /* Policy Cost */
            WHEN "Fixed stamps" THEN LD_Amount = TECHSUM.FixedStps[LI_CurIndex].     /* Fixed Stamps */
            WHEN "???" THEN LD_Amount = TECHSUM.Stamps[LI_CurIndex].        /* Stamps */
            WHEN "Tax" THEN LD_Amount = TECHSUM.Tax[LI_CurIndex].           /* Tax */
            WHEN "Total premium" THEN LD_Amount = TECHSUM.TotalPrem[LI_CurIndex].     /* Total Premium */
            WHEN "Commission receivable" THEN LD_Amount = TECHSUM.ComPayable[LI_CurIndex].    /* Commission Payable */
            WHEN "Discount payable" THEN LD_Amount = TECHSUM.DiscPayable[LI_CurIndex].   /* Discount Payable */
            WHEN "Net ceded" THEN LD_Amount = TECHSUM.NetCeded[LI_CurIndex].      /* Net Ceded */
            WHEN "Commission receivable" THEN LD_Amount = TECHSUM.ComRecev[LI_CurIndex].      /* Com. Recv. */
            WHEN "Paid claims" THEN LD_Amount = TECHSUM.PaidClaims[LI_CurIndex].    /* Paid Claims */
            WHEN "Paid claims Ret" THEN LD_Amount = TECHSUM.PaidClaimsRet[LI_CurIndex]. /* Paid Claims Ret. */
            WHEN "Paid claims RI" THEN LD_Amount = TECHSUM.PaidClaimsRI[LI_CurIndex].  /* Pain Claims RI */
            WHEN "O/S claims" THEN LD_Amount = TECHSUM.OSClaims[LI_CurIndex].      /*  O/S Claims */
            WHEN "O/S claims Ret" THEN LD_Amount = TECHSUM.OSClaimsRet[LI_CurIndex].   /* O/S Claims Ret.*/
            WHEN "O/S claims RI" THEN LD_Amount = TECHSUM.OSClaimsRI[LI_CurIndex].    /* O/S Claims RI */
            WHEN "Premium reserve" THEN LD_Amount = TECHSUM.PrmReserv[LI_CurIndex].     /* Premium Reserve */
            WHEN "Premium reserve Ret" THEN LD_Amount = TECHSUM.PrmReservRet[LI_CurIndex].  /* Premium Reserve Ret. */
            WHEN "Premium reserver RI" THEN LD_Amount = TECHSUM.PrmReservRI[LI_CurIndex].   /* Premium Reserve RI */
            WHEN "Mathematical reserve" THEN LD_Amount = TECHSUM.MathReserv[LI_CurIndex].    /* Mathematical Reserve */
            WHEN "Special reserve" THEN LD_Amount = TECHSUM.SpclReserv[LI_CurIndex].    /* Special Reserve */
            WHEN "O/S Premium" THEN LD_Amount = TECHSUM.OSPrem[LI_CurIndex].        /* O/S Premium */
            WHEN "Paid commission" THEN LD_Amount = TECHSUM.PaidCom[LI_CurIndex].       /* Paid Commission */
        END CASE.
        CASE LC_Sign:
            WHEN "+" THEN LD_Sum = LD_Sum + LD_Amount.
            WHEN "-" THEN LD_Sum = LD_Sum - LD_Amount.
        END CASE.
        I = I + 2.
    END.
RETURN LD_SUM.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetTPAccAmount Main-Dlg 
FUNCTION GetTPAccAmount RETURNS DECIMAL
   (INPUT PI_PIN AS INT , INPUT PI_PIN_SEQ AS INT, INPUT PC_GL_No AS CHAR,
    INPUT PI_YEAR AS INT, INPUT PI_MONTH AS INT, INPUT  PC_CURTYPE AS CHAR,
    INPUT PC_OPTYPE AS CHAR, INPUT PL_CUMUL AS LOG) :

    DEF VAR LD_AccAmount AS DECIMAL INIT 0 NO-UNDO.
    DEF VAR I AS INTEGER NO-UNDO.
    DEF VAR LC_Gl_No AS CHAR NO-UNDO.
/****************************************************************************************
    FOR EACH TPACCTF NO-LOCK, 
        EACH ACCOUNTS OF TPACCTF NO-LOCK
            WHERE TPACCTF.Fiscal_Year = STRING(PI_Year) 
                AND TPACCTF.PIN = PI_PIN 
                AND (TPACCTF.PIN_Seq = PI_PIN_Seq 
                OR (PI_PIN_SEQ = 0 AND IMS.ACCOUNTS.GL_No BEGINS TruncGLNo(PC_GL_No))) :
        IF PL_Cumul AND PI_Month <= 12 THEN DO:
           DO I = 1 TO PI_Month:
              LD_AccAmount = LD_AccAmount + GetTPAcct (PC_OpType, PC_CurType, I).
           END.
           LD_AccAmount = LD_AccAmount + GetTPAcct (PC_OpType, PC_CurType, 13).
        END.    
        ELSE DO:
           LD_AccAmount = LD_AccAmount + GetTPAcct (PC_OpType, PC_CurType, PI_Month).
        END.
    END.
*****************************************************************************************/
    IF PI_PIN_Seq = 0 THEN DO:
        LC_GL_No = TruncGLNo(PC_GL_No).
        FOR EACH TPACCTF NO-LOCK, EACH ACCOUNTS NO-LOCK 
            WHERE ACCOUNTS.PIN = TPACCTF.PIN
            AND ACCOUNTS.PIN = TPACCTF.PIN_Seq
            AND TPACCTF.FISCAL_Year = STRING (PI_Year)
            AND TPACCTF.PIN = PI_PIN
            AND ACCOUNTS.GL_No BEGINS LC_Gl_No:
                IF PL_Cumul AND PI_Month <= 12 THEN DO:
                   DO I = 1 TO PI_Month:
                      LD_AccAmount = LD_AccAmount + GetTPAcct (PC_OpType, PC_CurType, I).
                   END.
                   LD_AccAmount = LD_AccAmount + GetTPAcct (PC_OpType, PC_CurType, 13).
                END.    
                ELSE DO:
                   LD_AccAmount = LD_AccAmount + GetTPAcct (PC_OpType, PC_CurType, PI_Month).
                END.
        END.        
    END.
    ELSE DO:
        FIND TPACCTF WHERE TPACCTF.FISCAL_Year = STRING (PI_Year) 
                       AND TPACCTF.PIN = PI_PIN 
                       AND TPACCTF.PIN_Seq = PI_PIN_Seq NO-LOCK NO-ERROR.
        IF AVAILABLE TPACCTF THEN DO:
            IF PL_Cumul AND PI_Month <= 12 THEN DO:
               DO I = 1 TO PI_Month:
                  LD_AccAmount = LD_AccAmount + GetTPAcct (PC_OpType, PC_CurType, I).
               END.
               LD_AccAmount = LD_AccAmount + GetTPAcct (PC_OpType, PC_CurType, 13).
            END.    
            ELSE DO:
               LD_AccAmount = GetTPAcct (PC_OpType, PC_CurType, PI_Month).
            END.
        END.               
    END.
    RETURN LD_ACCAMOUNT.   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetTPAccCurrency Main-Dlg 
FUNCTION GetTPAccCurrency RETURNS CHARACTER
  (INPUT PI_PIN AS INTEGER, INPUT PI_PIN_Seq AS INTEGER):

    FIND ACCOUNTS WHERE ACCOUNTS.PIN = PI_PIN AND ACCOUNTS.PIN_Seq = PI_PIN_Seq NO-LOCK NO-ERROR.
    IF AVAILABLE ACCOUNTS THEN RETURN ACCOUNTS.Cur_Code.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetTPAcct Main-Dlg 
FUNCTION GetTPAcct RETURNS DECIMAL
 (INPUT PC_OpType AS CHAR, INPUT PC_CurType AS CHAR, INPUT PI_Column AS INTEGER):

    CASE PC_OpType:
        WHEN "Debit" THEN DO:
            CASE PC_CurType:
                WHEN "LC" THEN RETURN TPACCTF.LC_Debit[PI_Column].
                WHEN "CC" THEN RETURN TPACCTF.CC_Debit[PI_Column].
                WHEN "AC" THEN RETURN TPACCTF.FC_Debit[PI_Column].
            END CASE.
        END.
        WHEN "Credit" THEN DO:
            CASE PC_CurType:
                WHEN "LC" THEN RETURN TPACCTF.LC_Credit[PI_Column].
                WHEN "CC" THEN RETURN TPACCTF.CC_Credit[PI_Column].
                WHEN "AC" THEN RETURN TPACCTF.FC_Credit[PI_Column].
            END CASE.
        END.
        WHEN "Balance" THEN DO:
            CASE PC_CurType:
                WHEN "LC" THEN RETURN TPACCTF.LC_Credit[PI_Column] - TPACCTF.LC_Debit[PI_Column].
                WHEN "CC" THEN RETURN TPACCTF.CC_Credit[PI_Column] - TPACCTF.CC_Debit[PI_Column].
                WHEN "AC" THEN RETURN TPACCTF.FC_Credit[PI_Column] - TPACCTF.FC_Debit[PI_Column].
            END CASE.
        END. 
    END CASE.    
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetTSByAccDest Main-Dlg 
FUNCTION GetTSByAccDest RETURNS DECIMAL
 (INPUT PI_YEAR AS INT, PI_MONTH AS INT, INPUT PC_AccDest AS CHAR, INPUT PC_SubType AS CHAR,
  INPUT PC_SrcOfBus AS CHAR, INPUT PC_ValueList AS CHAR, INPUT PC_CURTYPE AS CHAR, INPUT PL_CUMUL AS LOG) :

    DEF VAR LD_AccAmount AS DECIMAL INIT 0 NO-UNDO.
    DEF VAR I AS INTEGER NO-UNDO.
    FOR EACH TECHSUM, EACH PRODUCT
                      WHERE TECHSUM.Fiscal_Year = STRING (PI_Year)
                      AND (TECHSUM.Sub_Month = PI_Month OR (PL_Cumul AND TECHSUM.Sub_Month < PI_Month))
                      AND TECHSUM.Sub_Type = PC_SubType
                      AND (TECHSUM.Src_of_Bus = PC_SrcOfBus OR PC_SrcOfBus = "")
                      AND TECHSUM.Product = PRODUCT.Product
                      AND PRODUCT.Acc_Dest = PC_AccDest NO-LOCK:
                      
        LD_AccAmount = LD_AccAmount + GetTechSum (PC_CURTYPE, PC_ValueList).
    END.
    
    RETURN LD_ACCAMOUNT.   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetTSByBranch Main-Dlg 
FUNCTION GetTSByBranch RETURNS DECIMAL
 (INPUT PI_YEAR AS INT, PI_MONTH AS INT, INPUT PC_BrCode AS CHAR, INPUT PC_SubType AS CHAR,
  INPUT PC_SrcOfBus AS CHAR, INPUT PC_ValueList AS CHAR, INPUT PC_CURTYPE AS CHAR, INPUT PL_CUMUL AS LOG) :

    DEF VAR LD_AccAmount AS DECIMAL INIT 0 NO-UNDO.
    DEF VAR I AS INTEGER NO-UNDO.
    FOR EACH TECHSUM, EACH PRODUCT
                      WHERE TECHSUM.Fiscal_Year = STRING (PI_Year)
                      AND (TECHSUM.Sub_Month = PI_Month OR (PL_Cumul AND TECHSUM.Sub_Month < PI_Month))
                      AND TECHSUM.Sub_Type = PC_SubType
                      AND (TECHSUM.Src_of_Bus = PC_SrcOfBus OR PC_SrcOfBus = "")
                      AND TECHSUM.Product = PRODUCT.Product
                      AND PRODUCT.Br_Code = PC_BrCode NO-LOCK:
                      
        LD_AccAmount = LD_AccAmount + GetTechSum (PC_CURTYPE, PC_ValueList).
    END.
    
    RETURN LD_ACCAMOUNT.   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetTSByProduct Main-Dlg 
FUNCTION GetTSByProduct RETURNS DECIMAL
 (INPUT PI_YEAR AS INT, PI_MONTH AS INT, INPUT PC_Product AS CHAR, INPUT PC_SubType AS CHAR,
  INPUT PC_SrcOfBus AS CHAR, INPUT PC_ValueList AS CHAR, INPUT PC_CURTYPE AS CHAR, INPUT PL_CUMUL AS LOG) :

    DEF VAR LD_AccAmount AS DECIMAL INIT 0 NO-UNDO.
    DEF VAR I AS INTEGER NO-UNDO.
    
    FOR EACH TECHSUM WHERE TECHSUM.Fiscal_Year = STRING (PI_Year)
                       AND (TECHSUM.Sub_Month = PI_Month OR (PL_Cumul AND TECHSUM.Sub_Month < PI_Month))
                       AND TECHSUM.Product = PC_Product
                       AND TECHSUM.Sub_Type = PC_SubType
                       AND (TECHSUM.Src_of_Bus = PC_SrcOfBus OR PC_SrcOfBus = "") NO-LOCK:
        LD_AccAmount = LD_AccAmount + GetTechSum (PC_CURTYPE, PC_ValueList).
    END.
    
    RETURN LD_ACCAMOUNT.   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetYear Main-Dlg 
FUNCTION GetYear RETURNS INTEGER
  (INPUT PI_CurrentYear AS INT, INPUT PI_Year AS INT, INPUT PL_Rel AS LOGICAL):

    IF PL_Rel THEN RETURN PI_CurrentYear + PI_Year.
    ELSE RETURN  PI_Year.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION SumUpAccounts Main-Dlg 
FUNCTION SumUpAccounts RETURNS DECIMAL
 (INPUT PC_Report AS CHAR, INPUT PC_Cell AS CHAR, INPUT PI_Year AS INT, INPUT PI_Month AS INT,
  INPUT PL_UpTo AS LOGICAL, INPUT PC_BalType AS CHAR, INPUT PC_CurType AS CHAR):

    DEF VAR LD_Sum AS DECIMAL INITIAL 0 NO-UNDO.
    DEF VAR LD_Amount AS DECIMAL INITIAL 0 NO-UNDO.

    FOR EACH ACCREPDET WHERE ACCREPDET.AccReport = PC_Report AND ACCREPDET.Acc_Cell = PC_Cell NO-LOCK:
        /* DEFINE IN THE FOLLOWING WHICH FUNCTION TO CALL ACCORDING TO THE ACCREPDET RECORD TYPE. */
        CASE Acc_Type:
            WHEN "L" THEN DO:   /* if Ledger account */
                LD_Amount = GetGLAccAmount (ACCREPDET.GL_No, PI_Year, PI_Month, PC_CurType, PC_BalType, PL_UpTo).
            END.
            WHEN "T" THEN DO:   /* if third-party Account */
                LD_Amount = GetTPAccAmount (ACCREPDET.PIN, ACCREPDET.Acc_PinSeq, ACCREPDET.GL_No, PI_Year, PI_Month, PC_CurType, PC_BalType, PL_UpTo).
            END.
            WHEN "P" THEN DO:   /* if Tech Sum - Product */
                LD_Amount = GetTSByProduct (PI_Year, PI_Month, ACCREPDET.Product, ACCREPDET.Sub_Type, ACCREPDET.Src_of_Bus, ACCREPDET.ValueList, PC_CurType, PL_UpTo).
            END.    
            WHEN "A" THEN DO:   /* if Tech Sum - Accounting Destination */
                LD_Amount = GetTSByAccDest (PI_Year, PI_Month, ACCREPDET.Acc_Dest, ACCREPDET.Sub_Type, ACCREPDET.Src_of_Bus, ACCREPDET.ValueList, PC_CurType, PL_UpTo).
            END.    
            WHEN "B" THEN DO:   /* if Tech Sum - Branch */
                LD_Amount = GetTSByAccDest (PI_Year, PI_Month, ACCREPDET.Br_Code, ACCREPDET.Sub_Type, ACCREPDET.Src_of_Bus, ACCREPDET.ValueList, PC_CurType, PL_UpTo).
            END.    
        END CASE.
        CASE ACCREPDET.Acc_OpSign:
            WHEN "+" THEN LD_Sum = LD_Sum + LD_Amount.
            WHEN "-" THEN LD_Sum = LD_Sum - LD_Amount.
        END CASE.
    END.
    RETURN LD_Sum.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION TruncGLNo Main-Dlg 
FUNCTION TruncGLNo RETURNS CHARACTER
 (INPUT PC_Gl_No AS CHAR ) :

    DEF VAR LC_GL_No    AS CHAR NO-UNDO.
    ASSIGN LC_GL_NO = SUBSTR(PC_GL_NO,1,7).
    IF INTEGER(SUBSTR(LC_GL_NO,6,2)) = 0 THEN DO:
       ASSIGN LC_GL_NO = SUBSTR(LC_GL_NO,1,5).
       IF INTEGER(SUBSTR(LC_GL_NO,5,1)) = 0 THEN DO:
          ASSIGN LC_GL_NO = SUBSTR(LC_GL_NO,1,4).
          IF INTEGER(SUBSTR(LC_GL_NO,4,1)) = 0 THEN DO:
             ASSIGN LC_GL_NO = SUBSTR(LC_GL_NO,1,3).
             IF INTEGER(SUBSTR(LC_GL_NO,3,1)) = 0 THEN DO:
                ASSIGN LC_GL_NO = SUBSTR(LC_GL_NO,1,2).
             END.
          END.
       END.         
    END. 
    RETURN LC_GL_No.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


