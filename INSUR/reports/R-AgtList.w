&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: util\R-Users.w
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
&SCOPED-DEFINE REP_NAME     "Agents"
&SCOPED-DEFINE REP_DESC     "Agents List"
&SCOPED-DEFINE REP_TABLE    AGENTS
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "insur\reports\"
&SCOPED-DEFINE PROG_NAME    "R-Agt.w"
&SCOPED-DEFINE REP_TEMP     "Agents.XLS"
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
DEF VAR LC_FLAG              AS LOG          NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-UnitHead
FIELD T-UH_Agent     AS CHAR 
FIELD T-Agt_Code     AS CHAR
FIELD T-Pyr_ID       AS CHAR
FIELD T-Type         AS CHAR
INDEX I-INDEX        IS PRIMARY T-Type T-UH_Agent T-Agt_Code T-Pyr_ID.


DEF NEW SHARED TEMP-TABLE T-Print
FIELD T-UH_Agent     AS CHAR 
FIELD T-Agt_Code     AS CHAR
FIELD T-Pyr_ID       AS CHAR
FIELD T-Type         AS CHAR
INDEX I-INDEX        IS PRIMARY T-Type T-UH_Agent T-Agt_Code.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS rd_choice Btn_Print Rd_Option Btn_Cancel ~
RECT-1 RECT-2 
&Scoped-Define DISPLAYED-OBJECTS rd_choice Rd_Option LC_Status 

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

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 72.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE rd_choice AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Agents List", 1,
"List Of Unit Head,Consultants and Salesman", 2
     SIZE 47.4 BY 2.29 NO-UNDO.

DEFINE VARIABLE Rd_Option AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", 1,
"In Force", 2
     SIZE 19.6 BY 2.33 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 49.4 BY 2.71.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 49.4 BY 2.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     rd_choice AT ROW 1.33 COL 3.6 NO-LABEL
     Btn_Print AT ROW 1.81 COL 58.2 HELP
          "Generate Report"
     Rd_Option AT ROW 4.29 COL 3.6 NO-LABEL
     Btn_Cancel AT ROW 4.67 COL 58.2
     LC_Status AT ROW 7.33 COL 1.6 NO-LABEL
     RECT-1 AT ROW 4.19 COL 2
     RECT-2 AT ROW 1.19 COL 2
     SPACE(27.59) SKIP(4.71)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Agents List Report"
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
ON END-ERROR OF FRAME Main-Dlg /* Print Agents List Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Agents List Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Agents List Report */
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
   ASSIGN rd_choice.
   
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN SetProgressBar (0).         /* Reset Progress Bar */
   IF RD_Choice = 1 THEN RUN GenerateAgents.
      ELSE               RUN GenerateUnitHead.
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


&Scoped-define SELF-NAME rd_choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rd_choice Main-Dlg
ON VALUE-CHANGED OF rd_choice IN FRAME Main-Dlg
DO:
    Assign {&self-name}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rd_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rd_Option Main-Dlg
ON VALUE-CHANGED OF Rd_Option IN FRAME Main-Dlg
DO:
  Assign {&self-name}.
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
  DISPLAY rd_choice Rd_Option LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE rd_choice Btn_Print Rd_Option Btn_Cancel RECT-1 RECT-2 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateAgents Main-Dlg 
PROCEDURE GenerateAgents :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NBR AS INT NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.

/* BY BETTY --- START */

DEFINE BUFFER agt-buffer      FOR AGENTS .
DEFINE BUFFER per-buffer      FOR PERSONS.

DEFINE VARIABLE   lc_agtarea  AS character NO-UNDO.
DEFINE VARIABLE   lc_agttype  AS character NO-UNDO.
DEFINE VARIABLE   lc_string   AS character NO-UNDO.
DEFINE VARIABLE   lc_string1  AS character NO-UNDO.
DEFINE VARIABLE   lc_string2  AS character NO-UNDO.
DEFINE VARIABLE   lc_BrdAgt   AS character NO-UNDO.
DEF VAR           LL_FLAG     AS LOGICAL   NO-UNDO.
DEF VAR           LC_AgtR     AS Character NO-UNDO.
DEF VAR           Lc_AgtT     AS Character NO-UNDO.
DEF VAR           LC_Recruited AS Character NO-UNDO.
DEF VAR           Lc_Pyramid  AS Character NO-UNDO.
DEF VAR           Lc_PyrCateg AS Character NO-UNDO.
DEF VAR           Lc_Ovrride  AS Character NO-UNDO.
DEF VAR           Lc_Stat     AS Character NO-UNDO.   

ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "AGENTSH.TXT".       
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
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "AGENTS.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

ASSIGN LI_Nbr = 0
       lc_agttype = "".         

MAIN-LOOP:                          /* Don't Change */

DO WITH FRAME Main-Dlg:  
   FOR EACH AGENTS NO-LOCK, 
       EACH PERSONS where PERSONS.pin = AGENTS.pin  NO-LOCK  :
       IF rd_Option = 2 AND  AGENTS.Agt_Status THEN NEXT.
        PROCESS EVENTS.        
  
        IF LL_Halted THEN DO:
           RUN ConfirmStop.
           IF LL_Halted THEN LEAVE MAIN-LOOP.
        END.
        
        Assign Lc_AgtR = AGENTS.agt_area.

        Assign Lc_AgtT = AGENTS.AGT_TYPE.

        lc_recruited = AGENTS.Recruit_Agt.

        FIND AGT-buffer  where agt-buffer.Agt_Code  = lc_recruited NO-LOCK NO-ERROR. 

        lc_BrdAgt = AGENTS.Borderau_Agt.
      
        FIND AGT-buffer  where agt-buffer.Agt_Code  = lc_BrdAgt NO-LOCK NO-ERROR. 
        IF AVAILABLE agt-buffer then do:  
            FIND PER-BUFFER WHERE PER-BUFFER.PIN = AGT-BUFFER.PIN NO-LOCK NO-ERROR.
                IF AVAILABLE per-buffer then do :
                       LC_STRING2 = Trim(AGENTS.Borderau_Agt) + "-" + PER-BUFFER.FIRSTNAME + " " + PER-BUFFER.FAMILY.
                END.
        END.
        ELSE DO:
            LC_STRING2 = "".
        END.
        
        Find CODES WHERE CODES.Tbl_Name = "MARKETING LIST" and CODES.Code = AGENTS.Agt_MrkLst no-lock no-error.
        If Available codes and  trim(AGENTS.Agt_MrkLst) <> "" then Assign Lc_String1 = CODES.Eng_Full.
        else Lc_String1 = "".
        
        Assign Lc_Pyramid = ""
               LC_ovrride = "".
        IF     AGENTS.AGT_TYPE = "B" OR AGENTS.AGT_TYPE = "R" 
            OR AGENTS.AGT_TYPE = "K" OR AGENTS.AGT_TYPE = "O" THEN DO:
            FOR EACH PYRCATEG WHERE PYRCATEG.AGT_TYPE = AGENTS.AGT_TYPE NO-LOCK:
                Lc_Pyramid = Lc_Pyramid +  PYRCATEG.Pyr_ID + " " + STRING(PYRCATEG.Com_Pct,">>9.99%") + ",".
            END.
        END.
        ELSE DO:

        For Each AgtPyr where AgtPyr.Agt_Code = Agents.Agt_Code 
                          AND AGTPYR.Is_Active no-lock:
            Assign Lc_Pyramid = lc_Pyramid + AGTPYR.Pyr_ID + " " + AGTPYR.Level + if AGTPYR.Is_Active  and trim(AGTPYR.Pyr_ID) <> ""  then "*," else ",".
            ASSIGN LC_ovrride = "".
            ASSIGN LC_ovrride = LC_ovrride + (IF AGTPYR.UH_Code <> "" THEN "Unit Head :" + AGTPYR.UH_Code ELSE "").
            ASSIGN LC_ovrride = LC_ovrride + (IF AGTPYR.CN_Code <> "" THEN "Consultant : " + AGTPYR.CN_Code ELSE "").
            ASSIGN LC_ovrride = LC_ovrride + (IF AGTPYR.SL_Code <> "" THEN "Salesman : " + AGTPYR.SL_Code ELSE "").
        End.
        END.
        
        if AGENTS.Agt_Status and AGENTS.Last_Modified <> ? then lc_stat = "S on " + string(AGENTS.Last_Modified,"99/99/9999").
        else lc_stat = "".

        if lc_pyramid <> "" then Lc_Pyramid = substring(lc_Pyramid,1,length(lc_pyramid) - 1 ).
        
        EXPORT STREAM DataStream DELIMITER ","
               AGENTS.Agt_Code + "-" + PERSONS.FIRSTNAME + " " + PERSONS.FAMILY + " [" + string(PERSONS.PIN,">>>>>>>9") + "]"
               Lc_AgtR
               lc_AgtT
               string(month(AGENTS.in_Date),"99") + "/" + string(day(AGENTS.in_Date),"99") + "/" + string(year(AGENTS.in_Date),"9999")
               lc_string1
               Lc_String2
               Lc_Recruited
               Lc_Pyramid
               lc_Ovrride
               Lc_Stat.
        LI_Nbr = LI_Nbr + 1.
        RUN SetProgressBar (1).         /* Increment P-Bar by 1 */
   END. /* for each */

END. /*do with */

OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} +  "AGENTSLIST.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "AGENTSLIST.xls"
       cXLSCaption = "IMS.2 Agents List"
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateUnitHead Main-Dlg 
PROCEDURE GenerateUnitHead :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_NBR AS INT NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.


DEFINE BUFFER agt-buffer      FOR AGENTS .
DEFINE BUFFER agt-bord-buffer FOR AGENTS .
DEFINE BUFFER per-buffer      FOR PERSONS.
DEFINE BUFFER b-PERSONS       FOR PERSONS.

DEFINE VARIABLE   lc_agtarea  AS character NO-UNDO.
DEFINE VARIABLE   lc_agttype  AS character NO-UNDO.
DEFINE VARIABLE   lc_string   AS character NO-UNDO.
DEFINE VARIABLE   lc_string1  AS character NO-UNDO.
DEFINE VARIABLE   lc_string2  AS character NO-UNDO.
DEFINE VARIABLE   lc_string3  AS character NO-UNDO.
DEFINE VARIABLE   lc_BrdAgt   AS character NO-UNDO.
DEF VAR           LL_FLAG     AS LOGICAL   NO-UNDO.
DEF VAR           LC_AgtR     AS Character NO-UNDO.
DEF VAR           Lc_AgtT     AS Character NO-UNDO.
DEF VAR           LC_Recruited AS Character NO-UNDO.
DEF VAR           Lc_Pyramid  AS Character NO-UNDO.
DEF VAR           Lc_Pyramid1  AS Character NO-UNDO.
DEF VAR           Lc_PyrCateg AS Character NO-UNDO.
DEF VAR           Lc_Ovrride  AS Character NO-UNDO.
DEF VAR           Lc_Stat     AS Character NO-UNDO.   

ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "AGENTSHUN.TXT".       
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
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "AGENTSUN.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

ASSIGN LI_Nbr = 0
       lc_agttype = "".     
FOR EACH AGTPYR WHERE AGTPYR.Is_Active AND (AGTPYR.UH_Code <> "" OR AGTPYR.CN_Code <> "" OR AGTPYR.SL_Code <> "") NO-LOCK:
    CREATE T-UnitHead.
    ASSIGN T-UnitHead.T-UH_Agent = IF AGTPYR.UH_Code <> "" THEN AGTPYR.UH_Code 
                              ELSE IF AGTPYR.CN_Code <> "" THEN AGTPYR.CN_Code ELSE AGTPYR.SL_Code
           T-UnitHead.T-Agt_Code = AGTPYR.Agt_Code
           T-UnitHead.T-Pyr_ID   = AGTPYR.Pyr_ID
           T-UnitHead.T-Type     = IF AGTPYR.UH_Code <> "" THEN "U" 
                              ELSE IF AGTPYR.CN_Code <> "" THEN "C" ELSE "S".
END.
/*OUTPUT TO "C:\IMS\CHRISTI.TXT".
    FOR EACH T-UNITHEAD NO-LOCK:
        EXPORT T-UNITHEAD.
    END.
OUTPUT CLOSE.*/
MAIN-LOOP:                          /* Don't Change */

DO WITH FRAME Main-Dlg:  
   FOR EACH AGENTS WHERE NOT AGENTS.Agt_Status NO-LOCK:
       IF rd_Option = 2 AND  AGENTS.Agt_Status THEN NEXT.
  
       PROCESS EVENTS.        

       IF LL_Halted THEN DO:
          RUN ConfirmStop.
          IF LL_Halted THEN LEAVE MAIN-LOOP.
       END.
       FIND CODES WHERE CODES.Tbl_Name = "AGENT_UNITHEAD" 
                    AND CODES.Code     = AGENTS.Agt_Code no-error.
       IF AVAILABLE CODES THEN DO:
          
          CREATE T-Print.
          ASSIGN T-Print.T-UH_Agent = CODES.Eng_Full
                 T-Print.T-Agt_Code = AGENTS.Agt_Code
                 T-Print.T-Pyr_ID   = ""
                 T-Print.T-Type     = "B".
       END.
       FOR EACH T-UnitHead WHERE T-UnitHead.T-UH_Agent = AGENTS.Agt_Code NO-LOCK:
           FIND T-Print WHERE T-Print.T-UH_Agent = T-UnitHead.T-UH_Agent 
                         AND  T-Print.T-Agt_Code = T-UnitHead.T-Agt_Code 
                         AND  T-Print.T-Type     = T-UnitHead.T-Type NO-LOCK NO-ERROR.
           IF NOT AVAIL T-Print  THEN DO:
           CREATE T-Print.
           ASSIGN T-Print.T-UH_Agent = T-UnitHead.T-UH_Agent
                  T-Print.T-Agt_Code = T-UnitHead.T-Agt_Code
                  T-Print.T-Type     = T-UnitHead.T-Type.
           END.
                  T-Print.T-Pyr_ID   = T-Print.T-Pyr_ID + T-UnitHead.T-Pyr_ID + " " + ",".

       END.
   END.
       FOR EACH T-PRINT NO-LOCK:
           FIND AGENTS  where AGENTS.Agt_Code  = T-Print.T-UH_Agent NO-LOCK NO-ERROR. 
           IF AVAILABLE AGENTS then do:  
               FIND PERSONS where PERSONS.pin = AGENTS.pin NO-LOCK NO-ERROR.
                   IF AVAILABLE PERSONS then do :
                          LC_STRING1 = trim(PERSONS.FIRSTNAME + " " + PERSONS.FAMILY + " [" + string(PERSONS.PIN,">>>>>>>9") + "]").
                   END.
           END.
           Assign Lc_Pyramid = "".
           FIND AGT-buffer  where agt-buffer.Agt_Code  = T-Print.T-Agt_Code NO-LOCK NO-ERROR. 
           IF AVAILABLE agt-buffer then do:  
               FIND PER-BUFFER WHERE PER-BUFFER.PIN = AGT-BUFFER.PIN NO-LOCK NO-ERROR.
                   IF AVAILABLE per-buffer then do :
                          LC_STRING2 = trim(PER-BUFFER.FIRSTNAME + " " + PER-BUFFER.FAMILY + " [" + string(PER-BUFFER.PIN,">>>>>>>9") + "]").
                          IF     agt-buffer.AGT_TYPE = "B" OR agt-buffer.AGT_TYPE = "R" 
                              OR agt-buffer.AGT_TYPE = "K" OR agt-buffer.AGT_TYPE = "O" THEN DO:
                              FOR EACH PYRCATEG WHERE PYRCATEG.AGT_TYPE = agt-buffer.AGT_TYPE NO-LOCK:
                                  Lc_Pyramid = Lc_Pyramid +  PYRCATEG.Pyr_ID + " " + STRING(PYRCATEG.Com_Pct,">>9.99%") + ",".
                              END.
                          END.
                          ELSE DO:

                          For Each AgtPyr where AgtPyr.Agt_Code = agt-buffer.Agt_Code 
                                            AND AGTPYR.Is_Active no-lock:
                              Assign Lc_Pyramid = lc_Pyramid + AGTPYR.Pyr_ID + " " + AGTPYR.Level + if AGTPYR.Is_Active  and trim(AGTPYR.Pyr_ID) <> ""  then "*," else ",".
                          END.
                          END.

                   END.
           END.
           lc_BrdAgt = agt-buffer.Borderau_Agt.

           FIND AGT-BORD-buffer  where agt-BORD-buffer.Agt_Code  = lc_BrdAgt NO-LOCK NO-ERROR. 
           IF AVAILABLE agt-BORD-buffer then do:  
               FIND b-PERSONS WHERE b-PERSONS.PIN = AGT-BORD-BUFFER.PIN NO-LOCK NO-ERROR.
                   IF AVAILABLE b-PERSONS then do :
                          lc_string3  = Trim((lc_BrdAgt) + "-" + b-PERSONS.FIRSTNAME + " " + b-PERSONS.FAMILY).
                   END.
           END.
           ELSE DO:
               lc_string3 = "".
           END.
           Lc_Pyramid1 = T-Print.T-Pyr_ID.
           IF     AGENTS.AGT_TYPE = "B" OR AGENTS.AGT_TYPE = "R" 
               OR AGENTS.AGT_TYPE = "K" OR AGENTS.AGT_TYPE = "O" THEN DO:
               FOR EACH PYRCATEG WHERE PYRCATEG.AGT_TYPE = AGENTS.AGT_TYPE NO-LOCK:
                   Lc_Pyramid1 = Lc_Pyramid1 +  PYRCATEG.Pyr_ID + " " + STRING(PYRCATEG.Com_Pct,">>9.99%") + ",".
               END.
           END.
           if Lc_Pyramid1 <> "" then Lc_Pyramid1 = substring(Lc_Pyramid1,1,length(Lc_Pyramid1) - 1 ).
           
           if lc_pyramid <> "" then Lc_Pyramid = substring(lc_Pyramid,1,length(lc_pyramid) - 1 ).

        EXPORT STREAM DataStream DELIMITER ","
               T-Print.T-UH_Agent
               lc_string1
               AGENTS.Agt_Type
               T-Print.T-Type
               T-Print.T-Agt_Code
               Lc_String2
               lc_string3
               Lc_Pyramid1
               LC_Pyramid.
        LI_Nbr = LI_Nbr + 1.
        RUN SetProgressBar (1).         /* Increment P-Bar by 1 */
   END. /* for each */

END. /*do with */

OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} +  "AGENTSUH.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "AGENTSUH.xls"
       cXLSCaption = "IMS.2 Unit Head Agents List"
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue .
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

