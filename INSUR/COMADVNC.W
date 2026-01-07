&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: Insur\ComAdjst.w
Description: Input Commission Adjustment
 Parameters: Input  BUFFER AGENTS Record
             Output PL_Cancel
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&SCOPED-DEFINE SYSTEM-INI    _SYSTEM.INI
&SCOPED-DEFINE NO-MAX-ADV    LD_MaxAdvRate = 999999.99
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\sysvar.i}
DEF PARAMETER    BUFFER AGENTS FOR AGENTS.
DEF OUTPUT       PARAMETER PL_Cancel AS LOG  NO-UNDO.
&ELSE
{incl\sysvar.i NEW}
{incl\UIBisRUN.i}
FIND AGENTS WHERE AGENTS.Agt_Code = "A050" NO-LOCK NO-ERROR.
DEF VAR PL_Cancel AS LOG  INIT no       NO-UNDO.
&ENDIF

RUN util\SesSetup.p.

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work       AS CHAR NO-UNDO.
DEF VAR LI_Work       AS INT  NO-UNDO.
DEF VAR LL_Work       AS LOG  NO-UNDO.
DEF VAR LD_Rate       AS DEC  NO-UNDO.
DEF VAR LD_Date       AS DATE NO-UNDO.
DEF VAR LI_YearMonth  AS INT  NO-UNDO.
DEF VAR LC_Cur_Code   AS CHAR NO-UNDO.
DEF VAR LI_LCDec      AS INT  NO-UNDO.
DEF VAR LI_CurDec     AS INT  NO-UNDO.
DEF VAR LL_OverMaxCom AS LOG  NO-UNDO.
DEF VAR LL_NO         AS LOG INIT YES NO-UNDO.
DEF VAR LL_LNLCFLow   AS LOG NO-UNDO .
DEF BUFFER B-COMADV FOR COMADV.

DEF TEMP-TABLE COMBRD NO-UNDO LIKE COMBRD
    FIELD BRDCateg   AS CHAR   
    INDEX  COMBRD IS UNIQUE PRIMARY BordSerno BRDCateg .  /*For Life/Non Life Comm*/

DEF TEMP-TABLE T-Comfile NO-UNDO LIKE Comfile 
    FIELD ComCateg   AS CHAR   . /*For Life/Non Life Comm*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COMBRD CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW Get_Com_Categ () CURRENCY.Cur_Short ~
COMBRD.FC_TotCom ~
(COMBRD.FC_Adjustment + COMBRD.FC_Advance + COMBRD.FC_Discount + COMBRD.FC_StpTax + COMBRD.FC_Tax) ~
COMBRD.FC_Net 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH COMBRD NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = COMBRD.Cur_Code NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH COMBRD NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = COMBRD.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW COMBRD CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW COMBRD
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW CB_Type Bn_Maximum LD_FC_Advance ~
LI_DueMonth LI_DueYear LI_NbrMonths LC_OtherDesc Btn_OK Btn_Cancel Btn_Help 
&Scoped-Define DISPLAYED-FIELDS AGENTS.Agt_Code AGENTS.PIN ~
AGENTS.Agt_Status AGENTS.Agt_Tax COMBRD.FC_Tax COMBRD.FC_Advance ~
COMBRD.FC_Adjustment COMBRD.FC_Discount COMBRD.FC_StpTax 
&Scoped-define DISPLAYED-TABLES AGENTS COMBRD
&Scoped-define FIRST-DISPLAYED-TABLE AGENTS
&Scoped-define SECOND-DISPLAYED-TABLE COMBRD
&Scoped-Define DISPLAYED-OBJECTS LC_AgtName LD_AgtTaxRate LC_AgtType ~
LC_AgtArea LD_MaxAdvRate LC_Deductions LD_Today LC_CurCode LC_CYDesc2 ~
CB_Type LI_AdvSerNo LC_CYDesc LD_FC_Advance LI_DueMonth LI_DueYear ~
LI_NbrMonths LD_FC_Payment LD_MaxAdvAmt LC_CYDesc1 LC_OtherDesc LC_BrwHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 CB_Type LD_FC_Advance LI_DueMonth LI_DueYear ~
LI_NbrMonths 
&Scoped-define List-3 LC_Deductions COMBRD.FC_Tax COMBRD.FC_Advance ~
COMBRD.FC_Adjustment COMBRD.FC_Discount COMBRD.FC_StpTax 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD Get_Com_Categ Main-Dlg 
FUNCTION Get_Com_Categ RETURNS CHARACTER
  ( /* parameter-definitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Maximum 
     LABEL "Grant &Maximum":L 
     SIZE 19.4 BY 1.14 TOOLTIP "Grant Agent Maximum Advance Amount"
     FONT 4.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Cancel Transaction"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Help DEFAULT 
     LABEL "&Help":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Get Help"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "Save":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Save Transaction"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U 
     LABEL "Adv. Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEM-PAIRS "Life","L",
                     "Non Life","N"
     DROP-DOWN-LIST
     SIZE 18.6 BY 1 TOOLTIP "Choose a type [Life/Non Life] for the Advance"
     BGCOLOR 14 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_OtherDesc AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 90.2 BY 2.43 TOOLTIP "Reasons and Descriptions for the Advance on Commission"
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_AgtArea AS CHARACTER FORMAT "X(256)":U 
     LABEL "Area" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 35 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 78.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Type" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 35 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_BrwHdr AS CHARACTER FORMAT "X(256)":U INITIAL " Commissions Summary" 
      VIEW-AS TEXT 
     SIZE 33.8 BY 1
     BGCOLOR 14 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "99":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1.05 TOOLTIP "Currency Code"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CYDesc1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_CYDesc2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Deductions AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 36.2 BY 1.14
     BGCOLOR 7 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_AgtTaxRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "/Com" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_FC_Advance AS DECIMAL FORMAT ">>>,>>>,>>9.99" INITIAL 0 
     LABEL "&Amount" 
     VIEW-AS FILL-IN 
     SIZE 21.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_FC_Payment AS DECIMAL FORMAT ">>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Monthly Payment" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LD_MaxAdvAmt AS DECIMAL FORMAT ">>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Maximum" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LD_MaxAdvRate AS DECIMAL FORMAT ">>,>>>,>>9.99 %":U INITIAL 0 
     LABEL "Maximum Advance /Com" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999" 
     LABEL "Dated" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LI_AdvSerNo AS INTEGER FORMAT ">>>,>>>,>>>" INITIAL 0 
     LABEL "Serial No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_DueMonth AS INTEGER FORMAT "99" INITIAL 0 
     LABEL "&Payable Starting" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_DueYear AS INTEGER FORMAT "9999" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_NbrMonths AS INTEGER FORMAT ">9":U INITIAL 1 
     LABEL "Over" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.2 BY 4.05.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.2 BY 8.14.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 53.4 BY 5.19.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      COMBRD, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      Get_Com_Categ () COLUMN-LABEL "Categ" FORMAT "X(9)":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(5)":U COLUMN-FGCOLOR 4
      COMBRD.FC_TotCom COLUMN-LABEL "Total Commissions" FORMAT "->>>,>>>,>>>,>>9.99<":U
      (COMBRD.FC_Adjustment + COMBRD.FC_Advance + COMBRD.FC_Discount + COMBRD.FC_StpTax + COMBRD.FC_Tax) COLUMN-LABEL "Total Deductions" FORMAT "->>>,>>>,>>>,>>9.99<":U
      COMBRD.FC_Net COLUMN-LABEL "Net Due Amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 83 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     AGENTS.Agt_Code AT ROW 1.48 COL 8.2 COLON-ALIGNED
          LABEL "Agent"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_AgtName AT ROW 1.48 COL 18.6 COLON-ALIGNED NO-LABEL
     AGENTS.PIN AT ROW 1.48 COL 105.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     AGENTS.Agt_Status AT ROW 2.71 COL 20.6
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .95
          FGCOLOR 4 FONT 4
     AGENTS.Agt_Tax AT ROW 2.71 COL 85.2
          VIEW-AS TOGGLE-BOX
          SIZE 16.6 BY 1.05
          FGCOLOR 4 FONT 4
     LD_AgtTaxRate AT ROW 2.71 COL 107.2 COLON-ALIGNED
     LC_AgtType AT ROW 3.95 COL 18.6 COLON-ALIGNED
     LC_AgtArea AT ROW 3.95 COL 83.2 COLON-ALIGNED
     LD_MaxAdvRate AT ROW 5.76 COL 83.8 COLON-ALIGNED
     MAIN-BRW AT ROW 7.19 COL 1.8 HELP
          "Current Month Commission Bordereaux Summary"
     LC_Deductions AT ROW 7.19 COL 83.6 COLON-ALIGNED NO-LABEL
     COMBRD.FC_Tax AT ROW 8.43 COL 98 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     COMBRD.FC_Advance AT ROW 9.52 COL 98 COLON-ALIGNED
          LABEL "Advances"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     COMBRD.FC_Adjustment AT ROW 10.62 COL 98 COLON-ALIGNED
          LABEL "Adjustment"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     COMBRD.FC_Discount AT ROW 11.71 COL 98 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     COMBRD.FC_StpTax AT ROW 12.81 COL 98 COLON-ALIGNED
          LABEL "Stamps/Tax"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LD_Today AT ROW 14.62 COL 23 COLON-ALIGNED HELP
          "Operation Date"
     LC_CurCode AT ROW 14.86 COL 45.4 COLON-ALIGNED
     LC_CYDesc2 AT ROW 14.86 COL 51.6 COLON-ALIGNED NO-LABEL
     CB_Type AT ROW 14.86 COL 95.8 COLON-ALIGNED
     LI_AdvSerNo AT ROW 15.95 COL 23 COLON-ALIGNED
     Bn_Maximum AT ROW 16 COL 77.8 HELP
          "Set Advance Amount to Maximum Advance"
     LC_CYDesc AT ROW 16 COL 95.8 COLON-ALIGNED NO-LABEL
     LD_FC_Advance AT ROW 17.19 COL 95.8 COLON-ALIGNED HELP
          "Advance Amount in Currency" AUTO-RETURN 
     LI_DueMonth AT ROW 17.33 COL 23 COLON-ALIGNED HELP
          "Repayment Month" DEBLANK  AUTO-RETURN 
     LI_DueYear AT ROW 17.33 COL 29.4 COLON-ALIGNED HELP
          "Repayment Year" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_NbrMonths AT ROW 17.33 COL 45.4 COLON-ALIGNED HELP
          "Nbr of Payments" DEBLANK  AUTO-RETURN 
     LD_FC_Payment AT ROW 18.33 COL 95.8 COLON-ALIGNED
     LD_MaxAdvAmt AT ROW 18.52 COL 23 COLON-ALIGNED HELP
          "Advance Amount in Currency"
     LC_CYDesc1 AT ROW 18.52 COL 45.4 COLON-ALIGNED NO-LABEL
     LC_OtherDesc AT ROW 19.81 COL 25 NO-LABEL
     Btn_OK AT ROW 22.67 COL 36.2
     Btn_Cancel AT ROW 22.67 COL 53.4
     Btn_Help AT ROW 22.67 COL 98 HELP
          "Get Help about Process"
     LC_BrwHdr AT ROW 6.14 COL 1.8 NO-LABEL
     RECT-3 AT ROW 14.38 COL 1.8
     RECT-4 AT ROW 14.48 COL 67.6
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Dlg
     RECT-2 AT ROW 1.19 COL 1.8
     "month(s)" VIEW-AS TEXT
          SIZE 11.8 BY 1.05 AT ROW 17.29 COL 53.6
     "Details" VIEW-AS TEXT
          SIZE 8 BY 1.1 AT ROW 19.52 COL 15.8
     SPACE(98.99) SKIP(3.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Dialog Box 1":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW LD_MaxAdvRate Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN AGENTS.Agt_Code IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR TOGGLE-BOX AGENTS.Agt_Status IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX AGENTS.Agt_Tax IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Help:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "COMADV-FORM".

/* SETTINGS FOR COMBO-BOX CB_Type IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN COMBRD.FC_Adjustment IN FRAME Main-Dlg
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN COMBRD.FC_Advance IN FRAME Main-Dlg
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN COMBRD.FC_Discount IN FRAME Main-Dlg
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN COMBRD.FC_StpTax IN FRAME Main-Dlg
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN COMBRD.FC_Tax IN FRAME Main-Dlg
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LC_AgtArea IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgtType IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_BrwHdr IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYDesc1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYDesc2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Deductions IN FRAME Main-Dlg
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LD_AgtTaxRate IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FC_Advance IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_FC_Payment IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_MaxAdvAmt IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_MaxAdvRate IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_AdvSerNo IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_DueMonth IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_DueYear IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_NbrMonths IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN AGENTS.PIN IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.COMBRD,ims.CURRENCY WHERE ims.COMBRD ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "CURRENCY.Cur_Code = COMBRD.Cur_Code"
     _FldNameList[1]   > "_<CALC>"
"Get_Com_Categ ()" "Categ" "X(9)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(5)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.COMBRD.FC_TotCom
"COMBRD.FC_TotCom" "Total Commissions" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(COMBRD.FC_Adjustment + COMBRD.FC_Advance + COMBRD.FC_Discount + COMBRD.FC_StpTax + COMBRD.FC_Tax)" "Total Deductions" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.COMBRD.FC_Net
"COMBRD.FC_Net" "Net Due Amount" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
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
ON END-ERROR OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
  APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN PL_Cancel = no.
   RUN CreateRecord.
   IF RETURN-VALUE = "ERROR" THEN 
      ASSIGN PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Maximum
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Maximum Main-Dlg
ON CHOOSE OF Bn_Maximum IN FRAME Main-Dlg /* Grant Maximum */
DO:
   ASSIGN LD_FC_Advance = LD_MaxAdvAmt.
   DISPLAY LD_FC_Advance
      WITH FRAME {&FRAME-NAME}.
   APPLY "ENTRY" TO LD_FC_Advance.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Help Main-Dlg
ON CHOOSE OF Btn_Help IN FRAME Main-Dlg /* Help */
OR HELP OF FRAME {&FRAME-NAME}
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type Main-Dlg
ON LEAVE OF CB_Type IN FRAME Main-Dlg /* Adv. Type */
DO:
  IF CB_Type = "" THEN  RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type Main-Dlg
ON VALUE-CHANGED OF CB_Type IN FRAME Main-Dlg /* Adv. Type */
DO:
  ASSIGN {&self-name} .
  IF AVAIL Combrd THEN DO:
      IF Combrd.BRDCateg <> "" AND CB_Type <> Combrd.BRDCateg  AND cb_type <> "" THEN
         MESSAGE "You choose to grant "  + ( IF Combrd.BRDCateg = "L" THEN "Life" ELSE "Non Life" )  +
             " Advance on Commission "  + CHR(10) + "and now you're changing it to " + ( IF CB_type = "L" THEN "Life !!!" ELSE "Non Life !!!" ) 
          VIEW-AS ALERT-BOX WARNING .
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_CurCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CurCode Main-Dlg
ON LEAVE OF LC_CurCode IN FRAME Main-Dlg /* C/Y */
DO:
   ASSIGN LC_CurCode
          LC_Cur_Code = LC_CurCode.
   RUN lib\GetCYDes.p (LC_CurCode, yes, OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LC_CYDesc2 = ENTRY(2, LC_Work)
          LC_CYDesc  = LC_CYDesc2
          LC_CYDesc1 = LC_CYDesc
          LC_Deductions = " Deductions /" + LC_CYDesc.
   DISPLAY LC_CYDesc LC_CYDesc1 LC_CYDesc2
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_OtherDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_OtherDesc Main-Dlg
ON LEAVE OF LC_OtherDesc IN FRAME Main-Dlg
DO:
  ASSIGN {&SELF-NAME}  .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FC_Advance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FC_Advance Main-Dlg
ON LEAVE OF LD_FC_Advance IN FRAME Main-Dlg /* Amount */
DO:
   ASSIGN LD_FC_Advance
          LD_FC_Payment = ROUND(LD_FC_Advance / LI_NbrMonths, 2).
   ASSIGN LL_No = YES.
   DISPLAY LD_FC_Payment
      WITH FRAME {&FRAME-NAME}.
   IF LD_FC_Advance = 0 THEN DO:
       ASSIGN LL_No = NO.
      MESSAGE "Advance Amount is Nill !" VIEW-AS ALERT-BOX ERROR .
       RETURN NO-APPLY.
   END.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_DueYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DueYear Main-Dlg
ON LEAVE OF LI_DueYear IN FRAME Main-Dlg
DO:
   ASSIGN LI_DueYear.
   IF LI_DueYear > 0 AND
      LI_DueYear < 100 THEN
      ASSIGN LI_DueYear = LI_DueYear + 1900
             LI_DueYear:SCREEN-VALUE = STRING(LI_DueYear, "9999").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NbrMonths
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NbrMonths Main-Dlg
ON LEAVE OF LI_NbrMonths IN FRAME Main-Dlg /* Over */
DO:
   ASSIGN LI_NbrMonths
          LL_NO = YES.
   IF LI_NbrMonths = 0 OR
      LI_NbrMonths > 12 THEN DO:
      MESSAGE "Invalid #Payments - Range is (0 to 12)"
         VIEW-AS ALERT-BOX ERROR.
      LL_NO = NO.
      RETURN NO-APPLY.
   END.
   ASSIGN LD_FC_Advance.
   IF LD_FC_Advance <> 0 THEN DO:
        ASSIGN LD_FC_Payment = ROUND(LD_FC_Advance / LI_NbrMonths, 2).
        DISPLAY LD_FC_Payment
           WITH FRAME {&FRAME-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ENTRY OF MAIN-BRW IN FRAME Main-Dlg
DO:
    /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON RETURN OF MAIN-BRW IN FRAME Main-Dlg
DO:
   APPLY "ENTRY" TO LI_DueMonth.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ROW-DISPLAY OF MAIN-BRW IN FRAME Main-Dlg
DO:
  IF LL_LNLCFLow THEN DO:
     IF ComBrd.BRDCateg = "L" THEN
        ASSIGN ComBrd.FC_Net:BGCOLOR IN BROWSE MAIN-Brw  = 12 .
     ELSE
        ASSIGN ComBrd.FC_Net:BGCOLOR IN BROWSE MAIN-BRW  = ?  .
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF NOT LL_No THEN DO:
       REPOSITION MAIN-BRW TO RECID RECID(COMBRD).
       RETURN "".
   END.
   IF AVAILABLE COMBRD THEN DO:
      ASSIGN LC_Cur_Code   = COMBRD.Cur_Code
             LC_CurCode    = COMBRD.Cur_Code
             LC_CYDesc     = CURRENCY.Cur_Short
             LC_CYDesc1    = LC_CYDesc
             LC_Deductions = " Deductions /" + LC_CYDesc
             LD_FC_Advance = 0.00
             LD_FC_Payment = 0.00
             LD_MaxAdvAmt  = (IF COMBRD.FC_Net > 0
                                 THEN ROUND(COMBRD.FC_Net * MINIMUM(LD_MaxAdvRate, 100) / 100,0)
                                 ELSE 0.00) .
            IF LL_LNLCFLow THEN cb_type       = Combrd.BrdCateg  .

      DISPLAY LC_CYDesc  LC_CYDesc1
              LC_CurCode LC_CYDesc2
              LD_MaxAdvAmt
              LD_FC_Advance
              LD_FC_Payment
              {&LIST-3}
         WITH FRAME {&FRAME-NAME}.

      IF LL_LNLCFLow THEN DISPLAY cb_type WITH FRAME {&FRAME-NAME}.

      /*
      IF LD_MaxAdvAmt > 0 OR
         {&NO-MAX-ADV} THEN
         ASSIGN Btn_OK:SENSITIVE        = yes
                Bn_Maximum:SENSITIVE    = yes
                LD_FC_Advance:SENSITIVE = yes
                LI_DueMonth:SENSITIVE   = yes
                LI_DueYear:SENSITIVE    = yes.
      ELSE DO:
         ASSIGN Btn_OK:SENSITIVE        = no
                Bn_Maximum:SENSITIVE    = no 
                LD_FC_Advance:SENSITIVE = no
                LI_DueMonth:SENSITIVE   = no
                LI_DueYear:SENSITIVE    = no.
      END.
      */
   END.
   ELSE DO:
      ASSIGN LC_CurCode = ""
             LC_CYDesc2 = ""
             LC_CYDesc  = ""
             LC_CYDesc1 = ""
             LC_CurCode:SENSITIVE = yes.
      DISPLAY LC_CurCode LC_CYDesc2 LC_CYDesc LC_CYDesc1
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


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
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "NO-LC-CY".
   ASSIGN LI_CurDec = INTEGER(ENTRY(3,LC_Work))
          PL_Cancel = yes.
   IF AGENTS.Agt_Tax THEN DO:
      RUN lib\GetParam.p ("{&SYSTEM-INI}", "TAX-ON-COMMIS", OUTPUT LC_WORK).
          IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
          ASSIGN LD_AgtTaxRate = DECIMAL(LC_WORK).
   END.
   RUN lib\GetParam.p ("{&SYSTEM-INI}", "ADV-ON-COMMIS", OUTPUT LC_WORK).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
       ASSIGN LD_MaxAdvRate = DECIMAL(LC_WORK).   
   
   RUN lib\SysParam.p ("_SYSTEM.INI", "LNLCFLOW", OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN LL_LNLCFLow = NO.
   ELSE LL_LNLCFLow = (LC_Work = "yes").

   RUN lib\GetAName.p (AGENTS.Agt_Code, no, Output LC_AgtName).
   RUN lib\GetFull.p  ("Agent Type", AGENTS.Agt_Type, "0", no, OUTPUT LC_AgtType).
   RUN lib\GetFull.p  ("Agent Area", AGENTS.Agt_Area, "0", no, OUTPUT LC_AgtArea).
   FIND LAST B-COMADV NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-COMADV THEN
      ASSIGN LI_Work = 1.
   ELSE
      ASSIGN LI_Work = B-COMADV.AdvSerNo + 1.
   RUN lib\CanDoIt.p  ("AGTBORD", "ADVANCE/MAX", OUTPUT LL_OverMaxCom).
   ASSIGN FRAME Main-Dlg:TITLE = "Advance on Commissions for: " + LC_AgtName
          LC_Cur_Code          = ""
          LC_CYDesc            = ""
          LC_CYDesc1           = ""
          PL_Cancel            = no
          LD_FC_Advance        = 0.00
          LD_MaxAdvAmt         = 0.00
          LD_Today             = TODAY
          LI_AdvSerNo          = LI_Work
          LI_DueMonth          = MONTH(TODAY)
          LI_DueYear           = YEAR(TODAY)
          LI_YearMonth         = (LI_DueYear * 100) + LI_DueMonth.

   EMPTY TEMP-TABLE  T-Comfile . 
   IF LL_LNLCFLow THEN DO:
      FOR EACH COMFILE WHERE COMFILE.Agt_Code = AGENTS.Agt_Code
                         AND COMFILE.ComValue >= LI_YearMonth NO-LOCK :
          CREATE T-Comfile .
          BUFFER-COPY Comfile TO T-comfile  .
          ASSIGN T-Comfile.ComCateg = "N" .
          IF LOOKUP (COMFILE.Rectype , "3,6") = 0 THEN DO:
             FIND SubFyl WHERE SUBFYL.Sub_SerNo = COMFILE.ComSerNo NO-LOCK  NO-ERROR .
             IF AVAIL Subfyl THEN DO:
                FIND Product WHERE Product.Product = Subfyl.Product NO-LOCK NO-ERROR .
                IF AVAIL Product THEN
                   T-ComFile.ComCateg = IF product.Category <> "L" THEN "N" ELSE product.Category .
             END.
          END.
          ELSE DO:
             FIND COMADV WHERE COMADV.AdvSerNo  = COMFILE.ComSerNo NO-LOCK NO-ERROR.
             IF AVAIL COMADV THEN DO:
                IF NUM-ENTRIES (ComAdv.AdjDetails,"|") >= 3 THEN DO:
                   T-ComFile.ComCateg = IF TRIM (ENTRY (3,COMADV.Adjdetails,"|")) <> "L"  THEN "N" ELSE "L" .
                END.
             END.
          END.
      END. 
      FOR EACH T-Comfile WHERE T-Comfile.Agt_Code = AGENTS.Agt_Code
                           AND T-Comfile.ComValue >= LI_YearMonth NO-LOCK
               BREAK BY T-Comfile.ComCateg BY T-Comfile.Cur_Code :
           IF FIRST-OF(T-Comfile.ComCateg) OR FIRST-OF(T-Comfile.Cur_Code)  THEN DO:
              CREATE COMBRD.
              ASSIGN COMBRD.BordSerNo = INTEGER(T-Comfile.Cur_Code)
                     COMBRD.Agt_Code  = AGENTS.Agt_Code
                     COMBRD.BrdDate   = LI_YearMonth
                     COMBRD.Cur_Code  = T-Comfile.Cur_Code 
                     COMBRD.BrdCateg  = T-Comfile.ComCateg .
           END.
           CASE T-Comfile.RecType:
                WHEN "3" THEN ASSIGN COMBRD.FC_Adjustment = COMBRD.FC_Adjustment + T-Comfile.FC_ComAmt.
                WHEN "4" THEN ASSIGN COMBRD.FC_StpTax     = COMBRD.FC_StpTax     + T-Comfile.FC_ComAmt.
                WHEN "6" THEN ASSIGN COMBRD.FC_Advance    = COMBRD.FC_Advance    + T-Comfile.FC_ComAmt.
                OTHERWISE     ASSIGN COMBRD.FC_TotCom     = COMBRD.FC_TotCom     + T-Comfile.FC_ComAmt
                                     COMBRD.FC_Discount   = COMBRD.FC_Discount   + T-Comfile.FC_Discount.
           END CASE.
           IF LAST-OF(T-Comfile.ComCateg) OR LAST-OF(T-Comfile.Cur_Code) THEN DO:
              RUN lib\GetCYDes.p (T-Comfile.Cur_Code, no, OUTPUT LC_Work).
              IF RETURN-VALUE = "ERROR" THEN RETURN "NO-FC-CY".
              ASSIGN LI_CurDec = INTEGER(ENTRY(3,LC_Work)).
              IF AGENTS.Agt_Tax AND 
                 COMBRD.FC_TotCom > 0 THEN
                 ASSIGN COMBRD.FC_Tax = - ROUND(COMBRD.FC_TotCom * LD_AgtTaxRate / 100, LI_CurDec).
              ASSIGN COMBRD.FC_Net = COMBRD.FC_TotCom  + COMBRD.FC_Adjustment +
                                     COMBRD.FC_Advance + COMBRD.FC_Discount +
                                     COMBRD.FC_StpTax  + COMBRD.FC_Tax.
           END.
     END.
   END.
   ELSE DO: /*with no Life/N life*/
     FOR EACH COMFILE WHERE COMFILE.Agt_Code = AGENTS.Agt_Code
                        AND COMFILE.ComValue >= LI_YearMonth NO-LOCK
              BREAK BY COMFILE.Cur_Code:
           IF FIRST-OF(COMFILE.Cur_Code) THEN DO:
              CREATE COMBRD.
              ASSIGN COMBRD.BordSerNo = INTEGER(COMFILE.Cur_Code)
                     COMBRD.Agt_Code  = AGENTS.Agt_Code
                     COMBRD.BrdDate   = LI_YearMonth
                     COMBRD.Cur_Code  = COMFILE.Cur_Code.
           END.
           CASE COMFILE.RecType:
                WHEN "3" THEN ASSIGN COMBRD.FC_Adjustment = COMBRD.FC_Adjustment + COMFILE.FC_ComAmt.
                WHEN "4" THEN ASSIGN COMBRD.FC_StpTax     = COMBRD.FC_StpTax     + COMFILE.FC_ComAmt.
                WHEN "6" THEN ASSIGN COMBRD.FC_Advance    = COMBRD.FC_Advance    + COMFILE.FC_ComAmt.
                OTHERWISE     ASSIGN COMBRD.FC_TotCom     = COMBRD.FC_TotCom     + COMFILE.FC_ComAmt
                                 COMBRD.FC_Discount   = COMBRD.FC_Discount   + COMFILE.FC_Discount.
           END CASE.
           IF LAST-OF(COMFILE.Cur_Code) THEN DO:
              RUN lib\GetCYDes.p (COMFILE.Cur_Code, no, OUTPUT LC_Work).
              IF RETURN-VALUE = "ERROR" THEN RETURN "NO-FC-CY".
              ASSIGN LI_CurDec = INTEGER(ENTRY(3,LC_Work)).
              IF AGENTS.Agt_Tax AND 
                 COMBRD.FC_TotCom > 0 THEN
                 ASSIGN COMBRD.FC_Tax = - ROUND(COMBRD.FC_TotCom * LD_AgtTaxRate / 100, LI_CurDec).
              ASSIGN COMBRD.FC_Net = COMBRD.FC_TotCom  + COMBRD.FC_Adjustment +
                                     COMBRD.FC_Advance + COMBRD.FC_Discount +
                                     COMBRD.FC_StpTax  + COMBRD.FC_Tax.
           END.
     END.
   END.
   FIND FIRST COMBRD NO-LOCK NO-ERROR.
   IF NOT AVAILABLE COMBRD AND
      NOT({&NO-MAX-ADV}) THEN DO:
      MESSAGE "Agent has no Pending Commission Records" SKIP(1)
              "Therefore, an Advance on Commission is" SKIP
              "                not Possible for Now."
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "Advance / Commission Denied".
      ASSIGN PL_Cancel = yes.
      RETURN.
   END.
   LL_Work = no.
   IF {&NO-MAX-ADV} THEN
      ASSIGN LL_Work = yes
             LD_MaxAdvRate = 100.00.
   RUN enable_UI.
   IF {&NO-MAX-ADV} THEN
      LD_MaxAdvRate = 999999.99.
   IF NOT AGENTS.Agt_Tax THEN
      HIDE LD_AgtTaxRate IN FRAME {&FRAME-NAME}.
      
   GET FIRST MAIN-BRW NO-LOCK.
   IF AVAILABLE COMBRD THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(COMBRD) NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      ASSIGN LC_CurCode = ""
             LC_CurCode:SENSITIVE = yes.
      APPLY "ENTRY" TO LC_CurCode.
   END.
   IF NOT LL_LNLCFLow THEN
      CB_Type:HIDDEN = TRUE .

   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRecord Main-Dlg 
PROCEDURE CreateRecord :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_LogMsg     AS CHAR         NO-UNDO.
DEF VAR LC_Details    AS CHAR         NO-UNDO.
DEF VAR i             AS INT          NO-UNDO.
DEF VAR LD_LC_Payment AS DEC          NO-UNDO.
DEF VAR LI_PayYear    AS INT          NO-UNDO.
DEF VAR LI_PayMonth   AS INT          NO-UNDO.

ADV-COM:
DO TRANSACTION
   ON ERROR  UNDO ADV-COM, RETURN "ERROR"
   ON ENDKEY UNDO ADV-COM, RETURN "ERROR"
   ON STOP   UNDO ADV-COM, RETURN "ERROR"
   ON QUIT   UNDO ADV-COM, RETURN "ERROR"
   WITH FRAME Main-Dlg:
   
   ASSIGN LC_Details = "Payable over " + Trim(String(LI_NbrMonths,">9")) + 
                       " month(s) Starting " + STRING(LI_DueMonth,"99") + "/" +
                       STRING(LI_DueYear, "9999").
          LC_LogMsg = "Adv/Com. to (" + AGENTS.Agt_Code + ") Amount: " +
                      LC_CYDesc + " " + Trim(String(LD_FC_Advance,">>>>>>>>9.99<")) + 
                      " Payable over: " + Trim(String(LI_NbrMonths,">9")) + " month(s).".
   FIND LAST B-COMADV EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-COMADV THEN
      ASSIGN LI_Work = 1.
   ELSE
      ASSIGN LI_Work = B-COMADV.AdvSerNo + 1.
   
   CREATE COMADV.
   ASSIGN COMADV.AdvSerNo    = LI_Work
          COMADV.Agt_Code    = AGENTS.Agt_Code
          COMADV.AdjDetails  = LC_Details + "|" + LC_OtherDesc + IF LL_LNLCFLow THEN "|" + CB_Type ELSE "" 
          COMADV.AdvDate     = TODAY
          COMADV.RecType     = "0"    /* Advance */
          COMADV.AdvStatus   = "U"
          COMADV.Cur_Code    = LC_Cur_Code
          COMADV.DueMonth    = LI_DueMonth
          COMADV.DueYear     = LI_DueYear
          COMADV.FC_Advance  = LD_FC_Advance
          COMADV.LC_Advance  = ROUND(COMADV.FC_Advance * LD_Rate, LI_LCDec)
          LD_LC_Payment      = ROUND(LD_FC_Payment     * LD_Rate, LI_LCDec)
          LI_PayYear         = LI_DueYear
          LI_PayMonth        = LI_DueMonth - 1.
   
   DO i = 1 TO LI_NbrMonths:
      IF LI_PayMonth = 12 THEN
         ASSIGN LI_PayMonth = 1
                LI_PayYear  = LI_PayYear + 1.
      ELSE
         ASSIGN LI_PayMonth = LI_PayMonth + 1.

      CREATE COMFILE.
      ASSIGN COMFILE.Agt_Code    = COMADV.Agt_Code
             COMFILE.ComValue    = (LI_PayYear * 100) + LI_PayMonth
             COMFILE.Cur_Code    = COMADV.Cur_Code
             COMFILE.RecType     = "6"    /* Advance */
             COMFILE.ComSerNo    = COMADV.AdvSerNo
             COMFILE.ComStatus   = "U"
             COMFILE.FC_ComAmt   = - LD_FC_Payment
             COMFILE.LC_ComAmt   = - LD_LC_Payment
             COMFILE.FC_Discount = 0.00
             COMFILE.LC_Discount = 0.00
             COMFILE.ComRate     = 0.00
             COMFILE.OvrRate     = 0.00
             COMFILE.IntRate     = 0.00
             COMFILE.AppliedRate = 0.00
             COMFILE.PolYear     = -1                                       
             COMFILE.PolDuration = 0
             COMFILE.ComType     = ""
             COMFILE.SrcAgt      = COMADV.Agt_Code.
   END.
   CREATE UNPAID.
   ASSIGN UNPAID.ReferCode      = "ADV#"
          UNPAID.SerialNo       = COMADV.AdvSerNo
          UNPAID.Agt_Code       = COMADV.Agt_Code
          UNPAID.Cur_Code       = COMADV.Cur_Code
          UNPAID.PIN            = AGENTS.PIN
          UNPAID.PINSeq         = 0
          UNPAID.Prm_Status     = "U"
          UNPAID.ReferNo        = COMADV.AdvSerNo
          UNPAID.CollectorCode  = "$ADV"
          UNPAID.TotalFC        = - COMADV.FC_Advance
          UNPAID.TotalLC        = - COMADV.LC_Advance
          UNPAID.DueDate        = TODAY
          UNPAID.Product        = ""
          UNPAID.Policy_No      = 0
          UNPAID.Col_Code       = ""
          UNPAID.UnclearedFC    = 0.00
          UNPAID.UnclearedLC    = 0.00
          UNPAID.PaidDate       = ?
          UNPAID.PaidFC         = 0.00
          UNPAID.PaidLC         = 0.00
          UNPAID.DiffXchng      = 0.00 .
          
    RUN SYSLOG   IN DQ-LIB1 (LC_LogMsg).
    RUN DBSysLog IN DQ-LIB1 ("ACC", "ADV-COM", 10, LC_LogMsg).
END.
RETURN "".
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
  DISPLAY LC_AgtName LD_AgtTaxRate LC_AgtType LC_AgtArea LD_MaxAdvRate 
          LC_Deductions LD_Today LC_CurCode LC_CYDesc2 CB_Type LI_AdvSerNo 
          LC_CYDesc LD_FC_Advance LI_DueMonth LI_DueYear LI_NbrMonths 
          LD_FC_Payment LD_MaxAdvAmt LC_CYDesc1 LC_OtherDesc LC_BrwHdr 
      WITH FRAME Main-Dlg.
  IF AVAILABLE AGENTS THEN 
    DISPLAY AGENTS.Agt_Code AGENTS.PIN AGENTS.Agt_Status AGENTS.Agt_Tax 
      WITH FRAME Main-Dlg.
  IF AVAILABLE COMBRD THEN 
    DISPLAY COMBRD.FC_Tax COMBRD.FC_Advance COMBRD.FC_Adjustment 
          COMBRD.FC_Discount COMBRD.FC_StpTax 
      WITH FRAME Main-Dlg.
  ENABLE MAIN-BRW CB_Type Bn_Maximum LD_FC_Advance LI_DueMonth LI_DueYear 
         LI_NbrMonths LC_OtherDesc Btn_OK Btn_Cancel Btn_Help 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SignForIt Main-Dlg 
PROCEDURE SignForIt :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_LogMsg AS CHAR NO-UNDO.

DO WITH FRAME Main-Dlg:
    IF GC_CoDir = "AROPE" THEN DO:
       ASSIGN LC_LogMsg = "Signature to Grant an Advance / Commission to: (" + AGENTS.Agt_Code +
                          ") of " + LC_CYDesc + " " + Trim(String(LD_FC_Advance,">>>,>>>,>>9.99<")) +
                          " that is > " +
                          LC_CYDesc + " " + Trim(String(LD_MaxAdvAmt,">>>,>>>,>>9.99<")) + " as Max.".
       RUN lib\Signatur.p ("ADV/COM", LC_LogMsg).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    END.
    ELSE DO:
       IF NOT LL_OverMaxCom THEN DO:
          MESSAGE "You're Not Allowed to Grant more than the Maximum Advance Amount" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
       MESSAGE "ATTENTION!" SKIP(1)
               "You're Granting More than the Maximum Advance Amount" SKIP(1)
               "              Would you Still like to Proceed?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "ýPlease Confirm..."
        UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN "ERROR".
    END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Dlg 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LL_OK     AS LOG   NO-UNDO.
DEF VAR LC_Errors AS CHAR  NO-UNDO.
DEF VAR LC_CRLF   AS CHAR  NO-UNDO.

DO WITH FRAME Main-Dlg:  
   ASSIGN LC_CRLF   = chr(13) + chr(10)
          LL_OK     = yes
          LC_Errors = ""
          {&LIST-2}.
   
   /* Validate Entered Data */
   
   RUN lib\GetCYDes.p (LC_Cur_Code, no, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Invalid Currency Code"
             LL_OK     = no.
   ELSE DO:
      RUN lib\GetCYRat.p (TODAY, LC_Cur_Code, OUTPUT LD_Rate).
      IF RETURN-VALUE = "ERROR" THEN 
         ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- C/Y Rates are not up-to-date"
                LL_OK     = no.
   END.

   IF LI_NbrMonths = 0 OR 
      LI_NbrMonths > 12 THEN
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Invalid Nbr of Payments"
             LL_OK     = no.

   IF LI_DueMonth = 0 OR 
      LI_DueMonth > 12 THEN
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Invalid Bordereau Month"
             LL_OK     = no.
   ELSE DO:
      IF LI_DueYear = 0 OR
         LI_DueYear < YEAR(TODAY) THEN
         ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Invalid Bordereau Year"
                LL_OK     = no.
      ELSE DO:
         IF ((LI_DueYear * 100) + LI_DueMonth) <
            ((YEAR(TODAY) * 100) + MONTH(TODAY)) THEN
            ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Invalid Bordereau Date"
                   LL_OK     = no.
      END.
   END.
   IF LD_FC_Advance = 0 THEN 
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Advance Amount is NIL"
             LL_OK     = no.

   IF LD_FC_Advance > LD_MaxAdvAmt THEN DO:
      RUN SignForIt.
      IF RETURN-VALUE = "ERROR" THEN 
         ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- You may Not Exceed Maximum Amount"
                LL_OK     = no.
   END.      

   IF CB_Type  = "" AND LL_LNLCFLow THEN 
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Advance Type Life/Non Life Should be Specified"
             LL_OK     = no.

   IF NOT LL_OK THEN DO:
      ASSIGN LC_ERRORS = SUBSTR(LC_Errors,3).
      MESSAGE LC_Errors
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Correct Error(s) and Retry".
      RETURN "ERROR".
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION Get_Com_Categ Main-Dlg 
FUNCTION Get_Com_Categ RETURNS CHARACTER
  ( /* parameter-definitions */ ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
IF LL_LNLCFLow THEN DO:
  IF COMBRD.BRDCateg = "L" then 
     RETURN "Life"  .
   ELSE 
     RETURN "Non Life" .
END.
RETURN "".   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

