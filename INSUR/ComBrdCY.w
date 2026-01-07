&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE B-COMBRD NO-UNDO LIKE COMBRD
       FIELD Agt_Type like AGENTS.Agt_Type.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: insur\ComBrd.w
 Description: Agents Commissions Bordereaux
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE GL-AGENTS        "_GL-AGENTS"
&SCOPED-DEFINE ADV-COM          "ADV-COM"
&SCOPED-DEFINE COM-DUE          "COM-DUE"
&SCOPED-DEFINE COM-TAXES        "COM-TAXES"
&SCOPED-DEFINE DISCOUNTS        "DISCOUNTS"
&SCOPED-DEFINE CHG-STP-TAX      "CHARGES-STP-TAX"
&SCOPED-DEFINE GL-COMMISSION    "_GL-COMMISSION"
&SCOPED-DEFINE PAID-DIR         "PAID-DIR"
&SCOPED-DEFINE PAID-ACC         "PAID-ACC"
&SCOPED-DEFINE DUE-DISCOUNTS    "DUE-DISCOUNTS"

&SCOPED-DEFINE REP_NAME     "AGTBORD"
&SCOPED-DEFINE REP_DESC     "Agent Comissions Bordereaux"
&SCOPED-DEFINE REP_TABLE    COMBRD
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   164
&SCOPED-DEFINE PAGE_LENGTH  67
&SCOPED-DEFINE HEADER_SIZE  7
&SCOPED-DEFINE PATH_NAME    "insur\reports\"
&SCOPED-DEFINE PROG_NAME    "D-AGTBRD.W"
&SCOPED-DEFINE REP_TEMP     "COMBRD.PRN"

/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(UIB_is_Running) NE 0 &THEN
  {incl\UIBisRun.i}
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR PI_Month        AS INT                      NO-UNDO.
DEF VAR PI_Year         AS INT                      NO-UNDO.
DEF VAR PI_LastMonth    AS INT                      NO-UNDO.

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_AgtType      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_CoName       AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Empty        AS CHAR NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LI_Printed      AS INT  NO-UNDO.
DEF VAR LC_FilesLoc     AS CHAR NO-UNDO.
DEF VAR LD_Date         AS DATE NO-UNDO.
DEF VAR LD_StartedOn    AS DATE NO-UNDO.
DEF VAR LL_Error        AS LOG  NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename AS CHAR NO-UNDO.
DEF VAR LC_HdrDate  AS CHAR NO-UNDO.

def var PD_BrdDate  as INT            NO-UNDO.

def var lc_Policy   as char           no-undo.
def var ld_totfc    as dec   extent 7 no-undo.
def var ld_totlc    as dec   extent 7 no-undo.
def var lc_types    as char           no-undo.
def var lc_rectype  as char           no-undo.
def var lc_Agent    as char           no-undo.
def var lc_AgtName  as char           no-undo.
def var lc_IntName  as char           no-undo.
def var lc_PHName   as char           no-undo.
def var lc_CurDesc  as char           no-undo.
def var lc_CurDes4  as char           no-undo.
def var lc_CurDes42 as char           no-undo.
def var ld_TaxRate  as dec            no-undo.
def var ld_CurRate  as dec            no-undo.
def var lc_loccur   as char           no-undo.
def var li_BordNo   as int            no-undo.
def var i           as int            no-undo.
def var LD_Discount as dec            no-undo.
def var li_Page     as int            no-undo.
def var lc_cur      as char           no-undo.
DEF VAR LC_ENDOR    AS CHAR           NO-UNDO.
DEF VAR LC_BORDNAME AS CHAR           NO-UNDO FORMAT "X(15)".
DEF VAR LC_REF      AS CHAR           NO-UNDO FORMAT "X(22)".
DEF VAR LD_TAXABLE  AS DEC            NO-UNDO.
DEF VAR LD_TAXABLC  AS DEC            NO-UNDO.
DEF VAR LD_TAX      AS DEC            NO-UNDO.
DEF VAR LD_TAXLC    AS DEC            NO-UNDO.
DEF VAR LD_LOCAL    AS DEC            NO-UNDO.
DEF VAR LD_NET      AS DEC            NO-UNDO.
DEF VAR LC_YEAR     AS CHAR           NO-UNDO.
DEF VAR LC_STRING   AS CHAR           NO-UNDO.
DEF VAR LC_REMARKS  AS CHAR           NO-UNDO.
DEF VAR LD_VALUE    AS DEC            NO-UNDO.
DEF VAR LC_BrdDate  AS CHAR           NO-UNDO.
DEF VAR LL_Generate AS LOG            NO-UNDO.
DEF VAR LI_NBR      AS INT            NO-UNDO.
DEF VAR LC_CONTINU  AS CHAR           NO-UNDO.
DEF VAR LC_FromAgt  AS CHAR           NO-UNDO.
DEF VAR LC_ToAgt    AS CHAR           NO-UNDO.
DEF VAR LC_SelAgt   AS CHAR           NO-UNDO.

DEF VAR LD_DirComLC   LIKE B-COMBRD.FC_TotCom NO-UNDO.
DEF VAR LD_AccComLC   LIKE B-COMBRD.FC_TotCom NO-UNDO.
DEF VAR LD_TotDisc    LIKE B-COMBRD.FC_TotCom NO-UNDO.
DEF VAR LD_TotAdj     LIKE B-COMBRD.FC_TotCom NO-UNDO.
DEF VAR LD_TotAdv     LIKE B-COMBRD.FC_TotCom NO-UNDO.
DEF VAR LD_TotTax     LIKE B-COMBRD.FC_TotCom NO-UNDO.
DEF VAR LD_TotStpTax  LIKE B-COMBRD.FC_TotCom NO-UNDO.
DEF VAR LD_NetDue     LIKE B-COMBRD.FC_TotCom NO-UNDO.
DEF VAR LD_Amount     LIKE B-COMBRD.FC_TotCom NO-UNDO.

DEF VAR LI_Cur           AS INT              NO-UNDO.
DEF VAR LI_CCur          AS INT              NO-UNDO.
DEF VAR LI_Doc_No        AS INT              NO-UNDO.
DEF VAR LI_DocDetail     AS INT              NO-UNDO.
DEF VAR LC_CCurCode      AS CHAR             NO-UNDO.
DEF VAR LC_CYCodes       AS CHAR EXTENT 99   NO-UNDO.
DEF VAR LD_CYRates       AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LI_RoundTo       AS INT  EXTENT 99   NO-UNDO.
DEF VAR LD_TotDBLC       AS DEC              NO-UNDO.
DEF VAR LD_TotCRLC       AS DEC              NO-UNDO.
DEF VAR LC_OPCurCode     AS CHAR             NO-UNDO.
DEF VAR LR_HdrRecID      AS RECID            NO-UNDO.
DEF VAR LD_DueDate       AS DATE             NO-UNDO.
DEF VAR LC_Libelle       AS CHAR             NO-UNDO.
DEF VAR LI_Error         AS INT              NO-UNDO.
DEF VAR LL_GenAccDoc     AS LOG              NO-UNDO.
DEF VAR LI_EOMStNo       AS INT              NO-UNDO.
DEF VAR LL_GenAcc        AS LOG              NO-UNDO.
DEF VAR SEMA-RECID       AS RECID            NO-UNDO.
DEF VAR LC_Months        AS CHAR             NO-UNDO.
DEF VAR LI_Month         AS INT              NO-UNDO.
DEF VAR LC_Month         AS CHAR             NO-UNDO.
DEF VAR iRound           AS INT              NO-UNDO.

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 132).

DEF TEMP-TABLE L-COMBRD   NO-UNDO LIKE COMBRD.
DEF TEMP-TABLE T-UNPAID   NO-UNDO LIKE UNPAID.
DEF TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.
DEF TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.
DEF BUFFER     B-AGENTS           FOR  AGENTS.

/* temporary table for printing */

DEF TEMP-TABLE b-com    NO-UNDO
    field agt_code      like comfile.agt_code
    field cur_code      like comfile.cur_code
    field int_code      like SUBFYL.IntrodAgt
    field brd_code      like comfile.agt_code
    field product       like SUBFYL.product
    field policy_no     like SUBFYL.Policy_No
    field polholder     as   CHAR FORMAT "X(30)"
    field comserno      like comfile.Comserno
    field recType       like comfile.rectype
    field SrcAgt        like comfile.SrcAgt
    field Rate          like comfile.appliedRate
    field ComRate       like comfile.ComRate
    field OvrRate       like comfile.OvrRate
    field IntRate       like comfile.IntRate
    field FC_comamt     like comfile.FC_Comamt
    field LC_comamt     like comfile.LC_Comamt
    field FC_discount   like comfile.FC_discount
    field LC_discount   like comfile.LC_discount
    field FC_netprm     like SUBFYL.FC_Net
    field Polyear       like comfile.PolYear
    field PolDuration   like comfile.PolDuration
    field Endref        as   CHAR FORMAT "X(10)"
    field PayFrq        like SUBFYL.Pay_Frq
    field Inception     like SUBFYL.Inception
    field PolInception  like SUBFYL.Inception
    field Agt_Type      like AGENTS.Agt_Type
    index by-intro      is   primary agt_code cur_code 
                                     int_code polholder 
                                     policy_no endref comserno
    index by-agent      brd_code cur_code agt_code polholder 
                        policy_no endref comserno
    index by-Type       Agt_Type brd_code cur_code agt_code polholder 
                        policy_no endref comserno.

DEF TEMP-TABLE b-comgen NO-UNDO
    field product       like SUBFYL.product
    field cur_code      like comfile.cur_code
    field Src_of_Bus    like SUBFYL.Src_of_Bus
    field FC_Adjustment like COMBRD.FC_Adjustment 
    field FC_Advance    like COMBRD.FC_Advance 
    field FC_Discount   like COMBRD.FC_Discount 
    field FC_Net        like COMBRD.FC_Net 
    field FC_StpTax     like COMBRD.FC_StpTax 
    field FC_Tax        like COMBRD.FC_Tax 
    field FC_TotCom     like COMBRD.FC_TotCom 
    field LC_TotCom     like COMBRD.FC_TotCom 
    field CC_TotCom     like COMBRD.FC_TotCom 
    field LC_Net        like COMBRD.LC_Net
    index b-comgen      is   primary product cur_code Src_of_Bus.

DEF TEMP-TABLE ADJACC NO-UNDO
    field GLNO          like CHART.GL_NO 
    field LC_Amount     like COMBRD.FC_TotCom 
    index ADJACC      is   primary GLNO.

DEF stream R-STREAM.

/* Header definition */
FORM
     LC_CoName                        AT 1   FORMAT "X(60)"
     "Date:"                                 AT 130
     LC_RepDate                              TO 146  FORMAT "X(10)" 
     SKIP
     "COMMISSION BORDEREAU END"              AT 58
     LC_BordName                            
     "Page:"                                 AT 130
     LI_PAGE                                 FORMAT ">>>9"   
     SKIP(1)
     "Agent.....: "                          AT 1
     LC_agent                                FORMAT "X(4)"
     "-" 
     LC_AGTNAME                              FORMAT "X(40)"
     "Reference: "    
     LC_REF     
     "Currency: "                            AT 126
     LC_CurDesc                              FORMAT "X(20)" 
     LC_INTNAME                              FORMAT "X(100)" AT 1 
     LC_CONTINU                              FORMAT "X(20)" AT 125 SKIP(1)
     WITH FRAME REP-HEADER  COLUMN 1 WIDTH {&PAGE_WIDTH}
                NO-LABELS NO-BOX USE-TEXT STREAM-IO.

FORM
     LC_CoName                               AT 1   FORMAT "X(40)"
     "Date:"                                 AT 130
     LC_RepDate                              TO 146  FORMAT "X(10)" 
     SKIP
     "COMMISSION BORDEREAU END"              AT 58
     LC_BordName                            
     "Page:"                                 AT 130
     LI_PAGE                                 FORMAT ">>>9"   SKIP
     LC_CONTINU                              FORMAT "X(40)" AT 66 SKIP(1)
     WITH FRAME REP-SUM  COLUMN 1 WIDTH {&PAGE_WIDTH}
                NO-LABELS NO-BOX USE-TEXT STREAM-IO.

FORM
     LC_CoName                               AT 1   FORMAT "X(40)"
     "Date:"                                 AT 130
     LC_RepDate                              TO 146  FORMAT "X(10)" 
     SKIP
     "COMMISSION BORDEREAU END"              AT 58
     LC_BordName                            
     "Page:"                                 AT 130
     LI_PAGE                                 FORMAT ">>>9"   SKIP
     LC_CONTINU                              FORMAT "X(40)" AT 66 SKIP(1)
     WITH FRAME REP-DOCSUM  COLUMN 1 WIDTH {&PAGE_WIDTH}
                NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* Detail line */
FORM
     LC_PHNAME               AT 2     FORMAT "X(25)" COLUMN-LABEL "Policy Holder"
     LC_POLICY                        FORMAT "X(13)" COLUMN-LABEL "Policy No"
     B-COM.PolInception               FORMAT "99/99/9999" COLUMN-LABEL "Pol.Incep."
     LC_YEAR                          FORMAT "X(5)"  COLUMN-LABEL "Year"   
     B-COM.PayFrq                     FORMAT " X "   COLUMN-LABEL "Frq"
     B-COM.Inception
     B-COM.FC_netprm                  FORMAT "->>>,>>>,>>9.99<" COLUMN-LABEL "Net Premium"
     B-COM.FC_comamt                  FORMAT "->>>,>>>,>>9.99<" COLUMN-LABEL "Commission"                  
     B-COM.FC_Discount                FORMAT "->>>,>>>,>>9.99<" COLUMN-LABEL "Discount"
     B-COM.Rate                                      COLUMN-LABEL " Com %"
     LC_ENDOR                         FORMAT "X(25)" COLUMN-LABEL "Remarks"
   WITH FRAME REP-DETAIL DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.  
              
/* Summary */              
FORM 
     LC_String              AT 5      FORMAT "X(27)"
     LD_Value                         FORMAT "->>>,>>>,>>9.99<"
     LC_Remarks                       FORMAT "X(30)"
     WITH FRAME REP-SUMMARY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.                     

/* Summary Header */              
FORM 
     " " SKIP
     " -----------------------------     Summary/" AT 1
     LC_CURDES4                       FORMAT "X(4)" SKIP
     WITH FRAME REP-SUMLINE DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.                     

FORM " " SKIP
     WITH FRAME EMPTY DOWN WIDTH {&PAGE_WIDTH}
          NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES B-COMBRD

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
B-COMBRD.Agt_Code +  "."  + B-COMBRD.Cur_Code B-COMBRD.FC_TotCom ~
B-COMBRD.FC_Net B-COMBRD.FC_Tax B-COMBRD.FC_Advance B-COMBRD.FC_Adjustment ~
B-COMBRD.FC_Discount B-COMBRD.FC_StpTax 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH B-COMBRD NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW B-COMBRD
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW B-COMBRD


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Cancel LI_Year CB_Months CB_Type ~
MAIN-BRW Bn_Compute 
&Scoped-Define DISPLAYED-OBJECTS LI_Year LD_Today CB_Months CB_Type ~
LC_UserID LC_Station 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 CB_Months CB_Type 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Compute 
     LABEL "Compute" 
     SIZE 26.2 BY 1.1 TOOLTIP "Compute Commissions"
     FONT 4.

DEFINE BUTTON Bn_Generate 
     LABEL "&Generate Accounting":L 
     SIZE 26.2 BY 1.1
     FONT 4.

DEFINE BUTTON Bn_Print 
     LABEL "View Bordereau &1":L 
     SIZE 26.2 BY 1.1
     FONT 4.

DEFINE BUTTON Bn_Print2 
     LABEL "View Bordereau &2":L 
     SIZE 26.2 BY 1.1
     FONT 4.

DEFINE BUTTON Bn_PrintBord 
     LABEL "Print All Bordereaux" 
     SIZE 26.2 BY 1.1 TOOLTIP "Print All Bordereaux"
     FONT 4.

DEFINE BUTTON Bn_PrintOneBord 
     LABEL "Print One Bordereau" 
     SIZE 26.2 BY 1.1 TOOLTIP "Print Selected Agent's Bordereaux"
     FONT 4.

DEFINE BUTTON Bn_PrintS 
     LABEL "View &Summary":L 
     SIZE 26.2 BY 1.1
     FONT 4.

DEFINE BUTTON Bn_UpdCom 
     LABEL "Paid Com" 
     SIZE 12.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ViewComGen 
     LABEL "View &Accounting":L 
     SIZE 26.2 BY 1.1
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "Item 1" 
     SIZE 22.2 BY 1 TOOLTIP "Receipts of Month"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "All" 
     SIZE 17.4 BY 1 TOOLTIP "Type of agents"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 79 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_BrdCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "Currency" 
     VIEW-AS FILL-IN 
     SIZE 79 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 78.8 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 78.8 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 149.8 BY 1.67
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 95.4 BY 4.81.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      B-COMBRD SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      B-COMBRD.Agt_Code +  "."  + B-COMBRD.Cur_Code COLUMN-LABEL "Agent.C/y" FORMAT "X(7)"
            COLUMN-FGCOLOR 0 COLUMN-FONT 4
      B-COMBRD.FC_TotCom
      B-COMBRD.FC_Net
      B-COMBRD.FC_Tax COLUMN-LABEL "Tax/Commission" COLUMN-FGCOLOR 12
      B-COMBRD.FC_Advance COLUMN-FGCOLOR 12
      B-COMBRD.FC_Adjustment COLUMN-LABEL "Adjustments" COLUMN-FGCOLOR 4
      B-COMBRD.FC_Discount COLUMN-FGCOLOR 12
      B-COMBRD.FC_StpTax COLUMN-LABEL "Stamps/Taxes" COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 149.2 BY 12.19
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_UpdCom AT ROW 1.29 COL 132.6
     Btn_Cancel AT ROW 1.29 COL 145.2
     LI_Year AT ROW 1.33 COL 98.6 COLON-ALIGNED NO-LABEL
     LD_Today AT ROW 1.38 COL 53.2 COLON-ALIGNED
     CB_Months AT ROW 1.38 COL 76 COLON-ALIGNED
     CB_Type AT ROW 1.38 COL 112.8 COLON-ALIGNED
     LC_UserID AT ROW 1.43 COL 8 COLON-ALIGNED
     LC_Station AT ROW 1.43 COL 38.2 COLON-ALIGNED
     MAIN-BRW AT ROW 3 COL 1.8
     Bn_Print AT ROW 15.33 COL 124.8 HELP
          "Print Report"
     Bn_Compute AT ROW 15.38 COL 97.8
     LC_AgentName AT ROW 15.52 COL 15.4 COLON-ALIGNED
     Bn_PrintBord AT ROW 16.52 COL 97.8
     Bn_Print2 AT ROW 16.52 COL 124.8 HELP
          "Print Report"
     LC_BrdCur AT ROW 16.62 COL 15.4 COLON-ALIGNED
     REP-MSG1 AT ROW 17.76 COL 15.4 COLON-ALIGNED
     Bn_PrintOneBord AT ROW 17.76 COL 97.8
     Bn_PrintS AT ROW 17.76 COL 124.8 HELP
          "Print Report"
     REP-MSG2 AT ROW 18.86 COL 15.4 COLON-ALIGNED
     Bn_ViewComGen AT ROW 19 COL 97.8 HELP
          "Print Report"
     Bn_Generate AT ROW 19 COL 124.8 HELP
          "Print Report"
     RECT-1 AT ROW 1.14 COL 1.6
     RECT-2 AT ROW 15.33 COL 1.8
     SPACE(54.79) SKIP(0.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Generating Commission Bordereaux":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-COMBRD T "?" NO-UNDO ims COMBRD
      ADDITIONAL-FIELDS:
          FIELD Agt_Type like AGENTS.Agt_Type
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Station MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Generate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Print2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrintBord IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrintOneBord IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrintS IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_UpdCom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_UpdCom:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_ViewComGen IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Months IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR COMBO-BOX CB_Type IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_AgentName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_BrdCur IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_BrdCur:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 4.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.B-COMBRD"
     _FldNameList[1]   > "_<CALC>"
"B-COMBRD.Agt_Code +  "".""  + B-COMBRD.Cur_Code" "Agent.C/y" "X(7)" ? ? 0 4 ? ? ? no ?
     _FldNameList[2]   = Temp-Tables.B-COMBRD.FC_TotCom
     _FldNameList[3]   = Temp-Tables.B-COMBRD.FC_Net
     _FldNameList[4]   > Temp-Tables.B-COMBRD.FC_Tax
"B-COMBRD.FC_Tax" "Tax/Commission" ? "decimal" ? 12 ? ? ? ? no ?
     _FldNameList[5]   > Temp-Tables.B-COMBRD.FC_Advance
"B-COMBRD.FC_Advance" ? ? "decimal" ? 12 ? ? ? ? no ?
     _FldNameList[6]   > Temp-Tables.B-COMBRD.FC_Adjustment
"B-COMBRD.FC_Adjustment" "Adjustments" ? "decimal" ? 4 ? ? ? ? no ?
     _FldNameList[7]   > Temp-Tables.B-COMBRD.FC_Discount
"B-COMBRD.FC_Discount" ? ? "decimal" ? 12 ? ? ? ? no ?
     _FldNameList[8]   > Temp-Tables.B-COMBRD.FC_StpTax
"B-COMBRD.FC_StpTax" "Stamps/Taxes" ? "decimal" ? 12 ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Generating Commission Bordereaux */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Compute MAIN-FRAME
ON CHOOSE OF Bn_Compute IN FRAME MAIN-FRAME /* Compute */
DO:
   RUN acc\SemaPred.p ("_EOM-SEMAPHORES", "COMMISSIONS", LD_DueDate, OUTPUT LL_Work).
   IF NOT LL_Work AND
      NOT GL_Develop THEN RETURN NO-APPLY.
   RUN CleanTemptables.
   RUN CreateTempFiles.
   OPEN QUERY MAIN-BRW
          FOR EACH B-COMBRD NO-LOCK.
/*   IF LC_AGTTYPE <> "" THEN DO:
     OPEN  QUERY MAIN-BRW
     FOR EACH B-COMBRD WHERE B-COMBRD.Agt_type = LC_AgtType  NO-LOCK.
     message B-COMBRD.Agt_type.
   END.  
   ELSE DO:
     OPEN  QUERY MAIN-BRW FOR EACH B-COMBRD NO-LOCK.
   END.*/
   ASSIGN Bn_PrintBord:SENSITIVE = NOT LL_Error
          Bn_PrintOneBord:SENSITIVE = yes
          Bn_Compute:SENSITIVE = no
          REP-MSG1 = "Done" + (IF LL_Error THEN " With Error(s)!" ELSE "")
          REP-MSG2 = "".
   DISPLAY MAIN-BRW
           REP-MSG1
           REP-MSG2
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Generate MAIN-FRAME
ON CHOOSE OF Bn_Generate IN FRAME MAIN-FRAME /* Generate Accounting */
DO:
   IF NOT LL_GenAcc THEN DO:
      MESSAGE "You're not allowed to Generate A/c Movements!"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   ASSIGN LL_Work = no.
   MESSAGE "Sure you want to Generate Commission" SKIP(1)
           "   Bordereaux Accounting Movements?"  SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN UpdateDocHdr.
   IF RETURN-VALUE = "" THEN DO:
      RUN SaveCombrd.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      ASSIGN Bn_Generate:SENSITIVE = no
             LL_Generate = no.
      MESSAGE "Commission Bordereaux were Committed."
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* View Bordereau 1 */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no
          LC_FileName = LC_FilesLoc + "CB" + LC_BrdDate + ".PRN".
   RUN util\ViewFilD.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print2 MAIN-FRAME
ON CHOOSE OF Bn_Print2 IN FRAME MAIN-FRAME /* View Bordereau 2 */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no
          LC_FileName = LC_FilesLoc + "CA" + LC_BrdDate + ".PRN".
   RUN util\ViewFilD.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintBord
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintBord MAIN-FRAME
ON CHOOSE OF Bn_PrintBord IN FRAME MAIN-FRAME /* Print All Bordereaux */
DO:
   ASSIGN REP-MSG1 = ""
          REP-MSG2 = ""
          LC_FromAgt = ""
          LC_ToAgt   = "____".
   DISPLAY REP-MSG1
           REP-MSG2
      WITH FRAME MAIN-FRAME.
   IF LC_AGTTYPE <> "" THEN DO:  
      RUN PrintByType.
      RUN PrintOneByType.
   END.
   ELSE DO:   
      RUN PrintBordereau.
      RUN PrintBordOne.
   END.   
   IF LL_Generate THEN DO:
      RUN PrintSummary.
      RUN ExportComFile.
      RUN PrintGeneration.
   END.
   ELSE DO:
      ASSIGN REP-MSG1 = "Done"
             REP-MSG2 = "".
      DISPLAY REP-MSG1 REP-MSG2
         WITH FRAME MAIN-FRAME.
   END.
   ASSIGN Bn_PrintBord:SENSITIVE = no
          Bn_Print:SENSITIVE = yes
          Bn_Print2:SENSITIVE = yes
          Bn_PrintS:SENSITIVE = yes
          Bn_ViewComGen:SENSITIVE = LL_Generate
          Bn_Generate:SENSITIVE = LL_GenAccDoc.

   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintOneBord
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintOneBord MAIN-FRAME
ON CHOOSE OF Bn_PrintOneBord IN FRAME MAIN-FRAME /* Print One Bordereau */
DO:
   ASSIGN LC_FromAgt = LC_SelAgt
          LC_ToAgt   = LC_SelAgt.
/*   IF LC_AGTTYPE <> "" THEN DO:  
      RUN PrintByType.
      RUN PrintOneByType.
   END.  
   ELSE DO: */
      RUN PrintBordereau.
      RUN PrintBordOne.
/*   END.   */
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no
          LC_FileName = LC_UserDir + "CB-Agent.PRN".
   RUN util\ViewFilD.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintS MAIN-FRAME
ON CHOOSE OF Bn_PrintS IN FRAME MAIN-FRAME /* View Summary */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no
          LC_FileName = LC_FilesLoc + "CS" + LC_BrdDate + ".PRN".
   RUN util\ViewFilD.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_UpdCom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UpdCom MAIN-FRAME
ON CHOOSE OF Bn_UpdCom IN FRAME MAIN-FRAME /* Paid Com */
DO:
   IF NOT GL_Develop THEN RETURN NO-APPLY.
   IF Bn_Compute:LABEL = "Recompute" THEN DO:
      RUN UpdateTechSum.
   END.
   ELSE DO:
      RUN CleanTempTables.
      ASSIGN Bn_Compute:LABEL = "Recompute"
             Bn_Compute:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ViewComGen
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ViewComGen MAIN-FRAME
ON CHOOSE OF Bn_ViewComGen IN FRAME MAIN-FRAME /* View Accounting */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no
          LC_FileName = LC_FilesLoc + "CG" + LC_BrdDate + ".PRN".
   RUN util\ViewFilD.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Close */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-FRAME
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO:
   ASSIGN CB_Months
          LI_Year
          LI_Month = CB_Months:LOOKUP(CB_Months).
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type MAIN-FRAME
ON VALUE-CHANGED OF CB_Type IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   Bn_PrintBord:SENSITIVE = Yes.
   Bn_PrintOneBord:SENSITIVE = Yes.
/*   RUN CleanTemptables.*/
   IF CB_Type:SCREEN-VALUE = "ALL" THEN LC_AgtType = "".
        ELSE LC_AgtType = SUBSTR(CB_Type:SCREEN-VALUE,1,1).
   CLOSE QUERY MAIN-BRW.
   IF LC_AGTTYPE <> "" THEN DO:
     OPEN  QUERY MAIN-BRW
     FOR EACH B-COMBRD WHERE B-COMBRD.Agt_type = LC_AgtType  NO-LOCK.
   END.  
   ELSE DO:
     Bn_Compute:SENSITIVE = Yes.
     OPEN  QUERY MAIN-BRW FOR EACH B-COMBRD NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year MAIN-FRAME
ON LEAVE OF LI_Year IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Year.
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE B-COMBRD THEN DO:
      RUN lib\GetAName.p (B-COMBRD.Agt_Code, no, OUTPUT LC_AgentName).
      RUN lib\GetCYDes.p (B-COMBRD.Cur_Code, no, OUTPUT LC_Work).
      ASSIGN LC_BrdCur = ENTRY(1,LC_Work)
             LC_SelAgt = B-COMBRD.Agt_Code
             Bn_PrintOneBord:SENSITIVE = yes.
      DISPLAY LC_AgentName LC_BrdCur
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE LC_AgentName LC_BrdCur
        IN FRAME MAIN-FRAME.
      ASSIGN Bn_PrintOneBord:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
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
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN lib\CanDoIt.p  ("COMBRD", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Program!"
         VIEW-AS ALERT-BOX WARNING.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   RUN lib\CanDoIt.p  ("COMBRD", "GENERATE", OUTPUT LL_GenAcc).   
   RUN GetCurrentMonth.
   
   ASSIGN LI_User     = GI_UserNo
          LC_UserID   = GC_UserID
          LD_Today    = TODAY
          LC_CoName   = CAPS(GC_CoName)
          LC_Station  = GC_Station
          LC_UserDir  = GC_Dir 
          LC_RepName  = LC_UserDir + {&REP_TEMP}
          LC_RepDate  = STRING(TODAY, "99/99/9999")
          LC_RepTime  = STRING(TIME, "HH:MM")
          LC_Fill     = FILL("-", 130)
          LI_Printed  = 0.

   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   ASSIGN LC_CCurCode = SYSENV.Budget_Cur
          LI_CCur     = INTEGER(SYSENV.Budget_Cur).

   RUN lib\GetParam.p ("_SYSTEM.INI", "_EOM-STATION", OUTPUT LC_Work).
    IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
   ASSIGN LI_EOMStNo = INTEGER(LC_Work).
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
    IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
   ASSIGN LC_FilesLoc = LC_FilesLoc + "\acc\eom\".
   RUN lib\GetParam.p ("_SYSTEM.INI", "TAX-ON-COMMIS",  OUTPUT LC_Work).
    IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
   ASSIGN LD_TaxRate = DECIMAL(LC_Work)
          LI_Month   = PI_Month
          LI_Year  = PI_Year
          LL_Started = no
          LL_Generate = yes
          LI_BordNo   = 0
          LC_Types = "Commission..........,Introducer Com......,Overriding Com......," +
                     "Adjustments (*) ....,Refund Tax/Stamps...,Discount............," +
                     "Advance/Commission.."
          LC_Month = ENTRY(PI_Month,{incl\Months.i})
          LC_BordName = CAPS(LC_Month) + " " + STRING(PI_YEAR)
          LD_Date  = DATE(PI_Month,1,PI_Year)
          PD_BrdDate = (LI_Year * 100) + PI_Month
          LC_BrdDate = STRING(LI_Year,"9999") + STRING(PI_Month,"99").
   RUN lib\LastDay.p (LD_Date, OUTPUT LI_Work).
   ASSIGN LD_DueDate = DATE(PI_Month, LI_Work, PI_Year)
          LC_Months = {incl\Months.i}
          CB_Months:LIST-ITEMS = LC_Months
          CB_Months = ENTRY(PI_Month, LC_Months)
          LL_Work = GL_Develop
          GL_Develop = yes.
/**************/
LC_AgtType = "".
for each CODES WHERE CODES.Tbl_Name = "agent type"  NO-LOCK .
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Missing agent type Record"
         VIEW-AS ALERT-BOX ERROR.
   END.
   CB_Type:LIST-ITEMS = CB_Type:LIST-ITEMS +  "," + CODES.Code + "|" + TRIM(CODES.Eng_Full).
END.

/**************/          
   FOR EACH CURRENCY NO-LOCK:
       ASSIGN LI_Work        = INTEGER(CURRENCY.Cur_Code)
              LC_CYCodes[LI_Work] = CURRENCY.Cur_Short
              LI_RoundTo[LI_Work] = CURRENCY.Nbr_Dec.
       RUN lib\GetCYRat.p (LD_DueDate, CURRENCY.Cur_Code, OUTPUT LD_CYRates[LI_Work]).
   END.
   GL_Develop = LL_Work.
   
   FIND LAST COMBRD USE-INDEX COMBRD NO-LOCK NO-ERROR.
   IF AVAILABLE COMBRD THEN
      LI_BordNo = COMBRD.BordSerNo.
   RUN SetFrame.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTempTables MAIN-FRAME 
PROCEDURE CleanTempTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FOR EACH b-com:
    DELETE b-com.
END.
FOR EACH b-combrd:
    DELETE b-combrd.
END.
FOR EACH L-combrd:
    DELETE L-combrd.
END.
FOR EACH b-comgen:
    DELETE b-comgen.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ControlDocuments MAIN-FRAME 
PROCEDURE ControlDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_LCTotal     AS DEC  NO-UNDO.
DEF VAR LD_CCTotal     AS DEC  NO-UNDO.

FOR EACH T-GLDOCHDR NO-LOCK,
    EACH T-GLDOCDET
    BREAK BY T-GLDOCDET.Fiscal_Year
          BY T-GLDOCDET.Station_No 
          BY T-GLDOCDET.Doc_No:
    IF FIRST-OF(T-GLDOCDET.Doc_No) THEN DO:
       ASSIGN LD_LCTotal = 0
              LD_CCTotal = 0.
    END.
    ASSIGN LD_LCTotal = LD_LCTotal + T-GLDOCDET.LC_Amount
           LD_CCTotal = LD_CCTotal + T-GLDOCDET.CC_Amount.
    IF LAST-OF(T-GLDOCDET.Doc_No) THEN DO:
       IF LD_CCTotal <> 0 THEN DO:
          ASSIGN T-GLDOCDET.CC_Amount = T-GLDOCDET.CC_Amount - LD_CCTotal.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyDocument MAIN-FRAME 
PROCEDURE CopyDocument :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-GLDOCHDR NO-LOCK:
    CREATE GLDOCHDR.
    BUFFER-COPY T-GLDOCHDR
             TO   GLDOCHDR.
    ASSIGN LR_HdrRecID = RECID(GLDOCHDR).
    FOR EACH T-GLDOCDET OF T-GLDOCHDR NO-LOCK:
        CREATE   GLDOCDET.
        BUFFER-COPY T-GLDOCDET
                 TO   GLDOCDET.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDetail MAIN-FRAME 
PROCEDURE CreateDocDetail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER    XL_Third_Party    AS LOG    NO-UNDO.
DEF INPUT PARAMETER    XI_PIN            AS INT    NO-UNDO.
DEF INPUT PARAMETER    XI_PIN_Seq        AS INT    NO-UNDO.
DEF INPUT PARAMETER    XC_GL_No          AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XC_Libelle        AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XC_Cur_Code       AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XFC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XLC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XOC_Amount        AS DEC    NO-UNDO.

DEF VAR LD_CCAmount    AS DEC     NO-UNDO.

ASSIGN LC_OPCurCode = "01".

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":

   /* Compute Control C/Y Amount */
   IF LC_CCurCode = LC_OPCurCode THEN
      ASSIGN LD_CCAmount = (IF XFC_Amount < 0 THEN - XOC_Amount ELSE XOC_Amount).
   ELSE
      IF LC_CCurCode = XC_Cur_Code THEN 
         ASSIGN LD_CCAmount = (IF XFC_Amount < 0 THEN - XOC_Amount ELSE XOC_Amount).
      ELSE
         ASSIGN LD_CCAmount = ROUND(XLC_Amount / LD_CYRates[LI_CCur],
                                    LI_RoundTo[LI_CCur]).
   /* MESSAGE "Libelle:" XC_Libelle SKIP(1)
           "ýLC:" XLC_Amount SKIP
           "FC:" XFC_Amount SKIP
           "OC:" XOC_Amount SKIP
           LI_CCur "R:" LD_CYRates[LI_CCur] SKIP
           LD_CCAmount. */
   CREATE T-GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          T-GLDOCDET.Fiscal_Year = GC_Fiscal
          T-GLDOCDET.Station_No  = LI_EOMStNo       /* INTEGER(GC_Station) */
          T-GLDOCDET.Doc_No      = LI_Doc_No
          T-GLDOCDET.Doc_Seq     = LI_DocDetail
          T-GLDOCDET.Doc_Date    = LD_DueDate
          T-GLDOCDET.Third_Party = XL_Third_Party
          T-GLDOCDET.PIN         = XI_PIN
          T-GLDOCDET.PIN_Seq     = XI_PIN_Seq
          T-GLDOCDET.GL_No       = XC_GL_No
          T-GLDOCDET.Cur_Code    = "01"
          T-GLDOCDET.Doc_Libelle = XC_Libelle
          T-GLDOCDET.Org_Cur     = XC_Cur_Code
          T-GLDOCDET.OC_Amount   = XOC_Amount
          T-GLDOCDET.FC_Amount   = XFC_Amount
          T-GLDOCDET.LC_Amount   = XLC_Amount
          T-GLDOCDET.CC_Amount   = LD_CCAmount
          T-GLDOCDET.Anl_Status  = ""
          T-GLDOCDET.Formula_ID  = "".
   IF XLC_Amount < 0 THEN
      ASSIGN LD_TotDBLC = LD_TotDBLC - XLC_Amount.
   ELSE
      ASSIGN LD_TotCRLC = LD_TotCRLC + XLC_Amount.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocHdr MAIN-FRAME 
PROCEDURE CreateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DOC-COMMIT:
DO TRANSACTION
   ON ERROR UNDO DOC-COMMIT, RETURN "ERROR"
   ON STOP  UNDO DOC-COMMIT, RETURN "ERROR"
   ON QUIT  UNDO DOC-COMMIT, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                        AND GLDOCHDR.Station_No  = LI_EOMStNo  /* INTEGER(GC_Station) */
                         NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR
      THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
      ELSE LI_Doc_No = 1.

   /* Create G/L Document */
   CREATE T-GLDOCHDR.
   ASSIGN T-GLDOCHDR.Fiscal_Year  = GC_Fiscal
          T-GLDOCHDR.Station_No   = LI_EOMStNo      /* INTEGER(GC_Station) */
          T-GLDOCHDR.Doc_No       = LI_Doc_No
          T-GLDOCHDR.Doc_Date     = LD_DueDate
          T-GLDOCHDR.Doc_Source   = "CB"       /* Commissions Generation */
          T-GLDOCHDR.Doc_Desc     = "Commissions Bordereaux end " + LC_Month + "/" + STRING(LI_Year,"9999")
          T-GLDOCHDR.LC_Credit    = 0
          T-GLDOCHDR.LC_Debit     = 0
          T-GLDOCHDR.Link_Type    = ""
          T-GLDOCHDR.Link_Refer   = ""
          T-GLDOCHDR.Nbr_Details  = 0
          T-GLDOCHDR.User_No      = GI_UserNo
          T-GLDOCHDR.Balanced     = no
          T-GLDOCHDR.Posted       = no
          T-GLDOCHDR.Reversed     = no
          LI_DocDetail          = 0
          LD_TotDBLC            = 0
          LD_TotCRLC            = 0.

END.   /* TRANSACTION */
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTempFiles MAIN-FRAME 
PROCEDURE CreateTempFiles :
/*------------------------------------------------------------------------------
  Purpose: Create temporary files
------------------------------------------------------------------------------*/
DEF VAR iNbr    AS INT   NO-UNDO.
DEF VAR lSkip   AS LOG   NO-UNDO.

LL_Error = no.
FOR EACH comfile WHERE comfile.comvalue = PD_BrdDate NO-LOCK
    BREAK BY comfile.agt_code 
          BY comfile.cur_code:

    IF first-of(comfile.agt_code) or
       first-of(comfile.cur_code) then do:
       run lib\GetCYRat.p (TODAY, comfile.cur_code, OUTPUT LD_CurRate).
       FIND AGENTS WHERE comfile.agt_code = AGENTS.AGT_CODE no-lock no-error.
       IF NOT AVAILABLE AGENTS THEN
          lSkip = yes.
       ELSE
          lSkip = (AGENTS.Agt_Bord = no).
       ASSIGN LC_Agent = comfile.agt_code
              REP-MSG1 = "Computing Commission of: " + comfile.agt_code
              REP-MSG2 = ""
              ld_totfc = 0
              ld_totlc = 0
              iNbr     = 0.
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.
    END.
    
    IF NOT lSkip THEN DO:
       ASSIGN i = integer(COMFILE.RecType) + 1
           iNbr = iNbr + 1
           lc_rectype = entry(i, lc_types)
           ld_totfc [i] = ld_totfc [i] + comfile.FC_ComAmt 
           ld_totlc [i] = ld_totlc [i] + comfile.LC_ComAmt.
    
       CREATE B-COM.
       ASSIGN b-com.agt_code    = comfile.agt_code
           b-com.cur_code    = comfile.cur_code
           b-com.brd_code    = (IF agents.Borderau_Agt = "" THEN comfile.agt_code ELSE agents.Borderau_Agt)
           b-com.comserno    = comfile.Comserno
           b-com.recType     = comfile.rectype
           b-com.SrcAgt      = comfile.SrcAgt
           b-com.Rate        = comfile.appliedRate
           b-com.ComRate     = comfile.ComRate
           b-com.OvrRate     = comfile.OvrRate
           b-com.IntRate     = comfile.IntRate
           b-com.FC_comamt   = comfile.FC_Comamt
           b-com.LC_comamt   = comfile.LC_Comamt
           b-com.FC_discount = comfile.FC_discount
           b-com.LC_discount = comfile.LC_discount
           b-com.Polyear     = comfile.PolYear + 1
           b-com.PolDuration = comfile.PolDuration
           b-com.PolHolder   = "_" + lc_rectype
           B-com.PolInception = ?
           B-com.Agt_type    = AGENTS.Agt_Type.
       IF i < 4 THEN DO:
          ASSIGN ld_totfc [6] = ld_totfc [6] + comfile.FC_Discount
                 ld_totlc [6] = ld_totlc [6] + comfile.LC_Discount.
              
          FIND SUBFYL WHERE SUBFYL.Sub_SerNo = COMFILE.ComSerNo NO-LOCK NO-ERROR.
          FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
          IF AVAILABLE POLCOM THEN
             b-com.PolInception = POLCOM.Inception.
          IF AVAILABLE SUBFYL THEN DO:
             RUN UpdateComGen.
             IF SUBFYL.Src_of_Bus > "0" THEN
                RUN lib\GetPName.p (POLCOM.INSPIN, no, OUTPUT LC_PHName).
             ELSE DO:
                FIND PERSONS WHERE PERSONS.PIN = SUBFYL.PIN NO-LOCK NO-ERROR.
                IF AVAILABLE PERSONS THEN DO:
                   IF INDEX("MF", PERSONS.Gender) > 0 THEN
                      LC_PHName = PERSONS.Family + ", " + PERSONS.FirstName + " " + PERSONS.Father.
                   ELSE
                      LC_PHName = PERSONS.FirstName.
                END.
                ELSE DO:
                   LC_PHName = "PIN: " + TRIM(STRING(SUBFYL.PIN,">>>>>>>9")) + " Not Found!".
                END.
             END.
             assign b-com.product     = SUBFYL.product
                    b-com.policy_no   = SUBFYL.Policy_No
                    b-com.PolHolder   = LC_PHName
                    b-com.int_code    = SUBFYL.IntrodAgt
                    b-com.FC_netprm   = SUBFYL.FC_Net
                    b-com.PayFrq      = SUBFYL.Pay_Frq
                    b-com.Inception   = SUBFYL.Inception.
                 
             IF SUBFYL.Endors_No <> 0 THEN DO:
                ASSIGN B-COM.Endref = "End# " + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>9")).
             END.   
             IF SUBFYL.Src_of_Bus > "0" THEN 
                ASSIGN B-COM.Endref = TRIM(B-COM.Endref + " Ref:" + TRIM(POLCOM.AB_Ref)).
             IF b-com.IntRate > 0 AND b-com.agt_code = b-com.SrcAgt THEN 
                ASSIGN B-COM.Endref = TRIM(B-COM.Endref + " Intr. " + b-com.int_code + "(" + 
                       STRING(b-com.IntRate,">>9.99%") + ")").
             IF b-com.agt_code <> b-com.SrcAgt THEN
                ASSIGN B-COM.Endref = TRIM(B-COM.Endref + " (Src: " + b-com.SrcAgt + ")").
             IF b-com.Rate <> b-com.comRate THEN
                ASSIGN B-COM.Endref = TRIM(B-COM.Endref + " Org.Rate " + STRING(b-com.IntRate,">>9.99%") + ")").
          END.
       END.
       ELSE DO:
          IF i = 5 THEN DO:
             FIND SUBFYL WHERE SUBFYL.Sub_SerNo = COMFILE.ComSerNo NO-LOCK NO-ERROR.
             IF AVAILABLE SUBFYL THEN DO:
                IF SUBFYL.Src_of_Bus > "0" THEN
                   RUN lib\GetPName.p (POLCOM.INSPIN, no, OUTPUT LC_PHName).
                ELSE DO:
                   FIND PERSONS WHERE PERSONS.PIN = SUBFYL.PIN NO-LOCK NO-ERROR.
                   IF AVAILABLE PERSONS THEN DO:
                      IF INDEX("MF", PERSONS.Gender) > 0 THEN
                         LC_PHName = PERSONS.Family + ", " + PERSONS.FirstName + " " + PERSONS.Father.
                      ELSE
                         LC_PHName = PERSONS.FirstName.
                   END.
                   ELSE DO:
                      LC_PHName = "PIN: " + TRIM(STRING(SUBFYL.PIN,">>>>>>>9")) + " Not Found!".
                   END.
                END.
                assign b-com.product     = SUBFYL.product
                       b-com.policy_no   = SUBFYL.Policy_No
                       b-com.int_code    = SUBFYL.IntrodAgt
                       b-com.PayFrq      = SUBFYL.Pay_Frq
                       b-com.Inception   = SUBFYL.Inception.
                IF SUBFYL.Endors_No <> 0 THEN DO:
                   ASSIGN B-COM.Endref = "End# " + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>9")).
                END.   
                IF SUBFYL.Src_of_Bus > "0" THEN 
                   ASSIGN B-COM.Endref = TRIM(B-COM.Endref + " Ref:" + TRIM(POLCOM.AB_Ref)).
             END.
          END.
          RUN UpdateComGen1.
       END.
    END.
    ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) +
                          ">".
    DISPLAY REP-MSG2
       WITH FRAME MAIN-FRAME.

    IF last-of(comfile.agt_code) or
       last-of(comfile.cur_code) then do:
       IF iNbr > 0 AND
          NOT lSkip THEN DO:
          CREATE b-combrd.
          ASSIGN li_BordNo                 = li_BordNo + 1
              b-COMBRD.Agt_Code         = COMFILE.Agt_Code
              b-COMBRD.BordSerNo        = li_BordNo
              b-COMBRD.BrdDate          = PD_BrdDate
              b-COMBRD.BrdStatus        = "G"
              b-COMBRD.Cur_Code         = COMFILE.Cur_Code
              iRound                    = LI_RoundTo[INTEGER(COMFILE.Cur_Code)]
              b-COMBRD.FC_TotCom        = ld_totfc[1] + ld_totfc[2] + ld_totfc[3]
              b-COMBRD.FC_Adjustment    = ld_totfc[4]
              b-COMBRD.FC_StpTax        = ld_totfc[5]
              b-COMBRD.FC_Discount      = ld_totfc[6]
              b-COMBRD.FC_Advance       = ld_totfc[7]
              LD_Taxable                = b-COMBRD.FC_TotCom + b-COMBRD.FC_Adjustment +
                                          b-COMBRD.FC_Discount
              b-COMBRD.FC_Tax           = (IF AGENTS.Agt_Tax AND (LD_Taxable > 0)
                                              THEN ROUND(LD_Taxable * LD_TaxRate / 100 * -1, iRound) 
                                              ELSE 0)              
              b-COMBRD.FC_Net           = ld_Taxable + b-COMBRD.FC_Tax + 
                                          b-COMBRD.FC_StpTax + b-COMBRD.FC_Advance
              b-COMBRD.LC_Net           = (IF COMFILE.Cur_Code = "01"
                                              THEN b-COMBRD.FC_Net
                                              ELSE ROUND(b-COMBRD.FC_Net * LD_CurRate, iRound))
              b-COMBRD.Agt_Type         = AGENTS.Agt_Type.                                
          CREATE L-COMBRD.
          ASSIGN L-COMBRD.Agt_Code      = COMFILE.Agt_Code
              L-COMBRD.BordSerNo        = li_BordNo
              L-COMBRD.BrdDate          = PD_BrdDate
              L-COMBRD.BrdStatus        = "G"
              L-COMBRD.Cur_Code         = COMFILE.Cur_Code
              L-COMBRD.FC_TotCom        = ld_totlc[1] + ld_totlc[2] + ld_totlc[3]
              L-COMBRD.FC_Adjustment    = ld_totlc[4]
              L-COMBRD.FC_StpTax        = ld_totlc[5]
              L-COMBRD.FC_Discount      = ld_totlc[6]
              L-COMBRD.FC_Advance       = ld_totlc[7]
              LD_Taxable                = L-COMBRD.FC_TotCom + L-COMBRD.FC_Adjustment +
                                          L-COMBRD.FC_Discount
              L-COMBRD.FC_Tax           = (IF AGENTS.Agt_Tax AND (LD_Taxable > 0)
                                              THEN ROUND(LD_Taxable * LD_TaxRate / 100 * -1, iRound) 
                                              ELSE 0)              
              L-COMBRD.FC_Net           = ld_Taxable + L-COMBRD.FC_Tax + 
                                          L-COMBRD.FC_StpTax + L-COMBRD.FC_Advance
              L-COMBRD.LC_Net           = L-COMBRD.FC_Net
              B-COMBRD.LC_Net           = L-COMBRD.FC_Net.
       END.
    END.
end.
IF LL_Error THEN RETURN "ERROR".
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateUnpaid MAIN-FRAME 
PROCEDURE CreateUnpaid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_DuePIN       AS INT  NO-UNDO.
DEF VAR LC_DueAgt       AS CHAR NO-UNDO.
DEF VAR LC_OrgAgt       AS CHAR NO-UNDO.

UNPAID-COMMIT:
DO TRANSACTION
   ON ERROR UNDO UNPAID-COMMIT, RETURN "ERROR"
   ON STOP  UNDO UNPAID-COMMIT, RETURN "ERROR"
   ON QUIT  UNDO UNPAID-COMMIT, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   ASSIGN LC_OrgAgt = "".
   FIND B-AGENTS WHERE B-AGENTS.Agt_Code = B-COMBRD.Agt_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-AGENTS THEN DO:
      MESSAGE "Could not find Agent:" B-COMBRD.Agt_Code SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      UNDO UNPAID-COMMIT, RETURN "NO-AGENT".
   END.
   IF B-AGENTS.Borderau_Agt <> "" THEN DO:
      ASSIGN LC_OrgAgt = "." + B-COMBRD.Agt_Code
             LC_DueAgt = B-AGENTS.Borderau_Agt.
      FIND B-AGENTS WHERE B-AGENTS.Agt_Code = LC_DueAgt NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-AGENTS THEN DO:
         MESSAGE "Could not find Refering Agent:" LC_DueAgt SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         UNDO UNPAID-COMMIT, RETURN "NO-REF-AGT".
      END.
   END.
   ASSIGN LI_DuePIN = B-AGENTS.PIN
          LC_DueAgt = B-AGENTS.Agt_Code.

   CREATE T-UNPAID.
   ASSIGN T-UNPAID.ReferCode     = "COM#"
          T-UNPAID.SerialNo      = B-COMBRD.BordSerNo
          T-UNPAID.Cur_Code      = B-COMBRD.Cur_Code
          T-UNPAID.DueDate       = LD_DueDate
          T-UNPAID.PIN           = LI_DuePIN
          T-UNPAID.Prm_Status    = (IF B-COMBRD.FC_Net = 0 THEN "P" ELSE "U")
          T-UNPAID.TotalFC       = - B-COMBRD.FC_Net
          T-UNPAID.TotalLC       = - B-COMBRD.LC_Net
          T-UNPAID.PINSeq        = 0
          T-UNPAID.ReferNo       = 0
          T-UNPAID.Product       = ""
          T-UNPAID.Policy_No     = 0
          T-UNPAID.Agt_Code      = LC_DueAgt
          T-UNPAID.CollectorCode = ""
          T-UNPAID.Col_Code      = LC_OrgAgt
          T-UNPAID.AddDiscountFC = 0
          T-UNPAID.AddDiscountLC = 0
          T-UNPAID.DiffXchng     = 0
          T-UNPAID.Discount      = 0.
   IF T-UNPAID.Prm_Status = "P" THEN DO:
          ASSIGN T-UNPAID.PaidDate = LD_DueDate
                 T-UNPAID.PaidLC   = T-UNPAID.TotalLC.
   END.       
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LI_Year LD_Today CB_Months CB_Type LC_UserID LC_Station 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Cancel LI_Year CB_Months CB_Type MAIN-BRW Bn_Compute 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportComFile MAIN-FRAME 
PROCEDURE ExportComFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
LC_FileName = LC_FilesLoc + "CF" + LC_BrdDate + ".d".
DO WITH FRAME MAIN-FRAME:
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName).
   for each b-com no-lock:
       export STREAM R-STREAM b-com.
   end.
   OUTPUT STREAM R-STREAM CLOSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCurrentMonth MAIN-FRAME 
PROCEDURE GetCurrentMonth :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                AND CODES.Code     = "COMMISSIONS" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Missing Semaphore Record"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   ASSIGN SEMA-RECID = RECID(CODES)
          PI_Month = INTEGER(ENTRY(1,CODES.Eng_Full, "/")) + 
                     (IF TRIM(CODES.Arb_Full) = "" THEN 1 ELSE 0)
          PI_Year  = INTEGER(ENTRY(2,CODES.Eng_Full, "/")).
   IF PI_Month = 13 THEN
      ASSIGN PI_Month = 1
             PI_Year  = PI_Year + 1.
   ASSIGN PI_LastMonth = (PI_Year * 100) + PI_Month.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadComFile MAIN-FRAME 
PROCEDURE LoadComFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LC_FileName = LC_FilesLoc + "CF" + LC_BrdDate + ".d"
       REP-MSG1 = "Loading file, Please wait..."
       REP-MSG2 = "".
IF SEARCH(LC_FileName) = ? THEN DO:
   MESSAGE "Could not find file:" LC_FileName SKIP(1)
           "       Operation Aborted!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
DISPLAY REP-MSG1
        REP-MSG2
   WITH FRAME MAIN-FRAME.

DO WITH FRAME MAIN-FRAME:
   INPUT STREAM R-STREAM FROM VALUE(LC_FileName).
   REPEAT:
      CREATE b-com.
      IMPORT STREAM R-STREAM b-com.
      IF GC_CoDir = "SNA" AND
         b-com.PolInception = ? AND
         b-com.Product <> "" AND
         b-com.Policy_No > 0 THEN DO:
         FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "1"
                             AND POLCOM.Product  = b-com.Product
                             AND POLCOM.Policy_No = b-com.Policy_No NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM THEN
            b-com.PolInception = POLCOM.Inception.
      END.
   END.
   INPUT STREAM R-STREAM CLOSE.
   FOR EACH B-COM WHERE B-COM.Agt_Code = "":
       DELETE B-COM.
   END.

   FOR EACH COMBRD WHERE COMBRD.BrdDate = PD_BrdDate NO-LOCK:
       CREATE B-COMBRD.
       BUFFER-COPY   COMBRD
                TO B-COMBRD.
   END.
   OPEN QUERY MAIN-BRW
          FOR EACH B-COMBRD NO-LOCK.
   ASSIGN REP-MSG1 = "File Successfully Loaded.".

   DISPLAY REP-MSG1 MAIN-BRW
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintBordereau MAIN-FRAME 
PROCEDURE PrintBordereau :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
IF LC_FromAgt = "" THEN
   LC_FileName = LC_FilesLoc + "CB" + LC_BrdDate + ".PRN".
ELSE
   LC_FileName = LC_UserDir  + "CB-Agent.PRN".

OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE 88.
ASSIGN LI_PAGE = 1.
FOR EACH b-com WHERE b-com.brd_code >= LC_FromAgt
                 AND b-com.brd_code <= LC_ToAgt no-lock
    BREAK BY b-com.brd_code
          BY b-com.cur_code
          BY b-com.agt_code :

    IF first-of(b-com.brd_code) or
       first-of(b-com.cur_code) or 
       first-of(b-com.agt_code) then do:
       
    /* header and initialisation */
       RUN lib\GetAName.p (B-com.brd_code, no, OUTPUT LC_AgtName).
       FIND B-AGENTS WHERE B-AGENTS.Agt_Code = B-com.brd_code NO-LOCK NO-ERROR.
       IF AVAILABLE B-AGENTS THEN
          LC_AgtName = LC_AgtName + " (" + TRIM(STRING(B-AGENTS.PIN,">>>>>>>9")) + ")".
       RUN lib\GetCYDes.p (B-com.cur_code, no, OUTPUT LC_Work).
 
       IF B-COM.agt_code <> B-com.brd_code THEN do:
          RUN lib\GetAName.p (B-com.agt_code, no, OUTPUT LC_INTName).
          assign lc_intname = "
          
          Introducer:  " + B-com.agt_code + " - " + lc_intname.
          end.
       ELSE
          ASSIGN LC_INTName = "".   

       ASSIGN LC_Cur     = B-com.cur_code
              LC_CurDesc = ENTRY(1, LC_Work)
              LC_CurDes4 = ENTRY(2, LC_Work).
       
       IF FIRST-OF(b-com.agt_code) THEN DO:
          /* PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME EMPTY. */
          ASSIGN LI_Page = /* LI_Page + */ 1
                 REP-MSG1 = "Printing Bordereau for Agent: " + b-com.agt_code
                 REP-MSG2 = "".
          DISPLAY REP-MSG1
                  REP-MSG2
             WITH FRAME MAIN-FRAME.
       END.   

       FIND B-COMBRD WHERE B-COMBRD.AGT_CODE = B-com.agt_code 
                       AND B-COMBRD.Cur_Code = B-com.Cur_Code NO-LOCK NO-ERROR.
       ASSIGN LC_Agent   = B-com.brd_code
              ld_totfc   = 0
              ld_totlc   = 0
              LC_Continu = ""
              LC_REF     = TRIM(LC_AGENT) + "/" + TRIM(STRING(B-COMBRD.BordSerNo ,">>>>>>>>9")) + "." +
                           STRING(PD_BrdDate, "999999") .
       PAGE STREAM R-STREAM.
       /* VIEW STREAM R-STREAM FRAME EMPTY. */
       DISPLAY STREAM R-STREAM
               LC_CoName  LC_RepDate LC_BordName LI_PAGE    LC_agent
               LC_AGTNAME LC_REF     LC_CurDesc  LC_INTNAME LC_CONTINU
          WITH FRAME REP-HEADER NO-LABELS NO-BOX USE-TEXT STREAM-IO.
    END.
    
    /* details */
    ASSIGN LC_PHNAME = (IF SUBSTR(B-COM.POLHOLDER,1,1) = "_" 
                           THEN ("- " + SUBSTR(B-COM.POLHOLDER,2))
                           ELSE B-COM.POLHOLDER)
           LC_ENDOR  = B-COM.ENDREF
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) +
                          ">".
    DISPLAY REP-MSG2
       WITH FRAME MAIN-FRAME.

    IF B-COM.PRODUCT <> "" THEN
       ASSIGN LC_POLICY = B-COM.PRODUCT + "/" + TRIM(STRING(B-COM.POLICY_NO,">>>>>>>>>>9")).
    ELSE
       ASSIGN LC_POLICY = "".
    
    IF B-COM.POLYEAR < 1 THEN 
       ASSIGN LC_YEAR = "". 
    ELSE DO:
       IF B-COM.POLYEAR > B-COM.POLDURATION OR
          B-COM.POLDURATION = 1 THEN
          ASSIGN LC_YEAR = "".
       ELSE
          ASSIGN LC_YEAR = STRING(B-COM.POLYEAR,">9") + "/" + TRIM(STRING(B-COM.POLDURATION,">9")).
    END.
    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       PAGE STREAM R-STREAM.
       ASSIGN LC_CONTINU = "Continued..."
              LI_PAGE    = LI_PAGE + 1.
       DISPLAY STREAM R-STREAM
               LC_CoName  LC_RepDate LC_BordName LI_PAGE    LC_agent
               LC_AGTNAME LC_REF     LC_CurDesc  LC_INTNAME LC_CONTINU
          WITH FRAME REP-HEADER NO-LABELS NO-BOX USE-TEXT STREAM-IO.
       /* DOWN STREAM R-STREAM WITH FRAME REP-HEADER. */
    END.     
    DISPLAY STREAM R-STREAM
            LC_PHNAME LC_POLICY 
            B-COM.PolInception WHEN B-COM.PolInception <> ?
            LC_ENDOR  B-COM.PayFrq B-COM.Inception LC_YEAR
            B-COM.FC_netprm    WHEN B-COM.FC_netprm <> 0 
            B-COM.FC_Discount  WHEN B-COM.FC_Discount <> 0
            B-COM.Rate         WHEN B-COM.RATE <> 0 
            B-COM.FC_comamt  
       WITH FRAME REP-DETAIL.  
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
       
    ASSIGN i = integer(B-COM.RecType) + 1
           ld_totfc [i] = ld_totfc [i] + B-com.FC_ComAmt
           ld_totlc [i] = ld_totlc [i] + B-com.LC_ComAmt.
           
    IF i < 4 THEN DO:
       ASSIGN ld_totfc [6] = ld_totfc [6] + B-Com.FC_Discount
              ld_totlc [6] = ld_totlc [6] + B-Com.LC_Discount.
    END.
    
    IF LAST-OF(b-com.brd_code) OR
       LAST-OF(b-com.cur_code) OR
       LAST-OF(b-com.agt_code) THEN DO:
       
       FIND AGENTS where agents.agt_code = LC_Agent no-lock no-error.
          RUN lib\GetCYRat.p (LD_DueDate, LC_Cur, OUTPUT LD_CurRate).
          ASSIGN iRound      = LI_RoundTo[INTEGER(LC_Cur)]
                 ld_totfc[1] = Ld_totfc[1] + ld_totfc[2] + ld_totfc[3] 
                 ld_totlc[1] = Ld_totlc[1] + ld_totlc[2] + ld_totlc[3] 
                 LD_Taxable  = ld_totfc[1] + ld_totfc [4] + ld_totfc[6]
                 LD_TaxabLC  = ld_totlc[1] + ld_totlc [4] + ld_totlc[6]
                 LD_Tax      = (IF AGENTS.Agt_Tax AND (LD_Taxable > 0)
                                   THEN ROUND(LD_Taxable * LD_TaxRate / 100 * -1, iRound)
                                   ELSE 0)
                 LD_TaxLC    = (IF AGENTS.Agt_Tax AND (LD_TaxabLC > 0)
                                   THEN ROUND(LD_TaxabLC * LD_TaxRate / 100 * -1, iRound)
                                   ELSE 0)
                 LD_Net      = ld_Taxable + LD_Tax   + ld_totfc[5] + ld_totfc[7]
                 LD_Local    = ld_TaxabLC + LD_TaxLC + ld_totlc[5] + ld_totlc[7].

          DISPLAY STREAM R-STREAM
              LC_Curdes4 WITH FRAME REP-SUMLINE.

          ASSIGN LC_String    = "  Commission.............."     LD_VALUE     = LD_TOTFC[1]
                 LC_REMARKS   = "".
          DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
          DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.
          IF ld_TOTFC[4] <> 0 THEN DO:
             ASSIGN LC_String    = "+ Adjustment.............."  LD_VALUE     = LD_TOTFC[4].
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          
          IF ld_TOTFC[6] <> 0 THEN DO:
             ASSIGN LC_String    = "- Discount................"  LD_VALUE     = LD_TOTFC[6].
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          
          IF ld_Tax <> 0 THEN DO:
             ASSIGN LC_String    = "= Taxable Amount.........."  LD_VALUE     = LD_TAXABLE.
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.
             ASSIGN LC_String    = "- Tax (" + STRING(LD_TAXRATE, ">9.99%") + ")............"
                    LD_VALUE     = LD_TAX.
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.             
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[7] <> 0 THEN DO:
             ASSIGN LC_String    = "- Advance on Commission..."  LD_VALUE     = LD_TOTFC[7].
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[5] <> 0 THEN DO:
             ASSIGN LC_String    = "- Stp/Tax Refund.........."  LD_VALUE     = LD_TOTFC[5].
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          ASSIGN LC_String    = "= N e t   D u e..........."     LD_VALUE     = LD_Net
                 LC_REMARKS   = "".
          IF lc_cur <> "01" THEN        
             ASSIGN LC_REMARKS   = "(C/V in " + lc_loccur + " " + TRIM(STRING(ld_local,"->>>,>>>,>>9.99")) + ")".
          DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
          DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.          
    END.
END.

OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintBordOne MAIN-FRAME 
PROCEDURE PrintBordOne :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
Assign LC_loccur = LC_CYCodes[1]
       lc_agent  = "".

/* Output STREAM R-STREAM to LC_REPNAME.   */
IF LC_FromAgt = "" THEN DO:
   LC_FileName = LC_FilesLoc + "CA" + LC_BrdDate + ".PRN".
   output STREAM R-STREAM to VALUE(LC_FileName) PAGED PAGE-SIZE 88.
END.
ELSE DO:
   LC_FileName = LC_UserDir  + "CB-Agent.PRN".
   output STREAM R-STREAM to VALUE(LC_FileName) PAGED PAGE-SIZE 88 APPEND.
END.
FOR EACH b-com where b-com.agt_code >= LC_FromAgt
                 and b-com.agt_code <= LC_ToAgt no-lock
    BREAK BY b-com.agt_code
          BY b-com.cur_code
          BY b-com.int_code :

    IF first-of(b-com.agt_code) or
       first-of(b-com.cur_code) or 
       first-of(b-com.int_code) then do:
       
    /* header and initialisation */
       RUN lib\GetAName.p (B-com.agt_code, no, OUTPUT LC_AgtName).
       FIND B-AGENTS WHERE B-AGENTS.Agt_Code = B-com.agt_code NO-LOCK NO-ERROR.
       IF AVAILABLE B-AGENTS THEN DO:
          LC_AgtName = LC_AgtName + " (" + TRIM(STRING(B-AGENTS.PIN,">>>>>>>9")) + ")".
       END.
       IF B-COM.INT_CODE <> "" THEN do:
          RUN lib\GetAName.p (B-com.int_code, no, OUTPUT LC_INTName).
          assign lc_intname = "Introducer:  " + B-com.int_code + " - " + lc_intname.
          end.
       ELSE
          ASSIGN LC_INTName = "".   

       RUN lib\GetCYDes.p (B-com.cur_code, no, OUTPUT LC_Work).
       ASSIGN LC_Cur     = B-com.cur_code
              LC_CurDesc = ENTRY(1, LC_Work)
              LC_CurDes4 = ENTRY(2, LC_Work).
       
       IF FIRST-OF(b-com.agt_code) THEN DO:
          /* PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME EMPTY. */
          ASSIGN LI_Page = /* LI_Page + */ 0
                 REP-MSG1 = "Printing Bordereau 2 for Agent: " + b-com.agt_code
                 REP-MSG2 = "".
          DISPLAY REP-MSG1
                  REP-MSG2
             WITH FRAME MAIN-FRAME.
       END.   
       
       FIND B-COMBRD WHERE B-COMBRD.AGT_CODE = B-com.agt_code 
                       AND B-COMBRD.Cur_Code = B-com.Cur_Code NO-LOCK NO-ERROR.
       ASSIGN LC_Agent = B-com.agt_code
              LI_Page  = LI_Page + 1
              ld_totfc   = 0
              ld_totlc   = 0
              LC_Continu = ""
              LC_REF     = TRIM(B-com.brd_code) + "/" + TRIM(STRING(B-COMBRD.BordSerNo ,">>>>>>>>9")) + "." +
                           STRING(PD_BrdDate, "999999") .
       PAGE STREAM R-STREAM.
       DISPLAY STREAM R-STREAM
               LC_CoName  LC_RepDate LC_BordName LI_PAGE    LC_agent
               LC_AGTNAME LC_REF     LC_CurDesc  LC_INTNAME LC_CONTINU
          WITH FRAME REP-HEADER NO-LABELS NO-BOX USE-TEXT STREAM-IO.
    END.
    
    /* details */
    ASSIGN LC_PHNAME = (IF SUBSTR(B-COM.POLHOLDER,1,1) = "_" 
                           THEN ("- " + SUBSTR(B-COM.POLHOLDER,2))
                           ELSE B-COM.POLHOLDER)
           LC_ENDOR  = B-COM.ENDREF
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG2
       WITH FRAME MAIN-FRAME.

    IF B-COM.PRODUCT <> "" THEN
       ASSIGN LC_POLICY = B-COM.PRODUCT + "/" + TRIM(STRING(B-COM.POLICY_NO,">>>>>>>>>>9")).
    ELSE
       ASSIGN LC_POLICY = "".
    
    IF B-COM.POLYEAR < 1 THEN 
       ASSIGN LC_YEAR = "". 
    ELSE DO:
       IF B-COM.POLYEAR > B-COM.POLDURATION OR
          B-COM.POLDURATION = 1 THEN
          ASSIGN LC_YEAR = "".
       ELSE
          ASSIGN LC_YEAR = STRING(B-COM.POLYEAR,">9") + "/" + TRIM(STRING(B-COM.POLDURATION,">9")).
    END.
    
    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       PAGE STREAM R-STREAM.
       /* VIEW STREAM R-STREAM FRAME EMPTY. */
       ASSIGN LC_CONTINU = "Continued..."
              LI_PAGE    = LI_PAGE + 1.
       DISPLAY STREAM R-STREAM
               LC_CoName  LC_RepDate LC_BordName LI_PAGE    LC_agent
               LC_AGTNAME LC_REF     LC_CurDesc  LC_INTNAME LC_CONTINU
          WITH FRAME REP-HEADER NO-LABELS NO-BOX USE-TEXT STREAM-IO.
       /* DOWN STREAM R-STREAM WITH FRAME REP-HEADER. */
    END.     
    DISPLAY STREAM R-STREAM
            LC_PHNAME LC_POLICY 
            B-COM.PolInception WHEN B-COM.PolInception <> ?
            LC_ENDOR  B-COM.PayFrq B-COM.Inception LC_YEAR
            B-COM.FC_netprm    WHEN B-COM.FC_netprm <> 0 
            B-COM.FC_Discount  WHEN B-COM.FC_Discount <> 0
            B-COM.Rate         WHEN B-COM.RATE <> 0 
            B-COM.FC_comamt  
       WITH FRAME REP-DETAIL.  
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
       
    ASSIGN i = integer(B-COM.RecType) + 1
           ld_totfc [i] = ld_totfc [i] + B-com.FC_ComAmt
           ld_totlc [i] = ld_totlc [i] + B-com.LC_ComAmt.
           
    IF i < 4 THEN DO:
       ASSIGN ld_totfc [6] = ld_totfc [6] + B-Com.FC_Discount
              ld_totlc [6] = ld_totlc [6] + B-Com.LC_Discount.
    end.
    
    IF LAST-of(b-com.agt_code) or
       LAST-of(b-com.cur_code) or 
       LAST-of(b-com.int_code) then do:
       
       find agents where agents.agt_code = lc_agent no-lock no-error.
          /* run lib\GetCYRat.p (LD_DueDate, lc_cur, OUTPUT LD_CurRate). */
          ASSIGN iRound      = LI_RoundTo[INTEGER(LC_Cur)]
                 ld_totfc[1] = Ld_totfc[1] + ld_totfc[2] + ld_totfc[3] 
                 ld_totlc[1] = Ld_totlc[1] + ld_totlc[2] + ld_totlc[3] 
                 LD_Taxable  = ld_totfc[1] + ld_totfc [4] + ld_totfc[6]
                 LD_TaxabLC  = ld_totlc[1] + ld_totlc [4] + ld_totlc[6]
                 LD_Tax      = (IF AGENTS.Agt_Tax AND (LD_Taxable > 0)
                                   THEN ROUND(LD_Taxable * LD_TaxRate / 100 * -1, iRound)
                                   ELSE 0)
                 LD_TaxLC    = (IF AGENTS.Agt_Tax AND (LD_TaxabLC > 0)
                                   THEN ROUND(LD_TaxabLC * LD_TaxRate / 100 * -1, iRound)
                                   ELSE 0)
                 LD_Net      = ld_Taxable + LD_Tax   + ld_totfc[5] + ld_totfc[7]
                 LD_Local    = ld_TaxabLC + LD_TaxLC + ld_totlc[5] + ld_totlc[7].

          DISPLAY STREAM R-STREAM
              LC_Curdes4 WITH FRAME REP-SUMLINE.

          ASSIGN LC_String    = "  Commission.............."
                 LD_VALUE     = LD_TOTFC[1]
                 LC_REMARKS   = "".
          DISPLAY STREAM R-STREAM 
                  LC_String LD_Value LC_Remarks 
             WITH FRAME REP-SUMMARY.
          DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.
          IF ld_TOTFC[4] <> 0 THEN DO:
             ASSIGN LC_String = "- Adjustment.............."
                    LD_VALUE  = LD_TOTFC[4].
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[6] <> 0 THEN DO:
             ASSIGN LC_String = "- Discount................"
                    LD_VALUE  = LD_TOTFC[6].
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          
          IF ld_Tax <> 0 THEN DO:
             ASSIGN LC_String = "= Taxable Amount.........."
                    LD_VALUE  = LD_TAXABLE.
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.
             ASSIGN LC_String = "- Tax (" + STRING(LD_TAXRATE, ">9.99%") + ")............"
                    LD_VALUE  = LD_TAX.
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.             
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[7] <> 0 THEN DO:
             ASSIGN LC_String = "- Advance on Commission..."
                    LD_VALUE  = LD_TOTFC[7].
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[5] <> 0 THEN DO:
             ASSIGN LC_String = "- Stp/Tax Refund.........."
                    LD_VALUE  = LD_TOTFC[5].
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          ASSIGN LC_String    = "= N e t   D u e..........."
                 LD_VALUE     = LD_Net
                 LC_REMARKS   = "".
          IF lc_cur <> "01" THEN        
             ASSIGN LC_REMARKS   = "(C/V in " + lc_loccur + " " + TRIM(STRING(ld_local,"->>>,>>>,>>9.99")) + ")".
          DISPLAY STREAM R-STREAM 
                  LC_String LD_Value LC_Remarks 
             WITH FRAME REP-SUMMARY.
          DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.          
    END.
END.

OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintByType MAIN-FRAME 
PROCEDURE PrintByType :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
IF LC_FromAgt = "" THEN
   LC_FileName = LC_FilesLoc + "CB" + LC_BrdDate + ".PRN".
ELSE
   LC_FileName = LC_UserDir  + "CB-Agent.PRN".

OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE 88.
ASSIGN LI_PAGE = 1.
FOR EACH b-com WHERE b-com.Agt_Type = LC_AGTTYPE 
                 And b-com.brd_code >= LC_FromAgt
                 AND b-com.brd_code <= LC_ToAgt no-lock
    BREAK BY b-com.brd_code
          BY b-com.cur_code
          BY b-com.agt_code :

    IF first-of(b-com.brd_code) or
       first-of(b-com.cur_code) or 
       first-of(b-com.agt_code) then do:
       
    /* header and initialisation */
       RUN lib\GetAName.p (B-com.brd_code, no, OUTPUT LC_AgtName).
       FIND B-AGENTS WHERE B-AGENTS.Agt_Code = B-com.brd_code NO-LOCK NO-ERROR.
       IF AVAILABLE B-AGENTS THEN
          LC_AgtName = LC_AgtName + " (" + TRIM(STRING(B-AGENTS.PIN,">>>>>>>9")) + b-com.Agt_Type + ")".
       RUN lib\GetCYDes.p (B-com.cur_code, no, OUTPUT LC_Work).
       IF B-COM.agt_code <> B-com.brd_code THEN do:
          RUN lib\GetAName.p (B-com.agt_code, no, OUTPUT LC_INTName).
          assign lc_intname = "
          
          Introducer:  " + B-com.agt_code + " - " + lc_intname.
          end.
       ELSE
          ASSIGN LC_INTName = "".   

       ASSIGN LC_Cur     = B-com.cur_code
              LC_CurDesc = ENTRY(1, LC_Work)
              LC_CurDes4 = ENTRY(2, LC_Work).
       
       IF FIRST-OF(b-com.agt_code) THEN DO:
          /* PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME EMPTY. */
          ASSIGN LI_Page = /* LI_Page + */ 1
                 REP-MSG1 = "Printing Bordereau for Agent: " + b-com.agt_code
                 REP-MSG2 = "".
          DISPLAY REP-MSG1
                  REP-MSG2
             WITH FRAME MAIN-FRAME.
       END.   

       FIND B-COMBRD WHERE B-COMBRD.AGT_CODE = B-com.agt_code 
                       AND B-COMBRD.Cur_Code = B-com.Cur_Code NO-LOCK NO-ERROR.
       ASSIGN LC_Agent   = B-com.brd_code
              ld_totfc   = 0
              ld_totlc   = 0
              LC_Continu = ""
              LC_REF     = TRIM(LC_AGENT) + "/" + TRIM(STRING(B-COMBRD.BordSerNo ,">>>>>>>>9")) + "." +
                           STRING(PD_BrdDate, "999999") .
       PAGE STREAM R-STREAM.
       /* VIEW STREAM R-STREAM FRAME EMPTY. */
       DISPLAY STREAM R-STREAM
               LC_CoName  LC_RepDate LC_BordName LI_PAGE    LC_agent
               LC_AGTNAME LC_REF     LC_CurDesc  LC_INTNAME LC_CONTINU
          WITH FRAME REP-HEADER NO-LABELS NO-BOX USE-TEXT STREAM-IO.
    END.
    
    /* details */
    ASSIGN LC_PHNAME = (IF SUBSTR(B-COM.POLHOLDER,1,1) = "_" 
                           THEN ("- " + SUBSTR(B-COM.POLHOLDER,2))
                           ELSE B-COM.POLHOLDER)
           LC_ENDOR  = B-COM.ENDREF
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) +
                          ">".
    DISPLAY REP-MSG2
       WITH FRAME MAIN-FRAME.

    IF B-COM.PRODUCT <> "" THEN
       ASSIGN LC_POLICY = B-COM.PRODUCT + "/" + TRIM(STRING(B-COM.POLICY_NO,">>>>>>>>>>9")).
    ELSE
       ASSIGN LC_POLICY = "".
    
    IF B-COM.POLYEAR < 1 THEN 
       ASSIGN LC_YEAR = "". 
    ELSE DO:
       IF B-COM.POLYEAR > B-COM.POLDURATION OR
          B-COM.POLDURATION = 1 THEN
          ASSIGN LC_YEAR = "".
       ELSE
          ASSIGN LC_YEAR = STRING(B-COM.POLYEAR,">9") + "/" + TRIM(STRING(B-COM.POLDURATION,">9")).
    END.
    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       PAGE STREAM R-STREAM.
       ASSIGN LC_CONTINU = "Continued..."
              LI_PAGE    = LI_PAGE + 1.
       DISPLAY STREAM R-STREAM
               LC_CoName  LC_RepDate LC_BordName LI_PAGE    LC_agent
               LC_AGTNAME LC_REF     LC_CurDesc  LC_INTNAME LC_CONTINU
          WITH FRAME REP-HEADER NO-LABELS NO-BOX USE-TEXT STREAM-IO.
       /* DOWN STREAM R-STREAM WITH FRAME REP-HEADER. */
    END.     
    DISPLAY STREAM R-STREAM
            LC_PHNAME LC_POLICY 
            B-COM.PolInception WHEN B-COM.PolInception <> ?
            LC_ENDOR  B-COM.PayFrq B-COM.Inception LC_YEAR
            B-COM.FC_netprm    WHEN B-COM.FC_netprm <> 0 
            B-COM.FC_Discount  WHEN B-COM.FC_Discount <> 0
            B-COM.Rate         WHEN B-COM.RATE <> 0 
            B-COM.FC_comamt  
       WITH FRAME REP-DETAIL.  
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
       
    ASSIGN i = integer(B-COM.RecType) + 1
           ld_totfc [i] = ld_totfc [i] + B-com.FC_ComAmt
           ld_totlc [i] = ld_totlc [i] + B-com.LC_ComAmt.
           
    IF i < 4 THEN DO:
       ASSIGN ld_totfc [6] = ld_totfc [6] + B-Com.FC_Discount
              ld_totlc [6] = ld_totlc [6] + B-Com.LC_Discount.
    END.
    
    IF LAST-OF(b-com.brd_code) OR
       LAST-OF(b-com.cur_code) OR
       LAST-OF(b-com.agt_code) THEN DO:
       
       FIND AGENTS where agents.agt_code = LC_Agent no-lock no-error.
          RUN lib\GetCYRat.p (LD_DueDate, LC_Cur, OUTPUT LD_CurRate).
          ASSIGN iRound      = LI_RoundTo[INTEGER(LC_Cur)]
                 ld_totfc[1] = Ld_totfc[1] + ld_totfc[2] + ld_totfc[3] 
                 ld_totlc[1] = Ld_totlc[1] + ld_totlc[2] + ld_totlc[3] 
                 LD_Taxable  = ld_totfc[1] + ld_totfc [4] + ld_totfc[6]
                 LD_TaxabLC  = ld_totlc[1] + ld_totlc [4] + ld_totlc[6]
                 LD_Tax      = (IF AGENTS.Agt_Tax AND (LD_Taxable > 0)
                                   THEN ROUND(LD_Taxable * LD_TaxRate / 100 * -1, iRound)
                                   ELSE 0)
                 LD_TaxLC    = (IF AGENTS.Agt_Tax AND (LD_TaxabLC > 0)
                                   THEN ROUND(LD_TaxabLC * LD_TaxRate / 100 * -1, iRound)
                                   ELSE 0)
                 LD_Net      = ld_Taxable + LD_Tax   + ld_totfc[5] + ld_totfc[7]
                 LD_Local    = ld_TaxabLC + LD_TaxLC + ld_totlc[5] + ld_totlc[7].

          DISPLAY STREAM R-STREAM
              LC_Curdes4 WITH FRAME REP-SUMLINE.

          ASSIGN LC_String    = "  Commission.............."     LD_VALUE     = LD_TOTFC[1]
                 LC_REMARKS   = "".
          DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
          DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.
          IF ld_TOTFC[4] <> 0 THEN DO:
             ASSIGN LC_String    = "+ Adjustment.............."  LD_VALUE     = LD_TOTFC[4].
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          
          IF ld_TOTFC[6] <> 0 THEN DO:
             ASSIGN LC_String    = "- Discount................"  LD_VALUE     = LD_TOTFC[6].
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          
          IF ld_Tax <> 0 THEN DO:
             ASSIGN LC_String    = "= Taxable Amount.........."  LD_VALUE     = LD_TAXABLE.
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.
             ASSIGN LC_String    = "- Tax (" + STRING(LD_TAXRATE, ">9.99%") + ")............"
                    LD_VALUE     = LD_TAX.
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.             
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[7] <> 0 THEN DO:
             ASSIGN LC_String    = "- Advance on Commission..."  LD_VALUE     = LD_TOTFC[7].
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[5] <> 0 THEN DO:
             ASSIGN LC_String    = "- Stp/Tax Refund.........."  LD_VALUE     = LD_TOTFC[5].
             DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          ASSIGN LC_String    = "= N e t   D u e..........."     LD_VALUE     = LD_Net
                 LC_REMARKS   = "".
          IF lc_cur <> "01" THEN        
             ASSIGN LC_REMARKS   = "(C/V in " + lc_loccur + " " + TRIM(STRING(ld_local,"->>>,>>>,>>9.99")) + ")".
          DISPLAY STREAM R-STREAM LC_String LD_Value LC_Remarks WITH FRAME REP-SUMMARY.
          DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.          
    END.
END.

OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDocuments MAIN-FRAME 
PROCEDURE PrintDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_LCTotal     AS DEC  NO-UNDO.
DEF VAR LD_CCTotal     AS DEC  NO-UNDO.
DEF VAR LD_RateCC      AS DEC  NO-UNDO.

PAGE STREAM R-STREAM.
DISPLAY STREAM R-STREAM
        LC_CoName LC_RepDate LC_BordName LI_Page
   WITH FRAME REP-DOCSUM.
FOR EACH T-GLDOCHDR NO-LOCK,
    EACH T-GLDOCDET NO-LOCK,
    EACH CHART OF T-GLDOCDET NO-LOCK,
    EACH CURRENCY OF T-GLDOCDET NO-LOCK
    BREAK BY T-GLDOCHDR.Fiscal_Year
          BY T-GLDOCHDR.Station_No 
          BY T-GLDOCHDR.Doc_No:
    IF FIRST-OF(T-GLDOCHDR.Doc_No) THEN DO:
       ASSIGN LD_LCTotal = 0
              LD_CCTotal = 0.
       DISPLAY STREAM R-STREAM
               "" SKIP(1)
               "Document No:" AT 1 
                  T-GLDOCHDR.Fiscal_Year + "/" + 
                       STRING(T-GLDOCHDR.Station_No,"9999") + "/" + 
                       TRIM(STRING(T-GLDOCHDR.Doc_No,">>>>>>9")) FORMAT "X(15)"
                  " Date:" T-GLDOCHDR.Doc_Date FORMAT "99/99/9999"
                  " Source:" T-GLDOCHDR.Doc_Source 
          WITH FRAME REP-GLDOCHDR DOWN NO-LABELS STREAM-IO WIDTH 240.
    END.
    ASSIGN LD_LCTotal = LD_LCTotal + T-GLDOCDET.LC_Amount
           LD_CCTotal = LD_CCTotal + T-GLDOCDET.CC_Amount
           LD_RateCC  = ROUND(T-GLDOCDET.LC_Amount / T-GLDOCDET.CC_Amount, 3).
    DISPLAY STREAM R-STREAM
            T-GLDOCDET.Doc_Seq       COLUMN-LABEL "S#" 
            T-GLDOCDET.GL_No         COLUMN-LABEL "G/L No"
            CHART.GL_Desc            COLUMN-LABEL "G/L Description" FORMAT "X(30)"
            T-GLDOCDET.Org_Cur       COLUMN-LABEL "OC"
            T-GLDOCDET.OC_Amount     COLUMN-LABEL "Amount /OC"
            T-GLDOCDET.FC_Amount     COLUMN-LABEL "Amount /CY" FORMAT ">>>,>>>,>>>,>>9.99< DB"
            CURRENCY.Cur_Short       COLUMN-LABEL "C/Y " FORMAT "X(4)"
            T-GLDOCDET.LC_Amount     COLUMN-LABEL "Amount /LC" FORMAT ">>>,>>>,>>>,>>9.99< DB"
            T-GLDOCDET.CC_Amount     COLUMN-LABEL "Amount /CC" FORMAT ">>>,>>>,>>>,>>9.99< DB"
            LD_RateCC                COLUMN-LABEL "CC-Rate" FORMAT "->>,>>9.999"
       WITH FRAME REP-GLDOC DOWN STREAM-IO WIDTH 240.
    IF LAST-OF(T-GLDOCHDR.Doc_No) THEN DO:
       DOWN STREAM R-STREAM 2 WITH FRAME REP-GLDOC.
       DISPLAY STREAM R-STREAM 
            "BAL:"     @ CURRENCY.Cur_Short
            LD_LCTotal @ T-GLDOCDET.LC_Amount
            LD_CCTotal @ T-GLDOCDET.CC_Amount
          WITH FRAME REP-GLDOC DOWN STREAM-IO WIDTH 240.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintGeneration MAIN-FRAME 
PROCEDURE PrintGeneration :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Desc       AS CHAR                 NO-UNDO.
DEF VAR LC_Error      AS CHAR                 NO-UNDO.
DEF VAR LC_GLNO       AS CHAR                 NO-UNDO.
DEF VAR LC_Bord       AS CHAR                 NO-UNDO.
DEF VAR LD_Rate       AS DEC                  NO-UNDO.

ASSIGN LC_FileName = LC_FilesLoc + "CG" + LC_BrdDate + ".PRN"
       LC_Bord     = LC_Month + "/" + STRING(LI_Year,"9999")
       LD_DirComLC = 0
       LD_AccComLC = 0
       LD_TotDisc  = 0
       LI_Page     = 1
       LI_Error    = 0
       LC_Error    = ""
       LI_DocDetail = 0
       LL_GenAccDoc = no
       REP-MSG1    = "Generating Accounting Document..."
       REP-MSG2    = "".
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.

RUN CreateDocHdr.

OUTPUT STREAM R-STREAM to VALUE(LC_FileName) PAGED PAGE-SIZE 60.
DISPLAY STREAM R-STREAM
        LC_CoName LC_RepDate LC_BordName LI_Page
   WITH FRAME REP-SUM.        

FOR each b-comgen where b-comgen.product < "_" no-lock,
    each product of b-comgen no-lock,
    each currency of b-comgen no-lock
    BY PRODUCT.Acc_Dest:
    
    IF LINE-COUNTER(R-STREAM) > 58 THEN DO:
       LI_Page = LI_Page + 1.
       PAGE STREAM R-STREAM.
       DISPLAY STREAM R-STREAM
               LC_CoName LC_RepDate LC_BordName LI_Page
          WITH FRAME REP-SUM.        
    END.     
    ASSIGN LD_Rate  = ROUND(B-COMGEN.LC_TotCom / B-COMGEN.FC_TotCom, 6)
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.

    IF B-COMGEN.Src_of_Bus = "0" THEN DO:
       ASSIGN LD_DirComLC = LD_DirComLC + B-COMGEN.LC_TotCom
              LC_Work     = {&PAID-DIR}
              LC_Libelle  = "Com/Direct Bus.: " + PRODUCT.Product + " /" + CURRENCY.Cur_Short.
    END.
    ELSE DO:
       ASSIGN LD_AccComLC = LD_AccComLC + B-COMGEN.LC_TotCom
              LC_Work     = {&PAID-ACC}
              LC_Libelle  = "Com/Accept.: " + PRODUCT.Product + " /" + CURRENCY.Cur_Short.
    END.
    RUN lib\GetGLAcc.p ({&GL-COMMISSION}, LC_Work, (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                        OUTPUT LC_GLNO).

    RUN CreateDocDetail (no, 0, 0, 
                         LC_GLNo,
                         LC_Libelle,
                         B-COMGEN.cur_code,
                         - B-COMGEN.LC_TotCom,
                         - B-COMGEN.LC_TotCom,
                         ABSOLUTE(B-COMGEN.FC_TotCom)).
    IF RETURN-VALUE <> "" THEN
       ASSIGN LC_Error = "*"
              LI_Error = LI_Error + 1.
    
    IF B-COMGEN.FC_Discount <> 0 THEN DO:
       ASSIGN LD_TotDisc = LD_TotDisc + B-COMGEN.FC_Discount
              LC_Libelle = "Disc/Agents: " + PRODUCT.Product.
       RUN lib\GetGLAcc.p ({&GL-COMMISSION}, {&DUE-DISCOUNTS}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                           OUTPUT LC_GLNO).
       RUN CreateDocDetail (no, 0, 0, 
                            LC_GLNo,
                            LC_Libelle,
                            "01",
                            - B-COMGEN.FC_Discount,
                            - B-COMGEN.FC_Discount,
                            ABSOLUTE(B-COMGEN.FC_Discount)).
       IF RETURN-VALUE <> "" THEN
          ASSIGN LC_Error = LC_Error + "*"
                 LI_Error = LI_Error + 1.
    END.
    
    DISPLAY STREAM R-STREAM
            B-COMGEN.Product            COLUMN-LABEL ""
            PRODUCT.Prod_Desc           COLUMN-LABEL "Product Name" FORMAT "X(40)"
            PRODUCT.Acc_Dest            COLUMN-LABEL "A/D"
            PRODUCT.Br_Code             COLUMN-LABEL "Br"
            CURRENCY.Cur_Short          COLUMN-LABEL "C/Y"
            (B-COMGEN.Src_of_Bus = "1") COLUMN-LABEL "Src" FORMAT "Acc/"
            B-COMGEN.FC_TotCom          COLUMN-LABEL "Total Com. in C/Y"
            B-COMGEN.LC_TotCom          COLUMN-LABEL "Total Com. in L/C"
            B-COMGEN.FC_Discount        COLUMN-LABEL "Tot.Discount/ L/C"
            LD_Rate                     COLUMN-LABEL "C/V Rate" FORMAT ">>>,>>9.9<<<<<"
            LC_Error                    COLUMN-LABEL "Remarks" FORMAT "X(20)"
       with frame ggg down no-box width 240 stream-io use-text.
    DOWN STREAM R-STREAM WITH FRAME ggg.
end.
ASSIGN LD_NetDue = LD_DirComLC + LD_AccComLC + LD_TotDisc.

DISPLAY STREAM R-STREAM
        " " SKIP
        "F i g u r e s  in  L/C" AT 5 SKIP
        "----------------------" AT 5 
        "- Direct Business....." AT 5
           LD_DirComLC           SKIP
        "- Accepted Business..." AT 5
           LD_AccComLC           SKIP
        "- Total Discounts....." AT 5
           LD_TotDisc            SKIP
   with frame gtot down no-box no-labels width 240 stream-io use-text.

for each b-comgen where b-comgen.product BEGINS "_" no-lock:
    IF LINE-COUNTER(R-STREAM) > 58 THEN DO:
       LI_Page = LI_Page + 1.
       PAGE STREAM R-STREAM.
       DISPLAY STREAM R-STREAM
               LC_CoName LC_RepDate LC_BordName LI_Page
          WITH FRAME REP-SUM.        
    END.     
    ASSIGN i = INTEGER(SUBSTR(b-comgen.product,2))
           LC_Desc = ENTRY(i, LC_Types).
    CASE i:
         WHEN 4 THEN ASSIGN LD_TotAdj    = B-COMGEN.FC_Adjustment
                            LD_Amount    = B-COMGEN.FC_Adjustment
                            LD_NetDue    = LD_NetDue + B-COMGEN.FC_Adjustment.
         WHEN 5 THEN ASSIGN LD_TotStpTax = B-COMGEN.FC_StpTax
                            LD_Amount    = B-COMGEN.FC_StpTax
                            LD_NetDue    = LD_NetDue + B-COMGEN.FC_StpTax.
         WHEN 7 THEN ASSIGN LD_TotAdv    = B-COMGEN.FC_Advance
                            LD_Amount    = B-COMGEN.FC_Advance
                            LD_NetDue    = LD_NetDue + B-COMGEN.FC_Advance.
    END.
    ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    display STREAM R-STREAM
            "-"                         AT 5
            LC_Desc         FORMAT "X(20)"
            LD_Amount     
       with frame gdet down no-box no-labels width 240 stream-io use-text.
    DOWN STREAM R-STREAM WITH FRAME gdet.
end.

IF  LD_TotAdj <> 0 THEN DO:
    ASSIGN LC_Libelle = "Adj/Commissions " + LC_Bord.
    FOR EACH ADJACC NO-LOCK,
        EACH CHART WHERE CHART.GL_NO = ADJACC.GLNO NO-LOCK:
        RUN CreateDocDetail (no, 0, 0, 
                             CHART.GL_NO,
                             LC_Libelle,
                             "01",
                             - ADJACC.LC_Amount,
                             - ADJACC.LC_Amount,
                             ABSOLUTE(ADJACC.LC_Amount)).
        IF RETURN-VALUE <> "" THEN
           ASSIGN LC_Error = LC_Error + "*"
                  LI_Error = LI_Error + 1.
    END.
END.

IF LD_TotAdv <> 0 THEN DO:
    ASSIGN LC_Libelle = "Advance/Commissions " + LC_Bord.
    RUN lib\GetGLAcc.p ({&GL-AGENTS}, {&ADV-COM}, "",
                        OUTPUT LC_GLNO).
    RUN CreateDocDetail (no, 0, 0, 
                         LC_GLNo,
                         LC_Libelle,
                         "01",
                         - LD_TotAdv,
                         - LD_TotAdv,
                         ABSOLUTE(LD_TotAdv)).
    IF RETURN-VALUE <> "" THEN
       ASSIGN LC_Error = LC_Error + "*"
              LI_Error = LI_Error + 1.
END.

IF LD_TotStpTax <> 0 THEN DO:
    ASSIGN LC_Libelle = "Stp/Tax on Agents " + LC_Bord.
    RUN lib\GetGLAcc.p ({&GL-AGENTS}, {&CHG-STP-TAX}, "",
                        OUTPUT LC_GLNO).
    RUN CreateDocDetail (no, 0, 0, 
                         LC_GLNo,
                         LC_Libelle,
                         "01",
                         - LD_TotStpTax,
                         - LD_TotStpTax,
                         ABSOLUTE(LD_TotStpTax)).
    IF RETURN-VALUE <> "" THEN
       ASSIGN LC_Error = LC_Error + "*"
              LI_Error = LI_Error + 1.
END.

ASSIGN LD_TotTax = 0.
FOR EACH L-COMBRD NO-LOCK:
    ASSIGN LD_TotTax = LD_TotTax + L-COMBRD.FC_Tax.
END.

IF LD_TotTax <> 0 THEN DO:
    ASSIGN LC_Libelle = "Tax /Commissions " + LC_Bord.
    RUN lib\GetGLAcc.p ({&GL-AGENTS}, {&COM-TAXES}, "",
                        OUTPUT LC_GLNO).
    RUN CreateDocDetail (no, 0, 0, 
                         LC_GLNo,
                         LC_Libelle,
                         "01",
                         - LD_TotTax,
                         - LD_TotTax,
                         ABSOLUTE(LD_TotTax)).
    IF RETURN-VALUE <> "" THEN
       ASSIGN LC_Error = LC_Error + "*"
              LI_Error = LI_Error + 1.
END.

ASSIGN LD_NetDue = LD_NetDue + LD_TotTax.
display STREAM R-STREAM
        "- Tax/Commissions....." AT 5
        LD_TotTax
        "----------------------" AT 5
        "- Net Due ............" AT 5
        LD_NetDue SKIP(1)
        "#Errors..............." AT 5 
        LI_Error FORMAT ">>>,>>9"
   with frame gtax down no-box no-labels width 240 stream-io use-text.
DOWN STREAM R-STREAM WITH FRAME gtax.
IF LD_NetDue <> 0 THEN DO:
    ASSIGN LC_Libelle = "Due Commissions " + LC_Bord.
    RUN lib\GetGLAcc.p ({&GL-AGENTS}, {&COM-DUE}, "",
                        OUTPUT LC_GLNO).
    RUN CreateDocDetail (no, 0, 0, 
                         LC_GLNo,
                         LC_Libelle,
                         "01",
                         LD_NetDue,
                         LD_NetDue,
                         ABSOLUTE(LD_NetDue)).
    IF RETURN-VALUE <> "" THEN
       ASSIGN LC_Error = LC_Error + "*"
              LI_Error = LI_Error + 1.
END.

IF  LD_TotAdj <> 0 THEN DO:
    display STREAM R-STREAM
            "" SKIP
            "(*) ADJUSTMENTS/COMMISSIONS DETAILED AS:" AT 5 SKIP(1)
            "   G/L No   G/L Account                                Adjustment Amt/LC" AT 5 SKIP
            "----------- ---------------------------------------- -------------------" AT 5 SKIP
       with frame AdjHdr down no-box no-labels width 240 stream-io use-text.
    DOWN STREAM R-STREAM WITH FRAME AdjHdr.
    FOR EACH ADJACC NO-LOCK,
        EACH CHART WHERE CHART.GL_NO = ADJACC.GLNO NO-LOCK:
        display STREAM R-STREAM
                CHART.GL_NO     AT 5
                CHART.GL_Desc   FORMAT "X(40)"
                ADJACC.LC_Amount
           with frame AdjDet down no-box no-labels width 240 stream-io use-text.
        DOWN STREAM R-STREAM WITH FRAME Adjdet.
    END.
END.
RUN ControlDocuments.
RUN PrintDocuments.
OUTPUT STREAM R-STREAM CLOSE.
/* Update Document Header */
ASSIGN T-GLDOCHDR.Nbr_Details  = LI_DocDetail
       T-GLDOCHDR.LC_Credit    = LD_TotCRLC
       T-GLDOCHDR.LC_Debit     = LD_TotDBLC
       T-GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
       LL_GenAccDoc            = T-GLDOCHDR.Balanced
       Bn_Generate:SENSITIVE   = T-GLDOCHDR.Balanced
       REP-MSG1    = STRING(LL_GenAccDoc, "Balanced/Unbalanced") + " Accounting Document Generated."
       REP-MSG2    = "".
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintoneByType MAIN-FRAME 
PROCEDURE PrintoneByType :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
Assign LC_loccur = LC_CYCodes[1]
       lc_agent  = "".

/* Output STREAM R-STREAM to LC_REPNAME.   */
IF LC_FromAgt = "" THEN DO:
   LC_FileName = LC_FilesLoc + "CA" + LC_BrdDate + ".PRN".
   output STREAM R-STREAM to VALUE(LC_FileName) PAGED PAGE-SIZE 88.
END.
ELSE DO:
   LC_FileName = LC_UserDir  + "CB-Agent.PRN".
   output STREAM R-STREAM to VALUE(LC_FileName) PAGED PAGE-SIZE 88 APPEND.
END.
FOR EACH b-com WHERE b-com.Agt_Type = LC_AGTTYPE 
                 And b-com.brd_code >= LC_FromAgt
                 AND b-com.brd_code <= LC_ToAgt no-lock
    BREAK BY b-com.agt_code
          BY b-com.cur_code
          BY b-com.int_code :

    IF first-of(b-com.agt_code) or
       first-of(b-com.cur_code) or 
       first-of(b-com.int_code) then do:
       
    /* header and initialisation */
       RUN lib\GetAName.p (B-com.agt_code, no, OUTPUT LC_AgtName).
       FIND B-AGENTS WHERE B-AGENTS.Agt_Code = B-com.agt_code NO-LOCK NO-ERROR.
       IF AVAILABLE B-AGENTS THEN DO:
          LC_AgtName = LC_AgtName + " (" + TRIM(STRING(B-AGENTS.PIN,">>>>>>>9")) + b-com.Agt_Type + ")".
       END.
       IF B-COM.INT_CODE <> "" THEN do:
          RUN lib\GetAName.p (B-com.int_code, no, OUTPUT LC_INTName).
          assign lc_intname = "Introducer:  " + B-com.int_code + " - " + lc_intname.
          end.
       ELSE
          ASSIGN LC_INTName = "".   

       RUN lib\GetCYDes.p (B-com.cur_code, no, OUTPUT LC_Work).
       ASSIGN LC_Cur     = B-com.cur_code
              LC_CurDesc = ENTRY(1, LC_Work)
              LC_CurDes4 = ENTRY(2, LC_Work).
       
       IF FIRST-OF(b-com.agt_code) THEN DO:
          /* PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME EMPTY. */
          ASSIGN LI_Page = /* LI_Page + */ 0
                 REP-MSG1 = "Printing Bordereau 2 for Agent: " + b-com.agt_code
                 REP-MSG2 = "".
          DISPLAY REP-MSG1
                  REP-MSG2
             WITH FRAME MAIN-FRAME.
       END.   
       
       FIND B-COMBRD WHERE B-COMBRD.AGT_CODE = B-com.agt_code 
                       AND B-COMBRD.Cur_Code = B-com.Cur_Code NO-LOCK NO-ERROR.
       ASSIGN LC_Agent = B-com.agt_code
              LI_Page  = LI_Page + 1
              ld_totfc   = 0
              ld_totlc   = 0
              LC_Continu = ""
              LC_REF     = TRIM(B-com.brd_code) + "/" + TRIM(STRING(B-COMBRD.BordSerNo ,">>>>>>>>9")) + "." +
                           STRING(PD_BrdDate, "999999") .
       PAGE STREAM R-STREAM.
       DISPLAY STREAM R-STREAM
               LC_CoName  LC_RepDate LC_BordName LI_PAGE    LC_agent
               LC_AGTNAME LC_REF     LC_CurDesc  LC_INTNAME LC_CONTINU
          WITH FRAME REP-HEADER NO-LABELS NO-BOX USE-TEXT STREAM-IO.
    END.
    
    /* details */
    ASSIGN LC_PHNAME = (IF SUBSTR(B-COM.POLHOLDER,1,1) = "_" 
                           THEN ("- " + SUBSTR(B-COM.POLHOLDER,2))
                           ELSE B-COM.POLHOLDER)
           LC_ENDOR  = B-COM.ENDREF
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG2
       WITH FRAME MAIN-FRAME.

    IF B-COM.PRODUCT <> "" THEN
       ASSIGN LC_POLICY = B-COM.PRODUCT + "/" + TRIM(STRING(B-COM.POLICY_NO,">>>>>>>>>>9")).
    ELSE
       ASSIGN LC_POLICY = "".
    
    IF B-COM.POLYEAR < 1 THEN 
       ASSIGN LC_YEAR = "". 
    ELSE DO:
       IF B-COM.POLYEAR > B-COM.POLDURATION OR
          B-COM.POLDURATION = 1 THEN
          ASSIGN LC_YEAR = "".
       ELSE
          ASSIGN LC_YEAR = STRING(B-COM.POLYEAR,">9") + "/" + TRIM(STRING(B-COM.POLDURATION,">9")).
    END.
    
    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       PAGE STREAM R-STREAM.
       /* VIEW STREAM R-STREAM FRAME EMPTY. */
       ASSIGN LC_CONTINU = "Continued..."
              LI_PAGE    = LI_PAGE + 1.
       DISPLAY STREAM R-STREAM
               LC_CoName  LC_RepDate LC_BordName LI_PAGE    LC_agent
               LC_AGTNAME LC_REF     LC_CurDesc  LC_INTNAME LC_CONTINU
          WITH FRAME REP-HEADER NO-LABELS NO-BOX USE-TEXT STREAM-IO.
       /* DOWN STREAM R-STREAM WITH FRAME REP-HEADER. */
    END.     
    DISPLAY STREAM R-STREAM
            LC_PHNAME LC_POLICY 
            B-COM.PolInception WHEN B-COM.PolInception <> ?
            LC_ENDOR  B-COM.PayFrq B-COM.Inception LC_YEAR
            B-COM.FC_netprm    WHEN B-COM.FC_netprm <> 0 
            B-COM.FC_Discount  WHEN B-COM.FC_Discount <> 0
            B-COM.Rate         WHEN B-COM.RATE <> 0 
            B-COM.FC_comamt  
       WITH FRAME REP-DETAIL.  
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
       
    ASSIGN i = integer(B-COM.RecType) + 1
           ld_totfc [i] = ld_totfc [i] + B-com.FC_ComAmt
           ld_totlc [i] = ld_totlc [i] + B-com.LC_ComAmt.
           
    IF i < 4 THEN DO:
       ASSIGN ld_totfc [6] = ld_totfc [6] + B-Com.FC_Discount
              ld_totlc [6] = ld_totlc [6] + B-Com.LC_Discount.
    end.
    
    IF LAST-of(b-com.agt_code) or
       LAST-of(b-com.cur_code) or 
       LAST-of(b-com.int_code) then do:
       
       find agents where agents.agt_code = lc_agent no-lock no-error.
          /* run lib\GetCYRat.p (LD_DueDate, lc_cur, OUTPUT LD_CurRate). */
          ASSIGN iRound      = LI_RoundTo[INTEGER(LC_Cur)]
                 ld_totfc[1] = Ld_totfc[1] + ld_totfc[2] + ld_totfc[3] 
                 ld_totlc[1] = Ld_totlc[1] + ld_totlc[2] + ld_totlc[3] 
                 LD_Taxable  = ld_totfc[1] + ld_totfc [4] + ld_totfc[6]
                 LD_TaxabLC  = ld_totlc[1] + ld_totlc [4] + ld_totlc[6]
                 LD_Tax      = (IF AGENTS.Agt_Tax AND (LD_Taxable > 0)
                                   THEN ROUND(LD_Taxable * LD_TaxRate / 100 * -1, iRound)
                                   ELSE 0)
                 LD_TaxLC    = (IF AGENTS.Agt_Tax AND (LD_TaxabLC > 0)
                                   THEN ROUND(LD_TaxabLC * LD_TaxRate / 100 * -1, iRound)
                                   ELSE 0)
                 LD_Net      = ld_Taxable + LD_Tax   + ld_totfc[5] + ld_totfc[7]
                 LD_Local    = ld_TaxabLC + LD_TaxLC + ld_totlc[5] + ld_totlc[7].

          DISPLAY STREAM R-STREAM
              LC_Curdes4 WITH FRAME REP-SUMLINE.

          ASSIGN LC_String    = "  Commission.............."
                 LD_VALUE     = LD_TOTFC[1]
                 LC_REMARKS   = "".
          DISPLAY STREAM R-STREAM 
                  LC_String LD_Value LC_Remarks 
             WITH FRAME REP-SUMMARY.
          DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.
          IF ld_TOTFC[4] <> 0 THEN DO:
             ASSIGN LC_String = "- Adjustment.............."
                    LD_VALUE  = LD_TOTFC[4].
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[6] <> 0 THEN DO:
             ASSIGN LC_String = "- Discount................"
                    LD_VALUE  = LD_TOTFC[6].
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          
          IF ld_Tax <> 0 THEN DO:
             ASSIGN LC_String = "= Taxable Amount.........."
                    LD_VALUE  = LD_TAXABLE.
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.
             ASSIGN LC_String = "- Tax (" + STRING(LD_TAXRATE, ">9.99%") + ")............"
                    LD_VALUE  = LD_TAX.
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.             
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[7] <> 0 THEN DO:
             ASSIGN LC_String = "- Advance on Commission..."
                    LD_VALUE  = LD_TOTFC[7].
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          IF ld_TOTFC[5] <> 0 THEN DO:
             ASSIGN LC_String = "- Stp/Tax Refund.........."
                    LD_VALUE  = LD_TOTFC[5].
             DISPLAY STREAM R-STREAM 
                     LC_String LD_Value LC_Remarks 
                WITH FRAME REP-SUMMARY.
             DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.             
          END.          

          ASSIGN LC_String    = "= N e t   D u e..........."
                 LD_VALUE     = LD_Net
                 LC_REMARKS   = "".
          IF lc_cur <> "01" THEN        
             ASSIGN LC_REMARKS   = "(C/V in " + lc_loccur + " " + TRIM(STRING(ld_local,"->>>,>>>,>>9.99")) + ")".
          DISPLAY STREAM R-STREAM 
                  LC_String LD_Value LC_Remarks 
             WITH FRAME REP-SUMMARY.
          DOWN STREAM R-STREAM WITH FRAME REP-SUMMARY.          
    END.
END.

OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintSummary MAIN-FRAME 
PROCEDURE PrintSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_TotComLC   LIKE B-COMBRD.FC_TotCom     NO-UNDO.
DEF VAR LC_Error      AS CHAR   NO-UNDO.

ASSIGN LC_FileName = LC_FilesLoc + "CS" + LC_BrdDate + ".PRN"
       LI_Page     = 1
       LD_TotComLC = 0
       LC_Continu  = "CURRENCY: Original C/Y"
       LC_Error    = ""
       REP-MSG1    = "Printing Summary in Foreign Currency..."
       REP-MSG2    = "".
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM to VALUE(LC_FileName) PAGED PAGE-SIZE 55.
DISPLAY STREAM R-STREAM
        LC_CoName LC_RepDate LC_BordName LI_Page LC_Continu
   WITH FRAME REP-SUM.        

FOR each b-combrd no-lock,
    each agents of b-combrd no-lock,
    each persons of agents no-lock,
    each currency of b-combrd no-lock:
    IF LINE-COUNTER(R-STREAM) > 53 THEN DO:
       LI_Page = LI_Page + 1.
       PAGE STREAM R-STREAM.
       DISPLAY STREAM R-STREAM
               LC_CoName LC_RepDate LC_BordName LI_Page LC_Continu
          WITH FRAME REP-SUM.        
    END.     

    ASSIGN lc_work = {incl\fullname.i}
           LD_TotComLC = LD_TotComLC + b-COMBRD.LC_Net
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    IF LL_Generate THEN DO:
       RUN CreateUnpaid.
       ASSIGN LC_Error = RETURN-VALUE
              LI_Error = LI_Error + (IF LC_Error = "" THEN 0 ELSE 1).
    END.
    DISPLAY STREAM R-STREAM
              b-COMBRD.Agt_Code         COLUMN-LABEL "Agent"
              lc_work                   COLUMN-LABEL "Agent Name" FORMAT "X(29)"
              b-COMBRD.BordSerNo        COLUMN-LABEL "Brd. s/n"
              b-COMBRD.BrdDate          COLUMN-LABEL "Brd.date"   FORMAT "999999"
              b-COMBRD.BrdStatus        COLUMN-LABEL "Sts"
              CURRENCY.Cur_Short        COLUMN-LABEL "C/Y"
              b-COMBRD.FC_TotCom        COLUMN-LABEL "Total Commissions"
              b-COMBRD.FC_Adjustment    COLUMN-LABEL "Adjustments"
              b-COMBRD.FC_StpTax        COLUMN-LABEL "Cancel. Stp/Tax"
              b-COMBRD.FC_Discount      COLUMN-LABEL "Discounts"
              b-COMBRD.FC_Advance       COLUMN-LABEL "Advance/Com."
              b-COMBRD.FC_Tax           COLUMN-LABEL "Tax /Commissions"
              b-COMBRD.FC_Net           COLUMN-LABEL "Net Commissions"
              b-COMBRD.LC_Net           COLUMN-LABEL "Net Comm. /LC"
              LC_Error                  COLUMN-LABEL "Remarks" FORMAT "X(10)"
       with frame xxx down no-box width 240 stream-io use-text.
    DOWN STREAM R-STREAM WITH FRAME xxx.
end.
DISPLAY STREAM R-STREAM
        " " SKIP
        "- Total Net in L/C...." AT 5
           LD_TotComLC           AT 207
   with frame xtot down no-box no-labels width 240 stream-io use-text.
IF LL_Generate THEN DO:
   RUN PrintSummaryLC.
END.
OUTPUT STREAM R-STREAM CLOSE.
ASSIGN REP-MSG1    = "Done."
       REP-MSG2    = "".
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintSummaryLC MAIN-FRAME 
PROCEDURE PrintSummaryLC :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_TotComLC   LIKE B-COMBRD.FC_TotCom     NO-UNDO.
DEF VAR LD_TotAdjLC   LIKE B-COMBRD.FC_Adjustment NO-UNDO.
DEF VAR LD_TotStpLC   LIKE B-COMBRD.FC_StpTax     NO-UNDO.
DEF VAR LD_TotDscLC   LIKE B-COMBRD.FC_Discount   NO-UNDO.
DEF VAR LD_TotAdvLC   LIKE B-COMBRD.FC_Advance    NO-UNDO.
DEF VAR LD_TotTaxLC   LIKE B-COMBRD.FC_Tax        NO-UNDO.
DEF VAR LD_TotNetLC   LIKE B-COMBRD.FC_Net        NO-UNDO.
DEF VAR LC_LocalCY    AS CHAR FORMAT "X(4)"       NO-UNDO.

ASSIGN LD_TotComLC = 0
       LD_TotAdjLC = 0
       LD_TotStpLC = 0
       LD_TotDscLC = 0
       LD_TotAdvLC = 0
       LD_TotTaxLC = 0
       LD_TotNetLC = 0
       LC_LocalCY  = LC_CYCodes[1]
       LC_Continu  = "CURRENCY: LOCAL C/Y"
       LI_Page     = LI_Page + 1
       REP-MSG1    = "Printing Summary in Local Currency..."
       REP-MSG2    = "".
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.

PAGE STREAM R-STREAM.
DISPLAY STREAM R-STREAM
        LC_CoName LC_RepDate LC_BordName LI_Page LC_Continu
   WITH FRAME REP-SUM.        

FOR each L-combrd no-lock,
    each agents of L-combrd no-lock,
    each persons of agents no-lock,
    each currency of L-combrd no-lock:
    IF LINE-COUNTER(R-STREAM) > 53 THEN DO:
       LI_Page = LI_Page + 1.
       PAGE STREAM R-STREAM.
       DISPLAY STREAM R-STREAM
               LC_CoName LC_RepDate LC_BordName LI_Page LC_Continu
          WITH FRAME REP-SUM.        
    END.     

    ASSIGN lc_work = {incl\fullname.i}
           LD_TotComLC = LD_TotComLC + L-COMBRD.FC_TotCom
           LD_TotAdjLC = LD_TotAdjLC + L-COMBRD.FC_Adjustment
           LD_TotStpLC = LD_TotStpLC + L-COMBRD.FC_StpTax
           LD_TotDscLC = LD_TotDscLC + L-COMBRD.FC_Discount
           LD_TotAdvLC = LD_TotAdvLC + L-COMBRD.FC_Advance
           LD_TotTaxLC = LD_TotTaxLC + L-COMBRD.FC_Tax
           LD_TotNetLC = LD_TotNetLC + L-COMBRD.FC_Net
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.

    display STREAM R-STREAM
              L-COMBRD.Agt_Code         COLUMN-LABEL "Agent"
              lc_work                   COLUMN-LABEL "Agent Name" FORMAT "X(40)"
              L-COMBRD.BordSerNo        COLUMN-LABEL "Brd. s/n"
              L-COMBRD.BrdDate          COLUMN-LABEL "Brd.date"   FORMAT "999999"
              L-COMBRD.BrdStatus        COLUMN-LABEL "Sts"
              LC_LocalCY                COLUMN-LABEL "C/Y"
              L-COMBRD.FC_TotCom        COLUMN-LABEL "Total Commissions"
              L-COMBRD.FC_Adjustment    COLUMN-LABEL "Adjustments"
              L-COMBRD.FC_StpTax        COLUMN-LABEL "Cancel. Stp/Tax"
              L-COMBRD.FC_Discount      COLUMN-LABEL "Discounts"
              L-COMBRD.FC_Advance       COLUMN-LABEL "Advance/Com."
              L-COMBRD.FC_Tax           COLUMN-LABEL "Tax /Commissions"
              L-COMBRD.FC_Net           COLUMN-LABEL "Net Commissions"
              L-COMBRD.LC_Net           COLUMN-LABEL "Net Comm. /LC"
       with frame xxx down no-box width 240 stream-io use-text.
    DOWN STREAM R-STREAM WITH FRAME xxx.
end.
DISPLAY STREAM R-STREAM
        " " SKIP
        "- Total Net in L/C...." AT 5
           LD_TotComLC           AT 78
           LD_TotAdjLC
           LD_TotStpLC LD_TotDscLC LD_TotAdvLC LD_TotTaxLC LD_TotNetLC
   with frame xtot down no-box no-labels width 240 stream-io use-text.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveCombrd MAIN-FRAME 
PROCEDURE SaveCombrd :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST COMBRD WHERE COMBRD.BrdDate = PD_BrdDate NO-LOCK NO-ERROR.
   IF AVAILABLE COMBRD THEN DO:
      MESSAGE "Commissions Bordereaux were Already Saved!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN REP-MSG1 = "Saving Bordereaux - Please wait..."
          REP-MSG2 = "".
   DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
   RUN UpdateTechSum.
   RUN UpdateSemaphore.
   FOR EACH B-COMBRD NO-LOCK:
       CREATE COMBRD.
       BUFFER-COPY B-COMBRD
                TO   COMBRD
            ASSIGN   COMBRD.BrdStatus = "U".
       ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG2
          WITH FRAME MAIN-FRAME.
   END.
   ASSIGN REP-MSG1 = "Saving Unpaid Records - Please wait..."
          REP-MSG2 = "".
   DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
   FOR EACH T-UNPAID NO-LOCK:
       CREATE UNPAID.
       BUFFER-COPY T-UNPAID
                TO   UNPAID.
       ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG2
          WITH FRAME MAIN-FRAME.
   END.
   LC_Work = "COMMISSIONS OF: " + LC_Month + "/" + STRING(PI_Year,"9999") + " WERE GENERATED.".
   RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-Commissions", 20, LC_Work).
   RUN SysLog   IN DQ-LIB1 (LC_Work).
   ASSIGN REP-MSG1 = "Commission Bordereaux were Saved."
          REP-MSG2 = "".
   DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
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
DEF VAR LI_CurMonth     AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   CLOSE QUERY MAIN-BRW.
   RUN CleanTempTables.
   ASSIGN LI_CurMonth = (LI_Year * 100) + LI_Month
          Bn_ViewComGen:SENSITIVE = no
          Bn_Generate:SENSITIVE = no
          Bn_PrintOneBord:SENSITIVE = no.
   IF LI_CurMonth > PI_LastMonth THEN DO:
      ASSIGN LC_Work = STRING(PI_LastMonth,"999999")
             Bn_Compute:SENSITIVE = no
             Bn_Print:SENSITIVE  = no
             Bn_Print2:SENSITIVE  = no
             Bn_PrintBord:SENSITIVE = no
             Bn_PrintS:SENSITIVE = no
             LL_Generate         = no.
      MESSAGE "You need to Process Month:" SUBSTR(LC_Work,5,2) "/" SUBSTR(LC_Work,1,4) "First!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN PD_BrdDate = LI_CurMonth.
   FIND FIRST COMBRD WHERE COMBRD.BrdDate = PD_BrdDate NO-LOCK NO-ERROR.
   IF AVAILABLE COMBRD THEN DO:
      ASSIGN PI_Month = LI_Month
             PI_Year  = LI_Year
             LC_Month = ENTRY(PI_Month,{incl\Months.i})
             LC_BordName = CAPS(LC_Month) + " " + STRING(PI_YEAR)
             LD_Date  = DATE(PI_Month,1,PI_Year)
             PD_BrdDate = (LI_Year * 100) + PI_Month
             LC_BrdDate = STRING(LI_Year,"9999") + STRING(PI_Month,"99").
      RUN lib\LastDay.p (LD_Date, OUTPUT LI_Work).
      ASSIGN LD_DueDate = DATE(PI_Month, LI_Work, PI_Year).
      RUN LoadComFile.
      IF RETURN-VALUE = "" THEN
         ASSIGN Bn_Compute:SENSITIVE = no
                Bn_Print:SENSITIVE  = yes
                Bn_Print2:SENSITIVE  = yes
                Bn_PrintBord:SENSITIVE = yes
                Bn_PrintS:SENSITIVE = yes
                LL_Generate         = no.
      ELSE
         ASSIGN Bn_Compute:SENSITIVE = no
                Bn_Print:SENSITIVE  = no
                Bn_Print2:SENSITIVE  = no
                Bn_PrintBord:SENSITIVE = no
                Bn_PrintS:SENSITIVE = no
                LL_Generate         = no.
   END.
   ELSE DO:
      ASSIGN PI_Month = LI_Month
             PI_Year  = LI_Year
             LC_Month = ENTRY(PI_Month,{incl\Months.i})
             LC_BordName = CAPS(LC_Month) + " " + STRING(PI_YEAR)
             LD_Date  = DATE(PI_Month,1,PI_Year)
             PD_BrdDate = (LI_Year * 100) + PI_Month
             LC_BrdDate = STRING(LI_Year,"9999") + STRING(PI_Month,"99").
      RUN lib\LastDay.p (LD_Date, OUTPUT LI_Work).
      ASSIGN LD_DueDate = DATE(PI_Month, LI_Work, PI_Year).
      IF LI_CurMonth < PI_LastMonth THEN DO:
         MESSAGE "Commission Bordereaux are Not Available!" SKIP(1)
                 "   IMS was not Installed at that time." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         ASSIGN Bn_Compute:SENSITIVE = no
                Bn_Print:SENSITIVE  = no
                Bn_Print2:SENSITIVE  = no
                Bn_PrintBord:SENSITIVE = no
                Bn_PrintS:SENSITIVE = no
                LL_Generate         = no.
      END.
      ELSE DO:
         ASSIGN Bn_Compute:SENSITIVE = yes /* LL_Work OR GL_Develop */
                Bn_Print:SENSITIVE  = no
                Bn_Print2:SENSITIVE  = no
                Bn_PrintBord:SENSITIVE = no
                Bn_PrintS:SENSITIVE = no
                LL_Generate         = yes.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateComGen MAIN-FRAME 
PROCEDURE UpdateComGen :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_CYRate       AS DEC   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND B-COMGEN WHERE B-COMGEN.Product    = SUBFYL.Product
                   AND B-COMGEN.Cur_Code   = SUBFYL.Cur_Code
                   AND B-COMGEN.Src_of_Bus = SUBFYL.Src_of_Bus 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-COMGEN THEN DO:
      CREATE B-COMGEN.
      ASSIGN B-COMGEN.Product    = SUBFYL.Product
             B-COMGEN.Cur_Code   = SUBFYL.Cur_Code
             B-COMGEN.Src_of_Bus = SUBFYL.Src_of_Bus.
   END.
   ASSIGN B-COMGEN.FC_TotCom  = B-COMGEN.FC_TotCom + comfile.Fc_Comamt
          B-COMGEN.LC_TotCom  = B-COMGEN.LC_TotCom + comfile.Lc_Comamt
          i = integer(COMFILE.RecType) + 1
          B-COMGEN.FC_Discount = B-COMGEN.FC_Discount + comfile.LC_Discount.
   IF SUBFYL.Cur_Code = LC_CCurCode THEN DO:
      ASSIGN B-COMGEN.CC_TotCom  = B-COMGEN.CC_TotCom + comfile.Fc_Comamt.
   END.
   ELSE DO:
      RUN lib\GetCYRat.p (SUBFYL.Issued,  LC_CCurCode, OUTPUT LD_CYRate).
      ASSIGN iRound  = LI_RoundTo[INTEGER(LC_CCurCode)]
             B-COMGEN.CC_TotCom  = B-COMGEN.CC_TotCom + 
                       ROUND(comfile.Lc_Comamt / LD_CYRate, iRound).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateComGen1 MAIN-FRAME 
PROCEDURE UpdateComGen1 :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Key      AS CHAR     NO-UNDO.
DEF VAR LC_GLNO     AS CHAR     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Key = "_" + STRING(i,"9").
   FIND B-COMGEN WHERE B-COMGEN.Product    = LC_Key
                   AND B-COMGEN.Cur_Code   = "01"
                   AND B-COMGEN.Src_of_Bus = "0" 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-COMGEN THEN DO:
      CREATE B-COMGEN.
      ASSIGN B-COMGEN.Product    = LC_Key
             B-COMGEN.Cur_Code   = "01"
             B-COMGEN.Src_of_Bus = "0".
   END.
   CASE i:
       WHEN 4 THEN DO:
            ASSIGN B-COMGEN.FC_Adjustment = B-COMGEN.FC_Adjustment + comfile.Lc_Comamt.
            FIND COMADV WHERE COMADV.AdvSerNo = COMFILE.ComSerNo NO-LOCK NO-ERROR.
            IF AVAILABLE COMADV THEN DO:
               ASSIGN b-com.PolHolder = ENTRY(1,COMADV.AdjDetails,"|").
               IF NUM-ENTRIES(COMADV.AdjDetails,"|") = 2 THEN DO:
                  ASSIGN LC_GLNO = REPLACE(ENTRY(2,COMADV.AdjDetails,"|"),"-","")
                         LC_GLNO = REPLACE(LC_GLNO,".","").
                  FIND CHART WHERE CHART.GL_NO = LC_GLNO NO-LOCK NO-ERROR.
                  IF AVAILABLE CHART AND
                     CHART.GL_Detail AND
                     CHART.Cur_Code = "01" THEN DO:
                     FIND ADJACC WHERE ADJACC.GLNO = LC_GLNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                     IF NOT AVAILABLE ADJACC THEN DO:
                        CREATE ADJACC.
                        ASSIGN ADJACC.GLNO = LC_GLNO.
                     END.
                     ASSIGN ADJACC.LC_Amount = ADJACC.LC_Amount + comfile.Lc_Comamt.
                  END.
                  ELSE DO:
                     LL_Error = yes.
                     MESSAGE "Could Not Find Adj. G/L:" ENTRY(2,COMADV.AdjDetails,"|") SKIP
                             "For Adjustment Record of Agent:" COMFILE.Agt_Code "Labeled as:" SKIP(1)
                             ENTRY(1,COMADV.AdjDetails,"|") SKIP(1)
                        VIEW-AS ALERT-BOX ERROR.
                  END.
               END.
            END.
        END.
       WHEN 5 THEN B-COMGEN.FC_StpTax     = B-COMGEN.FC_StpTax     + comfile.Lc_Comamt.
       WHEN 7 THEN B-COMGEN.FC_Advance    = B-COMGEN.FC_Advance    + comfile.Lc_Comamt.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDocHdr MAIN-FRAME 
PROCEDURE UpdateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FIND FIRST COMBRD WHERE COMBRD.BrdDate = PD_BrdDate NO-LOCK NO-ERROR.
IF AVAILABLE COMBRD THEN DO:
   MESSAGE "Commissions Bordereaux were Already Generated and Saved!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.

HDR-UPDATE:
DO TRANSACTION
   ON ERROR UNDO HDR-UPDATE, RETURN "ERROR"
   ON STOP  UNDO HDR-UPDATE, RETURN "ERROR"
   ON QUIT  UNDO HDR-UPDATE, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
  
   RUN CopyDocument.
   
   IF GLDOCHDR.Balanced THEN DO:
      RUN acc\gl\DOC-POST.p (LR_HdrRecID).
      IF RETURN-VALUE = "ERROR" THEN 
         UNDO HDR-UPDATE, RETURN "POSTING". 
      ASSIGN LC_Work = "*** COMMISSION BORDEREAUX " + LC_Month + "/" + 
                       TRIM(STRING(LI_Year,"9999")) +
                       " GENERATED. ***".
      RUN SysLog IN DQ-LIB1 (LC_Work).
     &IF DEFINED(UIB_is_Running) NE 0 &THEN
      OUTPUT TO VALUE(GC_Dir + "BRDUNP.d").
      FOR EACH T-UNPAID NO-LOCK:
          EXPORT T-UNPAID.
      END.
      OUTPUT CLOSE.
     &ENDIF
   END.
   ELSE DO:
      ASSIGN LC_Work = "*** COMMISSION BORDEREAUX " + LC_Month + "/" + 
                       TRIM(STRING(LI_Year,"9999")) +
                       " UNBALANCED DOCUMENT! ***".
      RUN SysLog IN DQ-LIB1 (LC_Work).
      FRAME MAIN-FRAME:VISIBLE = no.
      RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
      RUN util\ViewFilD.w (LC_WORK).
      FRAME MAIN-FRAME:VISIBLE = yes.
      MESSAGE "W  A  R  N  I  N  G" SKIP(1)
              "Generated Document Not Balanced"
         VIEW-AS ALERT-BOX ERROR.
      UNDO HDR-UPDATE, RETURN "UNBALANCED".
   END.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   FRAME MAIN-FRAME:VISIBLE = no.
   RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
   RUN util\ViewFilD.w (LC_WORK).
   FRAME MAIN-FRAME:VISIBLE = yes.
   ASSIGN LL_WORK          = no.
   MESSAGE "Commit Transaction?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Select Action"
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN
      UNDO HDR-UPDATE, RETURN "ABORTED-BY-USER".
  &ENDIF
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateSemaphore MAIN-FRAME 
PROCEDURE UpdateSemaphore :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* Update and Release Semaphore */
   FIND CODES WHERE RECID(CODES) = SEMA-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Could Not Update Semaphore!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN CODES.Code_Status = no
          CODES.Eng_Full    = STRING(MONTH(LD_DueDate),"99/") +
                              STRING(YEAR(LD_DueDate),"9999")
          CODES.Arb_Full    = ""
          CODES.Repl_With   = "".
   FIND CODES WHERE RECID(CODES) = SEMA-RECID NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateTechSum MAIN-FRAME 
PROCEDURE UpdateTechSum :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_DirComLC     AS DEC  EXTENT 3 NO-UNDO.
DEF VAR LD_DirComCC     AS DEC  EXTENT 3 NO-UNDO.
DEF VAR LD_AccComLC     AS DEC  EXTENT 3 NO-UNDO.
DEF VAR LD_AccComCC     AS DEC  EXTENT 3 NO-UNDO.
DEF VAR ii              AS INT  NO-UNDO.

FOR each b-comgen where b-comgen.product < "_" no-lock,
    each product of b-comgen no-lock,
    each currency of b-comgen no-lock
    BREAK BY b-comgen.product:
    IF FIRST-OF(b-comgen.product) THEN DO:
       ASSIGN LD_DirComLC = 0
              LD_DirComCC = 0
              LD_AccComLC = 0
              LD_AccComCC = 0.
    END.

    IF B-COMGEN.Src_of_Bus = "0" THEN DO:
       ASSIGN LD_DirComLC[1] = LD_DirComLC[1] + B-COMGEN.LC_TotCom
              LD_DirComLC[3] = LD_DirComLC[3] + B-COMGEN.LC_TotCom
              LD_DirComCC[1] = LD_DirComCC[1] + B-COMGEN.CC_TotCom
              LD_DirComCC[3] = LD_DirComCC[3] + B-COMGEN.CC_TotCom.
    END.
    ELSE DO:
       ASSIGN LD_AccComLC[1] = LD_AccComLC[1] + B-COMGEN.LC_TotCom
              LD_AccComLC[3] = LD_AccComLC[3] + B-COMGEN.LC_TotCom
              LD_AccComCC[1] = LD_AccComCC[1] + B-COMGEN.CC_TotCom
              LD_AccComCC[3] = LD_AccComCC[3] + B-COMGEN.CC_TotCom.
    END.

    IF LAST-OF(b-comgen.product) THEN DO:
       DO ii = 1 TO 3:
          FIND TECHSUM WHERE TECHSUM.Fiscal_Year = STRING(LI_Year,"9999")
                         AND TECHSUM.Sub_Month   = LI_Month
                         AND TECHSUM.Product     = b-comgen.product
                         AND TECHSUM.Sub_Type    = "1"
                         AND TECHSUM.Src_of_Bus  = STRING(ii,"9") 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE TECHSUM THEN DO:
             CREATE TECHSUM.
             ASSIGN TECHSUM.Fiscal_Year = STRING(LI_Year,"9999")
                    TECHSUM.Sub_Month   = LI_Month
                    TECHSUM.Product     = b-comgen.product
                    TECHSUM.Sub_Type    = "1"
                    TECHSUM.Src_of_Bus  = STRING(ii,"9").
          END.
          CASE ii:
               WHEN 1 THEN ASSIGN TECHSUM.PaidCom[1] = LD_DirComLC[ii]
                                  TECHSUM.PaidCom[2] = LD_DirComCC[ii].
               WHEN 2 THEN ASSIGN TECHSUM.PaidCom[1] = LD_AccComLC[ii]
                                  TECHSUM.PaidCom[2] = LD_AccComCC[ii].
               WHEN 3 THEN ASSIGN TECHSUM.PaidCom[1] = LD_DirComLC[ii] + LD_AccComLC[ii]
                                  TECHSUM.PaidCom[2] = LD_DirComCC[ii] + LD_AccComCC[ii].
          END CASE.
       END.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


