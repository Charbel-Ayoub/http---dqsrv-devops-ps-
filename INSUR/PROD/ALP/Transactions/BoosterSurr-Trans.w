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

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF
DEF SHARED VAR LL_RECMODIFIED AS LOG  NO-UNDO.
DEF VAR LL_Canview      AS LOG      NO-UNDO.
DEF VAR LH_LASTENTRY    AS HANDLE   NO-UNDO.
DEF VAR LC_ChargePct    AS CHAR     NO-UNDO.
DEF VAR ld_MinBal       AS DEC NO-UNDO.
DEF VAR ld_MinAmt       AS DEC NO-UNDO.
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
DEF VAR LC_CRFUND       AS CHAR       NO-UNDO.
DEF VAR LD_BSTFNDAMT    AS DEC        NO-UNDO.
DEF VAR LC_FUNDLIST     AS CHAR       NO-UNDO.
DEF VAR LC_PRDWRK       AS CHAR       NO-UNDO.
DEF VAR LI_FLT_SEQ      AS INT        NO-UNDO.
DEF VAR LL_OK           AS LOG        NO-UNDO.

DEF SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.
/*DEF SHARED TEMP-TABLE T-unpaid NO-UNDO LIKE UNPAID.*/
{INSUR\PROD\ALP\kyn-smaalp.i}
{insur\prod\alp\TRANSACTIONS\alptrn.i "new"}
{insur\prod\alp\TRANSACTIONS\ulptrans.i}

Define NEW SHARED temp-table T-ORDPLACE no-undo LIKE ORDPLACE.
DEF BUFFER B-FUNDS FOR FUNDS.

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
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME T-ULPTRANS.Trn_Amount 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-ULPTRANS.Trn_Amount 
&Scoped-define ENABLED-TABLES T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE T-ULPTRANS
&Scoped-Define ENABLED-OBJECTS CB_FUNDS RECT-156 RECT-157 
&Scoped-Define DISPLAYED-FIELDS T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount ~
T-ULPTRANS.Trn_Fees 
&Scoped-define DISPLAYED-TABLES T-ULPTRANS
&Scoped-define FIRST-DISPLAYED-TABLE T-ULPTRANS
&Scoped-Define DISPLAYED-OBJECTS ld_totvalue ld_LOAN ld_intLOAN ld_bstvalue ~
CB_FUNDS ld_bstfnd 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 T-ULPTRANS.Trn_Amount 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE CB_FUNDS AS CHARACTER FORMAT "X(256)":U INITIAL "Manually Defined" 
     LABEL "Fund" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 33.2 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ld_bstfnd AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Booster / Fund" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_bstvalue AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Booster Account" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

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
     LABEL "State of Portfolio" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 59.4 BY 7.57.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.8 BY 7.52.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      T-ULPTRANS SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-ULPTRANS.TRN_VDate AT ROW 5 COL 21.8 COLON-ALIGNED
          LABEL "Value Date"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     T-ULPTRANS.Trn_Amount AT ROW 7.67 COL 21.8 COLON-ALIGNED
          LABEL "Net Amount" FORMAT ">>>,>>>,>>>,>>9.99<"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-ULPTRANS.Trn_Fees AT ROW 8.95 COL 21.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Charges"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     T-ULPTRANS.Fixed_Stamps AT ROW 10.29 COL 21.8 COLON-ALIGNED
          LABEL "Stamps"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     ld_totvalue AT ROW 5.14 COL 101.4 COLON-ALIGNED
     ld_LOAN AT ROW 6.43 COL 101.4 COLON-ALIGNED
     ld_intLOAN AT ROW 7.67 COL 101.4 COLON-ALIGNED
     ld_bstvalue AT ROW 8.95 COL 101.4 COLON-ALIGNED
     CB_FUNDS AT ROW 6.33 COL 21.4 COLON-ALIGNED HELP
          "Investment Profiles"
     ld_bstfnd AT ROW 10.33 COL 101.4 COLON-ALIGNED
     RECT-156 AT ROW 4.33 COL 1.8
     RECT-157 AT ROW 4.38 COL 64.6
     "Account Information" VIEW-AS TEXT
          SIZE 20.4 BY .67 AT ROW 4.14 COL 67
          FGCOLOR 12 FONT 4
     "Transaction Information" VIEW-AS TEXT
          SIZE 23.6 BY .67 AT ROW 4.1 COL 4.2
          FGCOLOR 12 FONT 4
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
         TITLE              = "Partial Surrender from Booster"
         COLUMN             = 6.8
         ROW                = 6
         HEIGHT             = 21.1
         WIDTH              = 129
         MAX-HEIGHT         = 27.67
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 27.67
         VIRTUAL-WIDTH      = 160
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

/* SETTINGS FOR FILL-IN ld_bstfnd IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_bstvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_intLOAN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_LOAN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_totvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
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
ON END-ERROR OF MAIN-WIN /* Partial Surrender from Booster */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON U1 OF MAIN-WIN /* Partial Surrender from Booster */
DO:
 RUN SAVE_trans.
 IF RETURN-VALUE <> "" THEN MESSAGE "Error in Saving Process!".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Partial Surrender from Booster */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_FUNDS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_FUNDS MAIN-WIN
ON VALUE-CHANGED OF CB_FUNDS IN FRAME MAIN-FRAME /* Fund */
DO:
   ASSIGN CB_funds.
   {incl\GETCOMBO.I LC_CRFUND CB_funds}.
   RUN GET_FNDBSTAMT(LC_CRFUND,OUTPUT LD_BSTFNDAMT).
   ASSIGN T-ulptrans.trn_amount   = LD_BSTFNDAMT
          ld_bstfnd               = LD_BSTFNDAMT.
   DISPLAY T-ulptrans.trn_amount ld_bstfnd WITH FRAME MAIN-FRAME.
   IF LD_BSTFNDAMT = 0 THEN ASSIGN T-ulptrans.trn_amount:SENSITIVE = NO.
   ELSE do:
       ASSIGN T-ulptrans.trn_amount:SENSITIVE = YES.
       APPLY "LEAVE" TO T-ulptrans.trn_amount.
   END.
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


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Amount MAIN-WIN
ON LEAVE OF T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME /* Net Amount */
DO:
  ASSIGN {&self-name}.

  RUN VALIDATE_PartSrv.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  
  IF LC_ChargePct <> "" 
  THEN RUN insur\computefees.p(T-ULPTRANS.TRN_AMOUNT, LC_ChargePct, 2, OUTPUT T-ULPTRANS.TRN_FEES).
  ELSE ASSIGN T-ULPTRANS.TRN_FEES = 0.
  
  DISPLAY T-ULPTRANS.TRN_FEES WITH FRAME MAIN-FRAME.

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
  /*
  ASSIGN {&self-name}
         LC_acc    =  trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
         LC_type   = "0". 
  IF t-ulptrans.trn_vdate <> T-POLICY.STATUS_DATE THEN do:
      MESSAGE "Value Date must be equal to Cancelation date: " T-POLICY.STATUS_DATE.
      RETURN NO-APPLY.
  END.
  RUN INSUR\Prod\ALP\Transactions\GET_SOP.P (T-POLCOM.POL_SERNO,LC_ACC, LC_type, t-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).
  IF RETURN-VALUE <> "" THEN do:
      MESSAGE RETURN-VALUE.
      RETURN NO-APPLY.
  END.
  ASSIGN LD_TOTVALUE:SCREEN-VALUE = STRING(LD_CASHVALUE)
         LD_TOTVALUE 
         ld_loan = 0 
         ld_intloan = 0.
  FOR EACH t-ordtrn WHERE t-ordtrn.pin = t-polcom.pin 
                      AND t-ordtrn.acc_key BEGINS lc_acc + "APS" 
                      NO-LOCK:
      ASSIGN ld_loan = ld_loan - T-ORDTRN.OrdTrn_Value
          ld_intloan = ld_intloan - (T-ORDTRN.OrdTrn_Amtoday - T-ORDTRN.OrdTrn_Value).
  END.
  FOR EACH t-ordtrn WHERE t-ordtrn.pin = t-polcom.pin 
                    AND t-ordtrn.acc_key BEGINS lc_acc + "LOAN" 
                    NO-LOCK:
      ASSIGN ld_loan = ld_loan - T-ORDTRN.OrdTrn_Value
             ld_intloan = ld_intloan - (T-ORDTRN.OrdTrn_Amtoday - T-ORDTRN.OrdTrn_Value).
  END.
  DISPLAY LD_LOAN LD_INLOAN WITH FRAME MAIN-FRAME.
  */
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
  DISPLAY ld_totvalue ld_LOAN ld_intLOAN ld_bstvalue CB_FUNDS ld_bstfnd 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ULPTRANS THEN 
    DISPLAY T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
      WITH FRAME MAIN-FRAME.
  ENABLE T-ULPTRANS.Trn_Amount CB_FUNDS RECT-156 RECT-157 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE fill_fund MAIN-WIN 
PROCEDURE fill_fund :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FNDLIST   AS CHAR        NO-UNDO.
DEF VAR LC_CODE      AS CHAR        NO-UNDO.
DEF VAR LC_DESC      AS CHAR        NO-UNDO.
DEF VAR LI_I         AS INT         NO-UNDO.
DEF VAR LC_ACC       AS CHAR        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_FUNDLIST = "".
    ASSIGN LC_ACC = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/BST".
    RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, T-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
    IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
    FOR EACH T-ORDTRN NO-LOCK,
        EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE
                     AND FUNDS.FundType <> "3" NO-LOCK BREAK BY T-ORDTRN.FUNDCODE:
        IF FIRST-OF(T-ORDTRN.FUNDCODE) THEN ASSIGN LC_FUNDLIST = LC_FUNDLIST + "," + T-ORDTRN.FUNDCODE.
    END.
    ASSIGN LC_FNDLIST = SUBSTR(LC_FUNDLIST,2).
    DO LI_I = 1 TO NUM-ENTRIES(LC_FNDLIST):
       FOR EACH funds WHERE funds.fundcode = ENTRY(LI_I,LC_FNDLIST) NO-LOCK:
              ASSIGN LC_DESC   = LC_DESC + "," + FUNDS.FundDesc
                     LC_CODE   = LC_CODE + "," + FUNDS.FundCode.
       END.
       ASSIGN LC_DESC = (IF SUBSTR(LC_DESC,1,1) = "," THEN SUBSTR(LC_DESC,2) ELSE LC_DESC)
              LC_CODE = (IF SUBSTR(LC_CODE,1,1) = "," THEN SUBSTR(LC_CODE,2) ELSE LC_CODE).
    END.
    ASSIGN CB_FUNDS:PRIVATE-DATA = LC_DESC + "|" + LC_CODE.
           LC_CRFUND = ENTRY(1,LC_CODE).
    
    {INCL\INICOMBO.I CB_FUNDS}.
    {INCL\SETCOMBO.I LC_CRFUND CB_FUNDS}.
END.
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

ASSIGN Li_trnref = ULPTRANS.Trn_refer.
  FOR EACH T-ULPTRANS:
      CREATE TT-ULPTRANS.
      BUFFER-COPY T-ULPTRANS TO TT-ULPTRANS.
      /*MESSAGE "LC_CRFUND: " LC_CRFUND.*/
      ASSIGN TT-ULPTRANS.Fund_out     = LC_CRFUND + "|100"
             TT-ULPTRANS.Trn_refer    = Li_trnref.
  END.
  RUN INSUR\PROD\ALP\TRANSACTIONS\DO_PLACEORDER.P.
  IF GL_DEVELOP THEN MESSAGE "DO_PLACEORDER.P: " RETURN-VALUE.
  IF RETURN-VALUE <> "" THEN UNDO , RETURN "ERROR".
  FIND FIRST tt-ulptrans NO-LOCK NO-ERROR.
  /*IF AVAILABLE TT-ULPTRANS THEN ASSIGN ULPTRANS.TRN_HDR = ULPTRANS.TRN_HDR + " " + trim(tt-ULPTRANS.TRN_HDR).*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FixOrdTrn MAIN-WIN 
PROCEDURE FixOrdTrn :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF NOT LL_OK THEN RETURN "".

    FOR EACH ORDTRN WHERE ORDTRN.PIN      = T-POLCOM.PIN 
                      AND ORDTRN.Acc_Key  = T-POLCOM.Product + "/" + STRING(T-POLCOM.Policy_No) + "/BST"
                      AND ORDTRN.FundCode = LC_CRFUND EXCLUSIVE-LOCK,
        EACH FUNDS WHERE FUNDS.FundCode  = ORDTRN.FundCode
                     AND FUNDS.FundType <> "3" NO-LOCK:
        ASSIGN ORDTRN.OrdTrn_StlRef = ORDTRN.OrdTrn_StlRef + "Closed".
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET_FNDBSTAMT MAIN-WIN 
PROCEDURE GET_FNDBSTAMT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAM     LC_FUNDCODE     AS CHAR     NO-UNDO.
DEF OUTPUT PARAM     LD_FNDBSTAMT    AS DEC      NO-UNDO.

DEF VAR LC_ACCKEY    AS CHAR    NO-UNDO.

ASSIGN LD_FNDBSTAMT = 0
       LC_ACCKEY    = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/BST".

RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACCKEY, LC_type + "," + LC_FUNDCODE , T-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
ASSIGN LD_FNDBSTAMT = LD_CASHVALUE.

/*    FOR EACH t-ordtrn WHERE T-ORDTRN.PIN      = T-POLCOM.PIN
                        AND T-ORDTRN.FUNDCODE = LC_FUNDCODE
                        AND T-ORDTRN.acc_key  = LC_ACCKEY
                      NO-LOCK :
        ASSIGN LD_FNDBSTAMT = LD_FNDBSTAMT + T-ORDTRN.ORDTRN_AmToday.
END.*/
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
 DO WITH FRAME MAIN-FRAME.
      
      FIND FIRST T-ULPTRANS SHARE-LOCK NO-WAIT NO-ERROR.
      FIND FIRST T-POLCOM   SHARE-LOCK NO-WAIT NO-ERROR.

      IF t-polcom.STATUS_code <> "I" THEN DO: 
          MESSAGE "Cannot apply Booster Surrender on this Policy!" SKIP 
                  "The policy must be in Force." VIEW-AS ALERT-BOX information BUTTONS OK.
          ASSIGN ll_error = YES.
          RETURN "error".  
      END.

      FIND smaalp WHERE smaalp.pol_serno = t-polcom.pol_serno NO-LOCK NO-ERROR.
      IF NOT AVAILABLE smaalp THEN DO:
          MESSAGE "Could not find Subject Matter Assured of this contract!".
          RETURN "error".
      END.
      FIND POLCOM WHERE POLCOM.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".
      RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDWRK, OUTPUT LI_FLT_SEQ).
      IF RETURN-VALUE <> "" THEN RETURN "Could not find U/W Strategy".
      RUN fill_fund. 
      FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
      
      FIND FIRST cyrates where CYRATES.Cur_Code  = T-POLCOM.Cur_Code
                           and CYRATES.Cur_Month   = MONTH(TODAY) 
                           and CYRATES.Fiscal_Year = STRING(YEAR(TODAY),"9999") 
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CYRATES THEN RETURN "NO-CYRATES".
      FIND currency WHERE CURRENCY.cur_code = t-polcom.cur_code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE currency THEN RETURN "Currency Record Not Found".
      
/*      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"PartSrvMinBal","",output LC_work).*/
      RUN INSUR\PROD\ALPGETSTR.P (LC_PRDWRK, LI_FLT_SEQ,"PartSrvMinBal","",output LC_work).
      IF RETURN-VALUE <> "" THEN ASSIGN ld_MinBal = 0.
                            ELSE ASSIGN ld_MinBal = DEC(LC_work).

      RUN INSUR\PROD\ALPGETSTR.P (LC_PRDWRK, LI_FLT_SEQ,"PartSrvMinAmt","",output LC_work).
      IF RETURN-VALUE <> "" THEN ASSIGN ld_MinAmt = 0. 
                            ELSE ASSIGN ld_MinAmt = DEC(LC_work).
      
      ASSIGN LI_Rate   = CYRATES.Cur_Rate[DAY(TODAY)]
             ld_stamps = round(SYSENV.LC_Fxd_Stp / li_rate,CURRENCY.Nbr_Dec)
             LC_acc    = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
             LC_type   = "0"
             T-ulptrans.trn_vdate = TODAY . 
      
      RUN SET_Sop.
      
      IF ld_bstvalue = 0 THEN DO:
          MESSAGE "Cannot do Partial Surrender from Booster on this Contract!".
          RETURN "error".
      END.

      RUN INSUR\PROD\ALPGETSTR.P (LC_PRDWRK, LI_FLT_SEQ,"PartSrvChg","",output LC_ChargePct).
      IF RETURN-VALUE <> "" THEN ASSIGN lC_ChargePct = "". 
      ELSE DO: 
           RUN insur\computefees.p(T-ULPTRANS.TRN_AMOUNT, LC_ChargePct, 2, OUTPUT T-ULPTRANS.TRN_FEES).
      END.
      
      RUN NOP.
      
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
DO WITH FRAME main-frame:
   IF LD_BSTFNDAMT = 0 THEN ASSIGN T-ulptrans.trn_amount:SENSITIVE = NO.
                       ELSE ASSIGN T-ulptrans.trn_amount:SENSITIVE = YES.
   APPLY "value-changed" TO CB_FUNDS.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NOP MAIN-WIN 
PROCEDURE NOP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RETURN "".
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

DO WITH FRAME MAIN-FRAME:
    ASSIGN {&List-2}.
END.


RUN VALIDATE_PartSrv.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

FIND B-FUNDS WHERE B-FUNDS.FundCode = LC_CRFUND NO-LOCK NO-ERROR.
IF NOT AVAIL B-FUNDS THEN RETURN "Funds not available".

ASSIGN LL_OK = NO.
IF B-FUNDS.FundType = "1" AND B-FUNDS.BaseOnDividend THEN DO: /* General and Based on dividend */
    IF T-ULPTRANS.Trn_Amount = LD_BstFnd THEN LL_OK = YES.
END.

FILL_Trans:
DO TRANSACTION
   ON ERROR  UNDO FILL_Trans,  RETURN "ERROR"
   ON ENDKEY UNDO FILL_Trans,  RETURN "ERROR"
   ON STOP   UNDO FILL_Trans,  RETURN "ERROR"
   ON QUIT   UNDO FILL_Trans,  RETURN "ERROR":
 
   ASSIGN T-ulptrans.trn_amount = - T-ulptrans.trn_amount
          T-ULPTRANS.Trn_refer  = NEXT-VALUE(trnseq).

    FOR EACH T-ULPTRANS:
        CREATE ULPTRANS.
        BUFFER-COPY T-ULPTRANS TO ULPTRANS.
    END.
    FIND FIRST T-ULPTRANS NO-WAIT NO-ERROR.
    
    ASSIGN T-ulptrans.trn_FEES = abs(t-ulptrans.trn_FEES).

    RUN insur\prod\alp\transactions\ALPTrans_ACC.p(BUFFER ulptrans).
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE RETURN-VALUE.
        UNDO FILL_TRANS,RETURN RETURN-VALUE.
    END.
    /* update fund rate of today*/
    FOR EACH FUNDS NO-LOCK,
        EACH FUNDRATE WHERE FUNDRATE.RateYear  = STRING(YEAR(TODAY),"9999")
                        AND FUNDRATE.FundCode  = FUNDS.FundCode 
                        AND FUNDRATE.FUNDMonth = MONTH(TODAY) EXCLUSIVE-LOCK:
        IF FUNDS.FundType <> "2" THEN NEXT.
        ASSIGN FUNDRATE.Updatd_Rate[DAY(TODAY)] = "Y".
    END.
    RUN Fill_TrnOrder.
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE RETURN-VALUE.
        UNDO FILL_TRANS,RETURN RETURN-VALUE.
    END.
    ASSIGN LC_REFERENCE = "".
    DO LI_I = 1 TO NUM-ENTRIES(TT-ULPTRANS.TRN_HDR,""):
        IF SUBSTR(ENTRY(LI_I,TT-ULPTRANS.TRN_HDR,""),1,6) = "#O" + TRIM(GC_FISCAL) 
            THEN ASSIGN LC_REFERENCE = (IF LC_REFERENCE = "" THEN ENTRY(2,ENTRY(LI_I,TT-ULPTRANS.TRN_HDR,""),"O")
                                        ELSE LC_REFERENCE + "!" + ENTRY(2,ENTRY(LI_I,TT-ULPTRANS.TRN_HDR,""),"O")).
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

    RUN FixOrdTrn.
    IF RETURN-VALUE <> "" THEN UNDO FILL_TRANS, RETURN RETURN-VALUE.

    ASSIGN LC_LtrRef = "".
           LC_LtrTyp = "BW"  /*"SR"*/ .
     
    IF LC_LtrTyp <> "" THEN DO:
        RUN insur\prod\alp\transactions\gen_trs_ltr.p(LC_LtrTyp,OUTPUT LC_LtrRef).
        IF RETURN-VALUE <> "" THEN UNDO FILL_TRANS, RETURN RETURN-VALUE.
    END.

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
MESSAGE "LC_LtrRef" LC_LtrRef.
IF LC_LtrRef <> "" THEN DO:
    RUN Insur\LETTERS\OneLtr.p(LC_LtrRef).
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_SOp MAIN-WIN 
PROCEDURE Set_SOp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, T-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.

/* loan / aps variables */
ASSIGN ld_loan        = 0
       ld_intloan     = 0
       ld_amtodayLOAN = 0
       ld_aps         = 0
       ld_intaps      = 0
       ld_amtodayAPS  = 0
       ld_amtoday     = 0
       ld_bstvalue    = 0.

FOR EACH t-ordtrn NO-LOCK BREAK BY T-ORDTRN.FundCode
                                BY T-ORDTRN.acc_key:
    IF LOOKUP(ENTRY(3,t-ordtrn.acc_key,"/"),"LOAN") > 0 THEN DO:
        FIND FUNDS WHERE FUNDS.Fundcode = T-ORDTRN.FundCode NO-LOCK NO-ERROR.
        IF AVAIL FUNDS AND FUNDS.FUNDTYPE <> "3" THEN DO:
            IF T-ORDTRN.ORDTRN_AmToday <> 0 THEN DO: /* IF SETTELED THEN DO NOT TAKE INTO CONSIDERATION */ /*SH*/
                ASSIGN ld_amtodayLOAN = ld_amtodayLOAN + T-ORDTRN.ORDTRN_AmToday
                       ld_loan        = ld_loan + T-ORDTRN.OrdTrn_Value.
            END.
        END.
    END.
    IF LOOKUP(ENTRY(3,t-ordtrn.acc_key,"/"),"APS") > 0 THEN DO:
        FIND FUNDS WHERE FUNDS.Fundcode = T-ORDTRN.FundCode NO-LOCK NO-ERROR.
        IF AVAIL FUNDS AND FUNDS.FUNDTYPE <> "3" THEN DO:
            IF T-ORDTRN.ORDTRN_AmToday <> 0 THEN DO: /* IF SETTELED THEN DO NOT TAKE INTO CONSIDERATION */ /*SH*/
                ASSIGN ld_amtodayAPS = ld_amtodayAPS + T-ORDTRN.ORDTRN_AmToday
                       ld_aps        = ld_aps + T-ORDTRN.OrdTrn_Value.
            END.
        END.
    END.
   /* IF LOOKUP(entry(3,t-ordtrn.acc_key,"/"),"BST") > 0 THEN DO:
        /*IF LOOKUP(T-ORDTRN.FUNDCODE,LC_FUNDLIST) = 0 THEN ASSIGN LC_FUNDLIST = LC_FUNDLIST + "," + T-ORDTRN.FUNDCODE.*/
        ASSIGN ld_bstvalue = ld_bstvalue + T-ORDTRN.ORDTRN_AmToday.
    END.*/
END.

ASSIGN ld_amtoday   = ld_amtodayLOAN + ld_amtodayAPS
       ld_trnamount = LD_CASHVALUE   - ld_amtoday
       ld_intloan   = ld_amtodayLOAN - ld_loan
       ld_intaps    = ld_amtodayAPS  - ld_aps
       LC_list      = ""
                      /*("loan="   + STRING(ABS(ld_loan))      + "|" + 
                      "LoanInt=" + STRING(ABS(ld_intloan))   + "|" + 
                      "APS="     + STRING(ABS(ld_aps))       + "|" + 
                      "APSInt="  + STRING(ABS(ld_intaps))    + "|" + 
                      "SOP="     + STRING(ABS(LD_CASHVALUE)) + "|"  )*/
       T-ULPTRANS.Surr_out_Acc = LC_list
       LD_LOAN                 = ld_loan + ld_aps
       LD_INTLOAN              = ld_intloan + ld_intaps.
       LD_TOTVALUE             = LD_trnamount. 

RUN GET_FNDBSTAMT("*",OUTPUT LD_BSTFNDAMT).
ASSIGN ld_bstvalue = LD_BSTFNDAMT.
/*
RUN GET_FNDBSTAMT(LC_CRFUND,OUTPUT LD_BSTFNDAMT).
*/
/* booster variables */
/*ASSIGN ld_bstvalue = 0
         LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/BST".

RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, T-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.

FOR EACH T-ordtrn WHERE T-ORDTRN.PIN = T-POLCOM.PIN 
                    AND T-ORDTRN.ACC_KEY = LC_ACC NO-LOCK:
    ASSIGN ld_bstvalue = ld_bstvalue + T-ORDTRN.OrdTrn_Amtoday.
END.*/

ASSIGN T-ulptrans.trn_amount   = LD_BSTFNDAMT /*ld_bstvalue*/ /*LD_CASHVALUE*/
       T-ULPTRANS.Acc_Type     = "BST"
       t-ulptrans.trn_type     = "C" 
       T-ULPTRANS.FIXED_STAMPS = 0 
       T-ULPTRANS.TRN_HDR      = ""
       T-ULPTRANS.TRN_SHDR     = "3" 
       t-ulptrans.fund_out     = entry(3,smaalp.prmfnd,"|") + "|" + entry(4,smaalp.prmfnd,"|")
       ld_bstfnd               = LD_BSTFNDAMT
       /*REPLACE(entry(3,smaalp.prmfnd,"|"),",","|")*/ 
       t-ulptrans.fund_in      = ""
       /*T-ULPTRANS.TRN_FEES     = round(T-ULPTRANS.trn_amount * (ld_ChargePct / 100),2)*/ .


RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate_PartSrv MAIN-WIN 
PROCEDURE Validate_PartSrv :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF t-ulptrans.trn_fees > t-ulptrans.trn_amount THEN DO:
       MESSAGE "Charges can not be greater than Partial surrender amount!!".
       RETURN "error".
    END.
    IF ld_bstvalue = 0 THEN DO:
        MESSAGE "Cannot do Partial Surrender from Booster on this Contract!".
        RETURN "error".
    END.
    IF T-ULPTRANS.TRN_AMOUNT <= 0 THEN DO:
        MESSAGE "Invalid Partial Surrender Amount!".
        RETURN "error".
    END.
    IF T-ULPTRANS.TRN_AMOUNT < ld_minamt THEN DO:
        MESSAGE "Invalid Partial Surrender Amount. Minimum is: " STRING(ld_minamt).
        RETURN "error".
    END.
    IF T-ULPTRANS.TRN_AMOUNT > LD_BSTFNDAMT /*ld_bstvalue*/ THEN DO:
        MESSAGE "Invalid Partial Surrender Amount For Fund " + CB_funds:SCREEN-VALUE + ". Maximum is: " STRING(LD_BSTFNDAMT).
        RETURN "error".
    END.
    IF ld_totvalue - T-ULPTRANS.TRN_AMOUNT < ld_MinBal THEN DO:
        MESSAGE "Invalid Partial Surrender Amount. The Minimum Balance after Withdrawal is : " STRING(ld_MinBal).
        RETURN "error".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

