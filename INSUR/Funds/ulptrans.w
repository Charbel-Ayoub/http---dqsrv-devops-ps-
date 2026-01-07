&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER TYP_CODES FOR CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\FundQuery.w
      PURPOSE:  Orders Processing
   PARAMETERS:  Input        None
                Output       None
       AUTHOR:  J.Roukoz
      CREATED:  December 08, 2001
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ulptrans
&SCOPED-DEFINE MAIN-TABLE       ulptrans
&SCOPED-DEFINE MAIN-KEY         ulptrans.trn_type
&SCOPED-DEFINE MAIN-BY-1        

&SCOPED-DEFINE MAIN-LOG         ulptrans.trn_type + ulptrans.trn_fiscal + string(ulptrans.trn_refer)
&SCOPED-DEFINE MAIN-WHERE       where ulptrans.trn_rectyp = RS-typ AND CAN-DO(LCB_trans,ULPTRANS.Trn_Type) NO-LOCK, ~
                                EACH TYP_CODES WHERE TYP_CODES.Tbl_Name = "ULPTRS_TYPE" ~
                                                 AND TYP_CODES.Code = ULPTRANS.Trn_Type  NO-LOCK, ~
                                EACH PERSONS OF ULPTRANS NO-LOCK, ~
                                EACH CURRENCY OF ULPTRANS
&SCOPED-DEFINE MAIN-WHERE-2     where ULPTRANS.PIN     = F_PIN AND ~
                                      CAN-DO(LC_PROD,ULPTRANS.PRODUCT) AND ~
                                      ULPTRANS.Policy_No >= LI_POL1 AND ULPTRANS.Policy_No <= LI_POL2 AND ~
                                      ulptrans.trn_rectyp = RS-typ AND CAN-DO(LCB_trans,ULPTRANS.Trn_Type) NO-LOCK, ~
                                EACH TYP_CODES WHERE TYP_CODES.Tbl_Name = "ULPTRS_TYPE" ~
                                                 AND TYP_CODES.Code = ULPTRANS.Trn_Type  NO-LOCK, ~
                                EACH PERSONS OF ULPTRANS NO-LOCK, ~
                                EACH CURRENCY OF ULPTRANS
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          ulptrans.trn_date
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL            */
&SCOPED-DEFINE M-DEL-MSG         "Proceed with DELETE"
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */


/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
  DEF INPUT PARAMETER PI_PIN    AS INT  NO-UNDO.
  DEF INPUT PARAMETER PC_PROD   AS CHAR NO-UNDO.
  DEF INPUT PARAMETER PI_POL    AS INT  NO-UNDO.
  DEF INPUT PARAMETER PC_TRN    AS CHAR NO-UNDO.
&ELSE
   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.
   DEF VAR PI_PIN       AS INT   NO-UNDO.
   DEF VAR PC_PROD      AS CHAR  NO-UNDO.
   DEF VAR PI_POL       AS INT   NO-UNDO.
   DEF VAR PC_TRN       AS CHAR  NO-UNDO.
&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = "Transaction,1,Account,2".
DEF VAR LI_POL1     AS INT NO-UNDO.
DEF VAR LI_POL2     AS INT NO-UNDO.
DEF VAR LC_list     AS CHAR NO-UNDO.
DEF VAR LCB_trans   AS CHAR INIT "*" NO-UNDO.
DEF VAR cAccountNo  AS CHAR NO-UNDO.
DEF VAR cAccCur     AS CHAR NO-UNDO.
DEF VAR Lc_FRQ      AS CHAR NO-UNDO.
DEF VAR Lc_FeeStr   AS CHAR NO-UNDO.
DEF VAR Lc_RiStr    AS CHAR NO-UNDO.
DEF VAR dBalUnits   AS DEC  NO-UNDO.
DEF VAR dBalValue   AS DEC  NO-UNDO.
DEF VAR dUnitsHeld  AS DEC  NO-UNDO.
DEF VAR Ld_Dsc      AS dec  NO-UNDO.
def var li_eom      as int  no-undo.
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
      WHERE ulptrans.trn_rectyp = RS-typ AND CAN-DO(LCB_trans,ULPTRANS.Trn_Type) NO-LOCK, ~
      EACH TYP_CODES WHERE TYP_CODES.Tbl_Name = "ULPTRS_TYPE" ~
AND TYP_CODES.Code = ULPTRANS.Trn_Type NO-LOCK, ~
      EACH PERSONS OF ULPTRANS NO-LOCK, ~
      EACH CURRENCY OF ULPTRANS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ULPTRANS ~
      WHERE ulptrans.trn_rectyp = RS-typ AND CAN-DO(LCB_trans,ULPTRANS.Trn_Type) NO-LOCK, ~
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
B_Reports B_HELP Btn_Done F_PIN RS-typ CB-TRANS MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS F_PIN RS-typ CB-TRANS F_name 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_name 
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

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB-PROD AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 27.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE CB-TRANS AS CHARACTER FORMAT "X(256)":U 
     LABEL "Transaction" 
     VIEW-AS COMBO-BOX INNER-LINES 8
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 27.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_name AS CHARACTER FORMAT "X(50)":U 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_POL AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Policy" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE RS-typ AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pending", "0",
"Placed", "1",
"Issued", "2",
"Processed", "3",
"Printed", "5",
"Cancelled", "4"
     SIZE 14.4 BY 4.81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 120 BY 2.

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

DEFINE VARIABLE F_Sur AS CHARACTER FORMAT "X(100)" 
     LABEL "Settlement" 
     VIEW-AS FILL-IN 
     SIZE 66.8 BY 1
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
            WIDTH 18.8
      ULPTRANS.Trn_date COLUMN-LABEL "Created Date" FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U WIDTH 8
      ULPTRANS.Trn_Amount FORMAT "->>>,>>>,>>>,>>9.99<":U WIDTH 23.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 120 BY 14.91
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
     F_Sur AT ROW 12.14 COL 13.2 COLON-ALIGNED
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
         SIZE 131.8 BY 23.05.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     ULPTRANS.TRN_HDR AT ROW 20.52 COL 122 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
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
     ULPTRANS.TRN_SHDR AT ROW 21.52 COL 122 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
     ULPTRANS.User_No AT ROW 21.91 COL 96 COLON-ALIGNED
          LABEL "User"
          VIEW-AS FILL-IN 
          SIZE 10.4 BY 1
          BGCOLOR 15 
     ULPTRANS.trn_status AT ROW 21.95 COL 119 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 8 BY 1
          BGCOLOR 15 
     RECT-162 AT ROW 1.24 COL 2
     RECT-164 AT ROW 6.95 COL 2
     RECT-8 AT ROW 21.1 COL 3.6
     RECT-161 AT ROW 1.24 COL 2
     RECT-163 AT ROW 6.95 COL 48
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.8 BY 23.05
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
     B_Open AT ROW 1.52 COL 4.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.52 COL 15.4 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.52 COL 21 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 98.8 HELP
          "Change Order"
     B_Reports AT ROW 1.52 COL 104.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 110 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 115.6 HELP
          "Exit this Process"
     F_PIN AT ROW 3.24 COL 7 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RS-typ AT ROW 3.29 COL 29 NO-LABEL
     CB-PROD AT ROW 3.29 COL 51
     F_POL AT ROW 3.33 COL 103.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB-TRANS AT ROW 4.62 COL 46.6
     MAIN-BRW AT ROW 8.19 COL 2.4
     ORDER-FILL AT ROW 1.86 COL 61 COLON-ALIGNED NO-LABEL
     F_name AT ROW 23.24 COL 11.8 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.8 BY 23.05
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: TYP_CODES B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Unit Link Product Transaction"
         COLUMN             = 8.4
         ROW                = 1.91
         HEIGHT             = 23.05
         WIDTH              = 131.8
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
/* BROWSE-TAB MAIN-BRW CB-TRANS MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR COMBO-BOX CB-PROD IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       CB-PROD:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB-TRANS IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN F_name IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_POL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       F_POL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
/* SETTINGS FOR FILL-IN F_Sur IN FRAME MAIN-UPDATE-FRAME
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
/* SETTINGS FOR FILL-IN ULPTRANS.TRN_HDR IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ULPTRANS.TRN_HDR:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ULPTRANS.Trn_refer IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ULPTRANS.TRN_SHDR IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ULPTRANS.TRN_SHDR:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ULPTRANS.trn_status IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ULPTRANS.trn_status:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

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
     _TblList          = "ims.ULPTRANS,ims.TYP_CODES WHERE ims.ULPTRANS ...,ims.PERSONS OF ims.ULPTRANS,ims.CURRENCY OF ims.ULPTRANS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ulptrans.trn_rectyp = RS-typ AND CAN-DO(LCB_trans,ULPTRANS.Trn_Type)"
     _JoinCode[2]      = "TYP_CODES.Tbl_Name = ""ULPTRS_TYPE""
AND TYP_CODES.Code = ULPTRANS.Trn_Type"
     _FldNameList[1]   > Temp-Tables.TYP_CODES.Eng_Full
"TYP_CODES.Eng_Full" "Transaction" "X(20)" "character" ? ? ? ? ? ? no ? no no "22" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"ULPTRANS.Trn_Fiscal + ""/"" + TRIM(STRING(ULPTRANS.Trn_refer))" "Reference" "X(15)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.ULPTRANS.PIN
"ULPTRANS.PIN" "PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"trim(ULPTRANS.Product) + ""/"" + trim(string(ULPTRANS.Policy_No))" "Account" "x(18)" ? ? ? ? ? ? ? no ? no no "18.8" yes no no "U" "" ""
     _FldNameList[5]   > ims.ULPTRANS.Trn_date
"ULPTRANS.Trn_date" "Created Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? ? ? ? ? ? no "Currency" no no "8" yes no no "U" "" ""
     _FldNameList[7]   > ims.ULPTRANS.Trn_Amount
"ULPTRANS.Trn_Amount" ? ? "decimal" ? ? ? ? ? ? no ? no no "23.2" yes no no "U" "" ""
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


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Process Detail */
DO:
  assign out-brw:sensitive = yes
         in-brw:sensitive = yes
         ord-brw:sensitive = yes.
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
    FIND FIRST POLCOM WHERE POLCOM.REC_TYPE  = "1" 
                        AND POLCOM.PRODUCT   = LC_PROD
                        AND POLCOM.POLICY_NO = F_POL NO-LOCK NO-ERROR.
    FIND FIRST B-ULPTRANS WHERE B-ULPTRANS.PIN = ? NO-LOCK NO-ERROR.
    
    RUN INSUR\FUNDS\Switching-n.w (buffer polcom, buffer B-ulptrans, "edit").
  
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


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB-PROD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB-PROD MAIN-WIN
ON VALUE-CHANGED OF CB-PROD IN FRAME MAIN-FRAME /* Product */
DO:
    ASSIGN {&SELF-NAME}
           {INCL\GETCOMBO.I LC_PROD CB-PROD}.
    IF LC_PROD = "*" THEN DO:
       ASSIGN F_POL:VISIBLE = NO
              F_POL:SCREEN-VALUE = "0".
       APPLY "LEAVE" TO F_POL.
    END.
    ELSE DO:
        ASSIGN F_POL:VISIBLE = YES
               F_POL:SENSITIVE = YES.
        run open_query.
        APPLY "ENTRY" TO MAIN-BRW. 
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB-TRANS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB-TRANS MAIN-WIN
ON VALUE-CHANGED OF CB-TRANS IN FRAME MAIN-FRAME /* Transaction */
DO:
  ASSIGN {&SELF-NAME}
         {INCL\GETCOMBO.I LCB_trans CB-trans}.
   run open_query.
   APPLY "ENTRY" TO MAIN-BRW. 
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_PIN MAIN-WIN
ON LEAVE OF F_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
   IF F_PIN:SCREEN-VALUE <> "0" AND F_PIN:SCREEN-VALUE <> STRING(F_PIN) THEN DO:
      FIND B-PERSONS WHERE B-PERSONS.PIN = INT(F_PIN:SCREEN-VALUE) NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-PERSONS THEN DO:
         ASSIGN F_PIN:SCREEN-VALUE = STRING(F_PIN).
         RETURN NO-APPLY.
      END.
      FIND FIRST B-ULPTRANS WHERE B-ULPTRANS.PIN = INT(F_PIN:SCREEN-VALUE) NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-ULPTRANS THEN DO:
         ASSIGN F_PIN:SCREEN-VALUE = STRING(F_PIN).
         RETURN NO-APPLY.
      END.
      IF LC_PROD <> "*" AND (F_PIN = 0 AND PC_PROD = "") THEN DO:
         ASSIGN LC_PROD = "*"
                {INCL\SETCOMBO.I LC_prod CB-prod}
                CB-prod:screen-value = CB-prod
                F_POL:SCREEN-VALUE = "0"
                F_POL   = 0
                LI_POL1 = 0
                LI_POL2 = 999999999.
      END.
   END.
   IF F_PIN:SCREEN-VALUE <> "0" THEN DO:
      ENABLE CB-PROD WITH FRAME MAIN-FRAME.
      IF LC_PROD <> "*" THEN ENABLE F_POL WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      F_POL = 0.
      HIDE CB-PROD F_POL IN FRAME MAIN-FRAME.
   END.
   ASSIGN {&SELF-NAME}.
   RUN OPEN_QUERY.
   APPLY "ENTRY" TO MAIN-BRW. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_POL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_POL MAIN-WIN
ON LEAVE OF F_POL IN FRAME MAIN-FRAME /* Policy */
DO:
   ASSIGN {&SELF-NAME}.
   IF F_POL <> 0 THEN DO:
      FIND FIRST POLCOM WHERE POLCOM.REC_TYPE  = "1" 
                          AND POLCOM.PRODUCT   = LC_PROD
                          AND POLCOM.POLICY_NO = F_POL NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN ASSIGN F_POL:SCREEN-VALUE = "0"
                                          F_POL.
   END.
   IF F_POL = 0 THEN ASSIGN LI_POL1 = 0
                            LI_POL2 = 999999999
                            CB-PROD:SENSITIVE = YES.
                ELSE  ASSIGN LI_POL1 = F_POL
                             LI_POL2 = F_POL
                             CB-PROD:SENSITIVE = NO.
   RUN OPEN_QUERY.
   APPLY "ENTRY" TO MAIN-BRW. 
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
  IF B_EDIT:SENSITIVE THEN
     APPLY "CHOOSE" TO B_EDIT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-typ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-typ MAIN-WIN
ON VALUE-CHANGED OF RS-typ IN FRAME MAIN-FRAME
DO:
   assign {&self-name}.
   run open_query.
   APPLY "ENTRY" TO MAIN-BRW. 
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

{INSUR\FUNDS\ulptrans.msc}                   /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY F_PIN RS-typ CB-TRANS F_name 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done F_PIN 
         RS-typ CB-TRANS MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY F_pname f_trn_type F_rectyp F_Cur F_Sur 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_IN MAIN-WIN 
PROCEDURE FILL_IN :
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE fill_ord MAIN-WIN 
PROCEDURE fill_ord :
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_OUT MAIN-WIN 
PROCEDURE FILL_OUT :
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
      FIND B-FUNDS    WHERE B-FUNDS.FUNDCODE = T-OUT.FUNDCODE NO-LOCK NO-ERROR.
      IF AVAILABLE B-FUNDS THEN DO:
         FIND B-CURRENCY WHERE B-CURRENCY.CUR_CODE = B-FUNDS.CUR_CODE NO-LOCK NO-ERROR.
         IF AVAILABLE B-CURRENCY THEN T-OUT.CurDesc = B-CURRENCY.Cur_Short.
      END.
      
   END.
   {&OPEN-QUERY-OUT-BRW}
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
IF F_PIN = 0 THEN DO:
    OPEN QUERY MAIN-BRW 
         FOR EACH {&MAIN-TABLE} 
                  {&MAIN-WHERE} NO-LOCK
                  {&MAIN-By-1}.
 END.
 ELSE DO:
   OPEN QUERY MAIN-BRW 
      FOR EACH {&MAIN-TABLE} 
          {&MAIN-WHERE-2} NO-LOCK
          {&MAIN-By-2}.
 
 END.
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
/*   IF B_ADD:SENSITIVE AND F_POL = 0 THEN */
     ASSIGN B_ADD:SENSITIVE    = NO.
  IF AVAILABLE ulptrans AND ulptrans.trn_rectyp <> "0" THEN 
     ASSIGN B_EDIT:SENSITIVE   = NO
            B_DELETE:SENSITIVE = NO
            /*B_OPEN:SENSITIVE   = NO*/
            .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

