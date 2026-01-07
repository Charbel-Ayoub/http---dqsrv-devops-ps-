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
&SCOPED-DEFINE REP_DESC     "medical No Claim report"
&SCOPED-DEFINE PATH_NAME    "insur\reports\" 
&SCOPED-DEFINE PROG_NAME    "MDINOCL_REPORT.w"
&SCOPED-DEFINE REP_TEMP     "MDINOCL_REPORT.XLS"

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}

/* Local Variable Definitions ---                                       */
DEF VAR i           AS INT NO-UNDO.
DEF VAR COUNT       AS INT NO-UNDO.
DEF VAR LD_TotalSI  AS DEC NO-UNDO.
DEF VAR LD_TotalRet AS DEC NO-UNDO.
DEF VAR LD_TotalQS  AS DEC NO-UNDO.
DEF VAR LD_TotalSp  AS DEC NO-UNDO.
DEF VAR LD_RATE     AS DEC NO-UNDO.
DEF VAR TEST_RATE   AS DEC NO-UNDO.
DEF VAR PB_NRecords AS INT NO-UNDO.

def buffer b_persons for persons.
def var lc_address as char.
def var lc_location as char.
def var lc_fieldvalue as char.

DEF VAR lc_prodkey      AS CHAR NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-dependants
FIELD T-POLICYNO    AS INT 
FIELD T-PIN         AS INT 
FIELD T-NAME        AS CHAR
FIELD T-INCEPTION   AS DATE
FIELD T-EXPIRY      AS DATE
FIELD T-STATUS      AS CHAR
FIELD T-FREQUENCY   AS CHAR
FIELD T-CURRENCY    AS CHAR
FIELD T-STATUSDATE  AS DATE
FIELD T-NET         AS DEC
FIELD T-SUBFAMT     AS DEC
FIELD T-NOCLAIMBONUS AS DEC
INDEX I-INDEX        
      T-polICYNO t-PIN      ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print dFrom dTo rd_choice Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS dFrom dTo rd_choice LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD Pay_Frequency Main-Dlg 
FUNCTION Pay_Frequency RETURNS CHARACTER
  ( INPUT PC_FRQ AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD PLAN_NAME Main-Dlg 
FUNCTION PLAN_NAME RETURNS CHARACTER
  ( INPUT  PC_PLAN AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD POL_STATUS Main-Dlg 
FUNCTION POL_STATUS RETURNS CHARACTER
  ( INPUT PC_STATUS AS CHAR )  FORWARD.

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

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE rd_choice AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Only NoClaimBonus", 1,
"Without NoClaimBonus", 2,
"All", 3
     SIZE 25.8 BY 3.81 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 70.6 BY 6.95.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print AT ROW 1.81 COL 80.8 HELP
          "Generate Report"
     dFrom AT ROW 2.14 COL 12.4 COLON-ALIGNED
     dTo AT ROW 2.14 COL 41.6 COLON-ALIGNED
     rd_choice AT ROW 3.91 COL 8.8 NO-LABEL
     Btn_Cancel AT ROW 4.67 COL 81
     LC_Status AT ROW 8.43 COL 2.2 NO-LABEL
     RECT-2 AT ROW 1.24 COL 2.6
     SPACE(24.39) SKIP(1.47)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "MEDICAL NO CLAIM REPORT"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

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
ON END-ERROR OF FRAME Main-Dlg /* MEDICAL NO CLAIM REPORT */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* MEDICAL NO CLAIM REPORT */
DO:
  apply "entry" to dFrom.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* MEDICAL NO CLAIM REPORT */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* MEDICAL NO CLAIM REPORT */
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
   ASSIGN dFrom dTo LC_STATUS.
        
   RUN ValidateForm.
   RUN SetProgressBar(0).
   
   FOR EACH T-DEPENDANTS:
       DELETE T-DEPENDANTS.
   END.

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
   ASSIGN dFrom = today - 7 /*date(01,01,year(today))*/
          dTo   = TODAY.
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
  DISPLAY dFrom dTo rd_choice LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print dFrom dTo rd_choice Btn_Cancel 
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
DEF VAR LI_NBR          AS INT  NO-UNDO.
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LC_ProdStr      AS CHAR NO-UNDO.
DEF VAR lc_key          AS CHAR NO-UNDO.
DEF VAR j               AS INT  NO-UNDO.
DEF VAR ll_assistance   AS CHAR NO-UNDO.
DEF VAR LL_SKIP         AS LOG  NO-UNDO INIT FALSE.
DEF VAR LI_Polserno     AS INT  NO-UNDO.
DEF VAR LD_Inception    AS DATE  NO-UNDO.
DEF VAR LD_Expiry       AS DATE  NO-UNDO.
DEF VAR LC_Frq          AS INT  NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "MDINOCL_REPORT.TXT".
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
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "MEDICALNOCL.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",P".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
        ASSIGN dFrom dTO rd_choice.
        ASSIGN LC_Status:SCREEN-VALUE = "".
        
        
     DEF BUFFER POLCOM FOR POLCOM .
     DEF VAR LC_TYPE AS CHAR NO-UNDO.   
     
         FOR EACH  POLCOM WHERE POLCOM.PRODUCT = "MDI" 
                              AND (POLCOM.Rec_Type = "2" OR POLCOM .Rec_Type = "1")
                              AND POLCOM.inception >= DFROM 
                              AND POLCOM.inception <= DTO NO-LOCK:
             
             IF substring(string(polcom.policy_seq,"9999"),3,2) <> "00" THEN NEXT.
             IF LOOKUP(POLCOM.status_code,"C") > 0 AND POLCOM.status_Date = DFROM THEN NEXT.
     
              FIND MSMADEP WHERE MSMADEP.PRODUCT   = POLCOM.PRODUCT 
                                   AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO 
                                   AND MSMADEP.CertNo = 0 
                                   AND MSMADEP.Dep_No = 0
                                   NO-LOCK NO-ERROR.
              IF NOT AVAILABLE MSMADEP  THEN NEXT.
              IF rd_choice = 1  THEN IF  MSMADEP.NoClaimBonus = 0 THEN NEXT.
              IF rd_choice = 2  THEN IF  MSMADEP.NoClaimBonus <> 0 THEN NEXT.
              FIND PERSONS WHERE PERSONS.PIN       = POLCOM.PIN  NO-LOCK NO-ERROR.
              IF NOT AVAILABLE PERSONS  THEN NEXT.
              FIND CURRENCY WHERE CURRENCY.CUR_CODE = POLCOM.CUR_CODE NO-LOCK NO-ERROR.
              IF NOT AVAILABLE CURRENCY  THEN NEXT.
              FIND T-DEPENDANTS WHERE  T-POLICYNO =  POLCOM.POLICY_NO AND T-PIN  =  POLCOM.PIN NO-ERROR.
                      IF NOT AVAIL T-DEPENDANTS THEN DO:
                      CREATE T-DEPENDANTS.
                            ASSIGN  T-POLICYNO  =  POLCOM.POLICY_NO 
                                    T-PIN       =  POLCOM.PIN.
                      END.

                      ASSIGN T-NAME      =  PERSONS.FIRSTNAME + " " + PERSONS.FATHER  + " " + PERSONS.FAMILY     /*msmadep.depname*/
                             T-INCEPTION =  POLCOM.INCEPTION
                             T-EXPIRY    =  POLCOM.EXPIRY 
                             T-STATUS    =  POLCOM.Status_Code
                             T-STATUSDATE = POLCOM.STATUS_DATE
                             T-FREQUENCY =  POLCOM.PAY_FRQ
                             T-CURRENCY  =  CURRENCY.CUR_SHORT
                             T-NET       =  POLCOM.Net_Premium
                             T-SUBFAMT   =  POLCOM.Total_Premium
                             T-NOCLAIMBONUS = IF MSMADEP.NoClaimBonus <> 0 THEN ROUND(POLCOM.Total_Premium - (POLCOM.Total_Premium * MSMADEP.NoClaimBonus / 100) , 2) ELSE 0.

              RUN setprogressbar(1).
         /*end.*/
     end. /*for each POLCOM*/    
     
 /*OUTPUT TO "c:\ims\christi.txt".
 FOR EACH T-DEPENDANTS NO-LOCK:
     EXPORT T-DEPENDANTS.
 END.
 OUTPUT CLOSE.*/

     
     FOR EACH T-DEPENDANTS NO-LOCK USE-INDEX I-INDEX 
                           BREAK BY T-POLICYNO:
         assign COUNT  = COUNT + 1 .                
         EXPORT STREAM DataStream DELIMITER ","
             T-DEPENDANTS.T-POLICYNO  
             T-DEPENDANTS.T-INCEPTION
             T-DEPENDANTS.T-EXPIRY 
             PAY_FREQUENCY(T-DEPENDANTS.T-FREQUENCY)
             T-DEPENDANTS.T-CURRENCY 
             T-DEPENDANTS.T-PIN      
             T-DEPENDANTS.T-NAME 
             T-DEPENDANTS.T-NET
             T-DEPENDANTS.T-SUBFAMT
             T-DEPENDANTS.T-NOCLAIMBONUS
             T-DEPENDANTS.T-STATUS 
             IF T-DEPENDANTS.T-STATUS = "C" AND T-DEPENDANTS.T-STATUSDATE <= DTO THEN STRING(T-DEPENDANTS.T-STATUSDATE,"99/99/9999") ELSE "".
                 
             ASSIGN LI_Nbr   = LI_NBR + 1.
     END.
     /*********************/

END.  /* DO WITH FRAME */
OUTPUT STREAM DataStream CLOSE.

FOR EACH T-DEPENDANTS:
  DELETE T-DEPENDANTS.
END.


IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "MDINOCL_REPORT.Xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "MDINOCL_REPORT.xls"
       cXLSCaption = "MEDICAL NO CLAIM REPORT"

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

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
   ASSIGN dFrom dTo.
   
      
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

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION Pay_Frequency Main-Dlg 
FUNCTION Pay_Frequency RETURNS CHARACTER
  ( INPUT PC_FRQ AS CHAR) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR LC_FREQ AS CHAR NO-UNDO.
CASE PC_FRQ:
    WHEN "Y" THEN LC_FREQ = "YEARLY".
    WHEN "H" THEN LC_FREQ = "HALF-YEARLY".
    WHEN "Q" THEN LC_FREQ = "QUARTERLY".
    WHEN "M" THEN LC_FREQ = "MONTHLY".
    WHEN "S" THEN LC_FREQ = "SINGLE PREMIUM".
END CASE.

RETURN LC_FREQ.  

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION PLAN_NAME Main-Dlg 
FUNCTION PLAN_NAME RETURNS CHARACTER
  ( INPUT  PC_PLAN AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR LC_PLAN AS CHAR NO-UNDO.
FIND CODES WHERE CODES.TBL_NAME =  lc_prodkey
             AND CODES.CODE     = "B10-" + PC_PLAN NO-LOCK NO-ERROR.
IF AVAILABLE CODES THEN LC_PLAN = CODES.ENG_FULL.
ELSE LC_PLAN  = PC_PLAN.              
  RETURN LC_PLAN. 

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION POL_STATUS Main-Dlg 
FUNCTION POL_STATUS RETURNS CHARACTER
  ( INPUT PC_STATUS AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR LC_STATUS AS CHAR NO-UNDO.
/*
FIND CODES WHERE CODES.TBL_NAME = "_POL-STATUS"
             AND CODES.CODE     =  PC_STATUS  NO-LOCK NO-ERROR.
IF AVAILABLE CODES THEN LC_STATUS = CODES.ENG_FULL.
ELSE LC_STATUS = PC_STATUS              .*/
CASE PC_STATUS :
WHEN "0" THEN LC_STATUS  = "New".
WHEN "1" THEN LC_STATUS  = "Amended".
when "r" then lc_status  = "Renewal".
when "Canc" then lc_status = "Cancelled".
WHEN "receipt" THEN LC_STATUS    = "Receipt".

OTHERWISE LC_STATUS = "".
END CASE.
  RETURN LC_STATUS.  

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

