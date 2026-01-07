&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: dev\Wassim\NisRen.w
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
&SCOPED-DEFINE REP_NAME     "ClaimsRep"
&SCOPED-DEFINE REP_DESC     "Claims Report"
&SCOPED-DEFINE REP_TABLE    DOCDET
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "insur\claims\reports\"
&SCOPED-DEFINE PROG_NAME    "R-ClaimsRep"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "reports\reports.prl" 

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
DEF VAR LC_FromDate           AS CHAR NO-UNDO.
DEF VAR LC_ToDate             AS CHAR NO-UNDO.
DEF VAR LC_Options            AS INT  NO-UNDO.
DEF VAR LC_FOR                AS INT  NO-UNDO.
DEF VAR LC_PRD                AS INT  NO-UNDO.
DEF VAR MyTitle               AS CHAR NO-UNDO.

DEF VAR cMonths               AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_YTDClaims rsFOR Product Prod-Batch ~
RSOptions beg_Date end_Date Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LL_YTDClaims rsFOR Product Prod-Batch ~
RSOptions beg_Date end_Date 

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
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE end_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN 
     SIZE 64.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Prod-Batch AS CHARACTER FORMAT "X(18)":U 
     VIEW-AS FILL-IN 
     SIZE 22 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Product AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE rsFOR AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "H/C Provider", 1,
"Treating Physician", 2,
"Policy Holder", 3,
"Insured", 4,
"Batch No.", 5
     SIZE 22 BY 5.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RSOptions AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pending Claims", 1,
"Settled Claims", 2,
"All Claims", 3
     SIZE 19 BY 2.71 TOOLTIP "Claim Status"
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113 BY 5.91.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 89 BY 3.57.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.4 BY 3.57.

DEFINE VARIABLE LL_YTDClaims AS LOGICAL INITIAL no 
     LABEL "Year to Date" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.6 BY .62 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LL_YTDClaims AT ROW 7.52 COL 46.2
     rsFOR AT ROW 1.91 COL 4.2 NO-LABEL
     Product AT ROW 1.86 COL 24.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Prod-Batch AT ROW 1.86 COL 25 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Product AT ROW 1.86 COL 49.8 NO-LABEL
     RSOptions AT ROW 8.38 COL 4.2 NO-LABEL
     beg_Date AT ROW 8.43 COL 32.8 COLON-ALIGNED AUTO-RETURN 
     end_Date AT ROW 9.57 COL 32.8 COLON-ALIGNED AUTO-RETURN 
     Btn_Print AT ROW 8.38 COL 99.2 HELP
          "Generate Report"
     Btn_Cancel AT ROW 9.67 COL 99.2
     RECT-2 AT ROW 1.38 COL 2.2
     RECT-3 AT ROW 7.76 COL 26.2
     RECT-5 AT ROW 7.76 COL 2.2
     " By" VIEW-AS TEXT
          SIZE 4.4 BY .62 AT ROW 1.1 COL 4
          FONT 4
     " Options" VIEW-AS TEXT
          SIZE 8.6 BY .62 AT ROW 7.52 COL 3.8
     " Invoice Received" VIEW-AS TEXT
          SIZE 18.6 BY .62 AT ROW 7.52 COL 27.6
     SPACE(69.79) SKIP(3.52)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Medical Claims Report..."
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
ASSIGN 
       Prod-Batch:HIDDEN IN FRAME Main-Dlg           = TRUE.

ASSIGN 
       Product:AUTO-RESIZE IN FRAME Main-Dlg      = TRUE.

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Medical Claims Report... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Medical Claims Report... */
DO:
   ASSIGN PROD-BATCH:HIDDEN = TRUE
             PRODUCT:HIDDEN = FALSE.
   DISPLAY LC_Product WITH FRAME MAIN-DLG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Medical Claims Report... */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Medical Claims Report... */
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
  if beg_date = ?  or 
     beg_date > today then do:
     message "Invalid Date!" view-as alert-box error.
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
  assign {&self-name} NO-ERROR.
  IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.

  if end_date = ? or 
     end_date > today or 
     end_date < beg_date then do:
     message "Invalid Date" view-as alert-box error.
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


&Scoped-define SELF-NAME LL_YTDClaims
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_YTDClaims Main-Dlg
ON VALUE-CHANGED OF LL_YTDClaims IN FRAME Main-Dlg /* Year to Date */
DO:
   ASSIGN LL_YTDClaims.
   IF LL_YTDClaims THEN DO:
      ASSIGN beg_Date = DATE(1,1,YEAR(Beg_Date))
             end_Date = MINIMUM(DATE(12,31,YEAR(Beg_Date)), TODAY)
             beg_Date:SENSITIVE = no
             end_Date:SENSITIVE = no.
      DISPLAY beg_Date end_Date WITH FRAME Main-Dlg.
   END.
   ELSE DO:
      ASSIGN beg_Date:SENSITIVE = yes
             end_Date:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Prod-Batch
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Prod-Batch Main-Dlg
ON LEAVE OF Prod-Batch IN FRAME Main-Dlg
DO:
  DEF VAR CYEAR  AS  INT  NO-UNDO.
  
  ASSIGN {&self-name}
         CYEAR = INTEGER(SUBSTRING(PROD-BATCH,1,4)) NO-ERROR.
  
  IF ERROR-STATUS:ERROR THEN DO:
    MESSAGE "Invalid character in Batch No." VIEW-AS ALERT-BOX ERROR.
    ASSIGN PROD-BATCH = ""
           PROD-BATCH:SCREEN-VALUE = "".
    RETURN NO-APPLY.
  END.
  
  IF CYEAR > YEAR(TODAY) THEN DO:
      MESSAGE "Year should be less than : " + STRING(YEAR(TODAY)) VIEW-AS ALERT-BOX ERROR.
      ASSIGN PROD-BATCH = ""
             PROD-BATCH:SCREEN-VALUE = "".
      RETURN NO-APPLY.
  END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON HELP OF Product IN FRAME Main-Dlg
DO:
  ASSIGN rsFOR
         LC_Work = "".        
  CASE rsFOR:
    WHEN 1 THEN DO:
       RUN help\Persons.w (no, "H", INPUT-OUTPUT LC_Work).
    END.
    WHEN 2 THEN DO:
       RUN help\Persons.w (no, "P,D", INPUT-OUTPUT LC_Work).
    END.
    WHEN 3 OR WHEN 4 THEN DO:
       RUN help\Insureds.w (no, "", INPUT-OUTPUT LC_Work).  
    END.
  END CASE.
  
  IF LC_Work <> "" THEN DO:
      ASSIGN PRODUCT:SCREEN-VALUE = ENTRY(1, LC_Work)
               LC_PRODUCT = ENTRY(2, LC_Work)
               LC_PRODUCT:SCREEN-VALUE = LC_PRODUCT.
  END.
  APPLY "ENTRY" TO SELF.
 
    
  
  
  
  
  
  
  
  
  
  /*&SCOPED-DEFINE DESC-FIELD        LC_Product
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  IF integer(rsfor:screen-value) = 1 then RUN help\Product.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 2 then RUN help\Br_code.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 3 then RUN help\Accdest.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 5 then RUN help\doctors.w(True, INPUT-OUTPUT LC_RETURN).
    
  IF  "{&DESC-FIELD}" <> "" and LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&Desc-Field}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
        RUN ENableRsProduct.
  END.
  APPLY "ENTRY" TO SELF.
 &UNDEFINE DESC-FIELD*/
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON LEAVE OF Product IN FRAME Main-Dlg
DO:
  CASE rsFOR:
    WHEN 1 THEN DO:
       ASSIGN PRODUCT.
       IF PRODUCT = 0 THEN DO:
          ASSIGN LC_PRODUCT = ""
                 LC_PRODUCT:SCREEN-VALUE = LC_PRODUCT.
          RETURN.
       END.
       FIND PERSONS WHERE PERSONS.PIN = PRODUCT NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          MESSAGE "Invalid Health Care Provider PIN" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "HELP" TO SELF.
          RETURN NO-APPLY.
       END.
       ASSIGN LC_PRODUCT = {incl\FullName.i}
              LC_PRODUCT:SCREEN-VALUE = LC_PRODUCT.
       IF NOT (SUBSTR(PERSONS.BA_Code,1,3) = "621" OR
               SUBSTR(PERSONS.BA_Code,1,3) = "622") THEN DO:
           MESSAGE LC_PRODUCT "is NOT a Health Care Provider!"
              VIEW-AS ALERT-BOX ERROR.
           RETURN NO-APPLY.
       END.
    END.
    WHEN 2 THEN DO:
       ASSIGN PRODUCT.
       IF PRODUCT = 0 THEN DO:
          ASSIGN LC_PRODUCT = ""
                 LC_PRODUCT:SCREEN-VALUE = LC_PRODUCT.
          RETURN.
       END.
       FIND PERSONS WHERE PERSONS.PIN = PRODUCT NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          MESSAGE "Invalid Doctor PIN" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "HELP" TO SELF.
          RETURN NO-APPLY.
       END.
       ASSIGN LC_PRODUCT = {incl\FullName.i}
              LC_PRODUCT:SCREEN-VALUE = LC_PRODUCT.
       IF INDEX(PERSONS.Word_index, "#D") = 0 THEN DO:
          MESSAGE LC_PRODUCT "is NOT a Doctor!"
             VIEW-AS ALERT-BOX ERROR.
          RETURN NO-APPLY.
       END.

    END.
    WHEN 3 OR WHEN 4 THEN DO:
       ASSIGN PRODUCT.
       IF PRODUCT = 0 THEN DO:
          ASSIGN LC_PRODUCT = ""
                 LC_PRODUCT:SCREEN-VALUE = LC_PRODUCT.
          RETURN.
       END.
       FIND PERSONS WHERE PERSONS.PIN = PRODUCT NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          MESSAGE "Invalid Insured/Policy Holder PIN" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "HELP" TO SELF.
          RETURN NO-APPLY.
       END.
       ASSIGN LC_PRODUCT = {incl\FullName.i}
              LC_PRODUCT:SCREEN-VALUE = LC_PRODUCT.
    END.
END CASE.

  
  
  
  /* assign {&self-name}.
   if trim(Product) <> "" then do:
      if integer(rsfor:screen-value) = 1 then run lib\getprod.p(Product,false,output lc_work).
      else if integer(rsfor:screen-value) = 2 then run lib\getbrnch.p(Product,false,output lc_work).
           else if integer(rsfor:screen-value) = 3 then run lib\GetAdest.p (Product,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else do: 
         assign lc_Product:screen-value = lc_work.
         /*run EnableRSProduct.*/
      end.   
   end.
   else do: 
      Assign lc_Product:screen-value = "All".
      /*run EnableRSProduct.*/  
   end.
  */
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsFOR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsFOR Main-Dlg
ON VALUE-CHANGED OF rsFOR IN FRAME Main-Dlg
DO:
     assign {&self-name}.
     assign lc_product                  = "All"
            product                     = 0
            lc_product:screen-value     = "All"
            product:screen-value        = "".
     
     IF {&self-name} = 5 THEN DO:
        ASSIGN PROD-BATCH:HIDDEN = FALSE
               PROD-BATCH:SCREEN-VALUE = "" 
               PRODUCT:HIDDEN = TRUE.
        HIDE beg_Date End_Date LL_YTDClaims IN FRAME Main-Dlg.
     END.
     ELSE DO: 
        ASSIGN PROD-BATCH:HIDDEN = TRUE
               PRODUCT:HIDDEN = FALSE.
        DISPLAY beg_Date End_Date LL_YTDClaims WITH FRAME Main-Dlg.
        ENABLE  LL_YTDClaims WITH FRAME Main-Dlg.
        IF NOT LL_YTDClaims THEN
           ENABLE beg_Date End_Date WITH FRAME Main-Dlg.
     END.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RSOptions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RSOptions Main-Dlg
ON VALUE-CHANGED OF RSOptions IN FRAME Main-Dlg
DO:
  assign {&self-name}
          LC_Options = RSOptions.  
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
          Beg_Date = DATE(MONTH(TODAY),1, YEAR(TODAY))
          PROD-BATCH:VISIBLE = FALSE
          PROD-BATCH:HIDDEN = TRUE
          cMonths = "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec".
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
  DISPLAY LL_YTDClaims rsFOR Product Prod-Batch RSOptions beg_Date end_Date 
      WITH FRAME Main-Dlg.
  ENABLE LL_YTDClaims rsFOR Product Prod-Batch RSOptions beg_Date end_Date 
         Btn_Print Btn_Cancel 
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
DEF VAR REC_NBR         AS INT  NO-UNDO.
DEF VAR INS_TYPE        AS CHAR NO-UNDO.
DEF VAR NewBegDate      AS CHAR NO-UNDO.
DEF VAR NewEndDate      AS CHAR NO-UNDO.
DEF VAR sPRODUCT        AS CHAR NO-UNDO.
DEF VAR ByWhat          AS CHAR NO-UNDO.

ASSIGN REC_NBR = 0
       INS_TYPE = "".

DO WITH FRAME MAIN-DLG:
  /* Set the report parameters: */
  
   ASSIGN LC_RepLib = {&REP_LIB}
          LC_RepLib = GetProgram (LC_RepLib, GL_Develop)
          LC_RepName = {&REP_NAME}
          LC_Title = {&Rep_Desc}.
   RUN FlipDateForm(beg_Date, OUTPUT NewBegDate).
   RUN FlipDateForm(end_Date, OUTPUT NewEndDate).
   
    ASSIGN FRAME MAIN-DLG:VISIBLE = no.
    IF rsFor = 5 THEN
        ASSIGN sPRODUCT = PROD-BATCH.
    ELSE ASSIGN sPRODUCT = STRING(PRODUCT).
        
    RUN INSUR\CLAIMS\REPORTS\R-ClaimsGen.p (rsFOR,sPRODUCT,LC_Options,beg_Date, end_Date, LL_YTDClaims, OUTPUT LC_RepName).

    ASSIGN FRAME MAIN-DLG:VISIBLE = yes.   
    
    CASE rsFor:
        WHEN 1 THEN ASSIGN ByWhat = "By H/C".
        WHEN 2 THEN ASSIGN ByWhat = "By Doctor".
        WHEN 3 THEN ASSIGN ByWhat = "By Policy Holder".
        WHEN 4 THEN ASSIGN ByWhat = "By Insured".
        WHEN 5 THEN ASSIGN ByWhat = "By Batch No.".
    END CASE.
    
    ASSIGN MyTitle = "CLAIMS REPORT " + ByWhat + " From " + STRING(beg_Date,"99/99/9999") + " To " + STRING(end_Date,"99/99/9999").
    
    CASE rsOptions:
        WHEN 1 THEN ASSIGN MyTitle = "PENDING " + MyTitle.
        WHEN 2 THEN ASSIGN MyTitle = "SETTLED " + MyTitle.
    END CASE.
          
 /* Open the report with the corresponding parameters.. ***************************************/
   
   ASSIGN
        LC_RepName = {&REP_NAME}
        LC_Title = {&Rep_Desc}
        LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
        LC_OtherParameters = 'myTitle = ' + myTitle + CHR(10) + 'User = ' + GC_UserID /*'myTitle = ' + myTitle + chr(10) + "Date1 = " + ScrD1 + CHR(10) + "Date2 = " + ScrD2.  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */ */
        LC_FILTER = 'docdet.doctype BEGINS "CLAIMS|' + GC_STATION + '|"'
        LI_Copies = 0. /* Set to 0 to enable the user to choose */
             
   /* Call the report engine routine: */
  
   run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
   /*
   DELETE FROM DOCDET WHERE DOCDET.DOCTYPE begins "CLAIMS|" + GC_STATION + "|".
   */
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
   DEF VAR CCYEAR  AS  INT NO-UNDO.
   
   ASSIGN  PRODUCT
          PROD-BATCH
          rsFOR
          RSOptions
          beg_Date   WHEN rsFOR <> 5
          end_Date   WHEN rsFOR <> 5
          LL_YTDClaims WHEN rsFOR <> 5
          LC_Options = RSOptions.   
           
   IF PRODUCT = ? THEN DO:
       MESSAGE "Invalid Product or Branch !" SKIP(1) 
               "Pls. Correct and Retry..." VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   IF rsFOR <> 5 THEN DO:
      if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
        message "Pls. Enter a valid Date" view-as alert-box error.
        RETURN "ERROR".
      end.
   
      if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
        message "Pls. Enter a valid Date" view-as alert-box error.
      end.
      IF NOT LL_YTDClaims THEN DO:
         if end_date > today or 
            end_date < beg_date or
            MONTH(beg_date) <> MONTH(end_date) then do:
            message "Invalid Dates" view-as alert-box error.
            RETURN "ERROR".
         END.
      END.
   END.
  ASSIGN CCYEAR = INTEGER(SUBSTRING(PROD-BATCH,1,4)) .
  IF RSFOR = 5 THEN DO:
      IF CCYEAR > YEAR(TODAY) THEN DO:
          MESSAGE "Year should be less than : " + STRING(YEAR(TODAY)) VIEW-AS ALERT-BOX ERROR.
          ASSIGN PROD-BATCH = ""
                 PROD-BATCH:SCREEN-VALUE = "".
          RETURN "ERROR".
      END. 
      
 END.
  
  ASSIGN  PRODUCT
          PROD-BATCH
          rsFOR
          RSOptions
          beg_Date   WHEN rsFOR <> 5
          end_Date   WHEN rsFOR <> 5
          LL_YTDClaims WHEN rsFOR <> 5
          LC_Options = RSOptions.   
                      
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


