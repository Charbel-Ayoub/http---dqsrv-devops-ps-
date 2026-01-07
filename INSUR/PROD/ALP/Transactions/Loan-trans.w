&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-ALPSUBS NO-UNDO LIKE ALPSUBS.
DEFINE SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.
DEFINE SHARED TEMP-TABLE T-ULPTRANS NO-UNDO LIKE ULPTRANS.
DEFINE SHARED TEMP-TABLE T-UNPAID NO-UNDO LIKE UNPAID
       field totalunpaid as dec.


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
/*&SCOPED-DEFINE MODULE           TEMPLATE    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       POLCOM      /* Change to desired main table */
 &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      T-ULPTRANS.TRN_VDate,ld_netpay
&SCOPED-DEFINE MAIN-TABLE       T-ulptrans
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
DEF VAR ld_ChargePct    AS DEC INIT 25 NO-UNDO.
DEF VAR ld_Stamps       AS DEC INIT 1  NO-UNDO.
DEF VAR LC_acc          AS CHAR NO-UNDO.
DEF VAR LC_type         AS CHAR NO-UNDO.
DEF VAR ld_SOP          AS DEC NO-UNDO.
DEF VAR ld_cashvalue    AS DEC NO-UNDO.
DEF VAR LC_PRDALP       AS CHAR NO-UNDO.
DEF VAR li_fltseq       AS INT NO-UNDO.
DEF VAR pi_coef         AS INT NO-UNDO.
DEF VAR ld_loan         AS DEC NO-UNDO.
DEF VAR LD_MinLoan      AS DEC NO-UNDO.
DEF VAR Li_AllowLoan    AS INT NO-UNDO.
DEF VAR LC_status       AS CHAR INIT "u"  NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR li_policyno     AS INT NO-UNDO.
DEF VAR li_rate         AS INT NO-UNDO.
DEF VAR ld_totamnt      AS DEC NO-UNDO.
DEF VAR cFundsList      AS CHAR NO-UNDO.
DEF VAR cFundsPct       AS CHAR NO-UNDO.
DEF  VAR ll_error      AS LOG   NO-UNDO.
DEF VAR ll_choice      AS LOG   NO-UNDO.
DEF VAR LD_AVAILABLE   AS DEC   NO-UNDO.
DEF VAR LC_RETURN      AS CHAR                   NO-UNDO.
DEF SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.

DEF BUFFER b-unpaid FOR unpaid.

DEF SHARED VAR PC_From  AS CHAR          NO-UNDO.

{INSUR\PROD\ALP\kyn-smaalp.i }
{insur\prod\alp\TRANSACTIONS\alptrn.i "new"}
{insur\prod\alp\TRANSACTIONS\ulptrans.i}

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
T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount ~
T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-TABLES T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE T-ULPTRANS
&Scoped-Define ENABLED-OBJECTS ld_netpay LI_Seq LI_Univ_Year RECT-156 ~
RECT-157 
&Scoped-Define DISPLAYED-FIELDS T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount ~
T-ULPTRANS.Trn_Fees 
&Scoped-define DISPLAYED-TABLES T-ULPTRANS
&Scoped-define FIRST-DISPLAYED-TABLE T-ULPTRANS
&Scoped-Define DISPLAYED-OBJECTS ld_netpay LI_Seq LC_Name LI_Univ_Year ~
ld_totvalue 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount ~
T-ULPTRANS.Trn_Fees 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 38.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_netpay AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Net Loan Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE ld_totvalue AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Available For Loan" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Seq AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Dependent Seq." 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Univ_Year AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "University Year" 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1.05
     FGCOLOR 1 FONT 1 NO-UNDO.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.8 BY 9.76.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.4 BY 9.71.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      T-ULPTRANS SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-ULPTRANS.TRN_VDate AT ROW 2.81 COL 23 COLON-ALIGNED AUTO-RETURN 
          LABEL "Value Date"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          FGCOLOR 1 FONT 4
     T-ULPTRANS.Trn_Amount AT ROW 4.24 COL 23 COLON-ALIGNED AUTO-RETURN 
          LABEL "Total Loan Amount" FORMAT "->>>,>>>,>>>,>>9.99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-ULPTRANS.Trn_Fees AT ROW 5.71 COL 23 COLON-ALIGNED AUTO-RETURN 
          LABEL "Charges" FORMAT "->>>,>>>,>>>,>>9.99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ld_netpay AT ROW 7.14 COL 23 COLON-ALIGNED AUTO-RETURN 
     LI_Seq AT ROW 8.52 COL 23 COLON-ALIGNED
     LC_Name AT ROW 8.48 COL 27.8 COLON-ALIGNED NO-LABEL
     LI_Univ_Year AT ROW 9.91 COL 23 COLON-ALIGNED
     ld_totvalue AT ROW 2.81 COL 105.4 COLON-ALIGNED
     RECT-156 AT ROW 1.76 COL 2.2
     RECT-157 AT ROW 1.81 COL 70
     "Account Information" VIEW-AS TEXT
          SIZE 19.8 BY .67 AT ROW 1.57 COL 70.8
          FGCOLOR 12 FONT 4
     "Transaction Information" VIEW-AS TEXT
          SIZE 23.6 BY .67 AT ROW 1.52 COL 4.2
          FGCOLOR 12 FONT 4
    WITH 1 DOWN NO-BOX OVERLAY 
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
      TABLE: T-ALPSUBS T "SHARED" NO-UNDO ims ALPSUBS
      TABLE: T-SUBFYL T "SHARED" NO-UNDO ims SUBFYL
      TABLE: T-ULPTRANS T "SHARED" NO-UNDO ims ULPTRANS
      TABLE: T-UNPAID T "SHARED" NO-UNDO ims UNPAID
      ADDITIONAL-FIELDS:
          field totalunpaid as dec
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Loan Transaction"
         COLUMN             = 22.6
         ROW                = 4.67
         HEIGHT             = 20.86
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
/* SETTINGS FOR FILL-IN LC_Name IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Name:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ld_totvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Seq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LI_Univ_Year:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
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
ON END-ERROR OF MAIN-WIN /* Loan Transaction */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Loan Transaction */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_netpay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_netpay MAIN-WIN
ON LEAVE OF ld_netpay IN FRAME MAIN-FRAME /* Net Loan Amount */
DO:
  IF {&self-name} <> DECIMAL(ld_netpay:SCREEN-VALUE) THEN DO:
      ASSIGN {&self-name}.
      ASSIGN T-ULPTRANS.TRN_FEES = round(ld_netpay / ((100 - ld_chargepct) / 100),2) - ld_netpay
             T-ULPTRANS.TRN_AMOUNT = ld_netpay + T-ULPTRANS.TRN_FEES.
      DISPLAY T-ULPTRANS.TRN_FEES T-ULPTRANS.TRN_AMOUNT WITH FRAME MAIN-FRAME.
      IF T-ULPTRANS.TRN_AMOUNT > LD_TOTVALUE OR T-ULPTRANS.TRN_AMOUNT < 0 OR ld_netpay <= 0 THEN DO:
         MESSAGE "Invalid Loan Amount".
      END.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Seq MAIN-WIN
ON HELP OF LI_Seq IN FRAME MAIN-FRAME /* Dependent Seq. */
DO:
  {incl\FldHelp.i "help\Alp-depend.w(t-polcom.pol_serno,False, INPUT-OUTPUT LC_RETURN)"}
  /*IF LC_Return <> "" THEN*/ 
  APPLY "LEAVE" TO LI_Seq.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Seq MAIN-WIN
ON LEAVE OF LI_Seq IN FRAME MAIN-FRAME /* Dependent Seq. */
DO:
  ASSIGN {&self-name}.
  RUN CHECK_DEPENDENT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Seq MAIN-WIN
ON VALUE-CHANGED OF LI_Seq IN FRAME MAIN-FRAME /* Dependent Seq. */
DO:
  APPLY "LEAVE" TO LI_Seq.
  ASSIGN {&self-name}. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Univ_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Univ_Year MAIN-WIN
ON LEAVE OF LI_Univ_Year IN FRAME MAIN-FRAME /* University Year */
DO:
  ASSIGN {&SELF-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Amount MAIN-WIN
ON LEAVE OF T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME /* Total Loan Amount */
DO:
  ASSIGN {&self-name}.
  ASSIGN T-ULPTRANS.TRN_FEES = round(T-ULPTRANS.TRN_AMOUNT * (ld_chargepct / 100),2)
         ld_netpay = T-ULPTRANS.TRN_AMOUNT - T-ULPTRANS.TRN_FEES.
  DISPLAY T-ULPTRANS.TRN_FEES ld_netpay WITH FRAME MAIN-FRAME.
  IF T-ULPTRANS.TRN_AMOUNT > LD_TOTVALUE OR T-ULPTRANS.TRN_AMOUNT < 0 OR ld_netpay <= 0 THEN DO:
     MESSAGE "Invalid Loan Amount".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Fees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Fees MAIN-WIN
ON ENTRY OF T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME /* Charges */
DO:
  /*MESSAGE t-ulptrans.trn_amount.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Fees MAIN-WIN
ON LEAVE OF T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME /* Charges */
DO:
  ASSIGN {&self-name}.
  ASSIGN ld_netpay = T-ULPTRANS.TRN_AMOUNT - T-ULPTRANS.TRN_FEES.
  DISPLAY ld_netpay WITH FRAME MAIN-FRAME.
  IF T-ULPTRANS.TRN_FEES >= T-ULPTRANS.TRN_AMOUNT OR T-ULPTRANS.TRN_FEES < 0 THEN DO:
      MESSAGE "Invalid Charges Amount".
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.TRN_VDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.TRN_VDate MAIN-WIN
ON LEAVE OF T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME /* Value Date */
DO:
  ASSIGN {&self-name}.
  ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
         LC_type = "0". 
  RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, t-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
  IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
  ASSIGN LD_TOTVALUE = (IF PC_From = "Univ" THEN LD_SOP ELSE LD_AVAILABLE). /*LD_TOTVALUE = LD_AVAILABLE*/
  
  
  DISPLAY LD_TOTVALUE WITH FRAME MAIN-FRAME.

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


ON 'U1':U ANYWHERE 
DO:
    RUN SAVE_trans.
    IF RETURN-VALUE <> "" THEN 
       MESSAGE "Error in Saving Process! - "  RETURN-VALUE.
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
   /*IF gl_develop THEN  MESSAGE "main -from = " pc_from.*/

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHECK_DEPENDENT MAIN-WIN 
PROCEDURE CHECK_DEPENDENT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME main-frame:
    FIND ALPDPND WHERE ALPDPND.pol_serno = T-polcom.pol_serno
                   AND ALPDPND.DP_seq = LI_SEQ  NO-LOCK NO-ERROR. 
    IF NOT AVAIL(ALPDPND) THEN DO:
         ASSIGN  LC_NAME = "".
         DISPLAY LC_NAME.
         RUN help\Alp-depend.w(t-polcom.pol_serno,TRUE, INPUT-OUTPUT LC_RETURN).
         IF NUM-ENTRIES(LC_RETURN) > 1 THEN DO:
             ASSIGN  LI_SEQ  = INTEGER(ENTRY(1,LC_RETURN,","))
                     LC_Name = ENTRY(2,LC_RETURN,",").
             DISPLAY LI_SEQ LC_Name.
         END.
         ELSE DO:
             ASSIGN  LI_SEQ  = INTEGER(ENTRY(1,LC_RETURN,",")).
             DISPLAY LI_SEQ.
         END.
    END.
    ELSE DO:
        ASSIGN LC_Name = ALPDPND.Dp_Name.
        DISPLAY LC_Name.
    END.  
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY ld_netpay LI_Seq LC_Name LI_Univ_Year ld_totvalue 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ULPTRANS THEN 
    DISPLAY T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
      WITH FRAME MAIN-FRAME.
  ENABLE T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
         ld_netpay LI_Seq LI_Univ_Year RECT-156 RECT-157 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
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
DEF VAR LD_AVAILABLE        AS DEC      NO-UNDO.

 DO WITH FRAME MAIN-FRAME.
      DEF VAR ld_todate AS DATE NO-UNDO.
      DEF VAR LC_acc    AS CHAR NO-UNDO.
      DEF VAR PC_list   AS CHAR NO-UNDO.
      DEF VAR PC_VALUE  AS CHAR NO-UNDO.

      DEF VAR ld_amtoday   AS DEC INIT 0 NO-UNDO.
      DEF VAR ld_int       AS DEC INIT 0 NO-UNDO.
      DEF VAR LC_list      AS CHAR       NO-UNDO.
      DEF VAR LC_Prefix    AS CHAR       NO-UNDO.

      FIND FIRST T-ULPTRANS SHARE-LOCK NO-WAIT NO-ERROR.
      FIND FIRST T-POLCOM   SHARE-LOCK NO-WAIT NO-ERROR.   
      FIND FIRST T-SMAALP   NO-LOCK NO-ERROR.

      ASSIGN LC_product = t-polcom.product
             li_policyno = t-polcom.policy_no
             t-ulptrans.trn_type = "L"
             LC_status = "U"
             LD_AMTODAY = 0
             LD_INT     = 0 .

      IF PC_From = "Univ"  THEN DO:
          IF lookup(t-polcom.STATUS_code,"I,A,X") = 0 THEN DO:
              MESSAGE "Cannot apply Tuition Payment".
              RETURN "error".
          END.
      END.
      ELSE IF lookup(t-polcom.STATUS_code,"I,A") = 0  THEN DO: 
            MESSAGE "Cannot apply Loan on this Policy!"  
            VIEW-AS ALERT-BOX information BUTTONS OK.
            ASSIGN ll_error = YES.
            RETURN "error".  
      END.
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"prefixcode","",output LC_work).
      ASSIGN LC_Prefix = LC_work.

      IF PC_From = "Univ" THEN DO:
          RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"ApplyCoverE","",output LC_work).
          /*IF gl_develop THEN MESSAGE "initialize var LC_work = " LC_work.*/
          IF LC_Work <> "Y" THEN DO:
              MESSAGE "Cannot apply Tuition Payment on this Policy!"  
                    VIEW-AS ALERT-BOX information BUTTONS OK.
              ASSIGN ll_error = YES.
              RETURN "error".            
          END.
      END.
      ELSE DO:
          IF LC_Prefix = "KMP" THEN ASSIGN Li_AllowLoan = 3.
          IF (T-SMAALP.Pol_Year - 1) <  Li_AllowLoan THEN DO:
              MESSAGE "Cannot apply Loan on this Policy Before " + STRING(Li_AllowLoan) + " Year(s)"
                    VIEW-AS ALERT-BOX information BUTTONS OK.
              ASSIGN ll_error = YES.
              RETURN "error".            
          END.
      END.
            
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"TransChgLoan","",output LC_work).
      ld_ChargePct = DEC(LC_work).

      /*RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"MinLoan",T-POLCOM.Cur_Code,output LC_work).*/
      IF LC_Prefix = "KMP" THEN ASSIGN LD_MinLoan = 240.
      
      FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
      
      FIND FIRST cyrates where CYRATES.Cur_Code  = T-POLCOM.Cur_Code
                           and CYRATES.Cur_Month   = MONTH(TODAY) 
                           and CYRATES.Fiscal_Year = STRING(YEAR(TODAY),"9999") 
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CYRATES THEN RETURN "NO-CYRATES".
      FIND currency WHERE CURRENCY.cur_code = t-polcom.cur_code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE currency THEN RETURN "Currency Record Not Found".
      ASSIGN LI_Rate    = CYRATES.Cur_Rate[DAY(TODAY)]
             ld_stamps  = round(SYSENV.LC_Fxd_Stp / li_rate,CURRENCY.Nbr_Dec).
             
      ASSIGN T-ulptrans.trn_vdate    = TODAY 
             T-ULPTRANS.FIXED_STAMPS = 0
             T-ULPTRANS.TRN_AMOUNT   = 0
             T-ULPTRANS.TRN_FEES     = 0
             T-ULPTRANS.TRN_SHDR     = "3" 
             T-ULPTRANS.Acc_Type     = "Loan".

     ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
            LC_type = "0". 

     RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, t-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
     IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
     ASSIGN LD_TOTVALUE = (IF PC_From = "Univ" THEN LD_SOP ELSE LD_AVAILABLE). /*LD_TOTVALUE = LD_AVAILABLE*/
            
     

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
DO WITH FRAME MAIN-FRAME.
    IF PC_From = "Univ" THEN DO:
        ASSIGN li_seq  :VISIBLE IN FRAME MAIN-FRAME = TRUE
               lc_Name :VISIBLE IN FRAME MAIN-FRAME = TRUE
               li_univ_year :VISIBLE IN FRAME MAIN-FRAME = TRUE.
    END.
    ELSE DO:
        ASSIGN li_seq  :VISIBLE IN FRAME MAIN-FRAME = FALSE
               lc_Name :VISIBLE IN FRAME MAIN-FRAME = FALSE
               li_univ_year :VISIBLE IN FRAME MAIN-FRAME = FALSE.
    END.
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
DEF VAR LC_LtrRef  AS CHAR NO-UNDO.
DEF VAR LC_LtrTyp  AS CHAR NO-UNDO.
DEF VAR ld_intRate AS DEC  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN {&list-2}.
END.

RUN VALIDATE_loan.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"LoanFundCode",T-POLCOM.CUR_CODE,output LC_work).
IF RETURN-VALUE <> "" OR LC_work = "" THEN DO:
   MESSAGE "Fund Code for Loan Transactions Not Declared !".
   RETURN "Error".
END.

FILL_Trans:
DO TRANSACTION
   ON ERROR  UNDO FILL_Trans,  RETURN "ERROR"
   ON ENDKEY UNDO FILL_Trans,  RETURN "ERROR"
   ON STOP   UNDO FILL_Trans,  RETURN "ERROR"
   ON QUIT   UNDO FILL_Trans,  RETURN "ERROR":
             
     
     /*R.S 04-10-06*/
    FIND polcom WHERE polcom.pol_serno = t-polcom.pol_serno NO-LOCK NO-ERROR.
    RUN VALUE(getprogram("Insur\prod\Alp\Transactions\Get_IntRate.P",gl_develop)) (INPUT year(T-ULPTRANS.TRN_VDate), BUFFER  Polcom, OUTPUT ld_intRate).
    IF RETURN-VALUE <> "" THEN ASSIGN ld_intRate = 0.
    ASSIGN T-ULPTRANS.Surr_out_Acc = T-ULPTRANS.Surr_out_Acc + "Int_Rate=" + STRING(ld_intRate, ">>9.9<<") + "|".
   

    ASSIGN cFundsList            = lc_work
           cFundsPct             = "100"
           T-ulptrans.trn_amount = - T-ulptrans.trn_amount
           T-ulptrans.trn_FEES   = - T-ulptrans.trn_FEES
           t-ulptrans.fund_out   =  cFundsList + "|" + cFundsPct.
    
    ASSIGN T-ULPTRANS.Trn_refer = NEXT-VALUE(trnseq).
    FOR EACH T-ULPTRANS:
        CREATE ULPTRANS.
        BUFFER-COPY T-ULPTRANS TO ULPTRANS.
    END.
    FIND FIRST T-ULPTRANS NO-WAIT NO-ERROR.
    ASSIGN T-ulptrans.trn_amount = abs(T-ulptrans.trn_amount)
           T-ulptrans.trn_FEES   = ABS(T-ulptrans.trn_FEES).
    

    RUN insur\prod\alp\transactions\ALPTrans_ACC.p(BUFFER ulptrans).

    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE RETURN-VALUE.
        UNDO FILL_TRANS,RETURN RETURN-VALUE.
    END.
    
    FOR EACH TT-ULPTRANS:
        DELETE TT-ULPTRANS.
    END.
    FIND CURRENT ulptrans NO-LOCK NO-ERROR.
    CREATE tt-ULPTRANS.
    BUFFER-COPY ULPTRANS TO TT-ULPTRANS.

    RUN INSUR\PROD\ALP\TRANSACTIONS\DO_PLACEORDER.P.
    IF RETURN-VALUE <> "" THEN UNDO FILL_TRANS, RETURN RETURN-VALUE.

    ASSIGN LC_LtrRef = "".
    
    /* r.k may 11 06 when there are dependents */
    IF PC_From = "Univ" THEN DO:
        ASSIGN LC_LtrTyp =  "UN"
               T-ULPTRANS.Surr_out_Acc = T-ULPTRANS.Surr_out_Acc + "dpndnt_seq=" + STRING(LI_Seq) + "|" 
                                                                 + "dpndnt_Name=" + LC_Name + "|"
                                                                 + "dpndnt_UnivYear=" + STRING(LI_Univ_year) + "|".
    END.
    ELSE DO:
        ASSIGN LC_LtrTyp =  "PO".
    END.

    FOR EACH TT-ULPTRANS:
        DELETE TT-ULPTRANS.
    END.
    FIND CURRENT T-ulptrans NO-LOCK NO-ERROR.
    CREATE tt-ULPTRANS.
    BUFFER-COPY T-ULPTRANS TO TT-ULPTRANS.
    /* r.k end */

    RUN insur\prod\alp\transactions\gen_trs_ltr.p(LC_LtrTyp,OUTPUT LC_LtrRef).
    IF RETURN-VALUE <> "" THEN UNDO FILL_TRANS, RETURN RETURN-VALUE.
    
    /*IF LC_LtrRef <> "" THEN DO:
      RUN Insur\LETTERS\OneLtr.p(LC_LtrRef).
    END.*/
    /*END.*/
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE validate_loan MAIN-WIN 
PROCEDURE validate_loan :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/


FIND polcom WHERE polcom.pol_serno = t-polcom.pol_serno.
IF NOT AVAILABLE polcom THEN RETURN "error".

ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
      LC_type = "0". 

RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, t-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
ASSIGN LD_TOTVALUE = (IF PC_From = "Univ" THEN LD_SOP ELSE LD_AVAILABLE) /*LD_AVAILABLE*/.

DISPLAY LD_TOTVALUE WITH FRAME MAIN-FRAME.

ASSIGN ld_loan = (IF PC_From = "Univ" THEN LD_SOP ELSE LD_AVAILABLE) /*LD_AVAILABLE*/ .

IF T-ULPTRANS.TRN_Amount > ld_loan THEN DO:
   MESSAGE "The Maximum Loan Amount is " + string(ld_loan). 
   RETURN "The Maximum Loan Amount is " + string(ld_loan).
END.

IF LD_MinLoan <> 0 AND T-ULPTRANS.TRN_Amount < LD_MinLoan THEN DO:
   MESSAGE "The Minimum Loan Amount is " + string(LD_MinLoan). 
   RETURN "The Minimum Loan Amount is " + string(LD_MinLoan).
END.

IF T-ULPTRANS.TRN_FEES >= T-ULPTRANS.TRN_Amount THEN DO:
   MESSAGE "Fees Amount can not be greater or equal Loan Amount".
   RETURN "Fees Amount can not be greater or equal Loan Amount".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

