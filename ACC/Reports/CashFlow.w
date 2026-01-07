&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}
{incl\ExcelDef.i}

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
DEFINE VARIABLE LC_WORK AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LL_WORK AS LOGICAL    NO-UNDO.
DEFINE VARIABLE LI_RoundTo      AS INTEGER  EXTENT 99   NO-UNDO.
DEFINE VARIABLE LC_LCurCode AS CHARACTER  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEFINE VARIABLE LC_Months AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LC_CurMonth AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LD_FRDate AS DATE       NO-UNDO.
DEFINE VARIABLE LD_ToDate AS DATE       NO-UNDO.
DEFINE VARIABLE LD_Prev_FrDate AS DATE     NO-UNDO.
DEFINE VARIABLE LD_Prev_ToDate AS DATE     NO-UNDO.
DEFINE VARIABLE LD_TAxRate AS DECIMAL    NO-UNDO.



DEF  STREAM  T-STREAM.
&IF DEFINED(UIB_is_Running) NE 0 &THEN
   {incl\UIBisRun.i}
&ENDIF


DEFINE TEMP-TABLE T-CashFlow 
       FIELD CF_Type AS CHAR /* C = Cash/Check , A = in Acc */
       FIELD CF_Categ     LIKE Product.Category
       FIELD CF_ReferCode LIKE Unpaid.ReferCode
       FIELD CF_SerialNo  LIKE Unpaid.Serialno
       FIELD CF_Product   LIKE Unpaid.Product
       FIELD CF_Policy_No LIKE Unpaid.Policy_No   
       FIELD CF_Pin       LIKE unpaid.Pin
       FIELD CF_PinSeq    LIKE unpaid.PinSeq
       FIELD CF_Agt_Code  LIKE Unpaid.Agt_code
       FIELD CF_TrnDate   LIKE Unpaid.PaidDate
       FIELD CF_Cur_Code  LIKE Unpaid.Cur_Code
       FIELD CF_AmtLC     LIKE Unpaid.TOTALlC 
       FIELD CF_AmtOC     LIKE Unpaid.TOTALFC 
       FIELD CF_CF_Year   LIKE CflowStl.Cfyear 
       FIELD CF_CFDocNo   LIKE CflowStl.cfdocno .

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DEFAULT-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Year CB_Months Bn_Print Bn_cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Year CB_Months REP-MSG1 REP-MSG2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 Bn_Print 
&Scoped-define List-2 LC_Year CB_Months 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_cancel DEFAULT 
     LABEL "Cancel" 
     SIZE 24.6 BY .95
     FONT 6.

DEFINE BUTTON Bn_Print 
     LABEL "Extract Cash Flow" 
     SIZE 24.6 BY .95
     FONT 6.

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEM-PAIRS "Item 1","Item 1"
     DROP-DOWN-LIST
     SIZE 28.2 BY 1
     FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE LC_Year AS CHARACTER FORMAT "X(4)":U 
     LABEL "Year" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05
     FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 55 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 55 BY 1
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DEFAULT-FRAME
     LC_Year AT ROW 2.19 COL 22.2 COLON-ALIGNED
     CB_Months AT ROW 3.38 COL 22.6 COLON-ALIGNED
     Bn_Print AT ROW 5.91 COL 16.2 NO-TAB-STOP 
     Bn_cancel AT ROW 5.95 COL 44 NO-TAB-STOP 
     REP-MSG1 AT ROW 7.29 COL 12.8 COLON-ALIGNED
     REP-MSG2 AT ROW 8.43 COL 12.8 COLON-ALIGNED
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 76 BY 9.24.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Life/Non Life Monthly Cash Flow"
         HEIGHT             = 9.57
         WIDTH              = 76.4
         MAX-HEIGHT         = 16
         MAX-WIDTH          = 80
         VIRTUAL-HEIGHT     = 16
         VIRTUAL-WIDTH      = 80
         MIN-BUTTON         = no
         MAX-BUTTON         = no
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME DEFAULT-FRAME
                                                                        */
/* SETTINGS FOR BUTTON Bn_Print IN FRAME DEFAULT-FRAME
   1                                                                    */
/* SETTINGS FOR COMBO-BOX CB_Months IN FRAME DEFAULT-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Year IN FRAME DEFAULT-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME DEFAULT-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME DEFAULT-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME DEFAULT-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Life/Non Life Monthly Cash Flow */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Life/Non Life Monthly Cash Flow */
DO:
  DO WITH FRAME default-frame : 
     APPLY "CHOOSE"  TO bn_cancel .
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_cancel C-Win
ON CHOOSE OF Bn_cancel IN FRAME DEFAULT-FRAME /* Cancel */
DO:
 DO WITH FRAME DEFAULT-FRAME :
   IF NOT LL_Started THEN DO :
       APPLY "CLOSE":U TO THIS-PROCEDURE.
       RETURN .
   END.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop it?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes
          LL_Started = no.
   ENABLE {&list-2} .
   RETURN .
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print C-Win
ON CHOOSE OF Bn_Print IN FRAME DEFAULT-FRAME /* Extract Cash Flow */
DO:                  
 DO WITH FRAME DEFAULT-FRAME :
    DEFINE VARIABLE LC_CTRLPATH AS CHARACTER  NO-UNDO.
    ASSIGN LD_FrDate = DATE ("01/" + CB_Months + "/" + LC_Year) .
    RUN lib\lastdate.p (INT (cb_months),INT (LC_Year),OUTPUT LD_ToDate ) .

    IF INT (CB_Months) <> 1 THEN DO:
       ASSIGN LD_Prev_FrDate =  DATE ("01/" + STRING ((INT (CB_Months) - 1)) + "/" + LC_Year) .
              RUN lib\lastdate.p ((INT (cb_months) - 1), INT (LC_Year), OUTPUT LD_Prev_ToDate ) .
    END.
    ELSE DO :
       ASSIGN LD_Prev_FrDate =  DATE ("01/" + "12" + "/" + STRING (INT (LC_Year) - 1 )) .
              RUN lib\lastdate.p (12, (INT (LC_Year) - 1) , OUTPUT LD_Prev_ToDate ) .
    END.
    LC_CTRLPATH =  "c:\ims\CASHFLOW_" + STRING (INT (cb_months),"99") + LC_Year + ".csv" .
    IF SEARCH(LC_CTRLPATH) <> ? THEN DO:
       OS-DELETE VALUE (LC_CTRLPATH) .
       IF OS-ERROR <> 0 THEN DO:
          MESSAGE LC_CTRLPATH + " Still Open" SKIP (1)
                 "Close it and Run Control Again" VIEW-AS ALERT-BOX ERROR TITLE "File Open" .
          RETURN NO-APPLY.
       END.
    END.

    FOR EACH T-CashFlow :
        DELETE T-CashFlow .
    END.

    ASSIGN LL_Started = yes
           LL_Stopped = no.
    DISABLE {&list-2} .
    RUN EXTRACT_CFlow .
    ENABLE {&list-2} .
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE VIEW-AS ALERT-BOX ERROR .
       ASSIGN LL_Started = NO 
              LL_Stopped = YES 
              REP-MSG1 = "Error Generated , If Problem Persist Contact your DBA"  
              REP-MSG2 = IF LL_Stopped THEN REP-MSG2 ELSE "" 
              REP-MSG1:SCREEN-VALUE = REP-MSG1 
              REP-MSG2:SCREEN-VALUE = REP-MSG2 .
       RETURN NO-APPLY.
    END.

    /*RUN EXTRACT_InAcc .
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE VIEW-AS ALERT-BOX ERROR .
       ASSIGN LL_Started = NO 
              LL_Stopped = YES 
              REP-MSG1 = "Error Generated , If Problem Persist Contact your DBA"  
              REP-MSG2 = IF LL_Stopped THEN REP-MSG2 ELSE "" 
              REP-MSG1:SCREEN-VALUE = REP-MSG1 
              REP-MSG2:SCREEN-VALUE = REP-MSG2 .
       RETURN NO-APPLY.
    END.*/

    OUTPUT TO VALUE (LC_CTRLPATH) .
    EXPORT DELIMITER ","  "Type" 
                          "Branch"
                          "Reference"
                          "Serial No" 
                          "Product"  
                          "Policy No"
                          "Pin"      
                          "Pin Seq"   
                          "Agt Code" 
                          "Trans.Date"  
                          "Currency" 
                          "Amt LC"    
                          "Amt OC"    
                          "Doc Year"  
                          "Doc No" .  
    DEFINE VARIABLE LC_Type AS CHARACTER  NO-UNDO.
    FOR EACH T-cashFlow :
        CASE CF_Type :
            WHEN "A" THEN LC_Type = "IN ACCOUNT" .
            WHEN "M" THEN LC_Type = "Man JV"  .
            WHEN "E" THEN LC_Type = "Elec. Col." .
            OTHERWISE LC_Type = "Cash/Check" .
        END CASE.

        EXPORT DELIMITER ","  LC_Type
                              IF CF_Categ   = "L" THEN "Life"       ELSE "Non Life"
                              CF_ReferCode
                              CF_SerialNo 
                              CF_Product  
                              CF_Policy_No
                              CF_Pin      
                              CF_PinSeq   
                              CF_Agt_Code 
                              CF_TrnDate  
                              CF_Cur_Code 
                              CF_AmtLC    
                              CF_AmtOC    
                              CF_CF_Year  
                              CF_CFDocNo .

    END.
    OUTPUT CLOSE .
    ASSIGN LL_Started = no
           REP-MSG1 = IF LL_Stopped THEN "Extracting Data was Stopped by User." ELSE  "Extracting Data Normally Terminated."  
           REP-MSG2 = IF LL_Stopped THEN REP-MSG2 ELSE GC_Dir + "CASHFLOW_" +  STRING (INT (cb_months),"99") + LC_Year + ".csv"
           REP-MSG1:SCREEN-VALUE = REP-MSG1 
           REP-MSG2:SCREEN-VALUE = REP-MSG2 .
    /* IF NOT LL_Stopped THEN
        RUN CREATE_Xls .*/
    RUN winapi\OpenDocument.p (LC_CTRLPATH)  .
    
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months C-Win
ON VALUE-CHANGED OF CB_Months IN FRAME DEFAULT-FRAME /* Month */
DO:
  ASSIGN {&self-name} .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Year C-Win
ON LEAVE OF LC_Year IN FRAME DEFAULT-FRAME /* Year */
DO:
  ASSIGN {&self-name} .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
FOR EACH CURRENCY NO-LOCK:
    LI_RoundTo[INTEGER(CURRENCY.Cur_Code)] = CURRENCY.Nbr_Dec.
END.

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   DEFINE VARIABLE i AS INTEGER    NO-UNDO.

   ASSIGN LL_Started = no.
          LC_Year  = STRING (YEAR(TODAY)) .
          LC_Months       = {incl\Months.i} .
          DO i = 1 TO NUM-ENTRIES (LC_Months) :
             ASSIGN CB_Months = CB_Months + ENTRY (i, LC_months) + "," + STRING (i) + ","  .
          END.
          CB_Months:LIST-ITEM-PAIRS =   SUBSTR (CB_Months,1,LENGTH(CB_Months) - 1 ) .
          CB_Months = STRING (MONTH (TODAY)) .
          FIND sysenv WHERE Sysenv.Co_no = GC_CONO NO-LOCK NO-ERROR .
          IF NOT AVAIL Sysenv THEN DO : 
             MESSAGE "ERROR-NO-SYSENV" .
             RETURN "error" .
          END.
          LC_LCurCode = sysenv.base_cur .
   RUN lib\GetParam.p ("_SYSTEM.INI", "TAX-ON-COMMIS",  OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
   ASSIGN LD_TaxRate = DECIMAL(LC_Work) .
   {incl\ExclProc.i}
   RUN enable_UI.
/*  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.*/
 WAIT-FOR CHOOSE OF Bn_Cancel IN FRAME DEFAULT-FRAME .
END.
RUN disable_UI.
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
    IF THIS-PROCEDURE:PERSISTENT THEN 
      DELETE PROCEDURE THIS-PROCEDURE.
    ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_CashFlow C-Win 
PROCEDURE Create_CashFlow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 DEFINE INPUT PARAM P_Type      AS CHAR .
 DEFINE INPUT PARAM P_Categ     AS CHAR .
 DEFINE INPUT PARAM P_ReferCode AS CHAR .
 DEFINE INPUT PARAM P_SerialNo  AS INT  .
 DEFINE INPUT PARAM P_Product   AS CHAR .
 DEFINE INPUT PARAM P_Policy_No AS INT  .
 DEFINE INPUT PARAM P_Pin       AS INT  .
 DEFINE INPUT PARAM P_PinSeq    AS INT  .
 DEFINE INPUT PARAM P_Agt_Code  AS CHAR . 
 DEFINE INPUT PARAM P_TrnDate   AS DATE .
 DEFINE INPUT PARAM P_Cur_Code  AS CHAR . 
 DEFINE INPUT PARAM P_AmtLC     AS DEC  .
 DEFINE INPUT PARAM P_AmtOC     AS DEC  .
 DEFINE INPUT PARAM P_CF_Year   AS INT  .
 DEFINE INPUT PARAM P_CFDocNo   AS INT  .

 CREATE T-CashFlow  .
 ASSIGN CF_Type       = P_Type
        CF_Categ      = P_Categ  
        CF_ReferCode  = P_ReferCode
        CF_SerialNo   = P_SerialNo 
        CF_Product    = P_Product  
        CF_Policy_No  = P_Policy_No
        CF_Pin        = P_Pin      
        CF_PinSeq     = P_PinSeq   
        CF_Agt_Code   = P_Agt_Code 
        CF_TrnDate    = P_TrnDate  
        CF_Cur_Code   = P_Cur_Code 
        CF_AmtLC      = P_AmtLC    
        CF_AmtOC      = P_AmtOC    
        CF_CF_Year    = P_CF_Year  
        CF_CFDocNo    = P_CFDocNo   .


RETURN  "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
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
  DISPLAY LC_Year CB_Months REP-MSG1 REP-MSG2 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  ENABLE LC_Year CB_Months Bn_Print Bn_cancel 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Extract_CFlow C-Win 
PROCEDURE Extract_CFlow :
/*------------------------------------------------------------------------------
  Notes : - Check all Cflow for the current mnth and the Canc./Returned of the Prev. one (Always Except the in Acc = "A" )
            a- if Canc. and issued on the same month than nothin to add
            b- if issued on this month and canc no then add --> (Sign = 1)
            c- if issued prev month and canc. this month then substr --> (sign = -1)
          i- Extract all non #Acc trn.    
             a- Extract the non Com# 
              1- All Unpaid for Adv# 
              2-If unpaid with no Product case of Par# and Invoices (MCR# and MDR#)
              3- All unpaid that does ve a real Product (all Refernces except ADV#,Com#,MCR#,MDR#,OPF#,PAR#)
             b-Extract all the Com# (Comm Adj + Comm) than go to comfile and ComAdv
              and get the share of each type (L,NL)    
          ii - All #ACC ,Check if the pin "-" pinSeq does exist in tbl ="_LNLPINACC"
          iii- All Manual JV of Doc Source = "94" and veing a 3rd Acc of Class 5 .
------------------------------------------------------------------------------*/
DO WITH FRAME DEFAULT-FRAME :
DEFINE BUFFER B-Product FOR Product .
DEFINE VARIABLE LD_LCLifeCom AS DECIMAL    NO-UNDO.
DEFINE VARIABLE LD_LCNLifeCom AS DECIMAL   NO-UNDO.
/*DEFINE VARIABLE LD_LCToTCom AS DECIMAL    NO-UNDO.*/
DEFINE VARIABLE LD_LCTaxable AS DECIMAL    NO-UNDO.  /*total life taxable amount*/
DEFINE VARIABLE LD_LifeComShare AS DECIMAL    NO-UNDO.
DEFINE VARIABLE LI_Sign AS INTEGER    NO-UNDO.
DEFINE VARIABLE LI_SignedBy AS INTEGER    NO-UNDO.
DEFINE VARIABLE LI_Serial AS INTEGER    NO-UNDO.
DEFINE VARIABLE LD_InvPer AS DECIMAL    NO-UNDO.
DEFINE BUFFER BF-GLDocHdr FOR GLDocHdr .

FOR EACH CFLOWTRN WHERE CFLOWTRN.CFDate >= LD_Prev_FrDate  /*LD_FrDate*/
                    AND CFLOWTRN.CFDate <= LD_ToDate NO-LOCK :

    ASSIGN REP-MSG1 = "Control" + "  Ref." + STRING (CflowTrn.CFYear) + "/" + STRING (CflowTrn.CFDocno) + "@" + STRING (CFlowtrn.CFDate,"99/99/9999") 
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">"
           REP-MSG1:SCREEN-VALUE = REP-MSG1 
           REP-MSG2:SCREEN-VALUE = REP-MSG2 .
    PROCESS EVENTS.
    IF LL_Stopped THEN LEAVE.

    FIND FIRST CFlowDet WHERE CFLOWDet.CFYear  = CFLOWTRN.CFYear 
                          AND CFLOWDet.CFDocNo = CFLOWTRN.CFDocNo
                          AND CFLOWDET.CFMode <> "A"  NO-LOCK NO-ERROR . /*Exclude the pay in Acc*/
    IF NOT AVAIL CFlowDet THEN NEXT .
    LI_Sign = 1 .
    IF (Cflowtrn.Cfdate < LD_FrDate OR Cflowtrn.Cfdate > LD_ToDate) AND LOOKUP (CFLowdet.CFStatus,"C,5") = 0 THEN NEXT. /*Trn for the prev month should be the cancelled one only*/
    IF LOOKUP (CFLowdet.CFStatus,"C,5") > 0 THEN DO: /*Cancelled and Returned operations for the current mnth and the prev one*/
       IF NUM-ENTRIES (CFlowDet.Signedby,"/") >= 3 THEN DO :
          LI_SignedBy =  (INT (ENTRY(2,CFlowDet.Signedby,"/")) * 10000000 ) + INT (ENTRY(3,CFlowDet.Signedby,"/")) .
          FIND BF-GLDochdr WHERE BF-GLDochdr.Fiscal_Year = ENTRY(1,CFlowDet.Signedby,"/") /*Canc. Doc.*/
                             AND BF-GLDochdr.Station_No  = INT (ENTRY(2,CFlowDet.Signedby,"/"))
                             AND BF-GLDochdr.Doc_No      = INT (ENTRY(3,CFlowDet.Signedby,"/"))  NO-LOCK NO-ERROR .
          IF NOT AVAIL BF-GLDochdr  THEN NEXT .
          IF CFlowTrn.CFDate >= LD_Frdate AND CFlowTrn.CFDate <= LD_ToDate THEN DO :  /*Trn of Current mnth */
             IF BF-GLDochdr.Doc_Date  >= LD_Frdate AND BF-GLDochdr.Doc_Date  <= LD_ToDate THEN /*Canc of this mnth*/
                NEXT .
             ELSE 
                LI_Sign = 1 .
          END.
          ELSE DO: /*trn of other mnths*/
             IF BF-GLDochdr.Doc_Date  >= LD_Frdate AND BF-GLDochdr.Doc_Date  <= LD_ToDate THEN /*Canc of this mnth*/
                Li_Sign = -1 .
          ELSE 
             NEXT  .
          END.
       END.
       ELSE 
           NEXT .
    END.

    FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear  = CFLOWTRN.CFYear 
                        AND CFLOWSTL.CFDocNo = CFLOWTRN.CFDocNo NO-LOCK :
        IF CFlowstl.Refercode <> "#ACC" THEN DO:
           FIND UNPAID WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode 
                         AND UNPAID.SerialNo  = CFLOWSTL.SerialNo NO-LOCK  NO-ERROR . /*,
            EACH Product WHERE Product.Product = Unpaid.Product NO-LOCK :         */
           IF NOT AVAIL Unpaid THEN NEXT.
           IF CFLOWSTL.Refercode <> "COM#" THEN DO:
              IF CFLOWSTL.Refercode ="ADV#" THEN DO: /*Unpaid ref.ADV# Advance on Com*/
                 FIND ComAdv WHERE COMADV.AdvSerNo =  Unpaid.Serialno NO-LOCK NO-ERROR .
                 IF NOT AVAIL ComAdv THEN NEXT .
                 IF NUM-ENTRIES (ComAdv.AdjDetails,"|") >= 3 THEN DO: 
                    RUN CREATE_CashFlow ("C",TRIM (ENTRY (3,ComAdv.AdjDetails,"|")) ,Unpaid.ReferCode,Unpaid.Serialno,Unpaid.Product,
                                         Unpaid.Policy_No,unpaid.Pin,unpaid.PinSeq,Unpaid.Agt_code,IF LI_Sign = -1 THEN BF-GLDochdr.Doc_Date ELSE Cflowtrn.CFDate,
                                         CflowStl.Cur_Code,(CflowStl.LCPaid * LI_Sign),(CflowStl.OCPaid * LI_Sign),CflowStl.CFYear,
                                         (IF LI_Sign = -1 THEN LI_SignedBy ELSE CflowStl.CFDocNo) ) . 
                 END.
              END.
              ELSE DO :
                 FIND Product WHERE Product.Product = Unpaid.Product NO-LOCK NO-ERROR .
                 IF NOT AVAIL Product THEN DO:
                    IF LOOKUP (Unpaid.Refercode , "PAR#,MCR#,MDR#") > 0  AND NUM-ENTRIES (unpaid.otherdata,"|") >= 2 THEN DO: /* unpaid.otherdata = L-per%of lie|N-per%of Non life|*/
                       IF DEC (ENTRY (2,ENTRY (1,unpaid.otherdata,"|"),"-")) <> 0 THEN  DO : /*per% of Life*/
                          ASSIGN LD_InvPer =  DEC (ENTRY (2,ENTRY (1,unpaid.otherdata,"|"),"-")) / 100 .
                          RUN CREATE_CashFlow ( "C",ENTRY (1,ENTRY (1,unpaid.otherdata,"|"),"-"), Unpaid.ReferCode,Unpaid.Serialno,Unpaid.Product,
                                               Unpaid.Policy_No,unpaid.Pin,unpaid.PinSeq,Unpaid.Agt_code,IF LI_Sign = -1 THEN BF-GLDochdr.Doc_Date ELSE Cflowtrn.CFDate,
                                               CflowStl.Cur_Code,(LD_InvPer * CflowStl.LCPaid * LI_Sign), (LD_invPer * CflowStl.OCPaid * LI_Sign),CflowStl.CFYear,
                                               (IF LI_Sign = -1 THEN LI_SignedBy ELSE CflowStl.CFDocNo)) . 
                       END.
                       IF DEC (ENTRY (2,ENTRY (2,unpaid.otherdata,"|"),"-")) <> 0 THEN DO:
                          ASSIGN LD_InvPer =   DEC (ENTRY (2,ENTRY (2,unpaid.otherdata,"|"),"-")) / 100 .
                          RUN CREATE_CashFlow ( "C",ENTRY (1,ENTRY (2,unpaid.otherdata,"|"),"-"), Unpaid.ReferCode,Unpaid.Serialno,Unpaid.Product,
                                                Unpaid.Policy_No,unpaid.Pin,unpaid.PinSeq,Unpaid.Agt_code,IF LI_Sign = -1 THEN BF-GLDochdr.Doc_Date ELSE Cflowtrn.CFDate,
                                                CflowStl.Cur_Code,(LD_InvPer * CflowStl.LCPaid * LI_Sign),(LD_InvPer * CflowStl.OCPaid * LI_Sign),CflowStl.CFYear,
                                                (IF LI_Sign = -1 THEN LI_SignedBy ELSE CflowStl.CFDocNo)) . 
                       END.
                    END.
                    ELSE
                       NEXT .
                 END.
                 ELSE
                    RUN CREATE_CashFlow ( "C",Product.Category ,Unpaid.ReferCode,Unpaid.Serialno,Unpaid.Product,
                                         Unpaid.Policy_No,unpaid.Pin,unpaid.PinSeq,Unpaid.Agt_code,IF LI_Sign = -1 THEN BF-GLDochdr.Doc_Date ELSE Cflowtrn.CFDate,
                                         CflowStl.Cur_Code,(CflowStl.LCPaid * LI_Sign),(CflowStl.OCPaid * LI_Sign),CflowStl.CFYear,
                                        (IF LI_Sign = -1 THEN LI_SignedBy ELSE CflowStl.CFDocNo)) . 
              END.
           END.
           ELSE DO: /*Unpaid ref.COM#*/
             FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SERIALNO NO-LOCK NO-ERROR .              
             IF AVAIL COMBRD THEN DO:
                ASSIGN /*LD_LCToTCom   = 0 */
                       LD_LCTaxable  = 0    
                       LD_LCLifeCom  = 0
                       LD_LCNLifeCom = 0 .
                /*Extract the %Share of Life and Non Life from Comm and Adj. on Comm */
                FOR EACH COMFILE WHERE COMFILE.Agt_Code = combrd.Agt_code
                                   AND COMFILE.ComValue = combrd.brddate
                                   AND COMFILE.Cur_Code = COMBRD.Cur_Code 
                                   /*AND Comfile.RecType <> "6" */ /*Exclude the Adv com. */ NO-LOCK  :
                    FIND Agents WHERE Agents.Agt_Code = combrd.Agt_code NO-LOCK NO-ERROR .
                    /*ASSIGN LD_LCToTCom  = LD_LCToTCom + (COMFILE.LC_ComAmt + COMFILE.LC_Discount) 
                           LD_LCTaxable = IF NOT AGENTS.Agt_Tax THEN  0
                                          ELSE (LD_LCTaxable  + (  IF LOOKUP (COMFILE.Rectype ,"0,1,2,3" ) > 0 THEN (comfile.LC_ComAmt + Comfile.LC_discount) ELSE 0 )) .*/

                    IF LOOKUP (COMFILE.Rectype , "3,6") = 0 THEN DO:
                       FIND SubFyl WHERE SUBFYL.Sub_SerNo = COMFILE.ComSerNo NO-LOCK  NO-ERROR .
                       IF NOT AVAIL Subfyl THEN NEXT .
                       FIND B-Product WHERE B-Product.Product = Subfyl.Product NO-LOCK NO-ERROR .
                       IF NOT AVAIL B-Product THEN NEXT .
                       IF B-product.Category = "L" THEN DO:
                          ASSIGN LD_LCLifeCom  = LD_LCLifeCom  + (COMFILE.LC_ComAmt + COMFILE.LC_Discount) 
                                 LD_LCTaxable = IF NOT AGENTS.Agt_Tax THEN  0
                                                ELSE (LD_LCTaxable  + (  IF LOOKUP (COMFILE.Rectype ,"0,1,2,3" ) > 0 THEN (comfile.LC_ComAmt + Comfile.LC_discount) ELSE 0 )).
                       END.
                       /*ELSE
                          LD_LCNLifeCom = LD_LCNLifeCom + (COMFILE.LC_ComAmt + COMFILE.LC_Discount) .*/
                    END.
                    ELSE DO:
                       FIND COMADV WHERE COMADV.AdvSerNo  = COMFILE.ComSerNo NO-LOCK NO-ERROR.
                       IF NOT AVAIL COMADV THEN NEXT .
                       IF NUM-ENTRIES (ComAdv.AdjDetails,"|") >= 3 THEN DO:
                          IF TRIM (ENTRY (3,ComAdv.AdjDetails,"|")) = "L"  THEN
                             ASSIGN LD_LCLifeCom  = LD_LCLifeCom  + /*(IF TRIM (ENTRY (3,ComAdv.AdjDetails)) = "L"  THEN*/ COMFILE.LC_ComAmt + COMFILE.LC_Discount
                                    LD_LCTaxable = IF NOT AGENTS.Agt_Tax THEN  0
                                                   ELSE (LD_LCTaxable  + (  IF LOOKUP (COMFILE.Rectype ,"0,1,2,3" ) > 0 THEN (comfile.LC_ComAmt + Comfile.LC_discount) ELSE 0 )).
                                 /*LD_LCNLifeCom = LD_LCNLifeCom + (IF TRIM (ENTRY (3,ComAdv.AdjDetails)) = "NL" THEN (COMFILE.LC_ComAmt + COMFILE.LC_Discount) ELSE 0 ).*/
                       END.
                    END.
                END.
                LD_LCLifeCom = LD_LCLifeCom - ROUND (((LD_LCTaxable * LD_TAxRate) / 100) ,LI_RoundTo [INT(Combrd.Cur_Code)]) .
                IF LD_LCLifeCom <> 0 AND Combrd.LC_Net <> 0 THEN DO : /*Create the Life com.Paid Share*/
                   RUN CREATE_CashFlow ("C","L",Unpaid.ReferCode,Unpaid.Serialno,Unpaid.Product,
                                        Unpaid.Policy_No,unpaid.Pin,unpaid.PinSeq,Unpaid.Agt_code ,IF LI_Sign = -1 THEN BF-GLDochdr.Doc_Date ELSE Cflowtrn.CFDate,
                                        CflowStl.Cur_Code,
                                        ROUND (Li_Sign * CflowStl.LCPaid * ( LD_LCLifeCom / Combrd.LC_Net /*(LD_LCLifeCom + LD_LCNLifeCom)*/ ),LI_RoundTo [INT(LC_LCurCode)]),
                                        ROUND (Li_Sign * CflowStl.OCPaid * ( LD_LCLifeCom / Combrd.LC_Net /*(LD_LCLifeCom + LD_LCNLifeCom)*/ ),LI_RoundTo [INT(CflowStl.Cur_Code)]),
                                        CflowStl.CFYear,
                                        (IF LI_Sign = -1 THEN LI_SignedBy ELSE CflowStl.CFDocNo)) .
                    
                END.
                /*the remainder of Com# total will be the Non life share */
                LD_LCNLifeCom = Combrd.LC_Net - LD_LCLifeCom .
                IF  LD_LCNLifeCom <> 0 AND Combrd.LC_Net <> 0  THEN DO : /*Create Non Life com. Paid Share*/
                   RUN CREATE_CashFlow ("C","NL",Unpaid.ReferCode,Unpaid.Serialno,Unpaid.Product,
                                        Unpaid.Policy_No,unpaid.Pin,unpaid.PinSeq,Unpaid.Agt_code,IF LI_Sign = -1 THEN BF-GLDochdr.Doc_Date ELSE Cflowtrn.CFDate,
                                        CflowStl.Cur_Code,
                                        ROUND (Li_Sign * CflowStl.LCPaid * ( LD_LCNLifeCom / Combrd.LC_Net ),LI_RoundTo [INT(LC_LCurCode)]),
                                        ROUND (Li_Sign * CflowStl.OCPaid * ( LD_LCNLifeCom / Combrd.LC_Net ),LI_RoundTo [INT(CflowStl.Cur_Code)]),
                                        CflowStl.CFYear,
                                        (IF LI_Sign = -1 THEN LI_SignedBy ELSE CflowStl.CFDocNo)).
                END.
             END.
           END.
        
        /*PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE.*/
            ASSIGN REP-MSG1 = (IF Unpaid.Product <> "" THEN  "Policy No : "  + Unpaid.Product + "/" + STRING (Unpaid.Policy_No)  ELSE " " ) +
                             "  Ref." + CflowStl.Refercode + "/" + STRING (CflowStl.SerialNo)  
                   REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">"
                   REP-MSG1:SCREEN-VALUE = REP-MSG1 
                   REP-MSG2:SCREEN-VALUE = REP-MSG2 .
        END.
        ELSE DO: /*in Acc trans. #ACC */
           FOR EACH GLDocDet WHERE GLDocDet.Fiscal_Year = STRING (Cflowstl.CFYear)
                               AND GLDocDet.Station_No  = INT (CFlowStl.CfDocno / 10000000)
                               AND GLDocDet.Doc_no      = CFlowStl.CfDocno - INT (CFlowStl.CfDocno / 10000000) * 10000000 NO-LOCK ,
                EACH GLDocHdr WHERE GLDocHdr.Fiscal_Year = GLDocDet.Fiscal_Year
                                AND GLDocHdr.Station_No  = GLDocDet.Station_No
                                AND GLDocHdr.Doc_no      = GLDocDet.Doc_no
                                AND GLDocHdr.Posted
                                AND GLDocHdr.Balanced NO-LOCK:
                FIND Codes WHERE tbl_name   = "_LNLPINACC" 
                             AND CODES.CODE = String (GlDocDet.Pin) + "-" + STRING (GLDocDet.Pin_Seq,"99") NO-LOCK NO-ERROR .
                IF AVAIL Codes THEN DO:
                   RUN CREATE_CashFlow ("A",TRIM (Codes.Eng_Short) /*L for life and NL for Non Life*/ ,CFlowstl.ReferCode,CFlowstl.SerialNo,"",
                                        0,GLDocDet.Pin,GLDocDet.Pin_Seq,"",IF LI_Sign = -1 THEN BF-GLDochdr.Doc_Date ELSE GLDocDet.Doc_Date,
                                        GLDocDet.Org_Cur,
                                        Li_Sign * GLDocDet.LC_Amount,Li_Sign * GLDocDet.OC_Amount,INT (GLDocDet.Fiscal_Year),
                                        (IF LI_Sign = -1 THEN LI_SignedBy ELSE CflowStl.CFDocNo)).
                   ASSIGN REP-MSG1 = "Extractin In A/c For Pin " + Codes.CODE 
                   REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">"
                   REP-MSG1:SCREEN-VALUE = REP-MSG1 
                   REP-MSG2:SCREEN-VALUE = REP-MSG2 .
                END.
           END. /*end each GlDocDet*/ 
        END. /*end in Acc Trans. */
    END. /*end each cflowstl*/
END. /*end each cflowtrn*/

IF NOT LL_Stopped THEN DO:
   RUN GET_EC .
END.
/*Man JV*/
IF NOT LL_Stopped THEN DO:
   RUN GET_MANJV .
END.



RETURN "" .
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET_EC C-Win 
PROCEDURE GET_EC :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE VARIABLE LD_InvPer AS DECIMAL    NO-UNDO.
DEF VAR LC_CYCodes       AS CHAR EXTENT 99   NO-UNDO.
DEF VAR LD_CYRates       AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LI_RoundTo       AS INT  EXTENT 99   NO-UNDO.
DO:
  DO WITH FRAME DEFAULT-FRAME :
    FOR EACH CCardSp NO-LOCK ,
        EACH CCBatch WHERE CCBatch.cc_id      = CCardSp.cc_id 
                       AND CCBatch.BatchDate >= LD_FrDate
                       AND CCBatch.BatchDate <= LD_ToDate
                       AND CCBatch.StatusCode = "S" NO-LOCK ,
        EACH CCollect WHERE CCOLLECT.CC_Id      = CCARDSP.CC_Id
                        AND CCOLLECT.BatchDate  = CCBatch.BatchDate
                        AND CCOLLECT.Cur_Code   = CCBatch.Cur_Code
                        AND CCOLLECT.OPCFees    = NO
                        AND CCOLLECT.StatusCode = "P" NO-LOCK :

        PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE.
        IF LD_CYRates[INT(CCOLLECT.Cur_Code)] = 0  THEN DO:
           FIND Currency WHERE Currency.Cur_code = CCOLLECT.Cur_Code NO-LOCK NO-ERROR .
           ASSIGN LI_RoundTo[INT(CCOLLECT.Cur_Code)] = CURRENCY.Nbr_Dec.
           RUN lib\GetCYRat.p (CCOLLECT.BatchDate, CCOLLECT.Cur_Code, OUTPUT LD_CYRates[INT(CCOLLECT.Cur_Code)]).
        END.
        FIND Unpaid WHERE Unpaid.ReferCode = "POL#" AND Unpaid.serialNo = CCOLLECT.SUB_SERNO NO-LOCK NO-ERROR .
        IF NOT AVAIL Unpaid THEN DO:
           FIND Unpaid WHERE Unpaid.ReferCode = "REF#" AND Unpaid.serialNo = CCOLLECT.SUB_SERNO NO-LOCK NO-ERROR .
           IF NOT AVAIL Unpaid THEN NEXT .
        END.
        FIND Product WHERE Product.Product = Unpaid.Product NO-LOCK NO-ERROR .
        RUN CREATE_CashFlow ( "E",Product.Category ,Unpaid.ReferCode,Unpaid.Serialno,Unpaid.Product,
                                         Unpaid.Policy_No,unpaid.Pin,unpaid.PinSeq,Unpaid.Agt_code,CCollect.BatchDate,
                                         CCollect.Cur_Code,ROUND(CCollect.AmtFC * LD_CYRates[INT(CCOLLECT.Cur_Code)],LI_RoundTo[INT(CCOLLECT.Cur_Code)]) ,CCollect.AmtFC,"",
                                        "") . 
        ASSIGN REP-MSG1 = "Policy No : "  + Unpaid.Product + "/" + STRING (Unpaid.Policy_No)   +
                             "  Ref." + Unpaid.Refercode + "/" + STRING (Unpaid.SerialNo)  
                   REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">"
                   REP-MSG1:SCREEN-VALUE = REP-MSG1 
                   REP-MSG2:SCREEN-VALUE = REP-MSG2 . 

   
    END.
  END.
END.
RETURN "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET_MANJV C-Win 
PROCEDURE GET_MANJV :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE VARIABLE LD_InvPer AS DECIMAL    NO-UNDO.
DO:
  DO WITH FRAME DEFAULT-FRAME :
   FOR EACH GLDocHdr  WHERE GLDocHdr.Posted
                        AND GLDocHdr.Balanced
                        AND GLDocHdr.Doc_date  >= LD_FrDate
                        AND GLDocHdr.Doc_date  <= LD_ToDate
                        AND GLDocHdr.Doc_source = "94"
                        AND NUM-ENTRIES (GLDocHdr.Link_Refer,"|") >= 2 NO-LOCK ,
       EACH GLDocDet WHERE  GLDocDet.Fiscal_Year = GLDocHdr.Fiscal_Year 
                       AND  GLDocDet.Station_no  = GLDocHdr.Station_no
                       AND  GLDocDet.Doc_no      = GLDocHdr.Doc_no 
                       AND  SUBSTR (GLDocDet.GL_no,1,1) = "5"
                       AND  GLDocDet.Third_party  NO-LOCK :
      PROCESS EVENTS.
      IF LL_Stopped THEN LEAVE.
      ASSIGN LD_InvPer = 0 .
      IF DEC (ENTRY (2,ENTRY (1,GLDocHdr.Link_Refer,"|"),"-")) <> 0 THEN  DO : /*per% of Life*/
         ASSIGN LD_InvPer =  DEC (ENTRY (2,ENTRY (1,GLDocHdr.Link_Refer,"|"),"-")) / 100 .
         RUN CREATE_CashFlow ( "M",ENTRY (1,ENTRY (1,GLDocHdr.Link_Refer,"|"),"-"),GLDochdr.Doc_Source,GLDocDet.GL_No,/*GLDocHdr.Link_Refer*/ "",
                               GLDocDet.Doc_Seq,GLDocDet.Pin,GLDocDet.Pin_Seq,"",GLDochdr.Doc_Date ,
                               GLDocDet.Org_Cur,(LD_InvPer * GLDocDet.LC_Amount), (LD_invPer * GLDocDet.OC_Amount),INT (GLDocDet.Fiscal_Year),
                               STRING (GLDocDet.Station_no * 10000000 + GLDocDet.Doc_No)) . 
      END.
      IF DEC (ENTRY (2,ENTRY (2,GLDocHdr.Link_Refer,"|"),"-")) <> 0 THEN DO:
         ASSIGN LD_InvPer =   DEC (ENTRY (2,ENTRY (2,GLDocHdr.Link_Refer,"|"),"-")) / 100 .
         RUN CREATE_CashFlow ( "M",ENTRY (1,ENTRY (2,GLDocHdr.Link_Refer,"|"),"-"),GLDochdr.Doc_Source,GLDocDet.GL_No,/*GLDocHdr.Link_Refer*/ "",
                               GLDocDet.Doc_Seq,GLDocDet.Pin,GLDocDet.Pin_Seq,"",GLDochdr.Doc_Date ,
                               GLDocDet.Org_Cur,(LD_InvPer * GLDocDet.LC_Amount),(LD_InvPer * GLDocDet.OC_Amount),INT (GLDocDet.Fiscal_Year),
                               STRING (GLDocDet.Station_no * 10000000 + GLDocDet.Doc_No)) . 
      END.
      ASSIGN REP-MSG1 = "Extracting Manual JV " + STRING (GLDocDet.Station_no * 10000000 + GLDocDet.Doc_No) 
                   REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">"
                   REP-MSG1:SCREEN-VALUE = REP-MSG1 
                   REP-MSG2:SCREEN-VALUE = REP-MSG2 .

   END.   
  END.
END.
RETURN "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

