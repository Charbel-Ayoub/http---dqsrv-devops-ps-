&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\ClmHelp.w
  Description:  Help on Claims
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/
/*
CREATE WIDGET-POOL. */

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    CLAIMS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\claims\claims.w
&SCOPED-DEFINE MAIN-TABLE       CLAIMS
&SCOPED-DEFINE MAIN-KEY         TRIM(string(CLAIMS.ClaimSerNo,">>>>>>>>9"))
&SCOPED-DEFINE MAIN-DESC        ""
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE CLAIMS.WordIdx CONTAINS lc_LookFor NO-LOCK, ~
 EACH POLCOM OF CLAIMS NO-LOCK, EACH CURRENCY OF CLAIMS
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

&SCOPED-DEFINE BEFORE-WAIT      SetFrame

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT yes   NO-UNDO.           /* DNC */
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.           /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_LookFor  AS CHAR INIT "" NO-UNDO.
DEF VAR LC_String   AS CHAR no-undo.
DEF VAR LC_Criteria AS CHAR no-undo.

DEF STREAM R-STREAM.
DEF VAR LD_CYOSClaim AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" 
                     COLUMN-LABEL "Total Outstanding" EXTENT 99 NO-UNDO.
DEF BUFFER B-CURRENCY FOR CURRENCY.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CLAIMS POLCOM CURRENCY

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
CLAIMS.Sub_Journal +  "/"  + String(CLAIMS.ClaimYear,"9999") + "/" + Trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) ~
CLAIMS.DateOccured CLAIMS.DateDeclared ~
CLAIMS.Product +  "/" + Trim(String(CLAIMS.Policy_No,">>>>>>>9")) ~
POLCOM.PolicyName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH CLAIMS ~
      WHERE CLAIMS.WordIdx CONTAINS lc_LookFor NO-LOCK, ~
      EACH POLCOM OF CLAIMS NO-LOCK, ~
      EACH CURRENCY OF CLAIMS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW CLAIMS POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW CLAIMS


/* Definitions for FRAME HELP-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CLAIMS.ClaimDesc CLAIMS.Claimants ~
CLAIMS.DeclSigned CLAIMS.ExpertReport CLAIMS.LegalAction 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES CLAIMS
&Scoped-define FIRST-ENABLED-TABLE CLAIMS
&Scoped-Define ENABLED-OBJECTS LC_Claimants B_NEW B_OK B_Cancel B_Help ~
LL_Authority LC_ClmDesc LL_ClaimReport LC_Products LL_Legal LC_SrcOfBus ~
BN-Finish LC_Status LL_XGracia LI_PIN LL_ClaimReview LL_MissDocuments ~
LL_Declaration HELP-BRW lc_Editor_String 
&Scoped-Define DISPLAYED-FIELDS CLAIMS.ClaimDesc CLAIMS.Claimants ~
CLAIMS.DeclSigned CLAIMS.ExpertReport CLAIMS.LegalAction 
&Scoped-Define DISPLAYED-OBJECTS LC_Claimants LL_Authority LC_ClmDesc ~
LL_ClaimReport LC_Products LL_Legal LC_SrcOfBus LC_Status LL_XGracia LI_PIN ~
LC_PIName LL_ClaimReview LL_MissDocuments LL_Declaration LC_Expert LC_User ~
lc_Editor_String 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 BN-Finish 
&Scoped-define List-4 CLAIMS.ClaimStatus CLAIMS.Src_of_Bus ~
CLAIMS.DeclSigned CLAIMS.ExpertReport CLAIMS.XGracia LL_OSClaim LL_OSFees ~
CLAIMS.LegalAction LL_OSRecovery 
&Scoped-define List-5 RECT-80 CLAIMS.ClaimDesc CLAIMS.ClaimStatus ~
CLAIMS.Src_of_Bus CLAIMS.Claimants CLAIMS.DeclSigned CLAIMS.ExpertReport ~
LC_Expert LC_User CLAIMS.ExpertPIN CLAIMS.XGracia CURRENCY.Cur_Short ~
LC_Label-2 LC_Label CLAIMS.ClaimEval[1] LD_OSClaims LL_OSClaim ~
CLAIMS.FeesEval[1] LD_OSFees LL_OSFees CLAIMS.LegalFileRef ~
CLAIMS.LegalAction CLAIMS.RecoveryEval[1] LD_OSRecovery LL_OSRecovery ~
CLAIMS.ReviewDate 
&Scoped-define List-6 LC_Claimants LL_Authority LC_ClmDesc LL_ClaimReport ~
LC_Products LL_Legal LC_SrcOfBus LC_Status LL_XGracia LI_PIN LL_ClaimReview ~
LL_MissDocuments LL_Declaration 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-Claimants 
       MENU-ITEM m_ClaimantsCopy LABEL "Copy"          
       MENU-ITEM m_ClaimantsAnd LABEL "And"           
       MENU-ITEM m_ClaimantsOr  LABEL "Or"            
       MENU-ITEM m_ClaimantsSearch LABEL "Search"        .

DEFINE MENU POPUP-MENU-ClaimDesc 
       MENU-ITEM m_DescCopy     LABEL "Copy"          
       MENU-ITEM m_DescAnd      LABEL "And"           
       MENU-ITEM m_DescOr       LABEL "Or"            
       MENU-ITEM m_DescSearch   LABEL "Search"        .


/* Definitions of the field level widgets                               */
DEFINE BUTTON BN-Finish 
     LABEL "&Search for":L 
     SIZE 15.8 BY 1.14 TOOLTIP "Display Query"
     FONT 23.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Cancel Search and Return"
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Get Help on Searching for Claims"
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Entity"
     BGCOLOR 8 .

DEFINE BUTTON B_Print DEFAULT 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "&Print":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Print Listed Claims"
     BGCOLOR 8 .

DEFINE VARIABLE lc_Editor_String AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 50 BY 2.52 TOOLTIP "Your Query"
     BGCOLOR 15 FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Claimants AS CHARACTER FORMAT "X(256)":U 
     LABEL "&Claimant(s)" 
     VIEW-AS FILL-IN 
     SIZE 68 BY 1.05 TOOLTIP "Find in Claimants"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ClmDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "&Description" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68 BY 1.05 TOOLTIP "Find in Claim Description"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Expert AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 50.2 BY 1.1 TOOLTIP "Expert Name"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Label AS CHARACTER FORMAT "X(256)":U INITIAL " O/S Amount" 
     VIEW-AS FILL-IN 
     SIZE 19.6 BY 1.1
     FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Label-2 AS CHARACTER FORMAT "X(256)":U INITIAL " Evaluation" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1.1
     FONT 23 NO-UNDO.

DEFINE VARIABLE LC_PIName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 39.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Products AS CHARACTER FORMAT "X(256)":U 
     LABEL "&Products" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54 BY 1.05 TOOLTIP "List of Products"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Review AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 22 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 45.4 BY 1.1
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_OSClaims AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 30.2 BY 1.1
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_OSFees AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 30.2 BY 1.1
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_OSRecovery AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 30.2 BY 1.1
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_EventNo AS INTEGER FORMAT ">>>,>>>,>>>":U INITIAL 0 
     LABEL "Event no" 
     VIEW-AS FILL-IN 
     SIZE 14.4 BY 1.05 TOOLTIP "Claims part of Catastrophy #"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>":U INITIAL 0 
     LABEL "PI&N" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.4 BY 1.05 TOOLTIP "Claimant as PIN"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_SrcOfBus AS CHARACTER INITIAL "2" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Any", "2",
"Direct", "0",
"Accepted", "1"
     SIZE 13.4 BY 2.24 TOOLTIP "Source of Business"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Any", "0",
"Pending", "1",
"Settled", "2",
"Closed", "3"
     SIZE 12.2 BY 3.67 TOOLTIP "Claim Status"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-80
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.4 BY 4.05.

DEFINE RECTANGLE RECT-87
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.6 BY 6.1.

DEFINE RECTANGLE RECT-88
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32.2 BY 2.19.

DEFINE RECTANGLE RECT-89
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.6 BY 4.33.

DEFINE VARIABLE LL_Authority AS LOGICAL INITIAL no 
     LABEL "&w/Authority":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .62 TOOLTIP "Claims Pending Authority"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ClaimReport AS LOGICAL INITIAL no 
     LABEL "w/o Claim &Report":L 
     VIEW-AS TOGGLE-BOX
     SIZE 20.8 BY .62 TOOLTIP "Missing Claim Report"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ClaimReview AS LOGICAL INITIAL no 
     LABEL "Re&view Claim":L 
     VIEW-AS TOGGLE-BOX
     SIZE 17 BY .62 TOOLTIP "Claims to Review"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Declaration AS LOGICAL INITIAL no 
     LABEL "&Missing Declaration":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .62 TOOLTIP "without a Signed Declaration"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Legal AS LOGICAL INITIAL no 
     LABEL "w/&Legal Action":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.8 BY .62 TOOLTIP "with Legal Action"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_MissDocuments AS LOGICAL INITIAL no 
     LABEL "Missing R&equirements":L 
     VIEW-AS TOGGLE-BOX
     SIZE 24.6 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_OSClaim AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.4 BY .81 NO-UNDO.

DEFINE VARIABLE LL_OSFees AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.4 BY .81 NO-UNDO.

DEFINE VARIABLE LL_OSRecovery AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.4 BY .81 NO-UNDO.

DEFINE VARIABLE LL_XGracia AS LOGICAL INITIAL no 
     LABEL "&X/Gracia":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.2 BY .62 TOOLTIP "Get X/Gracia Claims?"
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      CLAIMS, 
      POLCOM, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      CLAIMS.Sub_Journal +  "/"  + String(CLAIMS.ClaimYear,"9999") + "/" + Trim(String(CLAIMS.ClaimNo,">>>>>>>>9")) COLUMN-LABEL " Claim   Official   No." FORMAT "X(16)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CLAIMS.DateOccured COLUMN-LABEL "Occured on" COLUMN-FONT 4
      CLAIMS.DateDeclared COLUMN-FONT 4
      CLAIMS.Product +  "/" + Trim(String(CLAIMS.Policy_No,">>>>>>>9")) COLUMN-LABEL "   P o l i c y     N o." FORMAT "X(12)"
            COLUMN-FONT 4
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(67)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 140.8 BY 8.76
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Claim and Press [ Enter ]".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     LC_Claimants AT ROW 1.14 COL 13.4 COLON-ALIGNED HELP
          "Enter Claimant token(s) to search for" DEBLANK  AUTO-RETURN 
     B_NEW AT ROW 1.24 COL 110.8 HELP
          "Add a New User"
     B_OK AT ROW 1.24 COL 116.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.24 COL 122
     B_Print AT ROW 1.24 COL 129.4 HELP
          "Print Listed Claims"
     B_Help AT ROW 1.24 COL 136.2 HELP
          "Help"
     LL_Authority AT ROW 1.86 COL 85.4 HELP
          "Check to get Claims with Authority"
     LC_ClmDesc AT ROW 2.24 COL 13.4 COLON-ALIGNED HELP
          "Enter Claim Description token(s) to search for" DEBLANK  AUTO-RETURN 
     LL_ClaimReport AT ROW 2.57 COL 85.4 HELP
          "Check to get Claims waiting for Expert Report"
     LC_Products AT ROW 3.33 COL 13.4 COLON-ALIGNED HELP
          "Enter Products List" DEBLANK  AUTO-RETURN 
     LL_Legal AT ROW 3.33 COL 85.4 HELP
          "Check to get Claims with Legal Action"
     LC_SrcOfBus AT ROW 3.43 COL 70 HELP
          "Select Source of Business" NO-LABEL
     BN-Finish AT ROW 3.48 COL 126.4 HELP
          "Display Claims List"
     LC_Status AT ROW 3.62 COL 111.8 HELP
          "Select Claim Status" NO-LABEL
     LL_XGracia AT ROW 4.1 COL 85.4 HELP
          "Check to get Claims with X/Gracia Status"
     LI_PIN AT ROW 4.52 COL 13.4 COLON-ALIGNED HELP
          "Get Claims with Entered PIN as Claimant" DEBLANK  AUTO-RETURN 
     LC_PIName AT ROW 4.52 COL 28.2 COLON-ALIGNED NO-LABEL
     LL_ClaimReview AT ROW 4.86 COL 85.4 HELP
          "Check to get Claims with Review date"
     LL_MissDocuments AT ROW 5.62 COL 85.4 HELP
          "Check to get Missing or Unsigned Declaration"
     LI_EventNo AT ROW 5.71 COL 13.4 COLON-ALIGNED HELP
          "Get Claims part of Entered Catastrophy no."
     LL_Declaration AT ROW 6.38 COL 85.4 HELP
          "Check to get Missing or Unsigned Declaration"
     HELP-BRW AT ROW 7.62 COL 1.6 HELP
          "Select Claim and press [ Enter ]"
     CLAIMS.ClaimDesc AT ROW 16.52 COL 1.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 50 BY 4 TOOLTIP "Claim Description"
          FGCOLOR 1 FONT 4
     CLAIMS.ClaimStatus AT ROW 16.52 COL 52 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Pending", "1":U,
"Settled", "2":U,
"Closed", "3":U
          SIZE 15 BY 4 TOOLTIP "Claim Status"
          FGCOLOR 4 FONT 23
     CLAIMS.Src_of_Bus AT ROW 16.52 COL 75.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 16.6 BY 1.81 TOOLTIP "Source of Business"
          FGCOLOR 1 FONT 23
     CLAIMS.Claimants AT ROW 16.52 COL 92.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 50 BY 4 TOOLTIP "Claimamt(s)"
          FGCOLOR 1 FONT 4
     CLAIMS.DeclSigned AT ROW 18.52 COL 69.6
          LABEL "Decl. Signed"
          VIEW-AS TOGGLE-BOX
          SIZE 21.2 BY .86 TOOLTIP "Signed Declaration?"
          FGCOLOR 1 FONT 23
     CLAIMS.ExpertReport AT ROW 19.57 COL 69.6
          LABEL "Claim Report"
          VIEW-AS TOGGLE-BOX
          SIZE 22 BY .86
          FGCOLOR 1 FONT 23
     LC_Expert AT ROW 20.57 COL 90.2 COLON-ALIGNED NO-LABEL
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME HELP-FRAME
     LC_User AT ROW 20.62 COL 21.6 COLON-ALIGNED NO-LABEL
     CLAIMS.ExpertPIN AT ROW 20.62 COL 75.8 COLON-ALIGNED FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CLAIMS.XGracia AT ROW 20.76 COL 1.8
          LABEL "X/Gracia by"
          VIEW-AS TOGGLE-BOX
          SIZE 19.8 BY .86
          FGCOLOR 4 FONT 23
     lc_Editor_String AT ROW 21.71 COL 92.4 HELP
          "This is what was searched for..." NO-LABEL
     CURRENCY.Cur_Short AT ROW 21.76 COL 3 NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 14.8 BY 1.1 TOOLTIP "Claim Currency"
          FGCOLOR 9 FONT 23
     LC_Label-2 AT ROW 21.76 COL 21.8 NO-LABEL
     LC_Label AT ROW 21.76 COL 55.2 NO-LABEL
     CLAIMS.ClaimEval[1] AT ROW 22.91 COL 21.6 COLON-ALIGNED
          LABEL "Claim"
          VIEW-AS FILL-IN 
          SIZE 30.2 BY 1.05
          FGCOLOR 12 FONT 23
     LD_OSClaims AT ROW 22.91 COL 58.6 COLON-ALIGNED NO-LABEL
     LL_OSClaim AT ROW 23.1 COL 56.6
     CLAIMS.FeesEval[1] AT ROW 23.95 COL 21.6 COLON-ALIGNED
          LABEL "Fees"
          VIEW-AS FILL-IN 
          SIZE 30.2 BY 1.05
          FGCOLOR 1 FONT 23
     LD_OSFees AT ROW 23.95 COL 58.6 COLON-ALIGNED NO-LABEL
     LL_OSFees AT ROW 24.14 COL 56.6
     CLAIMS.LegalFileRef AT ROW 24.33 COL 118.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 22 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CLAIMS.LegalAction AT ROW 24.43 COL 92.6
          LABEL "Legal Action Ref:"
          VIEW-AS TOGGLE-BOX
          SIZE 27.6 BY .86
          FONT 23
     CLAIMS.RecoveryEval[1] AT ROW 25.05 COL 21.6 COLON-ALIGNED
          LABEL "Recovery"
          VIEW-AS FILL-IN 
          SIZE 30.2 BY 1.05
          FGCOLOR 1 FONT 23
     LD_OSRecovery AT ROW 25.05 COL 58.6 COLON-ALIGNED NO-LABEL
     LL_OSRecovery AT ROW 25.19 COL 56.6
     CLAIMS.ReviewDate AT ROW 25.43 COL 103.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     LC_Review AT ROW 25.43 COL 118.4 COLON-ALIGNED NO-LABEL
     RECT-80 AT ROW 22.33 COL 2.2
     RECT-89 AT ROW 3.19 COL 110.2
     " Status" VIEW-AS TEXT
          SIZE 7.4 BY .62 AT ROW 2.86 COL 111.4
          FONT 4
     RECT-87 AT ROW 1.43 COL 84
     RECT-88 AT ROW 1.1 COL 110.2
     " Include Claims with" VIEW-AS TEXT
          SIZE 19.8 BY .67 AT ROW 1.1 COL 85
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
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
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on Claims"
         HEIGHT             = 25.86
         WIDTH              = 142.6
         MAX-HEIGHT         = 25.86
         MAX-WIDTH          = 142.8
         VIRTUAL-HEIGHT     = 25.86
         VIRTUAL-WIDTH      = 142.8
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = no.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW LL_Declaration HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE
       FRAME HELP-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON BN-Finish IN FRAME HELP-FRAME
   2                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-CLAIMS".

/* SETTINGS FOR BUTTON B_Print IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR CLAIMS.Claimants IN FRAME HELP-FRAME
   5                                                                    */
ASSIGN 
       CLAIMS.Claimants:POPUP-MENU IN FRAME HELP-FRAME       = MENU POPUP-MENU-Claimants:HANDLE
       CLAIMS.Claimants:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR EDITOR CLAIMS.ClaimDesc IN FRAME HELP-FRAME
   5                                                                    */
ASSIGN 
       CLAIMS.ClaimDesc:POPUP-MENU IN FRAME HELP-FRAME       = MENU POPUP-MENU-ClaimDesc:HANDLE
       CLAIMS.ClaimDesc:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.ClaimEval[1] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       CLAIMS.ClaimEval[1]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET CLAIMS.ClaimStatus IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 5                                       */
ASSIGN 
       CURRENCY.Cur_Short:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX CLAIMS.DeclSigned IN FRAME HELP-FRAME
   4 5 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN CLAIMS.ExpertPIN IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-FORMAT                                    */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.ExpertReport IN FRAME HELP-FRAME
   4 5 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN CLAIMS.FeesEval[1] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       CLAIMS.FeesEval[1]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Claimants IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_ClmDesc IN FRAME HELP-FRAME
   6                                                                    */
ASSIGN 
       lc_Editor_String:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Expert IN FRAME HELP-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_Label IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 5                                       */
ASSIGN 
       LC_Label:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Label-2 IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 5                                       */
ASSIGN 
       LC_Label-2:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PIName IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Products IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_Review IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Review:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LC_SrcOfBus IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR RADIO-SET LC_Status IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_User IN FRAME HELP-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_OSClaims IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LD_OSClaims:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_OSFees IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LD_OSFees:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_OSRecovery IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LD_OSRecovery:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX CLAIMS.LegalAction IN FRAME HELP-FRAME
   4 5 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN CLAIMS.LegalFileRef IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN LI_EventNo IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_EventNo:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Authority IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_ClaimReport IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_ClaimReview IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Declaration IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Legal IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_MissDocuments IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_OSClaim IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       LL_OSClaim:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_OSFees IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       LL_OSFees:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_OSRecovery IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       LL_OSRecovery:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_XGracia IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN CLAIMS.RecoveryEval[1] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       CLAIMS.RecoveryEval[1]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-80 IN FRAME HELP-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       RECT-80:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-87 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-88 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-89 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CLAIMS.ReviewDate IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
/* SETTINGS FOR RADIO-SET CLAIMS.Src_of_Bus IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
/* SETTINGS FOR TOGGLE-BOX CLAIMS.XGracia IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5 EXP-LABEL                                   */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.CLAIMS,ims.POLCOM OF ims.CLAIMS,ims.CURRENCY OF ims.CLAIMS"
     _Options          = "NO-LOCK"
     _Where[1]         = "CLAIMS.WordIdx CONTAINS lc_LookFor"
     _FldNameList[1]   > "_<CALC>"
"CLAIMS.Sub_Journal +  ""/""  + String(CLAIMS.ClaimYear,""9999"") + ""/"" + Trim(String(CLAIMS.ClaimNo,"">>>>>>>>9""))" " Claim   Official   No." "X(16)" ? ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.CLAIMS.DateOccured
"CLAIMS.DateOccured" "Occured on" ? "date" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.CLAIMS.DateDeclared
"CLAIMS.DateDeclared" ? ? "date" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"CLAIMS.Product +  ""/"" + Trim(String(CLAIMS.Policy_No,"">>>>>>>9""))" "   P o l i c y     N o." "X(12)" ? ? ? 4 ? ? ? no ?
     _FldNameList[5]   > ims.POLCOM.PolicyName
"POLCOM.PolicyName" "Policy Holder" "X(67)" "character" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN-Finish
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-Finish HELP-WIN
ON CHOOSE OF BN-Finish IN FRAME HELP-FRAME /* Search for */
DO:
   DEF VAR LC_Descr   AS CHAR NO-UNDO.
   RUN Set_Tokens.
   Assign LC_LookFor = LC_String.
   Assign LC_Descr  = REPLACE(LC_LookFor, "&", " and ")
          LC_Descr  = REPLACE(LC_Descr , "^", " or ")
          LC_Descr  = REPLACE(LC_Descr , "$", "")
          LC_Descr  = REPLACE(LC_Descr , "P#", " PIN: ")
          LC_Descr  = REPLACE(LC_Descr , "KT#", " Catastrophy# ")
          LC_Descr  = REPLACE(LC_Descr , "%B0", " Direct Bus.")
          LC_Descr  = REPLACE(LC_Descr , "%B1", " Accepted Bus.")
          LC_Descr  = REPLACE(LC_Descr , "%B*", " All Bus.")
          LC_Descr  = REPLACE(LC_Descr , "%S1", " Pending Claims")
          LC_Descr  = REPLACE(LC_Descr , "%S2", " Settled Claims")
          LC_Descr  = REPLACE(LC_Descr , "%S3", " Closed Claims")
          LC_Descr  = REPLACE(LC_Descr , "MD#", " Missing Decl.")
          LC_Descr  = REPLACE(LC_Descr , "AR#", " w/Authority")
          LC_Descr  = REPLACE(LC_Descr , "XG#", " X/Gracia")
          LC_Descr  = REPLACE(LC_Descr , "RC#", " Claims to Review")
          LC_Descr  = REPLACE(LC_Descr , "XR#", " Missing Claim Report")
          LC_Editor_String:SCREEN-VALUE = "Searching for: " + TRIM(LC_Descr) +
             (IF GL_DEVELOP THEN (" DVD: " + TRIM(lc_LookFor)) ELSE "")
          LC_EDITOR_String.

   CLOSE QUERY HELP-BRW.
   /* MESSAGE "Waiting...".  */
   OPEN QUERY HELP-BRW 
        FOR EACH CLAIMS WHERE CLAIMS.WordIdx CONTAINS lc_LookFor NO-LOCK,
            EACH POLCOM OF CLAIMS NO-LOCK,
            EACH CURRENCY OF CLAIMS NO-LOCK.

   IF AVAILABLE CLAIMS THEN DO:
      ASSIGN B_OK:SENSITIVE = yes.
      GET FIRST HELP-BRW.
      REPOSITION HELP-BRW TO RECID RECID(CLAIMS).
      APPLY "VALUE-CHANGED" TO HELP-BRW.
      APPLY "ENTRY" TO HELP-BRW.
   END.
   ELSE DO:
      ASSIGN B_OK:SENSITIVE = no.
      APPLY "VALUE-CHANGED" TO HELP-BRW.
      APPLY "ENTRY" TO LC_Claimants.
   END.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  /* help\FH-Cancl.i */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
  APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print HELP-WIN
ON CHOOSE OF B_Print IN FRAME HELP-FRAME /* Print */
DO:
  RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ClaimStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ClaimStatus HELP-WIN
ON VALUE-CHANGED OF CLAIMS.ClaimStatus IN FRAME HELP-FRAME /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.DeclSigned
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.DeclSigned HELP-WIN
ON VALUE-CHANGED OF CLAIMS.DeclSigned IN FRAME HELP-FRAME /* Decl. Signed */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.ExpertReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.ExpertReport HELP-WIN
ON VALUE-CHANGED OF CLAIMS.ExpertReport IN FRAME HELP-FRAME /* Claim Report */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Deflt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE CLAIMS THEN DO:
      ASSIGN LD_OSClaims   = CLAIMS.ClaimEval[1] - CLAIMS.ClaimPaid[1]
             LL_OSClaim    = (LD_OSClaims <> 0)
             LD_OSFees     = CLAIMS.FeesEval [1] - (CLAIMS.LFeesPaid[1] + CLAIMS.XFeesPaid[1])
             LL_OSFees     = (LD_OSFees <> 0)
             LD_OSRecovery = CLAIMS.RecoveryEval[1] - CLAIMS.RecoveryAmt[1]
             LL_OSRecovery = (LD_OSRecovery <> 0)
             LC_Expert     = ""
             LC_User       = ""
             LC_Review     = ""
             B_Print:VISIBLE = yes
             B_Print:SENSITIVE = yes.
      IF CLAIMS.ToReview THEN DO:
         IF CLAIMS.ReviewDate < TODAY THEN LC_Review = " Passed date".
         ELSE IF CLAIMS.ReviewDate = TODAY THEN LC_Review = " Today".
         ELSE                                   LC_Review = " To Come".
         DISPLAY LC_Review WITH FRAME HELP-FRAME.
      END.
      ELSE HIDE LC_Review IN FRAME HELP-FRAME.
      IF CLAIMS.ExpertPIN > 0 THEN DO:
         RUN lib\GetPName.p (CLAIMS.ExpertPIN, no, OUTPUT LC_Expert).
      END.
      IF CLAIMS.XGracia THEN
         RUN lib\GetUser.p (CLAIMS.XGUser, no, OUTPUT LC_User).

      DISPLAY CLAIMS.ClaimDesc CLAIMS.Claimants {&LIST-5}
         WITH FRAME HELP-FRAME.
      ENABLE {&LIST-4} WITH FRAME HELP-FRAME.
   END.
   ELSE DO:
      HIDE B_Print CLAIMS.ClaimDesc CLAIMS.Claimants {&LIST-5}
        IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Claimants
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Claimants HELP-WIN
ON END-ERROR OF LC_Claimants IN FRAME HELP-FRAME /* Claimant(s) */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Claimants HELP-WIN
ON LEAVE OF LC_Claimants IN FRAME HELP-FRAME /* Claimant(s) */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ClmDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ClmDesc HELP-WIN
ON END-ERROR OF LC_ClmDesc IN FRAME HELP-FRAME /* Description */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ClmDesc HELP-WIN
ON LEAVE OF LC_ClmDesc IN FRAME HELP-FRAME /* Description */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Products
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Products HELP-WIN
ON END-ERROR OF LC_Products IN FRAME HELP-FRAME /* Products */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Products HELP-WIN
ON LEAVE OF LC_Products IN FRAME HELP-FRAME /* Products */
DO:
   ASSIGN {&SELF-NAME}
          {&SELF-NAME} = CAPS(LC_Products)
          {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.LegalAction
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.LegalAction HELP-WIN
ON VALUE-CHANGED OF CLAIMS.LegalAction IN FRAME HELP-FRAME /* Legal Action Ref: */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_EventNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_EventNo HELP-WIN
ON LEAVE OF LI_EventNo IN FRAME HELP-FRAME /* Event no */
DO:
   ASSIGN LI_EventNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN HELP-WIN
ON LEAVE OF LI_PIN IN FRAME HELP-FRAME /* PIN */
DO:
   ASSIGN LI_PIN
          LC_PIName = "".
   IF LI_PIN > 0 THEN DO:
      RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_PIName).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "Claimant PIN Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LI_PIN = 0
                LC_PIName = "PIN will be ignored".
      END.
   END.
   DISPLAY LI_PIN LC_PIName WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Authority
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Authority HELP-WIN
ON VALUE-CHANGED OF LL_Authority IN FRAME HELP-FRAME /* w/Authority */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ClaimReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ClaimReport HELP-WIN
ON VALUE-CHANGED OF LL_ClaimReport IN FRAME HELP-FRAME /* w/o Claim Report */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Declaration
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Declaration HELP-WIN
ON VALUE-CHANGED OF LL_Declaration IN FRAME HELP-FRAME /* Missing Declaration */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Legal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Legal HELP-WIN
ON VALUE-CHANGED OF LL_Legal IN FRAME HELP-FRAME /* w/Legal Action */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_MissDocuments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_MissDocuments HELP-WIN
ON VALUE-CHANGED OF LL_MissDocuments IN FRAME HELP-FRAME /* Missing Requirements */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_OSClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_OSClaim HELP-WIN
ON VALUE-CHANGED OF LL_OSClaim IN FRAME HELP-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_OSFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_OSFees HELP-WIN
ON VALUE-CHANGED OF LL_OSFees IN FRAME HELP-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_OSRecovery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_OSRecovery HELP-WIN
ON VALUE-CHANGED OF LL_OSRecovery IN FRAME HELP-FRAME
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_XGracia
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_XGracia HELP-WIN
ON VALUE-CHANGED OF LL_XGracia IN FRAME HELP-FRAME /* X/Gracia */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ClaimantsAnd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ClaimantsAnd HELP-WIN
ON CHOOSE OF MENU-ITEM m_ClaimantsAnd /* And */
DO:
   DO WITH FRAME HELP-FRAME:
      ASSIGN LC_Claimants = LC_Claimants + " and " + CLAIMS.Claimants:SELECTION-TEXT
             LC_Claimants:SCREEN-VALUE = LC_Claimants.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ClaimantsCopy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ClaimantsCopy HELP-WIN
ON CHOOSE OF MENU-ITEM m_ClaimantsCopy /* Copy */
DO:
   DO WITH FRAME HELP-FRAME:
      ASSIGN LC_Claimants = CLAIMS.Claimants:SELECTION-TEXT
             LC_Claimants:SCREEN-VALUE = LC_Claimants.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ClaimantsOr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ClaimantsOr HELP-WIN
ON CHOOSE OF MENU-ITEM m_ClaimantsOr /* Or */
DO:
   DO WITH FRAME HELP-FRAME:
      ASSIGN LC_Claimants = LC_Claimants + " or " + CLAIMS.Claimants:SELECTION-TEXT
             LC_Claimants:SCREEN-VALUE = LC_Claimants.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ClaimantsSearch
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ClaimantsSearch HELP-WIN
ON CHOOSE OF MENU-ITEM m_ClaimantsSearch /* Search */
DO:
   APPLY "CHOOSE" TO Bn-Finish IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DescAnd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DescAnd HELP-WIN
ON CHOOSE OF MENU-ITEM m_DescAnd /* And */
DO:
   DO WITH FRAME HELP-FRAME:
      ASSIGN LC_ClmDesc = LC_ClmDesc + " and " + CLAIMS.ClaimDesc:SELECTION-TEXT
             LC_ClmDesc:SCREEN-VALUE = LC_ClmDesc.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DescCopy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DescCopy HELP-WIN
ON CHOOSE OF MENU-ITEM m_DescCopy /* Copy */
DO:
   DO WITH FRAME HELP-FRAME:
      ASSIGN LC_ClmDesc = CLAIMS.ClaimDesc:SELECTION-TEXT
             LC_ClmDesc:SCREEN-VALUE = LC_ClmDesc.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DescOr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DescOr HELP-WIN
ON CHOOSE OF MENU-ITEM m_DescOr /* Or */
DO:
   DO WITH FRAME HELP-FRAME:
      ASSIGN LC_ClmDesc = LC_ClmDesc + " or " + CLAIMS.ClaimDesc:SELECTION-TEXT
             LC_ClmDesc:SCREEN-VALUE = LC_ClmDesc.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DescSearch
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DescSearch HELP-WIN
ON CHOOSE OF MENU-ITEM m_DescSearch /* Search */
DO:
  APPLY "CHOOSE" TO Bn-Finish IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.Src_of_Bus HELP-WIN
ON VALUE-CHANGED OF CLAIMS.Src_of_Bus IN FRAME HELP-FRAME /* Source */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CLAIMS.XGracia
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIMS.XGracia HELP-WIN
ON VALUE-CHANGED OF CLAIMS.XGracia IN FRAME HELP-FRAME /* X/Gracia by */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
{help\DFHMainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
  THEN DELETE WIDGET HELP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN _DEFAULT-ENABLE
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
  DISPLAY LC_Claimants LL_Authority LC_ClmDesc LL_ClaimReport LC_Products 
          LL_Legal LC_SrcOfBus LC_Status LL_XGracia LI_PIN LC_PIName 
          LL_ClaimReview LL_MissDocuments LL_Declaration LC_Expert LC_User 
          lc_Editor_String 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.ClaimDesc CLAIMS.Claimants CLAIMS.DeclSigned 
          CLAIMS.ExpertReport CLAIMS.LegalAction 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE LC_Claimants B_NEW B_OK B_Cancel B_Help LL_Authority LC_ClmDesc 
         LL_ClaimReport LC_Products LL_Legal LC_SrcOfBus BN-Finish LC_Status 
         LL_XGracia LI_PIN LL_ClaimReview LL_MissDocuments LL_Declaration 
         HELP-BRW CLAIMS.ClaimDesc CLAIMS.Claimants CLAIMS.DeclSigned 
         CLAIMS.ExpertReport lc_Editor_String CLAIMS.LegalAction 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  VIEW FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintList HELP-WIN 
PROCEDURE PrintList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Nbr       AS INT   NO-UNDO.
DEF VAR i            AS INT   NO-UNDO.
DEF VAR iCur         AS INT   NO-UNDO.
DEF VAR LC_FileName  AS CHAR  NO-UNDO.
DEF VAR LC_Time      AS CHAR  NO-UNDO.
DEF VAR LC_Filter    AS CHAR  NO-UNDO.
DEF VAR LC_Filter1   AS CHAR  NO-UNDO.
DEF VAR LC_Filter2   AS CHAR  NO-UNDO.
DEF VAR LC_Filter3   AS CHAR  NO-UNDO.
DEF VAR LC_ClaimNo   AS CHAR  NO-UNDO.
DEF VAR LC_PolicyNo  AS CHAR  NO-UNDO.
DEF VAR LD_OSAmount  AS DEC   NO-UNDO.

ASSIGN LC_Time   = STRING(TIME,"HH:MM:SS")
       LC_Filter = TRIM(LC_Editor_String)
       i = INDEX(LC_Filter, "DVD:")
       LD_CYOSClaim = 0.
IF i > 0 THEN
   LC_Filter = SUBSTR(LC_Filter,1, (i - 1)).
ASSIGN LC_Filter = REPLACE(LC_Filter,"Searching For", " Query")
       LC_Filter = REPLACE(LC_Filter,"( ", "(")
       LC_Filter = REPLACE(LC_Filter,"( %", "(%")
       LC_Filter = REPLACE(LC_Filter,"or  %C", "OR ")
       LC_Filter = REPLACE(LC_Filter," %C", " AND ")
       LC_Filter = REPLACE(LC_Filter,"or  %D", "OR ")
       LC_Filter = REPLACE(LC_Filter," %D", " AND ")
       LC_Filter = REPLACE(LC_Filter,"%C", "Claimants Contains: ")
       LC_Filter = REPLACE(LC_Filter,"LA#", "w/Legal Action")
       LC_Filter = REPLACE(LC_Filter,"%D", "Descr.Contains: ")
       LC_Filter = REPLACE(LC_Filter,"  or  ", " OR ")
       LC_Filter = REPLACE(LC_Filter," and ", " ")
       LC_Filter = REPLACE(LC_Filter,") or (Descr.Contains:", " OR")
       LC_Filter = REPLACE(LC_Filter,") or (Claimants Contains:", " OR")
       LC_Filter = REPLACE(LC_Filter,")(", ") (")
       LC_Filter = REPLACE(LC_Filter,") (", ") AND (")
       LC_Filter = REPLACE(LC_Filter,")  (", ") AND (")
       LC_Filter = REPLACE(LC_Filter,")   (", ") AND (").
i = INDEX(LC_Filter, "(PIN:").
IF i > 0 THEN
   LC_Filter = SUBSTR(LC_Filter,1, (i - 1)) + "(" + LC_PIName + " " +
               SUBSTR(LC_Filter,(i + 1)).

IF LENGTH(LC_Filter) > 100 THEN DO:
   ASSIGN i = 100.
   DO WHILE SUBSTR(LC_Filter,i,1) <> "":
      ASSIGN i = i - 1.
   END.
   ASSIGN LC_Filter1 = SUBSTR(LC_Filter,1,i)
          LC_Filter  = SUBSTR(LC_Filter,i + 1).
   IF LENGTH(LC_Filter) > 90 THEN DO:
      ASSIGN i = 90.
      DO WHILE SUBSTR(LC_Filter,i,1) <> "":
         ASSIGN i = i - 1.
      END.
      ASSIGN LC_Filter2 = SUBSTR(LC_Filter,1,i)
             LC_Filter3 = SUBSTR(LC_Filter,i + 1).
   END.
   ELSE DO:
      ASSIGN LC_Filter2 = LC_Filter.
   END.
END.
ELSE DO:
   ASSIGN LC_Filter1 = LC_Filter.
END.

   FORM HEADER
        CAPS(GC_CoName) AT  1    FORMAT "X(40)"
          "Date:"       AT 91
          TODAY         FORMAT "99/99/9999" SKIP
          "Time:" AT 91
          LC_Time       FORMAT "X(8)" SKIP
        "CLAIMS QUERY PRINTED BY"     AT 41
          CAPS(GC_UserID)
          "Page:" AT 91
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">,>>9")) FORMAT "X(5)"  SKIP(1)
        LC_Filter1  AT 1  FORMAT "X(100)" SKIP
        LC_Filter2  AT 9  FORMAT "X(90)" SKIP
        LC_Filter3  AT 9  FORMAT "X(90)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_ClaimNo     FORMAT "X(16)"  COLUMN-LABEL "Claim Official#" AT  1
        CLAIMS.DateOccured   COLUMN-LABEL "Occured on"
        LC_PolicyNo    FORMAT "X(12)"  COLUMN-LABEL "Policy No"
        POLCOM.PolicyName  FORMAT "X(40)"
        LD_OSAmount  FORMAT "->>>,>>>,>>>,>>9.99<"  COLUMN-LABEL "Outstanding"
        CURRENCY.Cur_Short FORMAT "X(4)"  COLUMN-LABEL "C/Y"
   WITH FRAME REP-Detail DOWN WIDTH 240
              NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME HELP-FRAME:
   ASSIGN LI_Nbr = 0
          LC_FileName = GC_Dir + "ClaimLst.prn".
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE 60.
   GET FIRST HELP-BRW.
   VIEW STREAM R-STREAM FRAME REP-Header.
  
   DO WHILE AVAILABLE CLAIMS:
      ASSIGN LI_Nbr = LI_Nbr + 1
             LC_ClaimNo = CLAIMS.Sub_Journal + "/" + String(CLAIMS.ClaimYear,"9999") + 
                        "/" + Trim(String(CLAIMS.ClaimNo,">>>>>>>>9"))
             LC_PolicyNo = CLAIMS.Product + "/" + Trim(String(CLAIMS.Policy_No,">>>>>>>9"))
             LD_OSClaims   = CLAIMS.ClaimEval[1] - CLAIMS.ClaimPaid[1]
             LD_OSFees     = CLAIMS.FeesEval [1] - (CLAIMS.LFeesPaid[1] + CLAIMS.XFeesPaid[1])
             LD_OSRecovery = CLAIMS.RecoveryEval[1] - CLAIMS.RecoveryAmt[1]
             LD_OSAmount   = LD_OSClaims + LD_OSFees
             iCur = INTEGER(CLAIMS.Cur_Code)
             LD_CYOSClaim[iCur] = LD_CYOSClaim[iCur] + LD_OSAmount.
      DISPLAY STREAM R-STREAM
              LC_ClaimNo
              CLAIMS.DateOccured 
              LC_PolicyNo
              POLCOM.PolicyName 
              LD_OSAmount        WHEN LD_OSAmount <> 0
              CURRENCY.Cur_Short WHEN LD_OSAmount <> 0
         WITH FRAME REP-Detail DOWN WIDTH 240
              NO-BOX USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
      GET NEXT HELP-BRW.
   END.
   LL_Work = no.
   DO i = 1 TO 99:
      IF LD_CYOSClaim[i] <> 0 THEN DO:
         LL_Work = yes.
         LEAVE.
      END.
   END.
   DISPLAY STREAM R-STREAM
           "" SKIP(1) 
           "#Listed Claims:" TRIM(STRING(LI_Nbr,">>>,>>>,>>9")) FORMAT "X(11)"
           STRING(LL_Work, "/No Summary was Printed") FORMAT "X(40)"
      WITH FRAME REP-Total DOWN WIDTH 240
           NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   IF LL_Work THEN DO:
      DISPLAY STREAM R-STREAM
              "" SKIP
         WITH FRAME REP-Total1 DOWN WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
      DO i = 1 TO 99:
         IF LD_CYOSClaim[i] <> 0 THEN DO:
            FIND B-CURRENCY WHERE B-CURRENCY.Cur_Code = STRING(i,"99") NO-LOCK NO-ERROR.
            IF AVAILABLE B-CURRENCY THEN DO:
               DISPLAY STREAM R-STREAM
                       i NO-LABEL AT 10 FORMAT "99"
                       B-CURRENCY.Cur_Desc  COLUMN-LABEL "C/Y Description"
                       LD_CYOSClaim[i]      
                       B-CURRENCY.Cur_Short NO-LABEL
                  WITH FRAME REP-Summary DOWN WIDTH 240
                       NO-BOX USE-TEXT STREAM-IO.
               DOWN STREAM R-STREAM 1 WITH FRAME REP-Summary.
            END.
         END.
      END.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame HELP-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   ASSIGN FRAME HELP-FRAME:TITLE = "Help on Claims"
          B_Help:TOOLTIP = "Get Help of Searching for Claims".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Tokens HELP-WIN 
PROCEDURE Set_Tokens :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_Tokens       AS CHAR NO-UNDO.
DEF VAR LC_First        AS CHAR NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEF VAR LC_CClaimants   AS CHAR NO-UNDO.
DEF VAR LC_CClmDesc     AS CHAR NO-UNDO.
DEF VAR LC_CProduct     AS CHAR NO-UNDO.

DO WITH FRAME HELP-FRAME:
  ASSIGN {&LIST-6}
         LC_CClaimants = ""
         LC_CClmDesc   = ""
         LC_String     = "".

  IF TRIM(LC_Claimants) <> "" THEN DO:
     Assign LC_First = LC_Claimants
            LC_First = REPLACE(LC_First, " or ",  "^" )
            LC_First = REPLACE(LC_First, " ou ",  "^" )
            LC_First = REPLACE(LC_First, " and ", " " )
            LC_First = REPLACE(LC_First, " et ",  " " )
            LC_First = REPLACE(LC_First, "*", "* ")
            LC_First = REPLACE(LC_First, "!",  "^" )
            LC_First = REPLACE(LC_First, "|",  "^" )
            LC_First = REPLACE(LC_First, "^", " ^ ").
     RUN lib\AdjSTokn.p (LC_First, INPUT-OUTPUT LC_Tokens).
     ASSIGN LC_CClaimants = "(".
     DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
        IF ENTRY(i, LC_Tokens, " ") = "^" 
           THEN LC_CClaimants = LC_CClaimants + " ^ ".
           ELSE LC_CClaimants = LC_CClaimants + " %C" + ENTRY(i, LC_Tokens, " ").
     END.
     ASSIGN LC_CClaimants = LC_CClaimants + ")".
  END.
     
  IF TRIM(LC_ClmDesc) <> "" THEN DO:
     Assign LC_First = LC_ClmDesc
            LC_First = REPLACE(LC_First, " or ",  "^" )
            LC_First = REPLACE(LC_First, " ou ",  "^" )
            LC_First = REPLACE(LC_First, " and ", " " )
            LC_First = REPLACE(LC_First, " et ",  " " )
            LC_First = REPLACE(LC_First, "*", "* ")
            LC_First = REPLACE(LC_First, "!",  "^" )
            LC_First = REPLACE(LC_First, "|",  "^" )
            LC_First = REPLACE(LC_First, "^", " ^ ").
     RUN lib\AdjSTokn.p (LC_First, INPUT-OUTPUT LC_Tokens).
     ASSIGN LC_CClmDesc = "(".
     DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
        IF ENTRY(i, LC_Tokens, " ") = "^" 
           THEN LC_CClmDesc= LC_CClmDesc + " ^ ".
           ELSE LC_CClmDesc = LC_CClmDesc + " %D" + ENTRY(i, LC_Tokens, " ").
     END.
     ASSIGN LC_CClmDesc = LC_CClmDesc + ")".
  END.

  IF TRIM(LC_Products) <> "" THEN DO:
     Assign LC_First = LC_Products
            LC_First = REPLACE(LC_First, " or ",  "^" )
            LC_First = REPLACE(LC_First, " ou ",  "^" )
            LC_First = REPLACE(LC_First, " and ", " " )
            LC_First = REPLACE(LC_First, " et ",  " " )
            LC_First = REPLACE(LC_First, "*", "* ")
            LC_First = REPLACE(LC_First, "!",  "^" )
            LC_First = REPLACE(LC_First, "|",  "^" )
            LC_First = REPLACE(LC_First, "^", " ^ ").
     ASSIGN LC_CProduct = "(".
     DO i = 1 TO NUM-ENTRIES(LC_First, " "):
        IF ENTRY(i, LC_First, " ") = "^" 
           THEN LC_CProduct = LC_CProduct + " ^ ".
           ELSE LC_CProduct = LC_CProduct + " $" + ENTRY(i, LC_First, " ").
     END.
     ASSIGN LC_CProduct = LC_CProduct + ")".
  END.
     
  IF INDEX( LC_CClmDesc, "^") > 0 OR  INDEX( LC_CClaimants, "^") = 0 THEN DO:
     LC_STRING = TRIM(LC_CClaimants) + " " + TRIM(LC_CClmDesc).
  END.   
  ELSE DO:
     LC_STRING = TRIM(LC_CClmDesc) + " " + TRIM(LC_CClaimants).
  END.
  IF LC_CProduct <> "(" THEN
     LC_String = LC_CProduct + " " + LC_String.

  IF LL_ClaimReview     THEN LC_String = LC_String + " (RC#)".
  IF LL_Authority       THEN LC_String = LC_String + " (AR#)".
  IF LL_XGracia         THEN LC_String = LC_String + " (XG#)".
  IF LL_ClaimReport     THEN LC_String = LC_String + " (XR#)".
  IF LL_Legal           THEN LC_String = LC_String + " (LA#)".
  IF LL_Declaration     THEN LC_String = LC_String + " (MD#)".
  IF LL_MissDocuments   THEN LC_String = LC_String + " ($RQ)".
  IF LC_Status   > "0"  THEN LC_String = LC_String + " (%S" + LC_Status   + ")".
  IF LC_SrcOfBus < "2"  THEN 
     LC_String = LC_String + " (%B" + LC_SrcOfBus + ")".
  ELSE 
     LC_String = LC_String + " (%B*)".
  IF LI_PIN > 0 THEN
     LC_String = "(P#" + TRIM(STRING(LI_PIN,">>>>>>>9")) + ") " + LC_String.
  IF LI_EventNo > 0 THEN
     LC_String = "(KT#" + TRIM(STRING(LI_EventNo,">>>>>>>>9")) + ") " + LC_String.
  ASSIGN LC_String = REPLACE(LC_String, "%D ", "")
         LC_String = REPLACE(LC_String, "%D(", "(")
         LC_String = REPLACE(LC_String, "%C ", "")
         LC_String = REPLACE(LC_String, "%C(", "(")
         LC_String = REPLACE(LC_String, ")) ", ")").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


