&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PERSONS FOR ims.PERSONS.
DEFINE NEW SHARED BUFFER B-POLCOM FOR ims.POLCOM.
DEFINE BUFFER B-RELATIONS FOR ims.RELATIONS.
DEFINE BUFFER C-PERSONS FOR ims.PERSONS.
DEFINE TEMP-TABLE T-AGENTS NO-UNDO LIKE ims.AGENTS
       FIELD AgtName AS CHAR FORMAT "X(60)".
DEFINE TEMP-TABLE T-PERSONS NO-UNDO LIKE ims.PERSONS
       FIELD ByRelation AS LOG FORMAT "yes/no".
DEFINE TEMP-TABLE T-PRODUCT NO-UNDO LIKE ims.PRODUCT
       FIELD Selected AS LOG FORMAT "yes/"
       INDEX SelProd Product Selected.
DEFINE TEMP-TABLE T-SELECTED NO-UNDO LIKE ims.CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: 
  Description: Dialog Box Template
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "POLANAL"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LC_ReservesProg AS CHAR NO-UNDO.
DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LR_Recid    AS RECID NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.

DEF VAR LC_LCDesc   AS CHAR NO-UNDO.
DEF VAR LC_LCShort  AS CHAR NO-UNDO.
DEF VAR LC_LCCur    AS CHAR NO-UNDO.
DEF VAR LI_LCDec    AS INT  NO-UNDO.
DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR cImportFile AS CHAR NO-UNDO.
DEF VAR iFileType   AS INT  NO-UNDO.

DEF VAR iXLSNRec    AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF VAR dAccPct     AS DEC  EXTENT 9 NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.
DEF STREAM I-STREAM.


DEF VAR LC_UnitsCodes       AS CHAR NO-UNDO.
DEF VAR LC_Unit             AS CHAR NO-UNDO.
DEF VAR LC_Branch           AS CHAR NO-UNDO.
DEF VAR LC_AccDest          AS CHAR NO-UNDO.
DEF VAR LI_NbrSelected      AS INT  NO-UNDO.
DEF VAR LI_RelPIN           AS INT  NO-UNDO.
DEF VAR PER-RECID           AS RECID NO-UNDO.
DEF VAR cStatusList         AS CHAR NO-UNDO.
DEF VAR cStatusHdr          AS CHAR NO-UNDO.
DEF VAR LC_AgtDes           AS CHAR NO-UNDO.
DEF VAR LD_FromDate         AS DATE NO-UNDO.
DEF VAR LD_ResDate          AS DATE NO-UNDO.

/* DEFINE TEMP-TABLES */

DEF TEMP-TABLE T-POLICIES NO-UNDO
    FIELD Pol_SerNo     LIKE POLCOM.Pol_SerNo
    FIELD Product       LIKE POLCOM.Product
    FIELD Agt_Code      LIKE POLCOM.Agt_Code
    FIELD PIN           LIKE POLCOM.PIN
    FIELD Status_Code   LIKE POLCOM.Status_Code
    FIELD CurDesc       LIKE CURRENCY.Cur_Short
    FIELD Net           LIKE SUBFYL.FC_Net  EXTENT 2
    FIELD Charges       LIKE SUBFYL.FC_Charges  EXTENT 2
    FIELD Cost          LIKE SUBFYL.FC_Cost  EXTENT 2
    FIELD Total         LIKE SUBFYL.FC_Total  EXTENT 2
    FIELD ComAmt        LIKE SUBFYL.FC_Total  EXTENT 2
    FIELD nClaims       AS INT FORMAT ">>>,>>9" EXTENT 2
    FIELD PaidClaims    LIKE SUBFYL.LC_Total EXTENT 2
    FIELD OSClaims      LIKE SUBFYL.LC_Total EXTENT 2
    FIELD Recovered     LIKE SUBFYL.LC_Total EXTENT 2
    FIELD LossRatio     AS DEC FORMAT ">>>>>9.99" EXTENT 2
    FIELD Reserves      LIKE SUBFYL.LC_Total
    FIELD Earned        LIKE SUBFYL.LC_Total
    FIELD OSPremiums    LIKE SUBFYL.LC_Total
    FIELD OSCommission  LIKE SUBFYL.LC_Total
    FIELD CededPrm      LIKE SUBFYL.LC_Total EXTENT 2
    FIELD CededPrmCom   LIKE SUBFYL.LC_Total EXTENT 2
    FIELD CededClaims   LIKE SUBFYL.LC_Total EXTENT 2
    FIELD CededOSClaims LIKE SUBFYL.LC_Total EXTENT 2
    FIELD CededPrmRes   LIKE SUBFYL.LC_Total
    FIELD PeriodPrmRes  LIKE SUBFYL.LC_Total
    FIELD PeriodEarned  LIKE SUBFYL.LC_Total
    INDEX T-POLICIES Pol_SerNo
    INDEX T-AGENT    Agt_Code Status_Code Product CurDesc
    INDEX T-PRODUCT  Product
    INDEX T-PERSON   PIN Status_Code Product CurDesc.

DEF TEMP-TABLE T-BYAGENT
    FIELD Agt_Code      LIKE POLCOM.Agt_Code
    FIELD Status_Code   LIKE POLCOM.Status_Code
    FIELD Product       LIKE POLCOM.Product
    FIELD CurDesc       LIKE CURRENCY.Cur_Short
    FIELD Net           LIKE SUBFYL.FC_Net  EXTENT 2
    FIELD Charges       LIKE SUBFYL.FC_Charges  EXTENT 2
    FIELD Cost          LIKE SUBFYL.FC_Cost  EXTENT 2
    FIELD Total         LIKE SUBFYL.FC_Total  EXTENT 2
    FIELD ComAmt        LIKE SUBFYL.FC_Total  EXTENT 2
    FIELD nClaims       AS INT FORMAT ">>>,>>9" EXTENT 2
    FIELD PaidClaims    LIKE SUBFYL.LC_Total EXTENT 2
    FIELD OSClaims      LIKE SUBFYL.LC_Total EXTENT 2
    FIELD Recovered     LIKE SUBFYL.LC_Total EXTENT 2
    FIELD LossRatio     AS DEC FORMAT ">>>>>9.99" EXTENT 2
    FIELD Reserves      LIKE SUBFYL.LC_Total
    FIELD Earned        LIKE SUBFYL.LC_Total
    FIELD OSPremiums    LIKE SUBFYL.LC_Total
    FIELD OSCommission  LIKE SUBFYL.LC_Total
    FIELD CededPrm      LIKE SUBFYL.LC_Total EXTENT 2
    FIELD CededPrmCom   LIKE SUBFYL.LC_Total EXTENT 2
    FIELD CededClaims   LIKE SUBFYL.LC_Total EXTENT 2
    FIELD CededOSClaims LIKE SUBFYL.LC_Total EXTENT 2
    FIELD CededPrmRes   LIKE SUBFYL.LC_Total
    INDEX T-BYAGENT Agt_Code Status_Code Product CurDesc.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ACC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACCDEST T-AGENTS BRANCH PRODUCT T-PERSONS ~
RELATIONS PERSONS T-SELECTED UNITS

/* Definitions for BROWSE ACC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ACC-BRW ACCDEST.Acc_Dest 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ACC-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-ACC-BRW
&Scoped-define OPEN-QUERY-ACC-BRW OPEN QUERY ACC-BRW FOR EACH ACCDEST NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ACC-BRW ACCDEST
&Scoped-define FIRST-TABLE-IN-QUERY-ACC-BRW ACCDEST


/* Definitions for BROWSE AGT-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-AGT-BRW T-AGENTS.Agt_Code T-AGENTS.AgtName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-AGT-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-AGT-BRW
&Scoped-define OPEN-QUERY-AGT-BRW OPEN QUERY AGT-BRW FOR EACH T-AGENTS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-AGT-BRW T-AGENTS
&Scoped-define FIRST-TABLE-IN-QUERY-AGT-BRW T-AGENTS


/* Definitions for BROWSE BRANCH-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-BRANCH-BRW BRANCH.Br_Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRANCH-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-BRANCH-BRW
&Scoped-define OPEN-QUERY-BRANCH-BRW OPEN QUERY BRANCH-BRW FOR EACH BRANCH NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRANCH-BRW BRANCH
&Scoped-define FIRST-TABLE-IN-QUERY-BRANCH-BRW BRANCH


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODUCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODUCT


/* Definitions for BROWSE PER-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-PER-BRW T-PERSONS.PIN T-Persons.ByRelation ~
T-PERSONS.FirstName +  " "  +  (IF (T-PERSONS.Father <> "") THEN (T-PERSONS.Father +  " " ) ELSE ( "" )) + T-PERSONS.Family +  (IF (T-PERSONS.Maiden <>  " " ) THEN ( " (" + T-PERSONS.Maiden +  ")"  ) ELSE ("")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PER-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-PER-BRW
&Scoped-define OPEN-QUERY-PER-BRW OPEN QUERY PER-BRW FOR EACH T-PERSONS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PER-BRW T-PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-PER-BRW T-PERSONS


/* Definitions for BROWSE REL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-REL-BRW RELATIONS.To_PIN RELATIONS.Relation ~
PERSONS.FirstName +  " "  +  ( IF (PERSONS.Father <>  "" ) THEN (PERSONS.Father +  " " ) ELSE (""))  + PERSONS.Family +  ( IF (PERSONS.Maiden <>  "" ) THEN ("(" + PERSONS.Maiden + ")") ELSE ("")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-REL-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-REL-BRW
&Scoped-define OPEN-QUERY-REL-BRW OPEN QUERY REL-BRW FOR EACH RELATIONS ~
      WHERE RELATIONS.PIN = 0 NO-LOCK, ~
      EACH PERSONS OF RELATIONS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-REL-BRW RELATIONS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-REL-BRW RELATIONS


/* Definitions for BROWSE SEL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW T-SELECTED.Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-SEL-BRW
&Scoped-define OPEN-QUERY-SEL-BRW OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SEL-BRW T-SELECTED
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW T-SELECTED


/* Definitions for BROWSE UNITS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-UNITS-BRW UNITS.Unit_ID 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNITS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-UNITS-BRW
&Scoped-define OPEN-QUERY-UNITS-BRW OPEN QUERY UNITS-BRW FOR EACH UNITS ~
      WHERE LOOKUP(UNITS.Unit_ID, LC_UnitsCodes) > 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNITS-BRW UNITS
&Scoped-define FIRST-TABLE-IN-QUERY-UNITS-BRW UNITS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-ACC-BRW}~
    ~{&OPEN-QUERY-BRANCH-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-SEL-BRW}~
    ~{&OPEN-QUERY-UNITS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_Done RB_Currency LC_Select MAIN-BRW ~
SEL-BRW Bn_LoadFile RB_Status RB_Scope LL_Period LL_AgentName Bn_Run ~
LL_TypeArea LL_IntrodName cReportHeader CB_Print 
&Scoped-Define DISPLAYED-OBJECTS RB_Currency LC_Select RB_Status RB_Scope ~
LC_Desc LL_Period LL_AgentName LL_TypeArea LL_IntrodName cReportHeader ~
CB_Print iNbrPol 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Select 
&Scoped-define List-2 LC_Select MAIN-BRW B_SelectAll 
&Scoped-define List-3 RB_Currency RB_Status RB_Scope RB_Related LL_Period 
&Scoped-define List-4 cMsg1 cMsg2 
&Scoped-define List-5 B_AddOne LL_AddAll 
&Scoped-define List-6 B_AddOne LL_AddAll REL-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_LoadFile 
     IMAGE-UP FILE "icons\import-u":U
     IMAGE-DOWN FILE "icons\import-d":U
     IMAGE-INSENSITIVE FILE "icons\import-i":U
     LABEL "Load" 
     SIZE 7.2 BY 1.62 TOOLTIP "Load Policies From Saved File".

DEFINE BUTTON Bn_Run 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Extract" 
     SIZE 7.2 BY 1.62 TOOLTIP "Extract Data".

DEFINE BUTTON Bn_SavePolicies 
     IMAGE-UP FILE "icons\export-u":U
     IMAGE-DOWN FILE "icons\export-d":U
     IMAGE-INSENSITIVE FILE "icons\export-i":U
     LABEL "Save" 
     SIZE 7.2 BY 1.62 TOOLTIP "Save Policies on File".

DEFINE BUTTON Bn_Stop 
     IMAGE-UP FILE "icons\stop-u":U
     LABEL "Stop" 
     SIZE 7.2 BY 1.62 TOOLTIP "Stop Process".

DEFINE BUTTON B_AddOne 
     IMAGE-UP FILE "icons\plus":U
     IMAGE-INSENSITIVE FILE "icons\plus-i":U
     LABEL "Add Selected Relation Only" 
     SIZE 4.4 BY 1.05 TOOLTIP "Add Selected Relation Only".

DEFINE BUTTON B_DeSelectAll 
     LABEL "<<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectOne 
     LABEL "<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print-u":U
     IMAGE-DOWN FILE "icons\print-d":U
     IMAGE-INSENSITIVE FILE "icons\print-i":U
     LABEL "Print" 
     SIZE 7.2 BY 1.62 TOOLTIP "Print Report".

DEFINE BUTTON B_Print1 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_SaveQuery 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Query"
     BGCOLOR 8 .

DEFINE BUTTON B_SelectAll 
     LABEL ">>" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print All"
     FONT 4.

DEFINE BUTTON B_SelectOne 
     LABEL ">" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print Selected"
     FONT 4.

DEFINE VARIABLE CB_Print AS CHARACTER FORMAT "X(256)":U INITIAL "1- Profession" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "1- Profession","2- Address Location","3- Risk Location","4- Full Address" 
     SIZE 24.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 78.6 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 78.6 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cPeriod AS CHARACTER FORMAT "X(256)":U INITIAL "Consider Policies Covered:" 
      VIEW-AS TEXT 
     SIZE 25.4 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE cReportHeader AS CHARACTER FORMAT "X(80)":U 
     LABEL "Header" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 82 BY 1 TOOLTIP "Report Header"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE iNbrPol AS INTEGER FORMAT " >>>,>>>,>>9":U INITIAL 0 
     LABEL "#Policies" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 1 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(4)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 9.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Desc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Issuing Unit" 
     VIEW-AS FILL-IN 
     SIZE 49.6 BY 1
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_From AS DATE FORMAT "99/99/9999":U 
     LABEL "Between" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "and" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Select AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Products", "P",
"/Branch", "B",
"/Acc.Dest.", "A",
"/Iss. Unit", "U"
     SIZE 15 BY 3.33 TOOLTIP "View Products by"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE RB_Currency AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Policy Currency", 1,
"Local", 2,
"Control", 3
     SIZE 30 BY 2.62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_Print AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Details", 1,
"Agents Summary", 2,
"Persons Summary", 3
     SIZE 23 BY 1.81 NO-UNDO.

DEFINE VARIABLE RB_Related AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Person Only", 1,
"Person + Own Relations", 2
     SIZE 27 BY 1.52
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE RB_Scope AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Product Only", "1",
"Agent(s) /Products", "2",
"Person(s)/Products", "3"
     SIZE 22.6 BY 2.33
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE RB_Status AS CHARACTER INITIAL "I" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", "A",
"In Force", "I",
"Suspended", "S",
"Cancelled", "C",
"Expired", "X",
"All Not In Force", "N"
     SIZE 24.4 BY 4.62
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 1.43.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.4 BY 3.57.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.4 BY 5.14.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.4 BY 8.29.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 13.33.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 5.62.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32.6 BY 2.29.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.8 BY 11.76.

DEFINE VARIABLE LL_AddAll AS LOGICAL INITIAL no 
     LABEL "Add ALL Related Persons" 
     VIEW-AS TOGGLE-BOX
     SIZE 39.2 BY .81 TOOLTIP "Check to Add ALL Related Persons in one shot"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_AgentName AS LOGICAL INITIAL no 
     LABEL "Agent Name" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_Ceded AS LOGICAL INITIAL no 
     LABEL "Print Ceded Data" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.4 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_IntrodName AS LOGICAL INITIAL no 
     LABEL "Intoducer Name" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.2 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_Period AS LOGICAL INITIAL yes 
     LABEL "Policy Lifetime" 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_TypeArea AS LOGICAL INITIAL no 
     LABEL "Agent Type + Area" 
     VIEW-AS TOGGLE-BOX
     SIZE 23 BY .62
     FGCOLOR 0  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ACC-BRW FOR 
      ACCDEST SCROLLING.

DEFINE QUERY AGT-BRW FOR 
      T-AGENTS SCROLLING.

DEFINE QUERY BRANCH-BRW FOR 
      BRANCH SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      PRODUCT SCROLLING.

DEFINE QUERY PER-BRW FOR 
      T-PERSONS SCROLLING.

DEFINE QUERY REL-BRW FOR 
      RELATIONS, 
      PERSONS SCROLLING.

DEFINE QUERY SEL-BRW FOR 
      T-SELECTED SCROLLING.

DEFINE QUERY UNITS-BRW FOR 
      UNITS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ACC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ACC-BRW MAIN-FRAME _STRUCTURED
  QUERY ACC-BRW DISPLAY
      ACCDEST.Acc_Dest COLUMN-LABEL "A/c Dest"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 7.38
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "A/c Destinations".

DEFINE BROWSE AGT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS AGT-BRW MAIN-FRAME _STRUCTURED
  QUERY AGT-BRW DISPLAY
      T-AGENTS.Agt_Code COLUMN-LABEL "Agent" FORMAT "X(7)"
      T-AGENTS.AgtName COLUMN-LABEL "Agent Name" FORMAT "X(45)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 57.4 BY 5.05
         BGCOLOR 15 FGCOLOR 1 .

DEFINE BROWSE BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRANCH-BRW MAIN-FRAME _STRUCTURED
  QUERY BRANCH-BRW DISPLAY
      BRANCH.Br_Code COLUMN-LABEL "Brch.Cod" LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 7.38
         BGCOLOR 15 FGCOLOR 4 FONT 4 TOOLTIP "Insurance Branches".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      PRODUCT.Product COLUMN-FONT 4
      PRODUCT.Prod_Desc FORMAT "X(35)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 45.4 BY 7.48
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "All Insurance Products".

DEFINE BROWSE PER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PER-BRW MAIN-FRAME _STRUCTURED
  QUERY PER-BRW DISPLAY
      T-PERSONS.PIN FORMAT ">>>>>>>>9"
      T-Persons.ByRelation COLUMN-LABEL "Rel" FORMAT "yes/"
      T-PERSONS.FirstName +  " "  +  (IF (T-PERSONS.Father <> "") THEN (T-PERSONS.Father +  " " ) ELSE ( "" )) + T-PERSONS.Family +  (IF (T-PERSONS.Maiden <>  " " ) THEN ( " (" + T-PERSONS.Maiden +  ")"  ) ELSE ("")) COLUMN-LABEL "Person's  Full Name" FORMAT "X(50)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 64.4 BY 8.29
         BGCOLOR 15 FGCOLOR 1 .

DEFINE BROWSE REL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS REL-BRW MAIN-FRAME _STRUCTURED
  QUERY REL-BRW NO-LOCK DISPLAY
      RELATIONS.To_PIN COLUMN-LABEL " To  PIN" FORMAT ">>>>>>>>>9"
      RELATIONS.Relation COLUMN-LABEL "Rel" FORMAT " X(1)"
      PERSONS.FirstName +  " "  +  ( IF (PERSONS.Father <>  "" ) THEN (PERSONS.Father +  " " ) ELSE (""))  + PERSONS.Family +  ( IF (PERSONS.Maiden <>  "" ) THEN ("(" + PERSONS.Maiden + ")") ELSE ("")) COLUMN-LABEL "Related Person / Entity" FORMAT "X(52)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 72 BY 6.81
         BGCOLOR 15 FGCOLOR 4 
         TITLE BGCOLOR 15 FGCOLOR 4 "Related Persons".

DEFINE BROWSE SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW MAIN-FRAME _STRUCTURED
  QUERY SEL-BRW DISPLAY
      T-SELECTED.Code COLUMN-LABEL " Print" FORMAT "X(5)" COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 COLUMN-FONT 4
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SIZE 9.6 BY 7.48
         BGCOLOR 15 FGCOLOR 9 FONT 4 TOOLTIP "Selected Products".

DEFINE BROWSE UNITS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNITS-BRW MAIN-FRAME _STRUCTURED
  QUERY UNITS-BRW NO-LOCK DISPLAY
      UNITS.Unit_ID COLUMN-LABEL "Issu. Unit"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 7.38
         BGCOLOR 15 FGCOLOR 3 FONT 4 TOOLTIP "Issuing Units".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_SaveQuery AT ROW 1.62 COL 113.6
     B_Print1 AT ROW 1.62 COL 121.8
     B_Help AT ROW 1.62 COL 127.8
     B_Done AT ROW 1.62 COL 133.8
     RB_Currency AT ROW 2.05 COL 82.6 NO-LABEL
     LC_Select AT ROW 2.1 COL 2.4 NO-LABEL
     MAIN-BRW AT ROW 2.1 COL 17.6
     SEL-BRW AT ROW 2.1 COL 70
     B_SelectAll AT ROW 2.38 COL 64
     Bn_LoadFile AT ROW 2.95 COL 113.6
     Bn_SavePolicies AT ROW 2.95 COL 120.8
     B_SelectOne AT ROW 3.81 COL 64
     RB_Status AT ROW 5.33 COL 114.8 NO-LABEL
     RB_Scope AT ROW 5.57 COL 82.6 NO-LABEL
     ACC-BRW AT ROW 5.67 COL 3.8
     BRANCH-BRW AT ROW 5.67 COL 3.8
     UNITS-BRW AT ROW 5.67 COL 3.8
     B_DeSelectOne AT ROW 6.95 COL 64
     RB_Related AT ROW 8 COL 85.8 NO-LABEL
     B_DeSelectAll AT ROW 8.33 COL 64
     LC_Desc AT ROW 9.67 COL 28 COLON-ALIGNED
     LL_Period AT ROW 9.71 COL 81.4
     LL_AgentName AT ROW 11 COL 114.8
     LD_From AT ROW 11.05 COL 96.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RB_Print AT ROW 11.29 COL 49.4 NO-LABEL
     Bn_Stop AT ROW 11.52 COL 40.4
     B_Print AT ROW 11.52 COL 72.4
     Bn_Run AT ROW 11.52 COL 80.6
     LL_TypeArea AT ROW 11.76 COL 114.8
     LD_ToDate AT ROW 12.14 COL 96.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_IntrodName AT ROW 12.48 COL 114.8
     LI_PIN AT ROW 13.52 COL 6.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Agent AT ROW 13.52 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cReportHeader AT ROW 13.52 COL 28.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_Ceded AT ROW 14.33 COL 114.8
     PER-BRW AT ROW 14.71 COL 1.6
     AGT-BRW AT ROW 14.71 COL 1.6
     B_AddOne AT ROW 15.05 COL 68
     CB_Print AT ROW 15.05 COL 111.8 COLON-ALIGNED NO-LABEL
     LL_AddAll AT ROW 15.19 COL 72.6
     REL-BRW AT ROW 16.19 COL 68
     cPeriod AT ROW 10.38 COL 82.4 COLON-ALIGNED NO-LABEL
     cMsg1 AT ROW 23.62 COL 11.6 COLON-ALIGNED
     iNbrPol AT ROW 24.29 COL 124 COLON-ALIGNED
     cMsg2 AT ROW 24.33 COL 11.6 COLON-ALIGNED
     " View" VIEW-AS TEXT
          SIZE 6.2 BY .67 AT ROW 1.24 COL 2.6
          FONT 4
     " Insurance Products" VIEW-AS TEXT
          SIZE 20.8 BY .67 AT ROW 1.24 COL 17
          FONT 4
     " Amounts in" VIEW-AS TEXT
          SIZE 11.6 BY .62 AT ROW 1.24 COL 81.4
     RECT-74 AT ROW 1.52 COL 1.6
     RECT-146 AT ROW 1.52 COL 80
     RECT-145 AT ROW 1.52 COL 113
     RECT-149 AT ROW 2.86 COL 113
     " Report by" VIEW-AS TEXT
          SIZE 10.6 BY .62 AT ROW 4.71 COL 81.4
     " Status" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 4.71 COL 114
     RECT-147 AT ROW 5 COL 80
     RECT-148 AT ROW 5 COL 80
     RECT-150 AT ROW 5 COL 113
     " Print" VIEW-AS TEXT
          SIZE 5.8 BY .62 AT ROW 10.24 COL 114
     " Print" VIEW-AS TEXT
          SIZE 5.8 BY .62 AT ROW 10.71 COL 48.8
     RECT-151 AT ROW 11 COL 47.8
     SPACE(60.19) SKIP(11.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Insurance Portfolio Analysis".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-PERSONS B "?" ? ims PERSONS
      TABLE: B-POLCOM B "NEW SHARED" ? ims POLCOM
      TABLE: B-RELATIONS B "?" ? ims RELATIONS
      TABLE: C-PERSONS B "?" ? ims PERSONS
      TABLE: T-AGENTS T "?" NO-UNDO ims AGENTS
      ADDITIONAL-FIELDS:
          FIELD AgtName AS CHAR FORMAT "X(60)"
      END-FIELDS.
      TABLE: T-PERSONS T "?" NO-UNDO ims PERSONS
      ADDITIONAL-FIELDS:
          FIELD ByRelation AS LOG FORMAT "yes/no"
      END-FIELDS.
      TABLE: T-PRODUCT T "?" NO-UNDO ims PRODUCT
      ADDITIONAL-FIELDS:
          FIELD Selected AS LOG FORMAT "yes/"
          INDEX SelProd Product Selected
      END-FIELDS.
      TABLE: T-SELECTED T "?" NO-UNDO ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Select MAIN-FRAME */
/* BROWSE-TAB SEL-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB ACC-BRW RB_Scope MAIN-FRAME */
/* BROWSE-TAB BRANCH-BRW ACC-BRW MAIN-FRAME */
/* BROWSE-TAB UNITS-BRW BRANCH-BRW MAIN-FRAME */
/* BROWSE-TAB PER-BRW LL_Ceded MAIN-FRAME */
/* BROWSE-TAB AGT-BRW PER-BRW MAIN-FRAME */
/* BROWSE-TAB REL-BRW LL_AddAll MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BROWSE ACC-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       ACC-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR BROWSE AGT-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       AGT-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR BUTTON Bn_SavePolicies IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Stop IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Stop:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE BRANCH-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       BRANCH-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR BUTTON B_AddOne IN FRAME MAIN-FRAME
   NO-ENABLE 5 6                                                        */
ASSIGN 
       B_AddOne:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_DeSelectAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SaveQuery IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectAll IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR BUTTON B_SelectOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPeriod IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPeriod:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iNbrPol IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Agent IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Agent:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_Agent:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Agent".

/* SETTINGS FOR FILL-IN LC_Desc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_Select IN FRAME MAIN-FRAME
   1 2                                                                  */
/* SETTINGS FOR FILL-IN LD_From IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_From:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ToDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_PIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_AddAll IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       LL_AddAll:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Ceded IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Ceded:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Period IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE PER-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PER-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR RADIO-SET RB_Currency IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RADIO-SET RB_Print IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       RB_Print:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET RB_Related IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       RB_Related:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET RB_Scope IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RADIO-SET RB_Status IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-148 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-149 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-150 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-151 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE REL-BRW IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       REL-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

ASSIGN 
       SEL-BRW:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SEL-BRW".

/* SETTINGS FOR BROWSE UNITS-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       UNITS-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ACC-BRW
/* Query rebuild information for BROWSE ACC-BRW
     _TblList          = "ims.ACCDEST"
     _FldNameList[1]   > ims.ACCDEST.Acc_Dest
"ACCDEST.Acc_Dest" "A/c Dest" ? "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE ACC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE AGT-BRW
/* Query rebuild information for BROWSE AGT-BRW
     _TblList          = "Temp-Tables.T-AGENTS"
     _FldNameList[1]   > Temp-Tables.T-AGENTS.Agt_Code
"T-AGENTS.Agt_Code" "Agent" "X(7)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"T-AGENTS.AgtName" "Agent Name" "X(45)" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE AGT-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRANCH-BRW
/* Query rebuild information for BROWSE BRANCH-BRW
     _TblList          = "ims.BRANCH"
     _FldNameList[1]   > ims.BRANCH.Br_Code
"BRANCH.Br_Code" "Brch.Cod" ? "character" ? ? ? ? ? 4 no ?
     _Query            is OPENED
*/  /* BROWSE BRANCH-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODUCT"
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" ? ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" ? "X(35)" "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PER-BRW
/* Query rebuild information for BROWSE PER-BRW
     _TblList          = "Temp-Tables.T-PERSONS"
     _FldNameList[1]   > Temp-Tables.T-PERSONS.PIN
"T-PERSONS.PIN" ? ">>>>>>>>9" "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"T-Persons.ByRelation" "Rel" "yes/" ? ? ? ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"T-PERSONS.FirstName +  "" ""  +  (IF (T-PERSONS.Father <> """") THEN (T-PERSONS.Father +  "" "" ) ELSE ( """" )) + T-PERSONS.Family +  (IF (T-PERSONS.Maiden <>  "" "" ) THEN ( "" ("" + T-PERSONS.Maiden +  "")""  ) ELSE (""""))" "Person's  Full Name" "X(50)" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE PER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE REL-BRW
/* Query rebuild information for BROWSE REL-BRW
     _TblList          = "ims.RELATIONS,ims.PERSONS OF ims.RELATIONS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ims.RELATIONS.PIN = 0"
     _FldNameList[1]   > ims.RELATIONS.To_PIN
"RELATIONS.To_PIN" " To  PIN" ">>>>>>>>>9" "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.RELATIONS.Relation
"RELATIONS.Relation" "Rel" " X(1)" "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"PERSONS.FirstName +  "" ""  +  ( IF (PERSONS.Father <>  """" ) THEN (PERSONS.Father +  "" "" ) ELSE (""""))  + PERSONS.Family +  ( IF (PERSONS.Maiden <>  """" ) THEN (""("" + PERSONS.Maiden + "")"") ELSE (""""))" "Related Person / Entity" "X(52)" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE REL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW
/* Query rebuild information for BROWSE SEL-BRW
     _TblList          = "Temp-Tables.T-SELECTED"
     _FldNameList[1]   > Temp-Tables.T-SELECTED.Code
"T-SELECTED.Code" " Print" "X(5)" "character" 15 9 4 9 15 ? no ?
     _Query            is OPENED
*/  /* BROWSE SEL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNITS-BRW
/* Query rebuild information for BROWSE UNITS-BRW
     _TblList          = "ims.UNITS"
     _Options          = "NO-LOCK"
     _Where[1]         = "LOOKUP(UNITS.Unit_ID, LC_UnitsCodes) > 0"
     _FldNameList[1]   > ims.UNITS.Unit_ID
"UNITS.Unit_ID" "Issu. Unit" ? "character" ? ? ? ? ? ? no ""
     _Query            is OPENED
*/  /* BROWSE UNITS-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Insurance Portfolio Analysis */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Insurance Portfolio Analysis */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ACC-BRW
&Scoped-define SELF-NAME ACC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW MAIN-FRAME
ON ENTRY OF ACC-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF ACC-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW MAIN-FRAME
ON VALUE-CHANGED OF ACC-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE ACCDEST THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF LC_AccDest <> ACCDEST.Acc_Dest THEN DO:
         ASSIGN LC_AccDest = ACCDEST.Acc_Dest
                LC_Desc:LABEL = "A/c Dest"
                LC_Desc:SCREEN-VALUE = ACCDEST.Dest_Name
                LC_Desc:TOOLTIP = "A/c Destination"
                MAIN-BRW:TOOLTIP = ACCDEST.Dest_Name + " Products".
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Acc_Dest = LC_AccDest NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AGT-BRW
&Scoped-define SELF-NAME AGT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGT-BRW MAIN-FRAME
ON DELETE-CHARACTER OF AGT-BRW IN FRAME MAIN-FRAME
DO:
   DELETE T-AGENTS.
   OPEN QUERY AGT-BRW 
          FOR EACH T-AGENTS.
   DISPLAY AGT-BRW WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGT-BRW MAIN-FRAME
ON VALUE-CHANGED OF AGT-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-AGENTS THEN DO:
      iFileType = 1.
      ENABLE Bn_SavePolicies WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE Bn_SavePolicies WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LoadFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LoadFile MAIN-FRAME
ON CHOOSE OF Bn_LoadFile IN FRAME MAIN-FRAME /* Load */
DO:
  RUN LoadFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Run MAIN-FRAME
ON CHOOSE OF Bn_Run IN FRAME MAIN-FRAME /* Extract */
DO:
   IF LI_NbrSelected = 0 THEN DO:
      MESSAGE "No Product is Selected!" SKIP(1)
              "Please Select one or more Product and Retry." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   IF cReportHeader = "" THEN DO:
      MESSAGE "No Header was Entered for your Report!" SKIP(1)
              "Please Enter Header and Retry." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      APPLY "ENTRY" TO cReportHeader.
      RETURN NO-APPLY.
   END.
   IF CAN-FIND (FIRST T-POLICIES WHERE T-POLICIES.Pol_SerNo > 0 NO-LOCK) THEN DO:
      LL_Work = no.
      MESSAGE "Data Already Extracted!" SKIP(1)
              "Would you like to Run another Query?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   RUN ProcessLogic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SavePolicies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SavePolicies MAIN-FRAME
ON CHOOSE OF Bn_SavePolicies IN FRAME MAIN-FRAME /* Save */
DO:
  RUN SaveFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Stop MAIN-FRAME
ON CHOOSE OF Bn_Stop IN FRAME MAIN-FRAME /* Stop */
DO:
   RUN StopProcess.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRANCH-BRW
&Scoped-define SELF-NAME BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-FRAME
ON ENTRY OF BRANCH-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF BRANCH-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-FRAME
ON VALUE-CHANGED OF BRANCH-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE BRANCH THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF LC_Branch <> BRANCH.Br_Code THEN DO:
         ASSIGN LC_Branch = BRANCH.Br_Code
                LC_Desc:LABEL = "Branch"
                LC_Desc:SCREEN-VALUE = BRANCH.Eng_Desc
                LC_Desc:TOOLTIP = "Branch Description"
                MAIN-BRW:TOOLTIP = BRANCH.Eng_Desc + " Products".
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Br_Code = LC_Branch NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_AddOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_AddOne MAIN-FRAME
ON CHOOSE OF B_AddOne IN FRAME MAIN-FRAME /* Add Selected Relation Only */
DO:
   IF NOT LL_AddAll THEN DO:
      RUN AddPerson (LI_RelPIN, yes).
      IF RB_Related = 2 THEN DO:
         FOR EACH B-RELATIONS WHERE B-RELATIONS.PIN = LI_RelPIN NO-LOCK:
             RUN AddPerson (B-RELATIONS.To_PIN, yes).
         END.
      END.
   END.
   ELSE DO:
      GET FIRST REL-BRW.
      DO WHILE AVAILABLE RELATIONS:
         LI_RelPIN = RELATIONS.To_PIN.
         RUN AddPerson (LI_RelPIN, yes).
         IF RB_Related = 2 THEN DO:
            FOR EACH B-RELATIONS WHERE B-RELATIONS.PIN = LI_RelPIN NO-LOCK:
                RUN AddPerson (B-RELATIONS.To_PIN, yes).
            END.
         END.
         GET NEXT REL-BRW.
      END.
   END.
   OPEN QUERY PER-BRW 
          FOR EACH T-PERSONS.
   REPOSITION PER-BRW TO RECID PER-RECID. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll MAIN-FRAME
ON CHOOSE OF B_DeSelectAll IN FRAME MAIN-FRAME /* << */
DO:
   FOR EACH T-SELECTED:
       DELETE T-SELECTED.
   END.
   LI_NbrSelected  = 0.
   DISABLE B_DeSelectAll B_DeSelectOne 
           WITH FRAME MAIN-FRAME.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectOne MAIN-FRAME
ON CHOOSE OF B_DeSelectOne IN FRAME MAIN-FRAME /* < */
DO:
   LC_Work = T-SELECTED.Code.
   FIND CURRENT T-SELECTED EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-SELECTED THEN DO:
      DISABLE B_Print WITH FRAME MAIN-FRAME.
      DELETE T-SELECTED.
      LI_NbrSelected  = LI_NbrSelected - 1.
      OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
      FIND LAST T-SELECTED WHERE T-SELECTED.Tbl_Name = ""
                              AND T-SELECTED.Code <= LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE T-SELECTED THEN DO:
         REPOSITION SEL-BRW TO RECID RECID(T-SELECTED).
         APPLY "ENTRY" TO SEL-BRW.
      END.
      ELSE 
         DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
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
   CASE RB_Print:
        WHEN 1 THEN DO:
             RUN ExportToExcel.
         END.
        WHEN 2 THEN DO:
             RUN ExportByAgtToExcel.
         END.
        WHEN 3 THEN DO:
             RUN ExportByPINToExcel.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SaveQuery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SaveQuery MAIN-FRAME
ON CHOOSE OF B_SaveQuery IN FRAME MAIN-FRAME /* Save */
DO:
   IF LI_NbrSelected = 0 THEN DO:
      MESSAGE "No Product is Selected!" SKIP(1)
              "Please Selec one or more Product and Retry." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   RUN SaveQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectAll MAIN-FRAME
ON CHOOSE OF B_SelectAll IN FRAME MAIN-FRAME /* >> */
DO:
   RUN SelectAll.
   DISABLE B_Print WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectOne MAIN-FRAME
ON CHOOSE OF B_SelectOne IN FRAME MAIN-FRAME /* > */
DO:
   IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Code = PRODUCT.Product NO-LOCK)
      THEN DO:
      DISABLE B_Print WITH FRAME MAIN-FRAME.
      CREATE T-SELECTED.
      ASSIGN T-SELECTED.Code = PRODUCT.Product
             LI_NbrSelected  = LI_NbrSelected + 1.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
   DISABLE B_SelectOne WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Print MAIN-FRAME
ON VALUE-CHANGED OF CB_Print IN FRAME MAIN-FRAME
DO:
   ASSIGN CB_Print.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cReportHeader
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cReportHeader MAIN-FRAME
ON LEAVE OF cReportHeader IN FRAME MAIN-FRAME /* Header */
DO:
   ASSIGN cReportHeader.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent MAIN-FRAME
ON HELP OF LC_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
   RUN help\Agents.w (no, input-output LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1,LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent MAIN-FRAME
ON LEAVE OF LC_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          LC_Agent = CAPS(LC_Agent:SCREEN-VALUE)
          LC_Agent:SCREEN-VALUE = LC_Agent.
   IF LC_Work <> {&SELF-NAME} THEN 
      DISABLE B_Print WITH FRAME MAIN-FRAME.
   ASSIGN LC_Agent = CAPS(LC_Agent:SCREEN-VALUE)
          LC_Agent:SCREEN-VALUE = LC_Agent.
   IF LC_Agent <> "" THEN DO:
      RUN lib\GetAName.p (LC_Agent, no, OUTPUT LC_AgtDes).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      FIND T-AGENTS WHERE T-AGENTS.Agt_Code = LC_Agent NO-LOCK NO-ERROR.
      IF NOT AVAILABLE T-AGENTS THEN DO:
         FIND AGENT WHERE AGENT.Agt_Code = LC_Agent NO-LOCK NO-ERROR.
         CREATE T-AGENTS.
         BUFFER-COPY   AGENTS
                  TO T-AGENTS
              ASSIGN T-AGENTS.AgtName = LC_AgtDes.
         OPEN QUERY AGT-BRW 
                FOR EACH T-AGENTS.
         DISPLAY AGT-BRW WITH FRAME MAIN-FRAME.
         ENABLE  AGT-BRW WITH FRAME MAIN-FRAME.
      END.
   END.
   ASSIGN LC_Agent  = ""
          LC_AgtDes = "".
   DISPLAY LC_Agent WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Select MAIN-FRAME
ON VALUE-CHANGED OF LC_Select IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Select.
   RUN SetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_From
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_From MAIN-FRAME
ON LEAVE OF LD_From IN FRAME MAIN-FRAME /* Between */
DO:
   ASSIGN LD_From NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
   IF LD_From = ? OR LD_From > TODAY THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LD_FromDate = LD_From
          LD_ResDate  = LD_FromDate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate MAIN-FRAME
ON LEAVE OF LD_ToDate IN FRAME MAIN-FRAME /* and */
DO:
   ASSIGN LD_ToDate NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
   IF LD_ToDate = ? OR 
      LD_ToDate < LD_From THEN DO:
      MESSAGE "Cannot be < From Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-FRAME
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
   RUN help\Persons.w (no, "", input-output LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1,LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-FRAME
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
   ASSIGN LI_PIN.
   IF LI_PIN = 0 THEN RETURN.
   RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_AgtDes).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   RUN AddPerson (LI_PIN, no).
   OPEN QUERY PER-BRW 
          FOR EACH T-PERSONS.
   DISPLAY PER-BRW WITH FRAME MAIN-FRAME.
   ENABLE  PER-BRW WITH FRAME MAIN-FRAME.
   ASSIGN LI_PIN  = 0
          LC_AgtDes = "".
   DISPLAY LI_PIN WITH FRAME MAIN-FRAME.
   REPOSITION PER-BRW TO RECID LR_Recid.
   APPLY "VALUE-CHANGED" TO PER-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AddAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AddAll MAIN-FRAME
ON VALUE-CHANGED OF LL_AddAll IN FRAME MAIN-FRAME /* Add ALL Related Persons */
DO:
   ASSIGN LL_AddAll
          B_AddOne:TOOLTIP = (IF LL_AddAll THEN "Add ALL Related Persons" ELSE "Add Selected Person")
          B_AddOne:TOOLTIP = B_AddOne:TOOLTIP + " " +
                             ENTRY(RB_Related, "Only,Along with Own Relations").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AgentName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AgentName MAIN-FRAME
ON VALUE-CHANGED OF LL_AgentName IN FRAME MAIN-FRAME /* Agent Name */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Ceded
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Ceded MAIN-FRAME
ON VALUE-CHANGED OF LL_Ceded IN FRAME MAIN-FRAME /* Print Ceded Data */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_IntrodName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_IntrodName MAIN-FRAME
ON VALUE-CHANGED OF LL_IntrodName IN FRAME MAIN-FRAME /* Intoducer Name */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Period
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Period MAIN-FRAME
ON VALUE-CHANGED OF LL_Period IN FRAME MAIN-FRAME /* Policy Lifetime */
DO:
   ASSIGN LL_Period.
   IF LL_Period THEN DO:
      HIDE cPeriod LD_From LD_ToDate IN FRAME MAIN-FRAME. 
      ENABLE RB_Status WITH FRAME MAIN-FRAME.
      ASSIGN LD_ResDate = ?
             LD_ToDate  = TODAY.
   END.
   ELSE DO:
      ASSIGN RB_Status = "A".
      DISPLAY cPeriod LD_From LD_ToDate RB_Status WITH FRAME MAIN-FRAME.
      ENABLE  LD_From LD_ToDate WITH FRAME MAIN-FRAME.
      DISABLE RB_Status WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LD_From.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_TypeArea
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_TypeArea MAIN-FRAME
ON VALUE-CHANGED OF LL_TypeArea IN FRAME MAIN-FRAME /* Agent Type + Area */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_SelectAll B_SelectOne {&LIST-5} WITH FRAME MAIN-FRAME.
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO MAIN-BRW.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PRODUCT THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF CAN-FIND(T-SELECTED WHERE T-SELECTED.Tbl_Name = "" 
                               AND T-SELECTED.Code = PRODUCT.Product NO-LOCK) THEN
         DISABLE B_SelectOne WITH FRAME MAIN-FRAME.
      ELSE 
         ENABLE B_SelectOne WITH FRAME MAIN-FRAME.
      ASSIGN LC_Desc:LABEL = "Product"
             LC_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc
             LC_Desc:TOOLTIP = "Product Description".
   END.
   ELSE DO:
      DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PER-BRW
&Scoped-define SELF-NAME PER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PER-BRW MAIN-FRAME
ON DELETE-CHARACTER OF PER-BRW IN FRAME MAIN-FRAME
DO:
   DELETE T-PERSONS.
   OPEN QUERY PER-BRW 
          FOR EACH T-PERSONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PER-BRW MAIN-FRAME
ON ENTRY OF PER-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE {&LIST-5} WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PER-BRW MAIN-FRAME
ON VALUE-CHANGED OF PER-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-PERSONS THEN DO:
      OPEN QUERY REL-BRW 
             FOR EACH RELATIONS WHERE RELATIONS.PIN = T-PERSONS.PIN NO-LOCK,
                 EACH PERSONS WHERE PERSONS.PIN = RELATIONS.To_PIN NO-LOCK.
      ASSIGN PER-RECID = RECID(T-PERSONS)
             iFileType = 2
             REL-BRW:TITLE = "Related to " + T-PERSONS.FirstName + " " + T-PERSONS.Family.
      DISPLAY REL-BRW {&LIST-6} WITH FRAME MAIN-FRAME.
      ENABLE REL-BRW Bn_SavePolicies WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      PER-RECID = ?.
      HIDE REL-BRW {&LIST-6} IN FRAME MAIN-FRAME.
      DISABLE Bn_SavePolicies WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Currency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Currency MAIN-FRAME
ON VALUE-CHANGED OF RB_Currency IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Currency.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Print MAIN-FRAME
ON VALUE-CHANGED OF RB_Print IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Print.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Related
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Related MAIN-FRAME
ON VALUE-CHANGED OF RB_Related IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Related.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Scope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Scope MAIN-FRAME
ON VALUE-CHANGED OF RB_Scope IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Scope.
   CASE RB_Scope:
        WHEN "1" THEN DO:
             HIDE LC_Agent LI_PIN AGT-BRW PER-BRW {&LIST-6} RB_Related
               IN FRAME MAIN-FRAME.
         END.
        WHEN "2" THEN DO:
             HIDE LI_PIN PER-BRW {&LIST-6} RB_Related IN FRAME MAIN-FRAME.
             DISPLAY LC_Agent AGT-BRW WITH FRAME MAIN-FRAME.
             ENABLE  LC_Agent AGT-BRW WITH FRAME MAIN-FRAME.
             APPLY "ENTRY" TO LC_Agent.
         END.
        WHEN "3" THEN DO:
             HIDE LC_Agent AGT-BRW IN FRAME MAIN-FRAME.
             DISPLAY LI_PIN PER-BRW RB_Related WITH FRAME MAIN-FRAME.
             ENABLE  LI_PIN PER-BRW RB_Related WITH FRAME MAIN-FRAME.
             APPLY "ENTRY" TO LI_PIN.
         END.
   END CASE.
   ENABLE Bn_Run WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Status MAIN-FRAME
ON VALUE-CHANGED OF RB_Status IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Status.
   CASE RB_Status:
        WHEN "A"  THEN ASSIGN cStatusList = ""
                              cStatusHdr  = "All Policies".
        WHEN "I"  THEN ASSIGN cStatusList = "IAS"
                              cStatusHdr  = "In Force Policies".
        WHEN "S"  THEN ASSIGN cStatusList = "S"
                              cStatusHdr  = "Suspended Policies".
        WHEN "C"  THEN ASSIGN cStatusList = "C"
                              cStatusHdr  = "Cancelled Policies".
        WHEN "X"  THEN ASSIGN cStatusList = "XD"
                              cStatusHdr  = "Expired Policies".
        WHEN "N"  THEN ASSIGN cStatusList = "CDX"
                              cStatusHdr  = "All Not In Force Policies".
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME REL-BRW
&Scoped-define SELF-NAME REL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REL-BRW MAIN-FRAME
ON ENTRY OF REL-BRW IN FRAME MAIN-FRAME /* Related Persons */
DO:
   DISABLE Bn_SavePolicies WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REL-BRW MAIN-FRAME
ON VALUE-CHANGED OF REL-BRW IN FRAME MAIN-FRAME /* Related Persons */
DO:
   IF AVAILABLE RELATIONS THEN DO:
      LI_RelPIN = RELATIONS.To_PIN.
      ENABLE {&LIST-5} WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      LI_RelPIN = 0.
      DISABLE {&LIST-5} WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW
&Scoped-define SELF-NAME SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON ENTRY OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_SelectAll B_SelectOne {&LIST-5} WITH FRAME MAIN-FRAME.
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO SEL-BRW.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON RETURN OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON VALUE-CHANGED OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-SELECTED THEN DO:
      ENABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
      FIND PRODUCT WHERE PRODUCT.Product = T-SELECTED.Code NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN DO:
         ASSIGN LC_Desc:LABEL = "Product"
                LC_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc
                LC_Desc:TOOLTIP = "Product Description".
      END.
   END.
   ELSE DO:
      DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNITS-BRW
&Scoped-define SELF-NAME UNITS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW MAIN-FRAME
ON ENTRY OF UNITS-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF UNITS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW MAIN-FRAME
ON VALUE-CHANGED OF UNITS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE UNITS THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF LC_Unit <> UNITS.Unit_ID THEN DO:
         ASSIGN LC_Unit = UNITS.Unit_ID
                LC_Desc:LABEL = "Issuing Unit"
                LC_Desc:SCREEN-VALUE = UNITS.Unit_Name
                LC_Desc:TOOLTIP = "Issuing Unit"
                MAIN-BRW:TOOLTIP = "Products Issued by " + UNITS.Unit_Name.
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Issue_Unit = LC_Unit NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ACC-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   LI_NbrSelected = 0.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   ASSIGN LL_Work = RB_Currency:REPLACE(LC_LCDesc,"", "Local")
          LL_Work = RB_Currency:REPLACE(LC_CCDesc, "", "Control").
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddPerson MAIN-FRAME 
PROCEDURE AddPerson :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iPIN  AS INT NO-UNDO.
DEF INPUT PARAMETER lRel  AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND T-PERSONS WHERE T-PERSONS.PIN = iPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-PERSONS THEN DO:
      FIND B-PERSONS WHERE B-PERSONS.PIN = iPIN NO-LOCK NO-ERROR.
      CREATE T-PERSONS.
      BUFFER-COPY B-PERSONS
               TO T-PERSONS
           ASSIGN T-PERSONS.ByRelation = lRel.
      LR_RECID = RECID(T-PERSONS).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ByAGent MAIN-FRAME 
PROCEDURE ByAGent :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-AGENTS NO-LOCK,
       EACH POLCOM WHERE POLCOM.Agt_Code = T-AGENTS.Agt_Code
                     AND POLCOM.Rec_Type = "1" NO-LOCK,
       EACH T-SELECTED WHERE T-SELECTED.Tbl_Name = ""
                         AND T-SELECTED.Code = POLCOM.Product NO-LOCK,
       EACH PRODUCT    WHERE PRODUCT.Product = POLCOM.Product NO-LOCK,
       EACH CURRENCY   WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
       cMsg1 = "Agent: " + T-AGENTS.Agt_Code + ", Product: " + T-SELECTED.Code.
       DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       RUN CheckStatus (OUTPUT LL_Work).
       IF LL_Work THEN DO:
          RUN ProcessPolicy.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ByPerson MAIN-FRAME 
PROCEDURE ByPerson :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-PERSONS NO-LOCK,
       EACH POLCOM WHERE POLCOM.PIN = T-PERSONS.PIN
                     AND POLCOM.Rec_Type = "1" NO-LOCK,
       EACH T-SELECTED WHERE T-SELECTED.Tbl_Name = ""
                         AND T-SELECTED.Code = POLCOM.Product NO-LOCK,
       EACH PRODUCT    WHERE PRODUCT.Product = POLCOM.Product NO-LOCK,
       EACH CURRENCY   WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
       cMsg1 = "Person: " + TRIM(STRING(T-PERSONS.PIN)) + ", Product: " + T-SELECTED.Code.
       DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       RUN CheckStatus (OUTPUT LL_Work).
       IF LL_Work THEN DO:
          RUN ProcessPolicy.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ByProduct MAIN-FRAME 
PROCEDURE ByProduct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-SELECTED NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = T-SELECTED.Code NO-LOCK:
       cMsg1 = "Selecting: " + T-SELECTED.Code.
       DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
       FOR EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                         AND POLCOM.Product  = T-SELECTED.Code NO-LOCK,
           EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
           PROCESS EVENTS.
           IF LL_Stopped THEN LEAVE.
           RUN CheckStatus (OUTPUT LL_Work).
           IF LL_Work THEN DO:
              RUN ProcessPolicy.
           END.
       END. 
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Waiting for Excel, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\reports\PoliciesList01.xls", GL_Develop)
          cXLSFile    = GC_Dir + "PoliciesList01.xls"
          cXLSCaption = "List of Policies as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
   HIDE cMsg1 IN FRAME MAIN-FRAME.
END.
RETURN "".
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckStatus MAIN-FRAME 
PROCEDURE CheckStatus :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER lConsider   AS LOG  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN lConsider = no.
   IF NOT LL_Period THEN DO:
      IF POLCOM.FirstInception > LD_ToDate THEN DO:
         IF GC_Codir <> "SNA" THEN RETURN "".
         IF LOOKUP(POLCOM.Product,"GRH,GRL,GRA") = 0 THEN RETURN "".
      END.
   END.
   IF cStatusList = "" THEN DO:
      lConsider = yes.
      RETURN "".
   END.
   IF INDEX(cStatusList, POLCOM.Status_Code) > 0 THEN DO:
      IF INDEX("IAS",POLCOM.Status_Code) > 0 THEN DO:
         IF LL_Period THEN DO:
            IF POLCOM.Expiry <= TODAY THEN RETURN "".
         END.
         ELSE DO:
            IF POLCOM.Expiry <= LD_From THEN RETURN "".
         END.
      END.
      lConsider = yes.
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
  DISPLAY RB_Currency LC_Select RB_Status RB_Scope LC_Desc LL_Period 
          LL_AgentName LL_TypeArea LL_IntrodName cReportHeader CB_Print iNbrPol 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Help B_Done RB_Currency LC_Select MAIN-BRW SEL-BRW Bn_LoadFile 
         RB_Status RB_Scope LL_Period LL_AgentName Bn_Run LL_TypeArea 
         LL_IntrodName cReportHeader CB_Print 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportByAgtToExcel MAIN-FRAME 
PROCEDURE ExportByAgtToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportByPINToExcel MAIN-FRAME 
PROCEDURE ExportByPINToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName   AS CHAR NO-UNDO.
DEF VAR cPolSeq     AS CHAR NO-UNDO.
DEF VAR cPHolder    AS CHAR NO-UNDO.
DEF VAR cInsured    AS CHAR NO-UNDO.
DEF VAR cAgent      AS CHAR NO-UNDO.
DEF VAR cAgtType    AS CHAR NO-UNDO.
DEF VAR cAgtArea    AS CHAR NO-UNDO.
DEF VAR cIntroducer AS CHAR NO-UNDO.
DEF VAR cCategory   AS CHAR NO-UNDO.
DEF VAR cPolStatus  AS CHAR NO-UNDO.
DEF VAR cStatusDate AS CHAR NO-UNDO.
DEF VAR cReason     AS CHAR NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR cCurrency   AS CHAR NO-UNDO.
DEF VAR cGender     AS CHAR NO-UNDO.
DEF VAR cMarital    AS CHAR NO-UNDO.
DEF VAR cRenewal    AS CHAR NO-UNDO.
DEF VAR cActivity   AS CHAR NO-UNDO.
DEF VAR cPrint      AS CHAR NO-UNDO.
DEF VAR cAdrLocation  AS CHAR NO-UNDO.
DEF VAR cRiskLocation AS CHAR NO-UNDO.
DEF VAR cAddColumn    AS CHAR NO-UNDO.
DEF VAR cReportScope  AS CHAR NO-UNDO.
DEF VAR cReportNotes  AS CHAR NO-UNDO.
DEF VAR cColumnName   AS CHAR NO-UNDO.
DEF VAR cAddress      AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = GC_Dir + "PoliciesList01.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0
          cMsg1  = "Exporting Data, Please wait..."
          iNbrPol:LABEL = "#Remaining"
          cPrint = SUBSTR(CB_Print,1,1).
   CASE cPrint:
         WHEN "1" THEN ASSIGN cColumnName = "Profession / Activity".
         WHEN "2" THEN ASSIGN cColumnName = "Address Location".
         WHEN "3" THEN ASSIGN cColumnName = "Risk Location".
         WHEN "4" THEN ASSIGN cColumnName = "Full Address".
   END CASE.
   
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH T-POLICIES NO-LOCK,
       EACH POLCOM  WHERE POLCOM.Pol_SerNo = T-POLICIES.Pol_SerNo NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product  = POLCOM.Product NO-LOCK,
       EACH BRANCH  WHERE PRODUCT.Br_Code  = BRANCH.Br_Code NO-LOCK:
       IF PRODUCT.Open_Cover THEN
          ASSIGN cPolSeq = "C#" + STRING(POLCOM.Policy_Seq,"9999")
                 cRenewal = "New".
       ELSE
          ASSIGN LC_Work = STRING(POLCOM.Policy_Seq,"9999")
                 cRenewal = (IF POLCOM.Policy_Seq < 100 THEN "New" ELSE "Renewal")
                 cPolSeq = " " + SUBSTR(LC_Work,1,2). /* + "-" + SUBSTR(LC_Work,3,2). */
       ASSIGN i = INDEX("LNHM", PRODUCT.Category) + 1
              cCategory = ENTRY(i,"Unknown,Life,Non Life,Health,Marine")
              cReason   = "".
       IF GC_CoDir = "Nisr" THEN
          RUN lib\GetPName.p (POLCOM.PIN,    no, OUTPUT cPHolder).
       ELSE
          RUN lib\GetPSName.p (POLCOM.PIN,    no, OUTPUT cPHolder).
       cPHolder = TRIM(STRING(POLCOM.PIN)) + " - " + cPHolder.
       IF PRODUCT.Group_Pol OR
          POLCOM.InsPIN = 0 THEN DO:
          ASSIGN cInsured = ""
                 cGender  = ""
                 cMarital = ""
                 cActivity = "".
          FIND C-PERSONS WHERE C-PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
          IF AVAILABLE C-PERSONS THEN DO:
             cGender = ENTRY(INDEX("MFBIHJO", C-PERSONS.Gender) + 1, "Unknown,Male,Female,Bank,Insurance,Holding,Joint,Company").
             RUN lib\GetFFull.p ("Activity", C-PERSONS.BA_Code, "0", no, OUTPUT cActivity).
             cActivity = "A/" + C-PERSONS.BA_Code + " - " + ENTRY(2,cActivity).
          END.
       END.
       ELSE DO:
          IF GC_CoDir = "Nisr" THEN
             RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT cInsured).
          ELSE
             RUN lib\GetPSName.p (POLCOM.InsPIN, no, OUTPUT cInsured).
          ASSIGN cInsured = TRIM(STRING(POLCOM.InsPIN)) + " - " + cInsured
                 cGender  = ""
                 cActivity = "".
          FIND C-PERSONS WHERE C-PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
          IF AVAILABLE C-PERSONS THEN DO:
             cGender = ENTRY(INDEX("MFBIHJO", C-PERSONS.Gender) + 1, "Unknown,Male,Female,Bank,Insurance,Holding,Joint,Company").
             IF INDEX("MF",C-PERSONS.Gender) > 0 THEN DO:
                RUN lib\GetProf.p (C-PERSONS.Prof_Code, no, OUTPUT cActivity).
                cActivity = TRIM(STRING(C-PERSONS.Prof_Code)) + " - " + ENTRY(1,cActivity).
                RUN lib\GetFFull.p ("Marital", C-PERSONS.Marital, "0", no, OUTPUT cMarital).
                cMarital = C-PERSONS.Marital + " - " + ENTRY(2,cMarital).
             END.
             ELSE DO:
                RUN lib\GetFFull.p ("Activity", C-PERSONS.BA_Code, "0", no, OUTPUT cActivity).
                cActivity = C-PERSONS.BA_Code + " - " + ENTRY(2,cActivity).
             END.
          END.
       END.
       RUN lib\GetFFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT cPolStatus).
       cPolStatus = ENTRY(2, cPolStatus).
       IF INDEX("IX", POLCOM.Status_Code) > 0 THEN
          cStatusDate = "".
       ELSE
          cStatusDate = " " + STRING(POLCOM.Expiry,"99/99/9999").
       IF INDEX("C", POLCOM.Status_Code) > 0 AND
          POLCOM.CancelReason <> "" THEN DO:
          RUN lib\GetFFull.p ("_CANCEL-REASON", POLCOM.CancelReason, "0", no, OUTPUT cReason).
          cReason = ENTRY(2, cReason).
       END.
       ASSIGN cAgent = POLCOM.Agt_Code
              cIntroducer = POLCOM.IntrodAgt
              cAgtType = POLCOM.Agt_Type
              cAgtArea = POLCOM.Agt_Area.
       IF LL_TypeArea THEN DO:
          RUN lib\GetFFull.p ("AGENT TYPE", POLCOM.Agt_Type, "0", no, OUTPUT cAgtType).
          cAgtType = ENTRY(2, cAgtType).
          RUN lib\GetFFull.p ("AGENT AREA", POLCOM.Agt_Area, "0", no, OUTPUT cAgtArea).
          cAgtArea = ENTRY(2, cAgtArea).
       END.
       IF LL_AgentName THEN DO:
          RUN lib\GetAName.p (POLCOM.Agt_Code, no, OUTPUT cAgent).
          cAgent = POLCOM.Agt_Code + " - " + cAgent.
       END.
       IF LL_IntrodName THEN DO:
          RUN lib\GetAName.p (POLCOM.IntrodAgt, no, OUTPUT cIntroducer).
          cIntroducer = POLCOM.IntrodAgt + " - " + cIntroducer.
       END.
       ASSIGN cAdrLocation = ""
              cAddress = "".
       IF POLCOM.Adr_Seq = 0 THEN DO:
          ASSIGN cAdrLocation = "NA - No Legal Address".
       END. 
       ELSE DO:
          FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN
                         AND ADDRESS.Adr_Seq = POLCOM.Adr_Seq NO-LOCK NO-ERROR.
          IF NOT AVAILABLE ADDRESS THEN DO:
             ASSIGN cAdrLocation = "ANF - Address Not Found".
          END.
          ELSE DO:
             RUN lib\GetLoc.p (ADDRESS.Loc_Code, no, OUTPUT cAdrLocation).
             ASSIGN cAdrLocation = ADDRESS.Loc_Code + " - " + cAdrLocation
                    cAddress = ADDRESS.Adr_Line1 + 
                               (IF ADDRESS.Adr_Line2 = "" THEN ""
                                   ELSE (" - " + ADDRESS.Adr_Line2)) +
                               (IF ADDRESS.Adr_Line3 = "" THEN ""
                                   ELSE (" - " + ADDRESS.Adr_Line3)) +
                               (IF ADDRESS.Adr_Pobox = "" THEN ""
                                   ELSE (" P.O.Box: " + ADDRESS.Adr_Pobox)).
             IF ADDRESS.Adr_Fax[1] <> "" OR
                ADDRESS.Adr_Fax[2] <> "" OR 
                ADDRESS.Adr_Fax[3] <> "" THEN DO:
                cAddress = cAddress + " Fax: " + ADDRESS.Adr_Fax[1] + " " +
                           ADDRESS.Adr_Fax[2] + " " + ADDRESS.Adr_Fax[3].
             END.
             IF ADDRESS.Adr_Phone[1] <> "" OR
                ADDRESS.Adr_Phone[2] <> "" OR 
                ADDRESS.Adr_Phone[3] <> "" THEN DO:
                cAddress = cAddress + " Phone: " + ADDRESS.Adr_Phone[1] + " " +
                           ADDRESS.Adr_Phone[2] + " " + ADDRESS.Adr_Phone[3].
             END.
          END.
       END.
       CASE cPrint:
            WHEN "1" THEN ASSIGN cAddColumn = cActivity.
            WHEN "2" THEN DO:
                 ASSIGN cAddColumn = cAdrLocation.
             END.
            WHEN "3" THEN DO:
                 cRiskLocation = cAdrLocation.
                 FIND FIRST POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
                 IF AVAILABLE POLSMA THEN DO:
                    RUN lib\GetLoc.p (POLSMA.Loc_Code, no, OUTPUT cRiskLocation).
                    cRiskLocation = POLSMA.Loc_Code + " - " + cRiskLocation.
                 END.
                 ASSIGN cAddColumn = cRiskLocation.
             END.
            WHEN "4" THEN DO:
                 cAddColumn = cAddress.
             END.
       END CASE.
       EXPORT STREAM X-STREAM DELIMITER ","
              TRIM(POLCOM.Product)
              POLCOM.Policy_No
              cPolSeq
              cPHolder
              cInsured
              cGender
              cMarital
              cRenewal
              (IF POLCOM.Src_of_Bus = "0" THEN "Direct" ELSE "Accepted")
              cAgent
              cAgtType
              cAgtArea
              cIntroducer
              BRANCH.Eng_Desc
              cCategory
              POLCOM.Pay_Frq
              POLCOM.Und_Yr
              " " + STRING(POLCOM.Inception,"99/99/9999")
              " " + (IF POLCOM.Expiry = ? THEN "" ELSE STRING(POLCOM.Expiry,"99/99/9999"))
              cPolStatus
              cStatusDate
              cReason
              T-POLICIES.CurDesc
              /* Requested by SNA-Labib on 6/9/2000 */
              POLCOM.Net_Premium
              POLCOM.Net_Frq
              POLCOM.Net_Period 
              T-POLICIES.Net[1]
              (T-POLICIES.Charges[1] + T-POLICIES.Cost[1])
              T-POLICIES.Total[1]
              T-POLICIES.Earned
              T-POLICIES.Reserves
              T-POLICIES.ComAmt[1]
              T-POLICIES.OSPremiums
              T-POLICIES.nClaims[1]
              T-POLICIES.OSClaims[1]
              T-POLICIES.PaidClaims[1]
              T-POLICIES.Recovered[1]
              (IF T-POLICIES.LossRatio[1] = ? THEN 0 ELSE T-POLICIES.LossRatio[1])
              T-POLICIES.Net[2]
              (T-POLICIES.Charges[2] + T-POLICIES.Cost[2])
              T-POLICIES.Total[2]
              T-POLICIES.ComAmt[2]
              T-POLICIES.nClaims[2]
              T-POLICIES.OSClaims[2]
              T-POLICIES.PaidClaims[2]
              T-POLICIES.Recovered[2]
              (IF T-POLICIES.LossRatio[2] = ? THEN 0 ELSE T-POLICIES.LossRatio[2])
              cAddColumn
              T-POLICIES.OSCommission
              T-POLICIES.CededPrm[1] WHEN LL_Ceded
              T-POLICIES.CededPrmCom[1] WHEN LL_Ceded
              T-POLICIES.CededPrmRes WHEN LL_Ceded
              T-POLICIES.CededClaims[1] WHEN LL_Ceded
              T-POLICIES.CededOSClaims[1] WHEN LL_Ceded
              T-POLICIES.CededPrm[2] WHEN LL_Ceded
              T-POLICIES.CededPrmCom[2] WHEN LL_Ceded
              T-POLICIES.CededClaims[2] WHEN LL_Ceded
              T-POLICIES.CededOSClaims[2] WHEN LL_Ceded
              .
       iXnRec = iXnRec + 1.
       ASSIGN cMsg2 = (IF LENGTH(cMsg2) < 65 THEN cMsg2 ELSE "") + ">"
              iNbrPol:SCREEN-VALUE = TRIM(STRING(iNbrPol - iXnRec,">>>,>>>,>>9")).
       DISPLAY cMsg2 WITH FRAME MAIN-FRAME.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   HIDE cMsg2 IN FRAME MAIN-FRAME.
   ASSIGN cFileName = GC_Dir + "PoliciesHdr01.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   ASSIGN cCurrency = ENTRY(RB_Currency, "C/Y," + LC_LCShort + "," + LC_CCShort)
          cReportScope = cStatusHdr
          cReportNotes = (IF LL_Period THEN "Period: Policy Lifetime" 
                             ELSE "Period: " + STRING(LD_From,"99/99/9999") + " - " + STRING(LD_ToDate, "99/99/9999")).
   EXPORT STREAM X-STREAM DELIMITER ","
          cReportHeader
          cCurrency
          .
   EXPORT STREAM X-STREAM DELIMITER ","
          cReportScope.
   EXPORT STREAM X-STREAM DELIMITER ","
          cReportNotes
          cColumnName
          (IF LL_Ceded THEN "Ceded Premiums" ELSE "")
          (IF LL_Ceded THEN "Commis/ Ceded Premiums" ELSE "")
          (IF LL_Ceded THEN "Ceded Premium Reserves" ELSE "")
          (IF LL_Ceded THEN "Ceded Net Claims" ELSE "")
          (IF LL_Ceded THEN "Ceded O/S Claims" ELSE "")
          (IF LL_Ceded THEN "Period Ceded Premiums" ELSE "")
          (IF LL_Ceded THEN "Period Com/ Ceded Prm" ELSE "")
          (IF LL_Ceded THEN "Period Ceded Net Claims" ELSE "")
          (IF LL_Ceded THEN "Period Ceded O/S Claims" ELSE "")
          .       
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "PoliciesHdr01.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "W,BG" /* Destination Sheet Column */
          cXLSNRec       = "4," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   ASSIGN iNbrPol:LABEL = "#Policies".
   DISPLAY iNbrPol WITH FRAME MAIN-FRAME.
   RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCededClaims MAIN-FRAME 
PROCEDURE GetCededClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER dClaims        LIKE SUBFYL.LC_Total NO-UNDO.
DEF INPUT  PARAMETER dOSClaims      LIKE SUBFYL.LC_Total NO-UNDO.
DEF OUTPUT PARAMETER dCededClaims   LIKE SUBFYL.LC_Total NO-UNDO.
DEF OUTPUT PARAMETER dCededOSClaims LIKE SUBFYL.LC_Total NO-UNDO.

DEF VAR i            AS INT  NO-UNDO.
DEF VAR dClaim       LIKE SUBFYL.LC_Total NO-UNDO.
DEF VAR dOSClaim     LIKE SUBFYL.LC_Total NO-UNDO.
DEF VAR dPct         AS DEC  NO-UNDO.
DEF VAR dFacPct      AS DEC  NO-UNDO.
DEF VAR dClaimPct    AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN RETURN "".
   ASSIGN dCededClaims = 0
          dFacPct = 0.
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = CLAIMS.Pol_SerNo
                     AND FACESS.PIN <> GI_CoPIN
                     AND FACESS.CSign = 0
                     AND FACESS.CSerNo = (B-POLCOM.Policy_Seq * 100) NO-LOCK:
       ASSIGN dFacPct = dFacPct + FACESS.CededPct.
   END.
   
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                      AND CLAIMRI.RecType    = "2" NO-LOCK,
       EACH CESSION WHERE CESSION.Product    = CLAIMS.Product
                      AND CESSION.Policy_No  = CLAIMS.Policy_No
                      AND CESSION.Pol_SerNo  = CLAIMS.Pol_SerNo
                      AND CESSION.CSerNo     = (B-POLCOM.Policy_Seq * 100)
                      AND CESSION.Rec_Sign   = "0" 
                      AND CESSION.Rec_Type   = "1"
                      AND CESSION.Class_Code = CLAIMRI.CoverClass 
                      AND CESSION.Path_Seq   = CLAIMRI.Path_Seq NO-LOCK:
       ASSIGN dClaim   = CLAIMRI.ClaimPaid + CLAIMRI.FeesPaid - CLAIMRI.RecovEval
              dOSClaim = (CLAIMRI.ClaimEval + CLAIMRI.FeesEval) - dClaim
              dPct     = 0.
       IF CESSION.QsPct > 0 THEN DO:
          RUN GetTTYCededClaim ("QS", CESSION.QsPct, OUTPUT dClaimPct).
          ASSIGN dCededClaims   = dCededClaims   + (dClaim   * dClaimPct / 100)
                 dCededOSClaims = dCededOSClaims + (dOSClaim * dClaimPct / 100).
        END.
        DO i = 1 TO 3:
           IF CESSION.SnSAR[i] > 0 THEN DO:
             dPct = CESSION.SnSAR[i] * 100 / CESSION.Sum_at_Risk.
             RUN GetTTYCededClaim ("S" + STRING(i,"9"), dPct, OUTPUT dClaimPct).
             ASSIGN dCededClaims   = dCededClaims   + (dClaim   * dClaimPct / 100)
                    dCededOSClaims = dCededOSClaims + (dOSClaim * dClaimPct / 100).
           END.
        END.
        DO i = 1 TO 3:
           IF CESSION.FoSAR[i] > 0 THEN DO:
             dPct = CESSION.FoSAR[i] * 100 / CESSION.Sum_at_Risk.
             RUN GetTTYCededClaim ("F" + STRING(i,"9"), dPct, OUTPUT dClaimPct).
             ASSIGN dCededClaims   = dCededClaims   + (dClaim   * dClaimPct / 100)
                    dCededOSClaims = dCededOSClaims + (dOSClaim * dClaimPct / 100).
           END.
        END.
   END.
   IF dFacPct > 0 THEN DO:
      ASSIGN dCededClaims   = dCededClaims   + (dClaim   * dFacPct / 100)
             dCededOSClaims = dCededOSClaims + (dOSClaim * dFacPct / 100).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCededPrem MAIN-FRAME 
PROCEDURE GetCededPrem :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER dCeded       LIKE SUBFYL.LC_Total NO-UNDO.
DEF OUTPUT PARAMETER dComOnCeded  LIKE SUBFYL.LC_Total NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.
DEF VAR dPrem        LIKE SUBFYL.LC_Total NO-UNDO.
DEF VAR dCom         LIKE SUBFYL.LC_Total NO-UNDO.
DEF VAR dPct         AS DEC  NO-UNDO.
DEF VAR lFac         AS LOG  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN dCeded = 0
          dComOnCeded = 0
          lFac = no.
   FOR EACH CESSION WHERE CESSION.Product   = SUBFYL.Product
                       AND CESSION.Policy_No = SUBFYL.Policy_No
                       AND CESSION.Pol_SerNo = SUBFYL.Pol_SerNo
                       AND CESSION.EndorsNo  = SUBFYL.Endors_No
                       AND CESSION.Rec_Type  = "1"
                       AND CESSION.Rec_Sign  < "4" NO-LOCK,
        EACH RIPATH WHERE RIPATH.Class_Code = CESSION.Class_Code
                      AND RIPATH.Path_Seq   = CESSION.Path_Seq NO-LOCK:
        IF CESSION.FacPct > 0 THEN lFac = yes.
        
        IF RIPATH.Nbr_Acc = 1 THEN DO:
           ASSIGN dAccPct = 100.
        END.
        ELSE DO:
           RUN GetPathAccPct.
        END.
        IF CESSION.QsPct > 0 THEN DO:
           RUN GetTTYCededPrm ("QS", CESSION.QsPct, OUTPUT dPrem, OUTPUT dCom).
           ASSIGN dCeded = dCeded + dPrem
                  dComOnCeded = dComOnCeded + dCom.
        END.
        DO i = 1 TO 3:
           IF CESSION.SnSAR[i] > 0 THEN DO:
             dPct = CESSION.SnSAR[i] * 100 / CESSION.Sum_at_Risk.
             RUN GetTTYCededPrm ("S" + STRING(i,"9"), dPct, OUTPUT dPrem, OUTPUT dCom).
             ASSIGN dCeded = dCeded + dPrem
                    dComOnCeded = dComOnCeded + dCom.
           END.
        END.
        DO i = 1 TO 3:
           IF CESSION.FoSAR[i] > 0 THEN DO:
             dPct = CESSION.FoSAR[i] * 100 / CESSION.Sum_at_Risk.
             RUN GetTTYCededPrm ("F" + STRING(i,"9"), dPct, OUTPUT dPrem, OUTPUT dCom).
             ASSIGN dCeded = dCeded + dPrem
                    dComOnCeded = dComOnCeded + dCom.
           END.
        END.
   END.
   IF lFac THEN DO:
      RUN GetFacCededPrm (OUTPUT dPrem, OUTPUT dCom).
      ASSIGN dCeded = dCeded + dPrem
             dComOnCeded = dComOnCeded + dCom.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFacCededPrm MAIN-FRAME 
PROCEDURE GetFacCededPrm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER dPremium  LIKE SUBFYL.LC_Total NO-UNDO.
DEF OUTPUT PARAMETER dCommis   LIKE SUBFYL.LC_Total NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN dPremium = 0
          dCommis  = 0.
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = SUBFYL.Pol_SerNo
                      AND FACESS.CSign  < 4 
                      AND FACESS.PIN <> GI_CoPIN NO-LOCK:
       ASSIGN dPremium = dPremium + FACESS.CededPrem 
              dCommis  = dCommis  + ((FACESS.CededPrem * FACESS.ComRate) / 100).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetPathAccPct MAIN-FRAME 
PROCEDURE GetPathAccPct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_NetPrem    AS DEC   EXTENT 9 NO-UNDO.
DEF VAR LD_Ratio      AS DEC   EXTENT 9 NO-UNDO.
DEF VAR LD_TotalNet   AS DEC            NO-UNDO.
DEF VAR i             AS INT            NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_NetPrem = 0
          LD_TotalNet = POLCOM.Net_Premium.
   FOR EACH POLATM WHERE POLATM.Pol_SerNo   = POLCOM.Pol_SerNo 
                     AND POLATM.Class_Code  = CESSION.Class_Code NO-LOCK,
       EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_No  = POLCOM.Str_No
                       AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK:
       ASSIGN LD_NetPrem[PRODTMPL.Path_Acc] = LD_NetPrem[PRODTMPL.Path_Acc] +
                                              POLATM.AnnCvrPrem.
   END.
   DO i = 1 TO RIPATH.Nbr_Acc:
      ASSIGN dAccPct[i] = (LD_NetPrem[i] / LD_TotalNet).
   END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetTTYCededClaim MAIN-FRAME 
PROCEDURE GetTTYCededClaim :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER cTreaty   AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER dCededPct AS DEC   NO-UNDO.
DEF OUTPUT PARAMETER dClaimPct AS DEC   NO-UNDO.

DEF VAR dTTYShare    AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   dTTYShare = 0.
   FOR EACH TTYSECUR WHERE TTYSECUR.Class_Code = CESSION.Class_Code
                       AND TTYSECUR.Path_Seq = CESSION.Path_Seq
                       AND TTYSECUR.Type = cTreaty
                       AND TTYSECUR.PIN <> GI_CoPIN NO-LOCK:
       dTTYShare = dTTYShare + TTYSECUR.Sec_Share.
   END.
   ASSIGN dClaimPct = dCededPct * (dTTYShare / 100).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetTTYCededPrm MAIN-FRAME 
PROCEDURE GetTTYCededPrm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER cTreaty   AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER dCededPct AS DEC   NO-UNDO.
DEF OUTPUT PARAMETER dPremium  LIKE SUBFYL.LC_Total NO-UNDO.
DEF OUTPUT PARAMETER dCommis   LIKE SUBFYL.LC_Total NO-UNDO.

DEF VAR dTTYShare    AS DEC NO-UNDO.
DEF VAR dCededPrm    AS DEC NO-UNDO.
DEF VAR i            AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   dTTYShare = 0.
   FOR EACH TTYSECUR WHERE TTYSECUR.Class_Code = CESSION.Class_Code
                       AND TTYSECUR.Path_Seq = CESSION.Path_Seq
                       AND TTYSECUR.Type = cTreaty
                       AND TTYSECUR.PIN <> GI_CoPIN NO-LOCK:
       dTTYShare = dTTYShare + TTYSECUR.Sec_Share.
   END.
   DO i = 1 TO RIPATH.Nbr_Acc:
      FOR EACH TREATY WHERE TREATY.Class_Code = CESSION.Class_Code
                        AND TREATY.Path_Seq   = CESSION.Path_Seq
                        AND TREATY.Type = cTreaty
                        AND TREATY.Acc_Seq = i NO-LOCK:
          ASSIGN dCededPrm = (CESSION.NetPremium * (dAccPct[i] / 100) * (dCededPct / 100)) * (dTTYShare / 100)
                 dPremium  = dPremium + dCededPrm
                 dCommis   = dCommis  + (dCededPrm * (TREATY.ComRate / 100)).
      END.
   END.              
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadData MAIN-FRAME 
PROCEDURE LoadData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cLine   AS CHAR NO-UNDO.
DEF VAR cErrors AS CHAR NO-UNDO.
DEF VAR iAdded  AS INT  NO-UNDO.
DEF VAR cType   AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cErrors = ""
          iAdded  = 0
          cType   = ENTRY(iFileType,"Agents,Persons").
   INPUT STREAM I-STREAM FROM VALUE(cImportFile).
   IMPORT-LOOP:
   REPEAT:
      IMPORT STREAM I-STREAM UNFORMATTED cLine.
      IF TRIM(cLine) = "" THEN NEXT IMPORT-LOOP. 
      CASE iFileType:
           WHEN 1 THEN DO:
                LC_Work = REPLACE(cLine, '"', "").
                FIND T-AGENTS WHERE T-AGENTS.Agt_Code = LC_Work NO-LOCK NO-ERROR.
                IF NOT AVAILABLE T-AGENTS THEN DO:
                   FIND AGENT WHERE AGENT.Agt_Code = LC_Work NO-LOCK NO-ERROR.
                   IF AVAILABLE AGENT THEN DO:
                      RUN lib\GetAName.p (LC_Work, no, OUTPUT LC_AgtDes).
                      ASSIGN iAdded = iAdded + 1.
                      CREATE T-AGENTS.
                      BUFFER-COPY   AGENTS
                               TO T-AGENTS
                           ASSIGN T-AGENTS.AgtName = LC_AgtDes.
                   END.
                   ELSE DO:
                      cErrors = cErrors + "," + LC_Work.
                   END.
                END.
            END.
           WHEN 2 THEN DO:
                LI_Work = INTEGER(cLine) NO-ERROR.
                IF ERROR-STATUS:ERROR THEN NEXT IMPORT-LOOP.
                FIND T-PERSONS WHERE T-PERSONS.PIN = LI_Work NO-LOCK NO-ERROR.
                IF NOT AVAILABLE T-PERSONS THEN DO:
                   FIND B-PERSONS WHERE B-PERSONS.PIN = LI_Work NO-LOCK NO-ERROR.
                   IF AVAILABLE B-PERSONS THEN DO:
                      CREATE T-PERSONS.
                      BUFFER-COPY B-PERSONS
                               TO T-PERSONS.
                      ASSIGN iAdded = iAdded + 1.
                   END.
                   ELSE DO:
                      cErrors = cErrors + "," + cLine.
                   END.
                END.
            END.
      END CASE.
   END.
   INPUT STREAM I-STREAM CLOSE.
   MESSAGE TRIM(STRING(iAdded)) cType "were Added." SKIP(1)
           (IF cErrors <> "" THEN cErrors + " were NOT Added" ELSE "") SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   cErrors = "".
   IF iFileType = 1 THEN DO:
      RB_Scope = "2".
      OPEN QUERY AGT-BRW 
             FOR EACH T-AGENTS.
      DISPLAY RB_Scope AGT-BRW WITH FRAME MAIN-FRAME.
      ENABLE  AGT-BRW WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      RB_Scope = "3".
      OPEN QUERY PER-BRW 
             FOR EACH T-PERSONS.
      DISPLAY RB_Scope PER-BRW WITH FRAME MAIN-FRAME.
      ENABLE  PER-BRW WITH FRAME MAIN-FRAME.
   END.
   APPLY "VALUE-CHANGED" TO RB_Scope.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile MAIN-FRAME 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed  AS LOG        NO-UNDO.
DEF VAR cExtension  AS CHAR       NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN FileName = "".
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Choose File to load"
                 FILTERS "Agent Codes  (*.agt)"  "*.agt",
                         "Persons PINs (*.pin)"  "*.pin",
                         "All files     (*.*)"    "*.*"
                 INITIAL-FILTER 1
                 INITIAL-DIR "c:\ims"
                 MUST-EXIST
                 UPDATE OK_Pressed
                 RETURN-TO-START-DIR
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN NO-APPLY.
   ASSIGN cImportFile = LC(FileName).
   IF cImportFile <> "" THEN DO:
      ASSIGN cExtension = ENTRY(2,cImportFile,".")
             iFileType  = LOOKUP(cExtension, "agt,pin").
      IF iFileType = 0 THEN DO:
         MESSAGE "Invalid File type!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   RUN LoadData.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessLogic MAIN-FRAME 
PROCEDURE ProcessLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Cleaning Temporary Tables, Please wait..."
          cMsg2 = ""
          iNbrPol = 0
          B_Print:SENSITIVE = no
          LL_Stopped = no.
   DISPLAY cMsg1 cMsg2 WITH FRAME MAIN-FRAME.
   FOR EACH T-POLICIES:
       DELETE T-POLICIES.
   END.
   DISPLAY Bn_Stop WITH FRAME MAIN-FRAME.
   ENABLE  Bn_Stop WITH FRAME MAIN-FRAME.
   DISABLE Bn_Run  RB_Currency RB_Scope RB_Related RB_Status
           Bn_LoadFile Bn_SavePolicies cReportHeader LC_Select
           MAIN-BRW SEL-BRW B_SelectAll B_SelectOne B_DeSelectOne B_DeSelectAll
      WITH FRAME MAIN-FRAME.
   IF ACC-BRW:VISIBLE THEN
      ACC-BRW:SENSITIVE = no.
   IF BRANCH-BRW:VISIBLE THEN
      BRANCH-BRW:SENSITIVE = no.
   IF UNITS-BRW:VISIBLE THEN
      UNITS-BRW:SENSITIVE = no.
   IF LC_Agent:VISIBLE THEN
      LC_Agent:SENSITIVE = no.
   IF LI_PIN:VISIBLE THEN
      LI_PIN:SENSITIVE = no.
   IF AGT-BRW:VISIBLE THEN
      AGT-BRW:SENSITIVE = no.
   IF PER-BRW:VISIBLE THEN
      PER-BRW:SENSITIVE = no.
   IF REL-BRW:VISIBLE THEN
      REL-BRW:SENSITIVE = no.
   IF LL_AddAll:VISIBLE THEN
      LL_AddAll:SENSITIVE = no.
   IF B_AddOne:VISIBLE THEN
      B_AddOne:SENSITIVE = no.
   CASE RB_Scope:
        WHEN "1" THEN RUN ByProduct.
        WHEN "2" THEN RUN ByAgent.
        WHEN "3" THEN RUN ByPerson.
   END CASE.
   IF NOT LL_Stopped  THEN DO:
      B_Print:SENSITIVE = CAN-FIND (FIRST T-POLICIES where T-POLICIES.Pol_SerNo > 0 NO-LOCK).
   END.
   HIDE cMsg1 cMsg2 Bn_Stop IN FRAME MAIN-FRAME.
   ENABLE Bn_Run RB_Currency RB_Scope RB_Status
           Bn_LoadFile Bn_SavePolicies cReportHeader LC_Select
           MAIN-BRW SEL-BRW B_SelectAll B_SelectOne B_DeSelectOne B_DeSelectAll
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO RB_Scope.
   IF ACC-BRW:VISIBLE THEN
      ACC-BRW:SENSITIVE = yes.
   IF BRANCH-BRW:VISIBLE THEN
      BRANCH-BRW:SENSITIVE = yes.
   IF UNITS-BRW:VISIBLE THEN
      UNITS-BRW:SENSITIVE = yes.
   IF LC_Agent:VISIBLE THEN
      LC_Agent:SENSITIVE = yes.
   IF LI_PIN:VISIBLE THEN
      LI_PIN:SENSITIVE = yes.
   IF AGT-BRW:VISIBLE THEN
      AGT-BRW:SENSITIVE = yes.
   IF PER-BRW:VISIBLE THEN
      PER-BRW:SENSITIVE = yes.
   IF REL-BRW:VISIBLE THEN
      REL-BRW:SENSITIVE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessPolicy MAIN-FRAME 
PROCEDURE ProcessPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dEarned      AS DEC  NO-UNDO.
DEF VAR dReserves    AS DEC  NO-UNDO.
DEF VAR dOSPremiums  AS DEC  NO-UNDO.
DEF VAR dDiscount    AS DEC  NO-UNDO.
DEF VAR dAmount      AS DEC  NO-UNDO.
DEF VAR dCYRate      AS DEC  DECIMALS 6 NO-UNDO.
DEF VAR dNet         AS DEC  NO-UNDO.
DEF VAR dCharges     AS DEC  NO-UNDO.
DEF VAR dCost        AS DEC  NO-UNDO.
DEF VAR dTotal       AS DEC  NO-UNDO.
DEF VAR dComAmt      AS DEC  NO-UNDO.
DEF VAR dOSCom       AS DEC  NO-UNDO.
DEF VAR dPaidClaims  AS DEC  NO-UNDO.
DEF VAR dOSClaims    AS DEC  NO-UNDO.
DEF VAR dRecovered   AS DEC  NO-UNDO.
DEF VAR dCededClaims AS DEC  NO-UNDO.
DEF VAR dCededOSClaims AS DEC  NO-UNDO.
DEF VAR iCur         AS INT  NO-UNDO.
DEF VAR dPrmCeded    LIKE SUBFYL.LC_Total NO-UNDO.
DEF VAR dComCeded    LIKE SUBFYL.LC_Total NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN dEarned     = 0
          dReserves   = 0
          dOSPremiums = 0
          LD_Date = LD_ToDate
          LC_Work = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No))
          cMsg1 = "Reserves of: " + LC_Work
          LD_ResDate = ?. /* Consider All Issued Premiums */
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   RUN VALUE(LC_ReservesProg) (BUFFER POLCOM, BUFFER PRODUCT,
                                   RB_Currency, LC_CCCur, TODAY, LD_ResDate,
                                   OUTPUT dEarned, OUTPUT dReserves).

   cMsg1 = "Unpaid of: " + LC_Work.
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                     AND UNPAID.Product = POLCOM.Product
                     AND UNPAID.Policy_No = POLCOM.Policy_No
                     AND (UNPAID.ReferCode = "POL#" OR
                          UNPAID.ReferCode = "REF#") 
                     AND UNPAID.DueDate <= LD_ToDate NO-LOCK:
       IF PRODUCT.Open_Cover AND
          UNPAID.ReferNo <> POLCOM.Pol_SerNo THEN NEXT.

       CASE RB_Currency:
            WHEN 1 THEN dAmount = UNPAID.TotalFC - UNPAID.PaidFC + UNPAID.UnclearedFC - UNPAID.Discount.
            WHEN 2 THEN DO:
                 dAmount = UNPAID.TotalLC - UNPAID.PaidLC + UNPAID.UnclearedLC.
                 IF UNPAID.Discount > 0 THEN DO:
                    RUN lib\GetCYRat.p (UNPAID.DueDate, UNPAID.Cur_Code, OUTPUT dCYRate).
                    dAmount = dAmount - ROUND(UNPAID.Discount * dCYRate, 2).
                 END.
             END.
            WHEN 3 THEN DO:
                 IF UNPAID.Cur_Code = LC_CCCur THEN DO:
                    dAmount = UNPAID.TotalFC - UNPAID.PaidFC + UNPAID.UnclearedFC - UNPAID.Discount.
                 END.
                 ELSE DO:
                    dDiscount = 0.
                    IF UNPAID.Discount > 0 THEN DO:
                       RUN lib\GetCYRat.p (UNPAID.DueDate, UNPAID.Cur_Code, OUTPUT dCYRate).
                       dDiscount = ROUND(UNPAID.Discount * dCYRate, 2).
                    END.
                    RUN lib\GetCYRat.p (UNPAID.DueDate, LC_CCCur, OUTPUT dCYRate).
                    dAmount = ROUND((UNPAID.TotalLC - UNPAID.PaidLC + UNPAID.UnclearedLC - dDiscount) / dCYRate, 2).
                 END.
             END.
       END CASE.
       ASSIGN dOSPremiums = dOSPremiums + dAmount.
   END.
   CREATE T-POLICIES.
   ASSIGN T-POLICIES.Pol_SerNo  = POLCOM.Pol_SerNo
          T-POLICIES.CurDesc    = CURRENCY.Cur_Short
          T-POLICIES.Earned     = dEarned
          T-POLICIES.Reserves   = dReserves
          T-POLICIES.OSPremiums = dOSPremiums.

   cMsg1 = "Premiums of: " + LC_Work.
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.

   FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                     AND SUBFYL.Policy_No = POLCOM.Policy_No NO-LOCK:
       IF PRODUCT.Open_Cover AND
          SUBFYL.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT.

       CASE RB_Currency:
            WHEN 1 THEN DO:
                 ASSIGN dNet     = SUBFYL.FC_Net
                        dCharges = SUBFYL.FC_Charges
                        dCost    = SUBFYL.FC_Cost
                        dTotal   = SUBFYL.FC_Total.
             END.
            WHEN 2 THEN DO:
                 ASSIGN dNet     = SUBFYL.LC_Net
                        dCharges = SUBFYL.LC_Charges
                        dCost    = SUBFYL.LC_Cost
                        dTotal   = SUBFYL.LC_Total.
             END.
            WHEN 3 THEN DO:
                 IF SUBFYL.Cur_Code = LC_CCCur THEN DO:
                    ASSIGN dNet     = SUBFYL.FC_Net
                           dCharges = SUBFYL.FC_Charges
                           dCost    = SUBFYL.FC_Cost
                           dTotal   = SUBFYL.FC_Total.
                 END.
                 ELSE DO:
                    RUN lib\GetCYRat.p (SUBFYL.Issued, LC_CCCur, OUTPUT dCYRate).
                    IF RETURN-VALUE <> "" THEN DO:
                       RUN lib\GetCYRat.p (TODAY, LC_CCCur, OUTPUT dCYRate).
                    END.
                    ASSIGN dNet     = ROUND(SUBFYL.LC_Net / dCYRate,2)
                           dCharges = ROUND(SUBFYL.LC_Charges / dCYRate,2)
                           dCost    = ROUND(SUBFYL.LC_Cost / dCYRate,2)
                           dTotal   = ROUND(SUBFYL.LC_Total / dCYRate,2).
                 END.
             END.
       END CASE.
       dComAmt  = ROUND(dNet * SUBFYL.Com_Rate / 100, 2).
       RUN GetCededPrem (OUTPUT dPrmCeded, OUTPUT dComCeded).
       IF SUBFYL.Inception >= POLCOM.Inception AND
          ((PRODUCT.Category = "M") OR 
           (SUBFYL.Expiry <= POLCOM.Expiry)) THEN DO:
          ASSIGN T-POLICIES.Net    [1] = T-POLICIES.Net     [1] + dNet
                 T-POLICIES.Charges[1] = T-POLICIES.Charges [1] + dCharges
                 T-POLICIES.Cost   [1] = T-POLICIES.Cost    [1] + dCost
                 T-POLICIES.Total  [1] = T-POLICIES.Total   [1] + dTotal
                 T-POLICIES.ComAmt [1] = T-POLICIES.ComAmt  [1] + dComAmt
                 T-POLICIES.CededPrm[1] = T-POLICIES.CededPrm[1] + dPrmCeded
                 T-POLICIES.CededPrmCom[1] = T-POLICIES.CededPrmCom[1] + dComCeded.
          IF SUBFYL.Sub_Status = "U" THEN DO:
             T-POLICIES.OSCommission = T-POLICIES.OSCommission + dComAmt.
          END.
       END.
       IF LL_Period OR
          (SUBFYL.Inception >= LD_FromDate AND SUBFYL.Inception <= LD_ToDate) OR
          (PRODUCT.Category = "M") OR
          (SUBFYL.Expiry > LD_FromDate AND SUBFYL.Expiry < LD_ToDate) THEN DO:
          ASSIGN T-POLICIES.Net [2] = T-POLICIES.Net     [2] + dNet
              T-POLICIES.Charges[2] = T-POLICIES.Charges [2] + dCharges
              T-POLICIES.Cost   [2] = T-POLICIES.Cost    [2] + dCost
              T-POLICIES.Total  [2] = T-POLICIES.Total   [2] + dTotal
              T-POLICIES.ComAmt [2] = T-POLICIES.ComAmt  [2] + dComAmt
              T-POLICIES.CededPrm[2] = T-POLICIES.CededPrm[2] + dPrmCeded
              T-POLICIES.CededPrmCom[2] = T-POLICIES.CededPrmCom[2] + dComCeded.
   END.
   END.

   cMsg1 = "Claims of: " + LC_Work.
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   FOR EACH CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                     AND CLAIMS.Policy_No = POLCOM.Policy_No 
                     AND CLAIMS.VoidClaim = no NO-LOCK:
       IF PRODUCT.Open_Cover AND
          CLAIMS.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT.
       ASSIGN iCur = RB_Currency
              dPaidClaims = CLAIMS.ClaimPaid[iCur] + CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur]
              dRecovered  = CLAIMS.RecoveryAmt[iCur] 
              dOSClaims   = CLAIMS.ClaimEval[iCur] + CLAIMS.FeesEval[iCur] - dPaidClaims
              dCededClaims = 0
              dCededOSClaims = 0.
       IF INDEX(CLAIMS.WordIdx, "NR#") = 0 THEN DO: /* X/Gracia & R/I will pay */
          RUN GetCededClaims ((dPaidClaims - dRecovered), dOSClaims,
                              OUTPUT dCededClaims, OUTPUT dCededOSClaims).
       END.
       IF CLAIMS.DateOccured >= POLCOM.Inception AND
          ((PRODUCT.Category = "M") OR
           (CLAIMS.DateOccured <= POLCOM.Expiry)) THEN DO:
          ASSIGN T-POLICIES.nClaims    [1] = T-POLICIES.nClaims    [1] + 1
                 T-POLICIES.PaidClaims [1] = T-POLICIES.PaidClaims [1] + dPaidClaims
                 T-POLICIES.Recovered  [1] = T-POLICIES.Recovered  [1] + dRecovered
                 T-POLICIES.OSClaims   [1] = T-POLICIES.OSClaims   [1] + dOSClaims
                 T-POLICIES.CededClaims[1] = T-POLICIES.CededClaims[1] + dCededClaims
                 T-POLICIES.CededOSClaims[1] = T-POLICIES.CededOSClaims[1] + dCededOSClaims.
       END.
       IF LL_Period OR
          (CLAIMS.DateOccured >= LD_FromDate AND
           CLAIMS.DateOccured <= LD_ToDate) THEN
          ASSIGN T-POLICIES.nClaims [2] = T-POLICIES.nClaims    [2] + 1
              T-POLICIES.PaidClaims [2] = T-POLICIES.PaidClaims [2] + dPaidClaims
              T-POLICIES.Recovered  [2] = T-POLICIES.Recovered  [2] + dRecovered
              T-POLICIES.OSClaims   [2] = T-POLICIES.OSClaims   [2] + dOSClaims
              T-POLICIES.CededClaims[2] = T-POLICIES.CededClaims[2] + dCededClaims
              T-POLICIES.CededOSClaims[2] = T-POLICIES.CededOSClaims[2] + dCededOSClaims.
   END.
   ASSIGN T-POLICIES.PeriodPrmRes = dReserves
          T-POLICIES.PeriodEarned = dEarned.
   IF NOT LL_Period THEN DO:
      RUN VALUE(LC_ReservesProg) (BUFFER POLCOM, BUFFER PRODUCT,
                                      RB_Currency, LC_CCCur, LD_ToDate, LD_FromDate,
                                      OUTPUT dEarned, OUTPUT dReserves).
      ASSIGN T-POLICIES.PeriodPrmRes = dReserves
             T-POLICIES.PeriodEarned = dEarned.
   END.
   ASSIGN T-POLICIES.LossRatio[1] = (T-POLICIES.PaidClaims[1] + T-POLICIES.OSClaims[1] - T-POLICIES.Recovered[1]) * 100 / T-POLICIES.Earned
          T-POLICIES.LossRatio[2] = (T-POLICIES.PaidClaims[2] + T-POLICIES.OSClaims[2] - T-POLICIES.Recovered[2]) * 100 / dEarned
          T-POLICIES.CededPrmRes  = T-POLICIES.Reserves * (T-POLICIES.CededPrm[1] / T-POLICIES.Net[1])
          cMsg2 = (IF LENGTH(cMsg2) < 65 THEN cMsg2 ELSE "") + ">"
          iNbrPol = iNbrPol + 1.
   DISPLAY cMsg2 iNbrPol WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveData MAIN-FRAME 
PROCEDURE SaveData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_Work = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cImportFile).
   IF iFileType = 1 THEN DO:
      LC_Work = "Agents".
      FOR EACH T-AGENTS NO-LOCK:
          EXPORT STREAM X-STREAM T-AGENTS.Agt_Code.
          LI_Work = LI_Work + 1.
      END.
   END.
   ELSE DO:
      LC_Work = "Personss".
      FOR EACH T-PERSONS NO-LOCK:
          EXPORT STREAM X-STREAM T-PERSONS.PIN.
          LI_Work = LI_Work + 1.
      END.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   MESSAGE TRIM(STRING(LI_Work)) LC_Work "were Saved on:" cImportFile SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFile MAIN-FRAME 
PROCEDURE SaveFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed  AS LOG        NO-UNDO.
DEF VAR cExtension  AS CHAR       NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cExtension = ENTRY(iFileType,"agt,pin")
          FileName   = ENTRY(iFileType,"Agents,Persons") + "." + cExtension.
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Enter FileName to Save"
                 FILTERS "Agent Codes  (*.agt)"  "*.agt",
                         "Persons PINs (*.pin)"  "*.pin",
                         "All files     (*.*)"    "*.*"
                 INITIAL-DIR "c:\ims"
                 UPDATE OK_Pressed
                 RETURN-TO-START-DIR
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN NO-APPLY.
   ASSIGN cImportFile = LC(FileName).
   IF cImportFile <> "" THEN DO:
      IF ENTRY(2,cImportFile,".") <> cExtension THEN DO:
         MESSAGE "Invalid File type!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   RUN SaveData.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveQuery MAIN-FRAME 
PROCEDURE SaveQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectAll MAIN-FRAME 
PROCEDURE SelectAll :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_NbrSelected  = 0.
   GET FIRST MAIN-BRW NO-LOCK.
   DO WHILE AVAILABLE PRODUCT:
      IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Tbl_Name = "" 
                                   AND T-SELECTED.Code = PRODUCT.Product NO-LOCK)
         THEN DO:
         CREATE T-SELECTED.
         ASSIGN T-SELECTED.Code = PRODUCT.Product
                LI_NbrSelected  = LI_NbrSelected + 1.
      END.
      GET NEXT MAIN-BRW NO-LOCK.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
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
DO WITH FRAME MAIN-FRAME:
   LC_ReservesProg = GetProgram ("insur\lib\PolicyReserves.p", GL_Develop).
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_LCCur = "01".
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_LCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_LCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_LCDesc  = CURRENCY.Cur_Desc
          LC_LCShort = CURRENCY.Cur_Short
          LI_LCDec   = CURRENCY.Nbr_Dec.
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

   /*** COMPANY SPECIFIC SETTINGS ***/
   CASE GC_CoDir:
        WHEN "SNA"  THEN RB_Currency = 3.
        WHEN "NISR" THEN RB_Currency = 2.
               OTHERWISE RB_Currency = 3.
   END CASE.

   FOR EACH PRODUCT NO-LOCK:
       IF LOOKUP(PRODUCT.Issue_Unit, LC_UnitsCodes) = 0 THEN
          ASSIGN LC_UnitsCodes = LC_UnitsCodes + "," + PRODUCT.Issue_Unit.
   END.
   IF LC_UnitsCodes = "" THEN DO:
      MESSAGE "Could Not Find any Issuing Unit!" SKIP(1)
              "   IMS.2 Setup is Incomplete." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   ASSIGN LC_UnitsCodes = SUBSTR(LC_UnitsCodes,2)
          LD_From       = DATE(1,1,YEAR(TODAY))
          LD_FromDate   = LD_From
          LD_ToDate     = TODAY
          cStatusList   = "IAS"
          cStatusHdr    = "In Force Policies"
          LD_ResDate    = ?.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetQuery MAIN-FRAME 
PROCEDURE SetQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE LC_Select:
        WHEN "B" THEN DO:
             HIDE ACC-BRW UNITS-BRW IN FRAME MAIN-FRAME.
             DISPLAY BRANCH-BRW WITH FRAME MAIN-FRAME.
             ENABLE  BRANCH-BRW WITH FRAME MAIN-FRAME.
             LC_Branch = "".
             APPLY "ENTRY" TO BRANCH-BRW.
        END.
        WHEN "A" THEN DO:
             HIDE BRANCH-BRW UNITS-BRW IN FRAME MAIN-FRAME.
             DISPLAY ACC-BRW WITH FRAME MAIN-FRAME.
             ENABLE  ACC-BRW WITH FRAME MAIN-FRAME.
             LC_AccDest = "".
             APPLY "ENTRY" TO ACC-BRW.
        END.
        WHEN "U" THEN DO:
             HIDE BRANCH-BRW ACC-BRW IN FRAME MAIN-FRAME.
             DISPLAY UNITS-BRW WITH FRAME MAIN-FRAME.
             ENABLE  UNITS-BRW WITH FRAME MAIN-FRAME.
             LC_Unit = "".
             APPLY "ENTRY" TO UNITS-BRW.
        END.
        WHEN "P" THEN DO:
             HIDE BRANCH-BRW UNITS-BRW ACC-BRW IN FRAME MAIN-FRAME.
             OPEN QUERY MAIN-BRW
                    FOR EACH PRODUCT NO-LOCK.
             MAIN-BRW:TOOLTIP = "All Insurance Products".
             APPLY "ENTRY" TO MAIN-BRW.
        END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


