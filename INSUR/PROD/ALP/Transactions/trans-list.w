&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: 
  Description: 
       Author: 
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\DQ-LOOKUP.i}
{incl\Dialog.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "TRN-LST"
&SCOPED-DEFINE REP_DESC     "Loan, APS, Surrender Transactions"
&SCOPED-DEFINE REP_TABLE    ULPTRANS
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "INSUR\LETTERS\SNA\letters.prl"
&SCOPED-DEFINE PROG_NAME    "TRANS-LIST.W"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "INSUR\LETTERS\SNA\letters.prl"

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
DEF VAR LC_LocType          AS CHAR NO-UNDO.
DEF VAR LC_FromDate         AS CHAR NO-UNDO.
DEF VAR LC_ToDate           AS CHAR NO-UNDO.
DEF VAR LC_Month            AS CHAR NO-UNDO.
/*DEF VAR lc_pol              AS CHAR NO-UNDO.
DEF VAR LI_PIN              AS INT  NO-UNDO.*/
DEF VAR PB_NRecords         AS INT  NO-UNDO.
DEF VAR LC_prod             AS CHAR NO-UNDO.
DEF VAR LC_product          AS CHAR NO-UNDO.
DEFINE STREAM r-stream.
{INSUR\prod\alp\transactions\ALPTRN.I "NEW"}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS SEL-prod LD_FromDate LD_ToDate Btn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS SEL-prod LD_FromDate LD_ToDate Lc_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_FromDate LD_ToDate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print..." 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE Lc_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 90.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 98.4 BY 10.91.

DEFINE VARIABLE SEL-prod AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17 BY 6.67
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     SEL-prod AT ROW 2.52 COL 12.6 HELP
          "Units where User have Access" NO-LABEL
     LD_FromDate AT ROW 2.76 COL 39.6 COLON-ALIGNED DEBLANK 
     LD_ToDate AT ROW 4.52 COL 39.6 COLON-ALIGNED DEBLANK 
     Btn_Print AT ROW 11.05 COL 35.8 HELP
          "Generate Report"
     Btn_Cancel AT ROW 11.05 COL 51.8
     Lc_Status AT ROW 9.71 COL 6.4 NO-LABEL
     RECT-2 AT ROW 1.62 COL 2
     "Scope" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 1.24 COL 3
     "Product" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 1.86 COL 12.8
          FONT 4
     SPACE(79.39) SKIP(10.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Transaction List"
         CANCEL-BUTTON Btn_Cancel.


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
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN Lc_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       SEL-prod:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "HELP-RUN".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Transaction List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Transaction List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Transaction List */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print... */
DO:
   RUN SetProgressBar(0).
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN Generate.
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint...".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-prod Main-Dlg
ON HELP OF SEL-prod IN FRAME Main-Dlg
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  
  
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:LIST-ITEMS
         LH_PARENT:SENSITIVE = no
         LC_RETURN = IF TRIM(LC_Return) = "" THEN "" ELSE LC_RETURN.

  RUN help\Alpprod-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN /*CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW*/
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     ASSIGN SELF:LIST-ITEMS = IF LC_RETURN = "" THEN " " ELSE LC_RETURN
            Lc_prod     = LC_RETURN
            SEL-prod    = ENTRY(1,LC_RETURN).
  END.
  IF LOOKUP("*",LC_RETURN) > 0 THEN DO:
      FOR EACH PRODUCT WHERE PRODUCT.ALPRODUCT NO-LOCK:
          IF CAN-DO(LC_RETURN,PRODUCT.PRODUCT) THEN 
          ASSIGN LC_PROD = LC_PROD + "," + PRODUCT.PRODUCT.
      END.
  END.
  DISPLAY SEL-prod
     WITH FRAME MAIN-dlg. 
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
   
   ASSIGN LD_FromDate = TODAY.
   /*RUN lib\AddMth.p (INPUT-OUTPUT LD_FromDate, 1).*/
   ASSIGN LD_FromDate = DATE(MONTH(LD_FromDate),1,YEAR(LD_FromDate))
          LD_ToDate   = LD_FromDate.
   RUN lib\AddMth.p (INPUT-OUTPUT LD_ToDate, 1).
   ASSIGN LD_ToDate = LD_ToDate - 1.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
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
  DISPLAY SEL-prod LD_FromDate LD_ToDate Lc_Status 
      WITH FRAME Main-Dlg.
  ENABLE SEL-prod LD_FromDate LD_ToDate Btn_Print Btn_Cancel 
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
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR LC_REFERENCES   AS CHAR NO-UNDO.
DEF VAR LI_I            AS INT  NO-UNDO.
DEF VAR LC_ACCKEY       AS CHAR NO-UNDO.
DEF VAR LC_type         AS CHAR NO-UNDO.
DEF VAR ld_sodate       AS DATE NO-UNDO.
DEF VAR LD_SOP          AS DEC  NO-UNDO.
DEF VAR LD_CASHVALUE    AS DEC  NO-UNDO.
DEF VAR LD_AVIALBLE     AS DEC  NO-UNDO.
DEF VAR LC_TRNTYPE      AS CHAR NO-UNDO.
DEF VAR LD_AMOUNT       AS DEC  NO-UNDO.
DEF VAR LL_DO           AS LOG  NO-UNDO.
DEF VAR LC_TYPFLTR      AS CHAR NO-UNDO.
DEF VAR LC_WORK         AS CHAR NO-UNDO.
DEF VAR LC_CUR          AS CHAR NO-UNDO.
DEF VAR LD_LOANFC     AS DEC     NO-UNDO.
DEF VAR LD_ILOANFC    AS DEC     NO-UNDO.
DEF VAR li_day        AS INT     NO-UNDO.
DEF VAR LI_PROD       AS INT     NO-UNDO.

FOR EACH docdet WHERE DOCDET.DocType  = "TRN-" + gc_station:
    DELETE docdet.
END.

RUN lib\lastday.p(LD_ToDate,OUTPUT Li_day).
IF RETURN-VALUE <> "" THEN ASSIGN ld_sodate = DATE(12,31,YEAR(LD_ToDate)).
ELSE ASSIGN ld_sodate = DATE(MONTH(LD_ToDate),li_day,YEAR(LD_ToDate)).

OUTPUT STREAM R-stream TO c:\ims\transactions.txt. 
EXPORT STREAM R-stream DELIMITER "," "From Date" "To Date" "Product" "Policy No" "Effective Date" "Agent" "Annual Premium"
                                     "SOP" "Transaction" "Value Date" "Transaction Date" "Currency" "Amount".
ASSIGN LC_type   = "0"
       LL_DO     = TRUE.
DO WITH FRAME MAIN-DLG:
    DO LI_PROD = 1 TO NUM-ENTRIES(LC_PROD):
        FOR EACH PRODUCT WHERE PRODUCT.PRODUCT = ENTRY(LI_PROD,LC_PROD)
                           AND PRODUCT.ALPRODUCT                  NO-LOCK,
            EACH POLCOM WHERE POLCOM.REC_TYPE = "1"
                          AND POLCOM.PRODUCT = PRODUCT.PRODUCT    NO-LOCK,
            EACH ULPTRANS WHERE ULPTRANS.PIN       = POLCOM.PIN
                            AND ULPTRANS.PRODUCT   = POLCOM.PRODUCT
                            AND ULPTRANS.POLICY_NO = POLCOM.POLICY_NO
                            AND ULPTRANS.Trn_date >= LD_FromDate
                            AND ULPTRANS.Trn_date <= LD_ToDate
                          NO-LOCK
                         BREAK BY POLCOM.POLICY_NO:
            RUN SetProgressBar(1).
            IF INDEX("WL9",ULPTRANS.TRN_TYPE) = 0 THEN ASSIGN LL_DO = NO.
                                                  ELSE ASSIGN LL_DO = YES.
            IF FIRST-OF(POLCOM.POLICY_NO) THEN DO:
                LC_ACCKEY = (TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/").
                RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY, LC_type, ld_sodate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVIALBLE).
            END.
            ASSIGN LC_PRODUCT = PRODUCT.Prod_Desc.
            RUN LIB\GETCYDES.P(POLCOM.CUR_CODE,NO,OUTPUT LC_WORK).
            IF RETURN-VALUE <> "" THEN ASSIGN LC_CUR = "".
                                  ELSE ASSIGN LC_CUR = ENTRY(2,LC_WORK).
            IF LL_DO THEN DO:
                RUN SetProgressBar(1).
                ASSIGN LC_TRNTYPE = (IF ULPTRANS.TRN_TYPE = "W" THEN "APS" ELSE (IF ULPTRANS.TRN_TYPE = "L" THEN "Loan" ELSE "Surrender")).
                       /*LD_AMOUNT  = (ABS(ULPTRANS.Trn_Amount) + ABS(ULPTRANS.TRN_FEES)).*/
                CASE ULPTRANS.Trn_Type:
                    WHEN "9" THEN DO:
                       ASSIGN LD_LOANFC   = DEC(DQ-LOOKUP("LOAN",ULPTRANS.Surr_out_Acc,"0","=|"))
                              LD_ILOANFC  = DEC(DQ-LOOKUP("LOANINT",ULPTRANS.Surr_out_Acc,"0","=|"))
                              LD_LOANFC   = LD_LOANFC + DEC(DQ-LOOKUP("APS",ULPTRANS.Surr_out_Acc,"0","=|"))
                              LD_ILOANFC  = LD_ILOANFC + DEC(DQ-LOOKUP("APSINT",ULPTRANS.Surr_out_Acc,"0","=|"))
                              LD_AMOUNT   = ABS(ULPTRANS.Trn_Amount + ULPTRANS.Trn_Fees + LD_LOANFC + LD_ILOANFC).
                    END.
                    WHEN "L" THEN DO:
                        ASSIGN LD_AMOUNT = (ABS(ULPTRANS.Trn_Amount) /*+ ABS(ULPTRANS.TRN_FEES)*/).
                    END.
                    WHEN "W" THEN DO:
                        ASSIGN LD_AMOUNT = (ABS(ULPTRANS.Trn_Amount) /*+ ABS(ULPTRANS.TRN_FEES)*/).
                    END.
                END CASE.
    
                CREATE DOCDET.
                ASSIGN DOCDET.DocType     = "TRN-" + GC_STATION
                       DOCDET.Pol_SerNo   = POLCOM.POLICY_NO
                       DOCDET.Sub_SerNo   = 0
                       DOCDET.Det_Section = POLCOM.PRODUCT
                       DOCDET.Det_type    = ULPTRANS.TRN_TYPE
                       DOCDET.Det_Seq     = ULPTRANS.PIN
                       DOCDET.Det_Fld1    = LC_Product + "^" + STRING(POLCOM.Inception,"99/99/9999")
                       DOCDET.Det_Fld2    = STRING(ULPTRANS.Trn_date,"99/99/9999") + "^" + STRING(ULPTRANS.TRN_VDate,"99/99/9999")
                       DOCDET.Det_Fld3    = STRING(LD_SOP) 
                       DOCDET.Det_Fld4    = ULPTRANS.TRN_TYPE + "-" + LC_TRNTYPE
                       DOCDET.Det_Fld5    = STRING(LD_AMOUNT) + "^" + LC_CUR
                       DOCDET.Det_Fld6    = STRING(LD_FromDate,"99/99/9999") + "^" + STRING(LD_ToDate,"99/99/9999")
                       DOCDET.Det_Fld7    = STRING(TODAY,"99/99/9999") + "^" + STRING(LD_sodate,"99/99/9999")
                       DOCDET.Det_Fld8    = POLCOM.Agt_Code + "^" + STRING(POLCOM.Anl_Premium)
                       .
                RELEASE DOCDET.
                EXPORT STREAM R-stream DELIMITER "," 
                    STRING(LD_FromDate,"99/99/9999") 
                    STRING(LD_ToDate,"99/99/9999")
                    POLCOM.PRODUCT
                    POLCOM.POLICY_NO
                    STRING(POLCOM.Inception,"99/99/9999")
                    POLCOM.Agt_Code
                    STRING(POLCOM.Anl_Premium,">>>,>>>,>>>,>>9.99<")
                    STRING(LD_SOP,"->>>,>>>,>>>,>>9.99<")
                    LC_TRNTYPE  
                    STRING(ULPTRANS.TRN_VDate,"99/99/9999")
                    STRING(ULPTRANS.Trn_date,"99/99/9999")
                    LC_CUR
                    STRING(LD_AMOUNT,"->>>,>>>,>>>,>>9.99<").
            END.
        END.
    END.
    OUTPUT STREAM r-stream CLOSE.
    /* Set the report parameters: */
    FIND FIRST DOCDET WHERE DOCDET.DocType = "TRN-" + GC_STATION NO-LOCK NO-ERROR.
    IF NOT AVAILABLE DOCDET THEN DO:
        MESSAGE "Nothing To Print!".
        RETURN "".
    END.
    ASSIGN  LC_TYPFLTR = "TRN-" + GC_STATION
            LC_RepLib = {&REP_LIB}
            LC_RepName = {&REP_NAME}
            LC_Title = {&Rep_Desc}
            LC_OtherParameters = ""
            LI_Copies = 0  
            LC_FilterType = "O"
            LC_Filter = "DOCDET.DocType = '" + LC_TYPFLTR + "'" .
        
    RUN util\r-print.w (LC_RepLib, 
                        LC_RepName, 
                        LC_Title, 
                        LC_FilterType, 
                        LC_Filter, 
                        LC_OtherParameters, 
                        LI_Copies).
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
   /*END.*/
      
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
    /* Validation code goes here... If an error is encountered RETURN "ERROR" */
    /* Assign all widgets on the form */
    ASSIGN {&LIST-2}.
    IF LC_PROD = "" THEN ASSIGN LC_PROD = "*".
    IF LD_FromDate = ? OR
       LD_ToDate = ? OR
       LD_ToDate < LD_FromDate THEN DO:
       MESSAGE "Missing or Invalid Data!"SKIP(1) 
               "Correct/Complete form and Retry." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    /*IF MONTH(LD_FromDate) <> MONTH(LD_ToDate) OR
       YEAR(LD_FromDate) <> YEAR(LD_ToDate) THEN DO:
       MESSAGE "From & To Dates must belong to Same Month of Year!"SKIP(1) 
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.*/
    ASSIGN LC_Month    = ENTRY(MONTH(LD_FromDate), {incl\Months.i}) + ", " +
                         STRING(YEAR(LD_FromDate), "9999")
           LC_FromDate = STRING(LD_FromDate,"99/99/9999")
           LC_FromDate = SUBSTR(LC_FromDate,4,3) + 
                         SUBSTR(LC_FromDate,1,3) +
                         SUBSTR(LC_FromDate,7,4)
           LC_ToDate   = STRING(LD_ToDate,"99/99/9999")
           LC_ToDate   = SUBSTR(LC_ToDate,4,3) + 
                         SUBSTR(LC_ToDate,1,3) +
                         SUBSTR(LC_ToDate,7,4).
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

