&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: insur\reports\R-FacRed.w
  Description: Facultative R/I Renewals Bordereaux
       Author: N. Salloum
 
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
&SCOPED-DEFINE REP_NAME     "FacRenewals"
&SCOPED-DEFINE REP_DESC     "Facultative R/I Renewals Bordereau"
&SCOPED-DEFINE REP_TABLE    AGENTS
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "reports\reports.prl"
&SCOPED-DEFINE PROG_NAME    "R-FacRen.W"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "reports\reports.prl"

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
DEF VAR LC_LocType          AS CHAR NO-UNDO.
DEF VAR LC_FromDate         AS CHAR NO-UNDO.
DEF VAR LC_ToDate           AS CHAR NO-UNDO.
DEF VAR LC_FacPct           AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Product LD_FromDate LD_ToDate LD_FacPct ~
Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Product LD_FromDate LD_ToDate LD_FacPct ~
LC_Desc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_Product LD_FromDate LD_ToDate LD_FacPct 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Print 
     LABEL "Print..." 
     SIZE 14 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Desc AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 59 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.2 BY .95
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_FacPct AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "with more than" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Period  -   From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.2 BY 4.24.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_Product AT ROW 2.81 COL 10.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_FromDate AT ROW 3.86 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 3.86 COL 38 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_FacPct AT ROW 5 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Desc AT ROW 2.76 COL 19 COLON-ALIGNED NO-LABEL
     Btn_Print AT ROW 5 COL 50 HELP
          "Generate Report"
     Btn_Cancel AT ROW 5 COL 66
     RECT-2 AT ROW 2.19 COL 1.8
     "Scope" VIEW-AS TEXT
          SIZE 7 BY .81 AT ROW 1.81 COL 3.2
          FONT 4
     "Facultative Reinsurance Renewals Bordereaux" VIEW-AS TEXT
          SIZE 62 BY .86 AT ROW 1.14 COL 12.8
          FGCOLOR 1 FONT 23
     SPACE(7.19) SKIP(4.70)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Print Facultative Renewals Bordereaux"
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

/* SETTINGS FOR FILL-IN LC_Desc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_FacPct IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Facultative Renewals Bordereaux */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Facultative Renewals Bordereaux */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Facultative Renewals Bordereaux */
DO:
    RETURN NO-APPLY.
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
          Btn_Cancel:LABEL = "Close".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product Main-Dlg
ON HELP OF LC_Product IN FRAME Main-Dlg /* Product */
DO:
  assign {&self-name}. 
  run help\Product.w (false,input-output lc_work).
    if lc_work <> "" and
       lc_work <> ? then     
       assign {&SELF-NAME}:SCREEN-VALUE = entry(1,lc_work)
              LC_Desc:screen-value      = entry(2,lc_work).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product Main-Dlg
ON LEAVE OF LC_Product IN FRAME Main-Dlg /* Product */
DO:
   assign {&self-name}
          LC_Product = CAPS(LC_Product)
          LC_Product:SCREEN-VALUE = LC_Product.
   FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN DO:
      apply "help" to self.
      return no-apply.                  
   END.
   ASSIGN LC_Desc = PRODUCT.Prod_Desc.
   DISPLAY LC_Desc WITH FRAME Main-Dlg.
   IF PRODUCT.Category = "M" THEN DO:
      MESSAGE "This Product has No Renewal!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product Main-Dlg
ON RETURN OF LC_Product IN FRAME Main-Dlg /* Product */
DO:
  APPLY "LEAVE" TO SELF.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FacPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FacPct Main-Dlg
ON LEAVE OF LD_FacPct IN FRAME Main-Dlg /* with more than */
DO:
   ASSIGN LD_FacPct.
   IF LD_FacPct > 100 THEN DO:
      MESSAGE "Are you Kidding!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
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
   ASSIGN LD_FromDate = TODAY.
   RUN lib\AddMth.p (INPUT-OUTPUT LD_FromDate, 1).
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
  DISPLAY LC_Product LD_FromDate LD_ToDate LD_FacPct LC_Desc 
      WITH FRAME Main-Dlg.
  ENABLE LC_Product LD_FromDate LD_ToDate LD_FacPct Btn_Print Btn_Cancel 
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

DO WITH FRAME MAIN-DLG:
    /* Set the report parameters: */
    ASSIGN
        LC_RepLib = {&REP_LIB}
        LC_RepName = {&REP_NAME}
        LC_Title = {&Rep_Desc}
        LC_OtherParameters = "SubTitle = "  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
        LI_Copies = 0  /* Set to 0 to enable the user to choose */
        LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
        LC_Filter = 'POLCOM.Product = "' + LC_Product + '" AND ' +
                    'POLCOM.Rec_Type = "1" AND POLCOM.Status_Code = "I" AND ' +
                    'POLCOM.Next_Premium >= ' + LC_FromDate + ' AND ' +
                    'POLCOM.Next_Premium <= ' + LC_ToDate + 
                    (IF LD_FacPct > 0 
                        THEN (' AND POLCOM.Fac_Share > ' + LC_FacPct)
                        ELSE "").
    /* Call the report engine routine: */
    MESSAGE LC_FILTER.
    RUN util\r-print.w (LC_RepLib, 
                        LC_RepName, 
                        LC_Title, 
                        LC_FilterType, 
                        LC_Filter, 
                        LC_OtherParameters, 
                        LI_Copies).
END.
RETURN "".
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
    IF LC_Product = "" OR
       LD_FromDate = ? OR
       LD_ToDate = ? OR
       LD_ToDate < LD_FromDate OR
       LD_FacPct > 100 THEN DO:
       MESSAGE "Missing or Invalid Data!"SKIP(1) 
               "Correct/Complete form and Retry." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    ASSIGN LC_FromDate = STRING(LD_FromDate,"99/99/9999")
           LC_FromDate = SUBSTR(LC_FromDate,4,3) + 
                         SUBSTR(LC_FromDate,1,3) +
                         SUBSTR(LC_FromDate,7,4)
           LC_ToDate   = STRING(LD_ToDate,"99/99/9999")
           LC_ToDate   = SUBSTR(LC_ToDate,4,3) + 
                         SUBSTR(LC_ToDate,1,3) +
                         SUBSTR(LC_ToDate,7,4)
           LC_FacPct   = TRIM(STRING(LD_FacPct, ">>9.99")).
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


