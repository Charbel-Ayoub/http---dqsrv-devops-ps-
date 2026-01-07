&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN
       FIELD PRDFLEET  AS CHAR FORMAT "X(15)"
       FIELD POLAGT    AS CHAR FORMAT "X(4)"
       FIELD POLINTRO  AS CHAR FORMAT "X(4)"
       FIELD APPLY_RI  AS LOG FORMAT "yes/no"
       FIELD feeValue AS DEC
       FIELD RIValue AS DEC
       FIELD MValue AS DEC
       FIELD CValue AS DEC
       field polcur as char
       field compcurr as log
       FIELD PNAME AS CHAR
       FIELD GENDER AS CHAR
       FIELD DOB    AS DATE
       FIELD PAYFRQ AS CHAR
       FIELD INCP   AS DATE.
DEFINE TEMP-TABLE T-PRODFUND NO-UNDO LIKE PRODFUND
       FIELD FundType  AS CHAR LABEL "Type" FORMAT "X(1)"
       FIELD FundDesc  AS CHAR LABEL "Fund Name" FORMAT "X(60)"
       FIELD LocalFund AS LOG LABEL "Local" FORMAT "yes/no"
       FIELD Cur_Code AS CHAR LABEL "C/Y" FORMAT "99"
       FIELD Cur_Short AS CHAR LABEL "C/Y" FORMAT "XXXX"
       FIELD Cur_Desc AS CHAR LABEL "C/Y Desc" FORMAT "X(40)"
       FIELD Nbr_Dec AS INT LABEL "#Dec" FORMAT "9"
       FIELD CalCode AS CHAR LABEL "Cal" FORMAT "99"
       FIELD BalUnits AS DEC LABEL "#Units" FORMAT "->>>,>>>,>>9.99<<<<<<"
       FIELD BalValue AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD FeesUnits  AS DEC LABEL "Fees #Units" FORMAT "->>>,>>>,>>9.99<<<<<<"
       FIELD FeesComPct  AS DEC LABEL "Com %" FORMAT ">>9.99%"
       FIELD RIFeesUnits  AS DEC LABEL "R/I Fees #Units" FORMAT "->>>,>>>,>>9.99<<<<<<"
       FIELD PRDFLEET  AS CHAR FORMAT "X(15)"
       FIELD BRATE     AS DEC
       FIELD CompCurr  AS LOG.
DEFINE TEMP-TABLE T-PRODSTR NO-UNDO LIKE PRODSTR.
DEFINE BUFFER T_FUNDS FOR FUNDS.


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

&SCOPED-DEFINE MODULE           MgtFees
&SCOPED-DEFINE MAIN-TABLE       T-PRODFUND
&SCOPED-DEFINE MAIN-KEY         T-PRODFUND.PRODUCT
&SCOPED-DEFINE MAIN-BY-1        

&SCOPED-DEFINE MAIN-LOG         T-PRODFUND.PRODUCT
&SCOPED-DEFINE MAIN-WHERE       where T-PRODFUND.FundCode <> "" NO-LOCK, ~
                                EACH T_FUNDS WHERE T_FUNDS.FundCode = T-PRODFUND.FundCode

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          T-PRODFUND.fundcode
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL            */
&SCOPED-DEFINE M-DEL-MSG         "Proceed with DELETE"
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE PAGE_WIDTH  200
&SCOPED-DEFINE PAGE_LENGTH  61
&SCOPED-DEFINE HEADER_SIZE  7

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.             
&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = "By ,1".

{insur\funds\PlaceOrder.i "NEW"}
DEF TEMP-TABLE T-ORDMFEE LIKE ORDMFEE.

DEF VAR PD_DATE AS DATE NO-UNDO.

DEF VAR cAccountNo  AS CHAR NO-UNDO.
DEF VAR Lc_FRQ      AS CHAR NO-UNDO.
DEF VAR Lc_FeeStr   AS CHAR NO-UNDO.
DEF VAR Lc_RiStr    AS CHAR NO-UNDO.
DEF VAR dBalUnits   AS DEC  NO-UNDO.
DEF VAR dBalValue   AS DEC  NO-UNDO.
DEF VAR dUnitsHeld  AS DEC  NO-UNDO.
DEF VAR Ld_Dsc      AS dec  NO-UNDO.
def var li_eom      as int  no-undo.
DEF VAR LC_FISCAL   AS CHAR NO-UNDO.
DEF VAR LC_RFISCAL  AS CHAR NO-UNDO.
DEF VAR LC_FFISCAL  AS CHAR NO-UNDO.
DEF VAR LD_LstPcss  as date no-undo.
DEF VAR LI_SEQ      AS INT  NO-UNDO.
DEF VAR LD_FEES     AS DEC  NO-UNDO.
DEF VAR LD_com      AS DEC  NO-UNDO.
DEF VAR LD_RFEES    AS DEC  NO-UNDO.
DEF VAR LD_FFEES    AS DEC  NO-UNDO.
DEF VAR LD_FEESv    AS DEC  NO-UNDO.
DEF VAR LD_RFEESv   AS DEC  NO-UNDO.
DEF VAR LD_FFEESv   AS DEC  NO-UNDO.
DEF VAR LI_yr_nod   AS INT  NO-UNDO.
DEF VAR LC_FilesLoc AS CHAR NO-UNDO.
DEF BUFFER SEMA-CODE FOR CODES.

DEF VAR LC_PROD     AS CHAR NO-UNDO.
DEF VAR LC_PRDSTR   AS CHAR NO-UNDO.
DEF VAR LC_AGT      AS CHAR NO-UNDO.
DEF VAR LC_INTRO    AS CHAR NO-UNDO.
DEF VAR LI_POLYR    AS INT  NO-UNDO.
DEF VAR LI_INSAge   AS INT  NO-UNDO.
DEF VAR LI_GCYR     AS INT  NO-UNDO.
DEF VAR LI_GCAge    AS INT  NO-UNDO.
DEF VAR LD_CUMUL    AS DEC  NO-UNDO.
DEF VAR Li_FltSeq   AS int  NO-UNDO.
DEF VAR LI_STRNO    AS INT  NO-UNDO.
DEF VAR LI_SERNO    AS INT  NO-UNDO.
DEF VAR LI_POLNO    AS INT  NO-UNDO.
DEF VAR LI_ACCPIN   AS INT  NO-UNDO.
DEF VAR LL_prepare  AS LOG  NO-UNDO.
DEF VAR LL_alert    AS LOG  NO-UNDO.
DEF VAR ld_brate    AS DEC  NO-UNDO.
DEF VAR ld_arate    AS DEC  NO-UNDO.
DEF VAR ld_RATIO    AS DEC  NO-UNDO.
DEF VAR LL_NDAYS    AS LOG  NO-UNDO.
DEF VAR LD1         AS DATE NO-UNDO.
DEF VAR LD2         AS DATE NO-UNDO.
DEF VAR LC_NAME     AS CHAR NO-UNDO.
DEF VAR LC_GENDER   AS CHAR NO-UNDO.
DEF VAR LD_DOB      AS DATE NO-UNDO.
DEF VAR LC_PAYFRQ   AS CHAR NO-UNDO.
DEF VAR LD_INCP     AS DATE NO-UNDO.

DEF VAR LC_AccKeyTyp AS CHAR NO-UNDO.

{incl\GetNewDate.i}

DEF TEMP-TABLE T-SMRY 
    FIELD Src AS INT 
    FIELD PRD AS CHAR
    FIELD FND AS CHAR
    FIELD MGT AS DEC
    FIELD RI  AS DEC
    FIELD VAL AS DEC FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD MRI AS DEC
  INDEX T-SMRY SRC PRD FND.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PRODFUND T_FUNDS T-ORDTRN CURRENCY PERSONS ~
FUNDS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-PRODFUND.PRDFLEET ~
T-PRODFUND.Str_No T-PRODFUND.FundCode T_FUNDS.FundDesc ~
entry(lookup(T-PRODFUND.MgtFeeFrq,"M,Q,H,Y"),"Monthly,Quarterly,Half-Yearly,Yearly") ~
IF T-PRODFUND.MgtFees = "" THEN "" ELSE "Defined" ~
IF T-PRODFUND.PlancherFees  = "" THEN "" ELSE "Defined" 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-PRODFUND NO-LOCK, ~
      EACH T_FUNDS WHERE T_FUNDS.FundCode = T-PRODFUND.FundCode NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-PRODFUND NO-LOCK, ~
      EACH T_FUNDS WHERE T_FUNDS.FundCode = T-PRODFUND.FundCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-PRODFUND T_FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-PRODFUND
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW T_FUNDS


/* Definitions for BROWSE TRN-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-TRN-BRW T-ORDTRN.PIN T-ORDTRN.Acc_Key ~
T-ORDTRN.FundCode CURRENCY.Cur_Short T-ORDTRN.ReferCode ~
T-ORDTRN.OrdTrn_Amtoday T-ORDTRN.OrdTrn_Value T-ORDTRN.OrdTrn_Unit ~
T-ORDTRN.OrdTrn_ComRate T-ORDTRN.OrdTrn_Fees 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TRN-BRW 
&Scoped-define QUERY-STRING-TRN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ORDTRN.Acc_CurCode NO-LOCK, ~
      EACH PERSONS OF T-ORDTRN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode NO-LOCK ~
    BY T-ORDTRN.PIN ~
       BY T-ORDTRN.Acc_Key ~
        BY T-ORDTRN.FundCode
&Scoped-define OPEN-QUERY-TRN-BRW OPEN QUERY TRN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ORDTRN.Acc_CurCode NO-LOCK, ~
      EACH PERSONS OF T-ORDTRN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode NO-LOCK ~
    BY T-ORDTRN.PIN ~
       BY T-ORDTRN.Acc_Key ~
        BY T-ORDTRN.FundCode.
&Scoped-define TABLES-IN-QUERY-TRN-BRW T-ORDTRN CURRENCY PERSONS FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-TRN-BRW T-ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-TRN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-TRN-BRW PERSONS
&Scoped-define FOURTH-TABLE-IN-QUERY-TRN-BRW FUNDS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-TRN-BRW}

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define FIELDS-IN-QUERY-MAIN-UPDATE-FRAME T-PRODFUND.FundCode 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ~
T-PRODFUND.FundCode 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-UPDATE-FRAME T-PRODFUND
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-UPDATE-FRAME T-PRODFUND
&Scoped-define QUERY-STRING-MAIN-UPDATE-FRAME FOR EACH T-PRODFUND SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-UPDATE-FRAME OPEN QUERY MAIN-UPDATE-FRAME FOR EACH T-PRODFUND SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-UPDATE-FRAME T-PRODFUND
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-UPDATE-FRAME T-PRODFUND


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW Btn_MgtFees Btn_InvstFees TRN-BRW ~
Bn_FundStatement Bn_FundBalance RECT-161 RECT-162 RECT-163 
&Scoped-Define DISPLAYED-OBJECTS F_DATE F_name F_fund F_SAR F_PROD 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 Btn_MgtFees Btn_InvstFees Bn_FundStatement ~
Bn_FundBalance 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_FundBalance 
     LABEL "Account Balance..." 
     SIZE 23 BY 1.05
     FONT 4.

DEFINE BUTTON Bn_FundStatement 
     LABEL "Account Statement..." 
     SIZE 23 BY 1.05
     FONT 4.

DEFINE BUTTON Bn_MgtPrint 
     LABEL "Print ..." 
     SIZE 13 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Prepare 
     LABEL "Prepare..." 
     SIZE 13 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Process 
     LABEL "Process..." 
     SIZE 13 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_InvstFees 
     LABEL "R/I Fees..." 
     SIZE 14.4 BY 1.05
     FONT 4.

DEFINE BUTTON Btn_MgtFees 
     LABEL "Mgt Fees..." 
     SIZE 14.6 BY 1.05
     FONT 4.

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

DEFINE VARIABLE F_DATE AS DATE FORMAT "99/99/9999":U 
     LABEL "Funds Management Fees Processing as at" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE F_DISPL AS CHARACTER FORMAT " X(60)":U 
      VIEW-AS TEXT 
     SIZE 53.2 BY .62
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE F_fund AS CHARACTER FORMAT " X(70)":U 
     LABEL "F/I" 
      VIEW-AS TEXT 
     SIZE 63 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_name AS CHARACTER FORMAT " X(70)":U 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 63 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_PROD AS CHARACTER FORMAT " X(70)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 63 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_SAR AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "S@R" 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-161
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.6 BY 1.67.

DEFINE RECTANGLE RECT-162
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.6 BY 2.48.

DEFINE RECTANGLE RECT-163
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.4 BY 1.67.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.6 BY 1.71.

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

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 75.6 BY 1.81.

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
DEFINE QUERY MAIN-BRW FOR 
      T-PRODFUND, 
      T_FUNDS SCROLLING.

DEFINE QUERY TRN-BRW FOR 
      T-ORDTRN, 
      CURRENCY, 
      PERSONS, 
      FUNDS SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      T-PRODFUND SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-PRODFUND.PRDFLEET COLUMN-LABEL "Product" FORMAT "X(15)":U
      T-PRODFUND.Str_No FORMAT ">>>>>9":U
      T-PRODFUND.FundCode COLUMN-LABEL "F / I" FORMAT "X(12)":U
            WIDTH 11.4
      T_FUNDS.FundDesc COLUMN-LABEL "Name" FORMAT "X(40)":U WIDTH 43.8
      entry(lookup(T-PRODFUND.MgtFeeFrq,"M,Q,H,Y"),"Monthly,Quarterly,Half-Yearly,Yearly") COLUMN-LABEL "Frequency" FORMAT "X(15)":U
            WIDTH 11.8
      IF T-PRODFUND.MgtFees = "" THEN "" ELSE "Defined" COLUMN-LABEL " Fees  Structure" FORMAT "X(10)":U
            WIDTH 15.4
      IF T-PRODFUND.PlancherFees  = "" THEN "" ELSE "Defined" COLUMN-LABEL " R/I Structure" FORMAT "X(10)":U
            WIDTH 13.8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 127.6 BY 7.48
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TRN-BRW MAIN-WIN _STRUCTURED
  QUERY TRN-BRW NO-LOCK DISPLAY
      T-ORDTRN.PIN COLUMN-LABEL "Pin" FORMAT ">>>>>>>9":U
      T-ORDTRN.Acc_Key FORMAT "X(17)":U WIDTH 15.6
      T-ORDTRN.FundCode COLUMN-LABEL "F/ I" FORMAT "X(12)":U WIDTH 10.8
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U
      T-ORDTRN.ReferCode COLUMN-LABEL "" FORMAT "X(2)":U COLUMN-FGCOLOR 4 COLUMN-FONT 8
      T-ORDTRN.OrdTrn_Amtoday COLUMN-LABEL "A/c Units" FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 15.4 COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL "A/c Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 19 COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2
      T-ORDTRN.OrdTrn_Unit COLUMN-LABEL "Fees Units" FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 16 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-ORDTRN.OrdTrn_ComRate COLUMN-LABEL "Com %" FORMAT ">>>9.99%":U
            WIDTH 7.8 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-ORDTRN.OrdTrn_Fees COLUMN-LABEL "R/I Units" FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 13.8 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 127.6 BY 9.95
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     T-PRODFUND.FundCode AT ROW 4.05 COL 27 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16.2 BY 1
     B_OK_MAIN AT ROW 7.29 COL 3.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 7.29 COL 18.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 7.29 COL 46.8
     BN_Prev_Main AT ROW 7.29 COL 52.4
     BN_Next_Main AT ROW 7.29 COL 58
     BN_Last_Main AT ROW 7.29 COL 63.6
     B_HELP_MAIN AT ROW 7.29 COL 70.6 HELP
          "Help"
     RECT-8 AT ROW 7 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 23.6 ROW 3.71
         SIZE 78 BY 9.19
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
         AT COL 47 ROW 4.19
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.29 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.29 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.29 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.29 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.29 COL 106.8 HELP
          "Change Order"
     B_Reports AT ROW 1.29 COL 112.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.29 COL 118 HELP
          "Help"
     Btn_Done AT ROW 1.29 COL 123.6 HELP
          "Exit this Process"
     F_DATE AT ROW 1.43 COL 82 COLON-ALIGNED
     MAIN-BRW AT ROW 2.91 COL 3 HELP
          "Source of Business"
     Bn_Prepare AT ROW 11.05 COL 4 HELP
          "Prepare Managment Process"
     Bn_MgtPrint AT ROW 11.05 COL 17.4 HELP
          "Print Mgt Fees Reports"
     Bn_Process AT ROW 11.05 COL 30.8 HELP
          "Process Managment Fees"
     Btn_MgtFees AT ROW 11.24 COL 100.2 HELP
          "Press to Define Fees Structure"
     Btn_InvstFees AT ROW 11.24 COL 115.4 HELP
          "Press to Define Fees Structure"
     TRN-BRW AT ROW 12.57 COL 3.2 HELP
          "Accounts"
     Bn_FundStatement AT ROW 22.86 COL 106.8 HELP
          "Fund Statement of Account"
     Bn_FundBalance AT ROW 23.95 COL 106.8 HELP
          "Fund Balance"
     ORDER-FILL AT ROW 4.24 COL 60.2 COLON-ALIGNED NO-LABEL
     F_DISPL AT ROW 11.29 COL 43 COLON-ALIGNED NO-LABEL
     F_name AT ROW 22.91 COL 13.4 COLON-ALIGNED
     F_fund AT ROW 23.62 COL 13.4 COLON-ALIGNED
     F_SAR AT ROW 24.29 COL 84 COLON-ALIGNED
     F_PROD AT ROW 24.33 COL 13.4 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.05 COL 2.8
     RECT-161 AT ROW 10.76 COL 3
     RECT-162 AT ROW 22.67 COL 3
     RECT-163 AT ROW 10.76 COL 99.2
     " View" VIEW-AS TEXT
          SIZE 6.6 BY .62 AT ROW 10.43 COL 100.4
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.6 BY 24.52
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-ORDTRN T "?" NO-UNDO ims ORDTRN
      ADDITIONAL-FIELDS:
          FIELD PRDFLEET  AS CHAR FORMAT "X(15)"
          FIELD POLAGT    AS CHAR FORMAT "X(4)"
          FIELD POLINTRO  AS CHAR FORMAT "X(4)"
          FIELD APPLY_RI  AS LOG FORMAT "yes/no"
          FIELD feeValue AS DEC
          FIELD RIValue AS DEC
          FIELD MValue AS DEC
          FIELD CValue AS DEC
          field polcur as char
          field compcurr as log
          FIELD PNAME AS CHAR
          FIELD GENDER AS CHAR
          FIELD DOB    AS DATE
          FIELD PAYFRQ AS CHAR
          FIELD INCP   AS DATE
      END-FIELDS.
      TABLE: T-PRODFUND T "?" NO-UNDO ims PRODFUND
      ADDITIONAL-FIELDS:
          FIELD FundType  AS CHAR LABEL "Type" FORMAT "X(1)"
          FIELD FundDesc  AS CHAR LABEL "Fund Name" FORMAT "X(60)"
          FIELD LocalFund AS LOG LABEL "Local" FORMAT "yes/no"
          FIELD Cur_Code AS CHAR LABEL "C/Y" FORMAT "99"
          FIELD Cur_Short AS CHAR LABEL "C/Y" FORMAT "XXXX"
          FIELD Cur_Desc AS CHAR LABEL "C/Y Desc" FORMAT "X(40)"
          FIELD Nbr_Dec AS INT LABEL "#Dec" FORMAT "9"
          FIELD CalCode AS CHAR LABEL "Cal" FORMAT "99"
          FIELD BalUnits AS DEC LABEL "#Units" FORMAT "->>>,>>>,>>9.99<<<<<<"
          FIELD BalValue AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD FeesUnits  AS DEC LABEL "Fees #Units" FORMAT "->>>,>>>,>>9.99<<<<<<"
          FIELD FeesComPct  AS DEC LABEL "Com %" FORMAT ">>9.99%"
          FIELD RIFeesUnits  AS DEC LABEL "R/I Fees #Units" FORMAT "->>>,>>>,>>9.99<<<<<<"
          FIELD PRDFLEET  AS CHAR FORMAT "X(15)"
          FIELD BRATE     AS DEC
          FIELD CompCurr  AS LOG
      END-FIELDS.
      TABLE: T-PRODSTR T "?" NO-UNDO ims PRODSTR
      TABLE: T_FUNDS B "?" ? ims FUNDS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Managment Fees Processing"
         COLUMN             = 8.8
         ROW                = 2.14
         HEIGHT             = 24.52
         WIDTH              = 131.6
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
/* BROWSE-TAB MAIN-BRW F_DATE MAIN-FRAME */
/* BROWSE-TAB TRN-BRW Btn_InvstFees MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR BUTTON Bn_FundBalance IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Bn_FundStatement IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Bn_MgtPrint IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Prepare IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Process IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_InvstFees IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_MgtFees IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "MGTFEES-PROCESS".

/* SETTINGS FOR FILL-IN F_DATE IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_DISPL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       F_DISPL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN F_fund IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_name IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_PROD IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_SAR IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TRN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODFUND-FORM".

/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-PRODFUND,ims.T_FUNDS WHERE Temp-Tables.T-PRODFUND ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "T_FUNDS.FundCode = T-PRODFUND.FundCode"
     _FldNameList[1]   > "_<CALC>"
"T-PRODFUND.PRDFLEET" "Product" "X(15)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-PRODFUND.Str_No
"T-PRODFUND.Str_No" ? ">>>>>9" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-PRODFUND.FundCode
"T-PRODFUND.FundCode" "F / I" "X(12)" "character" ? ? ? ? ? ? no ? no no "11.4" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T_FUNDS.FundDesc
"T_FUNDS.FundDesc" "Name" "X(40)" "character" ? ? ? ? ? ? no ? no no "43.8" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"entry(lookup(T-PRODFUND.MgtFeeFrq,""M,Q,H,Y""),""Monthly,Quarterly,Half-Yearly,Yearly"")" "Frequency" "X(15)" ? ? ? ? ? ? ? no ? no no "11.8" yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"IF T-PRODFUND.MgtFees = """" THEN """" ELSE ""Defined""" " Fees  Structure" "X(10)" ? ? ? ? ? ? ? no ? no no "15.4" yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"IF T-PRODFUND.PlancherFees  = """" THEN """" ELSE ""Defined""" " R/I Structure" "X(10)" ? ? ? ? ? ? ? no ? no no "13.8" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _TblList          = "Temp-Tables.T-PRODFUND"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TRN-BRW
/* Query rebuild information for BROWSE TRN-BRW
     _TblList          = "Temp-Tables.T-ORDTRN,ims.CURRENCY WHERE Temp-Tables.T-ORDTRN ...,ims.PERSONS OF Temp-Tables.T-ORDTRN,ims.FUNDS WHERE Temp-Tables.T-ORDTRN ..."
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.T-ORDTRN.PIN|yes,Temp-Tables.T-ORDTRN.Acc_Key|yes,Temp-Tables.T-ORDTRN.FundCode|yes"
     _JoinCode[2]      = "CURRENCY.Cur_Code = T-ORDTRN.Acc_CurCode"
     _JoinCode[4]      = "FUNDS.FundCode = T-ORDTRN.FundCode"
     _FldNameList[1]   > Temp-Tables.T-ORDTRN.PIN
"T-ORDTRN.PIN" "Pin" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ORDTRN.Acc_Key
"T-ORDTRN.Acc_Key" ? "X(17)" "character" ? ? ? ? ? ? no ? no no "15.6" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-ORDTRN.FundCode
"T-ORDTRN.FundCode" "F/ I" "X(12)" "character" ? ? ? ? ? ? no ? no no "10.8" yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? ? ? ? ? ? no "" no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-ORDTRN.ReferCode
"T-ORDTRN.ReferCode" "" "X(2)" "character" ? 4 8 ? ? ? no "Min Unit Balance Alert" no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-ORDTRN.OrdTrn_Amtoday
"T-ORDTRN.OrdTrn_Amtoday" "A/c Units" "->>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 2 ? ? 2 ? no "" no no "15.4" yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" "A/c Value" ? "decimal" ? 2 ? ? 2 ? no ? no no "19" yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-ORDTRN.OrdTrn_Unit
"T-ORDTRN.OrdTrn_Unit" "Fees Units" "->>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 4 ? 15 1 ? no ? no no "16" yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.T-ORDTRN.OrdTrn_ComRate
"T-ORDTRN.OrdTrn_ComRate" "Com %" ">>>9.99%" "decimal" ? 4 ? 15 1 ? no ? no no "7.8" yes no no "U" "" ""
     _FldNameList[10]   > Temp-Tables.T-ORDTRN.OrdTrn_Fees
"T-ORDTRN.OrdTrn_Fees" "R/I Units" "->>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 4 ? 15 1 ? no "" no no "13.8" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE TRN-BRW */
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_FundBalance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FundBalance MAIN-WIN
ON CHOOSE OF Bn_FundBalance IN FRAME MAIN-FRAME /* Account Balance... */
DO:
   RUN AccountBalance.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FundStatement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FundStatement MAIN-WIN
ON CHOOSE OF Bn_FundStatement IN FRAME MAIN-FRAME /* Account Statement... */
DO:
   RUN AccountStatement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_MgtPrint
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MgtPrint MAIN-WIN
ON CHOOSE OF Bn_MgtPrint IN FRAME MAIN-FRAME /* Print ... */
DO:
DO WITH FRAME MAIN-FRAME:

   ASSIGN Bn_Prepare:sensitive = NO
          Bn_MgtPrint:sensitive = NO
          Bn_Process:sensitive = NO.
   DISABLE {&list-6}.
   RUN MgtPrint.
   ASSIGN Bn_Prepare:sensitive = YES
          Bn_MgtPrint:sensitive = YES
          Bn_Process:sensitive = YES.
   ENABLE {&list-6}.
   APPLY "ENTRY" TO MAIN-BRW.
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Prepare
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Prepare MAIN-WIN
ON CHOOSE OF Bn_Prepare IN FRAME MAIN-FRAME /* Prepare... */
DO:
DO WITH FRAME MAIN-FRAME:
   ASSIGN Bn_Prepare:sensitive = NO
          Bn_Process:sensitive = NO
          LL_prepare = FALSE
          F_DISPL:VISIBLE = YES.
   DISABLE {&list-6} .
   RUN PrepareProcess.
   ASSIGN Bn_Prepare:sensitive = YES
          F_DISPL:VISIBLE = NO.
   ENABLE {&list-6}.
   APPLY "ENTRY" TO MAIN-BRW.
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Process
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Process MAIN-WIN
ON CHOOSE OF Bn_Process IN FRAME MAIN-FRAME /* Process... */
DO:
DO WITH FRAME MAIN-FRAME:
    LL_Work = no.
    MESSAGE "Sure you want to Generate the Managment Fees Process...?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    ASSIGN Bn_Prepare:sensitive  = NO
           Bn_MgtPrint:sensitive = NO
           Bn_Process:sensitive  = NO.
    DISABLE {&list-6}.
    RUN PLACE_FEES.
    IF RETURN-VALUE = "ERROR" THEN do:
        ASSIGN Bn_Prepare:sensitive  = YES
               Bn_MgtPrint:sensitive = YES
               Bn_Process:sensitive  = YES.
        ENABLE {&list-6}.
        APPLY "ENTRY" TO MAIN-BRW.
        RETURN NO-APPLY.
    END.
    run UpdateSema.
    MESSAGE "Process Normaly Terminated".
    apply "choose" to Btn_Done.
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_InvstFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_InvstFees MAIN-WIN
ON CHOOSE OF Btn_InvstFees IN FRAME MAIN-FRAME /* R/I Fees... */
DO:
   LC_Work = T-PRODFUND.PlancherFees.
   RUN insur\FeeStruct.w("VIEW", "", INPUT-OUTPUT LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_MgtFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_MgtFees MAIN-WIN
ON CHOOSE OF Btn_MgtFees IN FRAME MAIN-FRAME /* Mgt Fees... */
DO:

   LC_Work = T-PRODFUND.MgtFees.
   RUN insur\DrgFeeStruct.w("VIEW", "", INPUT-OUTPUT LC_Work).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   {incl\TM-Add.i}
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
   {incl\TM-Edit.i}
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN DO:
      IF FUNDS.FundType = "3" THEN
         DISABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
      ELSE
         ENABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
   END.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE T-PRODFUND THEN DO:
      ASSIGN Btn_MgtFees:SENSITIVE = (IF AVAILABLE T-PRODFUND AND T-PRODFUND.MgtFees <> "" THEN ENTRY(1,Btn_MgtFees:PRIVATE-DATA) = "1" ELSE NO)
             Btn_InvstFees:SENSITIVE = (IF AVAILABLE T-PRODFUND AND T-PRODFUND.PlancherFees <> "" THEN ENTRY(1,Btn_InvstFees:PRIVATE-DATA) = "1" ELSE NO)
             .
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TRN-BRW
&Scoped-define SELF-NAME TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW MAIN-WIN
ON ENTRY OF TRN-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE Btn_MgtFees Btn_InvstFees WITH FRAME MAIN-FRAME.
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW MAIN-WIN
ON ROW-DISPLAY OF TRN-BRW IN FRAME MAIN-FRAME
DO:
   IF T-ORDTRN.ORDTRN_UNIT    = 0 THEN T-ORDTRN.ORDTRN_UNIT:FGCOLOR    IN BROWSE TRN-BRW = 15.
   IF T-ORDTRN.ORDTRN_COMRATE = 0 THEN T-ORDTRN.ORDTRN_COMRATE:FGCOLOR IN BROWSE TRN-BRW = 15.
   IF T-ORDTRN.ORDTRN_FEES    = 0 THEN T-ORDTRN.ORDTRN_FEES:FGCOLOR    IN BROWSE TRN-BRW = 15.
      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW MAIN-WIN
ON VALUE-CHANGED OF TRN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-ORDTRN THEN DO:
      assign f_name:screen-value = {incl\fullname.i}
             f_fund:screen-value = FUNDS.FundDesc
             F_PROD:screen-value = entry(1,T-ORDTRN.PRDFLEET)
             F_SAR:screen-value  = STRING(T-ORDTRN.CVALUE - T-ORDTRN.MVALUE).
   END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{INSUR\FUNDS\Prcs_Mgt.msc}                   /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AccountBalance MAIN-WIN 
PROCEDURE AccountBalance :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE t-ordtrn THEN RETURN "".
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDbal.w (t-ordtrn.pin,t-ordtrn.Acc_key,t-ordtrn.FundCode).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AccountStatement MAIN-WIN 
PROCEDURE AccountStatement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
def var ld_sdate as date no-undo.
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE t-ordtrn THEN RETURN "".
   ld_sdate = DATE(MONTH(TODAY),1, YEAR(TODAY)).
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (t-ordtrn.PIN,t-ordtrn.Acc_Key,t-ordtrn.Fundcode, LD_sDate).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

RETURN "".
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
  DISPLAY F_DATE F_name F_fund F_SAR F_PROD 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW Btn_MgtFees Btn_InvstFees TRN-BRW Bn_FundStatement 
         Bn_FundBalance RECT-161 RECT-162 RECT-163 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE T-PRODFUND THEN 
    DISPLAY T-PRODFUND.FundCode 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE T-PRODFUND.FundCode B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LOADFUND MAIN-WIN 
PROCEDURE LOADFUND :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   DEF VAR LL_ONE AS LOG NO-UNDO.
   DEF VAR LC_FLEET AS CHAR NO-UNDO.
   Find First T-PRODFUND where T-PRODFUND.Product = LC_PRDSTR
                           AND T-PRODFUND.Str_No  = LI_STRNO NO-LOCK no-error.
   IF AVAILABLE T-PRODFUND THEN RETURN "".
   LC_FLEET = LC_PRDSTR.
   IF NUM-ENTRIES(LC_PRDSTR,"-") > 1 THEN DO:
      FIND FIRST FLEETPOL WHERE FLEETPOL.POL_SERNO = INT(ENTRY(2,LC_PRDSTR,"-")) NO-LOCK NO-ERROR.
      IF AVAILABLE FLEETPOL THEN DO:
         FIND PERSONS WHERE PERSONS.PIN = FLEETPOL.PIN NO-LOCK NO-ERROR.
         IF AVAILABLE PERSONS THEN DO:
            LC_FLEET = ENTRY(1,LC_PRDSTR,"-") + "-" + ENTRY(1,PERSONS.Maiden," ").
         END.
      END.
   END.
   LL_ONE = FALSE.
   FOR EACH PRODFUND WHERE PRODFUND.Product = LC_PRDSTR
                       AND PRODFUND.Str_No  = LI_STRNO NO-LOCK,
       EACH FUNDS WHERE FUNDS.FundCode = PRODFUND.FundCode NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.Cur_Code NO-LOCK:
       ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = PRODFUND.Product + "-" + STRING(PRODFUND.Str_No) + "-" + PRODFUND.FundCode.
       IF FUNDS.FundType = "3" THEN NEXT.
       IF PRODFUND.MgtFeeFrq = "" THEN DO:
          RUN insur\prod\ALPGetStr.p (LC_PRDSTR, LI_STRNO, "MgtFeesFrq", "", OUTPUT LC_FRQ).
       END.
       ELSE LC_FRQ = PRODFUND.MgtFeeFrq.
       LC_WORK = "".
       CASE LC_FRQ:
          WHEN "M" THEN LC_WORK = "1,2,3,4,5,6,7,8,9,10,11,12".
          WHEN "Q" THEN LC_WORK = "3,6,9,12".
          WHEN "H" THEN LC_WORK = "6,12".
          WHEN "Y" THEN LC_WORK = "12".
       END.
       IF LOOKUP(STRING(MONTH(PD_DATE)),LC_WORK) = 0 THEN NEXT.
       assign Lc_FeeStr = PRODFUND.MgtFees
              Lc_RiStr  = PRODFUND.PlancherFees.
       IF PRODFUND.MgtFeeFrq = "" THEN DO:
          RUN insur\prod\ALPGetStr.p (LC_PRDSTR, LI_STRNO, "MgtFeeStructure", "", OUTPUT Lc_FeeStr).
          RUN insur\prod\ALPGetStr.p (LC_PRDSTR, LI_STRNO, "PlancherFeeStructure", "", OUTPUT Lc_RiStr).
       END.
       IF Lc_FeeStr = "" AND Lc_RiStr = "" THEN NEXT.
       RUN insur\prod\ALPGetStr.p (LC_PRDSTR, LI_STRNO, "CompensateCurr", "", OUTPUT Lc_WORK).
     
       CREATE T-PRODFUND.
       BUFFER-COPY   PRODFUND
                TO T-PRODFUND
            ASSIGN T-PRODFUND.Cur_Code      = FUNDS.Cur_Code
                   T-PRODFUND.Cur_Short     = CURRENCY.Cur_Short
                   T-PRODFUND.Cur_Desc      = CURRENCY.Cur_Desc
                   T-PRODFUND.Nbr_Dec       = CURRENCY.Nbr_Dec
                   T-PRODFUND.CalCode       = FUNDS.CalCode
                   T-PRODFUND.LocalFund     = FUNDS.LocalFund
                   T-PRODFUND.FundDesc      = FUNDS.FundDesc
                   T-PRODFUND.FundType      = FUNDS.FundType
                   T-PRODFUND.MgtFeeFrq     = LC_FRQ
                   T-PRODFUND.MgtFees       = Lc_FeeStr
                   T-PRODFUND.PlancherFees  = Lc_RiStr
                   T-PRODFUND.PRDFLEET      = LC_FLEET
                   T-PRODFUND.CompCurr      = (LC_WORK = "YES" OR LC_WORK = "TRUE").
       run insur\funds\getfdrate.p(buffer funds, pd_date, output ld_brate,output ld_arate).
       ASSIGN T-PRODFUND.BRATE = ld_brate.
       IF T-PRODFUND.MinBalValue <> 0 THEN DO:
          ASSIGN LD_WORK = ROUND(T-PRODFUND.MinBalValue / LD_bRATE,6)
                 T-PRODFUND.MinBalUnits = MAX(T-PRODFUND.MinBalUnits,LD_WORK).
       END.
       LL_ONE = TRUE.
   END.
   IF NOT LL_ONE THEN DO:
       CREATE T-PRODFUND.
       ASSIGN T-PRODFUND.Product  = LC_PRDSTR
              T-PRODFUND.Str_No   = LI_STRNO
              T-PRODFUND.FundCode = "".
       RELEASE T-PRODFUND.
   END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockSema MAIN-WIN 
PROCEDURE LockSema :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
       FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                        AND SEMA-CODE.CODE     = "MGTFEES"
                      EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SEMA-CODE THEN DO:
          IF LOCKED SEMA-CODE THEN RETURN "Another Station is Doing this Process".
          ELSE RETURN "Semaphore Record Not Created".
       END.
    END.
    FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "MGTFEES"
                   NO-WAIT NO-ERROR.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MgtPrint MAIN-WIN 
PROCEDURE MgtPrint :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
def var lc_rep as char no-undo.
DEF VAR LC_CUR       AS CHAR    NO-UNDO.
DEF VAR DESC_PIN     AS CHAR    NO-UNDO.
DEF VAR LC_Report    AS CHAR    NO-UNDO.
DEF VAR LC_Filter    AS CHAR    NO-UNDO.
DEF VAR LC_DocType   AS CHAR    NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR    NO-UNDO.
DEF VAR lc_work      AS CHAR    NO-UNDO.
DEF VAR lc_works     AS CHAR    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LC_WORKS    = "Mangement Fees Report,R/I Fees Report" +
                 (IF LL_ALERT THEN ",Min. Balance Report" ELSE "") +
                 "|1,3" + 
                 (IF LL_ALERT THEN ",2" ELSE "").
   RUN UTIL\INPRADIO.W ("2","Select Report",LC_WORKS,
                           "You can select between ....",
                           INPUT-OUTPUT lc_rep, INPUT-OUTPUT ll_WORK).
   IF RETURN-VALUE = "ERROR" OR LL_WORK THEN RETURN "ERROR".
   IF LC_rep = "1" THEN DO:
      RUN MgtPrint1(LC_rep).
      RETURN RETURN-VALUE.
   END.
   IF LC_rep = "3" THEN DO:
      RUN MgtPrint1(LC_rep).
      RETURN RETURN-VALUE.
   END.

   FOR EACH DOCDET   WHERE DOCDET.DocType  = "MNGPRC-" + GC_STATION:
      DELETE DOCDET.
   END.
   FOR EACH T-ORDTRN NO-LOCK:
      IF LC_REP = "2" AND T-ORDTRN.ReferCode = "" THEN NEXT.
      FIND CURRENCY WHERE CURRENCY.Cur_Code = T-ORDTRN.Acc_CurCode NO-LOCK NO-ERROR.
      ASSIGN LC_CUR = (IF AVAILABLE CURRENCY THEN CURRENCY.CUR_SHORT ELSE "--").
      find persons where persons.pin = T-ORDTRN.PIN no-lock no-error.
      if available persons then ASSIGN DESC_PIN  = {incl\fullname.i}.
                           ELSE ASSIGN DESC_PIN  = "--".
      
      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "MNGPRC-" + GC_STATION
             DOCDET.Det_Seq     = T-ORDTRN.PIN
             DOCDET.Det_Section = T-ORDTRN.Acc_Key
             DOCDET.Det_Fld1    = T-ORDTRN.FundCode
             DOCDET.Det_Fld2    = LC_CUR + "^" + DESC_PIN
             DOCDET.Det_Fld3    = T-ORDTRN.ReferCode
             DOCDET.Det_Fld4    = STRING(T-ORDTRN.OrdTrn_Amtoday,"->>>,>>>,>>9.9<<<<<<<<")  
             DOCDET.Det_Fld5    = STRING(T-ORDTRN.OrdTrn_Value,"->>>,>>>,>>>,>>9.99<")
             DOCDET.Det_Fld6    = STRING(T-ORDTRN.OrdTrn_Unit,"->>>,>>>,>>9.9<<<<<<<<<")
             DOCDET.Det_Fld7    = STRING(T-ORDTRN.OrdTrn_ComRate,">>>9.99%")
             DOCDET.Det_Fld8    = STRING(T-ORDTRN.OrdTrn_Fees,"->>>,>>>,>>9.9<<<<<<<<<").
   END.
    find first DOCDET where DOCDET.DocType     = "MNGPRC-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "".
    end.
    
    ASSIGN LC_DocType = "MNGPRC-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = "MNG-PRC"
             lc_work    = "insur\reports\Reports.prl"
             LC_Program = LC_WORK   /*GetProgram(LC_Work, GL_Develop)*/ .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "Managment Fees Processing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MgtPrint1 MAIN-WIN 
PROCEDURE MgtPrint1 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pc_rp AS CHAR NO-UNDO.  /*1 / 3*/
DEF VAR Ld_Sumvalue AS DEC NO-UNDO.

DEF VAR LC_CUR      AS CHAR     NO-UNDO.
DEF VAR LC_acc      AS CHAR     NO-UNDO.
DEF VAR LC_name     AS CHAR     NO-UNDO.
DEF VAR Ld_cur_risk AS DEC      NO-UNDO.
DEF VAR Ld_PIN_risk AS DEC      NO-UNDO.
DEF VAR Ld_acc_risk AS DEC      NO-UNDO.
DEF VAR Ld_risk     AS DEC      NO-UNDO.
DEF VAR LC_File     AS CHAR     NO-UNDO.
DEF VAR ld_rate     AS DEC      NO-UNDO.
DEF VAR li_dec      AS INT      NO-UNDO.
DEF VAR ll_display  AS LOG      NO-UNDO.
DEF VAR ll_SUMRY    AS LOG      NO-UNDO.
DEF VAR LC_display  AS CHAR     NO-UNDO.
FORM WITH FRAME src-OUT   DOWN WIDTH 200 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
FORM WITH FRAME line-OUT  DOWN WIDTH 300 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
FORM WITH FRAME line1-OUT DOWN WIDTH 200 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
FORM WITH FRAME line2-OUT DOWN WIDTH 200 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
FORM WITH FRAME line3-OUT DOWN WIDTH 200 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
FORM WITH FRAME line4-OUT DOWN WIDTH 200 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
FORM WITH FRAME line5-OUT DOWN WIDTH 200 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
FORM WITH FRAME line6-OUT DOWN WIDTH 200 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
FORM WITH FRAME line7-OUT DOWN WIDTH 200 NO-LABEL NO-BOX USE-TEXT STREAM-IO.

LC_File = LC_FilesLoc + (IF pc_rp = "1" THEN "MG-" ELSE "RI-") + STRING(YEAR(F_DATE),"9999") + string(MONTH(F_DATE),"99") + ".prn".
                 
OUTPUT STREAM R-STREAM TO VALUE(LC_File)  PAGED PAGE-SIZE {&PAGE_LENGTH}.
FORM HEADER
     GC_CoName                               AT 2    FORMAT "X(40)"
     "Date:"                                 AT 100
     TODAY                               FORMAT "99/99/9999" 
     SKIP(1)
     (IF PC_RP = "1" THEN "Management Fees As At: " ELSE "      R/I Fees   As At: ")  AT 45 FORMAT "x(23)"
     F_DATE                                FORMAT "99/99/9999"
     "Page:"                                 AT 100
    TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"   
     SKIP(1)
     "Source:" persons.pin 
     LC_name FORMAT "x(30)"
     (IF LL_SUMRY THEN "       (Summary)" ELSE "") FORMAT "x(20)"
    SKIP (1)
    (IF LL_SUMRY = NO THEN 
        (IF PC_RP = "1" THEN "      A/c    C/y     Fund        Mgt Fees     Com %      R/I Fees      Add. Fees        Risk      " 
        ELSE                 "      A/c             Name                  G D.O.Birth  Inception  F  C/y   Fund       R/I Fees      Value At EOM   Market Value  Cumul. Value  Risk      ")
     ELSE (IF PC_RP = "1" THEN "     Product       Fund       Mgt Fees       R/I Fees      Add. Fees  " 
           ELSE                "     Product       Fund       R/I Fees   Value At EOM   " )) AT 1 FORMAT "x(190)"
    
    (IF LL_SUMRY = NO THEN
        (IF PC_RP = "1" THEN "------------ ----- ---------- -------------- -------- -------------- -------------- ---------------"
         ELSE                "------------ ------------------------------ - ---------- ---------- - ----- ---------- ------------- -------------  ------------- ------------- -------------")
     ELSE (IF PC_RP = "1" THEN "------------ ---------- -------------- -------------- --------------" 
           ELSE                "------------ ---------- -------------- -------------- "))  AT 1 FORMAT "x(190)"
    WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.


DO WITH FRAME MAIN-FRAME:
   FOR EACH T-ORDTRN NO-LOCK
       BREAK BY T-ordtrn.SerialNo
             BY T-ORDTRN.PIN
             BY T-ORDTRN.Acc_Key
             BY T-ORDTRN.Acc_CurCode
             BY T-ORDTRN.FundCode  :
       IF FIRST-OF (T-ordtrn.SerialNo) THEN DO:
          find persons where persons.pin = T-ordtrn.SerialNo no-lock no-error.
          LC_name = {incl\fullname.i}.
          VIEW STREAM R-STREAM FRAME REP-Header.
       END.
       IF FIRST-OF (T-ORDTRN.PIN) THEN DO:
          ld_PIN_risk = 0.
       END.
       IF FIRST-OF (T-ORDTRN.Acc_Key) THEN DO:
          ASSIGN LC_acc = T-ORDTRN.Acc_Key
                 ld_acc_risk = 0.
          DISPLAY STREAM R-STREAM "" with frame src-OUT.
       END.
       IF FIRST-OF (T-ORDTRN.Acc_CurCode) THEN DO:
          FIND CURRENCY WHERE CURRENCY.Cur_Code = T-ORDTRN.Acc_CurCode NO-LOCK NO-ERROR.
          ASSIGN LC_CUR = (IF AVAILABLE CURRENCY THEN CURRENCY.CUR_SHORT ELSE "--").
          run lib\Getcycvrat.p(T-ORDTRN.Acc_CurCode,T-ORDTRN.polcur,PD_DATE, output ld_rate, output li_dec).
          Ld_cur_risk = 0.
       END.
       Ld_risk = T-ORDTRN.CVALUE - T-ORDTRN.MVALUE.
       ld_cur_risk = ld_cur_risk + ld_risk.
       
       ll_display = FALSE.
       IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - 1 THEN DO:
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.       
          DISPLAY STREAM R-STREAM "" with frame src-OUT.
          ll_display = TRUE.
       END.

       IF pc_rp = "1" THEN DO:
           DISPLAY STREAM R-STREAM LC_acc                  FORMAT "x(12)"             WHEN (FIRST-OF (T-ORDTRN.Acc_Key) OR ll_display)
                                   LC_cur                  FORMAT "x(5)"              WHEN (FIRST-OF (T-ORDTRN.Acc_CurCode)  OR ll_display)
                                   T-ORDTRN.FundCode       FORMAT "x(10)"
                                   T-ORDTRN.OrdTrn_Unit    FORMAT "->>>,>>>,>>9.9<<<<<"
                                   T-ORDTRN.OrdTrn_ComRate FORMAT ">>>9.99%"
                                   T-ORDTRN.OrdTrn_Fees    FORMAT "->>>,>>>,>>9.9<<<<<" WHEN (T-ORDTRN.APPLY_RI = YES)
                                   T-ORDTRN.OrdTrn_Fees    FORMAT "->>>,>>>,>>9.9<<<<<" WHEN (T-ORDTRN.APPLY_RI = NO)
                                   ld_cur_risk             FORMAT "->>>,>>>,>>9.99"     WHEN (LAST-OF (T-ORDTRN.Acc_CurCode) AND NOT T-ordtrn.CompCurr AND ld_cur_risk > 0)
                   WITH FRAME line-out.
                   DOWN STREAM R-STREAM with frame line-out.
       END.
       ELSE DO:
           IF T-ORDTRN.APPLY_RI = YES THEN DO:
              FIND T-PRODFUND where T-PRODFUND.Product = entry(2,T-ORDTRN.PRDFLEET)
                                AND T-PRODFUND.Str_No  = INT(entry(3,T-ORDTRN.PRDFLEET))
                                AND T-PRODFUND.FundCode  = T-ORDTRN.FundCode NO-LOCK NO-ERROR.
               LD_WORK = (IF AVAILABLE T-PRODFUND THEN round(T-ORDTRN.OrdTrn_Fees * T-PRODFUND.BRATE,T-PRODFUND.Nbr_Dec) ELSE 0).
               DISPLAY STREAM R-STREAM LC_acc                  FORMAT "x(12)"           WHEN (FIRST-OF (T-ORDTRN.Acc_Key) OR ll_display)
                                       T-ORDTRN.PNAME          FORMAT "x(30)"           WHEN (FIRST-OF (T-ORDTRN.Acc_Key) OR ll_display)
                                       T-ORDTRN.GENDER         FORMAT "x(1)"            WHEN (FIRST-OF (T-ORDTRN.Acc_Key) OR ll_display) 
                                       T-ORDTRN.DOB            FORMAT "99/99/9999"      WHEN (FIRST-OF (T-ORDTRN.Acc_Key) OR ll_display)
                                       T-ORDTRN.INCP           FORMAT "99/99/9999"      WHEN (FIRST-OF (T-ORDTRN.Acc_Key) OR ll_display)
                                       T-ORDTRN.payfrq         FORMAT "x(1)"            WHEN (FIRST-OF (T-ORDTRN.Acc_Key) OR ll_display)
                                       LC_cur                  FORMAT "x(5)"            WHEN (FIRST-OF (T-ORDTRN.Acc_CurCode)  OR ll_display)
                                       T-ORDTRN.FundCode       FORMAT "x(10)"
                                       T-ORDTRN.OrdTrn_Fees    FORMAT "->,>>>,>>9.9<<<<<" 
                                       LD_WORK                 FORMAT "->,>>>,>>9.99<<<<" 
                                       T-ORDTRN.MVALUE         FORMAT "->,>>>,>>9.99"
                                       T-ORDTRN.CVALUE         FORMAT "->,>>>,>>9.99"
                                       ld_cur_risk             FORMAT "->,>>>,>>9.99" WHEN (LAST-OF (T-ORDTRN.Acc_CurCode) AND NOT T-ordtrn.CompCurr AND ld_cur_risk > 0)
                       WITH FRAME line3-out.
                       DOWN STREAM R-STREAM with frame line3-out.
           END.
       END.
       IF LAST-OF (T-ORDTRN.Acc_CurCode) THEN DO:
           IF T-ordtrn.CompCurr THEN DO:
               IF T-ORDTRN.polcur = T-ORDTRN.Acc_CurCode THEN DO:
                   Ld_acc_risk = Ld_acc_risk + Ld_cur_risk.
               END.
               ELSE DO:
                   Ld_work  = ROUND(ld_cur_risk * ld_rate,li_dec).
                   Ld_acc_risk = Ld_acc_risk + Ld_work.
               END.
           END.
           IF T-ordtrn.CompCurr OR ld_CUR_risk > 0 THEN DO:
               IF T-ORDTRN.Acc_CurCode = "02" THEN DO:
                  ld_PIN_risk = ld_PIN_risk + ld_CUR_risk.
               END.
               ELSE DO:
                 run lib\Getcycvrat.p(T-ORDTRN.Acc_CurCode,"02",PD_DATE, output ld_rate, output li_dec).
                 Ld_work  = ROUND(ld_cur_risk * ld_rate,li_dec).
                 Ld_PIN_risk = Ld_PIN_risk + Ld_work.
               END.
           END.
       END.
       IF LAST-OF (T-ORDTRN.Acc_Key) AND T-ordtrn.CompCurr AND ld_acc_risk > 0 THEN DO:
          FIND CURRENCY WHERE CURRENCY.Cur_Code = T-ORDTRN.polcur NO-LOCK NO-ERROR.
          ASSIGN LC_CUR = (IF AVAILABLE CURRENCY THEN CURRENCY.CUR_SHORT ELSE "--").
          IF pc_rp = "1" THEN DO:
              DISPLAY STREAM R-STREAM LC_cur                  FORMAT "x(5)"            AT 14 
                                      ld_acc_risk             FORMAT "->>>,>>>,>>9.99" AT 83
                      WITH FRAME line1-out.
              DOWN STREAM R-STREAM with frame line1-out.
          END.
          ELSE DO:
              DISPLAY STREAM R-STREAM LC_cur                  FORMAT "x(5)"            AT 71
                                      ld_acc_risk             FORMAT "->,>>>,>>9.99" AT 145
                      WITH FRAME line5-out.
              DOWN STREAM R-STREAM with frame line5-out.
          END.
       END.
       IF LAST-OF (T-ORDTRN.PIN) AND ld_PIN_risk > 0 THEN DO:
          FIND CURRENCY WHERE CURRENCY.Cur_Code = "02" NO-LOCK NO-ERROR.
          ASSIGN LC_CUR = (IF AVAILABLE CURRENCY THEN CURRENCY.CUR_SHORT ELSE "--").
          IF pc_rp = "1" THEN DO:
              DISPLAY STREAM R-STREAM LC_cur                  FORMAT "x(5)"            AT 14 
                                      ld_PIN_risk             FORMAT "->>>,>>>,>>9.99" AT 83
                      WITH FRAME line7-out.
              DOWN STREAM R-STREAM with frame line7-out.
          END.
          ELSE DO:
              DISPLAY STREAM R-STREAM T-ORDTRN.PNAME          FORMAT "X(30)"           AT 14
                                      "(Totals)"
                                      LC_cur                  FORMAT "x(5)"            AT 71
                                      ld_PIN_risk             FORMAT "->,>>>,>>9.99" AT 145
                      WITH FRAME line6-out.
              DOWN STREAM R-STREAM with frame line6-out.
          END.
       END.
       IF LAST-OF (T-ordtrn.SerialNo) THEN DO:
          ll_SUMRY = YES.
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.       
          DISPLAY STREAM R-STREAM "" with frame src-OUT.
          FOR EACH T-SMRY WHERE T-SMRY.Src = t-ordtrn.SerialNo NO-LOCK
              BREAK BY T-SMRY.PRD
                    BY T-SMRY.FND:
              IF pc_rp = "1" THEN DO:
                 DISPLAY STREAM R-STREAM T-SMRY.PRD              FORMAT "x(12)"           WHEN FIRST-OF (T-SMRY.PRD)
                                         T-SMRY.FND              FORMAT "x(10)"
                                         T-SMRY.MGT              FORMAT "->>>,>>>,>>9.9<<<<<"
                                         T-SMRY.RI               FORMAT "->>>,>>>,>>9.9<<<<<" 
                                         T-SMRY.MRI              FORMAT "->>>,>>>,>>9.9<<<<<" WHEN (T-SMRY.MRI <> 0)
                          WITH FRAME line2-out.
                 DOWN STREAM R-STREAM with frame line2-out.
              END.
              ELSE DO:
                 DISPLAY STREAM R-STREAM T-SMRY.PRD              FORMAT "x(12)"           WHEN FIRST-OF (T-SMRY.PRD)
                                         T-SMRY.FND              FORMAT "x(10)"
                                         T-SMRY.RI               FORMAT "->>>,>>>,>>9.9<<<<<" 
                                         T-SMRY.VAL              FORMAT "->>>,>>>,>>9.9<<<<<"
                         WITH FRAME line4-out.
                 DOWN STREAM R-STREAM with frame line4-out.
              END.
          END.
          ll_SUMRY = NO.
       END.
   END.
END.
OUTPUT STREAM R-STREAM CLOSE.
RUN util\ViewFilD.w (LC_File).
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\Void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PLACE_FEES MAIN-WIN 
PROCEDURE PLACE_FEES :
def var li_hdrSeq   as int no-undo.
def var li_detSeq   as int no-undo.
def var li_trnSeq   as int no-undo.
def var li_trnsSeq  as int no-undo.
def var ld_today    as date no-undo.
ld_today = today.
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":

FOR EACH T-ORDTRN NO-LOCK,
    EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE NO-LOCK,
    EACH CURRENCY WHERE CURRENCY.CUR_CODE = FUNDS.CUR_CODE NO-LOCK
    BREAK BY t-ordtrn.SerialNo
          BY T-ORDTRN.FundCode:

    ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = STRING(T-ORDTRN.PIN) + "-" + T-ORDTRN.Acc_Key + "-" + T-ORDTRN.FundCode.
    IF FIRST-OF(t-ordtrn.SerialNo) THEN DO:
       ASSIGN Li_hdrSeq = 0
              LC_FISCAL = ""
              LC_RFISCAL = ""
              LC_FFISCAL = "".
    END.
    IF FIRST-OF(T-ORDTRN.FundCode) THEN DO:
       ASSIGN LD_FEES   = 0
              LD_RFEES  = 0
              LD_FFEES  = 0
              LD_FEESv  = 0
              LD_RFEESv = 0
              LD_FFEESv = 0
              LD_com    = 0.
       IF Li_hdrSeq = 0 THEN DO:
          find last ordhdr where ORDHDR.Fiscal_Year = GC_FISCAL
                             and ORDHDR.Station_No  = GC_Station no-lock no-error.
          if available ordhdr then Li_hdrSeq = ORDHDR.Order_No + 1.
                              else Li_hdrSeq = 1.
          CREATE ORDHDR.
          ASSIGN ORDHDR.Fiscal_Year    = GC_FISCAL
                 ORDHDR.Station_No     = GC_Station 
                 ORDHDR.Order_No       = Li_hdrSeq
                 ORDHDR.Order_Date     = PD_DATE
                 ORDHDR.Ord_recseq     = next-value(ordtrn_seq)
                 ORDHDR.User_No        = GI_UserNo
                 ORDHDR.Trns_Type      = "2"
                 ORDHDR.Acc_Key        = "#FA_MGT#"
                 ORDHDR.PIN            = t-ordtrn.SerialNo
                 ORDHDR.PRODUCT        = ""
                 ORDHDR.PRODSTR        = 0
                 ORDHDR.OrdHdr_Status  = "P"
                 ORDHDR.OrdHdr_SDATE   = ld_today
                 ORDHDR.ReferCode      = ""
                 ORDHDR.SerialNo       = 0
                 ORDHDR.acc_CurCode    = "".
          assign Li_detseq = 0.
       END.
       assign Li_detseq = Li_detseq + 1.
       CREATE ORDDET.
       ASSIGN ORDDET.Fiscal_Year       = ORDHDR.Fiscal_Year
              ORDDET.Station_No        = ORDHDR.Station_No
              ORDDET.Order_No          = ORDHDR.Order_No
              ORDDET.Order_Seq         = Li_detseq
              ORDDET.Orddet_type       = "P"
              ORDDET.FundCode          = T-ORDTRN.FundCode
              ORDDET.OrdDet_SDate      = ld_today
              ORDDET.Acc_CurCode       = T-ORDTRN.Acc_CurCode
              ORDDET.ORDORG_UNIT       = 0
              ORDDET.ORDORG_Amount     = 0
              ORDDET.OrdDet_Unit       = 0
              ORDDET.OrdDet_Amount     = 0
              ORDDET.ORG_CurCode       = T-ORDTRN.Acc_CurCode
              ORDDET.OrdDet_FeesAdj    = 0
              ORDDET.Order_Libelle     = "Management Fees"
              ORDDET.ORDDET_Perc       = 100
              ORDDET.MinTrnDate        = PD_DATE
              ORDDET.OrdDet_Status     = "P"
              ORDDET.ALT_Acc_Key       = "".
       ASSIGN li_trnSeq = 0.
    END.
    ASSIGN LD_FEES  =  LD_FEES   + T-ORDTRN.OrdTrn_Unit 
           LD_RFEES  = LD_RFEES  + (IF T-ORDTRN.APPLY_RI = YES THEN T-ORDTRN.Ordtrn_Fees ELSE 0)
           LD_FFEES  = LD_FFEES  + (IF T-ORDTRN.APPLY_RI = NO  THEN T-ORDTRN.Ordtrn_Fees ELSE 0)
           LD_FEESv  = LD_FEESv  + T-ORDTRN.feeValue 
           LD_RFEESv = LD_RFEESv + (IF T-ORDTRN.APPLY_RI = YES THEN T-ORDTRN.riValue     ELSE 0)
           LD_FFEESv = LD_FFEESv + (IF T-ORDTRN.APPLY_RI = NO  THEN T-ORDTRN.riValue     ELSE 0)

           LD_com  = LD_com  + (T-ORDTRN.OrdTrn_Unit * T-ORDTRN.OrdTrn_ComRate)
           ORDDET.ORDORG_UNIT       = LD_FEES  + LD_RFEES  + LD_FFEES
           ORDDET.OrdDet_Unit       = LD_FEES  + LD_RFEES  + LD_FFEES
           ORDDET.ORDORG_Amount     = LD_FEESv + LD_RFEESv + LD_FFEESv
           ORDDET.OrdDet_Amount     = LD_FEESv + LD_RFEESv + LD_FFEESv.
    IF li_trnSeq = 0 THEN do:
       FIND LAST ORDTRN WHERE ORDTRN.Ordtrn_Fiscal  = GC_FISCAL AND
                              ORDTRN.Ordtrn_STATION = GC_Station NO-LOCK NO-ERROR.
       assign li_trnSeq = (IF AVAILABLE ORDTRN then ORDTRN.OrdTrn_No  else 0 ) + 1
              li_trnsSeq = 0.

    END.   
    create ORDTRN.
    assign li_trnsSeq            = li_trnsSeq + 1 
           ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
           ORDTRN.Ordtrn_STATION = GC_Station
           ORDTRN.OrdTrn_No      = li_trnSeq
           ORDTRN.OrdTrn_Seq     = li_trnsSeq
           ORDTRN.Acc_Key        = T-ORDTRN.Acc_Key
           ORDTRN.PIN            = T-ORDTRN.PIN
           ORDTRN.FUNDCODE       = T-ORDTRN.FundCode
           ORDTRN.VALUE_DATE     = PD_DATE
           ORDTRN.Acc_Curcode    = T-ORDTRN.Acc_CurCode
           ORDTRN.OrdTrn_Rate     = T-ORDTRN.ORDTRN_RATE
           ORDTRN.ORDTRN_UNIT    = - (T-ORDTRN.OrdTrn_Unit + T-ORDTRN.Ordtrn_Fees)
           ORDTRN.ORDTRN_VALUE   = - (T-ORDTRN.feeValue    + T-ORDTRN.riValue)
           ORDTRN.OrdTrn_BR_Value = ROUND(ORDTRN.ORDTRN_UNIT * ORDTRN.OrdTrn_Rate,6)
           ORDTRN.ORDTRN_FEES    = 0
           ORDTRN.ORDTRN_ComRate = 0
           ordtrn.ordtrn_status  = ""
           ordtrn.Ordtrn_type    = "2-1"
           ORDTRN.OP_DATE        = ld_today
           ORDTRN.OrdTrn_recseq  = next-value(ordtrn_seq)
           ORDTRN.FISCAL_YEAR    = ORDDET.FISCAL_YEAR
           ORDTRN.STATION_NO     = ORDDET.STATION_NO
           ORDTRN.ORDER_NO       = ORDDET.ORDER_NO
           ORDTRN.ORDER_SEQ      = ORDDET.ORDER_SEQ.
    run insur\funds\setfundbal.p (buffer ordtrn).

    create T-ORDMFEE.
    assign T-ORDMFEE.MgtDate     = PD_DATE
           T-ORDMFEE.ORD_Fiscal  = ORDTRN.Ordtrn_Fiscal
           T-ORDMFEE.ORD_STATION = ORDTRN.Ordtrn_STATION
           T-ORDMFEE.Ord_No      = ORDTRN.OrdTrn_No
           T-ORDMFEE.Ord_Seq     = ORDTRN.OrdTrn_Seq
           T-ORDMFEE.PIN         = t-ordtrn.SerialNo
           T-ORDMFEE.FUNDCODE    = ORDTRN.FundCode
           T-ORDMFEE.Agt_Code    = T-ORDTRN.POLAGT
           T-ORDMFEE.IntrodAgt   = T-ORDTRN.POLINTRO
           T-ORDMFEE.Mgt_Unit    = T-ORDTRN.OrdTrn_Unit
           T-ORDMFEE.Mgt_ComRate = T-ORDTRN.OrdTrn_ComRate
           T-ORDMFEE.Ri_Unit     = T-ORDTRN.Ordtrn_Fees
           T-ORDMFEE.MVALUE      = T-ORDTRN.MValue
           T-ORDMFEE.CVALUE      = T-ORDTRN.CValue.

    IF LAST-OF(T-ORDTRN.FundCode) THEN DO:
       assign ld_com = (IF LD_FEES = 0 THEN 0 ELSE truncate(ld_com / ld_fees,2)).
       IF LD_FEES <> 0 THEN DO:
          create ORDTRN.
          assign li_trnsSeq            = li_trnsSeq + 1 
                 ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
                 ORDTRN.Ordtrn_STATION = GC_Station
                 ORDTRN.OrdTrn_No      = li_trnSeq
                 ORDTRN.OrdTrn_Seq     = li_trnsSeq
                 ORDTRN.Acc_Key        = "#FA_MGT#"
                 ORDTRN.PIN            = t-ordtrn.SerialNo
                 ORDTRN.FUNDCODE       = T-ORDTRN.FundCode
                 ORDTRN.VALUE_DATE     = PD_DATE
                 ORDTRN.Acc_Curcode    = T-ORDTRN.Acc_CurCode
                 ORDTRN.OrdTrn_Rate     = T-ORDTRN.ORDTRN_RATE
                 ORDTRN.ORDTRN_UNIT    = LD_FEES
                 ORDTRN.ORDTRN_VALUE   = LD_FEESv
                 ORDTRN.OrdTrn_BR_Value = ROUND(ORDTRN.ORDTRN_UNIT * ORDTRN.OrdTrn_Rate,6)
                 ORDTRN.ORDTRN_FEES    = 0
                 ORDTRN.ORDTRN_ComRate = 0
                 ordtrn.Ordtrn_type    = "2-2"
                 ORDTRN.OP_DATE        = ld_today
                 ORDTRN.OrdTrn_recseq  = next-value(ordtrn_seq)
                 ORDTRN.FISCAL_YEAR    = ORDDET.FISCAL_YEAR
                 ORDTRN.STATION_NO     = ORDDET.STATION_NO
                 ORDTRN.ORDER_NO       = ORDDET.ORDER_NO
                 ORDTRN.ORDER_SEQ      = ORDDET.ORDER_SEQ.
          run insur\funds\setfundbal.p (buffer ordtrn).
       END.
       IF LD_RFEES <> 0 THEN DO:
          create ORDTRN.
          assign li_trnsSeq            = li_trnsSeq + 1 
                 ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
                 ORDTRN.Ordtrn_STATION = GC_Station
                 ORDTRN.OrdTrn_No      = li_trnSeq
                 ORDTRN.OrdTrn_Seq     = li_trnsSeq
                 ORDTRN.Acc_Key        = "#FA_RI#"
                 ORDTRN.PIN            = t-ordtrn.SerialNo
                 ORDTRN.FUNDCODE       = T-ORDTRN.FundCode
                 ORDTRN.VALUE_DATE     = PD_DATE
                 ORDTRN.Acc_Curcode    = T-ORDTRN.Acc_CurCode
                 ORDTRN.OrdTrn_Rate    = T-ORDTRN.ORDTRN_RATE
                 ORDTRN.ORDTRN_UNIT    = LD_RFEES
                 ORDTRN.ORDTRN_VALUE   = LD_RFEESv
                 ORDTRN.OrdTrn_BR_Value = ROUND(ORDTRN.ORDTRN_UNIT * ORDTRN.OrdTrn_Rate,6)
                 ORDTRN.ORDTRN_FEES    = 0
                 ORDTRN.ORDTRN_ComRate = 0
                 ordtrn.Ordtrn_type    = "2-2"
                 ORDTRN.OP_DATE        = ld_today
                 ORDTRN.OrdTrn_recseq  = next-value(ordtrn_seq)
                 ORDTRN.FISCAL_YEAR    = ORDDET.FISCAL_YEAR
                 ORDTRN.STATION_NO     = ORDDET.STATION_NO
                 ORDTRN.ORDER_NO       = ORDDET.ORDER_NO
                 ORDTRN.ORDER_SEQ      = ORDDET.ORDER_SEQ.
           run insur\funds\setfundbal.p (buffer ordtrn).
        END.
        IF LD_FFEES <> 0 THEN DO:
           create ORDTRN.
           assign li_trnsSeq            = li_trnsSeq + 1 
                  ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
                  ORDTRN.Ordtrn_STATION = GC_Station
                  ORDTRN.OrdTrn_No      = li_trnSeq
                  ORDTRN.OrdTrn_Seq     = li_trnsSeq
                  ORDTRN.Acc_Key        = "#FA_MFE#"
                  ORDTRN.PIN            = t-ordtrn.SerialNo
                  ORDTRN.FUNDCODE       = T-ORDTRN.FundCode
                  ORDTRN.VALUE_DATE     = PD_DATE
                  ORDTRN.Acc_Curcode    = T-ORDTRN.Acc_CurCode
                  ORDTRN.OrdTrn_Rate    = T-ORDTRN.ORDTRN_RATE
                  ORDTRN.ORDTRN_UNIT    = LD_FFEES
                  ORDTRN.ORDTRN_VALUE   = LD_FFEESv
                  ORDTRN.OrdTrn_BR_Value = ROUND(ORDTRN.ORDTRN_UNIT * ORDTRN.OrdTrn_Rate,6)
                  ORDTRN.ORDTRN_FEES    = 0
                  ORDTRN.ORDTRN_ComRate = 0
                  ordtrn.Ordtrn_type    = "2-2"
                  ORDTRN.OP_DATE        = ld_today
                  ORDTRN.OrdTrn_recseq  = next-value(ordtrn_seq)
                  ORDTRN.FISCAL_YEAR    = ORDDET.FISCAL_YEAR
                  ORDTRN.STATION_NO     = ORDDET.STATION_NO
                  ORDTRN.ORDER_NO       = ORDDET.ORDER_NO
                  ORDTRN.ORDER_SEQ      = ORDDET.ORDER_SEQ.
           run insur\funds\setfundbal.p (buffer ordtrn).
        END.
        FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = GC_Fiscal
                       AND FUNDBAL.PIN         = t-ordtrn.SerialNo
                       AND FUNDBAL.Acc_Key     = "#FA_MGT#"
                       AND FUNDBAL.FundCode    = T-ORDTRN.FundCode NO-LOCK NO-ERROR.
        IF AVAILABLE fundbal THEN DO:
           RUN insur\funds\GetFundAt.p (BUFFER FUNDBAL,PD_DATE,OUTPUT LD_Work, OUTPUT LD_Work,OUTPUT dBalUnits,
                                       OUTPUT LD_Work, OUTPUT LD_Work,OUTPUT dBalValue,OUTPUT dUnitsHeld).
           dBalUnits = dBalUnits - dUnitsHeld.
           IF dBalUnits > 0 THEN DO:
              run insur\funds\getfdrate.p (buffer funds, pd_date, output ld_brate,output ld_arate).
              dBalValue = round(dBalUnits * ld_brate ,CURRENCY.Nbr_Dec).
              IF dBalValue > 0 THEN DO:
                 Create Placeorder.
                 Assign Placeorder.PLORD_DATE         = PD_DATE
                        Placeorder.PLORD_ACCKEY       = "#FA_MGT#"
                        Placeorder.PLORD_ACCCUR       = T-ORDTRN.Acc_CurCode
                        Placeorder.PLORD_PIN          = t-ordtrn.SerialNo
                        Placeorder.PLORD_PRODUCT      = ""
                        Placeorder.PLORD_PRODSTR      = 0
                        Placeorder.PLORD_TRNSTYP      = "2"
                        Placeorder.PLORD_DETTRNSACT   = "S"
                        Placeorder.PLORD_LIBELE       = "Mgt Fees"
                        Placeorder.PLORD_OPDATE       = PD_DATE
                        Placeorder.PLORD_OPDATEFIX    = "N"
                        Placeorder.PLORD_AMOUNT       = 0
                        Placeorder.PLORD_AMTCUR       = T-ORDTRN.Acc_CurCode
                        Placeorder.PLORD_UNITS        = dBalUnits
                        Placeorder.PLORD_FUNDS        = T-ORDTRN.FundCode
                        Placeorder.PLORD_FUNDPCT      = "100|"
                        Placeorder.PLORD_ALT_ACCKEY   = ""
                        PLACEORDER.PLORD_FISCAL       = LC_FISCAL.
                 LC_FISCAL = "SAME".
                 RUN INSUR\FUNDS\SETFUNDHOLD.P("A",Placeorder.PLORD_PIN,Placeorder.PLORD_ACCKEY,T-ORDTRN.FundCode,
                                        T-ORDTRN.Acc_CurCode,PD_DATE,dBalUnits).

              END.
           END.
        END.
        FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = GC_Fiscal
                       AND FUNDBAL.PIN         = t-ordtrn.SerialNo
                       AND FUNDBAL.Acc_Key     = "#FA_RI#"
                       AND FUNDBAL.FundCode    = T-ORDTRN.FundCode NO-LOCK NO-ERROR.
        IF AVAILABLE fundbal THEN DO:
           RUN insur\funds\GetFundAt.p (BUFFER FUNDBAL,PD_DATE,OUTPUT LD_Work, OUTPUT LD_Work,OUTPUT dBalUnits,
                                       OUTPUT LD_Work, OUTPUT LD_Work,OUTPUT dBalValue,OUTPUT dUnitsHeld).
           dBalUnits = dBalUnits - dUnitsHeld.
           IF dBalUnits > 0 THEN DO:
              run insur\funds\getfdrate.p (buffer funds, pd_date, output ld_brate,output ld_arate).
              dBalValue = round(dBalUnits * ld_brate ,CURRENCY.Nbr_Dec).
              IF dBalValue > 0 THEN DO:
                 Create Placeorder.
                 Assign Placeorder.PLORD_DATE         = PD_DATE
                        Placeorder.PLORD_ACCKEY       = "#FA_RI#"
                        Placeorder.PLORD_ACCCUR       = T-ORDTRN.Acc_CurCode
                        Placeorder.PLORD_PIN          = t-ordtrn.SerialNo
                        Placeorder.PLORD_PRODUCT      = ""
                        Placeorder.PLORD_PRODSTR      = 0
                        Placeorder.PLORD_TRNSTYP      = "2"
                        Placeorder.PLORD_DETTRNSACT   = "S"
                        Placeorder.PLORD_LIBELE       = "Mgt Fees"
                        Placeorder.PLORD_OPDATE       = PD_DATE
                        Placeorder.PLORD_OPDATEFIX    = "N"
                        Placeorder.PLORD_AMOUNT       = 0
                        Placeorder.PLORD_AMTCUR       = T-ORDTRN.Acc_CurCode
                        Placeorder.PLORD_UNITS        = dBalUnits
                        Placeorder.PLORD_FUNDS        = T-ORDTRN.FundCode
                        Placeorder.PLORD_FUNDPCT      = "100|"
                        Placeorder.PLORD_ALT_ACCKEY   = ""
                        PLACEORDER.PLORD_FISCAL       = LC_RFISCAL.
                 LC_RFISCAL = "SAME".
                 RUN INSUR\FUNDS\SETFUNDHOLD.P("A",Placeorder.PLORD_PIN,Placeorder.PLORD_ACCKEY,T-ORDTRN.FundCode,
                                        T-ORDTRN.Acc_CurCode,PD_DATE,dBalUnits).
              END.
           END.
        END.
        FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = GC_Fiscal
                       AND FUNDBAL.PIN         = t-ordtrn.SerialNo
                       AND FUNDBAL.Acc_Key     = "#FA_MFE#"
                       AND FUNDBAL.FundCode    = T-ORDTRN.FundCode NO-LOCK NO-ERROR.
        IF AVAILABLE fundbal THEN DO:
           RUN insur\funds\GetFundAt.p (BUFFER FUNDBAL,PD_DATE,OUTPUT LD_Work, OUTPUT LD_Work,OUTPUT dBalUnits,
                                       OUTPUT LD_Work, OUTPUT LD_Work,OUTPUT dBalValue,OUTPUT dUnitsHeld).
           dBalUnits = dBalUnits - dUnitsHeld.
           IF dBalUnits > 0 THEN DO:
              run insur\funds\getfdrate.p (buffer funds, pd_date, output ld_brate,output ld_arate).
              dBalValue = round(dBalUnits * ld_brate ,CURRENCY.Nbr_Dec).
              IF dBalValue > 0 THEN DO:
                 Create Placeorder.
                 Assign Placeorder.PLORD_DATE         = PD_DATE
                        Placeorder.PLORD_ACCKEY       = "#FA_MFE#"
                        Placeorder.PLORD_ACCCUR       = T-ORDTRN.Acc_CurCode
                        Placeorder.PLORD_PIN          = t-ordtrn.SerialNo
                        Placeorder.PLORD_PRODUCT      = ""
                        Placeorder.PLORD_PRODSTR      = 0
                        Placeorder.PLORD_TRNSTYP      = "2"
                        Placeorder.PLORD_DETTRNSACT   = "S"
                        Placeorder.PLORD_LIBELE       = "Mgt Fees"
                        Placeorder.PLORD_OPDATE       = PD_DATE
                        Placeorder.PLORD_OPDATEFIX    = "N"
                        Placeorder.PLORD_AMOUNT       = 0
                        Placeorder.PLORD_AMTCUR       = T-ORDTRN.Acc_CurCode
                        Placeorder.PLORD_UNITS        = dBalUnits
                        Placeorder.PLORD_FUNDS        = T-ORDTRN.FundCode
                        Placeorder.PLORD_FUNDPCT      = "100|"
                        Placeorder.PLORD_ALT_ACCKEY   = ""
                        PLACEORDER.PLORD_FISCAL       = LC_FFISCAL.
                 LC_FFISCAL = "SAME".
                 RUN INSUR\FUNDS\SETFUNDHOLD.P("A",Placeorder.PLORD_PIN,Placeorder.PLORD_ACCKEY,T-ORDTRN.FundCode,
                                        T-ORDTRN.Acc_CurCode,PD_DATE,dBalUnits).
              END.
           END.
        END.
    END.
END.
ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "".
for each T-ORDMFEE:
    CREATE ORDMFEE.
    BUFFER-COPY T-ORDMFEE TO ORDMFEE.
end.

FIND FIRST Placeorder NO-LOCK NO-ERROR.
IF AVAILABLE Placeorder THEN DO:
    RUN Insur\Funds\Placeorder.p.
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE.
       UNDO, RETURN "ERROR".
    END.
    
    FOR EACH ORDMFEE WHERE ORDMFEE.Fee_FISCAL = "":
        find Placeorder where Placeorder.PLORD_ACCKEY = "#FA_MGT#"
                          and Placeorder.PLORD_PIN    = ORDMFEE.PIN
                          AND Placeorder.PLORD_FUNDS  = ORDMFEE.FUNDCODE NO-LOCK NO-ERROR.
        IF AVAILABLE Placeorder THEN
           ASSIGN ORDMFEE.Fee_FISCAL  = Placeorder.PLORD_FISCAL 
                  ORDMFEE.Fee_station = Placeorder.PLORD_STATION 
                  ORDMFEE.Fee_NO      = Placeorder.PLORD_ORDNO.
    END.
    FOR EACH ORDMFEE WHERE ORDMFEE.RI_FISCAL = "":
        find Placeorder where Placeorder.PLORD_ACCKEY = "#FA_RI#"
                          and Placeorder.PLORD_PIN    = ORDMFEE.PIN
                          AND Placeorder.PLORD_FUNDS  = ORDMFEE.FUNDCODE NO-LOCK NO-ERROR.
        IF AVAILABLE Placeorder THEN
           ASSIGN ORDMFEE.RI_FISCAL  = Placeorder.PLORD_FISCAL 
                  ORDMFEE.RI_station = Placeorder.PLORD_STATION 
                  ORDMFEE.RI_NO      = Placeorder.PLORD_ORDNO.
    END.
    FOR EACH ORDMFEE WHERE ORDMFEE.MF_FISCAL = "":
        find Placeorder where Placeorder.PLORD_ACCKEY = "#FA_MFE#"
                          and Placeorder.PLORD_PIN    = ORDMFEE.PIN
                          AND Placeorder.PLORD_FUNDS  = ORDMFEE.FUNDCODE NO-LOCK NO-ERROR.
        IF AVAILABLE Placeorder THEN
           ASSIGN ORDMFEE.MF_FISCAL  = Placeorder.PLORD_FISCAL 
                  ORDMFEE.MF_station = Placeorder.PLORD_STATION 
                  ORDMFEE.MF_NO      = Placeorder.PLORD_ORDNO.
    END.
END.
END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrepareFund MAIN-WIN 
PROCEDURE PrepareFund :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    for each T-PRODFUND:
        delete T-PRODFUND.
    end.
    F_DISPL:VISIBLE = YES.
    FOR EACH PRODUCT WHERE PRODUCT.ULProduct NO-LOCK,
        each PRODSTR WHERE PRODSTR.PRODUCT begins PRODUCT.PRODUCT NO-LOCK:
        ASSIGN LC_PROD   = PRODUCT.Product
               LC_PRDSTR = PRODSTR.PRODUCT
               LI_STRNO  = PRODSTR.Str_No.
        RUN LOADFUND.
    END.    
    ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "".
    F_DISPL:VISIBLE = NO.
    RUN OPEN_QUERY.
    Bn_Prepare:SENSITIVE = YES.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrepareProcess MAIN-WIN 
PROCEDURE PrepareProcess :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-ORDTRN:
    DELETE T-ORDTRN.
END.
assign LL_alert = no
       LI_SEQ = 1.
RUN lib\GetOrderTypes.p ("A", OUTPUT LC_AccKeyTyp).
IF LC_AccKeyTyp = "" THEN RETURN "".

FOR EACH PRODUCT WHERE PRODUCT.ULProduct NO-LOCK,
    EACH POLCOM  WHERE POLCOM.PRODUCT = PRODUCT.PRODUCT
                   AND POLCOM.REC_TYPE = "1" 
                   AND index("ILA",POLCOM.STATUS_CODE) > 0 NO-LOCK,
    EACH SMAALP  WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK,
    EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK:
    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, output Li_FltSeq).
    FIND ALPINS WHERE ALPINS.POL_SERNO = POLCOM.POL_SERNO
                  AND ALPINS.PIN       = POLCOM.INSPIN NO-LOCK NO-ERROR.
    ASSIGN LC_PROD   = POLCOM.Product
           LI_STRNO  = Li_FltSeq
           LI_SERNO  = POLCOM.POL_SERNO
           LI_POLNO  = POLCOM.Policy_No
           LI_ACCPIN = POLCOM.PIN
           LC_INTRO  = POLCOM.IntrodAgt
           LC_AGT    = POLCOM.Agt_Code
           LI_POLYR  = SMAALP.POL_YEAR
           LC_NAME   = {INCL\FULLNAME.I}
           LC_GENDER = PERSONS.GENDER
           LD_DOB    = ALPINS.InsDob
           LC_PAYFRQ = POLCOM.PAY_FRQ
           LD_INCP   = POLCOM.Inception
           LD_DSC    = 0.
    RUN lib\Get-Age.p (ALPINS.InsDob, POLCOM.Inception, SMAALP.AgeCompMthod,
                       OUTPUT LI_INSAge).

    IF SMAALP.PolDeroga <> "" THEN DO:
       RUN insur\prod\ALPGetStr.p (LC_PRDSTR + "/" + TRIM(STRING(LI_SERNO)) + "/" + SMAALP.PolDeroga, LI_STRNO, "DscMgtFeeStructure", "", OUTPUT LC_Work).
       ASSIGN ld_dsc = dec(LC_WORK).
    END.

    RUN insur\prod\ALPGetStr.p (LC_PRDSTR, LI_STRNO, "CvrPeriodPlancher", "", OUTPUT LC_Work).
    ASSIGN LI_GCYR = INT(LC_WORK).
    RUN insur\prod\ALPGetStr.p (LC_PRDSTR, LI_STRNO, "MaxAgePlancher", "", OUTPUT LC_Work).
    ASSIGN LI_GCAge = INT(LC_WORK).
    
    DO li_work = 1 TO NUM-ENTRIES(LC_AccKeyTyp):
       ASSIGN cAccountNo = TRIM(LC_PROD) + "/" + TRIM(STRING(LI_POLNO)) + "/" + ENTRY(li_work,LC_AccKeyTyp).
       RUN SetFunds.
    END.
END.


ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "".
LL_prepare = TRUE.
FIND FIRST T-ORDTRN NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-ORDTRN THEN DO:
   ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "There is no Management Fees Transaction for this Process"
          F_DISPL.
   message F_DISPL.
END.
RUN OPEN_QUERY.
{&OPEN-QUERY-TRN-BRW}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFunds MAIN-WIN 
PROCEDURE SetFunds :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 DEF VAR ld_fees_ri_val AS DEC NO-UNDO.

 DO TRANSACTION
    ON ERROR  UNDO, RETURN "ERROR"
    ON ENDKEY UNDO, RETURN "ERROR"
    ON STOP   UNDO, RETURN "ERROR"
    ON QUIT   UNDO, RETURN "ERROR":
   FOR EACH T-PRODFUND where t-PRODFUND.Product = LC_PRDSTR
                         AND t-PRODFUND.Str_No  = LI_STRNO :
      
       IF T-PRODFUND.FundCode = "" THEN NEXT.
       assign T-PRODFUND.BalUnits    = 0
              T-PRODFUND.BalValue    = 0
              T-PRODFUND.FeesUnits   = 0
              T-PRODFUND.FeesComPct  = 0
              T-PRODFUND.RIFeesUnits = 0
              .
       ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = STRING(LI_ACCPIN) + "-" + cAccountNo + "-" + T-PRODFUND.FundCode.

       FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = STRING(YEAR(PD_DATE),"9999") /*GC_Fiscal*/
                      AND FUNDBAL.PIN         = LI_ACCPIN
                      AND FUNDBAL.Acc_Key     = cAccountNo
                      AND FUNDBAL.FundCode    = T-PRODFUND.FundCode NO-LOCK NO-ERROR.
       IF AVAILABLE fundbal THEN DO:
          IF FUNDBAL.Fees_Date > PD_DATE THEN NEXT.
          RUN INSUR\FUNDS\GetCumul.p (BUFFER fundbal, PD_DATE, OUTPUT LD_CUMUL).
          RUN insur\funds\GetFundAt.p (BUFFER FUNDBAL,PD_DATE,OUTPUT LD_Work, OUTPUT LD_Work,OUTPUT dBalUnits,
                                       OUTPUT LD_Work, OUTPUT LD_Work,OUTPUT dBalValue,OUTPUT dUnitsHeld).
          IF dBalUnits > 0 THEN DO:
             ASSIGN T-PRODFUND.BalUnits = dBalUnits
                    T-PRODFUND.BalValue = dBalValue.
             LD_WORK = T-PRODFUND.BalUnits.
             run insur\ComputeDrgFees.p(LD_WORK, LD_DSC, T-PRODFUND.MgtFees,6, OUTPUT T-PRODFUND.FeesUnits, OUTPUT T-PRODFUND.FeesComPct).
             run insur\ComputeFees.p(LD_WORK, T-PRODFUND.PlancherFees,6, OUTPUT T-PRODFUND.RIFeesUnits).
             IF T-PRODFUND.FeesUnits <> 0 OR T-PRODFUND.RIFeesUnits <> 0 THEN DO:
                IF LL_NDAYS THEN ld_RATIO = (PD_DATE - FUNDBAL.Fees_Date + 1) / LI_yr_nod.
                            ELSE LD_RATIO = 1 / INDEX("YH Q       M",T-PRODFUND.MgtFeeFrq).
                            
                LD_FEES = ROUND(T-PRODFUND.FeesUnits  * ld_RATIO ,6).
                LD_RFEES = ROUND(T-PRODFUND.RIFeesUnits * ld_RATIO ,6).
                ld_brate = (IF FUNDBAL.FD_BookRate = 0 THEN T-PRODFUND.BRATE ELSE FUNDBAL.FD_BookRate).
                ld_fees_ri_val = round((ld_fees + ld_rfees) * ld_brate ,T-PRODFUND.Nbr_Dec).

                CREATE T-ORDTRN.
                ASSIGN T-ORDTRN.OrdTrn_Fiscal  = ""
                       T-ORDTRN.OrdTrn_Station = ""
                       T-ORDTRN.OrdTrn_No      = 1
                       T-ORDTRN.OrdTrn_Seq     = LI_SEQ
                       T-ORDTRN.PIN            = LI_ACCPIN
                       T-ORDTRN.Acc_Key        = cAccountNo
                       T-ORDTRN.polcur         = polcom.cur_code
                       T-ORDTRN.FundCode       = T-PRODFUND.FundCode
                       T-ORDTRN.Acc_CurCode    = T-PRODFUND.Cur_Code
                       T-ORDTRN.OP_DATE        = PD_DATE
                       T-ORDTRN.Value_date     = FUNDBAL.Fees_Date
                       T-ORDTRN.Ordtrn_RecSeq  = LI_SEQ
                       T-ORDTRN.OrdTrn_Amtoday = T-PRODFUND.BalUnits
                       T-ORDTRN.OrdTrn_Value   = T-PRODFUND.BalValue
                       T-ORDTRN.Ordtrn_br_value = T-PRODFUND.RIFeesUnits
                       T-ORDTRN.Ordtrn_Fees    = LD_RFEES
                       T-ORDTRN.OrdTrn_Unit    = LD_FEES
                       T-ORDTRN.OrdTrn_ComRate = T-PRODFUND.FeesComPct
                       T-ORDTRN.OrdTrn_Status  = "P"
                       T-ORDTRN.PRDFLEET       = T-PRODFUND.PRDFLEET + "-" + STRING(LI_STRNO,"9999") + "," + LC_PRDSTR + "," + STRING(LI_STRNO)
                       T-ORDTRN.POLAGT         = LC_AGT
                       T-ORDTRN.POLINTRO       = LC_INTRO
                       T-ORDTRN.APPLY_RI       = (LI_GCYR >= LI_POLYR AND LI_GCAGE >= LI_INSAge)
                       T-ORDTRN.ORDTRN_RATE    = ld_brate
                       T-ORDTRN.feeValue       = ld_fees_ri_val - round(LD_RFEES * ld_brate ,T-PRODFUND.Nbr_Dec)
                       T-ORDTRN.riValue        = round(LD_RFEES * ld_brate ,T-PRODFUND.Nbr_Dec)
                       /*T-ORDTRN.MValue         = T-ORDTRN.feeValue + T-ORDTRN.riValue*/
                       T-ORDTRN.MValue         = round(T-PRODFUND.BalUnits * T-PRODFUND.BRATE ,T-PRODFUND.Nbr_Dec)
                       T-ORDTRN.CVALUE         = LD_CUMUL
                       T-ORDTRN.compcurr       = T-PRODFUND.CompCurr
                       T-ORDTRN.PNAME          = LC_NAME  
                       T-ORDTRN.GENDER         = LC_GENDER
                       T-ORDTRN.DOB            = LD_DOB   
                       T-ORDTRN.PAYFRQ         = LC_PAYFRQ
                       T-ORDTRN.INCP           = LD_INCP  .


                IF T-PRODFUND.BalUnits - LD_FEES - LD_RFEES <= T-PRODFUND.MinBalUnits then do:
                   ASSIGN T-ORDTRN.ReferCode = " *"
                          LL_alert = yes.
                end.
                run insur\funds\GETBANKPIN.P (cAccountNo,LI_ACCPIN, output t-ordtrn.SerialNo).

                FIND T-SMRY WHERE T-SMRY.Src = t-ordtrn.SerialNo
                              AND T-SMRY.PRD = ENTRY(1,cAccountNo,"/")
                              AND T-SMRY.FND = T-PRODFUND.FundCode EXCLUSIVE NO-WAIT NO-ERROR.
                IF NOT AVAILABLE T-SMRY THEN DO:
                   CREATE T-SMRY.
                   ASSIGN T-SMRY.Src = t-ordtrn.SerialNo
                          T-SMRY.PRD = ENTRY(1,cAccountNo,"/")
                          T-SMRY.FND = T-PRODFUND.FundCode.
                END.
                ASSIGN T-SMRY.MGT = T-SMRY.MGT + LD_FEES
                       T-SMRY.RI  = T-SMRY.RI  + (IF T-ORDTRN.APPLY_RI THEN LD_RFEES ELSE 0)
                       T-SMRY.VAL = T-SMRY.VAL + (IF T-ORDTRN.APPLY_RI THEN round(LD_RFEES * T-PRODFUND.BRATE,T-PRODFUND.Nbr_Dec) ELSE 0)
                       T-SMRY.MRI = T-SMRY.MRI + (IF T-ORDTRN.APPLY_RI THEN 0 ELSE LD_RFEES)
                       .
                RELEASE T-SMRY.
             END.
          END. /* dBalUnits > 0 */
       END. /* AVAILABLE */
   END. /*FOR EACH*/
   
END. /*DO TRANSACTION */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateSema MAIN-WIN 
PROCEDURE UpdateSema :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
       FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                        AND SEMA-CODE.CODE     = "MGTFEES"
                      EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SEMA-CODE THEN DO:
          IF LOCKED SEMA-CODE THEN UNDO, RETRY.
          ELSE RETURN "ERROR".
       END.
       ASSIGN SEMA-CODE.ENG_FULL = STRING(MONTH(PD_DATE)) + "/" + STRING(YEAR(PD_DATE))
              SEMA-CODE.Frn_Short = "N,N".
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
  ASSIGN B_ADD:SENSITIVE    = NO
         B_EDIT:SENSITIVE   = NO
         B_DELETE:SENSITIVE = NO
         B_OPEN:SENSITIVE   = NO
         Bn_Process:sensitive = (ENTRY(1,Bn_Process:PRIVATE-DATA) = "1" AND LL_prepare)
         Bn_MgtPrint:sensitive = (ENTRY(1,Bn_MgtPrint:PRIVATE-DATA) = "1" AND LL_prepare)
         .
         /*Bn_FundStatement:SENSITIVE = ((GL_Develop OR (ENTRY(1,Bn_FundStatement:PRIVATE-DATA) = "1")) AND AVAILABLE fundbal).*/
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

