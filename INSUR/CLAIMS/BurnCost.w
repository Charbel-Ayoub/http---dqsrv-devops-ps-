&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER C-POLCOM FOR POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\claims\BurnCost.w
  Description: Medical Burning Cost Analysis
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF
&SCOPED-DEFINE TEMPLATE-KEY     "_(_$MEDIC)"

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LL_CanSaveAges AS LOG NO-UNDO.

DEF VAR LL_Stopped  AS LOG  NO-UNDO.

DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.

DEF VAR iNbrClaims    AS INT  EXTENT 2 NO-UNDO.
DEF VAR dClaimsPaid   AS DEC  EXTENT 2 NO-UNDO.
DEF VAR dClaimsOS     AS DEC  EXTENT 2 NO-UNDO.
DEF VAR dClaimsIBNR   AS DEC  EXTENT 2 NO-UNDO.
DEF VAR dClaimsDeduct AS DEC  EXTENT 2 NO-UNDO.
DEF VAR dClaimsDisc   AS DEC  EXTENT 2 NO-UNDO.

DEF VAR i           AS INT  NO-UNDO.
DEF VAR iCur        AS INT  NO-UNDO.
DEF VAR iAges       AS INT  NO-UNDO   EXTENT 20.
DEF VAR cAges       AS CHAR NO-UNDO   EXTENT 20.

DEF VAR iDeduct     AS INT  NO-UNDO   EXTENT 20.
DEF VAR cDeduct     AS CHAR NO-UNDO   EXTENT 20.

DEF VAR LL_Group    AS LOG  NO-UNDO.
DEF VAR LL_Error    AS LOG  NO-UNDO.
DEF VAR cProdList   AS CHAR NO-UNDO.
DEF VAR cProdType   AS CHAR NO-UNDO.
DEF VAR iPolSerNo   AS INT  NO-UNDO.
DEF VAR cProdCode   AS CHAR NO-UNDO.
DEF VAR cProdStr    AS CHAR NO-UNDO.
DEF VAR cPolicy     AS CHAR NO-UNDO.
DEF VAR iPeriod     AS INT  NO-UNDO.
DEF VAR LI_UndYear  AS INT  NO-UNDO.

DEF VAR LL_Offer    AS LOG  NO-UNDO.
DEF VAR cRecType    AS CHAR NO-UNDO.
DEF VAR LL_CleanInsureds AS LOG  INIT yes NO-UNDO.

DEF VAR LI_PerDays      AS INT  NO-UNDO.
DEF VAR LC_TarifBase    AS CHAR NO-UNDO.
DEF VAR LC_Prev         AS CHAR NO-UNDO.
DEF VAR LL_SameBrackets AS LOG  NO-UNDO.
DEF VAR LC_AgeBrackets  AS CHAR NO-UNDO.
DEF VAR LC_Deductibles  AS CHAR NO-UNDO.
DEF VAR LC_SSDiscounts  AS CHAR NO-UNDO.
DEF VAR dCharges        AS DEC  NO-UNDO.
DEF VAR LC_OPClass    AS CHAR NO-UNDO.
DEF VAR LC_OPPlan       AS CHAR NO-UNDO.
DEF VAR LC_OPDeductible AS CHAR NO-UNDO.
DEF VAR LC_IPDeductible AS CHAR NO-UNDO.
DEF VAR LI_OPDeductible AS INT  NO-UNDO.
DEF VAR LI_IPDeductible AS INT  NO-UNDO.

DEF VAR LC_TarifKey  AS CHAR NO-UNDO.
DEF VAR LC_MTrfKtg   AS CHAR NO-UNDO.
DEF VAR LC_MedCover  AS CHAR NO-UNDO.
DEF VAR LC_IPMaxAge  AS CHAR NO-UNDO.
DEF VAR LC_OPMaxAge  AS CHAR NO-UNDO.
DEF VAR dExpiry      AS DATE NO-UNDO.
DEF VAR iDays        AS INT  NO-UNDO.
DEF VAR iAge         AS INT  NO-UNDO.
DEF VAR iCovered     AS INT  NO-UNDO.
DEF VAR LI_Relation  AS INT  NO-UNDO.
DEF VAR LI_Index     AS INT  NO-UNDO.
DEF VAR LI_IPClass   AS INT  NO-UNDO.
DEF VAR LI_OPPlan    AS INT  NO-UNDO.
DEF VAR LI_IPMaxAge  AS INT  NO-UNDO.
DEF VAR LI_OPMaxAge  AS INT  NO-UNDO.
DEF VAR LD_IPPremium AS DEC  NO-UNDO.
DEF VAR LD_OPPremium AS DEC  NO-UNDO.
DEF VAR LD_Premium   AS DEC  NO-UNDO.
DEF VAR LL_FreeBaby  AS LOG  NO-UNDO.
DEF VAR LI_PrmRnd    AS INT  NO-UNDO.
DEF VAR LC_IPClass   AS CHAR NO-UNDO.
DEF VAR cAgeBracket  AS CHAR NO-UNDO.
DEF VAR cRelation    AS CHAR NO-UNDO.
DEF VAR dCCRate      AS DEC  NO-UNDO.
DEF VAR cClaimType   AS CHAR NO-UNDO.
DEF VAR dConvRate    AS DEC  DECIMALS 6 NO-UNDO.
DEF VAR dPolCYRate   AS DEC  DECIMALS 6 NO-UNDO.
DEF VAR cMedicalAct  AS CHAR NO-UNDO.
DEF VAR cMedActDesc  AS CHAR NO-UNDO.
DEF VAR cClaimItem   AS CHAR NO-UNDO.
DEF VAR cClass       AS CHAR NO-UNDO.
DEF VAR LI_GrpFrq    AS INT  NO-UNDO.

DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.
DEF STREAM D-STREAM.

DEF TEMP-TABLE T-BCINS NO-UNDO
    FIELD UndYear      AS INT   FORMAT "9999"
    FIELD Product      LIKE POLCOM.Product
    FIELD Policy_No    LIKE POLCOM.Policy_No
    FIELD PIN          LIKE POLCOM.InsPIN
    FIELD CertNo       LIKE MSMADEP.CertNo
    FIELD Class        AS CHAR  FORMAT "XX"
    FIELD Deductible   AS CHAR  FORMAT "X(5)"    
    FIELD NSSF         AS LOG   FORMAT "yes/no"
    FIELD IAgeBracket  AS CHAR  FORMAT "X(5)"
    FIELD InceptionAge AS INT   FORMAT ">9"
    FIELD Gender       AS CHAR  FORMAT "XX"
    FIELD GroupBus     AS LOG   FORMAT "Group/Individual"
    FIELD DaysCovered  AS INT   FORMAT ">,>>9"
    FIELD WrittenPrem  AS DEC   FORMAT ">>>,>>9.99<" 
    FIELD WrittenChrg  AS DEC   FORMAT ">>>,>>9.99<" 
    FIELD EarnedPrem   AS DEC   FORMAT ">>>,>>9.99<" 
    FIELD EarnedChrg   AS DEC   FORMAT ">>>,>>9.99<" 
    FIELD NbrClaims    AS INT   FORMAT ">,>>9" 
    FIELD PaidClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD OSClaims     AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD IBNRClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD DedClaims    AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD DiscClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    INDEX T-BCINS Product Policy_No
    INDEX T-BCPOL UndYear GroupBus Deductible Product Class NSSF IAgeBracket Gender.

DEF TEMP-TABLE T-BCOST NO-UNDO
    FIELD UndYear      AS INT   FORMAT "9999"
    FIELD GroupBus     AS LOG   FORMAT "Group/Individual"
    FIELD Deductible   AS CHAR  FORMAT "X(5)"
    FIELD Product      LIKE POLCOM.Product
    FIELD Class        AS CHAR  FORMAT "XX"
    FIELD NSSF         AS LOG   FORMAT "yes/no"
    FIELD IAgeBracket  AS CHAR  FORMAT "X(5)"
    FIELD Gender       AS CHAR  FORMAT "XX"
    FIELD NbrPersons   AS INT   FORMAT ">,>>9"
    FIELD NbrExposed   AS DEC   FORMAT ">,>>9.9"
    FIELD WrittenPrem  AS DEC   FORMAT ">>>,>>9.99<"
    FIELD WrittenChrg  AS DEC   FORMAT ">>>,>>9.99<" 
    FIELD EarnedPrem   AS DEC   FORMAT ">>>,>>9.99<" 
    FIELD EarnedChrg   AS DEC   FORMAT ">>>,>>9.99<" 
    FIELD NbrClaims    AS INT   FORMAT ">,>>9" 
    FIELD PaidClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD OSClaims     AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD IBNRClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD DedClaims    AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD DiscClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    INDEX T-BCOST UndYear GroupBus Deductible Product Class NSSF IAgeBracket Gender.

DEF TEMP-TABLE T-BCITEMS NO-UNDO
    FIELD MedAct       AS CHAR  FORMAT "X(20)"
    FIELD ClaimItem    AS CHAR  FORMAT "X(20)"
    FIELD Class        AS CHAR  FORMAT "X(20)"
    FIELD IAgeBracket  AS CHAR  FORMAT "X(5)"
    FIELD Gender       AS CHAR  FORMAT "X(20)"
    FIELD NbrPersons   AS INT   FORMAT ">,>>9"
    FIELD NbrExposed   AS DEC   FORMAT ">,>>9.9"
    FIELD NbrClaims    AS INT   FORMAT ">,>>9" 
    FIELD OAClaims     AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD SSClaims     AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD NCovClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD DedClaims    AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD DiscClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD RecvClaims   AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD TotalClaims  AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD SavedClaims  AS DEC   FORMAT ">>>,>>>,>>9.99<" 
    FIELD MedActDesc   AS CHAR  FORMAT "X(200)"
    INDEX T-BCITEMS MedAct Class IAgeBracket Gender.

DEF TEMP-TABLE T-AGES
    FIELD AgeUL   AS INT  COLUMN-LABEL "Up to" FORMAT ">>>9"
    FIELD AgeDesc AS CHAR COLUMN-LABEL "Description" FORMAT "X(7)"
    INDEX T-AGES AgeUL.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME AGES-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-AGES

/* Definitions for BROWSE AGES-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-AGES-BRW T-AGES.AgeUL T-AGES.AgeDesc   
&Scoped-define ENABLED-FIELDS-IN-QUERY-AGES-BRW T-AGES.AgeUL ~
T-AGES.AgeDesc   
&Scoped-define ENABLED-TABLES-IN-QUERY-AGES-BRW T-AGES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-AGES-BRW T-AGES
&Scoped-define SELF-NAME AGES-BRW
&Scoped-define QUERY-STRING-AGES-BRW FOR EACH T-AGES NO-LOCK
&Scoped-define OPEN-QUERY-AGES-BRW OPEN QUERY {&SELF-NAME}      FOR EACH T-AGES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-AGES-BRW T-AGES
&Scoped-define FIRST-TABLE-IN-QUERY-AGES-BRW T-AGES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-AGES-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_Done B_Run LD_FromDate RB_Scope ~
LD_ToDate LD_IBNREst LL_WaiveAges RB_Relations B_RefreshAges AGES-BRW ~
RB_ClaimItems LL_CombineUndYear RECT-144 
&Scoped-Define DISPLAYED-OBJECTS LD_FromDate RB_PrintOptions RB_Scope ~
LD_ToDate LD_IBNREst LL_WaiveAges RB_Relations RB_ClaimItems ~
LL_CombineUndYear LI_UYear2 LI_UYear LL_FullMedAct 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 B_Run LD_FromDate RB_Scope LD_ToDate B_Stop cProduct ~
iPolicyNo 
&Scoped-define List-3 cProduct iPolicyNo 
&Scoped-define List-4 cPolicyName cMsg1 cMsg2 
&Scoped-define List-6 B_Run LD_FromDate RB_Scope LD_ToDate cProduct ~
iPolicyNo LL_WaiveAges RB_Relations B_RefreshAges AGES-BRW RB_ClaimItems ~
LL_CombineUndYear LL_FullMedAct 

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

DEFINE BUTTON B_Errors 
     LABEL "View Errors" 
     SIZE 15 BY 1.1.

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

DEFINE BUTTON B_RefreshAges 
     LABEL "Default Ages" 
     SIZE 15.8 BY 1.14 TOOLTIP "This will load the Default Age Brackets".

DEFINE BUTTON B_Reset 
     LABEL "Reset" 
     SIZE 12.6 BY 1.1 TOOLTIP "Reset to Perform Another Query".

DEFINE BUTTON B_Run 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Run" 
     SIZE 7.2 BY 1.62 TOOLTIP "Start Processing".

DEFINE BUTTON B_SaveAges 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save Ages" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Age Brackets".

DEFINE BUTTON B_Stop 
     IMAGE-UP FILE "icons\stop-u":U
     IMAGE-DOWN FILE "icons\stop-d":U
     LABEL "Stop" 
     SIZE 7.2 BY 1.62 TOOLTIP "Stop Processing".

DEFINE VARIABLE cPolicyList AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 47 BY 2.95 TOOLTIP "Policies Processed so far"
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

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

DEFINE VARIABLE cPolicyName AS CHARACTER FORMAT " X(256)":U 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 78.6 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE cProduct AS CHARACTER FORMAT "XXX":U 
     VIEW-AS FILL-IN 
     SIZE 7.4 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iCreated AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Created" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE iError AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "#Errors" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE iPolicyNo AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "&From" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_IBNREst AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "IBNR" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "&To" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_UYear AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "" 
     VIEW-AS FILL-IN 
     SIZE 6.8 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_UYear2 AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "U/Years" 
     VIEW-AS FILL-IN 
     SIZE 6.8 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE RB_ClaimItems AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "No", "1",
"By Medical Act", "2",
"By Medical Act and Claim Item", "3"
     SIZE 35.4 BY 2.67 TOOLTIP "This will analyze Claim Details"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE RB_PrintOptions AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Net Claims by Deductible Plan", "1",
"Net Claims - Discounts by Deductible Plan", "2",
"Waive Deductible Plan Consider Discounts", "3",
"Waive Both Deductible and Discounts", "4"
     SIZE 45 BY 4.71 TOOLTIP "Select what to Print"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE RB_Relations AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "By Gender and &Relation", "1",
"By Gender and &Employee / Dependant", "2",
"Combine &Other and Parent Relations", "3",
"Disregard Relations (by Ge&nder Only)", "9",
"Any one Person (Disregard Gender)", "A"
     SIZE 41.4 BY 4.81 TOOLTIP "How to Group Gender and Dependent Relations"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_Scope AS CHARACTER INITIAL "2" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&All Portfolio", "1",
"&Individual Business", "2",
"&Group Business", "3",
"&Specific Policy", "4"
     SIZE 25.2 BY 4.62 TOOLTIP "Select Scope of Analysis"
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.8 BY 5.38.

DEFINE RECTANGLE RECT-144
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.6 BY 1.76.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.4 BY 5.38.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 91.8 BY 3.43.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 48.6 BY 5.38.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 48.6 BY 1.43.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 91.8 BY 12.48.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 38 BY 4.

DEFINE VARIABLE LL_CombineUndYear AS LOGICAL INITIAL no 
     LABEL "Combine U/Years" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.6 BY .62 TOOLTIP "Check to Group both U/Years"
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_FullMedAct AS LOGICAL INITIAL no 
     LABEL "Print Medical Act Description" 
     VIEW-AS TOGGLE-BOX
     SIZE 31.6 BY .62 TOOLTIP "Check to Report Full Medical Act along with Code"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_WaiveAges AS LOGICAL INITIAL no 
     LABEL "&Disregard Age" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.6 BY .81 TOOLTIP "Check to Group All in 1 age Bracket"
     FGCOLOR 0  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY AGES-BRW FOR 
      T-AGES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE AGES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS AGES-BRW MAIN-FRAME _FREEFORM
  QUERY AGES-BRW DISPLAY
      T-AGES.AgeUL
   T-AGES.AgeDesc
   ENABLE
      T-AGES.AgeUL
      T-AGES.AgeDesc
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 21.8 BY 13.19
         BGCOLOR 15 FGCOLOR 1 
         TITLE BGCOLOR 15 FGCOLOR 1 "Age Brackets".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Print AT ROW 1.19 COL 97.6
     B_Help AT ROW 1.19 COL 103.6
     B_Done AT ROW 1.19 COL 109.4
     B_Reset AT ROW 1.29 COL 68
     B_Errors AT ROW 1.29 COL 81.2
     B_Run AT ROW 2.91 COL 59.6
     LD_FromDate AT ROW 3.19 COL 8.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RB_PrintOptions AT ROW 3.24 COL 70 NO-LABEL
     RB_Scope AT ROW 3.33 COL 28 NO-LABEL
     LD_ToDate AT ROW 4.24 COL 8.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     B_Stop AT ROW 5.19 COL 59.6
     LD_IBNREst AT ROW 6.52 COL 8.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cProduct AT ROW 6.91 COL 43.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     iPolicyNo AT ROW 6.91 COL 51.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     cPolicyList AT ROW 8.19 COL 45.8 NO-LABEL
     LL_WaiveAges AT ROW 8.33 COL 94
     RB_Relations AT ROW 8.48 COL 3.6 NO-LABEL
     B_SaveAges AT ROW 9.24 COL 110.2
     B_RefreshAges AT ROW 9.33 COL 94
     AGES-BRW AT ROW 10.67 COL 94
     RB_ClaimItems AT ROW 16.95 COL 57.4 NO-LABEL
     LL_CombineUndYear AT ROW 18.43 COL 3
     LI_UYear2 AT ROW 19.19 COL 13.8 COLON-ALIGNED
     LI_UYear AT ROW 19.19 COL 22 COLON-ALIGNED
     LL_FullMedAct AT ROW 19.76 COL 61
     cPolicyName AT ROW 20.62 COL 11.8 COLON-ALIGNED
     cMsg1 AT ROW 21.48 COL 11.8 COLON-ALIGNED
     cMsg2 AT ROW 22.19 COL 11.8 COLON-ALIGNED
     iCreated AT ROW 22.91 COL 11.8 COLON-ALIGNED
     iError AT ROW 22.91 COL 76.4 COLON-ALIGNED
     RECT-6 AT ROW 1.1 COL 67.2
     RECT-7 AT ROW 8.05 COL 1.8
     RECT-4 AT ROW 2.76 COL 67.2
     RECT-2 AT ROW 2.76 COL 26.2
     RECT-1 AT ROW 2.76 COL 1.8
     RECT-8 AT ROW 16.52 COL 55.6
     RECT-3 AT ROW 20.43 COL 1.8
     RECT-144 AT ROW 18.76 COL 1.8
     " Medical Insurance Burning Cost Analysis" VIEW-AS TEXT
          SIZE 56.6 BY .81 AT ROW 1.33 COL 1.8
          FONT 23
     " Period" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 2.52 COL 3.2
     " Scope" VIEW-AS TEXT
          SIZE 7.4 BY .62 AT ROW 2.52 COL 27.2
     " Print" VIEW-AS TEXT
          SIZE 5.6 BY .62 AT ROW 2.52 COL 68.8
     " Options" VIEW-AS TEXT
          SIZE 8.8 BY .62 AT ROW 7.71 COL 3
     " Analyze Claims" VIEW-AS TEXT
          SIZE 15.8 BY .62 AT ROW 16.19 COL 57.6
     SPACE(43.19) SKIP(7.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Medical Insurance Burning Cost Analysis".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: C-POLCOM B "?" ? ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB AGES-BRW B_RefreshAges MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BROWSE AGES-BRW IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Errors IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Errors:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BURNCOST-MAIN".

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_RefreshAges IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Reset IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Run IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR BUTTON B_SaveAges IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_SaveAges:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BURNCOST-MAIN".

/* SETTINGS FOR BUTTON B_Stop IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       B_Stop:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cPolicyList IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPolicyList:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPolicyName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cPolicyName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cProduct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 3 6                                           */
ASSIGN 
       cProduct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iCreated IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iCreated:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iError IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iError:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iPolicyNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 3 6                                           */
ASSIGN 
       iPolicyNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LI_UYear IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_UYear2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_CombineUndYear IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_FullMedAct IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_WaiveAges IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR RADIO-SET RB_ClaimItems IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR RADIO-SET RB_PrintOptions IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET RB_Relations IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR RADIO-SET RB_Scope IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE AGES-BRW
/* Query rebuild information for BROWSE AGES-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
     FOR EACH T-AGES NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE AGES-BRW */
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
ON END-ERROR OF FRAME MAIN-FRAME /* Medical Insurance Burning Cost Analysis */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Medical Insurance Burning Cost Analysis */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Errors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Errors MAIN-FRAME
ON CHOOSE OF B_Errors IN FRAME MAIN-FRAME /* View Errors */
DO:
   RUN util\ViewFilD.w (GC_Dir + "BCostErr.txt").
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
   RUN ExportToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_RefreshAges
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_RefreshAges MAIN-FRAME
ON CHOOSE OF B_RefreshAges IN FRAME MAIN-FRAME /* Default Ages */
DO:
   ASSIGN LL_WaiveAges = no.
   DISPLAY LL_WaiveAges WITH FRAME MAIN-FRAME.
   RUN RefreshAges.
   OPEN QUERY AGES-BRW 
          FOR EACH T-AGES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reset MAIN-FRAME
ON CHOOSE OF B_Reset IN FRAME MAIN-FRAME /* Reset */
DO:
   LL_Work = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will Delete Exisiting Data and" SKIP
           "Allows you to make another Query." SKIP(1)
           "     Sure you want to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN LL_CleanInsureds = yes
          cPolicyList = ""
          cPolicyList:SCREEN-VALUE = "".
   ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   DISABLE B_Print RB_PrintOptions B_Reset WITH FRAME MAIN-FRAME.
   IF RB_Scope <> "4" THEN
      HIDE cProduct iPolicyNo cPolicyList IN FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO RB_ClaimItems.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Run MAIN-FRAME
ON CHOOSE OF B_Run IN FRAME MAIN-FRAME /* Run */
DO:
   OUTPUT STREAM D-STREAM TO VALUE(GC_Dir + "ClaimDif.txt").
   RUN ValidateData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   ENABLE  B_Stop WITH FRAME MAIN-FRAME.
   LL_Stopped = no.
   RUN ExtractData.
   IF RETURN-VALUE <> "" THEN DO:
      ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   RUN DumpBCINS.
   RUN CreateSummary.
   RUN DumpBCOST.
   OUTPUT STREAM D-STREAM CLOSE.
   ASSIGN RB_PrintOptions:SENSITIVE = yes
          B_Print:SENSITIVE = (CAN-FIND(FIRST T-BCINS NO-LOCK))
          B_Reset:SENSITIVE = yes.
   IF RB_Scope = "4" THEN DO:
      ENABLE cProduct iPolicyNo B_Run WITH FRAME MAIN-FRAME.
   END.
   IF iError > 0 THEN DO:
      DISPLAY B_Errors WITH FRAME MAIN-FRAME.
      ENABLE B_Errors WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE B_Errors IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SaveAges
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SaveAges MAIN-FRAME
ON CHOOSE OF B_SaveAges IN FRAME MAIN-FRAME /* Save Ages */
DO:
   RUN UpdateAges.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Stop MAIN-FRAME
ON CHOOSE OF B_Stop IN FRAME MAIN-FRAME /* Stop */
DO:
   RUN StopProcess.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cPolicyList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cPolicyList MAIN-FRAME
ON LEAVE OF cPolicyList IN FRAME MAIN-FRAME
DO:
   ASSIGN cPolicyList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cProduct MAIN-FRAME
ON HELP OF cProduct IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\PRODUCT.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cProduct MAIN-FRAME
ON LEAVE OF cProduct IN FRAME MAIN-FRAME
DO:
   ASSIGN cProduct = CAPS(cProduct:SCREEN-VALUE)
          LL_Error = no.
   DISPLAY cProduct WITH FRAME MAIN-FRAME.
   FIND PRODUCT WHERE PRODUCT.Product = cProduct NO-LOCK NO-ERROR.
   IF AVAILABLE PRODUCT AND
      PRODUCT.Category = "H" THEN DO:
      LL_Group = PRODUCT.Group_Pol.
      RETURN.
   END.
   cProduct = "".
   LL_Error = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPolicyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPolicyNo MAIN-FRAME
ON LEAVE OF iPolicyNo IN FRAME MAIN-FRAME
DO:
   ASSIGN iPolicyNo
          LL_Offer = no.
   FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "1"
                       AND POLCOM.Product  = cProduct
                       AND POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
      IF LL_Group THEN DO:
         FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "0"
                             AND POLCOM.Product  = cProduct
                             AND POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE POLCOM THEN DO:
            MESSAGE "Group Policy#" TRIM(cProduct) + "/" + TRIM(STRING(iPolicyNo)) "was Not Found" SKIP
                    "neither as Policy nor as Offer!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN.
         END.
         LL_Offer = yes.
      END.
      ELSE DO:
         MESSAGE "Policy#" TRIM(cProduct) + "/" + TRIM(STRING(iPolicyNo)) "was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
   END.
   ASSIGN cPolicyName = POLCOM.PolicyName.
   DISPLAY cPolicyName WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate MAIN-FRAME
ON LEAVE OF LD_FromDate IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN LD_FromDate NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Please Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LI_UYear  = YEAR(LD_FromDate)
          LI_UYear2 = LI_UYear - 1. 
   DISPLAY LI_UYear LI_UYear2 WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_IBNREst
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_IBNREst MAIN-FRAME
ON LEAVE OF LD_IBNREst IN FRAME MAIN-FRAME /* IBNR */
DO:
   ASSIGN LD_IBNREst.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate MAIN-FRAME
ON LEAVE OF LD_ToDate IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN LD_ToDate NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Please Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LD_ToDate < LD_FromDate OR
      ABSOLUTE(LD_ToDate - LD_FromDate) < 30 THEN DO:
      MESSAGE "Invalid Period Dates - Please Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   IF YEAR(LD_FromDate) <> YEAR(LD_ToDate) THEN DO:
      MESSAGE "Period Dates must Belong to Same Underwriting Year!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CombineUndYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CombineUndYear MAIN-FRAME
ON VALUE-CHANGED OF LL_CombineUndYear IN FRAME MAIN-FRAME /* Combine U/Years */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FullMedAct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FullMedAct MAIN-FRAME
ON VALUE-CHANGED OF LL_FullMedAct IN FRAME MAIN-FRAME /* Print Medical Act Description */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_WaiveAges
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_WaiveAges MAIN-FRAME
ON VALUE-CHANGED OF LL_WaiveAges IN FRAME MAIN-FRAME /* Disregard Age */
DO:
   ASSIGN LL_WaiveAges.
   IF LL_WaiveAges THEN DO:
      RUN WaiveAges.
   END.
   ELSE DO:
      RUN RefreshAges.
   END.
   OPEN QUERY AGES-BRW FOR EACH T-AGES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_ClaimItems
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_ClaimItems MAIN-FRAME
ON VALUE-CHANGED OF RB_ClaimItems IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_ClaimItems.
   CASE RB_ClaimItems:
        WHEN "1" THEN DO:
             ASSIGN LL_FullMedAct = no.
             DISABLE LL_FullMedAct WITH FRAME MAIN-FRAME.
         END.
        WHEN "2" THEN DO:
             ENABLE  LL_FullMedAct WITH FRAME MAIN-FRAME.
         END.
        WHEN "3" THEN DO:
             ENABLE  LL_FullMedAct WITH FRAME MAIN-FRAME.
         END.
   END CASE.
   DISPLAY LL_FullMedAct WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_PrintOptions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_PrintOptions MAIN-FRAME
ON VALUE-CHANGED OF RB_PrintOptions IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Relations
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Relations MAIN-FRAME
ON VALUE-CHANGED OF RB_Relations IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Relations.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Scope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Scope MAIN-FRAME
ON VALUE-CHANGED OF RB_Scope IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Scope.
   IF RB_Scope = "4" THEN DO:
      LL_CleanInsureds = no.
      DISPLAY cProduct iPolicyNo cPolicyList WITH FRAME MAIN-FRAME.
      ENABLE  cProduct iPolicyNo cPolicyList WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO cProduct.
   END.
   ELSE DO:
      ASSIGN cProduct = ""
             iPolicyNo = 0.
      HIDE cProduct iPolicyNo cPolicyList IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AGES-BRW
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
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   ASSIGN B_SaveAges:SENSITIVE = LL_CanSaveAges.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Waiting for Excel, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\claims\BurnCost.xls", GL_Develop)
          cXLSFile    = GC_Dir + "BurnCost.xls"
          cXLSCaption = "Medical Burning Cost Analysis as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 6
          iHideSheetsFrom = 5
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
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckLicense MAIN-FRAME 
PROCEDURE CheckLicense :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF GC_Codir = "NISR" AND
      TODAY > DATE(12,31,2000) THEN DO:
      IF SEARCH(GC_Dir + "L989389.BCA") = ? THEN DO:
         MESSAGE "Hi, there!" SKIP(1)
                 "It is about time to LTFS" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      ELSE DO:
         IF TODAY > DATE(3,31,2001) THEN DO:
            MESSAGE "Hi, there!" SKIP(1)
                    "It is about time to LTFS" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN "ERROR".
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTempTables MAIN-FRAME 
PROCEDURE CleanTempTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   cMsg1 = "Cleaning Data, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   SESSION:SET-WAIT-STATE("GENERAL").
   IF LL_CleanInsureds OR LL_Stopped OR
      RB_Scope <> "4" THEN DO:
      ASSIGN iCreated = 0
             iError = 0.
      FOR EACH T-BCINS:
          DELETE T-BCINS.
      END.
      FOR EACH T-BCITEMS:
          DELETE T-BCITEMS.
      END.
      ASSIGN LL_CleanInsureds = no
             cPolicyList = "".
   END.
   FOR EACH T-BCOST:
       DELETE T-BCOST.
   END.
   SESSION:SET-WAIT-STATE("").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateClaimItem MAIN-FRAME 
PROCEDURE CreateClaimItem :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:   
   IF RB_ClaimItems > "2" THEN DO:
      cClaimItem = CLAIMRI.CoverClass.
      FIND CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                   AND CODES.Code = cClaimItem NO-LOCK NO-ERROR.
      IF AVAILABLE CODES THEN 
         cClaimItem = cClaimItem + " - " + CODES.Eng_Full.
      ELSE
         cClaimItem = cClaimItem + " - Not Found".
   END.
   ELSE DO:
      cClaimItem = "".
   END.
      
   FIND T-BCITEMS WHERE T-BCITEMS.MedAct = cMedicalAct
                    AND T-BCITEMS.ClaimItem = cClaimItem
                    AND T-BCITEMS.Class  = cClass
                    AND T-BCITEMS.iAgeBracket = cAgeBracket
                    AND T-BCITEMS.Gender = cRelation
                     NO-ERROR.
   IF NOT AVAILABLE T-BCITEMS THEN DO:
      CREATE T-BCITEMS.
      ASSIGN T-BCITEMS.MedAct = cMedicalAct
             T-BCITEMS.ClaimItem = cClaimItem
             T-BCITEMS.Class  = cClass
             T-BCITEMS.iAgeBracket = cAgeBracket
             T-BCITEMS.Gender = cRelation.
   END.
   ASSIGN T-BCITEMS.NbrPersons  = T-BCITEMS.NbrPersons  + 1
          T-BCITEMS.NbrExposed  = T-BCITEMS.NbrExposed  + (iDays / iPeriod)
          T-BCITEMS.NbrClaims   = T-BCITEMS.NbrClaims   + 1
          T-BCITEMS.OAClaims    = T-BCITEMS.OAClaims    + DECIMAL(ENTRY(1,CLAIMRI.CashLoss)) * dConvRate
          T-BCITEMS.SSClaims    = T-BCITEMS.SSClaims    + DECIMAL(ENTRY(2,CLAIMRI.CashLoss)) * dConvRate
          T-BCITEMS.NCovClaims  = T-BCITEMS.NCovClaims  + DECIMAL(ENTRY(3,CLAIMRI.CashLoss)) * dConvRate
          T-BCITEMS.DedClaims   = T-BCITEMS.DedClaims   + DECIMAL(ENTRY(4,CLAIMRI.CashLoss)) * dConvRate
          T-BCITEMS.DiscClaims  = T-BCITEMS.DiscClaims  + DECIMAL(ENTRY(5,CLAIMRI.CashLoss)) * dConvRate
          T-BCITEMS.RecvClaims  = T-BCITEMS.RecvClaims  + DECIMAL(ENTRY(6,CLAIMRI.CashLoss)) * dConvRate
          T-BCITEMS.TotalClaims = T-BCITEMS.TotalClaims + DECIMAL(ENTRY(7,CLAIMRI.CashLoss)) * dConvRate
          T-BCITEMS.SavedClaims = T-BCITEMS.SavedClaims + DECIMAL(ENTRY(8,CLAIMRI.CashLoss)) * dConvRate
          T-BCITEMS.MedActDesc  = cMedActDesc.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateSummary MAIN-FRAME 
PROCEDURE CreateSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg2 = "".
   FOR EACH T-BCINS NO-LOCK
       BREAK BY T-BCINS.UndYear 
             BY T-BCINS.GroupBus 
             BY T-BCINS.Product 
             BY T-BCINS.Deductible 
             BY T-BCINS.Class 
             BY T-BCINS.NSSF 
             BY T-BCINS.IAgeBracket 
             BY T-BCINS.Gender:
       IF FIRST-OF(T-BCINS.Gender) THEN DO:
          CREATE T-BCOST.
          ASSIGN T-BCOST.UndYear     = T-BCINS.UndYear
                 T-BCOST.GroupBus    = T-BCINS.GroupBus
                 T-BCOST.Product     = T-BCINS.Product
                 T-BCOST.Deductible  = T-BCINS.Deductible
                 T-BCOST.Class       = T-BCINS.Class
                 T-BCOST.NSSF        = T-BCINS.NSSF
                 T-BCOST.IAgeBracket = T-BCINS.IAgeBracket
                 T-BCOST.Gender      = T-BCINS.Gender.
       END.
       ASSIGN cMsg1 = "Creating Summary: " + TRIM(T-BCINS.Product) + "/" + TRIM(STRING(T-BCINS.Policy_No))
              cMsg2 = (IF LENGTH(cMsg2) > 80 THEN ">" ELSE (cMsg2 + ">")).
       DISPLAY cMsg1 cMsg2 WITH FRAME MAIN-FRAME.
       ASSIGN T-BCOST.NbrPersons  = T-BCOST.NbrPersons + 1
              T-BCOST.NbrExposed  = T-BCOST.NbrExposed + (T-BCINS.DaysCovered / iPeriod)
              T-BCOST.WrittenPrem = T-BCOST.WrittenPrem + T-BCINS.WrittenPrem
              T-BCOST.WrittenChrg = T-BCOST.WrittenChrg + T-BCINS.WrittenChrg
              T-BCOST.EarnedPrem  = T-BCOST.EarnedPrem  + T-BCINS.EarnedPrem
              T-BCOST.EarnedChrg  = T-BCOST.EarnedChrg  + T-BCINS.EarnedChrg
              T-BCOST.NbrClaims   = T-BCOST.NbrClaims   + T-BCINS.NbrClaims
              T-BCOST.PaidClaims  = T-BCOST.PaidClaims  + T-BCINS.PaidClaims
              T-BCOST.OSClaims    = T-BCOST.OSClaims    + T-BCINS.OSClaims
              T-BCOST.IBNRClaims  = T-BCOST.IBNRClaims  + T-BCINS.IBNRClaims
              T-BCOST.DedClaims   = T-BCOST.DedClaims   + T-BCINS.DedClaims
              T-BCOST.DiscClaims  = T-BCOST.DiscClaims  + T-BCINS.DiscClaims.
   END.
   HIDE cMsg1 cMsg2 iCreated iError IN FRAME MAIN-FRAME.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpBCINS MAIN-FRAME 
PROCEDURE DumpBCINS :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT TO VALUE(GC_Dir + "BCINS.d").
FOR EACH T-BCINS NO-LOCK:
    EXPORT T-BCINS.
END.
OUTPUT CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpBCOST MAIN-FRAME 
PROCEDURE DumpBCOST :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT TO VALUE(GC_Dir + "BCOST.d").
FOR EACH T-BCOST NO-LOCK:
    EXPORT T-BCOST.
END.
OUTPUT CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpMSMADEP MAIN-FRAME 
PROCEDURE DumpMSMADEP :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pMsg  AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
          iError = iError + 1.
          DISPLAY STREAM X-STREAM 
                  pMsg COLUMN-LABEL "Error" FORMAT "X(20)"
                  B-POLCOM.Product
                  B-POLCOM.Policy_No
                  MSMADEP.PIN 
                  MSMADEP.RecType 
                  MSMADEP.CertNo 
                  MSMADEP.Dep_no 
                  MSMADEP.DepRelation 
                  MSMADEP.Gender
                  MSMADEP.Age 
                  MSMADEP.EntryDate 
                  MSMADEP.IP_Class 
                  MSMADEP.IP_CNSS 
                  MSMADEP.IsCovered 
                  MSMADEP.NetPremium
                  MSMADEP.OPCode 
                  MSMADEP.OP_Cover 
                  MSMADEP.StatusDate
             WITH FRAME XXXX DOWN STREAM-IO WIDTH 240.
   IF iError > 0 THEN
      DISPLAY iError WITH FRAME MAIN-FRAME.
END.
RETURN "".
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
  DISPLAY LD_FromDate RB_PrintOptions RB_Scope LD_ToDate LD_IBNREst LL_WaiveAges 
          RB_Relations RB_ClaimItems LL_CombineUndYear LI_UYear2 LI_UYear 
          LL_FullMedAct 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Help B_Done B_Run LD_FromDate RB_Scope LD_ToDate LD_IBNREst 
         LL_WaiveAges RB_Relations B_RefreshAges AGES-BRW RB_ClaimItems 
         LL_CombineUndYear RECT-144 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
DEF VAR cAction     AS CHAR NO-UNDO.
DEF VAR cFileName   AS CHAR NO-UNDO.
DEF VAR cGender     AS CHAR NO-UNDO.
DEF VAR cRelation   AS CHAR NO-UNDO.
DEF VAR dChgAmt     AS DEC  NO-UNDO.
DEF VAR dWritten    AS DEC  NO-UNDO.
DEF VAR dEarned     AS DEC  NO-UNDO.
DEF VAR dPaidClaims AS DEC  NO-UNDO.
DEF VAR dOSClaims   AS DEC  NO-UNDO.
DEF VAR dIBNRClaims AS DEC  NO-UNDO.
DEF VAR dDecClaims  AS DEC  NO-UNDO.
DEF VAR dDiscClaims AS DEC  NO-UNDO.
DEF VAR iClaims     AS INT  NO-UNDO.
DEF VAR dTotClaims  AS DEC  NO-UNDO.
DEF VAR dClaimFrq   AS DEC  NO-UNDO.
DEF VAR dAvgClaim   AS DEC  NO-UNDO.
DEF VAR dAvgPrem    AS DEC  NO-UNDO.
DEF VAR dBurnCost   AS DEC  NO-UNDO.
DEF VAR dLossRatio  AS DEC  NO-UNDO.
DEF VAR cDeductible AS CHAR NO-UNDO.
DEF VAR cClass      AS CHAR NO-UNDO.
DEF VAR iItemRec    AS INT  NO-UNDO.
DEF VAR dEstimatedIBNR AS DEC  NO-UNDO.
DEF VAR dAddWaiver  AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cAction = RB_PrintOptions
          iItemRec = 0
          cMsg1 = "Exporting Files to Excel, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.   
   ASSIGN cFileName = GC_Dir + "BCost.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH T-BCOST NO-LOCK:
       ASSIGN dWritten    = T-BCOST.WrittenPrem
              dEarned     = T-BCOST.EarnedPrem
              dChgAmt     = T-BCOST.WrittenChrg
              iClaims     = T-BCOST.NbrClaims
              dPaidClaims = T-BCOST.PaidClaims
              dOSClaims   = T-BCOST.OSClaims
              dIBNRClaims = T-BCOST.IBNRClaims.
                 
       CASE cAction:
            WHEN "1" THEN DO:
                 ASSIGN cDeductible = T-BCOST.Deductible
                        dAddWaiver  = 0.
             END.
            WHEN "2" THEN DO:
                 ASSIGN cDeductible = T-BCOST.Deductible
                        dAddWaiver  = T-BCOST.DiscClaims.
             END.
            WHEN "3" THEN DO:
                 ASSIGN cDeductible = "NONE"
                        cDeductible = T-BCOST.Deductible
                        dAddWaiver  = T-BCOST.DedClaims.
             END.
            WHEN "4" THEN DO:
                 ASSIGN cDeductible = "NONE"
                        cDeductible = T-BCOST.Deductible
                        dAddWaiver  = T-BCOST.DedClaims + T-BCOST.DiscClaims.
             END.
       END CASE.
       ASSIGN dEstimatedIBNR = ROUND((dPaidClaims + dOSClaims + dIBNRClaims + dAddWaiver) * LD_IBNREst / 100, 0)
              dTotClaims = dPaidClaims + dOSClaims + dIBNRClaims + dEstimatedIBNR + dAddWaiver
              dClaimFrq  = (IF T-BCOST.NbrExposed > 0 
                               THEN (iClaims / T-BCOST.NbrExposed)
                               ELSE 0)
              dAvgClaim  = (IF iClaims > 0 
                               THEN (dTotClaims / iClaims) 
                               ELSE 0)
              dAvgPrem   = (IF T-BCOST.NbrExposed > 0 
                               THEN (dEarned / T-BCOST.NbrExposed)
                               ELSE 0)
              dAvgPrem   = (IF T-BCOST.NbrPersons > 0 
                               THEN (dWritten / T-BCOST.NbrPersons)
                               ELSE 0)
              dBurnCost  = (IF T-BCOST.NbrExposed > 0 
                               THEN (dTotClaims / T-BCOST.NbrExposed)
                               ELSE 0)
              dLossRatio = (IF dEarned <> 0 
                               THEN (dTotClaims / dEarned)
                               ELSE 0)
              cGender = (IF SUBSTR(T-BCOST.Gender,1,1) = "M" 
                            THEN "Male" 
                            ELSE (IF SUBSTR(T-BCOST.Gender,1,1) = "F" THEN "Female" ELSE "Other"))
              cRelation = SUBSTR(T-BCOST.Gender,2,1).
       CASE cRelation:
            WHEN "0" THEN cGender = cGender + "-1.Employee".
            WHEN "1" THEN cGender = cGender + "-2.Spouse".
            WHEN "2" THEN cGender = cGender + "-3.Child".
            WHEN "3" THEN cGender = cGender + "-4.Parent".
            WHEN "4" THEN cGender = cGender + "-5.Others".
            WHEN "8" THEN cGender = cGender + "-2.Dependant".
            WHEN "9" THEN cGender = cGender.
            WHEN "A" THEN cGender = "Any Person".
       END CASE.
       cClass = (IF SUBSTR(T-BCOST.Class,1,1) = "O"
                    THEN T-BCOST.Class
                    ELSE (T-BCOST.Class + " " + STRING(T-BCOST.NSSF,"+/-") + "SS")).
       EXPORT STREAM X-STREAM DELIMITER ","
              STRING(T-BCOST.GroupBus, "yes/no")
              T-BCOST.UndYear
              T-BCOST.Product
              cDeductible
              cClass
              " " + T-BCOST.IAgeBracket
              cGender
              T-BCost.NbrPersons
              T-BCost.NbrExposed
              dWritten 
              dEarned
              iClaims
              dPaidClaims
              (dOSClaims + dIBNRClaims)
              dEstimatedIBNR
              dTotClaims
              dClaimFrq
              dAvgClaim
              dAvgPrem
              dBurnCost
              dLossRatio
              dChgAmt
              .
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "BCostHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   EXPORT STREAM X-STREAM DELIMITER ","
          ""
          LC_CCDesc 
          LC_CCShort.
   CASE cAction:
        WHEN "1" THEN LC_Work = "NET CLAIMS".
        WHEN "2" THEN LC_Work = "NET CLAIMS + DISCOUNTS".
        WHEN "3" THEN LC_Work = "NET CLAIMS + DEDUCTIBLE".
        WHEN "4" THEN LC_Work = "NET CLAIMS + DEDUCTIBLE + DISCOUNTS".
   END CASE.
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work.
   CASE RB_Scope:
        WHEN "1" THEN LC_Work = "INDIVIDUAL AND GROUP BUSINESS".
        WHEN "2" THEN LC_Work = "INDIVIDUAL BUSINESS ONLY".
        WHEN "3" THEN LC_Work = "GROUP BUSINESS ONLY".
        WHEN "4" THEN LC_Work = cPolicyList.
   END CASE.
   LC_Work = LC_Work + " - Period: " + STRING(LD_FromDate,"99/99/9999") + " - " + STRING(LD_ToDate,"99/99/9999").
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "BCItems.txt"
          cSheetsList = cSheetsList + "," + cFileName.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   IF RB_ClaimItems > "1" THEN DO:
      FOR EACH T-BCITEMS NO-LOCK:
          ASSIGN cGender = (IF SUBSTR(T-BCITEMS.Gender,1,1) = "M" 
                            THEN "Male" 
                            ELSE (IF SUBSTR(T-BCITEMS.Gender,1,1) = "F" THEN "Female" ELSE "Other"))
                 cRelation = SUBSTR(T-BCITEMS.Gender,2,1).
          CASE cRelation:
               WHEN "0" THEN cGender = cGender + "-1.Employee".
               WHEN "1" THEN cGender = cGender + "-2.Spouse".
               WHEN "2" THEN cGender = cGender + "-3.Child".
               WHEN "3" THEN cGender = cGender + "-4.Parent".
               WHEN "4" THEN cGender = cGender + "-5.Others".
               WHEN "8" THEN cGender = cGender + "-2.Dependant".
               WHEN "9" THEN cGender = cGender.
               WHEN "A" THEN cGender = "Any Person".
          END CASE.
          iItemRec = iItemRec + 1.
          EXPORT STREAM X-STREAM DELIMITER ","
                 " " + T-BCITEMS.MedAct +
                       (IF LL_FullMedAct THEN " - " + T-BCITEMS.MedActDesc ELSE "")
                 " " + T-BCITEMS.ClaimItem
                 T-BCITEMS.Class
                 " " + T-BCITEMS.IAgeBracket
                 cGender
                 T-BCITEMS.NbrPersons
                 T-BCITEMS.NbrExposed
                 T-BCITEMS.NbrClaims
                 T-BCITEMS.OAClaims
                 T-BCITEMS.SSClaims
                 T-BCITEMS.NCovClaims
                 T-BCITEMS.DedClaims
                 T-BCITEMS.DiscClaims
                 T-BCITEMS.RecvClaims
                 T-BCITEMS.TotalClaims
                 T-BCITEMS.SavedClaims.
      END.
   END.
   ELSE DO:
      iItemRec = 1.
      EXPORT STREAM X-STREAM DELIMITER ","
         "ANALYSIS WAS NOT REQUESTED.".
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   
   HIDE cMsg1 IN FRAME MAIN-FRAME.
   ASSIGN cSheetsList    = GC_Dir + "BCostHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "D,W,W" /* Destination Sheet Column */
          cXLSNRec       = "4," +
                           TRIM(String(iXnRec,">>>>>9")) + "," +
                           TRIM(String(iItemRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExtractData MAIN-FRAME 
PROCEDURE ExtractData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Product   AS CHAR NO-UNDO.
DEF VAR LC_ProdType  AS CHAR NO-UNDO.
DEF VAR cCurCode     AS CHAR NO-UNDO.
DEF VAR cPrevRec     AS CHAR NO-UNDO.
DEF VAR iProd        AS INT  NO-UNDO.
DEF VAR iRec         AS INT  NO-UNDO.
DEF VAR iRStart      AS INT  NO-UNDO.
DEF VAR iPolicySeq   AS INT  NO-UNDO.
DEF VAR LL_ProcessPolicy AS LOG  NO-UNDO.

OUTPUT STREAM X-STREAM TO VALUE(GC_Dir + "BCostErr.txt") PAGED PAGE-SIZE 60.

DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   RUN CleanTempTables.
   IF RB_Scope = "4" THEN DO:
      ASSIGN cPolicy = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No))
             iRStart = (IF LL_Group THEN 0 ELSE 1)
             iPolicySeq = POLCOM.Policy_Seq + 1.
      POLREC-LOOP:
      DO iRec = iRStart TO 2:
         ASSIGN cRecType = STRING(iRec,"9").
         FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type = cRecType 
                               AND B-POLCOM.Product  = cProduct
                               AND B-POLCOM.Policy_No = iPolicyNo
                               AND B-POLCOM.Policy_Seq < iPolicySeq
                               AND (B-POLCOM.Und_Yr  = LI_UYear2 OR
                                    B-POLCOM.Und_Yr  = LI_UYear) NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-POLCOM THEN NEXT POLREC-LOOP.
         PROCESS EVENTS.
         IF LL_Stopped THEN LEAVE POLREC-LOOP.
         iPolicySeq = B-POLCOM.Policy_Seq - (B-POLCOM.Policy_Seq MODULO 100).
         IF B-POLCOM.Inception >= LD_ToDate OR
            B-POLCOM.Expiry    <= LD_FromDate THEN NEXT POLREC-LOOP.
         ASSIGN iPolSerNo  = B-POLCOM.Pol_SerNo.
         IF LL_Group THEN DO:
            RUN GetGroupScheme.
            IF RETURN-VALUE <> "" THEN NEXT POLREC-LOOP.
            ASSIGN cProdCode = "_GR"
                   iPolSerNo = GROUPS.Grp_SerNo.
         END.
         ELSE DO:
            cProdCode = POLCOM.Product.
            RUN GetAgeBrackets.
            IF RETURN-VALUE <> "" THEN NEXT POLREC-LOOP.
         END.
         FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CURRENCY THEN DO:
            RUN SetError ("Currency Code: " + POLCOM.Cur_Code + " was Not Found").
            NEXT POLREC-LOOP.
         END.
         LI_PrmRnd = CURRENCY.Nbr_Dec.
         RUN lib\GetCYRat.p(LD_ToDate, POLCOM.Cur_Code, OUTPUT LD_CYRate).
         LD_CurRate = LD_CYRate / LD_CCRate.
         RUN ProcessPolicy (cProdCode, iPolSerNo).
      END.
      HIDE cMsg1 cMsg2 B_Stop IN FRAME MAIN-FRAME.
      OUTPUT STREAM X-STREAM CLOSE.
      IF LL_Stopped THEN 
         RUN CleanTempTables.
      RETURN "".
   END.
   PRODUCT-LOOP:
   DO iProd = 1 TO NUM-ENTRIES(cProdList):
      ASSIGN LC_Product  = ENTRY(iProd, cProdList)
             LC_ProdType = ENTRY(iProd, cProdType)
             cProdStr    = ""
             cCurCode    = ""
             cRecType    = "1".
      FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN NEXT PRODUCT-LOOP.
      POLICY-LOOP:
      FOR EACH POLCOM WHERE POLCOM.Rec_Type = cRecType
                        AND POLCOM.Product  = LC_Product /*
                        AND (POLCOM.Und_Yr  = LI_UYear2 OR
                             POLCOM.Und_Yr  = LI_UYear) */ NO-LOCK,
          EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
          PROCESS EVENTS.
          IF LL_Stopped THEN LEAVE PRODUCT-LOOP.
          ASSIGN cPolicyName = POLCOM.PolicyName
                 cPolicy = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)).
                 LL_Group = (LC_ProdType <> "I").
          FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
          IF NOT AVAILABLE B-POLCOM THEN DO:
             RUN SetError ("Policy: " + POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No)) + " Not Found!").
             NEXT POLICY-LOOP.
          END.
          UNDYEAR-LOOP:
          REPEAT:
             IF B-POLCOM.Inception >= LD_ToDate OR
                B-POLCOM.Expiry    <= LD_FromDate THEN DO:
                IF B-POLCOM.Rec_Type = "1" AND
                   B-POLCOM.Expiry    <= LD_FromDate THEN NEXT POLICY-LOOP.
                /* DO NOTHING */
             END.
             ELSE DO:
                ASSIGN LI_UndYear = B-POLCOM.Und_Yr
                       LL_ProcessPolicy = yes.
                IF NOT LL_Group AND
                   cProdStr <> (TRIM(B-POLCOM.Product) + "-" + STRING(B-POLCOM.Str_No,"9999")) THEN DO:
                   RUN GetAgeBrackets.
                   IF RETURN-VALUE <> "" THEN NEXT PRODUCT-LOOP.
                END.
                IF cCurCode <> B-POLCOM.Cur_Code THEN DO:
                   RUN lib\GetCYRat.p(LD_ToDate, B-POLCOM.Cur_Code, OUTPUT LD_CYRate).
                   ASSIGN LD_CurRate = LD_CYRate / LD_CCRate
                          LI_PrmRnd = CURRENCY.Nbr_Dec
                          cCurCode  = B-POLCOM.Cur_Code.
                END.
                IF NOT LL_Group THEN DO:
                   ASSIGN cProdCode = LC_Product
                          iPolSerNo = B-POLCOM.Pol_SerNo.
                END.
                ELSE DO:
                   RUN GetGroupScheme.
                   IF RETURN-VALUE <> "" THEN DO:
                      LL_ProcessPolicy = no.
                   END.
                   ELSE DO:
                      ASSIGN cProdCode = "_GR"
                             iPolSerNo = GROUPS.Grp_SerNo
                             cProduct  = B-POLCOM.Product.
                   END.
                END.
                IF LL_ProcessPolicy THEN DO:
                   RUN ProcessPolicy (cProdCode, iPolSerNo).
                   IF LL_Stopped THEN LEAVE PRODUCT-LOOP.
                END.
             END.
             /* Try to get Policy image of Previous Period (if any) */
             ASSIGN iPolicySeq = B-POLCOM.Policy_Seq - (B-POLCOM.Policy_Seq MODULO 100)
                    cPrevRec   = (IF B-POLCOM.Rec_Type = "0" THEN "1" ELSE "2").
             FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = cPrevRec
                                   AND B-POLCOM.Product   = POLCOM.Product
                                   AND B-POLCOM.Policy_No = POLCOM.Policy_No
                                   AND B-POLCOM.Policy_Seq < iPolicySeq
                                /* AND (B-POLCOM.Und_Yr  = LI_UYear2 OR
                                        B-POLCOM.Und_Yr  = LI_UYear) */
                                    NO-LOCK NO-ERROR.
             IF NOT AVAILABLE B-POLCOM THEN LEAVE UNDYEAR-LOOP.
             IF B-POLCOM.Expiry < LD_FromDate THEN LEAVE UNDYEAR-LOOP.
          END.
      END.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   HIDE cMsg1 cMsg2 iCreated cPolicyName iError B_Stop IN FRAME MAIN-FRAME.
   IF LL_Stopped THEN 
      RUN CleanTempTables.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetAgeBrackets MAIN-FRAME 
PROCEDURE GetAgeBrackets :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND PRODUCT WHERE PRODUCT.Product = B-POLCOM.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN DO:
      RUN SetError("*** ERROR *** Could Not Find Product: " + B-POLCOM.Product).
      RETURN "ERROR".
   END.
     
   cProdStr = TRIM(B-POLCOM.Product) + "-" + STRING(B-POLCOM.Str_No,"9999").
   FIND CODES WHERE CODES.Tbl_Name = "_(_$" + PRODUCT.Template + ")" + cProdStr
                AND CODES.Code     = "A11" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      RUN SetError("*** ERROR *** Age Brackets for: " +
                   cProdStr + " was Not Found! Template: " +
                   "(A11) _(_$" + PRODUCT.Template + ")" + cProdStr).
      RETURN "ERROR".
   END.
   LC_AgeBrackets = "".
   DO i = 1 TO NUM-ENTRIES(CODES.Eng_Full) BY 2:
      LC_AgeBrackets = LC_AgeBrackets + "," + SUBSTR(ENTRY(i,CODES.Eng_Full),2).
   END.
   LC_AgeBrackets = SUBSTR(LC_AgeBrackets,2).

   FIND CODES WHERE CODES.Tbl_Name = "_(_$" + PRODUCT.Template + ")" + cProdStr
                AND CODES.Code     = "B11" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      RUN SetError("*** ERROR *** Deductible for: " +
                   cProdStr + " was Not Found! " +
                   "(B11) _(_$" + PRODUCT.Template + ")" + cProdStr).
      RETURN "ERROR".
   END.
   LC_Deductibles = (IF NUM-ENTRIES(CODES.Eng_Full) = 3 THEN "100" ELSE "").
   DO i = 2 TO NUM-ENTRIES(CODES.Eng_Full) BY 2:
      LC_Deductibles = LC_Deductibles + "," + 
                       TRIM(STRING(100 - DECIMAL(ENTRY(i,CODES.Eng_Full)))).
   END.
   IF SUBSTR(LC_Deductibles,1,1) = "," THEN
      LC_Deductibles = SUBSTR(LC_Deductibles,2).
   FIND CODES WHERE CODES.Tbl_Name = "_(_$" + PRODUCT.Template + ")" + cProdStr
                AND CODES.Code     = "B12" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      RUN SetError("*** ERROR *** I/P NSSF Discounts ýfor: " +
                   cProdStr + " was Not Found! " +
                   "(B12) _(_$" + PRODUCT.Template + ")" + cProdStr).
      RETURN "ERROR".
   END.
   LC_SSDiscounts = "0".  /* De Lux Class */
   DO i = 2 TO NUM-ENTRIES(CODES.Eng_Full) BY 2:
      LC_SSDiscounts = LC_SSDiscounts + "," + ENTRY(i,CODES.Eng_Full).
   END.
   /* MESSAGE "Age Brackets:" LC_AgeBrackets SKIP
           "-Deductibles:" LC_Deductibles SKIP
           "SS Discounts:" LC_SSDiscounts. */
   IF iError > 0 THEN
      DISPLAY iError WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetClaims MAIN-FRAME 
PROCEDURE GetClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iClaim        AS INT   NO-UNDO.
DEF VAR dOSClaim      AS DEC   NO-UNDO.
DEF VAR dClaimEval    AS DEC   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN iNbrClaims = 0
          dClaimsPaid = 0
          dClaimsOS   = 0
          dClaimsIBNR  = 0
          dClaimsDeduct = 0
          dClaimsDisc   = 0.
   CLAIMS-LOOP:
   FOR EACH CLAIMS WHERE CLAIMS.PIN = MSMADEP.PIN
                     AND CLAIMS.DateOccured >= LD_FromDate
                     AND CLAIMS.DateOccured <= LD_ToDate
                     AND CLAIMS.Product = B-POLCOM.Product
                     AND CLAIMS.Policy_No = B-POLCOM.Policy_No
                     AND CLAIMS.Pol_SerNo = B-POLCOM.Pol_SerNo                     
                     AND (CLAIMS.ClaimEval[1] + 
                          CLAIMS.FeesEval[1] + 
                          CLAIMS.RecoveryEval[1]) > 0 USE-INDEX CLMBYPIN NO-LOCK:
       /*
       DISPLAY STREAM D-STREAM CLAIMS.ClaimYear CLAIMS.ClaimNo CLAIMS.ClaimEval[3]
          WITH FRAME DDDD DOWN NO-LABEL STREAM-IO WIDTH 200.
       */
       RUN lib\GetCYRat.p (CLAIMS.DateOccured, LC_CCCur, OUTPUT dCCRate).
       ASSIGN LC_Work = SUBSTR(ENTRY(8, CLAIMS.MedIndex, " "),4)
              cClaimType = SUBSTR(LC_Work, 1, 1)
              iClaim     = (IF SUBSTR(LC_Work, 2, 1) = "I" THEN 1 ELSE 2).
       ASSIGN iNbrClaims [iClaim] = iNbrClaims [iClaim] + 1
              dClaimsPaid[iClaim] = dClaimsPaid[iClaim] +
                                    (CLAIMS.ClaimPaid[iCur] + CLAIMS.LFeesPaid[iCur] + CLAIMS.XFeesPaid[iCur] - CLAIMS.RecoveryAmt[iCur])
              dOSClaim = (CLAIMS.ClaimEval[iCur] + CLAIMS.FeesEval[iCur]) - (CLAIMS.ClaimPaid[iCur] + CLAIMS.LFeesPaid[iCur] + CLAIMS.XFeesPaid[iCur]).
       IF dOSClaim <> 0 THEN DO:
          IF cClaimType = "1" THEN DO:
             ASSIGN dClaimsOS [iClaim] = dClaimsOS [iClaim] + dOSClaim.
          END.
          ELSE DO:
             ASSIGN dClaimsIBNR [iClaim] = dClaimsIBNR [iClaim] + dOSClaim.
          END.
       END.
       IF CLAIMS.Cur_Code = LC_CCCur THEN DO:
          dConvRate = 1.
       END.
       ELSE DO:
          RUN lib\GetCYRat.p (CLAIMS.DateOccured, CLAIMS.Cur_Code, OUTPUT dPolCYRate).
          dConvRate = dPolCYRate / dCCRate.
       END.
       IF RB_ClaimItems > "1" THEN DO:
          ASSIGN cClass = (IF iClaim = 1
                              THEN (LC_IPClass + STRING(MSMADEP.IP_CNSS,"+/-") + "SS")
                              ELSE "O" + LC_OPClass)
                 cMedicalAct = SUBSTR(ENTRY(3, CLAIMS.MedIndex, " "),4).
          FIND CODES WHERE CODES.Tbl_Name = "MED-NSP"
                       AND CODES.Code = cMedicalAct NO-LOCK NO-ERROR.
          IF AVAILABLE CODES THEN 
             cMedActDesc = CODES.Eng_Full.
          ELSE
             cMedActDesc = "Not Found".
       END. 
       dClaimEval = 0.
       FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                          AND CLAIMRI.RecType = "3" NO-LOCK:
           ASSIGN dClaimsDisc   [iClaim] = dClaimsDisc   [iClaim] + 
                                           DECIMAL(ENTRY(4,CLAIMRI.FacStatus)) / dCCRate
                  dClaimsDeduct [iClaim] = dClaimsDeduct [iClaim] + 
                                           DECIMAL(ENTRY(3,CLAIMRI.FacStatus)) / dCCRate.
           IF RB_ClaimItems > "1" THEN DO:
              RUN CreateClaimItem.
           END. 
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetGroupScheme MAIN-FRAME 
PROCEDURE GetGroupScheme :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND GRPBNF WHERE GRPBNF.Pol_SerNo = B-POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GRPBNF THEN DO:
        RUN SetError ("*** ERROR *** Group Medical Benefit of Policy: " + cPolicy + " was Not Found!").
        RETURN "ERROR".
     END.
   FIND GRPPOL WHERE GRPPOL.Grp_Serial = GRPBNF.Grp_Serial NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GRPPOL THEN DO:
        RUN SetError ("*** ERROR *** Group Policy for Medical Benefit of Policy: " + cPolicy + " was Not Found!").
        RETURN "ERROR".
     END.
   dCharges = ((100 + (GRPPOL.Adm_Loading   + 
                       GRPPOL.Col_Loading)) / 100) *
              ((100 + (GRPBNF.Com_Loading)) / 100).
   FIND GROUPS WHERE GROUPS.Grp_SerNo = GRPPOL.Grp_SerNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GROUPS THEN DO:
        RUN SetError ("*** ERROR *** Group Scheme for Policy: " + cPolicy + " was Not Found!").
        RETURN "ERROR".
     END.
   IF NUM-ENTRIES(GRPPOL.Grp_Notes,"|") = 2 THEN
      LC_TarifBase = ENTRY(1, ENTRY(1,GRPPOL.Grp_Notes,"|")).
   ELSE
      LC_TarifBase = "A".
   IF LC_TarifBase = "A" THEN DO:
      ASSIGN LC_Work = ENTRY(2, GROUPS.OtherData,"|")
             LI_Work = NUM-ENTRIES(LC_Work, "/")
             LL_SameBrackets = yes.
      IF LI_Work > 3 THEN DO:
         LC_Prev = ENTRY(3, LC_Work, "/").
         DO i = 4 TO LI_Work:
            IF ENTRY(i, LC_Work, "/") <> LC_Prev THEN DO:
               LL_SameBrackets = no.
               LEAVE.
            END.
         END.
      END.
      
   END.
   ASSIGN LI_GrpFrq  = INTEGER(GROUPS.Bord_Frq)
          LI_PerDays = 365 / INTEGER(GROUPS.Bord_Frq).
          
   /* MESSAGE "Product:" cProdCode SKIP
           "Tarif Base:" LC_TarifBase SKIP
           "Same Brackets:" LL_SameBrackets SKIP
           "Loading:" dCharges. */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessPolicy MAIN-FRAME 
PROCEDURE ProcessPolicy :
/*------------------------------------------------------------------------------
  Purpose:  SNA: Written is Annualized Written/To write Premiums
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pProduct   AS CHAR NO-UNDO.
DEF INPUT PARAMETER pPolicy    AS INT  NO-UNDO.
DEF VAR LI_Age        AS INT  NO-UNDO.
DEF VAR LI_AgeIndex   AS INT  NO-UNDO.

DEF VAR LC_IPPlan     AS CHAR NO-UNDO.
DEF VAR LD_DiscRate   AS DEC  NO-UNDO.
DEF VAR LD_SSDisc     AS DEC  NO-UNDO.
DEF VAR LD_AnnPrem    AS DEC  NO-UNDO.

DEF VAR LC_Deductible AS CHAR NO-UNDO.
DEF VAR LC_DISCOUNT   AS CHAR NO-UNDO.
DEF VAR LD_DISCOUNT   AS DEC  NO-UNDO.
DEF VAR LD_Premium    AS DEC  NO-UNDO.
DEF VAR LD_Charges    AS DEC  NO-UNDO.
DEF VAR iClaim        AS INT  NO-UNDO.
DEF VAR cInsGender    AS CHAR NO-UNDO.

DEF VAR iUndYear      AS INT  NO-UNDO.
DEF VAR LD_IPAnn      AS DEC  NO-UNDO.
DEF VAR LD_OPAnn      AS DEC  NO-UNDO.
DEF VAR LD_WChg       AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_IPMaxAge = "99,99,99,99,99"
          LC_OPMaxAge = "99,99,99,99,99".
   /* SESSION:SET-WAIT-STATE("GENERAL"). */
   INSURED-LOOP:
   FOR EACH MSMADEP WHERE MSMADEP.Product = cProdCode
                      AND MSMADEP.Policy_No = pPolicy
                      AND MSMADEP.RecType < "2" NO-LOCK:
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE INSURED-LOOP.

       ASSIGN cMsg1 = "Policy: " + cPolicy + " Insured: " + TRIM(STRING(MSMADEP.PIN)) + 
                      " (" + B-POLCOM.Rec_Type + "-" + STRING(B-POLCOM.Policy_Seq,"9999") + ")"
              cMsg2 = (IF LENGTH(cMsg2) > 75 THEN ">" ELSE (cMsg2 + ">")).
       DISPLAY cMsg1 cMsg2 cPolicyName WITH FRAME MAIN-FRAME.
       IF NOT MSMADEP.IsCovered THEN NEXT INSURED-LOOP.
       ASSIGN dExpiry = (IF MSMADEP.Cancelled THEN MSMADEP.StatusDate ELSE B-POLCOM.Expiry).
       IF MSMADEP.EntryDate >= LD_ToDate OR
          dExpiry           <= LD_FromDate THEN NEXT INSURED-LOOP.
       ASSIGN iDays = MINIMUM(dExpiry, LD_ToDate) - MAXIMUM(Maximum(B-POLCOM.Inception,MSMADEP.EntryDate), LD_FromDate)
              iAge  = MSMADEP.Age.

       FIND CODES WHERE CODES.TBL_NAME = {&TEMPLATE-KEY} + B-POLCOM.PRODUCT + "-" + STRING(B-POLCOM.Str_No,"9999") 
                        AND CODES.CODE = "B12" NO-LOCK NO-ERROR. /*DISCOUNT*/

       IF NOT AVAILABLE CODES THEN DO:
           LD_DISCOUNT = 0.
       END.
       ELSE DO:
           LD_DISCOUNT = DEC(ENTRY(INT(SUBSTR(MSMADEP.IP_Class,2,1)) + 1 , ENTRY(2,ENG_FULL,"\"))) NO-ERROR.
           IF ERROR-STATUS:ERROR THEN LD_DISCOUNT = 0.
       END.
       IF LL_Group THEN DO: /* GROUP PLAN */
          ASSIGN LI_Relation  = INTEGER(MSMADEP.DepRelation) + 1
                 LD_IPPremium = 0
                 LD_OPPremium = 0
                 LD_OPAnn = 0
                 LD_IPAnn = 0
                 LC_IPDeductible = ""
                 LC_OPDeductible = ""
                 LL_FreeBaby  = (MSMADEP.NoClaimBonus = 100)
                 LI_Index = (IF LI_Relation = 5 THEN 4 ELSE LI_Relation)
                 LI_IPMaxAge = INTEGER(ENTRY(LI_Relation, LC_IPMaxAge)).
          IF MSMADEP.Age > LI_IPMaxAge AND
             MSMADEP.PACover = no THEN NEXT INSURED-LOOP.
          iCovered = 1.
          IF LC_TarifBase = "F" AND   
             MSMADEP.DepRelation <> "0" THEN DO:
             iCovered = 0.
          END.
          ELSE DO:
             FIND GRPMBR WHERE GRPMBR.Grp_SerNo = MSMADEP.Policy_No
                           AND GRPMBR.Grp_CertNo = MSMADEP.CertNo 
                           AND GRPMBR.RecType = MSMADEP.RecType NO-LOCK NO-ERROR.
             IF NOT AVAILABLE GRPMBR THEN DO:
                RUN DumpMSMADEP ("NO GRPMBR").
                NEXT INSURED-LOOP.
             END.
          END.

          /* IN-PATIENT */
          ASSIGN LC_MTrfKtg  = SUBSTR(MSMADEP.IP_Class,1,1).
          IF LC_TarifBase = "A" THEN DO:
             ASSIGN LC_TarifKey = "A" + (IF LL_SameBrackets 
                                            THEN "" 
                                            ELSE MSMADEP.DepRelation) +
                                        STRING(iAge,"99").
             FIND FIRST PRODTRF WHERE PRODTRF.Product = cProduct
                                  AND PRODTRF.Str_No  = GRPPOL.Grp_Serial
                                  AND PRODTRF.ZValue  = "I"
                                  AND PRODTRF.YValue >= LC_TarifKey NO-LOCK NO-ERROR.
          END.
          ELSE DO:
             CASE LC_TarifBase:
                  WHEN "P" THEN ASSIGN LC_TarifKey = LC_TarifBase + MSMADEP.DepRelation.
                  WHEN "F" THEN ASSIGN LC_TarifKey = LC_TarifBase + (IF GRPMBR.Marital = "M" THEN "2" ELSE "1").
                  WHEN "G" THEN ASSIGN LC_TarifKey = LC_TarifBase + MSMADEP.DepRelation + MSMADEP.Gender.
             END CASE.
             FIND PRODTRF WHERE PRODTRF.Product = cProduct
                            AND PRODTRF.Str_No  = GRPPOL.Grp_Serial
                            AND PRODTRF.ZValue  = "I"
                            AND PRODTRF.YValue  = LC_TarifKey NO-LOCK NO-ERROR.
          END.
          IF NOT AVAILABLE PRODTRF THEN DO:
             RUN DumpMSMADEP ("NOIP:" + LC_TarifKey).
             NEXT INSURED-LOOP.
          END.
          IF INDEX("0123", MSMADEP.IP_Class) = 0 THEN DO:
             RUN DumpMSMADEP ("Invalid I/P Class: " + MSMADEP.IP_Class).
             NEXT INSURED-LOOP.
          END.
          ASSIGN LI_IPClass = INTEGER(MSMADEP.IP_Class) + 1
                 LC_IPClass = MSMADEP.IP_Class
                 LI_Work    = LI_IPClass +
                              (IF NOT MSMADEP.IP_CNSS THEN 4 ELSE 0)
                 LD_Premium = PRODTRF.XValue[LI_work] * iCovered
                 LD_IPAnn   = LD_Premium * ((100 + MSMADEP.SubstandardPct) / 100) *
                              LI_GrpFrq.
          IF LD_Premium = 0 THEN DO:
             RUN DumpMSMADEP ("I/P Premium = 0").
             NEXT INSURED-LOOP.
          END.
          ASSIGN LD_Premium   = LD_Premium * 
                                ((100 + MSMADEP.SubstandardPct) / 100) *
                                (iDays / LI_PerDays)
                 LD_IPPremium = (IF LL_FreeBaby THEN 0 ELSE LD_Premium)
                 LD_IPAnn     = (IF LL_FreeBaby THEN 0 ELSE LD_IPAnn)
                 LC_IPDeductible = "Plan " + LC_IPClass.

          /* OUT-PATIENT */
          IF MSMADEP.OP_Cover <> "2" THEN DO:
             ASSIGN LI_OPMaxAge = INTEGER(ENTRY(LI_Relation, LC_OPMaxAge))
                    LI_OPPlan  = INTEGER(MSMADEP.OPCode)
                    LI_Work    = LI_OPPlan
                    LC_OPClass = MSMADEP.OPCode.
             IF  MSMADEP.Age > LI_OPMaxAge AND
                 MSMADEP.PACover = no THEN DO:
                 iCovered = 0.
             END.
             IF LC_TarifBase = "A" THEN DO:    
                ASSIGN LC_TarifKey = "A" + (IF LL_SameBrackets 
                                               THEN "" 
                                               ELSE (IF MSMADEP.DepRelation = "0" THEN "0" ELSE "1")) +
                                            STRING(iAge,"99").
                FIND FIRST PRODTRF WHERE PRODTRF.Product = cProduct
                                     AND PRODTRF.Str_No  = GRPPOL.Grp_Serial
                                     AND PRODTRF.ZValue  = "O"
                                     AND PRODTRF.YValue >= LC_TarifKey NO-LOCK NO-ERROR.
             END.
             ELSE DO:
                FIND PRODTRF WHERE PRODTRF.Product = cProduct
                               AND PRODTRF.Str_No  = GRPPOL.Grp_Serial
                               AND PRODTRF.ZValue  = "O"
                               AND PRODTRF.YValue  = LC_TarifKey NO-LOCK NO-ERROR.
             END.
             IF AVAILABLE PRODTRF THEN DO:
                ASSIGN LD_Premium = PRODTRF.XValue[LI_work]
                       LD_OPAnn   = LD_Premium * ((100 + MSMADEP.SubstandardPct) / 100) * LI_GrpFrq
                       LD_Premium = LD_Premium * ((100 + MSMADEP.SubstandardPct) / 100) *
                                    (iDays / LI_PerDays)
                       LD_OPPremium = (IF LL_FreeBaby THEN 0 ELSE LD_Premium)
                       LD_OPAnn     = (IF LL_FreeBaby THEN 0 ELSE LD_OPAnn)
                       LC_OPDeductible = "Plan " + MSMADEP.OPCode.
             END.
          END.
       END.
       ELSE DO:  /* INDIVIDUAL PLAN */          
          ASSIGN dCharges = B-POLCOM.ChargesPct
                 iCovered = 1
                 LD_IPPremium = 0
                 LD_OPPremium = 0
                 LD_OPAnn = 0
                 LD_IPAnn = 0
                 LC_IPDeductible = ""
                 LC_OPDeductible = ""
                 LI_AgeIndex = 0.
          IF MSMADEP.DepRelation = "0" AND NOT MSMADEP.IsCovered THEN NEXT INSURED-LOOP.
          DO i = 1 TO NUM-ENTRIES(LC_AgeBrackets):
             LI_Age = INTEGER(ENTRY(i,LC_AgeBrackets)).
             IF iAge <= LI_Age THEN DO:
                IF i = 1 AND MSMADEP.DepRelation <> "2" THEN NEXT.
                LI_AgeIndex = LI_Age.
                LEAVE.
             END.
          END.
          IF LI_AgeIndex = 0 THEN DO:
             RUN DumpMSMADEP ("AgeIndex = 0").
             NEXT INSURED-LOOP.
          END.
          ASSIGN LC_IPPlan   = SUBSTR(MSMADEP.IP_Class,1,1)
                 LC_IPClass  = SUBSTR(MSMADEP.IP_Class,2,1)
                 LC_Work     = "I" + LC_IPPlan
                 i           = INTEGER(LC_IPClass)
                 LD_DiscRate = DECIMAL(ENTRY(i,LC_SSDiscounts)).

          FIND PRODTRF WHERE PRODTRF.Product = B-POLCOM.Product
                         AND PRODTRF.Str_No  = B-POLCOM.Str_No
                         AND PRODTRF.ZValue  = LC_Work
                         AND PRODTRF.YValue  = STRING(LI_AgeIndex,"99") NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PRODTRF THEN DO:
             RUN DumpMSMADEP ("NO I/P Premium").
             NEXT INSURED-LOOP.
          END.
          
          ASSIGN LD_SSDisc  = (IF MSMADEP.IP_CNSS THEN LD_DiscRate ELSE 0)
                 LD_AnnPrem = PRODTRF.XValue[i]
                 LD_AnnPrem = LD_AnnPrem * ((100 - (LD_SSDisc +
                                                    MSMADEP.NoClaimBonus -
                                                    MSMADEP.SubstandardPct)) / 100)
                 LD_AnnPrem = (LD_AnnPrem * ((100 - LD_DISCOUNT) / 100) )
                 LD_IPAnn   = LD_AnnPrem
                 LD_IPPremium  = LD_AnnPrem * (iDays / 365)
                 LC_IPDeductible = "Plan " + LC_IPPlan.

          IF MSMADEP.OP_Cover <> "2" THEN DO:
             ASSIGN LC_OPPlan     = SUBSTR(MSMADEP.OPCode,1,1)
                    LC_OPClass    = SUBSTR(MSMADEP.OPCode,2,1)
                    i = INTEGER(LC_OPClass).
             FIND PRODTRF WHERE PRODTRF.Product = B-POLCOM.Product
                            AND PRODTRF.Str_No  = B-POLCOM.Str_No
                            AND PRODTRF.ZValue  = LC_Work
                            AND PRODTRF.YValue  = STRING(LI_AgeIndex,"99") NO-LOCK NO-ERROR.
             IF AVAILABLE PRODTRF THEN DO:
                ASSIGN LD_SSDisc  = 0
                       LD_AnnPrem = PRODTRF.XValue[i]
                       LD_AnnPrem = LD_AnnPrem * ((100 - (LD_SSDisc +
                                                          MSMADEP.NoClaimBonus -
                                                          MSMADEP.SubstandardPct)) / 100)
                       LD_AnnPrem = (LD_AnnPrem * ((100 - LD_DISCOUNT) / 100) )
                       LD_OPAnn   = LD_AnnPrem
                       LD_OPPremium  = LD_AnnPrem * (iDays / 365)
                       LC_OPDeductible = "Plan " + LC_OPPlan.
             END.
             ELSE DO:
                RUN DumpMSMADEP ("NO O/P Premium").
             END.
          END.
       END.

       IF iAge < 1 THEN DO:
          cAgeBracket = cAges[1].
       END.
       ELSE DO:
          DO i = 2 TO 20:
             IF iAge < iAges[i] THEN DO:
                cAgeBracket = cAges[i].
                LEAVE.
             END.
          END.
       END.
       
       cInsGender = (IF INDEX("MF",MSMADEP.Gender) = 0 THEN "M" ELSE MSMADEP.Gender).
       CASE RB_Relations:
            WHEN "1" THEN cRelation = cInsGender + MSMADEP.DepRelation.
            WHEN "2" THEN cRelation = cInsGender + (IF MSMADEP.DepRelation = "0" THEN "0" ELSE "8").
            WHEN "3" THEN cRelation = cInsGender + (IF MSMADEP.DepRelation = "4" THEN "3" ELSE MSMADEP.DepRelation).
            WHEN "9" THEN cRelation = cInsGender + "9".
            WHEN "A" THEN cRelation = "BA".
       END CASE.
       
       iUndYear = (IF LL_CombineUndYear THEN 0 ELSE LI_UndYear).

       RUN GetClaims.

       IF LD_IPPremium > 0 OR
          LL_FreeBaby OR
          iNbrClaims[1] > 0 THEN DO:
          ASSIGN LD_Premium = LD_IPPremium
                 LC_Deductible = LC_IPDeductible.
          IF LL_Group THEN DO:
             ASSIGN LD_Charges = LD_Premium
                    LD_Premium = LD_Premium / dCharges
                    LD_Charges = LD_Charges - LD_Premium
                    LD_WChg    = LD_IPAnn
                    LD_IPAnn   = LD_IPAnn / dCharges
                    LD_WChg    = LD_WChg - LD_IPAnn.
          END.
          ELSE DO:
             ASSIGN LD_Charges = LD_Premium * dCharges / 100
                    LD_WChg    = LD_IPAnn   * dCharges / 100.
          END.

          ASSIGN iCreated = iCreated + 1.
          DISPLAY iCreated WITH FRAME MAIN-FRAME.
          CREATE T-BCINS.
          ASSIGN T-BCINS.UndYear      = iUndYear
                 T-BCINS.Product      = B-POLCOM.Product
                 T-BCINS.Policy_No    = B-POLCOM.Policy_no
                 T-BCINS.PIN          = MSMADEP.PIN
                 T-BCINS.CertNo       = MSMADEP.CertNo
                 T-BCINS.Deductible   = LC_Deductible
                 T-BCINS.Class        = LC_IPClass
                 T-BCINS.NSSF         = MSMADEP.IP_CNSS
                 T-BCINS.IAgeBracket  = cAgeBracket
                 T-BCINS.InceptionAge = iAge
                 T-BCINS.Gender       = cRelation
                 T-BCINS.GroupBus     = LL_Group
                 T-BCINS.DaysCovered  = iDays
                 T-BCINS.WrittenPrem  = LD_IPAnn
                 T-BCINS.WrittenChrg  = LD_WChg
                 T-BCINS.EarnedPrem   = LD_Premium
                 T-BCINS.EarnedChrg   = LD_Charges
                 T-BCINS.NbrClaims    = iNbrClaims[1]
                 T-BCINS.PaidClaims   = dClaimsPaid[1]
                 T-BCINS.OSClaims     = dClaimsOS[1]
                 T-BCINS.IBNRClaims   = dClaimsIBNR[1]
                 T-BCINS.DedClaims    = dClaimsDeduct[1]
                 T-BCINS.DiscClaims   = dClaimsDisc[1].
       END.
       
       IF iNbrClaims[2] > 0 OR
          (MSMADEP.OP_Cover <> "2" AND
           (LD_OPPremium > 0 OR
            LL_FreeBaby)) THEN DO:
          ASSIGN LD_Premium = LD_OPPremium
                 LC_Deductible = LC_OPDeductible.
          IF LL_Group THEN DO:
             ASSIGN LD_Charges = LD_Premium
                    LD_Premium = LD_Premium / dCharges
                    LD_Charges = LD_Charges - LD_Premium
                    LD_WChg    = LD_OPAnn
                    LD_OPAnn   = LD_OPAnn / dCharges
                    LD_WChg    = LD_WChg - LD_OPAnn.
          END.
          ELSE DO:
             ASSIGN LD_Charges = LD_Premium * dCharges / 100
                    LD_WChg    = LD_OPAnn   * dCharges / 100.
          END.
          ASSIGN iCreated = iCreated + 1.
          DISPLAY iCreated WITH FRAME MAIN-FRAME.
          CREATE T-BCINS.
          ASSIGN T-BCINS.UndYear      = iUndYear
                 T-BCINS.Product      = B-POLCOM.Product
                 T-BCINS.Policy_No    = B-POLCOM.Policy_no
                 T-BCINS.PIN          = MSMADEP.PIN
                 T-BCINS.CertNo       = MSMADEP.CertNo
                 T-BCINS.Deductible   = LC_Deductible
                 T-BCINS.Class        = "O" + LC_OPClass
                 T-BCINS.NSSF         = MSMADEP.IP_CNSS
                 T-BCINS.IAgeBracket  = cAgeBracket
                 T-BCINS.InceptionAge = iAge
                 T-BCINS.Gender       = cRelation
                 T-BCINS.GroupBus     = LL_Group
                 T-BCINS.DaysCovered  = iDays
                 T-BCINS.WrittenPrem  = LD_OPAnn
                 T-BCINS.WrittenChrg  = LD_WChg
                 T-BCINS.EarnedPrem   = LD_Premium
                 T-BCINS.EarnedChrg   = LD_Charges
                 T-BCINS.NbrClaims    = iNbrClaims[2]
                 T-BCINS.PaidClaims   = dClaimsPaid[2]
                 T-BCINS.OSClaims     = dClaimsOS[2]
                 T-BCINS.IBNRClaims   = dClaimsIBNR[2]
                 T-BCINS.DedClaims    = dClaimsDeduct[2]
                 T-BCINS.DiscClaims   = dClaimsDisc[2].
       END.
   END.
   /* SESSION:SET-WAIT-STATE(""). */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RefreshAges MAIN-FRAME 
PROCEDURE RefreshAges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-AGES:
       DELETE T-AGES.
   END.
   ASSIGN i = 0
          iAges = 9999
          cAges = "".
   FOR EACH CODES WHERE CODES.Tbl_Name = "_Med-BurnCost-Ages" NO-LOCK:
       ASSIGN i = i + 1
              iAges[i] = INTEGER(CODES.Code)
              cAges[i] = CODES.Eng_Full.
   END.

   DO i = 1 TO 20:
      CREATE T-AGES.
      ASSIGN T-AGES.AgeUL = iAges[i]
             T-AGES.AgeDesc =cAges[i].
   END.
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
DEF INPUT PARAMETER pMsg   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   iError = iError + 1.
   DISPLAY STREAM X-STREAM
           "*** ERROR ***"
           pMsg FORMAT "X(100)"
      WITH FRAME ERR-FRAME DOWN NO-LABEL STREAM-IO WIDTH 240.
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
   RUN CheckLicense.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   RUN lib\CanDoIt.p ("BurnCost", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RUN lib\CanDoIt.p ("BurnCost", "SAVE-AGES", OUTPUT LL_CanSaveAges).
   ASSIGN LD_ToDate = DATE(MONTH(TODAY),1, YEAR(TODAY))
          LD_FromDate = LD_ToDate.
   RUN lib\SubMth.p (INPUT-OUTPUT LD_FromDate, 3).
   ASSIGN LI_UYear  = YEAR(LD_FromDate)
          LI_UYear2 = LI_UYear - 1.
   RUN RefreshAges.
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

   CASE GC_CoDir:
        WHEN "SNA"  THEN iCur = 3.
        WHEN "NISR" THEN iCur = 3.
               OTHERWISE iCur = 3.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateAges MAIN-FRAME 
PROCEDURE UpdateAges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO TRANSACTION 
   ON ERROR  UNDO, LEAVE
   ON ENDKEY UNDO, LEAVE
   ON STOP   UNDO, LEAVE
   ON QUIT   UNDO, LEAVE:
   FOR EACH CODES WHERE CODES.Tbl_Name = "_Med-BurnCost-Ages":
       DELETE CODES.
   END.
   AGE-LOOP:
   FOR EACH T-AGES WHERE T-Ages.AgeUL < 9999 NO-LOCK:
       CREATE CODES.
       ASSIGN CODES.Tbl_Name = "_Med-BurnCost-Ages"
              CODES.Code     = TRIM(STRING(T-AGES.AgeUL,">>99"))
              LI_Work        = T-AGES.AgeUL
              CODES.Eng_Full = T-AGES.AgeDesc.
   END.
   CREATE CODES.
   ASSIGN CODES.Tbl_Name = "_Med-BurnCost-Ages"
          CODES.Code     = "9999"
          CODES.Eng_Full = TRIM(STRING(LI_Work + 1,">>99")) + "+"
          CODES.Eng_Short = GC_UserID
          CODES.Frn_Short = STRING(TODAY,"99/99/9999")
          CODES.Arb_Short = STRING(TIME,"HH:MM").
END.
MESSAGE "Age Brackets were Successfully Saved." SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_FromDate LD_ToDate LD_IBNREst RB_Scope.
   IF LD_ToDate < LD_FromDate OR
      ABSOLUTE(LD_ToDate - LD_FromDate) < 30 THEN DO:
      MESSAGE "Invalid Period Dates - Please Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_FromDate.
      RETURN "ERROR".
   END.
   ASSIGN LI_UYear = YEAR(LD_FromDate).
   /*
   IF YEAR(LD_FromDate) <> YEAR(LD_ToDate) THEN DO:
      MESSAGE "Period Dates must Belong to Same Underwriting Year!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_FromDate.
      RETURN "ERROR".
   END.
   */
   iPeriod = LD_ToDate - LD_FromDate.
   RUN lib\GetCYRat.p(LD_ToDate, LC_CCCur, OUTPUT LD_CCRate).
   
   IF RB_Scope= "4" THEN DO:
      ASSIGN cProduct iPolicyNo.
      IF NOT LL_CleanInsureds THEN DO:
         FIND FIRST T-BCINS WHERE T-BCINS.Product = cProduct
                              AND T-BCINS.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
         IF AVAILABLE T-BCINS THEN DO:
            MESSAGE "Policy no:" TRIM(cProduct) + "/" + TRIM(STRING(iPolicyNo)) "was Already Processed!" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            APPLY "ENTRY" TO iPolicyNo.
            RETURN "ERROR".
         END.
         ELSE DO:
            cPolicyList = cPolicyList + " " + TRIM(cProduct) + "/" + TRIM(STRING(iPolicyNo)).
            DISPLAY cPolicyList WITH FRAME MAIN-FRAME.
         END.
      END.
      ELSE DO:
         cPolicyList = cPolicyList + " " + TRIM(cProduct) + "/" + TRIM(STRING(iPolicyNo)).
         DISPLAY cPolicyList WITH FRAME MAIN-FRAME.
      END.
      FIND PRODUCT WHERE PRODUCT.Product = cProduct NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN DO:
         MESSAGE "Product:" cProduct "was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO cProduct.
         RETURN "ERROR".
      END.
      LL_Group = PRODUCT.Group_Pol.
      FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "1"
                          AND POLCOM.Product  = cProduct
                          AND POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         IF LL_Offer THEN DO:
            FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "0"
                                AND POLCOM.Product  = cProduct
                                AND POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
         END.
         ELSE DO:
            MESSAGE "Policy#" TRIM(cProduct) + "/" + TRIM(STRING(iPolicyNo)) "was Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO iPolicyNo.
            RETURN "ERROR".
         END.
      END.
      LI_UndYear = POLCOM.Und_Yr.
      /*
      IF POLCOM.Inception > LD_ToDate OR
         POLCOM.Expiry    < LD_FromDate THEN DO:
         MESSAGE "Policy#" TRIM(cProduct) + "/" + TRIM(STRING(iPolicyNo)) "is Outside Analysis Dates!" SKIP(1)
                 "  Inception:" STRING(POLCOM.Inception,"99/99/9999")
                 "  - Expiry:" STRING(POLCOM.Expiry,"99/99/9999") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO iPolicyNo.
         RETURN "ERROR".
      END.
      */
      iPolSerNo = POLCOM.Pol_SerNo.
   END.
   ELSE DO:
      ASSIGN cProdList = ""
             cProdType = "".
      FOR EACH PRODUCT WHERE PRODUCT.Category = "H" NO-LOCK:
          IF (RB_Scope = "2" AND
              PRODUCT.Group_Pol) OR
             (RB_Scope = "3" AND
              NOT PRODUCT.Group_Pol) THEN NEXT.
          ASSIGN cProdList = cProdList + "," + PRODUCT.Product
                 cProdType = cProdType + "," + (IF PRODUCT.Group_Pol THEN "G" ELSE "I").
      END.
      IF cProdList = "" THEN DO:
         MESSAGE "No Medical Product was Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO RB_Scope.
         RETURN "ERROR".
      END.
      ASSIGN cProdList = SUBSTR(cProdList,2)
             cProdType = SUBSTR(cProdType,2).
   END.
   i = 0.
   FOR EACH T-AGES NO-LOCK:
       ASSIGN i = i + 1
              iAges[i] = T-AGES.AgeUL
              cAges[i] = T-AGES.AgeDesc.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE WaiveAges MAIN-FRAME 
PROCEDURE WaiveAges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-AGES:
       DELETE T-AGES.
   END.
   ASSIGN i = 0
          iAges = 9999
          cAges = "".
   DO i = 1 TO 20:
      CREATE T-AGES.
      ASSIGN T-AGES.AgeUL = iAges[i]
             T-AGES.AgeDesc =cAges[i].
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

