&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER F-CURRENCY FOR CURRENCY.
DEFINE BUFFER T-CURRENCY FOR CURRENCY.
DEFINE NEW SHARED TEMP-TABLE T-OrdDet NO-UNDO LIKE ORDDET.
DEFINE NEW SHARED TEMP-TABLE T-ORDSUM NO-UNDO LIKE ORDSUM
       FIELD Amt_Execute AS log.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\ProcessForex.w
      PURPOSE:  Forex Processing
   PARAMETERS:  Input        None
                Output       None
       AUTHOR:  Reina
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ORDFX
&SCOPED-DEFINE MAIN-TABLE       t-ORDDET
&SCOPED-DEFINE MAIN-KEY         t-ORDDET.FISCAL_YEAR  
&SCOPED-DEFINE MAIN-KEY1        t-ORDDET.STATION_NO
&SCOPED-DEFINE MAIN-KEY2        t-ORDDET.ORDER_NO
&SCOPED-DEFINE MAIN-KEY3        t-ORDDET.ORDER_SEQ

&SCOPED-DEFINE MAIN-BY-2        BY T-OrdDet.OrdDet_Status by T-OrdDet.MinTrnDate
&SCOPED-DEFINE MAIN-BY-3        BY T-OrdDet.OrdDet_Status by T-OrdDet.fundcode

&SCOPED-DEFINE MAIN-LOG         t-ORDDET.Fiscal_Year + "-" + t-ORDDET.Station_No + "-" + STRING(t-ORDDET.Order_No) + "-" + STRING(t-ORDDET.Order_Seq)
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK,~
                                EACH CURRENCY WHERE CURRENCY.Cur_Code =  t-ORDDET.Acc_CurCode NO-LOCK,~
                                EACH CODES WHERE CODES.Tbl_Name  = "OrdDet_Status" AND CODES.Code =  t-ORDDET.OrdDet_Status  NO-LOCK,~
                                EACH ORDHDR WHERE ORDHDR.Fiscal_Year = t-ORDDET.Fiscal_Year AND~
                                                   ORDHDR.Station_No  = t-ORDDET.Station_No  AND ~
                                                   ORDHDR.Order_No    = t-ORDDET.Order_No NO-LOCK,~
                                EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN  NO-LOCK, ~
                                EACH F-CURRENCY WHERE F-CURRENCY.Cur_Code = T-OrdDet.Org_CurCode


&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-NXT-P          t-ORDDET.Order_Libelle
&SCOPED-DEFINE DIFF_RATE        10    /*PERCENTAGE*/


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



/*&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEFINE INPUT  PARAMETER PC_FISCAL   AS CHAR  NO-UNDO.
    DEFINE INPUT  PARAMETER PC_STATION  AS CHAR  NO-UNDO.
    DEFINE INPUT  PARAMETER PI_ORDERNO  AS INT   NO-UNDO.
    DEFINE INPUT  PARAMETER PI_ORDERSS  AS INT   NO-UNDO.
/*DEF INPUT  PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.*/
&ELSE
    DEFINE VAR PC_FISCAL   AS CHAR  NO-UNDO.
    DEFINE VAR PC_STATION  AS CHAR  NO-UNDO.
    DEFINE VAR PI_ORDERNO  AS INT   NO-UNDO.
    DEFINE VAR PI_ORDERSS  AS INT   NO-UNDO.
&ENDIF*/



/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

/*
ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 3                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = "By order Number,1,By Status and date,2,By Status and funds,3".
*/

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0
       LC_ORDLST_MAIN        = ",1".
{incl\GetCur.i}
DEF BUFFER B-CODES FOR CODES.
DEF VAR LC_ENTRY      AS CHAR NO-UNDO.
DEF VAR LC_LstFd      AS CHAR NO-UNDO.
DEF VAR LC_LstCy      AS CHAR NO-UNDO.
DEF VAR LL_CPT_RATE   AS LOG  NO-UNDO.
DEF VAR LL_UPD        AS LOG  NO-UNDO.

DEF TEMP-TABLE F-ORDSUM  LIKE ORDSUM.
DEF BUFFER     B-ORDSUM FOR T-ORDSUM.
DEF BUFFER     D-ORDSUM FOR T-ORDSUM.
DEF BUFFER SEMA-CODES   FOR CODES.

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
&Scoped-define INTERNAL-TABLES T-OrdDet CURRENCY CODES ORDHDR PERSONS ~
F-CURRENCY T-ORDSUM T-CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
ORDHDR.Fiscal_Year + "-" + string(ORDHDR.station_no,"9999") + "-" + TRIM(string(ORDHDR.order_no,">>>>>>9")) ~
IF (T-ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") ~
T-OrdDet.FundCode CURRENCY.Cur_Short T-OrdDet.OrdOrg_Amount ~
F-CURRENCY.Cur_Short CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-OrdDet NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-OrdDet.Acc_CurCode  NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDDET_STATUS" ~
AND CODES.Code = T-OrdDet.OrdDet_Status NO-LOCK, ~
      EACH ORDHDR WHERE ORDHDR.Fiscal_Year = T-OrdDet.Fiscal_Year ~
AND ORDHDR.Station_No = T-OrdDet.Station_No ~
AND ORDHDR.Order_No = T-OrdDet.Order_No NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN NO-LOCK, ~
      EACH F-CURRENCY WHERE F-CURRENCY.Cur_Code = T-OrdDet.Org_CurCode NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-OrdDet NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-OrdDet.Acc_CurCode  NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDDET_STATUS" ~
AND CODES.Code = T-OrdDet.OrdDet_Status NO-LOCK, ~
      EACH ORDHDR WHERE ORDHDR.Fiscal_Year = T-OrdDet.Fiscal_Year ~
AND ORDHDR.Station_No = T-OrdDet.Station_No ~
AND ORDHDR.Order_No = T-OrdDet.Order_No NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN NO-LOCK, ~
      EACH F-CURRENCY WHERE F-CURRENCY.Cur_Code = T-OrdDet.Org_CurCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-OrdDet CURRENCY CODES ORDHDR ~
PERSONS F-CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-OrdDet
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CODES
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW ORDHDR
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW PERSONS
&Scoped-define SIXTH-TABLE-IN-QUERY-MAIN-BRW F-CURRENCY


/* Definitions for BROWSE SUM-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SUM-BRW ~
(IF (T-ORDSUM.Sum_Act = "P") THEN ("Pur.") ELSE ("Sale")) + " " + CURRENCY.Cur_Short + "/" + T-CURRENCY.Cur_Short ~
T-ORDSUM.Fst_Amount STRING(CURRENCY.Cur_Short) T-ORDSUM.Sum_Rate ~
T-ORDSUM.Scd_Amount STRING(T-CURRENCY.Cur_Short) T-ORDSUM.Bal_Amount ~
STRING(CURRENCY.Cur_Short,"X(4)") ~
IF (T-ORDSUM.Exc_Amount <> 0) THEN ("Yes") ELSE ("No") T-ORDSUM.Sum_Profit ~
STRING(T-CURRENCY.Cur_Short,"X(4)") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUM-BRW T-ORDSUM.Sum_Rate 
&Scoped-define ENABLED-TABLES-IN-QUERY-SUM-BRW T-ORDSUM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-SUM-BRW T-ORDSUM
&Scoped-define QUERY-STRING-SUM-BRW FOR EACH T-ORDSUM NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ORDSUM.Fst_CurCode NO-LOCK, ~
      EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = T-ORDSUM.Scd_CurCode NO-LOCK ~
    BY T-ORDSUM.Fst_CurCode ~
       BY T-ORDSUM.Scd_CurCode ~
        BY T-ORDSUM.Sum_Act
&Scoped-define OPEN-QUERY-SUM-BRW OPEN QUERY SUM-BRW FOR EACH T-ORDSUM NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ORDSUM.Fst_CurCode NO-LOCK, ~
      EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = T-ORDSUM.Scd_CurCode NO-LOCK ~
    BY T-ORDSUM.Fst_CurCode ~
       BY T-ORDSUM.Scd_CurCode ~
        BY T-ORDSUM.Sum_Act.
&Scoped-define TABLES-IN-QUERY-SUM-BRW T-ORDSUM CURRENCY T-CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-SUM-BRW T-ORDSUM
&Scoped-define SECOND-TABLE-IN-QUERY-SUM-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-SUM-BRW T-CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-SUM-BRW}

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
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW Btn_Summary Btn_Rates Btn_UPDATE ~
Btn_Process Btn_PRINT Btn_CANCEL SUM-BRW RECT-153 
&Scoped-Define DISPLAYED-FIELDS ORDHDR.PIN ORDHDR.Acc_Key ~
T-OrdDet.Order_Libelle 
&Scoped-define DISPLAYED-TABLES ORDHDR T-OrdDet
&Scoped-define FIRST-DISPLAYED-TABLE ORDHDR
&Scoped-define SECOND-DISPLAYED-TABLE T-OrdDet
&Scoped-Define DISPLAYED-OBJECTS ld_2Date Desc_Pin ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDHDR.PIN Desc_Pin ORDHDR.Acc_Key ~
T-OrdDet.Order_Libelle 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_CANCEL 
     LABEL "&Cancel" 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_PRINT 
     LABEL "&Print" 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Process 
     LABEL "Confirm &Operation" 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Rates 
     LABEL "Compute C/&V" 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Summary 
     LABEL "Compute &Summary" 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_UPDATE 
     LABEL "&Update Rates" 
     SIZE 22.6 BY 1.14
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

DEFINE VARIABLE Desc_Pin AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_2Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 23 BY 1
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.8 BY 7.71.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 139.8 BY 2.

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
      T-OrdDet, 
      CURRENCY, 
      CODES, 
      ORDHDR, 
      PERSONS, 
      F-CURRENCY SCROLLING.

DEFINE QUERY SUM-BRW FOR 
      T-ORDSUM, 
      CURRENCY, 
      T-CURRENCY SCROLLING.

DEFINE QUERY MAIN-UPDATE-FRAME FOR 
      T-OrdDet SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ORDHDR.Fiscal_Year + "-" + string(ORDHDR.station_no,"9999") + "-" + TRIM(string(ORDHDR.order_no,">>>>>>9")) COLUMN-LABEL "Reference" FORMAT "X(20)":U
      IF (T-ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") COLUMN-LABEL " Type" FORMAT "X(11)":U
      T-OrdDet.FundCode COLUMN-LABEL " F/I  C o d e" FORMAT "X(10)":U
      CURRENCY.Cur_Short COLUMN-LABEL "F/I  C/Y" FORMAT "X(7)":U
      T-OrdDet.OrdOrg_Amount COLUMN-LABEL "Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
      F-CURRENCY.Cur_Short COLUMN-LABEL "In C/Y" FORMAT "X(4)":U
            WIDTH 6.8
      CODES.Eng_Full COLUMN-LABEL "Status" FORMAT "X(25)":U WIDTH 25.2
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 110.4 BY 6.62
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE SUM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUM-BRW MAIN-WIN _STRUCTURED
  QUERY SUM-BRW NO-LOCK DISPLAY
      (IF (T-ORDSUM.Sum_Act = "P") THEN ("Pur.") ELSE ("Sale")) + " " + CURRENCY.Cur_Short + "/" + T-CURRENCY.Cur_Short COLUMN-LABEL "Operation" FORMAT "X(18)":U
            WIDTH 15.6
      T-ORDSUM.Fst_Amount COLUMN-LABEL "Amount In" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4
      STRING(CURRENCY.Cur_Short) COLUMN-LABEL "   C~\Y" FORMAT "X(5)":U
            COLUMN-FGCOLOR 4
      T-ORDSUM.Sum_Rate FORMAT ">>>,>>9.9<<<<<":U COLUMN-FGCOLOR 1 LABEL-FGCOLOR 0
      T-ORDSUM.Scd_Amount COLUMN-LABEL "Amount In" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 5
      STRING(T-CURRENCY.Cur_Short) COLUMN-LABEL "    C~\Y" FORMAT "X(5)":U
            COLUMN-FGCOLOR 5
      T-ORDSUM.Bal_Amount COLUMN-LABEL "Deal Amount In" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 2
      STRING(CURRENCY.Cur_Short,"X(4)") COLUMN-LABEL "    C~\Y" FORMAT "x(5)":U
            COLUMN-FGCOLOR 2
      IF (T-ORDSUM.Exc_Amount <> 0) THEN ("Yes") ELSE ("No") COLUMN-LABEL "Exc." FORMAT "X(3)":U
      T-ORDSUM.Sum_Profit COLUMN-LABEL "Profit/Loss" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 15.2 COLUMN-FGCOLOR 3
      STRING(T-CURRENCY.Cur_Short,"X(4)") COLUMN-LABEL "In C~\Y" FORMAT "X(5)":U
            COLUMN-FGCOLOR 3
  ENABLE
      T-ORDSUM.Sum_Rate
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 140 BY 7.05
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.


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
         AT COL 27.8 ROW 3.48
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
     B_Open AT ROW 1.52 COL 4 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.6 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.52 COL 15.2 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.52 COL 20.8 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 118.2 HELP
          "Change Order"
     B_Reports AT ROW 1.52 COL 123.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 129.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 135 HELP
          "Exit this Process"
     ld_2Date AT ROW 1.62 COL 59.6 COLON-ALIGNED
     MAIN-BRW AT ROW 3.33 COL 2.2 HELP
          "Select Waiting Orders"
     Btn_Summary AT ROW 3.52 COL 118.2 HELP
          "Compute Summary"
     Btn_Rates AT ROW 4.76 COL 118.2 HELP
          "Compute Counter Values"
     Btn_UPDATE AT ROW 6 COL 118.2 HELP
          "Update Rates"
     Btn_Process AT ROW 7.24 COL 118.2 HELP
          "Process With Bank"
     Btn_PRINT AT ROW 8.48 COL 118.2 HELP
          "Print"
     Btn_CANCEL AT ROW 9.71 COL 118.2 HELP
          "Cancel"
     ORDHDR.PIN AT ROW 10.1 COL 7.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1
          BGCOLOR 7 FGCOLOR 14 
     Desc_Pin AT ROW 10.1 COL 21 COLON-ALIGNED NO-LABEL
     ORDHDR.Acc_Key AT ROW 10.1 COL 80.2 COLON-ALIGNED
          LABEL "A/c"
          VIEW-AS FILL-IN NATIVE 
          SIZE 27.2 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     T-OrdDet.Order_Libelle AT ROW 11.19 COL 16.6 COLON-ALIGNED FORMAT "X(100)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 90.8 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     SUM-BRW AT ROW 12.38 COL 2.2
     ORDER-FILL AT ROW 1.67 COL 83.2 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.14 COL 2.2
     RECT-153 AT ROW 3.33 COL 117
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 142.4 BY 19.38
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: F-CURRENCY B "?" ? ims CURRENCY
      TABLE: T-CURRENCY B "?" ? ims CURRENCY
      TABLE: T-OrdDet T "NEW SHARED" NO-UNDO ims ORDDET
      TABLE: T-ORDSUM T "NEW SHARED" NO-UNDO ims ORDSUM
      ADDITIONAL-FIELDS:
          FIELD Amt_Execute AS log
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Forex Processing"
         COLUMN             = 7.4
         ROW                = 4.67
         HEIGHT             = 19.52
         WIDTH              = 143.6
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
/* BROWSE-TAB MAIN-BRW ld_2Date MAIN-FRAME */
/* BROWSE-TAB SUM-BRW Order_Libelle MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR FILL-IN ORDHDR.Acc_Key IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDDET-MAIN".

/* SETTINGS FOR FILL-IN Desc_Pin IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ld_2Date IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-OrdDet.Order_Libelle IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN ORDHDR.PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       SUM-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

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
     _TblList          = "Temp-Tables.T-OrdDet,ims.CURRENCY WHERE Temp-Tables.T-OrdDet ...,ims.CODES WHERE Temp-Tables.T-OrdDet ...,ims.ORDHDR WHERE Temp-Tables.T-OrdDet ...,ims.PERSONS WHERE ims.ORDHDR ...,ims.F-CURRENCY WHERE Temp-Tables.T-OrdDet ... ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.T-OrdDet.Acc_CurCode "
     _JoinCode[3]      = "ims.CODES.Tbl_Name = ""ORDDET_STATUS""
AND ims.CODES.Code = Temp-Tables.T-OrdDet.OrdDet_Status"
     _JoinCode[4]      = "ims.ORDHDR.Fiscal_Year = Temp-Tables.T-OrdDet.Fiscal_Year
AND ims.ORDHDR.Station_No = Temp-Tables.T-OrdDet.Station_No
AND ims.ORDHDR.Order_No = Temp-Tables.T-OrdDet.Order_No"
     _JoinCode[5]      = "ims.PERSONS.PIN = ims.ORDHDR.PIN"
     _JoinCode[6]      = "F-CURRENCY.Cur_Code = Temp-Tables.T-OrdDet.Org_CurCode"
     _FldNameList[1]   > "_<CALC>"
"ORDHDR.Fiscal_Year + ""-"" + string(ORDHDR.station_no,""9999"") + ""-"" + TRIM(string(ORDHDR.order_no,"">>>>>>9""))" "Reference" "X(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF (T-ORDDET.OrdDet_Type =  ""S"") THEN (""Sale"") ELSE (""Purchase"")" " Type" "X(11)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-OrdDet.FundCode
"T-OrdDet.FundCode" " F/I  C o d e" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "F/I  C/Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-OrdDet.OrdOrg_Amount
"T-OrdDet.OrdOrg_Amount" "Amount" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.F-CURRENCY.Cur_Short
"F-CURRENCY.Cur_Short" "In C/Y" ? "character" ? ? ? ? ? ? no ? no no "6.8" yes no no "U" "" ""
     _FldNameList[7]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Status" "X(25)" "character" ? 12 ? 12 15 ? no ? no no "25.2" yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUM-BRW
/* Query rebuild information for BROWSE SUM-BRW
     _TblList          = "Temp-Tables.T-ORDSUM,ims.CURRENCY WHERE Temp-Tables.T-ORDSUM ...,ims.T-CURRENCY WHERE Temp-Tables.T-ORDSUM ..."
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.T-ORDSUM.Fst_CurCode|yes,Temp-Tables.T-ORDSUM.Scd_CurCode|yes,Temp-Tables.T-ORDSUM.Sum_Act|yes"
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.T-ORDSUM.Fst_CurCode"
     _JoinCode[3]      = "T-CURRENCY.Cur_Code = Temp-Tables.T-ORDSUM.Scd_CurCode"
     _FldNameList[1]   > "_<CALC>"
"(IF (T-ORDSUM.Sum_Act = ""P"") THEN (""Pur."") ELSE (""Sale"")) + "" "" + CURRENCY.Cur_Short + ""/"" + T-CURRENCY.Cur_Short" "Operation" "X(18)" ? ? ? ? ? ? ? no ? no no "15.6" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ORDSUM.Fst_Amount
"T-ORDSUM.Fst_Amount" "Amount In" ? "decimal" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"STRING(CURRENCY.Cur_Short)" "   C\Y" "X(5)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-ORDSUM.Sum_Rate
"T-ORDSUM.Sum_Rate" ? ">>>,>>9.9<<<<<" "decimal" ? 1 ? ? 0 ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-ORDSUM.Scd_Amount
"T-ORDSUM.Scd_Amount" "Amount In" ? "decimal" ? 5 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"STRING(T-CURRENCY.Cur_Short)" "    C\Y" "X(5)" ? ? 5 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"T-ORDSUM.Bal_Amount" "Deal Amount In" ">>>,>>>,>>>,>>9.99<" ? ? 2 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"STRING(CURRENCY.Cur_Short,""X(4)"")" "    C\Y" "x(5)" ? ? 2 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"IF (T-ORDSUM.Exc_Amount <> 0) THEN (""Yes"") ELSE (""No"")" "Exc." "X(3)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"T-ORDSUM.Sum_Profit" "Profit/Loss" "->>>,>>>,>>>,>>9.99<" ? ? 3 ? ? ? ? no ? no no "15.2" yes no no "U" "" ""
     _FldNameList[11]   > "_<CALC>"
"STRING(T-CURRENCY.Cur_Short,""X(4)"")" "In C\Y" "X(5)" ? ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SUM-BRW */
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
&Scoped-define SELF-NAME Btn_CANCEL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CANCEL MAIN-WIN
ON CHOOSE OF Btn_CANCEL IN FRAME MAIN-FRAME /* Cancel */
DO:
   assign LL_Work = no
          LL_CPT_RATE = no.
   MESSAGE "Sure you want to Cancel The Operation?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    IF LL_WORK THEN DO:
        FOR EACH   T-ORDSUM:
            DELETE T-ORDSUM.
        END.
        FOR EACH   F-ORDSUM:
            DELETE F-ORDSUM.
        END.
    END.
    T-ORDSUM.Sum_Rate:read-only IN browse SUM-BRW = yes.
    {&open-query-sum-brw}
    APPLY "ENTRY" TO MAIN-BRW.
    RUN Update_Buttons.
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


&Scoped-define SELF-NAME Btn_PRINT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_PRINT MAIN-WIN
ON CHOOSE OF Btn_PRINT IN FRAME MAIN-FRAME /* Print */
DO:
    RUN PRINT_SUM("C").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Process
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Process MAIN-WIN
ON CHOOSE OF Btn_Process IN FRAME MAIN-FRAME /* Confirm Operation */
DO:
   DEF VAR LCREF AS CHAR NO-UNDO.
   LL_Work = no.
   MESSAGE "Sure you want to Confirm Operation?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    RUN FINAL_PROCESS(INPUT-OUTPUT LCREF).
    IF RETURN-VALUE <> "" THEN do:
        MESSAGE "Processing Returned Error".
        RETURN NO-APPLY.
    end.
    FIND CURRENT SEMA-CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    ASSIGN SEMA-CODES.Eng_Full = STRING(TODAY,"99/99/9999").
    /*RUN PRINT_SUM("D").*/
    RUN insur\funds\prt_fxorder.p(LCREF).
    APPLY "CLOSE" TO THIS-PROCEDURE.
/*    
    run isur\funds\PrecessForex.p.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    assign TG-ProError = (RETURN-VALUE = "ERROR")
           TG-ProError:screen-value = string(TG-ProError).
    run open_query.
    {&OPEN-QUERY-TRN-BRW}
    LC_MSG:screen-value = LC_MSG.
    RUN Update_Buttons.
*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Rates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Rates MAIN-WIN
ON CHOOSE OF Btn_Rates IN FRAME MAIN-FRAME /* Compute C/V */
DO:
   assign /*LL_Work = no*/
          LL_CPT_RATE = yes
          LL_UPD      = YES.
   /*
   MESSAGE "Sure you want to Process Rates As Entered?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    */
    RUN validate_rate.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    T-ORDSUM.Sum_Rate:read-only IN browse SUM-BRW = yes.
    RUN PROCESS_RATE.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    {&OPEN-QUERY-SUM-BRW}
    RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Summary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Summary MAIN-WIN
ON CHOOSE OF Btn_Summary IN FRAME MAIN-FRAME /* Compute Summary */
DO:
   ASSIGN /*LL_WORK = no*/
          LL_CPT_RATE = NO.
   /*
   MESSAGE "Sure you want to Process Summary?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    */
    RUN FILL_SUMMARY. 
     {&OPEN-QUERY-SUM-BRW}
     T-ORDSUM.Sum_Rate:read-only IN browse SUM-BRW = no.
    /*LC_MSG:screen-value = LC_MSG.*/
    RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_UPDATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_UPDATE MAIN-WIN
ON CHOOSE OF Btn_UPDATE IN FRAME MAIN-FRAME /* Update Rates */
DO:
    assign LL_Work     = no
           LL_CPT_RATE = NO
           LL_UPD      = NO.
    RUN UPDATE_RATE.    
    T-ORDSUM.Sum_Rate:read-only IN browse SUM-BRW = NO.
    {&open-query-sum-brw}
    APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define SELF-NAME ld_2Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_2Date MAIN-WIN
ON LEAVE OF ld_2Date IN FRAME MAIN-FRAME /* Date */
DO:
  DEF VAR LD_OLD AS DATE NO-UNDO.
  ASSIGN LD_OLD = {&SELF-NAME}
         {&SELF-NAME}.
  IF {&SELF-NAME} = ? /*OR {&SELF-NAME} > TODAY*/ THEN DO:
     MESSAGE "Invalid Date!".
     ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING(LD_OLD)
            {&SELF-NAME}.
  END.
  run tmpdet_query.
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
  RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SUM-BRW
&Scoped-define SELF-NAME SUM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUM-BRW MAIN-WIN
ON ENTRY OF SUM-BRW IN FRAME MAIN-FRAME
DO:
   LC_ENTRY = "T".
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUM-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF SUM-BRW IN FRAME MAIN-FRAME
DO:  
DEF VAR LR_WORK         AS RECID        NO-UNDO.
DEF VAR LI_ROW          AS INT          NO-UNDO.
DEF VAR LL_WORK         AS LOG          NO-UNDO.

   IF AVAILABLE T-ORDSUM THEN DO:
    LI_ROW = SUM-BRW:FOCUSED-ROW.
    LR_WORK = RECID(T-ORDSUM).
    LL_WORK = MAIN-BRW:SET-REPOSITIONED-ROW(LI_ROW,"ALWAYS").
       FIND B-ORDSUM WHERE RECID(B-ORDSUM) = RECID(T-ORDSUM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE B-ORDSUM 
           THEN ASSIGN B-ORDSUM.Exc_Amount = (IF B-ORDSUM.Exc_Amount = 0 THEN B-ORDSUM.Bal_Amount
                                                                         ELSE 0).
   {&OPEN-QUERY-sum-BRW}
   REPOSITION SUM-BRW TO RECID LR_WORK.
   END.
   

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

RUN TMPDET_Query.
RUN CK_SEMAPHORE.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

/*{Incl\void.msc}                   /* MAIN  Table SPECIAL Code - Void file */*/
{insur\funds\ProcessForex.msc}    /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CK_SEMAPHORE MAIN-WIN 
PROCEDURE CK_SEMAPHORE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO TRANSACTION:
    FIND SEMA-CODES WHERE SEMA-CODES.TBL_NAME = "_SEMAPHORES"
                 AND SEMA-CODES.CODE     = "FX-ORDER"
               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE SEMA-CODES THEN DO:
        IF LOCKED SEMA-CODES THEN DO:
            MESSAGE "You Cannot Process The Operation Now" skip "Try Again Later".
            RETURN "ERROR".
        END.
        ELSE DO:
            IF GL_DEVELOP THEN MESSAGE "Semaphore Record Not Available: FX-ORDER".
            RETURN "ERROR".        
        END.
    END.
END.
FIND CURRENT SEMA-CODES SHARE-LOCK.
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
  DISPLAY ld_2Date Desc_Pin ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ORDHDR THEN 
    DISPLAY ORDHDR.PIN ORDHDR.Acc_Key 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE T-OrdDet THEN 
    DISPLAY T-OrdDet.Order_Libelle 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW Btn_Summary Btn_Rates Btn_UPDATE Btn_Process Btn_PRINT 
         Btn_CANCEL SUM-BRW RECT-153 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_SUMMARY MAIN-WIN 
PROCEDURE FILL_SUMMARY :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LC_LST_CUR      AS CHAR     NO-UNDO.
DEF VAR LC_ORG_CUR      AS CHAR     NO-UNDO.
DEF VAR LC_TYPE         AS CHAR     NO-UNDO.
DEF VAR LD_FAMOUNT      AS DEC     INIT 0 NO-UNDO.
DEF VAR LD_SAMOUNT      AS DEC     INIT 0 NO-UNDO.
DEF VAR LI_COUNTER      AS INT      NO-UNDO.
ASSIGN LI_COUNTER = 0.
FOR EACH T-ORDDET :
    ASSIGN LC_ORG_CUR  = T-ORDDET.Org_CurCode + "," + T-ORDDET.Acc_CurCode.
    RUN LIB\CUR_IMP.P(T-ORDDET.Org_CurCode,T-ORDDET.Acc_CurCode, OUTPUT LC_LST_CUR).
    IF LC_ORG_CUR <> LC_LST_CUR THEN ASSIGN LC_TYPE = "P".
                                ELSE ASSIGN LC_TYPE = "S".
    ASSIGN LI_COUNTER = LI_COUNTER + 1.
    CREATE F-ORDSUM.
    ASSIGN F-ORDSUM.Bal_Amount   = 0
           F-ORDSUM.Exc_Amount   = 0
           F-ORDSUM.Fst_Amount   = (IF LC_TYPE = "S" THEN T-ORDDET.OrdOrg_Amount ELSE 0)
           F-ORDSUM.Fst_CurCode  = ENTRY(1,LC_LST_CUR)
           F-ORDSUM.Scd_Amount   = (IF LC_TYPE = "S" THEN 0 ELSE T-ORDDET.OrdOrg_Amount)
           F-ORDSUM.Scd_CurCode  = ENTRY(2,LC_LST_CUR)
           F-ORDSUM.Sum_Act      = LC_TYPE
           F-ORDSUM.Sum_Date     = TODAY
           F-ORDSUM.Sum_Profit   = 0
           F-ORDSUM.Sum_Rate     = 0
           F-ORDSUM.SUM_seq      = LI_COUNTER
           /*F-ORDSUM.Sum_Time     = STRING(TIME,"HH:MM:SS")*/ .
END.
ASSIGN LI_COUNTER = 0.
FOR EACH F-ORDSUM BREAK BY F-ORDSUM.Sum_Act BY F-ORDSUM.Fst_CurCode BY F-ORDSUM.Scd_CurCode:
    IF FIRST-OF(F-ORDSUM.Scd_CurCode) THEN DO:
        ASSIGN LD_FAMOUNT = 0
               LD_SAMOUNT = 0.
    END.
    ASSIGN LD_FAMOUNT = LD_FAMOUNT + F-ORDSUM.Fst_Amount
           LD_SAMOUNT = LD_SAMOUNT + F-ORDSUM.SCD_Amount.
    IF LAST-OF(F-ORDSUM.Scd_CurCode) THEN DO:
        ASSIGN LI_COUNTER = LI_COUNTER + 1.
        CREATE T-ORDSUM.
        BUFFER-COPY F-ORDSUM TO T-ORDSUM.        
        ASSIGN T-ORDSUM.Fst_Amount   = LD_FAmount
               T-ORDSUM.SCD_Amount   = LD_SAmount
               T-ORDSUM.SUM_seq      = LI_COUNTER   /*NEXT-VALUE(ORDSUM_SEQ)*/
               /*T-ORDSUM.Sum_Time     = STRING(TIME,"HH:MM:SS")*/ .
    END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FINAL_PROCESS MAIN-WIN 
PROCEDURE FINAL_PROCESS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT-OUTPUT PARAMETER PC_REF AS CHAR NO-UNDO.
DEF VAR LC_REF      AS CHAR     NO-UNDO.
DEF VAR LI AS INT NO-UNDO.
FINAL_PRO:
DO TRANSACTION 
      ON ERROR  undo FINAL_PRO, RETURN "ERROR"
      ON ENDKEY undo FINAL_PRO, RETURN "ERROR"
      ON STOP   undo FINAL_PRO, RETURN "ERROR"
      ON QUIT   undo FINAL_PRO, RETURN "ERROR":

      /*MESSAGE "ACCOUNTING WITH BANK IS MISSING".      */
      /*
      FOR EACH T-ORDSUM WHERE T-ORDSUM.Exc_Amount <> 0 NO-LOCK:
         /************** DO THE ACCOUNTING WITH THE BANK***************/
      END.
      */

      RUN INSUR\FUNDS\PROCESSFRX1.P.
      IF RETURN-VALUE <> "" THEN UNDO FINAL_PRO, RETURN "ERROR".
      
      ASSIGN LC_REF = STRING(NEXT-VALUE(ORDSUM_SEQ),"999999999")
             PC_REF = LC_REF.
      
      FOR EACH T-ORDSUM:
        CREATE ORDSUM.
        BUFFER-COPY T-ORDSUM TO ORDSUM
                   ASSIGN ORDSUM.SUM_REF = LC_REF.
        IF ERROR-STATUS:ERROR THEN DO:
            MESSAGE "BUFFER COPY ERROR" .
            DO LI = 1 TO ERROR-STATUS:NUM-MESSAGES:
               MESSAGE ERROR-STATUS:GET-MESSAGE(LI).
            END.
            UNDO FINAL_PRO, RETURN "ERROR".
        END.
      END.
      
END. /* TRANSCATION*/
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRINT_SUM MAIN-WIN 
PROCEDURE PRINT_SUM :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER  PC_DONE        AS CHAR     NO-UNDO.
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.

DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LD_CAmount   AS DEC  NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR NO-UNDO.

FOR EACH DOCDET WHERE DOCDET.DocType   = "FXORD-" + GC_STATION:
   DELETE DOCDET.
END.
      
DO WITH FRAME MAIN-Frame:
   LL_Work = no.
   /*
   MESSAGE "Sure you want to Print?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   */
   FOR EACH T-ORDSUM WHERE T-ORDSUM.Sum_Date    = TODAY
                       AND T-ORDSUM.Bal_Amount  <> 0                    
                       AND T-ORDSUM.Exc_Amount  <> 0 NO-LOCK,
       EACH CURRENCY   WHERE CURRENCY.Cur_Code   = T-ORDSUM.Fst_CurCode NO-LOCK,
       EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = T-ORDSUM.Scd_CurCode NO-LOCK:
                       
      IF T-ORDSUM.Sum_Act = "S" THEN ASSIGN LD_CAmount = round(T-ORDSUM.Bal_Amount * T-ORDSUM.Sum_Rate,CURRENCY.Nbr_Dec).
                                ELSE ASSIGN LD_CAmount = round(T-ORDSUM.Bal_Amount / T-ORDSUM.Sum_Rate,t-CURRENCY.Nbr_Dec).

      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "FXORD-" + GC_STATION
             DOCDET.Det_Seq     = T-ORDSUM.Sum_Seq
             DOCDET.Det_Fld1    = (IF (T-ORDSUM.Sum_Act = "P") THEN ("Pur.") ELSE ("Sale")) + " " + 
                                  CURRENCY.Cur_Short + "/" + T-CURRENCY.Cur_Short
             DOCDET.Det_Fld2    = STRING(T-ORDSUM.Sum_Rate,">>>,>>9.999999")
             DOCDET.Det_Fld3    = STRING(T-ORDSUM.Bal_Amount,">>>,>>>,>>>,>>9.99<")                                
             DOCDET.Det_Fld4    = STRING(LD_CAmount,">>>,>>>,>>>,>>9.99<") 
             DOCDET.Det_Fld5    = CURRENCY.Cur_Short
             DOCDET.Det_Fld6    = T-CURRENCY.Cur_Short 
             DOCDET.Det_Fld7    = (IF T-ORDSUM.Exc_Amount <> 0 THEN "Yes" ELSE "No").
             DOCDET.Det_Fld8    = (IF PC_DONE = "D" THEN T-ORDSUM.SUM_REF ELSE "(Tentative)").
    end. 
    find first DOCDET where DOCDET.DocType     = "FXORD-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "ERROR".
    end.

      ASSIGN LC_DocType = "FXORD-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = "ODR-FX"
             lc_work    = "insur\reports\Reports.prl"
             LC_Program = LC_WORK   /*GetProgram(LC_Work, GL_Develop)*/ .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "Orders Forex Processing Printing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PROCESS_RATE MAIN-WIN 
PROCEDURE PROCESS_RATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_COUNTER      AS INT          NO-UNDO.
DEF VAR LD_F_FSTAMNT    AS DEC          NO-UNDO.
DEF VAR LD_F_SCDAMNT    AS DEC          NO-UNDO.
DEF VAR LD_S_FSTAMNT    AS DEC          NO-UNDO.
DEF VAR LD_S_SCDAMNT    AS DEC          NO-UNDO.
DEF VAR LD_FST_DIFF     AS DEC          NO-UNDO.
DEF VAR LD_FX_BAL       AS DEC          NO-UNDO.
DEF VAR LD_NET_AMNT     AS DEC          NO-UNDO.
DEF VAR LD_PROFIT       AS DEC          NO-UNDO.
DEF VAR LD_FAMOUNT      AS DEC          NO-UNDO.
DEF VAR LR_RECID        AS RECID        NO-UNDO.
DEF VAR LI_DEC          AS INT          NO-UNDO.
DEF VAR LD_DIFF_RATE    AS DEC          NO-UNDO.

FOR EACH T-ORDSUM BREAK BY T-ORDSUM.Sum_Act:
    FIND CURRENCY WHERE CURRENCY.CUR_CODE = (IF T-ORDSUM.Sum_Act = "S" THEN T-ORDSUM.Fst_CurCode 
                                                                       ELSE T-ORDSUM.Scd_CurCode)
                  NO-LOCK NO-ERROR.
    ASSIGN LI_DEC = CURRENCY.Nbr_Dec.    
    FIND B-ORDSUM WHERE RECID(B-ORDSUM) = RECID(T-ORDSUM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.    
    IF B-ORDSUM.Sum_Act = "S" THEN ASSIGN B-ORDSUM.Scd_Amount = ROUND(B-ORDSUM.Fst_Amount * B-ORDSUM.Sum_Rate, LI_DEC).
                              ELSE ASSIGN B-ORDSUM.Fst_Amount = TRUNC(B-ORDSUM.Scd_Amount / B-ORDSUM.Sum_Rate, LI_DEC).
END.


FOR EACH T-ORDSUM  BREAK BY T-ORDSUM.Fst_CurCode BY T-ORDSUM.Scd_CurCode BY T-ORDSUM.Sum_Act:
    IF RECID(T-ORDSUM) = LR_RECID THEN NEXT.
    FIND B-ORDSUM WHERE B-ORDSUM.Fst_CurCode  =  T-ORDSUM.fst_CurCode
                    AND B-ORDSUM.Scd_CurCode  =  T-ORDSUM.scd_CurCode 
                    AND B-ORDSUM.Sum_Act      <> T-ORDSUM.Sum_Act
                   NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-ORDSUM THEN DO:
        FIND D-ORDSUM WHERE RECID(D-ORDSUM) = RECID(T-ORDSUM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        ASSIGN D-ORDSUM.Bal_Amount  = D-ORDSUM.Fst_Amount
               D-ORDSUM.Sum_Profit  = 0
               D-ORDSUM.Exc_Amount  = D-ORDSUM.Bal_Amount.
    END.
    ELSE DO:
        ASSIGN LD_FAMOUNT = T-ORDSUM.Fst_Amount - B-ORDSUM.Fst_Amount
               LR_RECID   = RECID(B-ORDSUM).
        FIND D-ORDSUM WHERE RECID(D-ORDSUM) = RECID(T-ORDSUM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        FIND CURRENT B-ORDSUM EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        FIND CURRENCY WHERE CURRENCY.CUR_CODE = (IF T-ORDSUM.Sum_Act = "S" THEN T-ORDSUM.Fst_CurCode 
                                                                           ELSE T-ORDSUM.Scd_CurCode)
                      NO-LOCK NO-ERROR.
        ASSIGN LI_DEC = CURRENCY.Nbr_Dec.
        ASSIGN D-ORDSUM.Bal_Amount  = (IF LD_FAMOUNT < 0 THEN 0 ELSE ABS(LD_FAMOUNT))
               B-ORDSUM.Bal_Amount  = (IF LD_FAMOUNT < 0 THEN ABS(LD_FAMOUNT) ELSE 0) 
               B-ORDSUM.Exc_Amount  = (IF B-ORDSUM.Bal_Amount > 0 THEN B-ORDSUM.Bal_Amount ELSE 0)
               d-ORDSUM.Exc_Amount  = (IF D-ORDSUM.Bal_Amount > 0 THEN D-ORDSUM.Bal_Amount ELSE 0).
        
        ASSIGN LD_DIFF_RATE = ABS(D-ORDSUM.Sum_Rate - B-ORDSUM.Sum_Rate)
               LD_PROFIT  = (IF D-ORDSUM.Fst_Amount > B-ORDSUM.Fst_Amount 
                                THEN (TRUNC(B-ORDSUM.Fst_Amount * LD_DIFF_RATE, LI_DEC))
                                ELSE (TRUNC(D-ORDSUM.Fst_Amount * LD_DIFF_RATE, LI_DEC))
                                ).
        
        /*ASSIGN LD_FX_BAL   = ROUND(ABS(LD_FAMOUNT) * B-ORDSUM.Sum_Rate, LI_DEC)
               LD_NET_AMNT = D-ORDSUM.SCD_Amount -  B-ORDSUM.SCD_Amount
               LD_PROFIT   = LD_FX_BAL - LD_NET_AMNT.               
               LD_PROFIT   = (IF LD_FX_BAL = 0 THEN ABS(LD_FX_BAL - LD_NET_AMNT) 
                                               ELSE LD_FX_BAL - LD_NET_AMNT).    /*LD_NET_AMNT - LD_FX_BAL.*/
               */
        IF B-ORDSUM.Bal_Amount <> D-ORDSUM.Bal_Amount THEN DO:
            IF B-ORDSUM.Bal_Amount > 0 THEN ASSIGN B-ORDSUM.Sum_Profit = LD_PROFIT
                                                   D-ORDSUM.Sum_Profit = 0.
                                       ELSE ASSIGN B-ORDSUM.Sum_Profit = 0
                                                   D-ORDSUM.Sum_Profit = LD_PROFIT.
        
        END.
        ELSE IF B-ORDSUM.Sum_Act = "S" THEN ASSIGN B-ORDSUM.Sum_Profit = LD_PROFIT
                                                   D-ORDSUM.Sum_Profit = 0.
    END.
END.    

/*
    IF FIRST-OF(T-ORDSUM.Scd_CurCode) THEN DO:
        ASSIGN LI_COUNTER   = 0
               LD_F_FSTAMNT = T-ORDSUM.Fst_Amount                                                         
               LD_F_SCDAMNT = T-ORDSUM.Scd_Amount.
    END.
    ASSIGN LI_COUNTER = LI_COUNTER + 1.
    IF LAST-OF(T-ORDSUM.Scd_CurCode) THEN DO:
        IF LI_COUNTER = 1 THEN DO:
            FIND  B-ORDSUM WHERE RECID(B-ORDSUM) = RECID(T-ORDSUM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            ASSIGN B-ORDSUM.Bal_Amount  = (IF B-ORDSUM.Sum_Act = "S" THEN B-ORDSUM.Fst_Amount
                                                                     ELSE B-ORDSUM.Scd_Amount)
                   B-ORDSUM.Sum_Profit  = 0.
        END.
        ELSE DO:
            ASSIGN LD_S_FSTAMNT = (IF T-ORDSUM.Sum_Act = "S" THEN T-ORDSUM.Fst_Amount
                                                             ELSE T-ORDSUM.Scd_Amount)
                                                         
                   LD_S_SCDAMNT = (IF T-ORDSUM.Sum_Act = "S" THEN T-ORDSUM.Scd_Amount
                                                             ELSE T-ORDSUM.Fst_Amount).
                                                             
            ASSIGN LD_FST_DIFF = LD_F_FSTAMNT - LD_S_FSTAMNT.
            

            FIND B-ORDSUM WHERE B-ORDSUM.Fst_CurCode  = T-ORDSUM.Scd_CurCode
                            AND B-ORDSUM.Scd_CurCode  = T-ORDSUM.Fst_CurCode
                            AND B-ORDSUM.Sum_Act      <> T-ORDSUM.Sum_Act
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            ASSIGN B-ORDSUM.Bal_Amount  = (IF LD_FST_DIFF < 0 THEN 0 ELSE LD_FST_DIFF)
                   B-ORDSUM.Sum_Profit  = .
            FIND D-ORDSUM WHERE RECID(D-ORDSUM) = RECID(T-ORDSUM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            ASSIGN D-ORDSUM.Bal_Amount  = (IF LD_FST_DIFF < 0 THEN 0 ELSE ABS(LD_FST_DIFF))
                   D-ORDSUM.Sum_Profit  = .
        END.
    END.
    
END.
*/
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
DEF VAR LI_DEC      AS INT      NO-UNDO.

FOR EACH   T-ORDDET:
    DELETE T-ORDDET.
END.
FOR EACH   T-ORDSUM:
    DELETE T-ORDSUM.
END.
ASSIGN LC_LstFd = ""
       LC_LstCy = "".
FOR EACH ORDDET WHERE ORDDET.ORDDET_STATUS = "U"  NO-LOCK 
                      BREAK by ORDDET.Org_CurCode:
    FIND CURRENCY WHERE CURRENCY.CUR_CODE = ORDDET.Org_CurCode NO-LOCK NO-ERROR.
    ASSIGN LI_DEC = CURRENCY.Nbr_Dec.
    CREATE T-ORDDET.
    BUFFER-COPY ORDDET TO T-ORDDET.
 /*   ASSIGN T-ORDDET.OrdOrg_Amount = ROUND((T-ORDDET.OrdOrg_Amount  * T-ORDDET.OrdDet_Perc) / 100,LI_DEC).*/
END.

RUN OPEN_QUERY.

/*do with frame main-frame:
 *     assign LC_MSG:screen-value = ""
 *            lc_msg
 *            TG-ProError = no
 *            TG-ProError:screen-value = string(TG-ProError).
 *            .
 * end.*/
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
         Btn_Summary:SENSITIVE  = ((GL_Develop OR (ENTRY(1,Btn_Summary:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDDET AND NOT AVAILABLE T-ORDSUM)
         Btn_Rates:SENSITIVE    = ((GL_Develop OR (ENTRY(1,Btn_Rates:PRIVATE-DATA)   = "1")) AND AVAILABLE T-ORDSUM AND NOT LL_CPT_RATE)
         Btn_Process:SENSITIVE  = ((GL_Develop OR (ENTRY(1,Btn_Process:PRIVATE-DATA) = "1")) AND AVAILABLE T-ORDSUM AND LL_CPT_RATE)
         Btn_PRINT:SENSITIVE    = ((GL_Develop OR (ENTRY(1,Btn_PRINT:PRIVATE-DATA)   = "1")) AND AVAILABLE T-ORDSUM AND LL_CPT_RATE)
         Btn_UPDATE:SENSITIVE   = ((GL_Develop OR (ENTRY(1,Btn_UPDATE:PRIVATE-DATA)  = "1")) AND AVAILABLE T-ORDSUM AND LL_UPD)
         Btn_CANCEL:SENSITIVE   = ((GL_Develop OR (ENTRY(1,Btn_UPDATE:PRIVATE-DATA)  = "1")) AND AVAILABLE T-ORDSUM).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPDATE_RATE MAIN-WIN 
PROCEDURE UPDATE_RATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ORDSUM  FOR T-ORDSUM.

FOR EACH T-ORDSUM:
    FIND B-ORDSUM WHERE RECID(B-ORDSUM) = RECID(T-ORDSUM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    ASSIGN B-ORDSUM.Bal_Amount = 0
           B-ORDSUM.Exc_Amount = 0
           B-ORDSUM.Sum_Profit = 0.
           /*B-ORDSUM.Sum_Rate   = 0.*/
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE validate_rate MAIN-WIN 
PROCEDURE validate_rate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LR_RECID        AS RECID        NO-UNDO.

IF CAN-FIND(FIRST T-ORDSUM WHERE T-ORDSUM.Sum_Rate = 0) THEN DO:
    MESSAGE "You Must Introduce Rates Before".
    RETURN "ERROR".
END.
FOR EACH T-ORDSUM  BREAK BY T-ORDSUM.Fst_CurCode BY T-ORDSUM.Scd_CurCode:
    IF RECID(T-ORDSUM) = LR_RECID THEN NEXT.
    FIND B-ORDSUM WHERE B-ORDSUM.Fst_CurCode  =  T-ORDSUM.fst_CurCode
                    AND B-ORDSUM.Scd_CurCode  =  T-ORDSUM.scd_CurCode 
                    AND B-ORDSUM.Sum_Act      <> T-ORDSUM.Sum_Act
                   NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-ORDSUM THEN NEXT.
    IF T-ORDSUM.Sum_Rate < B-ORDSUM.Sum_Rate AND T-ORDSUM.Sum_ACT = "P" THEN DO:
        MESSAGE "Purchase Rate Must Be Greater Or Equal Then Sale Rate".
        return "error".
    END.
    IF T-ORDSUM.Sum_ACT = "P" AND (B-ORDSUM.Sum_Rate * (({&DIFF_RATE} / 100) + 1)) < T-ORDSUM.Sum_Rate THEN DO:
        MESSAGE "Error In Rates".
        RETURN "ERROR".
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

