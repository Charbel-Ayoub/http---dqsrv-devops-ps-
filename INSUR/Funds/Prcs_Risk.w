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
       FIELD SERNO AS INT.
DEFINE BUFFER POL_CUR FOR CURRENCY.
DEFINE TEMP-TABLE T-ALPINSCVR NO-UNDO LIKE alpinscvr
       Field cvrDesc as char
       FIELD CvrOrder as char
       FIELD GENDER AS CHAR
       FIELD DOBIRTH AS DATE
       FIELD INSAGE    AS INT
       FIELD PROF_CODE AS INT
       FIELD FqSar AS DEC
       FIELD YrSar AS DEC.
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

&SCOPED-DEFINE MODULE           RiskPrm
&SCOPED-DEFINE MAIN-TABLE       T-ordtrn
&SCOPED-DEFINE MAIN-KEY         T-ordtrn.ordtrn_Fiscal
&SCOPED-DEFINE MAIN-BY-1        BY T-ORDTRN.PIN BY T-ORDTRN.Acc_Key BY T-ORDTRN.FundCode

&SCOPED-DEFINE MAIN-LOG         T-ordtrn.ordtrn_Fiscal
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, ~
                                EACH FUNDS WHERE FUNDS.FundCode      = T-ORDTRN.FundCode OUTER-JOIN NO-LOCK, ~
                                EACH H-ORDTRN WHERE H-ORDTRN.PIN     = T-ORDTRN.PIN AND ~
                                                    H-ORDTRN.Acc_Key = T-ORDTRN.Acc_Key OUTER-JOIN NO-LOCK, ~
                                EACH FI_CUR OF FUNDS OUTER-JOIN NO-LOCK, ~
                                EACH POL_CUR WHERE POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode OUTER-JOIN NO-LOCK, ~
                                EACH PERSONS OF T-ORDTRN OUTER-JOIN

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
DEF VAR LI_VarRoundUp AS INT NO-UNDO.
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
DEF VAR Li_adec1     AS INT  NO-UNDO.
DEF VAR ld_brate     AS DEC  NO-UNDO.
DEF VAR ld_arate     AS DEC  NO-UNDO.
DEF VAR ld_PCT       AS DEC  NO-UNDO.
DEF VAR LD_TOTAL     AS DEC  INIT 0 NO-UNDO.
DEF VAR LD_LocalTot  AS DEC  INIT 0 NO-UNDO.
DEF VAR LD_dSAR      AS DEC  NO-UNDO.
DEF VAR LD_dYrSAR    AS DEC  NO-UNDO.
DEF VAR LD_aSAR      AS DEC  NO-UNDO.
DEF VAR LD_aYrSAR    AS DEC  NO-UNDO.
DEF VAR cFundsList   AS CHAR NO-UNDO.
DEF VAR cFundsPct    AS CHAR NO-UNDO.
DEF VAR Lc_invcode   AS CHAR NO-UNDO.

DEF VAR LD_SAR      AS DEC  NO-UNDO.
DEF VAR LD_YrSAR    AS DEC  NO-UNDO.
DEF VAR LD_MINBAL   AS DEC  NO-UNDO.
DEF VAR LD_MAX      AS DEC  NO-UNDO.
DEF VAR LC_FD       AS CHAR NO-UNDO.
DEF VAR LC_FREQ     AS CHAR NO-UNDO.
DEF VAR LD_PRM      AS DEC  NO-UNDO.
DEF VAR LI_VAR      AS INT  NO-UNDO.
DEF VAR LI_TERM     AS INT  NO-UNDO.
DEF VAR LD_SHARE    AS DEC  NO-UNDO.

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
    FIELD VarRoundUp AS INT
    FIELD LoadingRate AS DEC
    FIELD MinDthSAR AS DEC
    FIELD FactorSAR AS INT
    FIELD MinLocalFunds AS INT
    FIELD invcovercode AS CHAR
    FIELD AccdRateC1  AS DEC
    FIELD AccdRateC2  AS DEC
    FIELD AccdRateC3  AS DEC
    FIELD AccdRateC4  AS DEC
   INDEX T-STR PRODUCT STR_NO CUR_CODE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CVR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ALPINSCVR T-ORDTRN FUNDS H-ORDTRN FI_CUR ~
POL_CUR PERSONS

/* Definitions for BROWSE CVR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-CVR-BRW T-ALPINSCVR.PIN T-ALPINSCVR.cvrDesc T-ALPINSCVR.sumatrisk T-ALPINSCVR.CVRRATE T-ALPINSCVR.FqSAR   
&Scoped-define ENABLED-FIELDS-IN-QUERY-CVR-BRW   
&Scoped-define SELF-NAME CVR-BRW
&Scoped-define QUERY-STRING-CVR-BRW FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = H-ORDTRN.SERNO NO-LOCK BY T-ALPINSCVR.PIN BY T-ALPINSCVR.CVRORDER
&Scoped-define OPEN-QUERY-CVR-BRW OPEN QUERY CVR-BRW FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = H-ORDTRN.SERNO NO-LOCK BY T-ALPINSCVR.PIN BY T-ALPINSCVR.CVRORDER.
&Scoped-define TABLES-IN-QUERY-CVR-BRW T-ALPINSCVR
&Scoped-define FIRST-TABLE-IN-QUERY-CVR-BRW T-ALPINSCVR


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-ORDTRN.PIN T-ORDTRN.Acc_Key ~
T-ORDTRN.FundCode FI_CUR.Cur_Short T-ORDTRN.OrdTrn_Unit ~
T-ORDTRN.OrdTrn_Amtoday T-ORDTRN.OrdTrn_ComRate T-ORDTRN.OrdTrn_Value ~
T-ORDTRN.ReferCode IF (H-ORDTRN.ReferCode <> "") THEN (" *") ELSE ("") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode OUTER-JOIN NO-LOCK, ~
      EACH H-ORDTRN WHERE H-ORDTRN.PIN = T-ORDTRN.PIN AND ~
H-ORDTRN.Acc_Key = T-ORDTRN.Acc_Key OUTER-JOIN NO-LOCK, ~
      EACH FI_CUR OF FUNDS OUTER-JOIN NO-LOCK, ~
      EACH POL_CUR WHERE POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode OUTER-JOIN NO-LOCK, ~
      EACH PERSONS OF T-ORDTRN OUTER-JOIN NO-LOCK ~
    BY T-ORDTRN.PIN ~
       BY T-ORDTRN.Acc_Key ~
        BY T-ORDTRN.FundCode
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode OUTER-JOIN NO-LOCK, ~
      EACH H-ORDTRN WHERE H-ORDTRN.PIN = T-ORDTRN.PIN AND ~
H-ORDTRN.Acc_Key = T-ORDTRN.Acc_Key OUTER-JOIN NO-LOCK, ~
      EACH FI_CUR OF FUNDS OUTER-JOIN NO-LOCK, ~
      EACH POL_CUR WHERE POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode OUTER-JOIN NO-LOCK, ~
      EACH PERSONS OF T-ORDTRN OUTER-JOIN NO-LOCK ~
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
B_Reports B_HELP Btn_Done Bn_Prepare Bn_MgtPrint MAIN-BRW CVR-BRW ~
Bn_FundBalance Bn_FundStatement 
&Scoped-Define DISPLAYED-FIELDS T-ORDTRN.OrdTrn_BR_Value ~
T-ORDTRN.OrdTrn_Fees FUNDS.FundDesc H-ORDTRN.OrdTrn_BR_Value ~
H-ORDTRN.OrdTrn_Value 
&Scoped-define DISPLAYED-TABLES T-ORDTRN FUNDS H-ORDTRN
&Scoped-define FIRST-DISPLAYED-TABLE T-ORDTRN
&Scoped-define SECOND-DISPLAYED-TABLE FUNDS
&Scoped-define THIRD-DISPLAYED-TABLE H-ORDTRN
&Scoped-Define DISPLAYED-OBJECTS F_DATE F_name F_PCUR 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_name F_PCUR T-ORDTRN.OrdTrn_BR_Value ~
T-ORDTRN.OrdTrn_Fees FUNDS.FundDesc H-ORDTRN.OrdTrn_BR_Value ~
H-ORDTRN.OrdTrn_Value 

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
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE F_DISPL AS CHARACTER FORMAT "X(60)":U 
      VIEW-AS TEXT 
     SIZE 57.4 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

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
     SIZE 23 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-164
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 128 BY 1.81.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 128 BY 2.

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
DEFINE QUERY CVR-BRW FOR 
      T-ALPINSCVR SCROLLING.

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
DEFINE BROWSE CVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CVR-BRW MAIN-WIN _FREEFORM
  QUERY CVR-BRW DISPLAY
      T-ALPINSCVR.PIN
      T-ALPINSCVR.cvrDesc COLUMN-LABEL "Cover" FORMAT "X(30)"
      T-ALPINSCVR.sumatrisk COLUMN-LABEL "Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
      T-ALPINSCVR.CVRRATE
      T-ALPINSCVR.FqSAR COLUMN-LABEL "Risk" FORMAT ">>>,>>>,>>9.99"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 91.6 BY 4.33
         FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-ORDTRN.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U
      T-ORDTRN.Acc_Key FORMAT "X(18)":U WIDTH 16.4
      T-ORDTRN.FundCode COLUMN-LABEL "F/I" FORMAT "X(14)":U
      FI_CUR.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(7)":U
      T-ORDTRN.OrdTrn_Unit COLUMN-LABEL "Units" FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 14.6 COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2 LABEL-BGCOLOR 15
      T-ORDTRN.OrdTrn_Amtoday COLUMN-LABEL "Value" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 2 LABEL-FGCOLOR 2 LABEL-BGCOLOR 15
      T-ORDTRN.OrdTrn_ComRate COLUMN-LABEL "Ratio" FORMAT ">>9.99 %":U
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL "Operation Value" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 15.6 COLUMN-FGCOLOR 4 COLUMN-FONT 8 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      T-ORDTRN.ReferCode COLUMN-LABEL "<Min" FORMAT "X(5)":U
      IF (H-ORDTRN.ReferCode <> "") THEN (" *") ELSE ("") COLUMN-LABEL "Alert" FORMAT "X(5)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 127.8 BY 11.43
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
     B_Open AT ROW 1.52 COL 3.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.2 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.52 COL 14.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.52 COL 20.4 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 107.2 HELP
          "Change Order"
     B_Reports AT ROW 1.52 COL 112.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 118.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 124 HELP
          "Exit this Process"
     F_DATE AT ROW 1.62 COL 58.8 COLON-ALIGNED
     Bn_Prepare AT ROW 3.71 COL 4.2 HELP
          "Prepare Managment Process"
     Bn_MgtPrint AT ROW 3.71 COL 22.2 HELP
          "Print Risk Premium Reports"
     Bn_Process AT ROW 3.71 COL 39.8 HELP
          "Process Managment Fees"
     MAIN-BRW AT ROW 5.29 COL 2.8
     CVR-BRW AT ROW 19.05 COL 2.4
     Bn_FundBalance AT ROW 19.05 COL 107.6 HELP
          "Fund Balance"
     Bn_FundStatement AT ROW 20.33 COL 107.6 HELP
          "Fund Statement of Account"
     ORDER-FILL AT ROW 1.67 COL 77.4 COLON-ALIGNED NO-LABEL
     F_DISPL AT ROW 3.95 COL 70.2 COLON-ALIGNED NO-LABEL
     F_name AT ROW 17.05 COL 5.6 COLON-ALIGNED
     F_PCUR AT ROW 17.05 COL 58.4 COLON-ALIGNED NO-LABEL
     T-ORDTRN.OrdTrn_BR_Value AT ROW 17.05 COL 69 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 15 FGCOLOR 1 
     T-ORDTRN.OrdTrn_Fees AT ROW 17.05 COL 97 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 15.6 BY .62
          BGCOLOR 15 FGCOLOR 4 
     FUNDS.FundDesc AT ROW 17.71 COL 5.6 COLON-ALIGNED
          LABEL "F/I"
           VIEW-AS TEXT 
          SIZE 48.6 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     H-ORDTRN.OrdTrn_BR_Value AT ROW 17.71 COL 69 COLON-ALIGNED
          LABEL "Totals"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 15 FGCOLOR 1 
     H-ORDTRN.OrdTrn_Value AT ROW 23.62 COL 69 COLON-ALIGNED
          LABEL "Risk Premium"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 15 FGCOLOR 4 
     TOOLBAR-RECT AT ROW 1.14 COL 2.6
     RECT-164 AT ROW 3.33 COL 2.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.6 BY 23.71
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
      END-FIELDS.
      TABLE: POL_CUR B "?" ? ims CURRENCY
      TABLE: T-ALPINSCVR T "?" NO-UNDO ims alpinscvr
      ADDITIONAL-FIELDS:
          Field cvrDesc as char
          FIELD CvrOrder as char
          FIELD GENDER AS CHAR
          FIELD DOBIRTH AS DATE
          FIELD INSAGE    AS INT
          FIELD PROF_CODE AS INT
          FIELD FqSar AS DEC
          FIELD YrSar AS DEC
      END-FIELDS.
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
         TITLE              = "Risk Premium Processing"
         COLUMN             = 4.4
         ROW                = 2.05
         HEIGHT             = 23.71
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
/* BROWSE-TAB MAIN-BRW Bn_Process MAIN-FRAME */
/* BROWSE-TAB CVR-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR BUTTON Bn_Process IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ALPRSKPRM-PROCESS".

/* SETTINGS FOR FILL-IN FUNDS.FundDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN F_DATE IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_DISPL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       F_DISPL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
/* SETTINGS FOR FILL-IN T-ORDTRN.OrdTrn_Fees IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN H-ORDTRN.OrdTrn_Value IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE RECT-164 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CVR-BRW
/* Query rebuild information for BROWSE CVR-BRW
     _START_FREEFORM
OPEN QUERY CVR-BRW FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = H-ORDTRN.SERNO NO-LOCK BY T-ALPINSCVR.PIN BY T-ALPINSCVR.CVRORDER.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE CVR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-ORDTRN,ims.FUNDS WHERE Temp-Tables.T-ORDTRN ...,Temp-Tables.H-ORDTRN WHERE Temp-Tables.T-ORDTRN ...,ims.FI_CUR OF ims.FUNDS,ims.POL_CUR WHERE Temp-Tables.H-ORDTRN ...,ims.PERSONS OF Temp-Tables.T-ORDTRN"
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER, OUTER, OUTER, OUTER, OUTER"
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
"T-ORDTRN.FundCode" "F/I" "X(14)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"FI_CUR.Cur_Short" "C/Y" "X(7)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-ORDTRN.OrdTrn_Unit
"T-ORDTRN.OrdTrn_Unit" "Units" "->>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 2 ? 15 2 ? no ? no no "14.6" yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-ORDTRN.OrdTrn_Amtoday
"T-ORDTRN.OrdTrn_Amtoday" "Value" ">>>,>>>,>>>,>>9.99<" "decimal" ? 2 ? 15 2 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-ORDTRN.OrdTrn_ComRate
"T-ORDTRN.OrdTrn_ComRate" "Ratio" ">>9.99 %" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" "Operation Value" ">>>,>>>,>>>,>>9.99<" "decimal" ? 4 8 15 4 ? no ? no no "15.6" yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.T-ORDTRN.ReferCode
"T-ORDTRN.ReferCode" "<Min" "X(5)" "character" ? ? ? ? ? ? no "" no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"IF (H-ORDTRN.ReferCode <> """") THEN ("" *"") ELSE ("""")" "Alert" "X(5)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
          LL_prepare = FALSE
          F_DISPL:VISIBLE = YES.
   RUN PrepareProcess.
   F_DISPL:VISIBLE = NO.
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
    MESSAGE "Sure you want to Generate the Risk Premium Process...?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    
    RUN PLACE_FEES.
    IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
    
    run UpdateSema.
    MESSAGE "Process Normaly Terminated" SKIP(1)
        VIEW-AS ALERT-BOX INFORMATION.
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


&Scoped-define BROWSE-NAME CVR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{INSUR\FUNDS\Prcs_Risk.msc}                   /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY F_DATE F_name F_PCUR 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FUNDS THEN 
    DISPLAY FUNDS.FundDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE H-ORDTRN THEN 
    DISPLAY H-ORDTRN.OrdTrn_BR_Value H-ORDTRN.OrdTrn_Value 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE T-ORDTRN THEN 
    DISPLAY T-ORDTRN.OrdTrn_BR_Value T-ORDTRN.OrdTrn_Fees 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         Bn_Prepare Bn_MgtPrint MAIN-BRW CVR-BRW Bn_FundBalance 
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
       ASSIGN LC_RATETBL    = T-STR.RateTbl
              LD_LOADRATE   = T-STR.LoadingRate
              LD_MinDthSAR  = T-STR.MinDthSAR
              Li_FactorSAR  = T-STR.FactorSAR
              LI_MinLF      = T-STR.MinLocalFunds
              LD_AccRatC1   = T-STR.AccdRateC1
              LD_AccRatC2   = T-STR.AccdRateC2
              LD_AccRatC3   = T-STR.AccdRateC3
              LD_AccRatC4   = T-STR.AccdRateC4
              LI_VarRoundUp = T-STR.VarRoundUp             
              LC_invcode    = T-STR.invcovercode
              .

       RETURN "".
    END.
    
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "invcovercode",      PC_CUR, OUTPUT LC_Work).
    LC_invcode   = LC_WORK.
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "QxDxRateTbl",      PC_CUR, OUTPUT LC_Work).
    LC_RATETBL   = LC_WORK.
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "DeathLoadingRate", PC_CUR, OUTPUT LC_Work).
    LD_LOADRATE  = DEC(LC_WORK).
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "MinDthSumAtRisk",  PC_CUR, OUTPUT LC_Work).
    LD_MinDthSAR  = DEC(LC_WORK).
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "MinRiskPrmInAcc",  PC_CUR, OUTPUT LC_Work).
    Li_FactorSAR  = int(LC_WORK).
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "MinPctLocalFunds", PC_CUR, OUTPUT LC_Work).
    LI_MinLF  = int(LC_WORK).
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "AccdRateC1",       PC_CUR, OUTPUT LC_Work).
    LD_AccRatC1  = DEC(LC_WORK).
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "AccdRateC2",       PC_CUR, OUTPUT LC_Work).
    LD_AccRatC2  = DEC(LC_WORK).
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "AccdRateC3",       PC_CUR, OUTPUT LC_Work).
    LD_AccRatC3  = DEC(LC_WORK).
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "AccdRateC4",       PC_CUR, OUTPUT LC_Work).
    LD_AccRatC4  = DEC(LC_WORK).
    RUN insur\prod\ALPGetStr.p (PC_PRD, PI_STR, "VarRoundUp",       PC_CUR, OUTPUT LC_Work).
    LI_VarRoundUp   = INT(LC_WORK).
    DO TRANSACTION:
       CREATE T-STR.
       ASSIGN T-STR.PRODUCT         = PC_PRD
              T-STR.STR_NO          = PI_STR
              T-STR.CUR_CODE        = PC_CUR
              T-STR.RateTbl         = LC_RATETBL
              T-STR.LoadingRate     = LD_LOADRATE
              T-STR.MinDthSAR       = LD_MinDthSAR
              T-STR.FactorSAR       = Li_FactorSAR
              T-STR.MinLocalFunds   = LI_MinLF
              T-STR.AccdRateC1      = LD_AccRatC1
              T-STR.AccdRateC2      = LD_AccRatC2
              T-STR.AccdRateC3      = LD_AccRatC3
              T-STR.AccdRateC4      = LD_AccRatC4
              T-STR.VarRoundUp      = LI_VarRoundUp
              T-STR.invcovercode    = LC_invcode.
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
                        AND SEMA-CODE.CODE     = "RISKPREMIUM"
                      EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SEMA-CODE THEN DO:
          IF LOCKED SEMA-CODE THEN RETURN "Another Station is Doing this Process".
          ELSE RETURN "Semaphore Record Not Created".
       END.
    END.
    FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "RISKPREMIUM"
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


FOR EACH DOCDET   WHERE DOCDET.DocType     = "SARPRC-" + GC_STATION:
   DELETE DOCDET.
END.
DO WITH FRAME MAIN-FRAME:
   IF LL_ALERT or LL_risk or LL_Local   THEN DO:
   
      assign LC_WORK    = "Risk Premium Listing"
             lc_val     = "0".
      IF LL_ALERT THEN 
         assign LC_WORK    = lc_work + ",Minimum Balance Alert"
                lc_val     = lc_val  + ",1".

      IF LL_risk THEN 
         assign LC_WORK    = lc_work + ",Risk Premium Alert"
                lc_val     = lc_val  + ",2".
      IF LL_Local THEN 
         assign LC_WORK    = lc_work + ",Local Fund Percentage Alert"
                lc_val     = lc_val  + ",3".
      lc_work = lc_work + "|" + lc_val.
      RUN UTIL\INPRADIO.W (num-entries(lc_val),"Select Report",LC_WORK,
                               "You can select between ....",
                               INPUT-OUTPUT lc_rep, INPUT-OUTPUT ll_WORK).
      IF RETURN-VALUE = "ERROR" OR LL_WORK THEN RETURN "ERROR".
      ASSIGN LC_WORK = ENTRY(1,LC_WORK,"|")
             LC_TITLE = ENTRY(LOOKUP(LC_REP,LC_VAL),LC_WORK).
      lc_val = "".
   END.
   ELSE ASSIGN lc_rep = "0"
               LC_TITLE = "Risk Premium Listing".
   CASE LC_REP:
        WHEN "0" THEN DO:
            FOR EACH T-ORDTRN WHERE T-ORDTRN.OrdTrn_Value <> 0 NO-LOCK ,
               EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode NO-LOCK,
               EACH FI_CUR OF FUNDS NO-LOCK,               
               EACH PERSONS OF T-ORDTRN NO-LOCK
                    BY T-ORDTRN.PIN
                    BY T-ORDTRN.Acc_Key
                    BY T-ORDTRN.FundCode:
                    
                    ASSIGN LI_PIN   = T-ORDTRN.PIN    
                           LC_ACC   = T-ORDTRN.Acc_Key
                           LC_FUND  = T-ORDTRN.FundCode
                           LC_CUR   = FI_CUR.Cur_Short
                           LC_UNIT  = STRING(T-ORDTRN.OrdTrn_Unit,"->>>,>>>,>>9.9<<<<<<<<<")
                           LC_VALUE = STRING(T-ORDTRN.OrdTrn_Amtoday,">>>,>>>,>>>,>>9.99<")
                           LC_OPVAL = STRING(T-ORDTRN.OrdTrn_Value,">>>,>>>,>>9.99<")
                           lc_hdr   = "Risk Premium Listing".
                           DESC_PIN  = {incl\fullname.i}.
                CREATE DOCDET.
                ASSIGN DOCDET.DocType     = "SARPRC-" + GC_STATION
                       DOCDET.pol_serno   = LI_PIN 
                       DOCDET.Det_Section = LC_FUND
                       DOCDET.Det_Fld1    = LC_ACC
                       DOCDET.Det_Fld2    = LC_UNIT
                       DOCDET.Det_Fld3    = LC_VALUE
                       DOCDET.Det_Fld4    = LC_OPVAL
                       DOCDET.Det_Fld5    = LC_HDR
                       DOCDET.Det_Fld6    = LC_CUR
                       DOCDET.Det_Fld7    = DESC_PIN.
            END.        
        END.
        WHEN "1" THEN DO:
            FOR EACH T-ORDTRN WHERE T-ORDTRN.ReferCode <> "" NO-LOCK ,
               EACH FUNDS WHERE FUNDS.FundCode = T-ORDTRN.FundCode NO-LOCK,
               EACH FI_CUR OF FUNDS NO-LOCK,
               EACH PERSONS OF T-ORDTRN NO-LOCK
                    BY T-ORDTRN.PIN
                    BY T-ORDTRN.Acc_Key
                    BY T-ORDTRN.FundCode:
                    
                    ASSIGN LI_PIN   = T-ORDTRN.PIN    
                           LC_ACC   = T-ORDTRN.Acc_Key
                           LC_FUND  = T-ORDTRN.FundCode
                           LC_CUR   = FI_CUR.Cur_Short
                           LC_UNIT  = STRING(T-ORDTRN.OrdTrn_Unit,"->>>,>>>,>>9.9<<<<<<<<<")
                           LC_VALUE = STRING(T-ORDTRN.OrdTrn_Amtoday,">>>,>>>,>>>,>>9.99<")
                           LC_OPVAL = STRING(T-ORDTRN.OrdTrn_Value,">>>,>>>,>>9.99<")
                           LC_HDR   = "Minimum Balance Alert".
                           DESC_PIN  = {incl\fullname.i}.
                CREATE DOCDET.
                ASSIGN DOCDET.DocType     = "SARPRC-" + GC_STATION
                       DOCDET.pol_serno   = LI_PIN 
                       DOCDET.Det_Section = LC_FUND
                       DOCDET.Det_Fld1    = LC_ACC
                       DOCDET.Det_Fld2    = LC_UNIT
                       DOCDET.Det_Fld3    = LC_VALUE
                       DOCDET.Det_Fld4    = LC_OPVAL
                       DOCDET.Det_Fld5    = LC_HDR
                       DOCDET.Det_Fld6    = LC_CUR
                       DOCDET.Det_Fld7    = desc_pin.
            END.
        END.
        OTHERWISE DO:
            ASSIGN LC_VAL    = (IF LC_REP = "2" THEN "RP" ELSE "LF")
                   LC_HDR    = (IF LC_REP = "2" THEN "Risk Premium Alert" ELSE "Local Fund Percentage Alert").
            FOR EACH H-ORDTRN WHERE INDEX(H-ORDTRN.ReferCode,LC_VAL) > 0 NO-LOCK,
                EACH POL_CUR WHERE POL_CUR.Cur_Code = H-ORDTRN.Acc_CurCode NO-LOCK,
                EACH PERSONS OF H-ORDTRN NO-LOCK:
                ASSIGN LI_PIN    = H-ORDTRN.PIN 
                       LC_ACC    = H-ORDTRN.Acc_Key
                       LC_CUR    = POL_CUR.Cur_Short
                       DESC_PIN  = {incl\fullname.i}.                       
                assign LC_AVPER  = (IF LC_REP = "3" THEN STRING(H-ORDTRN.localpct,">>9.99 %") ELSE STRING(H-ORDTRN.SARYR,">>>,>>>,>>>,>>9.99<"))
                       LC_REQPER = (IF LC_REP = "3" THEN STRING(H-ORDTRN.LOCALRQ,">>9.99 %") ELSE STRING(H-ORDTRN.OrdTrn_BR_VALUE,">>>,>>>,>>>,>>9.99<")).
                CREATE DOCDET.
                ASSIGN DOCDET.DocType     = "SARPRC-" + GC_STATION
                       DOCDET.pol_serno   = LI_PIN 
                       /*DOCDET.Det_Section = */
                       DOCDET.Det_Fld1    = LC_ACC
                       DOCDET.Det_Fld2    = LC_AVPER
                       DOCDET.Det_Fld3    = LC_REQPER
                       DOCDET.Det_Fld4    = DESC_PIN
                       DOCDET.Det_Fld5    = LC_HDR
                       DOCDET.Det_Fld6    = LC_CUR
                       DOCDET.Det_Fld7    = (IF LC_REP = "3" THEN "Available" ELSE "Sum At Risk")
                       DOCDET.Det_Fld8    = (IF LC_REP = "3" THEN "Required"  ELSE "Totals").
            END.

        END.
   END.

   find first DOCDET where DOCDET.DocType     = "SARPRC-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "ERROR".
    end.

      ASSIGN LC_DocType = "SARPRC-" + GC_STATION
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
def var li_hdrSeq   as int  no-undo.
def var li_detSeq   as int  no-undo.
def var li_trnSeq   as int  no-undo.
def var li_trnsSeq  as int  no-undo.
def var LC_SEMI     AS CHAR NO-UNDO.
def var LC_DLM      AS CHAR NO-UNDO.

FOR EACH T-ORDTRN NO-LOCK
    BREAK BY T-ORDTRN.PIN
          BY T-ORDTRN.Acc_Key:

    ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = STRING(T-ORDTRN.PIN) + "-" + T-ORDTRN.Acc_Key + "-" + T-ORDTRN.FundCode.
    IF FIRST-OF(T-ORDTRN.PIN) or 
       FIRST-OF(T-ORDTRN.Acc_Key) THEN DO:
       ASSIGN LC_FISCAL = "".
    END.
    IF T-ORDTRN.OrdTrn_Value <> 0 THEN DO:
        Create  Placeorder.
        Assign  Placeorder.PLORD_DATE         = PD_DATE
                Placeorder.PLORD_ACCKEY       = T-ORDTRN.Acc_Key
                Placeorder.PLORD_ACCCUR       = entry(3,T-ORDTRN.Ordtrn_stlref)
                Placeorder.PLORD_PIN          = T-ORDTRN.PIN
                Placeorder.PLORD_PRODUCT      = entry(1,T-ORDTRN.Ordtrn_stlref)
                Placeorder.PLORD_PRODSTR      = int(entry(2,T-ORDTRN.Ordtrn_stlref))
                Placeorder.PLORD_TRNSTYP      = "4"
                Placeorder.PLORD_DETTRNSACT   = "S"
                Placeorder.PLORD_LIBELE       = "Risk Premium"
                Placeorder.PLORD_OPDATE       = F_DATE
                Placeorder.PLORD_OPDATEFIX    = "N"
                Placeorder.PLORD_AMOUNT       = T-ORDTRN.OrdTrn_Value
                Placeorder.PLORD_AMTCUR       = T-ORDTRN.Acc_CurCode
                Placeorder.PLORD_UNITS        = 0
                Placeorder.PLORD_FEESADJ      = 0
                Placeorder.PLORD_NOFEES       = yes
                Placeorder.PLORD_FUNDS        = T-ORDTRN.FundCode
                Placeorder.PLORD_FUNDPCT      = "100|"
                Placeorder.PLORD_ALT_ACCKEY   = ""
                PLACEORDER.PLORD_FISCAL       = LC_FISCAL.
        LC_FISCAL = "SAME".
    END.
END.
ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "".
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":

    FIND FIRST Placeorder NO-LOCK NO-ERROR.
    IF AVAILABLE Placeorder THEN DO:
        RUN Insur\Funds\Placeorder.p.
        IF RETURN-VALUE <> "" THEN DO:
           MESSAGE RETURN-VALUE.
           UNDO, RETURN "ERROR".
        END.
    END.
    FOR EACH Placeorder NO-LOCK,
        EACH H-ORDTRN WHERE H-ORDTRN.PIN     = Placeorder.PLORD_PIN
                        AND H-ORDTRN.Acc_Key = Placeorder.PLORD_ACCKEY NO-LOCK    
        BREAK BY Placeorder.PLORD_PIN
              BY Placeorder.PLORD_ACCKEY:
        IF FIRST-OF(Placeorder.PLORD_PIN)    OR
           FIRST-OF(Placeorder.PLORD_ACCKEY) THEN DO:
           CREATE ORDRISK.
           ASSIGN ORDRISK.RSKDATE     = PD_DATE
                  ORDRISK.ORD_FISCAL  = Placeorder.PLORD_FISCAL 
                  ORDRISK.ORD_station = Placeorder.PLORD_STATION 
                  ORDRISK.ORD_NO      = Placeorder.PLORD_ORDNO.
           ASSIGN LC_WORK = ""
                  LC_DLM  = "".
           FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = H-ORDTRN.SERNO NO-LOCK
               BREAK BY T-ALPINSCVR.PIN 
                     BY T-ALPINSCVR.CVRORDER:
               IF FIRST-OF(T-ALPINSCVR.PIN) THEN
                  ASSIGN LC_WORK = LC_WORK + LC_DLM + STRING(T-ALPINSCVR.PIN) + ":"
                         LC_SEMI = "".
               ASSIGN LC_WORK = LC_WORK + LC_SEMI + T-ALPINSCVR.COVER + "=" + STRING(T-ALPINSCVR.SI_AMT)  + "," +
                                                                              STRING(T-ALPINSCVR.CVRRATE) + "," +
                                                                              STRING(T-ALPINSCVR.FqSar)
                      LC_SEMI = ";"
                      LC_DLM  = "|".
              FIND alpinscvr WHERE alpinscvr.pol_SerNo = t-alpinscvr.pol_SerNo
                               AND alpinscvr.pin       = t-alpinscvr.pin
                               AND alpinscvr.cover     = t-alpinscvr.cover
                               AND alpinscvr.CvrOption = t-alpinscvr.CvrOption
                             EXCLUSIVE NO-WAIT NO-ERROR.
              IF AVAILABLE alpinscvr THEN alpinscvr.sumatrisk = t-alpinscvr.sumatrisk.
           END.
           ASSIGN ORDRISK.RISK_AMT = LC_WORK.
        END.
    END.
    FOR EACH T-ORDTRN NO-LOCK,
        EACH H-ORDTRN WHERE H-ORDTRN.PIN = T-ORDTRN.PIN 
                        AND H-ORDTRN.Acc_Key = T-ORDTRN.Acc_Key NO-LOCK
        BREAK BY T-ORDTRN.PIN
              BY T-ORDTRN.Acc_Key:
    
        ASSIGN F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = STRING(T-ORDTRN.PIN) + "-" + T-ORDTRN.Acc_Key + "-" + T-ORDTRN.FundCode.
        IF FIRST-OF(T-ORDTRN.Acc_Key) THEN DO:
           ASSIGN LC_WORK = ""
                  LL_WORK = FALSE.
        END.
        IF T-ORDTRN.ReferCode <> "" OR H-ORDTRN.ReferCode <> "" THEN LL_WORK = TRUE.
        IF T-ORDTRN.ReferCode <> "" THEN ASSIGN LC_WORK = LC_WORK + "," + T-ORDTRN.FUNDCODE.
        IF LAST-OF(T-ORDTRN.Acc_Key) AND LL_WORK THEN DO:
           LC_WORK = SUBSTR(LC_WORK,2).
           CREATE ULPALERT.
           ASSIGN ULPALERT.PIN          = T-ORDTRN.PIN
                  ULPALERT.ACC_KEY      = T-ORDTRN.ACC_KEY
                  ULPALERT.Issued       = pd_date
                  ULPALERT.MinFundBal   = (LC_WORK <> "")
                  ULPALERT.FUNDList     = lc_work
                  ULPALERT.RiskPrem     = INDEX(H-ORDTRN.REFERCODE,"RP") > 0
                  ULPALERT.LocalFund    = INDEX(H-ORDTRN.REFERCODE,"LF") > 0
                  ULPALERT.STATUS_CODE  = "W".
           IF ULPALERT.RiskPrem THEN 
                  ULPALERT.Remark       = "POL_SAR = " + STRING(H-ORDTRN.SARYR) + "," + 
                                          "POL_TOT = " + STRING(H-ORDTRN.OrdTrn_BR_VALUE).
           IF ULPALERT.LocalFund THEN
                  ULPALERT.Remark       = (IF ULPALERT.Remark <> "" THEN ULPALERT.Remark + "," ELSE "") + 
                                          "POL_PCT = " + STRING(H-ORDTRN.localpct) + "," + 
                                          "REQ_PCT = " + STRING(H-ORDTRN.LOCALRQ).
        END.
    END.
END. /*TRANSACTION */
RETURN "".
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
FOR EACH T-ALPINSCVR:
    DELETE T-ALPINSCVR.
END.

FOR EACH T-RATES:
    DELETE T-RATES.
END.
FOR EACH T-STR:
    DELETE T-STR.
END.
assign LL_alert = no
       LL_risk  = no
       LL_Local = no       
       LI_SEQ = 1.
FOR EACH PRODUCT WHERE PRODUCT.ULProduct NO-LOCK,
    EACH POLCOM  WHERE POLCOM.PRODUCT = PRODUCT.PRODUCT
                   AND POLCOM.REC_TYPE = "1" 
                   AND index("ILA",POLCOM.STATUS_CODE) > 0 NO-LOCK,
    EACH SMAALP  WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
    ASSIGN LC_RATETBL   = ""
           LD_LOADRATE  = 0
           LD_MinDthSAR = 0.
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
           cFundsList = ENTRY(3, SMAALP.PRMFND, "|")
           cFundsPct  = ENTRY(4, SMAALP.PRMFND, "|")
           .
    RUN GET-STR(LC_PRDSTR, LI_STRNO, cAccCur).
    /*********************************/
    FOR EACH ALPINSCVR WHERE alpinscvr.pol_SerNo    = POLCOM.Pol_SerNo NO-LOCK,
        EACH PRODTMPL  WHERE PRODTMPL.PRODUCT        = POLCOM.PRODUCT /*LC_PROD*/
                         AND PRODTMPL.STR_NO         = POLCOM.STR_NO /*Li_FltSeq*/
                         AND PRODTMPL.COVER          = alpinscvr.Cover
                         /*AND PRODTMPL.SAR_FORMULA    = "0" */ NO-LOCK,
        EACH ALPINS    WHERE ALPINS.POL_SERNO = alpinscvr.pol_SerNo
                         AND ALPINS.PIN       = alpinscvr.PIN NO-LOCK,
        EACH COVERAGE OF PRODTMPL NO-LOCK
        break by PRODTMPL.Order:
        IF lookup(PRODTMPL.COVER,"DTHGC," + LC_invcode) > 0 THEN NEXT.
        
        CREATE T-ALPINSCVR.
        BUFFER-COPY ALPINSCVR TO T-ALPINSCVR
                      ASSIGN T-alpinscvr.CvrOrder  = PRODTMPL.Order
                             T-alpinscvr.cvrDesc   = coverage.Eng_desc
                             T-alpinscvr.GENDER    = ALPINS.Gender
                             T-alpinscvr.DOBIRTH   = ALPINS.InsDob
                             T-alpinscvr.INSAGE    = 0
                             T-alpinscvr.PROF_CODE = ALPINS.Prof_code
                             T-ALPINSCVR.CVRRATE   = 0.
        RUN lib\Get-Age.p (T-alpinscvr.DOBIRTH, PD_DATE, LC_AGECMP, OUTPUT T-alpinscvr.INSAGE).
    END.
    /*********************************/
    ASSIGN cAccountNo = TRIM(LC_PROD) + "/" + TRIM(STRING(LI_POLNO)).
    FIND FIRST T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = LI_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-ALPINSCVR THEN NEXT.
    RUN SetFunds.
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
LD_TOTAL = 0.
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
                    T-ORDTRN.Acc_Key        = cAccountNo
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
    IF LD_TOTAL = 0 THEN do:
        RETURN "".
    END.
    /*****************************/
    ASSIGN LD_SAR       = 0
           LD_YrSAR     = 0
           ld_dth       = 0
           ld_acc       = 0
           LD_dSAR      = 0
           LD_dYrSAR    = 0
           LD_aSAR      = 0
           LD_aYrSAR    = 0
           .
    FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = LI_SERNO:
        IF T-ALPINSCVR.COVER = "DEATH" THEN DO:
           ASSIGN ld_dth       = 0
                  LD_dSAR      = 0.
           run lib\getqxrat.p("1",LC_RATETBL,T-ALPINSCVR.INSAge,T-ALPINSCVR.GENDER,1,OUTPUT Ld_dth).
           ASSIGN ld_dth = ld_dth * (1 + (LD_LOADRATE / 100))    
                  ld_dth = ld_dth * (1 + T-alpinscvr.CvrSubr   / 100)
                  ld_dth = ld_dth + (if  LI_Polyr <= T-alpinscvr.Add_Subryr then T-alpinscvr.Add_Subr else 0).
           ASSIGN LC_FREQ = ENTRY(1,SMAALP.KSRPARAM,"|")
                  LD_PRM  = DEC(ENTRY(2,SMAALP.KSRPARAM,"|"))
                  LI_VAR  = INT(ENTRY(3,SMAALP.KSRPARAM,"|"))
                  LI_TERM = INT(ENTRY(4,SMAALP.KSRPARAM,"|")).

           IF LC_FREQ <> "" AND ld_prm <> 0 THEN
              RUN INSUR\PROD\ADIR\ALP-KSR.P(LC_FREQ,LD_PRM,LI_VAR,POLCOM.INCEPTION, LI_Polyr,POLCOM.NEXT_PREMIUM,LI_TERM,POLCOM.EXPIRY,LI_VarRoundUp,"", OUTPUT LD_dSAR).
           
           ASSIGN T-ALPINSCVR.sumatrisk = LD_dSAR
                  LD_dYrSAR = ROUND(LD_dSAR * (LD_DTH / 1000),2)
                  LD_dSAR   = ROUND(LD_dSAR * (LD_DTH / 1000) / 12,2).
           ASSIGN LD_SAR       = LD_SAR + LD_dSAR
                  LD_YrSAR     = LD_YrSAR + LD_dYrSAR.
           ASSIGN T-ALPINSCVR.CVRRATE = LD_DTH
                  T-ALPINSCVR.FqSar   = LD_dSAR
                  T-ALPINSCVR.YrSar   = LD_dYrSAR.
        END.
        IF T-ALPINSCVR.COVER = "A-DTH" THEN DO:
            ld_acc       = 0.
            ASSIGN LC_WORK = "1".
            FIND PROFESSION WHERE PROFESSION.PROF_CODE = T-ALPINSCVR.PROF_CODE NO-LOCK NO-ERROR.
            IF AVAILABLE PROFESSION AND INDEX("1234",PROFESSION.ACCKTG) > 0 THEN DO:
               LC_WORK = PROFESSION.ACCKTG.
            END.
            CASE LC_WORK:
               WHEN "1" THEN ASSIGN Ld_acc = LD_AccRatC1.
               WHEN "2" THEN ASSIGN Ld_acc = LD_AccRatC2.
               WHEN "3" THEN ASSIGN Ld_acc = LD_AccRatC3.
               WHEN "4" THEN ASSIGN Ld_acc = LD_AccRatC4.
            END.  
            ASSIGN ld_acc = ld_acc * (1 + T-alpinscvr.CvrSubr   / 100)
                   ld_acc = ld_acc + (if  LI_Polyr <= T-alpinscvr.Add_Subryr then T-alpinscvr.Add_Subr else 0).
            ASSIGN LD_aSAR   = T-ALPINSCVR.SI_AMT
                   LD_aYrSAR = ROUND(LD_aSAR * (LD_acc / 1000),2)
                   LD_aSAR   = ROUND(LD_aSAR * (LD_acc / 1000) / 12,2).
           ASSIGN LD_SAR       = LD_SAR + LD_aSAR
                  LD_YrSAR     = LD_YrSAR + LD_aYrSAR.
           ASSIGN T-ALPINSCVR.CVRRATE = LD_acc
                  T-ALPINSCVR.FqSar   = LD_aSAR
                  T-ALPINSCVR.YrSar   = LD_aYrSAR.
        END.
    END.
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
           H-ORDTRN.SARYR          = LD_YrSAR * Li_FactorSAR
           H-ORDTRN.OrdTrn_Status  = "P".
    IF LD_YrSAR * Li_FactorSAR > LD_TOTAL THEN ASSIGN H-ORDTRN.ReferCode = "RP"
                                                      LL_risk = yes.
    
    IF H-ORDTRN.localpct < LI_MinLF THEN ASSIGN H-ORDTRN.ReferCode = H-ORDTRN.ReferCode + " LF"
                                                LL_Local = yes. 
    
    IF LD_SAR <> 0 THEN DO:
        assign ld_work = 0
               LD_PCT  = 0
               LD_MAX  = 0
               LC_FD   = "".
        FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN      = LI_ACCPIN
                            AND T-ORDTRN.Acc_Key  = cAccountNo,
            EACH PRODFUND WHERE PRODFUND.PRODUCT  = LC_PRDSTR 
                            AND PRODFUND.STR_NO   = LI_STRNO
                            AND PRODFUND.FUNDCODE = T-ORDTRN.FUNDCODE NO-LOCK:
            ASSIGN T-ORDTRN.OrdTrn_ComRate = ROUND(T-ORDTRN.Ordtrn_br_value / LD_TOTAL * 100,2)
                   T-ORDTRN.OrdTrn_Fees    = round(LD_SAR * T-ORDTRN.Ordtrn_br_value / LD_TOTAL,2)
                   LD_WORK = LD_WORK + T-ORDTRN.OrdTrn_Fees
                   LD_PCT = LD_PCT + T-ORDTRN.OrdTrn_ComRate.
            IF LD_MAX < T-ORDTRN.OrdTrn_Fees THEN ASSIGN LD_MAX = T-ORDTRN.OrdTrn_Fees
                                                         LC_FD  = T-ORDTRN.FUNDCODE.
        END.
        FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN      = LI_ACCPIN
                            AND T-ORDTRN.Acc_Key  = cAccountNo,
            EACH PRODFUND WHERE PRODFUND.PRODUCT  = LC_PRDSTR 
                            AND PRODFUND.STR_NO   = LI_STRNO
                            AND PRODFUND.FUNDCODE = T-ORDTRN.FUNDCODE NO-LOCK:
            IF T-ORDTRN.FUNDCODE = LC_FD THEN DO:
               IF LD_WORK <> LD_SAR THEN T-ORDTRN.OrdTrn_Fees = T-ORDTRN.OrdTrn_Fees + (LD_SAR - LD_WORK).
               IF LD_PCT <> 100 THEN T-ORDTRN.OrdTrn_ComRate = T-ORDTRN.OrdTrn_ComRate + (100 - LD_PCT).
            END.
            RUN GETCURRATE(cAccCur,T-ORDTRN.Acc_CurCode,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec).
            T-ORDTRN.OrdTrn_Value  = ROUND(T-ORDTRN.OrdTrn_Fees * Ld_Currate ,Li_adec).
            IF T-ORDTRN.OrdTrn_Amtoday - T-ORDTRN.OrdTrn_Value <= T-ORDTRN.MinbalValue then do:
               ASSIGN T-ORDTRN.ReferCode = " *"
                      LL_alert = yes.
            END.
        END.
    END.
    ELSE DO:
        FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN      = LI_ACCPIN
                            AND T-ORDTRN.Acc_Key  = cAccountNo,
            EACH PRODFUND WHERE PRODFUND.PRODUCT  = LC_PRDSTR 
                            AND PRODFUND.STR_NO   = LI_STRNO
                            AND PRODFUND.FUNDCODE = T-ORDTRN.FUNDCODE NO-LOCK:
            IF T-ORDTRN.OrdTrn_Amtoday  <= T-ORDTRN.MinbalValue then do:
               ASSIGN T-ORDTRN.ReferCode = " *"
                      LL_alert = yes.
            END.
        END.
    END.
    FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN      = LI_ACCPIN
                        AND T-ORDTRN.Acc_Key  = cAccountNo
                        AND T-ORDTRN.FUNDTYPE = "3"
                        AND T-ORDTRN.OrdTrn_Value <> 0:
       dBalValue = T-ORDTRN.OrdTrn_Value.
       LD_WORK = dBalValue.
       LOOP-SAME:
       FOR EACH BT-ORDTRN WHERE BT-ORDTRN.PIN      = LI_ACCPIN
                            AND BT-ORDTRN.Acc_Key  = cAccountNo
                            AND BT-ORDTRN.FUNDTYPE = "1"
                            AND BT-ORDTRN.Acc_CurCode = T-ORDTRN.Acc_CurCode:
           IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value - LD_WORK > 0 THEN DO:
              ASSIGN BT-ORDTRN.OrdTrn_Value = BT-ORDTRN.OrdTrn_Value + LD_WORK
                     LD_WORK = 0
                     T-ORDTRN.OrdTrn_Value = 0.
              IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value <= BT-ORDTRN.MinbalValue then do:
                 ASSIGN BT-ORDTRN.ReferCode = " *"
                        LL_alert = yes.
              END.
              LEAVE LOOP-SAME.
           END.
       END.
       IF LD_WORK > 0 THEN DO:
          LOOP-DIFF:
          FOR EACH BT-ORDTRN WHERE BT-ORDTRN.PIN      = LI_ACCPIN
                               AND BT-ORDTRN.Acc_Key  = cAccountNo
                               AND BT-ORDTRN.FUNDTYPE = "1"
                               AND BT-ORDTRN.Acc_CurCode <> T-ORDTRN.Acc_CurCode
              BREAK BY BT-ORDTRN.Acc_CurCode:
              IF FIRST-OF(BT-ORDTRN.Acc_CurCode) THEN DO:
                 RUN GETCURRATE(T-ORDTRN.Acc_CurCode,BT-ORDTRN.Acc_CurCode,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec).
              END.
              LD_WORK  = ROUND(dBalValue * Ld_Currate ,Li_adec).
              IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value - LD_WORK > 0 THEN DO:
                 ASSIGN BT-ORDTRN.OrdTrn_Value = BT-ORDTRN.OrdTrn_Value + LD_WORK
                        LD_WORK = 0
                        T-ORDTRN.OrdTrn_Value = 0.
                 IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value <= BT-ORDTRN.MinbalValue then do:
                    ASSIGN BT-ORDTRN.ReferCode = " *"
                           LL_alert = yes.
                 END.
                 LEAVE LOOP-DIFF.
              END.
          END.
       END.
       IF LD_WORK > 0 THEN DO:
          LD_WORK = dBalValue.
          LOOP-FSAME:
          FOR EACH BT-ORDTRN WHERE BT-ORDTRN.PIN      = LI_ACCPIN
                               AND BT-ORDTRN.Acc_Key  = cAccountNo
                               AND BT-ORDTRN.FUNDTYPE = "2"
                               AND BT-ORDTRN.Acc_CurCode = T-ORDTRN.Acc_CurCode:
              IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value - LD_WORK > 0 THEN DO:
                 ASSIGN BT-ORDTRN.OrdTrn_Value = BT-ORDTRN.OrdTrn_Value + LD_WORK
                        LD_WORK = 0
                        T-ORDTRN.OrdTrn_Value = 0.
                 IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value <= BT-ORDTRN.MinbalValue then do:
                    ASSIGN BT-ORDTRN.ReferCode = " *"
                           LL_alert = yes.
                 END.
                 LEAVE LOOP-FSAME.
              END.
          END.
       END.
       IF LD_WORK > 0 THEN DO:
          LOOP-FDIFF:
          FOR EACH BT-ORDTRN WHERE BT-ORDTRN.PIN      = LI_ACCPIN
                               AND BT-ORDTRN.Acc_Key  = cAccountNo
                               AND BT-ORDTRN.FUNDTYPE = "2"
                               AND BT-ORDTRN.Acc_CurCode <> T-ORDTRN.Acc_CurCode
              BREAK BY BT-ORDTRN.Acc_CurCode:
              IF FIRST-OF(BT-ORDTRN.Acc_CurCode) THEN DO:
                 RUN GETCURRATE(T-ORDTRN.Acc_CurCode,BT-ORDTRN.Acc_CurCode,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec).
              END.
              LD_WORK  = ROUND(dBalValue * Ld_Currate ,Li_adec).
              IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value - LD_WORK > 0 THEN DO:
                 ASSIGN BT-ORDTRN.OrdTrn_Value = BT-ORDTRN.OrdTrn_Value + LD_WORK
                        LD_WORK = 0
                        T-ORDTRN.OrdTrn_Value = 0.
                 IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value <= BT-ORDTRN.MinbalValue then do:
                    ASSIGN BT-ORDTRN.ReferCode = " *"
                           LL_alert = yes.
                 END.
                 LEAVE LOOP-FDIFF.
              END.
          END.
       END.
       IF LD_WORK > 0 THEN DO:
          LD_WORK = dBalValue.
          RUN GETCURRATE(T-ORDTRN.Acc_CurCode,T-ORDTRN.Acc_CurCode,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec1).
          LOOP-PROFILE:
          DO LI_WORK = 1 TO NUM-ENTRIES(cFundsList):
             FIND BT-ORDTRN WHERE BT-ORDTRN.PIN      = LI_ACCPIN
                              AND BT-ORDTRN.Acc_Key  = cAccountNo
                              AND BT-ORDTRN.FUNDCODE = ENTRY(LI_WORK,cFundsList) NO-LOCK NO-ERROR.
             IF AVAILABLE BT-ORDTRN THEN DO:
                RUN GETCURRATE(T-ORDTRN.Acc_CurCode,BT-ORDTRN.Acc_CurCode,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec).
                LD_SHARE = ROUND(LD_WORK * DEC(ENTRY(LI_WORK,cFundsPct)) / 100,Li_adec1).
                IF T-ORDTRN.Acc_CurCode <> BT-ORDTRN.Acc_CurCode THEN DO:
                   LD_SHARE  = ROUND(LD_SHARE * Ld_Currate ,Li_adec).
                END.
                ASSIGN BT-ORDTRN.OrdTrn_Value = BT-ORDTRN.OrdTrn_Value + LD_SHARE.
                IF BT-ORDTRN.OrdTrn_Amtoday - BT-ORDTRN.OrdTrn_Value <= BT-ORDTRN.MinbalValue then do:
                   ASSIGN BT-ORDTRN.ReferCode = " *"
                          LL_alert = yes.
                END.
             END.
          END.
          ASSIGN T-ORDTRN.OrdTrn_Value = 0
                 LD_WORK = 0.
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
                        AND SEMA-CODE.CODE     = "RISKPREMIUM"
                      EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SEMA-CODE THEN DO:
          IF LOCKED SEMA-CODE THEN UNDO, RETRY.
          ELSE RETURN "ERROR".
       END.
       ASSIGN SEMA-CODE.ENG_FULL = STRING(MONTH(PD_DATE)) + "/" + STRING(YEAR(PD_DATE)).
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

