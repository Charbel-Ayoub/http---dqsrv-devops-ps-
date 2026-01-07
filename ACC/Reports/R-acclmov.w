&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

&SCOPED-DEFINE REP_NAME     "ACCMOVE"
&SCOPED-DEFINE REP_DESC     "Accounts Movement"
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-acclmov"
&SCOPED-DEFINE REP_TEMP     "accounts.XLS"

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}

/* Local Variable Definitions ---                                       */

def var dDate      as Date no-undo.
def var cChapter   as Char no-undo.

def var FiscalYear as Int  no-undo.
def var nMonth     as Int  no-undo.
def var nCr        as dec  no-undo.
def var nDb        as Dec  no-undo.
def var ndCr       as Dec  no-undo.
def var ndDb       as Dec  no-undo.
def var nPin       as int no-undo.
def var nSeq       as int  no-undo.
def var cName      as char no-undo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cmb_chap dFrom dTo BT-WITHOUTZERO ~
BT-ZEROMOVE Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS cmb_chap FL_Desc dFrom dTo BT-WITHOUTZERO ~
BT-ZEROMOVE LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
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

DEFINE VARIABLE cmb_chap AS CHARACTER FORMAT "X(1)":U INITIAL "5" 
     LABEL "Chapter" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1","2","3","4","5","6","7","8" 
     SIZE 7.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dFrom AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dTo AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FL_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 39.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 81.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-144
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 2.33.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 3.81.

DEFINE VARIABLE BT-WITHOUTZERO AS LOGICAL INITIAL no 
     LABEL "Print Zero balances" 
     VIEW-AS TOGGLE-BOX
     SIZE 35.6 BY .81 NO-UNDO.

DEFINE VARIABLE BT-ZEROMOVE AS LOGICAL INITIAL yes 
     LABEL "Print accounts with no movement" 
     VIEW-AS TOGGLE-BOX
     SIZE 37 BY .81 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     cmb_chap AT ROW 2.29 COL 15.6 COLON-ALIGNED
     FL_Desc AT ROW 2.29 COL 26.8 NO-LABEL
     dFrom AT ROW 4 COL 15.2 COLON-ALIGNED
     dTo AT ROW 4.05 COL 46.4 COLON-ALIGNED
     BT-WITHOUTZERO AT ROW 5.86 COL 17
     BT-ZEROMOVE AT ROW 6.81 COL 17
     Btn_Print AT ROW 6.81 COL 85.4 HELP
          "Generate Report"
     Btn_Cancel AT ROW 8.33 COL 85.6
     LC_Status AT ROW 8.38 COL 2.4 NO-LABEL
     RECT-144 AT ROW 5.67 COL 2.4
     RECT-2 AT ROW 1.57 COL 2.6
     SPACE(17.79) SKIP(4.66)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Accounts Movement"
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

/* SETTINGS FOR FILL-IN FL_Desc IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-144 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Accounts Movement */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Accounts Movement */
DO:
  apply "entry" to dFrom.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Accounts Movement */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Accounts Movement */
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
      LL_Halted = yes.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
   ASSIGN dFrom dTo .  
        
   RUN ValidateForm.
  
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN Generate.
   
   IF LL_Halted THEN
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Cancelled on your Request!"
             LC_Work = "** Started and Cancelled Report: " + {&REP_DESC} + " **".
   ELSE
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Successfully Generated."
             LC_Work = "Generated Report: " + {&REP_DESC}.
   
   ASSIGN Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cmb_chap
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cmb_chap Main-Dlg
ON VALUE-CHANGED OF cmb_chap IN FRAME Main-Dlg /* Chapter */
DO:
  ASSIGN CMB_CHAP FL_DESC.
  CASE CMB_CHAP:
    WHEN "1" THEN FL_DESC:SCREEN-VALUE = "Capital".
    WHEN "2" THEN FL_DESC:SCREEN-VALUE = "Assets".
    WHEN "3" THEN FL_DESC:SCREEN-VALUE = "Technical Reserves".
    WHEN "4" THEN FL_DESC:SCREEN-VALUE = "Accounts Receivable & Payable".
    WHEN "5" THEN FL_DESC:SCREEN-VALUE = "Financial Accounts".
    WHEN "6" THEN FL_DESC:SCREEN-VALUE = "Charges".
    WHEN "7" THEN FL_DESC:SCREEN-VALUE = "Revenue".                        
    WHEN "8" THEN FL_DESC:SCREEN-VALUE = "Off Balance Sheet Accounts".        
  END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFrom Main-Dlg
ON LEAVE OF dFrom IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(dFrom:SCREEN-VALUE) = "/  /"  OR dFrom > TODAY OR dFrom < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFrom Main-Dlg
ON RETURN OF dFrom IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(dFrom:SCREEN-VALUE) = "/  /"  OR dFrom > TODAY OR dFrom < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dTo Main-Dlg
ON LEAVE OF dTo IN FRAME Main-Dlg /* To */
DO:
  ASSIGN {&SELF-NAME}.
   
  IF TRIM(dTo:SCREEN-VALUE) = "/  /" OR dTo > TODAY OR dTo < dFrom THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dTo Main-Dlg
ON RETURN OF dTo IN FRAME Main-Dlg /* To */
DO:
   ASSIGN {&SELF-NAME}.
   
  IF TRIM(dTo:SCREEN-VALUE) = "/  /" OR dTo > TODAY OR dTo < dFrom THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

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
  
   ASSIGN dFrom = TODAY - 1
          dTo   = TODAY - 1.
   RUN enable_UI.
   apply "value-changed" to cmb_chap.   
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

{incl\ExclProc.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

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
/*      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0.*/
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
  DISPLAY cmb_chap FL_Desc dFrom dTo BT-WITHOUTZERO BT-ZEROMOVE LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE cmb_chap dFrom dTo BT-WITHOUTZERO BT-ZEROMOVE Btn_Print Btn_Cancel 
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
DEF VAR LD_RATE     AS DEC  NO-UNDO.
DEF VAR TEST_RATE   AS DEC  NO-UNDO.
DEF VAR LI_NBR      AS INT  NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.
DEF VAR dStart      AS DATE NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "AccountsH.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "Accounts.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
   assign dFrom dTo.
   assign cChapter   = CMB_CHAP
          dStart     = DATE(MONTH(dFrom),1,YEAR(dFrom)) 
          FiscalYear = Year(dStart)
          nMonth     = Month(dStart) - 1
          dStart     = dStart - 1.

RUN LIB\GETCYRAT.P(TODAY,"02", OUTPUT LD_RATE).

for each chart where  chart.GL_NO begins  cChapter 
                 and (chart.gl_detail or chart.gl_3rdparty) NO-LOCK,
    each currency of chart no-lock:
    IF CHART.Cur_Code = "02" THEN 
             ASSIGN TEST_RATE = LD_RATE.
          ELSE 
             ASSIGN TEST_RATE = 1.
  
    assign nPin  = 0 
           nSeq  = 0
           cName = "".

    IF CHART.GL_3RDParty THEN DO:
       FOR  each accounts where ACCOUNTS.GL_No      = chart.GL_NO     
                            and not ACCOUNTS.Acc_Status no-lock,
            each TPACCTF  where TPACCTF.Fiscal_Year = string(FiscalYear,"9999")
                            and TPACCTF.PIN         = Accounts.Pin
                            and TPACCTF.PIN_Seq     = Accounts.Pin_Seq no-lock:
            assign nCr   = TPACCTF.FC_Credit[13]
                   nDb   = ABSOLUTE(TPACCTF.FC_Debit [13])
                   ndCr  = 0
                   ndDb  = 0
                   nPin  = accounts.pin
                   nSeq  = accounts.pin_seq
                   cName = accounts.acc_name.

            do i = 1 to nMonth:
               assign nDb  = nDb + ABSOLUTE(TPACCTF.FC_Debit [i])
                      nCr  = nCr + TPACCTF.FC_Credit[i].
            end.          
            for each gldocdet where  GLDOCDET.PIN      =  accounts.pin 
                                 and GLDOCDET.PIN_Seq  =  accounts.pin_seq 
                                 and GLDOCDET.Doc_Date >  dStart
                                 and GLDOCDET.Doc_Date <  dFrom    no-lock:
                IF GLDOCDET.FC_Amount < 0 THEN
                   nDb = nDb + ABSOLUTE(GLDOCDET.FC_Amount).
                ELSE
                   nCr = nCr + GLDOCDET.FC_Amount.                   
            end.                     
            for each gldocdet where  GLDOCDET.PIN      =  accounts.pin 
                                 and GLDOCDET.PIN_Seq  =  accounts.pin_seq 
                                 and GLDOCDET.Doc_Date >= dFrom
                                 and GLDOCDET.Doc_Date <= dTo no-lock:
                IF GLDOCDET.FC_Amount < 0 THEN
                   ASSIGN ndDb = ndDb + ABSOLUTE(GLDOCDET.FC_Amount).
                ELSE
                   ASSIGN ndCr = ndCr + GLDOCDET.FC_Amount.                   
            end. 
            IF not((nDb + nCr + ndDb + ndCr = 0 and not BT-WITHOUTZERO) or 
                   (ndDb + ndCr = 0 and not BT-ZEROMOVE)) then do:
               EXPORT STREAM DataStream DELIMITER ","
                  chart.gl_no 
                  nPin
                  nSeq
                  cName
                  CURRENCY.Cur_Short
                  ndb - ncr
                  ROUND(((ndb - ncr) * TEST_RATE) / LD_RATE,2)
                  ndDb
                  ROUND((ndDb * TEST_RATE) / LD_RATE,2)
                  ndCr
                  ROUND((ndCr * TEST_RATE) / LD_RATE,2)                  
                  ndDb - ndCr + nDb - nCr
                  ROUND(((ndDb - ndCr + nDb - nCr) * TEST_RATE) / LD_RATE,2).
    
              ASSIGN LI_Nbr   = LI_NBR + 1.
            end.  
          
        END.              
    END.    
    ELSE DO:
       FOR  each ledger WHERE ledger.Fiscal_Year = string(FiscalYear,"9999")
                          and ledger.gl_no       = chart.gl_no no-lock:
            assign nCr  = LEDGER.FC_Credit[13]
                   nDb  = ABSOLUTE(LEDGER.FC_Debit [13])
                   ndCr = 0
                   ndDb = 0
                   cName = CHART.GL_Desc.    
                   
            do i = 1 to nMonth:
               assign nDb  = nDb + ABSOLUTE(LEDGER.FC_Debit[i])
                      nCr  = nCr + LEDGER.FC_Credit[i].
            end.          
            for each gldocdet where gldocdet.gl_no = chart.gl_no
                                and GLDOCDET.Doc_Date >  dStart
                                and GLDOCDET.Doc_Date <  dFrom no-lock:
                IF GLDOCDET.FC_Amount < 0 THEN
                   nDb = nDb + ABSOLUTE(GLDOCDET.FC_Amount).
                ELSE
                   nCr = nCr + GLDOCDET.FC_Amount.                   
            end.                     
            for each gldocdet where gldocdet.gl_no    = chart.gl_no
                                and GLDOCDET.Doc_Date >= dFrom 
                                and GLDOCDET.Doc_Date <= dTo    no-lock:
                IF GLDOCDET.FC_Amount < 0 THEN
                   ASSIGN ndDb = ndDb + ABSOLUTE(GLDOCDET.FC_Amount).
                ELSE
                   ASSIGN ndCr = ndCr + GLDOCDET.FC_Amount.                   
            end. 

            IF not((nDb + nCr + ndDb + ndCr = 0 and not BT-WITHOUTZERO) or 
                   (ndDb + ndCr = 0 and not BT-ZEROMOVE)) then do:
                EXPORT STREAM DataStream DELIMITER ","
                   chart.gl_no 
                   nPin
                   nSeq
                   cName
                   CURRENCY.Cur_Short
                   ndb - ncr
                   ROUND(((ndb - ncr) * TEST_RATE) / LD_RATE,2)
                   ndDb
                   ROUND((ndDb * TEST_RATE) / LD_RATE,2)
                   ndCr
                   ROUND((ndCr * TEST_RATE) / LD_RATE,2)                  
                   ndDb - ndCr + nDb - nCr
                   ROUND(((ndDb - ndCr + nDb - nCr) * TEST_RATE) / LD_RATE,2).        
               ASSIGN LI_Nbr   = LI_NBR + 1.
            end.
        END.              
    END.
   

END.  /* FOR EACH CHART */

END.  /* DO WITH FRAME */
OUTPUT STREAM DataStream CLOSE.

IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "accounts.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "accounts.xls"
       cXLSCaption = "IMS.2 Accounts Movement"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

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
   ASSIGN dFrom dTo CMB_CHAP BT-ZEROMOVE BT-WITHOUTZERO.

  IF CMB_CHAP = "" THEN DO:
     MESSAGE "Please choose a chapter" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO cmb_chap.
     RETURN "ERROR".
  END.
       
  IF (TRIM(dFrom:SCREEN-VALUE) = "/  /" OR dFrom > TODAY OR dFrom < TODAY - 3600 ) THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO dFrom.
     RETURN "ERROR".
  END.

  IF (TRIM(dTo:SCREEN-VALUE) = "/  /" OR dTo > TODAY OR dTo < dFrom ) THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO dTo.
     RETURN "ERROR".
  END.
 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


