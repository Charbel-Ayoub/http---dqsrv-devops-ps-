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
&SCOPED-DEFINE REP_NAME     "CNCLD-LST"
&SCOPED-DEFINE REP_DESC     "Cancelled Policies"
/*&SCOPED-DEFINE REP_TABLE    ULPTRANS*/
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "INSUR\LETTERS\SNA\letters.prl"
&SCOPED-DEFINE PROG_NAME    "canc-lst.W"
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
def var ll_started  as log                  no-undo.
DEF VAR PB_NRecords         AS INT  NO-UNDO.
DEF VAR LC_prod             AS CHAR NO-UNDO.
DEF VAR LC_product          AS CHAR NO-UNDO.
DEF VAR DirName     AS CHAR                 NO-UNDO.
DEFINE STREAM t-stream.

DEF TEMP-TABLE T-POLCOM LIKE POLCOM
    FIELD Subf_Issued        LIKE SUBFYL.issued
    FIELD Prod_Desc          LIKE PRODUCT.Prod_Desc
    FIELD CUR                AS CHAR
    FIELD Status_Desc        AS CHAR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Generate SEL-prod LD_FromDate LD_ToDate ~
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

DEFINE BUTTON Btn_Generate 
     LABEL "Generate" 
     SIZE 15 BY 1.14.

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
     SIZE 98.4 BY 11.24.

DEFINE VARIABLE SEL-prod AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17 BY 6.67
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Generate AT ROW 11.05 COL 26.6
     SEL-prod AT ROW 2.52 COL 12.6 HELP
          "Units where User have Access" NO-LABEL
     LD_FromDate AT ROW 2.76 COL 39.6 COLON-ALIGNED DEBLANK 
     LD_ToDate AT ROW 4.52 COL 39.6 COLON-ALIGNED DEBLANK 
     Btn_Print AT ROW 11.05 COL 43.6 HELP
          "Generate Report"
     Btn_Cancel AT ROW 11.05 COL 59.6
     Lc_Status AT ROW 9.71 COL 6.4 NO-LABEL
     RECT-2 AT ROW 1.43 COL 2.6
     "Scope" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 1.14 COL 5
     "Product" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 1.86 COL 12.8
          FONT 4
     SPACE(79.39) SKIP(10.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Cancelled List"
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

/* SETTINGS FOR BUTTON Btn_Print IN FRAME Main-Dlg
   NO-ENABLE                                                            */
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
ON END-ERROR OF FRAME Main-Dlg /* Print Cancelled List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Cancelled List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Cancelled List */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Generate Main-Dlg
ON CHOOSE OF Btn_Generate IN FRAME Main-Dlg /* Generate */
DO:
    RUN SetProgressBar(0).
    RUN ValidateForm.
    IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

    RUN Generate.
    RUN DumpRecs.

    FIND FIRST T-POLCOM NO-LOCK NO-ERROR.
    IF AVAIL T-POLCOM THEN
        ASSIGN Btn_Print:SENSITIVE = YES
               LC_Status:SCREEN-VALUE = "Generated Report: " + {&REP_DESC}.
    ELSE
        ASSIGN LC_Status:SCREEN-VALUE = "No Records Generated!".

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

   RUN PrintRep.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRecs Main-Dlg 
PROCEDURE DumpRecs :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE VARIABLE LC_IMP_D AS CHARACTER  NO-UNDO.

ASSIGN LC_IMP_D = "C:\ims\cancelled.txt".

OUTPUT STREAM T-STREAM TO VALUE(LC_IMP_D).

EXPORT STREAM T-STREAM DELIMITER ","
                   "From Date"
                   "To Date"   
                   "Product"       
                   "Policy No" 
                   "Status" 
                   "Agent"
                   "Effective D" 
                   "Value D" 
                   "Cancelled D"        
                   "Cur"    
                   "Ann. Prem.".  

FOR EACH T-POLCOM:
    EXPORT STREAM T-STREAM DELIMITER ","
        LD_FromDate
        LD_ToDate
        T-POLCOM.Product
        T-POLCOM.Policy_No         
        T-POLCOM.Status_Desc
        T-POLCOM.Agt_code
        STRING(T-POLCOM.Inception,"99/99/9999")
        STRING(T-POLCOM.STATUS_Date,"99/99/9999")
        STRING(T-POLCOM.Subf_issued,"99/99/9999") 
        T-POLCOM.Cur 
        T-POLCOM.Anl_Premium.   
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
  DISPLAY SEL-prod LD_FromDate LD_ToDate Lc_Status 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Generate SEL-prod LD_FromDate LD_ToDate Btn_Cancel 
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
DEF VAR LI_Prod         AS INT  NO-UNDO.
DEF VAR I         AS INT  NO-UNDO.

/* empty temp table */
FOR EACH T-POLCOM:
       DELETE T-POLCOM.
END.

DO WITH FRAME MAIN-DLG:
    DO LI_PROD = 1 TO NUM-ENTRIES(LC_PROD):
        FOR EACH PRODUCT WHERE PRODUCT.PRODUCT = ENTRY(LI_PROD,LC_PROD) 
                           AND PRODUCT.ALPRODUCT NO-LOCK,
            EACH POLCOM WHERE  POLCOM.REC_TYPE = "1"
                           AND POLCOM.PRODUCT  = PRODUCT.PRODUCT
                           AND LOOKUP(POLCOM.Status_Code,"C,U") > 0  NO-LOCK:  /* Cancelled, Surrended*/

            IF (POLCOM.Status_Code = "U" AND POLCOM.Next_Premium = POLCOM.Expiry) THEN NEXT.

            FIND FIRST SUBFYL WHERE SUBFYL.product   = POLCOM.product
                                AND SUBFYL.policy_no = POLCOM.Policy_No
                                AND SUBFYL.pol_serno = POLCOM.Pol_SerNo
                                AND SUBFYL.SUB_TYPE  = "7"
                                AND SUBFYL.Issued   >= LD_FromDate
                                AND SUBFYL.Issued   <= LD_ToDate NO-LOCK NO-ERROR.
   
            IF AVAIL SUBFYL THEN DO:
                CREATE T-POLCOM.
                BUFFER-COPY POLCOM TO T-POLCOM.
                ASSIGN T-POLCOM.Subf_issued = SUBFYL.Issued
                       T-POLCOM.Prod_Desc   = PRODUCT.Prod_Desc.

                FIND CODES WHERE CODES.Tbl_Name = "_POL-STATUS"
                             AND CODES.CODE     = POLCOM.Status_Code NO-LOCK NO-ERROR.
                IF AVAIL CODES THEN
                    ASSIGN T-POLCOM.Status_Desc = CODES.Eng_Full.
                ELSE
                    ASSIGN T-POLCOM.Status_Desc = "".

                FIND CURRENCY WHERE  CURRENCY.Cur_Code = POLCOM.Cur_Code.
                IF AVAIL CURRENCY THEN
                    ASSIGN T-POLCOM.CUR = CURRENCY.Cur_Short.
                ELSE
                    ASSIGN T-POLCOM.CUR = "".
            END.
            /*
            ASSIGN i = i + 1.
            IF i > 100 THEN LEAVE.
            */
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

DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR LC_TYPFLTR      AS CHAR NO-UNDO.

/* DELETE previous DOCDET */
FOR EACH DOCDET WHERE DOCDET.DocType  = "CNCLD-" + gc_station:
    DELETE DOCDET.
END.

/* fill DOCDET with current values from T-POLCOM filled in proc Generate */
FOR EACH T-POLCOM:
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = "CNCLD-" + GC_STATION
           DOCDET.Pol_SerNo   = T-POLCOM.POLICY_NO
           DOCDET.Sub_SerNo   = 0
           DOCDET.Det_Section = T-POLCOM.PRODUCT
           DOCDET.Det_Type    = " "
           DOCDET.Det_Seq     = 0
           DOCDET.Det_Fld1    = T-POLCOM.Prod_Desc + "^" + STRING(T-POLCOM.STATUS_Date,"99/99/9999")
           DOCDET.Det_Fld2    = STRING(T-POLCOM.Subf_Issued,"99/99/9999") + "^" + string(T-POLCOM.Inception,"99/99/9999") 
           DOCDET.Det_Fld3    = T-POLCOM.Status_Desc + "^"
           DOCDET.Det_Fld4    = ""
           DOCDET.Det_Fld5    = "-" + "^" + T-POLCOM.CUR
           DOCDET.Det_Fld6    = STRING(LD_FromDate,"99/99/9999") + "^" + STRING(LD_ToDate,"99/99/9999")
           DOCDET.Det_Fld7    = STRING(TODAY,"99/99/9999")
           DOCDET.Det_Fld8    = T-POLCOM.Agt_Code + "^" + STRING(T-POLCOM.Anl_Premium).
    RELEASE DOCDET.
END.

/* sending DOCDET to report */
FIND FIRST DOCDET WHERE DOCDET.DocType = "CNCLD-" + GC_STATION NO-LOCK NO-ERROR.
IF NOT AVAILABLE DOCDET THEN DO:
    MESSAGE "Nothing To Print!".
    RETURN "".
END.
ASSIGN  LC_TYPFLTR          = "CNCLD-" + GC_STATION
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

