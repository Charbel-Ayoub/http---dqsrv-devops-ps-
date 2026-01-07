&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-ALPSUBS NO-UNDO LIKE ALPSUBS.
DEFINE NEW SHARED TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN.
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
/*&SCOPED-DEFINE MODULE           TEMPLATE    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       POLCOM      /* Change to desired main table */
 &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      LD_CHARGE
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14



&SCOPED-DEFINE MAIN-TABLE       T-ORDTRN
&SCOPED-DEFINE WHERE-CLAUSE     WHERE T-ORDTRN.PIN = pi_pin ~
                                  AND T-ORDTRN.Acc_Key = pc_acckey ~
                                  AND lookup("Closed",T-ORDTRN.OrdTrn_stlref) = 0 ~
                                  AND T-ORDTRN.OrdTrn_Value < 0 SHARE-LOCK,~
                                EACH FUNDS WHERE FUNDS.FundCode = Temp-Tables.T-ORDTRN.FundCode ~
                                and funds.fundtype <> '3'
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
DEF VAR LC_status       AS CHAR INIT "u"  NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR li_policyno     AS INT NO-UNDO.
DEF VAR li_rate         AS INT NO-UNDO.
DEF VAR ld_totamnt      AS DEC NO-UNDO.
DEF VAR cFundsList      AS CHAR NO-UNDO.
DEF VAR cFundsPct       AS CHAR NO-UNDO.
DEF  VAR ll_error      AS LOG   NO-UNDO.
DEF VAR ll_choice      AS LOG   NO-UNDO.
DEF VAR LD_AVAILABLE        AS DEC      NO-UNDO.
DEF VAR PI_PIN      AS INT      NO-UNDO.
DEF VAR PC_ACCKEY   AS CHAR     NO-UNDO.
DEF VAR ld_amtround AS DEC      NO-UNDO.
DEF VAR li_curdes   AS INT      NO-UNDO.
DEF VAR PC_ACCKEYR   AS CHAR       NO-UNDO.



DEF VAR ld_amtoday   AS DEC INIT 0 NO-UNDO.
DEF VAR ld_int       AS DEC INIT 0 NO-UNDO.
DEF VAR LC_list      AS CHAR       NO-UNDO.
DEF VAR li           AS INT        NO-UNDO.
DEF VAR ld_RefAmtToday AS DEC      NO-UNDO.
DEF VAR LC_ref         AS CHAR     NO-UNDO.


DEF SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.
DEF BUFFER b-unpaid FOR unpaid.

{INSUR\PROD\ALP\kyn-smaalp.i }
{insur\prod\alp\TRANSACTIONS\ulptrans.i}

DEF BUFFER BT-ordtrn FOR T-ordtrn.
DEF BUFFER BFT-ordtrn FOR ORDTRN.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ORDTRN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ORDTRN FUNDS

/* Definitions for BROWSE ORDTRN-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-ORDTRN-BRW T-ORDTRN.OP_DATE ~
T-ORDTRN.Value_Date T-ORDTRN.OrdTrn_Value ~
round(T-ORDTRN.OrdTrn_Amtoday,li_curdes) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ORDTRN-BRW 
&Scoped-define QUERY-STRING-ORDTRN-BRW FOR EACH T-ORDTRN ~
      WHERE T-ORDTRN.PIN = PI_PIN AND  ~
T-ORDTRN.Acc_Key = PC_ACCKEY and ~
lookup("closed",T-ORDTRN.OrdTrn_stlref) = 0 AND  ~
T-ORDTRN.OrdTrn_Value < 0 SHARE-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode ~
and funds.fundtype <> '3' SHARE-LOCK
&Scoped-define OPEN-QUERY-ORDTRN-BRW OPEN QUERY ORDTRN-BRW FOR EACH T-ORDTRN ~
      WHERE T-ORDTRN.PIN = PI_PIN AND  ~
T-ORDTRN.Acc_Key = PC_ACCKEY and ~
lookup("closed",T-ORDTRN.OrdTrn_stlref) = 0 AND  ~
T-ORDTRN.OrdTrn_Value < 0 SHARE-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode ~
and funds.fundtype <> '3' SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-ORDTRN-BRW T-ORDTRN FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-ORDTRN-BRW T-ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-ORDTRN-BRW FUNDS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-ORDTRN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS F_Value_Date ORDTRN-BRW LD_RefAmt LD_CHARGE ~
RECT-156 RECT-157 
&Scoped-Define DISPLAYED-OBJECTS F_Value_Date LD_RefAmt LD_CHARGE LD_Amount ~
ld_totvalue LD_totamt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_Value_Date LD_RefAmt LD_CHARGE LD_Amount LD_totamt 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE F_Value_Date AS DATE FORMAT "99/99/9999" 
     LABEL "Value Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LD_Amount AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Loan Amount" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LD_CHARGE AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Charges" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LD_RefAmt AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Refund Amt" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LD_totamt AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Total Due" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE ld_totvalue AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Cash Value" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40 BY 8.29.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39.6 BY 2.1.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ORDTRN-BRW FOR 
      T-ORDTRN, 
      FUNDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ORDTRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ORDTRN-BRW MAIN-WIN _STRUCTURED
  QUERY ORDTRN-BRW SHARE-LOCK NO-WAIT DISPLAY
      T-ORDTRN.OP_DATE FORMAT "99/99/9999":U WIDTH 16
      T-ORDTRN.Value_Date FORMAT "99/99/9999":U WIDTH 16
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
      round(T-ORDTRN.OrdTrn_Amtoday,li_curdes) COLUMN-LABEL "Amount Today" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS NO-TAB-STOP SIZE 79.4 BY 10.91
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     F_Value_Date AT ROW 3.67 COL 16.6 COLON-ALIGNED AUTO-RETURN 
     ORDTRN-BRW AT ROW 1.52 COL 46.4 HELP
          "Available Records"
     LD_RefAmt AT ROW 5.1 COL 16.6 COLON-ALIGNED
     LD_CHARGE AT ROW 6.57 COL 16.6 COLON-ALIGNED AUTO-RETURN 
     LD_Amount AT ROW 2.24 COL 16.6 COLON-ALIGNED
     ld_totvalue AT ROW 10.95 COL 15.6 COLON-ALIGNED
     LD_totamt AT ROW 8.1 COL 16.6 COLON-ALIGNED
     RECT-156 AT ROW 1.48 COL 1.8
     RECT-157 AT ROW 10.19 COL 1.8
     "Account Information" VIEW-AS TEXT
          SIZE 19.8 BY .67 AT ROW 9.81 COL 4.6
          FGCOLOR 12 FONT 4
     "Transaction Information" VIEW-AS TEXT
          SIZE 23.6 BY .67 AT ROW 1.24 COL 6.6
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
      TABLE: T-ALPSUBS T "NEW SHARED" NO-UNDO ims ALPSUBS
      TABLE: T-ORDTRN T "NEW SHARED" NO-UNDO ims ORDTRN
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
         TITLE              = "Settlement For Loan Transaction"
         COLUMN             = 27.8
         ROW                = 3.05
         HEIGHT             = 20.86
         WIDTH              = 129.2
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
/* BROWSE-TAB ORDTRN-BRW F_Value_Date MAIN-FRAME */
/* SETTINGS FOR FILL-IN F_Value_Date IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LD_Amount IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CHARGE IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LD_RefAmt IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LD_totamt IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_totvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ORDTRN-BRW
/* Query rebuild information for BROWSE ORDTRN-BRW
     _TblList          = "Temp-Tables.T-ORDTRN,ims.FUNDS WHERE Temp-Tables.T-ORDTRN ..."
     _Options          = "SHARE-LOCK"
     _TblOptList       = ",,"
     _Where[1]         = "T-ORDTRN.PIN = PI_PIN AND 
T-ORDTRN.Acc_Key = PC_ACCKEY and
lookup(""closed"",T-ORDTRN.OrdTrn_stlref) = 0 AND 
T-ORDTRN.OrdTrn_Value < 0"
     _JoinCode[2]      = "FUNDS.FundCode = Temp-Tables.T-ORDTRN.FundCode
and funds.fundtype <> '3'"
     _FldNameList[1]   > Temp-Tables.T-ORDTRN.OP_DATE
"T-ORDTRN.OP_DATE" ? ? "date" ? ? ? ? ? ? no ? no no "16" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ORDTRN.Value_Date
"T-ORDTRN.Value_Date" ? ? "date" ? ? ? ? ? ? no ? no no "16" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" "Value" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"round(T-ORDTRN.OrdTrn_Amtoday,li_curdes)" "Amount Today" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no "Amount Today" no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE ORDTRN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Settlement For Loan Transaction */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Settlement For Loan Transaction */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_Value_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_Value_Date MAIN-WIN
ON LEAVE OF F_Value_Date IN FRAME MAIN-FRAME /* Value Date */
DO:
  DEF VAR ld_date AS DATE NO-UNDO.
  ASSIGN ld_date = f_value_date
         {&self-name}.
  IF LD_DATE <> F_VALUE_DATE THEN DO:
     /*
     IF F_VALUE_DATE < T-ORDTRN.VALUE_DATE THEN DO:
        MESSAGE "Invalid Value Date".
        ASSIGN f_value_date = ld_date.
        DISPLAY f_value_date WITH FRAME main-frame.
        RETURN NO-APPLY.
     END.
     */
     RUN Update_Temp.
     /*RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, f_value_date, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
     ASSIGN LD_TOTVALUE = LD_CASHVALUE.*/
     DISPLAY ld_totvalue WITH FRAME main-frame.
     RUN open_query.
     IF RETURN-VALUE <> "" THEN DO:
        ASSIGN ld_amount = 0
/*                ld_interest = 0 */
               ld_charge = 0.
        DISPLAY ld_amount /*ld_interest*/ ld_charge WITH FRAME main-frame.
        APPLY "ENTRY" TO SELF.
     END.
     APPLY "ENTRY" TO ORDTRN-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Amount MAIN-WIN
ON LEAVE OF LD_Amount IN FRAME MAIN-FRAME /* Loan Amount */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CHARGE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CHARGE MAIN-WIN
ON LEAVE OF LD_CHARGE IN FRAME MAIN-FRAME /* Charges */
DO:
  ASSIGN {&self-name}.
  ASSIGN ld_totamt = LD_RefAmt + LD_CHARGE.
  DISPLAY ld_totamt WITH FRAME main-frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_RefAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_RefAmt MAIN-WIN
ON LEAVE OF LD_RefAmt IN FRAME MAIN-FRAME /* Refund Amt */
DO:
  ASSIGN {&self-name}.
  APPLY "Leave" TO LD_CHARGE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_totamt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_totamt MAIN-WIN
ON LEAVE OF LD_totamt IN FRAME MAIN-FRAME /* Total Due */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ORDTRN-BRW
&Scoped-define SELF-NAME ORDTRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDTRN-BRW MAIN-WIN
ON ENTRY OF ORDTRN-BRW IN FRAME MAIN-FRAME
DO:
  {incl\tm-fixavc.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDTRN-BRW MAIN-WIN
ON VALUE-CHANGED OF ORDTRN-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE t-ORDTRN THEN DO:
      ASSIGN ld_amtround = round(t-ORDTRN.OrdTrn_Amtoday,li_curdes)
/*              LD_interest = abs(ld_amtround) - abs(t-ORDTRN.OrdTrn_Value) */
             ld_amount = abs(t-ORDTRN.OrdTrn_Amtoday)
             LD_RefAmt = abs(t-ORDTRN.OrdTrn_Amtoday).
             /*LD_CHARGE = ROUND((ld_amount + LD_interest) * ld_ChargePct / 100 , 2).*/
  END.
  ELSE ASSIGN /* LD_INTEREST = 0 */
              LD_AMOUNT = 0 
              LD_CHARGE = 0.
  ASSIGN ld_totamt = LD_RefAmt + LD_CHARGE.
  DISPLAY ld_totamt ld_amount LD_RefAmt F_Value_Date LD_CHARGE WITH FRAME MAIN-FRAME.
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
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "".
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
  DISPLAY F_Value_Date LD_RefAmt LD_CHARGE LD_Amount ld_totvalue LD_totamt 
      WITH FRAME MAIN-FRAME.
  ENABLE F_Value_Date ORDTRN-BRW LD_RefAmt LD_CHARGE RECT-156 RECT-157 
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
DO WITH FRAME MAIN-FRAME.
      DEF VAR ld_todate AS DATE NO-UNDO.
      DEF VAR PC_list   AS CHAR NO-UNDO.
      DEF VAR PC_VALUE  AS CHAR NO-UNDO.


      FIND FIRST T-POLCOM   SHARE-LOCK NO-WAIT NO-ERROR. 
      IF NOT AVAILABLE T-POLCOM THEN DO:
         MESSAGE "Invalid Policy Record".
         ASSIGN ll_error = YES.
         RETURN "ERROR".
      END.
      IF lookup(t-polcom.STATUS_code,"I,A,X") = 0 THEN DO: 
         MESSAGE "Cannot apply Loan Setlement on this Policy!"  
                 VIEW-AS ALERT-BOX information BUTTONS OK.
         ASSIGN ll_error = YES.
         RETURN "error".  
      END.
      FIND currency WHERE currency.cur_code = t-polcom.cur_code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE currency THEN DO:
          MESSAGE "Currency Record Not Found!".
          RETURN "ERROR".
      END.
      ASSIGN LC_product = t-polcom.product
             li_policyno = t-polcom.policy_no
             LD_AMTODAY = 0
             LD_INT     = 0 
             li_curdes  = currency.nbr_dec
             PI_PIN     = T-POLCOM.PIN 
             PC_ACCKEY  = T-POLCOM.PRODUCT + "/" + STRING(T-POLCOM.POLICY_NO) + "/" + "LOAN"
             PC_ACCKEYR = T-POLCOM.PRODUCT + "/" + STRING(T-POLCOM.POLICY_NO) + "/" + "LNR".

      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"TransChgLoan","",output LC_work).
      ld_ChargePct = DEC(LC_work).
      
      FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
      
      ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
             LC_type = "0"
             f_value_date = TODAY.
      RUN Update_Temp.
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
RUN OPEN_query.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE open_query MAIN-WIN 
PROCEDURE open_query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
{&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
    APPLY "ENTRY" TO ORDTRN-BRW.
   GET FIRST ordtrn-brw.
   IF NOT available t-ordtrn THEN DO:
      MESSAGE "No Loan Transactions are available".
      RETURN "error".
   END.

END.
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
DEF VAR LC_LtrRef AS CHAR NO-UNDO.
DEF VAR LC_LtrTyp AS CHAR NO-UNDO.
DEF VAR LC_LIST   AS CHAR NO-UNDO.
DEF VAR LJ        AS INT  NO-UNDO.
DEF VAR LL_GenLtr AS LOG  NO-UNDO.
DEF VAR li        AS INT  NO-UNDO.
DEF VAR LC_ref    AS CHAR NO-UNDO. 
DEF VAR LC_stlref  AS CHAR NO-UNDO. 

RUN VALIDATE.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"LoanFundCode",T-POLCOM.CUR_CODE,output LC_work).
IF RETURN-VALUE <> "" OR LC_work = "" THEN DO:
   MESSAGE "Fund Code for Loan Transactions Not Declared !".
   RETURN "Error".
END.
/*
MESSAGE "Do You wish to Generate Letter Now ?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE " " UPDATE LL_GenLtr.
*/
FILL_Trans:
DO TRANSACTION
   ON ERROR  UNDO FILL_Trans,  RETURN "ERROR"
   ON ENDKEY UNDO FILL_Trans,  RETURN "ERROR"
   ON STOP   UNDO FILL_Trans,  RETURN "ERROR"
   ON QUIT   UNDO FILL_Trans,  RETURN "ERROR":


    FIND FIRST T-ULPTRANS SHARE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE t-ulptrans THEN DO:
       MESSAGE "Invalid Transaction Record".
       UNDO FILL_TRANS, RETURN "ERROR".
    END.

    ASSIGN LC_list = "loanSTL="    + STRING(LD_Refamt)   + "|" . 

    ASSIGN t-ulptrans.trn_type = "X"
           T-ulptrans.trn_vdate    = f_value_date 
           T-ULPTRANS.FIXED_STAMPS = 0 
           T-ULPTRANS.TRN_SHDR = "3" 
           T-ULPTRANS.Acc_Type = "LNR" 
           T-ULPTRANS.Surr_out_Acc = LC_list.
             
    ASSIGN cFundsList            = lc_work 
           cFundsPct             = "100"
           T-ulptrans.trn_amount = LD_RefAmt /*ld_totamt - ld_charge*/
           T-ulptrans.trn_FEES   = ld_charge
           t-ulptrans.fund_out   = cFundsList + "|" + cFundsPct.

    IF t-polcom.agencyno > 100 AND t-POLCOM.Pay_Mode = "K" THEN DO:
       T-ULPTRANS.CC_SEQ = 1.
    END.
    ASSIGN T-ULPTRANS.Trn_refer = NEXT-VALUE(trnseq).
    FOR EACH T-ULPTRANS:
        CREATE ULPTRANS.
        BUFFER-COPY T-ULPTRANS TO ULPTRANS.
    END.
    FIND FIRST T-ULPTRANS NO-WAIT NO-ERROR.
    ASSIGN T-ulptrans.trn_amount = LD_RefAmt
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

    FIND CURRENT tt-ulptrans NO-LOCK NO-ERROR.
/*if loan amount = partial amount then do the bellow or
  if for each ulptrans where T-ULPTRANS.Surr_out_Acc contains key ordtrn then add the amount */
    FIND ordtrn WHERE ORDTRN.OrdTrn_Fiscal  = T-ORDTRN.OrdTrn_Fiscal 
                  AND ORDTRN.OrdTrn_Station = T-ORDTRN.OrdTrn_Station 
                  AND ORDTRN.OrdTrn_No      = T-ORDTRN.OrdTrn_No
                  AND ORDTRN.OrdTrn_Seq     = T-ORDTRN.OrdTrn_Seq
                  NO-WAIT NO-ERROR.
    IF NOT AVAILABLE ordtrn THEN DO:
        MESSAGE "Could not Find the original Loan transaction!".
        UNDO FILL_TRANS, RETURN "ERROR".
    END.

    DO LJ = 1 TO NUM-ENTRIES(TT-ULPTRANS.TRN_HDR," "):
       ASSIGN LC_WORK = TRIM(ENTRY(LJ,TT-ULPTRANS.TRN_HDR," ")).
       IF LC_WORK BEGINS "#O" THEN DO:
          ASSIGN ORDTRN.OrdTrn_stlref = ORDTRN.OrdTrn_stlref + "," + SUBSTR(LC_WORK,3).
          /*LEAVE.*/
       END.
    END. 
    IF LD_RefAmt = LD_Amount THEN ASSIGN ORDTRN.OrdTrn_stlref = ORDTRN.OrdTrn_stlref + ",Closed" .
    ASSIGN ORDTRN.OrdTrn_stlref = (IF substr(ORDTRN.OrdTrn_stlref,1,1) = "," THEN SUBSTR(ORDTRN.OrdTrn_stlref,2) ELSE ORDTRN.OrdTrn_stlref)
           LC_stlref = ORDTRN.OrdTrn_stlref.
    
    RELEASE ORDTRN.

    IF LOOKUP("Closed",LC_stlref) > 0 THEN do:

        DO li = 1 TO NUM-ENTRIES(LC_stlref ):
          ASSIGN LC_ref = ENTRY(li,LC_stlref ).
         
          FOR EACH BFT-ordtrn WHERE BFT-ordtrn.Fiscal       = Entry(1,lc_ref,"-") AND 
                                    BFT-ordtrn.Station      = Entry(2,lc_ref,"-")   AND 
                                    BFT-oRDTRN.Order_No     = int(Entry(3,lc_ref,"-")) AND
                                    BFT-ordtrn.acc_key      = PC_ACCKEYR AND 
                                    BFT-ORDTRN.FundCode     = T-ORDTRN.FundCode EXCLUSIVE-LOCK : 
               
               IF BFT-ORDTRN.OrdTrn_stlref = "Closed" THEN NEXT.
               ASSIGN BFT-ORDTRN.OrdTrn_stlref = "Closed".
          END.
        END. 
    END.

    ASSIGN LC_LtrRef = "" .
/*
    IF LL_GenLtr THEN DO:
       LC_LtrTyp =  (IF tg_requested THEN "PA" ELSE "LA").
       RUN insur\prod\alp\transactions\gen_trs_ltr.p(LC_LtrTyp,OUTPUT LC_LtrRef).
       IF RETURN-VALUE <> "" THEN UNDO FILL_TRANS, RETURN RETURN-VALUE.
       /*
       IF LC_LtrRef <> "" THEN DO:
          RUN Insur\LETTERS\OneLtr.p(LC_LtrRef).
       END.
       */
    END.
    */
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Temp MAIN-WIN 
PROCEDURE Update_Temp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, f_value_date, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
ASSIGN LD_TOTVALUE = LD_CASHVALUE.

ASSIGN ld_RefAmtToday = 0.

FOR EACH T-ordtrn WHERE T-ordtrn.pin       = pi_pin AND 
                      T-ordtrn.acc_key   = PC_ACCKEY NO-LOCK:
  
  IF T-ORDTRN.OrdTrn_stlref = "" THEN NEXT.

  DO li = 1 TO NUM-ENTRIES(T-ORDTRN.OrdTrn_stlref):
      ASSIGN LC_ref = ENTRY(li,T-ORDTRN.OrdTrn_stlref).
      FOR EACH BT-ordtrn WHERE BT-ordtrn.Fiscal       = Entry(1,lc_ref,"-") AND 
                               BT-ordtrn.Station      = Entry(2,lc_ref,"-")   AND 
                               BT-ORDTRN.Order_No     = int(Entry(3,lc_ref,"-")) AND
                               BT-ordtrn.acc_key      = PC_ACCKEYR AND 
                               BT-ORDTRN.FundCode     = T-ORDTRN.FundCode NO-LOCK: 

           IF LOOKUP("Closed",BT-ORDTRN.OrdTrn_stlref) > 0 THEN NEXT.
           ASSIGN ld_RefAmtToday = ld_RefAmtToday +  BT-ORDTRN.OrdTrn_Amtoday.
      END.
  END. 
  ASSIGN T-ORDTRN.OrdTrn_Amtoday = T-ORDTRN.OrdTrn_Amtoday + ld_RefAmtToday.
  
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VALIDATE MAIN-WIN 
PROCEDURE VALIDATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF NOT AVAILABLE T-ORDTRN THEN DO:
    MESSAGE "You have to choose a Loan transaction to settle!".
    RETURN "You have to choose a Loan transaction to settle!".
END.
IF LD_RefAmt <= 0 OR f_value_date = ? OR ld_charge < 0 THEN DO:
   MESSAGE "Amount Cannot Be Negative !".
   RETURN "Amount Cannot Be Negative !".
END.

IF LD_RefAmt > LD_Amount THEN DO:
   MESSAGE "Invalid Refund Amount!" SKIP(1) "Maximum Amount " + STRING(abs(T-ORDTRN.OrdTrn_Amtoday)).
   RETURN "Invalid Refund Amount!".
END.

FIND polcom WHERE polcom.pol_serno = t-polcom.pol_serno NO-WAIT NO-ERROR.
IF NOT AVAILABLE polcom THEN RETURN "error".
/*
RUN INSUR\PROD\GETFLEETPRD.p (BUFFER POLCOM, OUTPUT LC_PRDALP,OUTPUT LI_FLTSEQ).
IF RETURN-VALUE <> "" THEN DO:
   RETURN "Can Not Find Fleet Record !" .
END.
*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

