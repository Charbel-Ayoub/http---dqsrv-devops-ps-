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
&SCOPED-DEFINE REP_DESC     "Calendar Days Off"
&SCOPED-DEFINE PATH_NAME    "insur\"
&SCOPED-DEFINE PROG_NAME    "R-Cal.W"
&SCOPED-DEFINE REP_TEMP     "R-Cal.XLS"

DEF VAR LL_Halted           AS LOG  NO-UNDO.
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LI_Work             AS INT  NO-UNDO.

{incl\ExcelDef.i}

/* Local Variable Definitions ---  */ 
DEF VAR I                   AS INT  NO-UNDO.
DEF VAR LI_NBR              AS INT  NO-UNDO.
DEF VAR LC_FileName         AS CHAR NO-UNDO.

DEF VAR LC_UnitsCodes       AS CHAR NO-UNDO.
DEF VAR LC_Unit             AS CHAR NO-UNDO.
DEF VAR LC_Branch           AS CHAR NO-UNDO.
DEF VAR LC_AccDest          AS CHAR NO-UNDO.
DEF VAR LC_Product          AS CHAR NO-UNDO.
DEF VAR LC_ProdList         AS CHAR NO-UNDO.
DEF VAR LI_NbrSelected      AS INT  NO-UNDO.

DEFINE TEMP-TABLE T-SELECTED NO-UNDO LIKE CODES.

DEF NEW SHARED TEMP-TABLE T-Prod
FIELD T-IssueDate    AS DATE
FIELD T-SubJournal   AS CHAR
FIELD T-Type         AS CHAR
FIELD T-Policy       AS CHAR
FIELD T-PolStatus    AS CHAR 
FIELD T-SubStatus    AS CHAR 
FIELD T-EndNo        AS INT
FIELD T-PIN          AS INT
FIELD T-Holder       AS CHAR 
FIELD T-Inception    AS DATE
FIELD T-Expiry       AS DATE
/*FIELD T-Cur          AS CHAR*/
FIELD T-FCNet        AS DEC
FIELD T-FCCharges    AS DEC
FIELD T-FCCost       AS DEC
FIELD T-FCFixStp     AS DEC
FIELD T-FCPropStp    AS DEC 
FIELD T-FCTax        AS DEC
FIELD T-FCTotal      AS DEC
FIELD T-LCNet        AS DEC
FIELD T-LCCharges    AS DEC
FIELD T-LCCost       AS DEC
FIELD T-LCFixStp     AS DEC
FIELD T-LCPropStp    AS DEC 
FIELD T-LCTax        AS DEC
FIELD T-LCTotal      AS DEC
FIELD T-AgtCode      AS CHAR
FIELD T-Agent        AS CHAR
FIELD T-AgencyNo     AS INT
FIELD T-Agency       AS CHAR
FIELD T-Registration AS CHAR FORMAT "X(30)"
INDEX I-INDEX        
      T-SubJournal   ASCENDING      
      T-IssueDate    ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print ld_date CB_Cur Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS ld_date CB_Cur LC_Status 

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

DEFINE VARIABLE CB_Cur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 73.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_date AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 73.4 BY 2.86.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print AT ROW 3.14 COL 78.6 HELP
          "Generate Report"
     ld_date AT ROW 3.86 COL 14.2 COLON-ALIGNED
     CB_Cur AT ROW 3.86 COL 45 COLON-ALIGNED
     Btn_Cancel AT ROW 4.71 COL 78.6
     LC_Status AT ROW 6.43 COL 2.6 NO-LABEL
     RECT-2 AT ROW 2.95 COL 2.8
     SPACE(17.40) SKIP(3.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Calendar Days Off"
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
ON END-ERROR OF FRAME Main-Dlg /* Calendar Days Off */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Calendar Days Off */
DO:
  /*apply "entry" to dFrom.*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Calendar Days Off */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Calendar Days Off */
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
   
   /*ASSIGN dFrom dTo LC_STATUS.*/
        
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

   RUN SetProgressBar(0).
   
   FOR EACH T-Prod:
       DELETE T-Prod.
   END.

      ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN Generate.
   
   ASSIGN Lc_Status:SCREEN-VALUE = "".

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


&Scoped-define SELF-NAME ld_date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_date Main-Dlg
ON LEAVE OF ld_date IN FRAME Main-Dlg /* Date */
DO:
  ASSIGN {&SELF-NAME}.

  /*IF TRIM(dFrom:SCREEN-VALUE) = "/  /"  OR dFrom > TODAY OR dFrom < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_date Main-Dlg
ON RETURN OF ld_date IN FRAME Main-Dlg /* Date */
DO:
  ASSIGN {&SELF-NAME}.

  /*IF TRIM(dFrom:SCREEN-VALUE) = "/  /"  OR dFrom > TODAY OR dFrom < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.*/
 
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
/*    ASSIGN ld_year = TODAY.  */
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
 
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/*{incl\ExclProc.i}*/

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
  DISPLAY ld_date CB_Cur LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print ld_date CB_Cur Btn_Cancel 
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
/* 

RUN CleanDocDet.
FOR EACH DOCPRINT:
    DELETE DOCPRINT.
END.

For each Holiday no-lock,
       each Currency where Currency.cur_code = Holiday.Cur_code no-lock:
       
FOR EACH T-Dep NO-LOCK:

    FIND DOCPRINT WHERE DOCPRINT.DOCTYPE   = "FA" /***Fixed Assets***/
                    AND DOCPRINT.Pol_Serno = T-Dep.T-Serno 
                  NO-ERROR.
    IF NOT AVAILABLE DOCPRINT THEN DO:
       CREATE DOCPRINT.
       ASSIGN DOCPRINT.DocType     = "FA"
              DOCPRINT.Pol_SerNo   = T-Dep.T-SerNo
              DOCPRINT.Sub_SerNo   = T-Dep.T-ArtNo
              DOCPRINT.Product     = ""
              DOCPRINT.WordDoc     = "C-RCPT"
              DOCPRINT.WordHdr     = "C-RCPT"
              DOCPRINT.CreatedOn   = TODAY
              DOCPRINT.DocLang     = "0" 
              DOCPRINT.IsPrinted   = no
              DOCPRINT.PrintedBy   = 0
              DOCPRINT.PrintedOn   = ?
              DOCPRINT.ReprintBy   = 0
              DOCPRINT.ReprintOn   = ?
              DOCPRINT.Reprints    = 0.
    END.
    FIND DOCDET WHERE DOCDET.DOCTYPE   = "FA" /***Fixed Assets***/
                  AND DOCDET.Pol_Serno = T-Dep.T-Serno 
                NO-ERROR.
    IF NOT AVAILABLE DOCDET THEN DO: 
        Create Docdet.
        Assign Docdet.DocType      = "FA"
               Docdet.Pol_SerNo    = T-Dep.T-Serno
               Docdet.Sub_SerNo    = T-Dep.T-ArtNo
               /*Docdet.Det_Section  = */
               Docdet.Det_Type     = ""
               Docdet.Det_Seq      = T-Dep.T-Qty
               Docdet.DEt_Fld1     = T-Dep.T-Loc
               Docdet.Det_fld2     = T-Dep.T-Div
               Docdet.Det_Fld3     = STRING(T-Dep.T-DepAmt)
               Docdet.Det_Fld4     = ""
               Docdet.Det_Fld5     = ""
               Docdet.DEt_Fld6     = "".
    END.
        
END.
        
         ASSIGN LC_Program = {&Rep_Lib}
               LC_Report  = "Dep"
               LC_Filter  = "DOCPRINT.DocType = " + '"FA"'.
    
        /* Call Report Engine Here */
        IF GL_NetWork THEN DO: 
           RUN util\R-Print.w (LC_Program,    /* Library Name */
                               LC_Report,     /* Report Name */
                               "Calendar Printing...",
                               "O",           /* Override Filter */
                               LC_Filter,     /* Filter */
                               "",            /* Parameters */
                               0).            /* #Copies */
        END.
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Dlg 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
   ASSIGN LC_UnitsCodes = "".
   FOR EACH PRODUCT NO-LOCK:
       IF LOOKUP(PRODUCT.Issue_Unit, LC_UnitsCodes) = 0 THEN
          ASSIGN LC_UnitsCodes = LC_UnitsCodes + "," + PRODUCT.Issue_Unit.
   END.
   IF LC_UnitsCodes = "" THEN DO:
      MESSAGE "Could Not Find any Issuing Unit!" SKIP(1)
              "   IMS.2 Setup is Incomplete." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   LC_UnitsCodes = SUBSTR(LC_UnitsCodes,2).
END.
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
DEF VAR PB_NRecords                 AS INT.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   /*ASSIGN dFrom dTo.*/
   
    ASSIGN LC_ProdList = "".
    FOR EACH T-SELECTED NO-LOCK:
        LC_ProdList = LC_ProdList + "," + T-SELECTED.Code.
    END.
    IF LC_ProdList = "" THEN DO:
       MESSAGE "No Product was Selested!" SKIP
               "Please Select Product(s) and Retry" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    LC_ProdList = SUBSTR(LC_ProdList,2).
  
      
  /*IF (TRIM(dFrom:SCREEN-VALUE) = "/  /" OR dFrom > TODAY OR dFrom < TODAY - 3600 ) THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO dFrom.
     RETURN "ERROR".
  END.*/

  /*IF (TRIM(dTo:SCREEN-VALUE) = "/  /" OR dTo > TODAY OR dTo < dFrom ) THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO dTo.
     RETURN "ERROR".
  END.*/
 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

