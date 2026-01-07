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
&SCOPED-DEFINE REP_NAME     "AccessX"
&SCOPED-DEFINE REP_DESC     "IMS Access Rights Excel Report"
&SCOPED-DEFINE REP_TABLE    MODULES
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "Secur\"
&SCOPED-DEFINE PROG_NAME    "R-AccessXLS.w"
&SCOPED-DEFINE REP_TEMP     "AccessRights.XLS"
DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR PB_Total            AS INT          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.

DEF VAR LC_Users AS CHAR NO-UNDO.
DEF VAR cDQUsers AS CHAR NO-UNDO.
DEF VAR nDQUsers AS INT  NO-UNDO.

{incl\ExcelDef.i}
{incl\MakeRep.i}

/* Parameters Definitions ---                                           */
&IF "{&REP_SCOPE}" = "R" &THEN          /* IF Printing 1 Record Only */
 &IF DEFINED(UIB_is_Running) NE 0 &THEN
  DEF VAR LR_RECID AS RECID NO-UNDO.
  FIND FIRST ACCESS NO-LOCK.
  ASSIGN LR_RECID = RECID(ACESS).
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
&Scoped-Define ENABLED-OBJECTS cHelp Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS cHelp LC_Status 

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

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 72 BY 2.52 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     FGCOLOR 9  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     cHelp AT ROW 1.1 COL 1.4 NO-LABEL
     Btn_Print AT ROW 2.05 COL 74.6 HELP
          "Generate Report"
     Btn_Cancel AT ROW 3.48 COL 74.6
     LC_Status AT ROW 4 COL 1.4 NO-LABEL
     SPACE(17.39) SKIP(0.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Access Report in Excel"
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
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Access Report in Excel */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Access Report in Excel */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Access Report in Excel */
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
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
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
   RUN DBSysLog IN DQ-LIB1 ("Sec", "AccessRights", 91,
            "Access Rights Report Generated on Excel").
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
   FOR EACH USERS WHERE USERS.User_No < 11 
                     OR USERS.Unit_ID = "99" NO-LOCK:
       cDQUsers = cDQUsers + "," + USERS.User_Id.
   END.
   IF cDQUsers <> "" THEN 
      cDQUsers = SUBSTR(cDQUsers,2).
   nDQUsers = NUM-ENTRIES(cDQUsers).
   cHelp = "This will Generate and Export to Excel the IMS Access Rights as defined in your Database." + 
           chr(10) + chr(10) +
           "Press Print to start the Report Generation.". 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanUsers Main-Dlg 
PROCEDURE CleanUsers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR lFound AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   lFound = NO.
   IF nDQUsers < 1 THEN RETURN "".
   DO i = 1 TO nDQUsers:
      cEntry = ENTRY(i, cDQUsers).
      IF LOOKUP(cEntry, LC_Users) > 0 THEN DO:
         LC_Users = REPLACE(LC_Users, cEntry, "").
         lFound = YES.
      END.
   END.
   IF lFound THEN DO:
      LC_Users = REPLACE(LC_Users, "!,", ",").
      LC_Users = REPLACE(LC_Users, ",,", ",").
      IF LENGTH(LC_Users) > 1 THEN DO:
          IF SUBSTR(LC_Users, LENGTH(LC_Users), 1) = "," THEN DO:
             LC_Users = SUBSTR(LC_Users, 1, LENGTH(LC_Users) - 1).
          END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY cHelp LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE cHelp Btn_Print Btn_Cancel 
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
DEF VAR LL_Pwd AS LOG NO-UNDO.
DEF VAR LC_Units AS CHAR NO-UNDO.
DEF VAR cModule AS CHAR NO-UNDO.
DEF VAR cRemUsers AS CHAR NO-UNDO.

DEF VAR i AS INT NO-UNDO.
DEF VAR nEntries AS INT NO-UNDO.
DEF VAR nHalf AS INT NO-UNDO.

ASSIGN LC_FileName = GC_Dir + "AccessRightsHdr.TXT".
       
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
ASSIGN LC_FileName   = GC_Dir + "AccessRights.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).
ASSIGN LI_Nbr = 0.
MAIN-LOOP:                          /* Don't Change */
DO WITH FRAME Main-Dlg:

   FOR EACH ACCESS WHERE ACCESS.HideSecurity = no NO-LOCK,
       EACH MODULES OF ACCESS WHERE MODULES.Module_Status = 2 NO-LOCK
       BREAK BY MODULES.SysModule
             BY ACCESS.Module:
       PROCESS EVENTS.
       IF LL_Halted THEN DO:
          RUN ConfirmStop.
          IF LL_Halted THEN LEAVE MAIN-LOOP.
       END.
       ASSIGN LL_Pwd   = (ACCESS.Password <> "")
              LI_Nbr   = LI_Nbr + 1.

       CASE ACCESS.Units:
            WHEN "*" THEN LC_Units = "A L L".
            WHEN ""  THEN LC_Units = "N o n e".
            OTHERWISE DO:
                 ASSIGN LC_Units = REPLACE(ACCESS.Units, ",99", "")
                        LC_Units = REPLACE(ACCESS.Units, "99", "").
                 IF INDEX(LC_Units, "*") > 0 AND
                    INDEX(LC_Units, "!") > 0 THEN DO:
                    ASSIGN LC_Units = REPLACE(LC_Units, ",*", "")
                           LC_Units = "A L L  EXCEPT: " + REPLACE(LC_Units, "!", "").
                 END.
             END.
       END CASE.
       cRemUsers = "".
       CASE ACCESS.Users:
            WHEN "*" THEN LC_Users = "A L L".
            WHEN ""  THEN LC_Users = "N o n e".
            OTHERWISE DO:
                 LC_Users = ACCESS.Users.
                 RUN CleanUsers.
                 IF INDEX(LC_Users, "*") > 0 AND
                    INDEX(LC_Users, "!") > 0 THEN DO:
                    ASSIGN LC_Users = REPLACE(LC_Users, ",*", "").
                           LC_Users = "A L L  EXCEPT: " + REPLACE(LC_Users, "!", "").
                 END.
                 IF LENGTH(LC_Users) > 240 THEN DO:
                    ASSIGN nEntries = NUM-ENTRIES(LC_Users)
                           nHalf = INTEGER(nEntries / 2)
                           LC_Work = LC_Users
                           LC_Users = "".
                    DO i = 1 TO nHalf:
                       LC_Users = LC_Users + "," + ENTRY(i, LC_Work).
                    END.
                    DO i = nHalf + 1 TO nEntries:
                       cRemUsers = cRemUsers + "," + ENTRY(i, LC_Work).
                    END.
                 END.
              END.
       END CASE.
       cModule = (IF MODULES.SysModule <> ""
                      THEN CAPS(SUBSTR(MODULES.SysModule,2))
                      ELSE "").
       EXPORT STREAM DataStream DELIMITER ","
              cModule
              REPLACE(MODULES.Module_Desc, ",", " ")
              REPLACE(ACCESS.Button_Desc, ",", " ")
              (IF ACCESS.Level > 1 THEN ACCESS.Level ELSE 0)
              /* STRING(ACCESS.Log_Event, "yes/") */
              STRING(LL_Pwd, "yes/")
              LC_Units 
              LC_Users
              .
       LI_Nbr = LI_Nbr + 1.
       IF cRemUsers <> "" THEN DO:
          EXPORT STREAM DataStream DELIMITER ","
              ""
              ""
              "... Cont'd"
              0
              /* STRING(ACCESS.Log_Event, "yes/") */
              ""
              LC_Units
              cRemUsers
              .
          LI_Nbr = LI_Nbr + 1.       
       END.
   END.
END.

EXPORT STREAM DataStream DELIMITER ","
       "".
LI_Nbr = LI_Nbr + 1.
EXPORT STREAM DataStream DELIMITER ","
       "U N I T S   L E G E N D".

LI_Nbr = LI_Nbr + 1.
FOR EACH UNITS WHERE UNITS.Unit_ID > "00"
                 AND UNITS.Unit_ID < "99" NO-LOCK:
    EXPORT STREAM DataStream DELIMITER ","
           UNITS.Unit_ID 
           REPLACE(UNITS.Unit_Name, ",", " ")
           .
    LI_Nbr = LI_Nbr + 1.
END.
OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".
ASSIGN cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_Nbr,">>>>>>>>9"))
       cOrgXLS  = "secur\AccessRights.xls"
       cXLSFile = GC_Dir + "AccessRights.xls"
       cXLSCaption = "IMS Access Rights Report"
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

