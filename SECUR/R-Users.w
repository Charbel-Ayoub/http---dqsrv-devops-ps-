&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: util\R-Users.w
  Description: System Users List
       Author: E. Irani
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
&SCOPED-DEFINE REP_NAME     "USERS"
&SCOPED-DEFINE REP_DESC     "IMS.2 System Users List"
&SCOPED-DEFINE REP_TABLE    USERS
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "Util\"
&SCOPED-DEFINE PROG_NAME    "R-Users.w"
&SCOPED-DEFINE REP_TEMP     "SysUsers.XLS"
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

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of handles for OCX Containers                            */
DEFINE VARIABLE CtrlFrame AS WIDGET-HANDLE NO-UNDO.
DEFINE VARIABLE chCtrlFrame AS COMPONENT-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     LABEL "" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.2 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_Status AT ROW 4.43 COL 1
     Btn_Print AT ROW 4.43 COL 74.4 HELP
          "Generate Report"
     Btn_Cancel AT ROW 5.67 COL 74.4
     SPACE(0.79) SKIP(0.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Users Report"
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

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* **********************  Create OCX Containers  ********************** */

&ANALYZE-SUSPEND _CREATE-DYNAMIC

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN

CREATE CONTROL-FRAME CtrlFrame ASSIGN
       FRAME        = FRAME Main-Dlg:HANDLE
       ROW          = 5.71
       COLUMN       = 2.2
       HEIGHT       = 1
       WIDTH        = 71.2
       HIDDEN       = no
       SENSITIVE    = yes.
      CtrlFrame:NAME = "CtrlFrame":U .
/* CtrlFrame OCXINFO:CREATE-CONTROL from: {0713E8D2-850A-101B-AFC0-4210102A8DA7} type: ProgressBar */
      CtrlFrame:MOVE-AFTER(Btn_Cancel:HANDLE IN FRAME Main-Dlg).

&ENDIF

&ANALYZE-RESUME /* End of _CREATE-DYNAMIC */


/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Users Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Users Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Users Report */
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
   {incl\DBCount.i &DB-TABLE     = "USERS" 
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
      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE control_load Main-Dlg _CONTROL-LOAD
PROCEDURE control_load :
/*------------------------------------------------------------------------------
  Purpose:     Load the OCXs    
  Parameters:  <none>
  Notes:       Here we load, initialize and make visible the 
               OCXs in the interface.                        
------------------------------------------------------------------------------*/

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN
DEFINE VARIABLE UIB_S    AS LOGICAL    NO-UNDO.
DEFINE VARIABLE OCXFile  AS CHARACTER  NO-UNDO.

OCXFile = SEARCH( "R-Users.wrx":U ).
IF OCXFile = ? THEN
  OCXFile = SEARCH(SUBSTRING(THIS-PROCEDURE:FILE-NAME, 1,
                     R-INDEX(THIS-PROCEDURE:FILE-NAME, ".":U), "CHARACTER":U) + "wrx":U).

IF OCXFile <> ? THEN
DO:
  ASSIGN
    chCtrlFrame = CtrlFrame:COM-HANDLE
    UIB_S = chCtrlFrame:LoadControls( OCXFile, "CtrlFrame":U)
  .
  RUN initialize-controls IN THIS-PROCEDURE NO-ERROR.
END.
ELSE MESSAGE "R-Users.wrx":U SKIP(1)
             "The binary control file could not be found. The controls cannot be loaded."
             VIEW-AS ALERT-BOX TITLE "Controls Not Loaded".

&ENDIF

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
  RUN control_load.
  DISPLAY LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print Btn_Cancel 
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

/* BY ELIE IRANI --- START */
DEF VAR LC_LastDept     AS CHAR NO-UNDO.
DEF VAR LC_DEPT         AS CHAR NO-UNDO.
DEF VAR LC_UserID       AS CHAR NO-UNDO.
DEF VAR LC_UserName     AS CHAR NO-UNDO.
DEF VAR LC_UnitList     AS CHAR NO-UNDO.
DEF VAR LC_NULL         AS CHAR NO-UNDO.
DEF VAR LC_Unit         AS CHAR NO-UNDO.
DEF VAR LC_Level        AS CHAR NO-UNDO.

ASSIGN LC_FileName = GC_Dir + "USERSH.TXT"
       LC_NULL = "".
       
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
ASSIGN LC_FileName   = GC_Dir + "USERS.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).
ASSIGN LI_Nbr = 0
       LC_LastDept = "".
MAIN-LOOP:                          /* Don't Change */
DO WITH FRAME Main-Dlg:
    FOR EACH USERS NO-LOCK 
          BY USERS.Unit_ID 
          BY USERS.User_ID:
        PROCESS EVENTS.
        IF LL_Halted THEN DO:
           RUN ConfirmStop.
           IF LL_Halted THEN LEAVE MAIN-LOOP.
        END.
        IF USERS.Unit_ID <> LC_LastDept THEN DO:
            FIND UNITS WHERE UNITS.Unit_ID = USERS.Unit_ID NO-LOCK NO-ERROR.
            IF AVAILABLE UNITS THEN DO:
                EXPORT STREAM DataStream DELIMITER ","
                    UNITS.Unit_Name LC_NULL LC_NULL LC_NULL LC_NULL LC_NULL.
                LI_Nbr = LI_Nbr + 1.    
                LC_LastDept = USERS.Unit_ID.
            END.    
        END.
        LC_Level = IF USERS.Level = 0 THEN "(Out)" ELSE STRING(USERS.Level,">9").
        IF USERS.Units = "*" OR
           USERS.Units = "" THEN DO:
            EXPORT STREAM DataStream DELIMITER ","
                LC_NULL USERS.User_ID USERS.User_Name LC_Level USERS.User_No USERS.Units.
            LI_Nbr = LI_Nbr + 1.
        END.
        ELSE DO:
            IF INDEX(USERS.Units,"!") = 0 THEN
               LC_UnitList = "".
            ELSE 
               ASSIGN LC_UnitList = "ALL UNITS EXCEPT: ".
            DO i = 1 TO NUM-ENTRIES(USERS.Units):
               LC_Unit = REPLACE(ENTRY(i, USERS.Units), "!","").
               FIND UNITS WHERE UNITS.Unit_ID = LC_Unit NO-LOCK NO-ERROR.
               IF AVAILABLE UNITS THEN
                  LC_UnitList = LC_UnitList + (IF i > 1 THEN ", " ELSE "") + UNITS.Unit_Name.
            END.
            EXPORT STREAM DataStream DELIMITER ","
               LC_NULL USERS.User_ID USERS.User_Name LC_Level USERS.User_No LC_UnitList.
            LI_Nbr = LI_Nbr + 1.
        END.        
        RUN SetProgressBar (1).         /* Increment P-Bar by 1 */
    END.
END.
OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".
ASSIGN cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_Nbr,">>>>>>>>9"))
       cOrgXLS  = "util\excel\SysUsers.xls"
       cXLSFile = GC_Dir + "SysUsers.xls"
       cXLSCaption = "IMS.2 System Users List"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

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
   IF iIncrementValue = 0 THEN
      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue
             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total.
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


