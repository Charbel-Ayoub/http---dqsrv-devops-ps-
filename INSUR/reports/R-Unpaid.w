&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: dev\Wassim\R-Unpaid.w
  Description: 
       Author: Wassim EL-DEEK
 

------------------------------------------------------------------------*/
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
&SCOPED-DEFINE REP_NAME     "UnpByStat"
&SCOPED-DEFINE REP_DESC     "Unpaid By Status"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "Insur\reports\"
&SCOPED-DEFINE PROG_NAME    "R-Unpaid.w"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "Acc\reports\Accrep.prl" 

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    DEF VAR pPin    AS  INT     NO-UNDO INIT 103.
    DEF VAR pStatus AS  CHAR    NO-UNDO INIT "A".
&ELSE
    DEF INPUT PARAMETER pPin    AS  INT     NO-UNDO.
    DEF INPUT PARAMETER pStatus AS  CHAR    NO-UNDO.
&ENDIF

/*
DEF VAR pPin    AS  INT     NO-UNDO.
DEF VAR pStatus AS  CHAR    NO-UNDO.
 ASSIGN pPin = 103
        pStatus = "A". */
        
/*Local Variable Definitions ---    */
                                  
DEF VAR LC_Work               AS CHAR                 NO-UNDO.
DEF VAR LC_FromDate           AS CHAR                 NO-UNDO.
DEF VAR LC_ToDate             AS CHAR                 NO-UNDO.
DEF VAR myTitle               AS CHAR                 NO-UNDO.  
DEF VAR LC_StatusBeg          AS CHAR                 NO-UNDO.
DEF VAR LC_StatusEnd          AS CHAR                 NO-UNDO.
DEF VAR LL_DetPay             AS LOG                  NO-UNDO.
DEF VAR LL_Det                AS LOG                  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Tg_Det Tg_DetPay beg_Date end_Date Btn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Tg_Det Tg_DetPay beg_Date end_Date 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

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

DEFINE VARIABLE beg_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE VARIABLE end_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 75 BY 3.71.

DEFINE VARIABLE Tg_Det AS LOGICAL INITIAL no 
     LABEL "Print Description Detail" 
     VIEW-AS TOGGLE-BOX
     SIZE 26 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_DetPay AS LOGICAL INITIAL no 
     LABEL "Print Payment Detail" 
     VIEW-AS TOGGLE-BOX
     SIZE 24 BY .81 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Tg_Det AT ROW 4.1 COL 12
     Tg_DetPay AT ROW 3.25 COL 12
     beg_Date AT ROW 1.95 COL 10 COLON-ALIGNED AUTO-RETURN 
     end_Date AT ROW 2 COL 36.2 COLON-ALIGNED AUTO-RETURN 
     Btn_Print AT ROW 1.81 COL 61.2 HELP
          "Generate Report"
     Btn_Cancel AT ROW 3.24 COL 61.2
     RECT-3 AT ROW 1.33 COL 1.8
     SPACE(1.39) SKIP(0.24)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Unpaid Reports"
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

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Unpaid Reports */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Unpaid Reports */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Unpaid Reports */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME beg_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Main-Dlg
ON LEAVE OF beg_Date IN FRAME Main-Dlg /* From */
DO:
  assign {&self-name}.
  if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Main-Dlg
ON RETURN OF beg_Date IN FRAME Main-Dlg /* From */
DO:
 assign {&self-name}.
  if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print... */
DO:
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


&Scoped-define SELF-NAME end_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL end_Date Main-Dlg
ON LEAVE OF end_Date IN FRAME Main-Dlg /* To */
DO:
  assign {&self-name}.

  if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL end_Date Main-Dlg
ON RETURN OF end_Date IN FRAME Main-Dlg /* To */
DO:
   assign {&self-name}.

  if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.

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
   
   ASSIGN end_Date = today
          beg_Date = DATE("01/01/" + STRING(YEAR(TODAY),"9999")).
          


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
  DISPLAY Tg_Det Tg_DetPay beg_Date end_Date 
      WITH FRAME Main-Dlg.
  ENABLE Tg_Det Tg_DetPay beg_Date end_Date Btn_Print Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlipDateForm Main-Dlg 
PROCEDURE FlipDateForm :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER   NormDate    AS DATE NO-UNDO.
DEF OUTPUT PARAMETER  ForeignDate AS CHAR NO-UNDO.

DEF VAR EDAY    AS INT  NO-UNDO.
DEF VAR EMON    AS INT  NO-UNDO.
DEF VAR EYEAR   AS INT  NO-UNDO.

ASSIGN  EDAY = DAY(NormDate)
        EMON = MONTH(NormDate)
        EYEAR = YEAR(NormDate)
        ForeignDate = STRING(EMON,"99") + "/" + STRING(EDAY,"99") + "/" + STRING(EYEAR,"9999").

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
DEF VAR NewBegDate      AS CHAR NO-UNDO.
DEF VAR NewEndDate      AS CHAR NO-UNDO.

DO WITH FRAME MAIN-DLG:
  /* Set the report parameters: */
  
   RUN FlipDateForm(beg_Date, OUTPUT NewBegDate).
   RUN FlipDateForm(end_Date, OUTPUT NewEndDate).
   
    
   CASE pStatus:
        WHEN "U" THEN ASSIGN MyTitle = "Unpaid Statement From " + STRING(beg_Date) + " To " + STRING(End_Date).
        WHEN "P" THEN ASSIGN MyTitle = "Paid Statement From " + STRING(beg_Date) + " To " + STRING(End_Date).
        WHEN "W" THEN ASSIGN MyTitle = "Waiting Statement From " + STRING(beg_Date) + " To " + STRING(End_Date).
        WHEN "O" THEN ASSIGN MyTitle = "Outstanding Statement From " + STRING(beg_Date) + " To " + STRING(End_Date).
        WHEN "A" THEN ASSIGN MyTitle = "Statement From " + STRING(beg_Date) + " To " + STRING(End_Date).
   END CASE.

   ASSIGN
        LC_RepLib = {&REP_LIB}
        LC_RepName = {&REP_NAME}
        LC_Title = {&Rep_Desc}
        LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
        LI_Copies = 0 /* Set to 0 to enable the user to choose */
        LC_OtherParameters = 'myTitle = ' + myTitle + chr(10) + 'Paydet = ' + string(LL_Detpay) + chr(10) + 'Detail = ' + string(ll_Det). /* 'myTitle = ' + myTitle + chr(10) + "Date1 = " + ScrD1 + CHR(10) + "Date2 = " + ScrD2.  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */ */
        LC_Filter = 'UNPAID.PIN = ' +  string(pPin) 
                    + ' AND UNPAID.Prm_Status >= ' + "'" + LC_StatusBeg + "'" 
                    + ' AND UNPAID.Prm_Status <= ' + "'" + LC_StatusEnd + "'" 
                    + ' AND UNPAID.DueDate >= ' + NewBegDate 
                    + ' AND UNPAID.DueDate <= ' + NewEndDate.
        

 /* Call the report engine routine: */
   
   IF GL_DEVELOP THEN 
      MESSAGE "Report: " LC_RepLib + "/" + LC_RepName SKIP
              "Filter: " lc_FILTER.
   run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
  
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
    
    ASSIGN beg_Date
           end_Date.
       
    if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
      message "Pls. Enter a valid Date" view-as alert-box error.
      RETURN "ERROR".
    end.
   
    if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
      message "Pls. Enter a valid Date" view-as alert-box error.
      RETURN "ERROR".
    end.
    
   CASE pStatus:
        WHEN "O" THEN ASSIGN LC_StatusBeg = "U"
                             LC_StatusEnd = "W".
        WHEN "A" THEN ASSIGN LC_StatusBeg = "A"
                             LC_StatusEnd = "Z".
        OTHERWISE     ASSIGN LC_StatusBeg = pStatus
                             LC_StatusEnd = pStatus.
   END CASE.
    
   ASSIGN  beg_Date
           end_Date.
           
   ASSIGN Tg_DetPay
          Tg_Det
          LL_DetPay = Tg_DetPay:CHECKED
          LL_Det    = Tg_Det:CHECKED.
  
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


