&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\gl\NewFYear.w
 Description: Open Next Fiscal Year
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/
&SCOPED-DEFINE GL-ENDYEAR       "_GL-END-YEAR"
&SCOPED-DEFINE GL-PLCLOSING     "EOY-PL-CLOSING"
&SCOPED-DEFINE GL-PROFIT        "PROFIT"
&SCOPED-DEFINE GL-LOSS          "LOSS"

{incl\sysvar.i}
{incl\Dialog.i}
&IF DEFINED(UIB_is_Running) NE 0 &THEN
 {incl\UIBisRun.i}
&ENDIF

DEF VAR PD_EOMDate          AS DATE NO-UNDO.
DEF VAR PC_Fiscal           AS CHAR NO-UNDO.

&SCOPED-DEFINE REP_NAME     "NEWFYEAR"
&SCOPED-DEFINE REP_DESC     "Closing Fiscal Year"
&SCOPED-DEFINE REP_TABLE    CHART
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   240
&SCOPED-DEFINE PAGE_LENGTH  66
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\gl\"
&SCOPED-DEFINE PROG_NAME    ""
&SCOPED-DEFINE REP_TEMP     "ENDYEAR.PRN"


/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(UIB_is_Running) NE 0 &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  DEF VAR P_Filename     AS CHAR  NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID     AS RECID NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Empty        AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.

/* incl\MakeRep.i  */          /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename     AS CHAR     NO-UNDO.
DEF VAR LD_CCRate       AS DEC      NO-UNDO.
DEF VAR LC_PLAcc        AS CHAR     NO-UNDO.
DEF VAR LC_ProfitAcc    AS CHAR     NO-UNDO.
DEF VAR LC_LossAcc      AS CHAR     NO-UNDO.
DEF VAR LI_DocNo        AS INT      NO-UNDO.
DEF VAR LI_DocSeq       AS INT      NO-UNDO.
DEF VAR LD_FCBal        AS DEC      NO-UNDO.
DEF VAR LD_LCBal        AS DEC      NO-UNDO.
DEF VAR LD_CCBal        AS DEC      NO-UNDO.
DEF VAR LD_TotDBLC      AS DEC      NO-UNDO.
DEF VAR LD_TotCRLC      AS DEC      NO-UNDO.

DEF VAR LI_CCur         AS INT      NO-UNDO.
DEF VAR LD_CYRates      AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LI_RoundTo      AS INT  EXTENT 99   NO-UNDO.
DEF VAR LC_RepOnly      AS CHAR     NO-UNDO.
DEF VAR LC_Option       AS CHAR     NO-UNDO.
DEF VAR LC_DocDesc      AS CHAR     NO-UNDO.
DEF VAR LC_DocSource    AS CHAR     NO-UNDO.
DEF VAR LC_Fiscal       AS CHAR     NO-UNDO.
DEF VAR LI_FirstDocNo   AS INT      NO-UNDO.
DEF VAR LI_LastDocNo    AS INT      NO-UNDO.
DEF VAR LI_Station      AS INT      NO-UNDO.
DEF VAR LI_SemaDate     AS INT      NO-UNDO.
DEF VAR LC_CloseAcc     AS CHAR     NO-UNDO.
DEF VAR LD_OPDate       AS DATE     NO-UNDO.
DEF VAR LD_LCEYBal      AS DEC      NO-UNDO.
DEF VAR LD_FCEYBal      AS DEC      NO-UNDO.
DEF VAR LD_CCEYBal      AS DEC      NO-UNDO.
DEF VAR LD_LCPLBal      AS DEC      NO-UNDO.
DEF VAR LD_FCPLBal      AS DEC      NO-UNDO.
DEF VAR LD_CCPLBal      AS DEC      NO-UNDO.
DEF VAR LD_LCPLCBal     AS DEC      NO-UNDO.
DEF VAR LD_FCPLCBal     AS DEC      NO-UNDO.
DEF VAR LD_CCPLCBal     AS DEC      NO-UNDO.
DEF VAR LL_ClosingPrvYear  AS LOG   NO-UNDO.
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR LL_SingleUser   AS LOG      NO-UNDO.
DEF VAR LC_NextYear     AS CHAR     NO-UNDO.

/* END VARIABLES.           *****************************************/

DEF TEMP-TABLE T-GLDOCHDR  NO-UNDO LIKE GLDOCHDR.
DEF TEMP-TABLE T-GLDOCDET  NO-UNDO LIKE GLDOCDET.

DEF BUFFER B-TPACCTF       FOR          TPACCTF.
DEF BUFFER B-LEDGER        FOR          LEDGER.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_ReportOnly LC_Notes Bn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_NYear LL_ReportOnly LD_EOMDate LC_Notes ~
LC_UserID LC_Station LD_Today 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LL_ReportOnly 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "&Start":L 
     SIZE 14 BY 1.14.

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 101.4 BY 5.1 TOOLTIP "Please read carefully before Pressing the Start Button"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_NYear AS CHARACTER FORMAT "X(256)":U 
     LABEL "Opening Fiscal Year" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " X(256)":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 8.4 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT " X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 26.6 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_EOMDate AS DATE FORMAT "99/99/9999":U 
     LABEL "at" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 71 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 70.8 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 103.4 BY 1.24
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 103.4 BY 8.1.

DEFINE VARIABLE LL_ReportOnly AS LOGICAL INITIAL yes 
     LABEL "Generate Report Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 33.6 BY .95 TOOLTIP "Activate to Generate a Report Only"
     FGCOLOR 1 FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_NYear AT ROW 2.81 COL 27.8 COLON-ALIGNED
     LL_ReportOnly AT ROW 2.91 COL 48.4
     LD_EOMDate AT ROW 2.91 COL 87.8 COLON-ALIGNED
     LC_Notes AT ROW 4.38 COL 2.4 NO-LABEL
     Bn_Print AT ROW 9.62 COL 89.8 HELP
          "Start Processing"
     REP-MSG1 AT ROW 9.67 COL 14.2 COLON-ALIGNED
     Btn_Cancel AT ROW 10.86 COL 89.8
     REP-MSG2 AT ROW 10.91 COL 14.2 COLON-ALIGNED
     LC_UserID AT ROW 1.43 COL 8.2 COLON-ALIGNED
     LC_Station AT ROW 1.43 COL 46.4 COLON-ALIGNED
     LD_Today AT ROW 1.43 COL 87.8 COLON-ALIGNED
     RECT-2 AT ROW 4.14 COL 1.6
     RECT-1 AT ROW 1.14 COL 1.6
     SPACE(0.59) SKIP(9.99)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Closing Fiscal Year":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   FRAME-NAME                                                           */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       LC_Notes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_NYear IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_EOMDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_ReportOnly IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Closing Fiscal Year */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Start */
DO:
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   IF NOT LL_ReportOnly THEN DO:
      ASSIGN LL_Work = no
             LC_Work = (IF LL_ClosingPrvYear 
                           THEN ("CLOSE FISCAL YEAR " + LC_Fiscal)
                           ELSE ("OPEN FISCAL YEAR " + STRING(INTEGER(LC_Fiscal) + 1,"9999"))).
      MESSAGE "You are about to" LC_Work SKIP(1)
              "Sure you Want to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   DISABLE {&LIST-2} Bn_Print
      WITH FRAME MAIN-FRAME.
   RUN GenerateDocuments.
   IF RETURN-VALUE = "ERROR" THEN DO:
      ENABLE {&LIST-2} Bn_Print
        WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   RUN ReportLogic.
   IF LL_ReportOnly THEN DO:
      RUN util\ViewFilD.w (LC_RepName).
      ENABLE {&LIST-2} Bn_Print
        WITH FRAME MAIN-FRAME.
      DISABLE LL_ReportOnly WITH FRAME MAIN-FRAME.
      ASSIGN LL_ReportOnly:SENSITIVE = LL_SingleUser.
      RUN SysLog IN DQ-LIB1 ("END YEAR CLOSING REPORT ONLY GENERATED.").
      RUN DBSysLog IN DQ-LIB1 ("Acc","EndYear",81, "END YEAR CLOSING REPORT ONLY GENERATED.").
      APPLY "ENTRY" TO LC_Notes.
   END.
   ELSE DO:
      IF LL_ClosingPrvYear THEN DO:
         RUN PostDocuments.
         IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
         RUN SysLog IN DQ-LIB1 ("PREVIOUS YEAR WAS CLOSED.").
         RUN DBSysLog IN DQ-LIB1 ("Acc", "EndYear",82,"PREVIOUS YEAR WAS CLOSED.").
         MESSAGE "Previous Year was Closed." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         RUN CreateNextYear.
         IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
         RUN SysLog IN DQ-LIB1 ("END YEAR CLOSING DONE - NEXT YEAR ACCOUNTS CREATED.").
         RUN DBSysLog IN DQ-LIB1 ("Acc","EndYear",82,"END YEAR CLOSING DONE - NEXT YEAR ACCOUNTS CREATED.").
         MESSAGE "Next Year Accounts were Created" SKIP
                 "and  Balances were Transferred." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      RUN util\ViewFilD.w (LC_RepName).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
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
    ASSIGN LL_Started = no.
    /* Check if Passed Date is a Last Day of Month */ 
    RUN lib\CanDoIt.p  ("NewFYear", "RUN", OUTPUT LL_Work).
    IF NOT LL_Work THEN DO:
       MESSAGE "You're Not Allowed to Run this Program!"
          VIEW-AS ALERT-BOX WARNING.
       LEAVE MAIN-BLOCK.
    END.

    RUN lib\CountUser.p (OUTPUT LI_Work).
    IF LI_Work > 0 THEN DO:
       LL_SingleUser = no.
       MESSAGE "It is Required to Run this Process while" SKIP
               "No Other User is Working on the System."  SKIP
               "You may Proceed without Really Closing"   SKIP
               "the Year (Generate a Report Only)."       SKIP(1)
               "In Order to Effectively Close the Previous" SKIP
               "Year, Please Ask Users to Log-off then Retry."SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
    END.
    ELSE DO: 
       LL_SingleUser = yes.
    END.
    RUN lib\GetGLAcc.p ({&GL-ENDYEAR}, {&GL-PLCLOSING}, LC_Work, OUTPUT LC_PLAcc).
     IF RETURN-VALUE = "ERROR" THEN LEAVE MAIN-BLOCK.
    RUN lib\GetGLAcc.p ({&GL-ENDYEAR}, {&GL-PROFIT},    LC_Work, OUTPUT LC_ProfitAcc).
     IF RETURN-VALUE = "ERROR" THEN LEAVE MAIN-BLOCK.    
    RUN lib\GetGLAcc.p ({&GL-ENDYEAR}, {&GL-LOSS},      LC_Work, OUTPUT LC_LossAcc).
     IF RETURN-VALUE = "ERROR" THEN LEAVE MAIN-BLOCK.    
    FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN LEAVE MAIN-BLOCK.
    ASSIGN CRLF = CHR(13) + CHR(10).
    IF SYSENV.Prev_Year_Closed THEN DO:
       ASSIGN PC_Fiscal = GC_Fiscal.
    END.
    ELSE DO:
       ASSIGN PC_Fiscal = STRING(INTEGER(GC_Fiscal) - 1, "9999").
    END.
    IF SYSENV.Fiscal_Year > INTEGER(PC_Fiscal) THEN DO:
       ASSIGN LL_ClosingPrvYear = yes
              FRAME MAIN-FRAME:TITLE = "Closing Fiscal Year " + LC_Fiscal
              PD_EOMDate        = DATE(12,31,INTEGER(PC_Fiscal))
              LC_Fiscal         = PC_Fiscal
              LC_NYear          = LC_Fiscal
              LC_NYear:LABEL    = "Closing Fiscal Year"
              LC_Notes = "This Process will Close the Previous Fiscal Year " + LC_Fiscal + " by doing the Followings:" + CRLF + CRLF +
                         " 1- Close All EXPENSE and INCOME a/cs against the G/L: " + STRING(LC_PLAcc,"99-999-99.9") + " in a Generated Document," + CRLF + 
                         " 2- Close G/L: " + STRING(LC_PLAcc,"99-999-99.9") + " against either the PROFIT:" + STRING(LC_ProfitAcc,"99-999-99.9") + 
                             " or LOSS: " + STRING(LC_LossAcc,"99-999-99.9") + " Account, and" + CRLF +
                         " 3- Post the above Generated Documents." + CRLF + CRLF +
                         "Next you will only need to Create and Print the Last Official Journal of " + LC_Fiscal + ".".
    END.
    ELSE DO:
       ASSIGN PD_EOMDate = TODAY.
       IF MONTH(TODAY) <> 12 THEN DO:
          MESSAGE "This Process would definitely Generate Better Results" SKIP
                  "if it runs at the End of a Fiscal Year, Not NOW!" SKIP(1)
                  "             Don't you agree?"
             VIEW-AS ALERT-BOX ERROR.
          IF NOT GL_Develop THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
          ASSIGN PD_EOMDate = DATE(12,31, YEAR(TODAY)).
       END.
       ASSIGN LC_Work = STRING((YEAR(PD_EOMDate) + 1),"9999").
       IF NOT CAN-FIND(CYRATES WHERE CYRATES.Fiscal_Year = LC_Work
                                 AND CYRATES.Cur_Code    = "01"
                                 AND CYRATES.Cur_Month   = 1 NO-LOCK) THEN DO:
          MESSAGE "Currency Rates for Year" LC_Work "were NOT Found!" SKIP(1)
                  "Use the CURRENCY Update Process to Create" SKIP(1)
                  "the Year" LC_Work "Rates, then Retry." SKIP(1)
             VIEW-AS ALERT-BOX ERROR
            TITLE "Missing C/Y Rates!".
          UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
       END.
       ASSIGN LL_ClosingPrvYear = no
              LC_Fiscal         = STRING(YEAR(PD_EOMDate),"9999")
              LC_NYear          = STRING(INTEGER(LC_Fiscal) + 1, "9999")
              LC_NYear:LABEL    = "Opening Fiscal Year"
              FRAME MAIN-FRAME:TITLE  = "Open Next Fiscal Year " + LC_NYear + "..."
              LC_Notes = "This Process will Close All EXPENSE and INCOME Accounts against " +
                         "the G/L NO: " + STRING(LC_PLAcc,"99-999-99.9") + " in a Fictituous Document, and will do the followings:" + CRLF + CRLF +
                         " 1 - Transfer ALL 3rd-Party Accounts with their Balances to Next Year," + CRLF +
                         " 2 - Transfer ALL Non EXPENSE/INCOME G/Ledger Accounts with their Balances to Next Year," + CRLF +
                         " 3 - Adjust the G/L NO: " +  STRING(LC_PLAcc,"99-999-99.9") + " Balances by the Result, and" + CRLF +
                         " 4 - Open the Next Fiscal Year for Processing.".
       RUN lib\LastDay.p (PD_EOMDate, OUTPUT LI_Work).
       IF LI_Work <> DAY(PD_EOMDate) THEN DO:
          ASSIGN LI_Work = LI_Work - DAY(PD_EOMDate)
                 LL_Work = no.
          MESSAGE "You are" LI_Work "Days away from the Real End of Year," SKIP
                  "Please Confirm Running Difference of Exchange " SKIP
                  "              Process at Today's Rates." SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
           UPDATE LL_Work.
          IF NOT LL_Work THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
       END.
   
       /* Check if EOM Adjustment to CB Rates was Done */
       FIND CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                    AND CODES.Code     = "ADJTPFCA" NO-LOCK NO-ERROR.
       IF NOT AVAILABLE CODES THEN DO:
          MESSAGE "Could not Find Semaphore!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
       END.
       ASSIGN LI_Work = YEAR(PD_EOMDate) * 100 + MONTH(PD_EOMDate)
              LI_SemaDate = INTEGER(ENTRY(2,CODES.Eng_Full,"/")) * 100 +
                            INTEGER(ENTRY(1,CODES.Eng_Full,"/")).
       IF LI_Work <> LI_SemaDate THEN DO:
          MESSAGE "You need to Adjust Foreign C/Y Accounts" SKIP 
                  "Before Openning a New Fiscal Year!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          IF NOT GL_Develop THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
       END.
    END.

    ASSIGN LI_Station  = INTEGER(GC_Station)
           LC_CloseAcc = "67"          /* Expenses / Income a/c */
           LD_OPDate   = DATE(12,31,INTEGER(LC_Fiscal))
           LD_LCPLBal  = 0
           LD_FCPLBal  = 0
           LD_CCPLBal  = 0
           LI_User     = GI_UserNo
           LC_UserID   = GC_UserID
           LD_Today    = TODAY
           LC_Station  = GC_Station
           LC_UserDir  = GC_Dir 
           LC_RepName  = LC_UserDir + {&REP_TEMP}
           LC_RepDate  = STRING(TODAY, "99/99/9999")
           LC_RepTime  = STRING(TIME, "HH:MM")
           LC_Fill     = FILL("-", 130)
           LD_EOMDate  = PD_EOMDate.    
    RUN enable_UI.
    ASSIGN LL_ReportOnly = yes
           LL_ReportOnly:SENSITIVE = LL_SingleUser.
    WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTempTables MAIN-FRAME 
PROCEDURE CleanTempTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* Delete Temporary Table, just in case it's a Re-Run */
   FOR EACH T-GLDOCHDR:
       DELETE T-GLDOCHDR.
   END.
   FOR EACH T-GLDOCDET:
       DELETE T-GLDOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseDocument MAIN-FRAME 
PROCEDURE CloseDocument :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LD_LCEYBal <> 0 THEN DO:
      CREATE T-GLDOCDET.
      ASSIGN LI_DocSeq   = LI_DocSeq + 1
             T-GLDOCDET.Fiscal_Year = LC_Fiscal
             T-GLDOCDET.Station_No  = LI_Station
             T-GLDOCDET.Doc_No      = LI_DocNo
             T-GLDOCDET.Doc_Seq     = LI_DocSeq
             T-GLDOCDET.PIN         = 0
             T-GLDOCDET.PIN_Seq     = 0
             T-GLDOCDET.Third_Party = no
             T-GLDOCDET.Doc_Date    = LD_OPDate
             T-GLDOCDET.GL_No       = LC_PLAcc
             T-GLDOCDET.Org_Cur     = "01"
             T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_LCEYBal)
             T-GLDOCDET.Cur_Code    = "01"
             T-GLDOCDET.FC_Amount   = LD_FCEYBal
             T-GLDOCDET.LC_Amount   = LD_LCEYBal
             T-GLDOCDET.CC_Amount   = LD_CCEYBal
             T-GLDOCDET.Doc_Libelle = LC_DocDesc.
       IF T-GLDOCDET.LC_Amount < 0 THEN 
          ASSIGN LD_TotDBLC = LD_TotDBLC - T-GLDOCDET.LC_Amount.
       ELSE
          ASSIGN LD_TotCRLC = LD_TotCRLC + T-GLDOCDET.LC_Amount.
   END.     

   CREATE T-GLDOCHDR.
   ASSIGN T-GLDOCHDR.Fiscal_Year  = LC_Fiscal
          T-GLDOCHDR.Station_No   = INTEGER(GC_Station)
          T-GLDOCHDR.Doc_No       = LI_DocNo
          T-GLDOCHDR.Doc_Date     = LD_OPDate
          T-GLDOCHDR.Doc_Source   = LC_DocSource
          T-GLDOCHDR.Doc_Desc     = LC_DocDesc
          T-GLDOCHDR.LC_Debit     = LD_TotDBLC
          T-GLDOCHDR.LC_Credit    = LD_TotCRLC
          T-GLDOCHDR.Link_Type    = ""
          T-GLDOCHDR.Link_Refer   = ""
          T-GLDOCHDR.Nbr_Details  = LI_DocSeq
          T-GLDOCHDR.Reversed     = no
          T-GLDOCHDR.Posted       = no
          T-GLDOCHDR.User_No      = GI_UserNo.
   ASSIGN LI_LastDocNo = LI_DocNo
          LI_DocNo   = LI_DocNo + 1
          LI_DocSeq  = 0
          LD_LCPLBal = LD_LCPLBal + LD_LCEYBal
          LD_FCPLBal = LD_FCPLBal + LD_FCEYBal
          LD_CCPLBal = LD_CCPLBal + LD_CCEYBal
          LD_LCEYBal = 0
          LD_FCEYBal = 0
          LD_CCEYBal = 0.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ClosePrvYear MAIN-FRAME 
PROCEDURE ClosePrvYear :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_GlAccount    AS CHAR     NO-UNDO.
DEF VAR LC_Libelle      AS CHAR     NO-UNDO.
IF LD_LCPLBal  > 0 THEN
   ASSIGN LC_GLAccount = LC_ProfitAcc
           LC_Libelle  = "PROFIT YEAR: " + LC_Fiscal.
ELSE
   ASSIGN LC_GLAccount = LC_LossAcc
           LC_Libelle  = "LOSS YEAR: " + LC_Fiscal.

DO WITH FRAME MAIN-FRAME:
   CREATE T-GLDOCHDR.
   ASSIGN T-GLDOCHDR.Fiscal_Year  = LC_Fiscal
          T-GLDOCHDR.Station_No   = INTEGER(GC_Station)
          T-GLDOCHDR.Doc_No       = LI_DocNo
          T-GLDOCHDR.Doc_Date     = LD_OPDate
          T-GLDOCHDR.Doc_Source   = LC_DocSource
          T-GLDOCHDR.Doc_Desc     = LC_Libelle
          T-GLDOCHDR.LC_Debit     = ABSOLUTE(LD_LCPLBal)
          T-GLDOCHDR.LC_Credit    = ABSOLUTE(LD_LCPLBal)
          T-GLDOCHDR.Link_Type    = ""
          T-GLDOCHDR.Link_Refer   = ""
          T-GLDOCHDR.Nbr_Details  = 2
          T-GLDOCHDR.Reversed     = no
          T-GLDOCHDR.Posted       = no
          T-GLDOCHDR.User_No      = GI_UserNo.

   CREATE T-GLDOCDET.
   ASSIGN T-GLDOCDET.Fiscal_Year = LC_Fiscal
          T-GLDOCDET.Station_No  = LI_Station
          T-GLDOCDET.Doc_No      = LI_DocNo
          T-GLDOCDET.Doc_Seq     = 1
          T-GLDOCDET.PIN         = 0
          T-GLDOCDET.PIN_Seq     = 0
          T-GLDOCDET.Third_Party = no
          T-GLDOCDET.Doc_Date    = LD_OPDate
          T-GLDOCDET.GL_No       = LC_PLAcc
          T-GLDOCDET.Org_Cur     = "01"
          T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_LCPLBal)
          T-GLDOCDET.Cur_Code    = "01"
          T-GLDOCDET.FC_Amount   = - LD_LCPLBal
          T-GLDOCDET.LC_Amount   = - LD_LCPLBal
          T-GLDOCDET.CC_Amount   = - LD_CCPLBal
          T-GLDOCDET.Doc_Libelle = LC_Libelle.

   CREATE T-GLDOCDET.
   ASSIGN T-GLDOCDET.Fiscal_Year = LC_Fiscal
          T-GLDOCDET.Station_No  = LI_Station
          T-GLDOCDET.Doc_No      = LI_DocNo
          T-GLDOCDET.Doc_Seq     = 2
          T-GLDOCDET.PIN         = 0
          T-GLDOCDET.PIN_Seq     = 0
          T-GLDOCDET.Third_Party = no
          T-GLDOCDET.Doc_Date    = LD_OPDate
          T-GLDOCDET.GL_No       = LC_GLAccount
          T-GLDOCDET.Org_Cur     = "01"
          T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_LCPLBal)
          T-GLDOCDET.Cur_Code    = "01"
          T-GLDOCDET.FC_Amount   = LD_LCPLBal
          T-GLDOCDET.LC_Amount   = LD_LCPLBal
          T-GLDOCDET.CC_Amount   = LD_CCPLBal
          T-GLDOCDET.Doc_Libelle = LC_Libelle.
   ASSIGN LI_LastDocNo = LI_DocNo.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyDocuments MAIN-FRAME 
PROCEDURE CopyDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
   FOR EACH T-GLDOCHDR NO-LOCK
       ON ERROR UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR":
       CREATE GLDOCHDR.
       BUFFER-COPY T-GLDOCHDR
                TO   GLDOCHDR
            ASSIGN GLDOCHDR.Posted = no.
       ASSIGN LC_Work = "   Doc# " + LC_Fiscal + "/" + GC_Station + "-" + 
                                     STRING(T-GLDOCHDR.Doc_No,"9999999").
       DISPLAY STREAM R-STREAM
               LC_Work  AT 5    FORMAT "X(50)"
          WITH FRAME REP-01 DOWN WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   END.
   FOR EACH T-GLDOCDET NO-LOCK
       ON ERROR UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR":
       CREATE GLDOCDET.
       BUFFER-COPY T-GLDOCDET
                TO   GLDOCDET.
   END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyLEDGER MAIN-FRAME 
PROCEDURE CopyLEDGER :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH LEDGER WHERE LEDGER.Fiscal_Year = GC_Fiscal NO-LOCK:
       ASSIGN REP-MSG1 = "Creating G/Ledger No:" + STRING(LEDGER.GL_No,"99-999-99.9")
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.
       ASSIGN LD_FCBal = (LEDGER.FC_Credit[14] - LEDGER.FC_Debit[14])
              LD_LCBal = (LEDGER.LC_Credit[14] - LEDGER.LC_Debit[14])
              LD_CCBal = (LEDGER.CC_Credit[14] - LEDGER.CC_Debit[14]).

       CREATE B-LEDGER.
       BUFFER-COPY   LEDGER
                TO B-LEDGER
            ASSIGN B-LEDGER.Fiscal_Year = LC_NextYear
                   B-LEDGER.LC_Debit    = 0
                   B-LEDGER.LC_Credit   = 0
                   B-LEDGER.FC_Debit    = 0
                   B-LEDGER.FC_Credit   = 0
                   B-LEDGER.CC_Debit    = 0
                   B-LEDGER.CC_Credit   = 0.
       IF INDEX(LC_CloseAcc, SUBSTR(LEDGER.GL_NO,1,1)) = 0 THEN DO:
          IF LEDGER.GL_NO = LC_PLAcc THEN DO:   /* Adjust P/L BBF */
             ASSIGN LD_LCBal = LD_LCBal + LD_LCPLBal
                    LD_FCBal = LD_FCBal + LD_FCPLBal
                    LD_CCBal = LD_CCBal + LD_CCPLBal.
          END.
          
          IF LD_LCBal < 0 THEN
             ASSIGN B-LEDGER.LC_Debit[13]  = - LD_LCBal
                    B-LEDGER.LC_Debit[14]  = - LD_LCBal.
          ELSE
             ASSIGN B-LEDGER.LC_Credit[13] =   LD_LCBal
                    B-LEDGER.LC_Credit[14] =   LD_LCBal.
          IF LD_FCBal < 0 THEN
             ASSIGN B-LEDGER.FC_Debit[13]  = - LD_FCBal
                    B-LEDGER.FC_Debit[14]  = - LD_FCBal.
          ELSE
             ASSIGN B-LEDGER.FC_Credit[13] =   LD_FCBal
                    B-LEDGER.FC_Credit[14] =   LD_FCBal.
          IF LD_CCBal < 0 THEN
             ASSIGN B-LEDGER.CC_Debit[13]  = - LD_CCBal
                    B-LEDGER.CC_Debit[14]  = - LD_CCBal.
          ELSE
             ASSIGN B-LEDGER.CC_Credit[13] =   LD_CCBal
                    B-LEDGER.CC_Credit[14] =   LD_CCBal.   
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyTPACCTF MAIN-FRAME 
PROCEDURE CopyTPACCTF :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* Create 3rd-Party Accounts */
   FOR EACH TPACCTF WHERE TPACCTF.Fiscal_Year = GC_Fiscal NO-LOCK:
       ASSIGN REP-MSG1 = "Creating 3rd-Party a/c:" + TRIM(STRING(TPACCTF.PIN,">>>>>>>9")) + 
                         "-" + TRIM(STRING(TPACCTF.PIN_Seq,"99"))
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.

       ASSIGN LD_FCBal = (TPACCTF.FC_Credit[14] - TPACCTF.FC_Debit[14])
              LD_LCBal = (TPACCTF.LC_Credit[14] - TPACCTF.LC_Debit[14])
              LD_CCBal = (TPACCTF.CC_Credit[14] - TPACCTF.CC_Debit[14]).

       CREATE B-TPACCTF.
       BUFFER-COPY   TPACCTF
                TO B-TPACCTF
            ASSIGN B-TPACCTF.Fiscal_Year = LC_NextYear
                   B-TPACCTF.LC_Debit    = 0
                   B-TPACCTF.LC_Credit   = 0
                   B-TPACCTF.FC_Debit    = 0
                   B-TPACCTF.FC_Credit   = 0
                   B-TPACCTF.CC_Debit    = 0
                   B-TPACCTF.CC_Credit   = 0.
       IF LD_LCBal < 0 THEN
          ASSIGN B-TPACCTF.LC_Debit[13]  = - LD_LCBal
                 B-TPACCTF.LC_Debit[14]  = - LD_LCBal.
       ELSE
          ASSIGN B-TPACCTF.LC_Credit[13] =   LD_LCBal
                 B-TPACCTF.LC_Credit[14] =   LD_LCBal.
       IF LD_FCBal < 0 THEN
          ASSIGN B-TPACCTF.FC_Debit[13]  = - LD_FCBal
                 B-TPACCTF.FC_Debit[14]  = - LD_FCBal.
       ELSE
          ASSIGN B-TPACCTF.FC_Credit[13] =   LD_FCBal
                 B-TPACCTF.FC_Credit[14] =   LD_FCBal.
       IF LD_CCBal < 0 THEN
          ASSIGN B-TPACCTF.CC_Debit[13]  = - LD_CCBal
                 B-TPACCTF.CC_Debit[14]  = - LD_CCBal.
       ELSE
          ASSIGN B-TPACCTF.CC_Credit[13] =   LD_CCBal
                 B-TPACCTF.CC_Credit[14] =   LD_CCBal.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateNextYear MAIN-FRAME 
PROCEDURE CreateNextYear :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LC_NextYear = STRING(INTEGER(GC_Fiscal) + 1, "9999").

DO WITH FRAME MAIN-FRAME:
   RUN UpdateSYSENV.
   RUN CopyTPACCTF.
   RUN CopyLedger.
  /* run insur\funds\newfdyear.p.*/
   ASSIGN GC_Fiscal = LC_NextYear.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LC_NYear LL_ReportOnly LD_EOMDate LC_Notes LC_UserID LC_Station 
          LD_Today 
      WITH FRAME MAIN-FRAME.
  ENABLE LL_ReportOnly LC_Notes Bn_Print Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateDocuments MAIN-FRAME 
PROCEDURE GenerateDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LL_Stopped = no
       LI_DocSeq  = 0
       LD_LCEYBal = 0
       LD_FCEYBal = 0
       LD_CCEYBal = 0
       LD_LCPLBal = 0
       LD_FCPLBal = 0
       LD_CCPLBal = 0.
       
FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                     AND GLDOCHDR.Station_No  = LI_Station 
                      NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR THEN DO:
   IF GLDOCHDR.Doc_Date > PD_EOMDate THEN DO:
      MESSAGE "You Cannot Generate From this Station" SKIP(1)
              "Last Document's Date is > Generation Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LI_DocNo = GLDOCHDR.Doc_No + 1.
END.
ELSE 
   LI_DocNo = 1.

ASSIGN LI_FirstDocNo = LI_DocNo.

RUN CleanTempTables.

DO WITH FRAME MAIN-FRAME:
   FOR EACH CHART  WHERE CHART.GL_Detail = yes
                     AND INDEX(LC_CloseAcc, SUBSTR(CHART.GL_NO,1,1)) > 0 NO-LOCK,
       EACH LEDGER WHERE LEDGER.Fiscal_Year = LC_Fiscal
                     AND LEDGER.GL_NO       = CHART.GL_NO NO-LOCK:

       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.

       ASSIGN REP-MSG1 = "G/L: " + STRING(CHART.GL_No,"99-999-99.9") + " " + CHART.GL_Desc
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.

       ASSIGN LD_FCBal = (LEDGER.FC_Credit[14] - LEDGER.FC_Debit[14])
              LD_LCBal = (LEDGER.LC_Credit[14] - LEDGER.LC_Debit[14])
              LD_CCBal = (LEDGER.CC_Credit[14] - LEDGER.CC_Debit[14]).

       IF LD_LCBal = 0 AND
          LD_FCBal = 0 AND
          LD_CCBal = 0 THEN NEXT.           /* No Balance */
       
       ASSIGN LD_LCEYBal = LD_LCEYBal + LD_LCBal
           /* LD_FCEYBal = LD_FCEYBal + LD_FCBal */
              LD_FCEYBal = LD_FCEYBal + 
                           (IF CHART.Cur_Code = "01" 
                               THEN LD_FCBal
                               ELSE LD_LCBal)
              LD_CCEYBal = LD_CCEYBal + LD_CCBal.
       
       CREATE T-GLDOCDET.
       ASSIGN LI_DocSeq = LI_DocSeq + 1
              T-GLDOCDET.Fiscal_Year = LC_Fiscal
              T-GLDOCDET.Station_No  = LI_Station
              T-GLDOCDET.Doc_No      = LI_DocNo
              T-GLDOCDET.Doc_Seq     = LI_DocSeq
              T-GLDOCDET.GL_No       = CHART.GL_No
              T-GLDOCDET.PIN         = 0
              T-GLDOCDET.PIN_Seq     = 0
              T-GLDOCDET.Third_Party = no
              T-GLDOCDET.Doc_Date    = LD_OPDate
              T-GLDOCDET.Org_Cur     = CHART.Cur_Code
              T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_FCBal)
              T-GLDOCDET.Cur_Code    = CHART.Cur_Code
              T-GLDOCDET.FC_Amount   = - LD_FCBal
              T-GLDOCDET.LC_Amount   = - LD_LCBal
              T-GLDOCDET.CC_Amount   = - LD_CCBal
              T-GLDOCDET.Doc_Libelle = LC_DocDesc.
       IF T-GLDOCDET.LC_Amount < 0 THEN 
          ASSIGN LD_TotDBLC = LD_TotDBLC - T-GLDOCDET.LC_Amount.
       ELSE
          ASSIGN LD_TotCRLC = LD_TotCRLC + T-GLDOCDET.LC_Amount.
       IF LI_DocSeq = 97 THEN DO:
          RUN CloseDocument.
          ASSIGN LD_TotDBLC = 0
                 LD_TotCRLC = 0.
       END.
   END.
   ASSIGN REP-MSG1 = (IF LL_Stopped THEN "Process was Stopped by User."
                                     ELSE "Process Normally Terminated.")
          REP-MSG2:VISIBLE = no.
   DISPLAY REP-MSG1
      WITH FRAME MAIN-FRAME.
   IF LL_Stopped THEN RETURN "ERROR".
   RUN CloseDocument.
   IF LL_ClosingPrvYear THEN DO:
      RUN ClosePrvYear.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PostDocuments MAIN-FRAME 
PROCEDURE PostDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Error            AS LOG      NO-UNDO.
DEF VAR LL_PostingStarted   AS LOG      NO-UNDO.
DEF VAR GLDOCHDR-REC        AS RECID    NO-UNDO.
DEF VAR LI_PostedDocNo      AS INT      NO-UNDO.

OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) APPEND PAGED PAGE-SIZE {&PAGE_LENGTH}.
PAGE STREAM R-STREAM.
DISPLAY STREAM R-STREAM
        "POSTING END YEAR CLOSING GENERATED DOCUMENTS"   AT 45
        "--------------------------------------------"   AT 45 SKIP(1)
   WITH FRAME REP-HDR WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.

MAIN-LOOP:
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Error = no
          LL_PostingStarted = no.
   DISPLAY STREAM R-STREAM
           "1- CREATING DOCUMENTS STARTED." AT 5 SKIP(1)
      WITH FRAME REP-00 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   RUN CopyDocuments.
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           "   CREATING DOCUMENTS - DONE." AT 5 SKIP(1)
           "2- POSTING GENERATED DOCUMENTS - STARTED" AT 5
      WITH FRAME REP-02 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   ASSIGN LL_PostingStarted = yes.

   FOR EACH GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                       AND GLDOCHDR.Station_No  = LI_Station
                       AND GLDOCHDR.Doc_No     >= LI_FirstDocNo
                       AND GLDOCHDR.Doc_No     <= LI_LastDocNo NO-LOCK:
       ASSIGN LC_Work = "   Doc# " + LC_Fiscal + "/" + GC_Station + "-" + 
                                     STRING(GLDOCHDR.Doc_No,"9999999")
              LI_PostedDocNo = GLDOCHDR.Doc_No
              GLDOCHDR-REC   = RECID(GLDOCHDR).
       RUN acc\gl\Doc-Post.p (GLDOCHDR-REC).
       IF RETURN-VALUE <> "" THEN DO:
          ASSIGN LL_Error = yes
                 LC_Work  = LC_Work + " - NOT POSTED *** ERROR ***".
          RUN SysLog IN DQ-LIB1 ("*** CLOSING YEAR - ERROR While Posting Doc# " +
                                 LC_Fiscal + "/" + GC_Station + "-" +
                                 STRING(GLDOCHDR.Doc_No, "9999999") + " ***").
          RUN DBSysLog IN DQ-LIB1 ("Acc","EndYear",82,"*** CLOSING YEAR - ERROR While Posting Doc# " +
                                 LC_Fiscal + "/" + GC_Station + "-" +
                                 STRING(GLDOCHDR.Doc_No, "9999999") + " ***").
       END.
       ELSE DO:
          ASSIGN LC_Work  = LC_Work + " - POSTED.".
          RUN acc\gl\UpAccBBF.p (GLDOCHDR-REC).
          IF RETURN-VALUE <> "" THEN DO:
             ASSIGN LL_Error = yes
                    LC_Work  = LC_Work + " - NOT POSTED *** ERROR ***".
             RUN SysLog IN DQ-LIB1 ("*** CLOSING YEAR - ERROR While Adjusting BBF of Doc# " +
                                    LC_Fiscal + "/" + GC_Station + "-" +
                                    STRING(GLDOCHDR.Doc_No, "9999999") + " ***").
             RUN DBSysLog IN DQ-LIB1 ("Acc", "EndYear",82, "*** CLOSING YEAR - ERROR While Adjusting BBF of Doc# " +
                                    LC_Fiscal + "/" + GC_Station + "-" +
                                    STRING(GLDOCHDR.Doc_No, "9999999") + " ***").
          END.
       END.
       DISPLAY STREAM R-STREAM
               LC_Work  AT 5  FORMAT "X(50)"
          WITH FRAME REP-05 DOWN WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   END.
END.

IF LL_Error THEN DO:
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           "   POSTING DOCUMENTS - DONE, WITH ERROR(s)." AT 5 SKIP(1)
      WITH FRAME REP-06 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   OUTPUT STREAM R-STREAM CLOSE.
   MESSAGE "At Least One Error Occured During Posting!" SKIP
           "Not All Documents were Posted!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RUN SysLog IN DQ-LIB1 ("*** CLOSING END YEAR GENERATION DONE WITH ERROR(s) ***").
   RUN DBSysLog IN DQ-LIB1 ("Acc", "EndYear", 82, "*** CLOSING END YEAR GENERATION DONE WITH ERROR(s) ***").
   RETURN "ERROR".   
END.
ELSE DO:
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           "   POSTING DOCUMENTS - SUCCESSFULLY DONE." AT 5 SKIP(1)
      WITH FRAME REP-07 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN SysLog IN DQ-LIB1 ("END YEAR CLOSING GENERATION SUCCESSFULLY DONE.").
   RUN DBSysLog IN DQ-LIB1 ("Acc", "EndYear", 81, "END YEAR CLOSING GENERATION SUCCESSFULLY DONE.").
   RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
DEF VAR i           AS INT  NO-UNDO.                /* DO NOT CHANGE THIS LINE */
DEF VAR LC_STATUS   AS CHAR NO-UNDO.                /* DO NOT CHANGE THIS LINE */

DEF VAR LC_DESC     AS CHAR FORMAT "X(45)"     NO-UNDO. 
DEF VAR LC_Stno     AS CHAR FORMAT "X(45)"     NO-UNDO.          
DEF VAR LC_CODE     AS CHAR FORMAT "X(13)"     NO-UNDO. 
DEF VAR LC_DOCNO    AS CHAR FORMAT "X(13)"     NO-UNDO. 
DEF VAR LC_CURR     AS CHAR FORMAT "X(5)"      NO-UNDO. 
DEF VAR LC_DB       AS CHAR FORMAT "X(20)"     NO-UNDO.
DEF VAR LC_CDT      AS CHAR FORMAT "X(20)"     NO-UNDO.
DEF VAR LD_DailyDB  AS DEC                     NO-UNDO.
DEF VAR LD_DailyCR  AS DEC                     NO-UNDO.
DEF VAR LD_DailyCC  AS DEC                     NO-UNDO.
DEF VAR LI_OLD_NO   AS INT                     NO-UNDO.
DEF VAR LI_FromStno AS INT                     NO-UNDO.
DEF VAR LI_ToStno   AS INT                     NO-UNDO.
DEF VAR LL_NewPage  AS LOG                     NO-UNDO.

FIND LEDGER WHERE LEDGER.Fiscal_Year = GC_Fiscal
              AND LEDGER.GL_NO       = LC_PLAcc NO-LOCK NO-ERROR.
ASSIGN LD_FCPLCBal = (LEDGER.FC_Credit[14] - LEDGER.FC_Debit[14])
       LD_LCPLCBal = (LEDGER.LC_Credit[14] - LEDGER.LC_Debit[14])
       LD_CCPLCBal = (LEDGER.CC_Credit[14] - LEDGER.CC_Debit[14]).

/* TEMPLATE CODE ***********************/
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started = yes
       LL_Stopped = no
       LL_NewPage = yes.
/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "Date:"                      TO 186
          LC_RepDate                   TO 198   FORMAT "X(10)"     SKIP(1)
        "CLOSING EXPENSES / INCOME ACCOUNTS AT END YEAR:" AT 38
          LC_Fiscal                             FORMAT "X(4)"
          "Page:"                      TO 186
          STRING(PAGE-NUMBER(R-STREAM),">>,>>9") TO 198 FORMAT "X(6)" SKIP(1)
        LC_RepOnly                     AT 65    FORMAT "X(50)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "" SKIP(1)
        "    Totals:"    TO 156
        LD_DailyDB       AT 158 FORMAT ">>>,>>>,>>>,>>9.99<"
        LD_DailyCR       AT 179 FORMAT ">>>,>>>,>>>,>>9.99<"
        LD_DailyCC              FORMAT ">>>,>>>,>>>,>>9.99< DR"
   WITH FRAME REP-DAILY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* REPORT LOGIC STARTS HERE ********************************** */
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_OLD_NO  = 0
          LD_DailyDB = 0
          LD_DailyCR = 0
          LD_DailyCC = 0.
          
   FOR EACH T-GLDOCDET NO-LOCK:
       
       /* TEMPLATE CODE ***********************/
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       ASSIGN REP-MSG1 = "Date: " + STRING(T-GLDOCDET.Doc_Date, "99/99/9999") + "  - Document: " +
                         T-GLDOCDET.Fiscal_Year + "/" + STRING(T-GLDOCDET.Station_No,"9999") + 
                         "-" + TRIM(STRING(T-GLDOCDET.Doc_No,">>>>>>>9"))
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) +
                         ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.
       /* END OF TEMPLATE CODE ****************/
 
       ASSIGN LC_DOCNO = STRING(T-GLDOCDET.Station_No,"9999") + "-" + 
                         STRING(T-GLDOCDET.Doc_No,"9999999").
       
       FIND FIRST CURRENCY WHERE CURRENCY.Cur_Code = T-GLDOCDET.Cur_Code NO-LOCK NO-ERROR.
       IF AVAILABLE CURRENCY THEN 
          LC_CURR = CURRENCY.Cur_Short.
       
       IF NOT T-GLDOCDET.Third_Party THEN DO:    
          LC_CODE = FILL(" ", 2) + STRING(T-GLDOCDET.GL_No,"99.999.99.9").   
          FIND FIRST CHART WHERE CHART.GL_No = T-GLDOCDET.GL_No NO-LOCK NO-ERROR.
          IF AVAILABLE CHART THEN                     
             LC_DESC = CHART.GL_Desc.
       END.
       ELSE DO:
          ASSIGN LC_CODE = "C " + STRING(T-GLDOCDET.PIN,"99999999") + "-" + STRING(T-GLDOCDET.PIN_Seq,"99").
          FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN     = T-GLDOCDET.PIN AND 
                                    ACCOUNTS.PIN_Seq = T-GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
          IF AVAILABLE ACCOUNTS THEN 
          LC_DESC = ACCOUNTS.Acc_Name.  
       END.                              
       IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
          PAGE STREAM R-STREAM.
          LL_NewPage = yes.
       END.
       ELSE DO:
          LL_NewPage = (LD_DailyDB = 0 AND LD_DailyCR = 0).
          IF LI_OLD_NO <> T-GLDOCDET.Doc_No THEN DO:
             DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.
          END.
       END.

       IF T-GLDOCDET.LC_Amount < 0 THEN DO:
          ASSIGN LC_DB = STRING(ABSOLUTE(T-GLDOCDET.LC_Amount),">>>,>>>,>>>,>>9.99<")
                 LC_CDT = FILL(" ",20)
                 LD_DailyDB = LD_DailyDB - T-GLDOCDET.LC_Amount.
       END.   
       ELSE DO:    
          ASSIGN LC_CDT = STRING(ABSOLUTE(T-GLDOCDET.LC_Amount),">>>,>>>,>>>,>>9.99<")
                 LC_DB  = FILL(" ",20)
                 LD_DailyCR = LD_DailyCR + T-GLDOCDET.LC_Amount.
       END.          
       LD_DailyCC = LD_DailyCC + T-GLDOCDET.CC_Amount.
       DISPLAY STREAM R-STREAM
               T-GLDOCDET.Doc_Date     FORMAT "99/99/9999" LABEL "Date"
                                       WHEN LL_NewPage
               LC_DOCNO              FORMAT "X(13)" COLUMN-LABEL "Document no"
                                       WHEN (LI_OLD_NO <> T-GLDOCDET.Doc_No OR
                                            LL_NewPage)
               LC_CODE               FORMAT "X(13)" COLUMN-LABEL "  Accounts "
               LC_DESC               FORMAT "X(45)" COLUMN-LABEL "Account  Description"
               T-GLDOCDET.Doc_Libelle  FORMAT "X(45)" COLUMN-LABEL "L  i  b  e  l  l  e"
               LC_CURR               FORMAT "X(5)"  COLUMN-LABEL "C/Y"
               T-GLDOCDET.FC_Amount    FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                                    COLUMN-LABEL "Foreign C/Y Amount"
               LC_DB                 FORMAT "X(20)" COLUMN-LABEL "       D  E  B  I  T"
               LC_CDT                FORMAT "X(20)" COLUMN-LABEL "    C  R  E  D  I  T"
               T-GLDOCDET.CC_Amount    FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                                    COLUMN-LABEL "Control C/Y Amount"

          WITH FRAME REPORT-1 DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.    /* DO NOT CHANGE */
       ASSIGN LI_OLD_NO = T-GLDOCDET.Doc_No.

   END. /* FOR EACH... */

END.
/*** END OF REPORT MAIN-LOGIC ********************************************/
IF NOT LL_Stopped THEN DO:
   DISPLAY STREAM R-STREAM 
           LD_DailyDB
           LD_DailyCR 
           LD_DailyCC SKIP(1)
      WITH FRAME REP-DAILY.
   IF LL_ReportOnly AND
      LL_ClosingPrvYear THEN DO:
      DISPLAY STREAM R-STREAM 
              "" SKIP(1)
              "*** ATTENTION: NO DOCUMENT WAS GENERATED - THIS IS A REPORT ONLY ***" AT 6 SKIP(1)
         WITH FRAME REP-REPONLY WIDTH {&PAGE_WIDTH}
                 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM 1 WITH FRAME REP-REPONLY.
   END.
   IF NOT LL_ClosingPrvYear THEN DO:
      DISPLAY STREAM R-STREAM 
              "" SKIP(1)
              "*** ATTENTION: NO DOCUMENT WILL BE GENERATED - THIS IS A REPORT ONLY ***" AT 6 SKIP(1)
              "BUT THE SYSTEM WILL ADJUST THE P/L ACCOUNT BBF AS FOLLOWING:" AT 6 SKIP(1)
              "  L/C Balance = "    AT 6
                 LD_LCPLCBal FORMAT "+>>>,>>>,>>>,>>9.99<" 
                 LD_LCPLBal  FORMAT "+>>>,>>>,>>>,>>9.99<" 
                 "=" 
                 (LD_LCPLCBal + LD_LCPLBal) FORMAT "+>>>,>>>,>>>,>>9.99<" SKIP
              "  F/C Balance = "    AT 6
                 LD_FCPLCBal FORMAT "+>>>,>>>,>>>,>>9.99<" 
                 LD_FCPLBal  FORMAT "+>>>,>>>,>>>,>>9.99<"
                 "=" 
                 (LD_FCPLCBal + LD_FCPLBal) FORMAT "+>>>,>>>,>>>,>>9.99<" SKIP
              "  C/C Balance = "    AT 6
                 LD_CCPLCBal FORMAT "+>>>,>>>,>>>,>>9.99<" 
                 LD_CCPLBal  FORMAT "+>>>,>>>,>>>,>>9.99<"
                 "=" 
                 (LD_CCPLCBal + LD_CCPLBal) FORMAT "+>>>,>>>,>>>,>>9.99<" SKIP
         WITH FRAME REP-PRVYEAR WIDTH {&PAGE_WIDTH}
                 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM 1 WITH FRAME REP-PRVYEAR.
   END.
END.
ELSE DO:
   DISPLAY STREAM R-STREAM 
           "*** REPORT CANCELLED BY USER ***"
      WITH FRAME REP-STOPPED WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   DOWN STREAM R-STREAM 1 WITH FRAME REP-STOPPED.
END.

/* CLOSE PRINTER FILE */
OUTPUT STREAM R-STREAM CLOSE.
ASSIGN LL_Started = no
       REP-MSG1 = (IF LL_Stopped THEN "Process was Stopped by User."
                                 ELSE "Process Normally Terminated.")
       REP-MSG2:VISIBLE = no.
DISPLAY REP-MSG1
   WITH FRAME MAIN-FRAME.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateSYSENV MAIN-FRAME 
PROCEDURE UpdateSYSENV :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* Update System Status */
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo EXCLUSIVE-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   ASSIGN SYSENV.PrvYr_Periods    = SYSENV.Current_Periods
          SYSENV.Current_Periods  = ""
          SYSENV.Fiscal_Year      = INTEGER(LC_NextYear)
          SYSENV.Prev_Year_Closed = no.
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
   Purpose: 
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_DocSource = "YE"
          LC_DocDesc   = "Closing End Year " + PC_Fiscal + " on " + 
                         STRING(TODAY,"99/99/9999")
          LC_RepOnly = "[" + STRING(LL_ReportOnly,"X/") + "] Report Only".
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

