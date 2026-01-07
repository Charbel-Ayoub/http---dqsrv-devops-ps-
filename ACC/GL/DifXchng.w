&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\gl\DifXchng.w
 Description: Adjust Foreign C/Y 0 Balance Accounts to Central Bank Rates
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
&IF DEFINED(UIB_is_Running) NE 0 &THEN
 {incl\UIBisRun.i}
&ENDIF

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE GL-ENDMONTH      "_GL-END-MONTH"
&SCOPED-DEFINE GL-NEGDIF        "DIFF-EXCHANGE-NEG"
&SCOPED-DEFINE GL-POSDIF        "DIFF-EXCHANGE-POS"

DEF VAR PD_EOMDate                  AS Date NO-UNDO.

&SCOPED-DEFINE REP_NAME     "AD0BACC"
&SCOPED-DEFINE REP_DESC     "Adjusting Foreign C/Y 0 Balance A/c"
&SCOPED-DEFINE REP_TABLE    CHART
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   240
&SCOPED-DEFINE PAGE_LENGTH  50
&SCOPED-DEFINE HEADER_SIZE  9
&SCOPED-DEFINE PATH_NAME    "acc\gl\"
&SCOPED-DEFINE PROG_NAME    ""
&SCOPED-DEFINE REP_TEMP     "AD0BACC.PRN"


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
DEFINE VARIABLE iLoop   AS INTEGER     NO-UNDO.
DEFINE VARIABLE iDOEMth AS INTEGER     NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename     AS CHAR     NO-UNDO.
DEF VAR LD_CCRate       AS DEC      NO-UNDO.
DEF VAR LC_NegDifGL     AS CHAR     NO-UNDO.
DEF VAR LC_PosDifGL     AS CHAR     NO-UNDO.
DEF VAR LI_DocNo        AS INT      NO-UNDO.
DEF VAR LI_DocSeq       AS INT      NO-UNDO.
DEF VAR LD_PosDif       AS DEC      NO-UNDO.
DEF VAR LD_NegDif       AS DEC      NO-UNDO.
DEF VAR LD_FCBal        AS DEC      NO-UNDO.
DEF VAR LD_LCBal        AS DEC      NO-UNDO.
DEF VAR LD_AccAmt       AS DEC      NO-UNDO.
DEF VAR LD_CCAmt        AS DEC      NO-UNDO.
DEF VAR LD_CCNegDif     AS DEC      NO-UNDO.
DEF VAR LD_CCPosDif     AS DEC      NO-UNDO.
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
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR SEMA-RECID      AS RECID    NO-UNDO.
DEF VAR PD_BOMDate      AS DATE     NO-UNDO.
DEF VAR LI_EOMStNo      AS INT      NO-UNDO.
DEF VAR LC_AdjRep       AS CHAR     NO-UNDO.
DEF VAR LC_FilesLoc     AS CHAR     NO-UNDO.
DEF VAR LL_DoReportOnly AS LOG      NO-UNDO.
DEF VAR LL_LogEvent     AS LOG      NO-UNDO.
DEF VAR LL_Develop      AS LOG  NO-UNDO.

/* END VARIABLES.           *****************************************/

DEF TEMP-TABLE T-GLDOCHDR  NO-UNDO LIKE GLDOCHDR.
DEF TEMP-TABLE T-GLDOCDET  NO-UNDO LIKE GLDOCDET.

DEF TEMP-TABLE T-UNPAID NO-UNDO
    field ReferCode     like UNPAID.ReferCode
    field SerialNo      like UNPAID.SerialNo
    field RefProduct    AS   CHAR 
    field Policy_No     like UNPAID.Policy_No
    field CFDate        like CFLOWTRN.CFDate
    field CFYear        like CFLOWTRN.CFYear 
    field CFDocNo       like CFLOWTRN.CFDocNo
    field TotalLC       like UNPAID.TotalLC 
    field PaidLC        like UNPAID.PaidLC
    field DiscountLC    like UNPAID.AddDiscountLC
    index T-UNPAID      is   primary ReferCode SerialNo
    index by-RefProd         RefProduct.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Choice LL_ReportOnly LC_Help Bn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_EOMDate LC_Choice LL_ReportOnly LC_Help ~
LC_UserID LC_Station LD_Today LC_Title 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_Choice LL_ReportOnly 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "&Start":L 
     SIZE 14 BY 1.24.

DEFINE BUTTON Bn_ViewAccDoc 
     LABEL "View Generated Accounting Documents" 
     SIZE 42.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ViewAdj 
     LABEL "View Settlements Adjustment Report" 
     SIZE 42.4 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_Help AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 86.6 BY 6.05 TOOLTIP "Process description"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " X(256)":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 7 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Title AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 85.2 BY 1.05
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT " X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 26.6 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_EOMDate AS DATE FORMAT "99/99/9999":U 
     LABEL "at" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 81.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 81.6 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Choice AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Zero Foreign Currency Balance Accounts Only", "1",
"All Foreign C/Y Accounts To Central Bank Rates", "2"
     SIZE 69.6 BY 2.33 TOOLTIP "Select What to do"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 103.4 BY 1.24
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 103.4 BY 14.19.

DEFINE VARIABLE LL_ReportOnly AS LOGICAL INITIAL yes 
     LABEL "Generate Report Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 33.6 BY .95 TOOLTIP "Activate to Print Report w/o A/c Generation"
     FGCOLOR 1 FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LD_EOMDate AT ROW 2.91 COL 87.8 COLON-ALIGNED
     LC_Choice AT ROW 5.76 COL 10 NO-LABEL
     LL_ReportOnly AT ROW 8.48 COL 10
     REP-MSG1 AT ROW 9.62 COL 20 COLON-ALIGNED
     REP-MSG2 AT ROW 10.91 COL 20 COLON-ALIGNED
     LC_Help AT ROW 12.1 COL 2.4 NO-LABEL
     Bn_Print AT ROW 15.48 COL 90 HELP
          "Start Processing"
     Btn_Cancel AT ROW 16.86 COL 90
     Bn_ViewAdj AT ROW 18.38 COL 2.4
     Bn_ViewAccDoc AT ROW 18.38 COL 46.6
     LC_UserID AT ROW 1.43 COL 8 COLON-ALIGNED
     LC_Station AT ROW 1.43 COL 46.4 COLON-ALIGNED
     LD_Today AT ROW 1.43 COL 87.8 COLON-ALIGNED
     LC_Title AT ROW 4.14 COL 14.2 NO-LABEL
     " Adjust" VIEW-AS TEXT
          SIZE 7.6 BY .71 AT ROW 5.19 COL 2.8
          FONT 4
     "End of Month Foreign Currency Accounts Adjustment" VIEW-AS TEXT
          SIZE 71.6 BY 1 AT ROW 2.91 COL 14.2
          FONT 23
     RECT-1 AT ROW 1.14 COL 1.6
     RECT-2 AT ROW 5.57 COL 1.6
     SPACE(0.59) SKIP(0.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "End of Month Foreign Currency Accounts Adjustment":L.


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

/* SETTINGS FOR BUTTON Bn_ViewAccDoc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_ViewAdj IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_Choice IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       LC_Help:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Title IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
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
ON END-ERROR OF FRAME MAIN-FRAME /* End of Month Foreign Currency Accounts Adjustment */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Start */
DO:
   ASSIGN {&LIST-2}
          REP-MSG2 = "".
   IF NOT LL_ReportOnly THEN DO:
      LL_Work = no.
      MESSAGE "You are about to Generate Accounting Movements" SKIP(1)
              "You have the option to Generate a Report Only," SKIP
              "  in order to Control before A/c Generation." SKIP(1)
              "           Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   RUN ValidateData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} Bn_Print
      WITH FRAME MAIN-FRAME.
   RUN GenerateDocuments.
   IF RETURN-VALUE <> "" THEN DO:
      ENABLE {&LIST-2} Bn_Print
        WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   RUN ControlDocument.
   IF RETURN-VALUE <> "" THEN DO:
      LL_ReportOnly = yes. /* Force Report Only in Order Not to Post */
   END.
   RUN ReportLogic.
   ASSIGN Bn_ViewAccDoc:SENSITIVE = yes 
          Bn_ViewAdj:SENSITIVE = yes.
   IF LL_ReportOnly THEN DO:
      ENABLE {&LIST-2} Bn_Print
        WITH FRAME MAIN-FRAME.
      RUN SysLog IN DQ-LIB1 ("DIFFERENCE ON EXCHANGE REPORT ONLY GENERATED.").
      APPLY "ENTRY" TO LL_ReportOnly.
   END.
   ELSE DO:
      RUN CommitTransaction.
      IF RETURN-VALUE <> "" THEN RETURN.
      RUN UpdateSemaphore.
      ASSIGN Btn_Cancel:LABEL = "Done"
             REP-MSG1 = "Updating Zero FC Premiums..."
             REP-MSG2 = "".
      DISPLAY REP-MSG1 REP-MSG2
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ViewAccDoc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ViewAccDoc MAIN-FRAME
ON CHOOSE OF Bn_ViewAccDoc IN FRAME MAIN-FRAME /* View Generated Accounting Documents */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFilD.w (LC_RepName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ViewAdj
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ViewAdj MAIN-FRAME
ON CHOOSE OF Bn_ViewAdj IN FRAME MAIN-FRAME /* View Settlements Adjustment Report */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFilD.w (LC_AdjRep).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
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


&Scoped-define SELF-NAME LC_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Choice MAIN-FRAME
ON VALUE-CHANGED OF LC_Choice IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Choice.
   IF LC_Choice = "1" THEN DO:
      LC_Help = "This process will perform the Followings:" + CRLF + CRLF +
                "1 - Adjust ALL ZERO Balance Foreign Currency Accounts".
   END.
   ELSE DO:
      LC_Help = "This process will perform the Following:" + CRLF + CRLF +
                "1 - Adjust ALL Foreign Currency A/c Balances based on Declared Central Bank Rates".
   END.
   ASSIGN LC_Help = LC_Help + CRLF + CRLF +
                    "2 - Realize ALL Difference of Exchange on Settlements that were Totally SETTLED Amounts during the Month.".
   DISPLAY LC_Help
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ReportOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ReportOnly MAIN-FRAME
ON VALUE-CHANGED OF LL_ReportOnly IN FRAME MAIN-FRAME /* Generate Report Only */
DO:
   IF LL_DoReportOnly THEN DO:
      {incl\NoChgTB.i}
   END.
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
   RUN lib\CanDoIt.p  ("DifXchng", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Program!"
         VIEW-AS ALERT-BOX WARNING.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   LL_DoReportOnly = no.
   RUN GetCurrentMonth.
   /* ASSIGN PD_EOMDate = DATE(8,31,1999)
          PD_BOMDate = DATE(8,01,1999). */
   
   IF NOT LL_DoReportOnly THEN DO:
      /* Check End of Months Semaphores */
      RUN acc\SemaPred.p ("_EOM-SEMAPHORES", "ADJTPFCA", PD_EOMDate, OUTPUT LL_Work).
      IF NOT LL_Work AND 
         NOT GL_Develop THEN RETURN NO-APPLY.
   END.
   
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   ASSIGN LI_CCur = INTEGER(SYSENV.Budget_Cur)
          CRLF    = chr(13) + chr(10).

   /*adj by e.bitar on 26/03/2004 to allow getting Eom Cyrates*/
   ASSIGN LL_Develop = GL_Develop
          GL_Develop = yes.
   FOR EACH CURRENCY NO-LOCK:
       ASSIGN LI_Work             = INTEGER(CURRENCY.Cur_Code)
              LI_RoundTo[LI_Work] = CURRENCY.Nbr_Dec.
       RUN lib\GetCYRat.p (PD_EOMDate, CURRENCY.Cur_Code, OUTPUT LD_CYRates[LI_Work]).
   END.
   GL_Develop = LL_Develop.
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
    IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
   ASSIGN LC_UserDir  = GC_Dir 
          LC_FilesLoc = (IF LL_DoReportOnly 
                            THEN LC_UserDir 
                            ELSE LC_FilesLoc +  "\acc\eom\")
          LD_CCRate   = LD_CYRates[LI_CCur]
          LI_User     = GI_UserNo
          LC_UserID   = GC_UserID
          LD_Today    = TODAY
          LC_Station  = GC_Station
          LC_Work     = STRING(YEAR(PD_EOMDate),"9999") + STRING(MONTH(PD_EOMDate),"99")
          LC_RepName  = LC_FilesLoc + "ADJ" + LC_Work + ".Prn"
          LC_AdjRep   = LC_FilesLoc + "STL" + LC_Work + ".Prn"
          LC_RepDate  = STRING(TODAY, "99/99/9999")
          LC_RepTime  = STRING(TIME, "HH:MM")
          LC_Fill     = FILL("-", 130)
          LD_EOMDate  = PD_EOMDate
          iDOEMth     = MONTH(PD_EOMDate)
          LL_Started = no.
   RUN lib\GetParam.p ("_SYSTEM.INI", "_EOM-STATION", OUTPUT LC_Work).
    IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   ASSIGN LI_EOMStNo = INTEGER(LC_Work).
   RUN lib\GetGLAcc.p ({&GL-ENDMONTH}, {&GL-NEGDIF}, LC_Work, OUTPUT LC_NegDifGL).
    IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN lib\GetGLAcc.p ({&GL-ENDMONTH}, {&GL-POSDIF}, LC_Work, OUTPUT LC_PosDifGL).
    IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.

   RUN enable_UI.

   IF MONTH(PD_EOMDate) = 12 THEN DO:
       ASSIGN LC_Choice = "2"
              LC_Choice:SCREEN-VALUE = "2"
              LC_Choice:SENSITIVE    = FALSE.
   END.

   APPLY "VALUE-CHANGED" TO LC_Choice.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustLedgers MAIN-FRAME 
PROCEDURE AdjustLedgers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_EOMBal           AS DEC      NO-UNDO.
DEF VAR LC_DetLibelle       AS CHAR     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH CHART WHERE CHART.GL_3rdParty = no
                    AND CHART.Cur_Code > "01" NO-LOCK,
       EACH LEDGER  WHERE LEDGER.Fiscal_Year = GC_Fiscal
                      AND LEDGER.GL_NO       = CHART.GL_NO NO-LOCK:

       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.

       ASSIGN REP-MSG1 = "G/L: " + STRING(CHART.GL_No,"99-999-99.9") + " " + CHART.GL_Desc 
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) +
                         ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.
       
       RUN GetAcBal((BUFFER LEDGER:HANDLE), "LC", OUTPUT LD_FCBal, OUTPUT LD_LCBal).
       IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
       /*
       ASSIGN LD_FCBal = (LEDGER.FC_Credit[14] - LEDGER.FC_Debit[14])
              LD_LCBal = (LEDGER.LC_Credit[14] - LEDGER.LC_Debit[14]).
       */
       IF LC_Choice = "1" THEN DO:      /* Zro Balances Only */
          IF LD_FCBal <> 0 THEN NEXT.
          ASSIGN LC_DetLibelle = "Adjusting Zero Foreign C/Y Balance.".
       END.
       ELSE DO:
          ASSIGN LI_Work   = INTEGER(CHART.Cur_Code)
                 LD_EOMBal = ROUND(LD_FCBal * LD_CYRates[LI_Work], LI_RoundTo[LI_Work])
                 LD_LCBal  = LD_LCBal - LD_EOMBal
                 LC_DetLibelle = "Adj.Bal. at CB.Rate " + TRIM(STRING(LD_CYRates[LI_Work], ">>>,>>9.99<<")).
       END.

       IF LD_LCBal = 0 THEN NEXT.           /* No Adjustment is Necessary */
       
       IF LD_LCBal > 0 THEN DO:   /* DEBIT         CREDIT          FC Amt  LC Amt
                                     POS.FIF/XCHG  A/C             0       LD_LCBal */
          ASSIGN LD_PosDif = LD_PosDif + LD_LCBal
                 LD_AccAmt = - LD_LCBal.
       END.
       ELSE DO:                   /* DEBIT         CREDIT          FC Amt  LC Amt
                                     A/C           NEG.FIF/XCHG    0       LD_LCBal */
          ASSIGN LD_NegDif = LD_NegDif + LD_LCBal
                 LD_AccAmt = - LD_LCBal.
       END.
       
       CREATE T-GLDOCDET.
       ASSIGN LI_DocSeq = LI_DocSeq + 1
              LD_CCAmt  = (IF INTEGER(CHART.Cur_Code) = LI_CCur
                              THEN 0
                              ELSE Round(LD_AccAmt / LD_CCRate, LI_RoundTo[LI_CCur]))
              T-GLDOCDET.Fiscal_Year = LC_Fiscal
              T-GLDOCDET.Station_No  = LI_EOMStNo   /* LI_Station */
              T-GLDOCDET.Doc_No      = LI_DocNo
              T-GLDOCDET.Doc_Seq     = LI_DocSeq
              T-GLDOCDET.FC_Amount   = 0
              T-GLDOCDET.GL_No       = CHART.GL_No
              T-GLDOCDET.LC_Amount   = LD_AccAmt
              T-GLDOCDET.Org_Cur     = "01"
              T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_AccAmt)
              T-GLDOCDET.PIN         = 0
              T-GLDOCDET.PIN_Seq     = 0
              T-GLDOCDET.Third_Party = no
              T-GLDOCDET.Doc_Date    = PD_EOMDate
              T-GLDOCDET.Cur_Code    = CHART.Cur_Code
              T-GLDOCDET.Doc_Libelle = LC_DetLibelle
              T-GLDOCDET.CC_Amount   = LD_CCAmt.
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
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustTPA MAIN-FRAME 
PROCEDURE AdjustTPA :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_EOMBal           AS DEC      NO-UNDO.
DEF VAR LC_DetLibelle       AS CHAR     NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FOR EACH CHART WHERE CHART.GL_3rdParty = yes
                    AND CHART.Cur_Code > "01" NO-LOCK,
       EACH ACCOUNTS WHERE ACCOUNTS.GL_NO = CHART.GL_NO NO-LOCK,
       EACH TPACCTF  WHERE TPACCTF.Fiscal_Year = GC_Fiscal
                       AND TPACCTF.PIN         = ACCOUNTS.PIN
                       AND TPACCTF.PIN_Seq     = ACCOUNTS.PIN_Seq NO-LOCK:

       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.

       ASSIGN REP-MSG1 = "G/L: " + STRING(CHART.GL_No,"99-999-99.9") + " " + CHART.GL_Desc + 
                         " - A/c: " + TRIM(STRING(ACCOUNTS.PIN,">>>>>>>9")) + "-" + STRING(ACCOUNTS.PIN_Seq,"99")
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) +
                         ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.
       
       RUN GetAcBal((BUFFER TPACCTF:HANDLE), "LC", OUTPUT LD_FCBal, OUTPUT LD_LCBal).
       IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
       /*
       ASSIGN LD_FCBal = (TPACCTF.FC_Credit[14] - TPACCTF.FC_Debit[14])
              LD_LCBal = (TPACCTF.LC_Credit[14] - TPACCTF.LC_Debit[14]).
       */              
       IF LC_Choice = "1" THEN DO:      /* Zro Balances Only */
          IF LD_FCBal <> 0 THEN NEXT.
          ASSIGN LC_DetLibelle = "Adjusting Zero Foreign C/Y Balance.".
       END.
       ELSE DO:
          ASSIGN LI_Work   = INTEGER(ACCOUNTS.Cur_Code)
                 LD_EOMBal = ROUND(LD_FCBal * LD_CYRates[LI_Work], LI_RoundTo[LI_Work])
                 LD_LCBal  = LD_LCBal - LD_EOMBal
                 LC_DetLibelle = "Adj.Bal. at CB.Rate " + TRIM(STRING(LD_CYRates[LI_Work], ">>>,>>9.99<<")).
       END.

       IF LD_LCBal = 0 THEN NEXT.           /* No Adjustment is Necessary */
       
       IF LD_LCBal > 0 THEN DO:   /* DEBIT         CREDIT          FC Amt  LC Amt
                                     POS.FIF/XCHG  A/C             0       LD_LCBal */
          ASSIGN LD_PosDif = LD_PosDif + LD_LCBal
                 LD_AccAmt = - LD_LCBal.
       END.
       ELSE DO:                   /* DEBIT         CREDIT          FC Amt  LC Amt
                                     A/C           NEG.FIF/XCHG    0       LD_LCBal */
          ASSIGN LD_NegDif = LD_NegDif + LD_LCBal
                 LD_AccAmt = - LD_LCBal.
       END.
       
       CREATE T-GLDOCDET.
       ASSIGN LI_DocSeq = LI_DocSeq + 1
              LD_CCAmt  = (IF INTEGER(ACCOUNTS.Cur_Code) = LI_CCur
                              THEN 0
                              ELSE Round(LD_AccAmt / LD_CCRate, LI_RoundTo[LI_CCur]))
              T-GLDOCDET.Fiscal_Year = LC_Fiscal
              T-GLDOCDET.Station_No  = LI_EOMStNo   /* LI_Station */
              T-GLDOCDET.Doc_No      = LI_DocNo
              T-GLDOCDET.Doc_Seq     = LI_DocSeq
              T-GLDOCDET.FC_Amount   = 0
              T-GLDOCDET.GL_No       = ACCOUNTS.GL_No
              T-GLDOCDET.LC_Amount   = LD_AccAmt
              T-GLDOCDET.Org_Cur     = "01"
              T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_AccAmt)
              T-GLDOCDET.PIN         = ACCOUNTS.PIN
              T-GLDOCDET.PIN_Seq     = ACCOUNTS.PIN_Seq
              T-GLDOCDET.Third_Party = yes
              T-GLDOCDET.Doc_Date    = PD_EOMDate
              T-GLDOCDET.Cur_Code    = ACCOUNTS.Cur_Code
              T-GLDOCDET.Doc_Libelle = LC_DetLibelle
              T-GLDOCDET.CC_Amount   = LD_CCAmt.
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
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustUNPAID MAIN-FRAME 
PROCEDURE AdjustUNPAID :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_CtrlKtg      AS CHAR NO-UNDO.
DEF VAR LC_CtrlAcc      AS CHAR NO-UNDO.
DEF VAR LC_GLNo         AS CHAR NO-UNDO.
DEF VAR LC_UnpRef       AS CHAR NO-UNDO.
DEF VAR LC_ProdCod      AS CHAR NO-UNDO.
DEF VAR LC_UnpRefD      AS CHAR NO-UNDO.
DEF VAR LD_AccPosDif    AS DEC  NO-UNDO.
DEF VAR LD_AccNegDif    AS DEC  NO-UNDO.
DEF VAR LD_StlDif       AS DEC  NO-UNDO.
DEF VAR LD_StlDifS      AS DEC  NO-UNDO.
DEF VAR LC_Name         AS CHAR NO-UNDO.
DEF VAR LC_DocNo        AS CHAR NO-UNDO.
DEF VAR LI_Sign         AS INT  NO-UNDO.
DEF VAR LD_FCAmount     AS DEC  NO-UNDO.
DEF VAR LD_DiscountLC   AS DEC  NO-UNDO.
DEF VAR LD_PaidLC       AS DEC  NO-UNDO.
DEF VAR LD_PremCYRate   AS DEC  NO-UNDO.
DEF VAR LC_Cur          AS CHAR NO-UNDO.

OUTPUT STREAM R-STREAM TO VALUE(LC_AdjRep) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME ADJ-Header.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "Date:"                      TO 172
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
        "END OF MONTH ADJUSTMENTS OF FOREIGN CURRENCY SETTLEMENTS AT:" AT 38
          PD_EOMDate                      FORMAT "99/99/9999"
          "Page:"                      TO 172
          STRING(PAGE-NUMBER(R-STREAM),">>,>>9") FORMAT "X(6)" SKIP(1)
        LC_Option                      AT 60    FORMAT "X(50)"
        LC_RepOnly                     AT 65    FORMAT "X(50)" SKIP(1)
   WITH FRAME ADJ-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

ASSIGN LD_PosDif = 0
       LD_NegDif = 0.

FOR EACH T-UNPAID:
    DELETE T-UNPAID.
END.

DO WITH FRAME MAIN-FRAME:
   ASSIGN REP-MSG1 = "Settlements..."
          LC_Cur = (IF GC_CoDir = "Nisr" THEN "01" ELSE "00").
   DISPLAY REP-MSG1
      WITH FRAME MAIN-FRAME.
   FOR EACH CFLOWTRN WHERE CFLOWTRN.CFDate >= PD_BOMDate
                       AND CFLOWTRN.CFDate <= PD_EOMDate NO-LOCK,
       EACH CFLOWSTL WHERE CFLOWSTL.CFYear  = CFLOWTRN.CFYear 
                       AND CFLOWSTL.CFDocNo = CFLOWTRN.CFDocNo NO-LOCK,
       EACH UNPAID   WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode 
                       AND UNPAID.SerialNo  = CFLOWSTL.SerialNo 
                       AND UNPAID.Prm_Status = "P"
                       AND UNPAID.Cur_Code  > LC_Cur NO-LOCK:
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       
       ASSIGN LD_DiscountLC = 0.
       IF UNPAID.Discount <> 0 AND
          (UNPAID.ReferCode = "POL#" OR
           UNPAID.ReferCode = "REF#") THEN DO:
          FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
          IF NOT AVAILABLE SUBFYL THEN DO:
             MESSAGE "Could Not Find Subscription of:" UNPAID.Product "/" UNPAID.Policy_No SKIP
                     "      Reference:" UNPAID.ReferCode "/" UNPAID.SerialNo SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
          IF SUBFYL.FC_Net <> 0 THEN DO:
             ASSIGN LI_Work = INTEGER(UNPAID.Cur_Code).
                 /* LD_DiscountLC = ROUND(UNPAID.Discount * SUBFYL.LC_Net / SUBFYL.FC_Net, LI_RoundTo[LI_Work]). */ 
             RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PremCYRate).
             LD_DiscountLC = ROUND(UNPAID.Discount * LD_PremCYRate, LI_RoundTo[LI_Work]).
          END.
       END.
       ASSIGN LD_DiscountLC = LD_DiscountLC  + UNPAID.AddDiscountLC
              LD_PaidLC     = UNPAID.PaidLC  + LD_DiscountLC.
       IF LD_PaidLC = UNPAID.TotalLC THEN NEXT.
       
       FIND T-UNPAID WHERE T-UNPAID.ReferCode = UNPAID.ReferCode
                       AND T-UNPAID.SerialNo  = UNPAID.SerialNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-UNPAID THEN DO:
          CREATE T-UNPAID.
          ASSIGN T-UNPAID.ReferCode  = UNPAID.ReferCode
                 T-UNPAID.SerialNo   = UNPAID.SerialNo
                 T-UNPAID.RefProduct = UNPAID.ReferCode + UNPAID.Product
                 T-UNPAID.Policy_No  = UNPAID.Policy_No
                 T-UNPAID.CFDate     = CFLOWTRN.CFDate
                 T-UNPAID.CFYear     = CFLOWTRN.CFYear
                 T-UNPAID.CFDocNo    = CFLOWTRN.CFDocNo
                 T-UNPAID.DiscountLC = LD_DiscountLC
                 T-UNPAID.TotalLC    = UNPAID.TotalLC
                 T-UNPAID.PaidLC     = LD_PaidLC
                 REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) + ">".
          DISPLAY REP-MSG2
             WITH FRAME MAIN-FRAME.
       END.
   END.
   IF LL_Stopped THEN RETURN "ERROR".
   
   RUN AdjustZeroFCPremiums.
   IF LL_Stopped THEN RETURN "ERROR".
   
   FOR EACH T-UNPAID USE-INDEX By-RefProd NO-LOCK,
       EACH   UNPAID WHERE UNPAID.ReferCode = T-UNPAID.ReferCode
                       AND UNPAID.SerialNo  = T-UNPAID.SerialNo NO-LOCK,
       EACH PERSONS  OF UNPAID NO-LOCK,
       EACH CURRENCY OF UNPAID NO-LOCK
       BREAK BY T-UNPAID.RefProduct:
       
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.

       ASSIGN REP-MSG1 = "Ref: " + UNPAID.ReferCode + "/" + TRIM(STRING(UNPAID.ReferNo,">>>>>>>>>9")) +
                         " " + UNPAID.Product + " " + TRIM(STRING(UNPAID.Policy_No,">>>>>>>9"))
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.

       IF FIRST-OF(T-UNPAID.RefProduct) THEN DO:
          FIND CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE"
                       AND CODES.Code     = T-UNPAID.ReferCode NO-LOCK NO-ERROR.
          IF NOT AVAILABLE CODES THEN DO:
             MESSAGE "Could Not Find Code:" T-UNPAID.ReferCode SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
          ASSIGN LC_CtrlKtg = "_GL-" + ENTRY(1, CODES.Frn_Full, "|")
                 LC_CtrlAcc = ENTRY(2, CODES.Frn_Full, "|")
                 LC_UnpRef  = SUBSTR(T-UNPAID.RefProduct,5) + " - " + CODES.Eng_Full
                 LC_ProdCod = SUBSTR(T-UNPAID.RefProduct,5).
          IF (CODES.Eng_Short = "CLAIMDET" OR
              CODES.Frn_Short = "S") AND
             UNPAID.Product <> "" THEN DO:
             FIND PRODUCT WHERE PRODUCT.Product = UNPAID.Product NO-LOCK NO-Error.
             IF NOT AVAILABLE PRODUCT THEN DO:
                MESSAGE "Could Not Find Product:" UNPAID.Product SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             LC_Work = PRODUCT.Br_Code + PRODUCT.Acc_Dest.
          END.
          ELSE DO:
             LC_Work = UNPAID.Cur_Code.
          END.
          RUN lib\GetGLAcc.p (LC_CtrlKtg, LC_CtrlAcc, LC_Work, OUTPUT LC_GLNo).
          IF RETURN-VALUE <> "" THEN DO:
             MESSAGE "Could Not Find G/L:" LC_CtrlKtg "/" LC_CtrlAcc SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
          ASSIGN LD_AccPosDif = 0
                 LD_AccNegDif = 0.
       END.

       /* Process Record */
       IF T-UNPAID.PaidLC < T-UNPAID.TotalLC THEN
          ASSIGN LD_StlDif    = (T-UNPAID.TotalLC - T-UNPAID.PaidLC)
                 LI_Sign      = - 1
                 LD_NegDif    = LD_NegDif    - LD_StlDif
                 LD_AccNegDif = LD_AccNegDif + LD_StlDif.
       ELSE
          ASSIGN LD_StlDif    = (T-UNPAID.PaidLC - T-UNPAID.TotalLC)
                 LI_Sign      = 1
                 LD_PosDif    = LD_PosDif    + LD_StlDif
                 LD_AccPosDif = LD_AccPosDif + LD_StlDif.
       
       ASSIGN LD_StlDifS = LD_StlDif * LI_Sign
              LC_Name  = {incl\FullName.i}
              LC_Work  = STRING(T-UNPAID.CFDocNo,"9999999999")
              LC_DocNo = STRING(T-UNPAID.CFYear,"9999") + "/" +
                         SUBSTR(LC_Work,1,3) + "-" +
                         SUBSTR(LC_Work,4).
       
       DISPLAY STREAM R-STREAM
               UNPAID.ReferCode     COLUMN-LABEL "Ref." FORMAT "X(4)"
               UNPAID.Product + "/" +
               TRIM(STRING(UNPAID.Policy_No,">>>>>>>9")) 
                                    COLUMN-LABEL "Policy No" FORMAT "X(13)"
                                            WHEN UNPAID.Policy_No > 0 AND UNPAID.Product <> ""
               UNPAID.PIN           COLUMN-LABEL "Payer"     FORMAT ">>>>>>9"
               LC_Name              COLUMN-LABEL "Payer Name" FORMAT "X(40)"
               T-UNPAID.CFDate      COLUMN-LABEL "Paid on" FORMAT "99/99/9999"
               LC_DocNo             COLUMN-LABEL "Document No" FORMAT "X(16)"
                                    WHEN T-UNPAID.CFYear > 0
               CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"
               UNPAID.TotalFC       COLUMN-LABEL "Total Due"   FORMAT "->>>,>>>,>>9.99<"
               UNPAID.TotalLC       COLUMN-LABEL "Total Due /LC"   FORMAT "->>>,>>>,>>9.99<"
               UNPAID.PAIDLC        COLUMN-LABEL "Total Paid /LC"  FORMAT "->>>,>>>,>>9.99<"
               T-UNPAID.DiscountLC  COLUMN-LABEL "Discounts /LC"   FORMAT "->>>,>>>,>>9.99<" 
                                            WHEN T-UNPAID.DiscountLC <> 0
               LD_StlDifS           COLUMN-LABEL "Difference"  FORMAT "->>>,>>>,>>>,>>9.99<"
          WITH FRAME ADJ-DETAIL DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.

       IF LAST-OF(T-UNPAID.RefProduct) THEN DO:
          IF LD_AccNegDif > 0 THEN DO:
             ASSIGN LC_UnpRefD = LC_UnpRef + " (-) Dif/Xch.".
             DOWN STREAM R-STREAM 1 WITH FRAME ADJ-DETAIL.
             DISPLAY STREAM R-STREAM
                     LC_UnpRefD @ LC_Name FORMAT "X(40)"
                     - LD_AccNegDif @ LD_StlDifS FORMAT "->>>,>>>,>>>,>>9.99<"
                WITH FRAME ADJ-DETAIL DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
             DOWN STREAM R-STREAM 1 WITH FRAME ADJ-DETAIL.
             LD_AccAmt = LD_AccNegDif.
             FIND CHART WHERE CHART.GL_No = LC_GLNo NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CHART THEN DO:
                MESSAGE "G/L No:" LC_GlNo "Not Found in Chart!"SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF NOT CHART.GL_Detail THEN DO:
                MESSAGE "G/L No:" LC_GlNo "-" CHART.GL_Desc "Must be a Detail a/c"SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF CHART.Cur_Code = "01" THEN
                LD_FCAmount = LD_AccAmt.
             ELSE
                LD_FCAmount = 0.
             CREATE T-GLDOCDET.
             ASSIGN LI_DocSeq = LI_DocSeq + 1
                    LD_CCAmt  = Round(LD_AccAmt / LD_CCRate, LI_RoundTo[LI_CCur])
                    T-GLDOCDET.Fiscal_Year = LC_Fiscal
                    T-GLDOCDET.Station_No  = LI_EOMStNo   /* LI_Station */
                    T-GLDOCDET.Doc_No      = LI_DocNo
                    T-GLDOCDET.Doc_Seq     = LI_DocSeq
                    T-GLDOCDET.GL_No       = LC_GLNo
                    T-GLDOCDET.LC_Amount   = LD_AccAmt
                    T-GLDOCDET.FC_Amount   = LD_FCAmount
                    T-GLDOCDET.Org_Cur     = "01"
                    T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_AccAmt)
                    T-GLDOCDET.PIN         = 0
                    T-GLDOCDET.PIN_Seq     = 0
                    T-GLDOCDET.Third_Party = no
                    T-GLDOCDET.Doc_Date    = PD_EOMDate
                    T-GLDOCDET.Cur_Code    = CHART.Cur_Code
                    T-GLDOCDET.Doc_Libelle = "Settl.(-) Dif/Xchg. - " + LC_ProdCod
                    T-GLDOCDET.CC_Amount   = LD_CCAmt.
             IF T-GLDOCDET.LC_Amount < 0 THEN 
                ASSIGN LD_TotDBLC = LD_TotDBLC - T-GLDOCDET.LC_Amount.
             ELSE
                ASSIGN LD_TotCRLC = LD_TotCRLC + T-GLDOCDET.LC_Amount.
             IF LI_DocSeq = 97 THEN DO:

                 LD_POSDIF = LD_POSDIF - LD_AccPosDif.
                 RUN CloseDocument.
                 LD_POSDIF = LD_POSDIF + LD_AccPosDif.
/*                RUN CloseDocument.*/
                ASSIGN LD_TotDBLC = 0
                       LD_TotCRLC = 0.
             END.
         END.

         IF LD_AccPosDif > 0 THEN DO:
             ASSIGN LC_UnpRefD = LC_UnpRef + " (+) Dif/Xch.".
             DOWN STREAM R-STREAM 1 WITH FRAME ADJ-DETAIL.
             DISPLAY STREAM R-STREAM
                     LC_UnpRefD @ LC_Name FORMAT "X(40)"
                     LD_AccPosDif @ LD_StlDifS FORMAT "->>>,>>>,>>>,>>9.99<"
                WITH FRAME ADJ-DETAIL DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
             DOWN STREAM R-STREAM 1 WITH FRAME ADJ-DETAIL.
            LD_AccAmt = LD_AccPosDif.
            FIND CHART WHERE CHART.GL_No = LC_GLNo NO-LOCK NO-ERROR.
            IF NOT AVAILABLE CHART THEN DO:
               MESSAGE "G/L No:" LC_GlNo "Not Found in Chart!"SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            IF NOT CHART.GL_Detail THEN DO:
               MESSAGE "G/L No:" LC_GlNo "-" CHART.GL_Desc "Must be a Detail a/c"SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            IF CHART.Cur_Code = "01" THEN
               LD_FCAmount = LD_AccAmt.
            ELSE
               LD_FCAmount = 0.
            CREATE T-GLDOCDET.
            ASSIGN LI_DocSeq = LI_DocSeq + 1
                   LD_CCAmt  = Round(LD_AccAmt / LD_CCRate, LI_RoundTo[LI_CCur])
                   T-GLDOCDET.Fiscal_Year = LC_Fiscal
                   T-GLDOCDET.Station_No  = LI_EOMStNo   /* LI_Station */
                   T-GLDOCDET.Doc_No      = LI_DocNo
                   T-GLDOCDET.Doc_Seq     = LI_DocSeq
                   T-GLDOCDET.GL_No       = LC_GLNo
                   T-GLDOCDET.LC_Amount   = - LD_AccAmt
                   T-GLDOCDET.FC_Amount   = - LD_FCAmount
                   T-GLDOCDET.Org_Cur     = "01"
                   T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_AccAmt)
                   T-GLDOCDET.PIN         = 0
                   T-GLDOCDET.PIN_Seq     = 0
                   T-GLDOCDET.Third_Party = no
                   T-GLDOCDET.Doc_Date    = PD_EOMDate
                   T-GLDOCDET.Cur_Code    = CHART.Cur_Code
                   T-GLDOCDET.Doc_Libelle = "Settl.(+) Dif/Xchg. - " + LC_ProdCod
                   T-GLDOCDET.CC_Amount   = - LD_CCAmt.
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
       END.
   END.

   DISPLAY STREAM R-STREAM
           "" SKIP
           "- Total Positive Diff/Exchange:" TO 163
               LD_PosDif FORMAT "->>>,>>>,>>>,>>9.99<" SKIP
           "- Total Negative Diff/Exchange:" TO 163
               LD_NegDif FORMAT "->>>,>>>,>>>,>>9.99<"
      WITH FRAME ADJ-TOTALS 
                 WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
   OUTPUT STREAM R-STREAM CLOSE.   
   IF LL_Stopped THEN RETURN "ERROR".
   RUN CloseDocument.
   ASSIGN LD_TotDBLC = 0
          LD_TotCRLC = 0
          REP-MSG1 = (IF LL_Stopped THEN "Process was Stopped by User."
                                     ELSE "Process Normally Terminated.")
          REP-MSG2:VISIBLE = no
          LD_NegDif = 0
          LD_PosDif = 0.
   DISPLAY REP-MSG1
      WITH FRAME MAIN-FRAME.
   IF LL_Stopped THEN RETURN "ERROR".
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustZeroFCPremiums MAIN-FRAME 
PROCEDURE AdjustZeroFCPremiums :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_PaidLC       AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN REP-MSG1 = "Zero FC Premiums...".
   DISPLAY REP-MSG1
      WITH FRAME MAIN-FRAME.
   FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                     AND UNPAID.TotalFC = 0
                     AND UNPAID.TotalLC <> 0
                     AND (UNPAID.ReferCode = "POL#" OR
                          UNPAID.ReferCode = "REF#") NO-LOCK,
       EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK:
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       
       IF SUBFYL.Issued > PD_EOMDate THEN NEXT.
              
       ASSIGN LD_PaidLC     = 0.
       FIND T-UNPAID WHERE T-UNPAID.ReferCode = UNPAID.ReferCode
                       AND T-UNPAID.SerialNo  = UNPAID.SerialNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-UNPAID THEN DO:
          CREATE T-UNPAID.
          ASSIGN T-UNPAID.ReferCode  = UNPAID.ReferCode
                 T-UNPAID.SerialNo   = UNPAID.SerialNo
                 T-UNPAID.RefProduct = UNPAID.ReferCode + UNPAID.Product
                 T-UNPAID.Policy_No  = UNPAID.Policy_No
                 T-UNPAID.CFDate     = ?
                 T-UNPAID.CFYear     = 0
                 T-UNPAID.CFDocNo    = 0
                 T-UNPAID.DiscountLC = 0
                 T-UNPAID.TotalLC    = UNPAID.TotalLC
                 T-UNPAID.PaidLC     = LD_PaidLC
                 REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) + ">".
          DISPLAY REP-MSG2
             WITH FRAME MAIN-FRAME.
       END.
   END.
   IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTempTables MAIN-FRAME 
PROCEDURE CleanTempTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/* Delete Temporary Table, just it's a Re-Run */
FOR EACH T-GLDOCHDR:
    DELETE T-GLDOCHDR.
END.
FOR EACH T-GLDOCDET:
    DELETE T-GLDOCDET.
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
DEF VAR LL_CreateDocHdr    AS LOG NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LL_CreateDocHdr = no.
   IF LD_NegDif <> 0 THEN DO:
      CREATE T-GLDOCDET.
      ASSIGN LI_DocSeq   = LI_DocSeq + 1
             LD_CCNegDif = Round(LD_NegDif / LD_CCRate, LI_RoundTo[LI_CCur])
             T-GLDOCDET.Fiscal_Year = LC_Fiscal
             T-GLDOCDET.Station_No  = LI_EOMStNo    /* LI_Station */
             T-GLDOCDET.Doc_No      = LI_DocNo
             T-GLDOCDET.Doc_Seq     = LI_DocSeq
             T-GLDOCDET.GL_No       = LC_NegDifGL
             T-GLDOCDET.LC_Amount   = LD_NegDif
             T-GLDOCDET.FC_Amount   = LD_NegDif
             T-GLDOCDET.Org_Cur     = "01"
             T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_NegDif)
             T-GLDOCDET.PIN         = 0
             T-GLDOCDET.PIN_Seq     = 0
             T-GLDOCDET.Third_Party = no
             T-GLDOCDET.Doc_Date    = PD_EOMDate
             T-GLDOCDET.Cur_Code    = "01"
             T-GLDOCDET.Doc_Libelle = "Negative Dif. of Exchange"
             T-GLDOCDET.CC_Amount   = LD_CCNegDif
             LL_CreateDocHdr        = yes.
       IF T-GLDOCDET.LC_Amount < 0 THEN 
          ASSIGN LD_TotDBLC = LD_TotDBLC - T-GLDOCDET.LC_Amount.
       ELSE
          ASSIGN LD_TotCRLC = LD_TotCRLC + T-GLDOCDET.LC_Amount.
   END.     
   IF LD_PosDif <> 0 THEN DO:
      CREATE T-GLDOCDET.
      ASSIGN LI_DocSeq   = LI_DocSeq + 1
             LD_CCPosDif = Round(LD_PosDif / LD_CCRate, LI_RoundTo[LI_CCur])
             T-GLDOCDET.Fiscal_Year = LC_Fiscal
             T-GLDOCDET.Station_No  = LI_EOMStNo    /* LI_Station */
             T-GLDOCDET.Doc_No      = LI_DocNo
             T-GLDOCDET.Doc_Seq     = LI_DocSeq
             T-GLDOCDET.GL_No       = LC_PosDifGL
             T-GLDOCDET.LC_Amount   = LD_PosDif
             T-GLDOCDET.FC_Amount   = LD_PosDif
             T-GLDOCDET.Org_Cur     = "01"
             T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_PosDif)
             T-GLDOCDET.PIN         = 0
             T-GLDOCDET.PIN_Seq     = 0
             T-GLDOCDET.Third_Party = no
             T-GLDOCDET.Doc_Date    = PD_EOMDate
             T-GLDOCDET.Cur_Code    = "01"
             T-GLDOCDET.Doc_Libelle = "Positive Dif. of Exchange"
             T-GLDOCDET.CC_Amount   = LD_CCPosDif
             LL_CreateDocHdr        = yes.
       IF T-GLDOCDET.LC_Amount < 0 THEN 
          ASSIGN LD_TotDBLC = LD_TotDBLC - T-GLDOCDET.LC_Amount.
       ELSE
          ASSIGN LD_TotCRLC = LD_TotCRLC + T-GLDOCDET.LC_Amount.
   END.
   IF LL_CreateDocHdr THEN DO:
      CREATE T-GLDOCHDR.
      ASSIGN T-GLDOCHDR.Fiscal_Year  = LC_Fiscal
          T-GLDOCHDR.Station_No   = LI_EOMStNo      /* INTEGER(GC_Station) */
          T-GLDOCHDR.Doc_No       = LI_DocNo
          T-GLDOCHDR.Doc_Date     = PD_EOMDate
          T-GLDOCHDR.Doc_Source   = LC_DocSource
          T-GLDOCHDR.Doc_Desc     = LC_DocDesc
          T-GLDOCHDR.LC_Debit     = LD_TotDBLC
          T-GLDOCHDR.LC_Credit    = LD_TotCRLC
          T-GLDOCHDR.Link_Type    = ""
          T-GLDOCHDR.Link_Refer   = ""
          T-GLDOCHDR.Nbr_Details  = LI_DocSeq
          T-GLDOCHDR.Reversed     = no
          T-GLDOCHDR.Posted       = no
          T-GLDOCHDR.User_No      = GI_UserNo
          LI_LastDocNo = LI_DocNo
          LI_DocNo  = LI_DocNo + 1
          LI_DocSeq = 0
          LD_NegDif = 0
          LD_PosDif = 0.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CommitTransaction MAIN-FRAME 
PROCEDURE CommitTransaction :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

COMMIT-DIF-XCHGE:
DO TRANSACTION
   ON ERROR  UNDO COMMIT-DIF-XCHGE, RETURN "ERROR"
   ON ENDKEY UNDO COMMIT-DIF-XCHGE, RETURN "ERROR"
   ON QUIT   UNDO COMMIT-DIF-XCHGE, RETURN "ERROR"
   ON STOP   UNDO COMMIT-DIF-XCHGE, RETURN "ERROR":
    RUN PostDocuments.
    IF RETURN-VALUE <> "" THEN UNDO COMMIT-DIF-XCHGE, RETURN RETURN-VALUE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ControlDocument MAIN-FRAME 
PROCEDURE ControlDocument :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_BalLC   AS DEC  NO-UNDO.
DEF VAR LD_BalCC   AS DEC  NO-UNDO.
DEF VAR LD_CCBal   AS DEC  NO-UNDO.
DEF VAR LD_CCRate  AS DEC  NO-UNDO.

{incl\GetCur.i}
CONTROL-DOC:
FOR EACH T-GLDOCHDR:
      ASSIGN LD_BalLC   = 0
             LD_BalCC   = 0
             LD_CCBal   = 0.
      FOR EACH T-GLDOCDET OF T-GLDOCHDR:
          IF T-GLDOCDET.Cur_Code = CY_CC_Code THEN
             ASSIGN LD_BalLC = LD_BalLC + T-GLDOCDET.LC_Amount
                    T-GLDOCDET.CC_Amount = T-GLDOCDET.FC_Amount
                    LD_BalCC = LD_BalCC + T-GLDOCDET.CC_Amount.
          ASSIGN LD_CCBal = LD_CCBal + T-GLDOCDET.CC_Amount.
      END.
      /* MESSAGE "CC-Bal:" LD_CCBal SKIP
              "Bal-LC:" LD_BalLC SKIP
              "Bal-CC:" LD_BalCC. */
      IF LD_CCBal <> 0 THEN DO:
         IF LD_BalLC <> 0 THEN DO:
            ASSIGN LD_CCRate = ABSOLUTE(LD_BalLC / LD_BalCC)
                   LD_CCBal  = 0.
            IF LD_BalCC = 0 THEN LD_CCRate = 0.
            /* MESSAGE "CC-Rate:" LD_CCRate. */
            FOR EACH T-GLDOCDET OF T-GLDOCHDR:
                IF T-GLDOCDET.Cur_Code <> CY_CC_Code THEN DO:
                   IF LD_CCRate = 0 THEN
                      ASSIGN T-GLDOCDET.CC_Amount = 0.
                   ELSE
                      ASSIGN T-GLDOCDET.CC_Amount = ROUND(T-GLDOCDET.LC_Amount / LD_CCRate, LI_RoundTo[LI_CCur]).  
                END.
                ASSIGN LD_CCBal = LD_CCBal + T-GLDOCDET.CC_Amount.
            END.
         END.
         /* MESSAGE "   CC-Bal:" LD_CCBal. */
         IF LD_CCBal <> 0 THEN DO:
            FIND FIRST T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year 
                                  AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                                  AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                                  AND T-GLDOCDET.Cur_Code <> CY_CC_Code NO-ERROR.
            IF AVAILABLE T-GLDOCDET THEN
               ASSIGN T-GLDOCDET.CC_Amount = T-GLDOCDET.CC_Amount - LD_CCBal.
            ELSE DO:
               MESSAGE "Document:" T-GLDOCHDR.Fiscal_Year "/" T-GLDOCHDR.Station_No "/" T-GLDOCHDR.Doc_No
                       "Has an Unbalanced Foreign C/Y Operation!"
                  VIEW-AS ALERT-BOX ERROR.
               UNDO CONTROL-DOC, RETURN "ERROR".
            END.
         END.
      END.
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
  DISPLAY LD_EOMDate LC_Choice LL_ReportOnly LC_Help LC_UserID LC_Station 
          LD_Today LC_Title 
      WITH FRAME MAIN-FRAME.
  ENABLE LC_Choice LL_ReportOnly LC_Help Bn_Print Btn_Cancel 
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
       LI_DocSeq  = 0.
FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                     AND GLDOCHDR.Station_No  = LI_EOMStNo  /* LI_Station */
                      NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR THEN DO:
   IF GLDOCHDR.Doc_Date > PD_EOMDate THEN DO:
      MESSAGE "You Cannot Generate From this Station" SKIP(1)
              "Last Document's Date is > Generation Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      IF NOT GL_Develop THEN RETURN "ERROR".
   END.
   LI_DocNo = GLDOCHDR.Doc_No + 1.
END.
ELSE 
   LI_DocNo = 1.

ASSIGN LI_FirstDocNo = LI_DocNo.

RUN CleanTempTables.

RUN AdjustUNPAID.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

RUN AdjustTPA.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

RUN AdjustLedgers.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetAcBal MAIN-FRAME 
PROCEDURE GetAcBal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE INPUT  PARAMETER pHandle  AS HANDLE    NO-UNDO.
DEFINE INPUT  PARAMETER cBalType AS CHARACTER NO-UNDO.
DEFINE OUTPUT PARAMETER pBal     AS DECIMAL   NO-UNDO. 
DEFINE OUTPUT PARAMETER pBalDOE  AS DECIMAL   NO-UNDO.


    IF NOT VALID-HANDLE(pHandle) THEN RETURN "Invalid Parameter Handle passed to GetAcBal!!!".
         
    ASSIGN pBal     = pHandle:BUFFER-FIELD("FC_Credit"):BUFFER-VALUE[13] - pHandle:BUFFER-FIELD("FC_Debit"):BUFFER-VALUE[13]
           pBalDOE  = pHandle:BUFFER-FIELD(cBalType + "_Credit"):BUFFER-VALUE[13] - pHandle:BUFFER-FIELD(cBalType + "_Debit"):BUFFER-VALUE[13].
                          
    DO iLoop = 1 TO iDOEMth:
        ASSIGN pBal    = pBal + 
                         pHandle:BUFFER-FIELD("FC_Credit"):BUFFER-VALUE[iLoop] - pHandle:BUFFER-FIELD("FC_Debit"):BUFFER-VALUE[iLoop]
               pBalDOE = pBalDOE + 
                         pHandle:BUFFER-FIELD(cBalType + "_Credit"):BUFFER-VALUE[iLoop] - pHandle:BUFFER-FIELD(cBalType + "_Debit"):BUFFER-VALUE[iLoop].
    END.

    RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCurrentMonth MAIN-FRAME 
PROCEDURE GetCurrentMonth :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Month    AS INT   NO-UNDO.
DEF VAR LI_Year     AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                AND CODES.Code     = "ADJTPFCA" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Missing Semaphore Record" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   ASSIGN SEMA-RECID = RECID(CODES)
          LI_Month = INTEGER(ENTRY(1,CODES.Eng_Full, "/")) + 
                     (IF TRIM(CODES.Arb_Full) = "" THEN 1 ELSE 0)
          LI_Year  = INTEGER(ENTRY(2,CODES.Eng_Full, "/"))
          LL_LogEvent = no.
   IF LI_Month = 13 THEN
      ASSIGN LI_Month = 1
             LI_Year  = LI_Year + 1.

   ASSIGN PD_EOMDate = DATE(LI_Month,01,LI_Year)
          PD_BOMDate = DATE(LI_Month,01,LI_Year)
          LC_Fiscal  = STRING(YEAR(PD_EOMDate),"9999")
          LI_Station = INTEGER(GC_Station)
          LC_Title   = "Closing " + ENTRY(MONTH(PD_EOMDate),{incl\Months.i}) + " - " +
                       GC_Fiscal.

   RUN lib\LastDay.p (PD_EOMDate, OUTPUT LI_Work).
   ASSIGN PD_EOMDate = DATE(LI_Month,LI_Work,LI_Year).
   IF MONTH(TODAY) <> MONTH(PD_EOMDate) THEN DO:
      ASSIGN LC_Title = "WARNING! " + LC_Title + ", on " + STRING(TODAY, "99/99/9999").
      MESSAGE "You're Closing:" SUBSTR(STRING(PD_EOMDate,"99/99/9999"),4) "on"
                STRING(TODAY,"99/99/9999")
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF TODAY < PD_EOMDate THEN DO:
      ASSIGN LI_Work = PD_EOMDate - TODAY
             LL_Work = no. 
      MESSAGE "You are" LI_Work "Days away from the Real End of Month," SKIP
              "Please Confirm Running Difference of Exchange " SKIP
              "              Process at Today's Rates." SKIP(1)
              "Notes: a NO answer will Generate a Report Only." SKIP(1)
              "       a YES answer will be Logged & Reported."  SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Adjusting Foreign C/Y Balances..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN LL_DoReportOnly = yes.
      ASSIGN LC_Title = "Closing " + ENTRY(MONTH(PD_EOMDate),{incl\Months.i}) + " - " +
                        GC_Fiscal
             LC_Title = "WARNING! " + LC_Title + ", " + STRING(LI_Work, ">9") + 
                        " Day(s) Ahead of time."
             LL_LogEvent = yes.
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
        "POSTING GENERATED DOCUMENTS"   AT 45
        "---------------------------"   AT 45 SKIP(1)
   WITH FRAME REP-HDR WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.

MAIN-LOOP:
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Error = no
          LL_PostingStarted = no.
   DISPLAY STREAM R-STREAM
           "1- CREATING DOCUMENTS STARTED." AT 5 SKIP(1)
      WITH FRAME REP-00 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   IF LL_LogEvent THEN DO:
      LC_Work = "Process was Run AHEAD of Time.".
      RUN SysLog IN DQ-LIB1 (LC_Work).
      RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-FXDifAdj", 61, LC_Work).
   END.
   FOR EACH T-GLDOCHDR NO-LOCK
       ON ERROR UNDO, LEAVE MAIN-LOOP
       ON STOP  UNDO, LEAVE MAIN-LOOP
       ON QUIT  UNDO, LEAVE MAIN-LOOP:
       CREATE GLDOCHDR.
       BUFFER-COPY T-GLDOCHDR
                TO   GLDOCHDR.
       ASSIGN LC_Work = "   Doc# " + LC_Fiscal + "/" + STRING(LI_EOMStNo,"99") + "-" + 
                                     STRING(T-GLDOCHDR.Doc_No,"9999999").
       DISPLAY STREAM R-STREAM
               LC_Work  AT 5    FORMAT "X(50)"
          WITH FRAME REP-01 DOWN WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   END.
   FOR EACH T-GLDOCDET NO-LOCK
       ON ERROR UNDO, LEAVE MAIN-LOOP
       ON STOP  UNDO, LEAVE MAIN-LOOP
       ON QUIT  UNDO, LEAVE MAIN-LOOP:
       CREATE GLDOCDET.
       BUFFER-COPY T-GLDOCDET
                TO   GLDOCDET.
   END.
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           "   CREATING DOCUMENTS - DONE." AT 5 SKIP(1)
           "2- POSTING GENERATED DOCUMENTS - STARTED" AT 5
      WITH FRAME REP-02 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   ASSIGN LL_PostingStarted = yes.

   FOR EACH GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                       AND GLDOCHDR.Station_No  = LI_EOMStNo    /* LI_Station */
                       AND GLDOCHDR.Doc_No     >= LI_FirstDocNo
                       AND GLDOCHDR.Doc_No     <= LI_LASTDocNo NO-LOCK:
       ASSIGN LC_Work = "   Doc# " + LC_Fiscal + "/" + STRING(LI_EOMStNo,"99") + "-" + 
                                     STRING(GLDOCHDR.Doc_No,"9999999")
              LI_PostedDocNo = GLDOCHDR.Doc_No
              GLDOCHDR-REC   = RECID(GLDOCHDR).
       RUN acc\gl\Doc-Post.p (GLDOCHDR-REC).
       IF RETURN-VALUE <> "" THEN DO:
          ASSIGN LL_Error = yes
                 LC_Work  = LC_Work + " - NOT POSTED *** ERROR ***".
          RUN SysLog IN DQ-LIB1 ("*** DIFF/EXCHANGE - ERROR While Posting Doc# " +
                                 LC_Fiscal + "/" + STRING(LI_EOMStNo,"99") + "-" +
                                 STRING(GLDOCHDR.Doc_No, "9999999") + " ***").
       END.
       ELSE DO:
          ASSIGN LC_Work  = LC_Work + " - POSTED.".
       END.
       DISPLAY STREAM R-STREAM
               LC_Work  AT 5  FORMAT "X(50)"
          WITH FRAME REP-05 DOWN WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   END.
   IF NOT LL_Error THEN DO:
      RUN UpdateZeroFC.
      DISPLAY STREAM R-STREAM
              "3- MONTH SETTLEMENTS DIFFERENCE OF EXCHANGE DONE."  AT 5
         WITH FRAME REP-06 DOWN WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   END.
END.

IF NOT LL_PostingStarted OR
   LL_Error THEN DO:
   FOR EACH GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                       AND GLDOCHDR.Station_No  = LI_EOMStNo    /* LI_Station */
                       AND GLDOCHDR.Doc_No     >= LI_FirstDocNo
                       AND GLDOCHDR.Doc_No     <= LI_LASTDocNo:
       FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = LC_Fiscal
                           AND GLDOCDET.Station_No  = LI_EOMStNo    /* LI_Station */
                           AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No:
           DELETE GLDOCDET.
       END.
       DELETE GLDOCHDR.
   END.   
   IF LL_Error THEN DO:
      DISPLAY STREAM R-STREAM
              "" SKIP(1)
              "   POSTING DOCUMENTS - DONE, WITH ERROR(s)." AT 5 SKIP(1)
         WITH FRAME REP-06 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
      LC_Work = "*** DIFFERENCE ON EXCHANGE GENERATION DONE WITH ERROR(s) ***".
   END.
   ELSE DO:
      DISPLAY STREAM R-STREAM
              "" SKIP(1)
              "   CREATING DOCUMENTS - FAILED, ALL DOCUMENTS WERE DELETED." AT 5 SKIP(1)
         WITH FRAME REP-03 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
      LC_Work = "*** DIFFERENCE ON EXCHANGE GENERATION FAILED ***".
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN SysLog IN DQ-LIB1 (LC_Work).
   RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-FXDifAdj", 40, LC_Work).
   RETURN "ERROR".
END.

IF LL_Error THEN DO:
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           "   POSTING DOCUMENTS - DONE, WITH ERROR(s)." AT 5 SKIP(1)
      WITH FRAME REP-06 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   OUTPUT STREAM R-STREAM CLOSE.
   LC_Work = "*** DIFFERENCE ON EXCHANGE GENERATION DONE WITH ERROR(s) ***".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-FXDifAdj", 40, LC_Work).
   MESSAGE "At Least One Error Occured During Posting!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".   
END.
ELSE DO:
   RUN UpdateSemaphore.
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           "   POSTING DOCUMENTS - SUCCESSFULLY DONE." AT 5 SKIP(1)
      WITH FRAME REP-07 WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   OUTPUT STREAM R-STREAM CLOSE.
   LC_Work = "DIFFERENCE ON EXCHANGE GENERATION SUCCESSFULLY DONE.".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-FXDifAdj", 20, LC_Work).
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
DEF VAR LC_DOCNO    AS CHAR FORMAT "X(11)"     NO-UNDO. 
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

/* TEMPLATE CODE ***********************/
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started = yes
       LL_Stopped = no
       LL_NewPage = yes.
/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT 1    FORMAT "X(50)"
          "Date:"                      TO 208
          LC_RepDate                   TO 220   FORMAT "X(10)"     SKIP(1)
        "END OF MONTH ADJUSTMENTS OF FOREIGN C/Y A/C & SETTLEMENTS AT:" AT 38
          PD_EOMDate                      FORMAT "99/99/9999"
          "Page:"                      TO 208
          STRING(PAGE-NUMBER(R-STREAM),">>,>>9") TO 220 FORMAT "X(6)" SKIP(1)
        LC_Option                      AT 60    FORMAT "X(50)"
        LC_RepOnly                     AT 65    FORMAT "X(50)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "" SKIP(1)
        "Totals:"    TO 156
        LD_DailyDB       AT 158 FORMAT ">>>,>>>,>>>,>>9.99<"
        LD_DailyCR       AT 179 FORMAT ">>>,>>>,>>>,>>9.99<"
        LD_DailyCC              FORMAT "->>>>,>>>,>>>,>>9.99<"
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
                         T-GLDOCDET.Fiscal_Year + "/" + STRING(T-GLDOCDET.Station_No,"99") + 
                         "-" + TRIM(STRING(T-GLDOCDET.Doc_No,">>>>>>>9"))
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) +
                         ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.
       /* END OF TEMPLATE CODE ****************/
 
       ASSIGN LC_DOCNO = STRING(T-GLDOCDET.Station_No,"999") + "-" + 
                         STRING(T-GLDOCDET.Doc_No,"9999999").
       
       FIND CURRENCY WHERE CURRENCY.Cur_Code = T-GLDOCDET.Cur_Code NO-LOCK NO-ERROR.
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
       ASSIGN LD_DailyCC = LD_DailyCC + T-GLDOCDET.CC_Amount.
       
       DISPLAY STREAM R-STREAM
               T-GLDOCDET.Doc_Date     FORMAT "99/99/9999" LABEL "Date"
                                       WHEN LL_NewPage
               LC_DOCNO              FORMAT "X(11)" COLUMN-LABEL "Document no"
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
           LD_DailyCC SKIP
      WITH FRAME REP-DAILY.
   IF LD_DailyDB <> LD_DailyCR OR
      LD_DailyCC <> 0 THEN DO:
      DISPLAY STREAM R-STREAM 
              "" SKIP
              "     *** ERROR: AT LEAST ONE DOCUMENT IS NOT BALANCED ***"
         WITH FRAME REP-ERROR WIDTH {&PAGE_WIDTH}
                 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM 1 WITH FRAME REP-ERROR.
   END.
   IF LL_ReportOnly THEN DO:
      DISPLAY STREAM R-STREAM 
              "" SKIP
              "     *** ATTENTION: NO DOCUMENT WAS GENERATED - THIS IS A REPORT ONLY ***"
         WITH FRAME REP-REPONLY WIDTH {&PAGE_WIDTH}
                 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM 1 WITH FRAME REP-REPONLY.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateSemaphore MAIN-FRAME 
PROCEDURE UpdateSemaphore :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF BUFFER B-Codes FOR Codes.
DO WITH FRAME MAIN-FRAME:
   /* Update and Release Semaphore */

    /*
   FIND CODES WHERE RECID(CODES) = SEMA-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Could Not Update Semaphore!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN CODES.Code_Status = no
          CODES.Eng_Full    = STRING(MONTH(LD_EOMDate),"99/") +
                              STRING(YEAR(LD_EOMDate),"9999")
          CODES.Arb_Full    = ""
          CODES.Repl_With   = "".
   FIND CODES WHERE RECID(CODES) = SEMA-RECID NO-LOCK NO-ERROR.*/

    FOR EACH CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                     AND (CODES.Code = "ADJTPFCA" OR CODES.Code = "ADJSTLXCH") NO-LOCK :
        FIND B-Codes WHERE RECID(B-Codes) = RECID(Codes) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAIL B-Codes THEN DO:
            IF LOCKED B-Codes THEN DO:
                MESSAGE "Could Not Update Semaphore!" skip
                        "Record Is Being Locked" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
            END.
            RETURN "Error".
        END.
        ASSIGN B-CODES.Code_Status = NO
               B-CODES.Eng_Full    = STRING(MONTH(LD_EOMDate),"99/") +
                                     STRING(YEAR(LD_EOMDate),"9999")
               B-CODES.Arb_Full    = ""
               B-CODES.Repl_With   = "".
        FIND CURRENT B-CODES NO-LOCK NO-ERROR.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateZeroFC MAIN-FRAME 
PROCEDURE UpdateZeroFC :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN REP-MSG1 = "Updating Zero FC Premiums...".
   DISPLAY REP-MSG1
      WITH FRAME MAIN-FRAME.
   FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                     AND UNPAID.TotalFC = 0
                     AND UNPAID.TotalLC <> 0
                     AND (UNPAID.ReferCode = "POL#" OR
                          UNPAID.ReferCode = "REF#"),
       EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK:
       
       IF SUBFYL.Issued > PD_EOMDate THEN NEXT.

       ASSIGN UNPAID.Prm_Status = "P"
              UNPAID.PaidDate   = PD_EOMDate
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 75 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG2
          WITH FRAME MAIN-FRAME.
   END.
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
   IF LC_Choice = "1" THEN 
      ASSIGN LC_Option    = "(ZERO F.C/Y BALANCES ONLY)"
             LC_DocDesc   = "Adjusting Zero Foreign C/Y Balance Accounts."
             LC_DocSource = "M0".
   ELSE
      ASSIGN LC_Option    = "(ALL FOREIGN C/Y BALANCES)"
             LC_DocDesc   = "Adjusting All Foreign C/Y Accounts to Central Bank Rates."
             LC_DocSource = "M1".

   ASSIGN LC_RepOnly = "[" + STRING(LL_ReportOnly,"X/") + "] Report Only".
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

