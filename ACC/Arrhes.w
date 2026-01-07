&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-ARRHES NO-UNDO LIKE ARRHES
       FIELD ArrNotes AS CHAR FORMAT "X(50)"
       FIELD ArrCateg AS CHAR FORMAT "X(1)"
       INDEX BYSEQ ArrSeq.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\Arrhes.w
 Description: Down Payment on Proposals
*/
{incl\sysvar.i}

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE GL-CHECKS        "_GL-CASH"
&SCOPED-DEFINE GL-DOWN-PAYMENT  "ARRHES-POL"

&SCOPED-DEFINE MAX-STL-DISC     "MAX-STL-DISC"
&SCOPED-DEFINE BACK-DATED-LIMIT "CK-BACK-DATED"
&SCOPED-DEFINE POST-DATED-LIMIT "CK-POST-DATED"

&SCOPED-DEFINE CHECK-DISPLAY    LC_ChkNo    LC_DraweeName LC_Drawer LD_ChkDate  LI_Drawee LI_BankNo
&SCOPED-DEFINE CHECK-INPUT      LC_ChkNo   LD_ChkDate  LI_Drawee     LC_Drawer  LI_BankNo

&SCOPED-DEFINE ACC-DISPLAY      LI_AccPIN LI_AccSeq LC_AccountName LC_BankRef
&SCOPED-DEFINE ACC-INPUT        LI_AccPIN LI_AccSeq LC_BankRef

&SCOPED-DEFINE CKPAYM-DISPLAY   LC_ClearingName LI_BankNo LI_ClearSession
&SCOPED-DEFINE CKPAYM-INPUT     LI_BankNo

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PC_PAYER    AS CHAR          NO-UNDO.
&ELSE
 DEF VAR PC_PAYER     AS CHAR INIT ""              NO-UNDO.
 {incl\UIBisRun.i}
 GC_UserID = "Nabil".
&ENDIF


DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.

DEF VAR P_Action         AS CHAR INIT "View" NO-UNDO.
DEF VAR LC_StatusEnd     AS CHAR INIT "U"    NO-UNDO.
DEF VAR LC_LocalCurrency AS CHAR             NO-UNDO.
DEF VAR LC_CYCodesList   AS CHAR             NO-UNDO.
DEF VAR LC_CYDescList    AS CHAR             NO-UNDO.
DEF VAR LC_CYShrtList    AS CHAR             NO-UNDO.
DEF VAR LD_OPCYRate      AS DEC              NO-UNDO.
DEF VAR LI_OPRound       AS INT              NO-UNDO.
DEF VAR LC_URefCodes     AS CHAR             NO-UNDO.
DEF VAR LC_URefDesc      AS CHAR             NO-UNDO.
DEF VAR LC_URefTables    AS CHAR             NO-UNDO.
DEF VAR LC_URefTypes     AS CHAR             NO-UNDO.
DEF VAR MAIN-REC         AS RECID            NO-UNDO.
DEF VAR LC_OPCurCode     AS CHAR             NO-UNDO.
DEF VAR LI_Cur           AS INT              NO-UNDO.
DEF VAR LI_Doc_No        AS INT              NO-UNDO.

DEF VAR LC_CYCodes       AS CHAR EXTENT 99   NO-UNDO.
DEF VAR LD_CYRates       AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LI_RoundTo       AS INT  EXTENT 99   NO-UNDO.
DEF VAR LD_TotDPFC       AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LD_TotDPLC       AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LD_TotDPOC       AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LC_CashGLNo      AS CHAR             NO-UNDO.
DEF VAR LC_ChecksGLNo    AS CHAR             NO-UNDO.
DEF VAR LC_ArrhesGLNo    AS CHAR             NO-UNDO.
DEF VAR LC_OPCode        AS CHAR             NO-UNDO.
DEF VAR LI_BackDays      AS INT              NO-UNDO.
DEF VAR LI_PostDays      AS INT              NO-UNDO.
DEF VAR LC_CCurCode      AS CHAR             NO-UNDO.
DEF VAR LI_CCur          AS INT              NO-UNDO.
DEF VAR LI_DocDetail     AS INT              NO-UNDO.
DEF VAR LD_TotDBLC       AS DEC              NO-UNDO.
DEF VAR LD_TotCRLC       AS DEC              NO-UNDO.
DEF VAR LC_AccDest       AS CHAR             NO-UNDO.
DEF VAR LD_LCMaxDisc     AS DEC              NO-UNDO.
DEF VAR LD_OCMaxDisc     AS DEC              NO-UNDO.
DEF VAR LC_PrpCur        AS CHAR             NO-UNDO.
DEF VAR i                AS INT              NO-UNDO.
DEF VAR LD_LCRate        AS DEC              NO-UNDO.
DEF VAR LD_CCRate        AS DEC              NO-UNDO.
DEF VAR LL_ProposalFound AS LOG              NO-UNDO.
DEF VAR LL_Add           AS LOG              NO-UNDO.
DEF VAR LC_PropNoList    AS CHAR             NO-UNDO.
DEF VAR LI_PolSerNo      AS INT              NO-UNDO.
DEF VAR LC_Bills         AS CHAR             NO-UNDO.
DEF VAR LI_DraweeNo      AS INT              NO-UNDO.
DEF VAR LL_External      AS LOG              NO-UNDO.
DEF VAR LL_OnPerson      AS LOG              NO-UNDO.
DEF VAR LL_LNLCFLow      AS LOG              NO-UNDO.
DEF VAR LC_Mode AS CHAR NO-UNDO.

DEF TEMP-TABLE  UNPSOA            LIKE UNPSOA.

DEF BUFFER B-PERSONS FOR PERSONS.
DEF BUFFER B-POLCOM  FOR POLCOM.

{incl\RollBack.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ARRHES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW /* T-ARRHES.ArrSeq */ T-ARRHES.PIN T-ARRHES.FromName T-ARRHES.Product T-ARRHES.Proposal T-ARRHES.Policy_No T-ARRHES.Cur_Code Entry(Lookup(T-ARRHES.Cur_Code, LC_CYCodesList) + 1, ("," + LC_CYShrtList)) T-ARRHES.FC_Amount /*   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-ARRHES.PIN ~
T-ARRHES.FromName ~
T-ARRHES.Product ~
T-ARRHES.Proposal ~
T-ARRHES.Policy_No ~
T-ARRHES.Cur_Code ~
T-ARRHES.FC_Amount */   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-ARRHES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-ARRHES
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-ARRHES SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-ARRHES SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-ARRHES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-ARRHES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_CashList LD_Settlement CB_Mode ~
Bn_ListArrhes Bn_New Btn_Cancel MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS CB_CashList LD_Settlement LC_OPCYDes-2 ~
CB_Mode LC_OPCYDes LD_Total LD_Bal LC_Payer LC_PayerName LD_Today LC_DocNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 B_Save B_Cancel 
&Scoped-define List-6 LI_Payer LC_HolderName LC_Product LC_ProdDesc ~
LI_Proposal LI_Policy LC_Cur LD_DownPayment LC_PrpCYDes LC_ArrNotes 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Bills 
     LABEL "Foreign C/y Bills Details...":L 
     SIZE 33.6 BY 1.05 TOOLTIP "Enter Bill(s) Details"
     FONT 4.

DEFINE BUTTON Bn_Delete 
     LABEL "Delete" 
     SIZE 11 BY 1.14 TOOLTIP "Delete Selected Down Payment"
     FONT 4.

DEFINE BUTTON Bn_Edit 
     LABEL "Modify" 
     SIZE 11 BY 1.14 TOOLTIP "Delete Selected Down Payment"
     FONT 4.

DEFINE BUTTON Bn_ListArrhes 
     LABEL "Query on Down Payments" 
     SIZE 39.4 BY 1.14 TOOLTIP "Search in Down Payments file"
     FONT 4.

DEFINE BUTTON Bn_New 
     LABEL "Add Payment" 
     SIZE 16 BY 1.14 TOOLTIP "Add a New Down Payment"
     FONT 4.

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 13.4 BY 1.14 TOOLTIP "Cancel Whole Operation"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Save" 
     SIZE 13.4 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_Cancel 
     LABEL "Cancel" 
     SIZE 11 BY 1.14 TOOLTIP "Cancel"
     FONT 4.

DEFINE BUTTON B_Save 
     LABEL "Save" 
     SIZE 11 BY 1.14
     FONT 4.

DEFINE VARIABLE CB_CashList AS CHARACTER FORMAT "X(256)":U 
     LABEL "&C/Y" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 32.2 BY 1 TOOLTIP "Select Settlement Currency"
     BGCOLOR 14 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE CB_Mode AS CHARACTER FORMAT "X(256)":U INITIAL "1 - Cash" 
     LABEL "Mode" 
     VIEW-AS COMBO-BOX INNER-LINES 3
     LIST-ITEMS "1 - Cash","2 - Check","3 - In Account" 
     DROP-DOWN-LIST
     SIZE 26.4 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AccountName AS CHARACTER FORMAT "X(256)":U 
     LABEL "A/c Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ArrNotes AS CHARACTER FORMAT "X(50)" 
     LABEL "Notes" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_BankRef AS CHARACTER FORMAT "X(20)":U 
     LABEL "Bank Ref" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 37.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ChkNo AS CHARACTER FORMAT "X(20)" 
     LABEL "Check No" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_ClearingName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 37.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "XX":U 
     LABEL "Proposal C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_DocNo AS CHARACTER FORMAT "  X(256)":U 
     LABEL "Folio" 
      VIEW-AS TEXT 
     SIZE 19.6 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_DraweeName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 47.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Drawer AS CHARACTER FORMAT "X(30)" 
     LABEL "Drawer" 
     VIEW-AS FILL-IN 
     SIZE 60.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_Error AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05
     BGCOLOR 7 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_HolderName AS CHARACTER FORMAT "X(40)" 
     LABEL "Payer Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 50 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_OPCYDes AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1.05
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LC_OPCYDes-2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Payer AS CHARACTER FORMAT " X(256)":U 
     LABEL "Agent" 
      VIEW-AS TEXT 
     SIZE 9.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_PayerName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 56.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_PrpCYDes AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Bal AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Balance" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05 TOOLTIP "Operation's Balance"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_ChkDate AS DATE FORMAT "99/99/9999" 
     LABEL "Check date" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_DownPayment AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Down Payment" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Settlement AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
      VIEW-AS TEXT 
     SIZE 15 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Total AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Total so far" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_AccPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Bank A/c" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05 TOOLTIP "Bank a/c"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_AccSeq AS INTEGER FORMAT "99" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_BankNo AS INTEGER FORMAT ">>9" INITIAL 0 
     LABEL "Clearing" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_ClearSession AS INTEGER FORMAT ">>>,>>9" INITIAL 0 
     LABEL "Ss#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_Drawee AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "Drawn on" 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1.05 TOOLTIP "Drawee"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Payer AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Payer PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Policy AS INTEGER FORMAT ">>>>>>>>>":U INITIAL 0 
     LABEL "Policy No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Proposal AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Proposal no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE Check-Rect
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.2 BY 5.91.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 133.2 BY 6.52.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.2 BY 2.14.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.6 BY 2.91.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.6 BY 2.91.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-ARRHES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW SHARE-LOCK NO-WAIT DISPLAY
      /* T-ARRHES.ArrSeq COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 */
      T-ARRHES.PIN COLUMN-LABEL "Payer PIN" FORMAT ">>>>>>>>"
      T-ARRHES.FromName COLUMN-LABEL "Payer Name" FORMAT "X(54)" COLUMN-FONT 4
      T-ARRHES.Product
      T-ARRHES.Proposal COLUMN-LABEL "Proposal#" FORMAT ">>>>>>>>" COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      T-ARRHES.Policy_No COLUMN-LABEL "Policy No." FORMAT ">>>>>>>>"
      T-ARRHES.Cur_Code COLUMN-LABEL " C/Y" FORMAT "XX"
      Entry(Lookup(T-ARRHES.Cur_Code, LC_CYCodesList) + 1, ("," + LC_CYShrtList)) FORMAT "X(6)"
      T-ARRHES.FC_Amount COLUMN-LABEL "Amount in C/y" FORMAT ">>,>>>,>>>,>>9.99<"
/*  ENABLE
      T-ARRHES.PIN
      T-ARRHES.FromName
      T-ARRHES.Product
      T-ARRHES.Proposal
      T-ARRHES.Policy_No
      T-ARRHES.Cur_Code
      T-ARRHES.FC_Amount */
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 133.2 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     CB_CashList AT ROW 2.14 COL 8.2 COLON-ALIGNED HELP
          "Settlement Currency"
     LD_Settlement AT ROW 2.14 COL 52.2 COLON-ALIGNED HELP
          "Settlement Amount" DEBLANK  AUTO-RETURN 
     LC_OPCYDes-2 AT ROW 2.14 COL 75 COLON-ALIGNED NO-LABEL
     CB_Mode AT ROW 3.43 COL 14 COLON-ALIGNED
     Bn_Bills AT ROW 3.43 COL 42.8 HELP
          "Foreign Bills"
     LC_ChkNo AT ROW 4.57 COL 14.2 COLON-ALIGNED HELP
          "Enter Check No." DEBLANK  AUTO-RETURN 
     LD_ChkDate AT ROW 4.57 COL 60.4 COLON-ALIGNED HELP
          "Date of Check" DEBLANK  AUTO-RETURN 
     LI_Drawee AT ROW 5.67 COL 14.2 COLON-ALIGNED HELP
          "Enter Drawee Bank PIN" DEBLANK  AUTO-RETURN 
     LI_AccPIN AT ROW 5.67 COL 14.2 COLON-ALIGNED HELP
          "Enter Settlement Account PIN" AUTO-RETURN 
     LC_DraweeName AT ROW 5.67 COL 26.8 COLON-ALIGNED NO-LABEL
     LI_AccSeq AT ROW 5.67 COL 27.8 COLON-ALIGNED HELP
          "A/c Sequence no." NO-LABEL DEBLANK  AUTO-RETURN 
     Bn_ListArrhes AT ROW 6.52 COL 78.6
     Btn_OK AT ROW 6.52 COL 120
     LC_AccountName AT ROW 6.76 COL 4.8
     LC_Drawer AT ROW 6.76 COL 14.2 COLON-ALIGNED HELP
          "Enter Drawer Name" DEBLANK  AUTO-RETURN 
     Bn_New AT ROW 7.81 COL 78.6
     Bn_Edit AT ROW 7.81 COL 95.4
     Bn_Delete AT ROW 7.81 COL 107
     Btn_Cancel AT ROW 7.81 COL 120
     LI_BankNo AT ROW 7.86 COL 14.2 COLON-ALIGNED HELP
          "Clearing Bank (Central Bank#)" DEBLANK  AUTO-RETURN 
     LC_BankRef AT ROW 7.86 COL 14.2 COLON-ALIGNED
     LC_ClearingName AT ROW 7.86 COL 21.2 COLON-ALIGNED NO-LABEL
     LI_ClearSession AT ROW 7.86 COL 64.6 COLON-ALIGNED
     MAIN-BRW AT ROW 9.38 COL 1.2
     LI_Payer AT ROW 16.76 COL 16.2 COLON-ALIGNED HELP
          "Enter Payer PIN" DEBLANK  AUTO-RETURN 
     LC_HolderName AT ROW 16.76 COL 44.8 COLON-ALIGNED HELP
          "Enter Payer Name" DEBLANK  AUTO-RETURN 
     LC_Product AT ROW 17.95 COL 16.2 COLON-ALIGNED
     LC_ProdDesc AT ROW 17.95 COL 29.6 COLON-ALIGNED NO-LABEL
     LC_Error AT ROW 17.95 COL 109.6 COLON-ALIGNED NO-LABEL
     LI_Proposal AT ROW 19.14 COL 16.2 COLON-ALIGNED
     LI_Policy AT ROW 19.14 COL 44.8 COLON-ALIGNED
     LC_OPCYDes AT ROW 19.14 COL 109.6 COLON-ALIGNED NO-LABEL
     LC_Cur AT ROW 20.33 COL 16.2 COLON-ALIGNED
     LD_DownPayment AT ROW 20.33 COL 44.8 COLON-ALIGNED HELP
          "Settlement Amount" DEBLANK  AUTO-RETURN 
     LC_PrpCYDes AT ROW 20.33 COL 67.6 COLON-ALIGNED NO-LABEL
     LD_Total AT ROW 20.33 COL 109.6 COLON-ALIGNED HELP
          "Settlement Amount" DEBLANK  AUTO-RETURN 
     LD_Bal AT ROW 21.43 COL 109.6 COLON-ALIGNED HELP
          "Settlement Amount" DEBLANK  AUTO-RETURN 
     LC_ArrNotes AT ROW 21.52 COL 16.2 COLON-ALIGNED HELP
          "Enter Notes about Payment" DEBLANK  AUTO-RETURN 
     B_Save AT ROW 21.76 COL 73.8
     B_Cancel AT ROW 21.76 COL 85.4
     LC_Payer AT ROW 1.05 COL 8.2 COLON-ALIGNED
     LC_PayerName AT ROW 1.05 COL 18 COLON-ALIGNED NO-LABEL
     LD_Today AT ROW 1.19 COL 111.8 COLON-ALIGNED
     LC_DocNo AT ROW 2.38 COL 111.8 COLON-ALIGNED
     RECT-9 AT ROW 6.29 COL 118.8
     Check-Rect AT ROW 3.29 COL 1
     RECT-8 AT ROW 6.29 COL 77.8
     RECT-10 AT ROW 16.57 COL 1.2
     RECT-7 AT ROW 1.05 COL 87.8
     SPACE(1.19) SKIP(20.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Down Payment on Proposal(s)".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-ARRHES T "?" NO-UNDO ims ARRHES
      ADDITIONAL-FIELDS:
          FIELD ArrNotes AS CHAR FORMAT "X(50)"
          FIELD ArrCateg AS CHAR FORMAT "X(1)"
          INDEX BYSEQ ArrSeq
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LI_ClearSession MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Bills IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Bills:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_OK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE Check-Rect IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AccountName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LC_AccountName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ArrNotes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_ArrNotes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_BankRef IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_BankRef:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ChkNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ChkNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ClearingName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ClearingName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_Cur:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_DocNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DraweeName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_DraweeName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Drawer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Drawer:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Error IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Error:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_HolderName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_HolderName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_OPCYDes IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OPCYDes-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Payer IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PayerName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_ProdDesc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_Product:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PrpCYDes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_PrpCYDes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Bal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_ChkDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ChkDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_DownPayment IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_DownPayment:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Total IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_AccPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_AccPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_AccPIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_AccSeq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_AccSeq:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_AccSeq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_BankNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_BankNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_BankNo:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_ClearSession IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_ClearSession:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Drawee IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_Drawee:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_Drawee:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_Payer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LI_Payer:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_Payer:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_Policy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LI_Policy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Proposal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LI_Proposal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-ARRHES SHARE-LOCK.
     _END_FREEFORM
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Down Payment on Proposal(s) */
DO:
   IF B_Cancel:VISIBLE THEN DO:
      APPLY "CHOOSE" TO B_Cancel.
   END.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Down Payment on Proposal(s) */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Bills
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Bills MAIN-FRAME
ON CHOOSE OF Bn_Bills IN FRAME MAIN-FRAME /* Foreign C/y Bills Details... */
DO:
   DO WITH FRAME MAIN-FRAME:
      RUN util\InpChar.w ("Foreign Bill(s) nos",
                          "Enter Foreign Bill(s) Numbers",
                          "X(100)",
                          "Enter Foreign Bill(s) Nos you're Cashing",
                          INPUT-OUTPUT LC_Bills,
                          INPUT-OUTPUT LL_Work).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Delete MAIN-FRAME
ON CHOOSE OF Bn_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
  FIND T-ARRHES WHERE RECID(T-ARRHES) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  ASSIGN LC_Work = TRIM(STRING(T-ARRHES.Pol_SerNo,">>>>>>>>9"))
         LI_Work = LOOKUP(LC_Work, LC_PropNoList).
  IF LI_Work > 0 THEN DO:
     FIND POLCOM WHERE POLCOM.Pol_SerNo = T-ARRHES.Pol_SerNo 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF NOT AVAILABLE POLCOM THEN DO:
        FIND T-ARRHES WHERE RECID(T-ARRHES) = MAIN-REC NO-LOCK NO-ERROR.
        MESSAGE "Cannot Delete Record - It's Locked!" SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
        RETURN NO-APPLY.
     END.
     ASSIGN ENTRY(LI_Work,LC_PropNoList) = "".
     DELETE POLCOM.
  END.
  DELETE T-ARRHES.
  RUN OpenQuery.
  GET FIRST MAIN-BRW NO-LOCK.
  IF AVAILABLE T-ARRHES THEN DO:
     ASSIGN MAIN-REC = RECID(T-ARRHES).
     REPOSITION MAIN-BRW TO RECID MAIN-REC.
  END.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit MAIN-FRAME
ON CHOOSE OF Bn_Edit IN FRAME MAIN-FRAME /* Modify */
DO:
   LL_Add = no.
   RUN EditArrhes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ListArrhes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ListArrhes MAIN-FRAME
ON CHOOSE OF Bn_ListArrhes IN FRAME MAIN-FRAME /* Query on Down Payments */
DO:
   ASSIGN LC_Work = ?.
   RUN help\Arrhes.w (no, INPUT-OUTPUT LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_New
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_New MAIN-FRAME
ON CHOOSE OF Bn_New IN FRAME MAIN-FRAME /* Add Payment */
DO:
   IF LD_Settlement = 0 THEN DO:
      MESSAGE "Please Start by Defining the Total Down Payment!" SKIP(1)
         VIEW-aS ALERT-BOX INFORMATION.
      APPLY "ENTRY" TO LD_Settlement.
      RETURN.
   END.
   IF LC_Mode = "2" THEN DO:
      IF LC_ChkNo = "" OR
         LD_ChkDate = ? OR
         LC_Drawer = "" OR
         LI_BankNo = 0 OR
         LI_Drawee = 0 THEN DO:
         MESSAGE "Missing Check Information!" SKIP(1)
            VIEW-aS ALERT-BOX INFORMATION.
         APPLY "ENTRY" TO LC_ChkNo.
         RETURN.
      END.
   END.
   ELSE DO:
      IF LC_Mode = "3" THEN DO:
         IF LI_AccPIN  = 0  OR
            LI_AccSeq  = 0  OR 
            LC_BankRef = "" THEN DO:
            MESSAGE "Missing Bank A/c Information!" SKIP(1)
               VIEW-aS ALERT-BOX INFORMATION.
            APPLY "ENTRY" TO LI_AccPIN.
            RETURN.
         END.
      END.
   END.
   LL_Add = yes.
   RUN AddArrhes.
   RUN EditArrhes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   IF LC_PropNoList <> "" THEN DO:
      LL_Work = no.
      MESSAGE "Sure you want to Cancel the Whole Transaction?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      LC_Work = LC_PropNoList.
      DO i = 1 TO NUM-ENTRIES(LC_Work):
         ASSIGN LI_Work = INTEGER(ENTRY(i,LC_Work)).
         IF LI_Work > 0 THEN DO:
            FIND POLCOM WHERE POLCOM.Pol_SerNo = LI_Work 
                        EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE POLCOM THEN DO:
               MESSAGE "Cannot Delete Policy Record#" LI_Work
               VIEW-AS ALERT-BOX INFORMATION.
               RETURN NO-APPLY.
            END.
            ASSIGN ENTRY(i,LC_PropNoList) = "".
            DELETE POLCOM.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Save */
DO:
   RUN ValidateAll.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN SaveArrhes.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-FRAME
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   IF LL_Add THEN DO:
        FIND T-ARRHES WHERE RECID(T-ARRHES) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        DELETE T-ARRHES.
   END.
   RUN EnableBrowse.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   ASSIGN {&LIST-6}.
   RUN ValidateArrhes.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   FIND T-ARRHES WHERE RECID(T-ARRHES) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   ASSIGN T-ARRHES.PIN       = LI_Payer
          T-ARRHES.Cur_Code  = LC_Cur
          T-ARRHES.FC_Amount = LD_DownPayment
          T-ARRHES.FromName  = LC_HolderName
          T-ARRHES.Policy_No = LI_Policy
          T-ARRHES.Product   = LC_Product
          T-ARRHES.Proposal  = LI_Proposal
          T-ARRHES.Pol_SerNo = LI_PolSerNo
          T-ARRHES.ArrNotes  = LC_ArrNotes
          T-ARRHES.ARRCateg  = "" .
   IF LC_Product = "" AND LL_LNLCFLow THEN DO:
      ASSIGN LC_Work = "" 
             LL_work = FALSE  .
      RUN util\InpFill.w ("DP Category","Life/Non Life Down Payment ...",
                         ( "Down Payment Policy No is not mentioned," + CHR(10) +  
                           "Neither its Product Therefore you are required to enter Life/Non Life Share Percentages ... "  ),
                           INPUT-OUTPUT LC_Work, 
                           INPUT-OUTPUT LL_Work).
      IF LL_Work OR TRIM (LC_Work) = "" OR TRIM (LC_Work) = ? THEN DO:
         MESSAGE "You must enter Life/Non Life Share Percentages !!! "
            VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY .
      END.
      ASSIGN T-ARRHES.ARRCateg = LC_Work .
   END.
   FIND T-ARRHES WHERE RECID(T-ARRHES) = MAIN-REC NO-LOCK NO-ERROR.
   RUN EnableBrowse.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_CashList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_CashList MAIN-FRAME
ON VALUE-CHANGED OF CB_CashList IN FRAME MAIN-FRAME /* C/Y */
DO:
   ASSIGN CB_CashList
          LI_Work = CB_CashList:LOOKUP(CB_CashList)
          LC_OPCurCode = ENTRY(LI_Work, LC_CYCodesList)
          LC_OPCYDes   = ENTRY(LI_Work, LC_CYShrtList)
          LC_OPCYDes-2 = LC_OPCYDes.
   IF LC_OPCurCode = "01" THEN 
      ASSIGN LD_LCRate = 1.
   ELSE DO:
      RUN lib\GetCYRat.p (LD_Today, LC_OPCurCode, OUTPUT LD_LCRate).
   END.
   DISPLAY LC_OPCYDes LC_OPCYDes-2
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO CB_Mode.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Mode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Mode MAIN-FRAME
ON VALUE-CHANGED OF CB_Mode IN FRAME MAIN-FRAME /* Mode */
DO:
   DO WITH FRAME MAIN-FRAME:
      ASSIGN CB_Mode
             LC_Mode = SUBSTR(CB_Mode,1,1).
      IF LC_Mode = "1" THEN DO:        /* Cash */
         ASSIGN Bn_Bills:SENSITIVE = (LC_OPCurCode <> "01")
                Bn_Bills:VISIBLE   = (LC_OPCurCode <> "01").
      END.
      ELSE 
         ASSIGN Bn_Bills:VISIBLE = no.
      IF LC_Mode = "2" THEN DO:        /* Check */
         ASSIGN LC_Drawer         = LC_PayerName.
         HIDE    {&ACC-DISPLAY}.
         DISPLAY {&CHECK-DISPLAY} LC_DocNo {&CKPAYM-DISPLAY}.
         ENABLE  {&CHECK-INPUT}
                 {&CKPAYM-INPUT}.
         APPLY "ENTRY" TO LC_ChkNo.
      END.
      ELSE DO:
         IF LC_Mode = "3" THEN DO:     /* in A/c */
            ASSIGN LI_AccPIN:LABEL = "Bank PIN".
            HIDE    {&CHECK-DISPLAY} {&CKPAYM-DISPLAY}.
            DISPLAY {&ACC-DISPLAY} LC_DocNo.
            ENABLE  {&ACC-INPUT}.
            APPLY "ENTRY" TO LI_AccPIN.
         END.
         ELSE DO:                      /* Cash */
            HIDE    {&CHECK-DISPLAY}
                    {&ACC-DISPLAY}
                    {&CKPAYM-DISPLAY}.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ArrNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ArrNotes MAIN-FRAME
ON LEAVE OF LC_ArrNotes IN FRAME MAIN-FRAME /* Notes */
DO:
   ASSIGN {&SELF-NAME}
          {&SELF-NAME} = REPLACE({&SELF-NAME}, "|", " ")
          {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_BankRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_BankRef MAIN-FRAME
ON LEAVE OF LC_BankRef IN FRAME MAIN-FRAME /* Bank Ref */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ChkNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ChkNo MAIN-FRAME
ON LEAVE OF LC_ChkNo IN FRAME MAIN-FRAME /* Check No */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Cur MAIN-FRAME
ON HELP OF LC_Cur IN FRAME MAIN-FRAME /* Proposal C/Y */
DO:
  DEF VAR LC_RETURN         AS CHAR NO-UNDO.
  ASSIGN LC_RETURN = {&SELF-NAME}:SCREEN-VALUE.
  RUN help\Cur_Code.w (no, INPUT-OUTPUT LC_RETURN).
  IF LC_RETURN <> "" THEN DO:
     ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1, LC_RETURN)
            LC_PrpCYDes:SCREEN-VALUE  = ENTRY(2, LC_RETURN).
  END.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Cur MAIN-FRAME
ON LEAVE OF LC_Cur IN FRAME MAIN-FRAME /* Proposal C/Y */
DO:
  ASSIGN {&SELF-NAME}.
  FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_Cur NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN DO:
     ASSIGN LC_PrpCYDes:SCREEN-VALUE = "****".
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_PrpCYDes:SCREEN-VALUE = CURRENCY.Cur_Short.
  IF LC_PrpCur <> "" AND
     LC_PrpCur <> LC_Cur THEN DO:
     MESSAGE "Proposal has a Wrong C/y" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Drawer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Drawer MAIN-FRAME
ON LEAVE OF LC_Drawer IN FRAME MAIN-FRAME /* Drawer */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_HolderName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_HolderName MAIN-FRAME
ON LEAVE OF LC_HolderName IN FRAME MAIN-FRAME /* Payer Name */
DO:
   ASSIGN {&SELF-NAME}
          {&SELF-NAME} = REPLACE({&SELF-NAME}, "|", " ")
          {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-FRAME
ON HELP OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  DEF VAR LC_RETURN         AS CHAR NO-UNDO.
  ASSIGN LC_RETURN = {&SELF-NAME}:SCREEN-VALUE.
  RUN help\Product.w (no, INPUT-OUTPUT LC_RETURN).
  IF LC_RETURN <> "" THEN DO:
     ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1, LC_RETURN)
            LC_ProdDesc:SCREEN-VALUE  = ENTRY(2, LC_RETURN).
  END.
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-FRAME
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN {&SELF-NAME} = CAPS({&SELF-NAME}:SCREEN-VALUE).
  IF {&SELF-NAME} = "" THEN DO:
     IF LI_Payer = 0 THEN DO:
        MESSAGE "Missing Product Code!" SKIP(1)
                "Unless Down Payment is on Person, then" SKIP
                "Person has to have a PIN." SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
     END.
     ASSIGN LC_ProdDesc = "Down Payment on Person."
            LI_Proposal = 0
            LI_Policy = 0
            LL_OnPerson = yes.
     DISPLAY LC_ProdDesc LI_Proposal LI_Policy WITH FRAME MAIN-FRAME.
     DISABLE LI_Proposal LI_Policy WITH FRAME MAIN-FRAME.
     RETURN.
  END.
  ENABLE LI_Proposal LI_Policy WITH FRAME MAIN-FRAME.
  FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN DO:
     ASSIGN LC_ProdDesc:SCREEN-VALUE = "*** Invalid Product Code ***".
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}
         LC_ProdDesc = PRODUCT.Prod_Desc
         LC_ProdDesc:SCREEN-VALUE = LC_ProdDesc
         LL_External = (PRODUCT.Prod_Scod = "X")
         LL_OnPerson = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Bal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Bal MAIN-FRAME
ON END-ERROR OF LD_Bal IN FRAME MAIN-FRAME /* Balance */
DO:
   ASSIGN LD_Settlement = 0.
   DISPLAY LD_Settlement
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY"         TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Bal MAIN-FRAME
ON LEAVE OF LD_Bal IN FRAME MAIN-FRAME /* Balance */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 0 THEN DO:
      ASSIGN CB_Mode:SENSITIVE = yes.
      APPLY "VALUE-CHANGED" TO CB_Mode.
      APPLY "ENTRY" TO CB_Mode.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ChkDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ChkDate MAIN-FRAME
ON LEAVE OF LD_ChkDate IN FRAME MAIN-FRAME /* Check date */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      RUN SetError ("Invalid Date!").
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} <> ? THEN DO:
      IF {&SELF-NAME} < TODAY THEN DO:
         ASSIGN LI_WORK = TODAY - {&SELF-NAME}.
         IF LI_WORK > LI_BackDays THEN DO:
            RUN SetError ("Back Dated Check Prior to Acceptable Limit").
            RETURN NO-APPLY.
         END.
      END.
      ELSE DO:
         ASSIGN LI_WORK = {&SELF-NAME} - TODAY.
         IF LI_WORK > LI_PostDays THEN DO:
            RUN SetError ("Post-Dated Check Beyond Acceptable Limit").
            RETURN NO-APPLY.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_DownPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DownPayment MAIN-FRAME
ON END-ERROR OF LD_DownPayment IN FRAME MAIN-FRAME /* Down Payment */
DO:
   ASSIGN LD_Settlement = 0.
   DISPLAY LD_Settlement
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY"         TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DownPayment MAIN-FRAME
ON LEAVE OF LD_DownPayment IN FRAME MAIN-FRAME /* Down Payment */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Settlement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Settlement MAIN-FRAME
ON END-ERROR OF LD_Settlement IN FRAME MAIN-FRAME /* Amount */
DO:
   ASSIGN LD_Settlement = 0.
   DISPLAY LD_Settlement
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY"         TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Settlement MAIN-FRAME
ON LEAVE OF LD_Settlement IN FRAME MAIN-FRAME /* Amount */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 0 THEN DO:
      ASSIGN CB_Mode:SENSITIVE = yes.
      RUN OpenQuery.
      APPLY "VALUE-CHANGED" TO CB_Mode.
      APPLY "ENTRY" TO CB_Mode.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Total
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Total MAIN-FRAME
ON END-ERROR OF LD_Total IN FRAME MAIN-FRAME /* Total so far */
DO:
   ASSIGN LD_Settlement = 0.
   DISPLAY LD_Settlement
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY"         TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Total MAIN-FRAME
ON LEAVE OF LD_Total IN FRAME MAIN-FRAME /* Total so far */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 0 THEN DO:
      ASSIGN CB_Mode:SENSITIVE = yes.
      APPLY "VALUE-CHANGED" TO CB_Mode.
      APPLY "ENTRY" TO CB_Mode.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_AccPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccPIN MAIN-FRAME
ON HELP OF LI_AccPIN IN FRAME MAIN-FRAME /* Bank A/c */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_AccountName
   &SCOPED-DEFINE DISPLAY-MSG       no
   DEF VAR LC_RETURN AS CHAR        NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\BkCurAc.w(LC_OPCurCode, no, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LC_Work = ENTRY(1,LC_RETURN)
             SELF:SCREEN-VALUE = ENTRY(1,LC_WORK,"-")
             LI_AccSeq = INTEGER(ENTRY(2,LC_WORK,"-"))
             LI_AccSeq:SCREEN-VALUE = ENTRY(2,LC_WORK,"-").
      RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), 
                          {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
      ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   END.
   APPLY "ENTRY" TO SELF.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccPIN MAIN-FRAME
ON LEAVE OF LI_AccPIN IN FRAME MAIN-FRAME /* Bank A/c */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AccountName
  &SCOPED-DEFINE DISPLAY-MSG       no
  ASSIGN LI_AccPIN.
  IF LI_AccPIN = 0 THEN DO:
     ASSIGN LC_AccountName = "*** Missing Bank Account No ***".
     DISPLAY LC_AccountName
        WITH FRAME MAIN-FRAME.
     RETURN.
  END.

  {incl\PINLeave.i}
  
  FIND B-PERSONS WHERE B-PERSONS.PIN = LI_AccPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE B-PERSONS THEN DO:
     MESSAGE "Invalid Account PIN" SKIP(1)
             "Press F1 for Help"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF B-PERSONS.Gender <> "B" THEN DO:
     MESSAGE "You must Enter a Bank PIN No." SKIP(1)
             "        Press F1 for Help"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_AccSeq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccSeq MAIN-FRAME
ON HELP OF LI_AccSeq IN FRAME MAIN-FRAME
DO:
   DEF VAR LC_RETURN    AS CHAR    NO-UNDO.
   ASSIGN LC_RETURN  = ?.
   RUN help\PIN_Seq.w (LI_AccPIN, no, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LI_AccSeq:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             LC_AccountName:SCREEN-VALUE = ENTRY(2,LC_RETURN).
   END.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_AccSeq MAIN-FRAME
ON LEAVE OF LI_AccSeq IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_AccPIN
          {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      ASSIGN LC_AccountName = LC_AccountName + " ** Missing A/c# **".
      DISPLAY LC_AccountName
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      RUN lib\GetAcNam.p (LI_AccPIN, LI_AccSeq, no, OUTPUT LC_AccountName).
      DISPLAY LC_AccountName
         WITH FRAME MAIN-FRAME.
      IF RETURN-VALUE = "" THEN DO:
         FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_AccPIN
                         AND ACCOUNTS.PIN_Seq = LI_AccSeq NO-LOCK NO-ERROR.
         IF ACCOUNTS.Acc_Status    OR
            ACCOUNTS.Cur_Code <> LC_OPCurCode THEN DO:
            MESSAGE "Invalid Account!" SKIP
                    IF ACCOUNTS.Acc_Status THEN "- Account is Stopped" ELSE "" SKIP
                    IF ACCOUNTS.Cur_Code <> LC_OPCurCode
                       THEN "- A/c Currency must be " + LC_OPCYDes
                       ELSE ""
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_BankNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_BankNo MAIN-FRAME
ON HELP OF LI_BankNo IN FRAME MAIN-FRAME /* Clearing */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN LC_RETURN           = SELF:SCREEN-VALUE.
 
  RUN help\ClrBanks.w (LC_OPCurCode, no, INPUT-OUTPUT LC_RETURN).
  
   IF LC_RETURN <> "" AND
      LC_RETURN <> ? THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_WORK   = ENTRY(1,LC_RETURN)
             LI_BankNo = INTEGER(ENTRY(1,LC_WORK, "-")).
      DISPLAY LI_BankNo.
      APPLY "ENTRY" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_BankNo MAIN-FRAME
ON LEAVE OF LI_BankNo IN FRAME MAIN-FRAME /* Clearing */
DO:
   ASSIGN LI_BankNo.
   IF LI_BankNo = 0 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_ClearingName = "** Missing Clearing **".
      DISPLAY LC_ClearingName.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      FIND BANKS WHERE BANKS.BankNo = LI_BankNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE BANKS THEN DO:
         ASSIGN LC_ClearingName = "** Invalid Clearing **".
         DISPLAY LC_ClearingName.
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_ClearingName).
      DISPLAY LC_ClearingName.
      FIND FIRST BANKCLR WHERE BANKCLR.BankNo   = LI_BankNo
                           AND BANKCLR.Cur_Code = LC_OPCurCode
                           AND NOT BANKCLR.Stopped NO-LOCK NO-ERROR.
      IF NOT AVAILABLE BANKCLR OR
         AMBIGUOUS BANKCLR THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_ClearSession = BANKCLR.ClearSession.
      DISPLAY LI_ClearSession.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Drawee
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Drawee MAIN-FRAME
ON HELP OF LI_Drawee IN FRAME MAIN-FRAME /* Drawn on */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_DraweeName
   &SCOPED-DEFINE DISPLAY-MSG       no
   DEF VAR LC_RETURN AS CHAR        NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\CBanks.w (no, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LI_Drawee:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             LC_DraweeName:SCREEN-VALUE = ENTRY(2,LC_RETURN).
   END.
   APPLY "ENTRY" TO {&SELF-NAME}.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Drawee MAIN-FRAME
ON LEAVE OF LI_Drawee IN FRAME MAIN-FRAME /* Drawn on */
DO:
   ASSIGN LI_Drawee.
   IF LI_Drawee = 0 THEN DO:
      ASSIGN LC_DraweeName = "*** Missing Drawee Bank ***".
      DISPLAY LC_DraweeName
         WITH FRAME MAIN-FRAME.
      RETURN.
   END.
   FIND BANKS WHERE BANKS.BankNo = LI_Drawee NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKS THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN LI_DraweeNo = BANKS.PIN.     /* Save Bank PIN */
   FIND B-PERSONS WHERE B-PERSONS.PIN = LI_DraweeNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PERSONS THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   IF LENGTH(TRIM(B-PERSONS.FirstName)) > 34 THEN
      ASSIGN LC_DraweeName = B-PERSONS.Maiden.
   ELSE
      ASSIGN LC_DraweeName = B-PERSONS.FirstName.
   ASSIGN LC_DraweeName:SCREEN-VALUE = LC_DraweeName.
   IF B-PERSONS.Gender <> "B" THEN DO:
      MESSAGE "You must Enter a Bank PIN No." SKIP(1)
              "        Press F1 for Help"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Payer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Payer MAIN-FRAME
ON HELP OF LI_Payer IN FRAME MAIN-FRAME /* Payer PIN */
DO:
   DEF VAR LC_RETURN AS CHAR        NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\Persons.w(yes,"", INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             LC_HolderName = ENTRY(2,LC_RETURN).
   END.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Payer MAIN-FRAME
ON LEAVE OF LI_Payer IN FRAME MAIN-FRAME /* Payer PIN */
DO:
  ASSIGN LI_Payer.
  IF LI_Payer > 0 THEN DO:
     RUN lib\GetPName.p (LI_Payer, no, OUTPUT LC_HolderName).
     IF RETURN-VALUE = "ERROR" THEN DO:
        MESSAGE "Invalid PIN!" SKIP(1)
                "Press F1 for Help"
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
     ASSIGN LC_HolderName:SENSITIVE = no.
     DISPLAY LC_HolderName
        WITH FRAME MAIN-FRAME.
     RETURN.
  END.
  ASSIGN LC_HolderName:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Proposal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Proposal MAIN-FRAME
ON LEAVE OF LI_Proposal IN FRAME MAIN-FRAME /* Proposal no */
DO:
   ASSIGN LC_Product
          LI_Proposal
          LC_PrpCur = "".
   IF LI_Proposal > 0 THEN DO:
      FIND ARRHES WHERE ARRHES.Product  = LC_Product
                    AND ARRHES.Proposal = LI_Proposal NO-LOCK NO-ERROR.
      IF AVAILABLE ARRHES THEN 
         LC_PrpCur = ARRHES.Cur_Code.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Delete:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO Bn_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_New:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO Bn_New.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Edit:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO Bn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-ARRHES THEN DO:
      ASSIGN MAIN-REC = RECID(T-ARRHES)
             Bn_Delete:SENSITIVE = yes 
             Bn_Edit:SENSITIVE = yes
             Bn_New:SENSITIVE  = (LD_Bal > 0).
   END.
   ELSE DO:
      ASSIGN MAIN-REC = ?
             Bn_Delete:SENSITIVE = no
             Bn_Edit:SENSITIVE = no
             Bn_New:SENSITIVE  = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
ASSIGN LC_CCurCode = SYSENV.Budget_Cur
       LI_CCur     = INTEGER(SYSENV.Budget_Cur).

FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
IF NOT AVAILABLE STATIONS OR
   NOT STATIONS.CashStation OR
   (STATIONS.CashStation AND
    NOT CAN-DO(STATIONS.CashUsers, GC_UserID) AND
    STATIONS.CashCurList <> "") THEN DO:
   IF NOT GL_Develop THEN DO:
      MESSAGE "Operation Allowed Only from a Cash Station" SKIP
              "    Operated by an Authorized Cashier!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
ASSIGN LC_CashGLNo    = STATIONS.CashGL_No
       LC_ChecksGLNo  = STATIONS.ChecksGL_No
       LC_CYCodesList = ""
       LC_CYDescList  = ""
       LC_CYShrtList  = "".

FOR EACH CURRENCY NO-LOCK:
    ASSIGN LI_Work        = INTEGER(CURRENCY.Cur_Code)
           LC_CYCodes[LI_Work] = CURRENCY.Cur_Short
           LI_RoundTo[LI_Work] = CURRENCY.Nbr_Dec.
    RUN lib\GetCYRat.p (TODAY, CURRENCY.Cur_Code, OUTPUT LD_CYRates[LI_Work]).
END.

IF STATIONS.CashCurList = "*" THEN DO:
   FOR EACH CURRENCY NO-LOCK:
       ASSIGN LC_CYCodesList = LC_CYCodesList + "," + CURRENCY.Cur_Code
              LC_CYShrtList  = LC_CYShrtList  + "," + CURRENCY.Cur_Short
              LC_CYDescList  = LC_CYDescList  + "," + 
                               REPLACE(CURRENCY.Cur_Desc, ",", "").
   END.
END.
ELSE DO:
   DO LI_WORK = 1 TO NUM-ENTRIES(STATIONS.CashCurList):
      LC_Work = ENTRY(LI_Work,STATIONS.CashCurList).
      IF INDEX("*!", SUBSTR(LC_Work,1,1)) > 0 THEN NEXT.
      RUN lib\GetCYDes.p (LC_Work, no, OUTPUT LC_URefDesc).
      IF RETURN-VALUE = "" THEN
         ASSIGN LC_CYCodesList = LC_CYCodesList + "," + LC_Work
                LC_CYDescList  = LC_CYDescList  + "," + ENTRY(1, LC_URefDesc)
                LC_CYShrtList  = LC_CYShrtList  + "," + ENTRY(2, LC_URefDesc).
   END.
END.
ASSIGN LC_CYCodesList = SUBSTR(LC_CYCodesList, 2)
       LC_CYDescList  = SUBSTR(LC_CYDescList,  2)
       LC_CYShrtList  = SUBSTR(LC_CYShrtList,  2)
       CB_CashList:LIST-ITEMS = LC_CYDescList
       CB_CashList    = ENTRY(1, LC_CYDescList)
       LC_OPCurCode   = ENTRY(1, LC_CYCodesList)
       LC_OPCYDes     = ENTRY(1, LC_CYShrtList)
       LC_PropNoList  = "".

ASSIGN FRAME MAIN-FRAME:TITLE = "Down Payment/Proposals - Cash Station: " + GC_Station + " - " + 
                        STATIONS.CashName + " (" + GC_UserID + ")"
       LC_OPCurCode   = "01".

IF PC_Payer <> "" THEN DO:
   FIND AGENTS WHERE AGENTS.Agt_Code = PC_Payer NO-LOCK NO-ERROR.
   IF AVAILABLE AGENTS THEN DO:
      ASSIGN LC_Payer     = PC_Payer.
      RUN lib\GetPName.p (AGENTS.PIN, yes, OUTPUT LC_PayerName).
      IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   END.
END.

FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                     AND GLDOCHDR.Station_No  = INTEGER(GC_Station) 
                      NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
   ELSE LI_Doc_No = 1.
ASSIGN LC_DocNo = GC_Station + "/" + String(LI_Doc_No,"9999999")
       LD_Today = TODAY.

RUN lib\GetParam.p ("_SYSTEM.INI", {&BACK-DATED-LIMIT}, OUTPUT LC_WORK).
    ASSIGN LI_BackDays = INTEGER(LC_WORK).
RUN lib\GetParam.p ("_SYSTEM.INI", {&POST-DATED-LIMIT}, OUTPUT LC_WORK).
    ASSIGN LI_PostDays = INTEGER(LC_WORK).
RUN lib\GetParam.p ("_SYSTEM.INI", {&MAX-STL-DISC}, OUTPUT LC_WORK).
    ASSIGN LD_LCMaxDisc = DECIMAL(LC_WORK).
RUN lib\SysParam.p ("_SYSTEM.INI", "LNLCFLOW", OUTPUT LC_Work).
IF RETURN-VALUE <> "" THEN LL_LNLCFLow = NO.
ELSE LL_LNLCFLow = (LC_Work = "yes").


/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME
         OR CHOOSE OF Btn_OK     IN FRAME MAIN-FRAME.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddArrhes MAIN-FRAME 
PROCEDURE AddArrhes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND LAST T-ARRHES USE-INDEX BYSEQ NO-LOCK NO-ERROR.
   IF AVAILABLE T-ARRHES THEN 
      LI_Work = T-ARRHES.ArrSeq + 1.
   ELSE
      LI_Work = 1.
   CREATE T-ARRHES.
   ASSIGN T-ARRHES.Pol_SerNo = 0
          T-ARRHES.ArrSeq    = LI_Work
          T-ARRHES.Agt_Code  = PC_Payer
          T-ARRHES.CFDocNo   = 0
          T-ARRHES.CFYear    = INTEGER(GC_Fiscal)
          T-ARRHES.Cur_Code  = LC_OPCurCode
          T-ARRHES.FC_Amount = 0
          T-ARRHES.FromName  = ""
          T-ARRHES.PIN       = 0
          T-ARRHES.Policy_No = 0
          T-ARRHES.Product   = ""
          T-ARRHES.Proposal  = 0
          T-ARRHES.Status_Code = "U"
          T-ARRHES.ArrNotes  = "".
   ASSIGN MAIN-REC = RECID(T-ARRHES).
   FIND T-ARRHES WHERE RECID(T-ARRHES) = RECID(T-ARRHES) NO-LOCK NO-ERROR.
   RUN OpenQuery.
   REPOSITION MAIN-BRW TO RECID(MAIN-REC) NO-ERROR.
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
DEF INPUT PARAMETER    XL_Third_Party    AS LOG    NO-UNDO.
DEF INPUT PARAMETER    XI_PIN            AS INT    NO-UNDO.
DEF INPUT PARAMETER    XI_PIN_Seq        AS INT    NO-UNDO.
DEF INPUT PARAMETER    XC_GL_No          AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XC_Libelle        AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XC_Cur_Code       AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XFC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XLC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XOC_Amount        AS DEC    NO-UNDO.

DEF VAR LD_CCAmount    AS DEC     NO-UNDO.

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":

   /* Compute Control C/Y Amount */
   IF LC_CCurCode = LC_OPCurCode THEN
      ASSIGN LD_CCAmount = (IF XFC_Amount < 0 THEN - XOC_Amount ELSE XOC_Amount).
   ELSE
      IF LC_CCurCode = XC_Cur_Code THEN 
         ASSIGN LD_CCAmount = XFC_Amount.
      ELSE
         ASSIGN LD_CCAmount = ROUND(XLC_Amount / LD_CYRates[LI_CCur],
                                    LI_RoundTo[LI_CCur]).

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GC_Fiscal
          GLDOCDET.Station_No  = INTEGER(GC_Station)
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Doc_Date    = TODAY
          GLDOCDET.Third_Party = XL_Third_Party
          GLDOCDET.PIN         = XI_PIN
          GLDOCDET.PIN_Seq     = XI_PIN_Seq
          GLDOCDET.GL_No       = XC_GL_No
          GLDOCDET.Cur_Code    = XC_Cur_Code
          GLDOCDET.Doc_Libelle = XC_Libelle
          GLDOCDET.Org_Cur     = LC_OPCurCode
          GLDOCDET.OC_Amount   = XOC_Amount
          GLDOCDET.FC_Amount   = XFC_Amount
          GLDOCDET.LC_Amount   = XLC_Amount
          GLDOCDET.CC_Amount   = LD_CCAmount
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".
   IF XLC_Amount < 0 THEN
      ASSIGN LD_TotDBLC = LD_TotDBLC - XLC_Amount.
   ELSE
      ASSIGN LD_TotCRLC = LD_TotCRLC + XLC_Amount.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateProposal MAIN-FRAME 
PROCEDURE CreateProposal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
LL_Work = no.
CREATE-PRP:
DO WITH FRAME MAIN-FRAME
   ON ERROR UNDO CREATE-PRP, RETURN "ERROR"
   ON STOP  UNDO CREATE-PRP, RETURN "ERROR"
   ON QUIT  UNDO CREATE-PRP, RETURN "ERROR":
   IF LI_Proposal = 0 THEN DO:
      LL_Work = yes.
      FIND LAST POLCOM WHERE POLCOM.Rec_Type  = "0"
                         AND POLCOM.Product   = LC_Product
                         AND POLCOM.Policy_No < 90000000
                         AND POLCOM.Policy_No > 80000000 NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         IF LOCKED POLCOM THEN DO:
            MESSAGE "Resource Not Available to Generate Proposal# for:" LC_Product SKIP
                    "Please, wait a few seconds then Retry."
               VIEW-AS ALERT-BOX WARNING.
            UNDO CREATE-PRP, RETURN "ERROR".
         END.
         ASSIGN LI_Proposal = 80000001.
      END.
      ELSE DO:
         ASSIGN LI_Proposal = (IF POLCOM.Policy_No > 80000000
                                  THEN POLCOM.Policy_No + 1
                                  ELSE 80000001).
      END.
   END.
   
   /*** OLD CODE - REPLACED BY BLOCK GET-POLSERNO.
   FIND LAST B-POLCOM USE-INDEX POLSERNO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      /* IF LOCKED B-POLCOM THEN DO:
         MESSAGE "Resource Not Available to Generate Proposal s/n." SKIP
                  "Please, wait a few seconds and Retry"
            VIEW-AS ALERT-BOX WARNING.
         UNDO CREATE-PRP, RETURN "ERROR".
      END. */
      ASSIGN LI_PolSerNo = 1.
   END.
   ELSE 
      ASSIGN LI_PolSerNo = B-POLCOM.Pol_SerNo + 1.
   *** END OF OLD CODE ***/
   
   CREATE POLCOM.
   
   GET-POLSERNO:
   REPEAT:
      FIND LAST B-POLCOM USE-INDEX POLSERNO NO-LOCK NO-ERROR.
      ASSIGN LI_PolSerNo = B-POLCOM.Pol_SerNo + 1.
      ASSIGN POLCOM.Pol_SerNo  = LI_PolSerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND
         LI_PolSerNo > 0 THEN LEAVE GET-POLSERNO.
   END.
   
   ASSIGN POLCOM.Rec_Type   = "0"
          POLCOM.Product    = LC_Product
          POLCOM.Policy_No  = (IF LI_Policy > 0 THEN LI_Policy ELSE LI_Proposal)
          POLCOM.Proposal   = LI_Proposal
          POLCOM.PolicyName = LC_HolderName
          POLCOM.PIN        = (IF LI_Payer > 0 THEN LI_Payer ELSE 0)
          POLCOM.Cur_Code   = LC_Cur
          POLCOM.Agt_Code   = PC_Payer
          POLCOM.Str_No     = PRODUCT.Prod_Str
          POLCOM.Nbr_Risks  = 1
          POLCOM.Agency     = INTEGER(GC_Agency)
          POLCOM.OtherData  = STRING(TODAY,"99/99/9999") + "," +
                              STRING(TIME,"HH:MM") + "," +
                              GC_Agency + "," +
                              TRIM(STRING(GI_UserNo)) + "," +
                              ",,,,,"
          LC_PropNoList     = LC_PropNoList + "," + TRIM(STRING(LI_PolSerNo, ">>>>>>>>9")).
   RELEASE POLCOM.
   RELEASE B-POLCOM.
END.
IF LL_Work THEN DO:
   MESSAGE "PLEASE, WRITE DOWN THE FOLLOWING NO ON THE PROPOSAL" SKIP(1)
           "        PROPOSAL NO:" LC_Product "/" LI_Proposal     SKIP(1)
           "IT'S VERY IMPORTANT TO USE THE ABOVE PROPOSAL NO" SKIP
           "ANYTIME YOU REFERENCE THIS PROPOSAL FROM NOW ON." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "IMPORTANT - Please Read Carefully". 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpData MAIN-FRAME 
PROCEDURE DumpData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OUTPUT TO VALUE(GC_Dir + "AcDoc.prn") PAGED PAGE-SIZE 88 APPEND.
   PAGE.
   DISPLAY "UNPAID RECORD:" SKIP(1) WITH FRAME XX1 NO-LABELS STREAM-IO.
   DISPLAY UNPAID EXCEPT unpaid.basdata WITH FRAME UNP-FRAME 1 COL STREAM-IO.
   PAGE.
   DISPLAY "ARRHES RECORD:" SKIP(1) WITH FRAME XX2 NO-LABELS STREAM-IO.
   DISPLAY ARRHES WITH FRAME ARH-FRAME 1 COL STREAM-IO.
   PAGE.
   DISPLAY "CFLOWTRN RECORD:" SKIP(1) WITH FRAME XX3 NO-LABELS STREAM-IO.
   DISPLAY CFLOWTRN WITH FRAME TRN-FRAME 1 COL STREAM-IO.
   PAGE.
   DISPLAY "CFLOWDET RECORD:" SKIP(1) WITH FRAME XX4 NO-LABELS STREAM-IO.
   DISPLAY CFLOWDET WITH FRAME DET-FRAME 1 COL STREAM-IO.
   PAGE.
   DISPLAY "CFLOWSTL RECORDs:" SKIP(1) WITH FRAME XX5 NO-LABELS STREAM-IO.
   FOR EACH CFLOWSTL OF CFLOWTRN NO-LOCK:
       DISPLAY CFLOWSTL WITH FRAME STL-FRAME 1 COL STREAM-IO.
   END.
   OUTPUT TO CLOSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditArrhes MAIN-FRAME 
PROCEDURE EditArrhes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Mode = "2" THEN 
      DISABLE {&CHECK-INPUT} WITH FRAME MAIN-FRAME.
   ELSE
      IF LC_Mode = "3" THEN 
         HIDE {&CKPAYM-INPUT} IN FRAME MAIN-FRAME.
   ASSIGN LI_Payer = T-ARRHES.PIN
          LC_Cur   = T-ARRHES.Cur_Code
          LD_DownPayment = T-ARRHES.FC_Amount
          LC_HolderName  = T-ARRHES.FromName
          LI_Policy      = T-ARRHES.Policy_No
          LC_Product     = T-ARRHES.Product
          LI_Proposal    = T-ARRHES.Proposal
          LC_ArrNotes    = T-ARRHES.ArrNotes.
          LC_PrpCYDes    = LC_CYCodes[INTEGER(LC_Cur)].
   IF LC_Product <> "" THEN
      RUN lib\GetProd.p (LC_Product, no, OUTPUT LC_ProdDesc).
   IF LI_Payer > 0 THEN
      RUN lib\GetPName.p (LI_Payer, no, OUTPUT LC_HolderName).
   DISPLAY {&LIST-6} {&LIST-5}
      WITH FRAME MAIN-FRAME.
   ENABLE {&LIST-6} {&LIST-5}
      WITH FRAME MAIN-FRAME.
   DISABLE MAIN-BRW  Bn_Delete Bn_Edit Bn_New Btn_OK
           CB_CashList LC_Mode LD_Settlement
           LC_PrpCYDes LC_ProdDesc LI_BankNo LC_bankref
           LC_HolderName WHEN LI_Payer > 0
      WITH FRAME MAIN-FRAME.
   IF NOT LL_Add THEN DO:
      DISABLE LI_Payer LC_HolderName LC_Product LI_Proposal LI_Policy LC_Cur.
      APPLY "ENTRY" TO LC_ArrNotes.
   END.
   ELSE DO:
      APPLY "ENTRY" TO LI_Payer.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableBrowse MAIN-FRAME 
PROCEDURE EnableBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   HIDE {&LIST-6} {&LIST-5}
     IN FRAME MAIN-FRAME.
   IF LC_Mode = "2" THEN 
      ENABLE {&CHECK-INPUT} WITH FRAME MAIN-FRAME.
   ELSE
      IF LC_Mode = "3" THEN 
         ENABLE {&ACC-INPUT} WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
   ENABLE MAIN-BRW Btn_Cancel Bn_New
          CB_CashList LC_Mode LD_Settlement
      WITH FRAME MAIN-FRAME.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.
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
  DISPLAY CB_CashList LD_Settlement LC_OPCYDes-2 CB_Mode LC_OPCYDes LD_Total 
          LD_Bal LC_Payer LC_PayerName LD_Today LC_DocNo 
      WITH FRAME MAIN-FRAME.
  ENABLE CB_CashList LD_Settlement CB_Mode Bn_ListArrhes Bn_New Btn_Cancel 
         MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_CYRate       AS DEC    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_Total = 0.
   FOR EACH T-ARRHES NO-LOCK:
       IF T-ARRHES.Cur_Code = LC_OPCurCode THEN
          LD_Total = LD_Total + T-ARRHES.FC_Amount.
       ELSE DO:
          RUN lib\GetCYRat.p (LD_Today, T-ARRHES.Cur_Code, OUTPUT LD_CYRate).
          IF LC_OPCurCode = "01" THEN
             ASSIGN LD_Total = LD_Total + 
                               ROUND(T-ARRHES.FC_Amount * LD_CYRate, LI_RoundTo[1]).
          ELSE DO:
             ASSIGN LD_Total = LD_Total + 
                               ROUND(T-ARRHES.FC_Amount * LD_CYRate / LD_LCRate, LI_RoundTo[INTEGER(LC_OPCurCode)]).
          END.
       END.
   END.
   ASSIGN LD_Bal = LD_Settlement - LD_Total
          LC_Error = (IF LD_Bal < 0 THEN "*** ERROR ***" ELSE "")
          Btn_OK:SENSITIVE = (LD_Bal = 0 AND LD_Total > 0)
          LC_ERROR:VISIBLE = (LD_Bal < 0).

   DISPLAY LD_Total
           LD_Bal
           LC_Error  WHEN LD_Bal < 0
      WITH FRAME MAIN-FRAME.
   OPEN QUERY MAIN-BRW
          FOR EACH T-ARRHES SHARE-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveArrhes MAIN-FRAME 
PROCEDURE SaveArrhes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_CYRate       AS DEC      NO-UNDO.
DEF VAR LD_OPRate       AS DEC      NO-UNDO.
DEF VAR LD_AmtLC        AS DEC      NO-UNDO.
DEF VAR LD_AmtOC        AS DEC      NO-UNDO.
DEF VAR LD_TotalLC      AS DEC      NO-UNDO.
DEF VAR LD_TotalCC      AS DEC      NO-UNDO.
DEF VAR LD_TotalOC      AS DEC      NO-UNDO.
DEF VAR LD_Diff         AS DEC      NO-UNDO.
DEF VAR LC_Libelle      AS CHAR     NO-UNDO.
DEF VAR LR_HdrRecID     AS RECID    NO-UNDO.
DEF VAR LC_Collector    AS CHAR     NO-UNDO.
DEF VAR LD_Balance      AS DEC      NO-UNDO.
DEF VAR LI_PIN          AS INT      NO-UNDO.
DEF VAR LI_ArrSerNo     AS INT      NO-UNDO.

DEF BUFFER B-AGENTS     FOR AGENTS.
DEF BUFFER B-UNPAID     FOR UNPAID.

ASSIGN LD_CCRate  = LD_CYRates[INTEGER(LC_CCurCode)]
       LD_OPRate  = LD_CYRates[INTEGER(LC_OPCurCode)]
       LD_TotDPFC = 0
       LD_TotDPLC = 0
       LD_TotDPOC = 0.

STL-COMMIT:
DO TRANSACTION
   ON ERROR  UNDO STL-COMMIT, RETURN "ERROR"
   ON STOP   UNDO STL-COMMIT, RETURN "ERROR"
   ON QUIT   UNDO STL-COMMIT, RETURN "ERROR"
   ON ENDKEY UNDO STL-COMMIT, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND LAST B-UNPAID WHERE B-UNPAID.ReferCode = "PAR#"
                        AND B-UNPAID.Serial > 900000000 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-UNPAID THEN
      LI_ArrSerNo = 900000000.
   ELSE
      LI_ArrSerNo = B-UNPAID.Serial.
   FOR EACH T-ARRHES:
       IF T-ARRHES.Pol_SerNo = 0 THEN DO:
          ASSIGN LI_ArrSerNo = LI_ArrSerNo + 1
                 T-ARRHES.Pol_SerNo = LI_ArrSerNo.
       END.
   END.

   ASSIGN LI_Work    = 0
          LD_TotalLC = 0
          LD_TotalOC = 0
          LI_PIN     = 0.
   FOR EACH T-ARRHES NO-LOCK
       ON ERROR  UNDO STL-COMMIT, RETURN "ERROR"
       ON STOP   UNDO STL-COMMIT, RETURN "ERROR"
       ON QUIT   UNDO STL-COMMIT, RETURN "ERROR"
       ON ENDKEY UNDO STL-COMMIT, RETURN "ERROR":
       ASSIGN LD_CYRate = LD_CYRates[INTEGER(T-ARRHES.Cur_Code)]
              LC_Libelle = LC_Libelle + chr(13) + chr(10) +
                           "Proposal " + T-ARRHES.Product + "/" + TRIM(STRING(T-ARRHES.Proposal,">>>>>>>>9")) +
                               " (" + LC_CYCodes[INTEGER(T-ARRHES.Cur_Code)] + " " +
                                     TRIM(STRING(T-ARRHES.FC_Amount,">>>,>>>,>>9.99<")) + ") - " +
                               T-ARRHES.FromName + 
                               (IF T-ARRHES.PIN > 0 THEN ("(PIN:" + TRIM(STRING(T-ARRHES.PIN,">>>>>>>9")) + ")") ELSE "").
       IF T-ARRHES.Cur_Code = LC_OPCurCode THEN
          ASSIGN LD_AmtOC = T-ARRHES.FC_Amount
                 LD_AmtLC = ROUND(LD_AmtOC * LD_CYRate, LI_RoundTo[1]).
       ELSE DO:
         IF T-ARRHES.Cur_Code = "01" THEN
            ASSIGN LD_AmtLC = T-ARRHES.FC_Amount
                   LD_AmtOC = ROUND(T-ARRHES.FC_Amount / LD_OPRate, LI_RoundTo[INTEGER(LC_OPCurCode)]).
         ELSE DO:
            ASSIGN LD_AmtLC = ROUND(T-ARRHES.FC_Amount * LD_CYRate, LI_RoundTo[1])
                   LD_AmtOC = ROUND(LD_AmtLC / LD_OPRate, LI_RoundTo[INTEGER(LC_OPCurCode)]).
         END.
       END.
       ASSIGN i = INTEGER(T-ARRHES.Cur_Code)
              LD_TotDPFC [i] = LD_TotDPFC [i] + T-ARRHES.FC_Amount
              LD_TotDPLC [i] = LD_TotDPLC [i] + LD_AmtLC
              LD_TotDPOC [i] = LD_TotDPOC [i] + LD_AmtOC.
              
       CREATE CFLOWSTL.
       ASSIGN LI_Work            = LI_Work + 1
              CFLOWSTL.CFYear    = INTEGER(GC_Fiscal)
              CFLOWSTL.CFDocNo   = (INTEGER(GC_Station) * 10000000) + LI_Doc_No
              CFLOWSTL.ReferCode = "PAR#"
              CFLOWSTL.SerialNo  = T-ARRHES.Pol_SerNo
              CFLOWSTL.Cur_Code  = LC_OPCurCode
              CFLOWSTL.OCPaid    = LD_AmtOC
              CFLOWSTL.FCPaid    = T-ARRHES.FC_Amount
              CFLOWSTL.LCPaid    = LD_AmtLC
              LD_TotalLC         = LD_TotalLC + LD_AmtLC
              LD_TotalOC         = LD_TotalOC + LD_AmtOC.
      /* MESSAGE "Amt/LC:" LD_AmtLC SKIP
              "Tot/LC:" LD_TotalLC SKIP
              "Amt/OC:" LD_AmtOC SKIP
              "Tot/OC:" LD_TotalOC SKIP(1)
              "Settlm:" LD_Settlement. */
       CREATE ARRHES.
       BUFFER-COPY T-ARRHES EXCEPT ArrNotes
                TO ARRHES
            ASSIGN ARRHES.CFYear  = CFLOWSTL.CFYear
                   ARRHES.CFDocNo = CFLOWSTL.CFDocNo
                   ARRHES.Status_Code = "U"
                   ARRHES.Agt_Code = PC_Payer
                   ARRHES.FromName = ARRHES.FromName + "|" + T-ARRHES.ArrNotes.
       FIND UNPAID WHERE UNPAID.ReferCode = "PAR#"
                     AND UNPAID.ReferNo   = T-ARRHES.Pol_SerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE UNPAID THEN DO:
          IF LOCKED UNPAID THEN DO:
             MESSAGE "Unpaid Record Locked, Cannot Proceed!" SKIP
                     "Please, Try sometimes later"
                VIEW-AS ALERT-BOX ERROR.
             UNDO STL-COMMIT, RETURN "UNPAID-LOCK".
          END.

          CREATE UNPAID.
          ASSIGN UNPAID.ReferCode     = "PAR#"
                 UNPAID.ReferNo       = T-ARRHES.Pol_SerNo
                 UNPAID.Product       = T-ARRHES.Product
                 UNPAID.SerialNo      = T-ARRHES.Pol_SerNo
                 UNPAID.Policy_No     = T-ARRHES.Policy_No
                 UNPAID.Agt_Code      = PC_Payer
                 UNPAID.CollectorCode = ""
                 UNPAID.Col_Code      = ""
                 UNPAID.Cur_Code      = T-ARRHES.Cur_Code
                 UNPAID.DueDate       = TODAY
                 UNPAID.PIN           = T-ARRHES.PIN
                 UNPAID.PINSeq        = 0
                 UNPAID.AddDiscountFC = 0
                 UNPAID.AddDiscountLC = 0
                 UNPAID.DiffXchng     = 0
                 UNPAID.Discount      = 0
                 UNPAID.Prm_Status    = "U"
                 UNPAID.TotalFC       = 0
                 UNPAID.TotalLC       = 0   
                 Unpaid.OtherData     = T-ARRHES.ARRCateg  .
       END.
       
       ASSIGN LI_PIN = (IF LI_PIN = 0 THEN UNPAID.PIN ELSE LI_PIN).

       ASSIGN UNPAID.TotalFC       = UNPAID.TotalFC - T-ARRHES.FC_Amount
              UNPAID.TotalLC       = UNPAID.TotalLC - LD_AmtLC
              Unpaid.OtherData     = T-ARRHES.ARRCateg  .
        IF LC_Mode = "2" THEN
           ASSIGN UNPAID.UnclearedFC   = UNPAID.UnclearedFC + T-ARRHES.FC_Amount
                  UNPAID.UnclearedLC   = UNPAID.UnclearedLC + LD_AmtLC.
        ASSIGN LD_Balance = UNPAID.TotalFC - (UNPAID.PaidFC - UNPAID.UnclearedFC).
        IF UNPAID.UnclearedFC <> 0
           THEN UNPAID.Prm_Status = "W".
           ELSE UNPAID.Prm_Status = (IF LD_Balance = 0 THEN "P" ELSE "U").
                  
        FIND POLCOM WHERE POLCOM.Pol_SerNo = T-ARRHES.Pol_SerNo NO-LOCK NO-ERROR.
        IF AVAILABLE POLCOM THEN DO:
           ASSIGN LC_Collector = (IF POLCOM.Col_Code = ""
                                     THEN (IF POLCOM.Agt_Code <> "" 
                                              THEN ("%" + POLCOM.Agt_Code)
                                              ELSE "")
                                     ELSE POLCOM.Col_Code)
                  /* UNPAID.PIN      = LI_Payer
                  UNPAID.PINSeq   = POLCOM.Acc_PIN_Seq */
                  UNPAID.Agt_Code = POLCOM.Agt_Code
                  UNPAID.CollectorCode = LC_Collector
                  UNPAID.Col_Code = POLCOM.Col_Code.
        END.
   END.
   ASSIGN LC_Libelle = (IF PC_Payer <> "" 
                           THEN ("Agent: " + PC_Payer + " - " + LC_PayerName + " Paying for:" + chr(13) + chr(10))
                           ELSE (IF LC_Mode = "3" 
                                    THEN ("In Bank a/c: " + TRIM(STRING(LI_AccPIN,">>>>>>>9")) + "-" + STRING(LI_AccSeq,"99") + 
                                          ": " + LC_AccountName + "Ref: " + LC_BankRef + chr(13) + chr(10)) 
                                    ELSE "")) +
                       SUBSTR(LC_Libelle,3).

   IF LD_Settlement <> LD_TotalOC THEN DO:
      LD_Diff = LD_Settlement - LD_TotalOC.
      IF ABSOLUTE(LD_Diff) > 1 THEN DO:
         MESSAGE "Unacceptable Difference of:" LD_Diff SKIP
            VIEW-AS ALERT-BOX ERROR.
         UNDO STL-COMMIT, RETURN "DIFF-GT-1".
      END.
      ASSIGN CFLOWSTL.OCPaid = CFLOWSTL.OCPaid + LD_Diff.
   END.
   
   CREATE CFLOWTRN.
   ASSIGN CFLOWTRN.CFYear      = INTEGER(GC_Fiscal)
          CFLOWTRN.CFDocNo     = (INTEGER(GC_Station) * 10000000) + LI_Doc_No
          CFLOWTRN.CFDate      = TODAY
          CFLOWTRN.CFType      = "I"
          CFLOWTRN.CFMode      = ENTRY(INTEGER(LC_Mode), "C,K,A")
          CFLOWTRN.Cur_Code    = LC_OPCurCode
          CFLOWTRN.OCAmount    = LD_Settlement
          CFLOWTRN.PIN         = (IF LC_Mode <> "3" THEN 0 ELSE LI_AccPIN)
          CFLOWTRN.PIN_Seq     = (IF LC_Mode <> "3" THEN 0 ELSE LI_AccSeq)
          CFLOWTRN.BankPIN     = 0
          CFLOWTRN.BankPINSeq  = 0.

   IF LC_Mode <> "3" THEN DO:
      FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PC_PAYER NO-LOCK NO-ERROR.
      IF AVAILABLE AGENTS THEN DO:
         ASSIGN CFLOWTRN.PIN   = AGENTS.PIN.
      END.
      ELSE DO:
         ASSIGN CFLOWTRN.PIN   = LI_PIN.
      END.
    END.
    IF LC_OPCurCode = LC_CCurCode THEN
       LD_TotalCC = LD_Settlement.
    ELSE
       LD_TotalCC = ROUND(LD_TotalLC / LD_CCRate, LI_RoundTo[INTEGER(LC_CCurCode)]).
    CREATE CFLOWDET.
    ASSIGN CFLOWDET.CFYear       = CFLOWTRN.CFYear
           CFLOWDET.CFDocNo      = CFLOWTRN.CFDocNo
           CFLOWDET.CFSeq        = 1
           CFLOWDET.CFMode       = CFLOWTRN.CFMode
           CFLOWDET.Cur_Code     = LC_OPCurCode
           CFLOWDET.OC_Amt       = CFLOWTRN.OCAmount
           CFLOWDET.LC_Amt       = LD_TotalLC
           CFLOWDET.CC_Amt       = LD_TotalCC
           CFLOWDET.SignedBy     = (IF LC_Mode = "1" AND (LC_OPCurCode <> "01")
                                       THEN LC_Bills 
                                       ELSE "").
    IF LC_Mode = "2" THEN
       ASSIGN CFLOWDET.ChkNo        = LC_ChkNo
              CFLOWDET.ChkDate      = LD_ChkDate
              CFLOWDET.CheckAmt     = CFLOWTRN.OCAmount
              CFLOWDET.Drawee       = LI_DraweeNo
              CFLOWDET.Drawer       = LC_Drawer
              CFLOWDET.BankNo       = LI_BankNo
              CFLOWDET.ClearSession = LI_ClearSession
              CFLOWDET.CFStatus     = "1"
              CFLOWDET.ValueDate    = ?
              CFLOWDET.SignedBy     = "".

     /* Create G/L Document */
     CREATE GLDOCHDR.
     ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
            GLDOCHDR.Station_No   = INTEGER(GC_Station)
            GLDOCHDR.Doc_No       = LI_Doc_No
            GLDOCHDR.Doc_Date     = TODAY
            GLDOCHDR.Doc_Source   = LC_OPCode
            GLDOCHDR.Doc_Desc     = LC_Libelle
            GLDOCHDR.LC_Credit    = 0
            GLDOCHDR.LC_Debit     = 0
            GLDOCHDR.Link_Type    = ""
            GLDOCHDR.Link_Refer   = ""
            GLDOCHDR.Nbr_Details  = 0
            GLDOCHDR.User_No      = GI_UserNo
            GLDOCHDR.Balanced     = no
            GLDOCHDR.Posted       = no
            GLDOCHDR.Reversed     = no
            LI_DocDetail          = 0
            LD_TotDBLC            = 0
            LD_TotCRLC            = 0.

     /* DEBIT Cash/Check or Bank a/c */
     /* MESSAGE "Mode:" LC_Mode SKIP
             "Amount:" CFLOWTRN.OCAmount SKIP
             "Amt/LC:" LD_TotalLC SKIP
             "C/Y:"    LC_OPCurCode SKIP(1)
             "Cash:" LC_CashGLNo. */
     CASE LC_Mode:
          WHEN "1" THEN            /* CASH */
               RUN CreateDocDetail (no, 0, 0, 
                                    LC_CashGLNo,
                                    "Cash - Down Payment/Proposal(s)",
                                    LC_OPCurCode,
                                    - CFLOWTRN.OCAmount,
                                    - LD_TotalLC,
                                    ABSOLUTE(CFLOWTRN.OCAmount)).
                      
          WHEN "2" THEN            /* CHECK */
               RUN CreateDocDetail (no, 0, 0, 
                                    LC_ChecksGLNo,
                                    "Check Collection",
                                    LC_OPCurCode,
                                    - CFLOWTRN.OCAmount,
                                    - LD_TotalLC,
                                    ABSOLUTE(CFLOWTRN.OCAmount)).

          WHEN "3" THEN DO:        /* IN A/C */
               FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_AccPIN
                               AND ACCOUNTS.PIN_Seq = LI_AccSeq NO-LOCK NO-ERROR.
               IF NOT AVAILABLE ACCOUNTS THEN
                  UNDO STL-COMMIT, RETURN "PIN-ACC".
               RUN CreateDocDetail (yes, LI_AccPIN, LI_AccSeq, 
                                    ACCOUNTS.GL_No,
                                    "Bnk Ref: " + LC_BankRef + " - Down Paym./Prop.",
                                    LC_OPCurCode,
                                    - CFLOWTRN.OCAmount,
                                    - LD_TotalLC,
                                    ABSOLUTE(CFLOWTRN.OCAmount)).
           END.
     END CASE.
     IF RETURN-VALUE = "ERROR" THEN
        UNDO STL-COMMIT, RETURN "DOC-DET-DB".

     /* CREDIT Down Payment on Proposal in c/y */
     ASSIGN LC_Libelle = "Down Paym/Prop." + 
                         (IF PC_Payer <> "" 
                             THEN (" by Agt: " + PC_Payer + " - " + LC_PayerName)
                             ELSE "").
     DO i = 1 TO 99:
        IF LD_TotDPFC[i] = 0 THEN NEXT.
        LC_Work = STRING(i,"99").
        RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-DOWN-PAYMENT}, LC_Work, OUTPUT LC_ArrhesGLNo).
        FIND CHART WHERE CHART.GL_No = LC_ArrhesGLNo NO-LOCK NO-ERROR.
        IF NOT AVAILABLE CHART THEN DO:
           RUN SetError ("Missing Checks on Hand G/L a/c: " + String(LC_ArrhesGLNo,"99-999-99.9")).
           UNDO STL-COMMIT, RETURN "DOC-DET-CR".
        END.
        RUN CreateDocDetail (no, 0, 0, 
                             LC_ArrhesGLNo,
                             LC_Libelle ,
                             LC_Work,
                             LD_TotDPFC[i],
                             LD_TotDPLC[i],
                             ABSOLUTE(LD_TotDPOC[i])).
        IF RETURN-VALUE = "ERROR" THEN
           UNDO STL-COMMIT, RETURN "DOC-DET-CR".
     END.

     /* Update Document Header */
     /* MESSAGE LI_DocDetail "Details" SKIP
             "DEBIT:" LD_TotDBLC SKIP
             "CREDIT:" LD_TotDBLC SKIP. */
     ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
            GLDOCHDR.LC_Credit    = LD_TotCRLC
            GLDOCHDR.LC_Debit     = LD_TotDBLC
            GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
            LR_HdrRecID           = RECID(GLDOCHDR).
     IF NOT GLDOCHDR.Balanced THEN DO:
        /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                    LC Amounts              Date: Sep. 27th, 1999 */
        RUN acc\gl\DocAdjLC.p (LR_HdrRecID).     /* Try to Adjust */
        IF RETURN-VALUE = "" THEN DO:
           ASSIGN LD_TotDBLC = 0
                  LD_TotCRLC = 0.
           FOR EACH GLDOCDET OF GLDOCHDR NO-LOCK:
               IF GLDOCDET.LC_Amount < 0
                  THEN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
                  ELSE LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
           END.
           ASSIGN GLDOCHDR.LC_Credit    = LD_TotCRLC
                  GLDOCHDR.LC_Debit     = LD_TotDBLC
                  GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC).
           IF NOT GLDOCHDR.Balanced THEN DO:
              MESSAGE "W  A  R  N  I  N  G" SKIP(1)
                      "Generated Document Not Balanced" SKIP(1)
                 VIEW-AS ALERT-BOX ERROR.
              LC_Work = GC_Dir + "GLDocErr.txt".
              RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
              RUN util\ViewFilD.w (LC_WORK).
              UNDO STL-COMMIT, RETURN "UNBALANCED".
           END.
        END.
        ELSE DO:
           LC_Work = RETURN-VALUE.
           MESSAGE "W  A  R  N  I  N  G" SKIP(1)
                   "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                   "Generated Document Not Balanced" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           LC_Work = GC_Dir + "GLDocErr.txt".
           RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
           RUN util\ViewFilD.w (LC_WORK).
           UNDO STL-COMMIT, RETURN "UNBALANCED".
       END.
     END.
     RUN acc\gl\DOC-POST.p (LR_HdrRecID).
     IF RETURN-VALUE <> "" THEN 
        UNDO STL-COMMIT, RETURN "POSTING".

     IF LL_RollBack THEN DO:
        ASSIGN LL_WORK = no.
        MESSAGE " ROLL-BACK OPTION" SKIP(1)
                "Commit Transaction?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Roll-Back Option..."
         UPDATE LL_WORK.
        IF NOT LL_WORK THEN DO:
           /* MESSAGE "CFLOWTRN.PIN:" CFLOWTRN.PIN SKIP
                      "LI_AccPIN:"    LI_AccPIN. */
           RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
           RUN DumpData.
           RUN util\ViewFilD.w (LC_WORK).
           UNDO STL-COMMIT, RETURN "ROLL-BACK-OPTION".
        END.
     END.
END.   /* TRANSACTION */
LL_Work = yes.
MESSAGE "Do you want to print Receipt?" SKIP(1)
   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
  TITLE "Please select Action" 
 UPDATE LL_WORK.
IF LL_WORK THEN DO:
   RUN ACC\REPORTS\R-DOC.P (LR_HdrRecID).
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
DEF INPUT PARAMETER PC_Msg     AS CHAR NO-UNDO.
MESSAGE PC_Msg
   VIEW-AS ALERT-BOX ERROR.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateAll MAIN-FRAME 
PROCEDURE ValidateAll :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Error        AS LOG   NO-UNDO.
DEF VAR LI_SeqNo        AS INT   NO-UNDO.
DEF VAR LI_Error    AS INT    NO-UNDO.
DEF VAR LC_Error    AS CHAR   NO-UNDO.
DEF VAR LD_CashBal  AS DEC    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Error  = no
          LC_OPCode = "DP".      /* Down Payment */
   FOR EACH T-ARRHES,
       EACH PRODUCT WHERE PRODUCT.Product = T-ARRHES.Product NO-LOCK:
       IF T-ARRHES.Pol_SerNo = 0 AND 
          PRODUCT.Prod_Scod <> "X" AND
          LC_Product <> "" THEN DO:
          MESSAGE "Down Payment/Proposal:" T-ARRHES.Product "/" T-ARRHES.Proposal SKIP
                  "has no Serial no!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          LL_Error = yes.
          LEAVE.
       END.
       FIND LAST ARRHES WHERE ARRHES.Pol_SerNo = T-ARRHES.Pol_SerNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ARRHES
          THEN T-ARRHES.ArrSeq = 1.
          ELSE T-ARRHES.ArrSeq = ARRHES.ArrSeq + 1.
   END.
   IF LL_Error THEN RETURN "ERROR".

   ASSIGN LI_Error = 0
          LC_Error = "".

   CASE LC_Mode:
        WHEN "1" THEN DO:        /* CASH */
             ASSIGN LI_WORK = INTEGER(SUBSTR(STATIONS.CashGL_No,1,5) + LC_OPCurCode).
             RUN lib\CKGLD.p (INPUT-OUTPUT LI_WORK).
             ASSIGN LC_CashGLNo = STRING(LI_WORK,"99999999").
             FIND CHART WHERE CHART.GL_No = LC_CashGLNo NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CHART THEN DO:
                RUN SetError ("Missing Cash G/L a/c: " + String(LC_CashGLNo,"99-999-99.9")).
                RETURN "ERROR".
             END.
         END.
        WHEN "2" THEN DO:        /* CHECK */
             ASSIGN LI_WORK = INTEGER(SUBSTR(STATIONS.ChecksGL_No,1,5) + LC_OPCurCode).
             RUN lib\CKGLD.p (INPUT-OUTPUT LI_WORK).
             ASSIGN LC_ChecksGLNo = STRING(LI_WORK,"99999999").
             FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CHART THEN DO:
                RUN SetError ("Missing Checks on Hand G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9")).
                RETURN "ERROR".
             END.
         END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateArrhes MAIN-FRAME 
PROCEDURE ValidateArrhes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_CreateProposal   AS LOG      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_CreateProposal = no
          LI_PolSerNo       = 0.
   IF LI_Payer = 0 AND
      LC_HolderName = "" THEN DO:
      MESSAGE "Missing Payer Information!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LC_Product = "" AND
      LI_Payer = 0 THEN DO:
      MESSAGE "Missing Product Code!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LC_Cur = "" THEN DO:
      MESSAGE "Missing C/Y Code!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LD_DownPayment <= 0 THEN DO:
      MESSAGE "Invalid Down Payment Amount!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LL_External AND 
      LI_Proposal > 0 THEN DO:
      MESSAGE "Product:" PRODUCT.Prod_Desc "is an External Product," SKIP
              "Therefore, a Down Payment cannot be made on a Proposal." SKIP
              "Relate it to either a Policy or the Payer PIN instead." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   IF LI_Proposal > 0 THEN DO:
      IF LI_Policy > 0 THEN DO:
         FIND FIRST POLCOM WHERE POLCOM.Rec_Type  = "0" 
                             AND POLCOM.Product   = LC_Product
                             AND POLCOM.Policy_No = LI_Policy NO-LOCK NO-ERROR.
         IF NOT AVAILABLE POLCOM THEN DO:
            MESSAGE "Policy:" LC_Product "/" LI_Policy "Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         IF POLCOM.Proposal <> LI_Proposal THEN DO:
            MESSAGE "Proposal:" LI_Proposal "/Policy:" LC_Product "/" LI_Policy "Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         IF LC_Cur <> POLCOM.Cur_Code THEN DO:
            MESSAGE "Proposal:" LI_Proposal "is in Different C/y," SKIP
                    "and Down Payment must be in its Currency!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         ASSIGN LL_ProposalFound = yes
                LI_PolSerNo = POLCOM.Pol_SerNo.
      END.
      ELSE DO:   /* No Policy No */
         FIND POLCOM WHERE POLCOM.Rec_Type   = "0" 
                       AND POLCOM.Product    = LC_Product
                       AND POLCOM.Policy_No  = LI_proposal 
                       AND POLCOM.Policy_Seq = 0 NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM THEN DO:
            IF LC_Cur <> POLCOM.Cur_Code THEN DO:
               MESSAGE "Proposal:" LI_Proposal "is in Different C/y," SKIP
                       "and Down Payment must be in its Currency!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            ASSIGN LL_ProposalFound = yes
                   LI_PolSerNo = POLCOM.Pol_SerNo.
         END.
         ELSE DO:
            IF LI_Proposal > 80000000 THEN DO:
               MESSAGE "Proposal:" LI_Proposal "/Policy:" LC_Product "/" LI_Policy "Not Found!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            ELSE DO:  /* Proposal < 80000000 */
               LL_CreateProposal = yes.
            END.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN LL_ProposalFound  = no
             LL_CreateProposal = (LC_Product <> "").
   END.

   IF LL_ProposalFound THEN DO:
      IF (LI_Payer > 0 AND
          LI_Payer <> POLCOM.PIN) OR
         (POLCOM.PIN > 0 AND
          LI_Payer <> POLCOM.PIN) THEN DO:
         MESSAGE "Proposal:" LI_Proposal "has a Defined PIN," SKIP
                 "You must Specify the Exact PIN." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF LI_Policy > 0 THEN DO:
         IF POLCOM.Policy_Seq = 0 THEN DO:
            MESSAGE "Invalid Policy No!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         ELSE DO:
            IF POLCOM.Policy_No <> LI_Policy THEN DO:
               MESSAGE "Invalid Policy No!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
         END.
      END.
   END.
   
   IF LI_Policy > 0 THEN DO:
      FIND FIRST POLCOM WHERE POLCOM.Rec_Type  = "1"
                          AND POLCOM.Product   = LC_Product
                          AND POLCOM.Policy_No = LI_Policy NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Invalid Policy No!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF LI_Payer <> POLCOM.PIN THEN DO:
         MESSAGE "Policy:" LI_Policy "has a Defined PIN" SKIP
                 "You must Specify the Exact PIN." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF LC_Cur <> POLCOM.Cur_Code THEN DO:
         MESSAGE "Policy:" LI_Policy "is in Different C/y," SKIP
                 "and Down Payment must be in its Currency!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      ASSIGN LL_CreateProposal = (LI_Proposal <> 0)
             LI_PolSerNo = POLCOM.Pol_SerNo.
   END.
   ELSE DO:
      ASSIGN LL_CreateProposal = (LC_Product <> "").
      IF LL_External OR
         LL_OnPerson THEN DO:
         ASSIGN LL_CreateProposal = no.
         FIND FIRST POLCOM WHERE POLCOM.Product = "XPR"
                             AND POLCOM.Rec_Type = "0"
                             AND POLCOM.Policy_No = 0 NO-LOCK NO-ERROR.
         IF NOT AVAILABLE POLCOM THEN DO:
            MESSAGE "IMS.2 is Not yet Ready to Accept" SKIP
                    "Down Payments on External Products" SKIP
                    "Please check with System Admin." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN "ERROR".
         END.
         LI_PolSerNo = POLCOM.Pol_SerNo.
      END.
   END.
   IF LL_CreateProposal THEN DO:
      RUN CreateProposal.
      IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

