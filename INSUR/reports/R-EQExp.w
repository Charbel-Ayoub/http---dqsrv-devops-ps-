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
&SCOPED-DEFINE REP_DESC     "EarthQuake Exposure"
&SCOPED-DEFINE PATH_NAME    "insur\reports\"
&SCOPED-DEFINE PROG_NAME    "R-EQExp.W"
&SCOPED-DEFINE REP_TEMP     "EQExp.XLS"

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}
DEF VAR PB_NRecords                 AS INT.
/* Local Variable Definitions ---                                       */
DEF VAR i           AS INT NO-UNDO.
DEF VAR COUNT       AS INT NO-UNDO.
DEF VAR LD_TotalSI  AS DEC NO-UNDO.
DEF VAR LD_TotalRet AS DEC NO-UNDO.
DEF VAR LD_TotalQS  AS DEC NO-UNDO.
DEF VAR LD_TotalSp  AS DEC NO-UNDO.
DEF VAR LD_TotalFac AS DEC NO-UNDO.
DEF VAR LD_RATE     AS DEC NO-UNDO.
DEF VAR TEST_RATE   AS DEC NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-EQ
FIELD T-LocCode      AS CHAR
FIELD T-Location     AS CHAR
FIELD T-Product      LIKE POLCOM.PRODUCT
FIELD T-PolicyNo     LIKE POLCOM.POLICY_NO
FIELD T-SMA          LIKE POLSMA.SMA_No    
FIELD T-RET          AS DEC
FIELD T-QS           AS DEC
FIELD T-Sur          AS DEC
FIELD T-FACPct       AS DEC
FIELD T-Cur          AS CHAR 
FIELD T-SumInsured   AS DEC 
FIELD T-Retention    AS DEC
FIELD T-QShare       AS DEC
FIELD T-Surplus      AS DEC
FIELD T-Fac          AS DEC
FIELD T-Period       AS CHAR
FIELD T-Delete       AS CHAR
INDEX I-INDEX        
      T-LocCode      ASCENDING
INDEX BY-POL
      T-Product      ASCENDING
      T-PolicyNo     ASCENDING
      T-SMA          ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS dFrom dTo Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS dFrom dTo LC_Status 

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

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 74.8 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74.6 BY 2.95.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     dFrom AT ROW 2.14 COL 12.4 COLON-ALIGNED
     dTo AT ROW 2.14 COL 41.6 COLON-ALIGNED
     Btn_Print AT ROW 3.29 COL 81.8 HELP
          "Generate Report"
     Btn_Cancel AT ROW 4.81 COL 82
     LC_Status AT ROW 4.86 COL 2.8 NO-LABEL
     "Beginning of year" VIEW-AS TEXT
          SIZE 21.2 BY .62 AT ROW 3.19 COL 14
     RECT-2 AT ROW 1.24 COL 2.6
     SPACE(21.39) SKIP(2.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "EarthQuake Exposure"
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
ON END-ERROR OF FRAME Main-Dlg /* EarthQuake Exposure */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* EarthQuake Exposure */
DO:
  apply "entry" to dFrom.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* EarthQuake Exposure */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* EarthQuake Exposure */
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
   
   FOR EACH T-EQ:
       DELETE T-EQ.
   END.

   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.

   RUN GENERATE.
   
   ASSIGN LC_Status:SCREEN-VALUE = "".
   IF LL_Halted THEN
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Abnormally Terminated!"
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
   ASSIGN dFrom = date(01,01,year(today))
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
  DISPLAY dFrom dTo LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE dFrom dTo Btn_Print Btn_Cancel 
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
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_NBR          AS INT  NO-UNDO.
DEF VAR LC_FileName     AS CHAR NO-UNDO.
def var LC_LOCATION     AS CHAR NO-UNDO.
DEF VAR LC_RISKDESC     AS CHAR NO-UNDO. 
DEF VAR LC_INSRISK      AS CHAR NO-UNDO.
DEF VAR LI_COPIN        AS INT  NO-UNDO.
DEF VAR LD_RET          AS DEC  NO-UNDO.
DEF VAR LD_SURP         AS DEC  NO-UNDO.
DEF VAR I               AS INT  NO-UNDO.

DEF BUFFER T-POLCOM FOR POLCOM.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "EQExpH.TXT".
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
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "EQExp.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
   ASSIGN dFrom dTo.
   ASSIGN LC_Status:SCREEN-VALUE = "".
FIND CODES WHERE CODES.Tbl_Name = "_EQEXPOSURE" 
             AND CODES.Code = "EQ" 
           NO-LOCK NO-ERROR.
LL_Halted = no.           
IF NOT AVAILABLE CODES THEN DO:
   MESSAGE "Earthquake Exposure Covers List not Defined" SKIP
           "Create _EQEXPOSURE then proceed.".
   LL_Halted = yes.
   Return "ERROR".
END.

FOR EACH SYSENV WHERE SYSENV.CO_NO = "01" NO-LOCK:
ASSIGN LI_COPIN = SYSENV.CO_PIN.
END.

FOR EACH PRODUCT NO-LOCK,
    FIRST PRODTMPL WHERE PRODTMPL.PRODUCT = PRODUCT.PRODUCT
                    AND PRODTMPL.STR_NO  = PRODUCT.PROD_STR 
                    AND INDEX (CODES.Eng_Full,PRODTMPL.Cover) > 0
                        NO-LOCK,
    EACH POLCOM WHERE POLCOM.PRODUCT     = PRODUCT.PRODUCT
                  AND POLCOM.REC_TYPE    = "1"  
                  AND POLCOM.EXPIRY     >= dTo
                  AND POLCOM.INCEPTION  <= dTo
                  /*AND POLCOM.INCEPTION  >= dFrom*/
                  AND NOT (POLCOM.STATUS_CODE = "C" AND POLCOM.STATUS_DATE < dTo)
                  AND POLCOM.Und_Yr      = YEAR(dFrom)
                  /*AND (POLCOM.issued >= dFrom AND POLCOM.issued <= dTo)*/ NO-LOCK,
    EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK: 
 
        FIND T-POLCOM WHERE ROWID(T-POLCOM) = ROWID(POLCOM) NO-LOCK.

        IF T-POLCOM.ENDINCEPTION <> ? AND T-POLCOM.ENDINCEPTION > dTo THEN DO:
           FIND FIRST T-POLCOM WHERE T-POLCOM.REC_TYPE = "2" 
                                AND T-POLCOM.PRODUCT = POLCOM.PRODUCT
                                AND T-POLCOM.POLICY_NO = POLCOM.POLICY_NO 
                                AND ((T-POLCOM.ENDINCEPTION <> ? AND T-POLCOM.ENDINCEPTION < dTo) OR
                                      (T-POLCOM.ENDINCEPTION = ? AND T-POLCOM.INCEPTION < dTo)) USE-INDEX POLCOM NO-LOCK NO-ERROR.
        END.
        
        IF NOT AVAILABLE T-POLCOM THEN NEXT.

        DO I = 1 TO NUM-ENTRIES(CODES.Eng_Full):

            FOR EACH POLATM     OF T-POLCOM WHERE POLATM.COVER = ENTRY(I,CODES.Eng_Full) NO-LOCK,
                EACH POLSMA  WHERE POLSMA.Pol_SerNo    = POLATM.Pol_SerNo
                               AND POLSMA.SMA_No       = POLATM.SMA_No  NO-LOCK,
                EACH CESSION WHERE CESSION.PRODUCT    = T-POLCOM.PRODUCT
                               AND CESSION.POLICY_NO  = T-POLCOM.POLICY_NO
                               AND CESSION.POL_SERNO  = T-POLCOM.POL_SERNO
                               AND CESSION.CSERNO     = T-POLCOM.POLICY_SEQ * 100
                               AND CESSION.CLASS_CODE = POLATM.Class_Code NO-LOCK:
      
              IF NOT AVAILABLE CESSION OR NOT AVAILABLE POLSMA OR NOT AVAILABLE POLATM THEN NEXT.                
      
              FIND LOCATION WHERE LOCATION.Loc_Code = SUBSTRING(POLSMA.Loc_Code,1,1) NO-LOCK NO-ERROR.
                  IF AVAILABLE LOCATION THEN 
                       LC_LOCATION = LOCATION.Latin_Name.
                  ELSE LC_LOCATION = POLSMA.Loc_Code.
                 
              FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code  
                              AND RIPTHRSK.Path_Seq   = CESSION.Path_Seq   
                              AND RIPTHRSK.Risk_ID    = CESSION.Risk_ID   NO-LOCK NO-ERROR.
              IF AVAILABLE RIPTHRSK THEN DO:
                  FOR EACH RIPATH WHERE RIPATH.CLASS_CODE = RIPTHRSK.CLASS_CODE
                                    AND RIPATH.Path_Seq   = RIPTHRSK.Path_Seq NO-LOCK,
                      EACH TTYSECUR WHERE TTYSECUR.PIN        = LI_COPIN
                                      AND TTYSECUR.CLASS_CODE = RIPATH.CLASS_CODE
                                      AND TTYSECUR.Path_Seq   = RIPATH.Path_Seq NO-LOCK:
                      ASSIGN LD_RET = TTYSECUR.Sec_Share.                                               
                  END.
              END.
          
              RUN LIB\GETCYRAT.P(T-POLCOM.Inception,"02", OUTPUT LD_RATE).
              RUN LIB\GETCYRAT.P(T-POLCOM.Inception,T-POLCOM.CUR_CODE, OUTPUT TEST_RATE).
       
              ASSIGN LD_SURP = ROUND(((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) / CESSION.Sum_at_Risk) * 100,2).     
              
              IF NOT CAN-FIND(FIRST T-EQ WHERE T-Product  = T-POLCOM.PRODUCT
                                           AND T-PolicyNo = T-POLCOM.POLICY_NO
                                           AND T-SMA      = POLSMA.SMA_No NO-LOCK) THEN DO:
                CREATE T-EQ.
                ASSIGN T-LocCode    = SUBSTRING(POLSMA.Loc_Code,1,1) 
                       T-Location   = LC_LOCATION
                       T-Product    = T-POLCOM.PRODUCT
                       T-PolicyNo   = T-POLCOM.POLICY_NO
                       T-SMA        = POLSMA.SMA_No    
                       T-RET        = LD_RET
                       T-QS         = CESSION.QsPct
                       T-Sur        = LD_SURP
                       T-FACPct     = (CESSION.FacPct + CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3])
                       T-Cur        = "USD"
                       T-SumInsured = ROUND((POLATM.SI_Amt * TEST_RATE) / LD_RATE,2)
                       T-QShare     = (T-SumInsured *  CESSION.QsPct / 100) 
                       T-Retention  = (T-QShare     * (LD_RET) / 100)
                       T-QShare     = (T-QShare     * (100 - LD_RET) / 100)
                       T-Surplus    = (T-SumInsured *  LD_SURP / 100)
                       T-Fac        = (T-SumInsured * (CESSION.FacPct + CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) / 100) 
                       T-Period     = "From " + STRING(dFrom,"99/99/9999") + " To " + STRING(dTo,"99/99/9999")
                       T-Delete     = "YES".
                  ASSIGN COUNT        = COUNT + 1.
                 RUN SetProgressBar(1).
             END.    
           END.    
        END.
END.

OUTPUT TO C:\IMS\earth.TXT.
FOR EACH T-EQ NO-LOCK:
EXPORT T-EQ.
END.
OUTPUT CLOSE.

DEFINE BUFFER T-EQTOTALS FOR T-EQ.
ASSIGN LD_TotalSI  = 0
       LD_TotalRet = 0
       LD_TotalQS  = 0
       LD_TotalSp  = 0
       LD_TotalFac = 0.
FOR EACH T-EQ  
         USE-INDEX I-INDEX NO-LOCK 
         BREAK BY T-EQ.T-LocCode:
    ASSIGN LD_TotalSI  = LD_TotalSI  + T-EQ.T-SumInsured
           LD_TotalRet = LD_TotalRet + T-EQ.T-Retention
           LD_TotalQS  = LD_TotalQS  + T-EQ.T-QShare
           LD_TotalSp  = LD_TotalSp  + T-EQ.T-Surplus
           LD_TotalFac = LD_TotalFac + T-EQ.T-Fac.
    IF LAST-OF(T-EQ.T-LocCode) THEN DO:
           CREATE T-EQTOTALS.
           ASSIGN T-EQTOTALS.T-LocCode    = T-EQ.T-LocCode
                  T-EQTOTALS.T-Location   = T-EQ.T-Location
                  T-EQTOTALS.T-Cur        = T-EQ.T-Cur
                  T-EQTOTALS.T-SumInsured = LD_TotalSI
                  T-EQTOTALS.T-Retention  = LD_TotalRet
                  T-EQTOTALS.T-QShare     = LD_TotalQS
                  T-EQTOTALS.T-Surplus    = LD_TotalSp                  
                  T-EQTOTALS.T-Fac        = LD_TotalFac
                  T-EQTOTALS.T-Period     = T-EQ.T-Period
                  T-EQTOTALS.T-Delete     = "NO".
           ASSIGN LD_TotalSI  = 0
                  LD_TotalRet = 0
                  LD_TotalQS  = 0
                  LD_TotalSp  = 0
                  LD_TotalFac = 0.
    END.
END.

DEFINE BUFFER T-DELETED FOR T-EQTOTALS.
FOR EACH T-DELETED WHERE T-DELETED.T-Delete = "YES" 
         USE-INDEX I-INDEX 
         BREAK BY T-DELETED.T-LocCode:
    DELETE T-DELETED.
END.

FOR EACH T-EQTOTALS WHERE T-EQTOTALS.T-Delete = "NO" NO-LOCK USE-INDEX I-INDEX
                            BREAK BY T-EQTOTALS.T-LocCode:
    EXPORT STREAM DataStream DELIMITER ","
        T-EQTOTALS.T-Location   
        T-EQTOTALS.T-Cur 
        T-EQTOTALS.T-SumInsured    
        T-EQTOTALS.T-Retention    
        T-EQTOTALS.T-QShare     
        T-EQTOTALS.T-Surplus
        T-EQTOTALS.T-Fac
        T-EQTOTALS.T-Period.
    ASSIGN LI_Nbr   = LI_NBR + 1.
END.


END.  /* DO WITH FRAME */
OUTPUT STREAM DataStream CLOSE.

FOR EACH T-EQ:
  DELETE T-EQ.
END.
FOR EACH T-EQTOTALS:
  DELETE T-EQTOTALS.
END.


IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "EQExp.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "EQExp.xls"
       cXLSCaption = "IMS.2 EarthQuake Exposure"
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
      
   /*IF PB_NRecords MODULO 5 = 0 THEN DO:*/
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
  /* END.*/
      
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


