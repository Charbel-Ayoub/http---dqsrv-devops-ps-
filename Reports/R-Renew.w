&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*----------------------------------------------------------------------------------------------------

         File: dev\Wassim\NisRen.w
         
         Description: Renewals per product or Branch
         
         Author: Wassim EL-DEEK
 
         Notes : Associated files : R-SPrint.w ( modified version of r-print.w ).
         
------------------------------------------------------------------------------------------------------*/
{incl\sysvar.i}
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
&SCOPED-DEFINE REP_NAME     "GenRenewal"
&SCOPED-DEFINE REP_DESC     "Renewals"
&SCOPED-DEFINE REP_TABLE    POLCOM
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "Insur\reports\" /* "reports\reports.prl" */
&SCOPED-DEFINE PROG_NAME    "Renewal_Lists.w"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "Insur\reports\reports2.prl" 
&SCOPED-DEFINE MNTH-LIST    "January,February,March,April,May,June,July,August,September,October,November,December"

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
/*DEF VAR LC_LocType          AS CHAR NO-UNDO.
DEF VAR LC_FromDate           AS CHAR NO-UNDO.
DEF VAR LC_ToDate             AS CHAR NO-UNDO.
DEF VAR LC_Month              AS CHAR NO-UNDO.*/

DEF VAR LC_Address            AS  CHAR NO-UNDO.
DEF VAR SEL_Product           AS  CHAR NO-UNDO.  
DEF VAR CurrMon               AS  INT  NO-UNDO.
DEF VAR SCurrMon              AS  CHAR NO-UNDO.
DEF VAR CurrYear              AS  INT  NO-UNDO.
DEF VAR SCurrYear             AS  CHAR NO-UNDO. 
DEF VAR CovList               AS  CHAR NO-UNDO.
DEF VAR EXPDATE               AS  DATE NO-UNDO FORMAT "99/99/9999".
DEF VAR strEXPDATE            AS  CHAR NO-UNDO.
DEF VAR BegDate               AS  DATE NO-UNDO FORMAT "99/99/9999".
DEF VAR StrBegDate            AS  CHAR NO-UNDO.
DEF VAR IsIt_Product          AS  LOG  NO-UNDO.  

DEF VAR report-list           AS  CHAR NO-UNDO.
DEF VAR report-count          AS  INT  NO-UNDO.
DEF VAR report-number         AS  INT  NO-UNDO.
DEF VAR Rep-ToOpen            AS  CHAR NO-UNDO.
DEF VAR Tmpl-Code             AS  CHAR NO-UNDO.
DEF VAR REP-OP                AS  LOG  NO-UNDO.
DEF VAR myTitle               AS  CHAR NO-UNDO.

DEF TEMP-TABLE Prd-LIST
    FIELD Prod-Name   AS  CHAR
    FIELD Prod-Desc   AS  CHAR
    FIELD Report-Name AS  CHAR  
    FIELD Prod-Branch AS  CHAR
    INDEX Prod-Name   IS UNIQUE PRIMARY Prod-Name ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Product cmb-Month cmb-Year Btn_Print ~
Btn_PrintLst Btn_Cancel rsFOR 
&Scoped-Define DISPLAYED-OBJECTS Product cmb-Month cmb-Year rsFOR 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 16 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print By Item" 
     SIZE 15.8 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_PrintLst 
     LABEL "Print Listing" 
     SIZE 16 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cmb-Month AS CHARACTER FORMAT "X(9)":U INITIAL "0" 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "January","February","March","April","May","June","July","August","September","October","November","December" 
     SIZE 26 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cmb-Year AS CHARACTER FORMAT "X(8)":U INITIAL ? 
     LABEL "Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 26 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 50.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Product AS CHARACTER FORMAT "X(8)":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE rsFOR AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Product", 1,
"Branch", 2
     SIZE 14 BY 2.38 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 84.4 BY 3.1.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64 BY 4.48.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.6 BY 4.48.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Product AT ROW 1.95 COL 17 COLON-ALIGNED NO-LABEL
     cmb-Month AT ROW 5.86 COL 10.4 COLON-ALIGNED
     cmb-Year AT ROW 7.43 COL 10.4 COLON-ALIGNED
     Btn_Print AT ROW 5.1 COL 68.6 HELP
          "Generate Report"
     Btn_PrintLst AT ROW 6.48 COL 68.6 HELP
          "Generate Report"
     Btn_Cancel AT ROW 7.86 COL 68.6
     rsFOR AT ROW 1.71 COL 4 NO-LABEL
     LC_Product AT ROW 1.95 COL 34 NO-LABEL
     RECT-2 AT ROW 1.24 COL 2
     RECT-3 AT ROW 4.86 COL 2
     RECT-4 AT ROW 4.86 COL 66.8
     " Renewals for the month of:" VIEW-AS TEXT
          SIZE 27.4 BY .62 AT ROW 4.62 COL 4.2
     SPACE(55.79) SKIP(4.46)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Renewals"
         CANCEL-BUTTON Btn_Cancel.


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
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_Product IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Renewals */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Renewals */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Renewals */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print By Item */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN REP-OP = FALSE.
   RUN Generate(INPUT REP-OP).
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint...".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_PrintLst
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_PrintLst Main-Dlg
ON CHOOSE OF Btn_PrintLst IN FRAME Main-Dlg /* Print Listing */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN REP-OP = TRUE.
   RUN Generate(INPUT REP-OP).
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_PrintLst:LABEL  = "Reprint List".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cmb-Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cmb-Month Main-Dlg
ON VALUE-CHANGED OF cmb-Month IN FRAME Main-Dlg /* Month */
DO:
  ASSIGN sCurrMon = cmb-Month:SCREEN-VALUE.
  RUN Get_MonVal (sCurrMon, output CurrMon).
  IF CurrMon < MONTH(TODAY) and CurrYear = YEAR(TODAY) THEN DO:
    ASSIGN  cmb-Year = STRING(CurrYear + 1)
            cmb-Year:SCREEN-VALUE = STRING(CurrYear + 1)
            CurrYear = CurrYear + 1.
  END.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cmb-Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cmb-Year Main-Dlg
ON VALUE-CHANGED OF cmb-Year IN FRAME Main-Dlg /* Year */
DO:
  ASSIGN SCurrYear = cmb-Year:SCREEN-VALUE
         CurrYear = INTEGER(SCurrYear)
         cmb-Month.
           
  IF CurrYear = YEAR(TODAY) AND CurrMon < MONTH(TODAY) THEN DO:
    MESSAGE "Cannot have a date < Today's date !!" VIEW-AS ALERT-BOX ERROR.
    ASSIGN  cmb-Year = STRING(CurrYear + 1)
            cmb-Year:SCREEN-VALUE = STRING(CurrYear + 1)
            CurrYear = CurrYear + 1.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON ANY-KEY OF Product IN FRAME Main-Dlg
DO:
  assign {&self-name}.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON HELP OF Product IN FRAME Main-Dlg
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Product
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  IF integer(rsfor:screen-value) = 1 then RUN help\Product.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 2 then RUN help\Br_code.w(True, INPUT-OUTPUT LC_RETURN).
     
  IF LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&Desc-Field}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
       
  END.
  APPLY "ENTRY" TO SELF.
  &UNDEFINE DESC-FIELD
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON LEAVE OF Product IN FRAME Main-Dlg
DO:
   assign {&self-name}.
   if trim(Product) <> "" then do:
      if integer(rsfor:screen-value) = 1 then run lib\getprod.p(Product,false,output lc_work).
      else if integer(rsfor:screen-value) = 2 then run lib\getbrnch.p(Product,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else do: 
         assign lc_Product:screen-value = lc_work.
        
      end.   
   end.
   else do: 
      Assign lc_Product:screen-value = "All".
   end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsFOR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsFOR Main-Dlg
ON VALUE-CHANGED OF rsFOR IN FRAME Main-Dlg
DO:
     assign {&self-name}.
     assign lc_product                  = "All"
            product                     = ""
            lc_product:screen-value     = "All"
            product:screen-value        = "".
    /* run enablersproduct.*/
    
    IF rsFOR = 1 THEN
        ASSIGN IsIt_Product = Yes.
    ELSE
        ASSIGN IsIt_Product = No.
        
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
   
   RUN Get_InitValues.
   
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
  DISPLAY Product cmb-Month cmb-Year rsFOR 
      WITH FRAME Main-Dlg.
  ENABLE Product cmb-Month cmb-Year Btn_Print Btn_PrintLst Btn_Cancel rsFOR 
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
-------------------------------------------------------------------------------*/
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_RepName2     AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR REC_NBR         AS INT  NO-UNDO.
DEF VAR INS_TYPE        AS CHAR NO-UNDO.
DEF VAR REC_TYPE        AS CHAR NO-UNDO.
DEF VAR STATUS_CODE     AS CHAR NO-UNDO.
DEF VAR REP-FOUND       AS LOG  NO-UNDO.
DEF VAR PROD-LIST       AS CHAR NO-UNDO.
DEF VAR LIST-LEN        AS INT  NO-UNDO.
DEF VAR EDAY            AS INT  NO-UNDO FORMAT 99.
DEF VAR EMON            AS INT  NO-UNDO FORMAT 99.
DEF VAR EYEAR           AS INT  NO-UNDO.
DEF VAR PC_PRINTER      AS CHAR NO-UNDO.
DEF VAR LC_RepDesc      AS CHAR NO-UNDO.
DEF VAR PC_PrintDest    AS CHAR NO-UNDO.
DEF VAR LI_From         AS INT  NO-UNDO.
DEF VAR LI_To           AS INT  NO-UNDO.
DEF VAR FixFilter       AS CHAR NO-UNDO.
DEF VAR LL_Choice       AS LOG  NO-UNDO. 

DEF INPUT PARAMETER pLIST  AS LOG  NO-UNDO.

ASSIGN REC_NBR = 0
       INS_TYPE = "".

DO WITH FRAME MAIN-DLG:
  /* Set the report parameters: */
   ASSIGN
        LC_RepLib =  {&REP_LIB}
        LC_RepName = {&REP_NAME}
        LC_Title = {&Rep_Desc}
        REC_TYPE = "1"
        STATUS_CODE = "I"
        REP-FOUND = FALSE
        myTitle = "RENEWAL LIST FOR THE MONTH OF " + cmb-Month + " " + cmb-Year
        LC_OtherParameters = 'myTitle = ' + myTitle 
        LI_Copies = 0              /* Set to 0 to enable the user to choose */
        LC_FilterType = "O".       /* O=Override   E=Entire report  S=use report filter   ?=get input from user */

   FOR EACH Prd-List:
       DELETE Prd-List.
   END. 
  
   ASSIGN LC_RepLib = GetProgram (LC_Replib, GL_Develop).    
   RUN aderb\_getname.p (LC_RepLib, OUTPUT report-list, OUTPUT report-count).
   RUN LIB\LastDate.p(CurrMon, CurrYear, OUTPUT EXPDATE).
   
   ASSIGN EDAY = DAY(EXPDATE)
          EMON = MONTH(EXPDATE)
          EYEAR = YEAR(EXPDATE)
          strEXPDATE = string(EMON,"99") + "/" + string(EDAY,"99") + "/" + string(EYEAR,"9999")
          StrBegDate = string(EMON,"99") + "/" + "01/" + string(EYEAR,"9999").

    /* Search for the report to be opened, in the library.. ****************************/

    FOR EACH PRODUCT WHERE (IsIt_Product AND (PRODUCT = "" 
                                            OR  PRODUCT.PRODUCT = PRODUCT)) 
                          OR (Not IsIt_Product AND PRODUCT.BR_Code = PRODUCT):
      CREATE Prd-List.
      ASSIGN Prod-Name   = PRODUCT.PRODUCT
             Prod-Desc   = PRODUCT.Prod_Desc
             Prod-Branch = PRODUCT.BR_Code.
             LC_RepName  = {&Rep_Name}.
      
      ASSIGN lc_Work = (IF pLIST THEN "Renewal_List" ELSE "Renewal")
             lc_RepName = Lc_Repname + (IF pLIST THEN "_List" ELSE "").
      
/*      MESSAGE PRODUCT.PRODUCT + LC_Work SKIP LOOKUP(PRODUCT.PRODUCT + LC_Work,report-list) SKIP
 *               PRODUCT.TemplateCode + LC_Work SKIP  LOOKUP(PRODUCT.TemplateCode + LC_Work,report-list).*/
      IF LOOKUP(PRODUCT.PRODUCT + LC_Work,report-list) > 0 THEN 
         ASSIGN LC_RepName = PRODUCT.PRODUCT + LC_Work.
      ELSE IF LOOKUP(PRODUCT.TemplateCode + LC_Work,report-list) > 0 THEN
         ASSIGN LC_RepName = PRODUCT.TemplateCode + LC_Work.
      ASSIGN Prd-List.Report-Name = LC_RepName.   
    END.
        
       /** use the modified version of r-print.w to return the parameters without printing the report *****/
    RUN REPORTS\r-sprint.w (INPUT  LC_Title, 
                               OUTPUT PC_Printer, OUTPUT PC_PrintDest, OUTPUT LI_From, OUTPUT LI_To,
                               INPUT-OUTPUT LI_Copies).
   
    IF PC_PRINTER <> "" THEN DO:
       ASSIGN LL_CHOICE = TRUE.
       FOR EACH PRD-LIST NO-LOCK:
           
           IF IsIt_Product AND PRODUCT = "" THEN 
              MESSAGE "Do you want to Print Product:" skip(1)
                       prod-name VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL UPDATE LL_CHOICE.
         
           IF LL_CHOICE = TRUE THEN DO:
              ASSIGN LC_FILTER  = 'POLCOM.PRODUCT = ' + "'" + Prd-List.Prod-Name + "'" + ' AND POLCOM.Rec_Type = "1"' 
                                + ' AND POLCOM.Status_Code = "I"' /*AND Next_Premium >= ' + STREXPDATE */
                                + ' AND POLCOM.Expiry <= ' + STREXPDATE
                                + ' AND POLCOM.Expiry >= ' + StrBegDate
                     LC_RepName = Prd-List.Report-Name 
                     LC_OtherParameters = LC_OtherParameters + CHR(10) + " cProduct = " + PRD-LIST.prod-desc.

              IF GL_DEVELOP THEN MESSAGE LC_FILTER SKIP "REPORT " LC_REPNAME.
              RUN REPORTS\r-print.p (LC_RepLib, LC_RepName, LC_FilterType, LC_Filter, PC_Printer, 
                                     LC_OtherParameters, 
                                     LC_RepDesc, PC_PrintDest, LI_Copies, LI_From, LI_To).
           END. 
           ELSE IF LL_CHOICE <> FALSE THEN RETURN.    
       END.      
    END.
 END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_InitValues Main-Dlg 
PROCEDURE Get_InitValues :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-DLG:

    ASSIGN CurrMon = MONTH(TODAY)
           CurrYear = YEAR(TODAY).

    RUN Get_MonName(input CurrMon,OUTPUT SCurrMon).
    ASSIGN cmb-Month = SCurrMon.

    cmb-Year:ADD-FIRST(STRING(CurrYear + 1)).
    cmb-Year:ADD-FIRST(STRING(CurrYear)).

    ASSIGN cmb-Year = STRING(CurrYear).       
    ASSIGN IsIt_Product = yes.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_MonName Main-Dlg 
PROCEDURE Get_MonName :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

 DEF INPUT  PARAMETER MonVal     AS  INT     NO-UNDO.
 DEF OUTPUT PARAMETER MonName    AS  CHAR    NO-UNDO.      
 
 ASSIGN MonName = ENTRY(MonVal,{&MNTH-LIST},",").
 
 /*
 CASE MonVal:
    WHEN 1  THEN ASSIGN MonName = "January".
    WHEN 2  THEN ASSIGN MonName = "February".
    WHEN 3  THEN ASSIGN MonName = "March".
    WHEN 4  THEN ASSIGN MonName = "April".
    WHEN 5  THEN ASSIGN MonName = "May".
    WHEN 6  THEN ASSIGN MonName = "June".
    WHEN 7  THEN ASSIGN MonName = "July".
    WHEN 8  THEN ASSIGN MonName = "August".
    WHEN 9  THEN ASSIGN MonName = "September".
    WHEN 10  THEN ASSIGN MonName = "October".
    WHEN 11  THEN ASSIGN MonName = "November".
    WHEN 12  THEN ASSIGN MonName = "December".
 END.
 */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_MonVal Main-Dlg 
PROCEDURE Get_MonVal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/***************************************************************************

    Program to convert the name of a month to a month's value.
    
    Parameters : input : month name
                 output: month value.
                 
  
 ****************************************************************************/
 
 DEF INPUT  PARAMETER MonName     AS  CHAR     NO-UNDO.
 DEF OUTPUT PARAMETER MonVal      AS  INT      NO-UNDO.      
 
 ASSIGN MonVal = LOOKUP(MonName, {&MNTH-LIST}).
 
 /*
 CASE MonName:
    WHEN "January" THEN ASSIGN MonVal = 1.
    WHEN "February" THEN ASSIGN MonVal = 2.
    WHEN "March" THEN ASSIGN MonVal = 3.
    WHEN "April" THEN ASSIGN MonVal = 4.
    WHEN "May" THEN ASSIGN MonVal = 5.
    WHEN "June" THEN ASSIGN MonVal = 6.
    WHEN "July" THEN ASSIGN MonVal = 7.
    WHEN "August" THEN ASSIGN MonVal = 8.
    WHEN "September" THEN ASSIGN MonVal = 9.
    WHEN "October" THEN ASSIGN MonVal = 10.
    WHEN "November" THEN ASSIGN MonVal = 11.
    WHEN "December" THEN ASSIGN MonVal = 12.
 END.
 */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN sCurrMon = cmb-Month:SCREEN-VALUE.
    RUN Get_MonVal (sCurrMon, output CurrMon).
    IF CurrMon < MONTH(TODAY) and CurrYear = YEAR(TODAY) THEN DO:
        MESSAGE "Cannot have a date < Today's date !!" skip(1)
                "Pls. Correct and Retry..." VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
    END.    
    IF PRODUCT = ? THEN DO:
       MESSAGE "Invalid Product or Branch !" SKIP(1) 
               "Pls. Correct and Retry..." VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.

    ASSIGN PRODUCT
           cmb-Month
           cmb-Year
           SEL_Product = PRODUCT:SCREEN-VALUE.
                      
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


