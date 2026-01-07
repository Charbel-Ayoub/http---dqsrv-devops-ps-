&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-FUNDS FOR FUNDS.
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-ULPTRANS FOR ULPTRANS.
DEFINE BUFFER R-ULPTRANS FOR ULPTRANS.
DEFINE TEMP-TABLE T-ALPDPND NO-UNDO LIKE ALPDPND
       FIELD OprSelct    AS LOG LABEL "Slct"   FORMAT "  >/"
       FIELD ShareValue  AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD oprShare    AS DEC LABEL "Share %" FORMAT ">>>9.99 %"
       FIELD OprAlert    as char label "Alert" format "x(15)"
       FIELD RemValue  AS DEC LABEL "Remaining" FORMAT "->>>,>>>,>>>,>>9.99<"
       .
DEFINE TEMP-TABLE T-PRODFUND NO-UNDO LIKE PRODFUND
       FIELD ACC_KEY  AS CHAR LABEL "A/c" FORMAT "X(4)"
       FIELD FundType  AS CHAR LABEL "Type" FORMAT "X(1)"
       FIELD FundShare AS DEC LABEL "Share %" FORMAT ">>9.99 %"
       FIELD FundDesc  AS CHAR LABEL "Fund Name" FORMAT "X(60)"
       FIELD LocalFund AS LOG LABEL "Local" FORMAT "yes/no"
       FIELD Cur_Code AS CHAR LABEL "C/Y" FORMAT "99"
       FIELD Cur_Short AS CHAR LABEL "C/Y" FORMAT "XXXX"
       FIELD Cur_Desc AS CHAR LABEL "C/Y Desc" FORMAT "X(40)"
       FIELD Nbr_Dec AS INT LABEL "#Dec" FORMAT "9"
       FIELD CalCode AS CHAR LABEL "Cal" FORMAT "99"
       FIELD RP-Share  AS DEC LABEL "R-Prem %" FORMAT ">>9.99%"
       FIELD BalUnits AS DEC LABEL "#Units" FORMAT "->>>,>>>,>>9.99<<<<<<"
       FIELD BalValue AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD PolBalValue AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD PolNowValue AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD UnitsHeld AS DEC LABEL "#UHeld" FORMAT "->>>,>>>,>>9.99<<<<<<"
       FIELD ValueHeld AS DEC LABEL "#V-Avail" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD POLValueHeld AS DEC  LABEL "#V-Avail" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD AvailUnits AS DEC LABEL "#U-Avail" FORMAT "->>>,>>>,>>9.99<<<<<<"
       FIELD AvailValue AS DEC LABEL "#V-Avail" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD AvailNow   AS DEC LABEL "#V-Avail" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD FundPct  AS DEC LABEL "Fund %" FORMAT ">>9.99%"
       FIELD FundAPct AS DEC LABEL "Fund A%" FORMAT ">>9.99%"
       FIELD NewFundPct  AS DEC LABEL "Fund %" FORMAT ">>9.99%"
       FIELD OprSelct    AS LOG LABEL "Slct"   FORMAT "  >/"
       FIELD OprAllow    AS char LABEL "Allowed"   FORMAT "x(1)"
       FIELD OprPct      AS DEC LABEL "  Unit %" FORMAT ">>>>9.99%"
       FIELD OprUnit     as dec LABEL "#Units" FORMAT ">>>,>>>,>>9.99<<<<<<"
       FIELD OprValue    AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD OprfValue    AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD OprpValue    AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD OprcValue    AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD FrstDate    as DATE LABEL "1st Entry" format "99/99/9999"
       FIELD LastSwitch  as DATE LABEL "Last Switching" Format "99/99/9999"
       FIELD BIDRATE     AS DEC  LABEL "Bid" FORMAT ">>>,>>>,>>9.9<<<<<<"
       FIELD askRATE     AS DEC  LABEL "Ask" FORMAT ">>>,>>>,>>9.9<<<<<<"
       FIELD NewValue AS DEC LABEL "New Value" FORMAT "->>>,>>>,>>>,>>9.99<"
       FIELD NewShare AS DEC LABEL "New Share %" FORMAT ">>9.99 %"
       FIELD CCseq as int label "Card" format "99"
       FIELD CCAcc as char.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\funds\Switching.w
  Description: Fund Switching Operation
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "SWITCHING"

&SCOPED-DEFINE POL-VALUE        "Valuation"
&SCOPED-DEFINE POL-SWITCH       "Switching"
&SCOPED-DEFINE DEP-SURREND      "Dependent Surrender"
&SCOPED-DEFINE TOT-SURREND      "Total Surrender"
&SCOPED-DEFINE DEP-EXCEED       "** Exceeded **"

&SCOPED-DEFINE TRANS-TYPE        entry(LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Purchase,Surrender,Total Surrender,Irregular," + {&DEP-SURREND}),"8,P,9,T,I,D")

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEFINE PARAMETER BUFFER POLCOM   FOR POLCOM.
 DEFINE PARAMETER BUFFER ULPTRANS FOR ULPTRANS.
 DEFINE INPUT PARAMETER P_ACTION AS CHAR NO-UNDO.
&ELSE
 FIND first POLCOM WHERE polcom.rec_type = "1" AND POLCOM.product = "kyn" AND policy_no = 14353  NO-ERROR.
 DEFINE VAR P_ACTION AS CHAR INIT "EDIT" NO-UNDO.
{incl\UIBisRUN.i}
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LI_i            AS INT  NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LD_Work         AS DEC  NO-UNDO.
DEF VAR LD_Date         AS DATE NO-UNDO.

DEF VAR LC_CCDesc       AS CHAR NO-UNDO.
DEF VAR LC_CCShort      AS CHAR NO-UNDO.
DEF VAR LC_CCCur        AS CHAR NO-UNDO.
DEF VAR LD_CYRate       AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate       AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate      AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec        AS INT  NO-UNDO.
DEF VAR Li_adec         AS INT  NO-UNDO.

DEF STREAM R-STREAM.
DEF VAR LC_PRDSTR       AS CHAR NO-UNDO.
DEF VAR LC_PRD_NO       AS INT  NO-UNDO.

DEF VAR viPIN           AS INT  NO-UNDO.
DEF VAR viPolSerno      AS INT  NO-UNDO.
DEF VAR vcProduct       AS CHAR NO-UNDO.
DEF VAR viStrNo         AS INT  NO-UNDO.
DEF VAR vcCurCode       AS CHAR NO-UNDO.
DEF VAR vcAccNo         AS CHAR NO-UNDO.
DEF VAR vdCost          AS dec  NO-UNDO.
DEF VAR dMinPremium     AS DEC NO-UNDO.
DEF VAR XLD_PrmParRate  AS DEC NO-UNDO.
DEF VAR dSwitchingFees  AS DEC NO-UNDO.
DEF VAR cFundsList      AS CHAR NO-UNDO.
DEF VAR cFundsPct       AS CHAR NO-UNDO. 
/*DEF VAR dAdjFees      AS DEC NO-UNDO.*/
DEF VAR dFixedStamps    AS DEC NO-UNDO.
DEF VAR LD_1CopyLC      AS DEC NO-UNDO.
DEF VAR dBalUnits       AS DEC DECIMALS 7 NO-UNDO.
DEF VAR dBalValue       AS DEC DECIMALS 3 NO-UNDO.
DEF VAR dpolBalValue    AS DEC DECIMALS 3 NO-UNDO.
DEF VAR ld_brate        AS DEC no-undo.
DEF VAR ld_arate        AS DEC no-undo.
DEF VAR dUnitsHeld      AS DEC DECIMALS 7 NO-UNDO.
DEF VAR cAccCurCode     AS CHAR NO-UNDO. 
DEF VAR cFundCode       AS CHAR NO-UNDO.
DEF VAR cACCKEY         AS CHAR NO-UNDO.
DEF VAR LL_Error        AS LOG NO-UNDO.
DEF VAR LL_LEAVE        AS LOG NO-UNDO.
DEF VAR LI_AGE          AS INT  NO-UNDO.
DEF VAR li_trnseq       AS INT  NO-UNDO.
DEF VAR lc_trndata      AS CHAR NO-UNDO.
DEF VAR cProfiles   AS CHAR NO-UNDO.
DEF VAR cProfileSeq AS CHAR NO-UNDO.
DEF VAR iProfileNo AS INT NO-UNDO.
DEF VAR cLoadedProfileList AS CHAR NO-UNDO.
DEF VAR cLoadedProfilePct  AS CHAR NO-UNDO.
DEF VAR LC_profil   AS CHAR NO-UNDO.
DEF VAR LC_CAUSE    AS CHAR NO-UNDO.
DEF VAR LC_Codes    AS CHAR NO-UNDO.
DEF VAR LC_Descr    AS CHAR NO-UNDO.
DEF VAR LC_reasons  AS CHAR NO-UNDO.
DEF VAR cCYShort    AS CHAR NO-UNDO.
DEF VAR iCyDEC      as int  NO-UNDO.
DEF VAR LC_acctype  AS CHAR NO-UNDO.
DEF VAR LC_accLIST  as char no-undo.
DEF VAR LC_accLSTt  as char no-undo.

DEF VAR ll_OneCur  AS LOG NO-UNDO.

/*DEF VAR LD_SurCost  AS DEC  NO-UNDO.*/
{insur\funds\PlaceOrder.i "NEW"}

{INSUR\PROD\ALPSTR.I "NEW" "SHARED"}

DEF BUFFER ST-PRODFUND  FOR T-PRODFUND.
DEF BUFFER AT-PRODFUND  FOR T-PRODFUND.
DEF BUFFER BT-PRODFUND  FOR T-PRODFUND.
DEF BUFFER PT-PRODFUND  FOR T-PRODFUND.
DEF BUFFER BT-ALPDPND   FOR T-ALPDPND.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME DPND-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ALPDPND T-PRODFUND ST-PRODFUND AT-PRODFUND

/* Definitions for BROWSE DPND-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-DPND-BRW T-ALPDPND.Dp_Name T-ALPDPND.OprSelct T-ALPDPND.Dp_DoBirth T-ALPDPND.Dp_Age T-ALPDPND.Dp_Activ_pct T-ALPDPND.ShareValue T-ALPDPND.oprShare T-ALPDPND.RemValue T-ALPDPND.oprAlert   
&Scoped-define ENABLED-FIELDS-IN-QUERY-DPND-BRW   
&Scoped-define SELF-NAME DPND-BRW
&Scoped-define QUERY-STRING-DPND-BRW FOR EACH T-ALPDPND where T-ALPDPND.DP_AGE <> 0 NO-LOCK
&Scoped-define OPEN-QUERY-DPND-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-ALPDPND where T-ALPDPND.DP_AGE <> 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DPND-BRW T-ALPDPND
&Scoped-define FIRST-TABLE-IN-QUERY-DPND-BRW T-ALPDPND


/* Definitions for BROWSE FUND-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-FUND-BRW T-PRODFUND.FundCode T-PRODFUND.FundDesc T-PRODFUND.RP-Share (IF TG-AVAIL THEN T-PRODFUND.FundAPct ELSE T-PRODFUND.FundPct) T-PRODFUND.AvailUnits T-PRODFUND.Cur_Short T-PRODFUND.AvailNow T-PRODFUND.LocalFund T-PRODFUND.FundShare   
&Scoped-define ENABLED-FIELDS-IN-QUERY-FUND-BRW T-PRODFUND.FundShare   
&Scoped-define ENABLED-TABLES-IN-QUERY-FUND-BRW T-PRODFUND
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-FUND-BRW T-PRODFUND
&Scoped-define SELF-NAME FUND-BRW
&Scoped-define QUERY-STRING-FUND-BRW FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype NO-LOCK
&Scoped-define OPEN-QUERY-FUND-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FUND-BRW T-PRODFUND
&Scoped-define FIRST-TABLE-IN-QUERY-FUND-BRW T-PRODFUND


/* Definitions for BROWSE Opr-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-Opr-BRW ST-PRODFUND.FundCode ST-PRODFUND.FundDesc ST-PRODFUND.OprSelct ST-PRODFUND.AvailUnits ST-PRODFUND.Cur_Short ST-PRODFUND.AvailNow ST-PRODFUND.OprPct ST-PRODFUND.OprUnit ST-PRODFUND.OprValue   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Opr-BRW ST-PRODFUND.OprPct ~
ST-PRODFUND.OprUnit ~
ST-PRODFUND.OprValue   
&Scoped-define ENABLED-TABLES-IN-QUERY-Opr-BRW ST-PRODFUND
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Opr-BRW ST-PRODFUND
&Scoped-define SELF-NAME Opr-BRW
&Scoped-define QUERY-STRING-Opr-BRW FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype AND ST-PRODFUND.OprAllow = "" NO-LOCK
&Scoped-define OPEN-QUERY-Opr-BRW OPEN QUERY {&SELF-NAME} FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype AND ST-PRODFUND.OprAllow = "" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Opr-BRW ST-PRODFUND
&Scoped-define FIRST-TABLE-IN-QUERY-Opr-BRW ST-PRODFUND


/* Definitions for BROWSE Sur-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-Sur-BRW AT-PRODFUND.FundCode AT-PRODFUND.FundDesc aT-PRODFUND.OprUnit aT-PRODFUND.OprValue aT-PRODFUND.Cur_Short at-PRODFUND.CCseq aT-PRODFUND.OprfValue aT-PRODFUND.OprpValue aT-PRODFUND.OprcValue   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Sur-BRW at-PRODFUND.CCseq   
&Scoped-define ENABLED-TABLES-IN-QUERY-Sur-BRW at-PRODFUND
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Sur-BRW at-PRODFUND
&Scoped-define SELF-NAME Sur-BRW
&Scoped-define QUERY-STRING-Sur-BRW FOR EACH AT-PRODFUND where /*aT-PRODFUND.FundType < "3"                                                and*/ aT-PRODFUND.AvailUnits > 0                                                and aT-PRODFUND.oprselct  NO-LOCK                                              BY aT-PRODFUND.FundCode
&Scoped-define OPEN-QUERY-Sur-BRW OPEN QUERY {&SELF-NAME} FOR EACH AT-PRODFUND where /*aT-PRODFUND.FundType < "3"                                                and*/ aT-PRODFUND.AvailUnits > 0                                                and aT-PRODFUND.oprselct  NO-LOCK                                              BY aT-PRODFUND.FundCode.
&Scoped-define TABLES-IN-QUERY-Sur-BRW AT-PRODFUND
&Scoped-define FIRST-TABLE-IN-QUERY-Sur-BRW AT-PRODFUND


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_VALID B_Help B_Done CB_acckey CB_Operation ~
RS-Surrender CB_Profiles Opr-BRW LL_DeducePolicyCost LD_excpt TG-AVAIL ~
RS-paymod tg-value DPND-BRW FUND-BRW Sur-BRW CB_QUERY B_GO-2 RECT-151 
&Scoped-Define DISPLAYED-FIELDS T-PRODFUND.MinPct T-PRODFUND.SwitchMinUnits ~
T-PRODFUND.SwitchMinValue T-PRODFUND.MinBalUnits T-PRODFUND.MinBalValue 
&Scoped-define DISPLAYED-TABLES T-PRODFUND
&Scoped-define FIRST-DISPLAYED-TABLE T-PRODFUND
&Scoped-Define DISPLAYED-OBJECTS CB_acckey CB_Operation LD_expCost ~
LD_expFstprm TG-AVAIL tg-value LD_SurCost CB_QUERY cAccountNo F_PolicyName ~
cAccCYDesc dFUnits dBid dFUnitsHeld dAsk dFValue dFPOLValue dFValueHeld ~
dFPOLValueHeld dFAvail dFPOLAvail LD_MinLocalPct 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 T-PRODFUND.FundMand LL_LocalFund dFUnits dBid ~
T-PRODFUND.MinPct dFUnitsHeld dAsk dFValue dFPOLValue ~
T-PRODFUND.SwitchMinUnits dFValueHeld dFPOLValueHeld ~
T-PRODFUND.SwitchMinValue dFAvail dFPOLAvail T-PRODFUND.MinBalUnits ~
T-PRODFUND.MinBalValue 
&Scoped-define List-5 LL_DeducePolicyCost LD_excpt LD_expCost LD_expFstprm ~
LD_StlFeeExp LD_1stAllocExp 
&Scoped-define List-6 RS-Surrender f_scur f_scurd f_scc f_sacc RS-paymod ~
LD_SurCost Sur-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_GO-2 
     IMAGE-UP FILE "icons/ok1_u.bmp":U
     IMAGE-DOWN FILE "icons/ok2_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h.bmp":U
     LABEL "Go":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_VALID 
     IMAGE-UP FILE "icons/ok1_u.bmp":U
     IMAGE-DOWN FILE "icons/ok2_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h.bmp":U
     LABEL "Validate":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_acckey AS CHARACTER FORMAT "X(256)":U INITIAL "Valuation" 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 7
     DROP-DOWN-LIST
     SIZE 25.8 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Operation AS CHARACTER FORMAT "X(256)":U INITIAL "Valuation" 
     LABEL "Operation" 
     VIEW-AS COMBO-BOX INNER-LINES 7
     LIST-ITEMS "Valuation","Switching","Surrender","Total Surrender","Irregular" 
     DROP-DOWN-LIST
     SIZE 25.8 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Profiles AS CHARACTER FORMAT "X(256)":U INITIAL "Manually Defined" 
     LABEL "Profile" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Manual Switching" 
     DROP-DOWN-LIST
     SIZE 23.6 BY 1 TOOLTIP "Select Investment Profile"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_QUERY AS CHARACTER FORMAT "X(256)":U INITIAL "Select..." 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Select...","Orders...","Transactions...","A/C Statement...","A/C Balances...","Policy Statement..." 
     DROP-DOWN-LIST
     SIZE 24 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cAccCYDesc AS CHARACTER FORMAT "X(45)" 
     LABEL "Account Currency" 
      VIEW-AS TEXT 
     SIZE 48.2 BY .67
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE cAccountNo AS CHARACTER FORMAT "X(15)" 
     LABEL "Policy No" 
      VIEW-AS TEXT 
     SIZE 24.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE dAsk AS DECIMAL FORMAT ">>>,>>>,>>9.9<<<<<<":U INITIAL 0 
     LABEL "Ask" 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 3 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dBid AS DECIMAL FORMAT ">>>,>>>,>>9.9<<<<<<":U INITIAL 0 
     LABEL "Bid" 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 3 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dFAvail AS DECIMAL FORMAT " ->>>,>>>,>>9.99<<<<<<<":U INITIAL 0 
     LABEL "Available Value /USD" 
      VIEW-AS TEXT 
     SIZE 25 BY .62
     BGCOLOR 5 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dFPOLAvail AS DECIMAL FORMAT " ->>>,>>>,>>9.99<<<<<<<":U INITIAL 0 
     LABEL "LBP" 
      VIEW-AS TEXT 
     SIZE 24 BY .62
     BGCOLOR 5 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dFPOLValue AS DECIMAL FORMAT " ->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "LBP" 
      VIEW-AS TEXT 
     SIZE 24 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dFPOLValueHeld AS DECIMAL FORMAT " ->>>,>>>,>>9.99<<<<<<<":U INITIAL 0 
     LABEL "LBP" 
      VIEW-AS TEXT 
     SIZE 24 BY .62
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dFUnits AS DECIMAL FORMAT " ->>>,>>>,>>9.99<<<<<<<":U INITIAL 0 
     LABEL "F/I #Units" 
      VIEW-AS TEXT 
     SIZE 25 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dFUnitsHeld AS DECIMAL FORMAT " ->>>,>>>,>>9.99<<<<<<<":U INITIAL 0 
     LABEL "#Units on Hold" 
      VIEW-AS TEXT 
     SIZE 25 BY .62
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dFValue AS DECIMAL FORMAT " ->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Units Value /USD" 
      VIEW-AS TEXT 
     SIZE 25 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dFValueHeld AS DECIMAL FORMAT " ->>>,>>>,>>9.99<<<<<<<":U INITIAL 0 
     LABEL "Units Held Value /USD" 
      VIEW-AS TEXT 
     SIZE 25 BY .62
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dLocalPct AS DECIMAL FORMAT " ->>9.99 %":U INITIAL 0 
     LABEL "Current %" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62
     BGCOLOR 15 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE dTotalValue AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Total Value" 
      VIEW-AS TEXT 
     SIZE 24 BY .71
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE F_PolicyName AS CHARACTER FORMAT "X(50)" 
      VIEW-AS TEXT 
     SIZE 85.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE f_sacc AS CHARACTER FORMAT "X(256)":U 
     LABEL "A/c" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE f_scc AS INTEGER FORMAT "99":U INITIAL 0 
     LABEL "CC" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE f_scur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE f_scurd AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.4 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_1stAllocExp AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Investment" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_excpt AS DECIMAL FORMAT ">>>,>>>,>>>,>>9" INITIAL 0 
     LABEL "Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_expCost AS DECIMAL FORMAT ">>>,>>>,>>9.99" INITIAL 0 
     LABEL "Cost" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_expFstprm AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1 TOOLTIP "First Premium"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_MinLocalPct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Required %" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_StlFeeExp AS DECIMAL FORMAT ">>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Fees" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_SurCost AS DECIMAL FORMAT ">>>,>>>,>>9.99" INITIAL 0 
     LABEL "Cost" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1
     BGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE RS-paymod AS CHARACTER INITIAL "C" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Cash", "C":U,
"Check", "E":U,
"In Account", "K":U
     SIZE 34.4 BY .71
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE RS-Surrender AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Fund C/y", 1,
"Policy C/y", 2,
"Other C/y", 3
     SIZE 41 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30 BY 1.81.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.4 BY 1.67.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 153.2 BY 6.67.

DEFINE RECTANGLE RECT-155
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 153.2 BY 9.29.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 153.2 BY 14.48.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44.8 BY 4.86.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.8 BY 3.81.

DEFINE RECTANGLE RECT-159
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.4 BY 1.95.

DEFINE RECTANGLE RECT-160
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.4 BY 3.

DEFINE VARIABLE LL_DeducePolicyCost AS LOGICAL INITIAL no 
     LABEL "Deduce Transaction Cost from Premium" 
     VIEW-AS TOGGLE-BOX
     SIZE 43.4 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_LocalFund AS LOGICAL INITIAL no 
     LABEL "Local Fund" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .67
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE TG-AVAIL AS LOGICAL INITIAL no 
     LABEL "Show Available %" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.4 BY .76 NO-UNDO.

DEFINE VARIABLE tg-value AS LOGICAL INITIAL no 
     LABEL "Show Active Funds" 
     VIEW-AS TOGGLE-BOX
     SIZE 24 BY .76 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY DPND-BRW FOR 
      T-ALPDPND SCROLLING.

DEFINE QUERY FUND-BRW FOR 
      T-PRODFUND SCROLLING.

DEFINE QUERY Opr-BRW FOR 
      ST-PRODFUND SCROLLING.

DEFINE QUERY Sur-BRW FOR 
      AT-PRODFUND SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DPND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DPND-BRW MAIN-FRAME _FREEFORM
  QUERY DPND-BRW DISPLAY
      T-ALPDPND.Dp_Name         FORMAT "x(47)"
      T-ALPDPND.OprSelct        COLUMN-FGCOLOR 9 COLUMN-FONT 8
      T-ALPDPND.Dp_DoBirth 
      T-ALPDPND.Dp_Age          FORMAT ">>9"
      T-ALPDPND.Dp_Activ_pct    FORMAT ">>9.99 %" LABEL-BGCOLOR 9 LABEL-FGCOLOR 15 COLUMN-FGCOLOR 9 COLUMN-FONT 8
      T-ALPDPND.ShareValue      WIDTH 19 LABEL-BGCOLOR 9 LABEL-FGCOLOR 15 COLUMN-FGCOLOR 9 COLUMN-FONT 8
      T-ALPDPND.oprShare        LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      T-ALPDPND.RemValue        WIDTH 19 LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      T-ALPDPND.oprAlert
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 151.4 BY 3.33 EXPANDABLE.

DEFINE BROWSE FUND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FUND-BRW MAIN-FRAME _FREEFORM
  QUERY FUND-BRW DISPLAY
      T-PRODFUND.FundCode COLUMN-LABEL " Fin. Instrument" FORMAT "X(15)"
      T-PRODFUND.FundDesc COLUMN-LABEL " Financial Instrument (F/I) Name" FORMAT "X(40)"
      T-PRODFUND.RP-Share COLUMN-LABEL " R-Prem%" FORMAT ">>>9.99 %" LABEL-BGCOLOR 9 LABEL-FGCOLOR 15 COLUMN-FGCOLOR 9 COLUMN-FONT 8
      (IF TG-AVAIL THEN T-PRODFUND.FundAPct ELSE T-PRODFUND.FundPct)   COLUMN-LABEL " % A L L" FORMAT ">>>9.99%" LABEL-BGCOLOR 1 LABEL-FGCOLOR 15 COLUMN-FGCOLOR 1 COLUMN-FONT 8
      T-PRODFUND.AvailUnits COLUMN-LABEL " Avail.#Units" FORMAT "->>>,>>>,>>>,>>9.99<<<<<<" WIDTH 20 COLUMN-FGCOLOR 9 COLUMN-FONT 8
      T-PRODFUND.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(8)" COLUMN-FGCOLOR 9
      T-PRODFUND.AvailNow  COLUMN-LABEL " Today's Value " FORMAT "->>>,>>>,>>>,>>9.99<" WIDTH 18 COLUMN-FGCOLOR 9 COLUMN-FONT 8
      T-PRODFUND.LocalFund COLUMN-LABEL "  Local ? " FORMAT "  yes/" COLUMN-FGCOLOR 9 
      T-PRODFUND.FundShare COLUMN-LABEL " Share  %" FORMAT ">>>9.99 %" LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
  ENABLE
      T-PRODFUND.FundShare
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 151.6 BY 8.29 EXPANDABLE.

DEFINE BROWSE Opr-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Opr-BRW MAIN-FRAME _FREEFORM
  QUERY Opr-BRW DISPLAY
      ST-PRODFUND.FundCode    COLUMN-LABEL " F / I" FORMAT "X(12)"
      ST-PRODFUND.FundDesc    COLUMN-LABEL " Financial Instrument (F/I) Name" FORMAT "X(34)"
      ST-PRODFUND.OprSelct    COLUMN-FGCOLOR 9 COLUMN-FONT 8
      ST-PRODFUND.AvailUnits  COLUMN-LABEL " Avail.#Units" FORMAT "->>>,>>>,>>>,>>9.99<<<<<<" WIDTH 20 COLUMN-FGCOLOR 9 COLUMN-FONT 8
      ST-PRODFUND.Cur_Short   COLUMN-LABEL " C/Y" FORMAT "X(6)" COLUMN-FGCOLOR 9
      ST-PRODFUND.AvailNow    COLUMN-LABEL "Today's Value " FORMAT "->>>,>>>,>>>,>>9.99<" WIDTH 18 COLUMN-FGCOLOR 9 COLUMN-FONT 8
      ST-PRODFUND.OprPct      LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      ST-PRODFUND.OprUnit     COLUMN-LABEL " #Units" FORMAT ">>>,>>>,>>>,>>9.99<<<<<<" WIDTH 20 LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      ST-PRODFUND.OprValue    COLUMN-LABEL " Value" FORMAT ">>>,>>>,>>>,>>9.99<" WIDTH 15 LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
  ENABLE
      ST-PRODFUND.OprPct
      ST-PRODFUND.OprUnit
      ST-PRODFUND.OprValue
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 151 BY 5.91 EXPANDABLE.

DEFINE BROWSE Sur-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Sur-BRW MAIN-FRAME _FREEFORM
  QUERY Sur-BRW DISPLAY
      AT-PRODFUND.FundCode    COLUMN-LABEL " F / I" FORMAT "X(12)"
      AT-PRODFUND.FundDesc    COLUMN-LABEL " Financial Instrument" FORMAT "X(28)"
      aT-PRODFUND.OprUnit     COLUMN-LABEL " #Units" FORMAT ">>>,>>>,>>>,>>9.99<<<<<<" LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      aT-PRODFUND.OprValue    COLUMN-LABEL " Value" FORMAT ">>>,>>>,>>>,>>9.99<"  LABEL-BGCOLOR 15 LABEL-FGCOLOR 12 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      aT-PRODFUND.Cur_Short   COLUMN-LABEL " C/Y" FORMAT "X(6)" COLUMN-FGCOLOR 9
      at-PRODFUND.CCseq       COLUMN-LABEL " A/C#" FORMAT "99"
      aT-PRODFUND.OprfValue    COLUMN-LABEL " Value"   FORMAT ">>,>>>,>>>,>>9.99<"  WIDTH 17 LABEL-FGCOLOR 3 COLUMN-FGCOLOR 3 COLUMN-FONT 8
      aT-PRODFUND.OprpValue    COLUMN-LABEL " Value/"  FORMAT ">>,>>>,>>>,>>9.99<"  WIDTH 17 LABEL-FGCOLOR 3 COLUMN-FGCOLOR 3 COLUMN-FONT 8
      aT-PRODFUND.OprcValue    COLUMN-LABEL " Value"   FORMAT ">>,>>>,>>>,>>9.99<"  WIDTH 17 LABEL-FGCOLOR 3 COLUMN-FGCOLOR 3 COLUMN-FONT 8
ENABLE
      at-PRODFUND.CCseq
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 151.4 BY 5.1 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_VALID AT ROW 1.48 COL 126.4 HELP
          "Set Display Order"
     B_Print AT ROW 1.48 COL 132.4
     B_Save AT ROW 1.48 COL 137.8
     B_Help AT ROW 1.48 COL 143.2
     B_Done AT ROW 1.48 COL 149.2
     CB_acckey AT ROW 2.05 COL 11.2 COLON-ALIGNED
     CB_Operation AT ROW 3.24 COL 11.2 COLON-ALIGNED
     RS-Surrender AT ROW 3.24 COL 41 NO-LABEL
     CB_Profiles AT ROW 3.24 COL 65 COLON-ALIGNED HELP
          "Investment Profiles"
     f_scur AT ROW 3.29 COL 81 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     f_scurd AT ROW 3.29 COL 89.6 COLON-ALIGNED NO-LABEL
     f_scc AT ROW 3.29 COL 115 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     f_sacc AT ROW 3.29 COL 127.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Opr-BRW AT ROW 4.62 COL 3.6
     LL_DeducePolicyCost AT ROW 4.62 COL 27.4 HELP
          "Does the Client wish to Pay Policy as Part of his 1st Premium?"
     LD_excpt AT ROW 5.29 COL 35.6 COLON-ALIGNED HELP
          "Accidental Death Sum Insured" DEBLANK  AUTO-RETURN 
     LD_expCost AT ROW 6.33 COL 35.6 COLON-ALIGNED HELP
          "Accidental Death Sum Insured" AUTO-RETURN 
     LD_expFstprm AT ROW 7.48 COL 35.6 COLON-ALIGNED HELP
          "Accidental Death Sum Insured" AUTO-RETURN 
     LD_StlFeeExp AT ROW 8.48 COL 35.6 COLON-ALIGNED HELP
          "Accidental Death Sum Insured" DEBLANK  AUTO-RETURN 
     LD_1stAllocExp AT ROW 9.71 COL 35.6 COLON-ALIGNED HELP
          "Accidental Death Sum Insured"
     TG-AVAIL AT ROW 10.71 COL 72
     RS-paymod AT ROW 10.71 COL 94.6 NO-LABEL
     tg-value AT ROW 10.71 COL 130
     DPND-BRW AT ROW 11.52 COL 3.2
     FUND-BRW AT ROW 11.76 COL 3.2
     LD_SurCost AT ROW 12.29 COL 13.6 COLON-ALIGNED AUTO-RETURN 
     Sur-BRW AT ROW 14.95 COL 3.2
     T-PRODFUND.FundMand AT ROW 21 COL 5.4
          VIEW-AS TOGGLE-BOX
          SIZE 14.4 BY .62
          FGCOLOR 1 
     CB_QUERY AT ROW 21 COL 129 COLON-ALIGNED NO-LABEL
     LL_LocalFund AT ROW 21.67 COL 5.4
     B_GO-2 AT ROW 22.19 COL 147 HELP
          "Set Display Order"
     cAccountNo AT ROW 1.19 COL 12 COLON-ALIGNED HELP
          "Product Code"
     F_PolicyName AT ROW 1.19 COL 37.4 COLON-ALIGNED NO-LABEL
     cAccCYDesc AT ROW 1.91 COL 74.6 COLON-ALIGNED HELP
          "Product Code"
     dFUnits AT ROW 20.86 COL 70.8 COLON-ALIGNED
     dBid AT ROW 20.86 COL 108.4 COLON-ALIGNED
     T-PRODFUND.MinPct AT ROW 21 COL 29.8 COLON-ALIGNED FORMAT ">>9.99 %"
           VIEW-AS TEXT 
          SIZE 10.4 BY .67
          FGCOLOR 1 FONT 8
     dFUnitsHeld AT ROW 21.52 COL 70.8 COLON-ALIGNED
     dAsk AT ROW 21.52 COL 108.4 COLON-ALIGNED
     dFValue AT ROW 22.24 COL 70.8 COLON-ALIGNED
     dFPOLValue AT ROW 22.24 COL 103.4 COLON-ALIGNED
     T-PRODFUND.SwitchMinUnits AT ROW 22.38 COL 26.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 17.4 BY .67
          FGCOLOR 1 FONT 8
     dFValueHeld AT ROW 22.91 COL 70.8 COLON-ALIGNED
     dFPOLValueHeld AT ROW 22.91 COL 103.4 COLON-ALIGNED
     T-PRODFUND.SwitchMinValue AT ROW 23.14 COL 26.6 COLON-ALIGNED
          LABEL "Value"
           VIEW-AS TEXT 
          SIZE 17.4 BY .67
          FGCOLOR 1 FONT 8
     dFAvail AT ROW 23.67 COL 70.8 COLON-ALIGNED
     dFPOLAvail AT ROW 23.67 COL 103.4 COLON-ALIGNED
     T-PRODFUND.MinBalUnits AT ROW 23.95 COL 26.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 17.4 BY .67
          FGCOLOR 1 FONT 8
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LD_MinLocalPct AT ROW 23.95 COL 140.8 COLON-ALIGNED
     dTotalValue AT ROW 24.62 COL 103.4 COLON-ALIGNED
     dLocalPct AT ROW 24.67 COL 140.8 COLON-ALIGNED
     T-PRODFUND.MinBalValue AT ROW 24.71 COL 26.6 COLON-ALIGNED
          LABEL "Value"
           VIEW-AS TEXT 
          SIZE 17.4 BY .62
          FGCOLOR 1 FONT 8
     RECT-158 AT ROW 20.62 COL 46.8
     RECT-155 AT ROW 11 COL 2.4
     RECT-160 AT ROW 20.62 COL 130.2
     RECT-157 AT ROW 20.62 COL 2.4
     RECT-159 AT ROW 23.52 COL 130.2
     RECT-154 AT ROW 4.43 COL 2.4
     RECT-156 AT ROW 11 COL 2.4
     RECT-145 AT ROW 1.19 COL 125.4
     RECT-151 AT ROW 17.71 COL 114
     " F/I Business Rules" VIEW-AS TEXT
          SIZE 19.4 BY .62 AT ROW 20.29 COL 3.8
     " Local F/I" VIEW-AS TEXT
          SIZE 10.2 BY .62 AT ROW 23.19 COL 131.4
     " Distribute to F/I as Following:" VIEW-AS TEXT
          SIZE 29.2 BY .62 AT ROW 10.91 COL 4
          FONT 4
     " Query" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 20.29 COL 132
          FONT 4
     SPACE(16.39) SKIP(4.84)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Account Financial Instruments Status".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-FUNDS B "?" ? ims FUNDS
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: B-ULPTRANS B "?" ? ims ULPTRANS
      TABLE: R-ULPTRANS B "?" ? ims ULPTRANS
      TABLE: T-ALPDPND T "?" NO-UNDO ims ALPDPND
      ADDITIONAL-FIELDS:
          FIELD OprSelct    AS LOG LABEL "Slct"   FORMAT "  >/"
          FIELD ShareValue  AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD oprShare    AS DEC LABEL "Share %" FORMAT ">>>9.99 %"
          FIELD OprAlert    as char label "Alert" format "x(15)"
          FIELD RemValue  AS DEC LABEL "Remaining" FORMAT "->>>,>>>,>>>,>>9.99<"
          
      END-FIELDS.
      TABLE: T-PRODFUND T "?" NO-UNDO ims PRODFUND
      ADDITIONAL-FIELDS:
          FIELD ACC_KEY  AS CHAR LABEL "A/c" FORMAT "X(4)"
          FIELD FundType  AS CHAR LABEL "Type" FORMAT "X(1)"
          FIELD FundShare AS DEC LABEL "Share %" FORMAT ">>9.99 %"
          FIELD FundDesc  AS CHAR LABEL "Fund Name" FORMAT "X(60)"
          FIELD LocalFund AS LOG LABEL "Local" FORMAT "yes/no"
          FIELD Cur_Code AS CHAR LABEL "C/Y" FORMAT "99"
          FIELD Cur_Short AS CHAR LABEL "C/Y" FORMAT "XXXX"
          FIELD Cur_Desc AS CHAR LABEL "C/Y Desc" FORMAT "X(40)"
          FIELD Nbr_Dec AS INT LABEL "#Dec" FORMAT "9"
          FIELD CalCode AS CHAR LABEL "Cal" FORMAT "99"
          FIELD RP-Share  AS DEC LABEL "R-Prem %" FORMAT ">>9.99%"
          FIELD BalUnits AS DEC LABEL "#Units" FORMAT "->>>,>>>,>>9.99<<<<<<"
          FIELD BalValue AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD PolBalValue AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD PolNowValue AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD UnitsHeld AS DEC LABEL "#UHeld" FORMAT "->>>,>>>,>>9.99<<<<<<"
          FIELD ValueHeld AS DEC LABEL "#V-Avail" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD POLValueHeld AS DEC  LABEL "#V-Avail" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD AvailUnits AS DEC LABEL "#U-Avail" FORMAT "->>>,>>>,>>9.99<<<<<<"
          FIELD AvailValue AS DEC LABEL "#V-Avail" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD AvailNow   AS DEC LABEL "#V-Avail" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD FundPct  AS DEC LABEL "Fund %" FORMAT ">>9.99%"
          FIELD FundAPct AS DEC LABEL "Fund A%" FORMAT ">>9.99%"
          FIELD NewFundPct  AS DEC LABEL "Fund %" FORMAT ">>9.99%"
          FIELD OprSelct    AS LOG LABEL "Slct"   FORMAT "  >/"
          FIELD OprAllow    AS char LABEL "Allowed"   FORMAT "x(1)"
          FIELD OprPct      AS DEC LABEL "  Unit %" FORMAT ">>>>9.99%"
          FIELD OprUnit     as dec LABEL "#Units" FORMAT ">>>,>>>,>>9.99<<<<<<"
          FIELD OprValue    AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD OprfValue    AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD OprpValue    AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD OprcValue    AS DEC LABEL "Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD FrstDate    as DATE LABEL "1st Entry" format "99/99/9999"
          FIELD LastSwitch  as DATE LABEL "Last Switching" Format "99/99/9999"
          FIELD BIDRATE     AS DEC  LABEL "Bid" FORMAT ">>>,>>>,>>9.9<<<<<<"
          FIELD askRATE     AS DEC  LABEL "Ask" FORMAT ">>>,>>>,>>9.9<<<<<<"
          FIELD NewValue AS DEC LABEL "New Value" FORMAT "->>>,>>>,>>>,>>9.99<"
          FIELD NewShare AS DEC LABEL "New Share %" FORMAT ">>9.99 %"
          FIELD CCseq as int label "Card" format "99"
          FIELD CCAcc as char
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB Opr-BRW f_sacc MAIN-FRAME */
/* BROWSE-TAB DPND-BRW tg-value MAIN-FRAME */
/* BROWSE-TAB FUND-BRW DPND-BRW MAIN-FRAME */
/* BROWSE-TAB Sur-BRW LD_SurCost MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "FISWITCH-MAIN".

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cAccCYDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cAccountNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Profiles IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       CB_Profiles:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dAsk IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dBid IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dFAvail IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dFPOLAvail IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dFPOLValue IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dFPOLValueHeld IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dFUnits IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dFUnitsHeld IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dFValue IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dFValueHeld IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dLocalPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       dLocalPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dTotalValue IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       dTotalValue:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX T-PRODFUND.FundMand IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       T-PRODFUND.FundMand:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN F_PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN f_sacc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       f_sacc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN f_scc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       f_scc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN f_scur IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       f_scur:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN f_scurd IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       f_scurd:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_1stAllocExp IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LD_1stAllocExp:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_excpt IN FRAME MAIN-FRAME
   NO-DISPLAY 5                                                         */
ASSIGN 
       LD_excpt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_expCost IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_expFstprm IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_MinLocalPct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_StlFeeExp IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LD_StlFeeExp:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_SurCost IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_DeducePolicyCost IN FRAME MAIN-FRAME
   NO-DISPLAY 5                                                         */
ASSIGN 
       LL_DeducePolicyCost:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_LocalFund IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LL_LocalFund:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN T-PRODFUND.MinBalUnits IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       T-PRODFUND.MinBalUnits:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN T-PRODFUND.MinBalValue IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL                                                */
ASSIGN 
       T-PRODFUND.MinBalValue:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN T-PRODFUND.MinPct IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-FORMAT                                               */
ASSIGN 
       T-PRODFUND.MinPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-154 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-155 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-156 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-157 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-158 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-159 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-160 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET RS-paymod IN FRAME MAIN-FRAME
   NO-DISPLAY 6                                                         */
ASSIGN 
       RS-paymod:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET RS-Surrender IN FRAME MAIN-FRAME
   NO-DISPLAY 6                                                         */
ASSIGN 
       RS-Surrender:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE Sur-BRW IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN T-PRODFUND.SwitchMinUnits IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       T-PRODFUND.SwitchMinUnits:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN T-PRODFUND.SwitchMinValue IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL                                                */
ASSIGN 
       T-PRODFUND.SwitchMinValue:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DPND-BRW
/* Query rebuild information for BROWSE DPND-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-ALPDPND where T-ALPDPND.DP_AGE <> 0 NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE DPND-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FUND-BRW
/* Query rebuild information for BROWSE FUND-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE FUND-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Opr-BRW
/* Query rebuild information for BROWSE Opr-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype AND ST-PRODFUND.OprAllow = "" NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE Opr-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Sur-BRW
/* Query rebuild information for BROWSE Sur-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH AT-PRODFUND where /*aT-PRODFUND.FundType < "3"
                                               and*/ aT-PRODFUND.AvailUnits > 0
                                               and aT-PRODFUND.oprselct  NO-LOCK
                                             BY aT-PRODFUND.FundCode.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE Sur-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Account Financial Instruments Status */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   /*
   if B_Save:sensitive then do:
    LL_Work = no.
    MESSAGE "You have started an Operation...!!!" skip
            "Do you like to Keep a copy of you Tansaction as Pending??" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF LL_Work = ? THEN RETURN NO-APPLY.
    IF LL_WORK THEN DO:
       RUN CreateTrans("0").
    END.
   end.
   */
   LL_LEAVE = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GO-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GO-2 MAIN-FRAME
ON CHOOSE OF B_GO-2 IN FRAME MAIN-FRAME /* Go */
DO:
   RUN call-query.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
    IF LI_TRNSEQ = 0 THEN li_trnseq = NEXT-VALUE(TrnSeq).
    RUN Outprint.

    /*run reportbuilder*/
    ASSIGN /* B_Print:SENSITIVE = NO */
           B_Save:SENSITIVE = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to Proceed with your Operation...?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
     UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   
   RUN SaveOrder.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   
   RUN canclReas.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Irregular") > 0 THEN DO:
      IF AVAILABLE POLCOM THEN RUN CreateTrans("2").
      ELSE DO:
         MESSAGE "Issuing of an Irregular Premium <<<<Not Yet>>>>>".
         return no-apply.
      END.
   END.
   ELSE DO:
       
      RUN PlaceOpr.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      
      RUN CreateTrans("1").
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   END.
   MESSAGE "NORMAL TRANSACTION".
   IF AVAILABLE ULPTRANS   THEN DO:
      ASSIGN  B_valid:sensitive = NO
              b_print:sensitive = NO
              B_Save:sensitive = NO.
      APPLY "CHOOSE" TO B_Done.
      RETURN NO-APPLY.
   END.
   RUN SetTables.
   ASSIGN CB_Operation:SCREEN-VALUE = {&POL-VALUE}.
   APPLY "VALUE-CHANGED" TO CB_Operation.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_VALID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_VALID MAIN-FRAME
ON CHOOSE OF B_VALID IN FRAME MAIN-FRAME /* Validate */
DO:
    RUN SaveOrder.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    ASSIGN B_Print:SENSITIVE = YES
           B_VALID:SENSITIVE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_acckey
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_acckey MAIN-FRAME
ON VALUE-CHANGED OF CB_acckey IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_acctype CB_acckey}.

   APPLY "value-changed" TO CB_Operation.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Operation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Operation MAIN-FRAME
ON VALUE-CHANGED OF CB_Operation IN FRAME MAIN-FRAME /* Operation */
DO:
   ASSIGN CB_Operation.
   RUN SetOperation.
   IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-VALUE}) = 0 THEN DO:
      RUN SetSwitchingFund.
   END.
   IF lookup(CB_Operation:SCREEN-VALUE,"Surrender,Total Surrender," + {&DEP-SURREND}  ) = 0 then do:
      APPLY "VALUE-CHANGED" TO FUND-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Profiles
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Profiles MAIN-FRAME
ON VALUE-CHANGED OF CB_Profiles IN FRAME MAIN-FRAME /* Profile */
DO:
   DEF VAR LC_out AS CHAR NO-UNDO.
   DEF VAR LC_in  AS CHAR NO-UNDO.
   ASSIGN CB_Profiles
          LC_Work = CB_PROFILES:SCREEN-VALUE
          LI_Work = CB_Profiles:LOOKUP(LC_Work)
          B_Save:SENSITIVE = no
          B_print:sensitive = NO.
   IF LI_Work > 2 AND NUM-ENTRIES(cProfileSeq) >= LI_Work THEN DO:
      iProfileNo  = INTEGER(ENTRY(LI_Work, cProfileSeq)).
      LC_profil = STRING(iProfileNo).
      RUN LoadProfile.
   END.
   ELSE DO: 
      CASE LI_Work:
         WHEN  1 THEN ASSIGN iProfileNo  = 0
                             cLoadedProfileList = ""
                             cLoadedProfilePct  = ""
                             LC_profil = "0".
         WHEN  2 THEN ASSIGN iProfileNo  = 0
                             cLoadedProfileList = cFundsList
                             cLoadedProfilePct  = cFundsPct
                             LC_profil = "P".
         OTHERWISE    ASSIGN iProfileNo  = 0
                             cLoadedProfileList = "Local Fund"
                             cLoadedProfilePct  = STRING(LD_MinLocalPct)
                             LC_profil = "L".
      END.
   END.
   IF cLoadedProfileList <> "" THEN DO:
       CASE CB_Operation:SCREEN-VALUE:
            WHEN {&POL-SWITCH} THEN DO:
               RUN insur\funds\ProfileSwitch.p(polcom.pol_serno,cLoadedProfileList + "|" + cLoadedProfilePct, NO, OUTPUT LC_out,OUTPUT LC_in).
               RUN FILLPROF(LC_OUT,LC_IN).
               IF CAN-FIND(FIRST ordhdr WHERE ORDHDR.OrdHdr_Status = "W"
                                          AND ORDHDR.Acc_Key       = cAccountNo
                                          AND Ordhdr.pin           = viPin
                                          AND ORDHDR.Trns_Type     = "8" NO-LOCK) THEN DO:
                   MESSAGE "At least one Pending 'Switching Order'" VIEW-AS ALERT-BOX WARNING.  
               END.
               ELSE DO:
                   IF CAN-FIND(FIRST ordhdr WHERE ORDHDR.OrdHdr_Status = "W"
                                              AND ORDHDR.Acc_Key       = cAccountNo
                                              AND Ordhdr.pin           = viPin NO-LOCK) THEN DO:
                       MESSAGE "At least one Pending Order" VIEW-AS ALERT-BOX WARNING.  
                   END.
               END.
            END.
            WHEN "Irregular" THEN DO:
                RUN fillShare(cLoadedProfileList,cLoadedProfilePct).
                RUN ComputePremium.
            END.
       END.
   END.
   ELSE DO:
       CASE CB_Operation:SCREEN-VALUE:
            WHEN {&POL-SWITCH} THEN DO:
                IF CAN-FIND (FIRST BT-PRODFUND WHERE BT-PRODFUND.oprselct NO-LOCK) THEN
                   T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = no.
            END.
            WHEN "Irregular" THEN DO:
                RUN ComputePremium.
            END.
       END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_QUERY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_QUERY MAIN-FRAME
ON VALUE-CHANGED OF CB_QUERY IN FRAME MAIN-FRAME
DO:
    ASSIGN CB_query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DPND-BRW
&Scoped-define SELF-NAME DPND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DPND-BRW MAIN-FRAME
ON ENTRY OF DPND-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DPND-BRW MAIN-FRAME
ON MOUSE-SELECT-DBLCLICK OF DPND-BRW IN FRAME MAIN-FRAME
DO:
    IF P_ACTION = "VIEW" THEN RETURN "".
    
    FIND FIRST BT-ALPDPND WHERE BT-ALPDPND.oprselct NO-LOCK NO-ERROR.
    IF AVAILABLE BT-ALPDPND AND RECID(BT-ALPDPND) <> RECID(T-ALPDPND) THEN RETURN NO-APPLY.
    
    FIND BT-ALPDPND WHERE RECID(BT-ALPDPND) = RECID(T-ALPDPND) NO-WAIT NO-ERROR.
    IF AVAILABLE BT-ALPDPND THEN DO:
       assign BT-ALPDPND.oprselct = NOT BT-ALPDPND.oprselct.
       IF BT-ALPDPND.oprselct = no THEN assign BT-ALPDPND.oprShare = 0
                                               BT-ALPDPND.oprAlert = ""
                                               BT-ALPDPND.RemValue = 0.
       ELSE DO:
          RUN GETpct.
       END.
       DPND-brw:refresh().
       ASSIGN B_Print:SENSITIVE = NO
              B_save:SENSITIVE = NO.
    END.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FUND-BRW
&Scoped-define SELF-NAME FUND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUND-BRW MAIN-FRAME
ON ENTRY OF FUND-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUND-BRW MAIN-FRAME
ON ROW-LEAVE OF FUND-BRW IN FRAME MAIN-FRAME
DO:
   IF (dec(replace(T-PRODFUND.FundShare:SCREEN-VALUE IN BROWSE fund-BRW,"%","")) <> T-PRODFUND.FundShare) THEN DO:
      ASSIGN b_valid:SENSITIVE = YES
             B_Print:SENSITIVE = NO
             b_save:SENSITIVE = NO.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUND-BRW MAIN-FRAME
ON VALUE-CHANGED OF FUND-BRW IN FRAME MAIN-FRAME
DO:
    IF AVAILABLE T-PRODFUND THEN DO:
       ASSIGN cFundCode  = T-PRODFUND.FundCode
              cAccKey    = T-PRODFUND.ACC_KEY
              LL_LocalFund = T-PRODFUND.LocalFund
              dFUnits = T-PRODFUND.BalUnits
              dFUnitsHeld = T-PRODFUND.UnitsHeld
              dBid = T-PRODFUND.BidRate
              dAsk = T-PRODFUND.AskRate
              
              dFValue = T-PRODFUND.BalValue
              dFValue:LABEL = "Units Value /" + T-PRODFUND.Cur_Short
              dFValueHeld = T-PRODFUND.ValueHeld
              dFValueHeld:LABEL = "Units Held Value /" + T-PRODFUND.Cur_Short

              dFPOLValue = T-PRODFUND.PolBalValue
              dFPOLValue:LABEL = cCYShort
              dFPOLValueHeld = T-PRODFUND.POLValueHeld
              dFPOLValueHeld:LABEL = cCYShort
              T-PRODFUND.SwitchMinValue:label = "Value / " + T-PRODFUND.Cur_Short
              T-PRODFUND.MinBalValue:label = "Value / " + T-PRODFUND.Cur_Short
              dfAvail = T-PRODFUND.AvailValue
              dfAvail:label = "Available /" + T-PRODFUND.Cur_Short
              dfpolAvail = dFPOLValue - dFPOLValueHeld
              dfpolAvail:label = cCYShort
              .
              
       DISPLAY {&LIST-3} WITH FRAME MAIN-FRAME.
    END.
    ELSE DO:
       assign cFundCode  = ""
              cAccKey    = "".
       HIDE {&LIST-3} IN FRAME MAIN-FRAME.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f_sacc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_sacc MAIN-FRAME
ON LEAVE OF f_sacc IN FRAME MAIN-FRAME /* A/c */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f_scc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_scc MAIN-FRAME
ON HELP OF f_scc IN FRAME MAIN-FRAME /* CC */
DO:
  &SCOPED-DEFINE DESC-FIELD    f_sacc
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\PINCards.w(POLCOM.Acc_PIN, False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD    
  &UNDEFINE DISPLAY-MSG

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_scc MAIN-FRAME
ON LEAVE OF f_scc IN FRAME MAIN-FRAME /* CC */
DO:
  ASSIGN {&SELF-NAME}.
  assign B_Save:SENSITIVE = no
         B_print:sensitive = NO.
  IF {&SELF-NAME} <> 0  THEN DO:
      RUN lib\GetCrdNo.p (POLCOM.Acc_PIN, {&SELF-Name}, yes, OUTPUT f_sacc).
      ASSIGN f_sacc:SCREEN-VALUE = f_sacc.
      IF RETURN-VALUE = "EXPIRED" THEN DO:
         MESSAGE "Card has Expired or was Stopped!".
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = "0"
                {&SELF-NAME}
                f_sacc:SCREEN-VALUE = ""
                f_sacc.
      END.
      IF f_scur <> "" AND {&SELF-NAME} <> 0 THEN DO:
          FIND CRCARDS WHERE CRCARDS.PIN = POLCOM.Acc_PIN 
                         AND CRCARDS.CC_Seq = {&SELF-Name} NO-LOCK NO-ERROR.
          IF NOT AVAILABLE CRCARDS OR NOT CAN-DO(CRCARDS.Cur_List,f_scur) THEN DO:
              MESSAGE "C/Y not allowed in this Card!".
              ASSIGN {&SELF-NAME}:SCREEN-VALUE = "0"
                     {&SELF-NAME}
                     f_sacc:SCREEN-VALUE = ""
                     f_sacc.
          END.
      END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f_scur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_scur MAIN-FRAME
ON HELP OF f_scur IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD   f_scurd
  &SCOPED-DEFINE DISPLAY-MSG  YES
  {incl\FldHelp.i "HELP\CUR_CODE.W( TRUE, INPUT-OUTPUT LC_RETURN)")}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_scur MAIN-FRAME
ON LEAVE OF f_scur IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD   f_scurd
  &SCOPED-DEFINE DISPLAY-MSG  YES
  ASSIGN {&SELF-NAME}.
  assign B_Save:SENSITIVE = no
         B_print:sensitive = NO.

  IF {&SELF-NAME} <> "" THEN DO:
     RUN Lib\GetCYDes.p ({&SELF-NAME},{&DISPLAY-MSG} , OUTPUT {&DESC-FIELD}).
     ASSIGN {&DESC-FIELD}:PRIVATE-DATA = ENTRY(2,{&DESC-FIELD})
            {&DESC-FIELD} = ENTRY(1,{&DESC-FIELD})
            {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
     IF RETURN-VALUE = "ERROR" THEN DO:
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
     IF {&SELF-NAME} = vcCurCode THEN DO:
        MESSAGE "You are selecting the Currency of the Policy".
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
     FIND FIRST BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                              AND BT-PRODFUND.FundType = "3"
                              AND BT-PRODFUND.Cur_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
     IF NOT AVAILABLE BT-PRODFUND THEN DO:
        MESSAGE "No Current Account with selected Currency is defined for this product".
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
     if lookup(CB_Operation:SCREEN-VALUE,"Surrender,Total Surrender," + {&DEP-SURREND} ) > 0 then do:
        aT-PRODFUND.oprcvalue:Label in browse Sur-Brw = "Value/"+ {&DESC-FIELD}:PRIVATE-DATA.
        FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                               AND BT-PRODFUND.oprselct:
            IF BT-PRODFUND.OprFValue > 0 THEN DO:
               RUN GETCURRATE(BT-PRODFUND.Cur_Code,f_SCUR,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
               BT-PRODFUND.OprCValue  = ROUND(BT-PRODFUND.OprFValue * Ld_Currate ,Li_adec).
            END.
        END.
        {&OPEN-QUERY-Sur-BRW}
     end.
  END.
  else do:
     assign f_scc:SCREEN-VALUE = ""
            f_sacc:SCREEN-VALUE = ""
            f_scurd:SCREEN-VALUE = ""
            f_scc
            f_sacc
            f_scurd.

     if lookup(CB_Operation:SCREEN-VALUE,"Surrender,Total Surrender," + {&DEP-SURREND} ) > 0 then do:
        aT-PRODFUND.oprcvalue:Label in browse Sur-Brw = "Value".
        FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                               AND BT-PRODFUND.oprselct:
            IF BT-PRODFUND.OprFValue > 0 THEN DO:
               BT-PRODFUND.OprCValue  = 0.
            END.
        END.
        {&OPEN-QUERY-Sur-BRW}
     end.
  end.
  APPLY "LEAVE" TO F_SCC.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f_scurd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_scurd MAIN-FRAME
ON LEAVE OF f_scurd IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_1stAllocExp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_1stAllocExp MAIN-FRAME
ON LEAVE OF LD_1stAllocExp IN FRAME MAIN-FRAME /* Investment */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_excpt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_excpt MAIN-FRAME
ON LEAVE OF LD_excpt IN FRAME MAIN-FRAME /* Premium */
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_DeducePolicyCost
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_DeducePolicyCost MAIN-FRAME
ON VALUE-CHANGED OF LL_DeducePolicyCost IN FRAME MAIN-FRAME /* Deduce Transaction Cost from Premium */
DO:
   ASSIGN {&SELF-NAME}.

      ASSIGN LD_expCost =  vdcost.
      IF NOT LL_DeducePolicyCost THEN
         RUN lib\RoundUp.p (polcom.roundto, INPUT-OUTPUT LD_expCost).
      ASSIGN LD_expCost:SCREEN-VALUE IN FRAME MAIN-FRAME = STRING(LD_expCost).

   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Opr-BRW
&Scoped-define SELF-NAME Opr-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Opr-BRW MAIN-FRAME
ON ENTRY OF Opr-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Opr-BRW MAIN-FRAME
ON MOUSE-SELECT-DBLCLICK OF Opr-BRW IN FRAME MAIN-FRAME
DO:
   DEF VAR LL_OQ AS LOG NO-UNDO.
   DEF VAR LR_WORK AS RECID NO-UNDO.
   IF P_ACTION = "VIEW" THEN RETURN "".
   
   IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-VALUE} + ",Total Surrender") = 0 AND AVAILABLE ST-PRODFUND AND ST-PRODFUND.AvailUnits > 0 AND cLoadedProfileList = "" THEN DO:
      IF ST-PRODFUND.oprselct = no and LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Surrender," + {&DEP-SURREND}) > 0 THEN DO:
         IF ST-PRODFUND.Frstdate <> ? and (today - ST-PRODFUND.Frstdate) < ST-PRODFUND.holdingDelay then do:
            IF today - ST-PRODFUND.Frstdate < 0  THEN
               message /*"At least a Period of" ST-PRODFUND.holdingDelay "Holding day(s) is Mandatory before first Sale" skip
                       "First Purchase Value Date is" string(ST-PRODFUND.Frstdate,"99/99/9999" skip*/
                       "Next Allowed Sale Date will be after" string(ST-PRODFUND.Frstdate + ST-PRODFUND.holdingDelay,"99/99/9999").
            ELSE 
               message "At least a Period of" ST-PRODFUND.holdingDelay "Holding day(s) is Mandatory before first Sale" skip
                       /*"First Purchase Value Date is" string(ST-PRODFUND.Frstdate,"99/99/9999") SKIP*/
                       "Next Allowed Date will be after" string(ST-PRODFUND.Frstdate + ST-PRODFUND.holdingDelay,"99/99/9999").
            return "".
         end.
      END.
      
      IF ST-PRODFUND.oprselct = no and CB_Operation:SCREEN-VALUE = {&POL-SWITCH} THEN DO:
         IF ST-PRODFUND.LastSwitch <> ? and (today - ST-PRODFUND.LastSwitch) < ST-PRODFUND.NextSwitchDelay then do:
            IF today - ST-PRODFUND.LastSwitch < 0 THEN
               message /*"At least a Period of" ST-PRODFUND.NextSwitchDelay "day(s) is Mandatory between two Consecutive Switching" skip*/
                       "Next Allowed Switching Date will be after" string(ST-PRODFUND.LastSwitch + ST-PRODFUND.NextSwitchDelay,"99/99/9999").
            ELSE 
               message "At least a Period of" ST-PRODFUND.NextSwitchDelay "day(s) is Mandatory between two Consecutive Switching" skip
                       "Next Switching Date will be after" string(ST-PRODFUND.LastSwitch + ST-PRODFUND.NextSwitchDelay,"99/99/9999").
            return "".
         end.
         /********* One Currency Switching
         FIND FIRST BT-PRODFUND WHERE BT-PRODFUND.oprselct NO-LOCK NO-ERROR.
         IF AVAILABLE BT-PRODFUND THEN DO:
            IF BT-PRODFUND.Cur_Code <> ST-PRODFUND.Cur_Code THEN RETURN NO-APPLY.
         END.
         ELSE DO:
            FOR EACH T-PRODFUND WHERE T-PRODFUND.Cur_Code <> ST-PRODFUND.Cur_Code:
                assign T-PRODFUND.oprAllow = "1".
                ASSIGN LR_WORK = RECID(ST-PRODFUND)
                       LL_OQ = TRUE.
            end.
         END.
         **********************/
      END.
      FIND BT-PRODFUND WHERE RECID(BT-PRODFUND) = RECID(ST-PRODFUND) NO-WAIT NO-ERROR.
      IF AVAILABLE BT-PRODFUND THEN DO:
         assign BT-PRODFUND.oprselct = NOT BT-PRODFUND.oprselct.
         IF BT-PRODFUND.oprselct = no then assign BT-PRODFUND.OprPct  = 0
                                                  BT-PRODFUND.oprAllow = ""
                                                  BT-PRODFUND.oprunit = 0
                                                  BT-PRODFUND.oprValue = 0
                                                  BT-PRODFUND.oprfValue = 0
                                                  BT-PRODFUND.oprpValue = 0
                                                  BT-PRODFUND.oprcValue = 0
                                                  BT-PRODFUND.CCseq = 0
                                                  BT-PRODFUND.CCACC = "".
         opr-brw:refresh().
      end.
      assign B_Save:SENSITIVE = no
             B_print:sensitive = NO.
      IF ST-PRODFUND.oprselct = no THEN DO:
         FIND FIRST BT-PRODFUND WHERE BT-PRODFUND.oprselct NO-LOCK NO-ERROR.
         IF not AVAILABLE BT-PRODFUND THEN do:
            FOR EACH T-PRODFUND:
                assign T-PRODFUND.FundShare = 0
                       T-PRODFUND.oprAllow = "".
            end.
            IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH}) > 0 THEN LL_OQ = TRUE.
            assign B_Save:SENSITIVE = no
                   T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = yes.
            
         end.
      END.
      IF LL_OQ THEN DO:
         OPEN QUERY OPR-BRW
              FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                     AND ST-PRODFUND.FundType < "3" 
                                     and ST-PRODFUND.AvailUnits > 0 
                                     AND ST-PRODFUND.oprAllow = ""  NO-LOCK
                  BY ST-PRODFUND.FundCode.
         REPOSITION OPR-BRW TO RECID LR_WORK NO-ERROR.
      END.
      RUN SetSwitchingFund.
      APPLY "VALUE-CHANGED" TO FUND-BRW.
      APPLY "VALUE-CHANGED" TO opr-BRW.
      {&OPEN-QUERY-Sur-BRW}
      FIND BT-ALPDPND WHERE BT-ALPDPND.oprselct NO-WAIT NO-ERROR.
      IF AVAILABLE BT-ALPDPND THEN DO:
         RUN GETpct.
         {&OPEN-QUERY-dpnd-BRW}
         REPOSITION dpnd-BRW TO RECID RECID(BT-ALPDPND) NO-ERROR.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Opr-BRW MAIN-FRAME
ON ROW-LEAVE OF Opr-BRW IN FRAME MAIN-FRAME
DO:
   IF (dec(replace(ST-PRODFUND.OprPct:SCREEN-VALUE IN BROWSE OPR-BRW,"%","")) <> ST-PRODFUND.OprPct) or
      (dec(ST-PRODFUND.OprUnit:SCREEN-VALUE IN BROWSE OPR-BRW) <> ST-PRODFUND.OprUnit) or 
      (dec(ST-PRODFUND.OprValue:SCREEN-VALUE IN BROWSE OPR-BRW) <> ST-PRODFUND.OprValue) THEN DO:
      ASSIGN ST-PRODFUND.OprPct
             ST-PRODFUND.OprUnit
             ST-PRODFUND.OprValue
             B_Print:SENSITIVE = NO
             b_save:SENSITIVE = NO.
   
      RUN ValidateUnits.
      IF RETURN-VALUE = "" THEN DO:
         ASSIGN B_valid:SENSITIVE = yes
                ST-PRODFUND.OprPct:SCREEN-VALUE   IN BROWSE OPR-BRW = string(ST-PRODFUND.OprPct)
                ST-PRODFUND.OprUnit:SCREEN-VALUE  IN BROWSE OPR-BRW = string(ST-PRODFUND.OprUnit)
                ST-PRODFUND.OprValue:SCREEN-VALUE IN BROWSE OPR-BRW = string(ST-PRODFUND.OprValue). 

         if LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Purchase") <> 0 then
                            T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = no.
         /*APPLY "ENTRY" TO OPR-BRW.*/
      END.
      ELSE ASSIGN ST-PRODFUND.OprPct:SCREEN-VALUE IN BROWSE OPR-BRW = "0"
                  ST-PRODFUND.OprPct
                  ST-PRODFUND.OprUnit:SCREEN-VALUE IN BROWSE OPR-BRW = "0"
                  ST-PRODFUND.OprUnit
                  ST-PRODFUND.OprValue:SCREEN-VALUE IN BROWSE OPR-BRW = "0"
                  ST-PRODFUND.OprValue
                  .
   END.  
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Opr-BRW MAIN-FRAME
ON VALUE-CHANGED OF Opr-BRW IN FRAME MAIN-FRAME
DO:
    
IF AVAILABLE ST-PRODFUND THEN DO:
  IF P_ACTION <> "VIEW" AND LOOKUP(CB_Operation:SCREEN-VALUE,"Total Surrender") = 0 AND cLoadedProfileList = "" THEN DO:
      IF ST-PRODFUND.OprSelct = no  THEN opr-BRW:CURRENT-COLUMN = opr-BRW:FIRST-COLUMN.
       assign ST-PRODFUND.OprUnit:READ-ONLY  IN BROWSE OPR-BRW = (ST-PRODFUND.OprSelct = no)
            ST-PRODFUND.OprPct:READ-ONLY  IN BROWSE OPR-BRW  = (ST-PRODFUND.OprSelct = no)
            ST-PRODFUND.OprValue:READ-ONLY IN BROWSE OPR-BRW = (ST-PRODFUND.OprSelct = no OR ST-PRODFUND.FundType = "3").
    
  END.
  ELSE DO:
     assign ST-PRODFUND.OprUnit:READ-ONLY  IN BROWSE OPR-BRW = YES
            ST-PRODFUND.OprPct:READ-ONLY  IN BROWSE OPR-BRW  = YES
            ST-PRODFUND.OprValue:READ-ONLY IN BROWSE OPR-BRW = YES.
  END.
  DO WITH FRAME MAIN-FRAME:
     ASSIGN cFundCode  = ST-PRODFUND.FundCode
            cAccKey    = ST-PRODFUND.ACC_KEY
            T-PRODFUND.FundMand:screen-value = string(ST-PRODFUND.FundMand)
            LL_LocalFund:screen-value = string(ST-PRODFUND.LocalFund)
            T-PRODFUND.SwitchMinUnits:screen-value = string(ST-PRODFUND.SwitchMinUnits)
            T-PRODFUND.SwitchMinValue:screen-value = string(ST-PRODFUND.SwitchMinValue)
            T-PRODFUND.SwitchMinValue:label = "Value / " + ST-PRODFUND.Cur_Short
            T-PRODFUND.MinBalValue:label = "Value / " + ST-PRODFUND.Cur_Short
            T-PRODFUND.MinPct:screen-value         = STRING(ST-PRODFUND.MinPct)
            T-PRODFUND.MinBalUnits:screen-value    = STRING(ST-PRODFUND.MinBalUnits)
            T-PRODFUND.MinBalValue:screen-value    = STRING(ST-PRODFUND.MinBalValue)
            dFUnits:screen-value = string(ST-PRODFUND.BalUnits)
            dFUnitsHeld:screen-value = string(ST-PRODFUND.UnitsHeld)
            dBid:screen-value = STRING(ST-PRODFUND.BidRate)
            dAsk:screen-value = STRING(ST-PRODFUND.AskRate)
            
            dFValue:screen-value = string(ST-PRODFUND.BalValue)
            dFValue:LABEL = "Units Value /" + ST-PRODFUND.Cur_Short
            dFValueHeld:screen-value = string(ST-PRODFUND.ValueHeld)
            dFValueHeld:LABEL = "Units Held Value /" + ST-PRODFUND.Cur_Short
            dFPOLValue:screen-value = STRING(ST-PRODFUND.PolBalValue)
            dFPOLValue:LABEL = cCYShort
            dFPOLValueHeld:screen-value = STRING(ST-PRODFUND.POLValueHeld)
            dFPOLValueHeld:LABEL = cCYShort
            dfAvail:screen-value = string(ST-PRODFUND.AvailValue)
            dfAvail:label = "Available /" + ST-PRODFUND.Cur_Short
            dfpolAvail:screen-value = string(ST-PRODFUND.PolBalValue - ST-PRODFUND.POLValueHeld)
            dfpolAvail:label = cCYShort
            .
  END.
END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-paymod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-paymod MAIN-FRAME
ON VALUE-CHANGED OF RS-paymod IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  assign B_Save:SENSITIVE = no
         B_print:sensitive = NO.
  IF RS-SURRENDER = 3 THEN DO:
     ASSIGN f_scur:SCREEN-VALUE  = f_scur
            f_scc:SCREEN-VALUE   = string(f_scc)
            f_sacc:SCREEN-VALUE  = f_sacc
            f_scurd:SCREEN-VALUE = f_scurd.
     IF P_ACTION <> "VIEW" THEN 
        ASSIGN f_scur:SENSITIVE = yes
               f_scc:SENSITIVE = (rs-paymod = "K").
  END.
  ELSE DO:
     ASSIGN f_scur:SCREEN-VALUE = ""
            f_scc:SCREEN-VALUE = ""
            f_scur:SENSITIVE = NO
            f_scc:SENSITIVE = NO.
     apply "Leave" to f_scur.
  END.
  assign at-PRODFUND.CCseq:READ-ONLY  IN BROWSE sur-BRW = NOT (RS-SURRENDER = 1 AND rs-paymod = "K" AND P_ACTION <> "VIEW").
  IF P_ACTION <> "VIEW" THEN DO:
     FOR EACH BT-PRODFUND WHERE bT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                            AND bT-PRODFUND.FundType < "3"
                            and bT-PRODFUND.AvailUnits > 0
                            and bT-PRODFUND.oprselct:
         ASSIGN  bt-PRODFUND.CCseq = 0
                 bt-PRODFUND.CCACC = "".
     END.
     {&OPEN-QUERY-Sur-BRW}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-Surrender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-Surrender MAIN-FRAME
ON VALUE-CHANGED OF RS-Surrender IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  assign B_Save:SENSITIVE = no
         B_print:sensitive = NO.

  IF RS-SURRENDER = 3  THEN DO:
     ASSIGN f_scur:SCREEN-VALUE  = f_scur
            f_scc:SCREEN-VALUE   = string(f_scc)
            f_sacc:SCREEN-VALUE  = f_sacc
            f_scurd:SCREEN-VALUE = f_scurd.
     IF P_ACTION <> "VIEW" THEN 
        ASSIGN f_scur:SENSITIVE = yes
               f_scc:SENSITIVE = (rs-paymod = "K").
  END.
  ELSE DO:
     ASSIGN f_scur:SCREEN-VALUE = ""
            f_scc:SCREEN-VALUE = ""
            f_scur:SENSITIVE = NO
            f_scc:SENSITIVE = NO.
     apply "Leave" to f_scur.

  END.
  assign at-PRODFUND.CCseq:READ-ONLY  IN BROWSE sur-BRW = NOT (RS-SURRENDER = 1 AND rs-paymod = "K" AND P_ACTION <> "VIEW").
  IF P_ACTION <> "VIEW" THEN DO:
     FOR EACH BT-PRODFUND WHERE bT-PRODFUND.FundType < "3"
                            and bT-PRODFUND.AvailUnits > 0
                            and bT-PRODFUND.oprselct:
         ASSIGN  bt-PRODFUND.CCseq = 0
                 bt-PRODFUND.CCACC = "".
     END.
     {&OPEN-QUERY-Sur-BRW}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Sur-BRW
&Scoped-define SELF-NAME Sur-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Sur-BRW MAIN-FRAME
ON ENTRY OF Sur-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Sur-BRW MAIN-FRAME
ON HELP OF Sur-BRW IN FRAME MAIN-FRAME
DO:
  IF NOT at-PRODFUND.CCseq:READ-ONLY  IN BROWSE sur-BRW THEN DO:
     RUN help\PINCards.w(POLCOM.Acc_PIN, False, INPUT-OUTPUT LC_WORK).
     at-PRODFUND.CCseq:SCREEN-VALUE = ENTRY(1,LC_WORK).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Sur-BRW MAIN-FRAME
ON ROW-LEAVE OF Sur-BRW IN FRAME MAIN-FRAME
DO:
 IF (at-PRODFUND.CCseq:SCREEN-VALUE IN BROWSE sur-BRW <> STRING(at-PRODFUND.CCseq,"99")) THEN DO:
     ASSIGN at-PRODFUND.CCseq
            B_Print:SENSITIVE = NO
            B_save:SENSITIVE = NO.
     IF at-PRODFUND.CCseq > 0 THEN DO:
         RUN lib\GetCrdNo.p (POLCOM.Acc_PIN, at-PRODFUND.CCseq, no, OUTPUT at-PRODFUND.CCACC).
         IF RETURN-VALUE <> "" THEN DO:
            MESSAGE "Invalid Account No!".
            ASSIGN  at-PRODFUND.CCseq:SCREEN-VALUE = "0"
                    at-PRODFUND.CCseq
                    at-PRODFUND.CCACC = "".
         END.
         FIND CRCARDS WHERE CRCARDS.PIN = POLCOM.Acc_PIN 
                        AND CRCARDS.CC_Seq = at-PRODFUND.CCseq NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CRCARDS OR NOT CAN-DO(CRCARDS.Cur_List,at-PRODFUND.cur_code) THEN DO:
             MESSAGE "C/Y not allowed in this Card!".
             ASSIGN  at-PRODFUND.CCseq:SCREEN-VALUE = "0"
                     at-PRODFUND.CCseq
                     at-PRODFUND.CCACC = "".
         END.

         sur-BRW:TOOLTIP = (IF at-PRODFUND.CCACC <> "" THEN "A/C: " + at-PRODFUND.CCACC ELSE "").
     END.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Sur-BRW MAIN-FRAME
ON VALUE-CHANGED OF Sur-BRW IN FRAME MAIN-FRAME
DO:
IF AVAILABLE AT-PRODFUND THEN DO:
  DO WITH FRAME MAIN-FRAME:
     ASSIGN sur-BRW:TOOLTIP = (IF at-PRODFUND.CCACC <> "" THEN "A/C: " + at-PRODFUND.CCACC ELSE "")
            cFundCode  = AT-PRODFUND.FundCode
            T-PRODFUND.FundMand:screen-value = string(AT-PRODFUND.FundMand)
            LL_LocalFund:screen-value = string(AT-PRODFUND.LocalFund)
            T-PRODFUND.SwitchMinUnits:screen-value = string(AT-PRODFUND.SwitchMinUnits)
            T-PRODFUND.SwitchMinValue:screen-value = string(AT-PRODFUND.SwitchMinValue)
            T-PRODFUND.SwitchMinValue:label = "Value / " + AT-PRODFUND.Cur_Short
            T-PRODFUND.MinBalValue:label = "Value / " + AT-PRODFUND.Cur_Short
            T-PRODFUND.MinPct:screen-value         = STRING(AT-PRODFUND.MinPct)
            T-PRODFUND.MinBalUnits:screen-value    = STRING(AT-PRODFUND.MinBalUnits)
            T-PRODFUND.MinBalValue:screen-value    = STRING(AT-PRODFUND.MinBalValue)
            dFUnits:screen-value = string(MAX(0, AT-PRODFUND.BalUnits))
            dFUnitsHeld:screen-value = string(MAX(0, AT-PRODFUND.UnitsHeld))
            dBid:screen-value = STRING(AT-PRODFUND.BidRate)
            dAsk:screen-value = STRING(AT-PRODFUND.AskRate)
            
            dFValue:screen-value = string(MAX(0, AT-PRODFUND.BalValue))
            dFValue:LABEL = "Units Value /" + AT-PRODFUND.Cur_Short
            dFValueHeld:screen-value = string(MAX(AT-PRODFUND.ValueHeld, 0))
            dFValueHeld:LABEL = "Units Held Value /" + AT-PRODFUND.Cur_Short
            dFPOLValue:screen-value = STRING(MAX(0, AT-PRODFUND.PolNowValue))
            dFPOLValue:LABEL = cCYShort
            dFPOLValueHeld:screen-value = STRING(MAX(AT-PRODFUND.POLValueHeld, 0))
            dFPOLValueHeld:LABEL = cCYShort
            dfAvail:screen-value = string(AT-PRODFUND.AvailValue)
            dfAvail:label = "Available /" + AT-PRODFUND.Cur_Short
            dfpolAvail:screen-value = string(MAX(0, AT-PRODFUND.PolNowValue - AT-PRODFUND.POLValueHeld))
            dfpolAvail:label = cCYShort
            .
  END.
END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-AVAIL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-AVAIL MAIN-FRAME
ON VALUE-CHANGED OF TG-AVAIL IN FRAME MAIN-FRAME /* Show Available % */
DO:
   assign tg-avail.
   if tg-value then do:
      OPEN QUERY FUND-BRW
           FOR EACH T-PRODFUND where T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                 AND T-PRODFUND.AvailUnits <> 0 NO-LOCK
                 BY T-PRODFUND.FundCode.
   end.
   else do:
             OPEN QUERY FUND-BRW
                    FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype NO-LOCK
                          BY T-PRODFUND.FundCode.
   end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-value MAIN-FRAME
ON VALUE-CHANGED OF tg-value IN FRAME MAIN-FRAME /* Show Active Funds */
DO:
   assign tg-value.
   if tg-value then do:
      ASSIGN tg-avail:SCREEN-VALUE = "yes"
             tg-avail.
      OPEN QUERY FUND-BRW
           FOR EACH T-PRODFUND where T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                 AND T-PRODFUND.AvailUnits <> 0 NO-LOCK
                 BY T-PRODFUND.FundCode.
   end.
   else do:
             OPEN QUERY FUND-BRW
                    FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype NO-LOCK
                          BY T-PRODFUND.FundCode.
   end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DPND-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */

ON ENDKEY,END-ERROR OF FRAME {&FRAME-NAME} DO:
    ASSIGN LL_LEAVE = FALSE.
    APPLY "CHOOSE" TO B_DONE.
    IF NOT LL_LEAVE THEN RETURN NO-APPLY.
END.

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN SetTables.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   APPLY "ENTRY" TO Opr-BRW.
   APPLY "VALUE-CHANGED" TO CB_Operation.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE accorder MAIN-FRAME 
PROCEDURE accorder :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN insur\funds\AccOrder.w (viPIN, cAccountNo + "/").
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE acctrn MAIN-FRAME 
PROCEDURE acctrn :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = NO.
   RUN insur\funds\ulptrans.w (viPIN, entry(1,cAccountNo,"/"), int(entry(2,cAccountNo,"/")),"").
   ASSIGN FRAME MAIN-FRAME:VISIBLE = YES.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE call-query MAIN-FRAME 
PROCEDURE call-query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
CASE CB_QUERY:
   WHEN "A/C Statement..."      THEN RUN FundStatement.
   WHEN "Orders..."             THEN RUN accorder.
   WHEN "Transactions..."       THEN RUN acctrn.
   WHEN "A/C Balances..."       THEN RUN Fundbalance.
   WHEN "Policy Statement..."   THEN RUN Statement.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
DO WITH FRAME MAIN-FRAME:
   IF SELF:PRIVATE-DATA = "NYD" THEN DO:
      MESSAGE "HELP IS NOT YET DEFINED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Canclreas MAIN-FRAME 
PROCEDURE Canclreas :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_cause = "".
    IF LOOKUP(CB_Operation:SCREEN-VALUE,"Total Surrender") = 0 AND 
          NOT (LOOKUP(CB_Operation:SCREEN-VALUE,{&DEP-SURREND}) <> 0 AND BT-ALPDPND.oprShare = 100) THEN RETURN "".

   IF LC_Codes = "" THEN DO:
      ASSIGN LC_Codes = ""  
             LC_Descr = "".
      FOR EACH CODES WHERE CODES.Tbl_Name = "_CANCEL-REASONS" NO-LOCK:
          ASSIGN LC_Codes = LC_Codes + "," + CODES.Code
                 LC_Descr = LC_Descr + "," + CODES.Eng_Full.
      END.
      IF LC_Codes <> "" THEN
         ASSIGN LC_Codes = SUBSTR(LC_Codes,2)
                LC_Descr = SUBSTR(LC_Descr,2).
      ASSIGN LC_Reasons = LC_Descr + "|" + LC_Codes.
   END.
   RUN util\InpCombo.w ("Cancellation Reason", "Please Complete Data Below", LC_Reasons,
                        "Please, Select Reason of Cancellation.",
                        INPUT-OUTPUT LC_Cause, INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "error".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputePremium MAIN-FRAME 
PROCEDURE ComputePremium :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DEF VAR dSubFees AS DEC NO-UNDO.
   DEF VAR LD_Drg   as dec no-undo.
   DEF VAR LD_1st   as dec no-undo.
   DEF VAR LD_COM   AS DEC NO-UNDO.
   assign B_Save:SENSITIVE = no
          B_valid:sensitive = NO
          B_print:sensitive = NO
          T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = yes.
   IF LD_excpt <> 0 THEN DO:
      IF LL_DeducePolicyCost THEN DO:
         IF LD_excpt - ld_expcost < 0 THEN ASSIGN LD_excpt = ld_expcost.
         assign LD_expFstprm = LD_excpt
                ld_1st    = LD_excpt - ld_expcost.
      END.
      ELSE DO:
         assign LD_expFstprm = LD_excpt + LD_expCost
                ld_1st    = LD_excpt.
      END.
      assign LC_Work = T-STRALP.IrregularPrmFees
             LD_Drg  = T-STRALP.DscIrregularPrmFees.
      RUN insur\ComputeDrgFees.p (ld_1st, LD_Drg, LC_Work, 2, OUTPUT LD_StlFeeExp, OUTPUT LD_COM).
      ASSIGN LD_1stAllocExp = ld_1st - LD_StlFeeExp.
      assign B_valid:SENSITIVE = yes
             T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = (cLoadedProfileList <> "").
   END.
   ELSE ASSIGN LD_expFstprm = 0 LD_StlFeeExp = 0 LD_1stAllocExp = 0.
   DISPLAY LD_excpt LD_expFstprm LD_StlFeeExp LD_1stAllocExp.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTrans MAIN-FRAME 
PROCEDURE CreateTrans :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_RECTYP AS CHAR NO-UNDO.
DEF VAR LI_REFER   AS INT NO-UNDO.
DEF VAR LI_RETRY   AS INT NO-UNDO.
DEF VAR LD_oADJ    AS DEC NO-UNDO.
DEF VAR LD_iADJ    AS DEC NO-UNDO.
DEF VAR LI_DPSEQ   AS INT  INIT 0 NO-UNDO.
DEF VAR LD_DPPCT   AS DEC  INIT 0 NO-UNDO.
DEF VAR ld_bal     AS DEC INIT 0 NO-UNDO.
DEF VAR LC_CC      AS CHAR NO-UNDO.
DEF VAR LC_IA      AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
CREATRANS:
DO TRANSACTION
   ON ERROR  UNDO , RETURN "ERROR"
   ON ENDKEY UNDO , RETURN "ERROR"
   ON STOP   UNDO , RETURN "ERROR"
   ON QUIT   UNDO , RETURN "ERROR":
   LI_RETRY = LI_RETRY + 1.
   IF PC_RECTYP = "1" THEN DO:
      run insur\funds\placeorder.p.
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE RETURN-VALUE.
         UNDO, RETURN "ERROR".
      END.
   END.
   
   IF AVAILABLE ULPTRANS THEN DO:
      FIND B-ULPTRANS WHERE RECID(B-ULPTRANS) = RECID(ULPTRANS) EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE B-ULPTRANS THEN DO:
         UNDO, RETRY.
      END.
   END.
   ELSE DO:
       CREATE B-ULPTRANS.
       ASSIGN B-ULPTRANS.TRN_TYPE   = {&TRANS-TYPE}
              B-ULPTRANS.Trn_Fiscal = GC_FISCAL
              B-ULPTRANS.Trn_refer  = li_trnseq
              /*B-ULPTRANS.Trn_refer  = - ((GI_UserNo * 1000) + INTEGER(GC_Station))*/
              .
       /*
       GET-TRSREF:
       REPEAT:
          FIND LAST R-ULPTRANS WHERE R-ULPTRANS.TRN_TYPE   = B-ULPTRANS.TRN_TYPE
                                 AND R-ULPTRANS.Trn_Fiscal = B-ULPTRANS.Trn_Fiscal
                                 AND R-ULPTRANS.Trn_refer  > 0
                               NO-LOCK NO-ERROR.
          LI_REFER = (IF AVAILABLE R-ULPTRANS  THEN R-ULPTRANS.Trn_refer ELSE 0) + 1.
          ASSIGN B-ULPTRANS.Trn_refer = LI_REFER NO-ERROR.
          IF NOT ERROR-STATUS:ERROR AND LI_REFER > 0 THEN LEAVE GET-TRSREF.
       END.
       */
   END.
   ASSIGN B-ULPTRANS.Trn_date     = TODAY
          B-ULPTRANS.trn_Time     = STRING(TIME,"HH:MM:SS")
          B-ULPTRANS.trn_rectyp   = PC_RECTYP
          B-ULPTRANS.AgencyNo     = INT(GC_AGENCY)
          B-ULPTRANS.Cur_Code     = vcCurCode
          B-ULPTRANS.PIN          = viPIN
          B-ULPTRANS.Product      = ENTRY(1,cAccountNo,"/")
          B-ULPTRANS.Policy_No    = INT(ENTRY(2,cAccountNo,"/"))
          B-ULPTRANS.Pol_SerNo    = viPolSerno
          B-ULPTRANS.trn_status   = "W"
          B-ULPTRANS.User_No      = GI_USERNO.

   CASE CB_Operation:SCREEN-VALUE:
        WHEN {&POL-SWITCH}     THEN assign LD_oADJ = T-STRALP.DscSwitchFees
                                           LD_iADJ = T-STRALP.DscAskFees.
        WHEN "Purchase"        THEN assign LD_oADJ = T-STRALP.DscAskFees
                                           LD_iADJ = 0.
        WHEN "Surrender"       THEN assign LD_oADJ = T-STRALP.DscSurrenderFees
                                           LD_iADJ = 0
                                           B-ULPTRANS.trn_cost   = LD_SurCost.
        WHEN {&DEP-SURREND}    THEN assign LD_oADJ = T-STRALP.DscSurrenderFees
                                           LD_iADJ = 0.
        WHEN "Total Surrender" THEN assign LD_oADJ = T-STRALP.DscSurrenderFees
                                           LD_iADJ = 0
                                           B-ULPTRANS.trn_cost   = LD_SurCost.
        WHEN "Irregular"       THEN assign LD_oADJ = 0
                                           LD_iADJ = 0
                                           B-ULPTRANS.trn_dCost  = LL_DeducePolicyCost
                                           B-ULPTRANS.trn_cost   = LD_expCost
                                           B-ULPTRANS.Trn_Amount = LD_expFstprm - LD_expCost
                                           B-ULPTRANS.Trn_Fees   = LD_StlFeeExp.
   END.
   assign B-ULPTRANS.Fund_out = ""
          LC_CC = ""
          LC_IA = "".
   FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                          AND BT-PRODFUND.oprselct:
       ASSIGN B-ULPTRANS.Fund_out = B-ULPTRANS.Fund_out + "," + BT-PRODFUND.Fundcode + "=" +
                                                                STRING(BT-PRODFUND.OprPct) + ":" +
                                                                STRING(BT-PRODFUND.OprUnit) + ":" +
                                                                STRING(BT-PRODFUND.OprValue).
       ASSIGN ld_bal = ld_bal + BT-PRODFUND.OprpValue.
       IF RS-Surrender = 1 AND BT-PRODFUND.CCseq <> 0 THEN
          LC_CC = LC_CC + ";" + BT-PRODFUND.Fundcode + "=" + STRING(BT-PRODFUND.CCseq,"99").
       IF BT-PRODFUND.FundType = "3" THEN LC_IA = LC_IA + "," + BT-PRODFUND.Fundcode.
   END.
   LC_IA = SUBSTR(LC_IA,2).
   FIND BT-ALPDPND WHERE BT-ALPDPND.oprselct NO-LOCK NO-ERROR.
   IF AVAILABLE BT-ALPDPND THEN ASSIGN LI_DPSEQ = BT-ALPDPND.DP_SEQ
                                       LD_DPPCT = BT-ALPDPND.oprShare .
   ASSIGN B-ULPTRANS.Fund_out     = SUBSTR(B-ULPTRANS.Fund_out,2)
          B-ULPTRANS.Fee_OutDisc  = LD_oADJ
          B-ULPTRANS.Surr_out_Acc = STRING(RS-Surrender) + "," + 
                                    (IF RS-Surrender = 2 THEN vcCurCode ELSE F_SCUR) + "," + 
                                    (IF RS-Surrender = 3 THEN STRING(f_scc,"99") else SUBSTR(LC_CC,2)) + "," + 
                                    STRING(LI_DPSEQ) + "," + STRING(LD_DPPCT) + "," + LC_profil + "," +
                                    rs-paymod + "," + LC_CAUSE + "," +
                                    "" + "," + /*entry 9 for policy status*/
                                    LC_acctype.

   assign B-ULPTRANS.Fund_in = "".
   FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                          AND BT-PRODFUND.oprselct = no:
       IF BT-PRODFUND.FundShare > 0 THEN DO:
          ASSIGN B-ULPTRANS.Fund_in = B-ULPTRANS.Fund_in  + "," + BT-PRODFUND.Fundcode + "=" +
                                                                 STRING(BT-PRODFUND.FundShare).
       END.                
   END.
   ASSIGN B-ULPTRANS.Fund_in    = SUBSTR(B-ULPTRANS.Fund_in,2)
         B-ULPTRANS.Fee_InDisc = LD_iADJ.
   
   IF PC_RECTYP = "1" THEN DO:
      FOR EACH Placeorder
          BREAK BY PLORD_FISCAL
                BY PLORD_STATION
                BY PLORD_ORDNO:
          IF FIRST-OF(PLORD_FISCAL) OR 
             FIRST-OF(PLORD_STATION) OR
             FIRST-OF(PLORD_ORDNO) THEN DO:
             ASSIGN B-ULPTRANS.TRN_HDR = B-ULPTRANS.TRN_HDR + " #O" +  PLORD_FISCAL + "-" + PLORD_STATION + "-" + STRING(PLORD_ORDNO).
          end.
      END.
      ASSIGN B-ULPTRANS.TRN_HDR = SUBSTR(B-ULPTRANS.TRN_HDR,2).
      IF B-ULPTRANS.TRN_HDR <> "" THEN 
         B-ULPTRANS.TRN_SHDR = FILL(",",NUM-ENTRIES(B-ULPTRANS.TRN_HDR," ") - 1).
   
   END.
   IF PC_RECTYP = "2" THEN DO:
      RUN insur\IssueIrregular.p (BUFFER POLCOM,
                                  BUFFER PRODUCT,
                                  BUFFER PRODSTR,
                                  BUFFER SYSENV,
                                  BUFFER B-ULPTRANS).
      IF RETURN-VALUE <> "" THEN 
            UNDO, RETURN "ERROR".
   END.
   /*********************/
   IF LOOKUP(B-ULPTRANS.TRN_TYPE,"9,T,D") > 0 AND LC_IA <> "" THEN DO:
      DO LI_WORK = 1 TO NUM-ENTRIES(LC_IA):
         DO li_i = 1 TO NUM-ENTRIES(B-ULPTRANS.TRN_HDR," "):
             ASSIGN LC_work = ENTRY(li_i,B-ULPTRANS.TRN_HDR," ").
             IF SUBSTR(LC_work,1,2) <> "#O" THEN NEXT.
             FIND ORDDET WHERE ORDDET.Fiscal_Year = substr(ENTRY(1,LC_work,"-"),3)
                           AND ORDDET.Station_No  =        ENTRY(2,LC_work,"-")
                           AND ORDDET.Order_No    = INT(   ENTRY(3,LC_work,"-"))
                           AND ORDDET.FUNDCODE    = ENTRY(LI_WORK,LC_IA) EXCLUSIVE NO-WAIT NO-ERROR.
             IF NOT AVAILABLE ORDDET THEN UNDO CREATRANS, RETURN "ERROR".
             ASSIGN ORDDET.OrdDet_Status = "P"
                    ORDDET.OrdDet_SDate  = TODAY.
         END.
      END.
      DO li_i = 1 TO NUM-ENTRIES(B-ULPTRANS.TRN_HDR," "):
         ASSIGN LC_work = ENTRY(li_i,B-ULPTRANS.TRN_HDR," ").
         IF SUBSTR(LC_work,1,2) <> "#O" THEN NEXT.
         IF NOT CAN-FIND(FIRST ORDDET WHERE ORDDET.Fiscal_Year = substr(ENTRY(1,LC_work,"-"),3)
                                        AND ORDDET.Station_No  =        ENTRY(2,LC_work,"-")
                                        AND ORDDET.Order_No    = INT(   ENTRY(3,LC_work,"-"))
                                        AND ORDDET.ORDDET_STATUS  <> "P" NO-LOCK) THEN DO:
             FIND ORDHDR WHERE ORDHDR.Fiscal_Year    = substr(ENTRY(1,LC_work,"-"),3)
                           and ORDHDR.Station_No     =        ENTRY(2,LC_work,"-")
                           and ORDHDR.Order_No       = INT(   ENTRY(3,LC_work,"-")  ) EXCLUSIVE NO-WAIT NO-ERROR.
             IF NOT AVAILABLE ordhdr THEN UNDO CREATRANS, RETURN "ERROR".
             IF ordhdr.ordhdr_status <> "P" THEN DO:
                ASSIGN ordhdr.ordhdr_status = "P"
                       ORDHDR.OrdHdr_SDATE  = TODAY.
                RUN INSUR\FUNDS\PROCSTRANS.P (ORDHDR.Fiscal_Year,ORDHDR.Station_No,ORDHDR.Order_No).
                IF RETURN-VALUE <> "" THEN DO:
                   UNDO CREATRANS, RETURN "ERROR".
                END.
             END.
         END.
      END.

   END.
   /*   ******************   */
   IF CB_Operation:SCREEN-VALUE = {&DEP-SURREND} THEN DO:
      ASSIGN LD_WORK   = 0
             dBalValue = 0
             LI_WORK   = 0.
      FOR EACH BT-ALPDPND:
          ASSIGN BT-ALPDPND.oprShare = ROUND((IF BT-ALPDPND.oprselct THEN BT-ALPDPND.RemValue ELSE T-ALPDPND.ShareValue) / (dTotalValue - ld_bal) * 100,2)
                dBalValue = dBalValue + BT-ALPDPND.oprShare.
          IF BT-ALPDPND.oprShare > LD_WORK THEN ASSIGN LD_WORK = BT-ALPDPND.oprShare
                                                       LI_WORK = BT-ALPDPND.Dp_Seq.
      END.
      IF dBalValue <> 0 AND dBalValue <> 100 THEN DO:
           FOR EACH BT-ALPDPND WHERE BT-ALPDPND.Dp_Seq = LI_WORK:
               BT-ALPDPND.oprShare = BT-ALPDPND.oprShare + (100 - dBalValue).
               LEAVE.
           END.
      END.
      FOR EACH BT-ALPDPND:
          FIND ALPDPND WHERE ALPDPND.POL_SERNO = BT-ALPDPND.POL_SERNO
                         AND ALPDPND.DP_SEQ    = BT-ALPDPND.DP_SEQ EXCLUSIVE NO-WAIT NO-ERROR.
          IF NOT AVAILABLE ALPDPND THEN UNDO, RETURN "ERROR".
          ELSE ALPDPND.Dp_Activ_pct = BT-ALPDPND.oprShare.
      END.      
   END.
   IF AVAILABLE POLCOM AND (CB_Operation:SCREEN-VALUE = "Total Surrender" OR 
                             (CB_Operation:SCREEN-VALUE = {&DEP-SURREND} AND LD_DPPCT = 100 )
                           ) THEN DO:
      FIND B-POLCOM WHERE RECID(B-POLCOM) = RECID(POLCOM) EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE B-POLCOM THEN DO:
         UNDO, RETRY.
      END.
      entry(9,B-ULPTRANS.Surr_out_Acc) = POLCOM.STATUS_CODE.
      ASSIGN B-POLCOM.STATUS_CODE = "L".
   END.
END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY CB_acckey CB_Operation LD_expCost LD_expFstprm TG-AVAIL tg-value 
          LD_SurCost CB_QUERY cAccountNo F_PolicyName cAccCYDesc dFUnits dBid 
          dFUnitsHeld dAsk dFValue dFPOLValue dFValueHeld dFPOLValueHeld dFAvail 
          dFPOLAvail LD_MinLocalPct 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-PRODFUND THEN 
    DISPLAY T-PRODFUND.MinPct T-PRODFUND.SwitchMinUnits T-PRODFUND.SwitchMinValue 
          T-PRODFUND.MinBalUnits T-PRODFUND.MinBalValue 
      WITH FRAME MAIN-FRAME.
  ENABLE B_VALID B_Help B_Done CB_acckey CB_Operation RS-Surrender CB_Profiles 
         Opr-BRW LL_DeducePolicyCost LD_excpt TG-AVAIL RS-paymod tg-value 
         DPND-BRW FUND-BRW Sur-BRW CB_QUERY B_GO-2 RECT-151 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILLPROF MAIN-FRAME 
PROCEDURE FILLPROF :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_OUT      AS CHAR     NO-UNDO.
DEF INPUT PARAMETER PC_IN       AS CHAR     NO-UNDO.
DEF VAR LC_FDMSG AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
      ASSIGN B_Save:SENSITIVE = NO
             B_valid:sensitive = NO
             B_print:sensitive = NO
             T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = yes.
      FOR EACH T-PRODFUND:
          assign T-PRODFUND.oprselct = no
                 T-PRODFUND.oprAllow = ""
                 T-PRODFUND.OprPct  = 0
                 T-PRODFUND.OprUnit  = 0
                 T-PRODFUND.OprValue  = 0
                 T-PRODFUND.oprfValue = 0
                 T-PRODFUND.oprpValue = 0
                 T-PRODFUND.oprcValue = 0
                 T-PRODFUND.FundShare = 0
                 T-PRODFUND.CCseq = 0
                 T-PRODFUND.CCACC = "".
      end.

      DO LI_WORK = 1 TO NUM-ENTRIES(PC_OUT):
         LC_WORK = ENTRY(LI_WORK,PC_OUT).
         FIND ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype 
                            AND ST-PRODFUND.FUNDCODE = ENTRY(1,LC_WORK,"=") NO-ERROR.
         IF AVAILABLE ST-PRODFUND THEN DO:
            IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Surrender," + {&DEP-SURREND}) > 0 THEN DO:
               IF ST-PRODFUND.Frstdate <> ? and (today - ST-PRODFUND.Frstdate) < ST-PRODFUND.holdingDelay then do:
                  LC_FDMSG = LC_FDMSG + CHR(13) + ST-PRODFUND.FUNDCODE + ": " + ENTRY(2,LC_WORK,"=") + "% (Holding Delay)".
                  next.
               end.
            END.
            IF CB_Operation:SCREEN-VALUE = {&POL-SWITCH} THEN DO:
               IF ST-PRODFUND.LastSwitch <> ? and (today - ST-PRODFUND.LastSwitch) < ST-PRODFUND.NextSwitchDelay then do:
                  LC_FDMSG = LC_FDMSG + CHR(13) + ST-PRODFUND.FUNDCODE + ": " + ENTRY(2,LC_WORK,"=") + "% (Consecutive Switching)".
                  NEXT.
               END.
            END.
            IF ST-PRODFUND.FundType < "3" and ST-PRODFUND.AvailUnits > 0 THEN DO:
                ASSIGN lc_work = ENTRY(2,LC_WORK,"=")
                       ST-PRODFUND.oprselct = yes
                       ST-PRODFUND.OprPct   = dec(LC_WORK)
                       ST-PRODFUND.oprAllow = "".
                IF P_ACTION <> "VIEW" THEN DO:
                   RUN ValidateUnits.
                   IF RETURN-VALUE = "" THEN DO:
                      ASSIGN B_valid:SENSITIVE = yes.
                   END.
                END.
            END.
            ELSE DO:
                LC_FDMSG = LC_FDMSG + CHR(13) + ST-PRODFUND.FUNDCODE + ": " + ENTRY(2,LC_WORK,"=") + "% (Undefined)".
            END.
         END.
      END.
      DO LI_WORK = 1 TO NUM-ENTRIES(PC_in):
         LC_WORK = ENTRY(LI_WORK,PC_in).
         FIND BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                            AND BT-PRODFUND.FUNDCODE = ENTRY(1,LC_WORK,"=") NO-ERROR.
         IF AVAILABLE BT-PRODFUND THEN DO:
            ASSIGN lc_work = ENTRY(2,LC_WORK,"=")
                   BT-PRODFUND.FundShare   = dec(lc_work).
         END.
      END.
      OPEN QUERY OPR-BRW
           FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                  AND ST-PRODFUND.FundType < "3" 
                                  and ST-PRODFUND.AvailUnits > 0 
                                  AND ST-PRODFUND.oprAllow = ""  NO-LOCK
               BY ST-PRODFUND.FundCode.
      OPEN QUERY FUND-BRW
           FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                 AND T-PRODFUND.FundType < "3" 
                                 AND T-PRODFUND.oprSelct = no NO-LOCK
               BY T-PRODFUND.FundCode.
     IF LC_FDMSG <> "" THEN DO:
        MESSAGE "Out of " LC_FDMSG VIEW-AS ALERT-BOX TITLE "List of unselected fund".
     END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE fillShare MAIN-FRAME 
PROCEDURE fillShare :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_fund      AS CHAR     NO-UNDO.
DEF INPUT PARAMETER PC_pct       AS CHAR     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
      FOR EACH T-PRODFUND:
          assign T-PRODFUND.FundShare = 0.
      end.

      DO LI_WORK = 1 TO NUM-ENTRIES(PC_fund):
         LC_WORK = ENTRY(LI_WORK,PC_fund).
         FIND BT-PRODFUND WHERE bT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                            AND BT-PRODFUND.FUNDCODE = LC_WORK NO-ERROR.
         IF AVAILABLE BT-PRODFUND THEN DO:
            ASSIGN lc_work = ENTRY(li_work,pc_pct)
                   BT-PRODFUND.FundShare   = dec(lc_work).
         END.
      END.
      OPEN QUERY FUND-BRW
           FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                 AND T-PRODFUND.FundType < "3" NO-LOCK
               BY T-PRODFUND.FundCode.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FundBalance MAIN-FRAME 
PROCEDURE FundBalance :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cFundCode <> "" THEN DO:
      RUN insur\funds\FundBal.w (viPIN, cAccKey, cFundCode).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FundStatement MAIN-FRAME 
PROCEDURE FundStatement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cFundCode <> "" THEN DO:
      LD_Date = DATE(MONTH(TODAY),1, YEAR(TODAY)).
      MESSAGE vipin cacckey cfundcode.
      RUN insur\funds\FundSOA.w (viPIN, cAccKey, cFundCode, LD_Date).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCurRate MAIN-FRAME 
PROCEDURE GetCurRate :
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
    
    run lib\Getcycvrat.p(lc_cur1,lc_cur2,ld_date, output ld_rate, output li_dec).    
    
return "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getpct MAIN-FRAME 
PROCEDURE getpct :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    def var ld_bal as dec no-undo.
    ld_bal = 0.
    FOR EACH BT-PRODFUND where BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                           AND BT-PRODFUND.FundType < "3"
                           and BT-PRODFUND.AvailUnits > 0
                           and BT-PRODFUND.oprselct  NO-LOCK:
        ASSIGN ld_bal = ld_bal + BT-PRODFUND.OprpValue.
    END.
    assign BT-ALPDPND.oprShare = ROUND(ld_bal / dTotalValue * 100,2)
           BT-ALPDPND.RemValue = MAX(0,T-ALPDPND.ShareValue - ld_bal)
           BT-ALPDPND.oprAlert = (IF BT-ALPDPND.oprShare > BT-ALPDPND.Dp_Activ_pct THEN  {&DEP-EXCEED} ELSE "").
    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadDpnd MAIN-FRAME 
PROCEDURE LoadDpnd :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-ALPDPND:
    DELETE T-ALPDPND.
END.
FOR EACH ALPDPND WHERE ALPDPND.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
    IF ALPDPND.Dp_Activ_pct = 0 THEN NEXT.
    RUN lib\Get-Age.p (ALPDPND.Dp_DoBirth, TODAY, SMAALP.AgeCompMthod,
                OUTPUT LI_Age).
    IF LI_AGE < ALPDPND.Dp_unv_st_Age THEN LI_AGE = 0.
    CREATE T-ALPDPND.
    BUFFER-COPY ALPDPND TO T-ALPDPND ASSIGN T-ALPDPND.Dp_Age = LI_AGE.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFunds MAIN-FRAME 
PROCEDURE LoadFunds :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadProfile MAIN-FRAME 
PROCEDURE LoadProfile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND PRFIPROF WHERE PRFIPROF.Product = entry(1,LC_PRDSTR,"/")
                   AND PRFIPROF.Str_No  = viStrNo 
                   AND PRFIPROF.ProfileNo = iProfileNo
                 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRFIPROF THEN DO:
      MESSAGE "Someone has Recently Removed this Profile!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   ASSIGN cLoadedProfileList = PRFIPROF.FundsList
          cLoadedProfilePct  = PRFIPROF.FundsPct.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadStr MAIN-FRAME 
PROCEDURE LoadStr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    for each T-STRALP:
        delete T-STRALP.
    end.
    CREATE  T-STRALP.
    ASSIGN  T-STRALP.Product = LC_PRDSTR
            T-STRALP.Str_No  = viStrNo
            T-STRALP.LstCur  = vcCurCode.
    RELEASE T-STRALP.
    RUN INSUR\PROD\ALPFILLSTR.P.
    IF RETURN-VALUE <> "" THEN RETURN "Could Not Get Product Strategy".
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadTrans MAIN-FRAME 
PROCEDURE LoadTrans :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE ULPTRANS THEN RETURN "".
   assign LL_DeducePolicyCost = ULPTRANS.trn_dCost
/*           vdCost              = ULPTRANS.trn_cost */
          LD_expCost          = ULPTRANS.trn_cost
          LD_expFstprm        = ULPTRANS.Trn_Amount + ULPTRANS.trn_cost
          LD_excpt            = (IF LL_DeducePolicyCost THEN LD_expFstprm ELSE ULPTRANS.Trn_Amount)
          LD_StlFeeExp        = ULPTRANS.Trn_Fees
          LD_1stAllocExp      = LD_expFstprm - LD_StlFeeExp.
   IF ULPTRANS.Surr_out_Acc <> "" THEN DO:
      ASSIGN RS-Surrender = INT(ENTRY(1,ULPTRANS.Surr_out_Acc))
             RS-Surrender:screen-value = string(RS-Surrender).
      IF RS-Surrender = 3 THEN ASSIGN F_SCUR = ENTRY(2,ULPTRANS.Surr_out_Acc)
                                      F_SACC = ENTRY(3,ULPTRANS.Surr_out_Acc).
      IF F_SCUR <> "" THEN DO:
         RUN Lib\GetCYDes.p (F_SCUR,no , OUTPUT f_scurd).
         ASSIGN f_scurd:private-data = ENTRY(2,f_scurd)
                f_scurd = ENTRY(1,f_scurd).
      end.
      if ENTRY(4,ULPTRANS.Surr_out_Acc) <> "0" THEN DO:
         FIND BT-ALPDPND WHERE BT-ALPDPND.DP_SEQ = INT(ENTRY(4,ULPTRANS.Surr_out_Acc)) NO-ERROR.
         IF AVAILABLE BT-ALPDPND THEN DO:
            BT-ALPDPND.oprselct = YES.
         END.
      END.
      if ENTRY(4,ULPTRANS.Surr_out_Acc) <> "0" THEN DO:
      END.
   END.
   IF ULPTRANS.Fund_out <> "" THEN DO:
      DO LI_WORK = 1 TO NUM-ENTRIES(ULPTRANS.Fund_out):
         LC_WORK = ENTRY(LI_WORK,ULPTRANS.Fund_out).
         FIND ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                            AND ST-PRODFUND.FUNDCODE = ENTRY(1,LC_WORK,"=") NO-ERROR.
         IF AVAILABLE ST-PRODFUND THEN DO:
            /*
            IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Surrender," + {&DEP-SURREND}) > 0 THEN DO:
               IF ST-PRODFUND.Frstdate <> ? and (today - ST-PRODFUND.Frstdate) < ST-PRODFUND.holdingDelay then do:
                  next.
               end.
            END.
            */
            /*
            IF CB_Operation:SCREEN-VALUE = {&POL-SWITCH} THEN DO:
               IF ST-PRODFUND.LastSwitch <> ? and (today - ST-PRODFUND.LastSwitch) < ST-PRODFUND.NextSwitchDelay then do:
                  NEXT.
               END.
            END.
            */     
            ASSIGN lc_work = ENTRY(2,LC_WORK,"=")
                   ST-PRODFUND.oprselct = yes
                   ST-PRODFUND.OprPct   = dec(ENTRY(1,LC_WORK,":"))
                   ST-PRODFUND.OprUnit  = dec(ENTRY(2,LC_WORK,":"))
                   ST-PRODFUND.OprValue = dec(ENTRY(3,LC_WORK,":")).
            IF P_ACTION <> "VIEW" THEN DO:
               RUN ValidateUnits.
               IF RETURN-VALUE = "" THEN DO:
                  if LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Purchase") <> 0 AND P_ACTION <> "VIEW" then
                            T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = no.
               END.
            END.
         END.
      END.
      /*
      if LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH}) <> 0 then DO:
         FOR EACH ST-PRODFUND WHERE ST-PRODFUND.oprselct = no:
             ASSIGN ST-PRODFUND.oprAllow = "1".
         END.
      END.
      */
   END.
   IF ULPTRANS.Fund_in <> "" THEN DO:
      DO LI_WORK = 1 TO NUM-ENTRIES(ULPTRANS.Fund_in):
         LC_WORK = ENTRY(LI_WORK,ULPTRANS.Fund_in).
         FIND BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                            AND BT-PRODFUND.FUNDCODE = ENTRY(1,LC_WORK,"=") NO-ERROR.
         IF AVAILABLE BT-PRODFUND THEN DO:
            ASSIGN lc_work = ENTRY(2,LC_WORK,"=")
                   BT-PRODFUND.FundShare   = dec(lc_work).
         END.
      END.
   
   END.   
   CB_Operation:SENSITIVE = NO.
   IF P_ACTION <> "VIEW" THEN B_valid:SENSITIVE = YES.
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Surrender,Total Surrender," + {&DEP-SURREND}) <> 0 AND P_ACTION = "VIEW" then
      ASSIGN RS-Surrender:SENSITIVE = NO.
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Irregular") <> 0 THEN DO:
      IF P_ACTION <> "VIEW" then
         ASSIGN T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = no.
      ELSE
         ASSIGN LD_excpt:SENSITIVE = NO
                LL_DeducePolicyCost:SENSITIVE = NO .
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LOCALPCT MAIN-FRAME 
PROCEDURE LOCALPCT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR dLocal AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN dTotalValue = 0   dLocal = 0.
    FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype NO-LOCK:
        dTotalValue = dTotalValue + T-PRODFUND.PolNowValue.
        IF T-PRODFUND.LocalFund AND
           T-PRODFUND.BalValue <> 0 THEN
               dLocal = dLocal + T-PRODFUND.PolNowValue.
    END.
    IF dTotalValue <> 0 THEN
       ASSIGN dLocalPct = abs(ROUND(dLocal * 100 / dTotalValue, 2)).
    ELSE ASSIGN dLocalPct = 0.
    DISPLAY dTotalValue dLocalPct WITH FRAME MAIN-FRAME.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE outprint MAIN-FRAME 
PROCEDURE outprint :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Report    AS CHAR    NO-UNDO.
DEF VAR LC_Filter    AS CHAR    NO-UNDO.
DEF VAR LC_DocType   AS CHAR    NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR    NO-UNDO.
DEF VAR LC_Address   AS CHAR    NO-UNDO.
DEF VAR LC_PHONE     AS CHAR    NO-UNDO.
DEF VAR LC_OTHER     AS CHAR    NO-UNDO.
DEF VAR LC_aTYPE     AS CHAR    NO-UNDO.
DEF VAR LC_ADR       AS CHAR    NO-UNDO.
DEF VAR LC_LF        AS CHAR    NO-UNDO.
DEF VAR LC_Agency    AS CHAR    NO-UNDO.
DEF VAR LC_GCond     AS CHAR    NO-UNDO.
DEF VAR LC_ACCOUNT   AS CHAR    NO-UNDO.
DEF VAR LC_BANK      AS CHAR    NO-UNDO.
DEF VAR LC_BANKBR    AS CHAR    NO-UNDO.
DEF VAR LI_BANK      AS INT     NO-UNDO.
DEF VAR LI_BANKBR    AS INT     NO-UNDO.

DO WITH FRAME main-frame:
   LC_LF = CHR(10).
   /*
   RUN value(getprogram('lib\GetGCond.p',no)) (POLCOM.Product, POLCOM.FirstInception, POLCOM.Inception, OUTPUT LC_GCond).
   FIND AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE.
   IF AVAILABLE AGENTS AND AGENTS.OutletCode BEGINS "_" THEN DO:
      LI_BANK   = INT(ENTRY(1,SUBSTR(AGENTS.OutletCode,2),"."))
      LI_BANKBR = INT(ENTRY(2,AGENTS.OutletCode,".")
      FIND PERSONS WHERE PERSONS.PIN = LI_BANK NO-LOCK NO-ERROR.
      FIND BANK OF PERSONS NO-LOCK NO-ERROR. 
      FIND BANKBR  WHERE BANKBR.BANKNO = BANK.BANKNO
                     AND BANKBR.BRANCHNO = LI_BANKBR NO-LOCK NO-ERROR.
   END.
   
   */
   RUN Lib\GetAgency.P (GC_AGENCY,No,OUTPUT LC_Agency).

   FIND FLEETDET WHERE FLEETDET.Rec_Type  = POLCOM.REC_TYPE
                   AND FLEETDET.Product   = POLCOM.PRODUCT
                   AND FLEETDET.Policy_No = POLCOM.POLICY_NO NO-LOCK NO-ERROR.
   IF AVAILABLE FLEETDET THEN DO:
      FIND FLEETPOL WHERE FLEETPOL.POL_SERNO = FLEETDET.Pol_SerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN RETURN "".
      FIND POSPROD  WHERE POSPROD.PRODUCT   = FLEETPOL.PRODUCT
                      AND POSPROD.POLICY_NO = FLEETPOL.POLICY_NO NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POSPROD THEN RETURN "".
      FIND POFSALE OF POSPROD NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POFSALE THEN RETURN "".
      FIND PERFORID WHERE PERFORID.PIN = viPIN
                      AND PERFORID.SourcePIN = POFSALE.PIN NO-LOCK NO-ERROR.
   END.

   FIND PERSONS WHERE PERSONS.PIN = viPIN NO-LOCK NO-ERROR.
   RUN lib\GetAddress.p (POLCOM.PIN, POLCOM.Adr_Seq, OUTPUT LC_Address, OUTPUT LC_PHONE, OUTPUT  LC_OTHER, OUTPUT LC_aTYPE).
   IF RETURN-VALUE <> "" THEN LC_adr = "".
   ELSE LC_adr = LC_Address + LC_LF + LC_PHONE + LC_LF + LC_OTHER.

   FIND CODES WHERE CODES.TBL_NAME = "ULPTRS_TYPE"
                AND CODES.CODE     = {&TRANS-TYPE} NO-LOCK NO-ERROR.
   LC_work = (IF T-STRALP.EducationPlan THEN "EDUCATION" ELSE "RETIREMENT") + "^" + 
             (IF AVAILABLE CODES THEN CODES.ENG_SHORT + "/" ELSE "") + GC_FISCAL + "/" + STRING(LI_TRNSEQ) + "^" +
             cAccountNo + "^" +
             "(" + GC_CODIR + "# " + string(viPIN) + 
             (IF AVAILABLE PERFORID THEN " CIF: " + PERFORID.PersonID ELSE "") + ")" + "^" +
             STRING(PERSONS.DOB_Day,"99") + "/" + STRING(PERSONS.DOB_Month,"99") + "/" + STRING(PERSONS.DOB_Year,"9999") + "^" + 
             LC_Agency + "^" + STRING(TODAY,"99/99/9999").
              
   FOR EACH DOCDET   WHERE DOCDET.DocType  = "Trns-" + GC_STATION:
      DELETE DOCDET.
   END.             
   FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                          AND BT-PRODFUND.oprselct:
       CREATE DOCDET.
       ASSIGN DOCDET.DocType     = "Trns-" + GC_STATION
              DOCDET.Det_Section = "1"
              DOCDET.DET_FLD2    = {INCL\FULLNAME.I}
              DOCDET.DET_FLD7    = LC_WORK
              DOCDET.DET_FLD8    = LC_ADR
              DOCDET.DET_FLD1    = "(" + BT-PRODFUND.FundCode + ")" + STRING(T-PRODFUND.LocalFund,"*/") + " " +
                                   BT-PRODFUND.FundDesc + "^" + BT-PRODFUND.Cur_Desc + "^" +
                                   (IF BT-PRODFUND.OprPct > 0 THEN STRING(BT-PRODFUND.OprPct,">>9.99%") ELSE 
                                       (IF BT-PRODFUND.OprUnit > 0 THEN "Nbr of Units" ELSE "Amount")) + "^" +
                                   (IF BT-PRODFUND.OprUnit > 0 THEN STRING(BT-PRODFUND.OprUnit) + " Units" 
                                                               ELSE STRING(BT-PRODFUND.OprValue) + " " + BT-PRODFUND.Cur_Short)
              .                               
   END.
   FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                          AND BT-PRODFUND.oprselct = NO AND BT-PRODFUND.FundShare > 0:
       CREATE DOCDET.
       ASSIGN DOCDET.DocType     = "Trns-" + GC_STATION
              DOCDET.Det_Section = "2"
              DOCDET.DET_FLD2    = {INCL\FULLNAME.I}
              DOCDET.DET_FLD7    = LC_WORK
              DOCDET.DET_FLD8    = LC_ADR
              DOCDET.DET_FLD1    = "(" + BT-PRODFUND.FundCode + ")" + STRING(T-PRODFUND.LocalFund,"*/") + " " +
                                   BT-PRODFUND.FundDesc + "^" + BT-PRODFUND.Cur_Desc + "^" +
                                   STRING(BT-PRODFUND.FundShare,">>9.99%")

              .                               
   END.



   ASSIGN LC_DocType = "Trns-" + GC_STATION
          LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
          LC_Report  = REPLACE(CB_Operation:SCREEN-VALUE," ","")
          lc_work    = "insur\reports\Transaction.prl"
          LC_Program = LC_WORK   /*GetProgram(LC_Work, GL_Develop)*/ .


     /* Call Report Engine Here */
        RUN util\R-Print.w (LC_Program,    /* Library Name */
                            LC_Report,     /* Report Name */
                            "Switching...",
                            "O",           /* Override Filter */
                            LC_Filter,     /* Filter */
                            "",            /* Parameters */
                            0).            /* #Copies */
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PlaceOpr MAIN-FRAME 
PROCEDURE PlaceOpr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_LstFd    as char no-undo.
DEF VAR LC_LstFdp   as char no-undo.
DEF VAR LD_ADJ      AS DEC  NO-UNDO.
DEF VAR LC_FS       AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
FOR EACH Placeorder:
    DELETE Placeorder.
END.
CASE CB_Operation:SCREEN-VALUE:
     WHEN {&POL-SWITCH}     THEN LD_ADJ = T-STRALP.DscSwitchFees.
     WHEN "Purchase"        THEN LD_ADJ = T-STRALP.DscAskFees.
     WHEN "Surrender"       THEN LD_ADJ = T-STRALP.DscBidFees.
     WHEN {&DEP-SURREND}    THEN LD_ADJ = T-STRALP.DscBidFees.
     WHEN "Total Surrender" THEN LD_ADJ = T-STRALP.DscBidFees.
END.

FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                       AND BT-PRODFUND.oprselct = no:
    IF BT-PRODFUND.FundShare > 0 THEN DO:
       ASSIGN LC_LstFd   = LC_LstFd  + "|" + BT-PRODFUND.Fundcode
              LC_LstFdp  = LC_LstFdp + "|" + STRING(BT-PRODFUND.FundShare,"999.99").
    END.                
END.
ASSIGN LC_LstFd    = SUBSTR(LC_LstFd,2)
       LC_LstFdp   = SUBSTR(LC_LstFdp,2).
IF LOOKUP(CB_Operation:SCREEN-VALUE,"Purchase") = 0 THEN DO:
    LC_FS = "".           
    FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                           AND BT-PRODFUND.oprselct:
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TODAY
               Placeorder.PLORD_ACCKEY       = BT-PRODFUND.ACC_KEY
               Placeorder.PLORD_ACCCUR       = vcCurCode
               Placeorder.PLORD_PIN          = viPIN
               Placeorder.PLORD_PRODUCT      = entry(1,LC_PRDSTR,"/")     /*vcProduct*/
               Placeorder.PLORD_PRODSTR      = viStrNo
               Placeorder.PLORD_TRNSTYP      = entry(LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Purchase,Surrender,Total Surrender," + {&DEP-SURREND}),"8,P,9,9,9")
               Placeorder.PLORD_DETTRNSACT   = "S"
               Placeorder.PLORD_LIBELE       = "" 
               Placeorder.PLORD_OPDATE       = TODAY
               Placeorder.PLORD_OPDATEFIX    = "N"
               Placeorder.PLORD_AMOUNT       = (IF BT-PRODFUND.OprUnit = 0 THEN BT-PRODFUND.OprValue ELSE 0)
               Placeorder.PLORD_AMTCUR       = BT-PRODFUND.Cur_Code
               Placeorder.PLORD_UNITS        = BT-PRODFUND.OprUnit
               Placeorder.PLORD_FEESADJ      = LD_ADJ
               Placeorder.PLORD_FUNDS        = BT-PRODFUND.FundCode
               Placeorder.PLORD_FUNDPCT      = "100|"
               PLACEORDER.PLORD_FISCAL       = LC_FS.
        IF LOOKUP(CB_Operation:SCREEN-VALUE,"Surrender,Total Surrender," + {&DEP-SURREND}) > 0 THEN LC_FS = "SAME".       
        IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH}) > 0 THEN DO:
            Create Placeorder.
            Assign Placeorder.PLORD_DATE         = TODAY
                   Placeorder.PLORD_ACCKEY       = BT-PRODFUND.ACC_KEY
                   Placeorder.PLORD_ACCCUR       = vcCurCode
                   Placeorder.PLORD_PIN          = viPIN
                   Placeorder.PLORD_PRODUCT      = entry(1,LC_PRDSTR,"/")    /*vcProduct*/
                   Placeorder.PLORD_PRODSTR      = viStrNo
                   Placeorder.PLORD_TRNSTYP      = "8"
                   Placeorder.PLORD_DETTRNSACT   = "P"
                   Placeorder.PLORD_LIBELE       = "" 
                   Placeorder.PLORD_OPDATE       = TODAY
                   Placeorder.PLORD_OPDATEFIX    = "N"
                   Placeorder.PLORD_AMOUNT       = 0
                   Placeorder.PLORD_AMTCUR       = vcCurCode
                   Placeorder.PLORD_UNITS        = 0
                   Placeorder.PLORD_FEESADJ      = T-STRALP.DscAskFees
                   Placeorder.PLORD_FUNDS        = LC_LstFd
                   Placeorder.PLORD_FUNDPCT      = LC_LstFdp
                   PLACEORDER.PLORD_FISCAL       = "SAME".
        END.
    END.
END.
IF LOOKUP(CB_Operation:SCREEN-VALUE,"Purchase") > 0 THEN DO:
   LC_FS = "".           
   FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                          AND BT-PRODFUND.oprselct:
       /*LC_FS = "SAME".*/
       Create Placeorder.
       Assign   Placeorder.PLORD_DATE         = TODAY
                Placeorder.PLORD_ACCKEY       = BT-PRODFUND.ACC_KEY
                Placeorder.PLORD_ACCCUR       = BT-PRODFUND.Cur_Code
                Placeorder.PLORD_PIN          = viPIN
                Placeorder.PLORD_PRODUCT      = entry(1,LC_PRDSTR,"/")
                Placeorder.PLORD_PRODSTR      = viStrNo
                Placeorder.PLORD_TRNSTYP      = "P"
                Placeorder.PLORD_DETTRNSACT   = "P"
                Placeorder.PLORD_LIBELE       = "Purchase from " + BT-PRODFUND.fundcode
                Placeorder.PLORD_OPDATE       = TODAY
                Placeorder.PLORD_OPDATEFIX    = "N"
                Placeorder.PLORD_AMOUNT       = BT-PRODFUND.OprUnit
                Placeorder.PLORD_AMTCUR       = BT-PRODFUND.Cur_Code
                Placeorder.PLORD_UNITS        = 0
                Placeorder.PLORD_FEESADJ      = LD_ADJ
                Placeorder.PLORD_FUNDS        = LC_LstFd 
                Placeorder.PLORD_FUNDPCT      = LC_LstFdp
                PLACEORDER.PLORD_FISCAL       = LC_FS
                .
          END.
END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveOrder MAIN-FRAME 
PROCEDURE SaveOrder :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF VAR dTotal  AS DEC  NO-UNDO.
DEF VAR dLocal  AS DEC  NO-UNDO.
DEF VAR dAmt    AS DEC  NO-UNDO.
DEF VAR LD_BID  AS DEC  NO-UNDO.
DEF VAR LD_ASK  AS DEC  NO-UNDO.
DEF VAR LD_Plty AS DEC  NO-UNDO.
DEF VAR LD_Fees AS DEC  NO-UNDO.
DEF VAR LD_Drg  AS DEC  NO-UNDO.
DEF VAR LD_COM  AS DEC  NO-UNDO.
def var lc_amt  as CHAR NO-UNDO.
def var lc_ASK  as CHAR NO-UNDO.
def var lc_swfe as CHAR NO-UNDO.
def var lc_akfe as CHAR NO-UNDO.
def var lc_bdfe as CHAR NO-UNDO.
DEF VAR LC_data AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE POLCOM AND index("IL",POLCOM.STATUS_CODE) = 0 THEN DO:
      Message "Policy not In Force".
      RETURN "ERROR".
   END.
   
   IF LOOKUP(CB_Operation:SCREEN-VALUE,{&DEP-SURREND}) <> 0 THEN DO:
      FIND BT-ALPDPND WHERE BT-ALPDPND.oprselct NO-WAIT NO-ERROR.
      IF NOT AVAILABLE BT-ALPDPND THEN DO:
         Message "At least on dependent must be selected".
         RETURN "ERROR".
      END.
      IF BT-ALPDPND.oprShare > BT-ALPDPND.Dp_Activ_pct THEN DO:
         Message "Dependent Allowed Share is Exceeded".
         RETURN "ERROR".
      END.
   END.   
   
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Irregular") <> 0 THEN DO:
      IF LD_excpt = 0 then do:
         Message "Undefined Irregular Premium".
         RETURN "ERROR".
      END.
      ELSE DO:
         IF T-STRALP.MinBooster > 0 AND
             LD_excpt < T-STRALP.MinBooster THEN DO:
            Message "Irregular Premium Cannot be < " + TRIM(STRING(T-STRALP.MinBooster)).
            RETURN "ERROR".
         END.
      END.
   END.
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Surrender," + {&TOT-SURREND} + "," + {&DEP-SURREND}) <> 0 AND 
      RS-Surrender = 2 AND RS-paymod = "K" AND POLCOM.CC_SEQ = 0 THEN DO:
      Message "Account mode of payment not Allowed.".
      RETURN "ERROR".
   END.
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Surrender," + {&TOT-SURREND} + "," + {&DEP-SURREND}) <> 0 AND 
      RS-Surrender = 1 AND RS-paymod = "K" THEN DO:
       FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                              AND BT-PRODFUND.oprselct NO-LOCK:
            IF BT-PRODFUND.CCseq = 0 THEN DO:
               Message "Account Not Defined for Fund: " + bt-prodfund.fundcode.
               RETURN "ERROR".
            END.
        END.
   END.
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Surrender," + {&TOT-SURREND} + "," + {&DEP-SURREND}) <> 0 AND 
      RS-Surrender = 3 THEN DO:
      IF f_scur = "" THEN DO:
          Message "Currency Not Defined".
          RETURN "ERROR".
      END.
      IF RS-paymod = "K" AND f_scc = 0 THEN DO:
         Message "Account Not Defined".
         RETURN "ERROR".
      END.
   END.
   
   FOR EACH BT-PRODFUND WHERE BT-PRODFUND.Product = entry(1,LC_PRDSTR,"/")
                          AND BT-PRODFUND.Str_No  = viStrNo
                          AND BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype,
       EACH FUNDS       WHERE FUNDS.FUNDCODE = BT-PRODFUND.FUNDCODE NO-LOCK:
       ASSIGN BT-PRODFUND.NewValue = 0
              BT-PRODFUND.NewShare = 0.
                     
       IF BT-PRODFUND.oprSelct = no THEN DO:
          IF BT-PRODFUND.BalUnits < 0 AND
             BT-PRODFUND.FundShare > 0 THEN DO:
             MESSAGE "Invalid Share on F/I:" BT-PRODFUND.FundCode SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
          dTotal = dTotal + BT-PRODFUND.FundShare.
          BT-PRODFUND.NewValue = BT-PRODFUND.PolNowValue.
/*          IF LOOKUP(CB_Operation:SCREEN-VALUE,"Irregular") <> 0 THEN DO:
 *              IF BT-PRODFUND.FundShare > 0 THEN DO:
 *                 IF BT-PRODFUND.LocalFund THEN
 *                    dLocal = dLocal + BT-PRODFUND.FundShare.
 *                 IF BT-PRODFUND.MinPct > 0 AND 
 *                    BT-PRODFUND.FundShare < BT-PRODFUND.MinPct THEN DO:
 *                    MESSAGE "Financial Instrument: " + BT-PRODFUND.FundCode + " Requires a Minimum Share of " + TRIM(STRING(BT-PRODFUND.MinPct,">>9.99%")).
 *                    RETURN "ERROR".
 *                 END.
 *                 IF BT-PRODFUND.MaxPct > 0 AND
 *                    BT-PRODFUND.FundShare > BT-PRODFUND.MaxPct THEN DO:
 *                    Message "Financial Instrument: " + BT-PRODFUND.FundCode + " Requires a Maximum Share of " + TRIM(STRING(BT-PRODFUND.MaxPct,">>9.99%")).
 *                    RETURN "ERROR".
 *                 END.
 *              END.
 *              ELSE DO:
 *                 IF BT-PRODFUND.FundMand THEN DO:
 *                    Message "Financial Instrument: " + BT-PRODFUND.FundCode + " is MANDATORY!".
 *                    RETURN "ERROR".
 *                 END.
 *              END.
 *           END.*/
       END.
       ELSE DO:
          IF BT-PRODFUND.OprUnit <= 0 AND BT-PRODFUND.OprValue <= 0 THEN DO:
             MESSAGE "Invalid Operation Unit on F/I:" BT-PRODFUND.FundCode SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
          IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Surrender," + {&DEP-SURREND}) <> 0 THEN DO:
             LD_WORK = BT-PRODFUND.OprpValue.
             BT-PRODFUND.NewValue = BT-PRODFUND.PolNowValue - LD_WORK.
             dAmt = dAmt + LD_WORK.
             ASSIGN lc_amt  = lc_amt  + "," + STRING(LD_WORK)
                    lc_ASK  = lc_ASK  + "," + (IF BT-PRODFUND.SwitchApplyAskFee THEN "Y" ELSE "N")
                    lc_swfe = lc_swfe + "," + BT-PRODFUND.SwitchFees
                    lc_akfe = lc_akfe + "," + BT-PRODFUND.ASKFees
                    lc_bdfe = lc_bdfe + "," + BT-PRODFUND.bidFees
                    .
          END.
       END.
   END.

   IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH} + ",Purchase,Irregular") <> 0 and dTotal <> 100 THEN DO:
      MESSAGE "Total  Share <> 100 %" SKIP(1)
              "Selected =" dTotal              
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   
   IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH}) <> 0 and dAmt < T-STRALP.MinSwitchbalance THEN DO:
      MESSAGE "Total Switching is" trim(string(dAmt,">>>,>>>,>>>,>>9.99<")) cCYShort skip(1)
              "Minimum Switching Allowed is" trim(string(T-STRALP.MinSwitchbalance,">>>,>>>,>>>,>>9.99<")) cCYShort SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Irregular") <> 0 THEN ASSIGN lc_amt = STRING(LD_1stAllocExp)
                                                                     lc_ASK = "N"
                                                                     LC_swfe = ""
                                                                     LC_akfe = ""
                                                                     lc_bdfe = "".
   ELSE ASSIGN LC_AMT = SUBSTR(LC_AMT,2)
               lc_ASK = SUBSTR(lc_ASK,2)
               LC_swfe = SUBSTR(LC_swfe,2)
               LC_akfe = SUBSTR(LC_akfe,2)
               lc_bdfe = SUBSTR(lc_bdfe,2).
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Total Surrender") = 0 AND 
      NOT (LOOKUP(CB_Operation:SCREEN-VALUE,{&DEP-SURREND}) <> 0 AND BT-ALPDPND.oprShare = 100) THEN DO:
      DO LI_WORK = 1 TO NUM-ENTRIES(LC_AMT):
         assign dAmt = DEC(ENTRY(LI_WORK,LC_AMT))
                LD_Fees = 0
                LC_Work = ""
                LD_Drg  = 0
                LD_Plty = 0.
         CASE CB_Operation:SCREEN-VALUE:
            WHEN {&POL-SWITCH} THEN DO:
                 assign LC_Work = ENTRY(LI_WORK,lc_swfe)
                        LD_Drg  = T-STRALP.DscSwitchFees.
            END.
            WHEN "Surrender" OR WHEN {&DEP-SURREND} THEN DO:
                 assign LC_Work = ENTRY(LI_WORK,lc_bdfe)
                        LD_Drg  = T-STRALP.DscBidFees.
            END.
         END.
         RUN insur\ComputeDrgFees.p (dAmt, LD_Drg, LC_Work, 2, OUTPUT LD_Fees, OUTPUT LD_COM).
         IF LOOKUP(CB_Operation:SCREEN-VALUE,"Surrender," + {&DEP-SURREND}) > 0 THEN DO:
            ASSIGN dAmt = dAmt - LD_Fees
                   ld_fees = 0.
            assign LC_Work = T-STRALP.SurrenderFees
                   LD_Drg  = T-STRALP.DscSurrenderFees.
            RUN insur\ComputeDrgFees.p (dAmt, LD_Drg, LC_Work, 2, OUTPUT LD_Fees, OUTPUT LD_COM).
         END.
         IF LOOKUP(CB_Operation:SCREEN-VALUE,"Surrender") > 0 THEN DO:
            RUN insur\ComputeRate.p (smaalp.pol_year,dAmt, T-STRALP.SurrenderPenality, 2, OUTPUT LD_Plty).
         END.
         assign ENTRY(LI_WORK,LC_AMT) = STRING(dAmt - LD_Fees - LD_Plty).
      END.
   END.
   IF LOOKUP(CB_Operation:SCREEN-VALUE,"Total Surrender") = 0 AND 
      NOT (LOOKUP(CB_Operation:SCREEN-VALUE,{&DEP-SURREND}) <> 0 AND BT-ALPDPND.oprShare = 100)  THEN DO:

      DO LI_WORK = 1 TO NUM-ENTRIES(LC_AMT):
         assign dAmt = DEC(ENTRY(LI_WORK,LC_AMT)).
         IF LOOKUP(CB_Operation:SCREEN-VALUE,{&POL-SWITCH}) > 0 AND ENTRY(LI_WORK,lc_ASK) = "Y" THEN DO:
            assign LC_Work = ENTRY(LI_WORK,lc_akfe)
                   LD_Drg  = T-STRALP.DscASKFees.
            RUN insur\ComputeDrgFees.p (dAmt, LD_Drg, LC_Work, 2, OUTPUT LD_Fees, OUTPUT LD_COM).
            dAmt = dAmt - LD_Fees.
         END.
         FOR EACH BT-PRODFUND WHERE BT-PRODFUND.Product = entry(1,LC_PRDSTR,"/")
                               AND BT-PRODFUND.Str_No  = viStrNo
                               AND T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype,
             EACH FUNDS       WHERE FUNDS.FUNDCODE = BT-PRODFUND.FUNDCODE NO-LOCK:
            IF BT-PRODFUND.oprSelct = no THEN DO:
               LD_WORK = 0.
               if BT-PRODFUND.FundShare > 0 THEN DO:
                  LD_WORK =  ROUND(dAmt * BT-PRODFUND.FundShare / 100, BT-PRODFUND.Nbr_Dec).
               END.
               BT-PRODFUND.NewValue = BT-PRODFUND.NewValue + ld_work.                
            END.
         END.
      END.  
      ASSIGN dTotal = 0
             dLocal = 0.
      FOR EACH BT-PRODFUND WHERE BT-PRODFUND.Product = entry(1,LC_PRDSTR,"/")
                             AND BT-PRODFUND.Str_No  = viStrNo
                             AND BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype,
            EACH FUNDS       WHERE FUNDS.FUNDCODE = BT-PRODFUND.FUNDCODE NO-LOCK:
            dTotal = dTotal + BT-PRODFUND.NewValue.
            IF BT-PRODFUND.LocalFund THEN 
               dLocal = dLocal + BT-PRODFUND.NewValue.
      END.
      FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                             AND BT-PRODFUND.NewValue > 0:
          ASSIGN BT-PRODFUND.NewShare = Round(BT-PRODFUND.NewValue * 100 / dTotal, 2).
      END.
      LD_WORK = ROUND(dLocal * 100 / dTotal, 2).
      IF LD_WORK < LD_MinLocalPct THEN DO:
         IF LD_WORK < dLocalPct THEN DO:
            IF dLocalPct > LD_MinLocalPct THEN
               MESSAGE "% of Local Investment will be : " + TRIM(STRING(LD_WORK)) skip(1)
                               "% is < Required: " + TRIM(STRING(LD_MinLocalPct)) + "%"
                       VIEW-AS ALERT-BOX ERROR.
            ELSE 
                MESSAGE "% of Local Investment will be : " + TRIM(STRING(LD_WORK)) skip(1)
                                "% is < Required: " + TRIM(STRING(LD_MinLocalPct)) + "%" skip(1)
                                "worse than " + TRIM(STRING(LD_MinLocalPct)) + "%"
                        VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         ELSE DO:
             MESSAGE "% of Local Investment will be : " + TRIM(STRING(LD_WORK)) skip(1)
                             "% is < Required: " + TRIM(STRING(LD_MinLocalPct)) + "%"  SKIP
                      "But it's a better situation than " + TRIM(STRING(dLocalPct)) + "%"
                     VIEW-AS ALERT-BOX WARNING.
         END.
      END.
   end.
   LC_data = "".
   /*********************/
   ASSIGN LC_data = CB_Operation:SCREEN-VALUE.
   FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                          AND BT-PRODFUND.oprselct:
       ASSIGN LC_data = LC_data + "," + BT-PRODFUND.Fundcode + "=" +
                                                                STRING(BT-PRODFUND.OprPct) + ":" +
                                                                STRING(BT-PRODFUND.OprUnit) + ":" +
                                                                STRING(BT-PRODFUND.OprValue).
   END.
   FIND BT-ALPDPND WHERE BT-ALPDPND.oprselct NO-LOCK NO-ERROR.
   IF AVAILABLE BT-ALPDPND THEN ASSIGN LC_data = LC_data + "," + STRING(BT-ALPDPND.DP_SEQ) + "," + string(BT-ALPDPND.oprShare).
                           ELSE ASSIGN LC_data = LC_data + "," + STRING(0) + "," + string(0).
   LC_data = LC_data + "," + STRING(RS-Surrender) + "," + F_sCUR + "," + 
                                    STRING(f_scc,"99") + "," + LC_profil + "," + rs-paymod.
   FOR EACH BT-PRODFUND WHERE BT-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                          AND BT-PRODFUND.oprselct = no:
       IF BT-PRODFUND.FundShare > 0 THEN DO:
          ASSIGN LC_data = LC_data + "," + BT-PRODFUND.Fundcode + "=" + STRING(BT-PRODFUND.FundShare).
       END.                
   END.
   /*********************/

   IF LC_data <> LC_trndata THEN li_trnseq = 0.
   LC_trndata = LC_data.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetError MAIN-FRAME 
PROCEDURE SetError :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF INPUT PARAMETER cMsg AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   MESSAGE cMsg SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   LL_Error = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
def var LC_CANCEL as char no-undo.

DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   IF AVAILABLE POLCOM THEN DO:
      ASSIGN viPolSerno   = POLCOM.POL_SERNO
             viPIN        = POLCOM.PIN
             vcProduct    = POLCOM.Product
             viStrNo      = POLCOM.Str_No
             vcCurCode    = POLCOM.Cur_Code
             vdCost       = POLCOM.Fixed_stamps
             F_PolicyName = polcom.PolicyName + " (" + string(viPIN) + ")"
             cAccountNo = TRIM(vcProduct) + "/" + TRIM(STRING(POLCOM.Policy_No)).
      
      FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SMAALP THEN DO:
         MESSAGE "Could Not Find SMA File"
                 VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      ASSIGN cFundsList = ENTRY(3,SMAALP.PRMFND, "|")
             cFundsPct  = ENTRY(4,SMAALP.PRMFND, "|").
      RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, OUTPUT LC_PRD_NO).
      LC_PRDSTR = LC_PRDSTR + "/" + TRIM(STRING(POLCOM.POL_SERNO)) + (IF SMAALP.PolDeroga <> "" THEN "/" + SMAALP.PolDeroga ELSE "").
      viStrNo = LC_PRD_NO.
   END.
   ELSE DO:
        /******TO REMOVE LATER**************/
        IF AVAILABLE ULPTRANS THEN DO:
            assign viPolSerno = ULPTRANS.POL_SERNO
                   viPIN      = ULPTRANS.PIN
                   cAccountNo = TRIM(ULPTRANS.Product) + "/" + TRIM(STRING(ULPTRANS.Policy_No))
                   vcProduct  = ULPTRANS.Product
                   viStrNo    = 1
                   vcCurCode  = ULPTRANS.Cur_Code
                   vdCost     = ULPTRANS.trn_cost
                   .        
                               
            FIND PERSONS WHERE PERSONS.PIN = viPIN NO-LOCK NO-ERROR.
            assign F_PolicyName = {INCL\FULLNAME.I} + " (" + string(viPIN) + ")"
                   cFundsList = ""
                   cFundsPct  = ""
                   LC_PRDSTR = vcProduct.
        END.
        ELSE DO:
            LC_WORK = "".
            FOR EACH FUNDBAL WHERE FUNDBAL.Fiscal_Year = GC_Fiscal
                               AND FUNDBAL.PIN <> 0 
                               AND LOOKUP(ENTRY(1,FUNDBAL.ACC_KEY,"/") ,"VUP,VUE") > 0 NO-LOCK
                BREAK BY FUNDBAL.PIN
                      BY FUNDBAL.ACC_KEY:
                IF FIRST-OF(FUNDBAL.PIN) OR
                   FIRST-OF(FUNDBAL.ACC_KEY) THEN ASSIGN LC_WORK = LC_WORK + "," + STRING(FUNDBAL.PIN) + " - " + FUNDBAL.ACC_KEY.
            END.
            lc_work = substr(lc_work,2).
            RUN UTIL\INPSEL.W ("Contract's","Select a Contract",LC_work,
                                "", INPUT-OUTPUT LC_cancel).
            IF RETURN-VALUE = "ERROR"  OR LC_CANCEL = "" THEN RETURN "ERROR".
            assign viPolSerno = 0
                   viPIN      = int(trim(entry(1,lc_cancel,"-")))
                   cAccountNo =     trim(entry(2,lc_cancel,"-"))
                   vcProduct = ENTRY(1,cAccountNo,"/")
                   viStrNo   = 1
                   vcCurCode = "02".
            FIND POLCOM WHERE POLCOM.REC_TYPE = "1"
                          AND POLCOM.PRODUCT = vcProduct
                          AND POLCOM.POLICY_NO = INT(ENTRY(2,cAccountNo,"/")) NO-LOCK NO-ERROR.
            IF AVAILABLE POLCOM THEN DO:
                ASSIGN viPolSerno   = POLCOM.POL_SERNO
                       viPIN        = POLCOM.PIN
                       vcProduct    = POLCOM.Product
                       viStrNo      = POLCOM.Str_No
                       vcCurCode    = POLCOM.Cur_Code
                       vdCost       = POLCOM.Fixed_stamps
                       F_PolicyName = polcom.PolicyName + " (" + string(viPIN) + ")".
                FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
                IF NOT AVAILABLE SMAALP THEN DO:
                   MESSAGE "Could Not Find SMA File"
                           VIEW-AS ALERT-BOX ERROR.
                   RETURN "ERROR".
                END.
                ASSIGN cFundsList = ENTRY(3,SMAALP.PRMFND, "|")
                       cFundsPct  = ENTRY(4,SMAALP.PRMFND, "|").
                RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, OUTPUT LC_PRD_NO).
                LC_PRDSTR = LC_PRDSTR + "/" + TRIM(STRING(POLCOM.POL_SERNO)).
            END.
            ELSE DO:
                FIND FIRST ORDHDR WHERE ORDHDR.PIN      = viPIN
                                    AND ORDHDR.Acc_Key  = cAccountNo NO-LOCK NO-ERROR.
                IF AVAILABLE ORDHDR then vcCurCode = ORDHDR.Acc_CurCode.
                vdCost = (if vcCurCode = "01" then 2000 else (if vcCurCode = "02" then 0.66 else 1)).
                FIND PERSONS WHERE PERSONS.PIN = viPIN NO-LOCK NO-ERROR.
                assign F_PolicyName = {INCL\FULLNAME.I} + " (" + string(viPIN) + ")"
                       cFundsList = ""
                       cFundsPct  = ""
                       LC_PRDSTR = vcProduct.
            END.
        END.
   END.
   /********************/
   run loadStr.
   vdCost = max(vdCost,t-stralp.PolicyAmndCost).
   IF gc_codir = "SNA" THEN ll_OneCur = TRUE.
   FIND PRODUCT WHERE PRODUCT.PRODUCT = vcProduct NO-LOCK NO-ERROR.
   FIND PRODSTR WHERE PRODSTR.PRODUCT = ENTRY(1,LC_PRDSTR,"/")
                  AND PRODSTR.STR_NO  = viStrNo NO-LOCK NO-ERROR.
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_CCCur = SYSENV.Budget_Cur.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_CCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_CCDesc  = CURRENCY.Cur_Desc
          LC_CCShort = CURRENCY.Cur_Short
          LI_CCDec   = CURRENCY.Nbr_Dec.
   
   ASSIGN LC_WORK = ""
          LC_accLIST = "".
   FOR EACH codes WHERE tbl_name = "order_acckey" NO-LOCK BY codes.repl_with:
       ASSIGN LC_WORK = LC_WORK + "," + codes.frn_full
              LC_accLIST = LC_accLIST + "," + codes.eng_full
              LC_acclstt = LC_acclstt + "," + codes.eng_short.
   END.
   ASSIGN LC_work = SUBSTR(LC_work,2)
          LC_acclist = SUBSTR(LC_acclist,2).
   ASSIGN cb_acckey:PRIVATE-DATA =  LC_WORK + "|" + LC_accLIST
           LC_acctype = ENTRY(1,LC_accList)
           {INCL\INICOMBO.I CB_acckey}
           {INCL\SETCOMBO.I lc_acctype CB_acckey}
           cb_acckey:SCREEN-VALUE = cb_acckey.
          
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetOperation MAIN-FRAME 
PROCEDURE SetOperation :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-PRODFUND:
       assign T-PRODFUND.oprselct = no
              T-PRODFUND.oprAllow = ""
              T-PRODFUND.OprPct  = 0
              T-PRODFUND.OprUnit  = 0
              T-PRODFUND.OprValue  = 0
              T-PRODFUND.oprfValue = 0
              T-PRODFUND.oprpValue = 0
              T-PRODFUND.oprcValue = 0
              T-PRODFUND.FundShare = 0
              T-PRODFUND.CCseq = 0
              T-PRODFUND.CCACC = "".
   end.
   FOR EACH BT-ALPDPND:
       assign BT-ALPDPND.oprselct = no
              BT-ALPDPND.oprShare = 0
              BT-ALPDPND.oprAlert = ""
              BT-ALPDPND.RemValue = 0.
   end.
   assign B_Save:SENSITIVE = no
          B_valid:sensitive = NO
          B_print:sensitive = NO
          LI_TRNSEQ = 0
          T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = yes
          tg-value = no.
   hide tg-value CB_Profiles.
   tg-avail:SENSITIVE = NO.
   HIDE {&LIST-6} {&LIST-5} DPND-BRW.
   IF AVAILABLE ULPTRANS THEN DO:
      RUN LOCALPCT.
      RUN LoadTrans.
   END.
   ELSE DO:
      IF AVAILABLE POLCOM AND 
         (index("IL",POLCOM.STATUS_CODE) = 0 OR 
          LOOKUP("BAS-ONLY", PRODUCT.ProductScope) > 0 OR 
          polcom.agencyno > 100) THEN DO:
         ASSIGN CB_Operation:SENSITIVE = NO.
      END.
   END.
   ASSIGN iProfileNo  = 0
          cLoadedProfileList = ""
          cLoadedProfilePct  = ""
          LC_profil = "0".
   view Opr-BRW.
   view fund-brw.
   CASE CB_Operation:SCREEN-VALUE:
        WHEN {&POL-VALUE} THEN DO:
             display tg-value.
             tg-avail:SENSITIVE = YES.
             RUN LOCALPCT.
             OPEN QUERY OPR-BRW
                    FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype AND ST-PRODFUND.FundType = "" NO-LOCK
                          BY ST-PRODFUND.FundCode.
             OPEN QUERY FUND-BRW
                    FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype NO-LOCK
                          BY T-PRODFUND.FundCode.
        END.
        WHEN {&POL-SWITCH} THEN DO:
             ASSIGN tg-avail:SCREEN-VALUE = "yes"
                    tg-avail.
             ASSIGN CB_Profiles:LIST-ITEMS = cProfiles + (IF dLocalPct < LD_MinLocalPct THEN "," + "Local Rules" ELSE "")
                    CB_Profiles:SCREEN-VALUE = ENTRY(1,cProfiles)
                    CB_Profiles:SENSITIVE = ( P_ACTION <> "VIEW" ).
             VIEW CB_Profiles.
             OPEN QUERY OPR-BRW
                    FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                           AND ST-PRODFUND.FundType < "3" 
                                           and ST-PRODFUND.AvailUnits > 0 
                                           AND ST-PRODFUND.oprAllow = ""  NO-LOCK
                          BY ST-PRODFUND.FundCode.
              
         END.
        WHEN "Purchase" THEN DO:
             ASSIGN tg-avail:SCREEN-VALUE = "yes"
                    tg-avail.
             OPEN QUERY OPR-BRW
                    FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                           AND ST-PRODFUND.FundType = "3"
                                           and ST-PRODFUND.AvailUnits > 0 NO-LOCK
                          BY ST-PRODFUND.FundCode.
        END.
        WHEN "Surrender" OR WHEN {&DEP-SURREND} THEN DO:
             LD_SurCost:LABEL = "Cost/" + cCYShort.
             hide fund-brw.
             OPEN QUERY OPR-BRW
                    FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                           and ST-PRODFUND.AvailUnits > 0  NO-LOCK
                          BY ST-PRODFUND.FundCode.
             IF CB_Operation:SCREEN-VALUE = {&DEP-SURREND} THEN DO:
                {&OPEN-QUERY-DPND-BRW}
                VIEW DPND-BRW.
             END.
             {&OPEN-QUERY-Sur-BRW}
             aT-PRODFUND.oprpvalue:Label in browse Sur-Brw = "Value/" + cCYShort.
             VIEW {&LIST-6}.
             APPLY "VALUE-CHANGED" TO RS-SURRENDER.
        END.
        WHEN "Total Surrender" THEN DO:
             LD_SurCost:LABEL = "Cost/" + cCYShort.
             hide fund-brw.
             FOR EACH T-PRODFUND WHERE /*T-PRODFUND.FundType < "3"
                                   and */ T-PRODFUND.AvailUnits > 0:
                 assign T-PRODFUND.oprselct  = yes
                        T-PRODFUND.OprPct    = 0
                        T-PRODFUND.OprUnit   = T-PRODFUND.AvailUnits
                        T-PRODFUND.OprValue  = 0
                        T-PRODFUND.oprfValue = T-PRODFUND.AvailNow
                        T-PRODFUND.FundShare = 0.
                 RUN GETCURRATE(T-PRODFUND.Cur_Code,vcCurCode,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
                 T-PRODFUND.OprPValue  = ROUND(T-PRODFUND.OprFValue * Ld_Currate ,Li_adec).
                 RUN GETCURRATE(T-PRODFUND.Cur_Code,f_SCUR,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
                 T-PRODFUND.OprCValue  = ROUND(T-PRODFUND.OprFValue * Ld_Currate ,Li_adec).
             end.
             assign B_VALID:SENSITIVE = yes.
             OPEN QUERY OPR-BRW
                    FOR EACH ST-PRODFUND WHERE /* ST-PRODFUND.FundType < "3"
                                           and */ ST-PRODFUND.AvailUnits > 0  NO-LOCK
                          BY ST-PRODFUND.FundCode.
             {&OPEN-QUERY-Sur-BRW}
             aT-PRODFUND.oprpvalue:Label in browse Sur-Brw = "Value/" + cCYShort.
             VIEW {&LIST-6}.
             APPLY "VALUE-CHANGED" TO RS-SURRENDER.
        END.
        WHEN "Irregular" THEN DO:
             ASSIGN tg-avail:SCREEN-VALUE = "yes"
                    tg-avail.
             ASSIGN LC_work = cProfiles
                    ENTRY(1,LC_work) = "Manual Profile"
                    CB_Profiles:LIST-ITEMS = LC_work
                    CB_Profiles:SCREEN-VALUE = ENTRY(1,LC_work)
                    CB_Profiles:SENSITIVE = ( P_ACTION <> "VIEW" ).
             VIEW CB_Profiles.
             OPEN QUERY OPR-BRW
                    FOR EACH ST-PRODFUND WHERE ST-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                           AND ST-PRODFUND.FundType = "" NO-LOCK
                          BY ST-PRODFUND.FundCode.
             hide Opr-BRW.
             LD_excpt:label = "Premium/" + cCYShort.
             LD_expCost = vdCost.
             IF NOT LL_DeducePolicyCost THEN
                RUN lib\RoundUp.p (polcom.roundto, INPUT-OUTPUT LD_expCost).
             VIEW {&LIST-5}.
             display {&LIST-5}.
             IF P_ACTION <> "VIEW" THEN APPLY "LEAVE" TO LD_excpt.
             OPEN QUERY FUND-BRW
                    FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                          AND T-PRODFUND.FundType < "3" NO-LOCK
                          BY T-PRODFUND.FundCode.
         END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSwitchingFund MAIN-FRAME 
PROCEDURE SetSwitchingFund :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-PRODFUND where T-PRODFUND.oprSelct:
       T-PRODFUND.FundShare = 0.
   END.
   OPEN QUERY FUND-BRW
          FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + LC_acctype
                                AND T-PRODFUND.FundType < "3" 
                                AND T-PRODFUND.oprSelct = no NO-LOCK
                BY T-PRODFUND.FundCode.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-FRAME 
PROCEDURE SetTables :
DEF VAR iPos  AS INT NO-UNDO.
DEF VAR ll_hold AS LOG NO-UNDO.
DEF VAR ld_availtot AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND CURRENCY WHERE CURRENCY.Cur_Code = vcCurCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN RETURN "NO-CUR".
   ASSIGN cAccCurCode = vcCurCode
          cAccCYDesc  = CURRENCY.Cur_Desc
          cCYShort = CURRENCY.Cur_Short
          iCyDEC   = CURRENCY.Nbr_Dec
          dTotalValue:LABEL = "Total Value /" + cCYShort
          LD_MinLocalPct = t-stralp.MinPctLocalFunds
          LD_SurCost     = t-stralp.PolicyAmndCost.

   ASSIGN cProfiles = "Manual Switching,Contract Profile"
          cProfileSeq  = "0,P".
   FOR EACH PRFIPROF WHERE PRFIPROF.Product = entry(1,LC_PRDSTR,"/")
                       AND PRFIPROF.Str_No  = viStrNo 
                       AND PRFIPROF.ProfileStatus = "" NO-LOCK:
       IF AVAILABLE SMAALP AND INT(ENTRY(1,SMAALP.PRMFND, "|")) = PRFIPROF.ProfileNo  
                           AND ENTRY(2,SMAALP.PRMFND, "|") = "=" THEN NEXT.
       IF ll_OneCur THEN DO:
          ASSIGN ll_work = TRUE.
          DO LI_WORK = 1 TO NUM-ENTRIES(PRFIPROF.FundsList):
             LC_WORK = ENTRY(LI_WORK,PRFIPROF.FundsList).
             FIND FUNDS WHERE FUNDS.FundCode = LC_WORK NO-LOCK NO-ERROR.
             IF NOT AVAILABLE funds OR funds.cur_code <> polcom.cur_code THEN do:
                ll_work = FALSE.
                LEAVE.
             END.
          END.
          IF NOT ll_work THEN NEXT.
       END.
       ASSIGN cProfiles = cProfiles + "," + REPLACE(PRFIPROF.ProfileDesc, "," , " ")
              cProfileSeq = cProfileSeq + "," + TRIM(STRING(PRFIPROF.ProfileNo)).  
   END.
   ASSIGN CB_Profiles:LIST-ITEMS = cProfiles.

   FOR EACH T-PRODFUND:
       DELETE T-PRODFUND.
   END.
   ASSIGN ll_hold = FALSE.
   DO li_work = 1 TO NUM-ENTRIES(LC_acclist):
       ASSIGN dTotalValue = 0
              ld_availtot = 0.
       FOR EACH PRODFUND WHERE PRODFUND.Product = entry(1,LC_PRDSTR,"/")
                           AND PRODFUND.Str_No  = viStrNo NO-LOCK,
           EACH FUNDS WHERE FUNDS.FundCode = PRODFUND.FundCode NO-LOCK,
           EACH CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.Cur_Code NO-LOCK:
           IF ll_OneCur AND funds.cur_code <> polcom.cur_code THEN NEXT.
           CREATE T-PRODFUND.
           BUFFER-COPY   PRODFUND
                    TO T-PRODFUND
                ASSIGN T-PRODFUND.ACC_KEY  = cAccountNo + "/" + ENTRY(li_work,LC_acclist)
                       T-PRODFUND.Cur_Code = FUNDS.Cur_Code
                       T-PRODFUND.Cur_Short = CURRENCY.Cur_Short
                       T-PRODFUND.Cur_Desc = CURRENCY.Cur_Desc
                       T-PRODFUND.Nbr_Dec = CURRENCY.Nbr_Dec
                       T-PRODFUND.CalCode  = FUNDS.CalCode
                       T-PRODFUND.LocalFund = FUNDS.LocalFund
                       T-PRODFUND.FundDesc = FUNDS.FundDesc
                       T-PRODFUND.FundType = FUNDS.FundType.
           run insur\funds\getfdrate.p(buffer funds, TODAY, output T-PRODFUND.BIDRATE,output T-PRODFUND.ASKRATE).
           iPos = LOOKUP(T-PRODFUND.FundCode, cFundsList).
           IF iPos > 0 THEN
              T-PRODFUND.RP-Share = DECIMAL(ENTRY(iPos, cFundsPct)).
           dpolBalValue = 0.
           ASSIGN dBalUnits = 0
                  dBalValue = 0.
           FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = GC_Fiscal
                          AND FUNDBAL.PIN         = viPIN
                          AND FUNDBAL.Acc_Key     = cAccountNo + "/" + ENTRY(li_work,LC_acclist)
                          AND FUNDBAL.FundCode    = PRODFUND.FundCode NO-LOCK NO-ERROR.
           IF NOT AVAILABLE fundbal THEN DO:
              ASSIGN T-PRODFUND.BalUnits = 0
                     T-PRODFUND.BalValue = 0
                     T-PRODFUND.PolNowValue = 0
                     T-PRODFUND.AvailUnits = 0.
           END.        
           ELSE DO:
              RUN insur\funds\GetFundAt.p (BUFFER FUNDBAL,
                                           TODAY,
                                           OUTPUT LD_Work, OUTPUT LD_Work,
                                           OUTPUT dBalUnits,
                                           OUTPUT LD_Work, OUTPUT LD_Work,
                                           OUTPUT dBalValue,
                                           OUTPUT dUnitsHeld).
              MESSAGE "AVAILABLE " fundbal.fundcode dBalUnits.
              IF dBalUnits >= 0 THEN dUnitsHeld = MAX(0, dUnitsHeld).
                                ELSE dUnitsHeld = MIN(0, dUnitsHeld).

              IF dUnitsHeld <> 0 THEN ll_hold = TRUE.
              ASSIGN T-PRODFUND.BalUnits = dBalUnits
                     T-PRODFUND.BalValue = dBalValue
                     T-PRODFUND.UnitsHeld = dUnitsHeld
                     T-PRODFUND.ValueHeld = ROUND(dBalValue * dUnitsHeld / dBalUnits,CURRENCY.Nbr_Dec).
              IF T-PRODFUND.ValueHeld = ? THEN T-PRODFUND.ValueHeld = 0.
              IF dBalUnits >= 0 THEN
                 ASSIGN T-PRODFUND.AvailUnits = MAX(0, dBalUnits - dUnitsHeld)
                        T-PRODFUND.AvailValue = MAX(dBalValue - T-PRODFUND.ValueHeld, 0).
              ELSE 
                 ASSIGN T-PRODFUND.AvailUnits = MIN(0, dBalUnits - dUnitsHeld)
                        T-PRODFUND.AvailValue = MIN(dBalValue - T-PRODFUND.ValueHeld, 0).

              IF T-PRODFUND.AvailUnits <> 0 THEN DO:
                 ASSIGN LD_WORK = (IF T-PRODFUND.AvailUnits < 0 THEN T-PRODFUND.ASKRATE ELSE T-PRODFUND.BIDRATE).
                        T-PRODFUND.AvailNow = round(T-PRODFUND.AvailUnits * ld_work ,CURRENCY.Nbr_Dec).
              END.
           END.
           /****************/
           IF T-PRODFUND.ValueHeld <> 0 THEN DO:
              IF FUNDS.CUR_CODE = vcCurCode THEN T-PRODFUND.POLValueHeld = T-PRODFUND.ValueHeld.
              ELSE DO:
                 RUN GETCURRATE(FUNDS.Cur_Code,vcCurCode,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
                 T-PRODFUND.POLValueHeld  = ROUND(T-PRODFUND.ValueHeld * Ld_Currate ,Li_adec).
              END.
           END.
           IF T-PRODFUND.BalUnits <> 0 THEN DO:
              ASSIGN LD_WORK = (IF T-PRODFUND.BalUnits < 0 THEN T-PRODFUND.ASKRATE ELSE T-PRODFUND.BIDRATE).
                     dpolBalValue = round(BalUnits * ld_work ,CURRENCY.Nbr_Dec).
              IF FUNDS.CUR_CODE = vcCurCode THEN assign T-PRODFUND.PolNowValue = dpolBalValue
                                                        T-PRODFUND.PolBalValue = T-PRODFUND.BalValue.
              ELSE DO:
                 RUN GETCURRATE(FUNDS.Cur_Code,vcCurCode,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
                 T-PRODFUND.PolNowValue  = ROUND(dpolBalValue * Ld_Currate ,Li_adec).
                 T-PRODFUND.PolBalValue  = ROUND(T-PRODFUND.BalValue * Ld_Currate ,Li_adec).
              END.
           END.
           dTotalValue = dTotalValue + T-PRODFUND.PolNowValue.
           IF T-PRODFUND.AvailUnits <> 0 THEN DO:
              ld_availtot = ld_availtot + (T-PRODFUND.PolNowValue - T-PRODFUND.POLValueHeld).
           END.

           GET-FIRST:
           FOR EACH ORDHDR WHERE ORDHDR.PIN         = viPIN
                             AND ORDHDR.ACC_KEY     = cAccountNo NO-LOCK,
               EACH ORDDET WHERE ORDDET.FISCAL_YEAR = ORDHDR.FISCAL_YEAR
                             AND ORDDET.STATION_NO  = ORDHDR.STATION_NO
                             AND ORDDET.Order_No    = ORDHDR.Order_No
                             AND ORDDET.FUNDCODE    = PRODFUND.FundCode 
                             AND ORDDET.OrdDet_Type = "P" 
                             AND ORDDET.OrdDet_Status <> "C" NO-LOCK:
               FIND ORDTRN WHERE ORDTRN.Fiscal_year = orddet.Fiscal_year
                             and ORDTRN.Station_no  = orddet.Station_no
                             and ORDTRN.Order_No    = orddet.Order_no
                             and ORDTRN.Order_SEQ   = orddet.Order_SEQ NO-LOCK NO-ERROR.
               ASSIGN T-PRODFUND.FrstDate = (IF AVAILABLE ORDTRN THEN ORDTRN.Value_Date ELSE ORDDET.MinTrnDate).
               LEAVE GET-FIRST.
           END.
           GET-LAST:
           FOR EACH ORDHDR WHERE ORDHDR.PIN       = viPIN
                             AND ORDHDR.ACC_KEY   = cAccountNo 
                             AND ORDHDR.Trns_Type = "8" NO-LOCK,
               EACH ORDDET WHERE ORDDET.FISCAL_YEAR = ORDHDR.FISCAL_YEAR
                             AND ORDDET.STATION_NO  = ORDHDR.STATION_NO
                             AND ORDDET.Order_No    = ORDHDR.Order_No
                             AND ORDDET.FUNDCODE    = PRODFUND.FundCode 
                             AND ORDDET.OrdDet_Type = "S" 
                             AND ORDDET.OrdDet_Status <> "C"                 NO-LOCK:
               FIND ORDTRN WHERE ORDTRN.Fiscal_year = orddet.Fiscal_year
                             and ORDTRN.Station_no = orddet.Station_no
                             and ORDTRN.Order_No = orddet.Order_no
                             and ORDTRN.Order_SEQ = orddet.Order_SEQ NO-LOCK NO-ERROR.
               T-PRODFUND.LastSwitch = (IF AVAILABLE ORDTRN THEN ORDTRN.Value_Date ELSE ORDDET.MinTrnDate ).
               LEAVE GET-LAST.
           END.
       END.
       FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + ENTRY(li_work,LC_acclist)
                             AND T-PRODFUND.BalUnits <> 0:
           IF T-PRODFUND.PolNowValue <> 0 THEN
              ASSIGN T-PRODFUND.FundPct = Round(T-PRODFUND.PolNowValue * 100 / dTotalValue, iCyDEC).
       END.
       FOR EACH T-PRODFUND WHERE T-PRODFUND.ACC_KEY  = cAccountNo + "/" + ENTRY(li_work,LC_acclist)
                             AND T-PRODFUND.AvailUnits <> 0:
           IF (T-PRODFUND.PolNowValue - T-PRODFUND.POLValueHeld) <> 0 THEN
              ASSIGN T-PRODFUND.FundAPct = Round((T-PRODFUND.PolNowValue - T-PRODFUND.POLValueHeld) * 100 / ld_availtot, iCyDEC).
       END.
   END.
   
   /*********************/
   IF T-STRALP.EducationPlan THEN DO:
      RUN LoadDpnd.
      FIND FIRST T-ALPDPND WHERE T-ALPDPND.Dp_Age <> 0 NO-LOCK NO-ERROR.
      IF AVAILABLE T-ALPDPND THEN DO:
         IF LOOKUP ({&DEP-SURREND},CB_Operation:LIST-ITEMS) = 0 THEN 
            CB_Operation:ADD-LAST({&DEP-SURREND}).
      END.
      ELSE DO:
         IF LOOKUP ({&DEP-SURREND},CB_Operation:LIST-ITEMS) > 0 THEN 
            CB_Operation:LIST-ITEMS = REPLACE (CB_Operation:LIST-ITEMS,"," + {&DEP-SURREND},"").
      END.
   END.
   IF ll_hold OR (AVAILABLE POLCOM AND 
                  (CAN-FIND(FIRST UNPAID WHERE UNPAID.PRM_STATUS = "U" AND UNPAID.PRODUCT = POLCOM.PRODUCT AND UNPAID.POLICY_NO = POLCOM.POLICY_NO) OR 
                   CAN-FIND(FIRST UNPAID WHERE UNPAID.PRM_STATUS = "W" AND UNPAID.PRODUCT = POLCOM.PRODUCT AND UNPAID.POLICY_NO = POLCOM.POLICY_NO)
                  )
                 ) THEN DO:
       IF LOOKUP ({&TOT-SURREND},CB_Operation:LIST-ITEMS) > 0 THEN 
          CB_Operation:LIST-ITEMS = REPLACE (CB_Operation:LIST-ITEMS,"," + {&TOT-SURREND},"").
   END.
   ELSE DO:
       IF LOOKUP ({&TOT-SURREND},CB_Operation:LIST-ITEMS) = 0 THEN 
          CB_Operation:ADD-LAST({&TOT-SURREND}).
   END.
   IF NOT AVAILABLE ULPTRANS AND AVAILABLE POLCOM AND index("L",POLCOM.STATUS_CODE) > 0 THEN DO:
      IF LOOKUP ({&POL-SWITCH},CB_Operation:LIST-ITEMS) > 0 THEN 
         CB_Operation:LIST-ITEMS = REPLACE (CB_Operation:LIST-ITEMS,"," + {&POL-SWITCH},"").
      IF LOOKUP ("Irregular",CB_Operation:LIST-ITEMS) > 0 THEN 
         CB_Operation:LIST-ITEMS = REPLACE (CB_Operation:LIST-ITEMS,"," + "Irregular","").

   END.
   ELSE 
      IF GL_DEVELOP AND LOOKUP ("Purchase",CB_Operation:LIST-ITEMS) = 0 THEN 
         CB_Operation:ADD-LAST("Purchase").
   
   ASSIGN LD_WORK   = 0
          dBalValue = 0
          LI_WORK   = 0.
   FOR EACH T-ALPDPND:
       T-ALPDPND.ShareValue = round(dTotalValue * T-ALPDPND.Dp_Activ_pct / 100,iCyDEC).
       dBalValue = dBalValue + T-ALPDPND.ShareValue.
       IF T-ALPDPND.Dp_Activ_pct > LD_WORK THEN ASSIGN LD_WORK = T-ALPDPND.Dp_Activ_pct
                                                       LI_WORK = T-ALPDPND.Dp_Seq.
   END.
   IF dBalValue <> 0 AND dBalValue <> dTotalValue THEN DO:
      FOR EACH T-ALPDPND WHERE T-ALPDPND.Dp_Seq = LI_WORK:
          T-ALPDPND.ShareValue = T-ALPDPND.ShareValue + (dTotalValue - dBalValue).
          LEAVE.
      END.
   END.
   
   IF AVAILABLE ULPTRANS THEN DO:
      find codes where codes.tbl_name = "ulptrs_type"
                   and codes.code     = ulptrans.trn_type no-lock no-error.
      IF NOT AVAILABLE CODES THEN DO:
         MESSAGE " TRANSACTION" ulptrans.trn_type "NOT FOUND IN 'ulptrs_type' TABLE".
         RETURN "ERROR".
      END.
      assign CB_Operation:screen-value = trim(codes.eng_full)
             CB_Operation.
   END.
   ASSIGN T-PRODFUND.FundShare:READ-ONLY IN BROWSE FUND-BRW = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Statement MAIN-FRAME 
PROCEDURE Statement :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR Pc_Value  AS CHAR NO-UNDO.
DEF VAR Pl_Cancel AS LOG  NO-UNDO.


DO WITH FRAME MAIN-FRAME:

   RUN Util\Inpcombo.w ("Period","Select Period","Year To Date,Quarterly,HalfYearly|T,Q,H",
                        "User Assistance...",INPUT-OUTPUT pc_value, INPUT-OUTPUT pl_cancel).

   RUN Insur\Funds\Statement.p (vipolserno,pc_value).
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateUnits MAIN-FRAME 
PROCEDURE ValidateUnits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dSwitchingPct AS DEC NO-UNDO.
DEF VAR ld_unit       AS DEC NO-UNDO.
DEF VAR ld_DIFF       AS DEC NO-UNDO.
DEF VAR ld_DIFF1      AS DEC NO-UNDO.
DEF VAR ld_min        AS DEC NO-UNDO.
DEF VAR LL_TOTSUR     AS LOG NO-UNDO.
DO WITH FRAME MAIN-FRAME:

   IF ST-PRODFUND.OprPct <= 0 AND ST-PRODFUND.OprUnit <= 0 and ST-PRODFUND.OprValue <= 0 THEN RETURN "ERROR".
   IF ST-PRODFUND.OprPct > 0 THEN DO:
      IF ST-PRODFUND.OprPct > 100 THEN DO:
         LC_Work = "More then 100!".
         RUN SetError (LC_Work).
         RETURN "ERROR".
      END.
   END.

   
   FIND BT-ALPDPND WHERE BT-ALPDPND.oprselct NO-LOCK NO-ERROR.
   IF AVAILABLE BT-ALPDPND AND CB_Operation:SCREEN-VALUE = {&DEP-SURREND} AND BT-ALPDPND.Dp_Activ_pct = 100 THEN LL_TOTSUR = TRUE.


   /******* Unit *********/
   FIND b-funds WHERE b-funds.FUNDCODE = ST-PRODFUND.FUNDCODE NO-LOCK NO-ERROR.
   IF ST-PRODFUND.OprPct > 0 OR ST-PRODFUND.OprUnit > 0 THEN DO:
        IF ST-PRODFUND.OprPct > 0 THEN ST-PRODFUND.OprUnit = ROUND(ST-PRODFUND.AvailUnits * ST-PRODFUND.OprPct / 100 , 6).
        ASSIGN ST-PRODFUND.OprValue = 0.   
        IF ST-PRODFUND.OprUnit > ST-PRODFUND.AvailUnits THEN DO:
           LC_Work = "Not Enough Units on Hand!".
           IF ST-PRODFUND.UnitsHeld <> 0 THEN DO:
              LC_Work = LC_Work + " (" + TRIM(STRING(- ST-PRODFUND.UnitsHeld)) +
                            " Units are On Hold).".
           END.
           RUN SetError (LC_Work).
           RETURN "ERROR".
        END.
        ASSIGN LD_WORK = (IF ST-PRODFUND.OprUnit < 0 THEN ST-PRODFUND.ASKRATE ELSE ST-PRODFUND.BIDRATE)
               ST-PRODFUND.OprFValue = round(ST-PRODFUND.OprUnit * ld_work ,ST-PRODFUND.Nbr_Dec).

        ASSIGN ld_DIFF  = ST-PRODFUND.AvailUnits - ST-PRODFUND.OprUnit
               ld_DIFF1 = round(ld_DIFF * ld_work ,ST-PRODFUND.Nbr_Dec).
        IF LL_TOTSUR AND ld_DIFF = 0 THEN .
        ELSE DO:
            IF ld_DIFF = 0 AND ST-PRODFUND.FundMand THEN DO:
               RUN SetError ("Financial Instrument is Mandatory and No Units are Left!").
               RETURN "ERROR".
            END.
            IF ld_DIFF <> 0 THEN DO:
                IF ST-PRODFUND.MinBalUnits > 0 AND ld_DIFF < ST-PRODFUND.MinBalUnits THEN DO:
                   RUN SetError (CB_Operation:SCREEN-VALUE + " from this F/I Must" + chr(10) + 
                                 "Leave a Minimum Balance of: " + TRIM(STRING(ST-PRODFUND.MinBalUnits)) + " units.").
                   RETURN "ERROR".
                END.
                IF ST-PRODFUND.MinBalValue > 0 AND ld_DIFF1 < ST-PRODFUND.MinBalValue THEN DO:
                   RUN SetError (CB_Operation:SCREEN-VALUE + " from this F/I Must" + chr(10) + 
                                 "Leave a Minimum Balance of: " + TRIM(STRING(ST-PRODFUND.MinBalValue)) + " " + ST-PRODFUND.Cur_Short + ".").
                   RETURN "ERROR".
                END.
            END.

        END.
        CASE CB_Operation:SCREEN-VALUE:
           WHEN {&POL-SWITCH} THEN DO:
                IF ST-PRODFUND.SwitchMinUnits > 0 AND ST-PRODFUND.OprUnit < ST-PRODFUND.SwitchMinUnits THEN DO:
                   RUN SetError ("Minimum Switching is: " + TRIM(STRING(ST-PRODFUND.SwitchMinUnits)) + " units.").
                   RETURN "ERROR".
                END.
                IF ST-PRODFUND.SwitchMinValue > 0 AND ST-PRODFUND.OprFValue < ST-PRODFUND.SwitchMinValue THEN DO:
                   RUN SetError ("Minimum Switching is: " + TRIM(STRING(ST-PRODFUND.SwitchMinValue)) + " " + ST-PRODFUND.Cur_Short + ".").
                   RETURN "ERROR".
                END.
                /*
                IF ST-PRODFUND.SwitchMaxUnits > 0 AND
                   ST-PRODFUND.OprUnit > ST-PRODFUND.SwitchMaxUnits THEN DO:
                   RUN SetError ("Maximum Switching Units is: " + TRIM(STRING(ST-PRODFUND.SwitchMaxUnits))).
                   RETURN "ERROR".
                END.
                */
                /*
                dSwitchingPct = ROUND(((ST-PRODFUND.polBalValue * BT-PRODFUND.OprUnit / ST-PRODFUND.BalUnits) * 100 / dTotalValue), 2).
                IF ST-PRODFUND.MinPct > 0 AND
                   (ST-PRODFUND.FundPct - dSwitchingPct) < ST-PRODFUND.MinPct THEN DO:
                   RUN SetError ("F/I Requires a Minimim % of: " + TRIM(STRING(ST-PRODFUND.MinPct,">>9.99%")) +
                                 chr(10) + "and you're at: " + TRIM(STRING(ST-PRODFUND.FundPct - dSwitchingPct,"->>>9.99%"))).
                   RETURN "ERROR".
                END.
                */
           END.
           WHEN "Surrender" OR WHEN {&DEP-SURREND} THEN DO:
                IF NOT (LL_TOTSUR AND ld_DIFF = 0) THEN DO:
                    IF ST-PRODFUND.MinBidUnits > 0 AND ST-PRODFUND.OprUnit < ST-PRODFUND.MinBidUnits THEN DO:
                       RUN SetError ("Minimum Sale Units is: " + TRIM(STRING(ST-PRODFUND.MinBidUnits))).
                       RETURN "ERROR".
                    END.
                    IF ST-PRODFUND.MinBidValue > 0 AND ST-PRODFUND.OprFValue < ST-PRODFUND.MinBidValue THEN DO:
                       RUN SetError ("Minimum Sale Value is: " + TRIM(STRING(ST-PRODFUND.MinBidValue)) + " " + ST-PRODFUND.Cur_Short + ".").
                       RETURN "ERROR".
                    END.
                END.
           END.
        END.
        IF vcCurCode <> "" THEN DO:
           RUN GETCURRATE(ST-PRODFUND.Cur_Code,vcCurCode,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
           ST-PRODFUND.OprPValue  = ROUND(ST-PRODFUND.OprFValue * Ld_Currate ,Li_adec).
        END.
        IF f_SCUR <> "" THEN DO:
           RUN GETCURRATE(ST-PRODFUND.Cur_Code,f_SCUR,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
           ST-PRODFUND.OprCValue  = ROUND(ST-PRODFUND.OprFValue * Ld_Currate ,Li_adec).
        END.
        {&OPEN-QUERY-Sur-BRW}
        FIND BT-ALPDPND WHERE BT-ALPDPND.oprselct NO-WAIT NO-ERROR.
        IF AVAILABLE BT-ALPDPND THEN DO:
           RUN GETpct.
           {&OPEN-QUERY-dpnd-BRW}
           REPOSITION dpnd-BRW TO RECID RECID(BT-ALPDPND) NO-ERROR.
        END.
   END.

   /********* Value **********/
   IF ST-PRODFUND.OprValue > 0 THEN DO:
        IF ST-PRODFUND.OprValue > ST-PRODFUND.AvailNow THEN DO:
           LC_Work = "Not Enough Value on Hand!".
           IF ST-PRODFUND.ValueHeld <> 0 THEN DO:
              LC_Work = LC_Work + " (" + TRIM(STRING(- ST-PRODFUND.ValueHeld)) +
                            " Value are On Hold).".
           END.
           RUN SetError (LC_Work).
           RETURN "ERROR".
        END.
        assign LD_WORK  = (IF ST-PRODFUND.OprValue < 0 THEN ST-PRODFUND.ASKRATE ELSE ST-PRODFUND.BIDRATE)
               ld_DIFF  = ST-PRODFUND.AvailNow - ST-PRODFUND.OprValue
               ld_DIFF1 = round(ld_DIFF / ld_work ,6)
               ld_unit  = round(ST-PRODFUND.OprValue / ld_work ,6)
               LD_WORK  = round(ld_unit * (1 + (T-STRALP.SwitchMarge / 100)),6).
        IF LD_WORK > ST-PRODFUND.AvailUnits THEN DO: 
            RUN SetError ("Not Enough Units to set hold! (" + string(LD_WORK) + ")").
            RETURN "ERROR".
        END.
        IF LL_TOTSUR AND ld_DIFF = 0 THEN .
        ELSE DO:
            IF ld_DIFF = 0 AND ST-PRODFUND.FundMand THEN DO:
               RUN SetError ("Financial Instrument is Mandatory and No Units are Left!").
               RETURN "ERROR".
            END.
            IF ld_diff <> 0 THEN DO:
                IF ST-PRODFUND.MinBalValue > 0 AND ld_DIFF < ST-PRODFUND.MinBalValue THEN DO:
                   RUN SetError ("Switching from this F/I Must" + chr(10) + 
                                 "Leave a Minimum Balance of: " + TRIM(STRING(ST-PRODFUND.MinBalValue)) + " " + ST-PRODFUND.Cur_Short + ".").
                   RETURN "ERROR".
                END.
                IF ST-PRODFUND.MinBalUnits > 0 AND ld_DIFF1 < ST-PRODFUND.MinBalUnits THEN DO:
                   RUN SetError ("Switching from this F/I Must" + chr(10) + 
                                 "Leave a Minimum Balance of: " + TRIM(STRING(ST-PRODFUND.MinBalUnits)) + " units.").
                   RETURN "ERROR".
                END.
            END.
        END.
        CASE CB_Operation:SCREEN-VALUE:
           WHEN {&POL-SWITCH} THEN DO:
                IF ST-PRODFUND.SwitchMinValue > 0 AND ST-PRODFUND.OprValue < ST-PRODFUND.SwitchMinValue THEN DO:
                   RUN SetError ("Minimum Switching is: " + TRIM(STRING(ST-PRODFUND.SwitchMinValue)) + " " + ST-PRODFUND.Cur_Short + ".").
                   RETURN "ERROR".
                END.
                IF ST-PRODFUND.SwitchMinUnits > 0 AND ld_unit < ST-PRODFUND.SwitchMinUnits THEN DO:
                   RUN SetError ("Minimum Switching is: " + TRIM(STRING(ST-PRODFUND.SwitchMinUnits)) + " units.").
                   RETURN "ERROR".
                END.
                /*
                dSwitchingPct = ROUND(((ST-PRODFUND.polBalValue * BT-PRODFUND.OprValue / ST-PRODFUND.BalValue) * 100 / dTotalValue), 2).
                IF ST-PRODFUND.MinPct > 0 AND
                   (ST-PRODFUND.FundPct - dSwitchingPct) < ST-PRODFUND.MinPct THEN DO:
                   RUN SetError ("F/I Requires a Minimim % of: " + TRIM(STRING(ST-PRODFUND.MinPct,">>9.99%")) +
                                 chr(10) + "and you're at: " + TRIM(STRING(ST-PRODFUND.FundPct - dSwitchingPct,">>9.99%"))).
                   RETURN "ERROR".
                END.
                */
           END.
           WHEN "Surrender" OR WHEN {&DEP-SURREND} THEN DO:
                IF NOT (LL_TOTSUR AND ld_DIFF = 0) THEN DO:
                    IF ST-PRODFUND.MinBidValue > 0 AND ST-PRODFUND.OprValue < ST-PRODFUND.MinBidValue THEN DO:
                       RUN SetError ("Minimum Sale value is: " + TRIM(STRING(ST-PRODFUND.MinBidValue)) + " " + ST-PRODFUND.Cur_Short + ".").
                       RETURN "ERROR".
                    END.
                    IF ST-PRODFUND.MinBidUnits > 0 AND ld_unit < ST-PRODFUND.MinBidUnits THEN DO:
                       RUN SetError ("Minimum Sale Units is: " + TRIM(STRING(ST-PRODFUND.MinBidUnits))).
                       RETURN "ERROR".
                    END.
                END.
           END.
        END.
        ASSIGN ST-PRODFUND.OprFValue = ST-PRODFUND.OprValue.
        IF vcCurCode <> "" THEN DO:
           RUN GETCURRATE(ST-PRODFUND.Cur_Code,vcCurCode,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
           ST-PRODFUND.OprPValue  = ROUND(ST-PRODFUND.OprFValue * Ld_Currate ,Li_adec).
        END.
        IF f_SCUR <> "" THEN DO:
           RUN GETCURRATE(ST-PRODFUND.Cur_Code,f_SCUR,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
           ST-PRODFUND.OprCValue  = ROUND(ST-PRODFUND.OprFValue * Ld_Currate ,Li_adec).
        END.
        {&OPEN-QUERY-Sur-BRW}
        FIND BT-ALPDPND WHERE BT-ALPDPND.oprselct NO-WAIT NO-ERROR.
        IF AVAILABLE BT-ALPDPND THEN DO:
           RUN GETpct.
           {&OPEN-QUERY-dpnd-BRW}
           REPOSITION dpnd-BRW TO RECID RECID(BT-ALPDPND) NO-ERROR.
        END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

