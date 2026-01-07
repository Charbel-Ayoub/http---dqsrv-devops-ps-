&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: dev\Wassim\R-AgSub.w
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
&SCOPED-DEFINE REP_NAME     "AgentSub"
&SCOPED-DEFINE REP_DESC     "Agent Subscriptions"
&SCOPED-DEFINE REP_TABLE    SUBFYL
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "reports\"
&SCOPED-DEFINE PROG_NAME    "R-AgDoc"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "Insur\reports\sna\reports0.prl" 
&SCOPED-DEFINE MESS_FILE    GC_Dir + "themail.txt"
&SCOPED-DEFINE SUBS_FILE    GC_Dir + "Attach.TXT"


DEF VAR LC_Work             AS CHAR         NO-UNDO.

{INCL\MAKEREP.I}

/* email com-handles definition   ---                     */

/*DEFINE VARIABLE oMAPI       AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE oMessage    AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE oRecipient  AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE oAttachment AS COM-HANDLE NO-UNDO.*/

/* Local Variable Definitions ---                                       */
DEF VAR LC_FromDate           AS CHAR                 NO-UNDO.
DEF VAR LC_ToDate             AS CHAR                 NO-UNDO.
DEF VAR LC_Options            AS INT                  NO-UNDO.
DEF VAR LC_FOR                AS INT                  NO-UNDO.
DEF VAR LC_PRD                AS INT                  NO-UNDO.
DEF VAR MyTitle               AS CHAR                 NO-UNDO.
DEF VAR MyTitle2              AS CHAR                 NO-UNDO.
DEF VAR LC_RETURN             AS CHAR                 NO-UNDO. 
DEF VAR LH_WORK               AS WIDGET-HANDLE        NO-UNDO.
DEF VAR LL_ValidPIN           AS LOG                  NO-UNDO.
DEF VAR LL_InsurCo            AS LOG                  NO-UNDO.
DEF VAR LC_StatusBeg          AS CHAR                 NO-UNDO.
DEF VAR LC_StatusEnd          AS CHAR                 NO-UNDO.
DEF VAR IsCreated             AS LOG                  NO-UNDO.
DEF VAR TOT-COM               AS DEC                  NO-UNDO.  
    
DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Ag-Code beg_Date end_Date Btn_Print ~
Btn_Cancel PROG-BAR 
&Scoped-Define DISPLAYED-OBJECTS Ag-Code beg_Date end_Date PROG-BAR 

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

DEFINE VARIABLE Ag-Code AS CHARACTER FORMAT "X(8)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1.05 NO-UNDO.

DEFINE VARIABLE beg_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE VARIABLE end_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE PROG-BAR AS CHARACTER FORMAT "X(256)":U INITIAL ">" 
      VIEW-AS TEXT 
     SIZE 99.6 BY .86
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 84.4 BY 2.29.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.4 BY 1.91.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Ag-Code AT ROW 1.76 COL 9.4 COLON-ALIGNED
     beg_Date AT ROW 4.05 COL 9.4 COLON-ALIGNED AUTO-RETURN 
     end_Date AT ROW 4.05 COL 33.8 COLON-ALIGNED AUTO-RETURN 
     Btn_Print AT ROW 3.33 COL 87.6 HELP
          "Generate Report"
     Btn_Cancel AT ROW 4.62 COL 87.6
     LC_Agent AT ROW 1.76 COL 29.6 NO-LABEL
     PROG-BAR AT ROW 5.95 COL 2.2 NO-LABEL
     RECT-3 AT ROW 3.43 COL 2
     RECT-4 AT ROW 1.29 COL 2
     SPACE(0.99) SKIP(3.84)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Agents Subscriptions"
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

/* SETTINGS FOR FILL-IN LC_Agent IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR FILL-IN PROG-BAR IN FRAME Main-Dlg
   ALIGN-L                                                              */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Agents Subscriptions */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Agents Subscriptions */
DO:
    
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Agents Subscriptions */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Ag-Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Ag-Code Main-Dlg
ON HELP OF Ag-Code IN FRAME Main-Dlg /* Agent */
DO:
  
  &SCOPED-DEFINE DESC-FIELD2        lc_Agent
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  RUN help\Agents.w(True, INPUT-OUTPUT LC_RETURN).
  
  
  IF  "{&DESC-FIELD2}" <> "" and LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&Desc-Field2}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
      
  END.
  APPLY "ENTRY" TO SELF.
 &UNDEFINE DESC-FIELD2
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Ag-Code Main-Dlg
ON LEAVE OF Ag-Code IN FRAME Main-Dlg /* Agent */
DO:
   assign {&self-name}.
        
   if {&self-name} <> "" then do:
      FIND AGENTS WHERE AGENTS.Agt_Code = {&self-name} NO-LOCK NO-ERROR.
      IF NOT AVAILABLE AGENTS THEN DO:            
         apply "help" to self.
         return no-apply.                  
      END.   
      ELSE DO: 
          FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PERSONS THEN DO:            
             apply "help" to self.
             return no-apply.                  
          END.   
          ELSE DO: 
             assign lc_Work = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
                    lc_Agent:screen-value = lc_work
                    lc_Agent = lc_work
                    {&self-name}:SCREEN-VALUE = CAPS({&self-name}).
          END. 
      END.
        
   END.
   ELSE DO: 
      Assign lc_Agent:screen-value = "All".
   END.
  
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
   ASSIGN PROG-BAR:SCREEN-VALUE = "Generating Report...".
   
   RUN Generate.
   ASSIGN Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint..."
          PROG-BAR:SCREEN-VALUE = "Done".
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
   
   ASSIGN end_Date = today
          Beg_Date = today - 31.
 
   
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create-DocDet Main-Dlg 
PROCEDURE Create-DocDet :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER  IsCreated  AS LOG NO-UNDO.
DEF VAR I AS INT NO-UNDO.
DEF BUFFER DOCBUFF FOR DOCDET.

DELETE FROM DOCDET WHERE DOCDET.DOCTYPE BEGINS "MYSUBF|" + GC_STATION + "|".

DO WITH FRAME MAIN-DLG:
        
   FOR EACH SUBFYL WHERE SUBFYL.SUB_TYPE <> "7" AND SUBFYL.SUB_TYPE <> "8" AND SUBFYL.ISSUED >= Beg_Date
                     AND SUBFYL.ISSUED <= End_Date NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo  AND (POLCOM.Agt_Code = Ag-Code OR Ag-Code = "") NO-LOCK,
       EACH CURRENCY OF SUBFYL NO-LOCK:
          
              
       IF I = 90 THEN  
           ASSIGN PROG-BAR = ">"
                  PROG-BAR:SCREEN-VALUE = PROG-BAR
                  I = 1.
       ELSE ASSIGN PROG-BAR = PROG-BAR + ">"
                  PROG-BAR:SCREEN-VALUE = PROG-BAR
                  I = I + 1. 
  
           DO TRANSACTION.
               CREATE DOCDET.
               ASSIGN DOCDET.DOCTYPE   = "MYSUBF|" + GC_STATION + "|" + POLCOM.Agt_Code + "|" + POLCOM.Agt_code
                      DOCDET.POL_SERNO = SUBFYL.Policy_No
                      DOCDET.SUB_SERNO = SUBFYL.ENDORS_NO
                      DOCDET.Det_Section = POLCOM.Agt_code
                      DOCDET.DET_TYPE  = SUBFYL.SUB_TYPE
                      DOCDET.Det_Seq   = 999
                      DOCDET.DET_FLD1  = SUBFYL.PRODUCT
                      DOCDET.DET_FLD2  = POLCOM.PolicyName
                      DOCDET.DET_FLD3  = STRING(POLCOM.Inception,"99/99/9999")
                      DOCDET.DET_FLD4  = STRING(POLCOM.EXPIRY,"99/99/9999").
      
               FIND CURRENT DOCDET NO-LOCK.
            END.
            
        
    END.
    
    FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS "MYSUBF|" + GC_STATION + "|" AND DOCDET.DET_TYPE = "6":
        FIND FIRST SUBFYL WHERE SUBFYL.PRODUCT = DOCDET.DET_FLD1 AND SUBFYL.Pol_SerNo = DOCDET.POL_SERNO 
                AND SUBFYL.SUB_TYPE = "8" NO-LOCK NO-ERROR.
        IF AVAILABLE SUBFYL THEN
            DELETE DOCDET.
        ELSE DO:
            FIND FIRST DOCBUFF WHERE DOCBUFF.DOCTYPE = DOCDET.DOCTYPE AND DOCBUFF.POL_SERNO = DOCDET.POL_SERNO AND DOCBUFF.DET_FLD1 = DOCDET.DET_FLD1
                AND DOCBUFF.DET_TYPE = "1" NO-ERROR.
            IF AVAILABLE DOCBUFF THEN
                DELETE DOCBUFF.
            ELSE DO:
                FIND FIRST DOCBUFF WHERE DOCBUFF.DOCTYPE = DOCDET.DOCTYPE AND DOCBUFF.POL_SERNO = DOCDET.POL_SERNO AND DOCBUFF.DET_FLD1 = DOCDET.DET_FLD1
                    AND DOCBUFF.DET_TYPE = "0" NO-ERROR.
                IF AVAILABLE DOCBUFF THEN do:
                    DELETE DOCBUFF.
                end.
            END.
            DELETE DOCDET.
        END.
    END.
    ASSIGN IsCreated = True.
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
  DISPLAY Ag-Code beg_Date end_Date PROG-BAR 
      WITH FRAME Main-Dlg.
  ENABLE Ag-Code beg_Date end_Date Btn_Print Btn_Cancel PROG-BAR 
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
DEF VAR FixFilter       AS CHAR NO-UNDO.

ASSIGN REC_NBR = 0
       INS_TYPE = "".

DO WITH FRAME MAIN-DLG:
  /* Set the report parameters: */
  
   RUN FlipDateForm(beg_Date, OUTPUT NewBegDate).
   RUN FlipDateForm(end_Date, OUTPUT NewEndDate).
   
   ASSIGN PROG-BAR:SCREEN-VALUE = "Searching...".

   RUN CREATE-DOCDET(OUTPUT IsCreated).
   ASSIGN
        LC_RepLib = {&REP_LIB}
        LC_RepName = {&REP_NAME}
        LC_Title = {&Rep_Desc}
        LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
        LI_Copies = 0. /* Set to 0 to enable the user to choose */
        
   IF Ag-Code = "" THEN
        ASSIGN MyTitle = "Issuing Bordereau From : " + STRING(Beg_Date,"99/99/9999") + " To " + STRING(End_Date,"99/99/9999")
               MyTitle2 = "".
   ELSE ASSIGN MyTitle = "Issuing Bordereau For " + LC_Agent
               MyTitle2 = "From : " + STRING(Beg_Date,"99/99/9999") + " To " + STRING(End_Date,"99/99/9999").
        
   
   ASSIGN LC_OtherParameters = 'myTitle = ' + myTitle + chr(10) + 'myTitle2 = ' + myTitle2. /*'myTitle = ' + myTitle + chr(10) + "Date1 = " + ScrD1 + CHR(10) + "Date2 = " + ScrD2.  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */ */
        
     
 
 /* Get the Report Filter *********************************************************************/
 
    ASSIGN LC_FILTER = 'DOCDET.DOCTYPE BEGINS "MYSUBF|' + GC_STATION + '|"'.
                
 /* Open the report with the corresponding parameters.. ***************************************/
   
  
             
   /* Call the report engine routine: */
  
   run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
  
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate-mail Main-Dlg 
PROCEDURE Generate-mail :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER  AgCode  AS  CHAR NO-UNDO.
DEF VAR TheMailmessage       AS  CHAR NO-UNDO.
DEF VAR AgName               AS  CHAR NO-UNDO.
DEF VAR ASUCCESS             AS  LOG  NO-UNDO.

DO WITH FRAME MAIN-DLG:
  ASSIGN PROG-BAR:SCREEN-VALUE = "Processing Query... Pls. Wait!".  
  FOR EACH AGENTS WHERE AGENTS.Agt_Code = AgCode OR AgCode = "" NO-LOCK:
    IF AVAILABLE AGENTS THEN DO:
        FIND FIRST PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
        IF AVAILABLE PERSONS THEN DO:
            ASSIGN AgName = PERSONS.Per_Title + " " + PERSONS.FirstName 
                            + " " + PERSONS.Father + " " + PERSONS.Family.
            /*IF PERSONS.Email <> "" THEN DO:*/
            
                RUN PROCESS-MESSAGE(INPUT AgName, OUTPUT TheMailmessage).
                RUN PROCESS-ATTACH(INPUT AGENTS.Agt_Code, OUTPUT ASUCCESS).
                   
                IF ASUCCESS THEN DO:
                    IF AgCode = "" THEN DO:
                        MESSAGE "Do you want to notify Agent : " + AGENTS.Agt_Code SKIP(1)
                        AgName VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL UPDATE vANSWER AS LOG.
                        CASE vANSWER:
                            WHEN TRUE THEN DO:
                                RUN Email-Session(Input TheMailmessage). 
                                ASSIGN PROG-BAR:SCREEN-VALUE = "Processing Query... Pls. Wait!".  
                            END.
                            WHEN FALSE THEN . 
                            
                            OTHERWISE RETURN.    
                        END CASE.      
                    END.
                    ELSE DO:
                        RUN Email-Session(Input TheMailmessage).
                        ASSIGN PROG-BAR:SCREEN-VALUE = "Done".         
                    END.
                END.
                ELSE IF AgCode <> "" THEN 
                    MESSAGE "Agent has no subscriptions during the specified period" 
                             VIEW-AS ALERT-BOX INFORMATION.
               

              /*END.
              ELSE IF AgCode <> "" THEN DO:
                    MESSAGE "Agent has no email Address!" SKIP(1)
                            "Would you like to print his Subscriptions?"
                             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO UPDATE vYesNo AS LOG. 
                    
                    CASE vYesNo:
                        WHEN TRUE THEN RUN Generate.
                        OTHERWISE RETURN.
                    END CASE.
              END. */
            ASSIGN PROG-BAR:SCREEN-VALUE = "Done".
        END.
    END.
  END. 
END.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process-Attach Main-Dlg 
PROCEDURE Process-Attach :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER  AgentCode AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER ATT-OK    AS LOG  NO-UNDO.
DEF VAR ComAmount              AS DEC  NO-UNDO.
DEF VAR PolProd                AS CHAR NO-UNDO.

OUTPUT TO VALUE ({&SUBS_FILE}).

DEFINE FRAME REP-HEADER
    "POLICY NO."       
    "POLICY HOLDER                     "         AT 20  
    "INCEPTION        "             
    "EXPIRY                 " 
    "  C/Y        "               
    "TOTAL PREMIUM             "         
    "COMMISSION" SKIP(1)
    "------------------------------------------------------------"
    "------------------------------------------------------------"
    "------------------------------------------------------------"
  WITH WIDTH 150 USE-UNDERLINE.
  
  
DEFINE FRAME ATTACH-FRAME
    PolProd                  NO-LABEL   FORMAT "X(15)"
    POLCOM.PolicyName        NO-LABEL   FORMAT "X(20)" 
    SUBFYL.Inception         NO-LABEL
    SUBFYL.Expiry            NO-LABEL
    CURRENCY.Cur_Short       NO-LABEL
    POLCOM.Total_Premium     NO-LABEL   
    ComAmount                NO-LABEL
  WITH WIDTH 150.
      
VIEW FRAME REP-HEADER.
          
FOR EACH POLCOM WHERE POLCOM.Agt_Code = AgentCode NO-LOCK,
    EACH SUBFYL WHERE SUBFYL.PRODUCT = POLCOM.PRODUCT AND SUBFYL.POLICY_NO = POLCOM.POLICY_NO
                      AND SUBFYL.ENDORS_NO = POLCOM.ENDORS_NO AND SUBFYL.SUB_TYPE = "0"
                      AND SUBFYL.Inception >= beg_Date AND SUBFYL.Inception <= end_Date NO-LOCK,
    EACH CURRENCY OF SUBFYL NO-LOCK:
    
   
   ASSIGN ComAmount = POLCOM.Net_Premium * SUBFYL.Com_Rate / 100
          PolProd   = SUBFYL.PRODUCT + "/" + STRING(SUBFYL.Policy_No,">>>>>>>>9").
          
                      
   DISPLAY PolProd                   NO-LABEL FORMAT "X(15)"
           POLCOM.PolicyName         NO-LABEL FORMAT "X(30)" 
           SUBFYL.Inception          NO-LABEL 
           SUBFYL.Expiry             NO-LABEL
           CURRENCY.Cur_Short        NO-LABEL
           POLCOM.Total_Premium      NO-LABEL   
           ComAmount                 NO-LABEL
   WITH FRAME ATTACH-FRAME.
    
    IF AVAILABLE SUBFYL THEN
        ASSIGN ATT-OK = TRUE.
    ELSE ASSIGN ATT-OK = FALSE.
    
END.

OUTPUT CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process-Message Main-Dlg 
PROCEDURE Process-Message :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------------------------*/
DEF INPUT PARAMETER  Ag-Name  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER OMESSAGE AS CHAR NO-UNDO.
DEF VAR LIGN-MESS             AS    CHAR    NO-UNDO.


ASSIGN  LIGN-MESS = "XX"
        OMESSAGE = "".

INPUT STREAM R-STREAM FROM VALUE ({&MESS_FILE}).

REPEAT WHILE LIGN-MESS <>"":
    IMPORT STREAM R-STREAM DELIMITER ":" LIGN-MESS.
    LIGN-MESS = REPLACE (LIGN-MESS, "%Name|",Ag-Name).
    OMESSAGE = OMESSAGE + LIGN-MESS + chr(10).
END.

INPUT STREAM R-STREAM CLOSE.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN Ag-Code
           beg_Date
           end_Date.
       
    IF Ag-Code = ? THEN DO:
        MESSAGE "Invalid Agent!" SKIP(1)
                "Pls. Correct and Retry..." VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END. 
    
    if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
      message "Pls. Enter a valid Date" view-as alert-box error.
      RETURN "ERROR".
    end.
   
    if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
      message "Pls. Enter a valid Date" view-as alert-box error.
      RETURN "ERROR".
    end.
    
  
    ASSIGN Ag-Code
           beg_Date
           end_Date.
           
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


