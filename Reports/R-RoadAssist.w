&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: Dev\Betty\R-RoadAssistance.w
  Description: System Users List
       Author: B. Kassab
 XLS Password: SysAdmin
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "RoadAssistance"
&SCOPED-DEFINE REP_DESC     "Road Assistance Report"
&SCOPED-DEFINE REP_TABLE    SUBFYL
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "reports\"
&SCOPED-DEFINE PROG_NAME    "R-RoadAssist.w"
&SCOPED-DEFINE REP_TEMP     "RoadAssist.XLS"

&SCOPED-DEFINE DOCUMENTS-DIR  "_DOCUMENTS-DIR"

DEF VAR LL_Halted      AS LOG   NO-UNDO.
DEF VAR PB_NRecords    AS INT   NO-UNDO.
DEF VAR PB_Total       AS INT   NO-UNDO.
DEF VAR LC_Work        AS CHAR  NO-UNDO.
DEF VAR LI_Work        AS INT   NO-UNDO.
DEF VAR LL_Work        AS LOG   NO-UNDO.
DEF VAR i              AS INT   NO-UNDO.
DEF VAR LC_FilesLoc    AS CHAR  NO-UNDO.
DEF VAR LC_RepName     AS CHAR  NO-UNDO.
DEF VAR LC_RoadAssDate AS CHAR  NO-UNDO.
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
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_Date Btn_Print Btn_Cancel RECT-2 RECT-4 
&Scoped-Define DISPLAYED-OBJECTS LD_Date lc_Company lc_Att LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 lc_Company lc_Att 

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

DEFINE VARIABLE lc_Att AS CHARACTER FORMAT "X(256)":U 
     LABEL "Attn." 
     VIEW-AS FILL-IN 
     SIZE 69.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE lc_Company AS CHARACTER FORMAT "X(256)":U 
     LABEL "M/s" 
     VIEW-AS FILL-IN 
     SIZE 69.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 81.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Up to Date" 
     VIEW-AS FILL-IN 
     SIZE 14.8 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 98.2 BY 2.76.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 3.33.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LD_Date AT ROW 2.43 COL 15 COLON-ALIGNED
     lc_Company AT ROW 6.43 COL 9.8 COLON-ALIGNED
     lc_Att AT ROW 7.57 COL 9.8 COLON-ALIGNED
     Btn_Print AT ROW 7.67 COL 85.2 HELP
          "Generate Report"
     Btn_Cancel AT ROW 9.1 COL 85.2
     LC_Status AT ROW 9.14 COL 2.4 NO-LABEL
     RECT-2 AT ROW 1.71 COL 2.4
     RECT-4 AT ROW 5.52 COL 2.4
     "Assistance Company Adressee" VIEW-AS TEXT
          SIZE 30.2 BY .62 AT ROW 5.19 COL 3.8
     SPACE(66.99) SKIP(4.75)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Road Assistance Report"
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

/* SETTINGS FOR FILL-IN lc_Att IN FRAME Main-Dlg
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN lc_Company IN FRAME Main-Dlg
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Road Assistance Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Road Assistance Report */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Road Assistance Report */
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
   ASSIGN LD_Date.
   /*IF LD_Date > TODAY THEN DO:
      MESSAGE "Please enter a valid Date." VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.*/  

   RUN Save_Defaults.
   
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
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


&Scoped-define SELF-NAME lc_Att
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lc_Att Main-Dlg
ON LEAVE OF lc_Att IN FRAME Main-Dlg /* Attn. */
DO:
    ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME lc_Company
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lc_Company Main-Dlg
ON LEAVE OF lc_Company IN FRAME Main-Dlg /* M/s */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Define Variables */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:   

     
   RUN enable_UI.
   ASSIGN LD_Date = TODAY
          LD_Date:SCREEN-VALUE = STRING(TODAY).
          
   RUN Get_Defaults.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

{incl\ExclProc.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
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
  DISPLAY LD_Date lc_Company lc_Att LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE LD_Date Btn_Print Btn_Cancel RECT-2 RECT-4 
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
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_Nbr        AS INT  NO-UNDO.
DEF VAR LC_FileName   AS CHAR NO-UNDO.
DEF VAR LL_SKIP       AS LOG  NO-UNDO.
DEF VAR LC_TIME       AS CHAR NO-UNDO.

ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "ROADH.TXT".
       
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
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "ROAD.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                          
DO WITH FRAME Main-Dlg:
    RUN SETPROGRESSBAR(0).
    ASSIGN LC_TIME = STRING(TIME,"hh:mm:ss").
    FOR EACH PRODUCT WHERE PRODUCT.TemplateCode = "AMI" NO-LOCK,
        EACH POLCOM WHERE POLCOM.Product     = PRODUCT.Product
                      AND POLCOM.Rec_Type    = "1"
                      AND POLCOM.Status_Code = "I"
                      AND POLCOM.Expiry >= LD_Date
                      AND POLCOM.Inception <= LD_Date NO-LOCK,
            EACH SMAMVI WHERE SMAMVI.Pol_SerNo = POLCOM.Pol_SerNo
                          AND (SMAMVI.CoverType = "T" OR SMAMVI.CoverType = "C")
                          AND SMAMVI.SOSCover NO-LOCK:

            PROCESS EVENTS.
            IF LL_Halted THEN DO:
               RUN ConfirmStop.
               IF LL_Halted THEN LEAVE MAIN-LOOP.
            END.
            RUN SETPROGRESSBAR(1).
             IF NOT LL_SKIP THEN DO:                  
                 EXPORT STREAM DataStream DELIMITER ","
                     POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>>9"))
                     SMAMVI.BrandName                                                 
                     SMAMVI.PlateNo
                     "d" + STRING(POLCOM.INCEPTION, "99/99/9999")
                     "d" + STRING(POLCOM.Expiry, "99/99/9999").   
                 ASSIGN LI_Nbr = LI_NBR + 1.
             END.
             ELSE
                 ASSIGN LL_SKIP = FALSE.
    END.    
END.

OUTPUT STREAM DataStream CLOSE.
MESSAGE  LC_TIME SKIP STRING(TIME,"hh:mm:ss").
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "ROADAssist.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "ROADAssist.xls"
       cXLSCaption = "IMS.2 Road Assistance List"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

RUN SETPROGRESSBAR(0).

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_Defaults Main-Dlg 
PROCEDURE Get_Defaults :
/*------------------------------------------------------------------------------
  Purpose: Get_Defaults    
------------------------------------------------------------------------------*/
FIND CODES WHERE CODES.Tbl_Name = "_DEFAULTS" AND CODES.Code = "ACL" NO-ERROR.
IF AVAILABLE CODES THEN DO:
   ASSIGN Lc_Att     = ENTRY(2,CODES.Eng_Full)
          lc_Company = ENTRY(3,CODES.Eng_Full).
        
   DISPLAY {&LIST-5} WITH FRAME Main-Dlg .
END.
RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Save_Defaults Main-Dlg 
PROCEDURE Save_Defaults :
/*------------------------------------------------------------------------------
  Purpose:   Save_Defaults  
------------------------------------------------------------------------------*/

FIND CODES WHERE CODES.Tbl_Name = "_DEFAULTS" AND CODES.Code = "ACL" NO-ERROR.
IF NOT AVAILABLE CODES THEN DO:
   CREATE CODES.
   ASSIGN CODES.Tbl_Name = "_DEFAULTS" 
          CODES.Code = "ACL".
END.
ASSIGN CODES.Eng_Full = "YES" + "," + lc_Att + "," + lc_Company + "," + 
                        "YES" + "," + "0.00" + "," +
                        "YES".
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
   IF iIncrementValue = 0 THEN
      ASSIGN lc_status = ""/*chCtrlFrame:CONTROLS:ITEM(1):Value = 0*/
             pb_nrecords = 0.
   ELSE DO:
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue
             lc_status   = lc_status + ">".
      IF LENGTH(lc_Status) >= 65 THEN 
         Lc_Status = ">".
      DISPLAY lc_Status.   
   END.   
/*             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total */ .
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

