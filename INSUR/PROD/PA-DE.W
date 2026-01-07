&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\Prod\PA-DE.w
 Description: Personal Accident Subject Matter Assured
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  PRODUCT DEFINITIONS                                      */

&SCOPED-DEFINE PRODUCT-TABLE    SMAPA
&SCOPED-DEFINE TEMPLATE-KEY     "_$PA"
&SCOPED-DEFINE CVR-ACC-DEATH    "ADR"
&SCOPED-DEFINE CVR-ACC-PTD      "PTD"
&SCOPED-DEFINE CVR-WEEKLY-INC   "WIR"
&SCOPED-DEFINE CVR-MEDICAL-EXP  "MXR"
&SCOPED-DEFINE CVR-WAR-DEATH    "WDR"
&SCOPED-DEFINE CVR-WAR-PTD      "WPR"
&SCOPED-DEFINE GET-BENEFICIARY  yes
&SCOPED-DEFINE MAX-CHAR-SIZE    800
&SCOPED-DEFINE MAX-NBR-LINES    20
&SCOPED-DEFINE TO-LIMITS-RATE   (XLD_PolCurRate / XLD_LimCurRate)
&SCOPED-DEFINE TO-POLICY-RATE   (XLD_LimCurRate / XLD_PolCurRate)

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           SMAPA
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST     */
&SCOPED-DEFINE RETURN-LIST      LL_MedExp, LL_WarCover, LC_WarExposure, LL_PTDCover, LL_Accident, LL_WeeklyIncome, LL_OverrideRates
&SCOPED-DEFINE PRE-RUN          DisplayFields
&SCOPED-DEFINE RUN-CLOSE-CODE   CleanMSWord
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

{incl\TM-InitX.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR LL_1UWMember       AS LOG           NO-UNDO.
 DEF SHARED VAR LL_2UWMember       AS LOG           NO-UNDO.
 DEF SHARED VAR LL_3UWMember       AS LOG           NO-UNDO.
 DEF SHARED VAR LI_UWLevel         AS INT           NO-UNDO.
 DEF SHARED VAR LL_CanEdit         AS LOG           NO-UNDO.
 
 DEF PARAMETER BUFFER POLCOM    FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS   FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT   FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR   FOR PRODSTR.
 DEF PARAMETER BUFFER SYSENV    FOR SYSENV.
 DEF INPUT PARAMETER P_Action   AS CHAR NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR LL_CanEdit    AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_1UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_2UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 0   NO-UNDO.
 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEF VAR P_Action      AS CHAR INIT "View" NO-UNDO.
 FIND POLCOM WHERE POLCOM.Pol_SerNo = 107521 NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
 FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
 FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
 FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
&ENDIF

DEF VAR LI_ColAdr        AS INT   NO-UNDO.
DEF VAR LL_Error         AS LOG   NO-UNDO.
DEF VAR LL_Enable        AS LOG   NO-UNDO.
DEF VAR i                AS INT   NO-UNDO.

{insur\prod\PA-VAR.i NEW}                     /* Declare PA Variabless  */

DEF VAR LD_ADR           AS DEC   NO-UNDO.    /* Death Rate /mil */
DEF VAR LD_PTD           AS DEC   NO-UNDO.    /* PTD Rate /mil */
DEF VAR LD_WIR           AS DEC   NO-UNDO.    /* W/I Rate */
DEF VAR LD_WIM           AS DEC   NO-UNDO.    /* Max. W/I Amount */
DEF VAR LD_WLS           AS DEC   NO-UNDO.    /* Max. W/I as % of SI */
DEF VAR LD_WLI           AS DEC   NO-UNDO.    /* Max. W/I as % of Ann.Income */
DEF VAR LI_WID           AS DEC   NO-UNDO.    /* W/I Deductible #Weeks */
DEF VAR LD_WDL           AS DEC   NO-UNDO.    /* W/I Adjustment Ratio */
DEF VAR LD_MXR           AS DEC   NO-UNDO.    /* Med Exp. Rate % */
DEF VAR LD_MXM           AS DEC   NO-UNDO.    /* Max. M/X as % of SI */
DEF VAR LD_MXS           AS DEC   NO-UNDO.    /* Max. M/X Amount */
DEF VAR LD_WRX           AS DEC   NO-UNDO.    /* War Exposure Loading */
DEF VAR LC_WIDList       AS CHAR  NO-UNDO.    /* Class W/I Deduct. Limits List */
DEF VAR LC_WIDWeeks      AS CHAR  NO-UNDO.    /* Class W/I Deduct. #Weeks */

{insur\prod\SMADef.i}    /* Definitions for SMA Programs */

&SCOPED-DEFINE RUN-CLOSE-CODE   CleanMSWord

{incl\WordDef.i}         /* MS-Word MailMerge Declarations */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type SMAPA.TravelPolicy ~
SMAPA.InsStatus POLCOM.OldSystem 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES POLCOM SMAPA
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-define SECOND-ENABLED-TABLE SMAPA
&Scoped-Define ENABLED-OBJECTS LI_Prof_Code LL_OverrideRates LC_Loc_Code ~
LC_Message LD_SumInsured LL_PTDCover LL_WarCover LD_WarPctSI LC_WarExposure ~
LL_WeeklyIncome LI_WIncome LL_MedExp LI_MXLimit LI_MXDeduct B_Reports ~
B_Help Bn_Cancel LC_Beneficiary 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type SMAPA.TravelPolicy ~
SMAPA.InsStatus POLCOM.OldSystem POLCOM.Policy_No POLCOM.Policy_Seq ~
POLCOM.Inception POLCOM.Product POLCOM.Proposal POLCOM.Expiry ~
POLCOM.EndInception POLCOM.Nbr_Risks 
&Scoped-Define DISPLAYED-OBJECTS LD_InsDOB LI_Age LI_Prof_Code ~
LC_Profession LC_OccupClass LL_OverrideRates LC_LocExposure LC_Loc_Code ~
LC_Location LC_Message LL_Accident LD_SumInsured LD_DthRate SB_DthRate ~
LI_AccPrem LL_PTDCover LD_PTDRate SB_PTDRate LL_WarCover LD_WarPctSI ~
LD_WarDthRate SB_WarDthRate LC_WarExposure LD_WarSumInsured LD_WarPTDRate ~
SB_WarPTDRate LI_WarPrem LL_WeeklyIncome LI_AnnIncome LI_WIncome LD_WIRate ~
SB_WIRate LI_WIPrem LI_WIDeduct LL_MedExp LI_MXLimit LD_MXRate SB_MXRate ~
LI_MXPrem LI_MXDeduct LI_TotalPrem LC_Beneficiary LI_PIN LC_PINName ~
LC_Product LI_Insured LC_InsuredName LI_RiskNo LC_CurDesc LI_NbrErr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_InsDOB LI_Age LC_Profession LC_LocExposure ~
LC_Location LC_Message LL_Accident LD_DthRate LI_AccPrem LD_PTDRate ~
LL_WarCover LD_WarDthRate LD_WarSumInsured LD_WarPTDRate LI_WarPrem ~
LD_WIRate LI_WIPrem LI_WIDeduct LD_MXRate LI_MXPrem LI_TotalPrem LI_PIN ~
LC_PINName POLCOM.Policy_No POLCOM.Inception POLCOM.Product LC_Product ~
POLCOM.Proposal POLCOM.Expiry LI_Insured LC_InsuredName POLCOM.EndInception ~
LI_RiskNo POLCOM.Nbr_Risks LC_CurDesc LI_NbrErr 
&Scoped-define List-2 LI_Prof_Code LC_OccupClass LL_OverrideRates ~
LC_Loc_Code LD_SumInsured LL_PTDCover LD_WarPctSI LC_WarExposure ~
LL_WeeklyIncome LI_AnnIncome LI_WIncome LL_MedExp LI_MXLimit LI_MXDeduct ~
LC_Beneficiary 
&Scoped-define List-3 B_Done Bn_Reset Bn_Validate Bn_Clauses 
&Scoped-define List-6 LD_DthRate LD_PTDRate LD_WarDthRate LD_WarPTDRate ~
LD_WIRate LD_MXRate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Clauses 
     LABEL "Special Clauses":L 
     SIZE 16.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reset 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Reset":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Validate 
     LABEL "&Validate":L 
     SIZE 9.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE LC_Beneficiary AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 78.4 BY 2.81 TOOLTIP "Beneficiary Clause"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Message AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 37 BY 8.91 TOOLTIP "Errors / Warnings details"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_VoyageDesc AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 69.6 BY 2.81 TOOLTIP "Voyage Description"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 55.6 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Location AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 51 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Loc_Code AS CHARACTER FORMAT "X(8)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_OccupClass AS CHARACTER FORMAT "X(1)" 
     LABEL "Class" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 55.6 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 55.6 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Profession AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 51 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_DthRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_InsDOB AS DATE FORMAT "99/99/9999" 
     LABEL "DOB" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_MXRate AS DECIMAL FORMAT ">>9.99 %" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PTDRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_SumInsured AS DECIMAL FORMAT ">>>,>>>,>>>,>>9" INITIAL 0 
     LABEL "(&A)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_WarDthRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     LABEL "Death" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WarPctSI AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "as % (A)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_WarPTDRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     LABEL "PTD" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WarSumInsured AS DECIMAL FORMAT ">>>,>>>,>>>,>>>" INITIAL 0 
     LABEL "Passive war SI" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05 TOOLTIP "War Sum Insured"
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_WIRate AS DECIMAL FORMAT ">>9.99 %" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_AccPrem AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Age AS INTEGER FORMAT "->>9":U INITIAL 0 
     LABEL "Age" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_AnnIncome AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "&Income/year" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>9" INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_MXDeduct AS INTEGER FORMAT ">,>>>,>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_MXLimit AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_MXPrem AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_NbrErr AS INTEGER FORMAT " >>9":U INITIAL 0 
     LABEL "Warn" 
      VIEW-AS TEXT 
     SIZE 6.2 BY .62 TOOLTIP "#Errors/Warnings"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Prof_Code AS INTEGER FORMAT ">>>>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.4 BY 1 TOOLTIP "Profession"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_RiskNo AS INTEGER FORMAT " >>>,>>9" INITIAL 1 
     LABEL "Risk#" 
      VIEW-AS TEXT 
     SIZE 10 BY .62
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_TotalPrem AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Total Annual Net Premium" 
     VIEW-AS FILL-IN 
     SIZE 14.2 BY 1.05
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_WarPrem AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_WIDeduct AS INTEGER FORMAT "9 weeks" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_WIncome AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Wee&kly Income" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_WIPrem AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE SB_DthRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SB_MXRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SB_PTDRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SB_WarDthRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SB_WarPTDRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SB_WIRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_LocExposure AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "None", "0",
"Moderate", "1",
"Excessive", "2"
     SIZE 13.2 BY 1.95 TOOLTIP "Entered Location War Exposure"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_WarExposure AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "None", "0",
"Moderate", "1",
"Excessive", "2"
     SIZE 13.8 BY 1.95 TOOLTIP "War Exposure"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25 BY 3.24.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.2 BY 3.24.

DEFINE RECTANGLE RECT-69
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.8 BY 3.71.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.4 BY 2.52.

DEFINE RECTANGLE RECT-71
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81.6 BY 1.95.

DEFINE RECTANGLE RECT-72
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 149.2 BY 9.52.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 109 BY .19
     BGCOLOR 15 FGCOLOR 1 .

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 109 BY .19
     BGCOLOR 15 FGCOLOR 1 .

DEFINE RECTANGLE RECT-75
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81.6 BY 2.38.

DEFINE VARIABLE LL_Accident AS LOGICAL INITIAL yes 
     LABEL "Accidental Death":L 
     VIEW-AS TOGGLE-BOX
     SIZE 27.2 BY 1
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 54 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_MedExp AS LOGICAL INITIAL no 
     LABEL "&Medical Expenses":L 
     VIEW-AS TOGGLE-BOX
     SIZE 28.2 BY 1.05 TOOLTIP "Activate if Medical Expenses Cover is Applicable"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_OverrideRates AS LOGICAL INITIAL no 
     LABEL "&Substandard":L 
     VIEW-AS TOGGLE-BOX
     SIZE 20.2 BY .81 TOOLTIP "Activate to enter Substandard Loading"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PTDCover AS LOGICAL INITIAL no 
     LABEL "&PTD":L 
     VIEW-AS TOGGLE-BOX
     SIZE 10.4 BY 1.05 TOOLTIP "Activate if PTD is Applicable"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_WarCover AS LOGICAL INITIAL no 
     LABEL "Passive War":L 
     VIEW-AS TOGGLE-BOX
     SIZE 21 BY 1
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_WeeklyIncome AS LOGICAL INITIAL no 
     LABEL "&Weekly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 14.2 BY 1 TOOLTIP "Activate if Weekly Income is Applicable"
     FGCOLOR 1 FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Rec_Type AT ROW 1.29 COL 83.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3"
          SIZE 12.2 BY 3.33
          FGCOLOR 1 FONT 4
     LD_InsDOB AT ROW 3.29 COL 10 COLON-ALIGNED HELP
          "Insured Date of Birth" DEBLANK  AUTO-RETURN 
     LI_Age AT ROW 3.29 COL 30 COLON-ALIGNED
     SMAPA.TravelPolicy AT ROW 3.71 COL 127
          VIEW-AS TOGGLE-BOX
          SIZE 22 BY .86
          FGCOLOR 4 FONT 23
     SMAPA.InsStatus AT ROW 3.86 COL 108.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Normal", "N":U,
"PTDisabled", "P":U,
"Deceased", "D":U
          SIZE 16.6 BY 2.57 TOOLTIP "Insured's Last Known Status"
          FGCOLOR 4 FONT 4
     POLCOM.OldSystem AT ROW 4.67 COL 127
          VIEW-AS TOGGLE-BOX
          SIZE 19.4 BY .86
          FGCOLOR 3 FONT 23
     LI_Prof_Code AT ROW 5.24 COL 2.6 HELP
          "Insured's Profession" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Profession AT ROW 5.24 COL 17.4 NO-LABEL
     LC_OccupClass AT ROW 5.24 COL 74.6 COLON-ALIGNED HELP
          "Occupation Class" DEBLANK  AUTO-RETURN 
     LL_OverrideRates AT ROW 5.62 COL 127 HELP
          "Check to Override Rates & Restrictions"
     LL_FleetPolicy AT ROW 6.81 COL 83.6
     LC_LocExposure AT ROW 6.86 COL 69 NO-LABEL
     LC_Loc_Code AT ROW 7.05 COL 2.6 HELP
          "Insured's Residence Location" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Location AT ROW 7.05 COL 17.4 NO-LABEL
     LC_Message AT ROW 9.29 COL 112.8 NO-LABEL
     LL_Accident AT ROW 9.95 COL 3.2 HELP
          "Cover is Mandatory"
     LD_SumInsured AT ROW 9.95 COL 34 COLON-ALIGNED HELP
          "Accidental Death Sum Insured" AUTO-RETURN 
     LD_DthRate AT ROW 9.95 COL 54.8 COLON-ALIGNED HELP
          "Accidental Death Rate/mil" NO-LABEL
     SB_DthRate AT ROW 9.95 COL 66.2 COLON-ALIGNED HELP
          "Accidental Death Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_AccPrem AT ROW 9.95 COL 79.4 COLON-ALIGNED NO-LABEL
     LL_PTDCover AT ROW 11.05 COL 36 HELP
          "Apply Permanent & Total Disability?"
     LD_PTDRate AT ROW 11.05 COL 54.8 COLON-ALIGNED HELP
          "Accident PTD Rate/mil" NO-LABEL
     SB_PTDRate AT ROW 11.05 COL 66.2 COLON-ALIGNED HELP
          "PTD Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
     LL_WarCover AT ROW 12.14 COL 3.2 HELP
          "Apply War Risk?"
     LD_WarPctSI AT ROW 12.14 COL 34 COLON-ALIGNED HELP
          "War Sum Insured as % of (A)" AUTO-RETURN 
     LD_WarDthRate AT ROW 12.14 COL 54.8 COLON-ALIGNED HELP
          "War Death Rate/mil"
     SB_WarDthRate AT ROW 12.14 COL 66.2 COLON-ALIGNED HELP
          "War Death Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_WarExposure AT ROW 12.14 COL 97.6 HELP
          "Set War Risk Exposure based on Insured's Residence" NO-LABEL
     LD_WarSumInsured AT ROW 13.24 COL 26.4 COLON-ALIGNED HELP
          "Accidental Death Sum Insured" AUTO-RETURN 
     LD_WarPTDRate AT ROW 13.24 COL 54.8 COLON-ALIGNED HELP
          "War PTD Rate /mil"
     SB_WarPTDRate AT ROW 13.24 COL 66.2 COLON-ALIGNED HELP
          "War PTD Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LI_WarPrem AT ROW 13.24 COL 79.4 COLON-ALIGNED NO-LABEL
     LL_WeeklyIncome AT ROW 14.67 COL 3.2 HELP
          "Apply Weekly Indemnity Cover?"
     LI_AnnIncome AT ROW 14.67 COL 34 COLON-ALIGNED HELP
          "Insured's Declared Annual Income" AUTO-RETURN 
     LI_WIncome AT ROW 15.76 COL 34 COLON-ALIGNED HELP
          "Required Weekly Income" DEBLANK  AUTO-RETURN 
     LD_WIRate AT ROW 15.76 COL 54.8 COLON-ALIGNED HELP
          "Weekly Income Rate %" NO-LABEL
     SB_WIRate AT ROW 15.76 COL 66.2 COLON-ALIGNED HELP
          "Weekly Income Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_WIPrem AT ROW 15.76 COL 79.4 COLON-ALIGNED NO-LABEL
     LI_WIDeduct AT ROW 15.76 COL 95 COLON-ALIGNED HELP
          "Nbr. of Deductible Weeks" NO-LABEL
     LL_MedExp AT ROW 17.19 COL 3.2 HELP
          "Apply Medical Expenses Cover?"
     LI_MXLimit AT ROW 17.19 COL 34 COLON-ALIGNED HELP
          "Medical Expenses Limit /Claim" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_MXRate AT ROW 17.19 COL 54.8 COLON-ALIGNED HELP
          "Medical Expenses Rate %" NO-LABEL
     SB_MXRate AT ROW 17.19 COL 66.2 COLON-ALIGNED HELP
          "Medical Expenses Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_MXPrem AT ROW 17.19 COL 79.4 COLON-ALIGNED NO-LABEL
     LI_MXDeduct AT ROW 17.19 COL 95 COLON-ALIGNED HELP
          "Medical Expenses Deductible" NO-LABEL DEBLANK  AUTO-RETURN 
     B_Done AT ROW 18.48 COL 106.6 HELP
          "Save Policy Record"
     Bn_Reset AT ROW 18.48 COL 129 HELP
          "Reset Original Data"
     B_Reports AT ROW 18.48 COL 134.6 HELP
          "Print Components"
     B_Help AT ROW 18.48 COL 140.2 HELP
          "Get Help"
     Bn_Cancel AT ROW 18.48 COL 145.6 HELP
          "Cancel Changes & Exit"
     Bn_Validate AT ROW 18.52 COL 97 HELP
          "Validate Data"
     Bn_Clauses AT ROW 18.52 COL 112.4 HELP
          "Policy Special Clauses"
     LI_TotalPrem AT ROW 18.57 COL 79.4 COLON-ALIGNED
     LC_Beneficiary AT ROW 19.81 COL 1.6 HELP
          "Enter Beneficiary clause" NO-LABEL
     LC_VoyageDesc AT ROW 19.81 COL 81.4 HELP
          "Enter Beneficiary clause" NO-LABEL
     LI_PIN AT ROW 1.14 COL 10 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 26.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 102.6 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 116 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Inception AT ROW 1.14 COL 134.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.86 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.86 COL 26.8 NO-LABEL
     POLCOM.Proposal AT ROW 1.86 COL 109.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Expiry AT ROW 1.86 COL 134.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry date"
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.57 COL 10 COLON-ALIGNED HELP
          "Driver PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.57 COL 26.8 NO-LABEL
     POLCOM.EndInception AT ROW 2.57 COL 134.8 COLON-ALIGNED
          LABEL "Amendment"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Amendment Inception date"
          BGCOLOR 7 FGCOLOR 14 
     LI_RiskNo AT ROW 3.29 COL 56 COLON-ALIGNED
     POLCOM.Nbr_Risks AT ROW 3.29 COL 70.4 COLON-ALIGNED
          LABEL "of" FORMAT " >>>,>>9"
           VIEW-AS TEXT 
          SIZE 10 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_CurDesc AT ROW 9.29 COL 5.6 COLON-ALIGNED
     LI_NbrErr AT ROW 9.29 COL 104 COLON-ALIGNED
     RECT-69 AT ROW 1.14 COL 82.8
     " Insured Status" VIEW-AS TEXT
          SIZE 15.2 BY .67 AT ROW 3.1 COL 108.6
          FONT 4
     RECT-68 AT ROW 3.48 COL 107
     RECT-67 AT ROW 3.48 COL 125.8
     " Occupation" VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 4.43 COL 3
          FONT 4
     RECT-71 AT ROW 4.76 COL 1.6
     " Location" VIEW-AS TEXT
          SIZE 9.8 BY .62 AT ROW 6.29 COL 3
          FONT 4
     RECT-75 AT ROW 6.62 COL 1.6
     RECT-72 AT ROW 8.91 COL 1.6
     "Sum Insured" VIEW-AS TEXT
          SIZE 15.4 BY .71 AT ROW 9.14 COL 36.8
          FGCOLOR 0 
     "Rate /mil" VIEW-AS TEXT
          SIZE 11.2 BY .71 AT ROW 9.14 COL 56.8
          FGCOLOR 0 
     "Substrd%" VIEW-AS TEXT
          SIZE 11.2 BY .71 AT ROW 9.14 COL 68.2
     "Premium" VIEW-AS TEXT
          SIZE 10.6 BY .71 AT ROW 9.14 COL 81.4
          FGCOLOR 0 
     " Exposure" VIEW-AS TEXT
          SIZE 10.2 BY .62 AT ROW 11.38 COL 97.4
          FONT 4
     RECT-70 AT ROW 11.71 COL 96.8
     RECT-73 AT ROW 14.33 COL 3.2
     "Rate %" VIEW-AS TEXT
          SIZE 9.2 BY .71 AT ROW 15 COL 56.8
          FGCOLOR 0 
     "Substrd%" VIEW-AS TEXT
          SIZE 11.2 BY .71 AT ROW 15 COL 68.2
     "Premium" VIEW-AS TEXT
          SIZE 12 BY .71 AT ROW 15 COL 81.4
          FGCOLOR 0 
     "Deductible" VIEW-AS TEXT
          SIZE 12.4 BY .71 AT ROW 15 COL 97
          FGCOLOR 0 
     "Income" VIEW-AS TEXT
          SIZE 10 BY .81 AT ROW 15.76 COL 6.8
          FGCOLOR 1 FONT 23
     RECT-74 AT ROW 16.86 COL 3.2
     "Beneficiary:" VIEW-AS TEXT
          SIZE 13 BY .71 AT ROW 18.91 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 151 BY 21.76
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
         TITLE              = "Policy Subject Matter Assured"
         COLUMN             = 4.6
         ROW                = 2.71
         HEIGHT             = 21.76
         WIDTH              = 151
         MAX-HEIGHT         = 21.76
         MAX-WIDTH          = 151
         VIRTUAL-HEIGHT     = 21.76
         VIRTUAL-WIDTH      = 151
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   NOT-VISIBLE                                                          */
/* SETTINGS FOR BUTTON Bn_Clauses IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Clauses:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reset IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Reset:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Validate IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Validate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Done IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       B_Done:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SMAPA-MAIN".

/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR EDITOR LC_Beneficiary IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       LC_Beneficiary:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Location IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR RADIO-SET LC_LocExposure IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Loc_Code IN FRAME MAIN-FRAME
   ALIGN-L 2                                                            */
/* SETTINGS FOR EDITOR LC_Message IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Message:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_OccupClass IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Profession IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR EDITOR LC_VoyageDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_VoyageDesc:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       LC_VoyageDesc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LC_WarExposure IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_DthRate IN FRAME MAIN-FRAME
   NO-ENABLE 1 6                                                        */
/* SETTINGS FOR FILL-IN LD_InsDOB IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_MXRate IN FRAME MAIN-FRAME
   NO-ENABLE 1 6                                                        */
/* SETTINGS FOR FILL-IN LD_PTDRate IN FRAME MAIN-FRAME
   NO-ENABLE 1 6                                                        */
/* SETTINGS FOR FILL-IN LD_SumInsured IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_WarDthRate IN FRAME MAIN-FRAME
   NO-ENABLE 1 6                                                        */
/* SETTINGS FOR FILL-IN LD_WarPctSI IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_WarPTDRate IN FRAME MAIN-FRAME
   NO-ENABLE 1 6                                                        */
/* SETTINGS FOR FILL-IN LD_WarSumInsured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WIRate IN FRAME MAIN-FRAME
   NO-ENABLE 1 6                                                        */
/* SETTINGS FOR FILL-IN LI_AccPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Age IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_AnnIncome IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_MXDeduct IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_MXLimit IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_MXPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_NbrErr IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Prof_Code IN FRAME MAIN-FRAME
   ALIGN-L 2                                                            */
/* SETTINGS FOR FILL-IN LI_RiskNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_TotalPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_WarPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_WIDeduct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_WIncome IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_WIPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Accident IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_MedExp IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_OverrideRates IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PTDCover IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_WarCover IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_WeeklyIncome IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Risks IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-68 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-69 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-71 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-72 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-75 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SB_DthRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SB_MXRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SB_PTDRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SB_WarDthRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SB_WarPTDRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SB_WIRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel MAIN-WIN
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Clauses
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Clauses MAIN-WIN
ON CHOOSE OF Bn_Clauses IN FRAME MAIN-FRAME /* Special Clauses */
DO:
   RUN SpecialClauses.
   IF LC_Action <> "View" THEN
      ASSIGN B_Done:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reset MAIN-WIN
ON CHOOSE OF Bn_Reset IN FRAME MAIN-FRAME /* Reset */
DO:
   RUN InitialiseWindow.
   RUN DisplayFields.
   DISPLAY {&LIST-2}
           SB_DthRate SB_WarPTDRate 
           SB_PTDRate SB_WarDthRate 
           SB_MXRate  SB_WIRate
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Validate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Validate MAIN-WIN
ON CHOOSE OF Bn_Validate IN FRAME MAIN-FRAME /* Validate */
DO:
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "ENTRY" TO LH_Widget.
      RETURN NO-APPLY.
   END.
   IF RETURN-VALUE = "" THEN 
      ASSIGN LI_NbrErr = 0.
   ELSE
      ASSIGN LI_NbrErr = LI_Error.
   DISPLAY LI_NbrErr
      WITH FRAME MAIN-FRAME.
   ASSIGN B_Done:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Save */
DO:
   IF P_Action <> "View" THEN DO:
      RUN SaveRecord.
      IF RETURN-VALUE = "ERROR" THEN DO:
         MESSAGE "Couldn't Save Record!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
  &ENDIF
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   VIEW FRAME DEBUG-FRAME.
   OPEN QUERY DEBUG-BRW FOR EACH TEMPSTR.
   DO WITH FRAME DEBUG-FRAME:
      ASSIGN RATES-BRW:VISIBLE = no
             DEBUG-BRW:NUM-LOCKED-COLUMNS = 1
             Btn_Strategy:SENSITIVE = no.
      DISPLAY DEBUG-BRW
              Btn_Done.
      ENABLE  DEBUG-BRW
              Btn_Rates
              Btn_Done.
      APPLY "ENTRY" TO DEBUG-BRW.
   END.
  &ELSE
   RUN help\AppHelp.p ({&SELF-NAME}:PRIVATE-DATA).
  &ENDIF
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Print */
DO:
   IF GL_Develop THEN RUN PrintRoutine.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAPA.InsStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAPA.InsStatus MAIN-WIN
ON VALUE-CHANGED OF SMAPA.InsStatus IN FRAME MAIN-FRAME /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Beneficiary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Beneficiary MAIN-WIN
ON ENTRY OF LC_Beneficiary IN FRAME MAIN-FRAME
DO:
   IF P_Action <> "View" THEN
      ASSIGN B_Done:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Beneficiary MAIN-WIN
ON LEAVE OF LC_Beneficiary IN FRAME MAIN-FRAME
DO:
   IF P_Action = "View" THEN DO:
      ASSIGN LL_WORK = {&SELF-NAME}:SET-SELECTION(1,1).
      RETURN.
   END.
   IF LENGTH({&SELF-NAME}:SCREEN-VALUE) > {&MAX-CHAR-SIZE} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-CHAR-SIZE},">>,>>9")) +
                  " Characters."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME}:NUM-LINES > {&MAX-NBR-LINES} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-NBR-LINES},">>,>>9")) +
                  " Lines."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LL_WORK = {&SELF-NAME}:SET-SELECTION(1,1).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Loc_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Loc_Code MAIN-WIN
ON ENTRY OF LC_Loc_Code IN FRAME MAIN-FRAME /* Location */
DO:
   IF LC_OccupClass = "" THEN DO:
      APPLY "ENTRY" TO LC_OccupClass.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Loc_Code MAIN-WIN
ON HELP OF LC_Loc_Code IN FRAME MAIN-FRAME /* Location */
DO:
  &SCOPED-DEFINE DESC-FIELD         LC_Location
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl/fldhelp.i "help\Location.w(True, ' ', INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Loc_Code MAIN-WIN
ON LEAVE OF LC_Loc_Code IN FRAME MAIN-FRAME /* Location */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} <> "" THEN DO:
     FIND LOCATION WHERE LOCATION.Loc_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
     IF AVAILABLE LOCATION THEN DO:
        ASSIGN LC_Location:SCREEN-VALUE = LOCATION.Latin_Name
               LC_LocExposure = LOCATION.WarRisk
               LC_LocExposure:SCREEN-VALUE = LC_LocExposure.
     END.
     ELSE DO:
        APPLY "HELP" TO {&SELF-NAME}.
        RETURN NO-APPLY.
     END.
  END.
  ELSE DO:
        ASSIGN LC_Location:SCREEN-VALUE = "** Unkown **"
               LC_LocExposure = "0"
               LC_LocExposure:SCREEN-VALUE = "0".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_OccupClass
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_OccupClass MAIN-WIN
ON LEAVE OF LC_OccupClass IN FRAME MAIN-FRAME /* Class */
DO:
   ASSIGN LH_Widget = LAST-EVENT:WIDGET-ENTER.
   IF LH_Widget:Name = "LI_Prof_Code" OR
      LH_Widget:Name = "Bn_Cancel"  THEN RETURN.

   ASSIGN {&SELF-NAME}.
   IF INDEX("12345",LC_OccupClass) = 0 THEN DO:
      RUN InvalidMsg ("Invalid Occupation Class!").
      RETURN NO-APPLY.
   END.
   RUN LoadClassParameters.
   RUN SetWidgets.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_VoyageDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_VoyageDesc MAIN-WIN
ON ENTRY OF LC_VoyageDesc IN FRAME MAIN-FRAME
DO:
   IF P_Action <> "View" THEN
      ASSIGN B_Done:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_VoyageDesc MAIN-WIN
ON LEAVE OF LC_VoyageDesc IN FRAME MAIN-FRAME
DO:
   IF P_Action = "View" THEN DO:
      ASSIGN LL_WORK = {&SELF-NAME}:SET-SELECTION(1,1).
      RETURN.
   END.
   IF LENGTH({&SELF-NAME}:SCREEN-VALUE) > {&MAX-CHAR-SIZE} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-CHAR-SIZE},">>,>>9")) +
                  " Characters."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME}:NUM-LINES > {&MAX-NBR-LINES} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-NBR-LINES},">>,>>9")) +
                  " Lines."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LL_WORK = {&SELF-NAME}:SET-SELECTION(1,1).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_WarExposure
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_WarExposure MAIN-WIN
ON VALUE-CHANGED OF LC_WarExposure IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LL_Error = no.
   RUN GetItemValue ("WRX", LC_WarExposure, OUTPUT LD_WRX, INPUT-OUTPUT LL_Error).
   IF LL_Error THEN DO:
      APPLY "ENTRY" TO LI_Prof_Code.
      RETURN.
   END.
   IF NOT LL_OverrideRates THEN DO:
      IF LD_WRX < 999.99 THEN 
         ASSIGN LD_WarDthRate = LD_WARDR * (1 + (LD_WRX / 100))
                LD_WarPTDRate = LD_WARPR * (1 + (LD_WRX / 100)) *
                                (IF LL_PTDCover THEN 1 ELSE 0).
      ELSE DO:
         MESSAGE "War Risk is Excluded for Such Exposure"
            VIEW-AS ALERT-BOX WARNING.
         ASSIGN LD_WarDthRate = 0
                LD_WarPTDRate = 0.
      END.
   END.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_DthRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DthRate MAIN-WIN
ON LEAVE OF LD_DthRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_InsDOB
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_InsDOB MAIN-WIN
ON LEAVE OF LD_InsDOB IN FRAME MAIN-FRAME /* DOB */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF {&SELF-NAME} = ? OR
      ERROR-STATUS:ERROR OR
      {&SELF-NAME} > TODAY THEN DO:
      RUN InvalidMsg ("Invalid Date of Birth!").
      {&SELF-NAME} = ?.
      RETURN.
   END.
   RUN lib\Get-Age.p ({&SELF-NAME}, POLCOM.Inception, PRODUCT.AgeMode,
                      OUTPUT LI_Age).
   ASSIGN LI_Age:SCREEN-VALUE = STRING(LI_Age,"99")
          SMAPA.InsDOB = LD_InsDOB.

   IF LI_Age > PRODUCT.MaxEntryAge THEN DO:
      RUN InvalidMsg ("Age > Max.Entry Age (" + STRING(PRODUCT.MaxEntryAge,"99")+ ")").
      RETURN.
   END.

   IF LI_Age < PRODUCT.MinEntryAge THEN DO:
      RUN InvalidMsg ("Age < Min.Entry Age (" + STRING(PRODUCT.MinEntryAge,"99")+ ")").
      RETURN.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_MXRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_MXRate MAIN-WIN
ON LEAVE OF LD_MXRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_PTDRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_PTDRate MAIN-WIN
ON LEAVE OF LD_PTDRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_SumInsured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SumInsured MAIN-WIN
ON ENTRY OF LD_SumInsured IN FRAME MAIN-FRAME /* (A) */
DO:
   ASSIGN LL_PTDCover:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SumInsured MAIN-WIN
ON LEAVE OF LD_SumInsured IN FRAME MAIN-FRAME /* (A) */
DO:
   ASSIGN LH_Widget = LAST-EVENT:WIDGET-ENTER.
   IF LH_Widget:Name = "LI_Prof_Code" OR
      LH_Widget:Name = "LC_OccupClass" OR
      LH_Widget:Name = "LC_Loc_Code"   OR
      LH_Widget:Name = "Bn_Cancel"     THEN RETURN.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <=0 THEN DO:
      RUN InvalidMsg ("Invalid Death Sum Insured!").
      RETURN NO-APPLY.
   END.
   
   IF {&SELF-NAME} < {&MIN-DEATH-SI} THEN DO:
      LC_Work = "Minimum Death Capital: " + TRIM(STRING({&MIN-DEATH-SI}, ">>>,>>>,>>>,>>9")).
      IF NOT LL_2UWMember THEN DO:
         RUN InvalidMsg (LC_Work).
      END.
   END.
   RUN SetWidgets.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_WarDthRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_WarDthRate MAIN-WIN
ON LEAVE OF LD_WarDthRate IN FRAME MAIN-FRAME /* Death */
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_WarPctSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_WarPctSI MAIN-WIN
ON LEAVE OF LD_WarPctSI IN FRAME MAIN-FRAME /* as % (A) */
DO:
   DEF VAR LD_WarSI AS DEC NO-UNDO.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <=0 THEN DO:
      RUN InvalidMsg ("Invalid War Sum Insured % of (A)!").
      RETURN NO-APPLY.
   END.
   ASSIGN LD_WarSumInsured = ROUND(LD_SumInsured * LD_WarPctSI / 100, 0).
   DISPLAY LD_WarSUmInsured
      WITH FRAME MAIN-FRAME.
   IF LD_WarSumInsured < {&WAR-MIN-SI} THEN DO:
      LC_Work = "War Minimum Sum.Ins. " + 
                       TRIM(STRING({&WAR-MIN-SI},">>>,>>>,>>>,>>9")).
      IF NOT LL_3UWMember THEN DO:
         RUN InvalidMsg (LC_Work).
      END.
   END.
   IF LD_WarSumInsured > {&WAR-MAX-SI} THEN DO:
      LC_Work = "War Maximum Sum.Ins. " + 
                         TRIM(STRING({&WAR-MAX-SI},">>>,>>>,>>>,>>9")).
      IF NOT LL_3UWMember THEN DO:
         RUN InvalidMsg (LC_Work).
      END.
   END.
   RUN SetWidgets.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_WarPTDRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_WarPTDRate MAIN-WIN
ON LEAVE OF LD_WarPTDRate IN FRAME MAIN-FRAME /* PTD */
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_WarSumInsured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_WarSumInsured MAIN-WIN
ON LEAVE OF LD_WarSumInsured IN FRAME MAIN-FRAME /* Passive war SI */
DO:
   ASSIGN LH_Widget = LAST-EVENT:WIDGET-ENTER.
   IF LH_Widget:Name = "LI_Prof_Code" OR
      LH_Widget:Name = "LC_OccupClass" OR
      LH_Widget:Name = "LC_Loc_Code"   OR
      LH_Widget:Name = "Bn_Cancel"     THEN RETURN.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <=0 THEN DO:
      RUN InvalidMsg ("Invalid Death Sum Insured!").
      RETURN NO-APPLY.
   END.
   
   IF {&SELF-NAME} < {&MIN-DEATH-SI} THEN DO:
      LC_Work = "Minimum Death Capital: " + TRIM(STRING({&MIN-DEATH-SI}, ">>>,>>>,>>>,>>9")).
      IF NOT LL_2UWMember THEN DO:
         RUN InvalidMsg (LC_Work).
      END.
   END.
   RUN SetWidgets.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_WIRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_WIRate MAIN-WIN
ON LEAVE OF LD_WIRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_AnnIncome
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AnnIncome MAIN-WIN
ON LEAVE OF LI_AnnIncome IN FRAME MAIN-FRAME /* Income/year */
DO:
   ASSIGN LH_Widget = LAST-EVENT:WIDGET-ENTER.
   IF LH_Widget:Name = "LL_WeeklyIncome" OR
      LH_Widget:Name = "Bn_Reset" OR
      LH_Widget:Name = "Bn_Cancel" THEN RETURN.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <=0 THEN DO:
      RUN InvalidMsg ("Invalid Annual Income Declaration!").
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_MXLimit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MXLimit MAIN-WIN
ON LEAVE OF LI_MXLimit IN FRAME MAIN-FRAME
DO:
   ASSIGN LH_Widget = LAST-EVENT:WIDGET-ENTER.
   IF LH_Widget:Name = "LL_MedExp" OR
      LH_Widget:Name = "Bn_Reset" OR
      LH_Widget:Name = "Bn_Cancel" THEN RETURN.

   ASSIGN {&SELF-NAME}
          LI_Work = MINIMUM(LD_MXS,   (LD_SumInsured * LD_MXM / 100)).
   IF {&SELF-NAME} <= 0 THEN DO:
      RUN InvalidMsg ("Invalid Medical Expenses Limit!").
      RETURN NO-APPLY.
   END.
   IF NOT LL_2UWMember AND 
      {&SELF-NAME} > LI_Work THEN DO:
      RUN InvalidMsg ("Maximum Medical Expenses Allowed: " + 
                       TRIM(STRING(LI_Work, ">>>,>>>,>>>,>>9"))).
   END.
   IF NOT LL_2UWMember AND 
      {&SELF-NAME} < {&MIN-MED-EXP} THEN DO:
      RUN InvalidMsg ("Minimum Medical Expenses Limit: " + 
                      TRIM(STRING({&MIN-MED-EXP}, ">>>,>>>,>>>,>>9"))).
   END.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Prof_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Prof_Code MAIN-WIN
ON HELP OF LI_Prof_Code IN FRAME MAIN-FRAME /* Profession */
DO:
  &SCOPED-DEFINE DESC-FIELD         LC_Profession
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl/fldhelp.i "help\Profess.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Prof_Code MAIN-WIN
ON LEAVE OF LI_Prof_Code IN FRAME MAIN-FRAME /* Profession */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} > 0 THEN DO:
     FIND PROFESSION WHERE PROFESSION.Prof_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
     IF AVAILABLE PROFESSION THEN DO:
        ASSIGN LC_Profession:SCREEN-VALUE = PROFESSION.Prof_Desc.
        IF INDEX("1234", PROFESSION.AccKtg) > 0 THEN DO:
           ASSIGN LC_OccupClass:SENSITIVE = no
                  LC_OccupClass = PROFESSION.AccKtg
                  LC_OccupClass:SCREEN-VALUE = LC_OccupClass.
           RUN LoadClassParameters.
           RUN SetWidgets.
           RUN ComputePremium.
        END.
        ELSE DO:
           ASSIGN LC_OccupClass:SENSITIVE = yes.
           APPLY "ENTRY" TO LC_OccupClass.
        END.
     END.
     ELSE DO:
        APPLY "HELP" TO {&SELF-NAME}.
        RETURN NO-APPLY.
     END.
  END.
  ELSE DO:
     ASSIGN LC_Profession:SCREEN-VALUE = "** Unknown **"
            LC_OccupClass:SENSITIVE = yes.
     APPLY "ENTRY" TO LC_OccupClass.     
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_WIDeduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_WIDeduct MAIN-WIN
ON LEAVE OF LI_WIDeduct IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF LL_OverrideRates THEN RETURN.
   IF LI_WIDeduct < LI_WID THEN DO:
      MESSAGE "Minimum Deductible #Weeks is:" STRING(LI_WID,"9") "Week(s)" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      LI_WIDeduct = LI_WID.
      DISPLAY LI_WIDeduct WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   LL_Error = no.
   RUN GetItemValue ("WDL", STRING(LI_WIDeduct,"9"), 
                     OUTPUT LD_WDL, 
                     INPUT-OUTPUT LL_Error).
   IF LL_Error THEN DO:
      LI_WIDeduct = LI_WID.
      DISPLAY LI_WIDeduct WITH FRAME MAIN-FRAME.
      RUN GetItemValue ("WDL", STRING(LI_WIDeduct,"9"), 
                        OUTPUT LD_WDL, 
                        INPUT-OUTPUT LL_Error).
      RETURN NO-APPLY.
   END.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_WIncome
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_WIncome MAIN-WIN
ON LEAVE OF LI_WIncome IN FRAME MAIN-FRAME /* Weekly Income */
DO:
   ASSIGN LH_Widget = LAST-EVENT:WIDGET-ENTER.
   IF LH_Widget:Name = "LL_WeeklyIncome" OR
      LH_Widget:Name = "LI_AnnIncome" OR 
      LH_Widget:Name = "Bn_Reset" OR 
      LH_Widget:Name = "Bn_Cancel"    THEN RETURN.
      
   ASSIGN {&SELF-NAME}
          LI_Work = MINIMUM(LD_WIM,   (LD_SumInsured * LD_WLS / 100))
          LI_Work = MINIMUM(LI_Work, ((LI_AnnIncome  / 52) * LD_WLI / 100)).
   IF {&SELF-NAME} <= 0 THEN DO:
      RUN InvalidMsg ("Invalid Weekly Income Amount!").
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} > LI_Work THEN DO:
      LC_Work = "Maximum Weekly Income Allowed: " + 
                      TRIM(STRING(LI_Work, ">>>,>>>,>>>,>>9")).
      IF NOT LL_2UWMember THEN DO:
         RUN InvalidMsg (LC_Work).
      END.
   END.
   IF NOT LL_2UWMember AND 
      {&SELF-NAME} < {&MIN-WINCOME} THEN DO:
      RUN InvalidMsg ("Minimum Weekly Income: " + 
                      TRIM(STRING({&MIN-WINCOME}, ">>>,>>>,>>>,>>9"))).
   END.
   RUN SetDeductibleWeeks.
   /* IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY. */
   
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Accident
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Accident MAIN-WIN
ON VALUE-CHANGED OF LL_Accident IN FRAME MAIN-FRAME /* Accidental Death */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = "yes".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FleetPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FleetPolicy MAIN-WIN
ON VALUE-CHANGED OF LL_FleetPolicy IN FRAME MAIN-FRAME /* Fleet Member (MAR/99999999) */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_MedExp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_MedExp MAIN-WIN
ON VALUE-CHANGED OF LL_MedExp IN FRAME MAIN-FRAME /* Medical Expenses */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN LI_MXLimit:SENSITIVE  = yes
             LD_MXRate:SENSITIVE   = LL_OverrideRates
             SB_MXRate:SENSITIVE   = LL_OverrideRates
             LI_MXDeduct:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN LI_MXLimit:SENSITIVE  = no
             LD_MXRate:SENSITIVE   = no
             SB_MXRate:SENSITIVE   = no
             LI_MXDeduct:SENSITIVE = no
             LI_MXLimit  = 0
             LI_MXDeduct = 0.
   END.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_OverrideRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_OverrideRates MAIN-WIN
ON VALUE-CHANGED OF LL_OverrideRates IN FRAME MAIN-FRAME /* Substandard */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      ASSIGN SB_DthRate    = 0
             SB_PTDRate    = 0
             SB_WarDthRate = 0
             SB_WarPTDRate = 0
             SB_MXRate     = 0
             SB_WIRate     = 0.
      DISABLE {&LIST-6}
         WITH FRAME MAIN-FRAME.
      ASSIGN LD_DthRate    = LD_ADR
             LD_PTDRate    = (IF LL_PTDCover     THEN LD_PTD   ELSE 0)
             LD_WarDthRate = (IF LL_WarCover     THEN LD_WARDR ELSE 0)
             LD_WarDthRate = LD_WarDthRate * (1 + (LD_WRX / 100))
             LD_WarPTDRate = (IF LL_WarCover     THEN LD_WARPR ELSE 0)
             LD_WarPTDRate = LD_WarPTDRate * (1 + (LD_WRX / 100))
             LD_WIRate     = (IF LL_WeeklyIncome THEN LD_WIR   ELSE 0)
             LD_MXRate     = (IF LL_MedExp       THEN LD_MXR   ELSE 0).
      IF LD_WIR = 999.99 THEN
         ASSIGN LL_WeekLyIncome = no
                LD_WIRate       = 0
                LI_AnnIncome    = 0
                LI_WIncome      = 0.
      IF LD_MXR = 999.99 THEN
         ASSIGN LL_MedExp  = no 
                LD_MXRate  = 0
                LI_MXLimit = 0.

      DISPLAY {&LIST-6}
              SB_DthRate    SB_PTDRate 
              SB_WarDthRate SB_WarPTDRate 
              SB_MXRate     SB_WIRate
         WITH FRAME MAIN-FRAME.
   END.
   RUN SetWidgets.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PTDCover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PTDCover MAIN-WIN
ON VALUE-CHANGED OF LL_PTDCover IN FRAME MAIN-FRAME /* PTD */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      ASSIGN LD_PTDRate = 0.
      IF LL_WarCover THEN
         ASSIGN LD_WarPTDRate = 0
                LD_WarPTDRate:SCREEN-VALUE = "0.000".
   END.
   ELSE DO:
      ASSIGN LD_PTDRate:SENSITIVE = LL_OverrideRates
             SB_PTDRate:SENSITIVE = LL_OverrideRates.
      IF LI_Age > {&MAX-PTD-AGE} THEN DO:
         LC_Work = "PTD Cover stops at Age " + STRING({&MAX-PTD-AGE}, "99").
         IF NOT LL_3UWMember THEN DO:
            RUN InvalidMsg (LC_Work).
         END.
      END.
      ASSIGN LD_PTDRate = LD_PTD.
      IF LL_WarCover THEN
         ASSIGN LD_WarPTDRate = LD_WARPR * (1 + (LD_WRX / 100))
                LD_WarPTDRate:SCREEN-VALUE = STRING(LD_WarPTDRate, ">>9.999").
   END.
   RUN SetWidgets.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_WarCover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_WarCover MAIN-WIN
ON VALUE-CHANGED OF LL_WarCover IN FRAME MAIN-FRAME /* Passive War */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN LD_WarPctSI:SENSITIVE    = yes
             LD_WarDthRate:SENSITIVE  = LL_OverrideRates
             SB_WarDthRate:SENSITIVE  = LL_OverrideRates
             LD_WarPTDRate:SENSITIVE  = LL_OverrideRates
             SB_WarPTDRate:SENSITIVE  = LL_OverrideRates
             LC_WarExposure:SENSITIVE = yes
             LD_WarSumInsured = ROUND(LD_SumInsured * LD_WarPctSI / 100, 0)
             LD_WarDthRate = LD_WARDR
             LD_WarDthRate = LD_WarDthRate * (1 + (LD_WRX / 100))
             LD_WarPTDRate = (IF LL_PTDCover THEN LD_WARPR ELSE 0)
             LD_WarPTDRate = LD_WarPTDRate * (1 + (LD_WRX / 100)).
      DISPLAY LD_WarSumInsured LD_WarDthRate LD_WarPTDRate
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN LD_WarPctSI:SENSITIVE    = no
             LD_WarDthRate:SENSITIVE  = no
             SB_WarDthRate:SENSITIVE  = no
             LD_WarPTDRate:SENSITIVE  = no
             SB_WarPTDRate:SENSITIVE  = no
             LC_WarExposure:SENSITIVE = no
             LD_WarPctSI              = 0
             LD_WarSumInsured         = 0
             SB_WarDthRate            = 0
             SB_WarPTDRate            = 0
             LC_WarExposure           = "0"
             LD_WarDthRate = 0
             LD_WarPTDRate = 0.
      DISPLAY LD_WarPctSI   LD_WarSumInsured 
              SB_WarDthRate SB_WarPTDRate
              LC_WarExposure
         WITH FRAME MAIN-FRAME.
   END.
   RUN SetWidgets.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_WeeklyIncome
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_WeeklyIncome MAIN-WIN
ON VALUE-CHANGED OF LL_WeeklyIncome IN FRAME MAIN-FRAME /* Weekly */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN LI_AnnIncome:SENSITIVE = yes
             LI_WIncome:SENSITIVE   = yes
             LD_WIRate:SENSITIVE    = LL_OverrideRates
             SB_WIRate:SENSITIVE    = LL_OverrideRates
             LI_WIDeduct:SENSITIVE  = yes. /*LL_OverrideRates. */
   END.
   ELSE DO:
      ASSIGN LI_AnnIncome:SENSITIVE = no
             LI_WIncome:SENSITIVE   = no
             LD_WIRate:SENSITIVE    = no
             SB_WIRate:SENSITIVE    = no
             LI_WIDeduct:SENSITIVE  = no
             LI_AnnIncome = 0
             LI_WIncome   = 0
             LD_WIRate    = 0
             LI_WIDeduct  = 0.
   END.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem MAIN-WIN
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME MAIN-FRAME /* Old System */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME MAIN-FRAME /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SB_DthRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_DthRate MAIN-WIN
ON LEAVE OF SB_DthRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SB_MXRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_MXRate MAIN-WIN
ON LEAVE OF SB_MXRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SB_PTDRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_PTDRate MAIN-WIN
ON LEAVE OF SB_PTDRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SB_WarDthRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_WarDthRate MAIN-WIN
ON LEAVE OF SB_WarDthRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SB_WarPTDRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_WarPTDRate MAIN-WIN
ON LEAVE OF SB_WarPTDRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SB_WIRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_WIRate MAIN-WIN
ON LEAVE OF SB_WIRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAPA.TravelPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAPA.TravelPolicy MAIN-WIN
ON VALUE-CHANGED OF SMAPA.TravelPolicy IN FRAME MAIN-FRAME /* Travel Policy */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{insur\prod\SMAMain.i}            /* Housekeeping Code for SMA Programs */

/*  Initialize Window *************/
    RUN InitialiseWindow.

/*** Product Special Code Starts Here *****/

ASSIGN LC_CurDesc     = XLC_PolCurDesc
       LI_Insured     = POLCOM.InsPIN
       LC_Beneficiary = XLC_Beneficiary.
IF LI_Insured <> LI_PIN THEN DO:
   FIND PERSONS WHERE PERSONS.PIN = LI_Insured NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Insured PIN " + TRIM(STRING(LI_Insured, ">>>>>>>9")) + " Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
ASSIGN LI_ColAdr      = PERSONS.Col_Adr
       LC_InsuredName = {incl\FullName.i}.
IF LL_Offer THEN DO:
   LC_InsuredName = POLCOM.PolicyName.
END.
ELSE DO:
   IF PERSONS.DOB_Year = 0 OR 
      PERSONS.DOB_Year = ? THEN DO:
      MESSAGE "Insured's Personal Record has no Birthdate!"
         VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
   END.
END.
ON ENTRY OF LC_LocExposure, LC_Loc_Code,     LC_OccupClass, LC_WarExposure,
            LD_DthRate,     LD_MXRate,       LD_PTDRate,    LD_SumInsured, 
            LD_WarDthRate,  LD_WarPTDRate,   LD_WIRate,     LI_AnnIncome, 
            LI_WIncome,     LI_MXLimit,      LL_MedExp,     LL_OverrideRates, 
            LL_PTDCover,    LL_WeeklyIncome, LI_Prof_Code,  LI_WIDeduct, 
            LD_InsDOB,      SB_DthRate,      SB_MXRate,     SB_PTDRate,
            SB_WarDthRate,  SB_WarPTDRate,   SB_WIRate,     LL_WarCover,
            LI_MXDeduct
         IN FRAME MAIN-FRAME DO:
   ASSIGN B_Done:SENSITIVE = no.
END.

ASSIGN LC_Work       = (IF XLL_Proposal 
                           THEN (IF XLL_Amendment 
                                    THEN "Policy Amendment" 
                                    ELSE (IF XLL_Renewal 
                                             THEN "Policy Renewal"
                                             ELSE "New Business Proposal"))
                           ELSE (IF POLCOM.Rec_Type = "1"
                                    THEN "Most Recent Policy"
                                    ELSE "Policy History"))
       MAIN-WIN:TITLE = LC_Work + " - " + PRODUCT.Prod_Desc.

{incl\TM-MainX.i}

{\dqprog\incl\WordPol.i}        /* MS-Word MailMerge Procedures and Functions */

{insur\prod\SMALib.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputePremium MAIN-WIN 
PROCEDURE ComputePremium :
/* -----------------------------------------------------------
     Purpose:  Compute Premiums
  Parameters:  <none>
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Error = no
          B_Done:SENSITIVE = no.
   IF LL_WeeklyIncome AND
      LI_WInCome > 0 AND
      LD_WIRate = 0 THEN DO:
      RUN SetDeductibleWeeks.
      IF RETURN-VALUE = "ERROR" THEN LL_Error = yes.
   END.
   /* MESSAGE "WI Loading:" LD_WDL "of" LD_WIR. */
   ASSIGN LL_Work = no
          LI_AccPrem = ROUND(LD_SumInsured  * 
                             (LD_DthRate    * (1 + (SB_DthRate / 100))) / 1000, 0) +
                       ROUND(LD_SumInsured  * 
                             (LD_PTDRate    * (1 + (SB_PTDRate / 100))) / 1000, 0)
          LD_WarPTDRate = (IF LL_PTDCover 
                              THEN LD_WarPTDRate 
                              ELSE 0)
          LI_WarPrem = ROUND(ROUND(LD_SumInsured * LD_WarPctSI / 100,0) *
                             (LD_WarDthRate * (1 + (SB_WarDthRate / 100))) / 1000, 0) +
                       ROUND(ROUND(LD_SumInsured * LD_WarPctSI / 100,0) *
                             (LD_WarPTDRate * (1 + (SB_WarPTDRate / 100))) / 1000, 0)                               
          LD_WIRate  = (IF NOT LL_OverrideRates 
                           THEN (IF LL_WeeklyIncome
                                    THEN (LD_WIR * (1 + (LD_WDL / 100))) 
                                    ELSE 0)
                           ELSE (IF LL_WeeklyIncome THEN LD_WIRate ELSE 0))
          LI_WIPrem  = ROUND(LI_WIncome * 
                             (LD_WIRate * (1 + (SB_WIRate / 100)) / 100), 0)
          LD_MXRate  = (IF NOT LL_OverrideRates 
                           THEN (IF LL_MedExp THEN LD_MXR    ELSE 0)
                           ELSE (IF LL_MedExp THEN LD_MXRate ELSE 0))
          LI_MXPrem  = ROUND(LI_MXLimit * 
                             (LD_MXRate * (1 + (SB_MXRate / 100)) / 100), 0)

          LI_TotalPrem = LI_AccPrem + LI_WarPrem + LI_WIPrem + LI_MXPrem.

   DISPLAY LD_DthRate    
              LL_PTDCover LD_PTDRate    LI_AccPrem 
           LD_WarDthRate  LD_WarPTDRate LI_WarPrem 
           LL_WeeklyIncome
              LD_WIRate     LI_AnnIncome  LI_WIncome  LI_WIDeduct   LI_WIPrem 
           LL_MedExp
              LD_MXRate     LI_MXLimit    LI_MXPrem   LI_MXDeduct
           LI_TotalPrem.

   IF LL_Error THEN RETURN "ERROR".
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRecord MAIN-WIN 
PROCEDURE CreateRecord :
/* -----------------------------------------------------------
     Purpose:  Create SMAMVI Record when Not Found.
  Parameters:  <none>
       Notes:       
-------------------------------------------------------------*/
DEF VAR LI_Month     AS INT      NO-UNDO.
DEF VAR LI_Day       AS INT      NO-UNDO.
  
  FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
  CREATE SMAPA.
  ASSIGN SMAPA.Pol_SerNo    = POLCOM.Pol_SerNo
         SMAPA.TravelPolicy = ({&TRAVEL-POLICY} = "Y")
         LI_Day             = (IF PERSONS.DOB_Day   = 0 THEN 1 ELSE PERSONS.DOB_Day)
         LI_Month           = (IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month)
         SMAPA.InsDOB       = (IF LL_Offer THEN ?
                                  ELSE DATE(LI_Month, LI_Day, PERSONS.DOB_Year))
         SMAPA.Prof_Code    = PERSONS.Prof_Code
         SMAPA.InsStatus    = "N"
         SMAPA.VoyageDesc   = "".

  IF LC_WAR = "N" THEN DO:            /* No War Cover? */
     ASSIGN SMAPA.WarCover     = no
            SMAPA.WarDthRate   = 0
            SMAPA.WarExposure  = "0"
            SMAPA.WarPrem      = 0
            SMAPA.WarPTDRate   = 0 
            SMAPA.Loc_Code     = "".
  END.
  ELSE DO:
     ASSIGN SMAPA.WarCover     = (LC_WAR = "Y")
            SMAPA.WarDthRate   = LD_WARDR
            SMAPA.WarPTDRate   = LD_WARPR
            SMAPA.WarPrem      = 0
            SMAPA.Loc_Code     = ""
            SMAPA.WarExposure  = "0".
     IF LI_ColAdr = 0 THEN LI_ColAdr = 1.
     FIND FIRST ADDRESS WHERE ADDRESS.PIN = POLCOM.InsPIN 
                          AND ADDRESS.Adr_Seq = LI_ColAdr NO-LOCK NO-ERROR.
     IF AVAILABLE ADDRESS THEN DO:
        FIND LOCATION WHERE LOCATION.Loc_Code = ADDRESS.Loc_Code NO-LOCK NO-ERROR.
        IF AVAILABLE LOCATION THEN
           ASSIGN SMAPA.Loc_Code     = ADDRESS.Loc_Code
                  SMAPA.WarExposure  = LOCATION.WarRisk.
     END.
  END.

  /* Get Insured's Accident Accumulation exclusing current Policy
     RUN insur\tech\PRAccum.p (POLOCM.InsPIN, POLCOM.Product, POLCOM.Policy_No,
                               CoverCode,
                               OUTPUT LD_AccumSumIns).
  */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayFields MAIN-WIN 
PROCEDURE DisplayFields :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DEF VAR LI_Month     AS INT      NO-UNDO.
DEF VAR LI_Day       AS INT      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF lFleetMbr THEN DO:
      ASSIGN LL_FleetPolicy:LABEL = "Fleet Member (" + cFleetMain + ")".
      DISPLAY LL_FleetPolicy.
      ENABLE LL_FleetPolicy.
   END.
   ELSE DO:
      IF lMainFleet THEN DO:
         ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy".
         DISPLAY LL_FleetPolicy.
         ENABLE LL_FleetPolicy.
      END.
   END.

    IF P_Action <> "View" AND
       SMAPA.InsDOB = ? THEN DO:
       ASSIGN LI_Day          = (IF PERSONS.DOB_Day   = 0 THEN 1 ELSE PERSONS.DOB_Day)
              LI_Month        = (IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month)
              SMAPA.InsDOB    = (IF LL_Offer THEN ? ELSE DATE(LI_Month, LI_Day, PERSONS.DOB_Year))
              SMAPA.Prof_Code = (IF SMAPA.Prof_Code = 0 
                                    THEN PERSONS.Prof_Code
                                    ELSE SMAPA.Prof_Code).
    END.

    ASSIGN LC_Beneficiary     = XLC_Beneficiary
           LC_Message         = XLC_Message
           LD_WarPctSI        = SMAPA.WarPctSI
           LI_NbrErr          = SMAPA.NbrErr
           LL_OverrideRates   = SMAPA.Substandard
           LI_AccPrem         = SMAPA.AccPrem 
           LI_AnnIncome       = SMAPA.AnnIncome 
           LD_InsDOB          = SMAPA.InsDOB
           LD_DthRate         = SMAPA.DthRate 
           LC_Loc_Code        = SMAPA.Loc_Code 
           LL_MedExp          = SMAPA.MedExp 
           LI_MXLimit         = SMAPA.MXLimit 
           LI_MXPrem          = SMAPA.MXPrem 
           LD_MXRate          = SMAPA.MXRate 
           LC_OccupClass      = SMAPA.OccupClass 
           LI_Prof_Code       = SMAPA.Prof_Code 
           LL_PTDCover        = SMAPA.PTDCover 
           LD_PTDRate         = SMAPA.PTDRate 
           LD_SumInsured      = SMAPA.SumInsured 
           LI_TotalPrem       = SMAPA.TotalPrem 
           LL_WarCover        = SMAPA.WarCover 
           LD_WarDthRate      = SMAPA.WarDthRate 
           LC_WarExposure     = SMAPA.WarExposure 
           LI_WarPrem         = SMAPA.WarPrem 
           LD_WarPTDRate      = SMAPA.WarPTDRate 
           LL_WeeklyIncome    = SMAPA.WeeklyIncome 
           LI_WIDeduct        = SMAPA.WIDeduct 
           LI_WIncome         = SMAPA.WIncome 
           LI_WIPrem          = SMAPA.WIPrem 
           LD_WIRate          = SMAPA.WIRate
           LD_WarSumInsured   = ROUND(SMAPA.SumInsured * LD_WarPctSI / 100,0)
           SB_DthRate         = SMAPA.SBDthRate
           SB_PTDRate         = SMAPA.SBPTDRate
           SB_WarDthRate      = SMAPA.SBWarDthRate
           SB_WarPTDRate      = SMAPA.SBWarPTDRate
           SB_WIRate          = SMAPA.SBWIRate
           SB_MXRate          = SMAPA.SBMXRate
           LC_VoyageDesc      = SMAPA.VoyageDesc
           LI_MXDeduct        = SMAPA.MXDeduct.

    RUN lib\GetProf.p (LI_Prof_Code, no, OUTPUT LC_WORK).
    IF RETURN-VALUE = "ERROR" 
       THEN LC_Profession = "** Unknown **".
       ELSE LC_Profession = ENTRY(1,LC_Work).

    FIND LOCATION WHERE LOCATION.Loc_Code = LC_Loc_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE LOCATION THEN 
       ASSIGN LC_Location    = "** Unknown **"
              LC_LocExposure = "2".
    ELSE
       ASSIGN LC_Location    = LOCATION.Latin_Name
              LC_LocExposure = LOCATION.WarRisk.

    DISABLE {&LIST-1}.
    DISPLAY {&LIST-1}
            SB_DthRate    SB_PTDRate  
            SB_WarDthRate SB_WarPTDRate 
            SB_WIRate     SB_MXRate 
            {&LIST-2}.

    ASSIGN LC_Message:SENSITIVE = yes.
    
    IF P_Action = "View" OR
       (LL_OverrideRates AND NOT LL_3UWMember) THEN DO:
       ASSIGN Bn_Cancel:TOOLTIP = "Done"
              B_Done:VISIBLE    = no
              LL_OverrideRates:SENSITIVE = no
              LC_Beneficiary:SENSITIVE   = yes
              LC_Beneficiary:READ-ONLY   = yes.
       IF {&TRAVEL-POLICY} = "Y" THEN DO:
          ASSIGN LC_VoyageDesc:VISIBLE      = yes
                 LC_VoyageDesc:SENSITIVE    = no
                 LC_VoyageDesc:READ-ONLY    = yes
                 LC_VoyageDesc:SCREEN-VALUE = LC_VoyageDesc.
       END.

       IF P_Action <> "View" THEN DO:
          RUN InvalidMsg ("You may Not Edit This Risk, since" + CRLF +
                          "it is Manually Rated.").
          DISABLE {&LIST-2}.
       END.
       RETURN.
    END.
    
    DISPLAY {&LIST-3}.
    ENABLE  {&LIST-3}.
    ASSIGN B_Done:Label = "Save"
           B_Done:SENSITIVE = no
           LL_OverrideRates:SENSITIVE = LL_3UWMember.
    /* Passive War Cover? */
    CASE LC_WAR:
         WHEN "N" THEN DO:    /* No WAR Cover */
               ASSIGN LL_WarCover = no
                      LL_WarCover:SCREEN-VALUE = "no"
                      LC_WarExposure:SENSITIVE = no
                      LD_WarPctSI:SENSITIVE    = no
                      LD_WarDthRate            = 0
                      LD_WarPTDRate            = 0
                      LD_WarPctSI              = 0
                      LD_WarDthRate:SCREEN-VALUE  = "0.000"
                      LD_WarPTDRate:SCREEN-VALUE  = "0.000"
                      LC_WarExposure:SCREEN-VALUE = "0"
                      LD_WarPctSI:SCREEN-VALUE    = "0.00 %".
          END.
         WHEN "Y" THEN DO:    /* Force WAR Cover */
               ASSIGN LL_WarCover = yes
                      LL_WarCover:SCREEN-VALUE = "yes"
                      LD_WarDthRate            = LD_WARDR
                      LD_WarPTDRate            = (IF LL_PTDCover THEN LD_WARPR ELSE 0)
                      LC_WarExposure:SENSITIVE = yes
                      LD_WarPctSI:SENSITIVE    = yes.
          END.
    END CASE.

    IF LC_OccupClass <> "" THEN 
           RUN LoadClassParameters.

    ASSIGN LI_NbrErr:LABEL = (IF LL_3UWMember THEN "Warnings" ELSE "Errors").
    
    RUN SetWidgets.
    IF LL_Offer THEN DO:
       ENABLE LD_InsDOB  WITH FRAME MAIN-FRAME.
       DISPLAY LD_InsDOB WITH FRAME MAIN-FRAME.
       APPLY "ENTRY" TO LD_InsDOB.
    END.
    ELSE DO:
       APPLY "ENTRY" TO LI_Prof_Code.
    END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
  DISPLAY LD_InsDOB LI_Age LI_Prof_Code LC_Profession LC_OccupClass 
          LL_OverrideRates LC_LocExposure LC_Loc_Code LC_Location LC_Message 
          LL_Accident LD_SumInsured LD_DthRate SB_DthRate LI_AccPrem LL_PTDCover 
          LD_PTDRate SB_PTDRate LL_WarCover LD_WarPctSI LD_WarDthRate 
          SB_WarDthRate LC_WarExposure LD_WarSumInsured LD_WarPTDRate 
          SB_WarPTDRate LI_WarPrem LL_WeeklyIncome LI_AnnIncome LI_WIncome 
          LD_WIRate SB_WIRate LI_WIPrem LI_WIDeduct LL_MedExp LI_MXLimit 
          LD_MXRate SB_MXRate LI_MXPrem LI_MXDeduct LI_TotalPrem LC_Beneficiary 
          LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName LI_RiskNo 
          LC_CurDesc LI_NbrErr 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Policy_No POLCOM.Policy_Seq 
          POLCOM.Inception POLCOM.Product POLCOM.Proposal POLCOM.Expiry 
          POLCOM.EndInception POLCOM.Nbr_Risks 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SMAPA THEN 
    DISPLAY SMAPA.TravelPolicy SMAPA.InsStatus 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type SMAPA.TravelPolicy SMAPA.InsStatus POLCOM.OldSystem 
         LI_Prof_Code LL_OverrideRates LC_Loc_Code LC_Message LD_SumInsured 
         LL_PTDCover LL_WarCover LD_WarPctSI LC_WarExposure LL_WeeklyIncome 
         LI_WIncome LL_MedExp LI_MXLimit LI_MXDeduct B_Reports B_Help Bn_Cancel 
         LC_Beneficiary 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseVariables MAIN-WIN 
PROCEDURE InitialiseVariables :
/* -----------------------------------------------------------
     Purpose:  Initialise Strategy Variables
  Parameters:  <none>   
-------------------------------------------------------------*/
    RUN GetParChar ("ADTRV", OUTPUT {&TRAVEL-POLICY} ).
    RUN GetParChar ("ATPD",  OUTPUT {&TPD-RISK}      ).  
    RUN GetParChar ("AMXP",  OUTPUT {&MXP-RISK}      ).  
    RUN GetParDec  ("CXPA",  OUTPUT {&MAX-PTD-AGE}   ).  
    RUN GetParDec  ("MINSI", OUTPUT {&MIN-DEATH-SI}  ).  
    RUN GetParDec  ("MINWI", OUTPUT {&MIN-WINCOME}   ).  
    RUN GetParDec  ("MINXP", OUTPUT {&MIN-MED-EXP}   ).  
    RUN GetParChar ("WAR",   OUTPUT {&WAR-RISK}      ).  
    RUN GetParDec  ("WARDR", OUTPUT {&WAR-DEATH-RATE}).
    RUN GetParDec  ("WARPR", OUTPUT {&WAR-PTD-RATE}  ).
    RUN GetParDec  ("WRMSI", OUTPUT {&WAR-MIN-SI}    ).
    RUN GetParDec  ("WRXSI", OUTPUT {&WAR-MAX-SI}    ).
    /***
    MESSAGE "BEFORE CONVERSION" SKIP(2)
            "Limit C/Y Rate:"  XLD_LimCurRate SKIP
            "Policy C/Y Rate:" XLD_PolCurRate SKIP
            "Min.Death SI:"    {&MIN-DEATH-SI} SKIP
            "Min.W/Income:"    {&MIN-WINCOME}  SKIP
            "Min.Med.Exp:"     {&MIN-MED-EXP}
            "Min.War SI:"      {&WAR-MIN-SI}
            "Max.War SI:"      {&WAR-MAX-SI}.
    ***/
    /***** Define Limits in Policy C/Y *****/
    ASSIGN {&MIN-DEATH-SI} = ROUND({&MIN-DEATH-SI} * {&TO-POLICY-RATE}, 0)
           {&MIN-WINCOME}  = ROUND({&MIN-WINCOME}  * {&TO-POLICY-RATE}, 0)
           {&MIN-MED-EXP}  = ROUND({&MIN-MED-EXP}  * {&TO-POLICY-RATE}, 0)
           {&WAR-MIN-SI}   = ROUND({&WAR-MIN-SI}   * {&TO-POLICY-RATE}, 0)
           {&WAR-MAX-SI}   = ROUND({&WAR-MAX-SI}   * {&TO-POLICY-RATE}, 0).
    /***
    MESSAGE "AFTER CONVERSION" SKIP(2)
            "Limit C/Y Rate:"  XLD_LimCurRate SKIP
            "Policy C/Y Rate:" XLD_PolCurRate SKIP
            "Min.Death SI:"    {&MIN-DEATH-SI} SKIP
            "Min.W/Income:"    {&MIN-WINCOME}  SKIP
            "Min.Med.Exp:"     {&MIN-MED-EXP}
            "Min.War SI:"      {&WAR-MIN-SI}
            "Max.War SI:"      {&WAR-MAX-SI}.
    ***/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseWindow MAIN-WIN 
PROCEDURE InitialiseWindow :
/* -----------------------------------------------------------
  Purpose:     
  ParChars:  <none>
------------------------------------------------------------- */
/* DEF VAR LD_InsDOB    AS DATE     NO-UNDO. */
DEF VAR LI_Month     AS INT      NO-UNDO.
DEF VAR LI_Day       AS INT      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   HIDE FRAME DEBUG-FRAME.
  &ENDIF
   IF P_Action <> "View" THEN DO:
      IF LL_Offer THEN DO:
         ASSIGN LD_InsDOB = SMAPA.InsDOB.
      END.
      ELSE DO:
         FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
         ASSIGN LI_Day    = (IF PERSONS.DOB_Day   = 0 THEN 1 ELSE PERSONS.DOB_Day)
                LI_Month  = (IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month)
                LD_InsDOB = DATE(LI_Month, LI_Day, PERSONS.DOB_Year).
         IF SMAPA.InsDOB <> LD_InsDOB THEN
            ASSIGN SMAPA.InsDOB = LD_InsDOB.
      END.
   END.
   IF SMAPA.InsDOB <> ? THEN DO:
      RUN lib\Get-Age.p (SMAPA.InsDOB, POLCOM.Inception, PRODUCT.AgeMode,
                         OUTPUT LI_Age).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadClassParameters MAIN-WIN 
PROCEDURE LoadClassParameters :
/* -----------------------------------------------------------
     Purpose:  Load Rates, Lmits etc... based on Occupation
  Parameters:  <none>
-------------------------------------------------------------*/
DEF VAR i           AS INT    NO-UNDO.
DEF VAR LD_Value    AS DEC    NO-UNDO.
DEF VAR LC_AdjOccup AS CHAR   NO-UNDO.

  ASSIGN LL_Error = no
         i        = INTEGER(LC_OccupClass)
         i        = (IF i < 1 OR i > 4 THEN 5 ELSE i)
         LC_AdjOccup = ENTRY(INTEGER(LC_OccupClass), "A,B,C,D,X").
  DO WITH FRAME MAIN-FRAME:
     RUN GetItemValue ("ADR", LC_AdjOccup, OUTPUT LD_ADR, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("PTD", LC_AdjOccup, OUTPUT LD_PTD, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("WIR", LC_AdjOccup, OUTPUT LD_WIR, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("WIM", LC_AdjOccup, OUTPUT LD_WIM, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("WLS", LC_AdjOccup, OUTPUT LD_WLS, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("WLI", LC_AdjOccup, OUTPUT LD_WLI, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("MXR", LC_AdjOccup, OUTPUT LD_MXR, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("MXM", LC_AdjOccup, OUTPUT LD_MXM, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("MXS", LC_AdjOccup, OUTPUT LD_MXS, INPUT-OUTPUT LL_Error).
     RUN GetItemValue ("WRX", LC_WarExposure,OUTPUT LD_WRX, INPUT-OUTPUT LL_Error).

     FIND TEMPSTR WHERE TEMPSTR.T-Section = "WD" + LC_AdjOccup NO-LOCK NO-ERROR.
     IF NOT AVAILABLE TEMPSTR THEN DO:
        RUN InvalidMsg ("No W/I Deductible Limits Found for Class: " + LC_OccupClass).
        APPLY "ENTRY" TO LC_Profession.
        RETURN.
     END.
     ASSIGN LC_WIDList    = TEMPSTR.T-CodList
            LC_WIDWeeks   = TEMPSTR.T-ValList
            LC_Message    = "".
     /* MESSAGE LD_WIM SKIP
             LD_MXS SKIP
             LC_WIDList. */
     ASSIGN LD_WIM = ROUND(LD_WIM * {&TO-POLICY-RATE}, 0)
            LD_MXS = ROUND(LD_MXS * {&TO-POLICY-RATE}, 0).

     DO i = 1 TO NUM-ENTRIES(LC_WIDList):
        ASSIGN LD_VALUE = DECIMAL(ENTRY(i,LC_WIDList))
               LD_Value = ROUND(LD_Value * {&TO-POLICY-RATE}, 0)
               ENTRY(i,LC_WIDList) = TRIM(STRING(LD_VALUE,">>>>>>>>>>>9")).
     END.
     /* MESSAGE LD_WIM SKIP
             LD_MXS SKIP
             LC_WIDList. */
     
     IF LL_Error THEN DO:
        APPLY "ENTRY" TO LC_Profession.
        RETURN.        
     END.
     IF NOT LL_OverrideRates THEN DO:
        ASSIGN LD_DthRate    = LD_ADR
               LD_PTDRate    = (IF LL_PTDCover     THEN LD_PTD   ELSE 0)
               LD_WarDthRate = (IF LL_WarCover     THEN LD_WARDR ELSE 0)
               LD_WarDthRate = LD_WarDthRate * (1 + (LD_WRX / 100))
               LD_WarPTDRate = (IF LL_WarCover     THEN LD_WARPR ELSE 0)
               LD_WarPTDRate = LD_WarPTDRate * (1 + (LD_WRX / 100))
               LD_WIRate     = (IF LL_WeeklyIncome THEN LD_WIR   ELSE 0)
               LD_MXRate     = (IF LL_MedExp       THEN LD_MXR   ELSE 0).
        IF LD_WIR = 999.99 THEN DO:
           ASSIGN LL_WeekLyIncome = no
                  LD_WIRate       = 0
                  LI_AnnIncome    = 0
                  LI_WIncome      = 0.
           DISPLAY LL_WeekLyIncome LD_WIRate LI_AnnIncome LI_WIncome WITH FRAME MAIN-FRAME.       
        END.          
        IF LD_MXR = 999.99 THEN DO:
           ASSIGN LL_MedExp  = no 
                  LD_MXRate  = 0
                  LI_MXLimit = 0.
           DISPLAY LL_MedExp LD_MXRate LI_MXLimit WITH FRAME MAIN-FRAME.       
        END.          
     END.
  END.
  RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRoutine MAIN-WIN 
PROCEDURE PrintRoutine :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Program      AS CHAR     NO-UNDO.

/* The following variables must be defined in each XXX-DE.w Program */
DEF VAR LC_WordCaption  AS CHAR     NO-UNDO.
DEF VAR LC_EmptyRecord  AS CHAR     NO-UNDO.
DEF VAR LC_WordHeader   AS CHAR     NO-UNDO.
DEF VAR LC_ProductWord  AS CHAR     NO-UNDO.
DEF VAR LC_Lang         AS CHAR     NO-UNDO.
DEF VAR cQ              AS CHAR     NO-UNDO.
DEF VAR cQma            AS CHAR     NO-UNDO.
DEF VAR LC_PrnDest      AS CHAR     NO-UNDO.

ASSIGN cQ   = '"'
       cQma = '",'
       cQma = '"~t'
       LC_Lang = (IF POLCOM.Lang = "0" 
                     THEN "E"
                     ELSE (IF POLCOM.Lang = "1"
                              THEN "F" ELSE "A")).
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = yes.    /* Printer as Default */
   RUN util\InpLog.w ("Print Directly on Printer?",
                      "Print on:",
                      "yes/no",
                      "Check Box to Print Directly on Printer, Uncheck Box To Print on File?",
                      INPUT-OUTPUT LL_Work).
   IF LL_Work = ? THEN RETURN "ERROR".
   LC_PrnDest = (IF LL_Work THEN "Printer" ELSE "File").

   RUN insur\WordPol.p (BUFFER POLCOM,
                        BUFFER PRODUCT,
                        XLL_Proposal, XLL_Amendment, 
                        POLCOM.Lang, "",
                        OUTPUT XLC_WordPol).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

   /************************************************************ 
    ********** SPECIFIC PRODUCT PRINTING PROGRAM CODE **********/
   LC_Program = GetProgram("insur\Prod\PAPrint.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, LC_Lang,
                          OUTPUT LC_ProductWord).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   /************************************************************/

   {insur\Prod\WordPrn.i}
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord MAIN-WIN 
PROCEDURE SaveRecord :
/* -----------------------------------------------------------
     Purpose:  Save DB Fields
  Parameters:  <none>
-------------------------------------------------------------*/
DEF VAR LD_Value    AS DEC     NO-UNDO.
DEF VAR LD_FRate    AS DEC     NO-UNDO.
DEF VAR LD_WarSI    AS DEC     NO-UNDO.
DEF VAR LC_WIncome  AS CHAR    NO-UNDO.
DEF VAR LD_SI       AS DEC     NO-UNDO.

DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   ASSIGN {&LIST-2}
          XLC_Message        = LC_Message
          XLC_Beneficiary    = LC_Beneficiary
          SMAPA.WarPctSI     = LD_WarPctSI 
          SMAPA.NbrErr       = LI_NbrErr
          SMAPA.Substandard  = LL_OverrideRates
          SMAPA.AccPrem      = LI_AccPrem         
          SMAPA.AnnIncome    = LI_AnnIncome       
          SMAPA.InsDOB       = LD_InsDOB
          SMAPA.DthRate      = LD_DthRate
          SMAPA.Loc_Code     = LC_Loc_Code        
          SMAPA.MedExp       = LL_MedExp          
          SMAPA.MXLimit      = LI_MXLimit         
          SMAPA.MXPrem       = LI_MXPrem          
          SMAPA.MXRate       = LD_MXRate          
          SMAPA.OccupClass   = LC_OccupClass      
          SMAPA.Prof_Code    = LI_Prof_Code       
          SMAPA.PTDCover     = LL_PTDCover        
          SMAPA.PTDRate      = LD_PTDRate         
          SMAPA.SumInsured   = LD_SumInsured      
          SMAPA.TotalPrem    = LI_TotalPrem       
          SMAPA.WarCover     = LL_WarCover        
          SMAPA.WarDthRate   = LD_WarDthRate      
          SMAPA.WarExposure  = LC_WarExposure     
          SMAPA.WarPrem      = LI_WarPrem         
          SMAPA.WarPTDRate   = LD_WarPTDRate      
          SMAPA.WeeklyIncome = LL_WeeklyIncome    
          SMAPA.WIDeduct     = LI_WIDeduct        
          SMAPA.WIncome      = LI_WIncome         
          SMAPA.WIPrem       = LI_WIPrem          
          SMAPA.WIRate       = LD_WIRate
          SMAPA.SBDthRate    = SB_DthRate
          SMAPA.SBPTDRate    = SB_PTDRate
          SMAPA.SBWarDthRate = SB_WarDthRate
          SMAPA.SBWarPTDRate = SB_WarPTDRate
          SMAPA.SBWIRate     = SB_WIRate
          SMAPA.SBMXRate     = SB_MXRate
          SMAPA.VoyageDesc   = LC_VoyageDesc
          SMAPA.MXDeduct     = LI_MXDeduct.

   /* Update TEMPSTR Records:
        CVR-ACC-DEATH    "ADR"
        CVR-ACC-PTD      "PTD"
        CVR-WEEKLY-INC   "WIR"
        CVR-MEDICAL-EXP  "MXR"
        CVR-WAR-DEATH    "WDR"
        CVR-WAR-PTD      "WPR"
   */
   
   /* ACCIDENT DEATH Cover */
   ASSIGN LD_FRate = ROUND(SMAPA.DthRate * (1 + (SMAPA.SBDthRate / 100)), 3)
          LD_Value = ROUND(SMAPA.SumInsured * LD_FRate / 1000,0).
          LC_Work  = "0,0,0," +
                     (IF SB_DthRate > 0 
                         THEN (" - Substandard " + STRING(SB_DthRate, ">>9.99%") + chr(13) + chr(10))
                         ELSE "").
   IF {&TRAVEL-POLICY} = "Y" THEN
      ASSIGN LC_Work = LC_Work + REPLACE(LC_VoyageDesc, ",", " ").
   RUN SetCover ({&CVR-ACC-DEATH}, SMAPA.SumInsured, LD_FRate, LD_Value, LC_Work).

   /* PTD ACCIDENT Cover */
   IF SMAPA.PTDRate > 0 THEN
      ASSIGN LD_FRate = ROUND(SMAPA.PTDRate * (1 + (SMAPA.SBPTDRate / 100)), 3)
             LD_Value = ROUND(SMAPA.SumInsured * LD_FRate / 1000,0)
             LD_SI    = SMAPA.SumInsured
             LC_Work  = "0,0,0," +
                        (IF SB_PTDRate > 0 
                            THEN (" - Substandard " + STRING(SB_PTDRate, ">>9.99%"))
                            ELSE "").
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0
             LC_Work = "0,0,0,".
   RUN SetCover ({&CVR-ACC-PTD}, LD_SI, LD_FRate, LD_Value, LC_Work).
   
   /* WAR Death Rider */
   IF SMAPA.WarCover THEN
      ASSIGN LD_WarSI = ROUND(SMAPA.SumInsured * SMAPA.WarPctSI   / 100 ,0)
             LD_FRate = ROUND(SMAPA.WarDthRate * (1 + (SB_WarDthRate / 100)), 3)
             LD_Value = ROUND(LD_WarSI         * LD_FRate / 1000,0)
             LD_SI    = LD_WarSI
             LC_Work  = "0,0,0," +
                        (IF SB_WarDthRate > 0 
                            THEN (" - Substandard " + STRING(SB_WarDthRate, ">>9.99%"))
                            ELSE "").
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0
             LC_Work = "0,0,0,".
   RUN SetCover ({&CVR-WAR-DEATH}, LD_SI, LD_FRate, LD_Value, LC_Work).

   /* WAR PTD Rider */
   IF SMAPA.WarCover AND 
      SMAPA.WarPTDRate > 0 THEN 
      ASSIGN LD_FRate = ROUND(SMAPA.WarPTDRate * (1 + (SB_WarPTDRate / 100)), 3)
             LD_Value = ROUND(LD_WarSI      * LD_FRate / 1000,0)
             LD_SI    = LD_WarSI
             LC_Work  = "0,0,0," +
                        (IF SB_WarPTDRate > 0 
                            THEN (" - Substandard " + STRING(SB_WarPTDRate, ">>9.99%"))
                            ELSE "").
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0
             LC_Work = "0,0,0,".
   RUN SetCover ({&CVR-WAR-PTD}, LD_SI, LD_FRate, LD_Value, LC_Work).
   
   /* TPD - Weekly Income Cover */
   IF SMAPA.WeeklyIncome THEN DO:
      ASSIGN LD_Value   = SMAPA.WIncome * 52
             LD_FRate   = ROUND(SMAPA.WIRate * (1 + (SB_WIRate / 100)), 2)
             LC_Work    = (IF SB_WIRate > 0 
                              THEN (" - Substandard " + STRING(SB_WIRate, ">>9.99%") + chr(13) + chr(10))
                              ELSE "").
      IF SMAPA.WIDeduct = 0 THEN
         ASSIGN LC_WIncome = "0,0,0," + LC_Work.
      ELSE DO:
         ASSIGN LC_WIncome = "1,0," + 
                    TRIM(STRING(SMAPA.WIDeduct * SMAPA.WIncome,">>>>>>>>9")) +
                    "," + LC_Work +
                    "- Deductible First " + TRIM(STRING(SMAPA.WIDeduct,">9")) +
                    " Week(s) for a Weekly Income of " + LC_CurDesc + " " +
                    TRIM(STRING(SMAPA.WIncome,">>>>>>>>9")) + ".".
      END.
      RUN SetCover ({&CVR-WEEKLY-INC}, LD_Value, (LD_FRate * 10), SMAPA.WIPrem, LC_WIncome).
   END.
   ELSE
      RUN SetCover ({&CVR-WEEKLY-INC}, 0, 0, 0, "0,0,0,"). 

   /* Medical Expenses Cover */
   IF SMAPA.MedExp THEN DO:
      ASSIGN LD_FRate = ROUND(SMAPA.MXRate * (1 + (SB_MXRate / 100)), 2)
             LD_Value = DECIMAL(SMAPA.MXLimit)
             LC_Work  = (IF SB_MXRate > 0 
                            THEN (" - Substandard " + STRING(SB_MXRate, ">>9.99%"))
                            ELSE "").
      IF SMAPA.MXDeduct = 0 THEN
         ASSIGN LC_Work = "0,0,0," + LC_Work.
      ELSE
         ASSIGN LC_Work = "1,0," + 
                          TRIM(STRING(SMAPA.MXDeduct,">>>>>>>>9")) + "," + LC_Work.
      RUN SetCover ({&CVR-MEDICAL-EXP}, LD_Value, (LD_FRate * 10), SMAPA.MXPrem, LC_Work).
   END.
   ELSE
      RUN SetCover ({&CVR-MEDICAL-EXP}, 0, 0, 0, "0,0,0,").


   RUN CreateCovers (LC_OccupClass).
   
   /* Update: a) Errors Record      in POLSPCL and
              b) Beneficiary Clause in POLSPCL */
   
   RUN UpdateError.
   IF RETURN-VALUE = "ERROR" THEN
      UNDO, RETURN "ERROR".

   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDeductibleWeeks MAIN-WIN 
PROCEDURE SetDeductibleWeeks :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_OverrideRates THEN RETURN "".
   ASSIGN LI_WID = ?
          LD_WDL = 0
          LL_Error = no.
   DO i = 1 TO NUM-ENTRIES(LC_WIDList):
      IF LI_WIncome < DECIMAL(ENTRY(i, LC_WIDList)) THEN DO:
         ASSIGN LI_WID = INTEGER(ENTRY(i, LC_WIDWeeks)).
         IF LI_WID < LI_WIDeduct THEN LEAVE.
         RUN GetItemValue ("WDL", STRING(LI_WID,"9"), 
                            OUTPUT LD_WDL, 
                            INPUT-OUTPUT LL_Error).
         IF LL_Error THEN DO:
            /* RUN InvalidMsg ("No W/I Adjustment % Found for #Weeks: " +
                            STRING(LI_WID,"9")). */
            RETURN "ERROR".
         END.
         ASSIGN LI_WIDeduct = LI_WID.
         LEAVE.
      END.
   END.
   IF LI_WID = ? THEN DO:
      /* RUN InvalidMsg ("W/I Amount out of Deductible Limits Scope"). */
      RETURN "ERROR".
   END.
END.   
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetWidgets MAIN-WIN 
PROCEDURE SetWidgets :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Enable = (LC_OccupClass <> "" AND LD_SumInsured > 0)
          LD_SumInsured:SENSITIVE   = (LC_OccupClass <> "").
   IF LL_Enable THEN DO:
      ASSIGN LL_PTDCover:SENSITIVE     = yes
             LL_WarCover:SENSITIVE     = (LC_War = "A")
             LC_WarExposure:SENSITIVE  = LL_WarCover
             LL_WeeklyIncome:SENSITIVE = (LC_ATPD = "Y") AND (LD_WIR <> 999.99)
             LI_AnnIncome:SENSITIVE    = LL_WeeklyIncome:SENSITIVE
             LI_WIncome:SENSITIVE      = LL_WeeklyIncome:SENSITIVE
             LL_MedExp:SENSITIVE       = (LC_AMXP = "Y") AND (LD_MXR <> 999.99)
             LI_MXLimit:SENSITIVE      = LL_MedExp
             LI_MXDeduct:SENSITIVE     = LL_MedExp
             LD_DthRate:SENSITIVE      = LL_OverrideRates
             SB_DthRate:SENSITIVE      = LL_OverrideRates
             LD_PTDRate:SENSITIVE      = LL_OverrideRates
             SB_PTDRate:SENSITIVE      = LL_OverrideRates AND LL_PTDCover
             LD_WarPctSI:SENSITIVE     = LL_WarCover
             LD_WarDthRate:SENSITIVE   = LL_OverrideRates AND LL_WarCover
             SB_WarDthRate:SENSITIVE   = LL_OverrideRates AND LL_WarCover
             LD_WarPTDRate:SENSITIVE   = LL_OverrideRates AND LL_WarCover
             SB_WarPTDRate:SENSITIVE   = LL_OverrideRates AND LL_WarCover      
                                                          AND LL_PTDCover
             LD_WIRate:SENSITIVE       = LL_OverrideRates AND LL_WeeklyIncome
             SB_WIRate:SENSITIVE       = LL_OverrideRates AND LL_WeeklyIncome
             LI_WIDeduct:SENSITIVE     = /*LL_OverrideRates AND*/ LL_WeeklyIncome
             LD_MXRate:SENSITIVE       = LL_OverrideRates AND LL_MedExp
             SB_MXRate:SENSITIVE       = LL_OverrideRates AND LL_MedExp.
      IF {&TRAVEL-POLICY} = "Y" THEN DO:
         ASSIGN LC_VoyageDesc:VISIBLE      = yes
                LC_VoyageDesc:SENSITIVE    = yes
                LC_VoyageDesc:READ-ONLY    = no
                LC_VoyageDesc:SCREEN-VALUE = LC_VoyageDesc.
      END.
   END.
   ELSE DO:
      DISABLE LL_PTDCover LC_WarExposure LL_WeeklyIncome LI_AnnIncome LI_WIncome
              LL_MedExp   LI_MXLimit LI_MXDeduct
              SB_DthRate SB_MXRate SB_PTDRate SB_WarDthRate SB_WarPTDRate SB_WIRate.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SpecialClauses MAIN-WIN 
PROCEDURE SpecialClauses :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Program      AS CHAR           NO-UNDO.
DEF VAR VOID-HANDLE     AS WIDGET-HANDLE  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-WIN:SENSITIVE = no
          LC_Program  = "insur\PolSpcl.w"
          LC_Program  = GetProgram(LC_Program, GL_Develop)
          LC_Work     = P_Action
          VOID-HANDLE = ?.
   RUN VALUE(LC_Program) (BUFFER POLCOM,
                          BUFFER PERSONS,
                          BUFFER PRODUCT,
                          BUFFER PRODSTR,
                          LC_Work,
                          VOID-HANDLE).
   ASSIGN MAIN-WIN:SENSITIVE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-WIN 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
     Purpose:  Validate Data
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
   ASSIGN {&LIST-2}
          SB_DthRate SB_MXRate SB_PTDRate SB_WarDthRate SB_WarPTDRate SB_WIRate
          LI_Error   = 0
          LC_Message = ""
          LC_Message:SCREEN-VALUE = LC_Message.

   /*** Validate YEAR OF BIRTH ***/
   IF LD_InsDOB = ? THEN DO:
      RUN InvalidMsg ("Undefined Date of Birth").
      LH_Widget = LD_InsDOB:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate OCCUPATION CLASS ***/
   IF INDEX("12345",LC_OccupClass) = 0 THEN DO:
      RUN InvalidMsg ("Undefined Occupation Class").
      LH_Widget = LC_OccupClass:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate DEATH SUM INSURED ***/
   IF LD_SumInsured = 0 THEN DO:
      RUN InvalidMsg ("Undefined Death Sum Insured").
      LH_Widget = LD_SumInsured:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate WEEKLY INCOME ***/
   IF LL_WeeklyIncome THEN DO:
      IF LI_AnnIncome = 0 OR
         LI_WIncome   = 0 THEN DO:
         RUN InvalidMsg ("Incomplete Weekly Income Data").
         LH_Widget = LI_AnnIncome:HANDLE.
         RETURN "ERROR".
      END.
   END.

   /*** Validate MEDICAL EXPENSES ***/
   IF LL_MedExp THEN DO:
      IF LI_MXLimit = 0 THEN DO:
         RUN InvalidMsg ("Undefined Medical Expenses Limit/Claim").
         LH_Widget = LI_MXLimit:HANDLE.
         RETURN "ERROR".
      END.      
   END.

   /*** Validate Voyage Description ***/
   IF {&TRAVEL-POLICY} = "Y" THEN DO:
      ASSIGN LC_VoyageDesc.
      IF LC_VoyageDesc = ""THEN DO:
         RUN InvalidMsg ("Missing Voyage Description").
         LH_Widget = LC_VoyageDesc:HANDLE.
         RETURN "ERROR".
      END.
   END.

   /*** SET WARNINGS ***/
   IF NOT LL_OverrideRates THEN DO:
      ASSIGN LI_Work = POLCOM.Policy_Seq / 100.
      IF LI_Work = 0 THEN DO:            /* 1st year */
         IF LI_Age > PRODUCT.MaxEntryAge THEN
            RUN SetMessage ("Age > Maximum Entry Age (" + STRING(PRODUCT.MaxEntryAge,"99")+ ")").
      END.
      ELSE DO:
         IF LI_Age > PRODUCT.MaxCoverAge THEN
            RUN SetMessage ("Age > Maximum Cover Age (" + STRING(PRODUCT.MaxCoverAge,"99")+ ")").
      END.
   
      IF LI_Age < PRODUCT.MinEntryAge THEN
         RUN SetMessage ("Age < Minimum Entry Age (" + STRING(PRODUCT.MinEntryAge,"99")+ ")").

      IF LD_SumInsured < {&MIN-DEATH-SI} THEN
         RUN SetMessage ("Minimum Death SI: " + TRIM(STRING({&MIN-DEATH-SI}, ">>>,>>>,>>>,>>9"))).

      IF LD_DthRate < LD_ADR THEN
         RUN SetMessage ("Acc. Rate < " + TRIM(STRING(LD_ADR,">>9.999")) + "/mil").
      
      /*** Validate PTD Cover     ***/
      IF LL_PTDCover THEN DO:
         IF LI_Age > {&MAX-PTD-AGE} THEN 
            RUN SetMessage ("PTD Maximum Age: " + STRING({&MAX-PTD-AGE}, "99")).
      END.
   
      /*** Validate WEEKLY INCOME ***/
      IF LL_WeeklyIncome THEN DO:
         ASSIGN LI_Work = MINIMUM(LD_WIM,  (LD_SumInsured * LD_WLS / 100))
                LI_Work = MINIMUM(LI_Work, ((LI_AnnIncome / 52) * LD_WLI / 100)).
         IF LI_WIncome > LI_Work THEN
            RUN SetMessage ("Maximum W/Income: " + TRIM(STRING(LI_Work, ">>>,>>>,>>>,>>9"))).

         IF LI_WIncome < {&MIN-WINCOME} THEN
            RUN SetMessage ("Minimum W/Income: " + TRIM(STRING({&MIN-WINCOME}, ">>>,>>>,>>>,>>9"))).
         LD_Work = (LD_WIR * (1 + (LD_WDL / 100))).
         IF LI_WID = 0 THEN RUN SetDeductibleWeeks.
         IF LI_WIDeduct <> LI_WID THEN DO:
            LC_Message = LC_Message + CRLF + "Warning Only!" + chr(10) + " - Deductible > " + STRING(LI_WID,"9") + " Weeks!".
         END.
      END.
   
      /*** Validate MEDICAL EXPENSES ***/
      IF LL_MedExp THEN DO:
         ASSIGN LI_Work = MINIMUM(LD_MXS, (LD_SumInsured * LD_MXM / 100)).
         IF LI_MXLimit > LI_Work THEN
            RUN SetMessage ("Maximum Medical Exp.: " + TRIM(STRING(LI_Work, ">>>,>>>,>>>,>>9"))).

         IF LI_MXLimit < {&MIN-MED-EXP} THEN
            RUN SetMessage ("Minimum Medical Exp.: " + TRIM(STRING({&MIN-MED-EXP}, ">>>,>>>,>>>,>>9"))).
      END.

      /*** Validate WAR RIDER ***/
      IF LL_WarCover THEN DO:
         IF LD_WRX = 999.99 THEN 
            RUN SetMessage ("War Excluded for Exposure").
         ASSIGN LD_Work = ROUND(LD_SumInsured * LD_WarPctSI / 100, 0).
         IF LD_Work < {&WAR-MIN-SI} THEN
            RUN SetMessage ("War Minimum Sum.Ins. " + 
                            TRIM(STRING({&WAR-MIN-SI},">>>,>>>,>>>,>>9"))).
         IF LD_Work > {&WAR-MAX-SI} THEN
            RUN SetMessage ("War Maximum Sum.Ins. " + 
                            TRIM(STRING({&WAR-MAX-SI},">>>,>>>,>>>,>>9"))).
      END.
   END.
   
   RUN ComputePremium.

   IF RETURN-VALUE = "ERROR" THEN DO:
      RUN SetMessage ("Invalid W/Income #Weeks").
   END.

   IF PRODSTR.MinPremium > 0 AND
      LI_TotalPrem < PRODSTR.MinPremium THEN
      RUN SetMessage ("Total Premium < Min.Premium").

   IF LI_Error > 0 THEN 
      ASSIGN LC_Message = SUBSTR(LC_Message,3).

   ASSIGN LC_Message:SENSITIVE = yes
          LC_Message:SCREEN-VALUE = LC_Message.
   IF LI_Error > 0 THEN RETURN "SET-ERROR".
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


