&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: util\R-Acc.w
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
&SCOPED-DEFINE REP_NAME     "Clients accounts"
&SCOPED-DEFINE REP_DESC     "Clients Accounts List"
&SCOPED-DEFINE REP_TABLE    accounts
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-Acc.w"
&SCOPED-DEFINE REP_TEMP     "Acc.XLS"
DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR PB_Total            AS INT          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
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
&Scoped-define INTERNAL-TABLES COLLECTOR

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH COLLECTOR SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg COLLECTOR
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg COLLECTOR


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-28 LC_PinNb Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_PinName LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 LC_PinName 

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

DEFINE VARIABLE LC_PinName AS CHARACTER FORMAT "X(50)":U INITIAL "All Persons" 
     VIEW-AS FILL-IN 
     SIZE 58 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PinNb AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "Person's Pin" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     LABEL "" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.2 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 87 BY 2.38.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      COLLECTOR SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_PinNb AT ROW 2.19 COL 14 COLON-ALIGNED AUTO-RETURN 
     LC_PinName AT ROW 2.19 COL 30 NO-LABEL
     LC_Status AT ROW 4.43 COL 1
     Btn_Print AT ROW 4.43 COL 74.4 HELP
          "Generate Report"
     Btn_Cancel AT ROW 5.67 COL 74.4
     " Scope" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 1.24 COL 3
     RECT-28 AT ROW 1.48 COL 2
     SPACE(0.59) SKIP(3.56)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Clients Accounts Report"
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

/* SETTINGS FOR FILL-IN LC_PinName IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L 3                                                  */
/* SETTINGS FOR FILL-IN LC_PinNb IN FRAME Main-Dlg
   NO-DISPLAY                                                           */
ASSIGN 
       LC_PinNb:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.COLLECTOR"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Clients Accounts Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Clients Accounts Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Clients Accounts Report */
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
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

   /* Count Records */
   {incl\DBCount.i &DB-TABLE     = "Accounts" 
                   &WHERE-CLAUSE = " " 
                   &COUNTER      = "PB_Total"}                   
   
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN SetProgressBar (0).         /* Reset Progress Bar */
   RUN Generate.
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


&Scoped-define SELF-NAME LC_PinNb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PinNb Main-Dlg
ON HELP OF LC_PinNb IN FRAME Main-Dlg /* Person's Pin */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_PinName
  &SCOPED-DEFINE DISPLAY-MSG       no
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LL_WORK = no.
  RUN help\Persons.w(LL_WORK, "", INPUT-OUTPUT LC_RETURN).
  IF LC_RETURN <> "" THEN DO:
     ASSIGN LC_PinNb:SCREEN-VALUE = ENTRY(1,LC_RETURN).
     RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), 
                         {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
     ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  END.
  APPLY "ENTRY" TO SELF.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PinNb Main-Dlg
ON LEAVE OF LC_PinNb IN FRAME Main-Dlg /* Person's Pin */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_PinName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  
  IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN 
     DO:
         ASSIGN {&DESC-FIELD}:SCREEN-VALUE = "All Persons".
     END.   
  ELSE   
     DO:
         RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), 
                             {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
         IF RETURN-VALUE = "ERROR" THEN 
            DO:
                APPLY "HELP" TO SELF.
                RETURN NO-APPLY.
            END.
         ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
         FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN = INTEGER(LC_PinNb:SCREEN-VALUE) NO-LOCK NO-ERROR.            
         IF NOT AVAILABLE ACCOUNTS THEN 
            DO:
               MESSAGE "This person have no accounts."
                  VIEW-AS ALERT-BOX ERROR.
               RETURN NO-APPLY.
            END.
         ASSIGN LC_PINNB.   
     END.       
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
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
   IF LL_Halted THEN DO:
 /*     ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0. */
   END.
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
  DISPLAY LC_PinName LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE RECT-28 LC_PinNb Btn_Print Btn_Cancel 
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

/* BY BETTY --- START */

DEFINE VARIABLE     LI_PIN     AS   INTEGER     NO-UNDO.
DEFINE VARIABLE     LC_STRING  AS   CHAR        NO-UNDO. 

IF PB_TOTAL = 0  THEN 
     MESSAGE "NO RECORDS ARE AVAILABLE FOR PRINT".
ELSE DO :
ASSIGN LC_FileName = GC_Dir + "ACCH.TXT".
       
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
ASSIGN LC_FileName   = GC_Dir + "ACC.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

ASSIGN LI_Nbr = 0
       LI_PIN = -1.


MAIN-LOOP:                          /* Don't Change */

DO WITH FRAME Main-Dlg:

    FOR EACH ACCOUNTS WHERE (LC_PinNb = 0 OR ACCOUNTS.PIN = LC_PinNb) NO-LOCK ,
         EACH PERSONS WHERE ACCOUNTS.PIN = PERSONS.PIN NO-LOCK            
             BREAK BY ACCOUNTS.PIN BY ACCOUNTS.PIN_Seq  : 

        PROCESS EVENTS.
        
        IF LL_Halted THEN DO:
           RUN ConfirmStop.
           IF LL_Halted THEN LEAVE MAIN-LOOP.
        END.

        IF FIRST-OF(ACCOUNTS.PIN) THEN DO : 

            IF PERSONS.Gender <> "F" AND PERSONS.Gender <>"M" THEN DO:
               ASSIGN LC_STRING = PERSONS.FirstName.
            END.   
            
            ELSE DO : 
               ASSIGN LC_STRING = ims.PERSONS.Family + " " + ims.PERSONS.FirstName.
            END.      
              
            EXPORT STREAM DataStream DELIMITER ","
                      ACCOUNTS.PIN 
                      LC_STRING
                      "" "" "" "" "".
            LI_Nbr = LI_Nbr + 1.
        END.               

       FIND FIRST CHART  WHERE ACCOUNTS.GL_No = CHART.GL_NO NO-LOCK NO-ERROR .        
       FIND FIRST CURRENCY WHERE CURRENCY.Cur_code = ACCOUNTS.CUR_CODE.
       IF AVAILABLE CHART THEN DO :
            EXPORT STREAM DataStream DELIMITER ","
                     "" ""
                    ACCOUNTS.PIN_Seq 
                    CURRENCY.Cur_SHORT                 
                    ACCOUNTS.Acc_Name     
                    ACCOUNTS.GL_No 
                    CHART.GL_Desc.                    
            ASSIGN LI_Nbr = LI_Nbr + 1.                                                     
            RUN SetProgressBar (1).         /* Increment P-Bar by 1 */        
       END. 
   END.     
END.     

OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = "acc\reports\ACC.xls"
       cXLSFile = GC_Dir + "ACC.xls"
       cXLSCaption = "IMS.2 Clients Accounts List"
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
 /*  IF iIncrementValue = 0 THEN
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


