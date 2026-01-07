&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-FUNDS FOR FUNDS.
DEFINE BUFFER B-PRFIPROF FOR PRFIPROF.
DEFINE BUFFER B-PRODFUND FOR PRODFUND.
DEFINE TEMP-TABLE T-PROFILE NO-UNDO LIKE ACBAL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\Funds\StrFund.w
      PURPOSE:  Fund Strategy
   PARAMETERS:  Input        Pc_Prod , Pi_Str
                Output       Pc_Return
       AUTHOR:  J.Roukoz
      CREATED:  December 06, 2001
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           PRODFUND
&SCOPED-DEFINE MAIN-TABLE       PRODFUND
&SCOPED-DEFINE MAIN-KEY         PRODFUND.Product
&SCOPED-DEFINE MAIN-KEY1        PRODFUND.Str_No
&SCOPED-DEFINE MAIN-KEY2        PRODFUND.FundCode
&SCOPED-DEFINE MAIN-LOG         TRIM(PRODFUND.Product) + "-" + String(PRODFUND.Str_No,"9999") + "-" + PRODFUND.FundCode
&SCOPED-DEFINE MAIN-WHERE       WHERE PRODFUND.Product = PC_PROD AND PRODFUND.STR_NO  = PI_STR NO-LOCK,~
                                EACH FUNDS     WHERE FUNDS.FundCode = PRODFUND.FundCode NO-LOCK,~
                                EACH CURRENCY  WHERE CURRENCY.Cur_Code = Funds.Cur_Code

&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_PROD F_PDESC FDESC_STAT cFundType cHelp
&SCOPED-DEFINE BUTTONS-2        Btn_BidFees Btn_AskFees Btn_SwitchFees Btn_MgtFees Btn_InvstFees
&SCOPED-DEFINE BUT2-LIST        Btn_BidFees,Btn_AskFees,Btn_SwitchFees,Btn_MgtFees,Btn_InvstFees
&SCOPED-DEFINE MKL              PRODFUND.FundCode
&SCOPED-DEFINE M-DEL-MSG        "Product no: " + PRODFUND.Product + "-" ~
                                + String(PRODFUND.Str_No,"9999")  + "-" ~
                                + PRODFUND.FundCode  SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            PRODFUND.FundCode:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         PRODFUND.FundCode
&SCOPED-DEFINE M-NXT-P          PRODFUND.MinPct
&SCOPED-DEFINE RETURN-LIST      PRODFUND.DealingFrq,PRODFUND.DivDeclFrq,PRODFUND.FundMand,PRODFUND.MgtFeeFrq,LL_BidFees,LL_AskFees,LL_SwitchFees,LL_MgtFees,LL_InvstFees
&SCOPED-DEFINE CAPS-LIST        PRODFUND.FundCode
&SCOPED-DEFINE MAIN-VALIDATE    Insur\Funds\StrFund.VLD
/* &SCOPED-DEFINE MANDATORY-LIST */


/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT  PARAMETER Pc_Prod   AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER Pi_Str    AS INT NO-UNDO.
    DEF INPUT  PARAMETER Pc_MODE  AS CHAR NO-UNDO.
    
&ELSE
   DO:
      DEF VAR Pc_Prod   AS CHAR NO-UNDO.
      DEF VAR Pi_Str    AS INT  NO-UNDO.
      DEF VAR Pc_MODE   AS CHAR /* INIT "VIEW" */ NO-UNDO.
      
      FIND FIRST ALPSTR  where alpstr.product = "VUP" NO-LOCK NO-ERROR.
      IF AVAILABLE ALPSTR THEN DO:
         ASSIGN  PC_PROD = ALPSTR.Product
                 PI_STR  = ALPSTR.Str_No.
      END.
   END.
&ENDIF

{incl\TM-Init.i}

DEF VAR LL_CanDoProfiles AS LOG NO-UNDO.
DEF VAR LL_SavedPct      AS LOG NO-UNDO.

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

{incl\GetCur.i}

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
&Scoped-define INTERNAL-TABLES PRODFUND FUNDS CURRENCY T-PROFILE PRFIPROF

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODFUND.FundCode FUNDS.FundDesc ~
CURRENCY.Cur_Short PRODFUND.FundMand PRODFUND.MinPct PRODFUND.MaxPct ~
FUNDS.LocalFund ~
ENTRY(INTEGER(FUNDS.FundType) + 1, ",General Fund,Investment Fund,Currency Fund") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PRODFUND ~
      WHERE PRODFUND.Product = PC_PROD AND PRODFUND.STR_NO  = PI_STR NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = PRODFUND.FundCode NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.Cur_Code NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODFUND ~
      WHERE PRODFUND.Product = PC_PROD AND PRODFUND.STR_NO  = PI_STR NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = PRODFUND.FundCode NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODFUND FUNDS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODFUND
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW FUNDS
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for BROWSE PCT-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-PCT-BRW T-PROFILE.AB_Month FUNDS.FundDesc ~
T-PROFILE.FC_Debit 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PCT-BRW T-PROFILE.FC_Debit 
&Scoped-define ENABLED-TABLES-IN-QUERY-PCT-BRW T-PROFILE
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-PCT-BRW T-PROFILE
&Scoped-define QUERY-STRING-PCT-BRW FOR EACH T-PROFILE NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-PROFILE.AB_Month NO-LOCK
&Scoped-define OPEN-QUERY-PCT-BRW OPEN QUERY PCT-BRW FOR EACH T-PROFILE NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-PROFILE.AB_Month NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PCT-BRW T-PROFILE FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-PCT-BRW T-PROFILE
&Scoped-define SECOND-TABLE-IN-QUERY-PCT-BRW FUNDS


/* Definitions for BROWSE PROF-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROF-BRW PRFIPROF.ProfileNo ~
PRFIPROF.ProfileDesc ~
( IF PRFIPROF.ProfileStatus = "" THEN ("")  ELSE (IF PRFIPROF.ProfileStatus = "I" THEN "Invalid" ELSE "Stopped") ) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROF-BRW 
&Scoped-define QUERY-STRING-PROF-BRW FOR EACH PRFIPROF ~
      WHERE PRFIPROF.Product = PC_Prod ~
 AND PRFIPROF.Str_No = PI_Str NO-LOCK
&Scoped-define OPEN-QUERY-PROF-BRW OPEN QUERY PROF-BRW FOR EACH PRFIPROF ~
      WHERE PRFIPROF.Product = PC_Prod ~
 AND PRFIPROF.Str_No = PI_Str NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROF-BRW PRFIPROF
&Scoped-define FIRST-TABLE-IN-QUERY-PROF-BRW PRFIPROF


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-PROF-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW PROF-BRW PCT-BRW cError 
&Scoped-Define DISPLAYED-OBJECTS cError ORDER-FILL Lc_PName dLocalPct 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 PRODFUND.DivDeclFrq PRODFUND.FundMand PRODFUND.MinPct ~
PRODFUND.MaxPct PRODFUND.MinGuar PRODFUND.MinAskUnits PRODFUND.MinAskValue ~
LL_AskFees PRODFUND.MinBidUnits PRODFUND.MinBidValue LL_BidFees ~
PRODFUND.DealingFrq PRODFUND.SwitchMinUnits PRODFUND.SwitchMinValue ~
LL_SwitchFees PRODFUND.SwitchApplyAskFee PRODFUND.MinBalUnits ~
PRODFUND.MinBalValue LL_MgtFees PRODFUND.OrderDelay PRODFUND.MgtFeeFrq ~
LL_InvstFees PRODFUND.OrderSaleDelay PRODFUND.DealingDays ~
PRODFUND.SwitchSaleDelay PRODFUND.DealingMonth PRODFUND.SwitchPurDelay ~
PRODFUND.NextSwitchDelay PRODFUND.HoldingDelay PRODFUND.SwitchPlaDelay 
&Scoped-define List-5 PRODFUND.DivDeclFrq PRODFUND.MinGuar 
&Scoped-define List-6 PRODFUND.MinAskUnits PRODFUND.MinBidUnits ~
PRODFUND.SwitchMinUnits PRODFUND.MinBalUnits 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-PCT-BRW 
       MENU-ITEM m_Edit_Percentages LABEL "Edit Percentages..."
       RULE
       MENU-ITEM m_Save_Percentages LABEL "Save Percentages...".

DEFINE MENU POPUP-MENU-PROF-BRW 
       MENU-ITEM m_Create_New_Profile LABEL "Create New Profile..."
       MENU-ITEM m_Edit_Profile_Description LABEL "Edit Profile Description..."
       RULE
       MENU-ITEM m_Delete_Profile LABEL "Delete Profile..."
       MENU-ITEM m_Stop_Profile LABEL "Stop Profile..."
       RULE
       MENU-ITEM m_Re-Active_Profile LABEL "Re-Active Profile...".


/* Definitions of the field level widgets                               */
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

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_d":U
     LABEL "Save Profile Pct":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Profile Distribution".

DEFINE VARIABLE cError AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 63.6 BY 1.43
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE cMsg AS CHARACTER FORMAT "X(256)":U INITIAL "Right-Click for Actions" 
      VIEW-AS TEXT 
     SIZE 21.2 BY .62
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE dLocalPct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Minimum Investment % in Local Funds" 
      VIEW-AS TEXT 
     SIZE 10.8 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE Lc_PName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 72.2 BY .91
     BGCOLOR 14 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 5 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 133.2 BY 2.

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
     LABEL "Ask / Purchase Fees..." 
     SIZE 26.6 BY 1.05
     FONT 4.

DEFINE BUTTON Btn_BidFees 
     LABEL "Bid / Sale Fees..." 
     SIZE 26.6 BY 1.05
     FONT 4.

DEFINE BUTTON Btn_InvstFees 
     LABEL "R/I Mgt. Fees..." 
     SIZE 26.6 BY 1.05
     FONT 4.

DEFINE BUTTON Btn_MgtFees 
     LABEL "Managment Fees..." 
     SIZE 26.6 BY 1.05
     FONT 4.

DEFINE BUTTON Btn_SwitchFees 
     LABEL "Switching Fees..." 
     SIZE 26.6 BY 1.05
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
     SIZE 49.2 BY 4.57
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cFundType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Type" 
      VIEW-AS TEXT 
     SIZE 20 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE FDesc_Stat AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 37 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Fund_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 67.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_cdesc AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 9 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_PDESC AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 67.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PROD AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-27
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.8 BY 3.76.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.8 BY 6.48.

DEFINE RECTANGLE RECT-29
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.8 BY 9.86.

DEFINE RECTANGLE RECT-30
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 97 BY 5.38.

DEFINE RECTANGLE RECT-31
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.8 BY 1.48.

DEFINE RECTANGLE RECT-32
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.8 BY 3.76.

DEFINE RECTANGLE RECT-33
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 52.8 BY 9.86.

DEFINE RECTANGLE RECT-34
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.8 BY 1.62.

DEFINE RECTANGLE RECT-35
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.8 BY 14.71.

DEFINE RECTANGLE RECT-36
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.4 BY 7.86.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 75.6 BY 1.81.

DEFINE VARIABLE LL_AskFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1.14 NO-UNDO.

DEFINE VARIABLE LL_BidFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1.14 NO-UNDO.

DEFINE VARIABLE LL_InvstFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1.14 NO-UNDO.

DEFINE VARIABLE LL_MgtFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1.14 NO-UNDO.

DEFINE VARIABLE LL_SwitchFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY 1.14 NO-UNDO.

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
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      PRODFUND, 
      FUNDS, 
      CURRENCY SCROLLING.

DEFINE QUERY PCT-BRW FOR 
      T-PROFILE, 
      FUNDS SCROLLING.

DEFINE QUERY PROF-BRW FOR 
      PRFIPROF SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODFUND.FundCode COLUMN-LABEL " Fin. Inst. Code" FORMAT "X(15)":U
            COLUMN-FONT 4
      FUNDS.FundDesc COLUMN-LABEL " Financial Instrument" FORMAT "X(57)":U
            WIDTH 55.2 COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL " C / Y" FORMAT "X(7)":U
            COLUMN-FONT 4
      PRODFUND.FundMand COLUMN-LABEL "Mand?" FORMAT "yes/":U COLUMN-FGCOLOR 12
      PRODFUND.MinPct COLUMN-LABEL " Min. %" FORMAT ">>9.99":U
      PRODFUND.MaxPct COLUMN-LABEL " Max. %" FORMAT ">>9.99":U
      FUNDS.LocalFund COLUMN-LABEL "Local" FORMAT "yes/":U COLUMN-FGCOLOR 9
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 4
      ENTRY(INTEGER(FUNDS.FundType) + 1, ",General Fund,Investment Fund,Currency Fund") COLUMN-LABEL " Instrument Type" FORMAT "X(17)":U
            WIDTH 15.8 COLUMN-FGCOLOR 7 COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 8 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 133 BY 9.86
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE PCT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PCT-BRW MAIN-WIN _STRUCTURED
  QUERY PCT-BRW NO-LOCK DISPLAY
      T-PROFILE.AB_Month COLUMN-LABEL " F / I  Code" FORMAT "X(10)":U
            LABEL-FGCOLOR 14 LABEL-BGCOLOR 1
      FUNDS.FundDesc COLUMN-LABEL " Financial Instrument" FORMAT "X(35)":U
            WIDTH 35.2
      T-PROFILE.FC_Debit COLUMN-LABEL " %Allocation" FORMAT ">>9.99 %":U
            WIDTH 11.4 COLUMN-FONT 8
  ENABLE
      T-PROFILE.FC_Debit
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 63.8 BY 5.05
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE PROF-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROF-BRW MAIN-WIN _STRUCTURED
  QUERY PROF-BRW DISPLAY
      PRFIPROF.ProfileNo COLUMN-LABEL " Seq#" FORMAT ">>9":U COLUMN-FONT 8
      PRFIPROF.ProfileDesc COLUMN-LABEL " Profile Description" FORMAT "X(47)":U
            WIDTH 46
      ( IF PRFIPROF.ProfileStatus = "" THEN ("") 
ELSE (IF PRFIPROF.ProfileStatus = "I" THEN "Invalid" ELSE "Stopped") ) COLUMN-LABEL "  S t a t u s" FORMAT "X(9)":U
            WIDTH 11 COLUMN-FGCOLOR 12 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 69 BY 7.52
         FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_PROD AT ROW 1.48 COL 25.6 COLON-ALIGNED
     F_PDESC AT ROW 1.48 COL 46 COLON-ALIGNED NO-LABEL
     PRODFUND.DivDeclFrq AT ROW 1.76 COL 118 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Monthly", "M":U,
"Quarterly", "Q":U,
"Half-Yearly", "H":U,
"Yearly", "Y":U
          SIZE 14.8 BY 3.19
          FGCOLOR 1 FONT 4
     PRODFUND.FundCode AT ROW 2.57 COL 25.6 COLON-ALIGNED
          LABEL "Financial Instrument" FORMAT "X(20)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 20 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Fund_Desc AT ROW 2.57 COL 46 COLON-ALIGNED NO-LABEL
     PRODFUND.FundMand AT ROW 3.67 COL 48.2
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY 1
          FGCOLOR 1 FONT 4
     PRODFUND.MinPct AT ROW 3.67 COL 74.8 COLON-ALIGNED FORMAT ">>9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODFUND.MaxPct AT ROW 3.67 COL 103.2 COLON-ALIGNED
          LABEL "Max. Pct" FORMAT ">>9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODFUND.MinGuar AT ROW 5.24 COL 121 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Minimum Guaranteed Rate"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODFUND.MinAskUnits AT ROW 5.48 COL 20.6 COLON-ALIGNED
          LABEL "Min. Purchase"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODFUND.MinAskValue AT ROW 5.48 COL 35.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LL_AskFees AT ROW 5.48 COL 55.8
     Btn_AskFees AT ROW 5.48 COL 60.4 HELP
          "Press to Define Fees Structure"
     PRODFUND.MinBidUnits AT ROW 6.57 COL 20.6 COLON-ALIGNED
          LABEL "Min. Sale"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODFUND.MinBidValue AT ROW 6.57 COL 35.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LL_BidFees AT ROW 6.57 COL 55.8
     Btn_BidFees AT ROW 6.57 COL 60.4 HELP
          "Press to Define Fees Structure"
     PRODFUND.DealingFrq AT ROW 6.91 COL 89.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "As per Product", "",
"Daily", "D":U,
"Weekly", "W":U,
"Bi-Weekly", "B":U,
"Monthly", "M":U,
"Quarterly", "Q":U,
"Half-Yearly", "H":U,
"Yearly", "Y":U
          SIZE 19.2 BY 6.52
          FGCOLOR 1 FONT 4
     PRODFUND.SwitchMinUnits AT ROW 7.67 COL 20.6 COLON-ALIGNED
          LABEL "Min. Switching"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODFUND.SwitchMinValue AT ROW 7.67 COL 35.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LL_SwitchFees AT ROW 7.67 COL 55.8
     Btn_SwitchFees AT ROW 7.67 COL 60.4 HELP
          "Press to Define Fees Structure"
     PRODFUND.SwitchMaxUnits AT ROW 8.76 COL 20.6 COLON-ALIGNED
          LABEL "Max. Switching"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 135.2 BY 22.38
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     PRODFUND.SwitchApplyAskFee AT ROW 8.76 COL 40.6
          VIEW-AS TOGGLE-BOX
          SIZE 46 BY .86
          FGCOLOR 1 FONT 4
     PRODFUND.MinBalUnits AT ROW 9.91 COL 20.6 COLON-ALIGNED
          LABEL "Min. Balance"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODFUND.MinBalValue AT ROW 9.91 COL 35.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LL_MgtFees AT ROW 11.52 COL 55.8
     Btn_MgtFees AT ROW 11.62 COL 60.4 HELP
          "Press to Define Fees Structure"
     PRODFUND.OrderDelay AT ROW 11.67 COL 28.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Order Purchase"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODFUND.MgtFeeFrq AT ROW 11.76 COL 36.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "As per Product", "",
"Monthly", "M":U,
"Quarterly", "Q":U,
"Half-Yearly", "H":U,
"Yearly", "Y":U
          SIZE 18.8 BY 4
          FGCOLOR 1 FONT 4
     LL_InvstFees AT ROW 12.71 COL 55.8
     Btn_InvstFees AT ROW 12.81 COL 60.4 HELP
          "Press to Define Fees Structure"
     PRODFUND.OrderSaleDelay AT ROW 12.91 COL 28.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Order Sale"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODFUND.DealingDays AT ROW 13.48 COL 105.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "- Days of Month" FORMAT "X(30)"
          VIEW-AS FILL-IN 
          SIZE 24.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PRODFUND.SwitchSaleDelay AT ROW 14.05 COL 28.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Switching Sale"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     PRODFUND.MgtFeeFrqDay AT ROW 14.33 COL 79.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "- Day of  Week" FORMAT "X(2)"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODFUND.DealingMonth AT ROW 14.62 COL 105.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PRODFUND.SwitchPurDelay AT ROW 15.24 COL 28.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Switching Purchase"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODFUND.NextSwitchDelay AT ROW 16.43 COL 28.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Consecutive Switching"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     cHelp AT ROW 16.43 COL 38.2 NO-LABEL
     PRODFUND.HoldingDelay AT ROW 17.81 COL 28.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Min. Holding Period"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     PRODFUND.SwitchPlaDelay AT ROW 19.67 COL 28.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Switch. Plac. Delay"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 135.2 BY 22.38
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     PRODFUND.ProdFund_Status AT ROW 20 COL 88.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     FDesc_Stat AT ROW 20 COL 94.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     B_OK_MAIN AT ROW 21.71 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.71 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21.71 COL 47.6
     BN_Prev_Main AT ROW 21.71 COL 53.2
     BN_Next_Main AT ROW 21.71 COL 58.8
     BN_Last_Main AT ROW 21.71 COL 64.4
     B_HELP_MAIN AT ROW 21.71 COL 71.4 HELP
          "Help"
     cFundType AT ROW 3.67 COL 25.6 COLON-ALIGNED
     F_cdesc AT ROW 4.67 COL 43.8 COLON-ALIGNED NO-LABEL
     RECT-8 AT ROW 21.43 COL 2.6
     RECT-27 AT ROW 1.33 COL 2.8
     RECT-28 AT ROW 5 COL 2.8
     RECT-29 AT ROW 11.38 COL 2.8
     RECT-30 AT ROW 15.86 COL 37
     RECT-31 AT ROW 5 COL 88.2
     RECT-32 AT ROW 1.33 COL 116.2
     RECT-33 AT ROW 11.38 COL 35.8
     RECT-34 AT ROW 19.62 COL 88.2
     RECT-35 AT ROW 5 COL 88.2
     RECT-36 AT ROW 11.38 COL 2.8
     " Delays in days for" VIEW-AS TEXT
          SIZE 18.4 BY .67 AT ROW 11.05 COL 4.2
          FGCOLOR 0 FONT 4
     " Dealing" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 6.1 COL 89.6
          FGCOLOR 0 FONT 4
     " Status" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 19.33 COL 89.6
          FGCOLOR 0 FONT 4
     " Dividend" VIEW-AS TEXT
          SIZE 9.8 BY .52 AT ROW 1.05 COL 117.6
          FGCOLOR 0 FONT 4
     " Value" VIEW-AS TEXT
          SIZE 7.6 BY .67 AT ROW 4.67 COL 37.6
          FGCOLOR 0 FONT 4
     " Managment Fees" VIEW-AS TEXT
          SIZE 17.8 BY .62 AT ROW 11 COL 37
          FGCOLOR 0 FONT 4
     " #Units" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 4.67 COL 22.6
          FGCOLOR 0 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 135.2 BY 22.38
         FONT 8.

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
         AT COL 23.2 ROW 4.31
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
     B_ORDER AT ROW 1.62 COL 112 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 117.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 123.2 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 128.8 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 4.67 COL 2.6 HELP
          "Select Financial Instrument"
     B_Save AT ROW 15.19 COL 72.4 HELP
          "Save Profile Percentages"
     PROF-BRW AT ROW 15.43 COL 2.6 HELP
          "Available Investment Profiles"
     PCT-BRW AT ROW 16.48 COL 72.2 HELP
          "Profile Distribution"
     cError AT ROW 21.71 COL 72.4 NO-LABEL
     ORDER-FILL AT ROW 1.81 COL 100.6 COLON-ALIGNED NO-LABEL
     Lc_PName AT ROW 3.48 COL 4 NO-LABEL
     dLocalPct AT ROW 14.62 COL 122.6 COLON-ALIGNED
     cMsg AT ROW 14.71 COL 48.2 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.24 COL 2.6
     "Investment Profile Distribution" VIEW-AS TEXT
          SIZE 40.8 BY .67 AT ROW 15.71 COL 94.8
          FONT 23
     " Investment Profiles" VIEW-AS TEXT
          SIZE 28.6 BY .67 AT ROW 14.57 COL 2.6
          FONT 23
     " Product Financial Instruments" VIEW-AS TEXT
          SIZE 40.8 BY 1 AT ROW 1.67 COL 50
          FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 136 BY 22.38
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-FUNDS B "?" ? ims FUNDS
      TABLE: B-PRFIPROF B "?" ? ims PRFIPROF
      TABLE: B-PRODFUND B "?" ? ims PRODFUND
      TABLE: T-PROFILE T "?" NO-UNDO ims ACBAL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Financial Instrument Strategies"
         COLUMN             = 9.8
         ROW                = 2.33
         HEIGHT             = 22.38
         WIDTH              = 136
         MAX-HEIGHT         = 25.29
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 25.29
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
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB PROF-BRW B_Save MAIN-FRAME */
/* BROWSE-TAB PCT-BRW PROF-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODFUND-MAIN".

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       cError:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cMsg IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cMsg:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dLocalPct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Lc_PName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE
       MAIN-BRW:SEPARATOR-FGCOLOR IN FRAME MAIN-FRAME      = 8.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PCT-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-PCT-BRW:HANDLE
       PCT-BRW:SEPARATOR-FGCOLOR IN FRAME MAIN-FRAME      = 12.

ASSIGN 
       PROF-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-PROF-BRW:HANDLE
       PROF-BRW:SEPARATOR-FGCOLOR IN FRAME MAIN-FRAME      = 9.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODFUND-FORM".

/* SETTINGS FOR FILL-IN cFundType IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cHelp IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       cHelp:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE
       cHelp:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN PRODFUND.DealingDays IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       PRODFUND.DealingDays:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Days of Week or Days of Month (as a Comma Separated List). The system will Execute, BID/ASK Fund Operations, resulting from this Product Transactions, at the Respective Specified days or, if closed the the first open day based on the Fund's defined Calendar.".

/* SETTINGS FOR RADIO-SET PRODFUND.DealingFrq IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.DealingFrq:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Used for Investment Funds Only. This parameter defines the Frequency of Executing BID and ASK Operations placed by this Product's Transactions. If such Frequency is Common to All Investment Funds of this Product, then Set this Parameter to 'As per Product'.".

/* SETTINGS FOR FILL-IN PRODFUND.DealingMonth IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.DealingMonth:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the First Month Of the Frequency.".

/* SETTINGS FOR RADIO-SET PRODFUND.DivDeclFrq IN FRAME MAIN-UPDATE-FRAME
   2 5                                                                  */
ASSIGN 
       PRODFUND.DivDeclFrq:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This parameter concerns Conventional Financial Instruments (Currency Interest Bearing Accounts). It is used to define the Interest Application Frequency in these Accounts.".

/* SETTINGS FOR FILL-IN FDesc_Stat IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODFUND.FundCode IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR TOGGLE-BOX PRODFUND.FundMand IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.FundMand:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Check this field to Force every Policy to have this Financial Instrument as part of its Financial Components.".

/* SETTINGS FOR FILL-IN Fund_Desc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_cdesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_PDESC IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODFUND.HoldingDelay IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODFUND.HoldingDelay:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "view:Minimum Holding period before the sale applied on this Fund".

/* SETTINGS FOR FILL-IN LC_PROD IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_AskFees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_AskFees:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Fees have been defined for Ask/Purchase Operations. This Field Cannot be Changed by Checking it: Press the Button [Ask / Purchase Fees...] to define the respective fees.".

/* SETTINGS FOR TOGGLE-BOX LL_BidFees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_BidFees:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Fees have been defined for Bid/Sale Operations. This Field Cannot be Changed by Checking it: Press the Button [Bid / Sale Fees...] to define the respective fees.".

/* SETTINGS FOR TOGGLE-BOX LL_InvstFees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_InvstFees:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Management Fees have been defined. This Field Cannot be Changed by Checking it: Press the Button [Management Fees...] to define these fees.".

/* SETTINGS FOR TOGGLE-BOX LL_MgtFees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_MgtFees:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Management Fees have been defined. This Field Cannot be Changed by Checking it: Press the Button [Management Fees...] to define these fees.".

/* SETTINGS FOR TOGGLE-BOX LL_SwitchFees IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LL_SwitchFees:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not Fees have been defined for Switching Operations. This Field Cannot be Changed by Checking it: Press the Button [Switching Fees...] to define the respective fees.".

/* SETTINGS FOR FILL-IN PRODFUND.MaxPct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       PRODFUND.MaxPct:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Parameter concerns Regular and Single Premiums Only. It can be used to define the Maximum Contribution of this Fund as a Percentage of the Total Investment Allocation.  (Enter 0 if No such Constraint is Required).".

/* SETTINGS FOR RADIO-SET PRODFUND.MgtFeeFrq IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.MgtFeeFrq:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Parameter defines the Frequency of Management Fees Application. If such application is Common to All Financial Instruments under this Product, then Set this Parameter to 'As per Product'.".

/* SETTINGS FOR FILL-IN PRODFUND.MgtFeeFrqDay IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       PRODFUND.MgtFeeFrqDay:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Enter the Day of Week or Day of Month, depending on the Entered Frequency. The system will Compute and Apply Management Fees at the Specified day or, if closed the the first open day based on the Fund's defined Calendar.".

/* SETTINGS FOR FILL-IN PRODFUND.MinAskUnits IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
ASSIGN 
       PRODFUND.MinAskUnits:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Minimum Purchase in Units required for Irregular Premiums (Boosters). Purchases resulting from Regular Premiums will not Consider this Rule.  (Enter 0 if Not Applicable)".

/* SETTINGS FOR FILL-IN PRODFUND.MinAskValue IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.MinAskValue:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Minimum Purchase in Value of Fund C/Y, required for Irregular Premiums (Boosters). Purchases resulting from Regular Premiums will not Consider this Rule.  (Enter 0 if Not Applicable)".

/* SETTINGS FOR FILL-IN PRODFUND.MinBalUnits IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
ASSIGN 
       PRODFUND.MinBalUnits:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This is the Minimum Balance in #Units which must be Maintained in the F/I Account at any time. i.e. Following a Sale or a Switching operation.  Of course, Policy Cancellation and/or Surrender operations will not Consider this Rule.  
(Enter 0 if Not Applicable)".

/* SETTINGS FOR FILL-IN PRODFUND.MinBalValue IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.MinBalValue:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This is the Minimum Balance in Value which must be Maintained in the F/I Account at any time. i.e. Following a Sale or a Switching operation.  Of course, Policy Cancellation and/or Surrender operations will not Consider this Rule.  
(Enter 0 if Not Applicable)".

/* SETTINGS FOR FILL-IN PRODFUND.MinBidUnits IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
ASSIGN 
       PRODFUND.MinBidUnits:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Applicable Only when Client is Selling for the purpose of a Partial Withdrawal. In case of Policy Cancellation and/or Surrender, this rule will not be considered.   (Enter 0 if Not Applicable)".

/* SETTINGS FOR FILL-IN PRODFUND.MinBidValue IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.MinBidValue:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Applicable Only when Client is Selling for the purpose of a Partial Withdrawal. In case of Policy Cancellation and/or Surrender, this rule will not be considered.  (Enter 0 if Not Applicable)".

/* SETTINGS FOR FILL-IN PRODFUND.MinGuar IN FRAME MAIN-UPDATE-FRAME
   2 5 EXP-LABEL                                                        */
ASSIGN 
       PRODFUND.MinGuar:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This parameter concerns Conventional Financial Instruments (Currency Interest Bearing Accounts). It is used to define the Minimum Guaranted Interest Rate of these Accounts. Applicable Interest or Dividend Rates will be defined using the above defined Frequency for every Fiscal Year.".

/* SETTINGS FOR FILL-IN PRODFUND.MinPct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       PRODFUND.MinPct:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Parameter concerns Regular and Single Premiums Only. It can be used to define the Minimum Contribution of this Fund as a Percentage of the Total Investment Allocation.  (Enter 0 if No such Constraint is Required).".

/* SETTINGS FOR FILL-IN PRODFUND.NextSwitchDelay IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODFUND.NextSwitchDelay:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Minimum period between Consecutive Switching".

/* SETTINGS FOR FILL-IN PRODFUND.OrderDelay IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODFUND.OrderDelay:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:the number of days added to the collection value date before defining the operation value date.".

/* SETTINGS FOR FILL-IN PRODFUND.OrderSaleDelay IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODFUND.OrderSaleDelay:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:the number of days added to the sale value date before defining the operation value date.".

ASSIGN 
       PRODFUND.ProdFund_Status:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:PRODFUND_STATUS".

/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PRODFUND.SwitchApplyAskFee IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.SwitchApplyAskFee:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:This Field indicates whether or not an Ask / Purchase Fees will be applies in case of Switching Operations.".

/* SETTINGS FOR FILL-IN PRODFUND.SwitchMaxUnits IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       PRODFUND.SwitchMaxUnits:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN PRODFUND.SwitchMinUnits IN FRAME MAIN-UPDATE-FRAME
   2 6 EXP-LABEL                                                        */
ASSIGN 
       PRODFUND.SwitchMinUnits:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Minimum #Units when Switching Out of this Financial Instrument.   (Enter 0 if Not Applicable)".

/* SETTINGS FOR FILL-IN PRODFUND.SwitchMinValue IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODFUND.SwitchMinValue:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Minimum Value when Switching Out of this Financial Instrument.   (Enter 0 if Not Applicable)".

/* SETTINGS FOR FILL-IN PRODFUND.SwitchPlaDelay IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODFUND.SwitchPlaDelay:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "view:Switching extra placement date".

/* SETTINGS FOR FILL-IN PRODFUND.SwitchPurDelay IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODFUND.SwitchPurDelay:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:Additional delay apply after the switching sale part to Define the switching Purchase value date".

/* SETTINGS FOR FILL-IN PRODFUND.SwitchSaleDelay IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODFUND.SwitchSaleDelay:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "View:The number of days added to a switching operation before define the sales value date.".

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
     _TblList          = "ims.PRODFUND,ims.FUNDS WHERE ims.PRODFUND ...,ims.CURRENCY WHERE ims.FUNDS ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODFUND.Product = PC_PROD AND PRODFUND.STR_NO  = PI_STR"
     _JoinCode[2]      = "FUNDS.FundCode = PRODFUND.FundCode"
     _JoinCode[3]      = "CURRENCY.Cur_Code = FUNDS.Cur_Code"
     _FldNameList[1]   > ims.PRODFUND.FundCode
"PRODFUND.FundCode" " Fin. Inst. Code" "X(15)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.FUNDS.FundDesc
"FUNDS.FundDesc" " Financial Instrument" "X(57)" "character" ? ? 4 ? ? ? no ? no no "55.2" yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / Y" "X(7)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.PRODFUND.FundMand
"PRODFUND.FundMand" "Mand?" "yes/" "logical" ? 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.PRODFUND.MinPct
"PRODFUND.MinPct" " Min. %" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.PRODFUND.MaxPct
"PRODFUND.MaxPct" " Max. %" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.FUNDS.LocalFund
"FUNDS.LocalFund" "Local" "yes/" "logical" ? 9 ? 9 15 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"ENTRY(INTEGER(FUNDS.FundType) + 1, "",General Fund,Investment Fund,Currency Fund"")" " Instrument Type" "X(17)" ? ? 7 4 8 1 4 no ? no no "15.8" yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PCT-BRW
/* Query rebuild information for BROWSE PCT-BRW
     _TblList          = "Temp-Tables.T-PROFILE,ims.FUNDS WHERE Temp-Tables.T-PROFILE ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "ims.FUNDS.FundCode = Temp-Tables.T-PROFILE.AB_Month"
     _FldNameList[1]   > Temp-Tables.T-PROFILE.AB_Month
"T-PROFILE.AB_Month" " F / I  Code" "X(10)" "character" ? ? ? 1 14 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.FUNDS.FundDesc
"FUNDS.FundDesc" " Financial Instrument" "X(35)" "character" ? ? ? ? ? ? no ? no no "35.2" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-PROFILE.FC_Debit
"T-PROFILE.FC_Debit" " %Allocation" ">>9.99 %" "decimal" ? ? 8 ? ? ? yes ? no no "11.4" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE PCT-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROF-BRW
/* Query rebuild information for BROWSE PROF-BRW
     _TblList          = "ims.PRFIPROF"
     _Where[1]         = "ims.PRFIPROF.Product = PC_Prod
 AND ims.PRFIPROF.Str_No = PI_Str"
     _FldNameList[1]   > ims.PRFIPROF.ProfileNo
"PRFIPROF.ProfileNo" " Seq#" ? "integer" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRFIPROF.ProfileDesc
"PRFIPROF.ProfileDesc" " Profile Description" "X(47)" "character" ? ? ? ? ? ? no ? no no "46" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"( IF PRFIPROF.ProfileStatus = """" THEN ("""") 
ELSE (IF PRFIPROF.ProfileStatus = ""I"" THEN ""Invalid"" ELSE ""Stopped"") )" "  S t a t u s" "X(9)" ? ? 12 ? 15 ? ? no ? no no "11" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE PROF-BRW */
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME
DO:
   DO WITH FRAME MAIN-UPDATE-FRAME.
      IF LC_ACTION <> "VIEW" THEN DO:
         PRODFUND.PRODFUND_STATUS:SENSITIVE = (LC_ACTION <> "VIEW" AND 
                                               PRODFUND.PRODFUND_STATUS <> "N" AND
                                               FUNDS.FundType <> "3") .
   END.
END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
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


&Scoped-define SELF-NAME Btn_AskFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_AskFees MAIN-WIN
ON CHOOSE OF Btn_AskFees IN FRAME MAIN-UPDATE-FRAME /* Ask / Purchase Fees... */
DO:
   LC_Work = PRODFUND.AskFees.
   RUN insur\DrgFeeStruct.w(LC_Action,funds.cur_code, INPUT-OUTPUT LC_Work).
   IF LC_Action <> "View" AND RETURN-VALUE = "" THEN DO:
      PRODFUND.AskFees = LC_Work.
   END.
   ASSIGN LL_AskFees = (PRODFUND.AskFees <> "")
          LL_AskFees:SCREEN-VALUE = STRING(LL_AskFees).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_BidFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_BidFees MAIN-WIN
ON CHOOSE OF Btn_BidFees IN FRAME MAIN-UPDATE-FRAME /* Bid / Sale Fees... */
DO:
   LC_Work = PRODFUND.BidFees.
   RUN insur\DrgFeeStruct.w(LC_Action, funds.cur_code, INPUT-OUTPUT LC_Work).
   IF LC_Action <> "View" AND RETURN-VALUE = "" THEN DO:
      PRODFUND.BidFees = LC_Work.
   END.
   ASSIGN LL_BidFees = (PRODFUND.BidFees <> "")
          LL_BidFees:SCREEN-VALUE = STRING(LL_BidFees).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Btn_InvstFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_InvstFees MAIN-WIN
ON CHOOSE OF Btn_InvstFees IN FRAME MAIN-UPDATE-FRAME /* R/I Mgt. Fees... */
DO:
   LC_Work = PRODFUND.PlancherFees.
   RUN insur\FeeStruct.w(LC_Action, "", INPUT-OUTPUT LC_Work).
   IF LC_Action <> "View" AND RETURN-VALUE = "" THEN DO:
      PRODFUND.PlancherFees = LC_Work.
   END.
   ASSIGN LL_InvstFees = (PRODFUND.PlancherFees <> "")
          LL_InvstFees:SCREEN-VALUE = STRING(LL_InvstFees).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_MgtFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_MgtFees MAIN-WIN
ON CHOOSE OF Btn_MgtFees IN FRAME MAIN-UPDATE-FRAME /* Managment Fees... */
DO:
   LC_Work = PRODFUND.MgtFees.
   RUN insur\DrgFeeStruct.w(LC_Action, "", INPUT-OUTPUT LC_Work).
   IF LC_Action <> "View" AND RETURN-VALUE = "" THEN DO:
      PRODFUND.MgtFees = LC_Work.
   END.
   ASSIGN LL_MgtFees = (PRODFUND.MgtFees <> "")
          LL_MgtFees:SCREEN-VALUE = STRING(LL_MgtFees).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SwitchFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SwitchFees MAIN-WIN
ON CHOOSE OF Btn_SwitchFees IN FRAME MAIN-UPDATE-FRAME /* Switching Fees... */
DO:
   LC_Work = PRODFUND.SwitchFees.
   RUN insur\DrgFeeStruct.w(LC_Action, funds.cur_code, INPUT-OUTPUT LC_Work).
   IF LC_Action <> "View" AND RETURN-VALUE = "" THEN DO:
      PRODFUND.SwitchFees = LC_Work.
   END.
   ASSIGN LL_SwitchFees = (PRODFUND.SwitchFees <> "")
          LL_SwitchFees:SCREEN-VALUE = STRING(LL_SwitchFees).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON ENTRY OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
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


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save Profile Pct */
DO:
  
 DO WITH FRAME MAIN-FRAME:
      T-PROFILE.FC_Debit:READ-ONLY IN BROWSE PCT-BRW = yes.
      RUN SaveProfilePct.
      IF RETURN-VALUE <> "" THEN DO:
         T-PROFILE.FC_Debit:READ-ONLY IN BROWSE PCT-BRW = no.
      END.
      ELSE DO:
         ASSIGN B_Save:VISIBLE = no
                PROF-BRW:SENSITIVE = yes.
      END.
      apply "entry" to PROF-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODFUND.DealingDays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.DealingDays MAIN-WIN
ON ENTRY OF PRODFUND.DealingDays IN FRAME MAIN-UPDATE-FRAME /* - Days of Month */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.DealingFrq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.DealingFrq MAIN-WIN
ON ENTRY OF PRODFUND.DealingFrq IN FRAME MAIN-UPDATE-FRAME /* Dealing Frequency */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.DealingFrq MAIN-WIN
ON VALUE-CHANGED OF PRODFUND.DealingFrq IN FRAME MAIN-UPDATE-FRAME /* Dealing Frequency */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" OR
      {&SELF-NAME} = "D" THEN DO:
      ASSIGN PRODFUND.DealingDays = ""
             PRODFUND.DealingMonth = 0.
      DISPLAY PRODFUND.DealingDays PRODFUND.DealingMonth WITH FRAME MAIN-UPDATE-FRAME.
      DISABLE PRODFUND.DealingDays PRODFUND.DealingMonth WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ENABLE PRODFUND.DealingDays WITH FRAME MAIN-UPDATE-FRAME.
      IF INDEX("YHQ",PRODFUND.DealingFrq) > 0 THEN DO:
         ENABLE PRODFUND.DealingMonth  WITH FRAME MAIN-UPDATE-FRAME.
      END.
      ELSE do :
         assign PRODFUND.DealingMonth = 0.
         DISABLE PRODFUND.DealingMonth  WITH FRAME MAIN-UPDATE-FRAME. 
      end.
      IF INDEX("BW",PRODFUND.DealingFrq) > 0 THEN DO:
         PRODFUND.DealingDays:LABEL = "- Days of Week".
      END.
      ELSE DO:
         PRODFUND.DealingDays:LABEL = "- Days of Month".
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.DealingMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.DealingMonth MAIN-WIN
ON ENTRY OF PRODFUND.DealingMonth IN FRAME MAIN-UPDATE-FRAME /* First Month */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.DealingMonth MAIN-WIN
ON LEAVE OF PRODFUND.DealingMonth IN FRAME MAIN-UPDATE-FRAME /* First Month */
DO:
  assign {&self-name}.
  IF PRODFUND.DealingMonth < 1 or PRODFUND.DealingMonth > 12 then do:
     assign PRODFUND.DealingMonth:screen-value = "1"
            PRODFUND.DealingMonth.
  end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.DivDeclFrq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.DivDeclFrq MAIN-WIN
ON ENTRY OF PRODFUND.DivDeclFrq IN FRAME MAIN-UPDATE-FRAME /* Dividend Declaration Frequency */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.FundCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.FundCode MAIN-WIN
ON ENTRY OF PRODFUND.FundCode IN FRAME MAIN-UPDATE-FRAME /* Financial Instrument */
DO:
   
RUN SetHelp(SELF:PRIVATE-DATA).
   APPLY "VALUE-CHANGED" TO PRODFUND.MgtFeeFrq.
   APPLY "VALUE-CHANGED" TO PRODFUND.DealingFrq.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.FundCode MAIN-WIN
ON HELP OF PRODFUND.FundCode IN FRAME MAIN-UPDATE-FRAME /* Financial Instrument */
DO:
  &SCOPED-DEFINE DESC-FIELD   FUND_DESC
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\Fund_Code.W( TRUE, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.FundCode MAIN-WIN
ON LEAVE OF PRODFUND.FundCode IN FRAME MAIN-UPDATE-FRAME /* Financial Instrument */
DO:
  &SCOPED-DEFINE DESC-FIELD   FUND_DESC
  &SCOPED-DEFINE DISPLAY-MSG  YES
  ASSIGN {&SELF-NAME}.
  {incl\IFHELPGO.i}
  RUN Lib\GetFDDes.p ({&SELF-NAME},{&DISPLAY-MSG} , OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1,{&DESC-FIELD}).
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  FIND FUNDS WHERE FUNDS.FundCode = {&SELF-NAME} NO-LOCK NO-ERROR.
  cFundType = ENTRY(INDEX("123",FUNDS.FundType) + 1, ",Conventional,Investment Fund,General Fund").
  DISPLAY cFundType WITH FRAME MAIN-UPDATE-FRAME.
  RUN SetFundFields.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.FundMand
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.FundMand MAIN-WIN
ON ENTRY OF PRODFUND.FundMand IN FRAME MAIN-UPDATE-FRAME /* Mandatory */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.HoldingDelay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.HoldingDelay MAIN-WIN
ON ENTRY OF PRODFUND.HoldingDelay IN FRAME MAIN-UPDATE-FRAME /* Min. Holding Period */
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


&Scoped-define SELF-NAME LL_InvstFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_InvstFees MAIN-WIN
ON ENTRY OF LL_InvstFees IN FRAME MAIN-UPDATE-FRAME
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_InvstFees MAIN-WIN
ON VALUE-CHANGED OF LL_InvstFees IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_MgtFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_MgtFees MAIN-WIN
ON ENTRY OF LL_MgtFees IN FRAME MAIN-UPDATE-FRAME
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_MgtFees MAIN-WIN
ON VALUE-CHANGED OF LL_MgtFees IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SwitchFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SwitchFees MAIN-WIN
ON ENTRY OF LL_SwitchFees IN FRAME MAIN-UPDATE-FRAME
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SwitchFees MAIN-WIN
ON VALUE-CHANGED OF LL_SwitchFees IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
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
   HIDE cMsg cError IN FRAME MAIN-FRAME.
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
  IF PC_MODE = "VIEW" THEN DO:
     ASSIGN B_ADD:SENSITIVE    = NO
            B_EDIT:SENSITIVE   = NO
            B_DELETE:SENSITIVE = NO.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODFUND.MaxPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MaxPct MAIN-WIN
ON ENTRY OF PRODFUND.MaxPct IN FRAME MAIN-UPDATE-FRAME /* Max. Pct */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MgtFeeFrq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MgtFeeFrq MAIN-WIN
ON ENTRY OF PRODFUND.MgtFeeFrq IN FRAME MAIN-UPDATE-FRAME /* Mgt. Fees Frequency */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MgtFeeFrq MAIN-WIN
ON VALUE-CHANGED OF PRODFUND.MgtFeeFrq IN FRAME MAIN-UPDATE-FRAME /* Mgt. Fees Frequency */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO:
      ASSIGN PRODFUND.MgtFees = ""
             LL_MgtFees = no
             /*PRODFUND.ComFees = 0*/
             PRODFUND.MgtFeeFrqDay = ""
             PRODFUND.PlancherFees = ""
             LL_InvstFees = no.
      DISPLAY /*PRODFUND.ComFees*/ LL_MgtFees PRODFUND.MgtFeeFrqDay LL_InvstFees WITH FRAME MAIN-UPDATE-FRAME.
      DISABLE Btn_MgtFees Btn_InvstFees /*PRODFUND.ComFees*/ PRODFUND.MgtFeeFrqDay WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ENABLE  Btn_MgtFees Btn_InvstFees PRODFUND.MgtFeeFrqDay WITH FRAME MAIN-UPDATE-FRAME.
      IF INDEX("BW",PRODFUND.MgtFeeFrq) > 0 THEN DO:
         ENABLE PRODFUND.MgtFeeFrqDay WITH FRAME MAIN-UPDATE-FRAME.
         PRODFUND.MgtFeeFrqDay:LABEL = "- Day of  Week".
      END.
      ELSE DO:
         PRODFUND.MgtFeeFrqDay = "31".
         DISPLAY PRODFUND.MgtFeeFrqDay  WITH FRAME MAIN-UPDATE-FRAME.
         DISABLE PRODFUND.MgtFeeFrqDay WITH FRAME MAIN-UPDATE-FRAME.
         PRODFUND.MgtFeeFrqDay:LABEL = "- Day of Month".
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MgtFeeFrqDay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MgtFeeFrqDay MAIN-WIN
ON ENTRY OF PRODFUND.MgtFeeFrqDay IN FRAME MAIN-UPDATE-FRAME /* - Day of  Week */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MinAskUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MinAskUnits MAIN-WIN
ON ENTRY OF PRODFUND.MinAskUnits IN FRAME MAIN-UPDATE-FRAME /* Min. Purchase */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MinAskValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MinAskValue MAIN-WIN
ON ENTRY OF PRODFUND.MinAskValue IN FRAME MAIN-UPDATE-FRAME /* Min. Purchase Value */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MinBalUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MinBalUnits MAIN-WIN
ON ENTRY OF PRODFUND.MinBalUnits IN FRAME MAIN-UPDATE-FRAME /* Min. Balance */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MinBalValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MinBalValue MAIN-WIN
ON ENTRY OF PRODFUND.MinBalValue IN FRAME MAIN-UPDATE-FRAME /* Min. Balance Value */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MinBidUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MinBidUnits MAIN-WIN
ON ENTRY OF PRODFUND.MinBidUnits IN FRAME MAIN-UPDATE-FRAME /* Min. Sale */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MinBidValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MinBidValue MAIN-WIN
ON ENTRY OF PRODFUND.MinBidValue IN FRAME MAIN-UPDATE-FRAME /* Min. Sale Value */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MinGuar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MinGuar MAIN-WIN
ON ENTRY OF PRODFUND.MinGuar IN FRAME MAIN-UPDATE-FRAME /* Minimum Guaranteed Rate */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.MinPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.MinPct MAIN-WIN
ON ENTRY OF PRODFUND.MinPct IN FRAME MAIN-UPDATE-FRAME /* Min. Pct */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
   RUN SetFundFields.
   APPLY "VALUE-CHANGED" TO PRODFUND.MgtFeeFrq.
   APPLY "VALUE-CHANGED" TO PRODFUND.DealingFrq.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Create_New_Profile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Create_New_Profile MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Create_New_Profile /* Create New Profile... */
DO:
   IF LL_CanDoProfiles THEN DO:
      RUN AddNewProfile.
   END.
   ELSE DO:
      MESSAGE "You're Not Allowed to do So!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Delete_Profile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Delete_Profile MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Delete_Profile /* Delete Profile... */
DO:
   IF LL_CanDoProfiles THEN DO:
      RUN DeleteProfile ("Delete").
   END.
   ELSE DO:
      MESSAGE "You're Not Allowed to do So!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Edit_Percentages
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Edit_Percentages MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Edit_Percentages /* Edit Percentages... */
DO:
   IF LL_CanDoProfiles THEN DO WITH FRAME MAIN-FRAME:
      IF PRFIPROF.ProfileStatus = "S" THEN DO:
         MESSAGE "Investment Profile is Stopped - You Cannot Edit it!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LL_SavedPct = no
             T-PROFILE.FC_Debit:READ-ONLY IN BROWSE PCT-BRW = no
             B_Save:VISIBLE = yes
             B_Save:SENSITIVE = yes
             PROF-BRW:SENSITIVE = no.
   END.
   ELSE DO:
      MESSAGE "You're Not Allowed to do So!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Edit_Profile_Description
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Edit_Profile_Description MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Edit_Profile_Description /* Edit Profile Description... */
DO:
   IF LL_CanDoProfiles THEN DO:
      RUN EditProfileDesc.
   END.
   ELSE DO:
      MESSAGE "You're Not Allowed to do So!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Re-Active_Profile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Re-Active_Profile MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Re-Active_Profile /* Re-Active Profile... */
DO:
   IF LL_CanDoProfiles THEN DO:
      IF PRFIPROF.ProfileStatus = "" THEN DO:
         MESSAGE "Investment Profile is Already Active!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
      RUN DeleteProfile ("Re-Activate").
   END.
   ELSE DO:
      MESSAGE "You're Not Allowed to do So!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Save_Percentages
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Save_Percentages MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Save_Percentages /* Save Percentages... */
DO:
   IF LL_CanDoProfiles THEN DO WITH FRAME MAIN-FRAME:
      IF T-PROFILE.FC_Debit:READ-ONLY IN BROWSE PCT-BRW = yes THEN RETURN NO-APPLY.
      T-PROFILE.FC_Debit:READ-ONLY IN BROWSE PCT-BRW = yes.
      RUN SaveProfilePct.
      IF RETURN-VALUE <> "" THEN DO:
         T-PROFILE.FC_Debit:READ-ONLY IN BROWSE PCT-BRW = no.
      END.
      ELSE DO:
         ASSIGN B_Save:VISIBLE = no
                PROF-BRW:SENSITIVE = yes.
      END.
   END.
   ELSE DO:
      MESSAGE "You're Not Allowed to do So!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Stop_Profile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Stop_Profile MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Stop_Profile /* Stop Profile... */
DO:
   IF LL_CanDoProfiles THEN DO:
      IF PRFIPROF.ProfileStatus = "S" THEN DO:
         MESSAGE "Investment Profile is Already Stopped!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
      RUN DeleteProfile ("Stop").
   END.
   ELSE DO:
      MESSAGE "You're Not Allowed to do So!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.NextSwitchDelay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.NextSwitchDelay MAIN-WIN
ON ENTRY OF PRODFUND.NextSwitchDelay IN FRAME MAIN-UPDATE-FRAME /* Consecutive Switching */
DO:
  RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.OrderDelay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.OrderDelay MAIN-WIN
ON ENTRY OF PRODFUND.OrderDelay IN FRAME MAIN-UPDATE-FRAME /* Order Purchase */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.OrderSaleDelay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.OrderSaleDelay MAIN-WIN
ON ENTRY OF PRODFUND.OrderSaleDelay IN FRAME MAIN-UPDATE-FRAME /* Order Sale */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PCT-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PCT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PCT-BRW MAIN-WIN
ON ENTRY OF PCT-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_CanDoProfiles THEN DO:
      DISPLAY cMsg WITH FRAME MAIN-FRAME.
   END.
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PCT-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF PCT-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_CanDoProfiles THEN DO  WITH FRAME MAIN-FRAME:
      IF PRFIPROF.ProfileStatus = "S" THEN DO:
         MESSAGE "Investment Profile is Stopped - You Cannot Edit it!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LL_SavedPct = no
             T-PROFILE.FC_Debit:READ-ONLY IN BROWSE PCT-BRW = no
             B_Save:VISIBLE = yes
             B_Save:SENSITIVE = yes
             PROF-BRW:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODFUND.ProdFund_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.ProdFund_Status MAIN-WIN
ON ENTRY OF PRODFUND.ProdFund_Status IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.ProdFund_Status MAIN-WIN
ON HELP OF PRODFUND.ProdFund_Status IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
  &SCOPED-DEFINE DESC-FIELD    FDESC_STAT
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.ProdFund_Status MAIN-WIN
ON LEAVE OF PRODFUND.ProdFund_Status IN FRAME MAIN-UPDATE-FRAME /* Status */
DO:
  DEF VAR LC_ST AS CHAR NO-UNDO.
  LC_ST = {&SELF-NAME}:SCREEN-VALUE.
  &SCOPED-DEFINE TABLE-NAME        "PRODFUND_STATUS"
  &SCOPED-DEFINE DESC-FIELD        FDESC_STAT
  &SCOPED-DEFINE DISPLAY-MSG       YES
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
  
  IF {&SELF-NAME}:SCREEN-VALUE = "N" THEN DO:
     {&SELF-NAME}:SCREEN-VALUE = LC_ST.
     RETURN NO-APPLY.
  END.
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROF-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PROF-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROF-BRW MAIN-WIN
ON DELETE-CHARACTER OF PROF-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_CanDoProfiles THEN DO:
      RUN DeleteProfile ("Delete").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROF-BRW MAIN-WIN
ON ENTRY OF PROF-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_CanDoProfiles THEN DO:
      DISPLAY cMsg WITH FRAME MAIN-FRAME.
   END.
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROF-BRW MAIN-WIN
ON INSERT-MODE OF PROF-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_CanDoProfiles THEN DO:
      RUN AddNewProfile.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROF-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF PROF-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_CanDoProfiles THEN DO:
      RUN EditProfileDesc.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROF-BRW MAIN-WIN
ON VALUE-CHANGED OF PROF-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PRFIPROF THEN DO:
      IF LL_SavedPct THEN DO:
         RUN SetPCTBRW.
      END.
   END.
   ELSE DO:
      CLOSE QUERY PCT-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODFUND.SwitchApplyAskFee
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.SwitchApplyAskFee MAIN-WIN
ON ENTRY OF PRODFUND.SwitchApplyAskFee IN FRAME MAIN-UPDATE-FRAME /* Apply Ask/Purchase Fees when Switching? */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.SwitchMaxUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.SwitchMaxUnits MAIN-WIN
ON ENTRY OF PRODFUND.SwitchMaxUnits IN FRAME MAIN-UPDATE-FRAME /* Max. Switching */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.SwitchMinUnits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.SwitchMinUnits MAIN-WIN
ON ENTRY OF PRODFUND.SwitchMinUnits IN FRAME MAIN-UPDATE-FRAME /* Min. Switching */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.SwitchMinValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.SwitchMinValue MAIN-WIN
ON ENTRY OF PRODFUND.SwitchMinValue IN FRAME MAIN-UPDATE-FRAME /* Min. Switch Value */
DO:
   RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.SwitchPlaDelay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.SwitchPlaDelay MAIN-WIN
ON ENTRY OF PRODFUND.SwitchPlaDelay IN FRAME MAIN-UPDATE-FRAME /* Switch. Plac. Delay */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.SwitchPurDelay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.SwitchPurDelay MAIN-WIN
ON ENTRY OF PRODFUND.SwitchPurDelay IN FRAME MAIN-UPDATE-FRAME /* Switching Purchase */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODFUND.SwitchSaleDelay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODFUND.SwitchSaleDelay MAIN-WIN
ON ENTRY OF PRODFUND.SwitchSaleDelay IN FRAME MAIN-UPDATE-FRAME /* Switching Sale */
DO:
    RUN SetHelp(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

ASSIGN LC_PNAME = TRIM(PC_PROD) + "-" + STRING(PI_STR,"9999").
FIND PRODUCT WHERE PRODUCT.PRODUCT = ENTRY(1,PC_PROD,"-") NO-LOCK NO-ERROR.
IF AVAILABLE PRODUCT THEN 
   ASSIGN LC_PNAME = LC_PNAME + "-" + PRODUCT.PROD_DESC.

ASSIGN CURRENT-WINDOW:TITLE = "Product Financial Instruments Strategy"
       T-PROFILE.FC_Debit:READ-ONLY IN BROWSE PCT-BRW = yes.
RUN lib\CanDoIt.p ("PRODFUND", "PROFILES", OUTPUT LL_CanDoProfiles).

RUN insur\prod\ALPGetStr.p (PC_Prod, PI_Str, "MinPctLocalFunds", "", OUTPUT LC_Work).
    ASSIGN dLocalPct = DECIMAL(LC_Work) NO-ERROR.
LL_SavedPct = yes.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{Insur\Funds\StrFund.msc}           /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddNewProfile MAIN-WIN 
PROCEDURE AddNewProfile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_RecID AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no 
 LC_Work = "".
   RUN util\InpChar.w ("Profile Description",
                       "Enter Investment Profile Description",
                       "X(50)",
                       "Please enter a Description or Name of the Investment Profile you are about to Create",
                       INPUT-OUTPUT LC_Work,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
   IF LC_Work = "" THEN DO:
      MESSAGE "Profile Description is Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND LAST B-PRFIPROF WHERE B-PRFIPROF.Product = PC_Prod
                          AND B-PRFIPROF.Str_No  = PI_Str NO-LOCK NO-ERROR.
   LI_Work = (IF NOT AVAILABLE B-PRFIPROF THEN 1 ELSE (B-PRFIPROF.ProfileNo + 1)).
   CREATE PRFIPROF.
   ASSIGN PRFIPROF.Product = PC_Prod
          PRFIPROF.Str_No  = PI_Str 
          PRFIPROF.ProfileNo = LI_Work
          PRFIPROF.ProfileDesc = LC_Work
          PRFIPROF.ProfileStatus = "I"
          LR_RecID = RECID(PRFIPROF).
   OPEN QUERY PROF-BRW
          FOR EACH PRFIPROF WHERE PRFIPROF.Product = PC_Prod
                              AND PRFIPROF.Str_No = PI_Str NO-LOCK.
   REPOSITION PROF-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO PROF-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteProfile MAIN-WIN 
PROCEDURE DeleteProfile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cOption AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure ou want to" cOption " the Investment Profile:" SKIP(1)
           PRFIPROF.ProfileDesc + "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   FIND B-PRFIPROF WHERE RECID(B-PRFIPROF) = RECID(PRFIPROF) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-PRFIPROF THEN DO:
      MESSAGE "Profile is Locked by another User" SKIP(1)
              "Please try sometimes later" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   IF cOption = "Delete" THEN DO:
      DELETE B-PRFIPROF.
      OPEN QUERY PROF-BRW
           FOR EACH PRFIPROF WHERE PRFIPROF.Product = PC_Prod
                               AND PRFIPROF.Str_No = PI_Str NO-LOCK.
   END.
   ELSE DO:
      ASSIGN B-PRFIPROF.ProfileStatus = (IF cOption = "Stop" THEN "S" ELSE "").
      FIND B-PRFIPROF WHERE RECID(B-PRFIPROF) = RECID(PRFIPROF) NO-LOCK NO-ERROR.
      PROF-BRW:REFRESH().
   END.
   APPLY "ENTRY" TO PROF-BRW.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditProfileDesc MAIN-WIN 
PROCEDURE EditProfileDesc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
LC_Work = PRFIPROF.ProfileDesc.
   RUN util\InpChar.w ("Profile Description",
                       "Enter Investment Profile Description",
                       "X(50)",
                       "Change the Investment Profile Description and press Next.",
                       INPUT-OUTPUT LC_Work,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work OR
      LC_Work = PRFIPROF.ProfileDesc THEN RETURN "ERROR".
   IF LC_Work = "" THEN DO:
      MESSAGE "Profile Description is Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   
   FIND CURRENT PRFIPROF EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE PRFIPROF THEN DO:
      MESSAGE "Profile is Locked by another User" SKIP(1)
              "Please try sometimes later" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   ASSIGN PRFIPROF.ProfileDesc = LC_Work.
   PROF-BRW:REFRESH().
   APPLY "ENTRY" TO PROF-BRW.
END.
RETURN "".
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
  DISPLAY cError ORDER-FILL Lc_PName dLocalPct 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW PROF-BRW PCT-BRW cError 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_PROD F_PDESC Fund_Desc LL_AskFees LL_BidFees LL_SwitchFees 
          LL_MgtFees LL_InvstFees FDesc_Stat cFundType F_cdesc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PRODFUND THEN 
    DISPLAY PRODFUND.DivDeclFrq PRODFUND.FundCode PRODFUND.FundMand 
          PRODFUND.MinPct PRODFUND.MaxPct PRODFUND.MinGuar PRODFUND.MinAskUnits 
          PRODFUND.MinAskValue PRODFUND.MinBidUnits PRODFUND.MinBidValue 
          PRODFUND.DealingFrq PRODFUND.SwitchMinUnits PRODFUND.SwitchMinValue 
          PRODFUND.SwitchApplyAskFee PRODFUND.MinBalUnits PRODFUND.MinBalValue 
          PRODFUND.OrderDelay PRODFUND.MgtFeeFrq PRODFUND.OrderSaleDelay 
          PRODFUND.DealingDays PRODFUND.SwitchSaleDelay PRODFUND.MgtFeeFrqDay 
          PRODFUND.DealingMonth PRODFUND.SwitchPurDelay PRODFUND.NextSwitchDelay 
          PRODFUND.HoldingDelay PRODFUND.SwitchPlaDelay PRODFUND.ProdFund_Status 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PRODFUND.DivDeclFrq PRODFUND.FundMand PRODFUND.MinPct PRODFUND.MaxPct 
         PRODFUND.MinGuar PRODFUND.MinAskUnits PRODFUND.MinAskValue LL_AskFees 
         Btn_AskFees PRODFUND.MinBidUnits PRODFUND.MinBidValue LL_BidFees 
         Btn_BidFees PRODFUND.DealingFrq PRODFUND.SwitchMinUnits 
         PRODFUND.SwitchMinValue LL_SwitchFees Btn_SwitchFees 
         PRODFUND.SwitchApplyAskFee PRODFUND.MinBalUnits PRODFUND.MinBalValue 
         LL_MgtFees Btn_MgtFees PRODFUND.OrderDelay PRODFUND.MgtFeeFrq 
         LL_InvstFees Btn_InvstFees PRODFUND.OrderSaleDelay 
         PRODFUND.DealingDays PRODFUND.SwitchSaleDelay PRODFUND.DealingMonth 
         PRODFUND.SwitchPurDelay PRODFUND.NextSwitchDelay cHelp 
         PRODFUND.HoldingDelay PRODFUND.SwitchPlaDelay PRODFUND.ProdFund_Status 
         B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN RECT-27 RECT-28 RECT-29 RECT-30 RECT-31 
         RECT-32 RECT-33 RECT-34 RECT-35 RECT-36 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-WIN 
PROCEDURE ErrorMsg :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF INPUT PARAMETER cMsg AS CHAR NO-UNDO.

DO:
   MESSAGE cMsg SKIP(1)
      VIEW-AS ALERT-BOX ERROR.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveProfilePct MAIN-WIN 
PROCEDURE SaveProfilePct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dTotal AS DEC NO-UNDO.
DEF VAR dLocal AS DEC NO-UNDO.
DEF VAR cFundsList  AS CHAR NO-UNDO.
DEF VAR cFundsPct   AS CHAR NO-UNDO.
DEF VAR LL_Error AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN dTotal = 0  dLocal = 0   LL_Error = no
          cFundsList = ""   cFundsPct = "".
   FOR EACH T-PROFILE NO-LOCK,
       EACH B-FUNDS WHERE B-FUNDS.FundCode = T-PROFILE.AB_Month NO-LOCK:
       IF T-PROFILE.FC_Debit > 0 THEN DO:
          ASSIGN dTotal = dTotal + T-PROFILE.FC_Debit
                 cFundsList = cFundsList + "," + T-PROFILE.AB_Month
                 cFundsPct  = cFundsPct  + "," + TRIM(STRING(T-PROFILE.FC_Debit)).
          IF B-FUNDS.LocalFund THEN
             ASSIGN dLocal = dLocal + T-PROFILE.FC_Debit.
       END.
   END.
   IF dTotal <> 100 THEN LL_Error = yes.
   IF dLocal < dLocalPct THEN LL_Error = yes.
   ASSIGN cFundsList = SUBSTR(cFundsList, 2)
          cFundsPct  = SUBSTR(cFundsPct , 2).
   FIND B-PRFIPROF WHERE RECID(B-PRFIPROF) = RECID(PRFIPROF) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-PRFIPROF THEN DO:
      MESSAGE "Profile is Locked by another User" SKIP(1)
              "Please try sometimes later" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   ASSIGN B-PRFIPROF.FundsList = cFundsList
          B-PRFIPROF.FundsPct  = cFundsPct
          B-PRFIPROF.ProfileStatus = (IF dTotal <> 100 THEN "I" ELSE "")
          LL_SavedPct = yes.
   FIND B-PRFIPROF WHERE RECID(B-PRFIPROF) = RECID(PRFIPROF) NO-LOCK NO-ERROR.
   PROF-BRW:REFRESH().
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFundFields MAIN-WIN 
PROCEDURE SetFundFields :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF FUNDS.FundType = "2" THEN DO:  /* INVESTMENT FUND */
      ASSIGN PRODFUND.DivDeclFrq = "Y"
             PRODFUND.MinGuar = 0.
      DISABLE {&LIST-5} WITH FRAME MAIN-UPDATE-FRAME.
      ENABLE  {&LIST-6} WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:  /*  GENERAL FUND & internal */
      ASSIGN PRODFUND.SwitchMaxUnits = 0
             PRODFUND.SwitchMinUnits = 0
             PRODFUND.MinAskUnits = 0
             PRODFUND.MinBidUnits = 0
             PRODFUND.MinBalUnits = 0.
      ENABLE  {&LIST-5} WITH FRAME MAIN-UPDATE-FRAME.
      DISPLAY {&LIST-6} WITH FRAME MAIN-UPDATE-FRAME.
      DISABLE {&LIST-6} WITH FRAME MAIN-UPDATE-FRAME.
      IF FUNDS.FundType = "3" THEN DO:   /* internal */
         ASSIGN PRODFUND.AskFees = ""
                PRODFUND.BidFees = ""
                PRODFUND.MgtFees = ""
                PRODFUND.PlancherFees = ""
                PRODFUND.SwitchFees = ""
                PRODFUND.SwitchApplyAskFee = no
                PRODFUND.DealingFrq = ""
                PRODFUND.DealingDays = ""
                PRODFUND.DealingMonth = 0
                LL_AskFees = no
                LL_BidFees = no
                LL_MgtFees = no
                LL_InvstFees = no
                LL_SwitchFees = no
                PRODFUND.OrderDelay = 0
                PRODFUND.SwitchSaleDelay = 0
                PRODFUND.SwitchPurDelay = 0
                PRODFUND.HoldingDelay = 0
                PRODFUND.NextSwitchDelay = 0
                PRODFUND.MinAskValue = 0
                PRODFUND.MinBidValue = 0
                PRODFUND.MinBalValue = 0
                PRODFUND.SwitchMinValue = 0
                PRODFUND.MgtFeeFrqDay = ""
                PRODFUND.MgtFeeFrq = ""
                /*PRODFUND.ComFees = 0*/
                /*PRODFUND.ComSwitch = 0*/
                PRODFUND.MinPct = 0
                PRODFUND.MaxPct = 0
                PRODFUND.FundMand = no
                PRODFUND.ProdFund_Status = ""
                FDesc_Stat = "Normal".
         DISABLE {&BUTTONS-2} PRODFUND.MinAskValue PRODFUND.MinBidValue
                 PRODFUND.MinBalValue PRODFUND.SwitchMinValue
                 PRODFUND.DealingFrq PRODFUND.DealingDays PRODFUND.DealingMonth
                 /*PRODFUND.ComFees PRODFUND.ComSwitch*/ PRODFUND.MgtFeeFrq 
                 PRODFUND.MgtFeeFrqDay PRODFUND.MinPct PRODFUND.MaxPct
                 PRODFUND.FundMand PRODFUND.ProdFund_Status PRODFUND.SwitchApplyAskFee
                 PRODFUND.OrderDelay PRODFUND.SwitchSaleDelay PRODFUND.SwitchPurDelay
                 PRODFUND.HoldingDelay PRODFUND.NextSwitchDelay
            WITH FRAME MAIN-UPDATE-FRAME.
         DISPLAY LL_AskFees LL_BidFees LL_MgtFees LL_SwitchFees LL_InvstFees
                 PRODFUND.MinAskValue PRODFUND.MinBidValue PRODFUND.MgtFeeFrqDay
                 PRODFUND.MgtFeeFrq /*PRODFUND.ComFees PRODFUND.ComSwitch*/
                 PRODFUND.MinBalValue PRODFUND.SwitchMinValue
                 PRODFUND.DealingFrq PRODFUND.DealingDays PRODFUND.DealingMonth
                 PRODFUND.MinPct PRODFUND.MaxPct PRODFUND.FundMand PRODFUND.SwitchApplyAskFee
                 PRODFUND.ProdFund_Status FDesc_Stat
                 PRODFUND.OrderDelay PRODFUND.SwitchSaleDelay PRODFUND.SwitchPurDelay
                 PRODFUND.HoldingDelay PRODFUND.NextSwitchDelay
            WITH FRAME MAIN-UPDATE-FRAME.
      
         APPLY "ENTRY" TO PRODFUND.DivDeclFrq.
      END.
   END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPCTBRW MAIN-WIN 
PROCEDURE SetPCTBRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iPos AS INT NO-UNDO.
DEF VAR dPct AS DEC NO-UNDO.
DEF VAR dTotal AS DEC NO-UNDO.
DEF VAR dLocal AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-PROFILE:
       DELETE T-PROFILE.
   END.
   ASSIGN LI_Work = 0   dLocal = 0   dTotal = 0 cError = "".
   FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Product = PC_Prod
                          AND MAIN-BUFFER.Str_No  = PI_Str NO-LOCK,
       EACH B-FUNDS WHERE B-FUNDS.FundCode = MAIN-BUFFER.FundCode
                      AND B-FUNDS.FundType < "3" NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1
              iPos = LOOKUP(MAIN-BUFFER.FundCode, PRFIPROF.FundsList)
              dPct = 0.
       IF iPos > 0 THEN DO:
          ASSIGN dPct = DECIMAL(ENTRY(iPos, PRFIPROF.FundsPct))
                 dTotal = dTotal + dPct
                 dLocal = dLocal + (IF B-FUNDS.LocalFund THEN dPct ELSE 0).
       END.
       CREATE T-PROFILE.
       ASSIGN T-PROFILE.AB_RecNo = LI_Work
              T-PROFILE.AB_Month = MAIN-BUFFER.FundCode
              T-PROFILE.FC_Debit = dPct.
   END.
   IF dTotal <> 100 THEN cError = " - Total Distribution is Wrong!".
   IF dLocal < dLocalPct THEN
      cError = cError + chr(10) + " - Minimum Local Investment is Not Respected!".
   IF cError <> "" THEN DO:
      cError = (IF SUBSTR(cError,1,1) = chr(10) THEN SUBSTR(cError,2) ELSE cError).
      DISPLAY cError WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE cError IN FRAME MAIN-FRAME.
   END.
   OPEN QUERY PCT-BRW
          FOR EACH T-PROFILE NO-LOCK,
              EACH FUNDS WHERE FUNDS.FundCode = T-PROFILE.AB_Month NO-LOCK.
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
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

