&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-SUBFYL FOR SUBFYL.
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  acc\Subfyl.w
      PURPOSE:  Insurance Subscrptions 
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE FORCE-FIRST-UW   no
&SCOPED-DEFINE MODULE           SUBFYL
&SCOPED-DEFINE MAIN-TABLE       SUBFYL
&SCOPED-DEFINE MAIN-WHERE       WHERE SUBFYL.Product = LC_Product AND SUBFYL.Policy_No >= LI_PolicyFrom ~
 AND SUBFYL.Policy_No <= LI_PolicyTo NO-LOCK, EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo
&SCOPED-DEFINE MAIN-By-1        BY SUBFYL.Issued DESCENDING
/* &SCOPED-DEFINE MAIN-VALIDATE     insur\Polcom.vld */
/* &SCOPED-DEFINE MANDATORY-LIST */
/* &SCOPED-DEFINE RETURN-LIST   */
&SCOPED-DEFINE CAPS-LIST        LC_Product
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER POLICY-RECID AS RECID.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR POLICY-RECID AS RECID NO-UNDO.
      FIND FIRST POLCOM WHERE POLCOM.Pol_SerNo = 706633 NO-LOCK NO-ERROR.
      IF AVAILABLE POLCOM  THEN POLICY-RECID = RECID(POLCOM).
                           ELSE POLICY-RECID = ?.
   END.
&ENDIF


{incl\TM-InitX.i}
{incl\GetProg.i}

DEF VAR LL_CanEdit    AS LOG  NO-UNDO.
DEF VAR LL_1UWMember  AS LOG  NO-UNDO.
DEF VAR LL_2UWMember  AS LOG  NO-UNDO.
DEF VAR LL_3UWMember  AS LOG  NO-UNDO.
DEF VAR LI_UWLevel    AS INT  NO-UNDO.

DEF VAR LC_CC_Short   LIKE CURRENCY.Cur_Short NO-UNDO.
DEF VAR LC_Products   AS CHAR NO-UNDO.
DEF VAR LC_PROD_CODES AS CHAR NO-UNDO.
DEF VAR LI_PolicyFrom AS INT  NO-UNDO.
DEF VAR LI_PolicyTo   AS INT  NO-UNDO.
DEF VAR LC_OldAction  AS CHAR NO-UNDO.
DEF VAR LC_Pyramid    AS CHAR NO-UNDO.
DEF VAR LC_AccPINName AS CHAR NO-UNDO.
DEF VAR LI_AgtPIN     AS INT  NO-UNDO.
DEF VAR LI_Errors     AS INT  NO-UNDO.
DEF VAR LC_Errors     AS CHAR NO-UNDO.
DEF VAR LD_WDate      AS DATE NO-UNDO.
DEF VAR LC_PolStatus  AS CHAR NO-UNDO.
DEF VAR P_Action      AS CHAR NO-UNDO.
DEF VAR LC_Action     AS CHAR NO-UNDO.
DEF VAR LC_Focus      AS CHAR INIT "M" NO-UNDO.
DEF VAR LL_Choice     AS LOG  NO-UNDO.
DEF VAR MAIN-REC      AS RECID         NO-UNDO.
DEF VAR POL-REC       AS RECID         NO-UNDO.
DEF VAR LH_Work       AS WIDGET-HANDLE NO-UNDO.
DEF VAR LC_CardName   AS CHAR  NO-UNDO.
DEF VAR LL_DeclPolicy AS LOG   NO-UNDO.
DEF VAR LI_DeclPolicy AS INT   NO-UNDO.   
DEF VAR LL_AllowSinglePremium AS LOG   NO-UNDO.
DEF VAR LL_OldGroupImage  AS LOG   NO-UNDO.
DEF VAR LL_CanChangeCom   AS LOG   NO-UNDO.

DEF VAR LC_FileName AS CHAR  NO-UNDO.
DEF VAR LC_Program  AS CHAR  NO-UNDO.
DEF VAR LR_RecID    AS RECID NO-UNDO.
DEF VAR LL_NoSubFyl AS LOG   NO-UNDO.
DEF VAR LD_CYRatDif AS DEC   NO-UNDO.
DEF VAR LI_CurDec   AS INT   NO-UNDO.
 DEF VAR zplate      AS CHAR NO-UNDO.
DEF VAR iplate      AS INT  NO-UNDO.
DEF VAR lerror      AS LOG  NO-UNDO.

DEF VAR TEMP_DOCTYPE AS CHAR NO-UNDO.
DEF VAR TEMP_POLSERNO AS INT NO-UNDO.
DEF VAR TEMP_SUBSERNO AS INT NO-UNDO.


DEF VAR LD_VALUE       AS DEC   NO-UNDO.

DEF VAR LC_CHOSENCATEG AS CHAR  NO-UNDO.
DEF VAR LC_CHOSENSI    AS CHAR  NO-UNDO.
DEF VAR LC_CHOSENdate  AS CHAR  NO-UNDO.

DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
DEF VAR LC_RepName          AS CHAR     NO-UNDO.
DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
DEF VAR LC_TITLE            AS CHAR     NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
/*DEF VAR LI_Copies           AS INT      NO-UNDO.*/
DEF VAR PB_NRecords         AS INT      NO-UNDO.
DEF VAR LC_STATUS1          AS CHAR     NO-UNDO.
DEF VAR lc_uhcode           AS CHAR     NO-UNDO.
DEF VAR lc_count            AS INT     NO-UNDO.

DEF VAR LD_NetFirst     AS DEC   NO-UNDO.
DEF VAR LD_ChargesFirst AS DEC   NO-UNDO.
DEF VAR LD_CostFirst    AS DEC   NO-UNDO.
DEF VAR LD_FixedFirst   AS DEC   NO-UNDO.
DEF VAR LD_StampsFirst  AS DEC   NO-UNDO.
DEF VAR LD_TaxFirst     AS DEC   NO-UNDO.
DEF VAR LD_TotalFirst   AS DEC   NO-UNDO.
DEF VAR LD_LCNet        AS DEC   NO-UNDO.
DEF VAR LD_LCCharges    AS DEC   NO-UNDO.
DEF VAR LD_LCCost       AS DEC   NO-UNDO.
DEF VAR LD_LCFixed      AS DEC   NO-UNDO.
DEF VAR LD_LCStamps     AS DEC   NO-UNDO.
DEF VAR LD_LCTax       AS DEC   NO-UNDO.
DEF VAR LD_LCTotal      AS DEC   NO-UNDO.
DEF VAR LC_SubType      AS CHAR  NO-UNDO.
DEF VAR LI_EndorsNo     AS INT   NO-UNDO.
DEF VAR LC_SubStatus    AS CHAR  NO-UNDO.
DEF VAR LC_PaidIn       AS CHAR  NO-UNDO.
DEF VAR LC_Collector    AS CHAR  NO-UNDO. 
DEF VAR LL_CanModManSub AS LOG   NO-UNDO.

DEF VAR EXPIRYsub       AS DATE  NO-UNDO.

DEF VAR COMRATEsub      AS DEC   NO-UNDO.
DEF VAR LI_COVERSI      AS INT   NO-UNDO.

DEF VAR MECH_date       AS date  NO-UNDO.
DEF VAR li_i            AS INT   NO-UNDO.
DEF VAR cComType AS CHAR NO-UNDO.

DEF TEMP-TABLE T-MEC NO-UNDO
    FIELD NFROM  AS INT
    FIELD NTO    AS INT
    FIELD CCODE  AS CHAR
    FIELD CMONTH AS CHAR
    INDEX NTO NTO
    INDEX NFROM NFROM.
DEF TEMP-TABLE T-PRM NO-UNDO
    FIELD T-CODE  AS CHAR
    FIELD T-DESC  AS CHAR
    FIELD T-VALUE AS INT.
    
DEF TEMP-TABLE T-categ NO-UNDO
    FIELD categ  AS CHAR
    FIELD si     AS CHAR
    FIELD I_SI   AS dec
    FIELD MinPrem AS dec.
    

DEF TEMP-TABLE T-excel NO-UNDO
    FIELD T-product          AS CHAR
    FIELD T-policy_no        AS INT
    FIELD T-Endors_No        AS INT 
    FIELD T-LC_Total         AS DEC
    FIELD T-Inception        AS DATE
    FIELD T-EXPIRY           AS DATE
    FIELD T-wording         AS CHAR
    FIElD T-NAME             AS CHAR
    FIELD T-ADDRESS          AS CHAR
    FIELD T-BrandName        AS CHAR    
    FIELD T-TIRAZ            AS CHAR 
    FIELD T-USAGE            AS CHAR
    FIELD T-ChassisNo        AS CHAR
    FIELD T-HorsePower       AS INT
    FIELD T-MotorNo          AS CHAR
    FIELD T-NbrSeats         AS INT
    FIELD T-PlateNo          AS CHAR
    FIELD T-YearMade         AS INT 
    FIELD T-agt_code         AS CHAR
    index t-product t-policy_no.           

DEF TEMP-TABLE T-PREMIUM NO-UNDO
    FIELD T-CURCODE      AS CHAR
    FIELD T-ACCDEST      AS CHAR
    FIELD T-FCAMT        AS DEC
    FIELD T-LCAMT        AS DEC
    FIELD T-CCAMT        AS DEC
    INDEX T-CURCODE T-ACCDEST .


DEFINE BUFFER c-SUBFYL   FOR SUBFYL.
DEFINE BUFFER BUF-POLCOM FOR POLCOM.
DEFINE BUFFER X-POLCOM   FOR polcom.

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
&Scoped-define INTERNAL-TABLES SUBFYL POLCOM

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW SUBFYL.Policy_No SUBFYL.Endors_No ~
GetSubType(SUBFYL.Sub_Type) SUBFYL.Issued 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = LC_Product ~
 AND SUBFYL.Policy_No >= LI_PolicyFrom ~
 AND SUBFYL.Policy_No <= LI_PolicyTo NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK ~
    BY SUBFYL.Issued DESCENDING ~
       BY SUBFYL.Endors_No DESCENDING
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = LC_Product ~
 AND SUBFYL.Policy_No >= LI_PolicyFrom ~
 AND SUBFYL.Policy_No <= LI_PolicyTo NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK ~
    BY SUBFYL.Issued DESCENDING ~
       BY SUBFYL.Endors_No DESCENDING.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW SUBFYL POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW SUBFYL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_Reports ~
B_HELP B_Done LC_Product CB_Product LI_PolicyNo LL_ExternalPolicy MAIN-BRW ~
LC_Source LL_IsIssued BTN_comfile BN_PiadUp Bn_Manual LC_PayMode LC_WhoPays ~
Bn_Receipt BTN_CERTIFICATES 
&Scoped-Define DISPLAYED-FIELDS SUBFYL.AgencyNo 
&Scoped-define DISPLAYED-TABLES SUBFYL
&Scoped-define FIRST-DISPLAYED-TABLE SUBFYL
&Scoped-Define DISPLAYED-OBJECTS LC_Product CB_Product LI_PolicyNo LC_MName ~
LL_ExternalPolicy LC_Source LL_IsIssued LC_PayMode LC_WhoPays LC_LocalCY ~
LD_ChgPct cAgency LC_AgtCode LC_AgentName cComBasis LD_Discount ~
LD_AddDiscount LI_Holder LC_HolderName LI_InsPIN LC_InsuredName LI_Holder1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 Bn_ChangeCom cAgency LC_AgentName LC_HolderName ~
LC_InsuredName LC_CreditCardNo LC_AccountName 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetSubType MAIN-WIN 
FUNCTION GetSubType RETURNS CHARACTER
  ( INPUT cSubType  AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_BornDead 
     LABEL "Cancel Receipt as Born Dead" 
     SIZE 32.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ChangeCom 
     LABEL "Commission":L 
     SIZE 27.8 BY 1.14 TOOLTIP "Change Commission"
     FONT 4.

DEFINE BUTTON bn_Devbdead 
     LABEL "KPP Born Dead" 
     SIZE 21.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Manual 
     LABEL "Manual Subscription" 
     SIZE 24.4 BY 1.14 TOOLTIP "Create Manual Subscription"
     FONT 4.

DEFINE BUTTON BN_PiadUp 
     LABEL "PaidUp Test" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Bn_Receipt 
     LABEL "Print Receipt" 
     SIZE 21 BY 1.14
     FONT 4.

DEFINE BUTTON BTN_CERTIFICATES 
     LABEL "Create Certificate" 
     SIZE 24 BY 1.14
     FONT 4.

DEFINE BUTTON BTN_comfile 
     LABEL "View Com." 
     SIZE 11.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Exit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON Test 
     LABEL "Test" 
     SIZE 6.4 BY 1.14.

DEFINE VARIABLE CB_Product AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS COMBO-BOX SORT INNER-LINES 20
     LIST-ITEMS "All" 
     DROP-DOWN-LIST
     SIZE 55.8 BY 1 TOOLTIP "Select Insurance Product"
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 54.4 BY 1.81 TOOLTIP "Notes"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE cAgency AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 51.6 BY .62
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE cComBasis AS CHARACTER FORMAT " X(256)":U INITIAL "Net+Charges+Cost" 
     LABEL "Commission on" 
      VIEW-AS TEXT 
     SIZE 22.8 BY .62 TOOLTIP "Commission Basis"
     BGCOLOR 3 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AccDest AS CHARACTER FORMAT " XX" 
     LABEL "A/c Dest" 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AccountName AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 56.2 BY .62
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 45.6 BY .62
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT " X(4)" 
     LABEL "Agent" 
      VIEW-AS TEXT 
     SIZE 11 BY .62
     BGCOLOR 3 FGCOLOR 15 .

DEFINE VARIABLE LC_CreditCardNo AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 56.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_HolderName AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 62.8 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(50)":U 
      VIEW-AS TEXT 
     SIZE 62.8 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IntrodAgt AS CHARACTER FORMAT " X(4)" 
     LABEL "Introd" 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Introducer Code"
     BGCOLOR 3 FGCOLOR 15 .

DEFINE VARIABLE LC_LocalCY AS CHARACTER FORMAT " X(4)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Local Currency"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 75.2 BY 1.05 TOOLTIP "Policyholder"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolCur AS CHARACTER FORMAT " X(4)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Pro&duct" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.6 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 29.2 BY .62 TOOLTIP "Premium Status"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SubJournal AS CHARACTER FORMAT " XX" 
     LABEL "Journal" 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_AddDiscount AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Col. Disc" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62 TOOLTIP "Collection Discount"
     BGCOLOR 3 FGCOLOR 14 .

DEFINE VARIABLE LD_AddStamps AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Add. Stamps (*)" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_AddStampsLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Charges AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Chrges" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ChargesLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ChgPct AS DECIMAL FORMAT " >>>9.99 %" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 11.6 BY .62 TOOLTIP "Charges %"
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LD_ComAmt AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.8 BY .62 TOOLTIP "Agent's Commission"
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_ComAmtLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT " >>9.99%" INITIAL 0 
     LABEL "Com" 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Agent's Com %"
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_Cost AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Cost" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CostLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Discount AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 3 FGCOLOR 14 .

DEFINE VARIABLE LD_Expiry AS DATE FORMAT "99/99/9999" 
     LABEL "To" 
      VIEW-AS TEXT 
     SIZE 14 BY .62 TOOLTIP "Expiry"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_Fixed AS DECIMAL FORMAT " ->>>,>>9.99<" INITIAL 0 
     LABEL "Fixed" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_FixedLC AS DECIMAL FORMAT " ->>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Inception AS DATE FORMAT "99/99/9999" 
     LABEL "From" 
      VIEW-AS TEXT 
     SIZE 14 BY .62 TOOLTIP "Inception"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_IntrodComRate AS DECIMAL FORMAT " >>9.99 %" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Introducer Share of Agent's Commission"
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_Net AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Net" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_NetLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_PolCurRate AS DECIMAL FORMAT " >>,>>9.999999" INITIAL 0 
     LABEL "@" 
      VIEW-AS TEXT 
     SIZE 17.8 BY .62 TOOLTIP "Central Bank Rate"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_PolRate AS DECIMAL FORMAT " >>,>>9.999999" INITIAL 0 
     LABEL "Pol. C/Y" 
      VIEW-AS TEXT 
     SIZE 17.8 BY .62 TOOLTIP "Policy C/Y Rate differs by > 1"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_Stamps AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Stamps" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_StampsLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Tax AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Tax" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TaxLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Total AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total" 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotalLC AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 22.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_AccPIN AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "Account" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_AccSeq AS INTEGER FORMAT " 99" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_CCSeq AS INTEGER FORMAT " 99" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_Copies AS INTEGER FORMAT " >9 Copies" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 13.2 BY .62 TOOLTIP "Nbr of Copies"
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LI_Holder AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 14 .

DEFINE VARIABLE LI_Holder1 AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "C/Card" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 15 .

DEFINE VARIABLE LI_PolicyNo AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "&Policy No" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PolSerNo AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Policy s/n" 
      VIEW-AS TEXT 
     SIZE 17.8 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_SubSerNo AS INTEGER FORMAT ">>>,>>>,>>9" INITIAL 0 
     LABEL "Sub. s/n" 
      VIEW-AS TEXT 
     SIZE 17.8 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_PayMode AS CHARACTER INITIAL "C" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Cash/Check", "C",
"in Account", "A",
"Bank Order", "B",
"Credit Card", "K"
     SIZE 16.2 BY 3.24 TOOLTIP "Payment Mode"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Source AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Direct", "0",
"Accepted", "1"
     SIZE 13.4 BY 1.57 TOOLTIP "Source of Business"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_WhoPays AS CHARACTER INITIAL "C" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Client", "C",
"Agent", "A",
"3rd Party", "3"
     SIZE 13.4 BY 3.24 TOOLTIP "Payment by"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.4 BY 3.95.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 3.95.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.8 BY .1.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 121 BY 1.86.

DEFINE VARIABLE LL_ExternalPolicy AS LOGICAL INITIAL no 
     LABEL "External" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 TOOLTIP "External Policy"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_IsIssued AS LOGICAL INITIAL no 
     LABEL "Issued":L 
     VIEW-AS TOGGLE-BOX
     SIZE 11.4 BY .62
     FGCOLOR 0  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      SUBFYL, 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      SUBFYL.Policy_No COLUMN-LABEL "Policy No" FORMAT ">>>>>>>9":U
            COLUMN-FGCOLOR 4
      SUBFYL.Endors_No COLUMN-LABEL "Endors.No" FORMAT ">>>>>>>>":U
            COLUMN-FGCOLOR 4
      GetSubType(SUBFYL.Sub_Type) COLUMN-LABEL "Type" FORMAT "X(13)":U
            COLUMN-FONT 4
      SUBFYL.Issued FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 53.2 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_Reports AT ROW 1.62 COL 104.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 110.4 HELP
          "Help"
     B_Done AT ROW 1.62 COL 116 HELP
          "Exit this Process"
     LC_Product AT ROW 1.81 COL 36 COLON-ALIGNED HELP
          "Enter Product Code (Leave Empty for All)" DEBLANK  AUTO-RETURN 
     CB_Product AT ROW 1.81 COL 45.8 COLON-ALIGNED HELP
          "Select Product you want to Display" NO-LABEL
     LI_PolicyNo AT ROW 3.43 COL 13 COLON-ALIGNED HELP
          "Enter Policy No" DEBLANK  AUTO-RETURN 
     LC_MName AT ROW 3.43 COL 28.4 NO-LABEL
     LL_ExternalPolicy AT ROW 3.52 COL 110.8
     MAIN-BRW AT ROW 4.76 COL 1.8 HELP
          "Subscription Entries"
     LC_Source AT ROW 4.95 COL 55.8 NO-LABEL
     LL_IsIssued AT ROW 10.86 COL 58.6
     BTN_comfile AT ROW 11.62 COL 57.6 HELP
          "View Commissions"
     bn_Devbdead AT ROW 11.62 COL 70 HELP
          "born dead"
     BN_PiadUp AT ROW 11.62 COL 104
     Bn_Manual AT ROW 16.19 COL 1.8 HELP
          "Create Manual Subscription"
     LC_PayMode AT ROW 18.29 COL 89.8 NO-LABEL
     LC_WhoPays AT ROW 18.29 COL 108.4 NO-LABEL
     cNotes AT ROW 20.95 COL 12.2 NO-LABEL
     Test AT ROW 21.29 COL 3.8
     Bn_Receipt AT ROW 21.71 COL 67.2 HELP
          "Print Subscription Receipt"
     Bn_BornDead AT ROW 22.91 COL 1.8 HELP
          "Cnacel Receipt as Born Dead"
     BTN_CERTIFICATES AT ROW 22.91 COL 34.8 HELP
          "certificates"
     Bn_ChangeCom AT ROW 22.91 COL 60.4 HELP
          "Change Commissions"
     LC_PolCur AT ROW 5.38 COL 75.2 COLON-ALIGNED
     LD_PolCurRate AT ROW 5.38 COL 91.4 COLON-ALIGNED HELP
          "Fixed Stamps in Currency"
     LC_LocalCY AT ROW 5.38 COL 109.8 COLON-ALIGNED NO-LABEL
     LD_Net AT ROW 6.19 COL 75.2 COLON-ALIGNED HELP
          "Net Premium in Currency"
     LD_NetLC AT ROW 6.19 COL 98.4 COLON-ALIGNED HELP
          "Net Premium in Currency" NO-LABEL
     LD_ChgPct AT ROW 6.91 COL 53.8 COLON-ALIGNED HELP
          "Commission Rate" NO-LABEL
     LD_Charges AT ROW 6.91 COL 75.2 COLON-ALIGNED
     LD_ChargesLC AT ROW 6.91 COL 98.4 COLON-ALIGNED NO-LABEL
     LD_Cost AT ROW 7.62 COL 75.2 COLON-ALIGNED
     LD_CostLC AT ROW 7.62 COL 98.4 COLON-ALIGNED NO-LABEL
     LI_Copies AT ROW 8.43 COL 53.8 COLON-ALIGNED HELP
          "Fixed Stamps in Currency" NO-LABEL
     LD_Fixed AT ROW 8.43 COL 75.2 COLON-ALIGNED HELP
          "Fixed Stamps in Currency"
     LD_FixedLC AT ROW 8.43 COL 98.4 COLON-ALIGNED HELP
          "Fixed Stamps in Currency" NO-LABEL
     LD_Stamps AT ROW 9.14 COL 75.2 COLON-ALIGNED
     LD_StampsLC AT ROW 9.14 COL 98.4 COLON-ALIGNED NO-LABEL
     LD_Tax AT ROW 9.95 COL 75.2 COLON-ALIGNED
     LD_TaxLC AT ROW 9.95 COL 98.4 COLON-ALIGNED NO-LABEL
     LD_Total AT ROW 10.86 COL 75.2 COLON-ALIGNED HELP
          "Total Premium in Currency"
     LD_TotalLC AT ROW 10.86 COL 98.8 COLON-ALIGNED HELP
          "Total Premium in Currency" NO-LABEL
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.2 BY 23.29
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LD_AddStamps AT ROW 13 COL 75.2 COLON-ALIGNED
     LD_AddStampsLC AT ROW 13 COL 98.4 COLON-ALIGNED NO-LABEL
     SUBFYL.AgencyNo AT ROW 13.71 COL 64 COLON-ALIGNED
          LABEL "Agency" FORMAT " 999"
           VIEW-AS TEXT 
          SIZE 5 BY .62
          BGCOLOR 3 FGCOLOR 15 
     cAgency AT ROW 13.71 COL 69.2 COLON-ALIGNED NO-LABEL
     LC_AgtCode AT ROW 14.38 COL 64 COLON-ALIGNED
     LC_AgentName AT ROW 14.38 COL 75.2 COLON-ALIGNED NO-LABEL
     cComBasis AT ROW 15.05 COL 75.2 COLON-ALIGNED
     LD_ComRate AT ROW 15.71 COL 64 COLON-ALIGNED HELP
          "Commission Rate"
     LD_ComAmt AT ROW 15.71 COL 75.2 COLON-ALIGNED NO-LABEL
     LD_ComAmtLC AT ROW 15.71 COL 98.4 COLON-ALIGNED NO-LABEL
     LD_Inception AT ROW 16.14 COL 39 COLON-ALIGNED
     LC_IntrodAgt AT ROW 16.38 COL 64 COLON-ALIGNED
     LD_IntrodComRate AT ROW 16.38 COL 75.2 COLON-ALIGNED HELP
          "Commission Rate" NO-LABEL
     LD_Discount AT ROW 16.38 COL 98.4 COLON-ALIGNED HELP
          "Original Discount"
     LD_Expiry AT ROW 16.76 COL 39 COLON-ALIGNED
     LD_AddDiscount AT ROW 17.05 COL 98.4 COLON-ALIGNED HELP
          "Additional Discount"
     LI_Holder AT ROW 17.43 COL 10.2 COLON-ALIGNED
     LC_HolderName AT ROW 17.43 COL 23.4 COLON-ALIGNED NO-LABEL
     LI_InsPIN AT ROW 18.1 COL 10.2 COLON-ALIGNED
     LC_InsuredName AT ROW 18.1 COL 23.4 COLON-ALIGNED NO-LABEL
     LI_Holder1 AT ROW 18.81 COL 10.2 COLON-ALIGNED
     LI_CCSeq AT ROW 18.81 COL 23.8 COLON-ALIGNED NO-LABEL
     LC_CreditCardNo AT ROW 18.81 COL 30 COLON-ALIGNED NO-LABEL
     LI_AccPIN AT ROW 19.52 COL 10.2 COLON-ALIGNED HELP
          "A/c's PIN"
     LI_AccSeq AT ROW 19.52 COL 23.8 COLON-ALIGNED NO-LABEL
     LC_AccountName AT ROW 19.52 COL 30 COLON-ALIGNED NO-LABEL
     LC_Status AT ROW 20.24 COL 10.2 COLON-ALIGNED
     LC_SubJournal AT ROW 20.24 COL 80.6 COLON-ALIGNED
     LC_AccDest AT ROW 20.95 COL 80.6 COLON-ALIGNED HELP
          "Accounting Destination"
     LI_PolSerNo AT ROW 21.91 COL 103 COLON-ALIGNED
     LI_SubSerNo AT ROW 22.52 COL 103 COLON-ALIGNED
     LD_PolRate AT ROW 23.43 COL 103 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.38 COL 1.8
     RECT-153 AT ROW 10.67 COL 77.2
     RECT-149 AT ROW 17.86 COL 106.8
     RECT-148 AT ROW 17.86 COL 88.8
     " By" VIEW-AS TEXT
          SIZE 4.2 BY .67 AT ROW 17.62 COL 107.8
          FONT 4
     " Payment" VIEW-AS TEXT
          SIZE 9.6 BY .67 AT ROW 17.62 COL 89.8
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.2 BY 23.29
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: B-SUBFYL B "?" ? ims SUBFYL
      TABLE: T-SUBFYL T "NEW SHARED" NO-UNDO ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Insurance Portfolio"
         COLUMN             = 39.8
         ROW                = 4.67
         HEIGHT             = 23.29
         WIDTH              = 123.2
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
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
/* BROWSE-TAB MAIN-BRW LL_ExternalPolicy MAIN-FRAME */
/* SETTINGS FOR FILL-IN SUBFYL.AgencyNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR BUTTON Bn_BornDead IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_ChangeCom IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON bn_Devbdead IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       bn_Devbdead:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       bn_Devbdead:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "born dead".

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SUBFYL-MAIN".

/* SETTINGS FOR FILL-IN cAgency IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN cComBasis IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cNotes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cNotes:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_AccDest IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_AccDest:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_AccountName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_AccountName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CreditCardNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_CreditCardNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_HolderName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_IntrodAgt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_IntrodAgt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_LocalCY IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PolCur IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_PolCur:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Status:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_SubJournal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_SubJournal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_AddDiscount IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_AddStamps IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_AddStamps:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_AddStampsLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_AddStampsLC:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Charges IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_ChargesLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_ChgPct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_ComAmt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ComAmt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ComAmtLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ComAmtLC:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Cost IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_CostLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Discount IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Expiry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Fixed IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_FixedLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Inception:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_IntrodComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_IntrodComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Net IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_NetLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_PolCurRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_PolRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_PolRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Stamps IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_StampsLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Tax IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_TaxLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Total IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_TotalLC IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_AccPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_AccPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_AccSeq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_AccSeq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_CCSeq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_CCSeq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Copies IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_Holder IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Holder1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PolSerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_PolSerNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_SubSerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_SubSerNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-148 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-149 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-153 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Test IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Test:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.SUBFYL,ims.POLCOM WHERE ims.SUBFYL ..."
     _Options          = "NO-LOCK"
     _OrdList          = "ims.SUBFYL.Issued|no,ims.SUBFYL.Endors_No|no"
     _Where[1]         = "SUBFYL.Product = LC_Product
 AND SUBFYL.Policy_No >= LI_PolicyFrom
 AND SUBFYL.Policy_No <= LI_PolicyTo"
     _JoinCode[2]      = "POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo"
     _FldNameList[1]   > ims.SUBFYL.Policy_No
"SUBFYL.Policy_No" "Policy No" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SUBFYL.Endors_No
"SUBFYL.Endors_No" "Endors.No" ">>>>>>>>" "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"GetSubType(SUBFYL.Sub_Type)" "Type" "X(13)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.SUBFYL.Issued
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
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


&Scoped-define SELF-NAME Bn_BornDead
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_BornDead MAIN-WIN
ON CHOOSE OF Bn_BornDead IN FRAME MAIN-FRAME /* Cancel Receipt as Born Dead */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF NOT SUBFYL.Is_Issued THEN DO:
       MESSAGE "Subscription is not Issued !" SKIP(1)
               "Born Dead Option is not Allowed."
           VIEW-AS ALERT-BOX ERROR .
       RETURN NO-APPLY.
   END.
   RUN BornDeadReceipt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ChangeCom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ChangeCom MAIN-WIN
ON CHOOSE OF Bn_ChangeCom IN FRAME MAIN-FRAME /* Commission */
DO:
    IF PRODUCT.alproduct THEN DO:
        /* run if it is alp product */
        RUN alpchangecommission.  
        IF RETURN-VALUE <> "" THEN DO:
                MESSAGE RETURN-VALUE.
                RETURN NO-APPLY.
        END.
    END.
    ELSE RUN ChangeCommission.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bn_Devbdead
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bn_Devbdead MAIN-WIN
ON CHOOSE OF bn_Devbdead IN FRAME MAIN-FRAME /* KPP Born Dead */
DO:
   IF AVAIL product AND product.product = "KPP" THEN RUN DevBornDeadReceipt.
   ELSE RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Manual
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Manual MAIN-WIN
ON CHOOSE OF Bn_Manual IN FRAME MAIN-FRAME /* Manual Subscription */
DO:
   DEF VAR LI_PolicySeq   AS INT NO-UNDO.
   
   ASSIGN LL_Work = no.
   FIND POLCOM WHERE RECID(POLCOM) = POLICY-RECID NO-LOCK NO-ERROR.
   IF AVAILABLE POLCOM THEN DO:
      /* Allow Manual Subscriptions for the Most Recent Old Group Policy Image */
      LL_OldGroupImage = (LOOKUP(POLCOM.Product,"GRH,GRA,GRL") > 0) AND
                         (POLCOM.Rec_Type = "2").
      IF LL_OldGroupImage THEN DO:
         ASSIGN LI_Work = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))
                LL_OldGroupImage = no.
         /* Find Group Current Policy Image */
         FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                               AND B-POLCOM.Product   = POLCOM.Product
                               AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
         IF AVAILABLE B-POLCOM THEN DO:
            ASSIGN LI_PolicySeq = INTEGER(SUBSTR(STRING(B-POLCOM.Policy_Seq,"9999"),1,2))
                   LL_OldGroupImage = (LI_PolicySeq = LI_Work + 1).
         END.
         ELSE DO:  
            /* If Not Found as Current Policy, Check if it's still a Proposal */
            FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "0"
                                  AND B-POLCOM.Product   = POLCOM.Product
                                  AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN DO:
               ASSIGN LI_PolicySeq = INTEGER(SUBSTR(STRING(B-POLCOM.Policy_Seq,"9999"),1,2))
                      LL_OldGroupImage = (LI_PolicySeq = LI_Work + 1).
            END.
         END.
      END.
      IF POLCOM.Status_Code <> "I" THEN DO:
         IF POLCOM.Status_Code = "X" AND
            (LL_DeclPolicy AND LI_DeclPolicy = POLCOM.Pol_SerNo) THEN DO:
            LL_Work = no.
            MESSAGE "You are Creating an Adjustment Premium Subscription" SKIP
                    "on Final Stock Declaration of Policy:" 
                    POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No)) SKIP(1)
                    "Would you like to Proceed?"
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Final Stock Declaration..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN RETURN NO-APPLY.
         END.
         ELSE DO:
            /* IF LOOKUP(POLCOM.Product,"GRH,GRA,GRL") = 0 THEN DO: /* To Delete in March 2000 */
               MESSAGE "Policy is Not in Force, Subscription Not Allowed" SKIP(1)
                  VIEW-AS ALERT-BOX INFORMATION.
               RETURN NO-APPLY.
            END. */
         END.
      END.
      LL_NoSubFyl = POLCOM.OldSystem AND 
                    (POLCOM.Rec_Type = "1") AND
                    NOT CAN-FIND(FIRST SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                                                AND SUBFYL.Policy_No = POLCOM.Policy_No NO-LOCK).
                                                
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN DO:
         RUN lib\CanDoIt.p  ("UWREQ-1ST-GROUP", POLCOM.Product, OUTPUT LL_1UWMember).
         RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_2UWMember).
         RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).
         CASE GC_CoDir:
              WHEN "SNA" OR
              WHEN "NISR" THEN DO:
                   LL_Work = no.
                   IF (LL_AllowSinglePremium OR LL_OldGroupImage) AND
                      (LL_1UWMember OR LL_2UWMember OR LL_3UWMember) THEN DO:
                      LL_Work = yes.
                   END.
                   ELSE DO:
                      IF (PRODUCT.Prod_Scod = "X" OR 
                          LL_NoSubFyl OR
                          (LL_DeclPolicy AND LI_DeclPolicy = POLCOM.Pol_SerNo) OR
                          LL_ExternalPolicy OR
                          (PRODUCT.Group_Pol AND (POLCOM.OldSystem OR GL_Develop OR LL_CanModManSub /*(GC_UserID = "Pierre")*/ )) )  AND
                         (LL_1UWMember OR LL_2UWMember OR LL_3UWMember) THEN
                         LL_Work = yes.
                   END.
                   IF GC_CoDir = "NISR" THEN DO:
                      IF (POLCOM.Product = "FG"  AND
                          POLCOM.Policy_No = 638) OR
                         (POLCOM.Product = "FAP"  AND
                          POLCOM.Policy_No = 45674) THEN LL_Work = yes.
                   END.
               END.
              WHEN "ADIR" THEN DO:
                   IF (PRODUCT.Prod_Scod = "X" OR 
                       LL_NoSubFyl OR
                       (PRODUCT.Group_Pol AND POLCOM.OldSystem)) AND
                      (LL_1UWMember OR LL_2UWMember OR LL_3UWMember) THEN
                      LL_Work = yes.
               END.
              OTHERWISE DO:
                   IF (PRODUCT.Prod_Scod = "X" OR 
                       LL_NoSubFyl OR
                       (PRODUCT.Group_Pol AND POLCOM.OldSystem)) AND
                      (LL_1UWMember OR LL_2UWMember OR LL_3UWMember) THEN
                      LL_Work = yes.
               END.
         END CASE.
      END.
   END.
   IF LL_Work THEN DO:
      RUN lib\CheckTrn.p.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      RUN acc\SubExtrn.w (BUFFER POLCOM,LL_AllowSinglePremium).
      RUN Open_Query.
   END.
   ELSE DO:
      MESSAGE "Manual Subscription Not Allowed" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_PiadUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_PiadUp MAIN-WIN
ON CHOOSE OF BN_PiadUp IN FRAME MAIN-FRAME /* PaidUp Test */
DO:
  RUN Insur\Prod\PaidUp.p (BUFFER SubFyl, OUTPUT LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Receipt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Receipt MAIN-WIN
ON CHOOSE OF Bn_Receipt IN FRAME MAIN-FRAME /* Print Receipt */
DO:
   RUN PrintReceipt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BTN_CERTIFICATES
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTN_CERTIFICATES MAIN-WIN
ON CHOOSE OF BTN_CERTIFICATES IN FRAME MAIN-FRAME /* Create Certificate */
DO:
   RUN  CERTIFICATE.
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Certificate Was Not issued"
          VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.       
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BTN_comfile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTN_comfile MAIN-WIN
ON CHOOSE OF BTN_comfile IN FRAME MAIN-FRAME /* View Com. */
DO:
    IF AVAILABLE subfyl THEN DO:
       RUN VALUE(GetProgram("insur\SubCom.w", GL_Develop)) (BUFFER subfyl, MAIN-WIN).
       APPLY "ENTRY" TO MAIN-BRW.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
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


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Product MAIN-WIN
ON VALUE-CHANGED OF CB_Product IN FRAME MAIN-FRAME
DO:
   DEF VAR i AS INT NO-UNDO.
   ASSIGN {&SELF-NAME}
          i = CB_Product:LOOKUP(CB_Product)
          LC_Product = ENTRY(i,LC_PROD_CODES)
          LC_Product:SCREEN-VALUE = LC_Product
          LI_PolicyNo = 0
          LI_PolicyNo:SCREEN-VALUE = "0"
          LI_PolicyFrom = 0
          LI_PolicyTo   = 99999999
          LC_MName      = "*** All Policies ***"
          LC_MName:SCREEN-VALUE = LC_MName.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PayMode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PayMode MAIN-WIN
ON VALUE-CHANGED OF LC_PayMode IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON HELP OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\PRODUCT.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN {&SELF-NAME}
         LI_WORK = LOOKUP(LC_Product, LC_PROD_CODES).
  IF LI_Work = 0 THEN DO:
     LC_MName = "*** Invalid Product Code ***".
     DISPLAY LC_MName
        WITH FRAME MAIN-FRAME.
     RUN Open_Query.
     APPLY "ENTRY" TO MAIN-BRW.
     RETURN.
  END.
  LL_AllowSinglePremium = no.
  FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
  IF AVAILABLE PRODUCT AND
     PRODUCT.Prod_Scod = "X" AND
     PRODUCT.Category = "L" THEN DO:
     FIND CODES WHERE CODES.Tbl_Name = "_LIFE-PRODUCTS"
                  AND CODES.Code = "ALLOW-SNGL-PRM-SUB" NO-LOCK NO-ERROR.
     IF AVAILABLE CODES AND
        LOOKUP(POLCOM.Product, CODES.Eng_Full) > 0 THEN 
        LL_AllowSinglePremium = yes.
  END.
  ASSIGN CB_Product = ENTRY(LI_WORK,CB_Product:LIST-ITEMS)
         LI_PolicyNo = 0
         LI_PolicyFrom = 0
         LI_PolicyTo   = 99999999
         LC_MName      = "*** All Policies ***".

  DISPLAY CB_Product LI_PolicyNo LC_MName
     WITH FRAME MAIN-FRAME.
  RUN Open_Query.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Source
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Source MAIN-WIN
ON VALUE-CHANGED OF LC_Source IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_WhoPays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_WhoPays MAIN-WIN
ON VALUE-CHANGED OF LC_WhoPays IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PolicyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PolicyNo MAIN-WIN
ON LEAVE OF LI_PolicyNo IN FRAME MAIN-FRAME /* Policy No */
DO:
   ASSIGN LI_PolicyNo.
   IF LI_PolicyNo = 0 THEN
      ASSIGN LI_PolicyFrom = 0
             LI_PolicyTo   = 99999999
             LC_MName      = "*** All Policies ***".
   ELSE DO:
      ASSIGN LI_PolicyFrom = LI_PolicyNo
             LI_PolicyTo   = LI_PolicyNo.
      FIND POLCOM WHERE POLCOM.Rec_Type  = "1"
                    AND POLCOM.Product   = LC_Product
                    AND POLCOM.Policy_No = LI_PolicyNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Policy Not Found!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      RUN lib\GetPName.p (POLCOM.PIN, no, OUTPUT LC_MName).
   END.

   DISPLAY LC_Product
           CB_Product
           LI_PolicyNo
           LC_MName
      WITH FRAME MAIN-FRAME.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ExternalPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ExternalPolicy MAIN-WIN
ON VALUE-CHANGED OF LL_ExternalPolicy IN FRAME MAIN-FRAME /* External */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_IsIssued
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_IsIssued MAIN-WIN
ON VALUE-CHANGED OF LL_IsIssued IN FRAME MAIN-FRAME /* Issued */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
   IF GL_Develop THEN DO:
      RUN insur\U-SubFyl.w (BUFFER SUBFYL).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Delete.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN CB_Product:INNER-LINES = 20.
  IF AVAILABLE ({&MAIN-TABLE}) THEN
       ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
  ELSE ASSIGN MAIN-REC = ?.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Add.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Open.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Open.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVCMainBrw.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Test
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Test MAIN-WIN
ON CHOOSE OF Test IN FRAME MAIN-FRAME /* Test */
DO: /*
    RUN VALUE(Getprogram("insur\Prod\PaidUp.p",gl_develop))(BUFFER SubFyl, INPUT 607011 ,INPUT-OUTPUT LC_Work).
    IF LC_Work <> "" THEN DO:
        MESSAGE LC_Work.
    END.
    */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

ASSIGN MAIN-WIN:TITLE = "Subscription Records"
       LC_PRODUCTS   = ""
       LC_PROD_CODES = "".
FOR EACH PRODUCT NO-LOCK
      BY PRODUCT.Prod_Desc:
    ASSIGN LC_Products   = LC_Products   + "," + PRODUCT.Prod_Desc
           LC_PROD_CODES = LC_PROD_CODES + "," + PRODUCT.Product.
END.

ASSIGN LC_Products   = SUBSTR(LC_Products,2)
       LC_PROD_CODES = SUBSTR(LC_PROD_CODES,2)
       P_Action   = "View"
       CB_Product = ?
       CB_Product:LIST-ITEMS = LC_Products
       LC_Product            = ""
       LI_PolicyFrom         = 0
       LI_PolicyTo           = 999999999.

RUN lib\GetCYDes.p("01", no, OUTPUT LC_Work).
ASSIGN LC_LocalCY = ENTRY(2,LC_Work).
RUN lib\CanDoIt.p ("SUBFYL", "ChangeCom", OUTPUT LL_CanChangeCom).
RUN lib\CanDoIt.p ("SUBFYL", "MOD-MANUAL-SUBS", OUTPUT LL_CanModManSub).

{incl\TM-MainX.i}
/*{incl\sysvar.i}*/
{incl\TM-IPLbX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE alpchangecommission MAIN-WIN 
PROCEDURE alpchangecommission :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:  prepared by raffi K on 31/01/06      
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
    DEFINE BUFFER B-SUBFYL  FOR SUBFYL.
    DEFINE BUFFER B-ALPSUBS FOR ALPSUBS.
    DEF VAR LC_msg      AS CHAR NO-UNDO.
    
    ASSIGN LC_msg = "".
    MESSAGE "You have chosen to reset the Commission Rate" SKIP(1)              
            "Do you really want to reset it?"  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO   
                                               TITLE "" UPDATE choice AS LOGICAL.      
    COMMISSION-TABLES:
    DO TRANSACTION ON ERROR  UNDO COMMISSION-TABLES, RETURN "ERROR while updating Commission tables"
                   ON ENDKEY UNDO COMMISSION-TABLES, RETURN "ERROR while updating Commission tables"
                   ON QUIT   UNDO COMMISSION-TABLES, RETURN "ERROR while updating Commission tables"
                   ON STOP   UNDO COMMISSION-TABLES, RETURN "ERROR while updating Commission tables":

        CASE choice:         
               WHEN TRUE THEN DO: /* Yes */           
                        FIND B-SUBFYL WHERE B-SUBFYL.Sub_SerNo = SUBFYL.Sub_Serno EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                        IF NOT AVAILABLE B-SUBFYL THEN DO:
                            IF LOCKED B-SUBFYL THEN DO:
                                ASSIGN LC_MSG = "Policy Record Is Locked, Please Try Again Later".
                                UNDO COMMISSION-TABLES, RETURN LC_msg.
                            END.
                            ELSE DO:
                                ASSIGN lc_msg = "Policy Record Not Available".
                                UNDO COMMISSION-TABLES, RETURN LC_msg.
                            END.
                        END.
                        ELSE DO:
                            ASSIGN B-SUBFYL.Com_Rate = 0.
                            FIND B-ALPSUBS WHERE B-ALPSUBS.REFERCODE = "POL#" 
                                           AND B-ALPSUBS.SERIALNO  = SUBFYL.SUB_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                            IF NOT AVAILABLE B-ALPSUBS THEN DO: /* if 1 */
                               IF LOCKED B-ALPSUBS THEN DO: /* 1.1 */
                                    ASSIGN lc_msg = "Policy Record Is Locked, Please Try Again Later".
                                    UNDO COMMISSION-TABLES, RETURN LC_msg.
                               END. 
                               ELSE DO:
                                    FIND B-ALPSUBS WHERE B-ALPSUBS.REFERCODE = "REF#" 
                                           AND B-ALPSUBS.SERIALNO  = SUBFYL.SUB_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                                    IF NOT AVAILABLE B-ALPSUBS THEN DO: /* 1.1.1 */
                                        IF LOCKED B-ALPSUBS THEN DO:
                                            ASSIGN lc_msg = "Policy Record Is Locked, Please Try Again Later".
                                            UNDO COMMISSION-TABLES, RETURN LC_msg.
                                        END.
                                        ELSE DO:
                                            ASSIGN lc_msg = "Policy Record Not Available".
                                            UNDO COMMISSION-TABLES, RETURN LC_msg.
                                        END. 
                                    END. /* 1.1.1 */
                               END. /* 1.1 */
                            END. /* 1 */
                            ASSIGN  B-ALPSUBS.POL_ACC_NO = "".  
                        END.
                        RELEASE B-SUBFYL.
                        RELEASE B-ALPSUBS.
               END.
               WHEN FALSE THEN DO: /* No */               
                        MESSAGE "Reset canceled."                    
                        VIEW-AS ALERT-BOX INFORMATION BUTTONS OK.                       
               END.
        END CASE.
    END. /*transaction */
    APPLY "entry" TO MAIN-BRW.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AnalyzePlate MAIN-WIN 
PROCEDURE AnalyzePlate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER xPlateNo AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR n AS INT NO-UNDO.
DEF VAR cRes AS CHAR NO-UNDO.
DEF VAR c1 AS CHAR NO-UNDO.
DEF VAR cAlpha AS CHAR NO-UNDO.

DO:
    ASSIGN n = LENGTH(TRIM(xPlateNo))
           lError = NO
           cRes = ""
           cAlpha = "".
    DO i = 1 TO n:
       c1 = SUBSTR(xPlateNo, i, 1).
       IF c1 >= "0" AND c1 <= "9" THEN DO:
          cRes = cRes + c1.
       END.
       ELSE DO:
          IF c1 >= "A" AND c1 <= "Z" AND c1 <> "L" THEN DO:
             IF cAlpha = "" THEN DO:
                cAlpha = c1.
             END.
             ELSE DO:
                lError = YES.
             END.
          END.
       END.
    END.
    ASSIGN iPlate = DECIMAL(cRes)
           zPlate = cAlpha.
    IF lError THEN RETURN "ERROR".
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BornDeadReceipt MAIN-WIN 
PROCEDURE BornDeadReceipt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cRefer    AS CHAR NO-UNDO.


DO WITH FRAME MAIN-FRAME:

   cRefer = (IF SUBFYL.FC_Total > 0 THEN "POL#" ELSE "REF#").
   FIND UNPAID WHERE UNPAID.ReferCode = cRefer
                 AND UNPAID.SerialNo = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN DO:
      MESSAGE "Unpaid Record  was NOT FOUND!" SKIP(1)
              "Born Dead is Not Possible!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF (UNPAID.Prm_Status = "U" AND
       UNPAID.PaidFC = 0 AND UNPAID.UnclearedFC = 0) OR
      (UNPAID.Prm_Status = "P" AND
       SUBFYL.Pay_Mode = "A") THEN DO:
      LL_Work = no.
   END.
   ELSE DO:
      MESSAGE "Premium Must be UNPAID (w/o Down Payment) OR," SKIP 
              "Paid in A/c, Otherwise Born Dead is Not Possible!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND FIRST B-SUBFYL WHERE B-SUBFYL.Product   = SUBFYL.Product
                         AND B-SUBFYL.Policy_No = SUBFYL.Policy_No
                         AND B-SUBFYL.Issued    > SUBFYL.Issued
                         AND (INDEX("QD", B-SUBFYL.Sub_Status) = 0) 
                         AND B-SUBFYL.Sub_SerNo <> SUBFYL.Sub_SerNo NO-LOCK NO-ERROR. 
   IF AVAILABLE B-SUBFYL THEN DO:
      IF B-SUBFYL.Sub_Type = "3" THEN DO:
         IF NOT GL_Develop THEN DO:
            MESSAGE "Receipts Born Dead Cancellation Should be Done Starting" SKIP
                    "from the Last Issued Receipt and Backwards." SKIP(1)
                    "Receipt:" TRIM(STRING(B-SUBFYL.Endors_No)) "Issued on:" STRING(B-SUBFYL.Issued,"99/99/9999") SKIP
                    "From:" STRING(B-SUBFYL.Inception,"99/99/9999") "To:" STRING(B-SUBFYL.Expiry,"99/99/9999") SKIP
                    "is Still NOT Cancelled!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
      END.
      ELSE DO:
         IF NOT GL_Develop THEN DO:
            MESSAGE "Policy was Subject to Technical Amendment:"  TRIM(STRING(SUBFYL.Endors_No)) "Issued on:" STRING(B-SUBFYL.Issued,"99/99/9999") SKIP
                 "after this Receipt was ISSUED, therefore, Born Dead Cancellation is No More Possible." SKIP(1)
                 "In case you're just Cancelling this Receipt, then you must Issue a" SKIP
                 "Technical Endorsement, or Cancel the Policy if this is your Intention." SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
            RETURN "ERROR".
         END.
      END.
   END.
   /*
   FIND FIRST B-SUBFYL WHERE B-SUBFYL.Product   = SUBFYL.Product
                         AND B-SUBFYL.Policy_No = SUBFYL.Policy_No
                         AND B-SUBFYL.Inception < POLCOM.Inception 
                         AND B-SUBFYL.Sub_Status = "U" NO-LOCK NO-ERROR. 
   IF AVAILABLE B-SUBFYL THEN DO:
      IF NOT GL_Develop THEN DO:
         MESSAGE "Receipt no:" TRIM(STRING(B-SUBFYL.Endors_No)) "Issued on:" STRING(B-SUBFYL.Issued,"99/99/9999") SKIP
                 "From:" STRING(B-SUBFYL.Inception,"99/99/9999") "To:" STRING(B-SUBFYL.Expiry,"99/99/9999") SKIP
                 "which belong to the Previous Policy Period is Still UNPAID!" SKIP(1)
                 "Born Dead of Recent Receipts is NOT Possible!." SKIP(1) 
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   */
   MESSAGE "Sure you Want to Cancel Receipt no:" TRIM(STRING(SUBFYL.Endors_No)) " as BORN DEAD?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm Receipt Born Dead Cancelllation..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN LL_Work = no
          LC_Program = GetProgram("insur\RBrnDead.p", GL_Develop).

   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      FIND POLCOM WHERE RECID(POLCOM) = POL-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Policy Record Currently Locked by another user!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      ASSIGN POLCOM.Next_Premium = SUBFYL.Inception.
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN DO:
         MESSAGE "Product:" POLCOM.Product "Was NOT FOUND!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      {insur\SeekProdStr.i}
      /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                     AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR. */
      IF NOT AVAILABLE PRODSTR THEN DO:
         MESSAGE "Strategy:" POLCOM.Product "-" STRING(POLCOM.Str_No,"9999") "Was NOT FOUND!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.

      IF SUBFYL.Sub_Type = "3" AND
         SUBFYL.FC_Net <> 0 AND
         (SUBFYL.Pay_Frq = "Y" OR
          (INDEX("HQM", SUBFYL.Pay_Frq) > 0 AND PRODUCT.Long_Term AND
           DAY  (SUBFYL.Inception) = DAY  (POLCOM.Inception) AND
           MONTH(SUBFYL.Inception) = MONTH(POLCOM.Inception) AND
           YEAR (SUBFYL.Inception) = YEAR (POLCOM.Inception))) THEN DO:
         POLCOM.NextRIPrem = SUBFYL.Inception.
      END.

      RUN VALUE(LC_Program) (BUFFER POLCOM,
                             BUFFER PRODUCT,
                             BUFFER PRODSTR,
                             BUFFER SUBFYL,
                             BUFFER UNPAID,
                             SUBFYL.Inception,
                             OUTPUT LL_Work).
      LC_Work = RETURN-VALUE.
      IF LL_Work THEN DO:
         FIND POLCOM WHERE RECID(POLCOM) = POL-REC NO-LOCK NO-ERROR.
         MESSAGE "Receipt no:" TRIM(STRING(SUBFYL.Endors_No)) "was Successfully CANCELLED as BORN DEAD." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         LC_Work = (IF LC_Work = "DO-NOT-CANCEL" 
                       THEN "You've Pressed CANCEL." 
                       ELSE "Reason: " + LC_Work).
         MESSAGE "Receipt no:" TRIM(STRING(SUBFYL.Endors_No)) "WAS NOT CANCELLED." SKIP(1)
                 LC_Work SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CERTIFICATE MAIN-WIN 
PROCEDURE CERTIFICATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LL_SKIP         AS LOG   NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
/*DEF VAR LC_SubJournal   AS CHAR  NO-UNDO. ALREADY CALCULATED*/
DEF VAR LD_PolCurRate   AS DEC   NO-UNDO.
DEF VAR LD_RoundUp      AS DEC   NO-UNDO. 

def var ll_work         as log   no-undo.
def var ll_ok           as log   no-undo.
DEF VAR LL_StpExempt    AS LOG   NO-UNDO.
DEF VAR LL_TaxExempt    AS LOG   NO-UNDO.
DEF VAR LD_StpRate      AS DEC   NO-UNDO.
DEF VAR LD_TaxRate      AS DEC   NO-UNDO.
DEF VAR LI_RoundUp      AS INT   NO-UNDO.
DEF VAR LD_StampsRate   AS DEC   NO-UNDO.
DEF VAR LD_MunTaxRate   AS DEC   NO-UNDO.
DEF VAR LC_WORK         AS CHAR  NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LI_SubSerNo     AS INT   NO-UNDO.
DEF VAR LD_1CopyLC      AS DEC   NO-UNDO.

DEF VAR LD_CHGPCT       AS DEC   NO-UNDO.
DEF VAR LC_LIST         AS CHAR  NO-UNDO.
DEF VAR LC_LISTBI       AS CHAR  NO-UNDO.
DEF VAR I               AS INT   NO-UNDO.
DEF VAR LI_COUNT        AS INT   NO-UNDO.

DEF VAR LC_Key          AS CHAR  NO-UNDO.
DEF VAR j               AS INT   NO-UNDO.
DEF VAR LC_ProdKey      AS CHAR  NO-UNDO.
DEF VAR LC_ProdStr      AS CHAR  NO-UNDO.
DEF VAR BI_COVER        AS CHAR  NO-UNDO.
DEF VAR Li_ComSI        AS INT   NO-UNDO.
DEF VAR MONTH_DIFF      AS INT   NO-UNDO extent 2. 
DEF VAR LAST_DAY AS INT NO-UNDO.
def var ld_tot as dec no-undo.

def var ld_diff as dec no-undo.

def var ld_diff2 as dec no-undo.
def var ld_diffchg as dec no-undo.
DEF VAR COMAMOUNT       AS DEC   NO-UNDO.
def var ld_difftax as dec no-undo.

def var ld_diffstp as dec no-undo.
DEF VAR LD_COMMISSION   AS CHAR  NO-UNDO.


DEFINE BUFFER B-SMAMVI FOR SMAMVI.
DEFINE BUFFER B-POLATM FOR POLATM.
ASSIGN LC_RepLib     = "insur\reports\SNA\REPORTS0.prl"
       LC_Title   = "Certificate"
       LC_RepName = "certificate"
       LC_OtherParameters = ""  
       LI_Copies = 0 /* Set to 0 to enable the user to choose */
           LC_FilterType = "O" .
FOR EACH CODES WHERE CODES.TBL_NAME = "MECHANIC" AND CODES.CODE BEGINS STRING(YEAR(TODAY),"9999") NO-LOCK:
    CREATE T-MEC.
    ASSIGN NFROM  = INTEGER(CODES.ENG_FULL)
           NTO    = INTEGER(CODES.ENG_SHORT)
           CCODE  = CODES.FRN_FULL
           CMONTH = CODES.FRN_SHORT.
END.    
input from acc\MINIMUM_PREMIUM.d.
repeat:
    create T-PRM.
    import T-PRM.
end.
input close.
input from acc\CATEGORIES.d.
repeat:
    create T-CATEG.  
    import T-CATEG.
end.
input close.
IF T-PRM.T-CODE = "" THEN DELETE T-PRM.
FOR EACH T-CATEG  WHERE T-CATEG.CATEG = "" :
DELETE T-CATEG.
END.
FIND FIRST T-CATEG WHERE T-CATEG.MinPrem = 0 no-error.
IF AVAILABLE T-CATEG THEN RETURN "ERROR CATEGORIES".

LD_CHGPCT = 35. /*only for SNA*/
FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV  THEN RETURN "NO SYSENV".

subf-TRANS:
DO TRANSACTION
   ON ERROR UNDO subf-TRANS, RETURN "ERROR"
   ON QUIT  UNDO subf-TRANS, RETURN "ERROR"
   ON STOP  UNDO subf-TRANS, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
FIND PRODUCT WHERE PRODUCT.PRODUCT =  polcom.product .
IF NOT AVAILABLE PRODUCT THEN RETURN "PRODUCT NOT AVAILABLE".
FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE BRANCH THEN RETURN "NO-BRANCH".
FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
   EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
IF NOT AVAILABLE POLGEN THEN DO:
  IF LOCKED POLGEN THEN
      RETURN "GEN-LOCKED".
  RETURN "GEN-MISSING".
END.
ASSIGN /*LC_SubJournal = BRANCH.Sub_Journal*/
       LD_1CopyLC    = SYSENV.LC_Fxd_Stp.
       
    find SMAMVI WHERE SMAMVI.POL_SERNO  = POLCOM.POL_SERNO
                   AND SMAMVI.SMA_NO     = 1  NO-LOCK no-error.             
        LL_SKIP = FALSE.
        FOR EACH POLSMA WHERE POLSMA.WORDINDEX CONTAINS "%P" + REPLACE(TRIM(SMAMVI.PlateNo), " ", "") +
                                                       " %Y" + STRING(SMAMVI.YearMade,"9999") NO-LOCK:
            FIND B-POLCOM WHERE B-POLCOM.POL_SERNO  =  POLSMA.POL_SERNO NO-LOCK NO-ERROR.
            IF NOT AVAILABLE B-POLCOM or not b-polcom.status_code = "I" THEN NEXT.
            FIND B-SMAMVI WHERE B-SMAMVI.POL_SERNO  = B-POLCOM.POL_SERNO 
                            AND B-SMAMVI.SMA_NO     = 1 NO-LOCK NO-ERROR.                                                    
            IF NOT AVAILABLE B-SMAMVI THEN NEXT.                
            IF B-SMAMVI.COVERTYPE = "B" THEN DO:
                LL_SKIP = TRUE.
                message " This policy " polcom.product polcom.policy_no "has a bodily injury policy" 
                view-as alert-box information.
                LEAVE.
            END.
        END.    
     IF NOT LL_SKIP THEN DO:
   
            IF POLCOM.Src_of_Bus = "1"  THEN DO: /*maybe only for SNA*/
               MESSAGE "SOURCE OF BUSINESS :ACCEPTED Cannot proceed!" POLCOM.PRODUCT POLCOM.POLICY_NO 
               view-as alert-box information.
               RETURN "error".
            END.
        
        FIND POLATM WHERE POLATM.POL_SERNO = POLCOM.POL_SERNO
                      AND POLATM.SMA_NO    = 1 
                      AND POLATM.COVER     = "MVMD" no-error.
        IF AVAILABLE POLATM THEN DO:
            MESSAGE "Policy" POLCOM.PRODUCT POLCOM.POLICY_NO "has exclusive Material Damage cover"
                VIEW-AS ALERT-BOX INFORMATION.
              undo subf-TRANS .
             return "error". 
        END.                     
        

        FIND POLATM WHERE POLATM.POL_SERNO = POLCOM.POL_SERNO
                      AND POLATM.SMA_NO    = 1 
                      AND POLATM.COVER     = "MVbi" no-error.
        IF AVAILABLE POLATM THEN DO:
            MESSAGE "Policy" POLCOM.PRODUCT POLCOM.POLICY_NO "has a BI Cover"
             VIEW-AS ALERT-BOX INFORMATION.
            undo subf-TRANS .
            return  "error". 
        END.                     

        FIND PRODSTR WHERE PRODSTR.PRODUCT = POLCOM.PRODUCT
                       AND PRODSTR.STR_NO  = POLCOM.STR_NO NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODSTR THEN DO:
            MESSAGE "Product Srategy Not available  " VIEW-AS ALERT-BOX ERROR.
            RETURN "NOT AVAILABLE PRODSTR".
        END.
        RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
        RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).   
        {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
        {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}  

        ASSIGN LC_SUBTYPE        = "1"
               LC_SubStatus      = "U"          /* Unpaid   */
               LC_PaidIn         = "0"          /* n/a      */
               LD_RoundUp        = 0.49 
               LI_RoundUP        = POLCOM.RoundTo
               LL_StpExempt      = POLCOM.StpExempt
               LL_TaxExempt      = POLCOM.Computation
               LI_CurDec         = INTEGER(ENTRY(3,LC_Work))
               LC_Collector      = (IF POLCOM.Col_Code = ""
                                       THEN "%" + POLCOM.Agt_Code
                                       ELSE POLCOM.Col_Code)
               LD_StpRate   = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate) 
               LD_TaxRate   = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate).

        IF SMAMVI.UNLIMITEDBI OR SMAMVI.TPLSI >= 500000 THEN 
            ASSIGN LD_NetFirst       = 0
                   LD_ChargesFirst   = 0
                   LD_CostFirst      = 0
                   LD_FixedFirst     = POLCOM.Fixed_Stamps
                   LD_StampsFirst    = 0
                   LD_TaxFirst       = 0
                   LD_TotalFirst     = LD_FIXEDFirst
                   expirysub         = (IF polcom.expiry > DATE(7,1,2004) THeN DATE(7,1,2004) ELSE POLCOM.EXPIRY) /*SNA*/
                   COMRATEsub        = 0 
             
                        LI_COVERSI     = 750000000.

        ELSE DO: 
/*          CHECK WHEN MECHANIC */
            IF SMAMVI.PLATENO = "" THEN DO:
              MESSAGE "The plate number for this vehicule is empty!!!!!!!! Cannot proceed!"
               VIEW-AS ALERT-BOX ERROR.
              RETURN "ERROR".
            END.
          
            RUN AnalyzePlate (SMAMVI.PlateNo).
            
            IF SMAMVI.VehUsage <> "1" AND zPlate = "" THEN 
                zPlate = "-".
            IF zPlate = "" OR zPlate = "-" THEN DO:
                FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                                   AND T-MEC.NFROM <= INTEGER(iPlate)
                                   AND T-MEC.CCODE  = zPlate NO-LOCK NO-ERROR.
            END.
            ELSE DO:
                FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                                   AND T-MEC.NFROM <= INTEGER(iPlate) 
                                   AND INDEX(T-MEC.CCODE,zPlate) > 0 NO-LOCK NO-ERROR.
                IF NOT AVAIL T-MEC THEN                    
                    FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                                       AND T-MEC.NFROM <= INTEGER(iPlate) 
                                       AND T-MEC.CCODE = "OTHERS" NO-LOCK NO-ERROR.
            END.
            IF NOT AVAILABLE T-MEC THEN DO:   
                MESSAGE "NOT AVAILABLE MECHANIC TABLE - POLCIY NO" POLCOM.PRODUCT POLCOM.POLICY_NO iPlate zPlate. 
                RETURN "ERROR".
            END.
                
            IF LOOKUP(T-MEC.CMonth,"Feb-March,April,May,June,July,August,September,October,November,December") > 0 THEN DO:
                i = lookup(T-MEC.CMonth,"Feb-March,April,May,June,July,August,September,October,November,December"). 
                MECH_date  = date(I + 2,1,year(today)).
            END. 
            RUN LIB\LASTDAY.P(INPUT MECH_DATE, OUTPUT LAST_DAY).
            MECH_DATE = DATE(MONTH(MECH_DATE),LAST_DAY,YEAR(MECH_DATE)).
                /*            message "1" mech_date.*/
                 /****************IF MECH_DATE < TODAY THEN MECH_DATE + 1 YEAR
                 IF MECHMONTH  IS APRIL MAY JUNE DO NOT ISSUE CERTIFICATE?*******/
            if mech_date <= date(4,30,2003) then mech_date = date(month(mech_date),day(mech_date),year(mech_date) + 1).
                /*            message "2" mech_date.*/
            if mech_date > polcom.expiry then mech_date = polcom.expiry.
                /*            message "3" mech_date.*/
            ASSIGN MONTH_DIFF[2]= (if TRUNCATE(((POLCOM.EXPIRY) - DATE(7,1,2003)) / 31,0) + 1 > 12 then  12 else TRUNCATE(((POLCOM.EXPIRY) - DATE(7,1,2003)) / 31,0) + 1)
                   MONTH_DIFF[1] = (IF TRUNCATE(((mech_date) - DATE(7,1,2003)) / 31,0)  > 12 THEN 12 ELSE TRUNCATE(((mech_date) - DATE(7,1,2003)) / 31,0) + 1).
                /*    message "mec" mech_date "exp" polcom.expiry  skip
                            "diff1" MONTH_DIFF[1] "diff2" MONTH_DIFF[2].*/
                /*    MESSAGE "USAGE" SMAMVI.VEHUSAGE SMAMVI.POL_SERNO.*/
             IF SMAMVI.VEHUSAGE = "1" THEN 
                 ASSIGN LC_CHOSENCATEG = "1"
                        LC_CHOSENSI    = "1"
                        LI_COVERSI     = 750000000.
             ELSE                                   
                RUN Choose_Category.
             
             DO WHILE  LC_CHOSENCATEG = "" OR LC_CHOSENSI = "" OR LC_CHOSENSI = ? OR LC_CHOSENCATEG = ?:
                MESSAGE "Please choose the appropriate category and Sum Insured" 
                VIEW-AS ALERT-BOX ERROR.
                RUN CHOOSE_CATEGORY.
             END. 
             FIND T-CATEG WHERE T-CATEG.CATEG = LC_CHOSENCATEG 
                            AND T-CATEG.SI    = LC_CHOSENSI NO-ERROR.
             IF AVAILABLE T-CATEG THEN ASSIGN LD_NETFIRST = T-CATEG.MINPREM
                                              LI_COVERSI  = T-CATEG.I_SI .
             ELSE DO:
                 MESSAGE "ERROR CATEGORY" VIEW-AS ALERT-BOX ERROR.
                 UNDO SUBF-TRANS.
                 RETURN "ERROR".
             END.   
             RUN CHOOSE_date.
             DO WHILE  LC_CHOSENdate = "" OR  LC_CHOSENdate = ?:
                MESSAGE "Please choose the date for the calculation of the premium" 
                VIEW-AS ALERT-BOX ERROR.
                RUN CHOOSE_date.
             END. 
  
              /*
            message "lc_chosendate" lc_chosendate skip
            "real month-diff" MONTH_DIFF[int(lc_chosendate)] skip
            "LD_NetFirst" LD_NetFirst.*/
            
             if lc_chosendate = "1" then do:
                if mech_date < date(7,1,2003) then do:
                    message "The mechanic date cannot be chosen!!I will choose the expiry date instead."
                    view-as alert-box information.
                    assign expirysub = (if polcom.expiry > date(7,1,2004) then date(7,1,2004) else polcom.expiry)
                           lc_chosendate = "2" .
                end.
                else  expirysub = mech_date.
             end.    
             else expirysub  = (if polcom.expiry > date(7,1,2004) then date(7,1,2004) else polcom.expiry). 
             ASSIGN LD_NetFirst       = LD_NetFirst / 24 * MONTH_DIFF[int(lc_chosendate)]
                    LD_NetFirst       = (IF POLCOM.CUR_CODE = "01" THEN ROUND(LD_NETFIRST,0) ELSE ROUND((LD_NETFIRST / LD_PolCurRate),LI_CurDec))
                    LD_ChargesFirst   = ROUND(LD_NetFirst * LD_CHGPCT / 100, LI_CurDec)
                    LD_CostFirst      = 0 /*POLCOM.Policy_Cost*/
                    LD_FixedFirst     = POLCOM.Fixed_Stamps
                    COMRATEsub        = 30  /*fix for SNA*/
                    COMAMOUNT         = round(LD_NetFirst * comratesub / 100,LI_CurDec).
             IF LD_NETFIRST = 0 THEN DO:
                MESSAGE "ERROR NETPREMIUM" POLCOM.PRODUCT POLCOM.POLICY_NO.
                UNDO SUBF-TRANS.
                RETURN "ERROR".
             END. 
                    /*             message  ld_netfirst "ROUNDUP" LI_RoundUp.*/
             RUN lib\Premium.p (POLCOM.Src_of_Bus,
                                POLCOM.Cur_Code, 
                                LD_NetFirst, 
                                INPUT-OUTPUT LD_ChargesFirst, 
                                LD_CostFirst,
                                LD_FixedFirst,
                                LD_StpRate,
                                LD_TaxRate,
                                LI_RoundUp,
                                OUTPUT  LD_StampsFirst,
                                OUTPUT  LD_TaxFirst,
                                OUTPUT  LD_TotalFirst).
             IF  NOT LD_COMMISSION = "DEF" THEN DO:
                 CASE polcom.com_type:
                    WHEN "1" THEN COMRATEsub = round(comamount / (LD_NetFirst + LD_ChargesFirst),LI_CurDec) * 100.
                    WHEN "2" THEN COMRATEsub = round(comamount / (LD_NetFirst + LD_ChargesFirst + LD_CostFirst),LI_CurDec) * 100.
                    WHEN "3" THEN COMRATEsub = round(comamount / LD_TotalFirst,LI_CurDec) * 100.
                 END CASE.
             END.
        END.
        /*        message "tot" LD_TotalFirst.*/
        IF POLCOM.Cur_Code = "01" THEN 
            ASSIGN LD_LCNet      = LD_NetFirst
                   LD_LCCharges  = LD_ChargesFirst
                   LD_LCCost     = LD_CostFirst
                   LD_LCFixed    = LD_FixedFirst
                   LD_LCStamps   = LD_StampsFirst
                   LD_LCTax      = LD_TaxFirst
                   LD_LCTotal    = LD_TotalFirst.
        ELSE 
            ASSIGN  LD_LCNet       = ROUND((LD_NetFirst * LD_PolCurRate) + LD_RoundUp,0)
                    LD_LCCharges   = ROUND((LD_CHARGESFirst * LD_PolCurRate) + LD_RoundUp,0)
                    LD_LCCost      = ROUND((LD_CostFirst * LD_PolCurRate) + LD_RoundUp,0)
                    LD_LCFixed     = POLCOM.Nbr_Copies * LD_1CopyLC
                    LD_LCStamps    = ROUND((LD_StampsFirst * LD_PolCurRate) + LD_RoundUp,0)
                    LD_LCTax       = ROUND((LD_TaxFirst * LD_PolCurRate) + LD_RoundUp,0)
                    LD_LCTotal     = LD_LCNet + LD_LCCharges + LD_LCCost + LD_LCFixed + LD_LCStamps + LD_LCTax 
                    LD_TOT         = LD_LCTOTAL.
        RUN lib\RoundUp.p (1000, INPUT-OUTPUT LD_LCTotal).   
        ASSIGN ld_diff = LD_lCTotal - ld_tot
              ld_difftax  = round(ld_diff * 0.06,0)
              ld_diffstp  = round(ld_diff * 0.05,0)
              LD_LCTax    = LD_LCTax + ld_difftax
              LD_LCStamps = LD_LCStamps + ld_diffSTP
              LD_LCCharges = LD_LCCharges  +  ld_diff - ( ld_difftax + ld_diffstp).
         
        
         
        /*         MESSAGE "ROUNDED" LD_LCTotal.*/
        MESSAGE "THE PREMIUM WILL BE " LD_LCTOTAL "LBP . ARE YOU SURE YOU WANT TO PROCEED?"
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
                  TITLE "Please Confirm..."
                  UPDATE LL_Work.
         /*IF  LL_Work = ? THEN RETURN NO-APPLY.*/
         IF  LL_Work THEN LL_OK            = TRUE.
         if not ll_ok then do:
            BTN_CERTIFICATES:SENSITIVE = FALSE.
           /* undo subf-trans.*/
            return NO-APPLY.
         end.

RUN CERTIFICATE-SUBF.            
IF RETURN-VALUE <> "" THEN  UNDO subf-TRANS, RETURN "ERROR".

RUN CREATE_ACCDOC.
IF RETURN-VALUE <> "" THEN  UNDO subf-TRANS, RETURN "ERROR".

END.    /* IF NOT LL_SKIP*/

end. /*transa*/
FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator no-lock no-error.

IF NOT LL_SKIP THEN DO:

output to c:\ims\printing.txt.
for each t-excel :
    export t-excel.
end.
output close.
FIND DOCPRINT WHERE DOCPRINT.DOCTYPE   = "01"
                AND DOCPRINT.POL_sERNO = C-SUBFYL.POL_sERNO 
                AND DOCPRINT.SUB_sERNO = C-SUBFYL.SUB_sERNO  NO-ERROR.
IF NOT AVAILABLE DOCPRINT THEN DO:
IF SUBFYL.SUB_TYPE <> "1" THEN DO: MESSAGE "THIS IS NOT A BI ENDORSEMENT". RETURN "ERROR". END.

     RUN CREATE-DOCPRINT(BUFFER SUBFYL).
END.     
ASSIGN TEMP_DOCTYPE  = DOCPRINT.DOCTYPE
       TEMP_POLSERNO = DOCPRINT.POL_sERNO
       TEMP_SUBsERNO = DOCPRINT.SUB_sERNO.
       
LC_Filter = 'DOCPRINT.DOCTYPE = "' +  DOCPRINT.DOCTYPE + '"' + ' AND DOCPRINT.Pol_SerNo = ' + STRING(DOCPRINT.Pol_SerNo) + ' AND DOCPRINT.SUB_SERNO = ' + STRING(DOCPRINT.SUB_SerNo)  . 
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter. 
    END.

RUN UTIL\r-print.w (LC_RepLib,LC_RepName,LC_Title,LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
RUN DELETE_DOCPRINT.
END. 


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CERTIFICATE-SUBF MAIN-WIN 
PROCEDURE CERTIFICATE-SUBF :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
        ASSIGN LI_EndorsNo       = POLGEN.End_SeqGen + 1
               POLGEN.End_SeqGen = LI_EndorsNo.
        CREATE c-subfyl.
        GET-SUBSERNO:
        REPEAT:
            FIND LAST B-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
            LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
            ASSIGN c-subfyl.Sub_SerNo = LI_SubSerNo NO-ERROR.
            IF NOT ERROR-STATUS:ERROR AND
               LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
        END.
                   
                
        ASSIGN c-subfyl.Sub_Type      = LC_SubType
               c-subfyl.Product       = POLCOM.Product
               c-subfyl.Policy_No     = POLCOM.POLICY_NO
               c-subfyl.Endors_No     = LI_EndorsNo
               c-subfyl.Pol_SerNo     = POLCOM.Pol_SerNo
               c-subfyl.Cur_Code      = POLCOM.Cur_Code
               c-subfyl.Src_of_Bus    = POLCOM.Src_of_Bus
               c-subfyl.PIN           = POLCOM.PIN
               c-subfyl.Inception     = DATE(07,01,2003)
               c-subfyl.Expiry        = EXPIRYsub
               c-subfyl.Issued        = TODAY
               c-subfyl.Is_Issued     = yes
               c-subfyl.Sub_Journal   = LC_SubJournal
               c-subfyl.Sub_Status    = LC_SubStatus
               c-subfyl.Acc_Dest      = PRODUCT.Acc_Dest
               c-subfyl.Agt_Code      = POLCOM.Agt_Code
               c-subfyl.IntrodAgt     = POLCOM.IntrodAgt
               c-subfyl.Com_Rate      = /*0*/ COMRATEsub
               c-subfyl.IntrodComRate = 0
               c-subfyl.Paid_in       = LC_PaidIn
               c-subfyl.Pay_Frq       = POLCOM.Pay_Frq
               c-subfyl.Pay_Mode      = /*POLCOM.Pay_Mode*/  "C"
               c-subfyl.Who_Pays      = /*POLCOM.Who_Pays*/ "3" /*third party*/
               c-subfyl.Acc_PIN       = /*POLCOM.Acc_PIN */ polcom.inspin
               c-subfyl.Acc_PIN_Seq   = /*POLCOM.Acc_PIN_Seq*/ 0
               c-subfyl.CC_Seq        = POLCOM.CC_Seq
               c-subfyl.AgencyNo      = POLCOM.AgencyNo
               c-subfyl.Discount      = 0
               c-subfyl.AddDiscount   = 0
               c-subfyl.FC_Net        = LD_NetFirst
               c-subfyl.FC_Charges    = LD_ChargesFirst
               c-subfyl.FC_Cost       = LD_CostFirst
               c-subfyl.FC_Fixed      = LD_FixedFirst
               c-subfyl.FC_Stamps     = LD_StampsFirst
               c-subfyl.FC_Tax        = LD_TaxFirst
               c-subfyl.FC_Total      = LD_TotalFirst
               c-subfyl.LC_Net        = LD_LCNet
               c-subfyl.LC_Charges    = LD_LCCharges
               c-subfyl.LC_Cost       = LD_LCCost
               c-subfyl.LC_Fixed      = LD_LCFixed
               c-subfyl.LC_Stamps     = LD_LCStamps
               c-subfyl.LC_Tax        = LD_LCTax
               c-subfyl.LC_Total      = LD_LCTotal.
               
               /*the total in LBP is rounded to 
                                                                        1000 , request of SNA*/    

run CERTIFICATE-UNPAID.
IF RETURN-VALUE <> "" THEN  RETURN "ERROR".

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CERTIFICATE-UNPAID MAIN-WIN 
PROCEDURE CERTIFICATE-UNPAID :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
define buffer b-polatm for polatm.
DEF VAR DEC_CHAR        AS CHAR  NO-UNDO.
DEF VAR LC_USAGE        AS CHAR  NO-UNDO.
DEF VAR NO_ADDRESS      AS LOG   NO-UNDO.

        CREATE UNPAID.
        ASSIGN UNPAID.ReferCode     = "POL#"
               UNPAID.SerialNo      = c-subfyl.sub_serno
               UNPAID.Product       = POLCOM.Product
               UNPAID.Policy_No     = POLCOM.Policy_No
               UNPAID.ReferNo       = POLCOM.Pol_SerNo
               UNPAID.PIN           = POLCOM.insPIN /*POLCOM.Acc_PIN */ 
               UNPAID.PINSeq        = /*POLCOM.Acc_PIN_Seq*/ 0
               UNPAID.Agt_Code      = POLCOM.Agt_Code
               UNPAID.DueDate       = c-subfyl.Issued
               UNPAID.Discount      = c-subfyl.Discount
               UNPAID.CollectorCode = LC_Collector
               UNPAID.Col_Code      = POLCOM.Col_Code
               UNPAID.Cur_Code      = POLCOM.Cur_Code
               UNPAID.TotalFC       = c-subfyl.FC_Total
               UNPAID.TotalLC       = c-subfyl.LC_Total
               UNPAID.PAIDFC        = 0
               UNPAID.PAIDLC        = 0
               UNPAID.UNCLEAREDFC   = 0
               UNPAID.UNCLEAREDLC   = 0
               UNPAID.DiffXchng     = 0
               UNPAID.PaidDate      = ?
               UNPAID.Prm_Status    = c-subfyl.Sub_Status.
               
               
        FIND T-PREMIUM WHERE T-PREMIUM.T-CURCODE   = c-subfyl.Cur_Code 
                         AND T-PREMIUM.T-ACCDEST   = PRODUCT.ACC_DEST NO-ERROR.
        IF NOT AVAILABLE T-PREMIUM THEN DO:
            CREATE T-PREMIUM.
            ASSIGN T-PREMIUM.T-CURCODE = c-subfyl.CUR_CODE
                   T-PREMIUM.T-ACCDEST = PRODUCT.ACC_DEST.
                   
        END.                     
        ASSIGN T-FCAMT = T-FCAMT + c-subfyl.FC_TOTAL
               T-LCAMT = T-LCAMT + c-subfyl.LC_TOTAL.
               
       
               
        FIND FIRST B-POLATM WHERE B-POLATM.POL_SERNO = POLCOM.POL_SERNO
                              AND B-POLATM.SMA_NO    = 1 no-error.
                              
        CREATE POLATM.
        BUFFER-COPY B-POLATM TO POLATM ASSIGN POLATM.COVER          = "MVBI"
                                              POLATM.ANNCVRPREM     = 0
                                              POLATM.ANN_PREMIUM    = 0
                                              POLATM.COV_EXPIRY     = POLCOM.EXPIRY
                                              POLATM.COV_INCEPTION  = DATE(7,1,2003)
                                              POLATM.SI_AMT = (IF POLCOM.CUR_CODE = "01" THEN LI_COVERSI ELSE ROUND((LI_COVERSI / 1500),2)).
            
     DEC_CHAR = "".
     CASE SMAMVI.VEHUSAGE:
        WHEN "1" THEN LC_USAGE = "PRIVATE".
        WHEN "3" THEN LC_USAGE = "COMMERCIAL".
        WHEN "4" THEN LC_USAGE = "PUBLIC".
        WHEN "5" THEN LC_USAGE = "RENTAL".
        WHEN "6" THEN LC_USAGE = "CONSTRUCTION".
     END CASE.
     
     RUN lib\DecTFWrd.p(c-subfyl.LC_TOTAL,output DEC_CHAR).
     
     FIND PERSONS WHERE PERSONS.PIN = POLCOM.INSPIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN DO:
        MESSAGE "PROBLEM PERSONS"  POLCOM.PRODUCT POLCOM.POLICY_NO POLCOM.INSPIN.
        /*NEXT.*/ 
         RETURN "ERROR".
     END.   
     
     NO_ADDRESS = FALSE.
     FIND ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN
                    AND ADDRESS.adr_seq = polcom.ADR_SEQ NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ADDRESS THEN DO:
        FIND ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN
                        AND ADDRESS.adr_seq = persons.col_adr NO-LOCK NO-ERROR.
         IF NOT AVAILABLE ADDRESS THEN NO_ADDRESS = TRUE.               
     END.        
     /*for other companies: use docprint docdet.*/
     
     FIND DOCPRINT WHERE DOCPRINT.DOCTYPE   = STRING(C-SUBFYL.SUB_TYPE,"99")
                     AND DOCPRINT.POL_SERNO = C-SUBFYL.POL_SERNO
                     AND DOCPRINT.SUB_SERNO = c-subfyl.SUB_SERNO NO-ERROR.
     IF AVAILABLE DOCPRINT THEN DELETE DOCPRINT.
     CREATE DOCPRINT.
     ASSIGN DOCPRINT.DOCTYPE   = "01"
            DOCPRINT.POL_SERNO = POLCOM.POL_SERNO
            DOCPRINT.SUB_SERNO = c-subfyl.SUB_sERNO
            DOCPRINT.PRODUCT   = POLCOM.PRODUCT.
     FOR EACH DOCDET WHERE DOCDET.DOCTYPE   = DOCPRINT.DOCTYPE
                       AND DOCDET.POL_SERNO = DOCPRINT.POL_SERNO
                       AND DOCDET.SUB_SERNO = DOCPRINT.SUB_SERNO :
        DELETE DOCDET.
     END.
     CREATE DOCDET.
     ASSIGN DOCDET.DOCTYPE     = DOCPRINT.DOCTYPE
            DOCDET.POL_SERNO   = DOCPRINT.POL_SERNO
            DOCDET.SUB_SERNO   = DOCPRINT.SUB_SERNO
            DOCDET.DET_SECTION = "A01"
            DOCDET.DET_FLD3    = STRING(c-subfyl.LC_Total,">>>>>>>9")
            docdet.det_fld6    = string(c-subfyl.endors_no)
            DOCDET.DET_FLD5    =  DEC_CHAR.
          
     CREATE DOCDET.
     ASSIGN DOCDET.DOCTYPE     = DOCPRINT.DOCTYPE
            DOCDET.POL_SERNO   = DOCPRINT.POL_SERNO
            DOCDET.SUB_SERNO   = DOCPRINT.SUB_SERNO
            DOCDET.DET_SECTION = "A00"
            docdet.det_fld5    = string(c-subfyl.issued)
            DOCDET.DET_FLD3    = string(c-subfyl.Inception)
            DOCDET.DET_FLD2    = string(c-subfyl.EXPIRY) 
            DOCDET.DET_FLD6    = string(c-subfyl.EXPIRY) .
       
                              
       
     /* here finishes the report thing*/       
     find t-excel where t-excel.t-product   = polcom.product
                    and t-excel.t-policy_no = polcom.policy_no no-error.
     if not available t-excel then do:               
            create t-excel.
            ASSIGN T-excel.T-product     = POLCOM.PRODUCT
                   T-excel.T-policy_no   = POLCOM.POLICY_NO
                   T-excel.T-Endors_No   = c-subfyl.Endors_No  
                   T-excel.T-LC_Total    = c-subfyl.LC_Total   
                   T-excel.T-Inception   = c-subfyl.Inception     
                   T-excel.T-EXPIRY      = c-subfyl.EXPIRY    
                   T-excel.T-wording     = DEC_CHAR     
                   T-excel.T-NAME        = PERSONS.FIRSTNAME + " " + PERSONS.FATHER + " " + PERSONS.FAMILY 
                   T-excel.T-ADDRESS     = (IF NO_ADDRESS THEN "" ELSE ADDRESS.Adr_Line1 + " " +  ADDRESS.Adr_Line2 + " " +  ADDRESS.Adr_Line3)     
                   T-excel.T-BrandName   = ENTRY(1,SMAMVI.BrandName," " )  
                   T-EXCEL.T-TIRAZ       = (IF num-entries(SMAMVI.BrandName," " ) > 1 THEN substring(smamvi.brandname,index(smamvi.brandname ," " ,1)) ELSE "")    
                   T-excel.T-USAGE       = LC_USAGE
                   T-excel.T-ChassisNo   = SMAMVI.ChassisNo     
                   T-excel.T-HorsePower  = SMAMVI.HorsePower     
                   T-excel.T-MotorNo     = SMAMVI.MotorNo     
                   T-excel.T-NbrSeats    = SMAMVI.NbrSeats     
                   T-excel.T-PlateNo     = SMAMVI.PlateNo     
                   T-excel.T-YearMade    = SMAMVI.YearMade     
                   T-excel.T-agt_code    = polcom.agt_code   .
     end.
     
     FIND DOCPRINT WHERE DOCPRINT.DOCTYPE   = "VG"
                AND DOCPRINT.POL_sERNO = C-SUBFYL.POL_sERNO
                AND DOCPRINT.SUB_SERNO = C-SUBFYL.SUB_SERNO NO-ERROR.
     IF NOT AVAILABLE DOCPRINT THEN DO:
          CREATE DOCPRINT.
          ASSIGN DOCPRINT.DOCTYPE   = "VG"
                 DOCPRINT.POL_SERNO = C-SUBFYL.POL_SERNO
                 DOCPRINT.SUB_SERNO = C-subfyl.SUB_sERNO
                 DOCPRINT.PRODUCT   = C-SUBFYL.PRODUCT
                 DOCPRINT.WORDDOC   = STRING(C-SUBFYL.EXPIRY)
                 DOCPRINT.WORDHDR   = STRING(C-SUBFYL.LC_TOTAL,">>>>>>>>9") + "|" +  DEC_CHAR.
     END.                
  
           
 
RETURN "".


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeCommission MAIN-WIN 
PROCEDURE ChangeCommission :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\ChangSCom.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckDeclaration MAIN-WIN 
PROCEDURE CheckDeclaration :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF VAR i AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR nFields AS INT NO-UNDO.
DEF VAR iFieldNo AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF PRODUCT.Group_Pol OR
      PRODUCT.Long_Term OR
      PRODUCT.Package OR
      PRODUCT.FleetPolicy THEN RETURN "".
   IF (POLCOM.Rec_Type = "1" OR 
       POLCOM.Rec_Type = "2") AND 
       POLCOM.Expiry <= TODAY THEN DO:
      FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
                   AND CODES.Code     = "DECLARATION" NO-LOCK NO-ERROR.
      IF AVAILABLE CODES AND
         LOOKUP(POLCOM.Product, CODES.Frn_Full) > 0 THEN DO:
         ASSIGN LL_DeclPolicy = yes.
      END.
      ELSE DO:
         FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
                      AND CODES.Code     = "DECLARATION-" + POLCOM.Product NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CODES THEN RETURN "".
         iFieldNo = INTEGER(CODES.Eng_Short).
         IF iFieldNo = 0 THEN RETURN "".
         DO i = 1 TO POLCOM.Nbr_Risks:
            FIND POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
                            AND POLSDATA.SMA_No = i
                             AND POLSDATA.FieldNo = iFieldNo NO-LOCK NO-ERROR.
            IF AVAILABLE POLSDATA THEN DO:
               IF POLSDATA.FieldValue = "yes" THEN DO:
                  LL_DeclPolicy = yes.
                  LEAVE.
               END.
            END.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Choose_Category MAIN-WIN 
PROCEDURE Choose_Category :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_CATEG       AS CHAR  NO-UNDO.
DEF VAR ll_cancel      AS LOG   NO-UNDO.
DEF VAR LC_SI          AS CHAR  NO-UNDO.
LC_CATEG = "I-Private,II-Taxis,III-Private Buses and School Buses,IV-Commercial Buses&Transport Vans,
            V-Private pick-ups & Commercial Pick-ups,VI-Trucks &Towage Trucks,VII-Tractors ExcavatorsBulldozers,
            VIII-Flammable Tankers,IX-Scooters and Motorcycles,X-Driving School Vehicules|1,2,3,4,5,6,7,8,9,10".
RUN UTIL\INPCOMBO.W ("Choose Category","Select",lc_categ,"", INPUT-OUTPUT LC_CHOSENCATEG,INPUT-OUTPUT ll_cancel).

IF LL_CANCEL THEN RETURN "".
CASE LC_CHOSENCATEG:
WHEN "3" OR WHEN "4" THEN  LC_SI = "750 Million,1 Billion,1.5 Billion|1,2,3".
WHEN "6" THEN LC_SI = "1 Billion|2".
WHEN "8" THEN LC_SI = "1.5 Billion, 3 Billion|3,4".
OTHERWISE LC_sI = "750 Million|1".

END CASE.

RUN UTIL\INPCOMBO.W ("Choose Sum Insured","Select",lc_si,"", INPUT-OUTPUT LC_CHOSENSI,INPUT-OUTPUT ll_cancel).
IF LL_CANCEL THEN RETURN "".

/*1 750 M
  2  1  B
  3 1.5 B
  4 3 B */
  /*
FIND T-CATEG  WHERE T-CATEG.CATEG = LC_CHOSENCATEG 
                AND T-CATEG.SI    = LC_CHOSENSI NO-ERROR.
IF NOT AVAILABLE T-CATEG THEN RETURN "ERROR".
LD_VALUE = T-CATEG.MinPrem.                 
    */               


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHOOSE_DATE MAIN-WIN 
PROCEDURE CHOOSE_DATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_date        AS CHAR  NO-UNDO.
DEF VAR ll_cancel      AS LOG   NO-UNDO.
DEF VAR LC_SI          AS CHAR  NO-UNDO.
DEF VAR TEMP_EXP       AS DATE  NO-UNDO.
TEMP_EXP = (if polcom.expiry > date(7,1,2004) then date(7,1,2004) else polcom.expiry).
lc_date = "Mechanic Date" + string(mech_date) + "," + "Expiry Date" + string(temp_exp).
lc_date = lc_date + "|1,2".
/*LC_date = "Mechanic Date,Expiry Date|1,2".*/
RUN UTIL\INPCOMBO.W ("Choose date","Select",lc_date,"", INPUT-OUTPUT LC_chosendate,INPUT-OUTPUT ll_cancel).

IF LL_CANCEL THEN RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeComAmt MAIN-WIN 
PROCEDURE ComputeComAmt :
/*------------------------------------------------------------------------------
  Purpose: cComBasis in POLCOM.Com_Type 
           ""  = Net Premium
           "1" = Net+Charges
           "2" = Net+Charges+Cost
           "3" = Gross Premium
------------------------------------------------------------------------------ */
DEF VAR dBasisAmt AS DEC NO-UNDO.
DEF VAR dBasisAmtLC AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   run lib\GetComBasic.p (buffer polcom, buffer subfyl, "",output dBasisAmt, output dBasisAmtLC).
   ASSIGN LD_ComAmt     = ROUND(dBasisAmt   * SUBFYL.Com_Rate / 100, LI_CurDec)
          LD_ComAmtLC   = ROUND(dBasisAmtLC * SUBFYL.Com_Rate / 100, LI_CurDec).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREATE-DOCPRINT MAIN-WIN 
PROCEDURE CREATE-DOCPRINT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF PARAMETER BUFFER SUBFYL FOR SUBFYL .
DEF VAR DEC_CHAR   AS CHAR NO-UNDO.
RUN lib\DecTFWrd.p(subfyl.LC_TOTAL,output DEC_CHAR).
FIND DOCPRINT WHERE DOCPRINT.DOCTYPE   = STRING(SUBFYL.SUB_TYPE,"99")
                AND DOCPRINT.POL_SERNO = SUBFYL.POL_SERNO
                AND DOCPRINT.SUB_SERNO = subfyl.SUB_SERNO NO-ERROR.
IF AVAILABLE DOCPRINT THEN DELETE DOCPRINT.
CREATE DOCPRINT.
ASSIGN DOCPRINT.DOCTYPE   = "01"
       DOCPRINT.POL_SERNO = SUBFYL.POL_SERNO
       DOCPRINT.SUB_SERNO = subfyl.SUB_sERNO
       DOCPRINT.PRODUCT   = SUBFYL.PRODUCT.
         
FOR EACH DOCDET WHERE DOCDET.DOCTYPE   = DOCPRINT.DOCTYPE
                  AND DOCDET.POL_SERNO = DOCPRINT.POL_SERNO
                  AND DOCDET.SUB_SERNO = DOCPRINT.SUB_SERNO :
   DELETE DOCDET.
END.
CREATE DOCDET.
ASSIGN DOCDET.DOCTYPE     = DOCPRINT.DOCTYPE
       DOCDET.POL_SERNO   = DOCPRINT.POL_SERNO
       DOCDET.SUB_SERNO   = DOCPRINT.SUB_SERNO
       DOCDET.DET_SECTION = "A01"
       DOCDET.DET_FLD3    = STRING(subfyl.LC_Total,">>>>>>>9")
       DOCDET.DET_FLD5    =  DEC_CHAR
       docdet.det_fld6    = string(subfyl.endors_no).
     
CREATE DOCDET.
ASSIGN DOCDET.DOCTYPE     = DOCPRINT.DOCTYPE
       DOCDET.POL_SERNO   = DOCPRINT.POL_SERNO
       DOCDET.SUB_SERNO   = DOCPRINT.SUB_SERNO
       DOCDET.DET_SECTION = "A00"
       docdet.det_fld5    = string(subfyl.issued)
       DOCDET.DET_FLD3    = string(subfyl.Inception)
       DOCDET.DET_FLD2    = string(subfyl.EXPIRY) 
       DOCDET.DET_FLD6    = string(subfyl.EXPIRY) .
  
RETURN "".              

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREATEDOCDETAIL MAIN-WIN 
PROCEDURE CREATEDOCDETAIL :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF INPUT PARAMETER PI_DocNo    AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_DocSeq   AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_PIN      AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_PINSeq   AS INT      NO-UNDO.
    DEF INPUT PARAMETER PC_Libelle  AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_AccCur   AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_OrgCur   AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_GLNO     AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PI_SIGN     AS INT      NO-UNDO.
    DEF INPUT PARAMETER PD_FCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_LCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_CCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_OCAmt    AS DEC      NO-UNDO.
    
    CREATE GLDOCDET.
    ASSIGN GLDOCDET.Fiscal_Year = STRING(YEAR(TODAY))
           GLDOCDET.Station_No  = INTEGER(GC_STATION)
           GLDOCDET.Doc_No      = PI_DocNo
           GLDOCDET.Doc_Seq     = PI_DocSeq
           GLDOCDET.Doc_Date    = TODAY 
           GLDOCDET.Third_Party = (PI_PIN > 0)
           GLDOCDET.PIN         = PI_PIN
           GLDOCDET.PIN_Seq     = PI_PINSeq
           GLDOCDET.GL_No       = PC_GLNO
           GLDOCDET.Cur_Code    = PC_AccCur
           GLDOCDET.Doc_Libelle = PC_Libelle
           GLDOCDET.FC_Amount   = (PD_FCAmt * PI_Sign)
           GLDOCDET.LC_Amount   = (PD_LCAmt * PI_Sign)
           GLDOCDET.CC_Amount   = (PD_CCAmt * PI_Sign)
           GLDOCDET.OC_Amount   = ABSOLUTE(PD_OCAmt)
           GLDOCDET.Org_Cur     = PC_OrgCur
           GLDOCDET.Anl_Status  = ""
           GLDOCDET.Formula_ID  = "".

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREATEDOCHDR MAIN-WIN 
PROCEDURE CREATEDOCHDR :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF INPUT PARAMETER PC_Libel  AS CHAR  NO-UNDO.
    DEF INPUT PARAMETER PI_DocNo  LIKE GLDOCHDR.Doc_No     NO-UNDO.
    DEF INPUT PARAMETER PD_TotLC  LIKE GLDOCHDR.LC_CREDIT  NO-UNDO.
    DEF INPUT PARAMETER PC_DocSrc LIKE GLDOCHDR.Doc_Source NO-UNDO.
    DEF INPUT PARAMETER PI_SubSerNo LIKE SUBFYL.Sub_SerNo  NO-UNDO.
    CREATE GLDOCHDR.
    ASSIGN GLDOCHDR.Fiscal_Year  = STRING(YEAR(TODAY))
           GLDOCHDR.Station_No   = INTEGER(GC_STATION)
           GLDOCHDR.Doc_No       = PI_DocNo
           GLDOCHDR.Doc_Date     = TODAY 
           GLDOCHDR.Doc_Source   = PC_DocSrc
           GLDOCHDR.Doc_Desc     = PC_Libel
           GLDOCHDR.LC_Credit    = ABSOLUTE(PD_TotLC) 
           GLDOCHDR.LC_Debit     = ABSOLUTE(PD_TotLC)
           GLDOCHDR.Link_Type    = "(" + PC_DocSrc + ")"
           GLDOCHDR.Link_Refer   = TRIM(STRING(PI_SubSerNo, ">>>>>>>>9"))
           GLDOCHDR.Nbr_Details  = 2 
           GLDOCHDR.User_No      = GI_USERNO
           GLDOCHDR.Balanced     = no
           GLDOCHDR.Posted       = no
           GLDOCHDR.Reversed     = no.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREATE_ACCDOC MAIN-WIN 
PROCEDURE CREATE_ACCDOC :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_CCurRate   AS DEC     NO-UNDO.
DEF VAR LI_CCDec      AS INT     NO-UNDO.
DEF VAR LC_LIBELLE    AS CHAR    NO-UNDO. 
DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR  LI_DocSeq    AS INT     NO-UNDO.
DEF VAR LC_UnpPremAcc AS CHAR    NO-UNDO.
DEF VAR LC_PremIncAcc AS CHAR    NO-UNDO.

DEF VAR LR_HDRRECID   AS RECID   NO-UNDO.

RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).

FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN RETURN "NO-CC-CY".
      LI_CCDec = CURRENCY.Nbr_Dec.
FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(YEAR(TODAY))
                         AND GLDOCHDR.Station_No  = INTEGER(GC_STATION) NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR THEN LI_DocNo = GLDOCHDR.Doc_No.
ELSE LI_DocNo = 0.

FOR EACH T-PREMIUM NO-LOCK:
    ASSIGN LC_LIBELLE = "CERTIFICATES FOR MOTOR PRODUCTS"
           LI_DocNo = LI_DocNo + 1.
 
    RUN lib\GetGLAcc.p ("_GL-END-MONTH", "RECEIV-PREMIUMS",
                       ("M" + T-PREMIUM.T-AccDest), OUTPUT LC_UnpPremAcc). 
    RUN lib\GetGLAcc.p ("_GL-TRANSITORY","REG-ACC-PROD", 
                       ("M" + T-PREMIUM.T-AccDest), OUTPUT LC_PremIncAcc). 
                     
    IF T-PREMIUM.T-CurCode = SYSENV.Budget_Cur THEN 
        ASSIGN T-PREMIUM.T-CCAMT = T-PREMIUM.T-FCAMT.
    ELSE 
        ASSIGN T-PREMIUM.T-CCAMT = ROUND(T-PREMIUM.T-LCAMT / LD_CCurRate, LI_CCDec).
    RUN CreateDocHdr (LC_Libelle, LI_DocNo, T-PREMIUM.T-LCAMT, "S5" /*ASK MICHEL*/, SUBFYL.Sub_SerNo /*ASK MICHEL*/).
    LI_DocSeq = 1.
    RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", T-PREMIUM.T-CurCode,
                         LC_UnpPremAcc, -1 , 
                         T-PREMIUM.T-LCAMT,T-PREMIUM.T-LCAMT, 
                         T-PREMIUM.T-CCAMT, T-PREMIUM.T-FCAMT).
    LI_DocSeq = 2.
    RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", T-PREMIUM.T-CurCode,
                         LC_PremIncAcc, 1, 
                         T-PREMIUM.T-LCAMT,T-PREMIUM.T-LCAMT, 
                         T-PREMIUM.T-CCAMT, T-PREMIUM.T-FCAMT).
    
    ASSIGN LR_HDRRECID = RECID(GLDOCHDR).
    /* testing Post Created Document */
      RUN acc\gl\Doc-Chck.p (LR_HDRRECID).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "Error [" + RETURN-VALUE + "] Occured while testing Post Document!" SKIP(1)
                "Please Inform Data Quest Immediately." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LC_Work = GC_Dir + "GLDocErr.txt".
         RUN acc\gl\R-AcDoc.p (LR_HDRRECID, OUTPUT LC_WORK).
         RUN util\ViewFilD.w (LC_WORK).
         RETURN "ERROR".
      END.
      RUN acc\gl\Doc-POST.p (LR_HDRRECID).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "Error [" + RETURN-VALUE + "] Occured while Posting Document!" SKIP(1)
                "Please Inform Data Quest Immediately." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DELETE_DOCPRINT MAIN-WIN 
PROCEDURE DELETE_DOCPRINT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND DOCPRINT WHERE DOCPRINT.DOCTYPE   = TEMP_DOCTYPE
                AND DOCPRINT.POL_sERNO = TEMP_POLSERNO
                AND DOCPRINT.SUB_sERNO = TEMP_SUBSERNO NO-ERROR  .
IF AVAILABLE DOCPRINT THEN  DO:
DELETE DOCPRINT.                
FOR EACH DOCDET WHERE DOCDET.DOCTYPE   = TEMP_DOCTYPE
                  AND DOCDET.POL_SERNO =  TEMP_POLSERNO
                  AND DOCDET.SUB_SERNO = TEMP_SUBSERNO :
   DELETE DOCDET.
END.
END.




END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DevBornDeadReceipt MAIN-WIN 
PROCEDURE DevBornDeadReceipt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cRefer    AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   cRefer = (IF SUBFYL.FC_Total > 0 THEN "POL#" ELSE "REF#").
   FIND UNPAID WHERE UNPAID.ReferCode = cRefer
                 AND UNPAID.SerialNo = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN DO:
      MESSAGE "Unpaid Record  was NOT FOUND!" SKIP(1)
              "Born Dead is Not Possible!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   MESSAGE "UNPAID.Prm_Status: " UNPAID.Prm_Status SKIP "UNPAID.PaidFC: " UNPAID.PaidFC SKIP "UNPAID.UnclearedFC: " UNPAID.UnclearedFC. 


   IF (UNPAID.Prm_Status = "U" AND
       UNPAID.PaidFC = 0 AND UNPAID.UnclearedFC = 0) OR
      (UNPAID.Prm_Status = "P" AND
       SUBFYL.Pay_Mode = "A") OR
      (SUBFYL.Sub_Status = "W" AND GL_DEVELOP) THEN DO:
      LL_Work = no.
   END.
   ELSE DO:
      MESSAGE "Premium Must be UNPAID (w/o Down Payment) OR," SKIP 
              "Paid in A/c, Otherwise Born Dead is Not Possible!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF UNPAID.Prm_Status = "W" AND GL_DEVELOP AND unpaid.sent = "S" THEN DO: /* BY A.K.*/
       MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
               "Premium Still waiting for collection feedback" SKIP
               "Born Dead Cancellation is Not Possible!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   FIND FIRST B-SUBFYL WHERE B-SUBFYL.Product   = SUBFYL.Product
                         AND B-SUBFYL.Policy_No = SUBFYL.Policy_No
                         AND B-SUBFYL.Issued    > SUBFYL.Issued
                         AND (INDEX("QD", B-SUBFYL.Sub_Status) = 0) 
                         AND B-SUBFYL.Sub_SerNo <> SUBFYL.Sub_SerNo NO-LOCK NO-ERROR. 
   IF AVAILABLE B-SUBFYL THEN DO:
      IF B-SUBFYL.Sub_Type = "3" THEN DO:
         IF NOT GL_Develop THEN DO:
            MESSAGE "Receipts Born Dead Cancellation Should be Done Starting" SKIP
                    "from the Last Issued Receipt and Backwards." SKIP(1)
                    "Receipt:" TRIM(STRING(B-SUBFYL.Endors_No)) "Issued on:" STRING(B-SUBFYL.Issued,"99/99/9999") SKIP
                    "From:" STRING(B-SUBFYL.Inception,"99/99/9999") "To:" STRING(B-SUBFYL.Expiry,"99/99/9999") SKIP
                    "is Still NOT Cancelled!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
      END.
      ELSE DO:
         IF NOT GL_Develop THEN DO:
            MESSAGE "Policy was Subject to Technical Amendment:"  TRIM(STRING(SUBFYL.Endors_No)) "Issued on:" STRING(B-SUBFYL.Issued,"99/99/9999") SKIP
                 "after this Receipt was ISSUED, therefore, Born Dead Cancellation is No More Possible." SKIP(1)
                 "In case you're just Cancelling this Receipt, then you must Issue a" SKIP
                 "Technical Endorsement, or Cancel the Policy if this is your Intention." SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
            RETURN "ERROR".
         END.
      END.
   END.
   /*
   FIND FIRST B-SUBFYL WHERE B-SUBFYL.Product   = SUBFYL.Product
                         AND B-SUBFYL.Policy_No = SUBFYL.Policy_No
                         AND B-SUBFYL.Inception < POLCOM.Inception 
                         AND B-SUBFYL.Sub_Status = "U" NO-LOCK NO-ERROR. 
   IF AVAILABLE B-SUBFYL THEN DO:
      IF NOT GL_Develop THEN DO:
         MESSAGE "Receipt no:" TRIM(STRING(B-SUBFYL.Endors_No)) "Issued on:" STRING(B-SUBFYL.Issued,"99/99/9999") SKIP
                 "From:" STRING(B-SUBFYL.Inception,"99/99/9999") "To:" STRING(B-SUBFYL.Expiry,"99/99/9999") SKIP
                 "which belong to the Previous Policy Period is Still UNPAID!" SKIP(1)
                 "Born Dead of Recent Receipts is NOT Possible!." SKIP(1) 
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   */
   MESSAGE "Sure you Want to Cancel Receipt no:" TRIM(STRING(SUBFYL.Endors_No)) " as BORN DEAD?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm Receipt Born Dead Cancelllation..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN LL_Work = no
          LC_Program = GetProgram("insur\funds\DevRBrnDead.p", GL_Develop).
BORD-DEAD:
   DO TRANSACTION
      ON ERROR  UNDO BORD-DEAD, RETURN "ERROR"
      ON ENDKEY UNDO BORD-DEAD, RETURN "ERROR"
      ON QUIT   UNDO BORD-DEAD, RETURN "ERROR"
      ON STOP   UNDO BORD-DEAD, RETURN "ERROR":

      FIND POLCOM WHERE RECID(POLCOM) = POL-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Policy Record Currently Locked by another user!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      IF SUBFYL.FC_Net <> 0 THEN ASSIGN POLCOM.Next_Premium = SUBFYL.Inception.
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN DO:
         MESSAGE "Product:" POLCOM.Product "Was NOT FOUND!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      {insur\SeekProdStr.i}
      /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                     AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR. */
      IF NOT AVAILABLE PRODSTR THEN DO:
         MESSAGE "Strategy:" POLCOM.Product "-" STRING(POLCOM.Str_No,"9999") "Was NOT FOUND!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.

      IF SUBFYL.Sub_Type = "3" AND
         SUBFYL.FC_Net <> 0 AND
         (SUBFYL.Pay_Frq = "Y" OR
          (INDEX("HQM", SUBFYL.Pay_Frq) > 0 AND PRODUCT.Long_Term AND
           DAY  (SUBFYL.Inception) = DAY  (POLCOM.Inception) AND
           MONTH(SUBFYL.Inception) = MONTH(POLCOM.Inception) AND
           YEAR (SUBFYL.Inception) = YEAR (POLCOM.Inception))) THEN DO:
         POLCOM.NextRIPrem = SUBFYL.Inception.
      END.

      RUN VALUE(LC_Program) (BUFFER POLCOM,
                             BUFFER PRODUCT,
                             BUFFER PRODSTR,
                             BUFFER SUBFYL,
                             BUFFER UNPAID,
                             SUBFYL.Inception,
                             OUTPUT LL_Work).
      LC_Work = RETURN-VALUE.
      IF LL_Work THEN DO:
         /*-------if subfyl is the first of an image re-active previous image----------------*/ 
          IF (GC_CoDir = "Capital" AND LOOKUP("ReceiptSameRI", PRODUCT.ProductScope) > 0)
             OR PRODUCT.ALPRODUCT AND POLCOM.Policy_Seq <> 0 AND
             SUBFYL.Sub_Type = "6" AND SUBFYL.FC_Net <> 0 AND
             (SUBFYL.Pay_Frq = "Y" OR
              (INDEX("HQM", SUBFYL.Pay_Frq) > 0 AND PRODUCT.Long_Term AND
               DAY  (SUBFYL.Inception) = DAY  (POLCOM.EXPIRY) AND
               MONTH(SUBFYL.Inception) = MONTH(POLCOM.EXPIRY)
              )
             ) THEN DO:

              /* Restore the Last Inforce/Amended Image of the Policy */
              FIND FIRST BUF-POLCOM WHERE BUF-POLCOM.Rec_Type    = "2"
                                      AND BUF-POLCOM.Product     = POLCOM.Product
                                      AND BUF-POLCOM.Policy_No   = POLCOM.Policy_No
                                      AND BUF-POLCOM.Policy_Seq  < POLCOM.Policy_Seq /*added By E.Bitar and Viviane on 26/07/2005*/
                                      /*AND BUF-POLCOM.Status_Code = "A"*/
                                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
              IF NOT AVAILABLE BUF-POLCOM THEN DO:
                 MESSAGE "Could not Find Last In Force Policy Record " SKIP(1)
                    VIEW-AS ALERT-BOX ERROR.
                 UNDO BORD-DEAD, RETURN "ERROR".
              END.
              ASSIGN BUF-POLCOM.Rec_Type    = "1"       /*Current Record*/
                     BUF-POLCOM.Status_Code = POLCOM.Status_Code /*"I"*/       /*In Force*/
                     BUF-POLCOM.Status_Date = POLCOM.Status_Date /*TODAY*/
                     LC_Work = "*** BORN DEAD CANCELLATION EFFECT - Policy# " + BUF-POLCOM.Product + "/" + 
                            TRIM(STRING(BUF-POLCOM.Policy_No, ">>>>>>>9")) + 
                            "-" + STRING(BUF-POLCOM.Policy_Seq, "9999") + 
                            " s/n: " + TRIM(STRING(BUF-POLCOM.Pol_SerNo, ">>>>>>>9")) + " REINSTATED.".
               ASSIGN POLCOM.Rec_Type = "3" NO-ERROR.
               IF ERROR-STATUS:ERROR THEN DO:
                   li_i = 3.
                   REPEAT:
                       li_i = li_i + 1.
                       FIND X-POLCOM WHERE X-POLCOM.Rec_Type   = STRING(li_i)
                                       AND X-POLCOM.Product    = POLCOM.Product
                                       AND X-POLCOM.Policy_No  = POLCOM.Policy_No
                                       AND X-POLCOM.Policy_Seq = POLCOM.Policy_Seq NO-LOCK NO-ERROR.
                       IF NOT AVAIL X-POLCOM THEN LEAVE.
                   END.
                   FIND X-POLCOM WHERE X-POLCOM.Rec_Type   = "3"
                                   AND X-POLCOM.Product    = POLCOM.Product
                                   AND X-POLCOM.Policy_No  = POLCOM.Policy_No
                                   AND X-POLCOM.Policy_Seq = POLCOM.Policy_Seq EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                   IF AVAIL X-POLCOM THEN
                       X-POLCOM.Rec_Type = STRING(li_i).
                   ASSIGN POLCOM.Rec_Type = "3".
               END.

              RUN SYSLOG IN DQ-LIB1 (LC_Work). 


          END.
         
         /* ----------------------- */
         FIND POLCOM WHERE RECID(POLCOM) = POL-REC NO-LOCK NO-ERROR.
         MESSAGE "Receipt no:" TRIM(STRING(SUBFYL.Endors_No)) "was Successfully CANCELLED as BORN DEAD." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         LC_Work = (IF LC_Work = "DO-NOT-CANCEL" 
                       THEN "You've Pressed CANCEL." 
                       ELSE "Reason: " + LC_Work).
         MESSAGE "Receipt no:" TRIM(STRING(SUBFYL.Endors_No)) "WAS NOT CANCELLED." SKIP(1)
                 LC_Work SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
END.
RETURN "".
END PROCEDURE.


.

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
  DISPLAY LC_Product CB_Product LI_PolicyNo LC_MName LL_ExternalPolicy LC_Source 
          LL_IsIssued LC_PayMode LC_WhoPays LC_LocalCY LD_ChgPct cAgency 
          LC_AgtCode LC_AgentName cComBasis LD_Discount LD_AddDiscount LI_Holder 
          LC_HolderName LI_InsPIN LC_InsuredName LI_Holder1 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SUBFYL THEN 
    DISPLAY SUBFYL.AgencyNo 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Reports B_HELP B_Done LC_Product 
         CB_Product LI_PolicyNo LL_ExternalPolicy MAIN-BRW LC_Source 
         LL_IsIssued BTN_comfile BN_PiadUp Bn_Manual LC_PayMode LC_WhoPays 
         Bn_Receipt BTN_CERTIFICATES 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
OPEN QUERY MAIN-BRW FOR EACH {&MAIN-TABLE} 
                        {&MAIN-WHERE} NO-LOCK
                        {&MAIN-By-1}.
  LL_WORK = no.
  IF MAIN-REC <> ? THEN DO:
     REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
     IF ERROR-STATUS:ERROR THEN LL_WORK = yes.
  END.
  ELSE 
     LL_Work = yes.
  IF LL_Work THEN DO:
     GET FIRST MAIN-BRW NO-LOCK.
     IF AVAILABLE {&MAIN-TABLE} THEN
        MAIN-REC = RECID({&MAIN-TABLE}).
  END.
  REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCMainBrw MAIN-WIN 
PROCEDURE OVCMainBrw :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      RUN Update_Buttons.
    /*MARIE*/
    /*MESSAGE SUBFYL.PRODUCT SKIP SUBFYL.POLICY_NO SKIP SUBFYL.POL_sERNO SKIP.*/
    DEF BUFFER B-SUBFYL FOR SUBFYL.
    IF SUBFYL.SUB_TYPE = "1" THEN DO:
        FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT.
        IF PRODUCT.TEMPLATECODE = "AMI" THEN DO:
            FIND POLATM WHERE POLATM.POL_SERNO = POLCOM.POL_SERNO
                          AND POLATM.SMA_NO    = 1 
                          AND POLATM.COVER     = "MVBI" NO-ERROR.
            IF AVAILABLE POLATM THEN DO:
                FIND B-SUBFYL WHERE LOOKUP(B-SUBFYL.SUB_TYPE,"0,1,3,7") > 0 
                                AND B-SUBFYL.PRODUCT   = SUBFYL.PRODUCT
                                AND B-SUBFYL.POLICY_NO = SUBFYL.POLICY_NO
                                AND B-SUBFYL.POL_sERNO = SUBFYL.POL_SERNO
                                AND B-SUBFYL.ISSUED < SUBFYL.ISSUED
                                AND RECID(B-SUBFYL)   <> RECID(SUBFYL) NO-ERROR.
                IF AVAILABLE B-SUBFYL THEN DO:
              
                     BN_BORNDEAD:SENSITIVE = (Subfyl.Is_Issued ). /*TRUE.*/
                END.
                /*******
                for each B-SUBFYL WHERE LOOKUP(B-SUBFYL.SUB_TYPE,"0,1,3") > 0 
                                AND B-SUBFYL.PRODUCT   = SUBFYL.PRODUCT
                                AND B-SUBFYL.POLICY_NO = SUBFYL.POLICY_NO
                                AND B-SUBFYL.POL_sERNO = SUBFYL.POL_SERNO
                                AND B-SUBFYL.ISSUED < SUBFYL.ISSUED
                                AND RECID(B-SUBFYL)   <> RECID(SUBFYL) NO-lock:
                                message subfyl.sub_type subfyl.endors_no subfyl.pol_Serno.
               end.                 

            ********/
            END.               
        END.
    END.
    /*MARIE*/
      ASSIGN MAIN-REC = RECID({&MAIN-TABLE})
             POL-REC  = RECID(POLCOM).
      RUN lib\GetFull.p ("_SUB-STATUS", SUBFYL.Sub_Status, "0", no, OUTPUT LC_Status).
      RUN lib\GetCYDes.p(SUBFYL.Cur_Code, no, OUTPUT LC_WORK).
      
      ASSIGN LC_PolCur     = ENTRY(2, LC_WORK)
             LI_CurDec     = INTEGER(ENTRY(3,LC_Work))
             LC_AgtCode    = SUBFYL.Agt_Code
             LI_InsPIN     = POLCOM.InsPIN
             LI_Holder     = SUBFYL.PIN
             LI_Holder1    = SUBFYL.Acc_PIN
             LD_ChgPct     = POLCOM.ChargesPct
              LD_ComRate    = SUBFYL.Com_Rate
             LL_IsIssued   = SUBFYL.Is_Issued
             LC_Source     = SUBFYL.Src_of_Bus
             LC_PayMode    = SUBFYL.Pay_Mode
             LC_WhoPays    = SUBFYL.Who_Pays
             LI_AccPIN     = SUBFYL.Acc_PIN
             LI_AccSeq     = SUBFYL.Acc_PIN_Seq
             LI_CCSeq      = SUBFYL.CC_Seq
             LD_Net        = SUBFYL.FC_Net
             LD_Charges    = SUBFYL.FC_Charges 
             LD_Cost       = SUBFYL.FC_Cost
             LD_Fixed      = SUBFYL.FC_Fixed 
             LI_Copies     = POLCOM.Nbr_Copies
             LD_Stamps     = SUBFYL.FC_Stamps /* + SUBFYL.FC_StpCost */
             LD_AddStamps  = SUBFYL.FC_ExtraStamps
             LD_AddStampsLC  = SUBFYL.LC_ExtraStamps
             LD_Tax        = SUBFYL.FC_Tax    /* + SUBFYL.FC_TaxCost */
             LD_Total      = SUBFYL.FC_Total
             LD_NetLC      = SUBFYL.LC_Net
             LD_ChargesLC  = SUBFYL.LC_Charges 
             LD_CostLC     = SUBFYL.LC_Cost
             LD_FixedLC    = SUBFYL.LC_Fixed 
             LD_StampsLC   = SUBFYL.LC_Stamps /* + SUBFYL.LC_StpCost */
             LD_TaxLC      = SUBFYL.LC_Tax    /* + SUBFYL.LC_TaxCost */
             LD_TotalLC    = SUBFYL.LC_Total
             LD_Inception  = SUBFYL.Inception
             LD_Expiry     = SUBFYL.Expiry
             LC_AccDest    = SUBFYL.Acc_Dest
             LC_SubJournal = SUBFYL.Sub_Journal
             LI_SubSerNo   = SUBFYL.Sub_SerNo
             LI_PolSerNo   = SUBFYL.Pol_SerNo
             LD_Discount   = SUBFYL.Discount
             LD_AddDiscount = SUBFYL.AddDiscount
             LD_PolRate    = SUBFYL.LC_Net / SUBFYL.FC_Net.
      /* Added by A.J. on 31/10/2003 */
      RUN insur\cmpcom.p(BUFFER subfyl, OUTPUT LD_ComRate, OUTPUT LD_ComAmt).
      ASSIGN LD_ComAmtLC = ROUND(LD_ComAmt * SUBFYL.LC_Net / SUBFYL.FC_Net, LI_CurDec).
      /**/
      /* raffi jan 26 06 */
      IF PRODUCT.Alproduct THEN Bn_ChangeCom:LABEL = "Set Commission to Zero".
     
      /* end Raffi */

      RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PolCurRate).
      RUN lib\GetAName.p  (SUBFYL.Agt_Code, no, OUTPUT LC_AgentName).
      RUN lib\GetPName.p  (SUBFYL.PIN,      no, OUTPUT LC_HolderName).
      RUN lib\GetAgency.p (SUBFYL.AgencyNo, no, OUTPUT cAgency).
      ASSIGN LD_CYRatDif = ABSOLUTE(LD_PolCurRate - LD_PolRate).
      IF POLCOM.InsPIN <> POLCOM.PIN THEN DO:
         IF POLCOM.InsPIN <> 0 THEN DO:
            RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_InsuredName).
         END.
         ELSE DO:
            ASSIGN LC_InsuredName = "".
         END.
      END.
      ELSE DO:
         ASSIGN LC_InsuredName = LC_HolderName.
      END.
      IF LI_AccPIN > 0 AND LI_AccSeq > 0 THEN DO:
         IF LC_PayMode = "B" THEN DO:
            ASSIGN LI_AccPIN:LABEL = "B/Order".
            RUN lib\GetPName.p (LI_AccPIN, no, OUTPUT LC_AccountName).
            FIND BANKS WHERE BANKS.PIN = LI_AccPIN NO-LOCK NO-ERROR.
            IF AVAILABLE BANKS THEN DO:
               FIND BANKBR WHERE BANKBR.BankNo   = BANKS.BankNo 
                             AND BANKBR.BranchNo = LI_AccSeq NO-LOCK NO-ERROR.
               IF AVAILABLE BANKBR THEN DO:
                  ASSIGN LC_AccountName = LC_AccountName + " (" +
                                          BANKBR.BranchName + ")".
               END.
               ELSE 
                  ASSIGN LC_AccountName = LC_AccountName + " *** Inv.Branch ***".
            END.
         END.
         ELSE DO:
            ASSIGN LI_AccPIN:LABEL = "Account".
            RUN lib\GetACNam.p (LI_AccPIN, LI_AccSeq, no, OUTPUT LC_AccountName).
         END.
         DISPLAY LI_AccPIN LI_AccSeq LC_AccountName
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LC_AccountName = ""
                LI_AccPIN      = 0.
         HIDE LI_AccPIN LI_AccSeq LC_AccountName
           IN FRAME MAIN-FRAME.
      END.
      IF SUBFYL.IntrodAgt <> "" THEN DO:
         ASSIGN LC_IntrodAgt     = SUBFYL.IntrodAgt
                LD_IntrodComRate = SUBFYL.IntrodComRate.
         DISPLAY LC_IntrodAgt LD_IntrodComRate
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LC_IntrodAgt LD_IntrodComRate
           IN FRAME MAIN-FRAME.
      END.
      IF LI_CCSeq > 0 THEN DO:
         FIND CRCARDS WHERE CRCARDS.PIN    = SUBFYL.ACC_PIN 
                        AND CRCARDS.CC_Seq = SUBFYL.CC_Seq NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CRCARDS THEN
            ASSIGN LC_CreditCardNo = "*** Error - C/Card Not Found! ***".
         ELSE DO:
            FIND CCARDSP WHERE CCARDSP.CC_ID = CRCARDS.CC_ID NO-LOCK NO-ERROR.
            IF NOT AVAILABLE CCARDSP THEN
               ASSIGN LC_CardName = "(Unknown)"
                      LC_Work     = "X(30)".
            ELSE
               ASSIGN LC_CardName = CCARDSP.CC_NAME
                      LC_Work     = CCARDSP.CC_Format.
            ASSIGN LC_CreditCardNo = LC_CardName + " " + 
                                     STRING(CRCARDS.CC_NO, LC_WORK).
         END.
         DISPLAY LI_Holder1 LI_CCSeq LC_CreditCardNo
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LI_Holder1 LI_CCSeq LC_CreditCardNo
           IN FRAME MAIN-FRAME.
      END.
       cComType = POLCOM.Com_Type.
       IF cComType = "9" THEN DO:
           cComBasis = "Flat Amount".
       END.
       ELSE DO:
           cComBasis = ENTRY(INTEGER(cComType) + 1, "Net Premium,Net+Charges,Net+Charges+Cost,Gross Premium").
       END.
       
       RUN ComputeComAmt.
      /* SUBFYL.Sub_Type is 0=New, 1=Endorsment, 3=Renewal, 
                            6=Pos. Born Dead,  7=Cancellation, 
                            8=Cancellation Bord Dead */
      ASSIGN LD_Net:FGCOLOR       = (IF LD_Net >= 0       THEN 1 ELSE 4)
             LD_Charges:FGCOLOR   = (IF LD_Charges >= 0   THEN 1 ELSE 4)
             LD_Cost:FGCOLOR      = (IF LD_Cost >= 0      THEN 1 ELSE 4)
             LD_Fixed:FGCOLOR     = (IF LD_Fixed >= 0     THEN 1 ELSE 4)
             LD_Stamps:FGCOLOR    = (IF LD_Stamps >= 0    THEN 1 ELSE 4)
             LD_Tax:FGCOLOR       = (IF LD_Tax >= 0       THEN 1 ELSE 4)
             LD_Total:FGCOLOR     = (IF LD_Total >= 0     THEN 1 ELSE 4)
             LD_ComAmt:FGCOLOR    = (IF LD_ComAmt >= 0    THEN 11 ELSE 15)
             LD_NetLC:FGCOLOR     = (IF LD_NetLC >= 0     THEN 1 ELSE 4)
             LD_ChargesLC:FGCOLOR = (IF LD_ChargesLC >= 0 THEN 1 ELSE 4)
             LD_CostLC:FGCOLOR    = (IF LD_CostLC >= 0    THEN 1 ELSE 4)
             LD_FixedLC:FGCOLOR   = (IF LD_FixedLC >= 0   THEN 1 ELSE 4)
             LD_StampsLC:FGCOLOR  = (IF LD_StampsLC >= 0  THEN 1 ELSE 4)
             LD_TaxLC:FGCOLOR     = (IF LD_TaxLC >= 0     THEN 1 ELSE 4)
             LD_TotalLC:FGCOLOR   = (IF LD_TotalLC >= 0   THEN 1 ELSE 4)
             LD_ComAmtLC:FGCOLOR  = (IF LD_ComAmtLC >= 0  THEN 11 ELSE 15).
                                                                       
      DISPLAY LD_Net         LD_Charges    LD_Cost        LD_Fixed    LI_Copies
              LD_Stamps      LD_Tax        LD_Total       LC_PolCur   LD_ComAmt
              LD_NetLC       LD_ChargesLC  LD_CostLC      LD_FixedLC  LC_LocalCY
              LD_StampsLC    LD_TaxLC      LD_TotalLC     LD_ComAmtLC
              LC_PolCur      LI_Holder     LI_InsPIN      LC_AgtCode
              LC_AgentName   LC_HolderName LC_InsuredName LD_PolCurRate
              LD_ComRate     LL_IsIssued   LC_Source      LC_PayMode
              LC_WhoPays     LD_ChgPct     LD_Inception   LD_Expiry   LC_Status
              LC_AccDest     LC_SubJournal LI_SubSerNo    LI_PolSerNo
               LD_Discount    LD_AddDiscount SUBFYL.AgencyNo cAgency cComBasis
         WITH FRAME MAIN-FRAME.
      IF LD_AddStamps <> 0 THEN DO:
         ASSIGN LD_AddStamps:FGCOLOR = (IF LD_AddStamps >= 0   THEN 1 ELSE 4)
                LD_AddStampsLC:FGCOLOR = (IF LD_AddStampsLC >= 0   THEN 1 ELSE 4).
         DISPLAY LD_AddStamps LD_AddStampsLC WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LD_AddStamps LD_AddStampsLC IN FRAME MAIN-FRAME.
      END.
      IF LD_CYRatDif > 1 
         THEN DISPLAY LD_PolRate WITH FRAME MAIN-FRAME.
         ELSE HIDE    LD_PolRate IN   FRAME MAIN-FRAME.
   END.
   ELSE DO:
      FIND POLCOM WHERE RECID(POLCOM) = POLICY-RECID NO-LOCK NO-ERROR.
      RUN Update_Buttons.
      HIDE LC_LocalCY     LC_PolCur     LI_Holder      LI_InsPIN     LC_AgtCode
           LC_AgentName   LC_HolderName LC_InsuredName LD_PolCurRate
           LD_Net         LD_Charges    LD_Cost        LD_Fixed      LI_Copies
           LD_Stamps      LD_Tax        LD_Total       LC_PolCur     LD_ComAmt
           LD_NetLC       LD_ChargesLC  LD_CostLC      LD_FixedLC    LC_LocalCY
           LD_StampsLC    LD_TaxLC      LD_TotalLC     LD_ComAmtLC
           LD_ComRate     LL_IsIssued   LC_Source      LC_PayMode    LC_Status
           LC_WhoPays     LI_AccPIN     LI_AccSeq      LI_Holder1    LI_CCSeq
           LC_AccountName LD_ChgPct     LD_Inception   LD_Expiry     LC_CreditCardNo
           LC_AccDest     LC_SubJournal LI_SubSerNo    LI_PolSerNo
           LC_IntrodAgt   LD_IntrodComRate LD_PolRate
            LD_Discount    LD_AddDiscount cComBasis
        IN FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReceipt MAIN-WIN 
PROCEDURE PrintReceipt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF SUBFYL.FC_Total = 0 THEN DO:
      MESSAGE "Total Premium is NIL - No Receipt is Required!" SKIP(1)
        VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   FOR EACH T-SUBFYL:
       DELETE T-SUBFYL.
   END.
   CREATE T-SUBFYL.
   BUFFER-COPY   SUBFYL
            TO T-SUBFYL.
   ASSIGN LR_RecID    = RECID(T-SUBFYL)
          LC_FileName = GC_Dir + "SubRecpt.prn".
          LC_Program = GetProgram("insur\reports\D-Rceipt.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_FileName, LR_RecID).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFile.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND POLCOM WHERE RECID(POLCOM) = POLICY-RECID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
      ASSIGN LI_PolicyNo  = 0
             LC_MName     = ""
             /* LL_WORK    = CB_Product:MOVE-AFTER(B_Done:Handle) */
             LL_WORK    = LI_PolicyNo:MOVE-AFTER(LC_Product:Handle)
             LL_WORK    = MAIN-BRW:MOVE-AFTER(LI_PolicyNo:Handle)
             LL_WORK    = LL_IsIssued:MOVE-AFTER(MAIN-BRW:Handle).
   END.
   ELSE DO:
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN DO:
         MESSAGE "Could Not Find Product:" POLCOM.Product SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      ASSIGN LI_PolicyFrom = POLCOM.Policy_No
             LI_PolicyTo   = POLCOM.Policy_No
             LI_PolicyNo   = POLCOM.Policy_No
             LC_Product    = TRIM(POLCOM.Product)
             LC_MName      = POLCOM.PolicyName
             LI_PolicyNo:SENSITIVE = no
             LC_Product:SENSITIVE  = no
             CB_Product:SENSITIVE  = no
             LI_PolicyNo:FGCOLOR   = 11
             LI_PolicyNo:BGCOLOR   = 7
             LC_Product:FGCOLOR    = 11
             LC_Product:BGCOLOR    = 7
             bn_Devbdead:HIDDEN    = NOT GL_Develop
             bn_Devbdead:SENSITIVE = GL_Develop.
      /* MESSAGE "Product:" LC_Product SKIP
              "Codes..:" LC_Prod_Codes SKIP 
              "Lookup:" LOOKUP(LC_Product, LC_PROD_CODES) SKIP(1)
              "Items..:" CB_Product:LIST-ITEMS. */
      ASSIGN LI_WORK    = LOOKUP(LC_Product, LC_PROD_CODES)
             CB_Product = ENTRY(LI_WORK, CB_Product:LIST-ITEMS)
             LL_ExternalPolicy = no
             LL_DeclPolicy = no
             LI_DeclPolicy = 0.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType = "Y"  /* Extra-Data */
                     AND POLSPCL.RecNo = 0 
                     AND POLSPCL.UserDefined = yes NO-LOCK NO-ERROR.
      IF AVAILABLE POLSPCL THEN DO:
         LL_ExternalPolicy = TRIM(ENTRY(1,POLSPCL.Details,chr(10))) = "EXTERNAL-POLICY".
      END.
      RUN CheckDeclaration.
      ASSIGN LI_DeclPolicy = (IF LL_DeclPolicy THEN POLCOM.Pol_SerNo ELSE 0)
             LL_AllowSinglePremium = no.
      IF AVAILABLE PRODUCT AND
         PRODUCT.Category = "L" THEN DO:
         FIND CODES WHERE CODES.Tbl_Name = "_LIFE-PRODUCTS"
                      AND CODES.Code = "ALLOW-SNGL-PRM-SUB" NO-LOCK NO-ERROR.
         IF AVAILABLE CODES AND
            LOOKUP(POLCOM.Product, CODES.Eng_Full) > 0 THEN 
            LL_AllowSinglePremium = yes.
      END.
      IF PRODUCT.TEMPLATECODE <> "AMI" OR POLCOM.EXPIRY < DATE(07,01,2003) 
       OR POLCOM.STATUS_CODE <> "I" THEN BTN_CERTIFICATES:SENSITIVE = FALSE.
   END.
   ASSIGN cNotes = "" +
                   (IF LL_DeclPolicy THEN "- Declaration Policy," ELSE "") +
                   (IF LL_ExternalPolicy THEN " - External Policy," ELSE "") +
                   (IF LL_AllowSinglePremium THEN " - Allow Single Premium," ELSE "").
   DISPLAY LC_Product LI_PolicyNo LC_MName CB_Product LL_ExternalPolicy 
           cNotes WHEN cNotes <> "".
   IF cNotes <> "" THEN
      ENABLE cNotes.
   IF LI_PolicyNo = 0 THEN DO:
      ASSIGN LI_PolicyNo:SENSITIVE = yes
             LI_PolicyNo:FGCOLOR   = 1
             LI_PolicyNo:BGCOLOR   = 15.
     APPLY "ENTRY" TO LC_Product.
     
   END.
   ELSE DO:
      RUN Open_Query.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
OLD Setting of:
            Bn_BornDead:SENSITIVE = (ENTRY(1,Bn_BornDead:PRIVATE-DATA) = "1") AND
                                    ((POLCOM.Inception < SUBFYL.Inception) OR
                                     (GC_CoDir = "SNA" AND
                                      POLCOM.Inception = SUBFYL.Inception AND
                                      POLCOM.OldSystem )
                                    ) AND 
                                 /* SUBFYL.FC_Net <> 0 AND
                                    SUBFYL.Sub_Type = "3" AND */
                                    (NOT LL_ExternalPolicy) AND
                                    (SUBFYL.Sub_Status = "U" OR
                                     (SUBFYL.Sub_Status = "P" AND
                                      SUBFYL.Pay_Mode = "A"))
-----------------------------------------------------------------*/

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN DO:

     RUN lib\SysParam.p ("_SYSTEM.INI", "TPA", OUTPUT LC_Work).
     
     FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
     ASSIGN B_OPEN:SENSITIVE    = no
            B_ADD:SENSITIVE     = no
            B_EDIT:SENSITIVE    = no
            B_DELETE:SENSITIVE  = no
            Bn_BornDead:SENSITIVE = no
            Bn_ChangeCom:SENSITIVE = (ENTRY(1,Bn_ChangeCom:PRIVATE-DATA) = "1") 
            Bn_Manual:SENSITIVE = (ENTRY(1,Bn_Manual:PRIVATE-DATA) = "1")
            Bn_Receipt:SENSITIVE = (ENTRY(1,Bn_Receipt:PRIVATE-DATA) = "1")
            B_REPORTS:SENSITIVE = (ENTRY(1,B_REPORTS:PRIVATE-DATA) = "1") AND
                                  (IF CAN-FIND(FIRST REPORTS WHERE REPORTS.Rep_Table = "POLPIN")
                                     THEN yes ELSE no)
           Btn_Comfile:VISIBLE = gl_develop.
     
     IF (GL_Develop OR
         ((ENTRY(1,Bn_BornDead:PRIVATE-DATA) = "1") AND 
          POLCOM.Status_Code = "I" AND 
          POLCOM.Rec_Type = "1" AND
          POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo) AND 
          AVAILABLE PRODUCT AND (PRODUCT.Group_Pol = no OR LL_ExternalPolicy)) AND
        (SUBFYL.Sub_Status = "U" OR (SUBFYL.Sub_Status = "P" AND SUBFYL.Pay_Mode = "A")) THEN DO:
  
        IF (SUBFYL.Sub_Type = "1" AND SUBFYL.FC_Net = 0) THEN DO:   /* NT Endorsement */
               Bn_BornDead:SENSITIVE = NOT PRODUCT.Group_Pol AND Subfyl.IS_Issued.
           IF NOT CAN-FIND (FIRST POLEND WHERE POLEND.Pol_SerNo = SUBFYL.Pol_Serno
                                       AND POLEND.Endors_No = SUBFYL.Endors_no NO-LOCK) THEN
              Bn_BornDead:SENSITIVE = no.
        END.
        ELSE DO:
    
           IF (SUBFYL.Sub_Type = "3" OR
               (LL_ExternalPolicy AND INDEX("68",SUBFYL.Sub_Type) = 0)) AND 
              (SUBFYL.FC_Net <> 0) THEN DO:    /* Renewal */
              IF (POLCOM.Inception < SUBFYL.Inception) OR                     /* Receipt */
                 (GC_CoDir = "SNA" AND 
                  ((POLCOM.Inception =  SUBFYL.Inception AND LL_ExternalPolicy) OR
                   (POLCOM.Inception <= SUBFYL.Inception AND POLCOM.OldSystem))) THEN DO:
                     ASSIGN Bn_BornDead:SENSITIVE = (Subfyl.Is_Issued) . /*YES */ 
              END.
           END.
        END.
     END.
      FIND UNPAID WHERE UNPAID.ReferCode = (IF SUBFYL.FC_Total > 0 THEN "POL#" ELSE "REF#")
                    AND UNPAID.SerialNo  = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE UNPAID OR product.alproduct THEN DO:
         Bn_ChangeCom:SENSITIVE = no.
      END.
      ELSE DO:
         IF INDEX("UW", Prm_Status) = 0 THEN
            Bn_ChangeCom:SENSITIVE = no.
      END.
       
      /* raffi jan 31 06 */
      IF PRODUCT.alproduct AND AVAILABLE UNPAID AND INDEX("UW", Prm_Status) <> 0 THEN DO:
             Bn_ChangeCom:SENSITIVE = YES.
      END.
   END.
   ELSE DO:

     ASSIGN B_OPEN:SENSITIVE          = no
            B_ADD:SENSITIVE           = no /* (ENTRY(1,B_ADD:PRIVATE-DATA)  = "1") */
            B_EDIT:SENSITIVE          = no
            B_DELETE:SENSITIVE        = no
            Bn_Receipt:SENSITIVE      = no
            Bn_ChangeCom:SENSITIVE    = no
            Bn_BornDead:SENSITIVE     = no
            B_REPORTS:SENSITIVE       = no
            Btn_Comfile:VISIBLE       = NO.
   END.

   IF PRODUCT.Category = "H" AND LC_Work = "Yes" THEN DO: /* Added By Toufic Jabbour Since SNA Will lNot handle anymore Medical Policies */ 
       DISABLE Bn_ChangeCom.
   END.

/*MESSAGE "PRODUCT.TEMPLATECODE " PRODUCT.TEMPLATECODE  SKIP
"POLCOM.EXPIRY"  POLCOM.EXPIRY SKIP
"POLCOM.STATUS_CODE" POLCOM.STATUS_CODE.
*/
    IF PRODUCT.TEMPLATECODE <> "AMI" OR POLCOM.EXPIRY < DATE(07,01,2003) 
           OR POLCOM.STATUS_CODE <> "I" THEN 
           BTN_CERTIFICATES:SENSITIVE = FALSE.
    ELSE DO:         
           BTN_CERTIFICATES:SENSITIVE = TRUE.

/*       IF SUBFYL.SUB_TYPE = "6" THEN BTN_CERTIFICATES:SENSITIVE = FALSE.
       IF SUBFYL.SUB_TYPE = "1" THEN DO:
           FIND B-SUBFYL WHERE B-SUBFYL.PRODUCT   = SUBFYL.PRODUCT 
                            AND B-SUBFYL.POLICY_NO = SUBFYL.POLICY_NO
                            AND B-SUBFYL.POL_SERNO = SUBFYL.POL_sERNO
                            AND B-SUBFYL.SUB_TYPE = "6" NO-ERROR.
            IF AVAILABLE B-SUBFYL THEN DO:
              BTN_CERTIFICATES:SENSITIVE = FALSE.
              RETURN "".
            END.  
       END.                
       BTN_CERTIFICATES:SENSITIVE = TRUE.*/
       
    
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetSubType MAIN-WIN 
FUNCTION GetSubType RETURNS CHARACTER
  ( INPUT cSubType  AS CHAR) :
/*------------------------------------------------------------------------------
  Purpose:  GetSubType(SUBFYL.Sub_Type)
------------------------------------------------------------------------------*/
DEF VAR i       AS INT  NO-UNDO.
DEF VAR iEnd    AS INT  NO-UNDO.
DEF VAR cTExt   AS CHAR NO-UNDO.
  
  ASSIGN i = Integer(cSubType) + 1
         iEnd = (POLCOM.Policy_Seq MODULO 100)
         cText = Entry(i, "New,Endorsement,,Receipt,,,-New,Cancellation,-Cancellation").
  CASE i:
       WHEN 2 THEN DO:
            IF iEnd = 0 THEN 
               cText = (IF SUBFYL.FC_Net >= 0 THEN "Endorsement" ELSE "Refund").
        END. 
       WHEN 7 THEN DO:
            IF SUBFYL.Endors_No > 0 THEN 
               cText = "Born Dead".
        END. 
  END CASE.
  RETURN cText.

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

