&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN
       FIELD RBALUNIT AS DEC
       FIELD RBALVALUE AS DEC
       FIELD RBRVALUE AS DEC
       field proflos as dec
       field detdesc as char.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\gl\ACSOA.w
Description: 3rd-Party Statement of A/c
 Parameters: Input BUFFER ACCOUNTS
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\getprog.i}
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER PI_PIN  AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_ACC  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_FUND AS CHAR NO-UNDO.
DEF INPUT PARAMETER  PD_Date   AS DATE NO-UNDO.
&ELSE
DEF VAR PI_PIN  AS INT  NO-UNDO.
DEF VAR PC_ACC  AS CHAR NO-UNDO.
DEF VAR PC_FUND AS CHAR NO-UNDO.
DEF VAR PD_Date    AS DATE NO-UNDO.
/*
FIND FIRST FUNDS WHERE FUNDS.FundCode = "_CA-01" NO-LOCK NO-ERROR.
IF AVAILABLE FUNDS THEN PC_FUND = FUNDS.FUNDCODE.
*/
FIND last ORDTRN WHERE ORDTRN.Acc_Key     <> "" AND ORDTRN.fundcode = "gf-usd" NO-LOCK NO-ERROR.
IF AVAILABLE ORDTRN THEN ASSIGN PI_PIN  = ORDTRN.PIN
                                PC_ACC  = ORDTRN.Acc_Key
                                PC_FUND = ORDTRN.fundcode.
                                
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work      AS CHAR    NO-UNDO.
DEF VAR LI_Work      AS INT     NO-UNDO.
DEF VAR LL_Work      AS LOG     NO-UNDO.
DEF VAR MAIN-REC     AS RECID   NO-UNDO.
DEF VAR i            AS INT     NO-UNDO.
DEF VAR LD_FCUNIT    AS DEC     NO-UNDO.
DEF VAR LD_FCVALUE   AS DEC     NO-UNDO.
DEF VAR LD_balUNIT   AS DEC     NO-UNDO.
DEF VAR LD_balVALUE  AS DEC     NO-UNDO.
def var ld_br_val    as dec     no-undo.
DEF VAR LD_WORK      AS DEC     NO-UNDO.
DEF VAR LL_Posted    AS LOG     NO-UNDO.
DEF VAR LL_All       AS LOG     NO-UNDO.
DEF VAR LI_NbrDec    AS INT     NO-UNDO.
DEF VAR LC_Rateatbal AS CHAR    NO-UNDO.
DEF VAR ld_br_rate   AS dec    NO-UNDO.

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
&Scoped-define INTERNAL-TABLES T-ORDTRN

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-ORDTRN.OP_DATE ~
T-ORDTRN.Value_Date T-ORDTRN.OrdTrn_Unit T-ORDTRN.OrdTrn_Value ~
T-ORDTRN.RBALUnit T-ORDTRN.RBALVALUE T-ORDTRN.proflos T-ORDTRN.OrdTrn_Fees ~
T-ORDTRN.Added_Value 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-ORDTRN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-ORDTRN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-ORDTRN
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-ORDTRN


/* Definitions for DIALOG-BOX Main-Dlg                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_Months Bn_Today Bn_WholeYear Bn_Previous ~
LD_FromDate LD_ToDate Bn_Document Btn_Reports Btn_OK MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS FUNDS.FundCode FUNDS.FundDesc 
&Scoped-define DISPLAYED-TABLES FUNDS
&Scoped-define FIRST-DISPLAYED-TABLE FUNDS
&Scoped-Define DISPLAYED-OBJECTS CB_Months LD_FromDate LD_ToDate LI_Fiscal ~
LC_FCDesc LC_OCDesc LC_FCUNIT LC_FCVALUE LC_Libell LC_FCUNITNow ~
LC_FCVALUENow LC_bkRateNow LC_ProflosNow LC_SaleRateNow LC_SaleValNow ~
LC_SaleProflosNow LC_holdunitNow Li_PIN LC_PINname LC_acc FC_Cur LC_CyDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-6 T-ORDTRN.OrdTrn_Fiscal T-ORDTRN.OrdTrn_Station ~
T-ORDTRN.OrdTrn_No T-ORDTRN.OrdTrn_Seq LC_Libell 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD RbalUnit Main-Dlg 
FUNCTION RbalUnit RETURNS DECIMAL
  ( pd_unit as dec )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD RbalValue Main-Dlg 
FUNCTION RbalValue RETURNS DECIMAL
  ( pd_value as dec )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Document 
     LABEL "Document":L 
     SIZE 12.2 BY 1.14 TOOLTIP "View Document"
     FONT 4.

DEFINE BUTTON Bn_Next 
     IMAGE-UP FILE "icons/nextsmlu":U
     IMAGE-DOWN FILE "icons/nextsmld":U
     IMAGE-INSENSITIVE FILE "icons/nextsmlh":U
     LABEL "Next Day":L 
     SIZE 4.4 BY .95 TOOLTIP "Next Day".

DEFINE BUTTON Bn_Previous 
     IMAGE-UP FILE "icons/prevsmlu":U
     IMAGE-DOWN FILE "icons/prevsmld":U
     IMAGE-INSENSITIVE FILE "icons/prevsmlh":U
     LABEL "Previous Day":L 
     SIZE 4.4 BY .95 TOOLTIP "Previous Day".

DEFINE BUTTON Bn_Statement 
     LABEL "Display &Statement":L 
     SIZE 22 BY 1.14 TOOLTIP "Display now"
     FONT 4.

DEFINE BUTTON Bn_Today 
     LABEL "To&day":L 
     SIZE 10.2 BY 2.38 TOOLTIP "Reset Today's date"
     FONT 4.

DEFINE BUTTON Bn_WholeYear 
     LABEL "&Whole Year":L 
     SIZE 22 BY 1.14 TOOLTIP "Display Whole Fiscal Year"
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

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "&Period" 
     VIEW-AS COMBO-BOX INNER-LINES 15
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 22 BY 1 TOOLTIP "Select Statement Period"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FC_Cur AS CHARACTER FORMAT " 99" 
     LABEL "Currency" 
      VIEW-AS TEXT 
     SIZE 7 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_acc AS CHARACTER FORMAT " X(256)":U 
     LABEL "A/c" 
      VIEW-AS TEXT 
     SIZE 30 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_bkRateNow AS CHARACTER FORMAT "X(24)":U 
     LABEL "Book Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.4 BY 1 TOOLTIP "ssss"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_CyDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 39.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FCDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 43.8 BY 1
     BGCOLOR 1 FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FCUNIT AS CHARACTER FORMAT "X(24)":U 
     LABEL "Balance" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.8 BY 1
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FCUNITNow AS CHARACTER FORMAT "X(24)":U 
     LABEL "Now" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.8 BY 1
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FCVALUE AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.8 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FCVALUENow AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.8 BY 1
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_holdunitNow AS CHARACTER FORMAT "X(20)":U 
     LABEL "Units on Hold" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.4 BY 1
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Libell AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 69.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_OCDesc AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44.6 BY 1
     BGCOLOR 4 FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINname AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 75.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProflosNow AS CHARACTER FORMAT "X(20)":U 
     LABEL "Profit/Loss" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.4 BY 1
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_SaleProflosNow AS CHARACTER FORMAT "X(20)":U 
     LABEL "P/L" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20 BY 1
     BGCOLOR 14 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_SaleRateNow AS CHARACTER FORMAT "X(24)":U 
     LABEL "Sale Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.4 BY 1
     BGCOLOR 14 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_SaleValNow AS CHARACTER FORMAT "X(20)":U 
     LABEL "Market" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.8 BY 1
     BGCOLOR 14 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "&From" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "&To" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Fiscal AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Fiscal" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.2 BY 1 TOOLTIP "Fiscal Year"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Li_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "Pin" 
      VIEW-AS TEXT 
     SIZE 15 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 12.8 BY 1.67.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 139.8 BY 2.95.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 51.6 BY 1.48.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-ORDTRN SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-ORDTRN.OP_DATE COLUMN-LABEL " Operation" FORMAT "99/99/9999":U
            COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 3 LABEL-FONT 4
      T-ORDTRN.Value_Date COLUMN-LABEL " Value Date" FORMAT "99/99/9999":U
            COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 4
      T-ORDTRN.OrdTrn_Unit COLUMN-LABEL " U n i t s" FORMAT "(>>>,>>>,>>>,>>9.9<<<<<<<<<)":U
            LABEL-BGCOLOR 8 LABEL-FONT 4
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL " A m o u n t s" FORMAT "(>>,>>>,>>>,>>>,>>9.99<)":U
            WIDTH 22.2 LABEL-BGCOLOR 15 LABEL-FONT 4
      T-ORDTRN.RBALUnit COLUMN-LABEL " U n i t s" FORMAT "(>>>,>>>,>>>,>>9.9<<<<<<<<<)":U
            WIDTH 23.6 COLUMN-FGCOLOR 1 LABEL-BGCOLOR 8 LABEL-FONT 4
      T-ORDTRN.RBALVALUE COLUMN-LABEL " A m o u n t s" FORMAT "(>>,>>>,>>>,>>>,>>9.99<)":U
            WIDTH 21.2 COLUMN-FGCOLOR 1 LABEL-BGCOLOR 15 LABEL-FONT 4
      T-ORDTRN.proflos COLUMN-LABEL "Profit/Loss" FORMAT "(>>>>,>>>,>>>,>>9.99<)":U
            WIDTH 19.8 LABEL-FONT 4
      T-ORDTRN.OrdTrn_Fees FORMAT "(>>>>,>>>,>>>,>>9.99<)":U WIDTH 20
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 4
      T-ORDTRN.Added_Value FORMAT "->>>,>>>,>>>,>>9.99<":U WIDTH 18.2
            COLUMN-FONT 1 LABEL-FONT 1
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 139.2 BY 13.81
         FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     CB_Months AT ROW 1.1 COL 116.8 COLON-ALIGNED HELP
          "Select Month, Today, whole year or Period"
     Bn_Today AT ROW 2.24 COL 102.4 HELP
          "Show Today's Transactions"
     Bn_WholeYear AT ROW 2.24 COL 118.8 HELP
          "Show Whole Year"
     Bn_Previous AT ROW 2.33 COL 113.4 HELP
          "Show Previous Day"
     Bn_Next AT ROW 3.48 COL 113.4 HELP
          "Show Next Day"
     Bn_Statement AT ROW 3.48 COL 118.8 HELP
          "Display Statement of Account"
     LD_FromDate AT ROW 3.81 COL 9.6 COLON-ALIGNED HELP
          "Enter Period Starting date" DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 3.81 COL 31.6 COLON-ALIGNED HELP
          "Enter Period Ending Date" DEBLANK  AUTO-RETURN 
     Bn_Document AT ROW 3.86 COL 51.2 HELP
          "Display Statement of Account"
     T-ORDTRN.OrdTrn_Fiscal AT ROW 3.86 COL 62 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.2 BY 1
          BGCOLOR 14 FGCOLOR 1 
     T-ORDTRN.OrdTrn_Station AT ROW 3.86 COL 69.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.2 BY 1
          BGCOLOR 14 FGCOLOR 1 
     T-ORDTRN.OrdTrn_No AT ROW 3.86 COL 77.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1
          BGCOLOR 14 FGCOLOR 1 
     T-ORDTRN.OrdTrn_Seq AT ROW 3.86 COL 90 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1
          BGCOLOR 14 FGCOLOR 1 
     Btn_Reports AT ROW 4.95 COL 128.4 HELP
          "Print Balances"
     Btn_OK AT ROW 4.95 COL 134.4 HELP
          "Close Window"
     LI_Fiscal AT ROW 5.38 COL 4.4
     LC_FCDesc AT ROW 5.43 COL 25.8 COLON-ALIGNED NO-LABEL
     LC_OCDesc AT ROW 5.43 COL 69.8 COLON-ALIGNED NO-LABEL
     LC_FCUNIT AT ROW 6.52 COL 25.6 COLON-ALIGNED
     LC_FCVALUE AT ROW 6.52 COL 46.8 COLON-ALIGNED NO-LABEL
     LC_Libell AT ROW 6.57 COL 70 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 7.71 COL 2.4 HELP
          "Statement of A/c"
     LC_FCUNITNow AT ROW 21.86 COL 25.8 COLON-ALIGNED
     LC_FCVALUENow AT ROW 21.86 COL 47 COLON-ALIGNED NO-LABEL
     LC_bkRateNow AT ROW 21.86 COL 84.2 COLON-ALIGNED
     LC_ProflosNow AT ROW 21.86 COL 114.6 COLON-ALIGNED
     LC_SaleRateNow AT ROW 23.24 COL 26 COLON-ALIGNED
     LC_SaleValNow AT ROW 23.24 COL 51.8 COLON-ALIGNED
     LC_SaleProflosNow AT ROW 23.24 COL 77.8 COLON-ALIGNED
     LC_holdunitNow AT ROW 23.24 COL 114.6 COLON-ALIGNED
     Li_PIN AT ROW 1.19 COL 9.4 COLON-ALIGNED
     LC_PINname AT ROW 1.19 COL 24.6 COLON-ALIGNED NO-LABEL
     LC_acc AT ROW 1.95 COL 9.4 COLON-ALIGNED
     FC_Cur AT ROW 1.95 COL 53 COLON-ALIGNED
     LC_CyDesc AT ROW 1.95 COL 60.4 COLON-ALIGNED NO-LABEL
     FUNDS.FundCode AT ROW 2.71 COL 9.4 COLON-ALIGNED
          LABEL "F/I Code" FORMAT " X(15)"
           VIEW-AS TEXT 
          SIZE 15 BY .62 TOOLTIP "Finanacial Instrument Code"
          BGCOLOR 15 FGCOLOR 1 
     FUNDS.FundDesc AT ROW 2.71 COL 24.6 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 75.2 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     RECT-4 AT ROW 4.76 COL 127.8
     RECT-5 AT ROW 21.62 COL 2.2
     RECT-6 AT ROW 3.67 COL 50
     SPACE(41.79) SKIP(19.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Funds Statement of Account":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: T-ORDTRN T "?" NO-UNDO ims ORDTRN
      ADDITIONAL-FIELDS:
          FIELD RBALUNIT AS DEC
          FIELD RBALVALUE AS DEC
          FIELD RBRVALUE AS DEC
          field proflos as dec
          field detdesc as char
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Libell Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Next IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Statement IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FC_Cur IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FUNDS.FundCode IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN FUNDS.FundDesc IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN LC_acc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_bkRateNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CyDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCUNIT IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCUNITNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCVALUE IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCVALUENow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_holdunitNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Libell IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_OCDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PINname IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProflosNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SaleProflosNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SaleRateNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SaleValNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Fiscal IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN Li_PIN IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME Main-Dlg     = 6
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* SETTINGS FOR FILL-IN T-ORDTRN.OrdTrn_Fiscal IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       T-ORDTRN.OrdTrn_Fiscal:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN T-ORDTRN.OrdTrn_No IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       T-ORDTRN.OrdTrn_No:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN T-ORDTRN.OrdTrn_Seq IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       T-ORDTRN.OrdTrn_Seq:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN T-ORDTRN.OrdTrn_Station IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       T-ORDTRN.OrdTrn_Station:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-ORDTRN"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-ORDTRN.OP_DATE
"T-ORDTRN.OP_DATE" " Operation" ? "date" ? ? 4 3 15 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ORDTRN.Value_Date
"T-ORDTRN.Value_Date" " Value Date" ? "date" ? ? 4 9 15 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-ORDTRN.OrdTrn_Unit
"T-ORDTRN.OrdTrn_Unit" " U n i t s" "(>>>,>>>,>>>,>>9.9<<<<<<<<<)" "decimal" ? ? ? 8 ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" " A m o u n t s" "(>>,>>>,>>>,>>>,>>9.99<)" "decimal" ? ? ? 15 ? 4 no ? no no "22.2" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"T-ORDTRN.RBALUnit" " U n i t s" "(>>>,>>>,>>>,>>9.9<<<<<<<<<)" ? ? 1 ? 8 ? 4 no ? no no "23.6" yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"T-ORDTRN.RBALVALUE" " A m o u n t s" "(>>,>>>,>>>,>>>,>>9.99<)" ? ? 1 ? 15 ? 4 no ? no no "21.2" yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"T-ORDTRN.proflos" "Profit/Loss" "(>>>>,>>>,>>>,>>9.99<)" ? ? ? ? ? ? 4 no ? no no "19.8" yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-ORDTRN.OrdTrn_Fees
"T-ORDTRN.OrdTrn_Fees" ? "(>>>>,>>>,>>>,>>9.99<)" "decimal" 15 12 ? 12 15 4 no ? no no "20" yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.T-ORDTRN.Added_Value
"T-ORDTRN.Added_Value" ? ? "decimal" ? ? 1 ? ? 1 no ? no no "18.2" yes no no "U" "" ""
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
ON END-ERROR OF FRAME Main-Dlg /* Funds Statement of Account */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Document
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Document Main-Dlg
ON CHOOSE OF Bn_Document IN FRAME Main-Dlg /* Document */
DO:
   IF T-ORDTRN.ORDTRN_FISCAL <> "" THEN 
      RUN INSUR\FUNDS\ORDTRN.W (T-ORDTRN.ORDTRN_FISCAL,T-ORDTRN.ORDTRN_STATION,T-ORDTRN.ORDTRN_NO,T-ORDTRN.ORDTRN_SEQ ).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Next Main-Dlg
ON CHOOSE OF Bn_Next IN FRAME Main-Dlg /* Next Day */
DO:
   IF LD_FromDate = LD_ToDate THEN
      ASSIGN LD_FromDate = LD_FromDate + 1
             LD_ToDate   = LD_FromDate.
   ELSE
      ASSIGN LD_FromDate = LD_FromDate + 1.
   ASSIGN Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Previous
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Previous Main-Dlg
ON CHOOSE OF Bn_Previous IN FRAME Main-Dlg /* Previous Day */
DO:
   IF LD_FromDate = LD_ToDate THEN
      ASSIGN LD_FromDate = LD_FromDate - 1
             LD_ToDate   = LD_FromDate.
   ELSE
      ASSIGN LD_FromDate = LD_FromDate - 1.
   ASSIGN Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Statement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Statement Main-Dlg
ON CHOOSE OF Bn_Statement IN FRAME Main-Dlg /* Display Statement */
DO:
   RUN GetBalance.
   ASSIGN {&SELF-NAME}:SENSITIVE = no.
   IF LI_Fiscal = YEAR(TODAY) THEN 
      ASSIGN Bn_Next:SENSITIVE      = (LD_ToDate < TODAY) OR (LD_FromDate < LD_ToDate)
             Bn_Previous:SENSITIVE  = (LD_FromDate > DATE(1, 1, LI_Fiscal)).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Today
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Today Main-Dlg
ON CHOOSE OF Bn_Today IN FRAME Main-Dlg /* Today */
DO:
   ASSIGN LD_FromDate = TODAY
          LD_ToDate   = TODAY
          CB_Months:SCREEN-VALUE = "Today"
          Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_WholeYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_WholeYear Main-Dlg
ON CHOOSE OF Bn_WholeYear IN FRAME Main-Dlg /* Whole Year */
DO:
   ASSIGN LD_FromDate = DATE( 1,  1,LI_Fiscal)
          LD_ToDate   = (IF LI_Fiscal = YEAR(Today) 
                            THEN TODAY
                            ELSE DATE(12, 31, LI_Fiscal))
          CB_Months:SCREEN-VALUE = "Whole Year"
          Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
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


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months Main-Dlg
ON ENTRY OF CB_Months IN FRAME Main-Dlg /* Period */
DO:
   RUN CloseQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months Main-Dlg
ON VALUE-CHANGED OF CB_Months IN FRAME Main-Dlg /* Period */
DO:
   ASSIGN CB_Months
          LI_Work = CB_Months:LOOKUP(CB_Months).
   CASE LI_Work:
        WHEN 13 THEN DO:
             APPLY "CHOOSE" TO Bn_WholeYear.
             RETURN NO-APPLY.
         END.
        WHEN 14 THEN DO:
             APPLY "CHOOSE" TO Bn_Today.
             RETURN NO-APPLY.
         END.
        WHEN 15 THEN DO:
             RETURN NO-APPLY.
         END.
   END CASE.

   IF LI_Fiscal = YEAR(TODAY) AND
      LI_Work > MONTH(TODAY) THEN DO:
      MESSAGE "Month is yet to come"
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN CB_Months:SCREEN-VALUE = ""
             Bn_Statement:SENSITIVE = no.
      RETURN.
   END.
   ASSIGN LD_FromDate = DATE(LI_Work, 1, LI_Fiscal)
          LD_ToDate   = (IF LI_Work = 12
                            THEN DATE(LI_Work, 31, LI_Fiscal)
                            ELSE DATE(LI_Work + 1, 1, LI_Fiscal) - 1)
          LD_ToDate   = (IF LD_ToDate > TODAY THEN TODAY ELSE LD_ToDate)
          Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate Main-Dlg
ON ENTRY OF LD_FromDate IN FRAME Main-Dlg /* From */
DO:
   RUN CloseQuery.
   ASSIGN CB_Months = "Defined period"
          Bn_Next:SENSITIVE = no
          Bn_Previous:SENSITIVE = no.
   DISPLAY CB_Months
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate Main-Dlg
ON LEAVE OF LD_FromDate IN FRAME Main-Dlg /* From */
DO:
   ASSIGN LD_FromDate.
   IF LD_FromDate = ? OR
      LD_FromDate > TODAY THEN DO:
      ASSIGN Bn_Statement:SENSITIVE = no.
      MESSAGE "Invalid Starting Date!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   IF LD_FromDate = TODAY THEN DO:
      ASSIGN LD_ToDate = TODAY.
      DISPLAY LD_ToDate
         WITH FRAME {&FRAME-NAME}.
   END.
   ASSIGN LI_Fiscal = YEAR(LD_FromDate).
          Bn_Statement:SENSITIVE = (YEAR(LD_ToDate) = LI_Fiscal).
   DISPLAY LI_Fiscal
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate Main-Dlg
ON ENTRY OF LD_ToDate IN FRAME Main-Dlg /* To */
DO:
   RUN CloseQuery.
   ASSIGN CB_Months = "Defined period"
          Bn_Next:SENSITIVE = no
          Bn_Previous:SENSITIVE = no.
   DISPLAY CB_Months
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate Main-Dlg
ON LEAVE OF LD_ToDate IN FRAME Main-Dlg /* To */
DO:
   ASSIGN LD_ToDate.
   IF LD_ToDate = ? OR
      LD_ToDate < LD_FromDate OR
      LD_ToDate > TODAY THEN DO:
      ASSIGN Bn_Statement:SENSITIVE = no.
      MESSAGE "Invalid Ending Date!"
         VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
     ASSIGN Bn_Statement:SENSITIVE = (YEAR(LD_ToDate) = LI_Fiscal).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ENTRY OF MAIN-BRW IN FRAME Main-Dlg
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ROW-DISPLAY OF MAIN-BRW IN FRAME Main-Dlg
DO:
   assign t-ordtrn.ordtrn_unit:fgcolor in browse main-brw  = (if t-ordtrn.ordtrn_unit >= 0 then 2 else 4)
          t-ordtrn.ordtrn_value:fgcolor in browse main-brw = (if t-ordtrn.ordtrn_value >= 0 then 2 else 4)
          t-ordtrn.rbalunit:fgcolor in browse main-brw = (if t-ordtrn.rbalunit >= 0 then 2 else 4)
          t-ordtrn.rbalvalue:fgcolor in browse main-brw = (if t-ordtrn.rbalvalue >= 0 then 2 else 4)
          T-ORDTRN.proflos:fgcolor in browse main-brw = (if T-ORDTRN.proflos = 0 then 15 else (if T-ORDTRN.proflos > 0 then 2 else 4)).


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE t-ordtrn THEN DO:
      ASSIGN MAIN-REC = RECID(t-ordtrn).
      ASSIGN MAIN-BRW:TOOLTIP = "Rate: "  + STRING(t-ordtrn.ordtrn_rate)
             LC_Libell = t-ordtrn.detdesc
             MAIN-BRW:TOOLTIP = MAIN-BRW:TOOLTIP + 
                                "   Book Rate: " + string(round(T-ORDTRN.OrdTrn_br_Value / t-ORDTRN.ORDTRN_UNIT,6)) +
                                "   Book Value @book rate: " + string(round(T-ORDTRN.OrdTrn_br_Value,2)) +
                                "   A/C Book Rate: " + string(T-ORDTRN.RBRVALUE).
      DISPLAY {&LIST-1}
         WITH FRAME {&FRAME-NAME}.
   END.
   ELSE DO:
      MAIN-REC = ?.
      HIDE {&LIST-1}
        IN FRAME {&FRAME-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
FIND FUNDS WHERE FUNDS.FUNDCODE = PC_FUND NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDS THEN RETURN "ERROR".

FIND FIRST ORDTRN WHERE ORDTRN.PIN         = PI_PIN
                    AND ORDTRN.Acc_Key     = PC_ACC
                    AND ORDTRN.fundcode    = funds.fundcode
                  NO-LOCK NO-ERROR.
IF NOT AVAILABLE ORDTRN THEN RETURN "ERROR".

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
       FC_Cur = ORDTRN.Acc_CurCode.
       RUN lib\GetCYDes.p (FC_Cur, no, OUTPUT LC_Work).
       ASSIGN LC_CyDesc  = ENTRY(1, LC_Work)
              LI_NbrDec  = int(ENTRY(3, LC_Work))
               LI_Fiscal  = INTEGER(GC_Fiscal)
               LI_Work    = 20
               LC_FCDesc  = FILL(" ", LI_WORK) + " " + "T r a n s a c t i o n"
               LI_Work    = 15
               LC_OCDesc  = FILL(" ", LI_WORK) + " " + "R u n n i n g  B a l a n c e"
               LI_Work    = LI_Fiscal
               Li_Pin     = Pi_Pin
               Lc_Acc     = Pc_Acc.
       IF Li_Pin <> 0 then do:
           FIND PERSONS WHERE PERSONS.PIN = Li_Pin NO-LOCK NO-ERROR.
           IF AVAILABLE PERSONS THEN LC_PINNAME = {INCL\FULLNAME.I}.
       end.
       ASSIGN /*LL_UnPosted = no*/
              LL_Posted   = yes
              LL_All      = no
              LL_Work     = LD_ToDate:MOVE-AFTER-TAB(LD_FromDate:Handle)
              LL_Work     = Bn_Statement:MOVE-AFTER-TAB(LD_ToDate:Handle)
              LL_Work     = CB_Months:MOVE-AFTER-TAB(Bn_Statement:Handle)
              CB_Months:LIST-ITEMS = {incl\Months.i} + ",Whole Year,Today,Defined period"
              MAIN-REC = ?.
 
   
   IF PD_Date = ? OR 
      PD_Date > TODAY THEN DO:
      ASSIGN LD_FromDate = DATE(1, 1, LI_Fiscal)
             LD_ToDate   = TODAY.
      ASSIGN CB_Months = ?.
   END.
   ELSE DO:
      ASSIGN LD_FromDate = DATE(MONTH(PD_Date), 1, YEAR(PD_Date))
             LD_ToDate   = (IF MONTH(PD_Date) = 12
                               THEN DATE(12, 31, YEAR(PD_Date))
                               ELSE DATE(MONTH(PD_Date) + 1, 1, YEAR(PD_Date)) - 1)
             LD_ToDate   = (IF LD_ToDate > TODAY THEN TODAY ELSE LD_ToDate)
             CB_Months   = ENTRY(MONTH(PD_Date), CB_Months:LIST-ITEMS).
   END.
/*   ASSIGN MAIN-BRW:TOOLTIP = "Statement in " + TRIM(LC_OCDesc).*/

   DO WITH FRAME Main-Dlg:
      RUN enable_UI.
      ASSIGN Bn_Next:SENSITIVE = (LD_FromDate < LD_ToDate).
      RUN GetBalance.
   END.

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
        FOR EACH T-ORDTRN WHERE T-ORDTRN.PIN = ? NO-LOCK.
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
  DISPLAY CB_Months LD_FromDate LD_ToDate LI_Fiscal LC_FCDesc LC_OCDesc 
          LC_FCUNIT LC_FCVALUE LC_Libell LC_FCUNITNow LC_FCVALUENow LC_bkRateNow 
          LC_ProflosNow LC_SaleRateNow LC_SaleValNow LC_SaleProflosNow 
          LC_holdunitNow Li_PIN LC_PINname LC_acc FC_Cur LC_CyDesc 
      WITH FRAME Main-Dlg.
  IF AVAILABLE FUNDS THEN 
    DISPLAY FUNDS.FundCode FUNDS.FundDesc 
      WITH FRAME Main-Dlg.
  ENABLE CB_Months Bn_Today Bn_WholeYear Bn_Previous LD_FromDate LD_ToDate 
         Bn_Document Btn_Reports Btn_OK MAIN-BRW 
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
/*
&SCOPED-DEFINE REP_NAME     "FUNDSOA"
&SCOPED-DEFINE REP_DESC     "FUNDS Statement of account"
&SCOPED-DEFINE REP_TABLE    ORDTRN
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

DEF VAR LC_D1   as character no-undo.
DEF VAR Lc_D2   as character no-undo.
DEF VAR Lc_Cond as character no-undo.

DO WITH FRAME MAIN-DLG:   
    assign LC_Cond = String(Ld_FromDate,"99/99/9999")
           LC_D1   = Substring(LC_Cond,4,2) + "/" + Substring(LC_Cond,1,2) + "/" + Substring(LC_Cond,7,4)
           LC_Cond = String(Ld_ToDate,"99/99/9999")
           LC_D2   = Substring(LC_Cond,4,2) + "/" + Substring(LC_Cond,1,2) + "/" + Substring(LC_Cond,7,4).
    
    ASSIGN
        LC_RepLib          = getprogram({&REP_LIB}, gl_develop)
        LC_RepName         = {&REP_NAME}
        LC_Title           = {&Rep_Desc}
        LC_OtherParameters = "cFiscal = " + STRING(YEAR(TODAY),"9999")   + chr(10) + 
                             "Date1 = " + STRING(ld_FromDate,"99/99/9999") + CHR(10) + 
                             "Date2 = " + STRING(ld_ToDate,"99/99/9999") + CHR(10) + 
                             "Month = " + STRING(month(ld_fromdate),"99")
        LI_Copies = 0. /* Set to 0 to enable the user to choose */
       
    ASSIGN
        LC_FilterType = "O"     
        LC_Filter = 'ORDTRN.PIN = ' +  trim(STRING(PI_PIN,">>>>>>>9")) + 
                    ' AND ORDTRN.ACC_KEY = "' + PC_ACC + '"' +
                    ' AND ORDTRN.FUNDCODE = "' + PC_FUND + '"' +
                    ' AND ORDTRN.OP_DATE >= ' + LC_D1 +
                    ' AND ORDTRN.OP_DATE <= ' + LC_D2 .
                            
     /* Call the report engine routine: */
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter. 
    END.
       
    RUN util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                        LC_FilterType, LC_Filter, 
                        LC_OtherParameters, LI_Copies).
    
    END.
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetBalance Main-Dlg 
PROCEDURE GetBalance :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LD_Starting    AS DATE  NO-UNDO.
DEF VAR LD_Balance     AS DEC   NO-UNDO.
DEF VAR LD_HOLD        AS DEC   NO-UNDO.

DO WITH FRAME Main-Dlg:
   ASSIGN LL_WORK = session:set-wait-state("general").
   FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = STRING(LI_Fiscal,"9999")
                  AND FUNDBAL.PIN         = PI_PIN
                  AND FUNDBAL.ACC_KEY     = PC_ACC
                  AND FUNDBAL.FUNDCODE    = PC_FUND
                NO-LOCK NO-ERROR.
   IF NOT AVAILABLE FUNDBAL THEN DO:
      ASSIGN LD_FCVALUE   = 0
             LC_FCVALUE = ""
             LC_FCVALUENow = ""
             LD_FCUNIT   = 0
             LC_FCUNIT = ""
             LC_FCUNITNow = ""
             LC_holdunitNow = ""
             LD_balUNIT = 0
             LD_balVALUE = 0
             ld_br_val   = 0
             LC_Rateatbal = ""
             LC_saleRateNow = ""
             LC_saleProflosNow = ""
             LC_bkRateNow = ""
             LC_ProflosNow = "".
      DISPLAY LC_FCVALUE
              LC_FCVALUENow
              LC_FCUNIT
              LC_FCUNITNow
              LC_holdunitNow
              LC_saleRateNow = ""
              LC_saleProflosNow = ""
              LC_bkRateNow
              LC_ProflosNow.
      IF GL_DEVELOP AND FUNDS.FundType <> "3" THEN LC_bkRateNow:TOOLTIP = LC_Rateatbal.
      RUN OpenQuery.
      ASSIGN LL_WORK = session:set-wait-state("").
      RETURN "".
   END.

   ASSIGN LD_Starting = LD_FromDate - (IF DAY(LD_FromDate) = 1 AND MONTH(LD_FromDate) = 1 THEN 0 ELSE 1).
   RUN INSUR\FUNDS\GETFUNDAT.P(BUFFER FUNDBAL,LD_Starting, OUTPUT LD_WORK, OUTPUT LD_WORK, OUTPUT LD_FCUNIT, OUTPUT LD_WORK, OUTPUT LD_WORK, OUTPUT LD_FCVALUE, OUTPUT LD_WORK).
   
   ASSIGN LD_balUNIT = LD_FCUNIT
          LC_FCUNIT = TRIM(STRING(LD_balUNIT, "(>>>,>>>,>>>,>>9.9<<<<<)"))
          LD_balVALUE = LD_FCVALUE
          LC_FCVALUE = TRIM(STRING(LD_balVALUE, "(>>,>>>,>>>,>>>,>>9.99<)")).
   ASSIGN LC_FCUNIT:LABEL = "Balance at " + String(LD_FromDate - 1,"99/99/9999").
   DISPLAY LC_FCVALUE
           LC_FCUNIT.
   RUN INSUR\FUNDS\GetBrFUNDAT.P(BUFFER FUNDBAL,LD_Starting, OUTPUT LD_WORK, OUTPUT LD_WORK, OUTPUT ld_br_val, OUTPUT ld_br_rate).
   
   RUN INSUR\FUNDS\GETFUNDAT.P(BUFFER FUNDBAL,LD_ToDate, OUTPUT LD_WORK, OUTPUT LD_WORK, OUTPUT LD_FCUNIT, OUTPUT LD_WORK, OUTPUT LD_WORK, OUTPUT LD_FCVALUE, OUTPUT LD_HOLD).
   ASSIGN LD_Balance = LD_FCUNIT.
   ASSIGN LC_FCUNITNow = TRIM(STRING(LD_Balance, "(>>>,>>>,>>>,>>9.9<<<<<)")).
   ASSIGN LD_Balance = LD_FCVALUE.
   ASSIGN LC_FCVALUENow = TRIM(STRING(LD_Balance, "(>>,>>>,>>>,>>>,>>9.99<)")).
   LC_holdunitNow = TRIM(STRING( LD_HOLD, "(>>>,>>>,>>>,>>9.9<<<<<)")).
   ASSIGN LC_FCUNITNow:LABEL = "Balance at " + String(LD_ToDate,"99/99/9999").
   DISPLAY LC_FCVALUENow
           LC_FCUNITNow
           LC_holdunitNow.
   ASSIGN LC_Rateatbal = "Rate at fundbal: " + TRIM(STRING(FUNDBAL.FD_BookRate,"(>>>,>>>,>>9.9<<<<<)")).
   IF GL_DEVELOP AND FUNDS.FundType <> "3" THEN LC_bkRateNow:TOOLTIP = LC_Rateatbal.
   RUN OpenQuery.
   ASSIGN LL_WORK = session:set-wait-state("").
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
def var ld_rate   as dec no-undo.
DO WITH FRAME Main-Dlg:
   FOR EACH T-ORDTRN:
       DELETE T-ORDTRN.
   END.
   assign ld_rate   = 0.
   FOR EACH ORDTRN WHERE ORDTRN.PIN      = PI_PIN
                     AND ORDTRN.ACC_KEY  = PC_ACC
                     AND ORDTRN.FUNDCODE = PC_FUND
                     AND ORDTRN.OP_Date >= LD_FromDate
                     AND ORDTRN.OP_Date <= LD_ToDate NO-LOCK:
      find orddet where ORDDET.Fiscal_Year = ORDTRN.Fiscal_Year
                    and ORDDET.Station_No  = ORDTRN.Station_No
                    and ORDDET.Order_No    = ORDTRN.Order_No
                    and ORDDET.Order_Seq   = ORDTRN.Order_Seq
                  no-lock no-error.
      CREATE T-ORDTRN.
      BUFFER-COPY ORDTRN TO T-ORDTRN 
               ASSIGN LD_BALUNIT = LD_BALUNIT + T-ORDTRN.OrdTrn_Unit
                      LD_BALVALUE = LD_BALVALUE + T-ORDTRN.OrdTrn_VALUE
                      ld_br_val   = ld_br_val + T-ORDTRN.OrdTrn_br_Value
                      T-ORDTRN.RBRVALUE  = ld_br_rate 
                      T-ORDTRN.RBALUNIT  = LD_BALUNIT
                      T-ORDTRN.RBALVALUE = LD_BALVALUE.
      ASSIGN T-ORDTRN.proflos   = round(T-ORDTRN.OrdTrn_br_Value,2) - T-ORDTRN.OrdTrn_VALUE
             ld_br_rate = ROUND(ld_br_val / T-ORDTRN.RBALUNIT,6).
      IF AVAILABLE ORDDET THEN ASSIGN T-ORDTRN.DETDESC = ORDDET.Order_Libelle.
   END.
   if FUNDS.FundType <> "3" then ld_rate = round(ABS(ld_br_val) / ABS(LD_BALUNIT),6).

   if ld_rate <> 0 then do:
      assign LC_bkRateNow = TRIM(STRING(ld_rate,"(>>>,>>>,>>9.9<<<<<)")).
      /*
      IF ROUND(LD_FCVALUE / LD_FCUNIT,6) <> LD_RATE THEN 
         ASSIGN LC_ProflosNow = TRIM(STRING(round(LD_FCUNIT * ld_rate,LI_NbrDec) - LD_FCVALUE, "(>>,>>>,>>>,>>>,>>9.99<)")).
      */
      ASSIGN LC_ProflosNow = TRIM(STRING(ROUND (ld_br_val,2) - LD_FCVALUE, "(>>,>>>,>>>,>>>,>>9.99<)")).
      run insur\funds\getfdrate.p(buffer funds, LD_ToDate, output ld_rate,output ld_work).
      LC_SaleRateNow:LABEL = "Sale rate".
      IF LD_FCUNIT < 0 THEN ASSIGN ld_rate = ld_work
                                   LC_SaleRateNow:LABEL = "Purchase rate".
      assign LC_saleRateNow = TRIM(STRING(ld_rate,"(>>>,>>>,>>9.9<<<<<)"))
             ld_work = round(LD_FCUNIT * ld_rate ,LI_NbrDec)
             LC_SaleValNow = TRIM(STRING(ld_work, "(>>,>>>,>>>,>>>,>>9.99<)")).
      
      IF ROUND(LD_FCVALUE / LD_FCUNIT,6) <> LD_RATE THEN 
           ASSIGN LC_saleProflosNow = TRIM(STRING((ld_work - LD_FCVALUE), "(>>,>>>,>>>,>>>,>>9.99<)")).
      
      display LC_bkRateNow LC_ProflosNow LC_saleRateNow LC_saleProflosNow LC_SaleValNow.
   end.
   else hide LC_bkRateNow LC_ProflosNow LC_saleRateNow LC_saleProflosNow LC_SaleValNow.
   OPEN QUERY MAIN-BRW
          FOR EACH T-ORDTRN NO-LOCK USE-INDEX trndate.
/*   OPEN QUERY MAIN-BRW
 *         FOR EACH ORDTRN WHERE ORDTRN.PIN      = PI_PIN
 *                           AND ORDTRN.ACC_KEY  = PC_ACC
 *                           AND ORDTRN.FUNDCODE = PC_FUND
 *                           AND ORDTRN.OP_Date >= LD_FromDate
 *                           AND ORDTRN.OP_Date <= LD_ToDate NO-LOCK.*/
   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE ORDTRN THEN
         MAIN-REC = RECID(ORDTRN).
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION RbalUnit Main-Dlg 
FUNCTION RbalUnit RETURNS DECIMAL
  ( pd_unit as dec ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  MESSAGE ld_balunit  pd_unit.
  assign LD_balUNIT = ld_balunit + pd_unit.
  RETURN LD_balUNIT.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION RbalValue Main-Dlg 
FUNCTION RbalValue RETURNS DECIMAL
  ( pd_value as dec ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  assign LD_balVALUE = ld_balVALUE + pd_VALUE.
  RETURN LD_balVALUE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

