&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER HDR_CODES FOR CODES.
DEFINE BUFFER org_CURRENCY FOR CURRENCY.
DEFINE BUFFER STAT_CODES FOR CODES.
DEFINE BUFFER TRN-CUR FOR CURRENCY.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\gl\ACSOA.w
Description: 3rd-Party Statement of A/c
 Parameters: Input BUFFER ACCOUNTS
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\getprog.i}
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER PI_PIN  AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_ACC  AS CHAR NO-UNDO.
&ELSE
DEF VAR PI_PIN  AS INT  NO-UNDO.
DEF VAR PC_ACC  AS CHAR NO-UNDO.
FIND first polcom WHERE polcom.rec_type = "1" AND polcom.product = "vup" AND POLCOM.POLICY_NO = 528844 NO-LOCK NO-ERROR.
IF AVAILABLE polcom THEN ASSIGN PI_PIN  = polcom.PIN
                                PC_ACC  = TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)).
                                
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LC_STATUS       AS CHAR NO-UNDO.
DEF VAR LC_STATHDR      AS CHAR NO-UNDO.
DEF VAR cFundCode AS CHAR NO-UNDO.
DEF VAR cAccount AS CHAR NO-UNDO.
DEF VAR iPIN AS INT NO-UNDO.


DEF VAR LC_Work      AS CHAR    NO-UNDO.
DEF VAR LI_Work      AS INT     NO-UNDO.
DEF VAR LL_Work      AS LOG     NO-UNDO.
DEF VAR MAIN-REC     AS RECID   NO-UNDO.
DEF VAR i            AS INT     NO-UNDO.
DEF VAR LD_FCUNIT    AS DEC     NO-UNDO.
DEF VAR LD_FCVALUE   AS DEC     NO-UNDO.
DEF VAR LD_balUNIT   AS DEC     NO-UNDO.
DEF VAR LD_balVALUE  AS DEC     NO-UNDO.
def var ld_br_val    as dec     no-undo.
DEF VAR LD_WORK      AS DEC     NO-UNDO.
DEF VAR LL_Posted    AS LOG     NO-UNDO.
DEF VAR LL_All       AS LOG     NO-UNDO.
DEF VAR LI_NbrDec    AS INT     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ORDDET CURRENCY CODES FUNDS ORG_CURRENCY ~
ORDHDR Hdr_Codes STAT_CODES ULPTRANS ORDTRN TRN-CUR

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW ~
IF (ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") ~
ORDDET.FundCode ORDDET.OrdDet_Unit CURRENCY.Cur_Short ORDDET.OrdDet_Amount ~
ORDDET.MinTrnDate CODES.Eng_Full ORDDET.OrdDet_Perc ORG_CURRENCY.Cur_Short ~
ORDDET.OrdOrg_Amount ORDDET.OrdORG_Unit ORDDET.ORDPLACE_NO 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH ORDDET ~
      WHERE ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year AND ~
ORDDET.Station_No  = ORDHDR.Station_No  AND  ~
ORDDET.Order_No    = ORDHDR.Order_No ~
 NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDDET.Acc_CurCodE ~
 NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name  = "OrdDet_Status"  ~
AND  CODES.Code =  ORDDET.OrdDet_Status NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = ORDDET.FundCode ~
      AND (FUNDS.FundType <> "3" OR TG_CA) NO-LOCK, ~
      EACH ORG_CURRENCY WHERE ORG_CURRENCY.Cur_Code = ORDDET.Org_CurCode NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH ORDDET ~
      WHERE ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year AND ~
ORDDET.Station_No  = ORDHDR.Station_No  AND  ~
ORDDET.Order_No    = ORDHDR.Order_No ~
 NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDDET.Acc_CurCodE ~
 NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name  = "OrdDet_Status"  ~
AND  CODES.Code =  ORDDET.OrdDet_Status NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = ORDDET.FundCode ~
      AND (FUNDS.FundType <> "3" OR TG_CA) NO-LOCK, ~
      EACH ORG_CURRENCY WHERE ORG_CURRENCY.Cur_Code = ORDDET.Org_CurCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW ORDDET CURRENCY CODES FUNDS ~
ORG_CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW ORDDET
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-CHILD-BRW CODES
&Scoped-define FOURTH-TABLE-IN-QUERY-CHILD-BRW FUNDS
&Scoped-define FIFTH-TABLE-IN-QUERY-CHILD-BRW ORG_CURRENCY


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
ORDHDR.Fiscal_Year + "-" + string(ORDHDR.station_no,"9999") + "-" + TRIM(string(ORDHDR.order_no,">>>>>>9")) ~
Hdr_Codes.Eng_Full ~
if available ULPTRANS THEN ULPTRANS.Trn_Fiscal + "/" + TRIM(STRING(ULPTRANS.Trn_refer)) ELSE "" ~
ORDHDR.Order_Date STAT_CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ORDHDR ~
      WHERE can-do(LC_STATHDR,ORDHDR.ORDHDR_STATUS) AND  ~
ORDHDR.Acc_Key BEGINS LC_ACC AND ~
ORDHDR.PIN = LI_PIN NO-LOCK, ~
      EACH Hdr_Codes WHERE Hdr_Codes.Tbl_Name = "ORDTYPE_STATUS"  ~
  AND Hdr_Codes.Code = ORDHDR.Trns_Type OUTER-JOIN NO-LOCK, ~
      EACH STAT_CODES WHERE STAT_CODES.Tbl_Name = "ORDER_STATUS" ~
  AND STAT_CODES.Code = ORDHDR.OrdHdr_Status OUTER-JOIN NO-LOCK, ~
      FIRST ORDDET WHERE ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year ~
  AND ORDDET.Station_No = ORDHDR.Station_No ~
  AND ORDDET.Order_No = ORDHDR.Order_No ~
      AND ORDDET.OrdDet_Status = LC_STATUS NO-LOCK, ~
      EACH ULPTRANS WHERE ULPTRANS.TRN_HDR CONTAINS "#O" + ORDHDR.Fiscal_Year + "-" + ORDHDR.Station_No + "-" + STRING(ORDHDR.Order_No) OUTER-JOIN NO-LOCK ~
    BY ORDHDR.Fiscal_Year ~
       BY ORDHDR.Station_No ~
        BY ORDHDR.Order_No
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ORDHDR ~
      WHERE can-do(LC_STATHDR,ORDHDR.ORDHDR_STATUS) AND  ~
ORDHDR.Acc_Key BEGINS LC_ACC AND ~
ORDHDR.PIN = LI_PIN NO-LOCK, ~
      EACH Hdr_Codes WHERE Hdr_Codes.Tbl_Name = "ORDTYPE_STATUS"  ~
  AND Hdr_Codes.Code = ORDHDR.Trns_Type OUTER-JOIN NO-LOCK, ~
      EACH STAT_CODES WHERE STAT_CODES.Tbl_Name = "ORDER_STATUS" ~
  AND STAT_CODES.Code = ORDHDR.OrdHdr_Status OUTER-JOIN NO-LOCK, ~
      FIRST ORDDET WHERE ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year ~
  AND ORDDET.Station_No = ORDHDR.Station_No ~
  AND ORDDET.Order_No = ORDHDR.Order_No ~
      AND ORDDET.OrdDet_Status = LC_STATUS NO-LOCK, ~
      EACH ULPTRANS WHERE ULPTRANS.TRN_HDR CONTAINS "#O" + ORDHDR.Fiscal_Year + "-" + ORDHDR.Station_No + "-" + STRING(ORDHDR.Order_No) OUTER-JOIN NO-LOCK ~
    BY ORDHDR.Fiscal_Year ~
       BY ORDHDR.Station_No ~
        BY ORDHDR.Order_No.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ORDHDR Hdr_Codes STAT_CODES ORDDET ~
ULPTRANS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ORDHDR
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW Hdr_Codes
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW STAT_CODES
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW ORDDET
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW ULPTRANS


/* Definitions for BROWSE TRN-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-TRN-BRW ~
ORDTRN.ORDTRN_Fiscal + "-" + STRING(ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(ORDTRN.OrdTRN_no,">>>>>>9")) + "-" +  TRIM(STRING(ORDTRN.OrdTRN_SEQ,">>9")) ~
ORDTRN.FundCode ORDTRN.Acc_Key ORDTRN.OrdTrn_Unit TRN-CUR.Cur_Short ~
ORDTRN.OrdTrn_Value ORDTRN.Value_Date ORDTRN.OrdTrn_Fees ~
ORDTRN.OrdTrn_ComRate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TRN-BRW 
&Scoped-define QUERY-STRING-TRN-BRW FOR EACH ORDTRN ~
      WHERE ORDTRN.Fiscal_year = orddet.Fiscal_year ~
and ORDTRN.Station_no = orddet.Station_no ~
and ORDTRN.Order_No = orddet.Order_no ~
and ORDTRN.Order_SEQ = orddet.Order_SEQ NO-LOCK, ~
      EACH TRN-CUR WHERE TRN-CUR.Cur_Code = ORDTRN.Acc_CurCode NO-LOCK ~
    BY ORDTRN.OrdTrn_Fiscal ~
       BY ORDTRN.OrdTrn_Station ~
        BY ORDTRN.OrdTrn_No ~
         BY ORDTRN.OrdTrn_Seq
&Scoped-define OPEN-QUERY-TRN-BRW OPEN QUERY TRN-BRW FOR EACH ORDTRN ~
      WHERE ORDTRN.Fiscal_year = orddet.Fiscal_year ~
and ORDTRN.Station_no = orddet.Station_no ~
and ORDTRN.Order_No = orddet.Order_no ~
and ORDTRN.Order_SEQ = orddet.Order_SEQ NO-LOCK, ~
      EACH TRN-CUR WHERE TRN-CUR.Cur_Code = ORDTRN.Acc_CurCode NO-LOCK ~
    BY ORDTRN.OrdTrn_Fiscal ~
       BY ORDTRN.OrdTrn_Station ~
        BY ORDTRN.OrdTrn_No ~
         BY ORDTRN.OrdTrn_Seq.
&Scoped-define TABLES-IN-QUERY-TRN-BRW ORDTRN TRN-CUR
&Scoped-define FIRST-TABLE-IN-QUERY-TRN-BRW ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-TRN-BRW TRN-CUR


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-CHILD-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-TRN-BRW}
&Scoped-define SELF-NAME Main-Dlg
&Scoped-define OPEN-QUERY-Main-Dlg /* -----------------------------------------------------------   Purpose: -------------------------------------------------------------*/ def var ld_rate   as dec no-undo. DO WITH FRAME Main-Dlg:    {&OPEN-QUERY-MAIN-BRW}    /*    IF MAIN-REC = ? THEN DO:       GET FIRST MAIN-BRW NO-LOCK.       IF AVAILABLE ORDTRN THEN          MAIN-REC = RECID(ORDTRN).    END.    REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.    LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().    MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, ~
       "CONDITIONAL").    */    APPLY "VALUE-CHANGED" TO MAIN-BRW.    APPLY "ENTRY" TO MAIN-BRW. END. END PROCEDURE.

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Reports Btn_OK MAIN-BRW RD_Status B_GO-2 ~
CB_QUERY TG_CA CHILD-BRW TRN-BRW RECT-151 
&Scoped-Define DISPLAYED-FIELDS ORDDET.Order_Libelle 
&Scoped-define DISPLAYED-TABLES ORDDET
&Scoped-define FIRST-DISPLAYED-TABLE ORDDET
&Scoped-Define DISPLAYED-OBJECTS RD_Status CB_QUERY TG_CA Li_PIN LC_PINname ~
LC_acc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD RbalUnit Main-Dlg 
FUNCTION RbalUnit RETURNS DECIMAL
  ( pd_unit as dec )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD RbalValue Main-Dlg 
FUNCTION RbalValue RETURNS DECIMAL
  ( pd_value as dec )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Statement"
     BGCOLOR 8 .

DEFINE BUTTON B_GO-2 
     IMAGE-UP FILE "icons/ok1_u.bmp":U
     IMAGE-DOWN FILE "icons/ok2_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h.bmp":U
     LABEL "Go":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_QUERY AS CHARACTER FORMAT "X(256)":U INITIAL "Select..." 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Select...","A\C Statement..." 
     DROP-DOWN-LIST
     SIZE 28 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_acc AS CHARACTER FORMAT " X(256)":U 
     LABEL "A/c" 
      VIEW-AS TEXT 
     SIZE 30 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINname AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 75.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "Pin" 
      VIEW-AS TEXT 
     SIZE 15 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RD_Status AS CHARACTER INITIAL "W" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Waiting", "W",
"Waiting F/X", "U",
"Placed w/Fund Manager", "L",
"Processed", "P",
"Cancelled", "C"
     SIZE 31.2 BY 4.71
     FGCOLOR 1 FONT 22 NO-UNDO.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.4 BY 1.86.

DEFINE RECTANGLE RECT-165
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.4 BY 5.24.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 12.8 BY 1.67.

DEFINE VARIABLE TG_CA AS LOGICAL INITIAL no 
     LABEL "Show Current Accounts" 
     VIEW-AS TOGGLE-BOX
     SIZE 30.4 BY .81 TOOLTIP "Show Current Accounts"
     FGCOLOR 12  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      ORDDET, 
      CURRENCY, 
      CODES, 
      FUNDS, 
      ORG_CURRENCY SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ORDHDR, 
      Hdr_Codes, 
      STAT_CODES, 
      ORDDET, 
      ULPTRANS SCROLLING.

DEFINE QUERY TRN-BRW FOR 
      ORDTRN, 
      TRN-CUR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW Main-Dlg _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      IF (ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") COLUMN-LABEL " T y p e" FORMAT "X(10)":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 8
      ORDDET.FundCode COLUMN-LABEL "F/I C o d e" FORMAT "X(10)":U
            WIDTH 12.4
      ORDDET.OrdDet_Unit COLUMN-LABEL " Nbr  of  U n i t s" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 16.2 COLUMN-FGCOLOR 4 COLUMN-FONT 8
      CURRENCY.Cur_Short COLUMN-LABEL "C / Y" FORMAT "X(6)":U COLUMN-FGCOLOR 1 COLUMN-FONT 8
      ORDDET.OrdDet_Amount COLUMN-LABEL " A m o u n t  in C/Y" FORMAT ">>>,>>>,>>>,>>9.99<":U
            WIDTH 18 COLUMN-FONT 8
      ORDDET.MinTrnDate COLUMN-LABEL "Min. X/Date" FORMAT "99/99/9999":U
            WIDTH 12.2 COLUMN-FONT 8
      CODES.Eng_Full COLUMN-LABEL " S t a t u s" FORMAT "X(14)":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      ORDDET.OrdDet_Perc COLUMN-LABEL " P c t" FORMAT ">>>>9.99%":U
            WIDTH 8.6 COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORG_CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORDDET.OrdOrg_Amount FORMAT ">>>,>>>,>>>,>>9.99<":U WIDTH 16
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORDDET.OrdORG_Unit COLUMN-LABEL "Original Units" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 16 COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORDDET.ORDPLACE_NO COLUMN-LABEL "Placement Ref." FORMAT ">>>>>>>>>9":U
            COLUMN-FONT 1 LABEL-FONT 1
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 147 BY 7.43
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ORDHDR.Fiscal_Year + "-" + string(ORDHDR.station_no,"9999") + "-" + TRIM(string(ORDHDR.order_no,">>>>>>9")) COLUMN-LABEL " Reference" FORMAT "x(19)":U
      Hdr_Codes.Eng_Full COLUMN-LABEL "Trans.Type" FORMAT "X(20)":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      if available ULPTRANS THEN ULPTRANS.Trn_Fiscal + "/" + TRIM(STRING(ULPTRANS.Trn_refer)) ELSE "" COLUMN-LABEL "Transaction" FORMAT "X(20)":U
      ORDHDR.Order_Date COLUMN-LABEL "_Order Date_" FORMAT "99/99/9999":U
      STAT_CODES.Eng_Full COLUMN-LABEL "Status" FORMAT "X(19)":U
            WIDTH 19.2 COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 100 BY 7.52
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TRN-BRW Main-Dlg _STRUCTURED
  QUERY TRN-BRW NO-LOCK DISPLAY
      ORDTRN.ORDTRN_Fiscal + "-" + STRING(ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(ORDTRN.OrdTRN_no,">>>>>>9")) + "-" + 
TRIM(STRING(ORDTRN.OrdTRN_SEQ,">>9")) COLUMN-LABEL " Transaction" FORMAT "X(22)":U
            WIDTH 21.6 LABEL-FGCOLOR 1 LABEL-BGCOLOR 8
      ORDTRN.FundCode COLUMN-LABEL " F/I  C o d e" FORMAT "X(14)":U
            WIDTH 13
      ORDTRN.Acc_Key COLUMN-LABEL " Account no." FORMAT "X(22)":U
            WIDTH 18
      ORDTRN.OrdTrn_Unit COLUMN-LABEL " Transaction #Units" FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 24.6 COLUMN-FONT 8
      TRN-CUR.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(4)":U WIDTH 7
      ORDTRN.OrdTrn_Value COLUMN-LABEL " Transaction Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FONT 8
      ORDTRN.Value_Date COLUMN-LABEL " Value  Date" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORDTRN.OrdTrn_Fees COLUMN-LABEL " Transaction Fees" FORMAT "->>>,>>>,>>>,>>9.99<<<<<<<<":U
            WIDTH 19.6 COLUMN-FGCOLOR 12 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      ORDTRN.OrdTrn_ComRate COLUMN-LABEL "Commission  Rate" FORMAT ">>9.99":U
            WIDTH 19
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 146 BY 5
         FGCOLOR 4 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Reports AT ROW 1.43 COL 135.6 HELP
          "Print Balances"
     Btn_OK AT ROW 1.43 COL 141.6 HELP
          "Close Window"
     MAIN-BRW AT ROW 3.14 COL 48 HELP
          "Select Order"
     RD_Status AT ROW 3.38 COL 13 NO-LABEL
     B_GO-2 AT ROW 9.57 COL 40.2 HELP
          "Set Display Order"
     CB_QUERY AT ROW 9.67 COL 9.2 COLON-ALIGNED NO-LABEL
     ORDDET.Order_Libelle AT ROW 11.05 COL 45.4 COLON-ALIGNED DEBLANK 
          LABEL "Description"
          VIEW-AS FILL-IN NATIVE 
          SIZE 101 BY 1
          BGCOLOR 15 FGCOLOR 12 
     TG_CA AT ROW 11.24 COL 2
     CHILD-BRW AT ROW 12.33 COL 2 HELP
          "Order Details"
     TRN-BRW AT ROW 19.86 COL 2.6 HELP
          "Order Detail Transactions"
     Li_PIN AT ROW 1.19 COL 9.4 COLON-ALIGNED
     LC_PINname AT ROW 1.19 COL 25 COLON-ALIGNED NO-LABEL
     LC_acc AT ROW 1.95 COL 9.4 COLON-ALIGNED
     RECT-165 AT ROW 3.14 COL 11
     RECT-4 AT ROW 1.24 COL 135
     RECT-151 AT ROW 9.19 COL 10
     " Query" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 8.86 COL 12
          FONT 4
     SPACE(130.19) SKIP(15.46)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Funds Statement of Account":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: HDR_CODES B "?" ? ims CODES
      TABLE: org_CURRENCY B "?" ? ims CURRENCY
      TABLE: STAT_CODES B "?" ? ims CODES
      TABLE: TRN-CUR B "?" ? ims CURRENCY
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_OK Main-Dlg */
/* BROWSE-TAB CHILD-BRW TG_CA Main-Dlg */
/* BROWSE-TAB TRN-BRW CHILD-BRW Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

ASSIGN 
       CHILD-BRW:NUM-LOCKED-COLUMNS IN FRAME Main-Dlg     = 7
       CHILD-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* SETTINGS FOR FILL-IN LC_acc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PINname IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Li_PIN IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* SETTINGS FOR FILL-IN ORDDET.Order_Libelle IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-165 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       TRN-BRW:NUM-LOCKED-COLUMNS IN FRAME Main-Dlg     = 7
       TRN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.ORDDET,ims.CURRENCY WHERE ims.ORDDET ... ...,ims.CODES WHERE ims.ORDDET ... ...,ims.FUNDS WHERE ims.ORDDET ...,ORG_CURRENCY WHERE ims.ORDDET ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,,"
     _Where[1]         = "ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year AND
ORDDET.Station_No  = ORDHDR.Station_No  AND 
ORDDET.Order_No    = ORDHDR.Order_No
"
     _JoinCode[2]      = "CURRENCY.Cur_Code = ORDDET.Acc_CurCodE
"
     _JoinCode[3]      = "ims.CODES.Tbl_Name  = ""OrdDet_Status"" 
AND  ims.CODES.Code =  ORDDET.OrdDet_Status"
     _JoinCode[4]      = "ims.FUNDS.FundCode = ORDDET.FundCode"
     _Where[4]         = "(FUNDS.FundType <> ""3"" OR TG_CA)"
     _JoinCode[5]      = "ORG_CURRENCY.Cur_Code = ORDDET.Org_CurCode"
     _FldNameList[1]   > "_<CALC>"
"IF (ORDDET.OrdDet_Type =  ""S"") THEN (""Sale"") ELSE (""Purchase"")" " T y p e" "X(10)" ? ? ? ? 8 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.ORDDET.FundCode
"ORDDET.FundCode" "F/I C o d e" ? "character" ? ? ? ? ? ? no ? no no "12.4" yes no no "U" "" ""
     _FldNameList[3]   > ims.ORDDET.OrdDet_Unit
"ORDDET.OrdDet_Unit" " Nbr  of  U n i t s" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 4 8 ? ? ? no ? no no "16.2" yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C / Y" "X(6)" "character" ? 1 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.ORDDET.OrdDet_Amount
"ORDDET.OrdDet_Amount" " A m o u n t  in C/Y" ? "decimal" ? ? 8 ? ? ? no ? no no "18" yes no no "U" "" ""
     _FldNameList[6]   > ims.ORDDET.MinTrnDate
"ORDDET.MinTrnDate" "Min. X/Date" ? "date" ? ? 8 ? ? ? no ? no no "12.2" yes no no "U" "" ""
     _FldNameList[7]   > ims.CODES.Eng_Full
"CODES.Eng_Full" " S t a t u s" "X(14)" "character" ? 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.ORDDET.OrdDet_Perc
"ORDDET.OrdDet_Perc" " P c t" ">>>>9.99%" "decimal" ? 9 8 9 15 ? no ? no no "8.6" yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.ORG_CURRENCY.Cur_Short
"ORG_CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? 9 8 9 15 ? no "Org. C/Y" no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.ORDDET.OrdOrg_Amount
"ORDDET.OrdOrg_Amount" ? ? "decimal" ? 9 8 9 15 ? no ? no no "16" yes no no "U" "" ""
     _FldNameList[11]   > ims.ORDDET.OrdORG_Unit
"ORDDET.OrdORG_Unit" "Original Units" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 9 8 9 15 ? no "Original Units" no no "16" yes no no "U" "" ""
     _FldNameList[12]   > ims.ORDDET.ORDPLACE_NO
"ORDDET.ORDPLACE_NO" "Placement Ref." ? "integer" ? ? 1 ? ? 1 no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ORDHDR,Hdr_Codes WHERE ims.ORDHDR ...,STAT_CODES WHERE ims.ORDHDR ...,ims.ORDDET WHERE ims.ORDHDR ...,ims.ULPTRANS WHERE ims.ORDHDR ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER, OUTER, FIRST, OUTER"
     _OrdList          = "ims.ORDHDR.Fiscal_Year|yes,ims.ORDHDR.Station_No|yes,ims.ORDHDR.Order_No|yes"
     _Where[1]         = "can-do(LC_STATHDR,ORDHDR.ORDHDR_STATUS) AND 
ORDHDR.Acc_Key BEGINS LC_ACC AND
ORDHDR.PIN = LI_PIN"
     _JoinCode[2]      = "Hdr_Codes.Tbl_Name = ""ORDTYPE_STATUS"" 
  AND Hdr_Codes.Code = ORDHDR.Trns_Type"
     _JoinCode[3]      = "STAT_CODES.Tbl_Name = ""ORDER_STATUS""
  AND STAT_CODES.Code = ORDHDR.OrdHdr_Status"
     _JoinCode[4]      = "ims.ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year
  AND ims.ORDDET.Station_No = ORDHDR.Station_No
  AND ims.ORDDET.Order_No = ORDHDR.Order_No"
     _Where[4]         = "ORDDET.OrdDet_Status = LC_STATUS"
     _JoinCode[5]      = "ULPTRANS.TRN_HDR CONTAINS ""#O"" + ORDHDR.Fiscal_Year + ""-"" + ORDHDR.Station_No + ""-"" + STRING(ORDHDR.Order_No)"
     _FldNameList[1]   > "_<CALC>"
"ORDHDR.Fiscal_Year + ""-"" + string(ORDHDR.station_no,""9999"") + ""-"" + TRIM(string(ORDHDR.order_no,"">>>>>>9""))" " Reference" "x(19)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.Hdr_Codes.Eng_Full
"Hdr_Codes.Eng_Full" "Trans.Type" "X(20)" "character" ? 9 ? 9 15 ? no "Trans.Type" no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"if available ULPTRANS THEN ULPTRANS.Trn_Fiscal + ""/"" + TRIM(STRING(ULPTRANS.Trn_refer)) ELSE """"" "Transaction" "X(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.ORDHDR.Order_Date
"ORDHDR.Order_Date" "_Order Date_" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.STAT_CODES.Eng_Full
"STAT_CODES.Eng_Full" "Status" "X(19)" "character" ? 12 ? 15 12 ? no "Status" no no "19.2" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _START_FREEFORM
/* -----------------------------------------------------------
  Purpose:
-------------------------------------------------------------*/
def var ld_rate   as dec no-undo.
DO WITH FRAME Main-Dlg:
   {&OPEN-QUERY-MAIN-BRW}
   /*
   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE ORDTRN THEN
         MAIN-REC = RECID(ORDTRN).
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   */
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.
END PROCEDURE.
     _END_FREEFORM
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TRN-BRW
/* Query rebuild information for BROWSE TRN-BRW
     _TblList          = "ims.ORDTRN,ims.TRN-CUR WHERE ims.ORDTRN ..."
     _Options          = "NO-LOCK"
     _OrdList          = "ims.ORDTRN.OrdTrn_Fiscal|yes,ims.ORDTRN.OrdTrn_Station|yes,ims.ORDTRN.OrdTrn_No|yes,ims.ORDTRN.OrdTrn_Seq|yes"
     _Where[1]         = "ORDTRN.Fiscal_year = orddet.Fiscal_year
and ORDTRN.Station_no = orddet.Station_no
and ORDTRN.Order_No = orddet.Order_no
and ORDTRN.Order_SEQ = orddet.Order_SEQ"
     _JoinCode[2]      = "TRN-CUR.Cur_Code = ORDTRN.Acc_CurCode"
     _FldNameList[1]   > "_<CALC>"
"ORDTRN.ORDTRN_Fiscal + ""-"" + STRING(ORDTRN.ORDTRN_Station,""9999"") + ""-"" +  TRIM(STRING(ORDTRN.OrdTRN_no,"">>>>>>9"")) + ""-"" + 
TRIM(STRING(ORDTRN.OrdTRN_SEQ,"">>9""))" " Transaction" "X(22)" ? ? ? ? 8 1 ? no ? no no "21.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.ORDTRN.FundCode
"ORDTRN.FundCode" " F/I  C o d e" "X(14)" "character" ? ? ? ? ? ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[3]   > ims.ORDTRN.Acc_Key
"ORDTRN.Acc_Key" " Account no." "X(22)" "character" ? ? ? ? ? ? no ? no no "18" yes no no "U" "" ""
     _FldNameList[4]   > ims.ORDTRN.OrdTrn_Unit
"ORDTRN.OrdTrn_Unit" " Transaction #Units" "->>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? ? 8 ? ? ? no ? no no "24.6" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.TRN-CUR.Cur_Short
"TRN-CUR.Cur_Short" "C/Y" ? "character" ? ? ? ? ? ? no ? no no "7" yes no no "U" "" ""
     _FldNameList[6]   > ims.ORDTRN.OrdTrn_Value
"ORDTRN.OrdTrn_Value" " Transaction Amount" ? "decimal" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.ORDTRN.Value_Date
"ORDTRN.Value_Date" " Value  Date" ? "date" ? 9 8 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.ORDTRN.OrdTrn_Fees
"ORDTRN.OrdTrn_Fees" " Transaction Fees" ? "decimal" ? 12 8 12 15 ? no ? no no "19.6" yes no no "U" "" ""
     _FldNameList[9]   > ims.ORDTRN.OrdTrn_ComRate
"ORDTRN.OrdTrn_ComRate" "Commission  Rate" ">>9.99" "decimal" ? ? ? ? ? ? no ? no no "19" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE TRN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Funds Statement of Account */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Reports Main-Dlg
ON CHOOSE OF Btn_Reports IN FRAME Main-Dlg /* Print */
DO:
  RUN GENERATE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GO-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GO-2 Main-Dlg
ON CHOOSE OF B_GO-2 IN FRAME Main-Dlg /* Go */
DO:
   RUN call-query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_QUERY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_QUERY Main-Dlg
ON VALUE-CHANGED OF CB_QUERY IN FRAME Main-Dlg
DO:
    ASSIGN CB_query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW Main-Dlg
ON ENTRY OF CHILD-BRW IN FRAME Main-Dlg
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW Main-Dlg
ON VALUE-CHANGED OF CHILD-BRW IN FRAME Main-Dlg
DO:
   RUN CHECK_TRN.
   IF AVAILABLE ORDDET THEN DO:
      ASSIGN cFundCode = ORDDET.FundCode
             cAccount = ORDHDR.Acc_Key 
             iPIN = ORDHDR.PIN.
   END.
   ELSE DO:
      ASSIGN cFundCode = ""
             cAccount = ""
             iPIN = 0.
   END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ENTRY OF MAIN-BRW IN FRAME Main-Dlg
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   {&OPEN-QUERY-CHILD-BRW}
   APPLY "VALUE-CHANGED" TO CHILD-BRW.
   RUN CHECK_TRN. 
   IF NOT AVAILABLE ORDHDR THEN DO:
      hide {&list-1}.
   END.
   IF AVAILABLE ORDDET THEN ASSIGN ORDDET.Order_Libelle:SCREEN-VALUE IN FRAME MAIN-DLG =  ORDDET.Order_Libelle.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RD_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD_Status Main-Dlg
ON VALUE-CHANGED OF RD_Status IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}
          LC_STATUS = {&SELF-NAME}.
   ASSIGN LC_STATHDR = "W".
   IF LC_STATUS = "C"  THEN  ASSIGN LC_STATHDR = "C".
   IF LC_STATUS = "P"  THEN  ASSIGN LC_STATHDR = "W,P".
   {&OPEN-QUERY-MAIN-BRW}
   APPLY "ENTRY" TO MAIN-BRW.
/*    APPLY "VALUE-CHANGED" TO MAIN-BRW.  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG_CA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG_CA Main-Dlg
ON VALUE-CHANGED OF TG_CA IN FRAME Main-Dlg /* Show Current Accounts */
DO:
  ASSIGN TG_CA.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TRN-BRW
&Scoped-define SELF-NAME TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW Main-Dlg
ON ENTRY OF TRN-BRW IN FRAME Main-Dlg
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW Main-Dlg
ON VALUE-CHANGED OF TRN-BRW IN FRAME Main-Dlg
DO:
    IF AVAILABLE ORDTRN THEN DO:
       ASSIGN cFundCode = ORDTRN.FundCode
              cAccount = ORDTRN.Acc_Key 
              iPIN = ORDTRN.PIN.
    END.
    ELSE DO:
       ASSIGN cFundCode = ""
              cAccount = ""
              iPIN = 0.
    END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
       ASSIGN  Li_Pin     = Pi_Pin
               Lc_Acc     = Pc_Acc.
       IF Li_Pin <> 0 then do:
           FIND PERSONS WHERE PERSONS.PIN = Li_Pin NO-LOCK NO-ERROR.
           IF AVAILABLE PERSONS THEN LC_PINNAME = {INCL\FULLNAME.I}.
       end.

   DO WITH FRAME Main-Dlg:
      RUN enable_UI.
      APPLY "VALUE-CHANGED" TO RD_Status.
   END.

   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE call-query Main-Dlg 
PROCEDURE call-query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF CB_QUERY = "A\C Statement..." OR CB_QUERY = "F\I Statement..." THEN DO:
    RUN FundStatement.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHECK_TRN Main-Dlg 
PROCEDURE CHECK_TRN :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
   if available orddet AND ORDDET.OrdDet_Status = "P" then do:
      {&OPEN-QUERY-TRN-BRW}
      VIEW TRN-BRW.
   end.
   ELSE HIDE TRN-BRW.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseQuery Main-Dlg 
PROCEDURE CloseQuery :
/* -----------------------------------------------------------
  Purpose:     

-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
/*    OPEN QUERY MAIN-BRW                                    */
/*         FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN = ? NO-LOCK. */
/*    APPLY "VALUE-CHANGED" TO MAIN-BRW.                     */
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY RD_Status CB_QUERY TG_CA Li_PIN LC_PINname LC_acc 
      WITH FRAME Main-Dlg.
  IF AVAILABLE ORDDET THEN 
    DISPLAY ORDDET.Order_Libelle 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Reports Btn_OK MAIN-BRW RD_Status B_GO-2 CB_QUERY TG_CA CHILD-BRW 
         TRN-BRW RECT-151 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FundStatement Main-Dlg 
PROCEDURE FundStatement :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
def var ld_sdate as date no-undo.
DO WITH FRAME MAIN-dlg:
   IF cFundCode = "" THEN RETURN "".
   ld_sdate = DATE(MONTH(TODAY),1, YEAR(TODAY)).
   ASSIGN FRAME Main-Dlg:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (iPIN,cAccount,cFundcode, LD_sDate).
   ASSIGN /*CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW*/
          FRAME MAIN-dlg:VISIBLE = yes.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     prints the selected statement of account
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
&SCOPED-DEFINE REP_NAME     "FUNDSOA"
&SCOPED-DEFINE REP_DESC     "FUNDS Statement of account"
&SCOPED-DEFINE REP_TABLE    ORDTRN
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

DEF VAR LC_D1   as character no-undo.
DEF VAR Lc_D2   as character no-undo.
DEF VAR Lc_Cond as character no-undo.

DO WITH FRAME MAIN-DLG:   
    assign LC_Cond = String(Ld_FromDate,"99/99/9999")
           LC_D1   = Substring(LC_Cond,4,2) + "/" + Substring(LC_Cond,1,2) + "/" + Substring(LC_Cond,7,4)
           LC_Cond = String(Ld_ToDate,"99/99/9999")
           LC_D2   = Substring(LC_Cond,4,2) + "/" + Substring(LC_Cond,1,2) + "/" + Substring(LC_Cond,7,4).
    
    ASSIGN
        LC_RepLib          = getprogram({&REP_LIB}, gl_develop)
        LC_RepName         = {&REP_NAME}
        LC_Title           = {&Rep_Desc}
        LC_OtherParameters = "cFiscal = " + STRING(YEAR(TODAY),"9999")   + chr(10) + 
                             "Date1 = " + STRING(ld_FromDate,"99/99/9999") + CHR(10) + 
                             "Date2 = " + STRING(ld_ToDate,"99/99/9999") + CHR(10) + 
                             "Month = " + STRING(month(ld_fromdate),"99")
        LI_Copies = 0. /* Set to 0 to enable the user to choose */
       
    ASSIGN
        LC_FilterType = "O"     
        LC_Filter = 'ORDTRN.PIN = ' +  trim(STRING(PI_PIN,">>>>>>>9")) + 
                    ' AND ORDTRN.ACC_KEY = "' + PC_ACC + '"' +
                    ' AND ORDTRN.FUNDCODE = "' + PC_FUND + '"' +
                    ' AND ORDTRN.OP_DATE >= ' + LC_D1 +
                    ' AND ORDTRN.OP_DATE <= ' + LC_D2 .
                            
     /* Call the report engine routine: */
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter. 
    END.
       
    RUN util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                        LC_FilterType, LC_Filter, 
                        LC_OtherParameters, LI_Copies).
    
    END.
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION RbalUnit Main-Dlg 
FUNCTION RbalUnit RETURNS DECIMAL
  ( pd_unit as dec ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  MESSAGE ld_balunit  pd_unit.
  assign LD_balUNIT = ld_balunit + pd_unit.
  RETURN LD_balUNIT.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION RbalValue Main-Dlg 
FUNCTION RbalValue RETURNS DECIMAL
  ( pd_value as dec ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  assign LD_balVALUE = ld_balVALUE + pd_VALUE.
  RETURN LD_balVALUE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

