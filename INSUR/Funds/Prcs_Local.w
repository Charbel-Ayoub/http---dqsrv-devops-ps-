&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER FI_CUR FOR CURRENCY.
DEFINE TEMP-TABLE H-ORDTRN NO-UNDO LIKE ORDTRN
       field localpct as dec
       FIELD LOCALRQ  AS DEC
       FIELD SARYR    AS DEC
       FIELD SERNO AS INT
       FIELD DscSwitch AS DEC
       FIELD DscAsk    as dec.
DEFINE BUFFER POL_CUR FOR CURRENCY.
DEFINE TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN
       FIELD MinbalValue as dec
       FIELD FUNDTYPE AS CHAR.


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

&SCOPED-DEFINE MODULE           LocalFI
&SCOPED-DEFINE MAIN-TABLE       T-ordtrn
&SCOPED-DEFINE MAIN-KEY         T-ordtrn.ordtrn_Fiscal
&SCOPED-DEFINE MAIN-BY-1        BY T-ORDTRN.PIN BY T-ORDTRN.Acc_Key BY T-ORDTRN.FundCode

&SCOPED-DEFINE MAIN-LOG         T-ordtrn.ordtrn_Fiscal
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, ~
                                EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode  NO-LOCK, ~
                                EACH H-ORDTRN WHERE H-ORDTRN.PIN = T-ORDTRN.PIN AND ~
                                                    H-ORDTRN.Acc_Key = T-ORDTRN.Acc_Key NO-LOCK, ~
                                EACH FI_CUR OF ims.FUNDS NO-LOCK, ~
                                EACH POL_CUR WHERE POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode NO-LOCK, ~
                                EACH PERSONS OF T-ORDTRN

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          T-ordtrn.fundcode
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

&ELSE
   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.             
&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = "By ,1".

{insur\funds\PlaceOrder.i "NEW"}
DEF VAR PD_DATE AS DATE NO-UNDO.

DEF VAR cAccountNo  AS CHAR NO-UNDO.
DEF VAR cAccCur     AS CHAR NO-UNDO.
DEF VAR Lc_FRQ      AS CHAR NO-UNDO.
DEF VAR Lc_FeeStr   AS CHAR NO-UNDO.
DEF VAR Lc_RiStr    AS CHAR NO-UNDO.
DEF VAR dBalUnits   AS DEC  NO-UNDO.
DEF VAR dBalValue   AS DEC  NO-UNDO.
DEF VAR dUnitsHeld  AS DEC  NO-UNDO.
/*DEF VAR Ld_Dsc      AS dec  NO-UNDO.*/
DEF VAR ld_DscSwitchFees AS dec  NO-UNDO.
DEF VAR ld_DscAskFees    AS dec  NO-UNDO.
def var li_eom      as int  no-undo.
DEF VAR LC_FISCAL   AS CHAR NO-UNDO.
DEF VAR LC_RFISCAL   AS CHAR NO-UNDO.
DEF VAR LD_LstPcss  as date no-undo.
DEF VAR LI_SEQ      AS INT  NO-UNDO.
DEF VAR LD_FEES     AS DEC  NO-UNDO.
DEF VAR LD_com      AS DEC  NO-UNDO.
DEF VAR LD_RFEES    AS DEC  NO-UNDO.
DEF VAR LI_yr_nod   AS INT  NO-UNDO.
DEF BUFFER SEMA-CODE FOR CODES.
DEF BUFFER BT-ORDTRN FOR T-ORDTRN.

DEF VAR LC_PROD     AS CHAR NO-UNDO.
DEF VAR LC_PRDSTR   AS CHAR NO-UNDO.
DEF VAR Li_FltSeq   AS int  NO-UNDO.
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
DEF VAR LD_AccRatC1  AS DEC  NO-UNDO.
DEF VAR LD_AccRatC2  AS DEC  NO-UNDO.
DEF VAR LD_AccRatC3  AS DEC  NO-UNDO.
DEF VAR LD_AccRatC4  AS DEC  NO-UNDO.
DEF VAR LD_DeathSI   AS DEC  NO-UNDO.
DEF VAR LD_AccSI     AS DEC  NO-UNDO.
DEF VAR LI_PROF      AS INT  NO-UNDO.
DEF VAR LI_2PROF     AS INT  NO-UNDO.
DEF VAR Ld_dth       AS DEC  NO-UNDO.
DEF VAR Ld_ACC       AS DEC  NO-UNDO.
DEF VAR Ld_Currate   AS DEC  NO-UNDO.
DEF VAR Li_adec      AS INT  NO-UNDO.
DEF VAR ld_brate     AS DEC  NO-UNDO.
DEF VAR ld_arate     AS DEC  NO-UNDO.
DEF VAR ld_PCT       AS DEC  NO-UNDO.
DEF VAR LD_TOTAL     AS DEC INIT 0 NO-UNDO.
DEF VAR LD_LocalTot  AS DEC INIT 0 NO-UNDO.
DEF VAR LD_HeldTot   AS DEC INIT 0 NO-UNDO.
DEF VAR LD_dSAR AS DEC NO-UNDO.
DEF VAR LD_dYrSAR AS DEC NO-UNDO.
DEF VAR LD_aSAR AS DEC NO-UNDO.
DEF VAR LD_aYrSAR AS DEC NO-UNDO.

DEF VAR LD_SAR AS DEC NO-UNDO.
DEF VAR LD_YrSAR AS DEC NO-UNDO.
DEF VAR LD_MINBAL AS DEC NO-UNDO.

DEF VAR LC_AccKeyTyp AS CHAR NO-UNDO.

DEF TEMP-TABLE T-RATES NO-UNDO
    FIELD CUR_FR  AS CHAR
    FIELD CUR_TO  AS CHAR
    FIELD CUR_RAT AS DEC
    FIELD CUR_DEC AS INT
   INDEX T-RATES CUR_FR CUR_TO.

DEF TEMP-TABLE T-FDRATE NO-UNDO
    FIELD FD_CODE AS CHAR
    FIELD FD_BID  AS DEC
    FIELD FD_ASK  AS DEC
   INDEX T-FRRATE FD_CODE.
   
DEF TEMP-TABLE T-STR NO-UNDO
    FIELD PRODUCT   AS CHAR
    FIELD STR_NO    AS INT
    FIELD CUR_CODE  AS CHAR
    FIELD RateTbl   AS CHAR
    FIELD LoadingRate AS DEC
    FIELD MinDthSAR AS DEC
    FIELD FactorSAR AS INT
    FIELD MinLocalFunds AS INT
    FIELD AccdRateC1  AS DEC
    FIELD AccdRateC2  AS DEC
    FIELD AccdRateC3  AS DEC
    FIELD AccdRateC4  AS DEC
   INDEX T-STR PRODUCT STR_NO CUR_CODE.

{incl\dq-lookup.i}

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
&Scoped-define INTERNAL-TABLES T-ORDTRN FUNDS H-ORDTRN FI_CUR POL_CUR ~
PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-ORDTRN.PIN T-ORDTRN.Acc_Key ~
T-ORDTRN.FundCode FI_CUR.Cur_Short T-ORDTRN.OrdTrn_Unit ~
T-ORDTRN.OrdTrn_Amtoday T-ORDTRN.OrdTrn_ComRate T-ORDTRN.OrdTrn_Value 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode NO-LOCK, ~
      EACH H-ORDTRN WHERE H-ORDTRN.PIN = T-ORDTRN.PIN AND ~
H-ORDTRN.Acc_Key = T-ORDTRN.Acc_Key NO-LOCK, ~
      EACH FI_CUR OF FUNDS NO-LOCK, ~
      EACH POL_CUR WHERE POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode NO-LOCK, ~
      EACH PERSONS OF T-ORDTRN NO-LOCK ~
    BY T-ORDTRN.PIN ~
       BY T-ORDTRN.Acc_Key ~
        BY T-ORDTRN.FundCode
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode NO-LOCK, ~
      EACH H-ORDTRN WHERE H-ORDTRN.PIN = T-ORDTRN.PIN AND ~
H-ORDTRN.Acc_Key = T-ORDTRN.Acc_Key NO-LOCK, ~
      EACH FI_CUR OF FUNDS NO-LOCK, ~
      EACH POL_CUR WHERE POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode NO-LOCK, ~
      EACH PERSONS OF T-ORDTRN NO-LOCK ~
    BY T-ORDTRN.PIN ~
       BY T-ORDTRN.Acc_Key ~
        BY T-ORDTRN.FundCode.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-ORDTRN FUNDS H-ORDTRN FI_CUR ~
POL_CUR PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW FUNDS
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW H-ORDTRN
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW FI_CUR
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW POL_CUR
&Scoped-define SIXTH-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define FIELDS-IN-QUERY-MAIN-UPDATE-FRAME T-ORDTRN.FundCode 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-UPDATE-FRAME T-ORDTRN.FundCode 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-UPDATE-FRAME T-ORDTRN
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-UPDATE-FRAME T-ORDTRN
&Scoped-define QUERY-STRING-MAIN-UPDATE-FRAME FOR EACH T-ORDTRN SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-UPDATE-FRAME OPEN QUERY MAIN-UPDATE-FRAME FOR EACH T-ORDTRN SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-UPDATE-FRAME T-ORDTRN
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-UPDATE-FRAME T-ORDTRN


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done Bn_Prepare Bn_MgtPrint Bn_Process MAIN-BRW ~
Bn_FundBalance Bn_FundStatement 
&Scoped-Define DISPLAYED-FIELDS T-ORDTRN.OrdTrn_BR_Value FUNDS.FundDesc ~
H-ORDTRN.OrdTrn_BR_Value 
&Scoped-define DISPLAYED-TABLES T-ORDTRN FUNDS H-ORDTRN
&Scoped-define FIRST-DISPLAYED-TABLE T-ORDTRN
&Scoped-define SECOND-DISPLAYED-TABLE FUNDS
&Scoped-define THIRD-DISPLAYED-TABLE H-ORDTRN
&Scoped-Define DISPLAYED-OBJECTS F_DATE F_DISPL F_name F_PCUR 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_name F_PCUR T-ORDTRN.OrdTrn_BR_Value FUNDS.FundDesc ~
H-ORDTRN.OrdTrn_BR_Value 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_FundBalance 
     LABEL "Account Balance..." 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_FundStatement 
     LABEL "Account Statement..." 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_MgtPrint 
     LABEL "Print ..." 
     SIZE 15.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Prepare 
     LABEL "Prepare..." 
     SIZE 15.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Process 
     LABEL "Process..." 
     SIZE 15.2 BY 1.14
     FONT 4.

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

DEFINE VARIABLE F_DATE AS DATE FORMAT "99/99/9999":U 
     LABEL "Process Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.6 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_DISPL AS CHARACTER FORMAT "X(60)":U 
     VIEW-AS FILL-IN 
     SIZE 57.4 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_name AS CHARACTER FORMAT "X(50)":U 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 48.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_PCUR AS CHARACTER FORMAT "X(4)" 
      VIEW-AS TEXT 
     SIZE 8 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 2.8 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.6 BY 2.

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
      T-ORDTRN, 
      FUNDS, 
      H-ORDTRN, 
      FI_CUR, 
      POL_CUR, 
      PERSONS SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      T-ORDTRN SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-ORDTRN.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U
      T-ORDTRN.Acc_Key FORMAT "X(18)":U WIDTH 16.4
      T-ORDTRN.FundCode COLUMN-LABEL "F/I" FORMAT "X(14)":U WIDTH 11.2
      FI_CUR.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(7)":U
      T-ORDTRN.OrdTrn_Unit COLUMN-LABEL "Units" FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 17.4 COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2 LABEL-BGCOLOR 15
      T-ORDTRN.OrdTrn_Amtoday COLUMN-LABEL "Value" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2 LABEL-BGCOLOR 15
      T-ORDTRN.OrdTrn_ComRate COLUMN-LABEL "Ratio" FORMAT ">>9.99 %":U
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL "Operation Ratio" FORMAT "->>9.99 %":U
            WIDTH 16.6 COLUMN-FGCOLOR 4 COLUMN-FONT 8 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 116.6 BY 11.62
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     T-ORDTRN.FundCode AT ROW 2 COL 39 COLON-ALIGNED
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
     B_Open AT ROW 1.62 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 95.2 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 100.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 106.4 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 112 HELP
          "Exit this Process"
     F_DATE AT ROW 1.76 COL 58.6 COLON-ALIGNED
     Bn_Prepare AT ROW 3.38 COL 2.4 HELP
          "Prepare Managment Process"
     Bn_MgtPrint AT ROW 3.38 COL 21.8 HELP
          "Print Risk Premium Reports"
     Bn_Process AT ROW 3.38 COL 41.2 HELP
          "Process Managment Fees"
     F_DISPL AT ROW 3.48 COL 56.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 4.71 COL 2.4
     Bn_FundBalance AT ROW 16.52 COL 96.4 HELP
          "Fund Balance"
     Bn_FundStatement AT ROW 17.81 COL 96.4 HELP
          "Fund Statement of Account"
     ORDER-FILL AT ROW 1.76 COL 77.2 COLON-ALIGNED NO-LABEL
     F_name AT ROW 16.52 COL 4.8 COLON-ALIGNED
     F_PCUR AT ROW 16.52 COL 59 COLON-ALIGNED NO-LABEL
     T-ORDTRN.OrdTrn_BR_Value AT ROW 16.52 COL 67.6 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.FundDesc AT ROW 17.19 COL 4.8 COLON-ALIGNED
          LABEL "F/I"
           VIEW-AS TEXT 
          SIZE 48.6 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     H-ORDTRN.OrdTrn_BR_Value AT ROW 17.19 COL 67.6 COLON-ALIGNED
          LABEL "Totals"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 15 FGCOLOR 1 
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.4 BY 18.91
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: FI_CUR B "?" ? ims CURRENCY
      TABLE: H-ORDTRN T "?" NO-UNDO ims ORDTRN
      ADDITIONAL-FIELDS:
          field localpct as dec
          FIELD LOCALRQ  AS DEC
          FIELD SARYR    AS DEC
          FIELD SERNO AS INT
          FIELD DscSwitch AS DEC
          FIELD DscAsk    as dec
      END-FIELDS.
      TABLE: POL_CUR B "?" ? ims CURRENCY
      TABLE: T-ORDTRN T "?" NO-UNDO ims ORDTRN
      ADDITIONAL-FIELDS:
          FIELD MinbalValue as dec
          FIELD FUNDTYPE AS CHAR
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Min Local F/I Processing"
         COLUMN             = 10
         ROW                = 3.57
         HEIGHT             = 19.05
         WIDTH              = 120.4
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
/* BROWSE-TAB MAIN-BRW F_DISPL MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       Bn_Process:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR FILL-IN FUNDS.FundDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN F_DATE IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_DISPL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_name IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_PCUR IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN H-ORDTRN.OrdTrn_BR_Value IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN T-ORDTRN.OrdTrn_BR_Value IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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
     _TblList          = "Temp-Tables.T-ORDTRN,ims.FUNDS WHERE Temp-Tables.T-ORDTRN ...,Temp-Tables.H-ORDTRN WHERE Temp-Tables.T-ORDTRN ...,ims.FI_CUR OF ims.FUNDS,ims.POL_CUR WHERE Temp-Tables.H-ORDTRN ...,ims.PERSONS OF Temp-Tables.T-ORDTRN"
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.T-ORDTRN.PIN|yes,Temp-Tables.T-ORDTRN.Acc_Key|yes,Temp-Tables.T-ORDTRN.FundCode|yes"
     _JoinCode[2]      = "FUNDS.FundCode = T-ORDTRN.FundCode"
     _JoinCode[3]      = "H-ORDTRN.PIN = T-ORDTRN.PIN AND
H-ORDTRN.Acc_Key = T-ORDTRN.Acc_Key"
     _JoinCode[5]      = "POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode"
     _FldNameList[1]   > Temp-Tables.T-ORDTRN.PIN
"T-ORDTRN.PIN" "PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ORDTRN.Acc_Key
"T-ORDTRN.Acc_Key" ? "X(18)" "character" ? ? ? ? ? ? no ? no no "16.4" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-ORDTRN.FundCode
"T-ORDTRN.FundCode" "F/I" "X(14)" "character" ? ? ? ? ? ? no ? no no "11.2" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"FI_CUR.Cur_Short" "C/Y" "X(7)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-ORDTRN.OrdTrn_Unit
"T-ORDTRN.OrdTrn_Unit" "Units" "->>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 2 ? 15 2 ? no ? no no "17.4" yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-ORDTRN.OrdTrn_Amtoday
"T-ORDTRN.OrdTrn_Amtoday" "Value" ">>>,>>>,>>>,>>9.99<" "decimal" ? 2 ? 15 2 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-ORDTRN.OrdTrn_ComRate
"T-ORDTRN.OrdTrn_ComRate" "Ratio" ">>9.99 %" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" "Operation Ratio" "->>9.99 %" "decimal" ? 4 8 15 4 ? no ? no no "16.6" yes no no "U" "" ""
     _Query            is NOT OPENED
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
     _TblList          = "Temp-Tables.T-ORDTRN"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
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
   RUN MgtPrint.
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
   ASSIGN Bn_Process:sensitive = NO
          LL_prepare = FALSE. 
   RUN PrepareProcess.
   
   APPLY "ENTRY" TO MAIN-BRW.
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
    LL_Work = no.
    MESSAGE "Sure you want to Generate the 'Forced Switching' Process...?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    
    RUN PLACE_FEES.
    IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
    
    run UpdateSema.
    MESSAGE "Process Normaly Terminated".
    apply "choose" to Btn_Done.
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
ON ROW-DISPLAY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    IF T-ORDTRN.ORDTRN_VALUE = 0 THEN
       ASSIGN T-ORDTRN.ORDTRN_VALUE:FGCOLOR IN BROWSE MAIN-BRW = 15.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   {&OPEN-QUERY-CVR-BRW}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{INSUR\FUNDS\Prcs_Local.msc}        /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY F_DATE F_DISPL F_name F_PCUR 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FUNDS THEN 
    DISPLAY FUNDS.FundDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE H-ORDTRN THEN 
    DISPLAY H-ORDTRN.OrdTrn_BR_Value 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE T-ORDTRN THEN 
    DISPLAY T-ORDTRN.OrdTrn_BR_Value 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         Bn_Prepare Bn_MgtPrint Bn_Process MAIN-BRW Bn_FundBalance 
         Bn_FundStatement 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE T-ORDTRN THEN 
    DISPLAY T-ORDTRN.FundCode 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE T-ORDTRN.FundCode B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET-STR MAIN-WIN 
PROCEDURE GET-STR :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF INPUT PARAMETER PC_PRD AS CHAR NO-UNDO.
    DEF INPUT PARAMETER PI_STR AS INT  NO-UNDO.
    DEF INPUT PARAMETER PC_CUR AS CHAR NO-UNDO.
    
    FIND T-STR WHERE T-STR.PRODUCT  = PC_PRD
                 AND T-STR.STR_NO   = PI_STR
                 AND T-STR.CUR_CODE = PC_CUR NO-LOCK NO-ERROR.
    IF AVAILABLE T-STR THEN DO:
       ASSIGN LI_MinLF   = T-STR.MinLocalFunds.
       RETURN "".
    END.
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "MinPctLocalFunds",  PC_CUR, OUTPUT LC_Work).
    LI_MinLF  = int(LC_WORK).
    
    DO TRANSACTION:
       CREATE T-STR.
       ASSIGN T-STR.PRODUCT         = PC_PRD
              T-STR.STR_NO          = PI_STR
              T-STR.CUR_CODE        = PC_CUR
              T-STR.MinLocalFunds   = LI_MinLF
              .
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GETCURRATE MAIN-WIN 
PROCEDURE GETCURRATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF input  PARAMETER Lc_cur1 AS char NO-UNDO.
    DEF input  PARAMETER Lc_cur2 AS char NO-UNDO.
    DEF input  PARAMETER Ld_date AS date NO-UNDO.
    DEF output PARAMETER Ld_rate AS dec  NO-UNDO.
    DEF output PARAMETER LI_dec  AS INT  NO-UNDO.

    Find T-RATES where T-RATES.Cur_Fr = Lc_cur1
                   AND T-RATES.Cur_to = Lc_cur2 no-lock no-error.
    IF AVAILABLE T-RATES THEN DO:
       ASSIGN Ld_rate = T-RATES.CUR_RAT
              LI_dec  = T-RATES.CUR_DEC.
       RETURN "".
    END.

    run lib\Getcycvrat.p(lc_cur1,lc_cur2,ld_date, output ld_rate, output li_dec).    
    
    DO TRANSACTION:
       CREATE T-RATES.
       ASSIGN T-RATES.Cur_Fr  = Lc_cur1
              T-RATES.Cur_to  = Lc_cur2
              T-RATES.CUR_RAT = Ld_rate
              T-RATES.CUR_DEC = LI_dec.
       RELEASE T-RATES.
    END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GETFUNDRATE MAIN-WIN 
PROCEDURE GETFUNDRATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF         PARAMETER BUFFER FUNDS  FOR FUNDS.
    DEF INPUT   PARAMETER P_DATE        AS DATE NO-UNDO.
    DEF OUTPUT  PARAMETER P_BID         AS DEC  NO-UNDO.
    DEF OUTPUT  PARAMETER P_ASK         AS DEC  NO-UNDO.
    
    Find T-FDRATE where T-FDRATE.FD_CODE = FUNDS.FUNDCODE no-lock no-error.
    IF AVAILABLE T-FDRATE THEN DO:
       ASSIGN P_BID = T-FDRATE.FD_BID
              P_ASK = T-FDRATE.FD_ASK.
       RETURN "".
    END.
    run insur\funds\getfdrate.p(buffer funds, p_date, output P_BID,output P_ASK).
    DO TRANSACTION:
       CREATE T-FDRATE.
       ASSIGN T-FDRATE.FD_CODE   = FUNDS.FUNDCODE
              T-FDRATE.FD_BID    = P_BID
              T-FDRATE.FD_ASK    = P_ASK.
       RELEASE T-FDRATE.
    END.
    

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
                        AND SEMA-CODE.CODE     = "LOCAL-FI"
                      EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SEMA-CODE THEN DO:
          IF LOCKED SEMA-CODE THEN RETURN "Another Station is Doing this Process".
          ELSE RETURN "Semaphore Record Not Created".
       END.
    END.
    FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "LOCAL-FI"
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

def var lc_rep      as char     no-undo.
DEF VAR LI_PIN      AS INT      NO-UNDO.
DEF VAR LC_ACC      AS CHAR     NO-UNDO.
DEF VAR LC_FUND     AS CHAR     NO-UNDO.
DEF VAR LC_CUR      AS CHAR     NO-UNDO.
DEF VAR LC_UNIT     AS CHAR     NO-UNDO.
DEF VAR LC_VALUE    AS CHAR     NO-UNDO.
DEF VAR LC_OPVAL    AS CHAR     NO-UNDO.
DEF VAR LC_AVPER    AS CHAR     NO-UNDO.
DEF VAR LC_REQPER   AS CHAR     NO-UNDO.
DEF VAR LC_HDR      AS CHAR     NO-UNDO.
DEF VAR LC_Report   AS CHAR     NO-UNDO.
DEF VAR LC_Filter   AS CHAR     NO-UNDO.
DEF VAR LC_DocType  AS CHAR     NO-UNDO.
DEF VAR LC_PROGRAM  AS CHAR     NO-UNDO.
DEF VAR lc_work     AS CHAR     NO-UNDO.
DEF VAR LC_VAL      AS CHAR     NO-UNDO.
DEF VAR DESC_PIN    AS CHAR     NO-UNDO.
DEF VAR LC_TITLE    AS CHAR     NO-UNDO.

FOR EACH DOCDET   WHERE DOCDET.DocType     = "localfi-" + GC_STATION:
   DELETE DOCDET.
END.
DO WITH FRAME MAIN-FRAME:
   ASSIGN lc_rep = "0"
          LC_TITLE = "Local Fund Percentage Alert".
   ASSIGN LC_VAL    = (IF LC_REP = "2" THEN "RP" ELSE "LF")
          LC_HDR    = (IF LC_REP = "2" THEN "Risk Premium Alert" ELSE "Local Fund Percentage Alert").
    FOR EACH H-ORDTRN WHERE INDEX(H-ORDTRN.ReferCode,LC_VAL) > 0 NO-LOCK,
        EACH POL_CUR WHERE POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode NO-LOCK,
        EACH PERSONS OF H-ORDTRN NO-LOCK:
 
        ASSIGN LI_PIN    = H-ORDTRN.PIN 
               LC_ACC    = H-ORDTRN.Acc_Key
               LC_CUR    = POL_CUR.Cur_Short
               DESC_PIN  = {incl\fullname.i}.                       
        assign LC_AVPER  = (IF LC_REP = "0" THEN STRING(H-ORDTRN.localpct,">>9.99 %") ELSE STRING(H-ORDTRN.SARYR,">>>,>>>,>>>,>>9.99<"))
               LC_REQPER = (IF LC_REP = "0" THEN STRING(H-ORDTRN.LOCALRQ,">>9.99 %") ELSE STRING(H-ORDTRN.OrdTrn_BR_VALUE,">>>,>>>,>>>,>>9.99<")).
        CREATE DOCDET.
        ASSIGN DOCDET.DocType     = "localfi-" + GC_STATION
               DOCDET.Det_Seq     = LI_PIN 
               /*DOCDET.Det_Section = */
               DOCDET.Det_Fld1    = LC_ACC
               DOCDET.Det_Fld2    = LC_AVPER
               DOCDET.Det_Fld3    = LC_REQPER
               DOCDET.Det_Fld4    = ""
               DOCDET.Det_Fld5    = LC_HDR
               DOCDET.Det_Fld6    = LC_CUR
               DOCDET.Det_Fld7    = DESC_PIN
               DOCDET.Det_Fld8    = "".
    END.

   find first DOCDET where DOCDET.DocType     = "localfi-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "ERROR".
    end.

      ASSIGN LC_DocType = "localfi-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = (IF INDEX("23",LC_REP) = 0 THEN "SAR-PRC" ELSE "ALT-PRC")
             lc_work    = "insur\reports\Reports.prl"
             LC_Program = LC_WORK   /*GetProgram(LC_Work, GL_Develop)*/ .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             LC_TITLE,
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */

END.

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
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_LstFd    AS CHAR NO-UNDO.
DEF VAR LC_LstFdp   AS CHAR NO-UNDO.  
DEF VAR LC_FS       AS CHAR NO-UNDO.  
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":

    FOR EACH H-ORDTRN NO-LOCK:
        ASSIGN LC_LstFd   = ""
               LC_LstFdp  = "".
        FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN = H-ORDTRN.PIN
                            AND T-ORDTRN.Acc_Key = H-ORDTRN.Acc_Key
                            AND T-ORDTRN.OrdTrn_Value > 0 NO-LOCK:
           ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = STRING(T-ORDTRN.PIN) + "-" + T-ORDTRN.Acc_Key + "-" + T-ORDTRN.FundCode.
           ASSIGN LC_LstFd   = LC_LstFd  + "|" + T-ORDTRN.FundCode
                  LC_LstFdp  = LC_LstFdp + "|" + STRING(T-ORDTRN.OrdTrn_Value,"999.99").
        END.                
        ASSIGN LC_LstFd    = SUBSTR(LC_LstFd,2)
               LC_LstFdp   = SUBSTR(LC_LstFdp,2).
        LC_FS = "".           
        FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN          = H-ORDTRN.PIN
                            AND T-ORDTRN.Acc_Key      = H-ORDTRN.Acc_Key
                            AND T-ORDTRN.OrdTrn_Value < 0 NO-LOCK:
            ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = STRING(T-ORDTRN.PIN) + "-" + T-ORDTRN.Acc_Key + "-" + T-ORDTRN.FundCode.
            Create Placeorder.
            Assign Placeorder.PLORD_DATE         = TODAY
                   Placeorder.PLORD_ACCKEY       = T-ORDTRN.Acc_Key
                   Placeorder.PLORD_ACCCUR       = entry(3,T-ORDTRN.Ordtrn_stlref)
                   Placeorder.PLORD_PIN          = T-ORDTRN.PIN
                   Placeorder.PLORD_PRODUCT      = entry(1,T-ORDTRN.Ordtrn_stlref)
                   Placeorder.PLORD_PRODSTR      = int(entry(2,T-ORDTRN.Ordtrn_stlref))
                   Placeorder.PLORD_TRNSTYP      = "8"
                   Placeorder.PLORD_DETTRNSACT   = "S"
                   Placeorder.PLORD_LIBELE       = "" 
                   Placeorder.PLORD_OPDATE       = TODAY
                   Placeorder.PLORD_OPDATEFIX    = "N"
                   Placeorder.PLORD_AMOUNT       =  0
                   Placeorder.PLORD_AMTCUR       = T-ORDTRN.Acc_CurCode
                   Placeorder.PLORD_UNITS        = ROUND(T-ORDTRN.OrdTrn_UNIT * ABS(T-ORDTRN.OrdTrn_Value) / 100 , 6)
                   Placeorder.PLORD_FEESADJ      = H-ORDTRN.DscSwitch
                   Placeorder.PLORD_FUNDS        = T-ORDTRN.FundCode
                   Placeorder.PLORD_FUNDPCT      = "100|"
                   PLACEORDER.PLORD_FISCAL       = LC_FS.
            Create Placeorder.
            Assign Placeorder.PLORD_DATE         = TODAY
                   Placeorder.PLORD_ACCKEY       = T-ORDTRN.Acc_Key
                   Placeorder.PLORD_ACCCUR       = entry(3,T-ORDTRN.Ordtrn_stlref)
                   Placeorder.PLORD_PIN          = T-ORDTRN.PIN
                   Placeorder.PLORD_PRODUCT      = entry(1,T-ORDTRN.Ordtrn_stlref)
                   Placeorder.PLORD_PRODSTR      = int(entry(2,T-ORDTRN.Ordtrn_stlref))
                   Placeorder.PLORD_TRNSTYP      = "8"
                   Placeorder.PLORD_DETTRNSACT   = "P"
                   Placeorder.PLORD_LIBELE       = "" 
                   Placeorder.PLORD_OPDATE       = TODAY
                   Placeorder.PLORD_OPDATEFIX    = "N"
                   Placeorder.PLORD_AMOUNT       = 0
                   Placeorder.PLORD_AMTCUR       = entry(3,T-ORDTRN.Ordtrn_stlref)
                   Placeorder.PLORD_UNITS        = 0
                   Placeorder.PLORD_FEESADJ      = H-ORDTRN.DscAsk
                   Placeorder.PLORD_FUNDS        = LC_LstFd
                   Placeorder.PLORD_FUNDPCT      = LC_LstFdp
                   PLACEORDER.PLORD_FISCAL       = "SAME".
        END.
    END.
    FIND FIRST Placeorder NO-LOCK NO-ERROR.
    IF AVAILABLE Placeorder THEN DO:
        RUN Insur\Funds\Placeorder.p.
        IF RETURN-VALUE <> "" THEN DO:
           MESSAGE RETURN-VALUE.
           UNDO, RETURN "ERROR".
        END.
    END.
END.
ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "".
return "".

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
FOR EACH H-ORDTRN:
    DELETE H-ORDTRN.
END.

FOR EACH T-RATES:
    DELETE T-RATES.
END.
FOR EACH T-STR:
    DELETE T-STR.
END.
assign LL_Local = no
       LI_SEQ = 1.

RUN lib\GetOrderTypes.p ("A", OUTPUT LC_AccKeyTyp).
IF LC_AccKeyTyp = "" THEN RETURN "".

FOR EACH PRODUCT WHERE PRODUCT.ULProduct NO-LOCK,
    EACH POLCOM  WHERE POLCOM.PRODUCT = PRODUCT.PRODUCT
                   AND POLCOM.REC_TYPE = "1" 
                   AND index("ILA",POLCOM.STATUS_CODE) > 0 NO-LOCK,
    EACH SMAALP  WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
    /*********************************/
    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, output Li_FltSeq).
    
    ASSIGN LC_AGECMP = SMAALP.AgeCompMthod
           LI_Polyr  = SMAALP.Pol_year
           LC_PROD   = POLCOM.Product
           LI_STRNO  = Li_FltSeq
           LI_SERNO  = POLCOM.POL_SERNO
           LI_POLNO  = POLCOM.Policy_No
           LI_ACCPIN = POLCOM.PIN
           cAccCur   = POLCOM.CUR_CODE
           .
    IF SMAALP.PolDeroga <> "" THEN DO:
       RUN insur\prod\ALPGetStr.p (LC_PRDSTR + "/" + TRIM(STRING(LI_SERNO)) + "/" + SMAALP.PolDeroga, LI_STRNO, "DscSwitchFees", "", OUTPUT LC_Work).
       ASSIGN ld_DscSwitchFees = dec(LC_WORK).
       RUN insur\prod\ALPGetStr.p (LC_PRDSTR + "/" + TRIM(STRING(LI_SERNO)) + "/" + SMAALP.PolDeroga, LI_STRNO, "DscAskFees", "", OUTPUT LC_Work).
       ASSIGN ld_DscAskFees = dec(LC_WORK).
    END.

    RUN GET-STR(LC_PRDSTR, LI_STRNO, cAccCur).

    DO li_work = 1 TO NUM-ENTRIES(LC_AccKeyTyp):
       ASSIGN cAccountNo = TRIM(LC_PROD) + "/" + TRIM(STRING(LI_POLNO)) + "/" + ENTRY(li_work,LC_AccKeyTyp).
       RUN SetFunds.
    END.
END.
ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "".
LL_prepare = TRUE.
FIND FIRST T-ORDTRN NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-ORDTRN THEN DO:
   ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "There is no Transaction for this Process"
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
DEF VAR LC_out AS CHAR  NO-UNDO.
DEF VAR LC_in  AS CHAR  NO-UNDO.

ASSIGN LD_TOTAL    = 0
       LD_HeldTot  = 0
       LD_LocalTot = 0.
DO TRANSACTION
    ON ERROR  UNDO, RETURN "ERROR"
    ON ENDKEY UNDO, RETURN "ERROR"
    ON STOP   UNDO, RETURN "ERROR"
    ON QUIT   UNDO, RETURN "ERROR":
    
    For Each FUNDBAL WHERE FUNDBAL.Fiscal_Year = GC_Fiscal
                       AND FUNDBAL.PIN         = LI_ACCPIN
                       AND FUNDBAL.Acc_Key     = cAccountNo NO-LOCK,
        EACH FUNDS   WHERE FUNDS.FUNDCODE      = FUNDBAL.FUNDCODE NO-LOCK,
        EACH PRODFUND WHERE PRODFUND.PRODUCT  = LC_PRDSTR 
                        AND PRODFUND.STR_NO   = LI_STRNO
                        AND PRODFUND.FUNDCODE = FUNDBAL.FUNDCODE NO-LOCK:
       ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = STRING(LI_ACCPIN) + "-" + cAccountNo + "-" + FUNDBAL.FundCode.
       RUN insur\funds\GetFundAt.p (BUFFER FUNDBAL,
                                       PD_DATE,
                                       OUTPUT LD_Work, OUTPUT LD_Work,
                                       OUTPUT dBalUnits,
                                       OUTPUT LD_Work, OUTPUT LD_Work,
                                       OUTPUT dBalValue,
                                       OUTPUT dUnitsHeld).
       /*
       IF dUnitsHeld > 0 AND funds.fundtype <> "3" THEN do:
           ASSIGN LD_LocalTot = 1
                  LD_TOTAL = 1.
           LEAVE.
       END.
       */
       /*dBalUnits = dBalUnits - (IF FUNDS.FUNDtype = "3" THEN 0 ELSE dUnitsHeld). */

       dBalUnits = dBalUnits - (IF FUNDS.FUNDtype <> "2" THEN 0 ELSE dUnitsHeld).
       IF FUNDS.FUNDtype = "2" AND dUnitsHeld <> 0 THEN DO:
           RUN GETCURRATE(FUNDBAL.Acc_CurCode,cAccCur,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec).
           run GETFUNDRATE (buffer funds, pd_date, output ld_brate,output ld_arate).
           dBalValue = round(dUnitsHeld * ld_brate ,Li_adec).
           LD_WORK  = ROUND(dBalValue * Ld_Currate ,Li_adec).
           IF LD_WORK <> 0 THEN DO:
              LD_HeldTot = LD_HeldTot + ld_work.
           END.
       END.
       IF dBalUnits > 0 THEN DO:
          RUN GETCURRATE(FUNDBAL.Acc_CurCode,cAccCur,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec).
          run GETFUNDRATE (buffer funds, pd_date, output ld_brate,output ld_arate).
          dBalValue = round(dBalUnits * ld_brate ,Li_adec).
          LD_WORK  = ROUND(dBalValue * Ld_Currate ,Li_adec).
          IF LD_WORK <> 0 THEN DO:
             CREATE T-ORDTRN.
             ASSIGN T-ORDTRN.OrdTrn_Fiscal  = ""
                    T-ORDTRN.OrdTrn_Station = ""
                    T-ORDTRN.OrdTrn_No      = 1
                    T-ORDTRN.OrdTrn_Seq     = LI_SEQ
                    T-ORDTRN.PIN            = LI_ACCPIN
                    T-ORDTRN.Acc_Key        = FUNDBAL.Acc_Key
                    T-ORDTRN.FundCode       = FUNDBAL.FundCode
                    T-ORDTRN.Acc_CurCode    = FUNDBAL.Acc_CurCode
                    T-ORDTRN.Ordtrn_stlref  = LC_PRDSTR + "," + string(LI_STRNO) + "," + cAccCur
                    T-ORDTRN.OP_DATE        = PD_DATE
                    T-ORDTRN.Ordtrn_RecSeq  = LI_SEQ
                    T-ORDTRN.OrdTrn_UNIT    = dBalUnits
                    T-ORDTRN.OrdTrn_Amtoday = dBalValue
                    T-ORDTRN.Ordtrn_br_value = LD_WORK
                    T-ORDTRN.OrdTrn_Fees     = 0
                    T-ORDTRN.OrdTrn_Value   = 0
                    T-ORDTRN.OrdTrn_ComRate = 0
                    T-ORDTRN.OrdTrn_Status  = "P"
                    T-ORDTRN.FUNDTYPE = FUNDS.FUNDTYPE.
             ASSIGN LD_TOTAL = LD_TOTAL + T-ORDTRN.Ordtrn_br_value
                    LD_MINBAL = 0.
             IF FUNDS.LocalFund THEN LD_LocalTot = LD_LocalTot + T-ORDTRN.Ordtrn_br_value.
             IF PRODFUND.MinBalUnits <> 0 THEN DO:
                LD_MINBAL = round(PRODFUND.MinBalUnits * ld_brate ,Li_adec).
             END.
             assign T-ORDTRN.MinbalValue = max(LD_MINBAL, PRODFUND.MinBalvalue).
          END.
          run insur\funds\GETBANKPIN.P (cAccountNo,LI_ACCPIN, output t-ordtrn.SerialNo).
       END. /* dBalUnits > 0 */
    END. /*FOR EACH*/
    /*****************************/
    IF ((LD_LocalTot + LD_HeldTot) / (LD_TOTAL + LD_HeldTot) * 100) < LI_MinLF  then do:
        CREATE H-ORDTRN.
        ASSIGN H-ORDTRN.OrdTrn_Fiscal  = ""
               H-ORDTRN.OrdTrn_Station = ""
               H-ORDTRN.OrdTrn_No      = 1
               H-ORDTRN.OrdTrn_Seq     = LI_SEQ
               H-ORDTRN.PIN            = LI_ACCPIN
               H-ORDTRN.Acc_Key        = cAccountNo
               H-ORDTRN.FundCode       = ""
               H-ORDTRN.Acc_CurCode    = cAccCur
               H-ORDTRN.OP_DATE        = PD_DATE
               H-ORDTRN.Ordtrn_RecSeq  = LI_SEQ
               H-ORDTRN.SERNO          = LI_SERNO
               H-ORDTRN.Ordtrn_br_value = LD_TOTAL
               H-ORDTRN.OrdTrn_Value   = LD_SAR
               H-ORDTRN.localpct       = (LD_LocalTot / LD_TOTAL * 100)
               H-ORDTRN.LOCALRQ        = LI_MinLF
               H-ORDTRN.OrdTrn_Status  = "P"
               H-ORDTRN.DscSwitch      = ld_DscSwitchFees
               H-ORDTRN.DscAsk         = ld_DscAskFees   .
        ASSIGN H-ORDTRN.ReferCode = H-ORDTRN.ReferCode + " LF"
               LL_Local = yes. 
        
        ASSIGN LC_out = ""
               LC_in  = "".
        RUN insur\funds\ProfileSwitch.p(LI_SERNO,"Local Fund|" + STRING(LI_MinLF), NO, OUTPUT LC_out,OUTPUT LC_in).
        /*MESSAGE RETURN-VALUE SKIP LC_OUT LC_IN.*/
        FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN      = LI_ACCPIN
                            AND T-ORDTRN.Acc_Key  = cAccountNo,
            EACH PRODFUND WHERE PRODFUND.PRODUCT  = LC_PRDSTR 
                            AND PRODFUND.STR_NO   = LI_STRNO
                            AND PRODFUND.FUNDCODE = T-ORDTRN.FUNDCODE NO-LOCK
            BREAK BY T-ORDTRN.Acc_Key
                  BY T-ORDTRN.FUNDCODE:
            IF FIRST-OF(T-ORDTRN.Acc_Key) THEN DO:
               assign ld_work = 0
                      LD_PCT  = 0.
            END.
            LC_work = DQ-LOOKUP(T-ORDTRN.FUNDCODE, LC_OUT, "0", "=,").
            IF LC_WORK = "0" THEN LC_WORK = DQ-LOOKUP(T-ORDTRN.FUNDCODE, LC_IN, "0", "=,").
                             ELSE LC_WORK = "-" + LC_WORK.
            ASSIGN T-ORDTRN.OrdTrn_Value = DEC(LC_WORK).

            ASSIGN T-ORDTRN.OrdTrn_ComRate = ROUND(T-ORDTRN.Ordtrn_br_value / LD_TOTAL * 100,2)
                   LD_PCT = LD_PCT + T-ORDTRN.OrdTrn_ComRate.
            IF LAST-OF(T-ORDTRN.Acc_Key) THEN DO:
               IF LD_PCT <> 100 THEN T-ORDTRN.OrdTrn_ComRate = T-ORDTRN.OrdTrn_ComRate + (100 - LD_PCT).
            END.
            /*
            RUN GETCURRATE(cAccCur,T-ORDTRN.Acc_CurCode,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec).
            T-ORDTRN.OrdTrn_Value  = ROUND(T-ORDTRN.OrdTrn_Fees * Ld_Currate ,Li_adec).
            IF T-ORDTRN.OrdTrn_Amtoday - T-ORDTRN.OrdTrn_Value <= T-ORDTRN.MinbalValue then do:
               ASSIGN T-ORDTRN.ReferCode = " *"
                      LL_alert = yes.
            END.
            */
        END.

    END.
    ELSE DO:
        FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN      = LI_ACCPIN
                            AND T-ORDTRN.Acc_Key  = cAccountNo:
           DELETE T-ORDTRN.
        END.    
    END.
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
                        AND SEMA-CODE.CODE     = "LOCAL-FI"
                      EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SEMA-CODE THEN DO:
          IF LOCKED SEMA-CODE THEN UNDO, RETRY.
          ELSE RETURN "ERROR".
       END.
       ASSIGN SEMA-CODE.ENG_FULL = STRING(PD_DATE,"99/99/9999").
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

