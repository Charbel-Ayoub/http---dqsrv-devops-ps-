&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CODES FOR CODES.
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-PRODSTR FOR PRODSTR.
DEFINE BUFFER B-PRODUCT FOR PRODUCT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
       File: insur\NewProp.w
Description: Create New Proposal Record
      Notes: The field POLCOM.OtherData has the following Structure:
             - if Not Empty then it is a CSL with the entries:
               1- Date of Proposal Creation,
               2- Time as HH:MM of Porposal Creation,
               3- Agency no,
               4- User# who Created the Proposal,
               5- RI if R/I Next Cession Amendment OTHERWISE Emtpy
               6-10 Reserved
               
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

CREATE WIDGET-POOL.

&SCOPED-DEFINE MODULE           POLCOM
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE CAPS-LIST        LC_Product
&SCOPED-DEFINE RETURN-LIST      LL_ProposalSigned
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
DEF INPUT  PARAMETER PI_PIN      AS INT           NO-UNDO.
DEF OUTPUT PARAMETER PI_PolSerNo AS INT           NO-UNDO.
DEF OUTPUT PARAMETER PL_Cancel   AS LOG           NO-UNDO.
&ELSE
DEF VAR PI_PIN      AS INT   INIT 0 NO-UNDO.
DEF VAR PI_PolSerNo AS INT   NO-UNDO.
DEF VAR PL_Cancel   AS LOG   NO-UNDO.
&ENDIF

{incl\TM-InitX.i}

/* Local Variable Definitions ---                                       */

DEF VAR P_Action    AS CHAR INIT "ADD" NO-UNDO.
DEF VAR LD_Date     AS DATE            NO-UNDO.
DEF VAR LI_ProtoPIN AS INT             NO-UNDO.
DEF VAR LC_AccLog   AS CHAR            NO-UNDO.
DEF VAR LC_Title    AS CHAR            NO-UNDO.
DEF VAR LI_NewSerNo AS INT             NO-UNDO.

DEF VAR LR_POLCOM-REC AS RECID NO-UNDO.
DEF VAR LC_Msg        AS CHAR  NO-UNDO.
DEF VAR LI_PathSeq    AS INT   NO-UNDO.
DEF VAR LI_Insured    AS INT   NO-UNDO.
DEF VAR LH_Work       AS WIDGET-HANDLE NO-UNDO.
DEF VAR LL_OldSystem  AS LOG   NO-UNDO.
DEF VAR LC_DefLang    AS CHAR  NO-UNDO.
DEF VAR LI_MaxDays    AS INT   NO-UNDO.

DEF VAR cPolicy AS CHAR NO-UNDO.
DEF VAR iPolicyNo AS INT NO-UNDO.
DEF VAR LL_FleetMbr        AS LOG NO-UNDO.
DEF VAR dFleetMaxInception AS DATE NO-UNDO.
DEF VAR LL_RegularPolicy   AS LOG NO-UNDO.
DEF VAR LI_FleetPIN        AS INT NO-UNDO.

DEF VAR cPortfolioSrc      AS CHAR NO-UNDO.
DEF VAR cPortfolioSrcCodes AS CHAR NO-UNDO.


DEF VAR LL_DIFFERENTPROD  AS LOG NO-UNDO INIT FALSE.

{incl\OfferPIN.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COVER-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLATM COVERAGE POLCOM CURRENCY

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW COVERAGE.Eng_Desc POLATM.SI_Amt ~
POLATM.Prm_Rate POLATM.AnnCvrPrem 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define QUERY-STRING-COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.SMA_No = 1 NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.SMA_No = 1 NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW POLATM COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW POLATM
&Scoped-define SECOND-TABLE-IN-QUERY-COVER-BRW COVERAGE


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(IF POLCOM.Rec_Type = "1" THEN POLCOM.Product + "/" + string(POLCOM.Policy_No,">>>>>>>9") ELSE "") ~
(IF POLCOM.Rec_Type = "0" THEN POLCOM.Product + "/" + string(POLCOM.Proposal,">>>>>>>9") ELSE "") ~
POLCOM.ChargesPct CURRENCY.Cur_Short POLCOM.Net_Premium ~
POLCOM.Total_Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH POLCOM ~
      WHERE POLCOM.PIN = LI_ProtoPIN ~
 AND POLCOM.Rec_Type >= "0" ~
 AND POLCOM.Rec_Type <= "1" ~
 AND POLCOM.Product = LC_Product NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH POLCOM ~
      WHERE POLCOM.PIN = LI_ProtoPIN ~
 AND POLCOM.Rec_Type >= "0" ~
 AND POLCOM.Rec_Type <= "1" ~
 AND POLCOM.Product = LC_Product NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Product LI_Proposal LC_CurCode ~
LD_DownPayment LD_Inception LD_Expiry LL_ProposalSigned MAIN-BRW ~
Btn_CreateFrom COVER-BRW B_Done B_Cancel LL_BlackListed RECT-71 RECT-72 
&Scoped-Define DISPLAYED-OBJECTS LI_PIN LC_Product LI_Proposal LC_CurCode ~
LD_DownPayment LD_Inception LD_Expiry LL_ProposalSigned LC_Prototypes ~
LL_BlackListed LC_HolderName LC_Gender LC_ProductName LC_CurDesc cAgencyNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-SEL-Package 
       MENU-ITEM m_DeleteProduct LABEL "Delete Product"
       MENU-ITEM m_RestorePackage LABEL "Restore Package".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_CreateFrom 
     LABEL "Create Proposal &From":L 
     SIZE 32 BY 1.1
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_Done AUTO-GO DEFAULT 
     LABEL "Next >>":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CB_FleetPol AS CHARACTER FORMAT "X(256)":U 
     LABEL "Select Type of Business" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Empty" 
     DROP-DOWN-LIST
     SIZE 85.6 BY 1
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE CB_PortfolioSrc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Origin" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 38 BY 1 TOOLTIP "Portfolio Acquisition Source"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE PACKAGE-NOTES AS CHARACTER INITIAL " Right-Click above for Options" 
     VIEW-AS EDITOR NO-BOX
     SIZE 20.6 BY 1.76 TOOLTIP "Notes"
     FGCOLOR 0 FONT 4.

DEFINE VARIABLE cAgencyNo AS CHARACTER FORMAT "999":U 
     LABEL "Agency" 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cPackageList AS CHARACTER FORMAT " X(256)":U 
     LABEL "Including" 
      VIEW-AS TEXT 
     SIZE 41.2 BY .62
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE cSrcPolicyNo AS CHARACTER FORMAT "X(30)":U 
     LABEL "   Policy no" 
     VIEW-AS FILL-IN 
     SIZE 31.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(2)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(40)" 
      VIEW-AS TEXT 
     SIZE 47.4 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Descr AS CHARACTER FORMAT " X(50)":U 
     LABEL "Description" 
      VIEW-AS TEXT 
     SIZE 70.6 BY .81
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Gender AS CHARACTER FORMAT " X(40)":U 
     LABEL "Gender" 
      VIEW-AS TEXT 
     SIZE 31.6 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT " X(256)":U INITIAL " Product's Prototypes" 
      VIEW-AS TEXT 
     SIZE 29.6 BY 1.1
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_HolderName AS CHARACTER FORMAT " X(90)" 
      VIEW-AS TEXT 
     SIZE 85.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Notes AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 32 BY 1
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Pro&duct" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ProductName AS CHARACTER FORMAT " X(80)" 
      VIEW-AS TEXT 
     SIZE 85.6 BY 1 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_DownPayment AS DECIMAL FORMAT ">>>,>>>,>>9.99<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Expiry AS DATE FORMAT "99/99/9999":U 
     LABEL "E&xpiry" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Inception AS DATE FORMAT "99/99/9999":U 
     LABEL "&Inception" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "Policy &Holder" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 4 .

DEFINE VARIABLE LI_PolSerNo AS INTEGER FORMAT ">>>,>>>,>>>":U INITIAL 0 
     LABEL "Serial#" 
      VIEW-AS TEXT 
     SIZE 15.4 BY .81
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Proposal AS INTEGER FORMAT ">>>>>>>>" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.6 BY 1
     FGCOLOR 1 .

DEFINE VARIABLE LI_ReferNo AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Proposal#" 
      VIEW-AS TEXT 
     SIZE 15.4 BY .81
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Prototypes AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Blank Proposal", "1",
"Client Portfolio", "2",
"Prototypes", "3"
     SIZE 18.2 BY 2.95 TOOLTIP "Create Proposal from"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE PACKAGE-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.4 BY 6.67.

DEFINE RECTANGLE PROTO-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34 BY 5.48.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.8 BY 3.71.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.8 BY 1.81.

DEFINE RECTANGLE RECT-71
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76 BY 1.81.

DEFINE RECTANGLE RECT-72
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.4 BY 3.71.

DEFINE RECTANGLE RECT-96
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.8 BY 1.81.

DEFINE VARIABLE SEL-Package AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 20.6 BY 2.91
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_BlackListed AS LOGICAL INITIAL no 
     LABEL "BlackListed" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .71
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_CompulsoryPackage AS LOGICAL INITIAL no 
     LABEL "Compulsory" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Policy" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_OldPolicy AS LOGICAL INITIAL no 
     LABEL "Entering an Old System Policy" 
     VIEW-AS TOGGLE-BOX
     SIZE 44 BY .95
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Package AS LOGICAL INITIAL no 
     LABEL "Package" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.2 BY .62 TOOLTIP "including"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ProposalSigned AS LOGICAL INITIAL no 
     LABEL "Proposal &Signed":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY .76 TOOLTIP "Check if Proposal is Signed"
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      POLATM, 
      COVERAGE SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      POLCOM, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW MAIN-WIN _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage" FORMAT "X(55)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      POLATM.SI_Amt FORMAT ">>>,>>>,>>>,>>>":U LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      POLATM.Prm_Rate COLUMN-LABEL "Rate/mil" FORMAT ">,>>9.9999":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      POLATM.AnnCvrPrem COLUMN-LABEL "Annual Premium" FORMAT "->>>,>>>,>>9.99<":U
            LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 104.8 BY 7
         BGCOLOR 15 FGCOLOR 9 FONT 8 TOOLTIP "Selected Record Covers".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (IF POLCOM.Rec_Type = "1" THEN POLCOM.Product + "/" + string(POLCOM.Policy_No,">>>>>>>9") ELSE "") COLUMN-LABEL "       Policy No." FORMAT "x(12)":U
            COLUMN-FGCOLOR 4
      (IF POLCOM.Rec_Type = "0" THEN POLCOM.Product + "/" + string(POLCOM.Proposal,">>>>>>>9") ELSE "") COLUMN-LABEL "      Proposal#" FORMAT "x(12)":U
            COLUMN-FGCOLOR 4
      POLCOM.ChargesPct COLUMN-LABEL "Chrg%" FORMAT ">>9.99%":U
      CURRENCY.Cur_Short COLUMN-LABEL " C/y" FORMAT "X(6)":U
      POLCOM.Net_Premium COLUMN-LABEL "Ann.Net Prm" FORMAT ">,>>>,>>>,>>9.99<":U
      POLCOM.Total_Premium COLUMN-LABEL "Total Ann.Prm" FORMAT ">,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 84.8 BY 5.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     PACKAGE-NOTES AT ROW 8.71 COL 79.4 NO-LABEL
     LI_PIN AT ROW 1.1 COL 19.8 COLON-ALIGNED HELP
          "Enter Policy Holder PIN" DEBLANK  AUTO-RETURN 
     LC_Product AT ROW 2.91 COL 19.8 COLON-ALIGNED HELP
          "Enter Insurance Product" DEBLANK  AUTO-RETURN 
     CB_FleetPol AT ROW 4 COL 34.8 COLON-ALIGNED
     LI_Proposal AT ROW 5.71 COL 2.8 COLON-ALIGNED HELP
          "Enter Proposal No. (if any)" NO-LABEL AUTO-RETURN 
     LC_CurCode AT ROW 5.71 COL 22.2 COLON-ALIGNED HELP
          "Enter Currency Code" NO-LABEL DEBLANK  AUTO-RETURN 
     SEL-Package AT ROW 5.71 COL 79.4 NO-LABEL
     LD_DownPayment AT ROW 5.71 COL 99.4 COLON-ALIGNED HELP
          "Did the Client Pay any Down Payment with this Proposal?" NO-LABEL
     CB_PortfolioSrc AT ROW 7.19 COL 8.8 COLON-ALIGNED HELP
          "Select Original Source of this Business"
     cSrcPolicyNo AT ROW 8.24 COL 15.4 COLON-ALIGNED HELP
          "Enter the Original Source Policy no" DEBLANK  AUTO-RETURN 
     LD_Inception AT ROW 7.19 COL 61.8 COLON-ALIGNED HELP
          "Enter Inception date" DEBLANK  AUTO-RETURN 
     LD_Expiry AT ROW 8.24 COL 61.8 COLON-ALIGNED HELP
          "Enter Expiry date" DEBLANK  AUTO-RETURN 
     LL_ProposalSigned AT ROW 9.71 COL 52.2 HELP
          "Is Proposal SIgned?"
     LC_Prototypes AT ROW 7.48 COL 103.2 HELP
          "Select Option" NO-LABEL
     MAIN-BRW AT ROW 10.81 COL 3 HELP
          "Select Record (Double-Click to Create from)"
     Btn_CreateFrom AT ROW 10.81 COL 89.8 HELP
          "Create Proposal from Selected Record"
     COVER-BRW AT ROW 17.33 COL 3 HELP
          "Defined Covers"
     B_Done AT ROW 21.91 COL 108.6 HELP
          "Save Proposal"
     B_Cancel AT ROW 23.19 COL 108.6
     LL_OldPolicy AT ROW 24.52 COL 3 HELP
          "Check if you are Creating an Old System Policy"
     LL_BlackListed AT ROW 2.19 COL 105
     LL_FleetPolicy AT ROW 2.91 COL 105
     LL_Package AT ROW 4.19 COL 79.8
     LL_CompulsoryPackage AT ROW 4.95 COL 83.2
     LC_HolderName AT ROW 1.1 COL 34.8 COLON-ALIGNED NO-LABEL
     LC_Gender AT ROW 2.19 COL 19.8 COLON-ALIGNED
     LC_ProductName AT ROW 2.91 COL 34.8 COLON-ALIGNED NO-LABEL
     cPackageList AT ROW 4 COL 34.8 COLON-ALIGNED
     LC_CurDesc AT ROW 5.71 COL 28.4 COLON-ALIGNED NO-LABEL
     LC_Header AT ROW 9.67 COL 3 NO-LABEL
     cAgencyNo AT ROW 9.81 COL 41.2 COLON-ALIGNED HELP
          "Agency no" DEBLANK  AUTO-RETURN 
     LI_ReferNo AT ROW 12.43 COL 104.4 COLON-ALIGNED
     LI_PolSerNo AT ROW 13.43 COL 104.4 COLON-ALIGNED
     LC_Notes AT ROW 14.76 COL 87.8 COLON-ALIGNED NO-LABEL
     LC_Descr AT ROW 16.33 COL 15.2 COLON-ALIGNED
     PACKAGE-RECT AT ROW 4.05 COL 78.6
     PROTO-RECT AT ROW 10.62 COL 88.4
     RECT-2 AT ROW 7 COL 100.6
     RECT-3 AT ROW 5.29 COL 100.6
     RECT-96 AT ROW 5.29 COL 22.2
     RECT-71 AT ROW 5.29 COL 3
     RECT-72 AT ROW 7 COL 49.6
     " Paid w/ Proposal" VIEW-AS TEXT
          SIZE 17.6 BY .62 AT ROW 5 COL 101.8
          FONT 4
     " Period" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 6.76 COL 50.8
          FONT 4
     " Currency" VIEW-AS TEXT
          SIZE 10.2 BY .62 AT ROW 5 COL 23.4
          FONT 4
     " Proposal No" VIEW-AS TEXT
          SIZE 13.4 BY .62 AT ROW 5 COL 4.4
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.8 BY 24.62
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     " Create from" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 6.76 COL 103
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 122.8 BY 24.62
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-CODES B "?" ? ims CODES
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: B-PRODSTR B "?" ? ims PRODSTR
      TABLE: B-PRODUCT B "?" ? ims PRODUCT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Creating a New Proposal"
         COLUMN             = 32.2
         ROW                = 5.48
         HEIGHT             = 24.62
         WIDTH              = 122.8
         MAX-HEIGHT         = 24.62
         MAX-WIDTH          = 122.8
         VIRTUAL-HEIGHT     = 24.62
         VIRTUAL-WIDTH      = 122.8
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
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW LC_Prototypes MAIN-FRAME */
/* BROWSE-TAB COVER-BRW Btn_CreateFrom MAIN-FRAME */
ASSIGN 
       Btn_CreateFrom:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cAgencyNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_FleetPol IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CB_FleetPol:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_PortfolioSrc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CB_PortfolioSrc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       COVER-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR FILL-IN cPackageList IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPackageList:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cSrcPolicyNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cSrcPolicyNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Descr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Descr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Gender IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LC_Header:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_HolderName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Notes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Notes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ProductName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_Prototypes IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PolSerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_PolSerNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_ReferNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_ReferNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_CompulsoryPackage IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_CompulsoryPackage:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_OldPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_OldPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Package IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Package:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       MAIN-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR EDITOR PACKAGE-NOTES IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       PACKAGE-NOTES:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       PACKAGE-NOTES:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE PACKAGE-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PACKAGE-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE PROTO-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-96 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Package IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-Package:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       SEL-Package:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-SEL-Package:HANDLE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVER-BRW
/* Query rebuild information for BROWSE COVER-BRW
     _TblList          = "ims.POLATM,ims.COVERAGE OF ims.POLATM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLATM.Pol_SerNo = POLCOM.Pol_SerNo
 AND POLATM.SMA_No = 1"
     _FldNameList[1]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Coverage" "X(55)" "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLATM.SI_Amt
"POLATM.SI_Amt" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLATM.Prm_Rate
"POLATM.Prm_Rate" "Rate/mil" ? "decimal" ? ? ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.POLATM.AnnCvrPrem
"POLATM.AnnCvrPrem" "Annual Premium" ? "decimal" ? ? ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.POLCOM,ims.CURRENCY OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLCOM.PIN = LI_ProtoPIN
 AND POLCOM.Rec_Type >= ""0""
 AND POLCOM.Rec_Type <= ""1""
 AND POLCOM.Product = LC_Product"
     _FldNameList[1]   > "_<CALC>"
"(IF POLCOM.Rec_Type = ""1"" THEN POLCOM.Product + ""/"" + string(POLCOM.Policy_No,"">>>>>>>9"") ELSE """")" "       Policy No." "x(12)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF POLCOM.Rec_Type = ""0"" THEN POLCOM.Product + ""/"" + string(POLCOM.Proposal,"">>>>>>>9"") ELSE """")" "      Proposal#" "x(12)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLCOM.ChargesPct
"POLCOM.ChargesPct" "Chrg%" ">>9.99%" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/y" "X(6)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.POLCOM.Net_Premium
"POLCOM.Net_Premium" "Ann.Net Prm" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.POLCOM.Total_Premium
"POLCOM.Total_Premium" "Total Ann.Prm" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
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


&Scoped-define SELF-NAME Btn_CreateFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CreateFrom MAIN-WIN
ON CHOOSE OF Btn_CreateFrom IN FRAME MAIN-FRAME /* Create Proposal From */
DO:
   IF AVAILABLE POLCOM THEN DO:
      ASSIGN LI_ReferNo       = (IF POLCOM.Rec_Type = "0"
                                    THEN POLCOM.Proposal
                                    ELSE POLCOM.Policy_No)
             LI_PolSerNo      = POLCOM.Pol_SerNo
             B_Done:SENSITIVE = yes.
      DISPLAY LI_ReferNo
              LI_PolSerNo
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Next >> */
DO:
   DEF VAR LD_TotArrhes     AS DEC      NO-UNDO.
   IF PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "PIN Status Must Be NORMAL!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   ASSIGN LI_PIN
          LC_Product
          LI_Proposal
          LC_CurCode
          LD_Inception
          LD_Expiry
          LL_ProposalSigned
          LD_DownPayment
          LC_AccLog = ""
          LD_TotArrhes = 0.
   IF LD_DownPayment > 0 AND
      LI_Proposal = 0 THEN DO:
      MESSAGE "Since a Down Payment was Paid w/Proposal" SKIP
              "then, Proposal# exists and must be Entered!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LI_Proposal.
      RETURN NO-APPLY.
   END.
   IF cPortfolioSrc <> "" THEN DO:
      IF cSrcPolicyNo = "" THEN DO:
         MESSAGE "Attention! Original Policy No is Missing!" SKIP(1)
                 "This is Just a Warning." SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
   END.    
   IF LL_Package THEN DO:
      ASSIGN LL_Work = no
             LC_Work = STRING(NUM-ENTRIES(cPackageList, "+") + 1) + " Proposals".
      MESSAGE "This will Create" LC_Work SKIP(1)
              "The Main" LC_Product "Proposal plus One for:" REPLACE(cPackageList, "+", "and") SKIP(1)
              "Note: ALL Proposals will have the Same Proposal No." SKIP(1)
              "Would you like to Proceed?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Creating a Package..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   IF LI_Proposal > 0 THEN DO:
      FOR EACH ARRHES WHERE ARRHES.Status_Code = "U"
                        AND ARRHES.Product     = LC_Product
                        AND ARRHES.Proposal    = LI_Proposal NO-LOCK:
          ASSIGN LD_TotArrhes = LD_TotArrhes + ARRHES.FC_Amount.
      END.
      IF LD_TotArrhes <> LD_DownPayment THEN DO:
         MESSAGE "Discrepancy between Paid w/Proposal Amount" SKIP
                 "and Down Payment Amount registered in Accounts!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LC_Product.
         RETURN NO-APPLY.
      END.
      FIND POLCOM WHERE POLCOM.Rec_Type  = "0"
                    AND POLCOM.Product   = LC_Product
                    AND POLCOM.Policy_No = LI_Proposal NO-LOCK NO-ERROR.
      IF AVAILABLE POLCOM THEN DO:
         IF POLCOM.Cur_Code <> LC_CurCode THEN DO:
            MESSAGE "Proposal found on System but with a Different C/Y" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO LC_Product.
            RETURN NO-APPLY.
         END.
         IF POLCOM.PIN <> 0 AND 
            POLCOM.PIN <> LI_PIN THEN DO:
            MESSAGE "Proposal found on System but for a Different Person!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO LC_Product.
            RETURN NO-APPLY.
         END.
         /*** Save Existing Proposal PolSerNo ***/
      END.
      ELSE DO:
         IF LD_DownPayment > 0 THEN DO:
            MESSAGE "Down Payment on Proposal was Not Found!" SKIP
                    "Accounting Down Payment Should be the " SKIP
                    "First Step in Accepting a Proposal!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO LI_Proposal.
            RETURN NO-APPLY.
         END.
      END.
   END.
   
   FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Policy Holder PIN NOT FOUND!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LI_PIN.
      RETURN NO-APPLY.
   END.
   RUN lib\GetShort.p ("TITLE", PERSONS.Per_Title, PERSONS.Cor_Lang, no,
                       OUTPUT LC_Title).
   IF RETURN-VALUE = "ERROR" THEN LC_Title = "".
   
   IF PERSONS.Gender = "I" THEN DO:
      FIND AGENTS WHERE AGENTS.PIN = LI_PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE AGENTS THEN DO:
         MESSAGE "Insurance Co. must have an Agent Code!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LI_PIN.
         RETURN NO-APPLY.
      END.
      FIND INSURCO WHERE INSURCO.PIN = LI_PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE INSURCO THEN DO:
         MESSAGE "Insurance Co. has no Record for Business!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LI_PIN.
         RETURN NO-APPLY.
      END.

      IF NOT INSURCO.Accept AND 
         PERSONS.PIN <> GI_CoPIN THEN DO:
         LL_Work = no.
         MESSAGE "Accepting Business from this Company violates" SKIP
                 "Business Strategy. Would you like to Override" SKIP
                 "the Business Strategy?   (it'll be reported)." SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN DO:
            APPLY "ENTRY" TO LI_PIN.
            RETURN NO-APPLY.
         END.
         ASSIGN LC_AccLog = "ACCEPTED BUSINESS STRATEGY OVERRULED by Accepting from PIN: " +
                            TRIM(String(LI_PIN,">>>>>>>9")) + " Product: " + LC_Product +
                            (IF LI_Proposal > 0 
                                THEN (" Proposal# " + TRIM(STRING(LI_Proposal,">>>>>>>>")))
                                ELSE "") + ".".
      END.
   END.
   
   FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN DO:
      MESSAGE "Insurance Product NOT FOUND "
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LC_Product.
      RETURN NO-APPLY.
   END.
   IF PRODUCT.Prod_Scod = "S" THEN DO:
      MESSAGE "Product Status is Not Normal"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LC_Product.
      RETURN NO-APPLY.
   END.
   IF LL_OldPolicy THEN
      FIND PRODSTR WHERE PRODSTR.Product = LC_Product
                     AND PRODSTR.Str_No  = 1 NO-LOCK NO-ERROR.
   ELSE
      FIND PRODSTR WHERE PRODSTR.Product = LC_Product
                     AND PRODSTR.Str_No  = PRODUCT.Prod_Str NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODSTR THEN DO:
      MESSAGE "Product Strategy# " + TRIM(STRING(PRODUCT.Prod_Str,">>>9")) +
              " was Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LC_Product.
      RETURN NO-APPLY.
   END.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CurCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Invalid Currency Code!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LC_CurCode.
      RETURN NO-APPLY.
   END.
   IF LD_Inception = ? THEN DO:
      MESSAGE "Invalid Inception Date!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_Inception.
      RETURN NO-APPLY.
   END.
   IF PRODUCT.Category <> "M" AND 
      (LD_Expiry = ? OR
       LD_Expiry <= LD_Inception) THEN DO:
      MESSAGE "Invalid Expiry Date" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_Expiry.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      IF PRODUCT.Open_Cover AND
         (LD_Expiry = ? OR
          LD_Expiry <= LD_Inception) THEN DO:
         MESSAGE "Invalid Expiry Date" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LD_Expiry.
         RETURN NO-APPLY.  
      END.
   END.
   IF LL_OldPolicy THEN DO:
      IF LI_Proposal = 0 OR 
         LD_DownPayment > 0 THEN DO:
         MESSAGE "When Entering an Old Policy, Policy No must be" SKIP
                 "Entered as a Proposal no, and NO Down Payment" SKIP
                 "Could Apply."  SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LI_Proposal.
         RETURN NO-APPLY.  
      END.
      IF CAN-FIND (FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type = "0" 
                                       AND MAIN-BUFFER.Product  = LC_Product
                                       AND MAIN-BUFFER.Policy_No = LI_Proposal NO-LOCK) OR
         CAN-FIND (FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type = "1" 
                                       AND MAIN-BUFFER.Product  = LC_Product
                                       AND MAIN-BUFFER.Policy_No = LI_Proposal NO-LOCK) OR
         CAN-FIND (FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type = "2" 
                                       AND MAIN-BUFFER.Product  = LC_Product
                                       AND MAIN-BUFFER.Policy_No = LI_Proposal NO-LOCK) THEN DO:
         MESSAGE "Entered Old Policy Already Exists!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LI_Proposal.
         RETURN NO-APPLY.  
      END.
      FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator NO-LOCK NO-ERROR.
      IF AVAILABLE POLGEN AND
         POLGEN.Pol_SeqGen < LI_Proposal THEN DO:
         MESSAGE "Invalid Old Policy No.!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LI_Proposal.
         RETURN NO-APPLY.  
      END.
   END.
   IF LI_Proposal = 0  AND
      PERSONS.Gender <> "I" AND
      PERSONS.PIN <> GI_CoPIN THEN DO:
      ASSIGN LL_Work = no.
      MESSAGE "System will Generate a Proposal No." SKIP(1)
              "    Would you like to Proceed?"  SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Missing Proposal No."
       UPDATE LL_Work.
      IF NOT LL_WORK THEN DO:
         APPLY "ENTRY" TO LI_Proposal.
         RETURN NO-APPLY. 
      END.
   END.

   IF LC_Prototypes <> "1" THEN DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = LI_PolSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Could Not Find Source Record to Copy From." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      IF LI_PolSerNo = 0 THEN DO:
         MESSAGE "No Record was Selected to Create" SKIP
                 "From, Please Select one and Retry" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LL_Work = no.
      MESSAGE "Proposal will be Copied from " +
               (IF LC_Prototypes = "2" 
                   THEN "Client's " + (IF POLCOM.Rec_Type = "0" 
                                          THEN "Proposal# " + POLCOM.Product + "/" + 
                                               TRIM(STRING(POLCOM.Proposal,">>>>>>>9"))
                                          ELSE "Policy# " + POLCOM.Product + "/" + 
                                               TRIM(STRING(POLCOM.Policy_No,">>>>>>>9"))
                                      )
                   ELSE "Prototype Proposal# " + POLCOM.Product + "/" + 
                        TRIM(STRING(POLCOM.Proposal,">>>>>>>9"))) SKIP(1)
              "            Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Creating Proposal from another Record"
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN RETURN NO-APPLY.
   END.
   CLOSE QUERY MAIN-BRW.
   CLOSE QUERY COVER-BRW.
   
   RUN CreateProposal.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cAgencyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAgencyNo MAIN-WIN
ON HELP OF cAgencyNo IN FRAME MAIN-FRAME /* Agency */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_CurDesc
  &SCOPED-DEFINE DISPLAY-MSG     no
  {incl\FldHelp.i "help\Cur_Code.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAgencyNo MAIN-WIN
ON LEAVE OF cAgencyNo IN FRAME MAIN-FRAME /* Agency */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_CurDesc
  &SCOPED-DEFINE DISPLAY-MSG     no
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetCYDes.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT LC_WORK).
   ASSIGN {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1, LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_FleetPol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_FleetPol MAIN-WIN
ON VALUE-CHANGED OF CB_FleetPol IN FRAME MAIN-FRAME /* Select Type of Business */
DO:
   ASSIGN CB_FleetPol.
   LL_RegularPolicy = (SUBSTR(CB_FleetPol,1,11) = " << REGULAR").
   IF SUBSTR(CB_FleetPol,1,3) = " <<" THEN DO:
      IF NOT LL_RegularPolicy THEN DO:
         ASSIGN LL_FleetMbr = no
                LL_FleetPolicy = yes
                LC_ProtoTypes = "1"
                LC_ProtoTypes:SCREEN-VALUE = "1"
                LL_Work = LC_ProtoTypes:DISABLE("Client Portfolio")
                LL_Work = LC_ProtoTypes:DISABLE("Prototypes")
                LD_DownPayment = 0
                LD_DownPayment:SENSITIVE = no
                LD_Expiry = ?
                LD_Expiry:SCREEN-VALUE = ?.
         DISPLAY LD_DownPayment WITH FRAME MAIN-FRAME.
         APPLY "VALUE-CHANGED" TO LC_ProtoTypes.
         ENABLE LC_CurCode LD_Expiry WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LL_FleetPolicy = no  LL_FleetMbr = no.
         ASSIGN LL_Work = LC_ProtoTypes:ENABLE("Client Portfolio")
                LL_Work = LC_ProtoTypes:ENABLE("Prototypes").
         ENABLE LC_CurCode LD_Expiry LD_DownPayment WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN cPolicy = ENTRY(2, CB_FleetPol, "-")
             LL_FleetPolicy = yes
             iPolicyNo = INTEGER(ENTRY(3, ENTRY(1, CB_FleetPol, "-"), "/"))
             LD_DownPayment:SENSITIVE = yes
             LL_FleetMbr = yes.
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type = (IF LI_FleetPIN = 1 THEN "0" ELSE "1")
                      AND B-POLCOM.Product = LC_Product
                      AND B-POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-POLCOM THEN DO:
         MESSAGE "Could Not Find the Fleet Master" SKIP(1)
                 "Policy:" CB_FleetPol SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      dFleetMaxInception = B-POLCOM.Expiry - 1.
      IF B-POLCOM.Status_Code <> "I" AND
         LI_FleetPIN <> 1 THEN DO:
         MESSAGE "ATTENTION" GC_UserID + "!" SKIP(1)
                 "Policy:" CB_FleetPol SKIP(1)
                 "IS NOT IN-FORCE - Status:" B-POLCOM.Status_Code "as at:" STRING(B-POLCOM.Status_Date,"99/99/9999") SKIP(1)
             VIEW-AS ALERT-BOX WARNING.
         dFleetMaxInception = B-POLCOM.Status_Date - 1.
      END.
      FIND FIRST FLEETPOL WHERE FLEETPOL.Pol_SerNo = B-POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN DO:
         MESSAGE "Could Not Find the Master Fleet Record of" SKIP(1)
                 "Policy:" CB_FleetPol SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF FLEETPOL.SameCurrency THEN DO:
         ASSIGN LC_CurCode = B-POLCOM.Cur_Code.
         RUN lib\GetCYDes.p(LC_CurCode, no, OUTPUT LC_WORK).
         ASSIGN LC_CurCode:SCREEN-VALUE = LC_CurCode
                LC_CurDesc = ENTRY(1, LC_WORK)
                LC_CurDesc:SCREEN-VALUE = LC_CurDesc.
         DISABLE LC_CurCode WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ENABLE LC_CurCode WITH FRAME MAIN-FRAME.
      END.
      IF FLEETPOL.SameExpiry THEN DO:
         ASSIGN LD_Expiry = B-POLCOM.Expiry.
         DISPLAY LD_Expiry WITH FRAME MAIN-FRAME.
         DISABLE LD_Expiry WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ENABLE LD_Expiry WITH FRAME MAIN-FRAME.
      END.
      ASSIGN LL_Work = LC_ProtoTypes:ENABLE("Client Portfolio")
             LC_ProtoTypes = "1"
             LC_ProtoTypes:SCREEN-VALUE = "1"
             LL_Work = LC_ProtoTypes:ENABLE("Client Portfolio")
             LL_Work = LC_ProtoTypes:DISABLE("Prototypes").
      APPLY "VALUE-CHANGED" TO LC_ProtoTypes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_PortfolioSrc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_PortfolioSrc MAIN-WIN
ON VALUE-CHANGED OF CB_PortfolioSrc IN FRAME MAIN-FRAME /* Origin */
DO:
   ASSIGN CB_PortfolioSrc.
   ASSIGN LI_Work = INTEGER(ENTRY(1, CB_PortfolioSrc, "-"))
          cPortfolioSrc = ENTRY(LI_Work, cPortfolioSrcCodes).
   IF LI_Work = 1 THEN DO:
      ASSIGN cSrcPolicyNo = ""
             cSrcPolicyNo:VISIBLE = no.
   END.
   ELSE DO:
      DISPLAY cSrcPolicyNo WITH FRAME MAIN-FRAME.
      ENABLE  cSrcPolicyNo WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&Scoped-define SELF-NAME COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON ENTRY OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN Btn_CreateFrom:VISIBLE = no
          LI_ReferNo:VISIBLE     = no
          LI_PolSerNo:VISIBLE    = no
          LC_Notes:VISIBLE       = no
          B_Done:SENSITIVE       = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cSrcPolicyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cSrcPolicyNo MAIN-WIN
ON LEAVE OF cSrcPolicyNo IN FRAME MAIN-FRAME /*    Policy no */
DO:
   ASSIGN cSrcPolicyNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_CurCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CurCode MAIN-WIN
ON HELP OF LC_CurCode IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_CurDesc
  &SCOPED-DEFINE DISPLAY-MSG     no
  {incl\FldHelp.i "help\Cur_Code.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CurCode MAIN-WIN
ON LEAVE OF LC_CurCode IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_CurDesc
  &SCOPED-DEFINE DISPLAY-MSG     no
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetCYDes.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT LC_WORK).
   ASSIGN {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1, LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_CurDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CurDesc MAIN-WIN
ON LEAVE OF LC_CurDesc IN FRAME MAIN-FRAME
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Section Description is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_HolderName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_HolderName MAIN-WIN
ON LEAVE OF LC_HolderName IN FRAME MAIN-FRAME
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Section Description is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON ENTRY OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
   IF PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "PIN Status Must Be NORMAL."
         VIEW-AS ALERT-BOX WARNING.
   END.
   DISPLAY LL_BlackListed WITH FRAME MAIN-FRAME.
   IF LL_BlackListed THEN DO:
      MESSAGE "PIN:" TRIM(STRING(LI_PIN)) "-" LC_HolderName SKIP(1)
              "               IS BLACKLISTED" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF MAIN-BRW:VISIBLE THEN RUN HidePrototypes.
   IF PERSONS.Gender = "I" THEN
      ASSIGN LC_Prototypes               = "1"
             LC_Prototypes:SCREEN-VALUE  = "1"
             LC_Prototypes:SENSITIVE     = no
             LI_Proposal                 = 0
             LI_Proposal:SENSITIVE       = LL_OldSystem
             LL_ProposalSigned           = no
             LL_ProposalSigned:SENSITIVE = no
             LD_DownPayment              = 0
             LD_DownPayment:SENSITIVE    = no.
   ELSE
      ASSIGN LC_Prototypes:SENSITIVE     = yes
             LI_Proposal:SENSITIVE       = yes
             LL_ProposalSigned:SENSITIVE = yes
             LD_DownPayment:SENSITIVE    = NOT LL_Offer.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON HELP OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_ProductName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\PRODUCT.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  RUN OLProduct.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ProductName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ProductName MAIN-WIN
ON LEAVE OF LC_ProductName IN FRAME MAIN-FRAME
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Section Description is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Prototypes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Prototypes MAIN-WIN
ON ENTRY OF LC_Prototypes IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Descr:VISIBLE       = no
          Btn_CreateFrom:VISIBLE = no
          LI_ReferNo:VISIBLE     = no
          LI_PolSerNo:VISIBLE    = no
          LC_Notes:VISIBLE       = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Prototypes MAIN-WIN
ON VALUE-CHANGED OF LC_Prototypes IN FRAME MAIN-FRAME
DO:
    DEF VAR LC_LIST AS CHAR NO-UNDO.

   ASSIGN {&SELF-NAME}
          LI_PolSerNo = 0
          LI_ReferNo  = 0.

   IF LI_PIN = 0 AND LC_Product = "" THEN RETURN NO-APPLY.

   IF LC_Prototypes = "1" THEN DO:
      RUN HidePrototypes.
      ASSIGN B_Done:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN Btn_CreateFrom:VISIBLE = yes
             B_Done:SENSITIVE       = no
             LI_PolSerNo            = 0.
      IF LC_Prototypes = "2" THEN
         ASSIGN LC_Header   = (IF LL_FleetPolicy THEN " Fleet Policies" ELSE " Client Portfolio")
                LI_ProtoPIN = LI_PIN.
      ELSE
         ASSIGN LC_Header   = " Product's Prototypes"
                LI_ProtoPIN = 1.        /* Prototypes' PIN */
                
/*CREATE FROM SAME PORTFOLIO NOT ONLY FOR SAME PRODUCT , BUT FOR LIST OF PRODUCTS AS IN TABLE 
        _SAME_PORTFOLIO IN THE SYSTEM CODES. */
      
                
                
        FIND FIRST CODES WHERE CODES.TBL_NAME = "_SAME_PORTFOLIO" NO-LOCK NO-ERROR.
        IF AVAILABLE CODES THEN DO:
            FOR EACH CODES WHERE CODES.TBL_NAME  = "_SAME_PORTFOLIO"  NO-LOCK :
                IF LOOKUP(LC_Product,CODES.ENG_FULL) > 0 THEN DO:
                  ASSIGN LC_LIST          = CODES.ENG_FULL
                         LL_DIFFERENTPROD = TRUE  .
                  LEAVE.
                END.   
            END.
            IF LC_LIST = "" THEN LC_LIST = LC_PRODUCT.
        END.
        ELSE LC_LIST = LC_PRODUCT.
            
        

      IF LL_FleetPolicy THEN DO:
         OPEN QUERY MAIN-BRW 
              FOR EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                               /* AND POLCOM.Product = LC_Product */
                                AND LOOKUP(POLCOM.PRODUCT,LC_LIST) > 0 
                                AND POLCOM.Policy_No = iPolicyNo
                                AND POLCOM.PIN = LI_ProtoPIN NO-LOCK,
                  EACH CURRENCY OF POLCOM NO-LOCK.
      END.
      ELSE DO:
   


         OPEN QUERY MAIN-BRW 
              FOR EACH POLCOM WHERE POLCOM.PIN = LI_ProtoPIN
                                AND POLCOM.Rec_Type >= "0"
                                AND POLCOM.Rec_Type <= "1"
                                AND LOOKUP(POLCOM.Product,LC_LIST) > 0 NO-LOCK,
                  EACH CURRENCY OF POLCOM NO-LOCK.
      END.
      DISPLAY MAIN-BRW PROTO-RECT
              LC_Header
         WITH FRAME MAIN-FRAME.
      GET FIRST MAIN-BRW.
      IF AVAILABLE POLCOM THEN DO:
         REPOSITION MAIN-BRW TO RECID RECID(POLCOM) NO-ERROR.
         Btn_CreateFrom:SENSITIVE = yes.
         APPLY "VALUE-CHANGED" TO MAIN-BRW.
         APPLY "ENTRY" TO MAIN-BRW.
      END.
      ELSE DO:
         OPEN QUERY COVER-BRW
                FOR EACH POLATM WHERE POLATM.Pol_SerNo = ? NO-LOCK,
                    EACH COVERAGE OF POLATM NO-LOCK.      
         ASSIGN LC_Descr:VISIBLE         = no
                COVER-BRW:VISIBLE        = no
                Btn_CreateFrom:SENSITIVE = no.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_DownPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DownPayment MAIN-WIN
ON LEAVE OF LD_DownPayment IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Expiry
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Expiry MAIN-WIN
ON LEAVE OF LD_Expiry IN FRAME MAIN-FRAME /* Expiry */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR  THEN RETURN NO-APPLY.
   IF {&SELF-NAME} = ? OR
      {&SELF-NAME} <= LD_Inception THEN DO:
      MESSAGE "Invalid Expiry Date" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Inception
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Inception MAIN-WIN
ON LEAVE OF LD_Inception IN FRAME MAIN-FRAME /* Inception */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR  THEN RETURN NO-APPLY.
   IF {&SELF-NAME} < TODAY AND
      ((TODAY - {&SELF-NAME}) > LI_MaxDays) AND
      NOT LL_OldPolicy THEN DO:
      MESSAGE "Inception is Far Behind Today!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LD_Inception = ? THEN DO:
      MESSAGE "Invalid Inception Date!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF PRODUCT.Category = "M" THEN DO:        /* Marine */
      ASSIGN LD_Expiry              = ?
             LD_Expiry:SCREEN-VALUE = ""
             LD_Expiry:SENSITIVE    = no.
      IF PRODUCT.Open_Cover THEN DO:
         /* ASSIGN LD_Date = DATE(12,31, YEAR({&SELF-NAME})).  */
         ASSIGN LD_Date = {&SELF-NAME}.
         RUN lib\AddMth.p (INPUT-OUTPUT LD_Date, 12).
         ASSIGN LD_Expiry = LD_Date
                LD_Expiry:SCREEN-VALUE = STRING(LD_Date, "99/99/9999")
                LD_Expiry:SENSITIVE = yes
                LD_DownPayment = 0
                LD_DownPayment:SCREEN-VALUE = "0"
                LD_DownPayment:SENSITIVE = no.
      END.
   END.
   ELSE DO:
      ASSIGN LD_Expiry:SENSITIVE = (NOT LL_FleetMbr OR LI_FleetPIN = 1).
      IF LD_Expiry = ? THEN DO:
         ASSIGN LD_Date = {&SELF-NAME}.
         RUN lib\AddMth.p (INPUT-OUTPUT LD_Date, 12).
         ASSIGN LD_Expiry = LD_Date
                LD_Expiry:SCREEN-VALUE = STRING(LD_Date, "99/99/9999").
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON ENTRY OF LI_PIN IN FRAME MAIN-FRAME /* Policy Holder */
DO:
   IF MAIN-BRW:VISIBLE THEN RUN HidePrototypes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* Policy Holder */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_HolderName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE ADD-NEW       yes
  {incl\PINHelp.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
  &UNDEFINE      ADD-NEW
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* Policy Holder */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_HolderName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  ASSIGN LI_PIN.
  IF LI_PIN = 0 THEN DO:
     ASSIGN LC_HolderName:SCREEN-VALUE = "*** Invalid PIN ***".
  END.
  ASSIGN LL_Offer = (LI_PIN = LI_OfferPIN).
  FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN DO:
     ASSIGN LC_HolderName = "*** PIN NOT FOUND ***"
            LC_Gender     = "*** Unknown ***".
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ELSE DO:
     ASSIGN LC_HolderName = {incl\FullName.i}. 
                   /*+ (IF PERSONS.Gender = "F" AND PERSONS.Maiden <> ""
                THEN " (" + PERSONS.Maiden + ")" ELSE "").  */
     RUN lib\GetFull.p ("Entity Type", PERSONS.Gender, GC_APPLANG, no,
                        OUTPUT LC_Gender).
     IF RETURN-VALUE = "ERROR" THEN DO:
        ASSIGN LC_Gender = "*** Unknown ***".
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
  END.
  
  IF PERSONS.Gender = "I" AND
     PERSONS.PIN <> GI_CoPIN THEN
     ASSIGN LC_Prototypes               = "1"
            LC_Prototypes:SCREEN-VALUE  = "1"
            LC_Prototypes:SENSITIVE     = no
            LI_Proposal                 = 0
            LI_Proposal:SENSITIVE       = LL_OldSystem
            LL_ProposalSigned           = no
            LL_ProposalSigned:SENSITIVE = no
            LD_DownPayment              = 0
            LD_DownPayment:SENSITIVE    = no.
  ELSE
     ASSIGN LC_Prototypes:SENSITIVE     = yes
            LI_Proposal:SENSITIVE       = yes
            LL_ProposalSigned:SENSITIVE = yes
            LD_DownPayment:SENSITIVE    = NOT LL_Offer.

  DISPLAY LC_HolderName
          LC_Gender
          LI_Proposal
          LL_ProposalSigned
     WITH FRAME MAIN-FRAME.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "PIN Status Must Be NORMAL."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  RUN lib\GetParam.p ("_SYSTEM.INI", "_PARALLEL-RUN", OUTPUT LC_Work).
 /* IF (LC_Work = "yes") AND GC_CODIR = "SNA" AND LI_PIN > 999999 THEN DO:
     MESSAGE "ATTENTION!!! I Think this PIN Is not suitable for IMS 1." 
             VIEW-AS ALERT-BOX.
  END. */
  RUN lib\CheckBList.p (LI_PIN, "A", OUTPUT LL_BlackListed).
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Proposal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Proposal MAIN-WIN
ON LEAVE OF LI_Proposal IN FRAME MAIN-FRAME
DO:
  ASSIGN LC_Product
         {&SELF-NAME}
         LI_NewSerNo = 0.
  IF LI_Proposal = 0 THEN DO:
     ASSIGN LL_OldPolicy = no
            LL_OldPolicy:VISIBLE = no.
     RETURN.
  END.
  IF LI_Proposal > 90000000  THEN DO:
     MESSAGE "Invalid Proposal No."
        VIEW-AS ALERT-BOX ERROR.
  END.
  FIND MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type   = "0"
                     AND MAIN-BUFFER.Product    = LC_Product 
                     AND MAIN-BUFFER.Policy_No  = LI_Proposal
                     AND MAIN-BUFFER.Policy_Seq = 0 NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER THEN DO:
     IF MAIN-BUFFER.Status_Code <> "" THEN DO:
        RUN AppMsg IN DQ-LIB1 ("GN0201", "E", OUTPUT LC_WORK).
        RETURN NO-APPLY.
     END.
     ASSIGN LI_NewSerNo = MAIN-BUFFER.Pol_SerNo.
  END.
  IF LL_OldSystem THEN
     ASSIGN LL_OldPolicy:VISIBLE = yes
            LL_OldPolicy:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_BlackListed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BlackListed MAIN-WIN
ON VALUE-CHANGED OF LL_BlackListed IN FRAME MAIN-FRAME /* BlackListed */
DO:
   {incl\NoCHgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CompulsoryPackage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CompulsoryPackage MAIN-WIN
ON VALUE-CHANGED OF LL_CompulsoryPackage IN FRAME MAIN-FRAME /* Compulsory */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FleetPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FleetPolicy MAIN-WIN
ON VALUE-CHANGED OF LL_FleetPolicy IN FRAME MAIN-FRAME /* Fleet Policy */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_OldPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_OldPolicy MAIN-WIN
ON VALUE-CHANGED OF LL_OldPolicy IN FRAME MAIN-FRAME /* Entering an Old System Policy */
DO:
   IF LL_FleetPolicy THEN DO:
      MESSAGE "Option is Not Applicable for Fleet Policies!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      {incl\NoChgTB.i}
   END.
   ELSE DO:
      ASSIGN LL_OldPolicy.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Package
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Package MAIN-WIN
ON VALUE-CHANGED OF LL_Package IN FRAME MAIN-FRAME /* Package */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN Btn_CreateFrom:VISIBLE = yes
          LI_ReferNo:VISIBLE     = yes
          LI_PolSerNo:VISIBLE    = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Btn_CreateFrom:SENSITIVE
      THEN APPLY "CHOOSE" TO Btn_CreateFrom.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Done:SENSITIVE = (LI_PolSerNo <> 0).
   IF AVAILABLE POLCOM THEN DO:
      IF LC_Prototypes = "2" THEN DO:
         RUN lib\GetFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, 
                            OUTPUT LC_Descr).
         ASSIGN LC_Descr:LABEL   = "Status"
                LI_Insured       = POLCOM.InsPIN
                LI_ReferNo:LABEL = (IF POLCOM.Rec_Type = "0" 
                                       THEN "Proposal No"
                                       ELSE "Policy No").
      END.
      ELSE DO:
         ASSIGN LC_Descr:LABEL   = "Description"
                LI_ReferNo:LABEL = "Proposal No"
                LI_Insured       = LI_PIN.

         FIND CODES WHERE CODES.Tbl_Name = "_PROTOTYPES"
                      AND CODES.Code     = LC_Product + "-" +
                                           STRING(POLCOM.Pol_SerNo, "999999999")
                       NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CODES THEN
            ASSIGN LC_Descr = "** Prototype Description Not Found **".
         ELSE
            ASSIGN LC_Descr = CODES.Eng_Full.
      END.
      OPEN QUERY COVER-BRW
             FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND POLATM.SMA_No    = 1 NO-LOCK,
                 EACH COVERAGE OF POLATM NO-LOCK.

      IF LC_CurCode <> POLCOM.Cur_Code  AND  NOT LL_DIFFERENTPROD THEN
         ASSIGN LC_Notes                 = " Attention: C/Y is Different."
                LC_Notes:VISIBLE         = yes
                LC_Notes:SCREEN-VALUE    = LC_Notes
                Btn_CreateFrom:SENSITIVE = no.
      ELSE
         ASSIGN LC_Notes                 = ""
                LC_Notes:VISIBLE         = no
                Btn_CreateFrom:SENSITIVE = yes.

      DISPLAY LC_Descr
              LI_ReferNo
              LI_PolSerNo
              COVER-BRW
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      OPEN QUERY COVER-BRW
             FOR EACH POLATM WHERE POLATM.Pol_SerNo = ? 
                               AND POLATM.SMA_No    = 1 NO-LOCK,
                 EACH COVERAGE OF POLATM NO-LOCK.      
      ASSIGN LC_Descr:VISIBLE  = no
             COVER-BRW:VISIBLE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DeleteProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DeleteProduct MAIN-WIN
ON CHOOSE OF MENU-ITEM m_DeleteProduct /* Delete Product */
DO:
   RUN OnDeletePackage.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_RestorePackage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_RestorePackage MAIN-WIN
ON CHOOSE OF MENU-ITEM m_RestorePackage /* Restore Package */
DO:
   RUN RestorePackage.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Package
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Package MAIN-WIN
ON DELETE-CHARACTER OF SEL-Package IN FRAME MAIN-FRAME
DO:
   RUN OnDeletePackage.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Package MAIN-WIN
ON ENTRY OF SEL-Package IN FRAME MAIN-FRAME
DO:
   DISPLAY PACKAGE-NOTES WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Package MAIN-WIN
ON VALUE-CHANGED OF SEL-Package IN FRAME MAIN-FRAME
DO:
   RUN OVC-Package.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN lib\GetParam.p ("_SYSTEM.INI", "INCEPTION-BACK-DATE", OUTPUT LC_Work ).
  IF RETURN-VALUE = "ERROR" THEN ASSIGN LI_MaxDays = 365.
                            ELSE ASSIGN LI_MaxDays = INTEGER(LC_WORK).

{incl\TM-MainX.i}

  &IF DEFINED(UIB_is_Running) NE 0 &THEN
      MESSAGE PI_PolSerNo SKIP
              PL_Cancel.
  &ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateFrom MAIN-WIN 
PROCEDURE CreateFrom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
SUB-TRANS:
DO TRANSACTION
   ON ERROR UNDO SUB-TRANS, RETURN "ERROR"
   ON QUIT  UNDO SUB-TRANS, RETURN "ERROR"
   ON STOP  UNDO SUB-TRANS, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
      
      FIND POLCOM WHERE POLCOM.Pol_SerNo = LI_PolSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Could't find Record - Possibly someone Deleted it!"
            VIEW-AS ALERT-BOX ERROR.
         UNDO SUB-TRANS, RETURN "ERROR".
      END.
      /*RUN insur\PrpCopy.p (BUFFER POLCOM, LI_Proposal, 
                           INPUT-OUTPUT LI_NewSerNo).*/
      RUN insur\PrpCopy.p (BUFFER POLCOM, LI_Proposal, LC_Product,INPUT-OUTPUT LI_NewSerNo).

      IF RETURN-VALUE = "ERROR" THEN UNDO SUB-TRANS, RETURN "ERROR".

      ASSIGN PI_PolSerNo = LI_NewSerNo.
      FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo 
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Could't find Newly Created Record!"
            VIEW-AS ALERT-BOX ERROR.
         UNDO SUB-TRANS, RETURN "ERROR".
      END.

      IF LR_POLCOM-REC <> ? THEN DO:        /* Release Last Record */
         FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = LR_POLCOM-REC NO-LOCK NO-ERROR.
      END.

      ASSIGN POLCOM.PIN            = LI_PIN 
             POLCOM.Str_No         = (IF LL_OldPolicy THEN 1 ELSE PRODUCT.Prod_Str)
             POLCOM.Cur_Code       = LC_CurCode
             POLCOM.PropSigned     = LL_ProposalSigned
             POLCOM.Src_of_Bus     = "0"               /* Direct Business */
             POLCOM.AB_Ref         = ""
             POLCOM.AB_Share       = 0
             POLCOM.InsPIN         = LI_Insured
             POLCOM.PolicySigned   = no
             POLCOM.Inception      = LD_Inception
             POLCOM.FirstInception = LD_Inception
             POLCOM.Expiry         = LD_Expiry
             POLCOM.Next_Premium   = LD_Expiry
             POLCOM.Und_Yr         = (IF LL_OldPolicy THEN YEAR(LD_Inception) ELSE YEAR(TODAY))
             POLCOM.ChargesPct     = PRODSTR.Charges_Pct
             POLCOM.Issued         = ?
             POLCOM.User_No        = GI_UserNo             
             POLCOM.Change_Date    = ?
             POLCOM.EndInception   = ?
             POLCOM.Endors_No      = 0
             POLCOM.UWReq          = ","
             POLCOM.OldSystem      = no
             POLCOM.Status_Code    = "0"
             POLCOM.Status_Date    = TODAY
             POLCOM.UWLevel        = 0
             POLCOM.OtherData = STRING(TODAY,"99/99/9999") + "," +
                                STRING(TIME,"HH:MM") + "," +
                                GC_Agency + "," +
                                TRIM(STRING(GI_UserNo)) + "," +
                                ",,,,,".
             
      IF LC_Prototypes = "3" THEN DO:           /* Prototype */
         ASSIGN 
             POLCOM.Lang           = (IF PRODUCT.ALPRODUCT THEN "2" ELSE PERSONS.Cor_Lang)
             POLCOM.IntrodAgt      = ""
             POLCOM.Pay_Mode       = "C"               /* Assume Cash */
             POLCOM.Who_Pays       = "C"               /* Assume Client */
             POLCOM.Acc_PIN        = LI_PIN 
             POLCOM.Disc_Type      = "0"
             POLCOM.DiscAmt        = 0
             POLCOM.Disc_Pct       = 0
             POLCOM.Spc_Com        = no
             POLCOM.UW_Eval        = 5                 /* Assume Very Good */
             POLCOM.PolicyName     = LC_Title + " " + LC_HolderName.
      END.

      /* Check Policy Coverages with Template and R/I Path(s) */
      FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo:
          FIND PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                          AND PRODTMPL.Str_No  = POLCOM.Str_No
                          AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PRODTMPL THEN DO:
             /* Case when Coverage is No More part of the Current Template */
             DELETE POLATM.
             ASSIGN POLCOM.Nbr_Covers = POLCOM.Nbr_Covers - 1.
             NEXT.
          END.
          
          /* Check if Coverage Class_Code is the same as the Current Product 
             Template, Otherwise Consider the Current Class_Code */
          IF POLATM.Class_Code <> PRODTMPL.Class_Code THEN 
             ASSIGN POLATM.Class_Code = PRODTMPL.Class_Code.
          RUN insur\GetRISeq.p (PRODTMPL.Class_Code, TODAY, POLCOM.Und_Yr, OUTPUT LI_PathSeq).
          IF RETURN-VALUE = "ERROR" THEN DO:
             LC_Msg = "*** NEW BUS. ERROR - NO R/I PATH Found for CoB [" + PRODTMPL.Class_Code + 
                      "] - PIN: " + TRIM(String(LI_PIN,">>>>>>>9")) + " Proposal: " + LC_Product +
                      "/" + TRIM(STRING(LI_Proposal,">>>>>>>>")) + " ***".
             RUN SysLog IN DQ-LIB1 (LC_Msg).
             MESSAGE "No R/I Path was Found for Class [" + PRODTMPL.Class_Code + "]" SKIP(1)
                     "Cannot Proceed - Check with Products Administrator."
                VIEW-AS ALERT-BOX ERROR.
             ASSIGN POLATM.Path_Seq = 0.
             IF NOT GL_Develop THEN UNDO SUB-TRANS, RETURN "ERROR".
          END.
          ASSIGN POLATM.Path_Seq = LI_PathSeq.
      END.

      /* Check to Include Main Cover(s) if Not Created */
      FOR EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                          AND PRODTMPL.Str_No  = POLCOM.Str_No
                          AND PRODTMPL.Main_Cover NO-LOCK:
          FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                        AND POLATM.SMA_No    = 1
                        AND POLATM.Cover     = PRODTMPL.Cover NO-LOCK NO-ERROR.
          IF NOT AVAILABLE POLATM THEN DO:
             RUN insur\GetRISeq.p (PRODTMPL.Class_Code, TODAY, POLCOM.Und_Yr, OUTPUT LI_PathSeq).
             IF RETURN-VALUE = "ERROR" THEN DO:
                LC_Msg = "*** NEW BUS. ERROR - NO R/I PATH Found for CoB [" + PRODTMPL.Class_Code + 
                         "] - PIN: " + TRIM(String(LI_PIN,">>>>>>>9")) + " Proposal: " + LC_Product +
                         "/" + TRIM(STRING(LI_Proposal,">>>>>>>>")) + " ***".
                RUN SysLog IN DQ-LIB1 (LC_Msg).
                MESSAGE "No R/I Path was Found for Class [" + PRODTMPL.Class_Code + "]" SKIP(1)
                        "Cannot Proceed - Check with Products Administrator."
                   VIEW-AS ALERT-BOX ERROR.
                IF NOT GL_Develop THEN
                   UNDO SUB-TRANS, RETURN "ERROR".          
             END.
             CREATE POLATM.
             ASSIGN POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
                    POLATM.Cover      = PRODTMPL.Cover
                    POLATM.SMA_No     = 1
                    POLATM.Class_Code = PRODTMPL.Class_Code
                    POLATM.Path_Seq   = LI_PathSeq.
             /* Create POLSPCL with Cover Based  PRODSPCL.IncludeRef = "2" */
             FOR EACH PRODSPCL WHERE PRODSPCL.Product = POLCOM.Product 
                                 AND PRODSPCL.IncludeRef = "2"  /* Cover Based */
                                 AND LOOKUP(POLATM.Cover, PRODSPCL.CoversList) > 0 
                                  NO-LOCK
                 BREAK BY PRODSPCL.RecType:
                 IF FIRST-OF (PRODSPCL.RecType) THEN DO:
                    LC_WORK = "".
                 END.
                 LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
                 IF LAST-OF (PRODSPCL.RecType) THEN DO:
                    CREATE POLSPCL.
                    ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                           POLSPCL.RecType     = PRODSPCL.RecType
                           POLSPCL.RecNo       = 1
                           POLSPCL.UserDefined = no
                           POLSPCL.Details     = SUBSTR(LC_WORK,2).
                 END.
             END.
          END.
      END.
      
      /* Check Policy Components */
      FOR EACH PRODSPCL WHERE PRODSPCL.Product = POLCOM.Product 
                          AND PRODSPCL.IncludeRef = "1" NO-LOCK
          BREAK BY PRODSPCL.RecType:
          IF FIRST-OF (PRODSPCL.RecType) THEN DO:
             LC_WORK = "".
          END.
          LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
          IF LAST-OF (PRODSPCL.RecType) THEN DO:
             FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                            AND POLSPCL.RecType     = PRODSPCL.RecType
                            AND POLSPCL.RecNo       = 1 
                          EXCLUSIVE-LOCK NO-ERROR.
             IF NOT AVAILABLE POLSPCL THEN DO:
                CREATE POLSPCL.
                ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                       POLSPCL.RecType     = PRODSPCL.RecType
                       POLSPCL.RecNo       = 1
                       POLSPCL.UserDefined = no.
             END.
             ASSIGN POLSPCL.Details = SUBSTR(LC_WORK,2).
          END.
      END.
      
      /* Create Beneficiary Clause if Required and Does not exist */
      IF PRODUCT.Beneficiary THEN DO:
         FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                        AND POLSPCL.RecType     = "8"
                        AND POLSPCL.RecNo       = 1 NO-LOCK NO-ERROR.
         IF NOT AVAILABLE POLSPCL THEN DO:
            CREATE POLSPCL.
            ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                   POLSPCL.RecType     = "8"
                   POLSPCL.RecNo       = 1
                   POLSPCL.UserDefined = yes
                   POLSPCL.Details     = "".
         END.
      END.
      ELSE DO:
         FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                        AND POLSPCL.RecType     = "8"
                        AND POLSPCL.RecNo       = 1 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE POLSPCL THEN DO:
            DELETE POLSPCL.
         END.
      END.
      IF LL_OldPolicy THEN
         RUN FlagOldPolicy.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePorfolioSource MAIN-WIN 
PROCEDURE CreatePorfolioSource :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CREATE POLPORTF.
   ASSIGN POLPORTF.Product = "0" + POLCOM.Product
          POLPORTF.Policy_No = POLCOM.Pol_SerNo
          POLPORTF.PolicySource = cPortfolioSrc.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateProposal MAIN-WIN 
PROCEDURE CreateProposal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_GenProp  AS INT  NO-UNDO.
DEF VAR LI_LastProp AS INT  NO-UNDO.
DEF VAR LC_Prod AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR LIR AS INT INIT 0 NO-UNDO.


ASSIGN LR_POLCOM-REC = ?
       LI_GenProp  = 80000000 + (INTEGER(GC_Station) * 1000)
       LI_LastProp = 80000000 + (INTEGER(GC_Station) * 1000) + 999
       LC_DefLang  = PERSONS.Cor_Lang.
RUN GetDefaultLang.
ASSIGN LC_DefLang  = (IF PRODUCT.ALPRODUCT THEN "2" ELSE LC_DefLang).
MAIN-TRANS:
DO TRANSACTION
   ON ERROR UNDO MAIN-TRANS, RETURN "ERROR"
   ON QUIT  UNDO MAIN-TRANS, RETURN "ERROR"
   ON STOP  UNDO MAIN-TRANS, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   IF LI_Proposal = 0  THEN DO:                    /* Generate Proposal# */
      FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type  = "0"
                              AND MAIN-BUFFER.Product   = LC_Product
                              AND MAIN-BUFFER.Policy_No < LI_LastProp 
                               NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         ASSIGN LI_Proposal = LI_GenProp + 1.
      END.
      ELSE DO:
         ASSIGN LR_POLCOM-REC = RECID(MAIN-BUFFER)
                LI_Proposal   = (IF MAIN-BUFFER.Policy_No > LI_GenProp
                                    THEN MAIN-BUFFER.Policy_No + 1
                                    ELSE (LI_GenProp + 1)).
      END.
      DISPLAY LI_Proposal
         WITH FRAME MAIN-FRAME.
   END.

   IF LC_Prototypes <> "1" THEN DO:                 /* COPYING PROPOSAL */
      RUN CreateFrom.
      IF RETURN-VALUE <> "" THEN 
         UNDO MAIN-TRANS, RETURN "ERROR".
   END.
   ELSE DO:                          /* CREATING BLANK PROPOSAL */
      IF LI_NewSerNo = 0 THEN DO:
         FIND LAST MAIN-BUFFER USE-INDEX POLSERNO NO-LOCK NO-ERROR.
         IF NOT AVAILABLE MAIN-BUFFER THEN
            ASSIGN PI_PolSerNo  = 1.
         ELSE
            ASSIGN PI_PolSerNo  = MAIN-BUFFER.Pol_SerNo + 1.
         CREATE POLCOM.
      END.
      ELSE DO:
         ASSIGN PI_PolSerNo = LI_NewSerNo.
         FIND POLCOM WHERE POLCOM.Pol_SerNo = LI_NewSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE POLCOM THEN DO:
            IF LD_DownPayment > 0 THEN DO:
               MESSAGE "Proposal Record is Locked by another User" SKIP
                       "       Please try sometimes later."
                  VIEW-AS ALERT-BOX INFORMATION.
               UNDO MAIN-TRANS, RETURN "ERROR".
            END.
            ELSE DO:
               CREATE POLCOM.
            END.
         END.
         ELSE DO:           /* POLCOM Found then Update UNPAID,ARRHES and CFLOWTRN */
            FIND UNPAID WHERE UNPAID.ReferCode = "PAR#" 
                          AND UNPAID.ReferNo   = POLCOM.Pol_SerNo 
                        EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE UNPAID THEN DO:
               MESSAGE "Down Payment Unpaid Record is Locked by" SKIP
                       "another user, Please try sometimes later."
                  VIEW-AS ALERT-BOX INFORMATION.
               UNDO MAIN-TRANS, RETURN "ERROR".
            END.
            ASSIGN UNPAID.PIN = LI_PIN.
            FOR EACH ARRHES WHERE ARRHES.Status_Code = "U"
                     AND ARRHES.Product     = LC_Product
                     AND ARRHES.Proposal    = LI_Proposal,
                EACH CFLOWTRN WHERE CFLOWTRN.CFYear  = ARRHES.CFYear 
                                AND CFLOWTRN.CFDocNo = ARRHES.CFDocNo:
                /* MESSAGE "A-Prod:" ARRHES.Product  SKIP
                        "A-Prop:" ARRHES.Proposal SKIP
                        "CF-Trn:" CFLOWTRN.CFYear SKIP
                        "CF-Trn:" CFLOWTRN.CFDocNo. */
                ASSIGN ARRHES.PIN   = LI_PIN
                       CFLOWTRN.PIN = (IF CFLOWTRN.PIN = 0 THEN LI_PIN ELSE CFLOWTRN.PIN).
            END.
         END.
      END.
      /*
      ASSIGN POLCOM.Pol_SerNo      = PI_PolSerNo NO-ERROR.
      IF ERROR-STATUS:ERROR OR POLCOM.Pol_SerNo < 0 THEN DO:
          ASSIGN LIR = LIR + 1. 
          UNDO MAIN-TRANS, RETRY MAIN-TRANS.
      END.
      */
      ASSIGN POLCOM.Rec_Type       = "0" 
             POLCOM.Product        = LC_Product
             POLCOM.Policy_No      = LI_Proposal
             POLCOM.Proposal       = LI_Proposal
             POLCOM.Pol_SerNo      = PI_PolSerNo
             POLCOM.Policy_Seq     = 0
             POLCOM.PIN            = LI_PIN
             POLCOM.PolicyName     = LC_Title + " " + LC_HolderName
             POLCOM.AgencyNo       = INTEGER(GC_Agency).
      
      IF LR_POLCOM-REC <> ? THEN DO:        /* Release Last Record */
         FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = LR_POLCOM-REC NO-LOCK NO-ERROR.
      END.
      
      ASSIGN POLCOM.Str_No = (IF LL_OldPolicy THEN 1 ELSE PRODUCT.Prod_Str)
             POLCOM.Cur_Code = LC_CurCode
             POLCOM.PropSigned = LL_ProposalSigned
             POLCOM.Src_of_Bus = "0" /* Direct Business */
             POLCOM.AB_Ref = ""  POLCOM.AB_Share = 0
             POLCOM.InsPIN = LI_PIN /* Assume P/Holder */
             POLCOM.PolicySigned = no
             POLCOM.Nbr_Risks = 1
             POLCOM.Nbr_Copies = 2
             POLCOM.Pay_Frq = "Y" /* Assume Yearly */
             POLCOM.FirstInception = LD_Inception 
             POLCOM.Inception = LD_Inception  POLCOM.Expiry = LD_Expiry
             POLCOM.Next_Premium = LD_Expiry
             POLCOM.Und_Yr = (IF LL_OldPolicy THEN YEAR(LD_Inception) ELSE YEAR(TODAY))
             POLCOM.ChargesPct = PRODSTR.Charges_Pct
             POLCOM.UW_Eval = 5 /* Assume Very Good */
             POLCOM.Issued = ?  POLCOM.Change_Date = ?  POLCOM.EndInception = ?
             POLCOM.Endors_No = 0  POLCOM.UWReq = ","  POLCOM.Lang = LC_DefLang
             POLCOM.IntrodAgt = ""  POLCOM.User_No = GI_UserNo
             POLCOM.Pay_Mode = "C" /* Assume Cash */
             POLCOM.Who_Pays = "C" /* Assume Client */
             POLCOM.Acc_PIN = LI_PIN 
             POLCOM.Disc_Type = "0"  POLCOM.DiscAmt = 0  POLCOM.Disc_Pct = 0
             POLCOM.Spc_Com = no  POLCOM.UWLevel = 0
             POLCOM.Status_Code = "0"  POLCOM.Status_Date = TODAY
             POLCOM.OtherData = STRING(TODAY,"99/99/9999") + "," +
                                STRING(TIME,"HH:MM") + "," +
                                GC_Agency + "," +
                                TRIM(STRING(GI_UserNo)) + "," +
                                ",,,,,".
      IF PERSONS.Gender = "I" AND
         PERSONS.PIN <> GI_CoPIN THEN DO:
         ASSIGN POLCOM.Src_of_Bus = "1" /* Accepted Business */
                POLCOM.PropSigned = yes
                POLCOM.Agt_Code = AGENTS.Agt_Code
                POLCOM.Agt_Area = AGENTS.Agt_Area 
                POLCOM.Agt_Type = AGENTS.Agt_Type
                POLCOM.IntrodAgt = ""
                POLCOM.Col_Code = "$DIR" /* Direct */
                POLCOM.InsPIN = 0
                POLCOM.Pay_Frq = (IF PRODUCT.WholePeriod THEN "S" ELSE "Y")    /* Assume Yearly */
                POLCOM.Pay_Mode = "A" /* in A/c */
                POLCOM.Who_Pays = "C" /* Client */
                POLCOM.Spc_Com = yes 
                POLCOM.Acc_PIN = LI_PIN   POLCOM.Acc_PIN_Seq = 0
                POLCOM.Adr_Seq = PERSONS.Col_Adr
                POLCOM.ChargesPct = 0.
      END.

      IF LL_Package THEN DO:
         CREATE PACKAGES.
         ASSIGN PACKAGES.Rec_Type = "0"
                PACKAGES.Product = POLCOM.Product
                PACKAGES.Policy_No = POLCOM.Policy_No
                PACKAGES.MainPolicyNo = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No))
                PACKAGES.MainFlag = "0".
         DO i = 1 TO NUM-ENTRIES(cPackageList, "+"):
            LC_Prod = TRIM(ENTRY(i, cPackageList, "+")).
            FIND B-PRODUCT WHERE B-PRODUCT.Product = LC_Prod NO-LOCK NO-ERROR.
            IF NOT AVAILABLE B-PRODUCT THEN DO:
               MESSAGE "Could Not Find Product:" LC_Prod SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               UNDO MAIN-TRANS, RETURN "ERROR".
            END.
            CREATE B-POLCOM.
            BUFFER-COPY   POLCOM
                     TO B-POLCOM
                 ASSIGN B-POLCOM.Product = LC_Prod  
                        B-POLCOM.Str_No = B-PRODUCT.Prod_Str
                        B-POLCOM.Pol_SerNo = - ((GI_UserNo * 10000) + INTEGER(GC_Station)).
            GET-NEWSERNO:
            REPEAT:
               FIND LAST MAIN-BUFFER USE-INDEX POLSERNO NO-LOCK NO-ERROR.
               LI_NewSerNo = MAIN-BUFFER.Pol_SerNo + 1.
               ASSIGN B-POLCOM.Pol_SerNo = LI_NewSerNo NO-ERROR.
               IF NOT ERROR-STATUS:ERROR AND
                  LI_NewSerNo > 0 THEN LEAVE GET-NEWSERNO.
            END.
            CREATE PACKAGES.
            ASSIGN PACKAGES.Rec_Type = "0"
                   PACKAGES.Product = B-POLCOM.Product
                   PACKAGES.Policy_No = B-POLCOM.Policy_No
                   PACKAGES.MainPolicyNo = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No))
                   PACKAGES.MainFlag = "1".
         END.
      END.
      
      IF cPortfolioSrc <> "" THEN DO:
         RUN CreatePorfolioSource.
      END.

      /* Create POLATM MAIN-Covers */
      CREATE-COVERS:
      FOR EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                          AND PRODTMPL.Str_No  = POLCOM.Str_No
                          AND PRODTMPL.Main_Cover NO-LOCK:
          IF LL_OldPolicy THEN 
             RUN insur\GetRISeq.p (PRODTMPL.Class_Code, ?, POLCOM.Und_Yr, OUTPUT LI_PathSeq).
          ELSE RUN insur\GetRISeq.p (PRODTMPL.Class_Code, TODAY, POLCOM.Und_Yr, OUTPUT LI_PathSeq).

          IF RETURN-VALUE = "ERROR" THEN DO:
             LC_Msg = "*** NEW BUS. ERROR - NO R/I PATH Found for CoB [" + PRODTMPL.Class_Code + 
                      "] - PIN: " + TRIM(String(LI_PIN,">>>>>>>9")) + " Proposal: " + LC_Product +
                      "/" + TRIM(STRING(LI_Proposal,">>>>>>>>")) + " ***".
             RUN SysLog IN DQ-LIB1 (LC_Msg).
             MESSAGE "No R/I Path was Found for Class [" + PRODTMPL.Class_Code + "]" SKIP(1)
                     "Cannot Proceed - Check with Products Administrator." SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             IF NOT GL_Develop THEN 
                UNDO MAIN-TRANS, RETURN "ERROR".          
          END.
          CREATE POLATM.
          ASSIGN POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
                 POLATM.Cover      = PRODTMPL.Cover
                 POLATM.SMA_No     = 1
                 POLATM.Class_Code = PRODTMPL.Class_Code
                 POLATM.Path_Seq   = LI_PathSeq.
          /* Create POLSPCL with Cover Based  PRODSPCL.IncludeRef = "2" */
          FOR EACH PRODSPCL WHERE PRODSPCL.Product = POLCOM.Product 
                              AND PRODSPCL.IncludeRef = "2"  /* Cover Based */
                              AND LOOKUP(POLATM.Cover, PRODSPCL.CoversList) > 0 
                               NO-LOCK
              BREAK BY PRODSPCL.RecType:
              IF FIRST-OF (PRODSPCL.RecType) THEN DO:
                 LC_WORK = "".
              END.
              LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
              IF LAST-OF (PRODSPCL.RecType) THEN DO:
                 CREATE POLSPCL.
                 ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                        POLSPCL.RecType     = PRODSPCL.RecType
                        POLSPCL.RecNo       = 1
                        POLSPCL.UserDefined = no
                        POLSPCL.Details     = SUBSTR(LC_WORK,2).
              END.
          END.
      END.
      
      /* Create POLSPCL with Allways Include */
      FOR EACH PRODSPCL WHERE PRODSPCL.Product = POLCOM.Product 
                          AND PRODSPCL.IncludeRef = "1" NO-LOCK
          BREAK BY PRODSPCL.RecType:
          IF FIRST-OF (PRODSPCL.RecType) THEN DO:
             LC_WORK = "".
          END.
          LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
          IF LAST-OF (PRODSPCL.RecType) THEN DO:
             FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                            AND POLSPCL.RecType     = PRODSPCL.RecType
                            AND POLSPCL.RecNo       = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE POLSPCL THEN DO:
                CREATE POLSPCL.
                ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                       POLSPCL.RecType     = PRODSPCL.RecType
                       POLSPCL.RecNo       = 1
                       POLSPCL.UserDefined = no
                       POLSPCL.Details     = "".
             END.
             ASSIGN POLSPCL.Details = (IF POLSPCL.Details <> "" THEN "," ELSE "") +
                                      SUBSTR(LC_WORK,2).
          END.
      END.

      /* Create Beneficiary Clause if Required */
      IF PRODUCT.Beneficiary THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                POLSPCL.RecType     = "8"
                POLSPCL.RecNo       = 1
                POLSPCL.UserDefined = yes
                POLSPCL.Details     = "".
      END.
      IF LL_OldPolicy THEN DO:
         ASSIGN POLCOM.OldSystem = yes.
         RUN FlagOldPolicy.
      END.
   END.
   {insur\GetRound.i POLCOM.Cur_Code POLCOM.RoundTo}

   IF LL_FleetPolicy THEN DO:
      IF SUBSTR(CB_FleetPol,1,3) = " <<" THEN DO:
         RUN NewFleetPolicy.
         IF RETURN-VALUE <> "" THEN UNDO MAIN-TRANS, RETURN "ERROR".
      END.
      ELSE DO:
         RUN SetFleetPolicy.
         IF RETURN-VALUE <> "" THEN UNDO MAIN-TRANS, RETURN "ERROR".
      END.
   END.

   IF Polcom.Pol_Serno < 0 THEN DO:
       MESSAGE "An Error Occured While Creating Proposal" SKIP 
               "Negative PolSerno !" SKIP
               "Please Contact your Administrator."
           VIEW-AS ALERT-BOX ERROR.
       UNDO MAIN-TRANS, RETURN "ERROR".
   END.

   ASSIGN PL_Cancel = no.
   IF LC_AccLog <> "" THEN DO:
      RUN SysLog IN DQ-LIB1 (LC_AccLog).
      RUN DBSysLog IN DQ-LIB1 ("U/w", "AccViolation", 51, LC_AccLog).
   END.

   
END.  /* TRANSACTION */
RETURN "".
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
  DISPLAY LI_PIN LC_Product LI_Proposal LC_CurCode LD_DownPayment LD_Inception 
          LD_Expiry LL_ProposalSigned LC_Prototypes LL_BlackListed LC_HolderName 
          LC_Gender LC_ProductName LC_CurDesc cAgencyNo 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE LC_Product LI_Proposal LC_CurCode LD_DownPayment LD_Inception 
         LD_Expiry LL_ProposalSigned MAIN-BRW Btn_CreateFrom COVER-BRW B_Done 
         B_Cancel LL_BlackListed RECT-71 RECT-72 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlagOldPolicy MAIN-WIN 
PROCEDURE FlagOldPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   CREATE POLSPCL.
   ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
          POLSPCL.RecType     = "X"
          POLSPCL.RecNo       = 1
          POLSPCL.UserDefined = yes
          POLSPCL.Details     = "OLD-POLICY#" + TRIM(STRING(LI_Proposal,">>>>>>>9")).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDefaultLang MAIN-WIN 
PROCEDURE GetDefaultLang :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CODES WHERE CODES.Tbl_Name = "_" + GC_CoDir + "-DEFAULT"
                AND CODES.Code = "PROD-LANG" NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      IF LOOKUP(LC_Product, CODES.Eng_Full) > 0 THEN
         LC_DefLang = CODES.Eng_Short.
      ELSE
         IF LOOKUP(LC_Product, CODES.Frn_Full) > 0 THEN
            LC_DefLang = CODES.Frn_Short.
         ELSE
            IF LOOKUP(LC_Product, CODES.Arb_Full) > 0 THEN
               LC_DefLang = CODES.Arb_Short.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE HidePrototypes MAIN-WIN 
PROCEDURE HidePrototypes :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CLOSE QUERY MAIN-BRW.
   ASSIGN MAIN-BRW:VISIBLE           = no
          PROTO-RECT:VISIBLE         = no
          Btn_CreateFrom:VISIBLE     = no
          LC_Header:VISIBLE          = no
          LI_PolSerNo:VISIBLE        = no
          LI_ReferNo:VISIBLE         = no
          LC_Descr:VISIBLE           = no
          LC_Notes:VISIBLE           = no
          COVER-BRW:VISIBLE          = no
          LC_Prototypes              = "1"
          LC_Prototypes:SCREEN-VALUE = "1"
          LI_PolSerNo                = 0
          LI_ReferNo                 = 0.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NewFleetPolicy MAIN-WIN 
PROCEDURE NewFleetPolicy :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF VAR cFromProdKey  AS CHAR NO-UNDO.
DEF VAR cToProdKey  AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    MESSAGE "You're Creating a New Fleet Policy Proposal for:" SKIP(1)
            "PIN:" LI_PIN "-" LC_HolderName SKIP(1)
            "    Would you like to Proceed?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Creating a New Fleet Policy Proposal..."
     UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "ERROR".

    NEW-FLEET:
    DO TRANSACTION
       ON ERROR UNDO NEW-FLEET, RETURN "ERROR"
       ON QUIT  UNDO NEW-FLEET, RETURN "ERROR"
       ON STOP  UNDO NEW-FLEET, RETURN "ERROR"
       WITH FRAME MAIN-FRAME:
       CREATE FLEETPOL.
       ASSIGN FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo
              FLEETPOL.Rec_Type = POLCOM.Rec_Type
              FLEETPOL.Product = POLCOM.Product
              FLEETPOL.Policy_No = POLCOM.Policy_No
              FLEETPOL.PIN = POLCOM.PIN
              FLEETPOL.EffectiveDate = POLCOM.Inception
              FLEETPOL.FleetSeq = 1
              FLEETPOL.Str_No = 1.

       FIND CODES WHERE CODES.Tbl_Name = "_SHORT-PERIODS"
                    AND CODES.Code = POLCOM.Product NO-LOCK NO-ERROR.
       IF AVAILABLE CODES THEN DO:
          ASSIGN FLEETPOL.ShortPeriod = yes
                 FLEETPOL.ShortPeriodList = CODES.Eng_Full.
       END.
    
       FIND PRODSTR WHERE PRODSTR.Product = LC_Product
                      AND PRODSTR.Str_No = PRODUCT.Prod_Str NO-LOCK NO-ERROR.
       IF AVAILABLE PRODSTR THEN DO:
          CREATE B-PRODSTR.
          BUFFER-COPY   PRODSTR
                   TO B-PRODSTR
               ASSIGN B-PRODSTR.Product = PRODUCT.Product + "-" + TRIM(STRING(POLCOM.Pol_SerNo))
                      B-PRODSTR.Str_No = 1
                      B-PRODSTR.Str_Date = POLCOM.Inception.
       END.
       IF PRODUCT.TemplateCode <> "" THEN DO:
          ASSIGN cFromProdKey = "_(_$" + PRODUCT.TemplateCode + ")" +
                                PRODUCT.Product + "-" + STRING(PRODUCT.Prod_Str,"9999")
                 cToProdKey = "_(_$" + PRODUCT.TemplateCode + ")" +
                              PRODUCT.Product + "-" + TRIM(STRING(POLCOM.Pol_SerNo)) +
                              "-0001".
          FOR EACH CODES WHERE CODES.Tbl_Name = cFromProdKey NO-LOCK:
              CREATE B-CODES.
              BUFFER-COPY   CODES
                       TO B-CODES
                   ASSIGN B-CODES.Tbl_Name = cToProdKey.
          END.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLProduct MAIN-WIN 
PROCEDURE OLProduct :
/*------------------------------------------------------------------------------
  Purpose:  On leave of Product    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_WhereSold  AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:

  ASSIGN LC_Product:SCREEN-VALUE = CAPS(LC_Product:SCREEN-VALUE)
         LC_Product.
  FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
  IF AVAILABLE PRODUCT THEN DO:
     ASSIGN LC_ProductName:SCREEN-VALUE = PRODUCT.Prod_Desc
            LC_ProductName = PRODUCT.Prod_Desc
            LI_FleetPIN = 0.
     CASE PRODUCT.Prod_Scod:
          WHEN "S" THEN DO:
               MESSAGE "Product is Stopped!"
                  VIEW-AS ALERT-BOX ERROR.
               RETURN NO-APPLY.
           END.
          /*
          WHEN "X" THEN DO:
               MESSAGE "Product is Managed Outside IMS"
                  VIEW-AS ALERT-BOX ERROR.
               RETURN NO-APPLY.
           END. */
     END CASE.
     FIND PRODSTR WHERE PRODSTR.Product = LC_Product
                    AND PRODSTR.Str_No  = PRODUCT.Prod_Str NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODSTR THEN DO:
        MESSAGE "Product Strategy# " + TRIM(STRING(PRODUCT.Prod_Str,">>>9")) +
                " was Not Found!".
        RETURN NO-APPLY.
     END.
     ASSIGN LL_Package = PRODUCT.Package
            LL_CompulsoryPackage = PRODUCT.PackageCompulsory.
     IF LL_Package THEN DO:
        ASSIGN cPackageList = REPLACE(PRODUCT.PackageList, ",", " + ")
               SEL-Package:LIST-ITEMS = PRODUCT.PackageList
               PACKAGE-NOTES = (IF PRODUCT.PackageCompulsory THEN ""
                                   ELSE " Right-Click for Options").
        DISPLAY LL_Package cPackageList LL_CompulsoryPackage SEL-Package PACKAGE-RECT WITH FRAME MAIN-FRAME.
        ENABLE LL_Package LL_CompulsoryPackage SEL-Package WITH FRAME MAIN-FRAME.
     END.
     ELSE DO:
        HIDE LL_Package cPackageList LL_CompulsoryPackage SEL-Package PACKAGE-NOTES PACKAGE-RECT IN FRAME MAIN-FRAME.
     END.
  END.
  ELSE DO:
     ASSIGN LC_ProductName:SCREEN-VALUE = "*** Insurance Product Not Found ***".
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.

  IF LOOKUP("BAS-ONLY", PRODUCT.ProductScope) > 0 
      OR LOOKUP("POS-ONLY", PRODUCT.ProductScope) > 0  THEN DO:
     LC_WhereSold = (IF LOOKUP("POS-ONLY", PRODUCT.ProductScope) > 0 THEN " Points of Sale " ELSE " Banks " ) .
     MESSAGE "Sorry" GC_UserID SKIP(1)
             "This Product can be Sold at" + LC_WhereSold + "ONLY!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  LL_FleetPolicy = PRODUCT.FleetPolicy.
  IF LL_FleetPolicy THEN DO:
     RUN SetFleetBrw.
     ASSIGN LL_FleetMbr = no
            LC_ProtoTypes = "1"
            LC_ProtoTypes:SCREEN-VALUE = "1"
            LL_Work = LC_ProtoTypes:DISABLE("Client Portfolio")
            LL_Work = LC_ProtoTypes:DISABLE("Prototypes").
     APPLY "VALUE-CHANGED" TO LC_ProtoTypes.
  END.
  ELSE DO:
     HIDE LL_FleetPolicy CB_FleetPol IN FRAME MAIN-FRAME.
     ASSIGN LL_Work = LC_ProtoTypes:ENABLE("Client Portfolio")
            LL_Work = LC_ProtoTypes:ENABLE("Prototypes").
     ENABLE LC_CurCode LD_Expiry LD_DownPayment WITH FRAME MAIN-FRAME.
  END.
  DISPLAY LC_ProductName 
          LL_FleetPolicy WHEN LL_FleetPolicy
          CB_FleetPol    WHEN LL_FleetPolicy
     WITH FRAME MAIN-FRAME.
  ENABLE LL_FleetPolicy WHEN LL_FleetPolicy
         CB_FleetPol    WHEN LL_FleetPolicy
     WITH FRAME MAIN-FRAME.
  IF LL_FleetPolicy THEN
     APPLY "VALUE-CHANGED" TO CB_FleetPol.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnDeletePackage MAIN-WIN 
PROCEDURE OnDeletePackage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cProd AS CHAR NO-UNDO.
DEF VAR cList AS CHAR NO-UNDO.
DEF VAR cProdCode AS CHAR NO-UNDO.
DEF VAR nProducts AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LL_CompulsoryPackage THEN DO:
      MESSAGE "Package Products are Compulsory!" SKIP
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   ASSIGN cProd = SEL-Package:SCREEN-VALUE
          cList = ""
          nProducts = NUM-ENTRIES(PRODUCT.PackageList).
   DO i = 1 TO nProducts:
      cProdCode = ENTRY(i, PRODUCT.PackageList).
      IF cProdCode = cProd THEN NEXT.
      IF INDEX(cPackageList, cProdCode) > 0 THEN
         cList = cList + "," + ENTRY(i, PRODUCT.PackageList).
   END.
   IF cList <> "" THEN DO:
      ASSIGN cList = SUBSTR(cList,2)
             cPackageList = REPLACE(cList, ",", " + ")
             SEL-Package:LIST-ITEMS = cList
             SEL-Package:SCREEN-VALUE = ENTRY(1, cList)
             LL_Package = yes.
   END.
   ELSE DO:
      ASSIGN cPackageList = ""
             SEL-Package:LIST-ITEMS = ""
             SEL-Package:SCREEN-VALUE = ""
             LL_Package = no.
   END.
   DISPLAY LL_Package cPackageList SEL-Package WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-Package MAIN-WIN 
PROCEDURE OVC-Package :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cProd AS CHAR NO-UNDO.
DEF VAR cProdDesc AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   cProd = SEL-Package:SCREEN-VALUE.
   RUN lib\GetProd.p (cProd, no, OUTPUT cProdDesc).
   IF RETURN-VALUE <> "" THEN
      SEL-Package:TOOLTIP = "".
   ELSE
      SEL-Package:TOOLTIP = cProdDesc.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RestorePackage MAIN-WIN 
PROCEDURE RestorePackage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cProd AS CHAR NO-UNDO.
DEF VAR cList AS CHAR NO-UNDO.
DEF VAR nProducts AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LL_CompulsoryPackage THEN RETURN "".
   ASSIGN cList = PRODUCT.PackageList
          cPackageList = REPLACE(cList, ",", " + ")
          SEL-Package:LIST-ITEMS = cList
          SEL-Package:SCREEN-VALUE = ENTRY(1, cList)
          LL_Package = yes.
   DISPLAY LL_Package cPackageList SEL-Package WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFleetBrw MAIN-WIN 
PROCEDURE SetFleetBrw :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = ""
          LI_Work = 0.
   IF CAN-FIND (FIRST FLEETPOL WHERE FLEETPOL.PIN = LI_PIN 
                                 AND FLEETPOL.Rec_Type = "1" 
                                 AND FLEETPOL.Product  = LC_Product NO-LOCK) THEN DO:
      LI_FleetPIN = LI_PIN.
      FOR EACH FLEETPOL WHERE FLEETPOL.PIN = LI_PIN 
                          AND FLEETPOL.Rec_Type = "1" 
                          AND FLEETPOL.IsActive = yes NO-LOCK,
          EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = FLEETPOL.Pol_SerNo
                          AND B-POLCOM.Product = LC_Product NO-LOCK:
          LC_Work = LC_Work + "," + "Certificate/" + TRIM(B-POLCOM.Product) + "/" + TRIM(STRING(B-POLCOM.Policy_No)) +
                                    " - " + REPLACE(FLEETPOL.FleetDesc,",","").
      END.
      IF LC_Work <> "" THEN
         ASSIGN LC_Work = " << REGULAR " + LC_ProductName + " Policy >>" +
                          LC_Work + "," + " << Create a New Fleet Mother Policy >>".
      ELSE
         ASSIGN LC_Work = " << CREATE a NEW FLEET MOTHER Policy >>".
   END.
   ELSE DO:
      LI_FleetPIN = 1.
      FOR EACH FLEETPOL WHERE FLEETPOL.PIN = 1 
                          AND FLEETPOL.Rec_Type = "0" 
                          AND FLEETPOL.Product = LC_Product 
                          AND FLEETPOL.IsActive = yes NO-LOCK,
          EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = FLEETPOL.Pol_SerNo
                          AND B-POLCOM.Product = LC_Product NO-LOCK:
          LC_Work = LC_Work + "," + "Tarif#" + TRIM(STRING(FLEETPOL.FleetSeq)) + "/" + TRIM(B-POLCOM.Product) + "/" + TRIM(STRING(B-POLCOM.Policy_No)) +
                                    " - "  + REPLACE(FLEETPOL.FleetDesc,",","").
      END.
      IF LC_Work <> "" THEN
         ASSIGN LC_Work = " << REGULAR " + LC_ProductName + " Policy >>" +
                          LC_Work + "," + " << CREATE a NEW FLEET MOTHER Policy >>".
      ELSE
         ASSIGN LC_Work = " << REGULAR " + LC_ProductName + " Policy >>, << CREATE a NEW FLEET MOTHER Policy >>".
   END.
   ASSIGN CB_FleetPol:LIST-ITEMS = LC_Work
          CB_FleetPol = ENTRY(1, LC_Work).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFleetPolicy MAIN-WIN 
PROCEDURE SetFleetPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cLabel AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cPolicy = ENTRY(2, CB_FleetPol, "-")
          iPolicyNo = INTEGER(ENTRY(3, ENTRY(1, CB_FleetPol, "-"), "/"))
          LL_Work = no.
   IF LI_FleetPIN <> 1 THEN DO:
      cLabel = "Policy".
      MESSAGE "You're Creating a New Certificate Proposal under" SKIP(1)
              "Fleet Policy:" SUBSTR(CB_FleetPol,13) SKIP(1)
              "    Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Creating Fleet Certificate Proposal..."
       UPDATE LL_Work.
   END.
   ELSE DO:
      cLabel = "Tarif".
      MESSAGE "You're Creating a New Proposal under" SKIP(1)
              "The Fleet Tarif:" SUBSTR(CB_FleetPol,13) SKIP(1)
              "    Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Creating Fleet Proposal..."
       UPDATE LL_Work.
   END.
   IF NOT LL_Work THEN DO:
      APPLY "VALUE-CHANGED" TO LC_ProtoTypes.
      RETURN "ERROR".
   END.
   FIND B-POLCOM WHERE B-POLCOM.Rec_Type = (IF LI_FleetPIN = 1 THEN "0" ELSE "1")
                   AND B-POLCOM.Product = LC_Product
                   AND B-POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      MESSAGE "Could Not Find the Fleet Master" SKIP(1)
              (cLabel + ":") SUBSTR(CB_FleetPol,13) SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LI_FleetPIN <> 1 THEN DO:
      IF LD_Inception < B-POLCOM.Inception THEN DO:
         MESSAGE "Invalid Proposal Inception date:" STRING(LD_Inception,"99/99/9999") SKIP(1)
                 "that is Behind the Master Policy Inception:" STRING(B-POLCOM.Inception,"99/99/9999") SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
         ASSIGN LD_Expiry = ?  LD_Expiry:SCREEN-VALUE = ?.
         APPLY "ENTRY" TO LD_Inception.
         RETURN "ERROR".
      END.
      IF LD_Inception > dFleetMaxInception THEN DO:
         LC_Work = (IF B-POLCOM.Status_Code = "I" THEN "Expiry:" ELSE "Status Date:").
         MESSAGE "Invalid Proposal Inception date:" STRING(LD_Inception,"99/99/9999") SKIP(1)
                 "that is Beyond the Master Policy" LC_Work STRING(dFleetMaxInception,"99/99/9999") SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
         ASSIGN LD_Expiry = ?  LD_Expiry:SCREEN-VALUE = ?.
         APPLY "ENTRY" TO LD_Inception.
         RETURN "ERROR".
      END.
   END.
   FIND FIRST FLEETPOL WHERE FLEETPOL.Pol_SerNo = B-POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE FLEETPOL THEN DO:
      MESSAGE "Could Not Find the Master Fleet Record of" SKIP(1)
              (cLabel + ":") SUBSTR(CB_FleetPol,13) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF FLEETPOL.SameCurrency AND
      LC_CurCode <> B-POLCOM.Cur_Code THEN DO:
      MESSAGE "Master Fleet" cLabel "requires the Same Currency:" B-POLCOM.Cur_Code SKIP
              "to be used for ALL its Certificates." SKIP(1)
              "Please Change Currency Code to Proceed." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LC_CurCode.
      RETURN "ERROR".
   END.
   IF LI_FleetPIN <> 1 AND
      FLEETPOL.SameExpiry AND
      LD_Expiry <> B-POLCOM.Expiry THEN DO:
      MESSAGE "Master Fleet Policy requires that Certificates" SKIP
              "Expire with the Master Policy, at:" STRING(B-POLCOM.Expiry,"99/99/9999") SKIP(1)
              "Please Change Expiry Date to Proceed." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_Expiry.
      RETURN "ERROR".
   END.
   FLEET-CETIFICATE:
   DO TRANSACTION
      ON ERROR UNDO FLEET-CETIFICATE, RETURN "ERROR"
      ON QUIT  UNDO FLEET-CETIFICATE, RETURN "ERROR"
      ON STOP  UNDO FLEET-CETIFICATE, RETURN "ERROR"
      WITH FRAME MAIN-FRAME:
      FIND FIRST FLEETPOL WHERE FLEETPOL.Pol_SerNo = B-POLCOM.Pol_SerNo 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN DO:
         MESSAGE "Could Not Lock the Master Fleet Record of" SKIP(1)
                 (cLabel + ":") SUBSTR(CB_FleetPol,13) SKIP(1)
                 "Someone else if issuing a Fleet Certificate under" SKIP
                 "the Same Mother Policy (or Tarif)" SKIP(1)
                 "Please Try a few Seconds later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO FLEET-CETIFICATE, RETURN "ERROR".
      END.
      CREATE FLEETDET.
      ASSIGN FLEETDET.Pol_SerNo = FLEETPOL.Pol_SerNo
             FLEETDET.Rec_Type = POLCOM.Rec_Type
             FLEETDET.Product = POLCOM.Product
             FLEETDET.Policy_No = POLCOM.Policy_No
             FLEETDET.FleetSeq = FLEETPOL.FleetSeq
             FLEETPOL.NbrCertificates = FLEETPOL.NbrCertificates + 1
             FLEETDET.FleetCert = FLEETPOL.NbrCertificates.

      RUN insur\ApplyFleet.p (BUFFER FLEETPOL, BUFFER POLCOM).
      IF RETURN-VALUE <> "" THEN UNDO FLEET-CETIFICATE, RETURN "ERROR".
      IF LC_Prototypes = "1" THEN DO:
         ASSIGN POLCOM.PremFormat = FLEETPOL.PremFormat.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN PL_Cancel      = yes
          LI_PIN         = PI_PIN
          LC_Product     = ""
          LC_ProductName = ""
          LL_OldPolicy   = no
          cAgencyNo      = GC_Agency
          LL_OldSystem   = no.
   RUN lib\GetParam.p ("_SYSTEM.INI", "_OLD-SYSTEM", OUTPUT LC_Work).
   LL_OldSystem = (RETURN-VALUE = "" AND LC_Work = "yes").
   
   IF PI_PIN > 0 THEN DO:
      FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         ASSIGN LI_PIN = 0
                LC_Gender = "".
      END.
      ELSE DO:
         RUN lib\CheckBList.p (LI_PIN, "A", OUTPUT LL_BlackListed).
         ASSIGN LC_HolderName = {incl\FullName.i} /*+
                                (IF PERSONS.Gender = "F" AND PERSONS.Maiden <> ""
                                    THEN " (" + PERSONS.Maiden + ")" ELSE "") */
                LL_Offer = (LI_PIN = LI_OfferPIN)
                LI_PIN:SENSITIVE = no
                LI_PIN:BGCOLOR   = 1
                LI_PIN:FGCOLOR   = 14.
         RUN lib\GetFull.p ("Entity Type", PERSONS.Gender, GC_APPLANG, no,
                            OUTPUT LC_Gender).
         IF RETURN-VALUE = "ERROR" THEN
            ASSIGN LC_Gender = "*** Unknown ***"
                   LI_PIN    = 0
                   LI_PIN:SENSITIVE = yes
                   LI_PIN:BGCOLOR   = 15
                   LI_PIN:FGCOLOR   = 4.
      END.
   END.
   ELSE DO:
      ASSIGN LI_PIN:SENSITIVE = yes
             LI_PIN:BGCOLOR   = 15
             LI_PIN:FGCOLOR   = 4.
   END.  
   
   IF GC_CoDir <> "MEDGULF" AND
      CAN-FIND (FIRST CODES WHERE CODES.Tbl_Name = "_PAQS" NO-LOCK) THEN DO:
      ASSIGN LC_Work = "1 - Own Portfolio"
             cPortfolioSrcCodes = ""
             cPortfolioSrc = ""
             LI_Work = 1.
      FOR EACH CODES WHERE CODES.Tbl_Name = "_PAQS" NO-LOCK:
          ASSIGN cPortfolioSrcCodes = cPortfolioSrcCodes + "," + CODES.Code
                 LI_Work = LI_Work + 1
                 LC_Work = LC_Work + "," + TRIM(STRING(LI_Work)) +
                           " - " + REPLACE(CODES.Eng_Full, "-", " ").
      END.
      ASSIGN CB_PortfolioSrc:LIST-ITEMS = LC_Work 
             CB_PortfolioSrc = ENTRY(1, LC_Work).
      DISPLAY CB_PortfolioSrc.
      ENABLE CB_PortfolioSrc.
   END.
   DISPLAY LI_PIN
           LC_HolderName
           LC_Gender cAgencyNo.
   IF LI_PIN:SENSITIVE THEN
      APPLY "ENTRY" TO LI_PIN.
   ELSE
      APPLY "ENTRY" TO LC_Product.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

