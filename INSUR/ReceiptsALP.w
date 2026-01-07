&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-SUBFYL FOR SUBFYL.
DEFINE NEW SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.
DEFINE NEW SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: insur\Receipts.w
 Description: Premium Receipts Extraction
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
     Updated: 02/08/2002 to Exclude Products / Renewal Frequencies.
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF
{incl\GetProg.i}

&SCOPED-DEFINE DOCUMENTS-DIR        "_DOCUMENTS-DIR"
&SCOPED-DEFINE GovernmentAgency     "9900"

DEF VAR LC_UserDir      AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.

DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LI_Printed      AS INT  NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM E-STREAM.

DEF VAR LC_Filename AS CHAR  NO-UNDO.
DEF VAR LC_ExportFile AS CHAR NO-UNDO.
DEF VAR LC_FileErr  AS CHAR  NO-UNDO.
DEF VAR LI_Error    AS INT   NO-UNDO.
DEF VAR LC_HdrDate  AS CHAR  NO-UNDO.
DEF VAR LD_1CopyLC  AS DEC   NO-UNDO.
DEF VAR LD_Rate     AS DEC   NO-UNDO.
DEF VAR LC_FilesLoc AS CHAR  NO-UNDO.
DEF VAR LC_Journal  AS CHAR  NO-UNDO.
DEF VAR LD_CYDate   AS DATE  NO-UNDO.
DEF VAR LI_FirstDocNo AS INT NO-UNDO.

DEF VAR LD_CYRates      AS DEC   EXTENT 99 NO-UNDO.
DEF VAR LI_Rounding     AS INT   EXTENT 99 NO-UNDO.
DEF VAR LI_RoundDec     AS INT   EXTENT 99 NO-UNDO.

DEF VAR LI_RoundUp      AS INT   NO-UNDO.
DEF VAR LC_Months       AS CHAR  NO-UNDO.
DEF VAR LI_Month        AS INT   NO-UNDO.
DEF VAR LI_BOMStation   AS INT   NO-UNDO.
DEF VAR LD_NetFrq       AS DEC   NO-UNDO.
DEF VAR LD_ChargesFC    AS DEC   NO-UNDO.
DEF VAR LD_FixedFC      AS DEC   NO-UNDO.
DEF VAR LD_StampsFC     AS DEC   NO-UNDO.
DEF VAR LD_TaxFC        AS DEC   NO-UNDO.
DEF VAR LD_TotalFC      AS DEC   NO-UNDO.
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
DEF VAR LD_ComRate      AS DEC   NO-UNDO.
DEF VAR LD_IntComRate   AS DEC   NO-UNDO.
DEF VAR LI_SubSerNo     AS INT   NO-UNDO.
DEF VAR LD_NextPremium  AS DATE  NO-UNDO.
DEF VAR LD_Expiry       AS DATE  NO-UNDO.
DEF VAR LL_Repeat       AS LOG   NO-UNDO.
DEF VAR LD_CurrentMonth AS DATE  NO-UNDO.
DEF VAR LC_CurrentStatus AS CHAR NO-UNDO.
DEF VAR LC_ErrCYRates   AS CHAR  NO-UNDO.
DEF VAR SEMA-RECID      AS RECID NO-UNDO.
DEF VAR LI_NRec         AS INT   NO-UNDO.
DEF VAR LC_Program      AS CHAR  NO-UNDO.

DEF VAR LI_PrvCess      AS INT   NO-UNDO.
DEF VAR LD_RINetPrm     AS DEC   NO-UNDO.
DEF VAR LD_RIExpiry     AS DATE  NO-UNDO.
DEF VAR LI_FixedStp     AS INT   NO-UNDO.
DEF VAR LL_UseRenewalNos AS LOG  NO-UNDO.
DEF VAR LI_EndorsNo     AS INT   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LI_CCDec        AS INT   NO-UNDO.
DEF VAR LL_OnePayCheck AS LOG NO-UNDO.
DEF VAR LD_OPKDate     AS DATE NO-UNDO.
DEF VAR cProdStr  AS CHAR NO-UNDO.
DEF VAR iStrNo    AS INT NO-UNDO.
DEF VAR LI_Frq    AS INT NO-UNDO.
DEF VAR LD_FrqChg AS DEC NO-UNDO.    /* Frq. Charges */
DEF VAR LD_AnnPIRPrem   AS DEC NO-UNDO.    /* SNA-EAGLE Only */
DEF VAR LD_FrqPIRPrem   AS DEC NO-UNDO.    /* SNA-EAGLE Only */
DEF VAR cExcludeProducts AS CHAR NO-UNDO.  /* List of Products to Exclude */
DEF VAR cExcludeFrequencies AS CHAR NO-UNDO.  /* List of Products to Exclude */
DEF VAR lBASOnly AS LOG NO-UNDO.
DEF VAR lBASProduct   AS LOG NO-UNDO.

DEF NEW SHARED TEMP-TABLE      TT-SUBFYL  LIKE SUBFYL.
DEF NEW SHARED TEMP-TABLE       T-CESSION NO-UNDO LIKE CESSION.
DEF NEW SHARED TEMP-TABLE       T-FACESS  NO-UNDO LIKE FACESS.
DEF BUFFER           B-CESSION         FOR  CESSION.
DEF BUFFER           B-FACESS          FOR  FACESS.

DEF NEW SHARED TEMP-TABLE T-TOTALS NO-UNDO
    FIELD T-Product AS CHAR FORMAT "XXX"
    FIELD T-Cur     AS CHAR FORMAT "XX"
    FIELD Nbr       AS INT  FORMAT ">>>,>>9"
    FIELD Net       AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Charges   AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Cost      AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Fixed     AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Stamps    AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Tax       AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Total     AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    INDEX T-TOTALS  IS PRIMARY UNIQUE T-Product T-Cur
    INDEX T-BYCUR   T-Cur T-Product.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME DOC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-GLDOCHDR T-GLDOCDET T-SUBFYL POLCOM ~
CURRENCY T-TOTALS PRODUCT

/* Definitions for BROWSE DOC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-DOC-BRW T-GLDOCHDR.Doc_Date ~
T-GLDOCHDR.Fiscal_Year T-GLDOCHDR.Station_No T-GLDOCHDR.Doc_No ~
T-GLDOCHDR.Balanced T-GLDOCHDR.Nbr_Details T-GLDOCDET.Doc_Seq ~
T-GLDOCDET.Doc_Libelle T-GLDOCDET.GL_No T-GLDOCDET.PIN T-GLDOCDET.PIN_Seq ~
T-GLDOCDET.Third_Party T-GLDOCDET.Cur_Code T-GLDOCDET.Org_Cur ~
T-GLDOCDET.OC_Amount T-GLDOCDET.LC_Amount T-GLDOCDET.FC_Amount ~
T-GLDOCDET.CC_Amount 
&Scoped-define ENABLED-FIELDS-IN-QUERY-DOC-BRW 
&Scoped-define QUERY-STRING-DOC-BRW FOR EACH T-GLDOCHDR NO-LOCK, ~
      EACH T-GLDOCDET OF T-GLDOCHDR NO-LOCK
&Scoped-define OPEN-QUERY-DOC-BRW OPEN QUERY DOC-BRW FOR EACH T-GLDOCHDR NO-LOCK, ~
      EACH T-GLDOCDET OF T-GLDOCHDR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DOC-BRW T-GLDOCHDR T-GLDOCDET
&Scoped-define FIRST-TABLE-IN-QUERY-DOC-BRW T-GLDOCHDR
&Scoped-define SECOND-TABLE-IN-QUERY-DOC-BRW T-GLDOCDET


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
T-SUBFYL.Product +  "/"  + Trim(String(T-SUBFYL.Policy_No,">>>>>>>9")) ~
T-SUBFYL.Inception T-SUBFYL.Expiry T-SUBFYL.Pay_Frq CURRENCY.Cur_Short ~
T-SUBFYL.FC_Total T-SUBFYL.FC_Net T-SUBFYL.FC_Charges ~
T-SUBFYL.FC_Stamps + T-SUBFYL.FC_Fixed T-SUBFYL.FC_Tax T-SUBFYL.LC_Net ~
T-SUBFYL.LC_Charges T-SUBFYL.LC_Stamps + T-SUBFYL.LC_Fixed T-SUBFYL.LC_Tax ~
T-SUBFYL.LC_Total T-SUBFYL.Sub_Journal T-SUBFYL.Acc_Dest ~
T-SUBFYL.Sub_Status T-SUBFYL.Who_Pays T-SUBFYL.Acc_PIN T-SUBFYL.Acc_PIN_Seq ~
T-SUBFYL.CC_Seq T-SUBFYL.Discount T-SUBFYL.Agt_Code T-SUBFYL.Com_Rate ~
T-SUBFYL.FC_Net * 1 POLCOM.Net_Frq T-SUBFYL.FC_FrqChg POLCOM.Issued ~
(IF Num-Entries (T-SUBFYL.IntrodAgt)  > 1 THEN  ENTRY(2,T-SUBFYL.IntrodAgt) ELSE "") ~
(IF Num-Entries (T-SUBFYL.IntrodAgt)  > 1 THEN  ENTRY(3,T-SUBFYL.IntrodAgt) ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-SUBFYL NO-LOCK, ~
      EACH POLCOM OF T-SUBFYL NO-LOCK, ~
      EACH CURRENCY OF T-SUBFYL NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-SUBFYL NO-LOCK, ~
      EACH POLCOM OF T-SUBFYL NO-LOCK, ~
      EACH CURRENCY OF T-SUBFYL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-SUBFYL POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-SUBFYL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for BROWSE TOT-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-TOT-BRW PRODUCT.Prod_Desc CURRENCY.Cur_Short T-TOTALS.Nbr T-TOTALS.Net[1] T-TOTALS.Charges[1] T-TOTALS.Stamps[1] T-TOTALS.Tax[1] T-TOTALS.Total[1] T-TOTALS.Net[2] T-TOTALS.Charges[2] T-TOTALS.Stamps[2] T-TOTALS.Tax[2] T-TOTALS.Total[2]   
&Scoped-define ENABLED-FIELDS-IN-QUERY-TOT-BRW   
&Scoped-define SELF-NAME TOT-BRW
&Scoped-define QUERY-STRING-TOT-BRW FOR EACH T-TOTALS NO-LOCK, ~
                EACH PRODUCT  WHERE PRODUCT.Product = T-TOTALS.T-Product NO-LOCK, ~
                EACH CURRENCY WHERE CURRENCY.Cur_Code = T-TOTALS.T-Cur NO-LOCK
&Scoped-define OPEN-QUERY-TOT-BRW OPEN QUERY {&SELF-NAME}      FOR EACH T-TOTALS NO-LOCK, ~
                EACH PRODUCT  WHERE PRODUCT.Product = T-TOTALS.T-Product NO-LOCK, ~
                EACH CURRENCY WHERE CURRENCY.Cur_Code = T-TOTALS.T-Cur NO-LOCK.
&Scoped-define TABLES-IN-QUERY-TOT-BRW T-TOTALS PRODUCT CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-TOT-BRW T-TOTALS
&Scoped-define SECOND-TABLE-IN-QUERY-TOT-BRW PRODUCT
&Scoped-define THIRD-TABLE-IN-QUERY-TOT-BRW CURRENCY


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Cancel Bn_Extract CB_Months LI_Year ~
LC_ProcessStatus MAIN-BRW TOT-BRW 
&Scoped-Define DISPLAYED-OBJECTS CB_Months LI_Year LD_FromDate LD_ToDate ~
LC_ProcessStatus LC_ProdName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_PHolder LC_PHolder 
&Scoped-define List-2 CB_Months LI_Year LD_FromDate 
&Scoped-define List-6 LC_ProdName REP-MSG1 REP-MSG2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Commit 
     LABEL "Commit Premium Receipts":L 
     SIZE 38.4 BY 1.24 TOOLTIP "Commit Extraction"
     FONT 4.

DEFINE BUTTON Bn_Extract 
     LABEL "&Extract Premium Receipts":L 
     SIZE 28.8 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Generate 
     LABEL "Generate Accounting":L 
     SIZE 38.4 BY 1.24 TOOLTIP "Generate Accounting Transactions"
     FONT 4.

DEFINE BUTTON Bn_Print 
     LABEL "&Print Bordereaux":L 
     SIZE 19 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_PrintReceipts 
     LABEL "&Print Receipts":L 
     SIZE 19 BY 1.24
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Quit Process"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 23.8 BY 1 TOOLTIP "Receipts of Month"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_MSG AS CHARACTER FORMAT "X(256)":U INITIAL "   Policy Exipres with this Receipt" 
     VIEW-AS FILL-IN 
     SIZE 48.4 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_PHolder AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 68.2 BY 1.05 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdName AS CHARACTER FORMAT " X(256)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 50 BY .62
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Issue Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Up to" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PHolder AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "P/Holder" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 50 BY .62
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 50 BY .62
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProcessStatus AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Not Yet Extracted", " ",
"Receipts Extracted", "0",
"Subscriptions Created", "1",
"Accounting Done", "2"
     SIZE 34.2 BY 3.62 TOOLTIP "Process Status"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 143 BY 1.57
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 143 BY 6.38.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.8 BY 4.38.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY DOC-BRW FOR 
      T-GLDOCHDR, 
      T-GLDOCDET SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      T-SUBFYL, 
      POLCOM, 
      CURRENCY SCROLLING.

DEFINE QUERY TOT-BRW FOR 
      T-TOTALS, 
      PRODUCT, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DOC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DOC-BRW MAIN-FRAME _STRUCTURED
  QUERY DOC-BRW NO-LOCK DISPLAY
      T-GLDOCHDR.Doc_Date COLUMN-LABEL "Docum.date" FORMAT "99/99/9999":U
      T-GLDOCHDR.Fiscal_Year FORMAT "9999":U
      T-GLDOCHDR.Station_No COLUMN-LABEL "St#" FORMAT "9999":U
      T-GLDOCHDR.Doc_No COLUMN-LABEL "Folio No" FORMAT ">>>>>>9":U
      T-GLDOCHDR.Balanced COLUMN-LABEL "Bal?" FORMAT "yes/no":U
      T-GLDOCHDR.Nbr_Details COLUMN-LABEL "#Det" FORMAT ">>9":U
      T-GLDOCDET.Doc_Seq FORMAT ">>9":U
      T-GLDOCDET.Doc_Libelle FORMAT "X(50)":U
      T-GLDOCDET.GL_No COLUMN-LABEL "G/Ledger No" FORMAT "99-999-99.9":U
      T-GLDOCDET.PIN COLUMN-LABEL "A/c  PIN" FORMAT ">>>>>>>9":U
      T-GLDOCDET.PIN_Seq COLUMN-LABEL "A#" FORMAT ">9":U
      T-GLDOCDET.Third_Party COLUMN-LABEL "3rd" FORMAT "yes/no":U
      T-GLDOCDET.Cur_Code COLUMN-LABEL "A.Cy" FORMAT "99":U
      T-GLDOCDET.Org_Cur COLUMN-LABEL "O.Cy" FORMAT "99":U
      T-GLDOCDET.OC_Amount FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-GLDOCDET.LC_Amount FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-GLDOCDET.FC_Amount FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-GLDOCDET.CC_Amount FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142 BY 9.86
         BGCOLOR 8 FGCOLOR 1 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-SUBFYL.Product +  "/"  + Trim(String(T-SUBFYL.Policy_No,">>>>>>>9")) COLUMN-LABEL "Policy No" FORMAT "X(21)":U
      T-SUBFYL.Inception COLUMN-LABEL "     Inception" FORMAT "99/99/9999":U
      T-SUBFYL.Expiry COLUMN-LABEL "  Expiry date" FORMAT "99/99/9999":U
      T-SUBFYL.Pay_Frq COLUMN-LABEL "Frq" FORMAT " !":U
      CURRENCY.Cur_Short COLUMN-LABEL " F.C/Y" FORMAT "X(4)":U
            WIDTH 6.6 COLUMN-FGCOLOR 3 LABEL-FGCOLOR 14 LABEL-BGCOLOR 7
      T-SUBFYL.FC_Total COLUMN-LABEL "Total Premium /FC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      T-SUBFYL.FC_Net COLUMN-LABEL "Net Premium /FC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-SUBFYL.FC_Charges COLUMN-LABEL "Charges /FC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-SUBFYL.FC_Stamps + T-SUBFYL.FC_Fixed COLUMN-LABEL "Stamps /FC" FORMAT "->>>,>>>,>>>,>>9.99":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      T-SUBFYL.FC_Tax COLUMN-LABEL "Tax /FC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      T-SUBFYL.LC_Net COLUMN-LABEL "Net Premium /LC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      T-SUBFYL.LC_Charges COLUMN-LABEL "Charges /LC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      T-SUBFYL.LC_Stamps + T-SUBFYL.LC_Fixed COLUMN-LABEL "Stamps /LC" FORMAT "->>>,>>>,>>>,>>9.99":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 14
      T-SUBFYL.LC_Tax COLUMN-LABEL "Tax /LC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 14
      T-SUBFYL.LC_Total COLUMN-LABEL "Total Premium /LC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9 LABEL-BGCOLOR 14
      T-SUBFYL.Sub_Journal COLUMN-LABEL "Jrn" FORMAT "XX":U LABEL-FGCOLOR 14 LABEL-BGCOLOR 7
      T-SUBFYL.Acc_Dest COLUMN-LABEL "AD" FORMAT "XX":U LABEL-FGCOLOR 14 LABEL-BGCOLOR 7
      T-SUBFYL.Sub_Status COLUMN-LABEL "St" FORMAT "X(1)":U
      T-SUBFYL.Who_Pays COLUMN-LABEL "W" FORMAT "X(1)":U
      T-SUBFYL.Acc_PIN COLUMN-LABEL "Payer PIN" FORMAT ">>>>>>>9":U
      T-SUBFYL.Acc_PIN_Seq COLUMN-LABEL "A#" FORMAT ">>":U
      T-SUBFYL.CC_Seq COLUMN-LABEL "CC" FORMAT ">>":U
      T-SUBFYL.Discount COLUMN-LABEL "Discount /FC" FORMAT "->>>,>>>,>>9.99<":U
      T-SUBFYL.Agt_Code FORMAT "x(4)":U
      T-SUBFYL.Com_Rate COLUMN-LABEL "Com. %" FORMAT ">9.99 %":U
      T-SUBFYL.FC_Net * 1 COLUMN-LABEL "Issue Net Prem." FORMAT ">>>,>>>,>>9.99<":U
      POLCOM.Net_Frq COLUMN-LABEL "Policy Net Freqncy" FORMAT ">,>>>,>>>,>>9.99<":U
      T-SUBFYL.FC_FrqChg FORMAT "->>>,>>>,>>>,>>9.99<":U
      POLCOM.Issued COLUMN-LABEL "  Issue Date" FORMAT "99/99/9999":U
      (IF Num-Entries (T-SUBFYL.IntrodAgt)  > 1 THEN  ENTRY(2,T-SUBFYL.IntrodAgt) ELSE "") COLUMN-LABEL "Collect" FORMAT "X(5)":U
      (IF Num-Entries (T-SUBFYL.IntrodAgt)  > 1 THEN  ENTRY(3,T-SUBFYL.IntrodAgt) ELSE "") COLUMN-LABEL "Dispatch" FORMAT "X(5)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142 BY 9.86
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "Premium Receipts by Product".

DEFINE BROWSE TOT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TOT-BRW MAIN-FRAME _FREEFORM
  QUERY TOT-BRW DISPLAY
      PRODUCT.Prod_Desc   LABEL "Product" FORMAT "X(27)"   COLUMN-FGCOLOR 4
    CURRENCY.Cur_Short  LABEL " F.C/Y"   FORMAT "X(4)"    
                        COLUMN-FGCOLOR 3 LABEL-BGCOLOR 7 LABEL-FGCOLOR 14  
    T-TOTALS.Nbr        LABEL "Nbr"     FORMAT ">>>,>>9" COLUMN-FGCOLOR 1
    T-TOTALS.Net[1]     LABEL "Net /FC" FORMAT ">>>,>>>,>>>,>>9.99<" 
                        COLUMN-FGCOLOR 1 LABEL-BGCOLOR 15 LABEL-FGCOLOR 1
    T-TOTALS.Charges[1] LABEL "Charges/FC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 1 LABEL-BGCOLOR 15 LABEL-FGCOLOR 1
    T-TOTALS.Stamps[1]  LABEL "Stamps /FC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 4 LABEL-BGCOLOR 15 LABEL-FGCOLOR 4
    T-TOTALS.Tax[1]     LABEL "Tax /FC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 4 LABEL-BGCOLOR 15 LABEL-FGCOLOR 4
    T-TOTALS.Total[1]   LABEL "Total /FC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 9 LABEL-BGCOLOR 15 LABEL-FGCOLOR 9
    T-TOTALS.Net[2]     LABEL "Net /LC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 1 LABEL-BGCOLOR 14 LABEL-FGCOLOR 1
    T-TOTALS.Charges[2] LABEL "Charges/LC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 1 LABEL-BGCOLOR 14 LABEL-FGCOLOR 1
    T-TOTALS.Stamps[2]  LABEL "Stamps /LC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 4 LABEL-BGCOLOR 14 LABEL-FGCOLOR 4
    T-TOTALS.Tax[2]     LABEL "Tax /LC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 4 LABEL-BGCOLOR 14 LABEL-FGCOLOR 4
    T-TOTALS.Total[2]   LABEL "Total /LC" FORMAT ">>>,>>>,>>>,>>9.99<"
                        COLUMN-FGCOLOR 9 LABEL-BGCOLOR 14 LABEL-FGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142 BY 5.76
         FONT 4 TOOLTIP "Receipts Totals by Product / Currency".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Cancel AT ROW 1.29 COL 138.2
     Bn_Extract AT ROW 1.33 COL 105.4 HELP
          "Start Extraction"
     CB_Months AT ROW 1.38 COL 10.8 COLON-ALIGNED
     LI_Year AT ROW 1.38 COL 42.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_FromDate AT ROW 1.38 COL 65.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 1.38 COL 87.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Bn_Print AT ROW 2.86 COL 105.4 HELP
          "Start Extraction"
     Bn_PrintReceipts AT ROW 2.86 COL 124.8 HELP
          "Start Extraction"
     LC_ProcessStatus AT ROW 3.57 COL 69.6 NO-LABEL
     Bn_Commit AT ROW 4.43 COL 105.4 HELP
          "Start Extraction"
     Bn_Generate AT ROW 6.1 COL 105.4 HELP
          "Start Extraction"
     MAIN-BRW AT ROW 7.67 COL 1.8
     DOC-BRW AT ROW 7.67 COL 1.8
     LI_PHolder AT ROW 17.71 COL 10.2 COLON-ALIGNED
     LC_PHolder AT ROW 17.71 COL 23.8 COLON-ALIGNED NO-LABEL
     LC_MSG AT ROW 17.71 COL 93.4 COLON-ALIGNED NO-LABEL
     TOT-BRW AT ROW 18.91 COL 1.8
     LC_ProdName AT ROW 2.81 COL 15.2 COLON-ALIGNED
     REP-MSG1 AT ROW 3.48 COL 15.2 COLON-ALIGNED
     REP-MSG2 AT ROW 4.19 COL 15.2 COLON-ALIGNED
     RECT-2 AT ROW 1.14 COL 1.6
     RECT-1 AT ROW 1.14 COL 1.6
     RECT-3 AT ROW 3.14 COL 68.2
     " Status" VIEW-AS TEXT
          SIZE 7.4 BY .67 AT ROW 2.81 COL 69.2
          FONT 4
     SPACE(68.59) SKIP(21.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Insurance Monthly Premium Receipts":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: B-SUBFYL B "?" ? ims SUBFYL
      TABLE: T-GLDOCDET T "NEW SHARED" NO-UNDO ims GLDOCDET
      TABLE: T-GLDOCHDR T "NEW SHARED" NO-UNDO ims GLDOCHDR
      TABLE: T-SUBFYL T "NEW SHARED" NO-UNDO ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_Generate MAIN-FRAME */
/* BROWSE-TAB DOC-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB TOT-BRW LC_MSG MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Commit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Generate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrintReceipts IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Months IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE DOC-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       DOC-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR FILL-IN LC_MSG IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_MSG:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PHolder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_PHolder:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdName IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PHolder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LI_PHolder:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Year IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 5
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME MAIN-FRAME       = TRUE
       MAIN-BRW:COLUMN-MOVABLE IN FRAME MAIN-FRAME         = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       TOT-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DOC-BRW
/* Query rebuild information for BROWSE DOC-BRW
     _TblList          = "Temp-Tables.T-GLDOCHDR,Temp-Tables.T-GLDOCDET OF Temp-Tables.T-GLDOCHDR"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-GLDOCHDR.Doc_Date
"T-GLDOCHDR.Doc_Date" "Docum.date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = Temp-Tables.T-GLDOCHDR.Fiscal_Year
     _FldNameList[3]   > Temp-Tables.T-GLDOCHDR.Station_No
"T-GLDOCHDR.Station_No" "St#" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-GLDOCHDR.Doc_No
"T-GLDOCHDR.Doc_No" "Folio No" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-GLDOCHDR.Balanced
"T-GLDOCHDR.Balanced" "Bal?" ? "logical" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-GLDOCHDR.Nbr_Details
"T-GLDOCHDR.Nbr_Details" "#Det" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   = Temp-Tables.T-GLDOCDET.Doc_Seq
     _FldNameList[8]   = Temp-Tables.T-GLDOCDET.Doc_Libelle
     _FldNameList[9]   > Temp-Tables.T-GLDOCDET.GL_No
"T-GLDOCDET.GL_No" "G/Ledger No" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > Temp-Tables.T-GLDOCDET.PIN
"T-GLDOCDET.PIN" "A/c  PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > Temp-Tables.T-GLDOCDET.PIN_Seq
"T-GLDOCDET.PIN_Seq" "A#" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > Temp-Tables.T-GLDOCDET.Third_Party
"T-GLDOCDET.Third_Party" "3rd" ? "logical" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > Temp-Tables.T-GLDOCDET.Cur_Code
"T-GLDOCDET.Cur_Code" "A.Cy" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[14]   > Temp-Tables.T-GLDOCDET.Org_Cur
"T-GLDOCDET.Org_Cur" "O.Cy" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[15]   = Temp-Tables.T-GLDOCDET.OC_Amount
     _FldNameList[16]   = Temp-Tables.T-GLDOCDET.LC_Amount
     _FldNameList[17]   = Temp-Tables.T-GLDOCDET.FC_Amount
     _FldNameList[18]   = Temp-Tables.T-GLDOCDET.CC_Amount
     _Query            is NOT OPENED
*/  /* BROWSE DOC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-SUBFYL,ims.POLCOM OF Temp-Tables.T-SUBFYL,ims.CURRENCY OF Temp-Tables.T-SUBFYL"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"T-SUBFYL.Product +  ""/""  + Trim(String(T-SUBFYL.Policy_No,"">>>>>>>9""))" "Policy No" "X(21)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-SUBFYL.Inception
"T-SUBFYL.Inception" "     Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-SUBFYL.Expiry
"T-SUBFYL.Expiry" "  Expiry date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-SUBFYL.Pay_Frq
"T-SUBFYL.Pay_Frq" "Frq" " !" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " F.C/Y" ? "character" ? 3 ? 7 14 ? no ? no no "6.6" yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-SUBFYL.FC_Total
"T-SUBFYL.FC_Total" "Total Premium /FC" ? "decimal" ? 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-SUBFYL.FC_Net
"T-SUBFYL.FC_Net" "Net Premium /FC" ? "decimal" ? ? ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-SUBFYL.FC_Charges
"T-SUBFYL.FC_Charges" "Charges /FC" ? "decimal" ? ? ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"T-SUBFYL.FC_Stamps + T-SUBFYL.FC_Fixed" "Stamps /FC" "->>>,>>>,>>>,>>9.99" ? ? 4 4 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > Temp-Tables.T-SUBFYL.FC_Tax
"T-SUBFYL.FC_Tax" "Tax /FC" ? "decimal" ? 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > Temp-Tables.T-SUBFYL.LC_Net
"T-SUBFYL.LC_Net" "Net Premium /LC" ? "decimal" ? ? ? 14 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > Temp-Tables.T-SUBFYL.LC_Charges
"T-SUBFYL.LC_Charges" "Charges /LC" ? "decimal" ? ? ? 14 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > "_<CALC>"
"T-SUBFYL.LC_Stamps + T-SUBFYL.LC_Fixed" "Stamps /LC" "->>>,>>>,>>>,>>9.99" ? ? 4 ? 14 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[14]   > Temp-Tables.T-SUBFYL.LC_Tax
"T-SUBFYL.LC_Tax" "Tax /LC" ? "decimal" ? 4 ? 14 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[15]   > Temp-Tables.T-SUBFYL.LC_Total
"T-SUBFYL.LC_Total" "Total Premium /LC" ? "decimal" ? 9 ? 14 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[16]   > Temp-Tables.T-SUBFYL.Sub_Journal
"T-SUBFYL.Sub_Journal" "Jrn" ? "character" ? ? ? 7 14 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[17]   > Temp-Tables.T-SUBFYL.Acc_Dest
"T-SUBFYL.Acc_Dest" "AD" ? "character" ? ? ? 7 14 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[18]   > Temp-Tables.T-SUBFYL.Sub_Status
"T-SUBFYL.Sub_Status" "St" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[19]   > Temp-Tables.T-SUBFYL.Who_Pays
"T-SUBFYL.Who_Pays" "W" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[20]   > Temp-Tables.T-SUBFYL.Acc_PIN
"T-SUBFYL.Acc_PIN" "Payer PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[21]   > Temp-Tables.T-SUBFYL.Acc_PIN_Seq
"T-SUBFYL.Acc_PIN_Seq" "A#" ">>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[22]   > Temp-Tables.T-SUBFYL.CC_Seq
"T-SUBFYL.CC_Seq" "CC" ">>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[23]   > Temp-Tables.T-SUBFYL.Discount
"T-SUBFYL.Discount" "Discount /FC" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[24]   = Temp-Tables.T-SUBFYL.Agt_Code
     _FldNameList[25]   > Temp-Tables.T-SUBFYL.Com_Rate
"T-SUBFYL.Com_Rate" "Com. %" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[26]   > "_<CALC>"
"T-SUBFYL.FC_Net * 1" "Issue Net Prem." ">>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[27]   > ims.POLCOM.Net_Frq
"POLCOM.Net_Frq" "Policy Net Freqncy" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[28]   = Temp-Tables.T-SUBFYL.FC_FrqChg
     _FldNameList[29]   > ims.POLCOM.Issued
"POLCOM.Issued" "  Issue Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[30]   > "_<CALC>"
"(IF Num-Entries (T-SUBFYL.IntrodAgt)  > 1 THEN  ENTRY(2,T-SUBFYL.IntrodAgt) ELSE """")" "Collect" "X(5)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[31]   > "_<CALC>"
"(IF Num-Entries (T-SUBFYL.IntrodAgt)  > 1 THEN  ENTRY(3,T-SUBFYL.IntrodAgt) ELSE """")" "Dispatch" "X(5)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TOT-BRW
/* Query rebuild information for BROWSE TOT-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
     FOR EACH T-TOTALS NO-LOCK,
         EACH PRODUCT  WHERE PRODUCT.Product = T-TOTALS.T-Product NO-LOCK,
         EACH CURRENCY WHERE CURRENCY.Cur_Code = T-TOTALS.T-Cur NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE TOT-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Insurance Monthly Premium Receipts */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Commit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Commit MAIN-FRAME
ON CHOOSE OF Bn_Commit IN FRAME MAIN-FRAME /* Commit Premium Receipts */
DO:
   /* DISABLED
   RUN lib\CountUser.p (OUTPUT LI_Work).
   IF LI_Work > 0 THEN DO:
      MESSAGE "It is Required to Run this Process while" SKIP
              "No Other User is Working on the System."   SKIP
              "Please, Ask Users to Log-off then Retry."
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN RETURN NO-APPLY.
   END.
   */
   FIND CODES WHERE RECID(CODES) = SEMA-RECID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      RUN ErrorMsg ("Someone Messed up with the Semaphore Record!").
      RETURN NO-APPLY.
   END.
   IF CODES.Code_Status THEN DO:
      IF CODES.Repl_With = GC_UserID OR
         CODES.Repl_With = ""        OR
         GL_Admin OR GL_Develop THEN   LL_Work = yes.
      ELSE DO:
         MESSAGE CODES.Repl_With "is Currently Extracting Receipts!" SKIP
                 "No 2 Users can do so at the same time!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
   END.
   LL_Work = no.
   MESSAGE "You're about to Commit Extracted Premium Receipts." SKIP(1)
           "Note: This will Create Subscription Records, and" SKIP
           "Open the Next Step to Generate A/c Movements." SKIP(1)
           "           Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.

   DISABLE Bn_Commit
     WITH FRAME MAIN-FRAME.
   RUN CreateSUBFYL.
   ASSIGN Bn_Generate:SENSITIVE = (LC_ProcessStatus = "1") AND
                                  (LD_FromDate <= TODAY)
          Bn_Print:SENSITIVE = (LC_ProcessStatus > "")
          Bn_PrintReceipts:SENSITIVE = (LC_ProcessStatus > "0")
          LC_Work = "Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " CREATED. " +
                    Trim(String(LI_NRec,">>>>>9")) + " Receipts.".
   RUN SysLog IN DQ-LIB1 ("RECEIPTS - " + LC_Work).
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Extract
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Extract MAIN-FRAME
ON CHOOSE OF Bn_Extract IN FRAME MAIN-FRAME /* Extract Premium Receipts */
DO:
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} Bn_Extract
      WITH FRAME MAIN-FRAME.
   IF RETURN-VALUE = "" THEN DO:
      RUN ExtractRenewals.
      IF RETURN-VALUE <> "" THEN DO:
         RUN UpdateSemaphore ("0", "UNLOCK").
         MESSAGE "The Error [" RETURN-VALUE "] Occured During Extraction!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   
   RUN OpenQuery.
   ASSIGN Bn_Print:SENSITIVE = (LC_ProcessStatus > "")
          Bn_PrintReceipts:SENSITIVE = (LC_ProcessStatus > "0") OR GL_Develop
          Bn_Commit:SENSITIVE = (LC_ProcessStatus = "0")
          Bn_Generate:SENSITIVE = (LC_ProcessStatus = "1") AND
                                  (LD_FromDate <= TODAY).
   GET FIRST MAIN-BRW.
   IF AVAILABLE T-SUBFYL THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(T-SUBFYL) NO-ERROR.
      HIDE {&LIST-6}
        IN FRAME MAIN-FRAME.
      APPLY "ENTRY" TO MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
   ELSE DO:         /* No Receipts Exist for this Month */
      /* Update/Release Semaphore */
      RUN SysLog IN DQ-LIB1 ("RECEIPTS - *** NONE WAS FOUND ***").
      FIND CODES WHERE RECID(CODES) = SEMA-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      ASSIGN CODES.Code_Status = no
             CODES.Eng_Full    = STRING(MONTH(LD_FromDate),"99/") +
                                 STRING(YEAR(LD_FromDate),"9999")
             CODES.Arb_Full    = ""
             CODES.Repl_With   = "".
      FIND CURRENT CODES NO-LOCK NO-ERROR.
      ASSIGN LC_ProcessStatus = "2".
      DISPLAY LC_ProcessStatus
         WITH FRAME MAIN-FRAME.
      DISABLE Bn_Commit Bn_Extract Bn_Generate Bn_Print Bn_PrintReceipts
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Generate MAIN-FRAME
ON CHOOSE OF Bn_Generate IN FRAME MAIN-FRAME /* Generate Accounting */
DO:
   RUN lib\CountUser.p (OUTPUT LI_Work).
   IF LI_Work > 0 THEN DO:
      MESSAGE "It is Required to Run this Process while" SKIP
              "No Other User is Working on the System."   SKIP
              "Please, Ask Users to Log-off then Retry."
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN RETURN "ERROR".
   END.
   FIND CODES WHERE RECID(CODES) = SEMA-RECID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      RUN ErrorMsg ("Someone Messed up with the Semaphore Record!").
      RETURN "ERROR".
   END.
   IF CODES.Code_Status THEN DO:
      IF CODES.Repl_With = GC_UserID OR
         CODES.Repl_With = ""        OR
         GL_Admin OR GL_Develop THEN   LL_Work = yes.
      ELSE DO:
         MESSAGE CODES.Repl_With "is Currently Generating Accounting," SKIP
                 "No 2 Users can do so at the same time!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
   END.
   LL_Work = no.
   MESSAGE "You're about to Generate Accounting Movements" SKIP
           "       for the Listed Premium Receipts." SKIP(1)
           "         Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.

   DISABLE Bn_Generate
     WITH FRAME MAIN-FRAME.
   RUN UpdateSemaphore ("1", "LOCK").
   RUN IssueSUBFYL.
   IF RETURN-VALUE <> "" THEN DO:
      RUN UpdateSemaphore ("1", "UNLOCK").
      LC_ProdName = "Generation ABNORMALLY Terminated!".
      DISPLAY LC_ProdName WITH FRAME MAIN-FRAME.
      HIDE REP-MSG1 REP-MSG2 IN FRAME MAIN-FRAME.
      IF RETURN-VALUE = "CONFLICT" THEN
         APPLY "CHOOSE" TO Btn_Cancel.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_ProcessStatus = "2"
          LC_ProdName = "Generation Normally Terminated.".
   DISPLAY LC_ProcessStatus LC_ProdName WITH FRAME MAIN-FRAME.
   HIDE REP-MSG1 REP-MSG2 IN FRAME MAIN-FRAME. 
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print Bordereaux */
DO:
   ASSIGN LC_Program  = GetProgram("insur\D-RcpBrd.p", GL_Develop)
          LC_ProdName = "Printing Bordereau, Please wait..."
          LC_Work = ENTRY(INTEGER(LC_ProcessStatus) + 1, "Tentative Run,Subscriptions Created,Accounting Done")
          LC_FileName = LC_FilesLoc + "PB" + 
                        STRING(YEAR(LD_ToDate),"9999") +
                        STRING(MONTH(LD_ToDate),"99") + ".prn".
   DISPLAY LC_ProdName WITH FRAME MAIN-FRAME.
   RUN VALUE(LC_Program) (LD_FromDate, LD_ToDate, LC_Work, LC_FileName).
   RUN util\ViewFilD.w (LC_FileName).
   HIDE LC_ProdName IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintReceipts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintReceipts MAIN-FRAME
ON CHOOSE OF Bn_PrintReceipts IN FRAME MAIN-FRAME /* Print Receipts */
DO:
   DEF VAR LR_RecID   AS RECID NO-UNDO.
   LL_Work = ?.
   MESSAGE "   Print the SELECTED RECEIPT ONLY?" SKIP(1)
           "               ATTENTION!" SKIP(1)
           "A NO Answer will Print ALL Receipts" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF LL_Work = ? THEN RETURN NO-APPLY.
   IF LL_Work = yes THEN DO:
      ASSIGN LR_RecID    = RECID(T-SUBFYL)
             LC_FileName = LC_FilesLoc + "1Receipt.prn".
   END.
   ELSE DO:
      ASSIGN LR_RecID    = ?
             LC_FileName = LC_FilesLoc + "PR" + 
                           STRING(YEAR(LD_ToDate),"9999") +
                           STRING(MONTH(LD_ToDate),"99") + ".prn".
   END.
   ASSIGN LC_Program = GetProgram("insur\reports\D-Rceipt.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_FileName, LR_RecID).
   RUN util\ViewFilD.w (LC_FileName).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-FRAME
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO:
   ASSIGN CB_Months
          LI_Month = CB_Months:LOOKUP(CB_Months).
   RUN SetDates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ProcessStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ProcessStatus MAIN-FRAME
ON VALUE-CHANGED OF LC_ProcessStatus IN FRAME MAIN-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year MAIN-FRAME
ON LEAVE OF LI_Year IN FRAME MAIN-FRAME /* Year */
DO:
  ASSIGN {&SELF-NAME}.
  IF LI_Year = 0 THEN RETURN NO-APPLY.
  IF LI_Year < 100 THEN
     LI_Year = LI_Year + 1900.
  DISPLAY LI_Year WITH FRAME MAIN-FRAME.
  RUN SetDates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-SUBFYL THEN DO:
      ASSIGN LC_PHolder = POLCOM.PolicyName
             LI_PHolder = POLCOM.PIN.
      DISPLAY {&LIST-1}
         WITH FRAME MAIN-FRAME.
      IF T-SUBFYL.Expiry = POLCOM.Expiry THEN
         DISPLAY LC_MSG WITH FRAME MAIN-FRAME.
      ELSE
         HIDE LC_MSG IN FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE {&LIST-1} LC_MSG IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DOC-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LL_Started = no.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO CB_Months.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{insur\ChkRICss.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustALPPremium MAIN-FRAME 
PROCEDURE AdjustALPPremium :
/*------------------------------------------------------------------------------
  Purpose: ADIR ALP Products - Premium Variation
------------------------------------------------------------------------------*/
DEF VAR LD_PremInc AS DEC NO-UNDO.
DEF VAR LD_Date AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND smaalp WHERE smaalp.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE smaalp THEN RETURN "".
   IF SMAALP.VarRate = 0 THEN RETURN "".
   LD_FrqPIRPrem = LD_FrqPIRPrem + round(POLCOM.NET_FRQ  * ( (SMAALP.VarRate  / 100)) + .49,0).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustEaglePremium MAIN-FRAME 
PROCEDURE AdjustEaglePremium :
/*------------------------------------------------------------------------------
  Purpose: SNA Only
------------------------------------------------------------------------------*/
DEF VAR LD_PremInc AS DEC NO-UNDO.
DEF VAR LD_Date AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                 AND POLATM.SMA_No = 1
                 AND POLATM.Cover = "V-PI" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLATM THEN RETURN "".
   CASE POLCOM.Pay_Frq:
        WHEN "Y" THEN LD_PremInc = POLATM.SI_Amt.
        OTHERWISE LD_PremInc = POLATM.Ind_Amt.
   END.
   ASSIGN LD_AnnPIRPrem = LD_AnnPIRPrem + POLATM.SI_Amt
          LD_FrqPIRPrem = LD_FrqPIRPrem + LD_PremInc.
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
FOR EACH T-GLDOCDET:
    DELETE T-GLDOCDET.
END.
FOR EACH T-GLDOCHDR:
    DELETE T-GLDOCHDR.
END.
FOR EACH T-SUBFYL:
    DELETE T-SUBFYL.
END.
FOR EACH TT-SUBFYL:
    DELETE TT-SUBFYL.
END.
FOR EACH T-TOTALS:
    DELETE T-TOTALS.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ControlDocument MAIN-FRAME 
PROCEDURE ControlDocument :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_AcNo      AS CHAR NO-UNDO.
DEF VAR LC_GLAcNo    AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_AcNo   = TRIM(STRING(T-GLDOCDET.PIN,">>>>>>>9")) +
                      "-" + STRING(T-GLDOCDET.PIN_Seq,"99")
          LC_GlAcNo = STRING(T-GLDOCDET.GL_NO,"99-999-99.9").
   IF T-GLDOCDET.Third_Party THEN DO:
      FIND ACCOUNTS WHERE ACCOUNTS.PIN     = T-GLDOCDET.PIN
                      AND ACCOUNTS.PIN_Seq = T-GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ACCOUNTS THEN DO:
         RUN SetError ("3rd Party A/c: " + LC_AcNo + " Not Found!").
         RETURN "ERROR".
      END.
             
      IF ACCOUNTS.Cur_Code <> T-GLDOCDET.Cur_Code THEN DO:
         RUN SetError ("3rd Party A/c: " + LC_AcNo + " C/y: " +
                       ACCOUNTS.Cur_Code + " <> Transaction C/y: " + T-GLDOCDET.Cur_Code).
         RETURN "ERROR".
      END.
             
      FIND TPACCTF WHERE TPACCTF.Fiscal_Year  = T-GLDOCDET.Fiscal_Year
                     AND TPACCTF.PIN          = T-GLDOCDET.PIN
                     AND TPACCTF.PIN_Seq      = T-GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE TPACCTF THEN DO:
         RUN SetError ("3rd Party A/c:" + LC_AcNo + " Balances Record Not Found!").
         RETURN "ERROR".
      END.
   END.

   FIND CHART WHERE CHART.GL_NO = T-GLDOCDET.GL_NO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      RUN SetError ("G/L: " + LC_GlAcNo + " Not Found!").
      RETURN "ERROR".
   END.
   IF CHART.Cur_Code <> T-GLDOCDET.Cur_Code THEN DO:
      RUN SetError ("G/L: " + LC_GlAcNo + " C/y: " + CHART.Cur_Code +
                    " <> Transaction C/y: " + T-GLDOCDET.Cur_Code).
      RETURN "ERROR".
   END.             
   FIND LEDGER  WHERE LEDGER.Fiscal_Year  = T-GLDOCDET.Fiscal_Year
                  AND LEDGER.GL_NO        = T-GLDOCDET.GL_NO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE LEDGER THEN DO:
      RUN SetError ("Ledger for G/L: " + LC_GlAcNo + " Not Found!").
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDetail MAIN-FRAME 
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
       T-GLDOCDET.Station_No  = LI_BOMStation
       T-GLDOCDET.Doc_No      = PI_DocNo
       T-GLDOCDET.Doc_Seq     = PI_DocSeq
       T-GLDOCDET.Doc_Date    = LD_FromDate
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocHdr MAIN-FRAME 
PROCEDURE CreateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Libel AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_DocNo LIKE GLDOCHDR.Doc_No NO-UNDO.

CREATE T-GLDOCHDR.
ASSIGN T-GLDOCHDR.Fiscal_Year  = GC_Fiscal
       T-GLDOCHDR.Station_No   = LI_BOMStation
       T-GLDOCHDR.Doc_No       = PI_DocNo
       T-GLDOCHDR.Doc_Date     = LD_FromDate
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
       T-GLDOCHDR.Reversed     = no.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRICession MAIN-FRAME 
PROCEDURE CreateRICession :
/*------------------------------------------------------------------------------
  Purpose: Create Long Term Receipt Anniversary R/I Cessions.
------------------------------------------------------------------------------*/
RI-BLOCK:
FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                   AND CESSION.Policy_No = POLCOM.Policy_No
                   AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                   AND CESSION.CSerNo    = LI_PrvCess
                   AND CESSION.Rec_Sign  = "0" USE-INDEX CESSION NO-LOCK
    ON ERROR  UNDO RI-BLOCK, RETURN "ERROR"
    ON ENDKEY UNDO RI-BLOCK, RETURN "ERROR"
    ON QUIT   UNDO RI-BLOCK, RETURN "ERROR"
    ON STOP   UNDO RI-BLOCK, RETURN "ERROR":

    RUN CheckCession.
    IF RETURN-VALUE <> "" THEN UNDO RI-BLOCK, RETURN "ERROR".
    
    CREATE T-CESSION.
    BUFFER-COPY   CESSION
             TO T-CESSION
         ASSIGN T-CESSION.CSerNo      = POLCOM.Policy_Seq * 100
                T-CESSION.Created_on  = T-SUBFYL.Issued
                T-CESSION.EndorsNo    = T-SUBFYL.Endors_No
                T-CESSION.C_Inception = T-SUBFYL.Inception 
                T-CESSION.C_Expiry    = LD_RIExpiry
                T-CESSION.NetPremium  = LD_RINetPrm
                T-CESSION.CessStatus  = (IF T-CESSION.FacSAR > 0
                                            THEN TRIM(STRING(T-SUBFYL.Endors_No,">>>>>>>9"))
                                            ELSE "9").
                /* IF Facultative > 0 THEN
                      - Save Endorsement# because we need it to generate
                        Facultative a/c Doc. then we'll replace
                        T-CESSION.CessStatus  by "9".  */

    IF T-CESSION.FacSAR > 0 THEN DO:
       FIND LAST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                           AND FACESS.CSerNo    = LI_PrvCess
                           AND FACESS.CSign     = 0 NO-LOCK NO-ERROR.
       IF NOT AVAILABLE FACESS THEN UNDO RI-BLOCK, RETURN "ERROR".

       /* Facultative Cessions to be printed & A/cc for as per a Bordereau */
       FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                         AND FACESS.CSerNo    = LI_PrvCess
                         AND FACESS.CSign     = 0 NO-LOCK:
           CREATE T-FACESS.
           BUFFER-COPY   FACESS
                    TO T-FACESS
                ASSIGN T-FACESS.CSerNo = POLCOM.Policy_Seq * 100
                       T-FACESS.C_Inception = T-SUBFYL.Inception
                       T-FACESS.C_Expiry    = LD_RIExpiry
                       T-FACESS.FCStatus    = "3"   /* Confirmed */
                       T-FACESS.CededPrem   = ROUND(LD_RINetPrm * FACESS.CededPct / 100, LI_RoundDec[INTEGER(POLCOM.Cur_Code)])
                       T-FACESS.OrgCededPrem = T-FACESS.CededPrem
                       T-FACESS.AckDate     = T-SUBFYL.Issued
                       T-FACESS.AckReceived = yes
                       T-FACESS.CessNotes   = "Receipt#" + TRIM(STRING(T-SUBFYL.Endors_No,">>>>>>>9")) +
                                              ",s/n:" + TRIM(STRING(T-SUBFYL.Sub_SerNo,">>>>>>>>>9"))
                       T-FACESS.StatusDate  = T-SUBFYL.Issued.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateSUBFYL MAIN-FRAME 
PROCEDURE CreateSUBFYL :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_ReceiptNo        AS INT  NO-UNDO.
DEF VAR LD_DiscountLC       AS DEC  NO-UNDO.
DEF VAR LI_FrqRatio         AS INT  NO-UNDO.
DEF VAR cTime               AS CHAR NO-UNDO.
DEF VAR iWait               AS INT  NO-UNDO.
DEF VAR LL_Error            AS LOG  NO-UNDO.
DEF VAR iNbrDone            AS INT  NO-UNDO.
DEF VAR nMonthsDif          AS INT  NO-UNDO.
DEF VAR LI_POLSERNO         AS INT NO-UNDO.

ASSIGN LL_Error = yes   iNbrDone = 0.

DO WITH FRAME MAIN-FRAME:
   RUN UpdateSemaphore ("0", "LOCK").
   ONE-SUBFYL:
   FOR EACH T-SUBFYL USE-INDEX SUBFYL,
       EACH PRODUCT WHERE PRODUCT.Product  = T-SUBFYL.Product NO-LOCK
       TRANSACTION
       ON ERROR  UNDO ONE-SUBFYL, LEAVE ONE-SUBFYL
       ON ENDKEY UNDO ONE-SUBFYL, LEAVE ONE-SUBFYL
       ON STOP   UNDO ONE-SUBFYL, LEAVE ONE-SUBFYL
       ON QUIT   UNDO ONE-SUBFYL, LEAVE ONE-SUBFYL:

       ASSIGN LI_POLSERNO = T-SUBFYL.Pol_SerNo.
       FIND POLCOM  WHERE POLCOM.Pol_SerNo = LI_POLSERNO NO-LOCK NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN NEXT ONE-SUBFYL.

       IF POLCOM.REC_TYPE <> "1" THEN DO:
          FIND FIRST POLCOM WHERE POLCOM.REC_TYPE  = "1"
                              AND POLCOM.Product   = T-SUBFYL.Product 
                              AND POLCOM.Policy_No = T-SUBFYL.Policy_No
                              NO-LOCK NO-ERROR.
          IF NOT AVAILABLE POLCOM THEN NEXT ONE-SUBFYL.
          ASSIGN LI_POLSERNO = POLCOM.Pol_SerNo.
       END.

       IF PRODUCT.ALProduct AND
          MONTH(T-SUBFYL.Inception) = MONTH(POLCOM.Expiry) AND 
          (LD_NextPremium - POLCOM.FIRSTINCEPTION >= 365)   THEN DO:
          RUN AdjustALPPremium.
       END.


       FIND FIRST SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                           AND SUBFYL.Policy_No = POLCOM.Policy_No
                           AND SUBFYL.Endors_No > 0
                           AND SUBFYL.Sub_Type  = "3"
                           AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo
                           AND SUBFYL.Issued    = LD_FromDate 
                           AND SUBFYL.Inception = T-SUBFYL.Inception
                           AND SUBFYL.Expiry    = T-SUBFYL.Expiry
                           AND SUBFYL.FC_Total  = T-SUBFYL.FC_Total NO-LOCK NO-ERROR.
       IF AVAILABLE SUBFYL THEN NEXT ONE-SUBFYL.
       
       cTime = STRING(TIME,"HH:MM:SS").
       GET-RENEWALNO:
       REPEAT:
          FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF AVAILABLE POLGEN THEN LEAVE GET-RENEWALNO.
          DO iWait = 1 TO 10000.
          END.
          ASSIGN REP-MSG1 = "Waiting to Get Renewal# Since: " + cTime + 
                            " Now: " + STRING(TIME,"HH:MM:SS").
          DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
       END.

       cTime = STRING(TIME,"HH:MM:SS").
       LOCK-POLICY: 
       REPEAT:
         FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = POLCOM.Pol_SerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE B-POLCOM THEN LEAVE LOCK-POLICY.
         DO iWait = 1 TO 10000.
         END.
         ASSIGN REP-MSG1 = "Waiting to Lock Policy Since: " + cTime + 
                           " Now: " + STRING(TIME,"HH:MM:SS").
         DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
       END.
       IF LL_UseRenewalNos THEN
          ASSIGN POLGEN.Rnw_SeqGen  = POLGEN.Rnw_SeqGen + 1
                 LI_EndorsNo        = POLGEN.Rnw_SeqGen.
       ELSE
          ASSIGN POLGEN.End_SeqGen  = POLGEN.End_SeqGen + 1
                 LI_EndorsNo        = POLGEN.End_SeqGen.
       
       CREATE TT-SUBFYL.
       BUFFER-COPY  T-SUBFYL
                TO TT-SUBFYL
            ASSIGN TT-SUBFYL.Sub_SerNo  = - GI_UserNo
                   TT-SUBFYL.Endors_No  = LI_EndorsNo
                   TT-SUBFYL.Is_Issued  = no.
       
       ASSIGN LC_Collector         = ENTRY(2,T-SUBFYL.IntrodAgt)
              LD_AnnPIRPrem        = DECIMAL(ENTRY(4,T-SUBFYL.IntrodAgt))
              LD_FrqPIRPrem        = DECIMAL(ENTRY(5,T-SUBFYL.IntrodAgt))
              TT-SUBFYL.IntrodAgt  = ENTRY(1,T-SUBFYL.IntrodAgt)
              TT-SUBFYL.Issued     = LD_FromDate
              B-POLCOM.Next_Premium  = T-SUBFYL.Expiry.
              
       IF PRODUCT.Long_Term AND NOT PRODUCT.ALPRODUCT THEN DO:
          RUN lib\DateMDif.p (B-POLCOM.Inception, T-SUBFYL.Inception, OUTPUT nMonthsDif).
          IF MONTH(T-SUBFYL.Inception) = MONTH(B-POLCOM.Expiry) AND
             ((B-POLCOM.Policy_Seq > 0) OR (nMonthsDif > 11)) THEN DO:
             ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(B-POLCOM.Policy_Seq,"9999"),1,2)) + 1) * 100
                    B-POLCOM.Policy_Seq = LI_Work
                    LD_RIExpiry = T-SUBFYL.Inception.
             RUN lib\AddMth.p (INPUT-OUTPUT LD_RIExpiry, 12).
             B-POLCOM.NextRIPrem = LD_RIExpiry.
             IF B-POLCOM.OldSystem THEN
                B-POLCOM.Policy_Seq = YEAR(T-SUBFYL.Inception) - YEAR(POLCOM.Inception) + 1.
             IF LD_AnnPIRPrem > 0 THEN DO:   /* SNA-EAGLE Only */
                FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                              AND POLATM.SMA_No = 1
                              AND POLATM.Cover = "V-PI" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF AVAILABLE POLATM THEN DO:
                   ASSIGN POLATM.RiskData = STRING(T-SUBFYL.Inception,"99/99/9999")
                          POLATM.AnnCvrPrem = POLATM.AnnCvrPrem + POLATM.SI_Amt
                          POLATM.Ann_Premium = POLATM.Ann_Premium + POLATM.SI_Amt
                          LI_FrqRatio = INTEGER(ENTRY(INDEX("YHQM",POLCOM.Pay_Frq),"1,2,4,12"))
                          B-POLCOM.Net_Frq = B-POLCOM.Net_Frq + ROUND(POLATM.SI_Amt / LI_FrqRatio + .49,0)
                          B-POLCOM.Net_Premium = B-POLCOM.Net_Premium + POLATM.SI_Amt
                          B-POLCOM.Total_Premium = B-POLCOM.Total_Premium + POLATM.SI_Amt.
                END.
             END.
             /* 
             IF B-POLCOM.Next_Premium = B-POLCOM.Expiry AND
                B-POLCOM.Expiry <= TODAY THEN
                ASSIGN B-POLCOM.Status_Code = "X"
                       B-POLCOM.Status_Date = B-POLCOM.Expiry. 
             */
          END.
       END.
       
       CREATE SUBFYL.
       BUFFER-COPY TT-SUBFYL
                TO    SUBFYL.

       GET-SUBSERNO:
       REPEAT:
          FIND LAST B-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
          LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
          SUBFYL.Sub_SerNo = LI_SubSerNo.
          IF NOT ERROR-STATUS:ERROR AND
             LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
       END.
       ASSIGN TT-SUBFYL.Sub_SerNo = LI_SubSerNo.
       
       {insur\AddStamps.i}
       
       CREATE UNPAID.
       ASSIGN UNPAID.ReferCode     = "POL#"
              UNPAID.SerialNo      = SUBFYL.Sub_SerNo
              UNPAID.Product       = B-POLCOM.Product
              UNPAID.Policy_No     = B-POLCOM.Policy_No
              UNPAID.ReferNo       = B-POLCOM.Pol_SerNo
              UNPAID.PIN           = B-POLCOM.Acc_PIN 
              UNPAID.PINSeq        = B-POLCOM.Acc_PIN_Seq
              UNPAID.Agt_Code      = B-POLCOM.Agt_Code
              UNPAID.DueDate       = SUBFYL.Issued
              UNPAID.Discount      = SUBFYL.Discount
              LI_Work              = INTEGER(POLCOM.Cur_Code)
              LD_DiscountLC        = ROUND((SUBFYL.Discount * LD_CYRates[LI_Work]), 0) 
              /* Collector Based on Mode of Payment */
              UNPAID.CollectorCode = LC_Collector
              UNPAID.Col_Code      = B-POLCOM.Col_Code
              UNPAID.Cur_Code      = B-POLCOM.Cur_Code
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
                 ASSIGN UNPAID.PaidDate    = ?
                        UNPAID.PaidFC      = 0
                        UNPAID.PaidLC      = 0
                        UNPAID.UnclearedFC = 0
                        UNPAID.UnclearedLC = 0
                        UNPAID.Prm_Status  = "U".
             END.
       END CASE.

       ASSIGN REP-MSG1 = "Policy: " + POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
                         " Receipt: " + STRING(TT-SUBFYL.Endors_No,">>>>>>>9").
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 40 THEN "" ELSE REP-MSG2) + ">".         
       DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
       ASSIGN T-SUBFYL.Is_Issued = yes
              iNbrDone = iNbrDone + 1.
   END.
   
   LL_Error = yes.
   FIND LAST T-SUBFYL USE-INDEX SUBFYL NO-LOCK NO-ERROR.
   IF AVAILABLE T-SUBFYL AND
      T-SUBFYL.Is_Issued THEN LL_Error = no.
   IF LL_Error THEN DO:
   END.
   ELSE DO:
      FOR EACH T-SUBFYL:
          DELETE T-SUBFYL.
      END.
      FOR EACH TT-SUBFYL:
          CREATE T-SUBFYL.
          BUFFER-COPY TT-SUBFYL
                   TO  T-SUBFYL.
      END.
   END.
   RUN SaveFile.       /* Save File with Real Sub_SerNo and Receipt nos */
END.
ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + ". " +
                 TRIM(STRING(iNbrDone)) + " Receipts Committed out of " +
                 Trim(STRING(LI_NRec)) + " Receipts.".

RUN DBSysLog IN DQ-LIB1 ("U/W", "Receipts", 31, LC_Work).
IF NOT LL_Error THEN DO:
   RUN UpdateSemaphore ("1", "UNLOCK").
END.
HIDE {&LIST-6} IN FRAME MAIN-FRAME.
MESSAGE TRIM(STRING(iNbrDone)) "Subscriptions/Unpaid were Created" SKIP
        "Out of" TRIM(STRING(LI_NRec)) "Extracted Receipts." SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTotals MAIN-FRAME 
PROCEDURE CreateTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Product AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_Cur     AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    CREATE T-TOTALS.
    ASSIGN T-TOTALS.T-Product   = PC_Product
           T-TOTALS.T-Cur       = PC_Cur
           T-TOTALS.Nbr         = 0
           T-TOTALS.Net         = 0
           T-TOTALS.Charges     = 0
           T-TOTALS.Cost        = 0
           T-TOTALS.Fixed       = 0
           T-TOTALS.Stamps      = 0
           T-TOTALS.Tax         = 0
           T-TOTALS.Total       = 0.
END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpAll MAIN-FRAME 
PROCEDURE DumpAll :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT TO VALUE(LC_ExportFile).
EXPORT "RECEIPTS DOCUMENTS".
EXPORT "".
FOR EACH T-GLDOCHDR NO-LOCK:
    EXPORT T-GLDOCHDR.
END.
EXPORT "".
EXPORT "RECEIPTS DOCUMENTS DETAILS".
EXPORT "".
FOR EACH T-GLDOCDET NO-LOCK:
    EXPORT T-GLDOCDET.
END.
EXPORT "".
EXPORT "R/I CESSIONS".
EXPORT "".
FOR EACH T-CESSION NO-LOCK:
    EXPORT T-CESSION.
END.
EXPORT "".
EXPORT "R/I FACULTATIVE CESSIONS".
EXPORT "".
FOR EACH T-FACESS NO-LOCK:
    EXPORT T-FACESS.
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
  DISPLAY CB_Months LI_Year LD_FromDate LD_ToDate LC_ProcessStatus LC_ProdName 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Cancel Bn_Extract CB_Months LI_Year LC_ProcessStatus MAIN-BRW 
         TOT-BRW 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExtractRenewals MAIN-FRAME 
PROCEDURE ExtractRenewals :
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
DEF VAR LI_EndNo        AS INT      NO-UNDO.
DEF VAR LI_RoundLC      AS INT      NO-UNDO.
DEF VAR LC_EagleList    AS CHAR INIT "VE,VES,VL" NO-UNDO.
DEF VAR iProduct        AS INT NO-UNDO.
DEF VAR LL_ExcludeAnniversary AS LOG NO-UNDO.

ASSIGN LI_NRec  = 0
       LC_ProdName = "Exctracting, Please wait...".
RUN CleanTempTables.
RUN UpdateSemaphore ("0", "LOCK").
DO WITH FRAME MAIN-FRAME:
   DISPLAY LC_ProdName WITH FRAME MAIN-FRAME.
   FOR EACH PRODUCT WHERE PRODUCT.Group_Pol = no
                      AND PRODUCT.Category  <> "M"
                      AND PRODUCT.Prod_Scod <> "X" 
                      AND PRODUCT.WholePeriod = no NO-LOCK,
       EACH BRANCH  WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK:
       ASSIGN LC_ProdName = PRODUCT.Prod_Desc
              iProduct = LOOKUP(PRODUCT.Product, cExcludeProducts)
              LL_ExcludeAnniversary = (iProduct > 0)
              lBASProduct = (LOOKUP("BAS",      PRODUCT.ProductScope) > 0)
              lBASOnly    = (LOOKUP("BAS-ONLY", PRODUCT.ProductScope) > 0).       

       IF NOT (lBASProduct OR lBASOnly) AND LOOKUP(GC_CODIR,"ADIR,MEDGULF") > 0 THEN NEXT.

       POLCOM-LOOP:
       FOR EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                         AND POLCOM.Product  = PRODUCT.Product
                         AND POLCOM.Status_Code = "I"
                         AND POLCOM.Next_Premium <= LD_ToDate 
                         AND POLCOM.Next_Premium < POLCOM.Expiry
                         AND POLCOM.Pay_Frq <> "S"
                         AND POLCOM.Src_of_Bus = "0" NO-LOCK:
           IF LL_ExcludeAnniversary THEN DO:
              IF INDEX(ENTRY(iProduct,cExcludeFrequencies), POLCOM.Pay_Frq) > 0 THEN NEXT POLCOM-LOOP.
           END.
           IF NOT PRODUCT.Long_Term THEN DO:
              IF NOT lBASProduct AND
                 POLCOM.Pay_Frq = "Y" THEN NEXT POLCOM-LOOP.
           END.
           ELSE DO:
              IF LL_ExcludeAnniversary THEN DO:
                 IF MONTH(POLCOM.Next_Premium) = MONTH(POLCOM.Expiry) THEN NEXT POLCOM-LOOP.
              END.
           END.
           IF PRODUCT.ALPRODUCT THEN DO:
              FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
              IF NOT AVAILABLE SMAALP THEN NEXT POLCOM-LOOP.
           END.
           IF CAN-FIND(FIRST FLEETPOL WHERE FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK) THEN NEXT POLCOM-LOOP.
           RUN SetStrategy (POLCOM.Rec_Type, POLCOM.Product, POLCOM.Policy_No, POLCOM.Str_No, OUTPUT cProdStr, OUTPUT iStrNo).
           FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                          AND PRODSTR.Str_No  = iStrNo NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PRODSTR THEN DO:
              RUN SetError ("Strategy: " + cProdStr + "-" + STRING(iStrNo,"9999") + " Not Found").
              NEXT.
           END.
           ASSIGN REP-MSG1 = "Policy: " + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
                             " From: " + STRING(POLCOM.Next_Premium,"99/99/9999").
                  REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 40 THEN "" ELSE REP-MSG2) + ">".         
           DISPLAY LC_ProdName REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
           FIND TAXRULES WHERE TAXRULES.Reg_Code = "S"
                           AND TAXRULES.Reg_No   = PRODSTR.Stamp_RegNo NO-LOCK NO-ERROR.
           IF NOT AVAILABLE TAXRULES THEN DO:
              RUN SetError ("Stamps Rule# " + STRING(PRODSTR.Stamp_RegNo,"9999") + " Not Found").
              NEXT.
           END.
           LD_StampsRate = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).
           FIND TAXRULES WHERE TAXRULES.Reg_Code = "T"
                           AND TAXRULES.Reg_No   = PRODSTR.Tax_RegNo NO-LOCK NO-ERROR.
           IF NOT AVAILABLE TAXRULES THEN DO:
              RUN SetError ("Tax Rule# " + STRING(PRODSTR.Tax_RegNo,"9999") + " Not Found").
              NEXT.
           END.
           LD_MunTaxRate = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).

           ASSIGN LD_NextPremium = POLCOM.Next_Premium
                  LL_Repeat      = yes
                  LI_EndNo       = 0
                  LD_AnnPIRPrem = 0
                  LD_FrqPIRPrem = 0
                  LI_PolYear  = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1.
           IF POLCOM.OldSystem THEN
              LI_PolYear = YEAR(LD_Expiry) - YEAR(POLCOM.Inception) + 1.
           
           IF PRODUCT.ALPRODUCT THEN LI_PolYear = SMAALP.POL_YEAR.

           POLICY-RENEWAL:
           DO WHILE LL_Repeat:
             /******* Created T-SUBFYL Record ********************/
             ASSIGN LC_Collector = (IF POLCOM.Col_Code = ""
                                       THEN "%" + POLCOM.Agt_Code
                                       ELSE POLCOM.Col_Code)
                    LD_Expiry   = LD_NextPremium
                    LI_Work     = INDEX("YHQM",POLCOM.Pay_Frq)
                    LI_NbrMonth = INTEGER(ENTRY(LI_Work, "12,6,3,1")).

             RUN lib\AddMth.p (INPUT-OUTPUT LD_Expiry, LI_NbrMonth).
             RUN lib\AdjNxtRnwDate.p (POLCOM.Expiry, INPUT-OUTPUT LD_Expiry).
             IF POLCOM.Src_of_Bus = "0" AND
                LI_PolYear > 0 THEN DO:
                ASSIGN LD_ComRate = (IF LI_PolYear <= POLCOM.Com2_Period
                                        THEN POLCOM.Com2_Rate
                                        ELSE (IF LI_PolYear <= (POLCOM.Com2_Period + POLCOM.Com3_Period)
                                                 THEN POLCOM.Com3_Rate ELSE 0))
                       LD_IntComRate = (IF LI_PolYear = 1 THEN POLCOM.IntrodCom[1] ELSE POLCOM.IntrodCom[2]).
             END.
             ELSE DO:
                ASSIGN LD_ComRate    = POLCOM.Com1_Rate
                       LD_IntComRate = POLCOM.IntrodCom[1].
             END.
             CASE POLCOM.Pay_Mode:
                  WHEN "A" THEN DO:                /* in Account  */
                       ASSIGN LC_SubStatus = "P"          /* Paid     */
                              LC_PaidIn    = "A".         /* In A/c   */
                   END.
                  WHEN "K" THEN DO:                /* Credit Card */
                       IF (GC_CoDir = "SNA" AND 
                          LOOKUP(POLCOM.Col_Code,"/21,/LA,VIE") > 0) THEN DO:
                          ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                                 LC_PaidIn    = "0".         /* n/a      */
                       END.
                       ELSE DO:
                          FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.ACC_PIN
                                         AND CRCARDS.CC_Seq = POLCOM.CC_Seq NO-LOCK NO-ERROR.
                          IF NOT AVAILABLE CRCARDS THEN DO:
                             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                                    LC_PaidIn    = "0".         /* n/a      */
                             RUN SetError ("MISSING C/Card# " + TRIM(STRING(POLCOM.PIN,">>>>>>>9")) + "-" + STRING(POLCOM.CC_Seq,"99") + " Considered UNPAID").
                          END.
                          ELSE DO:
                             ASSIGN LC_SubStatus = "W"          /* Waiting  */
                                    LC_PaidIn    = "K"          /* Crd/Card */
                                    LC_Collector = "_" + CRCARDS.CC_ID.
                          END.
                       END.
                   END.
                  WHEN "B" THEN DO:                /* Bank Order  */
                       IF (GC_CoDir = "SNA" AND 
                          LOOKUP(POLCOM.Col_Code,"/21,/LA,VIE") > 0) THEN DO:
                          ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                                 LC_PaidIn    = "0".         /* n/a      */
                       END.
                       ELSE DO:
                          FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
                          IF NOT AVAILABLE BANKS THEN DO:
                             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                                    LC_PaidIn    = "0".         /* n/a      */
                             RUN SetError ("MISSING Bank - PIN: " + TRIM(STRING(POLCOM.PIN,">>>>>>>9"))).
                          END.
                          ELSE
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
             CASE GC_CoDir:
                  WHEN "SNA" THEN DO:
                       IF LOOKUP(POLCOM.Product,LC_EagleList) > 0 AND
                          MONTH(LD_NextPremium) = MONTH(POLCOM.Expiry) THEN DO:
                          RUN AdjustEaglePremium.
                       END.
                  END.
                  /*WHEN "ADIR" THEN DO:
                       IF PRODUCT.ALProduct AND
                          MONTH(LD_NextPremium) = MONTH(POLCOM.Expiry) AND 
                          (LD_NextPremium - POLCOM.FIRSTINCEPTION >= 365)   THEN DO:
                          RUN AdjustALPPremium.
                       END.
                  END.*/
             END CASE.

             IF PRODUCT.ALProduct AND
                MONTH(LD_NextPremium) = MONTH(POLCOM.Expiry) AND 
                (LD_NextPremium - POLCOM.FIRSTINCEPTION >= 365)   THEN DO:
                RUN AdjustALPPremium.
             END.

             CREATE T-SUBFYL.
             ASSIGN LI_SubSerNo          = LI_SubSerNo + 1
                    LI_EndNo             = LI_EndNo    + 1
                    LI_NRec              = LI_NRec     + 1
                    LI_CurDec            = LI_RoundDec[INTEGER(POLCOM.Cur_Code)]
                    T-SUBFYL.Sub_Type    = "3"
                    T-SUBFYL.Product     = POLCOM.Product
                    T-SUBFYL.Policy_No   = POLCOM.Policy_No
                    T-SUBFYL.Endors_No   = LI_EndNo
                    T-SUBFYL.Sub_SerNo   = LI_SubSerNo
                    T-SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
                    T-SUBFYL.Cur_Code    = POLCOM.Cur_Code
                    T-SUBFYL.Src_of_Bus  = POLCOM.Src_of_Bus
                    T-SUBFYL.PIN         = POLCOM.PIN
                    T-SUBFYL.Inception   = LD_NextPremium
                    T-SUBFYL.Expiry      = LD_Expiry
                    T-SUBFYL.Issued      = LD_FromDate
                    T-SUBFYL.Is_Issued   = no
                    T-SUBFYL.Sub_Journal = BRANCH.Sub_Journal
                    T-SUBFYL.Sub_Status  = LC_SubStatus
                    T-SUBFYL.Acc_Dest    = PRODUCT.Acc_Dest
                    T-SUBFYL.Agt_Code    = POLCOM.Agt_Code
                    T-SUBFYL.IntrodAgt   = POLCOM.IntrodAgt + "," + 
                                           LC_Collector + "," + POLCOM.Col_Code +
                                           "," + TRIM(STRING(LD_AnnPIRPrem,">>>>>>>>9.99<")) +
                                           "," + TRIM(STRING(LD_FrqPIRPrem,">>>>>>>>9.99<"))
                    T-SUBFYL.Com_Rate    = LD_ComRate
                    T-SUBFYL.IntrodComRate = LD_IntComRate
                    T-SUBFYL.Paid_in     = LC_PaidIn
                    T-SUBFYL.Pay_Frq     = POLCOM.Pay_Frq
                    T-SUBFYL.Pay_Mode    = POLCOM.Pay_Mode
                    T-SUBFYL.Who_Pays    = POLCOM.Who_Pays
                    T-SUBFYL.Acc_PIN     = POLCOM.Acc_PIN 
                    T-SUBFYL.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
                    T-SUBFYL.CC_Seq      = POLCOM.CC_Seq
                    T-SUBFYL.FC_FrqChg   = 0.

             ASSIGN LL_TaxExempt  = POLCOM.Computation
                    LL_StpExempt  = POLCOM.StpExempt
                    LD_StpRate    = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
                    LD_TaxRate    = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
                    LD_NetFrq     = POLCOM.Net_Frq
                    LI_Frq = INTEGER(ENTRY(INDEX("YHQM", POLCOM.Pay_Frq), "1,2,4,12")).
             IF LL_OnePayCheck AND 
                POLCOM.Issued >= LD_OPKDate AND
                LI_Frq > 1 AND
                LOOKUP(POLCOM.Product,LC_EagleList) = 0 AND
                LC_SubStatus = "W" THEN DO:
                LD_NetFrq = ROUND(POLCOM.Net_Premium / LI_Frq, (IF POLCOM.Cur_Code = "01" THEN LI_LCDec ELSE LI_CurDec)).
             END.
             ELSE DO:
                T-SUBFYL.FC_FrqChg = MAXIMUM(0, POLCOM.Net_Frq - ROUND(POLCOM.Net_Premium / LI_Frq, (IF POLCOM.Cur_Code = "01" THEN LI_LCDec ELSE LI_CurDec))).
                IF PRODUCT.ALProduct = NO AND GC_CoDIR <> "ADIR" THEN DO:
                   T-SUBFYL.FC_FrqChg = 0.
                END.
             END.
             IF LD_FrqPIRPrem > 0 THEN ASSIGN LD_NetFrq = LD_FrqPIRPrem.
             ASSIGN /*LD_NetFrq = LD_NetFrq + LD_FrqPIRPrem*/
                    LD_ChargesFC  = ROUND(LD_NetFrq * POLCOM.ChargesPct / 100, LI_CurDec)
                    LI_Work       = INTEGER(POLCOM.Cur_Code)
                    LD_NetLC      = ROUND((LD_NetFrq * LD_CYRates[LI_Work]), LI_LCDec)
                    LD_ChargesLC  = ROUND((LD_ChargesFC   * LD_CYRates[LI_Work]), LI_LCDec)
                    LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt
                                        THEN 0 
                                        ELSE (LI_FixedStp * LD_1CopyLC))
                    LD_FixedFC    = ROUND(LD_FixedLC / LD_CYRates[LI_Work], LI_CurDec)
                    LI_RoundLC    = (IF POLCOM.Cur_Code = "01"
                                        THEN POLCOM.RoundTo
                                        ELSE (IF GC_CoDir = "Nisr" THEN 0 ELSE 1)).

             ASSIGN LD_DiscountFC = 0.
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
             RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                                POLCOM.Cur_Code,
                                LD_NetFrq, 
                                INPUT-OUTPUT LD_ChargesFC, 
                                0,           /* Cost */
                                LD_FixedFC,  /* Fixed */
                                LD_StpRate,
                                LD_TaxRate,
                                POLCOM.RoundTo,
                                OUTPUT  LD_StampsFC,
                                OUTPUT  LD_TaxFC,
                                OUTPUT  LD_TotalFC).
             LD_ChargesLC  = ROUND((LD_ChargesFC * LD_CYRates[LI_Work]), LI_LCDec).
             RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                                "01",
                                LD_NetLC, 
                                INPUT-OUTPUT LD_ChargesLC, 
                                0,           /* Cost */
                                LD_FixedLC,  /* Fixed */
                                LD_StpRate,
                                LD_TaxRate,
                                LI_RoundLC,
                                OUTPUT  LD_StampsLC,
                                OUTPUT  LD_TaxLC,
                                OUTPUT  LD_TotalLC).

             ASSIGN T-SUBFYL.Discount    = LD_DiscountFC
                    T-SUBFYL.AddDiscount = 0
                    T-SUBFYL.FC_Net      = LD_NetFrq
                    T-SUBFYL.FC_Charges  = LD_ChargesFC
                    T-SUBFYL.FC_Cost     = 0
                    T-SUBFYL.FC_Fixed    = LD_FixedFC
                    T-SUBFYL.FC_Stamps   = LD_StampsFC
                    T-SUBFYL.FC_Tax      = LD_TaxFC
                    T-SUBFYL.FC_Total    = LD_TotalFC
                    T-SUBFYL.LC_Net      = LD_NetLC
                    T-SUBFYL.LC_Charges  = LD_ChargesLC
                    T-SUBFYL.LC_Cost     = 0
                    T-SUBFYL.LC_Fixed    = LD_FixedLC
                    T-SUBFYL.LC_Stamps   = LD_StampsLC
                    T-SUBFYL.LC_Tax      = LD_TaxLC
                    T-SUBFYL.LC_Total    = LD_TotalLC.

             RUN UpdateTotals.
             LD_NextPremium = LD_Expiry.
             IF LD_Expiry <= LD_ToDate AND
                LD_Expiry <  POLCOM.Expiry THEN DO:
                LL_Repeat = yes.
                IF LL_ExcludeAnniversary THEN DO:
                   IF MONTH(LD_NextPremium) = MONTH(POLCOM.Expiry) THEN DO:
                      LL_Repeat = NO.
                   END.
                END.
             END.
             ELSE DO:
                LL_Repeat = NO.
             END.
          END.  /* POLICY-RENEWAL */
       END.
   END.
END.       
ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " EXTRACTED. " +
                 Trim(String(LI_NRec,">>>>>9")) + " Receipts.".
RUN DBSysLog IN DQ-LIB1 ("U/W", "Receipts", 31, LC_Work).
RUN UpdateSemaphore ("0", "UNLOCK").
RUN SaveFile.
MESSAGE TRIM(STRING(LI_NRec)) "Receipts were Extracted." SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateFacultative MAIN-FRAME 
PROCEDURE GenerateFacultative :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LI_EndorsNo   AS INT NO-UNDO.
DEF VAR LI_FacErr     AS INT NO-UNDO.
ASSIGN LI_FacErr = 0.
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-CESSION WHERE T-CESSION.FacSAR > 0:
       LI_EndorsNo = INTEGER(T-CESSION.CessStatus).
       RUN insur\GRecFac.p (T-CESSION.Pol_SerNo, LI_EndorsNo).
       IF RETURN-VALUE <> "" THEN
          LI_FacErr = LI_FacErr + 1.
       ASSIGN T-CESSION.CessStatus = "9".
   END.
END.
IF LI_FacErr > 0 THEN DO:
   LI_Error = LI_Error + LI_FacErr.
   RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IssueSUBFYL MAIN-FRAME 
PROCEDURE IssueSUBFYL :
&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE  TRANSITORY-ACC   "_GL-TRANSITORY"
&SCOPED-DEFINE  PREMIUM-INCOME   "REG-ACC-PROD"
&SCOPED-DEFINE  GL-COMMISSION    "_GL-COMMISSION"
&SCOPED-DEFINE  DUE-DISCOUNTS    "DUE-DISCOUNTS"

DEF VAR LC_PremIncAcc AS CHAR    NO-UNDO.
DEF VAR LC_UnpPremAcc AS CHAR    NO-UNDO.
DEF VAR LC_DiscGLAcc  AS CHAR    NO-UNDO.
DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR LI_DocSeq     AS INT     NO-UNDO.
DEF VAR LC_SubType    AS CHAR    NO-UNDO.
DEF VAR LD_CCTotal    AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DEC     NO-UNDO.
DEF VAR LD_FCurRate   AS DEC     NO-UNDO.
DEF VAR LD_CYDate     AS DATE    NO-UNDO.
DEF VAR LD_TotDBLC    AS DEC     NO-UNDO.
DEF VAR LD_TotCRLC    AS DEC     NO-UNDO.
DEF VAR LD_TotalFC    AS DEC     NO-UNDO.
DEF VAR LD_TotalLC    AS DEC     NO-UNDO.
DEF VAR LD_TotLC      AS DEC     NO-UNDO.
DEF VAR LI_Nbr        AS INT     NO-UNDO.
DEF VAR LD_DiscountLC AS DEC     NO-UNDO.
DEF VAR LD_DiscountCC AS DEC     NO-UNDO.
DEF VAR LD_AccNetFC   AS DEC     NO-UNDO.
DEF VAR LD_AccNetLC   AS DEC     NO-UNDO.
DEF VAR LD_AccNetCC   AS DEC     NO-UNDO.
DEF VAR LI_RoundLC    AS INT     NO-UNDO.

RUN lib\GetCYRat.p (LD_FromDate, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
 IF RETURN-VALUE = "ERROR" THEN RETURN "OLD-CY-RATES".
FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                     AND GLDOCHDR.Station_No  = LI_BOMStation NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN LI_DocNo = GLDOCHDR.Doc_No.
   ELSE LI_DocNo = 0.
ASSIGN LI_Error  = 0  LI_FirstDocNo = LI_DocNo + 1.
DO WITH FRAME MAIN-FRAME:
   FOR EACH PRODUCT NO-LOCK,
       EACH BRANCH WHERE BRANCH.Br_Code  = PRODUCT.Br_Code NO-LOCK:
       ASSIGN LC_ProdName = PRODUCT.Prod_Desc.
       DISPLAY LC_ProdName WITH FRAME MAIN-FRAME.
       FOR EACH CURRENCY NO-LOCK:
           RUN lib\GetCYRat.p (LD_FromDate, CURRENCY.Cur_Code, OUTPUT LD_Rate).
           ASSIGN LI_Work = INTEGER(CURRENCY.Cur_Code)
                  LD_CYRates[LI_Work] = LD_Rate.
           RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&UNPAID-PREMIUM}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                               OUTPUT LC_UnpPremAcc).
           IF RETURN-VALUE = "ERROR" THEN DO:
              RUN SetError ("Control A/c: " + {&GL-END-MONTH} + "-" + {&UNPAID-PREMIUM} + " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
              NEXT.
           END. 
           RUN lib\GetGLAcc.p ({&TRANSITORY-ACC} , {&PREMIUM-INCOME}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_PremIncAcc).
           IF RETURN-VALUE = "ERROR" THEN DO:
              RUN SetError ("Control A/c: " + {&TRANSITORY-ACC} + "-" + {&PREMIUM-INCOME} + " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
              NEXT.
           END. 

           RUN lib\GetGLAcc.p ({&GL-COMMISSION} , {&DUE-DISCOUNTS}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_DiscGLAcc).
           IF RETURN-VALUE = "ERROR" THEN DO:
              RUN SetError ("Control A/c: " + {&GL-COMMISSION} + "-" + {&DUE-DISCOUNTS} + " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
              NEXT.
           END. 
           ASSIGN LD_TotalFC = 0  LD_TotalLC = 0  LI_Nbr     = 0.
           ISSUE-ONE:
           FOR EACH T-SUBFYL WHERE T-SUBFYL.Is_Issued = no
                               AND T-SUBFYL.Acc_Dest  = PRODUCT.Acc_Dest
                               AND T-SUBFYL.Cur_Code  = CURRENCY.Cur_Code
                               AND T-SUBFYL.Product   = PRODUCT.Product NO-LOCK,
               EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-SUBFYL.Sub_SerNo,
               EACH POLCOM WHERE POLCOM.Pol_SerNo = T-SUBFYL.Pol_SerNo NO-LOCK:

               IF SUBFYL.Is_Issued THEN NEXT ISSUE-ONE.

               ASSIGN REP-MSG1 = "Policy: " + POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
                                 " Receipt: " + STRING(T-SUBFYL.Endors_No,">>>>>>>9").
                      REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 40 THEN "" ELSE REP-MSG2) + ">".         
               DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
              /* Read ahead to see why */
              ASSIGN SUBFYL.Agt_Code = POLCOM.Agt_Code.
              /* Adjust Conversion to Local C/Y */
              IF T-SUBFYL.Cur_Code <> "01" THEN DO:
                 ASSIGN LI_Work = INTEGER(T-SUBFYL.Cur_Code)
                        LI_CurDec = LI_RoundDec[LI_Work]
                        LD_NetLC = ROUND((POLCOM.Net_Frq * LD_CYRates[LI_Work]), LI_LCDec)
                        LD_NetLC = ROUND((T-SUBFYL.FC_Net     * LD_CYRates[LI_Work]), LI_LCDec)
                        LD_ChargesLC = ROUND((T-SUBFYL.FC_Charges * LD_CYRates[LI_Work]), LI_LCDec).
                 /* Did Net/LC or Charges/LC have Change? */
                 IF LD_NetLC <> T-SUBFYL.LC_Net THEN DO:
                    RUN SetStrategy (POLCOM.Rec_Type, POLCOM.Product, POLCOM.Policy_No, POLCOM.Str_No, OUTPUT cProdStr, OUTPUT iStrNo).
                    FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                                   AND PRODSTR.Str_No  = iStrNo NO-LOCK NO-ERROR.
                    IF NOT AVAILABLE PRODSTR THEN DO:
                       RUN SetError (REP-MSG1 + " STRATEGY: " + cProdStr + "-" + STRING(iStrNo,"9999") + " Not Found").
                       NEXT ISSUE-ONE.
                    END.
                    FIND TAXRULES WHERE TAXRULES.Reg_Code = "S"
                                    AND TAXRULES.Reg_No   = PRODSTR.Stamp_RegNo NO-LOCK NO-ERROR.
                    IF NOT AVAILABLE TAXRULES THEN DO:
                       RUN SetError (REP-MSG1 + " Stamps Rule# " + STRING(PRODSTR.Stamp_RegNo,"9999") + " Not Found").
                       NEXT ISSUE-ONE.
                    END.
                    LD_StampsRate = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).
                    FIND TAXRULES WHERE TAXRULES.Reg_Code = "T"
                                    AND TAXRULES.Reg_No   = PRODSTR.Tax_RegNo NO-LOCK NO-ERROR.
                    IF NOT AVAILABLE TAXRULES THEN DO:
                       RUN SetError (REP-MSG1 + " Tax Rule# " + STRING(PRODSTR.Tax_RegNo,"9999") + " Not Found").
                       NEXT ISSUE-ONE.
                    END.
                    LD_MunTaxRate = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).
                    ASSIGN LL_TaxExempt  = POLCOM.Computation
                           LL_StpExempt  = POLCOM.StpExempt
                           LD_StpRate    = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
                           LD_TaxRate    = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
                           LD_FixedLC    = T-SUBFYL.LC_Fixed 
                           LD_FixedFC    = T-SUBFYL.FC_Fixed
                           LI_RoundLC    = (IF T-SUBFYL.Cur_Code = "01" THEN LI_Rounding[1] ELSE (IF GC_CoDir = "Nisr" THEN 0 ELSE 1)).
                    RUN lib\Premium.p (POLCOM.Src_of_Bus, "01", LD_NetLC, 
                                       INPUT-OUTPUT LD_ChargesLC, 
                                       0, /* Cost */ LD_FixedLC, /* Fixed */ LD_StpRate, LD_TaxRate, LI_Rounding[1],
                                       OUTPUT  LD_StampsLC, OUTPUT  LD_TaxLC, OUTPUT  LD_TotLC).
                    /* MESSAGE "Changing Premium in LC". */
                    ASSIGN T-SUBFYL.LC_Net = LD_NetLC  T-SUBFYL.LC_Charges = LD_ChargesLC
                           T-SUBFYL.LC_Fixed = LD_FixedLC  T-SUBFYL.LC_Stamps = LD_StampsLC
                           T-SUBFYL.LC_Tax = LD_TaxLC  T-SUBFYL.LC_Total = LD_TotLC
                           SUBFYL.LC_Net = LD_NetLC  SUBFYL.LC_Charges = LD_ChargesLC
                           SUBFYL.LC_Stamps = LD_StampsLC  SUBFYL.LC_Tax = LD_TaxLC
                           SUBFYL.LC_Total      = LD_TotLC.
                    FIND UNPAID WHERE UNPAID.ReferCode = "POL#"
                                  AND UNPAID.SerialNo  = SUBFYL.Sub_SerNo EXCLUSIVE-LOCK NO-ERROR.
                    IF NOT AVAILABLE UNPAID THEN DO:
                       RUN SetError (REP-MSG1 + " - UNPAID Record Not Found").
                       UNDO ISSUE-ONE, NEXT ISSUE-ONE.
                    END.
                    ASSIGN UNPAID.TotalLC = LD_TotLC.
                 END.
              END.
              
              IF T-SUBFYL.Pay_Mode = "A" THEN DO:
                 ASSIGN LC_Libelle = "Receipt " + T-SUBFYL.Product + "/" + TRIM(STRING(T-SUBFYL.Policy_No,">>>>>>>9")) +
                                     "/" + TRIM(STRING(T-SUBFYL.Endors_No,">>>>>>>9")) +
                                     " Period: " + STRING(T-SUBFYL.Inception,"99/99/9999") + " - " +
                                     STRING(T-SUBFYL.Expiry,"99/99/9999")
                        LI_DocNo   = LI_DocNo + 1
                        LD_DiscountLC  = ROUND((T-SUBFYL.Discount * LD_CYRates[LI_Work]), 0).
                 RUN CreateDocHdr (LC_Libelle, LI_DocNo).
                 IF T-SUBFYL.Cur_Code = SYSENV.Budget_Cur THEN
                    ASSIGN LD_CCTotal    = T-SUBFYL.FC_Total
                           LD_DiscountCC = T-SUBFYL.Discount.
                 ELSE
                    ASSIGN LD_CCTotal    = ROUND(LD_TotLC    / LD_CCurRate, LI_CCDec)
                           LD_DiscountCC = ROUND(LD_DiscountLC / LD_CCurRate, LI_CCDec).

                 /* DEBIT Transaction */
                 FIND ACCOUNTS WHERE ACCOUNTS.PIN     = T-SUBFYL.Acc_PIN
                                 AND ACCOUNTS.PIN_Seq = T-SUBFYL.Acc_PIN_Seq
                                  NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE ACCOUNTS THEN DO:
                    RUN SetError (REP-MSG1 + " - A/c: " + TRIM(STRING(T-SUBFYL.Acc_PIN,">>>>>>>9")) + "-" +
                                            STRING(T-SUBFYL.Acc_PIN_Seq,"99") + " Not Found").
                    UNDO ISSUE-ONE, NEXT ISSUE-ONE.
                 END.
                 ASSIGN LD_AccNetFC = (T-SUBFYL.FC_Total - T-SUBFYL.Discount)
                        LD_AccNetLC = (T-SUBFYL.LC_Total - LD_DiscountLC)
                        LD_AccNetCC = (LD_CCTotal - LD_DiscountCC)
                        LI_DocSeq   = 1.
                 RUN CreateDocDetail (LI_DocNo, LI_DocSeq, T-SUBFYL.Acc_PIN, T-SUBFYL.Acc_PIN_Seq, LC_Libelle, T-SUBFYL.Cur_Code, CURRENCY.Cur_Code,
                                      ACCOUNTS.GL_No, -1, LD_AccNetFC, LD_AccNetLC, LD_AccNetCC, LD_AccNetFC).

                 /* DEBIT Discount if Any */
                 IF T-SUBFYL.Discount > 0 THEN DO:
                    LI_DocSeq = LI_DocSeq + 1.
                    RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", CURRENCY.Cur_Code,
                                         LC_DiscGLAcc, -1, LD_DiscountLC, LD_DiscountLC, LD_DiscountCC, T-SUBFYL.Discount).
                 END.
                 
                 /* CREDIT Transaction */
                 LI_DocSeq = LI_DocSeq + 1.
                 RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", CURRENCY.Cur_Code,
                                      LC_PremIncAcc, 1, T-SUBFYL.LC_Total, T-SUBFYL.LC_Total, LD_CCTotal, T-SUBFYL.FC_Total).
              END.
              ELSE DO:     /* Non Current A/c Receipts */
                 ASSIGN LI_Nbr     = LI_Nbr     + 1
                        LD_TotalFC = LD_TotalFC + T-SUBFYL.FC_Total
                        LD_TotalLC = LD_TotalLC + T-SUBFYL.LC_Total.
              END.

              /* If Long_Term Product and we're at the Anniversary then we need
                    to Create a R/I Record */
              IF PRODUCT.Long_Term THEN DO:
                 IF MONTH(T-SUBFYL.Inception) = MONTH(POLCOM.Expiry) THEN DO:
                    ASSIGN LD_RINetPrm = POLCOM.Net_Premium
                           LD_RIExpiry = POLCOM.NextRIPrem.
                    FIND LAST CESSION WHERE CESSION.Product = POLCOM.Product
                                        AND CESSION.Policy_No = POLCOM.Policy_No
                                        AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                                        AND CESSION.CSerNo    < (POLCOM.Policy_Seq * 100)
                                        AND CESSION.Rec_Sign  = "0" USE-INDEX CESSION NO-LOCK NO-ERROR.
                    LI_PrvCess = (IF AVAILABLE CESSION THEN CESSION.CSerNo ELSE 0).
                    RUN CreateRICession. 
                    IF RETURN-VALUE = "ERROR" THEN DO:
                       RUN SetError (REP-MSG1 + " - Error Creating R/I Cessions!").
                       UNDO ISSUE-ONE, NEXT ISSUE-ONE.
                    END.
                 END.
              END.
              /* Flag meaning that Subscription was Done - will be cleaned later */
              ASSIGN SUBFYL.Agt_Code = "OK-" + SUBFYL.Agt_Code.
           END. /* FOR EACH T-SUBFYL... */
           
           IF LI_Nbr > 0 THEN DO:
              ASSIGN LC_Libelle = "Month: " + SUBSTR(STRING(LD_FromDate,"99/99/9999"),4) + " (" +
                                  TRIM(STRING(LI_Nbr,">>>>>9")) + " Receipts) Product: " + PRODUCT.Product +
                                  " in " + CURRENCY.Cur_Short
                     LI_DocNo   = LI_DocNo + 1.
              RUN CreateDocHdr (LC_Libelle, LI_DocNo).
              IF CURRENCY.Cur_Code = SYSENV.Budget_Cur THEN
                 ASSIGN LD_CCTotal = LD_TotalFC.
              ELSE
                 ASSIGN LD_CCTotal = ROUND(LD_TotalLC / LD_CCurRate, LI_CCDec).

              /* DEBIT Transaction */
              RUN CreateDocDetail (LI_DocNo, 1, 0, 0, LC_Libelle, "01", CURRENCY.Cur_Code,
                                   LC_UnpPremAcc, -1, LD_TotalLC, LD_TotalLC, LD_CCTotal, LD_TotalFC).

              /* CREDIT Transaction */
              RUN CreateDocDetail (LI_DocNo, 2, 0, 0, LC_Libelle, "01", CURRENCY.Cur_Code,
                                   LC_PremIncAcc, 1, LD_TotalLC, LD_TotalLC, LD_CCTotal, LD_TotalFC).
           END.
       END.
   END.
   /* Generate Facultative A/c Documents */
   RUN GenerateFacultative.
   IF RETURN-VALUE = "ERROR" THEN LEAVE.

   RUN UpdateDocHdr.
   IF RETURN-VALUE = "ERROR" THEN LEAVE.

   LI_Work = 0.
   UPDATE-LOOP:
   FOR EACH T-SUBFYL,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-SUBFYL.Pol_SerNo NO-LOCK,
       EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-SUBFYL.Sub_SerNo:
       RUN insur\CrPrnDoc.p (BUFFER POLCOM, "03", SUBFYL.Sub_SerNo, "").
       IF SUBSTR(SUBFYL.Agt_Code,1,3) <> "OK-" THEN DO:
          LI_Work = LI_Work + 1.
          NEXT UPDATE-LOOP.
       END.
       ASSIGN T-SUBFYL.Is_Issued = yes
              SUBFYL.Is_Issued = yes
              SUBFYL.Issued = LD_FromDate
              SUBFYL.Agt_Code = SUBSTR(SUBFYL.Agt_Code,4).

       FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PRODUCT THEN DO:
          RUN SetError ("Missing Product - Commission Not Created!").
          UNDO UPDATE-LOOP, NEXT UPDATE-LOOP.
       END.
       FIND UNPAID WHERE UNPAID.ReferCode = "POL#"
                     AND UNPAID.SerialNo  = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE UNPAID THEN DO:
          RUN SetError ("Missing UNPAID - Commission Not Created!").
          UNDO UPDATE-LOOP, NEXT UPDATE-LOOP.
       END.

       RUN IssueUpdate.
       IF RETURN-VALUE <> "" THEN UNDO UPDATE-LOOP, NEXT UPDATE-LOOP.
   END.

   ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " Issuing Subscriptions " + 
                    Trim(String(LI_NRec,">>>>>9")) + " Receipts, w/ " +
                    Trim(String(LI_Error + LI_Work,">>>>>9")) + " Error(s)".
   RUN DBSysLog IN DQ-LIB1 ("U/W", "Receipts", 31, LC_Work).
   IF LI_Work = 0 THEN DO:
      /* Update/Release Semaphore */
      FIND CURRENT CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      ASSIGN CODES.Code_Status = no
             CODES.Arb_Full    = ""
             CODES.Repl_With   = "".
      FIND CURRENT CODES NO-LOCK NO-ERROR.
   END.
END.

IF LI_Error = 0 THEN DO:
   RUN SaveFile.
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
   MESSAGE "Accounting Transactions Were Generated" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "".
END.
ELSE DO:
   ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " ACC.GENERATED. " + 
                    Trim(String(LI_NRec,">>>>>9")) + " Receipts, w/ " +
                    Trim(String(LI_Error,">>>>>9")) + "Error(s)".
   RUN SysLog IN DQ-LIB1 ("RECEIPTS - " + LC_Work).
   RUN util\ViewFilD.w (LC_FileErr).
   FOR EACH T-GLDOCHDR:
       DELETE T-GLDOCHDR.
   END.
   FOR EACH T-GLDOCDET:
       DELETE T-GLDOCDET.
   END.
   FOR EACH T-CESSION:
       DELETE T-CESSION.
   END.
   FOR EACH T-FACESS:
       DELETE T-FACESS.
   END.
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
   MESSAGE "Error(s) Occured - Operation was Aborted!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IssueUpdate MAIN-FRAME 
PROCEDURE IssueUpdate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
 UPDATE-TRN:
 DO TRANSACTION:
    IF PRODUCT.ALPRODUCT THEN DO:
         RUN value(GetProgram("insur\prod\alp\ReceiptUpdate.p", GL_Develop)) (BUFFER polcom, BUFFER subfyl, BUFFER unpaid).
         IF RETURN-VALUE <> "" THEN DO:
             MESSAGE "alp" RETURN-VALUE.
             RUN SetError ("ALP PREMIUM ERROR - " + RETURN-VALUE).
             UNDO UPDATE-TRN, RETURN "error".
         END.
    END.

    IF SUBFYL.Pay_Mode = "A" AND 
       SUBFYL.Com_Rate <> 0  THEN DO:
       RUN SetStrategy (POLCOM.Rec_Type, POLCOM.Product, POLCOM.Policy_No, POLCOM.Str_No, OUTPUT cProdStr, OUTPUT iStrNo).
       FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                      AND PRODSTR.Str_No  = iStrNo  NO-LOCK NO-ERROR.
         IF NOT AVAILABLE PRODSTR THEN DO:
            RUN SetError ("Missing Strategy - Commission Not Created!").
            RETURN "". /* UNDO UPDATE-TRN, RETURN "error". Do not UNDO */
         END.
       RUN insur\CrSubCom.p (BUFFER POLCOM, 
                             BUFFER SUBFYL,
                             BUFFER PRODUCT,
                             BUFFER PRODSTR).
       IF RETURN-VALUE <> "" THEN DO:
          RUN SetError (RETURN-VALUE + " - Commission Not Created!").
          RETURN "". /* UNDO UPDATE-TRN, RETURN "error". Do Not Undo */
       END.
    END.
 END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile MAIN-FRAME 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN REP-MSG1 = "Loading Receipts file, Please wait..."
          LI_Work  = 0
          LI_NRec  = 0.
   DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
   RUN CleanTempTables.
   INPUT STREAM R-STREAM FROM VALUE(LC_FileName).
   REPEAT:
      CREATE T-SUBFYL.
      IMPORT STREAM R-STREAM T-SUBFYL.
      ASSIGN LI_Work  = LI_Work + 1
             LI_NRec  = LI_NRec + 1
             REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 40 THEN "" ELSE REP-MSG2) + ">"
             REP-MSG1 = "Loading Receipt# " + TRIM(STRING(LI_work, ">>>,>>9")) + " Please wait...".
      DISPLAY REP-MSG1 
              REP-MSG2
            WITH FRAME MAIN-FRAME.
   END.
   FIND T-SUBFYL WHERE T-SUBFYL.Sub_SerNo = 0 NO-ERROR.
   IF AVAILABLE T-SUBFYL THEN DELETE T-SUBFYL.
   
   INPUT STREAM R-STREAM CLOSE.
   HIDE REP-MSG1 REP-MSG2 
     IN FRAME MAIN-FRAME.
   ASSIGN REP-MSG1 = "Computing Totals, Please Wait...".
   DISPLAY REP-MSG1 
      WITH FRAME MAIN-FRAME.
   FOR EACH T-SUBFYL NO-LOCK:
       REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 40 THEN "" ELSE REP-MSG2) + ">".
       RUN UpdateTotals.
       DISPLAY REP-MSG2
          WITH FRAME MAIN-FRAME.
   END.
   HIDE REP-MSG1 REP-MSG2 IN FRAME MAIN-FRAME.
   ASSIGN LC_Work = "File of Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " LOADED. " +
                    Trim(String(LI_NRec,">>>>>9")) + " Receipts.".
   RUN SysLog IN DQ-LIB1 ("RECEIPTS - " + LC_Work).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW
          FOR EACH T-SUBFYL NO-LOCK,
              EACH POLCOM OF T-SUBFYL NO-LOCK,
              EACH CURRENCY OF T-SUBFYL NO-LOCK.
   OPEN QUERY TOT-BRW
        FOR EACH T-TOTALS NO-LOCK,
            EACH PRODUCT  WHERE PRODUCT.Product = T-TOTALS.T-Product NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = T-TOTALS.T-Cur NO-LOCK.   
   DISPLAY MAIN-BRW
           TOT-BRW
      WITH FRAME MAIN-FRAME.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFile MAIN-FRAME 
PROCEDURE SaveFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_FileName = LC_FilesLoc + "PR" + 
                        STRING(LI_Year,"9999") + STRING(LI_Month,"99") + ".RCD".
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName).
   FOR EACH T-SUBFYL NO-LOCK:
       EXPORT STREAM R-STREAM T-SUBFYL.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDates MAIN-FRAME 
PROCEDURE SetDates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_FromDate  = DATE(LI_Month, 01, LI_Year).
   IF LI_Month = 12 THEN
      ASSIGN LD_ToDate = DATE(12, 31, LI_Year).
   ELSE 
      ASSIGN LD_ToDate = DATE(LI_Month + 1, 01, LI_Year)
             LD_ToDate = LD_ToDate - 1.

   ASSIGN LC_FileName = LC_FilesLoc + "PR" + 
                        STRING(LI_Year,"9999") + STRING(LI_Month,"99") + ".RCD"
          LC_ExportFile = LC_FilesLoc + "PR" + 
                        STRING(LI_Year,"9999") + STRING(LI_Month,"99") + ".RXF"
          LC_FileErr  = LC_FilesLoc + "PR" + 
                        STRING(LI_Year,"9999") + STRING(LI_Month,"99") + ".ERR".

   IF LD_FromDate < LD_CurrentMonth THEN
      LC_ProcessStatus = "2".
   ELSE
      IF LD_FromDate = LD_CurrentMonth THEN
         LC_ProcessStatus = LC_CurrentStatus.
      ELSE
         LC_ProcessStatus = "".
   DISPLAY LD_FromDate
           LD_ToDate
           LC_ProcessStatus
      WITH FRAME MAIN-FRAME.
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
DEF INPUT PARAMETER PC_Msg      AS CHAR     NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Error = LI_Error + 1.
   RUN SysLog IN DQ-LIB1 ("RECEIPTS - *** ERROR " + PC_Msg + " ***").
   IF LI_Error = 1 THEN DO:
      OUTPUT STREAM E-STREAM TO VALUE(LC_FileErr).
      DISPLAY "Receipts Extraction / Generation Errors at:" 
              TODAY FORMAT "99/99/9999"
              "User:" 
              GC_UserID FORMAT "X(12)" SKIP(1)
              "Error Prd PolicyNo Receipt# Inception  Expiry     Error Message" SKIP
              "----- --- -------- -------- ---------- ---------- -------------" SKIP
      WITH FRAME ERRHDR-FRAME NO-BOX NO-LABEL WIDTH 132 STREAM-IO.
   END.
   ELSE DO:
      OUTPUT STREAM E-STREAM TO VALUE(LC_FileErr) APPEND.
   END.
   DISPLAY STREAM E-STREAM
           LI_Error                 FORMAT ">>>>9"
           T-SUBFYL.Product         FORMAT "XXX"      WHEN AVAILABLE T-SUBFYL
           T-SUBFYL.Policy_No       FORMAT ">>>>>>>9" WHEN AVAILABLE T-SUBFYL
           T-SUBFYL.Endors_No       FORMAT ">>>>>>>9" WHEN AVAILABLE T-SUBFYL
           T-SUBFYL.Inception       FORMAT "99/99/9999" WHEN AVAILABLE T-SUBFYL
           T-SUBFYL.Expiry          FORMAT "99/99/9999" WHEN AVAILABLE T-SUBFYL
           PC_Msg                   FORMAT "X(80)"
      WITH FRAME ERROR-FRAME DOWN NO-BOX NO-LABEL WIDTH 132 STREAM-IO.
   DOWN STREAM E-STREAM 1 WITH FRAME ERROR-FRAME.
   OUTPUT STREAM E-STREAM CLOSE.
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
    RUN lib\CanDoIt.p  ("RECEIPTS", "EXTRACT", OUTPUT LL_Work).
    IF NOT LL_Work THEN DO:
       MESSAGE "Sorry, but you're not Authorized to run this Process." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.
    RUN lib\CheckTrn.p.
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".    

    ASSIGN LI_Printed  = 0
           LC_ErrCYRates = ""
           LD_CYRates  = 0
           LL_FxdStpExempt = (GC_CoDir <> "ADIR").
    
    FIND FIRST SYSENV NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
      ASSIGN LD_1CopyLC = SYSENV.LC_Fxd_Stp
             LL_OnePayCheck = (INDEX(SYSENV.CRCField,"-OPK-") > 0).
    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
      ASSIGN LC_FilesLoc = LC_FilesLoc + "\insur\Bord\".
    RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-FIXED-STP", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN LC_Work = "0".
    LI_FixedStp = INTEGER(LC_Work).
    
    RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-USE-RNWNO", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN LC_Work = "no".
    LL_UseRenewalNos = (LC_Work = "yes").
    IF GC_CoDir = "ADIR" THEN
       LL_UseRenewalNos = no.
    
    RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-FIXED-STP", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN LC_Work = "0".
    LI_FixedStp = INTEGER(LC_Work).

    RUN lib\SysParam.p ("_SYSTEM.INI", "_OPK-DEPLOYMENT", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN DO:
        ASSIGN LL_OnePayCheck = no
               LD_OPKDate = TODAY.
     END.
     ELSE DO:
        LD_OPKDate = DATE(LC_Work).
     END.
    FIND CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                 AND CODES.Code     = "RECEIPTS" NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN DO:
       MESSAGE "Missing Semaphore Record" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    
    ASSIGN SEMA-RECID = RECID(CODES)
           LI_Month = INTEGER(ENTRY(1,CODES.Eng_Full, "/")) + 
                      (IF TRIM(CODES.Arb_Full) = "" THEN 1 ELSE 0)
           LI_Year  = INTEGER(ENTRY(2,CODES.Eng_Full, "/"))
           LC_ProcessStatus = CODES.Arb_Full
           LC_CurrentStatus = CODES.Arb_Full.
    IF LI_Month = 13 THEN
       ASSIGN LI_Month = 1
              LI_Year  = LI_Year + 1.
    ASSIGN LC_Months       = {incl\Months.i}
           CB_Months:LIST-ITEMS = LC_Months
           CB_Months       = ENTRY(LI_Month, LC_Months)
           LD_CurrentMonth = DATE(LI_Month,01,LI_Year)
           LD_CYDate = (IF LD_CurrentMonth > TODAY THEN TODAY ELSE LD_CurrentMonth)
           LL_Work = GL_Develop.
    
    FOR EACH CURRENCY NO-LOCK:
        IF CURRENCY.Cur_Code = "01" THEN DO:
           {insur\GetRound.i CURRENCY.Cur_Code LI_Work}
           ASSIGN LD_CYRates[1]  = 1
                  LI_Rounding[1] = (IF GC_CoDir = "Nisr" THEN 0 ELSE LI_Work)
                  LI_RoundDec[1] = CURRENCY.Nbr_Dec.
        END.
        ELSE DO:
           IF CURRENCY.Last_Update < LD_CYDate THEN
              LC_ErrCYRates = LC_ErrCYRates + " " + CURRENCY.Cur_Short.
           RUN lib\GetCYRat.p (LD_CYDate, CURRENCY.Cur_Code, OUTPUT LD_Rate).
           ASSIGN LI_Work = INTEGER(CURRENCY.Cur_Code)
                  LD_CYRates[LI_Work] = LD_Rate.
           ASSIGN LI_Rounding[LI_Work] = 1
                  LI_RoundDec[LI_Work] = CURRENCY.Nbr_Dec.
        END.
    END.
    ASSIGN GL_Develop = LL_Work
           LI_LCDec = (IF LOOKUP(GC_CoDir,"Nisr") > 0 THEN LI_RoundDec[1] ELSE 0)
           LI_CCDec = LI_RoundDec[INTEGER(SYSENV.Budget_Cur)].

    RUN lib\SysParam.p ("_SYSTEM.INI", "_BOM-STATION", OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN DO:
        MESSAGE "Unknown Beginning of Month Station!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
     END.
    ASSIGN LI_BOMStation = INTEGER(LC_Work)
           cExcludeProducts = ""
           cExcludeFrequencies = "".
    FOR EACH CODES WHERE CODES.Tbl_Name = "_RECEIPTS-XCL" NO-LOCK:
        ASSIGN cExcludeProducts = cExcludeProducts + "," + CODES.CODE
               cExcludeFrequencies = cExcludeFrequencies + "," + CODES.Eng_Short.
    END.
    IF cExcludeProducts <> "" THEN DO:
       ASSIGN cExcludeProducts = SUBSTR(cExcludeProducts,2)
              cExcludeFrequencies = SUBSTR(cExcludeFrequencies,2).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetStrategy MAIN-FRAME 
PROCEDURE SetStrategy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER cRecType AS CHAR NO-UNDO.
DEF INPUT  PARAMETER cProduct AS CHAR NO-UNDO.
DEF INPUT  PARAMETER iPolicy  AS INT  NO-UNDO.
DEF INPUT  PARAMETER iStr_No  AS INT  NO-UNDO.
DEF OUTPUT PARAMETER xProdStr AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER xStrNo   AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND FLEETDET WHERE FLEETDET.Rec_Type = cRecType
                   AND FLEETDET.Product  = cProduct
                   AND FLEETDET.Policy_No = iPolicy NO-LOCK NO-ERROR.
   IF AVAILABLE FLEETDET THEN DO:
      ASSIGN xProdStr = TRIM(cProduct) + "-" + TRIM(STRING(FLEETDET.Pol_SerNo))
             xStrNo   = FLEETDET.FleetSeq.
   END.
   ELSE DO:
      ASSIGN xProdStr = cProduct
             xStrNo   = iStr_No.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDocHdr MAIN-FRAME 
PROCEDURE UpdateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Error        AS LOG      NO-UNDO.
DEF VAR LR_RECID        AS RECID    NO-UNDO.

FOR EACH T-GLDOCHDR:
    FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                          AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                          AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
        RUN ControlDocument.
        ASSIGN T-GLDOCHDR.Nbr_Details = T-GLDOCHDR.Nbr_Details + 1.
        IF T-GLDOCDET.LC_Amount < 0
           THEN T-GLDOCHDR.LC_Debit  = T-GLDOCHDR.LC_Debit  - T-GLDOCDET.LC_Amount.
           ELSE T-GLDOCHDR.LC_Credit = T-GLDOCHDR.LC_Credit + T-GLDOCDET.LC_Amount.
    END.
    ASSIGN T-GLDOCHDR.Balanced = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit).
    IF NOT T-GLDOCHDR.Balanced THEN DO:
      /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                  LC Amounts              Date: Sep. 27th, 1999 */
      RUN acc\gl\TDocAdjLC.p (LR_RECID).   /* Try to Adjust */
      IF RETURN-VALUE = "" THEN DO:
         ASSIGN T-GLDOCHDR.LC_Debit    = 0
                T-GLDOCHDR.LC_Credit   = 0
                T-GLDOCHDR.Nbr_Details = 0.
         FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                               AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                               AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
             RUN ControlDocument.
             ASSIGN T-GLDOCHDR.Nbr_Details = T-GLDOCHDR.Nbr_Details + 1.
             IF T-GLDOCDET.LC_Amount < 0
                THEN T-GLDOCHDR.LC_Debit  = T-GLDOCHDR.LC_Debit  - T-GLDOCDET.LC_Amount.
                ELSE T-GLDOCHDR.LC_Credit = T-GLDOCHDR.LC_Credit + T-GLDOCDET.LC_Amount.
         END.
         ASSIGN T-GLDOCHDR.Balanced = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit).
         IF NOT T-GLDOCHDR.Balanced THEN DO:
            RUN SetError (T-GLDOCHDR.Doc_Desc + " - UNBALANCED(W/ADJ)").
         END.
      END.
      ELSE DO:
         RUN SetError (T-GLDOCHDR.Doc_Desc + " - UNBALANCED"). 
      END.
    END.
END.

IF LI_Error > 0 THEN RETURN "ERROR".

FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                     AND GLDOCHDR.Station_No  = LI_BOMStation NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN LI_Work = GLDOCHDR.Doc_No + 1.
   ELSE LI_Work = 1.

IF LI_FirstDocNo <> LI_Work THEN DO:
   MESSAGE "Someone else have used the Station#" LI_BOMStation "while you were" SKIP
           "Committing the Extracted Receipt. This will create a Conflict with" SKIP
           "the Generated A/c Document." SKIP(1)
           "Therefore, I'll Quit this Process, and you MUST RE-RUN it again!" SKIP(1)
      VIEW-AS ALERT-BOX WARNING
     TITLE "A/c Generation Conflict!!!".
   RETURN "CONFLICT".
END.

RUN DumpAll.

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
    LL_Error = no.
    RUN acc\gl\Doc-Post.p (LR_RECID).
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Error [" + RETURN-VALUE + "] Occured while Posting Document!" SKIP(1)
              "Please Inform Data Quest Immediately." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       ASSIGN LC_Work = GC_Dir + "GLDocErr.txt"
              LL_Error = yes.
       RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
       RUN util\ViewFilD.w (LC_WORK).
    END.
    IF LL_Error THEN
       UNDO, RETURN "ERROR-POSTING".
END.

FOR EACH T-CESSION NO-LOCK:
    CREATE CESSION.
    BUFFER-COPY T-CESSION 
             TO   CESSION.
END.

FOR EACH T-FACESS NO-LOCK:
    CREATE FACESS.
    BUFFER-COPY T-FACESS
             TO   FACESS.
END.
/*
IF GL_Develop THEN DO:
   OPEN QUERY DOC-BRW
          FOR EACH T-GLDOCHDR NO-LOCK,
              EACH T-GLDOCDET OF T-GLDOCHDR NO-LOCK.
   DISPLAY DOC-BRW WITH FRAME MAIN-FRAME.
   ENABLE  DOC-BRW WITH FRAME MAIN-FRAME.
END.
*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateSemaphore MAIN-FRAME 
PROCEDURE UpdateSemaphore :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Status   AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_Action   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME
   ON ERROR UNDO, RETURN "ERROR":
   FIND CODES WHERE RECID(CODES) = SEMA-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   CASE PC_Action:
        WHEN "LOCK" THEN DO:
             ASSIGN CODES.Code_Status = yes
                    CODES.Eng_Full    = STRING(MONTH(LD_FromDate),"99/") +
                                        STRING(YEAR(LD_FromDate),"9999")
                    CODES.Repl_With   = GC_UserID
                    CODES.Arb_Full    = PC_Status
                    LC_CurrentStatus  = PC_Status.
         END.
        WHEN "UNLOCK" THEN DO:
             ASSIGN CODES.Code_Status = no
                    CODES.Repl_With   = ""
                    CODES.Arb_Full    = PC_Status
                    LC_CurrentStatus  = PC_Status.
         END.
        WHEN "UPDATE" THEN DO:
             ASSIGN CODES.Arb_Full    = PC_Status
                    LC_CurrentStatus  = PC_Status.
         END.
   END CASE.
   FIND CODES WHERE RECID(CODES) = SEMA-RECID NO-LOCK NO-ERROR.
   ASSIGN LC_ProcessStatus = PC_Status.
   DISPLAY LC_ProcessStatus
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateTotals MAIN-FRAME 
PROCEDURE UpdateTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND T-TOTALS WHERE T-TOTALS.T-Product = T-SUBFYL.Product
                   AND T-TOTALS.T-Cur     = T-SUBFYL.Cur_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-TOTALS THEN DO:
      RUN CreateTotals (T-SUBFYL.Product, T-SUBFYL.Cur_Code).
   END.
   ASSIGN  T-TOTALS.Nbr        = T-TOTALS.Nbr + 1
           T-TOTALS.Net [1]    = T-TOTALS.Net [1]    + T-SUBFYL.FC_Net 
           T-TOTALS.Charges[1] = T-TOTALS.Charges[1] + T-SUBFYL.FC_Charges 
           T-TOTALS.Cost [1]   = T-TOTALS.Cost [1]   + T-SUBFYL.FC_Cost 
           T-TOTALS.Fixed [1]  = T-TOTALS.Fixed [1]  + T-SUBFYL.FC_Fixed 
           T-TOTALS.Stamps [1] = T-TOTALS.Stamps [1] + T-SUBFYL.FC_Stamps 
           T-TOTALS.Tax [1]    = T-TOTALS.Tax [1]    + T-SUBFYL.FC_Tax 
           T-TOTALS.Total [1]  = T-TOTALS.Total [1]  + T-SUBFYL.FC_Total
           T-TOTALS.Net [2]    = T-TOTALS.Net [2]    + T-SUBFYL.LC_Net 
           T-TOTALS.Charges[2] = T-TOTALS.Charges[2] + T-SUBFYL.LC_Charges 
           T-TOTALS.Cost [2]   = T-TOTALS.Cost [2]   + T-SUBFYL.LC_Cost 
           T-TOTALS.Fixed [2]  = T-TOTALS.Fixed [2]  + T-SUBFYL.LC_Fixed 
           T-TOTALS.Stamps [2] = T-TOTALS.Stamps [2] + T-SUBFYL.LC_Stamps 
           T-TOTALS.Tax [2]    = T-TOTALS.Tax [2]    + T-SUBFYL.LC_Tax 
           T-TOTALS.Total [2]  = T-TOTALS.Total [2]  + T-SUBFYL.LC_Total.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:
-------------------------------------------------------------*/
DEF VAR cOption AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LD_FromDate > LD_CurrentMonth THEN DO:
      MESSAGE "You May Not Skip a Month!" SKIP(1)
              "Month to Process is:" SUBSTR(STRING(LD_CurrentMonth,"99/99/9999"),4)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LL_Work = (SEARCH(LC_FileName) <> ?).        /* True = File Found */
   IF LD_FromDate = LD_CurrentMonth THEN DO:
      IF LL_Work THEN DO:
         IF LC_CurrentStatus < "1" THEN DO:     /* Extracted */
            ASSIGN LL_Work = no
                   cOption = "3".
            RUN util/InpRadio.w ("23", "Select Option...",
                                 "Re-Extract Receipts,Load Already Extracted Receipts,Cancel - Do Nothing|1,2,3",
                                 "Attention! " + GC_UserID + chr(10) +
                                  "Receipts for the Month of: " + CB_Months:SCREEN-VALUE + 
                                  "/" + LI_Year:SCREEN-VALUE + " were Already Extracted.",
                                  INPUT-OUTPUT cOption,
                                  INPUT-OUTPUT LL_Work).
            IF LL_Work OR cOption = "3" THEN RETURN "ERROR".
            LL_Work = (cOption = "1").
            /*
            MESSAGE "Attention! Receipts File Already Exists." SKIP
                    "Would you like to Re-Extract Receipts?" SKIP(1)
                    "Note: a NO answer will Load the Existing file" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
              TITLE "Please Confirm..."
             UPDATE LL_Work.
            IF LL_Work = ? THEN RETURN "ERROR". */
         END.
         ELSE DO:
            LL_Work = no.
         END.
         IF NOT LL_Work THEN DO:
            RUN LoadFile.
            RETURN "OLD".
         END.
      END.
      IF LC_ErrCYRates <> "" THEN DO:
         MESSAGE "Rates of the following Currency(ies) are not Up to date!" SKIP(1)
                 LC_ErrCYRates SKIP(1)
                 "              Please Update rates and Retry."
            VIEW-AS ALERT-BOX INFORMATION.
         IF NOT GL_Develop THEN RETURN "ERROR".
      END.
   END.
   ELSE DO:
      IF NOT LL_Work THEN DO:
         MESSAGE "Could Not Find Receipts file for:"
                 SUBSTR(STRING(LD_FromDate,"99/99/9999"),4)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      RUN LoadFile.
      RETURN "OLD".
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

