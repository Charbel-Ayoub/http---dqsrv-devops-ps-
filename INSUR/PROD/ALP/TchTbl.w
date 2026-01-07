&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-TCHDPND NO-UNDO LIKE TCHDPND.
DEFINE SHARED TEMP-TABLE T-TCHTBL NO-UNDO LIKE TCHTBL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: Acc\Gl\TchTbl.w
Description: Technical Tables
 Parameters: None
     Author: J.Roukoz
    Created: 10/01/02 
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\getprog.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER  PI_SERNO   AS INT NO-UNDO.
&ELSE
DEF VAR PI_SERNO   AS INT NO-UNDO.
FIND LAST POLCOM WHERE POLCOM.PRODUCT = "GHA" NO-LOCK NO-ERROR.
ASSIGN PI_SERNO = POLCOM.POL_SERNO.
&ENDIF

/* Local Variable Definitions ---                                       */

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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME ANN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-TCHTBL T-TCHDPND

/* Definitions for BROWSE ANN-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ANN-BRW T-TCHTBL.Year_Seq T-TCHTBL.Age[1] ~
T-TCHTBL.Annuity_MinCashValue T-TCHTBL.MinCashValue ~
T-TCHTBL.Annuity_P1CashValue T-TCHTBL.P1_CashValue ~
T-TCHTBL.Annuity_P2CashValue T-TCHTBL.P2_CashValue T-TCHTBL.WL_Min_Amt ~
T-TCHTBL.WL_P1_Amt T-TCHTBL.WL_P2_Amt T-TCHTBL.InvMinCashValue ~
T-TCHTBL.InvP1_CashValue T-TCHTBL.InvP2_CashValue 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ANN-BRW 
&Scoped-define QUERY-STRING-ANN-BRW FOR EACH T-TCHTBL ~
      WHERE T-TCHTBL.Annuity_MinCashValue <> 0 or T-TCHTBL.WL_Min_Amt <> 0 NO-LOCK
&Scoped-define OPEN-QUERY-ANN-BRW OPEN QUERY ANN-BRW FOR EACH T-TCHTBL ~
      WHERE T-TCHTBL.Annuity_MinCashValue <> 0 or T-TCHTBL.WL_Min_Amt <> 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ANN-BRW T-TCHTBL
&Scoped-define FIRST-TABLE-IN-QUERY-ANN-BRW T-TCHTBL


/* Definitions for BROWSE DPND-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-DPND-BRW T-TCHDPND.Year_Seq T-TCHDPND.Dp_Seq ~
T-TCHDPND.Dp_Age T-TCHDPND.Dp_MinUniversity T-TCHDPND.Dp_P1_University ~
T-TCHDPND.Dp_P2_University T-TCHDPND.Dp_Schooling T-TCHDPND.Dp_SchoolTrm ~
T-TCHDPND.Dp_TotSchooling 
&Scoped-define ENABLED-FIELDS-IN-QUERY-DPND-BRW 
&Scoped-define QUERY-STRING-DPND-BRW FOR EACH T-TCHDPND ~
      WHERE T-TCHDPND.Station_No = Lc_Station AND ~
T-TCHDPND.TCH_OPTION = LC_OPTION ~
 ~
 NO-LOCK ~
    BY T-TCHDPND.Dp_Seq ~
       BY T-TCHDPND.Year_Seq
&Scoped-define OPEN-QUERY-DPND-BRW OPEN QUERY DPND-BRW FOR EACH T-TCHDPND ~
      WHERE T-TCHDPND.Station_No = Lc_Station AND ~
T-TCHDPND.TCH_OPTION = LC_OPTION ~
 ~
 NO-LOCK ~
    BY T-TCHDPND.Dp_Seq ~
       BY T-TCHDPND.Year_Seq.
&Scoped-define TABLES-IN-QUERY-DPND-BRW T-TCHDPND
&Scoped-define FIRST-TABLE-IN-QUERY-DPND-BRW T-TCHDPND


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-TCHTBL.Year_Seq T-TCHTBL.Age[1] ~
T-TCHTBL.CvrA_Amt T-TCHTBL.CvrE_Amt T-TCHTBL.Premium T-TCHTBL.CumulPrm ~
T-TCHTBL.MinCashValue T-TCHTBL.P1_CashValue T-TCHTBL.P2_CashValue ~
T-TCHTBL.RiskPrem T-TCHTBL.Fees T-TCHTBL.Acquisition T-TCHTBL.Allocation ~
T-TCHTBL.FrqPrm T-TCHTBL.DTH_Rate T-TCHTBL.PTD_Rate ~
T-TCHTBL.SumAtRiskDth[1] T-TCHTBL.SumAtRiskPTD[1] T-TCHTBL.CvrB_Amt ~
T-TCHTBL.CvrB_Mth T-TCHTBL.CvrC_Disc T-TCHTBL.CvrC_Tot T-TCHTBL.CvrC_Period ~
T-TCHTBL.CvrE_TOT T-TCHTBL.CvrE_Period T-TCHTBL.ACC_Rate T-TCHTBL.War_Rate ~
T-TCHTBL.InvAmount T-TCHTBL.InvFees T-TCHTBL.InvMinCashValue ~
T-TCHTBL.InvP1_CashValue T-TCHTBL.InvP2_CashValue T-TCHTBL.SumAtRiskAcc[1] ~
T-TCHTBL.SumAtRiskWar[1] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-TCHTBL ~
      WHERE T-TCHTBL.Premium > 0  ~
/*T-TCHTBL.Station_No = Lc_Station ~
AND T-TCHTBL.Tch_Opt    = LC_OPTION ~
and (T-TCHTBL.AGE[1] <> 0 OR T-TCHTBL.AGE[2] <> 0) ~
AND T-TCHTBL.Premium > 0*/ NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-TCHTBL ~
      WHERE T-TCHTBL.Premium > 0  ~
/*T-TCHTBL.Station_No = Lc_Station ~
AND T-TCHTBL.Tch_Opt    = LC_OPTION ~
and (T-TCHTBL.AGE[1] <> 0 OR T-TCHTBL.AGE[2] <> 0) ~
AND T-TCHTBL.Premium > 0*/ NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-TCHTBL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-TCHTBL


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-ANN-BRW}~
    ~{&OPEN-QUERY-DPND-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Reports Btn_OK MAIN-BRW ANN-BRW DPND-BRW 
&Scoped-Define DISPLAYED-FIELDS SMAALP.AcqRates SMAALP.AcqEntry ~
SMAALP.ComRates SMAALP.ComEntry 
&Scoped-define DISPLAYED-TABLES SMAALP
&Scoped-define FIRST-DISPLAYED-TABLE SMAALP
&Scoped-Define DISPLAYED-OBJECTS CB_Option LC_Station LC_POL_ACC_NO 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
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

DEFINE VARIABLE CB_Option AS CHARACTER FORMAT "X(10)":U 
     LABEL "&Option" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 21.8 BY 1 TOOLTIP "Select Option" NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_INSURED AS CHARACTER FORMAT "X(256)":U 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_POL_ACC_NO AS CHARACTER FORMAT "X(30)" 
     VIEW-AS FILL-IN 
     SIZE 44.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 44 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 12.8 BY 1.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ANN-BRW FOR 
      T-TCHTBL SCROLLING.

DEFINE QUERY DPND-BRW FOR 
      T-TCHDPND SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      T-TCHTBL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ANN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ANN-BRW Main-Dlg _STRUCTURED
  QUERY ANN-BRW DISPLAY
      T-TCHTBL.Year_Seq FORMAT ">>9":U
      T-TCHTBL.Age[1] FORMAT ">>9":U
      T-TCHTBL.Annuity_MinCashValue FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.MinCashValue FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.Annuity_P1CashValue FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.P1_CashValue FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.Annuity_P2CashValue FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.P2_CashValue FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.WL_Min_Amt COLUMN-LABEL "Annuity MinValue" FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.WL_P1_Amt COLUMN-LABEL "Annuity Proj 1 Value" FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.WL_P2_Amt COLUMN-LABEL "Proj 2 CashValue" FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.InvMinCashValue COLUMN-LABEL "MinCash Value" FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.InvP1_CashValue COLUMN-LABEL "Proj 1 CashValue" FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.InvP2_CashValue COLUMN-LABEL "Proj 1 CashValue" FORMAT ">>>,>>>,>>>,>>9.99":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142.6 BY 4.52
         FGCOLOR 1 FONT 8.

DEFINE BROWSE DPND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DPND-BRW Main-Dlg _STRUCTURED
  QUERY DPND-BRW NO-LOCK DISPLAY
      T-TCHDPND.Year_Seq FORMAT ">>9":U
      T-TCHDPND.Dp_Seq COLUMN-LABEL "Dependent" FORMAT ">9":U
      T-TCHDPND.Dp_Age FORMAT ">>9":U
      T-TCHDPND.Dp_MinUniversity FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHDPND.Dp_P1_University FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHDPND.Dp_P2_University FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHDPND.Dp_Schooling FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHDPND.Dp_SchoolTrm FORMAT ">9":U
      T-TCHDPND.Dp_TotSchooling FORMAT ">>>,>>>,>>>,>>9.99":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 143 BY 4.48
         FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-TCHTBL.Year_Seq FORMAT ">>9":U
      T-TCHTBL.Age[1] FORMAT ">>9":U
      T-TCHTBL.CvrA_Amt FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.CvrE_Amt FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.Premium FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.CumulPrm FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.MinCashValue FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.P1_CashValue FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.P2_CashValue FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.RiskPrem COLUMN-LABEL "Risk Premium" FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.Fees FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.Acquisition COLUMN-LABEL "Acquisition" FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.Allocation COLUMN-LABEL "Allocation" FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.FrqPrm FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.DTH_Rate FORMAT ">>>9.999999":U
      T-TCHTBL.PTD_Rate FORMAT ">>>9.999999":U
      T-TCHTBL.SumAtRiskDth[1] FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.SumAtRiskPTD[1] FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.CvrB_Amt FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.CvrB_Mth FORMAT "->>9":U
      T-TCHTBL.CvrC_Disc FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.CvrC_Tot FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.CvrC_Period FORMAT ">>9":U
      T-TCHTBL.CvrE_TOT FORMAT ">>>,>>>,>>>,>>9.99":U
      T-TCHTBL.CvrE_Period FORMAT ">>9":U
      T-TCHTBL.ACC_Rate FORMAT ">>>9.999999":U
      T-TCHTBL.War_Rate FORMAT ">>>9.999999":U
      T-TCHTBL.InvAmount FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.InvFees FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.InvMinCashValue FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.InvP1_CashValue FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.InvP2_CashValue FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.SumAtRiskAcc[1] FORMAT "->>>,>>>,>>>,>>9.99":U
      T-TCHTBL.SumAtRiskWar[1] FORMAT "->>>,>>>,>>>,>>9.99":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142.6 BY 10.62
         FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_INSURED AT ROW 1.19 COL 12.4 COLON-ALIGNED
     LC_Product AT ROW 1.19 COL 84.8 COLON-ALIGNED
     Btn_Reports AT ROW 1.43 COL 132.4 HELP
          "Print Technical Tables"
     Btn_OK AT ROW 1.43 COL 138.4 HELP
          "Close Window"
     CB_Option AT ROW 2.33 COL 39.2 COLON-ALIGNED HELP
          "Select Option"
     LC_Station AT ROW 2.38 COL 12.4 COLON-ALIGNED
     LC_Cur AT ROW 2.38 COL 67 COLON-ALIGNED
     LC_POL_ACC_NO AT ROW 2.43 COL 84 COLON-ALIGNED NO-LABEL
     SMAALP.AcqRates AT ROW 3.76 COL 13.8 COLON-ALIGNED
          LABEL "Acquisition" FORMAT "X(50)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 48.2 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     SMAALP.AcqEntry AT ROW 3.76 COL 63.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 4 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     SMAALP.ComRates AT ROW 3.76 COL 85 COLON-ALIGNED
          LABEL "Commission" FORMAT "X(50)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 49.2 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     SMAALP.ComEntry AT ROW 3.76 COL 135.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 4 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     MAIN-BRW AT ROW 5.33 COL 2 HELP
          "Statement of A/c"
     ANN-BRW AT ROW 16.43 COL 2
     DPND-BRW AT ROW 21.19 COL 2 HELP
          "Dependent"
     RECT-4 AT ROW 1.24 COL 131.8
     SPACE(0.79) SKIP(23.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Technical Tables":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: T-TCHDPND T "SHARED" NO-UNDO ims TCHDPND
      TABLE: T-TCHTBL T "SHARED" NO-UNDO ims TCHTBL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW ComEntry Main-Dlg */
/* BROWSE-TAB ANN-BRW MAIN-BRW Main-Dlg */
/* BROWSE-TAB DPND-BRW ANN-BRW Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN SMAALP.AcqEntry IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SMAALP.AcqRates IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR COMBO-BOX CB_Option IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SMAALP.ComEntry IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SMAALP.ComRates IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Cur:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_INSURED IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_INSURED:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_POL_ACC_NO IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Product:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_Station IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME Main-Dlg     = 3.

/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ANN-BRW
/* Query rebuild information for BROWSE ANN-BRW
     _TblList          = "Temp-Tables.T-TCHTBL"
     _Where[1]         = "T-TCHTBL.Annuity_MinCashValue <> 0 or T-TCHTBL.WL_Min_Amt <> 0"
     _FldNameList[1]   = Temp-Tables.T-TCHTBL.Year_Seq
     _FldNameList[2]   = Temp-Tables.T-TCHTBL.Age[1]
     _FldNameList[3]   = Temp-Tables.T-TCHTBL.Annuity_MinCashValue
     _FldNameList[4]   = Temp-Tables.T-TCHTBL.MinCashValue
     _FldNameList[5]   = Temp-Tables.T-TCHTBL.Annuity_P1CashValue
     _FldNameList[6]   = Temp-Tables.T-TCHTBL.P1_CashValue
     _FldNameList[7]   = Temp-Tables.T-TCHTBL.Annuity_P2CashValue
     _FldNameList[8]   = Temp-Tables.T-TCHTBL.P2_CashValue
     _FldNameList[9]   > Temp-Tables.T-TCHTBL.WL_Min_Amt
"T-TCHTBL.WL_Min_Amt" "Annuity MinValue" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > Temp-Tables.T-TCHTBL.WL_P1_Amt
"T-TCHTBL.WL_P1_Amt" "Annuity Proj 1 Value" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > Temp-Tables.T-TCHTBL.WL_P2_Amt
"T-TCHTBL.WL_P2_Amt" "Proj 2 CashValue" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > Temp-Tables.T-TCHTBL.InvMinCashValue
"T-TCHTBL.InvMinCashValue" "MinCash Value" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > Temp-Tables.T-TCHTBL.InvP1_CashValue
"T-TCHTBL.InvP1_CashValue" "Proj 1 CashValue" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[14]   > Temp-Tables.T-TCHTBL.InvP2_CashValue
"T-TCHTBL.InvP2_CashValue" "Proj 1 CashValue" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE ANN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DPND-BRW
/* Query rebuild information for BROWSE DPND-BRW
     _TblList          = "Temp-Tables.T-TCHDPND"
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.T-TCHDPND.Dp_Seq|yes,Temp-Tables.T-TCHDPND.Year_Seq|yes"
     _Where[1]         = "T-TCHDPND.Station_No = Lc_Station AND
T-TCHDPND.TCH_OPTION = LC_OPTION

"
     _FldNameList[1]   = Temp-Tables.T-TCHDPND.Year_Seq
     _FldNameList[2]   > Temp-Tables.T-TCHDPND.Dp_Seq
"T-TCHDPND.Dp_Seq" "Dependent" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   = Temp-Tables.T-TCHDPND.Dp_Age
     _FldNameList[4]   = Temp-Tables.T-TCHDPND.Dp_MinUniversity
     _FldNameList[5]   = Temp-Tables.T-TCHDPND.Dp_P1_University
     _FldNameList[6]   = Temp-Tables.T-TCHDPND.Dp_P2_University
     _FldNameList[7]   = Temp-Tables.T-TCHDPND.Dp_Schooling
     _FldNameList[8]   = Temp-Tables.T-TCHDPND.Dp_SchoolTrm
     _FldNameList[9]   = Temp-Tables.T-TCHDPND.Dp_TotSchooling
     _Query            is OPENED
*/  /* BROWSE DPND-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-TCHTBL"
     _Options          = "NO-LOCK"
     _Where[1]         = "T-TCHTBL.Premium > 0 
/*T-TCHTBL.Station_No = Lc_Station
AND T-TCHTBL.Tch_Opt    = LC_OPTION
and (T-TCHTBL.AGE[1] <> 0 OR T-TCHTBL.AGE[2] <> 0)
AND T-TCHTBL.Premium > 0*/"
     _FldNameList[1]   = Temp-Tables.T-TCHTBL.Year_Seq
     _FldNameList[2]   = Temp-Tables.T-TCHTBL.Age[1]
     _FldNameList[3]   > Temp-Tables.T-TCHTBL.CvrA_Amt
"T-TCHTBL.CvrA_Amt" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-TCHTBL.CvrE_Amt
"T-TCHTBL.CvrE_Amt" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-TCHTBL.Premium
"T-TCHTBL.Premium" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-TCHTBL.CumulPrm
"T-TCHTBL.CumulPrm" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-TCHTBL.MinCashValue
"T-TCHTBL.MinCashValue" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-TCHTBL.P1_CashValue
"T-TCHTBL.P1_CashValue" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.T-TCHTBL.P2_CashValue
"T-TCHTBL.P2_CashValue" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > Temp-Tables.T-TCHTBL.RiskPrem
"T-TCHTBL.RiskPrem" "Risk Premium" "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > Temp-Tables.T-TCHTBL.Fees
"T-TCHTBL.Fees" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > Temp-Tables.T-TCHTBL.Acquisition
"T-TCHTBL.Acquisition" "Acquisition" "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > Temp-Tables.T-TCHTBL.Allocation
"T-TCHTBL.Allocation" "Allocation" "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[14]   > Temp-Tables.T-TCHTBL.FrqPrm
"T-TCHTBL.FrqPrm" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[15]   = Temp-Tables.T-TCHTBL.DTH_Rate
     _FldNameList[16]   = Temp-Tables.T-TCHTBL.PTD_Rate
     _FldNameList[17]   > Temp-Tables.T-TCHTBL.SumAtRiskDth[1]
"T-TCHTBL.SumAtRiskDth[1]" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[18]   > Temp-Tables.T-TCHTBL.SumAtRiskPTD[1]
"T-TCHTBL.SumAtRiskPTD[1]" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[19]   > Temp-Tables.T-TCHTBL.CvrB_Amt
"T-TCHTBL.CvrB_Amt" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[20]   > Temp-Tables.T-TCHTBL.CvrB_Mth
"T-TCHTBL.CvrB_Mth" ? "->>9" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[21]   > Temp-Tables.T-TCHTBL.CvrC_Disc
"T-TCHTBL.CvrC_Disc" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[22]   > Temp-Tables.T-TCHTBL.CvrC_Tot
"T-TCHTBL.CvrC_Tot" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[23]   = Temp-Tables.T-TCHTBL.CvrC_Period
     _FldNameList[24]   = Temp-Tables.T-TCHTBL.CvrE_TOT
     _FldNameList[25]   = Temp-Tables.T-TCHTBL.CvrE_Period
     _FldNameList[26]   = Temp-Tables.T-TCHTBL.ACC_Rate
     _FldNameList[27]   = Temp-Tables.T-TCHTBL.War_Rate
     _FldNameList[28]   > Temp-Tables.T-TCHTBL.InvAmount
"T-TCHTBL.InvAmount" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[29]   > Temp-Tables.T-TCHTBL.InvFees
"T-TCHTBL.InvFees" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[30]   > Temp-Tables.T-TCHTBL.InvMinCashValue
"T-TCHTBL.InvMinCashValue" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[31]   > Temp-Tables.T-TCHTBL.InvP1_CashValue
"T-TCHTBL.InvP1_CashValue" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[32]   > Temp-Tables.T-TCHTBL.InvP2_CashValue
"T-TCHTBL.InvP2_CashValue" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[33]   > Temp-Tables.T-TCHTBL.SumAtRiskAcc[1]
"T-TCHTBL.SumAtRiskAcc[1]" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[34]   > Temp-Tables.T-TCHTBL.SumAtRiskWar[1]
"T-TCHTBL.SumAtRiskWar[1]" ? "->>>,>>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
ON END-ERROR OF FRAME Main-Dlg /* Technical Tables */
DO:
  APPLY "GO" TO FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ANN-BRW
&Scoped-define SELF-NAME ANN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ANN-BRW Main-Dlg
ON VALUE-CHANGED OF ANN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE T-TCHTBL THEN DO:
      ASSIGN MAIN-REC = RECID(T-TCHTBL).
      {&OPEN-QUERY-DPND-BRW}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Reports Main-Dlg
ON CHOOSE OF Btn_Reports IN FRAME Main-Dlg /* Print */
DO:
  RUN GENERATE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Option Main-Dlg
ON VALUE-CHANGED OF CB_Option IN FRAME Main-Dlg /* Option */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_OPTION CB_OPTION}.
   RUN OPENQUERY.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   {&OPEN-QUERY-ANN-BRW}
   {&OPEN-QUERY-DPND-BRW}
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE T-TCHTBL THEN DO:
      ASSIGN MAIN-REC = RECID(T-TCHTBL).
   END.
   ELSE DO:
      ASSIGN MAIN-REC = ?.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ANN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".

IF PI_SERNO <> 0 THEN DO:
    FIND POLCOM WHERE POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "ERROR 1".
    
    FIND SMAALP WHERE SMAALP.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SMAALP THEN RETURN "ERROR 2".
    
    FIND ALPINS WHERE ALPINS.POL_SERNO = POLCOM.POL_SERNO
                  AND ALPINS.PIN       = POLCOM.INSPIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ALPINS THEN RETURN "ERROR 3".
    
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.INSPIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN RETURN "ERROR 4".
    
    FIND PRODUCT OF POLCOM NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR 5".
    
    FIND CURRENCY OF POLCOM NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR 6".
END.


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
   
   ASSIGN LC_STATION = GC_STATION
          LC_POL_ACC_NO = SMAALP.POL_ACC_NO + SMAALP.POL_CPT_NO.
   FOR EACH T-TCHTBL WHERE T-TCHTBL.Station_No = Lc_Station NO-LOCK
       BREAK BY T-TCHTBL.TCH_OPTION:
       IF FIRST-OF (T-TCHTBL.TCH_OPTION) THEN 
          ASSIGN LC_OPTION = LC_OPTION + "," + T-TCHTBL.TCH_OPTION.
   END.
   LC_OPTION = SUBSTR(LC_OPTION ,2).
   ASSIGN Cb_Option:PRIVATE-DATA = LC_OPTION + "|" + LC_OPTION
         {INCL\INICOMBO.I Cb_Option}
         LC_OPTION = ENTRY(1,LC_OPTION)
         {INCL\SETCOMBO.I LC_OPTION CB_OPTION}
         CB_OPTION:SCREEN-VALUE = CB_OPTION.
   
   RUN enable_UI.
   IF PI_SERNO <> 0 THEN DO:
      ASSIGN LC_INSURED = PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")"
             LC_Product = PRODUCT.PROD_DESC + " (" + POLCOM.PRODUCT + "-" + STRING(POLCOM.STR_NO) + ")"
             LC_Cur     = CURRENCY.Cur_Short.
                         /*CURRENCY.CUR_DESC + " (" + CURRENCY.CUR_CODE + ")".*/
      DISPLAY LC_INSURED LC_Product LC_Cur WITH FRAME {&FRAME-NAME}.
   END.
   IF LC_OPTION <> "" THEN ENABLE CB_OPTION WITH FRAME {&FRAME-NAME}.
/**********    MUST HIDE COLUMNS
               IF T-TCHTBL.DTH_COVR[1] <> "Y" THEN HIDE ....    **************/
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
        FOR EACH T-TCHTBL WHERE T-TCHTBL.Station_No = LC_Station
                            AND T-TCHTBL.Tch_Option = CB_Option  NO-LOCK.
            
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
  DISPLAY CB_Option LC_Station LC_POL_ACC_NO 
      WITH FRAME Main-Dlg.
  IF AVAILABLE SMAALP THEN 
    DISPLAY SMAALP.AcqRates SMAALP.AcqEntry SMAALP.ComRates SMAALP.ComEntry 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Reports Btn_OK MAIN-BRW ANN-BRW DPND-BRW 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     prints the selected statement of account
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Main-Dlg 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   OPEN QUERY MAIN-BRW
        FOR EACH T-TCHTBL WHERE T-TCHTBL.Station_No = Lc_Station
                            AND T-TCHTBL.Tch_Opt    = LC_OPTION  NO-LOCK.
            IF MAIN-REC = ? THEN DO:
               GET FIRST MAIN-BRW NO-LOCK.
               IF AVAILABLE T-TCHTBL THEN  
                  MAIN-REC = RECID(T-TCHTBL).
       END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
/*   APPLY "ENTRY" TO MAIN-BRW.*/
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

