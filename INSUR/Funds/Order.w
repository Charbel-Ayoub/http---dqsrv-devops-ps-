&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN


/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER Hdr_Codes FOR CODES.
DEFINE BUFFER ORG_CURRENCY FOR CURRENCY.
DEFINE BUFFER STAT_CODES FOR CODES.
DEFINE TEMP-TABLE t-prodfund NO-UNDO LIKE PRODFUND.
DEFINE BUFFER TRN-CUR FOR CURRENCY.



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  Order.W
  Description:  Order Header And Detail Maintenance
   Parameters:  Input        <none>
                Output       <none>
       Author:  J.Roukoz
      Created:  27/11/01  -  2:30 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Order Here ***/

&SCOPED-DEFINE MODULE           ORDHDR
&SCOPED-DEFINE SUB-MODULE       ORDDET
&SCOPED-DEFINE MAIN-TABLE       ORDHDR
&SCOPED-DEFINE MAIN-KEY         ORDHDR.Fiscal_Year
&SCOPED-DEFINE MAIN-KEY1        ORDHDR.Station_No
&SCOPED-DEFINE MAIN-KEY2        ORDHDR.Order_No
&SCOPED-DEFINE MAIN-LOG         ORDHDR.Fiscal_Year + "-" + ORDHDR.Station_No + "-" + STRING(ORDHDR.Order_No)
&SCOPED-DEFINE MAIN-WHERE       WHERE ORDHDR.ORDHDR_STATUS = LC_STATHDR ~
                                   AND ORDHDR.ACC_KEY BEGINS LC_PROD ~
                                   use-index ORDHDRSTAT NO-LOCK, ~
                                FIRST ORDDET WHERE ORDDET.Fiscal_Year = ORDHDR.FISCAL_YEAR ~
                                  AND ORDDET.Station_No = ORDHDR.STATION_NO ~
                                  AND ORDDET.Order_No = ORDHDR.ORDER_NO ~
                                  AND ORDDET.OrdDet_Status = LC_STATUS ~
                                  NO-LOCK, ~
                                EACH Hdr_Codes WHERE Hdr_Codes.Tbl_Name = "ORDTYPE_STATUS" AND~
                                     Hdr_Codes.Code = ORDHDR.TRNS_TYPE no-lock, ~
                                EACH stat_Codes WHERE stat_Codes.Tbl_Name = "ORDER_STATUS" AND~
                                     STAT_Codes.Code = ORDHDR.OrdHdr_Status
&SCOPED-DEFINE MAIN-BY-1        /*BY ims.ORDHDR.Fiscal_Year BY ims.ORDHDR.Station_No BY ims.ORDHDR.Order_No*/
&SCOPED-DEFINE MAIN-BY-2       
&SCOPED-DEFINE MAIN-BY-3      
&SCOPED-DEFINE MAIN-ADD-ONE     True
/*&SCOPED-DEFINE BUTTONS-2        */
&SCOPED-DEFINE MKL              ORDHDR.TRNS_TYPE ORDHDR.PIN ORDHDR.ACC_KEY ORDHDR.ACC_CURCODE
&SCOPED-DEFINE M-NXT-P          ORDHDR.PIN
&SCOPED-DEFINE M-DESC           ORDHDR.Fiscal_Year + "-" + ORDHDR.Station_No + "-" + STRING(ORDHDR.Order_No)
&SCOPED-DEFINE M-DEL-MSG        "Order: " + {&MAIN-KEY} SKIP(1) ~
                                "Note: All of its {&CHILD-TABLE} will be Deleted too!" SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no {&MAIN-KEY1}:SENSITIVE = no {&MAIN-KEY2}:SENSITIVE = no


&SCOPED-DEFINE CHILD-TABLE      ORDDET
&SCOPED-DEFINE CHILD-RELKEY     ORDDET.Fiscal_Year
&SCOPED-DEFINE CHILD-RELKEY1    ORDDET.Station_No
&SCOPED-DEFINE CHILD-RELKEY2    ORDDET.Order_No
&SCOPED-DEFINE CHILD-KEY        ORDDET.Order_Seq

&SCOPED-DEFINE CHILD-LOG        ORDDET.Fiscal_Year + "-" + ORDDET.Station_No + "-" + STRING(ORDDET.Order_No) + "-" + STRING(ORDDET.Order_Seq)
&SCOPED-DEFINE CHILD-WHERE-DEL  WHERE ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year  ~
                                  AND ORDDET.Station_No  = ORDHDR.Station_No   ~
                                  AND ORDDET.Order_No    = ORDHDR.Order_No
&SCOPED-DEFINE CHILD-WHERE      WHERE ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year  ~
                                  AND ORDDET.Station_No  = ORDHDR.Station_No   ~
                                  AND ORDDET.Order_No    = ORDHDR.Order_No NO-LOCK,~
                                EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDDET.ACC_CurCode NO-LOCK,~
                                EACH CODES WHERE CODES.Tbl_Name = "ORDDET_STATUS" AND ~
                                                 CODES.Code = ORDDET.OrdDet_Status NO-LOCK,~
                                EACH FUNDS WHERE FUNDS.FundCode = ORDDET.FundCode ~
                                  AND (FUNDS.FundType <> "3" OR TG_CA) NO-LOCK,~
                                EACH ORG_CURRENCY WHERE ORG_CURRENCY.Cur_Code = ORDDET.Org_CurCode
                                                 
&SCOPED-DEFINE CHILD-BY-1        
&SCOPED-DEFINE CHILD-BY-2       
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE CKL              ORDDET.ORDER_LIBELLE
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY} ~
                                {&CHILD-RELKEY1} = {&MAIN-KEY1} ~
                                {&CHILD-RELKEY2} = {&MAIN-KEY2}
&SCOPED-DEFINE C-DEL-MSG        " Order: " + {&MAIN-KEY} + "-" + STRING({&CHILD-RELKEY2}) SKIP(1)~
                                " Detail: " + STRING({&CHILD-KEY}) SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no 
&SCOPED-DEFINE C-NXT-P          ORDDET.OrdDet_Type
&SCOPED-DEFINE CHILD-DISPLAY    ORDDET.MinTrnDate ORDHDR.Fiscal_Year ORDHDR.Station_No ORDHDR.Order_No
&SCOPED-DEFINE CHILD-VALIDATE   Insur\Funds\Order.vld


/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE MANDATORY-LIST   ORDHDR.ORDER_NO
&SCOPED-DEFINE RETURN-LIST      ORDDET.OrdDet_Type,TORD_OpDatFix,tord_trstype

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define & Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1"
       LI_ORD_CHILD          = 0                       /* 2 Indexes for CHILD */
       LC_ORDLST_CHILD       = ",1,2"
       LL_CHILD_ORDER        = True                    /* Primary Index */
       LL_CHILD_ORDER        = False                   /* User-Selected Index */
       .

/* APPLICATION LOCAL VARIABLES:                                               */

{insur\funds\placeorder.i "new"}

DEF VAR LC_TblOrder  AS CHAR NO-UNDO.
DEF VAR LL_CANDOIT   AS LOG  NO-UNDO.
DEF VAR LC_trntyp    AS CHAR NO-UNDO.
DEF VAR LC_STAT      AS CHAR NO-UNDO.
DEF VAR LC_STATHDR   AS CHAR INIT "W" NO-UNDO.
DEF VAR LC_msg       AS CHAR NO-UNDO.
DEF VAR LC_DETSTAT   AS CHAR NO-UNDO.
DEF VAR LI_ORDER     AS INT  NO-UNDO.
DEF VAR LI_ORDER_DET AS INT  NO-UNDO.
DEF VAR LC_STATUS    AS CHAR INIT "W" NO-UNDO.
DEF VAR cFundCode AS CHAR NO-UNDO.
DEF VAR cAccount AS CHAR NO-UNDO.
DEF VAR lc_prod AS CHAR NO-UNDO.
DEF VAR iPIN AS INT NO-UNDO.

DEF BUFFER B_ORDHDR FOR ORDHDR.
DEF BUFFER B_ORDDET FOR ORDDET.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ORDDET CURRENCY CODES FUNDS ORG_CURRENCY ~
ORDHDR Hdr_Codes STAT_CODES t-prodfund ORDTRN TRN-CUR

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
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ORDHDR.Acc_Key ORDHDR.PIN ~
Hdr_Codes.Eng_Full ORDHDR.Order_Date ~
ORDHDR.Fiscal_Year + "-" + string(ORDHDR.station_no,"9999") + "-" + TRIM(string(ORDHDR.order_no,">>>>>>9")) ~
STAT_CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ORDHDR ~
      WHERE ORDHDR.OrdHdr_Status = LC_STATHDR ~
 AND ORDHDR.Acc_Key bEGINS TRIM(LC_PROD) NO-LOCK, ~
      FIRST ORDDET WHERE ORDDET.Fiscal_Year = ORDHDR.FISCAL_YEAR AND ~
ORDDET.Station_No = ORDHDR.STATION_NO AND ~
ORDDET.Order_No = ORDHDR.ORDER_NO AND ~
ORDDET.OrdDet_Status = LC_STATUS ~
 NO-LOCK, ~
      EACH Hdr_Codes WHERE Hdr_Codes.Tbl_Name = "ORDTYPE_STATUS" ~
  AND Hdr_Codes.Code = ORDHDR.Trns_Type NO-LOCK, ~
      EACH STAT_CODES WHERE STAT_CODES.Tbl_Name = "ORDER_STATUS" ~
  AND STAT_CODES.Code = ORDHDR.OrdHdr_Status NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ORDHDR ~
      WHERE ORDHDR.OrdHdr_Status = LC_STATHDR ~
 AND ORDHDR.Acc_Key bEGINS TRIM(LC_PROD) NO-LOCK, ~
      FIRST ORDDET WHERE ORDDET.Fiscal_Year = ORDHDR.FISCAL_YEAR AND ~
ORDDET.Station_No = ORDHDR.STATION_NO AND ~
ORDDET.Order_No = ORDHDR.ORDER_NO AND ~
ORDDET.OrdDet_Status = LC_STATUS ~
 NO-LOCK, ~
      EACH Hdr_Codes WHERE Hdr_Codes.Tbl_Name = "ORDTYPE_STATUS" ~
  AND Hdr_Codes.Code = ORDHDR.Trns_Type NO-LOCK, ~
      EACH STAT_CODES WHERE STAT_CODES.Tbl_Name = "ORDER_STATUS" ~
  AND STAT_CODES.Code = ORDHDR.OrdHdr_Status NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ORDHDR ORDDET Hdr_Codes STAT_CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ORDHDR
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW ORDDET
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW Hdr_Codes
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW STAT_CODES


/* Definitions for BROWSE ORD-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ORD-BRW t-prodfund.FundCode ~
t-prodfund.BidFees t-prodfund.ComFees 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ORD-BRW t-prodfund.ComFees 
&Scoped-define ENABLED-TABLES-IN-QUERY-ORD-BRW t-prodfund
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-ORD-BRW t-prodfund
&Scoped-define QUERY-STRING-ORD-BRW FOR EACH t-prodfund SHARE-LOCK
&Scoped-define OPEN-QUERY-ORD-BRW OPEN QUERY ORD-BRW FOR EACH t-prodfund SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-ORD-BRW t-prodfund
&Scoped-define FIRST-TABLE-IN-QUERY-ORD-BRW t-prodfund


/* Definitions for BROWSE TRN-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-TRN-BRW ~
ORDTRN.ORDTRN_Fiscal + "-" + STRING(ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(ORDTRN.OrdTRN_no,">>>>>>9")) + "-" +  TRIM(STRING(ORDTRN.OrdTRN_SEQ,">>9")) ~
ORDTRN.OrdTrn_stlref ORDTRN.FundCode ORDTRN.PIN ORDTRN.Acc_Key ~
ORDTRN.OrdTrn_Unit TRN-CUR.Cur_Short ORDTRN.OrdTrn_Value ORDTRN.Value_Date ~
ORDTRN.OP_DATE 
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


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-CHILD-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-TRN-BRW}

/* Definitions for FRAME new_order                                      */
&Scoped-define OPEN-BROWSERS-IN-QUERY-new_order ~
    ~{&OPEN-QUERY-ORD-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS ORDDET.ALT_Acc_Key ORDDET.OrdDet_Type ~
ORDDET.FundCode ORDDET.OrdDet_Unit ORDDET.Acc_CurCode ORDDET.OrdDet_Amount ~
ORDDET.OrdDet_Perc ORDDET.Order_Libelle ORDDET.OrdDet_Status 
&Scoped-define ENABLED-TABLES ORDDET
&Scoped-define FIRST-ENABLED-TABLE ORDDET
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS ORDDET.ALT_Acc_Key ORDDET.Order_Seq ~
ORDDET.OrdDet_SDate ORDHDR.Fiscal_Year ORDHDR.Station_No ORDHDR.Order_No ~
ORDHDR.Trns_Type ORDHDR.PIN ORDHDR.Acc_Key ORDHDR.ACC_CurCode ~
ORDDET.OrdDet_Type ORDDET.FundCode ORDDET.OrdDet_Unit ORDDET.Acc_CurCode ~
ORDDET.OrdDet_Amount ORDDET.OrdDet_Perc ORDDET.Order_Libelle ~
ORDDET.OrdDet_Status ORDDET.MinTrnDate 
&Scoped-define DISPLAYED-TABLES ORDDET ORDHDR
&Scoped-define FIRST-DISPLAYED-TABLE ORDDET
&Scoped-define SECOND-DISPLAYED-TABLE ORDHDR
&Scoped-Define DISPLAYED-OBJECTS FDesc_DType FDesc_DPin FDesc_DCur ~
FDesc_Fund FDesc_AccCur FDesc_OrdDet 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 ORDHDR.Trns_Type ORDHDR.PIN ORDHDR.Acc_Key ~
ORDHDR.ACC_CurCode ORDHDR.ReferCode ORDHDR.OrdHdr_Status ORDHDR.SerialNo 
&Scoped-define List-3 ORDDET.ALT_Acc_Key ORDDET.OrdDet_Type ORDDET.FundCode ~
ORDDET.OrdDet_Unit ORDDET.Acc_CurCode ORDDET.OrdDet_Amount ~
ORDDET.OrdDet_Perc ORDDET.Order_Libelle ORDDET.OrdDet_Status ~
ORDDET.MinTrnDate 
&Scoped-define List-4 TORD_DATE TORD_Product tord_acckey TORD_ACCCUR ~
TORD_PIN tord_trstype tord_opdate tord_opdatfix tord_feesadj B_OK_ORD ~
B_Cancel_ORD 
&Scoped-define List-5 tord_switch tord_opunits 
&Scoped-define List-6 TORD_OPAMT 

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
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE FDesc_AccCur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 45 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_DCur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 38 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_DPin AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_DType AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 42.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Fund AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_OrdDet AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL   
     SIZE 126 BY 1.71.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 126 BY 3.91.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 126 BY 3.05.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 126 BY 2.86.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 126 BY 6.1.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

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

DEFINE BUTTON B_GO 
     IMAGE-UP FILE "icons/ok1_u.bmp":U
     IMAGE-DOWN FILE "icons/ok2_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h.bmp":U
     LABEL "Process":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_GO-2 
     IMAGE-UP FILE "icons/ok1_u.bmp":U
     IMAGE-DOWN FILE "icons/ok2_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h.bmp":U
     LABEL "Query":L 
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

DEFINE VARIABLE CB_Operation AS CHARACTER FORMAT "X(256)":U INITIAL "<< Select >>" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "<< Select >>","Process Fund Orders..." 
     DROP-DOWN-LIST
     SIZE 28 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_QUERY AS CHARACTER FORMAT "X(256)":U INITIAL "<< Select >>" 
     VIEW-AS COMBO-BOX INNER-LINES 7
     LIST-ITEMS "<< Select >>","A\C Query...","A\C Statement...","Processed Orders..." 
     DROP-DOWN-LIST
     SIZE 28 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 9.4 BY 1.1 NO-UNDO.

DEFINE VARIABLE LI_POLN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Contract No." 
     VIEW-AS FILL-IN 
     SIZE 18.6 BY 1.1 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE .8 BY .19
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE RD_Status AS CHARACTER INITIAL "W" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Waiting", "W",
"Waiting F/X", "U",
"Processed", "P",
"Cancelled", "C"
     SIZE 30.4 BY 4.86
     FGCOLOR 1 FONT 22 NO-UNDO.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 36.4 BY 5.48.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 36.4 BY 1.67.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 36.4 BY 1.67.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 111 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE TG_CA AS LOGICAL INITIAL no 
     LABEL "Show Current Accounts" 
     VIEW-AS TOGGLE-BOX
     SIZE 30.4 BY .81 TOOLTIP "Show Current Accounts"
     FGCOLOR 12  NO-UNDO.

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

DEFINE VARIABLE FDesc_Cur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 59.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Pin AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 59.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Stat AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Type AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 48.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL   
     SIZE 85 BY 1.81.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 85 BY 4.67.

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 85 BY 5.05.

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 85 BY 3.48.

DEFINE BUTTON B_Cancel_ORD DEFAULT 
     IMAGE-UP FILE "icons\cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE tord_trstype AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1-Premium Setl.","8-Switching","9-Surrunder" 
     DROP-DOWN-LIST
     SIZE 26.6 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE lc_curdes AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE lc_funddex AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.4 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE lc_name AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 96.4 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE lc_proddes AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE TORD_ACCCUR AS CHARACTER FORMAT "X(2)":U 
     LABEL "Cur." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE tord_acckey AS CHARACTER FORMAT "X(20)":U 
     LABEL "A/c Key" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40.4 BY 1 NO-UNDO.

DEFINE VARIABLE TORD_DATE AS DATE FORMAT "99/99/9999":U 
     LABEL "Order Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE tord_feesadj AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "Adjustment Fees Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE TORD_OPAMT AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Operation Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 30 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE tord_opdate AS DATE FORMAT "99/99/9999":U 
     LABEL "Operation Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE tord_opunits AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U INITIAL 0 
     LABEL "Number of Units" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 30 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE TORD_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 4444 
     LABEL "PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE TORD_prodstr AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Seq." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE TORD_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product Code" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10 BY 1 NO-UNDO.

DEFINE VARIABLE tord_switch AS CHARACTER FORMAT "X(10)":U 
     LABEL "Switching/Sale  F/I Code" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-144
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 125.6 BY 4.76.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 62.8 BY 3.29.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 62.4 BY 1.71.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 62.6 BY 4.62.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL   
     SIZE 62.6 BY 1.81.

DEFINE VARIABLE tord_opdatfix AS LOGICAL INITIAL no 
     LABEL "Is it a Fix Date" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.6 BY 1
     FGCOLOR 1  NO-UNDO.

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
DEFINE QUERY CHILD-BRW FOR 
      ORDDET, 
      CURRENCY, 
      CODES, 
      FUNDS, 
      ORG_CURRENCY SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ORDHDR, 
      ORDDET
    FIELDS(), 
      Hdr_Codes, 
      STAT_CODES SCROLLING.

DEFINE QUERY ORD-BRW FOR 
      t-prodfund SCROLLING.

DEFINE QUERY TRN-BRW FOR 
      ORDTRN, 
      TRN-CUR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      IF (ORDDET.OrdDet_Type =  "S") THEN ("Sale") ELSE ("Purchase") COLUMN-LABEL " T y p e" FORMAT "X(10)":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 8
      ORDDET.FundCode COLUMN-LABEL "F/I C o d e" FORMAT "X(10)":U
      ORDDET.OrdDet_Unit COLUMN-LABEL " Nbr  of  U n i t s" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 8
      CURRENCY.Cur_Short COLUMN-LABEL "C / Y" FORMAT "X(6)":U COLUMN-FGCOLOR 1 COLUMN-FONT 8
      ORDDET.OrdDet_Amount COLUMN-LABEL " A m o u n t  in C/Y" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FONT 8
      ORDDET.MinTrnDate COLUMN-LABEL "Min. X/Date" FORMAT "99/99/9999":U
            COLUMN-FONT 8
      CODES.Eng_Full COLUMN-LABEL " S t a t u s" FORMAT "X(14)":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      ORDDET.OrdDet_Perc COLUMN-LABEL " P c t" FORMAT ">>>>9.99%":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORG_CURRENCY.Cur_Short FORMAT "X(4)":U
      ORDDET.OrdOrg_Amount FORMAT ">>>,>>>,>>>,>>9.99<":U COLUMN-FGCOLOR 9 COLUMN-FONT 8
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORDDET.OrdORG_Unit COLUMN-LABEL "Original Units" FORMAT ">>>,>>>,>>>,>>9.9<<<<<<<<<":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORDDET.ORDPLACE_NO COLUMN-LABEL "OrderPlace#" FORMAT ">>>>>>>>>9":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 147 BY 7.43
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ORDHDR.Acc_Key FORMAT "X(19)":U
      ORDHDR.PIN COLUMN-LABEL "  A/c  P I N" FORMAT ">>>>>>>9":U
      Hdr_Codes.Eng_Full COLUMN-LABEL "Trns.Type" FORMAT "X(30)":U
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
      ORDHDR.Order_Date COLUMN-LABEL "  Order Date" FORMAT "99/99/9999":U
      ORDHDR.Fiscal_Year + "-" + string(ORDHDR.station_no,"9999") + "-" + TRIM(string(ORDHDR.order_no,">>>>>>9")) COLUMN-LABEL " Reference" FORMAT "x(19)":U
      STAT_CODES.Eng_Full COLUMN-LABEL "Status" FORMAT "X(10)":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 110 BY 7.52
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE ORD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ORD-BRW MAIN-WIN _STRUCTURED
  QUERY ORD-BRW SHARE-LOCK NO-WAIT DISPLAY
      t-prodfund.FundCode COLUMN-LABEL " F /I  Code" FORMAT "X(10)":U
      t-prodfund.BidFees COLUMN-LABEL " F/I Description" FORMAT "X(30)":U
      t-prodfund.ComFees COLUMN-LABEL " Perc %" FORMAT ">>9.99":U
  ENABLE
      t-prodfund.ComFees
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 55.4 BY 12.29.

DEFINE BROWSE TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TRN-BRW MAIN-WIN _STRUCTURED
  QUERY TRN-BRW NO-LOCK DISPLAY
      ORDTRN.ORDTRN_Fiscal + "-" + STRING(ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(ORDTRN.OrdTRN_no,">>>>>>9")) + "-" + 
TRIM(STRING(ORDTRN.OrdTRN_SEQ,">>9")) COLUMN-LABEL " Transaction" FORMAT "X(22)":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 8
      ORDTRN.OrdTrn_stlref FORMAT "X(20)":U
      ORDTRN.FundCode COLUMN-LABEL " F/I  C o d e" FORMAT "X(14)":U
      ORDTRN.PIN COLUMN-LABEL "A/C PIN" FORMAT ">>>>>>>9":U
      ORDTRN.Acc_Key COLUMN-LABEL " Account no." FORMAT "X(22)":U
      ORDTRN.OrdTrn_Unit COLUMN-LABEL " Transaction #Units" FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<":U
            COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      TRN-CUR.Cur_Short FORMAT "X(4)":U
      ORDTRN.OrdTrn_Value COLUMN-LABEL " Transaction Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      ORDTRN.Value_Date COLUMN-LABEL " Value  Date" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORDTRN.OP_DATE FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 147 BY 5
         FGCOLOR 4 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     ORDHDR.Order_No AT ROW 3.38 COL 57.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     ORDHDR.Fiscal_Year AT ROW 3.48 COL 10 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     ORDHDR.Station_No AT ROW 3.48 COL 33.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     ORDHDR.Trns_Type AT ROW 4.86 COL 10 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 4.6 BY 1.05
     FDesc_Type AT ROW 4.86 COL 17.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ORDHDR.Order_Date AT ROW 6.29 COL 10 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ORDHDR.PIN AT ROW 9.67 COL 9.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
     FDesc_Pin AT ROW 9.67 COL 24.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ORDHDR.Acc_Key AT ROW 11 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 29.4 BY 1.05
     ORDHDR.ACC_CurCode AT ROW 12.19 COL 16.2 COLON-ALIGNED
          LABEL "Currency"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
     FDesc_Cur AT ROW 12.19 COL 24.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ORDHDR.ReferCode AT ROW 15.43 COL 68 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 11 BY 1.1
     ORDHDR.OrdHdr_Status AT ROW 15.48 COL 16.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 4.8 BY 1.05
     FDesc_Stat AT ROW 15.48 COL 22.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ORDHDR.SerialNo AT ROW 16.76 COL 67.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17.4 BY 1.1
     ORDHDR.OrdHdr_SDate AT ROW 16.81 COL 16.2 COLON-ALIGNED
          LABEL "@"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 19.57 COL 4.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.57 COL 21 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.57 COL 58
     BN_Prev_Main AT ROW 19.57 COL 63.6
     BN_Next_Main AT ROW 19.57 COL 69.2
     BN_Last_Main AT ROW 19.57 COL 74.8
     B_HELP_MAIN AT ROW 19.57 COL 81.4 HELP
          "Help"
     "Status" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 14.52 COL 6.8
          FGCOLOR 0 FONT 4
     "Order" VIEW-AS TEXT
          SIZE 8.6 BY .67 AT ROW 2.33 COL 7
          FGCOLOR 0 FONT 4
     "A/C" VIEW-AS TEXT
          SIZE 6 BY .67 AT ROW 8.67 COL 6.8
          FGCOLOR 0 FONT 4
     RECT-1 AT ROW 19.29 COL 3.4
     RECT-24 AT ROW 9 COL 3.6
     RECT-25 AT ROW 2.67 COL 3.6
     RECT-26 AT ROW 14.86 COL 3.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149.4 BY 24.29
         FONT 8
         TITLE "Order Record":L.

DEFINE FRAME new_order
     TORD_DATE AT ROW 1.43 COL 12 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     TORD_Product AT ROW 1.38 COL 42.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     TORD_prodstr AT ROW 1.43 COL 59.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     lc_proddes AT ROW 1.43 COL 68.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     tord_acckey AT ROW 2.86 COL 12 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     TORD_ACCCUR AT ROW 2.71 COL 59.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     lc_curdes AT ROW 2.67 COL 68.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     TORD_PIN AT ROW 4.19 COL 12 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     lc_name AT ROW 4.24 COL 27.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     tord_trstype AT ROW 6.38 COL 1.8 NO-LABEL
     tord_opdate AT ROW 8.1 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     tord_opdatfix AT ROW 8.1 COL 41.2
     tord_feesadj AT ROW 9.62 COL 24.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     tord_switch AT ROW 11.52 COL 29.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     lc_funddex AT ROW 13 COL 4.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     tord_opunits AT ROW 14.57 COL 20.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     TORD_OPAMT AT ROW 16.52 COL 20.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     ORD-BRW AT ROW 7.76 COL 70.4
     B_OK_ORD AT ROW 18.52 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_ORD AT ROW 18.52 COL 20.2 HELP
          "Abort Update & Exit"
     RECT-144 AT ROW 1.19 COL 1.8
     RECT-145 AT ROW 7.71 COL 1.4
     RECT-147 AT ROW 16.1 COL 1.8
     RECT-148 AT ROW 11.33 COL 1.6
     RECT-4 AT ROW 18.24 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1.1
         SIZE 149.4 BY 24.19
         TITLE "Create New Order".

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
         AT COL 50.4 ROW 3.62
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     ORDDET.ALT_Acc_Key AT ROW 13.57 COL 95.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 22 BY 1.05
     ORDDET.Order_Seq AT ROW 2.19 COL 64.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     ORDDET.OrdDet_SDate AT ROW 16.67 COL 94.8 COLON-ALIGNED
          LABEL "@"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ORDHDR.Fiscal_Year AT ROW 2.14 COL 16 COLON-ALIGNED
          LABEL "Order Key"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     ORDHDR.Station_No AT ROW 2.14 COL 25 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     ORDHDR.Order_No AT ROW 2.14 COL 33.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     ORDHDR.Trns_Type AT ROW 3.48 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     FDesc_DType AT ROW 3.48 COL 29.8 COLON-ALIGNED NO-LABEL
     ORDHDR.PIN AT ROW 4.86 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     FDesc_DPin AT ROW 4.86 COL 29.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ORDHDR.Acc_Key AT ROW 6.24 COL 16 COLON-ALIGNED
          LABEL "A/c"
          VIEW-AS FILL-IN NATIVE 
          SIZE 29.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     ORDHDR.ACC_CurCode AT ROW 6.24 COL 50.6 COLON-ALIGNED
          LABEL "C/y"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     FDesc_DCur AT ROW 6.24 COL 57.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ORDDET.OrdDet_Type AT ROW 8.19 COL 5.6 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Sale", "S":U,
"Purchase", "P":U
          SIZE 30.4 BY .62
          FGCOLOR 1 FONT 4
     ORDDET.FundCode AT ROW 9.24 COL 16.2 COLON-ALIGNED
          LABEL "F/I Code"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17.8 BY 1.05
          FONT 4
     FDesc_Fund AT ROW 9.24 COL 34.6 COLON-ALIGNED NO-LABEL
     ORDDET.OrdDet_Unit AT ROW 10.38 COL 16.2 COLON-ALIGNED
          LABEL "Units"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17.8 BY 1.05
          FONT 8
     ORDDET.Acc_CurCode AT ROW 12.43 COL 16 COLON-ALIGNED
          LABEL "C/y"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.8 BY 1.05
          FONT 8
     FDesc_AccCur AT ROW 12.43 COL 22.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ORDDET.OrdDet_Amount AT ROW 13.67 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 24.6 BY 1.05
          BGCOLOR 15 FGCOLOR 0 FONT 8
     ORDDET.OrdDet_Perc AT ROW 13.62 COL 56.8 COLON-ALIGNED FORMAT ">>9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 0 FONT 8
     ORDDET.Order_Libelle AT ROW 15.43 COL 16 COLON-ALIGNED
          LABEL "Description"
          VIEW-AS FILL-IN NATIVE 
          SIZE 69 BY 1.05
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149.4 BY 24.29
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME CHILD-UPDATE-FRAME
     ORDDET.OrdDet_Status AT ROW 15.48 COL 94.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 4.6 BY 1.05
     FDesc_OrdDet AT ROW 15.52 COL 100 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ORDDET.MinTrnDate AT ROW 16.67 COL 70.8 COLON-ALIGNED
          LABEL "Minimum Execution Date"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
     B_OK_CHILD AT ROW 18.71 COL 5.2 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 18.71 COL 22.6 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 18.71 COL 99.4
     BN_Prev_Child AT ROW 18.71 COL 105
     BN_Next_Child AT ROW 18.71 COL 110.6
     BN_Last_Child AT ROW 18.71 COL 116.2
     B_HELP_CHILD AT ROW 18.71 COL 122.4 HELP
          "Help"
     "Reference" VIEW-AS TEXT
          SIZE 11.4 BY .67 AT ROW 1.19 COL 6.4
          FGCOLOR 0 FONT 4
     RECT-2 AT ROW 18.48 COL 3.4
     RECT-6 AT ROW 7.86 COL 3.4
     RECT-7 AT ROW 12 COL 3.4
     RECT-8 AT ROW 15.24 COL 3.4
     RECT-9 AT ROW 1.52 COL 3.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149.4 BY 24.29
         FONT 8
         TITLE "Order Detail":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.67 COL 38.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.67 COL 44.2 HELP
          "Add a New Record"
     B_Edit AT ROW 1.67 COL 49.8 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.67 COL 55.4 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.67 COL 125.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.67 COL 130.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.67 COL 136.4 HELP
          "Help"
     Btn_Done AT ROW 1.67 COL 142 HELP
          "Exit this Process"
     RD_Status AT ROW 1.76 COL 3.6 NO-LABEL
     ORDER-FILL AT ROW 1.76 COL 121 COLON-ALIGNED NO-LABEL
     LC_Product AT ROW 1.81 COL 70.6 COLON-ALIGNED
     LI_POLN AT ROW 1.81 COL 96.2 COLON-ALIGNED
     MAIN-BRW AT ROW 3.38 COL 38.8 HELP
          "Select Order"
     B_GO AT ROW 7.43 COL 32.2 HELP
          "Go Process"
     CB_Operation AT ROW 7.67 COL 1 COLON-ALIGNED NO-LABEL
     B_GO-2 AT ROW 9.57 COL 32 HELP
          "Go Query"
     CB_QUERY AT ROW 9.81 COL 1 COLON-ALIGNED NO-LABEL
     ORDDET.Order_Libelle AT ROW 11.05 COL 45.8 COLON-ALIGNED DEBLANK 
          LABEL "Description"
          VIEW-AS FILL-IN NATIVE 
          SIZE 101 BY 1
          BGCOLOR 15 FGCOLOR 12 
     TG_CA AT ROW 11.14 COL 2
     CHILD-BRW AT ROW 12.33 COL 2 HELP
          "Order Details"
     TRN-BRW AT ROW 19.95 COL 2 HELP
          "Order Detail Transactions"
     " Process" VIEW-AS TEXT
          SIZE 9 BY .67 AT ROW 6.95 COL 3
          FONT 4
     " Select Orders to View" VIEW-AS TEXT
          SIZE 22 BY .67 AT ROW 1.05 COL 3
          FONT 4
     " Query" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 8.95 COL 3
          FONT 4
     TOOLBAR-RECT AT ROW 1.38 COL 37.8
     RECT-149 AT ROW 1.38 COL 1.8
     RECT-150 AT ROW 7.19 COL 1.8
     RECT-151 AT ROW 9.33 COL 1.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149.4 BY 24.29
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: Hdr_Codes B "?" ? ims CODES
      TABLE: ORG_CURRENCY B "?" ? ims CURRENCY
      TABLE: STAT_CODES B "?" ? ims CODES
      TABLE: t-prodfund T "?" NO-UNDO ims PRODFUND
      TABLE: TRN-CUR B "?" ? ims CURRENCY
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Order Maintenance"
         COLUMN             = 28.8
         ROW                = 5.91
         HEIGHT             = 24.29
         WIDTH              = 149.4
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE FRAME-NAME Custom                                        */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN ORDHDR.ACC_CurCode IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN ORDDET.Acc_CurCode IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ORDHDR.Acc_Key IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN ORDDET.ALT_Acc_Key IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "ORDDET-FORM".

/* SETTINGS FOR FILL-IN FDesc_AccCur IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_DCur IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_DPin IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_DType IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_Fund IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_OrdDet IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.Fiscal_Year IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN ORDDET.FundCode IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ORDDET.MinTrnDate IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN ORDDET.OrdDet_Amount IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN ORDDET.OrdDet_Perc IN FRAME CHILD-UPDATE-FRAME
   3 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN ORDDET.OrdDet_SDate IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN ORDDET.OrdDet_Status IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       ORDDET.OrdDet_Status:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-TBL:ORDDET_STATUS".

/* SETTINGS FOR RADIO-SET ORDDET.OrdDet_Type IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN ORDDET.OrdDet_Unit IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ORDDET.Order_Libelle IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ORDHDR.Order_No IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDDET.Order_Seq IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.PIN IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.Station_No IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.Trns_Type IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LI_POLN MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW TG_CA MAIN-FRAME */
/* BROWSE-TAB TRN-BRW CHILD-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ORDHDR-MAIN".

ASSIGN 
       CHILD-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 7.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDDET.Order_Libelle IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TRN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 7.

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN ORDHDR.ACC_CurCode IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ORDHDR.Acc_Key IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN FDesc_Cur IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_Pin IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_Stat IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_Type IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.Fiscal_Year IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.Order_Date IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.Order_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.OrdHdr_SDate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN ORDHDR.OrdHdr_Status IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       ORDHDR.OrdHdr_Status:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:ORDER_STATUS".

/* SETTINGS FOR FILL-IN ORDHDR.PIN IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ORDHDR.ReferCode IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ORDHDR.SerialNo IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ORDHDR.Station_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDHDR.Trns_Type IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       ORDHDR.Trns_Type:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:ORDTYPE_STATUS".

/* SETTINGS FOR FRAME new_order
   NOT-VISIBLE Custom                                                   */
/* BROWSE-TAB ORD-BRW TORD_OPAMT new_order */
ASSIGN 
       FRAME new_order:HIDDEN           = TRUE
       FRAME new_order:SENSITIVE        = FALSE.

/* SETTINGS FOR BUTTON B_Cancel_ORD IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR BUTTON B_OK_ORD IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR FILL-IN lc_curdes IN FRAME new_order
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN lc_funddex IN FRAME new_order
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN lc_name IN FRAME new_order
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN lc_proddes IN FRAME new_order
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TORD_ACCCUR IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR FILL-IN tord_acckey IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR FILL-IN TORD_DATE IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR FILL-IN tord_feesadj IN FRAME new_order
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN TORD_OPAMT IN FRAME new_order
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN tord_opdate IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR TOGGLE-BOX tord_opdatfix IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR FILL-IN tord_opunits IN FRAME new_order
   NO-ENABLE 5                                                          */
ASSIGN 
       tord_opunits:HIDDEN IN FRAME new_order           = TRUE.

/* SETTINGS FOR FILL-IN TORD_PIN IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR FILL-IN TORD_prodstr IN FRAME new_order
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TORD_Product IN FRAME new_order
   4                                                                    */
/* SETTINGS FOR FILL-IN tord_switch IN FRAME new_order
   NO-ENABLE 5                                                          */
/* SETTINGS FOR COMBO-BOX tord_trstype IN FRAME new_order
   ALIGN-L 4                                                            */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.ORDDET,ims.CURRENCY WHERE ims.ORDDET ... ...,ims.CODES WHERE ims.ORDDET ... ...,ims.FUNDS WHERE ims.ORDDET ...,ims.ORG_CURRENCY WHERE ims.ORDDET ..."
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
"IF (ORDDET.OrdDet_Type =  ""S"") THEN (""Sale"") ELSE (""Purchase"")" " T y p e" "X(10)" ? ? ? ? 8 1 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > ims.ORDDET.FundCode
"ORDDET.FundCode" "F/I C o d e" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[3]   > ims.ORDDET.OrdDet_Unit
"ORDDET.OrdDet_Unit" " Nbr  of  U n i t s" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 4 8 ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C / Y" "X(6)" "character" ? 1 8 ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[5]   > ims.ORDDET.OrdDet_Amount
"ORDDET.OrdDet_Amount" " A m o u n t  in C/Y" ? "decimal" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[6]   > ims.ORDDET.MinTrnDate
"ORDDET.MinTrnDate" "Min. X/Date" ? "date" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[7]   > ims.CODES.Eng_Full
"CODES.Eng_Full" " S t a t u s" "X(14)" "character" ? 12 ? 15 12 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[8]   > ims.ORDDET.OrdDet_Perc
"ORDDET.OrdDet_Perc" " P c t" ">>>>9.99%" "decimal" ? 9 8 9 15 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[9]   = Temp-Tables.ORG_CURRENCY.Cur_Short
     _FldNameList[10]   > ims.ORDDET.OrdOrg_Amount
"ORDDET.OrdOrg_Amount" ? ? "decimal" ? 9 8 9 15 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[11]   > ims.ORDDET.OrdORG_Unit
"ORDDET.OrdORG_Unit" "Original Units" ">>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? 9 8 9 15 ? no "Original Units" no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[12]   > ims.ORDDET.ORDPLACE_NO
"ORDDET.ORDPLACE_NO" "OrderPlace#" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ORDHDR,ims.ORDDET WHERE ims.ORDHDR ...,Hdr_Codes WHERE ims.ORDHDR ...,STAT_CODES WHERE ims.ORDHDR ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", FIRST USED,,"
     _Where[1]         = "ORDHDR.OrdHdr_Status = LC_STATHDR
 AND ORDHDR.Acc_Key bEGINS TRIM(LC_PROD)"
     _JoinCode[2]      = "ORDDET.Fiscal_Year = ORDHDR.FISCAL_YEAR AND
ORDDET.Station_No = ORDHDR.STATION_NO AND
ORDDET.Order_No = ORDHDR.ORDER_NO AND
ORDDET.OrdDet_Status = LC_STATUS
"
     _JoinCode[3]      = "Hdr_Codes.Tbl_Name = ""ORDTYPE_STATUS""
  AND Hdr_Codes.Code = ims.ORDHDR.Trns_Type"
     _JoinCode[4]      = "STAT_CODES.Tbl_Name = ""ORDER_STATUS""
  AND STAT_CODES.Code = ORDHDR.OrdHdr_Status"
     _FldNameList[1]   > ims.ORDHDR.Acc_Key
"ORDHDR.Acc_Key" ? "X(19)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > ims.ORDHDR.PIN
"ORDHDR.PIN" "  A/c  P I N" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[3]   > Temp-Tables.Hdr_Codes.Eng_Full
"Hdr_Codes.Eng_Full" "Trns.Type" "X(30)" "character" ? ? ? 1 15 ? no "Trns.Type" no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[4]   > ims.ORDHDR.Order_Date
"ORDHDR.Order_Date" "  Order Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[5]   > "_<CALC>"
"ORDHDR.Fiscal_Year + ""-"" + string(ORDHDR.station_no,""9999"") + ""-"" + TRIM(string(ORDHDR.order_no,"">>>>>>9""))" " Reference" "x(19)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[6]   > Temp-Tables.STAT_CODES.Eng_Full
"STAT_CODES.Eng_Full" "Status" "X(10)" "character" ? 12 ? 12 15 ? no "Status" no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME new_order
/* Query rebuild information for FRAME new_order
     _Query            is NOT OPENED
*/  /* FRAME new_order */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ORD-BRW
/* Query rebuild information for BROWSE ORD-BRW
     _TblList          = "Temp-Tables.t-prodfund"
     _Options          = "SHARE-LOCK"
     _FldNameList[1]   > Temp-Tables.t-prodfund.FundCode
"t-prodfund.FundCode" " F /I  Code" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > Temp-Tables.t-prodfund.BidFees
"t-prodfund.BidFees" " F/I Description" "X(30)" "character" ? ? ? ? ? ? no "" no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[3]   > Temp-Tables.t-prodfund.ComFees
"t-prodfund.ComFees" " Perc %" ">>9.99" "decimal" ? ? ? ? ? ? yes "" no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is OPENED
*/  /* BROWSE ORD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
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
TRIM(STRING(ORDTRN.OrdTRN_SEQ,"">>9""))" " Transaction" "X(22)" ? ? ? ? 8 1 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   = ims.ORDTRN.OrdTrn_stlref
     _FldNameList[3]   > ims.ORDTRN.FundCode
"ims.ORDTRN.FundCode" " F/I  C o d e" "X(14)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[4]   > ims.ORDTRN.PIN
"ims.ORDTRN.PIN" "A/C PIN" ? "integer" ? ? ? ? ? ? no "A/C PIN" no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[5]   > ims.ORDTRN.Acc_Key
"ims.ORDTRN.Acc_Key" " Account no." "X(22)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[6]   > ims.ORDTRN.OrdTrn_Unit
"ims.ORDTRN.OrdTrn_Unit" " Transaction #Units" "->>>,>>>,>>>,>>9.9<<<<<<<<<" "decimal" ? ? 8 4 15 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[7]   = Temp-Tables.TRN-CUR.Cur_Short
     _FldNameList[8]   > ims.ORDTRN.OrdTrn_Value
"ims.ORDTRN.OrdTrn_Value" " Transaction Amount" ? "decimal" ? ? 8 4 15 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[9]   > ims.ORDTRN.Value_Date
"ims.ORDTRN.Value_Date" " Value  Date" ? "date" ? 9 8 9 15 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[10]   > ims.ORDTRN.OP_DATE
"ims.ORDTRN.OP_DATE" ? ? "date" ? ? ? ? ? ? no "Operation Date" no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is OPENED
*/  /* BROWSE TRN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Order Detail */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Order Record */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME new_order
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL new_order MAIN-WIN
ON ENTRY OF FRAME new_order /* Create New Order */
DO:
  apply "entry" to tord_date.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ORDHDR.ACC_CurCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDHDR.ACC_CurCode MAIN-WIN
ON HELP OF ORDHDR.ACC_CurCode IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_CUR
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\CUR_CODE.W( TRUE, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDHDR.ACC_CurCode MAIN-WIN
ON LEAVE OF ORDHDR.ACC_CurCode IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_CUR
  &SCOPED-DEFINE DISPLAY-MSG  YES
  ASSIGN {&SELF-NAME}.
  {incl\IFHELPGO.i}
  RUN Lib\GetCYDes.p ({&SELF-NAME},{&DISPLAY-MSG} , OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1,{&DESC-FIELD}).
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME ORDDET.Acc_CurCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDDET.Acc_CurCode MAIN-WIN
ON HELP OF ORDDET.Acc_CurCode IN FRAME CHILD-UPDATE-FRAME /* C/y */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_ACCCUR
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\CUR_CODE.W( TRUE, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDDET.Acc_CurCode MAIN-WIN
ON LEAVE OF ORDDET.Acc_CurCode IN FRAME CHILD-UPDATE-FRAME /* C/y */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_ACCCUR
  &SCOPED-DEFINE DISPLAY-MSG  YES
  ASSIGN {&SELF-NAME}.
  {incl\IFHELPGO.i}
  RUN Lib\GetCYDes.p ({&SELF-NAME},{&DISPLAY-MSG} , OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1,{&DESC-FIELD}).
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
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


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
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


&Scoped-define FRAME-NAME new_order
&Scoped-define SELF-NAME B_Cancel_ORD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_ORD MAIN-WIN
ON CHOOSE OF B_Cancel_ORD IN FRAME new_order /* Cancel */
DO:
  LL_LOOP = FALSE.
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


&Scoped-define SELF-NAME B_GO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GO MAIN-WIN
ON CHOOSE OF B_GO IN FRAME MAIN-FRAME /* Process */
DO:
   RUN CALL-W.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GO-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GO-2 MAIN-WIN
ON CHOOSE OF B_GO-2 IN FRAME MAIN-FRAME /* Query */
DO:
    RUN call-query.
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


&Scoped-define FRAME-NAME new_order
&Scoped-define SELF-NAME B_OK_ORD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORD MAIN-WIN
ON CHOOSE OF B_OK_ORD IN FRAME new_order /* OK */
DO:
  RUN Validate ("").
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  ELSE do:
          run fill_placeorder.
          run insur\funds\placeorder.p.
          IF RETURN-VALUE <> "" THEN do:
             MESSAGE RETURN-VALUE. 
             RETURN NO-APPLY.
          END.
          ELSE ASSIGN LL_LOOP = FALSE.
       end.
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


&Scoped-define SELF-NAME CB_Operation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Operation MAIN-WIN
ON VALUE-CHANGED OF CB_Operation IN FRAME MAIN-FRAME
DO:
ASSIGN CB_Operation.
RUN Update_Buttons.
    /*    ASSIGN CB_Operation                           */
/*           cOpHeader = CB_Operation:SCREEN-VALUE. */
/*    DISPLAY cOPHeader WITH FRAME MAIN-FRAME.      */
/*    RUN SetOperation.                             */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_QUERY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_QUERY MAIN-WIN
ON VALUE-CHANGED OF CB_QUERY IN FRAME MAIN-FRAME
DO:
ASSIGN CB_query.
RUN Update_Buttons.
    /*    ASSIGN CB_Operation                           */
/*           cOpHeader = CB_Operation:SCREEN-VALUE. */
/*    DISPLAY cOPHeader WITH FRAME MAIN-FRAME.      */
/*    RUN SetOperation.                             */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      {incl\TM-DEL.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
    {incl/tm-chent.i}

/*  ASSIGN FRAME CHILD-UPDATE-FRAME:HIDDEN = TRUE
 *          CODES.Code:SCREEN-VALUE IN FRAME CHILD-UPDATE-FRAME = ""
 *          CODES.Code:FORMAT IN FRAME CHILD-UPDATE-FRAME = TABLES.Picture
 *          CODES.Code:HELP IN FRAME CHILD-UPDATE-FRAME = "Code Value in Format " +
 *                                                        CAPS(TABLES.Picture)
 *          LC_WORK = (IF TABLES.Tbl_Name < "_" 
 *                        THEN "X(" + STRING(TABLES.Full_Len,"99") + ")"
 *                        ELSE "X(900)")
 *          Eng_Full:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
 *          Frn_Full:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
 *          Arb_Full:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
 *          LC_WORK = (IF TABLES.Tbl_Name < "_" 
 *                        THEN "X(" + STRING(TABLES.Short_Len,"99") + ")"
 *                        ELSE "X(900)")
 *          Eng_Short:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
 *          Frn_Short:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
 *          Arb_Short:FORMAT IN FRAME CHILD-UPDATE-FRAME = LC_WORK
 *          B_Reindex:SENSITIVE = GL_Develop .
 *   DISABLE B_AddToList B_EmptyList B_RemoveFromList B_ShowList B_Load B_Save
 *           WITH FRAME MAIN-FRAME.*/
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN DO:
      {incl\TM-Add.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
   IF AVAILABLE ORDDET THEN DO:
      ASSIGN cFundCode = ORDDET.FundCode
             cAccount = ORDHDR.Acc_Key 
             iPIN = ORDHDR.PIN.
/*       IF cAccount = "" THEN                                 */
/*          ASSIGN /*Bn_FundbAL:LABEL = "F/I Balance..."*/     */
/*              Bn_FundStatement:LABEL = "F/I Statement...".   */
/*       ELSE                                                  */
/*          ASSIGN /*Bn_FundbAL:LABEL = "Account Balance..."*/ */
/*              Bn_FundStatement:LABEL = "A/C Statement...".   */
   END.
   ELSE DO:
      ASSIGN cFundCode = ""
             cAccount = ""
             iPIN = 0.
             /*Bn_FundbAL:SENSITIVE = no*/
/*              Bn_FundStatement:SENSITIVE = no. */
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME ORDDET.FundCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDDET.FundCode MAIN-WIN
ON HELP OF ORDDET.FundCode IN FRAME CHILD-UPDATE-FRAME /* F/I Code */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_FUND
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\FUND_CODE.W( TRUE,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDDET.FundCode MAIN-WIN
ON LEAVE OF ORDDET.FundCode IN FRAME CHILD-UPDATE-FRAME /* F/I Code */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_FUND
  &SCOPED-DEFINE DISPLAY-MSG  YES
  ASSIGN {&SELF-NAME}.
  {incl\IFHELPGO.i}
  RUN Lib\GetFDDes.p ({&SELF-NAME},{&DISPLAY-MSG} , OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1,{&DESC-FIELD}).
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN LC_PRODUCT.
  ASSIGN LC_prod = "".
  IF TRIM(LC_product) <> "" THEN DO:
     IF li_poln > 0 THEN 
          ASSIGN LC_prod = TRIM(LC_product) + "/" + TRIM(STRING(li_poln)) + "/".
     ELSE ASSIGN LC_prod = TRIM(LC_product) + "/".
  END.
  APPLY "ENTRY" TO MAIN-BRW.
  RUN OPEN_QUERY.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_POLN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_POLN MAIN-WIN
ON LEAVE OF LI_POLN IN FRAME MAIN-FRAME /* Contract No. */
DO:
  ASSIGN Li_poln.
  IF TRIM(LC_product) <> "" THEN DO:
     IF li_poln > 0 THEN 
          ASSIGN LC_prod = TRIM(LC_product) + "/" + TRIM(STRING(li_poln)) + "/".
     ELSE ASSIGN LC_prod = TRIM(LC_product) + "/".
  END.
  APPLY "ENTRY" TO MAIN-BRW.
  RUN OPEN_QUERY.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
     {incl\TM-DEL.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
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
   
   RUN CHECK_TRN. 
   IF NOT AVAILABLE ORDHDR THEN DO:
      {&OPEN-QUERY-CHILD-BRW}
      hide {&list-1}.
   END.
   IF AVAILABLE ORDDET THEN ASSIGN ORDDET.Order_Libelle:SCREEN-VALUE IN FRAME MAIN-FRAME =  ORDDET.Order_Libelle.

/*   ELSE Lc_OrdStatus = HDR_CODES.ENG_FULL.*/
   RUN UPDATE_BUTTONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME ORDDET.OrdDet_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDDET.OrdDet_Status MAIN-WIN
ON HELP OF ORDDET.OrdDet_Status IN FRAME CHILD-UPDATE-FRAME /* Status */
DO:
  &SCOPED-DEFINE DESC-FIELD    FDESC_ORDDET
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDDET.OrdDet_Status MAIN-WIN
ON LEAVE OF ORDDET.OrdDet_Status IN FRAME CHILD-UPDATE-FRAME /* Status */
DO:
  &SCOPED-DEFINE TABLE-NAME        "ORDDET_STATUS"
  &SCOPED-DEFINE DESC-FIELD        FDESC_ORDDET
  &SCOPED-DEFINE DISPLAY-MSG       YES
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ORDDET.OrdDet_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDDET.OrdDet_Type MAIN-WIN
ON VALUE-CHANGED OF ORDDET.OrdDet_Type IN FRAME CHILD-UPDATE-FRAME /* Type */
DO:
  ASSIGN ORDDET.FundCode:SCREEN-VALUE = ""
         FDESC_FUND:SCREEN-VALUE = ""
         FDesc_AccCur:SCREEN-VALUE = ""
         ORDDET.OrdDet_Unit:SCREEN-VALUE = ""
         ORDDET.OrdDet_Amount:SCREEN-VALUE = "0"
         ORDDET.Acc_CurCode:SCREEN-VALUE = ""
         ORDDET.OrdDet_Perc:SCREEN-VALUE = "0".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ORDHDR.OrdHdr_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDHDR.OrdHdr_Status MAIN-WIN
ON HELP OF ORDHDR.OrdHdr_Status IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
  &SCOPED-DEFINE DESC-FIELD    FDESC_STAT
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDHDR.OrdHdr_Status MAIN-WIN
ON LEAVE OF ORDHDR.OrdHdr_Status IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
  &SCOPED-DEFINE TABLE-NAME        "ORDER_STATUS"
  &SCOPED-DEFINE DESC-FIELD        FDESC_STAT
  &SCOPED-DEFINE DISPLAY-MSG       YES
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ORDHDR.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDHDR.PIN MAIN-WIN
ON HELP OF ORDHDR.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_PIN
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\PINHELP.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDHDR.PIN MAIN-WIN
ON LEAVE OF ORDHDR.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  IF {&SELF-NAME}:SCREEN-VALUE <> "0" THEN DO:
  &SCOPED-DEFINE MULTIPLE-SEL  NO
  &SCOPED-DEFINE DESC-FIELD    FDESC_PIN
  &SCOPED-DEFINE DISPLAY-MSG   YES
  {INCL\PINLeave.i}
  &UNDEFINE MULTIPLE-SEL
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME RD_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD_Status MAIN-WIN
ON VALUE-CHANGED OF RD_Status IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LC_STATUS = {&SELF-NAME}.

   ASSIGN LC_STATHDR = "W".
   IF LC_STATUS = "C"  THEN  ASSIGN LC_STATHDR = "C".
   IF LC_STATUS = "P"  THEN  ASSIGN LC_STATHDR = "P".
   APPLY "ENTRY" TO MAIN-BRW.
   RUN OPEN_QUERY.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG_CA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG_CA MAIN-WIN
ON VALUE-CHANGED OF TG_CA IN FRAME MAIN-FRAME /* Show Current Accounts */
DO:
  ASSIGN TG_CA.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME new_order
&Scoped-define SELF-NAME TORD_ACCCUR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_ACCCUR MAIN-WIN
ON HELP OF TORD_ACCCUR IN FRAME new_order /* Cur. */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_CURDES
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\CUR_CODE.W( TRUE, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_ACCCUR MAIN-WIN
ON LEAVE OF TORD_ACCCUR IN FRAME new_order /* Cur. */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_CURDES
  &SCOPED-DEFINE DISPLAY-MSG  YES
  ASSIGN {&SELF-NAME}.
  {incl\IFHELPGO.i}
  RUN Lib\GetCYDes.p ({&SELF-NAME},{&DISPLAY-MSG} , OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1,{&DESC-FIELD}).
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  APPLY "LEAVE" TO TORD_PIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tord_acckey
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_acckey MAIN-WIN
ON ENTRY OF tord_acckey IN FRAME new_order /* A/c Key */
DO:
  if tord_acckey = "" then assign tord_acckey:screen-value = TORD_Product + "/".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_acckey MAIN-WIN
ON LEAVE OF tord_acckey IN FRAME new_order /* A/c Key */
DO:
  ASSIGN TORD_ACCKEY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TORD_DATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_DATE MAIN-WIN
ON LEAVE OF TORD_DATE IN FRAME new_order /* Order Date */
DO:
  ASSIGN {&SELF-NAME}.
  RUN Validate ("{&SELF-NAME}").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tord_feesadj
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_feesadj MAIN-WIN
ON LEAVE OF tord_feesadj IN FRAME new_order /* Adjustment Fees Rate */
DO:
   assign {&SELF-NAME}.
   if {&SELF-NAME} < 0 then do:
      message "Invalid Adjustment Rate".
      return NO-APPLY.
   end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TORD_OPAMT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_OPAMT MAIN-WIN
ON LEAVE OF TORD_OPAMT IN FRAME new_order /* Operation Amount */
DO:
    ASSIGN {&SELF-NAME}.
    Run Validate ("{&SELF-NAME}").
    APPLY "ENTRY" TO ORD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tord_opdate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_opdate MAIN-WIN
ON LEAVE OF tord_opdate IN FRAME new_order /* Operation Date */
DO:
  assign {&SELF-NAME}.
  RUN Validate ("{&SELF-NAME}").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tord_opdatfix
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_opdatfix MAIN-WIN
ON VALUE-CHANGED OF tord_opdatfix IN FRAME new_order /* Is it a Fix Date */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tord_opunits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_opunits MAIN-WIN
ON LEAVE OF tord_opunits IN FRAME new_order /* Number of Units */
DO:
    ASSIGN {&SELF-NAME}.
    Run Validate ("{&SELF-NAME}").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TORD_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_PIN MAIN-WIN
ON HELP OF TORD_PIN IN FRAME new_order /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_NAME
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\PINHELP.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_PIN MAIN-WIN
ON LEAVE OF TORD_PIN IN FRAME new_order /* PIN */
DO:
  
IF {&SELF-NAME}:SCREEN-VALUE <> "4444" THEN DO:
     MESSAGE "Invalid Pin Number!".
     assign 
{&SELF-NAME}:SCREEN-VALUE = "4444".
     return no-apply.
  END.
  &SCOPED-DEFINE MULTIPLE-SEL  NO
  &SCOPED-DEFINE DESC-FIELD    LC_NAME
  &SCOPED-DEFINE DISPLAY-MSG   YES
  {INCL\PINLeave.i}
  &UNDEFINE MULTIPLE-SEL
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TORD_prodstr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_prodstr MAIN-WIN
ON LEAVE OF TORD_prodstr IN FRAME new_order /* Seq. */
DO:
   ASSIGN {&SELF-NAME}.
   RUN Validate ("{&SELF-NAME}").
   /*IF RETURN-VALUE <> "ERROR" THEN */ RUN FILL_FUNDS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TORD_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_Product MAIN-WIN
ON HELP OF TORD_Product IN FRAME new_order /* Product Code */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_PRODDES
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\ulpProd.W( TRUE, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TORD_Product MAIN-WIN
ON LEAVE OF TORD_Product IN FRAME new_order /* Product Code */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_PRODDES
  &SCOPED-DEFINE DISPLAY-MSG  YES
  ASSIGN {&SELF-NAME}.
  {incl\IFHELPGO.i}
  RUN Validate ("{&SELF-NAME}").
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
  END.
  ELSE RUN FILL_FUNDS.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tord_switch
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_switch MAIN-WIN
ON HELP OF tord_switch IN FRAME new_order /* Switching/Sale  F/I Code */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_FundDex
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\FUND_CODE.W( TRUE,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_switch MAIN-WIN
ON LEAVE OF tord_switch IN FRAME new_order /* Switching/Sale  F/I Code */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_FundDex
  &SCOPED-DEFINE DISPLAY-MSG  YES
  ASSIGN {&SELF-NAME}.
  {incl\IFHELPGO.i}
  RUN Validate ("{&SELF-NAME}").
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG 
  
  /*** Get Balance Units For this Financial Instrument ***/
  RUN Get_FundBal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tord_trstype
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tord_trstype MAIN-WIN
ON VALUE-CHANGED OF tord_trstype IN FRAME new_order
DO:
  ASSIGN {&SELF-NAME}
         LC_trntyp = substr({&SELF-NAME},1,1).
  IF LC_trntyp = "9" THEN DO:                 /* Sale */
                                ENABLE  {&list-5} WITH FRAME new_order IN WINDOW MAIN-WIN.
                                DISABLE {&list-6} WITH FRAME new_order.
                                ENABLE TORD_OPAMT WITH FRAME new_order.
                                END.
  IF LC_trntyp = "1" THEN DO:                /* PURCHASE */
                                ENABLE  {&list-6} WITH FRAME new_order IN WINDOW MAIN-WIN.
                                DISABLE {&list-5} WITH FRAME new_order.
                                END.  
  IF LC_trntyp = "8" THEN DO:                /* SWITCHING */
                                ENABLE  {&list-5} WITH FRAME new_order IN WINDOW MAIN-WIN.
                                ENABLE  {&list-6} WITH FRAME new_order IN WINDOW MAIN-WIN.
                                END.                                  
  IF INDEX("9",LC_trntyp) = 0 then DO:
     {&OPEN-QUERY-ORD-BRW} 
  END.
  ELSE DO:
   CLOSE QUERY ORD-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TRN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME TRN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW MAIN-WIN
ON ENTRY OF TRN-BRW IN FRAME MAIN-FRAME
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TRN-BRW MAIN-WIN
ON VALUE-CHANGED OF TRN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE ORDTRN THEN DO:
      ASSIGN cFundCode = ORDTRN.FundCode
             cAccount = ORDTRN.Acc_Key 
             iPIN = ORDTRN.PIN.
/*       IF cAccount = "" THEN                                 */
/*          ASSIGN /*Bn_FundbAL:LABEL = "F/I Balance..."*/     */
/*              Bn_FundStatement:LABEL = "F/I Statement...".   */
/*       ELSE                                                  */
/*          ASSIGN /*Bn_FundbAL:LABEL = "Account Balance..."*/ */
/*              Bn_FundStatement:LABEL = "A/C Statement...".   */
   END.
   ELSE DO:
      ASSIGN cFundCode = ""
             cAccount = ""
             iPIN = 0.
             /*Bn_FundbAL:SENSITIVE = no*/
/*              Bn_FundStatement:SENSITIVE = no. */
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ORDHDR.Trns_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDHDR.Trns_Type MAIN-WIN
ON HELP OF ORDHDR.Trns_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
  &SCOPED-DEFINE DESC-FIELD    FDESC_TYPE
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDHDR.Trns_Type MAIN-WIN
ON LEAVE OF ORDHDR.Trns_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
  &SCOPED-DEFINE TABLE-NAME        "ORDTYPE_STATUS"
  &SCOPED-DEFINE DESC-FIELD        FDESC_TYPE
  &SCOPED-DEFINE DISPLAY-MSG       YES
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

ASSIGN /*CHILD-BRW:NUM-LOCKED-COLUMNS = 1*/
       LL_CanDoIt = GL_Develop
       TORD_DATE = TODAY
       TORD_OPDATE = TODAY.

IF NOT GL_DEVELOP THEN DO:
   ASSIGN CB_QUERY:LIST-ITEMS = "<< Select >>" + "," + "Processed Orders..."
          RD_Status:RADIO-BUTTONS = "Waiting,W,Processed,P,Cancelled,C".
END.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{Insur\Funds\Order.msc}            /* MAIN  Table SPECIAL Order - Void file */
{Insur\Funds\Order.csc}            /* CHILD Table SPECIAL Order Detail - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ADDNEWORD MAIN-WIN 
PROCEDURE ADDNEWORD :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
 MAIN-NEWORD:
 DO WITH FRAME NEW-ORD
         ON ERROR   UNDO, LEAVE
         ON END-KEY UNDO, LEAVE:

    HIDE FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
    VIEW FRAME new_order  IN WINDOW MAIN-WIN.
    ENABLE {&list-4} WITH FRAME new_order IN WINDOW MAIN-WIN.
 
    ASSIGN LL_LOOP = TRUE.

    MAIN-NEWORD-LOOP:
    REPEAT WHILE LL_LOOP
           ON ERROR   UNDO MAIN-NEWORD-LOOP, LEAVE MAIN-NEWORD
           ON END-KEY UNDO MAIN-NEWORD-LOOP, LEAVE MAIN-NEWORD:
           
           WAIT-FOR "CHOOSE" OF B_OK_ORD IN FRAME new_order
                 OR "CHOOSE" OF B_Cancel_ORD IN FRAME new_order.
    END.
 END.

 HIDE FRAME new_order   IN WINDOW MAIN-WIN.
 VIEW FRAME MAIN-FRAME  IN WINDOW MAIN-WIN.
 run open_query.
/* {&OPEN-QUERY-MAIN-BRW}*/
 /*REPOSITION MAIN-BRW TO RECID MAIN-REC.*/
 APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE call-query MAIN-WIN 
PROCEDURE call-query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF CB_QUERY = "A\C Statement..." OR CB_QUERY = "F\I Statement..." THEN DO:
    RUN FundStatement.
END.
ELSE DO:
    ASSIGN Main-win:VISIBLE = no.
    CASE CB_QUERY:
        WHEN "Query Forex..." THEN DO:
            Run Insur\Funds\Processfrx_qry.w.
        END.
        WHEN "A\C Query..." THEN DO:
            Run Insur\Funds\FUNDQUERY.w.
        END.
        WHEN "A\C Transactions..." THEN DO:
            IF iPIN <> 0 THEN 
               RUN insur\funds\ulptrans.w (iPIN, entry(1,cAccount,"/"), int(entry(2,cAccount,"/")),"").
        END.
        WHEN "Transactions..." THEN DO:
            RUN insur\funds\ulptrans.w (0, "", 0,"").
        END.
        /*WHEN "Placed Order..." THEN DO:*/
        WHEN "Processed Orders..." THEN DO:
            RUN INSUR\FUNDS\PlcOrd_Qry.W.
        END.
    END CASE.
    ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
           MAIN-WIN:VISIBLE = yes.
    RUN OPEN_QUERY.
    APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
    RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CALL-W MAIN-WIN 
PROCEDURE CALL-W :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN Main-win:VISIBLE = no.
CASE CB_Operation:
    WHEN "Process Forex..." THEN DO:
        Run Insur\Funds\Processfrx.w.
    END.
    WHEN "Process G\F Orders..." THEN DO:
        RUN Insur\Funds\GnrlFndQry.w.
    END.
    WHEN "Process Fund Orders..." THEN DO:
        Run Insur\Funds\Process_Orders.w.
    END.
    WHEN "Confirm Orders..." THEN DO:
        Run Insur\Funds\confirm_Orders.w.
    END.
    WHEN "Process G\F Acctg..." THEN DO:
        RUN Insur\Funds\Process_GFActgMvt.w.
    END.
END CASE.
ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
       MAIN-WIN:VISIBLE = yes.
RUN OPEN_QUERY.
APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHECK_TRN MAIN-WIN 
PROCEDURE CHECK_TRN :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   if available orddet AND ORDDET.OrdDet_Status = "P" then do:
      {&OPEN-QUERY-TRN-BRW}
      VIEW TRN-BRW.
   end.
   ELSE HIDE TRN-BRW.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHK-SECURITY MAIN-WIN 
PROCEDURE CHK-SECURITY :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  /*
  IF GL_Develop
  THEN LL_CanDoIt = yes.
  ELSE DO:
     LL_CanDoIt = yes.
     IF NOT TABLES.Modifiable OR
        (GI_UserLevel < TABLES.User_Level) OR
        NOT CAN-DO(TABLES.Users, GC_UserID) THEN
        LL_CanDoIt = no.
     ELSE DO:
        IF NOT CAN-DO(TABLES.Units, GC_UserDept) THEN DO:
           LL_CanDoIt = no.
           IF GC_UserUnits = "*"  THEN
              LL_CanDoIt = yes.
           ELSE DO:
              IF GC_UserUnits <> "" THEN 
                 CHECK-DEPTS:
                 DO LI_Work = 1 TO NUM-ENTRIES(GC_UserUnits):
                    LC_Work = ENTRY(LI_Work, GC_UserUnits).
                    IF CAN-DO(TABLES.Units, LC_Work) THEN DO:
                       LL_CanDoIt = yes.
                       LEAVE CHECK-DEPTS.
                    END.
                 END.
           END.
        END.
     END.
  END.
  */
  /*
  MESSAGE "After:" SKIP(1)
          "UserID:" GC_UserID SKIP
          "-Level:" GI_UserLevel SKIP
          "-Dept.:" GC_UserDept  SKIP
          "-Units:" GC_UserUnits SKIP
          "Develp?" GL_Develop   SKIP
          "Admini?" GL_Admin     SKIP(1)
          "Tbl-Lvl:" TABLES.User_Level SKIP
          "T-Users:" TABLES.Users SKIP
          "T-Units:" TABLES.Units SKIP(1)
          "CanDoIt?" LL_CanDoIt. */
  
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
  DISPLAY FDesc_DType FDesc_DPin FDesc_DCur FDesc_Fund FDesc_AccCur FDesc_OrdDet 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ORDDET THEN 
    DISPLAY ORDDET.ALT_Acc_Key ORDDET.Order_Seq ORDDET.OrdDet_SDate 
          ORDDET.OrdDet_Type ORDDET.FundCode ORDDET.OrdDet_Unit 
          ORDDET.Acc_CurCode ORDDET.OrdDet_Amount ORDDET.OrdDet_Perc 
          ORDDET.Order_Libelle ORDDET.OrdDet_Status ORDDET.MinTrnDate 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ORDHDR THEN 
    DISPLAY ORDHDR.Fiscal_Year ORDHDR.Station_No ORDHDR.Order_No ORDHDR.Trns_Type 
          ORDHDR.PIN ORDHDR.Acc_Key ORDHDR.ACC_CurCode 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDDET.ALT_Acc_Key ORDDET.OrdDet_Type ORDDET.FundCode 
         ORDDET.OrdDet_Unit ORDDET.Acc_CurCode ORDDET.OrdDet_Amount 
         ORDDET.OrdDet_Perc ORDDET.Order_Libelle ORDDET.OrdDet_Status 
         B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY RD_Status LC_Product LI_POLN CB_Operation CB_QUERY TG_CA 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ORDDET THEN 
    DISPLAY ORDDET.Order_Libelle 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-149 RECT-150 RECT-151 B_Open B_Add B_Edit B_Delete B_ORDER 
         B_Reports B_HELP Btn_Done RD_Status LC_Product LI_POLN MAIN-BRW B_GO 
         CB_Operation B_GO-2 CB_QUERY TG_CA CHILD-BRW TRN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY FDesc_Type FDesc_Pin FDesc_Cur FDesc_Stat 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ORDHDR THEN 
    DISPLAY ORDHDR.Order_No ORDHDR.Fiscal_Year ORDHDR.Station_No ORDHDR.Trns_Type 
          ORDHDR.Order_Date ORDHDR.PIN ORDHDR.Acc_Key ORDHDR.ACC_CurCode 
          ORDHDR.ReferCode ORDHDR.OrdHdr_Status ORDHDR.SerialNo 
          ORDHDR.OrdHdr_SDate 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-1 RECT-24 RECT-25 RECT-26 ORDHDR.Trns_Type ORDHDR.PIN 
         ORDHDR.Acc_Key ORDHDR.ACC_CurCode ORDHDR.ReferCode 
         ORDHDR.OrdHdr_Status ORDHDR.SerialNo B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY TORD_DATE TORD_Product TORD_prodstr lc_proddes tord_acckey TORD_ACCCUR 
          lc_curdes TORD_PIN lc_name tord_trstype tord_opdate tord_opdatfix 
          tord_feesadj tord_switch lc_funddex tord_opunits TORD_OPAMT 
      WITH FRAME new_order IN WINDOW MAIN-WIN.
  ENABLE TORD_DATE TORD_Product tord_acckey TORD_ACCCUR TORD_PIN tord_trstype 
         tord_opdate tord_opdatfix ORD-BRW B_OK_ORD B_Cancel_ORD RECT-144 
         RECT-145 RECT-147 RECT-148 RECT-4 
      WITH FRAME new_order IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-new_order}
  FRAME new_order:SENSITIVE = NO.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-WIN 
PROCEDURE ErrorMsg :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 {incl\ErrorMsg.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_FUNDS MAIN-WIN 
PROCEDURE FILL_FUNDS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
Def Var Lc_fdes as char no-undo.
FIND FIRST T-PRODFUND NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-PRODFUND THEN CREATE T-PRODFUND.

IF TORD_Product <> "" THEN DO:
    IF T-PRODFUND.Product <> TORD_Product OR T-PRODFUND.Str_No <> TORD_prodstr THEN DO:
        FOR EACH T-PRODFUND:
            DELETE T-PRODFUND.
        END.
        FOR EACH PRODFUND WHERE PRODFUND.Product = TORD_Product AND 
                                PRODFUND.Str_No  = TORD_prodstr NO-LOCK,
            EACH FUNDS WHERE FUNDS.FundCode = PRODFUND.FundCode AND
                             FUNDS.FundType <> "3" NO-LOCK:
            
            /*RUN LIB\GETFDDES.P (PRODFUND.FundCode,FALSE,OUTPUT Lc_fdes).*/
            
            ASSIGN Lc_fdes = FUNDS.FundDesc.
            
            CREATE T-PRODFUND.
            BUFFER-COPY PRODFUND TO T-PRODFUND
                        ASSIGN T-PRODFUND.ComFees = 0
                               T-PRODFUND.BidFees = ENTRY(1,Lc_fdes).
            release t-prodfund.                   
    
        END.
    END.
end.
else do:
        FOR EACH T-PRODFUND:
            DELETE T-PRODFUND.
        END.
        FOR EACH FUNDS WHERE FUNDS.FundType <> "3" AND FUNDS.StatusCode = ""  NO-LOCK:
    
            Lc_fdes = FUNDS.FundDesc.
            
            CREATE T-PRODFUND.
            ASSIGN T-PRODFUND.ComFees = 0
                   T-PRODFUND.BidFees = ENTRY(1,Lc_fdes)
                   T-PRODFUND.FUNDCODE = FUNDS.FUNDCODE.
            release t-prodfund.                   
    
        END.

end.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE fill_placeorder MAIN-WIN 
PROCEDURE fill_placeorder :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
def var Lc_trnstyp as char no-undo.
DEF VAR LD_AMT AS DEC NO-UNDO.
DEF VAR Ld_FeesAmt AS DEC NO-UNDO.
DEF VAR Ld_feescom AS DEC NO-UNDO.
DEF VAR Lc_feesstruc AS CHAR NO-UNDO.

/*Assign Lc_trnstyp = substr(TORD_TRSTYPE,1,1).
 * IF TORD_TRSTYPE = "SWITCHING" THEN Lc_trnstyp = "W".*/

FOR EACH Placeorder:
    DELETE Placeorder.
END.
DO:
  IF LC_trntyp = "1" THEN DO:
         RUN INSUR\PROD\ALPGETSTR.P (TORD_PRODUCT,TORD_PRODSTR,"RegularPrmFees",TORD_ACCCUR,output Lc_feesstruc).
        if return-value <> "" THEN ASSIGN Lc_feesstruc = "".
        ASSIGN LD_FEESAMT = 0.
        RUN INSUR\COMPUTEDRGFEES.P (TORD_OPAMT,TORD_FEESADJ,Lc_feesstruc,2,OUTPUT Ld_FeesAmt,OUTPUT Ld_feescom).
        IF RETURN-VALUE <> "" or Ld_FeesAmt >= TORD_OPAMT THEN DO:
           message "Invalid Premium <= Fees Amount".
           return "error". 
        end.
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TORD_DATE
               Placeorder.PLORD_ACCKEY       = TORD_ACCKEY
               Placeorder.PLORD_ACCCUR       = TORD_ACCCUR
               Placeorder.PLORD_PIN          = INTEGER(TORD_PIN)
               Placeorder.PLORD_PRODUCT      = TORD_PRODUCT
               Placeorder.PLORD_PRODSTR      = TORD_PRODSTR
               Placeorder.PLORD_TRNSTYP      = LC_trntyp
               Placeorder.PLORD_DETTRNSACT   = "P"
               Placeorder.PLORD_LIBELE       = "Premium Settlement"
               Placeorder.PLORD_OPDATE       = TORD_OPDATE
               Placeorder.PLORD_OPDATEFIX    = "Y"
               Placeorder.PLORD_AMOUNT       = TORD_OPAMT
               Placeorder.PLORD_AMTCUR       = TORD_ACCCUR
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = 0
               Placeorder.PLORD_FUNDS        = "#IA#"
               Placeorder.PLORD_FUNDPCT      = "100|".
        
        IF Ld_FeesAmt > 0 THEN DO:
            Create Placeorder.
            Assign Placeorder.PLORD_DATE         = TORD_DATE
                   Placeorder.PLORD_ACCKEY       = TORD_ACCKEY
                   Placeorder.PLORD_ACCCUR       = TORD_ACCCUR
                   Placeorder.PLORD_ALT_ACCKEY   = "#FA_SETL#"
                   Placeorder.PLORD_PIN          = INTEGER(TORD_PIN)
                   Placeorder.PLORD_PRODUCT      = "" /*TORD_PRODUCT*/
                   Placeorder.PLORD_PRODSTR      = 0 /*TORD_PRODSTR*/
                   Placeorder.PLORD_TRNSTYP      = LC_TRNTYP
                   Placeorder.PLORD_DETTRNSACT   = "S"
                   Placeorder.PLORD_LIBELE       = "Fees on Premium Settlement"
                   Placeorder.PLORD_OPDATE       = TORD_OPDATE
                   Placeorder.PLORD_OPDATEFIX    = "Y"
                   Placeorder.PLORD_AMOUNT       = Ld_FeesAmt
                   Placeorder.PLORD_AMTCUR       = TORD_ACCCUR
                   Placeorder.PLORD_UNITS        = 0
                   Placeorder.PLORD_FEESADJ      = Ld_feescom
                   Placeorder.PLORD_FUNDS        = "#IA#"
                   Placeorder.PLORD_FUNDPCT      = "100|"
                   PLACEORDER.PLORD_FISCAL       = "SAME".
        END.       
        ASSIGN LD_AMT = TORD_OPAMT - Ld_FeesAmt.
 
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TORD_DATE
               Placeorder.PLORD_ACCKEY       = TORD_ACCKEY
               Placeorder.PLORD_ACCCUR       = TORD_ACCCUR
               Placeorder.PLORD_PIN          = INTEGER(TORD_PIN)
               Placeorder.PLORD_PRODUCT      = TORD_PRODUCT
               Placeorder.PLORD_PRODSTR      = TORD_PRODSTR
               Placeorder.PLORD_TRNSTYP      = LC_TRNTYP
               Placeorder.PLORD_DETTRNSACT   = "P"
               Placeorder.PLORD_LIBELE       = "" /* TORD_LIBELE*/
               Placeorder.PLORD_OPDATE       = TORD_OPDATE
               Placeorder.PLORD_OPDATEFIX    = (IF TORD_OPDATFIX THEN "Y" ELSE "N")
               Placeorder.PLORD_AMOUNT       = LD_AMT
               Placeorder.PLORD_AMTCUR       = TORD_ACCCUR
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = TORD_FEESADJ
               Placeorder.PLORD_FUNDS        = ""
               Placeorder.PLORD_FUNDPCT      = ""
               PLACEORDER.PLORD_FISCAL       = "SAME".

        FOR EACH T-PRODFUND:
          IF DECIMAL(T-PRODFUND.ComFees) > 0 THEN DO:
             ASSIGN Placeorder.PLORD_FUNDS= Placeorder.PLORD_FUNDS + "|" + T-PRODFUND.Fundcode
                    Placeorder.PLORD_FUNDPCT  = Placeorder.PLORD_FUNDPCT + "|" + STRING(T-PRODFUND.ComFees,"999.99").
          END.                
        END.
        ASSIGN Placeorder.PLORD_FUNDS    = SUBSTR(Placeorder.PLORD_FUNDS,2)
               Placeorder.PLORD_FUNDPCT  = SUBSTR(Placeorder.PLORD_FUNDPCT,2).

  END.
  IF INDEX("89",LC_trntyp) > 0 /* AND TORD_OPUNITS > 0 */ THEN DO:
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TORD_DATE
               Placeorder.PLORD_ACCKEY       = TORD_ACCKEY
               Placeorder.PLORD_ACCCUR       = TORD_ACCCUR
               Placeorder.PLORD_PIN          = INTEGER(TORD_PIN)
               Placeorder.PLORD_PRODUCT      = TORD_PRODUCT
               Placeorder.PLORD_PRODSTR      = TORD_PRODSTR
               Placeorder.PLORD_TRNSTYP      = LC_TRNTYP
               Placeorder.PLORD_DETTRNSACT   = "S"
               Placeorder.PLORD_LIBELE       = "" /*TORD_LIBELE*/
               Placeorder.PLORD_OPDATE       = TORD_OPDATE
               Placeorder.PLORD_OPDATEFIX    = (IF TORD_OPDATFIX THEN "Y" ELSE "N")
               Placeorder.PLORD_AMOUNT       = (IF TORD_OPUNITS = 0 THEN Tord_opamt ELSE 0)
               Placeorder.PLORD_AMTCUR       = TORD_ACCCUR
               Placeorder.PLORD_UNITS        = TORD_OPUNITS
               Placeorder.PLORD_FEESADJ      = tord_feesadj
               Placeorder.PLORD_FUNDS        = TORD_SWITCH
               Placeorder.PLORD_FUNDPCT      = "100|"
               PLACEORDER.PLORD_FISCAL       = "".
  END.
  IF LC_trntyp = "8" THEN DO:

        FIND FUNDS WHERE FUNDS.FundCode = TORD_SWITCH NO-LOCK NO-ERROR.
        IF NOT AVAILABLE FUNDS THEN DO:
           MESSAGE "Could not Find Fund code: " + TORD_SWITCH.
           RETURN "ERROR".            
        END.
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TORD_DATE
               Placeorder.PLORD_ACCKEY       = TORD_ACCKEY
               Placeorder.PLORD_ACCCUR       = TORD_ACCCUR
               Placeorder.PLORD_PIN          = INTEGER(TORD_PIN)
               Placeorder.PLORD_PRODUCT      = TORD_PRODUCT
               Placeorder.PLORD_PRODSTR      = TORD_PRODSTR
               Placeorder.PLORD_TRNSTYP      = LC_TRNTYP
               Placeorder.PLORD_DETTRNSACT   = "P"
               Placeorder.PLORD_LIBELE       = "" /*TORD_LIBELE*/
               Placeorder.PLORD_OPDATE       = TORD_OPDATE
               Placeorder.PLORD_OPDATEFIX    = (IF TORD_OPDATFIX THEN "Y" ELSE "N")
               Placeorder.PLORD_AMOUNT       = 0
               Placeorder.PLORD_AMTCUR       = FUNDS.CUR_CODE
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = tord_feesadj
               Placeorder.PLORD_FUNDS        = ""
               Placeorder.PLORD_FUNDPCT      = ""
               PLACEORDER.PLORD_FISCAL       = "SAME".

        FOR EACH T-PRODFUND:
          IF DECIMAL(T-PRODFUND.ComFees) > 0 THEN DO:
             ASSIGN Placeorder.PLORD_FUNDS= Placeorder.PLORD_FUNDS + "|" + T-PRODFUND.Fundcode
                    Placeorder.PLORD_FUNDPCT  = Placeorder.PLORD_FUNDPCT + "|" + STRING(T-PRODFUND.ComFees,"999.99").
          END.                
        END.
        ASSIGN Placeorder.PLORD_FUNDS    = SUBSTR(Placeorder.PLORD_FUNDS,2)
               Placeorder.PLORD_FUNDPCT  = SUBSTR(Placeorder.PLORD_FUNDPCT,2).

  END.

  
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fundbalance MAIN-WIN 
PROCEDURE Fundbalance :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   IF cFundCode = "" THEN RETURN "".
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDbal.w (iPIN,cAccount,cFundCode).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FundStatement MAIN-WIN 
PROCEDURE FundStatement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
def var ld_sdate as date no-undo.
DO WITH FRAME MAIN-FRAME:
   IF cFundCode = "" THEN RETURN "".
   ld_sdate = DATE(MONTH(TODAY),1, YEAR(TODAY)).
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (iPIN,cAccount,cFundcode, LD_sDate).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_FundBal MAIN-WIN 
PROCEDURE Get_FundBal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_SALUNIT AS DEC NO-UNDO.
FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = string(Year(TORD_OpDate),"9999")
               AND FUNDBAL.Pin         = TORD_Pin     
               AND FUNDBAL.Acc_Key     = TORD_AccKey
               AND FUNDBAL.FundCode    = TORD_Switch    NO-LOCK NO-ERROR.
IF AVAILABLE FUNDBAL THEN DO:
   ASSIGN LD_SALUNIT = FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14].
END.  
ELSE ASSIGN LD_SALUNIT = 0.             
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_Seq MAIN-WIN 
PROCEDURE Get_Seq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_PRODUCT AS CHAR.
DEF INPUT PARAMETER PI_STR     AS INT.

DO WITH FRAME NEW_ORDER:
    FIND FIRST ALPSTR WHERE ALPSTR.Product = PC_Product
                        AND ALPSTR.Str_no  = PI_Str     NO-LOCK NO-ERROR.
    IF AVAILABLE ALPSTR THEN DO:
       ASSIGN TORD_Prodstr:SCREEN-VALUE = STRING(ALPSTR.Str_No,">>>9")
              TORD_Prodstr.
    END.          
    ELSE DO:
       FIND LAST ALPSTR WHERE ALPSTR.Product = PC_Product NO-LOCK NO-ERROR.
       IF AVAILABLE ALPSTR THEN DO:
          ASSIGN TORD_Prodstr:SCREEN-VALUE = STRING(ALPSTR.Str_No,">>>9")
                 TORD_Prodstr.
       END.
       ELSE  DO:
          MESSAGE " Strategy Sequence For This Product Does Not Exist".
          RETURN "ERROR".
       END.
    END.   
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
do with frame main-frame: 
  /* if LC_FOCUS <> "X" then do:*/
      &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
      &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i
      {incl\TM-IPOQr.i}
      &UNDEFINE MAIN-OTHER-INDEXES
      &UNDEFINE CHILD-OTHER-INDEXES
/*   end.
   else do:
        IF LC_STATUS = "L" THEN DO:
            HIDE MAIN-BRW.
            view BRW-PLACED.
           {&OPEN-QUERY-BRW-PLACED}
           apply "entry" to brw-placed.
         END.
         ELSE DO:
            HIDE BRW-PLACED.
            view MAIN-BRW.
            {&OPEN-QUERY-MAIN-BRW}
            apply "entry" to main-brw.
         END.
   end.*/

end.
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
  
  ASSIGN B_Add:SENSITIVE    =  (B_Add:SENSITIVE    AND GL_DEVELOP)
         B_Delete:SENSITIVE =  (B_Delete:SENSITIVE AND GL_DEVELOP)
         B_Edit:SENSITIVE   =  (B_Edit:SENSITIVE   AND GL_DEVELOP)
         B_Open:SENSITIVE   =  (B_Open:SENSITIVE   AND GL_DEVELOP)
         B_GO:SENSITIVE     =  ( CB_Operation <> "<< Select >>")
         B_GO-2:SENSITIVE   =  ( CB_QUERY     <> "<< Select >>").
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) OR
     (LC_FOCUS = "C" AND CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-WIN 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_OBJECT AS CHAR  NO-UNDO.
Define Var LC_return  as char no-undo.
Define Var LD_fundpct as dec  no-undo.
ASSIGN Lc_return = "".
DO WITH FRAME new_order:
    IF PC_OBJECT = "" OR PC_OBJECT = "Tord_Date" THEN DO:
       IF Tord_Date < TODAY - 7 THEN DO:
          MESSAGE "Invalid Order Date!".
          Lc_return = "ERROR".
       END.
    END.
    
    IF PC_OBJECT = "" OR PC_OBJECT = "Tord_Product" THEN DO:
       Tord_Prodstr = 0.
       RUN Lib\GetProd.p (Tord_Product,no , OUTPUT LC_PRODDES).
       assign LC_PRODDES:SCREEN-VALUE = ENTRY(1,LC_PRODDES)
              LC_PRODDES.
       IF Tord_Product = "" OR RETURN-VALUE = "ERROR" THEN do:
          MESSAGE "Invalid Product Code!".   
          /*Lc_return = "ERROR".*/
       END.
       else do:
          RUN Get_Seq (TORD_Product,Tord_Prodstr).
          IF RETURN-VALUE = "ERROR" THEN do:
             MESSAGE "Invalid Product Strategy Sequence!".   
          END.
       end.
    END.
    
 /*   IF PC_OBJECT = "" OR PC_OBJECT = "Tord_Prodstr" THEN DO:
 *        RUN Get_Seq (TORD_Product,Tord_Prodstr).
 *        IF RETURN-VALUE = "ERROR" THEN do:
 *           MESSAGE "Invalid Product Strategy Sequence!".   
 *           /*Lc_return = "ERROR".*/
 *        END.
 *     END.*/
    
    IF PC_OBJECT = "" OR PC_OBJECT = "Tord_Opdate" THEN DO:
       IF Tord_Opdate < TODAY - 30 OR
          Tord_Opdate > TODAY + 30 THEN do:
          MESSAGE "Invalid Operation Date !".      
          Lc_return = "ERROR".
       END.
    END.

/*    IF TORD_TRSTYPE <> "PURCHASE" THEN DO:*/

    IF INDEX("1",LC_trntyp) = 0 THEN DO:
        IF PC_OBJECT = "" OR PC_OBJECT = "Tord_Switch" THEN DO:
           RUN Lib\GetFDDes.p (Tord_Switch,NO , OUTPUT LC_FundDex).
           ASSIGN LC_FundDex:SCREEN-VALUE = ENTRY(1,LC_FundDex)
                  LC_FundDex.
           IF Tord_Switch = "" OR RETURN-VALUE = "ERROR" THEN do:
              MESSAGE "Invalid Fund Code!".   
              Lc_return = "ERROR".
           END.
        END.
        IF PC_OBJECT = "" OR PC_OBJECT = "Tord_opunits" THEN DO:
           IF Tord_opunits < 0 THEN DO:
              MESSAGE "Invalid Number of units!".
              Lc_return = "ERROR".
           END.
        END.
        IF PC_OBJECT = "" OR PC_OBJECT = "Tord_opamt" THEN DO:
           IF Tord_opamt <= 0 AND Tord_opunits = 0 THEN DO:
              MESSAGE "Invalid Amount !".
              Lc_return = "ERROR".
           END.
        END.   
    END.
    ELSE DO:
        IF PC_OBJECT = "" OR PC_OBJECT = "Tord_opamt" THEN DO:
           IF Tord_opamt <= 0 THEN DO:
              MESSAGE "Invalid Amount !".
              Lc_return = "ERROR".
           END.
        END.   
    END.

/*    IF TORD_TRSTYPE <> "SALE" THEN DO:*/
    IF INDEX("9",LC_trntyp) = 0 THEN DO:
       IF PC_OBJECT = "" OR PC_OBJECT = "ORD_BRW" THEN DO:
          LD_fundpct = 0.
          FOR EACH T-PRODFUND NO-LOCK:
              LD_fundpct = LD_fundpct + t-prodfund.comfees.
          end.
          IF LD_fundpct <> 100 THEN DO:
             MESSAGE "Total Percentage must be equal to 100 !".
             Lc_return = "ERROR".
          END.
       END. 
    END.
    FIND FIRST ORDHDR WHERE ORDHDR.PIN      = TORD_PIN  AND 
                            ORDHDR.Acc_Key  = tord_acckey NO-LOCK NO-ERROR.
    IF AVAILABLE ORDHDR AND TORD_ACCCUR <> ORDHDR.Acc_CurCode THEN DO:
      MESSAGE "Invalid Currency for this Account! Currency should be: " + ORDHDR.Acc_CurCode.
      Lc_return = "ERROR".    
    END.
END.    
RETURN Lc_return.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

