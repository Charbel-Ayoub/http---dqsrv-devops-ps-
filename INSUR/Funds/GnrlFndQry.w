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

&SCOPED-DEFINE MODULE           ORDRPROCS
&SCOPED-DEFINE MAIN-TABLE       t-ORDDET
&SCOPED-DEFINE MAIN-KEY         t-ORDDET.FISCAL_YEAR  
&SCOPED-DEFINE MAIN-KEY1        t-ORDDET.STATION_NO
&SCOPED-DEFINE MAIN-KEY2        t-ORDDET.ORDER_NO
&SCOPED-DEFINE MAIN-KEY3        t-ORDDET.ORDER_SEQ

/*&SCOPED-DEFINE MAIN-BY-2        BY T-OrdDet.OrdDet_Status by T-OrdDet.MinTrnDate
 * &SCOPED-DEFINE MAIN-BY-3        BY T-OrdDet.OrdDet_Status by T-OrdDet.fundcode
 * */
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
{insur\funds\gen_actg.i "new"}
{incl\GetCur.i}
DEF BUFFER B-CODES FOR CODES.
DEF VAR LC_ENTRY      AS CHAR NO-UNDO.
DEF VAR LC_LstFd      AS CHAR NO-UNDO.
DEF VAR LC_LstCy      AS CHAR NO-UNDO.
DEF VAR LD_RATE       AS DEC  NO-UNDO.
DEF VAR ll_canprcss   AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME BRW-PLACE

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES t-ordplace CURRENCY FUNDS PERSONS T-OrdDet ~
CODES ORDHDR T-ORDTRN T-Cur

/* Definitions for BROWSE BRW-PLACE                                     */
&Scoped-define FIELDS-IN-QUERY-BRW-PLACE CURRENCY.Cur_Short ~
t-ordplace.FundCode t-ordplace.Required_Trns t-ordplace.Required_Units ~
t-ordplace.Required_Amounts t-ordplace.Required_Part t-ordplace.Placed_Trns ~
t-ordplace.Placed_Part t-ordplace.Placed_Units t-ordplace.Stock_Units_after ~
t-ordplace.Placed_Amounts t-ordplace.ORDPLACE_Units[1] ~
t-ordplace.ORDPLACE_Amounts[1] t-ordplace.ORDPLACE_Units[2] ~
t-ordplace.ORDPLACE_Amounts[2] t-ordplace.Stock_Units_before 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRW-PLACE t-ordplace.Placed_Trns ~
t-ordplace.Placed_Part 
&Scoped-define ENABLED-TABLES-IN-QUERY-BRW-PLACE t-ordplace
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-BRW-PLACE t-ordplace
&Scoped-define QUERY-STRING-BRW-PLACE FOR EACH t-ordplace NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = t-ordplace.CurCode OUTER-JOIN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = t-ordplace.FundCode OUTER-JOIN NO-LOCK, ~
      EACH PERSONS OF t-ordplace OUTER-JOIN NO-LOCK ~
    BY t-ordplace.PIN ~
       BY t-ordplace.FundCode
&Scoped-define OPEN-QUERY-BRW-PLACE OPEN QUERY BRW-PLACE FOR EACH t-ordplace NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = t-ordplace.CurCode OUTER-JOIN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = t-ordplace.FundCode OUTER-JOIN NO-LOCK, ~
      EACH PERSONS OF t-ordplace OUTER-JOIN NO-LOCK ~
    BY t-ordplace.PIN ~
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
AND ORDHDR.Order_No = T-OrdDet.Order_No OUTER-JOIN NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-OrdDet NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-OrdDet.Acc_CurCode OUTER-JOIN NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDDET_STATUS" ~
AND CODES.Code = T-OrdDet.OrdDet_Status OUTER-JOIN NO-LOCK, ~
      EACH ORDHDR WHERE ORDHDR.Fiscal_Year = T-OrdDet.Fiscal_Year ~
AND ORDHDR.Station_No = T-OrdDet.Station_No ~
AND ORDHDR.Order_No = T-OrdDet.Order_No OUTER-JOIN NO-LOCK, ~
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
T-Cur.Cur_Short T-ORDTRN.OrdTrn_Value T-ORDTRN.OrdTrn_Fees ~
T-ORDTRN.OrdTrn_ComRate 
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
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_Reports ~
B_HELP Btn_Done Proc_Date MAIN-BRW Btn_Process Bn_GPRINT Btn_Confirm ~
TRN-BRW TG-ProError lc_msg BRW-PLACE RECT-150 RECT-152 RECT-153 
&Scoped-Define DISPLAYED-FIELDS ORDHDR.Order_Date T-OrdDet.Order_Libelle 
&Scoped-define DISPLAYED-TABLES ORDHDR T-OrdDet
&Scoped-define FIRST-DISPLAYED-TABLE ORDHDR
&Scoped-define SECOND-DISPLAYED-TABLE T-OrdDet
&Scoped-Define DISPLAYED-OBJECTS Proc_Date LC_Order Lc_type ORD_PIN ~
Desc_Pin ord_Acc_Key TG-ProError PIN-FM Desc_Pin-2 lc_msg 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Order ORDHDR.Order_Date Lc_type ORD_PIN Desc_Pin ~
ord_Acc_Key T-OrdDet.Order_Libelle 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_GPRINT 
     LABEL "Print General Fund List" 
     SIZE 29 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Confirm 
     LABEL "Process Ordres" 
     SIZE 29 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Process 
     LABEL "Simulate Orders" 
     SIZE 29 BY 1.14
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
     SIZE 134.4 BY 5.71
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE Desc_Pin AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Desc_Pin-2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 97.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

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
     SIZE 1.6 BY 1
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

DEFINE VARIABLE Proc_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Extraction Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05 NO-UNDO.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 137.4 BY 6.48.

DEFINE RECTANGLE RECT-152
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.2 BY 3.81.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.2 BY 4.91.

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
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U COLUMN-FONT 1
            LABEL-FONT 1
      t-ordplace.FundCode COLUMN-LABEL "F/I Code" FORMAT "X(11)":U
            COLUMN-FONT 1 LABEL-FONT 1
      t-ordplace.Required_Trns COLUMN-LABEL "Trns." FORMAT "X":U
            WIDTH 4.6 COLUMN-FGCOLOR 9 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.Required_Units COLUMN-LABEL "No. of  Units" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 14 COLUMN-FGCOLOR 9 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.Required_Amounts COLUMN-LABEL "Trns. Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 15.2 COLUMN-FGCOLOR 9 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.Required_Part COLUMN-LABEL "No. of Part" FORMAT ">>>>>>>>>>>9.9<<<<<<<<":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 1
      t-ordplace.Placed_Trns COLUMN-LABEL "Trans." FORMAT "X":U
            WIDTH 6.4 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
      t-ordplace.Placed_Part FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 16.4 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
      t-ordplace.Placed_Units FORMAT ">>>,>>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 17.2 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
      t-ordplace.Stock_Units_after FORMAT "(>>>>>>>>>>>9.9<<<<<<<<)":U
            WIDTH 17.2 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
      t-ordplace.Placed_Amounts FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 17 COLUMN-FGCOLOR 12 COLUMN-FONT 1 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 1
      t-ordplace.ORDPLACE_Units[1] COLUMN-LABEL "Purchase/Units" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 18.2 COLUMN-FGCOLOR 2 COLUMN-FONT 1 LABEL-FONT 1
      t-ordplace.ORDPLACE_Amounts[1] COLUMN-LABEL "Purchase/Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 19.2 COLUMN-FGCOLOR 2 COLUMN-FONT 1 LABEL-FONT 1
      t-ordplace.ORDPLACE_Units[2] COLUMN-LABEL "Sale/Units" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 19.4 COLUMN-FONT 1 LABEL-FONT 1
      t-ordplace.ORDPLACE_Amounts[2] COLUMN-LABEL "Sale/Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FONT 1 LABEL-FONT 1
      t-ordplace.Stock_Units_before FORMAT "(>>>,>>>,>>>,>>9.9<<<<<<<<)":U
            WIDTH 20.8 COLUMN-FONT 1 LABEL-FONT 1
  ENABLE
      t-ordplace.Placed_Trns
      t-ordplace.Placed_Part
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 138 BY 5.38
         FONT 8 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      IF (T-ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") COLUMN-LABEL " Type" FORMAT "X(10)":U
      T-OrdDet.FundCode COLUMN-LABEL "F/I C o d e" FORMAT "X(10)":U
            WIDTH 11
      T-OrdDet.OrdDet_Unit COLUMN-LABEL " Nunber of Units" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 17.4
      T-OrdDet.OrdDet_Perc COLUMN-LABEL " Pct" FORMAT ">>>9.99%":U
      CURRENCY.Cur_Short COLUMN-LABEL " C / Y" FORMAT "X(7)":U
      T-OrdDet.OrdDet_Amount COLUMN-LABEL " Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 16
      T-OrdDet.MinTrnDate COLUMN-LABEL "Min. X/Date" FORMAT "99/99/9999":U
            WIDTH 12.4 COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      CODES.Eng_Full COLUMN-LABEL " Status" FORMAT "X(14)":U WIDTH 13.8
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 107.2 BY 6.62
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TRN-BRW MAIN-WIN _STRUCTURED
  QUERY TRN-BRW NO-LOCK DISPLAY
      T-ORDTRN.ORDTRN_Fiscal + "-" + STRING(T-ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(T-ORDTRN.OrdTRN_no,">>>>>>9")) + "-" + 
TRIM(STRING(T-ORDTRN.OrdTRN_SEQ,">>9")) COLUMN-LABEL " Transaction" FORMAT "x(20)":U
            WIDTH 17.4
      T-ORDTRN.FundCode COLUMN-LABEL "F/I C o d e" FORMAT "X(10)":U
            WIDTH 11
      T-ORDTRN.Acc_Key COLUMN-LABEL " Account no." FORMAT "X(20)":U
            WIDTH 20.4
      T-ORDTRN.OrdTrn_Unit COLUMN-LABEL " Transaction Units" FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 20
      T-ORDTRN.Value_Date COLUMN-LABEL " Value Date" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      T-Cur.Cur_Short COLUMN-LABEL " C / Y" FORMAT "X(7)":U
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL " Transaction Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 21.6
      T-ORDTRN.OrdTrn_Fees COLUMN-LABEL " Trans. Fees" FORMAT "->>>,>>>,>>>,>>9.99<<<<<<<<":U
            WIDTH 18.8 COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-ORDTRN.OrdTrn_ComRate FORMAT ">>9.99":U WIDTH 17 COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 138 BY 4.95
         FONT 4 EXPANDABLE.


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
         AT COL 15 ROW 3.67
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
     B_Open AT ROW 1.62 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 116.6 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 122.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 127.8 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 133.4 HELP
          "Exit this Process"
     Proc_Date AT ROW 1.71 COL 59.4 COLON-ALIGNED
     MAIN-BRW AT ROW 3.67 COL 2 HELP
          "Select Waiting Orders"
     LC_Order AT ROW 4.14 COL 115.2 COLON-ALIGNED
     ORDHDR.Order_Date AT ROW 5.24 COL 115.2 COLON-ALIGNED
          LABEL "Date"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     Lc_type AT ROW 6.33 COL 115.2 COLON-ALIGNED
     Btn_Process AT ROW 7.62 COL 110.6 HELP
          "Process Orders"
     Bn_GPRINT AT ROW 8.91 COL 110.6 HELP
          "Print General Fund"
     Btn_Confirm AT ROW 10.19 COL 110.6 HELP
          "Confirm Orders Processing"
     ORD_PIN AT ROW 10.38 COL 7.2 COLON-ALIGNED
     Desc_Pin AT ROW 10.38 COL 20.8 COLON-ALIGNED NO-LABEL
     ord_Acc_Key AT ROW 10.38 COL 80 COLON-ALIGNED
     T-OrdDet.Order_Libelle AT ROW 11.43 COL 16.4 COLON-ALIGNED FORMAT "X(100)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 90.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     TRN-BRW AT ROW 12.52 COL 2
     TG-ProError AT ROW 18.24 COL 4.2
     PIN-FM AT ROW 18.38 COL 19.4 COLON-ALIGNED
     Desc_Pin-2 AT ROW 18.38 COL 32.8 COLON-ALIGNED NO-LABEL
     lc_msg AT ROW 19.05 COL 4.2 NO-LABEL
     BRW-PLACE AT ROW 19.76 COL 2
     ORDER-FILL AT ROW 1.76 COL 110.8 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.24 COL 2
     RECT-150 AT ROW 18.57 COL 2.4
     RECT-152 AT ROW 3.76 COL 109.8
     RECT-153 AT ROW 7.48 COL 109.8
     " Order" VIEW-AS TEXT
          SIZE 7 BY .67 AT ROW 3.43 COL 110.8
          FGCOLOR 0 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.4 BY 24.57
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
         TITLE              = "Process General Fund Orders"
         COLUMN             = 6.4
         ROW                = 1.95
         HEIGHT             = 24.57
         WIDTH              = 141.4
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
                                                                        */
/* BROWSE-TAB MAIN-BRW Proc_Date MAIN-FRAME */
/* BROWSE-TAB TRN-BRW Order_Libelle MAIN-FRAME */
/* BROWSE-TAB BRW-PLACE lc_msg MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       BRW-PLACE:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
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
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 6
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
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TRN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 7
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
     _OrdList          = "Temp-Tables.t-ordplace.PIN|yes,Temp-Tables.t-ordplace.FundCode|yes"
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.t-ordplace.CurCode"
     _JoinCode[3]      = "ims.FUNDS.FundCode = Temp-Tables.t-ordplace.FundCode"
     _FldNameList[1]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? ? 1 ? ? 1 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.t-ordplace.FundCode
"t-ordplace.FundCode" "F/I Code" "X(11)" "character" ? ? 1 ? ? 1 no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.t-ordplace.Required_Trns
"t-ordplace.Required_Trns" "Trns." ? "character" ? 9 1 9 15 1 no ? no no "4.6" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.t-ordplace.Required_Units
"t-ordplace.Required_Units" "No. of  Units" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 9 1 9 15 1 no ? no no "14" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.t-ordplace.Required_Amounts
"t-ordplace.Required_Amounts" "Trns. Amount" ? "decimal" ? 9 1 9 15 1 no ? no no "15.2" yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.t-ordplace.Required_Part
"t-ordplace.Required_Part" "No. of Part" ">>>>>>>>>>>9.9<<<<<<<<" "decimal" ? 9 1 9 15 1 no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.t-ordplace.Placed_Trns
"t-ordplace.Placed_Trns" "Trans." ? "character" ? 12 1 12 15 1 yes ? no no "6.4" yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.t-ordplace.Placed_Part
"t-ordplace.Placed_Part" ? ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 12 1 12 15 1 yes ? no no "16.4" yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.t-ordplace.Placed_Units
"t-ordplace.Placed_Units" ? ">>>,>>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 12 1 12 15 1 no ? no no "17.2" yes no no "U" "" ""
     _FldNameList[10]   > Temp-Tables.t-ordplace.Stock_Units_after
"t-ordplace.Stock_Units_after" ? "(>>>>>>>>>>>9.9<<<<<<<<)" "decimal" ? 12 1 12 15 1 no ? no no "17.2" yes no no "U" "" ""
     _FldNameList[11]   > Temp-Tables.t-ordplace.Placed_Amounts
"t-ordplace.Placed_Amounts" ? ? "decimal" ? 12 1 12 15 1 no ? no no "17" yes no no "U" "" ""
     _FldNameList[12]   > Temp-Tables.t-ordplace.ORDPLACE_Units[1]
"t-ordplace.ORDPLACE_Units[1]" "Purchase/Units" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 2 1 ? ? 1 no ? no no "18.2" yes no no "U" "" ""
     _FldNameList[13]   > Temp-Tables.t-ordplace.ORDPLACE_Amounts[1]
"t-ordplace.ORDPLACE_Amounts[1]" "Purchase/Amount" ? "decimal" ? 2 1 ? ? 1 no ? no no "19.2" yes no no "U" "" ""
     _FldNameList[14]   > Temp-Tables.t-ordplace.ORDPLACE_Units[2]
"t-ordplace.ORDPLACE_Units[2]" "Sale/Units" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? ? 1 ? ? 1 no ? no no "19.4" yes no no "U" "" ""
     _FldNameList[15]   > Temp-Tables.t-ordplace.ORDPLACE_Amounts[2]
"t-ordplace.ORDPLACE_Amounts[2]" "Sale/Amount" ? "decimal" ? ? 1 ? ? 1 no ? no no ? yes no no "U" "" ""
     _FldNameList[16]   > Temp-Tables.t-ordplace.Stock_Units_before
"t-ordplace.Stock_Units_before" ? "(>>>,>>>,>>>,>>9.9<<<<<<<<)" "decimal" ? ? 1 ? ? 1 no ? no no "20.8" yes no no "U" "" ""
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
AND ims.ORDHDR.Order_No = Temp-Tables.T-OrdDet.Order_No"
     _JoinCode[5]      = "ims.PERSONS.PIN = ims.ORDHDR.PIN"
     _FldNameList[1]   > "_<CALC>"
"IF (T-ORDDET.OrdDet_Type =  ""S"") THEN (""Sale"") ELSE (""Purchase"")" " Type" "X(10)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-OrdDet.FundCode
"T-OrdDet.FundCode" "F/I C o d e" ? "character" ? ? ? ? ? ? no ? no no "11" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-OrdDet.OrdDet_Unit
"T-OrdDet.OrdDet_Unit" " Nunber of Units" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? ? ? ? ? ? no ? no no "17.4" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-OrdDet.OrdDet_Perc
"T-OrdDet.OrdDet_Perc" " Pct" ">>>9.99%" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-OrdDet.OrdDet_Amount
"T-OrdDet.OrdDet_Amount" " Amount" ? "decimal" ? ? ? ? ? ? no ? no no "16" yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-OrdDet.MinTrnDate
"T-OrdDet.MinTrnDate" "Min. X/Date" ? "date" ? 9 8 9 15 ? no ? no no "12.4" yes no no "U" "" ""
     _FldNameList[8]   > ims.CODES.Eng_Full
"CODES.Eng_Full" " Status" "X(14)" "character" ? 12 ? 12 15 ? no ? no no "13.8" yes no no "U" "" ""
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
TRIM(STRING(T-ORDTRN.OrdTRN_SEQ,"">>9""))" " Transaction" "x(20)" ? ? ? ? ? ? ? no ? no no "17.4" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ORDTRN.FundCode
"T-ORDTRN.FundCode" "F/I C o d e" ? "character" ? ? ? ? ? ? no ? no no "11" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-ORDTRN.Acc_Key
"T-ORDTRN.Acc_Key" " Account no." ? "character" ? ? ? ? ? ? no ? no no "20.4" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-ORDTRN.OrdTrn_Unit
"T-ORDTRN.OrdTrn_Unit" " Transaction Units" "->>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? ? ? ? ? ? no ? no no "20" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-ORDTRN.Value_Date
"T-ORDTRN.Value_Date" " Value Date" ? "date" ? 9 8 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-Cur.Cur_Short
"T-Cur.Cur_Short" " C / Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" " Transaction Amount" ? "decimal" ? ? ? ? ? ? no ? no no "21.6" yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-ORDTRN.OrdTrn_Fees
"T-ORDTRN.OrdTrn_Fees" " Trans. Fees" ? "decimal" 15 12 ? 12 15 ? no ? no no "18.8" yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.T-ORDTRN.OrdTrn_ComRate
"T-ORDTRN.OrdTrn_ComRate" ? ">>9.99" "decimal" 15 12 ? 12 15 ? no ? no no "17" yes no no "U" "" ""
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
&Scoped-define SELF-NAME Bn_GPRINT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_GPRINT MAIN-WIN
ON CHOOSE OF Bn_GPRINT IN FRAME MAIN-FRAME /* Print General Fund List */
DO:
  RUN insur\funds\prt_GnlFnd.p("F").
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
ON ENTRY OF BRW-PLACE IN FRAME MAIN-FRAME
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-PLACE MAIN-WIN
ON ROW-DISPLAY OF BRW-PLACE IN FRAME MAIN-FRAME
DO:
  assign T-ORDPLACE.Stock_Units_after:fgcolor in browse brw-place = (if T-ORDPLACE.Stock_Units_after < 0 then 15 else 12)
         T-ORDPLACE.Stock_Units_after:bgcolor in browse brw-place = (if T-ORDPLACE.Stock_Units_after < 0 then 12 else 15)
         T-ORDPLACE.Stock_Units_before:fgcolor in browse brw-place = (if T-ORDPLACE.Stock_Units_before < 0 then 15 else 12)
         T-ORDPLACE.Stock_Units_before:bgcolor in browse brw-place = (if T-ORDPLACE.Stock_Units_before < 0 then 12 else 15).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-PLACE MAIN-WIN
ON ROW-LEAVE OF BRW-PLACE IN FRAME MAIN-FRAME
DO:
  def var lmod as log no-undo.
  DEF var lh   as handle no-undo.
  DEF var lN   as CHAR no-undo.
  IF T-ORDPLACE.Placed_Trns:SCREEN-VALUE IN BROWSE BRW-PLACE <> T-ORDPLACE.Placed_Trns then do:
     IF T-ORDPLACE.Placed_Trns:SCREEN-VALUE IN BROWSE BRW-PLACE <> "P" AND
        T-ORDPLACE.Placed_Trns:SCREEN-VALUE IN BROWSE BRW-PLACE <> "S" THEN DO:
        MESSAGE " Invalid Transaction Type! " .
        assign T-ORDPLACE.Placed_Trns:SCREEN-VALUE IN BROWSE BRW-PLACE = T-ORDPLACE.Placed_Trns.
        RETURN NO-APPLY.
     END.        
     assign T-ORDPLACE.Placed_Trns
            lmod = true.
  end.
  assign T-ORDPLACE.Placed_Trns = CAPS(T-ORDPLACE.Placed_Trns).
  display T-ORDPLACE.Placed_Trns with BROWSE BRW-PLACE .
  IF DECIMAL(t-ordplace.Placed_Part:SCREEN-VALUE IN BROWSE BRW-PLACE) <> t-ordplace.Placed_Part or lmod
     THEN DO:
     find fundrate where Fundrate.RateYear   = STRING(year(today),"9999") AND 
                         Fundrate.FundCode   = t-ORDPLACE.FUNDCODE AND
                         Fundrate.FundMonth  = month(today) no-lock no-error. 
     IF NOT AVAILABLE FUNDRATE or (FUNDRATE.Updatd_Rate[DAY(today)] <> "Y" AND FUNDS.FUNDTYPE <> "1") 
        THEN DO:
           MESSAGE " Could Not Locate Fund Rates or rate not updated: " + t-ordplace.fundcode.
           RETURN NO-APPLY.
        END.
     ASSIGN LD_RATE = (IF T-ORDPLACE.Placed_Trns = "P" THEN SASKValue[DAY(today)] else SBIDValue[DAY(today)]).
     ASSIGN t-ordplace.Placed_Part
            T-ORDPLACE.SBIDPVALUE   = ROUND(SBIDValue[DAY(today)] * MAX(FUNDS.OfferCoefficient,1),7)
            T-ORDPLACE.SASKPVALUE   = ROUND(SASKValue[DAY(today)] * MAX(FUNDS.OfferCoefficient,1),7)
            T-ORDPLACE.Placed_Units = t-ordplace.Placed_Part * MAX(FUNDS.OfferCoefficient,1)
            T-ORDPLACE.Stock_Units_after = t-ordplace.Stock_Units_before - t-ordplace.ORDPLACE_Units[1] + 
                                           t-ordplace.ORDPLACE_Units[2] + 
                        (T-ORDPLACE.Placed_Units * (if T-ORDPLACE.Placed_Trns = "S" THEN - 1 ELSE 1))
            T-ORDPLACE.Placed_Amounts = ROUND(T-ORDPLACE.Placed_Units * Ld_RATE,2).
     if T-ORDPLACE.Placed_Units > 0 then do:
        run insur\funds\check_mintrns.p (t-ordplace.ordplace_no,t-ordplace.pin,t-ordplace.fundcode).
        if return-value <> "" then message return-value.
     end.
     display T-ORDPLACE.Placed_Trns
             T-ORDPLACE.Placed_Part
             T-ORDPLACE.Placed_Units
             T-ORDPLACE.Stock_Units_after 
             T-ORDPLACE.Placed_Amounts with BROWSE BRW-PLACE .
     apply "value-changed" to brw-place.
     brw-place:refresh().
  END.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-PLACE MAIN-WIN
ON VALUE-CHANGED OF BRW-PLACE IN FRAME MAIN-FRAME
DO:
  do with frame main-frame:
     if available persons then assign Desc_Pin-2 = {incl\fullname.i}
                                      PIN-FM = PERSONS.PIN.
     else assign Desc_Pin-2 = ""
                 PIN-FM = 0.
     display Desc_Pin-2 PIN-FM.
  end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Confirm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Confirm MAIN-WIN
ON CHOOSE OF Btn_Confirm IN FRAME MAIN-FRAME /* Process Ordres */
DO:
    VIEW LC_MSG TG-ProError RECT-150.
    LL_Work = no.
    MESSAGE "Sure you want to Process Orders ?" 
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
           UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    RUN TMPDET_Query.
    RUN PROCESS_GF.
    IF RETURN-VALUE <> "" THEN DO:
        assign TG-ProError = TRUE
               TG-ProError:screen-value = string(TG-ProError).
        run open_query.
        {&OPEN-QUERY-TRN-BRW}
        LC_MSG:screen-value = LC_MSG.
        RUN Update_Buttons.
    END.
    run open_query.
    {&OPEN-QUERY-TRN-BRW}
    IF NOT TG-ProError THEN DO:
       RUN insur\funds\prt_GnlFnd.p("A").
       run tmpdet_query.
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


&Scoped-define SELF-NAME Btn_Process
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Process MAIN-WIN
ON CHOOSE OF Btn_Process IN FRAME MAIN-FRAME /* Simulate Orders */
DO:
    VIEW LC_MSG TG-ProError RECT-150.
    for each t-ordplace:
        delete t-ordplace.
    end.
    run tmpdet_query.
    if available t-orddet then do:
       RUN Insur\Funds\ProcessOrder.p (Proc_Date,"G","","",0,0,TRUE,OUTPUT LC_MSG).
       assign TG-ProError = (RETURN-VALUE <> "")
              TG-ProError:screen-value = string(TG-ProError).
    END.
    run open_query.
    {&OPEN-QUERY-TRN-BRW}
    LC_MSG:screen-value = LC_MSG.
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
  APPLY "VALUE-CHANGED" TO trn-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Proc_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Proc_Date MAIN-WIN
ON LEAVE OF Proc_Date IN FRAME MAIN-FRAME /* Extraction Date */
DO:
  DEF VAR LD_OLD AS DATE NO-UNDO.
  ASSIGN LD_OLD = {&SELF-NAME}
         {&SELF-NAME}
         ll_canprcss = FALSE.
  IF {&SELF-NAME} = ? /*OR {&SELF-NAME} > TODAY*/ THEN DO:
     MESSAGE "Invalid Date!".
     ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING(LD_OLD)
            {&SELF-NAME}.
  END.
  IF {&SELF-NAME} <= TODAY OR Gl_Develop THEN ASSIGN ll_canprcss = TRUE.
  run tmpdet_query.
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
    {incl\TM-FixAVC.i}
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

ASSIGN Proc_Date = TODAY.
ASSIGN ll_canprcss = TRUE.
RUN TMPDET_Query.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

/*{Incl\void.msc}                   /* MAIN  Table SPECIAL Code - Void file */*/
{insur\funds\Process_Orders.msc}    /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AccountStatement MAIN-WIN 
PROCEDURE AccountStatement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/*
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
*/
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
  DISPLAY Proc_Date LC_Order Lc_type ORD_PIN Desc_Pin ord_Acc_Key TG-ProError 
          PIN-FM Desc_Pin-2 lc_msg 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ORDHDR THEN 
    DISPLAY ORDHDR.Order_Date 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE T-OrdDet THEN 
    DISPLAY T-OrdDet.Order_Libelle 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Reports B_HELP Btn_Done Proc_Date 
         MAIN-BRW Btn_Process Bn_GPRINT Btn_Confirm TRN-BRW TG-ProError lc_msg 
         BRW-PLACE RECT-150 RECT-152 RECT-153 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE T-OrdDet THEN 
    DISPLAY T-OrdDet.Order_Libelle 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE T-OrdDet.Order_Libelle B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\Funds\Process_orders.oqr

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PROCESS_GF MAIN-WIN 
PROCEDURE PROCESS_GF :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

    PROCSS-GF:
    DO TRANSACTION 
       ON ERROR  UNDO PROCSS-GF, LEAVE PROCSS-GF
       ON ENDKEY UNDO PROCSS-GF, LEAVE PROCSS-GF
       ON STOP   UNDO PROCSS-GF, LEAVE PROCSS-GF
       ON QUIT   UNDO PROCSS-GF, LEAVE PROCSS-GF
       WITH FRAME MAIN-FRAME:
            RUN Insur\Funds\ProcessOrder.p (Proc_Date,"W","","",0,0,FALSE,OUTPUT LC_MSG).
            IF RETURN-VALUE <> "" OR LC_MSG <> "" THEN DO:
               UNDO PROCSS-GF, RETURN RETURN-VALUE.
            END.
            FOR EACH A-ORDTRN:
                DELETE A-ORDTRN.
            END.
            FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN <> 0 OR T-ORDTRN.ACC_KEY <> ""  NO-LOCK,
                EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE AND
                                 FUNDS.FundType = "1" NO-LOCK:
                CREATE A-ORDTRN.
                BUFFER-COPY T-ORDTRN TO A-ORDTRN.
            END.
            FIND FIRST A-ORDTRN NO-LOCK NO-ERROR.
            IF AVAILABLE A-ORDTRN THEN DO:
               RUN insur\funds\GEN_FUND_ACTG.P ("G0","ORDER_DATE=" + STRING(Proc_Date) + " #").
               IF RETURN-VALUE <> "" THEN DO:
                  ASSIGN LC_MSG = RETURN-VALUE.
                  UNDO PROCSS-GF, RETURN RETURN-VALUE.
               END.
            END.
    END.
    RETURN "".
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
       LC_LstCy = "".

FOR EACH ORDDET WHERE ORDDET.OrdDet_Status = "W" 
                  AND ((ORDDET.MinTrnDate = Proc_Date  AND NOT ll_canprcss) 
                   OR  (ORDDET.MinTrnDate <= Proc_Date  AND ll_canprcss))
                USE-INDEX ORDSTATUS NO-LOCK,
    EACH FUNDS  WHERE FUNDS.FundCode = ORDDET.FundCode
                  AND FUNDS.FundType = "1"                   
                  AND FUNDS.StatusCode = "" NO-LOCK,
    each ordhdr where ORDHDR.Fiscal_Year = orddet.fiscal_year and
                      ORDHDR.Station_No  = ORDdet.Station_No  and
                      ORDHDR.Order_No    = ORDdet.Order_No    no-lock 
                      break by ORDHDR.Trns_Type : 
    CREATE T-ORDDET.
    BUFFER-COPY ORDDET TO T-ORDDET.
    IF LOOKUP(ORDDET.FUNDCODE,LC_LstFd)    = 0 THEN LC_LstFd = LC_LstFd + "," + ORDDET.FUNDCODE.
    IF LOOKUP(ORDDET.ACC_CURCODE,LC_LstCy) = 0 THEN LC_LstCy = LC_LstCy + "," + ORDDET.ACC_CURCODE.
END.
ASSIGN LC_LstFd = SUBSTR(LC_LstFd,2)
       LC_LstCy = SUBSTR(LC_LstCy,2).
RUN OPEN_QUERY.
{&OPEN-QUERY-TRN-BRW}
do with frame main-frame:
    assign LC_MSG:screen-value = ""
           lc_msg
           TG-ProError = no
           TG-ProError:screen-value = string(TG-ProError).
     HIDE BRW-PLACE in frame main-frame. 
           
end.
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
/*DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE T-OrdDet THEN RETURN "".
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\SetCyRate.w (LC_LstCy,Proc_Date).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.*/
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
/*DO WITH FRAME MAIN-FRAME:
/*   IF NOT AVAILABLE T-OrdDet THEN RETURN "".*/
   for each t-ordplace no-lock:
       IF LOOKUP(t-ordplace.FUNDCODE,LC_LstFd) = 0 THEN LC_LstFd = LC_LstFd + "," + t-ordplace.FUNDCODE.
   end.
   if substr(LC_LstFd,1,1)= "," then assign LC_LstFd = substr(LC_LstFd,2).
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\SetFdRate.w (LC_LstFd,today). /* Proc_Date */
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.*/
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
         Btn_Process:SENSITIVE      = (GL_Develop OR (ENTRY(1,Btn_Process:PRIVATE-DATA) = "1"))
         Btn_Confirm:SENSITIVE      = ((GL_Develop OR (ENTRY(1,Btn_Confirm:PRIVATE-DATA) = "1")) AND ll_canprcss AND AVAILABLE T-ORDTRN).
         /*Bn_FPRINT:SENSITIVE        = ((GL_Develop OR (ENTRY(1,Bn_FdRate:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDplace AND NOT TG-PROERROR)
         Bn_GPRINT:SENSITIVE        = ((GL_Develop OR (ENTRY(1,Bn_FdRate:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDTRN AND NOT TG-PROERROR)
         Bn_FdRate:SENSITIVE        = ((GL_Develop OR (ENTRY(1,Bn_FdRate:PRIVATE-DATA) = "1")) /*AND AVAILABLE T-ORDTRN*/)
         Btn_Process:SENSITIVE      = ((GL_Develop OR (ENTRY(1,Btn_Process:PRIVATE-DATA) = "1")) /*AND AVAILABLE T-ORDDET*/)
         Btn_Confirm:SENSITIVE      = ((GL_Develop OR (ENTRY(1,Btn_Confirm:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDplace AND NOT TG-PROERROR).*/
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

