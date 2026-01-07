&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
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

&SCOPED-DEFINE REP_NAME     ""
&SCOPED-DEFINE REP_DESC     "UNPAID"
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-ColAgt.W"
&SCOPED-DEFINE REP_TEMP     "ColAgt.XLS"

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}

/* Local Variable Definitions ---                                       */
DEF VAR LD_MIN        AS DEC  NO-UNDO.
DEF VAR LC_MODE       AS CHAR NO-UNDO.
DEF VAR LD_DATE       AS DATE NO-UNDO.
DEF VAR LC_CODE       AS CHAR NO-UNDO.
DEF VAR LC_DESC       AS CHAR NO-UNDO.
DEF VAR Li            AS INT  NO-UNDO.
DEF VAR LD_RATE       AS DEC  NO-UNDO.
DEF VAR LD_TOTAL      AS DEC  NO-UNDO.
DEF VAR TEST_RATE     AS DEC  NO-UNDO.
DEF VAR LC_IsPayment  AS LOG  NO-UNDO.
DEF VAR count         AS INT  NO-UNDO.
DEF VAR LI_NBR        AS INT  NO-UNDO.
DEF VAR LC_FileName   AS CHAR NO-UNDO.

DEF BUFFER PAYABLE    FOR INVOICES.
DEF BUFFER RECEIVABLE FOR INVOICES.


DEF NEW SHARED TEMP-TABLE T-UNPAID
FIELD T-Agency       AS CHAR 
FIELD T-DocNo        AS CHAR 
FIELD T-UnpType      AS CHAR 
FIELD T-ReferDesc    AS CHAR 
FIELD T-ReferFrn     AS CHAR 
FIELD T-Code         AS CHAR
FIELD T-Desc         AS CHAR 
FIELD T-Mode         AS CHAR
FIELD T-Cur          AS CHAR
FIELD T-Amount       AS DEC 
FIELD T-Flag         AS CHAR
INDEX I-INDEX        
      T-UnpType      ASCENDING
      T-DocNo        ASCENDING
      T-Code         ASCENDING
      T-Mode         ASCENDING
INDEX I-INDEX-TOTALS        
      T-UnpType      ASCENDING
      T-Code         ASCENDING
      T-Mode         ASCENDING.

DEFINE BUFFER T-UNPAIDTOTALS FOR T-UNPAID.
DEFINE BUFFER T-DELETED FOR T-UNPAIDTOTALS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME Main-Brw

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-UNPAIDTOTALS

/* Definitions for BROWSE Main-Brw                                      */
&Scoped-define FIELDS-IN-QUERY-Main-Brw T-UnpType T-Agency T-ReferDesc T-Cur T-Amount T-Mode   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Main-Brw   
&Scoped-define FIELD-PAIRS-IN-QUERY-Main-Brw
&Scoped-define SELF-NAME Main-Brw
&Scoped-define OPEN-QUERY-Main-Brw OPEN QUERY {&SELF-NAME} FOR EACH T-UNPAIDTOTALS MAX-ROWS 100.
&Scoped-define TABLES-IN-QUERY-Main-Brw T-UNPAIDTOTALS
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Brw T-UNPAIDTOTALS


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-Main-Brw}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-145 Fl_code dFrom dTo fl_min rs_print ~
btn-get Btn_Cancel Main-Brw 
&Scoped-Define DISPLAYED-OBJECTS Fl_code FL_Desc dFrom dTo fl_min rs_print ~
LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON btn-get 
     LABEL "Get!" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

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

DEFINE VARIABLE Fl_code AS CHARACTER FORMAT "x(256)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 13.4 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FL_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 49.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE fl_min AS DECIMAL FORMAT ">>,>>9.99":U INITIAL 0 
     LABEL "Min. Value in $" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the 'Get' Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 102.2 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE rs_print AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Totals", 1,
"Details", 2
     SIZE 12 BY 1.76 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.2 BY 2.57.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.4 BY 6.48.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Brw FOR 
      T-UNPAIDTOTALS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Main-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Main-Brw Main-Dlg _FREEFORM
  QUERY Main-Brw DISPLAY
      T-UnpType    LABEl "Type"           format "x(1)"
T-Agency     LABEl "Agency"         format "x(22)"
T-ReferDesc  LABEl "Description"    format "x(32)"
T-Cur        LABEl "C/Y "            format "x(4)"
T-Amount     LABEl "Amount"         format ">>>,>>>,>>9.99" 
T-Mode       LABEl "Mode  "           format "x(15)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 102 BY 8.95
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Fl_code AT ROW 2.38 COL 17.2 COLON-ALIGNED
     FL_Desc AT ROW 2.38 COL 31.2 COLON-ALIGNED NO-LABEL
     dFrom AT ROW 4.14 COL 17 COLON-ALIGNED
     dTo AT ROW 4.14 COL 49.6 COLON-ALIGNED
     fl_min AT ROW 5.91 COL 17 COLON-ALIGNED
     rs_print AT ROW 1.95 COL 89.4 NO-LABEL
     btn-get AT ROW 4.1 COL 88
     Btn_Print AT ROW 5.33 COL 88 HELP
          "Generate Report"
     Btn_Cancel AT ROW 6.62 COL 88
     Main-Brw AT ROW 8.1 COL 2.8
     LC_Status AT ROW 17.33 COL 2.6 NO-LABEL
     RECT-145 AT ROW 1.38 COL 88
     RECT-2 AT ROW 1.33 COL 2.6
     " Print" VIEW-AS TEXT
          SIZE 5.8 BY .71 AT ROW 1.1 COL 89.4
     SPACE(10.59) SKIP(16.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Payables and Receivables / Agent"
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
   Custom                                                               */
/* BROWSE-TAB Main-Brw Btn_Cancel Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Print IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FL_Desc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Main-Brw
/* Query rebuild information for BROWSE Main-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-UNPAIDTOTALS MAX-ROWS 100.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Main-Brw */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Payables and Receivables / Agent */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Payables and Receivables / Agent */
DO:
  apply "entry" to fl_code.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Payables and Receivables / Agent */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Payables and Receivables / Agent */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn-get
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn-get Main-Dlg
ON CHOOSE OF btn-get IN FRAME Main-Dlg /* Get! */
DO:
   ASSIGN dFrom dTo FL_MIN LC_STATUS.
        
   RUN ValidateForm.
   RUN SetProgressBar(0).
   
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN Generate.
     
   ASSIGN LC_Status:SCREEN-VALUE = "".
   BTN_PRINT:SENSITIVE = TRUE.
   IF LL_Halted THEN
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Cancelled on your Request!"
             LC_Work = "** Started and Cancelled Report: " + {&REP_DESC} + " **".
   ELSE
      ASSIGN LC_Status:SCREEN-VALUE = "Click 'Print' to send the results to Excel..."
             LC_Work = "Generated Report: " + {&REP_DESC}.
   
   ASSIGN Btn_Cancel:LABEL = "Close".

/*   RUN SysLog IN DQ-LIB1 (LC_Work).*/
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
   
   
   IF LL_Halted THEN RETURN "".
       ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "ColAgt.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "ColAgt.xls"
       cXLSCaption = "IMS.2 Payables & Receivables"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "". /*"Waiting for Excel, Please be Patient...".*/

   RUN CreateExcel.

     FOR EACH T-UNPAID:
       DELETE T-UNPAID.
     END.
     
     FOR EACH T-UNPAIDTOTALS:
       DELETE T-UNPAIDTOTALS.
     END.
     
     FOR EACH T-DELETED:
       DELETE T-DELETED.
     END.
assign Btn_Print:LABEL  = "Reprint".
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


&Scoped-define SELF-NAME Fl_code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_code Main-Dlg
ON HELP OF Fl_code IN FRAME Main-Dlg /* Agent */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.

  RUN Help\Agents.w(true, Input-output Lc_Return).
    
  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             FL_Desc:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.

  APPLY "ENTRY" TO SELF.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_code Main-Dlg
ON LEAVE OF Fl_code IN FRAME Main-Dlg /* Agent */
DO:
  ASSIGN {&SELF-NAME}.
   IF TRIM(FL_CODE:SCREEN-VALUE) <> "" THEN DO:
        FIND AGENTS WHERE AGENTS.Agt_Code = FL_CODE NO-LOCK NO-ERROR.
        IF NOT AVAILABLE AGENTS THEN DO:
             MESSAGE "AGENT CODE Not Found !" VIEW-AS ALERT-BOX ERROR.
             APPLY "HELP" TO SELF.
             RETURN NO-APPLY.
        END.
        find Persons where Persons.Pin = AGENTS.PIN.
        ASSIGN FL_Desc:SCREEN-VALUE = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
        APPLY "ENTRY" TO dFrom.
  END.
   ELSE DO: 
      MESSAGE "Invalid Agent Code!" SKIP(1) VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO SELF.
   END.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_code Main-Dlg
ON RETURN OF Fl_code IN FRAME Main-Dlg /* Agent */
DO:

  ASSIGN {&SELF-NAME}.
  IF TRIM(FL_CODE:SCREEN-VALUE) <> "" THEN DO:
        FIND AGENTS WHERE AGENTS.Agt_Code = FL_CODE NO-LOCK NO-ERROR.
        if not available AGENTS then do:
             MESSAGE "Agent Code Not Found !" VIEW-AS ALERT-BOX ERROR.
             APPLY "HELP" TO SELF.
        END.
        ELSE 
            find Persons where Persons.Pin = AGENTS.PIN.
            ASSIGN FL_Desc:SCREEN-VALUE = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family.
            APPLY "ENTRY" TO dFrom.
            RETURN NO-APPLY.
        END.
   ELSE  
        RETURN NO-APPLY.     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fl_min
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fl_min Main-Dlg
ON LEAVE OF fl_min IN FRAME Main-Dlg /* Min. Value in $ */
DO:
  apply "entry" to btn-get.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rs_print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs_print Main-Dlg
ON VALUE-CHANGED OF rs_print IN FRAME Main-Dlg
DO:
  ASSIGN RS_PRINT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Main-Brw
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

   apply "entry" to fl_code.  

   ASSIGN dFrom = TODAY - 1
          dTo   = TODAY - 1.
     
   RUN enable_UI.
 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DEL-TEMP-TBL Main-Dlg 
PROCEDURE DEL-TEMP-TBL :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-UNPAID:
    DELETE T-UNPAID.
    END.
FOR EACH T-UNPAIDTOTALS:
    DELETE T-UNPAIDTOTALS.
    END.
FOR EACH T-DELETED:
    DELETE T-DELETED.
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
  DISPLAY Fl_code FL_Desc dFrom dTo fl_min rs_print LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE RECT-145 Fl_code dFrom dTo fl_min rs_print btn-get Btn_Cancel Main-Brw 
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

/* HEADER */
RUN DEL-TEMP-TBL.
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "ColAgtH.TXT".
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
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "ColAgt.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
   ASSIGN dFrom dTo FL_MIN.
   ASSIGN LC_Status:SCREEN-VALUE = "".
 
FOR EACH STATIONS WHERE STATIONS.CashStation = YES 
                    AND not STATIONS.Stopped  
                    AND STATIONS.CashCurList <> "" NO-LOCK:
   DO Li = 1 TO NUM-ENTRIES(STATIONS.CashCurList):  
      FOR EACH CFLOWTRN WHERE CFLOWTRN.CFDate     >= dFrom
                          AND CFLOWTRN.CFDate     <= dTo
                          AND CFLOWTRN.CUR_CODE    = ENTRY(Li,STATIONS.CashCurList)
                          AND CFLOWTRN.CFDocNo     >= int(STATIONS.Stno) * 10000000
                          AND CFLOWTRN.CFDocNo     <  int(STATIONS.Stno) * 10000000 + 9999999
                          AND CFLOWTRN.CFMode      <> "L"  
                         /* AND CFLOWTRN.CFMode     <> "K" */ NO-LOCK,
          EACH CFLOWSTL WHERE CFLOWSTL.CFYear      = CFLOWTRN.CFYear
                          AND CFLOWSTL.CFDocNo     = CFLOWTRN.CFDocNo 
                          AND CFLOWSTL.OCPaid      > 0 NO-LOCK,
          EACH UNPAID   WHERE UNPAID.ReferCode     = CFLOWSTL.ReferCode 
                          AND UNPAID.SerialNo     = CFLOWSTL.SerialNo 
                          and UNPAID.Prm_Status   <> "C" 
                          and UNPAID.Agt_Code     = Fl_code NO-LOCK,
          EACH AGENCY OF STATIONS NO-LOCK,                
          EACH CURRENCY WHERE CURRENCY.Cur_Code    = CFLOWSTL.Cur_Code NO-LOCK,
          EACH CODES    WHERE CODES.TBL_NAME       = "_UNPAID-REFER-CODE"       
                          AND CODES.CODE           = CFLOWSTL.ReferCode NO-LOCK:
          
          CASE CFLOWTRN.CFMode:
            WHEN "A" THEN LC_Mode = "IN ACCOUNT".
            WHEN "L" THEN LC_Mode = "BY CLEARING".
            WHEN "T" THEN LC_Mode = "BY TRANSFER".
            WHEN "C" THEN LC_Mode = "CASH".
            WHEN "K" THEN LC_Mode = "BY CHECK".
          END CASE. 
        
          RUN LIB\GETCYRAT.P(CFLOWTRN.CFDate,"02", OUTPUT LD_RATE).
          IF CFLOWSTL.Cur_Code = "02" THEN 
             ASSIGN TEST_RATE = LD_RATE.
          ELSE 
             ASSIGN TEST_RATE = 1.
          
         IF LOOKUP("REFUND-PREMIUM",CODES.FRN_FULL,"|") > 0
             OR LOOKUP("RECEIV-PREMIUMS",CODES.FRN_FULL,"|") > 0
             OR LOOKUP("OLD-BROKERS",CODES.FRN_FULL,"|") > 0
             OR LOOKUP("OLD-SYND",CODES.FRN_FULL,"|") > 0
             OR LOOKUP("ARRHES-SYND",CODES.FRN_FULL,"|") > 0 
             OR LOOKUP("ARRHES-POL",CODES.FRN_FULL,"|") > 0  
            THEN LC_IsPayment = TRUE.  /* => search for agent */
            ELSE LC_IsPayment = FALSE. /* => search for pin */
                 
              IF LC_IsPayment THEN DO:
                    FIND AGENTS WHERE UNPAID.Agt_Code  = AGENTS.Agt_Code NO-LOCK NO-ERROR.
                    IF AVAILABLE AGENTS THEN DO:
                       FIND PERSONS  WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
                       ASSIGN LC_CODE   = AGENTS.AGT_CODE
                              LC_DESC   = TRIM(PERSONS.FirstName + " " +  PERSONS.Father + " " + PERSONS.Family).
                    END.
                    ELSE DO:
                       FIND PERSONS  WHERE PERSONS.PIN = UNPAID.PIN NO-LOCK NO-ERROR.
                       ASSIGN LC_CODE   = TRIM(STRING(UNPAID.PIN,">>>>>>>9"))
                              LC_DESC   = TRIM(PERSONS.FirstName + " " +  PERSONS.Father + " " + PERSONS.Family).
                    END.
              END.                            
              ELSE DO: /* other than premium */
                 IF LOOKUP("CLAIMS",CODES.FRN_FULL,"|") > 0 OR LOOKUP("OLD-HOSP",CODES.FRN_FULL,"|") > 0 THEN DO:
                    FIND CLAIMDET WHERE CLAIMDET.CLAIMSERIAL = UNPAID.SERIALNO NO-LOCK NO-ERROR.
                    FIND FIRST CLAIMS OF CLAIMDET NO-LOCK NO-ERROR.
                    FIND PERSONS WHERE PERSONS.PIN = claims.PIN NO-LOCK NO-ERROR.
                    IF AVAILABLE CLAIMDET AND AVAILABLE PERSONS THEN DO:
                        ASSIGN LC_CODE   = TRIM(STRING(claims.PIN,">>>>>>>9"))
                               LC_DESC   = TRIM(PERSONS.FirstName + " " +  PERSONS.Father + " " + PERSONS.Family).
                    END.                    
                 END.
                 ELSE IF LOOKUP("RECEIVABLE-OTHERS",CODES.FRN_FULL,"|") > 0 THEN DO:
                    FIND RECEIVABLE WHERE RECEIVABLE.SERIALNO = UNPAID.SERIALNO 
                                      AND RECEIVABLE.INVTYPE  = "R" NO-LOCK NO-ERROR.
                    FIND PERSONS WHERE PERSONS.PIN = RECEIVABLE.PIN NO-LOCK NO-ERROR.
                    IF AVAILABLE RECEIVABLE AND AVAILABLE PERSONS THEN DO:
                        ASSIGN LC_CODE   = TRIM(STRING(RECEIVABLE.PIN,">>>>>>>9"))
                               LC_DESC   = TRIM(PERSONS.FirstName + " " +  PERSONS.Father + " " + PERSONS.Family).
                    END.
                END.
                ELSE IF LOOKUP("PAYABLE-OTHERS",CODES.FRN_FULL,"|") > 0 THEN DO:
                     FIND PAYABLE  WHERE PAYABLE.SERIALNO  = UNPAID.SERIALNO 
                                    AND PAYABLE.INVTYPE    = "P" NO-LOCK NO-ERROR.
                     FIND PERSONS WHERE PERSONS.PIN = PAYABLE.PIN NO-LOCK NO-ERROR.
                     IF AVAILABLE PAYABLE AND AVAILABLE PERSONS THEN DO:
                         ASSIGN LC_CODE   = TRIM(STRING(PAYABLE.PIN,">>>>>>>9"))
                                LC_DESC   = TRIM(PERSONS.FirstName + " " +  PERSONS.Father + " " + PERSONS.Family).
                     END.  
                END.            
                ELSE DO:
                    ASSIGN LC_CODE   = "-"
                           LC_DESC   = "-".
                END.
             END.   
 
        CREATE T-UNPAID.
        ASSIGN T-Agency    = string(STATIONS.AgencyNo) + "-" + AGENCY.AgencyName
               T-DocNo     = string(CFLOWTRN.CFDocNo) 
               T-UnpType   = (IF CFLOWSTL.OCPaid < 0 THEN "P" ELSE "R") 
               T-ReferDesc = (IF LC_IsPayment THEN "Payment" ELSE CODES.Eng_Full)
               T-ReferFrn  = CODES.Frn_Full
               T-Code      = LC_CODE
               T-Desc      = LC_DESC 
               T-Mode      = LC_Mode               
               T-Cur       = "USD" 
               T-Amount    = ABSOLUTE(ROUND((CFLOWSTL.OCPaid * TEST_RATE) / LD_RATE,2))
               T-Flag      = (IF (T-Amount < FL_MIN AND LC_IsPayment = FALSE)
                                OR LC_IsPayment 
                              THEN "DELETE" ELSE "KEEP").    
         ASSIGN COUNT = COUNT + 1.
         RUN SetProgressBar(COUNT).      
       END. /* FOR EACH CFLOWTRN */
   END. /*DO*/        
END.  /*FOR EACH STATIONS*/

RUN GenerateCheck.

/*DEFINE BUFFER T-UNPAIDTOTALS FOR T-UNPAID.*/
ASSIGN LD_TOTAL = 0.
IF RS_PRINT = 2 THEN DO: /*PRINT DETAILS*/
    FOR EACH T-UNPAID WHERE T-UNPAID.T-Flag = "DELETE" 
             USE-INDEX I-INDEX NO-LOCK 
             BREAK BY T-UNPAID.T-UnpType BY T-UNPAID.T-DocNo BY T-UNPAID.T-Code BY T-UNPAID.T-Mode:
        ASSIGN LD_TOTAL = LD_TOTAL + T-UNPAID.T-Amount.
        IF LAST-OF(T-UNPAID.T-Mode) THEN DO:
            IF LD_TOTAL <> 0 THEN DO:
               CREATE T-UNPAIDTOTALS.
               ASSIGN T-UNPAIDTOTALS.T-Agency    = T-UNPAID.T-Agency
                      T-UNPAIDTOTALS.T-DocNo     = T-UNPAID.T-DocNo
                      T-UNPAIDTOTALS.T-UnpType   = T-UNPAID.T-UnpType
                      T-UNPAIDTOTALS.T-ReferDesc = T-UNPAID.T-ReferDesc + " (Doc No. " + T-UNPAID.T-DocNo + ")"
                      T-UNPAIDTOTALS.T-ReferFrn  = T-UNPAID.T-ReferFrn
                      T-UNPAIDTOTALS.T-Code      = T-UNPAID.T-Code
                      T-UNPAIDTOTALS.T-Desc      = T-UNPAID.T-Desc
                      T-UNPAIDTOTALS.T-Mode      = T-UNPAID.T-Mode                  
                      T-UNPAIDTOTALS.T-Cur       = T-UNPAID.T-CUR
                      T-UNPAIDTOTALS.T-Amount    = LD_TOTAL                  
                      T-UNPAIDTOTALS.T-Flag      = "TOTAL".
               ASSIGN LD_TOTAL = 0.
           END.
        END.
    END.
END. /*IF PRINT DETAILS*/
ELSE DO : /*PRINT TOTALS*/
    FOR EACH T-UNPAID WHERE T-UNPAID.T-Flag = "DELETE" 
             USE-INDEX I-INDEX-TOTALS NO-LOCK 
             BREAK BY T-UNPAID.T-UnpType by T-UNPAID.t-agency BY T-UNPAID.T-Code BY T-UNPAID.T-Mode:
        ASSIGN LD_TOTAL = LD_TOTAL + T-UNPAID.T-Amount.
        IF LAST-OF(T-UNPAID.T-Mode) THEN DO:
            IF LD_TOTAL <> 0 THEN DO:
               CREATE T-UNPAIDTOTALS.
               ASSIGN T-UNPAIDTOTALS.T-Agency    = T-UNPAID.T-Agency
                      T-UNPAIDTOTALS.T-DocNo     = T-UNPAID.T-DocNo
                      T-UNPAIDTOTALS.T-UnpType   = T-UNPAID.T-UnpType
                      T-UNPAIDTOTALS.T-ReferDesc = T-UNPAID.T-ReferDesc
                      T-UNPAIDTOTALS.T-ReferFrn  = T-UNPAID.T-ReferFrn
                      T-UNPAIDTOTALS.T-Code      = T-UNPAID.T-Code
                      T-UNPAIDTOTALS.T-Desc      = T-UNPAID.T-Desc
                      T-UNPAIDTOTALS.T-Mode      = T-UNPAID.T-Mode                  
                      T-UNPAIDTOTALS.T-Cur       = T-UNPAID.T-CUR
                      T-UNPAIDTOTALS.T-Amount    = LD_TOTAL                  
                      T-UNPAIDTOTALS.T-Flag      = "TOTAL".
               ASSIGN LD_TOTAL = 0.
           END.
        END.
    END.
END. /* IF PRINT TOTALS*/

/*DEFINE BUFFER T-DELETED FOR T-UNPAIDTOTALS.*/
FOR EACH T-DELETED WHERE T-DELETED.T-Flag = "DELETE":
    DELETE T-DELETED.
END.

FOR EACH T-UNPAIDTOTALS NO-LOCK USE-INDEX I-INDEX:
    EXPORT STREAM DataStream DELIMITER ","
        T-UNPAIDTOTALS.T-UnpType   
        T-UNPAIDTOTALS.T-Agency
        T-UNPAIDTOTALS.T-ReferDesc 
        T-UNPAIDTOTALS.T-Code    
        T-UNPAIDTOTALS.T-Desc    
        T-UNPAIDTOTALS.T-Cur     
        T-UNPAIDTOTALS.T-Amount                 
        T-UNPAIDTOTALS.T-Mode.
    ASSIGN LI_Nbr   = LI_NBR + 1.
END.
{&OPEN-QUERY-MAIN-BRW}
END.  /* DO WITH FRAME */

OUTPUT STREAM DataStream CLOSE.


RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateCheck Main-Dlg 
PROCEDURE GenerateCheck :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
      FOR EACH OGCHK    WHERE (OGCHK.RecType = "1" OR OGCHK.RecType = "2") NO-LOCK,
          EACH GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = SUBSTR(OGCHK.Acop_Refer,1,4)
                          AND GLDOCHDR.Station_No  = INT(SUBSTR(OGCHK.Acop_Refer,5,4))
                          AND GLDOCHDR.Doc_No = INT(SUBSTR(OGCHK.Acop_Refer,9,7)) 
                          AND GLDOCHDR.Doc_Date >= dFrom
                          AND GLDOCHDR.Doc_Date <= dTo NO-LOCK,
          each agency of gldochdr no-lock,                
          each cflowdet where CFLOWDET.CFMode = "K"
                          AND CFLOWDET.BankNo = 0
                          AND CFLOWDET.ChkNo  = STRING(OGCHK.CheckNo) NO-LOCK:
          find cflowtrn where CFLOWTRN.CFYear = CFLOWDET.CFYear
                          and CFLOWTRN.CFDocNo = CFLOWDET.CFDocNo no-lock no-error.
          if avail cflowtrn then do:                
             find cflowstl where CFLOWstl.CFYear  = CFLOWtrn.CFYear
                             and CFLOWstl.CFDocNo = CFLOWtrn.CFDocNo no-lock no-error.
             if avail cflowstl then do: 
                 find UNPAID   WHERE UNPAID.ReferCode     = CFLOWSTL.ReferCode 
                                  AND UNPAID.SerialNo     = CFLOWSTL.SerialNo 
                                  and UNPAID.Prm_Status   <> "C" 
                                  and UNPAID.Agt_Code     = Fl_code NO-LOCK no-error.
                 if not available unpaid then next.
        
                CREATE T-UNPAID. 
                ASSIGN T-Agency    = string(GLDOCHDR.AgencyNo) + "-" + AGENCY.AgencyName
                       T-UnpType   = (IF CFLOWDET.CC_Amt < 0 THEN "P" ELSE "R")
                       T-ReferDesc = "Check No. " + string(OGCHK.CheckNo)   
                       T-Code      = UNPAID.Agt_Code
                       T-Desc      = TRIM(STRING(CFLOWDET.Drawer)) 
                       T-Mode      = "BY CHECK"               
                       T-Cur       = "USD" 
                       T-Amount    = ABSOLUTE(CFLOWDET.CC_Amt).
                 ASSIGN COUNT = COUNT + 1.
                 RUN SetProgressBar(COUNT).  
           end.      
       end.          
       END. /* FOR EACH OGCHK */


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PB_NRecords                 AS INT.
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   END.
      
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN dFrom dTo fl_min fl_code.
  
  IF fl_code = "" THEN DO:
     MESSAGE "Please enter the Agent Code" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO fl_code.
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


