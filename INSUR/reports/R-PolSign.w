&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

{incl\sysvar.i}
{incl\process.i}
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF
{incl\GetProg.i}

/* ***************************  Definitions  ************************** */

DEF INPUT PARAMETER PC_AgtCode      AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_Agent        AS CHAR NO-UNDO.
DEF INPUT PARAMETER LD_FromDate     AS DATE NO-UNDO.
DEF INPUT PARAMETER LD_ToDate       AS DATE NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LC_FIELD1       AS CHAR NO-UNDO.
DEF VAR LC_FIELD2       AS CHAR NO-UNDO.
DEF VAR LC_FIELD3       AS CHAR NO-UNDO.
DEF VAR LC_FIELD4       AS CHAR NO-UNDO.
DEF VAR LC_FIELD5       AS CHAR NO-UNDO.
DEF VAR LC_FIELD6       AS CHAR NO-UNDO.
DEF VAR LC_FIELD7       AS CHAR NO-UNDO.
DEF VAR LC_FIELD8       AS CHAR NO-UNDO.
DEF VAR LI_Stno         AS INT  NO-UNDO.
DEF VAR LC_Program      AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_AllAgents    AS LOG  NO-UNDO.
DEF VAR LL_PolSigned    AS LOG  NO-UNDO.
DEF VAR LL_GrpAgt       AS LOG  NO-UNDO.
DEF VAR LI_Seq          AS INT  NO-UNDO.
DEF VAR LL_VIEWED       AS LOG  NO-UNDO.
DEF VAR LI_WORK         AS INT  NO-UNDO.

DEFINE BUFFER b-DocDet FOR DocDet.
ASSIGN LI_Stno = INTEGER(GC_Station).

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS T_AllAgents T_PolSigned T_GrpAgt B_Print ~
FromDate ToDate B_Cancel LC_AgtCode RECT-93 RECT-94 
&Scoped-Define DISPLAYED-OBJECTS T_AllAgents T_PolSigned T_GrpAgt FromDate ~
ToDate LC_AgtCode LC_Agent REP-MSG1 REP-MSG2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel 
     LABEL "Cancel" 
     SIZE 12.6 BY 1.14.

DEFINE BUTTON B_Print 
     LABEL "Print" 
     SIZE 12.6 BY 1.14.

DEFINE VARIABLE FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(100)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.4 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(4)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 10.8 BY 1
     FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 66.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 66.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-93
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 6.24.

DEFINE RECTANGLE RECT-94
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77.4 BY 6.24.

DEFINE VARIABLE T_AllAgents AS LOGICAL INITIAL no 
     LABEL "All Agents" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.8 BY .67
     FONT 4 NO-UNDO.

DEFINE VARIABLE T_GrpAgt AS LOGICAL INITIAL no 
     LABEL "Include Group Agent" 
     VIEW-AS TOGGLE-BOX
     SIZE 24.8 BY .71
     FONT 4 NO-UNDO.

DEFINE VARIABLE T_PolSigned AS LOGICAL INITIAL no 
     LABEL "Policy Signed" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.4 BY .71 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T_AllAgents AT ROW 2.05 COL 5.2
     T_PolSigned AT ROW 2.05 COL 52.4
     T_GrpAgt AT ROW 3.1 COL 52.4
     B_Print AT ROW 3.29 COL 84.2
     FromDate AT ROW 4.33 COL 11.6 COLON-ALIGNED
     ToDate AT ROW 4.33 COL 38.8 COLON-ALIGNED
     B_Cancel AT ROW 5.62 COL 84.2
     LC_AgtCode AT ROW 6.19 COL 11.4 COLON-ALIGNED
     LC_Agent AT ROW 6.19 COL 22.8 COLON-ALIGNED NO-LABEL
     REP-MSG1 AT ROW 8.14 COL 11.2 COLON-ALIGNED
     REP-MSG2 AT ROW 9.57 COL 11.2 COLON-ALIGNED
     RECT-93 AT ROW 1.62 COL 81.2
     RECT-94 AT ROW 1.62 COL 2.2
     "Choice" VIEW-AS TEXT
          SIZE 7.2 BY .62 AT ROW 1.38 COL 82.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 100.8 BY 10.48.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Policy Signed"
         HEIGHT             = 10.48
         WIDTH              = 100.8
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
         SHOW-IN-TASKBAR    = no
         MAX-BUTTON         = no
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* SETTINGS FOR FILL-IN LC_Agent IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Policy Signed */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Policy Signed */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel C-Win
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
    IF SELF:LABEL = "Stop" THEN DO:
        IF NOT LL_Started THEN RETURN.
        ASSIGN LL_Work = NO.
        MESSAGE "Report is being Generated" SKIP(1)
                "You wish to Stop Printing?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        UPDATE LL_Work.
        IF LL_WORK THEN DO:
            ASSIGN LL_Stopped = YES.
            RETURN NO-APPLY.
        END.
    END.
    ELSE  
        APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print C-Win
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
    ASSIGN REP-MSG1 = "Generating Report...".
    DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
    ASSIGN B_Cancel:LABEL = "Stop"
           LL_Stopped     = NO.
    DISABLE B_Print T_AllAgents T_PolSigned T_GrpAgt LC_AgtCode ToDate FromDate WITH FRAME MAIN-FRAME.
    IF LL_AllAgents THEN
        RUN GenerateAll.
    ELSE
        RUN Generate.
    ENABLE B_Print T_AllAgents T_PolSigned T_GrpAgt LC_AgtCode ToDate FromDate WITH FRAME MAIN-FRAME.
    RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FromDate C-Win
ON LEAVE OF FromDate IN FRAME MAIN-FRAME /* From */
DO:
    ASSIGN {&SELF-NAME}.
    IF TRIM(FromDate:SCREEN-VALUE) = "/  /"  OR FromDate > TODAY OR FromDate < TODAY - 3600 THEN DO:
        MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_AgtCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgtCode C-Win
ON HELP OF LC_AgtCode IN FRAME MAIN-FRAME /* Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_Agent
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\Agents.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgtCode C-Win
ON LEAVE OF LC_AgtCode IN FRAME MAIN-FRAME /* Agent */
DO:
    ASSIGN LC_AgtCode = CAPS({&SELF-NAME}).
    IF LC_AgtCode = "" THEN RETURN.
    RUN lib\GetAName.p (LC_AgtCode, no, OUTPUT LC_Agent).
    DISPLAY LC_Agent LC_AgtCode
       WITH FRAME MAIN-FRAME.
    IF RETURN-VALUE <> "" THEN DO:
       APPLY "HELP" TO SELF.
       RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgtCode C-Win
ON RETURN OF LC_AgtCode IN FRAME MAIN-FRAME /* Agent */
DO:
    ASSIGN {&SELF-NAME}.
    IF LC_AgtCode = "" THEN RETURN.
    RUN lib\GetAName.p (LC_AgtCode, no, OUTPUT LC_Agent).
    DISPLAY LC_Agent
       WITH FRAME MAIN-FRAME.
    IF RETURN-VALUE <> "" THEN DO:
       APPLY "HELP" TO SELF.
       RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ToDate C-Win
ON LEAVE OF ToDate IN FRAME MAIN-FRAME /* To */
DO:
    ASSIGN {&SELF-NAME}.
    IF TRIM(ToDate:SCREEN-VALUE) = "/  /" OR ToDate > TODAY OR ToDate < FromDate THEN DO:
        MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T_AllAgents
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T_AllAgents C-Win
ON VALUE-CHANGED OF T_AllAgents IN FRAME MAIN-FRAME /* All Agents */
DO:
  ASSIGN LL_AllAgents = T_AllAgents:CHECKED.
  IF LL_AllAgents THEN DO:
      ASSIGN LC_AgtCode           = ""
             LC_Agent             = ""
             LC_AgtCode:SENSITIVE = NO.
      DISPLAY LC_AgtCode LC_Agent WITH FRAME MAIN-FRAME.
  END.
  ELSE 
      ASSIGN LC_AgtCode:SENSITIVE = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T_GrpAgt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T_GrpAgt C-Win
ON VALUE-CHANGED OF T_GrpAgt IN FRAME MAIN-FRAME /* Include Group Agent */
DO:
  ASSIGN LL_GrpAgt = T_GrpAgt:CHECKED.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T_PolSigned
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T_PolSigned C-Win
ON VALUE-CHANGED OF T_PolSigned IN FRAME MAIN-FRAME /* Policy Signed */
DO:
  ASSIGN LL_PolSigned = T_PolSigned:CHECKED.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

ON CLOSE OF THIS-PROCEDURE DO:
   RETURN NO-APPLY.
END.
/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
    ASSIGN LC_AgtCode              = PC_AgtCode
           LC_Agent                = PC_Agent
           LC_AgtCode:SCREEN-VALUE = PC_AgtCode
           LC_Agent:SCREEN-VALUE   = PC_Agent
           FromDate:SCREEN-VALUE   = STRING(LD_FromDate)
           ToDate:SCREEN-VALUE     = STRING(LD_ToDate)
           FromDate                = LD_FromDate
           ToDate                  = LD_ToDate.
    DISPLAY LC_AgtCode LC_Agent FromDate ToDate WITH FRAME MAIN-FRAME.
    RUN enable_UI.
    WAIT-FOR CHOOSE OF B_Cancel.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDocDet C-Win 
PROCEDURE CleanDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH DOCDET WHERE DOCDET.DocType    = "PS" 
                  AND DOCDET.Pol_SerNo  = LI_Stno NO-LOCK:
    FIND B-DOCDET WHERE RECID(B-DOCDET) = RECID(DOCDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF AVAILABLE B-DOCDET THEN DELETE B-DOCDET.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDet C-Win 
PROCEDURE CreateDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_DocType  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Section  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_Subserno AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_DetType  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_SeqNo    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Field1   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field2   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field3   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field4   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field5   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field6   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field7   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field8   AS CHAR NO-UNDO.

CREATE DOCDET.
ASSIGN DOCDET.DocType     = PC_DocType
       DOCDET.Pol_SerNo   = LI_Stno
       DOCDET.Sub_SerNo   = PI_Subserno  
       DOCDET.Det_Section = PC_Section
       DOCDET.Det_Seq     = PI_SeqNo
       DOCDET.Det_Type    = PC_DetType
       DOCDET.Det_Fld1    = PC_Field1
       DOCDET.Det_Fld2    = PC_Field2
       DOCDET.Det_Fld3    = PC_Field3
       DOCDET.Det_Fld4    = PC_Field4
       DOCDET.Det_Fld5    = PC_Field5
       DOCDET.Det_Fld6    = PC_Field6
       DOCDET.Det_Fld7    = PC_Field7
       DOCDET.Det_Fld8    = PC_Field8.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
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
  DISPLAY T_AllAgents T_PolSigned T_GrpAgt FromDate ToDate LC_AgtCode LC_Agent 
          REP-MSG1 REP-MSG2 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  ENABLE T_AllAgents T_PolSigned T_GrpAgt B_Print FromDate ToDate B_Cancel 
         LC_AgtCode RECT-93 RECT-94 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate C-Win 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_CurDesc  AS CHAR NO-UNDO.
DEF VAR LC_Policy   AS CHAR NO-UNDO.
DEF VAR m_Name      AS CHAR NO-UNDO.
DEF VAR m_AgtList   AS CHAR NO-UNDO.
DEF VAR m_AgtShare  AS CHAR NO-UNDO.
DEF VAR m_Group     AS CHAR NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.

&SCOPED-DEFINE REP_NAME     "RPolSign"

RUN CleanDocDet.
ASSIGN m_AgtList  = ""
       m_AgtShare = ""
       LI_Seq     = 0
       LL_Started = YES
       m_Name     = LC_Agent + " [" + LC_AgtCode + "]".

IF LL_GrpAgt THEN
    FOR EACH AGTGRP WHERE AGTGRP.MbrAgent = LC_AgtCode NO-LOCK:
        ASSIGN m_AgtList  = m_AgtList  + AGTGRP.Agt_code + ","
               m_AgtShare = m_AgtShare + STRING(AGTGRP.AgtShare / 100) + ",".
    END.

ASSIGN m_AgtList  = LC_AgtCode + "," + m_AgtList
       m_AgtShare = "1," + m_AgtShare.
MAIN-LOOP:
DO i = 1 TO NUM-ENTRIES(m_AgtList) - 1: 
    FOR EACH POLCOM WHERE POLCOM.Agt_Code     =  ENTRY(i, m_AgtList)
                      AND POLCOM.Rec_Type     = "1"
                      AND POLCOM.PolicySigned = LL_PolSigned 
                      AND POLCOM.Inception >= FromDate AND POLCOM.Inception <= ToDate NO-LOCK:

        /* TEMPLATE CODE ***********************/
        PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE MAIN-LOOP.
        ASSIGN LC_Policy = POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) 
               REP-MSG1  = "(" + LC_Policy + ") "  
               REP-MSG2  = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
        DISPLAY REP-MSG1 REP-MSG2
           WITH FRAME MAIN-FRAME.
        /* END OF TEMPLATE CODE ****************/

        FIND FIRST CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
        IF AVAILABLE CURRENCY THEN ASSIGN LC_CurDesc = CURRENCY.Cur_Short.
        ASSIGN m_Group = "".
        FIND FIRST AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
        IF AVAILABLE AGENTS THEN 
            IF AGENTS.AgtGroup THEN m_Group = "*".
    
        ASSIGN LC_FIELD1   = STRING(POLCOM.PolicyName, "X(40)")
               LC_FIELD2   = m_Group + STRING(POLCOM.Product, "X(3)") + "/" + STRING(POLCOM.Policy_No, ">>>>>>>9")
               LC_FIELD3   = STRING(LC_CurDesc, "X(4)")   
               LC_FIELD4   = STRING(POLCOM.Total_Premium * DEC(ENTRY(i, m_AgtShare)), "->>>,>>>,>>9.99")
               LC_FIELD5   = m_Name  
               LC_FIELD6   = STRING(POLCOM.Inception, "99/99/9999")
               LC_FIELD7   = STRING(POLCOM.Expiry, "99/99/9999")
               LC_FIELD8   = STRING(Fromdate, "99/99/9999") + "|" + STRING(Todate, "99/99/9999")
               LI_Seq      = LI_Seq + 1.
    
        RUN CreateDocDet("PS", LC_AgtCode, 0, "DET", LI_Seq, LC_FIELD1, 
                         LC_FIELD2, LC_FIELD3, LC_FIELD4, LC_FIELD5, LC_FIELD6, LC_FIELD7, LC_FIELD8). 
    END.
END.

OUTPUT TO "c:\ims\R-PolSign.txt".
FOR EACH DOCDET WHERE DOCDET.DocType     = "PS"
                  AND DOCDET.Pol_SerNo   = LI_Stno NO-LOCK:
    EXPORT DOCDET.
END.
OUTPUT CLOSE.

ASSIGN B_Cancel:LABEL = "Close"
       LC_Program     = GetProgram("insur\reports\reports0.prl", GL_Develop)
       LC_RepName     = {&Rep_NAME}
       LC_Filter      = "DOCDET.DocType = " + '"PS"' + 
                        " AND DOCDET.Pol_SerNo = " + TRIM(STRING(LI_Stno,">>9")).

IF NOT LL_Stopped THEN DO:
    IF GL_Develop OR GC_UserID = "Nabil" THEN 
        MESSAGE "Printing From:" SKIP(1)
                " - Library:" LC_Program SKIP
                " - Report:"  LC_RepName SKIP
                " - Filter:"  LC_Filter.                 
    
    IF GL_NetWork THEN  
        RUN util\R-Print.w (LC_Program,    /* Library Name */
                           LC_RepName,       /* Report Name */
                           "Policy Signed Report...",
                           "O",           /* Override Filter */
                           LC_Filter,     /* Filter */
                           "",            /* Parameters */
                           0).            /* #Copies */
END.
ASSIGN LL_Started = NO
       REP-MSG1   = (IF LL_Stopped 
                     THEN "Printing was Stopped by User."
                     ELSE "Printing Normally Terminated.")
                              
       REP-MSG2:VISIBLE = NO.
DISPLAY REP-MSG1
   WITH FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateAll C-Win 
PROCEDURE GenerateAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_CurDesc  AS CHAR NO-UNDO.
DEF VAR LC_Name     AS CHAR NO-UNDO.
DEF VAR LC_Policy   AS CHAR NO-UNDO.
DEF VAR m_AgtCode   AS CHAR NO-UNDO.
DEF VAR m_Name      AS CHAR NO-UNDO.

&SCOPED-DEFINE REP_NAME     "RPolSign"

RUN CleanDocDet.
ASSIGN LI_Seq  = 0
    LL_Started = YES.

MAIN-LOOP:
FOR EACH POLCOM WHERE POLCOM.Rec_Type     = "1"
                  AND POLCOM.PolicySigned = LL_PolSigned 
                  AND POLCOM.Inception >= FromDate 
                  AND POLCOM.Inception <= ToDate NO-LOCK USE-INDEX Agent:


    /* TEMPLATE CODE ***********************/
    PROCESS EVENTS.
    IF LL_Stopped THEN LEAVE MAIN-LOOP.
    ASSIGN LC_Policy = POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) 

           REP-MSG1  = "(" + LC_Policy + ") "  
           REP-MSG2  = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG1 REP-MSG2
       WITH FRAME MAIN-FRAME.
    /* END OF TEMPLATE CODE ****************/

    FIND FIRST AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
    IF AVAILABLE AGENTS THEN 
        IF AGENTS.AgtGroup THEN NEXT.

    FIND FIRST CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF AVAILABLE CURRENCY THEN ASSIGN LC_CurDesc = CURRENCY.Cur_Short.

    IF m_AgtCode <> POLCOM.Agt_Code THEN DO:
        RUN lib\GetAName.p (POLCOM.Agt_Code, NO, OUTPUT LC_Name).
        ASSIGN m_Name = TRIM(LC_Name) + " [" + POLCOM.Agt_Code + "]".
        IF LL_GrpAgt THEN RUN GenerateGroup (POLCOM.Agt_Code, m_Name).
    END.
  
    ASSIGN LC_FIELD1   = STRING(POLCOM.PolicyName, "X(40)")
           LC_FIELD2   = STRING(POLCOM.Product, "X(3)") + "/" + STRING(POLCOM.Policy_No, ">>>>>>>9")
           LC_FIELD3   = STRING(LC_CurDesc, "X(4)")   
           LC_FIELD4   = STRING(POLCOM.Total_Premium, "->>>,>>>,>>9.99")
           LC_FIELD5   = m_Name  
           LC_FIELD6   = STRING(POLCOM.Inception, "99/99/9999")
           LC_FIELD7   = STRING(POLCOM.Expiry, "99/99/9999")   
           LC_FIELD8   = STRING(Fromdate, "99/99/9999") + "|" + STRING(Todate, "99/99/9999")
           LI_Seq      = LI_Seq + 1.

    RUN CreateDocDet("PS", POLCOM.Agt_Code, 0, "DET", LI_Seq, LC_FIELD1, 
                     LC_FIELD2, LC_FIELD3, LC_FIELD4, LC_FIELD5, LC_FIELD6, LC_FIELD7, LC_FIELD8). 
    ASSIGN m_AgtCode = POLCOM.Agt_Code.
END.

OUTPUT TO "c:\ims\R-PolSign.txt".
FOR EACH DOCDET WHERE DOCDET.DocType     = "PS"
                  AND DOCDET.Pol_SerNo   = LI_Stno NO-LOCK:
    EXPORT DOCDET.
END.
OUTPUT CLOSE.

DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
ASSIGN B_Cancel:LABEL = "Close"
       LC_Program     = GetProgram("insur\reports\reports0.prl", GL_Develop)
       LC_RepName     = {&Rep_NAME}
       LC_Filter      = "DOCDET.DocType = " + '"PS"' + 
                        " AND DOCDET.Pol_SerNo = " + TRIM(STRING(LI_Stno,">>9")).

IF NOT LL_Stopped THEN DO:
    IF GL_Develop OR GC_UserID = "Nabil" THEN 
        MESSAGE "Printing From:" SKIP(1)
                " - Library:" LC_Program SKIP
                " - Report:"  LC_RepName SKIP
                " - Filter:"  LC_Filter.                 
    
    IF GL_NetWork THEN  
        RUN util\R-Print.w (LC_Program,    /* Library Name */
                           LC_RepName,       /* Report Name */
                           "Policy Signed Report...",
                           "O",           /* Override Filter */
                           LC_Filter,     /* Filter */
                           "",            /* Parameters */
                           0).            /* #Copies */
END.
ASSIGN LL_Started = NO
       REP-MSG1   = (IF LL_Stopped 
                     THEN "Printing was Stopped by User."
                     ELSE "Printing Normally Terminated.")
                              
       REP-MSG2:VISIBLE = NO.
DISPLAY REP-MSG1
   WITH FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateGroup C-Win 
PROCEDURE GenerateGroup :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM AgtCode AS CHAR NO-UNDO.
DEF INPUT PARAM AgtName AS CHAR NO-UNDO.
DEF VAR LC_CurDesc      AS CHAR NO-UNDO.
DEF VAR m_AgtList       AS CHAR NO-UNDO.
DEF VAR m_AgtShare      AS CHAR NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEFINE BUFFER b-POLCOM FOR POLCOM.


FOR EACH AGTGRP WHERE AGTGRP.MbrAgent = AgtCode NO-LOCK:
    ASSIGN m_AgtList  = m_AgtList  + AGTGRP.Agt_code + ","
           m_AgtShare = m_AgtShare + STRING(AGTGRP.AgtShare / 100) + ",".
END.
DO i = 1 TO NUM-ENTRIES(m_AgtList) - 1:
    FOR EACH b-POLCOM WHERE b-POLCOM.Agt_Code     = ENTRY(i, m_AgtList) 
                        AND b-POLCOM.Rec_Type     = "1"
                        AND b-POLCOM.PolicySigned = LL_PolSigned 
                        AND b-POLCOM.Inception >= Fromdate AND b-POLCOM.Inception <= Todate NO-LOCK:
    
        FIND FIRST CURRENCY WHERE CURRENCY.Cur_Code = b-POLCOM.Cur_Code NO-LOCK NO-ERROR.
        IF AVAILABLE CURRENCY THEN ASSIGN LC_CurDesc = CURRENCY.Cur_Short.
    
        ASSIGN LC_FIELD1   = STRING(b-POLCOM.PolicyName, "X(40)")
               LC_FIELD2   = "*" + STRING(b-POLCOM.Product, "X(3)") + "/" + STRING(b-POLCOM.Policy_No, ">>>>>>>9")
               LC_FIELD3   = STRING(LC_CurDesc, "X(4)")   
               LC_FIELD4   = STRING(b-POLCOM.Total_Premium * DEC(ENTRY(i, m_AgtShare)), "->>>,>>>,>>9.99")
               LC_FIELD5   = AgtName  
               LC_FIELD6   = STRING(b-POLCOM.Inception, "99/99/9999")                             
               LC_FIELD7   = STRING(b-POLCOM.Expiry, "99/99/9999")                                
               LC_FIELD8   = STRING(Fromdate, "99/99/9999") + "|" + STRING(Todate, "99/99/9999")
               LI_Seq      = LI_Seq + 1.
    
        RUN CreateDocDet("PS", AgtCode, 0, "DET", LI_Seq, LC_FIELD1, 
                         LC_FIELD2, LC_FIELD3, LC_FIELD4, LC_FIELD5, LC_FIELD6, LC_FIELD7, LC_FIELD8). 
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

