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
{INSUR\prod\alp\transactions\ALPTRN.I NEW}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME      "ExceptionLoan-LST"
&SCOPED-DEFINE REP_NAME1     "Loan-LST"
&SCOPED-DEFINE REP_DESC      "Exception loan"
&SCOPED-DEFINE REP1_DESC     "Available for Loan "
&SCOPED-DEFINE REP_SCOPE     T           /* Table */
&SCOPED-DEFINE REP_TYPE      "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH    0
&SCOPED-DEFINE PAGE_LENGTH   0
&SCOPED-DEFINE PATH_NAME     "INSUR\LETTERS\SNA\letters.prl"
&SCOPED-DEFINE PROG_NAME     "inv-loan.W"
&SCOPED-DEFINE REP_TEMP      ""
&SCOPED-DEFINE REP_LIB       "INSUR\LETTERS\SNA\letters.prl"
&SCOPED-DEFINE DOCUMENTS-DIR "_DOCUMENTS-DIR"

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
DEF VAR LC_LocType          AS CHAR NO-UNDO.
DEF VAR LC_FromDate         AS CHAR NO-UNDO.
DEF VAR LC_Month            AS CHAR NO-UNDO.
DEF VAR LC_prod             AS CHAR NO-UNDO.
DEF VAR LC_product          AS CHAR NO-UNDO.
DEF VAR LC_ACCKEY           AS CHAR NO-UNDO.
DEF VAR LC_RETURN           AS CHAR NO-UNDO.
DEF VAR LC_Data             AS CHAR NO-UNDO.
DEF VAR c_systempath        AS CHAR NO-UNDO.
DEF VAR DirName             AS CHAR NO-UNDO.
DEF VAR LC_Action           AS CHAR INITIAL "Exception" NO-UNDO.
DEF VAR LC_acc              AS CHAR NO-UNDO.         
DEF VAR LC_type             AS CHAR NO-UNDO.

DEF VAR ll_started          AS LOG  NO-UNDO.

DEF VAR PB_NRecords         AS INT  NO-UNDO.
DEF VAR LI_PolSerno         AS INT  NO-UNDO.

DEF VAR LD_CASHVALUE        AS DEC  NO-UNDO.
DEF VAR LD_AVAILABLE        AS DEC  NO-UNDO.
DEF VAR LD_SOP              AS DEC  NO-UNDO.

/* G. Farah */
/* Defining Temporary Tables */
DEFINE STREAM T-stream.
DEF TEMP-TABLE T-temp 
    FIELD polcom             LIKE POLCOM.Policy_No
    FIELD prod_Desc          LIKE PRODUCT.product
    FIELD Cur_Code           LIKE POLCOM.Cur_Code
    FIELD fromDate           AS CHAR
    FIELD CashValue          AS DEC
    FIELD ld_loantaken       AS DEC
    FIELD LD_PrmValue        AS DEC  
    FIELD LoanAvailable      AS DEC.

DEFINE TEMP-TABLE T-TEMP1
       FIELD PolSerNo        AS INT
       FIELD PrdName         AS CHAR
       FIELD PolNmb          AS INT 
       FIELD AgntName        AS CHAR 
       FIELD AgntCode        AS CHAR 
       FIELD LoanAmt         AS DEC 
       FIELD Email           AS CHAR 
       FIELD MobileNmb       AS CHAR
       FIELD Currency        AS CHAR
       FIELD PolHldrPin      AS INT
       FIELD PolHldrName     AS CHAR
       INDEX PolSerNo IS PRIMARY PolserNo ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Radio_ExpLoan btntext SEL-prod LD_FromDate ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Radio_ExpLoan SEL-prod LD_FromDate ~
Lc_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_FromDate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON btntext 
     LABEL "Print..." 
     SIZE 13.8 BY 1.14.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE Lc_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68.2 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "As at" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Radio_ExpLoan AS CHARACTER INITIAL "Exception" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Exception List", "Exception",
"Loan List", "Loan"
     SIZE 18.6 BY 3 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.6 BY 11.24.

DEFINE VARIABLE SEL-prod AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17 BY 6.67
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Radio_ExpLoan AT ROW 2.48 COL 29 NO-LABEL
     btntext AT ROW 10.76 COL 6.4
     SEL-prod AT ROW 2.52 COL 6.4 HELP
          "Units where User have Access" NO-LABEL
     LD_FromDate AT ROW 1.38 COL 55.8 COLON-ALIGNED DEBLANK 
     Btn_Cancel AT ROW 10.76 COL 25
     Lc_Status AT ROW 9.62 COL 6.4 NO-LABEL
     RECT-2 AT ROW 1.14 COL 2.8
     "Scope" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 1.14 COL 5
     "Product" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 1.86 COL 12.8
          FONT 4
     SPACE(53.79) SKIP(10.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Exception Loan..."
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
ON END-ERROR OF FRAME Main-Dlg /* Exception Loan... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Exception Loan... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Exception Loan... */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btntext
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btntext Main-Dlg
ON CHOOSE OF btntext IN FRAME Main-Dlg /* Print... */
/* G. Farah */
DO: 
    RUN SetProgressBar(0).

    /* If Exception Loan List */
    IF Radio_ExpLoan = "Exception" THEN DO:
    
        DEF VAR LC_String   AS CHAR NO-UNDO.
        DEF VAR LI_i        AS INT  NO-UNDO.
        DEF VAR LL_Flag     AS LOG  NO-UNDO.
        DEF VAR cdelimiter  AS CHAR INIT "|" NO-UNDO.
    
        IF SUBSTR(ENTRY(1,LC_Return),1,1) = "!" THEN DO:
           FOR EACH PRODUCT WHERE PRODUCT.ALPRODUCT NO-LOCK:
               ASSIGN LL_Flag = TRUE.
               DO LI_i = 1 TO NUM-ENTRIES(LC_Return) - 1:
                   IF substr(entry(LI_i,LC_Return),2) = PRODUCT.PRODUCT THEN DO:
                      ASSIGN LL_FLAG = FALSE.
                   END.
               END.
               IF LL_FLAG THEN ASSIGN LC_string = LC_string + PRODUCT.product + ",".
           END.
        END.
        /* Check If Not All Products */
        ELSE IF SUBSTR(ENTRY(1,LC_Return),1,1) <> "*" THEN DO:
           FOR EACH PRODUCT WHERE PRODUCT.ALPRODUCT NO-LOCK:
               ASSIGN LL_Flag = FALSE.
               DO LI_i = 1 TO NUM-ENTRIES(LC_Return):
                   IF entry(LI_i,LC_Return) = PRODUCT.PRODUCT THEN DO:
                      ASSIGN LL_FLAG = TRUE.
                   END.
               END.
               IF LL_FLAG THEN ASSIGN LC_string = LC_string + PRODUCT.product + ",".
           END.
        END.
        /* If All Products (*) */
        ELSE DO:
           FOR EACH PRODUCT WHERE PRODUCT.ALPRODUCT NO-LOCK:
              ASSIGN LC_string = LC_string + PRODUCT.product + ",".
           END.
        END.
        IF LC_string <> "" THEN DO:
               RUN generate(INPUT LC_String).
               RUN PrintRep(INPUT LC_String). 
               RUN EXPORT_txt(INPUT LC_String). 
               ASSIGN LC_status:SCREEN-VALUE IN FRAME MAIN-dlg = "File was dumped under " + c_systempath + "\StateOfPortfolio.txt".
        END.
    END.
    /* If Loan List */
    ELSE IF Radio_ExpLoan = "Loan" THEN DO:
        
        RUN ValidateForm.
        IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

        RUN GenerateLoan.
        RUN DumpRecs.

        FIND FIRST T-TEMP1 NO-LOCK NO-ERROR.
            IF AVAIL T-TEMP1 THEN
                ASSIGN LC_Status:SCREEN-VALUE = "Generated Report: " + {&REP1_DESC}.
            ELSE
                ASSIGN LC_Status:SCREEN-VALUE = "No Records Generated!".
        RUN PrintRepLoan.  

        ASSIGN LC_Work = "Generated Report: " + {&REP1_DESC}.
        APPLY "ENTRY" TO BTN_CANCEL.

        RUN SysLog IN DQ-LIB1 (LC_Work).
    END.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate Main-Dlg
ON LEAVE OF LD_FromDate IN FRAME Main-Dlg /* As at */
DO:
  ASSIGN {&self-name}.
  IF LD_FromDate = ? THEN DO:
       MESSAGE "Missing or Invalid Data!"SKIP(1) 
               "Correct/Complete form and Retry." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Radio_ExpLoan
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Radio_ExpLoan Main-Dlg
ON VALUE-CHANGED OF Radio_ExpLoan IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-prod Main-Dlg
ON HELP OF SEL-prod IN FRAME Main-Dlg
DO:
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
   ASSIGN LD_FromDate = DATE(MONTH(LD_FromDate),1,YEAR(LD_FromDate)).
        
   /*RUN lib\AddMth.p (INPUT-OUTPUT LD_ToDate, 1).
   ASSIGN LD_ToDate = LD_ToDate - 1.*/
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRecs Main-Dlg 
PROCEDURE DumpRecs :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE VARIABLE LC_IMP_D AS CHARACTER  NO-UNDO.

RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

ASSIGN DirName  = LC_IMP_D + "\insur".

ASSIGN LC_IMP_D = DirName + "\LOAN" 
                          + STRING(DAY(TODAY),"99")
                          + STRING(MONTH(TODAY),"99") 
                          + STRING(YEAR(TODAY),"9999")     
                          + ".TXT".
OUTPUT STREAM T-STREAM TO VALUE(LC_IMP_D).

EXPORT STREAM T-STREAM DELIMITER ","
                    "Product"
                    "Policy No"  
                    "Agent Code"
                    "Agent"
                    "Policy Holder Pin"
                    "Policy Holder"
                    "Loan Amount"
                    "Currency"
                    "E-Mail"
                    "Mobile No".
                   
    
FOR EACH T-TEMP1 NO-LOCK :
    EXPORT STREAM t-Stream DELIMITER ","
        T-TEMP1.PrdName 
        T-TEMP1.PolNmb  
        T-TEMP1.AgntCode
        T-TEMP1.AgntName
        T-TEMP1.PolHldrPin
        T-TEMP1.PolHldrName
        T-TEMP1.LoanAmt
        T-TEMP1.Currency
        T-TEMP1.Email    
        T-TEMP1.MobileNmb.
END.

OUTPUT STREAM T-STREAM CLOSE.

RETURN "".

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
  DISPLAY Radio_ExpLoan SEL-prod LD_FromDate Lc_Status 
      WITH FRAME Main-Dlg.
  ENABLE Radio_ExpLoan btntext SEL-prod LD_FromDate Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE export_txt Main-Dlg 
PROCEDURE export_txt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LC_string AS CHAR NO-UNDO.
&SCOPED-DEFINE DOCUMENTS-DIR  "_DOCUMENTS-DIR"  
      
DEF VAR LC_data     AS CHAR NO-UNDO.  
DEF VAR counter     AS INTEGER INIT 0 NO-UNDO.
DEF VAR LI_i        AS INTEGER INIT 0 NO-UNDO.

 RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT c_systempath).
 IF RETURN-VALUE <> "" THEN RETURN "ERROR".

 OUTPUT STREAM T-stream TO VALUE(c_systempath + "\LoanExceptionList.txt").
 ASSIGN LC_data  =   "Product"             + "|" +
                     "Policy"              + "|" +
                     "Currency"            + "|" +
                     "Date"                + "|" +
                     "Investment Ammount"  + "|" +
                     "Available for Loan"  + "|" + 
                     "Total Premium"       + "|" +
                      "Loan Amount"         .  
                     
                            
 PUT STREAM T-STREAM UNFORMATTED LC_data SKIP.

 FOR EACH t-temp:
     ASSIGN LC_data =  string(t-temp.polcom)                              + "|" +
                       string(t-temp.prod_Desc)                           + "|" +
                       string(t-temp.Cur_Code)                            + "|" +
                       string(t-temp.fromDate)                            + "|" + 
                       string(t-temp.CashValue,"->>>,>>>,>>>,>>9.99")     + "|" +
                       string(t-temp.LoanAvailable,"->>>,>>>,>>>,>>9.99") + "|" +    
                       string(LD_PrmValue,"->>>,>>>,>>>,>>9.99")          + "|" +
                       string(t-temp.ld_loantaken,"->>>,>>>,>>>,>>9.99")  .

     PUT STREAM  T-STREAM UNFORMATTED LC_data SKIP.
 END.

 OUTPUT STREAM T-stream CLOSE.   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
 
 DEF INPUT PARAMETER LC_String AS CHAR NO-UNDO.

 DEF VAR LI_i         AS INTEGER INIT 0 NO-UNDO.
 DEF VAR LC_data      AS CHAR NO-UNDO.
 DEF VAR i            AS INT INIT 0 NO-UNDO.
 DEF VAR LD_Value     AS DEC NO-UNDO.
 DEF VAR LD_CashValue AS DEC NO-UNDO.
 DEF VAR LD_PrmValue  AS DEC NO-UNDO.
 DEF VAR LC_Prod      AS CHAR NO-UNDO.

 /**/
 DEF VAR ld_time  AS CHAR NO-UNDO.
 DEF VAR ld_time1 AS CHAR NO-UNDO.
 /**/
DEF VAR ll_sop      AS LOG      NO-UNDO.

 /* empty temp table */
 FOR EACH T-temp:
    DELETE T-temp.
 END.
 ASSIGN ld_time = STRING(TIME,"hh:mm:ss").
 DO LI_i = 1 TO NUM-ENTRIES(LC_string):
       ASSIGN LC_Prod = entry(LI_i,LC_string).

       FOR EACH POLCOM WHERE POLCOM.REC_TYPE = "1"
                         AND POLCOM.PRODUCT  = LC_Prod NO-LOCK,
           EACH Currency WHERE Currency.cur_code = POLCOM.Cur_Code NO-LOCK:
                  
                 IF LOOKUP(polcom.STATUS_code,"I,A") = 0  THEN NEXT.
                 RUN SetProgressBar(1).

                 ASSIGN ld_value    = 0
                        LD_PrmValue = 0.

                 ASSIGN   LC_ACCKEY   = TRIM(entry(LI_i,LC_string)) + "/" + TRIM(STRING(POLCOM.Policy_No)) + "/"
                          LI_PolSerno = polcom.pol_Serno
                          ll_sop      = NO.
                 FIND FIRST ordtrn WHERE ORDTRN.PIN      = polcom.pin
                                     AND ORDTRN.Acc_Key  = LC_ACCKEY + "loan"
                                     AND ORDTRN.OP_DATE <= ld_Fromdate
                                     AND ORDTRN.OrdTrn_stlref = "" NO-LOCK NO-ERROR.
                 IF AVAILABLE ordtrn THEN ASSIGN ll_sop = YES.
                 ELSE DO:
                     ASSIGN ll_sop = NO.
                     FIND FIRST ordtrn WHERE ORDTRN.PIN      = polcom.pin
                                         AND ORDTRN.Acc_Key  = LC_ACCKEY + "aps"
                                         AND ORDTRN.OP_DATE <= ld_Fromdate
                                         AND ORDTRN.OrdTrn_stlref = "" NO-LOCK NO-ERROR.
                     IF AVAILABLE ordtrn THEN ASSIGN ll_sop = YES.
                 END.
                 IF NOT ll_sop THEN NEXT.

                 RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (LI_PolSerno,LC_ACCKEY,0, ld_Fromdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).
                 IF RETURN-VALUE <> "" THEN NEXT.
                 /*compare to total loan and total aps*/               
                 /*IF (LD_CASHVALUE > 0) THEN DO:   */
                     ASSIGN LD_Value = 0.
                     FOR EACH t-ORDTRN WHERE t-ORDTRN.PIN           = polcom.pin
                                         AND t-ORDTRN.Acc_Key       = LC_ACCKEY + "loan"
                                         AND t-ORDTRN.OrdTrn_stlref = "" NO-LOCK,
                         EACH Funds WHERE Funds.fundcode = t-ORDTRN.fundcode 
                                      AND FUNDS.FundType <> "3" NO-LOCK:
                                ASSIGN LD_Value = LD_Value +  t-ORDTRN.OrdTrn_Amtoday .
                                                      
                     END.
                     FOR EACH t-ORDTRN WHERE t-ORDTRN.PIN           = polcom.pin
                                         AND t-ORDTRN.Acc_Key       = LC_ACCKEY + "aps"
                                         AND t-ORDTRN.OrdTrn_stlref = "" NO-LOCK,
                         EACH Funds WHERE Funds.fundcode = t-ORDTRN.fundcode 
                                      AND FUNDS.FundType <> "3" NO-LOCK:
                                ASSIGN LD_Value = LD_Value +  t-ORDTRN.OrdTrn_Amtoday .
                     END.
                     FOR EACH t-ORDTRN WHERE t-ORDTRN.PIN           = polcom.pin       
                                         AND t-ORDTRN.Acc_Key       = LC_ACCKEY + "PRM"
                                         AND t-ORDTRN.OrdTrn_stlref = "" NO-LOCK,      
                         EACH Funds WHERE Funds.fundcode = t-ORDTRN.fundcode           
                                      AND FUNDS.FundType <> "3" NO-LOCK:               
                                ASSIGN LD_PrmValue =LD_PrmValue +  t-ORDTRN.OrdTrn_Amtoday .
                     END.                                                              
/*MESSAGE "LD_CASHVALUE <= LD_Value: "  LD_CASHVALUE SKIP LD_Value.*/
                     IF (LD_PrmValue <= abs(LD_Value)) THEN DO:
                               CREATE t-temp.
                               ASSIGN t-temp.polcom         = POLCOM.Policy_No                                  
                                      t-temp.prod_Desc      = LC_Prod 
                                      t-temp.fromDate       = string(ld_Fromdate,"99/99/9999")       
                                      t-temp.CashValue      = LD_CASHVALUE          
                                      t-temp.LoanAvailable  = LD_AVAILABLE
                                      t-temp.Cur_Code       = CURRENCY.Cur_Short
                                      t-temp.ld_loantaken   = ABS(LD_Value)
                                      t-temp.LD_PrmValue    = LD_PrmValue .
                     END.
                 /*END. */
       END.
 END.

 ASSIGN ld_time1 = STRING(TIME,"hh:mm:ss").
 IF gl_develop THEN MESSAGE "developer message: " ld_time SKIP ld_time1.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateLoan Main-Dlg 
PROCEDURE GenerateLoan :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:
  Author: G.Farah           
------------------------------------------------------------------------------*/
DEF VAR LI_Prod         AS INT  NO-UNDO.
DEF VAR LC_AgentName    AS CHAR NO-UNDO.
DEF VAR LC_PolHldrName  AS CHAR NO-UNDO.
/* EMPTY Temp Table */
FOR EACH T-TEMP1:
    DELETE T-TEMP1. 
END.

DO WITH FRAME MAIN-DLG:      
    IF SEL-PROD:LIST-ITEMS = "*" THEN DO: 
        FOR EACH PRODUCT WHERE PRODUCT.ALPRODUCT NO-LOCK:
            IF CAN-DO("*",PRODUCT.PRODUCT) THEN 
                ASSIGN LC_PROD = LC_PROD + "," + PRODUCT.PRODUCT.
        END.
    END.
    DO LI_PROD = 1 TO NUM-ENTRIES(LC_PROD):
        FOR EACH PRODUCT WHERE PRODUCT.PRODUCT = ENTRY(LI_PROD,LC_PROD) 
                           AND PRODUCT.ALPRODUCT NO-LOCK,
            EACH POLCOM WHERE  POLCOM.REC_TYPE = "1"
                           AND POLCOM.PRODUCT = PRODUCT.PRODUCT
                           AND LOOKUP(POLCOM.Status_Code,"I,A,L") > 0 NO-LOCK:

                /* Get Pin, Full Name, E-mail, Mobile For Policy Holder */
                FIND Persons WHERE Persons.Pin = Polcom.Pin NO-LOCK NO-ERROR.
                IF AVAILABLE Persons THEN DO:
                    CREATE T-TEMP1.
                           ASSIGN T-TEMP1.PolHldrPin = Persons.Pin
                                  T-TEMP1.Email      = IF Persons.Email  = "" THEN "-" ELSE Persons.Email         
                                  T-TEMP1.MobileNmb  = IF Persons.Mobile = "" THEN "-" ELSE Persons.Mobile.
                    RUN lib\GetPName.p (Persons.Pin, NO, OUTPUT LC_PolHldrName).
                    ASSIGN T-TEMP1.PolHldrName = LC_PolHldrName.
                END.                                                         
                ELSE DO: 
                    ASSIGN T-TEMP1.PolHldrPin  = 0
                           T-TEMP1.PolHldrName = ""
                           T-TEMP1.Email       = "" 
                           T-TEMP1.MobileNmb   = "".
                    NEXT.
                END.

               /* Get Currency Desc */
                FIND CURRENCY WHERE  CURRENCY.Cur_Code = POLCOM.Cur_Code.
                IF AVAIL CURRENCY THEN
                    ASSIGN T-TEMP1.Currency = CURRENCY.Cur_Short.
                ELSE DO:
                    ASSIGN T-TEMP1.Currency = "".
                END. 

                /* Get Agent Full Name */
                FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
                IF AVAIL AGENTS THEN DO:
                    RUN lib\GetPName.p (AGENTS.PIN, NO, OUTPUT LC_AgentName).
                    ASSIGN T-TEMP1.AgntName = LC_AgentName.
                END.
                ELSE
                    LC_AgentName = "-".

                /* Get Loan Amount */
                ASSIGN LC_acc  = trim(polcom.product) + "/" + string(polcom.policy_no) + "/" 
                       LC_type = "0".
                RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACC,LC_type, LD_FromDate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
                IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
                ASSIGN T-TEMP1.LoanAmt   =  LD_AVAILABLE.

                ASSIGN T-TEMP1.PolSerNo  = Polcom.Pol_SerNo 
                       T-TEMP1.PrdName   = Polcom.Product   
                       T-TEMP1.PolNmb    = Polcom.Policy_No 
                       T-TEMP1.AgntCode  = Polcom.Agt_Code.  
                
                RUN SetProgressBar(1).
        END.        
    END. 
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRep Main-Dlg 
PROCEDURE PrintRep :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LC_string AS CHAR NO-UNDO.

DEF VAR LC_RepLib          AS CHAR NO-UNDO.
DEF VAR LC_RepName         AS CHAR NO-UNDO.
DEF VAR LC_Filter          AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType      AS CHAR NO-UNDO.
DEF VAR LC_Title           AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies          AS INT  NO-UNDO.
DEF VAR LC_TYPFLTR         AS CHAR NO-UNDO.
DEF VAR LI_i               AS INT  NO-UNDO.

/* DELETE previous DOCDET */
FOR EACH DOCDET WHERE DOCDET.DocType  = "portfolio-" + gc_station:
    DELETE DOCDET.
END.

/* fill DOCDET with current values from T-POLCOM filled in proc Generate */
FOR EACH t-temp:
        CREATE DOCDET.
        ASSIGN DOCDET.DocType     = "portfolio-" + GC_STATION
               DOCDET.Pol_SerNo   = t-temp.polcom
               DOCDET.Sub_SerNo   = 0
               DOCDET.Det_Section = t-temp.prod_Desc
               DOCDET.Det_Type    = ""
               DOCDET.Det_Seq     = 0
               DOCDET.Det_Fld1    = string(t-temp.CashValue,"->>>,>>>,>>>,>>9.99")
               DOCDET.Det_Fld2    = string(t-temp.ld_loantaken,"->>>,>>>,>>>,>>9.99")
               DOCDET.Det_Fld3    = string(t-temp.Cur_Code)
               DOCDET.Det_Fld4    = string(t-temp.polcom)
               DOCDET.Det_Fld5    = string(t-temp.LoanAvailable,"->>>,>>>,>>>,>>9.99")
               DOCDET.Det_Fld6    = string(t-temp.LD_PrmValue,"->>>,>>>,>>>,>>9.99") 
               DOCDET.Det_Fld7    = string(t-temp.fromDate)
               DOCDET.Det_Fld8    = "".
        RELEASE DOCDET.
END.


/* sending DOCDET to report */
FIND FIRST DOCDET WHERE DOCDET.DocType = "portfolio-" + GC_STATION NO-LOCK NO-ERROR.
IF NOT AVAILABLE DOCDET THEN DO:
    MESSAGE "Nothing To Print!".
    RETURN "".
END.
ASSIGN  LC_TYPFLTR          = "portfolio-" + GC_STATION
        LC_RepLib           = {&REP_LIB}
        LC_RepName          = {&REP_NAME}
        LC_Title            = {&Rep_Desc}
        LC_OtherParameters  = ""
        LI_Copies           = 0  
        LC_FilterType       = "O"
        LC_Filter           = "DOCDET.DocType = '" + LC_TYPFLTR + "'" .
    
RUN util\r-print.w (LC_RepLib, 
                    LC_RepName, 
                    LC_Title, 
                    LC_FilterType, 
                    LC_Filter, 
                    LC_OtherParameters, 
                    LI_Copies).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRepLoan Main-Dlg 
PROCEDURE PrintRepLoan :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR LC_TYPFLTR      AS CHAR NO-UNDO.                                                                       
DEF VAR LC_DELM         AS CHAR INIT "^" NO-UNDO.                                                               
                                                                                                                 
/* DELETE previous docdet */                                                                                   
FOR EACH docdet WHERE DOCDET.DocType  = "LOANLst-" + gc_station:                                             
    DELETE docdet.                                                                                              
END.                                                                                                              
                                                                                                              
/* fill docdet with current values from T-TEMP1 filled in proc Generate */                                      
FOR EACH T-TEMP1:  
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = "LOANLst-" + GC_STATION
           DOCDET.Pol_SerNo   = T-TEMP1.PolSerNo
           DOCDET.Sub_SerNo   = 0
           DOCDET.Det_Section = string(T-TEMP1.PolNmb)
           DOCDET.Det_type    = " "
           DOCDET.Det_Seq     = 0
           DOCDET.Det_Fld1    = STRING (T-TEMP1.PolNmb) + LC_DELM + T-TEMP1.PrdName + LC_DELM 
           DOCDET.Det_Fld2    = T-TEMP1.AgntCode + LC_DELM + T-TEMP1.AgntName + LC_DELM + T-TEMP1.Email + LC_DELM + T-TEMP1.MobileNmb 
                                + LC_DELM + T-TEMP1.PolHldrName + LC_DELM + STRING(T-TEMP1.PolHldrPin) + LC_DELM
           DOCDET.Det_Fld3    = STRING (T-TEMP1.LoanAmt,"->,>>>,>>>,>>9.99<<<<")
           DOCDET.Det_Fld4    = T-TEMP1.Currency + LC_DELM + STRING(LD_FromDate) + LC_DELM. 
                                                  
    RELEASE DOCDET.                                     
END.                                                    
                                                                         
/* sending docdet to report */
FIND FIRST DOCDET WHERE DOCDET.DocType = "LOANLst-" + GC_STATION NO-LOCK NO-ERROR.
IF NOT AVAILABLE DOCDET THEN DO:
    MESSAGE "Nothing To Print!".
    RETURN "".
END.
ASSIGN  LC_TYPFLTR = "LOANLst-" + GC_STATION
        LC_RepLib = {&REP_LIB}
        LC_RepName = {&REP_NAME1}
        LC_Title = {&Rep_Desc}
        LC_OtherParameters = ""
        LI_Copies = 0  
        LC_FilterType = "O"
        LC_Filter = "DOCDET.DocType = '" + LC_TYPFLTR + "'" .
    
        IF gl_develop THEN MESSAGE LC_RepLib SKIP LC_RepName SKIP LC_Title SKIP LC_Filter.

RUN util\r-print.w (LC_RepLib, 
                    LC_RepName, 
                    LC_Title, 
                    LC_FilterType, 
                    LC_Filter, 
                    LC_OtherParameters, 
                    LI_Copies).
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
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue 
             LC_STATUS = LC_STATUS + ">".

      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 50 THEN LC_STATUS = "".      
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
    IF LD_FromDate = ? OR LD_FromDate > TODAY THEN DO:
       MESSAGE "Missing or Invalid Data!"SKIP(1) 
               "Correct/Complete form and Retry." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.

END.
RETURN "".  
/*
DO WITH FRAME Main-Dlg:
    /* Validation code goes here... If an error is encountered RETURN "ERROR" */
    /* Assign all widgets on the form */
    ASSIGN {&LIST-2}.
    /*IF LC_PROD = "" THEN ASSIGN LC_PROD = "*".*/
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
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

