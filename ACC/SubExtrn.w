&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-TRANSOP FOR TRANSOP.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: acc\SubExtrn.w
  Purpose: Create Manual Subscription Record for External Products
------------------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE GovernmentAgency "9900"

/* Parameters Definitions ---                                           */

DEF PARAMETER BUFFER POLCOM     FOR POLCOM.
DEF INPUT PARAMETER PL_SinglePrem AS LOG NO-UNDO.
/*
DEF VAR PL_SinglePrem AS LOG INIT no NO-UNDO.
find FIRST polcom where POLCOM.Rec_Type = "1"
                    and POLCOM.Product = "GRH" 
                    and POLCOM.Policy_No = 1826
                    /* polcom.Pol_SerNo = 32859 */ NO-LOCK NO-ERROR.

{incl\UIBisRun.i}
*/

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LL_Work       AS LOG     NO-UNDO.
DEF VAR LI_RoundUp    AS INT     NO-UNDO.
DEF VAR LI_RoundLC    AS INT     NO-UNDO.
DEF VAR LD_1CopyLC    AS DEC     NO-UNDO.
DEF VAR LD_NetFirst     AS DEC   NO-UNDO.
DEF VAR LD_ChargesFirst AS DEC   NO-UNDO.
DEF VAR LD_CostFirst    AS DEC   NO-UNDO.
DEF VAR LD_FixedFirst   AS DEC   NO-UNDO.
DEF VAR LD_StampsFirst  AS DEC   NO-UNDO.
DEF VAR LD_TaxFirst     AS DEC   NO-UNDO.
DEF VAR LD_TotalFirst   AS DEC   NO-UNDO.
DEF VAR LD_DiscountFC   AS DEC   NO-UNDO.
DEF VAR LC_Collector    AS CHAR  NO-UNDO.
DEF VAR LD_DownPaymFC   AS DEC   NO-UNDO.
DEF VAR LD_DownPaymLC   AS DEC   NO-UNDO.
DEF VAR LD_UnclearedFC  AS DEC   NO-UNDO.
DEF VAR LD_UnclearedLC  AS DEC   NO-UNDO.
DEF VAR LI_StpFrq       AS INT   NO-UNDO.
DEF VAR LI_TaxFrq       AS INT   NO-UNDO.
DEF VAR LI_EndorsNo     AS INT   NO-UNDO.
DEF VAR LD_StpRate      AS DEC   NO-UNDO.
DEF VAR LD_TaxRate      AS DEC   NO-UNDO.
DEF VAR LD_StampsRate   AS DEC   NO-UNDO.
DEF VAR LD_MunTaxRate   AS DEC   NO-UNDO.
DEF VAR LR_DocRecID     AS RECID NO-UNDO.
DEF VAR LC_SubStatus     AS CHAR NO-UNDO.
DEF VAR LC_PaidIn        AS CHAR NO-UNDO.
DEF VAR LI_SubSerNo      AS INT  NO-UNDO.

DEF VAR LL_Marine        AS LOG  NO-UNDO.

DEF VAR LI_RoundMaxFC AS INT NO-UNDO.
DEF VAR LI_RoundMaxLC AS INT NO-UNDO.
DEF VAR LL_Commit     AS LOG  NO-UNDO.
DEF VAR LL_FxdStpExempt AS LOG  NO-UNDO.
DEF VAR LL_EnableExempt AS LOG  NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LD_RoundUp      AS DEC   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.

DEF VAR LI_TransRefNo   AS INT NO-UNDO.

DEF VAR LL_Certificate  AS LOG NO-UNDO.

DEF TEMP-TABLE T-SUBFYL  NO-UNDO LIKE SUBFYL.
DEF BUFFER     B-SUBFYL           FOR SUBFYL.
DEF BUFFER     B-CESSION          FOR CESSION.
DEF BUFFER     B-FACESS           FOR FACESS.

{incl\RollBack.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLCOM

/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME POLCOM.Src_of_Bus POLCOM.Com_Type ~
POLCOM.Fac_Share POLCOM.Product POLCOM.Policy_No POLCOM.Policy_Seq ~
POLCOM.Pol_SerNo POLCOM.PolicyName POLCOM.AB_Ref POLCOM.Inception ~
POLCOM.Expiry POLCOM.Agt_Code POLCOM.IntrodAgt 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME POLCOM.Src_of_Bus ~
POLCOM.Com_Type 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME POLCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME POLCOM
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH POLCOM SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH POLCOM SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME POLCOM


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Src_of_Bus POLCOM.Com_Type 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LC_SubType LD_Inception LD_Expiry ~
LI_Rounding LD_Net LD_Charges LD_Cost LI_Copies LL_StpExempt LD_ComRate ~
LL_TaxExempt Btn_Compute Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Src_of_Bus POLCOM.Com_Type ~
POLCOM.Fac_Share POLCOM.Product POLCOM.Policy_No POLCOM.Policy_Seq ~
POLCOM.Pol_SerNo POLCOM.PolicyName POLCOM.AB_Ref POLCOM.Inception ~
POLCOM.Expiry POLCOM.Agt_Code POLCOM.IntrodAgt 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_SubType LD_Inception LD_Expiry ~
LI_Rounding LD_CnclDate LD_Net LD_NetLC LD_Charges LD_ChargesLC LD_Cost ~
LD_CostLC LI_Copies LD_Fixed LD_FixedLC LD_Stamps LD_StampsLC LL_StpExempt ~
LD_StpCost LD_StpCostLC LD_ComRate LD_Tax LD_TaxLC LL_TaxExempt LD_TaxCost ~
LD_TaxCostLC LD_IntComRate LD_Total LD_TotalLC LC_PolCur LD_PolCurRate ~
LC_LocalCY LC_AgtName LC_IntAgtName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_SubType LD_Inception LD_Expiry LD_CnclDate LD_Net ~
LD_Charges LD_Cost LI_Copies LD_ComRate LD_IntComRate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Compute 
     LABEL "Compute" 
     SIZE 22.4 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Save 
     LABEL "Save" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cWarning AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 49.4 BY 3.52 TOOLTIP "Warning"
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 44.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IntAgtName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 44.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_LocalCY AS CHARACTER FORMAT " X(4)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_PolCur AS CHARACTER FORMAT " X(4)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 11 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Charges AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Charges" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ChargesLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CnclDate AS DATE FORMAT "99/99/9999" 
     LABEL "Refunded Premium Issue Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Expiry"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT ">9.99 %" INITIAL 0 
     LABEL "Com" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Cost AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Policy Cost" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CostLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Expiry AS DATE FORMAT "99/99/9999" 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Expiry"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Fixed AS DECIMAL FORMAT "->>>,>>9.99<" INITIAL 0 
     LABEL "Fixed" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_FixedLC AS DECIMAL FORMAT "->>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Inception AS DATE FORMAT "99/99/9999" 
     LABEL "Endorsement Inception - From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Inception"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_IntComRate AS DECIMAL FORMAT ">9.99 %" INITIAL 0 
     LABEL "Int. Com" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Net AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Net Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_NetLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_PolCurRate AS DECIMAL FORMAT " >>,>>9.999999" INITIAL 0 
     LABEL "@" 
      VIEW-AS TEXT 
     SIZE 17.8 BY .62 TOOLTIP "Exchane Rate"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_Stamps AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Stamps" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_StampsLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_StpCost AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Stamps/Cost" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_StpCostLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Tax AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Tax" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TaxCost AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Tax /Cost" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TaxCostLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TaxLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Total AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_TotalLC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Copies AS INTEGER FORMAT ">>,>>9" INITIAL 2 
     LABEL "#Copies" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.4 BY 1.05 TOOLTIP "Nbr of Copies"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Rounding AS INTEGER FORMAT ">,>>9":U INITIAL 0 
     LABEL "Round to" 
     VIEW-AS FILL-IN 
     SIZE 7.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_SubType AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Endorsement", "1",
"Refund", "7"
     SIZE 16.8 BY 1.67 TOOLTIP "Subscription type"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 134.6 BY 16.33.

DEFINE VARIABLE LL_StpExempt AS LOGICAL INITIAL no 
     LABEL "Exempted from" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.8 BY .76
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_TaxExempt AS LOGICAL INITIAL no 
     LABEL "Exempted from" 
     VIEW-AS TOGGLE-BOX
     SIZE 21 BY .76
     FGCOLOR 0  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Src_of_Bus AT ROW 1.1 COL 97.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted Ref:", "1":U
          SIZE 17.6 BY 1.86 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     LC_SubType AT ROW 2.57 COL 40.6 NO-LABEL
     LD_Inception AT ROW 4.48 COL 38.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_Expiry AT ROW 5.57 COL 38.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Rounding AT ROW 5.57 COL 70.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_CnclDate AT ROW 6.81 COL 38.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_Net AT ROW 6.81 COL 86.8 COLON-ALIGNED HELP
          "Net Premium in Currency" DEBLANK  AUTO-RETURN 
     LD_NetLC AT ROW 6.81 COL 110 COLON-ALIGNED HELP
          "Net Premium in Currency" NO-LABEL
     cWarning AT ROW 8.05 COL 5.6 NO-LABEL
     LD_Charges AT ROW 8.05 COL 86.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ChargesLC AT ROW 8.05 COL 110 COLON-ALIGNED NO-LABEL
     LD_Cost AT ROW 9.29 COL 86.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_CostLC AT ROW 9.29 COL 110 COLON-ALIGNED NO-LABEL
     LI_Copies AT ROW 10.52 COL 70.4 COLON-ALIGNED HELP
          "Fixed Stamps in Currency" DEBLANK  AUTO-RETURN 
     LD_Fixed AT ROW 10.52 COL 86.8 COLON-ALIGNED HELP
          "Fixed Stamps in Currency"
     LD_FixedLC AT ROW 10.52 COL 110 COLON-ALIGNED HELP
          "Fixed Stamps in Currency" NO-LABEL
     LD_Stamps AT ROW 11.76 COL 86.8 COLON-ALIGNED
     LD_StampsLC AT ROW 11.76 COL 110 COLON-ALIGNED NO-LABEL
     LL_StpExempt AT ROW 11.95 COL 58
     LD_StpCost AT ROW 13 COL 86.8 COLON-ALIGNED
     LD_StpCostLC AT ROW 13 COL 110 COLON-ALIGNED NO-LABEL
     LD_ComRate AT ROW 14.19 COL 24.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_Tax AT ROW 14.19 COL 86.8 COLON-ALIGNED
     LD_TaxLC AT ROW 14.19 COL 110 COLON-ALIGNED NO-LABEL
     LL_TaxExempt AT ROW 14.33 COL 62.6
     LD_TaxCost AT ROW 15.38 COL 86.8 COLON-ALIGNED
     LD_TaxCostLC AT ROW 15.38 COL 110 COLON-ALIGNED NO-LABEL
     POLCOM.Com_Type AT ROW 16.62 COL 42 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Net Premium", "",
"Net+Charges", "1":U,
"Net+Charges+Cost", "2":U,
"Gross Premium", "3":U
          SIZE 22 BY 3.24 TOOLTIP "Commission Basis"
          FGCOLOR 4 FONT 4 NO-TAB-STOP 
     LD_IntComRate AT ROW 16.67 COL 24.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_Total AT ROW 16.67 COL 86.8 COLON-ALIGNED HELP
          "Total Premium in Currency"
     LD_TotalLC AT ROW 16.67 COL 110 COLON-ALIGNED HELP
          "Total Premium in Currency" NO-LABEL
     Btn_Compute AT ROW 18 COL 88.8
     Btn_Save AT ROW 18 COL 119.4
     POLCOM.Fac_Share AT ROW 18.24 COL 13 COLON-ALIGNED
          LABEL "Facultative"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 12 FGCOLOR 15 
     Btn_Cancel AT ROW 19.24 COL 119.4
     POLCOM.Product AT ROW 1.05 COL 13 COLON-ALIGNED
          LABEL "Policy no" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_No AT ROW 1.05 COL 21.6 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         CANCEL-BUTTON Btn_Cancel.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Policy_Seq AT ROW 1.05 COL 45.6 COLON-ALIGNED
          LABEL "Yr/Sq" FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 5.8 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Pol_SerNo AT ROW 1.05 COL 81 COLON-ALIGNED
          LABEL "Policy s/n" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.PolicyName AT ROW 1.76 COL 13 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " X(120)"
           VIEW-AS TEXT 
          SIZE 82 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     POLCOM.AB_Ref AT ROW 2.14 COL 113.2 COLON-ALIGNED NO-LABEL FORMAT " X(30)"
           VIEW-AS TEXT 
          SIZE 20 BY .62
          FGCOLOR 1 
     POLCOM.Inception AT ROW 2.48 COL 13 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.AB_Share AT ROW 2.86 COL 113.2 COLON-ALIGNED
          LABEL "o/Share" FORMAT " >>9.999 %"
           VIEW-AS TEXT 
          SIZE 15.2 BY .62
          BGCOLOR 12 FGCOLOR 15 
     POLCOM.Expiry AT ROW 3.14 COL 13 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 11 
     LC_PolCur AT ROW 6 COL 86.8 COLON-ALIGNED
     LD_PolCurRate AT ROW 6 COL 103 COLON-ALIGNED HELP
          "Fixed Stamps in Currency"
     LC_LocalCY AT ROW 6 COL 121.4 COLON-ALIGNED NO-LABEL
     POLCOM.Agt_Code AT ROW 13.43 COL 13 COLON-ALIGNED
          LABEL "Agent" FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 10.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_AgtName AT ROW 13.43 COL 24.2 COLON-ALIGNED NO-LABEL
     POLCOM.IntrodAgt AT ROW 15.81 COL 13 COLON-ALIGNED FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 10.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_IntAgtName AT ROW 15.81 COL 24.2 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 4.33 COL 1.2
     SPACE(0.99) SKIP(0.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Manual Subscription"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-TRANSOP B "?" ? ims TRANSOP
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Ref IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.AB_Share IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       POLCOM.AB_Share:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR BUTTON Btn_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cWarning IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cWarning:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cWarning:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.IntrodAgt IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_IntAgtName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LocalCY IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PolCur IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_SubType IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       LC_SubType:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0=New, 1=Endorsment, 3=Receipt, 6=Pos. Born Dead,  7=Cancellation, 8=Cancellation Bord Dead".

/* SETTINGS FOR FILL-IN LD_Charges IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_ChargesLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CnclDate IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Cost IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_CostLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Expiry IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Fixed IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FixedLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Inception IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_IntComRate IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_Net IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_NetLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_PolCurRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_StampsLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_StpCost IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_StpCostLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Tax IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TaxCost IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TaxCostLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TaxLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Total IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotalLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Copies IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _TblList          = "ims.POLCOM"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Manual Subscription */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Manual Subscription */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Compute MAIN-FRAME
ON CHOOSE OF Btn_Compute IN FRAME MAIN-FRAME /* Compute */
DO:
  RUN Compute.
  IF RETURN-VALUE = "" THEN DO:
     /* DISABLE {&LIST-2}
        WITH FRAME MAIN-FRAME. */
     ASSIGN Btn_Save:SENSITIVE = yes.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-FRAME
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN IssueTrn.
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Error:" RETURN-VALUE "Occured while Issuing Subscription" SKIP(1)
              "         Operation was Aborted!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   FIND CURRENT POLCOM NO-LOCK NO-ERROR.
   IF NOT LL_Commit THEN DO:
      MESSAGE "Subscription was NOT ISSUED" SKIP(1)
              "Due to Roll-Back Option." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   ELSE DO:
      MESSAGE "Subscription was Issued." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Com_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Com_Type MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.Com_Type IN FRAME MAIN-FRAME /* Commission Type */
DO:
   MESSAGE "ATTENTION!" SKIP(1)
           "Commission Basis Cannot be Changed on this Level!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_SubType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SubType MAIN-FRAME
ON VALUE-CHANGED OF LC_SubType IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  IF LC_SubType = "1" THEN DO:
     ASSIGN LD_Inception:LABEL = "Endorsment Inception - From"
            LD_CnclDate = ?
            LD_CnclDate:SENSITIVE = no
            LI_Rounding:SENSITIVE = yes.
  END.
  ELSE DO:
     ASSIGN LD_Inception:LABEL = "Refund Inception - From"
            LD_CnclDate = ?
            LD_CnclDate:SENSITIVE = yes
            LI_Rounding:SENSITIVE = no
            LI_Rounding = 0
            LI_RoundUP  = 0
            LI_RoundLC  = (IF POLCOM.Cur_Code = "01" THEN 0 ELSE LI_RoundLC)
            LI_Rounding:SCREEN-VALUE = "0".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Net
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Net MAIN-FRAME
ON LEAVE OF LD_Net IN FRAME MAIN-FRAME /* Net Premium */
DO:
   ASSIGN LD_Net
          LD_Charges = ROUND(LD_Net * POLCOM.ChargesPct / 100, LI_CurDec).
   DISPLAY LD_Charges WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Rounding
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Rounding MAIN-FRAME
ON LEAVE OF LI_Rounding IN FRAME MAIN-FRAME /* Round to */
DO:
   ASSIGN {&SELF-NAME}
          LI_RoundUp = {&SELF-NAME}
          LI_Work = (IF POLCOM.Cur_Code = "01" THEN LI_RoundMaxLC ELSE LI_RoundMaxFC).
   IF LI_RoundUP > LI_Work THEN DO:
      MESSAGE "Maximum Allowed Rounding Up:" STRING(LI_Work,">>,>>9") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN LI_Rounding = LI_Work.
      DISPLAY LI_Rounding WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   IF POLCOM.Cur_Code = "01"
      THEN ASSIGN LI_RoundLC = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
  /* Get Rounding Data */
  IF POLCOM.Src_of_Bus = "1" THEN
     ASSIGN LI_RoundUp = 0
            LI_RoundLC = 0.
  ELSE DO:
    ASSIGN LC_Work = "01"
           LI_RoundUp = POLCOM.RoundTo
           LI_RoundLC = (IF POLCOM.Cur_Code <> "01" 
                            THEN (IF GC_CoDir = "Nisr" THEN 0 ELSE 1)
                            ELSE POLCOM.RoundTo).
    {insur\GetRound.i LC_WORK         LI_RoundMaxLC}
    {insur\GetRound.i POLCOM.Cur_Code LI_RoundMaxFC}
  END.

  IF LOOKUP(GC_CoDir, "Nisr") > 0 THEN
     ASSIGN LD_RoundUp = 0 
            LI_LCDec   = 3.
  ELSE
     ASSIGN LD_RoundUp = 0.49
            LI_LCDec   = 0.

/* SYSENV */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
  RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-SYSENV-C/Y".
  ASSIGN LD_1CopyLC   = SYSENV.LC_Fxd_Stp
         LL_FxdStpExempt = (GC_CoDir <> "ADIR")
         LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
         LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
         LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
         LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1")).

FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
LL_Marine = (PRODUCT.Category = "M").
FIND BRANCH  WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE BRANCH THEN RETURN "ERROR".
{insur\SeekProdStr.i}
/*FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product 
               AND PRODSTR.Str_No  = POLCOM.Str_No  NO-LOCK NO-ERROR.*/
  IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
  {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
  {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}  

FIND PERSONS WHERE PERSONS.PIN     = POLCOM.PIN     NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
RUN lib\GetCYDes.p("01", no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_LocalCY = ENTRY(2,LC_Work).
       LL_EnableExempt = INDEX("OBI", PERSONS.Gender) > 0 AND 
                         PERSONS.BA_Code >= {&GovernmentAgency}.

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_PolCur = ENTRY(2,LC_Work)
       LI_CurDec = INTEGER(ENTRY(3,LC_Work)).
RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code,OUTPUT LD_PolCurRate).

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

ON ENTRY OF LD_Charges, LD_ComRate, LD_Cost, LD_Expiry, LD_Fixed, 
            LD_Inception, LD_IntComRate, LD_Net, LI_Copies, 
            LI_Rounding, LC_SubType, LD_CnclDate DO:
   ASSIGN Btn_Compute:SENSITIVE = yes
          Btn_Save:SENSITIVE = no.
END.
IF NOT CAN-FIND(FIRST CESSION WHERE CESSION.Product   = POLCOM.Product
                                AND CESSION.Policy_No = POLCOM.Policy_No
                                AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                                AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100) 
                                AND CESSION.Rec_Type  = "1" NO-LOCK) THEN DO:
   RUN ErrMsg("Could Not Find R/I Cession for Policy: " + 
              POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No))). 
   RETURN "ERROR".
END.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   IF POLCOM.Src_of_Bus = "1" THEN
      ASSIGN LD_Charges:SENSITIVE  = no 
             LD_Cost:SENSITIVE     = no
             LI_Rounding           = 0
             LI_Rounding:SENSITIVE = no.
   IF POLCOM.Rec_Type = "2" THEN DO:
      cWarning = "Attention! " + GC_UserID + "," + chr(10) + 
                 "This is an Old Policy Image Business you're writing.".
      DISPLAY cWarning WITH FRAME MAIN-FRAME.
      ENABLE  cWarning WITH FRAME MAIN-FRAME.
   END.
   IF PL_SinglePrem THEN DO:
      DISABLE LD_Expiry WITH FRAME MAIN-FRAME.
   END.
   /* Stamps & Tax Exemption Enabled? */
   IF LL_EnableExempt THEN DO:
      ASSIGN LL_TaxExempt = POLCOM.Computation
             LL_StpExempt = POLCOM.StpExempt.
      ENABLE  LL_StpExempt LL_TaxExempt WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN LL_TaxExempt = POLCOM.Computation
             LL_StpExempt = POLCOM.StpExempt.
      DISABLE LL_StpExempt LL_TaxExempt WITH FRAME MAIN-FRAME.
   END.
   DISPLAY LL_StpExempt LL_TaxExempt  WITH FRAME MAIN-FRAME.

   APPLY "ENTRY" TO LD_Inception.
   WAIT-FOR CHOOSE OF Btn_Cancel
         OR CHOOSE OF Btn_Save.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Compute MAIN-FRAME 
PROCEDURE Compute :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2} LL_StpExempt LL_TaxExempt.
   IF LL_Marine THEN DO:
      IF LD_Inception = ? OR
         LD_Inception <  POLCOM.Inception THEN DO:
         RUN ErrMsg("Invalid Inception Date").
         APPLY "ENTRY" TO LD_Inception.
         RETURN "ERROR".
      END.
   END.
   ELSE DO:
      IF LD_Inception = ? OR
         LD_Inception <  POLCOM.Inception OR
         LD_Inception >= POLCOM.Expiry THEN DO:
         /* IF PRODUCT.Group_Pol = no THEN DO:  /* Delete in March 2000 */ */
         RUN ErrMsg("Invalid Inception Date").
         APPLY "ENTRY" TO LD_Inception.
         RETURN "ERROR".
         /* END. /* Delete in March 2000 */ */
      END.
      IF LD_Expiry = ? OR
         LD_Expiry <  POLCOM.Inception OR
         LD_Expiry <= LD_Inception THEN DO:
         /* IF PRODUCT.Group_Pol = no THEN DO:  /* Delete in March 2000 */ */
         RUN ErrMsg("Invalid Expiry Date").
         APPLY "ENTRY" TO LD_Expiry.
         RETURN "ERROR".
         /* END. /* Delete in March 2000 */ */
      END.
      IF (LD_Expiry - LD_Inception) > 730 AND
         NOT PL_SinglePrem THEN DO:
         MESSAGE "Inception:" STRING(LD_Inception,"99/99/9999") 
                 " and Expiry:" STRING(LD_Expiry,"99/99/9999") SKIP
                 "are Distant more than 2 years!" SKIP(1)
                 "Please Check your Entries" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
   END.
   IF LC_SubType = "1" THEN DO:
      IF LD_Net <= 0 OR
         LD_Charges < 0 THEN DO:
         RUN ErrMsg("Invalid Negative Premium/Charges!").
         APPLY "ENTRY" TO LD_Net.
         RETURN "ERROR".
      END.
      IF LD_Charges > LD_Net THEN DO:
         RUN ErrMsg("Charges are > Net Premium!").
         APPLY "ENTRY" TO LD_Charges.
         RETURN "ERROR".
      END.
   END.
   ELSE DO:
      IF LD_Net >= 0 OR
         LD_Charges > 0 THEN DO:
         RUN ErrMsg("Invalid Positive Premium/Charges!").
         APPLY "ENTRY" TO LD_Net.
         RETURN "ERROR".
      END.
      IF LD_Charges < LD_Net THEN DO:
         RUN ErrMsg("Charges are > Net Premium!").
         APPLY "ENTRY" TO LD_Charges.
         RETURN "ERROR".
      END.
      IF LD_Cost < 0 THEN DO:
         RUN ErrMsg("Invalid Negative Policy Cost!").
         APPLY "ENTRY" TO LD_Cost.
         RETURN "ERROR".
      END.
      IF LD_CnclDate = ? OR
         LD_CnclDate >  TODAY THEN DO:
         RUN ErrMsg("Invalid Refunded Premium Issue Date").
         APPLY "ENTRY" TO LD_CnclDate.
         RETURN "ERROR".
      END.
   END.
   IF LI_Copies < 2 THEN DO:
      
IF (LL_Certificate AND LI_Copies = 0) OR
         NOT LL_Certificate THEN DO:
         RUN ErrMsg("Invalid Nbr. of Copies").
         APPLY "ENTRY" TO LI_Copies.
         RETURN "ERROR".
      END.
   END.
   IF LI_Copies > 9 AND NOT LL_Certificate THEN DO:
      RUN ErrMsg("Maximum #Copies for Regular Contracts is 9").
      APPLY "ENTRY" TO LI_Copies.
      RETURN "ERROR".
   END.

   ASSIGN LI_EndorsNo       = 0.

   /******* Created T-SUBFYL Record ********************/
   ASSIGN LC_Collector = (IF POLCOM.Col_Code = ""
                             THEN "%" + POLCOM.Agt_Code
                             ELSE POLCOM.Col_Code).
   CASE POLCOM.Pay_Mode:
        WHEN "A" THEN DO:                /* in Account  */
             ASSIGN LC_SubStatus = "P"          /* Paid     */
                    LC_PaidIn    = "A".         /* In A/c   */
         END.
        WHEN "K" THEN DO:                /* Credit Card */
             FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.ACC_PIN
                            AND CRCARDS.CC_Seq = POLCOM.CC_Seq NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CRCARDS THEN DO:
                RUN ErrMsg("C/CARD-MISSING").
                RETURN "ERROR".
             END.
             ASSIGN LC_SubStatus = "W"          /* Waiting  */
                    LC_PaidIn    = "K"          /* Crd/Card */
                    LC_Collector = "_" + CRCARDS.CC_ID.
         END.
        WHEN "B" THEN DO:                /* Bank Order  */
             FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
             IF NOT AVAILABLE BANKS THEN DO:
                RUN ErrMsg("BANK-ORDER-BDL").
                RETURN "ERROR".
             END.
             ASSIGN LC_SubStatus = "W"          /* Unpaid   */
                    LC_PaidIn    = "0"          /* n/a      */
                    LC_Collector = "$" + STRING(BANKS.BankNo,"999") +
                                         STRING(POLCOM.Acc_PIN_Seq,"999").
         END.
        OTHERWISE DO:
             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                    LC_PaidIn    = "0".         /* n/a      */
         END.
   END CASE. 

   ASSIGN T-SUBFYL.Sub_Type    = LC_SubType
          T-SUBFYL.Product     = POLCOM.Product
          T-SUBFYL.Policy_No   = POLCOM.Policy_No
          T-SUBFYL.Endors_No   = LI_EndorsNo
          T-SUBFYL.Sub_SerNo   = LI_SubSerNo
          T-SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
          T-SUBFYL.Cur_Code    = POLCOM.Cur_Code
          T-SUBFYL.Src_of_Bus  = POLCOM.Src_of_Bus
          T-SUBFYL.PIN         = POLCOM.PIN
          T-SUBFYL.Inception   = LD_Inception
          T-SUBFYL.Expiry      = LD_Expiry
          T-SUBFYL.Issued      = TODAY
          T-SUBFYL.Is_Issued   = yes
          T-SUBFYL.Sub_Journal = BRANCH.Sub_Journal
          T-SUBFYL.Sub_Status  = LC_SubStatus
          T-SUBFYL.Acc_Dest    = PRODUCT.Acc_Dest
          T-SUBFYL.Agt_Code    = POLCOM.Agt_Code
          T-SUBFYL.IntrodAgt   = POLCOM.IntrodAgt
          T-SUBFYL.Com_Rate    = LD_ComRate
          T-SUBFYL.IntrodComRate = LD_IntComRate
          T-SUBFYL.Paid_in     = LC_PaidIn
          T-SUBFYL.Pay_Frq     = (IF PL_SinglePrem THEN "I" ELSE POLCOM.Pay_Frq)
          T-SUBFYL.Pay_Mode    = POLCOM.Pay_Mode
          T-SUBFYL.Who_Pays    = POLCOM.Who_Pays
          T-SUBFYL.Acc_PIN     = POLCOM.Acc_PIN 
          T-SUBFYL.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
          T-SUBFYL.CC_Seq      = POLCOM.CC_Seq.

   ASSIGN LD_StpRate   = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
          LD_TaxRate   = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate).

   /* MESSAGE LL_StpExempt "-" LL_FxdStpExempt SKIP
           "Value /Copy:" LD_1CopyLC "x" LI_Copies "#Copies" SKIP
           "C/Y Rate:" LD_PolCurRate. */
   ASSIGN LD_NetFirst = LD_Net
          LD_NetLC    = ROUND((LD_NetFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
          LD_DiscountFC = 0
          LD_FixedFirst = (IF LL_StpExempt AND LL_FxdStpExempt THEN 0 ELSE ROUND(LD_1CopyLC * LI_Copies / LD_PolCurRate, LI_CurDec))
          LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt
                              THEN 0 
                              ELSE (LI_Copies * LD_1CopyLC)).

   IF POLCOM.Src_of_Bus = "0" THEN          /* Direct Business */
      ASSIGN LD_ChargesFirst = LD_Charges
             LD_CostFirst    = LD_Cost
             LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
             LD_CostLC       = ROUND((LD_Cost * LD_PolCurRate) + LD_RoundUp, LI_LCDec).
   ELSE
      ASSIGN LD_ChargesFirst = 0
             LD_CostFirst    = 0
             LD_ChargesLC    = 0
             LD_CostLC       = 0.

   IF LD_NetFirst < 0 THEN DO:
      RUN lib\NegPrem.p (POLCOM.Src_of_Bus, 
                         POLCOM.Cur_Code, 
                         LD_NetFirst, 
                         INPUT-OUTPUT LD_ChargesFirst, 
                         LD_CostFirst,
                         INPUT-OUTPUT LD_FixedFirst,
                         LD_StpRate,
                         LD_TaxRate,
                         LI_RoundUp,
                         TODAY,
                         LD_CnclDate,           /* Date of Cancelled Premium */
                         LI_StpFrq,                /* Stamps Declaration Frq */
                         LI_TaxFrq,                /* Tax    Declaration Frq */
                         OUTPUT  LD_StampsFirst,
                         OUTPUT  LD_TaxFirst,
                         OUTPUT  LD_StpCost,
                         OUTPUT  LD_TaxCost,
                         OUTPUT  LD_TotalFirst).

      ASSIGN T-SUBFYL.Sub_Type   = "7"              /* Cancellation */
             LC_SubType        = "7"
             T-SUBFYL.FC_StpCost = LD_StpCost
             T-SUBFYL.FC_TaxCost = LD_TaxCost
             LD_Fixed   = LD_FixedFirst
             LD_Charges = LD_ChargesFirst
             LD_ChargesLC = ROUND((LD_ChargesFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
             LD_Stamps  = LD_StampsFirst + LD_StpCost
             LD_Tax     = LD_TaxFirst    + LD_TaxCost
             LD_Total   = LD_TotalFirst.

      RUN lib\NegPrem.p (POLCOM.Src_of_Bus,
                         "01",
                         LD_NetLC, 
                         INPUT-OUTPUT LD_ChargesLC, 
                         LD_CostLC,
                         INPUT-OUTPUT LD_FixedLC,
                         LD_StpRate,
                         LD_TaxRate,
                         LI_RoundLC,
                         TODAY,
                         LD_CnclDate,           /* Date of Cancelled Premium */
                         LI_StpFrq,                /* Stamps Declaration Frq */
                         LI_TaxFrq,                /* Tax    Declaration Frq */
                         OUTPUT  LD_StampsLC,
                         OUTPUT  LD_TaxLC,
                         OUTPUT  LD_StpCostLC,
                         OUTPUT  LD_TaxCostLC,
                         OUTPUT  LD_TotalLC).
      ASSIGN T-SUBFYL.LC_StpCost = LD_StpCostLC
             T-SUBFYL.LC_TaxCost = LD_TaxCostLC
             LD_StampsLC = LD_StampsLC + LD_StpCostLC
             LD_TaxLC    = LD_TaxLC    + LD_TaxCostLC.

   END.
   ELSE DO:
      ASSIGN LD_TaxCost = 0
             LD_StpCost = 0.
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

      ASSIGN LD_Stamps  = LD_StampsFirst
             LD_Tax     = LD_TaxFirst
             LD_Total   = LD_TotalFirst
             LD_Charges = LD_ChargesFirst
             LD_ChargesLC = ROUND((LD_ChargesFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
             LD_Fixed   = LD_FixedFirst.

      RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                         "01",
                         LD_NetLC, 
                         INPUT-OUTPUT LD_ChargesLC, 
                         LD_CostLC,
                         LD_FixedLC,
                         LD_StpRate,
                         LD_TaxRate,
                         LI_RoundLC,
                         OUTPUT  LD_StampsLC,
                         OUTPUT  LD_TaxLC,
                         OUTPUT  LD_TotalLC).
   END.
   IF POLCOM.Cur_Code = "01" THEN DO:
       ASSIGN LD_NetLC      = LD_NetFirst
              LD_ChargesLC  = LD_ChargesFirst
              LD_CostLC     = LD_CostFirst
              LD_FixedLC    = LD_FixedFirst
              LD_StampsLC   = LD_StampsFirst
              LD_TaxLC      = LD_TaxFirst
              LD_TotalLC    = LD_TotalFirst.
   END.
   ASSIGN T-SUBFYL.Discount    = LD_DiscountFC
          T-SUBFYL.AddDiscount = 0
          T-SUBFYL.FC_Net      = LD_NetFirst
          T-SUBFYL.FC_Charges  = LD_ChargesFirst
          T-SUBFYL.FC_Cost     = LD_CostFirst
          T-SUBFYL.FC_Fixed    = LD_FixedFirst
          T-SUBFYL.FC_Stamps   = LD_StampsFirst
          T-SUBFYL.FC_Tax      = LD_TaxFirst
          T-SUBFYL.FC_Total    = LD_TotalFirst
          T-SUBFYL.LC_Net      = LD_NetLC
          T-SUBFYL.LC_Charges  = LD_ChargesLC
          T-SUBFYL.LC_Cost     = LD_CostLC
          T-SUBFYL.LC_Fixed    = LD_FixedLC
          T-SUBFYL.LC_Stamps   = LD_StampsLC
          T-SUBFYL.LC_Tax      = LD_TaxLC
          T-SUBFYL.LC_Total    = LD_TotalLC
          T-SUBFYL.PrmRefDate  = LD_CnclDate.

  DISPLAY LD_Net LD_NetLC 
          LD_Charges LD_ChargesLC  
          LD_Cost    LD_CostLC 
          LD_Fixed LD_FixedLC 
          LD_Stamps LD_StpCost  LD_StpCostLC LD_StampsLC
          LD_Tax    LD_TaxCost  LD_TaxCostLC LD_TaxLC 
          LD_Total  LD_TotalLC
     WITH FRAME MAIN-FRAME.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTransop MAIN-FRAME 
PROCEDURE CreateTransop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* DISABLE FOR NOW */
   FIND LAST B-TRANSOP WHERE B-TRANSOP.ReferCode = "INV#" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-TRANSOP THEN DO:
      IF LOCKED B-TRANSOP THEN DO:
         MESSAGE "Single Premium Transaction File is Locked" SKIP
                 "by another user, Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      LI_TransRefNo = 1.
   END.
   ELSE DO:
      LI_TransRefNo = B-TRANSOP.TransRef + 1.
   END.
   CREATE TRANSOP.
   ASSIGN TRANSOP.ReferCode = "INV#"
          TRANSOP.TransRef  = LI_TransRefNo
          TRANSOP.Product   = SUBFYL.Product
          TRANSOP.Policy_No = SUBFYL.Policy_No
          TRANSOP.Pol_SerNo = SUBFYL.Pol_SerNo
          TRANSOP.Sub_SerNo = SUBFYL.Sub_SerNo
          TRANSOP.Cur_Code  = SUBFYL.Cur_Code
          TRANSOP.DueDate   = SUBFYL.Inception
          TRANSOP.Issued    = SUBFYL.Issued
          TRANSOP.NetDueFC  = SUBFYL.FC_Net 
          TRANSOP.NetDueLC  = SUBFYL.LC_Net
          TRANSOP.ChargesFC = SUBFYL.FC_Charges + SUBFYL.FC_Cost +
                              SUBFYL.FC_Fixed + SUBFYL.FC_Stamps + SUBFYL.FC_Tax
          TRANSOP.ChargesLC = SUBFYL.LC_Charges + SUBFYL.LC_Cost +
                              SUBFYL.LC_Fixed + SUBFYL.LC_Stamps + SUBFYL.LC_Tax
          TRANSOP.TotalFC   = SUBFYL.FC_Total  
          TRANSOP.TotalLC   = SUBFYL.LC_Total.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRIRecords MAIN-FRAME 
PROCEDURE DumpRIRecords :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Ref AS CHAR NO-UNDO.
OUTPUT TO VALUE(LC_Work) PAGED PAGE-SIZE 60 APPEND.
DISPLAY "" SKIP "REINSURANCE CESSIONS:" SKIP(1)
   WITH FRAME RIC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH CESSION WHERE CESSION.Product     = POLCOM.Product
                     AND CESSION.Policy_No = POLCOM.Policy_No
                  /* AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo */
                     AND CESSION.Rec_Sign  <= "3" NO-LOCK:
    DISPLAY CESSION.Product + "/" + trim(String(CESSION.Policy_No,">>>>>>>9"))
                                 COLUMN-LABEL "Policy No" FORMAT "X(13)"
            CESSION.Pol_SerNo  COLUMN-LABEL "Policy s/n"
            CESSION.CSerNo     COLUMN-LABEL "Cession#"
            CESSION.Class_Code + "-" + STRING(CESSION.Path_Seq,"999")
                                 COLUMN-LABEL "R/I Path" FORMAT "X(8)"
            CESSION.Created_on COLUMN-LABEL "Created on"
            CESSION.Rec_Type   COLUMN-LABEL "T"
            CESSION.Rec_Sign   COLUMN-LABEL "+"
            CESSION.CessStatus COLUMN-LABEL "S"
            CESSION.NetPremium COLUMN-LABEL "Net Premium"
            CESSION.Cur_Code   COLUMN-LABEL "CY"
            CESSION.Sum_at_Risk
            CESSION.Sum_Insured
            CESSION.FacPct     COLUMN-LABEL "Fac%"
            CESSION.FacSAR
            CESSION.QsPct      COLUMN-LABEL "Q/S%"
            CESSION.QsSAR 
            CESSION.Risk_ID    COLUMN-LABEL "Risk"
            CESSION.Risk_No    COLUMN-LABEL "Risk#"
            CESSION.C_Inception 
            CESSION.C_Expiry 
       WITH FRAME RIC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.
DISPLAY "" SKIP "FACULTATIVE CESSIONS:" AT 15 SKIP(1)
   WITH FRAME FAC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                  AND FACESS.CSign     <= 3 NO-LOCK:
    DISPLAY FACESS.Pol_SerNo AT 15 COLUMN-LABEL "Policy s/n"
            FACESS.CSerNo          COLUMN-LABEL "Cession#"
            FACESS.CSign           COLUMN-LABEL "+"
            FACESS.PIN             COLUMN-LABEL "Carrier"
            FACESS.FCStatus        COLUMN-LABEL "S"
            FACESS.StatusDate      COLUMN-LABEL "Created on"
            FACESS.CededPct        COLUMN-LABEL "Ceded%"
            FACESS.CededPrem       COLUMN-LABEL "Ceded Net"
            FACESS.ComRate         COLUMN-LABEL "Com%"
            FACESS.FxdStp          COLUMN-LABEL "Fixed"
            FACESS.OrgCededPrem    COLUMN-LABEL "Org.Ceded Net"
            FACESS.DocNo           COLUMN-LABEL "A/c Document"
       WITH FRAME FAC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.

PAGE.
DISPLAY POLCOM 
   WITH FRAME POL-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

PAGE.
DISPLAY "SUBSCRIPTION RECORD:" SKIP(1)
   WITH FRAME SUB-01 DOWN NO-BOX STREAM-IO WIDTH 240.
FIND SUBFYL WHERE SUBFYL.Sub_SerNo = LI_SubSerNo NO-LOCK NO-ERROR.
IF AVAILABLE SUBFYL THEN DO:
    DISPLAY SUBFYL 
       WITH FRAME SUB-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
    LC_Ref = (IF SUBFYL.FC_Net >= 0 THEN "POL#" ELSE "REF#").
    FIND UNPAID WHERE UNPAID.ReferCode = LC_Ref
                  AND UNPAID.SerialNo  = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE UNPAID THEN DO:
       DISPLAY "UNPAID RECORD:" SKIP(1)
          WITH FRAME UNP-00 DOWN NO-BOX STREAM-IO WIDTH 240.
    END.
    ELSE DO:
       PAGE.
       DISPLAY "UNPAID RECORD:" SKIP(1)
          WITH FRAME UNP-01 DOWN NO-BOX STREAM-IO WIDTH 240.
       DISPLAY UNPAID
          WITH FRAME UNP-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
    END.
END.
IF PL_SinglePrem THEN DO:
   PAGE.
   DISPLAY "SINGLE PREMUM RECORD:" SKIP(1)
      WITH FRAME TRN-01 DOWN NO-BOX STREAM-IO WIDTH 240.
   FIND TRANSOP WHERE TRANSOP.ReferCode = "INV#"
                  AND TRANSOP.TransRef = LI_TransRefNo NO-LOCK NO-ERROR.
   IF AVAILABLE TRANSOP THEN DO:
      DISPLAY TRANSOP 
         WITH FRAME TRN-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
   END.
END.
OUTPUT CLOSE.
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
  DISPLAY LC_SubType LD_Inception LD_Expiry LI_Rounding LD_CnclDate LD_Net 
          LD_NetLC LD_Charges LD_ChargesLC LD_Cost LD_CostLC LI_Copies LD_Fixed 
          LD_FixedLC LD_Stamps LD_StampsLC LL_StpExempt LD_StpCost LD_StpCostLC 
          LD_ComRate LD_Tax LD_TaxLC LL_TaxExempt LD_TaxCost LD_TaxCostLC 
          LD_IntComRate LD_Total LD_TotalLC LC_PolCur LD_PolCurRate LC_LocalCY 
          LC_AgtName LC_IntAgtName 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Src_of_Bus POLCOM.Com_Type POLCOM.Fac_Share POLCOM.Product 
          POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Pol_SerNo POLCOM.PolicyName 
          POLCOM.AB_Ref POLCOM.Inception POLCOM.Expiry POLCOM.Agt_Code 
          POLCOM.IntrodAgt 
      WITH FRAME MAIN-FRAME.
  ENABLE POLCOM.Src_of_Bus LC_SubType LD_Inception LD_Expiry LI_Rounding LD_Net 
         LD_Charges LD_Cost LI_Copies LL_StpExempt LD_ComRate LL_TaxExempt 
         POLCOM.Com_Type Btn_Compute Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrMsg MAIN-FRAME 
PROCEDURE ErrMsg :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Msg AS CHAR NO-UNDO.
MESSAGE PC_Msg
   VIEW-AS ALERT-BOX ERROR.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IssueTrn MAIN-FRAME 
PROCEDURE IssueTrn :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Facultative  AS LOG   NO-UNDO.
DEF VAR LC_AcDocNo      AS CHAR  NO-UNDO.

ISSUE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON STOP   UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO ISSUE-BLOCK, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE POLGEN THEN DO:
      IF LOCKED POLGEN THEN
         UNDO ISSUE-BLOCK, RETURN "GEN-LOCKED".
      UNDO ISSUE-BLOCK, RETURN "GEN-MISSING".
   END.

   FIND CURRENT POLCOM EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN 
      UNDO ISSUE-BLOCK, RETURN "POLCOM-LOCKED".

   ASSIGN LI_EndorsNo         = POLGEN.End_SeqGen   + 1
          POLGEN.End_SeqGen   = LI_EndorsNo
          POLCOM.Endors_No    = LI_EndorsNo
          POLCOM.EndInception = LD_Inception
          LL_Facultative      = no.

   /******* Update R/I Cessions ***************************/
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                      AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100) 
                      AND CESSION.Rec_Type  = "1" NO-LOCK:
       CREATE B-CESSION.
       BUFFER-COPY   CESSION
                TO B-CESSION
            ASSIGN B-CESSION.CSerNo       = LI_EndorsNo
                   B-CESSION.Created_on   = TODAY
                   B-CESSION.EndorsNo     = LI_EndorsNo
                   B-CESSION.C_Inception  = LD_Inception
                   B-CESSION.C_Expiry     = LD_Expiry
                   B-CESSION.NetPremium   = LD_Net
                   B-CESSION.Rec_Sign     = (IF LD_Net > 0 THEN "1" ELSE "2")
                   B-CESSION.CessStatus   = "9"
                   B-CESSION.Rec_Type     = "1".   /* Issued */
   END.

   /******* UPDATE FACULTATIVE Cessions if Any *******************/
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                     AND FACESS.CSerNo    = (POLCOM.Policy_Seq * 100)
                     AND FACESS.FCStatus  > "4" NO-LOCK:    /* Confirmed */
       LL_Facultative = yes.
       CREATE B-FACESS.
       BUFFER-COPY   FACESS
                TO B-FACESS
            ASSIGN B-FACESS.CededPrem   = ROUND(LD_Net * B-FACESS.CededPct / 100, LI_CurDec)
                   B-FACESS.OrgCededPrem = B-FACESS.CededPrem 
                   B-FACESS.CSerNo      = LI_EndorsNo
                   B-FACESS.CSign       = (IF LD_Net > 0 THEN 1 ELSE 2)
                   B-FACESS.C_Expiry    = LD_Expiry
                   B-FACESS.C_Inception = LD_Inception
                   B-FACESS.FCStatus    = "5"                  /* Issued */
                   B-FACESS.StatusDate  = TODAY.
   END.
   
   /******* Created SUBFYL Record ********************/
   ASSIGN LC_Collector = (IF POLCOM.Col_Code = ""
                             THEN "%" + POLCOM.Agt_Code
                             ELSE POLCOM.Col_Code).
   CASE POLCOM.Pay_Mode:
        WHEN "A" THEN DO:                /* in Account  */
             ASSIGN LC_SubStatus = "P"          /* Paid     */
                    LC_PaidIn    = "A".         /* In A/c   */
         END.
        WHEN "K" THEN DO:                /* Credit Card */
             FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.PIN
                            AND CRCARDS.CC_Seq = POLCOM.CC_Seq NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CRCARDS THEN DO:
                RUN ErrMsg ("Credit Card is Missing!").
                UNDO ISSUE-BLOCK, RETURN "C/CARD-MISSING".
             END.
             ASSIGN LC_SubStatus = "U"          /* Waiting  */
                    LC_PaidIn    = "K"          /* Crd/Card */
                    LC_Collector = "_" + CRCARDS.CC_ID.
         END.
        WHEN "B" THEN DO:                /* Bank Order  */
             FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
             IF NOT AVAILABLE BANKS THEN DO:
                RUN ErrMsg ("Banker's Order Bank is Missing!").
                UNDO ISSUE-BLOCK, RETURN "BANK-ORDER-BDL".
             END.
             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                    LC_PaidIn    = "0"          /* n/a      */
                    LC_Collector = "$" + STRING(BANKS.BankNo,"999") +
                                         STRING(POLCOM.Acc_PIN_Seq,"999").
         END.
        OTHERWISE DO:
             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                    LC_PaidIn    = "0".         /* n/a      */
         END.
   END CASE. 
   
   CREATE SUBFYL.
   BUFFER-COPY T-SUBFYL
            TO   SUBFYL
        ASSIGN SUBFYL.Endors_No   = LI_EndorsNo
               SUBFYL.Sub_SerNo   = - ((GI_UserNo * 1000) + INTEGER(GC_Station)).

   GET-SUBSERNO:
   REPEAT:
      FIND LAST B-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
      ASSIGN LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
      SUBFYL.Sub_SerNo   = LI_SubSerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
   END.
               
   {insur\AddStamps.i} 
   IF PL_SinglePrem THEN DO:
      ASSIGN LC_SubStatus = "U"          /* Unpaid   */
             LC_PaidIn    = "0".         /* n/a      */
   END.

   CREATE UNPAID.
   ASSIGN UNPAID.ReferCode     = (IF LC_SubType = "7" THEN "REF#" ELSE "POL#")
          UNPAID.SerialNo      = LI_SubSerNo
          UNPAID.Product       = POLCOM.Product
          UNPAID.Policy_No     = POLCOM.Policy_No
          UNPAID.ReferNo       = POLCOM.Pol_SerNo
          UNPAID.PIN           = POLCOM.Acc_PIN 
          UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
          UNPAID.Agt_Code      = POLCOM.Agt_Code
          UNPAID.DueDate       = SUBFYL.Issued
          UNPAID.Discount      = SUBFYL.Discount
          /* Collector Based on Mode of Payment */
          UNPAID.CollectorCode = LC_Collector
          UNPAID.Col_Code      = POLCOM.Col_Code
          UNPAID.Cur_Code      = POLCOM.Cur_Code
          UNPAID.TotalFC       = SUBFYL.FC_Total /* + SUBFYL.FC_StpCost + SUBFYL.FC_TaxCost */
          UNPAID.TotalLC       = SUBFYL.LC_Total /* + SUBFYL.LC_StpCost + SUBFYL.LC_TaxCost */
          UNPAID.DiffXchng     = 0.

   CASE SUBFYL.Sub_Status:
        WHEN "P" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = UNPAID.TotalFC
                    UNPAID.PaidLC      = UNPAID.TotalLC
                    UNPAID.UnclearedFC = 0 
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = "P".
         END.
        WHEN "W" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = UNPAID.TotalFC
                    UNPAID.PaidLC      = UNPAID.TotalLC
                    UNPAID.UnclearedFC = UNPAID.TotalFC
                    UNPAID.UnclearedLC = UNPAID.TotalLC
                    UNPAID.Prm_Status  = "W".
         END.
        OTHERWISE DO:
             ASSIGN UNPAID.PaidDate    = ?
                    UNPAID.PaidFC      = 0
                    UNPAID.PaidLC      = 0
                    UNPAID.UnclearedFC = 0
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = "U".
         END.
   END CASE.      
   
   /****** IF PAID CREATE COMFYL Record ***********************/
   IF UNPAID.Prm_Status = "P" AND 
      SUBFYL.Is_Issued        AND
      SUBFYL.Com_Rate <> 0    AND
      SUBFYL.FC_Net   <> 0    THEN DO:
      RUN insur\CrSubCom.p (BUFFER POLCOM, 
                            BUFFER SUBFYL,
                            BUFFER PRODUCT,
                            BUFFER PRODSTR).
      IF RETURN-VALUE <> "" THEN DO:
         LC_WORK = RETURN-VALUE.
         UNDO ISSUE-BLOCK, RETURN LC_WORK.
      END.
   END.

   /****** Create Accounting Document *************************/        
   IF SUBFYL.Is_Issued THEN DO:
      RUN insur\GSubAcc.p (BUFFER POLCOM, 
                           BUFFER SUBFYL,
                           BUFFER PRODUCT,
                           LD_DownPaymFC,
                           LD_DownPaymLC,
                           OUTPUT LR_DocRecID).
      IF RETURN-VALUE <> "" THEN DO:
         ASSIGN LC_WORK = RETURN-VALUE.
         UNDO ISSUE-BLOCK, RETURN LC_WORK.
      END.

      IF LL_Facultative THEN DO:
         FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_DocRecID NO-LOCK NO-ERROR.
         IF NOT AVAILABLE GLDOCHDR THEN DO:
            UNDO ISSUE-BLOCK, RETURN "NEW-DOC-NOT-FOUND".
         END.
         LC_AcDocNo = GLDOCHDR.Fiscal_Year + "/" + STRING(GLDOCHDR.Station_No,"99") + "/" + 
                      TRIM(STRING(GLDOCHDR.Doc_No,">>>>>>>9")).
         FOR EACH B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                             AND B-FACESS.CSerNo    = LI_EndorsNo
                             AND B-FACESS.FCStatus  = "5"  /* Issued */
                             AND B-FACESS.StatusDate = TODAY:
             ASSIGN B-FACESS.DocNo = LC_AcDocNo.
         END.
      END.

   END.
      
   IF PL_SinglePrem THEN DO:
      RUN CreateTransop.
   END.
   /****** Create DOCPRINT Record ************************
   IF SUBFYL.Is_Issued THEN DO:
      RUN insur\CrPrnDoc.p (BUFFER POLCOM,
                            "01",         /* Policy/Amendment */
                            SUBFYL.Sub_SerNo,
                            "").
   END.
   */
  LL_Commit = yes.
  IF LL_RollBack THEN DO:
      ASSIGN LL_Commit = no.
      MESSAGE "Commit Transaction?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "RollBack Option..."
       UPDATE LL_Commit.
      IF NOT LL_Commit THEN DO:
         FRAME MAIN-FRAME:VISIBLE = no.
         LC_Work = GC_Dir + "GLDocErr.txt".
         RUN acc\gl\R-AcDoc.p (LR_DocRecID, OUTPUT LC_WORK).
         RUN DumpRIRecords.
         RUN util\ViewFilD.w (LC_WORK).
         FRAME MAIN-FRAME:VISIBLE = yes.
         UNDO ISSUE-BLOCK, LEAVE.
      END.
  END.
END. /* ISSUE-BLOCK */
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
   RUN lib\GetAName.p (POLCOM.Agt_Code, no, OUTPUT LC_AgtName).
   IF POLCOM.IntrodAgt <> "" THEN DO:
      RUN lib\GetAName.p (POLCOM.IntrodAgt, no, OUTPUT LC_IntAgtName).
      LD_IntComRate:SENSITIVE = yes.
   END.
   ASSIGN LL_Certificate = no.
   FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
                AND CODES.Code = "SUPPORTS-CERTIFICATE" NO-LOCK NO-ERROR.
   IF AVAILABLE CODES AND
      LOOKUP(TRIM(POLCOM.Product), CODES.Eng_Full) > 0 THEN
      ASSIGN LL_Certificate = yes.
   IF POLCOM.Src_of_Bus = "1" THEN DO:
      DISPLAY POLCOM.AB_Ref POLCOM.AB_Share.
      ASSIGN LD_StampsRate = 0
             LD_MunTaxRate = 0.      
   END.
   DISPLAY POLCOM.Fac_Share LL_TaxExempt LL_StpExempt.
   ASSIGN LD_Expiry = POLCOM.Expiry.
   IF PL_SinglePrem THEN DO:
      ASSIGN LL_Work = LC_SubType:DISABLE("Refund")
             LL_Work = LC_SubType:REPLACE("Single Premium","","Endorsement")
             LC_SubType = "1".
   END.
   CREATE T-SUBFYL.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

