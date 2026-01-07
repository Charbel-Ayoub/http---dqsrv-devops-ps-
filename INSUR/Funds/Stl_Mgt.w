&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B_CURRENCY FOR CURRENCY.
DEFINE BUFFER B_ORDTRN FOR ORDTRN.
DEFINE BUFFER FEE_DET FOR ORDDET.
DEFINE BUFFER RI_DET FOR ORDDET.
DEFINE BUFFER S-PERSONS FOR PERSONS.
DEFINE TEMP-TABLE T-ORDMFEE NO-UNDO LIKE ORDMFEE.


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

&SCOPED-DEFINE MODULE           MgtStl
&SCOPED-DEFINE MAIN-TABLE       ORDMFEE
&SCOPED-DEFINE MAIN-KEY         ORDMFEE.MgtDATE
&SCOPED-DEFINE MAIN-BY-1        

&SCOPED-DEFINE MAIN-LOG         STRING(ORDMFEE.MgtDATE)

&SCOPED-DEFINE MAIN-WHERE       where ORDMFEE.Fee_Fiscal  = ORDHDR.FISCAL_YEAR ~
                                  AND ORDMFEE.Fee_Station = ORDHDR.Station_no ~
                                  AND ORDMFEE.Fee_No      = ORDHDR.Order_no    NO-LOCK, ~
                                EACH ORDTRN WHERE ORDTRN.OrdTrn_Fiscal  = ORDMFEE.Ord_Fiscal ~
                                              AND ORDTRN.OrdTrn_Station = ORDMFEE.Ord_Station ~
                                              AND ORDTRN.OrdTrn_No      = ORDMFEE.Ord_No ~
                                              AND ORDTRN.OrdTrn_Seq     = ORDMFEE.Ord_Seq NO-LOCK, ~
                                EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode  NO-LOCK, ~
                                EACH PERSONS OF ORDTRN NO-LOCK, ~
                                EACH CURRENCY OF FUNDS
&SCOPED-DEFINE MAIN-WHERE-2     where ORDMFEE.RI_Fiscal  = ORDHDR.FISCAL_YEAR ~
                                  AND ORDMFEE.RI_Station = ORDHDR.Station_no ~
                                  AND ORDMFEE.RI_No      = ORDHDR.Order_no    NO-LOCK, ~
                                EACH ORDTRN WHERE ORDTRN.OrdTrn_Fiscal = ORDMFEE.Ord_Fiscal ~
                                                  AND ORDTRN.OrdTrn_Station = ORDMFEE.Ord_Station ~
                                                  AND ORDTRN.OrdTrn_No = ORDMFEE.Ord_No ~
                                                  AND ORDTRN.OrdTrn_Seq = ORDMFEE.Ord_Seq NO-LOCK, ~
                                EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode  NO-LOCK, ~
                                EACH PERSONS OF ORDTRN, ~
                                EACH CURRENCY OF FUNDS 
&SCOPED-DEFINE MAIN-WHERE-3     where ORDMFEE.MF_Fiscal  = ORDHDR.FISCAL_YEAR ~
                                  AND ORDMFEE.MF_Station = ORDHDR.Station_no ~
                                  AND ORDMFEE.MF_No      = ORDHDR.Order_no    NO-LOCK, ~
                                EACH ORDTRN WHERE ORDTRN.OrdTrn_Fiscal = ORDMFEE.Ord_Fiscal ~
                                                  AND ORDTRN.OrdTrn_Station = ORDMFEE.Ord_Station ~
                                                  AND ORDTRN.OrdTrn_No = ORDMFEE.Ord_No ~
                                                  AND ORDTRN.OrdTrn_Seq = ORDMFEE.Ord_Seq NO-LOCK, ~
                                EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode  NO-LOCK, ~
                                EACH PERSONS OF ORDTRN, ~
                                EACH CURRENCY OF FUNDS 
&SCOPED-DEFINE MAIN-WHERE-0     where ORDMFEE.Fee_Fiscal  = "" NO-LOCK, ~
                                EACH ORDTRN WHERE ORDTRN.OrdTrn_Fiscal = ORDMFEE.Ord_Fiscal ~
                                                  AND ORDTRN.OrdTrn_Station = ORDMFEE.Ord_Station ~
                                                  AND ORDTRN.OrdTrn_No = ORDMFEE.Ord_No ~
                                                  AND ORDTRN.OrdTrn_Seq = ORDMFEE.Ord_Seq NO-LOCK, ~
                                EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode  NO-LOCK, ~
                                EACH PERSONS OF ORDTRN NO-LOCK, ~
                                EACH CURRENCY OF FUNDS

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          ORDMFEE.ORD_FISCAL
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL            */
&SCOPED-DEFINE M-DEL-MSG         "Proceed with DELETE"
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE PAGE_WIDTH   150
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
DEF VAR LD_LstPcss  as date no-undo.
DEF VAR LI_SEQ      AS INT  NO-UNDO.
DEF VAR LD_FEES     AS DEC  NO-UNDO.
DEF VAR LD_com      AS DEC  NO-UNDO.
DEF VAR LD_RFEES    AS DEC  NO-UNDO.
DEF VAR LI_yr_nod   AS INT  NO-UNDO.
DEF VAR LC_FilesLoc AS CHAR NO-UNDO.
DEF VAR LL_pCom     AS LOG  NO-UNDO.
DEF VAR LL_pRi      AS LOG  NO-UNDO.
DEF BUFFER SEMA-CODE FOR CODES.

DEF VAR LC_PROD     AS CHAR NO-UNDO.
DEF VAR LC_PRDSTR   AS CHAR NO-UNDO.
DEF VAR LI_STRNO    AS INT  NO-UNDO.
DEF VAR LI_SERNO    AS INT  NO-UNDO.
DEF VAR LI_POLNO    AS INT  NO-UNDO.
DEF VAR LI_ACCPIN   AS INT  NO-UNDO.
DEF VAR LL_prepare  AS LOG  NO-UNDO.
DEF VAR LL_alert    AS LOG  NO-UNDO.

DEF BUFFER B-ORDTRN FOR ORDTRN.
DEF TEMP-TABLE T-COM NO-UNDO
    FIELDS PIN          LIKE PERSONS.PIN
    FIELDS Agt_Code     LIKE AGENTS.AGT_CODE
    FIELDS IntrodAgt    LIKE AGENTS.AGT_CODE
    FIELDS PRODUCT      LIKE PRODUCT.PRODUCT
    FIELDS CUR_CODE     LIKE CURRENCY.CUR_CODE
    FIELDS TOT_AMT      AS DEC
    FIELDS COM_RATE     AS DEC
    FIELDS COM_AMT      AS DEC
  INDEX T-COM PIN AGT_CODE IntrodAgt PRODUCT Cur_code.

DEF STREAM R-STREAM.
{incl\getprog.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME HDR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ORDHDR CODES S-PERSONS ORDMFEE ORDTRN FUNDS ~
PERSONS CURRENCY B_ORDTRN B_CURRENCY

/* Definitions for BROWSE HDR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-HDR-BRW ORDHDR.PIN ORDHDR.Acc_Key ~
CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HDR-BRW 
&Scoped-define QUERY-STRING-HDR-BRW FOR EACH ORDHDR ~
      WHERE ORDHDR.Order_Date = F_DATE and  ~
ORDHDR.Trns_Type = "2" and ~
ORDHDR.ACC_CurCode <> "" NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDER_STATUS" ~
AND CODES.Code = ORDHDR.OrdHdr_Status NO-LOCK, ~
      FIRST S-PERSONS WHERE S-PERSONS.PIN = ORDHDR.PIN OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-HDR-BRW OPEN QUERY HDR-BRW FOR EACH ORDHDR ~
      WHERE ORDHDR.Order_Date = F_DATE and  ~
ORDHDR.Trns_Type = "2" and ~
ORDHDR.ACC_CurCode <> "" NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDER_STATUS" ~
AND CODES.Code = ORDHDR.OrdHdr_Status NO-LOCK, ~
      FIRST S-PERSONS WHERE S-PERSONS.PIN = ORDHDR.PIN OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HDR-BRW ORDHDR CODES S-PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HDR-BRW ORDHDR
&Scoped-define SECOND-TABLE-IN-QUERY-HDR-BRW CODES
&Scoped-define THIRD-TABLE-IN-QUERY-HDR-BRW S-PERSONS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ORDTRN.FundCode ORDTRN.PIN ~
ORDTRN.Acc_Key ORDMFEE.Agt_Code ORDMFEE.IntrodAgt CURRENCY.Cur_Short ~
ORDMFEE.Mgt_Unit ORDMFEE.Mgt_ComRate ORDMFEE.Ri_Unit 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ORDMFEE ~
      WHERE ORDMFEE.MgtDATE = F_DATE NO-LOCK, ~
      EACH ORDTRN WHERE ORDTRN.OrdTrn_Fiscal = ORDMFEE.Ord_Fiscal ~
AND ORDTRN.OrdTrn_Station = ORDMFEE.Ord_Station ~
AND ORDTRN.OrdTrn_No = ORDMFEE.Ord_No ~
AND ORDTRN.OrdTrn_Seq = ORDMFEE.Ord_Seq NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK, ~
      EACH PERSONS OF ORDTRN NO-LOCK, ~
      EACH CURRENCY OF FUNDS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ORDMFEE ~
      WHERE ORDMFEE.MgtDATE = F_DATE NO-LOCK, ~
      EACH ORDTRN WHERE ORDTRN.OrdTrn_Fiscal = ORDMFEE.Ord_Fiscal ~
AND ORDTRN.OrdTrn_Station = ORDMFEE.Ord_Station ~
AND ORDTRN.OrdTrn_No = ORDMFEE.Ord_No ~
AND ORDTRN.OrdTrn_Seq = ORDMFEE.Ord_Seq NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK, ~
      EACH PERSONS OF ORDTRN NO-LOCK, ~
      EACH CURRENCY OF FUNDS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ORDMFEE ORDTRN FUNDS PERSONS ~
CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ORDMFEE
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW ORDTRN
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW FUNDS
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW PERSONS
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for BROWSE TRN-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-TRN-BRW B_ORDTRN.FundCode ~
B_CURRENCY.Cur_Short ABSOLUTE (B_ORDTRN.OrdTrn_Unit) ~
ABSOLUTE (B_ORDTRN.OrdTrn_Value) ~
B_ORDTRN.OrdTrn_Value / B_ORDTRN.OrdTrn_Unit 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TRN-BRW 
&Scoped-define QUERY-STRING-TRN-BRW FOR EACH B_ORDTRN ~
      WHERE B_ORDTRN.Fiscal_Year = ORDHDR.FISCAL_YEAR AND  ~
B_ORDTRN.Station_No  = ORDHDR.Station_no and  ~
B_ORDTRN.Order_No    = ordhdr.Order_no and  ~
B_ORDTRN.OrdTrn_Seq  = 1 NO-LOCK, ~
      EACH B_CURRENCY WHERE B_CURRENCY.Cur_Code = B_ORDTRN.Acc_CurCode NO-LOCK
&Scoped-define OPEN-QUERY-TRN-BRW OPEN QUERY TRN-BRW FOR EACH B_ORDTRN ~
      WHERE B_ORDTRN.Fiscal_Year = ORDHDR.FISCAL_YEAR AND  ~
B_ORDTRN.Station_No  = ORDHDR.Station_no and  ~
B_ORDTRN.Order_No    = ordhdr.Order_no and  ~
B_ORDTRN.OrdTrn_Seq  = 1 NO-LOCK, ~
      EACH B_CURRENCY WHERE B_CURRENCY.Cur_Code = B_ORDTRN.Acc_CurCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-TRN-BRW B_ORDTRN B_CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-TRN-BRW B_ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-TRN-BRW B_CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ORDMFEE.Ord_Fiscal 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ORDMFEE.Ord_Fiscal 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-UPDATE-FRAME ORDMFEE
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-UPDATE-FRAME ORDMFEE
&Scoped-define QUERY-STRING-MAIN-UPDATE-FRAME FOR EACH ORDMFEE SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-UPDATE-FRAME OPEN QUERY MAIN-UPDATE-FRAME FOR EACH ORDMFEE SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-UPDATE-FRAME ORDMFEE
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-UPDATE-FRAME ORDMFEE


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done F_DATE HDR-BRW TRN-BRW Bn_ProcessRI Bn_ProcessCOM ~
Bn_MgtPrint MAIN-BRW Bn_FundBalance Bn_FundStatement 
&Scoped-Define DISPLAYED-OBJECTS F_DATE F_DISPL F_name F_fund 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_FundBalance 
     LABEL "Account Balance..." 
     SIZE 23 BY 1.1
     FONT 4.

DEFINE BUTTON Bn_FundStatement 
     LABEL "Account Statement..." 
     SIZE 23 BY 1.1
     FONT 4.

DEFINE BUTTON Bn_MgtPrint 
     LABEL "Print ..." 
     SIZE 12.4 BY 1.1
     FONT 4.

DEFINE BUTTON Bn_ProcessCOM 
     LABEL "Process Commission" 
     SIZE 24.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ProcessRI 
     LABEL "Process R/I Cession" 
     SIZE 23.4 BY 1.14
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

DEFINE VARIABLE cSource AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 50.4 BY .62 TOOLTIP "Source of Business"
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_DATE AS DATE FORMAT "99/99/9999":U 
     LABEL "Process Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_DISPL AS CHARACTER FORMAT " X(60)":U 
      VIEW-AS TEXT 
     SIZE 50.2 BY .76
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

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

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-159
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 128.2 BY 1.86.

DEFINE RECTANGLE RECT-160
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 128.2 BY 1.81.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 128.2 BY 2.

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
DEFINE QUERY HDR-BRW FOR 
      ORDHDR, 
      CODES, 
      S-PERSONS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ORDMFEE, 
      ORDTRN, 
      FUNDS, 
      PERSONS, 
      CURRENCY SCROLLING.

DEFINE QUERY TRN-BRW FOR 
      B_ORDTRN, 
      B_CURRENCY SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      ORDMFEE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HDR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HDR-BRW MAIN-WIN _STRUCTURED
  QUERY HDR-BRW NO-LOCK DISPLAY
      ORDHDR.PIN COLUMN-LABEL "Source" FORMAT ">>>>>>>9":U WIDTH 10
      ORDHDR.Acc_Key FORMAT "X(20)":U WIDTH 20.4
      CODES.Eng_Full COLUMN-LABEL "Status" FORMAT "X(15)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 51.4 BY 5.05
         FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ORDTRN.FundCode COLUMN-LABEL "F/I" FORMAT "X(14)":U WIDTH 18.8
      ORDTRN.PIN COLUMN-LABEL "Pin" FORMAT ">>>>>>>9":U WIDTH 10
      ORDTRN.Acc_Key FORMAT "X(20)":U
      ORDMFEE.Agt_Code COLUMN-LABEL "Agent" FORMAT "x(6)":U WIDTH 7
      ORDMFEE.IntrodAgt COLUMN-LABEL "Introd" FORMAT "X(6)":U WIDTH 7
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(7)":U
      ORDMFEE.Mgt_Unit COLUMN-LABEL "Fees Units" FORMAT "->>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 18 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      ORDMFEE.Mgt_ComRate COLUMN-LABEL "Com." FORMAT ">>9.99 %":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      ORDMFEE.Ri_Unit FORMAT "->>>,>>>,>>9.9<<<<<<<<<":U WIDTH 20.2
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 128.2 BY 11.33
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 EXPANDABLE.

DEFINE BROWSE TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TRN-BRW MAIN-WIN _STRUCTURED
  QUERY TRN-BRW NO-LOCK DISPLAY
      B_ORDTRN.FundCode COLUMN-LABEL "F/I" FORMAT "X(12)":U
      B_CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)":U
      ABSOLUTE (B_ORDTRN.OrdTrn_Unit) COLUMN-LABEL "Units" FORMAT "->>>,>>>,>>9.9<<<<<":U
            WIDTH 18
      ABSOLUTE (B_ORDTRN.OrdTrn_Value) COLUMN-LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 16.8
      B_ORDTRN.OrdTrn_Value / B_ORDTRN.OrdTrn_Unit COLUMN-LABEL "Rate" FORMAT "->>>,>>9.9<<<<<":U
            WIDTH 14.8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 75.2 BY 5.05
         FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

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

DEFINE FRAME MAIN-UPDATE-FRAME
     ORDMFEE.Ord_Fiscal AT ROW 2 COL 31 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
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

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.57 COL 3.4 HELP
          "View Selected Record"
     B_Add AT ROW 1.57 COL 9 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.57 COL 14.6 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.57 COL 20.2 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.57 COL 107 HELP
          "Change Order"
     B_Reports AT ROW 1.57 COL 112.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 118.2 HELP
          "Help"
     Btn_Done AT ROW 1.57 COL 123.8 HELP
          "Exit this Process"
     F_DATE AT ROW 1.71 COL 53.4 COLON-ALIGNED
     HDR-BRW AT ROW 3.33 COL 2.4 HELP
          "Source of Business Accounts"
     TRN-BRW AT ROW 3.33 COL 55.4 HELP
          "Orders Placed"
     Bn_ProcessRI AT ROW 8.81 COL 74.4 HELP
          "Process R/I Fees"
     Bn_ProcessCOM AT ROW 8.81 COL 103.2 HELP
          "Process Managment Fees Commission"
     Bn_MgtPrint AT ROW 8.86 COL 55.4 HELP
          "Print Mgt Fees Reports"
     MAIN-BRW AT ROW 10.43 COL 2.4 HELP
          "Management Fees and R/I Premiums"
     Bn_FundBalance AT ROW 22.33 COL 82 HELP
          "Fund Balance"
     Bn_FundStatement AT ROW 22.33 COL 106.2 HELP
          "Fund Statement of Account"
     ORDER-FILL AT ROW 4.24 COL 60.2 COLON-ALIGNED NO-LABEL
     F_DISPL AT ROW 9 COL 1.4 COLON-ALIGNED NO-LABEL
     cSource AT ROW 9.1 COL 1.2 COLON-ALIGNED NO-LABEL
     F_name AT ROW 22.19 COL 12.4 COLON-ALIGNED
     F_fund AT ROW 22.91 COL 12.4 COLON-ALIGNED
     RECT-160 AT ROW 21.95 COL 2.4
     RECT-159 AT ROW 8.48 COL 2.4
     TOOLBAR-RECT AT ROW 1.19 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.4 BY 23
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B_CURRENCY B "?" ? ims CURRENCY
      TABLE: B_ORDTRN B "?" ? ims ORDTRN
      TABLE: FEE_DET B "?" ? ims ORDDET
      TABLE: RI_DET B "?" ? ims ORDDET
      TABLE: S-PERSONS B "?" ? ims PERSONS
      TABLE: T-ORDMFEE T "?" NO-UNDO ims ORDMFEE
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Managment Fees Settlement"
         COLUMN             = 19.8
         ROW                = 2.33
         HEIGHT             = 23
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
/* BROWSE-TAB HDR-BRW F_DATE MAIN-FRAME */
/* BROWSE-TAB TRN-BRW HDR-BRW MAIN-FRAME */
/* BROWSE-TAB MAIN-BRW Bn_MgtPrint MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR FILL-IN cSource IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cSource:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN F_DISPL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_fund IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_name IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-159 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-160 IN FRAME MAIN-FRAME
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HDR-BRW
/* Query rebuild information for BROWSE HDR-BRW
     _TblList          = "ims.ORDHDR,ims.CODES WHERE ims.ORDHDR ...,S-PERSONS WHERE ims.ORDHDR ... ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",, FIRST OUTER"
     _Where[1]         = "ORDHDR.Order_Date = F_DATE and 
ORDHDR.Trns_Type = ""2"" and
ORDHDR.ACC_CurCode <> """""
     _JoinCode[2]      = "CODES.Tbl_Name = ""ORDER_STATUS""
AND CODES.Code = ORDHDR.OrdHdr_Status"
     _JoinCode[3]      = "S-PERSONS.PIN = ORDHDR.PIN"
     _FldNameList[1]   > ims.ORDHDR.PIN
"ORDHDR.PIN" "Source" ? "integer" ? ? ? ? ? ? no ? no no "10" yes no no "U" "" ""
     _FldNameList[2]   > ims.ORDHDR.Acc_Key
"ORDHDR.Acc_Key" ? ? "character" ? ? ? ? ? ? no ? no no "20.4" yes no no "U" "" ""
     _FldNameList[3]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Status" "X(15)" "character" ? ? ? ? ? ? no "" no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE HDR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ORDMFEE,ims.ORDTRN WHERE ims.ORDMFEE ...,ims.FUNDS WHERE ims.ORDTRN ...,ims.PERSONS OF ims.ORDTRN,ims.CURRENCY OF ims.FUNDS"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,,"
     _Where[1]         = "ORDMFEE.MgtDATE = F_DATE"
     _JoinCode[2]      = "ORDTRN.OrdTrn_Fiscal = ORDMFEE.Ord_Fiscal
AND ORDTRN.OrdTrn_Station = ORDMFEE.Ord_Station
AND ORDTRN.OrdTrn_No = ORDMFEE.Ord_No
AND ORDTRN.OrdTrn_Seq = ORDMFEE.Ord_Seq"
     _JoinCode[3]      = "FUNDS.FundCode = ORDTRN.FundCode"
     _FldNameList[1]   > ims.ORDTRN.FundCode
"ORDTRN.FundCode" "F/I" "X(14)" "character" ? ? ? ? ? ? no ? no no "18.8" yes no no "U" "" ""
     _FldNameList[2]   > ims.ORDTRN.PIN
"ORDTRN.PIN" "Pin" ? "integer" ? ? ? ? ? ? no ? no no "10" yes no no "U" "" ""
     _FldNameList[3]   = ims.ORDTRN.Acc_Key
     _FldNameList[4]   > ims.ORDMFEE.Agt_Code
"ORDMFEE.Agt_Code" "Agent" "x(6)" "character" ? ? ? ? ? ? no ? no no "7" yes no no "U" "" ""
     _FldNameList[5]   > ims.ORDMFEE.IntrodAgt
"ORDMFEE.IntrodAgt" "Introd" "X(6)" "character" ? ? ? ? ? ? no ? no no "7" yes no no "U" "" ""
     _FldNameList[6]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(7)" "character" ? ? ? ? ? ? no "Currency" no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.ORDMFEE.Mgt_Unit
"ORDMFEE.Mgt_Unit" "Fees Units" ? "decimal" ? 4 ? 15 1 ? no ? no no "18" yes no no "U" "" ""
     _FldNameList[8]   > ims.ORDMFEE.Mgt_ComRate
"ORDMFEE.Mgt_ComRate" "Com." ">>9.99 %" "decimal" ? 4 ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.ORDMFEE.Ri_Unit
"ORDMFEE.Ri_Unit" ? ? "decimal" ? 4 ? 15 1 ? no ? no no "20.2" yes no no "U" "" ""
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
     _TblList          = "ims.ORDMFEE"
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
     _TblList          = "ims.B_ORDTRN,ims.B_CURRENCY WHERE ims.B_ORDTRN ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "B_ORDTRN.Fiscal_Year = ORDHDR.FISCAL_YEAR AND 
B_ORDTRN.Station_No  = ORDHDR.Station_no and 
B_ORDTRN.Order_No    = ordhdr.Order_no and 
B_ORDTRN.OrdTrn_Seq  = 1"
     _JoinCode[2]      = "B_CURRENCY.Cur_Code = B_ORDTRN.Acc_CurCode"
     _FldNameList[1]   > Temp-Tables.B_ORDTRN.FundCode
"B_ORDTRN.FundCode" "F/I" "X(12)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.B_CURRENCY.Cur_Short
"B_CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? ? ? ? ? ? no "Currency" no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"ABSOLUTE (B_ORDTRN.OrdTrn_Unit)" "Units" "->>>,>>>,>>9.9<<<<<" ? ? ? ? ? ? ? no ? no no "18" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"ABSOLUTE (B_ORDTRN.OrdTrn_Value)" "Value" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no "16.8" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"B_ORDTRN.OrdTrn_Value / B_ORDTRN.OrdTrn_Unit" "Rate" "->>>,>>9.9<<<<<" ? ? ? ? ? ? ? no ? no no "14.8" yes no no "U" "" ""
     _Query            is NOT OPENED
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


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_ProcessCOM
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ProcessCOM MAIN-WIN
ON CHOOSE OF Bn_ProcessCOM IN FRAME MAIN-FRAME /* Process Commission */
DO:
DO WITH FRAME MAIN-FRAME:
    run lockSema("COM").
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE.
       RETURN NO-APPLY.
    END.
    LL_Work = no.
    MESSAGE "Sure you want to Generate the Managment Fees Commission Process...?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    ASSIGN Bn_ProcessCom:sensitive  = NO
           Bn_MgtPrint:sensitive = NO
           Bn_ProcessRI:sensitive  = NO.
    DISABLE {&list-6}.
    RUN Com_FEES.
    F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "".
    IF RETURN-VALUE = "ERROR" THEN do:
        ENABLE {&list-6}.
        APPLY "ENTRY" TO MAIN-BRW.
        RETURN NO-APPLY.
    END.
    run UpdateSema("Com").
    LL_pCom = TRUE.
    MESSAGE "Commission Process Normaly Terminated".
    APPLY "ENTRY" TO MAIN-BRW.
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ProcessRI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ProcessRI MAIN-WIN
ON CHOOSE OF Bn_ProcessRI IN FRAME MAIN-FRAME /* Process R/I Cession */
DO:
DO WITH FRAME MAIN-FRAME:
    run lockSema("ri").
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE.
       RETURN NO-APPLY.
    END.

    LL_Work = no.
    MESSAGE "Sure you want to Generate the R/I Fees Process...?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    ASSIGN Bn_ProcessCom:sensitive  = NO
           Bn_MgtPrint:sensitive = NO
           Bn_ProcessRi:sensitive  = NO.
    DISABLE {&list-6}.
    RUN RI_FEES.
    F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = "".

    IF RETURN-VALUE = "ERROR" THEN do:
        ENABLE {&list-6}.
        APPLY "ENTRY" TO MAIN-BRW.
        RETURN NO-APPLY.
    END.
    run UpdateSema("ri").
    LL_pRi = TRUE.
    MESSAGE "R/I Process Normaly Terminated".
    APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define SELF-NAME F_DATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_DATE MAIN-WIN
ON LEAVE OF F_DATE IN FRAME MAIN-FRAME /* Process Date */
DO:
  ASSIGN F_DATE NO-ERROR.
  IF F_DATE = ? THEN ASSIGN F_DATE:SCREEN-VALUE = STRING(PD_DATE)
                            F_DATE.
  {&open-query-hdr-brw}
      
  APPLY "VALUE-CHANGED" TO HDR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HDR-BRW
&Scoped-define SELF-NAME HDR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HDR-BRW MAIN-WIN
ON ENTRY OF HDR-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HDR-BRW MAIN-WIN
ON VALUE-CHANGED OF HDR-BRW IN FRAME MAIN-FRAME
DO:
  DO WITH FRAME MAIN-FRAME:
      {&OPEN-QUERY-TRN-BRW}

      IF AVAILABLE S-PERSONS THEN Do:
          cSource = S-PERSONS.FIRSTNAME.
          DISPLAY cSource.
      END.
      ELSE HIDE cSource.

      RUN OPEN_QUERY.
      APPLY "ENTRY" TO MAIN-BRW.
  END.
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TRN-BRW
&Scoped-define SELF-NAME TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW MAIN-WIN
ON ENTRY OF TRN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HDR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{INSUR\FUNDS\Stl_Mgt.msc}                   /* MAIN  Table SPECIAL Code - Void file */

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
   IF NOT AVAILABLE ordtrn THEN RETURN "".
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDbal.w (ordtrn.pin,ordtrn.Acc_key,ordtrn.FundCode).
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
   IF NOT AVAILABLE ordtrn THEN RETURN "".
   ld_sdate = DATE(MONTH(F_DATE),1, YEAR(F_DATE)).
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (ordtrn.PIN,ordtrn.Acc_Key,ordtrn.Fundcode, LD_sDate).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Com_FEES MAIN-WIN 
PROCEDURE Com_FEES :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ORDHDR FOR ORDHDR.
DEF BUFFER B-ORDMFEE FOR ORDMFEE.
DEF VAR LD_UFEES AS DEC   NO-UNDO.
DEF VAR LD_VFEES AS DEC   NO-UNDO.
DEF VAR LD_UCOM  AS DEC   NO-UNDO.
DEF VAR LD_VCOM  AS DEC   NO-UNDO.
DEF VAR LD_RATE  AS DEC   NO-UNDO.
DEF VAR lc_type  AS CHAR  NO-UNDO.
FOR EACH B-ORDHDR   WHERE B-ORDHDR.Order_Date   = F_DATE 
                      and B-ORDHDR.Trns_Type    = "2" 
                      AND B-ORDHDR.ACC_KEY      = "#FA_MGT#"
                      AND B-ORDHDR.ACC_CurCode  <> "" NO-LOCK,
    EACH B-ORDTRN   WHERE B-ORDTRN.Fiscal_Year  = B-ORDHDR.FISCAL_YEAR
                      AND B-ORDTRN.Station_No   = B-ORDHDR.Station_no
                      AND B-ORDTRN.Order_No     = B-ordhdr.Order_no
                      AND B-ORDTRN.OrdTrn_Seq   = 1 NO-LOCK,
    EACH CURRENCY   WHERE CURRENCY.Cur_Code     = B-ORDTRN.Acc_CurCode NO-LOCK,
    EACH B-ORDMFEE  WHERE B-ORDMFEE.Fee_Fiscal  = B-ORDHDR.FISCAL_YEAR
                      AND B-ORDMFEE.Fee_Station = B-ORDHDR.Station_no
                      AND B-ORDMFEE.Fee_No      = B-ORDHDR.Order_no  
                      AND B-ORDMFEE.FUNDCODE    = B-ORDTRN.FUNDCODE NO-LOCK,
    EACH ORDTRN     WHERE ORDTRN.OrdTrn_Fiscal  = B-ORDMFEE.Ord_Fiscal
                      AND ORDTRN.OrdTrn_Station = B-ORDMFEE.Ord_Station
                      AND ORDTRN.OrdTrn_No      = B-ORDMFEE.Ord_No
                      AND ORDTRN.OrdTrn_Seq     = B-ORDMFEE.Ord_Seq NO-LOCK,
    EACH PRODUCT WHERE PRODUCT.PRODUCT = entry(1,ORDTRN.acc_key,"/") NO-LOCK
    BREAK BY B-ORDMFEE.PIN
          BY B-ORDMFEE.Agt_Code
          BY PRODUCT.PRODUCT 
          BY B-ORDMFEE.FUNDCODE:
    IF FIRST-OF(B-ORDMFEE.FUNDCODE) THEN DO:
       ASSIGN LD_UFEES = 0
              LD_Ucom  = 0.
    END.
    F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = ORDTRN.acc_key + " " + ORDTRN.FUNDCODE + " " +
                      STRING(B-ORDMFEE.Mgt_Unit) + " " + STRING(B-ORDMFEE.Mgt_ComRate,">>9.99%").
    ASSIGN LD_UFEES = LD_UFEES + B-ORDMFEE.Mgt_Unit
           LD_Ucom  = LD_Ucom + (B-ORDMFEE.Mgt_Unit * B-ORDMFEE.Mgt_ComRate / 100).

    IF LAST-OF(B-ORDMFEE.FUNDCODE) THEN DO:
       ASSIGN LD_RATE  = (IF B-ORDTRN.OrdTrn_rate <> 0 THEN B-ORDTRN.OrdTrn_rate ELSE ROUND(B-ORDTRN.OrdTrn_Value / B-ORDTRN.OrdTrn_Unit,6) )
              LD_VFEES = ROUND(LD_UFEES * LD_RATE, CURRENCY.Nbr_Dec)
              LD_VCOM  = ROUND(LD_Ucom  * LD_RATE, CURRENCY.Nbr_Dec).
              LD_RATE  = ROUND(LD_vcom / LD_vFEES * 100,6).
       FIND ALPCOM WHERE ALPCOM.ORDTRN_FISCAL  = B-ORDTRN.ORDTRN_FISCAL
                     AND ALPCOM.ORDTRN_STATION = B-ORDTRN.ORDTRN_STATION
                     AND ALPCOM.ORDTRN_NO      = B-ORDTRN.ORDTRN_NO
                     AND ALPCOM.ORDTRN_SEQ     = B-ORDTRN.ORDTRN_SEQ 
                     AND ALPCOM.AGT_CODE       = B-ORDMFEE.Agt_Code
                     AND ALPCOM.PRODUCT        = PRODUCT.PRODUCT NO-LOCK NO-ERROR.
       IF AVAIL ALPCOM  THEN RETURN "".
       ELSE DO:
         DO TRANSACTION
             ON ERROR  UNDO,  RETURN "ERROR"
             ON ENDKEY UNDO,  RETURN "ERROR"
             ON STOP   UNDO,  RETURN "ERROR"
             ON QUIT   UNDO,  RETURN "ERROR": 
           lc_type = ENTRY(1,B-ORDTRN.OrdTrn_Type,"-").
           LC_WORK = CAPS(PRODUCT.Product).
           LC_work = STRING(ASC(substr(string(LC_WORK,"XXX"),1,1)),"99") +
                     STRING(ASC(substr(string(LC_WORK,"XXX"),2,1)),"99") +
                     STRING(ASC(substr(string(LC_WORK,"XXX"),3,1)),"99") +
                     STRING(asc(LC_type),"99").
           CREATE ALPCOM.
           ASSIGN ALPCOM.Agt_Code       = B-ORDMFEE.Agt_Code
                  ALPCOM.ComValue       = YEAR(B-ORDTRN.Op_Date) * 100 + MONTH(B-ORDTRN.Op_Date)
                  ALPCOM.Cur_Code       = B-ORDTRN.Acc_CurCode
                  ALPCOM.ComSerNo       = INT(LC_work)
                  ALPCOM.SrcPin         = B-ORDMFEE.PIN
                  ALPCOM.IntrodAgt      = ""
                  ALPCOM.Product        = PRODUCT.Product
                  ALPCOM.Policy_No      = 0
                  ALPCOM.FundCode       = B-ORDTRN.FundCode
                  ALPCOM.OpAmount       = LD_VFEES
                  ALPCOM.Pct            = LD_RATE
                  ALPCOM.PctAmt         = LD_VCOM
                  ALPCOM.PolicyYear     = 0
                  ALPCOM.ORDTRN_FISCAL  = B-ORDTRN.ORDTRN_FISCAL
                  ALPCOM.ORDTRN_STATION = B-ORDTRN.ORDTRN_STATION
                  ALPCOM.ORDTRN_NO      = B-ORDTRN.ORDTRN_NO
                  ALPCOM.ORDTRN_SEQ     = B-ORDTRN.ORDTRN_SEQ.
         END.
       END.



    END.
END.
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
  DISPLAY F_DATE F_DISPL F_name F_fund 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done F_DATE 
         HDR-BRW TRN-BRW Bn_ProcessRI Bn_ProcessCOM Bn_MgtPrint MAIN-BRW 
         Bn_FundBalance Bn_FundStatement 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE ORDMFEE THEN 
    DISPLAY ORDMFEE.Ord_Fiscal 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDMFEE.Ord_Fiscal B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockSema MAIN-WIN 
PROCEDURE LockSema :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF INPUT PARAMETER PC_TYPE     AS CHAR     NO-UNDO.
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
    IF PC_TYPE = "COM" THEN DO:
       IF ENTRY(1,SEMA-CODE.Frn_Short) = "Y" THEN RETURN "Commission Process Already Done".
    END.
    IF PC_TYPE = "RI" THEN DO:
        IF ENTRY(2,SEMA-CODE.Frn_Short) = "Y" THEN RETURN "Commission Process Already Done".
    END.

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
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR NO-UNDO.
DEF VAR lc_work      AS CHAR NO-UNDO.
DEF VAR DESC_PIN     AS CHAR NO-UNDO.
DEF VAR lc_rep       AS CHAR NO-UNDO.
DEF VAR ld_brate     AS DEC  NO-UNDO.
DEF VAR ld_arate     AS DEC  NO-UNDO.

    CASE ORDHDR.ACC_KEY:
        WHEN "#FA_MGT#" THEN LC_WORK    = "Mangement Fees Report,Mangement Fees List, Commission Report|1,2,10".
        WHEN "#FA_RI#"  THEN LC_WORK    = "R/I Fees Report,R/I Fees List|3,4".
        WHEN "#FA_MFE#" THEN LC_WORK    = "Fees Report,Fees List|5,6".
    END CASE.
    RUN UTIL\INPRADIO.W ("23","Select Report",LC_WORK,
                               "You can select between ....",
                               INPUT-OUTPUT lc_rep, INPUT-OUTPUT ll_WORK).
    IF RETURN-VALUE = "ERROR" OR LL_WORK THEN RETURN "ERROR".
    IF LC_rep = "10" THEN DO:
       RUN MgtProcess.
       RETURN "".
    END.
    FOR EACH DOCDET where DOCDET.DocType     = "STLMGT-" + GC_STATION    :
        DELETE DOCDET.
    END.
    CASE LC_rep:
       WHEN "2" THEN DO:
          FOR EACH {&MAIN-TABLE} 
              {&MAIN-WHERE} NO-LOCK:
              assign DESC_PIN = {incl\fullname.i}.
              CREATE DOCDET.
              ASSIGN DOCDET.DocType     = "STLMGT-" + GC_STATION
                     DOCDET.POL_SERNO   = ORDMFEE.PIN
                     DOCDET.Det_Section = ORDTRN.FundCode + " - " + FUNDS.FundDesc
                     DOCDET.Det_Seq     = 0
                     DOCDET.Det_Fld1    = ORDTRN.Acc_Key
                     DOCDET.Det_Fld2    = STRING(ORDMFEE.Mgt_Unit  ,"->>>,>>>,>>9.999999")
                     DOCDET.Det_Fld3    = STRING(ORDMFEE.Mgt_ComRate,">>9.99 %")
                     Docdet.Det_fld8    = currency.Cur_Short
                     Docdet.Det_fld5    = trim(string(ORDTRN.PIN,">>>>>>>>9"))
                     DOCDET.Det_Fld7    = DESC_PIN.
          END.
       END.
       WHEN "4" THEN DO:
          FOR EACH {&MAIN-TABLE} 
              {&MAIN-WHERE-2} NO-LOCK:
              assign DESC_PIN = {incl\fullname.i}.
              CREATE DOCDET.
              ASSIGN DOCDET.DocType     = "STLMGT-" + GC_STATION
                     DOCDET.POL_SERNO   = ORDTRN.PIN
                     DOCDET.Det_Section = ORDTRN.FundCode + " " + FUNDS.FundDesc
                     DOCDET.Det_Seq     = 0 
                     DOCDET.Det_Fld1    = ORDTRN.Acc_Key  
                     DOCDET.Det_Fld5    = STRING(ORDMFEE.Ri_Unit ,"->>>,>>>,>>9.9<<<<<<<<<")
                     DOCDET.Det_Fld7    = DESC_PIN.
              
          END.
       END.
       WHEN "6" THEN DO:
          FOR EACH {&MAIN-TABLE} 
              {&MAIN-WHERE-3} NO-LOCK:
              assign DESC_PIN = {incl\fullname.i}.
              CREATE DOCDET.
              ASSIGN DOCDET.DocType     = "STLMGT-" + GC_STATION
                     DOCDET.POL_SERNO   = ORDTRN.PIN
                     DOCDET.Det_Section = ORDTRN.FundCode + " " + FUNDS.FundDesc
                     DOCDET.Det_Seq     = 0 
                     DOCDET.Det_Fld1    = ORDTRN.Acc_Key  
                     DOCDET.Det_Fld5    = STRING(ORDMFEE.Ri_Unit ,"->>>,>>>,>>9.9<<<<<<<<<")
                     DOCDET.Det_Fld7    = DESC_PIN.
              
          END.
       END.
       WHEN "1" THEN DO:
          FOR EACH {&MAIN-TABLE} 
              {&MAIN-WHERE} NO-LOCK
              BREAK BY ORDTRN.FUNDCODE:
              IF FIRST-OF(ORDTRN.FUNDCODE) THEN DO:
                 LD_WORK = 0.
              END.
              LD_WORK = LD_WORK + (ORDMFEE.Mgt_Unit * ORDMFEE.Mgt_ComRate / 100).
              IF LAST-OF(ORDTRN.FUNDCODE) THEN DO:
                 FIND B-ORDTRN WHERE B-ORDTRN.Fiscal_Year = ORDHDR.FISCAL_YEAR
                                 AND B-ORDTRN.Station_No  = ORDHDR.Station_no
                                 and B-ORDTRN.Order_No    = ordhdr.Order_no
                                 AND B-ORDTRN.FUNDCODE    = ORDTRN.FUNDCODE
                                 AND B-ORDTRN.OrdTrn_Seq  = 1 
                               NO-LOCK NO-ERROR.
                 CREATE DOCDET.
                 ASSIGN DOCDET.DocType     = "STLMGT-" + GC_STATION
                        DOCDET.Det_Section = ORDTRN.FundCode + " - " + FUNDS.FundDesc
                        DOCDET.Det_Fld2    = STRING( - B-ORDTRN.OrdTrn_Unit , ">>>,>>>,>>9.9<<<<<")
                        DOCDET.Det_Fld4    = STRING( - B-ORDTRN.OrdTrn_Value, "->>>,>>>,>>>,>>9.99<")
                        DOCDET.Det_Fld5    = STRING(ROUND(B-ORDTRN.OrdTrn_Value / B-ORDTRN.OrdTrn_Unit,6),">>>,>>>,>>9.9<<<<<")
                        DOCDET.Det_Fld6    = STRING(ROUND(LD_WORK  * ROUND(B-ORDTRN.OrdTrn_Value / B-ORDTRN.OrdTrn_Unit,6), CURRENCY.Nbr_Dec),"->>>,>>>,>>>,>>9.99<")
                        Docdet.Det_fld8    = currency.Cur_Short
                        .
              END.
          END.
       END.
       WHEN "3" THEN DO:
          FOR EACH {&MAIN-TABLE} 
              {&MAIN-WHERE-2} NO-LOCK
              BREAK BY ORDTRN.FUNDCODE:
              IF FIRST-OF(ORDTRN.FUNDCODE) THEN DO:
                 LD_WORK = 0.
              END.
              LD_WORK = LD_WORK + ORDMFEE.Ri_Unit.
              IF LAST-OF(ORDTRN.FUNDCODE) THEN DO:
                 run insur\funds\getfdrate.p (buffer funds, pd_date, output ld_brate,output ld_arate).
                 CREATE DOCDET.
                 ASSIGN DOCDET.DocType     = "STLMGT-" + GC_STATION
                        DOCDET.Det_Section = ORDTRN.FundCode + "/" + FUNDS.FundDesc
                        DOCDET.Det_Fld2    = STRING( LD_WORK,">>>,>>>,>>9.9<<<<<")
                        DOCDET.Det_Fld4    = STRING(round(LD_WORK * ld_brate ,CURRENCY.Nbr_Dec),"->>>,>>>,>>>,>>9.99<")
                        DOCDET.Det_Fld5    = STRING(ld_brate,">>>,>>>,>>9.9<<<<<")
                        Docdet.Det_fld8    = currency.Cur_Short.
              END.
          END.
       END.
       WHEN "5" THEN DO:
          FOR EACH {&MAIN-TABLE} 
              {&MAIN-WHERE-3} NO-LOCK
              BREAK BY ORDTRN.FUNDCODE:
              IF FIRST-OF(ORDTRN.FUNDCODE) THEN DO:
                 LD_WORK = 0.
              END.
              LD_WORK = LD_WORK + ORDMFEE.Ri_Unit.
              IF LAST-OF(ORDTRN.FUNDCODE) THEN DO:
                 run insur\funds\getfdrate.p (buffer funds, pd_date, output ld_brate,output ld_arate).
                 CREATE DOCDET.
                 ASSIGN DOCDET.DocType     = "STLMGT-" + GC_STATION
                        DOCDET.Det_Section = ORDTRN.FundCode + "/" + FUNDS.FundDesc
                        DOCDET.Det_Fld2    = STRING( LD_WORK,">>>,>>>,>>9.9<<<<<")
                        DOCDET.Det_Fld4    = STRING(round(LD_WORK * ld_brate ,CURRENCY.Nbr_Dec),"->>>,>>>,>>>,>>9.99<")
                        DOCDET.Det_Fld5    = STRING(ld_brate,">>>,>>>,>>9.9<<<<<")
                        Docdet.Det_fld8    = currency.Cur_Short.
              END.
          END.
       END.
    END CASE.

    find first DOCDET where DOCDET.DocType     = "STLMGT-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "ERROR".
    end.

      ASSIGN LC_DocType = "STLMGT-" + GC_STATION.
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'.
             LC_Report  = "STL-MGT" + LC_rep.
             lc_work    = "insur\reports\Reports.prl".
             LC_Program = LC_WORK   /*GetProgram(LC_Work, GL_Develop)*/ .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "MGT FEES Printing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MgtProcess MAIN-WIN 
PROCEDURE MgtProcess :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  DEF VAR LD_UFEES AS DEC   NO-UNDO.
  DEF VAR LD_VFEES AS DEC   NO-UNDO.
  DEF VAR LD_UCOM  AS DEC   NO-UNDO.
  DEF VAR LD_VCOM  AS DEC   NO-UNDO.
  DEF VAR LD_RATE  AS DEC   NO-UNDO.
  DEF VAR LD_cFEES AS DEC   NO-UNDO.
  DEF VAR LD_cCOM  AS DEC   NO-UNDO.
  DEF VAR LC_name  AS CHAR  NO-UNDO.
  DEF VAR LC_File  AS CHAR  NO-UNDO.
  DEF VAR LC_agent AS CHAR  NO-UNDO.
  DEF VAR LC_intro AS CHAR  NO-UNDO.
  DEF VAR LC_prodt AS CHAR  NO-UNDO.
  DEF BUFFER b-persons FOR persons.
  LC_File = LC_FilesLoc + "MG-COM-" + STRING(YEAR(F_DATE),"9999") + string(MONTH(F_DATE),"99") + ".prn".
  OUTPUT STREAM R-STREAM TO VALUE(LC_File)  PAGED PAGE-SIZE {&PAGE_LENGTH}.
  FORM WITH FRAME line-OUT  DOWN WIDTH 150 NO-LABEL NO-BOX USE-TEXT STREAM-IO.

  FORM HEADER
       GC_CoName                               AT 2    FORMAT "X(40)"
       "Date:"                                 AT 100
       TODAY                               FORMAT "99/99/9999" 
       SKIP(1)
       "Management Fees Commissions As At: "           AT 45
       F_DATE                                FORMAT "99/99/9999"
       "Page:"                                 AT 100
      TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"   
       SKIP(1)
       "Source:" ORDMFEE.PIN 
       LC_name FORMAT "x(40)"
      SKIP (1)
      "   Agent                  Introducer                Product  C/y        Mgt Amount     Com %       Com. Amount   " AT 1
      "------------------------- ------------------------- ------- ---- ------------------- -------- -------------------" AT 1
      WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
                NO-LABELS NO-BOX USE-TEXT STREAM-IO.

  FOR EACH {&MAIN-TABLE} 
      {&MAIN-WHERE} NO-LOCK,
      EACH PRODUCT WHERE PRODUCT.PRODUCT = entry(1,ORDTRN.acc_key,"/") NO-LOCK
      BREAK BY ORDMFEE.PIN
            BY ORDMFEE.Agt_Code 
            BY ORDMFEE.IntrodAgt
            BY PRODUCT.PRODUCT
            BY ORDTRN.Acc_CurCode
            BY ORDTRN.FUNDCODE:
      IF FIRST-OF(ORDMFEE.PIN) THEN DO:
          find b-persons where b-persons.pin = ORDMFEE.PIN no-lock no-error.
          LC_name = b-persons.firstname.
          VIEW STREAM R-STREAM FRAME REP-Header.
      END.
      IF FIRST-OF(ORDMFEE.Agt_Code) THEN DO:
         RUN lib\GetAgent.p(ORDMFEE.Agt_Code,NO, OUTPUT LC_agent).
      END.
      IF FIRST-OF(ORDMFEE.IntrodAgt) THEN DO:
         IF ORDMFEE.IntrodAgt <> "" THEN
            RUN lib\GetAgent.p(ORDMFEE.IntrodAgt,NO, OUTPUT LC_intro).
         ELSE LC_intro = "*** Not Defined ***".
      END.
      IF FIRST-OF(PRODUCT.PRODUCT) THEN DO:
         LC_prodt = PRODUCT.PRODUCT.
      END.
      IF FIRST-OF(ORDTRN.Acc_CurCode) THEN DO:
         ASSIGN LD_cFEES = 0
                LD_ccom  = 0.
      END.
      IF FIRST-OF(ORDTRN.FUNDCODE) THEN DO:
         ASSIGN LD_UFEES = 0
                LD_Ucom  = 0.
      END.
      ASSIGN LD_UFEES = LD_UFEES + ORDMFEE.Mgt_Unit
             LD_Ucom  = LD_Ucom + (ORDMFEE.Mgt_Unit * ORDMFEE.Mgt_ComRate / 100).
      IF LAST-OF(ORDTRN.FUNDCODE) THEN DO:
         FIND B-ORDTRN WHERE B-ORDTRN.Fiscal_Year = ORDHDR.FISCAL_YEAR
                         AND B-ORDTRN.Station_No  = ORDHDR.Station_no
                         and B-ORDTRN.Order_No    = ordhdr.Order_no
                         AND B-ORDTRN.FUNDCODE    = ORDTRN.FUNDCODE
                         AND B-ORDTRN.OrdTrn_Seq  = 1 
                       NO-LOCK NO-ERROR.
         ASSIGN LD_RATE  = B-ORDTRN.OrdTrn_rate /*ROUND(B-ORDTRN.OrdTrn_Value / B-ORDTRN.OrdTrn_Unit,6)*/
                LD_VFEES = ROUND(LD_UFEES * LD_RATE, CURRENCY.Nbr_Dec)
                LD_VCOM  = ROUND(LD_Ucom  * LD_RATE, CURRENCY.Nbr_Dec).
         ASSIGN LD_cFEES = LD_cFEES + LD_VFEES
                LD_ccom  = LD_ccom  + LD_VCOM.
      END.
      IF LAST-OF(ORDTRN.Acc_CurCode) THEN DO:
         ASSIGN LD_RATE  = ROUND(LD_ccom / LD_cFEES * 100,6).
         DISPLAY STREAM R-STREAM LC_agent           FORMAT "x(25)"
                                 lc_Intro           FORMAT "x(25)"
                                 lc_prodt           FORMAT "x(7)"
                                 currency.cur_short FORMAT "x(4)"
                                 ld_cfees           FORMAT ">>>,>>>,>>>,>>9.99<"
                                 ld_rate            FORMAT ">>>9.99%"
                                 ld_cCom            FORMAT ">>>,>>>,>>>,>>9.99<"
                 WITH FRAME line-out.
         DOWN STREAM R-STREAM with frame line-out.
         ASSIGN LC_agent = ""
                LC_intro = ""
                LC_prodt = "".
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
IF AVAILABLE ORDHDR THEN DO:
   CASE ORDHDR.ACC_KEY:
      WHEN "#FA_MGT#" THEN Do:
             OPEN QUERY MAIN-BRW 
                  FOR EACH {&MAIN-TABLE} 
                      {&MAIN-WHERE} NO-LOCK
                      {&MAIN-By-1}.
      END.
      WHEN "#FA_RI#" THEN Do:
             OPEN QUERY MAIN-BRW 
                  FOR EACH {&MAIN-TABLE} 
                      {&MAIN-WHERE-2} NO-LOCK
                      {&MAIN-By-2}.
      END.
      WHEN "#FA_MFE#" THEN Do:
             OPEN QUERY MAIN-BRW 
                  FOR EACH {&MAIN-TABLE} 
                      {&MAIN-WHERE-3} NO-LOCK
                      {&MAIN-By-3}.
      END.
   END CASE. 
END.
ELSE DO:
    OPEN QUERY MAIN-BRW 
         FOR EACH {&MAIN-TABLE} 
             {&MAIN-WHERE-0} NO-LOCK
             {&MAIN-By-1}.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RI_FEES MAIN-WIN 
PROCEDURE RI_FEES :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ORDHDR FOR ORDHDR.
DEF BUFFER B-ORDMFEE FOR ORDMFEE.
DEF BUFFER B-CESSION FOR CESSION.
DEF VAR LD_FEES AS DEC   NO-UNDO.
DEF VAR LD_VFEES AS DEC   NO-UNDO.
DEF VAR LD_CFEES AS DEC   NO-UNDO.
DEF VAR LD_RISK AS DEC   NO-UNDO.
DEF VAR LD_VRISK AS DEC   NO-UNDO.
DEF VAR LD_CRISK AS DEC   NO-UNDO.
DEF VAR ld_brate     AS DEC  NO-UNDO.
DEF VAR ld_arate     AS DEC  NO-UNDO.
DEF VAR LI_PathSeq   AS INT  NO-UNDO.
DEF VAR ld_rate      AS DEC  NO-UNDO.
DEF VAR li_dec       AS INT  NO-UNDO.
DEF VAR LL_CompCur   AS LOG  NO-UNDO.

FOR EACH B-ORDHDR   WHERE B-ORDHDR.Order_Date   = F_DATE 
                      and B-ORDHDR.Trns_Type    = "2" 
                      AND B-ORDHDR.ACC_KEY      = "#FA_RI#"
                      AND B-ORDHDR.ACC_CurCode  <> "" NO-LOCK,
    EACH B-ORDMFEE  WHERE B-ORDMFEE.RI_Fiscal  = B-ORDHDR.FISCAL_YEAR
                      AND B-ORDMFEE.RI_Station = B-ORDHDR.Station_no
                      AND B-ORDMFEE.RI_No      = B-ORDHDR.Order_no NO-LOCK,
    EACH ORDTRN     WHERE ORDTRN.OrdTrn_Fiscal  = B-ORDMFEE.Ord_Fiscal
                      AND ORDTRN.OrdTrn_Station = B-ORDMFEE.Ord_Station
                      AND ORDTRN.OrdTrn_No      = B-ORDMFEE.Ord_No
                      AND ORDTRN.OrdTrn_Seq     = B-ORDMFEE.Ord_Seq 
                      AND ORDTRN.FUNDCODE       = B-ORDMFEE.FUNDCODE NO-LOCK,
    EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode  NO-LOCK,
    EACH CURRENCY OF FUNDS
    BREAK BY ORDTRN.PIN
          BY ORDTRN.ACC_KEY
          BY ORDTRN.Acc_CurCode
          BY ORDTRN.FUNDCODE:
    IF FIRST-OF(ORDTRN.ACC_KEY) THEN DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "1"
                      AND POLCOM.PRODUCT   = ENTRY(1,ORDTRN.ACC_KEY,"/")
                      AND POLCOM.POLICY_NO = INT(ENTRY(2,ORDTRN.ACC_KEY,"/")) NO-LOCK NO-ERROR.
        RUN insur\prod\ALPGetStr.p (LC_PRDSTR, LI_STRNO, "CompensateCurr", "", OUTPUT Lc_WORK).
        LL_CompCur = (LC_WORK = "YES" OR LC_WORK = "TRUE").
       ASSIGN LD_VFEES = 0
              LD_VRISK  = 0. 
    END.
    IF FIRST-OF(ORDTRN.Acc_CurCode) THEN DO:
       ASSIGN LD_CFEES = 0
              LD_CRISK = 0. 
    END.

    IF FIRST-OF(ORDTRN.FUNDCODE) THEN DO:
       ASSIGN LD_FEES = 0
              LD_RISK = 0.
    END.
    F_DISPL:SCREEN-VALUE IN FRAME MAIN-FRAME = ORDTRN.ACC_KEY + " " + ORDTRN.FUNDCODE + " " + STRING(B-ORDMFEE.Ri_Unit).

    ASSIGN LD_FEES = LD_FEES + B-ORDMFEE.Ri_Unit
           Ld_risk = Ld_risk + (B-ORDMFEE.CVALUE - B-ORDMFEE.MVALUE).
    IF LAST-OF(ORDTRN.FUNDCODE) THEN DO:
       IF LD_FEES <> 0  THEN DO:
          run insur\funds\getfdrate.p (buffer funds, pd_date, output ld_brate,output ld_arate).
          LD_CFEES = LD_CFEES + ROUND(LD_FEES * LD_BRATE, CURRENCY.Nbr_Dec).
       END.
       LD_CRISK = LD_CRISK + LD_RISK.
    END.
    IF LAST-OF(ORDTRN.Acc_CurCode) THEN DO:
       run lib\Getcycvrat.p(ORDTRN.Acc_CurCode,POLCOM.CUR_CODE,PD_DATE, output ld_rate, output li_dec).
       IF LD_CFEES <> 0  THEN DO:
          IF ORDTRN.Acc_CurCode = POLCOM.CUR_CODE THEN LD_WORK = LD_CFEES.
          ELSE DO:
              LD_WORK = ROUND(LD_CFEES * LD_RATE, LI_Dec).
          END.
          LD_VFEES = LD_VFEES + LD_WORK.
       END.
       IF LD_CRISK <> 0  THEN DO:
          IF ORDTRN.Acc_CurCode = POLCOM.CUR_CODE THEN LD_WORK = LD_CRISK.
          ELSE DO:
              LD_WORK = ROUND(LD_CRISK * LD_RATE, LI_Dec).
          END.
          IF LL_CompCur THEN LD_VRISK = LD_VRISK + LD_WORK.
                        ELSE LD_VRISK = LD_VRISK + MAX (0,LD_WORK).
       END.
    END.

    IF LAST-OF(ORDTRN.ACC_KEY) THEN DO:
       IF LD_VFEES <> 0 THEN DO:
          IF AVAILABLE POLCOM THEN DO:
              FIND FIRST prodri WHERE prodri.product = polcom.product NO-LOCK NO-ERROR.
              RUN VALUE(GetProgram("insur\GetRISeq.p", GL_Develop)) (PRODRI.Class_Code, TODAY, polcom.und_yr, OUTPUT LI_PathSeq).
              li_work = (POLCOM.Policy_Seq + 1) * 100.
              FIND FIRST B-CESSION WHERE b-CESSION.Product     = POLCOM.Product
                                    AND b-CESSION.Policy_No   = POLCOM.Policy_No
                                    AND b-CESSION.Pol_SerNo   = POLCOM.Pol_SerNo
                                    AND b-CESSION.CSerNo      < li_work EXCLUSIVE NO-WAIT NO-ERROR.
                   
              CREATE CESSION.
              ASSIGN 
                  CESSION.Product        = POLCOM.PRODUCT
                  CESSION.Policy_No      = POLCOM.POLICY_NO
                  CESSION.Pol_SerNo      = POLCOM.POL_SERNO
                  CESSION.CSerNo         = (IF AVAILABLE b-CESSION THEN b-CESSION.CSerNo ELSE 0) + 1
                  CESSION.Rec_Sign       = "0"
                  CESSION.Rec_Type       = "0"
                  CESSION.Class_Code     = prodri.class_code
                  CESSION.Path_Seq       = LI_PathSeq
                  CESSION.C_Inception    = DATE(MONTH(F_DATE),1,YEAR(F_DATE))
                  CESSION.C_Expiry       = F_DATE
                  CESSION.Created_on     = TODAY
                  CESSION.Cur_Code       = POLCOM.CUR_CODE
                  CESSION.Risk_No        = (IF NUM-ENTRIES(PRODRI.RiskList) = 1 AND PRODRI.RiskList <> "*"
                                                         THEN INTEGER(ENTRY(1,PRODRI.RiskList)) ELSE 0)
                  CESSION.UW_Eval        = 0
                  CESSION.UW_Ret         = 100
                  CESSION.RI_Ret         = 100
                  CESSION.Sum_Insured    = 1     /* ??????? */
                  CESSION.Sum_at_Risk    = MAX(1,LD_VRISK)
                  CESSION.SAR_Base       = "1"
                  CESSION.NetPremium     = LD_VFEES
                  CESSION.FacPct         = 0
                  CESSION.FacSAR         = 0
                  CESSION.QsPct          = 100
                  CESSION.QsSAR          = LD_VFEES
                  CESSION.SnSAR          = 0
                  CESSION.FoSAR          = 0
                  CESSION.FoStatus       = "0"
                  CESSION.CessStatus     = "0"
                  CESSION.EndorsNo       = 0
                  CESSION.ACardNo        = 0
                  CESSION.ACPolShare     = 100
                  CESSION.SpcFac         = NO
                  CESSION.SpcFacSAR      = 0
                  CESSION.SpcFacNetPrem  = 0
                  CESSION.SpcFacCvrList  = ""
                  CESSION.ManualCession  = NO
                  CESSION.CessNotes      = "ALP"
                  CESSION.RIReport       = ""
                  CESSION.AccumList      = ""
                  CESSION.ComData        = ""
                  CESSION.SpcAcc         = ""
                  .
              FIND RICOBRSK WHERE RICOBRSK.Class_Code = CESSION.Class_Code
                              AND RICOBRSK.Path_Seq   = CESSION.Path_Seq
                              AND RICOBRSK.Risk_No    = CESSION.Risk_No NO-LOCK NO-ERROR.
              IF AVAILABLE RICOBRSK THEN
                 ASSIGN CESSION.Risk_ID = RICOBRSK.Risk_ID.
          END.
       END.
    END.
END.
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
DEF INPUT PARAMETER PC_TASK AS CHAR NO-UNDO.
DEF VAR LI_WORK AS INT NO-UNDO.
    LI_WORK = (IF PC_TASK = "COM" THEN 1 ELSE 2).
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

       ASSIGN ENTRY(LI_WORK,SEMA-CODE.Frn_Short) = "Y".
    END.
RETURN "".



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
         Bn_MgtPrint:sensitive   = (ENTRY(1,Bn_MgtPrint:PRIVATE-DATA) = "1" AND AVAILABLE ORDMFEE)
         Bn_ProcessRI:SENSITIVE  = (ENTRY(1,Bn_ProcessRI:PRIVATE-DATA) = "1" AND AVAILABLE ORDMFEE AND F_DATE = PD_DATE AND NOT LL_pri)
         Bn_ProcessCOM:SENSITIVE = (ENTRY(1,Bn_ProcessCom:PRIVATE-DATA) = "1" AND AVAILABLE ORDMFEE AND AVAILABLE B_ORDTRN AND F_DATE = PD_DATE AND NOT LL_pCom)
         .
  IF Bn_MgtPrint:sensitive AND AVAILABLE ORDHDR AND ORDHDR.ACC_KEY = "#FA_mgt#" AND ORDHDR.OrdHdr_Status <> "P" THEN
     Bn_MgtPrint:sensitive = NO.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

