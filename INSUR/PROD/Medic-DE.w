&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\Prod\Medic-DE.w
 Description: Medical Subject Matter Assured
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  PRODUCT DEFINITIONS                                      */

&SCOPED-DEFINE PRODUCT-TABLE    MSMADEP
&SCOPED-DEFINE MEDICAL          yes
&SCOPED-DEFINE TEMPLATE-KEY     "_$MEDIC"
&SCOPED-DEFINE CVR-INPATIENT    "IPC"
&SCOPED-DEFINE CVR-OUTPATIENT   "OPC"
&SCOPED-DEFINE CVR-PERS-ACC     "PAC"
&SCOPED-DEFINE CVR-WORK-ACC     "WAC"
&SCOPED-DEFINE GET-BENEFICIARY  no
&SCOPED-DEFINE MAX-CHAR-SIZE    800
&SCOPED-DEFINE MAX-NBR-LINES    20
&SCOPED-DEFINE TO-LIMITS-RATE   (XLD_PolCurRate / XLD_LimCurRate)
&SCOPED-DEFINE TO-POLICY-RATE   (XLD_LimCurRate / XLD_PolCurRate)

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           MSMADEP
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST     */
&SCOPED-DEFINE RETURN-LIST      CB_IPlan, CB_OPlan, LL_MainAccident, LL_WorkAcc, CB_IPClass, CB_OPClass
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
 FIND POLCOM WHERE /* POLCOM.Rec_Type = "0"
                     AND POLCOM.Product  = "MDI" */
                      POLCOM.Pol_SerNo = 45853. 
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

{insur\prod\MDI-VAR.i NEW}                    /* Declare TLA Variabless  */
DEF VAR LI_RiskNo        AS INT   INIT 1 NO-UNDO.

DEF VAR LD_Date          AS DATE  NO-UNDO.
DEF VAR LD_ChangeDate    AS DATE  NO-UNDO.
DEF VAR LC_Beneficiary   AS CHAR  NO-UNDO.
DEF VAR LI_Age           AS INT   NO-UNDO.
DEF VAR LD_AccRate       AS DEC   NO-UNDO.
DEF VAR LC_IPPlan        AS CHAR  NO-UNDO.
DEF VAR LC_IPClass       AS CHAR  NO-UNDO.
DEF VAR LC_PACover       AS CHAR  NO-UNDO.
DEF VAR LC_WACover       AS CHAR  NO-UNDO.
DEF VAR LC_OPPlan        AS CHAR  NO-UNDO.
DEF VAR LC_OPClass       AS CHAR  NO-UNDO.
DEF VAR LD_OPLiability   AS DEC   NO-UNDO.
DEF VAR LD_OPDeduct      AS DEC   NO-UNDO.
DEF VAR DEP-RECID        AS RECID NO-UNDO.
DEF VAR LD_IPTotalPrem   AS DEC   NO-UNDO.
DEF VAR LD_OPTotalPrem   AS DEC   NO-UNDO.
DEF VAR LC_AllExcl       AS CHAR  NO-UNDO.
DEF VAR LC_IPDeduct      AS CHAR  NO-UNDO.
DEF VAR LI_New           AS INT   NO-UNDO.
DEF VAR LI_Found         AS INT   NO-UNDO.
DEF VAR LI_Ambiguous     AS INT   NO-UNDO.
DEF VAR LI_PINErr        AS INT   NO-UNDO.
DEF VAR LI_NbrRead       AS INT   NO-UNDO.
DEF VAR LL_PINOK         AS LOG   NO-UNDO.
DEF VAR LC_Required      AS CHAR  NO-UNDO.
DEF VAR LC_Received      AS CHAR  NO-UNDO.
DEF VAR LC_Program       AS CHAR  NO-UNDO.
DEF VAR LI_NoClaim       AS INT   NO-UNDO.

DEF NEW SHARED VAR LL_Parents       AS LOG   NO-UNDO.
DEF NEW SHARED VAR LL_Others        AS LOG   NO-UNDO.
DEF NEW SHARED VAR LC_AgeBrackets   AS CHAR  NO-UNDO.
DEF NEW SHARED VAR LC_SSDiscounts   AS CHAR  NO-UNDO.
DEF NEW SHARED VAR LD_TOPolRate     AS DEC   NO-UNDO.
DEF NEW SHARED VAR LC_DescIPPlan    AS CHAR  NO-UNDO.
DEF NEW SHARED VAR LC_DescOPPlan    AS CHAR  NO-UNDO.
DEF NEW SHARED VAR LD_IPSumIns      AS DEC   NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-MSMADEP     LIKE MSMADEP.
DEF NEW SHARED TEMP-TABLE T-RELATIONS   NO-UNDO LIKE RELATIONS.
DEF NEW SHARED TEMP-TABLE T-CODES       NO-UNDO LIKE CODES.

{insur\prod\SMADef.i}    /* Definitions for SMA Programs */

&SCOPED-DEFINE RUN-CLOSE-CODE   CleanMSWord

{incl\WordDef.i}         /* MS-Word MailMerge Declarations */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME DEP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-MSMADEP

/* Definitions for BROWSE DEP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-DEP-BRW T-MSMADEP.Dep_no ENTRY (Integer(T-MSMADEP.DepRelation) + 1,"Self,Spouse,Child,Parent,Other") T-MSMADEP.Gender T-MSMADEP.PIN GetInsName(T-MSMADEP.PIN, T-MSMADEP.DepName) (IF (T-MSMADEP.DOB_Day > 0) THEN (String(T-MSMADEP.DOB_Day,"99/")) ELSE ("")) + (IF (T-MSMADEP.DOB_Month > 0) THEN (String(T-MSMADEP.DOB_Month,"99/")) ELSE ("")) + (IF (T-MSMADEP.DOB_Year > 0) THEN (String(T-MSMADEP.DOB_Year,"9999")) ELSE ("")) T-MSMADEP.Age T-MSMADEP.EntryDate IF (T-MSMADEP.SubstandardPct > 0) THEN (STRING(T-MSMADEP.SubstandardPct,">>9%")) ELSE ("") IF (T-MSMADEP.Exclusions <> "" ) THEN ("yes") ELSE ("") T-MSMADEP.NetPremium   
&Scoped-define ENABLED-FIELDS-IN-QUERY-DEP-BRW   
&Scoped-define SELF-NAME DEP-BRW
&Scoped-define QUERY-STRING-DEP-BRW FOR EACH T-MSMADEP       WHERE T-MSMADEP.Product = POLCOM.Product  AND T-MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK BY T-MSMADEP.Dep_no
&Scoped-define OPEN-QUERY-DEP-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-MSMADEP       WHERE T-MSMADEP.Product = POLCOM.Product  AND T-MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK BY T-MSMADEP.Dep_no.
&Scoped-define TABLES-IN-QUERY-DEP-BRW T-MSMADEP
&Scoped-define FIRST-TABLE-IN-QUERY-DEP-BRW T-MSMADEP


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-DEP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LI_NoClaimBonus CB_IPlan LI_Prof_Code ~
LC_Class CB_IPClass CB_OPlan B_Done B_Reports B_Help CB_OPClass DEP-BRW ~
LC_Message Bn_AssignPINs Bn_LossRatio LL_SpecialNotes LL_SS 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.OldSystem POLCOM.Product POLCOM.Proposal ~
POLCOM.Endors_No POLCOM.EndInception POLCOM.Inception POLCOM.Expiry ~
POLCOM.Change_Date 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LI_PIN LC_PINName LC_Product LI_Insured ~
LC_InsuredName LC_CurDesc LI_NoClaimBonus CB_IPlan LI_Prof_Code ~
LC_Profession LC_Class CB_IPClass LD_IPSI LD_IPDeduct LD_Disc CB_OPlan ~
CB_OPClass LD_OPSI LC_Message LI_NbrErr LD_TotalPrem LL_SpecialNotes LL_SS 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_PIN LC_PINName POLCOM.Policy_No POLCOM.Product ~
LC_Product POLCOM.Proposal LI_Insured LC_InsuredName POLCOM.Inception ~
POLCOM.Expiry POLCOM.Change_Date LC_CurDesc LC_Message LI_NbrErr ~
LD_TotalPrem 
&Scoped-define List-2 LI_NoClaimBonus CB_IPlan LI_Prof_Code LC_Class ~
CB_IPClass LD_PASI LL_OutPatient LL_CNSS CB_OPlan CB_OPClass 
&Scoped-define List-3 Bn_Reset Bn_Cancel Bn_Validate Bn_Clauses 
&Scoped-define List-6 LC_Class LD_IPSI LD_PASI LL_OutPatient LL_CNSS ~
LL_WorkAcc B_Open B_Add B_Edit B_Delete LD_OPSI 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetInsName MAIN-WIN 
FUNCTION GetInsName RETURNS CHARACTER
  ( PI_PIN AS INT, PC_Name AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-SEL-Exclusions 
       MENU-ITEM m_Exclusions   LABEL "Update Exlusions".

DEFINE MENU POPUP-MENU-SEL-Exclusions-2 
       MENU-ITEM m_Exclusions-2 LABEL "Update Exlusions".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AssignPINs 
     LABEL "Assign PIN(s)" 
     SIZE 15.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Clauses 
     LABEL "Special Clauses":L 
     SIZE 21.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_LossRatio 
     LABEL "Loss Ratio" 
     SIZE 15.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reset 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Reset":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Validate 
     LABEL "Compute":L 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add a New Insured":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete Selected Insured":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save and Exit":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit Selected Insured":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "View Insured Record":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Report":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE CB_IPClass AS CHARACTER FORMAT "X(256)":U 
     LABEL "I/P Class" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 30 BY 1 TOOLTIP "In-Patient Class"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_IPlan AS CHARACTER FORMAT "X(256)":U 
     LABEL "IN-Patient" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 55.2 BY 1 TOOLTIP "In-Patient Plan"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE CB_OPClass AS CHARACTER FORMAT "X(256)":U 
     LABEL "O/P Class" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 30 BY 1 TOOLTIP "Out-Patient Class"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_OPlan AS CHARACTER FORMAT "X(256)":U 
     LABEL "O/Patient" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 55.2 BY 1 TOOLTIP "Out-Patient Plan"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Message AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 40.8 BY 3.05 TOOLTIP "Errors / Warnings details"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Class AS CHARACTER FORMAT "X(1)" 
     LABEL "Class" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.4 BY 1.05 TOOLTIP "Occupation Class"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Exclusion AS CHARACTER FORMAT "X(256)":U 
     LABEL "Selected Exclusion" 
     VIEW-AS FILL-IN 
     SIZE 54.6 BY 1.14
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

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
     SIZE 50.2 BY 1.05 TOOLTIP "Occupation"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Disc AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Social Security Discount"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LD_IPDeduct AS DECIMAL FORMAT ">>9 %":U INITIAL 0 
     LABEL "I/P Deductible" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "In-Patient Deductible"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_IPSI AS DECIMAL FORMAT ">>>,>>>,>>>,>>9" INITIAL 0 
     LABEL "SI" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05 TOOLTIP "In-Patient Sum Insured"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_OPSI AS DECIMAL FORMAT ">>>,>>>,>>>,>>9" INITIAL 0 
     LABEL "SI" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05 TOOLTIP "Out-Patient Sum Insured"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PAPrem AS DECIMAL FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Accident Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.8 BY 1.05 TOOLTIP "Personal Accident Annual Net Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PASI AS DECIMAL FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "SI" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05 TOOLTIP "Personal Accident Sum Insured"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotalAnnPrem AS DECIMAL FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Total Annual Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.8 BY 1.05 TOOLTIP "Total Annual Net Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_TotalPrem AS DECIMAL FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Medical Annual Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.8 BY 1.05 TOOLTIP "Medical Annual Net Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WAPrem AS DECIMAL FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Acc. at work Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.8 BY 1.05 TOOLTIP "Accident at Work Annual Net Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_WorkLoading AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05 TOOLTIP "Accident at Work Loading"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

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

DEFINE VARIABLE LI_NoClaimBonus AS INTEGER FORMAT ">9 %":U INITIAL 0 
     LABEL "No Claim Bonus" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.4 BY 1.1 TOOLTIP "No Claim Bonus Rate"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "P/Holder" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Prof_Code AS INTEGER FORMAT ">>>>>9" INITIAL 0 
     LABEL "Occup" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1.05 TOOLTIP "Ocuupation"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.6 BY 1.62.

DEFINE VARIABLE SEL-Exclusions AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13 BY 3.95 TOOLTIP "Selected Insured Exculsions"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE SEL-UWReq AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13 BY 3.95 TOOLTIP "Selected Insured's u/w Requirements"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_CNSS AS LOGICAL INITIAL no 
     LABEL "Social Security Deductible":L 
     VIEW-AS TOGGLE-BOX
     SIZE 38 BY .81 TOOLTIP "With Social Security?"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_MainAccident AS LOGICAL INITIAL no 
     LABEL "Personal Accident" 
     VIEW-AS TOGGLE-BOX
     SIZE 28.2 BY .81 TOOLTIP "Main Insured Covered for Personal Accidents?"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_OutPatient AS LOGICAL INITIAL no 
     LABEL "&Out-Patient Cover":L 
     VIEW-AS TOGGLE-BOX
     SIZE 28.4 BY .81 TOOLTIP "Out-Patient Cover Required?"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_OverrideRates AS LOGICAL INITIAL no 
     LABEL "Manual Riders Premiums":L 
     VIEW-AS TOGGLE-BOX
     SIZE 27.2 BY .81 TOOLTIP "Activate to Override Riders Premiums"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SpecialNotes AS LOGICAL INITIAL no 
     LABEL "has Special Notes" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.4 BY .81 TOOLTIP "Selected Insured has Notes?"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SS AS LOGICAL INITIAL no 
     LABEL "S/Sec" 
     VIEW-AS TOGGLE-BOX
     SIZE 10.4 BY .81 TOOLTIP "Selected Insured S/Security Status"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_WorkAcc AS LOGICAL INITIAL no 
     LABEL "Accident at Work":L 
     VIEW-AS TOGGLE-BOX
     SIZE 27.4 BY .81 TOOLTIP "Main Insured covered for Accident at Work?"
     FGCOLOR 1 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY DEP-BRW FOR 
      T-MSMADEP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DEP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DEP-BRW MAIN-WIN _FREEFORM
  QUERY DEP-BRW DISPLAY
      T-MSMADEP.Dep_no COLUMN-LABEL " No"
      ENTRY (Integer(T-MSMADEP.DepRelation) + 1,"Self,Spouse,Child,Parent,Other") COLUMN-LABEL "Relation" FORMAT "X(6)"
            COLUMN-FONT 4
      T-MSMADEP.Gender COLUMN-LABEL "Gn"
      T-MSMADEP.PIN COLUMN-LABEL "Insured PIN" FORMAT ">>>>>>>>"
      GetInsName(T-MSMADEP.PIN, T-MSMADEP.DepName) COLUMN-LABEL "Insured Name" FORMAT "X(59)"
            COLUMN-FONT 4
      (IF (T-MSMADEP.DOB_Day > 0) THEN (String(T-MSMADEP.DOB_Day,"99/")) ELSE ("")) + (IF (T-MSMADEP.DOB_Month > 0) THEN (String(T-MSMADEP.DOB_Month,"99/")) ELSE ("")) + (IF (T-MSMADEP.DOB_Year > 0) THEN (String(T-MSMADEP.DOB_Year,"9999")) ELSE ("")) COLUMN-LABEL "Birthdate" FORMAT "X(11)"
      T-MSMADEP.Age
      T-MSMADEP.EntryDate
      IF (T-MSMADEP.SubstandardPct > 0) THEN (STRING(T-MSMADEP.SubstandardPct,">>9%")) ELSE ("") COLUMN-LABEL "Sub%" FORMAT "X(4)"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      IF (T-MSMADEP.Exclusions <>  "" ) THEN ("yes") ELSE ("") COLUMN-LABEL "Exl?" FORMAT "X(3)"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 4 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      T-MSMADEP.NetPremium COLUMN-LABEL " Net Premium"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 153.2 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.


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
          SIZE 12.2 BY 2.81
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
     POLCOM.OldSystem AT ROW 1.19 COL 134.2
          VIEW-AS TOGGLE-BOX
          SIZE 19.6 BY .86 TOOLTIP "Data Source"
          FGCOLOR 3 FONT 23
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
     POLCOM.Endors_No AT ROW 2.24 COL 138 COLON-ALIGNED
          LABEL "Endors. no" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 3.33 COL 11.4 COLON-ALIGNED HELP
          "Driver PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 3.33 COL 27.8 NO-LABEL
     POLCOM.EndInception AT ROW 3.33 COL 138 COLON-ALIGNED
          LABEL "End. Incep."
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LL_OverrideRates AT ROW 3.43 COL 98 HELP
          "Check to Override Riders Premiums"
     POLCOM.Inception AT ROW 4.48 COL 11.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Expiry AT ROW 4.48 COL 37 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Change_Date AT ROW 4.48 COL 67.4 COLON-ALIGNED
          LABEL "Change on"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Policy to be Amended on"
          BGCOLOR 7 FGCOLOR 11 
     LC_CurDesc AT ROW 4.48 COL 86.4 COLON-ALIGNED
     LI_NoClaimBonus AT ROW 4.48 COL 144.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_IPlan AT ROW 5.57 COL 11.4 COLON-ALIGNED HELP
          "Select In-Patient Plan"
     LI_Prof_Code AT ROW 5.57 COL 75.6 COLON-ALIGNED HELP
          "Insured's Profession" DEBLANK  AUTO-RETURN 
     LC_Profession AT ROW 5.57 COL 86.4 COLON-ALIGNED NO-LABEL
     LC_Class AT ROW 5.57 COL 144.6 COLON-ALIGNED HELP
          "Life Occupation Class" DEBLANK  AUTO-RETURN 
     CB_IPClass AT ROW 6.67 COL 11.4 COLON-ALIGNED HELP
          "Select In-Patient Class"
     LD_IPSI AT ROW 6.67 COL 47.6 COLON-ALIGNED HELP
          "Sum Insured" AUTO-RETURN 
     LD_IPDeduct AT ROW 6.67 COL 86.4 COLON-ALIGNED
     LD_PASI AT ROW 6.86 COL 136.2 COLON-ALIGNED HELP
          "Sum Insured" DEBLANK  AUTO-RETURN 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.2 BY 22.1
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LL_MainAccident AT ROW 6.91 COL 105.8 HELP
          "Is Main Insured Covered for Personal Accidents?"
     LD_Disc AT ROW 7.81 COL 86.4 COLON-ALIGNED NO-LABEL
     LL_OutPatient AT ROW 7.95 COL 13.4 HELP
          "Out-Patient Cover Required?"
     LL_CNSS AT ROW 7.95 COL 49.6 HELP
          "with Social Security Deductible?"
     LD_WorkLoading AT ROW 7.95 COL 136.2 COLON-ALIGNED NO-LABEL
     LL_WorkAcc AT ROW 8.05 COL 105.8 HELP
          "Is Main Insured covered for Accident at Work?"
     CB_OPlan AT ROW 8.95 COL 11.4 COLON-ALIGNED HELP
          "Select Out-Patient Plan"
     B_Open AT ROW 9.67 COL 69.8 HELP
          "View Insured Record"
     B_Add AT ROW 9.67 COL 75.6 HELP
          "Add a New Insured"
     B_Edit AT ROW 9.67 COL 81 HELP
          "Edit Selected Insured"
     B_Delete AT ROW 9.67 COL 86.4 HELP
          "Delete Selected Insured"
     B_Done AT ROW 9.67 COL 104.8 HELP
          "Save Policy Record"
     Bn_Reset AT ROW 9.67 COL 131.8 HELP
          "Reset Original Data"
     B_Reports AT ROW 9.67 COL 137.6 HELP
          "Print Components"
     B_Help AT ROW 9.67 COL 143 HELP
          "Get Help"
     Bn_Cancel AT ROW 9.67 COL 148.4 HELP
          "Cancel Changes & Exit"
     Bn_Validate AT ROW 9.71 COL 92.6 HELP
          "Validate Data and Compute Premium"
     Bn_Clauses AT ROW 9.71 COL 110.6 HELP
          "Policy Special Clauses"
     CB_OPClass AT ROW 10.05 COL 11.4 COLON-ALIGNED HELP
          "Select Out-Patient Class"
     LD_OPSI AT ROW 10.05 COL 47.6 COLON-ALIGNED HELP
          "Out-Patient Sum Insured" AUTO-RETURN 
     DEP-BRW AT ROW 11.19 COL 1.4 HELP
          "Insureds"
     LC_Message AT ROW 18.29 COL 1.4 NO-LABEL
     LI_NbrErr AT ROW 18.29 COL 52.8 COLON-ALIGNED
     LD_TotalPrem AT ROW 18.29 COL 132.8 COLON-ALIGNED
     SEL-Exclusions AT ROW 18.91 COL 78.2 HELP
          "Selected Insured Exculsions" NO-LABEL
     SEL-UWReq AT ROW 18.91 COL 92.2 HELP
          "Selected Insured's Underwriting Requirements" NO-LABEL
     Bn_AssignPINs AT ROW 19.38 COL 42.8 HELP
          "Assign PIN to New Insured(s)"
     Bn_LossRatio AT ROW 19.38 COL 62 HELP
          "Show Policy Loss Ratio"
     LD_PAPrem AT ROW 19.38 COL 132.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_WAPrem AT ROW 20.48 COL 132.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_SpecialNotes AT ROW 20.71 COL 43 HELP
          "Selected Insured has Notes?"
     LL_SS AT ROW 20.71 COL 67.4 HELP
          "Selected Insured S/Security Status"
     LD_TotalAnnPrem AT ROW 21.57 COL 132.8 COLON-ALIGNED
     LC_Exclusion AT ROW 21.71 COL 21.2 COLON-ALIGNED
     RECT-68 AT ROW 9.48 COL 69
     "Exclusions:" VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 18.29 COL 78.2
     "U/w Requir:" VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 18.29 COL 92.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 154.2 BY 22.1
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
         COLUMN             = 31.6
         ROW                = 8.76
         HEIGHT             = 22.1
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB DEP-BRW LD_OPSI MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "MSMADEP-MAIN".

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR COMBO-BOX CB_IPClass IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_IPClass:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "B01".

/* SETTINGS FOR COMBO-BOX CB_IPlan IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_IPlan:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "B10".

/* SETTINGS FOR COMBO-BOX CB_OPClass IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_OPClass:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "C12".

/* SETTINGS FOR COMBO-BOX CB_OPlan IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_OPlan:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "C01".

/* SETTINGS FOR FILL-IN POLCOM.Change_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Class IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Exclusion IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Exclusion:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR EDITOR LC_Message IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Message:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Profession IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Disc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_IPDeduct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_IPSI IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_OPSI IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_PAPrem IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_PAPrem:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_PASI IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 6                                             */
ASSIGN 
       LD_PASI:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LD_PASI:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "F01".

/* SETTINGS FOR FILL-IN LD_TotalAnnPrem IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_TotalAnnPrem:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_TotalPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_WAPrem IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_WAPrem:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_WorkLoading IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_WorkLoading:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_NbrErr IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_NoClaimBonus IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Prof_Code IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_CNSS IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 6                                             */
ASSIGN 
       LL_CNSS:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_MainAccident IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_MainAccident:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LL_MainAccident:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "D01".

/* SETTINGS FOR TOGGLE-BOX LL_OutPatient IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 6                                             */
ASSIGN 
       LL_OutPatient:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_OverrideRates IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_OverrideRates:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_WorkAcc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LL_WorkAcc:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LL_WorkAcc:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "E01".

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
/* SETTINGS FOR RECTANGLE RECT-68 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Exclusions IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-Exclusions:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       SEL-Exclusions:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-SEL-Exclusions:HANDLE.

/* SETTINGS FOR SELECTION-LIST SEL-UWReq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-UWReq:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       SEL-UWReq:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-SEL-Exclusions-2:HANDLE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DEP-BRW
/* Query rebuild information for BROWSE DEP-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-MSMADEP
      WHERE T-MSMADEP.Product = POLCOM.Product
 AND T-MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK BY T-MSMADEP.Dep_no.
     _END_FREEFORM
     _Where[1]         = "MSMADEP.Product = ""MDI""
 AND MSMADEP.Policy_No = POLCOM.Policy_No
 AND MSMADEP.CertNo = POLCOM.Pol_SerNo"
     _Query            is OPENED
*/  /* BROWSE DEP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_AssignPINs
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AssignPINs MAIN-WIN
ON CHOOSE OF Bn_AssignPINs IN FRAME MAIN-FRAME /* Assign PIN(s) */
DO:
   RUN FindDuplicates.
   IF LI_NbrRead = 0 THEN DO:
      ASSIGN LL_PINOK = yes.
      MESSAGE "All Dependants Have PIN(s)"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END. /*
   ELSE DO:
      MESSAGE "#Processed Records:"  LI_NbrRead   SKIP(1)
              "a) #Found:"           LI_Found     SKIP
              "b) #Not Found:"       LI_New       SKIP
              "c) #Ambiguous:"       LI_Ambiguous SKIP
              "d) #Missing Names:"   LI_NbrErr
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "Find Duplicates Summary".
   END. */
   RUN insur\prod\MedDupl.w.
   ASSIGN LL_PINOK = yes
          B_Done:SENSITIVE = no.
   FOR EACH T-CODES NO-LOCK: 
       IF T-CODES.Frn_Short = "" THEN DO:
          ASSIGN LL_PINOK = no.
          LEAVE.
       END.
   END.
   RUN OpenQuery.
   APPLY "ENTRY" TO DEP-BRW.
   APPLY "VALUE-CHANGED" TO DEP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel MAIN-WIN
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   IF P_Action <> "View" AND
      B_Done:VISIBLE AND B_Done:SENSITIVE THEN DO:
      LL_Work = no.
      MESSAGE "Attention! You did not Save your Changes" SKIP(1)
              "Would you still want to Leave this Process?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN NO-APPLY.
   END.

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


&Scoped-define SELF-NAME Bn_LossRatio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LossRatio MAIN-WIN
ON CHOOSE OF Bn_LossRatio IN FRAME MAIN-FRAME /* Loss Ratio */
DO:
   LC_Program = GetProgram("insur\claims\PolLoss.w", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO DEP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reset MAIN-WIN
ON CHOOSE OF Bn_Reset IN FRAME MAIN-FRAME /* Reset */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to UNDO ALL your Changes," SKIP(1)
           "and RESTORE Original Insured(s)Data?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.

   RUN RestoreDependants.
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "Could not Restore Data!".
      RETURN NO-APPLY.
   END.
   RUN InitialiseWindow.
   RUN DisplayFields.
   DISPLAY {&LIST-2}
      WITH FRAME MAIN-FRAME.

   APPLY "VALUE-CHANGED" TO LL_OutPatient.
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
   APPLY "VALUE-CHANGED" TO DEP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add a New Insured */
DO:
   ASSIGN LC_Action = "Add".
   RUN UpdateDependant.
   ASSIGN B_Done:SENSITIVE = yes.
   APPLY "VALUE-CHANGED" TO DEP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete Selected Insured */
DO:
   ASSIGN LL_Work = no
          LC_Work = GetInsName(T-MSMADEP.PIN, T-MSMADEP.DepName).
   MESSAGE "Sure you want to Delete Dependant no:" T-MSMADEP.Dep_No SKIP(1)
           "Named:" LC_Work "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN LI_Work = T-MSMADEP.Dep_No.
   FIND T-MSMADEP WHERE RECID(T-MSMADEP) = DEP-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-MSMADEP THEN DO:
      DELETE T-MSMADEP.
      RUN ComputePremium.
      RUN OpenQuery.
      FIND LAST T-MSMADEP WHERE T-MSMADEP.Dep_No < LI_Work NO-LOCK NO-ERROR.
      IF AVAILABLE T-MSMADEP THEN DO:
         ASSIGN DEP-RECID = RECID(T-MSMADEP).
         REPOSITION DEP-BRW TO RECID(DEP-RECID) NO-ERROR.
      END.
      APPLY "VALUE-CHANGED" TO DEP-BRW.
      APPLY "ENTRY" TO DEP-BRW.
   END.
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


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit Selected Insured */
DO:
   ASSIGN LC_Action = "Edit".
   RUN UpdateDependant.
   ASSIGN B_Done:SENSITIVE = yes.
   APPLY "VALUE-CHANGED" TO DEP-BRW.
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


&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View Insured Record */
DO:
   ASSIGN LC_Action = "View".
   RUN UpdateDependant.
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


&Scoped-define SELF-NAME CB_IPClass
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_IPClass MAIN-WIN
ON VALUE-CHANGED OF CB_IPClass IN FRAME MAIN-FRAME /* I/P Class */
DO:
   RUN CBUpdate(SELF).
   ASSIGN LC_IPClass = ENTRY(2,SELF:PRIVATE-DATA,"|")
          LD_IPSI = DECIMAL(ENTRY(3,SELF:PRIVATE-DATA,"|"))
          LD_IPSI = ROUND(LD_IPSI * {&TO-POLICY-RATE}, 0)
          LD_IPDeduct = 100 - DECIMAL(ENTRY(INTEGER(LC_IPClass),LC_IPDeduct)).
          
   DISPLAY LD_IPSI
           LD_IPDeduct
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO LL_CNSS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_IPlan
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_IPlan MAIN-WIN
ON VALUE-CHANGED OF CB_IPlan IN FRAME MAIN-FRAME /* IN-Patient */
DO:
   RUN CBUpdate(SELF).
   ASSIGN LC_IPPlan = ENTRY(2,SELF:PRIVATE-DATA,"|").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_OPClass
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_OPClass MAIN-WIN
ON VALUE-CHANGED OF CB_OPClass IN FRAME MAIN-FRAME /* O/P Class */
DO:
   RUN CBUpdate(SELF).
   ASSIGN LC_OPClass  = ENTRY(2,SELF:PRIVATE-DATA,"|")
          LD_OPDeduct = DECIMAL(ENTRY(3,SELF:PRIVATE-DATA,"|")).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_OPlan
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_OPlan MAIN-WIN
ON VALUE-CHANGED OF CB_OPlan IN FRAME MAIN-FRAME /* O/Patient */
DO:
   RUN CBUpdate(SELF).
   ASSIGN LC_OPPlan = ENTRY(2,SELF:PRIVATE-DATA,"|")
          LD_OPSI   = DECIMAL(ENTRY(3,SELF:PRIVATE-DATA,"|"))
          LD_OPSI   = ROUND(LD_OPSI * {&TO-POLICY-RATE}, 0).
   DISPLAY LD_OPSI
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DEP-BRW
&Scoped-define SELF-NAME DEP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON DELETE-CHARACTER OF DEP-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON ENTRY OF DEP-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Exclusion:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON INSERT-MODE OF DEP-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF DEP-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON VALUE-CHANGED OF DEP-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-MSMADEP THEN DO:
      /* MESSAGE T-MSMADEP.DepName. */
      ASSIGN LL_Work = (P_Action <> "View")
             B_Open:SENSITIVE   = yes
             B_Add:SENSITIVE    = LL_Work
             B_Edit:SENSITIVE   = LL_Work
             B_Delete:SENSITIVE = LL_Work AND (T-MSMADEP.DepRelation <> "0")
             DEP-RECID = RECID(T-MSMADEP)
             SEL-Exclusions:LIST-ITEMS = T-MSMADEP.Exclusions
             SEL-Exclusions = ENTRY(1,T-MSMADEP.Exclusions)
             SEL-Exclusions:SENSITIVE = yes
             LC_Required = ENTRY(1,T-MSMADEP.UWReq)
             LC_Received = ENTRY(2,T-MSMADEP.UWReq)
             LL_SpecialNotes = (T-MSMADEP.InsNotes <> "")
             LL_SS = T-MSMADEP.IP_CNSS.
      IF LC_Required = "" THEN
         ASSIGN SEL-UWReq:LIST-ITEMS = ""
                SEL-UWReq = "".
      ELSE DO:
         LC_Work = "".
         DO i = 1 TO LENGTH(LC_Required):
            LC_Work = LC_Work + "," + 
                      SUBSTR(LC_Required,i,1) + "  " +
                      (IF SUBSTR(LC_Received,i,1) = "Y" THEN "OK" ELSE "").
         END.
         ASSIGN LC_Work = SUBSTR(LC_Work,2)
                SEL-UWReq:LIST-ITEMS = LC_Work
                SEL-UWReq = ENTRY(1, LC_Work).
      END.
      SEL-UWReq:SENSITIVE = yes.
      DISPLAY SEL-Exclusions
              SEL-UWReq LL_SpecialNotes LL_SS
         WITH FRAME MAIN-FRAME.
      IF SEL-Exclusions:LIST-ITEMS <> "" AND
         SEL-Exclusions:LIST-ITEMS <> ? THEN
         APPLY "VALUE-CHANGED" TO SEL-Exclusions.
      ELSE
         APPLY "VALUE-CHANGED" TO SEL-UWReq.
   END.
   ELSE DO:
      HIDE SEL-Exclusions SEL-UWReq LC_Exclusion LL_SpecialNotes LL_SS
        IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Class
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Class MAIN-WIN
ON LEAVE OF LC_Class IN FRAME MAIN-FRAME /* Class */
DO:
   ASSIGN {&SELF-NAME}.
   IF INDEX("1234",LC_Class) = 0 THEN DO:
      RUN InvalidMsg ("Invalid Occupation Class!").
      RETURN NO-APPLY.
   END.
   IF LL_MainAccident:SENSITIVE THEN DO:
      ASSIGN LD_PASI  = 0.
      APPLY "VALUE-CHANGED" TO LL_MainAccident.
   END.
   ELSE
      ASSIGN LD_PASI  = 0
             LD_AccRate = 0
             LD_PASI:SCREEN-VALUE = "".

   IF LL_WorkAcc:SENSITIVE THEN 
      APPLY "VALUE-CHANGED" TO LL_WorkAcc.
   ELSE
      ASSIGN LD_WorkLoading = 0.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_IPSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_IPSI MAIN-WIN
ON LEAVE OF LD_IPSI IN FRAME MAIN-FRAME /* SI */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_OPSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_OPSI MAIN-WIN
ON LEAVE OF LD_OPSI IN FRAME MAIN-FRAME /* SI */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_PAPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_PAPrem MAIN-WIN
ON LEAVE OF LD_PAPrem IN FRAME MAIN-FRAME /* Accident Premium */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_PASI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_PASI MAIN-WIN
ON LEAVE OF LD_PASI IN FRAME MAIN-FRAME /* SI */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_WAPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_WAPrem MAIN-WIN
ON LEAVE OF LD_WAPrem IN FRAME MAIN-FRAME /* Acc. at work Premium */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NoClaimBonus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NoClaimBonus MAIN-WIN
ON LEAVE OF LI_NoClaimBonus IN FRAME MAIN-FRAME /* No Claim Bonus */
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_NoClaimBonus > LI_NoClaim THEN DO:
      MESSAGE "Invalid No Claim Bonus Ratio!" SKIP(1)
              "Maximum Allowed Rate:" LI_NoCLaim "%" SKIP
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Prof_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Prof_Code MAIN-WIN
ON HELP OF LI_Prof_Code IN FRAME MAIN-FRAME /* Occup */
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
ON LEAVE OF LI_Prof_Code IN FRAME MAIN-FRAME /* Occup */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} > 0 THEN DO:
     FIND PROFESSION WHERE PROFESSION.Prof_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
     IF AVAILABLE PROFESSION THEN DO:
        ASSIGN LC_Profession:SCREEN-VALUE = PROFESSION.Prof_Desc.
        IF INDEX("ABCD", PROFESSION.AccKtg) > 0 THEN DO:
           ASSIGN LC_Class:SENSITIVE = no
                  LC_Class = PROFESSION.AccKtg
                  LC_Class:SCREEN-VALUE = LC_Class.
           IF LL_MainAccident:SENSITIVE THEN 
              APPLY "VALUE-CHANGED" TO LL_MainAccident.
           ELSE DO:
              ASSIGN LD_PASI  = 0
                     LD_AccRate = 0
                     LD_PASI:SCREEN-VALUE = "".
           END.
           IF LL_WorkAcc:SENSITIVE THEN 
              APPLY "VALUE-CHANGED" TO LL_WorkAcc.
           ELSE
              ASSIGN LD_WorkLoading = 0.
        END.
        ELSE DO:
           ASSIGN LC_Class:SENSITIVE = yes.
           APPLY "ENTRY" TO LC_Class.
        END.
     END.
     ELSE DO:
        APPLY "HELP" TO {&SELF-NAME}.
        RETURN NO-APPLY.
     END.
  END.
  ELSE DO:
     ASSIGN LC_Profession:SCREEN-VALUE = "** Unknown **"
            LC_Class:SENSITIVE = yes.
     APPLY "ENTRY" TO LC_Class.     
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CNSS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CNSS MAIN-WIN
ON VALUE-CHANGED OF LL_CNSS IN FRAME MAIN-FRAME /* Social Security Deductible */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      LD_Disc = DECIMAL(ENTRY(INTEGER(LC_IPClass),LC_SSDiscounts)).
   ELSE
      LD_Disc = 0.
   DISPLAY LD_Disc WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_MainAccident
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_MainAccident MAIN-WIN
ON VALUE-CHANGED OF LL_MainAccident IN FRAME MAIN-FRAME /* Personal Accident */
DO:
   ASSIGN {&SELF-NAME}
          LC_Class.
   IF {&SELF-NAME} THEN DO:
      IF INDEX("1234",LC_Class) = 0 THEN DO:
         MESSAGE "You must Define Insurance Class first!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      RUN ToggleUpdate (SELF, LC_Class).
      ASSIGN LC_Work  = ENTRY(5,LD_PASI:PRIVATE-DATA,"|")
             LI_Work  = INTEGER(LC_Class)
             LD_AccSI = (IF DECIMAL(ENTRY(LI_Work,LC_Work)) = 0 
                            THEN LD_AccSI
                            ELSE DECIMAL(ENTRY(LI_Work,LC_Work)))
             LD_PASI = (IF LD_PASI = 0 THEN LD_AccSI ELSE LD_PASI)
             LD_PASI = ROUND(LD_PASI * {&TO-POLICY-RATE}, 0)
             LD_AccRate = DECIMAL(ENTRY(3,SELF:PRIVATE-DATA,"|"))
             LD_PASI:SCREEN-VALUE = TRIM(STRING(LD_PASI,">>>,>>>,>>>,>>9"))
             LD_PASI:SENSITIVE    = yes
             LD_PAPrem = ROUND(LD_PASI * LD_AccRate / 1000, 0)
             LD_PAPrem:SCREEN-VALUE = TRIM(STRING(LD_PAPrem,">>>,>>>,>>>,>>9")).
   END.
   ELSE DO:
      ASSIGN LD_PASI    = 0
             LD_AccRate = 0
             LD_PAPrem  = 0
             LD_PASI:SCREEN-VALUE = ""
             LD_PAPrem:SCREEN-VALUE = "0"
             LC_Class = "1".
      RUN ToggleUpdate (SELF, LC_Class).
   END.
   RUN ComputeTotalPrem.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_OutPatient
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_OutPatient MAIN-WIN
ON VALUE-CHANGED OF LL_OutPatient IN FRAME MAIN-FRAME /* Out-Patient Cover */
DO:
    
   IF LC_OPCover = "Y" THEN DO:
      DISPLAY LL_OutPatient
         WITH FRAME MAIN-FRAME.
      RETURN.
   END.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      RUN SetCombo  (CB_OPlan:Handle).
      RUN SetCombo  (CB_OPClass:Handle).
      ASSIGN CB_OPlan:SENSITIVE = yes
             CB_OPClass:SENSITIVE = yes.
      APPLY "VALUE-CHANGED" TO CB_OPlan.
      APPLY "VALUE-CHANGED" TO CB_OPClass.
   END.
   ELSE
      ASSIGN CB_OPlan:SCREEN-VALUE = ""
             CB_OPlan:SENSITIVE = no
             CB_OPClass:SENSITIVE = no
             LD_OPSI = 0
             LD_OPSI:SCREEN-VALUE = ""
             LC_OPPlan = "1"
             LC_OPClass = "1".

    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SpecialNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SpecialNotes MAIN-WIN
ON VALUE-CHANGED OF LL_SpecialNotes IN FRAME MAIN-FRAME /* has Special Notes */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SS MAIN-WIN
ON VALUE-CHANGED OF LL_SS IN FRAME MAIN-FRAME /* S/Sec */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_WorkAcc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_WorkAcc MAIN-WIN
ON VALUE-CHANGED OF LL_WorkAcc IN FRAME MAIN-FRAME /* Accident at Work */
DO:
   ASSIGN {&SELF-NAME}
          LC_Class.
   IF {&SELF-NAME} THEN DO:
      IF INDEX("1234",LC_Class) = 0 THEN DO:
         MESSAGE "You must Define Insurance Class first!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      RUN ToggleUpdate (SELF, LC_Class).
      ASSIGN LD_WorkLoading = DECIMAL(ENTRY(3,SELF:PRIVATE-DATA,"|"))
             LD_WAPrem:SENSITIVE = LL_OverrideRates.
   END.
   ELSE DO:
      ASSIGN LD_WorkLoading = 0
             LC_Class = "1".
      RUN ToggleUpdate (SELF, LC_Class).
   END.
   DISPLAY LD_WorkLoading WITH FRAME MAIN-FRAME.
   RUN ComputeTotalPrem.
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


&Scoped-define SELF-NAME SEL-Exclusions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Exclusions MAIN-WIN
ON ENTRY OF SEL-Exclusions IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Exclusion:TOOLTIP = "Selected Exclusion Description".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Exclusions MAIN-WIN
ON VALUE-CHANGED OF SEL-Exclusions IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <> "" THEN DO:
      RUN GetExclusion.
   END.
   ELSE ASSIGN LC_Exclusion = "".
               
   IF LC_Exclusion = "None" THEN
      ASSIGN LC_Exclusion:BGCOLOR = 2.
   ELSE
      ASSIGN LC_Exclusion:BGCOLOR = 12.
   DISPLAY LC_Exclusion
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-UWReq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-UWReq MAIN-WIN
ON ENTRY OF SEL-UWReq IN FRAME MAIN-FRAME
DO:
  ASSIGN LC_Exclusion:TOOLTIP = "Selected U/W Req. Description".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-UWReq MAIN-WIN
ON VALUE-CHANGED OF SEL-UWReq IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LC_Exclusion:LABEL = "Selected U/w Req".
   IF {&SELF-NAME} <> "" THEN DO:
      RUN GetUWReq.
   END.
   ELSE ASSIGN LC_Exclusion = "".
   ASSIGN LC_Exclusion:BGCOLOR = 3.
   DISPLAY LC_Exclusion
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ON ENTRY OF CB_IPlan,    CB_OPlan,  CB_IPClass, CB_OPClass, LI_Prof_Code,
            LL_MainAccident, LL_WorkAcc, LC_Class, LL_CNSS, LD_PASI,
            LL_OutPatient, LI_NoClaimBonus
         IN FRAME MAIN-FRAME DO:
   ASSIGN B_Done:SENSITIVE = no.
END.

FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   MESSAGE "Insured PIN " + TRIM(STRING(POLCOM.InsPIN, ">>>>>>>9")) + " Not Found!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
LL_Offer = (POLCOM.InsPIN = LI_OfferPIN).
IF NOT LL_Offer THEN DO:
   IF PERSONS.DOB_Year = 0 OR 
      PERSONS.DOB_Year = ? THEN DO:
      MESSAGE "Insured's Personal Record has no Birthdate!"
         VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
   END.
END.

{insur\prod\SMAMain.i}            /* Housekeeping Code for SMA Programs */

RUN SaveDependants.

ASSIGN LD_TOPolRate = {&TO-POLICY-RATE}.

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
IF LL_Offer THEN
   LC_InsuredName = POLCOM.PolicyName.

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

{\dqprog\incl\WordPol.i}                  /* MS-Word MailMerge Procedures */

{insur\prod\SMALib.i}
{insur\prod\SMALIB01.i}                   /* SMA Library #01            */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustDependants MAIN-WIN 
PROCEDURE AdjustDependants :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_AnnPrem  AS DEC          NO-UNDO.
DEF VAR LI_Age      AS INT          NO-UNDO.
DEF VAR i           AS INT          NO-UNDO.
DEF VAR LI_AgeIndex AS INT          NO-UNDO.
DEF VAR LC_IClass   AS CHAR         NO-UNDO.
DEF VAR LD_DiscRate AS DEC          NO-UNDO.
DEF VAR LD_IPPrem   AS DEC          NO-UNDO.
DEF VAR LD_OPPrem   AS DEC          NO-UNDO.
DEF VAR LD_SSDisc   AS DEC          NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   APPLY "VALUE-CHANGED" TO CB_IPlan.
   APPLY "VALUE-CHANGED" TO CB_IPClass.
   APPLY "VALUE-CHANGED" TO LL_OutPatient.
   IF LL_MainAccident:VISIBLE THEN
      APPLY "VALUE-CHANGED" TO LL_MainAccident.
   IF LL_WorkAcc:VISIBLE THEN 
      APPLY "VALUE-CHANGED" TO LL_WorkAcc.
   ASSIGN LL_CNSS LC_Class LL_MainAccident LL_OutPatient LL_WorkAcc
          T-MSMADEP.IP_Class    = LC_IPPlan + LC_IPClass
          T-MSMADEP.IP_CNSS     = LL_CNSS
          T-MSMADEP.OCClass     = LC_Class
          T-MSMADEP.OPCode      = LC_OPPlan + LC_OPClass
          T-MSMADEP.OP_Cover    = (IF LL_OutPatient THEN "1" ELSE "2")
          T-MSMADEP.PACover     = LL_MainAccident
          T-MSMADEP.WACover     = LL_WorkAcc
          T-MSMADEP.NoClaimBonus = LI_NoClaimBonus
          LC_IClass = SUBSTR(T-MSMADEP.IP_Class,1,1)
          LD_IPTotalPrem = 0
          LD_OPTotalPrem = 0
          LD_DiscRate = DECIMAL(ENTRY(INTEGER(LC_IPClass),LC_SSDiscounts)).
   FOR EACH T-MSMADEP:
       IF T-MSMADEP.Cancelled THEN DO:
          ASSIGN T-MSMADEP.NetPremium = 0.
          NEXT.
       END.
       ASSIGN T-MSMADEP.IP_Class  = LC_IPPlan + LC_IPClass
              T-MSMADEP.OCClass   = LC_Class
              T-MSMADEP.PACover   = (IF T-MSMADEP.DepRelation = "0" THEN LL_MainAccident ELSE no)
              T-MSMADEP.WACover   = (IF T-MSMADEP.DepRelation = "0" THEN LL_WorkAcc      ELSE no)
              /* T-MSMADEP.IP_CNSS   = LL_CNSS (Same for all) */
              T-MSMADEP.IP_CNSS   = (IF T-MSMADEP.DepRelation = "0" THEN LL_CNSS ELSE T-MSMADEP.IP_CNSS)
              T-MSMADEP.OP_Cover  = (IF NOT LL_Outpatient THEN "2" ELSE "1")
              T-MSMADEP.OPCode    = LC_OPPlan + LC_OPClass
              T-MSMADEP.NoClaimBonus = LI_NoClaimBonus
              LI_AgeIndex = 0
              LD_AnnPrem  = 0.
       DO i = 1 TO NUM-ENTRIES(LC_AgeBrackets):
          LI_Age = INTEGER(ENTRY(i,LC_AgeBrackets)).
          IF T-MSMADEP.Age <= LI_Age THEN DO:
             LI_AgeIndex = LI_Age.
             LEAVE.
          END.
       END.
       IF LI_AgeIndex = 0 THEN DO:
          ASSIGN T-MSMADEP.NetPremium = 0
                 LC_Message = LC_Message + CRLF +
                              "Dep#" + STRING(T-MSMADEP.Dep_No,">9") +
                              " Invalid Age: " +
                              TRIM(String(T-MSMADEP.Age,">9")).
          NEXT.
       END.
       ASSIGN LC_IClass = SUBSTR(T-MSMADEP.IP_Class,1,1)
              LC_Work   = "I" + LC_IClass
              i         = INTEGER(SUBSTR(T-MSMADEP.IP_Class,2,1)).
       FIND PRODTRF WHERE PRODTRF.Product = PRODSTR.Product
                      AND PRODTRF.Str_No  = PRODSTR.Str_No
                      AND PRODTRF.ZValue  = LC_Work
                      AND PRODTRF.YValue  = STRING(LI_AgeIndex,"99") NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PRODTRF THEN DO:
          ASSIGN T-MSMADEP.NetPremium = 0
                 T-MSMADEP.OPPremium  = 0
                 LC_Message = LC_Message + CRLF +
                              "Dep#" + STRING(T-MSMADEP.Dep_No,">9") +
                              " I/P Tarif Error(" + LC_Work + ") Age: " +
                              TRIM(String(LI_AgeIndex,">9")).
       END.
       ELSE DO:
          ASSIGN LD_SSDisc  = (IF T-MSMADEP.IP_CNSS      THEN LD_DiscRate ELSE 0)
                 LD_IPPrem = PRODTRF.XValue[i] * {&TO-POLICY-RATE}
                 LD_IPPrem = LD_IPPrem * ((100 - (LD_SSDisc + 
                                                  T-MSMADEP.NoClaimBonus - 
                                                  T-MSMADEP.SubstandardPct)) / 100)
                 LD_IPPrem = ROUND(LD_IPPrem, 0).
          ASSIGN LD_IPTotalPrem = LD_IPTotalPrem + LD_IPPrem
                 LD_OPPrem      = 0.
       END.
       IF T-MSMADEP.OP_Cover <> "2" THEN DO:
          ASSIGN LC_Work = "O" + SUBSTR(T-MSMADEP.OPCode,1,1)
                 i       = INTEGER(SUBSTR(T-MSMADEP.OPCode,2,1)).
          FIND PRODTRF WHERE PRODTRF.Product = PRODSTR.Product
                         AND PRODTRF.Str_No  = PRODSTR.Str_No
                         AND PRODTRF.ZValue  = LC_Work
                         AND PRODTRF.YValue  = STRING(LI_AgeIndex,"99") NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PRODTRF THEN DO:
             ASSIGN T-MSMADEP.NetPremium = 0
                    LC_Message = LC_Message + CRLF +
                                 "Dep#" + STRING(T-MSMADEP.Dep_No,">9") +
                                 " O/P Tarif Error(" + LC_Work + ") Age: " +
                                 TRIM(String(LI_AgeIndex,">9")).
          END.
          ELSE DO:
             ASSIGN /* LD_SSDisc  = (IF T-MSMADEP.IP_CNSS      THEN LD_DiscRate ELSE 0) */
                    LD_SSDisc = 0
                    LD_OPPrem = PRODTRF.XValue[i] * {&TO-POLICY-RATE}
                    LD_OPPrem = LD_OPPrem * ((100 - (LD_SSDisc + 
                                                     T-MSMADEP.NoClaimBonus - 
                                                     T-MSMADEP.SubstandardPct)) / 100)
                    LD_OPPrem = ROUND(LD_OPPrem , 0)
                    LD_OPTotalPrem = LD_OPTotalPrem + LD_OPPrem.
          END.
       END.
       ASSIGN LD_AnnPrem = LD_IPPrem + LD_OPPrem
              T-MSMADEP.NetPremium =  LD_AnnPrem
              T-MSMADEP.OPPremium  = LD_OPPrem
              LD_TotalPrem = LD_TotalPrem + LD_AnnPrem.
   END.
   DISPLAY LD_TotalPrem WHEN (LL_MainAccident:VISIBLE OR LL_WorkAcc:VISIBLE)
           LC_Message
      WITH FRAME MAIN-FRAME.
   DEP-BRW:REFRESH().
   IF LC_Message <> "" THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputePremium MAIN-WIN 
PROCEDURE ComputePremium :
/* -----------------------------------------------------------
     Purpose:  Compute Premiums
  Parameters:  <none>
-------------------------------------------------------------*/
DEF VAR LL_Missing      AS LOG      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN B_Done:SENSITIVE = no.
   RUN AdjustDependants.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   RUN ComputeTotalPrem.
   ASSIGN LI_Work = 0
          LL_Missing = no.
   IF LL_Offer THEN RETURN "".

   FOR EACH T-MSMADEP NO-LOCK: 
       IF T-MSMADEP.PIN = 0 THEN
          ASSIGN LI_Work = LI_Work + 1.
       IF ENTRY(2,T-MSMADEP.UWReq) <> FILL("Y", LENGTH(ENTRY(1,T-MSMADEP.UWReq)))
          THEN LL_Missing = yes.
   END.
   IF LI_Work > 0 OR
      LL_Missing THEN DO:
      ASSIGN LI_Error  = LI_Error  + 1.
      IF LI_Work > 0 THEN 
         ASSIGN LC_Message = LC_Message + CRLF + "- Insured(s) with No Assigned PIN.".
      IF LL_Missing THEN
         ASSIGN LC_Message = LC_Message + CRLF + "- U/w Documents Still Missing.".
      DISPLAY LC_Message
         WITH FRAME MAIN-FRAME.
   END.
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeTotalPrem MAIN-WIN 
PROCEDURE ComputeTotalPrem :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotalPrem = 0.
   FOR EACH T-MSMADEP WHERE T-MSMADEP.Cancelled = no NO-LOCK:
       ASSIGN LD_TotalPrem = LD_TotalPrem + T-MSMADEP.NetPremium.
   END.
   RUN ComputeWAPrem.
   ASSIGN LD_TotalAnnPrem = LD_TotalPrem + LD_PAPrem + LD_WAPrem.
   DISPLAY LD_TotalPrem
           LD_TotalAnnPrem WHEN (LL_MainAccident:VISIBLE OR LL_WorkAcc:VISIBLE)
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeWAPrem MAIN-WIN 
PROCEDURE ComputeWAPrem :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST T-MSMADEP NO-LOCK NO-ERROR.
   ASSIGN LD_WAPrem = ROUND(T-MSMADEP.NetPremium * LD_WorkLoading / 100,0).
   IF LL_WorkAcc:VISIBLE THEN
      DISPLAY LD_WAPRem
         WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRecord MAIN-WIN 
PROCEDURE CreateRecord :
/* -----------------------------------------------------------
     Purpose:  Create MSMADEP Record when Not Found.
-------------------------------------------------------------*/
  FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
  IF NOT LL_Offer THEN DO:
     ASSIGN LD_Date = DATE((IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month),
                           (IF PERSONS.DOB_Day = 0 THEN 1 ELSE PERSONS.DOB_Day),
                           PERSONS.DOB_Year).

     RUN lib\Get-Age.p (LD_Date, POLCOM.Inception, PRODUCT.AgeMode,
                        OUTPUT LI_Age).
  END.
  ELSE DO:
     LI_Age = 0.
  END.
  CREATE MSMADEP.
  ASSIGN MSMADEP.Product        = POLCOM.Product
         MSMADEP.Policy_No      = POLCOM.Pol_SerNo
         MSMADEP.CertNo         = 0
         MSMADEP.PIN            = (IF LL_Offer THEN 0 ELSE POLCOM.InsPIN)
         MSMADEP.RecType        = "1"               /* Constant */
         MSMADEP.Cancelled      = no
         MSMADEP.DepName        = STRING(PERSONS.Prof_Code,"999999")
         MSMADEP.DepRelation    = "0"               /* Self Record */
         MSMADEP.Dep_no         = 0
         MSMADEP.DOB_Day        = PERSONS.DOB_Day 
         MSMADEP.DOB_Month      = PERSONS.DOB_Month 
         MSMADEP.DOB_Year       = PERSONS.DOB_Year
         MSMADEP.Age            = LI_Age
         MSMADEP.EntryDate      = POLCOM.Inception
         MSMADEP.Gender         = PERSONS.Gender
         MSMADEP.Exclusions     = ""
         MSMADEP.ID_Printed     = no
         /* MSMADEP.IP_Class Structure: I/PPlan, I/PClass, O/P?, Acc.Class, PA?, WA? */
         MSMADEP.IP_Class       = "11" 
         MSMADEP.OCClass        = "1"
         MSMADEP.PACover        = no
         MSMADEP.WACover        = no
         MSMADEP.OPCode         = "11"
         MSMADEP.OPPremium      = 0
         MSMADEP.IP_CNSS        = no
         MSMADEP.OP_Cover       = "2"
         MSMADEP.Last_Modified  = ?
         MSMADEP.NetPremium     = 0
         MSMADEP.StatusDate     = MSMADEP.EntryDate
         MSMADEP.SubstandardPct = 0
         MSMADEP.CoIns          = 0
         MSMADEP.UWReq          = ",".


  /* Get Insured's  Accumulation exclusing current Policy
     RUN insur\tech\PRAccum.p (POLOCM.InsPIN, POLCOM.Product, POLCOM.Policy_No,
                               CoverCode,
                               OUTPUT LD_AccumSumIns).
  */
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayFields MAIN-WIN 
PROCEDURE DisplayFields :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    RUN SetCombo  (CB_IPClass:Handle).
    RUN SetCombo  (CB_IPlan:Handle).
    RUN SetCombo  (CB_OPlan:Handle).
    RUN SetCombo  (CB_OPClass:Handle).

    ASSIGN LC_Beneficiary     = XLC_Beneficiary
           LC_Message         = XLC_Message
           LI_NbrErr          = 0.
           
    DISABLE {&LIST-1}.
    DISPLAY {&LIST-1}
            {&LIST-2}.
    
    ASSIGN LC_Message:SENSITIVE = yes
           LD_PASI:VISIBLE = LL_MainAccident:VISIBLE.
    
    IF P_Action = "View" THEN DO:
       ASSIGN B_Done:SENSITIVE  = no
              Bn_Cancel:LABEL   = "Done"
              Bn_Cancel:TOOLTIP = "Done"
              Bn_Cancel:SENSITIVE = yes
              Bn_Cancel:VISIBLE   = yes.
       RETURN.
    END.

    DISPLAY {&LIST-3}.
    ENABLE  {&LIST-3}.
    ASSIGN B_Done:SENSITIVE  = no
           Bn_Cancel:LABEL   = "Cancel"
           Bn_Cancel:TOOLTIP = "Cancel"
           Bn_Cancel:SENSITIVE = yes.

    ASSIGN LI_NbrErr:LABEL = (IF LL_3UWMember THEN "Warnings" ELSE "Errors")
           Bn_AssignPINs:SENSITIVE = (P_Action <> "View") AND NOT LL_Offer
           Bn_LossRatio:SENSITIVE  = NOT LL_Offer AND (XLL_Amendment OR XLL_Renewal).
    RUN SetWidgets.
    RUN ComputeTotalPrem.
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
  DISPLAY LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName LC_CurDesc 
          LI_NoClaimBonus CB_IPlan LI_Prof_Code LC_Profession LC_Class 
          CB_IPClass LD_IPSI LD_IPDeduct LD_Disc CB_OPlan CB_OPClass LD_OPSI 
          LC_Message LI_NbrErr LD_TotalPrem LL_SpecialNotes LL_SS 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.OldSystem 
          POLCOM.Product POLCOM.Proposal POLCOM.Endors_No POLCOM.EndInception 
          POLCOM.Inception POLCOM.Expiry POLCOM.Change_Date 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type POLCOM.OldSystem LI_NoClaimBonus CB_IPlan LI_Prof_Code 
         LC_Class CB_IPClass CB_OPlan B_Done B_Reports B_Help CB_OPClass 
         DEP-BRW LC_Message Bn_AssignPINs Bn_LossRatio LL_SpecialNotes LL_SS 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindDuplicates MAIN-WIN 
PROCEDURE FindDuplicates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_List      AS CHAR   NO-UNDO.
DEF VAR LC_First     AS CHAR   NO-UNDO.
DEF VAR LC_Father    AS CHAR   NO-UNDO.
DEF VAR LC_Family    AS CHAR   NO-UNDO.
DEF VAR LC_Maiden    AS CHAR   NO-UNDO.
DEF VAR LI_Hit       AS INT    NO-UNDO.

ASSIGN LI_New       = 0
       LI_Found     = 0
       LI_Ambiguous = 0
       LI_PINErr    = 0
       LI_NbrRead   = 0.

FOR EACH T-RELATIONS:
    DELETE T-RELATIONS.
END.
FOR EACH T-CODES:
    DELETE T-CODES.
END.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-MSMADEP WHERE T-MSMADEP.Dep_No > 0 
                        AND T-MSMADEP.PIN = 0:
       ASSIGN LI_NbrRead = LI_NbrRead + 1
              LC_First   = ENTRY(1, T-MSMADEP.DepName, "|")
              LC_Father  = ENTRY(2, T-MSMADEP.DepName, "|")
              LC_Family  = ENTRY(3, T-MSMADEP.DepName, "|")
              LC_Maiden  = ENTRY(4, T-MSMADEP.DepName, "|").
       IF LC_First  = "" OR
          LC_Family = "" THEN
          ASSIGN LC_List   = "Name?"
                 LI_PINErr = LI_PINErr + 1.
       ELSE DO:
         RUN insur\group\FindGMbr.p (T-MSMADEP.Gender,
                                     LC_First, LC_Father, LC_Family, LC_Maiden,
                                     T-MSMADEP.DOB_Day, 
                                     T-MSMADEP.DOB_Month, 
                                     T-MSMADEP.DOB_Year, 
                                     OUTPUT LC_List).
       END.
       ASSIGN ENTRY(5, T-MSMADEP.DepName, "|") = LC_List.
       CREATE T-CODES.
       ASSIGN T-CODES.Tbl_Name = STRING(T-MSMADEP.Dep_No, ">9")
              T-CODES.Code     = (IF T-MSMADEP.DOB_Day > 0 THEN STRING(T-MSMADEP.DOB_Day, "99/") ELSE "") +
                               (IF T-MSMADEP.DOB_Month > 0 THEN STRING(T-MSMADEP.DOB_Month, "99/") ELSE "") +
                               STRING(T-MSMADEP.DOB_Year, "9999")
              T-CODES.Eng_Full = LC_First + " " + 
                               (IF LC_Father <> "" THEN (LC_Father + " ") ELSE "") +
                               LC_Family +
                               (IF LC_Maiden <> "" THEN (" (" + LC_Maiden + ")") ELSE "")
              T-CODES.Eng_Short = "0"
              T-CODES.Frn_Short = ""              /* Assigned PIN */
              T-CODES.Code_Status = (LC_List = "")
              T-CODES.Arb_Short   = "1"
              T-CODES.Arb_Full    = T-MSMADEP.Gender
              T-CODES.Repl_with   = "".

       IF LC_List = "" THEN DO:
          LI_New = LI_New + 1.                
          CREATE T-RELATIONS.
          ASSIGN T-RELATIONS.PIN      = T-MSMADEP.Dep_No
                 T-RELATIONS.To_PIN   = 0
                 T-RELATIONS.Relation = ""
                 T-RELATIONS.Notes    = "".
       END.
       ELSE DO:
          ASSIGN LI_Work = NUM-ENTRIES(LC_List).
          IF LI_Work = 1 THEN 
             LI_Found = LI_Found + 1.
          ELSE 
             LI_Ambiguous = LI_Ambiguous + 1.
          DO i = 1 TO LI_Work:
             FIND PERSONS WHERE PERSONS.PIN = INTEGER(ENTRY(i, LC_List)) NO-LOCK NO-ERROR.
             IF NOT AVAILABLE PERSONS THEN NEXT.
             ASSIGN LC_Work = "".
             IF PERSONS.DOB_Year = T-MSMADEP.DOB_Year THEN DO:
                ASSIGN LC_Work = "**".
                IF PERSONS.DOB_Month > 0 AND 
                   PERSONS.DOB_Month = T-MSMADEP.DOB_Month THEN DO:
                   ASSIGN LC_Work = LC_Work + "*".
                   IF PERSONS.DOB_Day > 0 AND
                      PERSONS.DOB_Day = T-MSMADEP.DOB_Day THEN 
                      ASSIGN LC_Work = LC_Work + "*".
                END.
             END.
             ELSE DO:
                IF PERSONS.DOB_Year = 0 THEN
                   ASSIGN LC_Work = "*".
                ELSE
                   ASSIGN LC_Work = "#" + String(99 - ABSOLUTE(PERSONS.DOB_Year - T-MSMADEP.DOB_Year), "99").
             END.
             IF PERSONS.Father <> "" AND
                LC_Father <> "" THEN DO:
                IF SUBSTR(LC_Work,1,1) = "*" THEN
                   ASSIGN LC_Work = LC_Work + "*".
             END.
             ASSIGN LI_Hit = IF (Substr(LC_Work,1,1) = "*")
                                 THEN (100 - ( (5 - Length(Trim(LC_Work))) * 2)) 
                                 ELSE (50 - Minimum(49,(100 - Integer(Substr(LC_Work,2))))).
             IF SUBSTR(LC_Work,1,1) = "#" AND
                (SUBSTR(String(T-MSMADEP.DOB_Year,"9999"),1,2) +
                 SUBSTR(String(T-MSMADEP.DOB_Year,"9999"),4,1) +
                 SUBSTR(String(T-MSMADEP.DOB_Year,"9999"),3,1)) =
                   String(PERSONS.DOB_Year, "9999") THEN 
                LI_Hit = LI_Hit + 40.
             CREATE T-RELATIONS.
             ASSIGN T-RELATIONS.PIN      = T-MSMADEP.Dep_No
                    T-RELATIONS.To_PIN   = INTEGER(ENTRY(i, LC_List))
                    T-RELATIONS.Relation = ""
                    T-RELATIONS.Notes    = String(LI_Hit,">>9").
          END.
       END.
   END.
END.
RETURN  "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetExclusion MAIN-WIN 
PROCEDURE GetExclusion :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   IF SEL-Exclusions = "" OR
      SEL-Exclusions = ?  THEN DO:
      LC_Exclusion = "None".
      RETURN "".
   END.
   LC_Work = SEL-Exclusions.
   RUN lib\GetFull.p ("_MED-EXCLUSIONS", LC_Work, GC_Language, no,
                      OUTPUT LC_Exclusion).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetUWReq MAIN-WIN 
PROCEDURE GetUWReq :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   IF SEL-UWReq = "" OR
      SEL-UWReq = ?  THEN DO:
      LC_Exclusion = "".
      RETURN "".
   END.
   LC_Work = SUBSTR(SEL-UWReq,1,1).
   FIND UWREQ WHERE UWREQ.UR_Code = LC_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UWReq THEN
      LC_Exclusion = "*** Error Not Found ***".
   ELSE
      LC_Exclusion = UWREQ.UR_Desc + 
                     (IF SUBSTR(SEL-UWReq,4,2) = "OK" 
                         THEN " - Received."
                         ELSE " - Missing").
END.
RETURN "".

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
    RUN GetParDec  ("AD01",  OUTPUT {&MAX-ENTRY-AGE}).
    RUN GetParDec  ("AD02",  OUTPUT {&MAX-COVER-AGE}).
    RUN GetParDec  ("AD03",  OUTPUT {&NO-CLAIM-BONUS}).
    RUN GetParChar ("AD10",  OUTPUT {&ACCEPT-PARENTS}).
    RUN GetParChar ("AD11",  OUTPUT {&ACCEPT-OTHERS}).
    RUN GetParChar ("ADOC",  OUTPUT {&OUT-PATIENT-CVR}).
    RUN GetParChar ("ADPA",  OUTPUT {&MAIN-INS-PA}).
    RUN GetParDec  ("ADPS",  OUTPUT {&ACC-COVER-SI}).
    RUN GetParChar ("ADWA",  OUTPUT {&MAIN-INS-WA}).
    
    RUN GetParDec  ("B01",   OUTPUT {&IP-SI-CLASS}).
    RUN GetParDec  ("B10",   OUTPUT {&IP-PLANS}).
    RUN GetParDec  ("B11",   OUTPUT {&IP-LIABILITY}).
    RUN GetParDec  ("B12",   OUTPUT {&IP-SS-DISCOUNT}).
    RUN GetParDec  ("C01",   OUTPUT {&OP-PLANS}).
    RUN GetParDec  ("C11",   OUTPUT {&OP-LIMITS}).
    RUN GetParDec  ("C12",   OUTPUT {&OP-LIABILITY}).
    RUN GetParDec  ("C13",   OUTPUT {&OP-DR-VISITS}).
    RUN GetParDec  ("C14",   OUTPUT {&OP-DR-LIMIT}).

    RUN GetParDec  ("D01",   OUTPUT {&ACC-RATES}).
    RUN GetParDec  ("D01",   OUTPUT {&WORK-ACC-LOADING}).

    RUN ListItems  (CB_IPlan:Handle,   "1",  "V").
    RUN ListItems  (CB_IPClass:Handle, "1", "V").
    RUN ListItems  (CB_OPlan:Handle, "1","V").
    RUN ListItems  (CB_OPClass:Handle, "1","V").
    RUN OtherWidget(LL_MainAccident:Handle, "1", "V").
    RUN OtherWidget(LL_WorkAcc:Handle,      "1", "V").
    RUN OtherWidget(LD_PASI:Handle,         "1", "V").
    /* MESSAGE LL_MainAccident:PRIVATE-DATA SKIP
            LL_WorkAcc:PRIVATE-DATA SKIP
            LD_PASI:PRIVATE-DATA. */
    FIND TEMPSTR WHERE T-Section = "A11" NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TEMPSTR THEN DO:
       MESSAGE "Error: Invalid Strategy".
       RETURN "ERROR".
    END.
    ASSIGN LC_AgeBrackets = T-CodList
           LL_Parents     = ({&ACCEPT-PARENTS} = "Y")
           LL_Others      = ({&ACCEPT-OTHERS}  = "Y").

    FIND TEMPSTR WHERE T-Section = "B11" NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TEMPSTR THEN DO:
       MESSAGE "Error: Invalid Strategy (IP Liability)".
       RETURN "ERROR".
    END.
    ASSIGN LC_IPDeduct = T-ValList.
    
    FIND TEMPSTR WHERE T-Section = "B12" NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TEMPSTR THEN DO:
       MESSAGE "Error: Invalid Strategy (Discounts)".
       RETURN "ERROR".
    END.
    ASSIGN LC_SSDiscounts = T-ValList
           LI_NoClaim     = {&NO-CLAIM-BONUS}.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseWindow MAIN-WIN 
PROCEDURE InitialiseWindow :
/* -----------------------------------------------------------
   Purpose:
------------------------------------------------------------- */
 DO WITH FRAME MAIN-FRAME:
   &IF DEFINED(UIB_is_Running) NE 0 &THEN
    HIDE FRAME DEBUG-FRAME.
   &ENDIF
    IF P_Action = "Edit" AND
       NOT XLL_Amendment AND
       NOT XLL_Renewal THEN DO:
       FOR EACH T-MSMADEP WHERE T-MSMADEP.PIN > 0,
           EACH PERSONS WHERE PERSONS.PIN = T-MSMADEP.PIN NO-LOCK:
           IF NOT LL_Offer THEN DO:
              ASSIGN T-MSMADEP.DOB_Day   = PERSONS.DOB_Day 
                     T-MSMADEP.DOB_Month = PERSONS.DOB_Month 
                     T-MSMADEP.DOB_Year  = (IF PERSONS.DOB_Year > 0 
                                               THEN PERSONS.DOB_Year
                                               ELSE T-MSMADEP.DOB_Year)
                     T-MSMADEP.Gender    = PERSONS.Gender
                     LD_Date = DATE((IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month),
                                 (IF PERSONS.DOB_Day = 0 THEN 1 ELSE PERSONS.DOB_Day),
                                  T-MSMADEP.DOB_Year).
              RUN lib\Get-Age.p (LD_Date, POLCOM.Inception, PRODUCT.AgeMode,
                                 OUTPUT LI_Age).
           END.
           ELSE DO:
              LI_Age = 0.
           END.
           ASSIGN T-MSMADEP.Age            = LI_Age.
           /* 
                  T-MSMADEP.EntryDate      = POLCOM.Inception
                  T-MSMADEP.StatusDate     = T-MSMADEP.EntryDate. */
       END.
    END.

    FIND FIRST T-MSMADEP NO-LOCK NO-ERROR.
    IF P_Action = "Edit" AND            /* Special AROPE Case due to AS/400 */
       GC_CoDir = "AROPE" AND              /* Conversion */
       T-MSMADEP.DepRelation = "0" AND
       T-MSMADEP.PIN <> POLCOM.InsPIN THEN DO:
       FIND FIRST T-MSMADEP EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE T-MSMADEP THEN DO:
          ASSIGN T-MSMADEP.PIN = POLCOM.InsPIN.
          FIND FIRST T-MSMADEP NO-LOCK NO-ERROR.
       END.
    END.
    IF LL_Offer THEN 
       FIND PERSONS WHERE PERSONS.PIN = LI_OfferPIN NO-LOCK NO-ERROR.
    ELSE DO:
       FIND PERSONS WHERE PERSONS.PIN = T-MSMADEP.PIN NO-LOCK NO-ERROR.
       IF XLL_Renewal THEN DO:
          IF T-MSMADEP.DOB_Day   <> PERSONS.DOB_Day OR
             T-MSMADEP.DOB_Month <> PERSONS.DOB_Month OR
             T-MSMADEP.DOB_Year  <> PERSONS.DOB_Year THEN DO:
              ASSIGN T-MSMADEP.DOB_Day   = PERSONS.DOB_Day 
                     T-MSMADEP.DOB_Month = PERSONS.DOB_Month 
                     T-MSMADEP.DOB_Year  = (IF PERSONS.DOB_Year > 0 
                                               THEN PERSONS.DOB_Year
                                               ELSE T-MSMADEP.DOB_Year)
                     LD_Date = DATE((IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month),
                                 (IF PERSONS.DOB_Day = 0 THEN 1 ELSE PERSONS.DOB_Day),
                                  T-MSMADEP.DOB_Year).
              RUN lib\Get-Age.p (LD_Date, POLCOM.Inception, PRODUCT.AgeMode,
                                 OUTPUT LI_Age).
              ASSIGN T-MSMADEP.Age = LI_Age.
          END.
       END.
    END.
    /*     MSMADEP.IP_Class Field STRUCTURE      */
    ASSIGN LC_IPPlan     = SUBSTR(T-MSMADEP.IP_Class,1,1)
           LC_IPClass    = SUBSTR(T-MSMADEP.IP_Class,2,1)
           LC_Class      = T-MSMADEP.OCClass
           LI_NoClaimBonus = T-MSMADEP.NoClaimBonus
           LC_PACover    = (IF T-MSMADEP.PACover THEN "Y" ELSE "N")
           LC_WACover    = (IF T-MSMADEP.WACover THEN "Y" ELSE "N")
           LL_OutPatient = (T-MSMADEP.OP_Cover <> "2")
           LC_OPPlan     =  SUBSTR(T-MSMADEP.OPCode,1,1)
           LC_OPClass    =  SUBSTR(T-MSMADEP.OPCode,2,1)
           LL_CNSS       = T-MSMADEP.IP_CNSS
           CB_IPlan                = ENTRY(INTEGER(LC_IPPlan),  CB_IPlan:LIST-ITEMS,"|")
           CB_IPlan:SCREEN-VALUE   = ENTRY(INTEGER(LC_IPPlan),  CB_IPlan:LIST-ITEMS,"|")
           CB_IPClass              = ENTRY(INTEGER(LC_IPClass), CB_IPClass:LIST-ITEMS,"|")
           CB_IPClass:SCREEN-VALUE = ENTRY(INTEGER(LC_IPClass), CB_IPClass:LIST-ITEMS,"|")
           LI_Prof_Code = INTEGER(SUBSTRING(T-MSMADEP.DepName,1,6))
           LL_MainAccident = T-MSMADEP.PACover
           LD_PASI = (IF NUM-ENTRIES(T-MSMADEP.DepName,"|") >= 13 
                         THEN DECIMAL(ENTRY(13,T-MSMADEP.DepName,"|"))
                         ELSE 0)
           LL_WorkAcc = T-MSMADEP.WACover.
    /* MESSAGE "Acc?" LL_MainAccident "S/I:" LD_PASI SKIP
            "W/A?" LL_WorkAcc. */

    IF NOT LL_OutPatient THEN
       ASSIGN CB_OPlan                = ENTRY(1, CB_OPlan:LIST-ITEMS,"|")
              CB_OPlan:SCREEN-VALUE   = ENTRY(1, CB_OPlan:LIST-ITEMS,"|")
              CB_OPClass              = ENTRY(1, CB_OPClass:LIST-ITEMS,"|")
              CB_OPClass:SCREEN-VALUE = ENTRY(1, CB_OPClass:LIST-ITEMS,"|").
    ELSE
       ASSIGN CB_OPlan                = ENTRY(INTEGER(LC_OPPlan),  CB_OPlan:LIST-ITEMS,"|")
              CB_OPlan:SCREEN-VALUE   = ENTRY(INTEGER(LC_OPPlan),  CB_OPlan:LIST-ITEMS,"|")
              CB_OPClass              = ENTRY(INTEGER(LC_OPClass), CB_OPClass:LIST-ITEMS,"|")
              CB_OPClass:SCREEN-VALUE = ENTRY(INTEGER(LC_OPClass), CB_OPClass:LIST-ITEMS,"|").
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY DEP-BRW 
          FOR EACH T-MSMADEP WHERE T-MSMADEP.Product = POLCOM.Product
                               AND T-MSMADEP.Policy_No = POLCOM.Pol_SerNo
                               NO-LOCK BY T-MSMADEP.Dep_no.
   REPOSITION DEP-BRW TO RECID DEP-RECID NO-ERROR.
   LI_Work = DEP-BRW:GET-REPOSITIONED-ROW().
   DEP-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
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
/*
DEF VAR LC_Program      AS CHAR     NO-UNDO.

/* The following variables must be defined in each XXX-DE.w Program */
DEF VAR LC_WordCaption  AS CHAR     NO-UNDO.
DEF VAR LC_EmptyRecord  AS CHAR     NO-UNDO.
DEF VAR LC_WordHeader   AS CHAR     NO-UNDO.
DEF VAR LC_ProductWord  AS CHAR     NO-UNDO.
DEF VAR LC_Lang         AS CHAR     NO-UNDO.
DEF VAR LC_PrnDest      AS CHAR     NO-UNDO.
DEF VAR cQ              AS CHAR     NO-UNDO.
DEF VAR cQma            AS CHAR     NO-UNDO.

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
   LC_Program = GetProgram("insur\Prod\MedicPrint.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, LC_Lang,
                          OUTPUT LC_ProductWord).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   /************************************************************/
   
   {insur\prod\WordPrn.i}
END.
RETURN "".
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RestoreDependants MAIN-WIN 
PROCEDURE RestoreDependants :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR":
   FOR EACH T-MSMADEP:
       DELETE T-MSMADEP.
   END.
   FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                      AND MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK:
       CREATE T-MSMADEP.
       BUFFER-COPY MSMADEP 
                TO T-MSMADEP.
   END.
   RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveDependants MAIN-WIN 
PROCEDURE SaveDependants :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                   AND MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK:
    CREATE T-MSMADEP.
    BUFFER-COPY MSMADEP 
             TO T-MSMADEP.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord MAIN-WIN 
PROCEDURE SaveRecord :
/* -----------------------------------------------------------
     Purpose:  Save DB Fields
  Parameters:  <none>
-------------------------------------------------------------*/
DEF VAR LD_Value            AS DEC     NO-UNDO.
DEF VAR LD_FRate            AS DEC     NO-UNDO.
DEF VAR LD_SI               AS DEC     NO-UNDO.
DEF VAR LD_WorkPrem         AS DEC     NO-UNDO.
DEF VAR LC_DepNo            AS CHAR    NO-UNDO.
DEF VAR LC_Entry            AS CHAR    NO-UNDO.
DEF VAR LC_EntryDes         AS CHAR    NO-UNDO.
DEF VAR i                   AS INT     NO-UNDO.
DEF VAR LC_SubDesc          AS CHAR    NO-UNDO.
DEF VAR LC_IPatient         AS CHAR    NO-UNDO.
DEF VAR LC_CNSS             AS CHAR    NO-UNDO.
DEF VAR LC_OPatient         AS CHAR    NO-UNDO.
DEF VAR LC_WordFields       AS CHAR    NO-UNDO.

DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   ASSIGN XLC_Message           = LC_Message
          XLC_Beneficiary       = ""
          LC_WordFields         = "".
   FIND FIRST T-MSMADEP NO-ERROR.
   ASSIGN LC_IPatient = SUBSTR(T-MSMADEP.IP_Class,1,2)
          LC_CNSS     = (IF T-MSMADEP.IP_CNSS THEN " (NSSF Difference)" ELSE "")
          LC_OPatient = SUBSTR(T-MSMADEP.OP_Cover,2,2)
          LC_WordFields = STRING(LI_Prof_Code, "999999")           + "|" +
                          REPLACE(CB_IPlan:SCREEN-VALUE,'"',"'")   + "|" +
                          REPLACE(CB_IPClass:SCREEN-VALUE,'"',"'") + "|" +
                          TRIM(STRING(LD_IPSI,">>>>>>>>>>>9"))     + "|" +
                          TRIM(STRING(100 - LD_IPDeduct,">>9%"))   + "|" +
                          TRIM(STRING(LD_IPDeduct,      ">>9%"))   + "|" +
                          LC_CNSS                                  + "|" +
                          REPLACE(CB_OPlan:SCREEN-VALUE,'"',"'")   + "|" +
                          REPLACE(CB_OPClass:SCREEN-VALUE,'"',"'") + "|" +
                          TRIM(STRING(LD_OPSI,">>>>>>>>>>>9"))     + "|" +
                          TRIM(STRING(100 - LD_OPDeduct,">>9%"))   + "|" +
                          TRIM(STRING(LD_OPDeduct,      ">>9%"))   + "|" +
                          TRIM(STRING(LD_PASI,">>>>>>>>>>>9"))     + "|" +
                          (IF LL_WorkAcc THEN "YES" ELSE "NO")
          T-MSMADEP.DepName = LC_WordFields
          T-MSMADEP.PACover = LL_MainAccident
          T-MSMADEP.WACover = LL_WorkAcc.

   FOR EACH MSMADEP WHERE MSMADEP.Product = POLCOM.Product
                      AND MSMADEP.Policy_No = POLCOM.Pol_SerNo:
       DELETE MSMADEP.
   END.       
   FOR EACH T-MSMADEP NO-LOCK:
       CREATE MSMADEP.
       BUFFER-COPY T-MSMADEP
                TO   MSMADEP.
   END.
   
   /* Update TEMPSTR Records:
        CVR-INPATIENT    "IPC"
        CVR-OUTPATIENT   "OPC"
        CVR-PERS-ACC     "PAC"
        CVR-WORK-ACC     "WAC"
   */
   
   ASSIGN LC_SubDesc = ""
          LC_AllExcl = "".

   FOR EACH T-MSMADEP NO-LOCK:
       LC_DepNo = STRING(T-MSMADEP.Dep_No,">>9").
       IF T-MSMADEP.SubstandardPct > 0 THEN
          LC_SubDesc = LC_SubDesc + LC_DepNo + ":" + STRING(T-MSMADEP.SubstandardPct,">>9%").
       IF T-MSMADEP.Exclusions <> "" AND
          T-MSMADEP.Exclusions <> ? THEN DO:
          LC_AllExcl = LC_AllExcl + chr(13) + 
                       GetInsName(T-MSMADEP.PIN, T-MSMADEP.DepName) + " Exclusions: ".
          DO i = 1 TO NUM-ENTRIES(T-MSMADEP.Exclusions):
             LC_Entry = ENTRY(i, T-MSMADEP.Exclusions).
             RUN lib\GetFull.p ("_MED-EXCLUSIONS", LC_Entry, POLCOM.Lang, no,
                                OUTPUT LC_EntryDes).
             LC_AllExcl = LC_AllExcl + LC_EntryDes + ",".
          END.
       END.
   END.
   
   IF LD_IPDeduct = 0 THEN
      LC_Work = "0,0,0,".
   ELSE
      LC_Work = "1," + TRIM(STRING(LD_IPDeduct,">>9")) + ",0,".

   ASSIGN LC_Work = LC_Work + REPLACE(CB_IPlan:SCREEN-VALUE,  ","," ") +
                    " - "   + REPLACE(CB_IPClass:SCREEN-VALUE,","," ") + LC_CNSS.
   IF LC_SubDesc <> "" THEN
      LC_Work = LC_Work + CRLF + "- Substandard Dependants: " + LC_SubDesc.
   
   RUN SetCover ({&CVR-INPATIENT},  LD_IPSI, 0, LD_IPTotalPrem, LC_Work).

   IF NOT LL_OutPatient OR
      LD_OPDeduct = 0 THEN
      LC_Work = "0,0,0,".
   ELSE
      LC_Work = "1," + TRIM(STRING(LD_OPDeduct,">>9")) + ",0,".
   LC_Work = LC_Work + REPLACE(CB_OPlan:SCREEN-VALUE,","," ") + " (" + LC_OPatient + ")".

   RUN SetCover ({&CVR-OUTPATIENT}, LD_OPSI, 0, LD_OPTotalPrem, LC_Work).

   IF LL_MainAccident THEN 
      ASSIGN LD_FRate = LD_AccRate
             LD_Value = LD_PAPrem
             LD_SI    = LD_PASI.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-PERS-ACC}, LD_SI, LD_FRate, LD_Value, "0,0,0,").

   IF LL_WorkAcc THEN 
      ASSIGN LD_FRate = 0
             LD_Value = LD_WAPrem
             LD_SI    = 0.
   ELSE
      ASSIGN LD_FRate = 0
             LD_Value = 0
             LD_SI    = 0.
   RUN SetCover ({&CVR-WORK-ACC}, LD_SI, LD_FRate, LD_Value, "0,0,0,").

   RUN CreateCovers (SUBSTR(LC_IPatient,2,1)).      /* Risk# = Insurance Class */
   
   IF LC_AllExcl <> "" THEN DO:
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "5"   /* Medical Note */
                     AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-ERROR.
      IF NOT AVAILABLE POLSPCL THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                POLSPCL.RecType   = "5"   /* Medical Note */
                POLSPCL.RecNo     = 0.
      END.
      ASSIGN POLSPCL.Details = SUBSTR(LC_AllExcl,2)
             POLSPCL.UserDefined = yes.
   END.
   ELSE DO:
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "5"   /* Medical Note */
                     AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-ERROR.
      IF AVAILABLE POLSPCL THEN 
         DELETE POLSPCL.
   END.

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
    IF LC_MainInsPA <> "N" THEN
       ASSIGN LL_MainAccident:VISIBLE = yes
              LD_PASI:VISIBLE         = yes
              LD_PAPrem:VISIBLE       = yes
              LL_MainAccident:SENSITIVE = (LC_MainInsPA = "A").
    IF LC_MainInsWA <> "N" THEN
       ASSIGN LL_WorkAcc:VISIBLE      = yes
              LD_WAPrem:VISIBLE       = yes
              LD_WorkLoading:VISIBLE  = yes
              LL_WorkAcc:SENSITIVE    = (LC_MainInsWA = "A").

    ASSIGN LL_MainAccident           = (LC_PACover = "Y")
           LL_WorkAcc                = (LC_WACover = "Y")
           LL_OutPatient:SENSITIVE   = (LC_OPCover = "A")
           CB_OPlan:SENSITIVE        = LL_OutPatient
           CB_OPClass:SENSITIVE      = LL_OutPatient
           LC_Class:SENSITIVE        = no.
    
    RUN lib\GetProf.p (LI_Prof_Code, no, OUTPUT LC_Profession).
    IF RETURN-VALUE = "ERROR" 
       THEN LC_Profession = "** Unknown **".
       ELSE LC_Profession = ENTRY(1,LC_Profession).

    DISPLAY LI_Prof_Code
            LL_MainAccident WHEN LC_MainInsPA <> "N"
            LD_PASI         WHEN LC_MainInsPA <> "N"
            LL_WorkAcc      WHEN LC_MainInsWA <> "N"
            LD_WorkLoading  WHEN LC_MainInsWA <> "N"
            LC_Profession
            LL_OutPatient
       WITH FRAME MAIN-FRAME.

    APPLY "VALUE-CHANGED" TO CB_IPlan.
    APPLY "VALUE-CHANGED" TO CB_IPClass. 
    IF LL_OutPatient THEN DO:
       APPLY "VALUE-CHANGED" TO CB_OPlan.
       APPLY "VALUE-CHANGED" TO CB_OPClass.
    END.
    ELSE DO:
      ASSIGN CB_OPlan:SCREEN-VALUE = ""
             CB_OPlan:SENSITIVE = no
             CB_OPClass:SENSITIVE = no
             LD_OPSI = 0
             LD_OPSI:SCREEN-VALUE = "".
    END.
    IF LL_MainAccident THEN
       APPLY "VALUE-CHANGED" TO LL_MainAccident.
    ELSE
      ASSIGN LD_PASI  = 0
             LD_AccRate = 0.

    IF LL_WorkAcc THEN
       APPLY "VALUE-CHANGED" TO LL_WorkAcc.
    ELSE
       ASSIGN LD_WorkLoading = 0.

    LI_Work = DEP-BRW:GET-REPOSITIONED-ROW().
    DEP-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDependant MAIN-WIN 
PROCEDURE UpdateDependant :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_DescIPPlan = CB_IPlan:SCREEN-VALUE + " (" + CB_IPClass:SCREEN-VALUE + ")"
          LC_DescOPPlan = CB_OPlan:SCREEN-VALUE + " (" + CB_OPClass:SCREEN-VALUE + ")".
   IF LC_Action <> "View" THEN DO:
      ASSIGN LL_CNSS LC_Class LL_MainAccident LL_OutPatient LL_WorkAcc.
      FOR EACH T-MSMADEP:
          ASSIGN T-MSMADEP.IP_Class  = LC_IPPlan + LC_IPClass 
                 T-MSMADEP.OCClass   = (IF T-MSMADEP.DepRelation = "0" THEN LC_Class ELSE "")
                 T-MSMADEP.PACover   = (IF T-MSMADEP.DepRelation = "0" THEN LL_MainAccident ELSE no)
                 T-MSMADEP.WACover   = (IF T-MSMADEP.DepRelation = "0" THEN LL_WorkAcc      ELSE no)
                 T-MSMADEP.IP_CNSS   = (IF T-MSMADEP.DepRelation = "0" THEN LL_CNSS ELSE T-MSMADEP.IP_CNSS)
                 T-MSMADEP.OP_Cover  = (IF LL_OutPatient THEN "1" ELSE "2")
                 T-MSMADEP.OPCode    = LC_OPPlan + LC_OPClass
                 T-MSMADEP.NoClaimBonus = LI_NoClaimBonus.
      END.
   END.
   RUN insur\prod\MedicDpn.w (LC_Action,
                              BUFFER POLCOM,
                              BUFFER PRODUCT,
                              BUFFER PRODSTR,
                              DEP-RECID,
                              OUTPUT LL_Work).
   IF LL_Work THEN DO:
      RUN OpenQuery.
      APPLY "VALUE-CHANGED" TO DEP-BRW.
      RETURN "".
   END.
   IF LC_Action = "Edit" THEN DO:
      DEP-BRW:REFRESH().
      RUN ComputeTotalPrem.
      REPOSITION DEP-BRW TO RECID DEP-RECID.
      ASSIGN B_Done:SENSITIVE = no.
   END.
   ELSE DO:
      IF LC_Action <> "View" THEN DO:
         FIND LAST T-MSMADEP NO-LOCK NO-ERROR.
         ASSIGN DEP-RECID = RECID(T-MSMADEP).
         RUN OpenQuery.
         RUN ComputeTotalPrem.
         ASSIGN B_Done:SENSITIVE = no.
      END.
   END.
   APPLY "VALUE-CHANGED" TO DEP-BRW.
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
          LI_Error   = 0
          LC_Message = ""
          LC_Message:SCREEN-VALUE = LC_Message.


   /*** Validate OCCUPATION CLASS ***/
   IF LL_MainAccident OR
      LL_WorkAcc THEN DO:
      IF INDEX("1234",LC_Class) = 0 THEN DO:
         RUN InvalidMsg ("Invalid Occupation Class").
         LH_Widget = LC_Class:HANDLE.
         RETURN "ERROR".
      END.
   END.


   /*** SET WARNINGS ***/
   ASSIGN LI_Work = POLCOM.Policy_Seq / 100.
   IF LI_Work = 0 THEN DO:            /* 1st year */
      IF LI_Age > LD_MaxEntryAge THEN DO:
         RUN SetMessage ("Age > Maximum Entry Age (" + STRING(LD_MaxEntryAge,"99")+ ")").
      END.
   END.
   ELSE DO:
      IF LI_Age > LD_MaxCoverAge THEN
         RUN SetMessage ("Age > Maximum Cover Age (" + STRING(LD_MaxCoverAge,"99")+ ")").
   END.

   IF LI_NoClaimBonus > LI_NoClaim THEN DO:
         RUN InvalidMsg ("Invalid No Claim Bonus Rate!").
         LH_Widget = LI_NoClaimBonus:HANDLE.
         RETURN "ERROR".
   END.
   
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

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetInsName MAIN-WIN 
FUNCTION GetInsName RETURNS CHARACTER
  ( PI_PIN AS INT, PC_Name AS CHAR) :

  DEF VAR LC_InsName AS CHAR NO-UNDO.
  IF NOT LL_Offer AND PI_PIN > 0 THEN DO:
     FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN
        ASSIGN LC_InsName = "*** PIN Not Found ***".
     ELSE
        ASSIGN LC_InsName = PERSONS.FirstName + " " + 
                            (PERSONS.Father + " ") + PERSONS.Family +
                            (IF PERSONS.Maiden <> "" 
                                THEN " (" + PERSONS.Maiden + ")" ELSE "").
  END.
  ELSE DO:
     IF LL_Offer AND T-MSMADEP.Dep_no = 0 THEN 
        ASSIGN LC_InsName = LC_InsuredName.
     ELSE
        ASSIGN LC_InsName = ENTRY(1,PC_Name,"|") + " " +
                            (ENTRY(2,PC_Name,"|") + " ") +
                            ENTRY(3,PC_Name,"|") + 
                            (IF ENTRY(4,PC_Name,"|") <> "" 
                                   THEN " (" + ENTRY(4,PC_Name,"|") + ")" ELSE "").
  END.
  RETURN LC_InsName.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

