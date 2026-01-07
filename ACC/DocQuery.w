&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CURRENCY FOR CURRENCY.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\DocQuery.w
      PURPOSE:  pERFORM Query onG/L Documents According to certain Creteria
       AUTHOR:  Ahmad A. Mahdi
      CREATED:  Mars 15, 2003
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

/* PARAMETERS DEFINITIONS:                                              */

&SCOPED-DEFINE Where$           WHERE 
&SCOPED-DEFINE DB-TABLE         GLDOCDET
&SCOPED-DEFINE Where-Fld        Where-Clause
&SCOPED-DEFINE ByGLNO           USE-INDEX DETBYGL
&SCOPED-DEFINE ByDOCNO          USE-INDEX GLDOCDET

DEF VAR LC_Action  AS CHAR    NO-UNDO.
DEF VAR LC_Program   AS CHAR  NO-UNDO.
DEF VAR LL_WORK      AS LOG   NO-UNDO.
DEF VAR LC_WORK      AS CHAR  NO-UNDO.
DEF VAR LC_LCCode    AS CHAR  NO-UNDO.
DEF VAR LI_Work      AS INT   NO-UNDO.
DEF VAR LI_Retain_Years LIKE Sysenv.Retain_Years NO-UNDO.
DEF VAR LC_DocNo     AS CHAR  NO-UNDO.
DEF VAR cByIndex     AS CHAR  NO-UNDO.
DEF VAR Where-Clause AS CHAR  NO-UNDO.
DEF VAR LR_Recid     AS RECID NO-UNDO.
DEF VAR LC_Table     AS CHAR  NO-UNDO.

DEF VAR iFirstYear AS INT NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CHECK-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CFLOWDET CFLOWTRN CURRENCY GLDOCDET ~
B-CURRENCY

/* Definitions for BROWSE CHECK-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHECK-BRW ~
String(CFLOWDET.CFYear,"9999") + "/" + Substr(STRING (CFLOWDET.CFDocNo,"99999999999"),1,4) + "-" + Substr(STRING (CFLOWDET.CFDocNo,"99999999999"),5) ~
ENTRY (Integer(CFLOWDET.CFStatus),"On Hand,In Collect,In Bank") ~
CFLOWDET.ChkNo CFLOWDET.Drawee CFLOWDET.Drawer CURRENCY.Cur_Short ~
CFLOWDET.CheckAmt CFLOWDET.ChkDate CFLOWDET.ClearSession CFLOWDET.BankNo ~
CFLOWDET.PIN_Seq 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHECK-BRW 
&Scoped-define QUERY-STRING-CHECK-BRW FOR EACH CFLOWDET NO-LOCK, ~
      EACH CFLOWTRN OF CFLOWDET NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-CHECK-BRW OPEN QUERY CHECK-BRW FOR EACH CFLOWDET NO-LOCK, ~
      EACH CFLOWTRN OF CFLOWDET NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-CHECK-BRW CFLOWDET CFLOWTRN CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-CHECK-BRW CFLOWDET
&Scoped-define SECOND-TABLE-IN-QUERY-CHECK-BRW CFLOWTRN
&Scoped-define THIRD-TABLE-IN-QUERY-CHECK-BRW CURRENCY


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GLDOCDET.Doc_Seq ~
(STRING ( GLDOCDET.Station_No,"9999") + "/" + string(GLDOCDET.Doc_No, "9999999")) ~
GLDOCDET.Doc_Date GLDOCDET.GL_No ~
((IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,">>>>>>>9") + "-" + String(GLDOCDET.PIN_Seq, "99") ELSE "")) ~
B-CURRENCY.Cur_Short + " " + (trim(string(GLDOCDET.OC_Amount,"->>>,>>>,>>>,>>9.99<"))) ~
CURRENCY.Cur_Short + " " + (trim(string( - GLDOCDET.FC_Amount,"->>>,>>>,>>>,>>9.99<"))) ~
(IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
((IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "")) ~
GLDOCDET.Doc_Libelle 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH GLDOCDET NO-LOCK, ~
      EACH CURRENCY OF GLDOCDET NO-LOCK, ~
      EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = GLDOCDET.Org_Cur NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GLDOCDET NO-LOCK, ~
      EACH CURRENCY OF GLDOCDET NO-LOCK, ~
      EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = GLDOCDET.Org_Cur NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GLDOCDET CURRENCY B-CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GLDOCDET
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW B-CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW LC_Fiscal LD_Start LD_Ending ~
Li_Station LI_DocNO dOC_Amount GLD_No cDoc_Desc Bn_Query Bn_Reset Bn_First ~
Bn_Last Btn_Done cWhere LD_Debit LD_Credit CHECK-BRW Bn_Today Bn_Month 
&Scoped-Define DISPLAYED-OBJECTS LC_Fiscal LD_Start LD_Ending Li_Station ~
LI_DocNO dOC_Amount GLD_No cDoc_Desc LC_AcName cWhere LC_GLName LC_Libelle ~
LD_Debit LD_Credit 

/* Custom List Definitions                                              */
/* List-1,Btn-List,List-3,List-4,List-5,Payment                         */
&Scoped-define List-1 LC_Fiscal LD_Start LD_Ending Li_Station LI_DocNO ~
dOC_Amount GLD_No cDoc_Desc LC_AcName cWhere LD_Debit LD_Credit 
&Scoped-define Btn-List Bn_First Bn_Last 
&Scoped-define List-4 LC_GLName LC_Libelle 
&Scoped-define Payment PayMode BankClrNo ClearingBank BankClrSeq 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetCcYDesc MAIN-WIN 
FUNCTION GetCcYDesc RETURNS CHARACTER
  ( P_Cur_Code AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GLNO-Suppress MAIN-WIN 
FUNCTION GLNO-Suppress RETURNS CHARACTER
  ( P_GLNO AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Checks 
     LABEL "&Checks Query":L 
     SIZE 19.4 BY 1.14 TOOLTIP "Clear Screen"
     FONT 4.

DEFINE BUTTON Bn_First 
     IMAGE-UP FILE "icons/prevsmlu.bmp":U
     LABEL "My First Document" 
     SIZE 5 BY .81 TOOLTIP "My First Document..."
     FONT 4.

DEFINE BUTTON Bn_Last 
     IMAGE-UP FILE "icons\nextsmlu":U
     LABEL "My Last Document" 
     SIZE 5 BY .81 TOOLTIP "My Last Document..."
     FONT 4.

DEFINE BUTTON Bn_Month 
     LABEL "This Month":L 
     SIZE 14.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Query 
     LABEL "&Execute Query":L 
     SIZE 19.4 BY 1.14 TOOLTIP "Run Query"
     FONT 4.

DEFINE BUTTON Bn_Reset 
     LABEL "&Reset Query":L 
     SIZE 19.4 BY 1.14 TOOLTIP "Clear Screen"
     FONT 4.

DEFINE BUTTON Bn_Today 
     LABEL "To&day":L 
     SIZE 10.2 BY 1.14 TOOLTIP "Today"
     FONT 4.

DEFINE BUTTON Btn_Done AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print"
     BGCOLOR 8 .

DEFINE VARIABLE cWhere AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 47.4 BY 5 TOOLTIP "Where Condition"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE BankClrNo AS INTEGER FORMAT " >>9" INITIAL 0 
     LABEL "Clearing" 
      VIEW-AS TEXT 
     SIZE 6.4 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE BankClrSeq AS INTEGER FORMAT " >9" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 6.4 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE cDoc_Desc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Libelle" 
     VIEW-AS FILL-IN 
     SIZE 92.6 BY 1
     BGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE ClearingBank AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 70.6 BY .62
     BGCOLOR 0 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE dOC_Amount AS DECIMAL FORMAT ">>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Amount" 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE GLD_No AS CHARACTER FORMAT "XX-XXX-XX.X" 
     LABEL "&G/L No" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1 TOOLTIP "General Ledger Account No"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_AcName AS CHARACTER FORMAT " X(256)":U 
     LABEL "3rd Party A/c" 
      VIEW-AS TEXT 
     SIZE 84.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Fiscal AS CHARACTER FORMAT "9999":U 
     LABEL "&Fiscal Year" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_GLName AS CHARACTER FORMAT " X(256)":U 
     LABEL "G/L Account" 
      VIEW-AS TEXT 
     SIZE 84.6 BY .62
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Libelle AS CHARACTER FORMAT " X(256)":U 
     LABEL "Libelle" 
      VIEW-AS TEXT 
     SIZE 132.8 BY .62
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Credit LIKE GLDOCHDR.LC_Credit
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.6 BY 1 TOOLTIP "Total Credit in Local c/y"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_Debit LIKE GLDOCHDR.LC_Debit
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.6 BY 1 TOOLTIP "Total Debit in Local c/y"
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_Ending AS DATE FORMAT "99/99/9999":U 
     LABEL "T&o" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_Start AS DATE FORMAT "99/99/9999":U 
     LABEL "&From" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_DocNO AS INTEGER FORMAT "99999999":U INITIAL 0 
     LABEL "&Doc#" 
     VIEW-AS FILL-IN 
     SIZE 13.2 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE Li_Station AS INTEGER FORMAT "ZZZZ":U INITIAL 0 
     LABEL "&Station" 
     VIEW-AS FILL-IN 
     SIZE 6.6 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE PayMode AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Cash", "C",
"Check", "K",
"in A/c", "A"
     SIZE 11 BY 3
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 147.4 BY 1.67.

DEFINE RECTANGLE TOOLBAR-RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 147.4 BY 2.57
     BGCOLOR 8 .

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHECK-BRW FOR 
      CFLOWDET, 
      CFLOWTRN, 
      CURRENCY SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      GLDOCDET, 
      CURRENCY, 
      B-CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHECK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHECK-BRW MAIN-WIN _STRUCTURED
  QUERY CHECK-BRW NO-LOCK DISPLAY
      String(CFLOWDET.CFYear,"9999") + "/" + Substr(STRING (CFLOWDET.CFDocNo,"99999999999"),1,4) + "-" + Substr(STRING (CFLOWDET.CFDocNo,"99999999999"),5) COLUMN-LABEL "Document#" FORMAT "X(18)":U
            WIDTH 20
      ENTRY (Integer(CFLOWDET.CFStatus),"On Hand,In Collect,In Bank") COLUMN-LABEL "Mode" FORMAT "X(12)":U
            COLUMN-FGCOLOR 15 COLUMN-BGCOLOR 12
      CFLOWDET.ChkNo FORMAT "X(11)":U
      CFLOWDET.Drawee FORMAT ">>>>>>>9":U
      CFLOWDET.Drawer FORMAT "X(35)":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(4)":U
      CFLOWDET.CheckAmt FORMAT "->>>>>,>>>,>>9.99<":U WIDTH 16
      CFLOWDET.ChkDate FORMAT "99/99/9999":U
      CFLOWDET.ClearSession COLUMN-LABEL "Clear#" FORMAT ">>>>9":U
            WIDTH 5
      CFLOWDET.BankNo COLUMN-LABEL "Bank#" FORMAT ">>9":U
      CFLOWDET.PIN_Seq COLUMN-LABEL "Seq" FORMAT "99":U WIDTH 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 147.8 BY 9.71
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Hit Double Click To Open Document".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GLDOCDET.Doc_Seq COLUMN-LABEL "No" FORMAT ">>9":U WIDTH 4
      (STRING ( GLDOCDET.Station_No,"9999") + "/" + string(GLDOCDET.Doc_No, "9999999")) COLUMN-LABEL "Document#" FORMAT "X(15)":U
            WIDTH 15.2
      GLDOCDET.Doc_Date COLUMN-LABEL " Opr. Date" FORMAT "99/99/9999":U
            WIDTH 12.6
      GLDOCDET.GL_No COLUMN-LABEL "G/Ledger #" FORMAT "99-999-99.9":U
            WIDTH 12.4
      ((IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,">>>>>>>9") + "-" + String(GLDOCDET.PIN_Seq, "99") ELSE "")) COLUMN-LABEL "3rd-Party a/c" FORMAT "x(11)":U
      B-CURRENCY.Cur_Short + " " + (trim(string(GLDOCDET.OC_Amount,"->>>,>>>,>>>,>>9.99<"))) COLUMN-LABEL "Org.C/Y Amount" FORMAT "X(23)":U
            COLUMN-FGCOLOR 2 COLUMN-FONT 8
      CURRENCY.Cur_Short + " " + (trim(string( - GLDOCDET.FC_Amount,"->>>,>>>,>>>,>>9.99<"))) COLUMN-LABEL "A/c C/Y Amount" FORMAT "X(23)":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8
      (IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Debit /LC" FORMAT "X(18)":U
            COLUMN-BGCOLOR 14 COLUMN-FONT 8
      ((IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "")) COLUMN-LABEL "Credit /LC" FORMAT "X(18)":U
            COLUMN-BGCOLOR 14 COLUMN-FONT 8
      GLDOCDET.Doc_Libelle COLUMN-LABEL "Libelle" FORMAT "X(50)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 147.8 BY 12.19
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "Hit Double Click To Open Document".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 5.57 COL 2.2 HELP
          "A/c Document Details"
     LC_Fiscal AT ROW 3 COL 19.2 COLON-ALIGNED HELP
          "Enter Fiscal Year" DEBLANK  AUTO-RETURN 
     LD_Start AT ROW 3 COL 34.2 COLON-ALIGNED HELP
          "Enter Starting Date of your Query" AUTO-RETURN 
     LD_Ending AT ROW 3 COL 53.8 COLON-ALIGNED HELP
          "Enter Ending Date of your Query" AUTO-RETURN 
     Li_Station AT ROW 3 COL 83 COLON-ALIGNED HELP
          "Enter Station no" AUTO-RETURN 
     LI_DocNO AT ROW 3 COL 96.4 COLON-ALIGNED HELP
          "Enter Station no" AUTO-RETURN 
     dOC_Amount AT ROW 3 COL 123.4 COLON-ALIGNED AUTO-RETURN 
     GLD_No AT ROW 4.1 COL 19.2 COLON-ALIGNED HELP
          "General Ledger Account No." AUTO-RETURN 
     cDoc_Desc AT ROW 4.1 COL 53.8 COLON-ALIGNED
     Bn_Query AT ROW 1.43 COL 50.4 HELP
          "Display Documents within Start & Ending Dates"
     Bn_Reset AT ROW 1.43 COL 79 HELP
          "Display Documents within Start & Ending Dates"
     Bn_First AT ROW 3.29 COL 2.8 HELP
          "Show Last Station's Document"
     Bn_Last AT ROW 4.1 COL 2.8 HELP
          "Show Last Station's Document"
     Btn_Done AT ROW 1.38 COL 142.6 HELP
          "Exit this Process"
     LC_AcName AT ROW 21.67 COL 15 COLON-ALIGNED
     cWhere AT ROW 17.91 COL 102.4 NO-LABEL
     LC_GLName AT ROW 22.38 COL 15 COLON-ALIGNED
     LC_Libelle AT ROW 23.05 COL 15 COLON-ALIGNED
     LD_Debit AT ROW 17.86 COL 57.8 COLON-ALIGNED
          BGCOLOR 15 FGCOLOR 12 FONT 8
     LD_Credit AT ROW 17.86 COL 78.8 COLON-ALIGNED NO-LABEL
          BGCOLOR 15 FGCOLOR 1 FONT 8
     Btn_Reports AT ROW 1.38 COL 136.8 HELP
          "Print Balances"
     PayMode AT ROW 17.91 COL 2.2 HELP
          "Enter Settlement mode" NO-LABEL
     BankClrNo AT ROW 21 COL 15 COLON-ALIGNED HELP
          "Clearing Bank (Central Bank#)"
     ClearingBank AT ROW 21 COL 29 COLON-ALIGNED NO-LABEL
     BankClrSeq AT ROW 21 COL 21.8 COLON-ALIGNED HELP
          "Clearing Bank (Central Bank#)" NO-LABEL
     CHECK-BRW AT ROW 8.05 COL 2.2 HELP
          "A/c Document Details"
     Bn_Checks AT ROW 1.48 COL 111.2 HELP
          "Display Documents within Start & Ending Dates"
     Bn_Today AT ROW 1.48 COL 3.2 HELP
          "Show Today's Transactions"
     Bn_Month AT ROW 1.48 COL 14.2 HELP
          "Show Today's Transactions"
     RECT-4 AT ROW 1.19 COL 2.2
     TOOLBAR-RECT-2 AT ROW 2.76 COL 2.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 150 BY 22.81
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-CURRENCY B "?" ? ims CURRENCY
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = ""
         COLUMN             = 22.6
         ROW                = 6.71
         HEIGHT             = 22.81
         WIDTH              = 150
         MAX-HEIGHT         = 22.81
         MAX-WIDTH          = 150
         VIRTUAL-HEIGHT     = 22.81
         VIRTUAL-WIDTH      = 150
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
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
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
/* BROWSE-TAB CHECK-BRW BankClrSeq MAIN-FRAME */
/* SETTINGS FOR FILL-IN BankClrNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       BankClrNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       BankClrNo:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN BankClrSeq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       BankClrSeq:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       BankClrSeq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR BUTTON Bn_Checks IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Checks:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_First IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BUTTON Bn_Last IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BUTTON Btn_Reports IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cDoc_Desc IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       CHECK-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR FILL-IN ClearingBank IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       ClearingBank:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cWhere IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       cWhere:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       cWhere:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN dOC_Amount IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN GLD_No IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_AcName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Fiscal IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_GLName IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LC_Libelle IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_Credit IN FRAME MAIN-FRAME
   1 LIKE = ims.GLDOCHDR.LC_Credit EXP-SIZE                             */
ASSIGN 
       LD_Credit:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LD_Debit IN FRAME MAIN-FRAME
   1 LIKE = ims.GLDOCHDR.LC_Debit EXP-SIZE                              */
ASSIGN 
       LD_Debit:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LD_Ending IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LD_Ending:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LD_Start IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LD_Start:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_DocNO IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN Li_Station IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 2.

/* SETTINGS FOR RADIO-SET PayMode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       PayMode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHECK-BRW
/* Query rebuild information for BROWSE CHECK-BRW
     _TblList          = "ims.CFLOWDET,ims.CFLOWTRN OF ims.CFLOWDET,ims.CURRENCY OF ims.CFLOWDET"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _FldNameList[1]   > "_<CALC>"
"String(CFLOWDET.CFYear,""9999"") + ""/"" + Substr(STRING (CFLOWDET.CFDocNo,""99999999999""),1,4) + ""-"" + Substr(STRING (CFLOWDET.CFDocNo,""99999999999""),5)" "Document#" "X(18)" ? ? ? ? ? ? ? no ? no no "20" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"ENTRY (Integer(CFLOWDET.CFStatus),""On Hand,In Collect,In Bank"")" "Mode" "X(12)" ? 12 15 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CFLOWDET.ChkNo
"CFLOWDET.ChkNo" ? "X(11)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.CFLOWDET.Drawee
     _FldNameList[5]   > ims.CFLOWDET.Drawer
"CFLOWDET.Drawer" ? "X(35)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.CFLOWDET.CheckAmt
"CFLOWDET.CheckAmt" ? "->>>>>,>>>,>>9.99<" "decimal" ? ? ? ? ? ? no ? no no "16" yes no no "U" "" ""
     _FldNameList[8]   = ims.CFLOWDET.ChkDate
     _FldNameList[9]   > ims.CFLOWDET.ClearSession
"CFLOWDET.ClearSession" "Clear#" ">>>>9" "integer" ? ? ? ? ? ? no ? no no "5" yes no no "U" "" ""
     _FldNameList[10]   > ims.CFLOWDET.BankNo
"CFLOWDET.BankNo" "Bank#" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.CFLOWDET.PIN_Seq
"CFLOWDET.PIN_Seq" "Seq" ? "integer" ? ? ? ? ? ? no ? no no "4" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHECK-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GLDOCDET,ims.CURRENCY OF ims.GLDOCDET,B-CURRENCY WHERE ims.GLDOCDET ..."
     _Options          = "NO-LOCK"
     _JoinCode[3]      = "B-CURRENCY.Cur_Code = GLDOCDET.Org_Cur"
     _FldNameList[1]   > ims.GLDOCDET.Doc_Seq
"GLDOCDET.Doc_Seq" "No" ? "integer" ? ? ? ? ? ? no ? no no "4" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(STRING ( GLDOCDET.Station_No,""9999"") + ""/"" + string(GLDOCDET.Doc_No, ""9999999""))" "Document#" "X(15)" ? ? ? ? ? ? ? no ? no no "15.2" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"GLDOCDET.Doc_Date" " Opr. Date" "99/99/9999" ? ? ? ? ? ? ? no ? no no "12.6" yes no no "U" "" ""
     _FldNameList[4]   > ims.GLDOCDET.GL_No
"GLDOCDET.GL_No" "G/Ledger #" ? "character" ? ? ? ? ? ? no ? no no "12.4" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"((IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,"">>>>>>>9"") + ""-"" + String(GLDOCDET.PIN_Seq, ""99"") ELSE """"))" "3rd-Party a/c" "x(11)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"B-CURRENCY.Cur_Short + "" "" + (trim(string(GLDOCDET.OC_Amount,""->>>,>>>,>>>,>>9.99<"")))" "Org.C/Y Amount" "X(23)" ? ? 2 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"CURRENCY.Cur_Short + "" "" + (trim(string( - GLDOCDET.FC_Amount,""->>>,>>>,>>>,>>9.99<"")))" "A/c C/Y Amount" "X(23)" ? ? 9 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"(IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Debit /LC" "X(18)" ? 14 ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"((IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """"))" "Credit /LC" "X(18)" ? 14 ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"GLDOCDET.Doc_Libelle" "Libelle" "X(50)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_Checks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Checks MAIN-WIN
ON CHOOSE OF Bn_Checks IN FRAME MAIN-FRAME /* Checks Query */
DO:
   CLOSE QUERY Main-Brw.
   HIDE MAIN-BRW {&Payment} {&List-1}.
   CLEAR FRAME Main-Frame NO-PAUSE.
   RUN CheckQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_First
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_First MAIN-WIN
ON CHOOSE OF Bn_First IN FRAME MAIN-FRAME /* My First Document */
DO:
   RUN ShowFirst.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Last
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Last MAIN-WIN
ON CHOOSE OF Bn_Last IN FRAME MAIN-FRAME /* My Last Document */
DO:
   RUN ShowLast.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Month MAIN-WIN
ON CHOOSE OF Bn_Month IN FRAME MAIN-FRAME /* This Month */
DO:
   ASSIGN LD_Start   = DATE(MONTH(TODAY),1,YEAR(TODAY))
          LD_Ending  = TODAY.
   DISPLAY LD_Start
           LD_Ending
      WITH FRAME {&FRAME-NAME}.
   APPLY "ENTRY" TO LI_Station.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Query
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Query MAIN-WIN
ON CHOOSE OF Bn_Query IN FRAME MAIN-FRAME /* Execute Query */
DO:
   LR_Recid  = ?.
   HIDE CHECK-BRW.
   RUN Open_Query.
   IF RETURN-VALUE <> "" THEN
      APPLY "ENTRY" TO LD_Ending.
   ELSE 
      IF AVAILABLE GLDOCDET THEN
         APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reset MAIN-WIN
ON CHOOSE OF Bn_Reset IN FRAME MAIN-FRAME /* Reset Query */
DO:
   CLOSE QUERY Main-BRW.
   CLEAR FRAME Main-Frame NO-PAUSE.

   ASSIGN CHECK-BRW:VISIBLE = NO
          CHECK-BRW:SENSITIVE = NO.
   DISPLAY  MAIN-BRW WITH FRAME MAIN-FRAME.
   RUN ResetQuery.
   APPLY "ENTRY" TO LD_Ending.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Today
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Today MAIN-WIN
ON CHOOSE OF Bn_Today IN FRAME MAIN-FRAME /* Today */
DO:
   ASSIGN LD_Start   = TODAY
          LD_Ending  = TODAY.
   DISPLAY LD_Start
           LD_Ending
      WITH FRAME {&FRAME-NAME}.
   APPLY "ENTRY" TO LI_Station.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Reports MAIN-WIN
ON CHOOSE OF Btn_Reports IN FRAME MAIN-FRAME /* Print */
DO:
  IF AVAILABLE GLDOCHDR THEN DO:
      FRAME MAIN-FRAME:SENSITIVE = no.
      RUN util\Reports.p("GLDOCHDR", LR_Recid, THIS-PROCEDURE:CURRENT-WINDOW).
      CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      FRAME MAIN-FRAME:SENSITIVE = yes.
      APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cDoc_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cDoc_Desc MAIN-WIN
ON LEAVE OF cDoc_Desc IN FRAME MAIN-FRAME /* Libelle */
DO:
  
    ASSIGN Cdoc_Desc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHECK-BRW
&Scoped-define SELF-NAME CHECK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHECK-BRW MAIN-WIN
ON ENTRY OF CHECK-BRW IN FRAME MAIN-FRAME
DO:
   LC_TAble  = "CHECK".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHECK-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHECK-BRW IN FRAME MAIN-FRAME
DO:
    DEF VAR LI_Station      AS INT NO-UNDO.
    DEF VAR LI_DocNo        AS INT NO-UNDO.

    IF NOT AVAILABLE CFLOWDET THEN RETURN "".
      ASSIGN LC_Action = "View"
             MAIN-WIN:VISIBLE = NO
             LI_Station = TRUNCATE(CFLOWTRN.CFDocNo / 10000000,0)
             LI_DocNo   = CFLOWTRN.CFDocNo MODULO 10000000.
      FIND gldochdr WHERE GLDOCHDR.Fiscal_Year = String(CFLOWDET.CFYear)
                       AND GLDOCHDR.Station_No = LI_Station
                      AND GLDOCHDR.Doc_No      = LI_DocNo NO-LOCK.
     RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), yes).
     ASSIGN MAIN-WIN:VISIBLE = yes
            CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      APPLY "ENTRY" TO CHECK-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHECK-BRW MAIN-WIN
ON VALUE-CHANGED OF CHECK-BRW IN FRAME MAIN-FRAME
DO:
  
    LC_TAble  = "CHECK".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cWhere
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cWhere MAIN-WIN
ON LEAVE OF cWhere IN FRAME MAIN-FRAME
DO:
  ASSIGN cDoc_desc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dOC_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dOC_Amount MAIN-WIN
ON LEAVE OF dOC_Amount IN FRAME MAIN-FRAME /* Amount */
DO:
  ASSIGN dOc_Amount.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLD_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLD_No MAIN-WIN
ON HELP OF GLD_No IN FRAME MAIN-FRAME /* G/L No */
DO:
    IF substr(GLD_No:SCREEN-VALUE,1,1) >= "A" AND
       substr(GLD_No:SCREEN-VALUE,1,1) <= "Z" THEN DO:
       {incl\FldHelp.i "help\Chart-dc.w(False, GLD_No:SCREEN-VALUE, INPUT-OUTPUT LC_RETURN)"}
    END.
    ELSE DO:
       {incl\FldHelp2.i "help\Chart-d.w(False, INPUT-OUTPUT LC_RETURN)"}
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLD_No MAIN-WIN
ON LEAVE OF GLD_No IN FRAME MAIN-FRAME /* G/L No */
DO:
  IF GLD_No:SCREEN-VALUE <> "" THEN DO:
      GLD_NO = GLNO-Suppress(GLD_NO:SCREEN-VALUE).
      IF RETURN-VALUE = "ERROR"  THEN RETURN NO-APPLY. 
      IF GLD_No <> "" THEN DO:
          FIND CHART WHERE CHART.GL_No = GLD_No NO-LOCK NO-ERROR.
          IF NOT AVAILABLE CHART Then DO:
                 MESSAGE "GL/NO " GLD_No " not Found " skip
                         "Please Make Sure" SKIP
                         VIEW-AS ALERT-BOX ERROR.
                 RETURN NO-APPLY. 
         END.
         GLD_NO:TOOLTIP =CHART.GL_Desc. 
      END. /* end of IF cGLD_No <> "" */

  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Fiscal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Fiscal MAIN-WIN
ON LEAVE OF LC_Fiscal IN FRAME MAIN-FRAME /* Fiscal Year */
DO:
  ASSIGN LI_WORK = INTEGER(LC_Fiscal:SCREEN-VALUE)
         LL_Work = (LI_Work <> INTEGER(LC_Fiscal)). 
  IF LI_Work < 100 THEN DO:
     IF LI_WORK < 90 
        THEN LI_WORK = 2000 + LI_Work.
        ELSE LI_WORK = 1900 + LI_Work.
     ASSIGN LC_Fiscal:SCREEN-VALUE = STRING(LI_WORK,"9999").
  END.
  
  IF LI_Work > YEAR(TODAY) OR
     LI_WORK < iFirstYear THEN DO:
     MESSAGE "Invalid Fiscal Year" LC_Fiscal:SCREEN-VALUE SKIP(1)
     VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_Fiscal.
  IF LL_Work THEN DO:
     ASSIGN LD_Start = ?
            LD_Ending = ?.
     DISPLAY LD_Start LD_Ending.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Ending
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Ending MAIN-WIN
ON LEAVE OF LD_Ending IN FRAME MAIN-FRAME /* To */
DO:

  ASSIGN LD_Start
         LD_Ending.
  IF LD_Ending <> ? AND  LD_Ending < LD_Start THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Start
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Start MAIN-WIN
ON LEAVE OF LD_Start IN FRAME MAIN-FRAME /* From */
DO:
  ASSIGN LD_Start.
  IF Ld_Start <> ? THEN DO:
      IF YEAR(LD_Start) <> INTEGER(LC_Fiscal) THEN DO:
         BELL.
         RETURN NO-APPLY.
      END.
      IF LD_Ending < LD_Start OR LD_Ending = ? THEN DO:
         Assign LD_Ending = LD_Start.
         DISPLAY LD_Ending 
            WITH FRAME MAIN-FRAME.
      END.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_DocNO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DocNO MAIN-WIN
ON LEAVE OF LI_DocNO IN FRAME MAIN-FRAME /* Doc# */
DO:
   Assign Li_DocNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Station
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Station MAIN-WIN
ON LEAVE OF Li_Station IN FRAME MAIN-FRAME /* Station */
DO:
   Assign Li_Station.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF NOT AVAILABLE GLDOCDET THEN RETURN "".
    ASSIGN LC_Action = "View"
           MAIN-WIN:VISIBLE = no.

    FIND gldochdr WHERE GLDOCHDR.Fiscal_Year = GLDOCDET.Fiscal_Year
                     AND GLDOCHDR.Station_No = GLDOCDET.Station_No
                    AND GLDOCHDR.Doc_No = GLDOCDET.Doc_No NO-LOCK.
   RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), yes).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
    APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHECK-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

ON ALT-S ANYWHERE DO:
   RUN DoAssign.
   IF RETURN-VALUE = ""  THEN 
        APPLY "CHOOSE" TO Bn_Query IN FRAME MAIN-FRAME .
END.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
RUN Pre-form.

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   iFirstYear = 1999.
   FIND FIRST GLDOCHDR NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR THEN
       iFirstYear = INTEGER(GLDOCHDR.Fiscal_Year).
   RUN enable_UI.
   HIDE {&Btn-List} Check-BRW.
   DISPLAY  MAIN-BRW WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO Ld_Start.
   WAIT-FOR CHOOSE OF Btn_Done IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckQuery MAIN-WIN 
PROCEDURE CheckQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
      OPEN QUERY CHECK-BRW
           FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus <= "3"
                               AND CFLOWDET.BankNo > 0
                               AND CFLOWDET.CFMode = "K" NO-LOCK,
               EACH CFLOWTRN OF CFLOWDET NO-LOCK,
               EACH CURRENCY OF CFLOWDET NO-LOCK
               BY CFLOWDET.ValueDate.

   DISPLAY CHECK-BRW Bn_First Bn_Last WITH FRAME MAIN-FRAME.
   ENABLE CHECK-BRW WITH FRAME MAIN-FRAME.
   GET FIRST CHECK-BRW.
   IF AVAILABLE CFLOWDET THEN DO:
      REPOSITION CHECK-BRW TO RECID RECID(CFLOWDET) NO-ERROR.
   END.
   APPLY "VALUE-CHANGED" TO CHECK-BRW.
   APPLY "ENTRY" TO CHECK-BRW.
END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DoAssign MAIN-WIN 
PROCEDURE DoAssign :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:

    ASSIGN CHECK-BRW:VISIBLE = NO
           CHECK-BRW:SENSITIVE = NO.
    DISPLAY  MAIN-BRW WITH FRAME MAIN-FRAME.
    GLD_NO = GLNO-Suppress(GLD_NO:SCREEN-VALUE).
    IF RETURN-VALUE = "ERROR"  THEN "ERROR". 
    ASSIGN LD_Start
           Li_DocNo
           LD_Ending
           LC_Fiscal
           Li_Station
           dOc_Amount
           cDoc_desc
           LC_TAble  = "GLDOCDET".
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
  DISPLAY LC_Fiscal LD_Start LD_Ending Li_Station LI_DocNO dOC_Amount GLD_No 
          cDoc_Desc LC_AcName cWhere LC_GLName LC_Libelle LD_Debit LD_Credit 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE MAIN-BRW LC_Fiscal LD_Start LD_Ending Li_Station LI_DocNO dOC_Amount 
         GLD_No cDoc_Desc Bn_Query Bn_Reset Bn_First Bn_Last Btn_Done cWhere 
         LD_Debit LD_Credit CHECK-BRW Bn_Today Bn_Month 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetPayMode MAIN-WIN 
PROCEDURE GetPayMode :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   FIND FIRST CFLOWTRN WHERE CFLOWTRN.CFYear = int(GLDOCDET.Fiscal_Year)
                    AND CFLOWTRN.CFDocNo = (GLDOCDET.Station_No * 10000000) + GLDOCDET.Doc_No 
                    AND index("CKA",CFLOWTRN.CFMode) > 0 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CFLOWTRN THEN RETURN "".
   ASSIGN paymode = CFLOWTRN.CFMode.
   DISPLAY paymode WITH FRAME Main-Frame.

   IF CFLOWTRN.CFMode <> "K" THEN RETURN "".
   FIND CFLOWDET where  CFLOWDET.CFYear = CFLOWTRN.CFYear
               AND CFLOWDET.CFDocNo = CFLOWTRN.CFDocNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN RETURN "".
   ASSIGN BankClrNo  = CFLOWDET.BankNo
          BankClrSeq = CFLOWDET.PIN_Seq.
   IF CFLOWDET.BankNo <> 0 THEN DO:
      FIND BANKS WHERE BANKS.BankNo = CFLOWDET.BankNo NO-LOCK NO-ERROR.
      IF AVAILABLE BANKS THEN 
          RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT ClearingBank).
   END.

   DISPLAY {&Payment} WITH FRAME Main-Frame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetSource MAIN-WIN 
PROCEDURE GetSource :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_RETURN AS CHAR          NO-UNDO.
DEF VAR LC_Code   AS CHAR          NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
          LC_RETURN = "".
  RUN help\GLDocSrc.w(False, INPUT-OUTPUT LC_RETURN). 
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         FRAME MAIN-FRAME:SENSITIVE = yes.
  IF LC_RETURN = "" OR
     LC_RETURN = ?  THEN RETURN "ERROR".
  ASSIGN LC_Code = ENTRY(1,LC_Return).
  RETURN LC_Code.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/*-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN {&LIST-1}.
    IF (LD_Start = ? OR
       LD_Ending = ?) AND
       INTEGER(LC_Fiscal) < iFirstYear THEN DO:
       MESSAGE "Please Define a Fiscal Year of" SKIP(1)
               " a Date Range (From - To)" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    CLOSE QUERY MAIN-BRW.
    SESSION:SET-WAIT-STATE("GENERAL").
    HIDE {&Btn-List} .
    IF GLD_No <> "" THEN cByIndex = "USE-INDEX DETBYGL".
    ELSE                 cByIndex = "USE-INDEX GLDOCDET".
    cWhere = 
             (IF LC_Fiscal <> "" THEN ("GLDOCDET.Fiscal_Year = " +  LC_Fiscal + CHR(10) ) ELSE "" ) +
             ( IF Li_Station > 0 THEN ("AND GLDOCDET.Station_No = " + String(Li_Station) + CHR(10))  ELSE "") +
             ( IF Li_DocNo > 0 THEN ("AND GLDOCDET.Doc_No = " + String(Li_DocNo) + CHR(10))  ELSE "") +
             ( IF GLD_No <> "" THEN ("AND GLDOCDET.GL_No = " + GLD_No + CHR(10))  ELSE "") +
             ( IF Ld_Start <> ? THEN ("AND GLDOCDET.Doc_Date >= " + String(Ld_Start,"99/99/9999") + CHR(10))  ELSE "") +
             ( IF Ld_Ending <> ? THEN ("AND GLDOCDET.Doc_Date <= " + String(Ld_Ending,"99/99/9999") + CHR(10))  ELSE "") +
             ( IF cDoc_desc <> "" THEN ("AND GLDOCDET.Doc_Libelle MATCHES " + cDoc_desc + CHR(10))  ELSE "") +
             ( IF dOC_Amount > 0 THEN ("GLDOCDET.OC_Amount = " + String(dOC_Amount) )  ELSE "") +
            cByIndex.

  
   DISPLAY cWhere WITH FRAME Main-Frame.
   IF LC_Fiscal <> "" AND
      Li_Station > 0 AND
      Li_DocNo > 0   THEN DO:
       OPEN QUERY MAIN-BRW
           FOR EACH {&DB-TABLE} 
                WHERE GLDOCDET.Fiscal_Year = LC_Fiscal
                And   GLDOCDET.Station_No = Li_Station
                And   GLDOCDET.Doc_No = Li_DocNo NO-LOCK,
           EACH CURRENCY OF GLDOCDET NO-LOCK,
           EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = GLDOCDET.Org_Cur NO-LOCK.
   END.
   ELSE IF GLD_No <> "" THEN DO:
       IF LD_Start = ? THEN DO:
          ASSIGN LD_Start = DATE(1,1,INTEGER(LC_Fiscal))
                 LD_Ending = DATE(12,31, INTEGER(LC_Fiscal)).
          DISPLAY LD_Start LD_Ending WITH FRAME MAIN-FRAME.
       END.
          OPEN QUERY MAIN-BRW FOR EACH {&DB-TABLE}
               WHERE GLDOCDET.GL_NO = GLD_NO
                 AND GLDOCDET.Doc_Date >= Ld_Start
                 AND GLDOCDET.Doc_Date <= Ld_Ending
                 AND (IF Li_Station > 0 THEN GLDOCDET.Station_No = Li_Station ELSE YES)
                 AND (IF cDoc_desc <> "" THEN GLDOCDET.Doc_Libelle MATCHES cDoc_desc ELSE YES)
                 AND (IF dOC_Amount = 0 THEN YES
                         ELSE ((ABSOLUTE(GLDOCDET.OC_Amount) = dOC_Amount) OR
                               (ABSOLUTE(GLDOCDET.FC_Amount) = dOC_Amount) OR 
                               (ABSOLUTE(GLDOCDET.LC_Amount) = dOC_Amount)
                              ))
              NO-LOCK,
              EACH CURRENCY OF GLDOCDET NO-LOCK,
              EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = GLDOCDET.Org_Cur NO-LOCK.
   END.
   ELSE DO:
       OPEN QUERY MAIN-BRW
           FOR EACH {&DB-TABLE} 
                WHERE ( IF LC_Fiscal <> "" THEN GLDOCDET.Fiscal_Year = LC_Fiscal
                        ELSE GLDOCDET.Fiscal_Year = GLDOCDET.Fiscal_Year)
                And   ( IF Li_Station > 0 THEN GLDOCDET.Station_No = Li_Station
                        ELSE GLDOCDET.Station_No = GLDOCDET.Station_No)
                And   ( IF Li_DocNo > 0 THEN GLDOCDET.Doc_No = Li_DocNo
                                   ELSE GLDOCDET.Doc_No = GLDOCDET.Doc_No)
                And   ( IF GLD_NO <> "" THEN GLDOCDET.GL_NO = GLD_NO
                        ELSE GLDOCDET.GL_NO = GLDOCDET.GL_NO)
                And   ( IF Ld_Start <> ? THEN GLDOCDET.Doc_Date >= Ld_Start
                        ELSE GLDOCDET.Doc_Date = GLDOCDET.Doc_Date)
                And   ( IF Ld_Ending <> ? THEN GLDOCDET.Doc_Date <= Ld_Ending
                        ELSE GLDOCDET.Doc_Date = GLDOCDET.Doc_Date)
                AND   ( IF cDoc_desc <> "" THEN GLDOCDET.Doc_Libelle MATCHES cDoc_desc
                        ELSE GLDOCDET.Doc_Libelle = GLDOCDET.Doc_Libelle)
                And   ( IF dOC_Amount > 0 THEN GLDOCDET.OC_Amount = dOC_Amount
                        ELSE    GLDOCDET.OC_Amount = GLDOCDET.OC_Amount) 
                NO-LOCK,
                EACH CURRENCY OF GLDOCDET NO-LOCK,
                EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = GLDOCDET.Org_Cur NO-LOCK
             {&cByDOCNO}. 
    END.
   GET FIRST MAIN-BRW.
   IF AVAILABLE GLDOCDET THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(GLDOCDET) NO-ERROR.
      MAIN-BRW:TOOLTIP = "Hit Double Click To Open Document".
      DISPLAY  MAIN-BRW WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   SESSION:SET-WAIT-STATE("").
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-WIN 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEF VAR LL_BankAc AS LOG   NO-UNDO.
    HIDE {&Payment}.
    ASSIGN LL_BankAc = NO
           LC_AcName = ""
           LC_Table  = "GLDOCDET"
           Btn_Reports:SENSITIVE = NO.
    IF AVAILABLE GLDOCDET THEN DO WITH FRAME MAIN-FRAME:
       FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GLDOCDET.Fiscal_Year 
                     AND GLDOCHDR.Station_No = GLDOCDET.Station_No
                     AND GLDOCHDR.Doc_No = GLDOCDET.Doc_No NO-LOCK NO-ERROR.
       ASSIGN LD_Debit  =  GLDOCHDR.LC_Debit
              LD_Credit =  GLDOCHDR.LC_Credit
              LR_Recid  = RECID(GLDOCHDR).
       IF GLDOCDET.Third_Party THEN DO:
          RUN lib\GetAcNam.p (GLDOCDET.PIN, GLDOCDET.PIN_Seq, no, OUTPUT LC_AcName).
          DISPLAY LC_AcName.
          FIND PERSONS WHERE PERSONS.PIN = GLDOCDET.PIN NO-LOCK NO-ERROR.
          LL_BankAc = AVAILABLE PERSONS AND PERSONS.Gender = "B".
       END.
       ELSE HIDE LC_AcName.
       RUN lib\GetChart.p (GLDOCDET.GL_NO, no, OUTPUT LC_GLName).
       RUN GetPayMode.
       ASSIGN LC_Libelle = GLDOCDET.Doc_Libelle
              Btn_Reports:SENSITIVE = YES.
       DISPLAY {&Btn-List} {&LIST-4} .
    END.
    ELSE DO:
       HIDE {&Btn-List} {&LIST-4}.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Pre-Form MAIN-WIN 
PROCEDURE Pre-Form :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i   AS INT  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
  FIND FIRST SYSENV NO-LOCK NO-ERROR.
ASSIGN
        Session:Data-Entry-Return = True
        Main-Win:TITLE = "Accounting Documents Query" + FILL(' ',25) +
                        STRING(TODAY, "99/99/9999") + "-" + STRING(TIME, "HH:MM") +
                        FILL(' ',25) + GC_UserID
       LC_Fiscal         = GC_Fiscal
       LC_Work           = ""
       LI_Retain_Years   = SYSENV.Retain_Years.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetQuery MAIN-WIN 
PROCEDURE ResetQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
  ASSIGN LC_Fiscal  = GC_Fiscal
         LD_Start   = ?
         LD_Ending  = ?
         Li_Station = 0
         dOc_Amount = 0
         cDoc_desc = ""
         GLD_No    = ""
         Li_DocNo  = 0
         cWhere = ""
         LC_TAble  = "GLDOCDET"
         LR_Recid  = ?.
  
  DISPLAY {&LIST-1}
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowFirst MAIN-WIN 
PROCEDURE ShowFirst :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF LC_TAble  = "CHECK" THEN
    DO:
        GET FIRST CHECK-BRW.
        IF AVAILABLE CFLOWDET THEN DO:
           REPOSITION CHECK-BRW TO RECID RECID(CFLOWDET) NO-ERROR.
        END.
        APPLY "ENTRY" TO CHECK-BRW.
    END.
    ELSE DO:
        GET FIRST MAIN-BRW.
        IF AVAILABLE GLDOCDET THEN DO:
           REPOSITION MAIN-BRW TO RECID RECID(GLDOCDET) NO-ERROR.
        END.
        APPLY "ENTRY" TO MAIN-BRW.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowLast MAIN-WIN 
PROCEDURE ShowLast :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF LC_TAble  = "CHECK" THEN DO:
        GET LAST CHECK-BRW.
        IF AVAILABLE CFLOWDET THEN DO:
           REPOSITION CHECK-BRW TO RECID RECID(CFLOWDET) NO-ERROR.
        END.
        APPLY "ENTRY" TO CHECK-BRW.
    END.
    ELSE DO:
        GET LAST MAIN-BRW.
        IF AVAILABLE GLDOCDET THEN DO:
           REPOSITION MAIN-BRW TO RECID RECID(GLDOCDET) NO-ERROR.
        END.
        APPLY "ENTRY" TO MAIN-BRW.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetCcYDesc MAIN-WIN 
FUNCTION GetCcYDesc RETURNS CHARACTER
  ( P_Cur_Code AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR Return_Var AS CHAR NO-UNDO.

FIND CURRENCY WHERE CURRENCY.Cur_Code = P_Cur_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN DO:
    RETURN  "*** ERROR ***, **Error**".
END.

ASSIGN Return_Var = CURRENCY.Cur_Short + "," + CURRENCY.Cur_Desc.
RETURN Return_Var.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GLNO-Suppress MAIN-WIN 
FUNCTION GLNO-Suppress RETURNS CHARACTER
  ( P_GLNO AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR cGLD_No AS CHAR NO-UNDO.
DEF VAR Chapter   AS INT  NO-UNDO.

Assign cGLD_No = P_GLNO
       cGLD_No = REPLACE(cGLD_No, "-", "")
       cGLD_No = REPLACE(cGLD_No, ".", "")
       cGLD_No = REPLACE(cGLD_No, " ", "").
IF cGLD_No <> "" THEN DO:
      ASSIGN Chapter = Int(SUBSTR(cGLD_No,1,1)) NO-ERROR.
      IF ERROR-STATUS:ERROR  THEN DO:
         MESSAGE "Invalid GL/NO " GLD_NO skip
                 "Please Make Sure" SKIP
                 VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
END.
RETURN cGLD_No.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

