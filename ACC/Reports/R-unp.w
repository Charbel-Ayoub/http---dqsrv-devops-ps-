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

&SCOPED-DEFINE REP_NAME     ""
&SCOPED-DEFINE REP_DESC     "UNPAID"
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-Unp.W"
&SCOPED-DEFINE REP_TEMP     "Unp.XLS"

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

DEF BUFFER PAYABLE    FOR INVOICES.
DEF BUFFER RECEIVABLE FOR INVOICES.


DEF NEW SHARED TEMP-TABLE T-UNPAID
FIELD T-ReferCode    AS CHAR 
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
      T-Code         ASCENDING
      T-ReferCode    ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS dFrom dTo fl_min Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS dFrom dTo fl_min LC_Status 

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

DEFINE VARIABLE fl_min AS DECIMAL FORMAT ">>,>>9.99":U INITIAL 500 
     LABEL "Minimum Value in $" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 81.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 3.81.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     dFrom AT ROW 2.19 COL 22.6 COLON-ALIGNED
     dTo AT ROW 2.19 COL 51.8 COLON-ALIGNED
     fl_min AT ROW 3.76 COL 22.6 COLON-ALIGNED
     Btn_Print AT ROW 4.29 COL 85.4 HELP
          "Generate Report"
     LC_Status AT ROW 5.76 COL 2.4 NO-LABEL
     Btn_Cancel AT ROW 5.81 COL 85.6
     RECT-2 AT ROW 1.57 COL 2.6
     SPACE(17.79) SKIP(1.90)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Payables and Receivables"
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

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Payables and Receivables */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Payables and Receivables */
DO:
  apply "entry" to dFrom.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Payables and Receivables */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Payables and Receivables */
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
   ASSIGN dFrom dTo FL_MIN LC_STATUS.
        
   RUN ValidateForm.
   RUN SetProgressBar(0).
   
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN Generate.
   ASSIGN LC_Status:SCREEN-VALUE = "".
   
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
  DISPLAY dFrom dTo fl_min LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE dFrom dTo fl_min Btn_Print Btn_Cancel 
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
DEF VAR LI_NBR       AS INT  NO-UNDO.
DEF VAR count        AS INT  NO-UNDO.
DEF VAR LC_FileName  AS CHAR NO-UNDO.
DEF VAR LC_IsPayment AS LOG  NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "UnpH.TXT".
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
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "Unp.TXT"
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
      FOR EACH CFLOWTRN WHERE CFLOWTRN.CFDate      >= dFrom
                          AND CFLOWTRN.CFDate      <= dTo
                          AND CFLOWTRN.CUR_CODE    = ENTRY(Li,STATIONS.CashCurList)
                          AND CFLOWTRN.CFDocNo     >= int(STATIONS.Stno) * 10000000
                          AND CFLOWTRN.CFDocNo     <  int(STATIONS.Stno) * 10000000 + 9999999 NO-LOCK,
          EACH CFLOWSTL WHERE CFLOWSTL.CFYear      = CFLOWTRN.CFYear
                          AND CFLOWSTL.CFDocNo     = CFLOWTRN.CFDocNo NO-LOCK,
          EACH UNPAID   WHERE UNPAID.ReferCode     = CFLOWSTL.ReferCode 
                          AND UNPAID.SerialNo      = CFLOWSTL.SerialNo 
                          /*and UNPAID.Prm_Status    <> "W" */
                          and UNPAID.Prm_Status    <> "C" NO-LOCK,
          EACH CURRENCY WHERE CFLOWSTL.Cur_Code    = CURRENCY.Cur_Code NO-LOCK,
          EACH CODES    WHERE CODES.TBL_NAME       = "_UNPAID-REFER-CODE"       
                          AND CODES.CODE           = UNPAID.REFERCODE NO-LOCK:
          
          RUN LIB\GETCYRAT.P(CFLOWTRN.CFDate,"02", OUTPUT LD_RATE).
          IF CFLOWTRN.CUR_CODE = "02" THEN 
             ASSIGN TEST_RATE = LD_RATE.
          ELSE 
             ASSIGN TEST_RATE = 1.
          
         IF LOOKUP("REFUND-PREMIUM",CODES.FRN_FULL,"|") > 0
             OR LOOKUP("RECEIV-PREMIUMS",CODES.FRN_FULL,"|") > 0
             OR LOOKUP("OLD-BROKERS",CODES.FRN_FULL,"|") > 0
             OR LOOKUP("OLD-SYND",CODES.FRN_FULL,"|") > 0
             OR LOOKUP("ARRHES-SYND",CODES.FRN_FULL,"|") > 0 
             OR LOOKUP("ARRHES-POL",CODES.FRN_FULL,"|") > 0 
            THEN LC_IsPayment = TRUE. 
            ELSE LC_IsPayment = FALSE.
                 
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
              ELSE DO: /* other than premium, payment...*/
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
        CASE CFLOWTRN.CFMode:
            WHEN "K" THEN LC_Mode = "BY CHECK".
            WHEN "A" THEN LC_Mode = "IN ACCOUNT".
            WHEN "L" THEN LC_Mode = "BY CLEARING".
            WHEN "T" THEN LC_Mode = "BY TRANSFER".
            WHEN "C" THEN LC_Mode = "CASH".
        END CASE. 
        CREATE T-UNPAID.
        ASSIGN T-ReferCode = UNPAID.ReferCode
               T-UnpType   = (IF CFLOWSTL.OCPaid < 0 THEN "P" ELSE "R")
               T-ReferDesc = (IF LC_IsPayment THEN "Payment" ELSE CODES.Eng_Full)    
               T-ReferFrn  = CODES.Frn_Full
               T-Code      = LC_CODE
               T-Desc      = LC_DESC 
               T-Mode      = LC_Mode                
               T-Cur       = "USD" /*CURRENCY.CUR_SHORT*/
               T-Amount    = ABSOLUTE(ROUND((CFLOWSTL.OCPaid * TEST_RATE) / LD_RATE,2))
               T-Flag      = (IF (T-Amount < FL_MIN AND LC_IsPayment = FALSE)
                              OR LC_IsPayment THEN "DELETE" ELSE "KEEP").    
         ASSIGN COUNT = COUNT + 1.
         RUN SetProgressBar(COUNT).      
       END. /* FOR EACH CFLOWTRN */
   END. /*DO*/        
END.  /*FOR EACH STATIONS*/

DEFINE BUFFER T-UNPAIDTOTALS FOR T-UNPAID.
ASSIGN LD_TOTAL = 0.
FOR EACH T-UNPAID WHERE T-UNPAID.T-Flag = "DELETE" 
         USE-INDEX I-INDEX NO-LOCK 
         BREAK BY T-UNPAID.T-UnpType BY T-UNPAID.T-Code BY T-UNPAID.T-ReferCode:
    ASSIGN LD_TOTAL = LD_TOTAL + T-UNPAID.T-Amount.
    IF LAST-OF(T-UNPAID.T-Code) THEN DO:
        IF LD_TOTAL <> 0 THEN DO:
           CREATE T-UNPAIDTOTALS.
           ASSIGN T-UNPAIDTOTALS.T-ReferCode = T-UNPAID.T-ReferCode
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

DEFINE BUFFER T-DELETED FOR T-UNPAIDTOTALS.
FOR EACH T-DELETED WHERE T-DELETED.T-Flag = "DELETE" 
         USE-INDEX I-INDEX 
         BREAK BY T-DELETED.T-UnpType BY T-DELETED.T-Code BY T-DELETED.T-ReferCode :
    DELETE T-DELETED.
END.

FOR EACH T-UNPAIDTOTALS NO-LOCK USE-INDEX I-INDEX:
    EXPORT STREAM DataStream DELIMITER ","
        T-UNPAIDTOTALS.T-UnpType   
        T-UNPAIDTOTALS.T-ReferDesc 
        T-UNPAIDTOTALS.T-Code    
        T-UNPAIDTOTALS.T-Desc    
        T-UNPAIDTOTALS.T-Cur     
        T-UNPAIDTOTALS.T-Amount                 
        T-UNPAIDTOTALS.T-Mode.
    ASSIGN LI_Nbr   = LI_NBR + 1.
END.

END.  /* DO WITH FRAME */

OUTPUT TO C:\IMS\T-UNPAID.TXT.
FOR EACH T-UNPAID:
  EXPORT T-UNPAID.
END.
OUTPUT CLOSE.

OUTPUT TO C:\IMS\T-UNPAIDTOTALS.TXT.
FOR EACH T-UNPAIDTOTALS:
  EXPORT T-UNPAIDTOTALS.
END.
OUTPUT CLOSE.

OUTPUT TO C:\IMS\T-DELETED.TXT.
FOR EACH T-DELETED:
  EXPORT T-DELETED.
END.
OUTPUT CLOSE.

OUTPUT STREAM DataStream CLOSE.

IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "Unp.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "Unp.xls"
       cXLSCaption = "IMS.2 Payables & Receivables"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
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

RETURN "".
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
   ASSIGN dFrom dTo fl_min.
   
      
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


