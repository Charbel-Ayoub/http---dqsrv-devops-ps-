&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: insur\reports\R-Production.w
  Description: Product Report
       Author: B. Kassab
 XLS Password: SysAdmin
------------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF

&SCOPED-DEFINE MENU_RUN     yes






/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "Production"
&SCOPED-DEFINE REP_DESC     "Production Report"
&SCOPED-DEFINE REP_TABLE    SUBFYL
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "insur\reports\"
&SCOPED-DEFINE PROG_NAME    "R-Production.w"
&SCOPED-DEFINE REP_TEMP     "prdrep-test.XLS"

&SCOPED-DEFINE REP_NAME     "Production"
&SCOPED-DEFINE REP_DESC     "Production"
&SCOPED-DEFINE REP_TABLE    SUBFYL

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
DEF VAR LC_FLAG             AS LOG         NO-UNDO.
DEF VAR s1                  AS CHAR        NO-UNDO.
DEF VAR s2                  AS CHAR        NO-UNDO.
DEF VAR s3                  AS CHAR        NO-UNDO.
DEF VAR s4                  AS CHAR        NO-UNDO.
DEF VAR s5                  AS CHAR        NO-UNDO.
DEF VAR D1                  AS DATE        NO-UNDO.
DEF VAR D2                  AS DATE        NO-UNDO.
DEF VAR ny                  AS INT INIT 0  NO-UNDO.
DEF VAR nh                  AS INT INIT 0  NO-UNDO.
DEF VAR nq                  AS INT INIT 0  NO-UNDO.
DEF VAR nm                  AS INT INIT 0  NO-UNDO.
DEF VAR nb                  AS INT INIT 0  NO-UNDO.
DEF VAR VFILENAME           AS CHAR        NO-UNDO.
DEF VAR VPRODUCT            AS CHAR        NO-UNDO.
DEF VAR VAGENT              AS CHAR        NO-UNDO.
DEF VAR VPREMIUM            AS CHAR        NO-UNDO.
DEF VAR VTITLE              AS CHAR        NO-UNDO.

DEF VAR LI_Mois             AS INT  NO-UNDO.
DEF VAR LC_Mois             AS CHAR NO-UNDO.
DEF VAR LC_Input            AS CHAR NO-UNDO.
DEF VAR LC_Program          AS CHAR NO-UNDO.

DEF NEW SHARED TEMP-TABLE JOIN-TEMP NO-UNDO LIKE PRDREP.
DEF NEW SHARED TEMP-TABLE EXCL-TEMP NO-UNDO LIKE PRDREP.

DEF NEW SHARED TEMP-TABLE T-EXPORT NO-UNDO
    FIELD T-Date        AS  DATE
    FIELD T-Period      AS  CHAR
    FIELD T-Product     AS  CHAR
    FIELD T-ProductDesc AS  CHAR
    FIELD T-Agent       AS  CHAR
    FIELD T-AgentDesc   AS  CHAR
    FIELD T-Type        AS  CHAR
    FIELD T-Amount      AS  DEC
    FIELD T-Number      AS  DEC
    INDEX I-INDEX       IS  UNIQUE PRIMARY
          T-Period      ASCENDING
          T-Product     ASCENDING
          T-Agent       ASCENDING
          T-Type        ASCENDING
          T-Date        ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS rsPeriod CmbYear1 CmbMonth1 CmbYear2 ~
CmbMonth2 rsFOR Product rsProduct rsFOR-2 AgtCode rsAgt Tg_Introducer ~
rsCriteria rsCriteria2 TG_New TG_Cancellation TG_Renewal TG_Endorsement ~
rsCriteria3 Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS rsPeriod CmbYear1 CmbMonth1 CmbYear2 ~
CmbMonth2 TG_5 rsFOR Product rsProduct rsFOR-2 AgtCode rsAgt Tg_Introducer ~
rsCriteria rsCriteria2 TG_New TG_Cancellation TG_Renewal TG_Endorsement ~
rsCriteria3 LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Bt_Customize 
     LABEL "Customize" 
     SIZE 14 BY 1.

DEFINE BUTTON Bt_Customize2 
     LABEL "Customize" 
     SIZE 14 BY 1.

DEFINE VARIABLE CmbMonth1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMonth2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "From Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "To Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE AgtCode AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN 
     SIZE 73.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN 
     SIZE 73.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 80 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Product AS CHARACTER FORMAT "X(8)":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05 NO-UNDO.

DEFINE VARIABLE rsAgt AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Details", 1,
"Summary", 2,
"Customize", 3
     SIZE 14.6 BY 2.24
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE rsCriteria AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Total Premium", 1,
"Total Premium - Commission", 6,
"Net Premium", 2,
"Commission", 3,
"Charges", 4,
"Net Charges", 5
     SIZE 31.6 BY 5.19
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsCriteria2 AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Unpaid Subscriptions", 1,
"Paid Subscriptions", 2,
"All Subscriptions", 3
     SIZE 24.4 BY 2.52
     FGCOLOR 3  NO-UNDO.

DEFINE VARIABLE rsCriteria3 AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Production Details", 2,
"Summary", 1
     SIZE 21.6 BY 1.91
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE rsFOR AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Product", 1,
"Branch", 2,
"Account Destination", 3
     SIZE 24 BY 2.62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsFOR-2 AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Agent", 1,
"Agent Type", 2,
"Agent Area", 3
     SIZE 24 BY 2.62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsPeriod AS INTEGER INITIAL 5 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "For Last        Year(s)", 1,
"For Last        Month(s)", 2,
"For Last        Half Year(s)", 3,
"For Last        Quarter(s)", 4,
"Period", 5
     SIZE 39.2 BY 3.57
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsProduct AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Details", 1,
"Summary", 2,
"Customize", 3
     SIZE 14.4 BY 2.24
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 4.05.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40.4 BY 5.81.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 4.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 4.33.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.6 BY 5.81.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.8 BY 5.81.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.8 BY 2.48.

DEFINE VARIABLE TG_5 AS LOGICAL INITIAL no 
     LABEL "View details of the last 5" 
     VIEW-AS TOGGLE-BOX
     SIZE 44 BY .71
     FGCOLOR 5  NO-UNDO.

DEFINE VARIABLE TG_Cancellation AS LOGICAL INITIAL yes 
     LABEL "Cancellation" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.4 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE TG_Endorsement AS LOGICAL INITIAL yes 
     LABEL "Endorsement" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.2 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Tg_Introducer AS LOGICAL INITIAL no 
     LABEL "Consider Introducer as Agent" 
     VIEW-AS TOGGLE-BOX
     SIZE 31.8 BY .71
     FGCOLOR 5  NO-UNDO.

DEFINE VARIABLE TG_New AS LOGICAL INITIAL yes 
     LABEL "New" 
     VIEW-AS TOGGLE-BOX
     SIZE 25.4 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE TG_Renewal AS LOGICAL INITIAL yes 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.8 BY .81
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     rsPeriod AT ROW 1.52 COL 66.8 NO-LABEL
     CmbYear1 AT ROW 1.71 COL 15 COLON-ALIGNED
     CmbMonth1 AT ROW 1.71 COL 41 COLON-ALIGNED
     CmbYear2 AT ROW 2.91 COL 15 COLON-ALIGNED
     CmbMonth2 AT ROW 2.91 COL 41 COLON-ALIGNED
     TG_5 AT ROW 4.14 COL 17
     rsFOR AT ROW 5.67 COL 5 NO-LABEL
     Product AT ROW 5.67 COL 28.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Product AT ROW 5.67 COL 45.8 NO-LABEL
     rsProduct AT ROW 6.86 COL 45.8 NO-LABEL
     Bt_Customize AT ROW 8.1 COL 105.2
     rsFOR-2 AT ROW 9.62 COL 5 NO-LABEL
     AgtCode AT ROW 9.62 COL 28.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_AgtCode AT ROW 9.62 COL 45.8 NO-LABEL
     rsAgt AT ROW 10.71 COL 45.8 NO-LABEL
     Bt_Customize2 AT ROW 12.1 COL 105.2
     Tg_Introducer AT ROW 12.38 COL 8.4
     rsCriteria AT ROW 13.86 COL 45.8 NO-LABEL
     rsCriteria2 AT ROW 13.86 COL 85.6 NO-LABEL
     TG_New AT ROW 14 COL 5.2
     TG_Cancellation AT ROW 14.95 COL 5.2
     TG_Renewal AT ROW 15.91 COL 5.2
     TG_Endorsement AT ROW 16.86 COL 5.2
     rsCriteria3 AT ROW 17.1 COL 85.6 NO-LABEL
     LC_Status AT ROW 19.52 COL 3 NO-LABEL
     Btn_Print AT ROW 19.52 COL 84.2 HELP
          "Generate Report"
     Btn_Cancel AT ROW 19.52 COL 105
     RECT-9 AT ROW 16.76 COL 84.2
     RECT-4 AT ROW 13.43 COL 44.2
     RECT-7 AT ROW 13.43 COL 3
     RECT-3 AT ROW 5.24 COL 3
     RECT-6 AT ROW 9.19 COL 3
     RECT-8 AT ROW 13.43 COL 84.2
     RECT-5 AT ROW 1.33 COL 3
     " Period" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 1 COL 5
     " Product" VIEW-AS TEXT
          SIZE 9 BY .62 AT ROW 4.91 COL 5
     " Producer" VIEW-AS TEXT
          SIZE 10.4 BY .62 AT ROW 8.86 COL 5
     " Production Type" VIEW-AS TEXT
          SIZE 17.2 BY .71 AT ROW 13.1 COL 5.2
     " Amount" VIEW-AS TEXT
          SIZE 9 BY .71 AT ROW 13.1 COL 45.8
     " For" VIEW-AS TEXT
          SIZE 5 BY .71 AT ROW 13.1 COL 85.6
     " Print" VIEW-AS TEXT
          SIZE 5.6 BY .62 AT ROW 16.43 COL 85.6
     SPACE(30.59) SKIP(3.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Production Reports".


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

/* SETTINGS FOR BUTTON Bt_Customize IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bt_Customize2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX TG_5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Production Reports */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Production Reports */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Production Reports */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AgtCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON ANY-KEY OF AgtCode IN FRAME Main-Dlg
DO:
   assign {&self-name}.  
  if trim(AgtCode:screen-value) <> "" then Run EnableRsAgt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON HELP OF AgtCode IN FRAME Main-Dlg
DO:
 &SCOPED-DEFINE DESC-FIELD        LC_AgtCode
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  if integer(rsfor-2:screen-value) = 1 then RUN help\Agents.w(True, INPUT-OUTPUT LC_RETURN).
  if integer(rsfor-2:screen-value) = 2 then run help\codes.w ("Agent Type",false,input-output lc_return).
  if integer(rsfor-2:screen-value) = 3 then run help\codes.w ("Agent Area",false,input-output lc_return).
    
  IF LC_RETURN <> "" THEN DO:
    IF "{&DESC-FIELD}" <> "" AND
        NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&DESC-FIELD}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
        RUN EnableRsagt.
  END.
  APPLY "ENTRY" TO SELF.
 &UNDEFINE DESC-FIELD
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON LEAVE OF AgtCode IN FRAME Main-Dlg
DO:
   assign {&self-name}.
   if trim(agtcode) <> "" then do:
      if integer(rsfor-2:screen-value) = 1 then run lib\getagent.p(agtcode,false,output lc_work).
      if integer(rsfor-2:screen-value) = 2 then run lib\getfull.p ("Agent Type",agtcode,gc_language,false,output lc_work).
      if integer(rsfor-2:screen-value) = 3 then run lib\getfull.p ("Agent Area",agtcode,gc_language,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else 
         assign lc_agtcode:screen-value = lc_work.
        run EnableRsagt.
   end.
   else do:
      assign lc_agtcode:screen-value = "All".
      run EnableRsagt.
   end.
  run EnableRsagt.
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
   {incl\DBCount.i &DB-TABLE     = "SUBFYL" 
                   &WHERE-CLAUSE = "where SUBFYL.Sub_Journal = '15' "
/*                                            and subfyl.issued >= ld_date1  
                                            and subfyl.issued <= ld_date2 
                                            and SMAMVI.SOSCover = yes" */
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


&Scoped-define SELF-NAME Bt_Customize
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt_Customize Main-Dlg
ON CHOOSE OF Bt_Customize IN FRAME Main-Dlg /* Customize */
DO:
  IF INTEGER(rsfor:SCREEN-VALUE) = 1 THEN LC_Input = "PR".
  IF INTEGER(rsfor:SCREEN-VALUE) = 2 THEN LC_Input = "BR".
  IF INTEGER(rsfor:SCREEN-VALUE) = 3 THEN LC_Input = "AC".
  LC_Program = GetProgram("insur\reports\R-JoinExcl7.w", GL_Develop).
  RUN VALUE(LC_Program) (LC_Input).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bt_Customize2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt_Customize2 Main-Dlg
ON CHOOSE OF Bt_Customize2 IN FRAME Main-Dlg /* Customize */
DO:
   RUN CreateAgentBloc.
   IF INTEGER(rsfor-2:SCREEN-VALUE) = 1 THEN LC_Input = "AG".
   IF INTEGER(rsfor-2:SCREEN-VALUE) = 2 THEN LC_Input = "AT".
   IF INTEGER(rsfor-2:SCREEN-VALUE) = 3 THEN LC_Input = "AA".    
   LC_Program = GetProgram("insur\reports\R-JoinExcl7.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_Input).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth1 Main-Dlg
ON ENTRY OF CmbMonth1 IN FRAME Main-Dlg /* Month */
DO:
Def var li_mois as integer.
Def var Lc_mois as char.
    
    if integer(CmbYear1:screen-value) = year(today) then do:
        Assign li_Mois = month(today) - 1.
        if li_mois >= 1 then LC_Mois  = "Jannuary".
        if li_mois >= 2 then LC_Mois  = lc_mois + "," + "February".
        if li_mois >= 3 then LC_Mois  = lc_mois + "," + "March".
        if li_mois >= 4 then LC_Mois  = lc_mois + "," + "April".
        if li_mois >= 5 then LC_Mois  = lc_mois + "," + "May".
        if li_mois >= 6 then LC_Mois  = lc_mois + "," + "June".
        if li_mois >= 7 then LC_Mois  = lc_mois + "," + "July".
        if li_mois >= 8 then LC_Mois  = lc_mois + "," + "August".
        if li_mois >= 9 then LC_Mois  = lc_mois + "," + "September".
        if li_mois >= 10 then LC_Mois = lc_mois + "," + "October".
        if li_mois >=11 then LC_Mois  = lc_mois + "," + "November".
        if li_mois >=12 then LC_Mois  = lc_mois + "," + "December".
    end.
    Else Lc_Mois = "Jannuary,February,March,April,May,June,July,August,September,October,November,December".    

    Assign   CmbMonth1:list-items = Lc_Mois
             CmbMonth1:screen-value = CmbMonth1:Entry (1).
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth1 Main-Dlg
ON VALUE-CHANGED OF CmbMonth1 IN FRAME Main-Dlg /* Month */
DO:
    ASSIGN {&self-name}.
    RUN PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth2 Main-Dlg
ON VALUE-CHANGED OF CmbMonth2 IN FRAME Main-Dlg /* Month */
DO:
    ASSIGN {&self-name}.        
    RUN PeriodCalculate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear1 Main-Dlg
ON VALUE-CHANGED OF CmbYear1 IN FRAME Main-Dlg /* From Year */
DO:    
    ASSIGN {&self-name}.        
    RUN PeriodCalculate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear2 Main-Dlg
ON VALUE-CHANGED OF CmbYear2 IN FRAME Main-Dlg /* To Year */
DO:
    ASSIGN {&self-name}.        
    RUN PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON ANY-KEY OF Product IN FRAME Main-Dlg
DO:

  assign {&self-name}.    
  if trim(product:screen-value) <> "" then run EnableRsProduct.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON HELP OF Product IN FRAME Main-Dlg
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Product
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  IF integer(rsfor:screen-value) = 1 then RUN help\Product.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 2 then RUN help\Br_code.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 3 then RUN help\Accdest.w(True, INPUT-OUTPUT LC_RETURN).
    
  IF  "{&DESC-FIELD}" <> "" and LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&Desc-Field}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
        RUN ENableRsProduct.
  END.
  APPLY "ENTRY" TO SELF.
 &UNDEFINE DESC-FIELD
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON LEAVE OF Product IN FRAME Main-Dlg
DO:
   assign {&self-name}.
   if trim(Product) <> "" then do:
      if integer(rsfor:screen-value) = 1 then run lib\getprod.p(Product,false,output lc_work).
      else if integer(rsfor:screen-value) = 2 then run lib\getbrnch.p(Product,false,output lc_work).
           else if integer(rsfor:screen-value) = 3 then run lib\GetAdest.p (Product,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else do: 
         assign lc_Product:screen-value = lc_work.
         run EnableRSProduct.
      end.   
   end.
   else do: 
      Assign lc_Product:screen-value = "All".
      run EnableRSProduct.  
   end.
  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsAgt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsAgt Main-Dlg
ON VALUE-CHANGED OF rsAgt IN FRAME Main-Dlg
DO:
  if  integer(rsagt:screen-value) = 3 then bt_Customize2:sensitive = yes.
  else bt_Customize2:sensitive = no.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsFOR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsFOR Main-Dlg
ON VALUE-CHANGED OF rsFOR IN FRAME Main-Dlg
DO:
     ASSIGN {&self-name}
            LC_product                  = "All"
            product                     = ""
            LC_product:screen-value     = "All"
            product:screen-value        = "".
     RUN enablersproduct.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsFOR-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsFOR-2 Main-Dlg
ON VALUE-CHANGED OF rsFOR-2 IN FRAME Main-Dlg
DO:
     ASSIGN {&self-name}
            LC_agtcode        = "All"
            agtcode           = ""
            LC_agtcode:screen-value  = "All"
            agtcode:screen-value     = "".
     RUN EnableRsAgt.            

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsPeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsPeriod Main-Dlg
ON VALUE-CHANGED OF rsPeriod IN FRAME Main-Dlg
DO:      
    if integer(rsperiod:screen-value) = 1 then nb = ny.
    else 
        if integer(rsperiod:screen-value) = 2 then nb = nh.
    else 
        if integer(rsperiod:screen-value) = 3 then nb = nq.
    else 
        if integer(rsperiod:screen-value) = 4 then nb = nm.
    else nb = 0.    

      if integer(rsperiod:screen-value) = 1 and ny >=5 then 
            Assign tg_5:Label = "View details of the last 5 Years only"
                   tg_5:sensitive = yes.
      else do:
        if integer(rsperiod:screen-value) = 2 and nh >=5 then 
              Assign tg_5:Label = "View details of the last 5 Half Years only"
                     tg_5:sensitive = yes.                    
        else do:  
            if integer(rsperiod:screen-value) = 3 and nq >=5 then 
                  Assign tg_5:Label = "View details of the last 5 Quarters only"
                         tg_5:sensitive = yes .
            else do:      
                if integer(rsperiod:screen-value) = 4 and nm >=5 then 
                      Assign tg_5:Label = "View details of the last 5 Months only"
                             tg_5:sensitive = yes.               
                else tg_5:sensitive = no.
            end.    
        end.    
     end.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsProduct Main-Dlg
ON VALUE-CHANGED OF rsProduct IN FRAME Main-Dlg
DO:
  if  integer(rsproduct:screen-value) = 3 then bt_Customize:sensitive = yes.
  else bt_Customize:sensitive = no.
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
   RUN SetProcess.      
   RUN SetFrame.    
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.
/*&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.

&ENDIF
&ENDIF
{incl\ExclProc.i}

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
/*      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0.*/
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateAgentBloc Main-Dlg 
PROCEDURE CreateAgentBloc :
/*------------------------------------------------------------------------------
  Purpose: This Procedure Create the Agent's Records in PRDREP or The Agent 
           type's Records or the Agent Area's Records
  ------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:

FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) 
                    and type = "AG" no-lock NO-ERROR.
     if not available prdrep then do:
         FOR EACH AGENTS no-lock,
             EACH PERSONS OF AGENTS NO-LOCK:               
                 CREATE PRDREP .        
                 Assign PRDREP.Station_No    = integer(GC_Station)
                        PRDREP.Type          = "AG"
                        PRDREP.Code1         = AGENTS.Agt_Code
                        PRDREP.Code2         = AGENTS.Agt_Code
                        PRDREP.Description   = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family. 
         END.
end.

if integer(rsfor-2:screen-value) = 2 then do:
    FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) 
                        and type = "AT" no-lock NO-ERROR.
       if not available prdrep then do:
            FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Type" NO-LOCK :
                RUN CREATEPRoDREP(input "AT", input CODES.CODE,input CODES.CODE , INPUT CODES.Eng_Full).
            END.
       END.
end.

if integer(rsfor-2:screen-value) = 3 then do:
     FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) 
                         and type = "AA" no-lock NO-ERROR.
       if not available prdrep then do:
            FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Area" NO-LOCK :
                RUN CREATEPRoDREP(input "AA", input CODES.CODE,input CODES.CODE ,INPUT CODES.Eng_Full).
            END.
       END.
end.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateProdRep Main-Dlg 
PROCEDURE CreateProdRep :
/*------------------------------------------------------------------------------
  Purpose: Create ProdRep
  Parameters:  <none>
  Notes: Input parameters Type, Code1, Code2, Description                           
------------------------------------------------------------------------------*/
DEF INPUT Parameter IType           AS CHAR    NO-UNDO.
DEF INPUT Parameter ICode1          AS CHAR    NO-UNDO.
DEF INPUT Parameter ICode2          AS CHAR    NO-UNDO.
DEF INPUT Parameter IDescription    AS CHAR    NO-UNDO.

CREATE PRDREP.
ASSIGN PRDREP.Station_No    = integer(GC_Station)
       PRDREP.Type          = IType
       PRDREP.Code1         = ICode1
       PRDREP.Code2         = ICode2
       PRDREP.Description   = IDescription.
RETURN "".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableRSAgt Main-Dlg 
PROCEDURE EnableRSAgt :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:

    if integer(rsfor-2:screen-value) = 1 and trim(AgtCode:screen-value) = "" then do:
     rsagt:enable ("Details").
     rsagt:enable ("Summary").
     rsagt:enable ("Customize"). 
     bt_customize2:sensitive = yes.
    end.
    
    if integer(rsfor-2:screen-value) = 1 and trim(AgtCode:screen-value) <> "" then do:
     rsagt:enable ("Details").
     rsagt:disable ("Summary").
     rsagt:disable ("Customize"). 
     bt_customize2:sensitive = no.
    end.
    
    if (integer(rsfor-2:screen-value) = 2 or integer(rsfor-2:screen-value) = 3) and trim(AgtCode:screen-value) = "" then do:
     rsagt:disable ("Details").
     rsagt:disable ("Summary").
     rsagt:enable ("Customize"). 
     bt_customize2:sensitive = yes.
    end.

    if (integer(rsfor-2:screen-value) = 2 or integer(rsfor-2:screen-value) = 3) and trim(AgtCode:screen-value) <> "" then do:
     rsagt:enable ("Details").
     rsagt:enable ("Summary").
     rsagt:disable("Customize"). 
     bt_customize2:sensitive = no.
    end.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableRSProduct Main-Dlg 
PROCEDURE EnableRSProduct :
/*------------------------------------------------------------------------------
  Purpose: Enable the Rasio Set buttons     
  ------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:

    if integer(rsfor:screen-value) = 1 and trim(product:screen-value)= "" then do:
     rsProduct:enable ("Details").
     rsProduct:enable ("Summary").
     rsProduct:enable ("Customize"). 
     bt_customize:sensitive = yes.
    end. 

    if integer(rsfor:screen-value) = 1 and trim(product:screen-value) <> "" then do:
     rsProduct:enable ("Details").
     rsProduct:disable ("Summary").
     rsProduct:disable ("Customize"). 
     bt_customize:sensitive = no.
    end.
            
    if (integer(rsfor:screen-value) = 2 or integer(rsfor:screen-value) = 3) and trim(product:screen-value) = "" then do:
     rsProduct:disable ("Details").
     rsProduct:disable ("Summary").
     rsProduct:enable ("Customize"). 
     bt_customize:sensitive = yes.
    end.        
    
    if (integer(rsfor:screen-value) = 2 or integer(rsfor:screen-value) = 3) and trim(product:screen-value) <> "" then do:
     rsProduct:enable ("Details").
     rsProduct:enable ("Summary").
     rsProduct:disable ("Customize"). 
     bt_customize:sensitive = no.
    end.
END.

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
  DISPLAY rsPeriod CmbYear1 CmbMonth1 CmbYear2 CmbMonth2 TG_5 rsFOR Product 
          rsProduct rsFOR-2 AgtCode rsAgt Tg_Introducer rsCriteria rsCriteria2 
          TG_New TG_Cancellation TG_Renewal TG_Endorsement rsCriteria3 LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE rsPeriod CmbYear1 CmbMonth1 CmbYear2 CmbMonth2 rsFOR Product rsProduct 
         rsFOR-2 AgtCode rsAgt Tg_Introducer rsCriteria rsCriteria2 TG_New 
         TG_Cancellation TG_Renewal TG_Endorsement rsCriteria3 Btn_Print 
         Btn_Cancel 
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
DEF VAR LI_NBR      AS INT  NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.

Run ValidateType.
IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
Run UpdateDate.
Run UpdateProduct.
/***** to Create the Agents in PRDREP if they are not created */
Run CreateAgentBloc.
Run UpdateAgt.
Run SetPivotTable.
if trim(VFilename) = "" then Do : 
    MESSAGE "You should specify the Order of the Pivot Table" SKIP(1)
       VIEW-AS ALERT-BOX ERROR.
    Return no-apply.
end.    
RUN LOOP.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".
/* BY BETTY --- START */

ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "PRDREPH.TXT".
       
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       VTITLE
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM") .

ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
/* Close Stream */
OUTPUT STREAM DataStream CLOSE.
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "PRDREP.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName + "," + SESSION:TEMP-DIRECTORY + VFILENAME
       cDestSheetCol = cDestSheetCol + "," + ",".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).

ASSIGN LI_Nbr = 0.

EXPORT STREAM DataStream DELIMITER ","
     "Date"
     "Period"
      VProduct
      VAgent
      "Type"
      "Amount"
      "Number".

LI_NBR = LI_NBR + 1.

MAIN-LOOP:                          /* Don't Change */

    FOR EACH T-EXPORT NO-LOCK:
        EXPORT STREAM DataStream DELIMITER ","
            T-DATE 
            T-PERIOD
            T-PRODUCT + "-" + T-PRODUCTDESC
            T-AGENT + "-" + T-AGENTDES
            T-TYPE
            T-AMOUNT
            T-NUMBER.
        LI_NBR = LI_NBR + 1.                
    END. /*for each t-export */    
    
OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(10,">>>>>>>>9"))
       cOrgXLS  = "insur\reports\PRDREP-test.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "PRDREP-test.xls"
       cXLSCaption = "IMS.2 Report Production List"
       iXLSSetupSheet = 4
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

RUN SETPROGRESSBAR(0).

/*******************************************************
DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
DEF VAR LC_RepName          AS CHAR     NO-UNDO.
DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
DEF VAR LC_Title            AS CHAR     NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
DEF VAR LI_Copies           AS INT      NO-UNDO.
DEF VAR myTitle             AS CHAR     NO-UNDO.  
DEF VAR Date1               AS CHAR     NO-UNDO.
DEF VAR Date2               AS CHAR     NO-UNDO.    

ASSIGN
     Date1  = string(month(ld_date1))  + "/" + string(day(ld_date1))  + "/" + string(year(ld_date1))
     Date2  = string(month(ld_date2)) + "/" + string(day(ld_date2)) + "/" + string(year(ld_date2))
     LC_RepLib = {&REP_LIB}
     LC_RepName = {&REP_NAME}
     LC_Title = {&Rep_Desc}
/*     LC_OtherParameters = 'Premium = ' + Road_Premium:screen-value  + chr(10)  + 'Month = ' + cmbmonth:screen-value + ' ' + cmbyear:screen-value /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */ */
     LI_Copies = 0 /* Set to 0 to enable the user to choose */
     LC_FilterType = "O"      /* O=Override   E=Entire report  S=use report filter   ?=get input from user */ 
     LC_Filter = 'SUBFYL.Sub_Journal = "11" and SUBFYL.issued >= ' + date1 + ' and subfyl.issued <= ' + date2 +  ' and SMAMVI.SOSCover = yes '.
    
    /* Call the report engine routine: */
   run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).

*****************************/

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDescription Main-Dlg 
PROCEDURE GetDescription :
/*------------------------------------------------------------------------------
  Purpose: Get the description of the Period
    Notes: INPUT P_Period as Integer, Output P_Desc
  ------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER P_Period    AS  INT  NO-UNDO.
DEF INPUT  PARAMETER P_Date      AS  DATE NO-UNDO.
DEF OUTPUT PARAMETER P_Desc      AS  CHAR NO-UNDO.

DEF VAR VEntiere     AS INT  NO-UNDO.

CASE P_Period:
    WHEN -12 THEN
        ASSIGN P_DESC = "Year " + STRING(YEAR(P_Date),"9999").
    WHEN -6 THEN    
        ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                        (IF MONTH(P_DATE) > 7 THEN "2nd" ELSE "1st") + " Half Year".
    WHEN -3 THEN    
        IF MONTH(P_DATE) > 7 THEN 
           ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                           (IF MONTH(P_DATE) > 9 THEN "4th" ELSE "3rd") + " Quarter".
         ELSE
           ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                           (IF MONTH(P_DATE) > 3 THEN "2nd" ELSE "1st") + " Quarter".
END CASE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Loop Main-Dlg 
PROCEDURE Loop :
/*------------------------------------------------------------------------------
  Purpose: this Procedure prepare the Temporary File to be Exported in Excel    
  ------------------------------------------------------------------------------*/
DEF VAR LL_FLAG         AS  LOG NO-UNDO.
DEF VAR LL_FLGCAN       AS  LOG NO-UNDO.
DEF VAR LL_FLGNEW       AS  LOG NO-UNDO.
DEF VAR LL_FLGRENW      AS  LOG NO-UNDO.
DEF VAR LL_FLGEND       AS  LOG NO-UNDO.
DEF VAR LL_FLGP         AS  LOG NO-UNDO.
DEF VAR LL_FLGU         AS  LOG NO-UNDO.
DEF VAR LL_FLGALL       AS  LOG NO-UNDO.
DEF VAR LD_AMOUNT       AS  DEC NO-UNDO.
DEF VAR LI_LOOP         AS  INT NO-UNDO.
DEF VAR LC_LIST         AS  CHAR NO-UNDO.
DEF VAR LI_STATION      AS  INT NO-UNDO.
DEF VAR LC_TYPE         AS  CHAR NO-UNDO.
DEF VAR LC_AMOUNT       AS  DEC NO-UNDO.

DEF BUFFER B-DATE       FOR PRDREP.
DEF BUFFER B-PRODUCT    FOR PRDREP.
DEF BUFFER B-AGENT      FOR PRDREP.

ASSIGN LI_STATION = INTEGER(GC_STATION)
       LL_Halted  = no.
FOR EACH B-PRODUCT WHERE B-PRODUCT.STATION_NO = LI_STATION 
                     AND B-PRODUCT.TYPE = "PR" 
                     AND B-PRODUCT.CODE1 <> "" NO-LOCK,
    EACH PRODUCT WHERE PRODUCT.PRODUCT = B-PRODUCT.CODE1 NO-LOCK,
    EACH BRANCH OF PRODUCT NO-LOCK:
    IF LOOKUP(BRANCH.SUB_JOURNAL, LC_LIST, ",") = 0 THEN       
       ASSIGN LC_LIST = LC_LIST + BRANCH.SUB_JOURNAL + ",".   
END.
MAIN-LOOP:
DO WITH FRAME Main-Dlg:
   DO LI_LOOP = 1 TO NUM-ENTRIES(LC_LIST, ","): 
    
      FOR EACH SUBFYL WHERE SUBFYL.SUB_JOURNAL =  ENTRY(LI_LOOP, LC_LIST, ",") 
                        AND SUBFYL.ISSUED >= D1 
                        AND SUBFYL.ISSUED <= D2 NO-LOCK:
          PROCESS EVENTS.
          IF LL_Halted THEN DO:
             RUN ConfirmStop.
             IF LL_Halted THEN LEAVE MAIN-LOOP.
          END.

          ASSIGN LL_FLGNEW   = FALSE
                 LL_FLGRENW  = FALSE
                 LL_FLGEND   = FALSE
                 LL_FLGCAN   = FALSE
                 LL_FLGP     = FALSE
                 LL_FLGU     = FALSE.                               
          IF ((RSCRITERIA2:SCREEN-VALUE = "1" OR 
               RSCRITERIA2:SCREEN-VALUE = "3")   AND 
              (SUBFYL.SUB_STATUS = "U")) OR
             (RSCRITERIA2:SCREEN-VALUE >= "2" AND
              (SUBFYL.SUB_STATUS = "P" OR 
               SUBFYL.SUB_STATUS = "W")) THEN DO:                
             IF TG_NEW:SCREEN-VALUE = "YES" AND 
                SUBFYL.SUB_TYPE = "0"       AND 
                SUBFYL.SUB_STATUS <> "D"    AND 
                SUBFYL.SUB_STATUS <> "C" THEN 
                ASSIGN LL_FLGNEW = TRUE
                       LC_TYPE   = (IF RSCRITERIA3:SCREEN-VALUE  = "1" 
                                       THEN "PRODUCTION" 
                                       ELSE "NEW").
        
             IF TG_RENEWAL:SCREEN-VALUE = "YES" AND 
                SUBFYL.SUB_TYPE  = "1" THEN DO:
                FIND POLCOM WHERE POLCOM.POL_SERNO = SUBFYL.POL_SERNO NO-LOCK NO-ERROR.
                IF AVAILABLE POLCOM AND 
                   SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) = "00" THEN 
                   ASSIGN LL_FLGRENW = TRUE
                          LC_TYPE    = (IF RSCRITERIA3:SCREEN-VALUE  = "1" 
                                           THEN "PRODUCTION" 
                                           ELSE "RENEWAL").
             END.
                    
             IF TG_CANCELLATION:SCREEN-VALUE = "YES" AND 
                SUBFYL.SUB_TYPE = "7" THEN DO:
                FIND POLCOM WHERE POLCOM.POL_SERNO = SUBFYL.POL_SERNO NO-LOCK NO-ERROR.
                IF AVAILABLE POLCOM AND 
                   POLCOM.STATUS_CODE = "C" THEN 
                   ASSIGN LL_FLGCAN = TRUE
                          LC_TYPE   = (IF RSCRITERIA3:SCREEN-VALUE  = "1" 
                                          THEN "PRODUCTION" 
                                          ELSE "CANCELLATION").
             END.
                    
             IF TG_ENDORSEMENT:SCREEN-VALUE = "YES" AND 
                NOT(LL_FLGNEW OR LL_FLGRENW OR LL_FLGCAN) THEN 
                ASSIGN LL_FLGEND = TRUE
                       LC_TYPE   = (IF RSCRITERIA3:SCREEN-VALUE  = "1" 
                                       THEN "PRODUCTION" 
                                       ELSE "ENDORSEMENT").
             IF LL_FLGNEW  OR 
                LL_FLGRENW OR 
                LL_FLGCAN  OR 
                LL_FLGEND  OR 
                LL_FLGU    OR 
                LL_FLGP    OR 
                LL_FLGALL THEN DO:
                FIND B-DATE WHERE B-DATE.STATION_NO = LI_STATION 
                              AND B-DATE.TYPE = "DT" 
                              AND DATE(B-DATE.CODE1) <= SUBFYL.ISSUED
                              AND DATE(B-DATE.CODE2) >= SUBFYL.ISSUED NO-LOCK NO-ERROR.
                IF AVAILABLE B-DATE THEN DO: 
                   FIND FIRST B-PRODUCT WHERE B-PRODUCT.STATION_NO = LI_STATION 
                                          AND B-PRODUCT.TYPE = "PR" 
                                          AND B-PRODUCT.CODE1 = SUBFYL.PRODUCT 
                                          AND TRIM(B-PRODUCT.CODE2) <> "" NO-LOCK NO-ERROR.

                   IF AVAILABLE B-PRODUCT THEN DO:
                      FIND FIRST B-AGENT WHERE B-AGENT.STATION_NO = LI_STATION 
                                           AND B-AGENT.TYPE = "AG" 
                                           AND B-AGENT.CODE1 = (IF TG_INTRODUCER:SCREEN-VALUE = "YES" AND 
                                                                      TRIM(SUBFYL.INTRODAGT) <> "" THEN SUBFYL.INTRODAGT
                                                                      ELSE SUBFYL.AGT_CODE)
                                           AND TRIM(B-AGENT.CODE2) <> "" NO-LOCK NO-ERROR.
                      IF AVAILABLE B-AGENT THEN DO :                        
                         CASE RScriteria:SCREEN-VALUE:
                              WHEN "1" THEN ASSIGN LC_AMOUNT = SUBFYL.LC_TOTAL.
                              WHEN "2" THEN ASSIGN LC_AMOUNT = SUBFYL.LC_NET.
                              WHEN "3" THEN ASSIGN LC_AMOUNT = LC_NET * SUBFYL.Com_Rate / 100.
                              WHEN "4" THEN ASSIGN LC_AMOUNT = SUBFYL.LC_CHARGE.
                              WHEN "5" THEN ASSIGN LC_AMOUNT = SUBFYL.LC_CHARGE - (LC_NET * SUBFYL.Com_Rate / 100).
                              WHEN "6" THEN ASSIGN LC_AMOUNT = SUBFYL.LC_TOTAL - (LC_NET * SUBFYL.Com_Rate / 100).
                         END CASE.
                         FIND FIRST T-EXPORT WHERE T-EXPORT.T-DATE    = DATE(B-DATE.CODE1) 
                                               AND T-EXPORT.T-PRODUCT = B-PRODUCT.CODE2    
                                               AND T-EXPORT.T-AGENT   = B-AGENT.CODE2
                                               AND T-EXPORT.T-TYPE    = LC_TYPE NO-ERROR.
                         IF NOT AVAILABLE T-EXPORT THEN DO:
                            CREATE T-EXPORT.
                            ASSIGN T-EXPORT.T-DATE          = DATE(B-DATE.CODE1)
                                   T-EXPORT.T-PERIOD        = B-DATE.DESCRIPTION
                                   T-EXPORT.T-PRODUCT       = B-PRODUCT.CODE2
                                   T-EXPORT.T-PRODUCTDESC   = B-PRODUCT.DESCRIPTION
                                   T-EXPORT.T-AGENT         = B-AGENT.CODE2
                                   T-EXPORT.T-AGENTDESC     = B-AGENT.DESCRIPTION
                                   T-EXPORT.T-TYPE          = LC_TYPE
                                   T-EXPORT.T-AMOUNT        = LC_AMOUNT
                                  T-EXPORT.T-NUMBER        = 1.                                                            
                         END. /*end if not available t-export */
                         ELSE DO:
                            ASSIGN T-EXPORT.T-AMOUNT = T-EXPORT.T-AMOUNT + LC_AMOUNT
                                   T-EXPORT.T-NUMBER = T-EXPORT.T-NUMBER + 1.
                         END. /*else if not available */
                      END. /* if available b-agent */
                   END. /* if available product */
                END. /* IF AVAILABLE */
             END. /* IF LL_FLAG */
          END. /* IF RSCRITERIA2:SCREEN-VALUE) */                
      END. /* FOR EACH SUBFYL */
   END. /* DO LI_LOOP */
END.  
IF LL_Halted THEN RETURN "ERROR".
/*****FOR EACH T-EXPORT NO-LOCK:
    DISPLAY T-DATE T-PERIOD T-PERIOD T-PRODUCT T-PRODUCTDESC T-AGENT T-AGENTDES T-TYPE T-AMOUNT T-NUMBER.
END.*********/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PeriodCalculate Main-Dlg 
PROCEDURE PeriodCalculate :
/*------------------------------------------------------------------------------
  Purpose:  Compute the period    
  ------------------------------------------------------------------------------*/
DEF VAR LD_DATE1    as  DATE NO-UNDO.
DEF VAR LD_DATE2    as  DATE NO-UNDO.
DEF VAR LI_NBMois   as  INT  NO-UNDO.

    DO WITH FRAME Main-Dlg:

        ASSIGN cmbyear1 cmbyear2 cmbmonth1 cmbmonth2.    
        if INTEGER(cmbyear1 ) > integer (cmbyear2) then 
            Assign Cmbyear2:screen-value = cmbyear1:screen-value
                   Cmbyear2.
        if integer(cmbyear1) = integer(cmbyear2) then do:
            if cmbmonth1:Lookup(cmbmonth1) > cmbmonth2:Lookup(cmbmonth2) then 
                  Assign cmbmonth2:screen-value = cmbmonth1:screen-value
                         CmbMonth2.
        end .

        LD_DATE1 = date(cmbmonth1:lookup(cmbmonth1),1,integer(cmbyear1)).
        D1 = Ld_Date1.
        RUN lib\lastdate.p (cmbmonth2:lookup(cmbmonth2),input integer(cmbyear2), output ld_date2).
        D2 = ld_Date2.
        Assign LI_NBMOIS = (integer(cmbyear2) - integer(cmbyear1)) * 12 +
                           cmbmonth2:lookup(cmbmonth2) - cmbmonth1:lookup(cmbmonth1) + 1
        
               ny  = (integer(cmbyear2) - integer(cmbyear1)) + 1
               s1  = "For Last " + string(ny) + " Year(s)"

               nh  = (( nY * 2 ) - (IF cmbmonth2:lookup(cmbmonth2) < 7 THEN 1 ELSE 0)  - (IF cmbmonth2:lookup(cmbmonth1) >= 7 THEN 1 ELSE 0))
               s2  = "For Last " + string(nh) + " Half Year(s)"
                           
               nq  = (( nY * 4 ) - (IF cmbmonth2:lookup(cmbmonth2) < 10 THEN 1 ELSE 0)
                                 - (IF cmbmonth2:lookup(cmbmonth2) < 7  THEN 1 ELSE 0)
                                 - (IF cmbmonth2:lookup(cmbmonth2) < 4  THEN 1 ELSE 0)
                                 - (IF cmbmonth1:lookup(cmbmonth1) > 3  THEN 1 ELSE 0)
                                 - (IF cmbmonth1:lookup(cmbmonth1) > 6  THEN 1 ELSE 0)
                                 - (IF cmbmonth1:lookup(cmbmonth1) > 9  THEN 1 ELSE 0)
                                 )
                                 
               s3  = "For Last " + string(nq) + " Quarter(s)"
                  
               s4  = "For Last " + string(li_nbmois) + " Month" + IF li_nbmois > 1 then "s" else ""
               nm  = li_nbmois.
        Assign rsPeriod:radio-buttons = s1 + ",1," + s2 + ",2," + s3 + ",3," + s4 + ",4," + s5 + ",5".
        
        IF ny > 1 then  do:
            rsperiod:enable (s1).        
        end.
        ELSE do :
            rsperiod:disable (s1).
        end.
                
        IF nh > 1 then  do:        
            rsperiod:enable (s2).        
        end.
        Else do:
            rsperiod:disable (s2).
        end.
        
        IF nq > 1 then  do:
            rsperiod:enable (s3).        
        end.
        Else do:
            rsperiod:disable (s3).
        end.
        rsperiod:enable(s4).
        
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Dlg 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN tg_5:SENSITIVE = no
          LC_Mois = "".
   DO LI_Mois = 1 TO MONTH(TODAY) - 1:
      LC_Mois = LC_Mois + "," + ENTRY(LI_Mois, {incl\months.i}).
   END.
   LC_Mois = (if MONTH(TODAY) = 1 THEN {incl\months.i}
                                  ELSE SUBSTRIN(LC_Mois,2)).
    
   ASSIGN CmbMonth1:LIST-ITEMS = LC_Mois
          CmbMonth2:LIST-ITEMS = LC_Mois.
   IF MONTH(TODAY) = 1 THEN 
      ASSIGN CmbYear1:LIST-ITEMS = STRING(YEAR(TODAY) - 1) + "," + STRING(YEAR(TODAY) - 2) + "," + STRING(YEAR(TODAY) - 3)
             CmbYear2:LIST-ITEMS = STRING(YEAR(TODAY) - 1) + "," + STRING(YEAR(TODAY) - 2) + "," + STRING(YEAR(TODAY) - 3).
   ELSE             
      ASSIGN CmbYear1:LIST-ITEMS = STRING(YEAR(TODAY)) + "," + STRING(YEAR(TODAY) - 1) + "," + STRING(YEAR(TODAY) - 2)
             CmbYear2:LIST-ITEMS = STRING(YEAR(TODAY)) + "," + STRING(YEAR(TODAY) - 1) + "," + STRING(YEAR(TODAY) - 2).
          
   ASSIGN Cmbmonth1:SCREEN-VALUE = Cmbmonth1:ENTRY (1)
          Cmbyear1:SCREEN-VALUE  = Cmbyear1:ENTRY (1)          
          Cmbmonth2:SCREEN-VALUE = (IF MONTH(TODAY) = 1 THEN Cmbmonth1:ENTRY (12) ELSE Cmbmonth1:ENTRY (MONTH(TODAY) - 1))
          Cmbyear2:SCREEN-VALUE  = Cmbyear1:ENTRY (1).
   
   ASSIGN  s1 = "For Last        Year(s) "
           s2 = "For Last        Half Year(s)"
           s3 = "For Last        Quarter(s)"
           s4 = "For Last        Month(s)"
           s5 = "Period".
    
    ASSIGN rsPeriod:RADIO-BUTTONS = s1 + ",1," + s2 + ",2," + s3 + ",3," + s4 + ",4," + s5 + ",5".
    RUN PeriodCalculate.
    ASSIGN LC_Product:SCREEN-VALUE = "All"
           LC_AgtCode:SCREEN-VALUE = "All".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPivotTable Main-Dlg 
PROCEDURE SetPivotTable :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF VAR IO-SETTINGS AS  CHAR NO-UNDO.
DO WITH FRAME Main-Dlg:
    IO-SETTINGS = "".
    CASE INTEGER(RSFOR:SCREEN-VALUE):
        WHEN 1 THEN ASSIGN VPRODUCT = "Product".
        WHEN 2 THEN ASSIGN VPRODUCT = (IF RSFOR:SCREEN-VALUE = "2" AND 
                                          TRIM(PRODUCT:SCREEN-VALUE) <> "" AND
                                          RSPRODUCT:SCREEN-VALUE = "1" 
                                          THEN "Product" 
                                          ELSE "Branch").
        WHEN 3 THEN ASSIGN VPRODUCT = "Acc.Destination".
    END CASE.
    
    CASE INTEGER(RSFOR-2:SCREEN-VALUE):
        WHEN 1 THEN ASSIGN Vagent = "Agent".
        WHEN 2 THEN ASSIGN VAGENT = "Agent Type".
        WHEN 3 THEN ASSIGN VAGENT = "Agent Area".    
    END CASE.
    
    CASE INTEGER(RScriteria:SCREEN-VALUE):
        WHEN 1 THEN ASSIGN VPRemium = "Total Premium".
        WHEN 2 THEN ASSIGN VPRemium = "Net Premium".
        WHEN 3 THEN ASSIGN VPRemium = "Commission".
        WHEN 4 THEN ASSIGN VPREMIUM = "Charges".
        WHEN 5 THEN ASSIGN VPREMIUM = "Net Charges".
        WHEN 6 THEN ASSIGN VPREMIUM = "Tot Prm - Comm".
    END CASE.

    LC_Program = GetProgram("insur\reports\pivottbl2.w", GL_Develop).    
    Run VALUE(LC_Program) (vproduct,vagent,vpremium, 
                           OUTPUT Vfilename,
                           INPUT-OUTPUT IO-SETTINGS).

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProcess Main-Dlg 
PROCEDURE SetProcess :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   LI_Work = INTEGER(GC_Station).
   FOR EACH PRDREP WHERE PRDREP.Station_No = LI_Work:
       DELETE PRDREP.
   END.

   FOR EACH JOIN-TEMP WHERE JOIN-TEMP.Station_No = LI_Work:
       DELETE join-temp .
   END.  

   FOR EACH EXCL-TEMP WHERE EXCL-TEMP.Station_No = LI_Work:
     DELETE EXCL-temp.
   END. 
         
   FOR EACH PRODUCT NO-LOCK:
       CREATE PRDREP .
       ASSIGN PRDREP.Station_No    = LI_Work
              PRDREP.Type          = "PR"
              PRDREP.Code1         = PRODUCT.Product
              PRDREP.Code2         = PRODUCT.Product
              PRDREP.Description   = PRODUCT.Prod_Desc.
   END. 

   FOR EACH BRANCH NO-LOCK:
       CREATE PRDREP .
       ASSIGN PRDREP.Station_No    = LI_Work
              PRDREP.Type          = "BR"
              PRDREP.Code1         = BRANCH.Br_Code
              PRDREP.Code2         = BRANCH.Br_Code
              PRDREP.Description   = BRANCH.Eng_Desc.
   END. 

   FOR EACH ACCDEST NO-LOCK:
       CREATE PRDREP .
       ASSIGN PRDREP.Station_No    = LI_Work
              PRDREP.Type          = "AC"
              PRDREP.Code1         = ACCDEST.Acc_Dest
              PRDREP.Code2         = ACCDEST.Acc_Dest
              PRDREP.Description   = ACCDEST.Dest_Name.
   END. 
END.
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
      ASSIGN /*chCtrlFrame:CONTROLS:ITEM(1):Value = 0*/
             pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue
/*             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total */ .
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTitle Main-Dlg 
PROCEDURE SetTitle :
/*------------------------------------------------------------------------------
  Purpose: sets the Title of the Xls file           
  ------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN RSPERIOD RSFOR RSPRODUCT.
    ASSIGN VTITLE = "".
    IF integer(RSPERIOD) < 5 THEN 
        ASSIGN VTITLE = "From " + string(d1,"99/99/9999") + " To " + string(d2,"99/99/9999"). 
    IF INTEGER(RSFOR) = 2 AND TRIM(PRODUCT) <> "" AND INTEGER(RSPRODUCT) = 1 THEN 
            ASSIGN VTITLE = IF TRIM(VTITLE) <> "" THEN " and " else "" + "For Branch " + 
                            PRODUCT + " " + LC_PRODUCT.
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateAgt Main-Dlg 
PROCEDURE UpdateAgt :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File for Type "AG"
  ------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.

DO WITH FRAME Main-Dlg:

    /************** if AGENT **************/
    if integer(rsFor-2:screen-value) = 1 and 
       Trim(AGTCODE:screen-value) = ""   and 
       integer(RSAGT:screen-value) = 2 then do:
       FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                         AND PRDREP.TYPE = "AG":
           ASSIGN PRDREP.CODE2 = "XXX"
                  PRDREP.DESCRIPTION = "All Agents". 
       END.                                           
    End.

    if integer(rsFor-2:screen-value) = 1 and
       Trim(AGTCODE:screen-value)  = ""  and 
       integer(RSAGT:screen-value) = 1 then do:
       FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                         AND PRDREP.TYPE = "AG":
           ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
       END.
   end. 

   if integer(rsFor-2:screen-value) = 1 and 
      Trim(AGTCODE:screen-value) <> ""  and 
      integer(RSAGT:screen-value) = 1 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "AG":
          if PRDREP.CODE1 <> Trim(AGTCODE:Screen-value) then 
             ASSIGN PRDREP.CODE2 = "".
          else 
             ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
      END.
   end.

   /************** if AGT TYPE **************/

   if integer(rsFor-2:screen-value) = 2 and 
      Trim(AGTCODE:screen-value) = ""   and 
      integer(RSAGT:screen-value) = 3 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "AG":
          FIND AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE AGENTS THEN DO:
             FIND B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) 
                             AND B-PRDREP.TYPE = "AT"
                             AND B-PRDREP.CODE1 = AGENTS.AGT_TYPE NO-LOCK NO-ERROR.
             IF AVAILABLE B-PRDREP THEN DO:
                ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                       PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
             END.
             ELSE 
                ASSIGN PRDREP.CODE2 = ""
                       PRDREP.CODE1 = "".
          END.
          ELSE 
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".                
      END.
   END.
   
   if integer(rsFor-2:screen-value) = 2 and 
      Trim(AGTCODE:screen-value) <> ""  and 
      integer(RSAGT:screen-value) = 1 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "AG":
          FIND AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE AGENTS and 
             AGENTS.AGT_TYPE = TRIM(AGTCODE:SCREEN-VALUE) THEN 
             ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
          ELSE 
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".
      END.
   end.

   if integer(rsFor-2:screen-value) = 2 and 
      Trim(AGTCODE:screen-value) <> ""  and 
      integer(RSAGT:screen-value) = 2 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "AG":
          FIND AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE AGENTS AND 
             AGENTS.AGT_TYPE = TRIM(AGTCODE:SCREEN-VALUE) THEN 
             ASSIGN PRDREP.CODE2 = TRIM(AGTCODE:SCREEN-VALUE)
                    PRDREP.DESCRIPTION = TRIM(LC_AGTCODE:SCREEN-VALUE).
          ELSE 
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".    
      END.
   end.

   /************** if AGT AREA **************/

   if integer(rsFor-2:screen-value) = 3 and 
      Trim(AGTCODE:screen-value) = ""   and 
      integer(RSAGT:screen-value) = 3 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "AG":
          FIND AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE AGENTS THEN DO:
             FIND B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) 
                             AND B-PRDREP.TYPE = "AA"
                             AND B-PRDREP.CODE1 = AGENTS.AGT_AREA NO-LOCK NO-ERROR.
             IF AVAILABLE B-PRDREP THEN DO:
                ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                       PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
             END.
             ELSE 
                ASSIGN PRDREP.CODE2 = ""
                       PRDREP.CODE1 = "".
          END.
          ELSE 
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".                
      END.
   END.

   if integer(rsFor-2:screen-value) = 3 and 
      Trim(AGTCODE:screen-value) <> ""  and 
      integer(RSAGT:screen-value) = 1 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "AG":
          FIND AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE AGENTS and 
             AGENTS.AGT_AREA = TRIM(AGTCODE:SCREEN-VALUE) THEN 
             ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
          ELSE 
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 ="".
        END.
   end.

   if integer(rsFor-2:screen-value) = 3 and 
      Trim(AGTCODE:screen-value) <> ""  and 
      integer(RSAGT:screen-value) = 2 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "AG":
          FIND AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE AGENTS AND 
             AGENTS.AGT_AREA = TRIM(AGTCODE:SCREEN-VALUE) THEN 
             ASSIGN PRDREP.CODE2 = TRIM(AGTCODE:SCREEN-VALUE)
                    PRDREP.DESCRIPTION = TRIM(LC_AGTCODE:SCREEN-VALUE).
          ELSE 
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".    
        END.
   end.

   /**** Update the XXX codes *****/

   FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) 
                     AND PRDREP.TYPE = "AG":
       IF TRIM(PRDREP.CODE2) = "XXX" THEN ASSIGN PRDREP.DESCRIPTION = "Others".
   END.  

   FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) 
                     AND PRDREP.TYPE = "PR" :
       IF TRIM(PRDREP.CODE2) = "XXX" THEN ASSIGN PRDREP.DESCRIPTION = "Others".
   END.  
  
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDate Main-Dlg 
PROCEDURE UpdateDate :
/*------------------------------------------------------------------------------
  Purpose: Adds in the PRODREP file the DATE Records,decrybing all periods
  ------------------------------------------------------------------------------*/
DEF VAR VD2      AS  DATE NO-UNDO.
DEF VAR VD22     AS  DATE NO-UNDO.
DEF VAR VNB      AS  INT  NO-UNDO.
DEF VAR VI       AS  INT  NO-UNDO.
DEF VAR VBI      AS  DATE NO-UNDO.
DEF VAR VMOIS    AS  INT  NO-UNDO.
DEF VAR VDESC    AS  CHAR NO-UNDO.
DEF VAR nYear    AS  INT  NO-UNDO.
DEF VAR nMonth   AS  INT  NO-UNDO.
DEF VAR vn       AS  INT  NO-UNDO.

DO WITH FRAME Main-Dlg:
    ASSIGN rsperiod  cmbyear2 cmbmonth2.

    Update-Date:
    DO:
        IF INTEGER(rsperiod) = 5 THEN DO:
           RUN CreateProdRep("DT", STRING(d1,"99/99/9999"), STRING(D2,"99/99/9999"), "For " + STRING(d1) + " To " + STRING(d2) ).
           LEAVE Update-date.
        END.
        ASSIGN  VNB     = nb
                VD2     = D2
                VD22    = D2
                Vn      = (IF tg_5:SENSITIVE = yes AND tg_5:SCREEN-VALUE = "yes" THEN 5 ELSE nb + 1)
                VMois   = INTEGER(entry(INTEGER(rsperiod),"-12,-6,-3,-1",","))
                nYear   = INTEGER(cmbyear2)
                nMonth  = cmbmonth2:LOOKUP(cmbmonth2).
                
       CASE Vmois:
            WHEN -12 THEN
                 VD22  = DATE(12,31,nYear).
            WHEN -6  THEN
                 VD22  = DATE((IF nMonth > 7 THEN 12 ELSE 6), (IF nMonth > 7 THEN 31 ELSE 30),nYear).
            WHEN -3  THEN DO:
                 IF nMonth > 7 THEN 
                    VD22  = DATE((IF nMonth > 9 THEN 12 ELSE 9), (IF nMonth > 9 THEN 31 ELSE 30),nYear).
                 ELSE
                    VD22  = DATE((IF nMonth > 3 THEN 6 ELSE 3), (IF nMonth > 3 THEN 30 ELSE 31),nYear).
                 END.    
        END CASE.
        
        DO VI = 1 TO VNB:
                              
           RUN GetDescription(VMois, VD22, OUTPUT VDESC).
           IF Vn = VI THEN DO:
              ASSIGN VDesc = "Before " + STRING(VD22, "99/99/9999")
                     VI    = VNB.
           END.             
           VD2 = VD22. 
           RUN lib\AddMth.p(input-output VD2, VMois).
           VD2 = DATE(MONTH(VD2),1,YEAR(VD2)).
           RUN CreateProdRep("DT", STRING(VD2,"99/99/9999"), STRING(VD22,"99/99/9999"), VDesc).
           VD22 = VD2. 
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateProduct Main-Dlg 
PROCEDURE UpdateProduct :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File for Type "PR"
  ------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.

DO WITH FRAME Main-Dlg:
/************** if PRODUCT **************/
    if integer(rsFor:screen-value) = 1 and 
       Trim(Product:screen-value) = "" and
       integer(RSProduct:screen-value) = 2 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                          AND PRDREP.TYPE = "PR":
            ASSIGN PRDREP.CODE2 = "XXX"
                   PRDREP.DESCRIPTION = "All Products". 
        END.                                           
    End.

    if integer(rsFor:screen-value) = 1 and 
       Trim(Product:screen-value) = "" and 
       integer(RSProduct:screen-value) = 1 then do:
       FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR":
           ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
       END.
    end. 

    if integer(rsFor:screen-value) = 1  and 
       Trim(Product:screen-value) <> "" and
       integer(RSProduct:screen-value) = 1 then do:
       FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR":
           if PRDREP.CODE1 <> Trim(Product:Screen-value) then 
              ASSIGN PRDREP.CODE2 = "".
           else 
              ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
       END.
    end.

    /************** if BRANCH **************/

    if integer(rsFor:screen-value) = 2 and 
       Trim(Product:screen-value) = "" and
       integer(RSProduct:screen-value) = 3 then do:
       FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
           FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
           IF AVAILABLE PRODUCT THEN DO:
              FIND B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "BR"
                              AND B-PRDREP.CODE1 = PRODUCT.BR_CODE NO-LOCK NO-ERROR.
              IF AVAILABLE B-PRDREP THEN DO:
                 ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                        PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
              END.
              ELSE DO: 
                 ASSIGN PRDREP.CODE2 = ""
                        PRDREP.CODE1 = "".
              END.
           END.
           ELSE DO:
              ASSIGN PRDREP.CODE2 = ""
                     PRDREP.CODE1 = "".
           END.
        END.
   END.

   if integer(rsFor:screen-value) = 2   and 
       Trim(Product:screen-value) <> "" and 
       integer(RSProduct:screen-value) = 1 then do:
       FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                         AND PRDREP.TYPE = "PR":
           FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
           IF AVAILABLE PRODUCT and 
              PRODUCT.BR_CODE = TRIM(PRODUCT:SCREEN-VALUE) THEN 
              ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
           ELSE 
              ASSIGN PRDREP.CODE2 = ""
                     PRDREP.CODE1 ="".
       END.
   end.

   if integer(rsFor:screen-value) = 2  and 
      Trim(Product:screen-value) <> "" and 
      integer(RSProduct:screen-value) = 2 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "PR":
      FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT AND 
         PRODUCT.BR_CODE = TRIM(PRODUCT:SCREEN-VALUE) THEN 
         ASSIGN PRDREP.CODE2 = TRIM(PRODUCT:SCREEN-VALUE)
                PRDREP.DESCRIPTION = TRIM(LC_PRODUCT:SCREEN-VALUE).
      ELSE 
         ASSIGN PRDREP.CODE2 = ""
                PRDREP.CODE1 = "".    
      END.
   end.

   /************** if ACCOUNT DESTINATION **************/

   if integer(rsFor:screen-value) = 3  and 
      Trim(Product:screen-value)  = "" and 
      integer(RSProduct:screen-value) = 3 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "PR":
          FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE PRODUCT THEN DO:
             FIND B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) 
                             AND B-PRDREP.TYPE = "AC"
                             AND B-PRDREP.CODE1 = PRODUCT.Acc_Dest NO-LOCK NO-ERROR.
             IF AVAILABLE B-PRDREP THEN DO:
                ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                       PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
             END.
             ELSE DO: 
                 ASSIGN PRDREP.CODE2 = ""
                        PRDREP.CODE1 = "".
             END.
          END.
          ELSE DO:
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".                
          END.
      END.
   END.

   if integer(rsFor:screen-value) = 3  and 
      Trim(Product:screen-value) <> "" and 
      integer(RSProduct:screen-value) = 1 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "PR":
          FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE PRODUCT and 
             PRODUCT.ACC_DEST = TRIM(PRODUCT:SCREEN-VALUE) THEN 
             ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
          ELSE 
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 ="".
      END.
   end.

   if integer(rsFor:screen-value) = 3  and 
      Trim(Product:screen-value) <> "" and 
      integer(RSProduct:screen-value) = 2 then do:
      FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) 
                        AND PRDREP.TYPE = "PR":
          FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
          IF AVAILABLE PRODUCT AND 
             PRODUCT.ACC_DEST = TRIM(PRODUCT:SCREEN-VALUE) THEN 
             ASSIGN PRDREP.CODE2 = TRIM(PRODUCT:SCREEN-VALUE)
                    PRDREP.DESCRIPTION = TRIM(LC_PRODUCT:SCREEN-VALUE).
          ELSE 
             ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".    
      END.
   end.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateType Main-Dlg 
PROCEDURE ValidateType :
/*------------------------------------------------------------------------------
  Purpose: To valid the type
  ------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   IF tg_new:screen-value = "no" AND 
      tg_cancellation:screen-value = "no" AND 
      tg_Endorsement:screen-value = "no"  AND
      tg_Renewal:screen-value = "no"  THEN DO:
      MESSAGE "Please Select Production Type" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO TG_NEW. 
      RETURN "ERROR".
   END.    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

