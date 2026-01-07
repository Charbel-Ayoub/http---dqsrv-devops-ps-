&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.
DEFINE TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.
DEFINE TEMP-TABLE T-TECHSUM NO-UNDO LIKE TECHSUM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\EomSubAc.w
 Description: End of Month Subscriptions Accounting
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF
{incl\GetProg.i}

&SCOPED-DEFINE DOCUMENTS-DIR        "_DOCUMENTS-DIR"
&SCOPED-DEFINE GovernmentAgency     "9900"

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEF VAR LL_PrintSummary  AS LOG  NO-UNDO.
DEF VAR LL_SendToExcel   AS LOG  NO-UNDO.

DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LI_Printed      AS INT  NO-UNDO.

/* incl\MakeRep.i */            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.
DEF STREAM E-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename AS CHAR     NO-UNDO.
DEF VAR LC_FileErr  AS CHAR     NO-UNDO.
DEF VAR LI_Error    AS INT      NO-UNDO.
DEF VAR LC_HdrDate  AS CHAR     NO-UNDO.
DEF VAR LD_1CopyLC  AS DEC      NO-UNDO.
DEF VAR LD_Rate     AS DEC      NO-UNDO.
DEF VAR LC_FilesLoc AS CHAR     NO-UNDO.
DEF VAR LC_Journal  AS CHAR     NO-UNDO.

/* END VARIABLES.           *****************************************/

DEF VAR LI_RoundUp      AS INT   NO-UNDO.
DEF VAR LC_Months       AS CHAR  NO-UNDO.
DEF VAR LI_Month        AS INT   NO-UNDO.

DEF VAR LD_NetFrq       AS DEC   NO-UNDO.
DEF VAR LD_ChargesFC    AS DEC   NO-UNDO.
DEF VAR LD_StampsFC     AS DEC   NO-UNDO.
DEF VAR LD_TaxFC        AS DEC   NO-UNDO.
DEF VAR LD_TotalFC      AS DEC   NO-UNDO.
DEF VAR LD_NetLC        AS DEC   NO-UNDO.
DEF VAR LD_ChargesLC    AS DEC   NO-UNDO.
DEF VAR LD_StampsLC     AS DEC   NO-UNDO.
DEF VAR LD_TaxLC        AS DEC   NO-UNDO.
DEF VAR LD_TotalLC      AS DEC   NO-UNDO.
DEF VAR LD_DiscountFC   AS DEC   NO-UNDO.
DEF VAR LC_Collector    AS CHAR  NO-UNDO.
DEF VAR LL_TaxExempt    AS LOG   NO-UNDO.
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
DEF VAR LC_Fiscal       AS CHAR  NO-UNDO.
DEF VAR LC_LocalNat     AS CHAR  NO-UNDO.
DEF VAR LC_CYList       AS CHAR  NO-UNDO.
DEF VAR LC_CYShort      AS CHAR  NO-UNDO.
DEF VAR LL_CreateOnly   AS LOG   NO-UNDO.
DEF VAR LI_EOMStNo      AS INT   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LI_CCDec        AS INT   NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR iRound          AS INT   NO-UNDO.
DEF VAR LC_CCCur        AS CHAR  NO-UNDO.
DEF VAR dComBasisAmt    AS DEC   NO-UNDO.
DEF VAR dComBasisAmtLC  AS DEC   NO-UNDO.


DEF NEW SHARED TEMP-TABLE T-TOTALS NO-UNDO
    FIELD T-AccDest AS CHAR FORMAT "XX"
    FIELD T-Product AS CHAR FORMAT "XXX"
    FIELD T-Type    AS CHAR FORMAT "X"
    FIELD Nbr       AS INT  FORMAT ">>>,>>9"
    FIELD Net       AS DEC  EXTENT 2 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Charges   AS DEC  EXTENT 2 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Cost      AS DEC  EXTENT 2 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Fixed     AS DEC  EXTENT 2 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Stamps    AS DEC  EXTENT 2 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Tax       AS DEC  EXTENT 2 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Total     AS DEC  EXTENT 2 FORMAT "->>>,>>>,>>>,>>9.99<"
    INDEX T-TOTALS  IS PRIMARY UNIQUE T-AccDest T-Product T-Type.

/*  Extent   Description
       1     Current Month
       2     Same Mont PrevYear
       3     Current  YTD
       4     PrevYear YTD */
DEF NEW SHARED TEMP-TABLE T-SUM NO-UNDO
    FIELD Product    AS CHAR FORMAT "XXX"
    FIELD Br_Code    AS CHAR FORMAT "X"
    FIELD Unit_ID    AS CHAR FORMAT "XX"
    FIELD Acc_Dest   AS CHAR FORMAT "XX"
    FIELD Src_of_Bus AS CHAR FORMAT "X"
    FIELD MainKey    AS CHAR FORMAT "XXX"
    FIELD Net        AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Charges    AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Cost       AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Fixed      AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Stamps     AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Tax        AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD Total      AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD CededPrm   AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD PaidClaims AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD OSClaims   AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD OSPrem     AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    FIELD PaidCom    AS DEC  EXTENT 4 FORMAT "->>>,>>>,>>>,>>9.99<"
    INDEX T-SUM      IS PRIMARY Product Br_Code Src_of_Bus.

DEF VAR LD_TNet     AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TChg     AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TCost    AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TChges   AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TFxd     AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TStp     AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TTax     AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TTaxes   AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TTot     AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TCPrm    AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TPClm    AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TOClm    AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TOPrm    AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_TPCom    AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.

DEF VAR LD_PrdNet   AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdChg   AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdCost  AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdChges AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdFxd   AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdStp   AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdTax   AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdTaxes AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdTot   AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdCPrm  AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdPClm  AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdOClm  AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdOPrm  AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LD_PrdPCom  AS DEC   EXTENT 4   FORMAT "->>>,>>>,>>>,>>9.99<" NO-UNDO.


DEF VAR LI_Lines    AS    INT   NO-UNDO.
DEF VAR LC_Currency AS    CHAR  NO-UNDO.
DEF VAR LC_Source   AS    CHAR  NO-UNDO.
DEF VAR LI_Src      AS    INT   NO-UNDO.
DEF VAR LC_Src      AS    CHAR  NO-UNDO.

DEF VAR LC_File     AS    CHAR  NO-UNDO.
DEF VAR LI_Page     AS    INT   NO-UNDO.
DEF VAR LL_NewPage  AS    LOG   NO-UNDO.
DEF VAR LC_Branch   AS    CHAR  NO-UNDO.
DEF VAR j           AS    INT   NO-UNDO.
DEF VAR k           AS    INT   NO-UNDO.
DEF VAR y           AS    INT   NO-UNDO.
DEF VAR LC_ByHdr    AS    CHAR  NO-UNDO.
DEF VAR LL_PrvYear  AS LOG   NO-UNDO.
DEF VAR LC_PrvYear  AS CHAR  NO-UNDO.
DEF VAR LC_RepHdr   AS CHAR  NO-UNDO.
DEF VAR LC_MainKey  AS CHAR  NO-UNDO.
DEF VAR LC_KeyName  AS CHAR  NO-UNDO.
DEF VAR LR_HdrRecID AS RECID NO-UNDO.
DEF VAR LC_PremIncAcc  AS CHAR  NO-UNDO.
DEF VAR LD_RegAccBal   AS DEC   NO-UNDO.
DEF VAR LL_CanClose    AS LOG   NO-UNDO.

{incl\RollBack.i}

DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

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
&Scoped-define INTERNAL-TABLES T-GLDOCHDR T-GLDOCDET CHART T-TECHSUM ~
T-TOTALS

/* Definitions for BROWSE DOC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-DOC-BRW T-GLDOCHDR.Doc_No ~
T-GLDOCHDR.Balanced T-GLDOCDET.Doc_Seq T-GLDOCDET.GL_No CHART.GL_Desc ~
T-GLDOCDET.LC_Amount T-GLDOCDET.CC_Amount T-GLDOCDET.Doc_Libelle ~
CHART.GL_Detail 
&Scoped-define ENABLED-FIELDS-IN-QUERY-DOC-BRW 
&Scoped-define QUERY-STRING-DOC-BRW FOR EACH T-GLDOCHDR NO-LOCK, ~
      EACH T-GLDOCDET OF T-GLDOCHDR NO-LOCK, ~
      EACH CHART OF T-GLDOCDET NO-LOCK
&Scoped-define OPEN-QUERY-DOC-BRW OPEN QUERY DOC-BRW FOR EACH T-GLDOCHDR NO-LOCK, ~
      EACH T-GLDOCDET OF T-GLDOCHDR NO-LOCK, ~
      EACH CHART OF T-GLDOCDET NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DOC-BRW T-GLDOCHDR T-GLDOCDET CHART
&Scoped-define FIRST-TABLE-IN-QUERY-DOC-BRW T-GLDOCHDR
&Scoped-define SECOND-TABLE-IN-QUERY-DOC-BRW T-GLDOCDET
&Scoped-define THIRD-TABLE-IN-QUERY-DOC-BRW CHART


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
IF (T-TECHSUM.Src_of_Bus >  "1" ) THEN (" ") ELSE ("") + T-TECHSUM.Product ~
(Entry(Integer(T-TECHSUM.Src_of_Bus),"Direct,Accepted, - ALL")) ~
T-TECHSUM.NetIssued[LI_Cur] T-TECHSUM.Charges[LI_Cur] ~
T-TECHSUM.PolicyCost[LI_Cur] ~
T-TECHSUM.Stamps[LI_Cur] + T-TECHSUM.FixedStps[LI_Cur] ~
T-TECHSUM.Tax[LI_Cur] T-TECHSUM.TotalPrem[LI_Cur] ~
T-TECHSUM.ComPayable[LI_Cur] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-TECHSUM ~
      WHERE T-TECHSUM.Fiscal_Year = LC_Fiscal ~
 AND T-TECHSUM.Sub_Month = LI_Month NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-TECHSUM ~
      WHERE T-TECHSUM.Fiscal_Year = LC_Fiscal ~
 AND T-TECHSUM.Sub_Month = LI_Month NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-TECHSUM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-TECHSUM


/* Definitions for BROWSE TOT-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-TOT-BRW (IF T-Type = "4" THEN "" ELSE T-AccDest) (IF T-Type = "4" THEN "" ELSE T-Product) ENTRY(INTEGER(T-Type),",-Acc/Local,-Acc/Int'l, ALL") T-TOTALS.Net[LI_Cur] T-TOTALS.Charges[LI_Cur] T-TOTALS.Cost[LI_Cur] T-TOTALS.Fixed[LI_Cur] T-TOTALS.Stamps[LI_Cur] T-TOTALS.Tax[LI_Cur] T-TOTALS.Total[LI_Cur]   
&Scoped-define ENABLED-FIELDS-IN-QUERY-TOT-BRW   
&Scoped-define SELF-NAME TOT-BRW
&Scoped-define QUERY-STRING-TOT-BRW FOR EACH T-TOTALS NO-LOCK
&Scoped-define OPEN-QUERY-TOT-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-TOTALS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-TOT-BRW T-TOTALS
&Scoped-define FIRST-TABLE-IN-QUERY-TOT-BRW T-TOTALS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Cancel Bn_Close CB_Months LI_Year ~
LC_ProcessStatus LI_Cur MAIN-BRW TOT-BRW 
&Scoped-Define DISPLAYED-OBJECTS CB_Months LI_Year LD_FromDate LD_ToDate ~
LC_ProcessStatus LC_SrcOfBus LC_Summary LI_Cur LC_PayCom 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 CB_Months LI_Year LD_FromDate 
&Scoped-define List-6 LC_ProdName REP-MSG1 REP-MSG2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AgtProd 
     LABEL "Production/Agent":L 
     SIZE 22.6 BY 1.14 TOOLTIP "Print Production by Agent"
     FONT 4.

DEFINE BUTTON Bn_Close 
     LABEL "&Create Monthly Production":L 
     SIZE 39.6 BY 1.14 TOOLTIP "Create Monthly Production"
     FONT 23.

DEFINE BUTTON Bn_ExportSummary 
     LABEL "Send to Excel":L 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Generate 
     LABEL "Generate Accounting":L 
     SIZE 35.2 BY 1.14 TOOLTIP "Generate Accounting Transactions"
     FONT 23.

DEFINE BUTTON Bn_PayableCom 
     LABEL "Payable Commissions":L 
     SIZE 22.6 BY 1.14 TOOLTIP "by Product"
     FONT 4.

DEFINE BUTTON Bn_Print 
     LABEL "Print Summary":L 
     SIZE 22.6 BY 1.14 TOOLTIP "Print Production Summary"
     FONT 4.

DEFINE BUTTON Bn_PrintJournals 
     LABEL "Subscription Journals":L 
     SIZE 35.2 BY 1.14 TOOLTIP "Print Subscription Journals"
     FONT 23.

DEFINE BUTTON Bn_ViewAcDoc 
     LABEL "View Generated Transactions" 
     SIZE 45.2 BY 2.14
     FONT 23.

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
     SIZE 23.8 BY 1 TOOLTIP "Select Production Month"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ProdName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 50 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Month Starting Date"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Month Ending Date"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05 TOOLTIP "Production Year"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 50 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 50 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PayCom AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Product", "1",
"Agent", "2"
     SIZE 22 BY 1.05 TOOLTIP "Payable Commissions Option"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProcessStatus AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Not Yet Created", " ",
"Created", "0",
"Accounting Done", "1"
     SIZE 27.2 BY 3.48 TOOLTIP "Process Status"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_SrcOfBus AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "ALL (Direct+Accepted)", "1",
"Direct Business", "2",
"Accepted Business", "3"
     SIZE 26 BY 2.29 TOOLTIP "Summary Report Option"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Summary AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "A/c Dest", "0",
"Product", "1",
"Branch", "2",
"Issuing Unit", "3"
     SIZE 15.4 BY 3.57 TOOLTIP "Summary Report Option"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Cur AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Local C/Y", 1,
"Control C/Y", 2
     SIZE 32.8 BY 2.71 TOOLTIP "Select Currency"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 143 BY 1.57
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 143 BY 7.95.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY DOC-BRW FOR 
      T-GLDOCHDR, 
      T-GLDOCDET, 
      CHART SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      T-TECHSUM SCROLLING.

DEFINE QUERY TOT-BRW FOR 
      T-TOTALS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DOC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DOC-BRW MAIN-FRAME _STRUCTURED
  QUERY DOC-BRW NO-LOCK DISPLAY
      T-GLDOCHDR.Doc_No COLUMN-LABEL "Folio No" FORMAT ">>>>>>9":U
      T-GLDOCHDR.Balanced COLUMN-LABEL "Bal" FORMAT "yes/no":U
      T-GLDOCDET.Doc_Seq COLUMN-LABEL "Seq" FORMAT ">>9":U
      T-GLDOCDET.GL_No COLUMN-LABEL "G/Ledger No" FORMAT "99-999-99.9":U
      CHART.GL_Desc FORMAT "X(60)":U
      T-GLDOCDET.LC_Amount FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-GLDOCDET.CC_Amount FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-GLDOCDET.Doc_Libelle FORMAT "X(50)":U
      CHART.GL_Detail COLUMN-LABEL "Det" FORMAT "yes/no":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142 BY 9
         BGCOLOR 8 FGCOLOR 1 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      IF (T-TECHSUM.Src_of_Bus >  "1" ) THEN (" ") ELSE ("") + T-TECHSUM.Product COLUMN-LABEL "Product" FORMAT "X(3)":U
            COLUMN-FGCOLOR 4
      (Entry(Integer(T-TECHSUM.Src_of_Bus),"Direct,Accepted, - ALL")) COLUMN-LABEL "Source" FORMAT "X(9)":U
            COLUMN-FONT 4
      T-TECHSUM.NetIssued[LI_Cur] COLUMN-LABEL "Issued Net" FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-TECHSUM.Charges[LI_Cur] COLUMN-LABEL "Charges" FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-TECHSUM.PolicyCost[LI_Cur] COLUMN-LABEL "Policy Cost" FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-TECHSUM.Stamps[LI_Cur] + T-TECHSUM.FixedStps[LI_Cur] COLUMN-LABEL "Stamps" FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-TECHSUM.Tax[LI_Cur] COLUMN-LABEL "Tax" FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-TECHSUM.TotalPrem[LI_Cur] COLUMN-LABEL "Total Issued" FORMAT "->>>,>>>,>>>,>>9.99<":U
      T-TECHSUM.ComPayable[LI_Cur] COLUMN-LABEL "Payable Commis." FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142 BY 9
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "Premium Receipts by Product".

DEFINE BROWSE TOT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TOT-BRW MAIN-FRAME _FREEFORM
  QUERY TOT-BRW DISPLAY
      (IF T-Type = "4" THEN "" ELSE T-AccDest)
                      LABEL "AD"          FORMAT "XX"
    (IF T-Type = "4" THEN "" ELSE T-Product)
                      LABEL "Product"     FORMAT "X(7)"
    ENTRY(INTEGER(T-Type),",-Acc/Local,-Acc/Int'l,    ALL")
                    LABEL "Source"      FORMAT "X(10)"
    T-TOTALS.Net[LI_Cur]     LABEL "Net"         FORMAT "->>>,>>>,>>>,>>9.99<"
    T-TOTALS.Charges[LI_Cur] LABEL "Charges"     FORMAT "->>>,>>>,>>>,>>9.99<"
    T-TOTALS.Cost[LI_Cur]    LABEL "Cost"        FORMAT "->>>,>>>,>>>,>>9.99<"
    T-TOTALS.Fixed[LI_Cur]   LABEL "Fixed"       FORMAT "->>>,>>>,>>>,>>9.99<"
    T-TOTALS.Stamps[LI_Cur]  LABEL "Stamps"      FORMAT "->>>,>>>,>>>,>>9.99<"
    T-TOTALS.Tax[LI_Cur]     LABEL "Tax"         FORMAT "->>>,>>>,>>>,>>9.99<"
    T-TOTALS.Total[LI_Cur]   LABEL "Total"       FORMAT "->>>,>>>,>>>,>>9.99<"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 141.8 BY 7.38
         FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Cancel AT ROW 1.29 COL 138.2
     Bn_Close AT ROW 1.33 COL 98.2 HELP
          "Start Extraction"
     CB_Months AT ROW 1.38 COL 10.8 COLON-ALIGNED
     LI_Year AT ROW 1.38 COL 42.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_FromDate AT ROW 1.38 COL 57.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 1.38 COL 76.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_ProdName AT ROW 2.81 COL 15.2 COLON-ALIGNED
     Bn_Print AT ROW 2.81 COL 98.2 HELP
          "Start Extraction"
     Bn_ExportSummary AT ROW 2.81 COL 121.2 HELP
          "Send Summary to Excel"
     LC_ProcessStatus AT ROW 2.86 COL 67.8 NO-LABEL
     Bn_ViewAcDoc AT ROW 3.91 COL 17.2
     REP-MSG1 AT ROW 3.91 COL 15.2 COLON-ALIGNED
     LC_SrcOfBus AT ROW 4.05 COL 98.4 NO-LABEL
     LC_Summary AT ROW 4.05 COL 128.2 NO-LABEL
     REP-MSG2 AT ROW 5 COL 15.2 COLON-ALIGNED
     LI_Cur AT ROW 6.14 COL 2.6 NO-LABEL
     Bn_PrintJournals AT ROW 6.48 COL 62 HELP
          "Start Extraction"
     Bn_AgtProd AT ROW 6.48 COL 98.2 HELP
          "Start Extraction"
     Bn_Generate AT ROW 7.76 COL 62 HELP
          "Start Extraction"
     Bn_PayableCom AT ROW 7.76 COL 98.2 HELP
          "Start Extraction"
     LC_PayCom AT ROW 7.81 COL 121.2 NO-LABEL
     DOC-BRW AT ROW 9.29 COL 1.8
     MAIN-BRW AT ROW 9.29 COL 1.8
     TOT-BRW AT ROW 18.43 COL 1.8
     RECT-2 AT ROW 1.14 COL 1.6
     RECT-1 AT ROW 1.14 COL 1.6
     SPACE(0.59) SKIP(23.19)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Insurance Monthly Premium Receipts":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: T-GLDOCDET T "?" NO-UNDO ims GLDOCDET
      TABLE: T-GLDOCHDR T "?" NO-UNDO ims GLDOCHDR
      TABLE: T-TECHSUM T "?" NO-UNDO ims TECHSUM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB DOC-BRW LC_PayCom MAIN-FRAME */
/* BROWSE-TAB MAIN-BRW DOC-BRW MAIN-FRAME */
/* BROWSE-TAB TOT-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_AgtProd IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_ExportSummary IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Generate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PayableCom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrintJournals IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_ViewAcDoc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_ViewAcDoc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_Months IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE DOC-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       DOC-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
       DOC-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 4.

/* SETTINGS FOR RADIO-SET LC_PayCom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProdName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_ProdName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LC_SrcOfBus IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_Summary IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Year IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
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
     _TblList          = "Temp-Tables.T-GLDOCHDR,Temp-Tables.T-GLDOCDET OF Temp-Tables.T-GLDOCHDR,ims.CHART OF Temp-Tables.T-GLDOCDET"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-GLDOCHDR.Doc_No
"T-GLDOCHDR.Doc_No" "Folio No" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-GLDOCHDR.Balanced
"T-GLDOCHDR.Balanced" "Bal" ? "logical" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-GLDOCDET.Doc_Seq
"T-GLDOCDET.Doc_Seq" "Seq" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-GLDOCDET.GL_No
"T-GLDOCDET.GL_No" "G/Ledger No" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   = ims.CHART.GL_Desc
     _FldNameList[6]   = Temp-Tables.T-GLDOCDET.LC_Amount
     _FldNameList[7]   = Temp-Tables.T-GLDOCDET.CC_Amount
     _FldNameList[8]   = Temp-Tables.T-GLDOCDET.Doc_Libelle
     _FldNameList[9]   > ims.CHART.GL_Detail
"CHART.GL_Detail" "Det" ? "logical" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE DOC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-TECHSUM"
     _Options          = "NO-LOCK"
     _Where[1]         = "Temp-Tables.T-TECHSUM.Fiscal_Year = LC_Fiscal
 AND Temp-Tables.T-TECHSUM.Sub_Month = LI_Month"
     _FldNameList[1]   > "_<CALC>"
"IF (T-TECHSUM.Src_of_Bus >  ""1"" ) THEN ("" "") ELSE ("""") + T-TECHSUM.Product" "Product" "X(3)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(Entry(Integer(T-TECHSUM.Src_of_Bus),""Direct,Accepted, - ALL""))" "Source" "X(9)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"T-TECHSUM.NetIssued[LI_Cur]" "Issued Net" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"T-TECHSUM.Charges[LI_Cur]" "Charges" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"T-TECHSUM.PolicyCost[LI_Cur]" "Policy Cost" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"T-TECHSUM.Stamps[LI_Cur] + T-TECHSUM.FixedStps[LI_Cur]" "Stamps" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"T-TECHSUM.Tax[LI_Cur]" "Tax" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"T-TECHSUM.TotalPrem[LI_Cur]" "Total Issued" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"T-TECHSUM.ComPayable[LI_Cur]" "Payable Commis." "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
OPEN QUERY {&SELF-NAME} FOR EACH T-TOTALS NO-LOCK.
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


&Scoped-define SELF-NAME Bn_AgtProd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AgtProd MAIN-FRAME
ON CHOOSE OF Bn_AgtProd IN FRAME MAIN-FRAME /* Production/Agent */
DO:
   RUN AgentProduction.
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Close MAIN-FRAME
ON CHOOSE OF Bn_Close IN FRAME MAIN-FRAME /* Create Monthly Production */
DO:
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   IF RETURN-VALUE = "" THEN DO:
      DISABLE {&LIST-2} Bn_Close
         WITH FRAME MAIN-FRAME.
      RUN CreateSummary.
      IF RETURN-VALUE <> "" THEN DO:
         LC_Work = RETURN-VALUE.
         RUN UpdateSemaphore ("", "UNLOCK").
         MESSAGE "The Error [" LC_Work "] Occured During Month Closing!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   RUN OpenQuery.
   ASSIGN Bn_ExportSummary:SENSITIVE = LL_PrintSummary
          Bn_Print:SENSITIVE = LL_SendToExcel
          LC_Summary:SENSITIVE   = yes
          LC_SrcOfBus:SENSITIVE  = yes
          LC_PayCom:SENSITIVE    = yes
          Bn_PayableCom:SENSITIVE  = yes
          Bn_AgtProd:SENSITIVE = yes
          Bn_PrintJournals:SENSITIVE = yes /* (LC_ProcessStatus > "") */
          Bn_Generate:SENSITIVE = (LD_FromDate = LD_CurrentMonth) OR LL_CreateOnly
          CB_Months:SENSITIVE   = yes
          LI_Year:SENSITIVE     = yes.

   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
   GET FIRST MAIN-BRW.
   IF AVAILABLE T-TECHSUM THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(T-TECHSUM) NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ExportSummary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ExportSummary MAIN-FRAME
ON CHOOSE OF Bn_ExportSummary IN FRAME MAIN-FRAME /* Send to Excel */
DO:
   RUN ExportSummary.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Generate MAIN-FRAME
ON CHOOSE OF Bn_Generate IN FRAME MAIN-FRAME /* Generate Accounting */
DO:
   IF NOT LL_CanClose THEN DO:
      MESSAGE "Sorry, but you're not Authorized to run this Process."
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   IF LL_CreateOnly THEN DO:
      RUN UpdateTECHSUM.
      ENABLE CB_Months LI_Year WITH FRAME MAIN-FRAME.
      DISABLE Bn_Generate WITH FRAME MAIN-FRAME.
      RETURN "".
   END.
   ASSIGN LL_Work = no.
   MESSAGE "This will Generate End of Month Accounting Transactions" SKIP
           "  which will Close the Regularization A/c for Production," SKIP
           "  Resulting in a Zero Balance in Local C/Y for this A/c."  SKIP(1)
           "              Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.

   RUN PrematureRun.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   RUN CheckJournals.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   
   RUN lib\CountUser.p (OUTPUT LI_Work).
   IF LI_Work > 0 THEN DO:
      MESSAGE "You may not Run this Process because," SKIP
              "Currently" LI_Work "User(s) is/are Logged in."   SKIP
              "Please, Ask User(s) to Log-off then Retry."
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN RETURN "ERROR".
   END.
   
   RUN lib\GetParam.p ("_SYSTEM.INI", "_EOM-STATION", OUTPUT LC_Work).
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LI_EOMStNo = INTEGER(LC_Work).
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
   DISABLE Bn_Generate
     WITH FRAME MAIN-FRAME.
   RUN UpdateSemaphore ("1", "LOCK").
   RUN GenerateAcc.
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Error:" RETURN-VALUE "Occured During Accounting Generation!"
         VIEW-AS ALERT-BOX ERROR.
      RUN UpdateSemaphore ("", "UNLOCK").
      RETURN NO-APPLY.
   END.
   ASSIGN LC_ProcessStatus = "1".
   DISPLAY LC_ProcessStatus Bn_ViewAcDoc WITH FRAME MAIN-FRAME.
   ENABLE Bn_ViewAcDoc WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PayableCom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PayableCom MAIN-FRAME
ON CHOOSE OF Bn_PayableCom IN FRAME MAIN-FRAME /* Payable Commissions */
DO:
   IF LC_PayCom = "1" THEN
      RUN PayComAcDest.
   ELSE
      RUN PayComAgent.
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print Summary */
DO:
   DEF VAR LI_Option    AS INT NO-UNDO.
   ASSIGN LI_Work   = INTEGER(LC_SrcOfBus)
          LI_Option = INTEGER(ENTRY(LI_Work, "3,1,2")).
   RUN ProdSummary (LI_Option).
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintJournals
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintJournals MAIN-FRAME
ON CHOOSE OF Bn_PrintJournals IN FRAME MAIN-FRAME /* Subscription Journals */
DO:
   IF NOT LL_CanClose THEN DO:
      MESSAGE "Sorry, but you're not Authorized to run this Process."
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Program = GetProgram("acc\reports\D-SubJrn.w", GL_Develop).
   IF SEARCH(LC_Program) = ? THEN DO:
      MESSAGE "Not Available Yet!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.   
   RUN VALUE(LC_Program) (MONTH(LD_FromDate), YEAR(LD_FromDate)).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ViewAcDoc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ViewAcDoc MAIN-FRAME
ON CHOOSE OF Bn_ViewAcDoc IN FRAME MAIN-FRAME /* View Generated Transactions */
DO:
    LC_Work = GC_Dir + "AcDocD.Prn".
    RUN util\ViewFilD.w (LC_WORK).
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
   APPLY "VALUE-CHANGED" TO LI_Cur.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PayCom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PayCom MAIN-FRAME
ON VALUE-CHANGED OF LC_PayCom IN FRAME MAIN-FRAME
DO:
  ASSIGN LC_PayCom
         Bn_PayableCom:TOOLTIP = "by " + (IF LC_PayCom = "1" THEN "Product" ELSE "Agent").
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


&Scoped-define SELF-NAME LC_SrcOfBus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SrcOfBus MAIN-FRAME
ON VALUE-CHANGED OF LC_SrcOfBus IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_SrcOfBus.
   APPLY "VALUE-CHANGED" TO LC_Summary.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Summary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Summary MAIN-FRAME
ON VALUE-CHANGED OF LC_Summary IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Summary.
   CASE LC_Summary:
        WHEN "0" THEN ASSIGN Bn_Print:TOOLTIP = "by A/c Destination".
        WHEN "1" THEN ASSIGN Bn_Print:TOOLTIP = "by Product".
        WHEN "2" THEN ASSIGN Bn_Print:TOOLTIP = "by Insurance Branch".
        WHEN "3" THEN ASSIGN Bn_Print:TOOLTIP = "by Issuing Unit".
   END CASE.
   ASSIGN LC_ByHdr = CAPS(Bn_Print:TOOLTIP)
          LI_Work  = INTEGER(LC_SrcOfBus)
          Bn_Print:TOOLTIP = ENTRY(LI_Work,"All,Direct,Accepted") + " Bus/" +
                             ENTRY(LI_Cur, LC_CYShort) + " " + Bn_Print:TOOLTIP.
          
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate MAIN-FRAME
ON LEAVE OF LD_FromDate IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN LD_FromDate:SCREEN-VALUE = STRING(LD_FromDate,"99/99/9999").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Cur MAIN-FRAME
ON VALUE-CHANGED OF LI_Cur IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Cur
          LC_Work = ENTRY(LI_Cur,LC_CYShort)
          MAIN-BRW:TOOLTIP = CB_Months:SCREEN-VALUE + " " + LI_Year:SCREEN-VALUE +
                             " Summary /Product in " + LC_Work.
   IF TOT-BRW:VISIBLE THEN
      ASSIGN TOT-BRW:TOOLTIP  = CB_Months:SCREEN-VALUE + " " + LI_Year:SCREEN-VALUE +
                             " Production /Product in " + LC_Work.
   IF LC_Summary:SENSITIVE THEN
      APPLY "VALUE-CHANGED" TO LC_Summary.
   RUN OpenQuery.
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
   APPLY "VALUE-CHANGED" TO LI_Cur.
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
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN lib\CanDoIt.p  ("EOMSUBAC", "CLOSE-MONTH", OUTPUT LL_CanClose).
   /* IF NOT LL_Work THEN DO:
      MESSAGE "Sorry, but you're not Authorized to run this Process."
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END. */
   RUN lib\CanDoIt.p  ("EOMSUBAC", "PrintSummary", OUTPUT LL_PrintSummary).
   RUN lib\CanDoIt.p  ("EOMSUBAC", "SenToExcel",   OUTPUT LL_SendToExcel).
   FIND FIRST SYSENV NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
   ASSIGN LC_FilesLoc = LC_FilesLoc + "\acc\eom\".
   FIND PERSONS WHERE PERSONS.PIN = SYSENV.Co_PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   ASSIGN LC_LocalNat = PERSONS.Nationality.

   FIND CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                AND CODES.Code     = "EOMSUBAC" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Missing Semaphore Record"
         VIEW-AS ALERT-BOX ERROR.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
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
          LD_CurrentMonth = DATE(LI_Month,01,LI_Year).
   /* MESSAGE CODES.Eng_Full SKIP
           STRING(LD_CurrentMonth,"99/99/9999"). */
   RUN lib\GetCYDes.p("01", no, OUTPUT LC_Work).
   ASSIGN LC_CYShort = ENTRY(2,LC_Work)
          LI_LCDec   = INTEGER(ENTRY(3,LC_Work))
          LC_Work    = ENTRY(1,LC_Work)
          LC_CYList  = LC_Work.
   LI_Cur:REPLACE(LC_Work, "", "Local C/Y").
   RUN lib\GetCYDes.p(SYSENV.Budget_Cur, no, OUTPUT LC_Work).
   ASSIGN LC_CYShort = LC_CYShort + "," + ENTRY(2,LC_Work)
          LC_CCCur   = SYSENV.Budget_Cur
          LI_CCDec   = INTEGER(ENTRY(3,LC_Work))
          LC_Work    = ENTRY(1,LC_Work)
          LC_CYList  = LC_CYList + "," + LC_Work.
   LI_Cur:REPLACE(LC_Work, "", "Control C/Y").
   
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO LI_Cur.
   APPLY "VALUE-CHANGED" TO CB_Months.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddCurrentTechSUm MAIN-FRAME 
PROCEDURE AddCurrentTechSUm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
      FOR EACH T-TECHSUM WHERE T-TECHSUM.Fiscal_Year  = LC_Work
                           AND T-TECHSUM.Sub_Month   <= LI_Month 
                           AND T-TECHSUM.Sub_Type     = "1" NO-LOCK,
          EACH PRODUCT OF T-TECHSUM NO-LOCK,
          EACH T-SUM WHERE T-SUM.Product = T-TECHSUM.Product
                       AND T-SUM.Br_Code = PRODUCT.Br_Code
                       AND T-SUM.Src_of_Bus = T-TECHSUM.Src_of_Bus:
          IF T-TECHSUM.Sub_Month = LI_Month THEN     /* Month Subscript 1 2 */
             ASSIGN T-SUM.Net    [i + j] = T-SUM.Net    [i + j] + T-TECHSUM.NetIssued [LI_Cur]
                    T-SUM.Charges[i + j] = T-SUM.Charges[i + j] + T-TECHSUM.Charges   [LI_Cur]
                    T-SUM.Cost   [i + j] = T-SUM.Cost   [i + j] + T-TECHSUM.PolicyCost[LI_Cur]
                    T-SUM.Fixed  [i + j] = T-SUM.Fixed  [i + j] + T-TECHSUM.FixedStps [LI_Cur]
                    T-SUM.Stamps [i + j] = T-SUM.Stamps [i + j] + T-TECHSUM.Stamps    [LI_Cur]
                    T-SUM.Tax    [i + j] = T-SUM.Tax    [i + j] + T-TECHSUM.Tax       [LI_Cur]
                    T-SUM.Total  [i + j] = T-SUM.Total  [i + j] + T-TECHSUM.TotalPrem [LI_Cur].
          ASSIGN k = i + 2      /* YTD subscript 3 4 */
                 T-SUM.Net    [k] = T-SUM.Net    [k] + T-TECHSUM.NetIssued [LI_Cur]
                 T-SUM.Charges[k] = T-SUM.Charges[k] + T-TECHSUM.Charges   [LI_Cur]
                 T-SUM.Cost   [k] = T-SUM.Cost   [k] + T-TECHSUM.PolicyCost[LI_Cur]
                 T-SUM.Fixed  [k] = T-SUM.Fixed  [k] + T-TECHSUM.FixedStps [LI_Cur]
                 T-SUM.Stamps [k] = T-SUM.Stamps [k] + T-TECHSUM.Stamps    [LI_Cur]
                 T-SUM.Tax    [k] = T-SUM.Tax    [k] + T-TECHSUM.Tax       [LI_Cur]
                 T-SUM.Total  [k] = T-SUM.Total  [k] + T-TECHSUM.TotalPrem [LI_Cur].
      END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AgentProduction MAIN-FRAME 
PROCEDURE AgentProduction :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_TotComFC AS    DEC   NO-UNDO.
DEF VAR LD_TotComLC AS    DEC   NO-UNDO.
DEF VAR LD_DueComFC AS    DEC   NO-UNDO.
DEF VAR LD_DueComLC AS    DEC   NO-UNDO.
DEF VAR LD_TotalFC  AS    DEC   NO-UNDO.
DEF VAR LD_TotalLC  AS    DEC   NO-UNDO.
DEF VAR LD_NetFC    AS    DEC   NO-UNDO.
DEF VAR LD_NetLC    AS    DEC   NO-UNDO.
DEF VAR LD_GTotalFC AS    DEC   NO-UNDO.
DEF VAR LD_GTotalLC AS    DEC   NO-UNDO.
DEF VAR LD_GNetFC   AS    DEC   NO-UNDO.
DEF VAR LD_GNetLC   AS    DEC   NO-UNDO.
DEF VAR LD_GTotComFC AS    DEC   NO-UNDO.
DEF VAR LD_GTotComLC AS    DEC   NO-UNDO.
DEF VAR LI_Work     AS    INT   NO-UNDO.
DEF VAR LC_File     AS    CHAR  NO-UNDO.
DEF VAR LI_Page     AS    INT   NO-UNDO.
DEF VAR LC_Agent    AS    CHAR  NO-UNDO.
DEF VAR LC_Aname    AS    CHAR  NO-UNDO.
DEF VAR LC_Name     AS    CHAR  NO-UNDO.

ASSIGN LC_File = LC_FilesLoc + "AgtProd.Prn"
       LI_Page = 1
       LD_GTotComFC = 0
       LD_GTotComLC = 0
       LD_GTotalFC = 0
       LD_GTotalLC = 0
       LD_GNetFC   = 0
       LD_GNetLC   = 0       
       REP-MSG1   = "Production by Agent, Please wait...".
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM TO VALUE(LC_File) PAGED PAGE-SIZE 80.
FORM HEADER
     CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
       "Date:"                      TO 155
       TODAY                        FORMAT "99/99/9999"     SKIP(1)
     "MONTHLY PRODUCTION BY AGENT/BROKER FOR:" AT 53
       SUBSTR(STRING(LD_FromDate,"99/99/9999"),4) FORMAT "X(8)"
       "Page:"                      TO 155
       STRING(LI_Page,">>,>>9")              FORMAT "X(6)" SKIP(1)
       "Agent:" AT 59 
         LC_Agent FORMAT "X(5)" 
         "-" LC_AName FORMAT "X(45)" SKIP(1)
WITH FRAME REP-PCHeader PAGE-TOP COLUMN 1 WIDTH 340
           NO-LABELS NO-BOX USE-TEXT STREAM-IO.

FIND CYRATES WHERE CYRATES.Fiscal_Year = LC_Fiscal
               AND CYRATES.Cur_Month   = LI_Month
               AND CYRATES.Cur_Code    = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CYRATES THEN RETURN "CTRL-CY-RATES".
VIEW STREAM R-STREAM FRAME REP-PCHeader.

FOR EACH JOURNAL NO-LOCK,
    EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.Sub_Journal
                  AND SUBFYL.Issued >= LD_FromDate
                  AND SUBFYL.Issued <= LD_ToDate NO-LOCK,
    EACH POLCOM WHERE POLCOM.POL_SERNO = SUBFYL.POL_SERNO NO-LOCK, 
    EACH PERSONS OF SUBFYL NO-LOCK,
    EACH CURRENCY OF SUBFYL NO-LOCK
    BREAK BY SUBFYL.Agt_Code
          BY SUBFYL.Product
          BY SUBFYL.Policy_No:
    IF FIRST-OF(SUBFYL.Agt_Code) THEN DO:
       RUN lib\GetAName.p (SUBFYL.Agt_Code, no, OUTPUT LC_AName).
       ASSIGN LC_Agent    = SUBFYL.Agt_Code
              LD_TotalFC  = 0
              LD_TotalLC  = 0
              LD_NetFC    = 0
              LD_NetLC    = 0
              LD_TotComFC = 0
              LD_TotComLC = 0
              LI_Page     = 1.
       PAGE STREAM R-STREAM.
    END.
    run lib\GetComBasic.p (buffer polcom, buffer subfyl, "",output dComBasisAmt, output dComBasisAmtLC).
    ASSIGN LD_DueComLC = ROUND(dComBasisAmtLC * SUBFYL.Com_Rate / 100, LI_LCDec)
           LD_NetLC    = LD_NetLC    + SUBFYL.LC_Net
           LD_TotalLC  = LD_TotalLC  + SUBFYL.LC_Total
           LC_Name = {incl\FullName.i}.

    IF SUBFYL.Cur_Code <> LC_CCCur THEN DO:
       ASSIGN LI_Work = DAY(SUBFYL.Issued)
              LD_NetFC    = LD_NetFC   + ROUND(SUBFYL.LC_Net   / CYRATES.Cur_Rate[LI_Work], LI_CCDec) 
              LD_TotalFC  = LD_TotalFC + ROUND(SUBFYL.LC_Total / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
              LD_DueComFC = ROUND((dComBasisAmtLC * SUBFYL.Com_Rate / 100) / CYRATES.Cur_Rate[LI_Work], LI_CCDec).
    END.
    ELSE DO:
       ASSIGN LD_NetFC    = LD_NetFC   + SUBFYL.FC_Net
              LD_TotalFC  = LD_TotalFC + SUBFYL.FC_Total
              LD_DueComFC = ROUND((dComBasisAmt * SUBFYL.Com_Rate / 100), LI_CCDec).
    END.
    ASSIGN LD_TotComFC = LD_TotComFC + LD_DueComFC
           LD_TotComLC = LD_TotComLC + LD_DueComLC.

    IF LINE-COUNTER(R-STREAM) > (66 - 5) THEN DO:
       ASSIGN LI_Page = LI_Page + 1.
       PAGE STREAM R-STREAM.
    END.
    DISPLAY STREAM R-STREAM
            SUBFYL.Product + "/" + TRIM(String(SUBFYL.Policy_No,">>>>>>>9")) +
               (IF SUBFYL.Endors_No > 0 
                   THEN ("/" + TRIM(String(SUBFYL.Endors_No,">>>>>>>9")))
                   ELSE "")     COLUMN-LABEL "Policy#/Endors#" FORMAT "X(21)"
            SUBFYL.PIN          COLUMN-LABEL "P/Holder" FORMAT ">>>>>>>9"
            LC_Name             COLUMN-LABEL "Policy Holder" FORMAT "X(20)"
            SUBFYL.Com_Rate     COLUMN-LABEL "Com %" FORMAT ">9.99" WHEN SUBFYL.FC_Net <> 0 OR SUBFYL.LC_Net <> 0
            CURRENCY.Cur_Short  COLUMN-LABEL "C/Y" FORMAT "X(4)"
            SUBFYL.FC_Net       COLUMN-LABEL "Net Premium!in C/Y" FORMAT "->>>,>>>,>>9.99<" WHEN SUBFYL.FC_Net <> 0
            SUBFYL.FC_Total     COLUMN-LABEL "Total Premium!in C/Y" FORMAT "->>>,>>>,>>9.99<" WHEN SUBFYL.FC_Total <> 0
            LD_DueComFC         COLUMN-LABEL "Due Commission!in C/Y" FORMAT "->>>,>>>,>>9.99<" WHEN LD_DueComFC <> 0
            SUBFYL.LC_Net       COLUMN-LABEL "Net Premium!in Local C/Y" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN SUBFYL.LC_Net <> 0
            SUBFYL.LC_Total     COLUMN-LABEL "Total Premium!in Local C/Y" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN SUBFYL.LC_Total <> 0
            LD_DueComLC         COLUMN-LABEL "Due Commission! in Local C/Y" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_DueComLC <> 0
       WITH FRAME AGTPROD-Frame DOWN STREAM-IO NO-BOX WIDTH 340.

    IF LAST-OF(SUBFYL.Agt_Code) THEN DO:
       ASSIGN LD_GTotComFC = LD_GTotComFC + LD_TotComFC
              LD_GTotComLC = LD_GTotComLC + LD_TotComLC
              LD_GNetFC   = LD_GNetFC   + LD_NetFC
              LD_GNetLC   = LD_GNetLC   + LD_NetLC
              LD_GTotalFC = LD_GTotalFC + LD_TotalFC
              LD_GTotalLC = LD_GTotalLC + LD_TotalLC.
              
       DISPLAY STREAM R-STREAM
               "" SKIP
               "Totals /" TO 88 
                 ENTRY(1, LC_CYList) TO 110 FORMAT "X(20)"
               LD_NetLC              FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotalLC            FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotComLC           FORMAT "->>>,>>>,>>>,>>9.99<" SKIP
               "C/V /" TO 88 
                 ENTRY(2, LC_CYList) TO 110 FORMAT "X(20)"
               LD_NetFC              FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotalFC            FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotComFC           FORMAT "->>>,>>>,>>>,>>9.99<" SKIP
         WITH FRAME Det-FRAME DOWN STREAM-IO NO-BOX NO-LABELS WIDTH 232.
    END.
END.
ASSIGN LC_Agent = "A L L" 
       LC_AName = "AGENTS / BROKERS"
       LI_Page  = 1.
PAGE STREAM R-STREAM.
DISPLAY STREAM R-STREAM
        "** ALL AGENTS/BROKERS TOTALS /" TO 88 
        ENTRY(1, LC_CYList) NO-LABEL TO 110 FORMAT "X(20)"
        LD_GNetLC    COLUMN-LABEL "Net Premium" FORMAT "->>>,>>>,>>>,>>9.99<"
        LD_GTotalLC  COLUMN-LABEL "Total Premium" FORMAT "->>>,>>>,>>>,>>9.99<"
        LD_GTotComLC COLUMN-LABEL "Due Commission" FORMAT "->>>,>>>,>>>,>>9.99<"
   WITH FRAME GTotLC-FRAME DOWN STREAM-IO NO-BOX WIDTH 170.
DISPLAY STREAM R-STREAM
        "C/V /" TO 88 
        ENTRY(2, LC_CYList) TO 110 FORMAT "X(20)"
        LD_GNetFC              FORMAT "->>>,>>>,>>>,>>9.99<"
        LD_GTotalFC            FORMAT "->>>,>>>,>>>,>>9.99<"
        LD_GTotComFC           FORMAT "->>>,>>>,>>>,>>9.99<" SKIP
   WITH FRAME GTot-FRAME DOWN STREAM-IO NO-BOX NO-LABELS WIDTH 170.

OUTPUT STREAM R-STREAM CLOSE.
RUN util\ViewFilD.w (LC_File).
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\reports\Production.xls", GL_Develop)
          cXLSFile    = GC_Dir + "Production.xls"
          cXLSCaption = "Production Summary as at " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckJournals MAIN-FRAME 
PROCEDURE CheckJournals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_JrnlDate     AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_JrnlDate = STRING( YEAR(LD_FromDate), "9999") + "/" + 
                        STRING(MONTH(LD_FromDate), "99").
   FIND CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" 
                AND CODES.Code     = LC_JrnlDate NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Subscription Journals for:" LC_JrnlDate SKIP(1)
              "Must be Created / Printed First!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF CODES.Eng_Short <> "yes" THEN DO:
      MESSAGE "Subscription Journals for:" LC_JrnlDate SKIP(1)
              "Contain Error(s) - Clear Error(s) and Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ELSE DO:
      IF CODES.Arb_Short <> "yes" THEN DO:
         MESSAGE "Subscription Journals for:" LC_JrnlDate SKIP
                 "Were Created BUT NOT Printed." SKIP(1)
                 "  Print Journals and Retry!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckRegulAcc MAIN-FRAME 
PROCEDURE CheckRegulAcc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN acc\GetGLBeM.p (LC_Fiscal,        /* Fiscal Year */
                       LC_PremIncAcc,    /* Regularisation a/c */
                       "LC",             /* in Local C/Y */
                       MONTH(LD_ToDate), /* Month of Subscription */
                       OUTPUT LD_RegAccBal).
   IF LD_RegAccBal <> 0 THEN RETURN "REG-ACC-NOT-NIL".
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
FOR EACH T-TECHSUM:
    DELETE T-TECHSUM.
END.
FOR EACH T-TOTALS:
    DELETE T-TOTALS.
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
ASSIGN T-GLDOCDET.Fiscal_Year = LC_Fiscal
       T-GLDOCDET.Station_No  = LI_EOMStNo  /* INTEGER(GC_Station) */
       T-GLDOCDET.Doc_No      = PI_DocNo
       T-GLDOCDET.Doc_Seq     = PI_DocSeq
       T-GLDOCDET.Doc_Date    = LD_ToDate   /* TODAY */
       T-GLDOCDET.Third_Party = (PI_PIN > 0)
       T-GLDOCDET.PIN         = PI_PIN
       T-GLDOCDET.PIN_Seq     = PI_PINSeq
       T-GLDOCDET.GL_No       = PC_GLNO
       T-GLDOCDET.Cur_Code    = PC_AccCur
       T-GLDOCDET.Doc_Libelle = PC_Libelle
       T-GLDOCDET.FC_Amount   = (PD_FCAmt * PI_Sign)
       T-GLDOCDET.LC_Amount   = (PD_LCAmt * PI_Sign)
       T-GLDOCDET.CC_Amount   = (PD_CCAmt * PI_Sign)
       T-GLDOCDET.OC_Amount   = ABSOLUTE(PD_OCAmt)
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
ASSIGN T-GLDOCHDR.Fiscal_Year  = LC_Fiscal
       T-GLDOCHDR.Station_No   = LI_EOMStNo     /* INTEGER(GC_Station) */
       T-GLDOCHDR.Doc_No       = PI_DocNo
       T-GLDOCHDR.Doc_Date     = LD_ToDate      /* TODAY */
       T-GLDOCHDR.Doc_Source   = "SM"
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateSummary MAIN-FRAME 
PROCEDURE CreateSummary :
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
FIND CYRATES WHERE CYRATES.Fiscal_Year = LC_Fiscal
               AND CYRATES.Cur_Month   = LI_Month
               AND CYRATES.Cur_Code    = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CYRATES THEN RETURN "CTRL-CY-RATES".

RUN UpdateSemaphore ("0", "LOCK").
DO WITH FRAME MAIN-FRAME:
   FOR EACH JOURNAL NO-LOCK:
       ASSIGN LC_ProdName = JOURNAL.Descr.
       DISPLAY LC_ProdName
          WITH FRAME MAIN-FRAME.
       FOR EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.Sub_Journal
                         AND SUBFYL.Issued >= LD_FromDate
                         AND SUBFYL.Issued <= LD_ToDate NO-LOCK,
           EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK:
           ASSIGN REP-MSG1 = "Day: " + STRING(SUBFYL.Issued,"99/99/9999") +
                             " Policy: " + SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>9")) +
                             "/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9"))
                  REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 40 THEN "" ELSE REP-MSG2) + ">".
           DISPLAY REP-MSG1
                   REP-MSG2
              WITH FRAME MAIN-FRAME.
           RUN UpdateTotals.
           RUN UpdateSummary.
       END.
   END.
END.       
ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " PRODUCTION."
       LC_ProcessStatus = "0".
RUN SysLog IN DQ-LIB1 ("EOMSUBAC - " + LC_Work).
RUN UpdateSemaphore ("", "UNLOCK").
DISPLAY LC_ProcessStatus WITH FRAME MAIN-FRAME.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateSumRec MAIN-FRAME 
PROCEDURE CreateSumRec :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Product AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_Type    AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_Source  AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    CREATE T-TECHSUM.
    ASSIGN T-TECHSUM.Fiscal_Year = LC_Fiscal
           T-TECHSUM.Product     = PC_Product
           T-TECHSUM.Sub_Month   = LI_Month
           T-TECHSUM.Sub_Type    = PC_Type
           T-TECHSUM.Src_of_Bus  = PC_Source.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTotals MAIN-FRAME 
PROCEDURE CreateTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_AccDest AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_Product AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_Type    AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    CREATE T-TOTALS.
    ASSIGN T-TOTALS.T-AccDest   = PC_AccDest
           T-TOTALS.T-Product   = PC_Product
           T-TOTALS.T-Type      = PC_Type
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
  DISPLAY CB_Months LI_Year LD_FromDate LD_ToDate LC_ProcessStatus LC_SrcOfBus 
          LC_Summary LI_Cur LC_PayCom 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Cancel Bn_Close CB_Months LI_Year LC_ProcessStatus LI_Cur MAIN-BRW 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportSummary MAIN-FRAME 
PROCEDURE ExportSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Category    AS CHAR  NO-UNDO.
DEF VAR LD_Taxes       AS DEC   EXTENT 4 NO-UNDO.
DEF VAR cFileName      AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   SESSION:SET-WAIT-STATE("GENERAL").
   ASSIGN LI_Cur
          cFileName = GC_Dir + "Production.Txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   RUN SetProdSummary.

   OUTPUT STREAM R-STREAM TO VALUE(cFileName).
   FOR EACH T-SUM WHERE T-SUM.Src_of_Bus < "3" NO-LOCK,
       EACH PRODUCT OF T-SUM NO-LOCK,
       EACH ACCDEST OF T-SUM NO-LOCK,
       EACH BRANCH  OF T-SUM NO-LOCK,
       EACH JOURNAL OF BRANCH NO-LOCK,
       EACH UNITS   OF T-SUM NO-LOCK:
       DO i = 1 TO 4:
          LD_Taxes[i] = T-SUM.Fixed[i] + T-SUM.Stamps[i] + T-SUM.Tax[i].
       END.
       CASE PRODUCT.Category:
            WHEN "L" THEN LC_Category = "1- Life".
            WHEN "H" THEN LC_Category = "2- Health".
            WHEN "N" THEN LC_Category = "3- Non Life".
            WHEN "M" THEN LC_Category = "4-Marine".
       END CASE.
       EXPORT STREAM R-STREAM DELIMITER ","
           T-SUM.Product  + " - " + PRODUCT.Prod_Desc
           BRANCH.Sub_Journal + " - " + JOURNAL.Descr
           T-SUM.Acc_Dest + " - " + ACCDEST.Dest_Name
           T-SUM.Br_Code  + " - " + BRANCH.Eng_Desc
           T-SUM.Unit_ID  + " - " + UNITS.Unit_Name
           LC_Category
           (IF T-SUM.Src_Of_Bus = "1" THEN "Direct" ELSE "Accepted")
           T-SUM.Net[1] T-SUM.Charges[1] T-SUM.Cost[1] LD_Taxes[1] T-SUM.Total[1]
           T-SUM.Net[3] T-SUM.Charges[3] T-SUM.Cost[3] LD_Taxes[3] T-SUM.Total[3]
           T-SUM.Net[2] T-SUM.Charges[2] T-SUM.Cost[2] LD_Taxes[2] T-SUM.Total[2]
           T-SUM.Net[4] T-SUM.Charges[4] T-SUM.Cost[4] LD_Taxes[4] T-SUM.Total[4]
           .
        iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "ProductionHdr.txt".
   OUTPUT STREAM R-STREAM TO VALUE(cFileName).
   EXPORT STREAM R-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM")
          ""
          ENTRY(LI_Cur,LC_CYList).
   EXPORT STREAM R-STREAM DELIMITER ","
          "PRODUCTION OF " + CB_Months:SCREEN-VALUE + " - " + STRING(LI_Year,"9999")
          CB_Months:SCREEN-VALUE + " " + STRING(LI_Year,"9999")
          STRING(LI_Year,"9999")
          CB_Months:SCREEN-VALUE + " " + STRING(LI_Year - 1,"9999")
          STRING(LI_Year - 1,"9999")
          .
   OUTPUT STREAM R-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "ProductionHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "W,AB" /* Destination Sheet Column */
          cXLSNRec       = "2," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE("").
   IF iXnRec = 0 THEN DO:
      MESSAGE "No Production was Found!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.

   RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateAcc MAIN-FRAME 
PROCEDURE GenerateAcc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  FIXED-STAMPS     "FIXED-STAMPS"
&SCOPED-DEFINE  MUNICIPAL-TAX    "MUNICIPAL-TAX"
&SCOPED-DEFINE  PROP-STAMPS      "PROP-STAMPS"

&SCOPED-DEFINE  GL-PREM-ISSUED   "_GL-PREM-ISSUED"
&SCOPED-DEFINE  CHARGES          "CHARGES"
&SCOPED-DEFINE  POLICY-COST      "POLICY-COST"
&SCOPED-DEFINE  NET-DIR          "NET-DIR"
&SCOPED-DEFINE  NET-ACC-INTL     "NET-ACC-INTL"
&SCOPED-DEFINE  NET-ACC-LOCAL    "NET-ACC-LOCAL"

&SCOPED-DEFINE  TRANSITORY-ACC   "_GL-TRANSITORY"
&SCOPED-DEFINE  PREMIUM-INCOME   "REG-ACC-PROD"

DEF VAR LC_FixedAcc     AS CHAR    NO-UNDO.
DEF VAR LC_StampsAcc    AS CHAR    NO-UNDO.
DEF VAR LC_TaxAcc       AS CHAR    NO-UNDO.
DEF VAR LC_ChargesAcc   AS CHAR    NO-UNDO.
DEF VAR LC_CostAcc      AS CHAR    NO-UNDO.
DEF VAR LC_NetDirAcc    AS CHAR    NO-UNDO.
DEF VAR LC_NetIntlAcc   AS CHAR    NO-UNDO.
DEF VAR LC_NetLocalAcc  AS CHAR    NO-UNDO.

DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR LI_DocSeq     AS INT     NO-UNDO.

DEF VAR LD_TotalCC    AS DEC     NO-UNDO.
DEF VAR LD_TotalLC    AS DEC     NO-UNDO.

FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                     AND GLDOCHDR.Station_No  = LI_EOMStNo  /* INTEGER(GC_Station) */
                      NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR THEN DO:
   LI_DocNo = GLDOCHDR.Doc_No.
   IF GLDOCHDR.Doc_Date > LD_ToDate THEN DO:
      MESSAGE "Cannot Generate from Station:" STRING(LI_EOMStNo,"9999") "since" SKIP(1)
              "its last a/c movement is dated:" STRING(GLDOCHDR.Doc_Date,"99/99/9999") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "WRONG-STATION".
   END.
END.
ELSE DO:
   LI_DocNo = 0.
END.
EOM-ACC:
DO TRANSACTION
   ON ERROR  UNDO EOM-ACC, RETURN "ERROR"
   ON ENDKEY UNDO EOM-ACC, RETURN "ERROR"
   ON STOP   UNDO EOM-ACC, RETURN "ERROR"
   ON QUIT   UNDO EOM-ACC, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   HIDE REP-MSG1 REP-MSG2 IN FRAME MAIN-FRAME.
   FOR EACH ACCDEST NO-LOCK:
       ASSIGN LC_ProdName = ACCDEST.Dest_Name
              LC_ProdName:LABEL = "A/c Dst".
       DISPLAY LC_ProdName
          WITH FRAME MAIN-FRAME.

       FOR EACH T-TOTALS WHERE T-TOTALS.T-AccDest = ACCDEST.Acc_Dest 
                           AND T-TOTALS.T-Type    < "4" NO-LOCK,
           EACH PRODUCT  WHERE PRODUCT.Product    = T-TOTALS.T-Product NO-LOCK,
           EACH BRANCH   WHERE BRANCH.Br_Code     = PRODUCT.Br_Code NO-LOCK:

           RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&FIXED-STAMPS}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_FixedAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&FIXED-STAMPS}.
           RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&MUNICIPAL-TAX}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_TaxAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&MUNICIPAL-TAX}.
           RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&PROP-STAMPS}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_StampsAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&PROP-STAMPS}.
           RUN lib\GetGLAcc.p ({&GL-PREM-ISSUED} , {&CHARGES}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_ChargesAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&CHARGES}.
           RUN lib\GetGLAcc.p ({&GL-PREM-ISSUED} , {&POLICY-COST}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_CostAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&POLICY-COST}.
           RUN lib\GetGLAcc.p ({&GL-PREM-ISSUED} , {&NET-DIR}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_NetDirAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&NET-DIR}.
           RUN lib\GetGLAcc.p ({&GL-PREM-ISSUED} , {&NET-ACC-INTL}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_NetIntlAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&NET-ACC-INTL}.
           RUN lib\GetGLAcc.p ({&GL-PREM-ISSUED} , {&NET-ACC-LOCAL}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_NetLocalAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&NET-ACC-LOCAL}.
           RUN lib\GetGLAcc.p ({&TRANSITORY-ACC} , {&PREMIUM-INCOME}, 
                               (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_PremIncAcc).
            IF RETURN-VALUE = "ERROR" THEN UNDO EOM-ACC, RETURN {&PREMIUM-INCOME}.
       
           ASSIGN LI_DocNo = LI_DocNo + 1
                  LC_Work = ENTRY(INTEGER(T-TOTALS.T-Type),"Direct,Local Acc.,Int'l Acc.")
                  LC_Libelle = SUBSTR(String(LD_FromDate,"99/99/9999"),4) +
                               " " + LC_Work + " (" + PRODUCT.Prod_Desc + ")"
                  LD_TotalLC        = T-TOTALS.Net[1] + T-TOTALS.Charges[1]
                                                      + T-TOTALS.Cost[1]
                                                      + T-TOTALS.Fixed[1]
                                                      + T-TOTALS.Stamps[1]
                                                      + T-TOTALS.Tax[1]
                  LD_TotalCC        = T-TOTALS.Net[2] + T-TOTALS.Charges[2]
                                                      + T-TOTALS.Cost[2]
                                                      + T-TOTALS.Fixed[2]
                                                      + T-TOTALS.Stamps[2]
                                                      + T-TOTALS.Tax[2]
                  LI_DocSeq         = 0.

           RUN CreateDocHdr (LC_Libelle, LI_DocNo).

           IF T-TOTALS.Net[1] <> 0 THEN DO:
              ASSIGN LI_DocSeq = LI_DocSeq + 1
                     LC_Work   = (IF T-TOTALS.T-Type = "1" 
                                     THEN LC_NetDirAcc
                                     ELSE (IF T-TOTALS.T-Type = "2"
                                              THEN LC_NetLocalAcc
                                              ELSE LC_NetIntlAcc)).
              RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", "01",
                                   LC_Work, 1, 
                                   T-TOTALS.Net[1],
                                   T-TOTALS.Net[1],
                                   T-TOTALS.Net[2], 
                                   T-TOTALS.Net[1]).
           END.
           IF T-TOTALS.Charges[1] <> 0 THEN DO:
              ASSIGN LI_DocSeq = LI_DocSeq + 1.
              RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", "01",
                                   LC_ChargesAcc, 1, 
                                   T-TOTALS.Charges[1],
                                   T-TOTALS.Charges[1],
                                   T-TOTALS.Charges[2], 
                                   T-TOTALS.Charges[1]).
           END.
           IF T-TOTALS.Cost[1] <> 0 THEN DO:
              ASSIGN LI_DocSeq = LI_DocSeq + 1.
              RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", "01",
                                   LC_CostAcc, 1, 
                                   T-TOTALS.Cost[1],
                                   T-TOTALS.Cost[1],
                                   T-TOTALS.Cost[2], 
                                   T-TOTALS.Cost[1]).
           END.
           IF T-TOTALS.Fixed[1] <> 0 THEN DO:
              ASSIGN LI_DocSeq = LI_DocSeq + 1.
              RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", "01",
                                   LC_FixedAcc, 1, 
                                   T-TOTALS.Fixed[1],
                                   T-TOTALS.Fixed[1],
                                   T-TOTALS.Fixed[2], 
                                   T-TOTALS.Fixed[1]).
           END.
           IF T-TOTALS.Stamps[1] <> 0 THEN DO:
              ASSIGN LI_DocSeq = LI_DocSeq + 1.
              RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", "01",
                                   LC_StampsAcc, 1, 
                                   T-TOTALS.Stamps[1],
                                   T-TOTALS.Stamps[1],
                                   T-TOTALS.Stamps[2], 
                                   T-TOTALS.Stamps[1]).
           END.
           IF T-TOTALS.Tax[1] <> 0 THEN DO:
              ASSIGN LI_DocSeq = LI_DocSeq + 1.
              RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", "01",
                                   LC_TaxAcc, 1, 
                                   T-TOTALS.Tax[1],
                                   T-TOTALS.Tax[1],
                                   T-TOTALS.Tax[2], 
                                   T-TOTALS.Tax[1]).
           END.
           /* Close Acc. Transaction */
           ASSIGN LI_DocSeq = LI_DocSeq + 1.
           RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", "01",
                                   LC_PremIncAcc, -1, 
                                   LD_TotalLC,
                                   LD_TotalLC,
                                   LD_TotalCC, 
                                   LD_TotalLC).
       END.           
   END.

   RUN UpdateDocHdr.
   IF RETURN-VALUE = "ERROR" THEN DO:
      ASSIGN LC_Work = "*** Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " - ERROR IN A/C GENERATION ***".
      RUN SysLog IN DQ-LIB1 ("EOMSUBAC - " + LC_Work).
      RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-Subscr", 30, "EOMSUBAC - " + LC_Work).
      HIDE {&LIST-6} IN FRAME MAIN-FRAME.
      UNDO EOM-ACC, RETURN "ERROR".      
   END.

   RUN CheckRegulAcc. /* Check Regularization Account */
   IF RETURN-VALUE <> "" THEN DO:
      ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " A/C GENERATED w/ERROR.".
      RUN SysLog IN DQ-LIB1 ("EOMSUBAC - " + LC_Work).
      RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-Subscr", 20, "EOMSUBAC - " + LC_Work).   
      MESSAGE "               A T T E N T I O N!" SKIP(1)
              "Regularization A/c:" STRING(LC_PremIncAcc, "99-999-99.9") "Balance is NOT NIL!" SKIP(1)
              "    Balance:" TRIM(STRING(LD_RegAccBal,">>>,>>>,>>>,>>>,>>9.99< DB")) SKIP(1)
              "Please Check that No G/V has been Entered on this A/c!" SKIP(1)
              "Generation Operation has been Aborted!" SKIP(1)
              "Next you will be Shown the A/c Document that was Generated." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      LC_Work = GC_Dir + "AcDocD.Prn".
      RUN util\ViewFilD.w (LC_WORK).
      HIDE {&LIST-6} IN FRAME MAIN-FRAME.
      UNDO EOM-ACC, RETURN "ERROR".      
   END.

   ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(LD_FromDate,"99/99/9999"),4) + " A/C GENERATED.".
   RUN SysLog IN DQ-LIB1 ("EOMSUBAC - " + LC_Work).
   RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-Subscr", 20, "EOMSUBAC - " + LC_Work).   

   IF LL_RollBack THEN DO:
      ASSIGN LL_WORK = no.
      MESSAGE " ROLL-BACK OPTION" SKIP(1)
              "Commit Transaction?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN DO:
         RUN DBSysLog IN DQ-LIB1 ("ACC", "EOM-Subscr", 20, "EOMSUBAC - Rolled-Back.").   
         LC_Work = GC_Dir + "AcDocD.Prn".
         RUN util\ViewFilD.w (LC_WORK).
         HIDE {&LIST-6} IN FRAME MAIN-FRAME.
         UNDO EOM-ACC, RETURN "ROLL-BACK-OPTION".
      END.
   END.
   
   /* Update/Release Semaphore */
   FIND CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                AND CODES.Code     = "EOMSUBAC" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Could Not Update EOM Subscriptions Semaphore!" SKIP(1)
              "             Operation was ABORTED." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      UNDO EOM-ACC, RETURN "ROLL-BACK-OPTION".
   END.
   ASSIGN CODES.Code_Status = no
          CODES.Eng_Full    = STRING(MONTH(LD_FromDate),"99/") +
                              STRING(YEAR(LD_FromDate),"9999")
          CODES.Arb_Full    = ""
          CODES.Repl_With   = "".
   FIND CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                AND CODES.Code     = "EOMSUBAC" NO-LOCK NO-ERROR.
END.

HIDE {&LIST-6} IN FRAME MAIN-FRAME.
MESSAGE "Accounting Transactions Were Generated" SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
RETURN "".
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
          FOR EACH T-TECHSUM WHERE T-TECHSUM.Fiscal_Year = LC_Fiscal
                               AND T-TECHSUM.Sub_Month = LI_Month NO-LOCK.
   DISPLAY MAIN-BRW WITH FRAME MAIN-FRAME.
   IF TOT-BRW:VISIBLE THEN DO:
      OPEN QUERY TOT-BRW
           FOR EACH T-TOTALS NO-LOCK.
      DISPLAY TOT-BRW WITH FRAME MAIN-FRAME.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PayComAcDest MAIN-FRAME 
PROCEDURE PayComAcDest :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_TotComFC AS    DEC   NO-UNDO.
DEF VAR LD_TotComLC AS    DEC   NO-UNDO.
DEF VAR LD_DueComFC AS    DEC   NO-UNDO.
DEF VAR LD_DueComLC AS    DEC   NO-UNDO.
DEF VAR LD_AcdComFC AS    DEC   NO-UNDO.
DEF VAR LD_AcdComLC AS    DEC   NO-UNDO.
DEF VAR LI_Work     AS    INT   NO-UNDO.
DEF VAR LC_File     AS    CHAR  NO-UNDO.
DEF VAR LI_Page     AS    INT   NO-UNDO.
DEF VAR LL_NewPage  AS    LOG   NO-UNDO.
DEF VAR LC_AccDest  AS    CHAR  NO-UNDO.
DEF VAR LI_PrdCount AS    INT   NO-UNDO.
DEF VAR LD_ComFC    AS    DEC   NO-UNDO.
DEF VAR LD_ComLC    AS    DEC   NO-UNDO.
OUTPUT TO VALUE(GC_DIR + "combasic.txt").
OUTPUT CLOSE.
ASSIGN LC_File = LC_FilesLoc + "PayComAD.Prn"
       LI_Page = 1
       LD_TotComFC = 0
       LD_TotComLC = 0
       REP-MSG1   = "Payable Com.by A/c Destination, Please wait...".
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.

OUTPUT STREAM R-STREAM TO VALUE(LC_File) PAGED PAGE-SIZE 80.
FORM HEADER
     GC_CoName                      AT  1    FORMAT "X(40)"
       "Date:"                      TO 81
       TODAY                        FORMAT "99/99/9999"     SKIP(1)
     "PAYABLE COMMISSIONS BY A/C DESTINATION FOR:" AT 20
       SUBSTR(STRING(LD_FromDate,"99/99/9999"),4) FORMAT "X(8)"
       "Page:"                      TO 81
       STRING(LI_Page,">>,>>9")              FORMAT "X(6)" SKIP(1)
       ENTRY(1, LC_CYList) AT 54 FORMAT "X(19)"
       ENTRY(2, LC_CYList)       FORMAT "X(20)"
       "A/c Destination  Insurance Product                   Payable Commissions Payable Commissions" AT 1
       "---------------- ----------------------------------- ------------------- -------------------" AT 1
WITH FRAME REP-PCHeader PAGE-TOP COLUMN 1 WIDTH 140
           NO-LABELS NO-BOX USE-TEXT STREAM-IO.

FIND CYRATES WHERE CYRATES.Fiscal_Year = LC_Fiscal
               AND CYRATES.Cur_Month   = LI_Month
               AND CYRATES.Cur_Code    = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CYRATES THEN RETURN "CTRL-CY-RATES".
VIEW STREAM R-STREAM FRAME REP-PCHeader.

FOR EACH JOURNAL NO-LOCK,
    EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.Sub_Journal
                  AND SUBFYL.Issued >= LD_FromDate
                  AND SUBFYL.Issued <= LD_ToDate NO-LOCK,
    EACH PRODUCT OF SUBFYL  NO-LOCK,
    EACH ACCDEST OF PRODUCT NO-LOCK
    BREAK BY ACCDEST.Acc_Dest
          BY SUBFYL.Product:
    IF FIRST-OF(ACCDEST.Acc_Dest) THEN DO:
       ASSIGN LD_AcdComFC = 0
              LD_AcdComLC = 0
              LC_AccDest  = ACCDEST.Acc_Dest  + "-" + ACCDEST.Dest_Name
              LI_PrdCount = 0.
    END.
    IF FIRST-OF(SUBFYL.Product) THEN DO:
       ASSIGN LD_DueComFC = 0
              LD_DueComLC = 0
              LD_ComFC    = 0
              LD_ComLC    = 0.
    END.

    ASSIGN LD_ComFC = 0
           LD_ComLC = 0.

    FIND FIRST POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
    IF AVAILABLE POLCOM THEN do:
        run lib\GetComBasic.p (buffer polcom, buffer subfyl, "",output dComBasisAmt, output dComBasisAmtLC).
        ASSIGN LD_ComFC = dComBasisAmt   * SUBFYL.Com_Rate / 100
               LD_ComLC = dComBasisAmtLC * SUBFYL.Com_Rate / 100.
    end.
    ASSIGN LL_NewPage  = no
           LD_DueComLC = LD_DueComLC + ROUND(LD_ComLC, LI_LCDec).
    IF SUBFYL.Cur_Code <> LC_CCCur THEN
       ASSIGN LI_Work = DAY(SUBFYL.Issued)
              LD_DueComFC = LD_DueComFC +
                            ROUND(LD_ComLC / CYRATES.Cur_Rate[LI_Work], LI_CCDec).
    ELSE
       ASSIGN LD_DueComFC = LD_DueComFC +
                            ROUND(LD_ComFC, LI_CCDec).
    IF LAST-OF(SUBFYL.Product) THEN DO:       
       LI_PrdCount = LI_PrdCount + 1.
       IF LINE-COUNTER(R-STREAM) > (66 - 5) THEN DO:
          ASSIGN LI_Page = LI_Page + 1
                 LL_NewPage = yes
                 LC_AccDest  = ACCDEST.Acc_Dest  + "-" + ACCDEST.Dest_Name.
          PAGE STREAM R-STREAM.
       END.
       ASSIGN LD_AcdComFC = LD_AcdComFC + LD_DueComFC
              LD_AcdComLC = LD_AcdComLC + LD_DueComLC.
       DISPLAY STREAM R-STREAM
               LC_AccDest        AT 1  COLUMN-LABEL "A/c Destination" FORMAT "X(16)"
                                       WHEN LI_PrdCount = 1
               SUBFYL.Product + "-" +
               PRODUCT.Prod_Des        COLUMN-LABEL "Insurance Product" FORMAT "X(35)"
               LD_DueComLC             COLUMN-LABEL "Payable Commissions"
                                              FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_DueComFC             COLUMN-LABEL "Payable Commissions"
                                              FORMAT "->>>,>>>,>>>,>>9.99<"
         WITH FRAME Det-FRAME DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 132.
    END.
    IF LAST-OF(ACCDEST.Acc_Dest) THEN DO:
       ASSIGN LD_TotComFC = LD_TotComFC + LD_AcdComFC
              LD_TotComLC = LD_TotComLC + LD_AcdComLC.
       IF LI_PrdCount > 1 THEN DO:
          IF LINE-COUNTER(R-STREAM) > (66 - 5) THEN DO:
             ASSIGN LI_Page = LI_Page + 1
                    LL_NewPage = yes.
             PAGE STREAM R-STREAM.
          END.
          DISPLAY STREAM R-STREAM
                  "------------------- -------------------" AT 54 SKIP
                  "** TOTAL " + ACCDEST.Acc_Dest + " **"  TO 52  FORMAT "X(14)"
                  LD_AcdComLC                    FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_AcdComFC                    FORMAT "->>>,>>>,>>>,>>9.99<" SKIP(1)
            WITH FRAME Acd-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 132.
       END.
       ELSE DO:
          DISPLAY STREAM R-STREAM
                  ""  SKIP
            WITH FRAME SKIP-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 132.
       END.
    END.
END.
DISPLAY STREAM R-STREAM
        "------------------- -------------------" AT 54 SKIP
        "ALL ACCOUNTING DESTINATIONS" TO 52
        LD_TotComLC                  FORMAT "->>>,>>>,>>>,>>9.99<"
        LD_TotComFC                  FORMAT "->>>,>>>,>>>,>>9.99<"
   WITH FRAME Tot-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 132.
OUTPUT STREAM R-STREAM CLOSE.
RUN util\ViewFilD.w (LC_File).
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PayComAgent MAIN-FRAME 
PROCEDURE PayComAgent :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_TotComFC AS    DEC   NO-UNDO.
DEF VAR LD_TotComLC AS    DEC   NO-UNDO.
DEF VAR LD_DueComFC AS    DEC   NO-UNDO.
DEF VAR LD_DueComLC AS    DEC   NO-UNDO.
DEF VAR LI_Work     AS    INT   NO-UNDO.
DEF VAR LC_File     AS    CHAR  NO-UNDO.
DEF VAR LI_Page     AS    INT   NO-UNDO.
DEF VAR LC_Aname    AS    CHAR  NO-UNDO.
DEF VAR LD_ComFC    AS    DEC   NO-UNDO.
DEF VAR LD_ComLC    AS    DEC   NO-UNDO.

ASSIGN LC_File = LC_FilesLoc + "PayComAG.Prn"
       LI_Page = 1
       LD_TotComFC = 0
       LD_TotComLC = 0
       REP-MSG1   = "Payable Commissions /Agent, Please wait...".
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM TO VALUE(LC_File) PAGED PAGE-SIZE 80.
FORM HEADER
     GC_CoName                      AT  1    FORMAT "X(40)"
       "Date:"                      TO 72
       TODAY                        FORMAT "99/99/9999"     SKIP(1)
     "PAYABLE COMMISSIONS BY AGENT/BROKER FOR:" AT 10
       SUBSTR(STRING(LD_FromDate,"99/99/9999"),4) FORMAT "X(8)"
       "Page:"                      TO 72
       STRING(LI_Page,">>,>>9")              FORMAT "X(6)" SKIP(1)
       ENTRY(1, LC_CYList) AT 48 FORMAT "X(19)"
       ENTRY(2, LC_CYList)       FORMAT "X(20)"
WITH FRAME REP-PCHeader PAGE-TOP COLUMN 1 WIDTH 140
           NO-LABELS NO-BOX USE-TEXT STREAM-IO.

FIND CYRATES WHERE CYRATES.Fiscal_Year = LC_Fiscal
               AND CYRATES.Cur_Month   = LI_Month
               AND CYRATES.Cur_Code    = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CYRATES THEN RETURN "CTRL-CY-RATES".
VIEW STREAM R-STREAM FRAME REP-PCHeader.

FOR EACH JOURNAL NO-LOCK,
    EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.Sub_Journal
                  AND SUBFYL.Issued >= LD_FromDate
                  AND SUBFYL.Issued <= LD_ToDate NO-LOCK
    BREAK BY SUBFYL.Agt_Code:
    IF FIRST-OF(SUBFYL.Agt_Code) THEN DO:
       ASSIGN LD_DueComFC = 0
              LD_DueComLC = 0.
    END.

    ASSIGN LD_ComFC = 0 
           LD_ComLC = 0.

    FIND FIRST POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
    IF AVAILABLE POLCOM THEN do:
        run lib\GetComBasic.p (buffer polcom, buffer subfyl, "",output dComBasisAmt, output dComBasisAmtLC).
        ASSIGN LD_ComFC = dComBasisAmt   * SUBFYL.Com_Rate / 100
               LD_ComLC = dComBasisAmtLC * SUBFYL.Com_Rate / 100.
    end.
    ASSIGN LD_DueComLC = LD_DueComLC + ROUND(LD_ComLC, LI_LCDec).
    IF SUBFYL.Cur_Code <> LC_CCCur THEN
       ASSIGN LI_Work = DAY(SUBFYL.Issued)
              LD_DueComFC = LD_DueComFC +
                            ROUND(LD_ComLC / CYRATES.Cur_Rate[LI_Work], LI_CCDec).
    ELSE
       ASSIGN LD_DueComFC = LD_DueComFC +
                            ROUND(LD_ComFC, LI_CCDec).
    IF LAST-OF(SUBFYL.Agt_Code) THEN DO:
       IF LINE-COUNTER(R-STREAM) > (66 - 5) THEN DO:
          ASSIGN LI_Page = LI_Page + 1.
          PAGE STREAM R-STREAM.
       END.
       RUN lib\GetAName.p (SUBFYL.Agt_Code, no, OUTPUT LC_AName).
       ASSIGN LD_TotComFC = LD_TotComFC + LD_DueComFC
              LD_TotComLC = LD_TotComLC + LD_DueComLC.
       DISPLAY STREAM R-STREAM
               SUBFYL.Agt_Code    AT 1 COLUMN-LABEL "Agent"
               LD_DueComLC             COLUMN-LABEL "Payable Commissions"
                                              FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_DueComFC             COLUMN-LABEL "Payable Commissions"
                                              FORMAT "->>>,>>>,>>>,>>9.99<"
               LC_AName                COLUMN-LABEL "Agent Name" FORMAT "X(40)"
         WITH FRAME Det-FRAME DOWN STREAM-IO WIDTH 132.
    END.
END.
DISPLAY STREAM R-STREAM
        "" SKIP
        "TOTAL"
        LD_TotComLC                  FORMAT "->>>,>>>,>>>,>>9.99<"
        LD_TotComFC                  FORMAT "->>>,>>>,>>>,>>9.99<"
        "ALL AGENTS / BROKERS"
   WITH FRAME Tot-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 132.
OUTPUT STREAM R-STREAM CLOSE.
RUN util\ViewFilD.w (LC_File).
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrematureRun MAIN-FRAME 
PROCEDURE PrematureRun :
/*------------------------------------------------------------------------------
  Purpose: Check if Premature EOM Closing
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work = LD_ToDate - TODAY
          LL_Work = no.
   IF LI_Work > 1 THEN DO:
      IF MONTH(LD_ToDate) < 12 THEN DO:
         MESSAGE "You're" LI_Work "Days BEHIND the Real End of Month!" SKIP(1)
                 "          You Cannot Proceed!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Premature Action".
         IF NOT GL_Develop THEN RETURN "ERROR".
      END.
      ELSE DO:
         LC_Work = STRING(YEAR(LD_ToDate),"9999").
         MESSAGE "ATTENTION!" SKIP(1)
                 "You're" LI_Work "Days BEHIND the Real End of Last Fiscal Month of Year" LC_Work SKIP(1)
                 "In Case You are CLOSING the YEAR" LC_Work "TODAY, THEN YOU MUST:" SKIP(1)
                 "1- Close User Access to the Database," SKIP
                 "2- Shutdown the PROGRESS Database" SKIP
                 "3- Set your SERVER DATE to:" STRING(LD_ToDate,"99/99/9999") SKIP
                 "4- Run the PROGRESS Database," SKIP
                 "5- Proceed by Closing the Month as Usual," SKIP
                 "6- Create Next Year C/Y Rates, and" SKIP
                 "7- Create Next Fiscal Year." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION
           TITLE "End of Year Closing".
         IF NOT GL_Develop THEN RETURN "ERROR".
      END.
      MESSAGE "ATTENTION Fellow Developer!" SKIP(1)
              "You're" LI_Work "Days BEHIND the Real End of Month!" SKIP(1)
              "          Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProdSummary MAIN-FRAME 
PROCEDURE ProdSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_Src  AS INT  NO-UNDO.

ASSIGN LC_File    = LC_FilesLoc + "ProdStat.Prn"
       LI_Page    = 1
       LC_Source  = ENTRY(PI_Src, "DIRECT BUSINESS,ACCEPTED BUSINESS,ALL") + " )"
       LC_Src     = STRING(PI_Src,"9")
       LI_Lines   = (IF LI_Month = 1 THEN 16 ELSE 22)
       LL_PrvYear = CAN-FIND (FIRST TECHSUM WHERE TECHSUM.Fiscal_Year = STRING(INTEGER(LC_Fiscal) - 1, "9999")
                                              AND TECHSUM.Sub_Month   = LI_Month NO-LOCK)
       LC_PrvYear = (IF LL_PrvYear THEN "" ELSE "(NO PREVIOUS YEAR DATA)")
       REP-MSG1   = "Summary " + LC_ByHdr + ", Please wait...".
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.

FORM HEADER
     CAPS(GC_CoName)                AT  1    FORMAT "X(50)"
       "Date:"                      TO 155
       TODAY                        FORMAT "99/99/9999"     SKIP(1)
     "MONTHLY PRODUCTION END" AT 60
       SUBSTR(STRING(LD_FromDate,"99/99/9999"),4) FORMAT "X(7)"
       LC_ByHdr                     FORMAT "X(30)"
       "Page:"                      TO 155
       STRING(LI_Page,">9")              FORMAT "X(2)" SKIP
       "( Figures in:" AT 66 LC_Currency FORMAT "X(40)"
       LC_PrvYear      AT  6 FORMAT "X(23)"
       "( Source:"     AT 66 LC_Source   FORMAT "X(40)" SKIP(1)
       LC_RepHdr AT 1 FORMAT "X(29)"
                                     "      Total Premium         Net Premium  Charges + Pol.Cost      Stamps + Taxes    Paid Commissions"
       "--- ------------------------- ------------------- ------------------- ------------------- ------------------- -------------------" AT 1
WITH FRAME SUMMARY-Hdr PAGE-TOP COLUMN 1 WIDTH 240
           NO-LABELS NO-BOX USE-TEXT STREAM-IO.
OUTPUT STREAM R-STREAM TO VALUE(LC_File) PAGED PAGE-SIZE 80.
LI_Page = 1.
VIEW STREAM R-STREAM FRAME SUMMARY-Hdr.

DO WITH FRAME MAIN-FRAME: 
   ASSIGN LI_Cur
          LC_Currency = ENTRY(LI_Cur, LC_CYList) + " )".
  RUN SetProdSummary.
  
  FOR EACH T-SUM WHERE T-SUM.Src_of_Bus = LC_Src NO-LOCK,
       EACH PRODUCT OF T-SUM NO-LOCK,
       EACH ACCDEST OF T-SUM NO-LOCK,
       EACH BRANCH  OF T-SUM NO-LOCK,
       EACH UNITS   OF T-SUM NO-LOCK
       BREAK BY T-SUM.MainKey:
       IF FIRST-OF(T-SUM.MainKey) THEN DO:
          ASSIGN LD_PrdNet  = 0
                 LD_PrdChg  = 0
                 LD_PrdCost = 0
                 LD_PrdChges = 0
                 LD_PrdFxd  = 0
                 LD_PrdStp  = 0
                 LD_PrdTax  = 0
                 LD_PrdTaxes = 0
                 LD_PrdTot  = 0
                 LD_PrdCPrm = 0
                 LD_PrdPClm = 0
                 LD_PrdOClm = 0
                 LD_PrdOPrm = 0
                 LD_PrdPCom = 0.
       END.
       DO i = 1 TO 4:
          ASSIGN LD_PrdNet[i]   = LD_PrdNet[i]   + T-SUM.Net[i]
                 LD_PrdChg[i]   = LD_PrdChg[i]   + T-SUM.Charges[i]
                 LD_PrdCost[i]  = LD_PrdCost[i]  + T-SUM.Cost[i]
                 LD_PrdChges[i] = LD_PrdChges[i] + T-SUM.Charges[i] + T-SUM.Cost[i]
                 LD_PrdFxd[i]   = LD_PrdFxd[i]   + T-SUM.Fixed[i]
                 LD_PrdStp[i]   = LD_PrdStp[i]   + T-SUM.Stamps[i]
                 LD_PrdTax[i]   = LD_PrdTax[i]   + T-SUM.Tax[i]
                 LD_PrdTaxes[i] = LD_PrdTaxes[i] + T-SUM.Fixed[i]   + T-SUM.Stamps[i] + T-SUM.Tax[i]
                 LD_PrdTot[i]   = LD_PrdTot[i]   + T-SUM.Total[i]
                 LD_PrdCPrm[i]  = LD_PrdCPrm[i]  + T-SUM.CededPrm[i]
                 LD_PrdPClm[i]  = LD_PrdPClm[i]  + T-SUM.PaidClaims[i]
                 LD_PrdOClm[i]  = LD_PrdOClm[i]  + T-SUM.OSClaims[i]
                 LD_PrdOPrm[i]  = LD_PrdOPrm[i]  + T-SUM.OSPrem[i]
                 LD_PrdPCom[i]  = LD_PrdPCom[i]  + T-SUM.PaidCom[i].
       END.
       IF LAST-OF(T-SUM.MainKey) THEN DO:       
          IF LINE-COUNTER(R-STREAM) > (66 - LI_Lines) THEN DO:
             ASSIGN LI_Page = LI_Page + 1.
             PAGE STREAM R-STREAM.
          END.
          CASE LC_Summary:
               WHEN "0" THEN ASSIGN LC_MainKey = PRODUCT.Acc_Dest
                                    LC_KeyName = ACCDEST.Dest_Name.
               WHEN "1" THEN ASSIGN LC_MainKey = PRODUCT.Product
                                    LC_KeyName = PRODUCT.Prod_Desc.
               WHEN "2" THEN ASSIGN LC_MainKey = PRODUCT.Br_Code
                                    LC_KeyName = BRANCH.Eng_Desc.
               WHEN "3" THEN ASSIGN LC_MainKey = PRODUCT.Issue_Unit
                                    LC_KeyName = UNITS.Unit_Name.
          END CASE.
          LC_KeyName = CAPS(LC_KeyName).
          DISPLAY STREAM R-STREAM
                 LC_MainKey   AT  1 FORMAT "X(3)"
                 LC_KeyName         FORMAT "X(25)" SKIP
                 "-" AT 15 "Current Month"  FORMAT "X(13)" 
                 LD_PrdTot[1] LD_PrdNet[1] LD_PrdChges[1] LD_PrdTaxes[1]
                 LD_PrdPCom[1]
            WITH FRAME Det-01 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
          IF LL_PrvYear THEN DO:
             DISPLAY STREAM R-STREAM
                 "-" AT 15 STRING(LI_Month,"99") + "/" + STRING((INTEGER(LC_Fiscal) - 1),"9999") FORMAT "X(13)"
                 LD_PrdTot[2] LD_PrdNet[2] LD_PrdChges[2] LD_PrdTaxes[2]
                 LD_PrdPCom[2]
             WITH FRAME Det-02 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
             DISPLAY STREAM R-STREAM
                 "-" AT 15 "Difference   "
                 (LD_PrdTot[1]  - LD_PrdTot[2]) FORMAT "->>>,>>>,>>>,>>9.99<"
                 (LD_PrdNet[1]  - LD_PrdNet[2]) FORMAT "->>>,>>>,>>>,>>9.99<"
                 (LD_PrdChges[1] - LD_PrdChges[2]) FORMAT "->>>,>>>,>>>,>>9.99<"
                 (LD_PrdTaxes[1] - LD_PrdTaxes[2]) FORMAT "->>>,>>>,>>>,>>9.99<"
             WITH FRAME Det-03 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
             DISPLAY STREAM R-STREAM
                 "-" AT 15 "% Difference "
                 ROUND(((LD_PrdTot[1] - LD_PrdTot[2]) * 100 / LD_PrdTot[2]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdTot[2] <> 0
                 ROUND(((LD_PrdNet[1] - LD_PrdNet[2]) * 100 / LD_PrdNet[2]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdNet[2] <> 0
                 ROUND(((LD_PrdChges[1] - LD_PrdChges[2]) * 100 / LD_PrdChges[2]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdChges[2] <> 0
             WITH FRAME Det-04 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
          END.
          IF LI_Month > 1 THEN
             DISPLAY STREAM R-STREAM
                 "-" AT 15 "Month %(YTD) "
                 ROUND((LD_PrdTot[1] * 100 / LD_PrdTot[3]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdTot[3] <> 0
                 ROUND((LD_PrdNet[1] * 100 / LD_PrdNet[3]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdNet[3] <> 0
                 ROUND((LD_PrdChges[1] * 100 / LD_PrdChges[3]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdChges[3] <> 0
             WITH FRAME Det-04A DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
          DISPLAY STREAM R-STREAM
                 "-" AT 15 "Month %(ALL) "
                 ROUND((LD_PrdTot[1] * 100 / LD_TTot[1]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TTot[1] <> 0
                 ROUND((LD_PrdNet[1] * 100 / LD_TNet[1]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TNet[1] <> 0
                 ROUND((LD_PrdChges[1] * 100 / LD_TChges[1]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TChges[1] <> 0 SKIP(1)
             WITH FRAME Det-04B DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
          IF LI_Month > 1 THEN DO:
             DISPLAY STREAM R-STREAM
                 "-" AT 15 "YTD: " + LC_Fiscal FORMAT "X(13)"
                 LD_PrdTot[3] LD_PrdNet[3] LD_PrdChges[3] LD_PrdTaxes[3]
                 LD_PrdPCom[3]
               WITH FRAME Det-05 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
             IF LL_PrvYear THEN DO:
                DISPLAY STREAM R-STREAM
                    "-" AT 15 "YTD: " + STRING((INTEGER(LC_Fiscal) - 1),"9999") FORMAT "X(13)"
                    LD_PrdTot[4] LD_PrdNet[4] LD_PrdChges[4] LD_PrdTaxes[4]
                    LD_PrdPCom[4]
                  WITH FRAME Det-06 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
                DISPLAY STREAM R-STREAM
                    "-" AT 15 "Difference   "
                    (LD_PrdTot[3] - LD_PrdTot[4]) FORMAT "->>>,>>>,>>>,>>9.99<"
                    (LD_PrdNet[3] - LD_PrdNet[4]) FORMAT "->>>,>>>,>>>,>>9.99<"
                    (LD_PrdChges[3] - LD_PrdChges[4]) FORMAT "->>>,>>>,>>>,>>9.99<"
                    (LD_PrdTaxes[3] - LD_PrdTaxes[4]) FORMAT "->>>,>>>,>>>,>>9.99<"
                  WITH FRAME Det-07 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
                DISPLAY STREAM R-STREAM
                    "-" AT 15 "% Difference "
                    ROUND(((LD_PrdTot[3]   - LD_PrdTot[4])   * 100 / LD_PrdTot[4]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdTot[4] <> 0
                    ROUND(((LD_PrdNet[3]   - LD_PrdNet[4])   * 100 / LD_PrdNet[4]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdNet[4] <> 0
                    ROUND(((LD_PrdChges[3] - LD_PrdChges[4]) * 100 / LD_PrdChges[4]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_PrdChges[4] <> 0
                  WITH FRAME Det-08 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
             END.
             DISPLAY STREAM R-STREAM
                 "-" AT 15 "  YTD %(ALL) "
                 ROUND((LD_PrdTot[3] * 100 / LD_TTot[3]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TTot[3] <> 0
                 ROUND((LD_PrdNet[3] * 100 / LD_TNet[3]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TNet[3] <> 0
                 ROUND((LD_PrdChges[3] * 100 / LD_TChges[3]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TChges[3] <> 0 SKIP(1)
                WITH FRAME Det-08P DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
          END.
       END. /*IF LAST-OF*/
   END. /*FOR EACH T-SUM*/
END. /*LI_Cur*/

RUN ProdSumTotals.
OUTPUT STREAM R-STREAM CLOSE.

RUN ExportSummary.

RUN util\ViewFilD.w (LC_File).
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProdSumTotals MAIN-FRAME 
PROCEDURE ProdSumTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
IF LINE-COUNTER(R-STREAM) > (66 - LI_Lines + 2) THEN DO:
   ASSIGN LI_Page = LI_Page + 1.
   PAGE STREAM R-STREAM.
END.
DISPLAY STREAM R-STREAM
        "***" AT 1 FORMAT "X(3)"
        "TOTAL PRODUCTION ***" FORMAT "X(25)" SKIP
        "-" AT 15 "Current Month" FORMAT "X(13)"
        LD_TTot[1] LD_TNet[1] LD_TChges[1] LD_TTaxes[1]
        LD_TPCom[1]
   WITH FRAME TDet-01 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
IF LL_PrvYear THEN DO:
   DISPLAY STREAM R-STREAM
        "-" AT 15 STRING(LI_Month,"99") + "/" + STRING((INTEGER(LC_Fiscal) - 1),"9999") FORMAT "X(13)"
        LD_TTot[2] LD_TNet[2] LD_TChges[2] LD_TTaxes[2]
        LD_TPCom[2]
   WITH FRAME TDet-02 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
   DISPLAY STREAM R-STREAM
        "-" AT 15 "Difference   "
        (LD_TTot[1]  - LD_TTot[2]) FORMAT "->>>,>>>,>>>,>>9.99<"
        (LD_TNet[1]  - LD_TNet[2]) FORMAT "->>>,>>>,>>>,>>9.99<"
        (LD_TChges[1] - LD_TChges[2]) FORMAT "->>>,>>>,>>>,>>9.99<"
        (LD_TTaxes[1] - LD_TTaxes[2]) FORMAT "->>>,>>>,>>>,>>9.99<"
   WITH FRAME TDet-03 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
   DISPLAY STREAM R-STREAM
        "-" AT 15 "% Difference "
        ROUND(((LD_TTot[1]  - LD_TTot[2]) * 100 / LD_TTot[2]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TTot[2] <> 0
        ROUND(((LD_TNet[1]  - LD_TNet[2]) * 100 / LD_TNet[2]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TNet[2] <> 0
        ROUND(((LD_TChges[1] - LD_TChges[2]) * 100 / LD_TChges[2]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TChges[2] <> 0 SKIP(1)
   WITH FRAME TDet-04 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
END.
IF LI_Month > 1 THEN DO:
   DISPLAY STREAM R-STREAM
           "-" AT 15 "YTD: " + LC_Fiscal FORMAT "X(13)"
           LD_TTot[3] LD_TNet[3] LD_TChges[3] LD_TTaxes[3]
           LD_TPCom[3]
      WITH FRAME TDet-05 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
   IF LL_PrvYear THEN DO:
      DISPLAY STREAM R-STREAM
           "-" AT 15 "YTD: " + STRING((INTEGER(LC_Fiscal) - 1),"9999") FORMAT "X(13)"
           LD_TTot[4] LD_TNet[4] LD_TChges[4] LD_TTaxes[4]
           LD_TPCom[4]
         WITH FRAME TDet-06 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
      DISPLAY STREAM R-STREAM
           "-" AT 15 "Difference   "
           (LD_TTot[3] - LD_TTot[4]) FORMAT "->>>,>>>,>>>,>>9.99<"
           (LD_TNet[3] - LD_TNet[4]) FORMAT "->>>,>>>,>>>,>>9.99<"
           (LD_TChges[3] - LD_TChges[4]) FORMAT "->>>,>>>,>>>,>>9.99<"
           (LD_TTaxes[3] - LD_TTaxes[4]) FORMAT "->>>,>>>,>>>,>>9.99<"
         WITH FRAME TDet-07 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
      DISPLAY STREAM R-STREAM
           "-" AT 15 "% Difference "
           ROUND(((LD_TTot[3] - LD_TTot[4]) * 100 / LD_TTot[4]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TTot[4] <> 0
           ROUND(((LD_TNet[3] - LD_TNet[4]) * 100 / LD_TNet[4]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TNet[4] <> 0
           ROUND(((LD_TChges[3] - LD_TChges[4]) * 100 / LD_TChges[4]),2) FORMAT "->>>>>>,>>>,>>9.99%" WHEN LD_TChges[4] <> 0 SKIP(1)
         WITH FRAME TDet-08 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 240.
   END.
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

   ASSIGN LC_FileName = LC_FilesLoc + "SB" + 
                        STRING(LI_Year,"9999") + STRING(LI_Month,"99") + ".SBD"
          LC_FileErr  = LC_FilesLoc + "SB" + 
                        STRING(LI_Year,"9999") + STRING(LI_Month,"99") + ".ERR"
          LC_Fiscal   = STRING(LI_Year,"9999").

   IF LD_FromDate < LD_CurrentMonth THEN
      ASSIGN LC_ProcessStatus = "1"
             Bn_Close:LABEL = "Load Month Summary"
             Bn_Close:SENSITIVE = yes
             Bn_Generate:LABEL = "Create Month Summary"
             TOT-BRW:VISIBLE   = no
             LC_Work = "OLD".
   ELSE
      IF LD_FromDate = LD_CurrentMonth THEN
         ASSIGN LC_ProcessStatus = LC_CurrentStatus
                Bn_Close:LABEL = "Create Monthly Production"
                Bn_Close:SENSITIVE = yes
                TOT-BRW:VISIBLE    = yes
                Bn_Generate:LABEL = "Generate Accounting".
      ELSE
         ASSIGN LC_ProcessStatus = ""
                Bn_Close:LABEL = "Create Monthly Production"
                Bn_Close:SENSITIVE = no.
   ASSIGN Bn_Close:TOOLTIP = Bn_Close:LABEL
          Bn_Generate:TOOLTIP = Bn_Generate:LABEL.
   DISPLAY LD_FromDate
           LD_ToDate
           LC_ProcessStatus
      WITH FRAME MAIN-FRAME.
   ASSIGN Bn_Print:SENSITIVE     = no
          LC_Summary:SENSITIVE   = no
          LC_SrcOfBus:SENSITIVE  = no
          LC_PayCom:SENSITIVE    = no
          Bn_PayableCom:SENSITIVE = no
          Bn_AgtProd:SENSITIVE = no
          Bn_ExportSummary:SENSITIVE = no
          Bn_PrintJournals:SENSITIVE = no
          Bn_Generate:SENSITIVE = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProdSummary MAIN-FRAME 
PROCEDURE SetProdSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO:
   FOR EACH T-SUM:
       DELETE T-SUM.
   END.
   FOR EACH PRODUCT NO-LOCK:
       DO i = 1 TO 3:
          CREATE T-SUM.
          ASSIGN T-SUM.Product    = PRODUCT.Product
                 T-SUM.Br_Code    = PRODUCT.Br_Code
                 T-SUM.Acc_Dest   = PRODUCT.Acc_Dest
                 T-SUM.Unit_ID    = PRODUCT.Issue_Unit
                 T-SUM.Src_of_Bus = STRING(i,"9").
          CASE LC_Summary:
               WHEN "0" THEN ASSIGN T-SUM.MainKey = PRODUCT.Acc_Dest
                                    LC_RepHdr = "A/c Accounting Destination".
               WHEN "1" THEN ASSIGN T-SUM.MainKey = PRODUCT.Product
                                    LC_RepHdr = "Prd Insurance Product".
               WHEN "2" THEN ASSIGN T-SUM.MainKey = PRODUCT.Br_Code
                                    LC_RepHdr = "Br  Insurance Branch".
               WHEN "3" THEN ASSIGN T-SUM.MainKey = PRODUCT.Issue_Unit
                                    LC_RepHdr = "ID  Issuing Unit".
          END CASE.
       END.
   END.

   DO y = (INTEGER(LC_Fiscal) - 1) TO INTEGER(LC_Fiscal):
      ASSIGN j       = 0
             i       = (IF y = INTEGER(LC_Fiscal) THEN 1 ELSE 2)
             LC_Work = STRING(y,"9999").
      FOR EACH TECHSUM WHERE TECHSUM.Fiscal_Year  = LC_Work
                         AND TECHSUM.Sub_Month   <= LI_Month 
                         AND TECHSUM.Sub_Type     = "1" NO-LOCK,
          EACH PRODUCT OF TECHSUM NO-LOCK,
          EACH T-SUM WHERE T-SUM.Product = TECHSUM.Product
                       AND T-SUM.Br_Code = PRODUCT.Br_Code
                       AND T-SUM.Src_of_Bus = TECHSUM.Src_of_Bus:
          IF TECHSUM.Sub_Month = LI_Month THEN     /* Month Subscript 1 2 */
             ASSIGN T-SUM.Net    [i + j] = T-SUM.Net    [i + j] + TECHSUM.NetIssued [LI_Cur]
                    T-SUM.Charges[i + j] = T-SUM.Charges[i + j] + TECHSUM.Charges   [LI_Cur]
                    T-SUM.Cost   [i + j] = T-SUM.Cost   [i + j] + TECHSUM.PolicyCost[LI_Cur]
                    T-SUM.Fixed  [i + j] = T-SUM.Fixed  [i + j] + TECHSUM.FixedStps [LI_Cur]
                    T-SUM.Stamps [i + j] = T-SUM.Stamps [i + j] + TECHSUM.Stamps    [LI_Cur]
                    T-SUM.Tax    [i + j] = T-SUM.Tax    [i + j] + TECHSUM.Tax       [LI_Cur]
                    T-SUM.Total  [i + j] = T-SUM.Total  [i + j] + TECHSUM.TotalPrem [LI_Cur]
                    T-SUM.CededPrm[i + j] = T-SUM.CededPrm[i + j] + TECHSUM.NetCeded [LI_Cur]
                    T-SUM.PaidClaims[i + j] = T-SUM.PaidClaims[i + j] + TECHSUM.PaidClaims [LI_Cur]
                    T-SUM.OSClaims[i + j] = T-SUM.OSClaims[i + j] + TECHSUM.OSClaims [LI_Cur]
                    T-SUM.OSPrem[i + j] = T-SUM.OSPrem[i + j] + TECHSUM.OSPrem [LI_Cur]
                    T-SUM.PaidCom[i + j] = T-SUM.PaidCom[i + j] + TECHSUM.PaidCom [LI_Cur].

          ASSIGN k = i + 2      /* YTD subscript 3 4 */
                 T-SUM.Net    [k] = T-SUM.Net    [k] + TECHSUM.NetIssued [LI_Cur]
                 T-SUM.Charges[k] = T-SUM.Charges[k] + TECHSUM.Charges   [LI_Cur]
                 T-SUM.Cost   [k] = T-SUM.Cost   [k] + TECHSUM.PolicyCost[LI_Cur]
                 T-SUM.Fixed  [k] = T-SUM.Fixed  [k] + TECHSUM.FixedStps [LI_Cur]
                 T-SUM.Stamps [k] = T-SUM.Stamps [k] + TECHSUM.Stamps    [LI_Cur]
                 T-SUM.Tax    [k] = T-SUM.Tax    [k] + TECHSUM.Tax       [LI_Cur]
                 T-SUM.Total  [k] = T-SUM.Total  [k] + TECHSUM.TotalPrem [LI_Cur]
                 T-SUM.CededPrm[k] = T-SUM.CededPrm[k] + TECHSUM.NetCeded [LI_Cur]
                 T-SUM.PaidClaims[k] = T-SUM.PaidClaims[k] + TECHSUM.PaidClaims [LI_Cur]
                 T-SUM.OSClaims[k] = T-SUM.OSClaims[k] + TECHSUM.OSClaims [LI_Cur]
                 T-SUM.OSPrem[k] = T-SUM.OSPrem[k] + TECHSUM.OSPrem [LI_Cur]
                 T-SUM.PaidCom[k] = T-SUM.PaidCom[k] + TECHSUM.PaidCom [LI_Cur].
      END.
      IF LD_FromDate = LD_CurrentMonth THEN
         RUN AddCurrentTechSum.
   END.
   ASSIGN LD_TNet  = 0
          LD_TChg  = 0
          LD_TCost = 0
          LD_TChges = 0
          LD_TFxd  = 0
          LD_TStp  = 0
          LD_TTax  = 0
          LD_TTaxes = 0
          LD_TTot  = 0
          LD_TCPrm = 0
          LD_TPClm = 0
          LD_TOClm = 0
          LD_TOPrm = 0
          LD_TPCom = 0.

  FOR EACH T-SUM WHERE T-SUM.Src_of_Bus = LC_Src NO-LOCK:
       DO i = 1 TO 4:
          ASSIGN LD_TNet[i]   = LD_TNet[i] + T-SUM.Net[i]
                 LD_TChg[i]   = LD_TChg[i] + T-SUM.Charges[i]
                 LD_TCost[i]  = LD_TCost[i] + T-SUM.Cost[i]
                 LD_TChges[i] = LD_TChges[i] + T-SUM.Charges[i] + T-SUM.Cost[i]
                 LD_TFxd[i]   = LD_TFxd[i] + T-SUM.Fixed[i]
                 LD_TStp[i]   = LD_TStp[i] + T-SUM.Stamps[i]
                 LD_TTax[i]   = LD_TTax[i] + T-SUM.Tax[i]
                 LD_TTaxes[i] = LD_TTaxes[i] + T-SUM.Fixed[i] + T-SUM.Stamps[i] + T-SUM.Tax[i]
                 LD_TTot[i]   = LD_TTot[i] + T-SUM.Total[i]
                 LD_TCPrm[i]  = LD_TCPrm[i] + T-SUM.CededPrm[i]
                 LD_TPClm[i]  = LD_TPClm[i] + T-SUM.PaidClaims[i]
                 LD_TOClm[i]  = LD_TOClm[i] + T-SUM.OSClaims[i]
                 LD_TOPrm[i]  = LD_TOPrm[i] + T-SUM.OSPrem[i]
                 LD_TPCom[i]  = LD_TPCom[i] + T-SUM.PaidCom[i].
       END.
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
DEF VAR LR_RECID        AS RECID    NO-UNDO.
LC_Work = GC_Dir + "AcDocD.Prn".
IF SEARCH(LC_Work) <> ? THEN DO:
   OS-DELETE VALUE(LC_Work).
END.
FOR EACH T-GLDOCHDR:
    FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                          AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                          AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
        ASSIGN T-GLDOCHDR.Nbr_Details = T-GLDOCHDR.Nbr_Details + 1.
        IF T-GLDOCDET.LC_Amount < 0
           THEN T-GLDOCHDR.LC_Debit  = T-GLDOCHDR.LC_Debit  - T-GLDOCDET.LC_Amount.
           ELSE T-GLDOCHDR.LC_Credit = T-GLDOCHDR.LC_Credit + T-GLDOCDET.LC_Amount.
    END.
    ASSIGN T-GLDOCHDR.Balanced = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit).
    IF NOT T-GLDOCHDR.Balanced THEN DO:
       RUN ErrorMsg (T-GLDOCHDR.Doc_Desc + " - UNBALANCED"). 
       LI_Error = LI_Error + 1.
    END.
END.

IF LI_Error > 0 THEN RETURN "ERROR".

FOR EACH T-GLDOCHDR NO-LOCK:
    CREATE GLDOCHDR.
    BUFFER-COPY T-GLDOCHDR
             TO   GLDOCHDR.
    ASSIGN LR_RECID = RECID(GLDOCHDR)
           LR_HdrRecID = RECID(GLDOCHDR).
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
       ASSIGN LI_Error = LI_Error + 1
              LC_Work = GC_Dir + "GLDocErr.txt".
       RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
       RUN util\ViewFilD.w (LC_WORK).
       NEXT.
    END.
    ELSE DO:
       RUN acc\gl\R-AcDocD.p (LR_RECID, OUTPUT LC_WORK).
    END.
END.
IF LI_Error > 0 THEN RETURN "ERROR".

RUN UpdateTECHSUM.

IF GL_Develop THEN DO:
   OPEN QUERY DOC-BRW
          FOR EACH T-GLDOCHDR NO-LOCK,
              EACH T-GLDOCDET OF T-GLDOCHDR NO-LOCK,
              EACH CHART OF T-GLDOCDET NO-LOCK.
   DISPLAY DOC-BRW WITH FRAME MAIN-FRAME.
   ENABLE  DOC-BRW WITH FRAME MAIN-FRAME.
END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateSummary MAIN-FRAME 
PROCEDURE UpdateSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Type     AS CHAR     NO-UNDO.
DEF VAR LD_ComLC    AS DEC      NO-UNDO.
DEF VAR LD_ComFC    AS DEC      NO-UNDO.

FIND FIRST POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
IF AVAILABLE POLCOM THEN do:
    run lib\GetComBasic.p (buffer polcom, buffer subfyl, "",output dComBasisAmt, output dComBasisAmtLC).
    ASSIGN LD_ComFC = dComBasisAmt   * SUBFYL.Com_Rate / 100
           LD_ComLC = dComBasisAmtLC * SUBFYL.Com_Rate / 100.
end.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = (IF SUBFYL.Src_of_Bus ="0" THEN "1" ELSE "2")
          LI_Work = INTEGER(SUBFYL.Sub_Type) + 1
          LC_Type = STRING(LI_Work,"9")
          LC_Type = "1".     /* One Record Only with Net of Cancellations */
   
   FIND T-TECHSUM WHERE T-TECHSUM.Fiscal_Year = LC_Fiscal
                    AND T-TECHSUM.Sub_Month   = LI_Month
                    AND T-TECHSUM.Product     = SUBFYL.Product
                    AND T-TECHSUM.Sub_Type    = LC_Type
                    AND T-TECHSUM.Src_of_Bus  = LC_Work NO-ERROR.
   IF NOT AVAILABLE T-TECHSUM THEN DO:
      RUN CreateSumRec (SUBFYL.Product, LC_Type, LC_Work).
   END.
   ASSIGN  T-TECHSUM.NetIssued[1]  = T-TECHSUM.NetIssued[1]  + SUBFYL.LC_Net
           T-TECHSUM.Charges[1]    = T-TECHSUM.Charges[1]    + SUBFYL.LC_Charges 
           T-TECHSUM.PolicyCost[1] = T-TECHSUM.PolicyCost[1] + SUBFYL.LC_Cost 
           T-TECHSUM.FixedStps[1]  = T-TECHSUM.FixedStps[1]  + LC_Fixed 
           T-TECHSUM.Stamps[1]     = T-TECHSUM.Stamps[1]     + SUBFYL.LC_Stamps
           T-TECHSUM.Tax[1]        = T-TECHSUM.Tax[1]        + SUBFYL.LC_Tax
           T-TECHSUM.TotalPrem[1]  = T-TECHSUM.TotalPrem[1]  + SUBFYL.LC_Total
           T-TECHSUM.ComPayable[1] = T-TECHSUM.ComPayable[1] + 
                                     ROUND(LD_ComLC, LI_LCDec).
   IF SUBFYL.Cur_Code <> LC_CCCur THEN
      ASSIGN LI_Work               = DAY(SUBFYL.Issued)
           T-TECHSUM.NetIssued[2]  = T-TECHSUM.NetIssued[2]  + 
                                     ROUND(SUBFYL.LC_Net / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.Charges[2]    = T-TECHSUM.Charges[2]    + 
                                     ROUND(SUBFYL.LC_Charges / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.PolicyCost[2] = T-TECHSUM.PolicyCost[2] +
                                     ROUND(SUBFYL.LC_Cost / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.FixedStps[2]  = T-TECHSUM.FixedStps[2]  +
                                     ROUND(SUBFYL.LC_Fixed / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.Stamps[2]     = T-TECHSUM.Stamps[2]     +
                                     ROUND(SUBFYL.LC_Stamps  / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.Tax[2]        = T-TECHSUM.Tax[2]        +
                                     ROUND(SUBFYL.LC_Tax     / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.TotalPrem[2]  = T-TECHSUM.TotalPrem[2]  +
                                 ROUND(SUBFYL.LC_Total / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.ComPayable[2] = T-TECHSUM.ComPayable[2] + 
                                     ROUND(LD_ComLC / CYRATES.Cur_Rate[LI_Work], LI_CCDec).
   ELSE
      ASSIGN 
           T-TECHSUM.NetIssued[2]  = T-TECHSUM.NetIssued[2]  + SUBFYL.FC_Net
           T-TECHSUM.Charges[2]    = T-TECHSUM.Charges[2]    + SUBFYL.FC_Charges
           T-TECHSUM.PolicyCost[2] = T-TECHSUM.PolicyCost[2] + SUBFYL.FC_Cost
           T-TECHSUM.FixedStps[2]  = T-TECHSUM.FixedStps[2]  + SUBFYL.FC_Fixed
           T-TECHSUM.Stamps[2]     = T-TECHSUM.Stamps[2]     + SUBFYL.FC_Stamps
           T-TECHSUM.Tax[2]        = T-TECHSUM.Tax[2]        + SUBFYL.FC_Tax
           T-TECHSUM.TotalPrem[2]  = T-TECHSUM.TotalPrem[2]  + SUBFYL.FC_Total
           T-TECHSUM.ComPayable[2] = T-TECHSUM.ComPayable[2] + 
                                     ROUND(LD_ComFC , LI_CCDec).
   
   FIND T-TECHSUM WHERE T-TECHSUM.Fiscal_Year = LC_Fiscal
                    AND T-TECHSUM.Sub_Month   = LI_Month
                    AND T-TECHSUM.Product     = SUBFYL.Product
                    AND T-TECHSUM.Sub_Type    = "1"
                    AND T-TECHSUM.Src_of_Bus  = "3" NO-ERROR.
   IF NOT AVAILABLE T-TECHSUM THEN DO:
      RUN CreateSumRec (SUBFYL.Product, "1", "3").
   END.
   ASSIGN  T-TECHSUM.NetIssued[1]  = T-TECHSUM.NetIssued[1]  + SUBFYL.LC_Net
           T-TECHSUM.Charges[1]    = T-TECHSUM.Charges[1]    + SUBFYL.LC_Charges 
           T-TECHSUM.PolicyCost[1] = T-TECHSUM.PolicyCost[1] + SUBFYL.LC_Cost 
           T-TECHSUM.FixedStps[1]  = T-TECHSUM.FixedStps[1]  + LC_Fixed 
           T-TECHSUM.Stamps[1]     = T-TECHSUM.Stamps[1]     + SUBFYL.LC_Stamps
           T-TECHSUM.Tax[1]        = T-TECHSUM.Tax[1]        + SUBFYL.LC_Tax
           T-TECHSUM.TotalPrem[1]  = T-TECHSUM.TotalPrem[1]  + SUBFYL.LC_Total
           T-TECHSUM.ComPayable[1] = T-TECHSUM.ComPayable[1] + 
                                     ROUND(LD_ComLC, LI_LCDec).
   IF SUBFYL.Cur_Code <> LC_CCCur THEN
      ASSIGN LI_Work             = DAY(SUBFYL.Issued)
           T-TECHSUM.NetIssued[2]  = T-TECHSUM.NetIssued[2]  + 
                                     ROUND(SUBFYL.LC_Net / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.Charges[2]    = T-TECHSUM.Charges[2]    + 
                                     ROUND(SUBFYL.LC_Charges / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.PolicyCost[2] = T-TECHSUM.PolicyCost[2] +
                                     ROUND(SUBFYL.LC_Cost / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.FixedStps[2]  = T-TECHSUM.FixedStps[2]  +
                                     ROUND(SUBFYL.LC_Fixed / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.Stamps[2]     = T-TECHSUM.Stamps[2]     +
                                     ROUND(SUBFYL.LC_Stamps  / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.Tax[2]        = T-TECHSUM.Tax[2]        +
                                     ROUND(SUBFYL.LC_Tax     / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.TotalPrem[2]  = T-TECHSUM.TotalPrem[2]  +
                                 ROUND(SUBFYL.LC_Total / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TECHSUM.ComPayable[2] = T-TECHSUM.ComPayable[2] + 
                                     ROUND(LD_ComLC / CYRATES.Cur_Rate[LI_Work], LI_CCDec).
   ELSE
      ASSIGN 
           T-TECHSUM.NetIssued[2]  = T-TECHSUM.NetIssued[2]  + SUBFYL.FC_Net
           T-TECHSUM.Charges[2]    = T-TECHSUM.Charges[2]    + SUBFYL.FC_Charges
           T-TECHSUM.PolicyCost[2] = T-TECHSUM.PolicyCost[2] + SUBFYL.FC_Cost
           T-TECHSUM.FixedStps[2]  = T-TECHSUM.FixedStps[2]  + SUBFYL.FC_Fixed
           T-TECHSUM.Stamps[2]     = T-TECHSUM.Stamps[2]     + SUBFYL.FC_Stamps
           T-TECHSUM.Tax[2]        = T-TECHSUM.Tax[2]        + SUBFYL.FC_Tax
           T-TECHSUM.TotalPrem[2]  = T-TECHSUM.TotalPrem[2]  + SUBFYL.FC_Total
           T-TECHSUM.ComPayable[2] = T-TECHSUM.ComPayable[2] + 
                                     ROUND(LD_ComFC, LI_CCDec).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateTECHSUM MAIN-FRAME 
PROCEDURE UpdateTECHSUM :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-TECHSUM NO-LOCK:
       CREATE TECHSUM.
       BUFFER-COPY T-TECHSUM
                TO   TECHSUM.
   END.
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
   IF SUBFYL.Src_of_Bus = "1" THEN DO:
      FIND PERSONS WHERE PERSONS.PIN = SUBFYL.PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         MESSAGE "Ceding Insurance Co. PIN:" SUBFYL.PIN "Not Found!"
            VIEW-AS ALERT-BOX ERROR.
         FOR EACH T-TOTALS:
             DELETE T-TOTALS.
         END.
         RETURN "ERROR".
      END.
      IF PERSONS.Nationality = LC_LocalNat THEN
         LC_Work = "2".     /* Accepted Bus. from Local R/I */
      ELSE 
         LC_Work = "3".     /* Accepted Bus. from Local R/I */
   END.
   ELSE DO:
      LC_Work = "1".        /* Direct Business */
   END.
   FIND T-TOTALS WHERE T-TOTALS.T-AccDest = SUBFYL.Acc_Dest
                   AND T-TOTALS.T-Product = SUBFYL.Product
                   AND T-TOTALS.T-Type    = LC_Work NO-ERROR.
   IF NOT AVAILABLE T-TOTALS THEN DO:
      RUN CreateTotals (SUBFYL.Acc_Dest, SUBFYL.Product, LC_Work).
   END.
   ASSIGN  T-TOTALS.Nbr        = T-TOTALS.Nbr + 1
           T-TOTALS.Net [1]    = T-TOTALS.Net [1]    + SUBFYL.LC_Net 
           T-TOTALS.Charges[1] = T-TOTALS.Charges[1] + SUBFYL.LC_Charges 
           T-TOTALS.Cost [1]   = T-TOTALS.Cost [1]   + SUBFYL.LC_Cost 
           T-TOTALS.Fixed [1]  = T-TOTALS.Fixed [1]  + SUBFYL.LC_Fixed 
           T-TOTALS.Stamps [1] = T-TOTALS.Stamps [1] + SUBFYL.LC_Stamps
           T-TOTALS.Tax [1]    = T-TOTALS.Tax [1]    + SUBFYL.LC_Tax
           T-TOTALS.Total [1]  = T-TOTALS.Total [1]  + SUBFYL.LC_Total.
   IF SUBFYL.Cur_Code <> LC_CCCur THEN
      ASSIGN LI_Work           = DAY(SUBFYL.Issued)
           T-TOTALS.Net [2]    = T-TOTALS.Net [2]    + 
                                 ROUND(SUBFYL.LC_Net / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Charges[2] = T-TOTALS.Charges[2] +  
                                 ROUND(SUBFYL.LC_Charges / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Cost [2]   = T-TOTALS.Cost [2]   + 
                                 ROUND(SUBFYL.LC_Cost / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Fixed [2]  = T-TOTALS.Fixed [2]  +
                                 ROUND(SUBFYL.LC_Fixed / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Stamps [2] = T-TOTALS.Stamps [2] + 
                                 ROUND(SUBFYL.LC_Stamps  / CYRATES.Cur_Rate[LI_Work], LI_CCDec) 
           T-TOTALS.Tax [2]    = T-TOTALS.Tax [2]    + 
                                 ROUND(SUBFYL.LC_Tax     / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Total [2]  = T-TOTALS.Total [2]  + 
                                 ROUND(SUBFYL.LC_Total / CYRATES.Cur_Rate[LI_Work], LI_CCDec).
   ELSE
      ASSIGN 
           T-TOTALS.Net [2]    = T-TOTALS.Net [2]    + SUBFYL.FC_Net
           T-TOTALS.Charges[2] = T-TOTALS.Charges[2] + SUBFYL.FC_Charges
           T-TOTALS.Cost [2]   = T-TOTALS.Cost [2]   + SUBFYL.FC_Cost
           T-TOTALS.Fixed [2]  = T-TOTALS.Fixed [2]  + SUBFYL.FC_Fixed
           T-TOTALS.Stamps [2] = T-TOTALS.Stamps [2] + SUBFYL.FC_Stamps
           T-TOTALS.Tax [2]    = T-TOTALS.Tax [2]    + SUBFYL.FC_Tax
           T-TOTALS.Total [2]  = T-TOTALS.Total [2]  + SUBFYL.FC_Total. 
   
   FIND T-TOTALS WHERE T-TOTALS.T-AccDest = SUBFYL.Acc_Dest
                   AND T-TOTALS.T-Product = SUBFYL.Product
                   AND T-TOTALS.T-Type    = "4" NO-ERROR.
   IF NOT AVAILABLE T-TOTALS THEN DO:
      RUN CreateTotals (SUBFYL.Acc_Dest, SUBFYL.Product, "4").
   END.
   ASSIGN  T-TOTALS.Nbr        = T-TOTALS.Nbr + 1
           T-TOTALS.Net [1]    = T-TOTALS.Net [1]    + SUBFYL.LC_Net 
           T-TOTALS.Charges[1] = T-TOTALS.Charges[1] + SUBFYL.LC_Charges 
           T-TOTALS.Cost [1]   = T-TOTALS.Cost [1]   + SUBFYL.LC_Cost 
           T-TOTALS.Fixed [1]  = T-TOTALS.Fixed [1]  + SUBFYL.LC_Fixed 
           T-TOTALS.Stamps [1] = T-TOTALS.Stamps [1] + SUBFYL.LC_Stamps
           T-TOTALS.Tax [1]    = T-TOTALS.Tax [1]    + SUBFYL.LC_Tax
           T-TOTALS.Total [1]  = T-TOTALS.Total [1]  + SUBFYL.LC_Total.
   IF SUBFYL.Cur_Code <> LC_CCCur THEN
      ASSIGN T-TOTALS.Net [2]    = T-TOTALS.Net [2]    + 
                                 ROUND(SUBFYL.LC_Net / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Charges[2] = T-TOTALS.Charges[2] +  
                                 ROUND(SUBFYL.LC_Charges / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Cost [2]   = T-TOTALS.Cost [2]   + 
                                 ROUND(SUBFYL.LC_Cost / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Fixed [2]  = T-TOTALS.Fixed [2]  +
                                 ROUND(SUBFYL.LC_Fixed / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Stamps [2] = T-TOTALS.Stamps [2] + 
                                 ROUND(SUBFYL.LC_Stamps / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Tax [2]    = T-TOTALS.Tax [2]    + 
                                 ROUND(SUBFYL.LC_Tax / CYRATES.Cur_Rate[LI_Work], LI_CCDec)
           T-TOTALS.Total [2]  = T-TOTALS.Total [2]  + 
                                 ROUND(SUBFYL.LC_Total / CYRATES.Cur_Rate[LI_Work], LI_CCDec).
   ELSE
      ASSIGN 
           T-TOTALS.Net [2]    = T-TOTALS.Net [2]    + SUBFYL.FC_Net
           T-TOTALS.Charges[2] = T-TOTALS.Charges[2] + SUBFYL.FC_Charges
           T-TOTALS.Cost [2]   = T-TOTALS.Cost [2]   + SUBFYL.FC_Cost
           T-TOTALS.Fixed [2]  = T-TOTALS.Fixed [2]  + SUBFYL.FC_Fixed
           T-TOTALS.Stamps [2] = T-TOTALS.Stamps [2] + SUBFYL.FC_Stamps
           T-TOTALS.Tax [2]    = T-TOTALS.Tax [2]    + SUBFYL.FC_Tax
           T-TOTALS.Total [2]  = T-TOTALS.Total [2]  + SUBFYL.FC_Total. 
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
DO WITH FRAME MAIN-FRAME:
   IF LD_FromDate > LD_CurrentMonth THEN DO:
      MESSAGE "You May Not Skip a Month!" SKIP(1)
              "Month to Process is:" SUBSTR(STRING(LD_CurrentMonth,"99/99/9999"),4) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ELSE DO:
      RUN CleanTempTables.
      IF LD_FromDate < LD_CurrentMonth THEN DO:
         LL_CreateOnly = no.
         FOR EACH T-TECHSUM:
             DELETE T-TECHSUM.
         END.
         FOR EACH T-TOTALS:
             DELETE T-TOTALS.
         END.
         IF /* GL_Develop AND */
            NOT CAN-FIND(FIRST TECHSUM WHERE TECHSUM.Fiscal_Year = STRING(LI_Year,"9999")
                            AND TECHSUM.Sub_Month   = LI_Month NO-LOCK) THEN DO:
            LL_CreateOnly = yes.
            RETURN "".
         END.
         FOR EACH TECHSUM WHERE TECHSUM.Fiscal_Year = STRING(LI_Year,"9999")
                            AND TECHSUM.Sub_Month   = LI_Month NO-LOCK:
             CREATE T-TECHSUM.
             BUFFER-COPY   TECHSUM
                      TO  T-TECHSUM.
         END.
         ENABLE {&LIST-2} Bn_Close
           WITH FRAME MAIN-FRAME.
         RETURN "OLD".
      END.
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

