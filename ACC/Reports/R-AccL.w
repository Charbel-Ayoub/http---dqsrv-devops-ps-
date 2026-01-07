&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: util\R-AccL.w
  Description: System Users List
       Author: B. Kassab
 XLS Password: SysAdmin
------------------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "Ledger Accounts"
&SCOPED-DEFINE REP_DESC     "Ledger Accounts List"
&SCOPED-DEFINE REP_TABLE    CHART
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "ACC\REPORTS"
&SCOPED-DEFINE PROG_NAME    "R-AccL.w"
&SCOPED-DEFINE REP_TEMP     "AccL.XLS"
DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR PB_Total            AS INT          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR LC_RETURN           AS CHAR         NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
{incl\ExcelDef.i}
{incl\MakeRep.i}

/* Parameters Definitions ---                                           */
&IF "{&REP_SCOPE}" = "R" &THEN          /* IF Printing 1 Record Only */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
DEF VAR LR_RECID AS RECID NO-UNDO.
FIND FIRST USERS NO-LOCK.
ASSIGN LR_RECID = RECID(USERS).
&ELSE
DEF INPUT PARAMETER LR_RECID AS RECID NO-UNDO.
&ENDIF
&ENDIF

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCDET

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH GLDOCDET SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg GLDOCDET
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg GLDOCDET


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-27 LL_Third LC_GLNO LC_GLNO_TO ~
LL_details Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LL_Third LL_details LC_Status LC_Process 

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

DEFINE VARIABLE LC_GLNO AS CHARACTER FORMAT "X(11)" 
     LABEL "From &G/L No" 
     VIEW-AS FILL-IN 
     SIZE 18 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LC_GLNO_TO AS CHARACTER FORMAT "X(11)" 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 18 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LC_Process AS CHARACTER FORMAT "X(256)":U INITIAL "Status Bar" 
     LABEL "" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.2 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     LABEL "" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.2 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-27
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 70.8 BY 3.1.

DEFINE VARIABLE LL_details AS LOGICAL INITIAL no 
     LABEL "W/O details" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY .81 NO-UNDO.

DEFINE VARIABLE LL_Third AS LOGICAL INITIAL yes 
     LABEL "Third party" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY .81 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      GLDOCDET SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LL_Third AT ROW 1.71 COL 74
     LC_GLNO AT ROW 2.67 COL 16 COLON-ALIGNED
     LC_GLNO_TO AT ROW 2.67 COL 41 COLON-ALIGNED
     LL_details AT ROW 3.38 COL 74
     LC_Status AT ROW 5.05 COL 1
     Btn_Print AT ROW 5.05 COL 75 HELP
          "Generate Report"
     LC_Process AT ROW 6.48 COL 1
     Btn_Cancel AT ROW 6.48 COL 75
     " Scope" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 1.24 COL 3
     " Scope" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 1.24 COL 3
     RECT-27 AT ROW 1.48 COL 2
     "blank" VIEW-AS TEXT
          SIZE 7 BY .71 AT ROW 2.19 COL 64
     "accounts" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 2.43 COL 78
     "for all" VIEW-AS TEXT
          SIZE 7 BY .71 AT ROW 2.91 COL 64
     SPACE(19.00) SKIP(4.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Ledger Accounts Report"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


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
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_GLNO IN FRAME Main-Dlg
   NO-DISPLAY                                                           */
ASSIGN 
       LC_GLNO:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_GLNO_TO IN FRAME Main-Dlg
   NO-DISPLAY                                                           */
ASSIGN 
       LC_GLNO_TO:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_Process IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.GLDOCDET"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Ledger Accounts Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Ledger Accounts Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Ledger Accounts Report */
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
   RUN ValidateForm.
   ASSIGN LL_DETAILS.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

   /* Count Records */
   IF trim (LC_GLNO) <> "" then 
      do: 
          {incl\DBCount.i &DB-TABLE     = "CHART" 
                          &WHERE-CLAUSE = "WHERE CHART.GL_NO >= LC_GLNO AND CHART.GL_NO <= LC_GLNO_TO" 
                          &COUNTER      = "PB_Total"}   
      end.                 
   else 
      do: 
          {incl\DBCount.i &DB-TABLE     = "CHART" 
                          &WHERE-CLAUSE = " " 
                          &COUNTER      = "PB_Total"}                   
      end. 
 
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   /*RUN SetProgressBar (0).         /* Reset Progress Bar */*/
   RUN Generate.
   IF LL_Halted THEN
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Cancelled on your Request!"
             LC_Work = "** Started and Cancelled Report: " + {&REP_DESC} + " **".
   ELSE
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Successfully Generated."
             LC_Work = "Generated Report: " + {&REP_DESC}.
   ASSIGN Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   ASSIGN LC_PROCESS = "Status bar".       
   DISPLAY LC_PROCESS WITH FRAME MAIN-DLG.
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_GLNO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GLNO Main-Dlg
ON HELP OF LC_GLNO IN FRAME Main-Dlg /* From G/L No */
DO:
 ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
 
 RUN help\Chart.w(False, INPUT-OUTPUT LC_RETURN).
 
 IF LC_RETURN <> "" THEN
    DO:
       IF NUM-ENTRIES(LC_RETURN) > 1 THEN
          DO:
              ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN).
          END.    
       ELSE
          DO:
              ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
          END.    
    END.
 ASSIGN {&SELF-NAME}.
 APPLY "ENTRY" TO SELF.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GLNO Main-Dlg
ON LEAVE OF LC_GLNO IN FRAME Main-Dlg /* From G/L No */
DO:
  assign {&SELF-NAME}.
  IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN 
     DO:
         ASSIGN LC_GLNO_TO = "".
         ASSIGN LC_GLNO_TO:SCREEN-VALUE = LC_GLNO_TO.
     END.   
  ELSE   
     DO:
         FIND FIRST CHART WHERE CHART.GL_No BEGINS TRIM(LC_GLNO) NO-LOCK NO-ERROR.
         IF AVAILABLE CHART THEN 
            DO:         
                ASSIGN {&SELF-NAME}:SCREEN-VALUE = CHART.GL_No.
                IF INTEGER(LC_GLNO_TO:SCREEN-VALUE) = 0 OR INTEGER(LC_GLNO_TO:SCREEN-VALUE) < INTEGER({&SELF-NAME}:SCREEN-VALUE) THEN 
                   DO:
                       ASSIGN LC_GLNO_TO:SCREEN-VALUE   = CHART.GL_No.
                   END.    
            END.       
         ELSE   
            DO: 
                APPLY "HELP" TO SELF.
                RETURN NO-APPLY.
            END.
    END.       
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_GLNO_TO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GLNO_TO Main-Dlg
ON HELP OF LC_GLNO_TO IN FRAME Main-Dlg /* To */
DO:
 ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
 
 RUN help\Chart.w(False, INPUT-OUTPUT LC_RETURN).
 
 IF LC_RETURN <> "" THEN
    DO:
       IF NUM-ENTRIES(LC_RETURN) > 1 THEN
          DO:
              ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN).
          END.    
       ELSE
          DO:
              ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
          END.    
    END.
 ASSIGN {&SELF-NAME}.
 APPLY "ENTRY" TO SELF.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GLNO_TO Main-Dlg
ON LEAVE OF LC_GLNO_TO IN FRAME Main-Dlg /* To */
DO:
  ASSIGN {&SELF-NAME}.
  IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN 
     DO:
         ASSIGN LC_GLNO_TO = LC_GLNO:SCREEN-VALUE.
         ASSIGN LC_GLNO_TO:SCREEN-VALUE = LC_GLNO_TO.
     END.   
  ELSE   
     DO:
         FIND FIRST CHART WHERE CHART.GL_No BEGINS TRIM(LC_GLNO_TO) NO-LOCK NO-ERROR.
         IF AVAILABLE CHART THEN 
            DO:         
                ASSIGN {&SELF-NAME}:SCREEN-VALUE = CHART.GL_No.
            END.       
         ELSE   
            DO: 
                APPLY "HELP" TO SELF.
                RETURN NO-APPLY.
            END.
         IF {&SELF-NAME}:SCREEN-VALUE < LC_GLNO THEN
            DO:
                MESSAGE "Attention !!! Wrong LIMITS" VIEW-AS ALERT-BOX. 
                RETURN NO-APPLY.
            END.
    END.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_details Main-Dlg
ON LEAVE OF LL_details IN FRAME Main-Dlg /* W/O details */
DO:
    assign {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_details Main-Dlg
ON VALUE-CHANGED OF LL_details IN FRAME Main-Dlg /* W/O details */
DO:
  assign {&SELF-NAME}.
  IF LL_DETAILS THEN DO:
     ASSIGN LL_THIRD = NO.
     DISPLAY LL_THIRD WITH FRAME MAIN-DLG.
     DISABLE LL_Third WITH FRAME MAIN-DLG.
  END.
  ELSE ENABLE LL_THIRD WITH FRAME MAIN-DLG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Third
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Third Main-Dlg
ON VALUE-CHANGED OF LL_Third IN FRAME Main-Dlg /* Third party */
DO:
  assign {&SELF-NAME}.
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
   /*IF LL_Halted THEN DO:
      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0.
   END.*/
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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

  {&OPEN-QUERY-Main-Dlg}
  GET FIRST Main-Dlg.
  DISPLAY LL_Third LL_details LC_Status LC_Process 
      WITH FRAME Main-Dlg.
  ENABLE RECT-27 LL_Third LC_GLNO LC_GLNO_TO LL_details Btn_Print Btn_Cancel 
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
DEF VAR LI_NBR AS INT NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.
DEF VAR LC_TYPE AS CHAR NO-UNDO.

/* BY BETTY --- START */
DEFINE VARIABLE LC_STRING AS CHAR.

IF PB_TOTAL = 0  THEN 
     MESSAGE "NO RECORDS ARE AVAILABLE FOR PRINT".
ELSE DO :
ASSIGN LC_FileName = GC_Dir + "ACCLH.TXT".
       
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
/* Close Stream */
OUTPUT STREAM DataStream CLOSE.
ASSIGN LC_FileName   = GC_Dir + "ACCL.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).

ASSIGN LI_Nbr = 0.
       

MAIN-LOOP:                          /* Don't Change */
DO WITH FRAME Main-Dlg:
    FOR EACH CHART  NO-LOCK WHERE (TRIM(LC_GLNO) = "" OR (CHART.GL_NO >= LC_GLNO AND CHART.GL_NO <= LC_GLNO_TO)), 
       EACH CURRENCY NO-LOCK WHERE CURRENCY.CUR_CODE = CHART.CUR_CODE  BY CHART.GL_NO  : 
        PROCESS EVENTS.
        
        IF LL_Halted THEN DO:
           RUN ConfirmStop.
           IF LL_Halted THEN LEAVE MAIN-LOOP.
        END.
        IF NOT(LL_DETAILS AND (CHART.GL_level = 5)) THEN DO:
           ASSIGN LC_TYPE = "Group".
           IF CHART.GL_Detail      THEN ASSIGN LC_TYPE = "Detail".
           IF CHART.GL_3rdParty    THEN ASSIGN LC_TYPE = "3rd Party".
           IF CHART.GL_Grp_3rdP    THEN ASSIGN LC_TYPE = "Group 3rd Party".
           IF CHART.GL_Grp_Detail  THEN ASSIGN LC_TYPE = "Group of Details".
           IF CHART.GL_Grp_RCenter THEN ASSIGN LC_TYPE = "Group Rev/cost".
           IF CHART.GL_RCENTER     THEN ASSIGN LC_TYPE = "Rev/Cost Center".
           EXPORT STREAM DataStream DELIMITER ","        
                  FILL(" " , (CHART.GL_LEVEL - 1)  ) + STRING (CHART.GL_NO, "99-999-99.X")
                  CHART.GL_Desc
                  CURRENCY.Cur_SHORT
                  LC_TYPE
                  CHART.GL_Official.
           ASSIGN LI_NBR = LI_NBR + 1.
           ASSIGN LC_PROCESS = STRING (CHART.GL_NO, "99-999-99.X") + " " + CHART.GL_Desc.
           DISPLAY LC_PROCESS WITH FRAME MAIN-DLG.
           IF LL_THIRD THEN
              DO: 
                  FOR EACH ACCOUNTS NO-LOCK WHERE CHART.GL_No = ACCOUNTS.GL_No             
                           BY ACCOUNTS.PIN BY ACCOUNTS.PIN_Seq :
                                 
                     PROCESS EVENTS.
                     IF LL_Halted THEN DO:
                         RUN ConfirmStop.
                         IF LL_Halted THEN LEAVE MAIN-LOOP.
                     END.
                     LC_TYPE = "3rd P account".
                     EXPORT STREAM DataStream DELIMITER ","               
                        FILL(" " , (CHART.GL_LEVEL + 1) ) + STRING(ACCOUNTS.PIN) + "-" + STRING(ACCOUNTS.PIN_Seq) 
                        FILL(" " , 4 ) + ACCOUNTS.Acc_Name
                        CURRENCY.Cur_SHORT
                        LC_TYPE
                        CHART.GL_Official.                    
                   ASSIGN LI_Nbr = LI_Nbr + 1.      
               END.                 
              END. 
        END.     
        RUN SetProgressBar (1).         /* Increment P-Bar by 1 */        
   END.     
END.     

ASSIGN LC_PROCESS = "Done".       
DISPLAY LC_PROCESS WITH FRAME MAIN-DLG.
   
OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = "acc\reports\ACCL.xls"
       cXLSFile = GC_Dir + "ACCL.xls"
       cXLSCaption = "Ledger Accounts List"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.
END. /* IF PB-TOTAL */

RUN SETPROGRESSBAR(0).
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
  /* IF iIncrementValue = 0 THEN
      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0
             pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue
             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total.*/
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

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


