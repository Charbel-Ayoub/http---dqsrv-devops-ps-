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
{incl\DQ-LOOKUP.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF
DEF SHARED VAR LL_RECMODIFIED AS LOG  NO-UNDO.
DEF SHARED VAR Lc_FleetMain     AS CHAR         NO-UNDO. 
DEF SHARED VAR Li_FleetStrNo    AS INT          NO-UNDO.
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
DEF VAR LD_AVAILABLE   AS DEC   NO-UNDO.
DEF VAR ld_Maxamount AS DEC NO-UNDO.
DEF VAR ld_Minamount AS DEC NO-UNDO.
DEF VAR ld_ComPct    AS DEC NO-UNDO.
DEF VAR LD_ComAmt    AS DEC NO-UNDO.
DEF VAR LD_AccumAmt  AS DEC NO-UNDO.
DEF VAR LD_IntPct    AS DEC NO-UNDO.
DEF VAR LC_UL        AS CHAR NO-UNDO.

DEF VAR LC_ACCK             AS CHAR INIT "" NO-UNDO.
DEF VAR LI_TrnRef           AS INT          NO-UNDO.
DEF VAR LL_ModAmt           AS LOG  INIT NO NO-UNDO.
DEF VAR LL_3UWMember        AS LOG          NO-UNDO.
DEF VAR LD_Date             AS DATE         NO-UNDO.
DEF VAR LC_FromFund         AS CHAR         NO-UNDO.

DEF VAR cProfileNo          AS char         NO-UNDO.
DEF VAR i_tot_pct           AS INT         NO-UNDO.
DEF VAR ld_sum AS INT NO-UNDO.
DEF SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.

DEF BUFFER b-unpaid FOR unpaid.

{INSUR\PROD\ALP\kyn-smaalp.i }
{insur\prod\alp\TRANSACTIONS\alptrn.i "new"}
{insur\prod\alp\TRANSACTIONS\ulptrans.i}
 
{INSUR\PROD\ALPSTR.I "SHARED"}
{INSUR\FUNDS\PLACEORDER.i "NEW"} /*PLACEORDER*/

DEFINE NEW SHARED TEMP-TABLE T-ORDPLACE NO-UNDO LIKE ORDPLACE.

DEFINE TEMP-TABLE T-FUNDUNITS NO-UNDO
FIELD FundCode          AS CHAR
FIELD InitUnits         AS DEC    
FIELD Percentage        AS DEC.



DEF BUFFER B-T-FUNDUNITS FOR T-FUNDUNITS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-FUNDUNITS T-ULPTRANS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-FUNDUNITS.FundCode T-FUNDUNITS.InitUnits T-FUNDUNITS.Percentage /*ENABLE T-FUNDUNITS.Percentage*/   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-FUNDUNITS
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME}     FOR EACH T-FUNDUNITS.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-FUNDUNITS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-FUNDUNITS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME T-ULPTRANS.TRN_VDate ~
T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME T-ULPTRANS.TRN_VDate ~
T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount ~
T-ULPTRANS.Trn_Fees 
&Scoped-define ENABLED-TABLES T-ULPTRANS
&Scoped-define FIRST-ENABLED-TABLE T-ULPTRANS
&Scoped-Define ENABLED-OBJECTS MAIN-BRW ld_netpay F_SHARE RECT-156 RECT-157 ~
RECT-163 
&Scoped-Define DISPLAYED-FIELDS T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount ~
T-ULPTRANS.Trn_Fees 
&Scoped-define DISPLAYED-TABLES T-ULPTRANS
&Scoped-define FIRST-DISPLAYED-TABLE T-ULPTRANS
&Scoped-Define DISPLAYED-OBJECTS ld_netpay ld_totvalue ld_bstvalue ~
ld_loanvalue F_SHARE 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount ~
T-ULPTRANS.Trn_Fees ld_netpay 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE F_SHARE AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 12.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ld_bstvalue AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Booster Account" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_loanvalue AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Loan Account" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_netpay AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Net Booster Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE ld_totvalue AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total State of Portfolio" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 75.6 BY 10.95.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 47.8 BY 10.95.

DEFINE RECTANGLE RECT-163
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 16.2 BY 2.29.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-FUNDUNITS SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      T-ULPTRANS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-FUNDUNITS.FundCode      FORMAT "X(6)"               WIDTH 10 LABEL "Funds"
      T-FUNDUNITS.InitUnits     FORMAT ">>>>>>>>9.9<<<<<":U WIDTH 16 LABEL "Avail Units"             
      T-FUNDUNITS.Percentage    FORMAT ">>9.99":U           WIDTH 8  LABEL "Share"      

      /*ENABLE T-FUNDUNITS.Percentage*/
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 41.6 BY 5.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 7.05 COL 17.2
     T-ULPTRANS.TRN_VDate AT ROW 2 COL 26.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Value Date"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          FGCOLOR 1 FONT 4
     T-ULPTRANS.Trn_Amount AT ROW 3.19 COL 3.2 AUTO-RETURN 
          LABEL "Total Booster Amount" FORMAT "->>>,>>>,>>>,>>9.99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-ULPTRANS.Trn_Fees AT ROW 4.48 COL 18 AUTO-RETURN 
          LABEL "Charges" FORMAT "->>>,>>>,>>>,>>9.99"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ld_netpay AT ROW 5.76 COL 26.6 COLON-ALIGNED AUTO-RETURN 
     ld_totvalue AT ROW 2.95 COL 106.2 COLON-ALIGNED
     ld_bstvalue AT ROW 6.76 COL 106.2 COLON-ALIGNED
     ld_loanvalue AT ROW 4.86 COL 106.2 COLON-ALIGNED
     F_SHARE AT ROW 7.95 COL 60.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     "Account Information" VIEW-AS TEXT
          SIZE 19.8 BY .67 AT ROW 1.24 COL 85
          FGCOLOR 12 FONT 4
     "Share %" VIEW-AS TEXT
          SIZE 11.6 BY .67 AT ROW 6.91 COL 62.8
          FGCOLOR 4 FONT 6
     "Transaction Information" VIEW-AS TEXT
          SIZE 23.6 BY .67 AT ROW 1.24 COL 7.8
          FGCOLOR 12 FONT 4
     "Switch To:" VIEW-AS TEXT
          SIZE 12 BY .67 AT ROW 7 COL 4.6
     RECT-156 AT ROW 1.62 COL 2
     RECT-157 AT ROW 1.62 COL 81
     RECT-163 AT ROW 7.05 COL 60.2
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
         TITLE              = "Booster Transaction"
         COLUMN             = 60.8
         ROW                = 8.91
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
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
/* SETTINGS FOR FILL-IN ld_bstvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_loanvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_netpay IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ld_totvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME
   ALIGN-L 2 EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN T-ULPTRANS.Trn_Fees IN FRAME MAIN-FRAME
   ALIGN-L 2 EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
    FOR EACH T-FUNDUNITS.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "Temp-Tables.T-ULPTRANS"
     _Query            is OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Booster Transaction */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Booster Transaction */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_SHARE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_SHARE MAIN-WIN
ON LEAVE OF F_SHARE IN FRAME MAIN-FRAME
DO:
    
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN 
    ASSIGN LL_RECMODIFIED = TRUE
           {&SELF-NAME}.

    IF F_Share > 100 THEN DO:
        MESSAGE "Invalid share.".
        RETURN NO-APPLY.
    END.
   
    IF AVAIL T-FUNDUNITS THEN 
        ASSIGN T-FUNDUNITS.Percentage = f_share.
    /*added on 06-03-2006*/
    ASSIGN LD_SUM = 0.
    FOR EACH  B-T-FUNDUNITS NO-LOCK:
          ASSIGN LD_SUM = LD_SUM +  B-T-FUNDUNITS.Percentage.
    END.
    IF LD_Sum > 100 THEN DO:
        MESSAGE "Total Funds Percentage Must Be Equal To 100%.".
        ASSIGN T-FUNDUNITS.Percentage = 0
               LD_SUM = 0.   
        RETURN NO-APPLY.
    END.
    /**/
    MAIN-BRW:REFRESH().
    APPLY "ENTRY" TO MAIN-BRW.                  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_SHARE MAIN-WIN
ON RETURN OF F_SHARE IN FRAME MAIN-FRAME
DO:
    APPLY "LEAVE" TO SELF.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_netpay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_netpay MAIN-WIN
ON LEAVE OF ld_netpay IN FRAME MAIN-FRAME /* Net Booster Amount */
DO:
  IF {&self-name} <> DECIMAL(ld_netpay:SCREEN-VALUE) THEN DO:
      ASSIGN {&self-name}.
      ASSIGN T-ULPTRANS.TRN_FEES = round(ld_netpay / ((100 - ld_chargepct) / 100),2) - ld_netpay
                                /*round(ld_netpay * ( ld_chargepct / 100),2)*/
             T-ULPTRANS.TRN_AMOUNT = ld_netpay + T-ULPTRANS.TRN_FEES.
      DISPLAY T-ULPTRANS.TRN_FEES T-ULPTRANS.TRN_AMOUNT WITH FRAME MAIN-FRAME.
      IF T-ULPTRANS.TRN_AMOUNT < ld_minamount OR T-ULPTRANS.TRN_AMOUNT > ld_maxamount THEN DO:
         MESSAGE "Invalid Booster Amount min. is: " STRING(ld_minamount) " - and maximum is: " STRING(ld_maxamount).
         RETURN NO-APPLY.
      END.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    ASSIGN F_SHARE = (IF AVAILABLE T-FUNDUNITS THEN T-FUNDUNITS.Percentage ELSE 0).
    DISPLAY F_SHARE WITH FRAME MAIN-FRAME.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.Trn_Amount MAIN-WIN
ON LEAVE OF T-ULPTRANS.Trn_Amount IN FRAME MAIN-FRAME /* Total Booster Amount */
DO:
  ASSIGN {&self-name}.
  IF T-ULPTRANS.TRN_AMOUNT < ld_minamount OR T-ULPTRANS.TRN_AMOUNT > ld_maxamount THEN DO:
     MESSAGE "Invalid Booster Amount min. is: " STRING(ld_minamount) " - and maximum is: " STRING(ld_maxamount).
     RETURN NO-APPLY.
  END.
 
  /*MESSAGE LD_CASHVALUE.
  IF (LD_CASHVALUE <=  T-ULPTRANS.TRN_AMOUNT) THEN MESSAGE "Loan Ammount exceeded the cash value".*/
  /*ASSIGN ld_netpay = round(T-ULPTRANS.TRN_AMOUNT / ((100 + ld_chargepct) / 100),2)
         T-ULPTRANS.TRN_FEES = T-ULPTRANS.TRN_AMOUNT - ld_netpay.*/
  
  ASSIGN T-ULPTRANS.TRN_FEES = round(T-ULPTRANS.TRN_AMOUNT * (ld_chargepct / 100),2)
         ld_netpay = T-ULPTRANS.TRN_AMOUNT - T-ULPTRANS.TRN_FEES.
  
  DISPLAY T-ULPTRANS.TRN_FEES ld_netpay WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.Trn_Fees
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
  DEF VAR ld_savdate AS DATE NO-UNDO.
  ASSIGN ld_savdate = {&self-name}
         {&self-name}.
  IF {&self-name} > TODAY /*OR {&self-name} < (TODAY - 31)*/ OR {&self-name} <= t-polcom.FIRSTinception  THEN DO:
      MESSAGE "Invalid Transaction date!".
      ASSIGN {&self-name} = Ld_savdate.
      RETURN NO-APPLY.
  END.
  IF {&self-name} <> Ld_savdate THEN do:
     RUN SET_sop.
  END.
  DISPLAY LD_TOTVALUE ld_bstvalue ld_loanvalue WITH FRAME MAIN-FRAME.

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
/* terminate it.
                                                        */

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
  DISPLAY ld_netpay ld_totvalue ld_bstvalue ld_loanvalue F_SHARE 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ULPTRANS THEN 
    DISPLAY T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount T-ULPTRANS.Trn_Fees 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW T-ULPTRANS.TRN_VDate T-ULPTRANS.Trn_Amount 
         T-ULPTRANS.Trn_Fees ld_netpay F_SHARE RECT-156 RECT-157 RECT-163 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_funds MAIN-WIN 
PROCEDURE Fill_funds :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_I            AS INT  NO-UNDO.
DEF VAR LC_FundCodes    AS CHAR NO-UNDO.
ASSIGN i_tot_pct = 0.
DO WITH FRAME MAIN-FRAME:    
    FOR EACH PRODFUND WHERE PRODFUND.Product         = Lc_FleetMain
                        AND PRODFUND.Str_No          = Li_FleetStrNo 
                        AND PRODFUND.ProdFund_Status <> "S" NO-LOCK,
        EACH FUNDS WHERE FUNDS.FundCode      = PRODFUND.FundCode 
                     AND FUNDS.Cur_Code      = T-POLCOM.CUR_CODE
                     AND FUNDS.FundType      <> "3" 
                     AND FUNDS.LoanAccount   = NO NO-LOCK:
        
        ASSIGN LC_FundCodes = LC_FundCodes + "," + FUNDS.FundCode.
    END.

    ASSIGN LC_FundCodes             =  SUBSTR(LC_FundCodes,2).
    FOR EACH T-FUNDUNITS:
        DELETE T-FUNDUNITS.
    END.

    DO LI_I = 1 TO NUM-ENTRIES(LC_FundCodes):
        CREATE T-FUNDUNITS.
        ASSIGN T-FUNDUNITS.FundCode = ENTRY(LI_I,LC_FundCodes).                
    END.

    DO LI_I = 1 TO NUM-ENTRIES(LC_FundCodes):
        FOR EACH FUNDBAL WHERE FUNDBAL.Fiscal_Year = STRING(YEAR(TODAY)) 
                           AND FUNDBAL.PIN         = T-POLCOM.PIN
                           AND FUNDBAL.ACC_KEY     BEGINS t-polcom.product + "/" + STRING(t-polcom.policy_no) + "/" 
                           AND FUNDBAL.FUNDCODE    = ENTRY(LI_I,LC_FundCodes) NO-LOCK,
            EACH T-FUNDUNITS WHERE T-FUNDUNITS.FundCode = FUNDBAL.FundCode:
            ASSIGN T-FUNDUNITS.InitUnits = FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14].
        END.
    END.        
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetAccumAmt MAIN-WIN 
PROCEDURE GetAccumAmt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:    STILL UNDER CREATION  
------------------------------------------------------------------------------*/
/*
DEF VAR LD_Date   AS DATE NO-UNDO.
DEF VAR LD_BSTAmt AS DEC  NO-UNDO.
DEF VAR LD_IntPct AS DEC  NO-UNDO.
DEF VAR LI_PERIOD AS INT  NO-UNDO.

ASSIGN LD_Date   = T-ulptrans.trn_vdate 
       LD_BSTAmt = T-ULPTRANS.TRN_AMOUNT - T-ULPTRANS.TRN_FEES.

DO WHILE LD_Date <= T-POLCOM.EXPIRY:
    LI_PERIOD   = DATE(12,31,YEAR(LD_Date)) - LD_DATE.
    LD_AccumAmt = LD_AccumAmt + (LD_BSTAmt * LD_IntPct * LI_PERIOD) / 365000.
    LD_Date     = DATE(12,31,YEAR(LD_Date) + 1).
END.
*/


RETURN "".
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

FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.

 DO WITH FRAME MAIN-FRAME.
      DEF VAR ld_todate AS DATE NO-UNDO.
      DEF VAR LC_acc    AS CHAR NO-UNDO.
      DEF VAR PC_list   AS CHAR NO-UNDO.
      DEF VAR PC_VALUE  AS CHAR NO-UNDO.

      DEF VAR ld_amtoday   AS DEC INIT 0 NO-UNDO.
      DEF VAR ld_int       AS DEC INIT 0 NO-UNDO.
      DEF VAR LC_list      AS CHAR       NO-UNDO.

      FIND FIRST T-ULPTRANS SHARE-LOCK NO-WAIT NO-ERROR.
      FIND FIRST T-POLCOM   SHARE-LOCK NO-WAIT NO-ERROR.   

      ASSIGN LC_product = t-polcom.product
             li_policyno = t-polcom.policy_no
             t-ulptrans.trn_type = "I"
             LC_status = "U"
             LD_AMTODAY = 0
             LD_INT     = 0 .

      IF lookup(t-polcom.STATUS_code,"I,A") = 0 THEN DO: 
          MESSAGE "Cannot apply Booster to this Policy!"  
          VIEW-AS ALERT-BOX information BUTTONS OK.
          ASSIGN ll_error = YES.
          RETURN "error".  
      END.
      
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"AcqIrregularRates",T-POLCOM.cur_code,output LC_work).
      ld_ChargePct = DEC(LC_work).
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"ComIrregularRates",T-POLCOM.cur_code,output LC_work).
      ld_ComPct = DEC(LC_work).
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"MinBooster",T-POLCOM.cur_code,output LC_work).
      ld_minamount = DEC(LC_work).
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"MaxBooster",T-POLCOM.cur_code,output LC_work).
      ld_Maxamount = DEC(LC_work).
      /************************Modified**********************************/
      run insur\prod\alpgetstr.p(T-polcom.product,T-polcom.Str_No,"TchRate",T-polcom.cur_code,OUTPUT LC_work).
      ASSIGN LD_IntPct = dec(lc_work).
      run insur\prod\alpgetstr.p(T-polcom.product,T-polcom.Str_No,"UnitLnkPlan",T-polcom.cur_code,OUTPUT LC_work).
      ASSIGN LC_UL = lc_work.
      /*****************************************************************/
      
      FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
      
      FIND PRODSTR WHERE PRODSTR.Product = T-POLCOM.Product
                     AND PRODSTR.Str_No  = T-POLCOM.Str_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODSTR THEN RETURN "NO-PRODSTR".

      FIND PRODUCT WHERE PRODUCT.Product = T-POLCOM.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".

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
             T-ULPTRANS.Acc_Type     = "BST"
             T-ULPTRANS.trn_cost     = 0 /*T-POLCOM.Fixed_Stamps*/ .

/* FILL FUNDS ************************************************************/            
      FIND FIRST T-STRALP NO-LOCK NO-ERROR.
           
      RUN SET_Sop.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    
      RUN Fill_Funds.        
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
/*************************************************************************/

     /*
     ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
            LC_type = "0". 
     RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, t-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
     IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
     ASSIGN LD_TOTVALUE = LD_SOP.
     */       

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
DEF VAR LC_LtrRef    AS CHAR NO-UNDO.
DEF VAR LC_LtrTyp    AS CHAR NO-UNDO.
DEF VAR LC_FUNDLIST  AS CHAR NO-UNDO.
DEF VAR LC_FUNDPCT   AS CHAR NO-UNDO.
DEF VAR LC_fund_in   AS CHAR NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.
DEF VAR LC_FundPrint AS CHAR NO-UNDO.
ASSIGN LC_FUNDLIST = ""
       LC_FUNDPCT  = ""
       cFundsList  = ""
       cFundsPct   = ""
       LC_FundPrint = "".

DO WITH FRAME MAIN-FRAME:
    ASSIGN {&list-2}.
END.

RUN VALIDATE_BST.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

FILL_Trans:
DO TRANSACTION
   ON ERROR  UNDO FILL_Trans,  RETURN "ERROR"
   ON ENDKEY UNDO FILL_Trans,  RETURN "ERROR"
   ON STOP   UNDO FILL_Trans,  RETURN "ERROR"
   ON QUIT   UNDO FILL_Trans,  RETURN "ERROR":
    
    FIND POLCOM WHERE POLCOM.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAIL POLCOM THEN RETURN "POLCOM NOT FOUND".

    /*rima*/
    FOR EACH T-FUNDUNITS :
        LC_FundPrint   = LC_FundPrint + "," + STRING(T-FUNDUNITS.Percentage).
        IF T-FUNDUNITS.Percentage <> 0 THEN DO:
             IF cFundsList = "" THEN ASSIGN cFundsList  = T-FUNDUNITS.FundCode.
             ELSE cFundsList   = cFundsList + "," + T-FUNDUNITS.FundCode.
    
            IF    cFundsPct   = "" THEN ASSIGN cFundsPct  = STRING(T-FUNDUNITS.Percentage).
            ELSE  cFundsPct   = cFundsPct + "," + STRING(T-FUNDUNITS.Percentage).
        END.
     END.
     
    MESSAGE "cFundsPct: " cFundsPct.

    DO I = 1 TO NUM-ENTRIES(cFundsList,","):
       IF DEC(ENTRY(I,cFundsPct,",")) > 0 THEN
          ASSIGN LC_FUNDLIST = LC_FUNDLIST + "," + ENTRY(I,cFundsList,",")
                 LC_fundpct = LC_fundpct + "," + ENTRY(I,cFundsPct,",").
    END.

    IF SUBSTR(LC_fundlist,1,1) = "," THEN
       ASSIGN LC_fundlist  = substr(LC_fundlist,2)
              LC_fundpct   = SUBSTR(LC_fundpct,2)
              LC_FundPrint = SUBSTR(LC_FundPrint,2)
              cProfileNo   =  ENTRY(1,T-SMAALP.PRMFND, "|"). /*rima*/
    
    ASSIGN LC_fund_in =  cProfileNo + "|" + "=" + "|" +
                         LC_fundlist + "|" +
                         LC_fundpct  + "|" +
                         "NO|" + "|" + "|" + "|".
  /*MESSAGE  LC_fundlist LC_fundpct.*/
   /*rima*/
    ASSIGN /*cFundsList          = ENTRY(3,smaalp.prmfnd,"|")
           cFundsPct             = ENTRY(4,smaalp.prmfnd,"|") */
           T-ulptrans.trn_amount = T-ulptrans.trn_amount
           T-ulptrans.trn_FEES   = T-ulptrans.trn_FEES
           t-ulptrans.fund_out   = "" 
           t-ulptrans.fund_in    = LC_fund_in  /*rima*/
           LD_ComAmt             = ROUND((T-ulptrans.trn_amount * LD_ComPct) / 100,CURRENCY.Nbr_Dec)
           T-ULPTRANS.Surr_out_Acc = "COM_AMT=" + STRING(LD_ComAmt) + "|"
                                    + "NET_AMT=" + STRING(T-ULPTRANS.TRN_AMOUNT /* - T-ULPTRANS.TRN_FEES*/) + "|".
    RUN INSUR\PROD\ALP\TRANSACTIONS\ACUM-INT.P(BUFFER POLCOM,OUTPUT LD_AccumAmt).
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE RETURN-VALUE.
        UNDO FILL_TRANS,RETURN RETURN-VALUE.
    END.
    
    ASSIGN T-ULPTRANS.Trn_refer = NEXT-VALUE(trnseq).
    FOR EACH T-ULPTRANS:
        CREATE ULPTRANS.
        BUFFER-COPY T-ULPTRANS TO ULPTRANS.
    END.
    FIND FIRST T-ULPTRANS NO-WAIT NO-ERROR.
   
   
    RUN insur\prod\ALP\IssueBSTPrm.p (BUFFER POLCOM, BUFFER PRODUCT, BUFFER PRODSTR, BUFFER SYSENV, BUFFER T-ULPTRANS).
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE RETURN-VALUE.
        UNDO FILL_TRANS,RETURN RETURN-VALUE.
    END.
    FIND CURRENT ULPTRANS NO-WAIT NO-ERROR.
    ASSIGN ULPTRANS.ReferCode = T-ULPTRANS.ReferCode 
           ULPTRANS.SerialNo  = T-ULPTRANS.SerialNo.  

    ASSIGN LC_LtrRef = "" 
           LC_LtrTyp =  "BT"
           T-ULPTRANS.Surr_out_Acc = T-ULPTRANS.Surr_out_Acc + "SUBSERNO=" + STRING(ULPTRANS.SerialNo) + "|" 
                                    + "ACC_AMT=" + STRING(LD_AccumAmt) + "|" 
                                    + "LC_UL=" + LC_UL + "|"  
                                    + "LD_IntPct=" + string(LD_IntPct) + "|" + "cFundsPct=" + LC_FundPrint + "|".

    /*MESSAGE T-ULPTRANS.Surr_out_Acc.*/
    FOR EACH TT-ULPTRANS:
        DELETE TT-ULPTRANS.
    END.
    FIND CURRENT T-ulptrans NO-LOCK NO-ERROR.
    CREATE tt-ULPTRANS.
    BUFFER-COPY T-ULPTRANS TO TT-ULPTRANS.
   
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SET_SOP MAIN-WIN 
PROCEDURE SET_SOP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" 
        LC_type = "0". 
 RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, t-ulptrans.trn_vdate, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
 IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
 ASSIGN LD_TOTVALUE = LD_SOP
        ld_loanvalue = 0
        LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/APS".

 FOR EACH T-ordtrn WHERE T-ORDTRN.PIN = T-POLCOM.PIN 
                     AND T-ORDTRN.ACC_KEY = LC_ACC NO-LOCK:
     ASSIGN ld_loanvalue = ld_loanvalue + T-ORDTRN.OrdTrn_Amtoday.
 END.
 ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/RAP".
 FOR EACH T-ordtrn WHERE T-ORDTRN.PIN = T-POLCOM.PIN 
                    AND T-ORDTRN.ACC_KEY = LC_ACC NO-LOCK:
    ASSIGN ld_loanvalue = ld_loanvalue + T-ORDTRN.OrdTrn_Amtoday.
 END.
 ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/LOAN".
 FOR EACH T-ordtrn WHERE T-ORDTRN.PIN = T-POLCOM.PIN 
                    AND T-ORDTRN.ACC_KEY = LC_ACC NO-LOCK:
    ASSIGN ld_loanvalue = ld_loanvalue + T-ORDTRN.OrdTrn_Amtoday.
 END.
 ASSIGN LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/LNR".
 FOR EACH T-ordtrn WHERE T-ORDTRN.PIN = T-POLCOM.PIN 
                    AND T-ORDTRN.ACC_KEY = LC_ACC NO-LOCK:
    ASSIGN ld_loanvalue = ld_loanvalue + T-ORDTRN.OrdTrn_Amtoday.
 END.
 ASSIGN ld_bstvalue = 0
        LC_acc  = trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/BST".
 FOR EACH T-ordtrn WHERE T-ORDTRN.PIN = T-POLCOM.PIN 
                     AND T-ORDTRN.ACC_KEY = LC_ACC NO-LOCK:
     ASSIGN ld_bstvalue = ld_bstvalue + T-ORDTRN.OrdTrn_Amtoday.
 END.
 RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE validate_bst MAIN-WIN 
PROCEDURE validate_bst :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_SUM          AS DEC NO-UNDO.

FIND smaalp WHERE pol_serno = t-polcom.pol_serno NO-LOCK NO-ERROR.
IF NOT AVAILABLE smaalp THEN DO:
    MESSAGE "Could not find Subject Mater Assured of this contract!".
    RETURN "error".
END.
IF t-ulptrans.trn_vdate > TODAY OR t-ulptrans.trn_vdate <= t-polcom.FIRSTinception 
    /*OR t-ulptrans.trn_vdate < (TODAY - 31)*/  THEN DO:
   MESSAGE "Invalid Transaction date!".
   RETURN "Invalid Transaction date!".
END.

IF T-ULPTRANS.TRN_AMOUNT < ld_minamount OR T-ULPTRANS.TRN_AMOUNT > ld_maxamount THEN DO:
   MESSAGE "Invalid Booster Amount min. is: " STRING(ld_minamount) " - and maximum is: " STRING(ld_maxamount).
   RETURN "Invalid Booster Amount".
END.


/*rima*/
FOR EACH T-FUNDUNITS NO-LOCK:
      ASSIGN LD_SUM = LD_SUM + T-FUNDUNITS.Percentage.
END.
IF LD_Sum <> 100 THEN DO:
   MESSAGE "Total Funds Percentage Must Be Equal To 100%.".
    RETURN "Shares Must Be 100%".
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

