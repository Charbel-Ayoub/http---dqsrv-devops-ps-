&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CHART FOR CHART.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\reports\TPAging.w
 Description: TPA Aging Report
      Author: N. Salloum
     Created: 16/12/2000
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_CYList       AS CHAR NO-UNDO.

DEF VAR cFileName   AS CHAR NO-UNDO.
DEF VAR LC_Program  AS CHAR NO-UNDO.
DEF VAR iXLSNRec    AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.
DEF VAR iPnRec      AS INT  NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.
DEF STREAM E-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_Date LL_ExcludeBanks RB_Cur LL_PINName ~
LL_GLName LL_ACName Bn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_Date LL_ExcludeBanks RB_Cur LL_PINName ~
LL_GLName LL_ACName LC_UserID LC_Station LD_Today 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_Date LL_ExcludeBanks RB_Cur LL_PINName LL_GLName ~
LL_ACName 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "&Print":L 
     SIZE 14 BY 1.14.

DEFINE BUTTON Btn_Cancel DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " X(256)":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 7 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT " X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 26.6 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "as at" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 71.4 BY 1.05
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 71.4 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE RB_Cur AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "LCY", 1,
"Account Currency", 2,
"CCY", 3
     SIZE 44.2 BY 3.05 TOOLTIP "Select Currency"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.4 BY 7.14.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.8 BY 3.62.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32 BY 3.62.

DEFINE VARIABLE LL_ACName AS LOGICAL INITIAL yes 
     LABEL "Account Description" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ExcludeBanks AS LOGICAL INITIAL yes 
     LABEL "Exclude Banks" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.6 BY .81
     FONT 4 NO-UNDO.

DEFINE VARIABLE LL_GLName AS LOGICAL INITIAL yes 
     LABEL "G/Ledger Description" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PINName AS LOGICAL INITIAL yes 
     LABEL "Person's Name" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.8 BY .81
     FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LD_Date AT ROW 2.43 COL 7.8 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     LL_ExcludeBanks AT ROW 3.67 COL 5.2
     RB_Cur AT ROW 3.1 COL 26.8 NO-LABEL
     LL_PINName AT ROW 3.1 COL 73.6
     LL_GLName AT ROW 4.05 COL 73.6
     LL_ACName AT ROW 5 COL 73.6
     Bn_Print AT ROW 6.52 COL 90.2 HELP
          "Print Report"
     Btn_Cancel AT ROW 7.76 COL 90.2
     LC_UserID AT ROW 1.1 COL 6 COLON-ALIGNED
     LC_Station AT ROW 1.1 COL 44.8 COLON-ALIGNED
     LD_Today AT ROW 1.1 COL 89 COLON-ALIGNED
     REP-MSG1 AT ROW 6.52 COL 14.8 COLON-ALIGNED
     REP-MSG2 AT ROW 7.86 COL 14.8 COLON-ALIGNED
     RECT-2 AT ROW 1.91 COL 1.6
     RECT-8 AT ROW 2.76 COL 24.8
     RECT-9 AT ROW 2.76 COL 72.2
     " Currency" VIEW-AS TEXT
          SIZE 10.2 BY .67 AT ROW 2.38 COL 25.8
          FONT 4
     " Print" VIEW-AS TEXT
          SIZE 5.6 BY .67 AT ROW 2.38 COL 73
          FONT 4
     SPACE(26.99) SKIP(6.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Third-Party Accounts O/S Balances Aging":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-CHART B "?" ? ims CHART
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_ACName IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_ExcludeBanks IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_GLName IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PINName IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET RB_Cur IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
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
ON END-ERROR OF FRAME MAIN-FRAME /* Third-Party Accounts O/S Balances Aging */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} WITH FRAME MAIN-FRAME.
   RUN ReportLogic.
   ENABLE {&LIST-2} WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date MAIN-FRAME
ON LEAVE OF LD_Date IN FRAME MAIN-FRAME /* as at */
DO:
   ASSIGN LD_Date NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
   IF LD_Date > TODAY THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN lib\LastDate.p (MONTH(LD_Date), YEAR(LD_Date), OUTPUT LD_Date).
   DISPLAY LD_Date WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Cur MAIN-FRAME
ON VALUE-CHANGED OF RB_Cur IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Cur.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN lib\CanDoIt.p ("TPAging", "RUN", OUTPUT LL_Work).
IF NOT LL_Work THEN DO:
   MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "ERROR".
END.

ASSIGN LC_UserID   = GC_UserID
       LD_Today    = TODAY
       LC_Station  = GC_Station
       LC_CYList = "".

FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
ASSIGN LC_CYList = ENTRY(1,LC_Work).
RUN lib\GetCYDes.p (Budget_Cur, no, OUTPUT LC_Work).
ASSIGN LC_CYList = LC_CYList + ",Account Currency," + ENTRY(1,LC_Work).
       
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = VOID-WIN.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LD_Date    = TODAY.
   RUN lib\LastDate.p (MONTH(LD_Date), YEAR(LD_Date), OUTPUT LD_Date).
   LD_Date = DATE(MONTH(LD_Date),1,YEAR(LD_Date)) - 1.
   RB_Cur:REPLACE(ENTRY(1,LC_CYList), "", "LCY").
   RB_Cur:REPLACE(ENTRY(3,LC_CYList), "", "CCY").
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   ASSIGN REP-Msg1 = "Waiting for Excel, Please Wait...".
   DISPLAY REP-Msg1 WITH FRAME MAIN-FRAME.
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("acc\reports\TPAging.xls", GL_Develop)
          cXLSFile    = GC_Dir + "TPAging.xls"
          cXLSCaption = "Third-Party A/c Aging as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
   HIDE REP-Msg1 IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LD_Date LL_ExcludeBanks RB_Cur LL_PINName LL_GLName LL_ACName 
          LC_UserID LC_Station LD_Today 
      WITH FRAME MAIN-FRAME.
  ENABLE LD_Date LL_ExcludeBanks RB_Cur LL_PINName LL_GLName LL_ACName Bn_Print 
         Btn_Cancel 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
def var lc_list as dec decimals 3 extent 12 init 0 no-undo.
def var ld_tot  as dec  no-undo.
def var ld_paid as dec  no-undo.
def var ll_paid as log  no-undo.
def var li_i    as int  no-undo.
def var cYear   AS char no-undo.
def var iMonth  AS int  no-undo.
def var i       AS int  no-undo.
def var j       AS int  no-undo.
def var dBalance  as dec  no-undo.
def var ld_balNow as dec  no-undo.
def var cName   AS CHAR NO-UNDO.
def var dBalAsAt  as dec  no-undo.

ASSIGN iMonth = MONTH(LD_Date)
       cYear = STRING(YEAR(LD_Date),"9999")
       REP-MSG1 = "Exporting Files to Excel, Please Wait..."
       REP-MSG2 = "".
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.   
ASSIGN cFileName = GC_Dir + "TPAging.txt"
       LC_Files = cFileName
       cSheetsList = cFileName
       iXNRec = 0.
OUTPUT STREAM X-STREAM TO VALUE(cFileName).
SESSION:SET-WAIT-STATE ("GENERAL").
FOR each tpacctf where TPACCTF.Fiscal_Year = cYear no-lock,
    each accounts of tpacctf no-lock,
    each currency of accounts no-lock,
    each persons of accounts no-lock,
    each chart of accounts no-lock:
    REP-MSG2 = (IF LENGTH(REP-MSG2) > 60 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    IF LL_ExcludeBanks AND
       ACCOUNTS.GL_No BEGINS "5" THEN NEXT.
    CASE RB_Cur:
         WHEN 1 THEN DO:
                assign dBalance = TPACCTF.LC_Credit[13] - TPACCTF.LC_Debit[13]
                       lc_list = 0
                       lc_list[1] = TPACCTF.LC_Debit[13]
                       ld_tot = TPACCTF.LC_Credit[13].
                do i = 1 TO iMonth:
                   assign lc_list[i] = lc_list[i] + TPACCTF.LC_Debit[i]
                          dBalance = dBalance + TPACCTF.LC_Credit[i] - TPACCTF.LC_Debit[i]
                          ld_tot = ld_tot + TPACCTF.LC_Credit[i].
                end.
                if dBalance >= 0 then next.
                ASSIGN ld_balNow = TPACCTF.LC_Debit[14] - TPACCTF.LC_Credit[14]
                       dBalAsAt = - dBalance.
          END.
         WHEN 2 THEN DO:
                assign dBalance = TPACCTF.FC_Credit[13] - TPACCTF.FC_Debit[13]
                       lc_list = 0
                       lc_list[1] = TPACCTF.FC_Debit[13]
                       ld_tot = TPACCTF.FC_Credit[13].
                do i = 1 TO iMonth:
                   assign lc_list[i] = lc_list[i] + TPACCTF.FC_Debit[i]
                          dBalance = dBalance + TPACCTF.FC_Credit[i] - TPACCTF.FC_Debit[i]
                          ld_tot = ld_tot + TPACCTF.FC_Credit[i].
                end.
                if dBalance >= 0 then next.
                ASSIGN ld_balNow = TPACCTF.FC_Debit[14] - TPACCTF.FC_Credit[14]
                       dBalAsAt = - dBalance.
          END.
         WHEN 3 THEN DO:
                assign dBalance = TPACCTF.CC_Credit[13] - TPACCTF.CC_Debit[13]
                       lc_list = 0
                       lc_list[1] = TPACCTF.CC_Debit[13]
                       ld_tot = TPACCTF.CC_Credit[13].
                do i = 1 TO iMonth:
                   assign lc_list[i] = lc_list[i] + TPACCTF.CC_Debit[i]
                          dBalance = dBalance + TPACCTF.CC_Credit[i] - TPACCTF.CC_Debit[i]
                          ld_tot = ld_tot + TPACCTF.CC_Credit[i].
                end.
                if dBalance >= 0 then next.
                ASSIGN ld_balNow = TPACCTF.CC_Debit[14] - TPACCTF.CC_Credit[14]
                       dBalAsAt = - dBalance.
          END.
    END CASE.    
    assign ll_paid = (if ld_tot > 0 then true else false)
           ld_paid = ld_tot.
      
    do li_i = 1 to iMonth :
       if ld_tot > 0 then do:
          if ld_tot > lc_list[li_i] then 
             assign ld_tot = ld_tot - lc_list[li_i]
                    lc_list[li_i] = 0.
          else
             assign lc_list[li_i] = lc_list[li_i] - ld_tot
                    ld_tot = 0.
       end. 
    end.                
    cName = {incl\FullName.i}.
    export stream x-stream delimiter ","
           TRIM(STRING(TPACCTF.PIN,"99999999")) + 
              (IF LL_PINName THEN " - " + REPLACE(cName, ",", " ") ELSE "")
           STRING(ACCOUNTS.GL_No,"99-999-99.9") + 
              (IF LL_GLName  THEN " - " + REPLACE(CHART.GL_Desc, ",", " ") ELSE "")
           TRIM(STRING(TPACCTF.PIN,"99999999")) + 
              (IF LL_ACName  THEN "-" + STRING(TPACCTF.PIN_Seq, "99") + " - " +
                                  REPLACE(ACCOUNTS.Acc_Name, ",", " ") ELSE "")
           ACCOUNTS.Cur_Code + "-" + CURRENCY.Cur_Short
           lc_list[1] lc_list[2] 
           lc_list[3] lc_list[4] 
           lc_list[5] lc_list[6] 
           lc_list[7] lc_list[8] 
           lc_list[9] lc_list[10]
           lc_list[11] lc_list[12]
           dBalAsAt
           ld_paid
           ld_balNow.
    iXnRec = iXnRec + 1.
END.
HIDE REP-MSG2 IN FRAME MAIN-FRAME.
output stream x-stream close.
SESSION:SET-WAIT-STATE ("GENERAL").
ASSIGN cFileName = GC_Dir + "TPAgingHdr.txt".
OUTPUT STREAM X-STREAM TO VALUE(cFileName).
EXPORT STREAM X-STREAM DELIMITER ","
       CAPS(GC_CoName)
       GC_UserID
       "d" + STRING(TODAY,"99/99/9999")
       "t" + STRING(TIME, "HH:MM").
ASSIGN LC_Cur = ENTRY(RB_Cur, LC_CYList)
       LC_Work = (IF YEAR(LD_Date) <> YEAR(TODAY) THEN "Balance Today = Balance at End " + STRING(YEAR(LD_Date),"9999") ELSE "").
EXPORT STREAM X-STREAM DELIMITER ","
       "as at: " + LD_Date:SCREEN-VALUE
       LC_Cur
       YEAR(LD_Date)
       LC_Work
       .
OUTPUT STREAM X-STREAM CLOSE.
   
HIDE REP-Msg1 IN FRAME MAIN-FRAME.
ASSIGN cSheetsList    = GC_Dir + "TPAgingHdr.txt" + "," + 
                        cSheetsList
       cDestSheetCol  = "D,T" /* Destination Sheet Column */
       cXLSNRec       = "2," + 
                        TRIM(String(iXnRec,">>>>>9"))
       hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
SESSION:SET-WAIT-STATE ("").
RUN CallExcel.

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
   ASSIGN LD_Date NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN "ERROR".
   IF LD_Date > TODAY THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_Work = STRING(YEAR(LD_Date),"9999").
   IF NOT CAN-FIND(FIRST TPACCTF WHERE TPACCTF.Fiscal_Year = LC_Work NO-LOCK) THEN DO:
      MESSAGE "You Cannot go back this much." SKIP(1)
              "No Data is Available!" SKIP(1) 
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


