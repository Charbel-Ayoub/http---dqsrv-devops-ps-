&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-ULPTRANS NO-UNDO LIKE ULPTRANS
       FIELD oprselect AS LOG
       FIELD Printed   AS log.
DEFINE BUFFER TYP_CODES FOR CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\UlpPrint.w
      PURPOSE:  Unit Link Product Printing
   PARAMETERS:  Input        None
                Output       None
       AUTHOR:  J.Roukoz
      CREATED:  January 22, 2003
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ulpprint
&SCOPED-DEFINE MAIN-TABLE       ulptrans
&SCOPED-DEFINE MAIN-KEY         ulptrans.trn_type
&SCOPED-DEFINE MAIN-BY-1        

&SCOPED-DEFINE MAIN-LOG         Ulptrans.trn_type + ulptrans.trn_fiscal + string(ulptrans.trn_refer)
&SCOPED-DEFINE MAIN-WHERE       WHERE ULPTRANS.trn_rectyp = "3" AND CAN-DO("8,9,T",ULPTRANS.Trn_Type) NO-LOCK, ~
                                EACH TYP_CODES WHERE TYP_CODES.Tbl_Name = "ULPTRS_TYPE" ~
                                                 AND TYP_CODES.Code = ULPTRANS.Trn_Type  NO-LOCK, ~
                                EACH PERSONS OF ULPTRANS NO-LOCK, ~
                                EACH CURRENCY OF ULPTRANS
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          Ulptrans.trn_date
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL            */
&SCOPED-DEFINE M-DEL-MSG         "Proceed with DELETE"
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = "Transaction,1,Account,2".

DEF VAR iPrinted    AS INT  NO-UNDO.
DEF VAR LI_POL1     AS INT NO-UNDO.
DEF VAR LI_POL2     AS INT NO-UNDO.
DEF VAR LC_list     AS CHAR NO-UNDO.
DEF VAR LCB_trans   AS CHAR INIT "*" NO-UNDO.
DEF VAR cAccountNo  AS CHAR NO-UNDO.
DEF VAR cAccCur     AS CHAR NO-UNDO.

DEF VAR LC_FISCAL   AS CHAR NO-UNDO.
DEF VAR LC_RFISCAL   AS CHAR NO-UNDO.
DEF VAR LD_LstPcss  as date no-undo.
DEF VAR LI_SEQ      AS INT  NO-UNDO.
DEF VAR LD_FEES     AS DEC  NO-UNDO.
DEF VAR LD_com      AS DEC  NO-UNDO.
DEF VAR LD_RFEES    AS DEC  NO-UNDO.
DEF VAR LI_yr_nod   AS INT  NO-UNDO.
DEF VAR LC_PROD     AS CHAR init "*" NO-UNDO.
DEF VAR LC_PRDSTR   AS CHAR NO-UNDO.
DEF VAR LI_STRNO    AS INT  NO-UNDO.
DEF VAR LI_SERNO    AS INT  NO-UNDO.
DEF VAR LI_POLNO    AS INT  NO-UNDO.
DEF VAR LI_Polyr    AS INT  NO-UNDO.
DEF VAR LI_ACCPIN   AS INT  NO-UNDO.
DEF VAR LL_prepare  AS LOG  NO-UNDO.
DEF VAR LL_alert    AS LOG  NO-UNDO.
DEF VAR LL_risk     AS LOG  NO-UNDO.
DEF VAR LL_Local    AS LOG  NO-UNDO.
DEF VAR LC_AGECMP   AS CHAR NO-UNDO.
DEF VAR LI_AGE      AS INT  NO-UNDO.
DEF VAR LC_GENDER   AS CHAR NO-UNDO.
DEF VAR LD_DOB      AS DATE NO-UNDO.
DEF VAR LI_2AGE      AS INT  NO-UNDO.
DEF VAR LC_2GENDER   AS CHAR NO-UNDO.
DEF VAR LD_2DOB      AS DATE NO-UNDO.
DEF VAR LD_DthSubr   AS DEC  NO-UNDO.
DEF VAR LD_AddSubr   AS DEC  NO-UNDO.
DEF VAR LD_AddSubryr AS DEC  NO-UNDO.
DEF VAR LC_RATETBL   AS CHAR NO-UNDO.
DEF VAR LD_LOADRATE  AS DEC  NO-UNDO.
DEF VAR LD_MinDthSAR AS DEC  NO-UNDO.
DEF VAR Li_FactorSAR AS INT  NO-UNDO.
DEF VAR LI_MinLF     AS INT  NO-UNDO.
DEF VAR LD_DeathSI   AS DEC  NO-UNDO.
DEF VAR Ld_dth       AS DEC  NO-UNDO.
DEF VAR Ld_Currate   AS DEC  NO-UNDO.
DEF VAR Li_adec      AS INT  NO-UNDO.
DEF VAR ld_brate     AS DEC  NO-UNDO.
DEF VAR ld_arate     AS DEC  NO-UNDO.
DEF VAR ld_PCT       AS DEC  NO-UNDO.
DEF VAR LD_TOTAL     AS DEC INIT 0 NO-UNDO.
DEF VAR LD_LocalTot     AS DEC INIT 0 NO-UNDO.
DEF VAR LD_SAR          AS DEC NO-UNDO.
DEF VAR LD_YrSAR        AS DEC NO-UNDO.
DEF VAR LD_MINBAL       AS DEC NO-UNDO.

DEF BUFFER B-PERSONS    FOR PERSONS.
DEF BUFFER B-ULPTRANS   FOR ULPTRANS.
DEF BUFFER B-CURRENCY   FOR CURRENCY.
DEF BUFFER B-FUNDS      FOR FUNDS.

DEF TEMP-TABLE T-OUT no-undo
    FIELD FUNDCODE as CHAR LABEL "F/I"      FORMAT "X(15)"
    FIELD curDesc  AS CHAR LABEL "C/y"      FORMAT "X(5)"
    FIELD OprPCT   AS DEC  LABEL "Units %"  FORMAT ">>9.99%"
    FIELD OprUnit  AS DEC  LABEL "#Units"   FORMAT ">>>,>>>,>>>,>>9.99<<<<<<"
    FIELD OprValue AS DEC  LABEL "Value"    FORMAT ">>>,>>>,>>>,>>9.99<".

DEF TEMP-TABLE T-IN no-undo
    FIELD FUNDCODE as CHAR LABEL "F/I"      FORMAT "X(15)"
    FIELD SharePct AS DEC  LABEL "Share %"  FORMAT ">>9.99%".

DEF TEMP-TABLE T-ord no-undo
    FIELD ordtype  as CHAR LABEL "Type"      FORMAT "X(7)"
    FIELD ordref   AS char LABEL "Reference" FORMAT "x(20)"
    FIELD ORDSTA   AS CHAR LABEL "Status"    FORMAT "X(10)".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME IN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-IN ULPTRANS TYP_CODES PERSONS CURRENCY ~
T-ord T-OUT

/* Definitions for BROWSE IN-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-IN-BRW T-IN.FUNDCODE T-IN.SharePct   
&Scoped-define ENABLED-FIELDS-IN-QUERY-IN-BRW   
&Scoped-define SELF-NAME IN-BRW
&Scoped-define QUERY-STRING-IN-BRW FOR EACH T-IN NO-LOCK
&Scoped-define OPEN-QUERY-IN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-IN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-IN-BRW T-IN
&Scoped-define FIRST-TABLE-IN-QUERY-IN-BRW T-IN


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW TYP_CODES.Eng_Full ~
ULPTRANS.Trn_Fiscal + "/" + TRIM(STRING(ULPTRANS.Trn_refer)) ULPTRANS.PIN ~
trim(ULPTRANS.Product) + "/" + trim(string(ULPTRANS.Policy_No)) ~
ULPTRANS.Trn_date CURRENCY.Cur_Short ULPTRANS.Trn_Amount 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ULPTRANS ~
      WHERE ulptrans.trn_rectyp = "3" AND CAN-DO("8,9,T",ULPTRANS.Trn_Type) NO-LOCK, ~
      EACH TYP_CODES WHERE TYP_CODES.Tbl_Name = "ULPTRS_TYPE" ~
AND TYP_CODES.Code = ULPTRANS.Trn_Type NO-LOCK, ~
      EACH PERSONS OF ULPTRANS NO-LOCK, ~
      EACH CURRENCY OF ULPTRANS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ULPTRANS ~
      WHERE ulptrans.trn_rectyp = "3" AND CAN-DO("8,9,T",ULPTRANS.Trn_Type) NO-LOCK, ~
      EACH TYP_CODES WHERE TYP_CODES.Tbl_Name = "ULPTRS_TYPE" ~
AND TYP_CODES.Code = ULPTRANS.Trn_Type NO-LOCK, ~
      EACH PERSONS OF ULPTRANS NO-LOCK, ~
      EACH CURRENCY OF ULPTRANS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ULPTRANS TYP_CODES PERSONS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ULPTRANS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW TYP_CODES
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW PERSONS
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for BROWSE ord-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ord-BRW T-ord.ordtype T-ord.ordref T-ord.ORDSTA   
&Scoped-define ENABLED-FIELDS-IN-QUERY-ord-BRW   
&Scoped-define SELF-NAME ord-BRW
&Scoped-define QUERY-STRING-ord-BRW FOR EACH T-ord NO-LOCK
&Scoped-define OPEN-QUERY-ord-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-ord NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ord-BRW T-ord
&Scoped-define FIRST-TABLE-IN-QUERY-ord-BRW T-ord


/* Definitions for BROWSE OUT-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-OUT-BRW T-OUT.FUNDCODE T-OUT.CurDesc T-OUT.OprPct T-OUT.OprUnit T-OUT.OprValue   
&Scoped-define ENABLED-FIELDS-IN-QUERY-OUT-BRW   
&Scoped-define SELF-NAME OUT-BRW
&Scoped-define QUERY-STRING-OUT-BRW FOR EACH T-OUT NO-LOCK
&Scoped-define OPEN-QUERY-OUT-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-OUT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-OUT-BRW T-OUT
&Scoped-define FIRST-TABLE-IN-QUERY-OUT-BRW T-OUT


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 ULPTRANS.PIN ULPTRANS.Product ULPTRANS.Policy_No ~
ULPTRANS.Pol_SerNo ULPTRANS.Trn_date ULPTRANS.Trn_Fiscal ULPTRANS.Trn_refer ~
ULPTRANS.trn_Time ULPTRANS.ReferCode ULPTRANS.SerialNo ULPTRANS.trn_dCost ~
ULPTRANS.Trn_Amount ULPTRANS.Loan_Fiscal ULPTRANS.Loan_refer ~
ULPTRANS.trn_cost ULPTRANS.Loan_Interest ULPTRANS.Trn_Fees ULPTRANS.CC_Seq ~
ULPTRANS.Fee_OutDisc ULPTRANS.Fee_InDisc ULPTRANS.AgencyNo ULPTRANS.User_No 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_PrintAll 
     LABEL "Print All Transactions" 
     SIZE 26.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_PrintOne 
     LABEL "Print One Transaction" 
     SIZE 26.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 122 BY 2.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE F_Cur AS CHARACTER FORMAT "x(5)" 
     LABEL "Currency" 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1
     BGCOLOR 15 .

DEFINE VARIABLE F_pname AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 96.6 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE F_rectyp AS CHARACTER FORMAT "X(15)" 
     LABEL "Type" 
     VIEW-AS FILL-IN 
     SIZE 21.6 BY 1
     BGCOLOR 15 .

DEFINE VARIABLE f_trn_type AS CHARACTER FORMAT "X(40)" 
     LABEL "Transaction" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-161
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127 BY 2.86.

DEFINE RECTANGLE RECT-162
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127 BY 5.48.

DEFINE RECTANGLE RECT-163
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36 BY 5.

DEFINE RECTANGLE RECT-164
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45 BY 5.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.4 BY 1.81.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY IN-BRW FOR 
      T-IN SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ULPTRANS, 
      TYP_CODES, 
      PERSONS, 
      CURRENCY SCROLLING.

DEFINE QUERY ord-BRW FOR 
      T-ord SCROLLING.

DEFINE QUERY OUT-BRW FOR 
      T-OUT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE IN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS IN-BRW MAIN-WIN _FREEFORM
  QUERY IN-BRW DISPLAY
      T-IN.FUNDCODE
      T-IN.SharePct      COLUMN-LABEL " Share  %" FORMAT ">>>9.99 %" LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 30.4 BY 5.91.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      TYP_CODES.Eng_Full COLUMN-LABEL "Transaction" FORMAT "X(20)":U
            WIDTH 22
      ULPTRANS.Trn_Fiscal + "/" + TRIM(STRING(ULPTRANS.Trn_refer)) COLUMN-LABEL "Reference" FORMAT "X(15)":U
      ULPTRANS.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U
      trim(ULPTRANS.Product) + "/" + trim(string(ULPTRANS.Policy_No)) COLUMN-LABEL "Account" FORMAT "x(18)":U
      ULPTRANS.Trn_date COLUMN-LABEL "Created Date" FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U WIDTH 10.2
      ULPTRANS.Trn_Amount FORMAT "->>>,>>>,>>>,>>9.99<":U WIDTH 23.8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 122 BY 16.43
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE ord-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ord-BRW MAIN-WIN _FREEFORM
  QUERY ord-BRW DISPLAY
      T-ord.ordtype
    T-ord.ordref
    T-ord.ORDSTA        COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 43.4 BY 4.95.

DEFINE BROWSE OUT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS OUT-BRW MAIN-WIN _FREEFORM
  QUERY OUT-BRW DISPLAY
      T-OUT.FUNDCODE
      T-OUT.CurDesc     WIDTH 7
      T-OUT.OprPct      WIDTH 9 LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      T-OUT.OprUnit     LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      T-OUT.OprValue    LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 78 BY 5.91.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     ULPTRANS.PIN AT ROW 1.48 COL 14 COLON-ALIGNED
          LABEL "PIN"
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1
          BGCOLOR 15 
     F_pname AT ROW 1.48 COL 27.8 COLON-ALIGNED NO-LABEL
     ULPTRANS.Product AT ROW 2.67 COL 14 COLON-ALIGNED
          LABEL "Account"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 
     ULPTRANS.Policy_No AT ROW 2.67 COL 24.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1
          BGCOLOR 15 
     ULPTRANS.Pol_SerNo AT ROW 2.67 COL 108 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16.4 BY 1
          BGCOLOR 15 
     f_trn_type AT ROW 4.33 COL 14 COLON-ALIGNED HELP
          "English Full Description"
     F_rectyp AT ROW 4.33 COL 55.2 COLON-ALIGNED
     ULPTRANS.Trn_date AT ROW 4.33 COL 108 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 15 
     ULPTRANS.Trn_Fiscal AT ROW 5.43 COL 14 COLON-ALIGNED
          LABEL "Reference"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 
     ULPTRANS.Trn_refer AT ROW 5.43 COL 25 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 
     F_Cur AT ROW 5.43 COL 64.6 COLON-ALIGNED HELP
          "Currency Code"
     ULPTRANS.trn_Time AT ROW 5.43 COL 108 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 15 
     ord-BRW AT ROW 6.95 COL 85
     ULPTRANS.ReferCode AT ROW 7.38 COL 15 COLON-ALIGNED
          LABEL "Subscription"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 
     ULPTRANS.SerialNo AT ROW 7.38 COL 25 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 
     ULPTRANS.trn_dCost AT ROW 7.43 COL 58.2
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .81
     ULPTRANS.Trn_Amount AT ROW 8.33 COL 56 COLON-ALIGNED
          LABEL "Amount"
          VIEW-AS FILL-IN 
          SIZE 20.8 BY 1
          BGCOLOR 15 
     ULPTRANS.Loan_Fiscal AT ROW 8.52 COL 15 COLON-ALIGNED
          LABEL "Loan"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 
     ULPTRANS.Loan_refer AT ROW 8.52 COL 25 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 
     ULPTRANS.trn_cost AT ROW 9.48 COL 56 COLON-ALIGNED
          LABEL "Cost"
          VIEW-AS FILL-IN 
          SIZE 20.8 BY 1
          BGCOLOR 15 
     ULPTRANS.Loan_Interest AT ROW 9.67 COL 25 COLON-ALIGNED
          LABEL "Interest"
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 
     ULPTRANS.Trn_Fees AT ROW 10.62 COL 56 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 20.8 BY 1
          BGCOLOR 15 
     ULPTRANS.CC_Seq AT ROW 10.76 COL 25 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6.8 BY 1
          BGCOLOR 15 
     ULPTRANS.Fee_OutDisc AT ROW 13.38 COL 69.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.4 BY 1
          BGCOLOR 15 
     ULPTRANS.Fee_InDisc AT ROW 13.43 COL 116 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.4 BY 1
          BGCOLOR 15 
     OUT-BRW AT ROW 14.52 COL 4
     IN-BRW AT ROW 14.52 COL 98
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.8 BY 22.95.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     ULPTRANS.AgencyNo AT ROW 20.76 COL 96 COLON-ALIGNED
          LABEL "Agency"
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1
          BGCOLOR 15 
     B_OK_MAIN AT ROW 21.38 COL 5 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.38 COL 20.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21.38 COL 48.6
     BN_Prev_Main AT ROW 21.38 COL 54.2
     BN_Next_Main AT ROW 21.38 COL 59.8
     BN_Last_Main AT ROW 21.38 COL 65.4
     B_HELP_MAIN AT ROW 21.38 COL 72.4 HELP
          "Help"
     ULPTRANS.User_No AT ROW 21.91 COL 96 COLON-ALIGNED
          LABEL "User"
          VIEW-AS FILL-IN 
          SIZE 10.4 BY 1
          BGCOLOR 15 
     RECT-161 AT ROW 1.24 COL 2
     RECT-164 AT ROW 6.95 COL 2
     RECT-163 AT ROW 6.95 COL 48
     RECT-8 AT ROW 21.1 COL 3.6
     RECT-162 AT ROW 1.24 COL 2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.8 BY 22.95
         TITLE "Process Detail".

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 49.6 ROW 10.91
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 5.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 11.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.52 COL 17 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.52 COL 22.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 102.4 HELP
          "Change Order"
     B_Reports AT ROW 1.52 COL 108 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 113.6 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 119.2 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.48 COL 4
     B_PrintOne AT ROW 20.05 COL 99.2 HELP
          "Print One Transaction"
     B_PrintAll AT ROW 21.33 COL 99.2 HELP
          "Print All Transactions"
     ORDER-FILL AT ROW 1.86 COL 62.6 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.14 COL 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.8 BY 22.91
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-ULPTRANS T "?" NO-UNDO ims ULPTRANS
      ADDITIONAL-FIELDS:
          FIELD oprselect AS LOG
          FIELD Printed   AS log
      END-FIELDS.
      TABLE: TYP_CODES B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Unit Link Product Printing"
         COLUMN             = 8.4
         ROW                = 2.33
         HEIGHT             = 23.33
         WIDTH              = 132
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR BUTTON B_PrintAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_PrintOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB ord-BRW trn_Time MAIN-UPDATE-FRAME */
/* BROWSE-TAB OUT-BRW Fee_InDisc MAIN-UPDATE-FRAME */
/* BROWSE-TAB IN-BRW OUT-BRW MAIN-UPDATE-FRAME */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN ULPTRANS.AgencyNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODFUND-FORM".

/* SETTINGS FOR FILL-IN ULPTRANS.CC_Seq IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ULPTRANS.Fee_InDisc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ULPTRANS.Fee_OutDisc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN F_Cur IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_pname IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN f_trn_type IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ULPTRANS.Loan_Fiscal IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.Loan_Interest IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.Loan_refer IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       ord-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-UPDATE-FRAME     = 1.

/* SETTINGS FOR FILL-IN ULPTRANS.PIN IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN ULPTRANS.Policy_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.Pol_SerNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE RECT-161 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-162 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-163 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-164 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ULPTRANS.ReferCode IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.SerialNo IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ULPTRANS.Trn_Amount IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.trn_cost IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.Trn_date IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX ULPTRANS.trn_dCost IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.Trn_Fees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ULPTRANS.Trn_Fiscal IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN ULPTRANS.Trn_refer IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ULPTRANS.trn_Time IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN ULPTRANS.User_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE IN-BRW
/* Query rebuild information for BROWSE IN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-IN NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE IN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ULPTRANS,TYP_CODES WHERE ims.ULPTRANS ...,ims.PERSONS OF ims.ULPTRANS,ims.CURRENCY OF ims.ULPTRANS"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,, OUTER"
     _Where[1]         = "ulptrans.trn_rectyp = ""3"" AND CAN-DO(""8,9,T"",ULPTRANS.Trn_Type)"
     _JoinCode[2]      = "TYP_CODES.Tbl_Name = ""ULPTRS_TYPE""
AND TYP_CODES.Code = ULPTRANS.Trn_Type"
     _FldNameList[1]   > Temp-Tables.TYP_CODES.Eng_Full
"TYP_CODES.Eng_Full" "Transaction" "X(20)" "character" ? ? ? ? ? ? no ? no no "22" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"ULPTRANS.Trn_Fiscal + ""/"" + TRIM(STRING(ULPTRANS.Trn_refer))" "Reference" "X(15)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.ULPTRANS.PIN
"ULPTRANS.PIN" "PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"trim(ULPTRANS.Product) + ""/"" + trim(string(ULPTRANS.Policy_No))" "Account" "x(18)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.ULPTRANS.Trn_date
"ULPTRANS.Trn_date" "Created Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? ? ? ? ? ? no "Currency" no no "10.2" yes no no "U" "" ""
     _FldNameList[7]   > ims.ULPTRANS.Trn_Amount
"ULPTRANS.Trn_Amount" ? ? "decimal" ? ? ? ? ? ? no ? no no "23.8" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ord-BRW
/* Query rebuild information for BROWSE ord-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-ord NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE ord-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE OUT-BRW
/* Query rebuild information for BROWSE OUT-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-OUT NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE OUT-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
    /* {incl\TM-Add.i}*/
    /*FIND FIRST POLCOM WHERE POLCOM.REC_TYPE  = "1" 
                        AND POLCOM.PRODUCT   = LC_PROD
                        AND POLCOM.POLICY_NO = F_POL NO-LOCK NO-ERROR.
    FIND FIRST B-ULPTRANS WHERE B-ULPTRANS.PIN = ? NO-LOCK NO-ERROR.
    
    RUN INSUR\FUNDS\Switching-n.w (buffer polcom, buffer B-ulptrans, "edit").*/
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
  /* {incl\TM-Edit.i}*/
  IF AVAILABLE ULPTRANS THEN DO:
     FIND POLCOM WHERE POLCOM.POL_SERNO = ULPTRANS.POL_SERNO NO-LOCK NO-ERROR.
     RUN INSUR\FUNDS\Switching-n.w (buffer polcom, buffer ulptrans, "edit").
     /*RUN OPEN_QUERY.*/
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
  {incl\TM-OKORD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
  {incl\TM-Open.i}
  /*
  IF AVAILABLE ULPTRANS THEN DO:
     FIND POLCOM WHERE POLCOM.POL_SERNO = ULPTRANS.POL_SERNO NO-LOCK NO-ERROR.
     RUN INSUR\FUNDS\Switching-n.w (buffer polcom, buffer ulptrans, "view").
  END.
  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
   {incl\TM-Order.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_PrintAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PrintAll MAIN-WIN
ON CHOOSE OF B_PrintAll IN FRAME MAIN-FRAME /* Print All Transactions */
DO:
  RUN PrintAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_PrintOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PrintOne MAIN-WIN
ON CHOOSE OF B_PrintOne IN FRAME MAIN-FRAME /* Print One Transaction */
DO:
  RUN PrintOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
/*
DEF BUFFER bt-ulptrans FOR t-ulptrans.
DO TRANSACTION:
    IF AVAILABLE t-ulptrans THEN DO:
       FIND CURRENT t-ulptrans NO-error.
       IF AVAILABLE t-ulptrans THEN DO:
          ASSIGN t-ulptrans.oprselect = (IF t-ulptrans.oprselect <> "" THEN "" ELSE " >").
       END.
       FIND CURRENT t-ulptrans NO-LOCK NO-error.
    END.
    ELSE DO:
       CREATE t-ulptrans.
       BUFFER-COPY ulptrans TO t-ulptrans ASSIGN t-ulptrans.oprselect = " >".
       FIND CURRENT t-ulptrans NO-LOCK NO-error.
    END.
END.
RUN open_query.
*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAIL ulptrans THEN DO:   
      ASSIGN B_PrintOne:SENSITIVE = YES
             B_PrintAll:SENSITIVE = YES.                       
   END.                                                                              
   ELSE DO:                                                                       
      ASSIGN B_PrintOne:SENSITIVE = NO                                              
             B_PrintAll:SENSITIVE = NO.                                            
   END.                                                                             
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME IN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\funds\ulpprint.msc}                   /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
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
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY F_pname f_trn_type F_rectyp F_Cur 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ULPTRANS THEN 
    DISPLAY ULPTRANS.PIN ULPTRANS.Product ULPTRANS.Policy_No ULPTRANS.Pol_SerNo 
          ULPTRANS.Trn_date ULPTRANS.Trn_Fiscal ULPTRANS.Trn_refer 
          ULPTRANS.trn_Time ULPTRANS.ReferCode ULPTRANS.SerialNo 
          ULPTRANS.trn_dCost ULPTRANS.Trn_Amount ULPTRANS.Loan_Fiscal 
          ULPTRANS.Loan_refer ULPTRANS.trn_cost ULPTRANS.Loan_Interest 
          ULPTRANS.Trn_Fees ULPTRANS.CC_Seq ULPTRANS.Fee_OutDisc 
          ULPTRANS.Fee_InDisc ULPTRANS.AgencyNo ULPTRANS.User_No 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE F_rectyp ULPTRANS.Trn_date ULPTRANS.Trn_refer ord-BRW 
         ULPTRANS.ReferCode ULPTRANS.SerialNo ULPTRANS.Trn_Amount 
         ULPTRANS.Loan_Fiscal ULPTRANS.Loan_refer ULPTRANS.trn_cost 
         ULPTRANS.Loan_Interest ULPTRANS.Trn_Fees ULPTRANS.CC_Seq 
         ULPTRANS.Fee_OutDisc ULPTRANS.Fee_InDisc OUT-BRW IN-BRW B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_in MAIN-WIN 
PROCEDURE Fill_in :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   FOR EACH T-IN:
       DELETE T-IN.
   END.
   DO LI_WORK = 1 TO NUM-ENTRIES(ULPTRANS.FUND_IN):
      LC_WORK = ENTRY(LI_WORK,ULPTRANS.FUND_IN).
      CREATE T-IN.
      ASSIGN T-IN.FUNDCODE = ENTRY(1,LC_WORK,"=")
             T-IN.SharePct = DEC(ENTRY(2,LC_WORK,"=")).
   END.
   {&OPEN-QUERY-IN-BRW}
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Ord MAIN-WIN 
PROCEDURE Fill_Ord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   FOR EACH T-ord:
       DELETE T-ord.
   END.
   DO LI_WORK = 1 TO NUM-ENTRIES(ULPTRANS.trn_hdr," "):
      LC_WORK = ENTRY(LI_WORK,ULPTRANS.trn_hdr," ").
      CREATE T-ord.
      ASSIGN T-ord.ordtype = ENTRY(LOOKUP(SUBSTR(LC_work,2,1),"O,U,T,L"),"Order,Unpaid,Transfer,Link")
             T-ord.ordref  = trim(SUBSTR(LC_work,3))
             T-ord.ORDSTA  = (IF ENTRY(LI_WORK,ULPTRANS.trn_shdr) = "3" THEN "Processed" ELSE "Waiting").
   END.
   {&OPEN-QUERY-ord-BRW}
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Out MAIN-WIN 
PROCEDURE Fill_Out :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   FOR EACH T-OUT:
       DELETE T-OUT.
   END.
   DO LI_WORK = 1 TO NUM-ENTRIES(ULPTRANS.FUND_OUT):
      LC_WORK = ENTRY(LI_WORK,ULPTRANS.FUND_OUT).
      CREATE T-OUT.
      ASSIGN T-OUT.FUNDCODE = ENTRY(1,LC_WORK,"=")
             LC_WORK        = ENTRY(2,LC_WORK,"=")
             T-OUT.oprPct   = dec(ENTRY(1,LC_WORK,":"))
             T-OUT.oprUnit  = dec(ENTRY(2,LC_WORK,":"))
             T-OUT.oprValue = dec(ENTRY(3,LC_WORK,":")).
      FIND B-FUNDS WHERE B-FUNDS.FUNDCODE = T-OUT.FUNDCODE NO-LOCK NO-ERROR.
      IF AVAIL B-FUNDS THEN DO:
         FIND B-CURRENCY WHERE B-CURRENCY.CUR_CODE = B-FUNDS.CUR_CODE NO-LOCK NO-ERROR.
         IF AVAIL B-CURRENCY THEN T-OUT.CurDesc = B-CURRENCY.Cur_Short.
      END.
      
   END.
   {&OPEN-QUERY-OUT-BRW}
END.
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
OPEN QUERY MAIN-BRW 
     FOR EACH {&MAIN-TABLE} 
              {&MAIN-WHERE} NO-LOCK
              {&MAIN-By-1}.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAll MAIN-WIN 
PROCEDURE PrintAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR   LC_Program            AS CHAR          NO-UNDO.
DEF VAR   LC_RepName            AS CHAR          NO-UNDO.
DEF VAR   LC_Title              AS CHAR          NO-UNDO.
DEF VAR   LC_Filter             AS CHAR          NO-UNDO.
DEF VAR   lcReport              AS CHAR          NO-UNDO.
DEF VAR   lcwrk                 AS CHAR          NO-UNDO.
DEF VAR   LC_DocType            AS CHAR          NO-UNDO.
DEF VAR   LC_Report             AS CHAR          NO-UNDO.


DO WITH FRAME MAIN-FRAME: 
    FOR EACH DOCDET  WHERE DOCDET.DocType  BEGINS "Trns-" + GC_STATION:
        DELETE DOCDET.
    END.  
    FOR EACH t-ulptrans:
        DELETE t-ulptrans.
    END.
    FOR EACH ULPTRANS WHERE ULPTRANS.trn_rectyp = "3" 
                        AND CAN-DO("8,9,T",ULPTRANS.Trn_Type) NO-LOCK:
        CREATE t-ulptrans.
        BUFFER-COPY  ulptrans TO t-ulptrans.
        CASE ulptrans.trn_typ :
            WHEN "9" OR WHEN "T" THEN DO:
                IF LOOKUP("9",lcwrk) = 0 THEN lcwrk = lcwrk + ",9".
                RUN Insur\Funds\SurrenderPrint.p (BUFFER ulptrans).    
            END.
            WHEN "8" THEN DO:
                IF LOOKUP("8",lcwrk) = 0 THEN lcwrk = lcwrk + ",8".
                RUN Insur\Funds\SwitchingPrint.p (BUFFER ulptrans).    
            END.
        END CASE.
    END.
    lcwrk = SUBSTR(lcwrk,2).

    DO li_work = 1 TO NUM-ENTRIES(lcwrk):
        LC_work = ENTRY(li_work,lcwrk).
        IF LC_work = "" THEN NEXT.
        ASSIGN LC_DocType = "Trns-"  + GC_STATION + "-" + LC_work
               LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
               LC_Report  = (IF LC_work = "9" OR LC_work = "T" THEN "Surrender" ELSE (IF LC_work = "8" THEN "Switch-evidence" ELSE ""))
               LC_program = "Insur\Reports\Transaction.prl".
        /* Call Report Engine Here */
        RUN util\R-Print.w (LC_Program,    /* Library Name */
                            LC_Report,     /* Report Name */
                            lc_report + "...",
                            "O",           /* Override Filter */
                            LC_Filter,     /* Filter */
                            "",            /* Parameters */
                            0).            /* #Copies */
    END.
       LL_Work = no.
       MESSAGE "Transaction Printing Normally?"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Please Confirm..."
        UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN "".

   
        FOR EACH T-Ulptrans NO-LOCK :
            DO TRANSACTION
                        ON ERROR  UNDO, RETURN "ERROR"
                        ON ENDKEY UNDO, RETURN "ERROR"
                        ON STOP   UNDO, RETURN "ERROR"
                        ON QUIT   UNDO, RETURN "ERROR":
                FIND b-ULPTRANS OF T-Ulptrans EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF NOT AVAIL b-ulptrans THEN DO:
                    IF LOCKED b-ulptrans THEN UNDO, RETRY.
                    UNDO,RETURN "ERROR".
                END.
                ASSIGN b-ULPTRANS.TRN_RECTYP = "5".
            END.
        END.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintOne MAIN-WIN 
PROCEDURE PrintOne :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN Insur\Funds\OneUlptrans.p (BUFFER ulptrans).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not Print Transaction.".
      RETURN "ERROR".
   END.
   {&OPEN-QUERY-MAIN-BRW} 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  ASSIGN B_ADD:SENSITIVE    = NO.
  IF AVAILABLE ulptrans AND ulptrans.trn_rectyp <> "0" THEN 
     ASSIGN B_EDIT:SENSITIVE   = NO
            B_DELETE:SENSITIVE = NO
            b_reports:SENSITIVE = YES
            .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

