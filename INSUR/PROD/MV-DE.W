&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolSMA.w
 Description: Policy Subject Matter Assured
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

&SCOPED-DEFINE PRODUCT-TABLE    SMAMVI
&SCOPED-DEFINE TEMPLATE-KEY     "_$MV"
&SCOPED-DEFINE CVR-TPL          "TPL"
&SCOPED-DEFINE CVR-SOS          "SOS"
&SCOPED-DEFINE CVR-PASSENGERS   "PSG"
&SCOPED-DEFINE CVR-ALL-RISKS    "CMP"
&SCOPED-DEFINE CVR-FIRE         "FIR"
&SCOPED-DEFINE CVR-THEFT        "TFT"
&SCOPED-DEFINE CVR-HOLD-UP      "HLD"
&SCOPED-DEFINE TO-LIMITS-RATE   (XLD_PolCurRate / XLD_LimCurRate)
&SCOPED-DEFINE TO-POLICY-RATE   (XLD_LimCurRate / XLD_PolCurRate)

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           SMAMVI
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE CAPS-LIST        SMAMVI.ChassisNo, SMAMVI.LicenseNo, SMAMVI.MotorNo, SMAMVI.PlateNo
&SCOPED-DEFINE RETURN-LIST      CB_ClaimExp, CB_Class, CB_Deductible, CB_Milage, CB_Occupation, CB_Passengers, CB_TPLSI, ~
CB_Type, CB_Usage, SMAMVI.Gender, SMAMVI.HoldUp, SMAMVI.Marital, SMAMVI.SOSCover, SMAMVI.Theft, SMAMVI.UnlimitedBI, ~
SMAMVI.SingleDriver, SMAMVI.ManualRating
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
 DEF VAR ENTITY-RECID AS RECID NO-UNDO.
 DEF VAR P_Action     AS CHAR  INIT "Edit" NO-UNDO.
 FIND LAST POLCOM WHERE POLCOM.Product = "MAR" NO-ERROR.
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

{insur\prod\MVI-VAR.i NEW}        /* Declare MVI Pre-processors & Variables  */

DEF VAR LC_ShowAll     AS CHAR  INIT "Z" NO-UNDO.
DEF VAR LC_SMAList     AS CHAR  NO-UNDO.
DEF VAR MAIN-REC       AS RECID NO-UNDO.
DEF VAR SMARATES-REC   AS RECID NO-UNDO.
DEF VAR RATES-REC      AS RECID NO-UNDO.
DEF VAR LC_SelCover    AS CHAR  NO-UNDO.
DEF VAR LC_TmpFieldID  AS CHAR  NO-UNDO.
DEF VAR LL_Rates       AS LOG   INIT no NO-UNDO.
DEF VAR LC_ClassCode   AS CHAR  NO-UNDO.
DEF VAR LI_PathSeq     AS INT   NO-UNDO.
DEF VAR LI_PathAcc     AS INT   NO-UNDO.
DEF VAR LC_Browse      AS CHAR  NO-UNDO.
DEF VAR LD_Loading       AS DEC   NO-UNDO.
DEF VAR LD_TPLLoading    AS DEC   NO-UNDO.
DEF VAR LD_TheftLoading  AS DEC   NO-UNDO.
DEF VAR LD_HoldupLoading AS DEC   NO-UNDO.
DEF VAR LD_BasicPrem     AS DEC   NO-UNDO.

DEF WORK-TABLE B-SMAMVI LIKE SMAMVI.

{insur\prod\SMADef.i}    /* Definitions for SMA Programs */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SMAMVI.SingleDriver SMAMVI.PIN SMAMVI.Gender ~
SMAMVI.DriverName SMAMVI.BirthYear SMAMVI.Marital SMAMVI.LicenseNo ~
SMAMVI.LicenseYear SMAMVI.BrandName SMAMVI.HorsePower SMAMVI.YearMade ~
SMAMVI.MarketValue SMAMVI.PlateNo SMAMVI.MotorNo SMAMVI.ChassisNo ~
SMAMVI.ManualRating SMAMVI.UnlimitedBI SMAMVI.SOSCover SMAMVI.FirePrem ~
SMAMVI.Theft SMAMVI.HoldUp 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}PIN ~{&FP2}PIN ~{&FP3}~
 ~{&FP1}DriverName ~{&FP2}DriverName ~{&FP3}~
 ~{&FP1}BirthYear ~{&FP2}BirthYear ~{&FP3}~
 ~{&FP1}LicenseNo ~{&FP2}LicenseNo ~{&FP3}~
 ~{&FP1}LicenseYear ~{&FP2}LicenseYear ~{&FP3}~
 ~{&FP1}BrandName ~{&FP2}BrandName ~{&FP3}~
 ~{&FP1}HorsePower ~{&FP2}HorsePower ~{&FP3}~
 ~{&FP1}YearMade ~{&FP2}YearMade ~{&FP3}~
 ~{&FP1}MarketValue ~{&FP2}MarketValue ~{&FP3}~
 ~{&FP1}PlateNo ~{&FP2}PlateNo ~{&FP3}~
 ~{&FP1}MotorNo ~{&FP2}MotorNo ~{&FP3}~
 ~{&FP1}ChassisNo ~{&FP2}ChassisNo ~{&FP3}~
 ~{&FP1}FirePrem ~{&FP2}FirePrem ~{&FP3}
&Scoped-define ENABLED-TABLES SMAMVI
&Scoped-define FIRST-ENABLED-TABLE SMAMVI
&Scoped-Define ENABLED-OBJECTS CB_Occupation CB_Milage CB_ClaimExp CB_Class ~
CB_Usage CB_Type CB_TPLSI LC_Message CB_Passengers CB_Deductible B_Reports ~
B_Help B_Done 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.Inception POLCOM.Product POLCOM.Proposal ~
POLCOM.Expiry POLCOM.Nbr_Risks POLCOM.Src_of_Bus SMAMVI.CoverType ~
SMAMVI.SingleDriver SMAMVI.PIN SMAMVI.Gender SMAMVI.DriverName ~
SMAMVI.BirthYear SMAMVI.Marital SMAMVI.LicenseNo SMAMVI.LicenseYear ~
SMAMVI.BrandName SMAMVI.HorsePower SMAMVI.YearMade SMAMVI.MarketValue ~
SMAMVI.PlateNo SMAMVI.MotorNo SMAMVI.ChassisNo SMAMVI.ManualRating ~
SMAMVI.UnlimitedBI SMAMVI.TPLPrem SMAMVI.PsgrPrem SMAMVI.SOSCover ~
SMAMVI.SOSPrem SMAMVI.FirePrem SMAMVI.Theft SMAMVI.TheftPrem SMAMVI.HoldUp ~
SMAMVI.HoldUpPrem SMAMVI.CmprPrem SMAMVI.TotalPrem 
&Scoped-Define DISPLAYED-OBJECTS LI_PIN LC_PINName LC_Product LC_CurCode ~
LI_RiskNo LC_InsuredName LI_Age CB_Occupation CB_Milage CB_ClaimExp ~
CB_Class LC_CurCode1 CB_Usage CB_Type LC_PCurCode LI_NbrErr CB_TPLSI ~
LC_Message CB_Passengers CB_Deductible 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_PIN LC_PINName POLCOM.Rec_Type POLCOM.Policy_No ~
POLCOM.Inception POLCOM.Product LC_Product POLCOM.Proposal POLCOM.Expiry ~
LC_CurCode LI_RiskNo POLCOM.Nbr_Risks POLCOM.Src_of_Bus SMAMVI.CoverType ~
LC_InsuredName LI_Age LC_CurCode1 LC_PCurCode LI_NbrErr SMAMVI.TPLPrem ~
LC_Message SMAMVI.PsgrPrem SMAMVI.SOSPrem SMAMVI.FirePrem SMAMVI.TheftPrem ~
SMAMVI.HoldUpPrem SMAMVI.CmprPrem SMAMVI.TotalPrem 
&Scoped-define List-2 SMAMVI.SingleDriver SMAMVI.PIN SMAMVI.Gender ~
SMAMVI.DriverName SMAMVI.BirthYear SMAMVI.Marital SMAMVI.LicenseNo ~
SMAMVI.LicenseYear CB_Occupation CB_Milage CB_ClaimExp SMAMVI.BrandName ~
CB_Class SMAMVI.HorsePower SMAMVI.YearMade SMAMVI.MarketValue CB_Usage ~
CB_Type SMAMVI.PlateNo SMAMVI.MotorNo SMAMVI.ChassisNo SMAMVI.ManualRating ~
CB_TPLSI SMAMVI.UnlimitedBI CB_Passengers CB_Deductible SMAMVI.SOSCover ~
SMAMVI.Theft SMAMVI.HoldUp 
&Scoped-define List-3 B_Done Bn_Compute Bn_Reset Bn_Cancel 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Cancel 
     LABEL "Cancel":L 
     SIZE 10 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Compute 
     LABEL "&Validate":L 
     SIZE 10 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reset 
     LABEL "Reset":L 
     SIZE 10 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done 
     LABEL "Save":L 
     SIZE 10 BY 1.14
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Report":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE VARIABLE CB_ClaimExp AS CHARACTER FORMAT "X(20)":U 
     LABEL "E&xperience" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 28 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Class AS CHARACTER FORMAT "X(20)":U 
     LABEL "&Class" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 28 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Deductible AS CHARACTER FORMAT "X(20)":U 
     LABEL "&Deductible" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 23.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Milage AS CHARACTER FORMAT "X(20)":U 
     LABEL "&Milage" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 28 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Occupation AS CHARACTER FORMAT "X(20)":U 
     LABEL "&Occupation" 
     VIEW-AS COMBO-BOX INNER-LINES 10
     LIST-ITEMS "Item 1" 
     SIZE 35 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Passengers AS CHARACTER FORMAT "X(20)":U 
     LABEL "&Passengers" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 23.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_TPLSI AS CHARACTER FORMAT "X(20)":U 
     LABEL "&TPL Cover" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "Item 1" 
     SIZE 23.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(20)":U 
     LABEL "T&ype" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 28 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Usage AS CHARACTER FORMAT "X(20)":U 
     LABEL "&Usage" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Item 1" 
     SIZE 28 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Message AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 53.4 BY 5.91
     BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CurCode1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 13.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PCurCode AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 12.6 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Age AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Age" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_NbrErr AS INTEGER FORMAT ">>9" INITIAL 0 
     LABEL "Warnings" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.4 BY 1.05
     BGCOLOR 7 FGCOLOR 11 .

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "P/Holder" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_RiskNo AS INTEGER FORMAT ">>>,>>9" INITIAL 1 
     LABEL "Risk#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.8 BY 3.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 148.2 BY 7.76.

DEFINE RECTANGLE RECT-69
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 92.2 BY .14.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 135.6 BY .14
     BGCOLOR 9 FGCOLOR 9 .

DEFINE RECTANGLE RECT-71
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 91 BY .14
     BGCOLOR 9 FGCOLOR 9 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_PIN AT ROW 1.14 COL 10 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 25.8 NO-LABEL
     POLCOM.Rec_Type AT ROW 1.14 COL 81 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U
          SIZE 12.8 BY 2.62
          FGCOLOR 1 FONT 4
     POLCOM.Policy_No AT ROW 1.14 COL 100.4 COLON-ALIGNED AUTO-RETURN  FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 114 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Inception AT ROW 1.14 COL 133.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 2.24 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 2.24 COL 25.8 NO-LABEL
     POLCOM.Proposal AT ROW 2.24 COL 100.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Prop#"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Expiry AT ROW 2.24 COL 133.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 3.33 COL 10 COLON-ALIGNED
     LI_RiskNo AT ROW 3.33 COL 53 COLON-ALIGNED
     POLCOM.Nbr_Risks AT ROW 3.33 COL 68.4 COLON-ALIGNED
          LABEL "of"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Src_of_Bus AT ROW 3.33 COL 104.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.8 BY 1.62
          FGCOLOR 9 FONT 4
     SMAMVI.CoverType AT ROW 3.62 COL 121 HELP
          "You may not Change Cover type from Here!" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "TPL", "T":U,
"Body Injury", "B":U,
"Comprehensive", "C":U
          SIZE 25.2 BY 2.48
          FGCOLOR 4 FONT 23
     SMAMVI.SingleDriver AT ROW 4.43 COL 12
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .95
          FGCOLOR 1 FONT 4
     SMAMVI.PIN AT ROW 5.52 COL 10 COLON-ALIGNED HELP
          "Driver PIN" DEBLANK  AUTO-RETURN 
          LABEL "PIN"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_InsuredName AT ROW 5.52 COL 25.8 NO-LABEL
     SMAMVI.Gender AT ROW 5.52 COL 98.4 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Male", "M":U,
"Female", "F":U
          SIZE 21.4 BY 1.05
          FGCOLOR 1 FONT 4
     SMAMVI.DriverName AT ROW 6.62 COL 23.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 35 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     SMAMVI.BirthYear AT ROW 6.62 COL 74 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Bi&rth year" FORMAT ">>>9"
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI_Age AT ROW 6.62 COL 96.2 COLON-ALIGNED
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     SMAMVI.Marital AT ROW 6.62 COL 121 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Single", "S":U,
"Married", "M":U,
"Unknown", "U":U
          SIZE 14.8 BY 2.05
          FGCOLOR 1 FONT 4
     SMAMVI.LicenseNo AT ROW 7.71 COL 23.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&License No"
          VIEW-AS FILL-IN 
          SIZE 28 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.LicenseYear AT ROW 7.71 COL 74 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "L&icense year"
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CB_Occupation AT ROW 8.81 COL 23.8 COLON-ALIGNED HELP
          "Driver's Occupation"
     CB_Milage AT ROW 8.81 COL 74 COLON-ALIGNED HELP
          "Average Milage/year"
     CB_ClaimExp AT ROW 8.81 COL 118.8 COLON-ALIGNED
     SMAMVI.BrandName AT ROW 10.29 COL 23.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Brand"
          VIEW-AS FILL-IN 
          SIZE 35 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CB_Class AT ROW 10.29 COL 74 COLON-ALIGNED HELP
          "Vehicle Class"
     SMAMVI.HorsePower AT ROW 10.29 COL 118.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "H/Po&wer"
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.YearMade AT ROW 10.29 COL 139.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Y&ear built" FORMAT ">>>9"
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.MarketValue AT ROW 11.38 COL 23.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Mar&ket Value"
          VIEW-AS FILL-IN 
          SIZE 14.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_CurCode1 AT ROW 11.38 COL 39.4 COLON-ALIGNED NO-LABEL
     CB_Usage AT ROW 11.38 COL 74 COLON-ALIGNED HELP
          "Vehicle Usage"
     CB_Type AT ROW 11.38 COL 118.8 COLON-ALIGNED HELP
          "Vehicle Type"
     SMAMVI.PlateNo AT ROW 12.48 COL 23.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Plate &No"
          VIEW-AS FILL-IN 
          SIZE 28.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.MotorNo AT ROW 12.48 COL 74 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Motor &Serial#"
          VIEW-AS FILL-IN 
          SIZE 28 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.ChassisNo AT ROW 12.48 COL 118.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "C&hassis No"
          VIEW-AS FILL-IN 
          SIZE 28 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_PCurCode AT ROW 13.91 COL 15 COLON-ALIGNED NO-LABEL
     LI_NbrErr AT ROW 13.91 COL 105.2 COLON-ALIGNED HELP
          "Nbr. of Errors"
     SMAMVI.ManualRating AT ROW 13.91 COL 120.8
          VIEW-AS TOGGLE-BOX
          SIZE 24 BY .95
          FGCOLOR 4 FONT 23
     CB_TPLSI AT ROW 15 COL 15 COLON-ALIGNED HELP
          "TPL Sum Insured Code"
     SMAMVI.UnlimitedBI AT ROW 15 COL 41.4
          VIEW-AS TOGGLE-BOX
          SIZE 27.8 BY 1.19
          FGCOLOR 1 FONT 4
     SMAMVI.TPLPrem AT ROW 15 COL 78 COLON-ALIGNED
          LABEL "TPL"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_Message AT ROW 15.1 COL 95.4 HELP
          "Underwriting Notes" NO-LABEL
     CB_Passengers AT ROW 16.1 COL 15 COLON-ALIGNED HELP
          "Passengers Sum Insured"
     SMAMVI.PsgrPrem AT ROW 16.1 COL 78 COLON-ALIGNED
          LABEL "Passengers"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CB_Deductible AT ROW 17.24 COL 15 COLON-ALIGNED HELP
          "Deductible"
     SMAMVI.SOSCover AT ROW 17.24 COL 41.4
          LABEL "SOS"
          VIEW-AS TOGGLE-BOX
          SIZE 8.4 BY 1.05
          FGCOLOR 1 FONT 4
     SMAMVI.SOSPrem AT ROW 17.24 COL 51.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.FirePrem AT ROW 17.24 COL 78 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Fire"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.Theft AT ROW 18.33 COL 17
          VIEW-AS TOGGLE-BOX
          SIZE 9.2 BY 1.05
          FGCOLOR 1 FONT 4
     SMAMVI.TheftPrem AT ROW 18.33 COL 24.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.HoldUp AT ROW 18.33 COL 41.4
          VIEW-AS TOGGLE-BOX
          SIZE 11.8 BY 1.05
          FGCOLOR 1 FONT 4
     SMAMVI.HoldUpPrem AT ROW 18.33 COL 51.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     SMAMVI.CmprPrem AT ROW 18.33 COL 78 COLON-ALIGNED
          LABEL "O/Damag"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05 TOOLTIP "Own Damage"
          BGCOLOR 15 FGCOLOR 1 
     B_Reports AT ROW 19.76 COL 43.2 HELP
          "Print Components"
     B_Help AT ROW 19.76 COL 49 HELP
          "Get Help"
     B_Done AT ROW 19.86 COL 2.4 HELP
          "Done"
     Bn_Compute AT ROW 19.86 COL 12.8 HELP
          "Compute Total Annual Net Premium"
     Bn_Reset AT ROW 19.86 COL 23 HELP
          "Reset Original Record"
     Bn_Cancel AT ROW 19.86 COL 33.2 HELP
          "Cancel Changes"
     SMAMVI.TotalPrem AT ROW 19.95 COL 78 COLON-ALIGNED
          LABEL "Total Net Premium"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     "Source:" VIEW-AS TEXT
          SIZE 8.4 BY .86 AT ROW 3.33 COL 95.6
     RECT-67 AT ROW 3.33 COL 120
     "Driver" VIEW-AS TEXT
          SIZE 9.8 BY .86 AT ROW 4.43 COL 2.2
          FGCOLOR 4 FONT 23
     RECT-71 AT ROW 5.1 COL 28.4
     "Gender:" VIEW-AS TEXT
          SIZE 9.2 BY .95 AT ROW 5.52 COL 88.8
     "Marital:" VIEW-AS TEXT
          SIZE 8.2 BY .76 AT ROW 6.62 COL 112.2
     "Claim" VIEW-AS TEXT
          SIZE 7.2 BY .71 AT ROW 8.43 COL 107.6
     "Vehicle" VIEW-AS TEXT
          SIZE 10.4 BY .91 AT ROW 9.57 COL 2.2
          FGCOLOR 4 FONT 23
     RECT-70 AT ROW 10 COL 13.2
     RECT-68 AT ROW 13.67 COL 1.6
     "Coverages" VIEW-AS TEXT
          SIZE 14.2 BY 1.05 AT ROW 13.91 COL 2.2
          FGCOLOR 4 FONT 23
     "Premiums" VIEW-AS TEXT
          SIZE 12 BY .71 AT ROW 14.24 COL 80
          FGCOLOR 0 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-69 AT ROW 19.52 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 150.4 BY 20.81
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
         ROW                = 2.43
         HEIGHT             = 20.81
         WIDTH              = 150.4
         MAX-HEIGHT         = 20.81
         MAX-WIDTH          = 150.4
         VIRTUAL-HEIGHT     = 20.81
         VIRTUAL-WIDTH      = 150.4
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
/* SETTINGS FOR FILL-IN SMAMVI.BirthYear IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       SMAMVI.BirthYear:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DAG".

/* SETTINGS FOR BUTTON Bn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Compute IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Compute:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reset IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Reset:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN SMAMVI.BrandName IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR BUTTON B_Done IN FRAME MAIN-FRAME
   3                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SMAMVU-MAIN".

/* SETTINGS FOR COMBO-BOX CB_ClaimExp IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_ClaimExp:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DCX".

/* SETTINGS FOR COMBO-BOX CB_Class IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Class:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "VBC".

/* SETTINGS FOR COMBO-BOX CB_Deductible IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Deductible:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CDD".

/* SETTINGS FOR COMBO-BOX CB_Milage IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Milage:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DML".

/* SETTINGS FOR COMBO-BOX CB_Occupation IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Occupation:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DOC".

/* SETTINGS FOR COMBO-BOX CB_Passengers IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Passengers:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PSI".

/* SETTINGS FOR COMBO-BOX CB_TPLSI IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_TPLSI:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "TSI".

/* SETTINGS FOR COMBO-BOX CB_Type IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Type:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "VTY".

/* SETTINGS FOR COMBO-BOX CB_Usage IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Usage:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "VUS".

/* SETTINGS FOR FILL-IN SMAMVI.ChassisNo IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAMVI.CmprPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RADIO-SET SMAMVI.CoverType IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-HELP                                                 */
/* SETTINGS FOR FILL-IN SMAMVI.DriverName IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SMAMVI.FirePrem IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET SMAMVI.Gender IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       SMAMVI.Gender:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DSX".

/* SETTINGS FOR TOGGLE-BOX SMAMVI.HoldUp IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       SMAMVI.HoldUp:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "VBH".

/* SETTINGS FOR FILL-IN SMAMVI.HoldUpPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SMAMVI.HorsePower IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       SMAMVI.HorsePower:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "VHP".

/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurCode1 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR EDITOR LC_Message IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Message:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_PCurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN SMAMVI.LicenseNo IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAMVI.LicenseYear IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       SMAMVI.LicenseYear:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DEX".

/* SETTINGS FOR FILL-IN LI_Age IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_NbrErr IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_RiskNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX SMAMVI.ManualRating IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET SMAMVI.Marital IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       SMAMVI.Marital:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DMS".

/* SETTINGS FOR FILL-IN SMAMVI.MarketValue IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAMVI.MotorNo IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Risks IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SMAMVI.PIN IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-HELP                                                 */
ASSIGN 
       SMAMVI.PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN SMAMVI.PlateNo IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SMAMVI.PsgrPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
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
/* SETTINGS FOR RADIO-SET POLCOM.Rec_Type IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX SMAMVI.SingleDriver IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       SMAMVI.SingleDriver:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DSM".

/* SETTINGS FOR TOGGLE-BOX SMAMVI.SOSCover IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAMVI.SOSPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RADIO-SET POLCOM.Src_of_Bus IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX SMAMVI.Theft IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       SMAMVI.Theft:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "VBC".

/* SETTINGS FOR FILL-IN SMAMVI.TheftPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SMAMVI.TotalPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SMAMVI.TPLPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX SMAMVI.UnlimitedBI IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAMVI.YearMade IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       SMAMVI.YearMade:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "VAG".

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

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON CTRL-C OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.BirthYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.BirthYear MAIN-WIN
ON LEAVE OF SMAMVI.BirthYear IN FRAME MAIN-FRAME /* Birth year */
DO:
   DEF VAR LD_Value AS DEC NO-UNDO.
   ASSIGN LD_Value = DECIMAL(SELF:SCREEN-VALUE).
   IF LD_Value = 0 OR 
      LD_Value > YEAR(POLCOM.Inception) THEN DO:
      MESSAGE "Invalid Year of Birth!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LD_Value < 100 THEN DO:
      ASSIGN LD_Value = 1900 + LD_Value
             SELF:SCREEN-VALUE = STRING(LD_Value,"9999").
   END.
   ASSIGN LI_Age = YEAR(POLCOM.Inception) - LD_Value
          LI_Age:SCREEN-VALUE = STRING(LI_Age,"99").

   RUN DecFill-inUpdate (SELF:Handle, STRING(LI_Age,"99")).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel MAIN-WIN
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   {insur\prod\A-SMAMVI.i SMAMVI B-SMAMVI}    /* RESTORE record FROM WORK-TABLE */
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Compute MAIN-WIN
ON CHOOSE OF Bn_Compute IN FRAME MAIN-FRAME /* Validate */
DO:
   RUN ComputePremium.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN B_Done:SENSITIVE   = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reset MAIN-WIN
ON CHOOSE OF Bn_Reset IN FRAME MAIN-FRAME /* Reset */
DO:
   {insur\prod\A-SMAMVI.i SMAMVI B-SMAMVI}    /* RESTORE record FROM WORK-TABLE */

   ASSIGN CB_ClaimExp:PRIVATE-DATA   = ENTRY(1, CB_ClaimExp:PRIVATE-DATA, "|")
          CB_Class:PRIVATE-DATA      = ENTRY(1, CB_Class:PRIVATE-DATA, "|")
          CB_Deductible:PRIVATE-DATA = ENTRY(1, CB_Deductible:PRIVATE-DATA, "|")
          CB_Milage:PRIVATE-DATA     = ENTRY(1, CB_Milage:PRIVATE-DATA, "|")
          CB_Occupation:PRIVATE-DATA = ENTRY(1, CB_Occupation:PRIVATE-DATA, "|")
          CB_Passengers:PRIVATE-DATA = ENTRY(1, CB_Passengers:PRIVATE-DATA, "|")
          CB_TPLSI:PRIVATE-DATA      = ENTRY(1, CB_TPLSI:PRIVATE-DATA, "|")
          CB_Type:PRIVATE-DATA       = ENTRY(1, CB_Type:PRIVATE-DATA, "|")
          CB_Usage:PRIVATE-DATA      = ENTRY(1, CB_Usage:PRIVATE-DATA, "|").
          
   RUN InitialiseWindow.
   ASSIGN  CB_ClaimExp  CB_Class      CB_Deductible 
           CB_Milage    CB_Occupation CB_Passengers 
           CB_TPLSI     CB_Type       CB_Usage.
   DISPLAY {&LIST-1}
           {&LIST-2}
      WITH FRAME MAIN-FRAME.
   RUN DisplayFields.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Save */
DO:
   IF P_Action <> "View" THEN DO:
      RUN SaveRecord (yes).    /* Create Covers */
   END.
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p ({&SELF-NAME}:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Report */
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
   FRAME MAIN-FRAME:SENSITIVE = no.
   RUN util\Reports.p("POLSMA", POLCOM-RECID).
   FRAME MAIN-FRAME:SENSITIVE = yes.
  &ENDIF
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_ClaimExp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_ClaimExp MAIN-WIN
ON VALUE-CHANGED OF CB_ClaimExp IN FRAME MAIN-FRAME /* Experience */
DO:
   RUN CBUpdate(SELF).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Class
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Class MAIN-WIN
ON VALUE-CHANGED OF CB_Class IN FRAME MAIN-FRAME /* Class */
DO:
   DEF VAR LC_SavedPData AS CHAR NO-UNDO.
   RUN CBUpdate(SELF).  
   IF SMAMVI.Theft:SCREEN-VALUE = "yes" THEN DO:
      ASSIGN LC_SavedPData = SELF:PRIVATE-DATA
             SELF:PRIVATE-DATA = SMAMVI.Theft:PRIVATE-DATA.
      RUN CBUpdate(SELF).
      ASSIGN SMAMVI.Theft:PRIVATE-DATA = SELF:PRIVATE-DATA
             SELF:PRIVATE-DATA = LC_SavedPData.
   END.
   IF SMAMVI.HoldUp:SCREEN-VALUE = "yes" THEN DO:
      ASSIGN LC_SavedPData = SELF:PRIVATE-DATA
             SELF:PRIVATE-DATA = SMAMVI.HoldUp:PRIVATE-DATA.
      RUN CBUpdate(SELF).
      ASSIGN SMAMVI.HoldUp:PRIVATE-DATA = SELF:PRIVATE-DATA
             SELF:PRIVATE-DATA = LC_SavedPData.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Deductible
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Deductible MAIN-WIN
ON VALUE-CHANGED OF CB_Deductible IN FRAME MAIN-FRAME /* Deductible */
DO:
   RUN CBUpdate(SELF).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Milage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Milage MAIN-WIN
ON VALUE-CHANGED OF CB_Milage IN FRAME MAIN-FRAME /* Milage */
DO:
   RUN CBUpdate(SELF).    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Occupation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Occupation MAIN-WIN
ON VALUE-CHANGED OF CB_Occupation IN FRAME MAIN-FRAME /* Occupation */
DO:
   RUN CBUpdate(SELF).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Passengers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Passengers MAIN-WIN
ON VALUE-CHANGED OF CB_Passengers IN FRAME MAIN-FRAME /* Passengers */
DO:
   RUN CBUpdate(SELF).
   IF SMAMVI.ManualRating:SCREEN-VALUE = "yes" THEN DO:
      IF {&SELF-NAME}:SCREEN-VALUE = "Not Applicable" THEN
         ASSIGN SMAMVI.PsgrPrem:SENSITIVE = no
                SMAMVI.PsgrPrem:SCREEN-VALUE = "0".
      ELSE
         ASSIGN SMAMVI.PsgrPrem:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_TPLSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_TPLSI MAIN-WIN
ON VALUE-CHANGED OF CB_TPLSI IN FRAME MAIN-FRAME /* TPL Cover */
DO:
   RUN CBUpdate(SELF).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type MAIN-WIN
ON VALUE-CHANGED OF CB_Type IN FRAME MAIN-FRAME /* Type */
DO:
   RUN CBUpdate(SELF).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Usage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Usage MAIN-WIN
ON VALUE-CHANGED OF CB_Usage IN FRAME MAIN-FRAME /* Usage */
DO:
   RUN CBUpdate(SELF).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.CoverType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.CoverType MAIN-WIN
ON VALUE-CHANGED OF SMAMVI.CoverType IN FRAME MAIN-FRAME /* Cover */
DO:
   /* ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}. */
   ASSIGN {&SELF-NAME}.
   RUN DisplayFields.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.Gender MAIN-WIN
ON VALUE-CHANGED OF SMAMVI.Gender IN FRAME MAIN-FRAME /* Gender */
DO:
   RUN RadioUpdate (SELF).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.HoldUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.HoldUp MAIN-WIN
ON VALUE-CHANGED OF SMAMVI.HoldUp IN FRAME MAIN-FRAME /* Hold-Up */
DO:
   DEF VAR LC_SavedPData AS CHAR NO-UNDO.
   IF {&SELF-NAME}:SCREEN-VALUE = "yes" THEN DO:
      ASSIGN LC_SavedPData = CB_Class:PRIVATE-DATA
             CB_Class:PRIVATE-DATA = SELF:PRIVATE-DATA.
      RUN CBUpdate(CB_Class:Handle).
      ASSIGN CB_Class:PRIVATE-DATA = LC_SavedPData.
   END.
   ELSE DO:
      FIND TEMPSTR WHERE TEMPSTR.T-Section = ENTRY(1, SELF:PRIVATE-DATA, "|")
                      NO-ERROR.
      IF NOT AVAILABLE TEMPSTR THEN DO:
         MESSAGE "Not in Sync. with Strategy"
            VIEW-AS ALERT-BOX ERROR
           TITLE "Programming Error".
         RETURN.
      END.
      ASSIGN TEMPSTR.T-Value   = ""
             TEMPSTR.T-Premium = 0
             TEMPSTR.T-Loading = 0.
   END.
   IF SMAMVI.ManualRating:SCREEN-VALUE = "yes" THEN DO:
      IF {&SELF-NAME}:SCREEN-VALUE = "yes" THEN
         ASSIGN SMAMVI.HoldUpPrem:SENSITIVE = yes.
      ELSE
         ASSIGN SMAMVI.HoldUpPrem:SENSITIVE = no
                SMAMVI.HoldUpPrem:SCREEN-VALUE = "0".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.HorsePower
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.HorsePower MAIN-WIN
ON LEAVE OF SMAMVI.HorsePower IN FRAME MAIN-FRAME /* H/Power */
DO:
   DEF VAR LD_Value AS DEC NO-UNDO.
   ASSIGN LD_Value = DECIMAL(SELF:SCREEN-VALUE).
   IF LD_Value <= 0 THEN DO:
      MESSAGE "Invalid Horse Power!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LD_VALUE = DECIMAL(SELF:SCREEN-VALUE)
          LC_Work  = (IF LD_Value > 99 THEN "99" ELSE STRING(LD_Value,"99")).
   RUN DecFill-inUpdate (SELF:Handle, LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.LicenseYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.LicenseYear MAIN-WIN
ON LEAVE OF SMAMVI.LicenseYear IN FRAME MAIN-FRAME /* License year */
DO:
   DEF VAR LD_Value AS DEC NO-UNDO.
   ASSIGN LD_Value = DECIMAL(SELF:SCREEN-VALUE).
   IF LD_Value < 100 AND LD_Value <> 0 THEN DO:
      ASSIGN LD_Value = 1900 + LD_Value
             SELF:SCREEN-VALUE = STRING(LD_Value,"9999").
   END.
   /**** Must be >= Year of Birth + 15 years and <= Year of Inception ***/
   IF LD_Value > YEAR(POLCOM.Inception) OR
      (LD_Value > 0 AND 
       LD_Value < INTEGER(SMAMVI.BirthYear) + 15) THEN DO:
      MESSAGE "Invalid Year of License!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LD_VALUE = DECIMAL(SELF:SCREEN-VALUE)
          LC_Work  = (IF LD_Value = 0 
                         THEN "00"
                         ELSE STRING((YEAR(POLCOM.Inception) - LD_Value),"99")).
   RUN DecFill-inUpdate (SELF:Handle, LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.ManualRating
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.ManualRating MAIN-WIN
ON VALUE-CHANGED OF SMAMVI.ManualRating IN FRAME MAIN-FRAME /* Manual Rating */
DO:
   RUN SetWidgets.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.Marital
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.Marital MAIN-WIN
ON VALUE-CHANGED OF SMAMVI.Marital IN FRAME MAIN-FRAME /* Marital */
DO:
   RUN RadioUpdate (SELF).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.MarketValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.MarketValue MAIN-WIN
ON LEAVE OF SMAMVI.MarketValue IN FRAME MAIN-FRAME /* Market Value */
DO:
   IF SMAMVI.CoverType = "C" AND
      DECIMAL(SELF:SCREEN-VALUE) = 0 THEN DO:
      MESSAGE "Vehicle Market Value is Mandatory for" SKIP
              "Comprehensive Coverage!"
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.PIN MAIN-WIN
ON HELP OF SMAMVI.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_InsuredName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINHelp.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.PIN MAIN-WIN
ON LEAVE OF SMAMVI.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_InsuredName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN DO:
     ASSIGN LC_InsuredName:SCREEN-VALUE = "*** ERROR - Invalid Insured PIN ***".
     RETURN NO-APPLY.
  END.
  {incl\PINLeave.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.SingleDriver
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.SingleDriver MAIN-WIN
ON VALUE-CHANGED OF SMAMVI.SingleDriver IN FRAME MAIN-FRAME /* Single Driver */
DO:
   DEF VAR LC_Code AS CHAR NO-UNDO.
   LC_Code = (IF {&SELF-NAME}:SCREEN-VALUE = "yes" THEN "S" ELSE "M").
   RUN ToggleUpdate (SELF, LC_Code).
   IF LC_Code = "S" THEN DO:
      ASSIGN SMAMVI.DriverName:SENSITIVE = yes
             SMAMVI.DriverName:SCREEN-VALUE = (IF SMAMVI.DriverName = "" 
                                                  THEN LC_InsuredName
                                                  ELSE SMAMVI.DriverName).
   END.
   ELSE DO:
      ASSIGN SMAMVI.DriverName:SENSITIVE = no
             SMAMVI.DriverName:SCREEN-VALUE = "".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.SOSCover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.SOSCover MAIN-WIN
ON VALUE-CHANGED OF SMAMVI.SOSCover IN FRAME MAIN-FRAME /* SOS */
DO:
   IF SMAMVI.ManualRating:SCREEN-VALUE = "yes" THEN DO:
      IF {&SELF-NAME}:SCREEN-VALUE = "yes" THEN
         ASSIGN SMAMVI.SOSPrem:SENSITIVE = yes.
      ELSE
         ASSIGN SMAMVI.SOSPrem:SENSITIVE = no
                SMAMVI.SOSPrem:SCREEN-VALUE = "0".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.Theft
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.Theft MAIN-WIN
ON VALUE-CHANGED OF SMAMVI.Theft IN FRAME MAIN-FRAME /* Theft */
DO:
   DEF VAR LC_SavedPData AS CHAR NO-UNDO.
   IF {&SELF-NAME}:SCREEN-VALUE = "yes" THEN DO:
      ASSIGN LC_SavedPData = CB_Class:PRIVATE-DATA
             CB_Class:PRIVATE-DATA = SELF:PRIVATE-DATA.
      RUN CBUpdate(CB_Class:Handle).
      ASSIGN CB_Class:PRIVATE-DATA = LC_SavedPData.
   END.
   ELSE DO:
      FIND TEMPSTR WHERE TEMPSTR.T-Section = ENTRY(1, SELF:PRIVATE-DATA, "|")
                      NO-ERROR.
      IF NOT AVAILABLE TEMPSTR THEN DO:
         MESSAGE "Not in Sync. with Strategy"
            VIEW-AS ALERT-BOX ERROR
           TITLE "Programming Error".
         RETURN.
      END.
      ASSIGN TEMPSTR.T-Value   = ""
             TEMPSTR.T-Premium = 0
             TEMPSTR.T-Loading = 0.
   END.
   IF SMAMVI.ManualRating:SCREEN-VALUE = "yes" THEN DO:
      IF {&SELF-NAME}:SCREEN-VALUE = "yes" THEN
         ASSIGN SMAMVI.TheftPrem:SENSITIVE = yes.
      ELSE
         ASSIGN SMAMVI.TheftPrem:SENSITIVE = no
                SMAMVI.TheftPrem:SCREEN-VALUE = "0".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.YearMade
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.YearMade MAIN-WIN
ON LEAVE OF SMAMVI.YearMade IN FRAME MAIN-FRAME /* Year built */
DO:
   DEF VAR LD_Value     AS DEC  NO-UNDO.
   DEF VAR LI_MaxYear   AS INT  NO-UNDO.
   DEF VAR LI_CarAge    AS INT  NO-UNDO.
   
   ASSIGN LD_Value   = DECIMAL(SELF:SCREEN-VALUE)
          LI_MaxYear = (IF MONTH(POLCOM.Inception) < 7 
                           THEN YEAR(POLCOM.Inception)
                           ELSE (YEAR(POLCOM.Inception) + 1)).
   IF LD_Value < 100 AND LD_Value <> 0 THEN DO:
      ASSIGN LD_Value = 1900 + LD_Value
             SELF:SCREEN-VALUE = STRING(LD_Value,"9999").
   END.
   IF LD_Value = 0 OR
      LD_Value > LI_MaxYear THEN DO:
      MESSAGE "Invalid Year Built!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   ASSIGN LI_CarAge = MAXIMUM((YEAR(POLCOM.Inception) - LD_Value), 0)
          LD_VALUE  = DECIMAL(SELF:SCREEN-VALUE)
          LC_Work   = STRING(LI_CarAge, "99").
   IF SMAMVI.CoverType = "C" AND
      LI_CarAge > LD_CMPA THEN DO:
      MESSAGE "Car Age exceeds Maximum Age for Comprehensive" SKIP
              "you must decline the case!"
         VIEW-AS ALERT-BOX ERROR.
   END.
   
   RUN DecFill-inUpdate (SELF:Handle, LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{insur\prod\SMAMain.i}

RUN InitialiseWindow.
   
CREATE B-SMAMVI.

{insur\prod\A-SMAMVI.i B-SMAMVI SMAMVI}   /* SAVE record to WORK-TABLE */

ON ENTRY OF SMAMVI.BirthYear,    SMAMVI.BrandName,    SMAMVI.ChassisNo, SMAMVI.CmprPrem,
            SMAMVI.CoverType,    SMAMVI.DriverName,   SMAMVI.Gender,    SMAMVI.HoldUp,
            SMAMVI.HoldUpPrem,   SMAMVI.HorsePower,   SMAMVI.LicenseNo,
            SMAMVI.LicenseYear,  SMAMVI.ManualRating, SMAMVI.Marital,   SMAMVI.MarketValue,
            SMAMVI.MotorNo,      SMAMVI.PIN,          SMAMVI.PlateNo,   SMAMVI.PsgrPrem,
            SMAMVI.SingleDriver, SMAMVI.SOSCover,     SMAMVI.SOSPrem,   SMAMVI.Theft, 
            SMAMVI.TheftPrem,    SMAMVI.TotalPrem,    SMAMVI.TPLPrem,   SMAMVI.UnlimitedBI,
            SMAMVI.YearMade,     CB_ClaimExp,         CB_Class,         CB_Deductible,
            CB_Milage,           CB_Occupation,       CB_Passengers,    CB_TPLSI,
            CB_Type,             CB_Usage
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
       MAIN-WIN:TITLE = LC_Work + " - Motor Vehicule Assured".

{incl\TM-MainX.i}

{insur\prod\SMALIB.i}                     /* SMA Common Library         */
{insur\prod\SMALIB01.i}                   /* SMA Library #01            */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputePremium MAIN-WIN 
PROCEDURE ComputePremium :
/* -----------------------------------------------------------
     Purpose:  Compute Premiums
  Parameters:  <none>
-------------------------------------------------------------*/
DEF VAR LL_Decline     AS LOG     NO-UNDO.
DEF VAR LD_MinPremium  AS DEC     NO-UNDO.
DEF VAR LD_MinPremAdj  AS DEC     NO-UNDO.
DEF VAR LC_Msg         AS CHAR    NO-UNDO.
DEF VAR LC_Program     AS CHAR    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LI_Error = 0
          LC_Message = "".
   IF INTEGER(SMAMVI.BirthYear:SCREEN-VALUE) <= 0 THEN
      RUN SetMessage ("Invalid Birth year").

   IF CB_Occupation:SCREEN-VALUE = ? THEN
      RUN SetMessage ("Occupation Undefined!").

   IF CB_Milage:SCREEN-VALUE = ? THEN
      RUN SetMessage ("Milage/year Undefined!").

   IF CB_Class:SCREEN-VALUE = ? THEN
      RUN SetMessage ("Vehicle Class Undefined!").

   IF INTEGER(SMAMVI.HorsePower:SCREEN-VALUE) <= 0 THEN
      RUN SetMessage ("Invalid Horse Power").

   IF INTEGER(SMAMVI.YearMade:SCREEN-VALUE) <= 0 THEN
      RUN SetMessage ("Invalid Year Built").

   IF SMAMVI.CoverType = "C" AND 
      DECIMAL(SMAMVI.MarketValue:SCREEN-VALUE) <= 0 THEN
      RUN SetMessage ("Market Value is Mandatory").

   IF CB_Usage:SCREEN-VALUE = ? THEN 
      RUN SetMessage ("Vehicle Usage Undefined!").

   IF CB_Type:SCREEN-VALUE = ? THEN
      RUN SetMessage ("Vehicle Type Undefined!").
   
   IF CB_TPLSI:SCREEN-VALUE = ? THEN 
      RUN SetMessage ("TPL Cover Undefined!").

   IF CB_Passengers:SCREEN-VALUE = ? THEN 
      RUN SetMessage ("Passengers Cover Undefined!").

   IF SMAMVI.CoverType = "C" AND
      CB_Deductible:SCREEN-VALUE = ? THEN
      RUN SetMessage ("Deductible Undefined!").

   IF SMAMVI.CoverType = "C" AND
      SMAMVI.HoldUp:SCREEN-VALUE = "yes" AND 
      SMAMVI.Theft:SCREEN-VALUE  = "no"  THEN
      RUN SetMessage ("Hold-Up subject to Theft Cover?").

   ASSIGN LL_Work = (LI_Error = 0).    /* No Errors so far: we can Compute */
   
       ASSIGN LI_Work = MAXIMUM((YEAR(POLCOM.Inception) - 
                                  INTEGER(SMAMVI.YearMade:SCREEN-VALUE)), 0).
           IF SMAMVI.CoverType = "C" AND
              LI_Work > LD_CMPA THEN 
              RUN SetMessage ("Car Age exceeds Max.Age").
       IF SMAMVI.BrandName:SCREEN-VALUE = "" THEN
          RUN SetMessage ("Missing Brand Name.").
       IF SMAMVI.PlateNo:SCREEN-VALUE = "" THEN 
          RUN SetMessage ("Missing Plate No.").
       IF SMAMVI.MotorNo:SCREEN-VALUE = "" THEN
          RUN SetMessage ("Missing Motor Serial No.").
       IF SMAMVI.ChassisNo:SCREEN-VALUE = "" THEN 
          RUN SetMessage ("Missing Chassis No.").

   IF LI_Error > 0 THEN
      LC_Msg = SUBSTR(LC_Message,3).

   ASSIGN LI_NbrErr = LI_Error
          LI_NbrErr:SCREEN-VALUE  = STRING(LI_Error, ">>9")
          B_Done:SENSITIVE = yes.

   RUN SaveRecord (no).     /* Do Not Create Covers */

   IF SMAMVI.ManualRating THEN DO:
      ASSIGN LC_Message = ""
             LI_Error   = 0
             SMAMVI.TPLPrem
             SMAMVI.PsgrPrem
             SMAMVI.SOSPrem
             SMAMVI.HoldUpPrem 
             SMAMVI.TheftPrem
             SMAMVI.FirePrem
             SMAMVI.CmprPrem.

      IF SMAMVI.PsgrSI <> "0" AND
         SMAMVI.PsgrPrem = 0 THEN 
         RUN SetMessage ("Passengers Premium is Nil.").
      IF SMAMVI.Theft AND
         SMAMVI.TheftPrem = 0 THEN
         RUN SetMessage ("Theft Premium is Nil.").
      IF SMAMVI.HoldUp AND
         SMAMVI.HoldUpPrem = 0 THEN
         RUN SetMessage ("Hold-Up Premium is Nil.").
      IF SMAMVI.CoverType = "C" THEN DO:
         IF SMAMVI.CmprPrem = 0 THEN
            RUN SetMessage ("All-Risks Premium is Nil.").
         IF SMAMVI.DeductCode = "0" THEN
            RUN SetMessage ("No Deductible is Set.").
      END.
      ELSE DO:
         IF SMAMVI.TPLPrem = 0 THEN
            RUN SetMessage ("TPL Premium is Nil.").
      END.
      
      ASSIGN LC_Msg = LC_Msg + LC_Message
             LI_NbrErr  = LI_NbrErr  + LI_Error.
   END.
   
   ASSIGN LC_Message = LC_Msg.
   
   IF LL_Work THEN DO:
      IF NOT SMAMVI.ManualRating THEN DO:
         ASSIGN LC_Msg = ""
                LC_Program = GetProgram("insur\prod\MVIPrem.p", GL_Develop).
         RUN VALUE(LC_Program) (BUFFER SMAMVI,
                                OUTPUT LL_Decline,
                                OUTPUT LC_Msg).
         ASSIGN LC_Msg = LC_Message + CRLF + LC_Msg.
         IF LL_Decline THEN 
            ASSIGN LI_NbrErr = LI_NbrErr + 1.
      END.
      ELSE DO:
         ASSIGN SMAMVI.TotalPrem = SMAMVI.TPLPrem   + SMAMVI.PsgrPrem   + 
                                   SMAMVI.SOSPrem   + SMAMVI.HoldUpPrem + 
                                   SMAMVI.FirePrem  +
                                   SMAMVI.TheftPrem + SMAMVI.CmprPrem.
      END.
   END.
   ELSE DO:
        ASSIGN LC_Msg = "*** Total Net Premium Not Computed ***" +
                        CRLF + LC_Message
               SMAMVI.TotalPrem  = 0.
   END.
   ASSIGN LC_Message:SCREEN-VALUE = LC_Msg.
   
   DISPLAY LI_NbrErr
           SMAMVI.TPLPrem
           SMAMVI.PsgrPrem
           SMAMVI.SOSPrem
           SMAMVI.HoldUpPrem 
           SMAMVI.TheftPrem
           SMAMVI.FirePrem
           SMAMVI.CmprPrem
           SMAMVI.TotalPrem.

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
  /* Find Cover Type based on TEMPSTR Record " CMP" */

  FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
  CREATE SMAMVI.
  ASSIGN SMAMVI.Pol_SerNo  = POLCOM.Pol_SerNo
         SMAMVI.SMA_No     = 1
         SMAMVI.BirthYear  = PERSONS.DOB_Year
         SMAMVI.DriverName = ""
         SMAMVI.Gender     = PERSONS.Gender
         /* Single,Married,Divorced,Widow(er),Separated,Unknown|1,2,3,4,5,9 */
         SMAMVI.Marital    = (IF PERSONS.Marital = "" OR
                                 PERSONS.Marital = ? 
                                 THEN "U"
                                 ELSE ENTRY(INTEGER(PERSONS.Marital), "S,M,M,M,M,U,U,U,U"))
         SMAMVI.PIN        = POLCOM.InsPIN
         SMAMVI.SingleDriver = no
         SMAMVI.ClaimExp   = "0"        /* Consider No Experience for Now */
         .

  CASE LC_CMP:            /* Comprehensive Cover? */
       WHEN "Y" THEN DO:      /* Yes */
            ASSIGN SMAMVI.CoverType   = "C"
                   SMAMVI.TPLCover    = LC_CMPT
                   SMAMVI.SOSCover    = (IF LC_CMPS = "A" 
                                            THEN no ELSE (LC_CMPS = "Y"))
                   SMAMVI.SOSPrem     = (IF SMAMVI.SOSCover THEN LD_CMPSP ELSE 0)
                   SMAMVI.UnlimitedBI = (IF LC_CMPTB = "A" 
                                            THEN no ELSE (LC_CMPTB = "Y")).
        END.
       OTHERWISE DO:          /* No, Then TPL or Body Injury */
            ASSIGN SMAMVI.CoverType   = "T"
                   SMAMVI.TPLCover    = LC_CMPT
                   SMAMVI.SOSCover    = (IF LC_BSOS = "A" 
                                            THEN no ELSE (LC_BSOS = "Y"))
                   SMAMVI.SOSPrem     = (IF SMAMVI.SOSCover THEN LD_BSOSP ELSE 0).
        END.
  END CASE.

  /* Set Driver's Claim Experience Below
         Note: To be coded later                */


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

DO WITH FRAME MAIN-FRAME:
    RUN SetCombo  (CB_ClaimExp:Handle).
    RUN SetCombo  (CB_Class:Handle).
    RUN SetCombo  (CB_Deductible:Handle).
    RUN SetCombo  (CB_Milage:Handle).
    RUN SetCombo  (CB_Occupation:Handle).
    RUN SetCombo  (CB_Passengers:Handle).
    RUN SetCombo  (CB_TPLSI:Handle).
    RUN SetCombo  (CB_Type:Handle).
    RUN SetCombo  (CB_Usage:Handle).  
    
    ASSIGN LC_CurCode  = XLC_PolCurDesc           /* Proposal C/Y       */
           LC_CurCode1 = "in " + XLC_PolCurDesc
           LC_PCurCode = "in " + XLC_LimCurDesc   /* Product Limits C/Y */
           SMAMVI.CoverType:SENSITIVE = yes.
    RUN lib\GetPName.p (SMAMVI.PIN, no, OUTPUT LC_InsuredName).
    DISABLE {&LIST-1}.
    DISPLAY {&LIST-1}
            {&LIST-2}.
    
    ASSIGN LC_Message:SENSITIVE = yes.
    
    IF P_Action = "View" OR 
       (SMAMVI.ManualRating AND NOT LL_3UWMember) THEN DO:
       ASSIGN B_Done:Label = "Done"
              B_Done:HELP  = "Exit".
       IF P_Action <> "View" THEN DO:
          RUN InvalidMsg ("You may Not Edit This Risk, since" + CRLF +
                          "it is Manually Rated.").
          DISABLE {&LIST-2}.
       END.
       RETURN.
    END.
    
    DISPLAY {&LIST-3}.
    ENABLE  {&LIST-3}.

    ASSIGN B_Done:LABEL = "Save"
           B_Done:HELP  = "Save Record and Exit"
           B_Done:SENSITIVE = no
           SMAMVI.ManualRating:SENSITIVE = LL_3UWMember.
           
    IF NOT SMAMVI.SingleDriver THEN DO:
       ASSIGN SMAMVI.DriverName:SENSITIVE = no.
    END.
    CASE SMAMVI.CoverType:
         WHEN "C" THEN DO:    /* Comprehensive Cover */
               ASSIGN CB_TPLSI:SENSITIVE = no
                      SMAMVI.UnlimitedBI:SENSITIVE = ({&AR-ULIMITED-BI} = "A") /* Ask */
                      SMAMVI.SOSCover:SENSITIVE    = ({&AR-SOS-COVER}  = "A") /* Ask */
                      SMAMVI.SOSCover:SCREEN-VALUE = (IF {&AR-SOS-COVER} = "Y" THEN "yes" ELSE "no")
                      CB_Deductible:SENSITIVE      = yes
                      SMAMVI.HoldUp:SENSITIVE      = yes
                      SMAMVI.Theft:SENSITIVE       = yes.
          END.
         WHEN "T" THEN DO:    /* TPL Cover */
               ASSIGN CB_TPLSI:SENSITIVE           = yes
                      SMAMVI.UnlimitedBI:SENSITIVE = yes
                      SMAMVI.SOSCover:SENSITIVE    = ({&TPL-SOS-COVER}  = "A") /* Ask */
                      CB_Deductible:SENSITIVE      = no
                      SMAMVI.HoldUp:SENSITIVE      = no
                      SMAMVI.Theft:SENSITIVE       = no.
          END.
         WHEN "B" THEN DO:    /* BODY INJURY Cover */
               ASSIGN CB_TPLSI:SENSITIVE           = yes
                      SMAMVI.UnlimitedBI:SENSITIVE = yes
                      SMAMVI.SOSCover:SENSITIVE    = no
                      CB_Deductible:SENSITIVE      = no
                      SMAMVI.HoldUp:SENSITIVE      = no
                      SMAMVI.Theft:SENSITIVE       = no.
          END.
    END CASE.
    ASSIGN LI_NbrErr:LABEL = (IF LL_3UWMember THEN "Warnings" ELSE "Errors").
    
    RUN SetWidgets.
    
    APPLY "ENTRY" TO SMAMVI.SingleDriver.
END.  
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
  DISPLAY LI_PIN LC_PINName LC_Product LC_CurCode LI_RiskNo LC_InsuredName 
          LI_Age CB_Occupation CB_Milage CB_ClaimExp CB_Class LC_CurCode1 
          CB_Usage CB_Type LC_PCurCode LI_NbrErr CB_TPLSI LC_Message 
          CB_Passengers CB_Deductible 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Inception 
          POLCOM.Product POLCOM.Proposal POLCOM.Expiry POLCOM.Nbr_Risks 
          POLCOM.Src_of_Bus 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SMAMVI THEN 
    DISPLAY SMAMVI.CoverType SMAMVI.SingleDriver SMAMVI.PIN SMAMVI.Gender 
          SMAMVI.DriverName SMAMVI.BirthYear SMAMVI.Marital SMAMVI.LicenseNo 
          SMAMVI.LicenseYear SMAMVI.BrandName SMAMVI.HorsePower SMAMVI.YearMade 
          SMAMVI.MarketValue SMAMVI.PlateNo SMAMVI.MotorNo SMAMVI.ChassisNo 
          SMAMVI.ManualRating SMAMVI.UnlimitedBI SMAMVI.TPLPrem SMAMVI.PsgrPrem 
          SMAMVI.SOSCover SMAMVI.SOSPrem SMAMVI.FirePrem SMAMVI.Theft 
          SMAMVI.TheftPrem SMAMVI.HoldUp SMAMVI.HoldUpPrem SMAMVI.CmprPrem 
          SMAMVI.TotalPrem 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE SMAMVI.SingleDriver SMAMVI.PIN SMAMVI.Gender SMAMVI.DriverName 
         SMAMVI.BirthYear SMAMVI.Marital SMAMVI.LicenseNo SMAMVI.LicenseYear 
         CB_Occupation CB_Milage CB_ClaimExp SMAMVI.BrandName CB_Class 
         SMAMVI.HorsePower SMAMVI.YearMade SMAMVI.MarketValue CB_Usage CB_Type 
         SMAMVI.PlateNo SMAMVI.MotorNo SMAMVI.ChassisNo SMAMVI.ManualRating 
         CB_TPLSI SMAMVI.UnlimitedBI LC_Message CB_Passengers CB_Deductible 
         SMAMVI.SOSCover SMAMVI.FirePrem SMAMVI.Theft SMAMVI.HoldUp B_Reports 
         B_Help B_Done 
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
    RUN GetParChar ("ACY",   OUTPUT {&BASIC-CY}          ).  /* Basic Currency Code               */
    RUN GetParDec  ("ATBP",  OUTPUT {&TPL-BASIC-PREMIUM} ).  /* TPL Basic Premium                 */
    RUN GetParDec  ("ATMP",  OUTPUT {&TPL-MIN-PREMIUM}   ).  /* - TPL Minimum Premium             */
    RUN GetParDec  ("AUBI",  OUTPUT {&ULIMITED-BI}       ).  /* Unlimited Body Injury Loading     */
    RUN GetParChar ("BSOS",  OUTPUT {&TPL-SOS-COVER}     ).  /* TPL SOS Cover Exists?             */
    RUN GetParDec  ("BSOSP", OUTPUT {&TPL-SOS-PREMIUM}   ).  /* - TPL SOS Cover Premium           */
    RUN GetParChar ("CMP",   OUTPUT {&ALL-RISKS-COVER}   ).  /* Comprehensive Coverage?           */
    RUN GetParDec  ("CMPA",  OUTPUT {&AR-MAX-VEH-AGE}    ).  /* - Comprehensive Max. Vehicle Age  */
    RUN GetParDec  ("CMPR",  OUTPUT {&AR-BASIC-RATE}     ).  /* - Comprehensive Basic Rate        */
    RUN GetParDec  ("CMPRM", OUTPUT {&AR-MIN-PREMIUM}    ).  /* - Comprehensive Minimum Premium   */
    RUN GetParChar ("CMPS",  OUTPUT {&AR-SOS-COVER}      ).  /* - Comprehensive SOS Cover?        */
    RUN GetParDec  ("CMPSP", OUTPUT {&AR-SOS-PREMIUM}    ).  /* - Comprehensive SOS Cover Premium */
    RUN GetParChar ("CMPT",  OUTPUT {&AR-TPL-COVER}      ).  /* - Comprehensive TPL Coverage      */
    RUN GetParChar ("CMPTB", OUTPUT {&AR-ULIMITED-BI}    ).  /* - Comprehensive Body Injury?      */
    RUN GetParDec  ("DAFIR", OUTPUT {&FIRE-RATE}         ).  /* - Fire Coverage Basic Rate        */
    RUN GetParDec  ("DTFTR", OUTPUT {&THEFT-RATE}        ).  /* - Theft Coverage Basic Rate       */
    RUN GetParDec  ("DTFTS", OUTPUT {&THEFT-MIN-PREM}    ).  /* - Theft Cover Minimum Premium     */
    RUN GetParDec  ("EHLDR", OUTPUT {&HOLDUP-RATE}       ).  /* - Hold-Up Cover Basic Rate        */
    RUN GetParDec  ("EHLDS", OUTPUT {&HOLDUP-MIN-PREM}   ).  /* - Hold-Up Cover Minimum Premium   */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseWindow MAIN-WIN 
PROCEDURE InitialiseWindow :
/* -----------------------------------------------------------
  Purpose:     
  ParChars:  <none>
  Notes:       
------------------------------------------------------------- */
 DO WITH FRAME MAIN-FRAME:
   &IF DEFINED(UIB_is_Running) NE 0 &THEN
    HIDE FRAME DEBUG-FRAME.
   &ENDIF
    ASSIGN LL_WORK = LC_Message:MOVE-AFTER(SMAMVI.TotalPrem:Handle)
           LL_WORK = Bn_Compute:MOVE-AFTER(SMAMVI.CmprPrem:Handle)
           LL_WORK = SMAMVI.ManualRating:MOVE-AFTER(LC_Message:Handle)
           LL_Work = CB_TPLSI:MOVE-AFTER(SMAMVI.ChassisNo:Handle).

    RUN ListItems  (CB_ClaimExp:Handle,     SMAMVI.ClaimExp, "V").
    RUN ListItems  (CB_Class:Handle,        SMAMVI.VehClass, "V").
    RUN ListItems  (CB_Deductible:Handle,   SMAMVI.DeductCode, "V").
    RUN ListItems  (CB_Milage:Handle,       SMAMVI.AvgMilage, "V").
    RUN ListItems  (CB_Occupation:Handle,   SMAMVI.OccupClass, "V").
    RUN ListItems  (CB_Passengers:Handle,   SMAMVI.PsgrSI, "V").
    RUN ListItems  (CB_TPLSI:Handle,        SMAMVI.TPLCover, "V").
    RUN ListItems  (CB_Type:Handle,         SMAMVI.VehType, "V").
    RUN ListItems  (CB_Usage:Handle,        SMAMVI.VehUsage, "V").

    /* Other Widgets */
    ASSIGN LC_Message = XLC_Message
           LI_Age  = (IF SMAMVI.BirthYear = 0 
                        THEN 0 
                        ELSE (YEAR(POLCOM.Inception) - SMAMVI.BirthYear))
           LC_Work = STRING(LI_Age,"99").
    
    RUN OtherWidget (SMAMVI.BirthYear:Handle,    LC_Work, "R").
    RUN OtherWidget (SMAMVI.Gender:Handle,       SMAMVI.Gender, "V").
    ASSIGN LC_Work = STRING(SMAMVI.HorsePower,"99").
    RUN OtherWidget (SMAMVI.HorsePower:Handle,   LC_Work, "R").
    ASSIGN LC_Work = STRING((IF SMAMVI.LicenseYear = 0 
                                THEN 0
                                ELSE (YEAR(POLCOM.Inception) - SMAMVI.LicenseYear))
                             ,"99").
    RUN OtherWidget (SMAMVI.LicenseYear:Handle,  LC_Work, "R").
    RUN OtherWidget (SMAMVI.Marital:Handle,      SMAMVI.Marital, "V").
    
    ASSIGN LC_Work = (IF SMAMVI.SingleDriver THEN "S" ELSE "M").
    RUN OtherWidget (SMAMVI.SingleDriver:Handle, LC_Work, "V").
    
    ASSIGN LI_Work = (IF SMAMVI.YearMade = 0 
                         THEN 0
                         ELSE (YEAR(POLCOM.Inception) - SMAMVI.YearMade))
           LI_Work = MAXIMUM (LI_Work, 0)
           LC_Work = STRING(LI_Work, "99").
    RUN OtherWidget (SMAMVI.YearMade:Handle,     LC_Work, "R").

    ASSIGN LC_Work = (IF SMAMVI.Theft THEN SMAMVI.VehClass ELSE "").
    RUN OtherWidget (SMAMVI.Theft:Handle,        LC_Work, "V").

    ASSIGN LC_Work = (IF SMAMVI.HoldUp THEN SMAMVI.VehClass ELSE "").
    RUN OtherWidget (SMAMVI.HoldUp:Handle,       LC_Work, "V").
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
DEF INPUT PARAMETER PL_CreateCovers AS LOG   NO-UNDO.
DEF VAR LD_SumInsured               AS DEC   NO-UNDO.
DEF VAR LD_Prem                     AS DEC   NO-UNDO.
DEF VAR LD_Rate                     AS DEC   NO-UNDO.
DEF VAR LC_TPLNotes                 AS CHAR  NO-UNDO.
DEF VAR LC_ARNotes                  AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}
          SMAMVI.ClaimExp     = ENTRY(2, CB_ClaimExp:PRIVATE-DATA,   "|")
          SMAMVI.OccupClass   = ENTRY(2, CB_Occupation:PRIVATE-DATA, "|")
          SMAMVI.AvgMilage    = ENTRY(2, CB_Milage:PRIVATE-DATA,     "|")
          SMAMVI.VehClass     = ENTRY(2, CB_Class:PRIVATE-DATA,      "|")
          SMAMVI.VehUsage     = ENTRY(2, CB_Usage:PRIVATE-DATA,      "|")
          SMAMVI.VehType      = ENTRY(2, CB_Type:PRIVATE-DATA,       "|")
          SMAMVI.TPLCover     = ENTRY(2, CB_TPLSI:PRIVATE-DATA,      "|")
          SMAMVI.PsgrSI       = ENTRY(2, CB_Passengers:PRIVATE-DATA, "|")
          SMAMVI.DeductCode   = ENTRY(2, CB_Deductible:PRIVATE-DATA, "|")
          SMAMVI.NbrErr       = LI_NbrErr.
   
   IF NOT PL_CreateCovers THEN RETURN "".
   
   /* Update TEMPSTR Records:
             CVR-TPL          "TPL"
             CVR-SOS          "SOS"
             CVR-PASSENGERS   "PSG"
             CVR-ALL-RISKS    "CMP"
             CVR-FIRE         "FIR"
             CVR-THEFT        "TFT"
             CVR-HOLD-UP      "HLD"
   */
   
   ASSIGN XLC_Message = LC_Message.
   
   IF SMAMVI.CoverType <> "C" THEN DO:    /* NOT Comprehensive */
      /* TPL or BI Cover */
      ASSIGN LD_SumInsured = ROUND(DECIMAL(REPLACE(CB_TPLSI:SCREEN-VALUE,",",""))
                                             * {&TO-POLICY-RATE}, 0)
             LD_Prem       = ROUND(SMAMVI.TPLPrem * {&TO-POLICY-RATE}, 0).
      CASE POLCOM.Lang:
           WHEN "0" THEN /* English */
                LC_TPLNotes = "- Deductible: " + 
                              (IF CB_Deductible:SCREEN-VALUE <> ?
                                  THEN CB_Deductible:SCREEN-VALUE 
                                  ELSE "None.") +
                              (IF SMAMVI.UnlimitedBI 
                                  THEN (CRLF + "- Unlimited Body Injury.")
                                  ELSE "") +
                              (IF SMAMVI.SOSCover
                                  THEN (CRLF + "- SOS Cover included.")
                                  ELSE "").
           WHEN "1" THEN /* French */
                LC_TPLNotes = "- Franchise: " + 
                              (IF CB_Deductible:SCREEN-VALUE <> ?
                                  THEN CB_Deductible:SCREEN-VALUE 
                                  ELSE "Aucune.") +
                              (IF SMAMVI.UnlimitedBI 
                                  THEN (CRLF + "- Dommages Corporels Illim5t‚s.")
                                  ELSE "") +
                              (IF SMAMVI.SOSCover
                                  THEN (CRLF + "- Couverture SOS incluse.")
                                  ELSE "").
           WHEN "2" THEN /* Arabic */
                LC_TPLNotes = "- Deductible: " + 
                              (IF CB_Deductible:SCREEN-VALUE <> ?
                                  THEN CB_Deductible:SCREEN-VALUE 
                                  ELSE "None.") +
                              (IF SMAMVI.UnlimitedBI 
                                  THEN (CRLF + "- Unlimited Body Injury.")
                                  ELSE "") +
                              (IF SMAMVI.SOSCover
                                  THEN (CRLF + "- SOS Cover included.")
                                  ELSE "").
      END CASE.

      RUN SetCover ({&CVR-TPL}, LD_SumInsured, 0, LD_Prem, LC_TPLNotes).
   END.
   ELSE DO:                               /* Comprehensive */
      /* TPL Cover */
      ASSIGN LD_SumInsured = ROUND(DECIMAL(REPLACE(CB_TPLSI:SCREEN-VALUE,",",""))
                                             * {&TO-POLICY-RATE}, 0)
             LD_Prem       = ROUND(SMAMVI.TPLPrem * {&TO-POLICY-RATE}, 0).
      CASE POLCOM.Lang:
           WHEN "0" THEN ASSIGN /* English */
                LC_TPLNotes = "- Deductible: None." + 
                              (IF SMAMVI.UnlimitedBI 
                                  THEN (CRLF + "- Unlimited Body Injury.")
                                  ELSE "") +
                              (IF SMAMVI.SOSCover
                                  THEN (CRLF + "- SOS Cover included.")
                                  ELSE "")
                LC_ARNotes  = "- Deductible: " + 
                              (IF CB_Deductible:SCREEN-VALUE <> ?
                                  THEN CB_Deductible:SCREEN-VALUE 
                                  ELSE "None.").
           WHEN "1" THEN ASSIGN /* French */
                LC_TPLNotes = "- Franchise: Aucune." + 
                              (IF SMAMVI.UnlimitedBI 
                                  THEN (CRLF + "- Dommages Corporels Illim5t‚s.")
                                  ELSE "") +
                              (IF SMAMVI.SOSCover
                                  THEN (CRLF + "- Couverture SOS incluse.")
                                  ELSE "")
                LC_ARNotes  = "- Franchise: " + 
                              (IF CB_Deductible:SCREEN-VALUE <> ?
                                  THEN CB_Deductible:SCREEN-VALUE 
                                  ELSE "Aucune.").
           WHEN "2" THEN ASSIGN /* Arabic */
                LC_TPLNotes = "- Deductible: None." + 
                              (IF SMAMVI.UnlimitedBI 
                                  THEN (CRLF + "- Unlimited Body Injury.")
                                  ELSE "") +
                              (IF SMAMVI.SOSCover
                                  THEN (CRLF + "- SOS Cover included.")
                                  ELSE "")
                LC_ARNotes  = "- Deductible: " + 
                              (IF CB_Deductible:SCREEN-VALUE <> ?
                                  THEN CB_Deductible:SCREEN-VALUE 
                                  ELSE "None.").
      END CASE.
      RUN SetCover ({&CVR-TPL}, LD_SumInsured, 0, LD_Prem, LC_TPLNotes).

      /* ALL-RISKS Cover */
      ASSIGN LD_SumInsured = ROUND(SMAMVI.MarketValue * {&TO-POLICY-RATE}, 0)
             LD_Prem       = ROUND(SMAMVI.CmprPrem    * {&TO-POLICY-RATE}, 0)
             LD_Rate       = ROUND(LD_Prem * 1000 / LD_SumInsured,3).
      RUN SetCover ({&CVR-ALL-RISKS}, LD_SumInsured, LD_Rate, LD_Prem, LC_ARNotes).

      IF SMAMVI.FirePrem > 0 THEN DO:
         ASSIGN LD_Prem       = ROUND(SMAMVI.FirePrem    * {&TO-POLICY-RATE}, 0)
                LD_Rate       = ROUND(LD_Prem * 1000 / LD_SumInsured,3).
         IF SMAMVI.DeductCode = "0" THEN
            ASSIGN LC_ARNotes = "0,0,0".    /* No Deductible */
         ELSE 
            ASSIGN LC_ARNotes = "1,0," + 
                     REPLACE(CB_Deductible:SCREEN-VALUE,",","") + /* Deductible */
                     ",".      /* SMAData */
         RUN SetCover ({&CVR-FIRE}, LD_SumInsured, LD_Rate, LD_Prem, LC_ARNotes).
      END.

      IF SMAMVI.Theft THEN DO:
         ASSIGN LD_Prem  = ROUND(SMAMVI.TheftPrem * {&TO-POLICY-RATE}, 0)
                LD_Rate  = ROUND(LD_Prem * 1000 / LD_SumInsured,3).         
         RUN SetCover ({&CVR-THEFT}, LD_SumInsured, LD_Rate, LD_Prem, "").
      END.
      IF SMAMVI.HoldUp THEN DO:
         ASSIGN LD_Prem  = ROUND(SMAMVI.HoldUpPrem * {&TO-POLICY-RATE}, 0)
                LD_Rate  = ROUND(LD_Prem * 1000 / LD_SumInsured,3).         
         RUN SetCover ({&CVR-HOLD-UP}, LD_SumInsured, LD_Rate, LD_Prem, "").
      END.
   END.
   
   IF SMAMVI.SOSCover THEN DO:
      ASSIGN LD_Prem = ROUND(SMAMVI.SOSPrem * {&TO-POLICY-RATE}, 0).
      RUN SetCover ({&CVR-SOS}, 0, 0, LD_Prem, "").
   END.

   IF SMAMVI.PsgrPrem > 0 THEN DO:
      ASSIGN LD_SumInsured = ROUND(DECIMAL(REPLACE(CB_Passengers:SCREEN-VALUE,",",""))
                                              * {&TO-POLICY-RATE}, 0)
             LD_Prem  = ROUND(SMAMVI.PsgrPrem * {&TO-POLICY-RATE}, 0).
      RUN SetCover ({&CVR-PASSENGERS}, LD_SumInsured, 0, LD_Prem, "").
   END.

   LC_Work = (IF SMAMVI.CoverType <> "C" THEN "1" ELSE "2").
   RUN CreateCovers (LC_Work).
   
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
   IF PRODUCT.Group_Pol THEN 
      ASSIGN SMAMVI.PIN:SENSITIVE = yes
             SMAMVI.PIN:FGCOLOR   = 1
             SMAMVI.PIN:BGCOLOR   = 15.
   ELSE
      ASSIGN SMAMVI.PIN:SENSITIVE = no
             SMAMVI.PIN:FGCOLOR   = 14
             SMAMVI.PIN:BGCOLOR   = 7.   

   IF SMAMVI.ManualRating:SCREEN-VALUE = "yes" THEN DO:
      ASSIGN SMAMVI.CmprPrem:SENSITIVE   = (SMAMVI.CoverType = "C")
               SMAMVI.CmprPrem:FGCOLOR   = 4
               SMAMVI.CmprPrem:BGCOLOR   = 15
             SMAMVI.FirePrem:SENSITIVE   = (SMAMVI.CoverType = "C")
               SMAMVI.FirePrem:FGCOLOR   = 4
               SMAMVI.FirePrem:BGCOLOR   = 15
             SMAMVI.TheftPrem:SENSITIVE  = (SMAMVI.Theft:SCREEN-VALUE = "yes")
               SMAMVI.TheftPrem:FGCOLOR  = 4
               SMAMVI.TheftPrem:BGCOLOR  = 15
             SMAMVI.HoldUpPrem:SENSITIVE = (SMAMVI.HoldUp:SCREEN-VALUE = "yes")
               SMAMVI.HoldUpPrem:FGCOLOR = 4
               SMAMVI.HoldUpPrem:BGCOLOR = 15
             SMAMVI.TPLPrem:SENSITIVE    = (SMAMVI.CoverType <> "C")
               SMAMVI.TPLPrem:FGCOLOR    = 4
               SMAMVI.TPLPrem:BGCOLOR    = 15
             SMAMVI.PsgrPrem:SENSITIVE   = (CB_Passengers:SCREEN-VALUE <> "Not Applicable")
               SMAMVI.PsgrPrem:FGCOLOR   = 4
               SMAMVI.PsgrPrem:BGCOLOR   = 15
             SMAMVI.SOSPrem:SENSITIVE    = (SMAMVI.SOSCover:SCREEN-VALUE = "yes")
               SMAMVI.SOSPrem:FGCOLOR    = 4
               SMAMVI.SOSPrem:BGCOLOR    = 15.
   END.
   ELSE DO:
      ASSIGN SMAMVI.CmprPrem:SENSITIVE   = no
               SMAMVI.CmprPrem:FGCOLOR   = 14
               SMAMVI.CmprPrem:BGCOLOR   = 7
             SMAMVI.FirePrem:SENSITIVE   = no
               SMAMVI.CmprPrem:FGCOLOR   = 14
               SMAMVI.CmprPrem:BGCOLOR   = 7
             SMAMVI.TheftPrem:SENSITIVE  = no
               SMAMVI.TheftPrem:FGCOLOR  = 14
               SMAMVI.TheftPrem:BGCOLOR  = 7
             SMAMVI.HoldUpPrem:SENSITIVE = no
               SMAMVI.HoldUpPrem:FGCOLOR = 14
               SMAMVI.HoldUpPrem:BGCOLOR = 7
             SMAMVI.TPLPrem:SENSITIVE    = no
               SMAMVI.TPLPrem:FGCOLOR    = 14
               SMAMVI.TPLPrem:BGCOLOR    = 7
             SMAMVI.PsgrPrem:SENSITIVE   = no
               SMAMVI.PsgrPrem:FGCOLOR   = 14
               SMAMVI.PsgrPrem:BGCOLOR   = 7
             SMAMVI.SOSPrem:SENSITIVE    = no
               SMAMVI.SOSPrem:FGCOLOR    = 14
               SMAMVI.SOSPrem:BGCOLOR    = 7.
   END.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


