&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: dev\Wassim\ClaimsDed.w
         
  Description: Claims paid amounts before and after deductible. 
               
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
&SCOPED-DEFINE REP_NAME     "ClaimsDedu.txt"
&SCOPED-DEFINE REP_DESC     "Claims Deductible Report"
&SCOPED-DEFINE REP_TABLE    CLAIMS
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "Insur\Claims\Reports\"
&SCOPED-DEFINE PROG_NAME    "ClaimsDed2"
&SCOPED-DEFINE REP_TEMP     "ClaimsDedu.XLS"

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}
{INCL\MAKEREP.I}

/* Local Variable Definitions ---          */

DEF VAR FromMon               AS INT  NO-UNDO.
DEF VAR FromDAY               AS INT  NO-UNDO.
DEF VAR FromYEAR              AS INT  NO-UNDO.
DEF VAR LC_FileName           AS CHAR NO-UNDO.  

DEF TEMP-TABLE POL-HC
    FIELD PRODUCT       AS  CHAR
    FIELD POL-SERNO     AS  INT
    FIELD POL-NO        AS  CHAR
    FIELD POL-NAME      AS  CHAR
    FIELD UW-YEAR       AS  INT
    FIELD TOTClaimAmt   AS  DEC
    FIELD TOTSSShare    AS  DEC
    FIELD TOTNotCov     AS  DEC
    FIELD TOTDeduct     AS  DEC
    FIELD TOTDisc       AS  DEC
    FIELD TOTRecovery   AS  DEC
    FIELD TOTClaimPaid   AS  DEC
   INDEX POL-SERNO IS UNIQUE PRIMARY PRODUCT ASCENDING
                                     POL-SERNO ASCENDING.


DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RS-Date LC-DESC beg_Date end_Date Btn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS RS-Date LC-DESC beg_Date end_Date 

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

DEFINE VARIABLE LC-DESC AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 85.4 BY 1.1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE RS-Date AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Declaration Date", 1,
"Occurrence Date", 2
     SIZE 24.8 BY 2.52 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 88 BY 4.95.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     RS-Date AT ROW 1.86 COL 8.4 NO-LABEL
     LC-DESC AT ROW 5 COL 1.4 COLON-ALIGNED NO-LABEL
     beg_Date AT ROW 1.91 COL 43.8 COLON-ALIGNED AUTO-RETURN 
     end_Date AT ROW 3.43 COL 43.8 COLON-ALIGNED AUTO-RETURN 
     Btn_Print AT ROW 1.91 COL 74.8 HELP
          "Generate Report"
     Btn_Cancel AT ROW 3.33 COL 74.8
     RECT-3 AT ROW 1.43 COL 2.4
     SPACE(1.39) SKIP(0.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Claims Deductible Report"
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
ON END-ERROR OF FRAME Main-Dlg /* Claims Deductible Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Claims Deductible Report */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Claims Deductible Report */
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
   
 
   FOR EACH POL-HC:
        DELETE POL-HC.
   END.
   
   RUN Generate.
   ASSIGN LC_Work = "Generated Report : " + {&Rep_Name}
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
   
   ASSIGN FromDAY = DAY(TODAY)
          FromMon = MONTH(TODAY)
          FromYEAR = YEAR(TODAY).
   
   IF FromDAY <= 15 THEN
       ASSIGN FromMon = IF FromMon = 1 THEN 12 ELSE FromMon - 1
              FromYEAR = IF FromMon = 1 THEN FromYEAR - 1 ELSE FromYEAR.
  
   ASSIGN Beg_Date = date(FromMon,1,FromYear)
          End_Date = today.   
   
   
   {incl\ExclProc.i}
   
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
  DISPLAY RS-Date LC-DESC beg_Date end_Date 
      WITH FRAME Main-Dlg.
  ENABLE RS-Date LC-DESC beg_Date end_Date Btn_Print Btn_Cancel 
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
DEF VAR VTITLE          AS CHAR NO-UNDO.
DEF VAR vHeader         AS CHAR NO-UNDO.

DO WITH FRAME MAIN-DLG:
    
   ASSIGN LC_FileName = GC_Dir + "CLAIMSH.TXT"
          vtitle = "Claims Deductible Report".
       
 
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
   
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM").
    ASSIGN cSheetsList = LC_FileName
           cDestSheetCol = ""
           cXLSNRec      = "1".

    OUTPUT STREAM DataStream CLOSE.

    ASSIGN LC_FileName   = GC_Dir + {&REP_NAME}
           LI_Nbr = 0
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",".
    
   
   ASSIGN LC-DESC = "Generating Report. Pls.Wait ...".
   DISPLAY LC-DESC.
   
   FOR EACH PRODUCT WHERE PRODUCT.CATEGORY = "H" NO-LOCK,
       EACH CLAIMS WHERE CLAIMS.PRODUCT = PRODUCT.PRODUCT 
                AND ((RS-Date = 1 AND CLAIMS.DateDeclared >= Beg_Date AND CLAIMS.DateDeclared <= End_Date)
                     OR (RS-Date = 2 AND CLAIMS.DateOccured >= Beg_Date AND CLAIMS.DateOccured <= End_Date))    NO-LOCK,
       EACH CLAIMRI WHERE CLAIMRI.ClaimSerno = CLAIMS.ClaimSerNo AND CLAIMRI.RecType = "3" NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_Serno = CLAIMS.Pol_Serno NO-LOCK:
        
        FIND FIRST POL-HC WHERE POL-HC.PRODUCT = POLCOM.PRODUCT AND POL-HC.Pol-SerNo = POLCOM.Policy_No NO-ERROR.
        IF NOT AVAILABLE POL-HC THEN DO:
           CREATE POL-HC.
           ASSIGN POL-HC.PRODUCT     = PRODUCT.PRODUCT
                  POL-HC.POL-SERNO   = POLCOM.Policy_No
                  POL-HC.POL-NO      = PRODUCT.PRODUCT + "/" + STRING(POLCOM.Policy_No)
                  POL-HC.POL-NAME    = POLCOM.PolicyName
                  POL-HC.UW-Year     = POLCOM.Und_Yr.
        END.
        ASSIGN  POL-HC.TOTClaimAmt   = POL-HC.TOTClaimAmt + CLAIMRI.ClaimedAmt
                POL-HC.TOTSSShare    = POL-HC.TOTSSShare + ROUND(DECIMAL(ENTRY(2,CLAIMRI.CASHLOSS)),2)
                POL-HC.TOTNotCov     = POL-HC.TOTNotCov + ROUND(DECIMAL(ENTRY(3,CLAIMRI.CASHLOSS)),2)
                POL-HC.TOTDeduct     = POL-HC.TOTDeduct + ROUND(DECIMAL(ENTRY(4,CLAIMRI.CASHLOSS)),2)
                POL-HC.TOTDisc       = POL-HC.TOTDisc + ROUND(DECIMAL(ENTRY(5,CLAIMRI.CASHLOSS)),2)
                POL-HC.TOTRecov      = POL-HC.TOTRecov + ROUND(DECIMAL(ENTRY(6,CLAIMRI.CASHLOSS)),2)
                POL-HC.TOTClaimPaid  = POL-HC.TOTClaimPaid + CLAIMRI.ClaimPaid.
   END.
  
   IF RS-Date = 1 THEN
        ASSIGN vHeader = "Declared From :".
   ELSE ASSIGN vHeader = "Occurred From :".
   
   OUTPUT TO VALUE (GC_Dir + {&REP_NAME}).
   
       EXPORT DELIMITER "," " " vHeader 
                            "D" + STRING(Beg_Date,"99/99/9999")
                            "TO"
                            "D" + STRING(End_Date,"99/99/9999").
                                    
       EXPORT DELIMITER "," " ". 
       EXPORT DELIMITER "," "POLICY NO." "POLICY HOLDER" "UW-YEAR" "CLAIMED AMT" 
                            "SS.SHARE" "NOT COV." "DEDUCT." "DISC." "RECOV." "CLAIM PAID".
       FOR EACH POL-HC:
            ASSIGN Li_Nbr = Li_Nbr + 1.
            EXPORT DELIMITER "," POL-HC.POL-NO 
                                 POL-HC.POL-NAME 
                                 POL-HC.UW-Year 
                                 POL-HC.TOTClaimAmt 
                                 POL-HC.TOTSSShare
                                 POL-HC.TOTNotCov
                                 POL-HC.TOTDeduct
                                 POL-HC.TOTDisc
                                 POL-HC.TOTRecov
                                 POL-HC.TOTClaimPaid.
       END.
   OUTPUT CLOSE.
   
   ASSIGN  li_Nbr = (IF LI_Nbr = 0 then 1 else LI_Nbr)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR + 3,">>>>>>>>9")) 
           cOrgXLS  = {&PATH_NAME} + {&REP_TEMP}
           cXLSFile = GC_Dir + {&REP_TEMP}
           cXLSCaption = "IMS.2 Report Generation"
           iXLSSetupSheet = 3
           iHideSheetsFrom = 2
           lXLSDelFiles = no
           hXLSParentHndl = FRAME Main-Dlg:handle.
    
    RUN CreateExcel.
    ASSIGN LC-DESC = "Report Generation Sucessfull.".
    DISPLAY LC-DESC.

   RETURN "". 
   
      
  APPLY "CHOOSE" TO Btn_Cancel.
   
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
            end_Date
            RS-Date.
     
   if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     RETURN "ERROR".
   end.
   
   if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     RETURN "ERROR".
   end.
   
   
   ASSIGN beg_Date
          end_Date
          RS-Date.
 
            
                      
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


