&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-dlg 
/*------------------------------------------------------------------------

         File: acc\reports\R-UnpCol.w
  Description: Prints reports based on the persons pins.
       Author: Wassim El-DEEK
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

&SCOPED-DEFINE REP_NAME     "Unpaid_By_Agent_rsp"
&SCOPED-DEFINE REP_DESC     "Unpaid Collector"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-UNPCOL.W"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_Work             AS CHAR         NO-UNDO.
def var LC_Return           as Char         no-undo.
DEF VAR LC_Mois             AS CHAR         no-undo.
DEF VAR LI_Mois             AS INT          no-undo.
DEF VAR LC_DocNo            AS INT          NO-UNDO.


/* Local Variable Definitions ---                                       */
DEF VAR LC_LocType          AS CHAR NO-UNDO.
DEF VAR LC_UNPAIDDESC       AS CHAR NO-UNDO.
DEF VAR LC_AGTPIN           AS INT  NO-UNDO.
DEF VAR PB_NRecords         AS INT  NO-UNDO.
DEF VAR LC_ExpRefer         AS CHAR NO-UNDO INIT "RSP#".

DEFINE VARIABLE ColPin as integer no-undo.
define variable MyTitle as char no-undo.
    DEF VAR FL_FROM             AS DATE NO-UNDO.
    DEF VAR FL_TO               AS DATE NO-UNDO.

    DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
    DEF VAR LC_RepName          AS CHAR     NO-UNDO.
    DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
    DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
    DEF VAR LC_TITLE            AS CHAR     NO-UNDO.
    DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
    DEF VAR LI_Copies           AS INT      NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-STATEMENT
FIELD T-Code         AS CHAR 
FIELD T-Pin          AS INT 
FIELD T-Date         AS DATE
FIELD T-TransName    AS CHAR
FIELD T-Refer        AS CHAR 
FIELD T-Total        AS DEC
FIELD T-Cur          AS CHAR
FIELD T-Cur-Desc     AS CHAR
FIELD T-Desc         AS CHAR
FIELD T-DocNo        AS INT
INDEX I-INDEX        IS PRIMARY
      T-Code         ASCENDING
      T-Pin          ASCENDING
      T-Cur          ASCENDING
      T-Date         ASCENDING
      T-Refer        ASCENDING
      T-DocNo        ASCENDING
INDEX BY_PIN
      T-Pin          ASCENDING
      T-Cur          ASCENDING
      T-Date         ASCENDING      
      T-Refer        ASCENDING
      T-DocNo        ASCENDING
INDEX BY_DOCNO
      T-Pin          ASCENDING
      T-Cur          ASCENDING
      T-DocNo        ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS FL-CODE Btn_Print Rs_Date CmbMnt2 CmbY2 ~
CmbMnt3 CmbY3 Btn_Statement Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FL_Desc FL-CODE Rs_Date CmbMnt2 CmbY2 ~
CmbMnt3 CmbY3 CmbMnt1 CmbY1 Lc_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "&Cancel" 
     SIZE 17.2 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print AUTO-GO 
     LABEL "&Print" 
     SIZE 16.8 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Statement AUTO-GO 
     LABEL "&Statement" 
     SIZE 16.8 BY 1.14.

DEFINE VARIABLE CmbMnt1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMnt2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMnt3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 11.4 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 11.4 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 10.2 BY 1 NO-UNDO.

DEFINE VARIABLE FL-CODE AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1 NO-UNDO.

DEFINE VARIABLE FL_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 82.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE Lc_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 85.6 BY 1.24
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE Rs_Date AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "From", 2,
"As At", 1
     SIZE 12 BY 2.43
     FGCOLOR 9  NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.8 BY 2.62.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.6 BY 4.62.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-dlg
     FL_Desc AT ROW 2.38 COL 16.8 NO-LABEL
     FL-CODE AT ROW 2.43 COL 3.2 NO-LABEL
     Btn_Print AT ROW 4.67 COL 86.8
     Rs_Date AT ROW 5.43 COL 1.8 NO-LABEL
     CmbMnt2 AT ROW 5.43 COL 14 COLON-ALIGNED NO-LABEL
     CmbY2 AT ROW 5.43 COL 31.2 COLON-ALIGNED NO-LABEL
     CmbMnt3 AT ROW 5.48 COL 53.6 COLON-ALIGNED NO-LABEL
     CmbY3 AT ROW 5.48 COL 71 COLON-ALIGNED NO-LABEL
     Btn_Statement AT ROW 6.43 COL 86.8
     CmbMnt1 AT ROW 6.76 COL 14 COLON-ALIGNED NO-LABEL
     CmbY1 AT ROW 6.76 COL 31 COLON-ALIGNED NO-LABEL
     Btn_Cancel AT ROW 8.14 COL 86.6
     Lc_Status AT ROW 10.19 COL 1.8 NO-LABEL
     " Agent" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 1.33 COL 2.6
     RECT-10 AT ROW 1.67 COL 1.4
     " Date Options" VIEW-AS TEXT
          SIZE 14.4 BY .62 AT ROW 4.38 COL 2.6
     RECT-9 AT ROW 4.71 COL 1.4
     "To:" VIEW-AS TEXT
          SIZE 4.8 BY .62 AT ROW 5.62 COL 47.2
          FGCOLOR 9 
     SPACE(54.59) SKIP(5.75)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Unpaid Bordereau by Agent"
         DEFAULT-BUTTON Btn_Statement CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-dlg
                                                                        */
ASSIGN 
       FRAME Main-dlg:SCROLLABLE       = FALSE
       FRAME Main-dlg:HIDDEN           = TRUE.

/* SETTINGS FOR COMBO-BOX CmbMnt1 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CmbY1 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FL-CODE IN FRAME Main-dlg
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN FL_Desc IN FRAME Main-dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN Lc_Status IN FRAME Main-dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-dlg Main-dlg
ON END-ERROR OF FRAME Main-dlg /* Unpaid Bordereau by Agent */
DO:
  Return no-apply.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-dlg Main-dlg
ON WINDOW-CLOSE OF FRAME Main-dlg /* Unpaid Bordereau by Agent */
DO:
  /*APPLY "END-ERROR":U TO SELF.*/
  RETURN NO-APPLY.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-dlg
ON CHOOSE OF Btn_Print IN FRAME Main-dlg /* Print */
DO:
  RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN Generate.
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint...".
    /*APPLY "ENTRY" TO BTN_CANCEL.*/
    RUN SysLog IN DQ-LIB1 (LC_Work).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Statement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Statement Main-dlg
ON CHOOSE OF Btn_Statement IN FRAME Main-dlg /* Statement */
DO:
  RUN DELETESTAT.
  RUN ValidateForm.
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  RUN PrintDoc.
  ASSIGN Lc_Status:SCREEN-VALUE = "".
  ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Statement:LABEL  = "Re-Statement...".
          Btn_Print:LABEL  = "Reprint...".
   RUN SysLog IN DQ-LIB1 (LC_Work).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FL-CODE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-CODE Main-dlg
ON HELP OF FL-CODE IN FRAME Main-dlg
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_PinName
  &SCOPED-DEFINE DISPLAY-MSG       no
  
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LC_LAST   AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LC_LAST             = SELF:SCREEN-VALUE.
        /* LL_WORK = no.   */
  run Help\Agents.w(true, Input-output Lc_Return).
  
  IF LC_RETURN <> "" AND LC_LAST <> LC_RETURN THEN DO:
     ASSIGN self:SCREEN-VALUE = ENTRY(1,LC_RETURN).
     ASSIGN FL_Desc:SCREEN-VALUE = ENTRY(2,LC_RETURN).
  END.
  
  APPLY "ENTRY" TO SELF.
  

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-CODE Main-dlg
ON LEAVE OF FL-CODE IN FRAME Main-dlg
DO:
    assign {&self-name}.
  if trim(FL-Code) <> "" then do:
      find AGENTS where AGENTS.Agt_Code = trim(FL-Code:screen-value) no-lock no-error.
      if not available AGENTS then do:
             message "Agent Code Not Found !" view-as alert-box error.
             apply "help" to self.
             return no-apply.
      end.
      else do:
            assign ColPin = AGENTS.PIN.
            find Persons where Persons.Pin = ColPin.
            assign FL_Desc:screen-value = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
      end.
   end.
   else 
      assign FL_Desc:screen-value = "All Agents".
     

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-CODE Main-dlg
ON RETURN OF FL-CODE IN FRAME Main-dlg
DO:
  assign {&self-name}.
  if trim(FL-Code) <> "" then do:
      find AGENTS where AGENTS.Agt_Code = trim(FL-Code:screen-value) no-lock no-error.
      if not available AGENTS then do:
             message "Agent Code Not Found !" view-as alert-box error.
             apply "help" to self.
             return no-apply.
      end.
      else do:
            assign ColPin = AGENTS.PIN.
            find Persons where Persons.Pin = ColPin.
            assign FL_Desc:screen-value = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
      end.
   end.
   else 
      assign FL_Desc:screen-value = "All Agents".


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rs_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rs_Date Main-dlg
ON VALUE-CHANGED OF Rs_Date IN FRAME Main-dlg
DO:
    Assign {&self-name}.
    If Rs_Date = 2 then Do:
        Assign CmbMnt2:sensitive = yes
               CmbMnt3:sensitive = yes
               CmbY2:sensitive   = yes
               CmbY3:sensitive   = yes
               CmbMnt1:sensitive = no
               CmbY1:sensitive   = no.
               
    End.
    Else Do:
        Assign CmbMnt2:sensitive   = no
               CmbMnt3:sensitive   = no
               CmbY2:sensitive   = no
               CmbY3:sensitive   = no
               CmbMnt1:sensitive = yes
               CmbY1:sensitive   = yes.
    End.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-dlg 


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
   Run Init.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE deletestat Main-dlg 
PROCEDURE deletestat :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  FOR EACH T-STATEMENT:
      DELETE T-STATEMENT.
  END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-dlg _DEFAULT-DISABLE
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
  HIDE FRAME Main-dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-dlg _DEFAULT-ENABLE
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
  DISPLAY FL_Desc FL-CODE Rs_Date CmbMnt2 CmbY2 CmbMnt3 CmbY3 CmbMnt1 CmbY1 
          Lc_Status 
      WITH FRAME Main-dlg.
  ENABLE FL-CODE Btn_Print Rs_Date CmbMnt2 CmbY2 CmbMnt3 CmbY3 Btn_Statement 
         Btn_Cancel 
      WITH FRAME Main-dlg.
  VIEW FRAME Main-dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR ScrD1           AS CHAR NO-UNDO.
DEF VAR ScrD2           AS CHAR NO-UNDO.
DEF VAR D1rsp           AS CHAR NO-UNDO.
DEF VAR D2rsp           AS CHAR NO-UNDO. 
DEF VAR ScrD1rsp        AS CHAR NO-UNDO.
DEF VAR ScrD2rsp        AS CHAR NO-UNDO. 

DEF VAR X               AS CHAR NO-UNDO.
DEF VAR Y               AS DATE NO-UNDO.
DEF VAR D1              AS CHAR NO-UNDO.
DEF VAR D2              AS CHAR NO-UNDO.
DEF VAR PDays           AS INT  NO-UNDO.


DO WITH FRAME {&frame-name}:
    /* Set the report parameters: */
ASSIGN myTitle = "Unpaid Balances".
Assign rs_Date FL-CODE.       


   IF FL-CODE <> "" THEN DO:           
      FOR EACH AGENTS WHERE AGENTS.Agt_Code    = TRIM(FL-CODE) NO-LOCK:
                IF AVAILABLE AGENTS THEN 
                    ASSIGN  PDays         = AGENTS.PaymentDays.
                ELSE
                    ASSIGN  PDays         = 0.
       END.
    END.
    ELSE DO:
         ASSIGN  PDays = 0.
    END.

    ASSIGN LC_RepLib  = {&REP_LIB}
           LC_RepName = {&REP_NAME}
           LC_Title   = {&Rep_Desc}
           LI_Copies  = 0. /* Set to 0 to enable the user to choose */
    IF TRIM(FL-Code) = "" then do:
             assign LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
                    LC_Filter     = 'UNPAID.Prm_Status >= "U"' + 
                                    ' AND UNPAID.Agt_Code <> ""' . 
    END.
    ELSE do:
          ASSIGN   LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
                   LC_Filter     = 'UNPAID.Prm_Status >= "U" AND ' + 
                                   'UNPAID.Agt_Code = "' + TRIM(FL-Code) + '"'.
    END.     

    Run lib\lastdate.p (cmbmnt3:lookup(cmbmnt3:screen-value),input integer(cmby3:screen-value), output Y).

    If RS_Date = 2 then DO:
       Assign   D1rsp = STRING(DATE(int(cmbMnt2:lookup(cmbMnt2:screen-value)),01,INT(cmby2:screen-value)),"99/99/9999")
                D2rsp = STRING(DATE(int(cmbMnt3:lookup(cmbMnt3:screen-value)),DAY(y),INT(cmby3:screen-value)),"99/99/9999")   
                D1rsp = SUBSTRING(D1rsp,4,2) + "/" + SUBSTRING(D1rsp,1,2) + "/" + SUBSTRING(D1rsp,7,4) 
                D2rsp = SUBSTRING(D2rsp,4,2) + "/" + SUBSTRING(D2rsp,1,2) + "/" + SUBSTRING(D2rsp,7,4)
                ScrD1rsp = "01/" + string(cmbMnt2:lookup(cmbMnt2:screen-value),"99") + "/" + (cmby2:screen-value)
                ScrD2rsp = string(Day(y),"99") + "/" + string(cmbMnt3:lookup(cmbMnt3:screen-value),"99") + "/" + (cmby3:screen-value)

                D1 = STRING(DATE(int(cmbMnt2:lookup(cmbMnt2:screen-value)),01,INT(cmby2:screen-value)) - pDays,"99/99/9999")
                D2 = STRING(DATE(int(cmbMnt3:lookup(cmbMnt3:screen-value)),DAY(y),INT(cmby3:screen-value)) - PDays,"99/99/9999")
                D1 = SUBSTRING(D1,1,2) + "/" + SUBSTRING(D1,4,2) + "/" + SUBSTRING(D1,7,4) 
                D2 = SUBSTRING(D2,1,2) + "/" + SUBSTRING(D2,4,2) + "/" + SUBSTRING(D2,7,4)
                FL_FROM = DATE(D1)
                FL_TO   = DATE(D2)
                ScrD1 = STRING(FL_FROM,"99/99/9999")
                ScrD2 = STRING(FL_TO,"99/99/9999")
/*                ScrD1 = "01/" + string(cmbMnt2:lookup(cmbMnt2:screen-value),"99") + "/" + (cmby2:screen-value)
               
                ScrD2 = string(Day(y),"99") + "/" + string(cmbMnt3:lookup(cmbMnt3:screen-value),"99") + "/" + (cmby3:screen-value) */
             
                x  = ' AND UNPAID.DueDate >= ' + D1 
                   + ' And UNPAID.DueDate <= ' + ScrD2rsp.
                   
                 /* message D1rsp D2rsp ScrD1rsp ScrD2rsp.
                    message d1 d2.*/
    END.
        
    Else Do: 
        Run lib\lastdate.p (cmbmnt1:lookup(cmbmnt1:screen-value),input integer(cmby1:screen-value), output Y).
        Assign D1rsp = STRING(DATE(int(cmbMnt1:lookup(cmbMnt1:screen-value)),DAY(y),INT(cmby1:screen-value)),"99/99/9999")   
               D1rsp = SUBSTRING(D1rsp,4,2) + "/" + SUBSTRING(D1rsp,1,2) + "/" + SUBSTRING(D1rsp,7,4) 
               ScrD1rsp = string(Day(y),"99") + "/" + string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + (cmby1:screen-value)
               ScrD1rsp = ""
               
               D1    = STRING(DATE(int(cmbMnt1:lookup(cmbMnt1:screen-value)),DAY(Y),INT(cmby1:screen-value)) - pDays)
               D1    = SUBSTRING(D1,4,2) + "/" + SUBSTRING(D1,1,2) + "/" + SUBSTRING(D1,7,4)
               ScrD1 = string(day(y),"99") + "/" +  string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + (cmby1:screen-value)
               ScrD2 = ""
               
               x     = ' AND UNPAID.DueDate <= ' + ScrD1.
    End. 
    Assign Lc_Filter = LC_Filter + x
           LC_OtherParameters = 'myTitle = ' + myTitle + chr(10) + "Date1 = " + ScrD1 + CHR(10) + "Date2 = " + ScrD2 + CHR(10)                    
                                                        + "Date1rsp = " + ScrD1rsp + CHR(10) + "Date2rsp = " + ScrD2rsp. 
     IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter SKIP
               " - OtherParameters:" LC_OtherParameters. 
    END.


    run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Init Main-dlg 
PROCEDURE Init :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:

   lc_mois = "".
/*   do li_mois = 1 to month(today) :*/
   do li_mois = 1 to 12 :
      lc_mois = lc_mois + "," + entry(li_mois, 
                "January,February,March,April,May,June,July,August,September,October,November,December",
                ",").
   end.
   lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".
/*   lc_mois = (if month(today) = 1 then "January,February,March,April,May,June,July,August,September,October,November,December"
                                  else substring(lc_mois,2)). */
    
   Assign CmbMnt1:list-items = LC_Mois
          CmbMnt2:list-items = LC_Mois
          CmbMnt3:list-items = Lc_Mois.
/*   IF month(today) = 1 then 
      ASSIGN CmbY1:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbY2:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbY3:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3).
   ELSE */            
      ASSIGN CmbY1:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbY2:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbY3:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3).
          
   Assign Cmbmnt1:screen-value = Cmbmnt1:entry (1)
          Cmby1:screen-value  = Cmby1:entry (1)          
          Cmbmnt2:screen-value = (IF Month(today) = 1 THEN Cmbmnt1:entry (12) ELSE Cmbmnt1:entry (MONTH(today)))
          Cmby2:screen-value  = Cmby1:entry (1)
          Cmbmnt3:screen-value = (IF Month(today) = 1 THEN Cmbmnt1:entry (12) ELSE Cmbmnt1:entry (MONTH(today)))
          Cmby3:screen-value  = Cmby1:entry (1).   
   
END.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDoc Main-dlg 
PROCEDURE PrintDoc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME {&frame-name}:
 
    DEFINE BUFFER PAYABLE FOR INVOICES.
    DEFINE BUFFER RECEIVABLE FOR INVOICES.
    DEFINE BUFFER INVOICER FOR CODES.
    DEFINE BUFFER INVOICEP FOR CODES.
    DEFINE BUFFER PERSONSBANKS FOR PERSONS.
    DEFINE BUFFER CFLOWCUR FOR CURRENCY.
&SCOPED-DEFINE REP_NAME     "Statagt"

    DEF VAR C_TEXT              AS CHAR     NO-UNDO.
    DEF VAR LC_XX               AS CHAR     NO-UNDO.
    DEF VAR LC_TOTAL_ACCUM      AS DEC      NO-UNDO.
    DEF VAR LC_TOTAL_ZERO       AS DEC      NO-UNDO.    
    DEF VAR DATE1               AS CHAR     NO-UNDO.
    DEF VAR DATE2               AS CHAR     NO-UNDO.
    DEF VAR myTitle             AS CHAR     NO-UNDO.
    DEF VAR ScrD1               AS CHAR     NO-UNDO.
    DEF VAR ScrD2               AS CHAR     NO-UNDO. 
    DEF VAR X                   AS CHAR     NO-UNDO.
    DEF VAR Y                   AS DATE     NO-UNDO.
    DEF VAR D1                  AS CHAR     NO-UNDO.
    DEF VAR D2                  AS CHAR     NO-UNDO.
    Assign rs_Date.       
    
     Run lib\lastdate.p (cmbmnt3:lookup(cmbmnt3:screen-value),input integer(cmby3:screen-value), output Y).
     
     If RS_Date = 2 then Assign D1  = string(cmbMnt2:lookup(cmbMnt2:screen-value),"99") + "/" + "01/" + (cmby2:screen-value)
                                D2  = string(cmbMnt3:lookup(cmbMnt3:screen-value),"99") + "/" 
                                           + string(DAy(y),"99") + "/" + (cmby3:screen-value)
                                /* x          = ' AND UNPAID.DueDate >= ' + D1 + ' And UNPAID.DueDate <= ' + D2 */
                                ScrD1      = "01/" + string(cmbMnt2:lookup(cmbMnt2:screen-value),"99") + "/" + (cmby2:screen-value)
                                ScrD2      = string(Day(y),"99") + "/" + string(cmbMnt3:lookup(cmbMnt3:screen-value),"99") + "/" + (cmby3:screen-value).
    ASSIGN FL_FROM = DATE(ScrD1)
           FL_TO   = DATE(ScrD2).
    /* agent */
    FOR EACH AGENTS WHERE AGENTS.AGT_CODE = FL-CODE NO-LOCK,
        EACH UNPAID WHERE UNPAID.PIN = AGENTS.PIN 
                     AND ((UNPAID.DueDate >= FL_FROM AND UNPAID.DueDate <= FL_TO) 
                      OR (UNPAID.PRM_STATUS <> "P" AND UNPAID.PRM_STATUS <> "C" AND UNPAID.DueDate <= FL_TO)
                      OR (UNPAID.PRM_STATUS = "P" AND UNPAID.DueDATE <= FL_TO AND UNPAID.PAIDDATE >= FL_FROM))
                             NO-LOCK,
        EACH CURRENCY OF UNPAID NO-LOCK,                     
        EACH CODES WHERE UNPAID.REFERCODE = CODES.CODE 
                     AND CODES.TBL_NAME   = "_UNPAID-REFER-CODE" NO-LOCK: 
        ASSIGN LC_unpaidDesc = ""
               LC_AGTPIN = AGENTS.PIN.
       IF LOOKUP(UNPAID.ReferCode,LC_Exprefer) <= 0 THEN DO:
          CREATE T-STATEMENT.
          ASSIGN T-Code      = AGENTS.AGT_CODE
                 T-Pin       = LC_AGTPIN
                 T-Date      = UNPAID.DUEDATE
                 T-TransName = CODES.ENG_FULL
                 T-Total     = UNPAID.TOTALFC
                 T-Refer     = UNPAID.ReferCode + "/" + STRING(UNPAID.ReferNo)
                 T-Cur-Desc  = CURRENCY.Cur_Desc
                 T-Cur       = CURRENCY.CUR_SHORT
                 T-DocNo     = 0.

            END.   
       IF LOOKUP("CLAIMS",CODES.FRN_FULL,"|") > 0 THEN DO:
            FIND CLAIMDET WHERE CLAIMDET.CLAIMSERIAL = UNPAID.SERIALNO NO-LOCK NO-ERROR.
            FIND FIRST CLAIMS OF CLAIMDET NO-LOCK NO-ERROR.
            IF AVAILABLE CLAIMDET THEN DO:
                ASSIGN T-Desc = "Claim: " + CLAIMS.SUB_JOURNAL + "/" + STRING(CLAIMS.ClaimYear)
                       T-Desc = T-Desc + "/" + STRING(CLAIMS.CLAIMNO)
                       T-Desc = T-Desc + " Policy No: " + CLAIMS.PRODUCT + "/" + STRING(CLAIMS.POLICY_NO)
                       T-Desc = T-Desc + " Occured On: " + STRING(CLAIMS.DATEOCCURED)
                       T-Desc = T-Desc + " Claimant: " + CLAIMS.CLAIMANT
                       LC_unpaidDesc = "Claim: " + CLAIMS.SUB_JOURNAL + "/" + STRING(CLAIMS.ClaimYear) + "/" + STRING(CLAIMS.CLAIMNO) + " Policy No: " + CLAIMS.PRODUCT + "/" + STRING(CLAIMS.POLICY_NO).
            END.
        END.
         ELSE IF (LOOKUP("RECEIV-PREMIUMS",CODES.FRN_FULL,"|") > 0 
              OR LOOKUP("REFUND-PREMIUM",CODES.FRN_FULL,"|") > 0) 
                    AND LOOKUP(UNPAID.ReferCode,LC_Exprefer) <= 0  THEN DO:
            FIND POLCOM WHERE POLCOM.Pol_SerNo = UNPAID.REFERNO NO-LOCK NO-ERROR.
            FIND SUBFYL WHERE SUBFYL.SUB_SERNO = UNPAID.SERIALNO NO-LOCK NO-ERROR.
            IF AVAILABLE POLCOM AND AVAILABLE SUBFYL THEN DO:
                ASSIGN T-Desc = "Policy No: " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO)
                       T-Desc = T-Desc + (IF SUBFYL.Endors_NO > 0  THEN " Endorsement: " + STRING(SUBFYL.ENDORS_NO) ELSE "")
                       T-Desc = T-Desc + " From: " + STRING(SUBFYL.Inception) + (IF SUBFYL.Expiry <> ? THEN " To: " + STRING(SUBFYL.Expiry) ELSE "")
                       T-Desc = T-Desc + " Holder: " + POLCOM.POLICYNAME
                       LC_unpaidDesc = "Premium on Policy No:" + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO) + (IF SUBFYL.Endors_NO > 0  THEN " Endorsement: " + STRING(SUBFYL.ENDORS_NO) ELSE "").
                   IF (UNPAID.AddDiscountFC + UNPAID.DISCOUNT) > 0 THEN DO:
                       CREATE T-STATEMENT.
                       ASSIGN T-Code      = AGENTS.AGT_CODE 
                              T-Pin       = LC_AGTPIN 
                              T-Date      = UNPAID.DUEDATE
                              T-TransName = "DISCOUNT"
                              T-Total     = -1 * (UNPAID.DISCOUNT + UNPAID.ADDDISCOUNTFC)
                              T-Refer     = UNPAID.ReferCode + "/" + STRING(UNPAID.ReferNo)
                              T-Cur-Desc  = CURRENCY.Cur_Desc
                              T-Cur       = CURRENCY.CUR_SHORT
                              T-DocNo     = 0.

                        IF UNPAID.DISCOUNT <> 0 THEN 
                           ASSIGN T-TransName = "Discount".
                        IF UNPAID.ADDDISCOUNTFC <> 0 THEN     
                           ASSIGN T-TransName = "Settlement Discount".
                            
                        ASSIGN T-Desc        = "Policy No: " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO)
                               T-Desc        = T-Desc + (IF SUBFYL.Endors_NO > 0  THEN " Endorsement: " + STRING(SUBFYL.ENDORS_NO) ELSE "")
                               T-Desc        = T-Desc + " From: " + STRING(SUBFYL.Inception) + (IF SUBFYL.Expiry <> ? THEN " To: " + STRING(SUBFYL.Expiry) ELSE "")
                               T-Desc        = T-Desc + " Holder: " + POLCOM.POLICYNAME.
                   END.       
             END.
        END. 
        ELSE IF LOOKUP("RECEIVABLE-OTHERS",CODES.FRN_FULL,"|") > 0 
              AND UNPAID.TOTALLC <> 0 
              AND PRM_STATUS <> "C" THEN DO:
            FIND RECEIVABLE WHERE RECEIVABLE.SERIALNO = UNPAID.SERIALNO 
                              AND RECEIVABLE.INVTYPE  = "R" NO-LOCK NO-ERROR.
            FIND INVOICER WHERE INVOICER.TBL_NAME = "_INV-REFER-R"
                            AND INVOICER.CODE = RECEIVABLE.REFERCODE NO-LOCK NO-ERROR.
            IF AVAILABLE RECEIVABLE AND AVAILABLE INVOICER THEN DO:
                ASSIGN T-Desc = "Ref: " + RECEIVABLE.REFERENCE
                       T-Desc = T-Desc + " " + INVOICER.ENG_FULL
                       T-Desc = T-Desc + " Description: " + RECEIVABLE.INVDESC
                       LC_unpaidDesc = INVOICER.ENG_FULL + " Ref: " + RECEIVABLE.REFERENCE + " Date: " + STRING(RECEIVABLE.INVDATE).
            END.
        END.
        ELSE IF LOOKUP("PAYABLE-OTHERS",CODES.FRN_FULL,"|") > 0 
              AND UNPAID.TOTALLC <> 0 
              AND PRM_STATUS <> "C" THEN DO:

            FIND PAYABLE WHERE PAYABLE.SERIALNO = UNPAID.SERIALNO 
                          AND PAYABLE.INVTYPE  = "P" NO-LOCK NO-ERROR.
            FIND INVOICEP WHERE INVOICEP.TBL_NAME = "_INV-REFER-P"
                            AND INVOICEP.CODE = PAYABLE.REFERCODE NO-LOCK NO-ERROR.
            IF AVAILABLE PAYABLE AND AVAILABLE INVOICEP THEN DO:
                ASSIGN T-Desc = "Ref: " + PAYABLE.REFERENCE
                       T-Desc = T-Desc + " " + INVOICEP.ENG_FULL
                       T-Desc = T-Desc + " Description: " + PAYABLE.INVDESC
                       LC_unpaidDesc = INVOICEP.ENG_FULL + " Ref: " + PAYABLE.REFERENCE + " Date: " + STRING(PAYABLE.INVDATE).
            END.  
        END.            

        ELSE IF LOOKUP("ARRHES-POL",CODES.FRN_FULL,"|") > 0 
                AND UNPAID.TOTALLC <> 0 
                AND (PRM_STATUS <> "C")  THEN DO:
                IF TRIM(UNPAID.Product) = "" THEN
                                ASSIGN T-Desc        = "Down Payment on " + 
                                       PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
                                       + " [" + trim(String(UNPAID.PIN,">>>>>>>9")) + "]"
                                       + (IF PRM_STATUS = "W" THEN " (WAITING)" ELSE "")
                                       LC_unpaidDesc = "SKIP-".
                IF UNPAID.Product <> "" THEN FIND FIRST PRODUCT OF UNPAID NO-LOCK NO-ERROR.
                IF AVAILABLE PRODUCT THEN DO:
                    ASSIGN T-Desc        = "Down Payment on " + PRODUCT.Prod_Desc
                                           + (IF PRM_STATUS = "W" THEN " (WAITING)" ELSE "")
                           LC_unpaidDesc = "SKIP-".
                END.
        END. 
        IF UNPAID.TOTALLC <> 0 AND PRM_STATUS <> "C" THEN DO:
            FOR EACH CFLOWSTL OF UNPAID NO-LOCK,
                EACH CFLOWTRN OF CFLOWSTL WHERE CFLOWTRN.CFDate <= FL_TO NO-LOCK,
                EACH CFLOWDET OF CFLOWTRN NO-LOCK,
                EACH CFLOWCUR OF CFLOWTRN NO-LOCK:
                  IF (NOT(LC_unpaidDesc = "SKIP-" AND UNPAID.DUEDATE = CFLOWTRN.CFDATE 
                      AND UNPAID.TOTALFC = -1 * CFLOWSTL.FCPAID)    
                      AND CFLOWSTL.FCPAID <> 0 
                      AND CFLOWDET.CFStatus <> "5"  AND CFLOWDET.CFStatus <> "C") THEN DO:
              CREATE T-STATEMENT.
                ASSIGN T-Code      = AGENTS.AGT_CODE
                       T-PIN       = LC_AGTPIN
                       T-Date      = CFLOWTRN.CFDate.
                ASSIGN T-TransName = (IF CFLOWSTL.FCPaid > 0 THEN "SETTLEMENT" ELSE "PAYMENT")
                       T-Total     = -1 * CFLOWSTL.FCPaid
                       T-Refer     = CFLOWSTL.ReferCode + "/" + STRING(CFLOWSTL.SerialNo)
                       T-Cur-Desc  = CURRENCY.Cur_Desc
                       T-Cur       = CURRENCY.CUR_SHORT
                       T-DocNo     = 0.

                IF CFLOWTRN.Cur_Code <> unpaid.cur_code and CFLOWTRN.OCAmount <> CFLOWSTL.FCPAID THEN       
                    ASSIGN T-Desc =  "Operation Amount: " + STRING(absolute(CFLOWTRN.OCAmount)) + " " + cflowcur.CUR_SHORT + "Paid ".
                    IF CFLOWTRN.CFMode = "K" THEN DO:
                       C_TEXT = "BY CHECK".
                       FIND PERSONSBANKS WHERE PERSONSBANKS.PIN = CFLOWDET.DRAWEE NO-LOCK NO-ERROR.
                       IF AVAILABLE PERSONSBANKS THEN 
                          T-Desc = T-Desc + "by Check No: " + CFLOWDET.ChkNo 
                                          + " / " + PersonsBanks.Maiden.
                          IF  UNPAID.PRM_STATUS = "W" THEN T-Desc = T-Desc + " (WAITING) ".
                       END.
                    ELSE IF CFLOWTRN.CFMode = "A" THEN DO:
                        C_TEXT = "IN ACCOUNT".                
                        FIND ACCOUNTS OF CFLOWTRN NO-LOCK NO-ERROR.
                        IF AVAILABLE ACCOUNTS THEN 
                           T-Desc = T-Desc + "in account: " + "(" + string(CFLOWTRN.PIN)  + "/" + string(CFLOWTRN.PIN_Seq) + ")"
                                          + " " + ACCOUNTS.ACC_NAME.
                    END.
                    ELSE IF CFLOWTRN.CFMode = "L" THEN DO:
                        C_TEXT = "BY CLEARING".                
                        T-Desc = T-Desc + "by clearing Ref : " + string(CFLOWDET.CFDocNo).
                        T-DocNo     = CFLOWDET.CFDocNo.

                        
                    END.
                    ELSE IF CFLOWTRN.CFMode = "T" THEN DO:
                        C_TEXT = "BY TRANSFER".                
                    END.
                    ELSE IF CFLOWTRN.CFMode = "C" THEN DO:
                        C_TEXT = "CASH".                
                    END.
                    ASSIGN T-Desc = T-Desc + " " + LC_unpaidDesc
                     T-TRANSNAME = T-TRANSNAME + " " + C_TEXT.
                END.
            END. /* FOR EACH CFLOWSTL*/    
        END.     
    RUN SetProgressBar(1).  
    END. /* FOR EACH UNPAID*/
FIND AGENTS WHERE AGENTS.AGT_CODE = FL-CODE NO-LOCK NO-ERROR.
IF AVAILABLE AGENTS THEN DO:
   ASSIGN LC_AGTPIN = AGENTS.PIN.
   END.
RUN PRINTUNP2.
FOR EACH GLDOCDET WHERE GLDOCDET.PIN = LC_AGTPIN
              AND (GLDOCDET.Doc_Date >= FL_FROM OR GLDOCDET.Doc_Date <= FL_TO) NO-LOCK,
    EACH CURRENCY OF GLDOCDET NO-LOCK:
              CREATE T-STATEMENT.
                ASSIGN T-Code      = FL-CODE
                       T-PIN       = LC_AGTPIN
                       T-Date      = GLDOCDET.Doc_Date
                       T-TransName = "OPERATION IN ACCOUNT" 
                       T-Total     = -1 * GLDOCDET.FC_Amount
                       T-Refer     = "GLD" + "/" + STRING(GLDOCDET.Doc_No)
                       T-Cur-Desc  = CURRENCY.Cur_Desc
                       T-Cur       = CURRENCY.CUR_SHORT
                       T-DocNo     = 0
                       T-Desc      = GLDOCDET.Doc_Libelle.

END.               
OUTPUT TO C:\IMS\TEST.TXT.
for each t-statement USE-INDEX I-INDEX:
    export t-statement.
end.    
OUTPUT CLOSE.

FOR EACH DOCPRINT WHERE DOCPRINT.DOCTYPE = "AG" 
                    and DOCPRINT.Pol_SerNo = INT(GC_STATION): 
    DELETE DOCPRINT.
END.
FOR EACH DOCDET WHERE DOCDET.DOCTYPE = "AG" 
                  and DOCDET.Pol_SerNo = INT(GC_STATION):  
    DELETE DOCDET.
END.

DEFINE BUFFER T-STA FOR T-STATEMENT.
FOR EACH T-STATEMENT WHERE T-STATEMENT.T-DATE < FL_FROM USE-INDEX BY_PIN NO-LOCK BREAK BY T-STATEMENT.T-PIN  BY T-STATEMENT.T-CUR:
    ASSIGN LC_TOTAL_ACCUM = LC_TOTAL_ACCUM + T-STATEMENT.T-TOTAL.
    IF LAST(T-STATEMENT.T-cur) THEN DO:
       CREATE T-STA.
       ASSIGN T-STA.T-Code      = T-STATEMENT.T-Code
              T-STA.T-Pin       = T-STATEMENT.T-PIN 
              T-STA.T-Date      = FL_FROM
              T-STA.T-TransName = "Balance Brought Forward"
              T-STA.T-Total     = LC_TOTAL_ACCUM
              T-STA.T-Refer     = "BBF"
              T-STA.T-Cur-Desc  = T-STATEMENT.T-Cur-Desc
              T-STA.T-Cur       = T-STATEMENT.T-CUR
              T-STA.T-DocNo     = T-STATEMENT.T-DocNo.
       LC_TOTAL_ACCUM = 0.       
    END.
END.
DEFINE BUFFER T-STA2 FOR T-STATEMENT.

ASSIGN LC_TOTAL_ZERO = 0.
FOR EACH T-STATEMENT WHERE T-STATEMENT.T-DocNo <> 0 
         USE-INDEX BY_DOCNO NO-LOCK 
         BREAK BY T-STATEMENT.T-CUR BY T-STATEMENT.T-DocNo:
    ASSIGN LC_TOTAL_ZERO = LC_TOTAL_ZERO + T-STATEMENT.T-TOTAL.
    ASSIGN LC_DocNo = T-STATEMENT.T-DocNo.
    IF LAST-OF(T-STATEMENT.T-DocNo) THEN DO:
       IF LC_TOTAL_ZERO <> 0 THEN DO:

           CREATE T-STA2.
           ASSIGN T-STA2.T-Code      = T-STATEMENT.T-Code
                  T-STA2.T-Pin       = T-STATEMENT.T-PIN 
                  T-STA2.T-Date      = T-STATEMENT.T-Date
                  T-STA2.T-TransName = "Payment or Settlement by Clearing"
                  T-STA2.T-Total     = LC_TOTAL_ZERO
                  T-STA2.T-Refer     = "PSC"
                  T-STA2.T-DESC      = T-STATEMENT.T-DESC + " "
                  T-STA2.T-Cur-Desc  = T-STATEMENT.T-Cur-Desc
                  T-STA2.T-Cur       = T-STATEMENT.T-CUR
                  T-STA2.T-DocNo     = T-STATEMENT.T-DocNo.
           ASSIGN LC_TOTAL_ZERO = 0.
       END.
    END.
END.

DEFINE BUFFER T-STA3 FOR T-STATEMENT.

FOR EACH T-STA3 WHERE T-STA3.T-DocNo <> 0 AND T-STA3.T-Refer <> "PSC" USE-INDEX I-INDEX BREAK BY T-STA3.T-DocNo:
    DELETE T-STA3.
END.

CREATE DOCPRINT.
ASSIGN DOCPRINT.DOCTYPE   = "AG"  
       DOCPRINT.Pol_SerNo = INT(GC_STATION)
       DOCPRINT.SUB_SERNO = 0
       DOCPRINT.PRODUCT   = ""
       DOCPRINT.WORDDOC   = "StatAgt"
       DOCPRINT.WORDHDR   = "StatAgt"
       DOCPRINT.CREATEDON = TODAY 
       DOCPRINT.DOCLANG   = "0"
       DOCPRINT.ISPRINTED = NO
       DOCPRINT.PRINTEDBY = 0
       DOCPRINT.PRINTEDON = ?
       DOCPRINT.REPRINTBY = 0
       DOCPRINT.REPRINTON = ?
       DOCPRINT.REPRINTS  = 0.

FOR EACH T-STATEMENT USE-INDEX I-INDEX WHERE T-STATEMENT.T-DATE >= FL_FROM AND T-STATEMENT.T-DATE <= FL_TO NO-LOCK:
    ASSIGN LC_XX = SUBSTR(T-STATEMENT.T-CUR + "    ",1,4) + "," 
           LC_XX = LC_XX + STRING((YEAR(T-STATEMENT.T-DATE) * 10000) + (MONTH(T-STATEMENT.T-DATE) * 100) + DAY(T-STATEMENT.T-DATE))
           LC_XX = LC_XX + "," + T-STATEMENT.T-TRANSNAME.
    CREATE DOCDET.
    ASSIGN DOCDET.DOCTYPE     = "AG"
           DOCDET.POL_SERNO   = INT(GC_STATION)
           DOCDET.SUB_SERNO   = T-STATEMENT.T-PIN
           DOCDET.Det_Seq     = 0
           DOCDET.DET_TYPE    = T-STATEMENT.T-CUR
           DOCDET.DET_SECTION = LC_XX
           DOCDET.DET_FLD1    = T-STATEMENT.T-TRANSNAME
           DOCDET.DET_FLD2    = STRING(T-STATEMENT.T-TOTAL)
           DOCDET.DET_FLD3    = T-STATEMENT.T-DESC
           DOCDET.DET_FLD4    = STRING(T-STATEMENT.T-DATE,"99/99/9999")
           DOCDET.DET_FLD5    = T-STATEMENT.T-CUR-DESC
           DOCDET.DET_FLD6    = T-STATEMENT.T-Code.
   END.
   ASSIGN
     Date1  = STRING(Fl_From,"99/99/9999")
     Date2  = STRING(Fl_To,"99/99/9999")
     myTitle = "Statement From : " + Date1 + " To " + Date2
     LC_RepLib = {&Rep_lib}
     LC_Title  = {&Rep_Desc}
     LC_RepName = {&Rep_NAME}
     LC_OtherParameters = 'myTitle = ' + myTitle + chr(10) + "Date1 = " + Date1 + CHR(10) + "Date2 = " + Date2  
     LI_Copies = 0 /* Set to 0 to enable the user to choose */
     LC_FilterType = "O" 
     LC_Filter = 'DOCPRINT.DOCTYPE = "' +  DOCPRINT.DOCTYPE + '"' + ' AND DOCPRINT.Pol_SerNo = ' + STRING(DOCPRINT.Pol_SerNo). 
     IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter. 
    END.
   
/* ASSIGN LC_RepLib = GetProgram("acc\reports\accrep.prl", GL_Develop). */
RUN UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies). 
END. /*DO*/                        
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Printunp2 Main-dlg 
PROCEDURE Printunp2 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEFINE BUFFER PAYABLE FOR INVOICES.
    DEFINE BUFFER RECEIVABLE FOR INVOICES.
    DEFINE BUFFER INVOICER FOR CODES.
    DEFINE BUFFER INVOICEP FOR CODES.
    DEFINE BUFFER PERSONSBANKS FOR PERSONS.
    DEFINE BUFFER CFLOWCUR FOR CURRENCY.
    DEF VAR C_TEXT AS CHAR     NO-UNDO.
    DEF VAR C_STR  AS CHAR     NO-UNDO INIT "P,W,U".
    DEF VAR nI     AS INT      NO-UNDO.             
    DEF VAR nOk    AS INT      NO-UNDO.

    
    DO nI = 1 TO 3:
       FOR EACH UNPAID WHERE UNPAID.PRM_STATUS = ENTRY(nI,C_STR) 
                         AND UNPAID.Agt_Code   = FL-CODE  
                         AND UNPAID.PIN       <> LC_AGTPIN
                         AND ((UNPAID.DueDate >= FL_FROM  AND UNPAID.DueDate <= FL_TO) 
                              OR (nI > 1 AND UNPAID.DueDate <= FL_TO)
                              OR (nI = 1 AND UNPAID.DueDate <= FL_TO AND UNPAID.PAIDDATE >= FL_FROM))
                         AND UNPAID.TOTALLC <> 0 
                         NO-LOCK,
           EACH PERSONS OF UNPAID NO-LOCK,                     
           EACH CURRENCY OF UNPAID NO-LOCK,                     
           EACH CODES WHERE UNPAID.REFERCODE = CODES.CODE 
                        AND CODES.TBL_NAME   = "_UNPAID-REFER-CODE" NO-LOCK:
       ASSIGN LC_unpaidDesc = "".

               IF (LOOKUP("RECEIV-PREMIUMS",CODES.FRN_FULL,"|") > 0 
               OR  LOOKUP("REFUND-PREMIUM",CODES.FRN_FULL,"|") > 0
               OR  LOOKUP("ARRHES-POL",CODES.FRN_FULL,"|") > 0 
               OR  LOOKUP("SURRENDER-DUE",CODES.FRN_FULL,"|") > 0 )  THEN DO:         
               IF  LOOKUP(UNPAID.ReferCode,LC_Exprefer) <= 0  THEN DO:

                  CREATE T-STATEMENT.
                  ASSIGN T-Code      = FL-Code 
                         T-Pin       = LC_AGTPIN 
                         T-Date      = UNPAID.DUEDATE
                         T-TransName = CODES.ENG_FULL
                         T-Total     = UNPAID.TOTALFC
                         T-Refer     = UNPAID.ReferCode + "/" + STRING(UNPAID.ReferNo)
                         T-Cur-Desc  = CURRENCY.Cur_Desc
                         T-Cur       = CURRENCY.CUR_SHORT
                         T-DocNo     = 0.

                  END.       

                 IF LOOKUP("ARRHES-POL",CODES.FRN_FULL,"|") > 0 
                    AND UNPAID.TOTALLC <> 0 
                    AND PRM_STATUS <> "C" THEN DO:
                    IF TRIM(UNPAID.Product) = "" THEN
                                       ASSIGN T-Desc        = "Down Payment on " + 
                                       PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
                                       + "[" + String(UNPAID.PIN,">>>>>>>9") + "]" 
                                       + (IF PRM_STATUS = "W" THEN " (WAITING)" ELSE "").
                                       LC_unpaidDesc = "SKIP-".
                    IF UNPAID.Product <> "" THEN do:
                       FIND FIRST PRODUCT OF UNPAID NO-LOCK NO-ERROR.
                       IF AVAILABLE PRODUCT THEN DO:
                          ASSIGN T-Desc        = "Down Payment on " + PRODUCT.Prod_Desc
                                                + (IF PRM_STATUS = "W" THEN " (WAITING)" ELSE "")
                                 LC_unpaidDesc = "SKIP-".
                    END.             
                 END.    
              END. 
              ELSE  IF LOOKUP("SURRENDER-DUE",CODES.FRN_FULL,"|") > 0 THEN DO:
                   ASSIGN T-Desc = "Policy No: " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO)
                          T-Desc = T-Desc + " Holder: " + POLCOM.POLICYNAME.
              END.
              ELSE IF (LOOKUP("RECEIV-PREMIUMS",CODES.FRN_FULL,"|") > 0  
                      OR LOOKUP("REFUND-PREMIUM",CODES.FRN_FULL,"|") > 0)
                              AND LOOKUP(UNPAID.ReferCode,LC_Exprefer) <= 0 THEN DO:
                      FIND POLCOM WHERE POLCOM.Pol_SerNo = UNPAID.REFERNO NO-LOCK NO-ERROR.
                      FIND SUBFYL WHERE SUBFYL.SUB_SERNO = UNPAID.SERIALNO NO-LOCK NO-ERROR.
                      IF AVAILABLE POLCOM AND AVAILABLE SUBFYL THEN DO:
                         ASSIGN T-Desc        = "Policy No: " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO)
                                T-Desc        = T-Desc + (IF SUBFYL.Endors_NO > 0  THEN " Endorsement: " + STRING(SUBFYL.ENDORS_NO) ELSE "")
                                T-Desc        = T-Desc + " From: " + STRING(SUBFYL.Inception) + (IF SUBFYL.Expiry <> ? THEN " To: " + STRING(SUBFYL.Expiry) ELSE "")
                                T-Desc        = T-Desc + " Holder: " + POLCOM.POLICYNAME
                                LC_unpaidDesc = "Premium on Policy No:" + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO) + (IF SUBFYL.Endors_NO > 0  THEN " Endorsement: " + STRING(SUBFYL.ENDORS_NO) ELSE "").
                         IF (UNPAID.AddDiscountFC + UNPAID.DISCOUNT) > 0 THEN DO:

                            CREATE T-STATEMENT.
                            ASSIGN T-Code      = FL-Code 
                                   T-Pin       = LC_AGTPIN 
                                   T-Date      = UNPAID.DUEDATE
                                   T-TransName = "DISCOUNT"
                                   T-Total     = -1 * (UNPAID.DISCOUNT + UNPAID.ADDDISCOUNTFC)
                                   T-Refer     = UNPAID.ReferCode + "/" + STRING(UNPAID.ReferNo)
                                   T-Cur-Desc  = CURRENCY.Cur_Desc
                                   T-Cur       = CURRENCY.CUR_SHORT
                                   T-DocNo     = 0.

                             IF UNPAID.DISCOUNT <> 0 THEN 
                                ASSIGN T-TransName = "Discount".
                             IF UNPAID.ADDDISCOUNTFC <> 0 THEN     
                                ASSIGN T-TransName = "Settlement Discount".
                                
                             ASSIGN T-Desc        = "Policy No: " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO)
                                    T-Desc        = T-Desc + (IF SUBFYL.Endors_NO > 0  THEN " Endorsement: " + STRING(SUBFYL.ENDORS_NO) ELSE "")
                                    T-Desc        = T-Desc + " From: " + STRING(SUBFYL.Inception) + (IF SUBFYL.Expiry <> ? THEN " To: " + STRING(SUBFYL.Expiry) ELSE "")
                                    T-Desc        = T-Desc + " Holder: " + POLCOM.POLICYNAME.

                         END.       
                      END.
              END.
              FOR EACH CFLOWSTL OF UNPAID NO-LOCK,
                  EACH CFLOWTRN OF CFLOWSTL WHERE CFLOWTRN.CFDate <= FL_TO NO-LOCK,
                  EACH CFLOWDET OF CFLOWTRN NO-LOCK,
                  EACH CFLOWCUR OF CFLOWTRN NO-LOCK:
                  IF (NOT(LC_unpaidDesc = "SKIP-" AND UNPAID.DUEDATE = CFLOWTRN.CFDATE 
                      AND UNPAID.TOTALFC = -1 * CFLOWSTL.FCPAID)    
                      AND CFLOWSTL.FCPAID <> 0 
                      AND CFLOWDET.CFStatus <> "5" AND CFLOWDET.CFStatus <> "C") THEN DO:

                     CREATE T-STATEMENT.
                     ASSIGN T-Code      = FL-Code
                            T-PIN       = LC_AGTPIN
                            T-Date      = CFLOWTRN.CFDate.
                     ASSIGN T-TransName = (IF CFLOWSTL.FCPaid > 0 THEN "SETTLEMENT" ELSE "PAYMENT")
                            T-Total     = -1 * CFLOWSTL.FCPaid
                            T-Refer     = CFLOWSTL.ReferCode + "/" + STRING(CFLOWSTL.SerialNo)
                            T-Cur-Desc  = CURRENCY.Cur_Desc
                            T-Cur       = CURRENCY.CUR_SHORT
                            T-DocNo     = 0.

                     IF CFLOWTRN.Cur_Code <> unpaid.cur_code and CFLOWTRN.OCAmount <> CFLOWSTL.FCPAID THEN       
                        ASSIGN T-Desc =  "Operation Amount: " + STRING(absolute(CFLOWTRN.OCAmount)) + " " + cflowcur.CUR_SHORT + "Paid ".
                        IF CFLOWTRN.CFMode = "K" THEN DO:
                           C_TEXT = "BY CHECK".
                           FIND PERSONSBANKS WHERE PERSONSBANKS.PIN = CFLOWDET.DRAWEE NO-LOCK NO-ERROR.
                           IF AVAILABLE PERSONSBANKS THEN 
                              T-Desc = T-Desc + "by Check No: " + CFLOWDET.ChkNo 
                                              + " / " + PersonsBanks.Maiden.
                          IF  UNPAID.PRM_STATUS = "W" THEN T-Desc = T-Desc + " (WAITING) ".
                     END. 
                        ELSE IF CFLOWTRN.CFMode = "A" THEN DO:
                            C_TEXT = "IN ACCOUNT".                
                            FIND ACCOUNTS OF CFLOWTRN NO-LOCK NO-ERROR.
                            IF AVAILABLE ACCOUNTS THEN 
                               T-Desc = T-Desc + "in account: " + "(" + string(CFLOWTRN.PIN)  + "/" + string(CFLOWTRN.PIN_Seq) + ")"
                                              + " " + ACCOUNTS.ACC_NAME.
                        END.
                        ELSE IF CFLOWTRN.CFMode = "L" THEN DO:
                            C_TEXT   = "BY CLEARING".                
                            T-Desc   = T-Desc + "by clearing Ref : " + string(CFLOWDET.CFDocNo).
                            T-DocNo  = CFLOWDET.CFDocNo.
                        END.
                        ELSE IF CFLOWTRN.CFMode = "T" THEN 
                            C_TEXT = "BY TRANSFER".                
                        ELSE IF CFLOWTRN.CFMode = "C" THEN 
                            C_TEXT = "CASH".                
                        ASSIGN T-Desc = T-Desc + " " + LC_unpaidDesc
                               T-TRANSNAME = T-TRANSNAME + " " + C_TEXT.
                    END.
         
                END. /* FOR EACH CFLOWSTL*/    
            END.      
        RUN SetProgressBar(1).
        END. /* FOR EACH UNPAID */    
    END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-dlg:
  /* Validation code goes here... If an error is encountered RETURN "ERROR" */
   
    assign FL-Code.
         
end.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


