&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

&SCOPED-DEFINE REP_NAME     "Cal-list"
&SCOPED-DEFINE REP_DESC     "Calendar Days Off"
&SCOPED-DEFINE REP_TABLE    holiday
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   220
&SCOPED-DEFINE PAGE_LENGTH  66
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "root\"
&SCOPED-DEFINE PROG_NAME    "R-Cal.W"
&SCOPED-DEFINE LC_TYPE      "CAL-R" + GC_STATION
&SCOPED-DEFINE REP_LIB      "insur\reports\Transaction.PRL"
&SCOPED-DEFINE REP_TEMP     "cal-list.PRN"

DEF VAR LL_Halted           AS LOG  NO-UNDO.
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LI_Work             AS INT  NO-UNDO.
DEF VAR LC_program          AS CHAR NO-UNDO.
DEF VAR LC_Report           AS CHAR NO-UNDO.
DEF VAR LC_filter           AS CHAR NO-UNDO.
DEF VAR LC_dayoff           AS CHAR NO-UNDO.
DEF VAR LC_fxoff            AS CHAR NO-UNDO.
DEF VAR lc_dayname          AS CHAR NO-UNDO.
DEF VAR lc_fxname           AS CHAR NO-UNDO.
DEF VAR LC_CUR              AS CHAR NO-UNDO.


/* Local Variable Definitions ---  */ 
DEF VAR I                   AS INT  NO-UNDO.
DEF VAR LI_NBR              AS INT  NO-UNDO.
DEF VAR LC_FileName         AS CHAR NO-UNDO.
DEF VAR LI_NbrSelected      AS INT  NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print ld_year CB_Cur Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS ld_year CB_Cur LC_Status 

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

DEFINE VARIABLE CB_Cur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 73.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_year AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 73.4 BY 2.86.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print AT ROW 3.14 COL 78.6 HELP
          "Generate Report"
     ld_year AT ROW 3.86 COL 14.2 COLON-ALIGNED AUTO-RETURN 
     CB_Cur AT ROW 3.86 COL 45 COLON-ALIGNED HELP
          "Select Corresponding Currency"
     Btn_Cancel AT ROW 4.71 COL 78.6
     LC_Status AT ROW 6.43 COL 2.6 NO-LABEL
     RECT-2 AT ROW 2.95 COL 2.8
     SPACE(17.40) SKIP(3.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Calendar Days Off"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

ASSIGN 
       CB_Cur:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "ALL,LBP,USD,EURO|*,01,02,29".

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       LC_Status:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "Press the Print Button to Start Generating the Report.".

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Calendar Days Off */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Calendar Days Off */
DO:
  /*apply "entry" to dFrom.*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Calendar Days Off */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Calendar Days Off */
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

   RUN SetProgressBar(0).

   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN Generate.

   ASSIGN Lc_Status:SCREEN-VALUE = "".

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


&Scoped-define SELF-NAME CB_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Cur Main-Dlg
ON VALUE-CHANGED OF CB_Cur IN FRAME Main-Dlg /* C/y */
DO:
   ASSIGN {&self-name}.
   {incl\getcombo.i LC_cur CB_Cur}.
   ASSIGN Btn_Print:LABEL  = "Print"
          LC_Status:SCREEN-VALUE = LC_Status:PRIVATE-DATA .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_year Main-Dlg
ON LEAVE OF ld_year IN FRAME Main-Dlg /* Year */
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN
      ASSIGN {&SELF-NAME}.
   ASSIGN Btn_Print:LABEL  = "Print"
          LC_Status:SCREEN-VALUE = LC_Status:PRIVATE-DATA .

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_year Main-Dlg
ON RETURN OF ld_year IN FRAME Main-Dlg /* Year */
DO:
  ASSIGN {&SELF-NAME}.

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

   ASSIGN ld_year = year(TODAY).
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
 
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.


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
  DISPLAY ld_year CB_Cur LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print ld_year CB_Cur Btn_Cancel 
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
DO WITH FRAME main-dlg:
FOR EACH Docdet WHERE Docdet.DocType  = {&LC_TYPE}:
    DELETE Docdet.
END.
For each Currency WHERE Can-do(lc_cur,currency.cur_code)  NO-LOCK,
    each Holiday  WHERE Holiday.cur_code      = currency.Cur_Code 
                    AND year(Holiday.h_date)  = ld_year   NO-LOCK
    break by Holiday.Cur_Code
          BY Holiday.h_date:

    ASSIGN LC_dayname = ""
           LC_fxname  = "".
    IF LAST-OF(Holiday.Cur_Code) THEN DO: 
       RUN Get_dayoff.
    END.

    Create Docdet.
    Assign Docdet.DocType      = {&LC_TYPE}
           Docdet.Pol_SerNo    = 0
           Docdet.Sub_SerNo    = 0
           Docdet.Det_Section  = currency.cur_code 
           Docdet.Det_Type     = ""
           Docdet.Det_Seq      = 0
           Docdet.Det_Fld1     = string(holiday.h_date,"99/99/9999")
           Docdet.Det_fld2     = holiday.h_desc 
           Docdet.Det_fld3     = Currency.cur_desc
           Docdet.Det_Fld4     = LC_dayname
           Docdet.Det_Fld5     = LC_fxname 
           Docdet.Det_Fld6     = (IF holiday.h_fixed THEN "Yes" ELSE "No").

END.

    ASSIGN LC_Program = {&Rep_Lib}
           LC_Report  = "Calendar"
           LC_Filter  = "DOCDET.DocType = '" + {&LC_Type} + "'".

       /* Call Report Engine Here */
       IF GL_NetWork THEN DO:
          RUN util\R-Print.w (LC_Program,    /* Library Name */
                              LC_Report,     /* Report Name */
                             "Calendar Printing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */
       END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_dayoff Main-Dlg 
PROCEDURE Get_dayoff :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR lc_daylist AS CHAR FORMAT "x(9)" 
                INIT "Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday".
DEF VAR li_daynum  AS INT NO-UNDO.
ASSIGN lc_dayname = ""
       lc_fxname = "".
DO li_work = 1 TO NUM-ENTRIES(currency.cur_dayoff):
   li_daynum = int(ENTRY(li_work,currency.cur_dayoff)).
   ASSIGN lc_dayname = lc_dayname + "," + ENTRY(li_daynum,lc_daylist).
END.
DO li_work = 1 TO NUM-ENTRIES(currency.cur_fxoff):
   li_daynum = int(ENTRY(li_work,currency.cur_fxoff)).
   ASSIGN lc_fxname = lc_fxname + "," + ENTRY(li_daynum,lc_daylist).
END.
ASSIGN lc_dayname = SUBSTR(lc_dayname,2)
       lc_fxname  = SUBSTR(lc_fxname,2).
IF LC_dayname = ""  THEN 
   ASSIGN  LC_dayname = "N/A".

IF LC_fxname = ""  THEN 
   ASSIGN  LC_fxname = "N/A".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Dlg 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_desc AS CHAR NO-UNDO.
DEF VAR LC_code AS CHAR NO-UNDO.
DO WITH FRAME MAIN-DLG:
   ASSIGN LC_desc = ""
          LC_code = "".
   FOR EACH currency NO-LOCK:
       ASSIGN LC_desc = LC_desc + "," + currency.cur_short
              LC_code = LC_code + "," + currency.cur_code.

   END.

   ASSIGN cb_cur:PRIVATE-DATA = "All" + LC_desc + "|*" + LC_code
          LC_cur = "*"
          {incl\inicombo.i CB_Cur}
          {incl\Setcombo.i lc_cur CB_Cur}.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PB_NRecords                 AS INT.
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

