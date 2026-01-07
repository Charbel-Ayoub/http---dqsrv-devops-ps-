&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*--------------------------------------------------------------------------------------

         File: Dev\Wassim\R-AgComBrd.w
         
  Description: Agents commission borderaux
  
       Author: Betty Kassab
               Modified by Wassim EL-DEEK to output the Agents commissions statistics 
                ( NewPivottbl.w )
 XLS Password: SysAdmin
 
----------------------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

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
&SCOPED-DEFINE PATH_NAME    "Reports\"
&SCOPED-DEFINE PROG_NAME    "R-AgComBrd.w"
&SCOPED-DEFINE REP_TEMP     "New-Prdrep.XLS"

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
DEF VAR LC_Program          AS CHAR         NO-UNDO.
DEF VAR LC_FLAG             AS  LOG         NO-UNDO.
Def var s1                  as  char        NO-UNDO.
Def var s2                  as  char        NO-UNDO.
Def var s3                  as  char        NO-UNDO.
Def var s4                  as  char        NO-UNDO.
Def var s5                  as  char        NO-UNDO.
Def var s6                  as  char        NO-UNDO.
Def var D1                  as  Date        NO-UNDO.
Def var D2                  as  Date        NO-UNDO.
Def var ny                  as  integer initial 0   NO-UNDO.
Def var nh                  as  integer initial 0   NO-UNDO.
Def var nq                  as  integer initial 0   NO-UNDO.
Def var nm                  as  integer initial 0   NO-UNDO.
Def var nb                  as  integer initial 0   NO-UNDO.
DEF VAR VFILENAME           AS  CHAR        NO-UNDO.
DEF VAR VPRODUCT            AS  CHAR        NO-UNDO.
DEF VAR VAGENT              AS  CHAR        NO-UNDO.
DEF VAR VPREMIUM            AS  CHAR        NO-UNDO.
DEF VAR VTITLE              AS  CHAR        NO-UNDO.
DEF VAR LL_Stopped          AS  LOG         NO-UNDO.

DEF VAR vButtons            AS  CHAR        NO-UNDO.
DEF VAR vData               AS  CHAR        NO-UNDO.
DEF VAR IFileName           AS  CHAR        NO-UNDO.
DEF VAR COMSTAT             AS  CHAR        NO-UNDO.
DEF VAR LC_Cur_Code         AS  CHAR        NO-UNDO.
DEF VAR LC_Multiplier       AS  DEC         NO-UNDO.

DEF NEW SHARED TEMP-TABLE JOIN-TEMP NO-UNDO LIKE PRDREP.
DEF NEW SHARED TEMP-TABLE EXCL-TEMP NO-UNDO LIKE PRDREP.

Define NEW SHARED TEMP-TABLE T-EXPORT NO-UNDO
    FIELD T-Date        as  CHAR
    FIELD T-Period      as  CHAR
    FIELD T-BrdSerNo    as  INT
    FIELD T-Agent       as  CHAR
    FIELD T-AgentDesc   as  CHAR
    FIELD T-Type        as  CHAR
    FIELD T-CURRDESC    AS  CHAR
    FIELD T-TAXABLE     AS  LOG
    FIELD T-STATUS      AS  CHAR
    FIELD T-FCAmount    as  DEC INIT 0
    FIELD T-LCAMOUNT    AS  DEC INIT 0
    FIELD T-TOTCOM      AS  DEC INIT 0
    FIELD T-DISCOUNT    AS  DEC INIT 0
    FIELD T-TAX         AS  DEC INIT 0
    FIELD T-STPTAX      AS  DEC INIT 0
    FIELD T-ADVANCE     AS  DEC INIT 0
    FIELD T-ADJUST      AS  DEC INIT 0
    FIELD T-Number      as  DEC INIT 0
    INDEX I-INDEX       IS  UNIQUE PRIMARY
      T-Period      ASCENDING
      T-Agent       ASCENDING
      T-Type        ASCENDING
      T-Date        ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-5 rsPeriod CmbYear1 CmbMonth1 CmbYear2 ~
CmbMonth2 RECT-6 rsFOR-2 AgtCode rsAgt RECT-7 LC_CurCode Btn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS rsPeriod CmbYear1 CmbMonth1 CmbYear2 ~
CmbMonth2 TG_5 rsFOR-2 AgtCode rsAgt LC_CurCode LC_CYDesc2 Tgl-Convert ~
LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 rsPeriod CmbYear1 CmbMonth1 CmbYear2 CmbMonth2 TG_5 ~
rsFOR-2 AgtCode LC_AgtCode rsAgt Bt_Customize2 Btn_Print 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD DTOS Main-Dlg 
FUNCTION DTOS RETURNS CHARACTER
  ( /* parameter-definitions */
    input dDate as date)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD SubMonth Main-Dlg 
FUNCTION SubMonth RETURNS DATE
  ( INPUT In_Date   AS DATE, INPUT nMonth AS INTEGER, INPUT lLast AS LOGICAL  /* parameter-definitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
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

DEFINE BUTTON Bt_Customize2 
     LABEL ">>" 
     SIZE 8 BY .91.

DEFINE VARIABLE CmbMonth1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMonth2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "From Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "To Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE AgtCode AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "99":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1.05 TOOLTIP "Currency Code"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CYDesc2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 106.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE rsAgt AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Print Agents Details", 1,
"Print Totals Only", 2,
"Customize", 3
     SIZE 25 BY 2.14 NO-UNDO.

DEFINE VARIABLE rsFOR-2 AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Agent", 1,
"Agent Type", 2,
"Agent Area", 3
     SIZE 24 BY 3.33 NO-UNDO.

DEFINE VARIABLE rsPeriod AS INTEGER INITIAL 5 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "For Last        Year(s)", 1,
"For Last        Month(s)", 2,
"For Last        Half Year(s)", 3,
"For Last        Quarter(s)", 4,
"Period", 5,
"Period Compared to last year", 6
     SIZE 35 BY 3.81 NO-UNDO.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106 BY 4.29.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.4 BY 3.81.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.4 BY 1.86.

DEFINE VARIABLE Tgl-Convert AS LOGICAL INITIAL no 
     LABEL "Convert to LC" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.2 BY 1.05 NO-UNDO.

DEFINE VARIABLE TG_5 AS LOGICAL INITIAL no 
     LABEL "View details of the last 5" 
     VIEW-AS TOGGLE-BOX
     SIZE 44 BY .81
     FGCOLOR 9  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     rsPeriod AT ROW 1.71 COL 70 NO-LABEL
     CmbYear1 AT ROW 1.95 COL 14 COLON-ALIGNED
     CmbMonth1 AT ROW 1.95 COL 40 COLON-ALIGNED
     CmbYear2 AT ROW 3.14 COL 14 COLON-ALIGNED
     CmbMonth2 AT ROW 3.14 COL 40 COLON-ALIGNED
     TG_5 AT ROW 4.81 COL 5
     rsFOR-2 AT ROW 6.67 COL 4.8 NO-LABEL
     AgtCode AT ROW 6.67 COL 28.8 COLON-ALIGNED NO-LABEL
     LC_AgtCode AT ROW 6.67 COL 46.8 NO-LABEL
     rsAgt AT ROW 7.86 COL 46.8 NO-LABEL
     Bt_Customize2 AT ROW 9.05 COL 99.8
     LC_CurCode AT ROW 11.05 COL 7.6 COLON-ALIGNED
     LC_CYDesc2 AT ROW 11.05 COL 13.8 COLON-ALIGNED NO-LABEL
     Tgl-Convert AT ROW 11.05 COL 45
     Btn_Print AT ROW 11.05 COL 75.8 HELP
          "Generate Report"
     Btn_Cancel AT ROW 11.05 COL 92.8
     LC_Status AT ROW 12.81 COL 3 NO-LABEL
     " Print Period" VIEW-AS TEXT
          SIZE 13 BY .62 AT ROW 1.24 COL 4
     RECT-5 AT ROW 1.48 COL 3
     " Producer" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 6.19 COL 4.8
     RECT-6 AT ROW 6.43 COL 2.8
     RECT-7 AT ROW 10.67 COL 3
     SPACE(0.99) SKIP(1.65)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Agents Commission Borderaux"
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
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN AgtCode IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_Print IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR BUTTON Bt_Customize2 IN FRAME Main-Dlg
   NO-ENABLE 6                                                          */
/* SETTINGS FOR COMBO-BOX CmbMonth1 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbMonth2 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbYear1 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbYear2 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
/* SETTINGS FOR FILL-IN LC_CYDesc2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RADIO-SET rsAgt IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR RADIO-SET rsFOR-2 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR RADIO-SET rsPeriod IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tgl-Convert IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX TG_5 IN FRAME Main-Dlg
   NO-ENABLE 6                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Agents Commission Borderaux */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Agents Commission Borderaux */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Agents Commission Borderaux */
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
   if trim(AgtCode) <> "" then Run EnableRsAgt.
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
   
   IF RETURN-VALUE <> ""  THEN RETURN NO-APPLY.
   
   /* Count Records */
      
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN SetProgressBar (0).         /* Reset Progress Bar */   
   disable {&list-6} with frame main-Dlg.
   RUN Generate.
   RUN SETALLCLEAR.
   enable {&list-6} with frame main-Dlg.
   run periodcalculate.
   Run Initialisation.
   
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


&Scoped-define SELF-NAME Bt_Customize2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt_Customize2 Main-Dlg
ON CHOOSE OF Bt_Customize2 IN FRAME Main-Dlg /* >> */
DO:
    Def var lc_input as char NO-UNDO.
    
    Run CreateAgentBloc.
    ASSIGN lc_input = ENTRY(integer(rsfor-2:screen-value),"AG,AT,AA",",")
           LC_Program = GetProgram("Insur\Reports\Arope\R-JoinExcl.w", GL_Develop).

    RUN VALUE(LC_Program) (input lc_input).

  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth1 Main-Dlg
ON ENTRY OF CmbMonth1 IN FRAME Main-Dlg /* Month */
DO:
   Def var li_mois as integer NO-UNDO.
   Def var Lc_mois as char    NO-UNDO INIT "".

   if integer(CmbYear1:screen-value) = year(today) AND month(today) > 1 then do:

      do li_mois = 1 to month(today) - 1:
         lc_mois = lc_mois + "," + entry(li_mois, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      end.
   end.   
   else   
      lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".
    
    Assign   CmbMonth1:list-items   = SUBSTR(Lc_Mois,2)
             CmbMonth1:screen-value = CmbMonth1:Entry (1).
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth1 Main-Dlg
ON VALUE-CHANGED OF CmbMonth1 IN FRAME Main-Dlg /* Month */
DO:
    assign {&self-name}.
    run PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth2 Main-Dlg
ON ENTRY OF CmbMonth2 IN FRAME Main-Dlg /* Month */
DO:
   Def var li_mois as integer NO-UNDO.
   Def var Lc_mois as char    NO-UNDO INIT "".

   if integer(CmbYear2:screen-value) = year(today) AND month(today) > 1 then do:

      do li_mois = 1 to month(today) - 1:
         lc_mois = lc_mois + "," + entry(li_mois, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      end.
   end.   
   else   
      lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".
    
    Assign   CmbMonth2:list-items   = SUBSTR(Lc_Mois,2)
             CmbMonth2:screen-value = CmbMonth2:Entry (1).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth2 Main-Dlg
ON VALUE-CHANGED OF CmbMonth2 IN FRAME Main-Dlg /* Month */
DO:
    assign {&self-name}.        
    run PeriodCalculate.
      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear1 Main-Dlg
ON VALUE-CHANGED OF CmbYear1 IN FRAME Main-Dlg /* From Year */
DO:    
    assign {&self-name}.        
    run PeriodCalculate.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear2 Main-Dlg
ON VALUE-CHANGED OF CmbYear2 IN FRAME Main-Dlg /* To Year */
DO:
    assign {&self-name}.        
    run PeriodCalculate.  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_CurCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CurCode Main-Dlg
ON LEAVE OF LC_CurCode IN FRAME Main-Dlg /* C/Y */
DO:
    
   ASSIGN LC_CurCode
          LC_Cur_Code = LC_CurCode.
          
   IF TRIM({&Self-Name}) = "" THEN DO:
        MESSAGE "Currency cannot be Null" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
   END.
   ELSE DO:
        RUN lib\GetCYDes.p (LC_CurCode, NO, OUTPUT LC_Work).
        IF RETURN-VALUE <> ""  THEN DO:
            MESSAGE "Invalid Currency" VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        ELSE DO:
            ASSIGN LC_CYDesc2 = ENTRY(2, LC_Work).
             
            IF LC_CurCode <> "01" THEN 
                 ASSIGN  Tgl-Convert:SENSITIVE = TRUE.
            ELSE DO:
                 ASSIGN  Tgl-Convert = False
                         Tgl-Convert:SENSITIVE = FALSE.
            END.
            DISPLAY LC_CYDesc2
               WITH FRAME {&FRAME-NAME}.
        END.
       END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsAgt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsAgt Main-Dlg
ON VALUE-CHANGED OF rsAgt IN FRAME Main-Dlg
DO:
  ASSIGN {&self-name}.
  bt_Customize2:sensitive = (integer(rsagt) = 3).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsFOR-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsFOR-2 Main-Dlg
ON VALUE-CHANGED OF rsFOR-2 IN FRAME Main-Dlg
DO:
     assign {&self-name}.  
     assign lc_agtcode        = "All"
            agtcode           = ""
            lc_agtcode:screen-value  = "All"
            agtcode:screen-value     = "".
     run EnableRsAgt.            

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsPeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsPeriod Main-Dlg
ON VALUE-CHANGED OF rsPeriod IN FRAME Main-Dlg
DO:      
    ASSIGN {&SELF-NAME}
           tg_5:Label = "View details of the last 5 ".

    CASE rsperiod:
       WHEN 1  THEN 
          ASSIGN TG_5:LABEL = TG_5:Label + "Years Only"
                         nb = ny.
       WHEN 2  THEN 
          ASSIGN TG_5:LABEL = TG_5:Label + "Half Years Only"
                          nb = nh.
       WHEN 3  THEN 
          ASSIGN TG_5:LABEL = TG_5:Label + "Quarters Only"
                         nb = nq. 
       WHEN 4  THEN 
          ASSIGN TG_5:LABEL = TG_5:Label + "Months Only"
                         nb = nm.
       OTHERWISE    
          ASSIGN TG_5:LABEL = TG_5:Label + "Periods Only"
                         nb = 0.
    END CASE.   
    ASSIGN tg_5:sensitive = (nb > 5).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
/* Define Variables */

Def var li_mois as integer NO-UNDO.
Def var lc_mois as char    NO-UNDO.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
      
   DELETE FROM PRDREP where PRDREP.Station_No = integer(GC_Station).
   
   FOR EACH JOIN-TEMP WHERE JOIN-TEMP.Station_No = integer(GC_Station) :
     DELETE join-temp .
   END.  

   FOR EACH EXCL-TEMP WHERE EXCL-TEMP.Station_No = integer(GC_Station) :
     DELETE EXCL-temp.
   END. 
         
   Run initialisation.
   tg_5:sensitive = no.        
/**********/
   lc_mois = "".
   do li_mois = 1 to month(today) - 1:
      lc_mois = lc_mois + "," + entry(li_mois, 
                "January,February,March,April,May,June,July,August,September,October,November,December",
                ",").
   end.
   lc_mois = (if month(today) = 1 then "January,February,March,April,May,June,July,August,September,October,November,December"
                                  else substring(lc_mois,2)).
    
   Assign CmbMonth1:list-items = LC_Mois
          CmbMonth2:list-items = LC_Mois.
   IF month(today) = 1 then 
      ASSIGN CmbYear1:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbYear2:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3).
   ELSE             
      ASSIGN CmbYear1:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2)
             CmbYear2:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2).
          
   Assign Cmbmonth1:screen-value = Cmbmonth1:entry (1)
          Cmbyear1:screen-value  = Cmbyear1:entry (1)          
          Cmbmonth2:screen-value = (IF Month(today) = 1 THEN Cmbmonth1:entry (12) ELSE Cmbmonth1:entry (MONTH(today) - 1))
          Cmbyear2:screen-value  = Cmbyear1:entry (1).
   
   Assign  s1 = "For Last        Year(s) "
           s2 = "For Last        Half Year(s)"
           s3 = "For Last        Quarter(s)"
           s4 = "For Last        Month(s)"
           s5 = "Period"
           s6 = "Period compared to last year".
    
    Assign rsPeriod:radio-buttons = s1 + ",1," + s2 + ",2," + s3 + ",3," + s4 + ",4," + s5 + ",5," + s6 + ",6".
    RUN PeriodCalculate.
    Assign LC_AgtCode:screen-value = "All".
       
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
      RUN SETPROGRESSBAR(0). 
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateAgentBloc Main-Dlg 
PROCEDURE CreateAgentBloc :
/*------------------------------------------------------------------------------
  Purpose: This Procedure Create the Agent's Records in PRDREP or The Agent type's
           Records or the Agent Area's Records
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:

    ASSIGN RSFOR-2.
    
    FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) and PRDREP.type = "AG" no-lock NO-ERROR.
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
    
    if rsfor-2 = 2 then do:
        FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) and type = "AT" no-lock NO-ERROR.
           if not available prdrep then do:
                FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Type" NO-LOCK :
                    RUN CREATEPRoDREP(input "AT", input CODES.CODE,input CODES.CODE , INPUT CODES.Eng_Full).
                END.
           END.
    end.
    ELSE
        if rsfor-2 = 3 then do:
             FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) and type = "AA" no-lock NO-ERROR.
               if not available prdrep then do:
                    FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Area" NO-LOCK :
                        RUN CREATEPRoDREP(input "AA", input CODES.CODE,input CODES.CODE ,INPUT CODES.Eng_Full).
                    END.
               END.
        end.

END.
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


DEF INPUT Parameter IType           as      char NO-UNDO.
DEF INPUT Parameter ICode1          as      char NO-UNDO.
DEF INPUT Parameter ICode2          as      char NO-UNDO.
DEF INPUT Parameter IDescription    as      char NO-UNDO.

Create PRDREP.
Assign PRDREP.Station_No    = integer(Gc_Station)
       PRDREP.Type          = IType
       PRDREP.Code1         = ICode1
       PRDREP.Code2         = ICode2
       PRDREP.Description   = IDescription.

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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableRSAgt Main-Dlg 
PROCEDURE EnableRSAgt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN RSFOR-2 AGTCODE.
    
    if rsfor-2 = 1 and trim(AgtCode) = "" then do:
     rsagt:enable ("Print Agents Details").
     rsagt:enable ("Print Totals Only").
     rsagt:enable ("Customize"). 
     bt_customize2:sensitive = yes.
    end.
    
    if rsfor-2 = 1 and trim(AgtCode) <> "" then do:
     rsagt:enable ("Print Agents Details").
     rsagt:disable ("Print Totals Only").
     rsagt:disable ("Customize"). 
     bt_customize2:sensitive = no.
    end.
    
    if (rsfor-2 = 2 or rsfor-2 = 3) and trim(AgtCode) = "" then do:
     rsagt:disable ("Print Agents Details").
     rsagt:disable ("Print Totals Only").
     rsagt:enable ("Customize"). 
     bt_customize2:sensitive = yes.
    end.

    if (rsfor-2 = 2 or rsfor-2 = 3) and trim(AgtCode) <> "" then do:
     rsagt:enable ("Print Agents Details").
     rsagt:enable ("Print Totals Only").
     rsagt:disable("Customize"). 
     bt_customize2:sensitive = no.
    end.
END.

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
  DISPLAY rsPeriod CmbYear1 CmbMonth1 CmbYear2 CmbMonth2 TG_5 rsFOR-2 AgtCode 
          rsAgt LC_CurCode LC_CYDesc2 Tgl-Convert LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE RECT-5 rsPeriod CmbYear1 CmbMonth1 CmbYear2 CmbMonth2 RECT-6 rsFOR-2 
         AgtCode rsAgt RECT-7 LC_CurCode Btn_Print Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*----------------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------------------*/
DEF VAR LI_NBR      AS INT NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.

IF RETURN-VALUE <> ""  THEN RETURN NO-APPLY.
Run UpdateDate.
RUN SETPROGRESSBAR(0).
/***** to Create the Agents in PRDREP if they are not created */
Run CreateAgentBloc.
Run UpdateAgt.
Run SetPivotTable.
if trim (IFilename) = "" then Do : 
    Message "You should specify the Order of the Pivot Table" .
    Return no-apply.
end. 

RUN LOOP.
IF Rsperiod = 6 THEN DO:
   ASSIGN D1 = SUBMONTH(D1, -12, FALSE)
          D2 = SUBMONTH(D2, -12, TRUE).   
   Run Loop.
END.
   

ASSIGN LC_FileName = GC_Dir + "PRDREPH.TXT".
       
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


OUTPUT STREAM DataStream CLOSE.
ASSIGN LC_FileName   = GC_Dir + "PRDREP.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName + "," + GC_Dir + IFILENAME
       cDestSheetCol = cDestSheetCol + "," + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

ASSIGN LI_Nbr = 0.

EXPORT STREAM DataStream DELIMITER ","
      "Period"
       vAgent
      "Agt-Tax"
      "Currency"
      "Net.Comm"
      "Commission"
      "Discount"
      "Tax"
      "Stmp.Tax"
      "Advance"
      "Adjust".


LI_NBR = LI_NBR + 1.

MAIN-LOOP:                    

    FOR EACH T-EXPORT NO-LOCK:
        EXPORT STREAM DataStream DELIMITER ","
            T-PERIOD
            T-AGENT + "-" + T-AGENTDES
            T-TAXABLE
            T-CURRDESC
            T-TOTCOM
            T-FCAMOUNT
            T-DISCOUNT
            T-TAX
            T-STPTAX
            T-ADVANCE
            T-ADJUST.
        LI_NBR = LI_NBR + 1.                
    END.  
    
OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(10,">>>>>>>>9"))
       cOrgXLS  = GetProgram({&PATH_NAME} + {&REP_TEMP}, GL_Develop)
       cXLSFile = GC_Dir + {&REP_TEMP}
       cXLSCaption = "IMS.2 Report Production List"
       iXLSSetupSheet = 4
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDescription Main-Dlg 
PROCEDURE GetDescription :
/*------------------------------------------------------------------------------
  Purpose:Get the description of the Period
  Parameters:  <none>
  Notes: INPUT P_Period as Integer, Output P_Desc
------------------------------------------------------------------------------*/
Define INPUT  PARAMETER P_Period    as  INTEGER.
Define INPUT  PARAMETER P_Date      as  DATE.
Define OUTPUT PARAMETER P_Desc      as  CHAR.

Define Var VEntiere     as      Integer.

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
    WHEN -1 THEN 
        ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + "/" + STRING(MONTH(P_Date),"99")
                        + ", " + ENTRY(MONTH(P_DATE), 
                        "January,February,March,April,May,June,July,August,September,October,November,December",
                        ",").
END CASE.
   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialisation Main-Dlg 
PROCEDURE Initialisation :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   FOR EACH PRODUCT no-lock:
        CREATE PRDREP .
        Assign PRDREP.Station_No    = integer(GC_Station)
               PRDREP.Type          = "PR"
               PRDREP.Code1         = PRODUCT.Product
               PRDREP.Code2         = PRODUCT.Product
               PRDREP.Description   = PRODUCT.Prod_Desc.
   END. 
   release prdrep.

   FOR EACH BRANCH no-lock:
        CREATE PRDREP .
        Assign PRDREP.Station_No    = integer(GC_Station)
               PRDREP.Type          = "BR"
               PRDREP.Code1         = BRANCH.Br_Code
               PRDREP.Code2         = BRANCH.Br_Code
               PRDREP.Description   = BRANCH.Eng_Desc.
    END. 
   release prdrep.

   FOR EACH ACCDEST no-lock:
        CREATE PRDREP .
        Assign PRDREP.Station_No    = integer(GC_Station)
               PRDREP.Type          = "AC"
               PRDREP.Code1         = ACCDEST.Acc_Dest
               PRDREP.Code2         = ACCDEST.Acc_Dest
               PRDREP.Description   = ACCDEST.Dest_Name.
   END. 
   release prdrep.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Loop Main-Dlg 
PROCEDURE Loop :
/*------------------------------------------------------------------------------
  Purpose: this Procedure prepare the Temporary File to be Exported in Excel    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR BD1             AS  INT     NO-UNDO.
DEF VAR BD2             AS  INT     NO-UNDO.
DEF VAR CD1             AS  DATE    NO-UNDO.
DEF VAR CD2             AS  DATE    NO-UNDO.

DEF VAR LC_TYPE         AS  CHAR NO-UNDO.
DEF VAR LI_STATION      AS  INT  NO-UNDO.
DEF VAR cCD1            AS CHAR  NO-UNDO.

DEF BUFFER B-DATE       FOR PRDREP.
DEF BUFFER B-PRODUCT    FOR PRDREP.
DEF BUFFER B-AGENT      FOR PRDREP.

ASSIGN LI_STATION = INTEGER(GC_STATION).

DO WITH FRAME Main-Dlg:

    ASSIGN BD1 = INTEGER(STRING(YEAR(D1)) + STRING(MONTH(D1),"99"))
           BD2 = INTEGER(STRING(YEAR(D2)) + STRING(MONTH(D2),"99")).

    FOR EACH COMBRD WHERE COMBRD.BrdDate >= BD1 AND COMBRD.BrdDate <= BD2 
                          AND (LC_CurCode = ""  OR COMBRD.Cur_Code = LC_CurCode) NO-LOCK:
                
        ASSIGN CD1 = DATE(INTEGER(SUBSTRING(STRING(COMBRD.BrdDate),5,6)),1,INTEGER(SUBSTRING(STRING(COMBRD.BrdDate),1,4))).
        
        RUN LIB\LastDate.p (SUBSTRING(STRING(COMBRD.BrdDate),5,6),SUBSTRING(STRING(COMBRD.BrdDate),1,4),output CD2).
        ASSIGN cCD1 = dtos(CD1).
        FIND B-DATE WHERE B-DATE.STATION_NO = LI_STATION AND B-DATE.TYPE = "DT" AND 
                                 B-DATE.CODE1 < cCD1
                                 AND B-DATE.CODE2 >= cCD1 
                                 NO-LOCK NO-ERROR.                        
        IF AVAILABLE B-DATE THEN DO:

            FIND FIRST B-AGENT WHERE B-AGENT.STATION_NO = LI_STATION AND B-AGENT.TYPE = "AG" 
                            AND B-AGENT.CODE1 = COMBRD.AGT_CODE AND TRIM(B-AGENT.CODE2) <> "" NO-LOCK NO-ERROR.
            IF AVAILABLE B-AGENT THEN DO :                        
                FIND FIRST T-EXPORT WHERE T-EXPORT.T-DATE  = B-DATE.CODE1 
                                      AND T-EXPORT.T-AGENT = B-AGENT.CODE2
                                      AND T-EXPORT.T-TYPE  = COMBRD.Cur_code NO-ERROR.
     
                    IF NOT AVAILABLE T-EXPORT THEN DO:
                       CREATE T-EXPORT.
                       ASSIGN T-EXPORT.T-DATE          = B-DATE.CODE1
                              T-EXPORT.T-PERIOD        = B-DATE.DESCRIPTION
                              T-EXPORT.T-AGENT         = B-AGENT.CODE2
                              T-EXPORT.T-AGENTDESC     = B-AGENT.DESCRIPTION
                              T-EXPORT.T-TYPE          = COMBRD.Cur_code
                              T-EXPORT.T-STATUS        = COMBRD.BrdStatus.
                                                          
                    END. 
                    FIND FIRST AGENTS WHERE AGENTS.Agt_Code = COMBRD.AGT_CODE NO-LOCK NO-ERROR.
                    IF AVAILABLE AGENTS THEN
                        ASSIGN T-EXPORT.T-TAXABLE = AGENTS.Agt_Tax.
                    
                    FIND FIRST CURRENCY WHERE CURRENCY.Cur_Code = COMBRD.Cur_Code NO-LOCK NO-ERROR.
                    IF AVAILABLE CURRENCY THEN
                        ASSIGN T-EXPORT.T-CURRDESC = CURRENCY.Cur_Short.
                    
                    IF Tgl-Convert AND LC_CurCode <> "01" THEN DO:
                        ASSIGN LC_Program = GetProgram("Lib\GetCyrat.p", GL_Develop).
                        RUN VALUE(LC_Program) (CD2,LC_CurCode,OUTPUT LC_Multiplier). 
                    END.
                    ELSE ASSIGN LC_Multiplier = 1.
                    
                    
                    
                    ASSIGN T-EXPORT.T-LCAMOUNT = T-EXPORT.T-LCAMOUNT + COMBRD.LC_Net /*IF LC_CurCode = "01" THEN COMBRD.LC_Net ELSE COMBRD.FC_Net*/
                           T-EXPORT.T-FCAMOUNT = T-EXPORT.T-FCAMOUNT + COMBRD.FC_Net * LC_Multiplier
                           T-EXPORT.T-TOTCOM  = T-EXPORT.T-TOTCOM + COMBRD.FC_TotCom * LC_Multiplier
                           T-EXPORT.T-DISCOUNT = T-EXPORT.T-DISCOUNT + COMBRD.FC_Discount * LC_Multiplier
                           T-EXPORT.T-TAX = T-EXPORT.T-TAX + COMBRD.FC_Tax * LC_Multiplier
                           T-EXPORT.T-STPTAX = T-EXPORT.T-STPTAX +  COMBRD.FC_StpTax * LC_Multiplier
                           T-EXPORT.T-ADVANCE = T-EXPORT.T-ADVANCE + COMBRD.FC_Advance * LC_Multiplier
                           T-EXPORT.T-ADJUST = T-EXPORT.T-ADJUST + COMBRD.FC_Adjustment * LC_Multiplier
                           T-EXPORT.T-NUMBER = T-EXPORT.T-NUMBER + 1.
                   
                   
                    PROCESS EVENTS.
                    IF LL_Stopped THEN LEAVE.
                 
    
           END.
        END.    
        RUN SETPROGRESSBAR(1).          
    END.
    
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PeriodCalculate Main-Dlg 
PROCEDURE PeriodCalculate :
/*------------------------------------------------------------------------------
  Purpose:  To Calcul the period    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LD_DATE1    as  DATE.
DEF VAR LD_DATE2    as  DATE.
DEF VAR LI_NBMois   as  INT.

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
        Run lib\lastdate.p (cmbmonth2:lookup(cmbmonth2),input integer(cmbyear2), output ld_date2).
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
        Assign rsPeriod:radio-buttons = s1 + ",1," + s2 + ",2," + s3 + ",3," + s4 + ",4," + s5 + ",5," + s6 + ",6".
        
        IF ny > 1 then  
            rsperiod:enable (s1).        
        ELSE 
            rsperiod:disable (s1).
                
        IF nh > 1 then  
            rsperiod:enable (s2).        
        Else 
            rsperiod:disable (s2).
        
        IF nq > 1 then 
            rsperiod:enable (s3).        
        Else 
            rsperiod:disable (s3).
        
        IF nm > 1 then 
           rsperiod:enable(s4).
        else
           rsperiod:disable(s4).   
      
        IF cmbyear1 = cmbyear2 THEN
           rsperiod:enable(s6).
        ELSE 
           rsperiod:disable(s6).
        
    apply "value-changed" to rsPeriod.
  
    END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAllClear Main-Dlg 
PROCEDURE SetAllClear :
/*------------------------------------------------------------------------------
  Purpose: To clear the prdrep,                             
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "DT".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "PR".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AG".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AC".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AT".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AA".
    FOR EACH T-EXPORT:
        DELETE T-EXPORT.
    END.    
    RUN PeriodCalculate.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPivotTable Main-Dlg 
PROCEDURE SetPivotTable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME Main-Dlg:
    
    DEF VAR IO-SETTINGS AS  CHAR NO-UNDO.
    IO-SETTINGS = "".

      
    CASE INTEGER(RSFOR-2:SCREEN-VALUE):
        WHEN 1 THEN ASSIGN Vagent = "Agent".
        WHEN 2 THEN ASSIGN VAGENT = "Agent.Type".
        WHEN 3 THEN ASSIGN VAGENT = "Agent.Area".    
    END CASE.
    
    ASSIGN vButtons = "Period;Period;;Asc.;2," + vAgent + ";Agent;;Asc.;2,Agt-Tax;Agt-Tax;;Asc.;2,Currency;Currency;;Asc.;2,"
           vData    = "Net.Comm;Net.Comm;;TOTAL,Commission;Commission;;TOTAL,Discount;Discount;;TOTAL,Tax;Tax;;TOTAL,Stmp.Tax;Stmp.Tax;;TOTAL,Advance;Advance;;TOTAL,Adjust;Adjust;;TOTAL,"
           IFileName = "PivTbl.txt". 
           
    LC_Program = GetProgram({&PATH_NAME} + "Newpivottbl.w", GL_Develop).
    RUN VALUE(LC_Program) (INPUT-OUTPUT vButtons, INPUT-OUTPUT vData, OUTPUT IFileName).
    
END.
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
             /*lc_status:screen-value = trim(lc_status:screen-value)*/
             LC_STATUS   = "Wait..."
             pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   END.
      
/*             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total */ 
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTitle Main-Dlg 
PROCEDURE SetTitle :
/*------------------------------------------------------------------------------
  Purpose: sets the Title of the Xls file           
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN RSPERIOD.
    ASSIGN VTITLE = "".
    IF integer(RSPERIOD) < 5 THEN 
        ASSIGN VTITLE = "From " + string(d1,"99/99/9999") + " To " + string(d2,"99/99/9999"). 
   /* IF INTEGER(RSFOR) = 2 AND TRIM(PRODUCT) <> "" AND INTEGER(RSPRODUCT) = 1 THEN 
            ASSIGN VTITLE = IF TRIM(VTITLE) <> "" THEN " and " else "" + "For Branch " + 
                            PRODUCT + " " + LC_PRODUCT.*/
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateAgt Main-Dlg 
PROCEDURE UpdateAgt :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File for Type "AG"
  Parameters:  <none>
  Notes: 
------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.


DO WITH FRAME Main-Dlg:

ASSIGN RSFOR-2 RSAGT AGTCODE LC_AGTCODE.

/************** if AGENT **************/
    if rsFor-2 = 1 and Trim(AGTCODE) = "" and integer(RSAGT) = 2 then do:
        /* FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK :
            ASSIGN PRDREP.CODE2 = "XXX"
                   PRDREP.DESCRIPTION = "All Agents". 
        END. */
        UPDATE PRDREP SET PRDREP.CODE2 = "XXX", PRDREP.DESCRIPTION = "All Agents" 
               WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG". 
    End.

    if rsFor-2 = 1 and Trim(AGTCODE) = "" and integer(RSAGT) = 1 then do:
        /*FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
            ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
        END.*/
        UPDATE PRDREP SET PRDREP.CODE2 = PRDREP.CODE1 
               WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG".  
   end. 

    if rsFor-2 = 1 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK :
            if PRDREP.CODE1 <> Trim(AGTCODE) then 
                ASSIGN PRDREP.CODE2 = "".
            else ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
        END.
    end.

/************** if AGT TYPE **************/

  if rsFor-2 = 2 and Trim(AGTCODE) = "" and integer(RSAGT) = 3 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS THEN DO:
                        FIND FIRST B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "AT"
                                             AND B-PRDREP.CODE1 = AGENTS.AGT_TYPE NO-LOCK NO-ERROR.
                        IF AVAILABLE B-PRDREP THEN DO:
                            ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        END.
                        ELSE ASSIGN PRDREP.CODE2 = "".
                END.
                ELSE ASSIGN PRDREP.CODE2 = "".
        END.
   END.
   
   if rsFor-2 = 2 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 then do:

        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS and AGENTS.AGT_TYPE = TRIM(AGTCODE) THEN 
                   ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
                ELSE ASSIGN PRDREP.CODE2 = "".
        END.
   end.

   if rsFor-2 = 2 and Trim(AGTCODE) <> "" and integer(RSAGT) = 2 then do:

        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS AND AGENTS.AGT_TYPE = TRIM(AGTCODE:SCREEN-VALUE) THEN 
                   ASSIGN PRDREP.CODE2 = TRIM(AGTCODE:SCREEN-VALUE)
                          PRDREP.DESCRIPTION = TRIM(LC_AGTCODE:SCREEN-VALUE).
                ELSE ASSIGN PRDREP.CODE2 = "".    
        END.
   end.

/************** if AGT AREA **************/

  if rsFor-2 = 3 and Trim(AGTCODE) = ""  and integer(RSAGT) = 3 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS THEN DO:
                        FIND FIRST B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "AA"
                                            AND B-PRDREP.CODE1 = AGENTS.AGT_AREA NO-LOCK NO-ERROR.
                        IF AVAILABLE B-PRDREP THEN DO:
                            ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        END.
                        ELSE ASSIGN PRDREP.CODE2 = "".
                END.
                ELSE ASSIGN PRDREP.CODE2 = "".                
        END.
   END.

   if rsFor-2 = 3 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 then do:
                                       
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS and AGENTS.AGT_AREA = TRIM(AGTCODE) THEN 
                   ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
                ELSE ASSIGN PRDREP.CODE2 = "".
        END.
   end.

   if rsFor-2 = 3 and Trim(AGTCODE) <> "" and integer(RSAGT) = 2 then do:

        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS AND AGENTS.AGT_AREA = TRIM(AGTCODE) THEN 
                   ASSIGN PRDREP.CODE2 = TRIM(AGTCODE)
                          PRDREP.DESCRIPTION = TRIM(LC_AGTCODE).
                ELSE ASSIGN PRDREP.CODE2 = "".    
        END.
   end.

/**** Update the XXX codes *****/
/*
FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "AG" :
        IF TRIM(PRDREP.CODE2) = "XXX" THEN ASSIGN PRDREP.DESCRIPTION = "Others".
        
END.  
FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "PR" :
        IF TRIM(PRDREP.CODE2) = "XXX" THEN ASSIGN PRDREP.DESCRIPTION = "Others".
END.  
*/

UPDATE PRDREP SET PRDREP.DESCRIPTION = "Others" 
       WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "AG" AND PRDREP.CODE2 = "XXX".

UPDATE PRDREP SET PRDREP.DESCRIPTION = "Others" 
       WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "PR" AND PRDREP.CODE2 = "XXX".


 
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDate Main-Dlg 
PROCEDURE UpdateDate :
/*------------------------------------------------------------------------------
  Purpose: Adds in the PRODREP file the DATE Records,decrybing all periods
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME Main-Dlg:
    Define VAR VD2      as  DATE    NO-UNDO.
    Define VAR VD22     as  DATE    NO-UNDO.
    Define VAR VNB      as  INTEGER NO-UNDO.
    Define VAR VI       as  INTEGER NO-UNDO.
    Define VAR VBI      as  DATE    NO-UNDO.
    Define VAR VMOIS    as  INTEGER NO-UNDO.
    Define VAR VDESC    as  CHAR    NO-UNDO.
    Define VAR nYear    as  INTEGER NO-UNDO.
    Define VAR nMonth   as  INTEGER NO-UNDO.
    Define VAR vn       as  INTEGER NO-UNDO.
    
    
    Assign rsperiod  cmbyear1 cmbmonth1 cmbyear2 cmbmonth2.
    
Update-Date:

    Do:
        IF rsperiod >= 5 then do:
                Run CreateProdRep(input "DT",input DTOS(d1 - 1), input DTOS(D2),input "For " + string(d1) + " To " + string(d2) ).
                IF rsperiod = 6 THEN DO:
                   ASSIGN VD2  = SubMonth(D2, -12, true)
                          VD22 = SubMonth(D1, -12, false).
                   Run CreateProdRep(input "DT",input DTOS(VD22 - 1), input DTOS(VD2),input "For " + string(VD22) + " To " + string(VD2) ).
                  
                END. 
                Leave Update-date.
        END.
        Assign  VNB     = nb
                VD2     = D2
                VD22    = D2
                Vn      = (If tg_5:sensitive = yes and tg_5:screen-value = "yes" then 5 else nb + 1)
                VMois   = integer(entry(integer(rsperiod),"-12,-6,-3,-1",","))
                nYear   = INTEGER(cmbyear2)
                nMonth  = cmbmonth2:LOOKUP(cmbmonth2).
         
       CASE Vmois:
            WHEN -12 THEN
                 VD22  = DATE(12,31,nYear).
            WHEN -6  THEN
                 VD22  = DATE((IF nMonth > 6 THEN 12 ELSE 6), (IF nMonth > 6 THEN 31 ELSE 30),nYear).
            WHEN -3  THEN DO:
                 IF nMonth > 7 THEN 
                    VD22  = DATE((IF nMonth > 9 THEN 12 ELSE 9), (IF nMonth > 9 THEN 31 ELSE 30),nYear).
                 ELSE
                    VD22  = DATE((IF nMonth > 3 THEN 6 ELSE 3), (IF nMonth > 3 THEN 30 ELSE 31),nYear).
                 END.    
        END CASE.
        
        DO VI = 1 to VNB:
                              
           Run GetDescription(INPUT VMois, INPUT VD22, OUTPUT VDESC).
           IF Vn = VI THEN DO:
              ASSIGN VDesc = "Before " + STRING(VD22, "99/99/9999")
                     VI    = VNB.
           END.             
           VD2 = SubMonth(VD22, VMois, true). 
           Run CreateProdRep(input "DT", input DTOS(VD2), input DTOS(VD22),input VDesc).
           VD22 = VD2. 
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
    ASSIGN  cmbYear1
            cmbYear2
            cmbMonth1
            cmbMonth2
            rsPeriod
            rsFor-2
            AgtCode
            rsAgt
            Tgl-Convert
            LC_CurCode.
   
   IF LC_CurCode = "" THEN DO:
        MESSAGE "Currency Cannot be Null" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO LC_CurCode.
        RETURN "ERROR".
   END.
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION DTOS Main-Dlg 
FUNCTION DTOS RETURNS CHARACTER
  ( /* parameter-definitions */
    input dDate as date) :
  
/*------------------------------------------------------------------------------
  Purpose: Date to string
    Notes:  
------------------------------------------------------------------------------*/
  
  DEF VAR cString AS CHAR NO-UNDO.
  
  /*ASSIGN cString = STRING(YEAR(dDate) ,"9999") + 
                   STRING(MONTH(dDate),"99")  +
                   STRING(DAY(dDate)  ,"99"). */
                   
  ASSIGN cString = STRING(dDate ,"99/99/9999")
         cString = SUBSTRING(cString,7,4) + SUBSTRING(cString,4,2) + SUBSTRING(cString,1,2). 
                     
  RETURN cString.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION SubMonth Main-Dlg 
FUNCTION SubMonth RETURNS DATE
  ( INPUT In_Date   AS DATE, INPUT nMonth AS INTEGER, INPUT lLast AS LOGICAL  /* parameter-definitions */ ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/

DEF VAR  In_Day      AS INTEGER NO-UNDO.
DEF VAR  In_Month    AS INTEGER NO-UNDO.
DEF VAR  In_Year     AS INTEGER NO-UNDO.
DEF VAR  New_Month   AS INTEGER NO-UNDO.
DEF VAR  Last_Day    AS INTEGER NO-UNDO.

   ASSIGN In_Day    = DAY(in_date)
          In_Month  = MONTH(in_date)
          In_Year   = YEAR(in_date)
          New_Month = In_Month + nMonth
          In_Year = In_Year - TRUNCATE(ABSOLUTE(New_Month) / 12, 0).
   
   IF New_Month <= 0 THEN  
      ASSIGN In_Year    = In_Year - 1   
             New_Month  = 12 - (ABSOLUTE(New_Month) MODULO 12).
             
   In_Date    = DATE(New_Month, 1, In_Year).
   
   RUN lib\LastDay.p (In_Date, OUTPUT Last_Day).
   IF lLast THEN 
      IN_Date = DATE(New_Month, Last_Day, In_Year).
   ELSE DO:
      IF Last_Day < In_Day 
         THEN   In_Day = Last_Day.
      IN_Date = DATE(New_Month, In_Day, In_Year).
   END.   

  RETURN IN_DATE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


