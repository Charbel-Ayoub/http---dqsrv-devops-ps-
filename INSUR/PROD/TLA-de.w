&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\Prod\TLA-DE.w
 Description: Life Subject Matter Assured
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  PRODUCT DEFINITIONS                                      */

&SCOPED-DEFINE PRODUCT-TABLE    SMALIFE
&SCOPED-DEFINE TEMPLATE-KEY     "_$TLA"
&SCOPED-DEFINE CVR-DEATH        "Z01"
&SCOPED-DEFINE CVR-DEATH-PTD    "Z02"
&SCOPED-DEFINE CVR-DEATH-PPD    "Z03"
&SCOPED-DEFINE CVR-ACC          "Z04"
&SCOPED-DEFINE CVR-ACC-PTD      "Z05"
&SCOPED-DEFINE CVR-ACC-PPD      "Z06"
&SCOPED-DEFINE CVR-WAR          "Z07"
&SCOPED-DEFINE CVR-WAR-PTD      "Z08"
&SCOPED-DEFINE CVR-WAR-PPD      "Z81"
&SCOPED-DEFINE CVR-WOP          "Z09"
&SCOPED-DEFINE GET-BENEFICIARY  yes
&SCOPED-DEFINE MAX-CHAR-SIZE    800
&SCOPED-DEFINE MAX-NBR-LINES    20
&SCOPED-DEFINE TO-LIMITS-RATE   (XLD_PolCurRate / XLD_LimCurRate)
&SCOPED-DEFINE TO-POLICY-RATE   (XLD_LimCurRate / XLD_PolCurRate)

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           SMALIFE
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST     */
&SCOPED-DEFINE RETURN-LIST      CB_Death, CB_Accident, CB_War, LL_WoPCover, LL_OverrideRates
&SCOPED-DEFINE PRE-RUN          DisplayFields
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
 DEF VAR P_Action      AS CHAR INIT "Edit" NO-UNDO.
 FIND POLCOM WHERE POLCOM.Pol_SerNo = 64216 NO-ERROR.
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

{insur\prod\TLA-VAR.i NEW}                    /* Declare TLA Variabless  */
DEF VAR LI_RiskNo        AS INT   INIT 1 NO-UNDO.

DEF VAR LD_LifeClass     AS DEC   NO-UNDO.    /* Life Class Loading */
DEF VAR LD_AccClass      AS DEC   NO-UNDO.    /* Acc. Class Loading */
DEF VAR LD_WarClass      AS DEC   NO-UNDO.    /* War Exposure Loading */
DEF VAR LC_DeathCover    AS CHAR  NO-UNDO.
DEF VAR LC_AccCover      AS CHAR  NO-UNDO.
DEF VAR LC_WarCover      AS CHAR  NO-UNDO.
DEF VAR LL_GetAccClass   AS LOG   NO-UNDO.
DEF VAR LD_ChangeDate    AS DATE  NO-UNDO.
DEF VAR LL_ProfWar       AS LOG   NO-UNDO.

{insur\prod\SMADef.i}    /* Definitions for SMA Programs */

DEF BUFFER B-PERSONS FOR PERSONS.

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
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type SMALIFE.InsStatus ~
POLCOM.OldSystem 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES POLCOM SMALIFE
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-define SECOND-ENABLED-TABLE SMALIFE
&Scoped-Define ENABLED-OBJECTS LI_Prof_Code LC_Loc_Code LD_DeathSI ~
LL_OverrideRates LC_LifeClass CB_Death LI_PTDPctSI CB_Accident LI_AccPctSI ~
LC_AccClass CB_War LI_WarPctSI LC_LocExposure LL_WoPCover LC_Beneficiary ~
LC_Message B_Done B_Help B_Reports Bn_Cancel Bn_SpclClause 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Policy_No ~
POLCOM.Policy_Seq SMALIFE.InsStatus POLCOM.Product POLCOM.Proposal ~
POLCOM.OldSystem POLCOM.Change_Date 
&Scoped-Define DISPLAYED-OBJECTS LI_PIN LC_PINName LC_Product LI_Insured ~
LC_InsuredName LD_Inception LD_InsDOB LI_Age LC_Gender LD_Expiry LI_Term ~
LI_Prof_Code LC_Profession LI_PayTerm LC_Loc_Code LC_Location LC_CurDesc ~
LD_DeathSI LL_OverrideRates LD_DthPrem LC_LifeClass CB_Death LI_PTDPctSI ~
LD_PTDSI SB_DthRate LD_DthRate LD_PTDRate LD_PPDRate CB_Accident ~
LI_AccPctSI LD_AccSI SB_AccRate LD_AccDthRate LD_AccPTDRate LD_AccPPDRate ~
LD_AccPrem LC_AccClass CB_War LI_WarPctSI LD_WarSI SB_WarRate LD_WarDthRate ~
LD_WarPTDRate LD_WarPPDRate LD_WarPrem LC_LocExposure LL_WoPCover ~
LD_WoPRate LD_WoPPrem LI_NbrErr LD_TotalPrem LC_Beneficiary LC_Message 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_PIN LC_PINName POLCOM.Policy_No POLCOM.Product ~
LC_Product POLCOM.Proposal LI_Insured LC_InsuredName LD_Inception LD_InsDOB ~
LI_Age LD_Expiry LC_Profession POLCOM.Change_Date LC_Location LC_CurDesc ~
LD_DthPrem LD_PTDSI LD_DthRate LD_PTDRate LD_PPDRate LD_AccSI LD_AccDthRate ~
LD_AccPTDRate LD_AccPPDRate LD_AccPrem LD_WarSI LD_WarDthRate LD_WarPTDRate ~
LD_WarPPDRate LD_WarPrem LD_WoPRate LD_WoPPrem LI_NbrErr LD_TotalPrem ~
LC_Message 
&Scoped-define List-2 SMALIFE.InsStatus LC_Gender LI_Term LI_Prof_Code ~
LI_PayTerm LC_Loc_Code LD_DeathSI LL_OverrideRates LC_LifeClass CB_Death ~
LI_PTDPctSI CB_Accident LI_AccPctSI LC_AccClass CB_War LI_WarPctSI ~
LC_LocExposure LL_WoPCover LC_Beneficiary 
&Scoped-define List-3 B_Done Bn_Reset Bn_Validate 
&Scoped-define List-6 LI_Term LI_Prof_Code LI_PayTerm LC_Loc_Code ~
LD_DeathSI LL_OverrideRates LC_LifeClass CB_Death LI_PTDPctSI SB_DthRate ~
CB_Accident LI_AccPctSI SB_AccRate LC_AccClass CB_War LI_WarPctSI ~
SB_WarRate LL_WoPCover 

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
     LABEL "Close":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Reset 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Reset":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Undo Changes"
     FONT 4.

DEFINE BUTTON Bn_SpclClause 
     LABEL "Special Clauses":L 
     SIZE 25 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Validate 
     LABEL "Compute":L 
     SIZE 14.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save and Exit":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save and Exit"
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
     LABEL "Report":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE CB_Accident AS CHARACTER FORMAT "X(256)":U INITIAL "N/A" 
     LABEL "&Accident" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "N/A","Death Only","Death+PTD","Death+PTD+PPD" 
     SIZE 21.4 BY 1 TOOLTIP "Select Accident Cover"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Death AS CHARACTER FORMAT "X(256)":U INITIAL "Death only" 
     LABEL "&Death" 
     VIEW-AS COMBO-BOX INNER-LINES 3
     LIST-ITEMS "Death Only","Death+PTD","Death+PTD+PPD" 
     SIZE 21.4 BY 1 TOOLTIP "Select Death Cover"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_War AS CHARACTER FORMAT "X(256)":U INITIAL "N/A" 
     LABEL "P/&War" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "N/A","Death Only","Death+PTD","Death+PTD+PPD" 
     SIZE 21.4 BY 1 TOOLTIP "Select Passive War Cover"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Beneficiary AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 71 BY 3.62 TOOLTIP "Beneficiary Clause"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Message AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 79.8 BY 4.86 TOOLTIP "Errors / Warnings details"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AccClass AS CHARACTER FORMAT "X(1)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.8 BY 1.05 TOOLTIP "Accident Occupation Class"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.4 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LifeClass AS CHARACTER FORMAT "X(1)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.8 BY 1.05 TOOLTIP "Life Occupation Class"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Location AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.6 BY 1.05 TOOLTIP "Residence Location"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Loc_Code AS CHARACTER FORMAT "X(8)" 
     LABEL "&Resident of" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Profession AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.6 BY 1.05 TOOLTIP "Insured's Profession Description"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_AccDthRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Accidental Death Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_AccPPDRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Accidental PPD Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_AccPrem AS DECIMAL FORMAT ">>>,>>>,>>9.99" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.6 BY 1.05 TOOLTIP "Accident Cover Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_AccPTDRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Accidental PTD Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_AccSI AS DECIMAL FORMAT ">>>,>>>,>>>,>>>" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05 TOOLTIP "Accident Sum Insured"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_DeathSI AS DECIMAL FORMAT ">>>,>>>,>>>,>>9" INITIAL 0 
     LABEL "Death &Sum Insured (D)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05 TOOLTIP "Basic Death Sum Insured"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_DthPrem AS DECIMAL FORMAT ">>>,>>>,>>9.99" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.6 BY 1.05 TOOLTIP "Death Cover Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_DthRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Death Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Expiry AS DATE FORMAT "99/99/9999":U 
     LABEL "Expiry" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Inception AS DATE FORMAT "99/99/9999":U 
     LABEL "Inception" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_InsDOB AS DATE FORMAT "99/99/9999" 
     LABEL "DOB" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Insured's Date of Birth"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_PPDRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "PPD Sickness Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PTDRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "PTD Sickness Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PTDSI AS DECIMAL FORMAT ">>>,>>>,>>>,>>>" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05 TOOLTIP "Disability Sum Insured"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_TotalPrem AS DECIMAL FORMAT ">>>,>>>,>>9.99" INITIAL 0 
     LABEL "Total Annual Net Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.6 BY 1.05 TOOLTIP "Total Annual Net Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WarDthRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "P/War Death Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WarPPDRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "P/War PPD Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WarPrem AS DECIMAL FORMAT ">>>,>>>,>>9.99" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.6 BY 1.05 TOOLTIP "P/war Cover Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WarPTDRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "P/War PTD Rate/mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WarSI AS DECIMAL FORMAT ">>>,>>>,>>>,>>>" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05 TOOLTIP "Passive War Sum Insured"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WoPPrem AS DECIMAL FORMAT ">>>,>>>,>>9.99" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.6 BY 1.05 TOOLTIP "Wo/Premium Cover Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WoPRate AS DECIMAL FORMAT ">>9.999" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Waiver of Premium Rate /mil"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_AccPctSI AS INTEGER FORMAT ">>9 %" INITIAL 0 
     LABEL "Acc. SI" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9 BY 1.05 TOOLTIP "Accident Sum Insured as %(Death SI)"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Age AS INTEGER FORMAT "->9":U INITIAL 0 
     LABEL "Age" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.8 BY 1.05 TOOLTIP "Insured's Age"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT ">>>>>>9" INITIAL 0 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_NbrErr AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Warnings" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.4 BY 1.05 TOOLTIP "# Errors / Warnings"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LI_PayTerm AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Payment Term in years" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.8 BY 1.05 TOOLTIP "Payment Term in years"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "P/Holder" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Prof_Code AS INTEGER FORMAT ">>>>>9" INITIAL 0 
     LABEL "&Profession" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PTDPctSI AS INTEGER FORMAT ">>9 %" INITIAL 0 
     LABEL "Dis. SI" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9 BY 1.05 TOOLTIP "Disability Sum Insured as %(Death SI)"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Term AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Policy Ter&m in years" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.8 BY 1.05 TOOLTIP "Policy Term in Years"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_WarPctSI AS INTEGER FORMAT ">>9 %" INITIAL 0 
     LABEL "War SI" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9 BY 1.05 TOOLTIP "P/war Sum Insured as %(Death SI)"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE SB_AccRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SB_DthRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SB_WarRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Gender AS CHARACTER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Male", "M",
"Female", "F"
     SIZE 27.4 BY 1 TOOLTIP "Insured's Gender"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_LocExposure AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "None", "0",
"Moderate", "1",
"Excessive", "2"
     SIZE 13.6 BY 2.14 TOOLTIP "Residence Location War Exposure"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-72
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 151.8 BY 6.95.

DEFINE VARIABLE LL_OverrideRates AS LOGICAL INITIAL no 
     LABEL "Substa&ndard":L 
     VIEW-AS TOGGLE-BOX
     SIZE 20.2 BY .81 TOOLTIP "Activate to enter Substandard Loading"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_WoPCover AS LOGICAL INITIAL no 
     LABEL "Waiver &of Premium":L 
     VIEW-AS TOGGLE-BOX
     SIZE 31 BY 1
     FGCOLOR 1 FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_PIN AT ROW 1.14 COL 11.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 27.8 NO-LABEL
     POLCOM.Rec_Type AT ROW 1.14 COL 84.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U
          SIZE 12.8 BY 2.81
          FGCOLOR 1 FONT 4
     POLCOM.Policy_No AT ROW 1.14 COL 107 COLON-ALIGNED AUTO-RETURN 
          LABEL "Policy no" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 120.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SMALIFE.InsStatus AT ROW 1.86 COL 130.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Normal", "N":U,
"PTD Disabled", "P":U,
"PPD Disabled", "T":U,
"Deceased", "D":U
          SIZE 22.6 BY 3.57 TOOLTIP "Insured's Last known Status"
          FGCOLOR 4 FONT 23
     POLCOM.Product AT ROW 2.24 COL 11.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 2.24 COL 27.8 NO-LABEL
     POLCOM.Proposal AT ROW 2.24 COL 107 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 3.33 COL 11.4 COLON-ALIGNED HELP
          "Driver PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 3.33 COL 27.8 NO-LABEL
     POLCOM.OldSystem AT ROW 3.48 COL 109
          VIEW-AS TOGGLE-BOX
          SIZE 19.6 BY .86 TOOLTIP "Data Source"
          FGCOLOR 3 FONT 23
     LD_Inception AT ROW 4.43 COL 11.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_InsDOB AT ROW 4.43 COL 40.4 COLON-ALIGNED HELP
          "Insured Date of Birth" DEBLANK  AUTO-RETURN 
     LI_Age AT ROW 4.43 COL 61.8 COLON-ALIGNED
     LC_Gender AT ROW 4.43 COL 84.6 NO-LABEL
     LD_Expiry AT ROW 5.52 COL 11.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Term AT ROW 5.52 COL 61.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Prof_Code AT ROW 5.52 COL 82.4 COLON-ALIGNED HELP
          "Insured's Profession" DEBLANK  AUTO-RETURN 
     LC_Profession AT ROW 5.52 COL 96.8 NO-LABEL
     POLCOM.Change_Date AT ROW 6.62 COL 11.4 COLON-ALIGNED
          LABEL "Change"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Policy to be Amended on"
          BGCOLOR 7 FGCOLOR 11 
     LI_PayTerm AT ROW 6.62 COL 61.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Loc_Code AT ROW 6.62 COL 82.4 COLON-ALIGNED HELP
          "Insured's Residence Location" DEBLANK  AUTO-RETURN 
     LC_Location AT ROW 6.62 COL 96.8 NO-LABEL
     LC_CurDesc AT ROW 8.14 COL 11.4 COLON-ALIGNED
     LD_DeathSI AT ROW 8.14 COL 51.4 COLON-ALIGNED HELP
          "Accidental Death Sum Insured" AUTO-RETURN 
     LL_OverrideRates AT ROW 8.19 COL 130.8 HELP
          "Check to Override Rates & Restrictions"
     LD_DthPrem AT ROW 10.14 COL 118.4 COLON-ALIGNED NO-LABEL
     LC_LifeClass AT ROW 10.14 COL 136.8 COLON-ALIGNED HELP
          "Life Occupation Class" NO-LABEL DEBLANK  AUTO-RETURN 
     CB_Death AT ROW 10.19 COL 11.4 COLON-ALIGNED HELP
          "Death Cover"
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LI_PTDPctSI AT ROW 10.19 COL 42 COLON-ALIGNED HELP
          "Disability Sum Insured as % Death Sum Insured" DEBLANK  AUTO-RETURN 
     LD_PTDSI AT ROW 10.19 COL 51.4 COLON-ALIGNED HELP
          "PTD Sickness Sum Insured" NO-LABEL
     SB_DthRate AT ROW 10.19 COL 71.4 COLON-ALIGNED HELP
          "Death Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_DthRate AT ROW 10.19 COL 84.2 COLON-ALIGNED HELP
          "Death Rate/mil" NO-LABEL
     LD_PTDRate AT ROW 10.19 COL 95.6 COLON-ALIGNED HELP
          "PTD Sickness Rate/mil" NO-LABEL
     LD_PPDRate AT ROW 10.19 COL 107 COLON-ALIGNED HELP
          "PPD Sickness Rate/mil" NO-LABEL
     CB_Accident AT ROW 11.33 COL 11.4 COLON-ALIGNED HELP
          "Accident Cover"
     LI_AccPctSI AT ROW 11.33 COL 42 COLON-ALIGNED HELP
          "Accident Sum Insured as % Death Sum Insured" DEBLANK  AUTO-RETURN 
     LD_AccSI AT ROW 11.33 COL 51.4 COLON-ALIGNED HELP
          "Accidental Death Sum Insured" NO-LABEL
     SB_AccRate AT ROW 11.33 COL 71.4 COLON-ALIGNED HELP
          "Accidental Death Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_AccDthRate AT ROW 11.33 COL 84.2 COLON-ALIGNED HELP
          "Accidental Death Rate/mil" NO-LABEL
     LD_AccPTDRate AT ROW 11.33 COL 95.6 COLON-ALIGNED HELP
          "PTD Accident Rate/mil" NO-LABEL
     LD_AccPPDRate AT ROW 11.33 COL 107 COLON-ALIGNED HELP
          "PPD Accident Rate/mil" NO-LABEL
     LD_AccPrem AT ROW 11.33 COL 118.4 COLON-ALIGNED NO-LABEL
     LC_AccClass AT ROW 11.33 COL 136.8 COLON-ALIGNED HELP
          "Accident Occupation Class" NO-LABEL DEBLANK  AUTO-RETURN 
     CB_War AT ROW 12.43 COL 11.4 COLON-ALIGNED HELP
          "Passive War Cover"
     LI_WarPctSI AT ROW 12.43 COL 42 COLON-ALIGNED HELP
          "Passive War Sum Insured as % Death Sum Insured" DEBLANK  AUTO-RETURN 
     LD_WarSI AT ROW 12.43 COL 51.4 COLON-ALIGNED HELP
          "Passive War Sum Insured" NO-LABEL
     SB_WarRate AT ROW 12.43 COL 71.4 COLON-ALIGNED HELP
          "War Death Substandard Rate %" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_WarDthRate AT ROW 12.43 COL 84.2 COLON-ALIGNED HELP
          "War Death Rate/mil" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_WarPTDRate AT ROW 12.43 COL 95.6 COLON-ALIGNED HELP
          "War PTD Rate /mil" NO-LABEL
     LD_WarPPDRate AT ROW 12.43 COL 107 COLON-ALIGNED HELP
          "Weekly Income Rate %" NO-LABEL
     LD_WarPrem AT ROW 12.43 COL 118.4 COLON-ALIGNED NO-LABEL
     LC_LocExposure AT ROW 12.43 COL 138.4 NO-LABEL
     LL_WoPCover AT ROW 13.57 COL 13.4 HELP
          "Apply Waiver of Premium Cover"
     LD_WoPRate AT ROW 13.57 COL 84.2 COLON-ALIGNED HELP
          "War Death Rate/mil" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_WoPPrem AT ROW 13.57 COL 118.4 COLON-ALIGNED NO-LABEL
     LI_NbrErr AT ROW 14.95 COL 71.6 COLON-ALIGNED
     LD_TotalPrem AT ROW 14.95 COL 118.4 COLON-ALIGNED
     LC_Beneficiary AT ROW 16.05 COL 1.4 HELP
          "Enter Beneficiary clause" NO-LABEL
     LC_Message AT ROW 16.14 COL 73.6 NO-LABEL
     B_Done AT ROW 19.76 COL 17.2 HELP
          "Save Policy Record"
     Bn_Reset AT ROW 19.76 COL 49.2 HELP
          "Reset Original Data"
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     B_Help AT ROW 19.76 COL 55.2 HELP
          "Get Help"
     B_Reports AT ROW 19.76 COL 61 HELP
          "Print Components"
     Bn_Cancel AT ROW 19.76 COL 66.8 HELP
          "Close"
     Bn_Validate AT ROW 19.81 COL 1.4 HELP
          "Validate Data and Compute Premium"
     Bn_SpclClause AT ROW 19.81 COL 23.6 HELP
          "Special Clauses"
     "Insured's Status" VIEW-AS TEXT
          SIZE 18.8 BY .67 AT ROW 1.1 COL 131.4
     "Gender:" VIEW-AS TEXT
          SIZE 8.8 BY .95 AT ROW 4.43 COL 75
     RECT-72 AT ROW 7.86 COL 1.6
     "               R a t e s   /  m i l" VIEW-AS TEXT
          SIZE 33.6 BY 1 AT ROW 8.33 COL 86.2
          BGCOLOR 12 FGCOLOR 15 
     "Annual" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 8.67 COL 120.4
     "as %(D)" VIEW-AS TEXT
          SIZE 8.8 BY .71 AT ROW 9.33 COL 44
          FGCOLOR 0 
     "Sum Insured" VIEW-AS TEXT
          SIZE 15.4 BY .71 AT ROW 9.33 COL 53.4
          FGCOLOR 0 
     "Substrd%" VIEW-AS TEXT
          SIZE 11.2 BY .71 AT ROW 9.33 COL 73.8
     "Death" VIEW-AS TEXT
          SIZE 7.6 BY .71 AT ROW 9.33 COL 86.2
          FGCOLOR 0 
     "Coverages" VIEW-AS TEXT
          SIZE 14 BY .67 AT ROW 9.38 COL 13.4
     "PTD" VIEW-AS TEXT
          SIZE 7.2 BY .67 AT ROW 9.38 COL 97.6
     "PPD" VIEW-AS TEXT
          SIZE 6.6 BY .67 AT ROW 9.38 COL 109
     "Net Premium" VIEW-AS TEXT
          SIZE 15.2 BY .67 AT ROW 9.38 COL 120.4
     "Class" VIEW-AS TEXT
          SIZE 6.8 BY .67 AT ROW 9.38 COL 138.8
     "Beneficiary:" VIEW-AS TEXT
          SIZE 13.8 BY .71 AT ROW 15.29 COL 2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.2 BY 20.52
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
         COLUMN             = 2
         ROW                = 2.14
         HEIGHT             = 20.52
         WIDTH              = 154.2
         MAX-HEIGHT         = 23.05
         MAX-WIDTH          = 156.4
         VIRTUAL-HEIGHT     = 23.05
         VIRTUAL-WIDTH      = 156.4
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
                                                                        */
/* SETTINGS FOR BUTTON Bn_Reset IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Reset:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Validate IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Validate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Done IN FRAME MAIN-FRAME
   3                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SMATLA-MAIN".

/* SETTINGS FOR COMBO-BOX CB_Accident IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR COMBO-BOX CB_Death IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR COMBO-BOX CB_War IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Change_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RADIO-SET SMALIFE.InsStatus IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_AccClass IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR EDITOR LC_Beneficiary IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       LC_Beneficiary:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET LC_Gender IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_LifeClass IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LC_Location IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR RADIO-SET LC_LocExposure IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Loc_Code IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR EDITOR LC_Message IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Message:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Profession IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_AccDthRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_AccPPDRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_AccPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_AccPTDRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_AccSI IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_DeathSI IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LD_DthPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_DthRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_InsDOB IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_PPDRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_PTDRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_PTDSI IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TotalPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WarDthRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WarPPDRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WarPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WarPTDRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WarSI IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WoPPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WoPRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_AccPctSI IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LI_Age IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_NbrErr IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_PayTerm IN FRAME MAIN-FRAME
   NO-ENABLE 2 6                                                        */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Prof_Code IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LI_PTDPctSI IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LI_Term IN FRAME MAIN-FRAME
   NO-ENABLE 2 6                                                        */
/* SETTINGS FOR FILL-IN LI_WarPctSI IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR TOGGLE-BOX LL_OverrideRates IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR TOGGLE-BOX LL_WoPCover IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE RECT-72 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SB_AccRate IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN SB_DthRate IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN SB_WarRate IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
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
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Close */
DO:
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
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
           SB_DthRate
           SB_AccRate
           SB_WarRate
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SpclClause
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SpclClause MAIN-WIN
ON CHOOSE OF Bn_SpclClause IN FRAME MAIN-FRAME /* Special Clauses */
DO:
   RUN SpecialClauses.
   IF LC_Action <> "View" THEN
      ASSIGN B_Done:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Validate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Validate MAIN-WIN
ON CHOOSE OF Bn_Validate IN FRAME MAIN-FRAME /* Compute */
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
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Save and Exit */
DO:
   IF P_Action <> "View" THEN DO:
      RUN SaveRecord.
      IF RETURN-VALUE = "ERROR" THEN DO:
         MESSAGE "Couldn't Save Record!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   &IF DEFINED(UIB_is_Running) EQ 0 &THEN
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
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Report */
DO:
   IF GL_Develop THEN RUN PrintRoutine.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Accident
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Accident MAIN-WIN
ON VALUE-CHANGED OF CB_Accident IN FRAME MAIN-FRAME /* Accident */
DO:
   ASSIGN {&SELF-NAME}.
   ASSIGN LI_WORK = LOOKUP(CB_Accident, CB_Accident:LIST-ITEMS)
          LC_DeathCover = STRING(LI_Work - 1,"9").
   IF LI_Work = 1 THEN DO:    /* N/A */
      ASSIGN LI_AccPctSI = 0
             LD_AccSI    = 0
             LI_AccPctSI:SENSITIVE = no
             LC_AccClass:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN LD_AccSI    = MINIMUM(ROUND(LD_DeathSI * LI_AccPctSI / 100, 0),
                                   {&ACC-MAX-SIAMT})
             LI_AccPctSI:SENSITIVE = yes
             LC_AccClass:SENSITIVE = LL_GetAccClass OR
                         (LC_AccClass:SCREEN-VALUE = "").
   END.
   SB_AccRate:SENSITIVE = LL_OverrideRates AND (LD_AccSI > 0).
   DISPLAY LI_AccPctSI LD_AccSI
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Death
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Death MAIN-WIN
ON VALUE-CHANGED OF CB_Death IN FRAME MAIN-FRAME /* Death */
DO:
   ASSIGN {&SELF-NAME}.
   ASSIGN LI_WORK = LOOKUP(CB_Death, CB_Death:LIST-ITEMS)
          LC_DeathCover = STRING(LI_Work,"9").
   IF LI_Work = 1 THEN DO:    /* Death Only */
      ASSIGN LI_PTDPctSI = 0
             LD_PTDSI    = 0
             LI_PTDPctSI:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN LD_PTDSI    = ROUND(LD_DeathSI * LI_PTDPctSI / 100, 0)
             LI_PTDPctSI:SENSITIVE = yes.
   END.
   DISPLAY LI_PTDPctSI LD_PTDSI
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_War
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_War MAIN-WIN
ON VALUE-CHANGED OF CB_War IN FRAME MAIN-FRAME /* P/War */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_War, CB_War:LIST-ITEMS)
          LC_DeathCover = STRING(LI_Work - 1,"9").
   IF LI_Work = 1 THEN DO:    /* N/A */
      ASSIGN LI_WarPctSI = 0
             LD_WarSI    = 0
             LI_WarPctSI:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN LD_WarSI    = MINIMUM(ROUND(LD_DeathSI * LI_WarPctSI / 100, 0),
                                   {&PWAR-MAX-SIAMT})
             LI_WarPctSI:SENSITIVE = yes.
   END.
   SB_WarRate:SENSITIVE = LL_OverrideRates AND (LD_WarSI > 0).
   DISPLAY LI_WarPctSI LD_WarSI
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMALIFE.InsStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMALIFE.InsStatus MAIN-WIN
ON VALUE-CHANGED OF SMALIFE.InsStatus IN FRAME MAIN-FRAME /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_AccClass
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AccClass MAIN-WIN
ON LEAVE OF LC_AccClass IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF INDEX("1234",LC_AccClass) = 0 THEN DO:
      RUN InvalidMsg ("Invalid Occupation Class!").
   END.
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


&Scoped-define SELF-NAME LC_Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Gender MAIN-WIN
ON VALUE-CHANGED OF LC_Gender IN FRAME MAIN-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_LifeClass
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LifeClass MAIN-WIN
ON LEAVE OF LC_LifeClass IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF INDEX("1234",LC_LifeClass) = 0 THEN DO:
      RUN InvalidMsg ("Invalid Occupation Class!").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_LocExposure
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LocExposure MAIN-WIN
ON VALUE-CHANGED OF LC_LocExposure IN FRAME MAIN-FRAME
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Loc_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Loc_Code MAIN-WIN
ON HELP OF LC_Loc_Code IN FRAME MAIN-FRAME /* Resident of */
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
ON LEAVE OF LC_Loc_Code IN FRAME MAIN-FRAME /* Resident of */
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
            LC_LocExposure:SCREEN-VALUE = "".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_DeathSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DeathSI MAIN-WIN
ON LEAVE OF LD_DeathSI IN FRAME MAIN-FRAME /* Death Sum Insured (D) */
DO:
   ASSIGN {&SELF-NAME}.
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
          SMALIFE.InsDOB = LD_InsDOB.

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


&Scoped-define SELF-NAME LI_AccPctSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccPctSI MAIN-WIN
ON LEAVE OF LI_AccPctSI IN FRAME MAIN-FRAME /* Acc. SI */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= 0 OR
      {&SELF-NAME} > {&ACC-MAX-SIPCT} THEN DO:
      RUN InvalidMsg ("Invalid Accident % of Death SI - Range: 0 < Pct <= " +
                      TRIM(STRING({&ACC-MAX-SIPCT},">>9 %"))).
   END.
   ASSIGN LD_AccSI = MINIMUM(ROUND(LD_DeathSI * LI_AccPctSI / 100, 0),
                             {&ACC-MAX-SIAMT}).
   DISPLAY LD_AccSI
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PayTerm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PayTerm MAIN-WIN
ON LEAVE OF LI_PayTerm IN FRAME MAIN-FRAME /* Payment Term in years */
DO:
   ASSIGN LI_Term
          {&SELF-NAME}.
   IF {&SELF-NAME} = 0 OR
      {&SELF-NAME} > LI_Term THEN DO:
      RUN InvalidMsg ("Invalid Payment Duration.").
   END.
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
        ASSIGN LC_Profession:SCREEN-VALUE = PROFESSION.Prof_Desc
               LL_ProfWar = PROFESSION.WarExcl.
        IF INDEX("1234", PROFESSION.LifeKtg) > 0 THEN
           ASSIGN LC_LifeClass:SENSITIVE = no
                  LC_LifeClass = PROFESSION.LifeKtg
                  LC_LifeClass:SCREEN-VALUE = LC_LifeClass.
        ELSE
           ASSIGN LC_AccClass:SENSITIVE = yes.

        IF INDEX("1234", PROFESSION.AccKtg) > 0 THEN
           ASSIGN LC_AccClass:SENSITIVE = no
                  LC_AccClass = PROFESSION.AccKtg
                  LC_AccClass:SCREEN-VALUE = LC_AccClass
                  LL_GetAccClass = no.
        ELSE
           ASSIGN LC_AccClass:SENSITIVE = (CB_Accident:SCREEN-VALUE <> "N/A")
                  LL_GetAccClass = yes.
     END.
     ELSE DO:
        APPLY "HELP" TO {&SELF-NAME}.
        RETURN NO-APPLY.
     END.
  END.
  ELSE DO:
     ASSIGN LC_Profession:SCREEN-VALUE = "** Unknown **"
            LC_AccClass:SENSITIVE  = (CB_Accident:SCREEN-VALUE <> "N/A")
            LC_LifeClass:SENSITIVE = yes.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PTDPctSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PTDPctSI MAIN-WIN
ON LEAVE OF LI_PTDPctSI IN FRAME MAIN-FRAME /* Dis. SI */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= 0 THEN DO:
      RUN InvalidMsg ("Invalid PTD % of Death Sum Insured").
   END.
   ASSIGN LD_PTDSI = ROUND(LD_DeathSI * LI_PTDPctSI / 100, 0).
   DISPLAY LD_PTDSI
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Term
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Term MAIN-WIN
ON LEAVE OF LI_Term IN FRAME MAIN-FRAME /* Policy Term in years */
DO:
   ASSIGN {&SELF-NAME}.
          LD_Expiry = DATE(MONTH(POLCOM.Inception), DAY(POLCOM.Inception),
                           YEAR(POLCOM.Inception) + {&SELF-NAME}).
   DISPLAY LD_Expiry
      WITH FRAME MAIN-FRAME.
   IF {&VAR-PAYMENT-PERIOD} <> "Y" THEN DO:
      ASSIGN LI_PayTerm = {&SELF-NAME}.
      DISPLAY LI_PayTerm
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_WarPctSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_WarPctSI MAIN-WIN
ON LEAVE OF LI_WarPctSI IN FRAME MAIN-FRAME /* War SI */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= 0 OR
      {&SELF-NAME} > {&PWAR-MAX-SIPCT} THEN DO:
      RUN InvalidMsg ("Invalid P/war % of Death SI - Range: 0 < Pct <= " +
                      TRIM(STRING({&PWAR-MAX-SIPCT},">>9 %"))).
   END.
   ASSIGN LD_WarSI = MINIMUM(ROUND(LD_DeathSI * LI_WarPctSI / 100, 0),
                             {&PWAR-MAX-SIAMT}).
   DISPLAY LD_WarSI
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_OverrideRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_OverrideRates MAIN-WIN
ON VALUE-CHANGED OF LL_OverrideRates IN FRAME MAIN-FRAME /* Substandard */
DO:
   ASSIGN {&SELF-NAME}
           SB_DthRate:SENSITIVE = LL_OverrideRates
           SB_AccRate:SENSITIVE = LL_OverrideRates AND (LD_AccSI > 0)
           SB_WarRate:SENSITIVE = LL_OverrideRates AND (LD_WarSI > 0).
   IF NOT LL_OverrideRates THEN
      ASSIGN SB_DthRate = 0
             SB_AccRate = 0
             SB_WarRate = 0.

   DISPLAY SB_DthRate
           SB_AccRate
           SB_WarRate
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_WoPCover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_WoPCover MAIN-WIN
ON VALUE-CHANGED OF LL_WoPCover IN FRAME MAIN-FRAME /* Waiver of Premium */
DO:
   ASSIGN {&SELF-NAME}.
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


&Scoped-define SELF-NAME SB_AccRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_AccRate MAIN-WIN
ON LEAVE OF SB_AccRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SB_DthRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_DthRate MAIN-WIN
ON LEAVE OF SB_DthRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SB_WarRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SB_WarRate MAIN-WIN
ON LEAVE OF SB_WarRate IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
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
       LC_Beneficiary = XLC_Beneficiary
       LI_Insured     = POLCOM.InsPIN.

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
ON ENTRY OF LI_Term,    LI_Prof_Code, LC_LifeClass, LC_Loc_Code, LL_OverrideRates, 
            LD_DeathSI, CB_Death,     LI_PTDPctSI,   SB_DthRate,  CB_Accident,
            LI_AccPctSI,SB_AccRate,   CB_War,        LI_WarPctSI, SB_WarRate, 
            LL_WoPCover,LC_AccClass,  LI_PayTerm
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
DEF VAR LD_LifeLoading AS DEC   NO-UNDO.
DEF VAR LD_AccLoading AS DEC   NO-UNDO.
DEF VAR LD_WarLoading AS DEC   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Error = no
          B_Done:SENSITIVE = no.
   RUN GetItemValue ("B01", LC_LifeClass,   OUTPUT LD_LifeClass, INPUT-OUTPUT LL_Error).
   RUN GetItemValue ("H01", LC_AccClass,    OUTPUT LD_AccClass,  INPUT-OUTPUT LL_Error).
   RUN GetItemValue ("G01", LC_LocExposure, OUTPUT LD_WarClass,  INPUT-OUTPUT LL_Error).

   ASSIGN LD_LifeLoading = (1 + (LD_LifeClass / 100))
          LD_AccLoading  = (1 + (LD_AccClass  / 100))
          LD_WarLoading  = (1 + (LD_WarClass  / 100)).

   /* D E A T H   PREMIUM */
   RUN lib\GetQxRat.p ("1", {&DEATH-QX-TABLE}, LI_Age, LC_Gender, LI_Term,
                        OUTPUT LD_DthRate).
   IF LD_DthRate = 0 THEN
      RUN SetMessage ("Death Rate is NIL!").

   ASSIGN LD_DthRate = ROUND(LD_DthRate * LD_LifeLoading, 3)
          LD_PTDRate = 0
          LD_PPDRate = 0.
   IF LC_DeathCover > "1" THEN DO:
      IF {&PTD-COVER-IS} = "2" THEN DO:
         RUN lib\GetQxRat.p ("2", {&PTD-QX-TABLE}, LI_Age, LC_Gender, LI_Term,
                              OUTPUT LD_PTDRate).
         ASSIGN LD_PTDRate = ROUND(LD_PTDRate * LD_LifeLoading, 3).
         IF LD_PTDRate = 0 THEN 
            RUN SetMessage ("PTD Sickness Rate is NIL!").
      END.
      ELSE DO:
         ASSIGN LD_PTDRate = MAXIMUM(ROUND(LD_DthRate * ({&PTD-PCT-DEATH} / 100), 3),
                                     {&MIN-PTD-RATE}).
      END.
      IF LC_DeathCover = "3" THEN DO:
         IF {&PPD-COVER-IS} = "2" THEN DO:
            RUN lib\GetQxRat.p ("2", {&PPD-QX-TABLE}, LI_Age, LC_Gender, LI_Term,
                                 OUTPUT LD_PPDRate).
            ASSIGN LD_PPDRate = ROUND(LD_PPDRate * LD_LifeLoading, 3).
            IF LD_PTDRate = 0 THEN 
               RUN SetMessage ("PPD Sickness Rate is NIL!").
         END.
         ELSE DO:
            ASSIGN LD_PPDRate = MAXIMUM(ROUND(LD_DthRate * ({&PPD-PCT-DEATH} / 100), 3),
                                       {&MIN-PPD-RATE}).
         END.
      END.
   END.
   ELSE DO:
      ASSIGN LD_PTDRate  = 0
             LI_PTDPctSI = 0
             LD_PTDSI    = 0
             LD_PPDRate  = 0.
   END.   
   ASSIGN LD_DthPrem = ROUND(LD_DeathSI * (LD_DthRate * (1 + SB_DthRate / 100) / 1000), 0) +
                       ROUND(LD_PTDSI   * (LD_PTDRate * (1 + SB_DthRate / 100) / 1000), 0) +
                       ROUND(LD_PTDSI   * (LD_PPDRate * (1 + SB_DthRate / 100) / 1000), 0).

   /* ACCIDENT PREMIUM */
   ASSIGN LD_AccDthRate = 0
          LD_AccPTDRate = 0
          LD_AccPPDRate = 0
          LD_AccPrem    = 0.
   
   IF LC_AccCover > "0" AND 
      LI_Age <= {&ACC-MAX-AGE} THEN DO:
      ASSIGN LD_AccDthRate = ROUND({&ACC-RATE} * LD_AccLoading, 3).
      IF LC_AccCover > "1" THEN DO:
         ASSIGN LD_AccPTDRate = ROUND({&ACC-PTD-RATE} * LD_AccLoading, 3).
         IF LC_AccCover > "2" THEN
            ASSIGN LD_AccPPDRate = ROUND({&ACC-PPD-RATE} * LD_AccLoading, 3).
      END.
      ASSIGN LD_AccPrem = ROUND(LD_AccSI * (LD_AccDthRate * (1 + SB_AccRate / 100) / 1000), 0) +
                          ROUND(LD_AccSI * (LD_AccPTDRate * (1 + SB_AccRate / 100) / 1000), 0) +
                          ROUND(LD_AccSI * (LD_AccPPDRate * (1 + SB_AccRate / 100) / 1000), 0).
   END.

   /* PASSIVE WAR PREMIUM */
   ASSIGN LD_WarDthRate = 0
          LD_WarPTDRate = 0
          LD_WarPPDRate = 0
          LD_WarPrem    = 0.
   
   IF LC_WarCover > "0" AND 
      LI_Age <= {&PWAR-MAX-AGE} THEN DO:
      ASSIGN LD_WarDthRate = ROUND({&PWAR-RATE} * LD_WarLoading, 3).
      IF LC_WarCover > "1" THEN DO:
         ASSIGN LD_WarPTDRate = ROUND({&PWAR-PTD-RATE} * LD_WarLoading, 3).
         IF LC_WarCover > "2" THEN
            ASSIGN LD_WarPPDRate = ROUND({&PWAR-PPD-RATE} * LD_WarLoading, 3).
      END.
      ASSIGN LD_WarPrem = ROUND(LD_WarSI * (LD_WarDthRate * (1 + SB_WarRate / 100) / 1000), 0) +
                          ROUND(LD_WarSI * (LD_WarPTDRate * (1 + SB_WarRate / 100) / 1000), 0) +
                          ROUND(LD_WarSI * (LD_WarPPDRate * (1 + SB_WarRate / 100) / 1000), 0).
   END.

   /* WAIVER OF PREMIUM */
   ASSIGN LD_WoPRate = 0
          LD_WoPPrem = 0.
   
   IF LL_WoPCover THEN DO:
      IF {&WOP-COVER} = "3" THEN
         ASSIGN LD_WoPRate = {&WOP-RATE}.
      ELSE
         ASSIGN LD_WoPRate = MAXIMUM(ROUND(LD_DthRate * ({&WOP-PCT-DEATH} / 100), 3),
                                     {&WOP-MIN-RATE}).
      ASSIGN LD_WoPPrem = ROUND(LD_DeathSI * LD_WoPRate / 1000, 0).
   END.

   ASSIGN LD_TotalPrem = LD_DthPrem + LD_AccPrem + LD_WarPrem + LD_WoPPrem.
   
   DISPLAY LD_DthRate 
           LD_PTDSI                     LD_PTDRate      LD_PPDRate    LD_DthPrem
           LD_AccSI    LD_AccDthRate    LD_AccPTDRate   LD_AccPPDRate LD_AccPrem
           LD_WarSI    LD_WarDthRate    LD_WarPTDRate   LD_WarPPDRate LD_WarPrem
                       LD_WoPRate                                     LD_WoPPrem
           LD_TotalPrem.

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
  CREATE SMALIFE.
  ASSIGN SMALIFE.Pol_SerNo   = POLCOM.Pol_SerNo
         SMALIFE.PIN         = POLCOM.InsPIN
         LI_Day              = (IF PERSONS.DOB_Day   = 0 THEN 1 ELSE PERSONS.DOB_Day)
         LI_Month            = (IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month)
         SMALIFE.InsDOB      = (IF LL_Offer THEN ? ELSE DATE(LI_Month, LI_Day, PERSONS.DOB_Year))
         SMALIFE.Prof_Code   = PERSONS.Prof_Code
         SMALIFE.Gender      = PERSONS.Gender
         LC_Gender           = PERSONS.Gender
         SMALIFE.SMA_No      = 1
         SMALIFE.Inception   = POLCOM.Inception
         SMALIFE.PolTerm     = 1
         SMALIFE.PayTerm     = 1
         SMALIFE.Expiry      = POLCOM.Expiry
         SMALIFE.InsStatus   = "N"
         SMALIFE.AccCover    = "0"
         SMALIFE.DeathCover  = "1"
         SMALIFE.Loc_Code    = ""
         SMALIFE.LifeClass   = ""
         SMALIFE.AccClass    = ""
         SMALIFE.UWNotes     = ""
         SMALIFE.UWReq       = ""
         SMALIFE.WarCover    = "0"
         SMALIFE.WoPCover    = no
         SMALIFE.Substandard = no.

  IF LI_ColAdr = 0 THEN LI_ColAdr = 1.
  FIND FIRST ADDRESS WHERE ADDRESS.PIN = POLCOM.InsPIN 
                       AND ADDRESS.Adr_Seq = LI_ColAdr NO-LOCK NO-ERROR.
  IF AVAILABLE ADDRESS THEN DO:
     FIND LOCATION WHERE LOCATION.Loc_Code = ADDRESS.Loc_Code NO-LOCK NO-ERROR.
     IF AVAILABLE LOCATION THEN
        ASSIGN SMALIFE.Loc_Code    = ADDRESS.Loc_Code
               SMALIFE.WarExposure = LOCATION.WarRisk.
  END.

  /* Get Insured's  Accumulation exclusing current Policy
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
    IF P_Action <> "View" AND
       SMALIFE.InsDOB = ? THEN DO:
       ASSIGN LI_Day          = (IF PERSONS.DOB_Day   = 0 THEN 1 ELSE PERSONS.DOB_Day)
              LI_Month        = (IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month)
              SMALIFE.InsDOB  = (IF LL_Offer THEN SMALIFE.InsDOB ELSE DATE(LI_Month, LI_Day, PERSONS.DOB_Year))
              SMALIFE.Prof_Code = (IF SMALIFE.Prof_Code = 0 
                                    THEN PERSONS.Prof_Code
                                    ELSE SMALIFE.Prof_Code).
    END.
    ELSE DO:
       ASSIGN Bn_Cancel:TOOLTIP = "Done"
              B_Done:VISIBLE = no.
    END.
    ASSIGN LC_Beneficiary     = XLC_Beneficiary
           LC_Message         = XLC_Message
           LI_NbrErr          = SMALIFE.NbrErr
           LL_OverrideRates   = SMALIFE.Substandard
           LD_AccPrem         = SMALIFE.AccPrem 
           LD_InsDOB          = SMALIFE.InsDOB
           LI_Term            = SMALIFE.PolTerm
           LC_Gender          = SMALIFE.Gender
           LD_Inception       = SMALIFE.Inception
           LD_Expiry          = SMALIFE.Expiry
           LI_PayTerm         = SMALIFE.PayTerm
           LD_DeathSI         = SMALIFE.DeathSI
           LD_DthRate         = SMALIFE.DthRate
           LD_PTDRate         = SMALIFE.PTDRate
           LD_PPDRate         = SMALIFE.PPDRate
           LD_DthPrem         = SMALIFE.DeathPrem
           LI_PTDPctSI        = SMALIFE.PTDPctSI 
           LL_WoPCover        = SMALIFE.WoPCover 
           LD_WoPPrem         = SMALIFE.WoPPrem 
           LD_WoPRate         = SMALIFE.WoPRate
           LC_Loc_Code        = SMALIFE.Loc_Code 
           LC_LocExposure     = SMALIFE.WarExposure
           LC_LifeClass       = SMALIFE.LifeClass 
           LC_AccClass        = SMALIFE.AccClass 
           LI_Prof_Code       = SMALIFE.Prof_Code 
           LD_TotalPrem       = SMALIFE.TotalPrem 
           LD_WarDthRate      = SMALIFE.WarDthRate 
           LD_WarPrem         = SMALIFE.WarPrem 
           LI_WarPctSI        = SMALIFE.WarPctSI 
           LD_WarPTDRate      = SMALIFE.WarPTDRate 
           LD_WarPPDRate      = SMALIFE.WarPPDRate 
           LD_WarSI           = SMALIFE.WarSI
           LD_AccDthRate      = SMALIFE.AccDthRate 
           LD_AccPrem         = SMALIFE.AccPrem 
           LI_AccPctSI        = SMALIFE.AccPctSI 
           LD_AccPTDRate      = SMALIFE.AccPTDRate 
           LD_AccPPDRate      = SMALIFE.AccPPDRate 
           LD_AccSI           = SMALIFE.AccSI
           SB_DthRate         = SMALIFE.SBDthRate
           SB_AccRate         = SMALIFE.SBAccRate
           SB_WarRate         = SMALIFE.SBWarRate
           LC_DeathCover = SMALIFE.DeathCover
           LI_Work       = INDEX("123",   SMALIFE.DeathCover)
           CB_Death      = ENTRY(LI_Work, CB_Death:LIST-ITEMS)
           LC_AccCover   = SMALIFE.AccCover
           LI_Work       = INDEX("0123",  SMALIFE.AccCover)
           CB_Accident   = ENTRY(LI_Work, CB_Accident:LIST-ITEMS)
           LC_WarCover   = SMALIFE.WarCover
           LI_Work       = INDEX("0123",  SMALIFE.WarCover)
           CB_War        = ENTRY(LI_Work, CB_War:LIST-ITEMS)
           LD_PTDSI = ROUND(LD_DeathSI * LI_PTDPctSI / 100, 0).

    FIND PROFESSION WHERE PROFESSION.Prof_Code = LI_Prof_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PROFESSION THEN
       ASSIGN LL_ProfWar    = yes
              LC_Profession = "** Unknown **".
    ELSE
       ASSIGN LL_ProfWar    = PROFESSION.WarExcl
              LC_Profession = PROFESSION.Prof_Desc.

    RUN lib\GetLoc.p  (LC_Loc_Code,  no, OUTPUT LC_Location).
    IF RETURN-VALUE = "ERROR" THEN LC_Location = "** Unknown **".
    DISABLE {&LIST-1}.
    DISPLAY {&LIST-1}
            SB_DthRate    
            SB_WarRate    
            SB_AccRate
            {&LIST-2}.

    ASSIGN LC_Message:SENSITIVE = yes.
    
    IF P_Action = "View" OR
       (LL_OverrideRates AND NOT LL_3UWMember) THEN DO:
       ASSIGN B_Done:Label = "Done"
              LL_OverrideRates:SENSITIVE = no
              LC_Beneficiary:SENSITIVE   = yes
              LC_Beneficiary:READ-ONLY   = yes.
       IF P_Action <> "View" THEN DO:
          RUN InvalidMsg ("You may Not Edit This Risk, since" + CRLF +
                          "it is a Substandard Case.").
          DISABLE {&LIST-2}.
       END.
       RETURN.
    END.
    
    DISPLAY {&LIST-3}.
    ENABLE  {&LIST-3}.
    ASSIGN B_Done:Label = "Save"
           B_Done:SENSITIVE = no
           LL_OverrideRates:SENSITIVE = LL_3UWMember.

    ASSIGN LI_NbrErr:LABEL = (IF LL_3UWMember THEN "Warnings" ELSE "Errors").
    
    RUN SetWidgets.
    IF LL_Offer THEN DO:
       ENABLE LD_InsDOB  WITH FRAME MAIN-FRAME.
       DISPLAY LD_InsDOB WITH FRAME MAIN-FRAME.
       APPLY "ENTRY" TO LD_InsDOB.
    END.
    ELSE DO:
       APPLY "ENTRY" TO LI_Term.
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
  DISPLAY LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName LD_Inception 
          LD_InsDOB LI_Age LC_Gender LD_Expiry LI_Term LI_Prof_Code 
          LC_Profession LI_PayTerm LC_Loc_Code LC_Location LC_CurDesc LD_DeathSI 
          LL_OverrideRates LD_DthPrem LC_LifeClass CB_Death LI_PTDPctSI LD_PTDSI 
          SB_DthRate LD_DthRate LD_PTDRate LD_PPDRate CB_Accident LI_AccPctSI 
          LD_AccSI SB_AccRate LD_AccDthRate LD_AccPTDRate LD_AccPPDRate 
          LD_AccPrem LC_AccClass CB_War LI_WarPctSI LD_WarSI SB_WarRate 
          LD_WarDthRate LD_WarPTDRate LD_WarPPDRate LD_WarPrem LC_LocExposure 
          LL_WoPCover LD_WoPRate LD_WoPPrem LI_NbrErr LD_TotalPrem 
          LC_Beneficiary LC_Message 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product 
          POLCOM.Proposal POLCOM.OldSystem POLCOM.Change_Date 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SMALIFE THEN 
    DISPLAY SMALIFE.InsStatus 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type SMALIFE.InsStatus POLCOM.OldSystem LI_Prof_Code 
         LC_Loc_Code LD_DeathSI LL_OverrideRates LC_LifeClass CB_Death 
         LI_PTDPctSI CB_Accident LI_AccPctSI LC_AccClass CB_War LI_WarPctSI 
         LC_LocExposure LL_WoPCover LC_Beneficiary LC_Message B_Done B_Help 
         B_Reports Bn_Cancel Bn_SpclClause 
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
DO WITH FRAME MAIN-FRAME:
    RUN GetParChar ("ACY",   OUTPUT {&BASIC-CY}      ).
    RUN GetParChar ("AQX1",  OUTPUT {&DEATH-QX-TABLE}).
    RUN GetParChar ("AQXPD", OUTPUT {&VAR-PAYMENT-PERIOD}).
    RUN GetParChar ("BPTD",  OUTPUT {&PTD-COVER-IS}).
    RUN GetParChar ("BPTD1", OUTPUT {&PTD-QX-TABLE}).
    RUN GetParDec  ("BPTD2", OUTPUT {&PTD-PCT-DEATH}).
    RUN GetParDec  ("BPTD3", OUTPUT {&MIN-PTD-RATE}).
    RUN GetParDec  ("BPTD4", OUTPUT {&PTD-MAX-AGE}).
    RUN GetParChar ("CPPD",  OUTPUT {&PPD-COVER-IS}).
    RUN GetParChar ("CPPD1", OUTPUT {&PPD-QX-TABLE}).
    RUN GetParDec  ("CPPD2", OUTPUT {&PPD-PCT-DEATH}).
    RUN GetParDec  ("CPPD3", OUTPUT {&MIN-PPD-RATE}).
    RUN GetParChar ("EWOP",  OUTPUT {&WOP-COVER}).
    RUN GetParDec  ("EWOP1", OUTPUT {&WOP-PCT-DEATH}).
    RUN GetParDec  ("EWOP2", OUTPUT {&WOP-MIN-RATE}).
    RUN GetParDec  ("EWOP3", OUTPUT {&WOP-RATE}).
    RUN GetParChar ("GPWR",  OUTPUT {&PWAR-COVER}).
    RUN GetParDec  ("GPWR1", OUTPUT {&PWAR-RATE}).
    RUN GetParChar ("GPWR2", OUTPUT {&PWAR-PTD-COVER}).
    RUN GetParDec  ("GPWR3", OUTPUT {&PWAR-PTD-RATE}).
    RUN GetParChar ("GPWR5", OUTPUT {&PWAR-PPD-COVER}).
    RUN GetParDec  ("GPWR6", OUTPUT {&PWAR-PPD-RATE}).
    RUN GetParDec  ("GPWR7", OUTPUT {&PWAR-MAX-AGE}).
    RUN GetParDec  ("GPWR8", OUTPUT {&PWAR-MAX-SIPCT}).
    RUN GetParDec  ("GPWR9", OUTPUT {&PWAR-MAX-SIAMT}).
    RUN GetParChar ("HPA",   OUTPUT {&ACC-COVER}).
    RUN GetParDec  ("HPA1",  OUTPUT {&ACC-RATE}).
    RUN GetParChar ("HPA2",  OUTPUT {&ACC-PTD-COVER}).
    RUN GetParDec  ("HPA3",  OUTPUT {&ACC-PTD-RATE}).
    RUN GetParChar ("HPA4",  OUTPUT {&ACC-PPD-COVER}).
    RUN GetParDec  ("HPA5",  OUTPUT {&ACC-PPD-RATE}).
    RUN GetParDec  ("HPA7",  OUTPUT {&ACC-MAX-AGE}).
    RUN GetParDec  ("HPA8",  OUTPUT {&ACC-MAX-SIPCT}).
    RUN GetParDec  ("HPA9",  OUTPUT {&ACC-MAX-SIAMT}).
    
    /***
    MESSAGE "BEFORE CONVERSION" SKIP(2)
            "Limit C/Y Rate:"  XLD_LimCurRate SKIP
            "Policy C/Y Rate:" XLD_PolCurRate SKIP
            "War Max.SI:"      {&PWAR-MAX-SIAMT} SKIP
            "Acc. Max.SI:"     {&ACC-MAX-SIAMT} SKIP.
    ***/
    /***** Define Limits in Policy C/Y *****/
    ASSIGN {&PWAR-MAX-SIAMT} = ROUND({&PWAR-MAX-SIAMT} * {&TO-POLICY-RATE}, 0)
           {&ACC-MAX-SIAMT}  = ROUND({&ACC-MAX-SIAMT}  * {&TO-POLICY-RATE}, 0).
    /***
    MESSAGE "AFTER CONVERSION" SKIP(2)
            "Limit C/Y Rate:"  XLD_LimCurRate SKIP
            "Policy C/Y Rate:" XLD_PolCurRate SKIP
            "War Max.SI:"      {&PWAR-MAX-SIAMT} SKIP
            "Acc. Max.SI:"     {&ACC-MAX-SIAMT} SKIP.
    ***/
   ASSIGN CB_Death:LIST-ITEMS = "Death Only".
   IF {&PTD-COVER-IS} > "1" THEN DO:
      IF {&PPD-COVER-IS} > "1" THEN 
         ASSIGN CB_Death:LIST-ITEMS = "Death Only,Death+PTD,Death+PTD+PPD".
      ELSE
         ASSIGN CB_Death:LIST-ITEMS = "Death Only,Death+PTD".
   END.

   ASSIGN CB_Accident:LIST-ITEMS = "N/A".
   IF {&ACC-COVER} = "Y" THEN DO:
      ASSIGN CB_Accident:LIST-ITEMS = "N/A,Death Only".
      IF {&ACC-PTD-COVER} = "Y" THEN DO:
         ASSIGN CB_Accident:LIST-ITEMS = "N/A,Death Only,Death+PTD".
         IF {&ACC-PPD-COVER} = "Y" THEN
            ASSIGN CB_Accident:LIST-ITEMS = "N/A,Death Only,Death+PTD,Death+PTD+PPD".
      END.
   END.
   
   ASSIGN CB_War:LIST-ITEMS = "N/A".
   IF {&PWAR-COVER} = "Y" THEN DO:
      ASSIGN CB_War:LIST-ITEMS = "N/A,Death Only".
      IF {&PWAR-PTD-COVER} = "Y" THEN DO:
         ASSIGN CB_War:LIST-ITEMS = "N/A,Death Only,Death+PTD".
         IF {&PWAR-PPD-COVER} = "Y" THEN
            ASSIGN CB_War:LIST-ITEMS = "N/A,Death Only,Death+PTD,Death+PTD+PPD".
      END.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseWindow MAIN-WIN 
PROCEDURE InitialiseWindow :
/* -----------------------------------------------------------
  Purpose:     
  ParChars:  <none>
------------------------------------------------------------- */
DEF VAR LI_Month     AS INT      NO-UNDO.
DEF VAR LI_Day       AS INT      NO-UNDO.
IF POLCOM.InsPIN <> LI_PIN THEN DO:
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Insured PIN " + TRIM(STRING(POLCOM.InsPIN, ">>>>>>>9")) + " Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.

 DO WITH FRAME MAIN-FRAME:
   &IF DEFINED(UIB_is_Running) NE 0 &THEN
    HIDE FRAME DEBUG-FRAME.
   &ENDIF
    IF P_Action = "Edit" THEN DO:
       ASSIGN SMALIFE.Inception = POLCOM.Inception.
       IF NOT XLL_Amendment AND
          NOT XLL_Renewal   AND
          NOT LL_Offer THEN
          ASSIGN LI_Day   = (IF PERSONS.DOB_Day   = 0 THEN 1 ELSE PERSONS.DOB_Day)
                 LI_Month = (IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month)
                 SMALIFE.InsDOB = (IF LL_Offer THEN SMALIFE.InsDOB ELSE DATE(LI_Month, LI_Day, PERSONS.DOB_Year))
                 SMALIFE.Prof_Code   = PERSONS.Prof_Code
                 SMALIFE.Gender      = PERSONS.Gender
                 LC_Gender           = PERSONS.Gender.
    END.

    IF SMALIFE.InsDOB <> ? THEN DO:
       RUN lib\Get-Age.p (SMALIFE.InsDOB, POLCOM.Inception, PRODUCT.AgeMode,
                          OUTPUT LI_Age).
    END.
END.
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
   LC_Program = GetProgram("insur\Prod\TLAPrint.p", GL_Develop).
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
DEF VAR LD_SI       AS DEC     NO-UNDO.

DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   ASSIGN XLC_Message           = LC_Message
          XLC_Beneficiary       = LC_Beneficiary
          SMALIFE.NbrErr        = LI_NbrErr
          SMALIFE.Substandard   = LL_OverrideRates
          SMALIFE.AccPrem       = LD_AccPrem
          SMALIFE.InsDOB        = LD_InsDOB
          SMALIFE.PolTerm       = LI_Term
          SMALIFE.Inception     = LD_Inception 
          SMALIFE.Expiry        = LD_Expiry
          SMALIFE.PayTerm       = LI_PayTerm
          SMALIFE.DeathSI       = LD_DeathSI
          SMALIFE.DthRate       = LD_DthRate
          SMALIFE.PTDRate       = LD_PTDRate
          SMALIFE.PPDRate       = LD_PPDRate
          SMALIFE.DeathPrem     = LD_DthPrem
          SMALIFE.PTDPctSI      = LI_PTDPctSI
          SMALIFE.WoPCover      = LL_WoPCover
          SMALIFE.WoPPrem       = LD_WoPPrem
          SMALIFE.WoPRate       = LD_WoPRate
          SMALIFE.Loc_Code      = LC_Loc_Code
          SMALIFE.WarExposure   = LC_LocExposure
          SMALIFE.LifeClass     = LC_LifeClass
          SMALIFE.AccClass      = LC_AccClass
          SMALIFE.Prof_Code     = LI_Prof_Code
          SMALIFE.TotalPrem     = LD_TotalPrem
          SMALIFE.WarDthRate    = LD_WarDthRate
          SMALIFE.WarPrem       = LD_WarPrem
          SMALIFE.WarPctSI      = LI_WarPctSI
          SMALIFE.WarPTDRate    = LD_WarPTDRate
          SMALIFE.WarPPDRate    = LD_WarPPDRate
          SMALIFE.WarSI         = LD_WarSI
          SMALIFE.AccDthRate    = LD_AccDthRate
          SMALIFE.AccPrem       = LD_AccPrem
          SMALIFE.AccPctSI      = LI_AccPctSI
          SMALIFE.AccPTDRate    = LD_AccPTDRate
          SMALIFE.AccPPDRate    = LD_AccPPDRate
          SMALIFE.AccSI         = LD_AccSI
          SMALIFE.SBDthRate     = SB_DthRate
          SMALIFE.SBAccRate     = SB_AccRate
          SMALIFE.SBWarRate     = SB_WarRate
          SMALIFE.DeathCover    = SUBSTR("123", LOOKUP(CB_Death,    CB_Death:LIST-ITEMS),    1)
          SMALIFE.AccCover      = SUBSTR("0123",LOOKUP(CB_Accident, CB_Accident:LIST-ITEMS), 1)
          SMALIFE.WarCover      = SUBSTR("0123",LOOKUP(CB_War,      CB_War:LIST-ITEMS),      1)
          /* Update POLICY EXPIRY Date */
          POLCOM.Expiry         = LD_Expiry
          POLCOM.Change_Date    = (IF LD_ChangeDate >= LD_Expiry 
                                      THEN ? ELSE LD_ChangeDate).

   /* Update TEMPSTR Records:
         CVR-DEATH        "Z01"
         CVR-DEATH-PTD    "Z02"
         CVR-DEATH-PPD    "Z03"
         CVR-ACC          "Z04"
         CVR-ACC-PTD      "Z05"
         CVR-ACC-PPD      "Z06"
         CVR-WAR          "Z07"
         CVR-WAR-PTD      "Z08"
         CVR-WAR-PPD      "Z81"
         CVR-WOP          "Z09"
   */
   
   ASSIGN LD_FRate = ROUND(SMALIFE.DthRate * (1 + (SB_DthRate / 100)), 3)
          LD_Value = ROUND(SMALIFE.DeathSI * LD_FRate / 1000,0)
          LC_Work  = "0,0,0," + 
                     (IF SB_DthRate > 0 
                         THEN ("- Substandard " + STRING(SB_DthRate,">>9.99%"))
                         ELSE "").
   RUN SetCover ({&CVR-DEATH}, SMALIFE.DeathSI, LD_FRate, LD_Value, LC_Work).

   IF SMALIFE.PTDRate > 0 THEN
      ASSIGN LD_FRate = ROUND(SMALIFE.PTDRate * (1 + (SB_DthRate / 100)), 3)
             LD_Value = ROUND(LD_PTDSI        * LD_FRate / 1000,0)
             LD_SI    = LD_PTDSI.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-DEATH-PTD}, LD_SI, LD_FRate, LD_Value, LC_Work).

   IF SMALIFE.PPDRate > 0 THEN 
      ASSIGN LD_FRate = ROUND(SMALIFE.PPDRate * (1 + (SB_DthRate / 100)), 3)
             LD_Value = ROUND(LD_PTDSI        * LD_FRate / 1000,0)
             LD_SI    = LD_PTDSI.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-DEATH-PPD}, LD_SI, LD_FRate, LD_Value, LC_Work).


   IF SMALIFE.AccSI > 0 THEN
      ASSIGN LD_FRate = ROUND(SMALIFE.AccDthRate * (1 + (SB_AccRate / 100)), 3)
             LD_Value = ROUND(LD_AccSI           * LD_FRate / 1000,0)
             LD_SI    = LD_AccSI
             LC_Work  = "0,0,0," + 
                        (IF SB_AccRate > 0 
                            THEN ("- Substandard " + STRING(SB_AccRate,">>9.99%"))
                            ELSE "").
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0
             LC_Work  = "0,0,0,".

   RUN SetCover ({&CVR-ACC}, LD_SI, LD_FRate, LD_Value, LC_Work).

   IF SMALIFE.AccPTDRate > 0 THEN
      ASSIGN LD_FRate = ROUND(SMALIFE.AccPTDRate * (1 + (SB_AccRate / 100)), 3)
             LD_Value = ROUND(LD_AccSI           * LD_FRate / 1000,0)
             LD_SI    = LD_AccSI.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-ACC-PTD}, LD_SI, LD_FRate, LD_Value, LC_Work).

   IF SMALIFE.AccPPDRate > 0 THEN
      ASSIGN LD_FRate = ROUND(SMALIFE.AccPPDRate * (1 + (SB_AccRate / 100)), 3)
             LD_Value = ROUND(LD_AccSI           * LD_FRate / 1000,0)
             LD_SI    = LD_AccSI.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-ACC-PPD}, LD_SI, LD_FRate, LD_Value, LC_Work).

   IF SMALIFE.WarSI > 0 THEN
      ASSIGN LD_FRate = ROUND(SMALIFE.WarDthRate * (1 + (SB_WarRate / 100)), 3)
             LD_Value = ROUND(LD_WarSI           * LD_FRate / 1000,0)
             LD_SI    = LD_WarSI
             LC_Work  = "0,0,0," + 
                        (IF SB_WarRate > 0 
                            THEN ("- Substandard " + STRING(SB_WarRate,">>9.99%"))
                            ELSE "").
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0
             LC_Work  = "0,0,0,".

   RUN SetCover ({&CVR-WAR}, LD_SI, LD_FRate, LD_Value, LC_Work).

   IF SMALIFE.WarPTDRate > 0 THEN
      ASSIGN LD_FRate = ROUND(SMALIFE.WarPTDRate * (1 + (SB_WarRate / 100)), 3)
             LD_Value = ROUND(LD_WarSI           * LD_FRate / 1000,0)
             LD_SI    = LD_WarSI.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-WAR-PTD}, LD_SI, LD_FRate, LD_Value, LC_Work).

   IF SMALIFE.WarPPDRate > 0 THEN
      ASSIGN LD_FRate = ROUND(SMALIFE.WarPPDRate * (1 + (SB_WarRate / 100)), 3)
             LD_Value = ROUND(LD_WarSI           * LD_FRate / 1000,0)
             LD_SI    = LD_WarSI.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-WAR-PPD}, LD_SI, LD_FRate, LD_Value, LC_Work).

   LC_Work  = "0,0,0,".
   IF SMALIFE.WoPCover THEN
      ASSIGN LD_FRate = SMALIFE.WoPRate
             LD_Value = ROUND(LD_DeathSI * LD_FRate / 1000,0)
             LD_SI    = LD_DeathSI.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-WOP}, LD_SI, LD_FRate, LD_Value, LC_Work).
   
   RUN CreateCovers (LC_LifeClass).
   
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetWidgets MAIN-WIN 
PROCEDURE SetWidgets :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN CB_Death:SENSITIVE        = (NUM-ENTRIES(CB_Death:LIST-ITEMS) > 1)
          CB_Accident:SENSITIVE     = (NUM-ENTRIES(CB_Accident:LIST-ITEMS) > 1)
          LC_AccClass:SENSITIVE     = (NUM-ENTRIES(CB_Accident:LIST-ITEMS) > 1)
          CB_War:SENSITIVE          = (NUM-ENTRIES(CB_War:LIST-ITEMS) > 1)
          LL_WoPCover:SENSITIVE     = ({&WOP-COVER} > "0")
          LI_PTDPctSI:SENSITIVE     = (LC_DeathCover > "1")
          SB_DthRate:SENSITIVE      = LL_OverrideRates
          LI_AccPctSI:SENSITIVE     = (LC_AccCover > "0")
          SB_AccRate:SENSITIVE      = LL_OverrideRates AND (LC_AccCover > "0")
          LI_WarPctSI:SENSITIVE     = (LC_WarCover > "0")
          SB_WarRate:SENSITIVE      = LL_OverrideRates AND (LC_WarCover > "0")
          LI_PayTerm:SENSITIVE      = ({&VAR-PAYMENT-PERIOD} = "Y").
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
DEF VAR LI_ExpiryAge      AS INT     NO-UNDO.
DEF VAR LD_Date           AS DATE    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}
          SB_DthRate SB_AccRate SB_WarRate 
          LI_Error   = 0
          LC_Message = ""
          LC_Message:SCREEN-VALUE = LC_Message
          LC_DeathCover = SUBSTR("123", LOOKUP(CB_Death,    CB_Death:LIST-ITEMS),    1)
          LC_AccCover   = SUBSTR("0123",LOOKUP(CB_Accident, CB_Accident:LIST-ITEMS), 1)
          LC_WarCover   = SUBSTR("0123",LOOKUP(CB_War,      CB_War:LIST-ITEMS),      1)
          LD_PTDSI = ROUND(LD_DeathSI * LI_PTDPctSI / 100, 0)
          LD_AccSI = MINIMUM(ROUND(LD_DeathSI * LI_AccPctSI / 100, 0),
                             {&ACC-MAX-SIAMT})
          LD_WarSI = MINIMUM(ROUND(LD_DeathSI * LI_WarPctSI / 100, 0),
                             {&PWAR-MAX-SIAMT}).
   DISPLAY LD_PTDSI LD_AccSI LD_WarSI.

   /*** Validate Profession ***/
   IF LI_Prof_Code = 0 THEN DO:
      RUN InvalidMsg ("Undefined Profession").
      LH_Widget = LI_Prof_Code:HANDLE.
      RETURN "ERROR".
   END.

   IF LC_WarCover > "0" AND 
      LL_ProfWar THEN DO:
      RUN InvalidMsg ("Profession Cannot have War Coverage!").
      LH_Widget = LI_Prof_Code:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate Location ***/
   IF LC_Loc_Code = "" THEN DO:
      RUN InvalidMsg ("Undefined Residence Location").
      LH_Widget = LC_Loc_Code:HANDLE.
      RETURN "ERROR".
   END.

   FIND QXTABLE WHERE QXTABLE.QXCode  = "1"
                  AND QXTABLE.QXTable = {&DEATH-QX-TABLE} NO-LOCK NO-ERROR.
   IF NOT AVAILABLE QXTABLE THEN DO:
      MESSAGE "Death Mortality Table:" {&DEATH-QX-TABLE} "Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      LH_Widget = LI_Term:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate Policy Term ***/
   IF LI_Term < 1 OR 
      LI_Term > QXTABLE.QXPeriod THEN DO:
      MESSAGE "Invalid Term - Range: 1 < Term <= " QXTABLE.QXPeriod
         VIEW-AS ALERT-BOX ERROR.
      LH_Widget = LI_Term:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate Payment Term ***/
   IF LI_PayTerm = 0 OR
      LI_PayTerm > LI_Term THEN DO:
      MESSAGE "Invalid Payment Duration."
         VIEW-AS ALERT-BOX ERROR.
      LH_Widget = LI_PayTerm:HANDLE.
      RETURN "ERROR".
   END.

   ASSIGN LD_Expiry = DATE(MONTH(LD_Inception), DAY(LD_Inception),
                           YEAR(LD_Inception) + LI_Term).
          LD_ChangeDate = LD_Expiry.
   DISPLAY LD_Expiry.
   RUN lib\Get-Age.p (SMALIFE.InsDOB, LD_Expiry, PRODUCT.AgeMode,
                          OUTPUT LI_ExpiryAge).
   IF LI_ExpiryAge > PRODUCT.MaxCoverAge THEN
      RUN InvalidMsg ("Age at Expiry (" + STRING(LI_ExpiryAge,">9") + 
                      ") > Maximum Cover Age (" + STRING(PRODUCT.MaxCoverAge,">9")+ ")").

   /*** Validate DEATH SUM INSURED ***/
   IF LD_DeathSI = 0 THEN DO:
      RUN InvalidMsg ("Undefined Death Sum Insured").
      LH_Widget = LD_DeathSI:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate OCCUPATION CLASS ***/
   IF INDEX("1234",LC_LifeClass) = 0 THEN DO:
      RUN InvalidMsg ("Invalid Life Occupation Class").
      LH_Widget = LC_LifeClass:HANDLE.
      RETURN "ERROR".
   END.
   IF LD_AccSI > 0 THEN DO:
      IF INDEX("1234",LC_AccClass) = 0 THEN DO:
         RUN InvalidMsg ("Invalid Accident Occupation Class").
         LH_Widget = LC_AccClass:HANDLE.
         RETURN "ERROR".
      END.
   END.
   ELSE
      ASSIGN LC_AccClass = "1".

   /*** Validate PTD SI % ***/
   IF LC_DeathCover > "1" AND 
      LI_PTDPctSI = 0 THEN DO:
      RUN InvalidMsg ("Invalid PTD SI % of Death SI").
         LH_Widget = LI_PTDPctSI:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate Acc. SI % ***/
   IF LC_AccCover > "0" AND 
      (LI_AccPctSI = 0 OR 
       LI_AccPctSI > {&ACC-MAX-SIPCT})THEN DO:
      RUN InvalidMsg ("Invalid Accident SI % of Death SI").
      LH_Widget = LI_AccPctSI:HANDLE.
      RETURN "ERROR".
   END.

   /*** Validate War SI % ***/
   IF LC_WarCover > "0" AND 
      (LI_WarPctSI = 0 OR 
       LI_WarPctSI > {&PWAR-MAX-SIPCT})THEN DO:
      RUN InvalidMsg ("Invalid Passive War SI % of Death SI").
      LH_Widget = LI_WarPctSI:HANDLE.
      RETURN "ERROR".
   END.

   /*** SET WARNINGS ***/
   ASSIGN LI_Work = POLCOM.Policy_Seq / 100.
   IF LI_Work = 0 THEN DO:            /* 1st year */
      IF LI_Age < PRODUCT.MinEntryAge THEN
         RUN SetMessage ("Age < Minimum Entry Age (" + STRING(PRODUCT.MinEntryAge,"99")+ ")").
      IF LI_Age > PRODUCT.MaxEntryAge THEN
         RUN SetMessage ("Age > Maximum Entry Age (" + STRING(PRODUCT.MaxEntryAge,"99")+ ")").
   END.
   ELSE DO:
      IF LI_Age > PRODUCT.MaxCoverAge THEN
         RUN SetMessage ("Age > Maximum Cover Age (" + STRING(PRODUCT.MaxCoverAge,"99")+ ")").
   END.

   /*** Validate PTD Cover     ***/
   IF LD_PTDSI > 0 THEN DO:
      IF LI_Age > {&PTD-MAX-AGE} THEN 
         RUN SetMessage ("Age:" + STRING(LI_Age, ">>9") + " > PTD Maximum Age: " + STRING({&PTD-MAX-AGE}, "99")).
      ELSE DO:
         IF LI_ExpiryAge > {&PTD-MAX-AGE} THEN DO:
            ASSIGN LI_Work = {&PTD-MAX-AGE} - LI_Age
                   LD_Date = DATE(MONTH(LD_Inception), DAY(LD_Inception),
                                  YEAR(LD_Inception) + LI_Work).
            IF LD_Date < LD_Expiry AND
               LD_ChangeDate > LD_Date THEN
               LD_ChangeDate = LD_Date.
         END.
      END.
   END.

   /*** Validate Acc Cover     ***/
   IF LD_AccSI > 0 THEN DO:
      IF LI_Age > {&ACC-MAX-AGE} THEN 
         RUN SetMessage ("Age:" + STRING(LI_Age, ">>9") + " > Accident Maximum Age: " + STRING({&ACC-MAX-AGE}, "99")).
      ELSE DO:
         IF LI_ExpiryAge > {&ACC-MAX-AGE} THEN DO:
            ASSIGN LI_Work = {&ACC-MAX-AGE} - LI_Age
                   LD_Date = DATE(MONTH(LD_Inception), DAY(LD_Inception),
                                  YEAR(LD_Inception) + LI_Work).
            IF LD_Date < LD_Expiry AND
               LD_ChangeDate > LD_Date THEN
               LD_ChangeDate = LD_Date.
         END.
      END.
   END.
   
   /*** Validate War Cover     ***/
   IF LD_WarSI > 0 THEN DO:
      IF LI_Age > {&PWAR-MAX-AGE} THEN 
         RUN SetMessage ("Age:" + STRING(LI_Age, ">>9") + " > P/War Maximum Age: " + STRING({&PWAR-MAX-AGE}, "99")).
      ELSE DO:
         IF LI_ExpiryAge > {&PWAR-MAX-AGE} THEN DO:
            ASSIGN LI_Work = {&PWAR-MAX-AGE} - LI_Age
                   LD_Date = DATE(MONTH(LD_Inception), DAY(LD_Inception),
                                  YEAR(LD_Inception) + LI_Work).
            IF LD_Date < LD_Expiry AND
               LD_ChangeDate > LD_Date THEN
               LD_ChangeDate = LD_Date.
         END.
      END.
   END.

   IF LD_ChangeDate < LD_Expiry THEN
      ASSIGN POLCOM.Change_Date:SCREEN-VALUE = STRING(LD_ChangeDate,"99/99/9999").
   ELSE
      ASSIGN POLCOM.Change_Date:SCREEN-VALUE = "".

   RUN ComputePremium.

   IF PRODSTR.MinPremium > 0 AND
      LD_TotalPrem < PRODSTR.MinPremium THEN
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


