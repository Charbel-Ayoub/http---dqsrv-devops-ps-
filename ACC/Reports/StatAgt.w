&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------
  File: 
  Description: 
  Author: 
  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\VoidWin.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */

&SCOPED-DEFINE REP_NAME     "StatAgt"
&SCOPED-DEFINE REP_DESC     "Statement by Agent"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE REP_SCOPE    T          
&SCOPED-DEFINE REP_TYPE     "1"        
&SCOPED-DEFINE PAGE_WIDTH   240
&SCOPED-DEFINE PAGE_LENGTH  66
&SCOPED-DEFINE PATH_NAME    ""
&SCOPED-DEFINE PROG_NAME    "StatAgt.w"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LC_Return           AS CHAR         NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR LC_AGTPIN           AS INT          NO-UNDO.
DEF VAR LC_unpaidDesc       AS CHAR         NO-UNDO.
DEF VAR LC_DocNo            AS INT          NO-UNDO.

/* Local Variable Definitions ---                                       */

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
      T-DocNo        ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Fl_code Fl_from Fl_to btn_print btn_cancel 
&Scoped-Define DISPLAYED-OBJECTS Fl_code FL_Desc Fl_from Fl_to Lc_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON btn_cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14.

DEFINE BUTTON btn_print 
     LABEL "Print" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE Fl_code AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FL_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 61 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE Fl_from AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 18 BY 1 NO-UNDO.

DEFINE VARIABLE Fl_to AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 18.4 BY 1 NO-UNDO.

DEFINE VARIABLE Lc_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 85.6 BY 1.24
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.2 BY 2.71.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.2 BY 2.62.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     Fl_code AT ROW 2.43 COL 8.8 COLON-ALIGNED NO-LABEL
     FL_Desc AT ROW 2.43 COL 24 COLON-ALIGNED NO-LABEL
     Fl_from AT ROW 5.81 COL 8.8 COLON-ALIGNED
     Fl_to AT ROW 5.91 COL 40.2 COLON-ALIGNED
     btn_print AT ROW 1.71 COL 92
     btn_cancel AT ROW 3.19 COL 92
     Lc_Status AT ROW 8 COL 3.4 NO-LABEL
     RECT-146 AT ROW 1.62 COL 3.6
     RECT-147 AT ROW 5 COL 3.6
     " Period" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 4.81 COL 6
     "Agent" VIEW-AS TEXT
          SIZE 7.2 BY .62 AT ROW 1.29 COL 5.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 107.6 BY 8.62
         DEFAULT-BUTTON btn_cancel CANCEL-BUTTON btn_cancel.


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
         TITLE              = "Statement by Agent"
         HEIGHT             = 8.67
         WIDTH              = 107.6
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME Main-Frame
   Custom                                                               */
/* SETTINGS FOR FILL-IN FL_Desc IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Lc_Status IN FRAME Main-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME Main-Frame
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Statement by Agent */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Statement by Agent */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame C-Win
ON ENTRY OF FRAME Main-Frame
DO:
  APPLY "ENTRY" TO FL_CODE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn_cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn_cancel C-Win
ON CHOOSE OF btn_cancel IN FRAME Main-Frame /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn_print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn_print C-Win
ON CHOOSE OF btn_print IN FRAME Main-Frame /* Print */
DO:
  RUN ValidateForm.
  RUN SetProgressBar(0).
  FOR EACH T-STATEMENT:
    DELETE T-STATEMENT.
  END.
  RUN PrintDoc.
  ASSIGN Lc_Status:SCREEN-VALUE = "".
  
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint...".
   RUN SysLog IN DQ-LIB1 (LC_Work).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Fl_code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_code C-Win
ON HELP OF Fl_code IN FRAME Main-Frame
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.

  RUN Help\Agents.w(true, Input-output Lc_Return).
    
  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             FL_Desc:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.

  APPLY "ENTRY" TO SELF.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_code C-Win
ON LEAVE OF Fl_code IN FRAME Main-Frame
DO:
  ASSIGN {&SELF-NAME}.
   IF TRIM(FL_CODE:SCREEN-VALUE) <> "" THEN DO:
        FIND AGENTS WHERE AGENTS.Agt_Code = FL_CODE NO-LOCK NO-ERROR.
        IF NOT AVAILABLE AGENTS THEN DO:
             MESSAGE "AGENT CODE Not Found !" VIEW-AS ALERT-BOX ERROR.
             APPLY "HELP" TO SELF.
             RETURN NO-APPLY.
        END.
        find Persons where Persons.Pin = AGENTS.PIN.
        ASSIGN FL_Desc:SCREEN-VALUE = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
        APPLY "ENTRY" TO Fl_From.
  END.
   ELSE DO: 
      MESSAGE "Invalid PIN!" SKIP(1) VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO SELF.
   END.   
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_code C-Win
ON RETURN OF Fl_code IN FRAME Main-Frame
DO:

  ASSIGN {&SELF-NAME}.
  IF TRIM(FL_CODE:SCREEN-VALUE) <> "" THEN DO:
        FIND AGENTS WHERE AGENTS.Agt_Code = FL_CODE NO-LOCK NO-ERROR.
        if not available AGENTS then do:
             MESSAGE "Agent Code Not Found !" VIEW-AS ALERT-BOX ERROR.
             APPLY "HELP" TO SELF.
        END.
        ELSE 
            find Persons where Persons.Pin = AGENTS.PIN.
            ASSIGN FL_Desc:SCREEN-VALUE = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family.
            APPLY "ENTRY" TO Fl_From.
            RETURN NO-APPLY.
        END.
   ELSE  
        RETURN NO-APPLY.     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Fl_from
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_from C-Win
ON LEAVE OF Fl_from IN FRAME Main-Frame /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(FL_FROM:SCREEN-VALUE) = "/  /"  OR FL_FROM > TODAY OR FL_FROM < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_from C-Win
ON RETURN OF Fl_from IN FRAME Main-Frame /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(FL_FROM:SCREEN-VALUE) = "/  /"  OR FL_FROM > TODAY OR FL_FROM < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Fl_to
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_to C-Win
ON LEAVE OF Fl_to IN FRAME Main-Frame /* To */
DO:
   ASSIGN {&SELF-NAME}.
   
  IF TRIM(FL_TO:SCREEN-VALUE) = "/  /" OR FL_TO > TODAY OR FL_TO < FL_FROM THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Fl_to C-Win
ON RETURN OF Fl_to IN FRAME Main-Frame /* To */
DO:
  ASSIGN {&SELF-NAME}.
   
  IF TRIM(FL_TO:SCREEN-VALUE) = "/  /" OR FL_TO > TODAY OR FL_TO < FL_FROM THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */


ASSIGN FL_FROM = DATE(1,1,YEAR(TODAY))
       FL_TO   = TODAY.

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win _DEFAULT-ENABLE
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
  DISPLAY Fl_code FL_Desc Fl_from Fl_to Lc_Status 
      WITH FRAME Main-Frame IN WINDOW C-Win.
  ENABLE Fl_code Fl_from Fl_to btn_print btn_cancel 
      WITH FRAME Main-Frame IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDoc C-Win 
PROCEDURE PrintDoc :
/*---------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 DO WITH FRAME Main-Frame:

    DEFINE BUFFER PAYABLE FOR INVOICES.
    DEFINE BUFFER RECEIVABLE FOR INVOICES.
    DEFINE BUFFER INVOICER FOR CODES.
    DEFINE BUFFER INVOICEP FOR CODES.
    DEFINE BUFFER PERSONSBANKS FOR PERSONS.
    DEFINE BUFFER CFLOWCUR FOR CURRENCY.

    DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
    DEF VAR LC_RepName          AS CHAR     NO-UNDO.
    DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
    DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
    DEF VAR LC_TITLE            AS CHAR     NO-UNDO.
    DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
    DEF VAR LI_Copies           AS INT      NO-UNDO.
    DEF VAR C_TEXT              AS CHAR     NO-UNDO.
    DEF VAR LC_XX               AS CHAR     NO-UNDO.
    DEF VAR LC_TOTAL_ACCUM      AS DEC      NO-UNDO.
    DEF VAR LC_TOTAL_ZERO       AS DEC      NO-UNDO.    
    DEF VAR DATE1               AS CHAR     NO-UNDO.
    DEF VAR DATE2               AS CHAR     NO-UNDO.
    DEF VAR myTitle             AS CHAR     NO-UNDO.

        
    /* agent */
    FOR EACH AGENTS WHERE AGENTS.AGT_CODE = FL_CODE NO-LOCK,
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
 
        CREATE T-STATEMENT.
        ASSIGN T-Code      = UNPAID.Agt_Code
               T-Pin       = UNPAID.PIN
               T-Date      = UNPAID.DUEDATE
               T-TransName = CODES.ENG_FULL
               T-Total     = UNPAID.TOTALFC
               T-Refer     = UNPAID.ReferCode + "/" + STRING(UNPAID.ReferNo)
               T-Cur-Desc  = CURRENCY.Cur_Desc
               T-Cur       = CURRENCY.CUR_SHORT
               T-DocNo     = 0.
               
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
         ELSE IF LOOKUP("RECEIV-PREMIUMS",CODES.FRN_FULL,"|") > 0 
              OR LOOKUP("REFUND-PREMIUM",CODES.FRN_FULL,"|") > 0 THEN DO:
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
                       ASSIGN T-Code      = UNPAID.Agt_Code 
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
                AND PRM_STATUS <> "C"  THEN DO:
                IF UNPAID.Product <> "" THEN FIND FIRST PRODUCT OF UNPAID NO-LOCK NO-ERROR.
                IF UNPAID.Product <> "" AND AVAILABLE PRODUCT THEN DO:
                    ASSIGN T-Desc        = "Down Payment on " + PRODUCT.Prod_Desc
                           LC_unpaidDesc = "SKIP-".
                END.    
        END. 
        IF UNPAID.TOTALLC <> 0 AND PRM_STATUS <> "C" THEN DO:
            FOR EACH CFLOWSTL OF UNPAID NO-LOCK,
                EACH CFLOWTRN OF CFLOWSTL WHERE CFLOWTRN.CFDate <= FL_TO NO-LOCK,
                EACH CFLOWDET OF CFLOWTRN NO-LOCK,
                EACH CFLOWCUR OF CFLOWTRN NO-LOCK:

              IF (LC_unpaidDesc <> "SKIP-" AND CFLOWSTL.FCPAID <> 0 
                                       AND CFLOWDET.CFStatus <> "5"  AND CFLOWDET.CFStatus <> "C") THEN DO:
              CREATE T-STATEMENT.
                ASSIGN T-Code      = UNPAID.Agt_Code
                       T-PIN       = UNPAID.PIN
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
RUN PRINTUNP2.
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
FOR EACH T-STATEMENT WHERE T-STATEMENT.T-DATE < FL_FROM USE-INDEX I-INDEX NO-LOCK BREAK BY T-STATEMENT.T-PIN BY T-STATEMENT.T-CUR:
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
    END.
END.
DEFINE BUFFER T-STA2 FOR T-STATEMENT.
ASSIGN LC_TOTAL_ZERO = 0.
FOR EACH T-STATEMENT WHERE T-STATEMENT.T-DocNo <> 0 USE-INDEX I-INDEX NO-LOCK BREAK BY T-STATEMENT.T-DocNo:
    ASSIGN LC_TOTAL_ZERO = LC_TOTAL_ZERO + T-STATEMENT.T-TOTAL.
    ASSIGN LC_DocNo = T-STATEMENT.T-DocNo.
    IF LAST(T-STATEMENT.T-DocNo) THEN DO:
       IF LC_TOTAL_ZERO <> 0 THEN DO:
       /* ASSIGN LC_TOTAL_ZERO = 0.*/
           CREATE T-STA2.
           ASSIGN T-STA2.T-Code      = T-STATEMENT.T-Code
                  T-STA2.T-Pin       = T-STATEMENT.T-PIN 
                  T-STA2.T-Date      = T-STATEMENT.T-Date
                  T-STA2.T-TransName = "Payment or Settlement by Clearing"
                  T-STA2.T-Total     = LC_TOTAL_ZERO
                  T-STA2.T-Refer     = "PSC"
                  T-STA2.T-DESC      = T-STATEMENT.T-DESC + " |"
                  T-STA2.T-Cur-Desc  = T-STATEMENT.T-Cur-Desc
                  T-STA2.T-Cur       = T-STATEMENT.T-CUR
                  T-STA2.T-DocNo     = T-STATEMENT.T-DocNo.
       END.
    END.
    ASSIGN LC_TOTAL_ZERO = 0.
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
   
ASSIGN LC_RepLib = GetProgram("acc\reports\accrep.prl", GL_Develop). 
RUN UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies). 
END. /*DO*/                        
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE printunp2 C-Win 
PROCEDURE printunp2 :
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
                         AND UNPAID.Agt_Code   = FL_CODE  AND UNPAID.PIN <> LC_AGTPIN
                         AND (   (UNPAID.DueDate >= FL_FROM  AND UNPAID.DueDate <= FL_TO) 
                              OR (nI > 1 AND UNPAID.DueDate <= FL_TO)
                              OR (nI = 1 AND UNPAID.DueDate <= FL_TO AND UNPAID.PAIDDATE >= FL_FROM))
                         AND UNPAID.TOTALLC <> 0      
                         NO-LOCK,
           EACH CURRENCY OF UNPAID NO-LOCK,                     
           EACH CODES WHERE UNPAID.REFERCODE = CODES.CODE 
                        AND CODES.TBL_NAME   = "_UNPAID-REFER-CODE" NO-LOCK: 
        
           IF (LOOKUP("RECEIV-PREMIUMS",CODES.FRN_FULL,"|") > 0 
               OR LOOKUP("REFUND-PREMIUM",CODES.FRN_FULL,"|") > 0
               OR LOOKUP("ARRHES-POL",CODES.FRN_FULL,"|") > 0 
               OR LOOKUP("SURRENDER-DUE",CODES.FRN_FULL,"|") > 0) THEN DO:            
    
               CREATE T-STATEMENT.
               ASSIGN T-Code      = UNPAID.Agt_Code 
                      T-Pin       = LC_AGTPIN 
                      T-Date      = UNPAID.DUEDATE
                      T-TransName = CODES.ENG_FULL
                      T-Total     = UNPAID.TOTALFC
                      T-Refer     = UNPAID.ReferCode + "/" + STRING(UNPAID.ReferNo)
                      T-Cur-Desc  = CURRENCY.Cur_Desc
                      T-Cur       = CURRENCY.CUR_SHORT
                      T-DocNo     = 0.
              IF LOOKUP("ARRHES-POL",CODES.FRN_FULL,"|") > 0 THEN DO:
                 IF UNPAID.Product <> "" THEN FIND FIRST PRODUCT OF UNPAID NO-LOCK NO-ERROR.
                 IF UNPAID.Product <> "" AND AVAILABLE PRODUCT THEN DO:
                    ASSIGN T-Desc        = "Down Payment on " + PRODUCT.Prod_Desc
                           LC_unpaidDesc = "SKIP-".
                 END.    
              END. 
              ELSE IF LOOKUP("SURRENDER-DUE",CODES.FRN_FULL,"|") > 0 THEN DO:
                   ASSIGN T-Desc = "Policy No: " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO)
                          T-Desc = T-Desc + " Holder: " + POLCOM.POLICYNAME.
              END.
              ELSE IF LOOKUP("RECEIV-PREMIUMS",CODES.FRN_FULL,"|") > 0 
                      OR LOOKUP("REFUND-PREMIUM",CODES.FRN_FULL,"|") > 0 THEN DO:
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
                            ASSIGN T-Code      = UNPAID.Agt_Code 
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
                  IF (LC_unpaidDesc <> "SKIP-" AND CFLOWSTL.FCPAID <> 0 
                      AND CFLOWDET.CFStatus <> "5" AND CFLOWDET.CFStatus <> "C") THEN DO:
    
                     CREATE T-STATEMENT.
                     ASSIGN T-Code      = UNPAID.Agt_Code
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar C-Win 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Frame:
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm C-Win 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   ASSIGN Fl_FROM FL_TO FL_Desc FL_CODE .
    
  IF (TRIM(Fl_FROM:SCREEN-VALUE) = "/  /" OR FL_FROM > TODAY OR FL_FROM < TODAY - 3600 ) THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO FL_FROM.
     RETURN "ERROR".
  END.

  IF (TRIM(FL_TO:SCREEN-VALUE) = "/  /" OR FL_TO > TODAY OR FL_TO < FL_FROM ) THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO FL_TO.
     RETURN "ERROR".
  END.
    
 ASSIGN FL_CODE
        Fl_FROM
        Fl_TO.

END.
RETURN "".  

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


