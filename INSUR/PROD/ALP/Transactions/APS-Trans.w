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
/*&SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14



&SCOPED-DEFINE MAIN-TABLE       T-UNPAID
&SCOPED-DEFINE WHERE-CLAUSE     WHERE t-UNPAID.Prm_Status = LC_Status AND t-UNPAID.Product = LC_Product ~
                                AND t-UNPAID.Policy_No = LI_PolicyNo AND t-UNPAID.TotalUnpaid > 0  AND T-UNPAID.ReferCode <> "APS#" NO-LOCK, ~
                                EACH CURRENCY OF t-UNPAID NO-LOCK, ~
                                EACH t-alpsubs WHERE t-ALPSUBS.ReferCode = t-unpaid.refercode ~
                                AND t-alpsubs.serialno = t-unpaid.serialno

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

DEF SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.
DEF BUFFER b-unpaid FOR unpaid.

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
&Scoped-define BROWSE-NAME UNPAID-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-UNPAID CURRENCY T-ALPSUBS

/* Definitions for BROWSE UNPAID-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-UNPAID-BRW T-UNPAID.ReferCode ~
T-ALPSUBS.Endors_No T-UNPAID.DueDate CURRENCY.Cur_Short T-UNPAID.TotalFC ~
(T-UNPAID.TotalFC - T-UNPAID.PaidFC  - T-UNPAID.Discount - T-UNPAID.AddDiscountFC) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNPAID-BRW 
&Scoped-define QUERY-STRING-UNPAID-BRW FOR EACH T-UNPAID ~
      WHERE T-UNPAID.Prm_Status = LC_Status ~
 AND T-UNPAID.Product = LC_Product ~
 AND T-UNPAID.Policy_No = LI_PolicyNo ~
and T-UNPAID.totalunpaid > 0  ~
and T-UNPAID.ReferCode <> "APS#" NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-UNPAID.Cur_Code NO-LOCK, ~
      EACH T-ALPSUBS WHERE T-ALPSUBS.ReferCode  = T-UNPAID.ReferCode and ~
T-ALPSUBS.SerialNo  =  T-UNPAID.SerialNo NO-LOCK ~
    BY T-UNPAID.DueDate
&Scoped-define OPEN-QUERY-UNPAID-BRW OPEN QUERY UNPAID-BRW FOR EACH T-UNPAID ~
      WHERE T-UNPAID.Prm_Status = LC_Status ~
 AND T-UNPAID.Product = LC_Product ~
 AND T-UNPAID.Policy_No = LI_PolicyNo ~
and T-UNPAID.totalunpaid > 0  ~
and T-UNPAID.ReferCode <> "APS#" NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-UNPAID.Cur_Code NO-LOCK, ~
      EACH T-ALPSUBS WHERE T-ALPSUBS.ReferCode  = T-UNPAID.ReferCode and ~
T-ALPSUBS.SerialNo  =  T-UNPAID.SerialNo NO-LOCK ~
    BY T-UNPAID.DueDate.
&Scoped-define TABLES-IN-QUERY-UNPAID-BRW T-UNPAID CURRENCY T-ALPSUBS
&Scoped-define FIRST-TABLE-IN-QUERY-UNPAID-BRW T-UNPAID
&Scoped-define SECOND-TABLE-IN-QUERY-UNPAID-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-UNPAID-BRW T-ALPSUBS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-UNPAID-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-TABLES T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE T-ULPTRANS
&Scoped-Define ENABLED-OBJECTS tg_requested UNPAID-BRW RECT-156 RECT-157 
&Scoped-Define DISPLAYED-FIELDS T-ULPTRANS.Trn_Fees T-ULPTRANS.TRN_VDate ~
T-ULPTRANS.Trn_Amount 
&Scoped-define DISPLAYED-TABLES T-ULPTRANS
&Scoped-define FIRST-DISPLAYED-TABLE T-ULPTRANS
&Scoped-Define DISPLAYED-OBJECTS tg_requested ld_totdeduct ld_totvalue 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE ld_totdeduct AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total Amount" 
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
     SIZE 40 BY 7.62.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39.6 BY 3.05.

DEFINE VARIABLE tg_requested AS LOGICAL INITIAL no 
     LABEL "Requested By the Client ?" 
     VIEW-AS TOGGLE-BOX
     SIZE 30.8 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY UNPAID-BRW FOR 
      T-UNPAID, 
      CURRENCY, 
      T-ALPSUBS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNPAID-BRW MAIN-WIN _STRUCTURED
  QUERY UNPAID-BRW NO-LOCK DISPLAY
      T-UNPAID.ReferCode FORMAT "X(8)":U WIDTH 8
      T-ALPSUBS.Endors_No COLUMN-LABEL "Receipt No" FORMAT ">>>>>>>9":U
      T-UNPAID.DueDate FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(7)":U
      T-UNPAID.TotalFC COLUMN-LABEL "Total Amount" FORMAT "->,>>>,>>>,>>9.99<":U
      (T-UNPAID.TotalFC - T-UNPAID.PaidFC  - T-UNPAID.Discount - T-UNPAID.AddDiscountFC) COLUMN-LABEL "Unpaid Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 84.2 BY 10.91
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-ULPTRANS.Trn_Fees AT ROW 5 COL 17.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Charges" FORMAT "->>>,>>>,>>9.99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     tg_requested AT ROW 7.76 COL 8.4 HELP
          "Requested By the Client ?"
     ld_totdeduct AT ROW 6.38 COL 17.2 COLON-ALIGNED
     UNPAID-BRW AT ROW 1.52 COL 44 HELP
          "Available Records"
     T-ULPTRANS.TRN_VDate AT ROW 2.14 COL 17.2 COLON-ALIGNED
          LABEL "Value Date"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     T-ULPTRANS.Trn_Amount AT ROW 3.57 COL 17.2 COLON-ALIGNED
          LABEL "Premium"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     ld_totvalue AT ROW 10.43 COL 15.6 COLON-ALIGNED
     RECT-156 AT ROW 1.48 COL 1.8
     RECT-157 AT ROW 9.38 COL 1.8
     "Account Information" VIEW-AS TEXT
          SIZE 19.8 BY .67 AT ROW 9.1 COL 5.6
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
         TITLE              = "APS Transaction"
         COLUMN             = 40.4
         ROW                = 8.48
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
/* BROWSE-TAB UNPAID-BRW ld_totdeduct MAIN-FRAME */
/* SETTINGS FOR FILL-IN ld_totdeduct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_totvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNPAID-BRW
/* Query rebuild information for BROWSE UNPAID-BRW
     _TblList          = "Temp-Tables.T-UNPAID,ims.CURRENCY WHERE Temp-Tables.T-UNPAID ...,Temp-Tables.T-ALPSUBS WHERE Temp-Tables.T-UNPAID ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,"
     _OrdList          = "Temp-Tables.T-UNPAID.DueDate|yes"
     _Where[1]         = "T-UNPAID.Prm_Status = LC_Status
 AND T-UNPAID.Product = LC_Product
 AND T-UNPAID.Policy_No = LI_PolicyNo
and T-UNPAID.totalunpaid > 0 
and T-UNPAID.ReferCode <> ""APS#"""
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.T-UNPAID.Cur_Code"
     _JoinCode[3]      = "T-ALPSUBS.ReferCode  = T-UNPAID.ReferCode and
T-ALPSUBS.SerialNo  =  T-UNPAID.SerialNo"
     _FldNameList[1]   > Temp-Tables.T-UNPAID.ReferCode
"T-UNPAID.ReferCode" ? "X(8)" "character" ? ? ? ? ? ? no ? no no "8" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ALPSUBS.Endors_No
"T-ALPSUBS.Endors_No" "Receipt No" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   = Temp-Tables.T-UNPAID.DueDate
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-UNPAID.TotalFC
"T-UNPAID.TotalFC" "Total Amount" "->,>>>,>>>,>>9.99<" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"(T-UNPAID.TotalFC - T-UNPAID.PaidFC  - T-UNPAID.Discount - T-UNPAID.AddDiscountFC)" "Unpaid Amount" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE UNPAID-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* APS Transaction */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* APS Transaction */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg_requested
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg_requested MAIN-WIN
ON VALUE-CHANGED OF tg_requested IN FRAME MAIN-FRAME /* Requested By the Client ? */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Amount MAIN-WIN
ON LEAVE OF T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME /* Premium */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Fees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Fees MAIN-WIN
ON LEAVE OF T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME /* Charges */
DO:
  ASSIGN {&self-name}.
  ld_totdeduct = T-ulptrans.trn_amount + T-ULPTRANS.TRN_FEES.
  DISPLAY ld_totdeduct WITH FRAME main-frame.
  IF T-ULPTRANS.TRN_FEES >= T-ulptrans.trn_amount OR T-ULPTRANS.TRN_FEES < 0 THEN DO:
      MESSAGE "Invalid Fees Amount.".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.TRN_VDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.TRN_VDate MAIN-WIN
ON LEAVE OF T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME /* Value Date */
DO:
  ASSIGN {&self-name}.
        
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNPAID-BRW
&Scoped-define SELF-NAME UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPAID-BRW MAIN-WIN
ON END OF UNPAID-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPAID-BRW MAIN-WIN
ON ENTRY OF UNPAID-BRW IN FRAME MAIN-FRAME
DO:
  {incl\tm-fixavc.i}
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
  DISPLAY tg_requested ld_totdeduct ld_totvalue 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ULPTRANS THEN 
    DISPLAY T-ULPTRANS.Trn_Fees T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount 
      WITH FRAME MAIN-FRAME.
  ENABLE T-ULPTRANS.Trn_Fees tg_requested UNPAID-BRW RECT-156 RECT-157 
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

      FOR EACH t-unpaid:
          DELETE t-unpaid.
      END.
      FOR EACH t-alpsubs:
          DELETE t-alpsubs.
      END.
      
      FIND FIRST T-ULPTRANS SHARE-LOCK NO-WAIT NO-ERROR.
      FIND FIRST T-POLCOM   SHARE-LOCK NO-WAIT NO-ERROR.   
      ASSIGN LC_product = t-polcom.product
             li_policyno = t-polcom.policy_no
             t-ulptrans.trn_type = "W"
             LC_status = "U"
             LD_AMTODAY = 0
             LD_INT     = 0 .

      IF lookup(t-polcom.STATUS_code,"I,A") = 0 THEN DO: 
          MESSAGE "Cannot apply APS on this Policy!"  
          VIEW-AS ALERT-BOX information BUTTONS OK.
          ASSIGN ll_error = YES.
          RETURN "error".  
      END.

      FOR EACH unpaid WHERE unpaid.prm_status = "U" AND 
                            unpaid.product = t-polcom.product AND 
                            unpaid.policy_no = t-polcom.policy_no AND
          (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) > 0
          NO-LOCK
          BREAK BY UNPAID.DUEDATE :

          FIND b-unpaid WHERE b-unpaid.refercode = "APS#" AND 
                              b-unpaid.serialno = unpaid.serialno 
                              NO-LOCK NO-ERROR.
          IF AVAILABLE B-UNPAID THEN NEXT.

          FIND ALPSUBS WHERE ALPSUBS.REFERCODE = UNPAID.REFERCODE
                         AND ALPSUBS.SERIALNO  = UNPAID.SERIALNO NO-LOCK NO-ERROR.
          IF AVAILABLE alpsubs THEN DO:
             CREATE t-alpsubs.
             BUFFER-COPY alpsubs TO t-alpsubs.



              CREATE t-unpaid.
              BUFFER-COPY unpaid TO t-unpaid.
              t-unpaid.totalunpaid = (T-UNPAID.TotalFC - T-UNPAID.PaidFC  - T-UNPAID.Discount - T-UNPAID.AddDiscountFC). 
          END.
      END.


      FIND FIRST  T-unpaid NO-WAIT NO-ERROR.
      IF NOT AVAILABLE T-unpaid THEN do:
          MESSAGE "No Unpaid Record is Available 1".
          RETURN "Unpaid Record Not Found".
      END.
      Find FIRST t-alpsubs WHERE t-ALPSUBS.ReferCode = t-unpaid.refercode 
                             AND t-alpsubs.serialno = t-unpaid.serialno 
                             NO-WAIT NO-ERROR.
      IF NOT AVAILABLE t-alpsubs THEN DO:
          MESSAGE "No Unpaid Record is Available 2".
          RETURN "Unpaid Record Not Found".
      END.
      /*
      FIND b-unpaid WHERE b-unpaid.refercode = "APS#" AND 
                          b-unpaid.serialno = T-unpaid.serialno NO-LOCK NO-ERROR.
      IF AVAILABLE b-unpaid THEN do:
          MESSAGE "Cannot apply Process APS on this Policy!"  
          VIEW-AS ALERT-BOX information BUTTONS OK.
          RETURN "error".
      END.
      */
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"TransChgAPL","",output LC_work).
      ld_ChargePct = DEC(LC_work).
      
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
             ld_stamps  = round(SYSENV.LC_Fxd_Stp / li_rate,CURRENCY.Nbr_Dec)
             LC_list = "loan="    + STRING(ld_amtoday) + "|" + 
                       "LoanInt=" + STRING(ld_int)     + "|". 

     ASSIGN  T-ulptrans.trn_vdate    = T-unpaid.duedate
             T-ULPTRANS.FIXED_STAMPS = 0 /*STRING(LD_stamps)*/
             T-ULPTRANS.TRN_FEES     = ROUND((T-unpaid.totalunpaid / ((100 - ld_ChargePct) / 100)),2) - T-unpaid.totalunpaid
         /*(T-unpaid.totalunpaid * (ld_ChargePct / 100))*/
             T-ulptrans.trn_amount   = T-unpaid.totalunpaid
             T-ULPTRANS.TRN_HDR  = "#U" + t-unpaid.ReferCode + "/" + STRING(T-unpaid.SerialNo)
             T-ULPTRANS.TRN_SHDR = "3" 
             T-ULPTRANS.Acc_Type = "APS"
             T-ULPTRANS.Surr_out_Acc = LC_list
             ld_totamnt = T-unpaid.totalunpaid
             ld_totdeduct = T-ulptrans.trn_amount + T-ULPTRANS.TRN_FEES.
             
             

     ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
            LC_type = "0". 
     
     RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, t-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
     /*RUN INSUR\Prod\ALP\Transactions\GET_SOP.P (T-POLCOM.POL_SERNO,LC_ACC, LC_type, t-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).*/
     IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
     ASSIGN LD_TOTVALUE = LD_AVAILABLE.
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
   OPEN QUERY UNPAID-BRW
        FOR EACH T-UNPAID 
                 {&WHERE-CLAUSE}
              BY T-UNPAID.DueDate.
   IF AVAILABLE T-UNPAID THEN DO:
      GET FIRST UNPAID-BRW.
      REPOSITION UNPAID-BRW TO RECID RECID(T-UNPAID) NO-ERROR.
   END.
   
   /*APPLY "ENTRY" TO UNPAID-BRW.*/
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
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
DEF VAR LL_GenLtr AS LOG  NO-UNDO.
DEF VAR ld_intRate AS DEC  NO-UNDO.

DEF BUFFER UNPAPS FOR UNPAID.
DEF BUFFER UNPPOL FOR UNPAID.

DO WITH FRAME MAIN-FRAME:
   ASSIGN t-ulptrans.trn_fees.
END.

RUN VALIDATE_loan.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"LoanFundCode",T-POLCOM.CUR_CODE,output LC_work).
IF RETURN-VALUE <> "" OR LC_work = "" THEN DO:
   MESSAGE "Fund Code for Loan Transactions Not Declared !".
   RETURN "Error".
END.

MESSAGE "Do You wish to Generate Letter Now ?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE " " UPDATE LL_GenLtr.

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
    ASSIGN T-ULPTRANS.Surr_out_Acc = T-ULPTRANS.Surr_out_Acc +
                                     "Int_Rate=" + STRING(ld_intRate, ">>9.9<<") + "|".
   
    ASSIGN cFundsList            = lc_work 
           cFundsPct             = "100"
           T-ulptrans.trn_amount = - (ld_totamnt + T-ulptrans.trn_FEES)
           T-ulptrans.trn_FEES = - T-ulptrans.trn_FEES
         /*LD_TOTAMNT = TOTAL UNPAID + CHARGES  */
           t-ulptrans.fund_out   =  cFundsList + "|" + cFundsPct.

    ASSIGN T-ULPTRANS.Trn_refer = NEXT-VALUE(trnseq).
    FOR EACH T-ULPTRANS:
        CREATE ULPTRANS.
        BUFFER-COPY T-ULPTRANS TO ULPTRANS.
    END.
    
    FIND FIRST T-ULPTRANS NO-WAIT NO-ERROR.
    ASSIGN T-ulptrans.trn_amount = ld_totamnt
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
   
   /* MESSAGE "ld_intRate" ld_intRate.*/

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
    
    FIND CURRENT ULPTRANS NO-LOCK NO-ERROR.
    FIND UNPPOL WHERE UNPPOL.REFERCODE = "POL#" 
                  AND UNPPOL.SERIALNO  = ULPTRANS.SerialNo NO-LOCK NO-ERROR.
    IF NOT AVAIL UNPPOL THEN UNDO FILL_TRANS, RETURN "UNPPOL-NOT-FOUND".
    
    FIND UNPAPS WHERE UNPAPS.REFERCODE = "APS#" 
                  AND UNPAPS.SERIALNO  = ULPTRANS.SerialNo NO-LOCK NO-ERROR.
    IF NOT AVAIL UNPAPS THEN UNDO FILL_TRANS, RETURN "UNPAPS-NOT-FOUND".
    
    RUN INSUR\PROD\ALP\TRANSACTIONS\set-aps-topaid.P (BUFFER UNPAPS, BUFFER UNPPOL) . 
    IF RETURN-VALUE <> "" THEN MESSAGE "An Error Occured " + RETURN-VALUE skip(1)
                                       "Accounting Document Was Not Created"
                               VIEW-AS ALERT-BOX ERROR.
    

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

RUN INSUR\PROD\GETFLEETPRD.p (BUFFER POLCOM, OUTPUT LC_PRDALP,OUTPUT LI_FLTSEQ).
IF RETURN-VALUE <> "" THEN DO:
   RETURN "Can Not Find Fleet Record !" .
END.

/*run insur\prod\ALPGETSTR.p (LC_PRDALP,LI_FLTSEQ,"LoanCoefficient",T-polcom.cur_code,output lc_work).
pi_coef = INT(LC_work).
ld_loan = (ld_totvalue * (pi_coef / 100)).*/
ld_loan = ld_totvalue.
IF T-ULPTRANS.TRN_FEES >= T-ulptrans.trn_amount OR T-ULPTRANS.TRN_FEES < 0 THEN DO:
   MESSAGE "Invalid Fees Amount.".
   RETURN "Invalid Fees Amount.".
END.

IF (ld_totamnt + T-ULPTRANS.TRN_FEES) > ld_loan THEN DO:
   MESSAGE "The Maximum Loan Amount is " + string(ld_loan). 
   RETURN "The Maximum Loan Amount is " + string(ld_loan).
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

