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
&SCOPED-DEFINE PROG_NAME    "R-Road.w"
&SCOPED-DEFINE REP_TEMP     "Road.XLS"

&SCOPED-DEFINE REP_NAME2      "RoadAssLetter"
&SCOPED-DEFINE REP_LIB        "reports\Reports.prl"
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
DEFINE VARIABLE   ld_Date1      AS DATE  NO-UNDO.   
DEFINE VARIABLE   ld_Date2      AS DATE  NO-UNDO.   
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
DEF BUFFER B-POLCOM FOR POLCOM.

DEFINE TEMP-TABLE T-Temp
    FIELD Product AS CHAR
    FIELD Policy  AS INT 
    INDEX T-Temp IS PRIMARY
           Product ASCENDING
           Policy  ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CmbYear CmbMonth Prt_summary Prt_details ~
Road_Premium Hide_name Btn_Print Btn_Cancel RECT-2 RECT-3 RECT-4 
&Scoped-Define DISPLAYED-OBJECTS CmbYear CmbMonth Prt_summary Prt_details ~
Road_Premium Hide_name lc_Company lc_Att LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 Prt_summary Prt_details Road_Premium Hide_name ~
lc_Company lc_Att 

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

DEFINE VARIABLE CmbMonth AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 19 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CmbYear AS CHARACTER FORMAT "X(4)":U 
     LABEL "Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 11.2 BY 1
     FGCOLOR 1  NO-UNDO.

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

DEFINE VARIABLE Road_Premium AS DECIMAL FORMAT ">>,>>9.99":U INITIAL 0 
     LABEL "Cosr per policy" 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.2 BY 3.33.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.6 BY 3.33.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 3.33.

DEFINE VARIABLE Hide_name AS LOGICAL INITIAL no 
     LABEL "Hide names" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.4 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Prt_details AS LOGICAL INITIAL no 
     LABEL "Print Details List" 
     VIEW-AS TOGGLE-BOX
     SIZE 23 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Prt_summary AS LOGICAL INITIAL no 
     LABEL "Print summary letter" 
     VIEW-AS TOGGLE-BOX
     SIZE 23 BY .81
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     CmbYear AT ROW 2.57 COL 16.6 COLON-ALIGNED
     CmbMonth AT ROW 2.57 COL 36.4 COLON-ALIGNED
     Prt_summary AT ROW 2.57 COL 59.8
     Prt_details AT ROW 3.33 COL 59.8
     Road_Premium AT ROW 3.71 COL 16.6 COLON-ALIGNED
     Hide_name AT ROW 4.1 COL 59.8
     lc_Company AT ROW 6.43 COL 9.8 COLON-ALIGNED
     lc_Att AT ROW 7.57 COL 9.8 COLON-ALIGNED
     Btn_Print AT ROW 7.67 COL 85.2 HELP
          "Generate Report"
     Btn_Cancel AT ROW 9.1 COL 85.2
     LC_Status AT ROW 9.14 COL 2.4 NO-LABEL
     RECT-2 AT ROW 1.71 COL 2.4
     RECT-3 AT ROW 1.71 COL 58.8
     RECT-4 AT ROW 5.52 COL 2.4
     "Options" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 1.43 COL 59.6
     "Parameters" VIEW-AS TEXT
          SIZE 12 BY .62 AT ROW 1.48 COL 3.4
     "Assistance Company Adressee" VIEW-AS TEXT
          SIZE 30.2 BY .62 AT ROW 5.33 COL 3.8
     SPACE(66.99) SKIP(4.61)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Road Assistance Reports"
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

/* SETTINGS FOR TOGGLE-BOX Hide_name IN FRAME Main-Dlg
   5                                                                    */
/* SETTINGS FOR FILL-IN lc_Att IN FRAME Main-Dlg
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN lc_Company IN FRAME Main-Dlg
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR TOGGLE-BOX Prt_details IN FRAME Main-Dlg
   5                                                                    */
/* SETTINGS FOR TOGGLE-BOX Prt_summary IN FRAME Main-Dlg
   5                                                                    */
/* SETTINGS FOR FILL-IN Road_Premium IN FRAME Main-Dlg
   5                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Road Assistance Reports */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Road Assistance Reports */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Road Assistance Reports */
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
    assign CmbMonth CmbYear Road_Premium.  
        
   RUN ValidateForm.
   RUN Save_Defaults.
   
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   /* Count Records */
/*   {incl\DBCount.i &DB-TABLE     = "SUBFYL" 
                   &WHERE-CLAUSE = "where SUBFYL.Sub_Journal = '11' "
                                            and subfyl.issued >= ld_date1  
                                            and subfyl.issued <= ld_date2 
                                            and SMAMVI.SOSCover = yes" 
                   &COUNTER      = "PB_Total"}*/
                   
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


&Scoped-define SELF-NAME CmbMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth Main-Dlg
ON ENTRY OF CmbMonth IN FRAME Main-Dlg /* Month */
DO:
   Def var li_mois as integer NO-UNDO.
   Def var Lc_mois as char    NO-UNDO INIT "".

   if integer(CmbYear:screen-value) = year(today) AND month(today) > 1 then do:

      do li_mois = 1 to month(today) - 1:
         lc_mois = lc_mois + "," + entry(li_mois, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      end.
   end.   
   else   
      lc_mois = ",January,February,March,April,May,June,July,August,September,October,November,December".
   
   if CmbMonth:list-items <> SUBSTR(Lc_Mois,2) then
       Assign   CmbMonth:list-items   = SUBSTR(Lc_Mois,2)
                CmbMonth:screen-value = CmbMonth:Entry (1).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear Main-Dlg
ON VALUE-CHANGED OF CmbYear IN FRAME Main-Dlg /* Year */
DO:
 apply "entry" to cmbMonth.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Hide_name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Hide_name Main-Dlg
ON VALUE-CHANGED OF Hide_name IN FRAME Main-Dlg /* Hide names */
DO:
  ASSIGN {&SELF-NAME}.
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


&Scoped-define SELF-NAME Prt_details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Prt_details Main-Dlg
ON VALUE-CHANGED OF Prt_details IN FRAME Main-Dlg /* Print Details List */
DO:
  assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Prt_summary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Prt_summary Main-Dlg
ON VALUE-CHANGED OF Prt_summary IN FRAME Main-Dlg /* Print summary letter */
DO:
  assign {&self-name}.
  assign lc_Att:sensitive     = prt_summary
         lc_Company:sensitive = prt_summary.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Road_Premium
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Road_Premium Main-Dlg
ON LEAVE OF Road_Premium IN FRAME Main-Dlg /* Cosr per policy */
DO:
    ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Define Variables */
Def Var LC_Mois     as  Char    No-Undo.
Def Var LI_Mois     as  Int     No-Undo.  

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:   

       
   IF MONTH(TODAY) > 1 THEN
      Assign CmbYear:list-items    = string(year(today),"9999") + "," + string(year(today) - 1,"9999")
             Cmbyear:screen-value  = string(year(today),"9999"). 
   ELSE
      Assign CmbYear:list-items   = string(year(today) - 1,"9999") + "," + string(year(today) - 2,"9999")
             Cmbyear:screen-value = string(year(today) - 1,"9999").               
   RUN enable_UI.
   RUN Get_Defaults.
   apply "entry" to cmbYEAR.
   Apply "entry" to cmbMonth.
   IF MONTH(TODAY) > 1 THEN
      Assign CmbMonth:screen-value = CmbMonth:Entry (MONTH(TODAY) - 1). 
   ELSE
      Assign CmbMonth:screen-value = CmbMonth:Entry (12).      
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

{incl\ExclProc.i}

/*&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF
  */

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
/*      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0.*/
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
  DISPLAY CmbYear CmbMonth Prt_summary Prt_details Road_Premium Hide_name 
          lc_Company lc_Att LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE CmbYear CmbMonth Prt_summary Prt_details Road_Premium Hide_name 
         Btn_Print Btn_Cancel RECT-2 RECT-3 RECT-4 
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

DEF VAR LI_NBR AS INT NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.

/* BY BETTY --- START */

/*DEFINE VARIABLE   ld_Date1      AS DATE             NO-UNDO.   
DEFINE VARIABLE   ld_Date2      AS DATE             NO-UNDO.*/   
DEFINE VARIABLE   lc_string     AS CHAR             NO-UNDO.
DEFINE VARIABLE   li_index      AS INT              NO-UNDO.
DEFINE VARIABLE   LL_FLAG       AS LOG  INIT FALSE  NO-UNDO.
DEFINE VARIABLE   LL_SKIP       AS LOG              NO-UNDO.
DEFINE VARIABLE   LD_DTE        AS DATE             NO-UNDO.

DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
DEF VAR LC_RepName          AS CHAR     NO-UNDO.
DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
DEF VAR LC_Title            AS CHAR     NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
DEF VAR LC_TYPE             AS CHAR     NO-UNDO.
DEF VAR LI_Copies           AS INT      NO-UNDO.
DEF VAR myTitle             AS CHAR     NO-UNDO.  
DEF VAR Date1               AS CHAR     NO-UNDO.
DEF VAR Date2               AS CHAR     NO-UNDO.
DEF VAR LC_Neg              AS CHAR     NO-UNDO.
DEF VAR LD_Exp              AS DATE     NO-UNDO.
DEF VAR LC_TIME             AS CHAR     NO-UNDO.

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
       
FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS GC_STATION + "|ACL|":
    DELETE DOCDET.
END.
       
/* Close Stream */
OUTPUT STREAM DataStream CLOSE.
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "ROAD.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

ASSIGN LI_Nbr = 0.

MAIN-LOOP:                          /* Don't Change */
DO WITH FRAME Main-Dlg:
    Assign li_index = cmbmonth:lookup(cmbmonth:screen-value)
           ld_Date1 = date(li_index,1,integer(cmbyear:screen-value)).
    Run lib\lastdate.p (input li_index,input integer(cmbyear:screen-value), output ld_date2).
    LI_COPIES = 0.
        
    FIND FIRST SMAMVI where SMAMVI.Pol_SerNo > 0 NO-LOCK NO-ERROR.
    IF AVAILABLE SMAMVI THEN DO:
        find polcom where polcom.pol_serno = smamvi.pol_serno no-lock no-error.
        if available polcom then do:
            find product where product.product = polcom.product no-lock no-error.
            if available product then do:
                find branch where branch.br_code = product.br_code no-lock no-error.
                if available branch then do:  
                    RUN SETPROGRESSBAR(0).
                    ASSIGN LC_TIME = STRING(TIME,"hh:mm:ss").
                    For each subfyl fields(SUBFYL.Endors_No SUBFYL.Expiry SUBFYL.FC_Net SUBFYL.Inception SUBFYL.Issued SUBFYL.Pol_SerNo SUBFYL.Product SUBFYL.Sub_Type SUBFYL.SUB_SERNO)
                                 no-lock where SUBFYL.Sub_Journal = BRANCH.Sub_Journal 
                                                        and (subfyl.issued >= ld_date1  
                                                             and subfyl.issued <= ld_date2),
                        each polcom fields(POLCOM.Expiry POLCOM.Inception POLCOM.PIN POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Pol_SerNo POLCOM.Product POLCOM.Rec_Type POLCOM.InsPIN POLCOM.Status_Code POLCOM.Endors_NO) 
                                 of subfyl no-lock,
                        each b-polcom fields(b-POLCOM.Inception b-POLCOM.PIN b-POLCOM.Policy_No b-POLCOM.Policy_Seq b-POLCOM.Pol_SerNo b-POLCOM.Product b-POLCOM.Rec_Type b-POLCOM.Status_Code) 
                                      where b-polcom.rec_type = "1" and 
                                            b-polcom.product = polcom.product and
                                            b-polcom.policy_no = polcom.policy_no no-lock,
                        each SMAMVI fields(SMAMVI.BrandName SMAMVI.PlateNo SMAMVI.Pol_SerNo SMAMVI.SOSCover) 
                                 of polcom no-lock where SMAMVI.SOSCover = yes,
                        each persons fields(PERSONS.Family PERSONS.Father PERSONS.FirstName PERSONS.PIN PERSONS.PER_TITLE) 
                                 Where persons.pin = POLCOM.InsPIN NO-LOCK:
                    
                    PROCESS EVENTS.
                    IF LL_Halted THEN DO:
                       RUN ConfirmStop.
                       IF LL_Halted THEN LEAVE MAIN-LOOP.
                    END.
                    RUN SETPROGRESSBAR(1).
                    FIND POLEND WHERE POLEND.PRODUCT   = POLCOM.PRODUCT 
                                  AND POLEND.POLICY_NO = POLCOM.POLICY_NO
                                  AND POLEND.Endors_No = SUBFYL.Endors_No NO-LOCK NO-ERROR.
                                  
                    IF NOT (AVAILABLE POLEND OR (subfyl.sub_type = "3" AND subfyl.inception <> POLCOM.INCEPTION)) THEN DO:
                        Assign Lc_string = POLCOM.Product + "/" + string(POLCOM.Policy_No,"999999999") + "-" + STRING(SUBFYL.Endors_No,"9999999999").
                        
                        IF SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C" THEN 
                           LD_DTE  = SUBFYL.INCEPTION.
                        ELSE LD_DTE = Polcom.Expiry /*SUBFYL.EXPIRY */ .        
                        
                        IF SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C" THEN 
                           ASSIGN LC_TYPE = "2-Cancel."
                                  LC_Neg  = "0-New".
                        ELSE IF  SUBFYL.SUB_TYPE = "0" OR
                           (SUBFYL.SUB_TYPE = "1" 
                            AND POLCOM.POLICY_SEQ MODULO 100 = 0) OR
                            SUBFYL.SUB_TYPE = "3"    THEN ASSIGN LC_Type = "0-New"
                                                                 LC_Neg  = "2-Cancel.".
                        ELSE IF     SUBFYL.FC_NET <= 0   
                                AND POLCOM.STATUS_CODE   = "C" 
                                AND B-POLCOM.Status_Code = "C" 
                                AND POLCOM.POL_SERNO     = B-POLCOM.POL_SERNO 
                                                         THEN ASSIGN LC_TYPE = "2-Cancel."
                                                                     LC_Neg  = "0-New"
                                                                     LD_DTE  = SUBFYL.Inception.
                        ELSE IF SUBFYL.SUB_TYPE = "6"    THEN ASSIGN LC_TYPE = "2-Cancel."
                                                                     LC_Neg  = "0-New"
                                                                     LD_DTE  = SUBFYL.Inception.                                                                     
                        ELSE ASSIGN LC_TYPE = "1-Endor."
                                    LC_Neg  = "1-Endor.".
                        
                        FIND FIRST DOCDET WHERE  DOCDET.DocType   = GC_STATION + "|ACL|" + LC_NEG + "|" + lc_String + "|"
                                                 NO-ERROR.
                        IF AVAILABLE DOCDET THEN DO:
                           DELETE DOCDET.
                           ASSIGN LL_SKIP = TRUE.   
                        END.
                        ELSE DO:
                            IF LC_NEG = "0-New" THEN DO:
                               ASSIGN LC_Neg = "1-Endor.". 
                               FIND FIRST DOCDET WHERE  DOCDET.DocType   = GC_STATION + "|ACL|" + LC_NEG + "|" + lc_String + "|"
                                                        NO-ERROR.
                               IF AVAILABLE DOCDET THEN DO:
                                  DELETE DOCDET.
                                  ASSIGN LL_SKIP = TRUE.   
                               END.                         
                            END.
                            FIND DOCDET WHERE  DOCDET.DocType   = GC_STATION + "|ACL|" + LC_TYPE + "|" + lc_String + "|"
                                               NO-ERROR.
                            IF NOT LL_SKIP AND AVAILABLE DOCDET THEN DO:
                               DELETE DOCDET.
                            END.
                        END.
                        
                        IF NOT LL_SKIP THEN DO:                  
                            CREATE DOCDET.
                            IF  LC_TYPE BEGINS "1" THEN 
                                ASSIGN DOCDET.Det_Fld6  = "0.00".    
                            ELSE IF     day  (SUBFYL.Expiry) = day  (SUBFYL.Inception)  
                               and month(SUBFYL.Expiry) = month(SUBFYL.Inception) 
                               and year (SUBFYL.Expiry) = year (SUBFYL.Inception) +  1 THEN 
                               ASSIGN DOCDET.Det_Fld6   = STRING(Road_Premium,">>>,>>9.99").
                            ELSE DO:  
/*                               IF (YEAR(SUBFYL.Expiry) - YEAR(SUBFYL.Inception)) >= 2 THEN DO:
 *                                   i = DAY(SUBFYL.Inception).
 *                                   ASSIGN LD_DTE = DATE(MONTH(SUBFYL.Inception), i, YEAR(SUBFYL.Inception) + 1)
 *                                                   NO-ERROR.
 *                                   REPEAT WHILE ERROR-STATUS:ERROR:
 *                                      i = i - 1.
 *                                      ASSIGN LD_DTE = DATE(MONTH(SUBFYL.Inception), i, YEAR(SUBFYL.Inception) + 1)
 *                                                      NO-ERROR.
 *                                   END.
 *                                   ASSIGN DOCDET.Det_Fld6   = STRING(((LD_DTE - SUBFYL.Inception ) *  Road_Premium ) / 365,">>>,>>9.99").   
 *                                END.
 *                                ELSE*/
                                  ASSIGN DOCDET.Det_Fld6   = STRING(((SUBFYL.Expiry - SUBFYL.Inception ) *  Road_Premium ) / 365,">>>,>>9.99"). 
                            END.   
                            IF LC_TYPE BEGINS "2" THEN 
                               ASSIGN DOCDET.Det_Fld6   = "-" + TRIM(DOCDET.Det_Fld6).   
                            ASSIGN 
                                DOCDET.Det_Fld1    = (IF hide_Name THEN "Insured " + STRING(PERSONS.PIN) ELSE PERSONS.Per_Title + " " + PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family) 
                                DOCDET.Det_Fld2    = SMAMVI.BrandName 
                                DOCDET.Det_Fld3    = SMAMVI.PlateNo 
                                DOCDET.Det_Fld4    = POLCOM.Product + "/" + trim(string(POLCOM.Policy_No,">>>>>>>>9"))
                                DOCDET.Det_Fld5    = STRING(MONTH(POLCOM.INCEPTION),"99")  + "/"   +
                                                     STRING(DAY(POLCOM.INCEPTION),"99")    + "/"   +
                                                     STRING(YEAR(POLCOM.INCEPTION),"9999") + "-" + 
                                                     STRING(MONTH(LD_DTE),"99")  + "/"   +
                                                     STRING(DAY(LD_DTE),"99")    + "/"   +
                                                     STRING(YEAR(LD_DTE),"9999") 
                                DOCDET.Det_Section = LC_TYPE
                                DOCDET.DocType     = GC_STATION + "|ACL|" + LC_TYPE + "|" + LC_String + "|"
                                DOCDET.Det_Seq     = POLCOM.ENDORS_NO
                                DOCDET.Pol_SerNo   = POLCOM.POL_SERNO
                                DOCDET.Sub_SerNo   = SUBFYL.SUB_SERNO.                                
                        END.
                        ELSE
                            ASSIGN LL_SKIP = FALSE.
                    END.    
                End.
            end.
            end.
      end.      
    END. /* if available smamvi */
END.
RUN InforcePolicies.
FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS GC_STATION + "|ACL|" NO-LOCK:
   IF DOCDET.Det_Section = "3-Inforce Policies" THEN NEXT.
   EXPORT STREAM DataStream DELIMITER ","            
                            DOCDET.DET_SECTION              
                            DOCDET.DET_Fld1    
                            DOCDET.DET_Fld2
                            DOCDET.DET_Fld3
                            DOCDET.DET_Fld4
                            ENTRY(1,DOCDET.DET_Fld5,"-")
                            ENTRY(2,DOCDET.DET_Fld5,"-")                            
                            DOCDET.DET_Fld6.
   ASSIGN LI_Nbr = LI_NBR + 1.                         
END. 

OUTPUT STREAM DataStream CLOSE.
MESSAGE  LC_TIME SKIP STRING(TIME,"hh:mm:ss").
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "ROAD.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "ROAD.xls"
       cXLSCaption = "IMS.2 Road Assistance List"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

RUN SETPROGRESSBAR(0).

IF Prt_Details THEN DO:
    MESSAGE "Do you want to print the schedule details?" VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
         TITLE "Motor Assistance" UPDATE LL_WORK.
    IF LL_WORK THEN DO:
       ASSIGN
         Date1  = string(month(ld_date1))  + "/" + string(day(ld_date1))  + "/" + string(year(ld_date1))
         Date2  = string(month(ld_date2)) + "/" + string(day(ld_date2)) + "/" + string(year(ld_date2))
         LC_RepLib = {&REP_LIB}
         LC_RepName = {&REP_NAME}
         LC_Title = {&Rep_Desc}
         LC_OtherParameters = 'Premium = ' + Road_Premium:screen-value  + chr(10)  + 'Month = ' + cmbmonth:screen-value + ' ' + cmbyear:screen-value 
                               + CHR(10) + 'Flag = false' 
         LI_Copies = 0 /* Set to 0 to enable the user to choose */
         LC_FilterType = "O" /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
           LC_Filter = 'DOCDET.DOCTYPE BEGINS ' + '"' + GC_STATION + "|ACL|" + '"'
                       + 'and DOCDET.Det_Section <> ' + '"' + "3-Inforce Policies" + '"'.
       IF GL_DEVELOP THEN MESSAGE lc_filter.
       /* Call the report engine routine: */
       run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
    END.
END.

IF Prt_Summary THEN DO:
    MESSAGE "Do you want to print the summary letter?" VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
         TITLE "Motor Assistance" UPDATE LL_WORK.
    IF LL_WORK THEN DO:
       ASSIGN
         Date1  = string(month(ld_date1))  + "/" + string(day(ld_date1))  + "/" + string(year(ld_date1))
         Date2  = string(month(ld_date2)) + "/" + string(day(ld_date2)) + "/" + string(year(ld_date2))
         LC_RepLib = {&REP_LIB}
         LC_RepName = {&REP_NAME2}
         LC_Title = {&Rep_Desc}
         LC_OtherParameters = 'Premium = ' + Road_Premium:screen-value  + chr(10)  + 'Month = ' + cmbmonth:screen-value + ' ' + cmbyear:screen-value 
                               + CHR(10) + 'Flag = false' + CHR(10) + 'ATT = ' + lc_ATT + CHR(10) + 'MS = ' + lc_Company
         LI_Copies = 0 /* Set to 0 to enable the user to choose */
         LC_FilterType = "O" /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
         LC_Filter = 'DOCDET.DOCTYPE BEGINS ' + '"' + GC_STATION + "|ACL|" + '"'
                     + 'and DOCDET.Det_Section = ' + '"' + "3-Inforce Policies" + '"'.
       IF GL_DEVELOP THEN MESSAGE lc_filter.
       /* Call the report engine routine: */
       run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
    END.
END.

FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS GC_STATION + "|ACL|":
    DELETE DOCDET.
END.
   
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate1 Main-Dlg 
PROCEDURE Generate1 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_NBR AS INT NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.

DEFINE VARIABLE   lc_string AS CHAR             NO-UNDO.
DEFINE VARIABLE   li_index  AS INT              NO-UNDO.
DEFINE VARIABLE   LL_FLAG   AS LOG  INIT FALSE  NO-UNDO.
DEFINE VARIABLE   LL_SKIP   AS LOG              NO-UNDO.
DEFINE VARIABLE   LD_DTE    AS DATE             NO-UNDO.
DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
DEF VAR LC_RepName          AS CHAR     NO-UNDO.
DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
DEF VAR LC_Title            AS CHAR     NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
DEF VAR LC_TYPE             AS CHAR     NO-UNDO.
DEF VAR LI_Copies           AS INT      NO-UNDO.
DEF VAR myTitle             AS CHAR     NO-UNDO.  
DEF VAR Date1               AS CHAR     NO-UNDO.
DEF VAR Date2               AS CHAR     NO-UNDO.
DEF VAR LC_Neg              AS CHAR     NO-UNDO.
DEF VAR LD_Exp              AS DATE     NO-UNDO.
DEF VAR LC_TIME             AS CHAR     NO-UNDO.
DEFINE BUFFER B-SUBFYL   FOR SUBFYL.
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "ROADH.TXT".
       
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList   = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
       
FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS GC_STATION + "|ACL|":
    DELETE DOCDET.
END.
       
/* Close Stream */
OUTPUT STREAM DataStream CLOSE.
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "ROAD.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

ASSIGN LI_Nbr = 0.

MAIN-LOOP:                          /* Don't Change */
DO WITH FRAME Main-Dlg:
    Assign li_index = cmbmonth:lookup(cmbmonth:screen-value)
           ld_Date1 = date(li_index,1,integer(cmbyear:screen-value)).
    Run lib\lastdate.p (input li_index,input integer(cmbyear:screen-value), output ld_date2).
    LI_COPIES = 0.
        
    FIND FIRST SMAMVI where SMAMVI.Pol_SerNo > 0 NO-LOCK NO-ERROR.
    IF AVAILABLE SMAMVI THEN DO:
        find polcom where polcom.pol_serno = smamvi.pol_serno no-lock no-error.
        if available polcom then do:
            find product where product.product = polcom.product no-lock no-error.
            if available product then do:
                find branch where branch.br_code = product.br_code no-lock no-error.
                if available branch then do:  
                    RUN SETPROGRESSBAR(0).
                    ASSIGN LC_TIME = STRING(TIME,"hh:mm:ss").
                    For each subfyl fields(SUBFYL.Endors_No SUBFYL.Expiry SUBFYL.FC_Net SUBFYL.Inception SUBFYL.Issued SUBFYL.Pol_SerNo SUBFYL.Product SUBFYL.Sub_Type SUBFYL.SUB_SERNO)
                                 no-lock where SUBFYL.Sub_Journal = BRANCH.Sub_Journal
                                                          and (subfyl.issued >= ld_date1  
                                                          and subfyl.issued <= ld_date2),
                        each polcom fields(POLCOM.Inception POLCOM.PIN POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Pol_SerNo POLCOM.Product POLCOM.Rec_Type POLCOM.InsPIN POLCOM.Status_Code POLCOM.Endors_NO) 
                                 of subfyl no-lock,
                        each b-polcom fields(b-POLCOM.Inception b-POLCOM.PIN b-POLCOM.Policy_No b-POLCOM.Policy_Seq b-POLCOM.Pol_SerNo b-POLCOM.Product b-POLCOM.Rec_Type b-POLCOM.Status_Code b-POLCOM.Expiry b-POLCOM.ENDORS_NO) 
                                      where b-polcom.rec_type = "1" and 
                                            b-polcom.product = polcom.product and
                                            b-polcom.policy_no = polcom.policy_no no-lock,
                        each SMAMVI fields(SMAMVI.BrandName SMAMVI.PlateNo SMAMVI.Pol_SerNo SMAMVI.SOSCover) 
                                 of polcom no-lock where SMAMVI.SOSCover = yes,
                        each persons fields(PERSONS.Family PERSONS.Father PERSONS.FirstName PERSONS.PIN PERSONS.PER_TITLE) 
                                 Where persons.pin = POLCOM.InsPIN NO-LOCK:
                    
                    PROCESS EVENTS.
                    IF LL_Halted THEN DO:
                       RUN ConfirmStop.
                       IF LL_Halted THEN LEAVE MAIN-LOOP.
                    END.
                    RUN SETPROGRESSBAR(1).
                    FIND POLEND WHERE POLEND.PRODUCT   = POLCOM.PRODUCT 
                                  AND POLEND.POLICY_NO = POLCOM.POLICY_NO
                                  AND POLEND.Endors_No = SUBFYL.Endors_No NO-LOCK NO-ERROR.

                    IF NOT (AVAILABLE POLEND /*OR (subfyl.sub_type = "3" AND subfyl.inception <> POLCOM.INCEPTION)*/ ) THEN DO:
                        Assign Lc_string = POLCOM.Product + "/" + STRING(POLCOM.Policy_No,"999999999") + "-" + STRING(SUBFYL.Endors_No,"9999999999").
                        
                        IF SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C" THEN 
                           LD_DTE  = SUBFYL.INCEPTION.
                        ELSE LD_DTE = SUBFYL.EXPIRY.        
                    
                        IF SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C" THEN 
                           ASSIGN LC_TYPE = "2-Cancel."
                                  LC_Neg  = "0-New".
                        /*ELSE IF  SUBFYL.SUB_TYPE = "0" OR
                           (SUBFYL.SUB_TYPE = "1" 
                            AND POLCOM.POLICY_SEQ MODULO 100 = 0) OR
                            SUBFYL.SUB_TYPE = "3"    THEN ASSIGN LC_Type = "0-New"
                                                                 LC_Neg  = "2-Cancel.".*/

                        ELSE IF  SUBFYL.SUB_TYPE = "0" THEN DO:
                            IF SUBSTRING(STRING(POLCOM.Policy_Seq, "9999"),1,2) = "00" THEN 
                                LC_TYPE = "0-New".
                            ELSE 
                                LC_TYPE = "1-Renew".
                            LC_Neg  = "2-Cancel.".
                        END.
                        ELSE IF  SUBFYL.SUB_TYPE = "1" THEN DO:
                            IF POLCOM.Policy_Seq MOD 100 = 0 AND SUBSTRING(STRING(POLCOM.Policy_Seq, "9999"),1,2) <> "00" THEN DO:
                                FIND FIRST B-SUBFYL WHERE B-SUBFYL.Product   = SUBFYL.Product
                                                      AND B-SUBFYL.Policy_No = SUBFYL.Policy_No
                                                      AND B-SUBFYL.Sub_Type  = "1" 
                                                      AND B-SUBFYL.Pol_SerNo = SUBFYL.Pol_SerNo
                                                      AND RECID(B-SUBFYL) <> RECID(SUBFYL)
                                                      AND B-SUBFYL.Expiry > SUBFYL.Inception
                                                      AND B-SUBFYL.Inception <= SUBFYL.Inception NO-LOCK NO-ERROR.
                                IF NOT AVAIL B-SUBFYL THEN
                                    ASSIGN LC_TYPE = "1-Renew"
                                           LC_Neg  = "2-Cancel.".
                            END.
                            ELSE ASSIGN LC_TYPE = "1-Endor." 
                                        LC_Neg  = "1-Endor."
                                        LL_SKIP = TRUE.
                        END.
                        ELSE IF  SUBFYL.SUB_TYPE = "3" THEN DO:
                            IF SUBFYL.Inception = POLCOM.Inception THEN 
                                ASSIGN LC_TYPE = "1-Renew" 
                                       LC_Neg  = "2-Cancel.".
                        END.
                        ELSE IF     SUBFYL.FC_NET <= 0   
                                AND POLCOM.STATUS_CODE   = "C" 
                                AND B-POLCOM.Status_Code = "C" 
                                AND POLCOM.POL_SERNO  = B-POLCOM.POL_SERNO 
                                                      THEN ASSIGN LC_TYPE = "2-Cancel."
                                                                  LC_Neg  = "0-New"
                                                                  LD_DTE  = SUBFYL.Inception.
                        ELSE IF SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "2-Cancel."
                                                                  LC_Neg  = "0-New"
                                                                  LD_DTE  = SUBFYL.Inception.                                                                     
                       ELSE ASSIGN LC_TYPE = "1-Endor."
                                   LC_Neg  = "1-Endor."
                                   LL_SKIP = TRUE.

                       
                        FIND FIRST DOCDET WHERE  DOCDET.DocType   = GC_STATION + "|ACL|" + LC_NEG + "|" + lc_String + "|"
                                                 NO-ERROR.
                        IF AVAILABLE DOCDET THEN DO:
                           DELETE DOCDET.
                           ASSIGN LL_SKIP = TRUE.   
                        END.
                        ELSE DO:
                            /*IF LC_NEG = "0-New" OR THEN DO:
                               ASSIGN LC_Neg = "1-Endor.". 
                               FIND FIRST DOCDET WHERE  DOCDET.DocType   = GC_STATION + "|ACL|" + LC_NEG + "|" + lc_String + "|"
                                                        NO-ERROR.
                               IF AVAILABLE DOCDET THEN DO:
                                  DELETE DOCDET.
                                  ASSIGN LL_SKIP = TRUE.   
                               END.                         
                            END.*/
                            IF LC_TYPE = "2-Cancel." THEN DO:
                               ASSIGN LC_Neg = "1-Renew". 
                               FIND FIRST DOCDET WHERE  DOCDET.DocType   = GC_STATION + "|ACL|" + LC_NEG + "|" + lc_String + "|"
                                                        NO-ERROR.
                               IF AVAILABLE DOCDET THEN DO:
                                  DELETE DOCDET.
                                  ASSIGN LL_SKIP = TRUE.   
                               END.                         
                            END.

                            FIND DOCDET WHERE  DOCDET.DocType   = GC_STATION + "|ACL|" + LC_TYPE + "|" + lc_String + "|"
                                               NO-ERROR.
                            IF NOT LL_SKIP AND AVAILABLE DOCDET THEN DO:
                               DELETE DOCDET.
                            END.
                        END.
                        
                        IF NOT LL_SKIP THEN DO:                  
                            CREATE DOCDET.
                            /*IF  LC_TYPE BEGINS "1" THEN 
                                ASSIGN DOCDET.Det_Fld6  = "0.00".    
                            ELSE DO: */ 
                                  ASSIGN DOCDET.Det_Fld6 = STRING((DAY(LD_Date2) * Road_Premium ) / 365, ">>>,>>9.999"). /*(SUBFYL.Expiry - SUBFYL.Inception )*/
                            /*END.   */
                            IF LC_TYPE BEGINS "2" THEN 
                               ASSIGN DOCDET.Det_Fld6   = "-" + TRIM(DOCDET.Det_Fld6).   
                            ASSIGN 
                                DOCDET.Det_Fld1    = (IF hide_Name THEN "Insured " + STRING(PERSONS.PIN) ELSE PERSONS.Per_Title + " " + PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family) 
                                DOCDET.Det_Fld2    = SMAMVI.BrandName 
                                DOCDET.Det_Fld3    = SMAMVI.PlateNo 
                                DOCDET.Det_Fld4    = POLCOM.Product + "/" + trim(string(POLCOM.Policy_No,">>>>>>>>9"))
                                DOCDET.Det_Fld5    = STRING(MONTH(POLCOM.INCEPTION),"99")  + "/"   +
                                                     STRING(DAY(POLCOM.INCEPTION),"99")    + "/"   +
                                                     STRING(YEAR(POLCOM.INCEPTION),"9999") + "-" + 
                                                     STRING(MONTH(LD_DTE),"99")  + "/"   +
                                                     STRING(DAY(LD_DTE),"99")    + "/"   +
                                                     STRING(YEAR(LD_DTE),"9999") 
                                DOCDET.Det_Section = LC_TYPE
                                DOCDET.DocType     = GC_STATION + "|ACL|" + LC_TYPE + "|" + LC_String + "|"
                                DOCDET.Det_Seq     = POLCOM.ENDORS_NO
                                DOCDET.Pol_SerNo   = POLCOM.POL_SERNO
                                DOCDET.Sub_SerNo   = SUBFYL.SUB_SERNO.

                                /*CREATE T-Temp.
                                ASSIGN T-Temp.Product = POLCOM.Product
                                       T-Temp.Policy  = POLCOM.Policy_No.*/
                        END.
                        ELSE
                            ASSIGN LL_SKIP = FALSE.
                    END.
                End.
            END.
            END.
      END.      
    END. /* if available smamvi */
END.
RUN InforcePolicies.
FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS GC_STATION + "|ACL|" NO-LOCK:
   IF DOCDET.Det_Section = "3-Inforce Policies" THEN NEXT.
   EXPORT STREAM DataStream DELIMITER ","            
                            DOCDET.DET_SECTION              
                            DOCDET.DET_Fld1    
                            DOCDET.DET_Fld2
                            DOCDET.DET_Fld3
                            DOCDET.DET_Fld4
                            ENTRY(1,DOCDET.DET_Fld5,"-")
                            ENTRY(2,DOCDET.DET_Fld5,"-")                            
                            DOCDET.DET_Fld6.
   ASSIGN LI_Nbr = LI_NBR + 1.                         
END. 

OUTPUT STREAM DataStream CLOSE.
MESSAGE  LC_TIME SKIP STRING(TIME,"hh:mm:ss").
IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "ROAD.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "ROAD.xls"
       cXLSCaption = "IMS.2 Road Assistance List"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

RUN SETPROGRESSBAR(0).

IF Prt_Details THEN DO:
    MESSAGE "Do you want to print the schedule details?" VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
         TITLE "Motor Assistance" UPDATE LL_WORK.
    IF LL_WORK THEN DO:
       ASSIGN
         Date1  = string(month(ld_date1))  + "/" + string(day(ld_date1))  + "/" + string(year(ld_date1))
         Date2  = string(month(ld_date2)) + "/" + string(day(ld_date2)) + "/" + string(year(ld_date2))
         LC_RepLib = {&REP_LIB}
         LC_RepName = {&REP_NAME}
         LC_Title = {&Rep_Desc}
         LC_OtherParameters = 'Premium = ' + Road_Premium:screen-value  + chr(10)  + 'Month = ' + cmbmonth:screen-value + ' ' + cmbyear:screen-value 
                               + CHR(10) + 'Flag = false' 
         LI_Copies = 0 /* Set to 0 to enable the user to choose */
         LC_FilterType = "O" /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
         LC_Filter = 'DOCDET.DOCTYPE BEGINS ' + '"' + GC_STATION + "|ACL|" + '"'
                     + 'and DOCDET.Det_Section <> ' + '"' + "3-Inforce Policies" + '"'.
       IF GL_DEVELOP THEN MESSAGE lc_filter.
       /* Call the report engine routine: */
       run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
    END.
END.

IF Prt_Summary THEN DO:
    MESSAGE "Do you want to print the summary letter?" VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
         TITLE "Motor Assistance" UPDATE LL_WORK.
    IF LL_WORK THEN DO:
       ASSIGN
         Date1  = string(month(ld_date1))  + "/" + string(day(ld_date1))  + "/" + string(year(ld_date1))
         Date2  = string(month(ld_date2)) + "/" + string(day(ld_date2)) + "/" + string(year(ld_date2))
         LC_RepLib = {&REP_LIB}
         LC_RepName = {&REP_NAME2}
         LC_Title = {&Rep_Desc}
         LC_OtherParameters = 'Premium = ' + Road_Premium:screen-value  + chr(10)  + 'Month = ' + cmbmonth:screen-value + ' ' + cmbyear:screen-value 
                               + CHR(10) + 'Flag = false' + CHR(10) + 'ATT = ' + lc_ATT + CHR(10) + 'MS = ' + lc_Company
         LI_Copies = 0 /* Set to 0 to enable the user to choose */
         LC_FilterType = "O" /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
         LC_Filter = 'DOCDET.DOCTYPE BEGINS ' + '"' + GC_STATION + "|ACL|" + '"'
                     + 'and DOCDET.Det_Section = ' + '"' + "3-Inforce Policies" + '"'.
       IF GL_DEVELOP THEN MESSAGE lc_filter.
       /* Call the report engine routine: */
       run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
    END.
END.

FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS GC_STATION + "|ACL|":
    DELETE DOCDET.
END.
/*FOR EACH T-Temp:
    DELETE T-Temp.
END.*/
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
   ASSIGN Hide_name    = ENTRY(1,CODES.Eng_Full) = "YES"
          Lc_Att       = ENTRY(2,CODES.Eng_Full)
          lc_Company   = ENTRY(3,CODES.Eng_Full)
          Prt_Summary  = ENTRY(4,CODES.Eng_Full) = "YES"
          Road_Premium = DECIMAL(ENTRY(5,CODES.Eng_Full))
          Prt_Details  = ENTRY(6,CODES.Eng_Full) = "YES".
   DISPLAY {&LIST-5} WITH FRAME Main-Dlg .
   IF Prt_Summary THEN
      assign lc_Att:sensitive     = prt_summary
             lc_Company:sensitive = prt_summary.       
END.
RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InforcePolicies Main-Dlg 
PROCEDURE InforcePolicies :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
MAIN-LOOP:
FOR EACH PRODUCT WHERE PRODUCT.TemplateCode = "AMI" NO-LOCK,
    EACH POLCOM WHERE POLCOM.Product     = PRODUCT.Product
                  AND POLCOM.Rec_Type    = "1"
                  AND POLCOM.Status_Code = "I"
                  AND POLCOM.Expiry > LD_Date1
                  AND POLCOM.Inception < LD_Date2 NO-LOCK,
        EACH SMAMVI WHERE SMAMVI.Pol_SerNo = POLCOM.Pol_SerNo
                      AND (SMAMVI.CoverType = "T" OR SMAMVI.CoverType = "C")
                      AND SMAMVI.SOSCover NO-LOCK,
        EACH PERSONS WHERE PERSONS.pin = POLCOM.InsPin NO-LOCK:
            PROCESS EVENTS.
            IF LL_Halted THEN DO:
               RUN ConfirmStop.
               IF LL_Halted THEN LEAVE MAIN-LOOP.
            END.
            RUN SETPROGRESSBAR(1).
            /*FIND T-Temp WHERE T-Temp.Product = POLCOM.Product
                          AND T-Temp.Policy  = POLCOM.Policy_No NO-ERROR.
            IF NOT AVAIL T-Temp THEN DO:*/
                CREATE DOCDET.
                ASSIGN DOCDET.Det_Fld1    = (IF hide_Name THEN "Insured " + STRING(PERSONS.PIN) ELSE PERSONS.Per_Title + " " + PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family) 
                       DOCDET.Det_Fld2    = SMAMVI.BrandName 
                       DOCDET.Det_Fld3    = SMAMVI.PlateNo 
                       DOCDET.Det_Fld4    = POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>>9"))
                       DOCDET.Det_Fld5    = STRING(MONTH(POLCOM.Inception),"99")  + "/"   +
                                            STRING(DAY(POLCOM.Inception),"99")    + "/"   +
                                            STRING(YEAR(POLCOM.Inception),"9999") + "-" + 
                                            STRING(MONTH(POLCOM.Expiry),"99")  + "/"   +
                                            STRING(DAY(POLCOM.Expiry),"99")    + "/"   +
                                            STRING(YEAR(POLCOM.Expiry),"9999") 
                       DOCDET.Det_Fld6    = STRING((DAY(LD_Date2) * Road_Premium) / 365, ">>>,>>9.999")
                       DOCDET.Det_Section = "3-Inforce Policies"
                       DOCDET.DocType     = GC_STATION + "|ACL|" + "3-Inforce Policies" + "|" + DOCDET.Det_Fld4 + "|"
                       DOCDET.Det_Seq     = POLCOM.ENDORS_NO
                       DOCDET.Pol_SerNo   = POLCOM.POL_SERNO
                       DOCDET.Sub_SerNo   = 0. 

                /*CREATE T-Temp.
                ASSIGN T-Temp.Product = POLCOM.Product
                       T-Temp.Policy  = POLCOM.Policy_No.
            END.  */
END.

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
ASSIGN CODES.Eng_Full = STRING(Hide_name,"YES/NO") + "," + lc_Att + "," + lc_Company + "," + 
                        STRING(Prt_summary,"YES/NO") + "," + STRING(Road_Premium,"999.99") + "," +
                        STRING(Prt_details,"YES/NO").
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   IF Road_Premium = 0 then do:
      message "Please enter a valid value for Road Assistance Premium !!".
      Apply "entry" to Road_premium.
      Return "ERROR".
   END.  

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

