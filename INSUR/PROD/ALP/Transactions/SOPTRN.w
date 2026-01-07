&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE B-FUNDS NO-UNDO LIKE FUNDS.
DEFINE TEMP-TABLE T-FUNDS NO-UNDO LIKE FUNDS
       FIELD ACC_KEY AS CHAR.
DEFINE NEW SHARED TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: insur\alpcompute\soptrn.w
Description: State Of Portfolio
 Parameters: None
    
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\getprog.i}
{incl\GetNewDate.i}
&SCOPED-DEFINE RETURN-LIST      LC_PROD,LI_Pol,CB_TYPE,Ld_date
&SCOPED-DEFINE REPORT-TYPE      "SOP-TRN" + GC_STATION
&SCOPED-DEFINE MODULE           SOPTRN
DEF VAR PI_PIN     AS INT  NO-UNDO.
DEF VAR PD_DATE    AS DATE  INIT TODAY   NO-UNDO.
DEF VAR PC_PRD     AS CHAR NO-UNDO.
DEF VAR PI_POL     AS INT  NO-UNDO.
DEF VAR PD_SOP     AS DEC      NO-UNDO.
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEFINE INPUT PARAMETER hParent   AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION  AS CHAR NO-UNDO.
DEF SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.
FIND FIRST T-POLCOM NO-LOCK NO-ERROR.
&ELSE
{INCL\UIBISRUN.I}
DEFINE VAR hParent   AS HANDLE.
DEFINE VAR P_ACTION  AS CHAR INIT "EDIT" NO-UNDO.
DEF BUFFER T-POLCOM FOR POLCOM.
FIND FIRST T-POLCOM WHERE T-POLCOM.REC_TYPE = "1" AND T-POLCOM.PRODUCT = "Kpp"
       AND T-POLCOM.POLICY_NO = 165506 NO-LOCK NO-ERROR.
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LC_LANG      AS CHAR    NO-UNDO.
DEF VAR LC_Work      AS CHAR    NO-UNDO.
DEF VAR LI_Work      AS INT     NO-UNDO.
DEF VAR LL_Work      AS LOG     NO-UNDO.
DEF VAR MAIN-REC     AS RECID   NO-UNDO.
DEF VAR i            AS INT     NO-UNDO.
DEF VAR LC_OPTION    AS CHAR    NO-UNDO.
DEF VAR LC_sta       AS CHAR    NO-UNDO init "".
DEF VAR LC_opt       AS CHAR    NO-UNDO init "".
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR LC_POLNO        AS CHAR INIT "0" NO-UNDO.
DEF VAR LC_POL          AS CHAR NO-UNDO.
DEF VAR LD_POLSRN       AS DEC  NO-UNDO.
def var pc_ref          as char INIT "" no-undo.
DEF VAR LC_DATA         AS CHAR NO-UNDO.
DEF VAR PC_LtrRef       AS CHAR NO-UNDO.
DEF VAR LI_PIN          AS INT  NO-UNDO.
DEF VAR LC_TYPE         AS CHAR NO-UNDO.
DEF VAR LD_CASHVALUE    AS DEC  NO-UNDO.
DEF VAR LD_AVIALBLE     AS DEC  NO-UNDO.
DEF VAR LC_Contract     AS CHAR NO-UNDO.
DEF VAR LC_allfunds     AS CHAR NO-UNDO.
DEF VAR LL_PrintSOP     AS LOG  NO-UNDO.
DEF VAR LL_PrintList    AS LOG  NO-UNDO.
DEF VAR LL_SOPFLAG      AS LOG  INIT TRUE NO-UNDO.
DEF BUFFER B-POLCOM FOR POLCOM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME FUND-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-FUNDS T-ORDTRN CODES B-FUNDS

/* Definitions for BROWSE FUND-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-FUND-BRW T-FUNDS.FundCode T-FUNDS.FundDesc ~
T-FUNDS.Cur_Code T-FUNDS.ACC_KEY 
&Scoped-define ENABLED-FIELDS-IN-QUERY-FUND-BRW 
&Scoped-define QUERY-STRING-FUND-BRW FOR EACH T-FUNDS ~
      WHERE IF TG_CA THEN TRUE ELSE T-FUNDS.FUNDTYPE <> "3" NO-LOCK
&Scoped-define OPEN-QUERY-FUND-BRW OPEN QUERY FUND-BRW FOR EACH T-FUNDS ~
      WHERE IF TG_CA THEN TRUE ELSE T-FUNDS.FUNDTYPE <> "3" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FUND-BRW T-FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-FUND-BRW T-FUNDS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-ORDTRN.Value_Date ~
(IF AVAILABLE CODES THEN University-Loan() ELSE "Unknown " + entry(1,t-ordtrn.ordtrn_type,"-"))+ if  (T-ORDTRN.Ordtrn_Fiscal  > GC_FISCAL) THEN (" (U)") else ("") ~
T-ORDTRN.OP_DATE T-ORDTRN.Acc_Key ~
(if T-ORDTRN.OrdTrn_Fiscal > gc_fiscal then ("-------" ) else T-ORDTRN.OrdTrn_Fisca ) + "/" + string(T-ORDTRN.OrdTrn_Station) + "/" + string(T-ORDTRN.OrdTrn_No) + "/" + string(T-ORDTRN.OrdTrn_Seq) ~
T-ORDTRN.OrdTrn_Value T-ORDTRN.OrdTrn_Amtoday 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORdTYPE_STATUS" and ~
codes.code     = ENTRY(1,T-ORDTRN.OrdTrn_type,"-") OUTER-JOIN NO-LOCK, ~
      EACH B-FUNDS WHERE B-FUNDS.FundCode = T-ORDTRN.FundCode ~
AND (IF NOT TG_CA THEN B-FUNDS.FUNDTYPE <> "3" ELSE TRUE) NO-LOCK ~
    BY T-ORDTRN.Value_Date ~
       BY T-ORDTRN.OP_DATE ~
        BY T-ORDTRN.OrdTrn_Seq ~
         BY T-ORDTRN.Ordtrn_RecSeq ~
          BY T-ORDTRN.OrdTrn_Type
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "ORdTYPE_STATUS" and ~
codes.code     = ENTRY(1,T-ORDTRN.OrdTrn_type,"-") OUTER-JOIN NO-LOCK, ~
      EACH B-FUNDS WHERE B-FUNDS.FundCode = T-ORDTRN.FundCode ~
AND (IF NOT TG_CA THEN B-FUNDS.FUNDTYPE <> "3" ELSE TRUE) NO-LOCK ~
    BY T-ORDTRN.Value_Date ~
       BY T-ORDTRN.OP_DATE ~
        BY T-ORDTRN.OrdTrn_Seq ~
         BY T-ORDTRN.Ordtrn_RecSeq ~
          BY T-ORDTRN.OrdTrn_Type.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-ORDTRN CODES B-FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CODES
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW B-FUNDS


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-FUND-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS BUTTON-1 Lc_prod LI_Pol CB_TYPE Ld_date ~
Bn_SOP FUND-BRW MAIN-BRW Btn_Reports Btn_OK Bn_Unpaid Bn_Prn TG_CA Bn_stat 
&Scoped-Define DISPLAYED-OBJECTS Lc_prod LI_Pol CB_TYPE Ld_date LC_INSURED ~
LD_VALUE LD_SOP LC_Product LD_CASH LC_status ld_alloc TG_CA 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD University-loan Main-Dlg 
FUNCTION University-loan RETURNS CHARACTER
  ( /* parameter-definitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Prn 
     LABEL "Print List" 
     SIZE 36.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_SOP 
     LABEL "State of Portfolio" 
     SIZE 36.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_stat 
     LABEL "Print Statement Of Account" 
     SIZE 36.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Unpaid 
     LABEL "&Unpaid":L 
     SIZE 36.8 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Statement"
     BGCOLOR 8 .

DEFINE BUTTON BUTTON-1 
     LABEL "Transaction" 
     SIZE 36.8 BY 1.14
     FONT 4.

DEFINE VARIABLE CB_TYPE AS CHARACTER FORMAT "X(50)":U 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 27
     DROP-DOWN-LIST
     SIZE 56.6 BY 1 TOOLTIP "Select Product"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_INSURED AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 43.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_prod AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_alloc AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Available for Loan" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_CASH AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Cash Value" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Ld_date AS DATE FORMAT "99/99/9999":U 
     LABEL "As at" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_SOP AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_VALUE AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<<<<<":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Pol AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Contract" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 12.8 BY 1.67.

DEFINE VARIABLE TG_CA AS LOGICAL INITIAL no 
     LABEL "Show Internal Accounts" 
     VIEW-AS TOGGLE-BOX
     SIZE 30.4 BY .81 TOOLTIP "Show Internal Accounts"
     FGCOLOR 12  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY FUND-BRW FOR 
      T-FUNDS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      T-ORDTRN, 
      CODES, 
      B-FUNDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE FUND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FUND-BRW Main-Dlg _STRUCTURED
  QUERY FUND-BRW DISPLAY
      T-FUNDS.FundCode COLUMN-LABEL "Fund" FORMAT "X(10)":U COLUMN-FGCOLOR 1
            LABEL-FONT 4
      T-FUNDS.FundDesc FORMAT "X(32)":U COLUMN-FONT 4 LABEL-FONT 4
      T-FUNDS.Cur_Code FORMAT "X(5)":U COLUMN-FONT 4 LABEL-FONT 4
      T-FUNDS.ACC_KEY COLUMN-LABEL "Account Key" FORMAT "X(40)":U
            COLUMN-FONT 4 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 94.4 BY 5.86
         FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .62.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-ORDTRN.Value_Date FORMAT "99/99/9999":U COLUMN-FONT 4 LABEL-FONT 4
      (IF AVAILABLE CODES THEN University-Loan() ELSE "Unknown " + entry(1,t-ordtrn.ordtrn_type,"-"))+ if  (T-ORDTRN.Ordtrn_Fiscal  > GC_FISCAL) THEN (" (U)") else ("") COLUMN-LABEL "Transaction Type" FORMAT "X(30)":U
            COLUMN-FONT 4 LABEL-FONT 4
      T-ORDTRN.OP_DATE FORMAT "99/99/9999":U COLUMN-FONT 4 LABEL-FONT 4
      T-ORDTRN.Acc_Key COLUMN-LABEL "Account Key" FORMAT "X(20)":U
            COLUMN-FONT 4 LABEL-FONT 4
      (if T-ORDTRN.OrdTrn_Fiscal > gc_fiscal then ("-------" ) else T-ORDTRN.OrdTrn_Fisca ) + "/" + string(T-ORDTRN.OrdTrn_Station) + "/" + string(T-ORDTRN.OrdTrn_No) + "/" + string(T-ORDTRN.OrdTrn_Seq) COLUMN-LABEL "Reference" FORMAT "x(21)":U
            COLUMN-FONT 4 LABEL-FONT 4
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL "Value / Units" FORMAT "->>>,>>>,>>>,>>9.99<<<<<":U
            COLUMN-FONT 4 LABEL-FONT 4
      T-ORDTRN.OrdTrn_Amtoday FORMAT "->>>,>>>,>>>,>>9.99":U COLUMN-FONT 4
            LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ASSIGN NO-ROW-MARKERS SEPARATORS SIZE 147.8 BY 12.1
         FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     BUTTON-1 AT ROW 6.48 COL 97.8
     Lc_prod AT ROW 1.14 COL 12.8 COLON-ALIGNED AUTO-RETURN 
     LI_Pol AT ROW 2.38 COL 12.8 COLON-ALIGNED AUTO-RETURN 
     CB_TYPE AT ROW 3.57 COL 12.8 COLON-ALIGNED HELP
          "Select Product you want to Display"
     Ld_date AT ROW 3.67 COL 79.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Bn_SOP AT ROW 3.81 COL 97.8 HELP
          "State of Portfolio"
     FUND-BRW AT ROW 5.24 COL 1.4
     MAIN-BRW AT ROW 11.48 COL 1.6 HELP
          "Statement of A/c"
     Btn_Reports AT ROW 1.33 COL 136.6 HELP
          "Print Technical Tables"
     Btn_OK AT ROW 1.33 COL 142.6 HELP
          "Close Window"
     LC_INSURED AT ROW 2.38 COL 28.2 COLON-ALIGNED NO-LABEL
     LD_VALUE AT ROW 23.76 COL 104 COLON-ALIGNED NO-LABEL
     LD_SOP AT ROW 23.76 COL 124.4 COLON-ALIGNED NO-LABEL
     LC_Product AT ROW 1.19 COL 28.2 COLON-ALIGNED NO-LABEL
     LD_CASH AT ROW 7.81 COL 116.6 COLON-ALIGNED
     LC_status AT ROW 2.38 COL 73 COLON-ALIGNED NO-LABEL
     ld_alloc AT ROW 9 COL 116.6 COLON-ALIGNED
     Bn_Unpaid AT ROW 5.14 COL 97.8 HELP
          "Outstanding Premiums"
     Bn_Prn AT ROW 2.48 COL 97.8 HELP
          "Print list of Transactions"
     TG_CA AT ROW 10.14 COL 98
     Bn_stat AT ROW 1.14 COL 97.8 HELP
          "Print Statement Of Account"
     RECT-4 AT ROW 1.14 COL 136
     SPACE(0.99) SKIP(22.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "State of Portfolio":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-FUNDS T "?" NO-UNDO ims FUNDS
      TABLE: T-FUNDS T "?" NO-UNDO ims FUNDS
      ADDITIONAL-FIELDS:
          FIELD ACC_KEY AS CHAR
      END-FIELDS.
      TABLE: T-ORDTRN T "NEW SHARED" NO-UNDO ims ORDTRN
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   EXP-POSITION Custom                                                  */
/* BROWSE-TAB FUND-BRW Bn_SOP Main-Dlg */
/* BROWSE-TAB MAIN-BRW FUND-BRW Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:ROW              = 1
       FRAME Main-Dlg:COLUMN           = 1.

/* SETTINGS FOR FILL-IN LC_INSURED IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_status IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_alloc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       ld_alloc:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_CASH IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       LD_CASH:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_SOP IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_VALUE IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME Main-Dlg     = 3.

/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FUND-BRW
/* Query rebuild information for BROWSE FUND-BRW
     _TblList          = "Temp-Tables.T-FUNDS"
     _Where[1]         = "IF TG_CA THEN TRUE ELSE T-FUNDS.FUNDTYPE <> ""3"""
     _FldNameList[1]   > Temp-Tables.T-FUNDS.FundCode
"T-FUNDS.FundCode" "Fund" ? "character" ? 1 ? ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-FUNDS.FundDesc
"T-FUNDS.FundDesc" ? "X(32)" "character" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-FUNDS.Cur_Code
"T-FUNDS.Cur_Code" ? "X(5)" "character" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"T-FUNDS.ACC_KEY" "Account Key" "X(40)" ? ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE FUND-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-ORDTRN,ims.CODES WHERE Temp-Tables.T-ORDTRN ...,Temp-Tables.B-FUNDS WHERE Temp-Tables.T-ORDTRN ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER,"
     _OrdList          = "Temp-Tables.T-ORDTRN.Value_Date|yes,Temp-Tables.T-ORDTRN.OP_DATE|yes,Temp-Tables.T-ORDTRN.OrdTrn_Seq|yes,Temp-Tables.T-ORDTRN.Ordtrn_RecSeq|yes,Temp-Tables.T-ORDTRN.OrdTrn_Type|yes"
     _JoinCode[2]      = "CODES.Tbl_Name = ""ORdTYPE_STATUS"" and
codes.code     = ENTRY(1,T-ORDTRN.OrdTrn_type,""-"")"
     _JoinCode[3]      = "Temp-Tables.B-FUNDS.FundCode = Temp-Tables.T-ORDTRN.FundCode
AND (IF NOT TG_CA THEN B-FUNDS.FUNDTYPE <> ""3"" ELSE TRUE)"
     _FldNameList[1]   > Temp-Tables.T-ORDTRN.Value_Date
"T-ORDTRN.Value_Date" ? ? "date" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF AVAILABLE CODES THEN University-Loan() ELSE ""Unknown "" + entry(1,t-ordtrn.ordtrn_type,""-""))+ if  (T-ORDTRN.Ordtrn_Fiscal  > GC_FISCAL) THEN ("" (U)"") else ("""")" "Transaction Type" "X(30)" ? ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-ORDTRN.OP_DATE
"T-ORDTRN.OP_DATE" ? ? "date" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-ORDTRN.Acc_Key
"T-ORDTRN.Acc_Key" "Account Key" ? "character" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(if T-ORDTRN.OrdTrn_Fiscal > gc_fiscal then (""-------"" ) else T-ORDTRN.OrdTrn_Fisca ) + ""/"" + string(T-ORDTRN.OrdTrn_Station) + ""/"" + string(T-ORDTRN.OrdTrn_No) + ""/"" + string(T-ORDTRN.OrdTrn_Seq)" "Reference" "x(21)" ? ? ? 4 ? ? 4 no "Reference" no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" "Value / Units" "->>>,>>>,>>>,>>9.99<<<<<" "decimal" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-ORDTRN.OrdTrn_Amtoday
"T-ORDTRN.OrdTrn_Amtoday" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* State of Portfolio */
DO:
    RETURN "PROCEDURE IS CLOSED".
    /*APPLY "GO" TO FRAME Main-Dlg.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* State of Portfolio */
DO:
  assign Btn_Reports:sensitive = (LI_Pol <> 0).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Prn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Prn Main-Dlg
ON CHOOSE OF Bn_Prn IN FRAME Main-Dlg /* Print List */
DO:
   IF NOT AVAILABLE t-funds THEN DO:
       MESSAGE "Nothing to Print!".
       RETURN NO-APPLY.
   END.
   RUN Generate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SOP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SOP Main-Dlg
ON CHOOSE OF Bn_SOP IN FRAME Main-Dlg /* State of Portfolio */
DO:
  DEF VAR LC_ACCKEY AS CHAR NO-UNDO.   
  /* IF LI_Pol <> 0 and index({&CTR_CANCLD} + {&CTR_EXPIRED} + {&CTR_SRNDRD},POLCOM.STATUS_CODE) > 0 and  ld_date > POLCOM.STATUS_DATE then do:
      message "Invalid Date Range" skip "Date should be less than: " + string(POLCOM.STATUS_DATE) .
      assign ld_date:screen-value = string(POLCOM.STATUS_DATE)
             ld_date.
      return no-apply.
   end.*/
   ASSIGN LC_ACCKEY = TRIM(LC_PROD) + "/" + TRIM(STRING(li_pol)) + "/".
   RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY, LC_type, ld_date, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVIALBLE).
   /*RUN INSUR\Prod\ALP\Transactions\GET_SOP.P (POLCOM.POL_SERNO,LC_ACCKEY, LC_type, ld_date, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVIALBLE).*/
/*MESSAGE "LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVIALBLE: " SKIP LD_SOP SKIP LD_CASHVALUE SKIP LD_AVIALBLE.*/
   IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
   ASSIGN LD_CASH = LD_CASHVALUE
          LD_alloc = LD_AVIALBLE /*ROUND(LD_CASH * 0.05,2)*/ .

   DISPLAY LD_CASH LD_alloc WITH FRAME MAIN-DLG.
   RUN FILL_TEMP.

   IF LC_TYPE <> "0" THEN DO:
       ASSIGN LL_SOPFLAG = FALSE.
   END.
   ELSE DO: 
       ASSIGN LL_SOPFLAG = TRUE.
       RUN UPDATE_Buttons.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_stat
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_stat Main-Dlg
ON CHOOSE OF Bn_stat IN FRAME Main-Dlg /* Print Statement Of Account */
DO:
   DEF VAR LC_LtrRef       AS CHAR  NO-UNDO.
   DEF VAR LC_LtrTyp       AS CHAR  NO-UNDO.
   DEF VAR LC_detail       AS CHAR  NO-UNDO.
   DEF VAR LC_PRD          AS CHAR  NO-UNDO.
   DEF VAR LI_SEQ          AS INT   NO-UNDO.
   DEF VAR LC_SPType       AS CHAR  NO-UNDO.

   /* getting parameter UnitLnked as SP-TYPE */
   /** r.k 09/06/2006 **/
   DEF VAR PC_Label  AS CHAR NO-UNDO.
   DEF VAR PC_Title  AS CHAR NO-UNDO.
   DEF VAR PC_Format AS CHAR NO-UNDO.
   DEF VAR PC_Assist AS CHAR NO-UNDO.
   DEF VAR PC_Value  AS CHAR NO-UNDO.
   DEF VAR PL_Cancel AS LOG  NO-UNDO.
   DEF VAR LC_Lang   AS CHAR NO-UNDO.
   /**/
   IF NOT AVAILABLE t-funds THEN DO:
       MESSAGE "Nothing to Print!".
       RETURN NO-APPLY.
   END.
   FIND FIRST POLCOM WHERE POLCOM.pol_serno = T-POLCOM.pol_serno.
   IF AVAIL POLCOM THEN DO:
          RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRD, OUTPUT LI_SEQ).
          IF RETURN-VALUE <> "" THEN UNDO ,RETURN "Could not find U/W Strategy".
          RUN INSUR\PROD\ALPGETSTR.P (LC_PRD,LI_SEQ,"UnitLnkPlan",POLCOM.cur_code,output LC_work).
          ASSIGN LC_SPType = (IF LC_WORK = "yes" THEN "Linked" ELSE "NotLinked" ).
   END.
   ELSE ASSIGN LC_SPType="NotLinked".
   /* r.k */           
    IF LC_SPType <> "NotLinked" THEN DO:
        IF avail(polcom) THEN 
           IF polcom.lang = "2" THEN ASSIGN PC_Value = "A".
           ELSE ASSIGN PC_Value = "E".
        ASSIGN  PC_Label  = "4"
                PC_Title  = "Printing Letters..."
                PC_Format = "Arabic,English|A,E"
                PC_Assist = "Select Printing Mode...".
        RUN util\Inpradio.w ( PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
        IF PL_CANCEL THEN RETURN "ERROR".
        CASE PC_VALUE:
            WHEN "A" THEN DO:
                ASSIGN LC_Lang = "2".
            END.
            WHEN "E" THEN DO:
                ASSIGN LC_Lang = "0".
            END.
        END.
    END.
    /** end r.k **/

   ASSIGN LC_LtrTyp = "SP," + LC_Lang.
          LC_detail = "SP-TYPE=" + LC_SPType + "|SP-DATE=" + STRING(Ld_date,"99/99/9999") 
                                             + "|SP-SOP=" + STRING(LD_SOP,"->>>,>>>,>>>,>>9.99")
                                             + "|SP-Cash=" + STRING(LD_CASH,"->>>,>>>,>>>,>>9.99").
   
   RUN insur\prod\alp\transactions\Pre-Genltr.p(POLCOM.POL_SERNO,LC_LtrTyp,Ld_date,INPUT-OUTPUT LC_detail).
   IF RETURN-VALUE <> "" THEN RETURN "error".

   RUN insur\letters\CreateLetter.p(LC_LtrTyp,BUFFER POLCOM, LC_detail,YES,OUTPUT LC_LtrRef).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
   
   IF LC_LtrRef <> "" THEN DO:
      RUN Insur\LETTERS\OneLtr.p(LC_LtrRef).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Unpaid Main-Dlg
ON CHOOSE OF Bn_Unpaid IN FRAME Main-Dlg /* Unpaid */
DO:
   DEF VAR LC_Program      AS CHAR     NO-UNDO.
   DEF VAR lh_mainwin      AS HANDLE   NO-UNDO.
   IF AVAILABLE polcom THEN DO:
       ASSIGN LC_Program = GetProgram("insur\UnpPol.w", GL_Develop).   
       ASSIGN /*FRAME Main-Dlg:VISIBLE = NO*/
              lh_mainwin = FRAME Main-Dlg:HANDLE.
       RUN VALUE(LC_Program) (POLCOM.Product, POLCOM.Policy_No, lh_mainwin).
       /*ASSIGN FRAME Main-Dlg:VISIBLE = YES.
       ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.*/
       APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Done */
DO:
  RETURN "PROCEDURE IS CLOSED".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Reports Main-Dlg
ON CHOOSE OF Btn_Reports IN FRAME Main-Dlg /* Print */
DO:
   RUN GET_POLINF.
   if ld_polsrn = 0 then do:
      MESSAGE "Printing not Allowed".
      return no-apply.
   end.
   RUN PRNT_LTR. 
  /*RUN GENERATE.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BUTTON-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-1 Main-Dlg
ON CHOOSE OF BUTTON-1 IN FRAME Main-Dlg /* Transaction */
DO:
   IF NOT AVAILABLE t-funds THEN DO:
       MESSAGE "Nothing to Print!".
       RETURN NO-APPLY.
   END.
   RUN INV-ACCOUNT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_TYPE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_TYPE Main-Dlg
ON VALUE-CHANGED OF CB_TYPE IN FRAME Main-Dlg /* Type */
DO:
  ASSIGN {&self-name}.
  {incl\GETCOMBO.I LC_Type CB_TYPE}. 

  RUN UPDATE_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FUND-BRW
&Scoped-define SELF-NAME FUND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FUND-BRW Main-Dlg
ON VALUE-CHANGED OF FUND-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE T-FUNDS THEN DO: 
      RUN OpenQuery(IF t-funds.fundcode = "ZZ-ZZZ" THEN "" ELSE t-funds.fundcode).
      IF t-funds.fundcode <> "*" THEN DO:
            ASSIGN LD_VALUE:SCREEN-VALUE = STRING(T-FUNDS.MinAskValue)
                   LD_SOP:SCREEN-VALUE   = STRING(T-FUNDS.MinBidValue)
                   LD_VALUE
                   LD_SOP
                   Bn_stat:SENSITIVE     = FALSE.
      END.
      ELSE DO:
          RUN UPDATE_totals.          
          RUN UPDATE_buttons.  /*ASSIGN Bn_stat:SENSITIVE     = LL_PrintSOP AND LL_SOPFLAG AND LC_TYPE = "0"*/. /*TRUE*/
      END.
   END.
   ELSE DO:
      RUN CloseQuery.
      ASSIGN LD_VALUE:SCREEN-VALUE = STRING(0)
             LD_SOP:SCREEN-VALUE   = STRING(0)
             LD_alloc:SCREEN-VALUE = STRING(0)
             LD_VALUE
             LD_SOP.
   END.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Lc_prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Lc_prod Main-Dlg
ON HELP OF Lc_prod IN FRAME Main-Dlg /* Product */
DO:
  DEF VAR LC_RESULT AS CHAR          NO-UNDO.
  ASSIGN LC_RESULT = "".
  RUN help\alpprod.w (false, INPUT-OUTPUT LC_RESULT).
  IF LC_RESULT <> "" THEN DO:
     Assign LC_PROD:SCREEN-VALUE = ENTRY(1,LC_RESULT).
     APPLY "LEAVE" TO LC_PROD.
  END.
 
 
 
 
 
 /*&SCOPED-DEFINE  DESC-FIELD    LC_PRODUCT
  &SCOPED-DEFINE  DISPLAY-MSG   YES
  {INCL\FldHelp.i "help\alpprod.w (false, INPUT-OUTPUT lc_return)"}
  &UNDEFINE  DESC-FIELD
  &UNDEFINE  DISPLAY-MSG*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Lc_prod Main-Dlg
ON LEAVE OF Lc_prod IN FRAME Main-Dlg /* Product */
DO:
   ASSIGN LC_PROD.
   /*{INCL\IFHelpGo.i}*/
   IF LC_PROD <> "" THEN DO:
      FIND PRODUCT WHERE PRODUCT.PRODUCT = LC_PROD NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN DO:
         ASSIGN LC_PROD:SCREEN-VALUE = ""
                LC_PROD
                LC_Product:SCREEN-VALUE = "".
         APPLY "help" TO SELF.
         RETURN NO-APPLY.
      END.
      LC_Product:SCREEN-VALUE = PRODUCT.PROD_DESC + " (" + PRODUCT.PRODUCT + ")".
  END.
  ELSE do:
       ASSIGN LC_Product:SCREEN-VALUE = "ALL"
              LI_POL:SCREEN-VALUE = "0"
              LI_POL
              .
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Ld_date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Ld_date Main-Dlg
ON LEAVE OF Ld_date IN FRAME Main-Dlg /* As at */
DO:
  DEF VAR LD_NEXTANV      AS DATE     NO-UNDO.
  ASSIGN LD_DATE NO-ERROR.
  IF LD_DATE = ? THEN DO:
     ASSIGN LD_DATE:SCREEN-VALUE = STRING(TODAY)
            LD_DATE.
     RETURN NO-APPLY.
  END.
  FIND SMAALP WHERE SMAALP.POL_sERNO = POLCOM.POL_sERNO NO-LOCK NO-ERROR.
  IF AVAILABLE SMAALP THEN DO:
    ASSIGN LD_NEXTANV = GetNewDate (POLCOM.Cur_Code,POLCOM.INCEPTION, 
                                    STRING(SMAALP.Pol_year) + "Y",NO,NO,NO).
    IF LD_DATE > LD_NEXTANV THEN DO:
       MESSAGE "Date Must Be Less Or Equal Than Next Anniversary: " + STRING(LD_NEXTANV,"99/99/9999").
       RETURN NO-APPLY.
    END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Pol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Pol Main-Dlg
ON HELP OF LI_Pol IN FRAME Main-Dlg /* Contract */
DO:
  lc_pol = string(li_pol).
  RUN HELP\SRCH_allPOL.W("FALSE",LC_PROD,INPUT-output Lc_POL).
  IF RETURN-VALUE <> "" OR num-entries(Lc_POL) = 1 THEN RETURN "ERROR".
  ASSIGN LC_PROD:SCREEN-VALUE = STRING(ENTRY(2,LC_POL))
         LC_PROD.
  APPLY "LEAVE" TO LC_PROD. 
  ASSIGN LI_POL:SCREEN-VALUE = STRING(ENTRY(1,LC_POL))
         LI_POL. 
  APPLY "LEAVE" TO LI_POL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Pol Main-Dlg
ON LEAVE OF LI_Pol IN FRAME Main-Dlg /* Contract */
DO:
    ASSIGN LI_POL
           Btn_Reports:sensitive = (li_pol <> 0) .
    
    IF LI_POL <> 0 THEN DO:
       FIND POLCOM WHERE POLCOM.REC_TYPE = "1"
                     AND POLCOM.PRODUCT = LC_PROD
                     AND POLCOM.POLICY_NO = LI_POL NO-LOCK NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN DO:
          MESSAGE "Invalid Policy Number".
          ASSIGN LI_POL:SCREEN-VALUE = "0"
                 LI_POL.
          APPLY "help" TO SELF.       
          RETURN NO-APPLY.
       END.
       ASSIGN LI_PIN = POLCOM.PIN.
       FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          ASSIGN LC_INSURED:SCREEN-VALUE = ""
                 LC_LANG = ",0".
          RETURN NO-APPLY.
       END.
       ASSIGN LC_INSURED:SCREEN-VALUE = (PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")" + chr(254))
              LC_LANG = "," + STRING(PERSONS.Cor_Lang).
       FIND CODES WHERE CODES.TBL_NAME = "_POL-STATUS"
                    AND CODES.CODE     = POLCOM.Status_Code
                  NO-LOCK NO-ERROR.
       ASSIGN LC_STATUS:SCREEN-VALUE = (IF AVAILABLE CODES THEN CODES.ENG_FULL ELSE "Status Unknown").
       
    END.
    ELSE RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME Main-Dlg
DO:
  DEF VAR LC_SETLREF AS CHAR NO-UNDO.
  DEF VAR LL_CANCEL  AS LOG  NO-UNDO.
  IF GL_DEVELOP THEN DO:
     FIND ORDTRN WHERE ORDTRN.OrdTrn_Fiscal = T-ORDTRN.OrdTrn_Fiscal 
                   AND ORDTRN.OrdTrn_Station = T-ORDTRN.OrdTrn_Station
                   AND ORDTRN.OrdTrn_No = T-ORDTRN.OrdTrn_No
                   AND ORDTRN.OrdTrn_Seq = T-ORDTRN.OrdTrn_Seq 
                   EXCLUSIVE NO-WAIT NO-ERROR.
     IF AVAIL ORDTRN THEN DO:
        ASSIGN LC_SETLREF = ORDTRN.OrdTrn_stlref.
        RUN UTIL\INPCHAR.W("Modify Settlement Reference","Modify Settlement Reference",
                           "X(70)","",INPUT-OUTPUT LC_SETLREF,INPUT-OUTPUT LL_CANCEL).
        IF NOT LL_CANCEL THEN DO:
           ASSIGN ORDTRN.OrdTrn_stlref = LC_SETLREF.
        END.
        RELEASE ORDTRN.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE T-ORDTRN THEN DO:
      ASSIGN MAIN-REC = RECID(T-ORDTRN).
   END.
   ELSE DO:
      ASSIGN MAIN-REC = ?.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG_CA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG_CA Main-Dlg
ON VALUE-CHANGED OF TG_CA IN FRAME Main-Dlg /* Show Internal Accounts */
DO:
  ASSIGN TG_CA.
  {&OPEN-QUERY-FUND-BRW}
  APPLY "VALUE-CHANGED" TO FUND-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FUND-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "CHOOSE" TO BTN_OK.
    /*"END-ERROR":U TO SELF.*/

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */

&IF DEFINED(RETURN-LIST) > 0 &THEN
ON RETURN OF {&RETURN-LIST} DO:
   Assign {&SELF}.
   APPLY "TAB" TO SELF.
END.
&ENDIF

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   
   RUN enable_UI.
   RUN FILL_SOP.
   IF RETURN-VALUE <> "" THEN LEAVE MAIN-BLOCK.

   IF PI_PIN <> 0 THEN DO:
      ASSIGN LI_PIN = PI_PIN.
      
      IF PC_PRD <> "" THEN DO:
         ASSIGN LC_PROD:SCREEN-VALUE = PC_PRD.
         APPLY "LEAVE" TO LC_PROD.
         IF PI_POL <> 0 THEN DO:
            ASSIGN LI_POL:SCREEN-VALUE = STRING(PI_POL).
            APPLY "LEAVE" TO LI_POL.
         END.
      END.
      IF PD_DATE <> ? THEN ASSIGN LD_DATE:SCREEN-VALUE    = STRING(PD_DATE)
                                  LD_DATE.
      IF LD_DATE = ?  THEN ASSIGN LD_DATE:SCREEN-VALUE    = STRING(TODAY)
                                  LD_DATE.
      
      APPLY "CHOOSE" TO BN_SOP.
   END.
   /*
   IF GL_DEVELOP THEN DO:
      ENABLE  LC_TYPE WITH FRAME {&FRAME-NAME}.
      DISPLAY LC_TYPE WITH FRAME {&FRAME-NAME}.
   END.*/
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
         
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseQuery Main-Dlg 
PROCEDURE CloseQuery :
/* -----------------------------------------------------------
  Purpose:     

-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   OPEN QUERY MAIN-BRW
        FOR EACH T-ORDTRN where t-ordtrn.fundcode = "ZZ-ZZZ" NO-LOCK,
            EACH CODES WHERE CODES.Tbl_Name = "ordtrn_type" /*"_Sub-types"*/
                         and codes.code     = ENTRY(1,T-ORDTRN.ORDTRN_TYPE,"-")  NO-LOCK,
            EACH B-FUNDS WHERE B-FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE 
                         AND (IF NOT TG_CA THEN B-FUNDS.FUNDTYPE <> "3" ELSE TRUE) NO-LOCK.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Creat_docdet Main-Dlg 
PROCEDURE Creat_docdet :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_DELM     AS CHAR INIT "^" NO-UNDO.
DEF VAR LC_desc     AS CHAR          NO-UNDO.
DO WITH FRAME main-dlg:
   CREATE DOCDET.
   ASSIGN DOCDET.DocType      = {&REPORT-TYPE}
          DOCDET.Pol_Serno    = POLCOM.POL_SERNO
          DOCDET.Sub_SerNo    = 0                   
          DOCDET.Det_Section  = "1".
   ASSIGN LC_desc             = IF AVAILABLE CODES THEN University-Loan() ELSE "Unknown " .
          /* Header */
 ASSIGN   DOCDET.Det_Fld1     = LC_PRODUCT + LC_DELM + LC_CONTRACT + LC_DELM + 
                                LC_INSURED + LC_DELM + STRING(LD_DATE,"99/99/9999") + LC_delm + LC_allfunds +
                                LC_DELM + trim(Currency.Cur_short) + LC_delm + LC_status + LC_delm + CB_type
                                
          /* Details */
          DOCDET.Det_Fld2     = STRING(YEAR(T-ORDTRN.VALUE_DATE),"9999") /*terry*/
                              + STRING(MONTH(T-ORDTRN.VALUE_DATE),"99")
                              + STRING(DAY(T-ORDTRN.VALUE_DATE),"99")

                                /*STRING(T-ORDTRN.VALUE_DATE,"99/99/9999")*/ /* Sorting by value date*/
           DOCDET.Det_Fld3     = LC_desc /*trim(CODES.ENG_FULL)*/ + LC_DELM +  /*27/03/2007*/
                                STRING(T-ORDTRN.OP_DATE,"99/99/9999") + LC_DELM + 
                                trim(T-ORDTRN.ACC_KEY)           

          DOCDET.Det_Fld4     = trim(STRING(T-ORDTRN.ORDTRN_VALUE,"->>>,>>>,>>>,>>9.99")) + LC_DELM + 
                                trim(STRING(T-ORDTRN.ORDTRN_AMTODAY,"->>>,>>>,>>>,>>9.99"))
          /* Totals */
          DOCDET.Det_Fld5     = trim(STRING(LD_CASH,"->>>,>>>,>>>,>>9.99"))  + LC_DELM + trim(STRING(LD_Avialble,"->>>,>>>,>>>,>>9.99")) + LC_DELM + 
                                trim(STRING(LD_VALUE,"->>>,>>>,>>>,>>9.99")) + LC_DELM + trim(STRING(LD_SOP,"->>>,>>>,>>>,>>9.99"))
          DOCDET.DET_FLD6     = STRING(TODAY,"99/99/9999").
   RELEASE DOCDET.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY Lc_prod LI_Pol CB_TYPE Ld_date LC_INSURED LD_VALUE LD_SOP LC_Product 
          LD_CASH LC_status ld_alloc TG_CA 
      WITH FRAME Main-Dlg.
  ENABLE BUTTON-1 Lc_prod LI_Pol CB_TYPE Ld_date Bn_SOP FUND-BRW MAIN-BRW 
         Btn_Reports Btn_OK Bn_Unpaid Bn_Prn TG_CA Bn_stat 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_SOP Main-Dlg 
PROCEDURE FILL_SOP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LC_CODEDES      AS CHAR   INIT ""    NO-UNDO.
DEF VAR LC_SOPCODE      AS CHAR   INIT ""    NO-UNDO.
DEF VAR LC_RPDES        AS CHAR   INIT ""    NO-UNDO.

DO WITH FRAME Main-Dlg:
    ASSIGN LC_CODEDES     = ""
           LC_SOPCODE     = ""
           LC_RPDES       = "".
    FIND POLCOM WHERE POLCOM.REC_TYPE = T-POLCOM.REC_TYPE
                  AND POLCOM.PRODUCT = T-POLCOM.PRODUCT
                  AND POLCOM.POLICY_NO = T-POLCOM.POLICY_NO  
                  NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN DO:
       MESSAGE "Invalid Contract Number: " SKIP T-POLCOM.PRODUCT SKIP T-POLCOM.POLICY_NO.
       RETURN "ERROR".
    END.
    ASSIGN PC_PRD = POLCOM.PRODUCT
           PI_POL = POLCOM.POLICY_NO
           PI_PIN   = POLCOM.PIN .
    IF polcom.STATUS_code = "C" THEN ASSIGN pd_date = POLCOM.Status_Date.
    ELSE  PD_DATE  = TODAY.

    FOR EACH CODES WHERE CODES.TBL_NAME = "_SOP_TYPE" NO-LOCK:
        LC_RPDES = REPLACE(CODES.Eng_Full,",",";").
        ASSIGN LC_CODEDES  = LC_CODEDES + "," + LC_RPDES
               LC_SOPCODE  = LC_SOPCODE + "," + CODES.Code.
    END.
    ASSIGN LC_CODEDES = SUBSTR(LC_CODEDES,2)
           LC_SOPCODE = SUBSTR(LC_SOPCODE,2).

   ASSIGN LC_TYPE = ENTRY(1,LC_SOPCODE)
          CB_TYPE:PRIVATE-DATA = LC_CODEDES + "|" + LC_SOPCODE.
          {INCL\INICOMBO.I CB_TYPE}.
          {INCL\SETCOMBO.I LC_type CB_TYPE}.
   ASSIGN CB_TYPE:SCREEN-VALUE = CB_TYPE.


   /* BUTTONS PERMISSIONS*************************************************************/
   RUN lib\CanDoIt.p ("SOPTRN", "Print Statement Of Account",     OUTPUT LL_PrintSOP).
   RUN lib\CanDoIt.p ("SOPTRN", "Print List",                     OUTPUT LL_PrintList).
   /**********************************************************************************/


END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE fill_temp Main-Dlg 
PROCEDURE fill_temp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_desc     AS CHAR     NO-UNDO.

DO WITH FRAME {&FRAME-NAME}:
   DEF VAR li_num AS INT NO-UNDO.
   FOR EACH T-FUNDS:
       DELETE T-FUNDS.
   END.
   FOR EACH B-FUNDS:
       DELETE B-FUNDS.
   END.
   li_num = 0.
   FOR EACH T-ordtrn NO-LOCK,
       /*EACH FUNDS    WHERE FUNDS.FUNDCODE    = T-ordtrn.FUNDCODE NO-LOCK,*/
       EACH CURRENCY WHERE CURRENCY.CUR_CODE = T-ORDTRN.Acc_CurCode NO-LOCK
       BREAK BY T-ordtrn.fundcode
             BY T-ordtrn.Acc_CurCode
             BY T-ORDTRN.Acc_Key:

       ASSIGN li_num  = li_num + 1
              LC_desc = "".
       IF li_num = 1 THEN DO:
           CREATE T-FUNDS.
           ASSIGN T-FUNDS.fundcode = "*"
                  T-FUNDS.FundDesc = "ALL".
       END.

       IF FIRST-OF (T-ordtrn.fundcode) OR
          FIRST-OF (T-ordtrn.Acc_CurCode) OR FIRST-OF (T-ORDTRN.Acc_Key) THEN DO:
           ASSIGN LD_SOP = 0
                  LD_VALUE = 0.
       END.
       
       ASSIGN LD_SOP   = LD_SOP   + T-ORDTRN.OrdTrn_Amtoday
              LD_VALUE = LD_VALUE + T-ORDTRN.OrdTrn_Value.
              
       IF T-ordtrn.fundcode <> "" THEN DO:
           FIND FUNDS WHERE FUNDS.FUNDCODE    = T-ordtrn.FUNDCODE NO-LOCK NO-ERROR.
           IF AVAILABLE funds THEN ASSIGN LC_desc = FUNDS.FundDesc.
       END.
       ELSE ASSIGN LC_DESC = (IF NUM-ENTRIES(T-ORDTRN.Acc_Key,"/") > 2 THEN ENTRY(3,T-ORDTRN.Acc_Key,"/")
                                                                       ELSE "").
       IF LAST-OF (T-ordtrn.fundcode) OR
          LAST-OF (T-ordtrn.Acc_CurCode) OR LAST-OF (T-ORDTRN.Acc_Key) THEN DO:
          CREATE T-FUNDS.
          ASSIGN T-FUNDS.FUNDCODE       = (IF T-ordtrn.fundcode = "" THEN "ZZ-ZZZ" ELSE t-ordtrn.fundcode)
                 T-FUNDS.FundDesc       = LC_desc /*FUNDS.FundDesc */
                 T-FUNDS.CUR_CODE       = CURRENCY.CUR_SHORT
                 T-FUNDS.MinAskValue    = LD_VALUE
                 T-FUNDS.MinBidValue    = LD_SOP
                 T-FUNDS.ACC_KEY        = T-ORDTRN.Acc_Key
                 T-FUNDS.FUNDTYPE       = (IF AVAILABLE FUNDS THEN FUNDS.FUNDTYPE ELSE "").
          RELEASE T-FUNDS.
       END.
   END.
   FOR EACH T-ORDTRN WHERE T-ordtrn.fundcode = "" :
       ASSIGN T-ordtrn.fundcode = "ZZ-ZZZ".
   END.
   FOR EACH T-FUNDS NO-LOCK:
       CREATE B-FUNDS.
       BUFFER-COPY T-FUNDS TO B-FUNDS.
   END.
   {&OPEN-QUERY-FUND-BRW}
   APPLY "VALUE-CHANGED" TO FUND-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR ll_work       AS LOG  NO-UNDO.
DEF VAR LC_library    AS CHAR NO-UNDO.
/*&SCOPED-DEFINE REPORT-LIB    "INSUR\Reports\SNA\ALPREPORTS.PRL"*/
&SCOPED-DEFINE REPORT-NAME     "SOP_TRN" 
&SCOPED-DEFINE REPORT-FILTER   "DOCDET.DocType = " + '"' + {&REPORT-TYPE} + '"'


DO WITH FRAME MAIN-DLG: 
   ll_work = NO.
   MESSAGE "Sure you want to print SOP transactions ?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
   UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".

   FOR EACH docdet WHERE DOCDET.DocType = {&REPORT-TYPE}:
       DELETE docdet.
   END.
   ASSIGN lc_product  = PRODUCT.PROD_DESC  
          Lc_insured  = PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")"
          Lc_contract = product.product + "/" + TRIM(STRING(polcom.policy_no)).

   IF T-Funds.funddesc = "ALL" THEN ASSIGN lc_allfunds = "1".
   ELSE                             ASSIGN lc_allfunds = "0".

   FIND CODES WHERE CODES.TBL_NAME = "_POL-STATUS"
                AND CODES.CODE     = POLCOM.Status_Code
              NO-LOCK NO-ERROR.
   ASSIGN LC_STATUS = (IF AVAILABLE CODES THEN CODES.ENG_FULL ELSE "Status Unknown").

   GET FIRST MAIN-BRW.
   DO WHILE AVAILABLE (T-Ordtrn):
      RUN Creat_Docdet.
      GET NEXT MAIN-BRW.
   END.

   ASSIGN Lc_Library = GetProgram("insur\reports\alpreports" + POLCOM.Lang + ".prl", GL_Develop).
   RUN util\R-Print.w  (LC_LIBRARY,     /* Library Name */
                       {&REPORT-NAME},     /* Report Name */
                       "Print State of Portfolio...",
                       "O",               /* Override Filter */
                       {&REPORT-FILTER},     /* Filter */
                       "",                /* Parameters */
                       0).                /* #Copies */
END. /*end frame*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate0 Main-Dlg 
PROCEDURE Generate0 :
/*------------------------------------------------------------------------------
  Purpose:     prints the selected statement of account
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
&SCOPED-DEFINE REP_NAME     "TchTbl"
&SCOPED-DEFINE REP_DESC     "Technical Tables"
&SCOPED-DEFINE REP_TABLE    TchTbl
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "Acc\Reports\"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "Acc\Reports\Alp.prl"

DEF BUFFER B-PRODUCT  FOR PRODUCT. 
DEF BUFFER B-CURRENCY FOR CURRENCY. 

DO WITH FRAME MAIN-DLG:   
   FOR EACH TCHTBL WHERE TCHTBL.Station_No = GC_STATION :
       DELETE TCHTBL.
   END.
 
   FOR EACH TCHDPND WHERE TCHDPND.Station_No = GC_STATION :
       DELETE TCHDPND.
   END.

   FOR EACH T-TCHTBL WHERE T-TCHTBL.Station_No = GC_STATION
                       AND T-TCHTBL.Tch_Option = LC_OPTION  NO-LOCK:
       CREATE TCHTBL.              
       BUFFER-COPY T-TCHTBL TO TCHTBL.                                
       RELEASE TCHTBL.
   END.                     
   
   FOR EACH T-TCHDPND WHERE T-TCHDPND.Station_No = GC_STATION
                        AND T-TCHDPND.Tch_Option = LC_OPTION  NO-LOCK:
       CREATE TCHDPND.              
       BUFFER-COPY T-TCHDPND TO TCHDPND.                                
       RELEASE TCHDPND.
   END.                     
   LC_WORK = "".
   IF NUM-ENTRIES(LC_OPTION,"-") > 1 THEN DO:
      FIND B-PRODUCT WHERE B-PRODUCT.PRODUCT = ENTRY(1,LC_OPTION,"-") NO-LOCK NO-ERROR.
      /*IF NOT AVAILABLE B-PRODUCT THEN RETURN "ERROR".*/
        
      FIND B-CURRENCY WHERE B-CURRENCY.CUR_CODE = ENTRY(2,LC_OPTION,"-") NO-LOCK NO-ERROR.
      /*IF NOT AVAILABLE B-CURRENCY THEN RETURN "ERROR".*/
      ASSIGN LC_WORK = "P_HEADER = " + "Product: "     + (IF NOT AVAILABLE B-PRODUCT THEN "All Product" ELSE b-PRODUCT.PROD_DESC) +
                       "   Currency: " + (IF NOT AVAILABLE B-currency THEN "All c/y" ELSE b-CURRENCY.CUR_DESC).
   END.
   else do:
   end.
   ASSIGN LC_RepLib          = /*getprogram(*/ {&REP_LIB} /*, gl_develop)*/
          LC_RepName         = {&REP_NAME}
          LC_Title           = {&Rep_Desc}
          LC_OtherParameters = LC_WORK 
          LI_Copies          = 0.   /* Set to 0 to enable the user to choose */
     
   ASSIGN LC_FilterType = "O"     
          LC_Filter     = "TCHTBL.Station_No = '" + GC_STATION + "'". 

   RUN util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                       LC_FilterType, LC_Filter, 
                       LC_OtherParameters, LI_Copies).
    
END.
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE get_polinf Main-Dlg 
PROCEDURE get_polinf :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND POLCOM WHERE POLCOM.PIN = PI_PIN
              AND POLCOM.REC_TYPE = "1"
              AND POLCOM.PRODUCT = PC_PRD
              AND POLCOM.POLICY_NO = PI_POL NO-LOCK NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN assign ld_polsrn = 0.
       ELSE assign ld_polsrn = POLCOM.Pol_SerNo.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Inv-account Main-Dlg 
PROCEDURE Inv-account :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:   
  author: R.Kouzoudjian     
------------------------------------------------------------------------------*/
/* Local variables */
DEF VAR LI_I          AS INT    INIT 0  NO-UNDO. /* counter */
DEF VAR LD_PolNxtRen  AS DATE           NO-UNDO. /* holds in it Policy Next Renewal Date */
DEF VAR LD_prvAnv     AS DATE           NO-UNDO. /* holds in it policy previous anniversary Date */
DEF VAR LC_Station    AS CHAR           NO-UNDO. /* holds in it the name of the report + station */
DEF VAR Ld_Fdate      AS DATE           NO-UNDO.
DEF VAR Ld_Tdate      AS DATE           NO-UNDO.

/***************************************************/

DO WITH FRAME MAIN-DLG: 
    ASSIGN ld_prvAnv    = polcom.Expiry
           LD_PolNxtRen = polcom.Next_Premium
           LC_Station   = "SU-" + GC_STATION.
    
    /* this loop will calculate the previous anniversary date of the policyholder */

    /* stopped bcz of request 6486
    REPEAT WHILE ld_prvAnv >= polcom.Next_Premium: 
           ASSIGN ld_prvAnv = polcom.Expiry
                  LI_I    = LI_I + 1.
           RUN lib\SubMth.p (INPUT-OUTPUT ld_prvAnv, (LI_I * 12)).
    END.
    RUN insur/prod/alp/transactions/SOPUnits.p(BUFFER polcom,INPUT LD_prvAnv, INPUT LD_PolNxtRen, INPUT LC_Station).    */ 
    /*request 6486 */
    RUN UTIL\INPDate.W("From Date","Enter From Date","99/99/9999",
                   "Please Enter From Date.",
                    INPUT-OUTPUT Ld_Fdate).

    RUN UTIL\INPDate.W("To Date","Enter To Date","99/99/9999",
                   "Please Enter To Date.",
                    INPUT-OUTPUT Ld_Tdate).
    IF Ld_FDATE >= LD_TDATE THEN DO:
        MESSAGE "Wrong Input Dates!".
        RETURN "error".
    END.
    /* this .p is used in order to print out the TRANSACTION UNITS of the policy holder */
    RUN insur/prod/alp/transactions/SOPUnits.p(BUFFER polcom,INPUT Ld_Fdate, INPUT Ld_Tdate, INPUT LC_Station,INPUT 0 /*unpaid.serislno*/ ).     
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Main-Dlg 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   DEFINE INPUT PARAMETER fcode AS CHAR NO-UNDO.
   DEF VAR LC_CODE  AS CHAR     NO-UNDO.

   IF FCODE = "ZZ-ZZZZ" THEN ASSIGN LC_CODE = "*".
                        ELSE ASSIGN LC_CODE = FCODE.
   MAIN-REC = ?.
   IF fcode ="*" THEN DO:
      OPEN QUERY MAIN-BRW
      FOR EACH T-ORDTRN  NO-LOCK,
          EACH CODES WHERE CODES.Tbl_Name = "ORDTYPE_STATUS" /* "_Sub-types"*/
              and codes.code     = ENTRY(1,T-ORDTRN.OrdTrn_type,"-") 
              OUTER-JOIN NO-LOCK,
          FIRST B-FUNDS WHERE B-FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE 
                         AND (IF NOT TG_CA THEN B-FUNDS.FUNDTYPE <> "3" ELSE TRUE)
            BY T-ORDTRN.Value_Date
            BY T-ORDTRN.OP_DATE
            BY T-ORDTRN.Ordtrn_RecSeq.
            /*BY T-ORDTRN.OrdTrn_Seq
            BY T-ORDTRN.OrdTrn_Type.*/
      

   END.
   ELSE do:
      OPEN QUERY MAIN-BRW
      FOR EACH T-ORDTRN where t-ordtrn.fundcode = fcode 
                          AND T-ORDTRN.Acc_Key = T-FUNDS.ACC_KEY NO-LOCK,
          EACH CODES WHERE CODES.Tbl_Name = "ORDTYPE_STATUS" /* "_Sub-types"*/
                         and codes.code     = ENTRY(1,T-ORDTRN.OrdTrn_type,"-") 
                        OUTER-JOIN NO-LOCK,
          FIRST B-FUNDS WHERE B-FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE 
                         AND (IF NOT TG_CA THEN B-FUNDS.FUNDTYPE <> "3" ELSE TRUE)
            BY T-ORDTRN.Value_Date
            BY T-ORDTRN.OP_DATE
            BY T-ORDTRN.Ordtrn_RecSeq.
            /*BY T-ORDTRN.OrdTrn_Seq
            BY T-ORDTRN.OrdTrn_Type.*/ 
   END.
   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE T-ORDTRN THEN  
         MAIN-REC = RECID(T-ORDTRN). 
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE prnt_ltr Main-Dlg 
PROCEDURE prnt_ltr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    IF gl_develop THEN MESSAGE "Printing Not Implemented Yet!".
    /*
    find b-polcom where recid(b-polcom) = recid(polcom).
    ASSIGN LC_DATA = "SOPDATE" + {&LETTER-EQUAL-DLM} + STRING(LD_DATE) .
    RUN Insur\AlpCompute\CreateLetter.p ({&LETTER-SP},BUFFER B-POLCOM, lc_DATA, No, OUTPUT PC_LtrRef).
    IF RETURN-VALUE <> "" THEN DO:
        IF GL_DEVELOP THEN MESSAGE "ERROR IN CreateLetter.P".
        RETURN "ERROR".
    END.
    */
    /*
    RUN INSUR\SOP\GET_SOP.P (li_pin, lc_prod, li_pol,LC_TYPE, ld_date, OUTPUT LD_SOP).
    PC_LtrRef = "".
    RUN INSUR\SOP\PRINTING\One-SOP.P(LD_POLSRN,PERSONS.Cor_Lang,PC_LtrRef,Ld_date).
    IF RETURN-VALUE <> "" THEN DO:
        IF GL_DEVELOP THEN MESSAGE "ERROR IN ONE-SOP".
        RETURN "ERROR".
    END.*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons Main-Dlg 
PROCEDURE Update_Buttons :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:    
    ASSIGN Bn_Stat:SENSITIVE = LL_PrintSOP AND LC_TYPE = "0" AND LL_SOPFLAG /* Bn_Stat is enabled "Only Order Transaction" */
           Bn_Prn:SENSITIVE  = LL_PrintList.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE update_totals Main-Dlg 
PROCEDURE update_totals :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN ld_sop   = 0
           ld_value = 0
           ld_alloc = 0.
    GET FIRST MAIN-BRW.
    DO WHILE AVAILABLE (t-ordtrn):
       ASSIGN LD_SOP    = LD_SOP   + T-ORDTRN.OrdTrn_Amtoday
              LD_VALUE  = LD_VALUE + T-ORDTRN.OrdTrn_Value.  
       GET NEXT MAIN-BRW.
    END.
    ASSIGN ld_sop:SCREEN-VALUE = string(ld_sop)
           ld_value:SCREEN-VALUE = string(ld_value).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION University-loan Main-Dlg 
FUNCTION University-loan RETURNS CHARACTER
  ( /* parameter-definitions */ ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  /* Author R.K 30/11/2006 */
  FIND LAST ULPTRANS WHERE ULPTRANS.refercode = T-ORDTRN.refercode 
                  AND ULPTRANS.SerialNo  = T-ORDTRN.SerialNo NO-LOCK NO-ERROR.
  IF AVAIL(ULPTRANS) THEN DO:
     IF CODES.eng_full = "LOAN" THEN DO:
        IF NUM-ENTRIES(ENTRY(1,ULPTRANS.TRN_HDR,"/"),"#") >= 3 THEN DO:
           IF ENTRY(3,ENTRY(1,ULPTRANS.TRN_HDR,"/"),"#") = "LUN" THEN DO:
                RETURN "University Payment". 
            END.
            ELSE RETURN CODES.eng_full.
           /*IF ENTRY(3,ENTRY(1,ULPTRANS.TRN_HDR,"/"),"#") = "LPO" THEN DO:
               RETURN CODES.eng_full. 
            END.
            ELSE RETURN "University Payment".*/
        END.
        ELSE RETURN CODES.eng_full.
     END.
     ELSE RETURN CODES.eng_full.
  END.
  ELSE RETURN CODES.eng_full.

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

