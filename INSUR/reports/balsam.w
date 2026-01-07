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
&SCOPED-DEFINE REP_DESC     "medical report"
&SCOPED-DEFINE PATH_NAME    "insur\reports\" 
&SCOPED-DEFINE PROG_NAME    "MEDICAL_REPORT.w"
&SCOPED-DEFINE REP_TEMP     "MEDIC_REP.XLS"

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}

/* Local Variable Definitions ---                                       */
DEF VAR i             AS INT  NO-UNDO.
DEF VAR COUNT         AS INT  NO-UNDO.
DEF VAR LD_TotalSI    AS DEC  NO-UNDO.
DEF VAR LD_TotalRet   AS DEC  NO-UNDO.
DEF VAR LD_TotalQS    AS DEC  NO-UNDO.
DEF VAR LD_TotalSp    AS DEC  NO-UNDO.
DEF VAR LD_RATE       AS DEC  NO-UNDO.
DEF VAR TEST_RATE     AS DEC  NO-UNDO.
DEF VAR PB_NRecords   AS INT  NO-UNDO.
DEF VAR LC_Address    AS CHAR NO-UNDO.
DEF VAR LC_Location   AS CHAR NO-UNDO.
DEF VAR LC_Fieldvalue AS CHAR NO-UNDO.
DEF VAR LC_Prodkey    AS CHAR NO-UNDO.

DEF BUFFER B_Persons FOR Persons.

DEF TEMP-TABLE T-Dependants
    FIELD T-POLICYNO    AS CHAR
    FIELD T-PIN         AS INT 
    FIELD T-NAME        AS CHAR
    FIELD T-AGE         AS INT
    FIELD T-CLASS       AS CHAR
    FIELD T-IPPLAN      AS CHAR
    FIELD T-TOTPREM     AS DEC
    FIELD T-NETPREM     AS DEC
    FIELD T-ISSUED      AS CHAR
    FIELD T-INCEPTION   AS CHAR
    FIELD T-EXPIRY      AS CHAR
    FIELD T-CNSS        AS LOG
    FIELD T-STATUS      AS CHAR
    FIELD T-FREQUENCY   AS CHAR
    FIELD T-CURRENCY    AS CHAR
    FIELD T-STATUSDATE  AS CHAR
    FIELD T-Type        AS CHAR  
    FIELD T-SUBFAMT     AS DEC
    FIELD T-SubNet      AS DEC
    FIELD T-RiPath      AS CHAR 
    FIELD T-Gender      AS CHAR
    FIELD T-NoClaim     AS INT   
    FIELD T-PolicyName    AS CHAR
    FIELD T-Relation      AS CHAR
    INDEX I-INDEX        
        T-PolicyNo T-PIN  ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Cb-Product Btn_Print dFrom dTo Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Cb-Product dFrom dTo LC_Status 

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
     SIZE 13.6 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 13.6 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE Cb-Product AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE dFrom AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 12.8 BY 1
     FGCOLOR 1 FONT 1 NO-UNDO.

DEFINE VARIABLE dTo AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 12.8 BY 1
     FGCOLOR 1 FONT 1 NO-UNDO.

DEFINE VARIABLE LC_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 31.6 BY 1
     BGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 75.8 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 60.8 BY 3.62.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Cb-Product AT ROW 1.76 COL 11.2 COLON-ALIGNED
     LC_Desc AT ROW 1.76 COL 27.8 COLON-ALIGNED NO-LABEL
     Btn_Print AT ROW 1.95 COL 65 HELP
          "Generate Report"
     dFrom AT ROW 3.29 COL 10.8 COLON-ALIGNED
     dTo AT ROW 3.29 COL 30.8 COLON-ALIGNED
     Btn_Cancel AT ROW 3.33 COL 65
     LC_Status AT ROW 5 COL 2.8 NO-LABEL
     RECT-2 AT ROW 1.24 COL 2.6
     SPACE(15.99) SKIP(1.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "MEDICAL REPORT"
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

/* SETTINGS FOR FILL-IN LC_Desc IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* MEDICAL REPORT */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* MEDICAL REPORT */
DO:
  apply "entry" to dFrom.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* MEDICAL REPORT */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* MEDICAL REPORT */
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
   ASSIGN dFrom dTo LC_STATUS cb-Product .
   
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

   RUN SetProgressBar(0).
   
   FOR EACH T-DEPENDANTS:
       DELETE T-DEPENDANTS.
   END.
   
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


&Scoped-define SELF-NAME Cb-Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cb-Product Main-Dlg
ON VALUE-CHANGED OF Cb-Product IN FRAME Main-Dlg /* Product */
DO:
  ASSIGN {&Self-Name}.
  FIND Product WHERE Product.Product = Cb-Product NO-LOCK NO-ERROR.
  ASSIGN LC_Desc:SCREEN-VALUE  = Product.Prod_Desc.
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
   RUN Set_Frame .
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Check_Assistance Main-Dlg 
PROCEDURE Check_Assistance :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAM Pc_ProdStr AS CHAR .
DEF OUTPUT PARAM Pc_Assist  AS CHAR .

DEF VAR lc_key          AS CHAR NO-UNDO.
DEF VAR j               AS INT  NO-UNDO.
FIND CODES WHERE CODES.Tbl_Name = PC_ProdStr 
            AND CODES.Code     = "A01"
            AND CODES.Code_Status NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN Do:
    RETURN "ERROR".
END.
ASSIGN LC_Key = "\" + "TRV"
           j = LOOKUP(LC_Key, CODES.Eng_Full).
Pc_Assist = ENTRY(j + 1, CODES.Eng_Full).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY Cb-Product dFrom dTo LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Cb-Product Btn_Print dFrom dTo Btn_Cancel 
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
DEF VAR LL_Assistance   AS CHAR NO-UNDO.
DEF VAR LL_SKIP         AS LOG  NO-UNDO INIT FALSE.
DEF VAR LC_RiPath       AS CHAR NO-UNDO.
DEF VAR LI_DP           AS INT  NO-UNDO.

DEF BUFFER B-SUBFYL FOR SUBFYL .
DEF VAR LC_TYPE AS CHAR NO-UNDO.   

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "MEDIC_REPORT.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
    GC_CoName
    GC_UserID
    "D" + STRING(TODAY,"99/99/9999")
    "T" + STRING(Time, "HH:MM").

ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = "W"
       cXLSNRec      = "1".
OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "MEDICAL.TXT"
       LI_Nbr        = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",W".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
    
    ASSIGN LC_Status:SCREEN-VALUE = "".
    FIND PRODUCT WHERE PRODUCT.PRODUCT = CB-PRODUCT NO-LOCK  NO-ERROR .
    FIND BRANCH  WHERE BRANCH.BR_CODE  = PRODUCT.BR_CODE NO-LOCK NO-ERROR.
    ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode.
    FOR EACH SUBFYL WHERE SUBFYL.SUB_JOURNAL = BRANCH.SUB_JOURNAL
                      AND SUBFYL.ISSUED     >= DFROM 
                      AND SUBFYL.ISSUED     <= DTO 
                      AND SUBFYL.PRODUCT     = PRODUCT.PRODUCT NO-LOCK ,
        EACH POLCOM WHERE POLCOM.POL_SERNO   = SUBFYL.POL_SERNO 
                      AND LOOKUP(Polcom.Status_Code,"A,I,C,X") > 0  NO-LOCK
        BREAK BY SUBFYL.POLICY_NO  
              BY SUBFYL.ISSUED :
        IF FIRST-OF (SUBFYL.POLICY_NO) THEN DO:
            ASSIGN LL_SKIP   = FALSE
                   LC_TYPE   = ""
                   LC_RIPATH = "".
            FOR EACH CESSION WHERE CESSION.PRODUCT   = POLCOM.PRODUCT
                               AND CESSION.POLICY_NO = POLCOM.POLICY_NO
                               AND CESSION.Pol_SerNo = POLCOM.POL_SERNO NO-LOCK:
                IF LOOKUP(CESSION.Class_Code + "-" + STRING(CESSION.Path_Seq,"999"),LC_ripath) = 0  THEN
                    ASSIGN LC_RIPATH = LC_RIPATH + "," + CESSION.Class_Code + "-" + STRING(CESSION.Path_Seq,"999").
            END.
            ASSIGN  LC_RIPATH = SUBSTR(LC_RIPATH,2).
        END.
        IF SUBFYL.SUB_TYPE = "0" OR  SUBFYL.SUB_TYPE = "1" OR SUBFYL.SUB_TYPE = "3" THEN DO:
            FIND B-SUBFYL WHERE B-SUBFYL.product   = SUBFYL.Product 
                            AND B-SUBFYL.policy_no = SUBFYL.Policy_No 
                            AND B-SUBFYL.sub_type  = "6"
                            AND B-SUBFYL.fc_total  = -(SUBFYL.FC_Total) 
                            AND MONTH(B-SUBFYL.Issued) = MONTH(SUBFYL.Issued) 
                            AND YEAR(B-SUBFYL.Issued) = YEAR(SUBFYL.Issued) 
                            NO-LOCK NO-ERROR.
            IF AVAIL B-SUBFYL THEN NEXT.
            ELSE LC_TYPE = SUBFYL.SUB_TYPE.
        END.
        IF SUBFYL.SUB_TYPE = "6" THEN DO:
            FIND B-SUBFYL WHERE B-SUBFYL.product   = SUBFYL.Product 
                            AND B-SUBFYL.policy_no = SUBFYL.Policy_No 
                            AND (B-SUBFYL.sub_type  = "0" OR B-SUBFYL.sub_type  = "1" OR B-SUBFYL.sub_type  = "3")
                            AND absolute(B-SUBFYL.fc_total)  = ABSOLUTE(SUBFYL.FC_Total) 
                            AND MONTH(B-SUBFYL.Issued) = MONTH(SUBFYL.Issued) 
                            AND YEAR(B-SUBFYL.Issued) = YEAR(SUBFYL.Issued) 
                            NO-LOCK NO-ERROR.
            IF AVAIL B-SUBFYL THEN NEXT.
            ELSE LC_TYPE = SUBFYL.SUB_TYPE.
        END. 
        IF SUBFYL.Sub_Type = "1" THEN DO:
            IF  SUBSTRING(STRING(Polcom.Policy_Seq,"9999"),3,2) = "00" THEN LC_type = "r".
            ELSE
                IF SUBSTRING(STRING(Polcom.Policy_Seq,"9999"),3,2) <> "00" AND Polcom.NET_FRQ <> 0 THEN
                    LC_type = SUBFYL.Sub_Type.
        END.   
        
        IF SUBFYL.Sub_Type = "7" THEN DO:
            IF  Polcom.Status_Code  <> "C" THEN LC_Type = "1".
            ELSE LC_Type = "Canc".
        END.   
        IF SUBFYL.Sub_Type = "3" THEN DO:
            IF SUBFYL.Inception <> Polcom.Inception THEN DO:
                LC_Type = "receipt".
            END.  
            ELSE LC_Type = "3".
        END.  
        IF SUBFYL.Sub_Type = "6" THEN LC_Type = "b". /* christi add on 16/06/2005 for Born Dead */
       /* IF SUBFYL.Sub_Type = "6" THEN LL_SKIP = TRUE. /* NEXT*/ */
        IF LL_SKIP AND LC_TYPE = "" THEN NEXT.
        ASSIGN li_DP = 0.
        FOR EACH MSMADEP WHERE MSMADEP.PRODUCT   = POLCOM.PRODUCT 
                           AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO NO-LOCK,
            EACH PERSONS WHERE PERSONS.PIN       = MSMADEP.PIN  NO-LOCK:
            FIND CURRENCY WHERE CURRENCY.CUR_CODE = POLCOM.CUR_CODE NO-LOCK NO-ERROR.
            ASSIGN LC_ProdStr = "_(" + LC_ProdKey + ")" + PRODUCT.PRODUCT 
                                  + "-" + STRING(polcom.Str_No,"9999")  .
            RUN CHECK_Assistance(INPUT LC_ProdStr,OUTPUT LL_Assistance).
            IF RETURN-VALUE <> "" THEN RETURN "error".
            IF NOT LL_ASSISTANCE = "Y" THEN NEXT.
            
            CREATE T-DEPENDANTS.
            ASSIGN  T-POLICYNO   =  Polcom.Product + "/" + STRING(POLCOM.POLICY_NO) /* + "/" + STRING(SUBFYL.Endors_No)*/
                    T-PIN        =  MSMADEP.PIN   
                    T-NAME       =  PERSONS.FIRSTNAME + " " + PERSONS.FATHER  + " " + PERSONS.FAMILY     /*msmadep.depname*/
                    T-AGE        =  MSMADEP.AGE
                    T-Gender     =  MSMADEP.Gender
                    T-NoClaim    =  MSMADEP.NoClaimBonus 
                    T-CLASS      =  SUBSTRING(STRING(MSMADEP.IP_CLASS),2,1)   
                    T-IPPLAN     =  SUBSTRING(STRING(MSMADEP.IP_CLASS),1,1)
                    T-NETPREM    =  MSMADEP.NETPREMIUM
                    T-Issued     =  "d" + STRING(SUBFYL.Issued, "99/99/9999")
                    T-INCEPTION  =  "d" + STRING(POLCOM.INCEPTION, "99/99/9999")
                    T-EXPIRY     =  "d" + STRING(POLCOM.EXPIRY, "99/99/9999") 
                    T-CNSS       =  MSMADEP.IP_CNSS 
                    T-STATUS     =  POLCOM.Status_Code
                    T-STATUSDATE =  "d" + STRING(POLCOM.STATUS_DATE, "99/99/9999")
                    T-FREQUENCY  =  POLCOM.PAY_FRQ
                    T-CURRENCY   =  CURRENCY.CUR_SHORT 
                    T-Type       =  LC_Type
                    T-SUBFAMT    =  IF LI_DP = 0 THEN SUBFYL.FC_Total ELSE 0
                    T-SubNet     =  IF LI_DP = 0 THEN SUBFYL.FC_Net ELSE 0 
                    T-RIPATH     = LC_RIPATH
                    T-PolicyName = POLCOM.PolicyName
                    T-Relation   = MSMADEP.DepRelation. 
             ASSIGN  LI_DP = LI_DP + 1.
        END.
        RUN setprogressbar(1).
    END. /*fOR each*/    
    FOR EACH T-DEPENDANTS NO-LOCK USE-INDEX I-INDEX 
        BREAK BY T-POLICYNO:
        ASSIGN COUNT  = COUNT + 1 .                
        EXPORT STREAM DataStream DELIMITER ","
            T-DEPENDANTS.T-POLICYNO  
            pol_status(t-dependants.t-type)
            T-DEPENDANTS.T-Issued
            T-DEPENDANTS.T-INCEPTION
            (IF T-DEPENDANTS.T-STATUS = "C" THEN T-DEPENDANTS.T-STATUSDATE ELSE T-DEPENDANTS.T-EXPIRY )
            PAY_FREQUENCY(T-DEPENDANTS.T-FREQUENCY)
            T-DEPENDANTS.T-CURRENCY 
            T-DEPENDANTS.T-SUBFAMT
            T-DEPENDANTS.t-subnet
            PLAN_NAME(T-DEPENDANTS.T-IPPLAN)
            T-DEPENDANTS.T-CLASS 
            T-DEPENDANTS.T-PolicyName
            T-DEPENDANTS.T-PIN      
            T-DEPENDANTS.T-NAME     
            T-DEPENDANTS.T-AGE      
            T-DEPENDANTS.T-GENDER
            STRING(T-DEPENDANTS.T-NOCLAIM) + " %"
            T-DEPENDANTS.T-NETPREM    
            T-DEPENDANTS.T-CNSS
            T-DEPENDANTS.T-Relation
            T-DEPENDANTS.T-RIPATH.
        ASSIGN LI_Nbr   = LI_NBR + 1.
     END.
END.  /* DO WITH FRAME */
OUTPUT STREAM DataStream CLOSE.

IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cORgXLS  = {&path_name} + "MEDIC_REP.Xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "MEDICAL_REPORT.xls"
       cXLSCaption = "MEDICAL REPORT"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:hANDle
       LC_Status:SCREEN-VALUE = "Waiting fOR Excel, Please be Patient...".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Frame Main-Dlg 
PROCEDURE Set_Frame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_ProdList AS CHAR NO-UNDO.
DO WITH FRAME main-dlg:
    ASSIGN dFrom = today - 7 /*date(01,01,year(today))*/
           dTo   = TODAY.

    FOR EACH Product WHERE Product.Category = "H" 
                       AND NOT Group_Pol NO-LOCK :
        LC_ProdList = LC_ProdList + "," + Product.Product .
    END.
    ASSIGN LC_ProdList             = SUBSTR(LC_ProdList,2)
           Cb-Product:LIST-ITEMS   = LC_ProdList
           Cb-Product              = ENTRY(1,LC_ProdList).
           Cb-Product:SCREEN-VALUE = ENTRY(1,LC_ProdList) .
    FIND product WHERE product.Product = ENTRY(1,LC_ProdList) NO-LOCK NO-ERROR.
    LC_Desc:SCREEN-VALUE    = Product.Prod_Desc.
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
WHEN "0" THEN LC_STATUS         = "New".
WHEN "1" THEN LC_STATUS         = "Amended".
when "r" then lc_status         = "Renewal".
when "Canc" then lc_status      = "Cancelled".
WHEN "receipt" THEN LC_STATUS   = "Receipt".
WHEN "b"       THEN LC_STATUS   = "Born Dead".

OTHERWISE LC_STATUS = "".
END CASE.
  RETURN LC_STATUS.  

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

