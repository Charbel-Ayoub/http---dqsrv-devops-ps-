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
&SCOPED-DEFINE REP_DESC     "SUBFYL"
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "D-ColLife.W"
&SCOPED-DEFINE REP_TEMP     "PayCol.XLS"

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}

/* Local Variable Definitions ---                                       */
DEF VAR LD_MIN        AS DEC  NO-UNDO.
DEF VAR LC_MODE       AS CHAR NO-UNDO.
DEF VAR LD_DATE       AS DATE NO-UNDO.
DEF VAR dFrom         AS DATE NO-UNDO.
DEF VAR dTo           AS DATE NO-UNDO.
DEF VAR LC_CODE       AS CHAR NO-UNDO.
DEF VAR LC_DESC       AS CHAR NO-UNDO.
DEF VAR LC_Mois       AS CHAR NO-UNDO.
DEF VAR Li            AS INT  NO-UNDO.
DEF VAR LD_RATE       AS DEC  NO-UNDO.
DEF VAR count         AS INT  NO-UNDO.
DEF VAR LI_LastDay    AS INT  NO-UNDO.
DEF VAR LI_Work       AS INT  NO-UNDO.
DEF VAR dFrom-1       AS DATE NO-UNDO.
DEF VAR dTo-1         AS DATE NO-UNDO.
DEF VAR fl-code       AS CHAR NO-UNDO.
DEF VAR fl-code2      AS CHAR NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-Payment
FIELD T-Collector    AS CHAR 
FIELD T-ColName      AS CHAR 
FIELD T-Pin          AS INT 
FIELD T-PinName      AS CHAR 
FIELD T-Product      AS CHAR 
FIELD T-Policy       AS INT  
FIELD T-EndorsNo     AS INT 
FIELD T-Branch       AS CHAR 
FIELD T-Cur          AS CHAR 
FIELD T-Paid         AS DEC 
FIELD T-Part1        AS DEC 
FIELD T-Com1         AS DEC 
FIELD T-Com          AS DEC 
FIELD T-PayDate      AS CHAR 
INDEX I-INDEX        
      T-Collector    ASCENDING
      T-Cur          ASCENDING
      T-Pin          ASCENDING
      T-Product      ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print CmbMnt1 CmbY1 Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS CmbMnt1 CmbY1 LC_Status 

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

DEFINE VARIABLE CmbMnt1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "As At" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 11.4 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 81.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 3.48.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print AT ROW 2.14 COL 85.6 HELP
          "Generate Report"
     CmbMnt1 AT ROW 2.91 COL 18.8 COLON-ALIGNED
     CmbY1 AT ROW 2.95 COL 39 COLON-ALIGNED NO-LABEL
     Btn_Cancel AT ROW 3.76 COL 85.6
     LC_Status AT ROW 5.76 COL 2.4 NO-LABEL
     RECT-2 AT ROW 1.62 COL 2.6
     SPACE(17.79) SKIP(1.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Payments For Collector"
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
ON END-ERROR OF FRAME Main-Dlg /* Payments For Collector */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Payments For Collector */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Payments For Collector */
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
   FIND FIRST SYSENV NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
     ASSIGN fl-code = "".
     FIND CODES WHERE  CODES.Tbl_Name = "_COLLECTORS" 
                    AND  CODES.Code   = "1000" NO-LOCK NO-ERROR .
     IF AVAIL CODES THEN ASSIGN fl-code  = CODES.Frn_Full
                                fl-code2 = CODES.Arb_Full.
   RUN enable_UI.
   RUN INIT.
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
  DISPLAY CmbMnt1 CmbY1 LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print CmbMnt1 CmbY1 Btn_Cancel 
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
DO WITH FRAME {&frame-name}:
    def var ll_on_net   as log  no-undo init false.
    DEF VAR i           AS INT  NO-UNDO.
    def var lc_pin      as char no-undo.
    def var lc_col      as char no-undo.
    def var lc_code     as char no-undo.
    def var lc_cur      as char no-undo.
    def var Ld_Com      as dec  no-undo.
    def var Ld_per1     as dec  no-undo.
    def var Ld_per2     as dec  no-undo.
    def var li_limitmin as int  no-undo.
    def var li_limitmax as int  no-undo.
    def var ld_paid     as dec  no-undo.
    def var ld_part1    as dec  no-undo.
    def var ld_com1     as dec  no-undo.
    def var ll_enc_vie  as log  no-undo.
    def var ll_enc_h17  as log  no-undo.
    def var ll_enc_c53  as log  no-undo.
    def var ll_enc_i50  as log  no-undo.
    def var LI_NbrI     as INT  no-undo.
    DEF VAR ScrD1               AS CHAR     NO-UNDO.
    DEF VAR ScrD2               AS CHAR     NO-UNDO. 
    DEF VAR X                   AS CHAR     NO-UNDO.
    DEF VAR Y                   AS DATE     NO-UNDO.
    DEF VAR D1                  AS CHAR     NO-UNDO.
    DEF VAR D2                  AS CHAR     NO-UNDO.
    DEF VAR LC_FileName  AS CHAR NO-UNDO.
  /**********Header*********************/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "COLLIFEH.TXT".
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


     Run lib\lastdate.p (cmbmnt1:lookup(cmbmnt1:screen-value),input integer(cmby1:screen-value), output Y).
     Assign ScrD1      = "01/" + string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + (cmby1:screen-value)
            ScrD2      = string(Day(y),"99") + "/" + string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + (cmby1:screen-value).
     ASSIGN DFROM = DATE(ScrD1)
            DTO   = DATE(ScrD2).

     ASSIGN dFrom-1   = dFrom.
     RUN lib\SubMth.p (INPUT-OUTPUT dFrom-1, 1).
     Run lib\lastdate.p (month(dFrom-1),YEAR(dFrom-1), output dTo-1).
     
/*request#7879 by christi*/
     DO i = 1 TO NUM-ENTRIES(fl-code):
          For Each Unpaid WHERE UNPAID.Prm_Status = "P" 
                            AND UNPAID.CollectorCode = ENTRY(i,fl-code)      
                            AND UNPAID.ReferCode =  "pol#"
                            AND (UNPAID.PaidDate >= dFrom AND UNPAID.PaidDate <= dTo) NO-LOCK,

        Each Subfyl  where Subfyl.Sub_Serno = Unpaid.Serial no-lock,
        Each Product where Product.Product  = Unpaid.Product no-lock,
        Each Persons where Persons.Pin     = Unpaid.pin no-lock,
        Each Collector where COLLECTOR.Col_Code = unpaid.CollectorCode OR COLLECTOR.Col_Code = SUBSTR(unpaid.CollectorCode,2,4) no-lock,
        Each Currency  where Currency.cur_code = UNPAID.Cur_Code no-lock:
        RUN SetProgressBar(1).


             ASSIGN LL_ENC_VIE = FALSE
                    LL_ENC_H17 = FALSE
                    LL_ENC_I50 = FALSE
                    LL_ENC_C53 = FALSE.

             IF COLLECTOR.Col_Code = "C053" AND (SUBSTR(PRODUCT.PRODUCT,1,1) = "K" OR PRODUCT.PRODUCT = "VE") THEN
                ASSIGN LL_ENC_C53 = TRUE.
             ELSE IF COLLECTOR.Col_Code = "H017" THEN
                ASSIGN LL_ENC_H17 = TRUE.
             ELSE IF COLLECTOR.Col_Code = "$SAD" THEN
                ASSIGN LL_ENC_I50 = TRUE.
             ELSE IF COLLECTOR.Col_Code <> "C053" AND LOOKUP(BR_CODE,"H,K,L,P,A") > 0 THEN
               ASSIGN LL_ENC_VIE = TRUE.


             IF LL_ENC_VIE OR LL_ENC_H17 OR LL_ENC_C53 OR LL_ENC_I50  THEN DO:   
                 Assign lc_pin  = PERSONS.FirstName + " " + PERSONS.Family
                        ld_paid = UNPAID.TotalFC /** (if ll_on_net then (subfyl.fc_net / subfyl.fc_total) else 1)*/.

                 ASSIGN LC_CODE = COLLECTOR.Col_Code.

                 RUN lib\GetPName.p (collector.Pin, no, OUTPUT LC_Col).

                 RUN lib\GetCYDes.p (Currency.Cur_code + "0", no, OUTPUT Lc_Cur).
                 LC_CUR = ENTRY(2,LC_CUR).

                 IF LOOKUP(PRODUCT.BR_CODE,"P,H,K,L,A") > 0 THEN DO:
                    IF LL_ENC_C53 THEN DO:
                       ASSIGN  LI_LimitMin = 999999999
                               LI_LimitMax = 999999999           
                               LD_PER1 = 0.04
                               LD_PER2 = 0.04.
                    END.          
                    IF LL_ENC_I50 THEN DO:
                       ASSIGN  LI_LimitMin = 999999999
                               LI_LimitMax = 999999999           
                               LD_PER1 = 0.01
                               LD_PER2 = 0.01.
                    END.          
                    IF LL_ENC_H17 THEN DO:
                       IF Currency.Cur_code = "01" THEN ASSIGN LI_LimitMin = 100 * 1507 
                                                               LI_LimitMax = 300 * 1507.
                                                   ELSE ASSIGN LI_LimitMin = 100 
                                                               LI_LimitMax = 300.
                       ASSIGN  LD_PER1 = 0.03
                               LD_PER2 = 0.005.                                        
                    END.
                    IF LL_ENC_VIE THEN DO:
                       IF Currency.Cur_code = "01" THEN ASSIGN LI_LimitMin = 150 * 1507 
                                                               LI_LimitMax = 1000 * 1507.
                                                   ELSE ASSIGN LI_LimitMin = 150 
                                                               LI_LimitMax = 1000.
                       ASSIGN  LD_PER1 = 0.0325
                               LD_PER2 = 0.01.                                        
                    END.
                 END.               
                 ELSE DO:
                    IF Currency.Cur_code = "01" THEN ASSIGN LI_LimitMin = 100 * 1507 
                                                            LI_LimitMax = 300 * 1507.
                                                ELSE ASSIGN LI_LimitMin = 100 
                                                            LI_LimitMax = 300.

                    ASSIGN LD_PER1 = 0.015
                           LD_PER2 = 0.003.
                 END.          

                 IF ld_paid >= LI_LimitMax THEN                                       
                    ASSIGN LD_COM   = (LI_LimitMin * LD_PER1) + ((LI_LimitMax - LI_LimitMin) * LD_PER2)
                           LD_COM1  = (LI_LimitMin * LD_PER1)
                           LD_PART1 = LI_LimitMin.
                 ELSE IF ld_paid <= LI_LimitMin THEN                                       
                    ASSIGN LD_COM   = (LD_Paid * LD_PER1)
                           LD_COM1  = LD_COM   
                           LD_PART1 = LD_Paid.
                 ELSE
                    ASSIGN LD_COM   = (LI_LimitMin * LD_PER1) + ((ld_paid - LI_LimitMin) * LD_PER2)
                           LD_COM1  = (LI_LimitMin * LD_PER1) 
                           LD_PART1 = LI_LimitMin.
                   CREATE T-Payment.
                   ASSIGN T-Collector = LC_Code
                          T-ColName   = LC_Col
                          T-Pin       = UNPAID.Pin
                          T-PinName   = LC_Pin
                          T-Product   = SUBFYL.Product
                          T-Policy    = SUBFYL.Policy_no
                          T-EndorsNo  = SUBFYL.Endors_No
                          T-Branch    = PRODUCT.BR_CODE
                          T-Cur       = lc_cur
                          T-Paid      = ld_paid
                          T-Part1     = LD_PART1
                          T-Com1      = LD_COM1
                          T-Com       = LD_COM
                          T-PayDate   = string(month(UNPAID.PAIDDATE),"99") + "/" + string(day(UNPAID.PAIDDATE),"99") + "/" + string(year(UNPAID.PAIDDATE),"9999").
            
             END.
    END.
END. /*Request#7879*/
RUN GenerateI050.
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "ColLife.TXT"
       LI_NbrI = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    export  STREAM DataStream 
            "Col"       
            "Name"
            "Pin"
            "Payer"
            "Prd"
            "Policy No"
            "Endors No"
            "Br"
            "Cur."
            "Paid Amount"
            "Paid 1st Part"
            "Coll.1st Part"
            "Collection Fees"
            "Payment Date". 
    ASSIGN LI_NbrI   = LI_NBRI + 1.

FOR EACH T-Payment NO-LOCK:

        export STREAM DataStream
                T-Collector
                T-ColName  
                T-Pin      
                T-PinName  
                T-Product  
                T-Policy   
                T-EndorsNo 
                T-Branch   
                T-Cur      
                T-Paid     
                T-Part1    
                T-Com1     
                T-Com      
                T-PayDate.
        ASSIGN LI_NbrI   = LI_NBRI + 1.
  end.

OUTPUT STREAM DataStream CLOSE.
END. /***END fRAME */



IF LL_Halted THEN RETURN "".
ASSIGN LI_NBRI = (IF LI_NBRI = 0 then 1 else LI_NBRI)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBRI,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "ColLife.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "ColLife.xls"
       cXLSCaption = "IMS.2 Payment For Collector"
       iXLSSetupSheet = 1
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.
FOR EACH T-PAYMENT:
  DELETE T-PAYMENT.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate-old Main-Dlg 
PROCEDURE Generate-old :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME {&frame-name}:
    def var ll_on_net   as log  no-undo init false.

    def var lc_pin      as char no-undo.
    def var lc_col      as char no-undo.
    def var lc_code     as char no-undo.
    def var lc_cur      as char no-undo.
    def var Ld_Com      as dec  no-undo.
    def var Ld_per1     as dec  no-undo.
    def var Ld_per2     as dec  no-undo.
    def var li_limitmin as int  no-undo.
    def var li_limitmax as int  no-undo.
    def var ld_paid     as dec  no-undo.
    def var ld_part1    as dec  no-undo.
    def var ld_com1     as dec  no-undo.
    def var ll_enc_vie  as log  no-undo.
    def var ll_enc_h17  as log  no-undo.
    def var ll_enc_c53  as log  no-undo.
    def var ll_enc_i50  as log  no-undo.
    def var LI_NbrI     as INT  no-undo.
    DEF VAR ScrD1               AS CHAR     NO-UNDO.
    DEF VAR ScrD2               AS CHAR     NO-UNDO. 
    DEF VAR X                   AS CHAR     NO-UNDO.
    DEF VAR Y                   AS DATE     NO-UNDO.
    DEF VAR D1                  AS CHAR     NO-UNDO.
    DEF VAR D2                  AS CHAR     NO-UNDO.
    DEF VAR LC_FileName  AS CHAR NO-UNDO.
  /**********Header*********************/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "COLLIFEH.TXT".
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


     Run lib\lastdate.p (cmbmnt1:lookup(cmbmnt1:screen-value),input integer(cmby1:screen-value), output Y).
     Assign ScrD1      = "01/" + string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + (cmby1:screen-value)
            ScrD2      = string(Day(y),"99") + "/" + string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + (cmby1:screen-value).
     ASSIGN DFROM = DATE(ScrD1)
            DTO   = DATE(ScrD2).

     ASSIGN dFrom-1   = dFrom.
     RUN lib\SubMth.p (INPUT-OUTPUT dFrom-1, 1).
     Run lib\lastdate.p (month(dFrom-1),YEAR(dFrom-1), output dTo-1).

    For Each CflowTrn where CFLOWTRN.CFDate >=  dFrom 
                     AND CFLOWTRN.CFDate <= Dto no-lock,
        Each CflowStl where CflowStl.CfYear = CflowTrn.CfYear and CflowStl.CfDocNo = CflowTrn.CfDocNo
                            and CflowStl.ReferCode = "Pol#" no-lock,
        Each Unpaid where UNPAID.ReferCode = CflowStl.ReferCode
                      AND UNPAID.SerialNo = CflowStl.SerialNo
                      AND (lookup(UNPAID.CollectorCode,fl-code) > 0 ) 
                      AND UNPAID.Prm_Status = "P" no-lock,
        Each Subfyl  where Subfyl.Sub_Serno = Unpaid.Serial no-lock,
        Each Product where Unpaid.Product  = Product.Product no-lock,
        Each Persons where Persons.Pin     = Unpaid.pin no-lock,
        Each Collector where COLLECTOR.Col_Code = unpaid.CollectorCode OR COLLECTOR.Col_Code = SUBSTR(unpaid.CollectorCode,2,4) no-lock,
        Each Currency  where Currency.cur_code = UNPAID.Cur_Code no-lock:

        RUN SetProgressBar(1).


             ASSIGN LL_ENC_VIE = FALSE
                    LL_ENC_H17 = FALSE
                    LL_ENC_I50 = FALSE
                    LL_ENC_C53 = FALSE.

             IF COLLECTOR.Col_Code = "C053" AND (SUBSTR(PRODUCT.PRODUCT,1,1) = "K" OR PRODUCT.PRODUCT = "VE") THEN
                ASSIGN LL_ENC_C53 = TRUE.
             ELSE IF COLLECTOR.Col_Code = "H017" THEN
                ASSIGN LL_ENC_H17 = TRUE.
             ELSE IF COLLECTOR.Col_Code = "$SAD" THEN
                ASSIGN LL_ENC_I50 = TRUE.
             ELSE IF COLLECTOR.Col_Code <> "C053" AND LOOKUP(BR_CODE,"H,K,L,P,A") > 0 THEN
               ASSIGN LL_ENC_VIE = TRUE.


             IF LL_ENC_VIE OR LL_ENC_H17 OR LL_ENC_C53 OR LL_ENC_I50  THEN DO:   
                 Assign lc_pin  = PERSONS.FirstName + " " + PERSONS.Family
                        ld_paid = UNPAID.TotalFC /** (if ll_on_net then (subfyl.fc_net / subfyl.fc_total) else 1)*/.

                 ASSIGN LC_CODE = COLLECTOR.Col_Code.

                 RUN lib\GetPName.p (collector.Pin, no, OUTPUT LC_Col).

                 RUN lib\GetCYDes.p (Currency.Cur_code + "0", no, OUTPUT Lc_Cur).
                 LC_CUR = ENTRY(2,LC_CUR).

                 IF LOOKUP(PRODUCT.BR_CODE,"P,H,K,L,A") > 0 THEN DO:
                    IF LL_ENC_C53 THEN DO:
                       ASSIGN  LI_LimitMin = 999999999
                               LI_LimitMax = 999999999           
                               LD_PER1 = 0.04
                               LD_PER2 = 0.04.
                    END.          
                    IF LL_ENC_I50 THEN DO:
                       ASSIGN  LI_LimitMin = 999999999
                               LI_LimitMax = 999999999           
                               LD_PER1 = 0.01
                               LD_PER2 = 0.01.
                    END.          
                    IF LL_ENC_H17 THEN DO:
                       IF Currency.Cur_code = "01" THEN ASSIGN LI_LimitMin = 100 * 1507 
                                                               LI_LimitMax = 300 * 1507.
                                                   ELSE ASSIGN LI_LimitMin = 100 
                                                               LI_LimitMax = 300.
                       ASSIGN  LD_PER1 = 0.03
                               LD_PER2 = 0.005.                                        
                    END.
                    IF LL_ENC_VIE THEN DO:
                       IF Currency.Cur_code = "01" THEN ASSIGN LI_LimitMin = 150 * 1507 
                                                               LI_LimitMax = 1000 * 1507.
                                                   ELSE ASSIGN LI_LimitMin = 150 
                                                               LI_LimitMax = 1000.
                       ASSIGN  LD_PER1 = 0.0325
                               LD_PER2 = 0.01.                                        
                    END.
                 END.               
                 ELSE DO:
                    IF Currency.Cur_code = "01" THEN ASSIGN LI_LimitMin = 100 * 1507 
                                                            LI_LimitMax = 300 * 1507.
                                                ELSE ASSIGN LI_LimitMin = 100 
                                                            LI_LimitMax = 300.

                    ASSIGN LD_PER1 = 0.015
                           LD_PER2 = 0.003.
                 END.          

                 IF ld_paid >= LI_LimitMax THEN                                       
                    ASSIGN LD_COM   = (LI_LimitMin * LD_PER1) + ((LI_LimitMax - LI_LimitMin) * LD_PER2)
                           LD_COM1  = (LI_LimitMin * LD_PER1)
                           LD_PART1 = LI_LimitMin.
                 ELSE IF ld_paid <= LI_LimitMin THEN                                       
                    ASSIGN LD_COM   = (LD_Paid * LD_PER1)
                           LD_COM1  = LD_COM   
                           LD_PART1 = LD_Paid.
                 ELSE
                    ASSIGN LD_COM   = (LI_LimitMin * LD_PER1) + ((ld_paid - LI_LimitMin) * LD_PER2)
                           LD_COM1  = (LI_LimitMin * LD_PER1) 
                           LD_PART1 = LI_LimitMin.
           CREATE T-Payment.
           ASSIGN T-Collector = LC_Code
                  T-ColName   = LC_Col
                  T-Pin       = UNPAID.Pin
                  T-PinName   = LC_Pin
                  T-Product   = SUBFYL.Product
                  T-Policy    = SUBFYL.Policy_no
                  T-EndorsNo  = SUBFYL.Endors_No
                  T-Branch    = PRODUCT.BR_CODE
                  T-Cur       = lc_cur
                  T-Paid      = ld_paid
                  T-Part1     = LD_PART1
                  T-Com1      = LD_COM1
                  T-Com       = LD_COM
                  T-PayDate   = string(month(CFLOWTRN.CFDate),"99") + "/" + string(day(CFLOWTRN.CFDate),"99") + "/" + string(year(CFLOWTRN.CFDate),"9999").

     END.
    END.
RUN GenerateI050.
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "ColLife.TXT"
       LI_NbrI = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    export  STREAM DataStream 
            "Col"       
            "Name"
            "Pin"
            "Payer"
            "Prd"
            "Policy No"
            "Endors No"
            "Br"
            "Cur."
            "Paid Amount"
            "Paid 1st Part"
            "Coll.1st Part"
            "Collection Fees"
            "Payment Date". 
    ASSIGN LI_NbrI   = LI_NBRI + 1.

FOR EACH T-Payment NO-LOCK:

        export STREAM DataStream
                T-Collector
                T-ColName  
                T-Pin      
                T-PinName  
                T-Product  
                T-Policy   
                T-EndorsNo 
                T-Branch   
                T-Cur      
                T-Paid     
                T-Part1    
                T-Com1     
                T-Com      
                T-PayDate.
        ASSIGN LI_NbrI   = LI_NBRI + 1.
  end.

OUTPUT STREAM DataStream CLOSE.
END. /***END fRAME */



IF LL_Halted THEN RETURN "".
ASSIGN LI_NBRI = (IF LI_NBRI = 0 then 1 else LI_NBRI)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBRI,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "ColLife.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "ColLife.xls"
       cXLSCaption = "IMS.2 Payment For Collector"
       iXLSSetupSheet = 1
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.
FOR EACH T-PAYMENT:
  DELETE T-PAYMENT.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateI050 Main-Dlg 
PROCEDURE GenerateI050 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME {&frame-name}:
def var ll_on_net   as log  no-undo init false.
def var lc_pin      as char no-undo.
def var lc_col      as char no-undo.
def var lc_code     as char no-undo.
def var lc_cur      as char no-undo.
def var Ld_Com      as dec  no-undo.
def var Ld_per1     as dec  no-undo.
def var Ld_per2     as dec  no-undo.
def var li_limitmin as int  no-undo.
def var li_limitmax as int  no-undo.
def var ld_paid     as dec  no-undo.
def var ld_part1    as dec  no-undo.
def var ld_com1     as dec  no-undo.

        FOR Each Unpaid where UNPAID.Prm_Status = "P" AND UNPAID.Agt_Code = Fl-Code2
                              AND UNPAID.ReferCode = "POL#" no-lock,
            Each Subfyl  where Subfyl.Sub_Serno = Unpaid.Serial no-lock,
            Each Product where Product.Product  = Unpaid.Product no-lock,
            Each Persons where Persons.Pin     = Unpaid.pin no-lock,
            Each Currency  where Currency.cur_code = UNPAID.Cur_Code no-lock:
            
            
            IF (UNPAID.PaidDate   >=   DFrom 
              AND UNPAID.PaidDate <=   DTo ) 
              /* OR (SUBFYL.Pay_Mode = "k" AND UNPAID.PaidDate >=  DFrom-1 
                                   AND UNPAID.PaidDate <=  DTO-1 ) */ THEN DO:
            RUN SetProgressBar(1).   
                    Assign lc_pin  = PERSONS.FirstName + " " + PERSONS.Family
                           ld_paid = UNPAID.TotalFC /** (if ll_on_net then (subfyl.fc_net / subfyl.fc_total) else 1)*/.
                      
                   
                        FIND AGENTS WHERE AGENTS.Agt_Code = UNPAID.AGT_CODE NO-LOCK NO-ERROR.
                        IF AVAILABLE AGENTS THEN RUN lib\GetPName.p (AGENTS.PIN, no, OUTPUT LC_Col).
                            ASSIGN LC_CODE = UNPAID.AGT_CODE.
        
                    RUN lib\GetCYDes.p (Currency.Cur_code + "0", no, OUTPUT Lc_Cur).
                    LC_CUR = ENTRY(2,LC_CUR).
                    
                    ASSIGN  LI_LimitMin = 999999999
                            LI_LimitMax = 999999999           
                            LD_PER1 = 0.01
                            LD_PER2 = 0.01.
                                                            
                    IF ld_paid >= LI_LimitMax THEN                                       
                       ASSIGN LD_COM   = (LI_LimitMin * LD_PER1) + ((LI_LimitMax - LI_LimitMin) * LD_PER2)
                              LD_COM1  = (LI_LimitMin * LD_PER1)
                              LD_PART1 = LI_LimitMin.
                    ELSE IF ld_paid <= LI_LimitMin THEN                                       
                       ASSIGN LD_COM   = (LD_Paid * LD_PER1)
                              LD_COM1  = LD_COM   
                              LD_PART1 = LD_Paid.
                    ELSE
                       ASSIGN LD_COM   = (LI_LimitMin * LD_PER1) + ((ld_paid - LI_LimitMin) * LD_PER2)
                              LD_COM1  = (LI_LimitMin * LD_PER1) 
                              LD_PART1 = LI_LimitMin.                     
            
                    CREATE T-Payment.
                    ASSIGN T-Collector = LC_Code
                           T-ColName   = LC_Col
                           T-Pin       = UNPAID.Pin
                           T-PinName   = LC_Pin
                           T-Product   = Unpaid.Product  
                           T-Policy    = Unpaid.Policy_No
                           T-EndorsNo  = SUBFYL.Endors_No
                           T-Branch    = PRODUCT.BR_CODE 
                           T-Cur       = lc_cur
                           T-Paid      = ld_paid
                           T-Part1     = LD_PART1
                           T-Com1      = LD_COM1
                           T-Com       = LD_COM
                           T-PayDate   = string(month(UNPAID.PaidDate),"99") + "/" + string(day(UNPAID.PaidDate),"99") + "/" + string(year(UNPAID.PaidDate),"9999").
              END. /* IF PAY_MODE */
      END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Init Main-Dlg 
PROCEDURE Init :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:

   lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".
   Assign CmbMnt1:list-items = LC_Mois.
      ASSIGN CmbY1:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3) + "," + string(year(today) - 4) + "," + string(year(today) - 5) + "," + string(year(today) - 6).
          
   Assign Cmbmnt1:screen-value = Cmbmnt1:entry (1)
          Cmby1:screen-value  = Cmby1:entry (1)          
          Cmbmnt1:screen-value = 
       (IF Month(today) = 1 THEN Cmbmnt1:entry (12) ELSE Cmbmnt1:entry (MONTH(today))).
   
END.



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
      
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
      
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

