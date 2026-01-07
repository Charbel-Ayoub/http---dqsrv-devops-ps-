&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER S-SUBFYL FOR SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\NewReceipt.w
  Description: Issuing Next Receipt
------------------------------------------------------------------------*/
/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\GetProg.i}
{incl\RollBack.i}

&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE  TRANSITORY-ACC   "_GL-TRANSITORY"
&SCOPED-DEFINE  PREMIUM-INCOME   "REG-ACC-PROD"
&SCOPED-DEFINE  GL-COMMISSION    "_GL-COMMISSION"
&SCOPED-DEFINE  DUE-DISCOUNTS    "DUE-DISCOUNTS"

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
FIND POLCOM WHERE POLCOM.Pol_SerNo = 90625 NO-LOCK NO-ERROR.
&ELSE
DEF PARAMETER BUFFER POLCOM     FOR POLCOM.
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR i               AS INT   NO-UNDO.
DEF VAR LC_Program      AS CHAR  NO-UNDO.

DEF VAR LI_RoundMaxFC   AS INT   NO-UNDO.
DEF VAR LI_RoundMaxLC   AS INT   NO-UNDO.

DEF VAR LD_1CopyLC      AS DEC   NO-UNDO.
DEF VAR LD_CYRate       AS DEC   NO-UNDO.
DEF VAR LI_Rounding     AS INT   NO-UNDO.
DEF VAR LD_Rate         AS DEC   NO-UNDO.
DEF VAR LC_Journal      AS CHAR  NO-UNDO.
DEF VAR LI_RoundUp      AS INT   NO-UNDO.

DEF VAR LD_NetFrq       AS DEC   NO-UNDO.
/*
DEF VAR LD_ChargesFC    AS DEC   NO-UNDO.
DEF VAR LD_FixedFC      AS DEC   NO-UNDO.
DEF VAR LD_StampsFC     AS DEC   NO-UNDO.
DEF VAR LD_TaxFC        AS DEC   NO-UNDO.
DEF VAR LD_TotalFC      AS DEC   NO-UNDO.
*/
DEF VAR LD_NetLC        AS DEC   NO-UNDO.
DEF VAR LD_ChargesLC    AS DEC   NO-UNDO.
DEF VAR LD_FixedLC      AS DEC   NO-UNDO.
DEF VAR LD_StampsLC     AS DEC   NO-UNDO.
DEF VAR LD_TaxLC        AS DEC   NO-UNDO.
DEF VAR LD_TotalLC      AS DEC   NO-UNDO.
DEF VAR LD_DiscountFC   AS DEC   NO-UNDO.
DEF VAR LC_Collector    AS CHAR  NO-UNDO.
DEF VAR LL_TaxExempt    AS LOG   NO-UNDO.
DEF VAR LL_StpExempt    AS LOG   NO-UNDO.
DEF VAR LL_FxdStpExempt AS LOG   NO-UNDO.
DEF VAR LD_StampsRate   AS DEC   NO-UNDO.
DEF VAR LD_MunTaxRate   AS DEC   NO-UNDO.
DEF VAR LD_StpRate      AS DEC   NO-UNDO.
DEF VAR LD_TaxRate      AS DEC   NO-UNDO.
DEF VAR LI_NbrMonth     AS INT   NO-UNDO.

DEF VAR LC_SubStatus    AS CHAR  NO-UNDO.
DEF VAR LC_PaidIn       AS CHAR  NO-UNDO.
DEF VAR LI_PolYear      AS INT   NO-UNDO.
DEF VAR LI_SubSerNo     AS INT   NO-UNDO.
DEF VAR LD_NextPremium  AS DATE  NO-UNDO.
DEF VAR LD_Expiry       AS DATE  NO-UNDO.

DEF VAR LC_PremIncAcc AS CHAR    NO-UNDO.
DEF VAR LC_UnpPremAcc AS CHAR    NO-UNDO.
DEF VAR LC_DiscGLAcc  AS CHAR    NO-UNDO.

DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR LI_DocSeq     AS INT     NO-UNDO.

DEF VAR LR_RECID      AS RECID   NO-UNDO.
DEF VAR LI_FirstDocNo AS INT     NO-UNDO.

DEF VAR LD_CCTotal    AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DEC     NO-UNDO.
DEF VAR LD_FCurRate   AS DEC     NO-UNDO.
DEF VAR LD_CYDate     AS DATE    NO-UNDO.
DEF VAR LD_TotDBLC    AS DEC     NO-UNDO.
DEF VAR LD_TotCRLC    AS DEC     NO-UNDO.

DEF VAR LD_DiscountLC AS DEC     NO-UNDO.
DEF VAR LD_DiscountCC AS DEC     NO-UNDO.
DEF VAR LD_AccNetFC   AS DEC     NO-UNDO.
DEF VAR LD_AccNetLC   AS DEC     NO-UNDO.
DEF VAR LD_AccNetCC   AS DEC     NO-UNDO.

DEF VAR LI_PrvCess    AS INT     NO-UNDO.
DEF VAR LD_RINetPrm   AS DEC     NO-UNDO.

DEF VAR LI_FixedStp      AS INT  NO-UNDO.
DEF VAR LL_UseRenewalNos AS LOG  NO-UNDO.
DEF VAR LI_EndorsNo      AS INT  NO-UNDO.

DEF VAR LL_Facultative  AS LOG   NO-UNDO.
DEF VAR LC_AcDocNo      AS CHAR  NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LD_RoundUp      AS DEC   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LI_CCDec        AS INT   NO-UNDO.
DEF VAR LI_MaxEarlyReceipt AS INT  NO-UNDO.
DEF VAR LL_EarlyReceipt AS LOG  NO-UNDO.
DEF VAR LL_NotIssued    AS LOG  NO-UNDO.
DEF VAR LI_NMonths      AS INT   NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-CESSION  NO-UNDO LIKE CESSION.
DEF NEW SHARED TEMP-TABLE T-FACESS   NO-UNDO LIKE FACESS.
DEF NEW SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.
DEF NEW SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.
DEF NEW SHARED TEMP-TABLE T-SUBFYL   NO-UNDO LIKE SUBFYL.

DEF BUFFER B-POLCOM FOR POLCOM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.StpExempt POLCOM.Pay_Frq ~
POLCOM.Computation POLCOM.Disc_Type POLCOM.OldSystem 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LI_RoundTo LD_ChargesPct Btn_Compute ~
Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Product POLCOM.Policy_No ~
POLCOM.PolicyName POLCOM.Next_Premium POLCOM.Inception POLCOM.Expiry ~
POLCOM.StpExempt POLCOM.Pay_Frq POLCOM.Computation POLCOM.Disc_Type ~
POLCOM.Disc_Pct POLCOM.DiscAmt POLCOM.InsPIN POLCOM.Agt_Code ~
POLCOM.OldSystem 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_CYDesc LI_RoundTo LD_NetFC ~
LD_ChargesPct LD_ChargesFC LD_CostFC LD_FixedFC LD_StampsFC LD_TaxFC ~
LD_TotalFC LC_Insured LC_Agent LD_ComRate LC_Notes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_NetFC LD_ChargesFC LD_CostFC LD_FixedFC ~
LD_StampsFC LD_TaxFC LD_TotalFC 
&Scoped-define List-2 POLCOM.Agt_Code 
&Scoped-define List-4 LD_NetFC LD_ChargesPct LD_ChargesFC LD_CostFC ~
LD_FixedFC LD_StampsFC POLCOM.Disc_Pct LD_TaxFC POLCOM.DiscAmt LD_TotalFC 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Cancel" 
     SIZE 5.6 BY 1.24 TOOLTIP "Do not Issue"
     FONT 23.

DEFINE BUTTON Btn_Compute 
     IMAGE-UP FILE "icons\calc-u":U
     IMAGE-DOWN FILE "icons\calc-d":U
     IMAGE-INSENSITIVE FILE "icons\calc-i":U
     LABEL "Compute" 
     SIZE 7.2 BY 1.62 TOOLTIP "Compute Premium"
     FONT 23.

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\receipt":U
     IMAGE-INSENSITIVE FILE "icons\receipti":U
     LABEL "Issue Receipt" 
     SIZE 9.6 BY 1.24 TOOLTIP "Issue Receipt"
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Receipt".

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 72 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 72 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Introducer AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 72 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Notes AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 41.8 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_ChargesFC AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Charges" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_ChargesPct AS DECIMAL FORMAT ">9.99" INITIAL 0 
     LABEL "Chg%" 
     VIEW-AS FILL-IN 
     SIZE 8.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 10.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_CostFC AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Cost" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_FixedFC AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Fixed Stamps" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_IntComRate AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 10.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_NetFC AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Net Premium" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 1 FGCOLOR 15 FONT 8.

DEFINE VARIABLE LD_StampsFC AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Stamps" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_TaxFC AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Taxes" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_TotalFC AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total Premium" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 1 FGCOLOR 15 FONT 8.

DEFINE VARIABLE LI_RoundTo AS INTEGER FORMAT "->,>>>,>>9" INITIAL 0 
     LABEL "Round up to" 
     VIEW-AS FILL-IN 
     SIZE 8.8 BY 1
     FGCOLOR 1 FONT 8.

DEFINE RECTANGLE RECT-136
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.2 BY 4.43.

DEFINE RECTANGLE RECT-137
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.6 BY 6.52.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.8 BY 2.19.

DEFINE RECTANGLE RECT-139
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 68 BY 1.67.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.6 BY 8.52.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     POLCOM.Product AT ROW 1.1 COL 10.2 COLON-ALIGNED
          LABEL "Policy no"
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     POLCOM.Policy_No AT ROW 1.1 COL 19.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     POLCOM.PolicyName AT ROW 1.1 COL 34.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 88.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Next_Premium AT ROW 2.14 COL 55.2 COLON-ALIGNED
          LABEL "Receipt Due Date"
          VIEW-AS FILL-IN 
          SIZE 18 BY 1.05
          BGCOLOR 1 FGCOLOR 15 FONT 23
     LC_CYDesc AT ROW 2.14 COL 100.8 COLON-ALIGNED NO-LABEL
     POLCOM.Inception AT ROW 2.24 COL 10.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LI_RoundTo AT ROW 3.19 COL 55.2 COLON-ALIGNED HELP
          "Round Up Total Premium to..." DEBLANK  AUTO-RETURN 
     POLCOM.Expiry AT ROW 3.33 COL 10.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LD_NetFC AT ROW 3.43 COL 100.8 COLON-ALIGNED HELP
          "Net Premium"
     LD_ChargesPct AT ROW 4.48 COL 83.4 COLON-ALIGNED HELP
          "Charges % of Net Premium" DEBLANK  AUTO-RETURN 
     LD_ChargesFC AT ROW 4.48 COL 100.8 COLON-ALIGNED HELP
          "Net Premium"
     POLCOM.StpExempt AT ROW 5.14 COL 39
          LABEL "Stamps"
          VIEW-AS TOGGLE-BOX
          SIZE 11.6 BY .62
          FGCOLOR 4 
     POLCOM.Pay_Frq AT ROW 5.19 COL 59 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "Y":U,
"Half-yearly", "H":U,
"Quarterly", "Q":U,
"Monthly", "M":U
          SIZE 18.8 BY 5.76
          FGCOLOR 1 FONT 23
     LD_CostFC AT ROW 5.57 COL 100.8 COLON-ALIGNED HELP
          "Net Premium"
     POLCOM.Computation AT ROW 5.95 COL 39
          LABEL "Tax"
          VIEW-AS TOGGLE-BOX
          SIZE 7.8 BY .62
          FGCOLOR 4 
     LD_FixedFC AT ROW 6.67 COL 100.8 COLON-ALIGNED HELP
          "Net Premium"
     POLCOM.Disc_Type AT ROW 7.05 COL 2.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "0":U,
"Discounted", "1":U,
"1st year on Payment", "2":U,
"Renewable on Payment", "3":U
          SIZE 26.8 BY 3.86
          FGCOLOR 1 
     LD_StampsFC AT ROW 7.76 COL 100.8 COLON-ALIGNED HELP
          "Net Premium"
     POLCOM.Disc_Pct AT ROW 8.86 COL 41.8 COLON-ALIGNED
          LABEL "Discount" FORMAT ">9.99 %"
          VIEW-AS FILL-IN 
          SIZE 12.2 BY 1
          BGCOLOR 15 FGCOLOR 4 FONT 8
     LD_TaxFC AT ROW 8.91 COL 100.8 COLON-ALIGNED HELP
          "Net Premium"
     Btn_Compute AT ROW 9.38 COL 79.2
     POLCOM.DiscAmt AT ROW 9.95 COL 33.4 COLON-ALIGNED
          LABEL "Amt"
          VIEW-AS FILL-IN 
          SIZE 20.6 BY 1
          BGCOLOR 15 FGCOLOR 4 FONT 8
     LD_TotalFC AT ROW 10 COL 100.8 COLON-ALIGNED HELP
          "Net Premium"
     POLCOM.InsPIN AT ROW 11.29 COL 10.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_Insured AT ROW 11.29 COL 24.8 COLON-ALIGNED NO-LABEL
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     POLCOM.Agt_Code AT ROW 12.43 COL 10.2 COLON-ALIGNED
          LABEL "Agent" FORMAT "x(4)"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_Agent AT ROW 12.43 COL 24.8 COLON-ALIGNED NO-LABEL
     LD_ComRate AT ROW 12.43 COL 97.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     POLCOM.IntrodAgt AT ROW 13.52 COL 10.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_Introducer AT ROW 13.52 COL 24.8 COLON-ALIGNED NO-LABEL
     LD_IntComRate AT ROW 13.52 COL 97.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 15.29 COL 101.4
     B_Print AT ROW 15.29 COL 113
     Btn_Cancel AT ROW 15.29 COL 118.6
     POLCOM.Fac_Share AT ROW 15.38 COL 40.6 COLON-ALIGNED
          LABEL "Facultative"
          VIEW-AS FILL-IN 
          SIZE 13.4 BY 1.05
          BGCOLOR 12 FGCOLOR 15 FONT 8
     LC_Notes AT ROW 15.38 COL 55.8 COLON-ALIGNED NO-LABEL
     POLCOM.OldSystem AT ROW 15.81 COL 2.8
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .62
          FGCOLOR 4 
     RECT-138 AT ROW 4.67 COL 34.8
     RECT-136 AT ROW 6.76 COL 1.4
     RECT-137 AT ROW 4.67 COL 57.2
     RECT-139 AT ROW 15.1 COL 57
     RECT-73 AT ROW 2.67 COL 78.4
     " Exempted from" VIEW-AS TEXT
          SIZE 15.6 BY .62 AT ROW 4.38 COL 36.4
     " Receipt Premium" VIEW-AS TEXT
          SIZE 17.8 BY .62 AT ROW 2.38 COL 79.8
     "Commission" VIEW-AS TEXT
          SIZE 11.8 BY .62 AT ROW 11.71 COL 99.4
     " Discount" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 6.48 COL 2.6
     " Frequency" VIEW-AS TEXT
          SIZE 12 BY .67 AT ROW 4.38 COL 58.2
     SPACE(55.19) SKIP(11.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Issuing Next Premium Receipt".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: S-SUBFYL B "?" ? ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME Dialog-Frame
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR BUTTON Btn_OK IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX POLCOM.Computation IN FRAME Dialog-Frame
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN POLCOM.DiscAmt IN FRAME Dialog-Frame
   NO-ENABLE 4 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Disc_Pct IN FRAME Dialog-Frame
   NO-ENABLE 4 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       POLCOM.Fac_Share:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.IntrodAgt IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       POLCOM.IntrodAgt:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Agent IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Introducer IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Introducer:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Notes IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_ChargesFC IN FRAME Dialog-Frame
   NO-ENABLE 1 4                                                        */
/* SETTINGS FOR FILL-IN LD_ChargesPct IN FRAME Dialog-Frame
   4                                                                    */
/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CostFC IN FRAME Dialog-Frame
   NO-ENABLE 1 4                                                        */
/* SETTINGS FOR FILL-IN LD_FixedFC IN FRAME Dialog-Frame
   NO-ENABLE 1 4                                                        */
/* SETTINGS FOR FILL-IN LD_IntComRate IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_IntComRate:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_NetFC IN FRAME Dialog-Frame
   NO-ENABLE 1 4                                                        */
/* SETTINGS FOR FILL-IN LD_StampsFC IN FRAME Dialog-Frame
   NO-ENABLE 1 4                                                        */
/* SETTINGS FOR FILL-IN LD_TaxFC IN FRAME Dialog-Frame
   NO-ENABLE 1 4                                                        */
/* SETTINGS FOR FILL-IN LD_TotalFC IN FRAME Dialog-Frame
   NO-ENABLE 1 4                                                        */
/* SETTINGS FOR FILL-IN POLCOM.Next_Premium IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-136 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-137 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-138 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-139 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX POLCOM.StpExempt IN FRAME Dialog-Frame
   EXP-LABEL                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Issuing Next Premium Receipt */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Issuing Next Premium Receipt */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   IF Btn_Cancel:LABEL = "Cancel" THEN LL_NotIssued = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Compute Dialog-Frame
ON CHOOSE OF Btn_Compute IN FRAME Dialog-Frame /* Compute */
DO:
   RUN ComputePremium.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Issue Receipt */
DO:
   DEF VAR LC_Msg   AS CHAR NO-UNDO.
   LC_Msg = "You are about to ISSUE the Receipt.".
   IF LI_RoundTo <> POLCOM.RoundTo OR
      LD_ChargesPct <> POLCOM.ChargesPct THEN DO:
      LC_Msg = "Attention " + GC_UserID + chr(10) + LC_Msg + chr(10) +
                           "Changes made to the Rounding Method and the Charges% will be Reflected on the Policy".
   END.
   ASSIGN LL_Work = no LC_Work = "2".
   RUN util\InpRadio.w ("23", "Please Confirm...",
                        "Issue Receipt and Update Policy,Do Not Issue Receipt (Changed my mind)|1,2",
                        LC_Msg,
                        INPUT-OUTPUT LC_Work, INPUT-OUTPUT LL_Work).
   IF LC_Work = "2" OR LL_Work THEN RETURN NO-APPLY.

   RUN IssueReceipt.
   IF RETURN-VALUE <> "" THEN DO:
      LL_NotIssued = yes.
      IF RETURN-VALUE = "QUIT" THEN
         APPLY "CHOOSE" TO Btn_Cancel.
      RETURN NO-APPLY.
   END.
   LL_NotIssued = no.
   ASSIGN Btn_Cancel:TOOLTIP = "Done".
   DISABLE LI_RoundTo LD_ChargesPct 
           Btn_Compute Btn_OK WITH FRAME Dialog-Frame.
   ENABLE B_Print WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print Dialog-Frame
ON CHOOSE OF B_Print IN FRAME Dialog-Frame /* Print */
DO:
   RUN PrintDueFrom.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Computation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Computation Dialog-Frame
ON VALUE-CHANGED OF POLCOM.Computation IN FRAME Dialog-Frame /* Tax */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Disc_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Disc_Type Dialog-Frame
ON VALUE-CHANGED OF POLCOM.Disc_Type IN FRAME Dialog-Frame /* Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ChargesPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ChargesPct Dialog-Frame
ON ENTRY OF LD_ChargesPct IN FRAME Dialog-Frame /* Chg% */
DO:
   DISABLE Btn_OK WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ChargesPct Dialog-Frame
ON LEAVE OF LD_ChargesPct IN FRAME Dialog-Frame /* Chg% */
DO:
   ASSIGN LD_ChargesPct.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_RoundTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RoundTo Dialog-Frame
ON ENTRY OF LI_RoundTo IN FRAME Dialog-Frame /* Round up to */
DO:
   DISABLE Btn_OK WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RoundTo Dialog-Frame
ON LEAVE OF LI_RoundTo IN FRAME Dialog-Frame /* Round up to */
DO:
   ASSIGN LI_RoundTo.
          LI_Work = (IF POLCOM.Cur_Code = "01" THEN LI_RoundMaxLC ELSE LI_RoundMaxFC).
   IF LI_RoundTo > LI_Work THEN DO:
      MESSAGE "Maximum Allowed Rounding Up:" TRIM(STRING(LI_Work,">>,>>9")) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem Dialog-Frame
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME Dialog-Frame /* Old System */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Pay_Frq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Pay_Frq Dialog-Frame
ON VALUE-CHANGED OF POLCOM.Pay_Frq IN FRAME Dialog-Frame /* Frequency */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.StpExempt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.StpExempt Dialog-Frame
ON VALUE-CHANGED OF POLCOM.StpExempt IN FRAME Dialog-Frame /* Stamps */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
{insur\GetRound.i POLCOM.Cur_Code LI_RoundMaxFC}
LC_Work = "01".
{insur\GetRound.i LC_Work         LI_RoundMaxLC}

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   RUN SetNotes.
   RUN ComputePremium.
   DISABLE Btn_OK WITH FRAME Dialog-Frame.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.
IF LL_NotIssued THEN RETURN "ERROR".
RETURN "".

{insur\ChkRICss.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputePremium Dialog-Frame 
PROCEDURE ComputePremium :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dDate   AS DATE NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LL_TaxExempt  = POLCOM.Computation
          LL_StpExempt  = POLCOM.StpExempt
          LD_StpRate    = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
          LD_TaxRate    = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
          LD_NetFrq     = POLCOM.Net_Frq
          LD_NetFC      = POLCOM.Net_Frq
          LD_ChargesFC  = ROUND(LD_NetFrq * LD_ChargesPct / 100, LI_CurDec)
          LI_Work       = INTEGER(POLCOM.Cur_Code)
          LD_NetLC      = ROUND((POLCOM.Net_Frq * LD_CYRate) + LD_RoundUp, LI_LCDec)
          LD_ChargesLC  = ROUND((LD_ChargesFC   * LD_CYRate) + LD_RoundUp, LI_LCDec)
          LD_DiscountFC = 0
          LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt 
                              THEN 0 
                              ELSE (LI_FixedStp * LD_1CopyLC))
          LD_FixedFC    = ROUND(LD_FixedLC / LD_CYRate, 2).

   IF POLCOM.Disc_Type > "1" THEN DO:     /* Compute Discount */
      IF MONTH(POLCOM.Inception) = MONTH(LD_NextPremium) THEN
         ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1).
      ELSE
         ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))    ).
      IF POLCOM.Disc_Type = "3" OR    /* Renewable Discount */
         (POLCOM.Disc_Type = "2" AND LI_Work = 1) THEN DO:
         IF POLCOM.Disc_Pct = 0 THEN
            ASSIGN LI_Work = INDEX("YHQM", POLCOM.Pay_Frq)
                   LI_Work = INTEGER(ENTRY(LI_Work, "1,2,4,12"))
                   LD_DiscountFC = ROUND(POLCOM.DiscAmt / LI_Work, 0).
         ELSE
            ASSIGN LD_DiscountFC = ROUND(LD_NetFrq * POLCOM.Disc_Pct / 100, 0).
      END.
   END.  
   
   RUN lib\Premium.p (POLCOM.Src_of_Bus, POLCOM.Cur_Code,
                      LD_NetFrq, 
                      INPUT-OUTPUT LD_ChargesFC, 
                      0,        /* Cost */
                      LD_FixedFC,  /* Fixed */
                      LD_StpRate, LD_TaxRate, LI_RoundTo,
                      OUTPUT LD_StampsFC, OUTPUT  LD_TaxFC, OUTPUT  LD_TotalFC).
   DISPLAY {&LIST-4} WITH FRAME Dialog-Frame.
   ENABLE Btn_OK WITH FRAME Dialog-Frame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateAccDocument Dialog-Frame 
PROCEDURE CreateAccDocument :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ACC-DOC:
DO TRANSACTION
   ON ERROR  UNDO ACC-DOC, RETURN "ERROR"
   ON ENDKEY UNDO ACC-DOC, RETURN "ERROR"
   ON QUIT   UNDO ACC-DOC, RETURN "ERROR"
   ON STOP   UNDO ACC-DOC, RETURN "ERROR":

       /* Create A/c Document */
       FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                            AND GLDOCHDR.Station_No  = INTEGER(GC_Station) 
                             NO-LOCK NO-ERROR.
       IF AVAILABLE GLDOCHDR
          THEN LI_DocNo = GLDOCHDR.Doc_No + 1.
          ELSE LI_DocNo = 1.

       ASSIGN LC_Libelle = "Receipt# " + SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>9")) +
                           "/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9")) +
                           " (" + STRING(SUBFYL.Inception,"99/99/9999") + " - " +
                           STRING(SUBFYL.Expiry,"99/99/9999") + ")"
              LD_DiscountLC  = ROUND((SUBFYL.Discount * LD_CYRate) + LD_RoundUp, LI_LCDec).
       RUN CreateDocHdr (LC_Libelle, LI_DocNo).
       IF SUBFYL.Cur_Code = SYSENV.Budget_Cur THEN
          ASSIGN LD_CCTotal    = SUBFYL.FC_Total
                 LD_DiscountCC = SUBFYL.Discount.
       ELSE
          ASSIGN LD_CCTotal    = ROUND(LD_TotalLC    / LD_CCurRate, LI_CCDec)
                 LD_DiscountCC = ROUND(LD_DiscountLC / LD_CCurRate, LI_CCDec).
       /* DEBIT Transaction */
       IF SUBFYL.Pay_Mode = "A" THEN DO:
          FIND ACCOUNTS WHERE ACCOUNTS.PIN     = SUBFYL.Acc_PIN
                          AND ACCOUNTS.PIN_Seq = SUBFYL.Acc_PIN_Seq
                           NO-LOCK NO-ERROR.
          IF NOT AVAILABLE ACCOUNTS THEN DO:
             MESSAGE "A/c: " + TRIM(STRING(SUBFYL.Acc_PIN,">>>>>>>9")) + "-" +
                                   STRING(SUBFYL.Acc_PIN_Seq,"99") + " Not Found"
                VIEW-AS ALERT-BOX ERROR.
             UNDO ACC-DOC, RETURN "ERROR".
          END.
          ASSIGN LD_AccNetFC = (SUBFYL.FC_Total - SUBFYL.Discount)
                 LD_AccNetLC = (SUBFYL.LC_Total - LD_DiscountLC)
                 LD_AccNetCC = (LD_CCTotal - LD_DiscountCC)
                 LI_DocSeq   = 1.
          RUN CreateDocDetail (LI_DocNo, LI_DocSeq, SUBFYL.Acc_PIN, SUBFYL.Acc_PIN_Seq, LC_Libelle, SUBFYL.Cur_Code, SUBFYL.Cur_Code,
                               ACCOUNTS.GL_No, -1, 
                               LD_AccNetFC, 
                               LD_AccNetLC,
                               LD_AccNetCC,
                               LD_AccNetFC).
          /* DEBIT Discount if Any */
          IF SUBFYL.Discount > 0 THEN DO:
             LI_DocSeq = LI_DocSeq + 1.
             RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                                  LC_DiscGLAcc, -1,
                                  LD_DiscountLC,
                                  LD_DiscountLC,
                                  LD_DiscountCC, 
                                  SUBFYL.Discount).
          END.
       END.
       ELSE DO:     /* Non Current A/c Receipts */
          LI_DocSeq = 1.
          RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                               LC_UnpPremAcc, -1, 
                               LD_TotalLC, 
                               LD_TotalLC, 
                               LD_CCTotal, 
                               LD_TotalFC).
       END.

       /* CREDIT Transaction */
       LI_DocSeq = LI_DocSeq + 1.
       RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                            LC_PremIncAcc, 1, 
                            LD_TotalLC, 
                            LD_TotalLC, 
                            LD_CCTotal, 
                            LD_TotalFC).
       FOR EACH T-CESSION WHERE T-CESSION.FacSAR > 0 NO-LOCK:
           RUN insur\GRecFac.p (T-CESSION.Pol_SerNo, SUBFYL.Endors_No).
           IF RETURN-VALUE  <> "" THEN
              UNDO ACC-DOC, RETURN "ERROR".
           FOR EACH T-GLDOCHDR WHERE T-GLDOCHDR.Doc_No > LI_FirstDocNo:
               DELETE T-GLDOCHDR.
           END.
           FIND LAST T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = GC_Fiscal
                                  AND T-GLDOCDET.Station_No  = INTEGER(GC_Station)
                                  AND T-GLDOCDET.Doc_No      = LI_FirstDocNo NO-LOCK NO-ERROR.
           LI_Work = (IF AVAILABLE T-GLDOCDET THEN T-GLDOCDET.Doc_Seq ELSE 0).
           FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Doc_No > LI_FirstDocNo:
               ASSIGN LI_Work = LI_Work + 1
                      T-GLDOCDET.Doc_No   = LI_FirstDocNo
                      T-GLDOCDET.Doc_Seq  = LI_Work
                      T-GLDOCDET.Doc_Date = TODAY.
           END.
       END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDetail Dialog-Frame 
PROCEDURE CreateDocDetail :
/*------------------------------------------------------------------------------
  Purpose:     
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

CREATE T-GLDOCDET.
ASSIGN T-GLDOCDET.Fiscal_Year = GC_Fiscal
       T-GLDOCDET.Station_No  = INTEGER(GC_Station)
       T-GLDOCDET.Doc_No      = PI_DocNo
       T-GLDOCDET.Doc_Seq     = PI_DocSeq
       T-GLDOCDET.Doc_Date    = TODAY
       T-GLDOCDET.Third_Party = (PI_PIN > 0)
       T-GLDOCDET.PIN         = PI_PIN
       T-GLDOCDET.PIN_Seq     = PI_PINSeq
       T-GLDOCDET.GL_No       = PC_GLNO
       T-GLDOCDET.Cur_Code    = PC_AccCur
       T-GLDOCDET.Doc_Libelle = PC_Libelle
       T-GLDOCDET.FC_Amount   = (PD_FCAmt * PI_Sign)
       T-GLDOCDET.LC_Amount   = (PD_LCAmt * PI_Sign)
       T-GLDOCDET.CC_Amount   = (PD_CCAmt * PI_Sign)
       T-GLDOCDET.OC_Amount   = PD_OCAmt
       T-GLDOCDET.Org_Cur     = PC_OrgCur
       T-GLDOCDET.Anl_Status  = ""
       T-GLDOCDET.Formula_ID  = "".

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocHdr Dialog-Frame 
PROCEDURE CreateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Libel AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_DocNo LIKE GLDOCHDR.Doc_No NO-UNDO.

CREATE T-GLDOCHDR.
ASSIGN T-GLDOCHDR.Fiscal_Year  = GC_Fiscal
       T-GLDOCHDR.Station_No   = INTEGER(GC_Station)
       T-GLDOCHDR.Doc_No       = PI_DocNo
       T-GLDOCHDR.Doc_Date     = TODAY
       T-GLDOCHDR.Doc_Source   = "S3"
       T-GLDOCHDR.Doc_Desc     = PC_Libel
       T-GLDOCHDR.LC_Credit    = 0
       T-GLDOCHDR.LC_Debit     = 0
       T-GLDOCHDR.Link_Type    = ""
       T-GLDOCHDR.Link_Refer   = ""
       T-GLDOCHDR.Nbr_Details  = 0
       T-GLDOCHDR.User_No      = GI_UserNo
       T-GLDOCHDR.Balanced     = no
       T-GLDOCHDR.Posted       = no
       T-GLDOCHDR.Reversed     = no
       LI_FirstDocNo = PI_DocNo.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateGRPMBSI Dialog-Frame 
PROCEDURE CreateGRPMBSI :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    
    DEF VAR LI_PrevpolSerno AS INT NO-UNDO.
    DEF VAR LI_RecSeq       AS INT NO-UNDO.

    DO WITH FRAME Dialog-Frame:
        IF PRODUCT.Category <> "H" OR PRODUCT.Group_Pol THEN RETURN "".

       LI_PrevpolSerno = 0.
       FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "2"
                          AND B-POLCOM.Product   = POLCOM.Product
                          AND B-POLCOM.Policy_no = POLCOM.Policy_no 
                          AND B-POLCOM.Und_Yr    = POLCOM.Und_Yr 
                          AND B-POLCOM.Inception = POLCOM.Inception NO-LOCK NO-ERROR.
        IF AVAIL B-POLCOM THEN DO:
            LI_PrevPolSerno = B-POLCOM.Pol_Serno.
        END.

       IF CAN-FIND(FIRST GRPMBSI WHERE GRPMBSI.Grp_SerNo  = LI_PrevPolSerNo NO-LOCK) 
           OR (POLCOM.product = "MDI" AND POLCOM.Str_No = 8) THEN DO: 
           LC_Program = GetProgram("Insur\ReceiptIndCover.p",GL_Develop).
           RUN VALUE(LC_program)(POLCOM.Product, POLCOM.Pol_SerNo, SUBFYL.Issued, POLCOM.Acc_PIN,
                                         LD_StpRate, LD_TaxRate, LI_RoundUp).
       END.

    END.
    RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRICession Dialog-Frame 
PROCEDURE CreateRICession :
/*------------------------------------------------------------------------------
  Purpose: Create Long Term Receipt Anniversary R/I Cessions.
------------------------------------------------------------------------------*/
RI-BLOCK:
FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                   AND CESSION.Policy_No = POLCOM.Policy_No
                   AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                   AND CESSION.CSerNo    = (LI_PrvCess * 100)
                   AND CESSION.Rec_Sign  = "0" NO-LOCK
    ON ERROR  UNDO RI-BLOCK, RETURN "ERROR"
    ON ENDKEY UNDO RI-BLOCK, RETURN "ERROR"
    ON QUIT   UNDO RI-BLOCK, RETURN "ERROR"
    ON STOP   UNDO RI-BLOCK, RETURN "ERROR":

    RUN CheckCession.
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".

    CREATE T-CESSION.
    BUFFER-COPY   CESSION
             TO T-CESSION
         ASSIGN T-CESSION.CSerNo      = POLCOM.Policy_Seq * 100
                T-CESSION.Created_on  = SUBFYL.Issued
                T-CESSION.EndorsNo    = LI_EndorsNo
                T-CESSION.C_Inception = SUBFYL.Inception 
                T-CESSION.C_Expiry    = SUBFYL.Expiry
                T-CESSION.NetPremium  = LD_RINetPrm
                T-CESSION.CessStatus  = "9".    /* Proceed */

    IF T-CESSION.FacSAR > 0 THEN DO:
       FIND LAST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                          AND FACESS.CSerNo    = (LI_PrvCess * 100)
                          AND FACESS.CSign     = 0 NO-LOCK NO-ERROR.
       IF NOT AVAILABLE FACESS THEN RETURN "ERROR".
       FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                         AND FACESS.CSerNo    = (LI_PrvCess * 100)
                         AND FACESS.CSign     = 0 NO-LOCK:
           CREATE T-FACESS.
           BUFFER-COPY   FACESS
                    TO T-FACESS
                ASSIGN T-FACESS.CSerNo      = POLCOM.Policy_Seq * 100
                       T-FACESS.C_Inception = SUBFYL.Inception
                       T-FACESS.C_Expiry    = SUBFYL.Expiry
                       T-FACESS.FCStatus    = "5"   /* Issued */
                       T-FACESS.StatusDate  = SUBFYL.Issued
                       T-FACESS.CededPrem   = ROUND(LD_RINetPrm * FACESS.CededPct / 100, LI_CurDec)
                       T-FACESS.OrgCededPrem = T-FACESS.CededPrem
                       T-FACESS.AckDate     = SUBFYL.Issued
                       T-FACESS.AckReceived = yes
                       T-FACESS.CessNotes   = "Renewal#" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9")) +
                                              ",s/n:" + TRIM(STRING(SUBFYL.Sub_SerNo,">>>>>>>>>9"))
                       T-FACESS.StatusDate  = SUBFYL.Issued.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateSubFyl Dialog-Frame 
PROCEDURE CreateSubFyl :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
CREATE-SUBFYL:
DO TRANSACTION
   ON ERROR  UNDO CREATE-SUBFYL, RETURN "ERROR"
   ON ENDKEY UNDO CREATE-SUBFYL, RETURN "ERROR"
   ON QUIT   UNDO CREATE-SUBFYL, RETURN "ERROR"
   ON STOP   UNDO CREATE-SUBFYL, RETURN "ERROR"
   WITH FRAME Dialog-Frame:

   CREATE SUBFYL.
   ASSIGN SUBFYL.Sub_Type  = ""
          SUBFYL.Product   = GC_UserID
          SUBFYL.Policy_No = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
          SUBFYL.Endors_No = SUBFYL.Policy_No
          SUBFYL.Sub_SerNo = SUBFYL.Policy_No.
   GET-SUBSERNO:
   REPEAT:
      FIND LAST S-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
      LI_SubSerNo = S-SUBFYL.Sub_SerNo + 1.
      ASSIGN SUBFYL.Sub_SerNo = LI_SubSerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND
         LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
   END.

   ASSIGN SUBFYL.Sub_Type    = "3"
          SUBFYL.Product     = POLCOM.Product
          SUBFYL.Policy_No   = POLCOM.Policy_No
          SUBFYL.Endors_No   = LI_EndorsNo
          SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
          SUBFYL.Cur_Code    = POLCOM.Cur_Code
          SUBFYL.Src_of_Bus  = POLCOM.Src_of_Bus
          SUBFYL.PIN         = POLCOM.PIN
          SUBFYL.Inception   = LD_NextPremium
          SUBFYL.Expiry      = LD_Expiry
          SUBFYL.Issued      = TODAY
          SUBFYL.Is_Issued   = yes
          SUBFYL.Sub_Journal = BRANCH.Sub_Journal
          SUBFYL.Sub_Status  = LC_SubStatus
          SUBFYL.Acc_Dest    = PRODUCT.Acc_Dest
          SUBFYL.Agt_Code    = POLCOM.Agt_Code
          SUBFYL.IntrodAgt   = POLCOM.IntrodAgt
          SUBFYL.Com_Rate    = LD_ComRate
          SUBFYL.IntrodComRate = LD_IntComRate
          SUBFYL.Paid_in     = LC_PaidIn
          SUBFYL.Pay_Frq     = POLCOM.Pay_Frq
          SUBFYL.Pay_Mode    = POLCOM.Pay_Mode
          SUBFYL.Who_Pays    = POLCOM.Who_Pays
          SUBFYL.Acc_PIN     = POLCOM.Acc_PIN 
          SUBFYL.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
          SUBFYL.CC_Seq      = POLCOM.CC_Seq.
       
   ASSIGN LL_TaxExempt  = POLCOM.Computation
          LL_StpExempt  = POLCOM.StpExempt
          LD_StpRate    = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
          LD_TaxRate    = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
          LD_NetFrq     = POLCOM.Net_Frq
          LD_ChargesFC  = ROUND(LD_NetFrq * LD_ChargesPct / 100, LI_CurDec)
          LI_Work       = INTEGER(POLCOM.Cur_Code)
          LD_NetLC      = ROUND((POLCOM.Net_Frq * LD_CYRate) + LD_RoundUp, LI_LCDec)
          LD_ChargesLC  = ROUND((LD_ChargesFC   * LD_CYRate) + LD_RoundUp, LI_LCDec)
          LD_DiscountFC = 0
          LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt 
                              THEN 0 
                              ELSE (LI_FixedStp * LD_1CopyLC))
          LD_FixedFC    = ROUND(LD_FixedLC / LD_CYRate, 2).

   IF POLCOM.Disc_Type > "1" THEN DO:     /* Compute Discount */
      IF MONTH(POLCOM.Inception) = MONTH(LD_NextPremium) THEN
         ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1).
      ELSE
         ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))    ).
      IF POLCOM.Disc_Type = "3" OR    /* Renewable Discount */
         (POLCOM.Disc_Type = "2" AND LI_Work = 1) THEN DO:
         IF POLCOM.Disc_Pct = 0 THEN
            ASSIGN LI_Work = INDEX("YHQM", POLCOM.Pay_Frq)
                   LI_Work = INTEGER(ENTRY(LI_Work, "1,2,4,12"))
                   LD_DiscountFC = ROUND(POLCOM.DiscAmt / LI_Work, 0).
         ELSE
            ASSIGN LD_DiscountFC = ROUND(LD_NetFrq * POLCOM.Disc_Pct / 100, 0).
      END.
   END.  
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRIRecords Dialog-Frame 
PROCEDURE DumpRIRecords :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT TO VALUE(LC_Work) PAGED PAGE-SIZE 60 APPEND.
DISPLAY "" SKIP "REINSURANCE CESSIONS:" SKIP(1)
   WITH FRAME RIC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH T-CESSION WHERE T-CESSION.Product   = POLCOM.Product
                     AND T-CESSION.Policy_No = POLCOM.Policy_No
                     AND T-CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                     AND T-CESSION.Rec_Sign  <= "3" NO-LOCK:
    DISPLAY T-CESSION.Product + "/" + trim(String(T-CESSION.Policy_No,">>>>>>>9"))
                                 COLUMN-LABEL "Policy No" FORMAT "X(13)"
            T-CESSION.Pol_SerNo  COLUMN-LABEL "Policy s/n"
            T-CESSION.CSerNo     COLUMN-LABEL "Cession#"
            T-CESSION.Class_Code + "-" + STRING(T-CESSION.Path_Seq,"999")
                                 COLUMN-LABEL "R/I Path" FORMAT "X(8)"
            T-CESSION.Created_on COLUMN-LABEL "Created on"
            T-CESSION.Rec_Type   COLUMN-LABEL "T"
            T-CESSION.Rec_Sign   COLUMN-LABEL "+"
            T-CESSION.CessStatus COLUMN-LABEL "S"
            T-CESSION.NetPremium COLUMN-LABEL "Net Premium"
            T-CESSION.Cur_Code   COLUMN-LABEL "CY"
            T-CESSION.Sum_at_Risk
            T-CESSION.Sum_Insured
            T-CESSION.FacPct     COLUMN-LABEL "Fac%"
            T-CESSION.FacSAR
            T-CESSION.QsPct      COLUMN-LABEL "Q/S%"
            T-CESSION.QsSAR 
            T-CESSION.Risk_ID    COLUMN-LABEL "Risk"
            T-CESSION.Risk_No    COLUMN-LABEL "Risk#"
            T-CESSION.C_Inception 
            T-CESSION.C_Expiry 
            T-CESSION.EndorsNo
       WITH FRAME RIC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.
DISPLAY "" SKIP "FACULTATIVE CESSIONS:" AT 15 SKIP(1)
   WITH FRAME FAC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH T-FACESS WHERE T-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                    AND T-FACESS.CSign     < 3 NO-LOCK:
    DISPLAY T-FACESS.Pol_SerNo AT 15 COLUMN-LABEL "Policy s/n"
            T-FACESS.CSerNo          COLUMN-LABEL "Cession#"
            T-FACESS.CSign           COLUMN-LABEL "+"
            T-FACESS.PIN             COLUMN-LABEL "Carrier"
            T-FACESS.FCStatus        COLUMN-LABEL "S"
            T-FACESS.StatusDate      COLUMN-LABEL "Created on"
            T-FACESS.CededPct        COLUMN-LABEL "Ceded%"
            T-FACESS.CededPrem       COLUMN-LABEL "Ceded Net"
            T-FACESS.ComRate         COLUMN-LABEL "Com%"
            T-FACESS.FxdStp          COLUMN-LABEL "Fixed"
            T-FACESS.OrgCededPrem    COLUMN-LABEL "Org.Ceded Net"
            T-FACESS.DocNo           COLUMN-LABEL "A/c Document"
       WITH FRAME FAC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.

PAGE.
DISPLAY POLCOM 
   WITH FRAME POL-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

PAGE.
DISPLAY "SUBSCRIPTION RECORD:" SKIP(1)
   WITH FRAME SUB-01 DOWN NO-BOX STREAM-IO WIDTH 240.
DISPLAY SUBFYL 
   WITH FRAME SUB-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

PAGE.
DISPLAY "UNPAID RECORD:" SKIP(1)
   WITH FRAME UNP-01 DOWN NO-BOX STREAM-IO WIDTH 240.
DISPLAY UNPAID
   WITH FRAME UNP-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
OUTPUT CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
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
  DISPLAY LC_CYDesc LI_RoundTo LD_NetFC LD_ChargesPct LD_ChargesFC LD_CostFC 
          LD_FixedFC LD_StampsFC LD_TaxFC LD_TotalFC LC_Insured LC_Agent 
          LD_ComRate LC_Notes 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Product POLCOM.Policy_No POLCOM.PolicyName POLCOM.Next_Premium 
          POLCOM.Inception POLCOM.Expiry POLCOM.StpExempt POLCOM.Pay_Frq 
          POLCOM.Computation POLCOM.Disc_Type POLCOM.Disc_Pct POLCOM.DiscAmt 
          POLCOM.InsPIN POLCOM.Agt_Code POLCOM.OldSystem 
      WITH FRAME Dialog-Frame.
  ENABLE LI_RoundTo LD_ChargesPct POLCOM.StpExempt POLCOM.Pay_Frq 
         POLCOM.Computation POLCOM.Disc_Type Btn_Compute Btn_Cancel 
         POLCOM.OldSystem 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IssueReceipt Dialog-Frame 
PROCEDURE IssueReceipt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ISSUE-RECEIPT:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-RECEIPT, RETURN "ERROR"
   ON ENDKEY UNDO ISSUE-RECEIPT, RETURN "ERROR"
   ON QUIT   UNDO ISSUE-RECEIPT, RETURN "ERROR"
   ON STOP   UNDO ISSUE-RECEIPT, RETURN "ERROR"
   WITH FRAME Dialog-Frame:
   FIND CURRENT POLCOM EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
      MESSAGE "Policy Record Currently Locked by Another User" SKIP(1)
              "           Please, Try Sometimes Later."
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO ISSUE-RECEIPT, RETURN "ERROR".
   END.
   ASSIGN POLCOM.Next_Premium
          LD_NextPremium = POLCOM.Next_Premium.
   FIND LAST SUBFYL USE-INDEX SUBSER EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SUBFYL THEN DO:
      MESSAGE "Another Subscription is being Issued Now" SKIP(1)
              "        Please, Try Sometimes Later."
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO ISSUE-RECEIPT, RETURN "ERROR".
   END.
   ASSIGN LI_SubSerNo = SUBFYL.Sub_SerNo + 1.
   FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLGEN THEN DO:
      MESSAGE "Another Premium Receipt is being Issued Now." SKIP(1)
              "         Please, Try Sometimes Later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO ISSUE-RECEIPT, RETURN "ERROR".
   END.
   ASSIGN LC_Collector = (IF POLCOM.Col_Code = "" THEN "%" + POLCOM.Agt_Code ELSE POLCOM.Col_Code)
          LD_Expiry   = LD_NextPremium
          LI_Work     = INDEX("YHQM",POLCOM.Pay_Frq)
          LI_NbrMonth = INTEGER(ENTRY(LI_Work, "12,6,3,1")).
   RUN lib\AddMth.p (INPUT-OUTPUT LD_Expiry, LI_NbrMonth).
   RUN lib\AdjNxtRnwDate.p (POLCOM.Expiry, INPUT-OUTPUT LD_Expiry).

   RUN SetPayMode.
   IF RETURN-VALUE <> "" THEN UNDO ISSUE-RECEIPT, RETURN "ERROR".
   
   IF LL_UseRenewalNos THEN
      ASSIGN POLGEN.Rnw_SeqGen  = POLGEN.Rnw_SeqGen + 1
             LI_EndorsNo        = POLGEN.Rnw_SeqGen.
   ELSE
      ASSIGN POLGEN.End_SeqGen  = POLGEN.End_SeqGen + 1
             LI_EndorsNo        = POLGEN.End_SeqGen.

   RUN CreateSubFyl.
   IF RETURN-VALUE <> "" THEN UNDO ISSUE-RECEIPT, RETURN "ERROR".

   RUN lib\Premium.p (POLCOM.Src_of_Bus, POLCOM.Cur_Code,
                      LD_NetFrq, 
                      INPUT-OUTPUT LD_ChargesFC, 
                      0,        /* Cost */
                      LD_FixedFC,  /* Fixed */
                      LD_StpRate, LD_TaxRate, LI_RoundTo,
                      OUTPUT LD_StampsFC, OUTPUT  LD_TaxFC, OUTPUT  LD_TotalFC).
    LD_ChargesLC  = ROUND((LD_ChargesFC   * LD_CYRate) + LD_RoundUp, LI_LCDec).
    RUN lib\Premium.p (POLCOM.Src_of_Bus, "01",
                       LD_NetLC, 
                       INPUT-OUTPUT LD_ChargesLC, 
                       0,           /* Cost */
                       LD_FixedLC,  /* Fixed */
                       LD_StpRate, LD_TaxRate, LI_Rounding,
                       OUTPUT LD_StampsLC, OUTPUT  LD_TaxLC, OUTPUT  LD_TotalLC).
    ASSIGN SUBFYL.Discount    = LD_DiscountFC
           SUBFYL.AddDiscount = 0
           SUBFYL.FC_Net      = LD_NetFrq
           SUBFYL.FC_Charges  = LD_ChargesFC
           SUBFYL.FC_Cost     = 0
           SUBFYL.FC_Fixed    = LD_FixedFC
           SUBFYL.FC_Stamps   = LD_StampsFC
           SUBFYL.FC_Tax      = LD_TaxFC
           SUBFYL.FC_Total    = LD_TotalFC
           SUBFYL.LC_Net      = LD_NetLC
           SUBFYL.LC_Charges  = LD_ChargesLC
           SUBFYL.LC_Cost     = 0
           SUBFYL.LC_Fixed    = LD_FixedLC
           SUBFYL.LC_Stamps   = LD_StampsLC
           SUBFYL.LC_Tax      = LD_TaxLC
           SUBFYL.LC_Total    = LD_TotalLC
           POLCOM.Next_Premium = SUBFYL.Expiry
           POLCOM.RoundTo      = LI_RoundTo
           POLCOM.ChargesPct   = LD_ChargesPct.
    IF PRODUCT.Long_Term THEN DO:
       IF MONTH(SUBFYL.Inception) = MONTH(POLCOM.Expiry) THEN DO:
          ASSIGN LI_PrvCess  = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)))
                 LI_Work     = (LI_PrvCess + 1) * 100
                 LI_PrvCess  = POLCOM.Policy_Seq
                 POLCOM.Policy_Seq = LI_Work
                 LD_RINetPrm = POLCOM.Net_Premium
                 POLCOM.NextRIPrem = SUBFYL.Expiry.
          RUN CreateRICession.
          IF RETURN-VALUE <> "" THEN
             UNDO ISSUE-RECEIPT, RETURN "ERROR".
       END.
    END.
    
    {insur\AddStamps.i}
    
    CREATE UNPAID.
    ASSIGN UNPAID.ReferCode     = "POL#"
           UNPAID.SerialNo      = SUBFYL.Sub_SerNo
           UNPAID.Product       = POLCOM.Product
           UNPAID.Policy_No     = POLCOM.Policy_No
           UNPAID.ReferNo       = POLCOM.Pol_SerNo
           UNPAID.PIN           = POLCOM.Acc_PIN 
           UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
           UNPAID.Agt_Code      = POLCOM.Agt_Code
           UNPAID.DueDate       = SUBFYL.Issued
           UNPAID.Discount      = SUBFYL.Discount
           LI_Work              = INTEGER(POLCOM.Cur_Code)
           LD_DiscountLC        = ROUND((SUBFYL.Discount * LD_CYRate) + LD_RoundUp, LI_LCDec)
           /* Collector Based on Mode of Payment */
           UNPAID.CollectorCode = LC_Collector
           UNPAID.Col_Code      = POLCOM.Col_Code
           UNPAID.Cur_Code      = POLCOM.Cur_Code
           UNPAID.TotalFC       = SUBFYL.FC_Total
           UNPAID.TotalLC       = SUBFYL.LC_Total
           UNPAID.DiffXchng     = 0.
    CASE SUBFYL.Sub_Status:
         WHEN "P" THEN DO:
              ASSIGN UNPAID.PaidDate    = TODAY
                     UNPAID.PaidFC      = SUBFYL.FC_Total - UNPAID.Discount
                     UNPAID.PaidLC      = SUBFYL.LC_Total - LD_DiscountLC
                     UNPAID.UnclearedFC = 0 
                     UNPAID.UnclearedLC = 0
                     UNPAID.Prm_Status  = "P".
          END.
         WHEN "W" THEN DO:
              ASSIGN UNPAID.PaidDate    = TODAY
                     UNPAID.PaidFC      = SUBFYL.FC_Total - UNPAID.Discount
                     UNPAID.PaidLC      = SUBFYL.LC_Total - LD_DiscountLC
                     UNPAID.UnclearedFC = UNPAID.PaidFC
                     UNPAID.UnclearedLC = UNPAID.PaidLC
                     UNPAID.Prm_Status  = "W".
          END.
         OTHERWISE DO:
              ASSIGN UNPAID.PaidDate = ?
                     UNPAID.PaidFC = 0 UNPAID.PaidLC = 0 UNPAID.UnclearedFC = 0 UNPAID.UnclearedLC = 0
                     UNPAID.Prm_Status  = "U".
          END.
    END CASE.

    RUN CreateGRPMBSI.
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE "Error in policy Covers!"
            VIEW-AS ALERT-BOX ERROR.
        UNDO ISSUE-RECEIPT, RETURN "GRPMBSI".
    END.

    RUN insur\CrPrnDoc.p (BUFFER POLCOM, "03", SUBFYL.Sub_SerNo, "").
    
    RUN CreateAccDocument.
    IF RETURN-VALUE <> "" THEN UNDO ISSUE-RECEIPT, RETURN "ERROR".

    IF UNPAID.Prm_Status = "P" AND 
       SUBFYL.Is_Issued        AND
       SUBFYL.Com_Rate <> 0    AND
       SUBFYL.FC_Net   <> 0    THEN DO:
       RUN insur\CrSubCom.p (BUFFER POLCOM, BUFFER SUBFYL,
                             BUFFER PRODUCT, BUFFER PRODSTR).
       IF RETURN-VALUE <> "" THEN DO:
          MESSAGE "Error:" RETURN-VALUE "Occured while Creating Commission Records!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          UNDO ISSUE-RECEIPT, RETURN "ERROR".
       END.
    END.

    RUN UpdateDocHdr.
    IF RETURN-VALUE <> "" THEN 
       UNDO ISSUE-RECEIPT, RETURN "ERROR".

    IF LL_Facultative THEN DO:
       FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                         AND FACESS.CSerNo    = (POLCOM.Policy_Seq * 100)
                         AND FACESS.CSign     = 0
                         AND FACESS.FCStatus  = "5":    /* Issued */
           ASSIGN FACESS.DocNo = LC_AcDocNo.
       END.
    END.
    CREATE T-SUBFYL.
    BUFFER-COPY   SUBFYL
             TO T-SUBFYL.
    IF LL_RollBack THEN DO:
       ASSIGN LL_Work = no.
       MESSAGE "ROLL-BACK OPTION" SKIP(1)
               "Commit Transaction?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Roll-Back Option..."
        UPDATE LL_Work.
       IF NOT LL_Work THEN DO:
          RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
          RUN DumpRIRecords.
          RUN util\ViewFilD.w (LC_WORK).
          UNDO ISSUE-RECEIPT, RETURN "QUIT".
       END.
    END.
END. /* TRANSACTION */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDueFrom Dialog-Frame 
PROCEDURE PrintDueFrom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    /* Print Due From Advice Now? */
    ASSIGN LL_Work = no.
    MESSAGE "Receipt no:" TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9")) "was Generated" SKIP
            "for Policy:" SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>9")) SKIP
            "From:" STRING(SUBFYL.Inception,"99/99/9999") "To:" STRING(SUBFYL.Expiry,"99/99/9999") SKIP(1)
            "     Would you like to Print the Due From Advice Now?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Print Due From Advice Now?"
     UPDATE LL_Work.
   IF LL_Work THEN DO:
      ASSIGN LC_Work = GC_Dir + "DueFrom.Prn"
             LC_Program = GetProgram("insur\reports\D-DueFrm.w", GL_Develop).
      RUN VALUE(LC_Program) (LC_Work, RECID(T-SUBFYL)).
      RUN util\ViewFilD.w (LC_WORK).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Dialog-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   IF LOOKUP(GC_CoDir, "Nisr") > 0 THEN
      ASSIGN LD_RoundUp = 0 
             LI_LCDec   = 3.
   ELSE
      ASSIGN LD_RoundUp = 0.49
             LI_LCDec   = 0.
   ASSIGN LI_RoundTo = POLCOM.RoundTo
          LD_ChargesPct = POLCOM.ChargesPct.
   RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "NO-POL-CY".
   ASSIGN LI_CurDec = INTEGER(ENTRY(3,LC_Work))
          LC_CYDesc = ENTRY(2, LC_Work)
          LL_Work = no
          LC_Work = ""
          LL_Facultative = no
          LI_MaxEarlyReceipt = 30
          LL_FxdStpExempt = (GC_CoDir <> "ADIR")
          LI_Work = POLCOM.Next_Premium - TODAY.
   RUN lib\CanDoIt.p ("PolCom", "EarlyReceipt", OUTPUT LL_EarlyReceipt).
   RUN lib\SysParam.p ("_SYSTEM.INI", "EARLY-RECEIPT-DAYS", OUTPUT LC_Work).
    IF RETURN-VALUE = "" 
       THEN LI_MaxEarlyReceipt = INTEGER(LC_Work).
    
   IF LI_Work > LI_MaxEarlyReceipt THEN DO:
      LC_Work = "ATTENTION: There's still " + Trim(String(LI_Work, ">>>9")) + " days for Next Receipt Date.".
      IF NOT LL_EarlyReceipt THEN DO:
         MESSAGE "Policy" POLCOM.Product "/" POLCOM.Policy_No "Still have"
                 Trim(String(LI_Work, ">>>9")) + " days till Next RECEIPT." SKIP(1)
                 CAPS(GC_CoDir) "SOP Require that, Receipt Issuance Prior to more than" 
                 Trim(String(LI_MaxEarlyReceipt, ">>>9")) + " days" SKIP
                 "from Next Receipt, should be done by an Authorized User." SKIP(1)
                 "Sorry, You're not Authorized to Issue Next Receipt for this Policy Now." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
   END.
 
   FIND FIRST SYSENV NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   ASSIGN LD_1CopyLC = SYSENV.LC_Fxd_Stp.
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "NO-CC-CY".
   ASSIGN LI_CCDec = INTEGER(ENTRY(3,LC_Work)).

   RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-FIXED-STP", OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN LC_Work = "0".
   LI_FixedStp = INTEGER(LC_Work).

   RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-USE-RNWNO", OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN LC_Work = "no".
   LL_UseRenewalNos = (LC_Work = "yes").

   ASSIGN LI_Rounding = (IF POLCOM.Cur_Code <> "01" 
                            THEN (IF GC_CoDir = "Nisr" THEN 0 ELSE 1)
                            ELSE POLCOM.RoundTo).
   RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_CYRate).
    IF RETURN-VALUE <> "" AND NOT GL_Develop THEN RETURN "ERROR".
   RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
    IF RETURN-VALUE = "ERROR" THEN RETURN "OLD-CY-RATES".

   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN DO:
       MESSAGE "Product:" POLCOM.Product "Not Found!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
   FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code  NO-LOCK NO-ERROR.
    IF NOT AVAILABLE BRANCH THEN DO:
       MESSAGE "Branch:" PRODUCT.Br_Code "Not Found!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
   {insur\SeekProdStr.i}
   /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                   AND PRODSTR.Str_No  = POLCOM.Str_No  NO-LOCK NO-ERROR. */
    IF NOT AVAILABLE PRODSTR THEN DO:
       MESSAGE "Product Strategy:" POLCOM.Str_No "Not Found!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.

   FIND TAXRULES WHERE TAXRULES.Reg_Code = "S"
                   AND TAXRULES.Reg_No   = PRODSTR.Stamp_RegNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TAXRULES THEN DO:
       MESSAGE "Stamps Rule#" PRODSTR.Stamp_RegNo "Not Found!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   LD_StampsRate = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).
         
   FIND TAXRULES WHERE TAXRULES.Reg_Code = "T"
                   AND TAXRULES.Reg_No   = PRODSTR.Tax_RegNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TAXRULES THEN DO:
       MESSAGE "Tax Rule#" PRODSTR.Stamp_RegNo "Not Found!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
   ASSIGN LD_MunTaxRate  = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5))
          LD_NextPremium = POLCOM.Next_Premium.

   RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&UNPAID-PREMIUM}, 
                       (PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                       OUTPUT LC_UnpPremAcc).
    IF RETURN-VALUE = "ERROR" THEN DO:
       MESSAGE "Control A/c: " + {&GL-END-MONTH} + "-" + {&UNPAID-PREMIUM} SKIP
               "Branch: " + PRODUCT.Br_Code + 
               "A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END. 
   RUN lib\GetGLAcc.p ({&TRANSITORY-ACC} , {&PREMIUM-INCOME}, 
                       (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                       OUTPUT LC_PremIncAcc).
    IF RETURN-VALUE = "ERROR" THEN DO:
       MESSAGE "Control A/c: " + {&TRANSITORY-ACC} + "-" + {&PREMIUM-INCOME} SKIP
               "Branch: " + PRODUCT.Br_Code + 
               "A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END. 
   RUN lib\GetGLAcc.p ({&GL-COMMISSION} , {&DUE-DISCOUNTS}, 
                       (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                       OUTPUT LC_DiscGLAcc).
    IF RETURN-VALUE = "ERROR" THEN DO:
       MESSAGE "Control A/c: " + {&GL-COMMISSION} + "-" + {&DUE-DISCOUNTS} SKIP
               "Branch: " + PRODUCT.Br_Code + 
               "A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetNotes Dialog-Frame 
PROCEDURE SetNotes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LI_PolYear  = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
          LD_Expiry   = POLCOM.Next_Premium
          LI_Work     = INDEX("YHQM",POLCOM.Pay_Frq)
          LI_NbrMonth = INTEGER(ENTRY(LI_Work, "12,6,3,1")).
   RUN lib\AddMth.p (INPUT-OUTPUT LD_Expiry, LI_NbrMonth).
   RUN lib\AdjNxtRnwDate.p (POLCOM.Expiry, INPUT-OUTPUT LD_Expiry).
   IF LD_Expiry = POLCOM.Expiry THEN DO:
      ASSIGN LC_Notes = " LAST PREMIUM RECEIPT"
             LC_Notes:BGCOLOR = 12.
   END.
   ELSE DO:
      LC_Notes = " Next Receipt: " + STRING(LD_Expiry, "99/99/9999").
   END.
   IF POLCOM.OldSystem THEN DO:
      RUN lib\DateMDif.p (POLCOM.Inception, LD_Expiry, OUTPUT LI_NMonths).
      LI_PolYear = TRUNCATE(LI_NMonths / 12, 0) + 1.
   END.
   IF POLCOM.Src_of_Bus = "0" AND
      LI_PolYear > 0 THEN DO:
      ASSIGN LD_ComRate = (IF LI_PolYear <= (POLCOM.Com2_Period + 0)
                              THEN POLCOM.Com2_Rate
                              ELSE (IF LI_PolYear <= (POLCOM.Com2_Period + POLCOM.Com3_Period + 0)
                                       THEN POLCOM.Com3_Rate ELSE 0))
             LD_IntComRate = (IF LI_PolYear = 1 THEN POLCOM.IntrodCom[1] ELSE POLCOM.IntrodCom[2]).
   END.
   ELSE DO:
      ASSIGN LD_ComRate    = POLCOM.Com1_Rate
             LD_IntComRate = POLCOM.IntrodCom[1].
   END.
   RUN lib\GetPName.p (POLCOM.InsPIN,   no, OUTPUT LC_Insured).
   RUN lib\GetAName.p (POLCOM.Agt_Code, no, OUTPUT LC_Agent).
   DISPLAY LC_Notes LD_ComRate LC_Insured LC_Agent.
   IF POLCOM.IntrodAgt <> "" THEN DO:
      RUN lib\GetAName.p (POLCOM.IntrodAgt, no, OUTPUT LC_Introducer).
      DISPLAY POLCOM.IntrodAgt LC_Introducer LD_IntComRate.
   END.
   IF POLCOM.Fac_Share > 0 THEN
      DISPLAY POLCOM.Fac_Share.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPayMode Dialog-Frame 
PROCEDURE SetPayMode :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
PAY-MODE:
DO TRANSACTION
   ON ERROR  UNDO PAY-MODE, RETURN "ERROR"
   ON ENDKEY UNDO PAY-MODE, RETURN "ERROR"
   ON QUIT   UNDO PAY-MODE, RETURN "ERROR"
   ON STOP   UNDO PAY-MODE, RETURN "ERROR":
       CASE POLCOM.Pay_Mode:
            WHEN "A" THEN DO:                /* in Account  */
                 ASSIGN LC_SubStatus = "P"          /* Paid     */
                        LC_PaidIn    = "A".         /* In A/c   */
             END.
            WHEN "K" THEN DO:                /* Credit Card */
                 FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.ACC_PIN
                                AND CRCARDS.CC_Seq = POLCOM.CC_Seq NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE CRCARDS THEN DO:
                    ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                           LC_PaidIn    = "0".         /* n/a      */
                    MESSAGE "MISSING C/Card#" + TRIM(STRING(POLCOM.PIN,">>>>>>>9")) + "-" + STRING(POLCOM.CC_Seq,"99") SKIP
                            "Receipt Will be Issued As UNPAID."
                        VIEW-AS ALERT-BOX INFORMATION.
                 END.
                 ELSE DO:
                    IF CRCARDS.CC_Expiry < TODAY THEN DO:
                       ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                              LC_PaidIn    = "0".         /* n/a      */
                       MESSAGE "C/Card#" + TRIM(STRING(POLCOM.PIN,">>>>>>>9")) + "-" + STRING(POLCOM.CC_Seq,"99") SKIP
                               "Expired on:" STRING(CRCARDS.CC_Expiry,"99/99/9999") ", therefore" SKIP
                               "Receipt Will be Issued As UNPAID." SKIP(1)
                        VIEW-AS ALERT-BOX INFORMATION.
                    END.
                    ELSE DO:
                       ASSIGN LC_SubStatus = "W"          /* Waiting  */
                              LC_PaidIn    = "K"          /* Crd/Card */
                              LC_Collector = "_" + CRCARDS.CC_ID.
                    END.
                 END.
             END.
            WHEN "B" THEN DO:                /* Bank Order  */
                  FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
                  IF NOT AVAILABLE BANKS THEN DO:
                     ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                            LC_PaidIn    = "0".         /* n/a      */
                     MESSAGE "MISSING Bank - PIN:" + TRIM(STRING(POLCOM.PIN,">>>>>>>9"))
                        VIEW-AS ALERT-BOX ERROR.
                     UNDO PAY-MODE, RETURN "ERROR".
                  END.
                  ELSE DO:
                     ASSIGN LC_SubStatus = "W"          /* Unpaid   */
                            LC_PaidIn    = "0"          /* n/a      */
                            LC_Collector = "$" + STRING(BANKS.BankNo,"999") +
                                                 STRING(POLCOM.Acc_PIN_Seq,"999").
                  END.
              END.
             OTHERWISE DO:
                  ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                         LC_PaidIn    = "0".         /* n/a      */
              END.
        END CASE. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDocHdr Dialog-Frame 
PROCEDURE UpdateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Balanced AS LOG NO-UNDO.
ASSIGN LL_Balanced = no.
FOR EACH T-GLDOCHDR:
    FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                          AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                          AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
        ASSIGN T-GLDOCHDR.Nbr_Details = T-GLDOCHDR.Nbr_Details + 1.
        IF T-GLDOCDET.LC_Amount < 0
           THEN T-GLDOCHDR.LC_Debit  = T-GLDOCHDR.LC_Debit  - T-GLDOCDET.LC_Amount.
           ELSE T-GLDOCHDR.LC_Credit = T-GLDOCHDR.LC_Credit + T-GLDOCDET.LC_Amount.
    END.
    ASSIGN T-GLDOCHDR.Balanced = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit)
           LL_Balanced = T-GLDOCHDR.Balanced.
END.

IF NOT LL_Balanced THEN RETURN "ERROR".

FOR EACH T-GLDOCHDR NO-LOCK:
    CREATE GLDOCHDR.
    BUFFER-COPY T-GLDOCHDR
             TO   GLDOCHDR.
    ASSIGN LR_RECID = RECID(GLDOCHDR).
    FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                          AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                          AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
        CREATE GLDOCDET.
        BUFFER-COPY T-GLDOCDET
                 TO   GLDOCDET.
    END.
    /* Post Created Document */
    RUN acc\gl\Doc-Post.p (LR_RECID).
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Error [" + RETURN-VALUE + "] Occured While Posting Document!" SKIP(1)
              "Please Inform Data Quest Immediately." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       LC_Work = GC_Dir + "GLDocErr.txt".
       RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
       RUN util\ViewFilD.w (LC_WORK).
       RETURN "ERROR".
    END.
    LC_AcDocNo = GLDOCHDR.Fiscal_Year + "/" + STRING(GLDOCHDR.Station_No,"99") + "/" + 
                 TRIM(STRING(GLDOCHDR.Doc_No,">>>>>>>9")).
END.

FOR EACH T-CESSION NO-LOCK:
    CREATE CESSION.
    BUFFER-COPY T-CESSION
             TO   CESSION.
END.
FOR EACH T-FACESS NO-LOCK:
    LL_Facultative = yes.
    CREATE FACESS.
    BUFFER-COPY T-FACESS
             TO   FACESS.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

