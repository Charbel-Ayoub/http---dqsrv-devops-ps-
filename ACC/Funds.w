&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  Acc\Funds.w
      PURPOSE:  Funds Table
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Jocelyne Roukoz
      CREATED:  November 15, 2001
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           FUNDS

&SCOPED-DEFINE MAIN-TABLE       FUNDS
&SCOPED-DEFINE MAIN-KEY         FUNDS.FUNDCODE
&SCOPED-DEFINE MAIN-LOG         FUNDS.FUNDCODE + "-" + FUNDS.FUNDDESC
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK,EACH CURRENCY OF FUNDS
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     {&MAIN-KEY}  FDESC_STAT FAccDesc cLegalFormDesc cClassDesc FUNDS.CreatedOn
&SCOPED-DEFINE MKL              FUNDS.FUNDCODE
&SCOPED-DEFINE M-DEL-MSG        "Financial Instrument: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          FUNDS.FUNDDesc
&SCOPED-DEFINE MANDATORY-LIST   FUNDS.FUNDCODE FUNDS.FUNDDesc 
&SCOPED-DEFINE CAPS-LIST        FUNDS.FUNDCODE
&SCOPED-DEFINE RETURN-LIST      FUNDS.LOCALFUND,FUNDS.FUNDTYPE,FUNDS.ALLOWSHORT
&SCOPED-DEFINE BUTTONS-2        Btn_EndBidFees Btn_BidFees Btn_AskFees Btn_fdetail /* Btn_SwitchingFees */
&SCOPED-DEFINE BUT2-LIST        Btn_EndBidFees,Btn_BidFees,Btn_AskFees,Btn_fdetail /* ,Btn_SwitchingFees */
&SCOPED-DEFINE MAIN-VALIDATE    Acc\Funds.vld

/* DQ-CHANGE -  DELETE THE NEXT LINE IF YOUR PROGRAM MAINTAINS ONE TABLE ONLY */

/* &SCOPED-DEFINE CHILD-TABLE       */

&IF DEFINED(CHILD-TABLE) &THEN
    &SCOPED-DEFINE SUB-MODULE       
    &SCOPED-DEFINE CHILD-RELKEY     
    &SCOPED-DEFINE CHILD-KEY        
    &SCOPED-DEFINE CHILD-WHERE      
    &SCOPED-DEFINE CHILD-BY-1       
    &SCOPED-DEFINE CHILD-BY-2       
    &SCOPED-DEFINE CHILD-ADD-ONE    
    /* &SCOPED-DEFINE CHILD-DISPLAY    */
&ENDIF

/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "F/I Code,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_Months   AS CHAR  NO-UNDO.
DEF VAR LC_WeekDays AS CHAR  NO-UNDO.
DEF VAR LC_Diff     AS CHAR  NO-UNDO.
DEF VAR LC_Day      AS CHAR  NO-UNDO.
DEF VAR LC_NextYear AS CHAR  NO-UNDO.
DEF VAR LC_STAT     AS CHAR  NO-UNDO.

DEF VAR LC_Fiscal   LIKE FUNDRATE.RateYear.
DEF VAR LD_Start    AS DATE  NO-UNDO.
DEF VAR LI_Month    AS INT   NO-UNDO.
DEF VAR LD_Diff     AS DEC   NO-UNDO.
DEF VAR LL_UPDATE   AS LOG   NO-UNDO.
DEF VAR LL_NextYear AS LOG   NO-UNDO.
DEF VAR LL_fiscal   AS LOG   NO-UNDO.
DEF VAR dPriceVarTolerance AS DEC  NO-UNDO.
DEF VAR LC_tblname  AS CHAR            NO-UNDO.  
DEF VAR LD_WNMLRate AS DEC  DECIMALS 7 NO-UNDO.
DEF VAR LD_WBIDRate AS DEC  DECIMALS 7 NO-UNDO.
DEF VAR LD_WASKRate AS DEC  DECIMALS 7 NO-UNDO.
DEF VAR ll_old      AS LOG  NO-UNDO.

DEF VAR LL_UsedFund   AS LOG NO-UNDO.
DEF VAR LL_EnterRates AS LOG NO-UNDO.

DEF VAR cFundType AS CHAR INIT "0" NO-UNDO.
DEF VAR iCBMonth  AS INT NO-UNDO.

DEF TEMP-TABLE T-RATES NO-UNDO
    FIELD T-Week AS INT  FORMAT "9"
    
FIELD T-Date AS DATE FORMAT "99/99/9999"
    FIELD T-Day  AS CHAR FORMAT "X(13)"
    FIELD T-NMLRate AS DEC DECIMALS 7 FORMAT ">>>,>>9.9999<<"
    FIELD T-ASKRate AS DEC DECIMALS 7 FORMAT ">>>,>>9.9999<<"
    FIELD T-BIDRate AS DEC DECIMALS 7 FORMAT ">>>,>>9.9999<<"
    FIELD T-Diff    AS DEC DECIMALS 7 FORMAT ">>>,>>9.9999<<"
    FIELD T-Keyed   AS LOG FORMAT "yes/"
    INDEX T-RATES T-Day DESCENDING.

RUN lib\FillCBox.p("Months",   INPUT-OUTPUT LC_Months,   GC_APPLANG).
RUN lib\FillCBox.p("WeekDays", INPUT-OUTPUT LC_WeekDays, GC_APPLANG).

ASSIGN LL_UPDATE   = NO
       LC_WeekDays = ENTRY(1,LC_WeekDays,"|").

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
&Scoped-define INTERNAL-TABLES FUNDS CURRENCY T-RATES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW FUNDS.FundCode FUNDS.FundDesc ~
CURRENCY.Cur_Short FUNDS.LocalFund 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH FUNDS NO-LOCK, ~
      EACH CURRENCY OF FUNDS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FUNDS NO-LOCK, ~
      EACH CURRENCY OF FUNDS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FUNDS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FUNDS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for BROWSE RATES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RATES-BRW /* T-RATES.T-Week */ T-RATES.T-Day T-RATES.T-Keyed T-RATES.T-NMLRate T-RATES.T-BIDRate T-RATES.T-ASKRate T-RATES.T-Date   
&Scoped-define ENABLED-FIELDS-IN-QUERY-RATES-BRW   
&Scoped-define SELF-NAME RATES-BRW
&Scoped-define QUERY-STRING-RATES-BRW FOR EACH T-RATES NO-LOCK
&Scoped-define OPEN-QUERY-RATES-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-RATES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RATES-BRW T-RATES
&Scoped-define FIRST-TABLE-IN-QUERY-RATES-BRW T-RATES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done CB_Show BN_Prev_Year BN_Next_Year MAIN-BRW ~
Bn_CYCalendar CB_Months RATES-BRW Btn_ViewFile LD_NMLRate LD_BidRate ~
LD_AskRate Btn_Rates cSource Bn_Interest Bn_Slpit Bn_Merge Bn_Retire ~
Bn_UsedIn Bn_PlaceOrder Bn_FundbAL Bn_FundStatement 
&Scoped-Define DISPLAYED-FIELDS FUNDS.Last_Update FUNDS.User_No 
&Scoped-define DISPLAYED-TABLES FUNDS
&Scoped-define FIRST-DISPLAYED-TABLE FUNDS
&Scoped-Define DISPLAYED-OBJECTS CB_Show LD_Today CB_Months LC_Year ~
LD_NMLRate LD_BidRate LD_AskRate cSource ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_Today LC_Year LD_NMLRate LD_BidRate LD_AskRate ~
ORDER-FILL FUNDS.Last_Update FUNDS.User_No 
&Scoped-define List-2 FUNDS.LoanAccount FUNDS.FundDesc FUNDS.FundType ~
FUNDS.OffFundCode FUNDS.ShortDesc FUNDS.LegalForm FUNDS.FundClass ~
FUNDS.DescFileName FUNDS.LocalFund FUNDS.AllowShort FUNDS.LiquidStock ~
FUNDS.Fund_Ac_Type FUNDS.FirstOffering FUNDS.Cur_Code FUNDS.CalCode ~
FUNDS.FundSrcPIN FUNDS.FundSrcPINSeq FUNDS.PreAnnounced FUNDS.PlaceByAmt ~
FUNDS.EntMinBidUnits FUNDS.EntMinBidValue LL_EntBidFees FUNDS.MaxFraction ~
FUNDS.OfferCoefficient FUNDS.MinAskUnits FUNDS.MinAskValue LL_AskFees ~
FUNDS.MinBidUnits FUNDS.MinBidValue LL_BidFees FUNDS.ComputeRates ~
FUNDS.ASKRatio FUNDS.BIDRatio FUNDS.MaxRateDiff FUNDS.MaxAskBidSpread ~
FUNDS.DealingFrq FUNDS.DealingDays FUNDS.DealingMonth FUNDS.StatusCode ~
FUNDS.Low_Rate FUNDS.Mod_Rate FUNDS.Hgh_Rate FUNDS.Tax_Rate LL_fdetail ~
FUNDS.BaseOnDividend 
&Scoped-define List-5 FUNDS.OffFundCode FUNDS.LegalForm FUNDS.FundClass ~
FUNDS.DescFileName FUNDS.ComputeRates 
&Scoped-define List-6 FUNDS.OffFundCode FUNDS.ShortDesc FUNDS.LegalForm ~
FUNDS.FundClass FUNDS.FundSrcPIN FUNDS.FundSrcPINSeq FUNDS.EntMinBidUnits ~
FUNDS.EntMinBidValue Btn_EndBidFees FUNDS.MaxFraction ~
FUNDS.OfferCoefficient FUNDS.MinAskUnits FUNDS.MinAskValue Btn_AskFees ~
FUNDS.MinBidUnits FUNDS.MinBidValue Btn_BidFees FUNDS.ComputeRates ~
FUNDS.MaxRateDiff FUNDS.MaxAskBidSpread 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_CYCalendar 
     LABEL "Calendars..." 
     SIZE 16.6 BY 1.14 TOOLTIP "Show Currencies Calendars"
     FONT 4.

DEFINE BUTTON Bn_FundbAL 
     LABEL "F/I Balance..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_FundStatement 
     LABEL "F/I Statement..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Interest 
     LABEL "Interest Rates..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Merge 
     LABEL "Merge Funds..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Next_Year 
     IMAGE-UP FILE "gui/pvforw":U
     IMAGE-DOWN FILE "gui/pvforwd":U
     IMAGE-INSENSITIVE FILE "gui/pvforwx":U
     LABEL "Next year":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON Bn_NxtYearRates 
     LABEL "Next Year Rates" 
     SIZE 25.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_PlaceOrder 
     LABEL "Place Order..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Prev_Year 
     IMAGE-UP FILE "gui/pvback":U
     IMAGE-DOWN FILE "gui/pvbackd":U
     IMAGE-INSENSITIVE FILE "gui/pvbackx":U
     LABEL "Previous year":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON Bn_Retire 
     LABEL "Retire Fund..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Slpit 
     LABEL "Split Fund..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_UsedIn 
     LABEL "Where Used..." 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Rates 
     LABEL "Update Prices...":L 
     SIZE 84.2 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_ViewFile 
     IMAGE-UP FILE "icons\openfolder":U
     IMAGE-INSENSITIVE FILE "icons\closed":U
     LABEL "Open File":L 
     SIZE 3.8 BY .81 TOOLTIP "Open File...".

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

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 22.4 BY 1 TOOLTIP "Select Month"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Show AS CHARACTER FORMAT "X(256)":U INITIAL "0- All Instruments" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "0- All Instruments","1- General Funds","2- Investment Funds","3- Currency Accounts" 
     DROP-DOWN-LIST
     SIZE 29.2 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cSource AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 63 BY 3.33
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cFileName AS CHARACTER FORMAT " X(256)":U 
     LABEL "File" 
      VIEW-AS TEXT 
     SIZE 55.6 BY .71 TOOLTIP "F/I Descriptive File"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cFundName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 84.2 BY .91
     BGCOLOR 8 FONT 23 NO-UNDO.

DEFINE VARIABLE cHdr AS CHARACTER FORMAT "X(256)":U INITIAL " Today's Values" 
      VIEW-AS TEXT 
     SIZE 16.4 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Year AS CHARACTER FORMAT "XXXX":U 
     VIEW-AS FILL-IN 
     SIZE 8.4 BY 1.05 TOOLTIP "Year of Rates"
     BGCOLOR 15 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_AskRate AS DECIMAL FORMAT ">,>>>,>>9.99999<<":U INITIAL 0 
     LABEL "ASK" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.2 BY 1 TOOLTIP "ASK/Purchase"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_BidRate AS DECIMAL FORMAT ">,>>>,>>9.99999<<":U INITIAL 0 
     LABEL "BID" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.2 BY 1 TOOLTIP "BID /Sale"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_NMLRate AS DECIMAL FORMAT ">,>>>,>>9.99999<<":U INITIAL 0 
     LABEL "Nominal" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today is" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
     LABEL "Order" 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-142
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.8 BY 8.81.

DEFINE RECTANGLE RECT-143
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 86.2 BY 5.24.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 152 BY 1.86
     BGCOLOR 8 .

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

DEFINE BUTTON Btn_AskFees 
     LABEL "BID / Sale Fees..." 
     SIZE 26.8 BY 1
     FONT 4.

DEFINE BUTTON Btn_BidFees 
     LABEL "Subsequent ASK Fees..." 
     SIZE 26.8 BY 1
     FONT 4.

DEFINE BUTTON Btn_EndBidFees 
     LABEL "First Entry Fees..." 
     SIZE 26.8 BY 1
     FONT 4.

DEFINE BUTTON Btn_fdetail 
     LABEL "Fund Details..." 
     SIZE 18 BY 1
     FONT 4.

DEFINE BUTTON Btn_SwitchingFees 
     LABEL "Switching Fees..." 
     SIZE 26.8 BY 1
     FONT 4.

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

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 87 BY 2.33
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE AcctypeDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 56 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE cClassDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 49.4 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE cLegalFormDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 49.4 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FAccDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Cal AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 45.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Cur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 33.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Pin AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Stat AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 34.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RDef
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 121.6 BY 7.05.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 152.6 BY 1.62.

DEFINE RECTANGLE RECT-144
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.2 BY 1.95.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.6 BY 2.1.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.6 BY 6.1.

DEFINE RECTANGLE REntities
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 152.6 BY 3.05.

DEFINE RECTANGLE RType
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.4 BY 7.05.

DEFINE RECTANGLE RType-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.4 BY 4.62.

DEFINE RECTANGLE RValues
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.4 BY 7.67.

DEFINE RECTANGLE RValues-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.4 BY 2.86.

DEFINE VARIABLE LL_AskFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1 NO-UNDO.

DEFINE VARIABLE LL_BidFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1 NO-UNDO.

DEFINE VARIABLE LL_EntBidFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1 NO-UNDO.

DEFINE VARIABLE LL_fdetail AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1 NO-UNDO.

DEFINE VARIABLE LL_SwitchingFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1 NO-UNDO.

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
     SIZE 51.4 BY 4.19
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 32.4 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      FUNDS, 
      CURRENCY SCROLLING.

DEFINE QUERY RATES-BRW FOR 
      T-RATES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      FUNDS.FundCode COLUMN-LABEL " C o d e" FORMAT "X(10)":U
      FUNDS.FundDesc COLUMN-LABEL "Financial Instrument Name" FORMAT "X(34)":U
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(7)":U
      FUNDS.LocalFund COLUMN-LABEL " Local" FORMAT "yes/":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 64.8 BY 11.48
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RATES-BRW MAIN-WIN _FREEFORM
  QUERY RATES-BRW DISPLAY
      /* T-RATES.T-Week COLUMN-LABEL "Wk" FORMAT "9" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15 */
      T-RATES.T-Day  COLUMN-LABEL " Day of Week" FORMAT "X(16)"
                     LABEL-FGCOLOR 1 LABEL-BGCOLOR 15 COLUMN-FONT 4
      T-RATES.T-Keyed  COLUMN-LABEL "Kyd" FORMAT "yes/" LABEL-FGCOLOR 15 LABEL-BGCOLOR 2 COLUMN-FGCOLOR 2 COLUMN-FONT 4
      T-RATES.T-NMLRate COLUMN-LABEL "  Nominal Value" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-RATES.T-BIDRate COLUMN-LABEL " BID / Sale Value" LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
      T-RATES.T-ASKRate COLUMN-LABEL " ASK / Purchase Value" LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 COLUMN-FGCOLOR 12
      T-RATES.T-Date    COLUMN-LABEL " D   a   t   e" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 86.4 BY 14.76
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.29 COL 5 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 5.86 COL 5.4 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 7.81 COL 5 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 7.81 COL 21.8 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 7.81 COL 56.6 HELP
          "Help"
     RECT-3 AT ROW 7.52 COL 3.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 19.4 ROW 7.62
         SIZE 65 BY 10
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     FUNDS.LoanAccount AT ROW 4.48 COL 91.4
          LABEL "Loan Account"
          VIEW-AS TOGGLE-BOX
          SIZE 20.2 BY .71
          FGCOLOR 1 FONT 4
     FUNDS.FundCode AT ROW 1.91 COL 11.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "I/ Code" FORMAT "X(10)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 26.8 BY 1 TOOLTIP "Internal Code"
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.FundDesc AT ROW 1.91 COL 53.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Full Name" FORMAT "X(60)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 67 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.FundType AT ROW 2 COL 125 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "General Fund", "1":U,
"Investment Fund", "2":U,
"Internal Currency A/c", "3":U
          SIZE 28.6 BY 3.76
          FGCOLOR 1 FONT 4
     FUNDS.OffFundCode AT ROW 3 COL 11.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Symbol"
          VIEW-AS FILL-IN 
          SIZE 26.8 BY 1 TOOLTIP "Official Code"
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.ShortDesc AT ROW 3 COL 53.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 35 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     FUNDS.LegalForm AT ROW 4.1 COL 21.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     cLegalFormDesc AT ROW 4.1 COL 38.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     FUNDS.FundClass AT ROW 5.24 COL 21.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     cClassDesc AT ROW 5.24 COL 38.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     FUNDS.DescFileName AT ROW 6.33 COL 21.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Description File"
          VIEW-AS FILL-IN 
          SIZE 66.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     FUNDS.LocalFund AT ROW 2.95 COL 91.4
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .71
          FGCOLOR 1 FONT 4
     FUNDS.AllowShort AT ROW 3.71 COL 91.4
          VIEW-AS TOGGLE-BOX
          SIZE 23.6 BY .81
          FGCOLOR 1 FONT 4
     FUNDS.ShortLimit AT ROW 5.24 COL 102.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Short Limit" FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN 
          SIZE 17.8 BY 1 TOOLTIP "Short Limit"
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.LiquidStock AT ROW 6.29 COL 91.4
          VIEW-AS TOGGLE-BOX
          SIZE 19.8 BY .81
          FGCOLOR 1 FONT 4
     FUNDS.Fund_Ac_Type AT ROW 7.33 COL 21.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Accounting Type" FORMAT ">>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.1
     FUNDS.CreatedOn AT ROW 6.24 COL 137.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.FirstOffering AT ROW 7.38 COL 137.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.Cur_Code AT ROW 9.43 COL 14 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.4 BY 24.14
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     FDesc_Cur AT ROW 9.43 COL 20.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     FUNDS.CalCode AT ROW 9.43 COL 66 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     FDesc_Cal AT ROW 9.43 COL 72.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     FUNDS.FundSrcPIN AT ROW 10.57 COL 14 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     FDesc_Pin AT ROW 10.57 COL 27.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     FUNDS.FundSrcPINSeq AT ROW 10.62 COL 77.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "A/c" FORMAT "99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 4.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     FAccDesc AT ROW 10.62 COL 83 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     FUNDS.PreAnnounced AT ROW 9.91 COL 121.2
          VIEW-AS TOGGLE-BOX
          SIZE 32 BY .71
          FGCOLOR 1 FONT 4
     FUNDS.PlaceByAmt AT ROW 10.76 COL 121.4
          VIEW-AS TOGGLE-BOX
          SIZE 21.2 BY .86
          FGCOLOR 1 FONT 4
     FUNDS.EntMinBidUnits AT ROW 13 COL 19 COLON-ALIGNED
          LABEL "Min. Entry"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.EntMinBidValue AT ROW 13 COL 37.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LL_EntBidFees AT ROW 13 COL 58.6
     Btn_EndBidFees AT ROW 13 COL 63 HELP
          "Press to Define Fees Structure"
     FUNDS.MaxFraction AT ROW 14.1 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Max.Fraction"
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.OfferCoefficient AT ROW 14.1 COL 47.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.MinAskUnits AT ROW 15.19 COL 19 COLON-ALIGNED
          LABEL "Min. Purchase"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.MinAskValue AT ROW 15.19 COL 37.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LL_AskFees AT ROW 16.33 COL 58.6
     Btn_AskFees AT ROW 16.33 COL 63 HELP
          "Press to Define Fees Structure"
     FUNDS.MinBidUnits AT ROW 16.33 COL 19 COLON-ALIGNED
          LABEL "Minimum Sale"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.MinBidValue AT ROW 16.33 COL 37.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LL_BidFees AT ROW 15.19 COL 58.6
     Btn_BidFees AT ROW 15.19 COL 63 HELP
          "Press to Define Fees Structure"
     FUNDS.SwitchApplyAskFees AT ROW 16.76 COL 118.2
          VIEW-AS TOGGLE-BOX
          SIZE 34.2 BY 1
          FGCOLOR 1 FONT 4
     LL_SwitchingFees AT ROW 18.1 COL 119.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.4 BY 24.14
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     Btn_SwitchingFees AT ROW 18.1 COL 124.2 HELP
          "Press to Define Fees Structure"
     FUNDS.ComputeRates AT ROW 12.19 COL 92.8
          VIEW-AS TOGGLE-BOX
          SIZE 28.8 BY .62
          FGCOLOR 1 FONT 4
     FUNDS.ASKRatio AT ROW 12.91 COL 108.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.BIDRatio AT ROW 12.91 COL 139.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.MaxRateDiff AT ROW 14.14 COL 139.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Maximum Previous/Current Rate difference" FORMAT ">>>,>>9.99999<<"
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.MaxAskBidSpread AT ROW 15.24 COL 139.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Maximum Spread Between ASK  /  BID Rates" FORMAT ">>>,>>9.99999<<"
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.DealingFrq AT ROW 16.52 COL 91.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Daily", "D":U,
"Weekly", "W":U,
"Bi-Weekly", "B":U,
"Monthly", "M":U,
"Quarterly", "Q":U,
"Half-Yearly", "H":U,
"Yearly", "Y":U
          SIZE 15.8 BY 5.71
          FGCOLOR 1 FONT 4
     FUNDS.DealingDays AT ROW 19.71 COL 123.6 COLON-ALIGNED
          LABEL "Days of Month"
          VIEW-AS FILL-IN 
          SIZE 25.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     FUNDS.DealingMonth AT ROW 21.14 COL 124 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     FUNDS.StatusCode AT ROW 22.81 COL 2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FDesc_Stat AT ROW 22.81 COL 7.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     FUNDS.StatusDate AT ROW 22.81 COL 49 COLON-ALIGNED
          LABEL "as at"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 22.57 COL 91.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 22.57 COL 107.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 22.57 COL 125
     BN_Prev_Main AT ROW 22.57 COL 130.6
     BN_Next_Main AT ROW 22.57 COL 136.2
     BN_Last_Main AT ROW 22.57 COL 141.8
     B_HELP_MAIN AT ROW 22.57 COL 148 HELP
          "Help"
     cHelp AT ROW 19.86 COL 2.6 NO-LABEL
     AcctypeDesc AT ROW 7.38 COL 32.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     FUNDS.Low_Rate AT ROW 18.05 COL 19 COLON-ALIGNED
          LABEL "Low"
          VIEW-AS FILL-IN 
          SIZE 11.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.Mod_Rate AT ROW 18.05 COL 46.4 COLON-ALIGNED
          LABEL "Moderated"
          VIEW-AS FILL-IN 
          SIZE 11.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.Hgh_Rate AT ROW 18.05 COL 68 COLON-ALIGNED
          LABEL "High"
          VIEW-AS FILL-IN 
          SIZE 11.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.4 BY 24.14
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     FUNDS.Tax_Rate AT ROW 7.19 COL 103.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.2 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     LL_fdetail AT ROW 22.76 COL 67.8
     Btn_fdetail AT ROW 22.76 COL 72.2 HELP
          "Press to Define Fund Details"
     FUNDS.BaseOnDividend AT ROW 8.95 COL 121
          VIEW-AS TOGGLE-BOX
          SIZE 25.4 BY .71
          FGCOLOR 1 FONT 4
     RECT-1 AT ROW 22.38 COL 1.8
     RECT-144 AT ROW 17.76 COL 1.8
     RDef AT ROW 1.48 COL 1.8
     RECT-8 AT ROW 12.05 COL 91
     RECT-9 AT ROW 16.38 COL 90.8
     REntities AT ROW 8.76 COL 2
     RType AT ROW 1.48 COL 123
     RType-2 AT ROW 1.48 COL 123
     RValues AT ROW 12.05 COL 1.8
     RValues-2 AT ROW 19.62 COL 1.8
     "1 Part  =" VIEW-AS TEXT
          SIZE 9.2 BY .67 AT ROW 14.24 COL 38.4
     "#Parts" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 12.29 COL 21
          FGCOLOR 0 
     " Type" VIEW-AS TEXT
          SIZE 6.6 BY .67 AT ROW 1.14 COL 127.4
          FGCOLOR 0 FONT 4
     "Rates" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 17.48 COL 4.2
     " Fund Status" VIEW-AS TEXT
          SIZE 12.8 BY .67 AT ROW 22.05 COL 3.4
          FGCOLOR 0 FONT 4
     " Dealing" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 16 COL 96.4
          FGCOLOR 0 FONT 4
     "Value" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 12.29 COL 39.8
          FGCOLOR 0 
     " Fees Application" VIEW-AS TEXT
          SIZE 19.4 BY .67 AT ROW 12.29 COL 57.8
     " Related Entities" VIEW-AS TEXT
          SIZE 16.4 BY .67 AT ROW 8.67 COL 4
          FGCOLOR 0 FONT 4
     " Client Unit(s)" VIEW-AS TEXT
          SIZE 15.2 BY .67 AT ROW 14.24 COL 62
     " Financial Instrument" VIEW-AS TEXT
          SIZE 20.6 BY .67 AT ROW 1.14 COL 3.4
          FGCOLOR 0 FONT 4
     " Sale/Purchase" VIEW-AS TEXT
          SIZE 16 BY .67 AT ROW 11.91 COL 2.8
          FGCOLOR 0 FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.4 BY 24.14
         FONT 8
         TITLE "Financial Instrument Record":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.71 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.71 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.71 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.71 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.71 COL 130 HELP
          "Set Display Order"
     B_Reports AT ROW 1.71 COL 135.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.71 COL 141.2 HELP
          "Help"
     Btn_Done AT ROW 1.71 COL 146.8 HELP
          "Exit this Process"
     Bn_NxtYearRates AT ROW 1.76 COL 101 HELP
          "Create Next Fiscal Year Rates"
     CB_Show AT ROW 1.81 COL 36 COLON-ALIGNED HELP
          "Select Financial Instruments to List"
     LD_Today AT ROW 1.81 COL 70.6
     BN_Prev_Year AT ROW 3.38 COL 127.2 HELP
          "Go to Previous year"
     BN_Next_Year AT ROW 3.38 COL 133.4 HELP
          "Go to next year"
     MAIN-BRW AT ROW 3.43 COL 2.4 HELP
          "Select Financial Instrument"
     Bn_CYCalendar AT ROW 3.43 COL 67.8 HELP
          "Show Currencies Calendars"
     CB_Months AT ROW 3.52 COL 92.8 COLON-ALIGNED HELP
          "Select Month"
     LC_Year AT ROW 3.52 COL 115.8 COLON-ALIGNED NO-LABEL
     RATES-BRW AT ROW 4.86 COL 68.2
     Btn_ViewFile AT ROW 14.95 COL 63.4 HELP
          "Open F/I Description File"
     FUNDS.FundType AT ROW 16.33 COL 3 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "General Fund", "1":U,
"Investment Fund", "2":U,
"Internal C/Y A/c", "3":U
          SIZE 28 BY 3.43 TOOLTIP "Financial Instrument type"
          FGCOLOR 9 FONT 23
     LD_NMLRate AT ROW 16.48 COL 42.2 COLON-ALIGNED HELP
          "Change Bid Rate & press Enter to Update" AUTO-RETURN 
     LD_BidRate AT ROW 17.62 COL 42.2 COLON-ALIGNED HELP
          "Change Bid Rate & press Enter to Update" AUTO-RETURN 
     LD_AskRate AT ROW 18.76 COL 42.2 COLON-ALIGNED HELP
          "Change Ask Rate & press Enter to Update" AUTO-RETURN 
     Btn_Rates AT ROW 19.86 COL 68.8 HELP
          "Press to Update Financial Instrument Prices"
     cSource AT ROW 21.38 COL 3.2 HELP
          "Financial Instrument Source / Manager" NO-LABEL
     Bn_Interest AT ROW 22.29 COL 68.8 HELP
          "Define Pre-Announced Interest Rates"
     Bn_Slpit AT ROW 22.29 COL 90.2 HELP
          "Define Pre-Announced Interest Rates"
     Bn_Merge AT ROW 22.29 COL 111.4 HELP
          "Define Pre-Announced Interest Rates"
     Bn_Retire AT ROW 22.29 COL 133 HELP
          "Define Pre-Announced Interest Rates"
     Bn_UsedIn AT ROW 23.62 COL 68.8 HELP
          "Show Fund Usage"
     Bn_PlaceOrder AT ROW 23.62 COL 90.2 HELP
          "Place Order (Buy / Sell)"
     Bn_FundbAL AT ROW 23.62 COL 111.4 HELP
          "Fund Balance of Account"
     Bn_FundStatement AT ROW 23.62 COL 133 HELP
          "Fund Statement of Account"
     cFileName AT ROW 14.95 COL 5.4 COLON-ALIGNED
     cHdr AT ROW 15.81 COL 42.2 COLON-ALIGNED NO-LABEL
     ORDER-FILL AT ROW 19.81 COL 9.6 COLON-ALIGNED
     FUNDS.Last_Update AT ROW 20.52 COL 16.2 COLON-ALIGNED
          LABEL "Last update"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          FGCOLOR 0 
     FUNDS.User_No AT ROW 20.57 COL 42 COLON-ALIGNED
          LABEL "By User No" FORMAT ">>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.4 BY 24.14
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     cFundName AT ROW 21.14 COL 66.8 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.43 COL 2.4
     RECT-142 AT ROW 16.14 COL 2.4
     RECT-143 AT ROW 19.71 COL 67.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.4 BY 24.14
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Financial Instruments"
         COLUMN             = 8.6
         ROW                = 2.67
         HEIGHT             = 24.14
         WIDTH              = 154.4
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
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
/* BROWSE-TAB MAIN-BRW BN_Next_Year MAIN-FRAME */
/* BROWSE-TAB RATES-BRW LC_Year MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_NxtYearRates IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "FUNDS-MAIN".

/* SETTINGS FOR FILL-IN cFileName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cFileName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cFundName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cFundName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cHdr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cHdr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       cSource:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RADIO-SET FUNDS.FundType IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       FUNDS.FundType:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN FUNDS.Last_Update IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_Year IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_AskRate IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LD_BidRate IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LD_NMLRate IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-142 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-143 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FILL-IN FUNDS.User_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN AcctypeDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX FUNDS.AllowShort IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.AllowShort:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Wouls you like to Allow your Fund Manager to Go Short on this Financial Instrument?  i.e. Sell Units (or Currency) which you do NOT have in Stock?  If yes, you will have to define a Limit to respect in the Fund's Currency.".

/* SETTINGS FOR FILL-IN FUNDS.ASKRatio IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.ASKRatio:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Acquisition Rate to be applied on the Fund Nominal Value in order to Compute the ASK Rate.".

/* SETTINGS FOR TOGGLE-BOX FUNDS.BaseOnDividend IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN FUNDS.BIDRatio IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.BIDRatio:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Cession Rate to be applied on the Fund Nominal Value in order to Compute the BID Rate.".

/* SETTINGS FOR BUTTON Btn_AskFees IN FRAME MAIN-UPDATE-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_BidFees IN FRAME MAIN-UPDATE-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_EndBidFees IN FRAME MAIN-UPDATE-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_SwitchingFees IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_SwitchingFees:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "FUNDS-FORM".

/* SETTINGS FOR FILL-IN FUNDS.CalCode IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.CalCode:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:What Calendar does this Financial Instrument Follow?  This is the Place where it is Quoted. Each Currency in the System is Linked to a Given  Calendar.   Press F1 to select the Currency Calendar Code.".

/* SETTINGS FOR FILL-IN cClassDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cHelp IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       cHelp:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE
       cHelp:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cLegalFormDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX FUNDS.ComputeRates IN FRAME MAIN-UPDATE-FRAME
   2 5 6                                                                */
ASSIGN 
       FUNDS.ComputeRates:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Do you wish that the system computes the BID/ASK Values based on the Fund Nominal Value along with Acquisition and Cession Ratios? In which case you will need to enter ASK/BID Ratios".

/* SETTINGS FOR FILL-IN FUNDS.CreatedOn IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FUNDS.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.Cur_Code:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:What is the Currency of this Financial Instrument?   Press F1 to select the Currency Code.".

/* SETTINGS FOR FILL-IN FUNDS.DealingDays IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       FUNDS.DealingDays:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Days of Week or Days of Month (as a Comma Separated List). The system will Execute, BID/ASK Fund Operations, resulting from this Product Transactions, at the Respective Specified days or, if closed the the first open day based on the Fund's defined Calendar.".

/* SETTINGS FOR RADIO-SET FUNDS.DealingFrq IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.DealingFrq:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Used for Investment Funds Only. This parameter defines the Frequency of Executing BID and ASK Operations placed.".

/* SETTINGS FOR FILL-IN FUNDS.DealingMonth IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.DealingMonth:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the First Month Of the Frequency.".

/* SETTINGS FOR FILL-IN FUNDS.DescFileName IN FRAME MAIN-UPDATE-FRAME
   2 5 EXP-LABEL                                                        */
ASSIGN 
       FUNDS.DescFileName:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Name of a Descriptive File that will describe the Financial Instrument. This can be a Word Document, an HTML file or any Other Windows Associated File type. (Press F1 to Select file).".

/* SETTINGS FOR FILL-IN FUNDS.EntMinBidUnits IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
ASSIGN 
       FUNDS.EntMinBidUnits:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Define (if applicable) the Minimum Entry Number of Units. This will be used on the First ASK/Purchase Order your Fund Manager will place.".

/* SETTINGS FOR FILL-IN FUNDS.EntMinBidValue IN FRAME MAIN-UPDATE-FRAME
   2 6                                                                  */
ASSIGN 
       FUNDS.EntMinBidValue:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Define (if applicable) the Minimum Entry Value in the Fund Currency. This will be used on the First ASK/Purchase Order your Fund Manager will place.".

/* SETTINGS FOR FILL-IN FAccDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_Cal IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_Cur IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_Pin IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FDesc_Stat IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FUNDS.FirstOffering IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN FUNDS.FundClass IN FRAME MAIN-UPDATE-FRAME
   2 5 6                                                                */
ASSIGN 
       FUNDS.FundClass:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:FUND-CLASS".

/* SETTINGS FOR FILL-IN FUNDS.FundCode IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
ASSIGN 
       FUNDS.FundCode:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter a Code to Identify the Financial Instrument you are Creating.".

/* SETTINGS FOR FILL-IN FUNDS.FundDesc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       FUNDS.FundDesc:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Name of the Financial Instrument you are Creating.".

/* SETTINGS FOR FILL-IN FUNDS.FundSrcPIN IN FRAME MAIN-UPDATE-FRAME
   2 6                                                                  */
ASSIGN 
       FUNDS.FundSrcPIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View: For Investment Funds Financial Instruments, please define the PIN of the Entity (Fund Manager) who is Managing this Fund. This is the Entity from whom you Purchase / Sell this Fund.  An Account for this PIN in the Fund's defined Currency must Exist in order for Transactions to be Executed.".

/* SETTINGS FOR FILL-IN FUNDS.FundSrcPINSeq IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL EXP-FORMAT                                             */
ASSIGN 
       FUNDS.FundSrcPINSeq:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Source PIN Account Seq# used for this Financial Instrument".

/* SETTINGS FOR RADIO-SET FUNDS.FundType IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.FundType:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Select the Type of the Financial Instrument you are Creating.".

/* SETTINGS FOR FILL-IN FUNDS.Fund_Ac_Type IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN FUNDS.Hgh_Rate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       FUNDS.Hgh_Rate:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:The estimated yield used in Simulation for High Performance.".

/* SETTINGS FOR FILL-IN FUNDS.LegalForm IN FRAME MAIN-UPDATE-FRAME
   2 5 6                                                                */
ASSIGN 
       FUNDS.LegalForm:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:FUND-LEGAL-FORM".

/* SETTINGS FOR TOGGLE-BOX FUNDS.LiquidStock IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.LiquidStock:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:To Force you to sell any Stock position to your Fund Manager.".

/* SETTINGS FOR TOGGLE-BOX LL_AskFees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_AskFees:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Fees have been defined for DUB/Sale Operations. This Field Cannot be Changed by Checking it: Press the Button [BID / Sale Fees...] to define the respective fees.".

/* SETTINGS FOR TOGGLE-BOX LL_BidFees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_BidFees:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Fees have been defined for Subsequent ASK Operations. This Field Cannot be Changed by Checking it: Press the Button [Subsequent ASK Fees...] to define the respective fees.".

/* SETTINGS FOR TOGGLE-BOX LL_EntBidFees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_EntBidFees:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Fees have been defined for First Entry Operation. This Field Cannot be Changed by Checking it: Press the Button [First Entry Fees...] to define the respective fees.".

/* SETTINGS FOR TOGGLE-BOX LL_fdetail IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_fdetail:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Details of the fund have been defined for Simulation use. This Field Cannot be Changed by Checking it: Press the Button [Fund Details...] to define the respective Description.".

/* SETTINGS FOR TOGGLE-BOX LL_SwitchingFees IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_SwitchingFees:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FUNDS.LoanAccount IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX FUNDS.LocalFund IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.LocalFund:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Is this Fund a Local Fund?  Local Funds will be used to enforce the 'Minimum Investment in Local Funds' Rule defined on this Product.".

/* SETTINGS FOR FILL-IN FUNDS.Low_Rate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       FUNDS.Low_Rate:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:The estimated yield used in Simulation for Low Performance.".

/* SETTINGS FOR FILL-IN FUNDS.MaxAskBidSpread IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL EXP-FORMAT                                             */
ASSIGN 
       FUNDS.MaxAskBidSpread:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Maximum Absolute Value to Control the Difference between the ASK and BID Rates. This value will control user Data Entry to be within this Range.".

/* SETTINGS FOR FILL-IN FUNDS.MaxFraction IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
ASSIGN 
       FUNDS.MaxFraction:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:What is the Maximum Fraction of the Unit Allowed by the Source Fund Manager. Valid Values are: 1, 10, 100, 1000 or 10000.".

/* SETTINGS FOR FILL-IN FUNDS.MaxRateDiff IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL EXP-FORMAT                                             */
ASSIGN 
       FUNDS.MaxRateDiff:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Maximum Absolute Value to Control the Difference between the Previous and Current Rates. This value will control user Data Entry to be within this Range.".

/* SETTINGS FOR FILL-IN FUNDS.MinAskUnits IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN FUNDS.MinAskValue IN FRAME MAIN-UPDATE-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN FUNDS.MinBidUnits IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN FUNDS.MinBidValue IN FRAME MAIN-UPDATE-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN FUNDS.Mod_Rate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       FUNDS.Mod_Rate:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:The estimated yield used in Simulation for Moderate Performance.".

/* SETTINGS FOR FILL-IN FUNDS.OfferCoefficient IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
ASSIGN 
       FUNDS.OfferCoefficient:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:What is the Offering Coefficient to be used when Computing and Reporting Nbr. of Units with the Client.
 Valid Values are: 1, 10, 100, 1000 or 10000.".

/* SETTINGS FOR FILL-IN FUNDS.OffFundCode IN FRAME MAIN-UPDATE-FRAME
   2 5 6 EXP-LABEL                                                      */
ASSIGN 
       FUNDS.OffFundCode:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Official Code or Symbol of this Financial Instrument.".

/* SETTINGS FOR TOGGLE-BOX FUNDS.PlaceByAmt IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.PlaceByAmt:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Check this Box if you place orders, with the Fund Manager, by Amount.".

/* SETTINGS FOR TOGGLE-BOX FUNDS.PreAnnounced IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       FUNDS.PreAnnounced:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Check this Box if this Fund supports a Pre-Announced Interest Rate.".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-144 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FUNDS.ShortDesc IN FRAME MAIN-UPDATE-FRAME
   2 6                                                                  */
ASSIGN 
       FUNDS.ShortDesc:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter a Short Description for the Financial Instrument you are Creating.".

/* SETTINGS FOR FILL-IN FUNDS.ShortLimit IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       FUNDS.ShortLimit:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:What is the Limit in the Fund's Currency beyond which the Fund Manager will be Stopped from Selling this Financial Instrument?".

/* SETTINGS FOR FILL-IN FUNDS.StatusCode IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       FUNDS.StatusCode:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:FUND_STATUS".

/* SETTINGS FOR FILL-IN FUNDS.StatusDate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR TOGGLE-BOX FUNDS.SwitchApplyAskFees IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       FUNDS.SwitchApplyAskFees:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN FUNDS.Tax_Rate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FUNDS,ims.CURRENCY OF ims.FUNDS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.FUNDS.FundCode
"FUNDS.FundCode" " C o d e" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.FUNDS.FundDesc
"FUNDS.FundDesc" "Financial Instrument Name" "X(34)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" "X(7)" "character" ? ? ? ? ? ? no "Currency Code" no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.FUNDS.LocalFund
"FUNDS.LocalFund" " Local" "yes/" "logical" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RATES-BRW
/* Query rebuild information for BROWSE RATES-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-RATES NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE RATES-BRW */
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


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Financial Instrument Record */
DO:
   IF LC_ACTION <> "VIEW" THEN DO:
      FUNDS.SHORTLIMIT:SENSITIVE = FUNDS.ALLOWSHORT.
   END.
  ASSIGN LC_tblname = (IF funds.fundtype = "1" THEN "FUNDS-GF-ACC-Type" ELSE "FUNDS-GF-ACC-TYPE" )
         fund_ac_type:PRIVATE-DATA = "HELP-TBL:" + LC_tblname        .
  Find codes where codes.tbl_name = LC_tblname and
                   codes.code = string(funds.fund_AC_Type,"999") no-lock no-error.
  if available codes then assign acctypedesc:screen-value = codes.eng_full.                         
  else assign acctypedesc:screen-value = "".
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Financial Instrument Record */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDS.AllowShort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.AllowShort MAIN-WIN
ON ENTRY OF FUNDS.AllowShort IN FRAME MAIN-UPDATE-FRAME /* Allow Short Position */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.AllowShort MAIN-WIN
ON VALUE-CHANGED OF FUNDS.AllowShort IN FRAME MAIN-UPDATE-FRAME /* Allow Short Position */
DO:
   ASSIGN {&SELF-NAME}
          FUNDS.SHORTLIMIT:SENSITIVE = {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN ASSIGN FUNDS.SHORTLIMIT:SCREEN-VALUE = "0"
                                   FUNDS.SHORTLIMIT.       
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.ASKRatio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.ASKRatio MAIN-WIN
ON ENTRY OF FUNDS.ASKRatio IN FRAME MAIN-UPDATE-FRAME /* (Ta) ASK Ratio */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.BIDRatio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.BIDRatio MAIN-WIN
ON ENTRY OF FUNDS.BIDRatio IN FRAME MAIN-UPDATE-FRAME /* (Tc) BID Ratio */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_CYCalendar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CYCalendar MAIN-WIN
ON CHOOSE OF Bn_CYCalendar IN FRAME MAIN-FRAME /* Calendars... */
DO:
   RUN Calendars.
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
&Scoped-define SELF-NAME Bn_FundbAL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FundbAL MAIN-WIN
ON CHOOSE OF Bn_FundbAL IN FRAME MAIN-FRAME /* F/I Balance... */
DO:
   RUN Fundbalance.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FundStatement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FundStatement MAIN-WIN
ON CHOOSE OF Bn_FundStatement IN FRAME MAIN-FRAME /* F/I Statement... */
DO:
   RUN FundStatement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Interest
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Interest MAIN-WIN
ON CHOOSE OF Bn_Interest IN FRAME MAIN-FRAME /* Interest Rates... */
DO:
   RUN InterestRates.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BN_Next_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Year MAIN-WIN
ON CHOOSE OF BN_Next_Year IN FRAME MAIN-FRAME /* Next year */
DO:
   
RUN ForwardOneYear.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_NxtYearRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_NxtYearRates MAIN-WIN
ON CHOOSE OF Bn_NxtYearRates IN FRAME MAIN-FRAME /* Next Year Rates */
DO:
   IF LL_fiscal = NO THEN RUN YearRates.
                     ELSE RUN NextYearRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PlaceOrder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PlaceOrder MAIN-WIN
ON CHOOSE OF Bn_PlaceOrder IN FRAME MAIN-FRAME /* Place Order... */
DO:
   RUN PlaceOrder.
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
&Scoped-define SELF-NAME BN_Prev_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Year MAIN-WIN
ON CHOOSE OF BN_Prev_Year IN FRAME MAIN-FRAME /* Previous year */
DO:
  
 RUN BackOneYear.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_UsedIn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UsedIn MAIN-WIN
ON CHOOSE OF Bn_UsedIn IN FRAME MAIN-FRAME /* Where Used... */
DO:
   RUN FundUsage.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Btn_AskFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_AskFees MAIN-WIN
ON CHOOSE OF Btn_AskFees IN FRAME MAIN-UPDATE-FRAME /* BID / Sale Fees... */
DO:
   run AskFees.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_BidFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_BidFees MAIN-WIN
ON CHOOSE OF Btn_BidFees IN FRAME MAIN-UPDATE-FRAME /* Subsequent ASK Fees... */
DO:
   run BidFees.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Btn_EndBidFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_EndBidFees MAIN-WIN
ON CHOOSE OF Btn_EndBidFees IN FRAME MAIN-UPDATE-FRAME /* First Entry Fees... */
DO:
   RUN EntBidFees.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_fdetail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_fdetail MAIN-WIN
ON CHOOSE OF Btn_fdetail IN FRAME MAIN-UPDATE-FRAME /* Fund Details... */
DO:
   run funddetail.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Rates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Rates MAIN-WIN
ON CHOOSE OF Btn_Rates IN FRAME MAIN-FRAME /* Update Prices... */
DO:
   RUN UpdateRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Btn_SwitchingFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SwitchingFees MAIN-WIN
ON CHOOSE OF Btn_SwitchingFees IN FRAME MAIN-UPDATE-FRAME /* Switching Fees... */
DO:
   run SwitchFees.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_ViewFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ViewFile MAIN-WIN
ON CHOOSE OF Btn_ViewFile IN FRAME MAIN-FRAME /* Open File */
DO:
   RUN OpenDocument.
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
   RUN SetHelp(SELF:PRIVATE-DATA).
   IF LC_Action = "View" THEN DO:
      IF FUNDS.FundType = "2" THEN DO:
         ENABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
      
END.
      ELSE DO:
         DISABLE {&BUTTONS-2} WITH FRAME MAIN-UPDATE-FRAME.
      END.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDS.CalCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.CalCode MAIN-WIN
ON ENTRY OF FUNDS.CalCode IN FRAME MAIN-UPDATE-FRAME /* Calendar */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.CalCode MAIN-WIN
ON HELP OF FUNDS.CalCode IN FRAME MAIN-UPDATE-FRAME /* Calendar */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_CAL
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\CUR_CODE.W( TRUE,INPUT-OUTPUT LC_RETURN)")}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.CalCode MAIN-WIN
ON LEAVE OF FUNDS.CalCode IN FRAME MAIN-UPDATE-FRAME /* Calendar */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_CAL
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-WIN
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO:
  RUN OVC-Month.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Show MAIN-WIN
ON VALUE-CHANGED OF CB_Show IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN CB_Show
          cFundType = SUBSTR(CB_Show:SCREEN-VALUE,1,1).
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDS.ComputeRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.ComputeRates MAIN-WIN
ON ENTRY OF FUNDS.ComputeRates IN FRAME MAIN-UPDATE-FRAME /* Compute BID/ASK Rates */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.ComputeRates MAIN-WIN
ON VALUE-CHANGED OF FUNDS.ComputeRates IN FRAME MAIN-UPDATE-FRAME /* Compute BID/ASK Rates */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      ASSIGN FUNDS.BIDRatio:SCREEN-VALUE = "0.00 %"
             FUNDS.ASKRatio:SCREEN-VALUE = "0.00 %".
   END.
   ASSIGN FUNDS.BIDRatio:SENSITIVE = {&SELF-NAME}
          FUNDS.ASKRatio:SENSITIVE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Cur_Code MAIN-WIN
ON ENTRY OF FUNDS.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Cur_Code MAIN-WIN
ON HELP OF FUNDS.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_CUR
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\CUR_CODE.W( TRUE, INPUT-OUTPUT LC_RETURN)")}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Cur_Code MAIN-WIN
ON LEAVE OF FUNDS.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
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


&Scoped-define SELF-NAME FUNDS.DealingDays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.DealingDays MAIN-WIN
ON ENTRY OF FUNDS.DealingDays IN FRAME MAIN-UPDATE-FRAME /* Days of Month */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.DealingFrq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.DealingFrq MAIN-WIN
ON ENTRY OF FUNDS.DealingFrq IN FRAME MAIN-UPDATE-FRAME /* Dealing Frequency */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.DealingFrq MAIN-WIN
ON VALUE-CHANGED OF FUNDS.DealingFrq IN FRAME MAIN-UPDATE-FRAME /* Dealing Frequency */
DO:
   
   ASSIGN {&SELF-NAME}.
   run leavefrq.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.DealingMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.DealingMonth MAIN-WIN
ON ENTRY OF FUNDS.DealingMonth IN FRAME MAIN-UPDATE-FRAME /* First Month */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.DealingMonth MAIN-WIN
ON LEAVE OF FUNDS.DealingMonth IN FRAME MAIN-UPDATE-FRAME /* First Month */
DO:
  assign {&self-name}.
  IF FUNDS.DealingMonth < 1 or FUNDS.DealingMonth > 12 then do:
     assign FUNDS.DealingMonth:screen-value = "1"
            FUNDS.DealingMonth.
  end.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.DescFileName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.DescFileName MAIN-WIN
ON ENTRY OF FUNDS.DescFileName IN FRAME MAIN-UPDATE-FRAME /* Description File */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.DescFileName MAIN-WIN
ON HELP OF FUNDS.DescFileName IN FRAME MAIN-UPDATE-FRAME /* Description File */
DO:
   RUN GetFileName.
   FUNDS.DescFileName:SCREEN-VALUE = FUNDS.DescFileName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.EntMinBidUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.EntMinBidUnits MAIN-WIN
ON ENTRY OF FUNDS.EntMinBidUnits IN FRAME MAIN-UPDATE-FRAME /* Min. Entry */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.EntMinBidValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.EntMinBidValue MAIN-WIN
ON ENTRY OF FUNDS.EntMinBidValue IN FRAME MAIN-UPDATE-FRAME /* Min. Sale Value */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.FirstOffering
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FirstOffering MAIN-WIN
ON ENTRY OF FUNDS.FirstOffering IN FRAME MAIN-UPDATE-FRAME /* First Offering */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FirstOffering MAIN-WIN
ON LEAVE OF FUNDS.FirstOffering IN FRAME MAIN-UPDATE-FRAME /* First Offering */
DO:
   ASSIGN FUNDS.FirstOffering NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      RUN ErrorMsg ("Invalid First Offering Date!").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.FundClass
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundClass MAIN-WIN
ON ENTRY OF FUNDS.FundClass IN FRAME MAIN-UPDATE-FRAME /* Class */
DO:
   RUN SetHelp("Enter the F/I Class Code (Press F1 for Help)").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundClass MAIN-WIN
ON HELP OF FUNDS.FundClass IN FRAME MAIN-UPDATE-FRAME /* Class */
DO:
  &SCOPED-DEFINE DESC-FIELD    cClassDesc
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundClass MAIN-WIN
ON LEAVE OF FUNDS.FundClass IN FRAME MAIN-UPDATE-FRAME /* Class */
DO:
  &SCOPED-DEFINE TABLE-NAME        "FUND-CLASS"
  &SCOPED-DEFINE DESC-FIELD        cClassDesc
  &SCOPED-DEFINE DISPLAY-MSG       YES
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.FundCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundCode MAIN-WIN
ON ENTRY OF FUNDS.FundCode IN FRAME MAIN-UPDATE-FRAME /* I/ Code */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundCode MAIN-WIN
ON LEAVE OF FUNDS.FundCode IN FRAME MAIN-UPDATE-FRAME /* I/ Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.FUNDCode = {&SELF-NAME}:SCREEN-VALUE
  ASSIGN LC_Work = REPLACE(CAPS({&SELF-NAME}:SCREEN-VALUE), ",", "")
         LC_Work = REPLACE(LC_Work, " ", "")
         {&SELF-NAME}:SCREEN-VALUE = LC_Work
         LC_Work = "".
  {incl\NotEmpty.i}
  {incl\TM-MUNIQ.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.FundDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundDesc MAIN-WIN
ON ENTRY OF FUNDS.FundDesc IN FRAME MAIN-UPDATE-FRAME /* Full Name */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
   APPLY "VALUE-CHANGED" TO FUNDS.ComputeRates.
   APPLY "VALUE-CHANGED" TO FUNDS.FundType.
   APPLY "VALUE-CHANGED" TO FUNDS.AllowShort.
   IF LL_UsedFund AND NOT GL_Develop THEN DO:
      DISABLE FUNDS.FundType WITH FRAME MAIN-UPDATE-FRAME.
      RUN SetHelp("Financial Instrument Already Used." + chr(10) + SELF:PRIVATE-DATA).
   END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.FundSrcPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundSrcPIN MAIN-WIN
ON ENTRY OF FUNDS.FundSrcPIN IN FRAME MAIN-UPDATE-FRAME /* Source PIN */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundSrcPIN MAIN-WIN
ON HELP OF FUNDS.FundSrcPIN IN FRAME MAIN-UPDATE-FRAME /* Source PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD   FDESC_PIN
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\PINHELP.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundSrcPIN MAIN-WIN
ON LEAVE OF FUNDS.FundSrcPIN IN FRAME MAIN-UPDATE-FRAME /* Source PIN */
DO:
  &SCOPED-DEFINE MULTIPLE-SEL  NO
  &SCOPED-DEFINE DESC-FIELD    FDESC_PIN
  &SCOPED-DEFINE DISPLAY-MSG   YES
  {INCL\PINLeave.i}
  FIND PERSONS WHERE PERSONS.PIN = INTEGER({&SELF-NAME}:SCREEN-VALUE)
                  NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN NO-APPLY.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "PIN Status Must Be NORMAL." SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF INDEX("IBO", PERSONS.Gender) = 0 THEN DO:
     MESSAGE "PIN Must be a Financial Institution!" SKIP(1)
             "Selected PIN Gender is:" PERSONS.Gender SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF NOT (PERSONS.BA_Code BEGINS "52") THEN DO:
     MESSAGE "PIN Must be a Financial Institution!" SKIP(1)
             "Selected PIN Activity is:" PERSONS.BA_Code SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  assign {&self-name}.
  &UNDEFINE MULTIPLE-SEL
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.FundSrcPINSeq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundSrcPINSeq MAIN-WIN
ON HELP OF FUNDS.FundSrcPINSeq IN FRAME MAIN-UPDATE-FRAME /* A/c */
DO:
   {incl\FldHelp.i "help\PIN_Seq.w(FUNDS.FundSrcPIN, False, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundSrcPINSeq MAIN-WIN
ON LEAVE OF FUNDS.FundSrcPINSeq IN FRAME MAIN-UPDATE-FRAME /* A/c */
DO:
   ASSIGN {&SELF-NAME}.
   run LeavePinSeq.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.FundType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundType MAIN-WIN
ON ENTRY OF FUNDS.FundType IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundType MAIN-WIN
ON VALUE-CHANGED OF FUNDS.FundType IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   ASSIGN FUNDS.FundType.
   CASE FUNDS.FundType:
        WHEN "2" THEN DO:
             ENABLE {&LIST-6} FUNDS.StatusCode FUNDS.FirstOffering FUNDS.DescFileName
                    FUNDS.ComputeRates FUNDS.BIDRatio FUNDS.ASKRatio FUNDS.DealingFrq
                    FUNDS.Fund_Ac_Type
                    WITH FRAME {&FRAME-NAME}.
            
             DISABLE FUNDS.PreAnnounced 
               WITH FRAME {&FRAME-NAME}.
             DISPLAY FUNDS.FundSrcPIN FDesc_Pin
                WITH FRAME {&FRAME-NAME}.
             APPLY "VALUE-CHANGED" TO FUNDS.ComputeRates.
             APPLY "VALUE-CHANGED" TO FUNDS.DealingFrq.
        END.
        OTHERWISE DO:
             DISABLE {&LIST-6} WITH FRAME {&FRAME-NAME}.
             ASSIGN FUNDS.AskFees = ""
                    FUNDS.BidFees = ""
                    FUNDS.EntBidFees = ""
                    FUNDS.EntMinBidUnits = 0
                    FUNDS.EntMinBidValue = 0
                    FUNDS.FundSrcPIN = GI_CoPIN
                    FDesc_Pin = GC_CoName
                    FUNDS.MinBidUnits = 0
                    FUNDS.MinAskUnits = 0
                    FUNDS.MinAskValue = 0
                    FUNDS.MinBidValue = 0
                    FUNDS.SwitchApplyAskFees = no
                    FUNDS.SwitchingFees = ""
                    LL_AskFees = no
                    LL_BidFees = no
                    LL_EntBidFees = no
                    LL_SwitchingFees = no
                    FUNDS.MaxFraction = 1
                    FUNDS.OfferCoefficient = 1
                    FUNDS.LegalForm = ""
                    FUNDS.FundClass = ""
                    FUNDS.OffFundCode = "".
             DISPLAY {&LIST-6} FDesc_Pin LL_AskFees LL_BidFees LL_EntBidFees 
                     FUNDS.MaxFraction FUNDS.OfferCoefficient 
                     FUNDS.LegalForm FUNDS.FundClass FUNDS.OffFundCode
                WITH FRAME {&FRAME-NAME}.
             IF FUNDS.FundType = "3" THEN DO:
                ASSIGN FUNDS.DescFileName = ""
                       FUNDS.AllowShort = no
                       FUNDS.ShortLimit = 0
                       FUNDS.ComputeRates = no
                       FUNDS.ASKRatio = 0
                       FUNDS.BIDRatio = 0
                       FUNDS.MaxRateDiff = 0
                       FUNDS.StatusCode = ""
                       FDesc_Stat:SCREEN-VALUE = "Normal"
                       FUNDS.PreAnnounced = no
                       FUNDS.FirstOffering = FUNDS.CreatedOn
                       FUNDS.DealingFrq = "D"
                       FUNDS.DealingDays = "0"
                       FUNDS.DealingMonth = 0
                       FUNDS.Fund_Ac_Type:SCREEN-VALUE = "0"
                       acctypedesc:SCREEN-VALUE = ""
                       acctypedesc.
                DISABLE FUNDS.DescFileName FUNDS.MaxAskBidSpread FUNDS.PreAnnounced
                        FUNDS.AllowShort FUNDS.ShortLimit FUNDS.ComputeRates
                        FUNDS.ASKRatio FUNDS.BIDRatio FUNDS.MaxRateDiff
                        FUNDS.LegalForm FUNDS.FundClass FUNDS.OffFundCode
                        FUNDS.StatusCode FUNDS.FirstOffering FUNDS.DealingFrq
                        FUNDS.DealingDays FUNDS.DealingMonth FUNDS.Fund_Ac_Type  
                        WITH FRAME {&FRAME-NAME}.
                DISPLAY FUNDS.DescFileName FUNDS.StatusCode FUNDS.FirstOffering
                        FUNDS.AllowShort FUNDS.ShortLimit FUNDS.ComputeRates FUNDS.DealingFrq
                        FUNDS.ASKRatio FUNDS.BIDRatio FUNDS.MaxRateDiff FUNDS.PreAnnounced
                        FUNDS.DealingDays FUNDS.DealingMonth
                   WITH FRAME {&FRAME-NAME}.
             END.
             ELSE DO:
                 ENABLE FUNDS.DescFileName FUNDS.MaxAskBidSpread FUNDS.PreAnnounced
                        FUNDS.ComputeRates FUNDS.ASKRatio FUNDS.BIDRatio FUNDS.MaxRateDiff
                        FUNDS.FirstOffering FUNDS.StatusCode FUNDS.DealingFrq
                        FUNDS.Fund_Ac_Type  
                   WITH FRAME {&FRAME-NAME}.
                APPLY "VALUE-CHANGED" TO FUNDS.ComputeRates.
                APPLY "VALUE-CHANGED" TO FUNDS.DealingFrq.
             END.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME FUNDS.FundType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.FundType MAIN-WIN
ON VALUE-CHANGED OF FUNDS.FundType IN FRAME MAIN-FRAME /* Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDS.Fund_Ac_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Fund_Ac_Type MAIN-WIN
ON HELP OF FUNDS.Fund_Ac_Type IN FRAME MAIN-UPDATE-FRAME /* Accounting Type */
DO:

&SCOPED-DEFINE DESC-FIELD   acctypedesc
    {incl\codeHELP.i}
&UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Fund_Ac_Type MAIN-WIN
ON LEAVE OF FUNDS.Fund_Ac_Type IN FRAME MAIN-UPDATE-FRAME /* Accounting Type */
DO:
  
  ASSIGN funds.fund_ac_type.
  ASSIGN LC_tblname = (IF funds.fundtype = "1" THEN "FUNDS-GF-ACC-Type" ELSE "FUNDS-IF-ACC-TYPE" )
         {&self-name}:PRIVATE-DATA = "HELP-TBL:" + LC_tblname.
 
  Find codes where codes.tbl_name = LC_tblname and
                   codes.code = string(funds.fund_AC_Type,"999") no-lock no-error.
  if available codes then assign acctypedesc:screen-value = codes.eng_full.                         
  ELSE DO:
      assign acctypedesc:screen-value = "".
      MESSAGE "Invalid Accounting Type !".
      APPLY "HELP" TO SELF.
  END.
  
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.Hgh_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Hgh_Rate MAIN-WIN
ON ENTRY OF FUNDS.Hgh_Rate IN FRAME MAIN-UPDATE-FRAME /* High */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Hgh_Rate MAIN-WIN
ON LEAVE OF FUNDS.Hgh_Rate IN FRAME MAIN-UPDATE-FRAME /* High */
DO:
  assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LD_AskRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_AskRate MAIN-WIN
ON LEAVE OF LD_AskRate IN FRAME MAIN-FRAME /* ASK */
DO:
   IF (DECIMAL(LD_AskRate:SCREEN-VALUE) <> LD_WASKRate) OR
      (DECIMAL(LD_BIDRate:SCREEN-VALUE) <> LD_WBIDRate)
      THEN LL_UPDATE = yes.
      ELSE LL_UPDATE = no.
   Btn_Rates:Sensitive = yes /*LL_Update*/.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_AskRate MAIN-WIN
ON RETURN OF LD_AskRate IN FRAME MAIN-FRAME /* ASK */
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_AskRate MAIN-WIN
ON TAB OF LD_AskRate IN FRAME MAIN-FRAME /* ASK */
DO:
   APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_BidRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_BidRate MAIN-WIN
ON LEAVE OF LD_BidRate IN FRAME MAIN-FRAME /* BID */
DO:
   IF (DECIMAL(LD_AskRate:SCREEN-VALUE) <> LD_WASKRate) OR
      (DECIMAL(LD_BIDRate:SCREEN-VALUE) <> LD_WBIDRate)
      THEN LL_UPDATE = yes.
      ELSE LL_UPDATE = no.
   Btn_Rates:Sensitive = yes /*LL_Update*/.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_BidRate MAIN-WIN
ON RETURN OF LD_BidRate IN FRAME MAIN-FRAME /* BID */
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_BidRate MAIN-WIN
ON TAB OF LD_BidRate IN FRAME MAIN-FRAME /* BID */
DO:
   APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_NMLRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_NMLRate MAIN-WIN
ON LEAVE OF LD_NMLRate IN FRAME MAIN-FRAME /* Nominal */
DO:
   
LD_Work = DECIMAL(LD_NMLRate:SCREEN-VALUE).
   IF (LD_Work <> LD_WNMLRate) THEN DO:
      ASSIGN LL_UPDATE = yes
             LD_BIDRate:SCREEN-VALUE = STRING(ROUND(LD_Work * (1 - FUNDS.BIDRatio / 100), 7), ">>>,>>9.99999<<")
             LD_ASKRate:SCREEN-VALUE = STRING(ROUND(LD_Work * (1 + FUNDS.ASKRatio / 100), 7), ">>>,>>9.99999<<").
   END.
   ELSE DO:
      LL_UPDATE = no.
   END.
   Btn_Rates:Sensitive = LL_Update.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_NMLRate MAIN-WIN
ON RETURN OF LD_NMLRate IN FRAME MAIN-FRAME /* Nominal */
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_NMLRate MAIN-WIN
ON TAB OF LD_NMLRate IN FRAME MAIN-FRAME /* Nominal */
DO:
   APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDS.LegalForm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.LegalForm MAIN-WIN
ON ENTRY OF FUNDS.LegalForm IN FRAME MAIN-UPDATE-FRAME /* Legal Form */
DO:
   RUN SetHelp("Enter the Legal Form of the F/I you're Creating (Press F1 for Help)").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.LegalForm MAIN-WIN
ON HELP OF FUNDS.LegalForm IN FRAME MAIN-UPDATE-FRAME /* Legal Form */
DO:
  &SCOPED-DEFINE DESC-FIELD    cLegalFormDesc
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.LegalForm MAIN-WIN
ON LEAVE OF FUNDS.LegalForm IN FRAME MAIN-UPDATE-FRAME /* Legal Form */
DO:
  &SCOPED-DEFINE TABLE-NAME        "FUND-LEGAL-FORM"
  &SCOPED-DEFINE DESC-FIELD        cLegalFormDesc
  &SCOPED-DEFINE DISPLAY-MSG       YES
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.LiquidStock
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.LiquidStock MAIN-WIN
ON ENTRY OF FUNDS.LiquidStock IN FRAME MAIN-UPDATE-FRAME /* Liquidate Stock */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AskFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AskFees MAIN-WIN
ON ENTRY OF LL_AskFees IN FRAME MAIN-UPDATE-FRAME
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AskFees MAIN-WIN
ON VALUE-CHANGED OF LL_AskFees IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_BidFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BidFees MAIN-WIN
ON ENTRY OF LL_BidFees IN FRAME MAIN-UPDATE-FRAME
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BidFees MAIN-WIN
ON VALUE-CHANGED OF LL_BidFees IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_EntBidFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_EntBidFees MAIN-WIN
ON ENTRY OF LL_EntBidFees IN FRAME MAIN-UPDATE-FRAME
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_EntBidFees MAIN-WIN
ON VALUE-CHANGED OF LL_EntBidFees IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_fdetail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_fdetail MAIN-WIN
ON ENTRY OF LL_fdetail IN FRAME MAIN-UPDATE-FRAME
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_fdetail MAIN-WIN
ON VALUE-CHANGED OF LL_fdetail IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SwitchingFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SwitchingFees MAIN-WIN
ON ENTRY OF LL_SwitchingFees IN FRAME MAIN-UPDATE-FRAME
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SwitchingFees MAIN-WIN
ON VALUE-CHANGED OF LL_SwitchingFees IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.LocalFund
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.LocalFund MAIN-WIN
ON ENTRY OF FUNDS.LocalFund IN FRAME MAIN-UPDATE-FRAME /* Local Fund */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.Low_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Low_Rate MAIN-WIN
ON ENTRY OF FUNDS.Low_Rate IN FRAME MAIN-UPDATE-FRAME /* Low */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Low_Rate MAIN-WIN
ON LEAVE OF FUNDS.Low_Rate IN FRAME MAIN-UPDATE-FRAME /* Low */
DO:
  assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = Yes THEN DO:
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
   IF AVAILABLE FUNDS THEN DO:
      RUN VC_BRW.
   END.
   ELSE DO:
      HIDE cFundName FUNDS.FundType IN FRAME MAIN-FRAME.
      cFileName:SCREEN-VALUE = "".
      DISABLE Btn_Rates CB_Months BN_Next_Year BN_Prev_Year LD_BidRate LD_AskRate
              Bn_PlaceOrder Bn_FundStatement Bn_UsedIn Btn_ViewFile Bn_Interest
        WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDS.MaxAskBidSpread
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.MaxAskBidSpread MAIN-WIN
ON ENTRY OF FUNDS.MaxAskBidSpread IN FRAME MAIN-UPDATE-FRAME /* Maximum Spread Between ASK  /  BID Rates */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.MaxFraction
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.MaxFraction MAIN-WIN
ON ENTRY OF FUNDS.MaxFraction IN FRAME MAIN-UPDATE-FRAME /* Max.Fraction */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.MaxRateDiff
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.MaxRateDiff MAIN-WIN
ON ENTRY OF FUNDS.MaxRateDiff IN FRAME MAIN-UPDATE-FRAME /* Maximum Previous/Current Rate difference */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.MinAskUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.MinAskUnits MAIN-WIN
ON ENTRY OF FUNDS.MinAskUnits IN FRAME MAIN-UPDATE-FRAME /* Min. Purchase */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.MinAskValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.MinAskValue MAIN-WIN
ON ENTRY OF FUNDS.MinAskValue IN FRAME MAIN-UPDATE-FRAME /* Min. Purchase Value */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.MinBidUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.MinBidUnits MAIN-WIN
ON ENTRY OF FUNDS.MinBidUnits IN FRAME MAIN-UPDATE-FRAME /* Minimum Sale */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.MinBidValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.MinBidValue MAIN-WIN
ON ENTRY OF FUNDS.MinBidValue IN FRAME MAIN-UPDATE-FRAME /* Min. Sale Value */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.Mod_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Mod_Rate MAIN-WIN
ON ENTRY OF FUNDS.Mod_Rate IN FRAME MAIN-UPDATE-FRAME /* Moderated */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.Mod_Rate MAIN-WIN
ON LEAVE OF FUNDS.Mod_Rate IN FRAME MAIN-UPDATE-FRAME /* Moderated */
DO:
  assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.OfferCoefficient
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.OfferCoefficient MAIN-WIN
ON ENTRY OF FUNDS.OfferCoefficient IN FRAME MAIN-UPDATE-FRAME /* Offering Coefficient */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.OffFundCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.OffFundCode MAIN-WIN
ON ENTRY OF FUNDS.OffFundCode IN FRAME MAIN-UPDATE-FRAME /* Symbol */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.PlaceByAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.PlaceByAmt MAIN-WIN
ON ENTRY OF FUNDS.PlaceByAmt IN FRAME MAIN-UPDATE-FRAME /* Place By Amount */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.PreAnnounced
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.PreAnnounced MAIN-WIN
ON ENTRY OF FUNDS.PreAnnounced IN FRAME MAIN-UPDATE-FRAME /* Pre-Announced Interest Rate */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RATES-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON ENTRY OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE Btn_Rates WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON ROW-DISPLAY OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   RUN SetRatesBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME FUNDS.ShortDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.ShortDesc MAIN-WIN
ON ENTRY OF FUNDS.ShortDesc IN FRAME MAIN-UPDATE-FRAME /* Short Name */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.ShortLimit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.ShortLimit MAIN-WIN
ON ENTRY OF FUNDS.ShortLimit IN FRAME MAIN-UPDATE-FRAME /* Short Limit */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.ShortLimit MAIN-WIN
ON LEAVE OF FUNDS.ShortLimit IN FRAME MAIN-UPDATE-FRAME /* Short Limit */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.StatusCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.StatusCode MAIN-WIN
ON ENTRY OF FUNDS.StatusCode IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.StatusCode MAIN-WIN
ON HELP OF FUNDS.StatusCode IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
  &SCOPED-DEFINE DESC-FIELD    FDESC_STAT
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.StatusCode MAIN-WIN
ON LEAVE OF FUNDS.StatusCode IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
  &SCOPED-DEFINE TABLE-NAME        "FUND_STATUS"
  &SCOPED-DEFINE DESC-FIELD        FDESC_STAT
  &SCOPED-DEFINE DISPLAY-MSG       YES
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FUNDS.SwitchApplyAskFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUNDS.SwitchApplyAskFees MAIN-WIN
ON ENTRY OF FUNDS.SwitchApplyAskFees IN FRAME MAIN-UPDATE-FRAME /* Apply Ask Fees when Switching */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
/*FIND FIRST SYSENV NO-LOCK NO-ERROR.*/
Assign LC_Fiscal = GC_Fiscal
       LC_Year   = LC_Fiscal
       LD_Today  = TODAY
       CB_Months:LIST-ITEMS   = {incl\Months.i}
       CB_Months = ENTRY(MONTH(TODAY), LC_Months)
       CB_Months:PRIVATE-DATA = string(MONTH(TODAY),"99")
       iCBMonth = MONTH(TODAY)
       LL_fiscal = CAN-FIND(FIRST FUNDRATE WHERE FUNDRATE.RATEYear  = GC_Fiscal
                                             AND FUNDRATE.FUNDMonth = 1 NO-LOCK)
       LC_NextYear = STRING(INTEGER(GC_Fiscal) + 1, "9999")
       LL_NextYear = CAN-FIND(FIRST FUNDRATE WHERE FUNDRATE.RATEYear  = LC_NextYear
                                               AND FUNDRATE.FUNDMonth = 1 NO-LOCK).
IF LL_fiscal = NO AND NOT CAN-FIND(FIRST FUNDRATE WHERE FUNDRATE.RATEYear  = STRING(INTEGER(GC_Fiscal) - 1, "9999")
                                                    AND FUNDRATE.FUNDMonth = 1 NO-LOCK) THEN DO:
   LL_fiscal = YES.
END.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{Acc\Funds.msc}                  /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AskFees MAIN-WIN 
PROCEDURE AskFees :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   LC_Work = FUNDS.AskFees.
   RUN insur\FeeStruct.w(LC_Action, FUNDS.CUR_CODE, INPUT-OUTPUT LC_Work).
   IF LC_Action <> "view" AND RETURN-VALUE = "" THEN DO:
      FUNDS.AskFees = LC_Work.
   END.
   ASSIGN LL_AskFees    = (FUNDS.AskFees <> "")
          LL_AskFees:SCREEN-VALUE = STRING(LL_AskFees).

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BackOneYear MAIN-WIN 
PROCEDURE BackOneYear :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  ASSIGN LC_Fiscal = String(INTEGER(LC_Fiscal) - 1, "9999")
          LC_Year   = LC_Fiscal.
  DISPLAY LC_Year WITH FRAME MAIN-FRAME.
  IF CAN-FIND(FUNDRATE WHERE FUNDRATE.RATEYear   = LC_Fiscal
                         AND FUNDRATE.FUNDCode   = FUNDS.FUNDCODE
                         AND FUNDRATE.FUNDMonth  = INTEGER(CB_Months:PRIVATE-DATA)) THEN DO:
     APPLY "VALUE-CHANGED" TO MAIN-BRW.
     RETURN NO-APPLY.
  END.
  ELSE DO:
     ASSIGN LC_Fiscal = String(INTEGER(LC_Fiscal) + 1, "9999")
            LC_Year   = LC_Fiscal.
     RUN AppMsg IN DQ-LIB1 ("FD0102", "E", OUTPUT LC_WORK).
     DISPLAY LC_Year WITH FRAME MAIN-FRAME.
  END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BidFees MAIN-WIN 
PROCEDURE BidFees :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   LC_Work = FUNDS.BidFees.
   RUN insur\FeeStruct.w(LC_Action, FUNDS.CUR_CODE, INPUT-OUTPUT LC_Work).
   IF LC_Action <> "View" AND RETURN-VALUE = "" THEN DO:
      FUNDS.BidFees = LC_Work.
   END.
   ASSIGN LL_BidFees    = (FUNDS.BidFees <> "")
          LL_BidFees:SCREEN-VALUE = STRING(LL_BidFees).

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Calendars MAIN-WIN 
PROCEDURE Calendars :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN root\Holiday.w.
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.

   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRatesBrw MAIN-WIN 
PROCEDURE CreateRatesBrw :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF VAR i  AS INT NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO. 
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-RATES:
       DELETE T-RATES.
   END.
   dDate = LD_Start - 1.
   DO WHILE MONTH(LD_START) = LI_Month:
      IF LI_Month = MONTH(TODAY) AND LD_START > TODAY AND FUNDS.FUNDTYPE = "2" THEN LEAVE.
      ASSIGN i = DAY(LD_Start)
             dDate = dDate + 1.
      IF WEEKDAY(LD_START) = 2 AND 
         MONTH(LD_START) = LI_Month THEN DO:
         ASSIGN LI_WORK = LI_WORK + 1.
      END.
      CREATE T-RATES.
      ASSIGN T-RATES.T-Day = STRING(i, "99") + " - " +
                             Substr(ENTRY(WEEKDAY(LD_Start), LC_WeekDays),1,9)
             T-RATES.T-Date = dDate
             T-RATES.T-Week    = LI_Work
             T-RATES.T-Keyed   = (NOT FUNDS.PreAnnounced) AND 
                                 (FUNDRATE.Updatd_Rate[i] = "Y")
             T-RATES.T-NMLRate = FUNDRATE.SNMLVALUE[i]
             T-RATES.T-ASKRate = FUNDRATE.SASKVALUE[i]
             T-RATES.T-BIDRate = FUNDRATE.SBIDVALUE[i]
             LD_Start = LD_Start + 1.
      /*
      ASSIGN LC_Day   = Substr(ENTRY(WEEKDAY(LD_START), LC_WeekDays),1,9)
             LD_DIFF  = ((LD_BIDRate - FUNDRATE.SBIDVALUE[i]) / FUNDRATE.SBIDVALUE[i]) * 100
             LC_DIFF  = (IF LD_DIFF = 0 
                            THEN (IF LD_Start = TODAY THEN "           " ELSE "     same  ")
                            ELSE (IF LD_DIFF = ? THEN "           "
                                     ELSE String(LD_DIFF, " +>>>>9.99%")))
             LC_WORK  = (IF LD_START = TODAY THEN "**" ELSE 
                            (IF WEEKDAY(LD_START) = 1 THEN " ." ELSE "  ")) +
                                string(i,"99") + " " + LC_Day +
                                FILL(" ",10 - LENGTH(LC_Day)) +
                               String(FUNDRATE.SBIDVALUE[i], ">>>>>9.9999<<") +
                             LC_DIFF
             LD_DIFF  = ((LD_ASKRate - FUNDRATE.SASKVALUE[i]) / FUNDRATE.SASKVALUE[i]) * 100
             LC_DIFF  = (IF LD_DIFF = 0 
                            THEN (IF LD_Start = TODAY THEN "           " ELSE "     same  ")
                            ELSE (IF LD_DIFF = ? THEN      "           "
                                     ELSE String(LD_DIFF, " +>>>>9.99%")))
             LC_WORK = LC_WORK + " " + String(FUNDRATE.SASKVALUE[i], ">>>>>9.9999<<") + LC_DIFF
             LC_WORK = LC_WORK + " " + FUNDRATE.Updatd_Rate[DAY(LD_Start)]
             LL_WORK  = SEL_Rates:ADD-LAST(LC_WORK)
             LD_Start = LD_Start + 1.
      IF WEEKDAY(LD_START) = 2 AND 
         MONTH(LD_START) = LI_Month THEN DO:
         ASSIGN LI_WORK = LI_WORK + 1
                LL_WORK = SEL_Rates:ADD-LAST("Week " + string(LI_WORK, "9")).
      END.
      */
   END. /* END DO WHILE */   
   OPEN QUERY RATES-BRW FOR EACH T-RATES NO-LOCK.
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
  DISPLAY CB_Show LD_Today CB_Months LC_Year LD_NMLRate LD_BidRate LD_AskRate 
          cSource ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FUNDS THEN 
    DISPLAY FUNDS.Last_Update FUNDS.User_No 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done CB_Show 
         BN_Prev_Year BN_Next_Year MAIN-BRW Bn_CYCalendar CB_Months RATES-BRW 
         Btn_ViewFile LD_NMLRate LD_BidRate LD_AskRate Btn_Rates cSource 
         Bn_Interest Bn_Slpit Bn_Merge Bn_Retire Bn_UsedIn Bn_PlaceOrder 
         Bn_FundbAL Bn_FundStatement 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY cLegalFormDesc cClassDesc FDesc_Cur FDesc_Cal FDesc_Pin FAccDesc 
          LL_EntBidFees LL_AskFees LL_BidFees FDesc_Stat AcctypeDesc LL_fdetail 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FUNDS THEN 
    DISPLAY FUNDS.LoanAccount FUNDS.FundCode FUNDS.FundDesc FUNDS.FundType 
          FUNDS.OffFundCode FUNDS.ShortDesc FUNDS.LegalForm FUNDS.FundClass 
          FUNDS.DescFileName FUNDS.LocalFund FUNDS.AllowShort FUNDS.ShortLimit 
          FUNDS.LiquidStock FUNDS.Fund_Ac_Type FUNDS.CreatedOn 
          FUNDS.FirstOffering FUNDS.Cur_Code FUNDS.CalCode FUNDS.FundSrcPIN 
          FUNDS.FundSrcPINSeq FUNDS.PreAnnounced FUNDS.PlaceByAmt 
          FUNDS.EntMinBidUnits FUNDS.EntMinBidValue FUNDS.MaxFraction 
          FUNDS.OfferCoefficient FUNDS.MinAskUnits FUNDS.MinAskValue 
          FUNDS.MinBidUnits FUNDS.MinBidValue FUNDS.ComputeRates FUNDS.ASKRatio 
          FUNDS.BIDRatio FUNDS.MaxRateDiff FUNDS.MaxAskBidSpread 
          FUNDS.DealingFrq FUNDS.DealingDays FUNDS.DealingMonth FUNDS.StatusCode 
          FUNDS.StatusDate FUNDS.Low_Rate FUNDS.Mod_Rate FUNDS.Hgh_Rate 
          FUNDS.Tax_Rate FUNDS.BaseOnDividend 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE FUNDS.LoanAccount FUNDS.FundCode FUNDS.FundDesc FUNDS.FundType 
         FUNDS.OffFundCode FUNDS.ShortDesc FUNDS.LegalForm FUNDS.FundClass 
         FUNDS.DescFileName FUNDS.LocalFund FUNDS.AllowShort FUNDS.LiquidStock 
         FUNDS.Fund_Ac_Type FUNDS.FirstOffering FUNDS.Cur_Code FUNDS.CalCode 
         FUNDS.FundSrcPIN FUNDS.FundSrcPINSeq FUNDS.PreAnnounced 
         FUNDS.PlaceByAmt FUNDS.EntMinBidUnits FUNDS.EntMinBidValue 
         LL_EntBidFees Btn_EndBidFees FUNDS.MaxFraction FUNDS.OfferCoefficient 
         FUNDS.MinAskUnits FUNDS.MinAskValue LL_AskFees Btn_AskFees 
         FUNDS.MinBidUnits FUNDS.MinBidValue LL_BidFees Btn_BidFees 
         FUNDS.ComputeRates FUNDS.ASKRatio FUNDS.BIDRatio FUNDS.MaxRateDiff 
         FUNDS.MaxAskBidSpread FUNDS.DealingFrq FUNDS.DealingDays 
         FUNDS.DealingMonth FUNDS.StatusCode B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN cHelp 
         FUNDS.Low_Rate FUNDS.Mod_Rate FUNDS.Hgh_Rate FUNDS.Tax_Rate LL_fdetail 
         Btn_fdetail FUNDS.BaseOnDividend RDef RECT-8 RECT-9 REntities RType 
         RType-2 RValues RValues-2 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EntBidFees MAIN-WIN 
PROCEDURE EntBidFees :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   LC_Work = FUNDS.EntBidFees.
   RUN insur\FeeStruct.w(LC_Action,FUNDS.CUR_CODE, INPUT-OUTPUT LC_Work).
   IF LC_Action <> "View" AND RETURN-VALUE = "" THEN DO:
      FUNDS.EntBidFees = LC_Work.
   END.
   ASSIGN LL_EntBidFees = (FUNDS.EntBidFees <> "")
          LL_EntBidFees:SCREEN-VALUE = STRING(LL_EntBidFees).
END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ForwardOneYear MAIN-WIN 
PROCEDURE ForwardOneYear :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   Assign LC_Fiscal = String(INTEGER(LC_Fiscal) + 1, "9999")
          LC_Year   = LC_Fiscal.
   DISPLAY LC_Year WITH FRAME MAIN-FRAME.
   IF CAN-FIND(FUNDRATE WHERE FUNDRATE.RATEYear  = LC_Fiscal
                          AND FUNDRATE.FUNDCode  = FUNDS.FUNDCode
                          AND FUNDRATE.FUNDMonth = INTEGER(CB_Months:PRIVATE-DATA)) THEN DO:
      IF DATE(INTEGER(CB_Months:PRIVATE-DATA),1, INTEGER(LC_Fiscal)) <= TODAY THEN DO:
         APPLY "VALUE-CHANGED" TO MAIN-BRW.
         RETURN NO-APPLY.
      END.
      RUN AppMsg IN DQ-LIB1 ("FD0101", "E", OUTPUT LC_WORK).
      Assign LC_Fiscal = String(INTEGER(LC_Fiscal) - 1, "9999")
          LC_Year   = LC_Fiscal.
      DISPLAY LC_Year WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      Assign LC_Fiscal = String(INTEGER(LC_Fiscal) - 1, "9999")
             LC_Year   = LC_Fiscal.
      RUN AppMsg IN DQ-LIB1 ("FD0102", "E", OUTPUT LC_WORK).
      DISPLAY LC_Year WITH FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fundbalance MAIN-WIN 
PROCEDURE Fundbalance :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDbal.w (0,"",funds.fundcode).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE funddetail MAIN-WIN 
PROCEDURE funddetail :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   LC_Work = FUNDS.funddetail.
   IF LC_Action = "view" THEN DO:
       RUN UTIL\ViewEdit.w ("Fund Details","",LC_work).
   END.
   ELSE DO:
       RUN util\inpedit.w("Fund Details", "Specify you details to be added to the output", INPUT-OUTPUT LC_Work, INPUT-OUTPUT ll_work).
       IF RETURN-VALUE = "" OR NOT ll_work THEN DO:
           FUNDS.funddetail = LC_Work.
       END.
       ASSIGN LL_fdetail    = (FUNDS.funddetail <> "")
              LL_fdetail:SCREEN-VALUE = STRING(LL_fdetail).
   END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FundStatement MAIN-WIN 
PROCEDURE FundStatement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   def var ld_sdate as date no-undo.
   ld_sdate = date(LOOKUP(CB_Months, CB_Months:LIST-ITEMS),1,int(LC_Year)).
   ASSIGN Main-win:VISIBLE = no.
   RUN INSUR\FUNDS\FUNDSOA.w (0,"",funds.fundcode, LD_sDate).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FundUsage MAIN-WIN 
PROCEDURE FundUsage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFileName MAIN-WIN 
PROCEDURE GetFileName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN FileName = FUNDS.DescFileName.
   SYSTEM-DIALOG GET-FILE FileName
           TITLE "Choose The F/I Descriptive File"
                 FILTERS "HTML (*.htm *.html)"  "*.htm,*.html",
                         "Printer files (*.prn)"  "*.prn",
                         "Text files    (*.txt)"  "*.txt",
                         "All files     (*.*)"    "*.*",
                         "Excel Sheets  (*.xls)"  "*.xls",
                         "Word Documents(*.doc)"  "*.doc",
                         "Presentations (*.ppt)"  "*.ppt",
                         "Multimedia files (*.avi *.wav)" "*.avi,*.wav",
                         "Pictures (*.bmp)" "*.bmp",
                         "Help files (*.hlp *.chm)" "*.hlp,*.chm"
                 INITIAL-FILTER 1
                 DEFAULT-EXTENSION "*.html"
                 MUST-EXIST
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN "ERROR".
   ASSIGN FUNDS.DescFileName = LC(FileName).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InterestRates MAIN-WIN 
PROCEDURE InterestRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN insur\funds\FundRate.w (BUFFER FUNDS).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE leavefrq MAIN-WIN 
PROCEDURE leavefrq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   IF FUNDS.DealingFrq = "D" THEN DO:
      ASSIGN FUNDS.DealingDays = ""
             FUNDS.DealingMonth = 0.
      DISPLAY FUNDS.DealingDays FUNDS.DealingMonth WITH FRAME MAIN-UPDATE-FRAME.
      DISABLE FUNDS.DealingDays FUNDS.DealingMonth WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ENABLE FUNDS.DealingDays WITH FRAME MAIN-UPDATE-FRAME.
      IF INDEX("YHQ",FUNDS.DealingFrq) > 0 THEN DO:
         ENABLE FUNDS.DealingMonth  WITH FRAME MAIN-UPDATE-FRAME.
      END.
      ELSE do :
         assign FUNDS.DealingMonth = 0.
         DISABLE FUNDS.DealingMonth  WITH FRAME MAIN-UPDATE-FRAME. 
      end.
      IF INDEX("BW",FUNDS.DealingFrq) > 0 THEN DO:
         FUNDS.DealingDays:LABEL = "- Days of Week".
      END.
      ELSE DO:
         FUNDS.DealingDays:LABEL = "- Days of Month".
      END.
   END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LeavePinSeq MAIN-WIN 
PROCEDURE LeavePinSeq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF FUNDS.FundSrcPINSeq = 0 THEN RETURN "".
   FIND ACCOUNTS WHERE ACCOUNTS.PIN    = FUNDS.FundSrcPIN 
                  AND ACCOUNTS.PIN_Seq = FUNDS.FundSrcPINSeq NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCOUNTS THEN
     {incl\MsgErr.i "AC0102"}

  IF ACCOUNTS.Acc_Status = yes THEN        /* Stopped Account? */
        {incl\MsgErr.i "AC0103"}
   IF ACCOUNTS.Cur_Code <> FUNDS.Cur_Code THEN DO:
     MESSAGE "Account Must have Same Fund's Currency!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
   END.
   IF NOT (ACCOUNTS.GL_NO BEGINS "51") THEN DO:
      MESSAGE "Invalid Account No - Must Belong to a G/L starting with [51.]" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NextYearRates MAIN-WIN 
PROCEDURE NextYearRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "You're Creating Fund Rates for Fiscal Year:" LC_NextYear SKIP(1)
           "           Sure you want to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   DISABLE Bn_NxtYearRates WITH FRAME MAIN-FRAME.
   LL_NextYear = yes.
   RUN acc\NxtYrFDR.p (LC_NextYear).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   MESSAGE "Fund Rates for:" LC_NextYear "were Successfully Created."
      VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenDocument MAIN-WIN 
PROCEDURE OpenDocument :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO:
   IF AVAILABLE FUNDS AND
      FUNDS.DescFileName <> "" THEN DO:
      LC_Work = ENTRY(2,FUNDS.DescFileName,".").
      IF LOOKUP(LC_Work, "xls,doc,ppt,htm,html,hlp,chm,zip,avi,bmp,wav") > 0 THEN DO:
         RUN winapi\OpenDocument.p (FUNDS.DescFileName).
      END.
   END.
END.
RETURN "".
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
DO WITH FRAME MAIN-FRAME:
   IF cFundType = "0" THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH FUNDS NO-LOCK,
                 EACH CURRENCY OF FUNDS NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH FUNDS WHERE FUNDS.FundType = cFundType NO-LOCK,
                 EACH CURRENCY OF FUNDS NO-LOCK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-Month MAIN-WIN 
PROCEDURE OVC-Month :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   Assign CB_Months
          LI_WORK = LOOKUP(CB_Months, CB_Months:LIST-ITEMS)
          iCBMonth = LI_WORK.
   IF FUNDS.FundType > "1" AND
       iCBMonth > MONTH(TODAY) AND
      INTEGER(LC_FISCAL) = YEAR(TODAY) THEN DO:
      RUN AppMsg IN DQ-LIB1 ("FD0101", "E", OUTPUT LC_WORK).
      Assign LI_WORK = MONTH(TODAY)
             CB_Months:SCREEN-VALUE = ENTRY(LI_WORK, LC_Months)
             CB_Months.
   END.
   Assign CB_Months:PRIVATE-DATA = STRING(LI_WORK, "99").
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PlaceOrder MAIN-WIN 
PROCEDURE PlaceOrder :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetHelp MAIN-WIN 
PROCEDURE SetHelp :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pHelp AS CHAR NO-UNDO.

DO WITH FRAME MAIN-UPDATE-FRAME:
   IF TRIM(pHelp) = "" OR
      SUBSTR(pHelp,1,5) <> "View:" THEN
      cHelp:SCREEN-VALUE = "".
   ELSE
      cHelp:SCREEN-VALUE = SUBSTR(pHelp,6). 
   IF cHelp:SENSITIVE = no THEN
      cHelp:SENSITIVE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRatesBrw MAIN-WIN 
PROCEDURE SetRatesBrw :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE T-RATES THEN DO:
      IF LL_EnterRates AND
         T-RATES.T-Day BEGINS STRING(DAY(TODAY),"99") THEN DO:
         ASSIGN T-RATES.T-DAY:FGCOLOR IN BROWSE RATES-BRW = 1
                T-RATES.T-DAY:BGCOLOR IN BROWSE RATES-BRW = 14.
      END.
      IF T-RATES.T-Keyed = yes AND FUNDS.FundType = "2" THEN DO:
         ASSIGN T-RATES.T-Keyed:FGCOLOR IN BROWSE RATES-BRW = 14
                T-RATES.T-Keyed:BGCOLOR IN BROWSE RATES-BRW = 2.
      END.
      ELSE DO:
         ASSIGN T-RATES.T-Keyed:FGCOLOR IN BROWSE RATES-BRW = 2.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SwitchFees MAIN-WIN 
PROCEDURE SwitchFees :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   LC_Work = FUNDS.SwitchingFees.
   RUN insur\FeeStruct.w(LC_Action, FUNDS.CUR_CODE, INPUT-OUTPUT LC_Work).
   IF LC_Action <> "View" AND RETURN-VALUE = "" THEN DO:
      FUNDS.SwitchingFees = LC_Work.
   END.
   ASSIGN LL_SwitchingFees    = (FUNDS.SwitchingFees <> "")
          LL_SwitchingFees:SCREEN-VALUE = STRING(LL_SwitchingFees).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateRates MAIN-WIN 
PROCEDURE UpdateRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_BIDNewRate AS DEC  DECIMALS 7 NO-UNDO.
DEF VAR LD_ASKNewRate AS DEC  DECIMALS 7 NO-UNDO.
DEF VAR dDiff AS DEC  DECIMALS 7 NO-UNDO.

DO WITH FRAME MAIN-FRAME:

   ASSIGN LD_BIDNewRate = DEC(ld_BIDRate:SCREEN-VALUE)
          LD_ASKNewRate = DEC(ld_ASKRate:SCREEN-VALUE).
   IF LD_BIDNewRate > LD_ASKNewRate THEN DO:
      MESSAGE "BID Price Cannot be Greater than ASK Price!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_BidRate.
      RETURN "ERROR".
   END.
   IF FUNDS.MaxAskBidSpread > 0 THEN DO:
      dDiff = LD_ASKNewRate - LD_BIDNewRate.
      IF dDiff > FUNDS.MaxAskBidSpread THEN DO:
         LL_Work = no.
         MESSAGE "New BID/ASK Values Exceeds Maximum Defined Spread!" SKIP(1)
                 "         Sure you would to Proceed?" SKIP(1) 
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "BID/ASK Prices Tolerance Exceeded!"
          UPDATE LL_Work.
         IF NOT LL_Work THEN DO:
            IF LD_NMLRate:SENSITIVE THEN
               APPLY "ENTRY" TO LD_BidRate.
            ELSE
               APPLY "ENTRY" TO LD_NMLRate.
            RETURN "ERROR".
         END.
      END.
   END.
   dDiff = LD_BIDRate - LD_BIDNewRate.
   IF dPriceVarTolerance >0 AND
      ABSOLUTE(dDiff) > dPriceVarTolerance AND
      LD_BIDRate > 0 THEN DO:
      LL_Work = no.
      MESSAGE "New BID Price Exceeds Price Variation Tolerance!" SKIP(1)
              "Sure you would to Proceed?" SKIP(1) 
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Price Variation Tolerance Exceeded!"
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         APPLY "ENTRY" TO LD_BidRate.
         RETURN "ERROR".
      END.
   END.

   dDiff = LD_AskRate - LD_AskNewRate.
   IF ABSOLUTE(dDiff) > dPriceVarTolerance AND
      LD_AskRate > 0 THEN DO:
      LL_Work = no.
      MESSAGE "New ASK Price Exceeds Price Variation Tolerance!" SKIP(1)
              "Sure you would to Proceed?" SKIP(1) 
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Price Variation Tolerance Exceeded!"
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         APPLY "ENTRY" TO LD_AskRate.
         RETURN "ERROR".
      END.
   END.

   {incl\wait.i}

   ASSIGN LC_WORK = "Updating Fund Prices -  Please wait...".
   RUN lib\Message.p (MAIN-WIN, LC_WORK, MSG-FONT, MSG-COLOR, yes, yes, INPUT-OUTPUT WH_WORK).
   RUN Update_Rates.
   RUN lib\Message.p (MAIN-WIN, "", MSG-FONT, MSG-COLOR, yes, yes, INPUT-OUTPUT WH_WORK).
   FIND FUNDS WHERE RECID(FUNDS) = MAIN-REC NO-LOCK NO-ERROR.
   GET NEXT MAIN-BRW NO-LOCK NO-WAIT.
   IF AVAILABLE FUNDS THEN REPOSITION MAIN-BRW TO RECID RECID(FUNDS).
   ELSE                    REPOSITION MAIN-BRW TO RECID MAIN-REC.
   MAIN-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO LD_BIDRate.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Rates MAIN-WIN 
PROCEDURE Update_Rates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iMonth                    AS INT  NO-UNDO.
DEF VAR iFrom                     AS INT  NO-UNDO.
DEF VAR iDay                      AS INT  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   DO TRANSACTION:
      FIND FUNDS WHERE RECID(FUNDS) = MAIN-REC EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE FUNDS THEN
         {incl\MsgRNA.i "CY9001"}
      Assign FUNDS.Last_Update = Today
             FUNDS.User_No     = GI_UserNo.
      DO iMonth = Month(Today) TO 12:
        FOR EACH FUNDRATE WHERE FUNDRATE.RateYear = GC_Fiscal
                           AND FUNDRATE.FUNDCode  = FUNDS.FUNDCode
                           AND FUNDRATE.FUNDMonth = iMonth EXCLUSIVE:
            ASSIGN iFrom = (IF iMonth = Month(Today) THEN Day(Today) ELSE 1).
            IF iMonth = Month(Today) THEN 
               Assign iDay = Day(Today)
                      FUNDRATE.Updatd_Rate[iDay] = "Y".
            DO iDay = iFrom TO 31:
               ASSIGN SBIDVALUE[iDay] = DEC(LD_BIDRate:SCREEN-VALUE)
                      SASKVALUE[iDay] = DEC(LD_ASKRate:SCREEN-VALUE)
                      SNMLVALUE[iDay] = DEC(LD_NMLRate:SCREEN-VALUE).
            END.
        END.
      END.
      RUN SYSLOG IN DQ-LIB1 ("Fund Rate(" + FUNDS.FUNDCode + ")= BID:" +
                              string(DEC(LD_BIDRate:SCREEN-VALUE), ">>>>>9.99999<<") + " ASK:" +
                              string(DEC(LD_ASKRate:SCREEN-VALUE), ">>>>>9.99999<<") + " NML:" +
                              string(DEC(LD_NMLRate:SCREEN-VALUE), ">>>>>9.99999<<")
                            ) .
      IF LL_NextYear THEN DO:
         DO iMonth = 1 TO 12:
           FOR EACH FUNDRATE WHERE FUNDRATE.RateYear   = LC_NextYear
                               AND FUNDRATE.FUNDCode   = FUNDS.FUNDCode
                               AND FUNDRATE.FUNDMonth >= iMonth EXCLUSIVE:
               DO iDay = 1 TO 31:
                  ASSIGN SBIDVALUE[iDay] = DEC(LD_BIDRate:SCREEN-VALUE)
                         SASKVALUE[iDay] = DEC(LD_ASKRate:SCREEN-VALUE)
                         SNMLVALUE[iDay] = DEC(LD_NMLRate:SCREEN-VALUE).
               END.
           END.
         END.
         RUN SYSLOG IN DQ-LIB1 (LC_NextYear + " Fund Rate(" + FUNDS.FUNDCode + ")= BID:" +
                                 string(DEC(LD_BIDRate:SCREEN-VALUE), ">>>>>9.99999<<") + " ASK:" + 
                                 string(DEC(LD_ASKRate:SCREEN-VALUE), ">>>>>9.99999<<") + " NML:" + 
                                 string(DEC(LD_NMLRate:SCREEN-VALUE), ">>>>>9.99999<<")
                               ).
      END.
   END. /* End Do Transaction */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VC_BRW MAIN-WIN 
PROCEDURE VC_BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iDay AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_UsedFund = CAN-FIND(FIRST PRODFUND WHERE PRODFUND.FundCode = FUNDS.FundCode NO-LOCK)
          cFileName = FUNDS.DescFileName.
   DISPLAY cFundName cSource cFileName FUNDS.FundType.
   ASSIGN Btn_Rates:Sensitive = no
          FUNDS.FundType:Sensitive = yes
          dPriceVarTolerance = FUNDS.MaxRateDiff 
          Btn_ViewFile:Sensitive = (cFileName <> "")
          CB_Months:INNER-LINES = 12
          Bn_NxtYearRates:SENSITIVE = (LL_fiscal = no) OR
                                      ((LL_NextYear = no) AND
                                       ((MONTH(TODAY) = 12) OR
                                       ((MONTH(TODAY) = 11) AND (DAY(TODAY) > 15)))
                                      )
          LC_work = (IF LL_fiscal = NO THEN GC_Fiscal ELSE LC_NextYear)
          Bn_NxtYearRates:LABEL   = "Create " + LC_work + " Tables"
          Bn_NxtYearRates:TOOLTIP = "Create " + LC_work + " Tables".
   IF FUNDS.FUNDTYPE = "3" THEN DO:
      HIDE cHdr LD_NMLRATE LD_BIDRATE LD_ASKRate Btn_Rates FUNDS.Last_Update FUNDS.User_No
        IN FRAME MAIN-FRAME. 
      DISABLE Bn_Merge Bn_PlaceOrder Bn_Retire Bn_Slpit Bn_UsedIn
         WITH FRAME MAIN-FRAME.
      ASSIGN LD_Work = 1.00
             CB_Months:SENSITIVE = no
             BN_Next_Year:SENSITIVE = no
             BN_Prev_Year:SENSITIVE = no
             Bn_PlaceOrder:SENSITIVE = no
             Bn_Interest:SENSITIVE = no.
      CLOSE QUERY RATES-BRW.
   END.
   ELSE        
    DO WITH FRAME MAIN-FRAME:
       ASSIGN CB_Months:SENSITIVE = yes
              BN_Next_Year:SENSITIVE = (ENTRY(1,BN_Next_Year:PRIVATE-DATA) = "1")
              BN_Prev_Year:SENSITIVE = (ENTRY(1,BN_Prev_Year:PRIVATE-DATA) = "1")
              Bn_PlaceOrder:SENSITIVE = (FUNDS.FundType = "2") AND (ENTRY(1,Bn_PlaceOrder:PRIVATE-DATA) = "1")
              Bn_Interest:SENSITIVE = (FUNDS.FundType = "1") AND FUNDS.PreAnnounced = yes AND 
                                      (ENTRY(1,Bn_PlaceOrder:PRIVATE-DATA) = "1")
              Bn_FundStatement:SENSITIVE = (ENTRY(1,Bn_FundStatement:PRIVATE-DATA) = "1")
              Bn_UsedIn:SENSITIVE = (ENTRY(1,Bn_UsedIn:PRIVATE-DATA) = "1").
       IF (FUNDS.FUNDTYPE = "2" AND
           DATE(iCBMonth,1,INTEGER(LC_Year)) > TODAY) THEN DO:
           Assign LI_WORK = MONTH(TODAY)
                  CB_Months:SCREEN-VALUE = ENTRY(LI_WORK, LC_Months)
                  CB_Months
                  CB_Months:PRIVATE-DATA = STRING(LI_WORK, "99").
           APPLY "VALUE-CHANGED" TO MAIN-BRW.
       END.
       DISPLAY cHdr LD_NMLRATE LD_BIDRATE LD_ASKRate Btn_Rates FUNDS.Last_Update FUNDS.User_No
          WITH FRAME MAIN-FRAME.
       iDay = Day(TODAY).
          FIND FUNDRATE WHERE FUNDRATE.RATEYear  = GC_Fiscal 
                          AND FUNDRATE.FUNDCODE  = FUNDS.FUNDCODE
                          AND FUNDRATE.FUNDMONTH = Month(TODAY) NO-LOCK NO-ERROR.
          IF AVAILABLE FUNDRATE
             THEN ASSIGN LD_NMLRate = FUNDRATE.SNMLValue[iDay]
                         LD_NMLRate:SCREEN-VALUE = string(LD_NMLRate, ">>>,>>9.99<<<<<")
                         LD_BIDRate = FUNDRATE.SBIDVALUE[iDay]
                         LD_BIDRate:SCREEN-VALUE = string(LD_BIDRate, ">>>,>>9.99<<<<<")
                         LD_ASKRate = FUNDRATE.SASKVALUE[iDay]
                         LD_ASKRate:SCREEN-VALUE = string(LD_ASKRate, ">>>,>>9.99<<<<<").
             ELSE ASSIGN LD_NMLRate = 0
                         LD_NMLRate:SCREEN-VALUE = "0.00"
                         LD_BIDRate = 0
                         LD_BIDRate:SCREEN-VALUE = "0.00"
                         LD_ASKRate = 0
                         LD_ASKRate:SCREEN-VALUE = "0.00".
          ASSIGN LD_WBIDRate = LD_BIDRate
                 LD_WASKRate = LD_ASKRate
                 LD_WNMLRate = LD_NMLRate.
       IF FUNDS.FundType = "2" THEN DO:
          ENABLE Bn_Merge Bn_PlaceOrder Bn_Retire Bn_Slpit Bn_UsedIn
            WITH FRAME MAIN-FRAME.
       END.
       ELSE DO:
          DISABLE Bn_Merge Bn_PlaceOrder Bn_Retire Bn_Slpit WITH FRAME MAIN-FRAME.
          ENABLE Bn_UsedIn WITH FRAME MAIN-FRAME.
       END.
       IF INTEGER(CB_Months:PRIVATE-DATA) = MONTH(TODAY) AND
          INTEGER(LC_Fiscal) = YEAR(TODAY) THEN DO:
          ASSIGN RATES-BRW:BGCOLOR = 15
                 LL_EnterRates = yes AND (FUNDS.PreAnnounced = no)
                 LD_NMLRate:Sensitive = LL_EnterRates AND (ENTRY(1,Btn_Rates:PRIVATE-DATA) = "1") AND (FUNDS.STATUSCODE = "")
                                        AND FUNDS.ComputeRates
                 LD_BIDRate:Sensitive = LL_EnterRates AND (ENTRY(1,Btn_Rates:PRIVATE-DATA) = "1") AND (FUNDS.STATUSCODE = "")                                         AND FUNDS.ComputeRates = no
                 LD_ASKRate:Sensitive = LL_EnterRates AND (ENTRY(1,Btn_Rates:PRIVATE-DATA) = "1") AND (FUNDS.STATUSCODE = "")
                                        AND FUNDS.ComputeRates = no.
       END.
       ELSE DO WITH FRAME MAIN-FRAME:
          ASSIGN RATES-BRW:BGCOLOR = 8
                 LL_EnterRates = no
                 LD_BIDRate:SENSITIVE = no
                 LD_ASKRate:SENSITIVE = no
                 LD_NMLRate:SENSITIVE = no
                 Btn_Rates:SENSITIVE = no.
          FIND FUNDRATE WHERE FUNDRATE.RATEYear = LC_Fiscal 
                         AND FUNDRATE.FUNDCode  = FUNDS.FUNDCode
                         AND FUNDRATE.FUNDMonth = INTEGER(CB_Months:PRIVATE-DATA)
                        NO-LOCK NO-ERROR.
          IF NOT AVAILABLE FUNDRATE THEN DO:
             RUN AppMsg IN DQ-LIB1 ("FD0102", "E", OUTPUT LC_WORK).
             CLOSE QUERY RATES-BRW.
             RETURN.
          END.
       END.
       ASSIGN LI_Month = INTEGER(CB_Months:PRIVATE-DATA)
              LD_Start = date(LI_Month, 1, INTEGER(LC_Fiscal))
              LI_WORK  = (IF WEEKDAY(LD_START) = 1 THEN 0 ELSE 1).

       RUN CreateRatesBrw.

    END. /* END DO FRAME MAIN-FRAME */
END. /* END DO FRAME MAIN-FRAME */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE YearRates MAIN-WIN 
PROCEDURE YearRates :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "You're Creating Fund Rates for Fiscal Year:" GC_Fiscal SKIP(1)
           "           Sure you want to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   DISABLE Bn_NxtYearRates WITH FRAME MAIN-FRAME.
   LL_fiscal = yes.
   RUN acc\NxtYrFDR.p (GC_Fiscal).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   MESSAGE "Fund Rates for:" GC_Fiscal "were Successfully Created."
      VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

