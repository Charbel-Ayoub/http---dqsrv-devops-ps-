&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN


/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.
DEFINE SHARED TEMP-TABLE T-ULPTRANS NO-UNDO LIKE ULPTRANS.



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  The Name of the .w must be the same  saved on the TABTREE table
         File: Period.w
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent   AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION  AS CHAR NO-UNDO.
/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           TEMPLATE    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       POLCOM      /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
/*&SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */
{incl\DQ-LOOKUP.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF
DEF SHARED VAR LL_RECMODIFIED AS LOG  NO-UNDO.
DEF VAR LL_Canview      AS LOG      NO-UNDO.
DEF VAR LH_LASTENTRY    AS HANDLE   NO-UNDO.
DEF VAR ld_ChargePct    AS DEC INIT 25 NO-UNDO.
DEF VAR ld_Stamps       AS DEC INIT 1  NO-UNDO.
DEF VAR LC_acc          AS CHAR NO-UNDO.
DEF VAR LC_type         AS CHAR NO-UNDO.
DEF VAR ld_SOP          AS DEC NO-UNDO.
DEF VAR ld_cashvalue    AS DEC NO-UNDO.
DEF VAR LC_PRDALP       AS CHAR NO-UNDO.
DEF VAR li_fltseq       AS INT NO-UNDO.
DEF VAR pi_coef         AS INT NO-UNDO.
DEF VAR li_rate         AS INT NO-UNDO.
DEF VAR cFundsList      AS CHAR NO-UNDO.
DEF VAR cFundsPct       AS CHAR NO-UNDO.
DEF VAR ll_error        AS LOG  NO-UNDO.
DEF VAR ll_choice       AS LOG  NO-UNDO.
DEF VAR li_cnt          AS INT  NO-UNDO.
DEF VAR ld_amount       AS DEC  NO-UNDO.
DEF VAR LC_ref          AS CHAR NO-UNDO.
DEF VAR LC_ACCK         AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_transtype    AS CHAR INIT ""  NO-UNDO.
DEF VAR pc_list         AS CHAR NO-UNDO.
DEF VAR LC_fiscal       AS CHAR NO-UNDO.
DEF VAR Li_trnref       AS INT  NO-UNDO.
DEF VAR LD_AVAILABLE    AS DEC  NO-UNDO.
DEF VAR ld_todate       AS DATE       NO-UNDO.
DEF VAR PC_VALUE        AS CHAR       NO-UNDO.
DEF VAR ld_trnamount    AS DEC INIT 0 NO-UNDO.
DEF VAR ld_amtoday      AS DEC INIT 0 NO-UNDO.
DEF VAR ld_value        AS DEC INIT 0 NO-UNDO.
DEF VAR ld_int          AS DEC INIT 0 NO-UNDO.
DEF VAR LC_list         AS CHAR       NO-UNDO.
DEF VAR ld_amtodayLOAN  AS DEC INIT 0 NO-UNDO.
DEF VAR ld_amtodayAPS   AS DEC INIT 0 NO-UNDO.
DEF VAR ld_aps          AS DEC INIT 0 NO-UNDO.
DEF VAR ld_intaps       AS DEC INIT 0 NO-UNDO.
DEF VAR LL_ModAmt       AS LOG INIT NO NO-UNDO.
DEF VAR LL_3UWMember    AS LOG         NO-UNDO.

DEF SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.
/*DEF SHARED TEMP-TABLE T-unpaid NO-UNDO LIKE UNPAID.*/
{INSUR\PROD\ALP\kyn-smaalp.i}
{insur\prod\alp\TRANSACTIONS\alptrn.i "new"}
{insur\prod\alp\TRANSACTIONS\ulptrans.i}

Define NEW SHARED temp-table T-ORDPLACE no-undo LIKE ORDPLACE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ULPTRANS

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME T-ULPTRANS.TRN_VDate ~
T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME T-ULPTRANS.TRN_VDate ~
T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-TABLES T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE T-ULPTRANS
&Scoped-Define ENABLED-OBJECTS LL_Requested RECT-156 RECT-157 
&Scoped-Define DISPLAYED-FIELDS T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount ~
T-ULPTRANS.Trn_Fees 
&Scoped-define DISPLAYED-TABLES T-ULPTRANS
&Scoped-define FIRST-DISPLAYED-TABLE T-ULPTRANS
&Scoped-Define DISPLAYED-OBJECTS LL_Requested ld_totvalue ld_LOAN ~
ld_intLOAN ld_totvalue-2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 T-ULPTRANS.Trn_Amount ld_totvalue ld_LOAN ld_intLOAN ~
ld_totvalue-2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE ld_intLOAN AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Interest on Loan/APS Amount" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_LOAN AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Loan/APS Amount" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_totvalue AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Cash Value" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_totvalue-2 AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total State of Portfolio" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 59.4 BY 7.19.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 63.8 BY 7.14.

DEFINE VARIABLE LL_Requested AS LOGICAL INITIAL yes 
     LABEL "Requested by the client?" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.4 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      T-ULPTRANS SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LL_Requested AT ROW 10.29 COL 23.6
     T-ULPTRANS.TRN_VDate AT ROW 5 COL 21.8 COLON-ALIGNED
          LABEL "Value Date"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-ULPTRANS.Trn_Amount AT ROW 6.24 COL 21.8 COLON-ALIGNED
          LABEL "Net Amount"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     T-ULPTRANS.Trn_Fees AT ROW 7.52 COL 21.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Charges"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-ULPTRANS.Fixed_Stamps AT ROW 8.86 COL 20.6 COLON-ALIGNED
          LABEL "Stamps"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     ld_totvalue AT ROW 6.29 COL 101.6 COLON-ALIGNED
     ld_LOAN AT ROW 7.67 COL 101.6 COLON-ALIGNED
     ld_intLOAN AT ROW 9.1 COL 101.6 COLON-ALIGNED
     ld_totvalue-2 AT ROW 4.91 COL 101.6 COLON-ALIGNED
     "Account Information" VIEW-AS TEXT
          SIZE 20.4 BY .67 AT ROW 4.14 COL 67
          FGCOLOR 12 FONT 4
     "Transaction Information" VIEW-AS TEXT
          SIZE 23.6 BY .67 AT ROW 4.1 COL 6.2
          FGCOLOR 12 FONT 4
     RECT-156 AT ROW 4.33 COL 2.2
     RECT-157 AT ROW 4.38 COL 64.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.1 ROW 10
         SIZE 128.2 BY 11.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: T-SUBFYL T "SHARED" NO-UNDO ims SUBFYL
      TABLE: T-ULPTRANS T "SHARED" NO-UNDO ims ULPTRANS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Surrender Transaction"
         COLUMN             = 70
         ROW                = 11.95
         HEIGHT             = 21.1
         WIDTH              = 129
         MAX-HEIGHT         = 35.67
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 35.67
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 0
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Fixed_Stamps IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       T-ULPTRANS.Fixed_Stamps:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ld_intLOAN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_LOAN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_totvalue IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_totvalue-2 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "Temp-Tables.T-ULPTRANS"
     _Query            is OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Surrender Transaction */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON U1 OF MAIN-WIN /* Surrender Transaction */
DO:
 RUN SAVE_trans.
 IF RETURN-VALUE <> "" THEN MESSAGE "Error in Saving Process!".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Surrender Transaction */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Fixed_Stamps
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Fixed_Stamps MAIN-WIN
ON LEAVE OF T-ULPTRANS.Fixed_Stamps IN FRAME MAIN-FRAME /* Stamps */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Requested
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Requested MAIN-WIN
ON VALUE-CHANGED OF LL_Requested IN FRAME MAIN-FRAME /* Requested by the client? */
DO:
  ASSIGN {&Self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Amount MAIN-WIN
ON LEAVE OF T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME /* Net Amount */
DO:
  ASSIGN {&self-name}.
/*  LD_TOTVALUE = {&self-name}.*/
/*  RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"TransChgAPL","",output LC_work).
  ld_ChargePct = DEC(LC_work).*/

  /*
  FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
  
  FIND FIRST cyrates where CYRATES.Cur_Code  = T-POLCOM.Cur_Code
                       and CYRATES.Cur_Month   = MONTH(TODAY) 
                       and CYRATES.Fiscal_Year = STRING(YEAR(TODAY),"9999") 
                       NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CYRATES THEN RETURN "NO-CYRATES".
  FIND currency WHERE CURRENCY.cur_code = t-polcom.cur_code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE currency THEN RETURN "Currency Record Not Found".
  ASSIGN LI_Rate = CYRATES.Cur_Rate[DAY(TODAY)]
         ld_stamps = round(SYSENV.LC_Fxd_Stp / li_rate,CURRENCY.Nbr_Dec).

  ASSIGN T-ULPTRANS.TRN_FEES:SCREEN-VALUE     = STRING(T-ULPTRANS.trn_amount * (ld_ChargePct / 100))
         T-ULPTRANS.FIXED_STAMPS:SCREEN-VALUE = STRING(ld_stamps)
         T-ULPTRANS.TRN_FEES
         T-ULPTRANS.FIXED_STAMPS.
  */
  RUN VALID_srv.
  IF RETURN-VALUE <> "" THEN DO:
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Fees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Fees MAIN-WIN
ON LEAVE OF T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME /* Charges */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.TRN_VDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.TRN_VDate MAIN-WIN
ON LEAVE OF T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME /* Value Date */
DO:
  
  ASSIGN {&self-name}
         LC_acc    =  trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
         LC_type   = "0". 
  RUN VALIDATE_Date.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  /*IF t-ulptrans.trn_vdate <> T-POLICY.STATUS_DATE THEN do:
      MESSAGE "Value Date must be equal to Cancelation date: " T-POLICY.STATUS_DATE.
      RETURN NO-APPLY.
  END.*/
  RUN set_sop.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  DISPLAY {&LIST-1} WITH FRAME MAIN-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.



/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
    IF P_ACTION <> "VIEW" THEN DO:
       LH_LASTENTRY = FOCUS:HANDLE.
       IF VALID-HANDLE(LH_LASTENTRY) AND LH_LASTENTRY:TYPE <> "FRAME" THEN DO:
           APPLY "LEAVE" TO LH_LASTENTRY.
       END.
    END.
    RUN CLOSE_PROG.
    RUN disable_UI.
END.

ON 'U1':U ANYWHERE DO:
     RUN SAVE_trans.
     IF RETURN-VALUE <> "" THEN 
        MESSAGE "Error in Saving Process!".
END.

/* ON ENTRY ANYWHERE DO:                                                         */
/*     /*** IN CASE THERE IS ANY ENTRY TO A FILED U HAVE TO ASSIGN THIS VARIABLE */
/*         IN THE ENTRY OF THE FIELD ***/                                        */
/*    LH_LASTENTRY = SELF.                                                       */
/* END.                                                                          */
   
/**** to apply leave on the radio buttons, combo boxes, check boxes*******
      if desired u add in definition section &SCOPED-DEFINE RETURN-LIST 
      with the desired fields ******
***/
&IF DEFINED(RETURN-LIST) > 0 &THEN
ON RETURN OF {&RETURN-LIST} DO:
   Assign {&SELF}.
   APPLY "TAB" TO SELF.
END.
&ENDIF

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN InitializeVariables.
   IF RETURN-VALUE <> "" THEN do:
      APPLY "CLOSE" TO  THIS-PROCEDURE.
      RETURN "error".
   END.
   RUN enable_UI.
   RUN InitializeWindow.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN WAIT-FOR CLOSE OF THIS-PROCEDURE.
   ELSE DO:
        APPLY "ENTRY" TO FRAME MAIN-FRAME.
        RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_PROG MAIN-WIN 
PROCEDURE CLOSE_PROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

IF P_ACTION = "VIEW" THEN RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-FRAME.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY LL_Requested ld_totvalue ld_LOAN ld_intLOAN ld_totvalue-2 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ULPTRANS THEN 
    DISPLAY T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
      WITH FRAME MAIN-FRAME.
  ENABLE LL_Requested T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Fees RECT-156 
         RECT-157 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_TrnOrder MAIN-WIN 
PROCEDURE Fill_TrnOrder :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR ld_units AS DEC NO-UNDO.
FIND CURRENT ulptrans NO-wait NO-ERROR.
IF NOT AVAILABLE ulptrans THEN UNDO, RETURN "error".

FOR EACH TT-ULPTRANS:
    DELETE TT-ULPTRANS.
END.

ASSIGN Li_trnref = ULPTRANS.Trn_refer
       ld_amount  = 0
       ld_units = 0 
       LC_acck = "".

FOR EACH t-ordtrn NO-LOCK, 
    EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE /*AND 
                     FUNDS.FundType <> "3" */ NO-LOCK
                BREAK BY T-ORDTRN.FundCode
                      BY T-ORDTRN.acc_key :

    IF FIRST-OF(T-ORDTRN.FundCode) OR first-of(t-ordtrn.acc_key) OR 
       LC_acck = "" THEN DO:
        RUN lib\gettrnskey.P(t-ordtrn.acc_key,OUTPUT LC_acck).
        IF RETURN-VALUE <> "" THEN DO:
           MESSAGE "Invalid Transaction Key".
           RETURN "ERROR".
        END.
    END.
    IF FIRST-OF(T-ORDTRN.FundCode) OR first-of(t-ordtrn.acc_key) THEN DO:
       ASSIGN ld_amount  = 0
              ld_units = 0.
    END.
    ASSIGN ld_units = ld_units + T-ORDTRN.OrdTrn_UNIT
           ld_amount = ld_amount + T-ORDTRN.ORDTRN_AmToday.
    IF (LAST-OF(t-ordtrn.acc_key) OR LAST-OF(T-ORDTRN.FundCode)) AND (ld_amount <> 0 /*AND ld_units <> 0*/ ) THEN DO:
        CREATE TT-ULPTRANS.
        ASSIGN TT-ULPTRANS.Trn_Type        = "9"
               TT-ULPTRANS.Trn_Fiscal      = gc_fiscal 
               TT-ULPTRANS.Trn_refer       = Li_trnref
               TT-ULPTRANS.Cur_Code        = T-polcom.cur_code       
               TT-ULPTRANS.PIN             = T-polcom.pin                   
               TT-ULPTRANS.Policy_No       = T-polcom.policy_no        
               TT-ULPTRANS.Pol_SerNo       = T-polcom.pol_serno         
               TT-ULPTRANS.Product         = T-polcom.product              
               TT-ULPTRANS.TRN_VDate       = ULPTRANS.TRN_VDate 
               TT-ULPTRANS.User_No         = gi_userno                     
               TT-ULPTRANS.Trn_date        = TODAY                         
               TT-ULPTRANS.trn_Time        = STRING(TIME,"HH:MM:SS")        
               TT-ULPTRANS.AgencyNo        = INT(GC_AGENCY)                  
               TT-ULPTRANS.Trn_Amount      = - ROUND(ld_amount,2)
               TT-ULPTRANS.Trn_Fees        = - ld_units
               TT-ULPTRANS.trn_cost        = 0                                 
               TT-ULPTRANS.trn_status      = "W" /* SET TO "P" WHEN DONE*/     
               TT-ULPTRANS.Acc_Type        = LC_ACCK
               TT-ULPTRANS.CC_Seq          = 0
               TT-ULPTRANS.Surr_out_Acc    = FUNDS.FundType
               TT-ULPTRANS.Fixed_Stamps    = 0
               TT-ULPTRANS.TRN_HDR         = ""
               TT-ULPTRANS.TRN_SHDR        = "3"
               tt-ULPTRANS.ReferCode       = ULPTRANS.ReferCode
               tt-ULPTRANS.SerialNo        = ULPTRANS.SerialNo
               TT-ULPTRANS.Fund_out        = T-ORDTRN.FUNDCODE + "|100"
               TT-ULPTRANS.trn_rectyp      = "1".
        ASSIGN Li_trnref    = Li_trnref + 1.
        
    END. /* last of */                                              
  END.   /* for each */
  
  RUN INSUR\PROD\ALP\TRANSACTIONS\DO_PLACEORDER.P.
  IF GL_DEVELOP THEN MESSAGE "DO_PLACEORDER.P: " RETURN-VALUE.
  IF RETURN-VALUE <> "" THEN UNDO , RETURN "ERROR".
  FIND FIRST tt-ulptrans NO-LOCK NO-ERROR.
  /*IF AVAILABLE TT-ULPTRANS THEN ASSIGN ULPTRANS.TRN_HDR = ULPTRANS.TRN_HDR + " " + trim(tt-ULPTRANS.TRN_HDR).*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeVariables MAIN-WIN 
PROCEDURE InitializeVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 DO WITH FRAME MAIN-FRAME:
      
      FIND FIRST T-ULPTRANS SHARE-LOCK NO-WAIT NO-ERROR.
      FIND FIRST T-POLCOM   SHARE-LOCK NO-WAIT NO-ERROR.   
    
      IF LOOKUP(T-POLCOM.Status_Code,"C,X") = 0 THEN DO: 
          MESSAGE "Cannot apply Surrender on this Policy!" SKIP 
                  "The policy must be cancelled first." VIEW-AS ALERT-BOX information BUTTONS OK.
          ASSIGN ll_error = YES.
          RETURN "error".  
      END.
     
      /*
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"TransChgAPL","",output LC_work).
      ld_ChargePct = DEC(LC_work).
      */
     
      FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
      
        
      FIND FIRST cyrates where CYRATES.Cur_Code  = T-POLCOM.Cur_Code
                           and CYRATES.Cur_Month   = MONTH(TODAY) 
                           and CYRATES.Fiscal_Year = STRING(YEAR(TODAY),"9999") 
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CYRATES THEN RETURN "NO-CYRATES".
      FIND currency WHERE CURRENCY.cur_code = t-polcom.cur_code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE currency THEN RETURN "Currency Record Not Found".
      
      ASSIGN LI_Rate = CYRATES.Cur_Rate[DAY(TODAY)]
             ld_stamps = round(SYSENV.LC_Fxd_Stp / li_rate,CURRENCY.Nbr_Dec)
             LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
             LC_type = "0"
             T-ulptrans.trn_vdate = t-polcom.status_date. 
      ASSIGN LL_ModAmt = NO.
      RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", T-POLCOM.Product, OUTPUT LL_3UWMember).
      IF RETURN-VALUE <> "" THEN ASSIGN LL_3UWMember = NO.
      IF LL_3UWMember THEN DO:
         RUN lib\CanDoIt.p ("kyn-Trn", "Surrender-Amount", OUTPUT LL_ModAmt).
         IF RETURN-VALUE <> "" THEN ASSIGN LL_ModAmt = NO.
      END.
      RUN set_sop.
     

      
END.                    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF LL_ModAmt OR GL_DEVELOP THEN DO:
         ASSIGN T-ULPTRANS.Trn_Amount:SENSITIVE = YES
                T-ULPTRANS.Trn_Amount:BGCOLOR   = 15 
                T-ULPTRANS.Trn_Amount:FGCOLOR   = 1.
    END.
    ELSE DO:
         ASSIGN T-ULPTRANS.Trn_Amount:SENSITIVE = NO
                T-ULPTRANS.Trn_Amount:BGCOLOR   = 7 
                T-ULPTRANS.Trn_Amount:FGCOLOR   = 14.
    END.
    
    /*IF LD_CASHVALUE > 0 THEN ASSIGN LL_REQUESTED:HIDDEN = TRUE.
                        ELSE ASSIGN LL_REQUESTED:HIDDEN    = FALSE
                                    LL_REQUESTED:SENSITIVE = TRUE.*/
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE save_trans MAIN-WIN 
PROCEDURE save_trans :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_LtrRef           AS CHAR     NO-UNDO.
DEF VAR LC_LtrTyp           AS CHAR     NO-UNDO.
DEF VAR PI_REFNO            AS INT      NO-UNDO.
DEF VAR LC_REFERENCE        AS CHAR     NO-UNDO.
DEF VAR LI_I                AS INT      NO-UNDO.
DEF VAR ld_net              AS DEC      NO-UNDO.
DEF VAR LC_DELEM            AS CHAR INIT "=|" NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN t-ulptrans.trn_fees.
END.
RUN Valid_Srv.
IF t-ulptrans.trn_fees > t-ulptrans.trn_amount THEN DO:
   MESSAGE "Charges can not be greater than surrender amount!!".
   RETURN "error".
END.

FILL_Trans:
DO TRANSACTION
   ON ERROR  UNDO FILL_Trans,  RETURN "ERROR"
   ON ENDKEY UNDO FILL_Trans,  RETURN "ERROR"
   ON STOP   UNDO FILL_Trans,  RETURN "ERROR"
   ON QUIT   UNDO FILL_Trans,  RETURN "ERROR":
             
    ASSIGN T-ULPTRANS.Surr_out_Acc = DQ-SETENTRY("SOP",T-ULPTRANS.Surr_out_Acc,STRING(abs(T-ulptrans.trn_amount)),LC_DELEM)
           LD_NET =  abs(T-ulptrans.trn_amount) - abs(T-ulptrans.trn_FEES)    .

    ASSIGN T-ulptrans.trn_amount = - (T-ulptrans.trn_amount - ld_amtoday) /*LD_TOTVALUE*/
           T-ulptrans.trn_FEES = T-ulptrans.trn_FEES
           T-ULPTRANS.Trn_refer = NEXT-VALUE(trnseq).

    
    FOR EACH T-ULPTRANS:
        CREATE ULPTRANS.
        BUFFER-COPY T-ULPTRANS TO ULPTRANS.
    END.
    FIND FIRST T-ULPTRANS NO-WAIT NO-ERROR.

    
    ASSIGN T-ulptrans.trn_amount = abs(T-ulptrans.trn_amount) /*LD_CASHVALUE*/
           T-ulptrans.trn_FEES   = abs(t-ulptrans.trn_FEES).
           
    RUN insur\prod\alp\transactions\ALPTrans_ACC.p(BUFFER ulptrans).
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE "Error in Saving Process!".
        UNDO FILL_TRANS,RETURN "ERROR".
    END.
 
    /* update fund rate of today*/
    FOR EACH FUNDS NO-LOCK,
        EACH FUNDRATE WHERE FUNDRATE.RateYear  = STRING(YEAR(TODAY),"9999")
                        AND FUNDRATE.FundCode  = FUNDS.FundCode 
                        AND FUNDRATE.FUNDMonth = MONTH(TODAY) EXCLUSIVE-LOCK:
        IF FUNDS.FundType <> "2" THEN NEXT.
        ASSIGN FUNDRATE.Updatd_Rate[DAY(TODAY)] = "Y".
    END.

    RUN FILL_TrnOrder. 
    IF RETURN-VALUE <> "" THEN do:
        MESSAGE "Could not CLose Account !". /* to be changed*/
        UNDO FILL_TRANS,RETURN "ERROR".
    END.
    
    ASSIGN LC_LtrRef = "".
    /*SH*/
    IF T-POLCOM.Status_Code = "X" THEN DO: /* Expired */
        ASSIGN LC_LtrTyp = "EC".
    END.
    ELSE DO:
        ASSIGN LC_LtrTyp = (IF LD_NET > 0 THEN "SR"
                            ELSE (IF LL_Requested THEN "SR" ELSE "RO")). 
    END.
    /*SH*/

    FIND POLCOM WHERE POLCOM.POL_SERNO = T-POLCOM.POL_SERNO NO-WAIT NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN DO:
       MESSAGE "Could Not Find original Contract".
       UNDO FILL_TRANS,RETURN "ERROR".
    END.
    ASSIGN polcom.STATUS_code   = (IF polcom.STATUS_code = "X" THEN polcom.STATUS_code ELSE "U")
           t-polcom.STATUS_code = polcom.STATUS_code. /*"U".*/
    
    FOR EACH TT-ULPTRANS:
        DELETE TT-ULPTRANS.
    END.
    FIND CURRENT ulptrans NO-LOCK NO-ERROR.
    IF AVAILABLE ULPTRANS THEN DO:
        CREATE tt-ULPTRANS.
        BUFFER-COPY ULPTRANS TO TT-ULPTRANS.
    END.
    DO LI_I = 1 TO NUM-ENTRIES(ULPTRANS.TRN_HDR,""):
        IF SUBSTR(ENTRY(LI_I,ULPTRANS.TRN_HDR,""),1,6) = "#O" + TRIM(GC_FISCAL) 
            THEN ASSIGN LC_REFERENCE = ENTRY(2,ENTRY(LI_I,ULPTRANS.TRN_HDR,""),"O").
    END.

    /* in order to create ordplace table*/
    RUN insur\funds\CREATE_ordplace.p(LC_REFERENCE,OUTPUT PI_REFNO).
    IF RETURN-VALUE <> "" THEN DO:
       IF gl_develop THEN MESSAGE "Could Not Create OrderPLace Record".
       UNDO FILL_TRANS, RETURN "ERROR".
    END.

    IF PI_REFNO <> 0 THEN DO:
        /* to print orderplace transaction */
        RUN insur\funds\prt_ordeconf.p.
        IF RETURN-VALUE <> "" THEN DO:
            MESSAGE "Print Order Transaction failed!" SKIP
                    "Please Print It From the Query".
            RUN nop.
        END.
    END.      

    RUN insur\prod\alp\transactions\gen_trs_ltr.p(LC_LtrTyp,OUTPUT LC_LtrRef).
    IF RETURN-VALUE <> "" THEN UNDO FILL_TRANS, RETURN RETURN-VALUE.

    IF GL_DEVELOP THEN DO:
        MESSAGE "ROLL-BACK OPTION" SKIP(1)
                "Commit Transaction?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
        UPDATE LL_WORK.
        IF NOT LL_Work THEN DO:
            UNDO FILL_Trans, RETURN "ERROR".
        END.
    END.      

END.
IF LC_LtrRef <> "" THEN DO:
    RUN Insur\LETTERS\OneLtr.p(LC_LtrRef).
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE set_sop MAIN-WIN 
PROCEDURE set_sop :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
      
      RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, T-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
      IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
      ASSIGN ld_totvalue-2 = LD_SOP.
      ASSIGN ld_loan        = 0
             ld_intloan     = 0
             ld_amtodayLOAN = 0
             ld_aps         = 0
             ld_intaps      = 0
             ld_amtodayAPS  = 0
             ld_amtoday     = 0.
      FOR EACH t-ordtrn NO-LOCK BREAK BY T-ORDTRN.FundCode
                                      BY T-ORDTRN.acc_key :
          /*  
          IF lookup(entry(3,t-ordtrn.acc_key,"/"),"BST,PRM") > 0  THEN DO:
             ASSIGN ld_trnamount = ld_trnamount +  ORDTRN.OrdTrn_Amtoday.
          END.
          */

          IF LOOKUP(entry(3,t-ordtrn.acc_key,"/"),"LOAN") > 0 OR
             LOOKUP(entry(3,t-ordtrn.acc_key,"/"),"LNR") > 0 THEN DO:
             IF T-ORDTRN.ORDTRN_AmToday <> 0 THEN
                 ASSIGN ld_amtodayLOAN = ld_amtodayLOAN + T-ORDTRN.ORDTRN_AmToday
                        ld_loan        = ld_loan + T-ORDTRN.OrdTrn_Value.
          END.
          IF LOOKUP(entry(3,t-ordtrn.acc_key,"/"),"APS") > 0 OR
             LOOKUP(entry(3,t-ordtrn.acc_key,"/"),"RAP") > 0 THEN DO:
             IF T-ORDTRN.ORDTRN_AmToday <> 0 THEN
                 ASSIGN ld_amtodayAPS = ld_amtodayAPS + T-ORDTRN.ORDTRN_AmToday
                        ld_aps        = ld_aps + T-ORDTRN.OrdTrn_Value.
          END.
      END.
      ld_amtoday = ld_amtodayLOAN + ld_amtodayAPS.

      ASSIGN ld_trnamount = LD_CASHVALUE   - ld_amtoday
             ld_intloan   = ld_amtodayLOAN - ld_loan
             ld_intaps    = ld_amtodayAPS  - ld_aps
             
             LC_list = "loan="    + STRING(ABS(ld_loan))      + "|" + 
                       "LoanInt=" + STRING(ABS(ld_intloan))   + "|" + 
                       "APS="     + STRING(ABS(ld_aps))       + "|" + 
                       "APSInt="  + STRING(ABS(ld_intaps))    + "|" + 
                       "SOP="     + STRING(ABS(LD_CASHVALUE)) + "|" . 

      ASSIGN t-ulptrans.trn_type     = "9"
             T-ulptrans.trn_vdate    = t-polcom.status_date
             T-ULPTRANS.FIXED_STAMPS = 0 
             T-ulptrans.trn_amount   = LD_CASHVALUE
             T-ULPTRANS.TRN_FEES     = 0 /* STRING(round(T-ULPTRANS.trn_amount * (ld_ChargePct / 100),2))*/
             LD_TOTVALUE             = LD_trnamount
             T-ULPTRANS.TRN_HDR      = ""
             T-ULPTRANS.TRN_SHDR     = "3" 
             T-ULPTRANS.Surr_out_Acc = LC_list
             LD_LOAN                 = ld_loan + ld_aps
             LD_INTLOAN              = ld_intloan + ld_intaps.
      
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VALIDATE_Date MAIN-WIN 
PROCEDURE VALIDATE_Date :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  IF t-ulptrans.trn_vdate < T-POLCOM.STATUS_DATE THEN do:
      MESSAGE "Value Date cannot be less than Cancelation date: " T-POLCOM.STATUS_DATE.
      RETURN "error".
  END.
  IF t-ulptrans.trn_vdate > TODAY THEN do:
      MESSAGE "Value Date cannot be greater than today".
      RETURN "error".
  END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Valid_Srv MAIN-WIN 
PROCEDURE Valid_Srv :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  IF T-ULPTRANS.TRN_AMOUNT -  T-ULPTRANS.TRN_fees - T-ULPTRANS.FIXED_STAMPS < 0 THEN DO:
     MESSAGE "Invalid Surrender Amount".
     RETURN "ERROR".
  END.
   IF T-ULPTRANS.TRN_AMOUNT  > LD_TOTVALUE-2 THEN DO:
       MESSAGE "Surrender Amount Cannot Exceed Total State of Portfolio Amount".
       RETURN "error".
   END.
   /*
   IF T-ULPTRANS.TRN_AMOUNT < LD_CASHVALUE THEN DO:
       MESSAGE "Surrender Amount Cannot be Less Than " + STRING(LD_CASHVALUE,">>>,>>>,>>>,>>9.99").
       RETURN "error".
   END.*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

