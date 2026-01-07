&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER T-Cur FOR CURRENCY.
DEFINE NEW SHARED TEMP-TABLE T-OrdDet NO-UNDO LIKE ORDDET.
DEFINE NEW SHARED TEMP-TABLE t-ordplace NO-UNDO LIKE ORDPLACE.
DEFINE NEW SHARED TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\Process_Orders.w
      PURPOSE:  Orders Processing
   PARAMETERS:  Input        None
                Output       None
       AUTHOR:  J.Roukoz
      CREATED:  December 08, 2001
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ORDRCONF
&SCOPED-DEFINE MAIN-TABLE       t-ORDDET
&SCOPED-DEFINE MAIN-KEY         t-ORDDET.FISCAL_YEAR  
&SCOPED-DEFINE MAIN-KEY1        t-ORDDET.STATION_NO
&SCOPED-DEFINE MAIN-KEY2        t-ORDDET.ORDER_NO
&SCOPED-DEFINE MAIN-KEY3        t-ORDDET.ORDER_SEQ


/*&SCOPED-DEFINE MAIN-BY-2        BY T-OrdDet.ORDPLACE_NO /*T-OrdDet.OrdDet_Status by T-OrdDet.MinTrnDate*/
&SCOPED-DEFINE MAIN-BY-3        BY T-OrdDet.OrdDet_Status by T-OrdDet.fundcode*/

&SCOPED-DEFINE MAIN-LOG         t-ORDDET.Fiscal_Year + "-" + t-ORDDET.Station_No + "-" + STRING(t-ORDDET.Order_No) + "-" + STRING(t-ORDDET.Order_Seq)
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK,~
                                EACH CURRENCY WHERE CURRENCY.Cur_Code =  t-ORDDET.Acc_CurCode OUTER-JOIN NO-LOCK,~
                                EACH CODES WHERE CODES.Tbl_Name  = "OrdDet_Status" AND CODES.Code =  t-ORDDET.OrdDet_Status OUTER-JOIN  NO-LOCK,~
                                EACH ORDHDR WHERE ORDHDR.Fiscal_Year = t-ORDDET.Fiscal_Year AND~
                                                   ORDHDR.Station_No  = t-ORDDET.Station_No  AND ~
                                                   ORDHDR.Order_No    = t-ORDDET.Order_No OUTER-JOIN NO-LOCK,~
                                EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN OUTER-JOIN 
                                

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          t-ORDDET.Order_Libelle
/* &SCOPED-DEFINE MAIN-DISPLAY  */   
/* &SCOPED-DEFINE MKL            */
&SCOPED-DEFINE M-DEL-MSG        /*"Product no: " + PRODFUND.Product + "-" ~
 *                                 + String(PRODFUND.Str_No,">>>9")  + "-" ~
 *                                 + PRODFUND.FundCode  SKIP(1) ~
 *                                 "Proceed with DELETE"*/
/*&SCOPED-DEFINE MKOFF */           
/* &SCOPED-DEFINE CAPS-LIST  */
/*&SCOPED-DEFINE MAIN-VALIDATE    */
/* &SCOPED-DEFINE MANDATORY-LIST */


/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = "By order Number,1,By Status and date,2,By Status and funds,3".

{insur\funds\placeorder.i "new"}
{incl\getnewdate.i}
{incl\GetCur.i}
{insur\funds\gen_actg.i "new"}

    
DEF BUFFER B-CODES FOR CODES.
DEF VAR LC_ENTRY      AS CHAR NO-UNDO.
DEF VAR LC_LstFd      AS CHAR NO-UNDO.
DEF VAR LC_LstCy      AS CHAR NO-UNDO.
DEF VAR LD_RATE       AS DEC  NO-UNDO.
DEF VAR LD_VDATE      AS DATE NO-UNDO.
def var l_confirm as log no-undo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME BRW-PLACE

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES t-ordplace CURRENCY FUNDS PERSONS T-OrdDet ~
CODES ORDHDR T-ORDTRN T-Cur

/* Definitions for BROWSE BRW-PLACE                                     */
&Scoped-define FIELDS-IN-QUERY-BRW-PLACE CURRENCY.Cur_Short ~
t-ordplace.FundCode t-ordplace.Placed_Trns t-ordplace.Received_Part ~
t-ordplace.SBIDPValue t-ordplace.SASKPValue t-ordplace.Received_Amounts ~
t-ordplace.Received_VDATE t-ordplace.Received_Units t-ordplace.Placed_Part ~
t-ordplace.Placed_Units t-ordplace.Placed_Amounts ~
t-ordplace.Stock_Units_after 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRW-PLACE t-ordplace.Received_Part ~
t-ordplace.SBIDPValue t-ordplace.SASKPValue t-ordplace.Received_Amounts ~
t-ordplace.Received_VDATE 
&Scoped-define ENABLED-TABLES-IN-QUERY-BRW-PLACE t-ordplace
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-BRW-PLACE t-ordplace
&Scoped-define QUERY-STRING-BRW-PLACE FOR EACH t-ordplace NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = t-ordplace.CurCode OUTER-JOIN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = t-ordplace.FundCode OUTER-JOIN NO-LOCK, ~
      EACH PERSONS OF t-ordplace OUTER-JOIN NO-LOCK ~
    BY t-ordplace.FundCode
&Scoped-define OPEN-QUERY-BRW-PLACE OPEN QUERY BRW-PLACE FOR EACH t-ordplace NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = t-ordplace.CurCode OUTER-JOIN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = t-ordplace.FundCode OUTER-JOIN NO-LOCK, ~
      EACH PERSONS OF t-ordplace OUTER-JOIN NO-LOCK ~
    BY t-ordplace.FundCode.
&Scoped-define TABLES-IN-QUERY-BRW-PLACE t-ordplace CURRENCY FUNDS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-BRW-PLACE t-ordplace
&Scoped-define SECOND-TABLE-IN-QUERY-BRW-PLACE CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-BRW-PLACE FUNDS
&Scoped-define FOURTH-TABLE-IN-QUERY-BRW-PLACE PERSONS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
IF (T-ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") ~
T-OrdDet.FundCode T-OrdDet.OrdDet_Unit T-OrdDet.OrdDet_Perc ~
CURRENCY.Cur_Short T-OrdDet.OrdDet_Amount T-OrdDet.MinTrnDate ~
CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-OrdDet NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-OrdDet.Acc_CurCode OUTER-JOIN NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDDET_STATUS" ~
AND CODES.Code = T-OrdDet.OrdDet_Status OUTER-JOIN NO-LOCK, ~
      EACH ORDHDR WHERE ORDHDR.Fiscal_Year = T-OrdDet.Fiscal_Year ~
AND ORDHDR.Station_No = T-OrdDet.Station_No ~
AND ORDHDR.Order_No = T-OrdDet.Order_No ~
 OUTER-JOIN NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-OrdDet NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-OrdDet.Acc_CurCode OUTER-JOIN NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDDET_STATUS" ~
AND CODES.Code = T-OrdDet.OrdDet_Status OUTER-JOIN NO-LOCK, ~
      EACH ORDHDR WHERE ORDHDR.Fiscal_Year = T-OrdDet.Fiscal_Year ~
AND ORDHDR.Station_No = T-OrdDet.Station_No ~
AND ORDHDR.Order_No = T-OrdDet.Order_No ~
 OUTER-JOIN NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-OrdDet CURRENCY CODES ORDHDR ~
PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-OrdDet
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CODES
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW ORDHDR
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for BROWSE TRN-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-TRN-BRW ~
T-ORDTRN.ORDTRN_Fiscal + "-" + STRING(T-ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(T-ORDTRN.OrdTRN_no,">>>>>>9")) + "-" +  TRIM(STRING(T-ORDTRN.OrdTRN_SEQ,">>9")) ~
T-ORDTRN.FundCode T-ORDTRN.Acc_Key T-ORDTRN.OrdTrn_Unit T-ORDTRN.Value_Date ~
T-Cur.Cur_Short T-ORDTRN.OrdTrn_Value T-ORDTRN.OrdTrn_Fees 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TRN-BRW 
&Scoped-define QUERY-STRING-TRN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH T-Cur WHERE T-Cur.Cur_Code = T-ORDTRN.Acc_CurCode OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-TRN-BRW OPEN QUERY TRN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH T-Cur WHERE T-Cur.Cur_Code = T-ORDTRN.Acc_CurCode OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-TRN-BRW T-ORDTRN T-Cur
&Scoped-define FIRST-TABLE-IN-QUERY-TRN-BRW T-ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-TRN-BRW T-Cur


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-BRW-PLACE}~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-TRN-BRW}

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */
&Scoped-define FIELDS-IN-QUERY-MAIN-UPDATE-FRAME T-OrdDet.Order_Libelle 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-UPDATE-FRAME ~
T-OrdDet.Order_Libelle 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-UPDATE-FRAME T-OrdDet
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-UPDATE-FRAME T-OrdDet
&Scoped-define QUERY-STRING-MAIN-UPDATE-FRAME FOR EACH T-OrdDet SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-UPDATE-FRAME OPEN QUERY MAIN-UPDATE-FRAME FOR EACH T-OrdDet SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-UPDATE-FRAME T-OrdDet
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-UPDATE-FRAME T-OrdDet


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete F_REF F_PIN ~
B_Reports B_HELP Btn_Done MAIN-BRW Bn_FundManager Btn_Process Btn_ModConf ~
Btn_PrntConf Btn_Confirm TRN-BRW TG-ProError lc_msg BRW-PLACE RECT-150 ~
RECT-152 RECT-153 
&Scoped-Define DISPLAYED-FIELDS ORDHDR.Order_Date T-OrdDet.Order_Libelle 
&Scoped-define DISPLAYED-TABLES ORDHDR T-OrdDet
&Scoped-define FIRST-DISPLAYED-TABLE ORDHDR
&Scoped-define SECOND-DISPLAYED-TABLE T-OrdDet
&Scoped-Define DISPLAYED-OBJECTS F_REF F_PIN LC_Order Lc_type ORD_PIN ~
Desc_Pin ord_Acc_Key TG-ProError PIN-FM Desc_Pin-2 lc_msg 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Order ORDHDR.Order_Date Lc_type ORD_PIN Desc_Pin ~
ord_Acc_Key T-OrdDet.Order_Libelle PIN-FM 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_FundManager 
     LABEL "Fund Manager Confirmation" 
     SIZE 29 BY .91
     FONT 4.

DEFINE BUTTON Btn_Confirm 
     LABEL "Process Ordres" 
     SIZE 29 BY .91
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_ModConf 
     LABEL "Modify Confirmation" 
     SIZE 29 BY .91
     FONT 4.

DEFINE BUTTON Btn_PrntConf 
     LABEL "Print Confirmation" 
     SIZE 29 BY .91
     FONT 4.

DEFINE BUTTON Btn_Process 
     LABEL "Simulate Orders" 
     SIZE 29 BY .91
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

DEFINE VARIABLE lc_msg AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 135 BY 5.71
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE Desc_Pin AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Desc_Pin-2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 97.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Fund Manager Pin" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.2 BY 1.1 NO-UNDO.

DEFINE VARIABLE F_REF AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "Reference No." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.1 NO-UNDO.

DEFINE VARIABLE LC_Order AS CHARACTER FORMAT "X(256)":U 
     LABEL "Ref" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_type AS CHARACTER FORMAT "X(256)":U 
     LABEL "Type" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 2 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE ord_Acc_Key AS CHARACTER FORMAT "X(20)" 
     LABEL "A/c" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 27.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE ORD_PIN AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE PIN-FM AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "Fund Manager" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1
     BGCOLOR 7 FGCOLOR 14 .

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 137.4 BY 6.48.

DEFINE RECTANGLE RECT-152
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.2 BY 3.67.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.2 BY 5.43.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 138 BY 2.

DEFINE VARIABLE TG-ProError AS LOGICAL INITIAL no 
     LABEL "Proccessing Message" 
     VIEW-AS TOGGLE-BOX
     SIZE 26 BY .67
     FGCOLOR 1 FONT 4 NO-UNDO.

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
DEFINE QUERY BRW-PLACE FOR 
      t-ordplace, 
      CURRENCY, 
      FUNDS, 
      PERSONS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      T-OrdDet, 
      CURRENCY, 
      CODES, 
      ORDHDR, 
      PERSONS SCROLLING.

DEFINE QUERY TRN-BRW FOR 
      T-ORDTRN, 
      T-Cur SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      T-OrdDet SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BRW-PLACE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRW-PLACE MAIN-WIN _STRUCTURED
  QUERY BRW-PLACE NO-LOCK DISPLAY
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(6)":U COLUMN-FONT 1
            LABEL-FONT 1
      t-ordplace.FundCode COLUMN-LABEL "F/I Code" FORMAT "X(11)":U
            COLUMN-FONT 1 LABEL-FONT 1
      t-ordplace.Placed_Trns COLUMN-LABEL "Trans" FORMAT "X":U
            COLUMN-FONT 1 LABEL-FONT 1
      t-ordplace.Received_Part COLUMN-LABEL "Trns. /  Part" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 13.8 COLUMN-FGCOLOR 9 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.SBIDPValue FORMAT ">>>,>>>,>>9.9<<<<<<":U COLUMN-FGCOLOR 9 COLUMN-FONT 1
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.SASKPValue FORMAT ">>>,>>>,>>9.9<<<<<<":U COLUMN-FGCOLOR 9 COLUMN-FONT 1
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.Received_Amounts COLUMN-LABEL "Trns. Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.Received_VDATE COLUMN-LABEL "  Value   Date" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.Received_Units FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 18.6 COLUMN-FONT 1 LABEL-FONT 1
      t-ordplace.Placed_Part FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 15.4 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
      t-ordplace.Placed_Units FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 13.4 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
      t-ordplace.Placed_Amounts FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 17.8 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
      t-ordplace.Stock_Units_after FORMAT "(>>>>>>>>>>>9.9<<<<<<<<)":U
            WIDTH 16.8 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
  ENABLE
      t-ordplace.Received_Part
      t-ordplace.SBIDPValue
      t-ordplace.SASKPValue
      t-ordplace.Received_Amounts
      t-ordplace.Received_VDATE
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 137.8 BY 5.38
         FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      IF (T-ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") COLUMN-LABEL " Type" FORMAT "X(11)":U
            WIDTH 8.8
      T-OrdDet.FundCode COLUMN-LABEL "F/I C o d e" FORMAT "X(10)":U
            WIDTH 11
      T-OrdDet.OrdDet_Unit COLUMN-LABEL " Nbr of Units" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 16.2
      T-OrdDet.OrdDet_Perc COLUMN-LABEL " Pct" FORMAT ">>>9.99%":U
      CURRENCY.Cur_Short COLUMN-LABEL " C / Y" FORMAT "X(7)":U
      T-OrdDet.OrdDet_Amount COLUMN-LABEL " Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 17
      T-OrdDet.MinTrnDate COLUMN-LABEL "Min.  X/Date" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CODES.Eng_Full COLUMN-LABEL " Status" FORMAT "X(15)":U COLUMN-FGCOLOR 12
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 107.2 BY 6.62
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TRN-BRW MAIN-WIN _STRUCTURED
  QUERY TRN-BRW NO-LOCK DISPLAY
      T-ORDTRN.ORDTRN_Fiscal + "-" + STRING(T-ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(T-ORDTRN.OrdTRN_no,">>>>>>9")) + "-" + 
TRIM(STRING(T-ORDTRN.OrdTRN_SEQ,">>9")) COLUMN-LABEL " Transaction" FORMAT "x(20)":U
      T-ORDTRN.FundCode COLUMN-LABEL "F/I Code" FORMAT "X(10)":U
            WIDTH 11.6
      T-ORDTRN.Acc_Key FORMAT "X(20)":U
      T-ORDTRN.OrdTrn_Unit COLUMN-LABEL "Transaction Units" FORMAT "->>>,>>>,>>9.9<<<<<<<<<":U
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-ORDTRN.Value_Date FORMAT "99/99/9999":U
      T-Cur.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(4)":U WIDTH 7
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL "Transaction Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 22.8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-ORDTRN.OrdTrn_Fees COLUMN-LABEL "Transaction Fees" FORMAT "->>>,>>>,>>>,>>9.99<<<<<<<<":U
            WIDTH 17
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 137.4 BY 4.95
         FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     T-OrdDet.Order_Libelle AT ROW 4 COL 15 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 52 BY 1
     B_OK_MAIN AT ROW 10.81 COL 4.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 10.81 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 10.81 COL 48
     BN_Prev_Main AT ROW 10.81 COL 53.6
     BN_Next_Main AT ROW 10.81 COL 59.2
     BN_Last_Main AT ROW 10.81 COL 64.8
     B_HELP_MAIN AT ROW 10.81 COL 71.8 HELP
          "Help"
     RECT-8 AT ROW 10.52 COL 3
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 23 ROW 11.1
         SIZE 78 BY 12.71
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
         AT COL 37.6 ROW 3.86
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 2.1 COL 4.2 HELP
          "View Selected Record"
     B_Add AT ROW 2.1 COL 9.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 2.1 COL 15.4 HELP
          "Edit Selected Record"
     B_Delete AT ROW 2.1 COL 21 HELP
          "Delete Selected Record"
     F_REF AT ROW 2.1 COL 43.6 COLON-ALIGNED
     F_PIN AT ROW 2.1 COL 86 COLON-ALIGNED
     B_ORDER AT ROW 2.1 COL 117 HELP
          "Change Order"
     B_Reports AT ROW 2.1 COL 122.6 HELP
          "Generate Reports"
     B_HELP AT ROW 2.1 COL 128.2 HELP
          "Help"
     Btn_Done AT ROW 2.1 COL 133.8 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 4.14 COL 2.4 HELP
          "Select Waiting Orders"
     LC_Order AT ROW 4.62 COL 115.6 COLON-ALIGNED
     ORDHDR.Order_Date AT ROW 5.71 COL 115.6 COLON-ALIGNED
          LABEL "Date"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     Lc_type AT ROW 6.81 COL 115.6 COLON-ALIGNED
     Bn_FundManager AT ROW 8 COL 111 HELP
          "Fund Statement of Account"
     Btn_Process AT ROW 9.1 COL 111 HELP
          "Process Orders"
     Btn_ModConf AT ROW 10.19 COL 111 HELP
          "Process Orders"
     ORD_PIN AT ROW 11.24 COL 7.6 COLON-ALIGNED
     Desc_Pin AT ROW 11.24 COL 21.2 COLON-ALIGNED NO-LABEL
     ord_Acc_Key AT ROW 11.24 COL 80.4 COLON-ALIGNED
     Btn_PrntConf AT ROW 11.29 COL 111 HELP
          "Print Confirmation"
     T-OrdDet.Order_Libelle AT ROW 12.38 COL 16.8 COLON-ALIGNED FORMAT "X(100)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 90.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     Btn_Confirm AT ROW 12.38 COL 111 HELP
          "Confirm Orders Processing"
     TRN-BRW AT ROW 13.52 COL 2.8
     TG-ProError AT ROW 18.71 COL 4.6
     PIN-FM AT ROW 18.86 COL 24.6 COLON-ALIGNED
     Desc_Pin-2 AT ROW 18.86 COL 38 COLON-ALIGNED NO-LABEL
     lc_msg AT ROW 19.52 COL 4 NO-LABEL
     BRW-PLACE AT ROW 20.24 COL 3
     ORDER-FILL AT ROW 2.24 COL 112.2 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.71 COL 2.4
     RECT-150 AT ROW 19.05 COL 2.8
     RECT-152 AT ROW 4.24 COL 110.2
     RECT-153 AT ROW 7.91 COL 110.2
     " Order" VIEW-AS TEXT
          SIZE 7 BY .67 AT ROW 3.95 COL 111.2
          FGCOLOR 0 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.4 BY 24.81
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-Cur B "?" ? ims CURRENCY
      TABLE: T-OrdDet T "NEW SHARED" NO-UNDO ims ORDDET
      TABLE: t-ordplace T "NEW SHARED" NO-UNDO ims ORDPLACE
      TABLE: T-ORDTRN T "NEW SHARED" NO-UNDO ims ORDTRN
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Orders Confirmation"
         COLUMN             = 37.6
         ROW                = 7.33
         HEIGHT             = 24.81
         WIDTH              = 141.4
         MAX-HEIGHT         = 32.86
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 32.86
         VIRTUAL-WIDTH      = 204.8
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
   FRAME-NAME L-To-R                                                    */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB TRN-BRW Btn_Confirm MAIN-FRAME */
/* BROWSE-TAB BRW-PLACE lc_msg MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       BRW-PLACE:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 8
       BRW-PLACE:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR BUTTON B_ORDER IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Desc_Pin IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Desc_Pin-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       lc_msg:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Order IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Lc_type IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDHDR.Order_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN T-OrdDet.Order_Libelle IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN ord_Acc_Key IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORD_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN PIN-FM IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRW-PLACE
/* Query rebuild information for BROWSE BRW-PLACE
     _TblList          = "Temp-Tables.t-ordplace,ims.CURRENCY WHERE Temp-Tables.t-ordplace ...,ims.FUNDS WHERE Temp-Tables.t-ordplace ...,ims.PERSONS OF Temp-Tables.t-ordplace"
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER, OUTER, OUTER"
     _OrdList          = "Temp-Tables.t-ordplace.FundCode|yes"
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.t-ordplace.CurCode"
     _JoinCode[3]      = "ims.FUNDS.FundCode = Temp-Tables.t-ordplace.FundCode"
     _FldNameList[1]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" "X(6)" "character" ? ? 1 ? ? 1 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.t-ordplace.FundCode
"t-ordplace.FundCode" "F/I Code" "X(11)" "character" ? ? 1 ? ? 1 no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.t-ordplace.Placed_Trns
"t-ordplace.Placed_Trns" "Trans" ? "character" ? ? 1 ? ? 1 no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.t-ordplace.Received_Part
"t-ordplace.Received_Part" "Trns. /  Part" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 9 1 9 15 1 yes ? no no "13.8" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.t-ordplace.SBIDPValue
"t-ordplace.SBIDPValue" ? ? "decimal" ? 9 1 9 15 1 yes ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.t-ordplace.SASKPValue
"t-ordplace.SASKPValue" ? ? "decimal" ? 9 1 9 15 1 yes ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.t-ordplace.Received_Amounts
"t-ordplace.Received_Amounts" "Trns. Amount" ? "decimal" ? 9 1 9 15 1 yes ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.t-ordplace.Received_VDATE
"t-ordplace.Received_VDATE" "  Value   Date" ? "date" ? 9 1 9 15 1 yes ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.t-ordplace.Received_Units
"t-ordplace.Received_Units" ? ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? ? 1 ? ? 1 no ? no no "18.6" yes no no "U" "" ""
     _FldNameList[10]   > Temp-Tables.t-ordplace.Placed_Part
"t-ordplace.Placed_Part" ? ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 12 1 12 15 1 no ? no no "15.4" yes no no "U" "" ""
     _FldNameList[11]   > Temp-Tables.t-ordplace.Placed_Units
"t-ordplace.Placed_Units" ? ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 12 1 12 15 1 no ? no no "13.4" yes no no "U" "" ""
     _FldNameList[12]   > Temp-Tables.t-ordplace.Placed_Amounts
"t-ordplace.Placed_Amounts" ? ? "decimal" ? 12 1 12 15 1 no ? no no "17.8" yes no no "U" "" ""
     _FldNameList[13]   > Temp-Tables.t-ordplace.Stock_Units_after
"t-ordplace.Stock_Units_after" ? "(>>>>>>>>>>>9.9<<<<<<<<)" "decimal" ? 12 1 12 15 1 no ? no no "16.8" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE BRW-PLACE */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-OrdDet,ims.CURRENCY WHERE Temp-Tables.T-OrdDet ...,ims.CODES WHERE Temp-Tables.T-OrdDet ...,ims.ORDHDR WHERE Temp-Tables.T-OrdDet ...,ims.PERSONS WHERE ims.ORDHDR ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER, OUTER, OUTER, OUTER"
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.T-OrdDet.Acc_CurCode"
     _JoinCode[3]      = "ims.CODES.Tbl_Name = ""ORDDET_STATUS""
AND ims.CODES.Code = Temp-Tables.T-OrdDet.OrdDet_Status"
     _JoinCode[4]      = "ims.ORDHDR.Fiscal_Year = Temp-Tables.T-OrdDet.Fiscal_Year
AND ims.ORDHDR.Station_No = Temp-Tables.T-OrdDet.Station_No
AND ims.ORDHDR.Order_No = Temp-Tables.T-OrdDet.Order_No
"
     _JoinCode[5]      = "ims.PERSONS.PIN = ims.ORDHDR.PIN"
     _FldNameList[1]   > "_<CALC>"
"IF (T-ORDDET.OrdDet_Type =  ""S"") THEN (""Sale"") ELSE (""Purchase"")" " Type" "X(11)" ? ? ? ? ? ? ? no ? no no "8.8" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-OrdDet.FundCode
"T-OrdDet.FundCode" "F/I C o d e" ? "character" ? ? ? ? ? ? no ? no no "11" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-OrdDet.OrdDet_Unit
"T-OrdDet.OrdDet_Unit" " Nbr of Units" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? ? ? ? ? ? no ? no no "16.2" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-OrdDet.OrdDet_Perc
"T-OrdDet.OrdDet_Perc" " Pct" ">>>9.99%" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-OrdDet.OrdDet_Amount
"T-OrdDet.OrdDet_Amount" " Amount" ? "decimal" ? ? ? ? ? ? no ? no no "17" yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-OrdDet.MinTrnDate
"T-OrdDet.MinTrnDate" "Min.  X/Date" ? "date" ? 9 8 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CODES.Eng_Full
"CODES.Eng_Full" " Status" "X(15)" "character" ? 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _TblList          = "Temp-Tables.T-OrdDet"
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
     _TblList          = "Temp-Tables.T-ORDTRN,Temp-Tables.T-Cur WHERE Temp-Tables.T-ORDTRN ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER"
     _JoinCode[2]      = "T-Cur.Cur_Code = T-ORDTRN.Acc_CurCode"
     _FldNameList[1]   > "_<CALC>"
"T-ORDTRN.ORDTRN_Fiscal + ""-"" + STRING(T-ORDTRN.ORDTRN_Station,""9999"") + ""-"" +  TRIM(STRING(T-ORDTRN.OrdTRN_no,"">>>>>>9"")) + ""-"" + 
TRIM(STRING(T-ORDTRN.OrdTRN_SEQ,"">>9""))" " Transaction" "x(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ORDTRN.FundCode
"T-ORDTRN.FundCode" "F/I Code" ? "character" ? ? ? ? ? ? no ? no no "11.6" yes no no "U" "" ""
     _FldNameList[3]   = Temp-Tables.T-ORDTRN.Acc_Key
     _FldNameList[4]   > Temp-Tables.T-ORDTRN.OrdTrn_Unit
"T-ORDTRN.OrdTrn_Unit" "Transaction Units" ? "decimal" ? ? ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   = Temp-Tables.T-ORDTRN.Value_Date
     _FldNameList[6]   > Temp-Tables.T-Cur.Cur_Short
"T-Cur.Cur_Short" "C/Y" ? "character" ? ? ? ? ? ? no ? no no "7" yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" "Transaction Value" ? "decimal" ? ? ? 12 15 ? no ? no no "22.8" yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-ORDTRN.OrdTrn_Fees
"T-ORDTRN.OrdTrn_Fees" "Transaction Fees" ? "decimal" ? ? ? ? ? ? no ? no no "17" yes no no "U" "" ""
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
&Scoped-define SELF-NAME Bn_FundManager
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FundManager MAIN-WIN
ON CHOOSE OF Bn_FundManager IN FRAME MAIN-FRAME /* Fund Manager Confirmation */
DO:
   DEF VAR LD_ASKRATE AS DEC NO-UNDO.
   DEF VAR LD_BIDRATE AS DEC NO-UNDO.
   DEF VAR LL_LEAVE AS LOG NO-UNDO.
   
   FOR EACH T-ORDPLACE:
       IF t-ordplace.Received_Part = 0 AND t-ordplace.received_amount = 0 AND
           t-ordplace.SASKPValue   = 0 AND t-ordplace.SBIDPValue      = 0 THEN NEXT.
       
       IF (t-ordplace.Received_Part = 0 AND t-ordplace.received_amount > 0) OR
          (t-ordplace.Received_Part > 0 AND t-ordplace.received_amount = 0) OR
           t-ordplace.SASKPValue = 0    OR  t-ordplace.SBIDPValue = 0       OR
           T-ORDPLACE.received_vdate = ? THEN DO:
           MESSAGE "Could not Process Unless you specify all fields correctly ?".
           return no-apply.
        END.
   END.
   FIXRATES:
   DO TRANSACTION:
        for each t-ordplace no-lock,
            EACH FUNDS WHERE FUNDS.FUNDCODE = t-ordplace.fundcode NO-LOCK:
            IF t-ordplace.SASKPValue <> 0 THEN DO:
                 ASSIGN LD_ASKRATE = ROUND(t-ordplace.SASKPValue / MAX(FUNDS.OfferCoefficient,1),6)
                        LD_BIDRATE = ROUND(t-ordplace.SBIDPValue / MAX(FUNDS.OfferCoefficient,1),6).
                 RUN UPDATE_FUNDRATE (t-ordplace.fundcode,LD_ASKRATE,LD_BIDRATE,T-ORDPLACE.received_vdate).
                 IF RETURN-VALUE <> "" THEN DO:
                    ASSIGN LL_LEAVE = TRUE.
                    UNDO FIXRATES, LEAVE FIXRATES.
                 END.
            END.     
        end.
   END.  
   IF LL_LEAVE THEN RETURN NO-APPLY.
   for each t-ordplace no-lock,
       EACH FUNDS WHERE FUNDS.FUNDCODE = t-ordplace.fundcode NO-LOCK:
       IF t-ordplace.SASKPValue = 0 THEN DO:
            FOR each t-orddet where t-orddet.fundcode = t-ordplace.fundcode:
                DELETE T-ORDDET.
            END.
       END.
       ELSE DO:
/*            ASSIGN LD_ASKRATE = ROUND(t-ordplace.SASKPValue / MAX(FUNDS.OfferCoefficient,1),6)
 *                    LD_BIDRATE = ROUND(t-ordplace.SBIDPValue / MAX(FUNDS.OfferCoefficient,1),6).
 *             RUN UPDATE_FUNDRATE (t-ordplace.fundcode,LD_ASKRATE,LD_BIDRATE,T-ORDPLACE.received_vdate).
 *             IF RETURN-VALUE <> "" THEN DO:
 *                RETURN NO-APPLY.
 *             END.*/
            FOR each t-orddet where t-orddet.fundcode = t-ordplace.fundcode,
                EACH ORDHDR WHERE ORDHDR.Fiscal_Year = t-ORDDET.Fiscal_Year AND
                                  ORDHDR.Station_No  = t-ORDDET.Station_No  AND 
                                  ORDHDR.Order_No    = t-ORDDET.Order_No and 
                                  ordhdr.pin         = t-ordplace.pin and
                                  ordhdr.acc_key     = "" NO-LOCK:
                ASSIGN T-ORDDET.ORDDET_UNIT = T-ORDPLACE.RECEIVED_UNITS
                       T-ORDDET.ORDORG_UNIT = T-ORDPLACE.RECEIVED_UNITS
                       T-OrdDet.OrdDet_Amount = t-ordplace.received_amount
                       T-OrdDet.OrdOrg_Amount = t-ordplace.received_amount.
            END.
       END.     
   end.
   for each t-ordplace :
       IF t-ordplace.SASKPValue = 0 THEN DELETE T-ORDPLACE.
   END.
   assign t-ordplace.Received_Part:read-only in browse BRW-PLACE = true
          t-ordplace.SASKPValue:read-only in browse BRW-PLACE    = true
          t-ordplace.SBIDPValue:read-only in browse BRW-PLACE    = true
          t-ordplace.Received_Amounts:read-only in browse BRW-PLACE  = true
          t-ordplace.Received_VDATE:read-only in browse BRW-PLACE    = true
          l_confirm = true.
   RUN OPEN_QUERY.
   {&OPEN-QUERY-BRW-PLACE}
   run update_buttons.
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


&Scoped-define BROWSE-NAME BRW-PLACE
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BRW-PLACE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-PLACE MAIN-WIN
ON ROW-DISPLAY OF BRW-PLACE IN FRAME MAIN-FRAME
DO:
  /*assign T-ORDPLACE.Stock_Units_after:fgcolor in browse brw-place = (if T-ORDPLACE.Stock_Units_after < 0 then 15 else 12)
         T-ORDPLACE.Stock_Units_after:bgcolor in browse brw-place = (if T-ORDPLACE.Stock_Units_after < 0 then 12 else 15)
         T-ORDPLACE.Stock_Units_before:fgcolor in browse brw-place = (if T-ORDPLACE.Stock_Units_before < 0 then 15 else 12)
         T-ORDPLACE.Stock_Units_before:bgcolor in browse brw-place = (if T-ORDPLACE.Stock_Units_before < 0 then 12 else 15).*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-PLACE MAIN-WIN
ON ROW-LEAVE OF BRW-PLACE IN FRAME MAIN-FRAME
DO:
  def var ld_amt as dec  no-undo.
  def var ld     as date no-undo.
  IF DECIMAL(t-ordplace.received_part:SCREEN-VALUE IN BROWSE BRW-PLACE) <> t-ordplace.received_part THEN DO:  
 /*IF DECIMAL(t-ordplace.received_part:SCREEN-VALUE IN BROWSE BRW-PLACE) >= 0 THEN DO:*/
     ASSIGN t-ordplace.received_part.
     IF T-ORDPLACE.Placed_Part = 0 AND t-ordplace.received_part <> 0 THEN DO:
        MESSAGE " No placement originaly done !!".
        ASSIGN t-ordplace.received_part = 0.
        display t-ordplace.received_part with BROWSE BRW-PLACE .
        RETURN NO-APPLY.
     END.
     ASSIGN T-ORDPLACE.received_Units = t-ordplace.received_Part * MAX(FUNDS.OfferCoefficient,1).
     display T-ORDPLACE.received_Units with BROWSE BRW-PLACE .
  end.
  if DECIMAL(t-ordplace.SASKPValue:screen-value IN BROWSE BRW-PLACE) <> t-ordplace.SASKPValue then do:
     ASSIGN t-ordplace.SASKPValue
            t-ordplace.SBIDPValue.
     if t-ordplace.SBIDPValue > 0 and t-ordplace.SASKPValue < t-ordplace.SBIDPValue then do:
        MESSAGE " Invalid ASK Rate < Bid Rate ! ".
        ASSIGN t-ordplace.SASKPValue = 0.
        display t-ordplace.SASKPValue with BROWSE BRW-PLACE .
        RETURN NO-APPLY.
     end.
  end.
  if DECIMAL(t-ordplace.SBIDPValue:screen-value IN BROWSE BRW-PLACE) <> t-ordplace.SBIDPValue then do:
     ASSIGN t-ordplace.SBIDPValue
            t-ordplace.SASKPValue.
     if t-ordplace.SASKPValue > 0 and t-ordplace.SASKPValue < t-ordplace.SBIDPValue then do:
        MESSAGE " Invalid BID Rate > ASK Rate ! ".
        ASSIGN  t-ordplace.SBIDPValue = 0.
        display t-ordplace.SBIDPValue with BROWSE BRW-PLACE .
        RETURN NO-APPLY.
     end.
  end.
  IF DECIMAL(t-ordplace.received_amount:SCREEN-VALUE IN BROWSE BRW-PLACE) <> t-ordplace.received_amount THEN DO:
     ASSIGN t-ordplace.received_amount
            ld_amt = (if t-ordplace.placed_trns = "P" THEN t-ordplace.SASKPValue ELSE t-ordplace.SBIDPValue)
            ld_amt = round(t-ordplace.received_part * ld_amt,2).
     IF T-ORDPLACE.Placed_Part = 0 AND t-ordplace.received_amount <> 0 THEN DO:
        MESSAGE " No placement originaly done !!".
        ASSIGN  t-ordplace.received_amount = 0.
        display t-ordplace.received_amount with BROWSE BRW-PLACE .
        RETURN NO-APPLY.
     END.
     if ld_amt >  t-ordplace.received_amount AND t-ordplace.placed_trns = "P" then do:
        MESSAGE " Invalid Amount ! Calculated amount is:" ld_amt.
        ASSIGN t-ordplace.received_amount = 0.
        display t-ordplace.received_amount with BROWSE BRW-PLACE .
        RETURN NO-APPLY.
     end.
     if ld_amt < t-ordplace.received_amount AND t-ordplace.placed_trns = "S" then do:
        MESSAGE " Invalid Amount ! Calculated amount is:" ld_amt.
        ASSIGN t-ordplace.received_amount = 0.
        display t-ordplace.received_amount with BROWSE BRW-PLACE .
        RETURN NO-APPLY.
     end.
     IF (t-ordplace.received_amount > 0 AND t-ordplace.received_part = 0) OR
        (t-ordplace.received_amount = 0 AND t-ordplace.received_part > 0) THEN DO:
         MESSAGE " Invalid Amount or number of part !".
         RETURN NO-APPLY.
     END.
     display t-ordplace.received_amount with BROWSE BRW-PLACE .
  end.
  IF DATE(t-ordplace.received_vdate:SCREEN-VALUE IN BROWSE BRW-PLACE) <> t-ordplace.received_vdate THEN DO:
     ASSIGN t-ordplace.received_vdate.
     if t-ordplace.received_vdate = ? or (NOT gl_develop AND (
        t-ordplace.received_vdate > today OR 
        t-ordplace.received_vdate < t-ordplace.ordplace_date)) then do:
        MESSAGE " Invalid Value Date! " .
        ASSIGN t-ordplace.received_vdate = ?.
        display t-ordplace.received_vdate with BROWSE BRW-PLACE .
        RETURN NO-APPLY.
     end.
     assign Ld = GetNewDate(funds.calcode, t-ordplace.received_vdate, "0D", TRUE, TRUE, FALSE).
     if ld <> t-ordplace.received_vdate then do:
        MESSAGE "Attention! Introduced value date is not a working day as the fund calendar! " .
     end.
     display T-ORDPLACE.received_vdate with BROWSE BRW-PLACE .
  end.
  apply "value-changed" to brw-place.
  brw-place:refresh().

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-PLACE MAIN-WIN
ON VALUE-CHANGED OF BRW-PLACE IN FRAME MAIN-FRAME
DO:
  do with frame main-frame:
     if available persons then assign Desc_Pin-2 = {incl\fullname.i}
                                         pin-fm  = t-ordplace.pin.
        else                   assign Desc_Pin-2 = ""
                                         pin-fm  = 0.
     display pin-fm Desc_Pin-2.
  end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Confirm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Confirm MAIN-WIN
ON CHOOSE OF Btn_Confirm IN FRAME MAIN-FRAME /* Process Ordres */
DO:
    LL_Work = no.
    MESSAGE "Sure you want to Process Orders ?" 
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
           UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.

    HIDE BRW-PLACE pin-fm Desc_Pin-2. 
    VIEW LC_MSG TG-ProError RECT-150.
    for each t-orddet ,
        EACH ordhdr where ORDHDR.Fiscal_Year = t-ORDDET.Fiscal_Year and
                          ORDHDR.Station_No  = t-ORDDET.Station_No and
                          ORDHDR.Order_No    = t-ORDDET.Order_No  no-lock:
        find orddet where ORDDET.Fiscal_Year = t-ORDDET.Fiscal_Year and
                          ORDDET.Station_No  = t-ORDDET.Station_No and
                          ORDDET.Order_No    = t-ORDDET.Order_No and
                          ORDDET.Order_Seq   = t-ORDDET.Order_Seq no-lock no-error.
        if available orddet then do:
           IF ORDHDR.PIN = F_PIN AND ORDHDR.ACC_KEY = "" THEN 
                ASSIGN  T-ORDDET.ORDDET_STATUS = "L"
                        t-orddet.order_libelle = orddet.order_libelle.
           ELSE BUFFER-COPY ORDDET TO T-ORDDET.
        end.
        else do:
              message "Could not find Order detail record !!!".
              return no-apply.
        end.
    end.
    FOR EACH T-ORDTRN:
        DELETE T-ORDTRN.
    END.
    APPLY "CHOOSE" TO Bn_FundManager.
    
    RUN CONFIRM_ORDER.
    IF RETURN-VALUE = "" THEN DO:
       RUN insur\funds\prt_ordeconf.p. 
    END.
    
    assign TG-ProError = (RETURN-VALUE <> "")
           TG-ProError:screen-value = string(TG-ProError).
    
    run open_query.
    {&OPEN-QUERY-TRN-BRW}
    
    LC_MSG:screen-value = LC_MSG.
    HIDE BRW-PLACE Desc_Pin-2 PIN-FM.
    VIEW LC_MSG TG-ProError RECT-150.
    RUN Update_Buttons.
    IF NOT TG-ProError THEN   APPLY "CLOSE":U TO THIS-PROCEDURE.
    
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


&Scoped-define SELF-NAME Btn_ModConf
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ModConf MAIN-WIN
ON CHOOSE OF Btn_ModConf IN FRAME MAIN-FRAME /* Modify Confirmation */
DO:
    assign l_confirm = false.
    run tmpdet_query.
    run update_buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_PrntConf
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_PrntConf MAIN-WIN
ON CHOOSE OF Btn_PrntConf IN FRAME MAIN-FRAME /* Print Confirmation */
DO:
    RUN insur\funds\prt_ordeconf.p. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Process
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Process MAIN-WIN
ON CHOOSE OF Btn_Process IN FRAME MAIN-FRAME /* Simulate Orders */
DO:
    HIDE BRW-PLACE pin-fm Desc_Pin-2. 
    VIEW LC_MSG TG-ProError RECT-150.
    for each t-orddet ,
        EACH ordhdr where ORDHDR.Fiscal_Year = t-ORDDET.Fiscal_Year and
                          ORDHDR.Station_No  = t-ORDDET.Station_No and
                          ORDHDR.Order_No    = t-ORDDET.Order_No  no-lock:
        find orddet where ORDDET.Fiscal_Year = t-ORDDET.Fiscal_Year and
                          ORDDET.Station_No  = t-ORDDET.Station_No and
                          ORDDET.Order_No    = t-ORDDET.Order_No and
                          ORDDET.Order_Seq   = t-ORDDET.Order_Seq no-lock no-error.
        if available orddet then do:
           IF ORDHDR.PIN = F_PIN AND ORDHDR.ACC_KEY = "" THEN 
                ASSIGN  T-ORDDET.ORDDET_STATUS = "L"
                        t-orddet.order_libelle = orddet.order_libelle.
           ELSE BUFFER-COPY ORDDET TO T-ORDDET.
        end.
        else do:
              message "Could not find Order detail record !!!".
              return no-apply.
        end.
    end.
    FOR EACH T-ORDTRN:
        DELETE T-ORDTRN.
    END.
    APPLY "CHOOSE" TO Bn_FundManager.
    RUN Insur\Funds\ProcessOrder.p (LD_VDATE,"L","","",0,0,TRUE,OUTPUT LC_MSG).
    assign TG-ProError = (RETURN-VALUE = "ERROR")
           TG-ProError:screen-value = string(TG-ProError).
    run open_query.
    {&OPEN-QUERY-TRN-BRW}
    LC_MSG:screen-value = LC_MSG.
    IF NOT TG-ProError THEN DO:
       HIDE LC_MSG TG-ProError RECT-150.
       VIEW BRW-PLACE Desc_Pin-2.
       {&OPEN-QUERY-BRW-PLACE}
       apply "value-changed" to brw-place.
    END.
    RUN Update_Buttons.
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


&Scoped-define SELF-NAME F_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_PIN MAIN-WIN
ON HELP OF F_PIN IN FRAME MAIN-FRAME /* Fund Manager Pin */
DO:
  &SCOPED-DEFINE DESC-FIELD         Desc_Pin-2
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl\PINhelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_PIN MAIN-WIN
ON LEAVE OF F_PIN IN FRAME MAIN-FRAME /* Fund Manager Pin */
DO:
     &SCOPED-DEFINE DESC-FIELD         Desc_Pin-2
     &SCOPED-DEFINE DISPLAY-MSG        yes
     {incl\PINLeave.i}
     &UNDEFINE DESC-FIELD
     &UNDEFINE DISPLAY-MSG
     assign F_PIN. 
     run tmpdet_query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_REF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_REF MAIN-WIN
ON LEAVE OF F_REF IN FRAME MAIN-FRAME /* Reference No. */
DO:
  assign {&self-name}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   LC_ENTRY = "D".
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     {incl\TM-Add.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  {incl\TM-MNVCh.i}
  IF LC_ENTRY = "D" AND AVAILABLE T-OrdDet AND T-OrdDet.OrdDet_Status = "P" THEN DO:
     FIND FIRST T-ORDTRN WHERE T-ORDTRN.FISCAL_YEAR = T-OrdDet.FISCAL_YEAR
                           AND T-ORDTRN.STATION_NO  = T-OrdDet.STATION_NO
                           AND T-ORDTRN.ORDER_NO    = T-OrdDet.ORDER_NO
                           AND T-ORDTRN.ORDER_SEQ   = T-OrdDet.ORDER_SEQ
                           AND T-ORDTRN.ACC_KEY     = ORDHDR.ACC_KEY
                           AND T-ORDTRN.FUNDCODE    = T-ORDDET.FUNDCODE
                         NO-LOCK NO-ERROR.
     IF AVAILABLE T-ORDTRN THEN DO:
        REPOSITION TRN-BRW TO RECID RECID(T-ORDTRN).
     END.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-ProError
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-ProError MAIN-WIN
ON VALUE-CHANGED OF TG-ProError IN FRAME MAIN-FRAME /* Proccessing Message */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TRN-BRW
&Scoped-define SELF-NAME TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW MAIN-WIN
ON ENTRY OF TRN-BRW IN FRAME MAIN-FRAME
DO:
   LC_ENTRY = "T".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW MAIN-WIN
ON VALUE-CHANGED OF TRN-BRW IN FRAME MAIN-FRAME
DO:
  IF LC_ENTRY = "T" AND AVAILABLE T-OrdTRN  THEN DO:
     FIND FIRST T-ORDDET WHERE T-ORDDET.FISCAL_YEAR = T-OrdTRN.FISCAL_YEAR
                           AND T-ORDDET.STATION_NO  = T-OrdTRN.STATION_NO
                           AND T-ORDDET.ORDER_NO    = T-OrdTRN.ORDER_NO
                           AND T-ORDDET.ORDER_SEQ   = T-OrdTRN.ORDER_SEQ
                         NO-LOCK NO-ERROR.
     REPOSITION MAIN-BRW TO RECID RECID(T-ORDDET).
     APPLY "VALUE-CHANGED" TO MAIN-BRW.
/*     find persons where persons.pin = t-ordtrn.pin no-lock no-error.
 *      if available persons then 
 *         do with frame main-frame:
 *            assign Desc_Pin = {incl\fullname.i}.
 *            display Desc_Pin.
 *         end.
 *      else 
 *         do with frame main-frame:
 *            assign Desc_Pin = "".
 *            display Desc_Pin.
 *         end.*/
  END.
   IF AVAILABLE T-OrdTRN  THEN DO:
     find persons where persons.pin = T-ORDTRN.pin no-lock no-error.
     if available persons then ASSIGN DESC_PIN  = {incl\fullname.i}
                                      ORD_PIN   = T-ORDTRN.PIN.
                          ELSE ASSIGN DESC_PIN  = ""
                                      ORD_PIN   = 0.
    assign ord_Acc_Key = t-ordtrn.acc_key.
    DISPLAY DESC_PIN ORD_PIN ord_Acc_Key WITH FRAME MAIN-FRAME.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRW-PLACE
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN LD_VDATE = TODAY.
/*RUN TMPDET_Query.*/

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

/*{Incl\void.msc}                   /* MAIN  Table SPECIAL Code - Void file */*/
{insur\funds\Confirm_Orders.msc}    /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AccountStatement MAIN-WIN 
PROCEDURE AccountStatement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

def var ld_sdate as date no-undo.
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE T-OrdDet THEN RETURN "".
   ld_sdate = DATE(MONTH(TODAY),1, YEAR(TODAY)).
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (ORDHDR.PIN,ORDHDR.Acc_Key,T-OrdDet.Fundcode, LD_sDate).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CONFIRM_ORDER MAIN-WIN 
PROCEDURE CONFIRM_ORDER :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF VAR LC_PARAM AS CHAR NO-UNDO.
    DEF VAR LL_FV    AS LOG  NO-UNDO.

    CONF-ORDER:
    DO TRANSACTION 
       ON ERROR  UNDO CONF-ORDER, LEAVE CONF-ORDER
       ON ENDKEY UNDO CONF-ORDER, LEAVE CONF-ORDER
       ON STOP   UNDO CONF-ORDER, LEAVE CONF-ORDER
       ON QUIT   UNDO CONF-ORDER, LEAVE CONF-ORDER
       WITH FRAME MAIN-FRAME:
        
       /* FAIRE VALUE CHANGE */
       FOR EACH T-ORDPLACE where t-ordplace.SASKPValue > 0 NO-LOCK:
            RUN INSUR\FUNDS\COMPUTFV.P(T-ORDPLACE.RECEIVED_VDATE,"M",T-ORDPLACE.FundCode,OUTPUT LC_MSG).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO CONF-ORDER, RETURN LC_MSG.
            END.
            ASSIGN LL_FV = FALSE. 
            FOR EACH T-FUNDMR_DET NO-LOCK:
                IF T-FUNDMR_DET.MR_VALUE <> 0 THEN DO:
                   ASSIGN LL_FV = TRUE. 
                   LEAVE.
                END.
            END.
            IF LL_FV THEN DO:
                ASSIGN LC_PARAM = "TYPE = F" + "#" +
                                  "PROCS_DATE = "  + STRING(T-ORDPLACE.RECEIVED_VDATE)       + "#" +
                                  "ACTG_DATE = "   + STRING(TODAY) + "#".
                RUN insur\funds\GEN_FUND_ACTG.P("FV",LC_PARAM).
                IF RETURN-VALUE <> "" THEN DO:
                   LC_MSG = RETURN-VALUE.
                   UNDO CONF-ORDER, RETURN RETURN-VALUE.
                END.
            END.
       END.
            
       RUN Insur\Funds\ProcessOrder.p (LD_VDATE,"L","","",0,0,FALSE,OUTPUT LC_MSG).
       IF RETURN-VALUE <> "" OR LC_MSG <> "" THEN DO:
          UNDO CONF-ORDER, RETURN RETURN-VALUE.
       END.

       for each t-orddet WHERE T-ORDDET.OrdDet_Amount = 0 AND T-OrdDet.OrdDet_Unit = 0 NO-LOCK,
           EACH ordhdr where ORDHDR.Fiscal_Year = t-ORDDET.Fiscal_Year and
                             ORDHDR.Station_No  = t-ORDDET.Station_No and
                             ORDHDR.Order_No    = t-ORDDET.Order_No AND
                             ORDHDR.PIN         = F_PIN AND 
                             ORDHDR.ACC_KEY     = "" :

           find orddet where ORDDET.Fiscal_Year = t-ORDDET.Fiscal_Year and
                             ORDDET.Station_No  = t-ORDDET.Station_No and
                             ORDDET.Order_No    = t-ORDDET.Order_No and
                             ORDDET.Order_Seq   = t-ORDDET.Order_Seq
                             no-WAIT no-error.
           if available orddet then do:
              ASSIGN ORDDET.ORDDET_STATUS = "P"
                     ORDDET.ORDDET_SDATE = TODAY.
           END.
           FIND FIRST ORDDET WHERE ORDDET.Fiscal_Year   = t-ORDDET.Fiscal_Year and
                                   ORDDET.Station_No    = t-ORDDET.Station_No and
                                   ORDDET.Order_No      = t-ORDDET.Order_No   and
                                   ORDDET.ORDDET_STATUS <> "P" NO-LOCK NO-ERROR.
           IF NOT AVAILABLE ORDDET THEN DO:
              ASSIGN  ORDHDR.OrdHdr_Status = "P"    
                      ORDHDR.OrdHdr_SDate  = TODAY.
           END.
       end.

       FOR EACH T-ORDPLACE where t-ordplace.SASKPValue > 0 NO-LOCK:
           FIND ORDPLACE WHERE ORDPLACE.ORDPLACE_NO  = T-ORDPLACE.ORDPLACE_NO AND
                               ORDPLACE.ORDPLACE_SEQ = T-ORDPLACE.ORDPLACE_SEQ
                               EXCLUSIVE NO-WAIT NO-ERROR.
           IF AVAILABLE ORDPLACE THEN DO:
               ASSIGN ORDPLACE.ORDPLACE_STATUS  = "P"
                      ORDPLACE.ORDPLACE_SDATE   = TODAY
                      ORDPLACE.RECEIVED_PART    = T-ORDPLACE.RECEIVED_PART
                      ORDPLACE.RECEIVED_UNITS   = T-ORDPLACE.RECEIVED_UNITS
                      ORDPLACE.RECEIVED_AMOUNTS = T-ORDPLACE.RECEIVED_AMOUNTS
                      ORDPLACE.RECEIVED_VDATE   = T-ORDPLACE.RECEIVED_VDATE
                      ORDPLACE.SBIDPVALUE       = T-ORDPLACE.SBIDPVALUE
                      ORDPLACE.SASKPVALUE       = T-ORDPLACE.SASKPVALUE.
           END.
       END.
 /* Generate Accounting with Fund Manager */
       ASSIGN LC_PARAM = "ORDPLACENO = " + STRING(F_REF) + "#" +
                         "PIN = " + STRING(F_PIN) + "#".
       FOR EACH A-ORDTRN:
           DELETE A-ORDTRN.
       END.
       FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN     = F_PIN AND 
                               T-ORDTRN.ACC_KEY = ""    AND
                               T-ORDTRN.ORDTRN_TYPE BEGINS "0" NO-LOCK,
           EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE AND
                            FUNDS.FundType = "2" NO-LOCK:
           CREATE A-ORDTRN.
           BUFFER-COPY T-ORDTRN TO A-ORDTRN.
       END.
       FIND FIRST A-ORDTRN NO-LOCK NO-ERROR.
       IF AVAILABLE A-ORDTRN THEN DO:
          RUN insur\funds\GEN_FUND_ACTG.P("F0",LC_PARAM).
          IF RETURN-VALUE <> "" THEN DO:
             ASSIGN LC_MSG = RETURN-VALUE.
             UNDO CONF-ORDER, RETURN RETURN-VALUE.
          END.
       END.
 
  /* Generate Accounting for Profit & Loss */
       ASSIGN LC_PARAM = "ORDPLACENO = " + STRING(F_REF) + "#" +
                         "PIN = " + STRING(F_PIN) + "#".
       FOR EACH A-ORDTRN:
           DELETE A-ORDTRN.
       END.
       FOR EACH t-ordtrn WHERE t-ordtrn.pin          = 0 
                           AND t-ordtrn.acc_key      = "" 
                           AND t-ordtrn.ordtrn_value <> round(t-ordtrn.ordtrn_br_value,2)
                           NO-LOCK,
           EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE AND
                            FUNDS.FundType = "2" NO-LOCK:
           CREATE A-ORDTRN.
           BUFFER-COPY T-ORDTRN TO A-ORDTRN.
       END.
       FIND FIRST A-ORDTRN NO-LOCK NO-ERROR.
       IF AVAILABLE A-ORDTRN THEN DO:
          RUN insur\funds\GEN_FUND_ACTG.P("FP",LC_PARAM).
          IF RETURN-VALUE <> "" THEN DO:
             ASSIGN LC_MSG = RETURN-VALUE.
             UNDO CONF-ORDER, RETURN RETURN-VALUE.
          END.
       END.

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
  DISPLAY F_REF F_PIN LC_Order Lc_type ORD_PIN Desc_Pin ord_Acc_Key TG-ProError 
          PIN-FM Desc_Pin-2 lc_msg 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ORDHDR THEN 
    DISPLAY ORDHDR.Order_Date 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE T-OrdDet THEN 
    DISPLAY T-OrdDet.Order_Libelle 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete F_REF F_PIN B_Reports B_HELP Btn_Done 
         MAIN-BRW Bn_FundManager Btn_Process Btn_ModConf Btn_PrntConf 
         Btn_Confirm TRN-BRW TG-ProError lc_msg BRW-PLACE RECT-150 RECT-152 
         RECT-153 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  IF AVAILABLE T-OrdDet THEN 
    DISPLAY T-OrdDet.Order_Libelle 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE T-OrdDet.Order_Libelle B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\Funds\Process_orders.oqr

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE TMPDET_QUERY MAIN-WIN 
PROCEDURE TMPDET_QUERY :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-ORDDET:
    DELETE T-ORDDET.
END.
FOR EACH T-ORDTRN:
    DELETE T-ORDTRN.
END.
FOR EACH T-ORDplace:
    DELETE T-ORDplace.
END.

ASSIGN LC_LstFd = ""
       LC_LstCy = ""
       l_confirm = false.

FOR EACH ORDplace WHERE ordplace.ORDPLACE_NO = F_REF and 
                        ordplace.pin = f_pin AND 
                        ORDPLACE.ORDPLACE_STATUS = "W" NO-LOCK:
    CREATE T-ORDplace.
    BUFFER-COPY ORDplace TO T-ORDplace.
    IF NOT GL_DEVELOP THEN ASSIGN T-ORDPLACE.SBIDPVALUE = 0
                                  T-ORDPLACE.SASKPVALUE = 0.
END.
FIND FIRST T-ORDPLACE NO-LOCK NO-ERROR.
IF AVAILABLE T-ORDPLACE THEN DO:
    FOR EACH ORDDET WHERE ORDDET.OrdDet_Status = "L" AND  
                          ORDDET.ORDPLACE_NO = F_REF 
                          USE-INDEX ORDFDSTAT NO-LOCK,
        EACH T-ORDPLACE WHERE T-ordplace.FUNDCODE = ORDDET.FUNDCODE NO-LOCK: 
        CREATE T-ORDDET.
        BUFFER-COPY ORDDET TO T-ORDDET.
        IF LOOKUP(ORDDET.FUNDCODE,LC_LstFd) = 0 THEN LC_LstFd = LC_LstFd + "," + ORDDET.FUNDCODE.
        IF LOOKUP(ORDDET.ACC_CURCODE,LC_LstCy) = 0 THEN LC_LstCy = LC_LstCy + "," + ORDDET.ACC_CURCODE.
    END.
END.    
/*FIND FIRST T-ORDDET NO-LOCK NO-ERROR.
 * IF AVAILABLE T-ORDDET THEN DO:
 *     FOR EACH ORDplace WHERE ordplace.ORDPLACE_NO = F_REF and 
 *                             ordplace.pin = f_pin AND 
 *                             ORDPLACE.ORDPLACE_STATUS = "W" NO-LOCK:
 *         CREATE T-ORDplace.
 *         BUFFER-COPY ORDplace TO T-ORDplace.
 *     END.
 * END.    */
ASSIGN LC_LstFd = SUBSTR(LC_LstFd,2)
       LC_LstCy = SUBSTR(LC_LstCy,2).
RUN OPEN_QUERY.
do with frame main-frame:
   HIDE LC_MSG TG-ProError RECT-150.
   VIEW BRW-PLACE Desc_Pin-2.
END.
{&OPEN-QUERY-TRN-BRW}
{&OPEN-QUERY-BRW-PLACE}
assign t-ordplace.Received_Part:read-only in browse BRW-PLACE = false
       t-ordplace.SASKPValue:read-only in browse BRW-PLACE    = false
       t-ordplace.SBIDPValue:read-only in browse BRW-PLACE    = false
       t-ordplace.Received_Amounts:read-only in browse BRW-PLACE  = false
       t-ordplace.Received_VDATE:read-only in browse BRW-PLACE    = false.

apply "value-changed" to brw-place.
/*do with frame main-frame:
    assign LC_MSG:screen-value = ""
           lc_msg
           TG-ProError = no
           TG-ProError:screen-value = string(TG-ProError).
end.*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateCyRate MAIN-WIN 
PROCEDURE UpdateCyRate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE T-OrdDet THEN RETURN "".
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\SetCyRate.w (LC_LstCy,today).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateFdRate MAIN-WIN 
PROCEDURE UpdateFdRate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE T-OrdDet THEN RETURN "".
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\SetFdRate.w (LC_LstFd,today). /* Proc_Date */
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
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
         Btn_ModConf:SENSITIVE      = ((GL_Develop OR (ENTRY(1,Btn_ModConf:PRIVATE-DATA) = "1")) and l_confirm)
         Btn_Process:SENSITIVE      = ((GL_Develop OR (ENTRY(1,Btn_Process:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDDET and l_confirm)
         Btn_Confirm:SENSITIVE      = ((GL_Develop OR (ENTRY(1,Btn_Confirm:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDTRN AND NOT TG-PROERROR and l_confirm)
         Bn_fundmanager:SENSITIVE   = ((GL_Develop OR (ENTRY(1,Bn_fundmanager:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDDET AND NOT l_confirm)
         Btn_PrntConf:SENSITIVE     = ((GL_Develop OR (ENTRY(1,Btn_Process:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDDET and l_confirm)
         .
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPDATE_FUNDRATE MAIN-WIN 
PROCEDURE UPDATE_FUNDRATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PFUND   AS CHAR NO-UNDO.
DEF INPUT PARAMETER PRATE_ASK  AS DEC  NO-UNDO.
DEF INPUT PARAMETER PRATE_BID  AS DEC  NO-UNDO.
DEF INPUT PARAMETER PD_DATE AS DATE  NO-UNDO.

DEF VAR LL_OK AS LOG NO-UNDO.
DEF VAR iMonth AS INT NO-UNDO.
DEF VAR iFrom  AS INT NO-UNDO.
DEF VAR iDay   AS INT NO-UNDO.
DEF VAR dDiff  AS DEC NO-UNDO.

    FIND FUNDRATE WHERE FUNDRATE.RateYear = STRING(YEAR(PD_DATE),"9999")
                 AND FUNDRATE.FUNDCode    = PFUND
                 AND FUNDRATE.FUNDMonth   = Month(PD_DATE) NO-LOCK NO-ERROR.
    IF AVAILABLE FUNDRATE THEN DO:
        IF FUNDS.MaxAskBidSpread > 0 THEN DO:
           dDiff = PRATE_ASK - PRATE_BID.
           IF dDiff > FUNDS.MaxAskBidSpread THEN DO:
              LL_Work = no.
              MESSAGE "New BID/ASK Values Exceeds Maximum Defined Spread! for Fund: " + FUNDRATE.FUNDCODE SKIP(1)
                      "         Sure you would to Proceed?" SKIP(1) 
                      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                      TITLE "BID/ASK Prices Tolerance Exceeded!" UPDATE LL_Work.
              IF NOT LL_Work THEN RETURN "ERROR".
           END.
        END.
        dDiff = FUNDRATE.SBIDVALUE[Day(PD_DATE)] - PRATE_BID.
        IF FUNDS.MaxRateDiff > 0 AND ABSOLUTE(dDiff) > FUNDS.MaxRateDiff AND
           FUNDRATE.SBIDVALUE[Day(PD_DATE)] > 0 THEN DO:
           LL_Work = no.
           MESSAGE "New BID Price Exceeds Price Variation Tolerance! for Fund: " + FUNDRATE.FUNDCODE SKIP(1)
                   "Sure you would to Proceed?" SKIP(1) 
                   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                   TITLE "Price Variation Tolerance Exceeded!" UPDATE LL_Work.
           IF NOT LL_Work THEN RETURN "ERROR".
        END.
     
        dDiff = FUNDRATE.SASKVALUE[Day(PD_DATE)] - PRATE_ASK.
        IF FUNDS.MaxRateDiff > 0 AND ABSOLUTE(dDiff) > FUNDS.MaxRateDiff AND
           FUNDRATE.SASKVALUE[Day(PD_DATE)] > 0 THEN DO:
           LL_Work = no.
           MESSAGE "New ASK Price Exceeds Price Variation Tolerance! for Fund: " + FUNDRATE.FUNDCODE SKIP(1)
                   "Sure you would to Proceed?" SKIP(1) 
                   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                   TITLE "Price Variation Tolerance Exceeded!" UPDATE LL_Work.
           IF NOT LL_Work THEN RETURN "ERROR".
        END.
    END.

    REPL-FUND:
    DO iMonth = Month(PD_DATE) TO 12:
        FOR EACH FUNDRATE WHERE FUNDRATE.RateYear = STRING(YEAR(PD_DATE),"9999")
                           AND FUNDRATE.FUNDCode    = PFUND
                           AND FUNDRATE.FUNDMonth   >= iMonth EXCLUSIVE:
            ASSIGN iFrom = (IF iMonth = Month(PD_DATE) THEN Day(PD_DATE) ELSE 1).
            REPL-DAY:
            DO iDay = iFrom TO 31:
               Assign FUNDRATE.SBIDVALUE[iDay] = PRATE_BID
                      FUNDRATE.SASKVALUE[iDay] = PRATE_ASK.
            END.
            IF iMonth = Month(PD_DATE) THEN 
               Assign iDay = Day(PD_DATE)
                      FUNDRATE.Updatd_Rate[iDay] = "Y".
        END.
    END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

