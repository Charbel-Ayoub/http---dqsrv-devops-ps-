&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE a-ordplace NO-UNDO LIKE ORDPLACE.
DEFINE BUFFER T-CODES FOR CODES.
DEFINE BUFFER t-CUR FOR CURRENCY.
DEFINE NEW SHARED TEMP-TABLE t-ORDDET NO-UNDO LIKE ORDDET.
DEFINE NEW SHARED TEMP-TABLE t-ORDPLACE NO-UNDO LIKE ORDPLACE.
DEFINE NEW SHARED TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           ORDQRY
&SCOPED-DEFINE MAIN-TABLE       a-ordplace
&SCOPED-DEFINE MAIN-KEY         a-ordplace.ORDPLACE_NO
&SCOPED-DEFINE MAIN-LOG         STRING(a-ordplace.pin)
&SCOPED-DEFINE MAIN-WHERE      WHERE CAN-DO(LC_REF,STRING(ordplace.ORDPLACE_NO)) and ~
                                     CAN-DO(LC_PIN,STRING(ordplace.pin)) NO-LOCK, ~
                               EACH CURRENCY WHERE CURRENCY.Cur_Code = a-ordplace.CurCode OUTER-JOIN NO-LOCK, ~
                               EACH FUNDS WHERE FUNDS.FundCode = a-ordplace.FundCode OUTER-JOIN NO-LOCK, ~
                               EACH PERSONS OF a-ordplace OUTER-JOIN NO-LOCK, ~
                               EACH T-CODES WHERE T-CODES.Tbl_Name = "ORDER_STATUS" ~
                                              AND T-CODES.Code = a-ordplace.ORDPLACE_Status OUTER-JOIN
                               
&SCOPED-DEFINE MAIN-BY-1       

&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              a-ordplace.FundCode
&SCOPED-DEFINE M-NXT-P          a-ordplace.CurCode 
&SCOPED-DEFINE M-DESC           a-ordplace.ORDPLACE_Status
&SCOPED-DEFINE M-DEL-MSG        "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      YES
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no


&SCOPED-DEFINE CHILD-TABLE      T-ORDDET
&SCOPED-DEFINE CHILD-RELKEY     t-ORDDET.ORDPLACE_NO
&SCOPED-DEFINE CHILD-KEY        t-ORDDET.ORDPLACE_NO
&SCOPED-DEFINE CHILD-WHERE-DEL  WHERE T-orddet.ORDPLACE_NO = a-ordplace.ORDPLACE_NO 
&SCOPED-DEFINE CHILD-LOG        STRING(t-ORDDET.Fiscal_Year)

&SCOPED-DEFINE CHILD-WHERE      WHERE T-orddet.ORDPLACE_NO = a-ordplace.ORDPLACE_NO and ~
                                      T-OrdDet.FundCode    = a-ordplace.fundcode NO-LOCK, ~
                                EACH CURRENCY WHERE CURRENCY.Cur_Code =  t-ORDDET.Acc_CurCode OUTER-JOIN NO-LOCK,~
                                EACH CODES WHERE CODES.Tbl_Name  = "OrdDet_Status" AND CODES.Code =  t-ORDDET.OrdDet_Status OUTER-JOIN  NO-LOCK,~
                                EACH ORDHDR WHERE ORDHDR.Fiscal_Year = t-ORDDET.Fiscal_Year AND~
                                                   ORDHDR.Station_No  = t-ORDDET.Station_No  AND ~
                                                   ORDHDR.Order_No    = t-ORDDET.Order_No OUTER-JOIN NO-LOCK,~
                                EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN OUTER-JOIN

&SCOPED-DEFINE CHILD-BY-1       
&SCOPED-DEFINE CHILD-BY-2       
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE CKL              t-ORDDET.FundCode
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          t-ORDDET.Fiscal_Year
&SCOPED-DEFINE CHILD-DISPLAY    string(t-ORDDET.Fiscal_Year)

      
&SCOPED-DEFINE MANDATORY-LIST   t-ORDDET.Fiscal_Year
&SCOPED-DEFINE RETURN-LIST      t-ORDDET.Fiscal_Year


/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define & Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = "Execution Date,1".
                                /*
       LI_ORD_CHILD          = 2                       /* 2 Indexes for CHILD */
       LC_ORDLST_CHILD       = "Fund Code,1,Product,2"
       LL_CHILD_ORDER        = True                    /* Primary Index */
       LL_CHILD_ORDER        = False                   /* User-Selected Index */*/
       .
{incl\DQ-LOOKUP.I}
/* APPLICATION LOCAL VARIABLES:                                               */
/* {insur\funds\placeorder.i "new"} */
/* {incl\getnewdate.i}              */
/* {incl\GetCur.i}                  */
/* {insur\funds\gen_actg.i "new"}   */
DEF BUFFER B-CODES FOR CODES.
DEF BUFFER B-ORDTRN FOR ORDTRN.
DEF BUFFER B-ORDHDR FOR ORDHDR.
DEF BUFFER B-ORDDET FOR ORDDET.

DEF VAR LC_REF      AS CHAR   INIT "*"   NO-UNDO.
DEF VAR LC_PIN      AS CHAR   INIT "*"   NO-UNDO.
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

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME child-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-OrdDet CURRENCY CODES ORDHDR PERSONS ~
a-ordplace FUNDS T-CODES

/* Definitions for BROWSE child-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-child-BRW ~
IF (T-ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") ~
T-OrdDet.FundCode T-OrdDet.OrdDet_Unit CURRENCY.Cur_Short ~
T-OrdDet.OrdDet_Amount CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-child-BRW 
&Scoped-define QUERY-STRING-child-BRW FOR EACH T-OrdDet ~
      WHERE T-orddet.ORDPLACE_NO = a-ordplace.ORDPLACE_NO and  ~
T-OrdDet.FundCode    = a-ordplace.fundcode NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-OrdDet.Acc_CurCode OUTER-JOIN NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDDET_STATUS" ~
AND CODES.Code = T-OrdDet.OrdDet_Status OUTER-JOIN NO-LOCK, ~
      EACH ORDHDR WHERE ORDHDR.Fiscal_Year = T-OrdDet.Fiscal_Year ~
AND ORDHDR.Station_No = T-OrdDet.Station_No ~
AND ORDHDR.Order_No = T-OrdDet.Order_No ~
 OUTER-JOIN NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-child-BRW OPEN QUERY child-BRW FOR EACH T-OrdDet ~
      WHERE T-orddet.ORDPLACE_NO = a-ordplace.ORDPLACE_NO and  ~
T-OrdDet.FundCode    = a-ordplace.fundcode NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-OrdDet.Acc_CurCode OUTER-JOIN NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORDDET_STATUS" ~
AND CODES.Code = T-OrdDet.OrdDet_Status OUTER-JOIN NO-LOCK, ~
      EACH ORDHDR WHERE ORDHDR.Fiscal_Year = T-OrdDet.Fiscal_Year ~
AND ORDHDR.Station_No = T-OrdDet.Station_No ~
AND ORDHDR.Order_No = T-OrdDet.Order_No ~
 OUTER-JOIN NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = ORDHDR.PIN OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-child-BRW T-OrdDet CURRENCY CODES ORDHDR ~
PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-child-BRW T-OrdDet
&Scoped-define SECOND-TABLE-IN-QUERY-child-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-child-BRW CODES
&Scoped-define FOURTH-TABLE-IN-QUERY-child-BRW ORDHDR
&Scoped-define FIFTH-TABLE-IN-QUERY-child-BRW PERSONS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW a-ordplace.ORDPLACE_NO ~
a-ordplace.PIN ~
IF (a-ordplace.Placed_Trns = "P") THEN ("Purchase") ELSE ("Sale") ~
a-ordplace.FundCode T-CODES.Eng_Full a-ordplace.ORDPLACE_SDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH a-ordplace ~
      WHERE CAN-DO(LC_REF,STRING(a-ordplace.ORDPLACE_NO)) and  ~
CAN-DO(LC_PIN,STRING(a-ordplace.pin)) NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = a-ordplace.CurCode OUTER-JOIN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = a-ordplace.FundCode OUTER-JOIN NO-LOCK, ~
      EACH PERSONS OF a-ordplace OUTER-JOIN NO-LOCK, ~
      EACH T-CODES WHERE T-CODES.Tbl_Name = "ORDER_STATUS"  ~
AND  T-CODES.Code = a-ordplace.ORDPLACE_Status OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH a-ordplace ~
      WHERE CAN-DO(LC_REF,STRING(a-ordplace.ORDPLACE_NO)) and  ~
CAN-DO(LC_PIN,STRING(a-ordplace.pin)) NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = a-ordplace.CurCode OUTER-JOIN NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = a-ordplace.FundCode OUTER-JOIN NO-LOCK, ~
      EACH PERSONS OF a-ordplace OUTER-JOIN NO-LOCK, ~
      EACH T-CODES WHERE T-CODES.Tbl_Name = "ORDER_STATUS"  ~
AND  T-CODES.Code = a-ordplace.ORDPLACE_Status OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW a-ordplace CURRENCY FUNDS PERSONS ~
T-CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW a-ordplace
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW FUNDS
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW PERSONS
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW T-CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-child-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS t-ORDDET.FundCode t-ORDDET.Fiscal_Year ~
t-ORDDET.ORDPLACE_NO 
&Scoped-define ENABLED-TABLES t-ORDDET
&Scoped-define FIRST-ENABLED-TABLE t-ORDDET
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child 
&Scoped-Define DISPLAYED-FIELDS t-ORDDET.FundCode t-ORDDET.Fiscal_Year ~
t-ORDDET.ORDPLACE_NO 
&Scoped-define DISPLAYED-TABLES t-ORDDET
&Scoped-define FIRST-DISPLAYED-TABLE t-ORDDET


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Order ORDHDR.Order_Date Lc_type ORD_PIN Desc_Pin ~
ord_Acc_Key t-ORDDET.Order_Libelle ORDER-FILL Desc_Pin-2 FUNDS.FundDesc ~
a-ordplace.ORDPLACE_DATE 
&Scoped-define List-4 a-ordplace.Received_Part a-ordplace.SBIDPValue ~
a-ordplace.SASKPValue a-ordplace.Received_Amounts a-ordplace.Received_VDATE 
&Scoped-define List-5 a-ordplace.Placed_Part a-ordplace.Placed_Amounts 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_First_Child 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83 BY 1.86.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_PrntConf 
     LABEL "Print &Confirmation" 
     SIZE 28 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_RLBk 
     LABEL "Roll Back" 
     SIZE 28 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_trn 
     LABEL "View &Transaction" 
     SIZE 28 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE Desc_Pin AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 52.8 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Desc_Pin-2 AS CHARACTER FORMAT " X(256)":U 
     LABEL "PIN Desc" 
      VIEW-AS TEXT 
     SIZE 60 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Fund Manager Pin" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.2 BY 1 NO-UNDO.

DEFINE VARIABLE F_REF AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "Reference No." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Order AS CHARACTER FORMAT " X(256)":U 
     LABEL "Ref" 
      VIEW-AS TEXT 
     SIZE 22 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_type AS CHARACTER FORMAT " X(256)":U 
     LABEL "Type" 
      VIEW-AS TEXT 
     SIZE 20 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 1 BY .24
     FGCOLOR 8  NO-UNDO.

DEFINE VARIABLE ord_Acc_Key AS CHARACTER FORMAT " X(20)" 
     LABEL "A/c" 
      VIEW-AS TEXT 
     SIZE 27.2 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE ORD_PIN AS INTEGER FORMAT " >>>>>>>9" INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107 BY 1.91.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77 BY 1.91.

DEFINE RECTANGLE RECT-152
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30 BY 4.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30 BY 2.86.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44 BY 5.38.

DEFINE RECTANGLE RECT-155
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30 BY 1.62.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 123 BY 1.86
     BGCOLOR 8 .

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 72 BY 1.81.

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
DEFINE QUERY child-BRW FOR 
      T-OrdDet, 
      CURRENCY, 
      CODES, 
      ORDHDR, 
      PERSONS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      a-ordplace, 
      CURRENCY, 
      FUNDS, 
      PERSONS, 
      T-CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE child-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS child-BRW MAIN-WIN _STRUCTURED
  QUERY child-BRW NO-LOCK DISPLAY
      IF (T-ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") COLUMN-LABEL " Type" FORMAT "X(11)":U
            WIDTH 8.8
      T-OrdDet.FundCode COLUMN-LABEL "F/I Code" FORMAT "X(10)":U
            WIDTH 11
      T-OrdDet.OrdDet_Unit COLUMN-LABEL " Nbr of Units" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 16.2
      CURRENCY.Cur_Short COLUMN-LABEL " C / Y" FORMAT "X(7)":U
      T-OrdDet.OrdDet_Amount COLUMN-LABEL " Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 17.8
      CODES.Eng_Full COLUMN-LABEL " Status" FORMAT "X(15)":U WIDTH 14.8
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 84 BY 6.19
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      a-ordplace.ORDPLACE_NO COLUMN-LABEL "Reference No" FORMAT ">>>>>>>>>9":U
            COLUMN-FONT 1 LABEL-FONT 1
      a-ordplace.PIN FORMAT "99999999":U WIDTH 10.6 COLUMN-FONT 1 LABEL-FONT 1
      IF (a-ordplace.Placed_Trns = "P") THEN ("Purchase") ELSE ("Sale") COLUMN-LABEL "Transaction" FORMAT "x(8)":U
            WIDTH 11.2
      a-ordplace.FundCode COLUMN-LABEL "F/I Code" FORMAT "X(10)":U
            WIDTH 10.4
      T-CODES.Eng_Full COLUMN-LABEL "Status" FORMAT "X(10)":U
      a-ordplace.ORDPLACE_SDate FORMAT "99/99/9999":U WIDTH 11.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 77 BY 5.38
         FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHILD-UPDATE-FRAME
     t-ORDDET.FundCode AT ROW 1.95 COL 22 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     t-ORDDET.Fiscal_Year AT ROW 1.95 COL 58 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6 BY 1.1
     t-ORDDET.ORDPLACE_NO AT ROW 3.38 COL 28 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     B_OK_CHILD AT ROW 5.29 COL 5.4 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 5.29 COL 22.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 5.38 COL 56
     BN_Prev_Child AT ROW 5.38 COL 61.6
     BN_Next_Child AT ROW 5.38 COL 67.2
     BN_Last_Child AT ROW 5.38 COL 72.8
     B_HELP_CHILD AT ROW 5.38 COL 79.8 HELP
          "Help"
     RECT-2 AT ROW 5.05 COL 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 33.8 ROW 2.81
         SIZE 87 BY 7.71
         FONT 8
         TITLE "Detail":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     a-ordplace.CurCode AT ROW 1.48 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 4 BY 1.1
     a-ordplace.ORDPLACE_NO AT ROW 1.71 COL 50 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     a-ordplace.FundCode AT ROW 2.91 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     a-ordplace.PIN AT ROW 3.14 COL 50 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.1
     a-ordplace.ORDPLACE_Status AT ROW 4.1 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.1
     B_OK_MAIN AT ROW 6 COL 5.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 6 COL 21.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 6 COL 45
     BN_Prev_Main AT ROW 6 COL 50.6
     BN_Next_Main AT ROW 6 COL 56.2
     BN_Last_Main AT ROW 6 COL 61.8
     B_HELP_MAIN AT ROW 6 COL 68.4 HELP
          "Help"
     RECT-1 AT ROW 5.76 COL 3
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 18.8 ROW 1.67
         SIZE 78.8 BY 8.38
         FONT 8
         TITLE "Main Update Frame":L.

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
         AT COL 29.2 ROW 3.27
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 101 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 106.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 112.2 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 117.8 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.38 COL 2
     F_REF AT ROW 1.67 COL 42 COLON-ALIGNED
     F_PIN AT ROW 1.67 COL 83.4 COLON-ALIGNED
     child-BRW AT ROW 11 COL 2 HELP
          "Select Orders"
     LC_Order AT ROW 11.57 COL 100.2 COLON-ALIGNED
     ORDHDR.Order_Date AT ROW 12.24 COL 100.2 COLON-ALIGNED
          LABEL "Date" FORMAT "99/99/99"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     Lc_type AT ROW 12.91 COL 100.2 COLON-ALIGNED
     Btn_PrntConf AT ROW 8.91 COL 96 HELP
          "Print Confirmation"
     ORD_PIN AT ROW 17.67 COL 5.6 COLON-ALIGNED
     Desc_Pin AT ROW 17.67 COL 19.2 COLON-ALIGNED NO-LABEL
     ord_Acc_Key AT ROW 17.67 COL 78.4 COLON-ALIGNED
     t-ORDDET.Order_Libelle AT ROW 18.38 COL 14.8 COLON-ALIGNED FORMAT " X(100)"
           VIEW-AS TEXT 
          SIZE 90.8 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     ORDER-FILL AT ROW 9.81 COL 81 COLON-ALIGNED NO-LABEL
     a-ordplace.Received_Part AT ROW 4.57 COL 103 COLON-ALIGNED FORMAT " >>>,>>>,>>9.9<<<<<<<<<"
           VIEW-AS TEXT 
          SIZE 19 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     a-ordplace.SBIDPValue AT ROW 5.29 COL 103 COLON-ALIGNED
          LABEL "BID Part Value" FORMAT " >>>,>>>,>>9.9<<<<<<"
           VIEW-AS TEXT 
          SIZE 19 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     a-ordplace.SASKPValue AT ROW 6 COL 103 COLON-ALIGNED
          LABEL "ASK Part Value" FORMAT " >>>,>>>,>>9.9<<<<<<"
           VIEW-AS TEXT 
          SIZE 19 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     a-ordplace.Received_Amounts AT ROW 6.71 COL 103 COLON-ALIGNED
          LABEL "Amount" FORMAT " >>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     a-ordplace.Received_VDATE AT ROW 7.43 COL 103 COLON-ALIGNED FORMAT "99/99/99"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     a-ordplace.Placed_Part AT ROW 4.57 COL 103 COLON-ALIGNED FORMAT " >>>,>>>,>>9.9<<<<<<<<<"
           VIEW-AS TEXT 
          SIZE 19 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     a-ordplace.Placed_Amounts AT ROW 5.29 COL 103 COLON-ALIGNED FORMAT " >>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 19 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     Btn_trn AT ROW 13.76 COL 96 HELP
          "Print Confirmation"
     Desc_Pin-2 AT ROW 9.24 COL 16 COLON-ALIGNED
     FUNDS.FundDesc AT ROW 9.95 COL 16 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 60 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     a-ordplace.ORDPLACE_DATE AT ROW 3.86 COL 103 COLON-ALIGNED
          LABEL "Placed On"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.8 BY 18.71
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     Btn_RLBk AT ROW 15.14 COL 96 HELP
          "Print Confirmation"
     RECT-150 AT ROW 17.43 COL 2
     RECT-153 AT ROW 13.62 COL 95
     RECT-154 AT ROW 3.38 COL 81
     RECT-155 AT ROW 8.67 COL 95
     TOOLBAR-RECT AT ROW 1.24 COL 2
     RECT-151 AT ROW 8.95 COL 2
     RECT-152 AT ROW 11.1 COL 95
     " Order" VIEW-AS TEXT
          SIZE 7 BY .67 AT ROW 10.76 COL 96.2
          FGCOLOR 0 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.8 BY 18.71
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: a-ordplace T "NEW SHARED" NO-UNDO ims ORDPLACE
      TABLE: T-CODES B "?" ? ims CODES
      TABLE: t-CUR B "?" ? ims CURRENCY
      TABLE: t-ORDDET T "NEW SHARED" NO-UNDO ims ORDDET
      TABLE: t-ORDPLACE T "NEW SHARED" NO-UNDO ims ORDPLACE
      TABLE: T-ORDTRN T "NEW SHARED" NO-UNDO ims ORDTRN
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Fund Manager Order"
         COLUMN             = 11.2
         ROW                = 6.76
         HEIGHT             = 18.76
         WIDTH              = 125.8
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR BUTTON B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CODES-FORM".

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB child-BRW F_PIN MAIN-FRAME */
/* SETTINGS FOR BUTTON Btn_RLBk IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_RLBk:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "order-place".

ASSIGN 
       child-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN Desc_Pin IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Desc_Pin-2 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN FUNDS.FundDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Order IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Lc_type IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDHDR.Order_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN t-ORDDET.Order_Libelle IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN a-ordplace.ORDPLACE_DATE IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN ord_Acc_Key IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORD_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN a-ordplace.Placed_Amounts IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN a-ordplace.Placed_Part IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN a-ordplace.Received_Amounts IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN a-ordplace.Received_Part IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN a-ordplace.Received_VDATE IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-FORMAT                                    */
/* SETTINGS FOR RECTANGLE RECT-150 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-153 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-154 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-155 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN a-ordplace.SASKPValue IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN a-ordplace.SBIDPValue IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE child-BRW
/* Query rebuild information for BROWSE child-BRW
     _TblList          = "Temp-Tables.T-OrdDet,ims.CURRENCY WHERE Temp-Tables.T-OrdDet ...,ims.CODES WHERE Temp-Tables.T-OrdDet ...,ims.ORDHDR WHERE Temp-Tables.T-OrdDet ...,ims.PERSONS WHERE ims.ORDHDR ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER, OUTER, OUTER, OUTER"
     _Where[1]         = "T-orddet.ORDPLACE_NO = a-ordplace.ORDPLACE_NO and 
T-OrdDet.FundCode    = a-ordplace.fundcode"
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
"T-OrdDet.FundCode" "F/I Code" ? "character" ? ? ? ? ? ? no ? no no "11" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-OrdDet.OrdDet_Unit
"T-OrdDet.OrdDet_Unit" " Nbr of Units" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? ? ? ? ? ? no ? no no "16.2" yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-OrdDet.OrdDet_Amount
"T-OrdDet.OrdDet_Amount" " Amount" ? "decimal" ? ? ? ? ? ? no ? no no "17.8" yes no no "U" "" ""
     _FldNameList[6]   > ims.CODES.Eng_Full
"CODES.Eng_Full" " Status" "X(15)" "character" ? 12 ? 12 15 ? no ? no no "14.8" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE child-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.a-ordplace,ims.CURRENCY WHERE Temp-Tables.a-ordplace ... ...,ims.FUNDS WHERE Temp-Tables.a-ordplace ...,ims.PERSONS OF Temp-Tables.a-ordplace,Temp-Tables.T-CODES WHERE Temp-Tables.a-ordplace ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER, OUTER, OUTER, OUTER"
     _Where[1]         = "CAN-DO(LC_REF,STRING(a-ordplace.ORDPLACE_NO)) and 
CAN-DO(LC_PIN,STRING(a-ordplace.pin))"
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.a-ordplace.CurCode"
     _JoinCode[3]      = "ims.FUNDS.FundCode = Temp-Tables.a-ordplace.FundCode"
     _JoinCode[5]      = "Temp-Tables.T-CODES.Tbl_Name = ""ORDER_STATUS"" 
AND  Temp-Tables.T-CODES.Code = Temp-Tables.a-ordplace.ORDPLACE_Status"
     _FldNameList[1]   > Temp-Tables.a-ordplace.ORDPLACE_NO
"a-ordplace.ORDPLACE_NO" "Reference No" ? "integer" ? ? 1 ? ? 1 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.a-ordplace.PIN
"a-ordplace.PIN" ? ? "integer" ? ? 1 ? ? 1 no ? no no "10.6" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"IF (a-ordplace.Placed_Trns = ""P"") THEN (""Purchase"") ELSE (""Sale"")" "Transaction" "x(8)" ? ? ? ? ? ? ? no ? no no "11.2" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.a-ordplace.FundCode
"a-ordplace.FundCode" "F/I Code" ? "character" ? ? ? ? ? ? no ? no no "10.4" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-CODES.Eng_Full
"T-CODES.Eng_Full" "Status" "X(10)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.a-ordplace.ORDPLACE_SDate
"a-ordplace.ORDPLACE_SDate" ? ? "date" ? ? ? ? ? ? no ? no no "11.6" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Detail */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Main Update Frame */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ORDER-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON END-ERROR OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Cancel_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON GO OF FRAME ORDER-FRAME /* Set Order To */
DO:
  FRAME MAIN-FRAME:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON HELP OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Help_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_First_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Child MAIN-WIN
ON CHOOSE OF BN_First_Child IN FRAME CHILD-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Child MAIN-WIN
ON CHOOSE OF BN_Last_Child IN FRAME CHILD-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Child MAIN-WIN
ON CHOOSE OF BN_Next_Child IN FRAME CHILD-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Child MAIN-WIN
ON CHOOSE OF BN_Prev_Child IN FRAME CHILD-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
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
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_PrntConf
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_PrntConf MAIN-WIN
ON CHOOSE OF Btn_PrntConf IN FRAME MAIN-FRAME /* Print Confirmation */
DO:
    RUN creat_prt.
    IF a-ordplace.ORDPLACE_Status <> "W" THEN RUN PRT_BOTH.
                                         /*RUN insur\funds\prt_ordeconf.p. */
                                         ELSE RUN insur\funds\prt_orderplc.p(A-ORDPLACE.ORDPLACE_NO). 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_RLBk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_RLBk MAIN-WIN
ON CHOOSE OF Btn_RLBk IN FRAME MAIN-FRAME /* Roll Back */
DO:
  RUN insur\funds\confirm_rollback.p(a-ordplace.ORDPLACE_NO,a-ordplace.ORDPLACE_seq).
  IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
  {&OPEN-QUERY-MAIN-BRW}  
  {&OPEN-QUERY-CHILD-BRW} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_trn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_trn MAIN-WIN
ON CHOOSE OF Btn_trn IN FRAME MAIN-FRAME /* View Transaction */
DO:
  /*RUN insur\funds\ordtrn_qry.w(F_REF,A-ORDPLACE.FundCode).*/
  RUN CREAT_TRNS.
  FIND FIRST T-ORDTRN NO-LOCK NO-ERROR.
  IF AVAILABLE T-ORDTRN THEN DO:
      IF T-ORDTRN.ORDTRN_FISCAL <> "" THEN 
      RUN INSUR\FUNDS\ORDTRN.W (T-ORDTRN.ORDTRN_FISCAL,T-ORDTRN.ORDTRN_STATION,T-ORDTRN.ORDTRN_NO,T-ORDTRN.ORDTRN_SEQ ).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF LC_FOCUS = "C" 
      THEN APPLY "ENTRY" TO CHILD-BRW IN FRAME MAIN-FRAME.
   {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclM.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_CHILD MAIN-WIN
ON CHOOSE OF B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME /* Help */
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkM.i}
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
   IF LC_FOCUS = "M" THEN DO:
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME child-BRW
&Scoped-define SELF-NAME child-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL child-BRW MAIN-WIN
ON CTRL-J OF child-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL child-BRW MAIN-WIN
ON DELETE-CHARACTER OF child-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL child-BRW MAIN-WIN
ON ENTRY OF child-BRW IN FRAME MAIN-FRAME
DO:
  /* LC_ENTRY = "D".
   {incl\TM-MNEnt.i}*/
    RUN VC-CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL child-BRW MAIN-WIN
ON INSERT-MODE OF child-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     {incl\TM-Add.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL child-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF child-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL child-BRW MAIN-WIN
ON RETURN OF child-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL child-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF child-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL child-BRW MAIN-WIN
ON VALUE-CHANGED OF child-BRW IN FRAME MAIN-FRAME
DO:
   /*{incl\TM-MNVCh.i}                                                                              */
    RUN VC-CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_PIN MAIN-WIN
ON HELP OF F_PIN IN FRAME MAIN-FRAME /* Fund Manager Pin */
DO:
  /*&SCOPED-DEFINE DESC-FIELD        */
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl\PINhelp.i}
  /*&UNDEFINE DESC-FIELD*/
  &UNDEFINE DISPLAY-MSG

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_PIN MAIN-WIN
ON LEAVE OF F_PIN IN FRAME MAIN-FRAME /* Fund Manager Pin */
DO:
    IF f_pin:SCREEN-VALUE <> STRING(0) AND f_ref:SCREEN-VALUE <> string(0) THEN DO:
         /*&SCOPED-DEFINE DESC-FIELD         */
         &SCOPED-DEFINE DISPLAY-MSG        yes
         {incl\PINLeave.i}
         /*&UNDEFINE DESC-FIELD*/
         &UNDEFINE DISPLAY-MSG
    END.
         assign F_PIN.
         run tmpdet_query.
         /*RUN Open_Query.*/
      /*{&open-query-child-brw}*/
         {&OPEN-QUERY-MAIN-BRW}  
         {&OPEN-QUERY-CHILD-BRW} 
         RUN Update_Buttons.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_REF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_REF MAIN-WIN
ON LEAVE OF F_REF IN FRAME MAIN-FRAME /* Reference No. */
DO:
  assign {&self-name}.
  FOR EACH a-ordplace:
      DELETE a-ordplace.
  END.
  FOR EACH T-ORDDET:
      DELETE T-ORDDET.
  END.
  RUN Open_Query.
  {&open-query-child-brw}
  RUN FIELD_visible.
  RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  {incl\TM-MNEnt.i}
  APPLY "ENTRY" TO CHILD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    {incl\TM-MNVCh.i}
    RUN FIELD_visible.
    IF AVAILABLE A-ORDPLACE THEN DO:
        find persons where persons.pin = A-ORDPLACE.PIN no-lock no-error.
        if available persons then ASSIGN DESC_PIN-2:SCREEN-VALUE  = {incl\fullname.i}.
                             ELSE ASSIGN DESC_PIN-2:SCREEN-VALUE  = "".
    
    ASSIGN Btn_RLBk:sensitive = (gl_develop AND A-ordplace.ORDPLACE_Status = "P").
    END.
    RUN VC-CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME child-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN TMPDET_QUERY.
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{incl\Void.msc}                     /* MAIN  Table SPECIAL Code - Void file */
{Incl\void.csc}           /* CHILD Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE creat_prt MAIN-WIN 
PROCEDURE creat_prt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-ORDPLACE:
    DELETE T-ORDPLACE.
END.
FOR EACH ORDPLACE WHERE ORDPLACE.ORDPLACE_NO = A-ORDPLACE.ORDPLACE_NO NO-LOCK:
    CREATE T-ordplace.
    BUFFER-COPY ORDplace TO T-ordplace.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREAT_TRNS MAIN-WIN 
PROCEDURE CREAT_TRNS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH t-ordtrn:
    DELETE t-ordtrn.
END.
FIND CURRENT T-ORDDET NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-ORDDET THEN RETURN "".
    FOR EACH ORDTRN WHERE ORDTRN.Fiscal_Year  = t-ORDdet.Fiscal_Year
                      AND ORDTRN.Station_No   = t-ORDdet.Station_No
                      AND ORDTRN.Order_No     = t-ORDdet.Order_No
                      AND ORDTRN.Order_Seq    = t-ORDdet.Order_Seq
                    NO-LOCK:
        CREATE T-ORDTRN.
        BUFFER-COPY ORDTRN TO T-ORDTRN.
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
  DISPLAY F_REF F_PIN LC_Order Lc_type ORD_PIN Desc_Pin ord_Acc_Key ORDER-FILL 
          Desc_Pin-2 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FUNDS THEN 
    DISPLAY FUNDS.FundDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ORDHDR THEN 
    DISPLAY ORDHDR.Order_Date 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE t-ORDDET THEN 
    DISPLAY t-ORDDET.Order_Libelle 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW F_REF F_PIN child-BRW Btn_PrntConf Btn_trn RECT-151 RECT-152 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE a-ordplace THEN 
    DISPLAY a-ordplace.CurCode a-ordplace.ORDPLACE_NO a-ordplace.FundCode 
          a-ordplace.PIN a-ordplace.ORDPLACE_Status 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE a-ordplace.CurCode a-ordplace.ORDPLACE_NO a-ordplace.FundCode 
         a-ordplace.PIN a-ordplace.ORDPLACE_Status B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
         RECT-1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  IF AVAILABLE t-ORDDET THEN 
    DISPLAY t-ORDDET.FundCode t-ORDDET.Fiscal_Year t-ORDDET.ORDPLACE_NO 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE t-ORDDET.FundCode t-ORDDET.Fiscal_Year t-ORDDET.ORDPLACE_NO B_OK_CHILD 
         B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FIELD_visible MAIN-WIN 
PROCEDURE FIELD_visible :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
IF NOT AVAILABLE a-ordplace THEN DO:
    HIDE {&LIST-4}.
    HIDE {&LIST-5}.
    RETURN "".
END.
IF a-ordplace.ORDPLACE_Status <> "W" THEN ASSIGN Btn_PrntConf:LABEL = "Print Confirmation".
                                     ELSE ASSIGN Btn_PrntConf:LABEL = "Print Placement / F/I".
    CASE a-ordplace.ORDPLACE_Status:
        WHEN "P" THEN DO:
            ASSIGN a-ordplace.Received_VDATE:VISIBLE    = YES
                   a-ordplace.Received_Part:VISIBLE     = YES
                   a-ordplace.Received_Amounts:VISIBLE  = YES
                   a-ordplace.SBIDPValue:VISIBLE        = YES
                   a-ordplace.SASKPValue :VISIBLE       = YES
                   a-ordplace.Placed_Part:VISIBLE       = NO
                   a-ordplace.Placed_Amounts:VISIBLE    = NO
                   a-ordplace.Received_Amounts:LABEL    = "Amount In " + CURRENCY.Cur_Short.
            DISPLAY {&LIST-4}.
        END.            
        OTHERWISE DO:
            ASSIGN a-ordplace.Received_VDATE:VISIBLE    = NO
                   a-ordplace.Received_Part:VISIBLE     = NO
                   a-ordplace.Received_Amounts:VISIBLE  = NO
                   a-ordplace.SBIDPValue:VISIBLE        = NO
                   a-ordplace.SASKPValue :VISIBLE       = NO
                   a-ordplace.Placed_Part:VISIBLE       = YES
                   a-ordplace.Placed_Amounts:VISIBLE    = YES
                   a-ordplace.Placed_Amounts:LABEL      = "Amount In "    + CURRENCY.Cur_Short.
            DISPLAY {&LIST-5}.
        END.
    END CASE.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i  /*insur\funds\OQ-fndmr.i*/

  {incl\TM-IPOQr.i}
&UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRE_PRINTDET MAIN-WIN 
PROCEDURE PRE_PRINTDET :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH t-ordtrn:
    DELETE t-ordtrn.
END.

FOR EACH OrdDet WHERE orddet.ORDPLACE_NO  = a-ordplace.ORDPLACE_NO NO-LOCK,
    EACH ORDTRN WHERE ORDTRN.Fiscal_Year  = ORDdet.Fiscal_Year
                  AND ORDTRN.Station_No   = ORDdet.Station_No
                  AND ORDTRN.Order_No     = ORDdet.Order_No 
                  and ORDTRN.ORDER_SEQ    = ORDDET.ORDER_SEQ NO-LOCK:
    CREATE T-ORDTRN.
    BUFFER-COPY ORDTRN TO T-ORDTRN.
END. 

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_BOTH MAIN-WIN 
PROCEDURE PRT_BOTH :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_WORK     AS CHAR     NO-UNDO.
DEF VAR LC_RTYPE    AS CHAR     NO-UNDO.

    ASSIGN LC_WORK    = "Detail,Summary,Both|D,S,B"
           LC_RTYPE   = "B".

    RUN UTIL\INPRADIO.W ("3","Select Printing Report",LC_WORK,
                             "You can select between ....",
                         INPUT-OUTPUT LC_RTYPE, INPUT-OUTPUT ll_WORK).
    IF RETURN-VALUE = "ERROR" OR LL_WORK THEN RETURN "ERROR".
    IF LC_RTYPE = "D" OR LC_RTYPE = "B" THEN DO:
        RUN PRE_PRINTDET.
        RUN insur\funds\prt_orderdet.p(1).
    END.     
    IF LC_RTYPE = "S" OR LC_RTYPE = "B" THEN DO:
        RUN insur\funds\prt_ordeconf.p. 
    END. 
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
FOR EACH a-ordplace:
    DELETE a-ordplace.
END.

ASSIGN LC_LstFd = ""
       LC_LstCy = ""
       l_confirm = false.
ASSIGN LC_REF = (IF F_REF = 0 THEN "*" ELSE STRING(F_REF))
       LC_PIN = (IF F_PIN  = 0 THEN "*" ELSE STRING(F_PIN)).
       
    FOR EACH ORDplace WHERE CAN-DO(LC_REF, STRING(ordplace.ORDPLACE_NO)) and 
                            CAN-DO(LC_PIN, STRING(ordplace.pin))
                        /*ORDPLACE.ORDPLACE_STATUS = "W"*/ NO-LOCK:
        CREATE a-ordplace.
        BUFFER-COPY ORDplace TO a-ordplace.
    END.
                                  

FOR EACH a-ordplace NO-LOCK,
    EACH ORDDET WHERE orddet.ORDPLACE_NO = a-ordplace.ORDPLACE_NO and 
                      OrdDet.FundCode    = a-ordplace.fundcode
                NO-LOCK:
    CREATE T-ORDDET.
    BUFFER-COPY ORDDET TO T-ORDDET.
END.

 {&OPEN-QUERY-MAIN-BRW}  
 {&OPEN-QUERY-CHILD-BRW} 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}

ASSIGN  B_ADD:SENSITIVE        = NO
        B_EDIT:SENSITIVE       = NO
        B_DELETE:SENSITIVE     = NO
        B_Open:SENSITIVE       = NO
        Btn_PrntConf:SENSITIVE = (AVAILABLE t-orddet) /* AND a-ordplace.ORDPLACE_Status = "P")*/
        Btn_trn:SENSITIVE      = (AVAILABLE T-ORDDET)
        Btn_RLBk:sensitive = (gl_develop AND A-ordplace.ORDPLACE_Status = "P").
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VC-CHILD MAIN-WIN 
PROCEDURE VC-CHILD :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

  IF AVAILABLE t-orddet THEN DO:
        find persons where persons.pin = ordhdr.pin no-lock no-error.
        if available persons then ASSIGN DESC_PIN:SCREEN-VALUE  = {incl\fullname.i}
                                         ORD_PIN:SCREEN-VALUE   = STRING(ORDHDR.PIN,">>>>>>>9").
                             ELSE ASSIGN DESC_PIN:SCREEN-VALUE  = ""
                                         ORD_PIN:SCREEN-VALUE   = "".

        if available ordhdr then assign ord_Acc_Key:SCREEN-VALUE = ordhdr.acc_key.

        ASSIGN LC_ORDER:SCREEN-VALUE  = ORDHDR.Fiscal_Year + "-" +
                                        STRING(ORDHDR.Station_no,"9999") + "-" +
                                        TRIM(STRING(ORDHDR.Order_no,">>>>>>9")) + "-" +
                                        TRIM(STRING(T-ORDDET.Order_SEQ,">>9")).

        FIND B-CODES WHERE B-CODES.Tbl_Name  = "ORDTYPE_STATUS"
                       AND B-CODES.Code      =  ORDHDR.TRNS_TYPE  NO-LOCK NO-ERROR.
        IF AVAILABLE B-CODES THEN
           ASSIGN LC_TYPE:SCREEN-VALUE   = B-CODES.ENG_FULL.
  END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

